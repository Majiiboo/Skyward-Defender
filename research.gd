class_name Research
extends RefCounted
# THE RESEARCH LAB (2026-11-10). Slow, permanent upgrades that run on REAL time: start a project,
# come back when it is done, collect it, start the next. One runs at a time. Each project has
# MAX_LEVEL levels; a level costs coins and takes longer than the one before (one minute up to
# a full day). Crystals finish a project at once (1 crystal for every RUSH_MIN minutes left).
# It is a reason to open the game again, and a place for crystals to go.
# Opens once stage RESEARCH_FROM is cleared. Save "research": {"levels": {id: n}, "active": id,
# "done_at": unix seconds}.

const RESEARCH_FROM := 12
const MAX_LEVEL := 5
const TIME_S := [60, 1800, 14400, 43200, 86400]            # seconds for level 1..5: 1 min, 30 min, 4 h, 12 h, 24 h (Rudy 2026-11-30)
const COST := [500, 1500, 4000, 9000, 20000]             # coins for level 1..5
# THE LAB IS BUILT FROM ALLOY AND CELLS (2026-12-02, REVIEW-materials.md): levels 2..5 also take Alloy
# Scrap and Plasma Cells, on top of the coins. Both piled up by the thousand with nothing to spend
# them on (a 20-minute player held 24,000 Alloy and 4,300 Cells after seven weeks). All 40 levels take
# 38,800 Alloy and 5,200 Cells. Sized so a normal player always has them when he has the coins: the
# coins stay the brake, the pace does not move (economy_check: the same stages on the same days). Crystals
# do not stand in for them here.
const PARTS := [{}, {"alloy": 150, "cell": 15}, {"alloy": 500, "cell": 60}, {"alloy": 1400, "cell": 175}, {"alloy": 2800, "cell": 400}]
const RUSH_MIN := 1.5                                    # minutes one crystal buys (24 h = 960 crystals, 1 min = 2)
const RUSH_FLOOR := 2
# "per" = what one level gives; "stat" = what the fight reads (Research.bonus)
const PROJECTS := {
	"shield_cells": {"name": "Shield Cells",   "icon": "lab_shield_cells",   "stat": "shield",  "per": 0.03, "text": "Base shield +%d%%"},
	"hull_alloy":   {"name": "Hull Alloy",     "icon": "lab_hull_alloy", "stat": "hull",    "per": 0.03, "text": "Base hull +%d%%"},
	"ammunition":   {"name": "Ammunition",     "icon": "lab_ammunition",   "stat": "damage",  "per": 0.02, "text": "Hero damage +%d%%"},
	"field_medic":  {"name": "Field Medicine", "icon": "lab_field_medic",   "stat": "hp",      "per": 0.03, "text": "Hero health +%d%%"},
	"optics":       {"name": "Optics",         "icon": "lab_optics",   "stat": "crit",    "per": 0.01, "text": "Crit rate +%d%%"},
	"drone_ai":     {"name": "Drone Brains",   "icon": "lab_drone_ai", "stat": "drone",   "per": 0.05, "text": "Drone damage +%d%%"},
	"power_grid":   {"name": "Power Grid",     "icon": "lab_power_grid", "stat": "ability", "per": 0.03, "text": "The ability charges %d%% faster"},
	"salvage":      {"name": "Salvage Crews",  "icon": "lab_salvage",   "stat": "coins",   "per": 0.03, "text": "Coins from fights +%d%%"},
}
const ORDER := ["shield_cells", "hull_alloy", "ammunition", "field_medic", "optics", "drone_ai", "power_grid", "salvage"]

static func now() -> int:
	return int(Time.get_unix_time_from_system())

static func open(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RESEARCH_FROM

static func read(save: Dictionary) -> Dictionary:
	var out := {"levels": {}, "active": "", "done_at": 0, "last": ""}
	var r = save.get("research", {})
	if typeof(r) != TYPE_DICTIONARY:
		return out
	var lv = r.get("levels", {})
	if typeof(lv) == TYPE_DICTIONARY:
		for id in lv:
			if PROJECTS.has(id):
				out.levels[id] = clampi(int(lv[id]), 0, MAX_LEVEL)
	out["hw"] = maxi(int(r.get("hw", 0)), 0)   # the lab's high-water clock (night round 4, _now_for)
	if PROJECTS.has(String(r.get("last", ""))):
		out.last = String(r.last)
	if PROJECTS.has(String(r.get("active", ""))):
		out.active = String(r.active)
		out.done_at = int(r.get("done_at", 0))
	return out

# THE ONE GOLD BUTTON (Rudy 2026-11-18): of the projects that can start now, the one the page
# suggests: the project you ran last (carry on down that path), else the cheapest when one is
# cheaper than every other. "" = no suggestion (a tie on a fresh lab: we do not pick for the player).
static func suggested(save: Dictionary, r: Dictionary) -> String:
	var can: Array = []
	for id in ORDER:
		if why_not_start(save, r, String(id)) == "":
			can.append(String(id))
	if can.is_empty():
		return ""
	if can.has(String(r.get("last", ""))):
		return String(r.last)
	var best := ""
	var low := -1
	var tie := false
	for id in can:
		var c := cost(level(r, String(id)))
		if low < 0 or c < low:
			low = c
			best = String(id)
			tie = false
		elif c == low:
			tie = true
	return "" if tie else best

static func level(r: Dictionary, id: String) -> int:
	return int(r.levels.get(id, 0))

static func text(id: String, lv: int) -> String:
	return String(PROJECTS[id].text) % roundi(amount(id, lv) * 100.0)

# THE LATE LAB LEVELS (2026-12-02, REVIEW-buildings-2.md): a level weighs LEVEL_W of "per" (Lv.1-2 as before;
# Lv.3 2, Lv.4 3, Lv.5 4), so the 4,000-, 9,000- and 20,000-coin levels and their long waits are worth it:
# a project at Lv.5 gives 11 x per (was 5 x). Salvage (coins) stays a straight line: the income is not touched.
static var LEVEL_W: Array = [1.0, 1.0, 2.0, 3.0, 4.0]   # (SIM_LAB_W in tools/balance_sim.gd)
const LINEAR := ["salvage"]
static func amount(id: String, lv: int) -> float:
	var n := clampi(lv, 0, MAX_LEVEL)
	if LINEAR.has(id):
		return float(PROJECTS[id].per) * n
	var w := 0.0
	for i in n:
		w += float(LEVEL_W[i])
	return float(PROJECTS[id].per) * w

static func cost(lv: int) -> int:
	return int(COST[clampi(lv, 0, MAX_LEVEL - 1)])

# the Alloy and Cells level lv + 1 takes ({} for level 1)
static func parts(lv: int) -> Dictionary:
	return (PARTS[clampi(lv, 0, MAX_LEVEL - 1)] as Dictionary).duplicate()

# what of parts(lv) this save lacks, {} when it has all of it
static func parts_short(save: Dictionary, lv: int) -> Dictionary:
	var have := Parts.read(save)
	var need := parts(lv)
	var out := {}
	for k in need:
		if int(have.get(k, 0)) < int(need[k]):
			out[k] = int(need[k]) - int(have.get(k, 0))
	return out

static func time_s(lv: int) -> int:
	return int(TIME_S[clampi(lv, 0, MAX_LEVEL - 1)])

# seconds left on the running project (0 = ready to collect, -1 = nothing running)
static func left_s(r: Dictionary) -> int:
	if String(r.active) == "":
		return -1
	# never more than one full level (night round 4): a phone clock set back after the start showed "26h" on a
	# 24 h project and asked a rush price above a full rush
	return clampi(int(r.done_at) - now(), 0, time_s(level(r, String(r.active))))

# THE LAB'S CLOCK ONLY MOVES FORWARD (night round 4): a project started with the phone clock set back ended in the
# real past and could be collected at once. A start counts from the latest time the lab has seen: this clock or the
# lab's own stamp "hw" (written on every start, collect and rush).
static func _now_for(r: Dictionary) -> int:
	return maxi(now(), int(r.get("hw", 0)))

static func ready(save: Dictionary) -> bool:
	return open(save) and left_s(read(save)) == 0

static func idle(save: Dictionary) -> bool:
	return open(save) and left_s(read(save)) < 0

static func why_not_start(save: Dictionary, r: Dictionary, id: String) -> String:
	if String(r.active) != "":
		return "The lab is busy"
	if level(r, id) >= MAX_LEVEL:
		return "Finished"
	if not DevTools.on and int(save.get("coins", 0)) < cost(level(r, id)):
		return "%s coins needed" % UIKit.num(cost(level(r, id)))
	if not DevTools.on:
		var short := parts_short(save, level(r, id))
		if short.has("alloy"):
			return "%s Alloy needed" % UIKit.num(int(short.alloy))
		if short.has("cell"):
			return "%s Cells needed" % UIKit.num(int(short.cell))
	return ""

static func start(save: Dictionary, id: String) -> String:
	var r := read(save)
	var why := why_not_start(save, r, id)
	if why != "":
		return why
	why = Parts.pay(save, cost(level(r, id)), parts(level(r, id)), false)   # coins + Alloy + Cells (dev mode: free)
	if why != "":
		return why
	r.active = id
	r.last = id
	r.hw = _now_for(r)
	r.done_at = int(r.hw) + time_s(level(r, id))
	save["research"] = r
	return ""

# take a finished project: its level goes up, the lab is free again. Returns the project id ("" = not ready)
static func collect(save: Dictionary) -> String:
	var r := read(save)
	if left_s(r) != 0:
		return ""
	var id := String(r.active)
	r.levels[id] = mini(level(r, id) + 1, MAX_LEVEL)
	r.active = ""
	r.done_at = 0
	r.hw = _now_for(r)
	save["research"] = r
	return id

static func rush_cost(r: Dictionary) -> int:
	var s := left_s(r)
	if s <= 0:
		return 0
	return maxi(int(ceil(s / 60.0 / RUSH_MIN)), RUSH_FLOOR)

# finish the running project now with crystals; "" on success
static func rush(save: Dictionary) -> String:
	var r := read(save)
	var c := rush_cost(r)
	if c <= 0:
		return "Nothing to hurry"
	if not DevTools.on:
		if int(save.get("crystals", 0)) < c:
			return "%d crystals needed" % c
		save["crystals"] = int(save.get("crystals", 0)) - c
	r.done_at = now()
	r.hw = _now_for(r)
	save["research"] = r
	return ""

# what the finished levels give a fight
static func bonus(save: Dictionary) -> Dictionary:
	var out := {"shield": 0.0, "hull": 0.0, "damage": 0.0, "hp": 0.0, "crit": 0.0, "drone": 0.0, "ability": 0.0, "coins": 0.0}
	var r := read(save)
	for id in r.levels:
		out[String(PROJECTS[id].stat)] = float(out[String(PROJECTS[id].stat)]) + amount(String(id), int(r.levels[id]))
	return out

# "2h 05m" / "14m" / "40s"
static func time_text(s: int) -> String:
	if s >= 3600:
		return "%dh %02dm" % [s / 3600, (s % 3600) / 60]
	if s >= 60:
		return "%dm" % int(ceil(s / 60.0))
	return "%ds" % s

# ---------------------------------------------------------------- display helpers (the lab page, 2026-11-30)
# Nothing below changes a rule or a number: it only says how the page shows them.

# the three sub-tabs of the page
const GROUPS := [
	{"name": "Defence", "ids": ["shield_cells", "hull_alloy", "field_medic"]},
	{"name": "Attack",  "ids": ["ammunition", "optics", "drone_ai"]},
	{"name": "Support", "ids": ["power_grid", "salvage"]},
]
# the stat in two words (the totals strip, the chips) and one line of flavour (the info sheet)
const LABEL := {"shield_cells": "Base shield", "hull_alloy": "Base hull", "ammunition": "Hero damage", "field_medic": "Hero health",
	"optics": "Crit rate", "drone_ai": "Drone damage", "power_grid": "Ability charge", "salvage": "Fight coins"}
const FLAVOUR := {
	"shield_cells": "Denser cells for the dome.",
	"hull_alloy":   "A tougher mix for the base plates.",
	"ammunition":   "Hotter rounds. Every shot hits harder.",
	"field_medic":  "Better patches and a sturdier suit.",
	"optics":       "Sharper sights. More shots land where it hurts.",
	"drone_ai":     "The drone learns to pick its targets.",
	"power_grid":   "More power to the suit.",
	"salvage":      "Crews that strip every wreck after a fight.",
}

static func group_of(id: String) -> int:
	for g in GROUPS.size():
		if (GROUPS[g].ids as Array).has(id):
			return g
	return 0

# the percent `lv` levels give (3 levels of Shield Cells = 9)
static func pct(id: String, lv: int) -> int:
	return roundi(amount(id, lv) * 100.0)

# "+3% → +6%" for the next level, "+15%" when there is no next one
static func gain_text(id: String, lv: int) -> String:
	if lv >= MAX_LEVEL:
		return "+%d%%" % pct(id, MAX_LEVEL)
	return "+%d%%  →  +%d%%" % [pct(id, lv), pct(id, lv + 1)]

# how far the running project is, 0..1 (1 = ready; 0 when nothing runs)
static func share(r: Dictionary) -> float:
	var left := left_s(r)
	if left < 0:
		return 0.0
	return clampf(1.0 - float(left) / maxf(float(time_s(level(r, String(r.active)))), 1.0), 0.0, 1.0)

# the lab is free AND a project can be started now (coins for it, not everything finished)
static func can_start_any(save: Dictionary) -> bool:
	if not idle(save):
		return false
	var r := read(save)
	for id in ORDER:
		if why_not_start(save, r, String(id)) == "":
			return true
	return false

# something to do in the lab right now: collect, or start (the red dot on its buttons)
static func wants(save: Dictionary) -> bool:
	return ready(save) or can_start_any(save)

# the lab's own picture (icons/ic_lab.png once the artist paints it; a borrowed one until then)
static func lab_pic() -> Texture2D:
	return UIKit.ic("ic_lab", "mat_coil")
