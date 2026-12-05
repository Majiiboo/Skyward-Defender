extends SceneTree
# LUNA'S BEACON PLATFORM (decided by Rudy and Luna, 5 Dec 2026; IDEAS-EXPEDITION-BEACON.md section 2):
#   art_src/beacons/beacon_platform.png (1024 x 1536: the landing disc, its centre ~68 % down, the pylon behind it)
#     -> backdrops/beacon_platform.webp   960 x 1440 (a 480-wide portrait screen at 2x), lossy, no alpha: the page's
#                                          background (beacon_page.gd draws it to cover the screen)
#   art_src/beacons/beacon_beam.png (1024 x 1536: a white column of light on black, brightest at its base)
#     -> fx/beacon_beam.png               512 x 768, WHITE with the light as alpha, so code tints it per rarity
# Nothing is painted here: the platform is scaled, the beam's black becomes clear.
#   godot --headless --path . --script res://tools/cut_beacon_stage.gd   then   godot --headless --import --path .
const SRC := "res://art_src/beacons/"
const BEAM_FLOOR := 0.035   # her black is a faint smoke: under this brightness nothing is kept
const BEAM_GAMMA := 1.15    # a little under linear: the soft smoke stays soft, the core stays strong

func _initialize() -> void:
	var plat := _src("beacon_platform")
	if plat != null:
		plat.convert(Image.FORMAT_RGB8)
		plat.resize(960, 1440, Image.INTERPOLATE_LANCZOS)
		_save_webp(plat, "res://backdrops/beacon_platform.webp")
	var beam := _src("beacon_beam")
	if beam != null:
		beam.resize(512, 768, Image.INTERPOLATE_LANCZOS)
		var w := beam.get_width()
		var h := beam.get_height()
		var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var c := beam.get_pixel(x, y)
				var v := maxf(maxf(c.r, c.g), c.b)
				var a := pow(clampf((v - BEAM_FLOOR) / (1.0 - BEAM_FLOOR), 0.0, 1.0), BEAM_GAMMA)
				out.set_pixel(x, y, Color(1, 1, 1, a))
		out.save_png(ProjectSettings.globalize_path("res://fx/beacon_beam.png"))
		print("%-34s %dx%d" % ["res://fx/beacon_beam.png", w, h])
	quit()

func _src(n: String) -> Image:
	var p := ProjectSettings.globalize_path(SRC + n + ".png")
	if not FileAccess.file_exists(p):
		print(n, ": not painted yet")
		return null
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func _save_webp(img: Image, path: String) -> void:
	var err := img.save_webp(ProjectSettings.globalize_path(path), true, 0.86)
	print("%-34s %dx%d  (%s)" % [path, img.get_width(), img.get_height(), "ok" if err == OK else "error %d" % err])
