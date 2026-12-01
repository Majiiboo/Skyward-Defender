extends "res://tools/cut_ui_art.gd"
# Luna's KEYCARD PODS (LUNA-BRIEF-keycard-pod-set.md, delivered 2026-12-02): a dark armoured vault with two
# doors, an orb in a socket across the seam, four corner bolts, and the card slot in the foot. They take the
# place of the dome pods (icons/pod_<t>_*, kept in the repo, unused). art_src/pods/pod2_<t>_* ->
#   icons/pod2_<t>_frame / _door_l / _door_r .png   ALL THREE TIERS cut with ONE box, so the pieces stack and the
#                                                   pods keep their painted sizes (Uncommon small, Legendary big)
#   icons/pod2_<t>_orb.png     the LIT orb alone, a tight square (the ball fills ORB_FILL of it)
#   icons/pod2_<t>_glass.png   the SLEEPING orb IN ITS SOCKET: a disc cut out of her whole picture (the glass, the
#                              socket ring round it). It lies over the closed doors, see WHAT DID NOT FIT, 2.
#   icons/chest2_<t>_closed.png / chest2_<t>_open.png   the closed and the open pod as ONE picture (Store tiles,
#                              sheets, card backs, the star chests, the supply drop in a fight): same box, so
#                              the sizes stay in step. The old names are kept: every page picks them up.
#   icons/chest_closed.png / chest_open.png            the Home and Quests pod (the Uncommon one, cropped close)
# It also PRINTS the rows of HomeProp.SLOT2 (where the slot, the light, the orb and the bolts are, as shares
# of the box), to paste into home_prop.gd, and with PODS2_CHECK=<folder> saves, per tier, the pieces put
# together beside her whole picture and their difference, to see that they rebuild it.
#   godot --headless --path . --script res://tools/cut_pods2.gd     (then --import)
# Nothing is painted here: black becomes clear, pieces are cropped and laid on each other.
# WHAT DID NOT FIT in the first delivery, and what this script does about it (REVIEW-pods.md has the repaint list):
#  1. pod2_<t>_bolt is not a bolt alone but a round patch of the top-left corner (frame metal and part of the
#     bolt), and the frame has a black round patch in each corner where it was taken out. Mirrored into the
#     other corners the patch does not line up. So NO bolt picture is cut: the four black patches of the frame
#     are filled back in from her whole picture, and the bolts stay where they are (the game only glints them).
#  2. The doors' round cut-out sits about 28 px higher than the socket on the whole picture and has the socket
#     ring on its lower half only. So the socket (ring and glass) is cut out of the WHOLE picture as one disc and
#     laid over the closed doors; it goes as the doors part.
#  3. The Legendary frame is black armour on black: keyed by itself it loses pieces. Every frame takes its
#     outline from the whole picture of its tier, and outside the doors it is the whole picture itself; only
#     what shows between and behind the doors (the rails' inner edge, the chamber) is her frame painting.
const SRC_P := "res://art_src/pods/"
const ORB_FILL := 0.8
const CLEAN := true   # use the second delivery's clean pieces (*_v2) where they exist: real bolts that pull back
const DOOR := 0.3   # how far each door stands out in the "open" picture, as a share of the box width (HomeProp.SLOT2 "door")
# MEASURED BY EYE on her whole pictures (1024 canvas, pixels): the socket's glass (middle x, y, radius) and the
# dark opening of the card slot (middle x, y, width); "socket" = the radius of the disc that takes the whole
# socket and covers the doors' cut-out. Everything else is found by the script.
const EYE := {
	"u": {"glass": Vector3(512, 504, 52), "socket": 80.0, "patch": 32.0, "slot": Vector3(513, 776, 163)},
	"e": {"glass": Vector3(511, 503, 64), "socket": 97.0, "patch": 34.0, "slot": Vector3(517, 821, 193)},
	"l": {"glass": Vector3(511, 501, 62), "socket": 112.0, "patch": 42.0, "slot": Vector3(510, 854, 218)},
}

func _im(n: String) -> Image:
	var im := Image.load_from_file(ProjectSettings.globalize_path(SRC_P + n + ".webp"))
	im.convert(Image.FORMAT_RGBA8)
	return im

func _cut(im: Image, r: Rect2i) -> Image:
	var out := Image.create(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var src := r.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	out.blit_rect(im, src, src.position - r.position)
	return out

func _sq(im: Image) -> Image:
	var s := maxi(im.get_width(), im.get_height())
	var out := Image.create(s, s, false, Image.FORMAT_RGBA8)
	out.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((s - im.get_width()) / 2, (s - im.get_height()) / 2))
	return out

# the middle and the radius of what is solid in a keyed picture
func _blob(im: Image) -> Vector3:
	var sum := Vector2.ZERO
	var cnt := 0
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.5:
				sum += Vector2(x + 0.5, y + 0.5)
				cnt += 1
	var c := sum / maxf(cnt, 1.0)
	return Vector3(c.x, c.y, sqrt(float(cnt) / PI))

# a square of the canvas round a point (it may reach past the canvas)
func _round(im: Image, c: Vector2, half: int) -> Image:
	return _cut(im, Rect2i(roundi(c.x) - half, roundi(c.y) - half, half * 2, half * 2))

# a disc out of a picture, soft at its rim
func _disc(im: Image, c: Vector2, r: float) -> Image:
	var half := ceili(r) + 2
	var out := _round(im, c, half)
	for y in out.get_height():
		for x in out.get_width():
			var d: float = Vector2(x + 0.5 - half, y + 0.5 - half).length()
			var px := out.get_pixel(x, y)
			px.a = clampf(r - d + 0.5, 0.0, 1.0)
			out.set_pixel(x, y, px)
	return out

func _over(dst: Image, src: Image, at: Vector2i, flip: Vector2i = Vector2i.ONE) -> void:
	var s: Image = src.duplicate()
	if flip.x < 0:
		s.flip_x()
	if flip.y < 0:
		s.flip_y()
	dst.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), at)

func _v(p: Vector2) -> String:
	return "Vector2(%.3f, %.3f)" % [p.x, p.y]

func _initialize() -> void:
	var tiers := ["u", "e", "l"]
	var lo := {"u": 7.0, "e": 6.0, "l": 4.0}   # the Legendary armour is black on black: a lower cut keeps it
	var pcs := {}
	var used := {}
	var box := Rect2i()
	for t in tiers:
		pcs[t] = {}
		for p in ["whole", "frame", "door_l", "door_r", "bolt"]:
			# SECOND DELIVERY (2026-11-30 night, LUNA-BRIEF-fixes-pods-icons-heroes.md), files *_v2: the bolt alone, the
			# doors without their bolt clamps and with the socket cut-out in place, the frame with its corners painted
			# dark. With CLEAN on, these are used and the bolts are real pieces that pull back (HomeProp bolt_pull).
			var nm := "pod2_%s_%s" % [t, p]
			if CLEAN and p != "whole" and FileAccess.file_exists(SRC_P + nm + "_v2.webp"):
				nm += "_v2"
			pcs[t][p] = _solid(_im(nm), float(lo[t]), 14.0)
		pcs[t]["orb"] = _solid(_im("pod2_%s_orb" % t), 8.0, 50.0)
		used[t] = (pcs[t].whole as Image).get_used_rect()
		if t == "l":
			# black armour on a black page: the left of its foot is lost in the keying. The pod is the same on both
			# sides, so what is solid on one side is solid on the other (her pixels, only made solid).
			var wl: Image = pcs[t].whole
			var ax: int = (used[t] as Rect2i).position.x + (used[t] as Rect2i).end.x - 1
			for y in wl.get_height():
				for x in range((used[t] as Rect2i).position.x, (used[t] as Rect2i).end.x):
					var c := wl.get_pixel(x, y)
					var m := wl.get_pixel(ax - x, y)
					if m.a > c.a:
						c.a = m.a
						wl.set_pixel(x, y, c)
		box = used[t] if box.size == Vector2i.ZERO else box.merge(used[t])
		print("pod2 %s: the whole pod is painted at %s" % [t, used[t]])
	# ONE box for the three pods, centred on their common middle, a little air round the biggest
	var mid: Vector2i = box.get_center()
	var hw := 0
	var hh := 0
	for t in tiers:
		var u: Rect2i = used[t]
		hw = maxi(hw, maxi(mid.x - u.position.x, u.end.x - mid.x))
		hh = maxi(hh, maxi(mid.y - u.position.y, u.end.y - mid.y))
	box = Rect2i(mid.x - hw - 6, mid.y - hh - 6, hw * 2 + 12, hh * 2 + 12)
	var bs := Vector2(box.size)
	print("ONE BOX for all three: %s  (HomeProp sizes every pod by it)" % box)
	var check := OS.get_environment("PODS2_CHECK")
	for t in tiers:
		var eye: Dictionary = EYE[t]
		var whole: Image = _cut(pcs[t].whole, box)
		# the frame: her painting, with the OUTLINE of the whole picture (so black armour is not lost), and its
		# four black corner patches filled back in from the whole picture
		var raw_f := _im("pod2_%s_frame%s" % [t, "_v2" if CLEAN and FileAccess.file_exists(SRC_P + "pod2_%s_frame_v2.webp" % t) else ""])
		var wh: Image = pcs[t].whole
		var bb := _blob(pcs[t].bolt)
		var pm: Vector2 = Vector2((used[t] as Rect2i).position) + Vector2((used[t] as Rect2i).size) * 0.5
		var b0 := Vector2(bb.x, bb.y)
		var bolts := [b0, Vector2(2.0 * pm.x - b0.x, b0.y), Vector2(b0.x, 2.0 * pm.y - b0.y), Vector2(2.0 * pm.x - b0.x, 2.0 * pm.y - b0.y)]
		# ... and outside the doors (round their box) it IS the whole picture, so no dark rail is lost in the keying
		var doors_at: Rect2i = (pcs[t].door_l as Image).get_used_rect().merge((pcs[t].door_r as Image).get_used_rect())
		var filled := 0
		for y in raw_f.get_height():
			for x in raw_f.get_width():
				var c := raw_f.get_pixel(x, y)
				var w0 := wh.get_pixel(x, y)
				var near := false
				for bp0 in bolts:
					near = near or Vector2(x + 0.5, y + 0.5).distance_to(bp0) < float(eye.patch)
				if (near and not CLEAN) or (not near and not doors_at.has_point(Vector2i(x, y))):
					c = w0
					filled += 1 if near else 0
				elif near and CLEAN:   # under a bolt: her dark corner, never the whole picture (it has the bolt on it)
					c = Color(c.r * 0.6, c.g * 0.6, c.b * 0.6, 1.0)
				c.a = w0.a
				raw_f.set_pixel(x, y, c)
		var frame: Image = _cut(raw_f, box)
		print("   %s: %d pixels of the frame's corner patches filled from the whole picture" % [t, filled])
		var dl: Image = _cut(pcs[t].door_l, box)
		var dr: Image = _cut(pcs[t].door_r, box)
		_save(frame, "res://icons/pod2_%s_frame.png" % t)
		_save(dl, "res://icons/pod2_%s_door_l.png" % t)
		_save(dr, "res://icons/pod2_%s_door_r.png" % t)
		# the lit orb: a tight square round the ball
		var ob := _blob(pcs[t].orb)
		var orb := _round(pcs[t].orb, Vector2(ob.x, ob.y), ceili(ob.z / ORB_FILL))
		_save(orb, "res://icons/pod2_%s_orb.png" % t)
		# the sleeping orb in its socket, out of the whole picture
		var g: Vector3 = eye.glass
		var glass := _disc(pcs[t].whole, Vector2(g.x, g.y), float(eye.socket))
		_save(glass, "res://icons/pod2_%s_glass.png" % t)
		var bhalf := ceili(bb.z) + 3
		var bolt_pic: Image = null
		if CLEAN:   # the bolt as its own picture: a tight square round her bolt (the game mirrors it into the other corners)
			var bu: Rect2i = (pcs[t].bolt as Image).get_used_rect()
			bhalf = ceili(maxf(bu.size.x, bu.size.y) * 0.5) + 2
			b0 = Vector2(bu.get_center())
			bolts = [b0, Vector2(2.0 * pm.x - b0.x, b0.y), Vector2(b0.x, 2.0 * pm.y - b0.y), Vector2(2.0 * pm.x - b0.x, 2.0 * pm.y - b0.y)]
			bolt_pic = _round(pcs[t].bolt, b0, bhalf)
			_save(bolt_pic, "res://icons/pod2_%s_bolt.png" % t)
		# the red lock light, found by its colour on the frame
		var red := Vector2.ZERO
		var rn := 0
		var rx0 := 9999
		var rx1 := 0
		var fr: Image = pcs[t].frame
		for y in range(mid.y, fr.get_height()):
			for x in fr.get_width():
				var c := fr.get_pixel(x, y)
				if c.a > 0.5 and c.r > 0.7 and c.g < 0.4 and c.b < 0.4:
					red += Vector2(x + 0.5, y + 0.5)
					rn += 1
					rx0 = mini(rx0, x)
					rx1 = maxi(rx1, x)
		red /= maxf(rn, 1.0)
		var s: Vector3 = eye.slot
		var o := Vector2(box.position)
		var to_share := func(p: Vector2) -> Vector2:
			return (p - o) / bs
		print("	\"%s\": {\"at\": %s, \"w\": %.3f, \"dir\": Vector2(0, -1), \"depth\": 0.8, \"light\": %s, \"light_r\": %.4f, \"ring\": false," % [
			t, _v(to_share.call(Vector2(s.x, s.y))), s.z / bs.x, _v(to_share.call(red)), maxf(float(rx1 - rx0 + 1) * 0.5, 4.0) / bs.x])
		print("		\"seam\": [[%s, %s]], \"orb\": %s, \"orb_r\": %.4f, \"socket_r\": %.4f, \"orb_grow\": 1.35," % [
			_v(to_share.call(Vector2(s.x, s.y))), _v(to_share.call(Vector2(g.x, g.y))), _v(to_share.call(Vector2(g.x, g.y))), g.z / bs.x, float(eye.socket) / bs.x])
		print("		\"bolts\": [%s, %s, %s, %s], \"bolt_r\": %.4f, \"bolt_pull\": 0.0, \"door\": %.2f}," % [
			_v(to_share.call(bolts[0])), _v(to_share.call(bolts[1])), _v(to_share.call(bolts[2])), _v(to_share.call(bolts[3])), float(bhalf) / bs.x, DOOR])
		print("   (%s: the body is %.3f of the box wide and %.3f of it tall; the lit orb's ball is %.0f px, the glass %.0f px; red light: %d pixels)" % [
			t, float((used[t] as Rect2i).size.x) / bs.x, float((used[t] as Rect2i).size.y) / bs.y, ob.z, g.z, rn])
		# the pieces put together, as the game lays them: frame, doors, the sleeping orb in its socket
		var built: Image = frame.duplicate()
		_over(built, dl, Vector2i.ZERO)
		_over(built, dr, Vector2i.ZERO)
		if bolt_pic != null:
			for bi in 4:
				var bim: Image = bolt_pic.duplicate()
				if bi % 2 == 1:
					bim.flip_x()
				if bi >= 2:
					bim.flip_y()
				_over(built, bim, Vector2i(roundi(Vector2(bolts[bi]).x - o.x) - bhalf, roundi(Vector2(bolts[bi]).y - o.y) - bhalf))
		_over(built, glass, Vector2i(roundi(g.x - o.x) - glass.get_width() / 2, roundi(g.y - o.y) - glass.get_height() / 2))
		if check != "":
			var sheet := Image.create(box.size.x * 3, box.size.y, false, Image.FORMAT_RGBA8)
			sheet.fill(Color(0.12, 0.13, 0.16))
			_over(sheet, built, Vector2i.ZERO)
			_over(sheet, whole, Vector2i(box.size.x, 0))
			var worst := 0.0
			for y in box.size.y:
				for x in box.size.x:
					var a := built.get_pixel(x, y)
					var b := whole.get_pixel(x, y)
					var d: float = maxf(maxf(absf(a.r * a.a - b.r * b.a), absf(a.g * a.a - b.g * b.a)), maxf(absf(a.b * a.a - b.b * b.a), absf(a.a - b.a)))
					worst += d
					sheet.set_pixel(box.size.x * 2 + x, y, Color(d, d, d, 1.0))
			sheet.save_png(check + "/pod2_%s_built_whole_diff.png" % t)
			print("   check: mean difference built / whole %.4f" % (worst / float(box.size.x * box.size.y)))
		# the closed pod as one picture (her whole), the open one (the frame, the doors stood apart)
		_save(_fit(_sq(whole), 256), "res://icons/chest2_%s_closed.png" % t)
		var sl := roundi(box.size.x * DOOR)
		var op := Image.create(box.size.x + sl * 2, box.size.y, false, Image.FORMAT_RGBA8)
		_over(op, frame, Vector2i(sl, 0))
		_over(op, dl, Vector2i(0, 0))
		_over(op, dr, Vector2i(sl * 2, 0))
		_save(_fit(_sq(op), 256), "res://icons/chest2_%s_open.png" % t)
		if t == "u":   # the Home button and the Quests bonus tile: cropped close, so the small pod fills them
			_save(_fit(_sq(_trim(whole, 2)), 256), "res://icons/chest_closed.png")
			_save(_fit(_sq(_trim(op, 2)), 256), "res://icons/chest_open.png")
	quit()
