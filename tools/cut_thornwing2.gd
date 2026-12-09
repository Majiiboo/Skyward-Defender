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
# Run: godot --headless --path . --script res://tools/cut_thornwing2.gd   (then --import)

const SRC2 := "res://art_src/thornwing2/"
const SPINE_W := 44       # the spine's width in the file (the fight draws it about 13 wide)
const MIST_SIZE := Vector2i(512, 256)
const MIST_END := 0.12    # the mist fades to nothing over this much of its width at either end
const MIST_EDGE := 0.06   # ... and over this much of its height at the top and the bottom
const CAP_H := 150        # the cap's height in the file (the fight draws it about half that)
const CAP_END := 0.16     # the cap's vines fade in over this much of its width at the left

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
	quit()
