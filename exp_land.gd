class_name ExpLand
extends RefCounted
# "YOU LAND ON THE PLANET" (Rudy 2026-12-04): an Expedition whose board is Luna's painted SURFACE of the
# planet (a storybook landscape, bright) with LANDMARKS on its clearings in place of the floating platforms.
# The rules of the run do not change (runs.gd): this is where its stops are drawn and what they look like.
# A PROTOTYPE FOR EXPEDITION 1 (Quiet Threshold) ONLY; the others keep the floating board until their art
# exists. run_map.gd draws it (the _ld_* functions); tools/cut_exp1.gd cuts her pictures into route/exp1/.
#
# Her map: 1024 x 1536, one winding path from the bottom to a glowing gate at the top, eleven round
# CLEARINGS along it. The board's rows stand on the pad, on two clearings each and the grass beside them
# (ROW_SPOTS), the boss at the gate; the rover travels the path through the clearings between (the board's
# stepping stones are not drawn).

# the clearings, MEASURED BY EYE on her picture (a 50 px grid laid over it, 2026-12-04): x, y of the middle, width
const CLEARINGS := [
	Vector3(505, 1422, 300),   # 0  the bottom one: the landing pad
	Vector3(765, 1185, 250),
	Vector3(288, 1097, 255),   # 2
	Vector3(627, 940, 225),
	Vector3(372, 850, 205),    # 4
	Vector3(555, 738, 200),
	Vector3(410, 628, 180),    # 6
	Vector3(640, 552, 172),
	Vector3(410, 472, 158),    # 8
	Vector3(578, 410, 138),
	Vector3(515, 350, 150),    # 10 the last before the gate
]
const GATE := Vector3(510, 268, 170)   # the boss waits on the stone floor in front of the gate
# WHERE A ROW'S STOPS STAND (review fix, 2026-12-04: a row of 3 or 4 round one clearing overlapped and sat in
# the stream). Each board row owns two clearings of the path and two grass spots beside them, measured on her
# picture with a 50 px grid laid over it (clear of the water), left to right. Each spot: [x, y, width;
# the last path clearing he passes ARRIVING; the first he passes LEAVING], so the rover always drives her
# painted path, which zigzags through the clearings in order (a clearing c itself: c - 1, c + 1).
const PATH_SPOT := Vector3(470, 975, 225)   # the one grass spot right on the path (between clearings 2 and 3)
const ROW_SPOTS := [
	[[Vector3(505, 1422, 300), -1, 1]],   # 0: the landing pad
	[[Vector3(288, 1097, 255), 1, 3], [PATH_SPOT, 2, 3], [Vector3(627, 940, 225), 2, 4], [Vector3(768, 1065, 225), 1, 3]],
	[[Vector3(268, 735, 205), 4, 6], [Vector3(372, 850, 205), 3, 5], [Vector3(555, 738, 200), 4, 6], [Vector3(740, 770, 200), 3, 7]],
	[[Vector3(270, 555, 180), 6, 8], [Vector3(410, 628, 180), 5, 7], [Vector3(640, 552, 172), 6, 8], [Vector3(742, 642, 172), 5, 7]],
	[[Vector3(265, 420, 158), 8, 10], [Vector3(410, 472, 158), 7, 9], [Vector3(578, 410, 138), 8, 10], [Vector3(700, 365, 138), 9, 10]],
]
const GATE_SPOT := [GATE, 10, 99]
# which of a row's four spots its n stops take (n = 1: the clearing nearest the middle)
const PICKS := [
	{1: [0], 2: [0], 3: [0], 4: [0]},
	{1: [2], 2: [0, 2], 3: [0, 2, 3], 4: [0, 1, 2, 3]},
	{1: [2], 2: [1, 2], 3: [1, 2, 3], 4: [0, 1, 2, 3]},
	{1: [2], 2: [1, 2], 3: [0, 1, 2], 4: [0, 1, 2, 3]},
	{1: [2], 2: [1, 2], 3: [0, 1, 2], 4: [0, 1, 2, 3]},
]
const PIC := Vector2(1024, 1536)
const DIR := "res://route/exp1/"

# a stop's kind -> her landmark, in order of choice (the first painted one is drawn; none = a stand-in)
const LM_OF := {
	"start": ["drop"],
	"fight": ["nest"],
	"rage": ["elite"],
	"elite": ["elite"],
	"champ": ["elite"],
	"boss": ["boss", "nest"],
	"supply": ["salvage"],
	"rest": ["camp"],
	"works": ["trader"],
	"card": ["mystery"],
}

var tex := {}            # landmark name -> Texture2D (only the painted ones)
var map: Texture2D
var mist: Texture2D      # a drifting mist layer, when she has painted it
var rover: Texture2D     # the hero's rover, when she has painted it

# the landed map of this run, or null (another expedition, a run from before the board, or no picture)
static func for_run(run: Dictionary) -> ExpLand:
	if run.is_empty() or int(run.get("exp", 0)) != 1 or not Runs.has_board(run):
		return null
	if not ResourceLoader.exists(DIR + "map.png"):
		return null
	var l := ExpLand.new()
	l.map = load(DIR + "map.png")
	for n in ["drop", "nest", "elite", "salvage", "trader", "camp", "mystery", "boss"]:
		var p := DIR + "lm_%s.png" % n
		if ResourceLoader.exists(p):
			l.tex[n] = load(p)
	if ResourceLoader.exists(DIR + "lm_rover.png"):
		l.rover = load(DIR + "lm_rover.png")
	if ResourceLoader.exists(DIR + "mist.png"):
		l.mist = load(DIR + "mist.png")
	return l

# her landmark for a stop (null = not painted yet: the page draws a stand-in)
func landmark(kind: String) -> Texture2D:
	for n in LM_OF.get(kind, []):
		if tex.has(n):
			return tex[n]
	return null

# true when the boss stands in for a missing boss landmark (her bug nest, bigger and lit red)
func boss_stand_in() -> bool:
	return not tex.has("boss")

# the middle of a row's clearing and how near it is (1 = the bottom, smaller further up), in picture pixels
static func row_spot(r: int) -> Vector3:
	return spot(r, 0, 1)[0]

# stop i of a row of n: [x, y, width (picture pixels), clearing passed arriving, clearing passed leaving]
static func spot(r: int, i: int, n: int) -> Array:
	if r >= Runs.STEPS:
		return GATE_SPOT
	var rr := clampi(r, 0, ROW_SPOTS.size() - 1)
	var pick: Array = PICKS[rr].get(clampi(n, 1, 4), [0])
	return ROW_SPOTS[rr][int(pick[clampi(i, 0, pick.size() - 1)])]

# the path clearings the rover passes between two spots (in order, up the path). To or from a grass spot off the
# path, a clearing he would turn back from is left out: he steps off the path where it is nearest.
static func between(a: Array, b: Array) -> Array:
	var out: Array = []
	for k in range(maxi(int(a[2]), 0), mini(int(b[1]), CLEARINGS.size() - 1) + 1):
		out.append(CLEARINGS[k])
	var pa: Vector3 = a[0]
	var pb: Vector3 = b[0]
	if _off(pb):
		while not out.is_empty() and _back(pa if out.size() == 1 else Vector3(out[-2]), Vector3(out[-1]), pb):
			out.pop_back()
	if _off(pa):
		while not out.is_empty() and _back(pa, Vector3(out[0]), pb if out.size() == 1 else Vector3(out[1])):
			out.pop_front()
	return out

static func _off(p: Vector3) -> bool:
	return not CLEARINGS.has(p) and p != GATE and p != PATH_SPOT

static func _back(p: Vector3, c: Vector3, n: Vector3) -> bool:   # a turn back at c on the way p -> c -> n
	return Vector2(c.x - p.x, c.y - p.y).dot(Vector2(n.x - c.x, n.y - c.y)) < 0.0

# Catmull-Rom through the points (it passes through every one): the path the rover drives
static func spline(pts: PackedVector2Array, per: int = 12) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	if n < 2:
		return pts
	for s in n - 1:
		var p0: Vector2 = pts[maxi(s - 1, 0)]
		var p1: Vector2 = pts[s]
		var p2: Vector2 = pts[s + 1]
		var p3: Vector2 = pts[mini(s + 2, n - 1)]
		for q in per:
			var t := float(q) / float(per)
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t3))
	out.append(pts[n - 1])
	return out

# the point at share u (0..1) of a polyline's length
static func along(line: PackedVector2Array, u: float) -> Vector2:
	if line.size() < 2:
		return line[0] if line.size() == 1 else Vector2.ZERO
	var total := 0.0
	for k in line.size() - 1:
		total += line[k].distance_to(line[k + 1])
	var want := clampf(u, 0.0, 1.0) * total
	for k in line.size() - 1:
		var seg := line[k].distance_to(line[k + 1])
		if want <= seg or k == line.size() - 2:
			return line[k].lerp(line[k + 1], clampf(want / maxf(seg, 0.001), 0.0, 1.0))
		want -= seg
	return line[line.size() - 1]
