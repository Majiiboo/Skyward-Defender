extends SceneTree
# THE APP ICON from Luna's painting (art_src/title/app_icon.png, 1024 square, Rook close-up) into res://icon/,
# where export_presets.cfg (both Android presets) and project.godot config/icon point:
#   icon/icon_192.png      the plain launcher icon: the painting, a little closer on Rook
#   icon/icon_fg_432.png   adaptive foreground: Rook sharp in the middle (the launcher's mask shows the middle
#                          288 of 432 at most; his face sits well inside the safe circle), its edge fading out
#   icon/icon_bg_432.png   adaptive background: the same picture at the same place, soft and a little darker,
#                          so whatever shape the launcher cuts, no corner is empty and the edge is seamless
# Run:  godot --headless --path . --script res://tools/make_app_icon.gd   then  godot --headless --import --path .

const SRC := "res://art_src/title/app_icon.png"
const OUT := "res://icon/"
const CENTRE := Vector2(520, 560)   # Rook's middle in the 1024 painting (his visor a little above)
const LEGACY_CROP := 900.0          # the 192 icon shows this much of the painting
const FG_CROP := 640.0              # the foreground's sharp picture: this much of the painting ...
const FG_SIZE := 300.0              # ... drawn this big in the 432 square
const FADE_FROM := 138.0            # foreground: solid out to this radius, clear by FADE_TO
const FADE_TO := 182.0
const BG_DARK := 0.72

func _crop(src: Image, centre: Vector2, side: float, out_px: int) -> Image:
	var x0 := clampi(int(round(centre.x - side * 0.5)), 0, src.get_width() - int(side))
	var y0 := clampi(int(round(centre.y - side * 0.5)), 0, src.get_height() - int(side))
	var im := src.get_region(Rect2i(x0, y0, int(side), int(side)))
	im.resize(out_px, out_px, Image.INTERPOLATE_LANCZOS)
	return im

func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SRC))
	if src == null or src.is_empty():
		push_error("make_app_icon: cannot read " + SRC)
		quit(1)
		return
	src.convert(Image.FORMAT_RGBA8)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	# 1. the plain icon
	_crop(src, CENTRE, LEGACY_CROP, 192).save_png(ProjectSettings.globalize_path(OUT + "icon_192.png"))
	# 2. the background: the 432 square covers FG_CROP * 432 / FG_SIZE of the painting round the same middle
	var bg_side := FG_CROP * 432.0 / FG_SIZE
	var bg := _crop(src, CENTRE, bg_side, 432)
	var soft := bg.duplicate() as Image
	for px: int in [216, 108, 54, 27, 54, 108, 216, 432]:   # a cheap wide blur: halved down small, doubled back up smooth
		soft.resize(px, px, Image.INTERPOLATE_BILINEAR)
	for y in 432:
		for x in 432:
			var c := soft.get_pixel(x, y)
			soft.set_pixel(x, y, Color(c.r * BG_DARK, c.g * BG_DARK, c.b * BG_DARK, 1.0))
	soft.save_png(ProjectSettings.globalize_path(OUT + "icon_bg_432.png"))
	# 3. the foreground: the same picture, sharp, fading out towards the edge
	var fg := bg.duplicate() as Image
	for y in 432:
		for x in 432:
			var r := Vector2(x + 0.5 - 216.0, y + 0.5 - 216.0).length()
			var a := clampf((FADE_TO - r) / (FADE_TO - FADE_FROM), 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			var c := fg.get_pixel(x, y)
			fg.set_pixel(x, y, Color(c.r, c.g, c.b, a) if a > 0.0 else Color(0, 0, 0, 0))
	fg.save_png(ProjectSettings.globalize_path(OUT + "icon_fg_432.png"))
	print("make_app_icon: icon_192, icon_fg_432, icon_bg_432 written to ", OUT)
	quit()
