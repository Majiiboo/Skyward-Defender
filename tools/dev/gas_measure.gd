extends SceneTree
# WHAT YOU SEE IS WHAT HURTS, MEASURED (REVIEW-gas.md): reads a 480 x 960 picture of the Thornwing's wall saved by
# tools/dev/gas_capture.gd and finds the gas in it by colour (green well above red and blue: the sky is blue, the
# gas is the only green thing in that band of the sky), then prints where the gas ends against where the wall hurts.
#   GM_PIC=captures_review/gas/after/gas_200.png GM_Y=535 GM_GAP=330 godot --headless --path . --script res://tools/dev/gas_measure.gd
# GM_Y / GM_GAP: the wall's middle and its gap's middle in that picture (gas_capture.gd prints both).
# Printed: the lane's two edges as seen (the first column, going out from the lane's middle, where the gas is
# plain to see) against the gap's edges; the cloud's lower and upper edge as seen against what hurts.
const GAP := 96.0       # battle.gd THORN_GAP
const HURT := 22.0      # battle.gd: THORN_WALL_H / 2 + 8
const HERO := 14.0      # half the hero's width and height, about

func _green(c: Color) -> float:
	return c.g - maxf(c.r, c.b)

func _initialize() -> void:
	var img := Image.load_from_file(OS.get_environment("GM_PIC"))
	var y: int = int(OS.get_environment("GM_Y"))
	if img == null or y < 80 or y > img.get_height() - 70:
		print("gas_measure: GM_PIC must be a saved picture and GM_Y the wall's middle in it (80 or more from the top, 70 from the bottom)")
		quit(1)
		return
	var gap: float = float(OS.get_environment("GM_GAP"))
	var strong := float(OS.get_environment("GM_MIN")) if OS.get_environment("GM_MIN") != "" else 0.14
	# the lane: going out from its middle, the first column with plain gas anywhere in the hurting rows
	var edges: Array = []
	for dir: int in [-1, 1]:
		var x: int = int(gap)
		var found := -1
		while x > 2 and x < img.get_width() - 2:
			var n := 0
			for yy in range(y - int(HURT), y + int(HURT) + 1):
				if _green(img.get_pixel(x, yy)) > strong:
					n += 1
			if n >= 4:
				found = x
				break
			x += dir
		edges.append(found)
	print("lane: the gas is plain to see from x %d (left) and x %d (right); the gap's edges are %.0f and %.0f; the hero is hurt with his middle past %.0f / %.0f (his side then %.0f px inside the gas)" % [
		edges[0], edges[1], gap - GAP * 0.5, gap + GAP * 0.5, gap - GAP * 0.5 + 10.0, gap + GAP * 0.5 - 10.0, HERO - 10.0])
	# the cloud's lower and upper edge: per column outside the lane, the lowest and the highest plain-gas pixel
	var lows: Array = []
	var highs: Array = []
	for x in range(4, img.get_width() - 4, 3):
		if absf(float(x) - gap) < GAP * 0.5 + 30.0:
			continue
		var lo := -1
		var hi := -1
		for yy in range(y - 70, y + 60):
			if _green(img.get_pixel(x, yy)) > strong:
				if hi < 0:
					hi = yy
				lo = yy
		if lo >= 0:
			lows.append(lo - y)
			highs.append(hi - y)
	lows.sort()
	highs.sort()
	if lows.is_empty():
		print("cloud: no gas found")
	else:
		print("cloud: its lower edge lies %d px under the wall's middle (half the columns; from %d to %d); the wall hurts when its middle is %.0f above the hero's middle. Its upper edge lies %d px above (half the columns; from %d to %d); what hurts ends %.0f above" % [
			lows[lows.size() / 2], lows[0], lows[lows.size() - 1], HURT, -int(highs[highs.size() / 2]), -int(highs[highs.size() - 1]), -int(highs[0]), HURT])
	quit()
