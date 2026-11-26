extends "res://tools/cut_crystal.gd"
# Cuts Luna's PLASMA STORM family (art_src/plasma, LUNA-BRIEF-plasma-family.md: dark blue
# storm-glass and yellow-white lightning, planet 5) into game pictures, keyed off black:
#   enemies/plasma/<id>_whole.png + its pieces, every piece of one creature at the SAME scale as
#       its whole picture; PRINTS where each piece sits on the whole (the centre of its box as
#       shares of the whole's box): those numbers go into EnemyRig.MACHINES.
#   enemies/parts/<id>_chunk_0..5.png   the six death pieces
# The bodies are DARK glass on black: they are keyed from the border inward (cut_scrap _solid), so
# the dark insides stay whole behind the pale rim line. The Flash's trail is light: its brightness
# becomes its alpha.
# Run: godot --headless --path . --script res://tools/cut_plasma.gd   (then --import)

const SRC5 := "res://art_src/plasma/"
const PLASMAS := {
	"mote":       {"px": 256, "pieces": ["body", "fin"]},
	"nimbus":     {"px": 256, "pieces": ["body", "shell_l", "shell_r"]},
	"arcer":      {"px": 256, "pieces": ["body", "sac_full", "sac_empty"]},
	"flash":      {"px": 256, "pieces": ["body", "trail"]},
	"static":     {"px": 128, "pieces": []},
	"tempest":    {"px": 400, "pieces": ["body", "plate", "eye_open"]},
	"stormheart": {"px": 480, "pieces": ["body", "arm_l", "arm_r", "cage_open"]},
}
const PLASMA_CHUNKS := ["mote", "nimbus", "arcer", "flash", "tempest", "stormheart"]

func _initialize() -> void:
	for d in ["enemies/plasma", "enemies/parts"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + d))
	for id in PLASMAS:
		var spec: Dictionary = PLASMAS[id]
		if not FileAccess.file_exists(SRC5 + "%s_whole.webp" % id):
			print("%s_whole: missing" % id)
			continue
		var wk := _keyed4(SRC5 + "%s_whole.webp" % id, false)
		var wb := wk.get_used_rect()
		var s := float(spec.px) / maxi(wb.size.x, wb.size.y)
		_save(_scaled(wk.get_region(wb), s), "res://enemies/plasma/%s_whole.png" % id)
		print("  %s whole box %s of %s  scale %.3f  -> %s" % [id, str(wb), str(wk.get_size()), s, str(Vector2(wb.size) * s)])
		for p in spec.pieces:
			var path := SRC5 + "%s_%s.webp" % [id, p]
			if not FileAccess.file_exists(path):
				print("%s_%s: missing" % [id, p])
				continue
			var pk := _keyed4(path, p == "trail")
			var pb := pk.get_used_rect()
			var cs := float(wk.get_width()) / float(pk.get_width())
			_save(_scaled(pk.get_region(pb), s * cs), "res://enemies/plasma/%s_%s.png" % [id, p])
			var c := (Vector2(pb.position) + Vector2(pb.size) * 0.5) * cs
			print("  %s_%s centre on the whole: (%.3f, %.3f)   box share (%.3f, %.3f)   box %s" % [id, p,
				(c.x - wb.position.x) / wb.size.x, (c.y - wb.position.y) / wb.size.y, pb.size.x * cs / wb.size.x, pb.size.y * cs / wb.size.y, str(pb)])
	for id in PLASMA_CHUNKS:
		_chunks5(id)
	quit()

# the chunk sheet (cut_scrap _chunks, reading from art_src/plasma). The Nimbus row came with a thin
# pale frame line round the whole picture: a margin of every row is blanked first, so a frame is
# never taken for a piece.
func _chunks5(id: String) -> void:
	var path := SRC5 + "%s_chunks.webp" % id
	if not FileAccess.file_exists(path):
		print("%s chunks: missing" % id)
		return
	var src := _img(path)
	var m := 12
	for r in [Rect2i(0, 0, src.get_width(), m), Rect2i(0, src.get_height() - m, src.get_width(), m), Rect2i(0, 0, m, src.get_height()), Rect2i(src.get_width() - m, 0, m, src.get_height())]:
		src.fill_rect(r, Color(0, 0, 0, 1))
	var keyed := _solid(src)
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
		var piece := _trim(keyed.get_region(Rect2i(r[0], 0, r[1] - r[0], h)))
		if RING_CHUNKS.has(id) and int(RING_CHUNKS[id]) == i:
			_punch(piece)
		_save(_fit(piece, 96), "res://enemies/parts/%s_chunk_%d.png" % [id, i])
	print("%s chunks: %d pieces" % [id, runs.size()])

# a chunk that is a ring (the Tempest's hub): the black seen through its hole is background too, but
# the border flood cannot reach it. The pure black joined to the picture's centre is cleared.
const RING_CHUNKS := {"tempest": 1}

func _punch(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array = [(h / 2) * w + w / 2]
	var n := 0
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if seen[p] == 1:
			continue
		seen[p] = 1
		var x := p % w
		var y := p / w
		var c := img.get_pixel(x, y)
		if maxf(c.r, maxf(c.g, c.b)) > 0.05:
			continue
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		n += 1
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if y > 0: stack.append(p - w)
		if y < h - 1: stack.append(p + w)
	print("  ring hole cleared: %d px" % n)
