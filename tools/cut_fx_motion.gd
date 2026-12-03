extends SceneTree
# Luna's MOTION EXTRAS (Desktop "Luna to-do 3 Dec/4 motion extras", REVIEW-motion.md "Luna"):
# art_src/fx_motion/<name>.webp, light on black -> fx/motion/<name>.png. Every one is LIGHT: the brightness
# becomes the alpha and the colour is kept (as tools/cut_fx1.gd), so the game adds it on top as a glow.
#   godot --headless --path . --script res://tools/cut_fx_motion.gd     (then --headless --import --path .)
# The cracked shell and the eight shards are painted over her dome_shell picture at the same place: they are cut
# from the dome's own band (DOME, measured on art_src/fx/fx_dome_shell.webp as tools/cut_fx2.gd cuts it), so
# they lie exactly on fx/pack2/dome_shell.png. Each shard is then cut to itself; its place in the dome band is
# printed as a share of the band (battle.gd SHARD_AT holds those numbers).

const FLOOR := 0.03
const DOME := Rect2i(31, 417, 962, 186)   # the dome shell's band in her 1024 picture
const DOME_W := 768                       # = fx/pack2/dome_shell.png
# name -> [the part of the picture kept, size out (width), alpha gain]
const CUTS := {
	"shield_cracked": [DOME, DOME_W, 1.0],
	"shield_ripple": [Rect2i(0, 0, 512, 512), 128, 1.0],
	"impact_spark_1": [Rect2i(80, 80, 352, 352), 64, 1.0],
	"impact_spark_2": [Rect2i(80, 80, 352, 352), 64, 1.0],
	"impact_spark_3": [Rect2i(80, 80, 352, 352), 64, 1.0],
	"evolve_burst": [Rect2i(0, 0, 1024, 1024), 256, 1.0],
	"card_glint": [Rect2i(0, 0, 512, 512), 128, 1.0],
	"boss_landing_dust": [Rect2i(56, 56, 912, 912), 256, 1.0],
	"core_ready_flare": [Rect2i(0, 0, 512, 512), 128, 1.0],
	"pod_vent_puff": [Rect2i(66, 168, 384, 180), 160, 1.0],
}
const SHARD_GAIN := 1.6   # her shards are painted in a dim grey-white: a little more light so they read as shell

func _lum(c: Color) -> float:
	return maxf(c.r, maxf(c.g, c.b))

func _light(im: Image, gain: float) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := _lum(c)
			var a := clampf((m - FLOOR) / (1.0 - FLOOR) * gain, 0.0, 1.0)
			if m > 0.001:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))

func _load(name: String) -> Image:
	var src := ProjectSettings.globalize_path("res://art_src/fx_motion/%s.webp" % name)
	if not FileAccess.file_exists(src):
		print("%s: not delivered yet" % name)
		return null
	var im := Image.load_from_file(src)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save(im: Image, name: String) -> void:
	im.save_png(ProjectSettings.globalize_path("res://fx/motion/%s.png" % name))
	print("fx/motion/%s.png  %dx%d" % [name, im.get_width(), im.get_height()])

func _bbox(im: Image, thr: float) -> Rect2i:
	var x0 := 99999
	var y0 := 99999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if _lum(im.get_pixel(x, y)) > thr:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/motion"))
	for name in CUTS:
		var im := _load(name)
		if im == null:
			continue
		var d: Array = CUTS[name]
		var box: Rect2i = d[0]
		im = im.get_region(box)
		var w := int(d[1])
		im.resize(w, maxi(int(round(float(w) * box.size.y / box.size.x)), 4), Image.INTERPOLATE_LANCZOS)
		_light(im, float(d[2]))
		_save(im, name)
	# the eight shards: each cut to itself inside the dome band, at the dome's scale
	var k := float(DOME_W) / DOME.size.x
	var at := PackedStringArray()
	for i in range(1, 9):
		var name := "shield_shard_%d" % i
		var im := _load(name)
		if im == null:
			continue
		im = im.get_region(DOME)
		var b := _bbox(im, 0.04).grow(3).intersection(Rect2i(Vector2i.ZERO, DOME.size))
		var p := im.get_region(b)
		p.resize(maxi(int(round(b.size.x * k)), 4), maxi(int(round(b.size.y * k)), 4), Image.INTERPOLATE_LANCZOS)
		_light(p, SHARD_GAIN)
		_save(p, name)
		at.append("Rect2(%.4f, %.4f, %.4f, %.4f)" % [float(b.position.x) / DOME.size.x, float(b.position.y) / DOME.size.y,
			float(b.size.x) / DOME.size.x, float(b.size.y) / DOME.size.y])
	print("SHARD_AT := [%s]" % ", ".join(at))
	quit()
