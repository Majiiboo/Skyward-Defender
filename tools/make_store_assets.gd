extends SceneTree
# The Play Store pictures, put together from Luna's art (2026-12-02, the Starhold name).
# It paints nothing: it crops, scales, blends and places her pictures.
#
#   godot --headless --path . --script res://tools/make_store_assets.gd
#
# Reads (her originals, full size):
#   art_src/title/title_art.png    her title painting (four heroes, the swarm, the boss shadow, the dome)
#   title/logo_full.png            the winged STARHOLD / CHIBI HEROES logo (see-through around it)
#   art_src/title/app_icon.png     her app icon (Nyx firing, two bugs), 1024 square
#   icon/icon_192.png, icon_fg_432.png, icon_bg_432.png   the launcher icons the export presets use
# Writes (store_assets/ has a .gdignore: nothing in it goes into the game):
#   store_assets/feature_1024x500.png   Play Console feature graphic: the heroes on the left, the logo on the right
#   store_assets/icon_512.png           Play Console store icon: her app icon, nothing added
#   store_assets/icon_192.png, icon_fg_432.png, icon_bg_432.png   copies of the launcher icons, so this
#                                       folder holds one matching set (the presets read res://icon/)
# Before 2026-12-02 this script copied the old candidates from store_listing/art/ (A, B, C) and also wrote
# icon.png and boot_splash.png; that is in git history. It no longer touches anything outside store_assets/.
#
# FEATURE dials (pixels of her painting, which is 1080 x 2400):
#   HERO_TOP / HERO_BOTTOM: the band with the four heroes (penguin helmet top to the lion's feet)
#   SKY_TOP: where the sky band starts (boss shadow and swarm) that fills the background
#   LOGO_W / LOGO_CX / LOGO_CY: the logo's width and centre on the 1024 x 500 picture

const ART := "res://art_src/title/"
const OUT := "res://store_assets/"
const FW := 1024
const FH := 500
const HERO_TOP := 850        # was 925 (helmet 5 px from the top, Nyx's blaster cut): now both clear the outer 5%
const HERO_BOTTOM := 1765
const SKY_TOP := 0
const FEATHER := 110        # px over which the hero band melts into the sky band
const HERO_X := 28          # the band starts this far in from the left edge (Blaze's mane was flush with it)
const FEATHER_L := 36       # px over which its left edge melts into the sky
const LOGO_W := 360
const LOGO_CX := 826
const LOGO_CY := 236

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var gi := FileAccess.open(OUT + ".gdignore", FileAccess.WRITE)
	if gi:
		gi.close()
	var ok := true
	ok = _icon() and ok
	ok = _feature() and ok
	for f in ["icon_192.png", "icon_fg_432.png", "icon_bg_432.png"]:
		ok = _copy_launcher(f) and ok
	# the old monochrome icon belonged to the penguin candidate; nothing reads it
	var mono := ProjectSettings.globalize_path(OUT + "icon_mono_432.png")
	if FileAccess.file_exists(mono):
		DirAccess.remove_absolute(mono)
		print("  removed icon_mono_432.png (old penguin candidate, never wired)")
	print("STORE ASSETS OK" if ok else "STORE ASSETS: something is missing, see above")
	quit(0 if ok else 1)

func _load(path: String) -> Image:
	var im := Image.load_from_file(ProjectSettings.globalize_path(path))
	if im == null or im.is_empty():
		push_error("missing: " + path)
		return null
	return im

func _icon() -> bool:
	var im := _load(ART + "app_icon.png")
	if im == null:
		return false
	print("  app_icon.png is ", im.get_size())
	im.convert(Image.FORMAT_RGB8)       # Google: a full square, no see-through pixel
	im.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	im.save_png(ProjectSettings.globalize_path(OUT + "icon_512.png"))
	print("  icon_512.png  512 x 512  (", FileAccess.get_file_as_bytes(OUT + "icon_512.png").size() / 1024, " KB)")
	return true

func _copy_launcher(f: String) -> bool:
	var im := _load("res://icon/" + f)
	if im == null:
		return false
	im.save_png(ProjectSettings.globalize_path(OUT + f))
	print("  ", f, "  ", im.get_width(), " x ", im.get_height(), "  (copy of res://icon/", f, ")")
	return true

func _feature() -> bool:
	var art := _load(ART + "title_art.png")
	var logo := _load("res://title/logo_full.png")   # the cut-out one (her original in art_src has a black ground)
	if art == null or logo == null:
		return false
	art.convert(Image.FORMAT_RGB8)
	logo.convert(Image.FORMAT_RGBA8)
	var aw := art.get_width()
	print("  title_art.png is ", art.get_size(), ", logo_full.png is ", logo.get_size())
	# 1. the background: the sky band (boss shadow, swarm) at the feature's shape, a little soft and dark
	var sky_h := int(round(float(aw) * FH / FW))
	var sky := art.get_region(Rect2i(0, SKY_TOP, aw, sky_h))
	sky.resize(FW / 3, FH / 3, Image.INTERPOLATE_BILINEAR)     # down and up again = a soft blur
	sky.resize(FW, FH, Image.INTERPOLATE_CUBIC)
	# 2. the heroes band, scaled to the full height, on the left
	var hero := art.get_region(Rect2i(0, HERO_TOP, aw, HERO_BOTTOM - HERO_TOP))
	var hw := int(round(float(aw) * FH / (HERO_BOTTOM - HERO_TOP)))
	hero.resize(hw, FH, Image.INTERPOLATE_LANCZOS)
	var out := Image.create(FW, FH, false, Image.FORMAT_RGB8)
	for y in FH:
		for x in FW:
			var s := sky.get_pixel(x, y)
			# darker towards the logo's middle so the letters stand out (a soft pool of shade)
			var d := Vector2((x - LOGO_CX) / 260.0, (y - LOGO_CY) / 210.0).length()
			s = s * lerpf(0.55, 0.85, clampf(d, 0.0, 1.0))
			var c := s
			if x >= HERO_X and x < HERO_X + hw:
				var t := minf(clampf(float(HERO_X + hw - x) / FEATHER, 0.0, 1.0), clampf(float(x - HERO_X) / FEATHER_L, 0.0, 1.0))
				t = t * t * (3.0 - 2.0 * t)
				c = s.lerp(hero.get_pixel(x - HERO_X, y), t)
			c.a = 1.0
			out.set_pixel(x, y, c)
	# 3. the logo, trimmed to what is drawn
	var used := logo.get_used_rect()
	if used.size.x > 0:
		logo = logo.get_region(used)
	var lh := int(round(float(logo.get_height()) * LOGO_W / logo.get_width()))
	logo.resize(LOGO_W, lh, Image.INTERPOLATE_LANCZOS)
	var at := Vector2i(LOGO_CX - LOGO_W / 2, LOGO_CY - lh / 2)
	var rgba := out.duplicate() as Image
	rgba.convert(Image.FORMAT_RGBA8)
	rgba.blend_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), at)
	rgba.convert(Image.FORMAT_RGB8)       # Google: 24-bit, no see-through
	rgba.save_png(ProjectSettings.globalize_path(OUT + "feature_1024x500.png"))
	print("  feature_1024x500.png  ", FW, " x ", FH, "  heroes ", hw, " px wide, logo ", LOGO_W, " x ", lh, " at ", at)
	return true
