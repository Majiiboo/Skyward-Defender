extends SceneTree
# REVIEW OF w1_motion: HOW LONG UNTIL THE NEXT SCREEN IS THERE when Flow changes the screen? (real time, no fixed
# clock.) Flow keeps a still picture of the old page until the next scene is loaded and built; for a big scene (the
# first fight of a session: 1.3 s on the PC) the player would look at a frozen screen all that time, so Flow fades
# the picture to its veil after T_OPEN (0.2 s). Prints, per target, the milliseconds from the call to the frame the
# new scene is the current one: over 200 = the veil shows. Needs a window and an override.cfg with its own save folder:
#   godot --path . --script res://tools/dev/rv_w1_motion_wait.gd

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_motion_wait.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			d["hints_on"] = false
			d["sound_on"] = false
			d["music_on"] = false
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()
	_run.call_deferred()

func _go(path: String) -> void:
	var flow := root.get_node("Flow")
	var was := current_scene
	var t0 := Time.get_ticks_msec()
	flow.call("go", path)
	var frames := 0
	while current_scene == was or current_scene == null:
		await process_frame
		frames += 1
		if frames > 1200:
			break
	var t1 := Time.get_ticks_msec()
	while bool(flow.get("busy")):
		await process_frame
	print("WAIT %-28s next screen there after %4d ms (%3d frames), usable after %4d ms" % [path.get_file(), t1 - t0, frames, Time.get_ticks_msec() - t0])
	for i in 90:
		await process_frame

func _run() -> void:
	change_scene_to_file("res://hub.tscn")
	for i in 120:
		await process_frame
	for round in 2:
		await _go("res://battle.tscn")
		await _go("res://hub.tscn")
		await _go("res://stage_map.tscn")
		await _go("res://hub.tscn")
		await _go("res://research_page.tscn")
		await _go("res://hub.tscn")
	print("RV WAIT DONE")
	quit(0)
