extends "res://tools/cut_ui_art.gd"
# STORE ART, step 1 of 3 (headless): cuts the few pictures the store art needs at a BIGGER size
# than the game keeps them, with the same methods the game s own cutters use (nothing is painted
# or redrawn here: Luna s renders are only keyed off their black background and trimmed).
# Everything goes to tools/dev/store_art/_cache/ (not in git, hidden from Godot by a .gdignore).
#
#   frost_bust.png      art_src/heroes/frost/portrait.webp at its full 512 px (the game keeps 256)
#   planet_<p>.png      art_src/skies/<p>/planet.webp at its full 1600 x 1000 (the game keeps 800 x 500),
#                       with the dim haze above the rim fading out softly (see _feather_haze)
#   hero_<id>.png       the game s own picture of a hero, with the patches of black background that
#                       sit ENCLOSED between an arm, a weapon or a wing and the body opened up (the
#                       game s key only reaches black joined to the picture edge; on the dark fight
#                       sky nobody sees those patches, on a bright banner you do). Rook is left out
#                       on purpose: his armour has true black gaps that must stay.
#
# Run:  godot --headless --path . --script res://tools/dev/store_art/prep.gd
# Then: render.gd (needs a window), then sheet.gd.   PREP_ONLY=bust | planets | heroes does one part.

const CACHE := "res://tools/dev/store_art/_cache/"
const PLANETS := ["hive", "plasma", "crystal"]
const HERO_PICS := [   # [name in the cache, the game s picture]
	["hero_frost", "res://heroes/frost/turn_3.png"],
	["hero_ember", "res://heroes/ember/turn_3.png"],
	["hero_frost_back", "res://heroes/frost/fight/whole.png"],
]

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE))
	FileAccess.open(ProjectSettings.globalize_path(CACHE + ".gdignore"), FileAccess.WRITE).close()
	var only := OS.get_environment("PREP_ONLY")
	if only == "" or only == "bust":
		_bust()
	if only == "" or only == "planets":
		for p in PLANETS:
			var img := _load_abs("res://art_src/skies/%s/planet.webp" % p)
			if img != null:
				_save(_feather_haze(_solid(img, 10.0, 26.0, 2)), CACHE + "planet_%s.png" % p)   # the numbers cut_home2.gd uses
	if only == "" or only == "heroes":
		for row in HERO_PICS:
			var img := _load_abs(row[1])
			if img != null:
				_save(_open_holes(img, String(row[0])), CACHE + "%s.png" % row[0])
	quit()

func _load_abs(path: String) -> Image:
	var abs_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		print("missing: " + path)
		return null
	var img := Image.load_from_file(abs_path)
	img.convert(Image.FORMAT_RGBA8)
	return img

# Frost s bust: keyed like tools/cut_heroes.gd keys a portrait, kept at the render s own size
func _bust() -> void:
	var img := _load_abs("res://art_src/heroes/frost/portrait.webp")
	if img == null:
		return
	var keyed := _solid(img)
	var used := keyed.get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO, keyed.get_size()))
	_save(keyed.get_region(used), CACHE + "frost_bust.png")

# The game s key leaves the dim haze above a planet s rim as a solid dark band with a hard, ragged
# top. On the dark fight sky it never shows; on a banner it sits on a bright cloud of stars. So the
# DARK pixels that join the clear sky (never the bright rim, never anything behind it) fade in over
# about a hundred pixels from the keyed edge.
func _feather_haze(keyed: Image, lo: float = 30.0, hi: float = 64.0) -> Image:
	var w := keyed.get_width()
	var h := keyed.get_height()
	var d := keyed.get_data()
	# how far inside the keyed shape a pixel is: its alpha, blurred wide (shrunk 64 times and back)
	var ab := PackedByteArray()
	ab.resize(w * h)
	for i in w * h:
		ab[i] = d[i * 4 + 3]
	var blur := Image.create_from_data(w, h, false, Image.FORMAT_L8, ab)
	var bw := w
	var bh := h
	for _k in 6:
		bw = maxi(1, bw / 2)
		bh = maxi(1, bh / 2)
		blur.resize(bw, bh, Image.INTERPOLATE_BILINEAR)
	blur.resize(w, h, Image.INTERPOLATE_CUBIC)
	var bd := blur.get_data()
	# the haze: dark pixels reached from the clear sky without crossing anything bright
	var mark := PackedByteArray()
	mark.resize(w * h)
	var stack := PackedInt32Array()
	for i in w * h:
		if d[i * 4 + 3] < 250:
			mark[i] = 1
			stack.append(i)
	while not stack.is_empty():
		var p := stack[stack.size() - 1]
		stack.remove_at(stack.size() - 1)
		var x := p % w
		var y := p / w
		if x > 0 and mark[p - 1] == 0 and _dark(d, p - 1, hi):
			mark[p - 1] = 1
			stack.append(p - 1)
		if x < w - 1 and mark[p + 1] == 0 and _dark(d, p + 1, hi):
			mark[p + 1] = 1
			stack.append(p + 1)
		if y > 0 and mark[p - w] == 0 and _dark(d, p - w, hi):
			mark[p - w] = 1
			stack.append(p - w)
		if y < h - 1 and mark[p + w] == 0 and _dark(d, p + w, hi):
			mark[p + w] = 1
			stack.append(p + w)
	var n := 0
	for i in w * h:
		var a: float = d[i * 4 + 3]
		if mark[i] == 0 or a == 0.0:
			continue
		var m: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		if m >= hi:
			continue
		var f := smoothstep(0.5, 0.97, bd[i] / 255.0)
		var keep := clampf((m - lo) / (hi - lo), 0.0, 1.0)
		d[i * 4 + 3] = int(a * lerpf(f, 1.0, keep))
		n += 1
	print("  haze feathered: %d px" % n)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

func _dark(d: PackedByteArray, i: int, hi: float) -> bool:
	return d[i * 4] < hi and d[i * 4 + 1] < hi and d[i * 4 + 2] < hi

# Black background left INSIDE a keyed picture (enclosed, so the border flood fill never reached
# it): every patch of solid, flat black bigger than `min_area` pixels becomes clear, and the two
# pixels round it get the same soft edge the game s key gives an outline.
func _open_holes(img: Image, label: String, max_black: int = 6, min_area: int = 110) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var hole := PackedByteArray()
	hole.resize(w * h)
	var found := 0
	for start in w * h:
		if seen[start] == 1 or not _is_black(d, start, max_black):
			continue
		var comp := PackedInt32Array()
		var stack := PackedInt32Array([start])
		seen[start] = 1
		var box := Rect2i(start % w, start / w, 1, 1)
		while not stack.is_empty():
			var p := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			comp.append(p)
			var x := p % w
			var y := p / w
			box = box.expand(Vector2i(x, y))
			if x > 0 and seen[p - 1] == 0 and _is_black(d, p - 1, max_black):
				seen[p - 1] = 1
				stack.append(p - 1)
			if x < w - 1 and seen[p + 1] == 0 and _is_black(d, p + 1, max_black):
				seen[p + 1] = 1
				stack.append(p + 1)
			if y > 0 and seen[p - w] == 0 and _is_black(d, p - w, max_black):
				seen[p - w] = 1
				stack.append(p - w)
			if y < h - 1 and seen[p + w] == 0 and _is_black(d, p + w, max_black):
				seen[p + w] = 1
				stack.append(p + w)
		if comp.size() >= min_area:
			found += 1
			for p in comp:
				hole[p] = 1
			print("  %s: opened a black patch of %d px at %s" % [label, comp.size(), str(box)])
	if found == 0:
		print("  %s: no enclosed black patches" % label)
		return img
	for i in w * h:
		if hole[i] == 1:
			d[i * 4 + 3] = 0
			continue
		if d[i * 4 + 3] < 250:
			continue
		var x := i % w
		var y := i / w
		var near := false
		for r in [1, 2]:
			if (x - r >= 0 and hole[i - r] == 1) or (x + r < w and hole[i + r] == 1) or (y - r >= 0 and hole[i - r * w] == 1) or (y + r < h and hole[i + r * w] == 1):
				near = true
				break
		if not near:
			continue
		var m: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var a: float = clampf((m - 14.0) / 34.0, 0.0, 1.0)
		if a < 1.0:
			if a > 0.0:
				for c in 3:
					d[i * 4 + c] = int(clampf(d[i * 4 + c] / a, 0.0, 255.0))
			d[i * 4 + 3] = int(a * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

func _is_black(d: PackedByteArray, i: int, max_black: int) -> bool:
	return d[i * 4 + 3] >= 250 and d[i * 4] <= max_black and d[i * 4 + 1] <= max_black and d[i * 4 + 2] <= max_black
