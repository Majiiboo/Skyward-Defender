class_name Runs
extends RefCounted
# EXPEDITION: the run (2026-11-10; IDEAS-overhaul.md 1, Rudy: "yes, start it"). Instead of one
# stage and back to Home, a RUN is STEPS stops across one planet. What you build carries from stop
# to stop: the power cards, the hero's health, the base's shield and hull. Lose a fight and the run
# is over; you keep the coins you picked up and collect a reward for how far you got. Beating the
# boss opens the next planet's expedition.
# THE STAR ROUTE (2026-11-26, Rudy: "a traveller mode ... stepping stones ... choose which path to
# take"): the stops are PLATFORMS on a branching map made once from the run's seed (run.map): a start
# platform, STEPS - 1 rows of one to four platforms (a different LAYOUT every run; see THE MAP) and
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
		"refreshes": 0, "alive": true, "won": false, "cleared": 0, "node": "", "claimed": false, "lives": LIVES}
	ensure_map(run)
	return run

static func active(save: Dictionary) -> Dictionary:
	var r = save.get("run", {})
	return r if typeof(r) == TYPE_DICTIONARY and r.has("planet") and not bool(r.get("claimed", false)) else {}

# ------------------------------------------------------------------ THE MAP
# run.map = rows, bottom to top: row 0 = [start], rows 1 .. STEPS - 1 = ONE TO FOUR platforms each,
# row STEPS = [boss]. A platform = {"k": kind, "to": [indexes in the next row], "l": its way}. The hero
# stands on platform run.at of row run.step (step = rows passed); run.path = the index he stood on in
# each row (-1 = a row he was thrown over).
# EVERY RUN A DIFFERENT LAYOUT (2026-11-27, Rudy: "it doesn't have to be a standard three-line; not
# every platform you go on, you have three choices ... it can be two at one point, or just one way
# that you can take, and this is the only way through ... an RNG mixes and matches the layout"). The
# seed picks a FAMILY of shape (SHAPES; never shown to the player) and then bends it: any row may have
# 1 to 4 stops. A row of ONE stop is a FORCED row everyone must pass (usually a fight or an elite,
# sometimes a Field works or a Signal beacon): two at most a board, never two running, never row 1.
# THE WAYS: every platform is on a way, by where it sits in its row: "d" the RISKIER way (elite fights,
# each paying an ELITE PRIZE, and the Signal beacon / Field works of that side), "s" the SAFER, poorer
# way (fewer fights, supply caches, and the Healing station when the board has one), "m" in between
# (plain fights, now and then a station; a forced row is always "m"). Which side is risky is the seed's
# choice and may swap after a forced row.
# RULES (smoke checks them over 200 seeds a route):
#   - row 1 is fights only (the risky side's may be an elite) and has at least two stops
#   - a platform links to the platform(s) of its own way ahead, else to the nearest; now and then a
#     second or third link. NEVER between "d" and "s": to change sides you pass through the middle,
#     so the Healing station is never one hop from the riskiest way
#   - HEALING IS RARE: a board has ONE Healing station or NONE (NO_HEAL: none on about a quarter of
#     Route I boards, a third of Route II, half of Route III), never in rows 1-2 ("you don't heal
#     right away"), in rows HEAL_ROWS on the safer way, never on a forced row
#   - every link can be WALKED over the stepping stones (see THE BOARD), every platform can be reached
#     and leads on, and no path fights fewer than MIN_FIGHTS times, the boss counted
# A run begun before the lanes keeps the map it has (no "l"): everything reads a map by its links only.
const SHAPES := ["lanes", "diamond", "split", "hourglass", "zigzag", "four"]
const SHAPE_ROWS := {
	"lanes":     [3, 3, 3, 3, 3, 3, 3],
	"diamond":   [2, 3, 4, 3, 3, 2, 1],
	"split":     [2, 2, 2, 2, 2, 2, 2],
	"hourglass": [3, 3, 2, 1, 2, 3, 3],
	"zigzag":    [2, 2, 2, 2, 2, 2, 2],   # its row 4 is a middle row ("m", "m"): the two sides swap there
	"four":      [3, 3, 4, 4, 3, 3, 3],
}
const WIDE := 4                 # the most stops in a row
const BEND := 0.3               # the chance that a row is one stop wider or narrower than its family says
const HEAL_ROWS := [3, 4, 5, 6]
const NO_HEAL := [0.25, 0.33, 0.5]   # the share of boards with NO Healing station, by route
const MIN_FIGHTS := 4
const DANGER_FIRST_ELITE := [0.5, 0.6, 0.7]   # the chance that the risky way OPENS with an elite, by route
const DANGER_PLAIN := [1, 0, 0]                # plain fights among the risky way's later fights, by route
const EXTRA_LINK := 0.22        # the chance that a platform gets one more way on
const FORCED_KINDS := ["fight", "fight", "fight", "fight", "elite", "elite", "works", "card"]

# where a stop sits across the map (a share of its width), by how many stops its row has
const STOP_X := {1: [0.5], 2: [0.3, 0.7], 3: [0.2, 0.5, 0.8], 4: [0.14, 0.38, 0.62, 0.86]}
static func stop_x(n: int, i: int) -> float:
	var xs: Array = STOP_X.get(clampi(n, 1, WIDE), [0.5])
	return float(xs[clampi(i, 0, xs.size() - 1)])

static func shape_of(run_seed: int, route: int = 0) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 7717 + route * 31 + 3
	return String(SHAPES[rng.randi() % SHAPES.size()])

static func _ok_ways(a: String, b: String) -> bool:
	return not ((a == "d" and b == "s") or (a == "s" and b == "d"))

static func build_map(run_seed: int, route: int = 0) -> Array:
	for attempt in 60:
		var m := _build_try(run_seed, route, attempt)
		if not m.is_empty() and min_fights(m) >= MIN_FIGHTS:
			return m
	# (never reached in 200 seeds x 3 routes: the plain three lanes, every stop a fight)
	var fb: Array = [[{"k": "start", "to": [0, 1, 2], "l": ""}]]
	for r in range(1, STEPS):
		var row: Array = []
		for c in 3:
			row.append({"k": "elite" if c == 0 and r > 1 else "fight", "to": [c] if r < STEPS - 1 else [0], "l": ["d", "m", "s"][c]})
		fb.append(row)
	fb.append([{"k": "boss", "to": [], "l": ""}])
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

# the ways of a row of n stops, the risky side on the left (flip = on the right)
static func _row_ways(n: int, flip: bool, middle: bool) -> Array:
	var w: Array = ["m"]
	match n:
		2: w = ["m", "m"] if middle else ["d", "s"]
		3: w = ["d", "m", "s"]
		4: w = ["d", "m", "m", "s"]
	if flip:
		w.reverse()
	return w

static func _build_try(run_seed: int, route: int, attempt: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 9176 + route * 486187 + 17 + attempt * 104729
	route = clampi(route, 0, ROUTES - 1)
	var last := STEPS - 1
	var shape := shape_of(run_seed, route)
	# the widths: the family's, bent
	var wd: Array = [1]
	wd.append_array(SHAPE_ROWS[shape])
	var mid_row := 4 if shape == "zigzag" else -1
	var singles := 0
	for r in range(1, STEPS):
		if r != mid_row and rng.randf() < BEND:
			wd[r] = clampi(int(wd[r]) + (1 if rng.randf() < 0.5 else -1), 1, WIDE)
		if int(wd[r]) == 1 and (r == 1 or int(wd[r - 1]) == 1 or singles >= 2):
			wd[r] = 2
		singles += 1 if int(wd[r]) == 1 else 0
	# the ways: the risky side may swap after a forced row or a middle row
	var flip := rng.randf() < 0.5
	var rows: Array = [[{"k": "start", "to": [], "l": ""}]]
	for r in range(1, STEPS):
		var ways := _row_ways(int(wd[r]), flip, r == mid_row)
		var row: Array = []
		for w in ways:
			row.append({"k": "fight", "to": [], "l": String(w)})
		rows.append(row)
		if r == mid_row or (int(wd[r]) == 1 and rng.randf() < 0.5):
			flip = not flip
	rows.append([{"k": "boss", "to": [], "l": ""}])
	# the links
	for j in rows[1].size():
		rows[0][0].to.append(j)
	for p in rows[last]:
		p["to"] = [0]
	for r in range(1, last):
		var a: Array = rows[r]
		var b: Array = rows[r + 1]
		var na := a.size()
		var nb := b.size()
		var lk: Array = []   # [i, j]
		for i in na:
			var same: Array = []
			var near: Array = []
			var best := 9.0
			for j in nb:
				if not _can_link(na, i, nb, j) or not _ok_ways(String(a[i].l), String(b[j].l)):
					continue
				if String(a[i].l) == String(b[j].l):
					same.append(j)
				var dx := absf(stop_x(na, i) - stop_x(nb, j))
				if dx < best - 0.01:
					best = dx
					near = [j]
				elif dx < best + 0.01:
					near.append(j)
			for j in (same if not same.is_empty() else near):
				lk.append([i, j])
		for j in nb:   # a platform no way leads to: from the nearest below
			var got := false
			for l in lk:
				got = got or int(l[1]) == j
			if got:
				continue
			var near: Array = []
			var best := 9.0
			for i in na:
				if not _can_link(na, i, nb, j) or not _ok_ways(String(a[i].l), String(b[j].l)):
					continue
				var dx := absf(stop_x(na, i) - stop_x(nb, j))
				if dx < best - 0.01:
					best = dx
					near = [i]
				elif dx < best + 0.01:
					near.append(i)
			for i in near:
				lk.append([i, j])
		if r == mid_row:   # the zigzag's middle row: either side from either platform
			for i in na:
				for j in nb:
					if not lk.has([i, j]):
						lk.append([i, j])
		if _gap_plain(_want_of(lk, na), na, nb).is_empty():
			return []
		for i in na:   # now and then one more way on, where the stones can carry it
			if rng.randf() >= EXTRA_LINK:
				continue
			var opts: Array = []
			for j in nb:
				if _can_link(na, i, nb, j) and _ok_ways(String(a[i].l), String(b[j].l)) and not lk.has([i, j]):
					opts.append(j)
			if opts.is_empty():
				continue
			var more := lk.duplicate()
			more.append([i, int(opts[rng.randi() % opts.size()])])
			if not _gap_plain(_want_of(more, na), na, nb).is_empty():
				lk = more
		for l in lk:
			a[int(l[0])].to.append(int(l[1]))
		for p in a:
			p.to.sort()
			if p.to.is_empty():
				return []
	# the kinds
	var dl: Array = []   # [row, index] of the later rows, by way
	var ml: Array = []
	var sl: Array = []
	for r in range(1, STEPS):
		for i in rows[r].size():
			var p: Dictionary = rows[r][i]
			if rows[r].size() == 1:
				if r > 1:
					p["k"] = String(FORCED_KINDS[rng.randi() % FORCED_KINDS.size()])
				continue
			match String(p.l):
				"d":
					p["k"] = "elite" if (r > 1 or rng.randf() < float(DANGER_FIRST_ELITE[route])) else "fight"
					if r > 1:
						dl.append([r, i])
				"s":
					if r > 1:
						sl.append([r, i])
				_:
					if r > 1:
						ml.append([r, i])
	var put := func(list: Array, n: int, kinds: Array, rows_ok: Array) -> void:
		var pool: Array = []
		for e in list:
			if String(rows[int(e[0])][int(e[1])].k) in ["fight", "elite"] and (rows_ok.is_empty() or rows_ok.has(int(e[0]))) and String(rows[int(e[0])][int(e[1])].get("x", "")) == "":
				pool.append(e)
		var used_rows := {}
		var k := 0
		while k < n and not pool.is_empty():
			var e: Array = pool[rng.randi() % pool.size()]
			pool.erase(e)
			if used_rows.has(int(e[0])):
				continue
			used_rows[int(e[0])] = true
			rows[int(e[0])][int(e[1])]["k"] = String(kinds[k % kinds.size()])
			k += 1
	var cw: Array = ["card", "works"] if rng.randf() < 0.5 else ["works", "card"]
	put.call(dl, 2 if dl.size() >= 5 else (1 if dl.size() >= 2 else 0), cw, [])
	var plain := int(DANGER_PLAIN[route]) if dl.size() >= 5 else 0
	put.call(dl, plain, ["fight"], [])
	if plain > 0:   # (a plain fight put on an elite: mark nothing, it simply is one)
		pass
	var mw: Array = ["works", "card"] if rng.randf() < 0.5 else ["card", "works"]
	put.call(ml, (2 if rng.randf() < 0.5 else 1) if ml.size() >= 4 else (1 if ml.size() >= 2 else 0), mw, [])
	if rng.randf() >= float(NO_HEAL[route]):
		put.call(sl, 1, ["rest"], HEAL_ROWS)
	put.call(sl, 2 if sl.size() >= 5 else (1 if sl.size() >= 2 else 0), ["supply"], [])
	return rows

static func _want_of(lk: Array, na: int) -> Dictionary:
	var want := {}
	for i in na:
		want[i] = []
	for l in lk:
		if not want[int(l[0])].has(int(l[1])):
			want[int(l[0])].append(int(l[1]))
	for i in want:
		want[i].sort()
	return want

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

# the way of a platform: "d" riskier, "m" in between, "s" safer ("" = the pad, the boss, or a map from
# before the lanes)
static func lane_at(run: Dictionary, row: int, i: int) -> String:
	var m := rows(run)
	if row < 0 or row >= m.size() or i < 0 or i >= m[row].size():
		return ""
	return String(m[row][i].get("l", ""))

static func has_ways(run: Dictionary) -> bool:
	var m := rows(run)
	return m.size() > 1 and not m[1].is_empty() and String(m[1][0].get("l", "")) != ""

# ------------------------------------------------------------------ THE BOARD: stepping stones and debris
# (2026-11-27, Rudy: "I don't like the lines in between the platforms. I want to build it like it's
# an area ... obstacles: debris that's blocking this or blocking that, and you have to maze through
# it ... empty platforms that you have to travel to in order to get to a certain one ... once you go
# forward, you can't go back, [except] an amount of times that you retrace your steps".)
# Between each row of stops and the next lies a GAP with a half-row of small empty STONES in SLOTS
# places across the map (SLOT_X). A stone TOUCHES the stops within TOUCH of it, below and ahead, and
# the stone in the slot beside it. The hero moves ONE HOP at a time: stop -> a stone that touches it,
# stone -> the stone beside it, stone -> a stop ahead that it touches. A stone costs nothing and
# triggers nothing.
# run.board = one gap after each row 0 .. STEPS - 1 (run.bv = BOARD_V, the format):
#   {"s": [1/0 x SLOTS]  the stone is there,
#    "i": [[stop indexes] x SLOTS]  the stops BELOW that may hop onto the stone (every other touching gap: DEBRIS),
#    "o": [[stop indexes] x SLOTS]  the stops AHEAD the stone may hop to,
#    "x": [1/0 x SLOTS - 1]         stone k and stone k + 1 may hop to each other}
# The board is the map made solid: the stops a platform can REACH through its gap are exactly its
# links of THE MAP. On top of that a map has DEAD_MIN .. DEAD_MAX DEAD-END stones: a stone a stop can
# hop onto with every way on blocked (no stop ahead, no stone beside). Nothing is hidden: the debris
# round it is on the board to see.
# NO GOING BACK, EXCEPT RETREATS: he has RETREATS a run; one steps him back one hop the way he came
# (from a stone to the stone or the stop before it; a stop already used stays used, and there is no
# retreat from a stop: its row is behind him). A dead end cannot be hopped onto without a retreat left.
# Where he stands: run.on = the stone's slot (absent = on the stop run.at), run.trail = where he was
# before each hop of this gap (-1 = the stop), run.stones = the stones walked in each gap behind him.
# A run from before the board (no run.board) flies stop to stop along its links as it always did.
const SLOTS := 5
const SLOT_X := [0.1, 0.3, 0.5, 0.7, 0.9]
const TOUCH := 0.22
const BOARD_V := 2
const RETREATS := 2
const DEAD_MIN := 1
const DEAD_MAX := 2

# (a board read back from the save holds floats: compare as whole numbers)
static func _has(arr: Array, c: int) -> bool:
	for v in arr:
		if int(v) == c:
			return true
	return false

static func touches(n: int, i: int, k: int) -> bool:
	return absf(stop_x(n, i) - float(SLOT_X[k])) <= TOUCH

# a stone could join stop i of a row of na to stop j of a row of nb
static func _can_link(na: int, i: int, nb: int, j: int) -> bool:
	for k in SLOTS:
		if touches(na, i, k) and touches(nb, j, k):
			return true
	return false

# what a gap must allow: {stop below: [stops ahead]}
static func _gap_want(m: Array, r: int) -> Dictionary:
	var out := {}
	for i in m[r].size():
		var tos: Array = []
		for j in m[r][i].get("to", []):
			tos.append(int(j))
		tos.sort()
		out[i] = tos
	return out

# the stops ahead a stone leads to, the stones beside it walked through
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
	return int(g.s[k]) == 1 and _stone_reach(g, k).is_empty() and int(g.get("slip", {}).get("k", -1)) != k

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
		for k in SLOTS:
			if int(g.s[k]) == 1 and _has(g.i[k], int(c)):
				for a in _stone_reach(g, k):
					if not got.has(a):
						got.append(a)
		got.sort()
		if got != want[c]:
			return false
	return true

static func _gap_blank() -> Dictionary:
	var g := {"s": [], "i": [], "o": [], "x": []}
	for k in SLOTS:
		g.s.append(0)
		g.i.append([])
		g.o.append([])
		if k < SLOTS - 1:
			g.x.append(0)
	return g

# the plain gap for a set of links, no stone beside another used: each stone takes the stops below and
# ahead of it whose every pairing is a wanted link, the stone that carries the most new links first.
# {} = these links cannot be laid over the stones (the map maker then leaves the last one out)
static func _gap_plain(want: Dictionary, na: int, nb: int) -> Dictionary:
	var g := _gap_blank()
	var left: Array = []
	for i in want:
		for j in want[i]:
			left.append([int(i), int(j)])
	var free: Array = range(SLOTS)
	while not left.is_empty():
		var best_k := -1
		var best_i: Array = []
		var best_o: Array = []
		var best_n := 0
		for k in free:
			var below: Array = []
			var ahead: Array = []
			for i in na:
				if touches(na, i, k):
					below.append(i)
			for j in nb:
				if touches(nb, j, k):
					ahead.append(j)
			for bi in range(1, 1 << below.size()):
				for bo in range(1, 1 << ahead.size()):
					var ins: Array = []
					var outs: Array = []
					for q in below.size():
						if bi & (1 << q):
							ins.append(below[q])
					for q in ahead.size():
						if bo & (1 << q):
							outs.append(ahead[q])
					var ok := true
					var fresh := 0
					for i in ins:
						for j in outs:
							if not want[i].has(j):
								ok = false
							elif left.has([i, j]):
								fresh += 1
					if ok and fresh > best_n:
						best_n = fresh
						best_k = k
						best_i = ins
						best_o = outs
		if best_k < 0:
			return {}
		free.erase(best_k)
		g.s[best_k] = 1
		g.i[best_k] = best_i
		g.o[best_k] = best_o
		for i in best_i:
			for j in best_o:
				left.erase([i, j])
	var n := 0
	for k in SLOTS:
		n += int(g.s[k])
	if n < 2:   # a gap has two stones at least: the one way through over two stones
		for k in free:
			for i in na:
				if n < 2 and int(g.s[k]) == 0 and touches(na, i, k):
					for j in want[i]:
						if n < 2 and int(g.s[k]) == 0 and touches(nb, j, k):
							g.s[k] = 1
							g.i[k] = [i]
							g.o[k] = [j]
							n += 1
	return g if n >= 2 else {}

static func _gap_random(na: int, nb: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _gap_blank()
	for k in SLOTS:
		if rng.randf() < 0.72:
			g.s[k] = 1
			for i in na:
				if touches(na, i, k) and rng.randf() < 0.6:
					g.i[k].append(i)
			for j in nb:
				if touches(nb, j, k) and rng.randf() < 0.55:
					g.o[k].append(j)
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
		var na: int = m[r].size()
		var nb: int = m[r + 1].size()
		var need := 1 if (dead_gaps.has(r) or (placed < DEAD_MIN and r >= gaps - 2)) else 0
		var g := {}
		for attempt in 400:
			var t := _gap_random(na, nb, rng)
			if _gap_ok(t, want, need):
				g = t
				break
		if g.is_empty():
			g = _gap_plain(want, na, nb)
			if g.is_empty():
				return []   # (the map maker only makes links the stones can carry: not reached)
			if need == 1:   # a dead end on a free slot beside a stop, when the plain gap leaves one
				need = 0
				for k in SLOTS:
					for i in na:
						if need == 0 and int(g.s[k]) == 0 and touches(na, i, k):
							var t3: Dictionary = g.duplicate(true)
							t3.s[k] = 1
							t3.i[k] = [i]
							if _gap_ok(t3, want, 1):
								g = t3
								need = 1
		placed += need
		board.append(g)
	_place_slips(m, board, rng)
	return board

# SLIPSTREAMS (2026-11-27, Rudy: "maybe there's a way where you can skip past a certain section, by
# mistake or on purpose, but then it makes the next battle a little more difficult because you
# didn't do a battle before and collect a power card from there"). SLIP_MIN .. SLIP_MAX a board: a
# LAUNCHER stone in a gap (gap.slip = {"k": its slot, "to": the platform it lands on, TWO rows ahead})
# that a stop below may hop onto like any stone. Standing on it throws him over the next row onto its
# landing platform, which then opens like any stop. The row between is PASSED, not cleared: no card,
# no prize, no reward for it (the reward counts stops CLEARED), and the fight he lands in is a row
# further on, so tougher by STEP_HP, met with what he has. No other penalty.
# Rules: it never lands on the boss (he reaches the boss row by row) or on the Healing station; the
# stop below and the landing are never "d" and "s" (the safest way never throws him onto the
# riskiest, nor the other way); it lands no more than SLIP_REACH across the map from the launcher;
# and even over a slipstream no path fights fewer than MIN_FIGHTS times.
const SLIP_MIN := 1
const SLIP_MAX := 2
const SLIP_REACH := 0.33

static func _place_slips(m: Array, board: Array, rng: RandomNumberGenerator) -> void:
	var rows_n := m.size() - 1   # the boss row
	# the fewest fights from the pad up to and with each stop, and from each stop on to the boss
	var upto: Array = [[0]]
	for r in range(1, m.size()):
		var row: Array = []
		for j in m[r].size():
			var least := 99
			for i in m[r - 1].size():
				if _has(m[r - 1][i].get("to", []), j):
					least = mini(least, int(upto[r - 1][i]))
			row.append(least + (1 if is_fight(String(m[r][j].k)) else 0))
		upto.append(row)
	var onward: Array = []
	onward.resize(m.size())
	onward[rows_n] = [1]
	for r in range(rows_n - 1, -1, -1):
		var row: Array = []
		for p in m[r]:
			var least := 99
			for j in p.get("to", []):
				least = mini(least, int(onward[r + 1][int(j)]))
			row.append(least + (1 if is_fight(String(p.k)) else 0))
		onward[r] = row
	var want_n := SLIP_MIN + rng.randi() % (SLIP_MAX - SLIP_MIN + 1)
	var gaps: Array = range(1, rows_n - 2)   # it lands in rows 3 .. the last row before the boss
	var placed := 0
	var spare := 1 if want_n > 1 else 0   # two on a board: one fight to spare each, in case both are ridden
	while placed < want_n and not gaps.is_empty():
		var r: int = gaps[rng.randi() % gaps.size()]
		gaps.erase(r)
		gaps.erase(r - 1)
		gaps.erase(r + 1)
		var g: Dictionary = board[r]
		var na: int = m[r].size()
		var nb: int = m[r + 2].size()
		var opts: Array = []
		for k in SLOTS:
			if int(g.s[k]) == 1:
				continue
			for i in na:
				if not touches(na, i, k):
					continue
				for j in nb:
					var land: Dictionary = m[r + 2][j]
					if String(land.k) == "rest" or not _ok_ways(String(m[r][i].l), String(land.l)) or absf(stop_x(nb, j) - float(SLOT_X[k])) > SLIP_REACH:
						continue
					if int(upto[r][i]) + int(onward[r + 2][j]) < MIN_FIGHTS + spare:
						continue
					opts.append([k, i, j])
		if opts.is_empty():
			continue
		var o: Array = opts[rng.randi() % opts.size()]
		g.s[int(o[0])] = 1
		g.i[int(o[0])] = [int(o[1])]
		g["slip"] = {"k": int(o[0]), "to": int(o[2])}
		placed += 1

# the launcher of gap r: {"k", "to"} ({} = none)
static func slip_of(run: Dictionary, r: int) -> Dictionary:
	var g := gap(run, r)
	var s = g.get("slip", {})
	return s if typeof(s) == TYPE_DICTIONARY and s.has("k") else {}

# he stands on a launcher: the platform, two rows ahead, it will throw him to (-1 = he does not)
static func slip_to(run: Dictionary) -> int:
	var s := slip_of(run, int(run.get("step", 0)))
	if s.is_empty() or on_stone(run) != int(s.k) or run.has("to") or not bool(run.get("alive", true)):
		return -1
	return int(s.to)

# the slipstream throws him: the landing platform is his stop now (run.to, run.node, run.skip). "" = no launcher under him
static func go_slip(run: Dictionary) -> String:
	var j := slip_to(run)
	if j < 0:
		return ""
	var k := kind_at(run, int(run.get("step", 0)) + 2, j)
	run["to"] = j
	run["node"] = k
	run["skip"] = true
	return k

# the rows behind him when his stop's fight starts: a slipstream's landing is one row further on
static func eff_step(run: Dictionary) -> int:
	return int(run.get("step", 0)) + (1 if bool(run.get("skip", false)) else 0)

static func has_board(run: Dictionary) -> bool:
	return run.get("board") is Array and run.board.size() == STEPS and int(run.get("bv", 0)) == BOARD_V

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
		var at := clampi(int(run.get("at", 0)), 0, m[step].size() - 1)
		for s in SLOTS:
			if int(g.s[s]) == 1 and _has(g.i[s], at) and (retreats_left(run) > 0 or not _gap_dead(g, s)):
				out.stones.append(s)
		return out
	for n in [k - 1, k + 1]:
		if n >= 0 and n < SLOTS and int(g.s[n]) == 1 and int(g.x[mini(k, n)]) == 1:
			out.stones.append(n)
	for c in g.o[k]:
		out.stops.append(int(c))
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
		if _has(g.o[s], i):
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
		if not has_board(run) and not run.has("no_board") and m[1] is Array and not m[1].is_empty() and String(m[1][0].get("l", "")) != "":
			run["board"] = build_board(m, int(run.get("seed", 1)), route_of(run))   # a map with ways from before this board format
			run["bv"] = BOARD_V
			run.erase("on")
			run.erase("trail")
			if not has_board(run):
				run["no_board"] = true   # (its links cannot be laid over the stones: it keeps its dotted lanes)
			return true
		return false
	run["map"] = build_map(int(run.get("seed", 1)), route_of(run))
	run["shape"] = shape_of(int(run.get("seed", 1)), route_of(run))
	run["bv"] = BOARD_V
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
			out.append(int(c))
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
	var s := base + 1 + eff_step(run)
	if s - base >= 5:
		s += 1   # the 5th stage of a planet is its mini-boss stage: skipped, so no two stops share a stage
	s = clampi(s + int(vary(run).stage), base + 1, base + 9)   # WHO YOU FACE: a stage earlier or later, by the seed and the stop
	if s - base == 5:
		s += 1
	if kind == "elite":   # an elite is fought further up the planet: more bugs and its later kinds, not only more health
		s = mini(s + ELITE_UP, base + 9)
		if s - base == 5:
			s += 1
	return clampi(s, 1, StageData.MAX_STAGE)

static var ELITE_UP := 4

# WHO YOU FACE VARIES (2026-11-27, Rudy: "an RNG mixes and matches ... where the battles are, who
# you're facing"): fixed by the run's seed and the stop (so a fight tried again after a lost life is
# the same fight), a stop's fight is built from the stage one EARLIER, the same, or one LATER than its
# row says ("stage": -1 / 0 / +1; the first row always 0: a gentle start), and its waves are a slice
# of that stage starting 0, 1 or 2 waves in ("wave"; an elite 0 or 1): later waves of a stage are
# bigger and mix its kinds differently. The boss fight is always the planet's last waves.
static func vary(run: Dictionary) -> Dictionary:
	var row := eff_step(run) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 977 + row * 131 + int(run.get("to", run.get("at", 0))) * 17 + 9
	var st := (rng.randi() % 3) - 1
	var wv := rng.randi() % 3
	return {"stage": 0 if row <= 1 else st, "wave": wv}

# the bugs toughen as the run goes on, because your cards do too: +STEP_HP a stop
static var STEP_HP := 0.17
static var RUN_HP := 1.1          # and a run's bugs start tougher than the campaign's: it was too gentle (2026-11-10)
static var BOSS_HP := 2.2    # the boss stop's bugs on top of that (a var, like ELITE_HP: the route sims turn them)
# THE BOSS AND THE ELITES GROW WITH THE CARDS CARRIED (tried 2026-11-27 for the later planets, where a
# high-level hero collects so many cards that every way beats the boss): their bugs gain CARD_HP of
# health for every card level carried beyond CARD_FREE, up to x CARD_HP_CAP. CARD_HP 0 = off.
static var CARD_HP := 0.0
static var CARD_FREE := 16
static var CARD_HP_CAP := 3.0
static func card_hp(run: Dictionary) -> float:
	if CARD_HP <= 0.0 or not (String(run.get("node", "")) in ["boss", "elite"]):
		return 1.0
	var n := 0
	for id in card_levels(run):
		n += int(card_levels(run)[id])
	return minf(1.0 + CARD_HP * maxi(n - CARD_FREE, 0), CARD_HP_CAP)

static func step_hp(run: Dictionary) -> float:
	return card_hp(run) * RUN_HP * (1.0 + STEP_HP * eff_step(run)) * float(ROUTE_HP[route_of(run)]) * (BOSS_HP if String(run.get("node", "")) == "boss" else 1.0)

# a run's fights are short: the first waves of the stage; the boss fight is its last waves
static func trim_waves(waves: Array, kind: String, run: Dictionary = {}) -> Array:
	var n := int(WAVES.get(kind, 4))
	if waves.size() <= n:
		return waves
	if kind == "boss":
		return waves.slice(waves.size() - n)
	var from := 0
	if not run.is_empty():   # the slice of the stage this stop fights (never its last wave: that is the stage's own finale)
		from = clampi(mini(int(vary(run).wave), 1 if kind == "elite" else 2), 0, maxi(waves.size() - 1 - n, 0))
	return waves.slice(from, from + n)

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
	var skip := bool(run.get("skip", false))
	var ln := links(run)
	if skip:   # thrown by a slipstream: the row between is passed, not cleared
		run["at"] = int(run.get("to", 0))
		var path2: Array = run.get("path", [0])
		path2.append(-1)
		path2.append(int(run.at))
		run["path"] = path2
	elif not ln.is_empty():
		var to := int(run.get("to", ln[0]))
		if not ln.has(to):
			to = int(ln[0])
		run["at"] = to
		var path: Array = run.get("path", [0])
		path.append(to)
		run["path"] = path
	run.erase("to")
	run.erase("skip")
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
		if skip:
			walked.append([])
		run["stones"] = walked
	run.erase("on")
	run.erase("trail")
	run["step"] = int(run.get("step", 0)) + (2 if skip else 1)
	run["cleared"] = int(run.get("cleared", 0)) + 1
	run["node"] = ""

# the battle reports a fight: the state it ended in carries on, or the run ends
static func fight_done(run: Dictionary, won: bool, hp_share: float, shield_share: float, hull_share: float, cards: Dictionary) -> void:
	if not won:
		lose_life(run)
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
	if (LOCK_ON_WIN if bool(run.get("won", false)) else LOCK_ON_LOSS):
		var lock = save.get("run_lock", {})
		if typeof(lock) != TYPE_DICTIONARY:
			lock = {}
		lock[str(int(run.planet))] = int(run.get("ended", now())) + LOCK_HOURS * 3600
		save["run_lock"] = lock
	run["claimed"] = true
	save["run"] = run
	return r

# THREE LIVES, THEN A LOCKOUT (2026-11-27, Rudy: "maybe you have 3 chances to die and go back and do
# it ... after you completely lose, you don't get to try for another day ... but then it's not the
# same. It's completely different").
# A run has LIVES lives. A LOST FIGHT costs one and puts him back on the platform he flew from, as he
# was BEFORE that fight: a fight writes nothing to the run until it is won (fight_done), so the run in
# the save IS the snapshot: health, shield, hull, cards and field works are untouched by a loss; only
# the life is spent, and the stone he stood on is behind him (he is back on his stop). The stop he
# failed stays open: he may try it again (THE SAME FIGHT: its stage and waves are fixed by the seed,
# see vary) or go another way.
# Out of lives: the run is over (run-over screen, the reward for the stops cleared). ABANDONING a run
# is a lost run too (else abandon-and-restart would dodge the lockout).
# LOCKOUT: collecting a LOST run closes that planet's expedition (all its routes) for LOCK_HOURS from
# the moment it was lost; the next run there has a new seed, so a new layout. A WON run does not lock
# (LOCK_ON_WIN: one line to change). Dev mode ignores the lockout.
const LIVES := 3
const LOCK_ON_LOSS := true
const LOCK_ON_WIN := false
const LOCK_HOURS := 24
static var NOW := -1   # (the checks set a clock; -1 = the real one)

static func now() -> int:
	return NOW if NOW >= 0 else int(Time.get_unix_time_from_system())

static func lives_left(run: Dictionary) -> int:
	return clampi(int(run.get("lives", LIVES)), 0, LIVES)

static func lose_life(run: Dictionary) -> void:
	run["lives"] = lives_left(run) - 1
	run["lost"] = int(run.get("lost", 0)) + 1
	run["node"] = ""
	run.erase("to")
	run.erase("skip")
	run.erase("on")
	run.erase("trail")
	if lives_left(run) <= 0:
		run["alive"] = false
		run["ended"] = now()

static func abandon(run: Dictionary) -> void:
	if bool(run.get("alive", true)):
		run["alive"] = false
		run["won"] = false
		run["ended"] = now()

# seconds until this planet's expedition opens again (0 = open)
static func locked_s(save: Dictionary, planet: int) -> int:
	if DevTools.on:
		return 0
	var lock = save.get("run_lock", {})
	if typeof(lock) != TYPE_DICTIONARY:
		return 0
	return maxi(int(lock.get(str(planet), 0)) - now(), 0)

# A NEW SEED EVERY RUN: never the seed of the run before, and a layout family other than the last
# one's, so two runs in a row cannot look the same (save "run_last" = {seed, shape})
static func fresh_seed(save: Dictionary, route: int, rng: RandomNumberGenerator = null) -> int:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var last = save.get("run_last", {})
	if typeof(last) != TYPE_DICTIONARY:
		last = {}
	var sd := 1
	for attempt in 40:
		sd = rng.randi() % 1000000 + 1
		if sd != int(last.get("seed", 0)) and shape_of(sd, route) != String(last.get("shape", "")):
			break
	save["run_last"] = {"seed": sd, "shape": shape_of(sd, route)}
	return sd
