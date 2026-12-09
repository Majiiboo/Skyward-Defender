extends "res://tools/cut_ui_art.gd"
# THE SIX ELEMENT MEDALLIONS (Luna, 8 Dec 2026; DESIGN-DECISIONS A8 row 8): round dark-metal medallions, the element as
# light inside. Nothing is drawn: the black round the disc is keyed away (tight key from the outside in, so the dark
# centre stays solid), then trimmed, squared and scaled.
#   art_src/medals/el_medal_<word>.png -> icons/el_medal_<word>.png (160 px; UIKit.element_icon reads them)
# Run: godot --headless --path . --script res://tools/cut_medals.gd, then --headless --import --path .
const M_SRC := "res://art_src/medals/"
const M_SIZE := 160

func _initialize() -> void:
	for w in ["laser", "electric", "ice", "void", "dark", "fire"]:
		var p := M_SRC + "el_medal_%s.png" % w
		if not FileAccess.file_exists(p):
			push_error("cut_medals: missing " + p)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		img.convert(Image.FORMAT_RGBA8)
		var keyed := _solid(img, 1.0, 6.0, 3, false)
		var used := keyed.get_used_rect()
		var side := maxi(used.size.x, used.size.y)
		var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
		sq.blit_rect(keyed, used, Vector2i((side - used.size.x) / 2, (side - used.size.y) / 2))
		sq.resize(M_SIZE, M_SIZE, Image.INTERPOLATE_LANCZOS)
		_save(sq, "res://icons/el_medal_%s.png" % w)
		print("%s: medallion cut (%d x %d solid)" % [w, used.size.x, used.size.y])
	quit()
