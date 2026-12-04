class_name ExpLand
extends RefCounted
# "YOU LAND ON THE PLANET" (Rudy 2026-12-04): an Expedition whose board is Luna's painted SURFACE of the
# planet (a storybook landscape, bright) with LANDMARKS on its clearings in place of the floating platforms.
# The rules of the run do not change (runs.gd): this is where its stops are drawn and what they look like.
# A PROTOTYPE FOR EXPEDITION 1 (Quiet Threshold) ONLY; the others keep the floating board until their art
# exists. run_map.gd draws it (the _ld_* functions); tools/cut_exp1.gd cuts her pictures into route/exp1/.
#
# Her map: 1024 x 1536, one winding path from the bottom to a glowing gate at the top, eleven round
# CLEARINGS along it. The board's rows stand on the pad and the four clearings nearest the middle of the page
# (ROW_CLEAR: the rest sit near its edges, too tight for a row of choices), the boss at the gate; the clearings
# between (GAP_CLEAR) are where the path runs between two rows (the board's stepping
# stones are not drawn: the rover travels the path).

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
const ROW_CLEAR := [0, 3, 5, 7, 9]
const GAP_CLEAR := [[1, 2], [4], [6], [8], [10]]   # the path between row r and row r + 1 crosses these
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
	if r >= Runs.STEPS:
		return GATE
	return CLEARINGS[ROW_CLEAR[clampi(r, 0, ROW_CLEAR.size() - 1)]]

static func gap_spots(r: int) -> Array:
	var out: Array = []
	for c in GAP_CLEAR[clampi(r, 0, GAP_CLEAR.size() - 1)]:
		out.append(CLEARINGS[int(c)])
	return out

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
