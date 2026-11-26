extends SceneTree
# Does a finger that lands ANYWHERE on a page's list scroll it? (Rudy 2026-11-26: "the screen freezes while
# I'm scrolling, I have to lift my finger and put it down again".) Opens SCROLL_SCENE, finds its tallest
# vertical ScrollContainer, and at a grid of points on it: press, drag up 120 px in steps, release; the
# list is put back between tries. Prints how many of the tries moved the list.
#   needs override.cfg (its own save folder, and [input_devices] pointing/emulate_touch_from_mouse=true so the
#   PC counts as a touch screen) and a window:  godot --path . --script res://tools/dev/scroll_test.gd
var _frames := 0
var _sc: ScrollContainer
var _pts: Array = []
var _i := 0
var _phase := 0
var _moved := 0
var _tried := 0
var _from := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg: refused")
		quit(1)
		return
	var save := OS.get_environment("SCROLL_SAVE")
	if save != "":
		var f := FileAccess.open(save, FileAccess.READ)
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(f.get_as_text())
		out.close()
	if OS.get_environment("SCROLL_NOFIX") == "":
		UIKit.tap_fix(self)   # in the game Home installs this at start-up; a page opened alone here would miss it
	change_scene_to_file(OS.get_environment("SCROLL_SCENE"))

func _find(n: Node) -> void:
	if n is ScrollContainer and (n as ScrollContainer).is_visible_in_tree():
		var s: ScrollContainer = n
		if s.get_v_scroll_bar().max_value > s.size.y + 40.0 and (_sc == null or s.size.y > _sc.size.y):
			_sc = s
	for c in n.get_children():
		_find(c)

# a finger, as the phone delivers it to the pages: mouse events made from the touch
func _touch(at: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.position = at
	ev.global_position = at
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	root.push_input(ev, true)

func _drag(at: Vector2, rel: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	ev.relative = rel
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(ev, true)

# what would take the finger there: every control under the point that stops or passes the touch, deepest last
func _what(p: Vector2) -> String:
	var out := ""
	var walk: Array = [root]
	while not walk.is_empty():
		var n: Node = walk.pop_front()
		for c in n.get_children():
			walk.append(c)
			if c is Control and c.is_visible_in_tree() and c.get_global_rect().has_point(p) and c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
				out += " > %s(%s%s)" % [c.get_class(), c.name, " STOP" if c.mouse_filter == Control.MOUSE_FILTER_STOP else ""]
	return out

func _process(_d: float) -> bool:
	_frames += 1
	if _frames < 50:
		return false
	if _frames == 50:
		var call := OS.get_environment("SCROLL_CALL")
		if call != "":
			var parts := call.split("|")
			current_scene.callv(parts[0], Array(parts.slice(1)))
		return false
	if _frames < 90:
		return false
	if _sc == null:
		_find(root)
		if _sc == null:
			print("SCROLL %s: no list long enough to scroll" % OS.get_environment("SCROLL_SCENE"))
			return true
		var r := _sc.get_global_rect()
		for gy in 5:
			for gx in 3:
				_pts.append(r.position + Vector2(r.size.x * (0.2 + 0.3 * gx), r.size.y * (0.3 + 0.13 * gy)))
		return false
	if _i >= _pts.size():
		print("SCROLL %s: %d of %d places scrolled" % [OS.get_environment("SCROLL_SCENE"), _moved, _tried])
		return true
	var p: Vector2 = _pts[_i]
	match _phase:
		0:
			_sc.scroll_vertical = 0
			_from = _sc.scroll_vertical
			_touch(p, true)
		1, 2, 3, 4, 5, 6:
			_drag(p - Vector2(0, 20.0 * _phase), Vector2(0, -20.0))
		7:
			_touch(p - Vector2(0, 120.0), false)
		8:
			_tried += 1
			if absi(_sc.scroll_vertical - _from) > 30:
				_moved += 1
			else:
				print("   stuck at ", p, "  under the finger: ", _what(p))
			_i += 1
			_phase = -1
	_phase += 1
	return false
