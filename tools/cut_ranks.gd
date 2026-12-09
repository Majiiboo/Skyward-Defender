extends "res://tools/cut_ui_art.gd"
# THE TEN RANK INSIGNIA (Luna, 9 Dec 2026): bright metal and light on black.
# light inside. Nothing is drawn: the black round the disc is keyed away (tight key from the outside in, so the dark
# centre stays solid), then trimmed, squared and scaled.
#   art_src/ranks/rank_<id>.png -> icons/rank_<id>.png (192 px; Promotion.rank_icon reads them)
# Run: godot --headless --path . --script res://tools/cut_ranks.gd, then --headless --import --path .
const M_SRC := "res://art_src/ranks/"
const M_SIZE := 192

func _initialize() -> void:
	for w in ["cadet", "ensign", "ace", "comet", "meteor", "nova", "pulsar", "quasar", "supernova", "singularity"]:
		var p := M_SRC + "rank_%s.png" % w
		if not FileAccess.file_exists(p):
			push_error("cut_ranks: missing " + p)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		img.convert(Image.FORMAT_RGBA8)
		var keyed := _solid(img, 1.0, 6.0, 3, false)
		var used := keyed.get_used_rect()
		var side := maxi(used.size.x, used.size.y)
		var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
		sq.blit_rect(keyed, used, Vector2i((side - used.size.x) / 2, (side - used.size.y) / 2))
		sq.resize(M_SIZE, M_SIZE, Image.INTERPOLATE_LANCZOS)
		_save(sq, "res://icons/rank_%s.png" % w)
		print("%s: insignia cut (%d x %d solid)" % [w, used.size.x, used.size.y])
	quit()
