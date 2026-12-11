extends SceneTree
# MENU PROBE (2026-12-01, Rudy on dev408: "the menus were very janky and stuttery").
# Opens Home in a real window, then goes through every bottom tab and every full page the way a player does,
# and records how long each frame took while it moves. Prints, per change: the worst frame, frames over 25 ms
# (a visible hitch at 60 a second) and how long building the page itself took.
# Needs a window and an override.cfg with its own save folder:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_menu"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\n' > override.cfg
#   godot --path . --script res://tools/dev/menu_probe.gd
# Env: MP_SAVE (a save json to start from, default tools/dev/save_rich.json), MP_ROUNDS (default 2: the
# second round shows the cost once pictures are cached), MP_ONLY=std (only the standard pages and the pop-ups) or
# MP_ONLY=pages (only the full pages through Flow: quick to repeat for an A/B).
# (w1_motion, 10 Dec) THE STANDARD PAGES ARE CHECKED AGAIN (AUDIT-au_motion.md finding 14): Home's FIGHT button must
# squeeze on a press, every tab of the Heroes strips must move its pill, and each pop-up family (drawer, dialog,
# reward card, unlock moment, toast) is timed opening and closing. A row that finds nothing to measure prints
# "PROBE STALE" and the run ends with exit code 2, so a page makeover can no longer pass unseen.

const TABS := ["NavGear", "NavStore", "NavModes", "NavQuests", "NavBattle"]
const PAGES := ["res://stage_map.tscn", "res://settings.tscn", "res://research_page.tscn", "res://season_page.tscn"]
const WATCH := 75   # frames watched after each change

var _hub: Node = null
var _log: Array = []      # [label, worst ms, hitches, build ms]
var _frames: Array = []
var _last := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("menu_probe.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv := OS.get_environment("MP_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			d["hints_on"] = false
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()
	_run.call_deferred()

func _touch() -> void:
	var pi := root.get_node_or_null("PerfIdle")
	if pi != null:
		pi.call("_input", InputEventMouseMotion.new())
	var mot := root.get_node_or_null("Motion")   # (w1_motion: PerfIdle is folded into Motion; the screen must not park mid-watch)
	if mot != null:
		mot.set("_touch_t", mot.get("_now"))

func _tick() -> void:
	_touch()
	var now := Time.get_ticks_usec()
	_frames.append(float(now - _last) / 1000.0)
	_last = now

func _watch(label: String, build_ms: float, frames: int = WATCH) -> void:
	_frames.clear()
	_last = Time.get_ticks_usec()
	for i in frames:
		await process_frame
		_tick()
	var worst := 0.0
	var hitches := 0
	for ms in _frames:
		worst = maxf(worst, ms)
		if ms > 25.0:
			hitches += 1
	_log.append([label, worst, hitches, build_ms])
	var slow := []
	for i in _frames.size():
		if _frames[i] > 25.0:
			slow.append("f%d:%d" % [i, int(_frames[i])])
	print("%-30s worst %6.1f  >25ms: %2d  %s  cap %d  %s" % [label, worst, hitches, ("" if build_ms < 0 else "build %.1f" % build_ms), Engine.max_fps, " ".join(slow)])

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	for i in 90:
		await process_frame
	_hub = current_scene
	# close anything Home opened on arrival (What's New, gifts)
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

func _run() -> void:
	if OS.get_environment("MP_SUBTABS") == "1":
		await _subtabs()
		quit(0)
		return
	if OS.get_environment("MP_TAPS") == "1":
		await _taps()
		return
	if OS.get_environment("MP_ALONE") == "1":
		await _alone()
		return
	await _home()
	var rounds := int(OS.get_environment("MP_ROUNDS")) if OS.get_environment("MP_ROUNDS") != "" else 2
	if OS.get_environment("MP_ONLY") == "std":
		rounds = 0
	await _watch("Home, standing still", -1)
	if OS.get_environment("MP_ONLY") != "pages":
		await _std()
		await _popups()
	if OS.get_environment("MP_ONLY") == "std":
		print("MENU PROBE DONE" if _stale == 0 else "MENU PROBE DONE, %d STALE ROW(S)" % _stale)
		quit(0 if _stale == 0 else 2)
		return
	for r in rounds:
		print("--- round %d: bottom tabs" % (r + 1))
		for tab in (TABS if OS.get_environment("MP_ONLY") != "pages" else []):
			var path: String = _hub.get("NAV_PATHS").get(tab, "")
			_hub.call("_on_nav_tap", tab, path)
			await _watch("tab %s" % tab, -1)
		print("--- round %d: full pages (through Flow)" % (r + 1))
		for p in PAGES:
			var t0 := Time.get_ticks_usec()
			var flow := root.get_node("Flow")
			flow.call("go", p)
			await _watch("open %s" % p.get_file(), float(Time.get_ticks_usec() - t0) / 1000.0)
			# (w1_motion: a page still being read from disk when its watch ends is waited for. The next "go" used to be
			# swallowed by a busy Flow, and the probe then stood on the wrong scene and never finished.)
			for i in 1200:
				if not bool(flow.get("busy")):
					break
				await process_frame
			flow.call("go", "res://hub.tscn")
			await _watch("back to Home", -1)
			for i in 1200:
				if not bool(flow.get("busy")) and current_scene != null and String(current_scene.scene_file_path).ends_with("hub.tscn"):
					break
				await process_frame
			_hub = current_scene
			for i in 3:
				if _hub.has_method("_hide_panels"):
					_hub.call("_hide_panels")
				await process_frame
	# what building each tab page costs on its own
	print("--- building each tab page alone (load + instantiate + first frame)")
	for tab in ["NavGear", "NavStore", "NavModes", "NavQuests"]:
		var path: String = _hub.get("NAV_PATHS")[tab]
		var t0 := Time.get_ticks_usec()
		var v: Node = load(path).instantiate()
		var t1 := Time.get_ticks_usec()
		root.add_child(v)
		var t2 := Time.get_ticks_usec()
		await process_frame
		var t3 := Time.get_ticks_usec()
		print("%-14s instantiate %6.1f   _ready %6.1f   first frame %6.1f ms" % [tab, (t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0])
		v.queue_free()
		await process_frame
	print("MENU PROBE DONE")
	quit(0)

# MP_ALONE=1: only the first-ever build of the Heroes page, split into its parts (pictures vs drawing)
func _alone() -> void:
	await _home()
	var t0 := Time.get_ticks_usec()
	var v: Node = load("res://gear.tscn").instantiate()
	var t1 := Time.get_ticks_usec()
	root.add_child(v)
	var t2 := Time.get_ticks_usec()
	await process_frame
	var t3 := Time.get_ticks_usec()
	await process_frame
	var t4 := Time.get_ticks_usec()
	print("FIRST Heroes: instantiate %.1f  _ready %.1f  frame1 %.1f  frame2 %.1f ms" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0, (t4 - t3) / 1000.0])
	quit(0)

# MP_TAPS=1: real touches (down, a 6 px slide, up) on the bottom bar, after waiting 2..60 frames since the
# last change, and whether the page then opened. Rudy 2026-12-02: "sometimes I have to click 2 or 3 times".
func _touch_at(p: Vector2) -> void:
	var d := InputEventScreenTouch.new()
	d.index = 0
	d.position = p
	d.pressed = true
	Input.parse_input_event(d)
	await process_frame
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = p + Vector2(0, 6)
	m.relative = Vector2(0, 6)
	Input.parse_input_event(m)
	await process_frame
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.position = p + Vector2(0, 6)
	u.pressed = false
	Input.parse_input_event(u)
	await process_frame

func _taps() -> void:
	Input.emulate_mouse_from_touch = true
	await _home()
	var order := ["NavGear", "NavQuests", "NavStore", "NavModes", "NavBattle", "NavGear", "NavBattle", "NavQuests", "NavGear", "NavStore"]
	for t in ["NavGear", "NavStore", "NavQuests"]:
		var bb: Control = _hub.call("_nav_btn", t)
		print(t, " rect ", bb.get_global_rect(), " final ", root.get_final_transform())
		await _who(bb.get_global_rect().get_center())
	var miss := 0
	var n := 0
	for wait in [2, 8, 20, 40]:
		for tab in order:
			for i in wait:
				await process_frame
			var btn: Control = _hub.call("_nav_btn", tab)
			await _touch_at(root.get_final_transform() * btn.get_global_rect().get_center())   # (screen pixels: the window may be scaled)
			for i in 40:
				await process_frame
			for i in 600:   # (10 Dec: the first open of a page may wait for it to be read from disk: late is not lost)
				if String(_hub.get("_current_view_name")) == tab:
					break
				await process_frame
			var now := String(_hub.get("_current_view_name"))
			n += 1
			if now != tab:
				miss += 1
				print("MISS: %s after %d frames (open: %s)" % [tab, wait, now])
	print("TAPS: %d of %d missed" % [miss, n])
	# quick taps on different tabs while pages are still changing: the last one tapped must be the one open
	var wrong := 0
	for gap in [3, 6, 12]:
		for pair in [["NavGear", "NavQuests"], ["NavStore", "NavModes"], ["NavQuests", "NavGear"], ["NavModes", "NavBattle"]]:
			await _touch_at(root.get_final_transform() * (_hub.call("_nav_btn", pair[0]) as Control).get_global_rect().get_center())
			for i in gap:
				await process_frame
			await _touch_at(root.get_final_transform() * (_hub.call("_nav_btn", pair[1]) as Control).get_global_rect().get_center())
			for i in 60:
				await process_frame
			if String(_hub.get("_current_view_name")) != pair[1]:
				wrong += 1
				print("QUICK: %s then %s %d frames later -> %s" % [pair[0], pair[1], gap, _hub.get("_current_view_name")])
	print("QUICK TAPS: %d of 12 ended on the wrong tab" % wrong)
	quit(0)

func _who(p: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = root.get_final_transform() * p
	mm.global_position = mm.position
	Input.parse_input_event(mm)
	await process_frame
	await process_frame
	var h := root.gui_get_hovered_control()
	print("UNDER %s: %s" % [p, h.get_path() if h != null else "nothing"])

# MP_SUBTABS=1: on each bottom-bar page, every tab of its top strip (UIKit.tabs: buttons with meta "tab_name")
# and of its smaller strips under it, each pressed in turn: the worst frame after each switch.
func _subtabs() -> void:
	await _home()
	for tab in ["NavGear", "NavStore", "NavQuests", "NavModes"]:
		_hub.call("_on_nav_tap", tab, String(_hub.get("NAV_PATHS")[tab]))
		for i in 900:   # (10 Dec: a page not read from disk yet is waited for on a thread, hub.gd _load_page)
			if _hub.get("_current_view") != null and String(_hub.get("_current_view_name")) == tab:
				break
			await process_frame
		for i in 40:
			await process_frame
			_touch()
		print("STATE max_fps=", Engine.max_fps, " resting=", Perf.resting, " mode=", Perf.mode, " lowproc=", OS.low_processor_usage_mode)
		var page: Node = _hub.get("_current_view")
		if page == null:
			continue
		await _watch("%s idle, before any tab" % tab, -1)
		var done := {}
		for round in 2:
			# (a tab press may rebuild the page and free every button found before it: the old loop crashed on the
			# freed ones at this line; now the names are read first and each button is found again just before its press)
			page = _hub.get("_current_view")
			if page == null or not is_instance_valid(page):
				break
			var names: Array = []
			for b in page.find_children("*", "Button", true, false):
				if (b as Button).has_meta("tab_name") and (b as Button).is_visible_in_tree():
					names.append(String((b as Button).get_meta("tab_name")))
			for nm in names:
				if done.has(String(nm) + str(round)):
					continue
				done[String(nm) + str(round)] = true
				page = _hub.get("_current_view")
				if page == null or not is_instance_valid(page):
					break
				var btn: Button = null
				for b in page.find_children("*", "Button", true, false):
					if is_instance_valid(b) and (b as Button).has_meta("tab_name") and String((b as Button).get_meta("tab_name")) == String(nm) and (b as Button).is_visible_in_tree():
						btn = b as Button
				if btn == null:
					continue
				btn.pressed.emit()
				await _watch("%s > %s" % [tab, nm], -1)

# ============================================================ THE STANDARD PAGES AND THE POP-UPS (w1_motion, 10 Dec)
var _stale := 0

func _stale_row(what: String) -> void:
	_stale += 1
	print("PROBE STALE: %s (nothing to measure: the page changed, point this row at it again)" % what)

func _find_class(from: Variant, cls: String) -> Array:
	var out: Array = []
	if not (from is Node) or not is_instance_valid(from):
		return out
	for n in (from as Node).find_children("*", "", true, false):
		var sc: Script = n.get_script()
		if sc != null and String(sc.get_global_name()) == cls and (not (n is CanvasItem) or (n as CanvasItem).is_visible_in_tree()):
			out.append(n)
	return out

# frames until `test` is true (at most `most`), with the longest frame on the way: [frames, worst ms]
func _until(test: Callable, most: int = 30) -> Array:
	var worst := 0.0
	var last := Time.get_ticks_usec()
	for i in most:
		await process_frame
		_touch()
		var now := Time.get_ticks_usec()
		worst = maxf(worst, float(now - last) / 1000.0)
		last = now
		if bool(test.call()):
			return [i + 1, worst]
	return [-1, worst]

func _strip_pos(k: int) -> float:
	var ss: Array = _find_class(_hub.get("_current_view"), "TabStrip")
	return float((ss[k] as Node).get("pos")) if k < ss.size() else -99.0

func _std() -> void:
	print("--- the standard pages: Home's FIGHT press, the Heroes strips")
	var fights := _find_class(_hub, "PlayReactor")
	if fights.is_empty():
		_stale_row("Home FIGHT press (no PlayReactor on Home)")
	else:
		var fb := fights[0] as Button
		var mot := root.get_node("Motion")
		fb.button_down.emit()   # (the squeeze only: `pressed` is not sent, no fight starts)
		var r: Array = await _until(func() -> bool: return fb.scale.x < 0.999)
		for i in 6:   # (a real tap holds the button about this long: the press look is fully down before the release)
			await process_frame
			_touch()
		fb.button_up.emit()
		var back: Array = await _until(func() -> bool: return fb.scale.x > 0.999 and not bool(mot.call("moving", fb, "scale")), 60)
		if int(r[0]) < 0:
			_stale_row("Home FIGHT press (the button did not squeeze)")
		else:
			print("%-30s squeezes after %d frame(s), at rest again %d frames after the release, worst %.1f ms  %s" % ["Home FIGHT press", int(r[0]), int(back[0]), maxf(float(r[1]), float(back[1])), "ok" if int(r[0]) <= 2 else "LATE"])
	_hub.call("_on_nav_tap", "NavGear", String(_hub.get("NAV_PATHS").get("NavGear", "")))
	for i in 900:
		if _hub.get("_current_view") != null and String(_hub.get("_current_view_name")) == "NavGear":
			break
		await process_frame
	for i in 40:
		await process_frame
		_touch()
	var strips: Array = _find_class(_hub.get("_current_view"), "TabStrip")
	if strips.is_empty():
		_stale_row("Heroes tab strips (no TabStrip on the Heroes page)")
	var moved := 0
	var seen := 0
	for k in mini(strips.size(), 2):
		# (a tab press may rebuild the page: the strip is found again by its place before each press)
		var count := int((strips[k] as Node).get("cells").size())
		for j in count:
			var now_strips: Array = _find_class(_hub.get("_current_view"), "TabStrip")
			if k >= now_strips.size():
				break
			var st: Node = now_strips[k]
			var cells: Array = st.get("cells")
			if j >= cells.size() or not (cells[j] as Button).is_visible_in_tree() or (cells[j] as Button).disabled:
				continue
			var from := float(st.get("pos"))
			if is_equal_approx(from, float(j)):
				continue
			seen += 1
			(cells[j] as Button).pressed.emit()
			var r2: Array = await _until(func() -> bool: return not is_equal_approx(_strip_pos(k), from))
			if int(r2[0]) > 0:
				moved += 1
			await _watch("Heroes strip %d tab %d (pill +%d f)" % [k, j, int(r2[0])], -1, 40)
	if seen > 0 and moved < seen:
		_stale_row("Heroes tab strips (%d tabs pressed, %d pills moved)" % [seen, moved])
	elif seen > 0:
		print("Heroes strips: %d of %d tab presses moved the pill" % [moved, seen])
	elif not strips.is_empty():
		_stale_row("Heroes tab strips (no tab could be pressed)")
	_hub.call("_on_nav_tap", "NavBattle", "")
	for i in 60:
		await process_frame
		_touch()

func _popups() -> void:
	print("--- pop-ups: open and close (the worst frame of each)")
	var host := _hub as Control
	# a drawer
	var sh: Dictionary = UIKit.sheet(host, {"title": "Probe drawer", "sub": "A drawer the probe opens.", "lines": ["One", "Two", "Three"]})
	await _watch("drawer open", -1, 40)
	var sl: Variant = sh.get("layer", null)
	if sl is Node and is_instance_valid(sl):
		UIKit.close_sheet(sl as Node)
	else:
		_stale_row("drawer (UIKit.sheet gave no layer)")
	await _watch("drawer close", -1, 40)
	# a dialog
	var card := UIKit.popup_panel()
	card.custom_minimum_size = Vector2(300, 160)
	card.add_child(UIKit.label("A dialog the probe opens.", 14, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var d: Dictionary = UIKit.dialog(host, card, {"name": "ProbeDialog"})
	await _watch("dialog open", -1, 40)
	(d["close"] as Callable).call()
	await _watch("dialog close", -1, 40)
	# the reward card
	var rc: Control = Rewards.card(host, "PROBE", {"coins": 500, "crystals": 20, "alloy": 3})
	await _watch("reward card open", -1, 75)
	if rc != null and is_instance_valid(rc):
		UIKit.dialog_close(rc)
	await _watch("reward card close", -1, 40)
	# the unlock moment
	var m: Control = Moment.show(host, {"title": "Probe", "text": "A moment the probe opens.", "tex": UIKit.ic("ic_coin", "ui_coin"), "go_text": "SHOW ME", "go": func() -> void: pass})
	await _watch("unlock moment open", -1, 75)
	if m != null and is_instance_valid(m) and m.has_meta("back"):
		(m.get_meta("back") as Callable).call()
	await _watch("unlock moment close", -1, 40)
	# a toast
	UIKit.toast(host, "A toast the probe shows")
	await _watch("toast", -1, 40)
