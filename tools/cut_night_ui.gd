extends SceneTree
# Cuts two of Luna's night pieces (art_src/ui_night/, 11 Dec, plain black backgrounds). Key, trim, scale only: nothing
# of hers is redrawn.
#   pad_socket_ring_top.webp (498x498)  -> fx/ui/pad_socket_ring.png: the empty pad's socket ring (BaseDeck), a true circle
#                                          seen from straight above (the Base page's pads are painted from above, round);
#                                          black keyed away by luminance (her middle is pure black: it goes clear), trimmed
#                                          to the ring, made square round its centre, RING_PX a side. Prints the ring's
#                                          inner edge as a share of its half width (BaseDeck.SOCK_IN).
#   core_standby_light_v2.webp (400x263) -> fx/ui/core_standby_light.png: the sleeping core's standby light (Backdrop),
#                                          keyed the same way but NOT trimmed: it keeps the dome's own 400x263 canvas, so it
#                                          lays over base/core.png rect for rect (v2: a larger core, a halo about twice as big)
# (Her first ring, art_src/ui_night/pad_socket_ring.png, a flat ellipse cut in two halves, sat badly on the round pads.)
# Run, then --headless --import --path .
#   godot --headless --path . --script res://tools/cut_night_ui.gd

const RING_PX := 384

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/ui"))
	var ring := _key(_img("res://art_src/ui_night/pad_socket_ring_top.webp"), 0.035)
	ring = _trim(ring, 0.02, 2)
	# square round the ring's own centre (the trim may leave a pixel or two more on one side)
	var side := maxi(ring.get_width(), ring.get_height())
	var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
	sq.blit_rect(ring, Rect2i(Vector2i.ZERO, ring.get_size()), Vector2i((side - ring.get_width()) / 2, (side - ring.get_height()) / 2))
	print("cut_night_ui: ring trimmed to %dx%d, squared to %d -> %d" % [ring.get_width(), ring.get_height(), side, RING_PX])
	sq.resize(RING_PX, RING_PX, Image.INTERPOLATE_LANCZOS)
	# the ring's inner edge: from the centre outwards along 16 directions, the first pixel that is clearly ring
	var cc := Vector2(RING_PX, RING_PX) * 0.5
	var ins: Array = []
	for q in 16:
		var dir := Vector2.from_angle(TAU * (q + 0.5) / 16.0)
		for s in int(RING_PX * 0.5):
			var p := cc + dir * float(s)
			if sq.get_pixelv(Vector2i(p)).a > 0.25:
				ins.append(float(s) / (RING_PX * 0.5))
				break
	ins.sort()
	print("cut_night_ui: ring inner edge %.3f..%.3f of its half width (median %.3f)" % [ins[0], ins[ins.size() - 1], ins[ins.size() / 2]])
	sq.save_png(ProjectSettings.globalize_path("res://fx/ui/pad_socket_ring.png"))
	var lt := _key(_img("res://art_src/ui_night/core_standby_light_v2.webp"), 0.02)
	var used := lt.get_used_rect()
	print("cut_night_ui: standby light %dx%d, its light in %s (centre %.4f, %.4f of the canvas)" % [lt.get_width(), lt.get_height(), str(used),
		(used.position.x + used.size.x * 0.5) / lt.get_width(), (used.position.y + used.size.y * 0.5) / lt.get_height()])
	lt.save_png(ProjectSettings.globalize_path("res://fx/ui/core_standby_light.png"))
	print("cut_night_ui: fx/ui/pad_socket_ring.png, fx/ui/core_standby_light.png written")
	quit()

func _img(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img

# black away by luminance: alpha = the brightest channel (lifted off a small floor, so the compression's near-black
# noise goes), the colour un-darkened by it so the light keeps its own hue
func _key(img: Image, floor_v: float) -> Image:
	var out := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m: float = maxf(c.r, maxf(c.g, c.b))
			var a: float = clampf((m - floor_v) / (1.0 - floor_v), 0.0, 1.0)
			if a <= 0.0:
				out.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			out.set_pixel(x, y, Color(minf(c.r / m, 1.0), minf(c.g / m, 1.0), minf(c.b / m, 1.0), a))
	return out

func _trim(img: Image, a_min: float, pad: int) -> Image:
	var x0 := img.get_width()
	var y0 := img.get_height()
	var x1 := -1
	var y1 := -1
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > a_min:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	var r := Rect2i(maxi(x0 - pad, 0), maxi(y0 - pad, 0), 0, 0)
	r.size = Vector2i(mini(x1 + pad, img.get_width() - 1) - r.position.x + 1, mini(y1 + pad, img.get_height() - 1) - r.position.y + 1)
	return img.get_region(r)
