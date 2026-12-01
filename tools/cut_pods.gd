extends "res://tools/cut_ui_art.gd"
# Luna's SUPPLY PODS and KEYCARDS (LUNA-BRIEF-supply-pods.md, delivered 2026-11-28): they take the place
# of the chests and keys, which looked like treasure from a castle (Rudy). art_src/pods/ ->
#   icons/pod_<t>_base / _left / _right .png   the pod in pieces, ALL cut with one box per tier so they
#                                              stack: HomeProp slides the two shell halves apart
#   icons/pod_<t>_burst.png                    the light alone (brightness becomes alpha), same box
#   icons/chest2_<t>_closed.png                the sealed pod (the Store tile, the supply drop in a fight)
#   icons/chest2_<t>_open.png                  the pod standing open (pieces put together here)
#   icons/ic_chest_<t>.png                     the small icon;  icons/chest_closed / chest_open.png = Home
#   icons/mat_key_u / mat_key_e / key_l / ic_key .png   the keycards
# The old file names are kept on purpose: every page picks the new pictures up with no code change.
#   godot --headless --path . --script res://tools/cut_pods.gd     (then --import)
# 2026-12-02: these DOME pods are no longer shown. The keycard pods (tools/cut_pods2.gd) took over, and that
# script now writes chest2_<t>_closed / _open and chest_closed / chest_open. If you run THIS script again, run
# cut_pods2.gd after it, or the old domes come back on the Store and Home. PODS_CARDS_ONLY=1 cuts the keycards only.
const SRC_P := "res://art_src/pods/"
const OPEN_SLIDE := 0.2   # how far each half stands out in the "open" picture, as a share of the box width

func _im(n: String) -> Image:
	var im := Image.load_from_file(ProjectSettings.globalize_path(SRC_P + n + ".webp"))
	im.convert(Image.FORMAT_RGBA8)
	return im

# light on black, kept where it is on the canvas: brightness becomes alpha, the colour stays
func _glow(im: Image) -> Image:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			im.set_pixel(x, y, Color(0, 0, 0, 0) if m <= 0.04 else Color(c.r / m, c.g / m, c.b / m, clampf((m - 0.04) / 0.96, 0.0, 1.0)))
	return im

# centred on a square, so an icon is never stretched
func _sq(im: Image) -> Image:
	var s := maxi(im.get_width(), im.get_height())
	var out := Image.create(s, s, false, Image.FORMAT_RGBA8)
	out.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((s - im.get_width()) / 2, (s - im.get_height()) / 2))
	return out

# a region that may reach past the canvas (the rest stays clear)
func _cut(im: Image, r: Rect2i) -> Image:
	var out := Image.create(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var src := r.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	out.blit_rect(im, src, src.position - r.position)
	return out

func _initialize() -> void:
	# PODS_CARDS_ONLY=1: cut the keycards alone (the pod pieces are left as they are)
	for t in ([] if OS.get_environment("PODS_CARDS_ONLY") == "1" else ["u", "e", "l"]):
		var lo := 5.0 if t == "l" else 9.0   # the Legendary shell is black on black: a lower cut keeps it
		var pcs := {}
		for p in ["whole", "base", "left", "right"]:
			pcs[p] = _solid(_im("pod_%s_%s" % [t, p]), lo, 16.0)
		var burst := _glow(_im("pod_%s_burst" % t))
		var box := Rect2i()
		for p in pcs:
			var u: Rect2i = pcs[p].get_used_rect()
			box = u if box.size == Vector2i.ZERO else box.merge(u)
		var bu: Rect2i = burst.get_used_rect()
		print("pod %s: pieces box %s, burst painted at %s" % [t, box, bu])
		# one frame for all, CENTRED on the pod itself (so the game can place it by its middle)
		var pc: Vector2i = box.get_center()
		var all := box.merge(bu).grow(4)
		var hw: int = maxi(pc.x - all.position.x, all.end.x - pc.x)
		var hh: int = maxi(pc.y - all.position.y, all.end.y - pc.y)
		print("   frame %dx%d round the pod; the pod is %.3f of its width" % [hw * 2, hh * 2, float(box.size.x) / (hw * 2)])
		box = Rect2i(pc.x - hw, pc.y - hh, hw * 2, hh * 2)
		# where the glowing core sits in the frame (HomeProp.CORE: the flare and the items come from there)
		var bcut := _cut(pcs.base, box)
		var sum := Vector2.ZERO
		var cnt := 0
		for y in bcut.get_height():
			for x in bcut.get_width():
				var c := bcut.get_pixel(x, y)
				if c.a > 0.5 and c.get_luminance() > 0.72:
					sum += Vector2(x, y)
					cnt += 1
		var core := sum / maxf(cnt, 1.0)
		var core_r := sqrt(float(cnt) / PI)
		print("   core at %.3f, %.3f of the frame, radius %.3f of its width" % [core.x / box.size.x, core.y / box.size.y, core_r / box.size.x])
		if t == "l":
			# THE LEGENDARY RINGS (2026-11-30): its base is painted with two gold rings round the core, and
			# the keyed picture filled them with black discs. The closed halves carry their own ring stubs,
			# so both showed at once and the rings read doubled. The rings leave the base here and become a
			# picture of light alone (pod_l_rings.png); HomeProp brings them in only as the pod opens.
			var rings := Image.create(box.size.x, box.size.y, false, Image.FORMAT_RGBA8)
			var src: Image = _cut(_im("pod_l_base"), box)   # the raw painting: black is black
			for y in bcut.get_height():
				for x in bcut.get_width():
					var w: float = box.size.x   # by eye on the painting: the orb, the bowl it sits in, the stand
					var orb := Vector2(0.498 * w, 0.636 * box.size.y)
					var keep: bool = y > 0.772 * box.size.y \
						or (absf(x - orb.x) < 0.175 * w and y > orb.y + 0.013 * w) \
						or Vector2(x, y).distance_to(orb) < 0.112 * w
					if not keep:
						rings.set_pixel(x, y, src.get_pixel(x, y))
						bcut.set_pixel(x, y, Color(0, 0, 0, 0))
			_save(_glow(rings), "res://icons/pod_l_rings.png")
		_save(bcut, "res://icons/pod_%s_base.png" % t)
		for p in ["left", "right"]:
			_save(_cut(pcs[p], box), "res://icons/pod_%s_%s.png" % [t, p])
		_save(_cut(burst, box), "res://icons/pod_%s_burst.png" % t)
		_save(_fit(_sq(_trim(pcs.whole, 2)), 256), "res://icons/chest2_%s_closed.png" % t)
		_save(_fit(_sq(_trim(pcs.whole, 2)), 96), "res://icons/ic_chest_%s.png" % t)
		# the open pod: the base, the halves stood apart
		var sl := roundi(box.size.x * OPEN_SLIDE)
		var op := Image.create(box.size.x + sl * 2, box.size.y, false, Image.FORMAT_RGBA8)
		var one := Rect2i(Vector2i.ZERO, box.size)
		op.blend_rect(_cut(pcs.base, box), one, Vector2i(sl, 0))
		op.blend_rect(_cut(pcs.left, box), one, Vector2i(0, 0))
		op.blend_rect(_cut(pcs.right, box), one, Vector2i(sl * 2, 0))
		_save(_fit(_sq(_trim(op, 2)), 256), "res://icons/chest2_%s_open.png" % t)
		if t == "u":   # the Home chest button
			_save(_fit(_sq(_trim(pcs.whole, 2)), 256), "res://icons/chest_closed.png")
			_save(_fit(_sq(_trim(op, 2)), 256), "res://icons/chest_open.png")
	for k in ["u", "e", "l"]:
		var card := _fit(_sq(_trim(_solid(_im("keycard_" + k), 9.0, 16.0), 2)), 96)
		_save(card, ("res://icons/mat_key_%s.png" % k) if k != "l" else "res://icons/key_l.png")
		if k == "u":
			_save(card, "res://icons/ic_key.png")
		# the card LARGE and uncropped to a square, for the unlock beat of a pod opening (ChestReveal: it flies into the slot)
		_save(_trim(_solid(_im("keycard_" + k), 9.0, 16.0), 2), "res://icons/keycard_%s.png" % k)
	quit()
