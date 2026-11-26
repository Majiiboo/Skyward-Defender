extends "res://tools/cut_plasma.gd"
# Cuts Luna's SENTINEL WORLD family (art_src/sentinel, LUNA-BRIEF-sentinel-family.md: white armour,
# matt black joints, one red eye, planet 6) into game pictures, keyed off black:
#   enemies/sentinel/<id>_whole.png + its pieces, every piece of one machine at the SAME scale as
#       its whole picture; PRINTS where each piece sits on the whole (the centre of its box as
#       shares of the whole's box): those numbers go into EnemyRig.MACHINES.
#   enemies/parts/<id>_chunk_0..5.png   the six death pieces
# WHITE machines with BLACK parts on a black background: the background is keyed from the border
# inward (cut_scrap _solid), so black that is closed in by white stays whole. Black that TOUCHES
# the outside is only kept when it is lighter than the key's threshold. Her background is pure
# black (0-4 of 255) and her matt black is charcoal (about 45-70), so the default threshold (31)
# keeps it; the black frame pieces in the chunk rows are darker (17-45) and are keyed with a lower
# threshold (CHUNK_LO / CHUNK_SPAN) so they stay solid. Nothing is repainted.
# The Lancet's flame is light: its brightness becomes its alpha.
# NOT CUT (the renders cannot be used as pieces, see the report of 2026-11-26):
#   overseer_body has two black boxes punched in the disc and still carries both arms; overseer_arm_l
#       / _r are the contents of those boxes, not arms: the whole picture is used, the open bay laid over
#   prime_ring is the hull's six-sided frame with the nose, not a round ring: it cannot be turned;
#       prime_body has lost most of its hull: the whole picture is used, the open core laid over
#       (its two arm pictures are good: they are cut for the pieces that fly off when it dies)
# Run: godot --headless --path . --script res://tools/cut_sentinel.gd   (then --import)
# SENT_ALL=1 also cuts the unused pieces into user scratch (SENT_OUT) to look at them.

const SRC6 := "res://art_src/sentinel/"
const SENTINELS := {
	"probe":    {"px": 256, "pieces": ["body", "wing"]},
	"bulwark":  {"px": 256, "pieces": ["body", "plate_l", "plate_r"]},
	"gunner":   {"px": 256, "pieces": ["body", "cell_full", "cell_empty"]},
	"lancet":   {"px": 256, "pieces": ["body", "flame"]},
	"nanite":   {"px": 128, "pieces": []},
	"overseer": {"px": 400, "pieces": ["bay_open"], "unused": ["body", "arm_l", "arm_r"]},
	"prime":    {"px": 480, "pieces": ["core_open", "arm_l", "arm_r"], "unused": ["body", "ring"]},
}
const SENTINEL_CHUNKS := ["probe", "bulwark", "gunner", "lancet", "overseer", "prime"]
const CHUNK_LO := 6.0
const CHUNK_SPAN := 12.0

func _initialize() -> void:
	var all := OS.get_environment("SENT_ALL") == "1"
	var out := "res://enemies/sentinel/"
	if all:
		out = OS.get_environment("SENT_OUT") + "/"
	for d in ["enemies/sentinel", "enemies/parts"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + d))
	for id in SENTINELS:
		var spec: Dictionary = SENTINELS[id]
		var wk := _keyed4(SRC6 + "%s_whole.webp" % id, false)
		var wb := wk.get_used_rect()
		var s := float(spec.px) / maxi(wb.size.x, wb.size.y)
		_save6(_scaled(wk.get_region(wb), s), out + "%s_whole.png" % id)
		print("  %s whole box %s of %s  scale %.3f  -> %s" % [id, str(wb), str(wk.get_size()), s, str(Vector2(wb.size) * s)])
		var list: Array = spec.pieces.duplicate()
		if all:
			list.append_array(spec.get("unused", []))
		for p in list:
			var pk := _keyed4(SRC6 + "%s_%s.webp" % [id, p], p == "flame")
			var pb := pk.get_used_rect()
			var cs := float(wk.get_width()) / float(pk.get_width())
			_save6(_scaled(pk.get_region(pb), s * cs), out + "%s_%s.png" % [id, p])
			var c := (Vector2(pb.position) + Vector2(pb.size) * 0.5) * cs
			print("  %s_%s centre on the whole: (%.3f, %.3f)   box share (%.3f, %.3f)   box %s" % [id, p,
				(c.x - wb.position.x) / wb.size.x, (c.y - wb.position.y) / wb.size.y, pb.size.x * cs / wb.size.x, pb.size.y * cs / wb.size.y, str(pb)])
	if not all:
		for id in SENTINEL_CHUNKS:
			_chunks6(id)
	quit()

func _save6(img: Image, path: String) -> void:
	if path.begins_with("res://"):
		_save(img, path)
	else:
		img.save_png(path)

# the chunk row: six pieces side by side. The rows hold matt black frame pieces that are almost as
# dark as the background, so the key is taken low (anything above CHUNK_LO is the piece); the last
# piece of every row is a spark of red light: its brightness becomes its alpha.
func _chunks6(id: String) -> void:
	var src := _img(SRC6 + "%s_chunks.webp" % id)
	var m := 12
	for r in [Rect2i(0, 0, src.get_width(), m), Rect2i(0, src.get_height() - m, src.get_width(), m), Rect2i(0, 0, m, src.get_height()), Rect2i(src.get_width() - m, 0, m, src.get_height())]:
		src.fill_rect(r, Color(0, 0, 0, 1))
	var keyed := _solid(src, CHUNK_LO, CHUNK_SPAN)
	var w := keyed.get_width()
	var h := keyed.get_height()
	var has := PackedByteArray()
	has.resize(w)
	for x in w:
		var n := 0
		for y in h:
			if keyed.get_pixel(x, y).a > 0.5:
				n += 1
		has[x] = 1 if n >= 2 else 0
	var runs: Array = []
	var x := 0
	while x < w:
		if has[x] == 1:
			var x0 := x
			var gap := 0
			while x < w and gap < 14:
				gap = 0 if has[x] == 1 else gap + 1
				x += 1
			runs.append([x0, x - gap])
		else:
			x += 1
	runs.sort_custom(func(a, c): return (a[1] - a[0]) > (c[1] - c[0]))
	runs = runs.slice(0, 6)
	runs.sort_custom(func(a, c): return a[0] < c[0])
	for i in runs.size():
		var r: Array = runs[i]
		var cell := Rect2i(r[0], 0, r[1] - r[0], h)
		var piece: Image
		if i == runs.size() - 1:
			piece = _light6(src.get_region(cell))
			piece = piece.get_region(piece.get_used_rect())
		else:
			piece = _biggest(keyed.get_region(cell))
			piece = _trim(piece)
			if i == 4:
				_punch(piece)   # the white ring: the black seen through its hole is background too
		_save(_fit(piece, 96), "res://enemies/parts/%s_chunk_%d.png" % [id, i])
	print("%s chunks: %d pieces  %s" % [id, runs.size(), str(runs)])

# brightness -> alpha (a picture that is only light)
func _light6(img: Image) -> Image:
	var d := img.get_data()
	for i in img.get_width() * img.get_height():
		var mx: int = maxi(maxi(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		if mx < 16:
			d[i * 4 + 3] = 0
			continue
		var k := 255.0 / float(mx)
		d[i * 4] = mini(255, int(d[i * 4] * k))
		d[i * 4 + 1] = mini(255, int(d[i * 4 + 1] * k))
		d[i * 4 + 2] = mini(255, int(d[i * 4 + 2] * k))
		d[i * 4 + 3] = clampi(int((mx - 16) * 1.25), 0, 255)
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)

# keeps the islands of a keyed cell that are at least 3% of its biggest one (drops loose specks)
func _biggest(k2: Image) -> Image:
	var w := k2.get_width()
	var h := k2.get_height()
	var d2 := k2.get_data()
	var label := PackedInt32Array()
	label.resize(w * h)
	var sizes: Array = [0]
	var stack := PackedInt32Array()
	for start in w * h:
		if d2[start * 4 + 3] == 0 or label[start] != 0:
			continue
		var id := sizes.size()
		var n := 0
		stack.clear()
		stack.append(start)
		label[start] = id
		while not stack.is_empty():
			var p: int = stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			n += 1
			var x := p % w
			for q in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w, p + w]:
				if q >= 0 and q < w * h and label[q] == 0 and d2[q * 4 + 3] != 0:
					label[q] = id
					stack.append(q)
		sizes.append(n)
	var big: int = sizes.max()
	for i in w * h:
		if label[i] != 0 and sizes[label[i]] < big * 0.03:
			d2[i * 4 + 3] = 0
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d2)
