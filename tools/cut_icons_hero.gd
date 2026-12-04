extends "res://tools/cut_icons3.gd"
# Cuts Luna's HERO LINE part icons (art_src/icons_hero/mat_<id>.png, 1024 square, plain black,
# one picture each) -> icons/mat_<id>.png 96 px, keyed and squared exactly like cut_icons3's
# materials sheet; Materials.icon picks them up by name (suitpatch, servojoint, herocore).
# Run: godot --headless --path . --script res://tools/cut_icons_hero.gd   (then --import)

const SRC_H := "res://art_src/icons_hero/"
const HERO_MATS := ["suitpatch", "servojoint", "herocore"]

func _initialize() -> void:
	for id in HERO_MATS:
		var p: String = SRC_H + "mat_%s.png" % id
		if not FileAccess.file_exists(p):
			print("mat_%s: not delivered, the stand-in icon stays" % id)
			continue
		var cut := _trim(_solid(_img(p), 10.0, 26.0, 2), 3)
		_save(_square(cut, ICON_PX), "res://icons/mat_%s.png" % id)
	quit()
