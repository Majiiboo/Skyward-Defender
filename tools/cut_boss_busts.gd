extends "res://tools/cut_ui_art.gd"
# THE TWELVE BOSS BUSTS (Luna, 9 Dec 2026; w2_end, 10 Dec): each boss and mini-boss as a bust on black. Nothing is
# drawn: the black round the bust is keyed away (the same tight outside-in key as the rank insignia, so the dark inside
# of a shell stays solid), then trimmed, squared and scaled.
#   art_src/bosses/boss_<id>_bust.png -> icons/boss_bust_<id>.png (256 px; EndCard.bust reads them: the boss defeat
#   card, the loss card, the Boss Rush end card)
# Run: godot --headless --path . --script res://tools/cut_boss_busts.gd, then --headless --import --path .
const B_SRC := "res://art_src/bosses/"
const B_SIZE := 256
const IDS := ["thornwing", "hive_mother", "wrecker", "queen", "smelter", "caldera", "refractor", "monolith", "tempest",
	"stormheart", "overseer", "prime"]

func _initialize() -> void:
	for id in IDS:
		var p := B_SRC + "boss_%s_bust.png" % id
		if not FileAccess.file_exists(p):
			push_error("cut_boss_busts: missing " + p)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		img.convert(Image.FORMAT_RGBA8)
		var keyed := _solid(img, 1.0, 6.0, 3, false)
		var used := keyed.get_used_rect()
		var side := maxi(used.size.x, used.size.y)
		var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
		sq.blit_rect(keyed, used, Vector2i((side - used.size.x) / 2, (side - used.size.y) / 2))
		sq.resize(B_SIZE, B_SIZE, Image.INTERPOLATE_LANCZOS)
		_save(sq, "res://icons/boss_bust_%s.png" % id)
		print("%s: bust cut (%d x %d solid)" % [id, used.size.x, used.size.y])
	quit()
