extends SceneTree
# Luna's two pictures of 2 Dec (Desktop "Luna to-do 2 Dec"): art_src/fx/shooting_star.png (light on black,
# brightness becomes the alpha) -> fx/shooting_star.png 512x96; art_src/ui/tutorial_hand.png (an object: the
# black joined to the border is flood-filled away, cropped) -> icons/tutorial_hand.png 160 tall.
#   godot --headless --path . --script res://tools/cut_luna_2dec.gd     (then --import)

const FLOOR := 0.03
const KEY := 0.09

func _lum(c: Color) -> float:
	return maxf(c.r, maxf(c.g, c.b))

func _initialize() -> void:
	var star := Image.load_from_file("res://art_src/fx/shooting_star.png")
	star.convert(Image.FORMAT_RGBA8)
	for y in star.get_height():
		for x in star.get_width():
			var c := star.get_pixel(x, y)
			var m := _lum(c)
			var a := clampf((m - FLOOR) / (1.0 - FLOOR), 0.0, 1.0)
			star.set_pixel(x, y, Color(c.r / m, c.g / m, c.b / m, a) if m > 0.001 else Color(1, 1, 1, 0))
	star.resize(512, 96, Image.INTERPOLATE_LANCZOS)
	star.save_png("res://fx/shooting_star.png")

	var hand := Image.load_from_file("res://art_src/ui/tutorial_hand.png")
	hand.convert(Image.FORMAT_RGBA8)
	var w := hand.get_width()
	var h := hand.get_height()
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
		if _lum(hand.get_pixel(px, py)) > KEY:
			continue
		bg[i] = 1
		if px > 0: stack.append(i - 1)
		if px < w - 1: stack.append(i + 1)
		if py > 0: stack.append(i - w)
		if py < h - 1: stack.append(i + w)
	for y in h:
		for x in w:
			if bg[y * w + x] == 1:
				hand.set_pixel(x, y, Color(0, 0, 0, 0))
	var used := hand.get_used_rect().grow(4).intersection(Rect2i(0, 0, w, h))
	hand = hand.get_region(used)
	var sc := 160.0 / float(hand.get_height())
	hand.resize(int(round(hand.get_width() * sc)), 160, Image.INTERPOLATE_LANCZOS)
	hand.save_png("res://icons/tutorial_hand.png")
	print("cut: star 512x96, hand ", hand.get_size())
	quit()
