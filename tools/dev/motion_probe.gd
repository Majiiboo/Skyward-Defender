extends SceneTree
# MOTION PROBE (MOTION-STANDARD.md section 3.9; grew out of menu_probe.gd and the smooth_probe*.gd measurements of
# 2026-12-03). Opens Home in a real window and drives every motion family the way a finger would (synthetic touches
# where a touch is what starts it, the page's own capture hooks where a tap would need a real menu), and logs per
# frame: the frame's length, the main thread's work (see _watch), draw calls, and the LATENCY in frames from the input to the
# first frame the moving thing changed. Each family is judged against the PC proxy column of section 3.9 and printed
# PASS / FAIL, then one summary table (the numbers that go into the REVIEW files).
#
# Needs a window and an override.cfg with its own save folder (the real save is never touched):
#   cp tools/sim_override.cfg override.cfg; sed -i 's/"skybound_sim"/"skybound_sim_probe"/' override.cfg
#   printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   godot --path . --script res://tools/dev/motion_probe.gd
#   rm override.cfg
# Env: MP_SAVE (default tools/dev/save_rich.json), MP_ONLY=press,tab,bar,sheet,dialog,toast,page,scroll (or fling),reward,parked,fight
# (a comma list: only those families), MP_PERF (balanced / full / saver, default balanced).
# The PC is a proxy (a 60 Hz monitor, a fast CPU): the truth is the phone (motion_meter.gd, section 3.9).

const BUDGET := {   # family: [latency frames, process ms during the motion, build ms (-1 = none)]
	"press": [1, 1.5, -1.0], "tab": [1, 1.5, -1.0], "bar": [1, 1.5, -1.0], "fling": [1, 1.5, -1.0], "scroll": [1, 1.5, -1.0],
	"sheet": [1, 1.5, 5.0], "dialog": [1, 1.5, 5.0], "toast": [1, 1.5, 5.0],
	"page": [3, 2.0, -1.0], "reward": [1, 2.0, -1.0]}

var _hub: Node = null
var _draws := 0
var _pre_us := 0
var _proc_us := 0
var _rows: Array = []      # the summary: [family, label, latency, worst process ms, p95 frame ms, worst frame ms, draw calls, verdict]
var _only: PackedStringArray = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("motion_probe.gd: no override.cfg with a custom user dir; the real save is not touched, stopping")
		quit(1)
		return
	var sv := OS.get_environment("MP_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f == null:
		push_error("motion_probe.gd: no save at " + sv)
		quit(1)
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) == TYPE_DICTIONARY:
		(d as Dictionary)["hints_on"] = false
		(d as Dictionary)["sound_on"] = false
		(d as Dictionary)["music_on"] = false
		(d as Dictionary)["perf"] = OS.get_environment("MP_PERF") if OS.get_environment("MP_PERF") != "" else "balanced"
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(JSON.stringify(d))
		out.close()
	_only = OS.get_environment("MP_ONLY").split(",", false)
	RenderingServer.frame_post_draw.connect(func() -> void: _draws += 1)
	RenderingServer.frame_pre_draw.connect(func() -> void: _pre_us = Time.get_ticks_usec())
	process_frame.connect(func() -> void: _proc_us = Time.get_ticks_usec())
	Input.emulate_mouse_from_touch = true
	Input.emulate_touch_from_mouse = true   # (the PC counts as a touch screen: lists scroll under a dragged finger as on the phone)
	_run.call_deferred()

func _want(fam: String) -> bool:
	return _only.is_empty() or _only.has(fam)

# keeps the screen awake between families the way a finger resting on it would (both the old PerfIdle and Motion
# read any input event as "someone is here"); NOT called while a parked screen is measured
func _touch() -> void:
	for nm in ["Motion", "PerfIdle"]:
		var n := root.get_node_or_null(nm)
		if n != null and n.has_method("_input"):
			n.call("_input", InputEventMouseMotion.new())

func _idle(n: int) -> void:
	for i in n:
		await process_frame
		_touch()

func _policy() -> String:
	return "max_fps %d  low_processor %s  vsync %d  panel %.0f Hz" % [Engine.max_fps, str(OS.low_processor_usage_mode), DisplayServer.window_get_vsync_mode(), DisplayServer.screen_get_refresh_rate()]

# ---- real touches (screen pixels: the window may be scaled) ----
func _scr(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func _down(p: Vector2) -> void:
	var d := InputEventScreenTouch.new()
	d.index = 0
	d.position = _scr(p)
	d.pressed = true
	Input.parse_input_event(d)

func _drag(p: Vector2, rel: Vector2, vel: Vector2 = Vector2.ZERO) -> void:
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = _scr(p)
	m.relative = root.get_final_transform().basis_xform(rel)
	m.velocity = root.get_final_transform().basis_xform(vel)
	Input.parse_input_event(m)

func _up(p: Vector2) -> void:
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.position = _scr(p)
	u.pressed = false
	Input.parse_input_event(u)

# ---- what "moved" means: a cheap signature of a node and (some of) what is under it ----
func _sig(n: Variant, depth: int = 4, cap: int = 160) -> Variant:
	if n == null or not is_instance_valid(n):
		return "gone"
	var nd := n as Node
	var acc := 0.0
	var cnt := 0
	var walk: Array = [[nd, 0]]
	while not walk.is_empty() and cnt < cap:
		var it: Array = walk.pop_front()
		var c: Node = it[0]
		cnt += 1
		if c is CanvasItem:
			var ci := c as CanvasItem
			if not ci.visible:
				continue
			var x := ci.get_global_transform_with_canvas()
			acc += x.origin.x * 1.3 + x.origin.y * 1.7 + x.x.x * 97.0 + x.y.y * 89.0 + ci.modulate.a * 53.0 + ci.self_modulate.r * 11.0
		if int(it[1]) < depth:
			for ch in c.get_children():
				walk.append([ch, int(it[1]) + 1])
	return "%d|%.2f" % [cnt, acc]

# ---- one watch: n frames after an input; the signature is read on the first `sig_frames` only ----
# returns {latency, worst_proc, p95, worst, dc, frames: Array}
# touch = true: the input was handed to Input this frame and reaches the game on the NEXT frame, so that frame
# is frame 1 (a code call, like a capture hook, acts on this very frame: frame 1 is this one).
# "process" = the main thread's work of a frame: from the start of the frame (process_frame) to the start of
# drawing (frame_pre_draw): scripts, tweens, layout. Performance.TIME_PROCESS was tried first: on this PC it
# reads the whole frame including the wait for the screen (about 18 ms on an idle frame), so it says nothing.
func _watch(n: int, target: Callable = Callable(), sig_frames: int = 8, touch: bool = false) -> Dictionary:
	if _quiet_on:
		_quiet(true)
	var before: Variant = target.call() if target.is_valid() else null
	var lat := -1
	var frames: Array = []
	var procs: Array = []
	var dc := 0
	var last := Time.get_ticks_usec()
	for i in n:
		await RenderingServer.frame_post_draw   # (each step = one frame actually drawn: what the eye sees)
		procs.append(float(_pre_us - _proc_us) / 1000.0 if _pre_us > _proc_us else 0.0)
		_touch()
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000.0)
		last = now
		dc = maxi(dc, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		if lat < 0 and target.is_valid() and i < sig_frames:
			if target.call() != before:
				lat = i + 1 - (1 if touch else 0)
	var sorted := frames.duplicate()
	sorted.sort()
	var worst_proc := 0.0
	for p in procs.slice(1):   # (the first frame after the input carries the build: reported as build_proc)
		worst_proc = maxf(worst_proc, float(p))
	_quiet(false)
	return {"latency": lat, "worst_proc": worst_proc, "build_proc": float(procs[0]) if not procs.is_empty() else 0.0,
		"p95": float(sorted[int(sorted.size() * 0.95)]) if not sorted.is_empty() else 0.0,
		"worst": float(sorted[sorted.size() - 1]) if not sorted.is_empty() else 0.0, "dc": dc, "frames": frames, "procs": procs}

func _judge(fam: String, label: String, w: Dictionary, build_ms: float = -1.0, judged: bool = true) -> void:
	var b: Array = BUDGET.get(fam, [1, 1.5, -1.0])
	var why := []
	if int(w.latency) < 0 or int(w.latency) > int(b[0]):
		why.append("latency %s > %d" % ["none seen" if int(w.latency) < 0 else str(w.latency), int(b[0])])
	if float(w.worst_proc) > float(b[1]):
		why.append("process %.1f > %.1f ms" % [float(w.worst_proc), float(b[1])])
	if float(b[2]) > 0.0 and build_ms > float(b[2]):
		why.append("build %.1f > %.1f ms" % [build_ms, float(b[2])])
	var verdict := ("PASS" if why.is_empty() else "FAIL (" + ", ".join(why) + ")") if judged else "(cold, not judged)"
	if OS.get_environment("MP_FRAMES") != "" and w.has("procs"):   # (each frame's main-thread work, for hunting the worst one)
		var ps: Array = []
		for p in (w.procs as Array).slice(0, 48):
			ps.append("%.1f" % float(p))
		print("        procs: ", " ".join(ps))
	_rows.append([fam, label, int(w.latency), float(w.worst_proc), float(w.p95), float(w.worst), int(w.dc), build_ms, verdict])
	print("%-7s %-30s latency %2s  process worst %5.1f ms  frame p95 %5.1f worst %6.1f ms  dc %3d  %s  %s" % [fam, label,
		str(w.latency) if int(w.latency) >= 0 else "-", float(w.worst_proc), float(w.p95), float(w.worst), int(w.dc),
		("build %.1f ms" % build_ms) if build_ms >= 0.0 else "", verdict])

# ---- Home ----
func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	await _idle(120)
	_hub = current_scene
	for i in 4:
		for nm in ["Moment", "WhatsNew", "Welcome", "MenuDrop"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		for s in _hub.find_children("KitSheet", "Control", true, false):
			s.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

func _view() -> Node:
	if _hub == null or not is_instance_valid(_hub):
		return null
	var v: Variant = _hub.get("_current_view")
	return v as Node if v != null and is_instance_valid(v) else null

func _go_tab(tab: String) -> void:
	if _hub == null or not is_instance_valid(_hub) or current_scene != _hub:
		await _home()
	_hub.call("_on_nav_tap", tab, String((_hub.get("NAV_PATHS") as Dictionary).get(tab, "")))
	await _idle(60)

# THE MOTION'S OWN COST (phase 2). Home and its pages still run per-frame loops that are not motions (the far-off
# battle, the PLAY reactor, the pods, the nav icons, the hero's idle bob: about 2-3.5 ms of this PC's main thread
# every frame, moving or not). They are ambient loops: phase 8 puts them on Motion and they park while a screen is
# used. Until then the press / tab / dialog / toast rows are judged with every script's own _process paused for
# the frames watched (set_process(false): input, layout, drawing and Motion keep running), so the number is what
# the motion itself costs: its springs, the layout and the drawing it causes, a page it builds. MP_LOOPS=1 keeps
# the loops on (the whole screen's cost, as phase 1 measured it). _baseline() prints both for each screen.
var _quiet_on := false
var _quieted: Array = []

func _quiet(on: bool) -> void:
	var mo := root.get_node_or_null("Motion")
	if mo != null:
		mo.set("ambient_off", on)   # (Motion's own ambient loops, the wallpaper: parked too)
	if not on:
		for q in _quieted:
			var n: Variant = q[0]   # (it may be gone: a page rebuilt meanwhile)
			if is_instance_valid(n):
				if n is Timer:
					(n as Timer).paused = bool(q[1])
					continue
				(n as Node).set_process(bool(q[1]))
				(n as Node).set_physics_process(bool(q[2]))
		_quieted.clear()
		return
	if not _quieted.is_empty() or current_scene == null:
		return
	var all: Array = current_scene.find_children("*", "Node", true, false)
	all.append(current_scene)
	for n: Node in all:
		if n is Timer:   # (Home's 2-second power tick, the lab badge's 10-second look: timed loops, paused too)
			_quieted.append([n, (n as Timer).paused, false])
			(n as Timer).paused = true
			continue
		if n is KineticScroll:   # (the list IS the motion measured: its glide runs in its _process)
			continue
		if n.get_script() != null and (n.is_processing() or n.is_physics_processing()):
			_quieted.append([n, n.is_processing(), n.is_physics_processing()])
			n.set_process(false)
			n.set_physics_process(false)

func _baseline(label: String) -> void:
	var on := 0.0
	var off := 0.0
	var worst_off := 0.0
	for k in 2:
		if k == 1:
			_quiet(true)
		var t := 0.0
		for i in 120:
			await RenderingServer.frame_post_draw
			_touch()
			var pr := float(_pre_us - _proc_us) / 1000.0 if _pre_us > _proc_us else 0.0
			t += pr
			if k == 1:
				worst_off = maxf(worst_off, pr)
		if k == 0:
			on = t / 120.0
		else:
			off = t / 120.0
	_quiet(false)
	print("baseline %-24s idle main-thread work a frame: %.2f ms with its loops, %.2f ms with them paused (worst idle frame %.1f ms)" % [label, on, off, worst_off])

func _run() -> void:
	print("MOTION PROBE  ", _policy(), "  perf ", Perf.mode, "  Motion autoload: ", root.get_node_or_null("Motion") != null)
	await _home()
	_quiet_on = OS.get_environment("MP_LOOPS") != "1"
	await _baseline("Home")
	if _want("press"):
		await _press()
	if _want("bar"):
		_quiet_on = false
		await _bar()
		_quiet_on = OS.get_environment("MP_LOOPS") != "1"
	if _want("tab"):
		await _tabs()
	_quiet_on = OS.get_environment("MP_LOOPS") != "1"   # (phase 4: the sheet rows measure the sheet itself, as the dialog rows)
	if _want("sheet"):
		await _sheets()
	_quiet_on = OS.get_environment("MP_LOOPS") != "1"
	if _want("dialog"):
		await _dialog()
	if _want("toast"):
		await _toast()
	_quiet_on = false
	if _want("scroll") or _want("fling"):
		await _scroll_rows()
	if _want("reward"):
		await _reward()
	if _want("page"):
		await _pages()
	if _want("parked"):
		await _parked()
	if _want("fight"):
		await _fight()
	print("\n=== MOTION PROBE SUMMARY (PC proxy, section 3.9) ===")
	print("family  what                            lat  proc-worst  frame-p95  frame-worst  dc   build   verdict")
	for r in _rows:
		print("%-7s %-30s %4s %9.1f %10.1f %12.1f %4d %7s   %s" % [r[0], r[1], str(r[2]) if int(r[2]) >= 0 else "-", float(r[3]), float(r[4]), float(r[5]), int(r[6]),
			("%.1f" % float(r[7])) if float(r[7]) >= 0.0 else "", r[8]])
	print("MOTION PROBE DONE")
	quit(0)

# PRESS: a finger lands on a Home button (the squeeze must start on the next frame), then slides off and lifts
# (the button must come back and NOT fire)
func _press() -> void:
	for round_i in 2:
		var b := _pick_button(_hub)
		if b == null:
			print("press: no pressable button on Home")
			return
		var c := b.get_global_rect().get_center()
		await process_frame   # (every touch is handed over inside a frame's process step: it reaches the game on the next frame)
		_down(c)
		var w := await _watch(20, func() -> Variant: return _sig(b, 0), 8, true)
		_judge("press", "squeeze (%s)" % b.name, w, -1.0, round_i == 1)
		await process_frame
		_drag(c + Vector2(0, -400), Vector2(0, -400))
		_up(c + Vector2(0, -400))
		var w2 := await _watch(30, func() -> Variant: return _sig(b, 0), 8, true)
		_judge("press", "release, finger slid off", w2, -1.0, round_i == 1)
		await _home()

func _pick_button(host: Node) -> Button:
	var best: Button = null
	for n in host.find_children("*", "Button", true, false):
		var b := n as Button
		if not b.is_visible_in_tree() or not b.has_meta("press_fx") or b.disabled:
			continue
		if String(b.name).begins_with("Nav"):
			continue
		var r := b.get_global_rect()
		if r.size.x < 60.0 or r.position.y < 120.0 or r.end.y > 760.0:
			continue
		if best == null or r.size.x * r.size.y > best.size.x * best.size.y:
			best = b
	return best

# BOTTOM BAR: a real tap on each bar button; round 2 counts (pictures cached)
func _bar() -> void:
	for round_i in 2:
		for tab in ["NavGear", "NavStore", "NavQuests", "NavModes", "NavBattle"]:
			var btn: Button = _hub.call("_nav_btn", tab)
			var c := btn.get_global_rect().get_center()
			var vc: Node = _hub.get_node_or_null("ViewContainer")
			await process_frame
			_down(c)
			_up(c)   # (both reach the game on the next frame: a quick tap)
			var w := await _watch(50, func() -> Variant: return _sig(vc, 2, 60), 8, true)
			_judge("bar", "to %s" % tab.substr(3), w, -1.0, round_i == 1)
	await _idle(20)

# SUB-TABS: on Heroes and the Store, each tab of the page's strips tapped for real
func _tabs() -> void:
	await _tabs_settings()
	for page_tab in ["NavGear", "NavStore"]:
		await _go_tab(page_tab)
		await _baseline(page_tab.substr(3))
		for round_i in 2:
			var names: Array = []
			var page := _view()
			if page == null:
				continue
			for n in page.find_children("*", "Button", true, false):
				if (n as Button).has_meta("tab_name") and (n as Button).is_visible_in_tree() and not (n as Button).get_parent().has_meta("sub_tabs"):   # (the main tabs; sub-tabs come with Settings)
					names.append(String((n as Button).get_meta("tab_name")))
			names.erase("Forge")   # (phase 2: the Forge tab opens its own page, a page change: the "page" family, not a tab slide)
			names = names.slice(0, 4)
			if names.size() > 1:
				names = names.slice(1) + [names[0]]   # (the open tab last, so every tap changes something)
			for nm in names:
				page = _view()   # (a tab may rebuild the page: never hold a node across a tap; menu_probe.gd crashed here)
				if page == null:
					break
				var b := _tab_button(page, String(nm))
				if b == null:
					continue
				var c := b.get_global_rect().get_center()
				await process_frame
				_down(c)
				_up(c)
				var w := await _watch(40, func() -> Variant: return _sig(_view(), 5, 220), 8, true)
				if nm == "Forge":   # (this tab opens the Forge as its own page: a page change, phase 6, not a tab slide)
					_judge("page", "%s > %s (its own page)" % [page_tab.substr(3), nm], w, -1.0, false)
				else:
					_judge("tab", "%s > %s" % [page_tab.substr(3), nm], w, -1.0, round_i == 1)
				if current_scene != _hub:   # (a tab that is its own page, the Forge: back Home and on)
					await _idle(60)
					await _home()
					await _go_tab(page_tab)

# Settings (phase 2): a page of its own with no loops, its four tabs in a TabPager; each tab tapped for real
func _tabs_settings() -> void:
	change_scene_to_file("res://settings.tscn")
	await _idle(90)
	await _baseline("Settings")
	for round_i in 2:
		var names: Array = []
		for n in current_scene.find_children("*", "Button", true, false):
			if (n as Button).has_meta("tab_name") and (n as Button).is_visible_in_tree():
				names.append(String((n as Button).get_meta("tab_name")))
		if names.size() > 1:
			names = names.slice(1) + [names[0]]
		for nm in names:
			var b := _tab_button(current_scene, String(nm))
			if b == null:
				continue
			var c := b.get_global_rect().get_center()
			await process_frame
			_down(c)
			_up(c)
			var w := await _watch(40, func() -> Variant: return _sig(current_scene, 6, 260), 8, true)
			_judge("tab", "Settings > %s" % nm, w, -1.0, round_i == 1)
			await _idle(10)
	await _home()

func _tab_button(page: Node, nm: String) -> Button:
	for n in page.find_children("*", "Button", true, false):
		var b := n as Button
		if is_instance_valid(b) and b.has_meta("tab_name") and String(b.get_meta("tab_name")) == nm and b.is_visible_in_tree():
			return b
	return null

# SHEETS (phase 4, MOTION-STANDARD.md 2.3 "Sheet / drawer"): every row is judged against the "sheet" budget (latency
# 1 frame, main thread <= 1.5 ms a frame while it moves, the build <= 5 ms). "Moved" means what the eye sees: the
# sheet's top edge on the screen (a drawer still below the screen edge has not moved, wherever its slider is).
#   open cold / warm (fuel, the short sheet; What's New, the longest since Welcome back went), close (Back), a finger pulling it down (it
#   must follow on the frame the finger's move arrives), a flick that closes it (the sheet must leave at the finger's
#   own speed: no jump at the release), and Back three frames into the rise (it must turn on the next frame, from
#   where it is, with no jump). Also printed: the frozen blur's set-up time and the frame it was taken in.
const AG := preload("res://app_guard.gd")
const MotionT := preload("res://motion.gd")

func _top_sheet(host: Node) -> Control:
	var best: Control = null
	if host == null:
		return null
	for n in host.find_children("*", "Control", true, false):
		if n.has_meta("sheet_drag") and not n.has_meta("closing"):
			best = n as Control
	return best

# the top edge of the newest drawer on screen (the screen height when none shows)
var _sheet_watch: Control = null
func _sheet_top() -> float:
	var vh := root.get_visible_rect().size.y
	if _sheet_watch == null or not is_instance_valid(_sheet_watch) or not _sheet_watch.has_meta("panel"):
		var s := _top_sheet(_hub)
		if s == null:
			return vh
		_sheet_watch = s
	var p := _sheet_watch.get_meta("panel") as Control
	if p == null or not is_instance_valid(p):
		return vh
	return snappedf(minf(p.global_position.y, vh), 0.01)

# watch `n` frames; `each(i)` runs after frame i is drawn (a finger's next move). Per frame: the main thread's work,
# the frame's length and the sheet's top edge.
func _trace(n: int, each: Callable = Callable()) -> Dictionary:
	if _quiet_on:
		_quiet(true)
	var tops: Array = []
	var procs: Array = []
	var frames: Array = []
	var dc := 0
	var last := Time.get_ticks_usec()
	for i in n:
		await RenderingServer.frame_post_draw
		procs.append(float(_pre_us - _proc_us) / 1000.0 if _pre_us > _proc_us else 0.0)
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000.0)
		last = now
		dc = maxi(dc, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		tops.append(_sheet_top())
		_touch()
		if each.is_valid():
			each.call(i)
	_quiet(false)
	return {"tops": tops, "procs": procs, "frames": frames, "dc": dc}

# a trace as a _judge row: latency = frames from `from_i` (the frame the act reaches the game) to the first frame the
# top edge differs from `ref` (a number: the edge before; an Array: another trace to compare with)
func _row(t: Dictionary, from_i: int, ref: Variant, until_i: int = -1) -> Dictionary:
	var tops: Array = t.tops
	var lat := -1
	for i in range(from_i, tops.size()):
		if ref is Array and i >= (ref as Array).size():
			break
		var r: float = float((ref as Array)[i]) if ref is Array else float(ref)
		if absf(float(tops[i]) - r) > 0.5:
			lat = i - from_i + 1
			break
	var procs: Array = t.procs
	var worst := 0.0
	for i in range(from_i + 1, procs.size() if until_i < 0 else mini(until_i, procs.size())):
		worst = maxf(worst, float(procs[i]))
	var fr: Array = (t.frames as Array).duplicate()
	fr.sort()
	return {"latency": lat, "worst_proc": worst, "build_proc": float(procs[from_i]) if from_i < procs.size() else 0.0,
		"p95": float(fr[int(fr.size() * 0.95)]) if not fr.is_empty() else 0.0, "worst": float(fr[fr.size() - 1]) if not fr.is_empty() else 0.0,
		"dc": int(t.dc), "procs": procs}

# the biggest step of the top edge between two frames from frame a on (a jump shows as one big step)
func _max_step(tops: Array, a: int) -> float:
	var m := 0.0
	for i in range(maxi(a, 1), tops.size()):
		m = maxf(m, absf(float(tops[i]) - float(tops[i - 1])))
	return m

var _warm_held: Array = []
func _sheets() -> void:
	await _home()
	# "cold" = a sheet's first open after the title's loading, the real way into Home (title.gd WARM loads what Home and
	# its first sheets show while the logo plays; this probe opens Home directly, so it loads that list here)
	var cm: Dictionary = (load("res://title.gd") as GDScript).get_script_constant_map()
	for p in cm.get("WARM", []):
		if ResourceLoader.exists(String(p)):
			_warm_held.append(load(String(p)))   # (held, as title.gd _held keeps them for the session)
	await _idle(10)
	var vh := root.get_visible_rect().size.y
	var open_ref: Array = []
	for round_i in 2:
		var tag := "cold" if round_i == 0 else "warm"
		for pair in [["fuel", "_dbg_fuel"], ["whats_new", "_dbg_whats_new"]]:
			_sheet_watch = null
			var caps := Frost.captures
			# the GPU's own time: the frozen blur's passes (once, in the open frame) and the whole screen with Home
			# alone and then with the sheet and its frosted dim up (every frame)
			var rid_root := root.get_viewport_rid()
			RenderingServer.viewport_set_measure_render_time(rid_root, true)
			for fp in root.find_children("FrostPass*", "SubViewport", true, false):
				RenderingServer.viewport_set_measure_render_time((fp as SubViewport).get_viewport_rid(), true)
			await _idle(3)
			var gpu_home := RenderingServer.viewport_get_measured_render_time_gpu(rid_root)
			var t0 := Time.get_ticks_usec()
			_hub.call(String(pair[1]))
			var build := float(Time.get_ticks_usec() - t0) / 1000.0
			for fp in root.find_children("FrostPass*", "SubViewport", true, false):   # (a chain made just now)
				RenderingServer.viewport_set_measure_render_time((fp as SubViewport).get_viewport_rid(), true)
			var t := await _trace(30)
			# (a code call acts on this frame: frame 1 is this one)
			_judge("sheet", "open %s %s" % [pair[0], tag], _row(t, 0, vh), build)
			if pair[0] == "fuel" and round_i == 1:
				open_ref = t.tops
			var gpu_open := RenderingServer.viewport_get_measured_render_time_gpu(rid_root)
			var gpu_passes := 0.0
			var top_s := _top_sheet(_hub)
			var dim_n: Node = top_s.get_node_or_null("Dim") if top_s != null else null
			if dim_n != null and dim_n.has_meta("frost"):
				for vp in ((dim_n.get_meta("frost") as Frost).get("_vps") as Array):
					gpu_passes += RenderingServer.viewport_get_measured_render_time_gpu((vp as SubViewport).get_viewport_rid())
			print("        frozen blur: %d picture(s) taken, set-up %.2f ms on the main thread, its passes %.2f ms of GPU once; the screen's GPU time %.2f ms with Home alone, %.2f ms with the sheet up; the open frame took %.1f ms (frame before %.1f)" % [Frost.captures - caps, Frost.last_build_ms, gpu_passes, gpu_home, gpu_open, float((t.frames as Array)[0]), float((t.frames as Array)[1])])
			var s := _top_sheet(_hub)
			if s != null:
				var top0 := _sheet_top()
				var t2 := await _trace(25, func(i: int) -> void:
					if i == 0:
						AG.close_top_sheet(_hub))
				# judged while it moves (until its top edge has left the screen, that frame included); the frame after frees the sheet's
				# nodes (nothing moves in it any more): printed on its own
				var out_i := (t2.tops as Array).size()
				for oi in range(1, (t2.tops as Array).size()):
					if float((t2.tops as Array)[oi]) >= vh - 0.5:
						out_i = oi
						break
				_judge("sheet", "close %s %s (Back)" % [pair[0], tag], _row(t2, 1, top0, out_i + 1), -1.0)
				var free_ms := 0.0
				for oi in range(out_i + 1, mini(out_i + 3, (t2.procs as Array).size())):
					free_ms = maxf(free_ms, float((t2.procs as Array)[oi]))
				print("        out of sight %d frames after Back; the frame that frees its nodes afterwards: %.1f ms" % [out_i, free_ms])
			await _idle(10)
	# a finger on the handle pulls the sheet down 12 u a frame for 8 frames and holds; then lets go (it settles back)
	_sheet_watch = null
	_hub.call("_dbg_fuel")
	await _idle(40)
	var s2 := _top_sheet(_hub)
	if s2 != null:
		_sheet_watch = s2
		var top0 := _sheet_top()
		var grip := Vector2(240, top0 + 14.0)
		var p := [grip]
		_down(grip)
		await _idle(2)
		var t3 := await _trace(30, func(i: int) -> void:
			if i < 8:
				p[0] += Vector2(0, 12)
				_drag(p[0], Vector2(0, 12), Vector2(0, 720))
			elif i == 14:
				_up(p[0]))
		# the first move (15 u: past the slop) reaches the game on frame 2 (index 1)
		var r3 := _row(t3, 1, top0)
		var follow: float = float((t3.tops as Array)[8]) - top0
		_judge("sheet", "drag (finger 1:1)", r3, -1.0)
		print("        moved %.0f u for a 96 u pull (1:1 after the slop's first frame); %.1f u from rest after letting go" % [follow, float((t3.tops as Array)[29]) - top0])
		# a flick: 4 frames of 24 u, then the finger lifts: it must go, leaving at about the finger's speed
		await _idle(20)
		_sheet_watch = s2
		top0 = _sheet_top()
		grip = Vector2(240, top0 + 14.0)
		p[0] = grip
		_down(grip)
		await _idle(2)
		var t4 := await _trace(25, func(i: int) -> void:
			if i < 4:
				p[0] += Vector2(0, 24)
				_drag(p[0], Vector2(0, 24), Vector2(0, 1440))
			elif i == 4:
				_up(p[0]))
		var tops4: Array = t4.tops
		var finger_step := 24.0
		# the lift reaches the game on frame index 5, and the closing spring takes its first step in that frame: the
		# step into frame 5 must be what SETTLE does when it starts at the finger's speed (a spring that started from
		# rest, the old way, would make a much smaller step: a visible stop at the lift)
		var before_rel: float = float(tops4[4]) - float(tops4[3])
		var after_rel: float = float(tops4[5]) - float(tops4[4])
		var dist: float = vh - float(tops4[4])   # (how far it still had to go)
		var dt: float = float((t4.frames as Array)[5]) / 1000.0
		var with_v := MSpring.new()
		with_v.set_preset(MotionT.SETTLE)
		with_v.target = dist
		var fsecs := 0.0   # (the finger's speed: its steps over the frames they took)
		for fi in range(1, 5):
			fsecs += float((t4.frames as Array)[fi]) / 1000.0
		with_v.v = finger_step * 4.0 / maxf(fsecs, 0.001)
		with_v.step(clampf(dt, 1.0 / 144.0, 1.0 / 30.0))
		var from_rest := MSpring.new()
		from_rest.set_preset(MotionT.SETTLE)
		from_rest.target = dist
		from_rest.step(clampf(dt, 1.0 / 144.0, 1.0 / 30.0))
		var gone := _top_sheet(_hub) == null
		var r4 := _row(t4, 1, top0)
		var smooth := absf(after_rel - with_v.x) < absf(after_rel - from_rest.x) and absf(after_rel - with_v.x) <= with_v.x * 0.3
		print("        flick: finger %.0f u a frame; the sheet %.1f u the frame before the lift, %.1f u the first frame after (a spring at the finger's speed: %.1f, from rest: %.1f; kept the speed: %s); closed: %s" % [finger_step, before_rel, after_rel, with_v.x, from_rest.x, str(smooth), str(gone)])
		if not smooth or not gone:
			r4["latency"] = -1   # (judged as a failure: a jump at the release, or it did not close)
		_judge("sheet", "flick to close", r4, -1.0)
	await _idle(20)
	# Back three frames into the rise: from the next frame it differs from a plain opening, with no jump
	_sheet_watch = null
	_hub.call("_dbg_fuel")
	var t5 := await _trace(30, func(i: int) -> void:
		if i == 2:
			AG.close_top_sheet(_hub))
	var r5 := _row(t5, 3, open_ref)
	var jump := _max_step(t5.tops, 1)
	var open_jump := _max_step(open_ref, 1)
	var ok5 := jump <= open_jump + 1.0 and float((t5.tops as Array)[29]) >= vh - 0.5
	print("        back mid-open: biggest step %.1f u (a plain opening's biggest %.1f u); gone by the end: %s" % [jump, open_jump, str(float((t5.tops as Array)[29]) >= vh - 0.5)])
	if not ok5:
		r5["latency"] = -1
	_judge("sheet", "back mid-open", r5, -1.0)
	await _idle(20)

# DIALOG: the drop-down menu of Home's top corner (the pop-up family today), open and close
func _dialog() -> void:
	await _home()
	for round_i in 2:
		var t0 := Time.get_ticks_usec()
		_hub.call("_menu_popup")
		var build := float(Time.get_ticks_usec() - t0) / 1000.0
		var w := await _watch(25, func() -> Variant: return _sig(_hub.get_node_or_null("MenuDrop"), 3, 40))
		_judge("dialog", "menu drop-down open", w, build, round_i == 1)
		_hub.call("_menu_popup")   # (a second call closes it)
		var w2 := await _watch(20, func() -> Variant: return _sig(_hub.get_node_or_null("MenuDrop"), 3, 40))
		_judge("dialog", "menu drop-down close", w2, -1.0, round_i == 1)
		await _idle(10)

func _toast() -> void:
	for round_i in 2:
		var t0 := Time.get_ticks_usec()
		UIKit.toast(_hub, "Probe toast")
		var build := float(Time.get_ticks_usec() - t0) / 1000.0
		var w := await _watch(30, func() -> Variant: return _sig(_hub.get_node_or_null("KitToast"), 2, 20))
		_judge("toast", "toast in", w, build, round_i == 1)
		await _idle(140)

# SCROLL (phase 3, MOTION-STANDARD.md 2.3 "Scroll", 3.3): the house list (KineticScroll) under real touches.
# Rows: a drag and its glide (the glide must be the release speed x TAU), a tap on a gliding list (it only stops it:
# nothing under the finger is pressed), the stretch at the top and back, the Campaign trail (one piece a planet,
# only moved while it scrolls), the Heroes page dragged from a card, and a sheet's list handing a pull at its top
# to the sheet. Judged on the "scroll" row of the PC proxy (latency 1 frame, main thread <= 1.5 ms a frame).
func _lists(page: Node) -> Array[KineticScroll]:
	var out: Array[KineticScroll] = []
	if page == null:
		return out
	for n in page.find_children("*", "Control", true, false):
		if n is KineticScroll:
			out.append(n as KineticScroll)
	return out

func _long_list(page: Node, at_least: float = 200.0) -> KineticScroll:
	var best: KineticScroll = null
	for s in _lists(page):
		if s.is_visible_in_tree() and not s.horizontal and s.max_scroll() > at_least and (best == null or s.size.y > best.size.y):
			best = s
	return best

# a finger flick on list ks from p: up `step` u a frame for `n` frames, then the lift. -> the watch of drag + glide
func _flick(ks: KineticScroll, p: Vector2, step: float, n: int, glide_frames: int) -> Dictionary:
	_down(p)
	await process_frame
	await _watch(1)
	var y0 := ks.scroll_y
	var lat := -1
	var proc := 0.0
	for i in n:
		p += Vector2(0, -step)
		_drag(p, Vector2(0, -step), Vector2(0, -step * 60.0))
		var w1 := await _watch(1)
		proc = maxf(proc, float(w1.build_proc))
		if lat < 0 and absf(ks.scroll_y - y0) > 0.01:
			lat = i + 1
	_up(p)
	var w := await _watch(2)
	var y_lift := ks.scroll_y
	var v0 := ks.speed()
	var w2 := await _watch(glide_frames)
	return {"latency": lat, "worst_proc": maxf(proc, maxf(float(w.worst_proc), float(w2.worst_proc))), "p95": w2.p95, "worst": w2.worst, "dc": w2.dc,
		"y0": y0, "y_lift": y_lift, "v0": v0, "end": ks.scroll_y, "moving": ks.moving()}

func _scroll_rows() -> void:
	_quiet_on = OS.get_environment("MP_LOOPS") != "1"
	await _go_tab("NavStore")
	var ks := _long_list(_view())
	if ks == null:
		print("scroll: no long list on the Store")
	else:
		for round_i in 2:
			ks.scroll_to(0.0, false)
			await _idle(10)
			var p: Vector2 = ks.get_global_rect().get_center() + Vector2(0, 120)
			var fired := [0]   # a scroll that starts on a card must press nothing
			var fire := func() -> void: fired[0] = int(fired[0]) + 1
			var fb: Array = []
			for b in ks.content.find_children("*", "BaseButton", true, false):
				(b as BaseButton).pressed.connect(fire)
				fb.append(b)
			var r := await _flick(ks, p, 18.0, 14, 150)
			for b in fb:
				if is_instance_valid(b):
					(b as BaseButton).pressed.disconnect(fire)
			# the glide is measured from the frame after the lift (y_lift, with the speed then): it must come to v0 x TAU
			# (or end at the list's end, the rest going into the stretch)
			var glide := float(r.end) - float(r.y_lift)
			var want := float(r.v0) * KineticScroll.TAU
			var room := ks.max_scroll() - float(r.y_lift)
			_judge("scroll", "Store list, drag + glide", r, -1.0, round_i == 1)
			var ok := (absf(glide - want) <= 0.02 * absf(want) + 1.0 or (want > room and absf(glide - room) < 0.5)) and not bool(r.moving)
			print("        presses during the scroll that began on a card: %d  %s" % [int(fired[0]), "PASS" if int(fired[0]) == 0 else "FAIL"])
			if round_i == 1:
				_rows.append(["scroll", "scroll from a card presses none", -1, 0.0, 0.0, 0.0, 0, -1.0, "PASS" if int(fired[0]) == 0 else "FAIL (%d)" % int(fired[0])])
			print("        glide after the lift: %.1f u (release speed %.0f u/s x TAU = %.1f u) %s; dragged %.0f u" % [glide, float(r.v0), want, "PASS" if ok else "FAIL", float(r.y_lift) - float(r.y0)])
			if round_i == 1:
				_rows.append(["scroll", "Store glide = v0 x TAU", -1, 0.0, 0.0, 0.0, 0, -1.0, "PASS" if ok else "FAIL (%.0f u, want %.0f)" % [glide, want]])
		# a tap on a gliding list: it stops there, nothing under the finger is pressed
		for round_i in 2:
			ks.scroll_to(0.0, false)
			await _idle(10)
			var p: Vector2 = ks.get_global_rect().get_center() + Vector2(0, 120)
			await _flick(ks, p, 30.0, 8, 6)
			var presses := [0]   # (counted from here: the flick itself may start on a card)
			var count := func() -> void: presses[0] = int(presses[0]) + 1
			var btns: Array = []
			for b in ks.content.find_children("*", "BaseButton", true, false):
				(b as BaseButton).button_down.connect(count)
				if OS.get_environment("MP_DEBUG") != "":
					var bn := (b as Node).name
					(b as BaseButton).gui_input.connect(func(e: InputEvent) -> void: print("        catch debug: gui_input on ", bn, " ", e.get_class(), " dev ", e.device, " ", e.as_text()))
					(b as BaseButton).button_down.connect(func() -> void: print("        catch debug: button_down on ", bn, " frame ", Engine.get_process_frames(), " caught ", ks.get("_caught"), " state ", ks.get("_state")))
				(b as BaseButton).pressed.connect(count)
				btns.append(b)
			var sp := ks.speed()
			var tap := ks.get_global_rect().get_center()
			_down(tap)
			if OS.get_environment("MP_DEBUG") != "":
				print("        catch debug: tap down queued at frame ", Engine.get_process_frames(), " speed ", ks.speed())
			var w := await _watch(2)
			if OS.get_environment("MP_DEBUG") != "":
				print("        catch debug: after down caught ", ks.get("_caught"), " state ", ks.get("_state"), " owner ", Gesture.owner())
			var y_c := ks.scroll_y
			_up(tap)
			await _watch(6)
			var held := absf(ks.scroll_y - y_c) < 0.5 and not ks.moving()
			for b in btns:
				if is_instance_valid(b):
					(b as BaseButton).button_down.disconnect(count)
					(b as BaseButton).pressed.disconnect(count)
			var ok := sp > KineticScroll.CATCH_V and int(presses[0]) == 0 and held
			print("scroll  tap on a glide (%.0f u/s): presses %d, list held %s, caught %s  %s" % [sp, int(presses[0]), str(held), str(ks.is_catching()), "PASS" if ok else "FAIL"])
			if round_i == 1:
				_rows.append(["scroll", "tap on a glide: caught, no press", 1, float(w.worst_proc), 0.0, 0.0, 0, -1.0, "PASS" if ok else "FAIL (presses %d, held %s)" % [int(presses[0]), str(held)]])
		# the stretch at the top and back
		for round_i in 2:
			ks.scroll_to(0.0, false)
			await _idle(10)
			var mover: Node2D = ks.get_node("Mover")
			var p: Vector2 = ks.get_global_rect().get_center()
			_down(p)
			await process_frame
			var top := 1.0
			var lat := -1
			var proc := 0.0
			for i in 10:
				p += Vector2(0, 14)
				_drag(p, Vector2(0, 14), Vector2(0, 840))
				var w1 := await _watch(1)
				proc = maxf(proc, float(w1.build_proc))
				top = maxf(top, mover.scale.y)
				if lat < 0 and mover.scale.y > 1.0001:
					lat = i + 1
			if OS.get_environment("MP_DEBUG") != "":
				print("        stretch debug: state %d over %.2f y %.1f max %.1f owner %s hovered %s" % [int(ks.get("_state")), float(ks.get("_over")), ks.scroll_y, ks.max_scroll(), str(Gesture.owner()), str(root.gui_get_hovered_control())])
			_up(p)
			var back := -1
			var back_s := -1.0
			var t_up := Time.get_ticks_usec()
			for i in 150:
				var w2 := await _watch(1)
				proc = maxf(proc, float(w2.build_proc))
				if mover.scale.y <= 1.0 and back < 0:
					back = i + 1
					back_s = float(Time.get_ticks_usec() - t_up) / 1000000.0
			var dw := {"latency": maxi(lat - 1, 1) if lat > 0 else -1, "worst_proc": proc, "p95": 0.0, "worst": 0.0, "dc": 0}
			_judge("scroll", "Store list, stretch at the top", dw, -1.0, round_i == 1)
			# back at rest (within 0.1 u, Motion's settle) in at most 0.6 s: EDGE is within 1 % in 0.30 s
			var ok := top > 1.0 and top <= 1.0 + KineticScroll.STRETCH_MAX + 0.0001 and back > 0 and back_s <= 0.6
			print("        stretched to %.4f (at most %.2f), back to rest in %d frames (%.2f s)  %s" % [top, 1.0 + KineticScroll.STRETCH_MAX, back, back_s, "PASS" if ok else "FAIL"])
			if round_i == 1:
				_rows.append(["scroll", "stretch <= 1.06, back", -1, 0.0, 0.0, 0.0, 0, -1.0, "PASS" if ok else "FAIL (%.3f, %.2f s)" % [top, back_s]])
	# the Heroes page, dragged from a card (the whole page scrolls; a drag that starts on a card or a button scrolls it)
	await _go_tab("NavGear")
	var hk := _long_list(_view(), 40.0)
	if hk == null:
		print("scroll: the Heroes page does not scroll with this save (%d lists)" % _lists(_view()).size())
	else:
		for round_i in 2:
			hk.scroll_to(0.0, false)
			await _idle(10)
			var start: Vector2 = hk.get_global_rect().get_center()
			for b in hk.content.find_children("*", "Button", true, false):
				var bb := b as Button
				if bb.is_visible_in_tree() and hk.get_global_rect().encloses(bb.get_global_rect()) and bb.get_global_rect().size.y > 30.0:
					start = bb.get_global_rect().get_center()
					break
			var r := await _flick(hk, start, 16.0, 10, 80)
			_judge("scroll", "Heroes page, drag from a card", r, -1.0, round_i == 1)
	_quiet_on = false
	# a sheet's list: scrolled down, a long pull down scrolls it to its top, then the sheet takes the rest
	await _home()
	var sh := UIKit.sheet_frame(_hub)
	var body: VBoxContainer = sh.body
	for i in 40:
		body.add_child(UIKit.label("Row %d" % i, 15, UIKit.TEXT))
	await _idle(40)
	var sks := KineticScroll.of(body)
	var slider: Control = (sh.layer as Control).get_meta("slider")
	if sks != null and sks.max_scroll() > 100.0:
		sks.scroll_to(160.0, false)
		await _idle(5)
		var p: Vector2 = sks.get_global_rect().get_center()
		_down(p)
		await process_frame
		var y_list := sks.scroll_y
		for i in 30:
			p += Vector2(0, 12)
			_drag(p, Vector2(0, 12), Vector2(0, 720))
			await process_frame
		var at_top := sks.scroll_y < 0.5
		var sheet_moved := slider.position.y
		_up(p)
		await _idle(40)
		var ok := at_top and sheet_moved > 40.0
		print("scroll  sheet list: scrolled %.0f u, pulled down 360 u: list at its top %s, the sheet then moved %.0f u  %s" % [y_list, str(at_top), sheet_moved, "PASS" if ok else "FAIL"])
		_rows.append(["scroll", "sheet list hands over at its top", -1, 0.0, 0.0, 0.0, 0, -1.0, "PASS" if ok else "FAIL (top %s, sheet %.0f u)" % [str(at_top), sheet_moved]])
	else:
		print("scroll: the test sheet's list is too short (%s)" % str(sks.max_scroll() if sks != null else -1.0))
	if is_instance_valid(sh.layer):
		(sh.layer as Control).queue_free()
	await _idle(10)
	# the Campaign trail (its own page): drag + glide, the pieces only move
	_quiet_on = OS.get_environment("MP_LOOPS") != "1"
	change_scene_to_file("res://stage_map.tscn")
	await process_frame
	await process_frame
	if current_scene != null:
		current_scene.set("_dbg_no_note", 1)   # (the unread story note would open over the trail)
	await _idle(120)
	var sm := current_scene
	var tk: KineticScroll = sm.get("_scroll") as KineticScroll if sm != null else null
	if tk != null:
		for round_i in 2:
			tk.scroll_to(tk.max_scroll() * 0.5, false)
			await _idle(20)
			var p: Vector2 = tk.get_global_rect().get_center() + Vector2(0, 150)
			var r := await _flick(tk, p, 20.0, 12, 120)
			_judge("scroll", "Campaign trail, drag + glide", r, -1.0, round_i == 1)
			print("        glide %.0f u (v0 x TAU %.0f u)" % [float(r.end) - float(r.y_lift), float(r.v0) * KineticScroll.TAU])
	_quiet_on = false
# REWARD MOMENT: an unlock Moment on Home
func _reward() -> void:
	await _home()
	var ids: Array = Unlocks.UNLOCKS.keys()
	for round_i in 2:
		var t0 := Time.get_ticks_usec()
		_hub.call("_dbg_moment", String(ids[round_i % ids.size()]))
		var build := float(Time.get_ticks_usec() - t0) / 1000.0
		var w := await _watch(60, func() -> Variant: return _sig(_hub.get_node_or_null("Moment"), 2, 40))
		_judge("reward", "unlock moment", w, build, round_i == 1)
		var m := _hub.get_node_or_null("Moment")
		if m != null:
			m.free()
		await _idle(20)

# PAGE CHANGE through Flow (today: the navy veil): latency, the worst frame, and tap -> settled (the new page
# fully shown: the veil gone again)
func _pages() -> void:
	for p in ["res://settings.tscn", "res://research_page.tscn"]:
		for round_i in 2:
			var flow := root.get_node("Flow")
			var veil: ColorRect = flow.get("_veil")
			var t0 := Time.get_ticks_usec()
			var gone := [-1.0]
			flow.call("go", p)
			var w := await _watch(60, func() -> Variant: return "%.3f|%s" % [veil.color.a, str(veil.visible)], 60)
			_judge("page", "open %s" % p.get_file(), w, -1.0, round_i == 1)
			while veil.visible and float(Time.get_ticks_usec() - t0) < 4000000.0:
				await process_frame
				_touch()
			gone[0] = float(Time.get_ticks_usec() - t0) / 1000.0
			print("        tap -> page settled (veil gone): %.0f ms" % float(gone[0]))
			flow.call("go", "res://hub.tscn")
			await _idle(90)
			_hub = current_scene
	await _home()

# PARKED: a menu left alone. Nobody touches it; after 10 s the redraws in the next 3 s are counted
# (Home still draws: its far-off battle, pods, PLAY reactor and nav icon are loops nobody registered yet;
# MOTION-STANDARD.md phase 8 registers them. The safety net holds such a screen to 30 a second, as before.)
func _parked() -> void:
	for p in ["res://settings.tscn", "res://research_page.tscn", "res://hub.tscn"]:
		change_scene_to_file(p)
		for i in 60:
			await process_frame
		if p.ends_with("hub.tscn"):
			for nm in ["Moment", "WhatsNew", "Welcome"]:
				var pop := current_scene.get_node_or_null(nm)
				if pop != null:
					pop.free()
			if current_scene.has_method("_hide_panels"):
				current_scene.call("_hide_panels")
		var t_end := Time.get_ticks_msec() + 10000   # (past the ambient loops' 8 s after the last touch)
		while Time.get_ticks_msec() < t_end:
			await process_frame
		var d0 := _draws
		var f0 := Engine.get_process_frames()
		var t1 := Time.get_ticks_msec() + 3000
		while Time.get_ticks_msec() < t1:
			await process_frame
		var per_s := float(_draws - d0) / 3.0
		var ok := per_s < 0.5
		var label := "%s left alone" % p.get_file().get_basename()
		_rows.append(["parked", label, -1, 0.0, 0.0, 0.0, 0, -1.0, ("PASS" if ok else "FAIL (%.1f redraws a second, budget 0)" % per_s)])
		print("parked  %-30s redraws %.1f a second, process loops %.0f a second  %s  %s" % [label, per_s, float(Engine.get_process_frames() - f0) / 3.0, _policy(), "PASS" if ok else "FAIL"])
		# the first touch after parking: how many frames until the screen draws again
		_touch()
		var d1 := _draws
		var n := 0
		while _draws == d1 and n < 30:
			await process_frame
			n += 1
		print("        first touch after parking: drawing again after %d loop(s); %s" % [n, _policy()])

# FIGHT: the frame cap stays the Perf mode's (a fight is NOT a menu)
func _fight() -> void:
	change_scene_to_file("res://battle.tscn")
	await _idle(180)
	var d0 := _draws
	var t0 := Time.get_ticks_msec()
	await _idle(120)
	var fps := float(_draws - d0) * 1000.0 / float(maxi(1, Time.get_ticks_msec() - t0))
	var cap := Engine.max_fps
	_rows.append(["fight", "battle running (%s)" % Perf.mode, -1, 0.0, 0.0, 0.0, 0, -1.0, "cap %d, drawn %.0f a second, low_processor %s" % [cap, fps, str(OS.low_processor_usage_mode)]])
	print("fight   cap %d  drawn %.0f a second  %s" % [cap, fps, _policy()])
