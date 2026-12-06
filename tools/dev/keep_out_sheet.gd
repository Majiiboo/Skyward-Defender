extends SceneTree
# MEASURING A KIT's KEEP-OUT ZONES (REVIEW-landed-any-expedition.md): her ground (route/exp<n>/ground.png) with a
# 50 px grid (every 100 px brighter), the stop band (cyan: where a stop's middle may stand across), the rows (thin
# white: landing at the bottom, the boss at the gate) and every keep-out zone of the kit (red ellipses), saved to
# captures_review/keep_exp<n>.png. Draw her lava, water and ruins, read their middles and half sizes off the grid.
#   EXP=2 godot --headless --path . --script res://tools/dev/keep_out_sheet.gd
#   KO="x,y,hw,hh;x,y,hw,hh" tries zones before they are written into exp_land.gd KITS (instead of the kit's own)
# Reads and writes no save.
func _initialize() -> void:
	var n := int(OS.get_environment("EXP")) if OS.get_environment("EXP") != "" else 1
	var k := ExpLand.kit(n)
	var dir := String(k.get("dir", "res://route/exp%d/" % n))
	var gp := ProjectSettings.globalize_path(dir + "ground.png")
	if not FileAccess.file_exists(gp):
		print("%sground.png: not cut yet (EXP=%d godot --headless --path . --script res://tools/cut_exp_kit.gd)" % [dir, n])
		quit()
		return
	var img := Image.load_from_file(gp)
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var zones: Array = k.get("keep_out", [])
	if OS.get_environment("KO") != "":
		zones = []
		for z in OS.get_environment("KO").split(";", false):
			var v := z.split(",")
			zones.append(Vector4(float(v[0]), float(v[1]), float(v[2]), float(v[3])))
	for x in range(0, w, 50):
		_vline(img, x, Color(1, 1, 1, 0.5 if x % 100 == 0 else 0.22))
	for y in range(0, h, 50):
		_hline(img, y, Color(1, 1, 1, 0.5 if y % 100 == 0 else 0.22))
	var sb: Vector2 = k.get("stop_band", ExpLand.STOP_BAND)
	_vline(img, int(sb.x), Color(0.3, 0.95, 1.0, 0.9))
	_vline(img, int(sb.y), Color(0.3, 0.95, 1.0, 0.9))
	var y0 := float(k.get("row_y0", ExpLand.ROW_Y0))
	var gate: Vector2 = k.get("gate", ExpLand.GATE)
	for r in 6:
		_hline(img, int(lerpf(y0, gate.y, r / 5.0)), Color(1, 1, 1, 0.85))
	for zv in zones:
		var z: Vector4 = zv
		for q in 720:
			var a := q * TAU / 720.0
			for t in 3:
				var px := int(z.x + cos(a) * (z.z - t))
				var py := int(z.y + sin(a) * (z.w - t))
				if px >= 0 and py >= 0 and px < w and py < h:
					img.set_pixel(px, py, Color(1.0, 0.15, 0.1))
	for dx in range(-6, 7):   # the gate and the landing: small crosses
		for p: Vector2 in [gate, Vector2(w * 0.5, y0)]:
			_dot(img, int(p.x) + dx, int(p.y))
			_dot(img, int(p.x), int(p.y) + dx)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures_review/"))
	var out := ProjectSettings.globalize_path("res://captures_review/keep_exp%d.png" % n)
	img.save_png(out)
	print("saved %s (%d zones)" % [out, zones.size()])
	quit()

func _vline(img: Image, x: int, c: Color) -> void:
	if x < 0 or x >= img.get_width():
		return
	for y in img.get_height():
		img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(c, 1.0), c.a))

func _hline(img: Image, y: int, c: Color) -> void:
	if y < 0 or y >= img.get_height():
		return
	for x in img.get_width():
		img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color(c, 1.0), c.a))

func _dot(img: Image, x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, Color(1.0, 0.9, 0.2))
