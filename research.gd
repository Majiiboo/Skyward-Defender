class_name Research
extends RefCounted
# THE RESEARCH LAB (2026-11-10), ONE TREE since 2026-12-04 (RESEARCH-TREE-PLAN.md; the nodes are in
# research_tree.gd). Slow, permanent upgrades that run on REAL time: start a node, come back when it is done,
# collect it, start the next. One runs at a time. A node's tier sets its time and price (10 min .. 24 h; coins,
# and from tier 2 Alloy and Cells; a keystone also takes one Void Core). Crystals finish a node at once (1 crystal
# for every RUSH_MIN minutes left). A node opens once every node it needs is done.
# Opens once stage RESEARCH_FROM is cleared.
# Save "research_tree": {"done": [node ids], "active": node id, "done_at": unix seconds, "hw": the lab's high-water
# clock, "last": the node started last}. An old save's "research": {"levels": {project: 0..5}, "active", ...} is read
# as that stat's nodes 1..k (and a running project as finished, free: it was paid for). The old entry is left in the
# save one version (and in the .bak), then goes (section 7 of the plan).

const RESEARCH_FROM := 12
const MAX_LEVEL := 5
const TIME_S := [600, 7200, 28800, 57600, 86400]          # seconds for tier 1..5: 10 min, 2 h, 8 h, 16 h, 24 h (Rudy 2026-12-04: slower; tiers 1-2 of every branch were done by stage 15. Was 1 min, 30 min, 4 h, 12 h, 24 h)
const COST := [500, 1500, 4000, 9000, 20000]             # coins for tier 1..5
# THE LAB IS BUILT FROM ALLOY AND CELLS (2026-12-02, REVIEW-materials.md): tiers 2..5 also take Alloy Scrap and
# Plasma Cells, on top of the coins. The 40 old nodes take 38,800 Alloy and 5,200 Cells, exactly the old Lab.
const PARTS := [{}, {"alloy": 150, "cell": 15}, {"alloy": 500, "cell": 60}, {"alloy": 1400, "cell": 175}, {"alloy": 2800, "cell": 400}]
const RUSH_MIN := 1.5                                    # minutes one crystal buys (24 h = 960 crystals, 10 min = 7)
const RUSH_FLOOR := 2
# today's eight Lab projects: the "old" nodes are their levels. "per" = what one level weighs; "stat" = the fight's key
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
const NEW_STATS := ["pierce", "bld", "pulse", "drone_rate", "patrol"]

static func now() -> int:
	return int(Time.get_unix_time_from_system())

static func open(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RESEARCH_FROM

# ------------------------------------------------------------------------------------------------ the save
static func read(save: Dictionary) -> Dictionary:
	var out := {"done": [], "active": "", "done_at": 0, "last": "", "hw": 0, "levels": {}}
	var t = save.get("research_tree", null)
	if typeof(t) == TYPE_DICTIONARY:
		var dn = t.get("done", [])
		if typeof(dn) == TYPE_ARRAY:
			for id in dn:
				if ResearchTree.NODES.has(String(id)) and not (out.done as Array).has(String(id)):
					out.done.append(String(id))
		out.hw = maxi(int(t.get("hw", 0)), 0)   # the lab's high-water clock (night round 4, _now_for)
		if ResearchTree.NODES.has(String(t.get("last", ""))):
			out.last = String(t.last)
		var act := String(t.get("active", ""))
		if ResearchTree.NODES.has(act) and not (out.done as Array).has(act):
			out.active = act
			out.done_at = int(t.get("done_at", 0))
	else:
		var conv := from_old(save.get("research", {}))
		out.done = conv.done
		out.hw = int(conv.hw)
	out.levels = _levels(out.done)
	return out

# OLD SAVES (the plan's section 7): Lab level k of a project = that stat's nodes 1..k, nothing more, nothing less.
# A project that was running finishes, free (it was paid for). A converted node counts even when a node it would
# need is not done (W1, say): that one simply stays open to buy.
static func from_old(r) -> Dictionary:
	var out := {"done": [], "hw": 0}
	if typeof(r) != TYPE_DICTIONARY:
		return out
	var lv := {}
	var raw = r.get("levels", {})
	if typeof(raw) == TYPE_DICTIONARY:
		for id in raw:
			if PROJECTS.has(String(id)):
				lv[String(id)] = clampi(int(raw[id]), 0, MAX_LEVEL)
	var act := String(r.get("active", ""))
	if PROJECTS.has(act):
		lv[act] = mini(int(lv.get(act, 0)) + 1, MAX_LEVEL)
	for pid in ORDER:
		var ids := ResearchTree.nodes_of(String(pid))
		for k in int(lv.get(pid, 0)):
			out.done.append(String(ids[k]))
	out.hw = maxi(int(r.get("hw", 0)), 0)
	return out

# the old projects' levels, worked out from the done nodes (each stat's nodes are a chain: k done = level k)
static func _levels(done: Array) -> Dictionary:
	var out := {}
	for pid in ORDER:
		var n := 0
		for id in ResearchTree.nodes_of(String(pid)):
			if done.has(id):
				n += 1
		if n > 0:
			out[String(pid)] = n
	return out

static func _write(save: Dictionary, r: Dictionary) -> void:
	save["research_tree"] = {"done": (r.done as Array).duplicate(), "active": String(r.active), "done_at": int(r.done_at), "hw": int(r.get("hw", 0)), "last": String(r.get("last", ""))}

# ------------------------------------------------------------------------------------------------ nodes
static func node(id: String) -> Dictionary:
	return ResearchTree.NODES.get(id, {})

static func tier(id: String) -> int:
	return int(node(id).get("tier", 1))

static func node_name(id: String) -> String:
	return String(node(id).get("name", id))

static func is_done(r: Dictionary, id: String) -> bool:
	return (r.done as Array).has(id)

# every node it needs is done
static func is_open(r: Dictionary, id: String) -> bool:
	for n in node(id).get("needs", []):
		if not is_done(r, String(n)):
			return false
	return true

# a keystone of a branch top whose OTHER keystone is researched (or running): it stays dark (swap to take it)
static func pick_taken(r: Dictionary, id: String) -> String:
	var p := String(node(id).get("pick", ""))
	if p == "":
		return ""
	for oid in ResearchTree.ORDER:
		if String(oid) != id and String(node(String(oid)).get("pick", "")) == p and (is_done(r, String(oid)) or String(r.active) == String(oid)):
			return String(oid)
	return ""

# what one node gives: {"stat": key, "amt": float} (a keystone: {"key": id})
static func node_gain(id: String) -> Dictionary:
	var n := node(id)
	match String(n.get("kind", "")):
		"old":
			var pid := String(n.proj)
			return {"stat": String(PROJECTS[pid].stat), "amt": amount(pid, int(n.k)) - amount(pid, int(n.k) - 1)}
		"new":
			return {"stat": String(n.stat), "amt": float(n.amt)}
	return {"key": id}

# what a node gives, in words ("Hero damage +4%", "Pierce chance +5%" ...)
static func node_text(id: String) -> String:
	var n := node(id)
	match String(n.get("kind", "")):
		"old":
			var pid := String(n.proj)
			var g := node_gain(id)
			return "%s +%d%%" % [String(LABEL[pid]), roundi(float(g.amt) * 100.0)]
		"new":
			return String(ResearchTree.NEW_TEXT[String(n.stat)]) % roundi(float(n.amt) * 100.0)
	return String(n.get("text", ""))

# the stat in two words (the totals sheet): an old project's label, a new kind's, a keystone's name
static func node_label(id: String) -> String:
	var n := node(id)
	match String(n.get("kind", "")):
		"old":
			return String(LABEL[String(n.proj)])
		"new":
			return String(ResearchTree.NEW_LABEL[String(n.stat)])
	return String(n.get("name", id))

# the node's picture: Luna's tree art when it is painted (tree/key_<id>.png, tree/step_<kind>.png), else the
# lab's own pictures
static var _pics := {}
static func node_pic(id: String) -> Texture2D:
	if _pics.has(id):
		return _pics[id]
	var n := node(id)
	var tex: Texture2D = null
	var luna := ""
	match String(n.get("kind", "")):
		"key":
			luna = "res://tree/key_%s.png" % id.to_lower().replace("-", "_")
		"new":
			luna = "res://tree/step_%s.png" % String(n.stat)
	if id == "R":
		luna = "res://tree/root.png"
	if luna != "" and ResourceLoader.exists(luna):
		tex = load(luna)
	if tex == null:
		match String(n.get("kind", "")):
			"old":
				tex = UIKit.ic(String(PROJECTS[String(n.proj)].icon))
			"new":
				tex = UIKit.ic(String(ResearchTree.NEW_PIC[String(n.stat)]), "ic_lab")
			"key":
				tex = UIKit.ic(String(n.get("pic", "ic_lab")), "ic_lab")
	if id == "R" and not (luna != "" and ResourceLoader.exists(luna)):
		tex = lab_pic()
	_pics[id] = tex
	return tex

static func node_cost(id: String) -> int:
	return cost(tier(id) - 1)

# the Alloy, Cells (and a keystone's Void Core) this node takes
static func node_parts(id: String) -> Dictionary:
	var p := parts(tier(id) - 1)
	if ResearchTree.is_key(id):
		p["core"] = ResearchTree.KEY_CORES
	return p

static func node_time(id: String) -> int:
	return time_s(tier(id) - 1)

# what of a node's parts this save lacks, {} when it has all of it
static func node_short(save: Dictionary, id: String) -> Dictionary:
	var have := Parts.read(save)
	var need := node_parts(id)
	var out := {}
	for k in need:
		if int(have.get(k, 0)) < int(need[k]):
			out[k] = int(need[k]) - int(have.get(k, 0))
	return out

# its state on the map: "done", "running", "ready", "open", "locked", "dark" (the keystone not picked)
static func state(r: Dictionary, id: String) -> String:
	if is_done(r, id):
		return "done"
	if String(r.active) == id:
		return "ready" if left_s(r) == 0 else "running"
	if pick_taken(r, id) != "":
		return "dark"
	return "open" if is_open(r, id) else "locked"

# an old project id stands for its next node (old callers and tools: start(save, "optics"))
static func _resolve(r: Dictionary, id: String) -> String:
	if ResearchTree.NODES.has(id):
		return id
	if PROJECTS.has(id):
		var ids := ResearchTree.nodes_of(id)
		var lv := level(r, id)
		return String(ids[lv]) if lv < ids.size() else String(ids[ids.size() - 1])
	return id

# ------------------------------------------------------------------------------------------------ the gold button
# THE ONE GOLD BUTTON: of the nodes that can start now, the next on the path you were on (a node that needs the one
# you ran last; the cheapest of those, then the map's order), else the cheapest one. "" = none startable, or a tie
# on price off the path. A fresh tree has only the root open, so it suggests the root.
static func suggested(save: Dictionary, r: Dictionary) -> String:
	var can: Array = []
	for id in ResearchTree.ORDER:
		if why_not_start(save, r, String(id)) == "":
			can.append(String(id))
	if can.is_empty():
		return ""
	var last := String(r.get("last", ""))
	if last != "":
		var best := ""
		for id in can:
			if (node(String(id)).needs as Array).has(last) and (best == "" or node_cost(String(id)) < node_cost(best)):
				best = String(id)
		if best != "":
			return best
	return _cheapest(can)

static func _cheapest(ids: Array) -> String:
	var best := ""
	var low := -1
	var tie := false
	for id in ids:
		var c := node_cost(String(id))
		if low < 0 or c < low:
			low = c
			best = String(id)
			tie = false
		elif c == low:
			tie = true
	return "" if tie else best

# the Next button's target: the suggestion, else the cheapest open node (even when it cannot be paid yet), else
# the first open node in the map's order; "" when everything is done
static func next_target(save: Dictionary, r: Dictionary) -> String:
	var s := suggested(save, r)
	if s != "":
		return s
	var open_ids: Array = []
	for id in ResearchTree.ORDER:
		if state(r, String(id)) == "open":
			open_ids.append(String(id))
	if open_ids.is_empty():
		return ""
	var c := _cheapest(open_ids)
	return c if c != "" else String(open_ids[0])

static func level(r: Dictionary, id: String) -> int:
	return int((r.get("levels", {}) as Dictionary).get(id, 0))

static func text(id: String, lv: int) -> String:
	return String(PROJECTS[id].text) % roundi(amount(id, lv) * 100.0)

# THE LATE LAB LEVELS (2026-12-02, REVIEW-buildings-2.md): a level weighs LEVEL_W of "per" (Lv.1-2 as before;
# Lv.3 2, Lv.4 3, Lv.5 4), so a project at Lv.5 gives 11 x per. Salvage (coins) stays a straight line.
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

# by tier index (0 = tier 1)
static func cost(lv: int) -> int:
	return int(COST[clampi(lv, 0, MAX_LEVEL - 1)])

static func parts(lv: int) -> Dictionary:
	return (PARTS[clampi(lv, 0, MAX_LEVEL - 1)] as Dictionary).duplicate()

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

# seconds left on the running node (0 = ready to collect, -1 = nothing running)
static func left_s(r: Dictionary) -> int:
	if String(r.active) == "":
		return -1
	# never more than one whole node (night round 4: a phone clock set back after the start)
	return clampi(int(r.done_at) - now(), 0, node_time(String(r.active)))

# THE LAB'S CLOCK ONLY MOVES FORWARD (night round 4): a start counts from the latest time the lab has seen.
static func _now_for(r: Dictionary) -> int:
	return maxi(now(), int(r.get("hw", 0)))

static func ready(save: Dictionary) -> bool:
	return open(save) and left_s(read(save)) == 0

static func idle(save: Dictionary) -> bool:
	return open(save) and left_s(read(save)) < 0

static func why_not_start(save: Dictionary, r: Dictionary, id: String) -> String:
	id = _resolve(r, id)
	if not ResearchTree.NODES.has(id):
		return "Unknown"
	if String(r.active) != "":
		return "The lab is busy"
	if is_done(r, id):
		return "Finished"
	if not is_open(r, id):
		return "Locked"
	if pick_taken(r, id) != "":
		return "You picked %s" % node_name(pick_taken(r, id))
	if not DevTools.on and int(save.get("coins", 0)) < node_cost(id):
		return "%s coins needed" % UIKit.num(node_cost(id))
	if not DevTools.on:
		var short := node_short(save, id)
		if short.has("alloy"):
			return "%s Alloy needed" % UIKit.num(int(short.alloy))
		if short.has("cell"):
			return "%s Cells needed" % UIKit.num(int(short.cell))
		if short.has("core"):
			return "%d Void Core needed" % int(short.core)
	return ""

static func start(save: Dictionary, id: String) -> String:
	var r := read(save)
	id = _resolve(r, id)
	var why := why_not_start(save, r, id)
	if why != "":
		return why
	why = Parts.pay(save, node_cost(id), node_parts(id), false)   # coins + Alloy + Cells (+ a Core) (dev mode: free)
	if why != "":
		return why
	r.active = id
	r.last = id
	r.hw = _now_for(r)
	r.done_at = int(r.hw) + node_time(id)
	_write(save, r)
	return ""

# take a finished node: it is done, the lab is free again. Returns the node id ("" = not ready)
static func collect(save: Dictionary) -> String:
	var r := read(save)
	if left_s(r) != 0:
		return ""
	var id := String(r.active)
	if not (r.done as Array).has(id):
		r.done.append(id)
	r.active = ""
	r.done_at = 0
	r.hw = _now_for(r)
	_write(save, r)
	return id

static func rush_cost(r: Dictionary) -> int:
	var s := left_s(r)
	if s <= 0:
		return 0
	return maxi(int(ceil(s / 60.0 / RUSH_MIN)), RUSH_FLOOR)

# finish the running node now with crystals; "" on success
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
	_write(save, r)
	return ""

# THE KEYSTONE SWAP (decision 3): the other keystone of a branch top for SWAP_COINS. The researched one goes dark,
# the other is yours at once (step nodes never refund). "" on success.
static func why_not_swap(save: Dictionary, r: Dictionary, id: String) -> String:
	var had := pick_taken(r, id)
	if had == "" or not is_done(r, had):
		return "Nothing to swap"
	if String(r.active) != "":
		return "The lab is busy"
	if not is_open(r, id):
		return "Locked"
	if not DevTools.on and int(save.get("coins", 0)) < ResearchTree.SWAP_COINS:
		return "%s coins needed" % UIKit.num(ResearchTree.SWAP_COINS)
	return ""

static func swap(save: Dictionary, id: String) -> String:
	var r := read(save)
	var why := why_not_swap(save, r, id)
	if why != "":
		return why
	if not DevTools.on:
		save["coins"] = int(save.get("coins", 0)) - ResearchTree.SWAP_COINS
	var had := pick_taken(r, id)
	r.done.erase(had)
	r.done.append(id)
	_write(save, r)
	return ""

# what the finished nodes give a fight: the eight old stats and the five new kinds, as shares
static func bonus(save: Dictionary) -> Dictionary:
	var out := {"shield": 0.0, "hull": 0.0, "damage": 0.0, "hp": 0.0, "crit": 0.0, "drone": 0.0, "ability": 0.0, "coins": 0.0,
		"pierce": 0.0, "bld": 0.0, "pulse": 0.0, "drone_rate": 0.0, "patrol": 0.0}
	var r := read(save)
	for id in r.done:
		var g := node_gain(String(id))
		if g.has("stat"):
			out[String(g.stat)] = float(out[String(g.stat)]) + float(g.amt)
	return out

# the keystones in force (researched ones; a swapped-out one is not in "done")
static func keys(save: Dictionary) -> Array:
	var out: Array = []
	for id in read(save).done:
		if ResearchTree.is_key(String(id)):
			out.append(String(id))
	return out

# "2h 05m" / "14m" / "40s"
static func time_text(s: int) -> String:
	if s >= 3600:
		return "%dh %02dm" % [s / 3600, (s % 3600) / 60]
	if s >= 60:
		return "%dm" % int(ceil(s / 60.0))
	return "%ds" % s

# ---------------------------------------------------------------- display helpers
# the stat in two words (the totals sheet, the chips)
const LABEL := {"shield_cells": "Base shield", "hull_alloy": "Base hull", "ammunition": "Hero damage", "field_medic": "Hero health",
	"optics": "Crit rate", "drone_ai": "Drone damage", "power_grid": "Ability charge", "salvage": "Fight coins"}

# the percent `lv` levels give (3 levels of Shield Cells = 9)
static func pct(id: String, lv: int) -> int:
	return roundi(amount(id, lv) * 100.0)

# how far the running node is, 0..1 (1 = ready; 0 when nothing runs)
static func share(r: Dictionary) -> float:
	var left := left_s(r)
	if left < 0:
		return 0.0
	return clampf(1.0 - float(left) / maxf(float(node_time(String(r.active))), 1.0), 0.0, 1.0)

# the lab is free AND a node can be started now
static func can_start_any(save: Dictionary) -> bool:
	if not idle(save):
		return false
	var r := read(save)
	for id in ResearchTree.ORDER:
		if why_not_start(save, r, String(id)) == "":
			return true
	return false

# something to do in the lab right now: collect, or start (the red dot on its buttons)
static func wants(save: Dictionary) -> bool:
	return ready(save) or can_start_any(save)

# every node done (keystones: one of each pick)
static func all_done(r: Dictionary) -> bool:
	for id in ResearchTree.ORDER:
		var st := state(r, String(id))
		if st != "done" and st != "dark":
			return false
	return true

# the lab's own picture (icons/ic_lab.png)
static func lab_pic() -> Texture2D:
	return UIKit.ic("ic_lab", "mat_coil")
