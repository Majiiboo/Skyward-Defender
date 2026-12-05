extends "res://tools/cut_exp1.gd"
# EXPEDITION 1's LANDED KIT (2026-12-05, IDEAS-EXPEDITION-BEACON.md 1, SETTLED-2026-12-05.md 5): Luna's ground
# without a path, her trail strip and her sheet of filler pieces. The game lays the trail along each run's real
# links and scatters the pieces (exp_land.gd, run_map.gd _ld_*). Nothing is painted here: black becomes clear,
# pictures are cropped and scaled.
#   art_src/exp1_kit/exp1_ground.png  -> route/exp1/ground.png     her 1024 x 1536 meadow, as painted (no key)
#   art_src/exp1_kit/exp1_trail.png   -> route/exp1/trail.png      the strip on black: its light becomes its alpha,
#                                                                  cropped to the strip, full width (its ends match)
#   art_src/exp1_kit/exp1_filler.png  -> route/exp1/fill_<name>.png each separate shape of the sheet, found by
#                                                                  itself, named by where it sits (FILL_AT)
#   art_src/exp1_kit/exp1_pod.png     -> route/exp1/lm_pod.png     (when painted) the landing pod he travels in
# Run, then --import:
#   godot --headless --path . --script res://tools/cut_exp1_kit.gd
const SRC_K := "res://art_src/exp1_kit/"
const TRAIL_W := 640       # the strip is scaled to this width (about its size on a phone: little shimmer when drawn smaller)
const FILL_PX := 256       # a filler piece at most this big
const CELL := 8            # the sheet is searched for shapes on an 8 px grid
const CELL_LIT := 40.0     # a cell with a pixel brighter than this holds part of a shape
const GROW := 2            # cells: sparkles and glows a little apart from a shape join it
# where each piece sits on her sheet (1600 x 1600, looked at 2026-12-05): name -> its middle. A shape found on the
# sheet takes the name nearest to it. "soft" pieces glow: their light becomes their alpha (a halo stays a halo).
const FILL_AT := {
	"tree_big": Vector2(420, 370), "tree_small": Vector2(1305, 220),
	"bush_big": Vector2(990, 490), "bush_small": Vector2(1345, 560),
	"rock_big": Vector2(985, 815), "rock_small": Vector2(1345, 850),
	"ruin_arch": Vector2(430, 1020), "ruin_a": Vector2(985, 1110), "ruin_b": Vector2(1345, 1100),
	"flowers_a": Vector2(270, 1385), "flowers_b": Vector2(620, 1380),
	"pillar_a": Vector2(985, 1425), "pillar_b": Vector2(1320, 1410),
}
const SOFT := ["flowers_a", "flowers_b"]

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_X))
	var gp := ProjectSettings.globalize_path(SRC_K + "exp1_ground.png")
	if FileAccess.file_exists(gp):
		var im := Image.load_from_file(gp)
		im.convert(Image.FORMAT_RGB8)
		_save(im, OUT_X + "ground.png")
	var tp := ProjectSettings.globalize_path(SRC_K + "exp1_trail.png")
	if FileAccess.file_exists(tp):
		var im := Image.load_from_file(tp)
		im.convert(Image.FORMAT_RGBA8)
		var t := _light_alpha(im, 14.0, 60.0)
		var used := t.get_used_rect()
		t = t.get_region(Rect2i(0, maxi(used.position.y - 2, 0), t.get_width(), mini(used.size.y + 4, t.get_height())))   # full width: its ends match
		t.resize(TRAIL_W, maxi(1, roundi(t.get_height() * float(TRAIL_W) / t.get_width())), Image.INTERPOLATE_LANCZOS)
		_save(t, OUT_X + "trail.png")
	var fp := ProjectSettings.globalize_path(SRC_K + "exp1_filler.png")
	if FileAccess.file_exists(fp):
		_cut_fill(Image.load_from_file(fp))
	var pp := ProjectSettings.globalize_path(SRC_K + "exp1_pod.png")
	if FileAccess.file_exists(pp):
		var im := Image.load_from_file(pp)
		im.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_key_lm(im), 4)
		_save(_fit(cut, LM_PX) if cut.get_width() > LM_PX or cut.get_height() > LM_PX else cut, OUT_X + "lm_pod.png")
	else:
		print("exp1_pod: not painted yet (the rover stays)")
	quit()

# light on black -> alpha (from the brightest channel, lo .. lo + span), the colour un-premultiplied
func _light_alpha(img: Image, lo: float, span: float) -> Image:
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	for i in w * h:
		var r := float(d[i * 4]); var g := float(d[i * 4 + 1]); var b := float(d[i * 4 + 2])
		var m := maxf(maxf(r, g), b)
		var a := clampf((m - lo) / span, 0.0, 1.0)
		if a <= 0.0:
			d[i * 4] = 0; d[i * 4 + 1] = 0; d[i * 4 + 2] = 0; d[i * 4 + 3] = 0
			continue
		var k := 1.0 / maxf(a, m / 255.0)
		d[i * 4] = int(clampf(r * k, 0.0, 255.0)); d[i * 4 + 1] = int(clampf(g * k, 0.0, 255.0)); d[i * 4 + 2] = int(clampf(b * k, 0.0, 255.0))
		d[i * 4 + 3] = int(round(a * 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

# THE SHEET: lit cells on a coarse grid, grown a little, joined into shapes; each shape's box is cut and keyed
func _cut_fill(img: Image) -> void:
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width(); var h := img.get_height()
	var gw := ceili(float(w) / CELL); var gh := ceili(float(h) / CELL)
	var d := img.get_data()
	var lit := PackedByteArray(); lit.resize(gw * gh)
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var i := (y * w + x) * 4
			if maxf(maxf(d[i], d[i + 1]), d[i + 2]) > CELL_LIT:
				lit[(y / CELL) * gw + x / CELL] = 1
	var grown := PackedByteArray(); grown.resize(gw * gh)
	for gy in gh:
		for gx in gw:
			if lit[gy * gw + gx] == 0:
				continue
			for yy in range(maxi(gy - GROW, 0), mini(gy + GROW + 1, gh)):
				for xx in range(maxi(gx - GROW, 0), mini(gx + GROW + 1, gw)):
					grown[yy * gw + xx] = 1
	var lab := PackedInt32Array(); lab.resize(gw * gh); lab.fill(-1)
	var boxes: Array = []   # [Rect2i in cells, cell count]
	var q := PackedInt32Array(); q.resize(gw * gh)
	for s in gw * gh:
		if grown[s] == 0 or lab[s] >= 0:
			continue
		var id := boxes.size()
		var head := 0; var tail := 0
		q[tail] = s; tail += 1; lab[s] = id
		var x0 := gw; var y0 := gh; var x1 := 0; var y1 := 0; var cnt := 0
		while head < tail:
			var p := q[head]; head += 1
			var px := p % gw; var py := p / gw
			if lit[p] == 1:
				x0 = mini(x0, px); y0 = mini(y0, py); x1 = maxi(x1, px); y1 = maxi(y1, py); cnt += 1
			for o in [p - 1 if px > 0 else -1, p + 1 if px < gw - 1 else -1, p - gw, p + gw]:
				var oo: int = o
				if oo >= 0 and oo < gw * gh and grown[oo] == 1 and lab[oo] < 0:
					lab[oo] = id; q[tail] = oo; tail += 1
		boxes.append([Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1), cnt, id])
	var best := {}   # name -> [box, count]
	for b in boxes:
		if int(b[1]) < 30:
			continue   # a stray speck
		var r: Rect2i = b[0]
		var mid := Vector2(r.get_center()) * CELL
		var nm := ""
		var nd := 1e9
		for k in FILL_AT:
			var dd := mid.distance_to(FILL_AT[k])
			if dd < nd:
				nd = dd; nm = k
		if not best.has(nm) or int(best[nm][1]) < int(b[1]):
			best[nm] = b
	for nm in FILL_AT:
		if not best.has(nm):
			print("fill_%s: not found on the sheet" % nm)
			continue
		var r: Rect2i = best[nm][0]
		var px := Rect2i(r.position * CELL, r.size * CELL).grow(CELL * 2).intersection(Rect2i(0, 0, w, h))
		var part := img.get_region(px)
		var own := int(best[nm][2])
		for yy in part.get_height():   # (a neighbour's edge inside the box is not this piece: black)
			for xx in part.get_width():
				var gx := (px.position.x + xx) / CELL
				var gy := (px.position.y + yy) / CELL
				if lab[gy * gw + gx] != own:
					part.set_pixel(xx, yy, Color.BLACK)
		var cut := _trim(_light_alpha(part, 20.0, 80.0) if SOFT.has(nm) else _key_lm(part), 3)
		_save(_fit(cut, FILL_PX) if cut.get_width() > FILL_PX or cut.get_height() > FILL_PX else cut, OUT_X + "fill_%s.png" % nm)
