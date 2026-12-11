class_name ResearchTree
extends RefCounted
# THE RESEARCH TREE (RESEARCH-TREE-PLAN.md section 3; Rudy approved all eight picks on 4 Dec 2026). The data only:
# every node, what it needs, its tier (its price, Research.COST / PARTS, and its row of waits, Research.WAIT_S; its
# levels: Research.node_levels, plan section 13), what it gives, and where it
# sits on the map. The rules (start, collect, rush, the pick, the swap, old saves) are in research.gd.
#
# Kinds of node:
#   "old"  one of today's 40 Lab levels: "proj" (a Research.PROJECTS id) and "k" (its level, 1..5). It gives exactly
#          Research.amount(proj, k) - amount(proj, k - 1), so a stat's nodes add up to today's Lv.5 (smoke checks it).
#   "new"  a step of a new kind: "stat" (pierce / bld / pulse / drone_rate / patrol) and "amt".
#   "key"  a keystone: tier 4 + one Void Core. "pick" = the branch top it belongs to (one of two may be researched;
#          swapping later costs SWAP_COINS); a cross keystone has no "pick".
# "at" = the place on the map in grid units: x across (0 = the left of the Weapons branch), y up (0 = the root).
# BALANCE IS NOT MEASURED YET (the plan's section 8): the new kinds and keystones use the plan's numbers as written.

const SWAP_COINS := 20000
const KEY_TIER := 4
const KEY_CORES := 1

# the three branches: name on the jump chip, colour (gold-orange, cyan, green), the column the map glides to
const BRANCHES := {
	"A": {"name": "Weapons", "long": "Weapons & Hero", "col": Color(1.0, 0.66, 0.28), "x": 2.0},
	"B": {"name": "Base", "long": "Base & Defence", "col": Color(0.31, 0.88, 1.0), "x": 6.0},
	"C": {"name": "Support", "long": "Support & Economy", "col": Color(0.45, 0.95, 0.55), "x": 10.0},
}
const BRANCH_ORDER := ["A", "B", "C"]

# new kinds: the words on the node ("%s" = the percent, "5%" or "0.5%": a level shows its own)
const NEW_TEXT := {
	"pierce": "%s of shots pass through one bug",
	"bld": "Every building's effect +%s",
	"pulse": "The Core Pulse charges %s faster",
	"drone_rate": "The drone fires %s faster",
	"patrol": "Patrol loot +%s",
}
# ONE SHORT WORD for what a step node's "+3%" is of, drawn under the node on the map ("Hull +3%"; w1_prep, audit finding
# 13). Keyed by an old project's id or a new stat's (the long names are Research.LABEL and NEW_LABEL below).
const SHORT_WORD := {"shield_cells": "Shield", "hull_alloy": "Hull", "ammunition": "Damage", "field_medic": "Health", "optics": "Crit",
	"drone_ai": "Drone", "power_grid": "Ability", "salvage": "Coins",
	"pierce": "Pierce", "bld": "Buildings", "pulse": "Pulse", "drone_rate": "Drone rate", "patrol": "Patrol"}
static func stat_word(id: String) -> String:
	if not NODES.has(id):
		return ""
	var n: Dictionary = NODES[id]
	match String(n.get("kind", "")):
		"old":
			return String(SHORT_WORD.get(String(n.proj), ""))
		"new":
			return String(SHORT_WORD.get(String(n.stat), ""))
	return ""
const NEW_LABEL := {"pierce": "Pierce chance", "bld": "Building effect", "pulse": "Core Pulse charge", "drone_rate": "Drone fire rate", "patrol": "Patrol loot"}
# pictures until Luna paints tree/step_<kind>.png (only pictures the game already has)
const NEW_PIC := {"pierce": "lab_ammunition", "bld": "ic_base", "pulse": "ic_energy", "drone_rate": "tab_drone", "patrol": "patrol"}

const NODES := {
	# ---- the root
	"R":  {"name": "Lab Bench", "b": "R", "tier": 1, "needs": [], "kind": "old", "proj": "salvage", "k": 1, "at": Vector2(6.0, 0.0)},
	# ---- A: Weapons & Hero (a braid)
	"D1": {"name": "Hot Rounds", "b": "A", "tier": 1, "needs": ["R"], "kind": "old", "proj": "ammunition", "k": 1, "at": Vector2(1.0, 1.0)},
	"X1": {"name": "Sharp Sights", "b": "A", "tier": 1, "needs": ["R"], "kind": "old", "proj": "optics", "k": 1, "at": Vector2(3.0, 1.0)},
	"D2": {"name": "Steady Grip", "b": "A", "tier": 2, "needs": ["D1"], "kind": "old", "proj": "ammunition", "k": 2, "at": Vector2(0.4, 2.0)},
	"X2": {"name": "Laser Sights", "b": "A", "tier": 2, "needs": ["X1"], "kind": "old", "proj": "optics", "k": 2, "at": Vector2(3.6, 2.0)},
	"W1": {"name": "Rifled Barrel", "b": "A", "tier": 2, "needs": ["D1", "X1"], "kind": "new", "stat": "pierce", "amt": 0.05, "at": Vector2(2.0, 2.3)},
	"D3": {"name": "Hollow Points", "b": "A", "tier": 3, "needs": ["D2", "W1"], "kind": "old", "proj": "ammunition", "k": 3, "at": Vector2(1.0, 3.2)},
	"X3": {"name": "Spotter Scope", "b": "A", "tier": 3, "needs": ["X2", "W1"], "kind": "old", "proj": "optics", "k": 3, "at": Vector2(3.0, 3.2)},
	"D4": {"name": "Tungsten Core", "b": "A", "tier": 4, "needs": ["D3", "X3"], "kind": "old", "proj": "ammunition", "k": 4, "at": Vector2(0.6, 4.3)},
	"X4": {"name": "Weak-Spot Scanner", "b": "A", "tier": 4, "needs": ["X3", "D3"], "kind": "old", "proj": "optics", "k": 4, "at": Vector2(3.4, 4.3)},
	"W2": {"name": "Rail Barrel", "b": "A", "tier": 4, "needs": ["W1", "D4"], "kind": "new", "stat": "pierce", "amt": 0.10, "at": Vector2(2.0, 4.9)},
	"D5": {"name": "Plasma Rounds", "b": "A", "tier": 5, "needs": ["D4", "X4"], "kind": "old", "proj": "ammunition", "k": 5, "at": Vector2(1.0, 5.8)},
	"X5": {"name": "Hunter's Eye", "b": "A", "tier": 5, "needs": ["X4", "D4"], "kind": "old", "proj": "optics", "k": 5, "at": Vector2(3.0, 5.8)},
	# ---- B: Base & Defence (a fan)
	"H1": {"name": "Field Armour", "b": "B", "tier": 1, "needs": ["R"], "kind": "old", "proj": "field_medic", "k": 1, "at": Vector2(4.9, 1.0)},
	"S1": {"name": "Denser Cells", "b": "B", "tier": 1, "needs": ["R"], "kind": "old", "proj": "shield_cells", "k": 1, "at": Vector2(6.0, 1.15)},
	"U1": {"name": "Hull Plates", "b": "B", "tier": 1, "needs": ["R"], "kind": "old", "proj": "hull_alloy", "k": 1, "at": Vector2(7.1, 1.0)},
	"H2": {"name": "Padded Suit", "b": "B", "tier": 2, "needs": ["H1", "S1"], "kind": "old", "proj": "field_medic", "k": 2, "at": Vector2(4.9, 2.1)},
	"S2": {"name": "Shield Capacitors", "b": "B", "tier": 2, "needs": ["S1", "U1"], "kind": "old", "proj": "shield_cells", "k": 2, "at": Vector2(6.0, 2.1)},
	"U2": {"name": "Layered Hull", "b": "B", "tier": 2, "needs": ["U1", "H1"], "kind": "old", "proj": "hull_alloy", "k": 2, "at": Vector2(7.1, 2.1)},
	"G1": {"name": "Tuned Workshops", "b": "B", "tier": 2, "needs": ["S1", "U1"], "kind": "new", "stat": "bld", "amt": 0.05, "at": Vector2(6.55, 2.75)},
	"H3": {"name": "Ceramic Plates", "b": "B", "tier": 3, "needs": ["H2"], "kind": "old", "proj": "field_medic", "k": 3, "at": Vector2(4.9, 3.4)},
	"S3": {"name": "Dome Emitters", "b": "B", "tier": 3, "needs": ["S2", "G1"], "kind": "old", "proj": "shield_cells", "k": 3, "at": Vector2(6.0, 3.4)},
	"U3": {"name": "Reinforced Frame", "b": "B", "tier": 3, "needs": ["U2", "G1"], "kind": "old", "proj": "hull_alloy", "k": 3, "at": Vector2(7.1, 3.4)},
	"H4": {"name": "Hardened Suit", "b": "B", "tier": 4, "needs": ["H3", "S3"], "kind": "old", "proj": "field_medic", "k": 4, "at": Vector2(4.9, 4.4)},
	"S4": {"name": "Dome Lattice", "b": "B", "tier": 4, "needs": ["S3", "U3"], "kind": "old", "proj": "shield_cells", "k": 4, "at": Vector2(6.0, 4.4)},
	"U4": {"name": "Bulkheads", "b": "B", "tier": 4, "needs": ["U3", "H3"], "kind": "old", "proj": "hull_alloy", "k": 4, "at": Vector2(7.1, 4.4)},
	"G2": {"name": "Master Workshops", "b": "B", "tier": 4, "needs": ["G1", "U4"], "kind": "new", "stat": "bld", "amt": 0.05, "at": Vector2(6.55, 5.05)},
	"H5": {"name": "Bulkhead Suit", "b": "B", "tier": 5, "needs": ["H4", "S4"], "kind": "old", "proj": "field_medic", "k": 5, "at": Vector2(4.9, 5.8)},
	"S5": {"name": "Twin Shell", "b": "B", "tier": 5, "needs": ["S4", "U4"], "kind": "old", "proj": "shield_cells", "k": 5, "at": Vector2(6.0, 5.8)},
	"U5": {"name": "Armoured Core", "b": "B", "tier": 5, "needs": ["U4", "H4"], "kind": "old", "proj": "hull_alloy", "k": 5, "at": Vector2(7.1, 5.8)},
	# ---- C: Support & Economy (a chain)
	"N1": {"name": "Drone Brains", "b": "C", "tier": 1, "needs": ["R"], "kind": "old", "proj": "drone_ai", "k": 1, "at": Vector2(9.0, 1.0)},
	"P1": {"name": "Power Grid", "b": "C", "tier": 1, "needs": ["R"], "kind": "old", "proj": "power_grid", "k": 1, "at": Vector2(11.0, 1.0)},
	"N2": {"name": "Target Chips", "b": "C", "tier": 2, "needs": ["N1"], "kind": "old", "proj": "drone_ai", "k": 2, "at": Vector2(9.0, 2.1)},
	"C2": {"name": "Scrap Sorters", "b": "C", "tier": 2, "needs": ["N1", "P1"], "kind": "old", "proj": "salvage", "k": 2, "at": Vector2(10.0, 1.9)},
	"P2": {"name": "Suit Batteries", "b": "C", "tier": 2, "needs": ["P1"], "kind": "old", "proj": "power_grid", "k": 2, "at": Vector2(11.0, 2.1)},
	"L1": {"name": "Patrol Maps", "b": "C", "tier": 2, "needs": ["P2", "C2"], "kind": "new", "stat": "patrol", "amt": 0.10, "at": Vector2(11.9, 2.8)},
	"N3": {"name": "Drone Optics", "b": "C", "tier": 3, "needs": ["N2"], "kind": "old", "proj": "drone_ai", "k": 3, "at": Vector2(9.0, 3.3)},
	"C3": {"name": "Wreck Hunters", "b": "C", "tier": 3, "needs": ["C2"], "kind": "old", "proj": "salvage", "k": 3, "at": Vector2(10.0, 3.1)},
	"P3": {"name": "Grid Relays", "b": "C", "tier": 3, "needs": ["P2"], "kind": "old", "proj": "power_grid", "k": 3, "at": Vector2(11.0, 3.4)},
	"N4": {"name": "Hunter Drones", "b": "C", "tier": 4, "needs": ["N3", "P3"], "kind": "old", "proj": "drone_ai", "k": 4, "at": Vector2(9.0, 4.5)},
	"C4": {"name": "Salvage Fleet", "b": "C", "tier": 4, "needs": ["C3", "N3"], "kind": "old", "proj": "salvage", "k": 4, "at": Vector2(10.0, 4.3)},
	"P4": {"name": "Grid Overdrive", "b": "C", "tier": 4, "needs": ["P3", "C3"], "kind": "old", "proj": "power_grid", "k": 4, "at": Vector2(11.0, 4.5)},
	"L2": {"name": "Deep Patrols", "b": "C", "tier": 4, "needs": ["L1", "C4"], "kind": "new", "stat": "patrol", "amt": 0.10, "at": Vector2(11.9, 5.1)},
	"N5": {"name": "Drone Uplink", "b": "C", "tier": 5, "needs": ["N4", "C4"], "kind": "old", "proj": "drone_ai", "k": 5, "at": Vector2(9.0, 5.8)},
	"C5": {"name": "Golden Salvage", "b": "C", "tier": 5, "needs": ["C4", "P4"], "kind": "old", "proj": "salvage", "k": 5, "at": Vector2(10.0, 5.6)},
	"P5": {"name": "Grid Core", "b": "C", "tier": 5, "needs": ["P4", "N4"], "kind": "old", "proj": "power_grid", "k": 5, "at": Vector2(11.0, 5.8)},
	# ---- step nodes between two branches
	"Q1": {"name": "Pulse Capacitor", "b": "AB", "tier": 2, "needs": ["D2", "H2"], "kind": "new", "stat": "pulse", "amt": 0.10, "at": Vector2(4.0, 2.75)},
	"Q2": {"name": "Pulse Coils", "b": "AB", "tier": 4, "needs": ["Q1", "P4"], "kind": "new", "stat": "pulse", "amt": 0.10, "at": Vector2(8.0, 5.05)},
	"F1": {"name": "Drone Feed", "b": "CA", "tier": 2, "needs": ["X2", "N2"], "kind": "new", "stat": "drone_rate", "amt": 0.10, "at": Vector2(8.0, 2.75)},
	"F2": {"name": "Drone Autoloader", "b": "CA", "tier": 4, "needs": ["F1", "D4"], "kind": "new", "stat": "drone_rate", "amt": 0.10, "at": Vector2(4.0, 5.05)},
	# ---- keystones: a pick of one of two at each branch top
	"A-a": {"name": "Crit Arc", "b": "A", "tier": KEY_TIER, "needs": ["D5", "X5"], "kind": "key", "pick": "A", "pic": "lab_optics", "at": Vector2(0.9, 7.1),
		"text": "A crit also hits the nearest other bug for 25% of the hit"},
	"A-b": {"name": "Hot Barrel", "b": "A", "tier": KEY_TIER, "needs": ["D5", "X5"], "kind": "key", "pick": "A", "pic": "lab_ammunition", "at": Vector2(2.8, 7.1),
		"text": "After 3 s of firing without a break, hero damage +8%"},
	"B-a": {"name": "Spiked Dome", "b": "B", "tier": KEY_TIER, "needs": ["H5", "S5", "U5"], "kind": "key", "pick": "B", "pic": "lab_shield_cells", "at": Vector2(5.2, 7.1),
		"text": "A bug that hits the shield takes a jolt (30% of a hero shot), at most 4 a second"},
	"B-b": {"name": "Last Stand", "b": "B", "tier": KEY_TIER, "needs": ["H5", "S5", "U5"], "kind": "key", "pick": "B", "pic": "lab_hull_alloy", "at": Vector2(6.8, 7.1),
		"text": "Once a fight, when the hull drops under 25%, the shield refills by 20%"},
	"C-a": {"name": "Overclock", "b": "C", "tier": KEY_TIER, "needs": ["N5", "P5"], "kind": "key", "pick": "C", "pic": "lab_power_grid", "at": Vector2(9.2, 7.1),
		"text": "When your ability fires, the drone shoots twice as fast for 4 s"},
	"C-b": {"name": "Spotter Drone", "b": "C", "tier": KEY_TIER, "needs": ["N5", "P5"], "kind": "key", "pick": "C", "pic": "lab_drone_ai", "at": Vector2(11.1, 7.1),
		"text": "The drone marks the biggest bug on screen: the hero's hits on it +10%"},
	# ---- keystones between two branches (a top node in both)
	"K1": {"name": "Overwatch", "b": "AB", "tier": KEY_TIER, "needs": ["X5", "H5"], "kind": "key", "pic": "lab_optics", "at": Vector2(4.0, 6.45),
		"text": "Bugs close to the shield take +10% damage from the hero"},
	"K2": {"name": "Stasis Pulse", "b": "BC", "tier": KEY_TIER, "needs": ["S5", "P5"], "kind": "key", "pic": "ic_energy", "at": Vector2(8.0, 6.45),
		"text": "The Core Pulse slows the bugs it hits by 20% for 2 s"},
	"K3": {"name": "Wingman Link", "b": "CA", "tier": KEY_TIER, "needs": ["N5", "D5"], "kind": "key", "pic": "lab_drone_ai", "at": Vector2(6.0, 8.3),
		"text": "The drone shoots what the hero last hit and can crit (with the Lab's crit rate)"},
}

# the order the page and the tools walk (bottom to top, branch by branch)
const ORDER := ["R", "D1", "X1", "H1", "S1", "U1", "N1", "P1", "D2", "X2", "W1", "H2", "S2", "U2", "G1", "N2", "C2", "P2", "Q1", "F1", "L1",
	"D3", "X3", "H3", "S3", "U3", "N3", "C3", "P3", "D4", "X4", "W2", "H4", "S4", "U4", "G2", "N4", "C4", "P4", "L2", "Q2", "F2",
	"D5", "X5", "H5", "S5", "U5", "N5", "C5", "P5", "A-a", "A-b", "B-a", "B-b", "C-a", "C-b", "K1", "K2", "K3"]

# the colour of a node's branch (a cross node: its first branch; the root: the lab's cyan)
static func col(id: String) -> Color:
	var b := String(NODES[id].b)
	if b == "R":
		return Color(0.31, 0.88, 1.0)
	return BRANCHES[b.substr(0, 1)].col

# the second colour of a cross node (its other branch), else its own colour
static func col2(id: String) -> Color:
	var b := String(NODES[id].b)
	if b.length() == 2:
		return BRANCHES[b.substr(1, 1)].col
	return col(id)

static func is_key(id: String) -> bool:
	return String(NODES[id].kind) == "key"

# the nodes of one old project, in level order (Ammunition = D1..D5; Salvage = R, C2..C5)
static func nodes_of(proj: String) -> Array:
	var out: Array = []
	for k in range(1, 6):
		for id in ORDER:
			var n: Dictionary = NODES[id]
			if String(n.kind) == "old" and String(n.proj) == proj and int(n.k) == k:
				out.append(String(id))
	return out

# the nodes that need `id`
static func children(id: String) -> Array:
	var out: Array = []
	for nid in ORDER:
		if (NODES[nid].needs as Array).has(id):
			out.append(String(nid))
	return out
