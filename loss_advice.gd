class_name LossAdvice
extends RefCounted
# ONE USEFUL RECOMMENDATION AFTER A LOSS (PREMIUM-PLAN-2026-12-10.md B1, AUDIT-au_depth.md finding 2; w2_end, 10 Dec).
# Before this the loss card always said "Level up Rook" (measured: at stage 50 five hero levels changed nothing, the
# buildings decided it). Now the advice comes from what actually lost the fight, battle.gd _loss_cause():
#   the boss was nearly beaten         -> "So close. Try again."
#   the boss was still nearly full     -> the weapon (it is damage the fight lacked)
#   the base hull fell                 -> a base building: an empty pad first, then the cheapest defence level
#   the hero fell, worn down over waves -> the Med Bay (only then: a hero who fell inside one wave is not helped by a
#                                         heal after the wave), else the hero's own level
#   nothing he can pay for             -> a loadout change, only when he has another choice; else "Try again"
# Only advice he can pay for NOW: every price is checked against his coins (and parts) by the same rule its page uses.
# ChatGPT: "One useful recommendation is worth more than three generic ones."
#
# pick() -> {"kind", "text" (at most about six words), "button", "price" (0 = none), "page" (Heroes page tab: 0 hero,
# 1 base), "slot" (a base pod to open on, -1), "hero", "retry" (true = the button is Retry, there is nothing to buy)}

const CLOSE := 0.15        # a boss under this share of his health at the end: so close
const BOSS_FULL := 0.7     # a boss over this share: the weapon
const DEFENCE := ["shield_gen", "plating", "repair_bay"]   # what holds the hull, in the order a tie is broken

# cause: {"kind": "hull"|"hero", "boss_left": share (-1 = no boss out), "waves_hurt": waves he ended under 70%}
static func pick(save: Dictionary, hid: String, cause: Dictionary) -> Dictionary:
	var h := Heroes.read(save)
	if not Heroes.ROSTER.has(hid) or not Heroes.owned(h, hid):
		hid = Heroes.selected(h)
	var kind := String(cause.get("kind", "hull"))
	var boss_left := float(cause.get("boss_left", -1.0))
	if boss_left > 0.0 and boss_left <= CLOSE:
		return _retry("close", "So close. Try again.", hid)
	var order: Array = []
	if boss_left >= BOSS_FULL:
		order = ["weapon", "hero_level", "ascend"]
	elif kind == "hero":
		order = (["medbay"] if int(cause.get("waves_hurt", 0)) >= 1 else []) + ["hero_level", "ascend", "weapon"]
	else:
		order = ["build_defence", "defence_level", "weapon", "hero_level", "ascend"]
	for o in order:
		var r := _try(save, h, hid, String(o), "Boss too tough" if boss_left >= BOSS_FULL else _why(kind))
		if not r.is_empty():
			return r
	# nothing to buy: a loadout change, only when there is another choice
	var swap := _swap(save, h, hid, kind)
	if not swap.is_empty():
		return swap
	return _retry("again", "Try again.", hid)

static func _retry(k: String, text: String, hid: String) -> Dictionary:
	return {"kind": k, "text": text, "button": "Retry", "price": 0, "page": 0, "slot": -1, "hero": hid, "retry": true}

static func _why(kind: String) -> String:
	return "Base fell" if kind == "hull" else "Hero fell"

static func _try(save: Dictionary, h: Dictionary, hid: String, o: String, why: String) -> Dictionary:
	var coins := int(save.get("coins", 0))
	var nm := String(Heroes.ROSTER[hid].name)
	var b := Base.read(save)
	match o:
		"weapon":
			var a := Arsenal.read(save)
			var cls := Arsenal.equipped(a, hid)
			var lv := Arsenal.level(a, hid, cls) if cls != "" else 0
			if lv <= 0 or lv >= GearData.level_cap(Arsenal.rarity_for(save, hid)):
				return {}
			var p := Heroes.weapon_price(h, hid, lv)
			if coins < p and not DevTools.on:
				return {}
			return {"kind": "weapon", "text": "%s · Weapon Lv.%d" % [why, lv + 1], "button": "Upgrade", "price": p, "page": 0, "slot": -1, "hero": hid, "retry": false}
		"hero_level":
			if not Heroes.can_level(save, h, hid):
				return {}
			return {"kind": "hero_level", "text": "%s · %s Lv.%d" % [why, nm, Heroes.level(h, hid) + 1], "button": "Level up", "price": Heroes.level_price(h, hid), "page": 0, "slot": -1, "hero": hid, "retry": false}
		"ascend":
			if Heroes.level(h, hid) < Heroes.level_cap(h, hid) or Heroes.tier(h, hid) >= Gates.MAX_STAR or Heroes.why_not_evolve(h, hid, save) != "":
				return {}
			return {"kind": "ascend", "text": "Ascend %s" % nm, "button": "Ascend", "price": 0, "page": 0, "slot": -1, "hero": hid, "retry": false}
		"medbay":
			if Base.owned(b, "medbay"):
				if Array(b.slots).has("medbay") and Base.why_not_level(save, b, "medbay") == "":
					return {"kind": "medbay", "text": "Worn down · Med Bay Lv.%d" % (Base.level(b, "medbay") + 1), "button": "Upgrade", "price": Base.level_cost(Base.level(b, "medbay")), "page": 1, "slot": Array(b.slots).find("medbay"), "hero": hid, "retry": false}
				return {}
			var fs := Goals.free_slot(save)
			if fs >= 0 and Base.can_build(save, "medbay") and (coins >= Base.cost_of(save, "medbay") or DevTools.on):
				return {"kind": "medbay_build", "text": "Worn down · build a Med Bay", "button": "Build", "price": Base.cost_of(save, "medbay"), "page": 1, "slot": fs, "hero": hid, "retry": false}
			return {}
		"build_defence":
			var fs := Goals.free_slot(save)
			if fs < 0:
				return {}
			for id in DEFENCE + Base.ORDER:   # a defence building first, else whatever he can put there
				if not Base.owned(b, String(id)) and Base.can_build(save, String(id)) and (coins >= Base.cost_of(save, String(id)) or DevTools.on):
					return {"kind": "build", "text": "%s · build a %s" % [why, String(Base.BUILDINGS[id].name)], "button": "Build", "price": Base.cost_of(save, String(id)), "page": 1, "slot": fs, "hero": hid, "retry": false}
			return {}
		"defence_level":
			var best := ""
			for id in DEFENCE:
				if Array(b.slots).has(id) and Base.why_not_level(save, b, id) == "":
					if best == "" or Base.level(b, id) < Base.level(b, best):   # the cheapest level (the price rises with the level)
						best = id
			if best == "":
				return {}
			var lv := Base.level(b, best)
			return {"kind": "defence", "text": "%s · %s Lv.%d" % [why, String(Base.BUILDINGS[best].name), lv + 1], "button": "Upgrade", "price": Base.level_cost(lv), "page": 1, "slot": Array(b.slots).find(best), "hero": hid, "retry": false}
	return {}

# a different loadout, when he has one to choose: the hull fell and a defence building he owns stands unused; the hero
# fell and he owns another hero
static func _swap(save: Dictionary, h: Dictionary, hid: String, kind: String) -> Dictionary:
	var b := Base.read(save)
	if kind == "hull":
		for id in DEFENCE:
			if Base.owned(b, id) and not Array(b.slots).has(id):
				return {"kind": "swap_base", "text": "Base fell · field the %s" % String(Base.BUILDINGS[id].name), "button": "Change base", "price": 0, "page": 1, "slot": -1, "hero": hid, "retry": false}
		return {}
	for oid in Heroes.pool():
		if String(oid) != hid and Heroes.owned(h, String(oid)):
			return {"kind": "swap_hero", "text": "Hero fell · try another hero", "button": "Heroes", "price": 0, "page": 0, "slot": -1, "hero": hid, "retry": false}
	return {}

# the same advice as Home's goal line (goals.gd, after a loss): {} when there is nothing to send him to
static func goal(save: Dictionary) -> Dictionary:
	var cause = save.get("last_cause", {})
	if typeof(cause) != TYPE_DICTIONARY or Dictionary(cause).is_empty():
		return {}
	var h := Heroes.read(save)
	var r := pick(save, Heroes.selected(h), cause)
	if bool(r.retry):
		return {}
	var text := String(r.text)
	var cut := text.find(" · ")
	if cut >= 0:   # Home says only what to do, not why ("Shield Generator Lv.5")
		text = text.substr(cut + 3)
		text = text.substr(0, 1).to_upper() + text.substr(1)
	var g := {"text": text, "go": ["NavGear", "gear_page", int(r.page)], "fix": true}
	if int(r.slot) >= 0:
		g["base_slot"] = int(r.slot)
	return g
