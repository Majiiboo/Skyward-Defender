class_name ExpLand
extends RefCounted
# "YOU LAND ON THE PLANET" (Rudy 2026-12-04): an Expedition whose board is Luna's painted SURFACE of the
# planet (a storybook landscape, bright) with LANDMARKS in place of the floating platforms. The rules of the run
# do not change (runs.gd): this is where its stops stand and what they look like. run_map.gd draws it (the _ld_*
# functions). AN EXPEDITION LANDS WHEN ITS KIT EXISTS (KITS below + route/exp<n>/); the others keep the floating board.
#
# TRAILS THAT FOLLOW THE REAL WAYS (2026-12-05, IDEAS-EXPEDITION-BEACON.md 1, SETTLED-2026-12-05.md 5). Rudy: the
# first landed map "plays like a straight line": every run was squeezed onto ONE path painted into the picture.
# Now her ground has no path in it (route/exp<n>/ground.png, tools/cut_exp_kit.gd). Each run:
#   - the stops stand in rows across the ground (row 0 the landing at the bottom, the boss at the gate at the top),
#     a little out of line by the run's seed, kept off her water, lava and ruins (the kit's keep_out);
#   - every LINK of the run's map gets its own gently curved trail from stop to stop (way(); run_map lays her
#     trail strip along it and tints it by the stop it leads INTO: gold = a calm fight, green = a station,
#     dark = elite / champion / enraged / the boss, with the kit's own ELITE ACCENT at its edges);
#   - her filler pieces (trees, bushes, rocks, ruins; spires, vents ...) are scattered after the trails are known:
#     some line each trail like a hedge, the rest stand in the open, never on a trail or a stop (filler).
# Everything comes from the run's seed: the same run looks the same every time it opens.
#
# ANY EXPEDITION (2026-12-05, REVIEW-landed-any-expedition.md; SETTLED-2026-12-05.md "Expedition looks per planet"):
# the code is shared, the scenery never is. A KIT is one expedition's pictures in route/exp<n>/ (ground.png,
# trail.png, fill_*.png, stop_*.png, optional mist.png and lm_pod.png; the pod falls back to Expedition 1's) plus
# its entry in KITS: where nothing may stand on THAT ground painting, its elite accent, its filler table, dials.
# Anything an entry leaves out takes KIT_BASE (Expedition 1's meadow values). To switch an expedition on: cut its
# kit (tools/cut_exp_kit.gd EXP=<n>) and add its entry here (the steps: REVIEW-landed-any-expedition.md).

const PIC := Vector2(1024, 1536)   # her ground painting, in pixels: everything here is in these (a kit: "pic")
const DIR := "res://route/exp1/"   # Expedition 1's kit (the others: route/exp<n>/)
const BAND := Vector2(192.0, 832.0)   # the part of her picture the page shows across (LAND_ZOOM 1.6: 640 of 1024)
const STOP_BAND := Vector2(268.0, 756.0)   # where a stop's middle may stand across
const ROW_Y0 := 1392.0             # row 0: the landing, at the bottom
const GATE := Vector2(512, 318)    # the boss: on the stone floor in front of her gate
const ROW_JIT := Vector2(22.0, 24.0)   # how far out of line a stop may stand (x, y)
const STOP_GAP := 150.0            # stops of one row at least this far apart
const STOP_CLEAR := 96.0           # filler keeps this far from a stop's middle
const HEDGE_CLEAR := 74.0          # ... a hedge piece beside a trail this far
const TRAIL_HALF := 26.0           # half a trail's width (with its grass fringe)
const WAY_CLEAR := 70.0            # a trail keeps this far from the middle of every stop it does not join
# Expedition 1: where nothing stands: her streams, ponds, waterfalls, ruins and big rocks (x, y, half width, half
# height), measured on her picture with a 50 px grid laid over it (2026-12-05)
const KEEP_OUT := [
	Vector4(215, 922, 110, 46), Vector4(70, 940, 80, 50), Vector4(165, 780, 42, 62),
	Vector4(680, 832, 92, 46), Vector4(885, 880, 135, 78),
	Vector4(232, 1440, 145, 62), Vector4(795, 1440, 125, 42), Vector4(945, 1352, 92, 70),
	Vector4(150, 592, 140, 110), Vector4(300, 522, 112, 46), Vector4(852, 684, 150, 84),
	Vector4(212, 370, 72, 26), Vector4(812, 430, 82, 26), Vector4(885, 512, 62, 26),
	Vector4(512, 150, 330, 150), Vector4(330, 300, 70, 40), Vector4(694, 300, 70, 40),
]
# Expedition 1: her filler pieces: name -> [width on the picture, where it goes: "h" lines a trail, "o" stands in the open]
const FILL := {
	"tree_big": [138.0, "oo"], "tree_small": [100.0, "oo"],
	"bush_big": [84.0, "ho"], "bush_small": [60.0, "hho"],
	"rock_big": [88.0, "o"], "rock_small": [50.0, "ho"],
	"ruin_arch": [124.0, "o"], "ruin_a": [84.0, "o"], "ruin_b": [84.0, "o"],
	"flowers_a": [54.0, "hh"], "flowers_b": [56.0, "h"],
	"pillar_a": [52.0, "h"], "pillar_b": [58.0, "o"],
}   # (a letter twice: chosen twice as often)
const FILL_MAX := 44          # pieces a map at most (phone: plain sprites)
const HEDGE_MAX := 26         # ... of them lining the trails
const HEDGE_STEP := 50.0      # a hedge piece may stand every this far along a trail
const HEDGE_P := 0.9          # ... with this chance
# a kit without its own filler table: every fill_*.png of its folder, each drawn about this area on the picture
# (sqrt: about 84 x 84, an Expedition 1 bush), standing in the open and lining trails alike, until its entry lists them
const FILL_AUTO_AREA := 7000.0

# a stop's kind -> her landmark, in order of choice (the first painted one is drawn; none = a stand-in).
# HER STOP SET first (2026-12-05, art_src/exp<n>_kit/exp<n>_stops.png -> route/exp<n>/stop_<name>.png, tools/cut_exp_kit.gd):
# one piece a kind, read by SHAPE first, glyph second, colour third. An ENRAGED PACK is a fight, so it keeps the
# fight's mound (its shape says "bug nest") with its red glow and dark trail; the violet spire stays the elite's own.
# (the old lm_* landmarks are Expedition 1's only: another kit without a stop piece draws the stand-in)
const LM_OF := {
	"start": ["drop"],
	"fight": ["stop_fight", "nest"],
	"rage": ["stop_fight", "elite"],
	"elite": ["stop_elite", "elite"],
	"champ": ["stop_champ", "elite"],
	"boss": ["stop_gate", "boss", "nest"],
	"supply": ["stop_cache", "salvage"],
	"rest": ["stop_heal", "camp"],
	"works": ["stop_works", "trader"],
	"card": ["stop_signal", "mystery"],
}
const STOPS := ["fight", "elite", "champ", "cache", "heal", "works", "signal", "gate"]
# her stop pieces are of every shape (a low mound, a tall spire, a thin pylon): each is drawn so its box holds about
# the area of an old landmark (LM_ASPECT high for its width), times its own dial below (a kit: "stop_k")
const LM_ASPECT := 0.82
const STOP_K := {"stop_signal": 0.78, "stop_elite": 1.06, "stop_champ": 1.12, "stop_gate": 1.1}
# the ELITE ACCENT: a dark trail's tint and the light along its edges. The language is shared (gold calm, green
# supply, dark elite: run_map.gd WAY_TINT / WAY_EDGE); only the dark trail's accent is the kit's own
const DARK_TINT := Color(0.5, 0.41, 0.4)          # Expedition 1: dark ...
const DARK_EDGE := Color(0.86, 0.12, 0.06, 0.6)   # ... with red edges
const CLEARING := Color(0.99, 0.95, 0.8)          # the soft clearing under every stop (her sunlit meadow)
# THE GATE'S LIGHT: the halo the boss stop burns with from below (danger, read from far) and its own colour (its open
# glow, a stand-in's disc). Expedition 1: the shared warm red; a kit may light its gate its own way (Expedition 3)
const BOSS_GLOW := Color(1.0, 0.25, 0.2)
const BOSS_COL := Color(1.0, 0.4, 0.45)           # (= Runs.KINDS["boss"].col)

# THE KITS: one entry an expedition that lands. Keys (each optional: KIT_BASE fills the rest):
#   keep_out   Array of Vector4(x, y, half width, half height) on her ground: where no stop or piece stands
#   fill       {name: [width on the picture, "h"/"o" letters]} for its fill_<name>.png ({} = every piece found, FILL_AUTO_AREA)
#   fill_max / hedge_max   filler pieces a map / of them lining trails
#   stop_k     {stop_<name>: size dial}
#   dark / dark_edge       the elite accent (a dark trail's tint / its edge light)
#   clearing   the soft light under every stop
#   boss_glow / boss_col   the gate's light: its halo from below (alpha = its strength, 1 = the old red's) / its own colour
#   pic / band / stop_band / row_y0 / gate   the ground's geometry, when her painting differs from Expedition 1's
#   dir        its folder (default route/exp<n>/)
const KIT_BASE := {
	"pic": PIC, "band": BAND, "stop_band": STOP_BAND, "row_y0": ROW_Y0, "gate": GATE,
	"keep_out": [], "fill": {}, "fill_max": FILL_MAX, "hedge_max": HEDGE_MAX, "stop_k": STOP_K,
	"dark": DARK_TINT, "dark_edge": DARK_EDGE, "clearing": CLEARING, "boss_glow": BOSS_GLOW, "boss_col": BOSS_COL,
}
const KITS := {
	1: {   # "Quiet Threshold": the meadow, streams and ruins, the stone gate (art_src/exp1_kit)
		"keep_out": KEEP_OUT, "fill": FILL,
	},
	2: {   # "Ember Crossing": dark basalt, two lava rivers up the sides joining under the obsidian gate (art_src/exp2_kit,
		# cut 2026-12-05; REVIEW-landed-any-expedition.md "Expedition 2 switched on")
		"keep_out": [   # measured on route/exp2/ground.png with a 50 px grid (tools/dev/keep_out_sheet.gd)
			Vector4(512, 165, 530, 150),   # the wall across the top, her obsidian gate and its broken ember ring
			Vector4(512, 330, 80, 45), Vector4(385, 340, 120, 45), Vector4(640, 340, 120, 45),   # the lava's junction under the gate, its two arms
			# the left river, top to bottom
			Vector4(200, 410, 110, 50), Vector4(105, 530, 70, 95), Vector4(135, 625, 45, 40), Vector4(150, 715, 80, 95),
			Vector4(180, 880, 75, 85), Vector4(140, 960, 50, 40), Vector4(100, 1060, 85, 110), Vector4(115, 1235, 90, 85),
			Vector4(195, 1385, 95, 85), Vector4(245, 1505, 90, 60),
			# the right river, top to bottom
			Vector4(825, 410, 110, 50), Vector4(945, 540, 75, 100), Vector4(980, 630, 40, 40), Vector4(975, 720, 65, 100),
			Vector4(955, 900, 70, 95), Vector4(975, 1080, 65, 100), Vector4(955, 1265, 75, 95), Vector4(915, 1440, 80, 110),
			Vector4(870, 850, 45, 55),     # bright cracks on the right bank
			# (review 2026-12-05: lava the zones above missed, found by sampling her orange on route/exp2/ground.png:
			# the left river's bend under its top arm, where spires and vents stood on her lava in 13 of 200 runs; its
			# right bank at y 790; the two arms' lower edges beside the gate)
			Vector4(180, 466, 52, 30), Vector4(208, 792, 36, 30),
			Vector4(312, 388, 66, 22), Vector4(690, 380, 56, 20), Vector4(800, 352, 24, 14),
		],
		"gate": Vector2(512, 400),   # the boss on the basalt just below the lava's junction (her gate's floor is the lava)
		"stop_k": {"stop_signal": 0.95, "stop_elite": 1.06, "stop_champ": 1.12, "stop_gate": 1.1},   # her pylon is thin: drawn a little bigger than the meadow's
		"fill": {   # her ember pieces: name -> [width on the picture, "h" lines a trail / "o" stands in the open]
			"spire_a": [92.0, "oo"], "spire_b": [86.0, "o"],
			"vent_a": [76.0, "o"], "vent_b": [70.0, "o"],   # (open ground only: beside a trail a lit vent read as a little fight mound)
			"rock_a": [80.0, "ho"], "rock_b": [76.0, "o"],
			"fern_a": [50.0, "hh"], "fern_b": [46.0, "h"],
			"shard_a": [52.0, "h"], "shard_b": [48.0, "ho"],
		},
		"dark": Color(0.34, 0.29, 0.28), "dark_edge": Color(1.0, 0.45, 0.08, 0.72),   # dark ash, ember-orange seams
		"clearing": Color(0.56, 0.53, 0.5),   # a soft ashy patch under each stop (the meadow's cream, and a paler ash, read as fog on her basalt)
	},
	3: {   # "Hollow Meridian": a violet crater at dusk, its stone rim all round with the glowing meridian seam just inside
		# it, her gate in the rim at the top, ash dunes and small crystals at the sides (art_src/exp3_kit, cut
		# 2026-12-05; REVIEW-landed-any-expedition.md "Expedition 3 switched on")
		"keep_out": [   # measured on route/exp3/ground.png (tools/dev/keep_out_sheet.gd) and on her seam's violet itself
			Vector4(512, 70, 540, 120),    # the rim's stone across the top and her gate in it
			# the seam's arc down the left, from the gate (each zone reaches about 40 px inside the seam)
			Vector4(318, 190, 60, 36), Vector4(268, 226, 50, 36), Vector4(226, 260, 46, 36), Vector4(190, 296, 46, 36),
			Vector4(160, 330, 42, 36), Vector4(134, 362, 42, 36), Vector4(114, 400, 42, 38), Vector4(92, 445, 42, 38),
			Vector4(74, 495, 42, 42), Vector4(54, 545, 42, 42),
			# ... and down the right
			Vector4(700, 190, 60, 36), Vector4(756, 226, 50, 36), Vector4(800, 260, 46, 36), Vector4(838, 296, 46, 36),
			Vector4(868, 330, 42, 36), Vector4(894, 362, 42, 36), Vector4(914, 400, 42, 38), Vector4(936, 445, 42, 38),
			Vector4(956, 495, 42, 42), Vector4(974, 545, 42, 42),
			# the rim and the seam straight down both edges, and the bottom corners
			Vector4(20, 1000, 80, 480), Vector4(1004, 1000, 80, 480), Vector4(60, 1480, 64, 90), Vector4(966, 1480, 64, 90),
			# her small crystals and rocks on the floor at the sides
			Vector4(110, 622, 80, 40), Vector4(100, 845, 88, 48), Vector4(196, 682, 42, 26),
			Vector4(170, 592, 22, 18), Vector4(890, 970, 22, 18), Vector4(150, 1150, 22, 18), Vector4(150, 1250, 22, 18),   # (chips of her crystal the zones missed, found by sampling her violet: x 130-894; a boulder stood on one in 1 of 60 runs)
			Vector4(945, 760, 42, 26), Vector4(945, 855, 62, 32), Vector4(905, 1012, 78, 36), Vector4(893, 1135, 38, 28),
			Vector4(876, 1244, 22, 16), Vector4(870, 1380, 22, 16),
			Vector4(145, 995, 46, 24),   # (review: her pebble pile on the left with violet chips, x 100-185 y 975-1015; moonstones and a tree stood on it in 5 of 400 runs)
		],
		"fill": {   # her dusk pieces: name -> [width on the picture, "h" lines a trail / "o" stands in the open]
			"tree_a": [104.0, "oo"], "tree_b": [92.0, "o"],   # (tall: open ground only, as Expedition 2's spires)
			"dune": [112.0, "o"], "slabs": [104.0, "o"], "hand": [118.0, "o"],
			"boulders": [92.0, "ho"], "moon_a": [74.0, "o"], "moon_b": [56.0, "o"], "moon_c": [58.0, "o"],   # (her white moonstones are the brightest pieces: open ground only, lining a trail they read as little stops)
			"crystal": [62.0, "h"], "shards": [92.0, "hh"],   # (her shard scatter is flat: it lines a trail like gravel)
		},
		"dark": Color(0.26, 0.24, 0.34),   # a dusk-dark band, darker than her floor ...
		"dark_edge": Color(0.8, 0.8, 1.0, 0.95),   # ... with violet-white seams: brighter and colder than her violet rim seam
		"clearing": Color(0.58, 0.56, 0.66),   # a soft pale-ash patch under each stop
		# her gate burns COLD: violet-white, lit like her meridian seam (Luna's dev479 review: the warm red halo was the
		# only warm thing on a cold world). Champions and enraged packs keep the shared red: that is the danger language
		"boss_glow": Color(0.82, 0.78, 1.0, 0.6), "boss_col": Color(0.82, 0.78, 1.0),
	},
}
static var test_kits := {}   # (checks only: extra kits by expedition number, as if they were in KITS)

# the kind of way a trail is, by the stop it leads into: the same language on every planet
static func way_kind(kind: String, rage: bool) -> String:
	if kind == "elite" or kind == "champ" or kind == "boss" or (kind == "fight" and rage):
		return "dark"
	if kind == "fight" or kind == "start":
		return "gold"
	return "green"

# an expedition's kit: its entry over KIT_BASE ({} = it has none)
static func kit(n: int) -> Dictionary:
	var e: Dictionary = test_kits.get(n, KITS.get(n, {}))
	if e.is_empty():
		return {}
	var k := KIT_BASE.duplicate()
	k.merge(e, true)
	if not k.has("dir"):
		k["dir"] = "res://route/exp%d/" % n
	return k

# true when expedition n lands: its entry is in KITS and its ground and trail are cut
static func has_kit(n: int) -> bool:
	var k := kit(n)
	return not k.is_empty() and ResourceLoader.exists(String(k.dir) + "ground.png") and ResourceLoader.exists(String(k.dir) + "trail.png")

var exp_n := 0           # which expedition's kit
var dir := DIR           # ... its folder
var pic := PIC           # her ground's size; the rest of its geometry and table below (kit())
var band := BAND
var stop_band := STOP_BAND
var row_y0 := ROW_Y0
var gate := GATE
var keep_out: Array = KEEP_OUT
var fill: Dictionary = FILL
var fill_max := FILL_MAX
var hedge_max := HEDGE_MAX
var stop_k: Dictionary = STOP_K
var dark_tint := DARK_TINT
var dark_edge := DARK_EDGE
var clearing := CLEARING
var boss_glow := BOSS_GLOW
var boss_col := BOSS_COL
var tex := {}            # landmark name -> Texture2D (only the painted ones)
var ground: Texture2D
var trail: Texture2D     # her trail strip (neutral and light: the page tints it)
var fills := {}          # filler name -> Texture2D
var mist: Texture2D      # a drifting mist layer, when she has painted it
var rover: Texture2D     # what he travels in: her landing pod when painted, else her rover
var key := ""            # the layout below is of this map and seed
var sd := -1             # ... of this seed
var pos: Array = []      # pos[r][i]: where stop i of row r stands (picture pixels)
var ways := {}           # "r:i:j" -> the trail from stop i of row r to stop j of row r + 1 (picture pixels)
var filler: Array = []   # [name, foot (picture pixels), width, flipped], the far ones first

# the landed map of this run, or null (an expedition without its kit, a run from before the board, or no picture)
static func for_run(run: Dictionary) -> ExpLand:
	if run.is_empty() or not Runs.has_board(run):
		return null
	var n := int(run.get("exp", 0))
	if not has_kit(n):
		return null
	var l := ExpLand.new()
	l.use_kit(n)
	l.lay_out(Runs.rows(run), int(run.get("seed", 1)))
	return l

# her pictures and the kit's table
func use_kit(n: int) -> void:
	var k := kit(n)
	exp_n = n
	dir = String(k.dir)
	pic = k.pic
	band = k.band
	stop_band = k.stop_band
	row_y0 = float(k.row_y0)
	gate = k.gate
	keep_out = k.keep_out
	fill_max = int(k.fill_max)
	hedge_max = int(k.hedge_max)
	stop_k = k.stop_k
	dark_tint = k.dark
	dark_edge = k.dark_edge
	clearing = k.clearing
	boss_glow = k.boss_glow
	boss_col = k.boss_col
	ground = load(dir + "ground.png")
	trail = load(dir + "trail.png")
	for nm in ["drop", "nest", "elite", "salvage", "trader", "camp", "mystery", "boss"]:
		var p := dir + "lm_%s.png" % nm
		if ResourceLoader.exists(p):
			tex[nm] = load(p)
	for nm in STOPS:
		var p := dir + "stop_%s.png" % nm
		if ResourceLoader.exists(p):
			tex["stop_" + nm] = load(p)
	fill = k.fill
	if fill.is_empty():   # (no filler table yet: every piece cut into its folder, about one size, anywhere)
		fill = {}
		var names: Array = []
		for f in ResourceLoader.list_directory(dir):
			if String(f).begins_with("fill_") and String(f).ends_with(".png"):
				names.append(String(f).trim_prefix("fill_").trim_suffix(".png"))
		names.sort()
		for nm in names:
			var t: Texture2D = load(dir + "fill_%s.png" % nm)
			fill[nm] = [sqrt(FILL_AUTO_AREA * float(t.get_width()) / float(t.get_height())), "ho"]
	for nm in fill:
		var p := dir + "fill_%s.png" % nm
		if ResourceLoader.exists(p):
			fills[nm] = load(p)
	for p: String in [dir + "lm_pod.png", dir + "lm_rover.png", DIR + "lm_pod.png"]:   # her landing pod replaces the rover once painted (shared: Expedition 1's)
		if ResourceLoader.exists(p):
			rover = load(p)
			break
	if ResourceLoader.exists(dir + "mist.png"):
		mist = load(dir + "mist.png")


# her landmark for a stop (null = not painted yet: the page draws a stand-in)
func landmark(kind: String) -> Texture2D:
	for n in LM_OF.get(kind, []):
		if tex.has(n):
			return tex[n]
	return null

# how wide a stop's landmark is drawn, as a share of the stop's width (run_map _ld_lw): 1 for her old landmarks
# (all about as high as LM_ASPECT); a piece of her stop set by its shape, so a tall one is narrower
func landmark_k(kind: String) -> float:
	for n in LM_OF.get(kind, []):
		if tex.has(n):
			var t: Texture2D = tex[n]
			if not String(n).begins_with("stop_"):
				return 1.0
			return sqrt(LM_ASPECT * float(t.get_width()) / float(t.get_height())) * float(stop_k.get(n, 1.0))
	return 1.0

# true when the boss stands in for a missing boss landmark (her bug nest, bigger and lit red)
func boss_stand_in() -> bool:
	return not tex.has("boss") and not tex.has("stop_gate")

func stop(r: int, i: int) -> Vector2:
	if pos.is_empty():
		return gate
	var row: Array = pos[clampi(r, 0, pos.size() - 1)]
	return row[clampi(i, 0, row.size() - 1)] if not row.is_empty() else gate

func way(r: int, i: int, j: int) -> PackedVector2Array:
	return ways.get("%d:%d:%d" % [r, i, j], PackedVector2Array())

# ------------------------------------------------------------------ THE LAYOUT OF ONE RUN
static func layout_key(m: Array, sd: int) -> String:
	var s := str(sd)
	for row in m:
		s += "|%d" % row.size()
		for p in row:
			s += "," + str(p.get("to", []))
	return s

func lay_out(m: Array, run_seed: int) -> void:
	key = layout_key(m, run_seed)
	sd = run_seed
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 9173 + 41
	_place_stops(m, rng)
	ways.clear()
	for r in m.size() - 1:
		for i in m[r].size():
			for j in m[r][i].get("to", []):
				var a: Vector2 = pos[r][i]
				var b: Vector2 = pos[r + 1][int(j)]
				ways["%d:%d:%d" % [r, i, int(j)]] = _clear_way(a, b, rng.randf_range(-1.0, 1.0))
	_scatter(rng)

# (review 2026-12-05) a trail must not run under ANOTHER stop's landmark: it would read as leading there (seed 75:
# the way from the left stop of row 3 to the middle of row 4 brushed the left stop of row 4). The seed's bend is
# tried first, then the other side and straighter ones; the first that clears every other stop is taken, else the
# one that clears them most.
func _clear_way(a: Vector2, b: Vector2, bend: float) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_d := -1.0
	for c in [bend, -bend, 0.0, bend * 0.4, -bend * 0.4, signf(bend + 0.001), -signf(bend + 0.001)]:
		var line := curve(a, b, float(c))
		var d := 1e9
		for row in pos:
			for p in row:
				var sp: Vector2 = p
				if sp.distance_to(a) > 1.0 and sp.distance_to(b) > 1.0:
					d = minf(d, _dist(line, sp))
		if d >= WAY_CLEAR:
			return line
		if d > best_d:
			best_d = d
			best = line
	return best

# THE STOPS: in rows across the meadow, from the landing at the bottom to the boss at the gate
func _place_stops(m: Array, rng: RandomNumberGenerator) -> void:
	pos.clear()
	var last := maxi(m.size() - 1, 1)
	for r in m.size():
		var n: int = maxi(m[r].size(), 1)
		var row: Array = []
		var y0 := lerpf(row_y0, gate.y, float(r) / float(last))
		for i in n:
			if r == 0 or r == last:
				row.append(Vector2(pic.x * 0.5, row_y0) if r == 0 else gate)
				continue
			var p := Vector2(lerpf(band.x, band.y, Runs.stop_x(n, i)), y0)
			if n > 1:
				p += Vector2(rng.randf_range(-ROW_JIT.x, ROW_JIT.x), rng.randf_range(-ROW_JIT.y, ROW_JIT.y))
			else:
				p += Vector2(rng.randf_range(-60.0, 60.0), rng.randf_range(-ROW_JIT.y, ROW_JIT.y))
			p.x = clampf(p.x, stop_band.x, stop_band.y)
			row.append(_off_water(p, 60.0, y0))
		for k in range(1, row.size()):   # stops of a row stay apart (left to right)
			if row[k].x - row[k - 1].x < STOP_GAP:
				row[k] = Vector2(row[k - 1].x + STOP_GAP, row[k].y)
		var over: float = row[-1].x - stop_band.y
		if over > 0.0 and row.size() > 1:   # (pushed off the right: the row slides back left)
			for k in row.size():
				row[k] = Vector2(maxf(row[k].x - over, stop_band.x), row[k].y)
		pos.append(row)

# a stop is kept off her water and ruins: nudged out (mostly up or down, within its row)
func _off_water(p: Vector2, rad: float, y0: float) -> Vector2:
	var q := p
	for _it in 40:
		var moved := false
		for ko in keep_out:
			var k: Vector4 = ko
			var e := Vector2((q.x - k.x) / (k.z + rad), (q.y - k.y) / (k.w + rad * 0.6))
			if e.length() >= 1.0:
				continue
			var dir := Vector2(e.x * 0.5, e.y).normalized() if e.length() > 0.01 else Vector2(0, 1)
			q += dir * 8.0
			q.x = clampf(q.x, stop_band.x, stop_band.y)
			q.y = clampf(q.y, y0 - 70.0, y0 + 70.0)
			moved = true
		if not moved:
			break
	if not _free(q, rad, 0.6):   # (still in the water: try straight to the middle of the meadow)
		q.x = lerpf(q.x, pic.x * 0.5, 0.5)
	return q

func _in_keep(p: Vector2, rad: float, ky: float) -> bool:
	for ko in keep_out:
		var k: Vector4 = ko
		if Vector2((p.x - k.x) / (k.z + rad), (p.y - k.y) / (k.w + rad * ky)).length() < 1.0:
			return true
	return false

func _free(p: Vector2, rad: float, ky: float) -> bool:
	return not _in_keep(p, rad, ky)

# a gentle curve from a to b: it leaves a going up and arrives at b from below, bent a little to one side
static func curve(a: Vector2, b: Vector2, bend: float, per: int = 26) -> PackedVector2Array:
	var dy := absf(b.y - a.y)
	var side := Vector2(bend * dy * 0.3, 0.0)
	var c1 := a + Vector2(0, -dy * 0.5) + side
	var c2 := b + Vector2(0, dy * 0.5) + side
	var out := PackedVector2Array()
	for q in per + 1:
		var t := float(q) / float(per)
		var u := 1.0 - t
		out.append(u * u * u * a + 3.0 * u * u * t * c1 + 3.0 * u * t * t * c2 + t * t * t * b)
	return out

# THE FILLER: hedges along the trails first, then the open ground; never on a trail, a stop, or her water
func _scatter(rng: RandomNumberGenerator) -> void:
	filler.clear()
	var hedge: Array = []
	var open: Array = []
	for n in fill:
		for _c in String(fill[n][1]).count("h"):
			hedge.append(n)
		for _c in String(fill[n][1]).count("o"):
			open.append(n)
	var wkeys := ways.keys()
	wkeys.sort()
	for k in range(wkeys.size() - 1, 0, -1):   # (in the seed's order, so a full hedge count is not all at the bottom)
		var o := rng.randi() % (k + 1)
		var tmp: String = wkeys[k]
		wkeys[k] = wkeys[o]
		wkeys[o] = tmp
	for wk in wkeys:   # hedges: a piece now and then beside each trail, either side
		var line: PackedVector2Array = ways[wk]
		var total := _len(line)
		var s := 40.0
		while s < total - 40.0 and filler.size() < hedge_max:
			if rng.randf() < HEDGE_P:
				var nm: String = hedge[rng.randi() % hedge.size()]
				var w := _fw(nm, 0.0)
				var at := along(line, s / total)
				var ahead := along(line, minf((s + 6.0) / total, 1.0))
				var nrm := (ahead - at).orthogonal().normalized()
				if rng.randf() < 0.5:
					nrm = -nrm
				var put := false
				for side in [1.0, -1.0]:   # (no room on one side: the other)
					var foot: Vector2 = at + nrm * side * (TRAIL_HALF + 6.0 + w * 0.36) + Vector2(0, w * 0.16)
					if not put:
						put = _try_put(nm, foot, rng, 0.8, true)
			s += HEDGE_STEP * rng.randf_range(0.8, 1.25)
	var tries := 0
	while filler.size() < fill_max and tries < 500:   # the open ground: bigger pieces between the ways
		tries += 1
		var nm: String = open[rng.randi() % open.size()]
		var foot := Vector2(rng.randf_range(band.x - 30.0, band.y + 30.0), rng.randf_range(gate.y + 70.0, pic.y - 20.0))
		_try_put(nm, foot, rng, 1.0, false)
	filler.sort_custom(func(a: Array, b: Array) -> bool: return Vector2(a[1]).y < Vector2(b[1]).y)

# a piece's width where it stands: smaller further up (her perspective)
func depth(y: float) -> float:
	return lerpf(0.74, 1.04, clampf((y - gate.y) / (row_y0 - gate.y), 0.0, 1.0))

func _fw(nm: String, y: float) -> float:
	return float(fill[nm][0]) * (depth(y) if y > 0.0 else 1.0)

func _try_put(nm: String, foot: Vector2, rng: RandomNumberGenerator, room: float, hedge: bool) -> bool:
	if not fills.has(nm) and not fills.is_empty():
		return false
	var w := _fw(nm, foot.y)
	var t: Texture2D = fills.get(nm)
	var h := w * (float(t.get_height()) / float(t.get_width()) if t != null else 1.0)
	var mid := foot + Vector2(0, -h * 0.5)   # (a tall piece's crown must stay off a trail as well as its foot)
	var rad := w * 0.42
	if foot.y > pic.y + 10.0 or mid.y < gate.y - 40.0:
		return false
	if _in_keep(foot, rad * 0.6, 0.5):
		return false
	var clear := HEDGE_CLEAR if hedge else STOP_CLEAR   # (a low hedge piece may stand nearer a stop than a tree)
	for row in pos:
		for p in row:
			var sp: Vector2 = p
			if foot.distance_to(sp) < clear + rad * (0.5 if hedge else 1.0) or mid.distance_to(sp + Vector2(0, -40)) < clear + rad * (0.4 if hedge else 0.8):
				return false
	for wk in ways:
		var line: PackedVector2Array = ways[wk]
		if _dist(line, foot) < TRAIL_HALF + rad * (0.4 if hedge else 0.55) or _dist(line, mid) < TRAIL_HALF + rad * (0.4 if hedge else 0.75):
			return false
	for f in filler:
		var o: Vector2 = f[1]
		if o.distance_to(foot) < (float(f[2]) * 0.42 + rad) * room:
			return false
	filler.append([nm, foot, w, rng.randf() < 0.5])
	return true

static func _len(line: PackedVector2Array) -> float:
	var t := 0.0
	for k in line.size() - 1:
		t += line[k].distance_to(line[k + 1])
	return t

static func _dist(line: PackedVector2Array, p: Vector2) -> float:
	var best := 1e9
	for k in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[k], line[k + 1])))
	return best

# the whole layout as text (stops, trails in key order, filler): a fingerprint for checks (smoke, tools/dev/land_print.gd)
static func print_of(l: ExpLand) -> String:
	var s := str(l.pos)
	var wk := l.ways.keys()
	wk.sort()
	for k in wk:
		s += "|%s=%s" % [String(k), str(l.ways[k])]
	return s + "|" + str(l.filler)

# the shortest distance from p to any trail (for checks)
func trail_dist(p: Vector2) -> float:
	var best := 1e9
	for wk in ways:
		best = minf(best, _dist(ways[wk], p))
	return best

# Catmull-Rom through the points (it passes through every one)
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
