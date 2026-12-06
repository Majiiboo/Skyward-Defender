extends "res://tools/cut_ui_art.gd"
# EXPEDITION 1, "you LAND on the planet" (Rudy 2026-12-04): Luna's painted surface and her landmarks.
#   (her first map with the path painted in, art_src/exp1/exp1_map.png, is retired: the ground comes from tools/cut_exp1_kit.gd)
#   art_src/exp1/lm_<name>.png     -> route/exp1/lm_<name>.png  black keyed away (_key_lm: clean rim), cropped, at most LM_PX wide
#   art_src/exp1/exp1_mist.png     -> route/exp1/mist.png       white mist on black: its light becomes its alpha
# Names that are not painted yet are skipped (the page falls back: run_map.gd LAND_*). Run it again when they
# arrive, then --import:
#   godot --headless --path . --script res://tools/cut_exp1.gd
# Nothing is painted here: black becomes clear, pictures are cropped and scaled.
const SRC_X := "res://art_src/exp1/"
const OUT_X := "res://route/exp1/"
const LM := ["drop", "nest", "elite", "salvage", "trader", "camp", "mystery", "boss", "rover"]
const LM_PX := 360

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_X))
	for n in LM:
		var p := ProjectSettings.globalize_path(SRC_X + "lm_%s.png" % n)
		if not FileAccess.file_exists(p):
			print("lm_%s: not painted yet" % n)
			continue
		var im := Image.load_from_file(p)
		im.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_key_lm(im), 4)
		_save(_fit(cut, LM_PX) if cut.get_width() > LM_PX or cut.get_height() > LM_PX else cut, OUT_X + "lm_%s.png" % n)
	for mn in ["exp1_mist", "lm_mist"]:
		var p := ProjectSettings.globalize_path(SRC_X + mn + ".png")
		if not FileAccess.file_exists(p):
			continue
		var im := Image.load_from_file(p)
		im.convert(Image.FORMAT_RGBA8)
		for y in im.get_height():
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				var m := maxf(maxf(c.r, c.g), c.b)
				im.set_pixel(x, y, Color(c.r / maxf(m, 0.001), c.g / maxf(m, 0.001), c.b / maxf(m, 0.001), m) if m > 0.01 else Color(1, 1, 1, 0))
		_save(_fit(im, 1024) if im.get_width() > 1024 else im, OUT_X + "mist.png")
		break
	quit()

# LANDMARK KEY (2026-12-04): the old key (_solid) left her black in the edge: half-dark pixels kept their black,
# dark gaps between grass blades near the rim stayed opaque, stray specks stayed, and the transparent pixels' RGB
# was black, so the downscale to LM_PX pulled black into the rim. On her bright map that read as a dark speckled
# fringe. Nothing is painted here; her pixels are only made clear, and edge pixels take her nearest solid colour.
#   1. lit = brightness > LK_T; components under LK_SPECK px are dropped (stray specks / noise in the black)
#   2. dark pockets enclosed by the shape stay (the nest's holes, the fortress' shadows) unless they are her
#      plain black background showing through (mean brightness <= LK_BG)
#   3. big shapes: alpha from the distance to the clear outside: the first LK_ERODE px go, then a LK_FEATHER px ramp
#      small detached bits (sparks, ladybugs): soft brightness alpha, colour un-premultiplied
#   4. every clear or part-clear pixel takes the colour of the nearest solid pixel, so no black is left to bleed
const LK_T := 26.0
const LK_SPECK := 24
const LK_BIG := 2000
const LK_BG := 4.0
const LK_ERODE := 1.0
const LK_FEATHER := 2.0

func _key_lm(img: Image, lit_t: float = LK_T, close_r: int = 0) -> Image:   # (lit_t, close_r: a kit of dark stone, tools/cut_exp_kit.gd CUT[n])
	var w := img.get_width(); var h := img.get_height(); var n := w * h
	var d := img.get_data()
	var br := PackedFloat32Array(); br.resize(n)
	var lit := PackedByteArray(); lit.resize(n)
	for i in n:
		br[i] = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		lit[i] = 1 if br[i] > lit_t else 0
	# 1. lit components (8-connected): 0 = gone, 1 = small bit, 2 = big shape
	var kind := PackedByteArray(); kind.resize(n)
	var seen := PackedByteArray(); seen.resize(n)
	var q := PackedInt32Array(); q.resize(n)
	for s in n:
		if lit[s] == 0 or seen[s] == 1:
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
					if lit[o] == 1 and seen[o] == 0:
						seen[o] = 1
						q[tail] = o; tail += 1
		var k := 0 if tail < LK_SPECK else (1 if tail < LK_BIG else 2)
		for j in tail:
			kind[q[j]] = k
	# 2. the clear outside: every unlit (or dropped) pixel 4-connected to the border; enclosed dark pockets kept
	var solid := PackedByteArray(); solid.resize(n)   # 1 = part of a big shape (lit or an enclosed pocket)
	for i in n:
		solid[i] = 1 if kind[i] == 2 else 0
	var outside := PackedByteArray(); outside.resize(n)
	var head2 := 0; var tail2 := 0
	for x in w:
		for y in [0, h - 1]:
			var b: int = y * w + x
			if solid[b] == 0 and outside[b] == 0:
				outside[b] = 1; q[tail2] = b; tail2 += 1
	for y in h:
		for x in [0, w - 1]:
			var b: int = y * w + x
			if solid[b] == 0 and outside[b] == 0:
				outside[b] = 1; q[tail2] = b; tail2 += 1
	if close_r > 0:
		_lm_outside_closed(w, h, kind, outside, close_r)
	while head2 < tail2 and close_r <= 0:
		var p := q[head2]; head2 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and outside[oo] == 0 and solid[oo] == 0:
				outside[oo] = 1; q[tail2] = oo; tail2 += 1
	seen.fill(0)
	for s in n:
		if outside[s] == 1 or solid[s] == 1 or seen[s] == 1:
			continue
		var head := 0; var tail := 0
		q[tail] = s; tail += 1; seen[s] = 1
		var total := 0.0
		while head < tail:
			var p := q[head]; head += 1
			total += br[p]
			var px := p % w
			for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
				var oo: int = o
				if oo >= 0 and oo < n and seen[oo] == 0 and outside[oo] == 0 and solid[oo] == 0:
					seen[oo] = 1; q[tail] = oo; tail += 1
		var keep := total / tail > LK_BG or close_r > 0   # (closed: what the outside cannot reach is inside the piece, however black)
		for j in tail:
			if keep:
				solid[q[j]] = 1
			else:
				outside[q[j]] = 1
	# 3. distance (4-steps) from the clear side into the big shapes
	var dist := PackedInt32Array(); dist.resize(n); dist.fill(0)
	var head3 := 0; var tail3 := 0
	for i in n:
		if solid[i] == 1:
			var px := i % w
			if (px > 0 and solid[i - 1] == 0) or (px < w - 1 and solid[i + 1] == 0) or (i >= w and solid[i - w] == 0) or (i < n - w and solid[i + w] == 0) or px == 0 or px == w - 1 or i < w or i >= n - w:
				dist[i] = 1; q[tail3] = i; tail3 += 1
	while head3 < tail3:
		var p := q[head3]; head3 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and solid[oo] == 1 and dist[oo] == 0:
				dist[oo] = dist[p] + 1; q[tail3] = oo; tail3 += 1
	var al := PackedFloat32Array(); al.resize(n)
	for i in n:
		if solid[i] == 1:
			al[i] = clampf((float(dist[i]) - LK_ERODE) / LK_FEATHER, 0.0, 1.0)
		elif kind[i] == 1:
			var a := clampf((br[i] - LK_T * 0.5) / 60.0, 0.0, 1.0)
			al[i] = a
			if a > 0.0:
				for c in 3:
					d[i * 4 + c] = int(clampf(d[i * 4 + c] / maxf(a, br[i] / 255.0), 0.0, 255.0))
		else:
			al[i] = 0.0
	# 4. colour spread: every pixel under full alpha (in the big shapes) takes the nearest full pixel's colour
	var done := PackedByteArray(); done.resize(n)
	var head4 := 0; var tail4 := 0
	for i in n:
		if al[i] >= 0.999 or (kind[i] == 1 and al[i] > 0.0):
			done[i] = 1; q[tail4] = i; tail4 += 1
	while head4 < tail4:
		var p := q[head4]; head4 += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and done[oo] == 0:
				done[oo] = 1
				d[oo * 4] = d[p * 4]; d[oo * 4 + 1] = d[p * 4 + 1]; d[oo * 4 + 2] = d[p * 4 + 2]
				q[tail4] = oo; tail4 += 1
	for i in n:
		d[i * 4 + 3] = int(round(al[i] * 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# (Expedition 2, 2026-12-05) THE CLEAR OUTSIDE, CLOSED: for a piece of dark stone whose blocks are parted by thin
# near-black ink and mortar, the plain flood above ran down those lines into the piece and took whole dark faces with
# it. Here the outside spreads only through unlit pixels more than close_r px from any lit one (a line thinner than
# 2 x close_r cannot carry it), then grows back close_r px over unlit pixels to meet her outline. What it does not
# reach is a pocket (step 2's rule: kept, unless it is her plain black).
func _lm_outside_closed(w: int, h: int, kind: PackedByteArray, outside: PackedByteArray, close_r: int) -> void:
	var n := w * h
	var near := PackedInt32Array(); near.resize(n); near.fill(-1)
	var q := PackedInt32Array(); q.resize(n)
	var head := 0; var tail := 0
	for i in n:
		outside[i] = 0
		if kind[i] >= 1:
			near[i] = 0; q[tail] = i; tail += 1
	while head < tail:
		var p := q[head]; head += 1
		if near[p] >= close_r:
			continue
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and near[oo] < 0:
				near[oo] = near[p] + 1; q[tail] = oo; tail += 1
	head = 0; tail = 0
	for x in w:
		for y in [0, h - 1]:
			var b: int = y * w + x
			if near[b] < 0 and outside[b] == 0:
				outside[b] = 1; q[tail] = b; tail += 1
	for y in h:
		for x in [0, w - 1]:
			var b: int = y * w + x
			if near[b] < 0 and outside[b] == 0:
				outside[b] = 1; q[tail] = b; tail += 1
	while head < tail:
		var p := q[head]; head += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and outside[oo] == 0 and near[oo] < 0:
				outside[oo] = 1; q[tail] = oo; tail += 1
	var step := PackedInt32Array(); step.resize(n)   # grow back close_r px over unlit pixels
	head = 0
	var t2 := tail
	for j in t2:
		step[q[j]] = 0
	while head < tail:
		var p := q[head]; head += 1
		if step[p] >= close_r:
			continue
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and outside[oo] == 0 and kind[oo] == 0:
				outside[oo] = 1; step[oo] = step[p] + 1; q[tail] = oo; tail += 1
