extends SceneTree
# A picture of the "Where to find it" sheet (sources.gd) over a page, with a made-up save.
# Needs a window and a separate save folder (override.cfg, as for tools/dev/capture.gd):
#   SRC_ID=ess_ion SRC_SCENE=res://gear.tscn CAP_SAVE=tools/dev/save_rich.json \
#     godot --path . --script res://tools/dev/sources_capture.gd --write-movie out/src.png --quit-after 60
# SRC_ID: any id of Sources.ids(), or "shards:<hero>". SRC_SCENE: the page under it (gear.tscn).

var _frames := 0

func _initialize() -> void:
	var sv := OS.get_environment("CAP_SAVE")
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("sources_capture.gd: no override.cfg with a custom user dir; refusing to run on the real save")
		quit(1)
		return
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(f.get_as_text())
			out.close()
	var scene := OS.get_environment("SRC_SCENE")
	change_scene_to_file(scene if scene != "" else "res://gear.tscn")

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_frames += 1
	# SRC_CALL=_level_sheet + SRC_TAP=196,823: open something on the page, then TAP a chip there
	# (a real press and release at that point), to see the hook open the sheet by itself
	var tap := OS.get_environment("SRC_TAP")
	if tap != "":
		if _frames == 10 and OS.get_environment("SRC_CALL") != "":
			current_scene.call(OS.get_environment("SRC_CALL"))
		if _frames == 40 or _frames == 42:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = _frames == 40
			ev.position = Vector2(float(tap.get_slice(",", 0)), float(tap.get_slice(",", 1)))
			ev.global_position = ev.position
			root.push_input(ev)
		return false
	if _frames == 10 and current_scene is Control:
		var id := OS.get_environment("SRC_ID")
		Sources.show(current_scene, id if id != "" else "ess_ion")
	return false
