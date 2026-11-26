extends SceneTree
# Luna's FORGE MACHINE (LUNA-BRIEF-forge.md): art_src/forge/*.webp -> forge/*.png for forge.gd's ForgeBox.
#   forge_machine.webp (1536x1024, a SOLID object on black)
#       -> forge/machine.png 960 wide. Only the black OUTSIDE it is keyed away (a flood fill from the
#          picture's border, and the plain top-right corner box she left for a word of the game); the
#          mouth, the four sockets and the blank screen are black INSIDE the machine and stay solid.
#       -> forge/machine_mask.png: the same shape in plain white, half the size (the white flash)
#   forge_machine_light.webp (its lights, white on black, same place) -> forge/machine_light.png
#   forge_core_sheet.webp (8 squares)    -> forge/core_0..7.png 192
#   forge_sparks_sheet.webp (6 squares)  -> forge/sparks_0..5.png 192
#   forge_rays.webp                      -> forge/rays.png 512
# The light pictures: brightness becomes the alpha, the colour goes white (the game tints them).
# Both machine pictures are cut to CROP (the same box), so forge.gd places everything by CROP.
#   godot --headless --path . --script res://tools/cut_forge.gd     (then --import)

const SRC := "res://art_src/forge/"
const OUT := "res://forge/"
const CROP := Rect2i(28, 44, 1480, 944)          # the machine without the black round it (forge.gd M_CROP)
const CORNER := Rect2i(1306, 0, 230, 127)        # her plain corner box, top right: see-through
const OUT_W := 960
const DARK := 5                                  # the outside black is 0; her darkest inside is 6 and up
const FLOOR := 0.03
# where the brief put things (source pixels): checked and printed, so a re-delivery that moved is seen
const HOLES := {"mouth": Vector2i(768, 410), "socket 1": Vector2i(210, 256), "socket 2": Vector2i(1326, 256), "socket 3": Vector2i(210, 566), "socket 4": Vector2i(1326, 566)}

func _img(name: String) -> Image:
	var p := ProjectSettings.globalize_path(SRC + name + ".webp")
	if not FileAccess.file_exists(p):
		print(name, ": not delivered yet")
		return null
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save(im: Image, name: String) -> void:
	im.save_png(ProjectSettings.globalize_path(OUT + name + ".png"))
	print("forge/%s.png  %dx%d" % [name, im.get_width(), im.get_height()])

func _light(im: Image) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			im.set_pixel(x, y, Color(1, 1, 1, clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)))

func _lum(d: PackedByteArray, i: int) -> int:
	return maxi(d[i * 4], maxi(d[i * 4 + 1], d[i * 4 + 2]))

# the outside: every black pixel that can be reached from the picture's border
func _outside(im: Image) -> PackedByteArray:
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	var out := PackedByteArray()
	out.resize(w * h)
	var stack: Array = []
	for x in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if out[p] == 1 or _lum(d, p) > DARK:
			continue
		out[p] = 1
		var x := p % w
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if p >= w: stack.append(p - w)
		if p < w * (h - 1): stack.append(p + w)
	for y in range(CORNER.position.y, CORNER.end.y):
		for x in range(CORNER.position.x, CORNER.end.x):
			out[y * w + x] = 1
	return out

# a dark hole measured from the point the brief gave: its box, centre and size
func _hole(im: Image, name: String, at: Vector2i) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array = [at.y * w + at.x]
	var x0 := w
	var x1 := -1
	var y0 := h
	var y1 := -1
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if seen[p] == 1 or _lum(d, p) > 12:
			continue
		seen[p] = 1
		var x := p % w
		var y := p / w
		x0 = mini(x0, x); x1 = maxi(x1, x); y0 = mini(y0, y); y1 = maxi(y1, y)
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if p >= w: stack.append(p - w)
		if p < w * (h - 1): stack.append(p + w)
	if x1 < 0:
		print("  %s: NOT DARK at %s" % [name, at])
		return
	var c := Vector2((x0 + x1) * 0.5, (y0 + y1) * 0.5)
	print("  %s: centre %.1f, %.1f (brief %d, %d: off by %.1f, %.1f)  %d x %d across" % [name, c.x, c.y, at.x, at.y, c.x - at.x, c.y - at.y, x1 - x0 + 1, y1 - y0 + 1])

func _machine() -> void:
	var im := _img("forge_machine")
	if im == null:
		return
	var w := im.get_width()
	var h := im.get_height()
	print("forge_machine %dx%d" % [w, h])
	for name in HOLES:
		_hole(im, name, HOLES[name])
	var out := _outside(im)
	var d := im.get_data()
	var x0 := w
	var x1 := -1
	var y0 := h
	var y1 := -1
	for y in h:
		for x in w:
			var i := y * w + x
			if out[i] == 1:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			x0 = mini(x0, x); x1 = maxi(x1, x); y0 = mini(y0, y); y1 = maxi(y1, y)
			# the one-pixel rim against the outside: a dim pixel there is her edge fading into the black
			if (x > 0 and out[i - 1] == 1) or (x < w - 1 and out[i + 1] == 1) or (y > 0 and out[i - w] == 1) or (y < h - 1 and out[i + w] == 1):
				var c := im.get_pixel(x, y)
				c.a = clampf(_lum(d, i) / 40.0, 0.0, 1.0)
				im.set_pixel(x, y, c)
	print("  solid from x %d..%d, y %d..%d (CROP %s)" % [x0, x1, y0, y1, CROP])
	for name in HOLES:   # the holes must have stayed solid
		if im.get_pixelv(HOLES[name]).a < 0.99:
			print("  !! %s was keyed away" % name)
	if im.get_pixel(768, 884).a < 0.99:
		print("  !! the blank screen was keyed away")
	var cut := im.get_region(CROP)
	var oh := roundi(float(OUT_W) * CROP.size.y / CROP.size.x)
	cut.resize(OUT_W, oh, Image.INTERPOLATE_LANCZOS)
	_save(cut, "machine")
	var mask := cut.duplicate() as Image
	mask.resize(OUT_W / 2, oh / 2, Image.INTERPOLATE_BILINEAR)
	for y in mask.get_height():
		for x in mask.get_width():
			mask.set_pixel(x, y, Color(1, 1, 1, mask.get_pixel(x, y).a))
	_save(mask, "machine_mask")
	var li := _img("forge_machine_light")
	if li == null:
		return
	if li.get_size() != Vector2i(w, h):
		print("  !! the light picture is %s, not the machine's size" % li.get_size())
		li.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var lc := li.get_region(CROP)
	lc.resize(OUT_W, oh, Image.INTERPOLATE_LANCZOS)
	_light(lc)
	_save(lc, "machine_light")

func _sheet(src: String, n: int, px: int, out: String) -> void:
	var im := _img(src)
	if im == null:
		return
	var fw := im.get_width() / n
	for i in n:
		var f := im.get_region(Rect2i(i * fw, 0, fw, im.get_height()))
		f.resize(px, roundi(float(px) * im.get_height() / fw), Image.INTERPOLATE_LANCZOS)
		_light(f)
		_save(f, "%s_%d" % [out, i])

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_machine()
	_sheet("forge_core_sheet", 8, 192, "core")
	_sheet("forge_sparks_sheet", 6, 192, "sparks")
	var rays := _img("forge_rays")
	if rays != null:
		rays.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		_light(rays)
		_save(rays, "rays")
	quit()
