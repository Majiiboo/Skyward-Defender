extends SceneTree
# Luna's effects pack 1 (LUNA-BRIEF-fx-pack-1.md): art_src/fx/fx_<name>.webp, 1024 square on black
# -> fx/pack1/<name>.png. Every picture is LIGHT: brightness becomes the alpha, the colour is kept.
#   four frames on one picture (2 x 2)  -> <name>_0 .. _3
#   strips (run top to bottom)           -> the middle cut out, the sides faded, top and bottom
#                                           cross-faded so the strip repeats without a seam
#   the flare                            -> a round fade, because her picture ends in a cut edge
#   godot --headless --path . --script res://tools/cut_fx1.gd     (then --import)

const FLOOR := 0.03
const FRAMES := {"fire_patch": 256, "bug_burning": 256, "arc_bolts": 256}
const SINGLES := {"ice_patch": 384, "bug_chilled": 256, "bug_frozen": 256, "burst_ring": 512, "beam_flare": 256}
# strip: [x of the left edge, width kept (of 1024), width out, height out]
const STRIPS := {"fire_trail": [212, 600, 150, 256, 0.3], "beam": [372, 280, 70, 256, 0.12], "flak_wall": [262, 500, 125, 256, 0.45]}
const SEAM := 40   # rows cross-faded at a strip's ends

func _light(im: Image) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			var a := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			if m > 0.001:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))

func _load(name: String) -> Image:
	var src := ProjectSettings.globalize_path("res://art_src/fx/fx_%s.webp" % name)   # (fx_fire_patch_v1_face.webp = her first try, kept, not cut)
	if not FileAccess.file_exists(src):
		print("fx_%s: not delivered yet" % name)
		return null
	var im := Image.load_from_file(src)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save(im: Image, name: String) -> void:
	im.save_png(ProjectSettings.globalize_path("res://fx/pack1/%s.png" % name))
	print("fx/pack1/%s.png  %dx%d" % [name, im.get_width(), im.get_height()])

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/pack1"))
	for name in FRAMES:
		var im := _load(name)
		if im == null:
			continue
		var hw := im.get_width() / 2
		var hh := im.get_height() / 2
		for i in 4:
			var f := im.get_region(Rect2i((i % 2) * hw, (i / 2) * hh, hw, hh))
			f.resize(int(FRAMES[name]), int(FRAMES[name]), Image.INTERPOLATE_LANCZOS)
			_light(f)
			_save(f, "%s_%d" % [name, i])
	for name in SINGLES:
		var im := _load(name)
		if im == null:
			continue
		var s := int(SINGLES[name])
		im.resize(s, s, Image.INTERPOLATE_LANCZOS)
		_light(im)
		if name == "beam_flare":   # her flare stops at a hard eight-sided edge: fade it out in a circle
			for y in s:
				for x in s:
					var r := Vector2(x - s * 0.5, y - s * 0.5).length() / (s * 0.5)
					var c := im.get_pixel(x, y)
					c.a *= clampf((0.62 - r) / 0.3, 0.0, 1.0)
					im.set_pixel(x, y, c)
		_save(im, name)
	for name in STRIPS:
		var im := _load(name)
		if im == null:
			continue
		var d: Array = STRIPS[name]
		var strip := im.get_region(Rect2i(int(d[0]), 0, int(d[1]), im.get_height()))
		strip.resize(int(d[2]), int(d[3]) + SEAM, Image.INTERPOLATE_LANCZOS)
		_light(strip)
		var w := strip.get_width()
		var h := int(d[3])
		var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var c := strip.get_pixel(x, y)
				if y < SEAM:   # the first rows fade in from the rows past the end: row h wraps onto row 0
					var k := float(y) / SEAM
					var c2 := strip.get_pixel(x, y + h)
					c = Color(lerpf(c2.r, c.r, k), lerpf(c2.g, c.g, k), lerpf(c2.b, c.b, k), lerpf(c2.a, c.a, k))
				c.a *= clampf(minf(float(x), float(w - 1 - x)) / (w * float(d[4])), 0.0, 1.0)
				out.set_pixel(x, y, c)
		_save(out, name)
	quit()
