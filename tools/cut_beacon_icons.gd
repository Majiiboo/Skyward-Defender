extends "res://tools/cut_ui_art.gd"
# Cuts Luna's Recruit currency icons (art_src/beacons, 5 Dec 2026): beacon_mark.png (a dark armoured token with the
# cyan dome) and star_dust.png (a glass vial of golden stardust) into icons/beacon_mark.png and icons/star_dust.png,
# keyed off black, trimmed and squared at 128 px. Beacons picks them up by those names (stand-ins until then).
# Run: godot --headless --path . --script res://tools/cut_beacon_icons.gd   (then --import)

const ICON_SRC := "res://art_src/beacons/"

func _initialize() -> void:
	for n in ["beacon_mark", "star_dust", "look_shard"]:
		var p: String = ICON_SRC + n + ".png"
		if not FileAccess.file_exists(p):
			print("%s: not painted yet" % n)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		img.convert(Image.FORMAT_RGBA8)
		var fit := _fit(_trim(_solid(img, 10.0, 26.0, 2), 2), 128)
		var sq := Image.create(128, 128, false, Image.FORMAT_RGBA8)   # square, the picture centred (the vial is tall)
		sq.blit_rect(fit, Rect2i(Vector2i.ZERO, fit.get_size()), Vector2i((128 - fit.get_width()) / 2, (128 - fit.get_height()) / 2))
		_save(sq, "res://icons/%s.png" % n)
	quit()
