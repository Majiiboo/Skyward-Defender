class_name Research
extends RefCounted
# THE RESEARCH LAB (2026-11-10), ONE TREE since 2026-12-04 (RESEARCH-TREE-PLAN.md; the nodes are in
# research_tree.gd). Slow, permanent upgrades that run on REAL time: start a level, come back when it is done,
# collect it, start the next. One runs at a time (one bench). Crystals finish a level at once (1 crystal for every
# RUSH_MIN minutes left). A node opens once every node it needs is FULLY done (all its levels).
# LEVELS INSIDE NODES (Rudy 2026-12-04, the plan's section 13): tier 1-3 step nodes have 3 levels, tier 4-5 step
# nodes 2, the root and every keystone 1 (node_levels). Each level is STARTED BY HAND and paid when started (no
# auto-continue, no second bench). Its wait is in WAIT_S (one table: 1 min at the root .. 48 h for a cross
# keystone). A node's whole gain and whole price stay what they were (node_gain; tier COST / PARTS), split over its
# levels and growing (SPLIT_3 20/30/50, SPLIT_2 40/60). Each level's gain is rounded to GAIN_STEP (+0.5%) and never
# under it; a small node (its level 1 would read under +0.5%) takes the flatter SPLIT_3_SMALL 25/35/40; the last
# level takes the rest, so the levels add up to the node exactly. A node too small for three such steps (X1, X2:
# +1 crit) has as many levels as it can fill (2). Prices split the same way (rounded so they add up exactly);
# keystones keep their Void Core.
# Opens once stage RESEARCH_FROM is cleared.
# Save "research_tree": {"done": [FULLY done node ids], "lv": {node id: levels done, only nodes part-way},
# "active": node id (its next level runs), "done_at": unix seconds, "run_s": the running level's whole wait, "hw": the
# lab's high-water clock, "last": the node started last}. A save from before the levels (no "lv" / "run_s"): a done
# node is all its levels; a node running then keeps its end time (its old tier wait, OLD_TIME_S, bounds it) and,
# as that start paid the whole node, finishes ALL its levels ("whole": true while it runs). An older build reads "done" / "active" and ignores the rest.
# An old Lab save's "research": {"levels": {project: 0..5}, "active", ...} is read as that stat's nodes 1..k (and a
# running project as finished, free: it was paid for). The old entry is left in the save one version (and in the
# .bak), then goes (section 7 of the plan).

const RESEARCH_FROM := 16   # (was 12; the first-hour ladder 2026-12-07, Unlocks "research")
const MAX_LEVEL := 5
# THE WAITS, per level, in seconds (Rudy 2026-12-04; starting values, tuned in the big balance pass). They replace
# the per-tier waits (OLD_TIME_S) for the tree. A node with fewer levels than its row (X1, X2) takes the row's first.
const WAIT_S := {
	"root":  [60],                        # the Lab Bench: 1 min
	"t1":    [60, 180, 300],              # tier 1: 1, 3, 5 min
	"t2":    [600, 900, 1800],            # tier 2: 10, 15, 30 min
	"t3":    [2700, 5400, 10800],         # tier 3: 45 min, 1 h 30, 3 h
	"t4":    [21600, 36000],              # tier 4 steps: 6 h, 10 h
	"key":   [57600],                     # branch keystones (the A, B, C pairs): 16 h
	"t5":    [86400, 129600],             # tier 5 steps (the tops of the branches): 24 h, 36 h
	"cross": [172800],                    # cross keystones K1-K3 (the strongest): 48 h
}
# the whole-node waits by tier before the levels (10 min, 2 h, 8 h, 16 h, 24 h): only a node that was running when
# the levels landed reads them (its time left is never more than this)
const OLD_TIME_S := [600, 7200, 28800, 57600, 86400]
const SPLIT_3 := [0.2, 0.3, 0.5]          # a 3-level node's gain and price, level by level
const SPLIT_3_SMALL := [0.25, 0.35, 0.4]  # ... a small node's (Luna: level 1 must read as a real number)
const SPLIT_2 := [0.4, 0.6]
const GAIN_STEP := 0.005                  # a level gives a multiple of +0.5%, never less
const COST := [500, 1500, 4000, 9000, 20000]             # a whole node's coins for tier 1..5 (split over its levels)
# THE LAB IS BUILT FROM ALLOY AND CELLS (2026-12-02, REVIEW-materials.md): tiers 2..5 also take Alloy Scrap and
# Plasma Cells, on top of the coins. The 40 old nodes take 38,800 Alloy and 5,200 Cells, exactly the old Lab.
const PARTS := [{}, {"alloy": 150, "cell": 15}, {"alloy": 500, "cell": 60}, {"alloy": 1400, "cell": 175}, {"alloy": 2800, "cell": 400}]
const RUSH_MIN := 1.5                                    # minutes one crystal buys (24 h = 960 crystals, 10 min = 7), per level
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
	return Unlocks.open(save, "research")

# ------------------------------------------------------------------------------------------------ the save
static func read(save: Dictionary) -> Dictionary:
	var out := {"done": [], "lv": {}, "active": "", "done_at": 0, "run_s": 0, "last": "", "hw": 0, "levels": {}, "whole": false,
		"dev": {}, "dev_run": false, "dev_back": []}
	var t = save.get("research_tree", null)
	if typeof(t) == TYPE_DICTIONARY:
		var dn = t.get("done", [])
		if typeof(dn) == TYPE_ARRAY:
			for id in dn:
				if ResearchTree.NODES.has(String(id)) and not (out.done as Array).has(String(id)):
					out.done.append(String(id))
		var lvs = t.get("lv", {})   # the nodes part-way (levels done); a save from before the levels has none
		if typeof(lvs) == TYPE_DICTIONARY:
			for id in lvs:
				var sid := String(id)
				if not ResearchTree.NODES.has(sid) or (out.done as Array).has(sid):
					continue
				var k := int(lvs[id])
				if k >= node_levels(sid):   # (all its levels: it is done)
					out.done.append(sid)
				elif k > 0:
					out.lv[sid] = k
		out.hw = maxi(int(t.get("hw", 0)), 0)   # the lab's high-water clock (night round 4, _now_for)
		if ResearchTree.NODES.has(String(t.get("last", ""))):
			out.last = String(t.last)
		var act := String(t.get("active", ""))
		if ResearchTree.NODES.has(act) and not (out.done as Array).has(act):
			out.active = act
			out.done_at = int(t.get("done_at", 0))
			out.run_s = int(t.get("run_s", 0))
			out.whole = bool(t.get("whole", false))
			if out.run_s <= 0:   # started before the levels: it keeps its end time (its old tier wait bounds it)
				out.run_s = int(OLD_TIME_S[clampi(tier(act) - 1, 0, OLD_TIME_S.size() - 1)])
				out.whole = true   # ...and that start paid the WHOLE node: collect finishes all its levels
				# (it was: level 1 only, so levels 2 and 3 were paid a second time)
			out.dev_run = bool(t.get("dev_run", false))
		var dv = t.get("dev", {})
		if typeof(dv) == TYPE_DICTIONARY:
			for id in dv:
				if ResearchTree.NODES.has(String(id)) and int(dv[id]) > 0:
					out.dev[String(id)] = int(dv[id])
		var db = t.get("dev_back", [])
		if typeof(db) == TYPE_ARRAY:
			for id in db:
				if ResearchTree.NODES.has(String(id)):
					out.dev_back.append(String(id))
		if not DevTools.on:
			_drop_dev(out)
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
	save["research_tree"] = {"done": (r.done as Array).duplicate(), "lv": (r.get("lv", {}) as Dictionary).duplicate(), "active": String(r.active),
		"done_at": int(r.done_at), "run_s": int(r.get("run_s", 0)) if String(r.active) != "" else 0, "hw": int(r.get("hw", 0)), "last": String(r.get("last", ""))}
	if String(r.active) != "" and bool(r.get("whole", false)):
		save.research_tree["whole"] = true   # (a node started before the levels, still running: see read)
	if not (r.get("dev", {}) as Dictionary).is_empty():
		save.research_tree["dev"] = (r.dev as Dictionary).duplicate()
	if String(r.active) != "" and bool(r.get("dev_run", false)):
		save.research_tree["dev_run"] = true
	if not (r.get("dev_back", []) as Array).is_empty():
		save.research_tree["dev_back"] = (r.dev_back as Array).duplicate()

# DEV MODE KEEPS NOTHING (Settings: "Your real progress stays as it is"): a level started in dev mode is free, so it
# is noted ("dev": {node: levels}, "dev_run": the running one) and read without dev mode those levels are not there
# and a free run still going is called off. The next write without dev mode keeps only the real levels.
static func _drop_dev(r: Dictionary) -> void:
	var dv: Dictionary = r.dev
	for id in dv:
		var sid := String(id)
		var k := levels_done(r, sid) - int(dv[id])
		(r.done as Array).erase(sid)
		(r.lv as Dictionary).erase(sid)
		if k >= node_levels(sid):
			r.done.append(sid)
		elif k > 0:
			r.lv[sid] = k
	for id in r.dev_back:   # a real keystone swapped out for free
		if not (r.done as Array).has(String(id)):
			r.done.append(String(id))
	r.dev = {}
	r.dev_back = []
	if bool(r.dev_run) and String(r.active) != "":
		r.active = ""
		r.done_at = 0
		r.run_s = 0
		r.whole = false
	r.dev_run = false

# ------------------------------------------------------------------------------------------------ nodes
static func node(id: String) -> Dictionary:
	return ResearchTree.NODES.get(id, {})

static func tier(id: String) -> int:
	return int(node(id).get("tier", 1))

static func node_name(id: String) -> String:
	return String(node(id).get("name", id))

# FULLY done (all its levels)
static func is_done(r: Dictionary, id: String) -> bool:
	return (r.done as Array).has(id)

# ------------------------------------------------------------------------------------------------ levels
# the node's row in WAIT_S
static func wait_row(id: String) -> String:
	if id == "R":
		return "root"
	if ResearchTree.NODES.has(id) and ResearchTree.is_key(id):
		return "key" if String(node(id).get("pick", "")) != "" else "cross"
	return "t%d" % clampi(tier(id), 1, 5)

# how many levels the node has: its row's (3 for tier 1-3 steps, 2 for tier 4-5, 1 for the root and keystones),
# fewer only when the node's whole gain cannot give each level at least GAIN_STEP (X1, X2: +1 crit = 2 levels)
static func node_levels(id: String) -> int:
	var n := (WAIT_S.get(wait_row(id), [0]) as Array).size()
	var g := node_gain(id)
	if g.has("amt"):
		n = clampi(int(floor(float(g.amt) / GAIN_STEP + 0.001)), 1, n)
	return n

# the levels of a node done: all of them when it is done, else the ones done part-way
static func levels_done(r: Dictionary, id: String) -> int:
	if is_done(r, id):
		return node_levels(id)
	return int((r.get("lv", {}) as Dictionary).get(id, 0))

# the level a start (or the running one) is on, 1..node_levels
static func next_level(r: Dictionary, id: String) -> int:
	return mini(levels_done(r, id) + 1, node_levels(id))

# some levels done, not all (the map's "in progress")
static func part_way(r: Dictionary, id: String) -> bool:
	return not is_done(r, id) and levels_done(r, id) > 0

# how the node's gain and price are shared over its levels
static func split(id: String) -> Array:
	var n := node_levels(id)
	if n == 3:
		var g := node_gain(id)
		return SPLIT_3_SMALL if float(g.get("amt", 1.0)) * float(SPLIT_3[0]) < GAIN_STEP - 0.000001 else SPLIT_3
	if n == 2:
		return SPLIT_2
	return [1.0]

# each level's own gain (shares, as the fight reads them): rounded to GAIN_STEP and never under it, the last takes
# the rest, so they add up to the node's whole gain. [] for a keystone.
static func level_gains(id: String) -> Array:
	var g := node_gain(id)
	if not g.has("amt"):
		return []
	var tot := float(g.amt)
	var sp := split(id)
	var out: Array = []
	var sum := 0.0
	for i in sp.size() - 1:
		var x := maxf(GAIN_STEP, roundf(tot * float(sp[i]) / GAIN_STEP) * GAIN_STEP)
		out.append(x)
		sum += x
	out.append(tot - sum)
	return out

static func level_gain(id: String, k: int) -> float:
	var gs := level_gains(id)
	return float(gs[k - 1]) if k >= 1 and k <= gs.size() else 0.0

# a whole amount shared by the split, rounded so the levels add up to it exactly
static func _share(total: int, sp: Array, k: int) -> int:
	var c0 := 0.0
	for i in k - 1:
		c0 += float(sp[i])
	if k >= sp.size():
		return total - roundi(float(total) * c0)
	return roundi(float(total) * (c0 + float(sp[k - 1]))) - roundi(float(total) * c0)

# level k's coins, parts (Alloy, Cells; a keystone's Void Core) and wait
static func level_cost(id: String, k: int) -> int:
	return _share(node_cost(id), split(id), clampi(k, 1, node_levels(id)))

static func level_parts(id: String, k: int) -> Dictionary:
	var whole := node_parts(id)
	var sp := split(id)
	var kk := clampi(k, 1, node_levels(id))
	var out := {}
	for p in whole:
		var v := _share(int(whole[p]), sp, kk)
		if v > 0:
			out[p] = v
	return out

static func level_time(id: String, k: int) -> int:
	var row: Array = WAIT_S.get(wait_row(id), [60])
	return int(row[clampi(k, 1, node_levels(id)) - 1])

# "+0.5%" / "+4%"
static func gain_pct(x: float) -> String:
	return "+" + _num_pct(x)

static func _num_pct(x: float) -> String:
	var p := x * 100.0
	return ("%d%%" % roundi(p)) if absf(p - roundf(p)) < 0.05 else ("%.1f%%" % p)

# what level k gives, in words ("Hero damage +0.5%", "Pierce chance +1%"); a keystone: its text
static func level_text(id: String, k: int) -> String:
	var n := node(id)
	match String(n.get("kind", "")):
		"old":
			return "%s %s" % [String(LABEL[String(n.proj)]), gain_pct(level_gain(id, k))]
		"new":
			return String(ResearchTree.NEW_TEXT[String(n.stat)]) % _num_pct(level_gain(id, k))
	return String(n.get("text", ""))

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

# what a whole node gives, in words ("Hero damage +4%", "5% of shots pass through one bug" ...)
static func node_text(id: String) -> String:
	var n := node(id)
	match String(n.get("kind", "")):
		"old":
			var pid := String(n.proj)
			var g := node_gain(id)
			return "%s %s" % [String(LABEL[pid]), gain_pct(float(g.amt))]
		"new":
			return String(ResearchTree.NEW_TEXT[String(n.stat)]) % _num_pct(float(n.amt))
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

# the WHOLE node's coins (all its levels; level_cost is one level's share)
static func node_cost(id: String) -> int:
	return cost(tier(id) - 1)

# the Alloy, Cells (and a keystone's Void Core) the WHOLE node takes (level_parts: one level's share)
static func node_parts(id: String) -> Dictionary:
	var p := parts(tier(id) - 1)
	if ResearchTree.is_key(id):
		p["core"] = ResearchTree.KEY_CORES
	return p

# the WHOLE node's wait (all its levels one after another)
static func node_time(id: String) -> int:
	var s := 0
	for k in range(1, node_levels(id) + 1):
		s += level_time(id, k)
	return s

# the coins of the node's next level (what START takes now)
static func next_cost(r: Dictionary, id: String) -> int:
	return level_cost(id, next_level(r, id))

# what of the next level's parts this save lacks, {} when it has all of it
static func node_short(save: Dictionary, r: Dictionary, id: String) -> Dictionary:
	var have := Parts.read(save)
	var need := level_parts(id, next_level(r, id))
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
# THE ONE GOLD BUTTON: of the nodes that can start now, the next level of the node you ran last (levels inside
# nodes, 2026-12-04), else the next on the path you were on (a node that needs the one you ran last; the cheapest
# next level of those, then the map's order), else the cheapest one. "" = none startable, or a tie on price off the
# path. A fresh tree has only the root open, so it suggests the root. Prices are the next level's.
static func suggested(save: Dictionary, r: Dictionary) -> String:
	var can: Array = []
	for id in ResearchTree.ORDER:
		if why_not_start(save, r, String(id)) == "":
			can.append(String(id))
	if can.is_empty():
		return ""
	var last := String(r.get("last", ""))
	if last != "":
		if can.has(last):   # part-way: carry on with it
			return last
		var best := ""
		for id in can:
			if (node(String(id)).needs as Array).has(last) and (best == "" or next_cost(r, String(id)) < next_cost(r, best)):
				best = String(id)
		if best != "":
			return best
	return _cheapest(r, can)

static func _cheapest(r: Dictionary, ids: Array) -> String:
	var best := ""
	var low := -1
	var tie := false
	for id in ids:
		var c := next_cost(r, String(id))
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
	var c := _cheapest(r, open_ids)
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

# the running level's whole wait (what it was started with; a node started before the levels: its old tier wait)
static func run_s(r: Dictionary) -> int:
	var s := int(r.get("run_s", 0))
	if s <= 0 and String(r.active) != "":
		s = level_time(String(r.active), next_level(r, String(r.active)))
	return s

# seconds left on the running level (0 = ready to collect, -1 = nothing running)
static func left_s(r: Dictionary) -> int:
	if String(r.active) == "":
		return -1
	# never more than one whole level (night round 4: a phone clock set back after the start)
	return clampi(int(r.done_at) - now(), 0, run_s(r))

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
	var c := next_cost(r, id)   # (its next level's price)
	if not DevTools.on and int(save.get("coins", 0)) < c:
		return "%s coins needed" % UIKit.num(c)
	if not DevTools.on:
		var short := node_short(save, r, id)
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
	# ONE LEVEL, started by hand and paid now (its share of the node's coins + Alloy + Cells (+ a Core); dev mode: free)
	var k := next_level(r, id)
	why = Parts.pay(save, level_cost(id, k), level_parts(id, k), false)
	if why != "":
		return why
	r.active = id
	r.last = id
	r.hw = _now_for(r)
	r.run_s = level_time(id, k)
	r.done_at = int(r.hw) + int(r.run_s)
	r.whole = false
	r.dev_run = DevTools.on   # (paid nothing: see _drop_dev)
	_write(save, r)
	return ""

# take a finished level: the node's next level is done (its last: the node is done), the lab is free again.
# Returns the node id ("" = not ready)
static func collect(save: Dictionary) -> String:
	var r := read(save)
	if left_s(r) != 0:
		return ""
	var id := String(r.active)
	var k := next_level(r, id)
	if k >= node_levels(id) or bool(r.get("whole", false)):   # (whole: started before the levels, paid in full)
		if not (r.done as Array).has(id):
			r.done.append(id)
		(r.lv as Dictionary).erase(id)
	else:
		r.lv[id] = k
	if bool(r.dev_run):   # a level started free in dev mode: noted, so it is gone once dev mode is off (_drop_dev)
		r.dev[id] = int((r.dev as Dictionary).get(id, 0)) + 1
	r.active = ""
	r.done_at = 0
	r.run_s = 0
	r.whole = false
	r.dev_run = false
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
	if DevTools.on:   # a free swap: the new keystone is dev mode's, the real one comes back without it (_drop_dev)
		if (r.dev as Dictionary).has(had):
			(r.dev as Dictionary).erase(had)
		elif not (r.dev_back as Array).has(had):
			r.dev_back.append(had)
		r.dev[id] = node_levels(id)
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
	var lv: Dictionary = r.lv   # nodes part-way: the levels done so far
	for id in lv:
		var g := node_gain(String(id))
		if g.has("stat"):
			for k in range(1, int(lv[id]) + 1):
				out[String(g.stat)] = float(out[String(g.stat)]) + level_gain(String(id), k)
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
	return clampf(1.0 - float(left) / maxf(float(run_s(r)), 1.0), 0.0, 1.0)

# the running node's name with its level when it has more than one ("Hot Rounds Lv.2"; the Home / Base tile)
static func run_name(r: Dictionary) -> String:
	var id := String(r.active)
	if id == "":
		return ""
	return node_name(id) + (" Lv.%d" % next_level(r, id) if node_levels(id) > 1 and not bool(r.get("whole", false)) else "")

# COUNTS (levels inside nodes): the levels done across the whole tree and how many there are (a keystone pair counts
# once: one of each pick can be held). "N of M levels"; done_nodes counts FULLY done nodes of the 59.
static func levels_all() -> int:
	var t := 0
	var picks := {}
	for id in ResearchTree.ORDER:
		var p := String(node(String(id)).get("pick", ""))
		if p != "":
			if picks.has(p):
				continue
			picks[p] = true
		t += node_levels(String(id))
	return t

static func levels_done_all(r: Dictionary) -> int:
	var t := 0
	for id in ResearchTree.ORDER:
		t += levels_done(r, String(id))
	return t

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
