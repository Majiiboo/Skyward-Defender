extends SceneTree
# two pictures side by side: PAIR_A, PAIR_B -> PAIR_OUT
func _initialize() -> void:
	var a := Image.load_from_file(OS.get_environment("PAIR_A"))
	var b := Image.load_from_file(OS.get_environment("PAIR_B"))
	var o := Image.create(a.get_width() + b.get_width() + 8, maxi(a.get_height(), b.get_height()), false, Image.FORMAT_RGBA8)
	o.fill(Color(1, 1, 1, 1))
	o.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	o.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(a.get_width() + 8, 0))
	o.save_png(OS.get_environment("PAIR_OUT"))
	quit(0)
