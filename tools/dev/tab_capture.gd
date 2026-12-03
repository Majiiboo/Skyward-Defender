extends SceneTree
# TABS MID-SLIDE, IN PICTURES (MOTION-STANDARD.md phase 2: "capture every page's tabs mid-slide and look at them").
# Opens each page that has tab strips, taps its tabs with real synthetic touches (and swipes the pages sideways on the
# pages that have a TabPager), and saves a strip of frames per tap: before the tap, then 1, 2, 4, 7, 11 and 30 frames
# after it (left to right). Works on any build (it only looks for buttons with meta "tab_name" and rows with meta
# "sub_tabs"), so the same script pictures the old tabs for a before / after.
# Needs a window and an override.cfg with its own save folder (480 x 960, see motion_probe.gd):
#   TC_OUT=captures_review/motion2 TC_ONLY=gear,store godot --path . --script res://tools/dev/tab_capture.gd
# Env: TC_OUT (folder, default captures_review/tabs), TC_ONLY (gear,store,quests,settings,research,star,forge),
# TC_SAVE (default tools/dev/save_rich.json).

const AT := [0, 1, 2, 4, 7, 11, 30]
const SCALE := 0.5

var _out := "captures_review/tabs"
var _only: PackedStringArray = []
var _hub: Node = null
var _shots := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("tab_capture.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var sv := OS.get_environment("TC_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if typeof(d) == TYPE_DICTIONARY:
		(d as Dictionary)["hints_on"] = false
		(d as Dictionary)["sound_on"] = false
		(d as Dictionary)["music_on"] = false
		var o := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		o.store_string(JSON.stringify(d))
		o.close()
	if OS.get_environment("TC_OUT") != "":
		_out = OS.get_environment("TC_OUT")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	_only = OS.get_environment("TC_ONLY").split(",", false)
	Input.emulate_mouse_from_touch = true
	_run.call_deferred()

func _want(k: String) -> bool:
	return _only.is_empty() or _only.has(k)

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _scr(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = _scr(p)
	e.pressed = down
	Input.parse_input_event(e)

func _drag(p: Vector2, rel: Vector2) -> void:
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = _scr(p)
	m.relative = root.get_final_transform().basis_xform(rel)
	Input.parse_input_event(m)

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	await _wait(120)
	_hub = current_scene
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome", "MenuDrop"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		await process_frame

func _view() -> Node:
	var v: Variant = _hub.get("_current_view") if _hub != null and is_instance_valid(_hub) else null
	return v as Node if v != null and is_instance_valid(v) else null

func _scene(path: String) -> void:
	change_scene_to_file(path)
	await _wait(90)

# the frames of one tap (or one swipe) as a strip
func _strip(name: String, act: Callable) -> void:
	var frames: Array[Image] = []
	await RenderingServer.frame_post_draw
	frames.append(root.get_texture().get_image())
	await act.call()
	var t := 0
	for at in AT.slice(1):
		while t < int(at):
			await RenderingServer.frame_post_draw
			t += 1
		frames.append(root.get_texture().get_image())
	var w := int(frames[0].get_width() * SCALE)
	var h := int(frames[0].get_height() * SCALE)
	var out := Image.create(w * frames.size(), h, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		var im: Image = frames[i]
		im.convert(Image.FORMAT_RGBA8)
		im.resize(w, h, Image.INTERPOLATE_BILINEAR)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(w * i, 0))
	_shots += 1
	var path := "res://%s/%02d_%s.png" % [_out, _shots, name]
	out.save_png(ProjectSettings.globalize_path(path))
	print("saved ", path)
	await _wait(20)

func _tap_at(p: Vector2) -> void:
	await process_frame
	_touch(p, true)
	await process_frame
	await process_frame
	_touch(p, false)

func _swipe(from: Vector2, dx: float) -> void:
	_touch(from, true)
	var p := from
	for i in 8:
		await process_frame
		p += Vector2(dx / 8.0, 0)
		_drag(p, Vector2(dx / 8.0, 0))
	await process_frame
	_touch(p, false)

# the main tabs (buttons with meta "tab_name") and the sub-tab rows of the page on show
func _main_tabs(page: Node) -> Array:
	var out: Array = []
	for n in page.find_children("*", "Button", true, false):
		var b := n as Button
		if b.has_meta("tab_name") and b.is_visible_in_tree() and not (b.get_parent() != null and b.get_parent().has_meta("sub_tabs")):
			out.append(b)
	return out

func _sub_row(page: Node) -> Node:
	for n in page.find_children("*", "HBoxContainer", true, false):
		if n.has_meta("sub_tabs") and (n as Control).is_visible_in_tree() and n.get_child_count() > 1:
			return n
	return null

func _tap_tabs(tag: String, page_get: Callable, max_n: int = 4) -> void:
	var page: Node = page_get.call()
	if page == null:
		return
	var tabs := _main_tabs(page)
	var order: Array = []
	for i in range(1, mini(tabs.size(), max_n)):
		order.append(i)
	if tabs.size() > 2:
		order.append(0)   # back two (or more) at once: the staged slide
	for i in order:
		page = page_get.call()
		if page == null:
			return
		tabs = _main_tabs(page)
		if i >= tabs.size():
			continue
		var b: Button = tabs[i]
		var nm := String(b.get_meta("tab_name"))
		if nm == "Forge":
			continue
		var c := b.get_global_rect().get_center()
		await _strip("%s_tab_%s" % [tag, nm.to_lower()], func() -> void: await _tap_at(c))

func _tap_sub(tag: String, page_get: Callable) -> void:
	var page: Node = page_get.call()
	if page == null:
		return
	var row := _sub_row(page)
	if row == null:
		return
	var b := row.get_child(1) as Control
	var c := b.get_global_rect().get_center()
	await _strip("%s_sub_2" % tag, func() -> void: await _tap_at(c))

func _swipe_pages(tag: String, page_get: Callable, y_frac: float = 0.55) -> void:
	var page := page_get.call() as Control
	if page == null:
		return
	var from := Vector2(360, page.get_viewport_rect().size.y * y_frac)
	await _strip("%s_swipe_left" % tag, func() -> void: await _swipe(from, -200.0))
	await _strip("%s_swipe_back" % tag, func() -> void: await _swipe(Vector2(120, from.y), 200.0))

# the other phase 2 families on Home (TC_ONLY=dialog): the menu drop-down opening and closing, a confirm, two
# toasts (the second pushes the first away), a press held on a big button
func _dialogs() -> void:
	await _home()
	await _strip("drop_open", func() -> void: _hub.call("_menu_popup"))
	await _strip("drop_close", func() -> void: _hub.call("_menu_popup"))
	await _strip("confirm_open", func() -> void: UIKit.confirm(_hub as Control, "Buy the pack?", "300 crystals", "Buy"))
	var c := _hub.get_node_or_null("KitConfirm") as Control
	if c != null:
		await _strip("confirm_close", func() -> void: UIKit.dialog_close(c))
	await _strip("toast_in", func() -> void: UIKit.toast(_hub as Control, "First toast", UIKit.ic("ic_coin", "ui_coin"), UIKit.GOLD))
	await _strip("toast_push", func() -> void: UIKit.toast(_hub as Control, "Second toast pushes it away"))
	var best: Button = null
	for n in _hub.find_children("*", "Button", true, false):
		var b := n as Button
		if b.is_visible_in_tree() and b.has_meta("press_fx") and not String(b.name).begins_with("Nav") and (best == null or b.size.x * b.size.y > best.size.x * best.size.y) and b.get_global_rect().position.y > 120.0:
			best = b
	if best != null:
		var at := best.get_global_rect().get_center()
		await _strip("press_hold", func() -> void:
			await process_frame
			_touch(at, true))
		await _strip("press_release", func() -> void:
			await process_frame
			_touch(at + Vector2(0, -300), false))

func _run() -> void:
	if _want("dialog"):
		await _dialogs()
		if _only.size() == 1:
			print("TAB CAPTURE DONE (%d strips)" % _shots)
			quit(0)
			return
	for tab in ["NavGear", "NavStore", "NavQuests"]:
		var key: String = {"NavGear": "gear", "NavStore": "store", "NavQuests": "quests"}[tab]
		if not _want(key):
			continue
		await _home()
		_hub.call("_on_nav_tap", tab, String((_hub.get("NAV_PATHS") as Dictionary).get(tab, "")))
		await _wait(90)
		await _tap_tabs(key, _view)
		await _swipe_pages(key, _view)
		if key == "gear":   # the Base page's own sub-tabs
			var v := _view()
			var tabs := _main_tabs(v) if v != null else []
			if tabs.size() > 1:
				var c := (tabs[1] as Button).get_global_rect().get_center()
				await _tap_at(c)
				await _wait(40)
				await _tap_sub("gear_base", _view)
		else:
			await _tap_sub(key, _view)
	for pair in [["settings", "res://settings.tscn"], ["research", "res://research_page.tscn"], ["star", "res://star_chart.tscn"], ["forge", "res://forge.tscn"]]:
		if not _want(String(pair[0])) or not ResourceLoader.exists(String(pair[1])):
			continue
		await _scene(String(pair[1]))
		var get_cur := func() -> Node: return current_scene
		var row := _sub_row(current_scene)
		if row != null:
			for j in range(1, mini(row.get_child_count(), 4)):
				row = _sub_row(current_scene)
				if row == null:
					break
				var c := (row.get_child(j) as Control).get_global_rect().get_center()
				await _strip("%s_sub_%d" % [pair[0], j], func() -> void: await _tap_at(c))
		if pair[0] == "settings":
			await _swipe_pages("settings", get_cur)
	print("TAB CAPTURE DONE (%d strips)" % _shots)
	quit(0)
