extends SceneTree
# Puts the app icon and the boot logo where the build reads them (store build, 2026-11-28).
# It paints nothing: it only copies / places pictures that tools/dev/store_art/render.gd already made
# from Luna's art into store_listing/art/ (three icon candidates A, B, C).
#
#   godot --headless --path . --script res://tools/make_store_assets.gd            (icon A, the default)
#   ICON=B godot --headless --path . --script res://tools/make_store_assets.gd     (another candidate)
#
# Writes:
#   store_assets/icon_512.png              the Play Console store icon (upload by hand)
#   store_assets/icon_192.png              export preset: launcher_icons/main_192x192
#   store_assets/icon_fg_432.png           export preset: launcher_icons/adaptive_foreground_432x432
#   store_assets/icon_bg_432.png           export preset: launcher_icons/adaptive_background_432x432
#   store_assets/icon_mono_432.png         (icon A only) adaptive_monochrome_432x432, left unwired
#   store_assets/feature_1024x500.png      the Play Console feature graphic (upload by hand)
#   icon.png                               project.godot application/config/icon (a copy of icon_192)
#   boot_splash.png                        project.godot application/boot_splash/image: the name logo in
#                                          the middle 70% of a see-through 1024 square, so "Keep" stretch
#                                          never runs the letters to the screen edge; the navy comes from
#                                          application/boot_splash/bg_color
# store_assets/ has a .gdignore: nothing in it is imported or packed into the game. The export presets
# point at those files by path, and the exporter reads them straight from disk.

const SRC := "res://store_listing/art/"
const OUT := "res://store_assets/"
const SPLASH_SIZE := 1024

func _initialize() -> void:
	var which := OS.get_environment("ICON").to_upper()
	if which == "":
		which = "A"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var gi := FileAccess.open(OUT + ".gdignore", FileAccess.WRITE)
	if gi:
		gi.close()
	var ok := true
	ok = _copy("icon_%s_512.png" % which, "icon_512.png", Vector2i(512, 512), false) and ok
	ok = _copy("icon_%s_192.png" % which, "icon_192.png", Vector2i(192, 192), true) and ok
	ok = _copy("icon_%s_fg_432.png" % which, "icon_fg_432.png", Vector2i(432, 432), true) and ok
	ok = _copy("icon_%s_bg_432.png" % which, "icon_bg_432.png", Vector2i(432, 432), false) and ok
	if FileAccess.file_exists(SRC + "icon_%s_mono_432.png" % which):
		_copy("icon_%s_mono_432.png" % which, "icon_mono_432.png", Vector2i(432, 432), true)
	_copy("feature_A_1024x500.png", "feature_1024x500.png", Vector2i(1024, 500), false)
	# the project icon (project.godot application/config/icon): what the engine falls back to and the editor shows
	var pi := Image.load_from_file(ProjectSettings.globalize_path(OUT + "icon_192.png"))
	if pi != null and not pi.is_empty():
		pi.save_png(ProjectSettings.globalize_path("res://icon.png"))
		print("  icon.png  192 x 192")
	ok = _splash() and ok
	print("STORE ASSETS OK (icon %s)" % which if ok else "STORE ASSETS: something is missing, see above")
	quit(0 if ok else 1)

# copies one picture and checks its size; see_through false = it must have no see-through pixel
func _copy(from: String, to: String, want: Vector2i, see_through: bool) -> bool:
	var im := Image.load_from_file(ProjectSettings.globalize_path(SRC + from))
	if im == null or im.is_empty():
		push_error("missing: " + SRC + from)
		return false
	if im.get_size() != want:
		push_error("%s is %s, wanted %s" % [from, im.get_size(), want])
		return false
	if not see_through and im.detect_alpha() != Image.ALPHA_NONE:
		push_error("%s has see-through pixels; this one must be solid" % from)
		return false
	im.save_png(ProjectSettings.globalize_path(OUT + to))
	print("  ", to, "  ", want.x, " x ", want.y)
	return true

func _splash() -> bool:
	var logo := Image.load_from_file(ProjectSettings.globalize_path(SRC + "splash_logo.png"))
	if logo == null or logo.is_empty():
		push_error("missing: " + SRC + "splash_logo.png")
		return false
	logo.convert(Image.FORMAT_RGBA8)
	var canvas := Image.create(SPLASH_SIZE, SPLASH_SIZE, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0, 0, 0, 0))
	var at := Vector2i((SPLASH_SIZE - logo.get_width()) / 2, (SPLASH_SIZE - logo.get_height()) / 2)
	canvas.blit_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), at)
	canvas.save_png(ProjectSettings.globalize_path("res://boot_splash.png"))
	print("  boot_splash.png  ", SPLASH_SIZE, " x ", SPLASH_SIZE, "  (logo ", logo.get_width(), " px wide in the middle)")
	return true
