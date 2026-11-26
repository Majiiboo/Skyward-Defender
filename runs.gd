class_name Runs
extends RefCounted
# EXPEDITION: the run (2026-11-10; IDEAS-overhaul.md 1, Rudy: "yes, start it"). Instead of one
# stage and back to Home, a RUN is STEPS stops across one planet. What you build carries from stop
# to stop: the power cards, the hero's health, the base's shield and hull. Lose a fight and the run
# is over; you keep the coins you picked up and collect a reward for how far you got. Beating the
# boss opens the next planet's expedition.
# THE STAR ROUTE (2026-11-26, Rudy: "a traveller mode ... stepping stones ... choose which path to
# take"): the stops are PLATFORMS on a branching map made once from the run's seed (run.map): a start
# platform, STEPS - 1 rows of two or three platforms and one boss platform. A platform links to one
# or two platforms of the next row, the lanes never cross, and from where he stands the hero may fly
# only along a lane. Kinds: fight, elite fight, healing station (rest), supply cache, field works,
# signal beacon (card: one of three power cards, carried like a card picked in a fight), boss.
# Each planet has ROUTES routes (I, II, III), each opened by winning the one before: tougher bugs,
# more elites, more coins and keys. Winning Route I opens the next planet (as before).
# It is a MODE beside the campaign (battle `run_mode`, counted as a trial: no stars, no stage unlocks).
# Save "run": the state below. Save "runs_won": {"<planet>": wins of Route I, "<planet>_<route>": wins}.

const RUN_FROM := 5          # opens once this stage is cleared
const STEPS := 8             # stops in a run; the last one is the boss
const KINDS := {
	"start":  {"name": "Landing pad", "text": "Where the route begins", "icon": "ic_base", "col": Color(0.6, 0.68, 0.8)},
	"fight":  {"name": "Fight", "text": "A short battle", "icon": "role_striker", "col": Color(0.31, 0.88, 1.0)},
	"elite":  {"name": "Elite fight", "text": "Tougher bugs, a card refresh if you win", "icon": "ic_elite", "col": Color(0.71, 0.55, 1.0)},
	"rest":   {"name": "Healing station", "text": "Hero +40% health, shield and hull +30%", "icon": "st_hp", "col": Color(0.44, 0.94, 0.72)},
	"supply": {"name": "Supply cache", "text": "Take one of two", "icon": "ic_pack", "col": Color(1.0, 0.78, 0.27)},
	"works":  {"name": "Field works", "text": "Build an upgrade onto the base", "icon": "ic_base", "col": Color(0.55, 0.8, 1.0)},
	"card":   {"name": "Signal beacon", "text": "Take one of three power cards", "icon": "st_xp", "col": Color(1.0, 0.56, 0.78)},
	"boss":   {"name": "Boss", "text": "The planet's boss", "icon": "ic_trial", "col": Color(1.0, 0.4, 0.45)},
}
const WAVES := {"fight": 4, "elite": 5, "boss": 3}
const ELITE_HP := 1.35
# what a supply cache offers on the map (two of these)
const CACHE := {
	"heal":    {"name": "Medkit", "text": "Hero heals to full", "icon": "st_hp"},
	"patch":   {"name": "Repair crew", "text": "Shield and hull to full", "icon": "st_def"},
	"refresh": {"name": "Spare deck", "text": "+2 card refreshes for the rest of the run", "icon": "ic_pack"},
	"coins":   {"name": "Bounty", "text": "A purse of coins", "icon": "ic_coin"},
}

# ROUTES PER WORLD: Route I is the Expedition as it was; II and III are the same planet with tougher
# bugs (ROUTE_HP on top of step_hp), more elite platforms on the map, and more coins and keys at the
# end. Crystals are NOT scaled (the economy review flagged Expedition crystals; Rudy decides).
const ROUTES := 3
const ROUTE_NAMES := ["I", "II", "III"]
const ROUTE_HP := [1.0, 1.35, 1.75]
const ROUTE_COINS := [1.0, 1.5, 2.0]

static func route_of(run: Dictionary) -> int:
	return clampi(int(run.get("route", 0)), 0, ROUTES - 1)

# FIELD WORKS (2026-11-10): the base is built up DURING a run. A Field works stop offers three
# of these; the one you take is bolted on for the rest of the run (run.boosts {id: n}, each up
# to UPGRADE_MAX times) and applied by battle _run_begin. Every route passes one in rows 3 and 6.
const UPGRADE_MAX := 3
const UPGRADES := {
	"bulwark":   {"name": "Bulwark", "text": "Shield +20%", "icon": "st_def", "per": 0.2},
	"armour":    {"name": "Armour belt", "text": "Hull +20%, base hits -8%", "icon": "ic_base", "per": 0.2},
	"guns":      {"name": "Gun racks", "text": "Hero damage +10%", "icon": "st_atk", "per": 0.1},
	"medic":     {"name": "Field medic", "text": "Hero health +15%", "icon": "st_hp", "per": 0.15},
	"capacitor": {"name": "Capacitor", "text": "Core Pulse and ability 15% sooner", "icon": "ic_energy", "per": 0.15},
	"salvage":   {"name": "Salvage rig", "text": "Coins +25%", "icon": "ic_coin", "per": 0.25},
}

static func boosts(run: Dictionary) -> Dictionary:
	var b = run.get("boosts", {})
	return b if typeof(b) == TYPE_DICTIONARY else {}

static func boost(run: Dictionary, id: String) -> int:
	return clampi(int(boosts(run).get(id, 0)), 0, UPGRADE_MAX)

# the seed of what a station offers: fixed by the run, the stop and the platform (two stations in one
# row do not offer the same)
static func _offer_seed(run: Dictionary, a: int, b: int) -> int:
	return int(run.get("seed", 1)) * a + int(run.get("step", 0)) * b + int(run.get("to", 0)) * 7

# the three a Field works stop offers (fixed by the seed and the stop; maxed ones are left out)
static func works_offers(run: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 53, 1543)
	var pool: Array = []
	for id in UPGRADES:
		if boost(run, String(id)) < UPGRADE_MAX:
			pool.append(id)
	var out: Array = []
	while out.size() < 3 and not pool.is_empty():
		var k: int = rng.randi() % pool.size()
		out.append(pool[k])
		pool.remove_at(k)
	return out

static func take_works(run: Dictionary, id: String) -> void:
	if UPGRADES.has(id) and boost(run, id) < UPGRADE_MAX:
		var b := boosts(run)
		b[id] = boost(run, id) + 1
		run["boosts"] = b
	_advance(run)

static func open(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RUN_FROM

# how many planets have an expedition: the ones you have reached in the campaign, and each needs
# Route I of the one before it won
static func planets_open(save: Dictionary) -> int:
	var reached := StageData.area_index(clampi(int(save.get("stage_unlocked", 1)), 1, StageData.MAX_STAGE)) + 1
	var won = save.get("runs_won", {})
	var n := 1
	while n < reached and typeof(won) == TYPE_DICTIONARY and int(won.get(str(n - 1), 0)) > 0:
		n += 1
	return clampi(n, 1, StageData.AREAS.size())

static func _win_key(planet: int, route: int) -> String:
	return str(planet) if route <= 0 else "%d_%d" % [planet, route]

static func wins(save: Dictionary, planet: int, route: int = 0) -> int:
	var won = save.get("runs_won", {})
	return int(won.get(_win_key(planet, route), 0)) if typeof(won) == TYPE_DICTIONARY else 0

# how many routes of a planet are open (1..ROUTES): each needs the one before it won
static func routes_open(save: Dictionary, planet: int) -> int:
	if DevTools.on:
		return ROUTES
	var n := 1
	while n < ROUTES and wins(save, planet, n - 1) > 0:
		n += 1
	return n

static func new_run(planet: int, run_seed: int, route: int = 0) -> Dictionary:
	var run := {"planet": planet, "route": clampi(route, 0, ROUTES - 1), "seed": run_seed, "step": 0, "hp": 1.0, "shield": 1.0, "hull": 1.0, "cards": {}, "boosts": {},
		"refreshes": 0, "alive": true, "won": false, "cleared": 0, "node": "", "claimed": false}
	ensure_map(run)
	return run

static func active(save: Dictionary) -> Dictionary:
	var r = save.get("run", {})
	return r if typeof(r) == TYPE_DICTIONARY and r.has("planet") and not bool(r.get("claimed", false)) else {}

# ------------------------------------------------------------------ THE MAP
# run.map = rows, bottom to top: row 0 = [start], rows 1 .. STEPS - 1 = two or three platforms, row
# STEPS = [boss]. A platform = {"k": kind, "to": [indexes in the next row]}. The hero stands on
# platform run.at of row run.step (step = stops cleared); run.path = the index he stood on in each row.
# RULES (smoke checks them over 200 seeds):
#   - lanes never cross; a platform has one or two lanes onward (the start: one to every platform of row 1)
#     and every platform has a lane into it: every path reaches the boss
#   - row 1 has a plain fight; rows 1 and 4 are fights only (so every path fights at least three times)
#   - rows 3 and 6 hold a Field works and row 7 a Healing station, each linked from EVERY platform of
#     the row before, so no path loses the choice
#   - rows 2 and 5 hold something to fight; no row is made only of elites; a station kind is never
#     twice in one row
const ROW_WORKS := [3, 6]
const ROW_REST := 7
const ROW_COMBAT := [1, 4]

static func build_map(run_seed: int, route: int = 0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 9176 + route * 486187 + 17
	var sizes: Array = [1]
	for r in range(1, STEPS):
		sizes.append(3 if rng.randf() < 0.55 else 2)
	sizes.append(1)
	var rows: Array = []
	var hubs: Array = []
	for r in sizes.size():
		var n: int = sizes[r]
		var hub := -1
		if ROW_WORKS.has(r) or r == ROW_REST:
			hub = 1 if n == 3 else rng.randi() % 2
		hubs.append(hub)
		var kinds := _row_kinds(r, n, hub, rng, route)
		var row: Array = []
		for k in kinds:
			row.append({"k": k, "to": []})
		rows.append(row)
	for r in range(sizes.size() - 1):
		var tos := _link(int(sizes[r]), int(sizes[r + 1]), int(hubs[r + 1]), rng)
		for i in tos.size():
			rows[r][i]["to"] = tos[i]
	return rows

static func _row_kinds(r: int, n: int, hub: int, rng: RandomNumberGenerator, route: int) -> Array:
	if r == 0:
		return ["start"]
	if r >= STEPS:
		return ["boss"]
	var out: Array = []
	for i in n:
		out.append("")
	var pool: Array
	if ROW_COMBAT.has(r):
		pool = ["fight", "fight", "elite"]
	elif r == ROW_REST:
		pool = ["elite", "elite", "supply", "card", "fight"]
	elif ROW_WORKS.has(r):
		pool = ["fight", "fight", "elite", "supply", "card", "rest"]
	else:
		pool = ["fight", "fight", "elite", "rest", "supply", "card"]
	for i in route:   # the harder routes carry more elites
		pool.append("elite")
	var lead := ""
	if hub >= 0:
		out[hub] = "works" if ROW_WORKS.has(r) else "rest"
	else:
		lead = "fight" if (r == 1 or rng.randf() < 0.65) else "elite"   # there is always something to fight
		out[rng.randi() % n] = lead
	for i in n:
		if String(out[i]) != "":
			continue
		var guard := 0
		var k := "fight"
		while guard < 30:
			guard += 1
			k = String(pool[rng.randi() % pool.size()])
			if is_fight(k) or not out.has(k):   # a station kind once a row; fights may repeat
				break
			k = "fight"
		out[i] = k
	var fights := 0
	var elites := 0
	for k in out:
		if String(k) == "elite":
			elites += 1
		if String(k) == "fight":
			fights += 1
	if ROW_COMBAT.has(r) and fights == 0:
		out[rng.randi() % n] = "fight"
	elif elites == n:
		out[rng.randi() % n] = "fight"
	return out

# the lanes from a row of `a` platforms to a row of `b`: a staircase walk from (0, 0) to (a - 1, b - 1)
# so that no two lanes cross and every platform is on one. `hub` >= 0: every platform of the lower row
# gets a lane to that one.
static func _link(a: int, b: int, hub: int, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for i in a:
		out.append([])
	if a == 1:
		for j in b:
			out[0].append(j)
		return out
	if b == 1:
		for i in a:
			out[i].append(0)
		return out
	if hub >= 0:
		for j in range(0, hub + 1):
			out[0].append(j)
		for i in range(1, a):
			out[i].append(hub)
		for j in range(hub + 1, b):
			out[a - 1].append(j)
		return out
	for attempt in 60:
		for i in a:
			out[i] = []
		var ci := 0
		var cj := 0
		out[0].append(0)
		var edges := 1
		while ci < a - 1 or cj < b - 1:
			var can_d := ci < a - 1 and cj < b - 1
			var roll := rng.randf()
			if can_d and roll < 0.34:
				ci += 1
				cj += 1
			elif ci < a - 1 and (cj >= b - 1 or roll < 0.67):
				ci += 1
			else:
				cj += 1
			out[ci].append(cj)
			edges += 1
		var ok := edges > maxi(a, b)   # at least one platform with a real choice, or one reached two ways
		for i2 in a:
			if out[i2].size() > 2:
				ok = false
		if ok:
			return out
	for i in a:   # (never reached in 200 seeds x 3 routes: a plain fallback that keeps the rules)
		out[i] = [mini(i, b - 1)]
	if b > a:
		out[a - 1].append(b - 1)
	return out

# the map of a run, made if it is missing (an old save with a run under way: the hero is put on the
# row his step says, on a platform a path from the start reaches). Returns true when it changed the run.
static func ensure_map(run: Dictionary) -> bool:
	var m = run.get("map")
	if m is Array and m.size() == STEPS + 1 and run.has("at") and run.get("path") is Array:
		return false
	run["map"] = build_map(int(run.get("seed", 1)), route_of(run))
	var path: Array = [0]
	var at := 0
	for r in range(mini(int(run.get("step", 0)), STEPS)):
		var to: Array = run.map[r][at].to
		at = int(to[0]) if not to.is_empty() else 0
		path.append(at)
	run["at"] = at
	run["path"] = path
	return true

static func rows(run: Dictionary) -> Array:
	ensure_map(run)
	return run.map

static func kind_at(run: Dictionary, row: int, i: int) -> String:
	var m := rows(run)
	if row < 0 or row >= m.size() or i < 0 or i >= m[row].size():
		return ""
	return String(m[row][i].get("k", "fight"))

# the platforms of the next row he may fly to from where he stands (indexes)
static func links(run: Dictionary) -> Array:
	var m := rows(run)
	var step := int(run.get("step", 0))
	if step < 0 or step >= m.size() - 1:
		return []
	var at := clampi(int(run.get("at", 0)), 0, m[step].size() - 1)
	var out: Array = []
	for j in m[step][at].get("to", []):
		out.append(int(j))   # (a save read back from JSON holds floats)
	return out

static func can_go(run: Dictionary, i: int) -> bool:
	return bool(run.get("alive", true)) and links(run).has(i)

# he flies to platform i of the next row: the stop is his now (run.to, run.node). Returns its kind, "" = no lane
static func go(run: Dictionary, i: int) -> String:
	if not can_go(run, i):
		return ""
	var k := kind_at(run, int(run.get("step", 0)) + 1, i)
	run["to"] = i
	run["node"] = k
	return k

# the first linked platform of a kind (-1 = none): for the checks and the old "take this kind" callers
static func link_of_kind(run: Dictionary, kind: String) -> int:
	for j in links(run):
		if kind_at(run, int(run.get("step", 0)) + 1, int(j)) == kind:
			return int(j)
	return -1

# the kinds of stop on offer: at the hero's own stop the platforms he can reach, for any other stop
# every platform of that row (kept for the checks that read a run stop by stop)
static func nodes(run: Dictionary, step: int) -> Array:
	var out: Array = []
	if step == int(run.get("step", 0)):
		for j in links(run):
			out.append(kind_at(run, step + 1, int(j)))
		return out
	var m := rows(run)
	if step + 1 >= 0 and step + 1 < m.size():
		for p in m[step + 1]:
			out.append(String(p.get("k", "fight")))
	return out

static func is_fight(kind: String) -> bool:
	return WAVES.has(kind)

# the campaign stage a fight is built from: it climbs through the planet; the boss is the planet's
static func stage_for(run: Dictionary, kind: String) -> int:
	var base := int(run.get("planet", 0)) * 10
	if kind == "boss":
		return clampi(base + 10, 1, StageData.MAX_STAGE)
	var s := base + 1 + int(run.get("step", 0))
	if s - base >= 5:
		s += 1   # the 5th stage of a planet is its mini-boss stage: skipped, so no two stops share a stage
	return clampi(s, 1, StageData.MAX_STAGE)

# the bugs toughen as the run goes on, because your cards do too: +STEP_HP a stop
const STEP_HP := 0.17
const RUN_HP := 1.1          # and a run's bugs start tougher than the campaign's: it was too gentle (2026-11-10)
const WORKS_STEP := 2        # this stop and the one three later (0-based) always offer a Field works (= ROW_WORKS - 1)
static func step_hp(run: Dictionary) -> float:
	return RUN_HP * (1.0 + STEP_HP * int(run.get("step", 0))) * float(ROUTE_HP[route_of(run)])

# a run's fights are short: the first waves of the stage; the boss fight is its last waves
static func trim_waves(waves: Array, kind: String) -> Array:
	var n := int(WAVES.get(kind, 4))
	if waves.size() <= n:
		return waves
	return waves.slice(waves.size() - n) if kind == "boss" else waves.slice(0, n)

# a stop that is not a fight, resolved on the map; `choice` = which supply offer
static func cache_offers(run: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 31, 977)
	var ids: Array = CACHE.keys()
	var a: int = rng.randi() % ids.size()
	var b: int = (a + 1 + rng.randi() % (ids.size() - 1)) % ids.size()
	return [ids[a], ids[b]]

static func take_rest(run: Dictionary) -> void:
	run["hp"] = minf(float(run.get("hp", 1.0)) + 0.4, 1.0)
	run["shield"] = minf(float(run.get("shield", 1.0)) + 0.3, 1.0)
	run["hull"] = minf(float(run.get("hull", 1.0)) + 0.3, 1.0)
	_advance(run)

static func take_cache(save: Dictionary, run: Dictionary, id: String) -> void:
	match id:
		"heal": run["hp"] = 1.0
		"patch":
			run["shield"] = 1.0
			run["hull"] = 1.0
		"refresh": run["refreshes"] = int(run.get("refreshes", 0)) + 2
		"coins": Progress.grant(save, {"coins": cache_coins(run)})
	_advance(run)

static func cache_coins(run: Dictionary) -> int:
	return 150 + 60 * (int(run.get("planet", 0)) + 1) * (int(run.get("step", 0)) + 1)

# SIGNAL BEACON (2026-11-26): three power cards, take one. It goes into run.cards exactly as a card
# picked in a fight does (battle _run_begin puts run.cards back through _pick_card at the start of
# every fight that follows, so it also counts toward the "any three hero cards" evolution pick there).
# Drawn with the fight's own rules for the hero on duty at his level: never an evolution or a bond,
# never a base card (those need their building standing in a fight).
static func card_levels(run: Dictionary) -> Dictionary:
	var out := {}
	var c = run.get("cards", {})
	if typeof(c) == TYPE_DICTIONARY:
		for id in c:
			out[String(id)] = int(c[id])
	return out

static func card_offers(save: Dictionary, run: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 131, 2203)
	var h := Heroes.read(save)
	var hero := Heroes.selected(h)
	var lvl := 99 if DevTools.on else Heroes.level(h, hero)
	return Cards.draw(card_levels(run), 3, rng, 1 + mini(int(run.get("step", 0)), 6), false, [], hero, Talents.count(save), lvl)

static func take_card(run: Dictionary, id: String) -> void:
	if Cards.CARDS.has(id):
		var c := card_levels(run)
		if int(c.get(id, 0)) < int(Cards.CARDS[id].max):
			c[id] = int(c.get(id, 0)) + 1
		run["cards"] = c
	_advance(run)

# the stop is done: he stands on the platform he flew to (run.to; without one, the first lane)
static func _advance(run: Dictionary) -> void:
	var ln := links(run)
	if not ln.is_empty():
		var to := int(run.get("to", ln[0]))
		if not ln.has(to):
			to = int(ln[0])
		run["at"] = to
		var path: Array = run.get("path", [0])
		path.append(to)
		run["path"] = path
	run.erase("to")
	run["step"] = int(run.get("step", 0)) + 1
	run["cleared"] = int(run.get("cleared", 0)) + 1
	run["node"] = ""

# the battle reports a fight: the state it ended in carries on, or the run ends
static func fight_done(run: Dictionary, won: bool, hp_share: float, shield_share: float, hull_share: float, cards: Dictionary) -> void:
	if not won:
		run["alive"] = false
		run["node"] = ""
		return
	run["hp"] = clampf(hp_share, 0.05, 1.0)
	run["shield"] = clampf(shield_share, 0.0, 1.0)
	run["hull"] = clampf(hull_share, 0.05, 1.0)
	run["cards"] = cards.duplicate()
	if String(run.get("node", "")) == "elite":
		run["refreshes"] = int(run.get("refreshes", 0)) + 1
	if String(run.get("node", "")) == "boss":
		run["won"] = true
		run["alive"] = false
	_advance(run)

static func over(run: Dictionary) -> bool:
	return not run.is_empty() and not bool(run.get("alive", true))

# what the run pays when it ends: by how many stops were cleared, more on later planets; the boss
# adds a prize. Routes II and III: coins x1.5 / x2, one more Uncommon key a route (from three stops),
# one more Epic key a route on a win. CRYSTALS ARE THE SAME ON EVERY ROUTE (not new income).
static func reward(run: Dictionary) -> Dictionary:
	var n := int(run.get("cleared", 0))
	var p := int(run.get("planet", 0)) + 1
	var rt := route_of(run)
	var out := {"coins": roundi(120 * n * p * float(ROUTE_COINS[rt]))}
	if n >= 3:
		out["key_u"] = 1 + (1 if n >= 6 else 0) + rt
	if bool(run.get("won", false)):
		out["crystals"] = 20 + 10 * p
		out["key_e"] = 1 + rt
	return out

# collect the reward of a finished run; returns it ({} = nothing to collect)
static func collect(save: Dictionary) -> Dictionary:
	var run := active(save)
	if run.is_empty() or not over(run):
		return {}
	var r := reward(run)
	Progress.grant(save, r)
	if bool(run.get("won", false)):
		var won = save.get("runs_won", {})
		if typeof(won) != TYPE_DICTIONARY:
			won = {}
		var key := _win_key(int(run.planet), route_of(run))
		won[key] = int(won.get(key, 0)) + 1
		save["runs_won"] = won
	run["claimed"] = true
	save["run"] = run
	return r
