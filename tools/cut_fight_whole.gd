extends "res://tools/cut_ui_art.gd"
# FIGHT PIECES TAKEN FROM LUNA'S WHOLE FIGHT PICTURE (rook10, 2026-12-10; REVIEW-rook10.md).
# Three of the first six heroes came with a jet flame painted as a sliver a few pixels wide (Rook 10 x 34, Nyx 12 x 23,
# Sparks 14 x 32 in the game; the later heroes' flames are 30-97 wide): at fight size it was a speck or nothing. And
# Rook's separate body piece was painted squat, from higher up than his whole picture: a collar ring and a small pack,
# so at fight size he read as a helmet on legs. Her WHOLE picture of each (art_src/heroes/<id>/fight/<id>fight_whole.webp,
# the one she approved the figure on) has what is needed, so it is cut from there; nothing is repainted:
#   "body"   the picture's pixels inside a polygon (black keyed away), at half size like every fight piece
#   "flame"  a box of the picture holding one painted flame on black, kept as light (the game adds it over him),
#            scaled to the size the other heroes' flames have ("fit": x and y apart; a longer flame reads at 60 px)
# tools/cut_frost_fight.gd no longer cuts these pieces (it would put the small ones back).
# Run: godot --headless --path . --script res://tools/cut_fight_whole.gd   (CUT_ONLY=rook), then --headless --import --path .
# A check picture goes to captures_review/rook10/cut_<id>.png: the whole picture twice as big with the cuts outlined.

const SPECS := {
	"rook": {
		# the backpack with its two thrusters and fins, and the hips under it: all in front of the arms and the legs
		# on her picture, so a plain polygon round it is the whole piece. Pivot = the kit's body "at".
		"body": {"poly": [
			Vector2(425, 548), Vector2(426, 534), Vector2(431, 526), Vector2(454, 522), Vector2(478, 526), Vector2(482, 534),
			Vector2(487, 532), Vector2(494, 528), Vector2(528, 526), Vector2(562, 528), Vector2(570, 533), Vector2(574, 527), Vector2(580, 517), Vector2(597, 513),
			Vector2(616, 517), Vector2(622, 527), Vector2(623, 540), Vector2(622, 592), Vector2(634, 595), Vector2(650, 606), Vector2(656, 622),
			Vector2(680, 668), Vector2(664, 678), Vector2(664, 698), Vector2(656, 706), Vector2(640, 711), Vector2(624, 705),
			Vector2(612, 716), Vector2(574, 724), Vector2(532, 714), Vector2(490, 724), Vector2(456, 720), Vector2(448, 724),
			Vector2(434, 728), Vector2(412, 724), Vector2(404, 706), Vector2(388, 696), Vector2(408, 646), Vector2(418, 620),
			Vector2(428, 608), Vector2(427, 562)]},
		"flame": {"box": Rect2i(393, 721, 49, 72), "fit": Vector2(1.2, 1.9)},
	},
	"sparks": {
		"flame": {"box": Rect2i(552, 778, 62, 124), "fit": Vector2(0.75, 0.75)},
	},
	"nyx": {
		# the flame at the right corner of her cape: the two under the pack are painted over the cape, this one on black
		"flame": {"box": Rect2i(684, 757, 34, 64), "fit": Vector2(1.1, 1.5)},
	},
}

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	for id in SPECS:
		if only != "" and only != String(id):
			continue
		var sp: Dictionary = SPECS[id]
		var src := Image.load_from_file(ProjectSettings.globalize_path("res://art_src/heroes/%s/fight/%sfight_whole.webp" % [id, id]))
		src.convert(Image.FORMAT_RGBA8)
		var out := "res://heroes/%s/fight/" % id
		var check: Image = src.duplicate()
		check.resize(src.get_width() * 2, src.get_height() * 2, Image.INTERPOLATE_BILINEAR)
		if sp.has("body"):
			var poly := PackedVector2Array(sp.body.poly)
			var keyed := _solid(src.duplicate(), 14.0, 34.0)
			var bb := Rect2i(Vector2i(poly[0]), Vector2i.ONE)
			for v in poly:
				bb = bb.expand(Vector2i(v))
			bb = bb.grow(2)
			var piece := Image.create(bb.size.x, bb.size.y, false, Image.FORMAT_RGBA8)
			for y in bb.size.y:
				for x in bb.size.x:
					if Geometry2D.is_point_in_polygon(Vector2(bb.position.x + x + 0.5, bb.position.y + y + 0.5), poly):
						piece.set_pixel(x, y, keyed.get_pixel(bb.position.x + x, bb.position.y + y))
			var used := piece.get_used_rect()
			var crop := piece.get_region(used)
			crop.fix_alpha_edges()
			var at := Vector2(bb.position + used.position)
			print("%s body: on the whole picture at %s, size %s  (pv = (body at - this corner) / size)" % [id, at, used.size])
			crop.resize(roundi(used.size.x * 0.5), roundi(used.size.y * 0.5), Image.INTERPOLATE_LANCZOS)
			_save(crop, out + "body.png")
			for i in poly.size():
				_line(check, poly[i] * 2.0, poly[(i + 1) % poly.size()] * 2.0, Color(1, 0.9, 0.1))
		if sp.has("flame"):
			var box: Rect2i = sp.flame.box
			var fl := _feather(_light(src.get_region(box)))
			var fit: Vector2 = sp.flame.fit
			fl.resize(maxi(1, roundi(fl.get_width() * fit.x)), maxi(1, roundi(fl.get_height() * fit.y)), Image.INTERPOLATE_CUBIC)
			_save(fl, out + "flame.png")
			var r := Rect2(box)
			for e in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
				_line(check, (e[0] as Vector2) * 2.0, (e[1] as Vector2) * 2.0, Color(0.2, 1, 0.4))
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures_review/rook10"))
		check.save_png(ProjectSettings.globalize_path("res://captures_review/rook10/cut_%s.png" % id))
	quit()

# A box cut out of a picture ends in straight edges where the flame's glow was still lit: the light fades out over
# the top eighth (where it leaves the nozzle) and over a few pixels at the sides and the tip, so no edge shows.
func _feather(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		var ky := smoothstep(0.0, h * 0.12, float(y) + 0.5) * smoothstep(0.0, 4.0, float(h - y) - 0.5)
		for x in w:
			var k := ky * smoothstep(0.0, 4.0, float(x) + 0.5) * smoothstep(0.0, 4.0, float(w - x) - 0.5)
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, 1.0))
	return img

func _line(img: Image, a: Vector2, b: Vector2, col: Color) -> void:
	var n := int(a.distance_to(b)) + 1
	for i in n + 1:
		var p := Vector2i(a.lerp(b, float(i) / n))
		if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
			img.set_pixelv(p, col)
