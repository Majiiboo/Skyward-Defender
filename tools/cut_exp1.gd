extends "res://tools/cut_ui_art.gd"
# EXPEDITION 1, "you LAND on the planet" (Rudy 2026-12-04): Luna's painted surface and her landmarks.
#   art_src/exp1/exp1_map.png      -> route/exp1/map.png        her 1024 x 1536 landscape, as painted (no key)
#   art_src/exp1/lm_<name>.png     -> route/exp1/lm_<name>.png  black keyed away, cropped, at most LM_PX wide
#   art_src/exp1/exp1_mist.png     -> route/exp1/mist.png       white mist on black: its light becomes its alpha
# Names that are not painted yet are skipped (the page falls back: run_map.gd LAND_*). Run it again when they
# arrive, then --import:
#   godot --headless --path . --script res://tools/cut_exp1.gd
# Nothing is painted here: black becomes clear, pictures are cropped and scaled.
const SRC_X := "res://art_src/exp1/"
const OUT_X := "res://route/exp1/"
const LM := ["drop", "nest", "elite", "salvage", "trader", "camp", "mystery", "boss", "rover"]
const LM_PX := 360

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_X))
	var mp := ProjectSettings.globalize_path(SRC_X + "exp1_map.png")
	if FileAccess.file_exists(mp):
		var im := Image.load_from_file(mp)
		im.convert(Image.FORMAT_RGB8)
		_save(im, OUT_X + "map.png")
	for n in LM:
		var p := ProjectSettings.globalize_path(SRC_X + "lm_%s.png" % n)
		if not FileAccess.file_exists(p):
			print("lm_%s: not painted yet" % n)
			continue
		var im := Image.load_from_file(p)
		im.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_solid(im, 14.0, 34.0, 3, true, 120), 4)
		_save(_fit(cut, LM_PX) if cut.get_width() > LM_PX or cut.get_height() > LM_PX else cut, OUT_X + "lm_%s.png" % n)
	for mn in ["exp1_mist", "lm_mist"]:
		var p := ProjectSettings.globalize_path(SRC_X + mn + ".png")
		if not FileAccess.file_exists(p):
			continue
		var im := Image.load_from_file(p)
		im.convert(Image.FORMAT_RGBA8)
		for y in im.get_height():
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				var m := maxf(maxf(c.r, c.g), c.b)
				im.set_pixel(x, y, Color(c.r / maxf(m, 0.001), c.g / maxf(m, 0.001), c.b / maxf(m, 0.001), m) if m > 0.01 else Color(1, 1, 1, 0))
		_save(_fit(im, 1024) if im.get_width() > 1024 else im, OUT_X + "mist.png")
		break
	quit()
