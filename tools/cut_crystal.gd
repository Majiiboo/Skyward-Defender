extends "res://tools/cut_magma.gd"
# Cuts Luna's CRYSTAL WORLD family (art_src/crystal, LUNA-BRIEF-crystal-family.md: living violet
# crystal with a pink heart, planet 4) into game pictures, keyed off black:
#   enemies/crystal/<id>_whole.png + its pieces, every piece of one creature at the SAME scale as
#       its whole picture; PRINTS where each piece sits on the whole (the centre of its box as
#       shares of the whole's box): those numbers go into EnemyRig.MACHINES.
#   enemies/parts/<id>_chunk_0..5.png   the six death pieces
# A picture that has not been delivered yet is skipped ("missing"): when it arrives, run this
# again and --import, nothing else.
# Run: godot --headless --path . --script res://tools/cut_crystal.gd   (then --import)

const SRC4 := "res://art_src/crystal/"
const CRYSTALS := {
	"sliver":    {"px": 256, "pieces": ["body", "fin"]},
	"geode":     {"px": 256, "pieces": ["body", "shell_l", "shell_r"]},
	"lancer":    {"px": 256, "pieces": ["body", "bud_full", "bud_empty"]},
	"spike":     {"px": 256, "pieces": ["body", "trail"]},
	"shardling": {"px": 128, "pieces": []},
	"refractor": {"px": 400, "pieces": ["body", "ring", "plate", "core_open"]},
	"monolith":  {"px": 480, "pieces": ["body", "arm_l", "arm_r", "core_open"]},
}
const CRYSTAL_CHUNKS := ["sliver", "geode", "lancer", "spike", "refractor", "monolith"]

func _initialize() -> void:
	for d in ["enemies/crystal", "enemies/parts"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + d))
	for id in CRYSTALS:
		var spec: Dictionary = CRYSTALS[id]
		if not FileAccess.file_exists(SRC4 + "%s_whole.webp" % id):
			print("%s_whole: missing" % id)
			continue
		var wk := _keyed4(SRC4 + "%s_whole.webp" % id, false)
		var wb := wk.get_used_rect()
		var s := float(spec.px) / maxi(wb.size.x, wb.size.y)
		_save(_scaled(wk.get_region(wb), s), "res://enemies/crystal/%s_whole.png" % id)
		print("  %s whole box %s of %s  scale %.3f  -> %s" % [id, str(wb), str(wk.get_size()), s, str(Vector2(wb.size) * s)])
		for p in spec.pieces:
			var path := SRC4 + "%s_%s.webp" % [id, p]
			if not FileAccess.file_exists(path):
				print("%s_%s: missing" % [id, p])
				continue
			var pk := _keyed4(path, p == "trail")
			var pb := pk.get_used_rect()
			var cs := float(wk.get_width()) / float(pk.get_width())
			_save(_scaled(pk.get_region(pb), s * cs), "res://enemies/crystal/%s_%s.png" % [id, p])
			var c := (Vector2(pb.position) + Vector2(pb.size) * 0.5) * cs
			print("  %s_%s centre on the whole: (%.3f, %.3f)   box share (%.3f, %.3f)   box %s" % [id, p,
				(c.x - wb.position.x) / wb.size.x, (c.y - wb.position.y) / wb.size.y, pb.size.x * cs / wb.size.x, pb.size.y * cs / wb.size.y, str(pb)])
	for id in CRYSTAL_CHUNKS:
		_chunks4(id)
	quit()

# the chunk sheet (cut_scrap _chunks, reading from art_src/crystal)
func _chunks4(id: String) -> void:
	var path := SRC4 + "%s_chunks.webp" % id
	if not FileAccess.file_exists(path):
		print("%s chunks: missing" % id)
		return
	var keyed := _solid(_img(path))
	var w := keyed.get_width()
	var h := keyed.get_height()
	var has := PackedByteArray()
	has.resize(w)
	for x in w:
		var any := 0
		for y in range(0, h, 2):
			if keyed.get_pixel(x, y).a > 0.08:
				any = 1
				break
		has[x] = any
	var runs: Array = []
	var x := 0
	while x < w:
		if has[x] == 1:
			var x0 := x
			var gap := 0
			while x < w and gap < 10:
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
		var piece := keyed.get_region(Rect2i(r[0], 0, r[1] - r[0], h))
		_save(_fit(_trim(piece), 96), "res://enemies/parts/%s_chunk_%d.png" % [id, i])
	print("%s chunks: %d pieces" % [id, runs.size()])

# one picture keyed for the game. A light picture (the Dagger's trail): brightness becomes alpha,
# so it fades out softly. A solid one: keyed off black, then loose specks far from the creature
# (they would stretch its box and move every anchor) are dropped: any island under 3% of the
# biggest one. The Refractor's six plates are six big islands and all stay.
func _keyed4(path: String, light: bool) -> Image:
	if light:
		var img := _img(path)
		var d := img.get_data()
		for i in img.get_width() * img.get_height():
			var m: int = maxi(maxi(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
			if m < 16:
				d[i * 4 + 3] = 0
				continue
			var k := 255.0 / float(m)
			d[i * 4] = mini(255, int(d[i * 4] * k))
			d[i * 4 + 1] = mini(255, int(d[i * 4 + 1] * k))
			d[i * 4 + 2] = mini(255, int(d[i * 4 + 2] * k))
			d[i * 4 + 3] = clampi(int((m - 16) * 1.25), 0, 255)
		return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	var k2 := _keyed(path, false)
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
