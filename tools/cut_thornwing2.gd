extends "res://tools/cut_ui_art.gd"
# Cuts Luna's three Thornwing paintings of 9 Dec 2026 (art_src/thornwing2) into fx/boss/:
#   thorn_spine_v2.webp   (256 x 640 on black, pointing UP)                 -> thorn_spine.png    the venom spine it fires
#   thorn_mist_v3.png     (1024 x 512 green mist, NOT tileable on purpose)   -> thorn_mist.png     the body of its wall
#   thorn_gap_cap_v2.webp (256 x 256, vines from the LEFT, thorns to the RIGHT) -> thorn_gap_cap.png  the knot at each side of the gap
# Nothing is redrawn: the black is keyed away softly, the picture cropped and scaled, and soft ends are baked in.
#  - SPINE: the glow keyed by brightness; the dark bottle-green core inside the bright outline stays SOLID (it is
#    closed in by the outline, so it is not background). Cropped to what is lit; the fight reads where the point
#    sits from the file's own proportions (battle.gd THORN_SPINE_TIP: this script prints the number).
#  - MIST: keyed by brightness, then a soft fade to nothing over the last MIST_END of the width at the left and the
#    right end (and a short one top and bottom), so copies laid half a tile apart overlap with no seam.
#  - GAP CAP: keyed like the spine (the dark vines stay solid; the two pockets of sky between the vines at the left
#    edge are keyed away); its left end fades out over CAP_END so the vines grow out of the wall's own band; cropped
#    so the thorns' tips are the picture's right edge (the fight puts that edge on the gap's edge).
#  - VINE STRAND (thorn_vine_strand.png, 1024 x 256: three thorned vines, NO mist, hard cut ends -> the vines on top
#    of the wall's mist, fx/boss/thorn_vine_strand.png): the black margins outside the cut ends cropped away (a few
#    px inside the cut, so its hard edge goes too); keyed like the cap (the vines stay solid, the black between them
#    becomes clear so the mist shows through the weave); a soft fade to nothing over STRAND_END of the width at
#    each end, so copies laid (1 - STRAND_END) of a copy apart cross-fade: no seam, no doubled vine ends.
# Run: godot --headless --path . --script res://tools/cut_thornwing2.gd   (then --import)

const SRC2 := "res://art_src/thornwing2/"
const SPINE_W := 44       # the spine's width in the file (the fight draws it about 13 wide)
const MIST_SIZE := Vector2i(512, 256)
const MIST_END := 0.12    # the mist fades to nothing over this much of its width at either end
const MIST_EDGE := 0.06   # ... and over this much of its height at the top and the bottom
const CAP_H := 150        # the cap's height in the file (the fight draws it about half that)
const CAP_END := 0.16     # the cap's vines fade in over this much of its width at the left
const STRAND_H := 160     # the vine strand's height in the file (the fight draws it about a quarter of that)
const STRAND_END := 0.2   # the strand fades to nothing over this much of its width at either end (battle.gd THORN_STRAND_STEP = 1 - this)

func _mx(d: PackedByteArray, i: int) -> float:
	return maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])

# black -> see-through: the glow by brightness (soft), and whatever `solid` holds opaque kept opaque
func _key_soft(img: Image, solid: Image, lo: float, span: float) -> Image:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	var s: PackedByteArray = solid.get_data() if solid != null else PackedByteArray()
	for i in w * h:
		var al: float = clampf((_mx(d, i) - lo) / span, 0.0, 1.0)
		var as_: float = s[i * 4 + 3] / 255.0 if solid != null else 0.0
		if as_ >= al:
			d[i * 4 + 3] = int(as_ * 255.0)
		else:
			for c in 3:
				d[i * 4 + c] = int(clampf(d[i * 4 + c] / maxf(al, 0.01), 0.0, 255.0))
			d[i * 4 + 3] = int(al * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# every pixel's alpha times a ramp: 0 at the left edge rising to 1 over `l` of the width, the same at the right
# over `r`, at the top and the bottom over `tb` of the height
func _fade_ends(img: Image, l: float, r: float, tb: float) -> void:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for y in h:
		var ky := 1.0
		if tb > 0.0:
			ky = smoothstep(0.0, tb, (float(y) + 0.5) / h) * smoothstep(0.0, tb, 1.0 - (float(y) + 0.5) / h)
		for x in w:
			var k := ky
			if l > 0.0:
				k *= smoothstep(0.0, l, (float(x) + 0.5) / w)
			if r > 0.0:
				k *= smoothstep(0.0, r, 1.0 - (float(x) + 0.5) / w)
			var i := (y * w + x) * 4 + 3
			d[i] = int(d[i] * k)
	img.set_data(w, h, false, Image.FORMAT_RGBA8, d)

# The vine strand's solid parts. Her vines have deep shadows that are nearly black, and the sky between the vines
# is black too, so brightness alone cannot tell them apart; what can: the sky is EXACT black (0) almost everywhere,
# a shadow is speckled. Every dark patch (nothing brighter than STRAND_DARK) is sky if it reaches the top or the
# bottom of the picture or if at least STRAND_SKY of it is exact 0 (measured: sky patches 0.77 - 0.97, shadows
# 0.57 at most); thin threads of sky (narrower than about 5 px: shadow speckle that happens to touch the sky) are
# given back to the vine. Everything else is vine: solid, but for its outermost pixel (left to the soft key, so
# the edge stays smooth).
const STRAND_DARK := 14.0
const STRAND_SKY := 0.67
func _strand_solid(img: Image) -> Image:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	var sky := PackedByteArray(); sky.resize(w * h)
	var seen := PackedByteArray(); seen.resize(w * h)
	for s in w * h:
		if seen[s] == 1 or _mx(d, s) > STRAND_DARK:
			continue
		var patch: Array[int] = []
		var st: Array[int] = [s]
		seen[s] = 1
		var zero := 0
		var edge := false
		while not st.is_empty():
			var q: int = st.pop_back()
			patch.append(q)
			if _mx(d, q) == 0.0:
				zero += 1
			var qx := q % w
			if q < w or q >= w * (h - 1):
				edge = true
			for nb in [q - 1 if qx > 0 else -1, q + 1 if qx < w - 1 else -1, q - w, q + w]:
				var n: int = nb
				if n >= 0 and n < w * h and seen[n] == 0 and _mx(d, n) <= STRAND_DARK:
					seen[n] = 1
					st.append(n)
		if edge or (patch.size() >= 40 and float(zero) / patch.size() >= STRAND_SKY):
			for q in patch:
				sky[q] = 1
	var open := _grow(_grow(sky, w, h, 0, 2), w, h, 1, 3)   # threads of sky thinner than about 5 px: not sky
	for i in w * h:
		open[i] = 1 if (open[i] == 1 and sky[i] == 1) else 0
	open = _grow(open, w, h, 1, 1)   # the vine's outermost pixel: the soft key's
	var od := PackedByteArray(); od.resize(w * h * 4)
	for i in w * h:
		od[i * 4 + 3] = 0 if open[i] == 1 else 255
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, od)

# a mask with every `v` pixel spread to its four neighbours, k times (v = 1 grows the mask, v = 0 shrinks it)
func _grow(m: PackedByteArray, w: int, h: int, v: int, k: int) -> PackedByteArray:
	var a := m.duplicate()
	for _i in k:
		var b := a.duplicate()
		for y in h:
			for x in w:
				var i := y * w + x
				if a[i] != v and ((x > 0 and a[i - 1] == v) or (x < w - 1 and a[i + 1] == v) or (y > 0 and a[i - w] == v) or (y < h - 1 and a[i + w] == v)):
					b[i] = v
		a = b
	return a

func _load(n: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(SRC2 + n))
	img.convert(Image.FORMAT_RGBA8)
	return img

func _initialize() -> void:
	# ---- the spine
	var sp := _load("thorn_spine_v2.webp")
	var sp_cut := _trim(_key_soft(sp, _solid(sp.duplicate(), 30.0, 30.0, 2), 6.0, 70.0), 2)
	var f: float = float(SPINE_W) / sp_cut.get_width()
	sp_cut.resize(SPINE_W, maxi(1, roundi(sp_cut.get_height() * f)), Image.INTERPOLATE_LANCZOS)
	var tip := 0
	for y in sp_cut.get_height():
		var lit := false
		for x in sp_cut.get_width():
			if sp_cut.get_pixel(x, y).a > 0.5:
				lit = true
				break
		if lit:
			tip = y
			break
	var core := sp_cut.get_pixel(sp_cut.get_width() / 2, int(sp_cut.get_height() * 0.45))
	print("spine: its point sits %.3f down the picture; the middle of its core: alpha %.2f, colour %s" % [float(tip) / sp_cut.get_height(), core.a, str(core)])
	_save(sp_cut, "res://fx/boss/thorn_spine.png")
	# ---- the mist
	var ms := _key_soft(_load("thorn_mist_v3.png"), null, 5.0, 120.0)
	ms.resize(MIST_SIZE.x, MIST_SIZE.y, Image.INTERPOLATE_LANCZOS)
	_fade_ends(ms, MIST_END, MIST_END, MIST_EDGE)
	_save(ms, "res://fx/boss/thorn_mist.png")
	# ---- the gap cap. A lit strip is laid down the left edge for the keying only, so the vines that leave the
	# picture there are not taken for background from that side; the pockets of pure black the vines close in are
	# keyed away afterwards (the `holes` rule of _solid).
	var cp := _load("thorn_gap_cap_v2.webp")
	var wide := Image.create(cp.get_width() + 4, cp.get_height(), false, Image.FORMAT_RGBA8)
	wide.fill(Color.WHITE)
	wide.blit_rect(cp, Rect2i(Vector2i.ZERO, cp.get_size()), Vector2i(4, 0))
	var sol := _solid(wide, 10.0, 24.0, 2, true, 30).get_region(Rect2i(Vector2i(4, 0), cp.get_size()))
	var cap := _key_soft(cp, sol, 6.0, 70.0)
	_fade_ends(cap, CAP_END, 0.0, 0.0)
	var used := cap.get_used_rect()
	var right := 0   # the thorns' tips: the last column with something solid in it
	for x in range(cap.get_width() - 1, -1, -1):
		var any := false
		for y in cap.get_height():
			if cap.get_pixel(x, y).a > 0.5:
				any = true
				break
		if any:
			right = x
			break
	cap = cap.get_region(Rect2i(0, maxi(used.position.y - 2, 0), right + 1, mini(used.size.y + 4, cap.get_height() - maxi(used.position.y - 2, 0))))
	var fc: float = float(CAP_H) / cap.get_height()
	cap.resize(maxi(1, roundi(cap.get_width() * fc)), CAP_H, Image.INTERPOLATE_LANCZOS)
	_save(cap, "res://fx/boss/thorn_gap_cap.png")
	# ---- the vine strand: the black margins outside the vines' cut ends cropped (4 px inside the cut)
	var vs := _load("thorn_vine_strand.png")
	var vd := vs.get_data()
	var x0 := vs.get_width()
	var x1 := 0
	for y in vs.get_height():
		for x in vs.get_width():
			if _mx(vd, y * vs.get_width() + x) > 40.0:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
	x0 += 4
	x1 -= 4
	vs = vs.get_region(Rect2i(x0, 0, x1 - x0 + 1, vs.get_height()))
	var strand := _key_soft(vs, _strand_solid(vs), 6.0, 70.0)
	var vu := strand.get_used_rect()
	var vy: int = maxi(vu.position.y - 2, 0)
	strand = strand.get_region(Rect2i(0, vy, strand.get_width(), mini(vu.size.y + 4, strand.get_height() - vy)))
	var fs: float = float(STRAND_H) / strand.get_height()
	strand.resize(maxi(1, roundi(strand.get_width() * fs)), STRAND_H, Image.INTERPOLATE_LANCZOS)
	_fade_ends(strand, STRAND_END, STRAND_END, 0.0)
	print("strand: cut from x %d to %d of her picture" % [x0, x1])
	_save(strand, "res://fx/boss/thorn_vine_strand.png")
	quit()
