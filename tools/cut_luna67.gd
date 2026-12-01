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
	quit()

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
