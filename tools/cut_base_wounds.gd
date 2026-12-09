extends SceneTree
# THE BASE'S WOUNDS (Luna, 9 Dec 2026; combat Pass 1, REVIEW-c1art.md): her cracks for the dome and her wisp of smoke,
# fitted into the slots backdrop.gd left for them ("THE BASE'S WOUNDS"). Nothing is drawn: the black is keyed away by
# BRIGHTNESS (a thin pale line keeps its soft edge and gets no dark fringe: the colour is kept at full strength and
# only the alpha carries how bright it was), then cropped, scaled and placed.
#   art_src/base_wounds/dome_crack_1.png -> base/dome_crack_1.png   (under half a hull)
#   art_src/base_wounds/dome_crack_2.png -> base/dome_crack_2.png   (under a quarter)
#       both ON THE CANVAS OF base/core.png (400 x 263), with ONE placement for the two (FROM -> ONTO below), and cut
#       to the DOME GLASS: core.png's own alpha, less the rim (the dome stands on an ellipse, SEAM_*).
#   art_src/base_wounds/smoke_wisp.png   -> base/smoke_wisp.png     (upright, its foot at the bottom middle)
#   art_src/fx_combat/hostile_core.png   -> fx/hostile_core.png     ONLY with TRY_CORE=1: her ring was tried as the
#       hostile shot and NOT shipped (REVIEW-c1art.md: at shot size the rim is under half a pixel); kept for the record.
# Run: godot --headless --path . --script res://tools/cut_base_wounds.gd, then --headless --import --path .
#   CUT_ONLY=cracks|wisp (one job alone)
const SRC := "res://art_src/base_wounds/"
const CORE := "res://base/core.png"
# the part of her 1024 picture both crack pictures are taken from (crack_2's painted bounds: the wider and taller one)
const FROM := Rect2i(36, 395, 952, 629)
# ... and where it lands on the core's canvas: the dome glass is 352 px wide there (x 24..376), its top at y 3
const ONTO_X := 24
const ONTO_Y := 3
const ONTO_W := 352
# the dome's foot: an ellipse on the core's canvas (measured on core.png: the two lit ribs end on it at (61, 203) and
# (339, 203), the front of the rim is at (200, 226)); under it is the rim with its lights, not glass
const SEAM_C := Vector2(200.0, 150.0)
const SEAM_R := Vector2(180.0, 76.0)
const FEATHER := 5.0
# [name, alpha gain]: _1 is a web of very fine lines (3 px on 950): on the dome it is drawn at a seventh of that, so its
# alpha is lifted or it would be a haze; _2's lines are heavy and bright already
# (follow3, 9 Dec: ChatGPT and Luna on the captures) the HEAVY cracks were bright cyan on the red warning light: that read
# as neon electricity, not as broken glass. So _2 is cut at about 70% of its light: a tint by her own brightness (a
# curve, nothing drawn): her LINES at LINE of their light, her JUNCTIONS (her brightest pixels, from JUNC_FROM of full
# brightness up) rising to JUNC, so the fracture still catches light where it branches. The fine web stays as it was.
# [name, alpha gain, the light of a line, the light of a junction]
const CRACKS := [["dome_crack_1", 2.6, 1.0, 1.0], ["dome_crack_2", 1.5, 0.6, 0.86]]
const JUNC_FROM := 0.86
const JUNC_FULL := 0.98
const WISP_H := 192
const WISP_GAIN := 1.7

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	if only == "" or only == "cracks":
		_cracks()
	if only == "" or only == "wisp":
		_wisp()
	if OS.get_environment("TRY_CORE") == "1":
		_hostile_core()
	quit()

func _open(path: String) -> Image:
	var g := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(g):
		push_error("cut_base_wounds: missing " + path)
		return null
	var im := Image.load_from_file(g)
	im.convert(Image.FORMAT_RGBAF)
	return im

# brightness -> alpha (times gain), the picture kept PREMULTIPLIED (colour x alpha) so that scaling never mixes black
# into a line's edge; _finish turns it back
func _key_light(im: Image, floor_v: float, gain: float, line: float = 1.0, junc: float = 1.0) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			var a := clampf((m - floor_v) / (1.0 - floor_v) * gain, 0.0, 1.0)
			if m <= 0.0 or a <= 0.0:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				var v: float = lerpf(line, junc, smoothstep(JUNC_FROM, JUNC_FULL, m))   # (follow3: how much of its light this pixel keeps; the alpha is untouched, so the crack is as solid as before, only less lit)
				im.set_pixel(x, y, Color(c.r / m * a * v, c.g / m * a * v, c.b / m * a * v, a))

func _finish(im: Image) -> Image:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a > 0.001:
				im.set_pixel(x, y, Color(clampf(c.r / c.a, 0.0, 1.0), clampf(c.g / c.a, 0.0, 1.0), clampf(c.b / c.a, 0.0, 1.0), clampf(c.a, 0.0, 1.0)))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save(im: Image, path: String) -> void:
	im.save_png(ProjectSettings.globalize_path(path))
	print("%-28s %dx%d" % [path, im.get_width(), im.get_height()])

# how much of a pixel of the core's canvas is DOME GLASS (0..1): inside the core's own outline, above the dome's foot
static func glass(core: Image, x: int, y: int) -> float:
	var k: float = core.get_pixel(x, y).a
	var px := float(x) + 0.5
	var py := float(y) + 0.5
	var side: float = SEAM_R.x - absf(px - SEAM_C.x)          # the glass never reaches past the foot's width (the rim flares out)
	if py > SEAM_C.y:
		var q := Vector2((px - SEAM_C.x) / SEAM_R.x, (py - SEAM_C.y) / SEAM_R.y)
		side = minf(side, (1.0 - q.length()) * SEAM_R.y)
	return k * clampf(side / FEATHER, 0.0, 1.0)

func _cracks() -> void:
	var core := _open(CORE)
	if core == null:
		return
	var cw := core.get_width()
	var ch := core.get_height()
	var onto_h := roundi(float(ONTO_W) * FROM.size.y / FROM.size.x)
	for job in CRACKS:
		var im := _open(SRC + String(job[0]) + ".png")
		if im == null:
			continue
		_key_light(im, 0.03, float(job[1]), float(job[2]), float(job[3]))
		var part := im.get_region(FROM)
		part.resize(ONTO_W, onto_h, Image.INTERPOLATE_LANCZOS)
		var out := Image.create(cw, ch, false, Image.FORMAT_RGBAF)
		out.fill(Color(0, 0, 0, 0))
		var lost := 0.0
		var kept := 0.0
		for y in onto_h:
			for x in ONTO_W:
				var ox := ONTO_X + x
				var oy := ONTO_Y + y
				var c := part.get_pixel(x, y)
				if ox < 0 or oy < 0 or ox >= cw or oy >= ch:
					lost += c.a
					continue
				var g := glass(core, ox, oy)
				kept += c.a * g
				lost += c.a * (1.0 - g)
				out.set_pixel(ox, oy, Color(c.r * g, c.g * g, c.b * g, c.a * g))
		_save(_finish(out), "res://base/%s.png" % String(job[0]))
		print("   %s: %.0f%% of her cracks lie on the glass (the rest fell outside the dome and was cut)" % [String(job[0]), 100.0 * kept / maxf(kept + lost, 0.001)])

func _wisp() -> void:
	var im := _open(SRC + "smoke_wisp.png")
	if im == null:
		return
	_key_light(im, 0.025, WISP_GAIN)
	var used := Rect2i()
	var first := true
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.06:
				used = Rect2i(x, y, 1, 1) if first else used.expand(Vector2i(x, y))
				first = false
	used = used.grow(4).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	# her foot: the middle of the smoke in the lowest rows
	var fx := 0.0
	var fw := 0.0
	for y in range(used.end.y - 24, used.end.y):
		for x in range(used.position.x, used.end.x):
			var a := im.get_pixel(x, y).a
			fx += float(x) * a
			fw += a
	var foot := roundi(fx / maxf(fw, 0.001))
	var half := maxi(foot - used.position.x, used.end.x - foot)
	var sq := Image.create(half * 2, used.size.y, false, Image.FORMAT_RGBAF)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(im, used, Vector2i(half - (foot - used.position.x), 0))
	sq.resize(maxi(2, roundi(float(WISP_H) * sq.get_width() / sq.get_height())), WISP_H, Image.INTERPOLATE_LANCZOS)
	_save(_finish(sq), "res://base/smoke_wisp.png")

# TRIED, NOT SHIPPED: her ring as the hostile shot. The black round the ring is keyed by brightness; the dark middle is
# kept SOLID (the shot must be a dark core in a bright rim); turned so that her flare points down (the tail), squared.
func _hostile_core() -> void:
	var im := _open("res://art_src/fx_combat/hostile_core.png")
	if im == null:
		return
	var w := im.get_width()
	var top := 99999
	var bot := -1
	var left := 99999
	for y in im.get_height():
		for x in w:
			var c := im.get_pixel(x, y)
			if maxf(c.r, maxf(c.g, c.b)) > 0.85:
				top = mini(top, y)
				bot = maxi(bot, y)
				left = mini(left, x)
	var r: float = float(bot - top) * 0.5
	var mid := Vector2(float(left) + r, float(top + bot) * 0.5)
	for y in im.get_height():
		for x in w:
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			var inside: float = clampf((r - 5.0 - Vector2(float(x) - mid.x, float(y) - mid.y).length()) / 3.0, 0.0, 1.0)
			var a := maxf(m, inside * 0.94)
			if a <= 0.0:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
			elif inside > 0.0:
				im.set_pixel(x, y, Color(c.r * a, c.g * a, c.b * a, a))
			else:
				im.set_pixel(x, y, Color(c.r / m * a, c.g / m * a, c.b / m * a, a))
	var half := roundi(r * 1.46)
	var sq := im.get_region(Rect2i(roundi(mid.x) - half, roundi(mid.y) - half, half * 2, half * 2))
	sq.rotate_90(CLOCKWISE)
	sq.resize(96, 96, Image.INTERPOLATE_LANCZOS)
	_save(_finish(sq), "res://fx/hostile_core.png")
	print("   ring: middle %s, radius %.0f px of her picture; in the cut picture the rim is %.3f of the width from the middle (0.5, 0.5)" % [str(mid), r, r / float(half * 2)])
