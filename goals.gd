class_name Goals
extends RefCounted
# THE NEXT GOAL (2026-11-10; IDEAS-tap-titans-afk.md 1, REVIEW-2026-11-10.md): Home always names
# one thing worth doing next, in a few words, and a tap takes you there. Things you can do right
# now come first (an Ascend that is ready, a free chest, a level you can afford); otherwise the
# next thing a stage clear unlocks.
# next(save) -> {"text": ..., "go": [nav tab, root meta, index]} ("go" empty = it is a stage to clear)

# what clearing a Standard stage opens, beyond the Unlocks table (the AUTO pilot and the Core Pulse are table entries now;
# game speed x1.5 at stage 10 was always overwritten by the planet's name, so it was never said here: first-hour review)
const STAGE_OPENS := {}
const BOUNTY_GOAL_AT := 5   # (kept for the tools: bounties have the Map chip's dot and their guide, never the goal line)

# THE GOAL LINE NEVER NAMES WHAT ALREADY HAS A DOT (SETTLED-2026-12-07.md FIRST-HOUR FIXES (d)): finished research, season
# rewards, a star chest, new bounties, a free pod or pack and Today's Mission each light their own signal on Home (hub.gd
# home_marks), so the ONE "what next" line is spent on the path: level up, build, the next stage. AFTER A LOSS (save
# "last_lost", battle.gd _end_run) it names the one thing that helps most first: the free base slot, then a hero level.
# keep_spot: this Home visit already shows the Spotlight line (hub.gd _paint_goal), so it stays for the visit
static func next(save: Dictionary, keep_spot: bool = false) -> Dictionary:
	var h := Heroes.read(save)
	var id := Heroes.selected(h)
	var hname := String(Heroes.ROSTER[id].name)
	var lv := Heroes.level(h, id)
	var cap := Heroes.level_cap(h, id)
	if lv >= cap and Heroes.tier(h, id) < Gates.MAX_STAR and Heroes.why_not_evolve(h, id, save) == "":
		return {"text": "%s is ready to ASCEND" % hname, "go": ["NavGear", "gear_page", 0], "ascend": true}   # "ascend": Home shows no goal line for it (the Heroes button's badge says it, Home tidy 2026-12-05)
	# a brand-new player is pointed at the fight first, not at the Store (first-stages check, 2026-11-10)
	var su := int(save.get("stage_unlocked", 1))
	if su <= 1:
		return {"text": "Win your first fight", "go": [], "stage": 1}
	if FM.choosing(save):   # THE FIRST MINUTES (10 Dec): no building yet (the walk was skipped or closed): the line keeps asking, before anything else
		return {"text": "Choose your first building", "go": ["NavGear", "gear_page", 1], "base_slot": 0}
	if int(save.get("last_lost", 0)) > 0:   # he just lost a Campaign stage: what helps most, first
		var adv := LossAdvice.goal(save)   # (w2_end: the loss card's own advice, read from what lost the fight; {} = nothing to buy)
		if not adv.is_empty():
			return adv
		if free_slot_build(save):
			return {"text": "A base slot is free: build on it", "go": ["NavGear", "gear_page", 1], "base_slot": free_slot(save), "fix": true}
		if lv < cap and Heroes.can_level(save, h, id):
			return {"text": "Level up %s" % hname, "go": ["NavGear", "gear_page", 0], "fix": true}
	if su <= 3:
		# the second and third stage teach the loop fight -> reward -> upgrade -> fight (first-30-minutes
		# review, 2026-11-30: the line said only "Clear stage n" here, with the coins for a level in hand
		# and two daily quests done; the first level-up then came with the Store's free haul, nine at once)
		if lv < cap and Heroes.can_level(save, h, id):
			return {"text": "Level up %s" % hname, "go": ["NavGear", "gear_page", 0]}
		if su <= 2:   # (only while Home shows no dots at all: from stage 3 the Quests tab's dot says it)
			for m in Progress.daily(save.duplicate(true)):
				if bool(m.done) and not bool(m.claimed):
					return {"text": "A quest reward is waiting", "go": ["NavQuests", "quests_tab", 0]}
		var early := stage_goal(su)
		if not early.is_empty():
			return early
	# A SECOND HERO WHO SUITS THIS PLANET (2026-11-30, with the hero the first boss gives): every planet is
	# weak to one element (the Elements sheet on Home). When a hero he owns but is not flying would hit
	# as hard here as the one on duty, the line says so; when that hero is still behind, it says to level him.
	var here := mini(su, StageData.MAX_STAGE)
	var pname := String(StageData.AREAS[StageData.area_index(here)].name)
	var duty_pw := _punch(h, id, here)
	for oid in Heroes.pool():
		if oid == id or not Heroes.owned(h, oid) or Heroes.element_mult(Heroes.element_of(oid), here) <= 1.0:
			continue
		var oname := String(Heroes.ROSTER[oid].name)
		if _punch(h, oid, here) >= duty_pw * 0.97:
			if StageData.area_stage(here) > 3:   # said on the planet's first three stages, not for ever to a player who prefers the other one
				continue
			return {"text": "%s is strong on %s: fly him" % [oname, pname], "go": ["NavGear", "gear_page", 0], "hero": oid}   # "hero": the Heroes page opens on him (hub _on_goal)
		var olv := Heroes.level(h, oid)
		if olv < Heroes.level_cap(h, oid) and Heroes.can_level(save, h, oid):
			return {"text": "%s is strong on %s: level him up" % [oname, pname], "go": ["NavGear", "gear_page", 0]}   # no "hero" here: gear.gd opens an owned hero by putting him ON DUTY, which would swap out the stronger hero unasked; he taps the face himself if he wants him
	if lv < cap and Heroes.can_level(save, h, id):
		return {"text": "Level up %s" % hname, "go": ["NavGear", "gear_page", 0]}
	# THE HERO IS AT HIS CAP AND SHORT OF SHARDS (2026-11-30): a new player has Rook at Lv.10 after stage 3
	# and the Ascend button then stays grey ("0 / 5 shards") until hero contracts pay out after stage 9,
	# about twelve minutes on. The line names the nearest place that pays his shards: the first step of
	# his element's Trial (10 shards, open from pilot Lv.5, winnable with a stage-4 kit), then his contracts.
	if lv >= cap and Heroes.tier(h, id) < Gates.MAX_STAR and Heroes.why_not_evolve(h, id, save).ends_with("shards"):
		var el := Heroes.element_of(id)
		if Unlocks.open(save, "promotion") and Promotion.etrial_steps(save, el) == 0:
			return {"text": "%s needs shards: win a Trial" % hname, "go": ["NavModes", "", 0]}
		if Contracts.open(save):
			return {"text": "%s needs shards: hero quests" % hname, "go": ["NavQuests", "quests_tab", 1]}
	# a free slot on the base and the coins for a building (the Base page opens after stage 5)
	if free_slot_build(save):
		return {"text": "A base slot is free: build on it", "go": ["NavGear", "gear_page", 1], "base_slot": free_slot(save)}
	# THE FIRST BOSS GIVES THE SECOND HERO (Heroes.boss_gift): the three stages before it say so
	if su >= Heroes.GIFT_STAGE - 2 and su <= Heroes.GIFT_STAGE and Heroes.gift_locked(save, Heroes.GIFT_HERO):
		return {"text": "Beat the %s: a new hero joins you" % String(StageData.AREAS[0].boss), "go": [], "stage": Heroes.GIFT_STAGE}
	# MORE HEROES unlock with their shards (Heroes.UNLOCK_SHARDS) on the Heroes page: named when a hero's
	# shards are all in, once the first boss has given the second
	if su > Heroes.GIFT_STAGE:
		for hid in Heroes.pool():
			if not Heroes.owned(h, hid) and Heroes.can_afford(save, hid):
				return {"text": "A new hero can join: %s" % String(Heroes.ROSTER[hid].name), "go": ["NavGear", "gear_page", 0]}
	if Research.can_start_any(save):   # (not when the coins are short or everything is finished)
		return {"text": "The lab is free: start research", "go": [], "scene": "res://research_page.tscn"}
	# THE WEEKLY SPOTLIGHT (Spotlight, LONGEVITY-MAP.md 4c): the week's hero, owned but not on duty: one short line,
	# after every progress line above (levels, shards, base, a new hero, Today's Mission, the lab), before the stage
	# goal, and on one Home visit a day (review fix 2026-12-04: placed above "Level up" it held Home's goal line all
	# week, every week from stage 19)
	var spot := Spotlight.hero(save)
	if spot != "" and spot != id and Heroes.owned(h, spot) and not Heroes.ROSTER.get(spot, {}).is_empty() and (keep_spot or Spotlight.goal_due(save)):
		return {"text": "Spotlight: fly %s for %dx quests" % [String(Heroes.ROSTER[spot].name), Spotlight.QUEST_K], "go": ["NavGear", "gear_page", 0], "hero": spot, "spot": true}
	var st := stage_goal(int(save.get("stage_unlocked", 1)))
	if not st.is_empty():
		return st
	if lv >= cap and Heroes.tier(h, id) < Gates.MAX_STAR:
		return {"text": "%s: %s" % [hname, Heroes.why_not_evolve(h, id, save)], "go": ["NavGear", "gear_page", 0]}
	return endless_goal(save)

# an open base slot stands empty and he has the coins for a building he can put there (the Base opens after stage 5).
# The goal line names it, and after a loss so do the loss card's gold button (battle.gd _loss_fix) and the line first.
# Both open the Base tab ON that empty pod (root meta "base_slot", base_tab.gd refresh): its gold CHOOSE A BUILDING.
static func free_slot_build(save: Dictionary) -> bool:
	if free_slot(save) < 0:
		return false
	var bs := Base.read(save)
	for bid in Base.ORDER:
		if not Base.owned(bs, bid) and Base.can_build(save, bid):
			return int(save.get("coins", 0)) >= Base.cost_of(save, bid)   # (this save's own price: the first minutes, Base.cost_of)
	return false

# the first open base slot with nothing on it (-1 = none, or the Base is not open yet)
static func free_slot(save: Dictionary) -> int:
	if not Unlocks.open(save, "turrets"):
		return -1
	var su := int(save.get("stage_unlocked", 1))
	var bs := Base.read(save)
	for i in Base.SLOTS:
		if Base.slot_open(i, su) and String(bs.slots[i]) == "":
			return i
	return -1

# THE LINE NEVER ENDS ON A MODE THAT CANNOT GROW (LONGEVITY-MAP.md item 5, target 3; REVIEW-fz-modes.md). It used to
# end on beating your best in Horde, a mode built from his own stage that stopped growing. Now, once the stages and
# the hero's steps are done, it names what keeps growing: an Expedition under way or ready (the endless engine after
# stage 60), then the next first-time prize of Boss Rush or Horde (both built at one strength for everyone now, so
# every kit gain brings the next prize nearer; their ladders have no end), the two taking turns by day.
# HEAT (LONGEVITY-MAP.md item 6) joined in the integration of the freeze branches (REVIEW-fz-integrated.md): after
# an Expedition under way, one day in HEAT_GOAL_EVERY the line names the next Heat step still open (heat_goal), so
# the Expedition, Boss Rush and Horde lines keep their days too.
const HEAT_GOAL_EVERY := 3
static func endless_goal(save: Dictionary) -> Dictionary:
	if not Runs.active(save).is_empty():
		return {"text": "Your Expedition is waiting", "go": ["NavModes", "", 0]}
	var ht := heat_goal(save)
	if not ht.is_empty() and Promotion.day() % HEAT_GOAL_EVERY == 0:
		return ht
	if Runs.can_start(save):
		return {"text": "%s is open" % Runs.exp_title(Runs.open_n(save)).get_slice("  ·  ", 0), "go": ["NavModes", "", 0]}
	var rush := BossRush.open(save)
	var horde := Unlocks.open(save, "horde")
	if rush and (not horde or Promotion.day() % 2 == 0):
		return {"text": "Boss Rush: a prize at round %d" % BossRush.next_mile(save), "go": ["NavModes", "", 0]}
	return {"text": "Horde: a prize at wave %d" % Horde.next_mile(save), "go": ["NavModes", "", 0]}

# the first cleared planet with a Heat step still to clear: its next step. A tap opens the Campaign map on that
# planet's Heat sheet ("heat_planet", hub _on_goal -> stage_map), where + picks the open step and PLAY fights it:
# selecting the boss stage on Home alone replayed the step already picked, so the line could never be cleared
# (overnight modes review, finding 2). {} = none open.
static func heat_goal(save: Dictionary) -> Dictionary:
	if not Heat.open(save):
		return {}
	for a in mini(Heat.planets(), StageData.AREAS.size()):
		if Heat.cleared(save, a) and Heat.best(save, a) < Heat.MAX:
			return {"text": "Heat %d is open: %s" % [Heat.best(save, a) + 1, String(StageData.AREAS[a].name)], "go": [], "stage": Heat.boss_stage(a), "heat": true, "heat_planet": a}
	return {}

# roughly how hard a hero hits on `stage`: his level, his rarity step, and the planet's weakness
static func _punch(h: Dictionary, id: String, stage: int) -> float:
	return (1.0 + float(Heroes.PER_LEVEL.atk) * (Heroes.level(h, id) - 1)) * Gates.power_mult(Heroes.tier(h, id)) * Heroes.element_mult(Heroes.element_of(id), stage)

# the nearest thing a stage clear opens: "Clear stage 5: The Base + base slot 2"
static func stage_goal(stage_unlocked: int) -> Dictionary:
	var opens := {}   # stage -> what it opens
	for s in STAGE_OPENS:
		opens[int(s)] = String(STAGE_OPENS[s])
	for uid in Unlocks.UNLOCKS:
		var u: Dictionary = Unlocks.UNLOCKS[uid]
		# (a quiet one is not named: the Next card on Home names it; the goal line keeps the big ones, 2026-12-02)
		if u.has("stage") and not bool(u.get("quiet", false)) and not Unlocks.NOT_NEXT.has(String(uid)) and not opens.has(Unlocks.stage_of(String(uid))):
			opens[Unlocks.stage_of(String(uid))] = String(u.name)
	var slot_text := {}   # stage -> "base slot n"
	for i in Base.SLOT_OPENS_AFTER.size():
		var ms := int(Base.SLOT_OPENS_AFTER[i])
		slot_text[ms] = "base slot %d" % (i + 1)
		if opens.has(ms) and String(opens[ms]) == String(Unlocks.UNLOCKS.turrets.name):
			continue   # "Clear stage 5: The Base + base slot 2" said the same thing twice
		opens[ms] =(String(opens[ms]) + " + base slot %d" % (i + 1)) if opens.has(ms) else "base slot %d" % (i + 1)
	# a new planet after every 10th stage. The line names the planet and a base slot that opens with
	# it, nothing more: "Clear stage 10: Scrap Belt + game speed x1.5 + base slot 3" ran 411 px wide,
	# under Home's side buttons (first-hour review, 2026-11-25)
	for a in range(1, StageData.AREAS.size()):
		var ps := a * 10
		opens[ps] = String(StageData.AREAS[a].name) + ((" + " + String(slot_text[ps])) if slot_text.has(ps) else "")
	var best := 0
	for s in opens:
		if int(s) >= stage_unlocked and (best == 0 or int(s) < best):
			best = int(s)
	if best == 0 or best > StageData.MAX_STAGE:
		return {}
	return {"text": "Clear stage %d: %s" % [best, String(opens[best])], "go": [], "stage": best}

# something free waiting in the Store, and where it is: a free pod -> the Pods tab; a free pack -> Offers on that
# pack's own Supplies section (store.gd OLD_OFFERS: 1 This week, 2 This month; the Daily Pack heads Supplies). {} = nothing free.
static func free_store_go(save: Dictionary) -> Dictionary:
	var st: GDScript = load("res://store.gd")
	for t in Array(st.CHEST_ORDER):
		if bool(Dictionary(st.KEY_CHESTS[t]).get("free", false)) and int(st.free_left_s(save, "chest_" + String(t), int(st.DAY_S))) == 0:
			return {"text": "A free supply pod is waiting", "go": ["NavStore", "store_tab", 0]}
	var packs: Array = st.PACKS_FREE
	for i in packs.size():
		var p: Dictionary = packs[i]
		if int(st.free_left_s(save, "pack_" + String(p.id), int(p.every))) == 0:
			if String(p.id) == "daily":   # the Daily Pack sits at the top of Supplies since LONGEVITY-MAP.md item 7 (it opens there)
				return {"text": "A free pack is waiting", "go": ["NavStore", "store_tab", 2]}
			return {"text": "A free pack is waiting", "go": ["NavStore", "store_tab", 1], "offers": i}
	return {}
