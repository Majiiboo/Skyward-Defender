extends SceneTree
# TITLE CHECK (title.gd): opens the title in a window, waits for TAP TO START, taps the middle of the screen
# and waits for Home. Prints how long each step took. Needs a window and an override.cfg with its own save folder:
#   godot --path . --script res://tools/dev/title_check.gd
# TC_TAP_EARLY=1 also taps once during the logo moment (the skip).

var _f := 0
var _t0 := 0
var _ready_ms := -1
var _tapped := false
var _early := false
var _home_f := 0   # frames on Home (TC_STAY=N stays N frames before quitting: lets the pages loading behind finish)

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("title_check: no override.cfg with a custom user dir")
		quit(1)
		return
	_t0 = Time.get_ticks_msec()
	change_scene_to_file("res://title.tscn")

func _tap() -> void:
	var at := root.get_visible_rect().size * 0.5
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)

func _process(_delta: float) -> bool:
	_f += 1
	var sc := current_scene
	if sc == null:
		return false
	var path := String(sc.scene_file_path)
	if OS.get_environment("TC_TAP_EARLY") == "1" and not _early and _f == 20:
		_early = true
		_tap()
		print("title_check: tapped during the logo (frame 20)")
	if path.ends_with("title.tscn"):
		var tap = sc.get("_tap")
		if _ready_ms < 0 and tap != null and (tap as Control).visible:
			_ready_ms = Time.get_ticks_msec() - _t0
			print("title_check: TAP TO START after %d ms (frame %d), %d files read ahead" % [_ready_ms, _f, (sc.get("_paths") as PackedStringArray).size()])
		if _ready_ms >= 0 and not _tapped and Time.get_ticks_msec() - _t0 > _ready_ms + 400:
			_tapped = true
			_tap()
			print("title_check: tapped")
	elif path.ends_with("hub.tscn"):
		_home_f += 1
		if _home_f == 1:
			print("title_check: Home is open %d ms after start (frame %d)" % [Time.get_ticks_msec() - _t0, _f])
			var pk = sc.get_script().get("_packed")
			print("title_check: pages Home already holds: ", (pk as Dictionary).keys() if pk is Dictionary else "?")
		if _home_f < OS.get_environment("TC_STAY").to_int():
			return false
		print("TITLE CHECK OK")
		quit(0)
	if _f > 1200:
		print("TITLE CHECK FAILED: still on ", path)
		quit(1)
	return false
