extends SceneTree
# THE PLANET AT THE TOP OF THE CAMPAIGN SKY (Rudy's idea, settled with Luna 5 Dec 2026; REVIEW-fight-top.md):
# in a Campaign fight the lower edge of the enemies' home planet sits at the very top of the sky, a dark crescent
# the bugs come down from. Made from Luna's Expedition planet bodies (art_src/planets/exp_<n>_body.png, 1024 x 1024,
# a sphere on black); nothing is painted here: her sphere is scaled, the bottom cap is cut out, darkened, softened.
#   art_src/planets/exp_<n>_body.png -> skies/crown_<planet>.webp   480 x CROWN_H (the 480-wide screen at 1x), RGBA:
#   the sphere's bottom cap as if the planet had radius CROWN_R px, centred on the screen, clear outside the sphere.
# Luna's guard: a BACKDROP only. Darkened and capped in brightness (DARK, LUMA_MAX) so it is always darker than anything
# in play, softened (SOFT), and drawn by the fight behind everything (Backdrop.draw_crown).
#   godot --headless --path . --script res://tools/cut_planet_crowns.gd   then   godot --headless --import --path .
const SRC := "res://art_src/planets/"
# each Campaign planet (StageData AREAS 1-6, Backdrop.PLANET_OF keys) -> the body of Luna's that suits its family:
# Hive -> 7 (dark rock split by green glowing cracks, the hive's green glow), Scrap -> 5 (dark riveted metal plates
# with small orange lights, a junk machine world), Magma -> 2 (black crust, lava rivers), Crystal -> 4 (frost and
# ice crystals), Plasma -> 10 (violet storm bands with lightning), Sentinel -> 12 (black sphere ruled with gold
# lines and plates, a machine planet like the Sentinel's grid).
const BODY_FOR := {"hive": 7, "scrap": 5, "magma": 2, "crystal": 4, "plasma": 10, "sentinel": 12}
const CROWN_R := 440.0    # the planet's radius on a 480-wide screen (Backdrop.CROWN_R: keep them equal)
const CROWN_H := 160      # how much of its bottom cap is kept (Backdrop.CROWN_H)
const DARK := 0.5         # her colours times this...
const LUMA_MAX := 0.32    # ...and no pixel brighter than this (lava and gold lines included)
const DESAT := 0.25       # a little of the colour goes, so it sits back in the haze
const SOFT := 2           # softened: shrunk by this and grown back

func _initialize() -> void:
	for p in BODY_FOR:
		_cut(String(p), int(BODY_FOR[p]))
	quit()

func _cut(planet: String, n: int) -> void:
	var path := ProjectSettings.globalize_path(SRC + "exp_%d_body.png" % n)
	if not FileAccess.file_exists(path):
		print(planet, ": exp_%d_body.png not there" % n)
		return
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	# the sphere: its left, right and bottom edges where her black ends (the top may carry a tower: not used)
	var w := im.get_width()
	var h := im.get_height()
	var l := w
	var r := -1
	var b := -1
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var c := im.get_pixel(x, y)
			if maxf(maxf(c.r, c.g), c.b) > 0.10:
				l = mini(l, x)
				r = maxi(r, x)
				b = maxi(b, y)
	if r <= l:
		print(planet, ": no sphere found")
		return
	var rad: float = (r - l) * 0.5
	var cx: float = (l + r) * 0.5
	var cy: float = b - rad
	# scale her sphere so its radius is CROWN_R, then cut the bottom cap, 480 wide around the centre
	var k: float = CROWN_R / rad
	im.resize(maxi(1, roundi(w * k)), maxi(1, roundi(h * k)), Image.INTERPOLATE_LANCZOS)
	var scx: float = cx * k
	var scy: float = cy * k
	var out := Image.create(480, CROWN_H, false, Image.FORMAT_RGBA8)
	var x0: int = roundi(scx - 240.0)
	var y0: int = roundi(scy + CROWN_R - CROWN_H)
	for oy in CROWN_H:
		for ox in 480:
			var sx := clampi(x0 + ox, 0, im.get_width() - 1)
			var sy := clampi(y0 + oy, 0, im.get_height() - 1)
			var c := im.get_pixel(sx, sy)
			var g: float = c.r * 0.3 + c.g * 0.59 + c.b * 0.11
			var d := Color(lerpf(c.r, g, DESAT), lerpf(c.g, g, DESAT), lerpf(c.b, g, DESAT)) * DARK
			var lum: float = d.r * 0.3 + d.g * 0.59 + d.b * 0.11
			if lum > LUMA_MAX:
				d = d * (LUMA_MAX / lum)
			out.set_pixel(ox, oy, Color(d.r, d.g, d.b, 1.0))
	# softened: down and back up
	out.resize(480 / SOFT, CROWN_H / SOFT, Image.INTERPOLATE_BILINEAR)
	out.resize(480, CROWN_H, Image.INTERPOLATE_BILINEAR)
	# clear outside the sphere (a 2 px soft edge), measured on the screen circle, so no square corner shows
	for oy in CROWN_H:
		for ox in 480:
			var dx: float = ox + 0.5 - 240.0
			var dy: float = (CROWN_R - CROWN_H) + oy + 0.5
			var a: float = clampf((CROWN_R - sqrt(dx * dx + dy * dy)) / 2.0, 0.0, 1.0)
			var c := out.get_pixel(ox, oy)
			out.set_pixel(ox, oy, Color(c.r, c.g, c.b, a))
	var dst := "res://skies/crown_%s.webp" % planet
	var err := out.save_webp(ProjectSettings.globalize_path(dst), true, 0.85)
	print("%-28s from exp_%d_body  sphere r %.0f px  %s" % [dst, n, rad, "ok" if err == OK else "error %d" % err])
