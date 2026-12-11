extends "res://tools/cut_ui_art.gd"
# Cuts Luna's poison GAS for the Thornwing (10 Dec 2026, decision 10.d; art_src/thornwing_gas, all on plain black)
# into fx/boss/:
#   thorn_gas_front.png      (1024 x 256, the cloud's leading edge, bright rim on its LOWER edge) -> thorn_gas_front.png
#   thorn_gas_puff_1..5.png  (512 x 512 cloud puffs; 3 a tall column, 5 a round burst)           -> thorn_gas_puff_<n>.png
#   thorn_gas_drip_1..3.webp (64 x 128 small drops with a wisp; low-quality display copies)       -> thorn_gas_drip_<n>.png
# Nothing is redrawn. Smoke has no solid part, so the black is keyed to see-through BY BRIGHTNESS alone (no hard
# matte: every pixel's strength is how bright she painted it, and its colour is put back to full so the smoke is
# not darkened twice). Then:
#  - FRONT: scaled to FRONT_SIZE; a soft fade to nothing over FRONT_END of the width at each end, so copies laid
#    (1 - FRONT_END) of a copy apart cross-fade with no seam (battle.gd THORN_GAS_STEP). The script prints where the
#    bright rim sits down the picture (battle.gd THORN_GAS_RIM puts that row on the wall's lower edge).
#    Her cloud runs off the top of the picture, so it thins to nothing toward the top edge over FRONT_TOP of the
#    height: the cloud's upper edge in the fight is her puffs behind it, not a straight cut.
#  - PUFFS: cropped to the square around what is lit (so a puff turns about its own middle), scaled to PUFF_PX;
#    the faintest haze thins to nothing at the square's edges (no straight cut there either).
#  - DRIPS: keyed, cropped to what is lit, kept at their own small size (the fight draws them about 9 wide).
# thorn_vine_strand_veins.png (the darker vine strand for depth) is NOT cut: the gas reads better without vines.
# Run: godot --headless --path . --script res://tools/cut_thorn_gas.gd   (then --import)

const SRC_GAS := "res://art_src/thornwing_gas/"
const FRONT_SIZE := Vector2i(640, 160)   # the fight draws a copy 320 x 80
const FRONT_END := 0.2
const FRONT_TOP := 0.45                  # the front thins to nothing toward its top edge over this much of its height (her cloud runs off the top of the picture: no straight cut)
const PUFF_PX := 192                     # the fight draws a puff 60 to 110 across
const KEY_LO := 4.0                      # this dark or darker: nothing
const KEY_SPAN := 110.0                  # ... this much brighter: solid

# black -> see-through by brightness; the colour brought back up to what it was before the black dimmed it
func _key_gas(img: Image, lo: float, span: float) -> Image:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for i in w * h:
		var mx: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var al: float = clampf((mx - lo) / span, 0.0, 1.0)
		if al > 0.0:
			for c in 3:
				d[i * 4 + c] = int(clampf(d[i * 4 + c] / al, 0.0, 255.0))
		d[i * 4 + 3] = int(al * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# alpha times a ramp: 0 at the left and the right edge, rising to 1 over `k` of the width; and 0 at the top edge,
# rising to 1 over `top` of the height
func _fade_lr(img: Image, k: float, top: float = 0.0) -> void:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for x in w:
		var u: float = (float(x) + 0.5) / w
		var f: float = smoothstep(0.0, k, u) * smoothstep(0.0, k, 1.0 - u)
		for y in h:
			var i := (y * w + x) * 4 + 3
			d[i] = int(d[i] * f * (smoothstep(0.0, top, (float(y) + 0.5) / h) if top > 0.0 else 1.0))
	img.set_data(w, h, false, Image.FORMAT_RGBA8, d)

# alpha times a ramp that reaches nothing at the square's four edges over `k` of its side (the faintest haze does not end in a straight cut)
func _fade_rim(img: Image, k: float) -> void:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for y in h:
		var v: float = (float(y) + 0.5) / h
		for x in w:
			var u: float = (float(x) + 0.5) / w
			var i := (y * w + x) * 4 + 3
			d[i] = int(d[i] * smoothstep(0.0, k, minf(minf(u, 1.0 - u), minf(v, 1.0 - v))))
	img.set_data(w, h, false, Image.FORMAT_RGBA8, d)

func _gas(n: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(SRC_GAS + n))
	img.convert(Image.FORMAT_RGBA8)
	return img

func _initialize() -> void:
	# ---- the front
	var fr := _key_gas(_gas("thorn_gas_front.png"), KEY_LO, KEY_SPAN)
	fr.resize(FRONT_SIZE.x, FRONT_SIZE.y, Image.INTERPOLATE_LANCZOS)
	_fade_lr(fr, FRONT_END, FRONT_TOP)
	var best := 0
	var best_v := 0.0
	var last := 0
	for y in fr.get_height():
		var sum := 0.0
		for x in range(fr.get_width() / 5, fr.get_width() * 4 / 5):
			var c := fr.get_pixel(x, y)
			sum += c.a * (c.r + c.g + c.b)
		if sum > best_v:
			best_v = sum
			best = y
		if sum > float(fr.get_width()) * 0.6 * 0.12:
			last = y
	print("front: the bright rim sits %.3f down the picture; the cloud ends %.3f down" % [(float(best) + 0.5) / fr.get_height(), (float(last) + 1.0) / fr.get_height()])
	_save(fr, "res://fx/boss/thorn_gas_front.png")
	# ---- the puffs
	for n in range(1, 6):
		var pf := _key_gas(_gas("thorn_gas_puff_%d.png" % n), KEY_LO, KEY_SPAN)
		var strong := Image.create_from_data(pf.get_width(), pf.get_height(), false, Image.FORMAT_RGBA8, pf.get_data())
		var sd := strong.get_data()
		for i in pf.get_width() * pf.get_height():   # what is lit: stronger than a faint haze
			sd[i * 4 + 3] = 255 if sd[i * 4 + 3] > 20 else 0
		strong.set_data(pf.get_width(), pf.get_height(), false, Image.FORMAT_RGBA8, sd)
		var u := strong.get_used_rect()
		var c := u.get_center()
		var half: int = mini(maxi(u.size.x, u.size.y) / 2 + 10, mini(mini(c.x, c.y), mini(pf.get_width() - c.x, pf.get_height() - c.y)))
		pf = pf.get_region(Rect2i(c.x - half, c.y - half, half * 2, half * 2))
		pf.resize(PUFF_PX, PUFF_PX, Image.INTERPOLATE_LANCZOS)
		_fade_rim(pf, 0.1)
		print("puff %d: what is lit is %d x %d of 512, cut to a square of %d" % [n, u.size.x, u.size.y, half * 2])
		_save(pf, "res://fx/boss/thorn_gas_puff_%d.png" % n)
	# ---- the drips (small display copies: kept small)
	for n in range(1, 4):
		var dr := _trim(_key_gas(_gas("thorn_gas_drip_%d.webp" % n), 10.0, 90.0), 1)
		_save(dr, "res://fx/boss/thorn_gas_drip_%d.png" % n)
	quit()
