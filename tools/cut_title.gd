extends SceneTree
# THE TITLE'S PICTURES (title.gd). Luna paints them on plain black; this keys the black away, crops and scales
# them into res://title/, where the title screen picks each one up by itself (no code change needed).
#   art_src/title/title_art.(png|webp)      -> title/title_art.png      the wallpaper: kept solid, 1080 wide
#   art_src/title/logo_name.(png|webp)  -> title/logo_name.png  an object: black joined to the border removed
#   art_src/title/logo_sub.(png|webp)  -> title/logo_sub.png  (same)
#   art_src/title/logo_emblem.(png|webp)    -> title/logo_emblem.png    (same)
#   art_src/title/logo_full.(png|webp)      -> title/logo_full.png      (same; used when the pieces are not there)
#   art_src/title/logo_glow.(png|webp)      -> title/logo_glow.png      light on black: brightness becomes the alpha
# Run:  godot --headless --path . --script res://tools/cut_title.gd     then  godot --headless --import --path .
# CUT_ONLY=logo_full cuts one picture. Pictures that are not there are skipped.

const SRC := "res://art_src/title/"
const OUT := "res://title/"
const KEY := 0.14       # darker than this, and joined to the border: background (soft from SOFT_FLOOR up to here)
const SOFT_FLOOR := 0.045  # objects: darker than this is fully clear
const FLOOR := 0.03     # light pictures: darker than this is fully clear
# name -> [how, width it is saved at]
const JOBS := {
	"title_art": ["solid", 1080],
	"logo_name": ["object", 900],
	"logo_sub": ["object", 640],
	"logo_emblem": ["object", 400],
	"logo_full": ["object", 960],
	"logo_glow": ["light", 900],
}

func _lum(c: Color) -> float:
	return maxf(c.r, maxf(c.g, c.b))

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var only := OS.get_environment("CUT_ONLY")
	var cut := 0
	for id in JOBS:
		if only != "" and only != String(id):
			continue
		var src := ""
		for ext in ["png", "webp", "jpg"]:
			if FileAccess.file_exists(SRC + "%s.%s" % [id, ext]):
				src = SRC + "%s.%s" % [id, ext]
				break
		if src == "":
			continue
		var im := Image.load_from_file(ProjectSettings.globalize_path(src))
		if im == null or im.is_empty():
			push_error("cut_title: cannot read " + src)
			continue
		im.convert(Image.FORMAT_RGBA8)
		var how := String(JOBS[id][0])
		if how == "object":
			_key_object(im)
		elif how == "light":
			_key_light(im)
		if how != "solid":
			var used := im.get_used_rect().grow(4).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
			if used.size.x > 0 and used.size.y > 0:
				im = im.get_region(used)
		var w := int(JOBS[id][1])
		if im.get_width() > w:
			im.resize(w, int(round(float(im.get_height()) * float(w) / float(im.get_width()))), Image.INTERPOLATE_LANCZOS)
		im.save_png(ProjectSettings.globalize_path(OUT + "%s.png" % id))
		print("cut_title: ", id, "  ", im.get_size())
		cut += 1
	print("cut_title: %d picture(s); now run --headless --import --path ." % cut)
	quit()

# the black that touches the border is flood-filled away (black inside the letters stays)
func _key_object(im: Image) -> void:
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
		if _lum(im.get_pixel(px, py)) > KEY:
			continue
		bg[i] = 1
		if px > 0: stack.append(i - 1)
		if px < w - 1: stack.append(i + 1)
		if py > 0: stack.append(i - w)
		if py < h - 1: stack.append(i + w)
	for y in h:
		for x in w:
			if bg[y * w + x] == 1:
				# the soft glow round the edge was painted over black: its brightness becomes the alpha and its
				# colour is lifted back up, so the edge reads as light on any picture, never as a dark rim
				var c := im.get_pixel(x, y)
				var m := _lum(c)
				var a := clampf((m - SOFT_FLOOR) / (KEY - SOFT_FLOOR), 0.0, 1.0)
				a = a * a * (3.0 - 2.0 * a)
				if a <= 0.004:
					im.set_pixel(x, y, Color(0, 0, 0, 0))
				else:
					var k := minf(1.0 / a, 1.0 / maxf(m, 0.001))   # lifted, never past full brightness
					im.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, a))

# a glow painted on black: its brightness becomes how see-through it is
func _key_light(im: Image) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var m := _lum(c)
			var a := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			im.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a) if m > 0.001 else Color(1, 1, 1, 0))
