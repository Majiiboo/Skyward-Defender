extends SceneTree
# A SCREEN DRIVEN BY TAPS (review of pn_home, 10 Dec 2026): opens a scene on a made-up save and presses the window at
# given frames, like a finger, so a pop-up can be opened, tapped twice quickly, closed by a tap outside ... and filmed.
# Needs an override.cfg with its own save folder (it stops without one: the real save is never touched).
#   RV_FRESH=1 (no save at all: a new player), RV_SCENE (default res://hub.tscn), RV_SAVE (json; none = keep what is there),
#   RV_PATCH='{"reduce_motion":true}' (keys laid over that save), RV_TAPS="150:60:860,152:60:860" (frame:x:y, a
#   press at that frame and its release two frames later), RV_BACK="200" (frames at which the phone's Back is sent),
#   RV_KEYS="coins,box_gift_day" (save keys printed every 60 frames from frame 120, with the pop-ups up).
# Prints lines starting with "RVT". With --write-movie every frame is a picture.

var _frames := 0
var _taps: Array = []    # [frame, Vector2]
var _backs: Array = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_tap_drive.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var sv := OS.get_environment("RV_SAVE")
	# RV_FRESH=1: a NEW player (no save at all). With any made-up save the spare copies of the save before it go too
	# (save_io.gd reads the .bak when the save is missing or empty, so an old test save would come back)
	if OS.get_environment("RV_FRESH") == "1" or sv != "":
		for f in ["skybound_save.json", "skybound_save.bak", "skybound_save.tmp", "skybound_save.bak.tmp"]:
			if FileAccess.file_exists("user://" + f):
				DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + f))
	var d: Dictionary = {}
	if sv != "":
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(sv))
		if typeof(got) == TYPE_DICTIONARY:
			d = got
	elif FileAccess.file_exists("user://skybound_save.json"):
		var kept: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://skybound_save.json"))
		if typeof(kept) == TYPE_DICTIONARY:
			d = kept
	var patch: Variant = JSON.parse_string(OS.get_environment("RV_PATCH")) if OS.get_environment("RV_PATCH") != "" else null
	if typeof(patch) == TYPE_DICTIONARY:
		d.merge(patch as Dictionary, true)
	if sv != "" or typeof(patch) == TYPE_DICTIONARY:
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(JSON.stringify(d))
		out.close()
	for t in OS.get_environment("RV_TAPS").split(",", false):
		var p := t.split(":")
		if p.size() >= 3:
			_taps.append([int(p[0]), Vector2(float(p[1]), float(p[2]))])
	for b in OS.get_environment("RV_BACK").split(",", false):
		_backs.append(int(b))
	var scene := OS.get_environment("RV_SCENE")
	change_scene_to_file(scene if scene != "" else "res://hub.tscn")

func _press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e)

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_frames += 1
	for t in _taps:
		if int(t[0]) == _frames:
			_press(t[1], true)
			print("RVT frame %d tap %s" % [_frames, str(t[1])])
		elif int(t[0]) + 2 == _frames:
			_press(t[1], false)
	if _backs.has(_frames):
		root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		print("RVT frame %d back" % _frames)
	if _frames >= 120 and _frames % 60 == 0:
		var s: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://skybound_save.json"))
		var line := "RVT frame %d" % _frames
		if typeof(s) == TYPE_DICTIONARY:
			for k in OS.get_environment("RV_KEYS").split(",", false):
				line += "  %s=%s" % [k, str((s as Dictionary).get(k, "-"))]
		var ups: Array = []
		for g in ["kit_modal", "sheet_cover"]:
			for n in get_nodes_in_group(g):
				if not ups.has(String(n.name)):
					ups.append(String(n.name))
		print(line, "  up=", ups)
	return false
