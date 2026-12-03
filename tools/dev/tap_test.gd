extends SceneTree
# TOUCH TEST (2026-11-26, Rudy: "on every page I have to click more than once to select something").
# Drives a menu page with real touch events (InputEventScreenTouch down, a small InputEventScreenDrag,
# InputEventScreenTouch up) and counts how many taps reach the button under the finger.
# Needs a window (not --headless) and an override.cfg with its own save folder, as capture.gd does:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_taps"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' > override.cfg
#   TAP_SCENE=res://gear.tscn TAP_SAVE=some.json godot --path . --script res://tools/dev/tap_test.gd
# Env:
#   TAP_MODE   "count" (default): every button on the page in turn, the page loaded fresh for each
#              "open":  the page is opened through Flow (UIKit.go) and ONE button is tapped TAP_AFTER
#                       frames after the new page is first in the tree (a tap right after arriving)
#              "seq":   taps one after the other on the targets in TAP_PICK ("pod 2;Repair;LEVEL UP"), the
#                       first at frame 40 (use with --write-movie to see the frames around each)
#   TAP_SCENE, TAP_SAVE, TAP_META ("gear_page=1,store_tab=2")
#   TAP_SLIDE  pixels the finger slides while down (default 6)
#   TAP_DZ     force every list's scroll_deadzone to this (phase 3: no longer used, Gesture.SLOP decides)
#   TAP_PICK   index into the target list, or a piece of the target's printed name
#   TAP_AFTER  (open) frames to wait after the page arrives before the tap (default 2)
#   TAP_LIST=1 print the targets and stop

var _mode := "count"
var _scene := "res://gear.tscn"
var _slide := 6.0
var _f := 0            # frames in the current step
var _i := -1           # target index (count)
var _n := 0            # targets on the page
var _hit := 0
var _miss: Array = []
var _state := "load"
var _target: Dictionary = {}
var _got := false
var _names: Array = []
var _seq_done := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("tap_test.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	# a PC has no touch screen, and a scrolling list only follows a finger when there is one: say there is
	Input.emulate_touch_from_mouse = true
	_mode = _env("TAP_MODE", "count")
	_scene = _env("TAP_SCENE", "res://gear.tscn")
	_slide = float(_env("TAP_SLIDE", "6"))
	_write_save()
	if _mode == "open":
		_metas()
		change_scene_to_file("res://tools/dev/tap_blank.tscn" if ResourceLoader.exists("res://tools/dev/tap_blank.tscn") else _scene)
	else:
		_reload()

func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k)
	return v if v != "" else d

func _write_save() -> void:
	var sv := OS.get_environment("TAP_SAVE")
	if sv == "":
		return
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var txt := f.get_as_text()
		var d = JSON.parse_string(txt)
		if typeof(d) == TYPE_DICTIONARY:   # TAP_HINTS=1 keeps the first-time hint cards (they cover the bottom of a page)
			d["hints_on"] = OS.get_environment("TAP_HINTS") == "1"
			for kv in OS.get_environment("TAP_COINS").split(",", false):
				d["coins"] = int(kv)
			txt = JSON.stringify(d)
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(txt)
		out.close()

func _metas() -> void:
	for pair in OS.get_environment("TAP_META").split(",", false):
		root.set_meta(pair.get_slice("=", 0), int(pair.get_slice("=", 1)))

func _reload() -> void:
	_write_save()
	_metas()
	change_scene_to_file(_scene)
	_f = 0
	_state = "settle"

# every button a finger could reach right now: visible, enabled, its middle on the screen
func _targets() -> Array:
	var out: Array = []
	var vp := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	var walk: Array = [current_scene]
	while not walk.is_empty():
		var n: Node = walk.pop_front()
		for ch in n.get_children():
			walk.append(ch)
		if n is BaseDeck:
			var d: BaseDeck = n
			for k in d.pods.size():
				out.append({"node": d, "pos": d.global_position + d._pod(k), "name": "pod %d" % (k + 1), "sig": "pod_tapped", "size": Vector2(80, 80)})
			continue
		if not (n is BaseButton):
			continue
		var b: BaseButton = n
		if not b.is_visible_in_tree() or b.disabled or b.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		var r := b.get_global_rect()
		var c := r.get_center()
		if not vp.grow(-4).has_point(c) or r.size.x < 2 or r.size.y < 2:
			continue
		var nm := String(b.name)
		if b is Button and (b as Button).text != "":
			nm = (b as Button).text.replace("\n", " ")
		elif b.tooltip_text != "":
			nm = b.tooltip_text
		else:   # a button built from pieces: the words of its first labels
			var words: Array = []
			for l in b.find_children("*", "Label", true, false):
				if (l as Label).text != "" and words.size() < 3:
					words.append((l as Label).text)
			if not words.is_empty():
				nm = " / ".join(words)
		var at := c
		if OS.get_environment("TAP_AT") == "edge":   # a finger that lands 3 px ABOVE a low button (under 44 px tall)
			if r.size.y >= 44.0:
				continue
			at = Vector2(c.x, r.position.y - 3.0)
		out.append({"node": b, "pos": at, "name": "%s %dx%d @%d,%d" % [nm, int(r.size.x), int(r.size.y), int(c.x), int(c.y)], "sig": "pressed", "size": r.size})
	return out

func _touch(pos: Vector2, down: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = 0
	ev.position = pos
	ev.pressed = down
	Input.parse_input_event(ev)

func _drag(from: Vector2, to: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = 0
	ev.position = to
	ev.relative = to - from
	ev.velocity = (to - from) * 30.0
	Input.parse_input_event(ev)

func _dz() -> void:
	var v := OS.get_environment("TAP_DZ")
	if v == "":
		return
	var walk: Array = [root]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		if n is KineticScroll:   # (phase 3: lists have no dead zone of their own; Gesture.SLOP decides for all)
			print("TAP_DZ: KineticScroll uses Gesture.SLOP (%d u); %s not changed" % [int(Gesture.SLOP), n.name])
		for ch in n.get_children():
			walk.append(ch)

func _pick(ts: Array, key: String) -> int:
	if key.is_valid_int():
		return int(key)
	for k in ts.size():
		if String(ts[k].name).findn(key) >= 0:
			return k
	return -1

func _arm(t: Dictionary) -> void:
	_target = t
	_got = false
	var node: Object = t.node
	if String(t.sig) == "pod_tapped":
		node.connect("pod_tapped", func(_k): _got = true, CONNECT_ONE_SHOT)
	else:
		node.connect("pressed", func(): _got = true, CONNECT_ONE_SHOT)

# the tap itself, spread over frames: down at 0, slide at 2 and 3, up at 5
func _tap_step(k: int) -> bool:
	var p: Vector2 = _target.pos
	var half := Vector2(_slide, _slide).normalized() * _slide * 0.5 if _slide > 0.0 else Vector2.ZERO
	match k:
		0: _touch(p, true)
		2:
			if _slide > 0.0: _drag(p, p + half)
		3:
			if _slide > 0.0: _drag(p + half, p + half * 2.0)
		5: _touch(p + half * 2.0, false)
		8: return true
	return false

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_f += 1
	match _mode:
		"count": return _count()
		"open": return _open()
		"seq": return _seq()
	return true

func _count() -> bool:
	if _state == "settle" and _f >= int(_env("TAP_SETTLE", "45")):
		_dz()
		var ts := _targets()
		if _i < 0:
			_n = ts.size()
			for t in ts:
				_names.append(String(t.name))
			if OS.get_environment("TAP_LIST") == "1":
				for k in ts.size():
					print("%2d  %s" % [k, ts[k].name])
				return true
			_i = 0
		if _i >= _n or _i >= ts.size():
			return _report()
		_arm(ts[_i])
		_state = "tap"
		_f = 0
	elif _state == "tap":
		if _tap_step(_f - 1):
			if _got:
				_hit += 1
			else:
				_miss.append(String(_target.name))
			_i += 1
			if _i >= _n:
				return _report()
			_state = "cool"
			_f = 0
	elif _state == "cool":
		# a tap that landed on Back (or a tab that leaves) starts a change of screen: let it finish first
		if _f > 14 and not bool(root.get_node("Flow").get("busy")):
			_reload()
	return false

func _report() -> bool:
	print("TAPS %s slide %d px dz %s: %d of %d landed" % [_scene + " " + OS.get_environment("TAP_META"), int(_slide), _env("TAP_DZ", "game"), _hit, _n])
	for m in _miss:
		print("   MISSED  ", m)
	var small := 0
	for nm in _names:
		var dims := String(nm).get_slice(" @", 0).get_slice(" ", String(nm).get_slice(" @", 0).get_slice_count(" ") - 1)
		if dims.find("x") > 0 and (int(dims.get_slice("x", 0)) < 44 or int(dims.get_slice("x", 1)) < 44):
			small += 1
			print("   SMALL   ", nm)
	print("   %d targets under 44 px" % small)
	return true

# a tap right after the page arrives: the page is asked for through Flow from a blank scene
var _went := false
var _arrived := -1
func _open() -> bool:
	if not _went and _f >= 20:
		_went = true
		root.get_node("Flow").call("go", _scene)
		return false
	if _went and _arrived < 0 and current_scene.scene_file_path == _scene:
		_arrived = _f
	if _arrived >= 0 and _state != "tap" and _f - _arrived >= int(_env("TAP_AFTER", "2")):
		var ts := _targets()
		var k := _pick(ts, _env("TAP_PICK", "0"))
		if k < 0 or k >= ts.size():
			print("OPEN: no target ", _env("TAP_PICK", "0"))
			return true
		_arm(ts[k])
		_state = "tap"
		_f = 0
		_slide = 0.0 if OS.get_environment("TAP_SLIDE") == "" else _slide
	elif _state == "tap":
		if _tap_step(_f - 1):
			print("OPEN %s tap on '%s' %s frames after arriving: %s" % [_scene, _target.name, _env("TAP_AFTER", "2"), "LANDED" if _got else "LOST"])
			return true
	return false

# TAP_PICK="pod 2;Repair;LEVEL UP": one tap after the other, the first at frame 40, the next TAP_GAP
# (30) frames after the one before; each line says the movie frame the finger went down on
var _total := 0
func _seq() -> bool:
	_total += 1
	var picks := _env("TAP_PICK", "0").split(";")
	if _state == "settle" and _seq_done < picks.size() and _f == (40 if _seq_done == 0 else int(_env("TAP_GAP", "30"))):
		_dz()
		var ts := _targets()
		var k := _pick(ts, picks[_seq_done])
		_seq_done += 1
		if k < 0 or k >= ts.size():
			print("SEQ: no target '%s' among:" % picks[_seq_done - 1])
			for t in ts:
				print("SEQ      ", t.name)
			_f = 0
			return false
		_arm(ts[k])
		print("SEQ frame %d: tap %d on %s" % [_total, _seq_done, ts[k].name])
		_state = "tap"; _f = 0
	elif _state == "tap":
		if _tap_step(_f - 1):
			print("SEQ tap ", "landed" if _got else "LOST")
			_state = "settle"; _f = 0
	return false
