extends SceneTree
# Checks Luna's bottom-bar icon pieces (art_src/nav4) against each whole picture: for every piece, the shift
# (dx, dy, in 1024 pixels) where it matches the whole picture best, and how well (mean colour difference over
# the piece's lit pixels, 0..1). A well-made piece prints shift (0, 0) and a small difference.
# Run: godot --headless --path . --script res://tools/dev/nav4_align.gd

const SRCN := "res://art_src/nav4/"
const SETS := {
	"store": ["_body", "_lid", "_gem"],
	"heroes": ["_helmet", "_visor"],
	"battle": ["_left", "_right", "_target"],
	"modes": ["_planet", "_ring_back", "_ring_front"],
	"quests": ["_scroll", "_medal", "_ribbon"],
}
const STEP := 4          # sample every 4th pixel (fast enough, still exact to a few pixels)
const REACH := 48        # search shifts up to this far

func _initialize() -> void:
	for icon in SETS:
		var whole := _img(SRCN + "nav4_%s.png" % icon)
		if whole == null:
			print(icon, ": no whole picture")
			continue
		for suf in SETS[icon]:
			var piece := _img(SRCN + "nav4_%s%s.png" % [icon, suf])
			if piece == null:
				print("  ", icon, suf, ": MISSING")
				continue
			var lit: Array[Vector2i] = []
			for y in range(0, piece.get_height(), STEP):
				for x in range(0, piece.get_width(), STEP):
					var c := piece.get_pixel(x, y)
					if maxf(c.r, maxf(c.g, c.b)) > 0.12:
						lit.append(Vector2i(x, y))
			if lit.is_empty():
				print("  ", icon, suf, ": empty picture")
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
			var verdict := "OK" if best_d.length() <= 4.0 and at0 < 0.12 else "CHECK"
			print("  %s%s: best shift (%d, %d)  diff there %.3f  diff at (0,0) %.3f  lit px %d   %s" % [icon, suf, best_d.x, best_d.y, best, at0, lit.size(), verdict])
	quit()

func _err(piece: Image, whole: Image, lit: Array[Vector2i], d: Vector2i) -> float:
	var sum := 0.0
	var n := 0
	var w := whole.get_width()
	var h := whole.get_height()
	for i in range(0, lit.size(), 3):
		var p: Vector2i = lit[i]
		var q := p + d
		if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h:
			sum += 1.0
			n += 1
			continue
		var a := piece.get_pixelv(p)
		var b := whole.get_pixelv(q)
		sum += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
		n += 1
	return sum / maxf(n, 1)

func _img(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img
