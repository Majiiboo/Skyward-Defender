extends SceneTree
# Cuts Luna's 10,000 crystal pack (art_src/ui_night/crystals_6.png, 11 Dec night) into icons/crystals_6.png with the
# same steps tools/cut_store2.gd uses for crystals_1..5 (key the black away, trim, square at 192). Store.crystal_pile
# picks icons/crystals_6.png up by itself (w1_store). Run, then --headless --import --path .
#   godot --headless --path . --script res://tools/cut_crystals6.gd

func _initialize() -> void:
	var c = load("res://tools/cut_store2.gd").new()
	var img: Image = c._img("res://art_src/ui_night/crystals_6.png")
	c._save(c._square(c._trim(c._solid(img, 10.0, 26.0, 2), 2), 192), "res://icons/crystals_6.png")
	print("cut_crystals6: icons/crystals_6.png written")
	c.free()
	quit()
