class_name Runs
extends RefCounted
# EXPEDITION: the run (2026-11-10; IDEAS-overhaul.md 1, Rudy: "yes, start it"). Instead of one
# stage and back to Home, a RUN is STEPS stops across one planet. What you build carries from stop
# to stop: the power cards, the hero's health, the base's shield and hull. Lose a fight and the run
# is over; you keep the coins you picked up and collect a reward for how far you got. Beating the
# boss opens the next planet's expedition.
# THE STAR ROUTE (2026-11-26, Rudy: "a traveller mode ... stepping stones ... choose which path to
# take"): the stops are PLATFORMS on a branching map made once from the run's seed (run.map): a start
# platform, STEPS - 1 rows of three platforms (THREE LANES: danger, standard, safe; see THE MAP) and
# one boss platform. A platform links straight up its lane and, at a few places, across to the lane
# beside it; from where he stands the hero may fly only along a link. Kinds: fight, elite fight (a
# win pays an ELITE PRIZE), healing station (rest; ONE a map), supply cache, field works, signal
# beacon (card: one of three power cards, carried like a card picked in a fight), boss.
# Each planet has ROUTES routes (I, II, III), each opened by winning the one before: tougher bugs,
# more coins and keys. Winning Route I opens the next planet (as before).
# It is a MODE beside the campaign (battle `run_mode`, counted as a trial: no stars, no stage unlocks).
# Save "run": the state below. Save "runs_won": {"<planet>": wins of Route I, "<planet>_<route>": wins}.

const RUN_FROM := 5          # opens once this stage is cleared
const STEPS := 8             # stops in a run; the last one is the boss
const KINDS := {
	"start":  {"name": "Landing pad", "text": "Where the route begins", "icon": "ic_base", "col": Color(0.6, 0.68, 0.8)},
	"fight":  {"name": "Fight", "text": "A short battle", "icon": "role_striker", "col": Color(0.31, 0.88, 1.0)},
	"elite":  {"name": "Elite fight", "text": "Tougher bugs. Win: a prize card, +2 levels", "icon": "ic_elite", "col": Color(0.71, 0.55, 1.0)},
	"rest":   {"name": "Healing station", "text": "The only one. Hero +40%, base +30%", "icon": "st_hp", "col": Color(0.44, 0.94, 0.72)},
	"supply": {"name": "Supply cache", "text": "Take one of two", "icon": "ic_pack", "col": Color(1.0, 0.78, 0.27)},
	"works":  {"name": "Field works", "text": "Build an upgrade onto the base", "icon": "ic_base", "col": Color(0.55, 0.8, 1.0)},
	"card":   {"name": "Signal beacon", "text": "Take one of three power cards", "icon": "st_xp", "col": Color(1.0, 0.56, 0.78)},
	"boss":   {"name": "Boss", "text": "The planet's boss", "icon": "ic_trial", "col": Color(1.0, 0.4, 0.45)},
}
const WAVES := {"fight": 4, "elite": 5, "boss": 3}
static var ELITE_HP := 2.7          # tuned with ELITE_UP and BOSS_HP by whole-route autopilot runs, 2026-11-27 (was 1.35: an elite never cost a run)
# what a supply cache offers on the map (two of these). HEALING IS RARE (2026-11-27): the two mending
# offers are PARTIAL (they were "to full") and a cache never offers both of them: the one Healing
# station stays the only big mend on a route.
const CACHE_HEAL := 0.25     # Medkit: this share of the hero's health back
const CACHE_PATCH := 0.2     # Repair crew: this share of the shield and of the hull back
const REST_HP := 0.4         # the Healing station
const REST_BASE := 0.3
const CACHE := {
	"heal":    {"name": "Medkit", "text": "Hero +25% health", "icon": "st_hp"},
	"patch":   {"name": "Repair crew", "text": "Shield and hull +20%", "icon": "st_def"},
	"refresh": {"name": "Spare deck", "text": "+2 card refreshes for the rest of the run", "icon": "ic_pack"},
	"coins":   {"name": "Bounty", "text": "A purse of coins", "icon": "ic_coin"},
}

# ROUTES PER WORLD: Route I is the Expedition as it was; II and III are the same planet with tougher
# bugs (ROUTE_HP on top of step_hp), a danger lane that opens with an elite more often, and more coins and keys at the
# end. Crystals are NOT scaled (the economy review flagged Expedition crystals; Rudy decides).
const ROUTES := 3
const ROUTE_NAMES := ["I", "II", "III"]
const ROUTE_HP := [1.0, 1.35, 1.75]
const ROUTE_COINS := [1.0, 1.5, 2.0]

static func route_of(run: Dictionary) -> int:
	return clampi(int(run.get("route", 0)), 0, ROUTES - 1)

# FIELD WORKS (2026-11-10): the base is built up DURING a run. A Field works stop offers three
# of these; the one you take is bolted on for the rest of the run (run.boosts {id: n}, each up
# to UPGRADE_MAX times) and applied by battle _run_begin. They stand in the danger and standard lanes.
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
# run.map = rows, bottom to top: row 0 = [start], rows 1 .. STEPS - 1 = THREE platforms, row STEPS =
# [boss]. A platform = {"k": kind, "to": [indexes in the next row], "l": its lane}. The hero stands on
# platform run.at of row run.step (step = stops cleared); run.path = the index he stood on in each row.
# THREE LANES WITH CHARACTER (2026-11-27, Rudy: "the pathway is by choice ... if you face an elite wave
# you get something really worth it ... a way where it's safe and you can heal, but you don't get as
# much power-ups by the time you reach the end boss"). The three columns of the map are three lanes
# running up it; the seed puts DANGER on one side and SAFE on the other, STANDARD is the middle:
#   danger "d"    elite fights (each pays an ELITE PRIZE), one Signal beacon, one Field works
#   standard "m"  plain fights, one or two of Signal beacon / Field works
#   safe "s"      fewer fights, two supply caches and the map's ONLY Healing station (rows HEAL_ROWS)
# RULES (smoke checks them over 200 seeds a route):
#   - row 1 is a fight in every lane (the danger lane's may be an elite); every lane reaches the boss
#   - a platform always links straight up its own lane. CROSSINGS to the neighbouring lane exist at 2 to
#     4 places a map, each one-way (a single diagonal, so two never cross), never danger <-> safe, at
#     most one leaving a platform. One of them always leads standard -> safe at or below the Healing
#     station, one always joins danger and standard (either way)
#   - HEALING IS RARE: exactly one Healing station a map, on every route (Route III keeps it: without it
#     the safe lane would be a standard lane with worse stations; what makes III hard is its bugs)
#   - no path, lanes changed or not, fights fewer than MIN_FIGHTS times, the boss counted
# A run begun before the lanes keeps the map it has (two or three platforms a row, no "l"): everything
# below reads a map by its links only.
const LANES := 3
const HEAL_ROWS := [4, 5, 6]
const MIN_FIGHTS := 4
const DANGER_FIRST_ELITE := [0.5, 0.6, 0.7]   # the chance that the danger lane OPENS with an elite, by route
const DANGER_PLAIN := [1, 0, 0]                # plain fights among the danger lane's later fights, by route
const CROSS_MIN := 2
const CROSS_MAX := 4

static func build_map(run_seed: int, route: int = 0) -> Array:
	for attempt in 40:
		var m := _build_try(run_seed, route, attempt)
		if min_fights(m) >= MIN_FIGHTS:
			return m
	# (never reached in 200 seeds x 3 routes: rows 2 and 7 made fights wherever no Healing station stands)
	var fb := _build_try(run_seed, route, 0)
	for r in [2, STEPS - 1]:
		for p in fb[r]:
			p["k"] = "elite" if String(p.l) == "d" else "fight"
	return fb

static func _pick_rows(pool: Array, n: int, rng: RandomNumberGenerator, apart: bool = false) -> Array:
	var left := pool.duplicate()
	var out: Array = []
	while out.size() < n and not left.is_empty():
		var r: int = left[rng.randi() % left.size()]
		left.erase(r)
		if apart:
			left.erase(r - 1)
			left.erase(r + 1)
		out.append(r)
	return out

static func _build_try(run_seed: int, route: int, attempt: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 9176 + route * 486187 + 17 + attempt * 104729
	route = clampi(route, 0, ROUTES - 1)
	var last := STEPS - 1
	var dcol := 0 if rng.randf() < 0.5 else 2   # which side is the danger lane
	var scol := 2 - dcol
	var later: Array = range(2, last + 1)
	# the danger lane
	var dk: Array = []
	for r in STEPS:
		dk.append("elite")
	dk[1] = "elite" if rng.randf() < float(DANGER_FIRST_ELITE[route]) else "fight"
	var dst := _pick_rows(later, 2, rng, true)
	dk[dst[0]] = "card"
	dk[dst[1]] = "works"
	var dfree: Array = later.filter(func(r): return not dst.has(r))
	for r in _pick_rows(dfree, int(DANGER_PLAIN[route]), rng):
		dk[r] = "fight"
	# the standard lane
	var mk: Array = []
	for r in STEPS:
		mk.append("fight")
	var two := rng.randf() < 0.5
	var mst := _pick_rows(later, 2 if two else 1, rng, true)
	var first_works := rng.randf() < 0.5
	mk[mst[0]] = "works" if first_works else "card"
	if mst.size() > 1:
		mk[mst[1]] = "card" if first_works else "works"
	# the safe lane
	var sk: Array = []
	for r in STEPS:
		sk.append("fight")
	var heal: int = HEAL_ROWS[rng.randi() % HEAL_ROWS.size()]
	sk[heal] = "rest"
	for r in _pick_rows(later.filter(func(r): return r != heal), 2, rng):
		sk[r] = "supply"
	var by_col := {dcol: [dk, "d"], 1: [mk, "m"], scol: [sk, "s"]}
	var rows: Array = [[{"k": "start", "to": [0, 1, 2], "l": ""}]]
	for r in range(1, STEPS):
		var row: Array = []
		for c in LANES:
			row.append({"k": String(by_col[c][0][r]), "to": [c] if r < last else [0], "l": String(by_col[c][1])})
		rows.append(row)
	rows.append([{"k": "boss", "to": [], "l": ""}])
	# the crossings: [row it leaves, from column, to column]
	var cross: Array = []
	var want := CROSS_MIN + rng.randi() % (CROSS_MAX - CROSS_MIN + 1)
	_add_cross(cross, 1 + rng.randi() % (heal - 1), 1, scol)            # standard -> safe, landing at or below the Healing station
	var r2 := 1 + rng.randi() % (last - 1)
	if rng.randf() < 0.5:                                               # danger and standard meet somewhere
		_add_cross(cross, r2, dcol, 1)
	elif not _add_cross(cross, r2, 1, dcol):
		_add_cross(cross, r2, dcol, 1)
	var guard := 0
	while cross.size() < want and guard < 60:
		guard += 1
		var out_col := dcol if rng.randf() < 0.5 else scol
		var r3 := 1 + rng.randi() % (last - 1)
		if rng.randf() < 0.5:
			_add_cross(cross, r3, 1, out_col)
		else:
			_add_cross(cross, r3, out_col, 1)
	for cr in cross:
		var to: Array = rows[int(cr[0])][int(cr[1])].to
		to.append(int(cr[2]))
		to.sort()
	return rows

# a crossing is added when it breaks no rule: one leaving a platform, one a gap between two lanes
static func _add_cross(cross: Array, r: int, from: int, to: int) -> bool:
	if absi(from - to) != 1 or r < 1 or r >= STEPS - 1:
		return false
	for cr in cross:
		if int(cr[0]) == r and (int(cr[1]) == from or (int(cr[1]) == to and int(cr[2]) == from)):
			return false
	cross.append([r, from, to])
	return true

# the fewest fights any path of a map meets, the boss counted
static func min_fights(m: Array) -> int:
	var best: Array = [0]
	for r in range(m.size() - 1, -1, -1):
		var row: Array = []
		for p in m[r]:
			var least := 0
			var tos: Array = p.get("to", [])
			if r < m.size() - 1 and not tos.is_empty():
				least = 99
				for j in tos:
					least = mini(least, int(best[int(j)]))
			row.append(least + (1 if is_fight(String(p.get("k", "fight"))) else 0))
		best = row
	return int(best[0])

# the lane of a platform: "d" danger, "m" standard, "s" safe ("" = the pad, the boss, or a map from
# before the lanes)
static func lane_at(run: Dictionary, row: int, i: int) -> String:
	var m := rows(run)
	if row < 0 or row >= m.size() or i < 0 or i >= m[row].size():
		return ""
	return String(m[row][i].get("l", ""))

# the column of a lane on this run's map (-1 = a map without lanes)
static func lane_col(run: Dictionary, lane: String) -> int:
	var m := rows(run)
	for i in m[1].size():
		if String(m[1][i].get("l", "")) == lane:
			return i
	return -1

# ------------------------------------------------------------------ THE BOARD: stepping stones and debris
# (2026-11-27, Rudy: "I don't like the lines in between the platforms. I want to build it like it's
# an area ... obstacles: debris that's blocking this or blocking that, and you have to maze through
# it ... empty platforms that you have to travel to in order to get to a certain one ... once you go
# forward, you can't go back, [except] an amount of times that you retrace your steps".)
# Between each row of stops and the next lies a GAP with a half-row of small empty STONES, staggered
# between the lanes like bricks: SLOTS places, slot k half a lane to the left of column k (so a stop in
# column c touches stones c and c + 1, and stone k touches the stops of columns k - 1 and k ahead of
# it). The hero moves ONE HOP at a time: stop -> a stone diagonally ahead, stone -> the stone beside
# it, stone -> a stop diagonally ahead. A stone costs nothing and triggers nothing.
# run.board = one gap after each row 0 .. STEPS - 1:
#   {"s": [1/0 x SLOTS]  the stone is there,
#    "i": [[columns] x SLOTS]  the stops BELOW that may hop onto the stone (every other touching gap: DEBRIS),
#    "o": [[columns] x SLOTS]  the stops AHEAD the stone may hop to,
#    "x": [1/0 x SLOTS - 1]    stone k and stone k + 1 may hop to each other}
# The board is the map made solid: the stops a platform can REACH through its gap are exactly its
# links of THE MAP (a lane change is possible where an open stone joins two lanes, nowhere else;
# never danger <-> safe). On top of that a map has DEAD_MIN .. DEAD_MAX DEAD-END stones: a stone a
# stop can hop onto with every way on blocked (no stop ahead, no stone beside). Nothing is hidden:
# the debris round it is on the board to see.
# NO GOING BACK, EXCEPT RETREATS: he has RETREATS a run; one steps him back one hop the way he came
# (from a stone to the stone or the stop before it; a stop already used stays used, and there is no
# retreat from a stop: its row is behind him). A dead end cannot be hopped onto without a retreat left.
# Where he stands: run.on = the stone's slot (absent = on the stop run.at), run.trail = where he was
# before each hop of this gap (-1 = the stop), run.stones = the stones walked in each gap behind him.
# A run from before the board (no run.board) flies stop to stop along its links as it always did.
const SLOTS := 4
const RETREATS := 2
const DEAD_MIN := 1
const DEAD_MAX := 2

# (a board read back from the save holds floats: compare as whole numbers)
static func _has(arr: Array, c: int) -> bool:
	for v in arr:
		if int(v) == c:
			return true
	return false

static func _col(m: Array, r: int, i: int) -> int:
	return 1 if m[r].size() == 1 else i

static func _idx(m: Array, r: int, c: int) -> int:
	return 0 if m[r].size() == 1 else c

# the lane changes and straight hops a gap must allow: {column below: [columns ahead]}
static func _gap_want(m: Array, r: int) -> Dictionary:
	var out := {}
	for i in m[r].size():
		var tos: Array = []
		for j in m[r][i].get("to", []):
			tos.append(_col(m, r + 1, int(j)))
		tos.sort()
		out[_col(m, r, i)] = tos
	return out

# the columns ahead a stone leads to, the stones beside it walked through
static func _stone_reach(g: Dictionary, k: int) -> Array:
	var seen := {k: true}
	var todo: Array = [k]
	var out: Array = []
	while not todo.is_empty():
		var s: int = todo.pop_back()
		for c in g.o[s]:
			if not out.has(int(c)):
				out.append(int(c))
		for n in [s - 1, s + 1]:
			if n >= 0 and n < SLOTS and not seen.has(n) and int(g.s[n]) == 1 and int(g.x[mini(s, n)]) == 1:
				seen[n] = true
				todo.append(n)
	out.sort()
	return out

static func _gap_dead(g: Dictionary, k: int) -> bool:
	return int(g.s[k]) == 1 and _stone_reach(g, k).is_empty()

# a gap holds the rules: what each stop reaches is what the map says, every stone can be hopped onto
# from a stop, a dead end is a plain cul-de-sac, and there are `dead` of them
static func _gap_ok(g: Dictionary, want: Dictionary, dead: int) -> bool:
	var n := 0
	var deads := 0
	for k in SLOTS:
		if int(g.s[k]) == 0:
			continue
		n += 1
		if Array(g.i[k]).is_empty():
			return false
		if _stone_reach(g, k).is_empty():
			deads += 1
			if (k > 0 and int(g.x[k - 1]) == 1) or (k < SLOTS - 1 and int(g.x[k]) == 1):
				return false
	if n < 2 or deads != dead:
		return false
	for c in want:
		var got: Array = []
		for k in [int(c), int(c) + 1]:
			if int(g.s[k]) == 1 and Array(g.i[k]).has(int(c)):
				for a in _stone_reach(g, k):
					if not got.has(a):
						got.append(a)
		got.sort()
		if got != want[c]:
			return false
	return true

static func _gap_blank() -> Dictionary:
	return {"s": [0, 0, 0, 0], "i": [[], [], [], []], "o": [[], [], [], []], "x": [0, 0, 0]}

# the plain gap that always holds the rules: outer lanes over their outer stones, the standard lane
# over stone 1, a lane change over the stone between its two lanes
static func _gap_plain(want: Dictionary) -> Dictionary:
	var g := _gap_blank()
	for c in want:
		for a in want[c]:
			var k: int = maxi(int(c), int(a))
			if int(a) == int(c):
				k = 0 if int(c) == 0 else (SLOTS - 1 if int(c) == LANES - 1 else 1)
			g.s[k] = 1
			if not g.i[k].has(int(c)):
				g.i[k].append(int(c))
			if not g.o[k].has(int(a)):
				g.o[k].append(int(a))
	return g

static func _gap_random(want: Dictionary, ahead: Array, rng: RandomNumberGenerator) -> Dictionary:
	var g := _gap_blank()
	for k in SLOTS:
		if rng.randf() < 0.78:
			g.s[k] = 1
			for c in [k - 1, k]:
				if want.has(c) and rng.randf() < 0.6:
					g.i[k].append(c)
				if ahead.has(c) and rng.randf() < 0.55:
					g.o[k].append(c)
	for k in SLOTS - 1:
		if int(g.s[k]) == 1 and int(g.s[k + 1]) == 1 and rng.randf() < 0.3:
			g.x[k] = 1
	return g

static func build_board(m: Array, run_seed: int, route: int = 0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 5413 + route * 92821 + 71
	var gaps := m.size() - 1
	var n_dead := DEAD_MIN + rng.randi() % (DEAD_MAX - DEAD_MIN + 1)
	var dead_gaps := _pick_rows(range(1, gaps), n_dead, rng, true)
	var board: Array = []
	var placed := 0
	for r in gaps:
		var want := _gap_want(m, r)
		var ahead: Array = []
		for j in m[r + 1].size():
			ahead.append(_col(m, r + 1, j))
		var need := 1 if (dead_gaps.has(r) or (placed < DEAD_MIN and r == gaps - 1)) else 0
		var g := {}
		for attempt in 400:
			var t := _gap_random(want, ahead, rng)
			if _gap_ok(t, want, need):
				g = t
				break
		if g.is_empty():
			g = _gap_plain(want)
			if need == 1:   # a dead end on a free slot beside a stop, when the plain gap leaves one
				for k in SLOTS:
					if int(g.s[k]) == 0 and (want.has(k - 1) or want.has(k)):
						g.s[k] = 1
						g.i[k].append(k - 1 if want.has(k - 1) else k)
						break
				if not _gap_ok(g, want, 1):
					g = _gap_plain(want)
					need = 0
		placed += need
		board.append(g)
	return board

static func has_board(run: Dictionary) -> bool:
	return run.get("board") is Array and run.board.size() == STEPS

static func gap(run: Dictionary, r: int) -> Dictionary:
	return run.board[r] if has_board(run) and r >= 0 and r < STEPS else {}

# the stone he stands on (-1 = he stands on a stop)
static func on_stone(run: Dictionary) -> int:
	return int(run.get("on", -1)) if has_board(run) else -1

static func retreats_left(run: Dictionary) -> int:
	return clampi(int(run.get("retreats", RETREATS)), 0, RETREATS)

static func is_dead_end(run: Dictionary, r: int, k: int) -> bool:
	var g := gap(run, r)
	return not g.is_empty() and k >= 0 and k < SLOTS and _gap_dead(g, k)

# THE HOPS open to him now: {"stones": [slots of this gap], "stops": [indexes in the next row]}
static func hops(run: Dictionary) -> Dictionary:
	var out := {"stones": [], "stops": []}
	var step := int(run.get("step", 0))
	if not has_board(run) or not bool(run.get("alive", true)) or prize_due(run) or step >= STEPS or run.has("to"):
		return out
	var m := rows(run)
	var g := gap(run, step)
	var k := on_stone(run)
	if k < 0:
		var c := _col(m, step, clampi(int(run.get("at", 0)), 0, m[step].size() - 1))
		for s in [c, c + 1]:
			if s >= 0 and s < SLOTS and int(g.s[s]) == 1 and _has(g.i[s], c) and (retreats_left(run) > 0 or not _gap_dead(g, s)):
				out.stones.append(s)
		return out
	for n in [k - 1, k + 1]:
		if n >= 0 and n < SLOTS and int(g.s[n]) == 1 and int(g.x[mini(k, n)]) == 1:
			out.stones.append(n)
	for c in g.o[k]:
		out.stops.append(_idx(m, step + 1, int(c)))
	return out

# he hops onto stone k of the gap ahead (or beside him). False = debris, no stone, or not a neighbour
static func hop(run: Dictionary, k: int) -> bool:
	if not hops(run).stones.has(k):
		return false
	var trail: Array = run.get("trail", []) if run.get("trail") is Array else []
	trail.append(on_stone(run))
	run["trail"] = trail
	run["on"] = k
	return true

static func can_retreat(run: Dictionary) -> bool:
	return has_board(run) and on_stone(run) >= 0 and retreats_left(run) > 0 and bool(run.get("alive", true)) and not run.has("to") and run.get("trail") is Array and not run.trail.is_empty()

# where a retreat would put him: a stone's slot, or -1 = back on the stop he left
static func retreat_to(run: Dictionary) -> int:
	return int(run.trail[-1]) if can_retreat(run) else -2

static func retreat(run: Dictionary) -> bool:
	if not can_retreat(run):
		return false
	var back := int(run.trail.pop_back())
	if back < 0:
		run.erase("on")
	else:
		run["on"] = back
	run["retreats"] = retreats_left(run) - 1
	return true

# the stones to hop over, in order, to reach stop i of the next row from where he stands ([] and he
# is beside it already, or there is no way): the shortest way, never through a dead end
static func route_to(run: Dictionary, i: int) -> Array:
	if not has_board(run):
		return []
	var m := rows(run)
	var step := int(run.get("step", 0))
	var g := gap(run, step)
	if g.is_empty() or step + 1 >= m.size():
		return []
	var goal := _col(m, step + 1, i)
	var todo: Array = []
	var k0 := on_stone(run)
	if k0 >= 0:
		todo.append([k0, []])
	else:
		for s in hops(run).stones:
			todo.append([int(s), [int(s)]])
	var seen := {}
	while not todo.is_empty():
		var cur: Array = todo.pop_front()
		var s: int = cur[0]
		if seen.has(s):
			continue
		seen[s] = true
		for c in g.o[s]:
			if int(c) == goal:
				return cur[1]
		for n in [s - 1, s + 1]:
			if n >= 0 and n < SLOTS and int(g.s[n]) == 1 and int(g.x[mini(s, n)]) == 1 and not seen.has(n):
				todo.append([n, cur[1] + [n]])
	return []

# the map of a run, made if it is missing (an old save with a run under way: the hero is put on the
# row his step says, on a platform a path from the start reaches). Returns true when it changed the run.
static func ensure_map(run: Dictionary) -> bool:
	var m = run.get("map")
	if m is Array and m.size() == STEPS + 1 and run.has("at") and run.get("path") is Array:
		if not has_board(run) and m[1] is Array and m[1].size() == LANES and String(m[1][0].get("l", "")) != "":
			run["board"] = build_board(m, int(run.get("seed", 1)), route_of(run))   # a laned map from the day before the board
			return true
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
	run["board"] = build_board(run.map, int(run.get("seed", 1)), route_of(run))
	run.erase("on")
	run.erase("trail")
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
	if on_stone(run) >= 0:   # on a stepping stone: the stops it leads to, the stones beside it walked through
		for c in _stone_reach(gap(run, step), on_stone(run)):
			out.append(_idx(m, step + 1, int(c)))
		return out
	for j in m[step][at].get("to", []):
		out.append(int(j))   # (a save read back from JSON holds floats)
	return out

static func can_go(run: Dictionary, i: int) -> bool:
	return bool(run.get("alive", true)) and not prize_due(run) and links(run).has(i)   # an elite prize is taken before he flies on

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
	if kind == "elite":   # an elite is fought further up the planet: more bugs and its later kinds, not only more health
		s = mini(s + ELITE_UP, base + 9)
		if s - base == 5:
			s += 1
	return clampi(s, 1, StageData.MAX_STAGE)

static var ELITE_UP := 4

# the bugs toughen as the run goes on, because your cards do too: +STEP_HP a stop
static var STEP_HP := 0.17
static var RUN_HP := 1.1          # and a run's bugs start tougher than the campaign's: it was too gentle (2026-11-10)
static var BOSS_HP := 2.2    # the boss stop's bugs on top of that (a var, like ELITE_HP: the route sims turn them)
static func step_hp(run: Dictionary) -> float:
	return RUN_HP * (1.0 + STEP_HP * int(run.get("step", 0))) * float(ROUTE_HP[route_of(run)]) * (BOSS_HP if String(run.get("node", "")) == "boss" else 1.0)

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
	if MENDS.has(ids[a]) and MENDS.has(ids[b]):   # never both mending offers: the second becomes a plain one
		b = ids.find("refresh") if rng.randf() < 0.5 else ids.find("coins")
	return [ids[a], ids[b]]

const MENDS := ["heal", "patch"]

static func take_rest(run: Dictionary) -> void:
	run["hp"] = minf(float(run.get("hp", 1.0)) + REST_HP, 1.0)
	run["shield"] = minf(float(run.get("shield", 1.0)) + REST_BASE, 1.0)
	run["hull"] = minf(float(run.get("hull", 1.0)) + REST_BASE, 1.0)
	_advance(run)

static func take_cache(save: Dictionary, run: Dictionary, id: String) -> void:
	match id:
		"heal": run["hp"] = minf(float(run.get("hp", 1.0)) + CACHE_HEAL, 1.0)
		"patch":
			run["shield"] = minf(float(run.get("shield", 1.0)) + CACHE_PATCH, 1.0)
			run["hull"] = minf(float(run.get("hull", 1.0)) + CACHE_PATCH, 1.0)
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
	if has_board(run):   # the stones he walked in this gap are behind him now (the page draws the trail)
		var walked: Array = run.get("stones", []) if run.get("stones") is Array else []
		var here: Array = []
		if run.get("trail") is Array:
			for s in run.trail:
				if int(s) >= 0:
					here.append(int(s))
		if on_stone(run) >= 0:
			here.append(on_stone(run))
		walked.append(here)
		run["stones"] = walked
	run.erase("on")
	run.erase("trail")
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
	var elite := String(run.get("node", "")) == "elite"
	if elite:
		run["refreshes"] = int(run.get("refreshes", 0)) + 1
	if String(run.get("node", "")) == "boss":
		run["won"] = true
		run["alive"] = false
	_advance(run)
	if elite:
		run["prize"] = int(run.get("step", 0))   # an ELITE PRIZE waits on the map (the stop it was won at)

# ELITE PRIZE (2026-11-27, Rudy: "if you face an elite wave, then you get something really worth it"):
# a won elite fight leaves run.prize in the save; back on the map a prize sheet offers three cards
# (the Signal beacon's rules: plain cards this hero may hold, never an evolution, a bond or a base
# card) and the one taken is carried at PRIZE_LEVELS levels at once, never past its top level. It
# waits in the save until it is taken (the page opens the sheet again; he cannot fly on before, see
# can_go) and take_prize erases it, so it is paid once.
const PRIZE_LEVELS := 2

static func prize_due(run: Dictionary) -> bool:
	return run.has("prize") and bool(run.get("alive", true))

static func prize_offers(save: Dictionary, run: Dictionary) -> Array:
	if not prize_due(run):
		return []
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 211 + int(run.get("prize", 0)) * 3371 + int(run.get("at", 0)) * 7 + 5
	var h := Heroes.read(save)
	var hero := Heroes.selected(h)
	var lvl := 99 if DevTools.on else Heroes.level(h, hero)
	return Cards.draw(card_levels(run), 3, rng, 1 + mini(int(run.get("step", 0)), 6), false, [], hero, Talents.count(save), lvl)

# how many levels a prize card would add now (PRIZE_LEVELS, fewer near its top level)
static func prize_gain(run: Dictionary, id: String) -> int:
	if not Cards.CARDS.has(id):
		return 0
	return clampi(int(Cards.CARDS[id].max) - int(card_levels(run).get(id, 0)), 0, PRIZE_LEVELS)

# take the prize ("" or a card not on offer = nothing, but the prize is still spent: an empty offer
# must not hold the run up). Returns the levels added; false-y 0 also when no prize was due.
static func take_prize(save: Dictionary, run: Dictionary, id: String) -> int:
	if not prize_due(run):
		return 0
	var gain := prize_gain(run, id) if prize_offers(save, run).has(id) else 0
	if gain > 0:
		var c: Dictionary = run.get("cards", {}) if run.get("cards") is Dictionary else {}
		c[id] = int(c.get(id, 0)) + gain
		run["cards"] = c
	run.erase("prize")
	return gain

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
