extends "res://tools/cut_ui_art.gd"
# Cuts Luna's THORNWING (the Hive's mini-boss, brief: Desktop "Luna to-do 3 Dec/2 hive mini-boss") into
# enemies/parts/thornwing_*.png, which EnemyRig.draw_thornwing puts together, and enemies/thornwing.png (the
# whole, for the codex, the boss bar and every menu that shows an enemy).
#   in:  art_src/thornwing/thornwing_whole, _body, _wing, _claw_l, _claw_r, _glow, _chunks (.webp), on black.
#        body, glow and both claws are painted IN PLACE on one 1024 x 1024 canvas (the whole's scale), the
#        wing (fore + hind wing on their chain, hinge at the LEFT) bigger on its own 1024 x 512 canvas, the
#        chunks as six loose pieces in a row on 1536 x 512.
#   out: thornwing_body / _glow / _claw_l / _claw_r: each trimmed to its painted part at F_BODY of the source,
#        thornwing_wing at F_WING, thornwing_chunk_0..5 at F_CHUNK. The cutter prints every crop (in source
#        pixels): EnemyRig THORN_CROP holds them, so each piece is placed where she painted it.
# Run: godot --headless --path . --script res://tools/cut_thornwing.gd   then godot --headless --import --path .

const TW_SRC := "res://art_src/thornwing/thornwing_%s.webp"
const TW_PARTS := "res://enemies/parts/thornwing_%s.png"
const F_BODY := 0.5
const F_WING := 0.1625   # (= F_BODY x her wing-to-body scale 0.325: a wing flying off on its death is its fight size)
const F_CHUNK := 0.2
const CHUNK_FILL := 0.7

func _load(n: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(TW_SRC % n))
	img.convert(Image.FORMAT_RGBA8)
	return img

func _scaled(img: Image, f: float) -> Image:
	var out: Image = img.duplicate()
	out.resize(maxi(1, roundi(img.get_width() * f)), maxi(1, roundi(img.get_height() * f)), Image.INTERPOLATE_LANCZOS)
	return out

func _crop(img: Image, pad: int = 4) -> Rect2i:
	return img.get_used_rect().grow(pad).intersection(Rect2i(Vector2i.ZERO, img.get_size()))

# light painted on black: its brightness becomes its alpha (the glow is drawn over the body)
func _key_light(img: Image) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m: float = maxf(c.r, maxf(c.g, c.b))
			if m < 0.04:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				img.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, clampf(m * 1.2, 0.0, 1.0)))
	return img

# the wing: a see-through membrane with gold veins; dark grey stays partly clear, the veins and spots solid
func _key_wing(img: Image) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m: float = maxf(c.r, maxf(c.g, c.b))
			var a: float = clampf((m - 0.05) / 0.38, 0.0, 1.0)
			a = pow(a, 0.85)
			if a <= 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				img.set_pixel(x, y, Color(clampf(c.r / maxf(a, 0.3), 0.0, 1.0), clampf(c.g / maxf(a, 0.3), 0.0, 1.0), clampf(c.b / maxf(a, 0.3), 0.0, 1.0), a))
	return img

func _piece(n: String, img: Image, f: float) -> void:
	var r := _crop(img)
	_save(_scaled(img.get_region(r), f), TW_PARTS % n)
	print("  %-8s crop %s  (source px)" % [n, str(r)])

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://enemies/parts/"))
	# the whole: the picture menus show
	var whole := _solid(_load("whole"))
	_save(_fit(_trim(whole, 4), 300), "res://enemies/thornwing.png")
	print("  whole    crop %s" % str(_crop(whole)))
	_piece("body", _solid(_load("body")), F_BODY)
	_piece("claw_l", _solid(_load("claw_l")), F_BODY)
	_piece("claw_r", _solid(_load("claw_r")), F_BODY)
	_piece("glow", _key_light(_load("glow")), F_BODY)
	_piece("wing", _key_wing(_load("wing")), F_WING)
	# the chunks: split the row at the empty columns between the pieces
	var ch := _solid(_load("chunks"))
	var w := ch.get_width()
	var h := ch.get_height()
	var filled := PackedByteArray()
	filled.resize(w)
	for x in w:
		for y in h:
			if ch.get_pixel(x, y).a > 0.1:
				filled[x] = 1
				break
	var cuts: Array = []
	var x0 := -1
	for x in w + 1:
		var on: bool = x < w and filled[x] == 1
		if on and x0 < 0:
			x0 = x
		elif not on and x0 >= 0:
			if x - x0 > 24:   # (a stray speck is no chunk)
				var col := ch.get_region(Rect2i(x0, 0, x - x0, h))
				cuts.append(col.get_region(_crop(col)))
			x0 = -1
	# every chunk on a canvas of ONE height (the tallest chunk fills CHUNK_FILL of it): the fight draws each
	# chunk picture a third of the bug tall (battle.gd _spawn_shards), so this keeps her chunks their sizes
	# against each other, and a long thin Thornwing does not burst into pieces bigger than itself
	var tall := 0
	for img in cuts:
		tall = maxi(tall, (img as Image).get_height())
	var canvas_h: int = roundi(tall / CHUNK_FILL)
	for i in cuts.size():
		var img: Image = cuts[i]
		var cv := Image.create(img.get_width(), canvas_h, false, Image.FORMAT_RGBA8)
		cv.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(0, (canvas_h - img.get_height()) / 2))
		_save(_scaled(cv, F_CHUNK), TW_PARTS % ("chunk_%d" % i))
	print("cut the Thornwing: %d chunk(s)" % cuts.size())
	quit()
