extends "res://tools/cut_beacons.gd"
# LUNA'S HERO CHIP ART (HERO-PROGRESSION build step 6; painted 2026-12-04, 1024 square on plain black):
#   art_src/hchips/hchip_frame.png   -> icons/hchip_frame.png   the empty dark-metal shield, cropped, 256 px tall.
#                                       Its inner slot is dark METAL (not her black): it stays solid and the emblem
#                                       is drawn ON TOP of it (gear.gd ChipTile; HeroChips.FRAME_SLOT says where).
#                                       The game tints it by rarity (her metal is grey-blue, so the tint lands on
#                                       the bright rims and rivets and the dark plates stay dark).
#   art_src/hchips/hchip_<name>.png  -> icons/hchip_<perk id>.png  each emblem, keyed, cropped, centred on a
#                                       square canvas, 192 px (HeroChips.icon loads it; the stand-in stays until then)
# Names not painted yet are skipped (last_line: its stand-in stays). Run it, then --import:
#   godot --headless --path . --script res://tools/cut_hchips.gd   then   godot --headless --import --path .
# Nothing is painted here: black becomes clear (cut_beacons.gd _key_glow: solid object + its glow), pictures are
# cropped and scaled.
const SRC_H := "res://art_src/hchips/"
const NAMES := {"keen_eye": "keen", "gem_magnet": "magnet", "thick_plating": "plating", "steady_aim": "steady",
	"heavy_hitter": "heavy", "fast_learner": "learner", "head_start": "headstart", "evasive": "evasive",
	"long_burst": "longburst", "planet_hunter": "planet", "last_line": "lastline", "boss_breaker": "boss",
	"double_tap": "tap"}
const FRAME_PX := 256
const EMBLEM_PX := 192

func _initialize() -> void:
	var f := _hsrc("hchip_frame")
	if f != null:
		var out := _fit(_trim(_key_glow(f), 0), FRAME_PX)
		_save(out, "res://icons/hchip_frame.png")
		# the inner slot (her darkest plate inside the inner rim), as shares of the frame: HeroChips.FRAME_SLOT
		var w := out.get_width(); var h := out.get_height()
		var cx := w / 2; var cy := int(h * 0.45)
		var x0 := cx; var x1 := cx; var y0 := cy; var y1 := cy
		while x0 > 0 and _dim(out.get_pixel(x0 - 1, cy)): x0 -= 1
		while x1 < w - 1 and _dim(out.get_pixel(x1 + 1, cy)): x1 += 1
		while y0 > 0 and _dim(out.get_pixel(cx, y0 - 1)): y0 -= 1
		while y1 < h - 1 and _dim(out.get_pixel(cx, y1 + 1)): y1 += 1
		print("frame %dx%d  slot x %.3f..%.3f  y %.3f..%.3f" % [w, h, float(x0) / w, float(x1 + 1) / w, float(y0) / h, float(y1 + 1) / h])
	for n in NAMES:
		var im := _hsrc("hchip_" + String(n))
		if im == null:
			print("hchip_%s: not painted yet (stand-in stays)" % n)
			continue
		var cut := _trim(_key_glow(im), 2)
		_save(_fit(_square(cut), EMBLEM_PX), "res://icons/hchip_%s.png" % NAMES[n])
	quit()

func _dim(c: Color) -> bool:
	return c.a > 0.9 and maxf(maxf(c.r, c.g), c.b) < 0.3

func _hsrc(n: String) -> Image:
	var p := ProjectSettings.globalize_path(SRC_H + n + ".png")
	if not FileAccess.file_exists(p):
		return null
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

# centred on a clear square canvas, so it draws centred in a square rect without stretching
func _square(img: Image) -> Image:
	var s := maxi(img.get_width(), img.get_height())
	var out := Image.create(s, s, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i((s - img.get_width()) / 2, (s - img.get_height()) / 2))
	return out
