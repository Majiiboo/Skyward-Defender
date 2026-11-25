extends SceneTree
# STORE ART, step 3 of 3 (needs a window for a second): one contact sheet of everything render.gd
# saved, so the candidates can be judged side by side. Each icon is shown the way people meet it:
# with the rounded corners the Play Store cuts, as the round adaptive icon a phone builds from the
# two layers, and at 48 pixels (real size and enlarged twice) on a dark and a light page.
#
# Run:  godot --path . --script res://tools/dev/store_art/sheet.gd
# SHEET_OUT=C:/some/folder/sheet.png chooses where it goes (default: the _cache folder here).

const ART := "res://store_listing/art/"
const DEFAULT_OUT := "res://tools/dev/store_art/_cache/contact_sheet.png"
const W := 1560
const H := 1816
const PAGE := Color("141925")
const CARD := Color("1d2434")
const INK := Color("f4f8ff")
const DIM := Color("9aa7c0")
const CYAN := Color("4fe0ff")
const ICONS := [
	["A", "Frost's helmet over the storm planet"],
	["B", "The base core inside its ring of light"],
	["C", "Ember, whole, over the ice planet"],
]

class Layer extends Node2D:
	var fn: Callable
	func _draw() -> void:
		fn.call(self)

var _vp: SubViewport
var _frame := 0
var _head: FontVariation
var _body: Font
var _tex := {}

func _initialize() -> void:
	var heavy: FontVariation = load("res://fonts/oxanium_heavy.tres")
	_head = FontVariation.new()
	_head.base_font = heavy.base_font
	_head.variation_opentype = heavy.variation_opentype
	_body = load("res://fonts/inter_text.tres")
	_vp = SubViewport.new()
	_vp.size = Vector2i(W, H)
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var l := Layer.new()
	l.fn = _draw_sheet
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vp.add_child(l)

func _process(_delta: float) -> bool:
	_frame += 1
	if _frame < 6:
		return false
	var out := OS.get_environment("SHEET_OUT")
	if out == "":
		out = ProjectSettings.globalize_path(DEFAULT_OUT)
	var img := _vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(out)
	print("contact sheet: %s  %d x %d" % [out, img.get_width(), img.get_height()])
	return true

# ---------------------------------------------------------------- pictures
func _file(name: String) -> Image:
	var path := ProjectSettings.globalize_path(ART + name)
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	return img

func _small(img: Image, px_w: int, px_h: int) -> Image:
	var out: Image = img.duplicate()
	out.premultiply_alpha()
	out.resize(px_w, px_h, Image.INTERPOLATE_LANCZOS)
	var d := out.get_data()
	for i in d.size() / 4:
		var a: int = d[i * 4 + 3]
		if a > 0 and a < 255:
			d[i * 4] = mini(255, d[i * 4] * 255 / a)
			d[i * 4 + 1] = mini(255, d[i * 4 + 1] * 255 / a)
			d[i * 4 + 2] = mini(255, d[i * 4 + 2] * 255 / a)
	out.set_data(px_w, px_h, false, Image.FORMAT_RGBA8, d)
	return out

func _round(img: Image, radius: float) -> void:
	var s := float(img.get_width())
	for y in img.get_height():
		for x in img.get_width():
			var q := (Vector2(x + 0.5, y + 0.5) - Vector2(s, s) * 0.5).abs() - (Vector2(s, s) * 0.5 - Vector2(radius, radius))
			var sd := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius
			var a := clampf(0.5 - sd, 0.0, 1.0)
			if a < 1.0:
				var px := img.get_pixel(x, y)
				px.a *= a
				img.set_pixel(x, y, px)

# the store icon as Google Play shows it: corners rounded by 30% of its size
func _store(id: String, px: int, zoom: int = 1) -> ImageTexture:
	var key := "store|%s|%d|%d" % [id, px, zoom]
	if not _tex.has(key):
		var img := _file("icon_%s_512.png" % id)
		if img == null:
			return null
		_round(img, 512.0 * 0.30)
		var out := _small(img, px, px)
		if zoom > 1:
			out.resize(px * zoom, px * zoom, Image.INTERPOLATE_NEAREST)
		_tex[key] = ImageTexture.create_from_image(out)
	return _tex[key]

# the adaptive icon as a phone shows it: front layer over back layer, the middle 288, cut round
func _phone(id: String, px: int, zoom: int = 1) -> ImageTexture:
	var key := "phone|%s|%d|%d" % [id, px, zoom]
	if not _tex.has(key):
		var bg := _file("icon_%s_bg_432.png" % id)
		var fg := _file("icon_%s_fg_432.png" % id)
		if bg == null or fg == null:
			return null
		bg.blend_rect(fg, Rect2i(0, 0, 432, 432), Vector2i.ZERO)
		var crop := bg.get_region(Rect2i(72, 72, 288, 288))
		_round(crop, 144.0)
		var out := _small(crop, px, px)
		if zoom > 1:
			out.resize(px * zoom, px * zoom, Image.INTERPOLATE_NEAREST)
		_tex[key] = ImageTexture.create_from_image(out)
	return _tex[key]

func _plain(name: String, px_w: int, px_h: int) -> ImageTexture:
	var key := "plain|%s|%d|%d" % [name, px_w, px_h]
	if not _tex.has(key):
		var img := _file(name)
		if img == null:
			return null
		_tex[key] = ImageTexture.create_from_image(_small(img, px_w, px_h))
	return _tex[key]

# ---------------------------------------------------------------- the sheet
func _say(c: CanvasItem, at: Vector2, text: String, size: int = 13, col: Color = DIM) -> void:
	c.draw_string(_body, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _title(c: CanvasItem, at: Vector2, text: String, size: int = 22) -> void:
	c.draw_string(_head, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, INK)

func _checker(c: CanvasItem, r: Rect2) -> void:
	var s := 12.0
	var y := 0.0
	var row := 0
	while y < r.size.y:
		var x := 0.0
		var col := row
		while x < r.size.x:
			var cell := Rect2(r.position + Vector2(x, y), Vector2(minf(s, r.size.x - x), minf(s, r.size.y - y)))
			c.draw_rect(cell, Color("5b6577") if col % 2 == 0 else Color("7a8496"))
			x += s
			col += 1
		y += s
		row += 1

func _show(c: CanvasItem, t: Texture2D, at: Vector2) -> void:
	if t != null:
		c.draw_texture(t, at)

func _draw_sheet(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, W, H), PAGE)
	_title(c, Vector2(30, 46), "STORE ART CANDIDATES", 28)
	_say(c, Vector2(30, 70), "Three icons, two store banners, the boot logo. Every picture is made from art already in the game.", 14)
	var y := 96.0
	for row in ICONS:
		var id: String = row[0]
		c.draw_rect(Rect2(20, y, W - 40, 318), CARD)
		_title(c, Vector2(40, y + 34), "ICON " + id)
		_say(c, Vector2(140, y + 33), String(row[1]), 15, INK)
		# big: the Play Store view
		_show(c, _store(id, 256), Vector2(40, y + 50))
		_say(c, Vector2(310, y + 62), "Play Store (512 file, corners", 12)
		_say(c, Vector2(310, y + 78), "cut by Google), shown at 256", 12)
		# the phone view
		_show(c, _phone(id, 176), Vector2(516, y + 56))
		_say(c, Vector2(516, y + 250), "On a phone (adaptive, round)", 12)
		# the two layers and the legacy icon
		_checker(c, Rect2(724, y + 56, 132, 132))
		_show(c, _plain("icon_%s_fg_432.png" % id, 132, 132), Vector2(724, y + 56))
		_say(c, Vector2(724, y + 206), "front layer 432", 12)
		_show(c, _plain("icon_%s_bg_432.png" % id, 132, 132), Vector2(872, y + 56))
		_say(c, Vector2(872, y + 206), "back layer 432", 12)
		_checker(c, Rect2(1020, y + 56, 96, 96))
		_show(c, _plain("icon_%s_192.png" % id, 96, 96), Vector2(1020, y + 56))
		_say(c, Vector2(1020, y + 170), "legacy 192", 12)
		var mono := _plain("icon_%s_mono_432.png" % id, 96, 96)
		if mono != null:   # the optional one-colour layer, shown the way a phone tints it
			c.draw_rect(Rect2(1020, y + 186, 96, 96), Color("3d5a80"))
			c.draw_texture(mono, Vector2(1020, y + 186), Color("dbe9ff"))
			_say(c, Vector2(1020, y + 300), "one colour (optional)", 12)
		# 48 px: real size and three times enlarged, on dark and on light
		_say(c, Vector2(1150, y + 50), "At 48 px (real size, and x2)", 12)
		c.draw_rect(Rect2(1150, y + 60, 380, 118), Color("0b0d12"))
		c.draw_rect(Rect2(1150, y + 182, 380, 118), Color("f2f3f5"))
		for k in 2:
			var by := y + 60 + k * 122
			_show(c, _store(id, 48), Vector2(1164, by + 35))
			_show(c, _store(id, 48, 2), Vector2(1224, by + 11))
			_show(c, _phone(id, 48), Vector2(1344, by + 35))
			_show(c, _phone(id, 48, 2), Vector2(1404, by + 11))
		_say(c, Vector2(310, y + 110), "Reads at 48 px? Look right.", 12)
		y += 332
	# the banners
	c.draw_rect(Rect2(20, y, W - 40, 432), CARD)
	_title(c, Vector2(40, y + 34), "FEATURE GRAPHIC  1024 x 500")
	_show(c, _plain("feature_A_1024x500.png", 740, 361), Vector2(30, y + 50))
	_show(c, _plain("feature_B_1024x500.png", 740, 361), Vector2(790, y + 50))
	_say(c, Vector2(30, y + 426), "A: the name over three heroes and the storm planet", 13)
	_say(c, Vector2(790, y + 426), "B: the fight as you play it, the name small", 13)
	y += 446
	# the boot logo
	c.draw_rect(Rect2(20, y, W - 40, 262), CARD)
	_title(c, Vector2(40, y + 34), "BOOT LOGO  720 x 240")
	_show(c, _plain("splash_logo_on_navy.png", 600, 200), Vector2(40, y + 48))
	_checker(c, Rect2(700, y + 48, 600, 200))
	_show(c, _plain("splash_logo.png", 600, 200), Vector2(700, y + 48))
	_say(c, Vector2(1316, y + 70), "left: on the game's navy", 12)
	_say(c, Vector2(1316, y + 88), "right: the see-through one", 12)
	_say(c, Vector2(1316, y + 106), "(checks = clear)", 12)
