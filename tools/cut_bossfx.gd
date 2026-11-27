extends SceneTree
# Luna's BOSS SHOTS (LUNA-BRIEF-boss-shots.md): art_src/bossfx/bossfx_<name>.webp -> fx/boss/<name>.png.
# All eight are LIGHT ON BLACK: brightness becomes alpha and the colour is lifted to full strength, so
# drawn on the fight's additive layer a picture adds exactly the light she painted. Nothing is repainted.
#   FRAMES  four frames in a 2 x 2 sheet (top-left 1, top-right 2, bottom-left 3, bottom-right 4)
#           -> <name>_0..3.png, each its own square
#   SHOTS   one shot flying DOWN the picture (front at the bottom): the column that holds it, kept
#           pointing down (the game turns it)
#   WHOLE   the picture as it is, only smaller
#   the death beam: a strip that repeats top to bottom; its top rows are cross-faded onto its bottom
#           rows so the join cannot show, and its sides fade out
# A picture that was not delivered is skipped (the game keeps its code shape for that shot).
#   godot --headless --path . --script res://tools/cut_bossfx.gd     (then --import)

const SRC := "res://art_src/bossfx/bossfx_%s.webp"
const OUT := "res://fx/boss/%s.png"
const FLOOR := 0.02
const FRAMES := {"orb": 160, "charge": 128}                       # name -> saved size of one frame
# name -> [x, y, w, h on her picture, saved width]
const SHOTS := {"arc": [128, 128, 256, 768, 64], "shard": [156, 176, 200, 672, 56], "laser": [176, 176, 160, 672, 48]}
const WHOLE := {"crescent": 384, "deathbeam_eye": 192}
const BEAM_X := 96            # the strip taken from the death beam: x 96 .. 416
const BEAM_W := 320
const BEAM_BLEND := 128       # rows cross-faded so the top joins the bottom
const BEAM_OUT_W := 96

func _open(n: String) -> Image:
	var path := ProjectSettings.globalize_path(SRC % n)
	if not FileAccess.file_exists(path):
		print("bossfx_%s: not delivered yet" % n)
		return null
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	return im

# brightness -> alpha, the colour at full strength; `round_mask` also fades a square's corners out
func _light(im: Image, round_mask: bool = false) -> void:
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			var a := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			if round_mask:
				a *= 1.0 - smoothstep(0.9, 1.0, Vector2(x - w * 0.5, y - h * 0.5).length() / (w * 0.5))
			if m <= 0.0:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a))

func _save(im: Image, n: String, w: int) -> void:
	im.resize(w, maxi(1, roundi(float(im.get_height()) * w / im.get_width())), Image.INTERPOLATE_LANCZOS)
	im.save_png(ProjectSettings.globalize_path(OUT % n))
	print("fx/boss/%s.png  %dx%d" % [n, im.get_width(), im.get_height()])

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/boss"))
	for n in FRAMES:
		var im := _open(n)
		if im == null:
			continue
		var cw := im.get_width() / 2
		var chh := im.get_height() / 2
		for i in 4:
			var cell: Image = im.get_region(Rect2i((i % 2) * cw, (i / 2) * chh, cw, chh))
			_light(cell, true)
			_save(cell, "%s_%d" % [n, i], int(FRAMES[n]))
	for n in SHOTS:
		var im := _open(n)
		if im == null:
			continue
		var r: Array = SHOTS[n]
		var cut: Image = im.get_region(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])))
		_light(cut)
		_save(cut, n, int(r[4]))
	for n in WHOLE:
		var im := _open(n)
		if im == null:
			continue
		_light(im, n == "deathbeam_eye")
		_save(im, n, int(WHOLE[n]))
	var beam := _open("deathbeam")
	if beam != null:
		var oh := beam.get_height() - BEAM_BLEND
		var out := Image.create(BEAM_W, oh, false, Image.FORMAT_RGBA8)
		for y in oh:
			for x in BEAM_W:
				var c := beam.get_pixel(BEAM_X + x, y)
				if y < BEAM_BLEND:
					c = beam.get_pixel(BEAM_X + x, oh + y).lerp(c, float(y) / BEAM_BLEND)
				var m := smoothstep(0.0, 1.0, minf(float(x), float(BEAM_W - 1 - x)) / (BEAM_W * 0.15))
				out.set_pixel(x, y, Color(c.r * m, c.g * m, c.b * m, 1.0))
		_light(out)
		_save(out, "deathbeam", BEAM_OUT_W)
	quit()
