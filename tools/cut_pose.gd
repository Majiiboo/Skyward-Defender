extends "res://tools/cut_ui_art.gd"
# Cuts Luna's SHOWCASE POSES (Rudy, 2026-12-02: "a cool stance in the heroes menu", e.g. Rook holding
# his rifle across his chest so you see the gun from the side) for the Heroes page:
#   art_src/poses/<id>_pose.png (or .webp), the whole hero on plain black
#     -> heroes/<id>/pose.png   keyed off black, cropped tight to the figure (his soles on the
#        bottom edge), scaled to the height of his turn frames' figure, so he stands as tall as now
#   art_src/poses/<id>_t3_pose.(png|webp) -> heroes/<id>/t3/pose.png   (his five-star look's pose)
# The Heroes page shows heroes/<id>/pose.png (the earned tier's first) in place of the turn frames,
# standing on the platform and breathing (gear.gd PilotShowcase, PilotRig.pose_path).
# Run: godot --headless --path . --script res://tools/cut_pose.gd   (CUT_ONLY=rook,frost cuts just those)
#   then tools/dev/measure_feet.gd (writes hero_feet.gd) and --headless --import --path .

const POSE_SRC := "res://art_src/poses/"
const FRAME_H := 640   # the turn frames' height (cut_heroes.gd TARGET_H)

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var n := 0
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(POSE_SRC)):
		print("no art_src/poses/ folder yet: nothing to cut")
		quit()
		return
	for f in DirAccess.get_files_at(POSE_SRC):
		if not (f.ends_with("_pose.png") or f.ends_with("_pose.webp")):
			continue
		var stem := f.get_basename().trim_suffix("_pose")   # "rook" or "rook_t3"
		var id := stem.get_slice("_", 0)
		var tier := stem.get_slice("_", 1) if stem.contains("_") else ""
		if only != "" and not only.split(",").has(id):
			continue
		if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://heroes/" + id)):
			print("skipped %s: no hero called %s" % [f, id])
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(POSE_SRC + f))
		img.convert(Image.FORMAT_RGBA8)
		var cut := _trim(_solid(img), 0)
		var out_dir := "res://heroes/%s/%s" % [id, (tier + "/") if tier != "" else ""]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
		var want := roundi(FRAME_H * _figure_share(out_dir))
		var s := float(want) / cut.get_height()
		cut.resize(maxi(1, roundi(cut.get_width() * s)), want, Image.INTERPOLATE_LANCZOS)
		_save(cut, out_dir + "pose.png")
		n += 1
	print("poses cut: %d (now run tools/dev/measure_feet.gd and --import)" % n)
	quit()

# how much of his turn frame's height the figure fills (head to soles), from the frame facing you
func _figure_share(dir: String) -> float:
	var p := dir + "turn_3.png"
	if not FileAccess.file_exists(p):
		p = dir + "turn_1.png"
	if not FileAccess.file_exists(p):
		return 0.97
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	img.convert(Image.FORMAT_RGBA8)
	var u := img.get_used_rect()
	return float(u.size.y) / img.get_height()
