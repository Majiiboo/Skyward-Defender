extends "res://tools/cut_ui_art.gd"
# Cuts Luna's Heat badges (art_src/heat, 4 Dec 2026: a flame inside a dial ring; heat_badge_5 steel and orange,
# heat_badge_10 gold and white-hot) into icons/heat_badge_5.png and heat_badge_10.png, keyed off black, trimmed and
# squared at 128 px. Heat.badge_icon picks them up by name (it uses the trophy rings until they exist).
# Run: godot --headless --path . --script res://tools/cut_heat.gd   (then --import)

const HEAT_SRC := "res://art_src/heat/"

func _initialize() -> void:
	for n in ["heat_badge_5", "heat_badge_10"]:
		var p: String = HEAT_SRC + n + ".png"
		if not FileAccess.file_exists(p):
			print("%s: not painted yet" % n)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		img.convert(Image.FORMAT_RGBA8)
		_save(_fit(_trim(_solid(img, 10.0, 26.0, 2), 2), 128), "res://icons/%s.png" % n)
		print("res://icons/%s.png" % n)
	quit()
