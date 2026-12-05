extends "res://tools/cut_ui_art.gd"
# LUNA'S BEACON ART (HERO-PROGRESSION-PLAN.md section 13, briefs 2 to 4; painted 2026-12-04, 1024 square on black):
#   art_src/beacons/beacon_recruit.png   -> icons/beacon_recruit.png   the beacon, cropped, 256 px (every icon: Beacons.icon)
#                                        -> icons/beacon_closed.png    the same, NOT cropped, 512 px (the opening; same canvas
#                                                                       as beacon_open so chest_reveal.gd can line the two up)
#   art_src/beacons/beacon_open.png      -> icons/beacon_open.png      lid open, the beam up, NOT cropped, 512 px
#   art_src/beacons/beacon_card_back.png -> icons/beacon_card_back.png the card back of a beacon opening, cropped, 256 px
#   art_src/beacons/frame_<rarity>.png   -> icons/hero_frame_<rarity>.png  the roster's rarity frames, cropped, 256 px;
#                                           the black CENTRE is cleared too, so the portrait shows through
# Pictures not painted yet are skipped (frame_legendary: the roster draws a stand-in border; gear.gd _hero_frame).
#   godot --headless --path . --script res://tools/cut_beacons.gd   then   godot --headless --import --path .
# Nothing is painted here: black becomes clear, pictures are cropped and scaled.
const SRC_B := "res://art_src/beacons/"
const RARS := ["common", "uncommon", "rare", "epic", "legendary"]

func _initialize() -> void:
	# THE STELLAR BEACON (Luna, 5 Dec 2026: a gold-trimmed dark tower with a violet star orb): art_src/beacons/stellar_beacon.png
	# -> icons/stellar_beacon.png, cropped, 256 px, exactly as the Recruit Beacon. CUT_ONLY=stellar cuts only this one.
	var stl := _src("stellar_beacon")
	if stl != null:
		_save(_fit(_trim(_key_glow(stl), 4), 256), "res://icons/stellar_beacon.png")
	if OS.get_environment("CUT_ONLY") == "stellar":
		quit()
		return
	var closed := _src("beacon_recruit")
	if closed != null:
		var k := _key_glow(closed)
		_save(_fit(_trim(k, 4), 256), "res://icons/beacon_recruit.png")
		_save(_fit(k, 512), "res://icons/beacon_closed.png")
	var op := _src("beacon_open")
	if op != null:
		_save(_fit(_fade_top(_key_glow(op), 0.06, 0.2), 512), "res://icons/beacon_open.png")
	var cb := _src("beacon_card_back")
	if cb != null:
		_save(_fit(_trim(_key_glow(cb), 0), 256), "res://icons/beacon_card_back.png")
	for r in RARS:
		var f := _src("frame_" + r)
		if f == null:
			print("frame_%s: not painted yet" % r)
			continue
		var out := _fit(_trim(_key_glow(f), 0), 256)
		_save(out, "res://icons/hero_frame_%s.png" % r)
		# the clear hole in the middle, as a share of the picture (gear.gd FRAME_HOLE reads about this)
		var w := out.get_width(); var h := out.get_height()
		var x0 := w / 2; var x1 := w / 2; var y0 := h / 2; var y1 := h / 2
		while x0 > 0 and out.get_pixel(x0 - 1, h / 2).a < 0.5: x0 -= 1
		while x1 < w - 1 and out.get_pixel(x1 + 1, h / 2).a < 0.5: x1 += 1
		while y0 > 0 and out.get_pixel(w / 2, y0 - 1).a < 0.5: y0 -= 1
		while y1 < h - 1 and out.get_pixel(w / 2, y1 + 1).a < 0.5: y1 += 1
		print("  hole x %.3f..%.3f  y %.3f..%.3f" % [float(x0) / w, float(x1 + 1) / w, float(y0) / h, float(y1 + 1) / h])
	quit()

func _src(n: String) -> Image:
	var p := ProjectSettings.globalize_path(SRC_B + n + ".png")
	if not FileAccess.file_exists(p):
		return null
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

# SOLID OBJECT + ITS GLOW (after cut_exp1.gd _key_lm). Her metal is a solid object with a clean rim; her light
# (the dome's halo, the beam, sparks, the frames' tier glow) fades into the black, so it keeps that fade as alpha.
#   1. core = lit, minus the PEEL (light reached from her black that keeps brightening inward); specks dropped
#   2. the clear outside: everything not core reached from the border; enclosed pockets stay solid (copper patches,
#      shadows, glowing seams inside the metal) unless they hold GK_ZERO plain-black pixels (a frame's centre)
#   3. solid: alpha from the distance to the outside (GK_ERODE px go, then a GK_FEATHER px ramp)
#   4. outside: glow alpha from brightness, its colour un-premultiplied so it looks the same over black
#   5. clear and part-clear solid pixels take the nearest full pixel's colour (no black left to bleed when scaled)
const GK_T := 4.0   # (her black is exactly 0: her darkest metal is still metal)
const GK_SAT := 0.4
const GK_STEP := 2.0   # the peel goes on while the light gets no dimmer than this (her halo brightens toward its source)
const GK_HOT := 200.0
const GK_SPECK := 24
const GK_BG := 1.0   # "plain black": under this brightness
const GK_ZERO := 100000   # a pocket with this many plain-black pixels is background (a frame's centre, ~360k), not shadow
const GK_CLOSE := 8   # gaps narrower than twice this are closed
const GK_ERODE := 1.0
const GK_FEATHER := 2.0
const GK_G0 := 2.0
const GK_G1 := 180.0

func _key_glow(img: Image) -> Image:
	var w := img.get_width(); var h := img.get_height(); var n := w * h
	var d := img.get_data()
	var br := PackedFloat32Array(); br.resize(n)
	var sat := PackedFloat32Array(); sat.resize(n)
	for i in n:
		var mx: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var mn: float = minf(minf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		br[i] = mx
		sat[i] = (mx - mn) / maxf(mx, 1.0)
	var q := PackedInt32Array(); q.resize(n)
	var seen := PackedByteArray(); seen.resize(n)
	# 1. the peel: from her black, inward through coloured light that keeps getting brighter (a halo, a beam's edge).
	#    Her shaded metal is tinted too, but its brightness goes up and down with its texture, so the peel stops at it.
	var peel := PackedByteArray(); peel.resize(n)
	var h1 := 0; var t1 := 0
	for i in n:
		if br[i] <= GK_T:
			peel[i] = 1; q[t1] = i; t1 += 1
	while h1 < t1:
		var p := q[h1]; h1 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and peel[oo] == 0 and sat[oo] >= GK_SAT and br[oo] < GK_HOT and br[oo] >= br[p] - GK_STEP:
				peel[oo] = 1; q[t1] = oo; t1 += 1
	var core := PackedByteArray(); core.resize(n)
	for i in n:
		core[i] = 1 if peel[i] == 0 else 0
	# 1. core components (8-connected), small ones dropped
	var solid := PackedByteArray(); solid.resize(n)
	for s in n:
		if core[s] == 0 or seen[s] == 1:
			continue
		var head := 0; var tail := 0
		q[tail] = s; tail += 1; seen[s] = 1
		while head < tail:
			var p := q[head]; head += 1
			var px := p % w; var py := p / w
			for dy in [-1, 0, 1]:
				var yy: int = py + dy
				if yy < 0 or yy >= h:
					continue
				for dx in [-1, 0, 1]:
					var xx: int = px + dx
					if xx < 0 or xx >= w:
						continue
					var o := yy * w + xx
					if core[o] == 1 and seen[o] == 0:
						seen[o] = 1
						q[tail] = o; tail += 1
		if tail >= GK_SPECK:
			for j in tail:
				solid[q[j]] = 1
	# 2. the outside, then the enclosed pockets. Her deepest shadows are plain black too, often open to the outside
	#    through a thin black gap: the outside cannot pass a gap narrower than 2 x GK_CLOSE px (a closing).
	var near := PackedInt32Array(); near.resize(n); near.fill(-1)   # steps from the solid, up to GK_CLOSE
	var h0 := 0; var t0 := 0
	for i in n:
		if solid[i] == 1:
			near[i] = 0; q[t0] = i; t0 += 1
	while h0 < t0:
		var p := q[h0]; h0 += 1
		if near[p] >= GK_CLOSE:
			continue
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and near[oo] == -1:
				near[oo] = near[p] + 1; q[t0] = oo; t0 += 1
	var outside := PackedByteArray(); outside.resize(n)
	var h2 := 0; var t2 := 0
	for i in n:
		var px := i % w
		if (px == 0 or px == w - 1 or i < w or i >= n - w) and near[i] == -1:
			outside[i] = 1; q[t2] = i; t2 += 1
	while h2 < t2:
		var p := q[h2]; h2 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and outside[oo] == 0 and near[oo] == -1:
				outside[oo] = 1; q[t2] = oo; t2 += 1
	# (and back out by GK_CLOSE: the outside reaches up to the solid's own rim again)
	var grow := PackedInt32Array(); grow.resize(n); grow.fill(-1)
	var h5 := 0; var t5 := 0
	for i in n:
		if outside[i] == 1:
			grow[i] = 0; q[t5] = i; t5 += 1
	while h5 < t5:
		var p := q[h5]; h5 += 1
		if grow[p] >= GK_CLOSE:
			continue
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and grow[oo] == -1 and solid[oo] == 0:
				grow[oo] = grow[p] + 1; q[t5] = oo; t5 += 1
				outside[oo] = 1
	seen.fill(0)
	var big := GK_ZERO
	for s in n:
		if outside[s] == 1 or solid[s] == 1 or seen[s] == 1:
			continue
		var head := 0; var tail := 0
		q[tail] = s; tail += 1; seen[s] = 1
		var zeros := 0
		while head < tail:
			var p := q[head]; head += 1
			if br[p] < GK_BG: zeros += 1
			var px := p % w
			for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
				var oo: int = o
				if oo >= 0 and oo < n and seen[oo] == 0 and outside[oo] == 0 and solid[oo] == 0:
					seen[oo] = 1; q[tail] = oo; tail += 1
		var keep: bool = zeros < big   # (her background is exactly black: a pocket of it is the outside)
		for j in tail:
			if keep:
				solid[q[j]] = 1
			else:
				outside[q[j]] = 1
	# 3. distance into the solid
	var dist := PackedInt32Array(); dist.resize(n)
	var h3 := 0; var t3 := 0
	for i in n:
		if solid[i] == 1:
			var px := i % w
			if px == 0 or px == w - 1 or i < w or i >= n - w or solid[i - 1] == 0 or solid[i + 1] == 0 or solid[i - w] == 0 or solid[i + w] == 0:
				dist[i] = 1; q[t3] = i; t3 += 1
	while h3 < t3:
		var p := q[h3]; h3 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and solid[oo] == 1 and dist[oo] == 0:
				dist[oo] = dist[p] + 1; q[t3] = oo; t3 += 1
	# 4. alpha: solid ramp, or the glow's own fade
	var al := PackedFloat32Array(); al.resize(n)
	var glow := PackedByteArray(); glow.resize(n)   # 1 = this pixel keeps its own (un-premultiplied) colour
	for i in n:
		var a_s: float = clampf((float(dist[i]) - GK_ERODE) / GK_FEATHER, 0.0, 1.0) if solid[i] == 1 else 0.0
		var a_g: float = clampf((br[i] - GK_G0) / (GK_G1 - GK_G0), 0.0, 1.0)
		if solid[i] == 1 and a_s >= 1.0:
			al[i] = 1.0
		elif a_g > a_s:
			al[i] = a_g
			glow[i] = 1
			for c in 3:
				d[i * 4 + c] = int(clampf(d[i * 4 + c] / a_g, 0.0, 255.0))
		else:
			al[i] = a_s
	# 5. colour spread from full pixels (and glow pixels) into the rest
	var done := PackedByteArray(); done.resize(n)
	var h4 := 0; var t4 := 0
	for i in n:
		if al[i] >= 0.999 or glow[i] == 1:
			done[i] = 1; q[t4] = i; t4 += 1
	while h4 < t4:
		var p := q[h4]; h4 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and done[oo] == 0:
				done[oo] = 1
				d[oo * 4] = d[p * 4]; d[oo * 4 + 1] = d[p * 4 + 1]; d[oo * 4 + 2] = d[p * 4 + 2]
				q[t4] = oo; t4 += 1
	for i in n:
		d[i * 4 + 3] = int(round(al[i] * 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# her beam runs to the top edge of her picture and stops there: its top fades out (alpha only) between y0 and y1
# (shares of the height), so it does not end in a straight line in the game
func _fade_top(img: Image, y0: float, y1: float) -> Image:
	var h := img.get_height()
	for y in int(y1 * h):
		var k: float = smoothstep(y0 * h, y1 * h, float(y))
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			c.a *= k
			img.set_pixel(x, y, c)
	return img
