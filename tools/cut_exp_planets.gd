extends "res://tools/cut_ui_art.gd"
# THE TWELVE EXPEDITION PLANETS (Luna, art_src/planets/exp_<n>_body / _clouds / _extra.png: 1024x1024 RGB on plain
# black) -> planets/exp_<n>_body.png, exp_<n>_clouds.png, exp_<n>_extra.png for the Expedition planet picker
# (run_map.gd PLANET PICKER, SETTLED-2026-12-07.md Modes point 8). Nothing is painted here: black becomes clear,
# the three layers are cropped to ONE shared box and scaled alike, so they still line up as she painted them.
#   - the box is square and centred on the globe's middle (so every layer's middle IS the globe's middle), wide
#     enough for whatever reaches furthest out on any of the three layers
#   - the globe comes out BODY_PX across on every planet (the page draws every planet the same size)
#   - body: black keyed from the edges in (its dark night side stays solid); clouds: brightness becomes alpha (her
#     cloud ring has a hole in the middle); extra: by its kind (KEY below)
#   - a RING extra (exp 1, 4, 12) is cut in two along its long axis: the top arc -> exp_<n>_extra_back.png (drawn
#     behind the globe), the bottom arc -> exp_<n>_extra.png (in front), so it wraps the planet
#   - an empty extra (exp_10_extra is plain black) is skipped: that planet has none
#   godot --headless --path . --script res://tools/cut_exp_planets.gd     (then --import)
#   ONLY=3 cuts one planet

const SRC_DIR := "res://art_src/planets/"
const OUT_DIR := "res://planets/"
const BODY_PX := 560          # the globe's width on every cut picture (run_map.gd PLANET_BODY_PX reads the same)
# how each extra is keyed: "soft" = brightness becomes alpha (light, glow, fire, thin rings); "solid" = keyed from the
# edges in, dark parts inside stay solid (rocks, moons, a satellite, wrecks); "ring" = soft, then cut into two arcs
const KEY := {1: "ring", 2: "soft", 3: "solid", 4: "ring", 5: "solid", 6: "soft", 7: "solid", 8: "soft",
	9: "solid", 10: "soft", 11: "soft", 12: "ring"}

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var only := OS.get_environment("ONLY")
	for n in range(1, 13):
		if only != "" and only != str(n):
			continue
		_cut(n)
	quit()

func _load(n: int, layer: String) -> Image:
	var p := ProjectSettings.globalize_path(SRC_DIR + "exp_%d_%s.png" % [n, layer])
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(p)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img

# brightness becomes alpha: what is lit stays, black goes, the soft edge of a glow fades (colour un-premultiplied, so
# drawn over black it reads exactly as she painted it)
func _soft(img: Image, lo: float = 10.0, span: float = 70.0) -> Image:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for i in w * h:
		var m: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var a: float = clampf((m - lo) / span, 0.0, 1.0)
		if a > 0.0 and a < 1.0:
			for c in 3:
				d[i * 4 + c] = int(clampf(d[i * 4 + c] / a, 0.0, 255.0))
		d[i * 4 + 3] = int(a * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# the box of what shows (alpha above `a_min`)
func _seen(img: Image, a_min: float) -> Rect2i:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	var lim := int(a_min * 255.0)
	var x0 := w; var y0 := h; var x1 := -1; var y1 := -1
	for y in h:
		for x in w:
			if d[(y * w + x) * 4 + 3] > lim:
				x0 = mini(x0, x); x1 = maxi(x1, x)
				y0 = mini(y0, y); y1 = maxi(y1, y)
	return Rect2i() if x1 < 0 else Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func _empty(img: Image) -> bool:
	var d := img.get_data()
	var lit := 0
	for i in range(0, d.size(), 4):
		if maxi(maxi(d[i], d[i + 1]), d[i + 2]) > 24:
			lit += 1
			if lit > 200:
				return false
	return true

# a ring cut along its long axis (found from the lit pixels: their middle and main direction): the arc above the
# axis (further away) and the arc below it (nearer)
func _split_ring(img: Image) -> Array:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	var sw := 0.0; var mx := 0.0; var my := 0.0
	for y in h:
		for x in w:
			var a := float(d[(y * w + x) * 4 + 3]) / 255.0
			if a > 0.3:
				sw += a; mx += a * x; my += a * y
	if sw <= 0.0:
		return [img, null]
	mx /= sw; my /= sw
	var cxx := 0.0; var cyy := 0.0; var cxy := 0.0
	for y in h:
		for x in w:
			var a := float(d[(y * w + x) * 4 + 3]) / 255.0
			if a > 0.3:
				cxx += a * (x - mx) * (x - mx); cyy += a * (y - my) * (y - my); cxy += a * (x - mx) * (y - my)
	var ang := 0.5 * atan2(2.0 * cxy, cxx - cyy)   # the long axis
	var nrm := Vector2(-sin(ang), cos(ang))       # across it
	if nrm.y < 0.0:
		nrm = -nrm                                # pointing down the picture: the near side
	var front := img.duplicate() as Image
	var back := img.duplicate() as Image
	var fd := front.get_data(); var bd := back.get_data()
	for y in h:
		for x in w:
			var i := (y * w + x) * 4 + 3
			var side := (x - mx) * nrm.x + (y - my) * nrm.y
			# a 3 px soft seam so the two halves meet without a line
			var k := clampf(side / 3.0 * 0.5 + 0.5, 0.0, 1.0)
			fd[i] = int(fd[i] * k)
			bd[i] = int(bd[i] * (1.0 - k))
	print("  ring axis %.1f deg, middle (%.0f, %.0f)" % [rad_to_deg(ang), mx, my])
	return [Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, fd), Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bd)]

func _cut(n: int) -> void:
	var body := _load(n, "body")
	if body == null:
		print("exp %d: no body painted, skipped" % n)
		return
	body = _solid(body)
	var clouds := _load(n, "clouds")
	if clouds != null:
		clouds = _soft(clouds)
	var extra := _load(n, "extra")
	var kind: String = String(KEY.get(n, "soft"))
	if extra != null and _empty(extra):
		print("exp %d: the extra is empty (plain black): none" % n)
		extra = null
	if extra != null:
		extra = _solid(extra, 14.0, 34.0, 3, true, 400) if kind == "solid" else _soft(extra)
	# the globe: its solid disc (her soft wisps round it do not count) gives the middle and the width
	var core := _seen(body, 0.9)
	# (its width, not its height: Last Lighthouse (11) has a tower standing on top, so the middle is measured up from
	# the bottom of the globe)
	var r := core.size.x * 0.5
	var mid := Vector2(core.position.x + r, core.end.y - r if core.size.y > core.size.x * 1.08 else core.position.y + core.size.y * 0.5)
	var half := 0.0
	for im in [body, clouds, extra]:
		if im == null:
			continue
		var u := _seen(im as Image, 0.04)
		if u.size.x <= 0:
			continue
		half = maxf(half, maxf(maxf(mid.x - u.position.x, u.end.x - mid.x), maxf(mid.y - u.position.y, u.end.y - mid.y)))
	half = ceilf(half + 4.0)
	var side := int(half * 2.0)
	var src_at := Vector2i(roundi(mid.x - half), roundi(mid.y - half))
	var s := float(BODY_PX) / (r * 2.0)
	var out_px := maxi(roundi(side * s), 8)
	print("exp %d: globe %.0f px wide at (%.0f, %.0f); box %d px -> %d px" % [n, r * 2.0, mid.x, mid.y, side, out_px])
	var layers := {"body": body, "clouds": clouds}
	if extra != null:
		if kind == "ring":
			var arcs := _split_ring(extra)
			layers["extra"] = arcs[0]
			layers["extra_back"] = arcs[1]
		else:
			layers["extra"] = extra
	for k in ["body", "clouds", "extra", "extra_back"]:
		var stale := ProjectSettings.globalize_path(OUT_DIR + "exp_%d_%s.png" % [n, k])
		if layers.get(k) == null:
			if FileAccess.file_exists(stale):
				DirAccess.remove_absolute(stale)
			continue
		var im: Image = layers[k]
		var box := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)   # (clear where the box runs past her canvas)
		var from := Rect2i(src_at, Vector2i(side, side)).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
		box.blit_rect(im, from, from.position - src_at)
		box.resize(out_px, out_px, Image.INTERPOLATE_LANCZOS)
		_save(box, OUT_DIR + "exp_%d_%s.png" % [n, k])
