extends SceneTree
# Where each of Luna's PIECES sits on her WHOLE picture: for every piece, the shift (dx, dy, in the
# whole picture's pixels) at which it matches the whole picture best, and how well (mean colour difference
# over the piece's lit pixels, 0..1). A piece cut out of the whole prints shift (0, 0) and a small difference.
# Used for the fight pieces of a skin: when a skin's whole picture is an edit of the hero's normal one,
# the normal pieces' outlines (at these shifts) cut the skin's pieces.
#   PA_WHOLE=res://art_src/heroes/rook/fight/rookfight_whole.webp
#   PA_PIECES=res://art_src/heroes/rook/fight/rookfight_helmet.webp,...   (comma separated)
#   godot --headless --path . --script res://tools/dev/piece_align.gd

const STEP := 4
const REACH := 64

func _initialize() -> void:
	var whole := _img(OS.get_environment("PA_WHOLE"))
	if whole == null:
		print("no PA_WHOLE picture")
		quit(1)
		return
	for p in OS.get_environment("PA_PIECES").split(",", false):
		var piece := _img(p)
		if piece == null:
			print("  %s: MISSING" % p.get_file())
			continue
		var lit: Array[Vector2i] = []
		for y in range(0, piece.get_height(), STEP):
			for x in range(0, piece.get_width(), STEP):
				var c := piece.get_pixel(x, y)
				if c.a > 0.5 and maxf(c.r, maxf(c.g, c.b)) > 0.08:
					lit.append(Vector2i(x, y))
		if lit.is_empty():
			print("  %s: empty picture" % p.get_file())
			continue
		var best := INF
		var best_d := Vector2i.ZERO
		var at0 := 0.0
		for dy in range(-REACH, REACH + 1, 4):
			for dx in range(-REACH, REACH + 1, 4):
				var e := _err(piece, whole, lit, Vector2i(dx, dy))
				if dx == 0 and dy == 0:
					at0 = e
				if e < best:
					best = e
					best_d = Vector2i(dx, dy)
		print("  %s (%dx%d): best shift (%d, %d)  diff there %.3f  at (0,0) %.3f" % [p.get_file(), piece.get_width(), piece.get_height(), best_d.x, best_d.y, best, at0])
	quit()

func _err(piece: Image, whole: Image, lit: Array[Vector2i], d: Vector2i) -> float:
	var sum := 0.0
	var n := 0
	for i in range(0, lit.size(), 3):
		var q: Vector2i = lit[i] + d
		if q.x < 0 or q.y < 0 or q.x >= whole.get_width() or q.y >= whole.get_height():
			sum += 1.0
			n += 1
			continue
		var a := piece.get_pixelv(lit[i])
		var b := whole.get_pixelv(q)
		sum += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
		n += 1
	return sum / maxf(n, 1)

func _img(path: String) -> Image:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img
