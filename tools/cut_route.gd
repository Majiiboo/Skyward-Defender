extends "res://tools/cut_cards4.gd"
# Luna's Star Route pieces (LUNA-BRIEF-star-route.md): art_src/route/route_<name>.webp -> route/<name>.png.
#   PLATFORMS  solid objects: the black outside is keyed from the border, the dark deck stays
#   EMBLEMS    sculpted like the card emblems, with a soft glow painted behind: the glow gets its
#              brightness as alpha, the emblem stays solid (cut_cards4's _glow_key)
#   LIGHT      white light on black: brightness becomes alpha, the colour stays white (the game tints it)
# Each is cropped to what is painted and scaled to its width. Skips what is not delivered yet.
#   godot --headless --path . --script res://tools/cut_route.gd     (then --import)

const SRC_R := "res://art_src/route/route_%s.webp"
const PLATFORMS := {"platform": 256, "platform_boss": 384, "pad_start": 192}
const EMBLEMS := {"emblem_fight": 160, "emblem_elite": 160, "emblem_heal": 160, "emblem_supply": 160, "emblem_works": 160, "emblem_beacon": 160, "emblem_boss": 192}
const LIGHTS := {"lane_dot": 64, "tick": 128, "token_ring": 256, "land_ring": 256}

func _load_r(n: String) -> Image:
	var path := ProjectSettings.globalize_path(SRC_R % n)
	if not FileAccess.file_exists(path):
		print("route_%s: not delivered yet" % n)
		return null
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _out(im: Image, n: String, w: int, crop: bool = true) -> void:
	var box := im.get_used_rect() if crop else Rect2i(Vector2i.ZERO, im.get_size())
	var cut: Image = im.get_region(box)
	cut.resize(w, maxi(1, roundi(float(box.size.y) * w / box.size.x)), Image.INTERPOLATE_LANCZOS)
	cut.save_png(ProjectSettings.globalize_path("res://route/%s.png" % n))
	print("route/%s.png  %dx%d   (painted box on her picture: %s)" % [n, cut.get_width(), cut.get_height(), box])

# clear the dark area joined to `seed` (what shows through a ring): near-black pixels become see-through
func _hole(im: Image, seed: Vector2i) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array = [seed]
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] == 1:
			continue
		seen[p.y * w + p.x] = 1
		var c := im.get_pixel(p.x, p.y)
		if c.a > 0.0 and maxf(c.r, maxf(c.g, c.b)) > 0.07:
			continue
		im.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
		stack.append(p + Vector2i(1, 0)); stack.append(p + Vector2i(-1, 0)); stack.append(p + Vector2i(0, 1)); stack.append(p + Vector2i(0, -1))

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://route"))
	for n in PLATFORMS:
		var im := _load_r(n)
		if im != null:
			var cutp: Image = _solid(im, 8.0, 20.0)   # her decks are dark graphite: a low threshold keeps them
			if n == "pad_start":   # the start pad is a RING: the black seen through its middle is background too
				var bx := cutp.get_used_rect()
				_hole(cutp, Vector2i(bx.position.x + bx.size.x / 2, bx.position.y + int(bx.size.y * 0.27)))
			_out(cutp, n, int(PLATFORMS[n]))
	for n in EMBLEMS:
		var im := _load_r(n)
		if im != null:
			_out(_glow_key(im), n, int(EMBLEMS[n]))
	for n in LIGHTS:
		var im := _load_r(n)
		if im == null:
			continue
		for y in im.get_height():
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				var m := maxf(c.r, maxf(c.g, c.b))
				im.set_pixel(x, y, Color(1, 1, 1, clampf((m - 0.03) / 0.97, 0.0, 1.0)))
		_out(im, n, int(LIGHTS[n]), false)   # kept on its whole square: the game centres these
	quit()
