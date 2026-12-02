class_name RouteCards
extends RefCounted
# EXPEDITION CARDS (2026-11-27, Rudy: "power cards here actually mean something ... a new set that
# increase exponentially, because you're not going to be collecting XP gems ... if you collect enough
# of them you'll be very strong, or able to defend and heal; if you don't, you're significantly
# weaker ... common, uncommon, epic, legendary").
# In an Expedition a fight drops no XP gems and opens no card picks: ALL POWER COMES FROM THE PLATFORMS.
# This is the deck they pay from, in four tiers with the game's rarity colours. Every card is built from
# an effect the fight already has, put on at the start of each fight (battle _run_begin):
#   "stat"  numbers the fight multiplies or adds (stats): dmg, rate, hp, shield, hull x ; crit, dr + ; coins, ult, pulse x
#   "card"  levels of a CAMPAIGN card or an EVOLUTION, replayed through the fight's own _pick_card (fight_cards)
#   "after" what a won fight mends on the map (Runs.fight_done): hp / shield as a share
#   "wind"  Second Wind (the fight's own: the blow that would finish him heals him instead, once a fight)
#   "life"  one more life, at once
# STACKING MULTIPLIES (1.2 x 1.2 ...): "max" = how many of one card can be held. THE CAPS, where a
# number would break the fight: fire rate x RATE_CAP in all, crit chance + CRIT_CAP, base hits - DR_CAP,
# ability no sooner than x ULT_CAP. A legendary is held once. Never offered: a card at its max, a
# legendary already held, Core Pulse cards before the Core Pulse is open.
# run.rc = {id: how many held} (its presence also says "this attempt plays by the new rules": an
# attempt begun before them has no run.rc and keeps levelling inside its fights until it ends).
# WHO GIVES WHAT (offers): a won fight = commons, one slot may be an uncommon; an elite = uncommons, one
# slot may be an epic, and he takes TWO of the three; a stage's final platform = epics, one slot may be
# a legendary; a CHAMPION = legendaries; a Signal beacon = a free pick, uncommon-leaning.

const TIERS := ["common", "uncommon", "epic", "legendary"]
const TIER_NAME := {"common": "Common", "uncommon": "Uncommon", "epic": "Epic", "legendary": "Legendary"}
const RATE_CAP := 3.0
const CRIT_CAP := 0.6
const DR_CAP := 0.6
const ULT_CAP := 0.4

const CARDS := {
	# ---- COMMON: one number each
	"c_dmg":    {"tier": "common", "name": "Sharpened Rounds", "text": "Hero damage +20%", "pic": "st_atk", "stat": {"dmg": 1.2}, "max": 6},
	"c_rate":   {"tier": "common", "name": "Quick Hands", "text": "Fire rate +15%", "pic": "st_rate", "stat": {"rate": 1.15}, "max": 5},
	"c_hp":     {"tier": "common", "name": "Flight Suit", "text": "Hero health +25%", "pic": "st_hp", "stat": {"hp": 1.25}, "max": 6},
	"c_shield": {"tier": "common", "name": "Shield Cells", "text": "Shield +35%", "pic": "st_def", "stat": {"shield": 1.35}, "max": 6},
	"c_hull":   {"tier": "common", "name": "Hull Braces", "text": "Hull +35%", "pic": "ic_base", "stat": {"hull": 1.35}, "max": 6},
	"c_crit":   {"tier": "common", "name": "Keen Eye", "text": "Crit chance +10%", "pic": "st_crit", "stat": {"crit": 0.1}, "max": 4},
	"c_coins":  {"tier": "common", "name": "Prospector", "text": "Coins +40%", "pic": "ic_coin", "stat": {"coins": 1.4}, "max": 3},
	# (Quick Charge, "ability 20% sooner", taken out 2026-12-02, Rudy: no cooldown card; ability speed is to come
	# from levelling the hero, weapon, buildings and drone. "ult" and ULT_CAP stay for any later source.)
	# ---- UNCOMMON: bigger, or two levels of a campaign card that changes the shot
	"u_dmg":    {"tier": "uncommon", "name": "Heavy Rounds", "text": "Hero damage +40%", "pic": "st_atk", "stat": {"dmg": 1.4}, "max": 5},
	"u_rate":   {"tier": "uncommon", "name": "Rapid Feed", "text": "Fire rate +30%", "pic": "st_rate", "stat": {"rate": 1.3}, "max": 3},
	"u_heal":   {"tier": "uncommon", "name": "Field Dressing", "text": "After each fight won: hero +10% health, shield +10%", "pic": "st_hp", "after": {"hp": 0.1, "shield": 0.1}, "max": 4},
	"u_mend":   {"tier": "uncommon", "name": "Shield Weave", "text": "Shield mends 1% a second", "card": {"shield_recharge": 1}, "max": 3},
	"u_guard":  {"tier": "uncommon", "name": "Bulkheads", "text": "Base hits -25%", "pic": "st_def", "stat": {"dr": 0.25}, "max": 3},
	"u_pierce": {"tier": "uncommon", "name": "Piercing Rounds", "text": "Two levels at once", "card": {"piercing_rounds": 2}, "max": 2},
	"u_burst":  {"tier": "uncommon", "name": "Burst Fire", "text": "Two levels at once", "card": {"burst_fire": 2}, "max": 2},
	"u_split":  {"tier": "uncommon", "name": "Split Shot", "text": "Two levels at once", "card": {"split_shot": 2}, "max": 2},
	"u_chain":  {"tier": "uncommon", "name": "Chain Spark", "text": "Two levels at once", "card": {"chain_spark": 2}, "max": 2},
	"u_seeker": {"tier": "uncommon", "name": "Seeker", "text": "Two levels at once", "card": {"seeker": 2}, "max": 2},
	"u_rico":   {"tier": "uncommon", "name": "Ricochet", "text": "Two levels at once", "card": {"ricochet": 2}, "max": 2},
	"u_shrap":  {"tier": "uncommon", "name": "Shrapnel", "text": "Two levels at once", "card": {"shrapnel": 2}, "max": 2},
	# ---- EPIC: a campaign card at its top level at once (its overcharge with it), or a strong special
	"e_pierce": {"tier": "epic", "name": "Piercing Rounds MAX", "text": "Its top level at once", "card": {"piercing_rounds": 5}, "max": 1},
	"e_burst":  {"tier": "epic", "name": "Burst Fire MAX", "text": "Its top level at once", "card": {"burst_fire": 5}, "max": 1},
	"e_chain":  {"tier": "epic", "name": "Chain Spark MAX", "text": "Its top level at once", "card": {"chain_spark": 5}, "max": 1},
	"e_split":  {"tier": "epic", "name": "Split Shot MAX", "text": "Its top level at once", "card": {"split_shot": 5}, "max": 1},
	"e_wind":   {"tier": "epic", "name": "Second Wind", "text": "Once a fight, a killing blow heals him to half instead", "pic": "st_hp", "wind": 1, "max": 1},
	"e_medic":  {"tier": "epic", "name": "Field Medic MAX", "text": "1% health back every 1.5 seconds", "card": {"field_medic": 3}, "max": 1},
	"e_pulse":  {"tier": "epic", "name": "Twin Capacitors", "text": "Core Pulse twice as often", "pic": "ic_energy", "stat": {"pulse": 0.5}, "max": 1, "needs": "pulse"},
	"e_life":   {"tier": "epic", "name": "Spare Wings", "text": "One more life", "pic": "ic_rank", "life": 1, "max": 1},
	"e_shell":  {"tier": "epic", "name": "Fortress", "text": "Shield, hull and hero health +60%", "pic": "st_def", "stat": {"shield": 1.6, "hull": 1.6, "hp": 1.6}, "max": 2},
	# ---- LEGENDARY: an evolution granted outright (the ones that work standing alone), and the hero's own
	"l_storm":   {"tier": "legendary", "name": "Storm Volley", "text": "", "card": {"storm_volley": 1}, "max": 1},
	"l_rail":    {"tier": "legendary", "name": "Railshot", "text": "", "card": {"railstorm": 1}, "max": 1},
	"l_thunder": {"tier": "legendary", "name": "Thunder Lance", "text": "", "card": {"thunder_lance": 1}, "max": 1},
	"l_hunter":  {"tier": "legendary", "name": "Hunter Swarm", "text": "", "card": {"gem_barrage": 1}, "max": 1},
	"l_cluster": {"tier": "legendary", "name": "Cluster Storm", "text": "", "card": {"cluster_storm": 1}, "max": 1},
	"l_prism":   {"tier": "legendary", "name": "Prism Shot", "text": "", "card": {"prism_shot": 1}, "max": 1},
	"l_sig":     {"tier": "legendary", "name": "Signature", "text": "", "card": {"sig_*": 1}, "max": 1},
}

static func on(run: Dictionary) -> bool:
	return run.get("rc") is Dictionary

static func held(run: Dictionary) -> Dictionary:
	var out := {}
	var h = run.get("rc", {})
	if h is Dictionary:
		for id in h:
			if CARDS.has(id) and int(h[id]) > 0:
				out[String(id)] = int(h[id])
	return out

static func count(run: Dictionary) -> int:
	var n := 0
	var h := held(run)
	for id in h:
		n += int(h[id])
	return n

static func tier_of(id: String) -> String:
	return String(CARDS[id].tier) if CARDS.has(id) else "common"

static func tier_color(tier: String) -> Color:
	return UIKit.RARITY.get(tier, UIKit.RARITY["common"])

# how many cards of each tier he holds: {"common": n, ...}
static func tiers_held(run: Dictionary) -> Dictionary:
	var out := {"common": 0, "uncommon": 0, "epic": 0, "legendary": 0}
	var h := held(run)
	for id in h:
		out[tier_of(String(id))] += int(h[id])
	return out

# the campaign card or evolution a card grants ("" = none), the hero's own for the signature
static func grant_id(id: String, hero: String) -> String:
	var c: Dictionary = CARDS.get(id, {}).get("card", {})
	for k in c:
		return ("sig_" + hero) if String(k) == "sig_*" else String(k)
	return ""

static func name_of(id: String, hero: String = "rook") -> String:
	if id == "l_sig":
		return String(Cards.def("sig_" + hero).get("name", "Signature"))
	return String(CARDS.get(id, {}).get("name", id))

# its one line: a legendary says what its evolution does (the campaign's own words)
static func text_of(id: String, hero: String = "rook") -> String:
	var t := String(CARDS.get(id, {}).get("text", ""))
	if t == "" and grant_id(id, hero) != "":
		t = String(Cards.def(grant_id(id, hero)).get("desc", ""))
	return t

# its picture: the granted card's own emblem, else a stat icon (a file path the fight's card lookup, or UIKit.ic, understands)
static func tex_of(id: String, hero: String = "rook") -> Texture2D:
	var g := grant_id(id, hero)
	if g != "":
		return load("res://battle.gd").card_tex_of(g)
	return UIKit.ic(String(CARDS.get(id, {}).get("pic", "st_atk")))

static func can_take(run: Dictionary, id: String, save: Dictionary = {}) -> bool:
	if not CARDS.has(id):
		return false
	var c: Dictionary = CARDS[id]
	if int(held(run).get(id, 0)) >= int(c.max):
		return false
	if String(c.get("needs", "")) == "pulse" and not (DevTools.on or int(save.get("stage_unlocked", 1)) > PULSE_STAGE):
		return false
	var g: Dictionary = c.get("card", {})
	for k in g:   # a campaign card already at its top through other cards: nothing left to give
		if String(k) != "sig_*" and Cards.CARDS.has(String(k)) and int(_levels(run).get(String(k), 0)) >= int(Cards.CARDS[String(k)].max):
			return false
	return true

const PULSE_STAGE := 7   # (battle PULSE_FROM: the Core Pulse opens once this stage is cleared)

static func take(run: Dictionary, id: String) -> bool:
	if not CARDS.has(id) or int(held(run).get(id, 0)) >= int(CARDS[id].max):
		return false
	var h := held(run)
	h[id] = int(h.get(id, 0)) + 1
	run["rc"] = h
	if CARDS[id].has("life"):
		run["lives"] = int(run.get("lives", Runs.LIVES)) + int(CARDS[id].life)
	return true

# ---- what the fight is given
static func _levels(run: Dictionary) -> Dictionary:
	var out := {}
	var h := held(run)
	for id in h:
		var g: Dictionary = CARDS[id].get("card", {})
		for k in g:
			out[String(k)] = int(out.get(String(k), 0)) + int(g[k]) * int(h[id])
	return out

# the campaign cards and evolutions to replay at the start of a fight: {id: levels}, never past a card's top
static func fight_cards(run: Dictionary, hero: String) -> Dictionary:
	var out := {}
	var lv := _levels(run)
	for k in lv:
		var id := ("sig_" + hero) if String(k) == "sig_*" else String(k)
		if Cards.CARDS.has(id):
			out[id] = mini(int(lv[k]), int(Cards.CARDS[id].max))
		elif Cards.FUSIONS.has(id):
			out[id] = 1
	return out

# the numbers of a fight: multipliers (dmg, rate, hp, shield, hull, coins, ult, pulse), sums (crit, dr), wind
static func stats(run: Dictionary) -> Dictionary:
	var st := {"dmg": 1.0, "rate": 1.0, "hp": 1.0, "shield": 1.0, "hull": 1.0, "coins": 1.0, "ult": 1.0, "pulse": 1.0, "crit": 0.0, "dr": 0.0, "wind": 0}
	var h := held(run)
	for id in h:
		var c: Dictionary = CARDS[id]
		var s: Dictionary = c.get("stat", {})
		for k in s:
			if String(k) in ["crit", "dr"]:
				st[k] = float(st[k]) + float(s[k]) * int(h[id])
			else:
				st[k] = float(st[k]) * pow(float(s[k]), int(h[id]))
		st["wind"] = maxi(int(st.wind), int(c.get("wind", 0)))
	st["rate"] = minf(float(st.rate), RATE_CAP)
	st["crit"] = minf(float(st.crit), CRIT_CAP)
	st["dr"] = minf(float(st.dr), DR_CAP)
	st["ult"] = maxf(float(st.ult), ULT_CAP)
	return st

# what a won fight mends on the map: {"hp": share, "shield": share}
static func after(run: Dictionary) -> Dictionary:
	var out := {"hp": 0.0, "shield": 0.0}
	var h := held(run)
	for id in h:
		var a: Dictionary = CARDS[id].get("after", {})
		for k in a:
			out[k] = float(out[k]) + float(a[k]) * int(h[id])
	return out

# ---- who gives what
# how many of the three he takes, by the stop he won
static func picks_for(kind: String) -> int:
	return 2 if kind == "elite" else 1

# the tier of each of the three slots, by the stop: the base tier, and ONE slot that may be a tier better
const UP_CHANCE := {"fight": 0.35, "elite": 0.3, "boss": 0.15}
static func slot_tiers(kind: String, rng: RandomNumberGenerator) -> Array:
	match kind:
		"champ":
			return ["legendary", "legendary", "legendary"]
		"card":   # the Signal beacon: uncommon-leaning
			var out: Array = []
			for i in 3:
				out.append("uncommon" if rng.randf() < 0.7 else "common")
			return out
	var base := "common" if kind == "fight" else ("uncommon" if kind == "elite" else "epic")
	var tiers: Array = [base, base, base]
	if rng.randf() < float(UP_CHANCE.get(kind, 0.0)):
		tiers[rng.randi() % 3] = String(TIERS[mini(TIERS.find(base) + 1, TIERS.size() - 1)])
	return tiers

# three different cards for a stop of `kind` (fewer when the deck has run dry: a tier with nothing left
# to give hands its slot to the tier below, then above)
static func offers(save: Dictionary, run: Dictionary, kind: String, offer_seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = offer_seed
	var out: Array = []
	for tier in slot_tiers(kind, rng):
		var ti := TIERS.find(String(tier))
		var order: Array = [ti]
		for k in range(ti - 1, -1, -1):
			order.append(k)
		for k in range(ti + 1, TIERS.size()):
			order.append(k)
		for t in order:
			var pool: Array = []
			for id in CARDS:
				if String(CARDS[id].tier) == String(TIERS[t]) and not out.has(id) and can_take(run, String(id), save):
					pool.append(id)
			if not pool.is_empty():
				out.append(String(pool[rng.randi() % pool.size()]))
				break
	return out

# the list for the page: [{id, n, tier}] best tier first
static func list(run: Dictionary) -> Array:
	var out: Array = []
	var h := held(run)
	for t in range(TIERS.size() - 1, -1, -1):
		for id in CARDS:
			if h.has(id) and String(CARDS[id].tier) == String(TIERS[t]):
				out.append({"id": String(id), "n": int(h[id]), "tier": String(TIERS[t])})
	return out
