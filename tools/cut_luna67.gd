extends "res://tools/cut_ui_art.gd"
# Cuts Luna's delivery of 2026-11-30 (67 pictures, four briefs). Every picture is one object on
# plain black: keyed off black (dark parts inside the object stay solid), trimmed, scaled.
#   GROUP 1  art_src/labquest (LUNA-BRIEF-lab-and-quest-icons.md)
#     ic_lab, lab_<project> x 8        -> icons/<name>.png 160 px (Research.PROJECTS "icon", Research.lab_pic)
#     q_stage / clock / star / perfect / xp -> icons/<name>.png 96 px (quests.gd stat_pic, reward_items)
#     trophy_bronze / silver / gold    -> icons/<name>.png 256 px, ONE crop box for the three and the
#                                         black middle keyed away too (quests.gd Medal puts a picture in it)
# Run: godot --headless --path . --script res://tools/cut_luna67.gd   (then --import)
#      ONLY=1 (env) cuts one group.

const LQ := "res://art_src/labquest/"
const LAB := ["ic_lab", "lab_shield_cells", "lab_hull_alloy", "lab_ammunition", "lab_field_medic", "lab_optics",
	"lab_drone_ai", "lab_power_grid", "lab_salvage"]
const QUEST := ["q_stage", "q_clock", "q_star", "q_perfect", "q_xp"]
const MEDALS := ["trophy_bronze", "trophy_silver", "trophy_gold"]

func _initialize() -> void:
	var only := OS.get_environment("ONLY")
	if only == "" or only == "1":
		_group1()
	if only == "" or only == "2":
		_group2()
	if only == "" or only == "3":
		_group3()
	quit()

# GROUP 3  art_src/special (LUNA-BRIEF-specialty-weapons-2.md): the Specialty weapons of the second six.
# Like tools/cut_special.gd does for the first six -> fx/special/spec_<name>.png:
#   LIGHT pictures (the brightness becomes the alpha, the colour is kept; drawn on the additive layer):
#     mine_pull 384, flare 512 (both keep the full canvas: the game spins / grows them round their centre),
#     foxfire 160 (trimmed to the flame, head up)
#   OBJECT pictures (keyed off black, dark insides kept; drawn solid with the bugs):
#     moon 128, mine 160, tentacle 256 (its empty middle keyed away), icewall 512 wide (trimmed, seen from the front)
#   The two extras for ordinary shots -> fx/shots/:
#     spec_wisp  -> mirage_wisp.png (light, trimmed, turned to point +x like every shot picture)
#     spec_bolts -> gizmo_junk_0..3.png (the 2 x 2 sheet: nut, screw, washer, gear; objects, 64 px)
const SPEC := "res://art_src/special/spec_"
const SP_LIGHT := {"mine_pull": 384, "flare": 512}
const SP_OBJECT := {"moon": [128, 8.0, 22.0, false], "mine": [160, 5.0, 18.0, false], "tentacle": [256, 4.0, 14.0, true]}

func _group3() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/special"))
	for name in SP_LIGHT:
		var img := _src(SPEC + name + ".webp")
		if img != null:
			img.resize(int(SP_LIGHT[name]), int(SP_LIGHT[name]), Image.INTERPOLATE_LANCZOS)
			_save(_to_light(img), "res://fx/special/spec_%s.png" % name)
	var fox := _src(SPEC + "foxfire.webp")
	if fox != null:
		_save(_sq(_lit_trim(_to_light(fox)), 160), "res://fx/special/spec_foxfire.png")
	for name in SP_OBJECT:
		var img := _src(SPEC + name + ".webp")
		if img == null:
			continue
		var k: Array = SP_OBJECT[name]
		var cut := _solid(img, k[1], k[2], 3)
		if k[3]:
			cut = _hole_mid(cut, img, k[1], k[2])
		_save(_sq(_trim(cut, 3), k[0]), "res://fx/special/spec_%s.png" % name)
	var wall := _src(SPEC + "icewall.webp")
	if wall != null:
		_save(_fit(_trim(_solid(wall, 10.0, 26.0, 2), 3), 512), "res://fx/special/spec_icewall.png")
	var wisp := _src(SPEC + "wisp.webp")
	if wisp != null:
		var w := _lit_trim(_to_light(wisp))
		w.rotate_90(CLOCKWISE)   # her wisp points up the picture; a shot picture points +x
		_save(_fit(w, 192), "res://fx/shots/mirage_wisp.png")
	var bolts := _src(SPEC + "bolts.webp")
	if bolts != null:
		var hw := bolts.get_width() / 2
		var hh := bolts.get_height() / 2
		for i in 4:
			var cell := bolts.get_region(Rect2i((i % 2) * hw, (i / 2) * hh, hw, hh))
			var cut := _hole(_solid(cell, 6.0, 20.0, 2), cell, 6.0, 20.0, 1200)   # the nut, the washer and the gear have a hole
			_save(_sq(_trim(cut, 2), 64), "res://fx/shots/gizmo_junk_%d.png" % i)

# The empty middle of a ring whose own body is as black as the background (the ink tentacle: _hole
# would run on through the body). Only the black joined to the CENTRE of the picture goes, and the
# flood only passes where a 9 x 9 px square is pure black, so it cannot leak out between two suckers
# into the body; the patch is then grown back by that margin and gets the soft ramp at its rim.
func _hole_mid(cut: Image, src: Image, lo: float, span: float, r: int = 4) -> Image:
	var w := src.get_width(); var h := src.get_height()
	var d := src.get_data()
	var o := cut.get_data()
	var ok := PackedByteArray(); ok.resize(w * h)
	for i in w * h:
		ok[i] = 1 if maxi(maxi(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2]) <= 3 else 0
	var er := _spread(ok, w, h, r, 0)          # 1 only where the whole square is pure black
	var seen := PackedByteArray(); seen.resize(w * h)
	var stack: Array = [(h / 2) * w + w / 2]
	if er[stack[0]] == 0:
		print("_hole_mid: the centre of the picture is not black, nothing keyed")
		return cut
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if seen[p] == 1 or er[p] == 0:
			continue
		seen[p] = 1
		var x := p % w
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if p >= w: stack.append(p - w)
		if p < w * (h - 1): stack.append(p + w)
	var hole := _spread(seen, w, h, r + 3, 1)   # grown back, and a little on for the soft rim
	for p in w * h:
		if hole[p] == 0:
			continue
		var m: float = maxf(maxf(d[p * 4], d[p * 4 + 1]), d[p * 4 + 2])
		var a: float = clampf((m - lo) / span, 0.0, 1.0)
		if a >= 1.0:
			continue
		o[p * 4 + 3] = int(a * 255.0)
		if a > 0.0:
			for c in 3:
				o[p * 4 + c] = int(clampf(d[p * 4 + c] / a, 0.0, 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, o)

# a mask grown (want = 1) or shrunk (want = 0) by r px: a pixel takes `want` when any pixel within
# the square of half-side r has it (two passes, across then down)
func _spread(m: PackedByteArray, w: int, h: int, r: int, want: int) -> PackedByteArray:
	var a := PackedByteArray(); a.resize(w * h)
	for y in h:
		for x in w:
			var v := 1 - want
			for k in range(maxi(x - r, 0), mini(x + r, w - 1) + 1):
				if m[y * w + k] == want:
					v = want
					break
			a[y * w + x] = v
	var b := PackedByteArray(); b.resize(w * h)
	for y in h:
		for x in w:
			var v := 1 - want
			for k in range(maxi(y - r, 0), mini(y + r, h - 1) + 1):
				if a[k * w + x] == want:
					v = want
					break
			b[y * w + x] = v
	return b

# a LIGHT picture: brightness -> alpha, the colour kept at full strength (as tools/cut_special.gd)
func _to_light(im: Image) -> Image:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			var a := clampf((m - 0.03) / 0.97, 0.0, 1.0)
			if m > 0.001:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))
	return im

# a light picture cropped to what is lit (alpha over 3%), a few px of margin
func _lit_trim(im: Image) -> Image:
	var box := Rect2i()
	var any := false
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.03:
				box = Rect2i(x, y, 1, 1) if not any else box.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
				any = true
	return im.get_region(box.grow(4).intersection(Rect2i(Vector2i.ZERO, im.get_size()))) if any else im

# GROUP 2  art_src/boxes3 (LUNA-BRIEF-last-boxes.md): the last old boxes, in the supply-pod family
#   ic_gift, ic_pack, ic_kills -> icons/<name>.png 96 px; gifts -> 128 px (the Gifts button on Home)
#   pack_daily / weekly / monthly / starter, coins_4 -> icons/<name>.png 256 px (Store tiles)
#   The black shells (gifts, pack_weekly, pack_monthly, coins_4) are nearly as dark as the background:
#   a low key, so only true black goes. The light ribbon of ic_gift and the cross-hair ring of ic_kills
#   enclose black: keyed away too (_hole).
#   The old sources: art_src/icons2/old/ic_gift_old.webp, ic_pack_old.webp, art_src/store2/<name>_old.webp.
#   The Store icon of the bottom bar (nav3_store*.webp) is cut by tools/cut_nav3.gd.
const BX := "res://art_src/boxes3/"
# name -> [px, key lo, key span, enclosed black keyed away]
const BOXES := {
	"ic_gift": [96, 6.0, 22.0, true], "ic_pack": [96, 4.0, 16.0, false], "ic_kills": [96, 8.0, 24.0, true], "gifts": [128, 4.0, 16.0, false],
	"pack_daily": [256, 4.0, 16.0, false], "pack_weekly": [256, 4.0, 16.0, false], "pack_monthly": [256, 4.0, 16.0, false],
	"pack_starter": [256, 4.0, 16.0, false], "coins_4": [256, 4.0, 16.0, false],
	"ic_chest_u": [96, 4.0, 16.0, false], "ic_chest_e": [96, 4.0, 16.0, false], "ic_chest_l": [96, 4.0, 16.0, false],   # the small pod icons in the vault look (LUNA-BRIEF-fixes-pods-icons-heroes.md)
}

func _group2() -> void:
	for id in BOXES:
		var img := _src(BX + id + ".webp")
		if img == null:
			continue
		var k: Array = BOXES[id]
		var cut := _solid(img, k[1], k[2], 3)
		if k[3]:
			cut = _hole(cut, img, k[1], k[2], 600)
		_save(_sq(_trim(cut, 3), k[0]), "res://icons/%s.png" % id)
	# 2026-12-01 (LUNA-BRIEF-next-small-jobs.md): the three support drones -> drone/support_<id>.png 256 px,
	# the seven link symbols -> icons/link_<id>.png 64 px, the pod card backs -> icons/card_back_<t>.png 256 px wide
	for id in ["shield", "collector", "medic"]:
		var si := _src(BX + "support_%s.webp" % id)
		if si != null:
			_save(_sq(_trim(_solid(si, 5.0, 18.0, 3), 3), 256), "res://drone/support_%s.png" % id)
	for id in ["bulwark", "hospital", "war_room", "arsenal", "drone_bay", "capacitor", "prospector"]:
		var li := _src(BX + "link_%s.webp" % id)
		if li != null:
			_save(_sq(_trim(_solid(li, 6.0, 22.0, 3), 2), 64), "res://icons/link_%s.png" % id)
	for t in ["u", "e", "l"]:
		var ci := _src(BX + "card_back_%s.webp" % t)
		if ci != null:
			var cb := _trim(_solid(ci, 3.0, 10.0, 2), 0)
			cb.resize(256, maxi(1, 256 * cb.get_height() / cb.get_width()), Image.INTERPOLATE_LANCZOS)
			_save(cb, "res://icons/card_back_%s.png" % t)

func _src(path: String) -> Image:
	if not FileAccess.file_exists(path):
		print("%s: not delivered" % path)
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img

func _group1() -> void:
	for id in LAB:
		var img := _src(LQ + id + ".webp")
		if img != null:
			var cut := _solid(img, 10.0, 26.0, 2)
			if id == "ic_lab":   # the black seen through the flask's clamp
				cut = _hole(cut, img, 10.0, 26.0)
			_save(_sq(_trim(cut, 3), 160), "res://icons/%s.png" % id)
	for id in QUEST:
		var img := _src(LQ + id + ".webp")
		if img != null:
			_save(_sq(_trim(_solid(img, 10.0, 26.0, 2), 3), 96), "res://icons/%s.png" % id)
	# the three medal frames: the same box for all, so the empty middle sits in the same place
	var cuts: Array = []
	var box := Rect2i()
	for id in MEDALS:
		var img := _src(LQ + id + ".webp")
		if img == null:
			return
		var cut := _hole(_solid(img, 10.0, 26.0, 2), img, 10.0, 26.0)
		cuts.append(cut)
		box = cut.get_used_rect() if box.size.x == 0 else box.merge(cut.get_used_rect())
	var side := maxi(box.size.x, box.size.y) + 6
	var at := Vector2i(box.position.x - (side - box.size.x) / 2, box.position.y - (side - box.size.y) / 2)
	for i in MEDALS.size():
		var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
		sq.blit_rect(cuts[i], Rect2i(at, Vector2i(side, side)).intersection(Rect2i(Vector2i.ZERO, cuts[i].get_size())), Vector2i(maxi(-at.x, 0), maxi(-at.y, 0)))
		var hr := _hole_rect(sq)
		print("%s: hole centre %.3f, %.3f  radius %.3f (of the side)" % [MEDALS[i], (hr.position.x + hr.size.x * 0.5) / side, (hr.position.y + hr.size.y * 0.5) / side, (hr.size.x + hr.size.y) * 0.25 / side])
		sq.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		_save(sq, "res://icons/%s.png" % MEDALS[i])

# on a square canvas, scaled to px (the object centred)
func _sq(img: Image, px: int) -> Image:
	var side := maxi(img.get_width(), img.get_height())
	var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
	sq.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i((side - img.get_width()) / 2, (side - img.get_height()) / 2))
	sq.resize(px, px, Image.INTERPOLATE_LANCZOS)
	return sq

# Black that the object ENCLOSES (the middle of a medal ring, the gap inside the flask's clamp):
# _solid keeps it solid, because it only clears what is joined to the border. Every enclosed patch
# with at least `min_px` pixels of pure black is keyed away too, with the same soft ramp at its rim.
# Small dark details (a visor, a seam) are smaller than that or not pure black, so they stay.
func _hole(cut: Image, src: Image, lo: float, span: float, min_px: int = 1500) -> Image:
	var w := src.get_width(); var h := src.get_height()
	var d := src.get_data()
	var o := cut.get_data()
	var seen := PackedByteArray(); seen.resize(w * h)
	for start in w * h:
		if seen[start] == 1 or o[start * 4 + 3] < 255 or maxi(maxi(d[start * 4], d[start * 4 + 1]), d[start * 4 + 2]) > 4:
			continue
		var patch: Array = []
		var black := 0
		var stack: Array = [start]
		while not stack.is_empty():
			var p: int = stack.pop_back()
			if seen[p] == 1 or o[p * 4 + 3] < 255:
				continue
			seen[p] = 1
			var m: float = maxf(maxf(d[p * 4], d[p * 4 + 1]), d[p * 4 + 2])
			if m >= lo + span:
				continue   # the object itself: stays solid, the flood stops here
			patch.append(p)
			if m <= lo:
				black += 1
			var x := p % w
			if x > 0: stack.append(p - 1)
			if x < w - 1: stack.append(p + 1)
			if p >= w: stack.append(p - w)
			if p < w * (h - 1): stack.append(p + w)
		if black < min_px:
			continue
		for p in patch:
			var m2: float = maxf(maxf(d[p * 4], d[p * 4 + 1]), d[p * 4 + 2])
			var a: float = clampf((m2 - lo) / span, 0.0, 1.0)
			o[p * 4 + 3] = int(a * 255.0)
			if a > 0.0:
				for c in 3:
					o[p * 4 + c] = int(clampf(d[p * 4 + c] / a, 0.0, 255.0))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, o)

# the see-through middle of a cut medal: the box of the clear pixels joined to the centre
func _hole_rect(img: Image) -> Rect2:
	var w := img.get_width(); var h := img.get_height()
	var cx := w / 2; var cy := h / 2
	var x0 := cx; var x1 := cx; var y0 := cy; var y1 := cy
	while x0 > 0 and img.get_pixel(x0 - 1, cy).a < 0.5: x0 -= 1
	while x1 < w - 1 and img.get_pixel(x1 + 1, cy).a < 0.5: x1 += 1
	var mx := (x0 + x1) / 2
	while y0 > 0 and img.get_pixel(mx, y0 - 1).a < 0.5: y0 -= 1
	while y1 < h - 1 and img.get_pixel(mx, y1 + 1).a < 0.5: y1 += 1
	return Rect2(x0, y0, x1 - x0 + 1, y1 - y0 + 1)
