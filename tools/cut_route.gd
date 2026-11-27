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
	_stations()
	_stones_debris_clutter()
	quit()

# ------------------------------------------------------------------ STATIONS, STONES, DEBRIS, CLUTTER
# (LUNA-BRIEF-star-route-stations.md, LUNA-BRIEF-star-route-debris.md, delivered 2026-11-27)
# A STATION's pieces were painted on one canvas so they stack: every piece of a station is cut with
# ONE crop box (the union of what is painted on all its pieces) and saved at half size, so the game
# lays them over each other in one rectangle. Solid pieces are keyed from the border like the
# platforms; the `light` pieces (the healing ring, the card glow) get their brightness as alpha and
# keep their colour. -> route/st_<station>_<piece>.png; the box is printed for the game's numbers.
const SRC_S := "res://art_src/route/station_%s_%s.webp"
const STATIONS := {
	"heal": {"solid": ["base", "cross"], "light": ["ring"]},
	"cards": {"solid": ["base", "card"], "light": ["glow"]},
	"supply": {"solid": ["whole", "crates", "lid"], "light": []},
	"works": {"solid": ["bench", "arm"], "light": []},
}
const ST_SCALE := 0.5
# the works arm is ONE picture (mount post + knuckle + arm). So the arm can swing without the post's
# foot sliding over the bench, the post below the knuckle is cut off as its own piece: everything
# left of the arm's lower edge (the line ARM_A -> ARM_B on her canvas) and under row ARM_TOP.
const ARM_A := Vector2(228, 190)
const ARM_B := Vector2(346, 358)
const ARM_TOP := 176

func _load_any(path_res: String) -> Image:
	var path := ProjectSettings.globalize_path(path_res)
	if not FileAccess.file_exists(path):
		print("%s: not delivered yet" % path_res)
		return null
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _as_light(im: Image) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			if m <= 0.03:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, clampf((m - 0.03) / 0.97, 0.0, 1.0)))

func _save_box(im: Image, n: String, box: Rect2i, sc: float) -> void:
	var cut: Image = im.get_region(box)
	cut.resize(maxi(1, roundi(box.size.x * sc)), maxi(1, roundi(box.size.y * sc)), Image.INTERPOLATE_LANCZOS)
	cut.save_png(ProjectSettings.globalize_path("res://route/%s.png" % n))
	print("route/%s.png  %dx%d" % [n, cut.get_width(), cut.get_height()])

func _stations() -> void:
	for st in STATIONS:
		var spec: Dictionary = STATIONS[st]
		var imgs := {}
		var box := Rect2i()
		for pc in spec.solid + spec.light:
			var im := _load_any(SRC_S % [st, pc])
			if im == null:
				continue
			if spec.light.has(pc):
				_as_light(im)
			else:
				im = _solid(im, 8.0, 20.0)
			imgs[pc] = im
			box = im.get_used_rect() if box.size == Vector2i.ZERO else box.merge(im.get_used_rect())
		if imgs.is_empty():
			continue
		print("station %s: ONE crop box for all its pieces, on her 512 canvas: %s" % [st, box])
		for pc in imgs:
			var im: Image = imgs[pc]
			print("   %s painted at %s" % [pc, im.get_used_rect()])
			if st == "works" and pc == "arm":
				var post := Image.create(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8)
				var dir := ARM_B - ARM_A
				for y in range(ARM_TOP, im.get_height()):
					for x in im.get_width():
						var c := im.get_pixel(x, y)
						if c.a > 0.0 and x < 262 and y < 275 and dir.cross(Vector2(x, y) - ARM_A) > 0.0:   # left of / under the arm's lower edge
							post.set_pixel(x, y, c)
							im.set_pixel(x, y, Color(0, 0, 0, 0))
				_save_box(post, "st_works_post", box, ST_SCALE)
			_save_box(im, "st_%s_%s" % [st, pc], box, ST_SCALE)

# the stepping stone and its broken twin share one crop box too (the same disc in the same place);
# each piece of debris and each of the eight clutter objects (two 2 x 2 sheets) is cut to what is painted
func _stones_debris_clutter() -> void:
	var stone := _load_r("stone")
	var broken := _load_r("stone_broken")
	if stone != null and broken != null:
		stone = _solid(stone, 8.0, 20.0)
		broken = _solid(broken, 8.0, 20.0)
		var sb := stone.get_used_rect().merge(broken.get_used_rect())
		print("stones: one crop box %s (stone painted at %s, broken at %s)" % [sb, stone.get_used_rect(), broken.get_used_rect()])
		_save_box(stone, "stone", sb, 0.5)
		_save_box(broken, "stone_broken", sb, 0.5)
	for kind in ["rock", "wreck"]:
		for i in range(1, 5):
			var im := _load_r("debris_%s_%d" % [kind, i])
			if im != null:
				var k: Image = _solid(im, 8.0, 20.0)
				_save_box(k, "debris_%s_%d" % [kind, i], k.get_used_rect(), 0.5)
	var n := 0
	for sheet in ["clutter_a", "clutter_b"]:
		var im := _load_r(sheet)
		for q in 4:
			if im != null:
				var cell: Image = _solid(im.get_region(Rect2i((q % 2) * im.get_width() / 2, (q / 2) * im.get_height() / 2, im.get_width() / 2, im.get_height() / 2)), 8.0, 20.0)
				_save_box(cell, "clutter_%d" % n, cell.get_used_rect(), 0.5)
			n += 1
