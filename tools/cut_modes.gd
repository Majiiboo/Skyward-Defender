extends SceneTree
# LUNA'S MODE TILES (7 Dec 2026, SETTLED-2026-12-07.md "Modes"): art_src/modes/mode_<id>.png (1024x1024, painted to the
# edges) -> icons/mode_<id>.png (the 2-column tile on the Modes page, 512x512) and icons/mode_<id>_scene.png (the
# header band of the mode's own page: the middle band of the same painting, 960x420; Luna kept each subject in the
# middle third so this crop holds it; BAND_TOP moves the band for a scene whose subject sits higher). Crops and scaling
# only, nothing redrawn.
#   godot --headless --path . --script res://tools/cut_modes.gd   then   godot --headless --import --path .
# Also cuts art_src/modes/campaign_banner.png (1536x512) -> icons/mode_campaign_banner.png (1152x384) when it exists.

const IDS := ["mission", "trials", "expedition", "horde", "ranks", "event", "bossrush", "elite"]
const TILE := 512
const SCENE := Vector2i(960, 420)
# WHERE A SCENE'S BAND STARTS when the middle band cuts its subject (source pixels from the top of the 1024 painting; the
# middle band starts at 288). Today's Mission (Rudy's play note 22, 10 Dec; SETTLED-2026-12-10 row 7): the middle band cut
# through the hologram ring (it spans about 232-410). From 180 the ring is whole with sky above it for the page's top
# fade, and the planet rises under it into the foot fade.
const BAND_TOP := {"mission": 180}

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://icons"))
	var made := 0
	for id in IDS:
		var src := "res://art_src/modes/mode_%s.png" % id
		if not FileAccess.file_exists(src):
			print("  (not yet) ", src)
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(src))
		if img == null or img.is_empty():
			push_error("cut_modes: cannot read " + src)
			continue
		img.convert(Image.FORMAT_RGB8)
		var tile := img.duplicate() as Image
		tile.resize(TILE, TILE, Image.INTERPOLATE_LANCZOS)
		tile.save_png(ProjectSettings.globalize_path("res://icons/mode_%s.png" % id))
		# the header band: full width, a band of the scene's aspect around the middle
		var bw := img.get_width()
		var bh := int(round(float(bw) * float(SCENE.y) / float(SCENE.x)))
		var y0 := clampi(int(BAND_TOP.get(id, int((img.get_height() - bh) / 2))), 0, img.get_height() - bh)
		var band := img.get_region(Rect2i(0, y0, bw, bh))
		band.resize(SCENE.x, SCENE.y, Image.INTERPOLATE_LANCZOS)
		band.save_png(ProjectSettings.globalize_path("res://icons/mode_%s_scene.png" % id))
		made += 1
		print("  cut ", id)
	var bsrc := "res://art_src/modes/campaign_banner.png"
	if FileAccess.file_exists(bsrc):
		var b := Image.load_from_file(ProjectSettings.globalize_path(bsrc))
		b.convert(Image.FORMAT_RGB8)
		b.resize(1152, 384, Image.INTERPOLATE_LANCZOS)
		b.save_png(ProjectSettings.globalize_path("res://icons/mode_campaign_banner.png"))
		print("  cut campaign banner")
	print("cut_modes: %d tiles" % made)
	quit()
