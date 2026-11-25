extends SceneTree
# STORE ART, step 2 of 3 (needs a window: one pops up for a second or two).
# Composes the app icon, the store banner and the boot logo out of pictures the game already has:
# Luna s heroes, planets, star fields, base and bugs are PLACED, scaled, cropped and lit with soft
# glows; the name is set in the game s title font. Nothing is painted or redrawn here.
# Each picture is drawn into its own off-screen view of the exact pixel size and saved as a PNG
# under store_listing/art/ (see the README there for what each file is for).
#
# Run (after prep.gd):  godot --path . --script res://tools/dev/store_art/render.gd
# ART_ONLY=icons | icon_A | icon_B | icon_C | feature_A | feature_B | splash  renders only that.
# Keep an override.cfg with a separate save folder next to project.godot while it runs (the
# game s rule for every dev run), although this script never reads or writes a save.

const OUT := "res://store_listing/art/"
const CACHE := "res://tools/dev/store_art/_cache/"
const STARS := "res://art_src/skies/hive/stars.webp"   # 1600 x 3200: the blue star field, a teal cloud band across its top
const NAVY := Color("070c18")
const CYAN := Color("4fe0ff")
const INK := Color("f4f8ff")
const GAME_NAME := "SKYBOUND DEFENDER"

# where the helmet sits inside Frost s bust picture (shares of its width / height), measured by eye
const BUST_HELMET := Vector2(0.492, 0.395)
const BUST_HELMET_W := 0.82

class Layer extends Node2D:
	var fn: Callable
	func _draw() -> void:
		fn.call(self)

var _shots: Array = []      # [view, file name, "opaque" | "rgb" | "clear"]
var _frame := 0
var _texc := {}
var _title: FontVariation
var _glow: ImageTexture
var _dark: ImageTexture

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if not FileAccess.file_exists(ProjectSettings.globalize_path(CACHE + "frost_bust.png")):
		push_error("store art: run tools/dev/store_art/prep.gd first")
		quit(1)
		return
	# the game s title font (Oxanium at its heavy weight), with a touch of space between letters
	var heavy: FontVariation = load("res://fonts/oxanium_heavy.tres")
	_title = FontVariation.new()
	_title.base_font = heavy.base_font
	_title.variation_opentype = heavy.variation_opentype
	_title.spacing_glyph = 2
	_glow = _make_glow()
	_dark = _make_vignette()
	var only := OS.get_environment("ART_ONLY")
	for id in ["A", "B", "C"]:
		if only == "" or only == "icons" or only == "icon_" + id:
			# the store icon fills its whole square; an adaptive layer is 432 wide but the phone
			# only shows its middle 288, so the same layout is drawn 288 wide in the middle of it
			_icon(id, 512, 512.0, "full", "icon_%s_512.png" % id)
			_icon(id, 432, 288.0, "fg", "icon_%s_fg_432.png" % id)
			_icon(id, 432, 288.0, "bg", "icon_%s_bg_432.png" % id)
	if only == "" or only == "feature_A":
		_feature_a()
	if only == "" or only == "feature_B":
		_feature_b()
	if only == "" or only == "splash":
		_splash(true)
		_splash(false)

func _process(_delta: float) -> bool:
	_frame += 1
	if _frame < 6:
		return false
	for s in _shots:
		var vp: SubViewport = s[0]
		var img: Image = vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		match String(s[2]):
			"clear":
				_unpremult(img)
			"rgb":       # 24-bit, no alpha at all (the feature graphic)
				img.convert(Image.FORMAT_RGB8)
			_:           # 32-bit with every pixel solid
				img.convert(Image.FORMAT_RGB8)
				img.convert(Image.FORMAT_RGBA8)
		img.save_png(ProjectSettings.globalize_path(OUT + String(s[1])))
		print("%-28s %d x %d" % [s[1], img.get_width(), img.get_height()])
	_legacy()
	_mono()
	return true

# the legacy launcher icon (Android 7 and older show it as it is): the store icon at 192 px
# with its corners rounded off
func _legacy() -> void:
	for id in ["A", "B", "C"]:
		var src := ProjectSettings.globalize_path(OUT + "icon_%s_512.png" % id)
		if not FileAccess.file_exists(src):
			continue
		var img := Image.load_from_file(src)
		img.convert(Image.FORMAT_RGBA8)
		img.resize(192, 192, Image.INTERPOLATE_LANCZOS)
		_round_corners(img, 192.0 * 0.22)
		img.save_png(ProjectSettings.globalize_path(OUT + "icon_%s_192.png" % id))
		print("%-28s 192 x 192" % ("icon_%s_192.png" % id))

# the optional one-colour layer for Android 13 "themed icons" (the phone tints it itself): the
# light parts of icon A s front layer in plain white, the dark parts clear. A stand-in only: a
# themed icon wants a flat drawn shape, which is the artist s to make.
func _mono() -> void:
	var src := ProjectSettings.globalize_path(OUT + "icon_A_fg_432.png")
	if not FileAccess.file_exists(src):
		return
	var img := Image.load_from_file(src)
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var p := img.get_pixel(x, y)
			var lum := 0.299 * p.r + 0.587 * p.g + 0.114 * p.b
			img.set_pixel(x, y, Color(1, 1, 1, p.a * smoothstep(0.46, 0.6, lum)))
	img.save_png(ProjectSettings.globalize_path(OUT + "icon_A_mono_432.png"))
	print("%-28s 432 x 432" % "icon_A_mono_432.png")

# ---------------------------------------------------------------- views, layers, pictures
func _view(w: int, h: int, clear: bool) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(w, h)
	vp.transparent_bg = clear
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	return vp

func _layer(vp: SubViewport, fn: Callable, add: bool = false, at: Vector2 = Vector2.ZERO, zoom: float = 1.0) -> void:
	var l := Layer.new()
	l.fn = fn
	l.position = at
	l.scale = Vector2(zoom, zoom)
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if add:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		l.material = m
	vp.add_child(l)

func _image(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null:
		push_error("store art: cannot read " + path)
		return Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.convert(Image.FORMAT_RGBA8)
	return img

# a picture as a texture of exactly this size (0 = follow the picture s shape), resized once
# with a good filter so the screen draws it pixel for pixel
func _pic(path: String, w: int, h: int = 0, flip: bool = false, region: Rect2i = Rect2i()) -> ImageTexture:
	var key := "%s|%d|%d|%s|%s" % [path, w, h, str(flip), str(region)]
	if not _texc.has(key):
		var img := _image(path)
		if region.size != Vector2i.ZERO:
			img = img.get_region(region)
		if flip:
			img.flip_x()
		_texc[key] = ImageTexture.create_from_image(_sized(img, w, h))
	return _texc[key]

func _sized(img: Image, w: int, h: int) -> Image:
	if w <= 0:
		w = maxi(1, roundi(h * float(img.get_width()) / img.get_height()))
	if h <= 0:
		h = maxi(1, roundi(w * float(img.get_height()) / img.get_width()))
	var clear := img.detect_alpha() != Image.ALPHA_NONE
	if clear:
		img.premultiply_alpha()   # so the black under a clear edge never bleeds into it
	img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	if clear:
		_unpremult(img)
		img.fix_alpha_edges()
	return img

func _unpremult(img: Image) -> void:
	var d := img.get_data()
	for i in d.size() / 4:
		var a: int = d[i * 4 + 3]
		if a > 0 and a < 255:
			d[i * 4] = mini(255, d[i * 4] * 255 / a)
			d[i * 4 + 1] = mini(255, d[i * 4 + 1] * 255 / a)
			d[i * 4 + 2] = mini(255, d[i * 4 + 2] * 255 / a)
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)

# a soft round light: white, strongest in the middle, gone at the rim
func _make_glow() -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var floor_v := exp(-4.5)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			var a := 0.0
			if r < 1.0:
				a = clampf((exp(-4.5 * r * r) - floor_v) / (1.0 - floor_v), 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

# darker toward the corners
func _make_vignette() -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
			img.set_pixel(x, y, Color(0, 0, 0, smoothstep(0.62, 1.42, r)))
	return ImageTexture.create_from_image(img)

# a thin ring of light with a soft halo (rel = its radius as a share of the half size)
func _ring_tex(rel: float, soft: float, sharp: float) -> ImageTexture:
	var key := "ring|%f|%f|%f" % [rel, soft, sharp]
	if not _texc.has(key):
		var n := 768
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				var d := r - rel
				var a := 0.42 * exp(-(d * d) / (soft * soft)) + exp(-(d * d) / (sharp * sharp))
				img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
		_texc[key] = ImageTexture.create_from_image(img)
	return _texc[key]

func _put(c: CanvasItem, t: Texture2D, centre: Vector2, col: Color = Color.WHITE) -> void:
	c.draw_texture(t, (centre - t.get_size() * 0.5).round(), col)

func _light(c: CanvasItem, centre: Vector2, radius: float, col: Color) -> void:
	c.draw_texture_rect(_glow, Rect2(centre - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, col)

func _oval(c: CanvasItem, centre: Vector2, rx: float, ry: float, col: Color) -> void:
	c.draw_texture_rect(_glow, Rect2(centre - Vector2(rx, ry), Vector2(rx, ry) * 2.0), false, col)

func _round_corners(img: Image, radius: float) -> void:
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

# Frost s bust with its cut sides and cut chest fading out (her render stops at the frame)
func _bust(w: int) -> ImageTexture:
	var key := "bust|%d" % w
	if not _texc.has(key):
		var img := _image(CACHE + "frost_bust.png")
		var iw := img.get_width()
		var ih := img.get_height()
		for y in ih:
			for x in iw:
				var k := smoothstep(0.0, 0.07, float(x) / iw) * smoothstep(0.0, 0.07, float(iw - 1 - x) / iw) * smoothstep(0.0, 0.10, float(ih - 1 - y) / ih)
				if k < 1.0:
					var px := img.get_pixel(x, y)
					px.a *= k
					img.set_pixel(x, y, px)
		_texc[key] = ImageTexture.create_from_image(_sized(img, w, 0))
	return _texc[key]

# ---------------------------------------------------------------- the three icons
# c_px = the canvas, v = the part of it a viewer sees (all of the store icon, the middle 288 of
# an adaptive layer). Every size and place below is a share of v, measured from the middle.
func _icon(id: String, c_px: int, v: float, mode: String, file: String) -> void:
	var vp := _view(c_px, c_px, mode == "fg")
	var mid := Vector2(c_px, c_px) * 0.5
	if mode != "fg":
		_layer(vp, _icon_back.bind(id, c_px, v, mid))
		_layer(vp, _icon_back_light.bind(id, v, mid), true)
	if mode != "bg":
		_layer(vp, _icon_front.bind(id, v, mid))
	if mode == "full":
		_layer(vp, _icon_shade.bind(c_px))
	_shots.append([vp, file, "clear" if mode == "fg" else "opaque"])

func _icon_shade(c: CanvasItem, c_px: int) -> void:
	c.draw_texture_rect(_dark, Rect2(0, 0, c_px, c_px), false, Color(1, 1, 1, 0.5))

func _icon_back(c: CanvasItem, id: String, c_px: int, v: float, mid: Vector2) -> void:
	c.draw_rect(Rect2(0, 0, c_px, c_px), NAVY)
	var sw := roundi(v * 1.56)
	match id:
		"A":   # stars with the teal cloud up top, the storm planet s rim low behind the helmet
			_put(c, _pic(STARS, sw, sw, false, Rect2i(150, 60, 1300, 1300)), mid)
			var pw := roundi(v * 1.8)
			var planet := _pic(CACHE + "planet_plasma.png", pw)
			c.draw_texture(planet, Vector2(mid.x - 0.55 * pw, mid.y + 0.02 * v - 0.372 * planet.get_height()).round(), Color(0.92, 0.9, 1.0))
		"B":   # a quiet star field: the base and its ring carry this one
			_put(c, _pic(STARS, sw, sw, false, Rect2i(0, 1500, 1600, 1600)), mid, Color(1, 1, 1, 0.9))
		"C":   # the ice planet, wide and bright, under a dark sky
			_put(c, _pic(STARS, sw, sw, false, Rect2i(150, 300, 1300, 1300)), mid, Color(1, 1, 1, 0.85))
			var cw := roundi(v * 1.9)
			var ice := _pic(CACHE + "planet_crystal.png", cw)
			c.draw_texture(ice, Vector2(mid.x - 0.5 * cw, mid.y + 0.19 * v - 0.57 * ice.get_height()).round())

func _icon_back_light(c: CanvasItem, id: String, v: float, mid: Vector2) -> void:
	match id:
		"A":
			_light(c, mid + Vector2(0, -0.03 * v), 0.66 * v, Color(0.31, 0.75, 1.0, 0.55))
			_light(c, mid + Vector2(0, -0.03 * v), 0.44 * v, Color(0.7, 0.95, 1.0, 0.35))
		"B":
			_light(c, mid + Vector2(0, 0.02 * v), 0.74 * v, Color(0.16, 0.5, 1.0, 0.7))
			_light(c, mid + Vector2(0, 0.04 * v), 0.46 * v, Color(0.31, 0.88, 1.0, 0.55))
			var ring := _ring_tex(0.86, 0.085, 0.016)
			c.draw_texture_rect(ring, Rect2(mid - Vector2(0.5, 0.5) * v, Vector2(v, v)), false, CYAN.lerp(Color.WHITE, 0.35))
		"C":
			_light(c, mid + Vector2(0, -0.06 * v), 0.56 * v, Color(0.45, 0.8, 1.0, 0.5))

func _icon_front(c: CanvasItem, id: String, v: float, mid: Vector2) -> void:
	match id:
		"A":   # the helmet 80% of the view wide, a touch above the middle
			var bust := _bust(roundi(0.80 * v / BUST_HELMET_W))
			var bs := bust.get_size()
			c.draw_texture(bust, (mid + Vector2(0, -0.03 * v) - Vector2(bs.x * BUST_HELMET.x, bs.y * BUST_HELMET.y)).round())
		"B":   # the base s core, the ring of light round it, its eye lit
			var w := roundi(0.66 * v)
			var core := _pic("res://base/core.png", w)
			var at := (mid + Vector2(-0.5 * w, -0.19 * v)).round()
			c.draw_texture(core, at)
			c.draw_texture(_pic("res://base/core_light.png", w), at)
			var eye := at + core.get_size() * Backdrop.CORE_EYE_IN
			_light(c, eye, 0.17 * v, Color(0.6, 0.97, 1.0, 0.55))
			_light(c, eye, 0.07 * v, Color(1, 1, 1, 0.9))
		"C":   # Ember, whole, 86% of the view tall (she still fits inside a round phone icon)
			_put(c, _pic(CACHE + "hero_ember.png", 0, roundi(0.86 * v)), mid + Vector2(0, -0.005 * v))

# ---------------------------------------------------------------- the two banners (1024 x 500)
func _name(c: CanvasItem, text: String, centre_x: float, baseline: float, size: int, line_w: float) -> void:
	var w := _title.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := Vector2(roundf(centre_x - w * 0.5), baseline)
	c.draw_string_outline(_title, at + Vector2(0, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, maxi(4, size / 7), Color(NAVY, 0.55))
	c.draw_string(_title, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, INK)
	if line_w > 0.0:
		var th := maxf(2.0, roundf(size * 0.05))
		c.draw_rect(Rect2(roundf(centre_x - line_w * 0.5), roundf(baseline + size * 0.3), line_w, th), CYAN)

# A: the name on top, three heroes lined up over the storm planet
func _feature_a() -> void:
	var vp := _view(1024, 500, false)
	_layer(vp, _fa_sky)
	_layer(vp, _fa_light, true)
	_layer(vp, _fa_cast)
	_shots.append([vp, "feature_A_1024x500.png", "rgb"])

func _fa_sky(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 1024, 500), NAVY)
	c.draw_texture(_pic(STARS, 1024, 500, false, Rect2i(0, 0, 1600, 781)), Vector2.ZERO)
	var planet := _pic(CACHE + "planet_plasma.png", 1220)
	c.draw_texture(planet, Vector2(512 - 0.55 * 1220, 322 - 0.372 * planet.get_height()).round())

func _fa_light(c: CanvasItem) -> void:
	_oval(c, Vector2(512, 300), 620, 330, Color(0.2, 0.45, 1.0, 0.32))
	_light(c, Vector2(292, 200), 190, Color(0.55, 0.6, 1.0, 0.5))
	_light(c, Vector2(512, 190), 230, Color(0.31, 0.88, 1.0, 0.42))
	_light(c, Vector2(736, 200), 190, Color(1.0, 0.7, 0.35, 0.32))

func _fa_cast(c: CanvasItem) -> void:
	_oval(c, Vector2(512, 62), 470, 86, Color(0.01, 0.03, 0.08, 0.6))
	var feet := 478.0
	var rook := _pic("res://heroes/rook/t3/turn_3.png", 0, 340)
	c.draw_texture(rook, Vector2(292 - rook.get_width() * 0.5, feet - 6 - 340).round())
	var ember := _pic(CACHE + "hero_ember.png", 0, 340, true)
	c.draw_texture(ember, Vector2(736 - ember.get_width() * 0.5, feet - 4 - 340).round())
	var frost := _pic(CACHE + "hero_frost.png", 0, 366)
	c.draw_texture(frost, Vector2(512 - frost.get_width() * 0.5, feet - 366).round())
	_name(c, GAME_NAME, 512, 84, 60, 260)

# B: the fight as you play it: Frost from behind, firing up into a formation over the base
const FORMATION := [   # [picture, centre x, centre y, width, turn]
	["res://enemies/spitter.png", 566, 60, 112, 0.0],
	["res://enemies/scout.png", 440, 92, 88, 0.10],
	["res://enemies/scout.png", 692, 92, 88, -0.10],
	["res://enemies/drifter.png", 322, 138, 108, 0.17],
	["res://enemies/drifter.png", 810, 138, 108, -0.17],
	["res://enemies/scout.png", 214, 196, 80, 0.26],
	["res://enemies/scout.png", 918, 196, 80, -0.26],
	["res://enemies/diver.png", 116, 262, 44, 0.3],
	["res://enemies/diver.png", 1010, 262, 44, -0.3],
]
const BASE_PODS := ["shield_gen", "armory", "reactor", "radar"]
const BASE_ZOOM := 1.25                 # the base a quarter bigger than on a 480-wide phone screen
const BASE_AT := Vector2(512, 474)      # the middle of its ground line on the banner
const FB_HERO_H := 250
const FB_TARGET := Vector2(566, 84)     # where the pellets land: the underside of the lead bug

func _fb_hero() -> ImageTexture:
	return _pic(CACHE + "hero_frost_back.png", 0, FB_HERO_H)

func _fb_hero_at() -> Vector2:
	return Vector2(500 - _fb_hero().get_width() * 0.5, 160).round()

func _feature_b() -> void:
	var vp := _view(1024, 500, false)
	_layer(vp, _fb_sky)
	_layer(vp, _fb_light, true)
	# the base is drawn by the game s own code, which works in phone-screen units: the layer
	# itself is moved and enlarged (that code resets any transform set while drawing)
	_layer(vp, _fb_base, false, BASE_AT - Vector2(240.0 * BASE_ZOOM, 0), BASE_ZOOM)
	_layer(vp, _fb_bugs)
	_layer(vp, _fb_shots, true)
	_layer(vp, _fb_front)
	_shots.append([vp, "feature_B_1024x500.png", "rgb"])

func _fb_sky(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 1024, 500), NAVY)
	c.draw_texture(_pic(STARS, 1024, 500, false, Rect2i(0, 120, 1600, 781)), Vector2.ZERO)
	var planet := _pic(CACHE + "planet_hive.png", 1180)
	c.draw_texture(planet, Vector2(512 - 0.5 * 1180, 372 - 0.47 * planet.get_height()).round())

func _fb_light(c: CanvasItem) -> void:
	_oval(c, Vector2(512, 250), 600, 300, Color(0.15, 0.42, 1.0, 0.3))

func _fb_base(c: CanvasItem) -> void:
	# the game s own base (core, four built pods, force field), exactly as the fight draws it
	var pods: Array = []
	for id in BASE_PODS:
		pods.append({"open": true, "level": 10, "flash": 0.0, "col": Base.BUILDINGS[id].col, "tex": Base.pic(id)})
	Backdrop.draw_base_shade(c, Vector2(240, 0), 300.0, 112.0)
	Backdrop.draw_core_base(c, 480.0, 0.0, 30.0, 1.3, pods, 1.0)
	Backdrop.draw_force_field(c, Vector2(240, 0), 300.0, 112.0, 1.0, 1.0, 0.8)

func _fb_bugs(c: CanvasItem) -> void:
	for f in FORMATION:
		var bug := _pic(String(f[0]), int(f[3]))
		c.draw_set_transform(Vector2(f[1], f[2]), float(f[4]), Vector2.ONE)
		c.draw_texture(bug, -bug.get_size() * 0.5)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _fb_shots(c: CanvasItem) -> void:
	# Luna s ice pellets on their way up, and her hit splash on the bug they reach
	var muzzle := _fb_hero_at() + Vector2(_fb_hero().get_width() * 0.862, 4)
	_put(c, _pic("res://fx/shots/frost_hit.png", 72), FB_TARGET)
	var pellet := _pic("res://fx/shots/frost_pellet.png", 50)
	for i in 3:
		c.draw_set_transform(muzzle.lerp(FB_TARGET, 0.2 + 0.26 * i), (FB_TARGET - muzzle).angle(), Vector2.ONE)
		c.draw_texture(pellet, -pellet.get_size() * 0.5)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_light(c, muzzle, 22, Color(0.6, 0.95, 1.0, 0.7))

func _fb_front(c: CanvasItem) -> void:
	c.draw_texture(_fb_hero(), _fb_hero_at())
	_oval(c, Vector2(268, 286), 170, 70, Color(0.01, 0.03, 0.08, 0.5))
	_name(c, "SKYBOUND", 268, 286, 34, 0.0)
	_name(c, "DEFENDER", 268, 322, 34, 150.0)

# ---------------------------------------------------------------- the boot logo (720 x 240)
func _splash(clear: bool) -> void:
	var vp := _view(720, 240, clear)
	_layer(vp, _splash_draw.bind(clear))
	_shots.append([vp, "splash_logo.png" if clear else "splash_logo_on_navy.png", "clear" if clear else "opaque"])

func _splash_draw(c: CanvasItem, clear: bool) -> void:
	if not clear:
		c.draw_rect(Rect2(0, 0, 720, 240), NAVY)
	var size := 60
	var w := _title.get_string_size(GAME_NAME, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	c.draw_string(_title, Vector2(roundf(360 - w * 0.5), 128), GAME_NAME, HORIZONTAL_ALIGNMENT_LEFT, -1, size, INK)
	c.draw_rect(Rect2(360 - 110, 152, 220, 3), CYAN)
