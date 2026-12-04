extends SceneTree
# drawerfix probe (2026-12-03): taps a Base pod on the Heroes > Base > Loadout page the way a PHONE sends a tap (the
# mouse press Godot makes from the touch, then the touch itself; then both lifts), and says whether the "choose a
# building" drawer is still there after the lift. PROBE_HOLD=1: the finger stays down 0.5 s first. PROBE_BEFORE=1:
# the sheet is told no finger was down (the old behaviour). PROBE_WAIT=n: n more frames before it quits (pictures with
# --write-movie, in a window).
# Needs override.cfg (its own save folder) and PROBE_SAVE (a save json copied over the test save).
#   godot --headless --path . --script res://tools/dev/sheet_tap_probe.gd

var _base: Node = null

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("sheet_tap_probe: no override.cfg, refused")
		quit(1)
		return
	var sv := OS.get_environment("PROBE_SAVE")
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(f.get_as_text())
		out.close()
	root.set_meta("gear_page", 1)
	change_scene_to_file("res://gear.tscn")
	_run.call_deferred()

func _ev(p: Vector2, down: bool, mouse: bool) -> InputEvent:
	if mouse:
		var m := InputEventMouseButton.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.button_index = MOUSE_BUTTON_LEFT
		m.pressed = down
		m.position = p
		m.global_position = p
		return m
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = down
	t.position = p
	return t

func _find(n: Node, cls: String) -> Node:
	if n.get_script() != null and (n.get_script() as Script).get_global_name() == cls:
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r != null:
			return r
	return null

func _sheets() -> Array:
	var out: Array = []
	for n in root.find_children("*", "SheetDrag", true, false):
		var d := n as SheetDrag
		if d != null and is_instance_valid(d.layer) and not d.layer.has_meta("closing") and not d.layer.is_queued_for_deletion():
			out.append(d)
	return out

func _run() -> void:
	for i in 12:
		await process_frame
	var deck := _find(root, "BaseDeck") as BaseDeck
	if deck == null:
		print("PROBE: no BaseDeck found")
		quit(1)
		return
	var hold := OS.get_environment("PROBE_HOLD") == "1"
	for pod in [1, 1]:   # (a first tap picks the pod; a second opens its drawer when it is not empty)
		var p: Vector2 = deck.pod_screen(pod)
		SheetDrag.test_finger = 0 if OS.get_environment("PROBE_BEFORE") == "1" else 1   # (0: as before the fix)
		root.push_input(_ev(p, true, true), true)
		SheetDrag.test_finger = -1
		root.push_input(_ev(p, true, false), true)
		if hold:
			await create_timer(0.5).timeout
		var during := _sheets().size()
		root.push_input(_ev(p, false, true), true)
		root.push_input(_ev(p, false, false), true)
		await process_frame
		await process_frame
		print("PROBE pod %d tap: drawers while down %d, after the lift %d" % [pod + 1, during, _sheets().size()])
		if _sheets().size() > 0:
			break
	for k in int(OS.get_environment("PROBE_WAIT")):   # (with --write-movie: frames of what is left on screen)
		await process_frame
	quit()
