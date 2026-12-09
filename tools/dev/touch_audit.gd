extends SceneTree
# TOUCH AUDIT (8 Dec, DESIGN-DECISIONS.md section 0 row 4: touch targets verified in real Android dp; REVIEW-fuelcap.md).
# Opens Home, every bottom-bar page and each of its tabs and sub-tabs, and every full page (Campaign, Settings, Lab,
# Season, Star Chart, Forge, Patrol, Recruit Beacon, the six mode pages, the Expedition board), and lists every
# visible control a finger can press (a button, a slider, a text field, anything that reads its own touches) whose
# TOUCH AREA is smaller than MIN x MIN game units. The touch area is the control's rectangle on screen, or the larger
# one TouchPad gives it (touch_pad.gd). 50 units ~ 48 dp on Rudy's S25 Ultra (1 unit ~ 0.96 dp there); on another
# phone 1 unit ~ screen width in dp / 480, so 50 units stays at least 48 dp on every phone at least 460 dp wide.
# Needs an override.cfg with its own save folder (the rich test save is written into it), a window not required:
#   sed 's/skybound_sim/skybound_sim_touch/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\n' >> override.cfg
#   godot --headless --path . --script res://tools/dev/touch_audit.gd     (rm override.cfg after)
# Env: TA_SAVE (default tools/dev/save_rich.json), TA_MIN (default 50), TA_ONLY (page keys, comma separated).
# Prints one "SMALL" line a control (page, size, kind, its words, where it sits) and "TOUCH AUDIT: n small" at the end.

var MIN := 50.0
var _hub: Node = null
var _only: PackedStringArray = []
var _seen := {}          # page|path|size -> true (one line a control, however many tabs show it)
var _small: Array = []   # [page, w, h, kind, words, path]
var _pages_done: Array = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("touch_audit.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	if OS.get_environment("TA_MIN").is_valid_float():
		MIN = float(OS.get_environment("TA_MIN"))
	_only = OS.get_environment("TA_ONLY").split(",", false)
	var sv := OS.get_environment("TA_SAVE")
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
	_run.call_deferred()

func _want(k: String) -> bool:
	return _only.is_empty() or _only.has(k)

func _wait(n: int) -> void:
	for i in n:
		await process_frame

# ---------------------------------------------------------------- what counts

# a control a finger can press: buttons (all kinds), sliders, text fields, and any control that reads its own touches
# (a script with _gui_input, or something connected to its gui_input signal), unless it lets touches through
static func pressable(c: Control) -> bool:
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	if c is BaseButton or c is Slider or c is LineEdit or c is SpinBox:
		return true
	if c is ScrollContainer or c is KineticScroll or c is ScrollBar:
		return false
	if not c.get_signal_connection_list("gui_input").is_empty():
		return true
	var s: Script = c.get_script()
	while s != null:
		if s.get_script_method_list().any(func(m: Dictionary) -> bool: return String(m.name) == "_gui_input"):
			return true
		s = s.get_base_script()
	return false

# the touch area in screen units: the control's rect, or, for a control with its own hit test (TapButton, TouchPad,
# any script with _has_point), what that test really accepts: walked out from the centre a unit at a time along the
# middle row and the middle column (so a neighbour that keeps its own edge shortens it, as on the phone)
static func touch_rect(c: Control) -> Rect2:
	var r := c.get_global_rect()
	if c.get_script() == null or not c.has_method("_has_point"):
		return r
	var s := c.size
	var mid := s * 0.5
	var sc := c.get_global_transform().get_scale().abs()
	var ext := [0.0, 0.0, 0.0, 0.0]   # left, up, right, down past the edge (local units)
	var dirs := [Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)]
	for i in 4:
		var d: Vector2 = dirs[i]
		var edge := absf(d.x) * mid.x + absf(d.y) * mid.y
		var k := 0.0
		while k < 40.0 and bool(c.call("_has_point", mid + d * (edge + k + 0.5))):
			k += 1.0
		ext[i] = k
	return r.grow_individual(float(ext[0]) * sc.x, float(ext[1]) * sc.y, float(ext[2]) * sc.x, float(ext[3]) * sc.y)

static func words(c: Control) -> String:
	if c is Button and String((c as Button).text).strip_edges() != "":
		return String((c as Button).text).replace("\n", " / ").left(28)
	if c.tooltip_text != "":
		return c.tooltip_text.left(28)
	for n in c.find_children("*", "Label", true, false):
		if (n as Label).is_visible_in_tree() and String((n as Label).text).strip_edges() != "":
			return String((n as Label).text).replace("\n", " / ").left(28)
	if c is TextureButton and (c as TextureButton).texture_normal != null:
		return "pic " + (c as TextureButton).texture_normal.resource_path.get_file()
	if c is Button and (c as Button).icon != null:
		return "icon " + (c as Button).icon.resource_path.get_file()
	return ""

func _reachable(c: Control, vp: Rect2) -> bool:
	var r := c.get_global_rect()
	if r.size.x < 1.0 or r.size.y < 1.0:
		return false
	if r.end.x <= vp.position.x + 1.0 or r.position.x >= vp.end.x - 1.0:
		return false   # a pager page to the side, or something parked off screen
	if r.end.y > vp.position.y and r.position.y < vp.end.y:
		return true
	# below / above the screen: it counts only inside a list that scrolls on screen (the finger brings it up)
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer or p is KineticScroll:
			var pr := (p as Control).get_global_rect()
			return pr.end.y > vp.position.y and pr.position.y < vp.end.y and r.end.x > pr.position.x and r.position.x < pr.end.x
		p = p.get_parent()
	return false

func audit(page: String, from: Variant) -> int:
	if from == null or not is_instance_valid(from):
		return 0
	var vp := root.get_visible_rect()
	var n := 0
	for x in (from as Node).find_children("*", "Control", true, false):
		var c := x as Control
		if not c.is_visible_in_tree() or not pressable(c) or not _reachable(c, vp):
			continue
		var tr := touch_rect(c)
		if tr.size.x >= MIN - 0.01 and tr.size.y >= MIN - 0.01:
			continue
		var path := String((from as Node).get_path_to(c))
		var key := "%s|%s|%dx%d" % [page.get_slice(">", 0).strip_edges(), _shape(path), int(tr.size.x), int(tr.size.y)]
		if _seen.has(key):
			continue
		_seen[key] = true
		n += 1
		var sn := _script_tag(c)
		var kind := c.get_class() + sn + (" (off)" if c is BaseButton and (c as BaseButton).disabled else "")
		_small.append([page, int(round(tr.size.x)), int(round(tr.size.y)), kind, words(c), path])
		var gr := c.get_global_rect()
		print("SMALL %-30s %3dx%-3d (looks %dx%d) %-18s %-30s %s" % [page, int(round(tr.size.x)), int(round(tr.size.y)), int(round(gr.size.x)), int(round(gr.size.y)), kind, words(c), path.right(90)])
	print("AUDITED %s: %d new small" % [page, n])
	_pages_done.append(page)
	return n

static func _script_tag(c: Control) -> String:
	var s := c.get_script() as Script
	if s == null:
		return ""
	var g := String(s.get_global_name())
	return "+" + (g if g != "" else s.resource_path.get_file())

# a node path without the @Control@123 numbers, so the same control on two tabs is one line
static func _shape(path: String) -> String:
	var out := PackedStringArray()
	for part in path.split("/"):
		out.append(part.get_slice("@", 1) if part.begins_with("@") else part)
	return "/".join(out)

# ---------------------------------------------------------------- walking the pages

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	await _wait(120)
	_hub = current_scene
	await _close_pops(_hub)

func _close_pops(at: Node) -> void:
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome", "MenuDrop"]:
			var pop := at.get_node_or_null(nm) if at != null and is_instance_valid(at) else null
			if pop != null:
				pop.free()
		await process_frame

func _view() -> Node:
	var v: Variant = _hub.get("_current_view") if _hub != null and is_instance_valid(_hub) else null
	return v as Node if v != null and is_instance_valid(v) else null

func _tab_names(page: Variant, sub: bool) -> Array:
	var out: Array = []
	if page == null or not is_instance_valid(page):
		return out
	for n in (page as Node).find_children("*", "Button", true, false):
		var b := n as Button
		var in_sub := b.get_parent() != null and b.get_parent().has_meta("sub_tabs")
		if b.has_meta("tab_name") and b.is_visible_in_tree() and in_sub == sub:
			out.append(String(b.get_meta("tab_name")))
	return out

func _sub_rows(page: Node) -> Array:
	var out: Array = []
	for n in page.find_children("*", "HBoxContainer", true, false):
		if n.has_meta("sub_tabs") and (n as Control).is_visible_in_tree() and n.get_child_count() > 1:
			out.append(n)
	return out

func _press_tab(page: Variant, nm: String, sub: bool) -> bool:
	if page == null or not is_instance_valid(page):
		return false
	for n in (page as Node).find_children("*", "Button", true, false):
		var b := n as Button
		var in_sub := b.get_parent() != null and b.get_parent().has_meta("sub_tabs")
		if is_instance_valid(b) and b.has_meta("tab_name") and String(b.get_meta("tab_name")) == nm and b.is_visible_in_tree() and in_sub == sub:
			b.pressed.emit()
			return true
	return false

# the page as it opens, then each main tab, and inside each tab each child of its sub-tab rows
func _walk(key: String, get_page: Callable) -> void:
	await audit(key, get_page.call())
	var names := _tab_names(get_page.call(), false)
	await _walk_subs(key, get_page)
	for nm in names:
		if not _press_tab(get_page.call(), String(nm), false):
			continue
		await _wait(45)
		await audit("%s > %s" % [key, nm], get_page.call())
		await _walk_subs("%s > %s" % [key, nm], get_page)

func _walk_subs(key: String, get_page: Callable) -> void:
	var pv: Variant = get_page.call()
	if pv == null or not is_instance_valid(pv):
		return
	var page := pv as Node
	if page == null:
		return
	var names: Array = []
	for row in _sub_rows(page):
		for ch in (row as Node).get_children():
			if ch is Button and (ch as Button).is_visible_in_tree():
				names.append(ch.get_path())
	for p in names:
		var b := root.get_node_or_null(p) as Button
		if b == null or not b.is_visible_in_tree():
			continue
		var nm := String(b.get_meta("tab_name")) if b.has_meta("tab_name") else (b.text if b.text != "" else String(b.name))
		b.pressed.emit()
		await _wait(40)
		await audit("%s > %s" % [key, nm], get_page.call())

func _run() -> void:
	if _want("home"):
		await _home()
		await audit("Home", _hub)
	for tab in ["NavGear", "NavStore", "NavQuests", "NavModes"]:
		var key: String = {"NavGear": "Heroes", "NavStore": "Store", "NavQuests": "Quests", "NavModes": "Modes"}[tab]
		if not _want(key.to_lower()):
			continue
		await _home()
		_hub.call("_on_nav_tap", tab, String((_hub.get("NAV_PATHS") as Dictionary).get(tab, "")))
		await _wait(90)
		await _walk(key, _view)
		if key == "Modes":
			for id in ["mission", "trials", "horde", "ranks", "event", "bossrush"]:
				await _home()
				_hub.call("_on_nav_tap", tab, String((_hub.get("NAV_PATHS") as Dictionary).get(tab, "")))
				await _wait(60)
				var mv := _view()
				if mv != null and mv.has_method("_dbg_page"):
					mv.call("_dbg_page", id)
					await _wait(60)
					await audit("Mode page %s" % id, current_scene)
	var get_cur := func() -> Node: return current_scene
	for pair in [["campaign", "res://stage_map.tscn"], ["settings", "res://settings.tscn"], ["research", "res://research_page.tscn"],
			["season", "res://season_page.tscn"], ["star", "res://star_chart.tscn"], ["forge", "res://forge.tscn"],
			["patrol", "res://patrol_page.tscn"], ["beacon", "res://beacon_page.tscn"], ["expedition", "res://run_map.tscn"],
			["trophy", "res://trophy_wall.tscn"]]:
		if not _want(String(pair[0])) or not ResourceLoader.exists(String(pair[1])):
			continue
		change_scene_to_file(String(pair[1]))
		await _wait(100)
		await _close_pops(current_scene)
		await _walk(String(pair[0]).capitalize(), get_cur)
	var by_page := {}
	for s in _small:
		var pg := String(s[0]).get_slice(">", 0).strip_edges()
		by_page[pg] = int(by_page.get(pg, 0)) + 1
	for pg in by_page:
		print("PAGE %-16s %d small" % [pg, int(by_page[pg])])
	print("TOUCH AUDIT: %d small (under %d x %d) on %d screens" % [_small.size(), int(MIN), int(MIN), _pages_done.size()])
	quit(0)
