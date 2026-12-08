extends "res://tools/cut_ui_art.gd"
# A HERO'S ROSTER PORTRAIT from Luna's head-and-shoulders painting on plain black (8 Dec 2026: Rook had none, so his
# face was a crop of a full-body frame, PHONE-NOTES-2026-12-07 Home note 3). Nothing is drawn: keyed, trimmed,
# squared and scaled only.
#   art_src/portraits/<id>_portrait.png -> heroes/<id>/portrait.png (256 px square, transparent)
# Dark armour on black keys with the tight setting (only the true black goes), like Cinder's concept.
# Run: godot --headless --path . --script res://tools/cut_portrait.gd   (CUT_ONLY=rook), then --headless --import --path .

const P_SRC := "res://art_src/portraits/"
const P_SIZE := 256
const TIGHT := ["rook"]

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var dir := DirAccess.open(P_SRC)
	if dir == null:
		push_error("cut_portrait: no " + P_SRC)
		quit(1)
		return
	for f in dir.get_files():
		if not f.ends_with("_portrait.png"):
			continue
		var id := f.trim_suffix("_portrait.png")
		if only != "" and not only.split(",").has(id):
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(P_SRC + f))
		img.convert(Image.FORMAT_RGBA8)
		var keyed := _solid(img, 1.0, 6.0, 3, false) if TIGHT.has(id) else _solid(img, 14.0, 34.0, 3, false)   # (no seeding from the foot: the shoulders run out of the frame there)
		var used := keyed.get_used_rect()
		var side := maxi(used.size.x, used.size.y) + 8
		var sq := Image.create(side, side, false, Image.FORMAT_RGBA8)
		# centred across, standing on the bottom edge (head and shoulders run out of the frame at the foot)
		sq.blit_rect(keyed, used, Vector2i((side - used.size.x) / 2, side - used.size.y))
		sq.resize(P_SIZE, P_SIZE, Image.INTERPOLATE_LANCZOS)
		var out := "res://heroes/%s/" % id
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
		_save(sq, out + "portrait.png")
		print("%s: portrait cut (%d x %d solid)" % [id, used.size.x, used.size.y])
	quit()
