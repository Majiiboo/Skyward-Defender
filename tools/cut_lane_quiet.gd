extends SceneTree
# THE RUNNER'S LANE, QUIETER INSIDE (follow3, 9 Dec 2026; ChatGPT and Luna on the Pass 1 captures: "the interior fill
# is too luminous; keep the edges and the direction arrows exactly as readable"). Luna's lane (fx/pack2/lane.png, cut
# by tools/cut_fx2.gd) is one strip of gold light with her arrows painted in it: the picture's alpha IS its brightness
# (the flat light between the arrows reaches about 0.62, the arrows 0.7 to 1.0). Nothing is drawn here: a brightness
# curve on her own picture. The flat light keeps FILL_K of its alpha; from ARROW_FROM up to ARROW_FULL a pixel keeps
# more and more, so her arrows are as bright as they were.
#   fx/pack2/lane.png -> fx/pack2/lane_quiet.png   (the fight takes it when it is there: battle.gd _c1_lane_quiet)
# Run: godot --headless --path . --script res://tools/cut_lane_quiet.gd, then --headless --import --path .
const SRC := "res://fx/pack2/lane.png"
const OUT := "res://fx/pack2/lane_quiet.png"
const FILL_K := 0.45
const ARROW_FROM := 0.64
const ARROW_FULL := 0.84

static func keep(a: float) -> float:
	return lerpf(FILL_K, 1.0, smoothstep(ARROW_FROM, ARROW_FULL, a))

func _initialize() -> void:
	var g := ProjectSettings.globalize_path(SRC)
	if not FileAccess.file_exists(g):
		push_error("cut_lane_quiet: missing " + SRC)
		quit(1)
		return
	var im := Image.load_from_file(g)
	im.convert(Image.FORMAT_RGBA8)
	var before := 0.0
	var after := 0.0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			before += c.a
			c.a *= keep(c.a)
			after += c.a
			im.set_pixel(x, y, c)
	im.save_png(ProjectSettings.globalize_path(OUT))
	print("%s %dx%d: the strip keeps %.0f%% of its light (the flat fill %.0f%%, her arrows all of it)" % [OUT, im.get_width(), im.get_height(), 100.0 * after / maxf(before, 1.0), FILL_K * 100.0])
	quit()
