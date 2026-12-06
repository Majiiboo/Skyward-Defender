extends "res://tools/cut_exp1.gd"
# AN EXPEDITION's LANDED KIT (2026-12-05, IDEAS-EXPEDITION-BEACON.md 1, SETTLED-2026-12-05.md 5;
# REVIEW-landed-any-expedition.md): Luna's ground without a path, her trail strip, her sheet of filler pieces and
# her sheet of stop pieces, for expedition EXP. The game lays the trail along each run's real links and scatters the
# pieces (exp_land.gd, run_map.gd _ld_*). Nothing is painted here: black becomes clear, pictures are cropped and scaled.
#   art_src/exp<n>_kit/exp<n>_ground.png  -> route/exp<n>/ground.png     her 1024 x 1536 ground, as painted (no key;
#                                                                        another size of the same 2 : 3 is scaled to it)
#   art_src/exp<n>_kit/exp<n>_trail.png   -> route/exp<n>/trail.png      the strip on black: its light becomes its alpha,
#                                                                        cropped to the strip, full width (its ends match)
#   art_src/exp<n>_kit/exp<n>_filler.png  -> route/exp<n>/fill_<name>.png each separate shape of the sheet, found by
#                                                                        itself, named by where it sits (CUT[n].fill_at;
#                                                                        a kit without names: a1, a2 ... by rows, read
#                                                                        top to bottom, left to right)
#   art_src/exp<n>_kit/exp<n>_stops.png   -> route/exp<n>/stop_<name>.png her eight stop pieces (STOP_AT: every kit's stop
#                                                                        sheet has Expedition 1's layout), glows kept as light
#   art_src/exp<n>_kit/exp<n>_pod.png     -> route/exp<n>/lm_pod.png     (when painted) the landing pod he travels in
#                                                                        (none: the game uses Expedition 1's)
#   art_src/exp<n>_kit/exp<n>_mist.png    -> route/exp<n>/mist.png       (when painted) a drifting mist, light on black
# Run, then --import (and add the expedition's entry to exp_land.gd KITS: the steps in REVIEW-landed-any-expedition.md):
#   EXP=2 godot --headless --path . --script res://tools/cut_exp_kit.gd
# (tools/cut_exp1_kit.gd is this with EXP=1; re-running it for Expedition 1 leaves its pictures byte for byte.)
const TRAIL_W := 640       # the strip is scaled to this width (about its size on a phone: little shimmer when drawn smaller)
const FILL_PX := 256       # a filler piece at most this big
const CELL := 8            # the sheet is searched for shapes on an 8 px grid
const CELL_LIT := 40.0     # a cell with a pixel brighter than this holds part of a shape
const GROW := 2            # cells: sparkles and glows a little apart from a shape join it
const GROUND := Vector2i(1024, 1536)   # her ground's size (exp_land.gd PIC)
# Expedition 1: where each piece sits on her sheet (1600 x 1600, looked at 2026-12-05): name -> its middle. A shape
# found on the sheet takes the name nearest to it. "soft" pieces glow: their light becomes their alpha (a halo stays a halo).
const FILL_AT := {
	"tree_big": Vector2(420, 370), "tree_small": Vector2(1305, 220),
	"bush_big": Vector2(990, 490), "bush_small": Vector2(1345, 560),
	"rock_big": Vector2(985, 815), "rock_small": Vector2(1345, 850),
	"ruin_arch": Vector2(430, 1020), "ruin_a": Vector2(985, 1110), "ruin_b": Vector2(1345, 1100),
	"flowers_a": Vector2(270, 1385), "flowers_b": Vector2(620, 1380),
	"pillar_a": Vector2(985, 1425), "pillar_b": Vector2(1320, 1410),
}
const SOFT := ["flowers_a", "flowers_b"]
# per kit: fill_at (names on her filler sheet; {} = by rows), soft (pieces keyed by light alone), fill_key ("lm":
# the landmark key, as Expedition 1's bushes and trees; "stop": the stop key, glows kept as light, for a kit whose
# pieces glow such as Expedition 2's ember vents). A kit not listed: {} / [] / "stop".
const CUT := {
	1: {"fill_at": FILL_AT, "soft": SOFT, "fill_key": "lm"},
	# Expedition 2 "Ember Crossing" (art_src/exp2_kit/exp2_filler.png, 1600 x 1600, looked at 2026-12-05): two of each
	# piece, scattered over the sheet. Her vents and cracked rocks glow: the stop key keeps their light as light. Her
	# pieces are DARK stone parted by black ink, so the kit keys with the dark rules (body_dark, lit_t, close_r: see
	# _key_stop and cut_exp1.gd _lm_outside_closed), except her bright ferns ("plain"). Her works rock is the one she
	# repainted alone ("alone": art_src/exp2_kit/exp2_stop_works.png; it reads far better than the sheet's at map size).
	#   (other keys) alone: stops she repainted on their own, cut in place of the sheet's; plain: pieces keyed as
	#   Expedition 1's (prefix + name)
	2: {"fill_at": {
		"spire_a": Vector2(230, 680), "spire_b": Vector2(1335, 320),
		"vent_a": Vector2(995, 525), "vent_b": Vector2(265, 1250),
		"fern_a": Vector2(655, 765), "fern_b": Vector2(1350, 760),
		"shard_a": Vector2(590, 440), "shard_b": Vector2(1065, 960),
		"rock_a": Vector2(630, 1135), "rock_b": Vector2(1050, 1395),
	}, "alone": ["works"], "body_dark": STOP_BODY_DARK, "lit_t": STOP_LIT_DARK, "close_r": STOP_CLOSE_DARK,
		"plain": ["fill_fern_a", "fill_fern_b"]},
	# Expedition 3 "Hollow Meridian" (art_src/exp3_kit/exp3_filler.png, her v2 sheet, 1600 x 1600, looked at
	# 2026-12-05): two dead crystal trees, an ash dune, three moonstone fragments, a moonstone slab pile, a crystal
	# cluster, a buried machine hand, a pair of boulders, a scatter of crystal shards. Her stone is mid-grey ash and her
	# crystals glow violet. Expedition 1's key left the machine hand, the pylon's wooden tower, the gate's broken arch and
	# the elite's nest as see-through ghosts (dark metal, wood and stone under 90), so the kit keys with the dark-stone
	# rules as Expedition 2; but her violet smoke (the elite spire's haze, the pool's mist) is only about 0.3 saturated
	# and 15-70 bright, so with Expedition 2's grey test it counted as stone and stayed a solid black smudge round those
	# two: for them "grey_sat" 0.22 (her nest twigs and pool stones are about 0.1) keeps it light. (Not for every piece:
	# at 0.22 the gate's violet-cracked arch and the hand's blue-grey metal went see-through again.) Her dead trees keep
	# Expedition 1's key ("plain": the black between the twigs stays clear). Two walls part the slab pile from the small
	# tree ("fill_walls").
	#   (other keys) grey_sat: {prefix + name: how saturated a dim pixel of that piece may be and still be grey stone}
	#   (default STOP_HALO_SAT); fill_walls: Rect2i on her filler sheet (its pixels) where no shape may continue
	3: {"fill_at": {
		"tree_a": Vector2(300, 320), "tree_b": Vector2(210, 930),
		"dune": Vector2(800, 445), "slabs": Vector2(540, 720),
		"moon_a": Vector2(1200, 230), "moon_b": Vector2(1190, 620), "moon_c": Vector2(1410, 860),
		"crystal": Vector2(980, 905), "hand": Vector2(570, 1160), "boulders": Vector2(1290, 1150),
		"shards": Vector2(900, 1400),
	}, "fill_walls": [Rect2i(160, 736, 200, 8), Rect2i(296, 816, 136, 8)],   # (the slab pile's dust comes within 40 px of the small tree's top and right twigs)
		"body_dark": STOP_BODY_DARK, "lit_t": STOP_LIT_DARK, "close_r": STOP_CLOSE_DARK,
		"grey_sat": {"stop_elite": 0.22, "stop_heal": 0.22},
		"plain": ["fill_tree_a", "fill_tree_b"]},
}
const FILL_ROW := 150.0    # (a sheet without names) shapes whose middles lie within this of a row's first share it
const FILL_SHEET_K := 0.24 # (a sheet without names) a piece's width on the ground for its width cut from her sheet (Expedition 1: 0.18-0.33)
# HER STOP SET (2026-12-05, art_src/exp1_kit/exp1_stops.png, 1600 x 1600, two rows of four): one piece a kind of
# stop, cut the same way as the filler (separate shapes, each named by where it sits) -> route/exp<n>/stop_<name>.png.
# Her rule: a stop reads by SHAPE first, glyph second, colour third. exp_land.gd LM_OF picks them before the old lm_*.
const STOP_AT := {
	"fight": Vector2(205, 470), "elite": Vector2(600, 420), "champ": Vector2(990, 420), "cache": Vector2(1395, 470),
	"heal": Vector2(215, 1230), "works": Vector2(650, 1210), "signal": Vector2(975, 1130), "gate": Vector2(1370, 1180),
}
const SHEET := Vector2(1600, 1600)   # the size FILL_AT and STOP_AT were measured on (another size: scaled to it)
const STOP_PX := 360       # a stop piece at most this big (as the old landmarks, LM_PX) ...
const GATE_PX := 440       # ... the boss gate a little more (it is drawn the largest)

var exp_n := 1
var src := ""              # art_src/exp<n>_kit/
var out := ""              # route/exp<n>/
var soft: Array = []
var fill_key := "stop"
var body_dark := 0.0       # (a kit of dark stone: CUT[n].body_dark, see _key_stop; 0 = Expedition 1's rule alone)
var key_t := LK_T          # (a kit of dark stone: CUT[n].lit_t, its landmark key's "lit" threshold; LK_T = Expedition 1's)
var close_r := 0           # (a kit of dark stone: CUT[n].close_r, see cut_exp1.gd _lm_outside_closed; 0 = Expedition 1's key)
var plain: Array = []      # (a dark kit: CUT[n].plain, its bright pieces keyed as Expedition 1's, by file prefix + name)
var grey_sat := STOP_HALO_SAT   # (a dark kit: how saturated a dim pixel of the piece being cut may be and still be grey stone)
var grey_sat_of: Dictionary = {}   # (a dark kit: CUT[n].grey_sat, that for single pieces; Expedition 3: her violet smoke)

# which expedition (tools/cut_exp1_kit.gd: always 1)
func _exp() -> int:
	return int(OS.get_environment("EXP")) if OS.get_environment("EXP") != "" else 1

func _initialize() -> void:
	exp_n = _exp()
	src = "res://art_src/exp%d_kit/" % exp_n
	out = "res://route/exp%d/" % exp_n
	var c: Dictionary = CUT.get(exp_n, {})
	soft = c.get("soft", [])
	fill_key = String(c.get("fill_key", "stop"))
	body_dark = float(c.get("body_dark", 0.0))
	key_t = float(c.get("lit_t", LK_T))
	close_r = int(c.get("close_r", 0))
	plain = c.get("plain", [])
	grey_sat_of = c.get("grey_sat", {})
	var pre := "exp%d_" % exp_n
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(src)):
		print("%s: not there (Luna has not delivered this kit yet)" % src)
		quit()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var gp := ProjectSettings.globalize_path(src + pre + "ground.png")
	if FileAccess.file_exists(gp):
		var im := Image.load_from_file(gp)
		im.convert(Image.FORMAT_RGB8)
		if im.get_size() != GROUND:
			if absf(float(im.get_width()) / im.get_height() - float(GROUND.x) / GROUND.y) < 0.01:
				print("ground: %s scaled to %s" % [im.get_size(), GROUND])
				im.resize(GROUND.x, GROUND.y, Image.INTERPOLATE_LANCZOS)
			else:
				print("ground: %s is not 2 : 3: kept as painted; give its KITS entry \"pic\" (and measure its band, rows, gate)" % im.get_size())
		_save(im, out + "ground.png")
	else:
		print("%sground.png: not painted yet (the expedition cannot land without it)" % pre)
	var tp := ProjectSettings.globalize_path(src + pre + "trail.png")
	if FileAccess.file_exists(tp):
		var im := Image.load_from_file(tp)
		im.convert(Image.FORMAT_RGBA8)
		var t := _light_alpha(im, 14.0, 60.0)
		var used := t.get_used_rect()
		t = t.get_region(Rect2i(0, maxi(used.position.y - 2, 0), t.get_width(), mini(used.size.y + 4, t.get_height())))   # full width: its ends match
		t.resize(TRAIL_W, maxi(1, roundi(t.get_height() * float(TRAIL_W) / t.get_width())), Image.INTERPOLATE_LANCZOS)
		_save(t, out + "trail.png")
	else:
		print("%strail.png: not painted yet (the expedition cannot land without it)" % pre)
	var fp := ProjectSettings.globalize_path(src + pre + "filler.png")
	if FileAccess.file_exists(fp):
		_cut_sheet(Image.load_from_file(fp), c.get("fill_at", {}), "fill_", 30, false, c.get("fill_walls", []))
	var sp := ProjectSettings.globalize_path(src + pre + "stops.png")
	if FileAccess.file_exists(sp):
		_cut_sheet(Image.load_from_file(sp), STOP_AT, "stop_", 200, true)
	# a stop she repainted on its own (art_src/exp<n>_kit/exp<n>_stop_<name>.png, one piece on black): it replaces
	# the sheet's piece when the kit's CUT entry lists it in "alone" (Expedition 2: her works rock, read better alone)
	for nm in c.get("alone", []):
		var ap := ProjectSettings.globalize_path(src + pre + "stop_%s.png" % nm)
		if not FileAccess.file_exists(ap):
			print("%sstop_%s.png: not there (the sheet's piece stays)" % [pre, nm])
			continue
		var im := Image.load_from_file(ap)
		im.convert(Image.FORMAT_RGBA8)
		grey_sat = float(grey_sat_of.get("stop_" + nm, STOP_HALO_SAT))
		var cut := _trim(_key_stop(im), 3)
		var mx := GATE_PX if nm == "gate" else STOP_PX
		_save(_fit(cut, mx) if cut.get_width() > mx or cut.get_height() > mx else cut, out + "stop_%s.png" % nm)
		print("stop_%s: %d x %d (her piece painted alone, in place of the sheet's)" % [nm, cut.get_width(), cut.get_height()])
	var pp := ProjectSettings.globalize_path(src + pre + "pod.png")
	if FileAccess.file_exists(pp):
		var im := Image.load_from_file(pp)
		im.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_key_lm(im), 4)
		_save(_fit(cut, LM_PX) if cut.get_width() > LM_PX or cut.get_height() > LM_PX else cut, out + "lm_pod.png")
	else:
		print("%spod: not painted yet (%s)" % [pre, "the rover stays" if exp_n == 1 else "Expedition 1's pod is used"])
	var mp := ProjectSettings.globalize_path(src + pre + "mist.png")
	if FileAccess.file_exists(mp):
		var im := Image.load_from_file(mp)
		im.convert(Image.FORMAT_RGBA8)
		var mm := _light_alpha(im, 3.0, 252.0)
		_save(_fit(mm, 1024) if mm.get_width() > 1024 else mm, out + "mist.png")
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

# A SHEET (her filler, her stops): lit cells on a coarse grid, grown a little, joined into shapes; each shape's box is cut and keyed
#   walls: her stop pieces stand almost touching (grass, sparks and glow bridge the gaps), so between two pieces of a
#   row the darkest column of cells (least light summed over the row) is made a wall first; each shape is still found
#   by itself on its own side
func _cut_sheet(img: Image, at: Dictionary, prefix: String, speck: int, walls: bool = false, cuts: Array = []) -> void:
	var lit_t := CELL_LIT
	var grow_n := GROW
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width(); var h := img.get_height()
	if not at.is_empty() and Vector2(w, h) != SHEET:   # (review: her sheet at another size, e.g. 1024 x 1024: the named
		var sk := Vector2(w, h) / SHEET                  # middles follow it, or every piece takes a wrong name and the walls
		var at2 := {}                                    # between pieces fall outside the sheet)
		for k in at:
			at2[k] = Vector2(at[k]) * sk
		at = at2
		print("%s sheet: %d x %d, its named middles scaled from %s" % [prefix, w, h, SHEET])
	var gw := ceili(float(w) / CELL); var gh := ceili(float(h) / CELL)
	var d := img.get_data()
	var lit := PackedByteArray(); lit.resize(gw * gh)
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var i := (y * w + x) * 4
			if maxf(maxf(d[i], d[i + 1]), d[i + 2]) > lit_t:
				lit[(y / CELL) * gw + x / CELL] = 1
	var grown := PackedByteArray(); grown.resize(gw * gh)
	for gy in gh:
		for gx in gw:
			if lit[gy * gw + gx] == 0:
				continue
			for yy in range(maxi(gy - grow_n, 0), mini(gy + grow_n + 1, gh)):
				for xx in range(maxi(gx - grow_n, 0), mini(gx + grow_n + 1, gw)):
					grown[yy * gw + xx] = 1
	if walls:
		_walls(d, w, h, gw, gh, at, lit, grown)
	for cv in cuts:   # (a kit's own walls on its filler sheet, CUT[n].fill_walls: two pieces whose dust and twigs bridge
		var cr: Rect2i = cv   # the black between them; in her sheet's pixels, scaled with it)
		var sk := Vector2(w, h) / SHEET
		for gy in range(maxi(int(cr.position.y * sk.y) / CELL, 0), mini(ceili(cr.end.y * sk.y / CELL), gh)):
			for gx in range(maxi(int(cr.position.x * sk.x) / CELL, 0), mini(ceili(cr.end.x * sk.x / CELL), gw)):
				lit[gy * gw + gx] = 0
				grown[gy * gw + gx] = 0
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
	var names := at if not at.is_empty() else _by_rows(boxes, speck)   # (a sheet without names: a1, a2 ... by rows)
	var best := {}   # name -> [box, count]
	for b in boxes:
		if int(b[1]) < speck:
			continue   # a stray speck
		var r: Rect2i = b[0]
		var mid := Vector2(r.get_center()) * CELL
		var nm := ""
		var nd := 1e9
		for k in names:
			var dd := mid.distance_to(names[k])
			if dd < nd:
				nd = dd; nm = k
		if not best.has(nm) or int(best[nm][1]) < int(b[1]):
			best[nm] = b
	for nm in names:
		if not best.has(nm):
			print("%s%s: not found on the sheet" % [prefix, nm])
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
		var cut: Image
		var dark_k := [body_dark, key_t, close_r]
		grey_sat = float(grey_sat_of.get(prefix + nm, STOP_HALO_SAT))
		if plain.has(prefix + nm):   # (a bright piece of a dark kit, her ember ferns: the meadow's key, the gaps between leaves stay clear)
			body_dark = 0.0; key_t = LK_T; close_r = 0
		if prefix != "fill_" or (fill_key == "stop" and not soft.has(nm)):   # (a kit whose pieces glow: the stop key)
			cut = _trim(_key_stop(part), 3)
		else:
			cut = _trim(_light_alpha(part, 20.0, 80.0) if soft.has(nm) else _key_lm(part, key_t, close_r), 3)
		body_dark = float(dark_k[0]); key_t = float(dark_k[1]); close_r = int(dark_k[2])
		var mx := FILL_PX if prefix == "fill_" else (GATE_PX if nm == "gate" else STOP_PX)
		_save(_fit(cut, mx) if cut.get_width() > mx or cut.get_height() > mx else cut, out + prefix + nm + ".png")
		print("%s%s: %d x %d (from %s on her sheet)" % [prefix, nm, cut.get_width(), cut.get_height(), px])
		if prefix == "fill_" and at.is_empty():   # (for its KITS entry: about Expedition 1's size for the same size on her sheet)
			print("    KITS fill line:  \"%s\": [%.0f, \"%s\"]," % [nm, cut.get_width() * FILL_SHEET_K, "o" if cut.get_width() * FILL_SHEET_K > 90.0 else "ho"])

# a sheet without names (a new kit before anyone has looked at it): its shapes named by rows, top to bottom (a, b,
# c ...), left to right in a row (1, 2 ...): a1, a2, b1 ... -> {name: middle}
func _by_rows(boxes: Array, speck: int) -> Dictionary:
	var mids: Array = []
	for b in boxes:
		if int(b[1]) >= speck:
			mids.append(Vector2((b[0] as Rect2i).get_center()) * CELL)
	mids.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	var rows: Array = []
	for m in mids:
		var v: Vector2 = m
		if rows.is_empty() or v.y - Vector2(rows[-1][0]).y > FILL_ROW:
			rows.append([v])
		else:
			rows[-1].append(v)
	var out_n := {}
	for ri in rows.size():
		var row: Array = rows[ri]
		row.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		for ci in row.size():
			out_n["%s%d" % [char(97 + ri), ci + 1]] = row[ci]
	return out_n

# A STOP's KEY: her landmark key (_key_lm, a clean rim), but her pieces GLOW (the elite's violet haze, the pool's
# teal mist, the lamp, the gate's light, the mound's fireflies) and that key makes a glow a solid dark smudge. Here
# a glow stays a glow: every pixel more than STOP_RIM px from her painted body (brighter than STOP_BODY) that the
# clear outside reaches through such pixels is light on black, so its light becomes its alpha (as the trail strip).
# Her ink outlines (next to the body) and dark pockets inside a piece (the mound's holes) keep the landmark key.
# Review 2026-12-05: inside that rim the clear outside also goes on through her glow's own halo (_halo: lit above
# STOP_HALO and coloured light, at least STOP_HALO_SAT saturated), else the rim round a bright patch of glow stayed
# a solid smudge: the gate's dark roof over the arch, the pool's mist as a hard teal hill, dark rings round the
# fireflies. Grey stone and her near-black ink fail that test, so a piece's shaded foot and its outline stay solid.
const STOP_BODY := 90.0
const STOP_RIM := 8
const STOP_HALO := 30.0
const STOP_HALO_SAT := 0.4
const STOP_SPARK := 80
const STOP_GLOW_LO := 22.0
const STOP_GLOW_SPAN := 100.0
# EXPEDITION 2 (2026-12-05): her ember pieces are DARK basalt and obsidian (most of a spire, a vent, the fortress, the
# gate's pillars is darker than STOP_BODY), so by the rule above nearly all of a piece counted as glow and came out a
# pale see-through ghost on the dark ground. A kit with "body_dark" also counts as body every pixel lit above it that
# is grey (less saturated than STOP_HALO_SAT): her stone stays solid, her orange smoke and haze (coloured) stay light.
const STOP_BODY_DARK := 30.0
# ... and its landmark key counts as lit every pixel above STOP_LIT_DARK (LK_T 26 for the meadow): her stone blocks are
# parted by near-black ink and mortar, so at 26 each block was a separate "small bit" with a soft brightness alpha (the
# fortress, the gate's pillars and the pylon came out see-through); at this her plain black (0-5) stays clear.
const STOP_LIT_DARK := 10.0
const STOP_CLOSE_DARK := 4   # ... and its clear outside cannot run down a line of ink thinner than 8 px (cut_exp1.gd _lm_outside_closed)
func _halo(src: PackedByteArray, i: int) -> bool:
	var r := float(src[i * 4]); var g := float(src[i * 4 + 1]); var b := float(src[i * 4 + 2])
	var m := maxf(maxf(r, g), b)
	return m >= STOP_HALO and (m - minf(minf(r, g), b)) / m >= STOP_HALO_SAT

# (a dark kit) the glow's flood goes on, away from her body, only through her plain black or coloured haze: a dim grey
# pixel there is a stone face in shadow (the fortress' inner ring, a nest's bowl), not light on black
func _haze(src: PackedByteArray, i: int) -> bool:
	var r := float(src[i * 4]); var g := float(src[i * 4 + 1]); var b := float(src[i * 4 + 2])
	var m := maxf(maxf(r, g), b)
	return m <= key_t or (m - minf(minf(r, g), b)) / m >= grey_sat

func _key_stop(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width(); var h := img.get_height(); var n := w * h
	var src := img.get_data()
	var out := _key_lm(img, key_t, close_r).get_data()
	var near := PackedInt32Array(); near.resize(n); near.fill(-1)   # steps from her painted body, up to STOP_RIM
	var q := PackedInt32Array(); q.resize(n)
	var head := 0; var tail := 0
	# her body: bright shapes of STOP_SPARK px or more (a sparkle or a firefly alone is light, not body)
	var bright := PackedByteArray(); bright.resize(n)
	for i in n:
		var bm := maxf(maxf(src[i * 4], src[i * 4 + 1]), src[i * 4 + 2])
		bright[i] = 1 if bm > STOP_BODY else 0
		if body_dark > 0.0 and bm > body_dark and (bm - minf(minf(src[i * 4], src[i * 4 + 1]), src[i * 4 + 2])) / bm < grey_sat:
			bright[i] = 1   # (a dark kit: her grey stone is body too)
	var seen := PackedByteArray(); seen.resize(n)
	var cq := PackedInt32Array(); cq.resize(n)
	for s in n:
		if bright[s] == 0 or seen[s] == 1:
			continue
		var ch := 0; var ct := 0
		cq[ct] = s; ct += 1; seen[s] = 1
		while ch < ct:
			var p := cq[ch]; ch += 1
			var px := p % w
			for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
				var oo: int = o
				if oo >= 0 and oo < n and bright[oo] == 1 and seen[oo] == 0:
					seen[oo] = 1; cq[ct] = oo; ct += 1
		if ct >= STOP_SPARK:
			for j in ct:
				near[cq[j]] = 0; q[tail] = cq[j]; tail += 1
	while head < tail:
		var p := q[head]; head += 1
		if near[p] >= STOP_RIM:
			continue
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and near[oo] < 0:
				near[oo] = near[p] + 1; q[tail] = oo; tail += 1
	var glow := PackedByteArray(); glow.resize(n)   # reached from the clear outside, away from the body
	head = 0; tail = 0
	for x in w:
		for y in [0, h - 1]:
			var b: int = y * w + x
			if near[b] < 0 and glow[b] == 0:
				glow[b] = 1; q[tail] = b; tail += 1
	for y in h:
		for x in [0, w - 1]:
			var b: int = y * w + x
			if near[b] < 0 and glow[b] == 0:
				glow[b] = 1; q[tail] = b; tail += 1
	while head < tail:
		var p := q[head]; head += 1
		var px := p % w
		for o in [p - 1 if px > 0 else -1, p + 1 if px < w - 1 else -1, p - w, p + w]:
			var oo: int = o
			if oo >= 0 and oo < n and glow[oo] == 0 and ((near[oo] < 0 and (body_dark <= 0.0 or _haze(src, oo))) or (near[oo] > 0 and _halo(src, oo))):
				glow[oo] = 1; q[tail] = oo; tail += 1
	for i in n:
		if glow[i] == 0:
			continue
		var r := float(src[i * 4]); var g := float(src[i * 4 + 1]); var b := float(src[i * 4 + 2])
		var m := maxf(maxf(r, g), b)
		var a := clampf((m - STOP_GLOW_LO) / STOP_GLOW_SPAN, 0.0, 1.0)
		if a <= 0.0:
			out[i * 4 + 3] = 0
			continue
		var k := 1.0 / maxf(a, m / 255.0)
		out[i * 4] = int(clampf(r * k, 0.0, 255.0)); out[i * 4 + 1] = int(clampf(g * k, 0.0, 255.0)); out[i * 4 + 2] = int(clampf(b * k, 0.0, 255.0))
		out[i * 4 + 3] = int(round(a * 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out)

# the walls between the pieces of each row (see _cut_sheet): pieces whose middles lie within ROW_TOL of each other
# share a row; the row's band runs half way to the rows above and below; between two neighbours, in the middle half
# of the space between their middles, the column of cells with the least light becomes a wall (no lit, no grown cell)
const ROW_TOL := 200.0
func _walls(d: PackedByteArray, w: int, h: int, gw: int, gh: int, at: Dictionary, lit: PackedByteArray, grown: PackedByteArray) -> void:
	var rows: Array = []   # [y, [x, ...]]
	for k in at:
		var p: Vector2 = at[k]
		var put := false
		for row in rows:
			if absf(float(row[0]) - p.y) < ROW_TOL:
				row[1].append(p.x)
				put = true
				break
		if not put:
			rows.append([p.y, [p.x]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for ri in rows.size():
		var y0 := 0 if ri == 0 else int((float(rows[ri - 1][0]) + float(rows[ri][0])) * 0.5)
		var y1 := h if ri == rows.size() - 1 else int((float(rows[ri][0]) + float(rows[ri + 1][0])) * 0.5)
		var xs: Array = rows[ri][1]
		xs.sort()
		for k in xs.size() - 1:
			var a := float(xs[k])
			var b := float(xs[k + 1])
			var best := -1
			var low := INF
			for gx in range(int((a + (b - a) * 0.25) / CELL), int((b - (b - a) * 0.25) / CELL) + 1):
				var s := 0.0
				for y in range(y0, y1, 2):
					for x in range(gx * CELL, mini(gx * CELL + CELL, w), 2):
						var i := (y * w + x) * 4
						s += maxf(maxf(d[i], d[i + 1]), d[i + 2])
				if s < low:
					low = s
					best = gx
			if best < 0:
				continue   # (two pieces with no cell column between them: no wall)
			for gy in range(y0 / CELL, mini(ceili(float(y1) / CELL), gh)):
				lit[gy * gw + best] = 0
				grown[gy * gw + best] = 0
