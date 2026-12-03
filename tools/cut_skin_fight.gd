extends "res://tools/cut_ui_art.gd"
# A SKIN'S FIGHT PIECES, cut by us out of Luna's ONE fight picture (Rudy 2026-12-03: her image tool repaints
# rather than edits, so a skin's figure from above never matches the hero's normal pieces; she paints the
# whole figure from behind with the head clear of the shoulders, the arms held out and the legs apart, and
# we cut it along the joints here).
#   art_src/skins_try/<id>_<skin>/<id>_<skin>_fight_whole.png   (1024 x 1024 on plain black)
#   -> heroes/<id>/skins/<skin>/fight/{helmet, body, flipper, arm, leg_l, leg_r}.png, at HALF the picture's size
#      like every fight piece (hero_fight.gd _put draws them at twice their size)
# and prints the look's kit (pivots in whole-picture px, "pv" inside each piece) for hero_fight.gd LOOK_SETS.
#
# The cuts follow the order the fight draws the pieces in (hero_fight.gd draw): legs, then the arms, then the
# body over the shoulders and the hips, then the head over everything. So each joint is hidden under the
# piece drawn after it, and a cut can be a plain polygon round the part: no hidden part has to be painted.
# A piece = the picture's pixels inside its polygon (black keyed away), cropped to them.
#
# Run: godot --headless --path . --script res://tools/cut_skin_fight.gd   (CUT_ONLY=rook_neon)
#   then --headless --import --path .   A check picture goes to captures_review/skin_fight_<id>_<skin>.png:
#   left, the pieces put back together at rest (it must look like her picture); right, each piece tinted.

const PX_HALF := 0.5

# per look: the source picture, each piece's polygon (whole-picture px) and its pivot (where it turns)
const SPECS := {
	"rook_neon": {
		"src": "res://art_src/skins_try/rook_neon_try3/rook_neon_fight_whole.png",
		"out": "res://heroes/rook/skins/neon/fight/",
		"origin": Vector2(515, 487), "len": 765.0,   # his neck; hood top to soles
		"pieces": {
			# the hood with the headphones: everything above the hood's lower edge
			"helmet": {"pivot": Vector2(500, 310), "poly": [Vector2(296, 300), Vector2(306, 215), Vector2(355, 158), Vector2(440, 124), Vector2(520, 118), Vector2(602, 136), Vector2(662, 182), Vector2(702, 250), Vector2(708, 330), Vector2(702, 412), Vector2(670, 430), Vector2(640, 442), Vector2(620, 472), Vector2(570, 494), Vector2(500, 498), Vector2(440, 492), Vector2(404, 488), Vector2(370, 484), Vector2(330, 470), Vector2(302, 420)]},
			# the jacket, the jetpack and its two pods, the shoulders and the hem (drawn over the arm roots and the hips)
			"body": {"pivot": Vector2(537, 470), "poly": [Vector2(446, 470), Vector2(628, 470), Vector2(628, 506), Vector2(660, 512), Vector2(694, 522), Vector2(698, 600), Vector2(672, 630), Vector2(640, 636), Vector2(606, 664), Vector2(470, 664), Vector2(436, 652), Vector2(400, 648), Vector2(380, 600), Vector2(384, 532), Vector2(430, 520), Vector2(446, 500)]},
			# his left arm, out to the side (it turns at the shoulder, its right end)
			"flipper": {"pivot": Vector2(442, 528), "poly": [Vector2(228, 474), Vector2(300, 472), Vector2(380, 486), Vector2(430, 488), Vector2(462, 492), Vector2(470, 520), Vector2(462, 566), Vector2(420, 580), Vector2(330, 586), Vector2(250, 588), Vector2(226, 560)]},
			# his right arm, raised (painted at an angle: hero_fight turns it back with "skew")
			"arm": {"pivot": Vector2(622, 486), "hand": Vector2(762, 328), "poly": [Vector2(598, 512), Vector2(612, 478), Vector2(630, 456), Vector2(666, 442), Vector2(704, 418), Vector2(720, 370), Vector2(728, 304), Vector2(760, 286), Vector2(800, 300), Vector2(804, 352), Vector2(782, 384), Vector2(750, 436), Vector2(712, 474), Vector2(668, 500), Vector2(636, 520)]},
			# the legs, from under the hem to the soles (the painted jet flames left out: the game draws its own)
			"leg_l": {"pivot": Vector2(482, 662), "poly": [Vector2(446, 628), Vector2(545, 628), Vector2(545, 790), Vector2(512, 820), Vector2(506, 900), Vector2(392, 900), Vector2(394, 846), Vector2(418, 836), Vector2(422, 790), Vector2(446, 760)]},
			"leg_r": {"pivot": Vector2(616, 662), "poly": [Vector2(545, 628), Vector2(646, 628), Vector2(648, 700), Vector2(656, 760), Vector2(682, 790), Vector2(686, 900), Vector2(570, 900), Vector2(566, 820), Vector2(545, 790)]},
		},
		"jets": [Vector2(425, 650), Vector2(655, 640)],
	},
}

# colourways painted over the SAME fight picture (checked with tools/dev/piece_align.gd: shift 0, 0): the look's
# polygons cut them too, from art_src/skins_in/<look>_<cw>_fight_whole.png into the colourway's fight folder
const COLOURWAYS := {"rook_neon": ["arcade", "toxic"]}

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	for key in SPECS:
		if only != "" and only != key:
			continue
		_cut(String(key), SPECS[key])
		for cw in COLOURWAYS.get(key, []):
			var sp: Dictionary = (SPECS[key] as Dictionary).duplicate()
			sp["src"] = "res://art_src/skins_in/%s_%s_fight_whole.png" % [key, cw]
			sp["out"] = String(sp.out).trim_suffix("fight/") + "%s/fight/" % cw
			_cut("%s_%s" % [key, cw], sp)
	quit()

func _cut(key: String, sp: Dictionary) -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(String(sp.src)))
	if src == null:
		print(key, ": no picture at ", sp.src)
		return
	src.convert(Image.FORMAT_RGBA8)
	var keyed := _solid(src, 1.0, 5.0, 3)   # a black street look on black: key only the true black (cut_pose.gd TIGHT_KEY_LOOKS)
	var out := String(sp.out)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var w := keyed.get_width()
	var h := keyed.get_height()
	var back := Image.create(w, h, false, Image.FORMAT_RGBA8)      # the pieces put back together
	var tint := Image.create(w, h, false, Image.FORMAT_RGBA8)      # each piece in its own colour
	var tints := [Color(1, 0.3, 0.3), Color(0.3, 1, 0.3), Color(0.3, 0.5, 1), Color(1, 1, 0.3), Color(1, 0.3, 1), Color(0.3, 1, 1)]
	var kit := {"origin": sp.origin, "len": sp.len, "jets": sp.jets}
	var n := 0
	for pname in ["leg_l", "leg_r", "flipper", "arm", "body", "helmet"]:   # the fight's drawing order
		var pc: Dictionary = sp.pieces[pname]
		var poly := PackedVector2Array(pc.poly)
		var bb := Rect2i(Vector2i(poly[0]), Vector2i.ONE)
		for v in poly:
			bb = bb.expand(Vector2i(v))
		bb = bb.grow(2).intersection(Rect2i(0, 0, w, h))
		var piece := Image.create(bb.size.x, bb.size.y, false, Image.FORMAT_RGBA8)
		var used := Rect2i()
		var any := false
		for y in bb.size.y:
			for x in bb.size.x:
				var p := Vector2(bb.position.x + x + 0.5, bb.position.y + y + 0.5)
				if not Geometry2D.is_point_in_polygon(p, poly):
					continue
				var c := keyed.get_pixel(bb.position.x + x, bb.position.y + y)
				if c.a <= 0.0:
					continue
				piece.set_pixel(x, y, c)
				used = Rect2i(x, y, 1, 1) if not any else used.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
				any = true
				var g := Vector2i(bb.position.x + x, bb.position.y + y)
				back.set_pixelv(g, c)
				tint.set_pixelv(g, Color(tints[n % tints.size()], c.a))
		n += 1
		if not any:
			print(key, " ", pname, ": EMPTY (polygon misses the figure)")
			continue
		used = used.grow(1).intersection(Rect2i(Vector2i.ZERO, piece.get_size()))
		var crop := piece.get_region(used)
		var origin := bb.position + used.position          # the piece's top-left on the whole picture
		var size := Vector2(crop.get_size())
		var pivot: Vector2 = pc.pivot
		var e := {"at": pivot, "pv": ((pivot - Vector2(origin)) / size).snapped(Vector2(0.001, 0.001))}
		if pname == "arm":
			var hand: Vector2 = pc.hand
			var reach := hand - pivot
			var ang := atan2(reach.x, -reach.y)                   # its painted angle off straight up
			e["rot"] = snappedf(ang, 0.01)
			e["top_rot"] = snappedf(ang, 0.01)
			e["skew"] = -snappedf(ang, 0.01)                      # drawn = rot + skew: as painted at rest
			e["hand"] = snappedf(reach.length() / size.y, 0.001)  # hero_fight: hand = pv point + piece height * hand, turned by rot
		kit[pname] = e
		crop.resize(maxi(1, roundi(size.x * PX_HALF)), maxi(1, roundi(size.y * PX_HALF)), Image.INTERPOLATE_LANCZOS)
		_save(crop, out + pname + ".png")
	# the check picture: put back together (left) and tinted (right), with the pivots marked
	var sheet := Image.create(w * 2, h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.16, 0.17, 0.2))
	sheet.blend_rect(back, Rect2i(0, 0, w, h), Vector2i.ZERO)
	sheet.blend_rect(tint, Rect2i(0, 0, w, h), Vector2i(w, 0))
	for pname in sp.pieces:
		var pv: Vector2 = sp.pieces[pname].pivot
		for d in range(-6, 7):
			for side in [0, w]:
				sheet.set_pixel(clampi(int(pv.x) + d + side, 0, w * 2 - 1), clampi(int(pv.y), 0, h - 1), Color.WHITE)
				sheet.set_pixel(clampi(int(pv.x) + side, 0, w * 2 - 1), clampi(int(pv.y) + d, 0, h - 1), Color.WHITE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures_review"))
	sheet.save_png(ProjectSettings.globalize_path("res://captures_review/skin_fight_%s.png" % key))
	print(key, " kit: ", kit)
