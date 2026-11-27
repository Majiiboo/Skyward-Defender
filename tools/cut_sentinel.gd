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
# THE TWO BOSSES (Luna redid five pieces on 2026-11-26; her first tries are kept as *_v1_wrong.webp
# and are never read):
#   overseer_body = the disc with the upper tube of each arm; where each shoulder socket was she left a
#       round black hole, and the piece of rim that belongs in it came on the ARM picture (a small
#       crescent above the forearm). The cutter lays that crescent back into its hole on the body
#       (her pixels, at the place she painted them) and cuts the forearm + gripper alone:
#       everything above the band of empty rows between the two (FRAG_GAP) is the crescent.
#   prime_body = hull + closed dome + the charcoal track; prime_ring = the ring of plates, cut to a
#       square round its own centre (RING_C, a circle fitted to its inner edge) so it can turn; thin
#       slivers of hull edge left outside the plates (beyond RING_R) are cropped away.
#   prime_body also has a square cut out at each shoulder (the lower half of the wing, the block under
#       it, a corner of the hull); what belongs there is on prime_arm_l / _r. Each arm picture is split:
#       prime_shield_l / _r = hinge + shield (the biggest island under SHIELD_SPLIT), which the rig
#       swings from the hinge; prime_shoulder_l / _r = the rest, kept only where the body has its hole
#       (+ SHOULDER_LAP), which the rig lays over the body and never moves. The full arm pictures are
#       still cut for the pieces that fly off when it dies.
#   Both body pictures are cut on the WHOLE picture's box, so body and whole are the same size and the
#       rig's anchors (shares of the whole) hold for both.
# Run: godot --headless --path . --script res://tools/cut_sentinel.gd   (then --import)
# SENT_ALL=1 also cuts the unused pieces into user scratch (SENT_OUT) to look at them.

const SRC6 := "res://art_src/sentinel/"
const SENTINELS := {
	"probe":    {"px": 256, "pieces": ["body", "wing"]},
	"bulwark":  {"px": 256, "pieces": ["body", "plate_l", "plate_r"]},
	"gunner":   {"px": 256, "pieces": ["body", "cell_full", "cell_empty"]},
	"lancet":   {"px": 256, "pieces": ["body", "flame"]},
	"nanite":   {"px": 128, "pieces": []},
	"overseer": {"px": 400, "pieces": ["bay_open"]},                 # + body, arm_l, arm_r: _overseer()
	"prime":    {"px": 480, "pieces": ["core_open", "arm_l", "arm_r"]},   # + body, ring, shield_l, shield_r: _prime()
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
		if id == "overseer":
			_overseer(wb, s, out)
		if id == "prime":
			_prime(wb, s, out)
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

# keeps the islands of a keyed cell that are at least 3% of its biggest one (drops loose specks);
# share 1.0 keeps the biggest island alone
func _biggest(k2: Image, share: float = 0.03) -> Image:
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
		if label[i] != 0 and sizes[label[i]] < big * share:
			d2[i * 4 + 3] = 0
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d2)

# ---- the two bosses' redone pieces (2026-11-26) ----
const FRAG_GAP := 12                      # empty rows between the rim crescent and the forearm (there are about 38)
const OVERSEER_ELBOW := {"arm_l": Vector2(303, 788), "arm_r": Vector2(721, 788)}   # the top end of each forearm, on her 1024 picture
const RING_C := Vector2i(512, 460)        # the ring's centre on her picture (circle fitted to its inner edge: 512.2, 460.3)
const RING_R := 241.5                     # her corrected ring (2026-11-27) is a true circle: plates and rim end at 240
const RING_IN := 166.0                    # inside this the ring is empty (its plates begin at about 169)
const RING_HALF := 242                   # the square that is cut round the centre
const SHOULDER_LAP := 5                   # px (on her 1024 picture) the shoulder piece laps over the edge of the hole in the body
const SHIELD_SPLIT := 281                 # on her 512 arm pictures: the shoulder block ends above this row, the black hinge starts under it
const SHIELD_PIVOT := {"arm_l": Vector2(92, 293), "arm_r": Vector2(420, 293)}   # the hinge's axle

# a picture already loaded, keyed like every solid piece (cut_magma _keyed), loose specks dropped
func _keyed_img(img: Image) -> Image:
	var k := _solid(img)
	var d := k.get_data()
	for i in k.get_width() * k.get_height():
		if d[i * 4 + 3] < 20:
			d[i * 4 + 3] = 0
	return _biggest(Image.create_from_data(k.get_width(), k.get_height(), false, Image.FORMAT_RGBA8, d))

func _where(name: String, pb: Rect2i, wb: Rect2i, pivot: Vector2) -> void:
	print("  %s box %s   pivot on the whole: (%.3f, %.3f)   pivot in the piece: (%.3f, %.3f)" % [name, str(pb),
		(pivot.x - wb.position.x) / wb.size.x, (pivot.y - wb.position.y) / wb.size.y,
		(pivot.x - pb.position.x) / pb.size.x, (pivot.y - pb.position.y) / pb.size.y])

func _overseer(wb: Rect2i, s: float, out: String) -> void:
	var body := _img(SRC6 + "overseer_body.webp")
	for n in ["arm_l", "arm_r"]:
		var src := _img(SRC6 + "overseer_%s.webp" % n)
		var k := _keyed_img(src)
		var ub := k.get_used_rect()
		# the first band of empty rows under the top of what is painted: above it is the rim crescent
		var cut_y := -1
		var empty := 0
		for y in range(ub.position.y, ub.end.y):
			var any := false
			for x in range(ub.position.x, ub.end.x):
				if k.get_pixel(x, y).a > 0.0:
					any = true
					break
			empty = 0 if any else empty + 1
			if empty >= FRAG_GAP:
				cut_y = y
				break
		if cut_y < 0:
			push_error("overseer_%s: no gap between the crescent and the forearm" % n)
			continue
		# the crescent goes back into its hole on the body: her pixels, where she painted them
		var moved := 0
		for y in range(maxi(0, ub.position.y - 8), cut_y):
			for x in range(maxi(0, ub.position.x - 8), mini(src.get_width(), ub.end.x + 8)):
				var c := src.get_pixel(x, y)
				if maxf(c.r, maxf(c.g, c.b)) > 0.05:
					body.set_pixel(x, y, c)
					moved += 1
		k.fill_rect(Rect2i(0, 0, k.get_width(), cut_y), Color(0, 0, 0, 0))
		var pb := k.get_used_rect()
		_save6(_scaled(k.get_region(pb), s), out + "overseer_%s.png" % n)
		print("  overseer_%s: crescent rows %d..%d laid into the body (%d px), forearm from row %d" % [n, ub.position.y, cut_y - FRAG_GAP, moved, pb.position.y])
		_where("overseer_" + n, pb, wb, OVERSEER_ELBOW[n])
	_save6(_scaled(_keyed_img(body).get_region(wb), s), out + "overseer_body.png")

func _prime(wb: Rect2i, s: float, out: String) -> void:
	var bodyk := _keyed_img(_img(SRC6 + "prime_body.webp"))
	_save6(_scaled(bodyk.get_region(wb), s), out + "prime_body.png")
	var ring := _keyed_img(_img(SRC6 + "prime_ring.webp"))
	var cropped := 0
	for y in ring.get_height():
		for x in ring.get_width():
			var rc := ring.get_pixel(x, y)
			var rd := Vector2(x - RING_C.x, y - RING_C.y).length()
			if rc.a > 0.0 and rd > RING_R:
				ring.set_pixel(x, y, Color(0, 0, 0, 0))
				cropped += 1
			# her corrected ring (2026-11-27) is a closed circle, so the black seen THROUGH it is closed in
			# and the border key leaves it solid: it would cover the dome and the eye. It is background.
			elif rd < RING_IN or (rd < RING_IN + 10.0 and maxf(rc.r, maxf(rc.g, rc.b)) < 0.06):
				ring.set_pixel(x, y, Color(0, 0, 0, 0))
	var sq := Rect2i(RING_C - Vector2i(RING_HALF, RING_HALF), Vector2i(RING_HALF, RING_HALF) * 2)
	_save6(_scaled(ring.get_region(sq), s), out + "prime_ring.png")
	print("  prime_ring: %d px beyond r %.1f cropped; centre on the whole: (%.3f, %.3f)" % [cropped, RING_R,
		float(RING_C.x - wb.position.x) / wb.size.x, float(RING_C.y - wb.position.y) / wb.size.y])
	for n in ["arm_l", "arm_r"]:
		var k := _keyed4(SRC6 + "prime_%s.webp" % n, false)   # keyed exactly like the arm picture
		var cs := 1024.0 / float(k.get_width())
		# the shield = the biggest island under the split row (hinge + blade); the sliver of hull edge
		# beside it is another island and stays with the shoulder
		var low: Image = k.duplicate()
		low.fill_rect(Rect2i(0, 0, low.get_width(), SHIELD_SPLIT), Color(0, 0, 0, 0))
		low = _biggest(low, 1.0)
		for y in range(SHIELD_SPLIT, k.get_height()):
			for x in k.get_width():
				if low.get_pixel(x, y).a > 0.0:
					k.set_pixel(x, y, Color(0, 0, 0, 0))
		var side := "l" if n == "arm_l" else "r"
		var pb := low.get_used_rect()
		_save6(_scaled(low.get_region(pb), s * cs), out + "prime_shield_%s.png" % side)
		_where("prime_shield_" + side, Rect2i(Vector2i(Vector2(pb.position) * cs), Vector2i(Vector2(pb.size) * cs)), wb, Vector2(SHIELD_PIVOT[n]) * cs)
		# the shoulder: what is left, but only where the body picture has its square hole (and
		# SHOULDER_LAP px round it, to cover the bright line she left along the hole's edge). The rest
		# of the arm picture's hull is on the body already, and its cut edges would show as thin seams.
		var big := _scaled(k, cs)
		var bw := big.get_width()
		var hb0 := big.get_used_rect()
		var keep := PackedByteArray()
		keep.resize(hb0.size.x * hb0.size.y)
		for y in hb0.size.y:
			for x in hb0.size.x:
				var gx := hb0.position.x + x
				var gy := hb0.position.y + y
				if gx < bw and gy < bodyk.get_height() and bodyk.get_pixel(gx, gy).a < 0.5:
					for dy in range(-SHOULDER_LAP, SHOULDER_LAP + 1):
						for dx in range(-SHOULDER_LAP, SHOULDER_LAP + 1):
							var qx := x + dx
							var qy := y + dy
							if qx >= 0 and qy >= 0 and qx < hb0.size.x and qy < hb0.size.y:
								keep[qy * hb0.size.x + qx] = 1
		for y in hb0.size.y:
			for x in hb0.size.x:
				if keep[y * hb0.size.x + x] == 0:
					big.set_pixel(hb0.position.x + x, hb0.position.y + y, Color(0, 0, 0, 0))
		var hb := big.get_used_rect()
		_save6(_scaled(big.get_region(hb), s), out + "prime_shoulder_%s.png" % side)
		_where("prime_shoulder_" + side, hb, wb, Vector2(hb.position) + Vector2(hb.size) * 0.5)
