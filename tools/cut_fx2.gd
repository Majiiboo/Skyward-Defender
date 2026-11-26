extends SceneTree
# Luna's effects pack 2 (LUNA-BRIEF-fx-pack-2.md): art_src/fx/fx_<name>.webp, 1024 square on black
# -> fx/pack2/<name>.png. Four kinds of picture:
#   LIGHT / WHITE  brightness becomes the alpha, the colour is kept (as tools/cut_fx1.gd)
#   GLOW           light with DARK parts inside it (lava crust, bubbles): the glow round it is keyed as
#                  light, what the bright rim encloses stays solid, so it also reads on the normal layer
#   SOLID          an object: the black joined to the picture's border is flood-filled away, its dark
#                  insides stay (as the coil in tools/cut_special.gd), then cropped to the object
#   STRIP          runs top to bottom: the middle cut out, the sides faded, the ends cross-faded
#   godot --headless --path . --script res://tools/cut_fx2.gd     (then --import)

const FLOOR := 0.03
const KEY := 0.09        # a SOLID object: darker than this and joined to the border = background
const GLOW_KEY := 0.22   # a GLOW picture: dimmer than this and joined to the border = glow, not body
# name -> size out (the whole 1024 picture)
const LIGHT := {"aura_ring": 384, "shield_bubble": 256, "field": 256,
	"strike_scrap": 256, "strike_eruption": 256, "strike_shards": 256, "strike_lightning": 256, "strike_laser": 256}
const GLOW := {"lava_pool": 256}
# cropped to what is painted (+ pad), then to this height: [height out, pad, kind]
const CROPPED := {"mark": [128, 12, "light"], "shot_bossgoo": [160, 10, "glow"], "shot_poison": [160, 10, "glow"],
	"shot_lava": [160, 10, "glow"], "shot_rivet": [128, 10, "glow"], "runner_streak": [224, 6, "light"],
	"rod": [160, 4, "solid"], "hunter": [128, 4, "solid"], "spore_pod": [128, 4, "solid"]}
const DOME_W := 768
# strip: [x of the left edge, width kept (of 1024), width out, height out, side fade share, rows cross-faded]
const STRIPS := {"lane": [342, 340, 85, 256, 0.22, 0], "coolant_mist": [258, 560, 140, 256, 0.4, 40]}

func _lum(c: Color) -> float:
	return maxf(c.r, maxf(c.g, c.b))

func _light(im: Image) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := _lum(c)
			var a := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			if m > 0.001:
				im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))

# 1 where a pixel is background: dimmer than `key` and joined to the border through such pixels
func _flood(im: Image, key: float) -> PackedByteArray:
	var w := im.get_width()
	var h := im.get_height()
	var bg := PackedByteArray()
	bg.resize(w * h)
	var stack: Array[int] = []
	for x in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var i: int = stack.pop_back()
		if bg[i] == 1:
			continue
		var px := i % w
		var py := i / w
		if _lum(im.get_pixel(px, py)) > key:
			continue
		bg[i] = 1
		if px > 0: stack.append(i - 1)
		if px < w - 1: stack.append(i + 1)
		if py > 0: stack.append(i - w)
		if py < h - 1: stack.append(i + w)
	return bg

func _solid(im: Image) -> void:
	var w := im.get_width()
	var bg := _flood(im, KEY)
	for y in im.get_height():
		for x in w:
			if bg[y * w + x] == 1:
				im.set_pixel(x, y, Color(0, 0, 0, 0))

# light outside, solid inside: alpha runs from the brightness (the glow) up to 1 (the body), and the
# colour is divided by it, so on black it looks exactly as painted
func _glow(im: Image) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var bg := _flood(im, GLOW_KEY)
	var mask := Image.create(w, h, false, Image.FORMAT_L8)
	for y in h:
		for x in w:
			mask.set_pixel(x, y, Color(0, 0, 0) if bg[y * w + x] == 1 else Color(1, 1, 1))
	mask.resize(w / 4, h / 4, Image.INTERPOLATE_BILINEAR)   # a soft edge between the two
	mask.resize(w, h, Image.INTERPOLATE_BILINEAR)
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			var m := _lum(c)
			var a0 := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			var a := lerpf(a0, 1.0, mask.get_pixel(x, y).r)
			if a > 0.004:
				im.set_pixel(x, y, Color(minf(c.r / a, 1.0), minf(c.g / a, 1.0), minf(c.b / a, 1.0), a))
			else:
				im.set_pixel(x, y, Color(1, 1, 1, 0))

func _bbox(im: Image, rows: Vector2i, thr: float) -> Rect2i:
	var x0 := 99999
	var y0 := 99999
	var x1 := -1
	var y1 := -1
	for y in range(rows.x, rows.y):
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a > 0.02 and _lum(c) > thr:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func _pad(r: Rect2i, pad: int, im: Image) -> Rect2i:
	return r.grow(pad).intersection(Rect2i(0, 0, im.get_width(), im.get_height()))

func _load(name: String) -> Image:
	var src := ProjectSettings.globalize_path("res://art_src/fx/fx_%s.webp" % name)
	if not FileAccess.file_exists(src):
		print("fx_%s: not delivered yet" % name)
		return null
	var im := Image.load_from_file(src)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save(im: Image, name: String) -> void:
	im.save_png(ProjectSettings.globalize_path("res://fx/pack2/%s.png" % name))
	print("fx/pack2/%s.png  %dx%d" % [name, im.get_width(), im.get_height()])

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://fx/pack2"))
	for name in LIGHT:
		var im := _load(name)
		if im == null:
			continue
		im.resize(int(LIGHT[name]), int(LIGHT[name]), Image.INTERPOLATE_LANCZOS)
		_light(im)
		_save(im, name)
	for name in GLOW:
		var im := _load(name)
		if im == null:
			continue
		im.resize(int(GLOW[name]), int(GLOW[name]), Image.INTERPOLATE_LANCZOS)
		_glow(im)
		_save(im, name)
	for name in CROPPED:
		var im := _load(name)
		if im == null:
			continue
		var d: Array = CROPPED[name]
		var kind := String(d[2])
		if kind == "solid":
			_solid(im)
		var box := _pad(_bbox(im, Vector2i(0, im.get_height()), 0.0 if kind == "solid" else 0.06), int(d[1]), im)
		print("  fx_%s painted in %s" % [name, box])
		im = im.get_region(box)
		var hh := int(d[0])
		im.resize(maxi(int(round(float(hh) * box.size.x / box.size.y)), 4), hh, Image.INTERPOLATE_LANCZOS)
		if kind == "light":
			_light(im)
		elif kind == "glow":
			_glow(im)
		_save(im, name)
	# the three armour plates: one in each third of the picture, each cut to itself
	var pl := _load("armour_plates")
	if pl != null:
		_solid(pl)
		for i in 3:
			var box := _pad(_bbox(pl, Vector2i(i * 341, mini((i + 1) * 341, 1024)), 0.0), 3, pl)
			print("  plate %d painted in %s" % [i, box])
			var p := pl.get_region(box)
			p.resize(192, maxi(int(round(192.0 * box.size.y / box.size.x)), 4), Image.INTERPOLATE_LANCZOS)
			_save(p, "armour_plate_%d" % i)
	# the dome: only the band it is painted in (its flat foot is the picture's bottom edge)
	var dm := _load("dome_shell")
	if dm != null:
		var box := _bbox(dm, Vector2i(0, dm.get_height()), 0.08)
		print("  fx_dome_shell painted in %s" % box)
		dm = dm.get_region(box)
		dm.resize(DOME_W, maxi(int(round(float(DOME_W) * box.size.y / box.size.x)), 4), Image.INTERPOLATE_LANCZOS)
		_light(dm)
		_save(dm, "dome_shell")
	for name in STRIPS:
		var im := _load(name)
		if im == null:
			continue
		var d: Array = STRIPS[name]
		var seam := int(d[5])
		var strip := im.get_region(Rect2i(int(d[0]), 0, int(d[1]), im.get_height()))
		strip.resize(int(d[2]), int(d[3]) + seam, Image.INTERPOLATE_LANCZOS)
		_light(strip)
		var w := strip.get_width()
		var h := int(d[3])
		var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var c := strip.get_pixel(x, y)
				if y < seam:   # the first rows fade in from the rows past the end: row h wraps onto row 0
					var k := float(y) / seam
					var c2 := strip.get_pixel(x, y + h)
					c = Color(lerpf(c2.r, c.r, k), lerpf(c2.g, c.g, k), lerpf(c2.b, c.b, k), lerpf(c2.a, c.a, k))
				c.a *= clampf(minf(float(x), float(w - 1 - x)) / (w * float(d[4])), 0.0, 1.0)
				out.set_pixel(x, y, c)
		_save(out, name)
	quit()
