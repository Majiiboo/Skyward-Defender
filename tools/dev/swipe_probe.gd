extends SceneTree
# SWIPE PROBE (2026-12-04, Rudy's phone note 6: "the sub-tabs inside do not swipe; after tapping Buildings the swipe
# sometimes freezes"). Opens Heroes > Base in a real window and drives it with REAL finger events through the input
# path (Input.parse_input_event: InputEventScreenTouch / ScreenDrag, the mouse events Godot makes from them, as on the
# phone; SW_MOUSE=1 sends plain mouse events instead, as the PC does). Each step prints where the top tabs (the
# pager) and the Base sub-tabs are, and the probe ends with SWIPE OK or SWIPE FAIL.
#   cp tools/sim_override.cfg override.cfg   (own save folder; add a [display] 480 x 960 window block)
#   godot --path . --script res://tools/dev/swipe_probe.gd
#   rm override.cfg
# Env: SW_SAVE (default tools/dev/save_rich.json), SW_MOUSE=1 (mouse events, not touches), SW_DIAG=1 (each line also
# prints the hover, the touch's owner, an open sheet and the body's offset), SW_ONLY=freeze (the freeze hunt: every
# way into Buildings, each followed by a swipe), SW_ONLY=one (one slow swipe; with --write-movie its frames),
# SW_ONLY=store (the Store's Supplies sub-tabs, and the hand-over to the top tabs at the last one), SW_ONLY=settle (a
# swipe on Base while the top tabs still settle from Drone: Base's sub-tabs move, never the Drone page's).

var _gear: Node = null
var _mouse := false
var _fails: Array = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("swipe_probe.gd: no override.cfg with a custom user dir; the real save is not touched, stopping")
		quit(1)
		return
	var sv := OS.get_environment("SW_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(sv))
	if typeof(d) == TYPE_DICTIONARY:
		(d as Dictionary)["hints_on"] = false
		(d as Dictionary)["sound_on"] = false
		(d as Dictionary)["music_on"] = false
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(JSON.stringify(d))
		out.close()
	_mouse = OS.get_environment("SW_MOUSE") == "1"
	Input.emulate_mouse_from_touch = true
	Input.emulate_touch_from_mouse = not _mouse
	if OS.get_environment("SW_ONLY") == "store":   # the Store's Supplies sub-tabs (the same shared row, another page)
		root.set_meta("store_tab", 2)
		change_scene_to_file("res://store.tscn")
		_store.call_deferred()
		return
	root.set_meta("gear_page", 1)
	BaseTab.sub = 0
	change_scene_to_file("res://gear.tscn")
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _scr(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

# ---- one finger (canvas units) ----
func _down(p: Vector2) -> void:
	if _mouse:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = true
		mb.position = _scr(p)
		mb.global_position = mb.position
		mb.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mb)
		return
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = _scr(p)
	t.pressed = true
	Input.parse_input_event(t)

func _move(p: Vector2, rel: Vector2) -> void:
	if _mouse:
		var mm := InputEventMouseMotion.new()
		mm.position = _scr(p)
		mm.global_position = mm.position
		mm.relative = rel
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mm)
		return
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = _scr(p)
	m.relative = root.get_final_transform().basis_xform(rel)
	Input.parse_input_event(m)

func _up(p: Vector2) -> void:
	if _mouse:
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = false
		mb.position = _scr(p)
		mb.global_position = mb.position
		Input.parse_input_event(mb)
		return
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = _scr(p)
	t.pressed = false
	Input.parse_input_event(t)

func _tap(p: Vector2) -> void:
	_down(p)
	await _frames(3)
	_up(p)
	await _settle()

# every motion done: 10 frames and 0.8 s of game time (the springs step by the frame's delta; a fast PC frame is short)
func _settle() -> void:
	await _frames(10)
	await create_timer(0.8).timeout

# a swipe from `a` by `by` over `steps` frames, then the finger lifts
func _swipe(a: Vector2, by: Vector2, steps: int = 8) -> void:
	_down(a)
	await _frames(1)
	var p := a
	for i in steps:
		var np := a + by * float(i + 1) / float(steps)
		_move(np, np - p)
		p = np
		await _frames(1)
	_up(p)
	await _settle()

# ---- what is on show ----
func _pager() -> TabPager:
	var f := _gear.find_children("*", "TabPager", true, false)
	return f[0] as TabPager if not f.is_empty() else null

func _base() -> BaseTab:
	var f := _gear.find_children("*", "BaseTab", true, false)
	return f[0] as BaseTab if not f.is_empty() else null

func _where() -> String:
	var pg := _pager()
	var s := "top %d (pos %.2f) · base sub %d" % [pg.current_tab() if pg != null else -9, pg.pos if pg != null else -9.0, BaseTab.sub]
	if OS.get_environment("SW_DIAG") == "1":
		var hov := root.gui_get_hovered_control()
		var own := Gesture.owner()
		s += " · hover %s · owner %s · sheet %s" % [str(hov.get_path()).get_file() if hov != null else "-", own.get_class() if own != null else "-", "open" if SheetDrag.top_layer() != null else "-"]
		var body := _base().get("_body") as Control
		s += " · body x %.1f slide %s" % [body.position.x, str(body.has_meta("sub_slide"))]
	return s

func _sub_cell(i: int) -> Vector2:
	var b := _base()
	for st in b.find_children("*", "TabStrip", true, false):
		var ts := st as TabStrip
		if ts.style == TabStrip.SUB and ts.is_visible_in_tree():
			return (ts.cells[ts.cell_of(i)] as Control).get_global_rect().get_center()
	return Vector2(-1, -1)

func _body_pt() -> Vector2:
	var b := _base()
	var r: Rect2 = (b.get("_body") as Control).get_global_rect()
	var vis := root.get_visible_rect()
	return Vector2(vis.size.x * 0.5, clampf(r.position.y + 90.0, 0.0, vis.size.y - 200.0))

func _expect(ok: bool, what: String) -> void:
	print(("  ok   " if ok else "  FAIL ") + what + "   [" + _where() + "]")
	if not ok:
		_fails.append(what)

func _run() -> void:
	await _frames(90)
	_gear = current_scene
	if _gear == null or _pager() == null or _base() == null:
		print("SWIPE FAIL: no Heroes page / pager / base tab")
		quit(1)
		return
	print("swipe probe (", "mouse" if _mouse else "touch", ")   start: ", _where())
	if OS.get_environment("SW_ONLY") == "one":   # one slow swipe left on Loadout (with --write-movie: the frames of it)
		await _swipe(_body_pt(), Vector2(-260, 4), 24)
		_expect(BaseTab.sub == 1, "one swipe left on Loadout -> Buildings")
		quit(0 if _fails.is_empty() else 1)
		return
	if OS.get_environment("SW_ONLY") == "back":   # one slow swipe right on Buildings (a taller page comes in), then a
		BaseTab.sub = 1                         # drag that turns back short and springs back (with --write-movie: frames)
		_base().refresh(true)
		await _frames(30)
		await _swipe(_body_pt(), Vector2(260, 4), 24)
		_expect(BaseTab.sub == 0, "one swipe right on Buildings -> Loadout")
		_down(_body_pt())
		await _frames(1)
		var p := _body_pt()
		for i in 30:
			var dx := -170.0 * sin(PI * float(i + 1) / 30.0) - 10.0 * float(i + 1) / 30.0
			var np := _body_pt() + Vector2(dx, 2)
			_move(np, np - p)
			p = np
			await _frames(1)
		await _frames(6)
		_up(p)
		await _settle()
		_expect(BaseTab.sub == 0 and _body_home() and Gesture.owner() == null, "a drag that turns back springs back to Loadout, the body at its place")
		quit(0 if _fails.is_empty() else 1)
		return
	if OS.get_environment("SW_ONLY") == "settle":
		await _settle_case()
		print("SWIPE OK" if _fails.is_empty() else "SWIPE FAIL (%d)" % _fails.size())
		quit(0 if _fails.is_empty() else 1)
		return
	if OS.get_environment("SW_ONLY") == "freeze":
		await _freeze_hunt()
		print("SWIPE OK" if _fails.is_empty() else "SWIPE FAIL (%d)" % _fails.size())
		quit(0 if _fails.is_empty() else 1)
		return
	var subs: int = BaseTab.NAMES.size()   # (three since 2026-12-05: Loadout, Buildings, Sets; the Core tab is gone)
	var shown := 0
	for st in _base().find_children("*", "TabStrip", true, false):
		if (st as TabStrip).style == TabStrip.SUB:
			shown = (st as TabStrip).cells.size()
	_expect(subs == 3 and shown == subs, "the Base tab shows %d sub-tabs (Loadout, Buildings, %s)" % [shown, String(BaseTab.NAMES[subs - 1])])
	# 1. a swipe left on Loadout moves to the next SUB-tab (Buildings), not to the Drone tab
	await _swipe(_body_pt(), Vector2(-200, 4))
	_expect(_pager().current_tab() == 1 and BaseTab.sub == 1, "swipe left on Loadout -> Buildings")
	_expect(_body_home(), "the new body came in and rests at its place")
	# 2. a swipe right goes back to Loadout
	await _swipe(_body_pt(), Vector2(200, -4))
	_expect(_pager().current_tab() == 1 and BaseTab.sub == 0, "swipe right on Buildings -> Loadout")
	# 3. at the first sub-tab a swipe right hands over to the top tabs (Hero)
	await _swipe(_body_pt(), Vector2(220, 0))
	_expect(_pager().current_tab() == 0, "swipe right on Loadout (first sub-tab) -> top tab Hero")
	await _swipe(Vector2(240, 600), Vector2(-220, 0))
	_expect(_pager().current_tab() == 1, "swipe left on Hero -> top tab Base")
	# 4. the freeze: TAP Buildings, then swipe (both ways), a few times
	for k in 3:
		await _tap(_sub_cell(1))
		_expect(BaseTab.sub == 1, "tap Buildings (round %d)" % (k + 1))
		await _swipe(_body_pt(), Vector2(-200, 3))
		_expect(BaseTab.sub == 2 and _pager().current_tab() == 1, "after tapping Buildings, swipe left -> Sets (round %d)" % (k + 1))
		await _swipe(_body_pt(), Vector2(200, 3))
		_expect(BaseTab.sub == 1, "swipe right -> Buildings (round %d)" % (k + 1))
	# 5. tap a building card (its sheet opens), close it, swipe
	await _tap(_sub_cell(1))
	var grid := _base().get("_grid") as Control
	if grid != null and grid.get_child_count() > 0:
		await _tap((grid.get_child(0) as Control).get_global_rect().get_center())
		await _frames(30)
		_down(Vector2(240, 60))   # a tap on the dim above the sheet closes it
		await _frames(2)
		_up(Vector2(240, 60))
		await _frames(60)
		await _swipe(_body_pt(), Vector2(-200, 3))
		_expect(BaseTab.sub == 2, "a building's sheet opened and closed, then swipe left -> Sets")
	# 6. the last sub-tab hands a swipe left on to the top tabs (Drone)
	await _tap(_sub_cell(subs - 1))
	await _swipe(_body_pt(), Vector2(-220, 0))
	_expect(_pager().current_tab() == 2, "swipe left on the last sub-tab -> top tab Drone")
	await _swipe(Vector2(240, 600), Vector2(220, 0))
	_expect(_pager().current_tab() == 1 and BaseTab.sub == subs - 1, "swipe right on Drone -> back to Base, still on its last sub-tab")
	# 7. a vertical drag never changes a tab
	var before := BaseTab.sub
	await _swipe(Vector2(200, 600), Vector2(30, -260), 10)
	_expect(BaseTab.sub == before and _pager().current_tab() == 1, "a vertical drag scrolls, no tab change")
	# 8. a slow short sideways drag (under a third of the width, no flick) springs back
	await _swipe(_body_pt(), Vector2(-60, 0), 30)
	_expect(BaseTab.sub == before, "a short slow drag springs back")
	_expect(_body_home(), "the page body is back at its place (no offset left over)")
	print("SWIPE OK" if _fails.is_empty() else "SWIPE FAIL (%d)" % _fails.size())
	quit(0 if _fails.is_empty() else 1)

# THE FREEZE HUNT (SW_ONLY=freeze): every way into Buildings a finger takes (a tap with a little slide, a tap while the
# page still flings, a fast swipe whose first move is already past SLOP), each followed by a swipe that must move
# SOMETHING (the sub-tab or the top tab)
func _moved_since(top: int, pos: float, sub: int) -> bool:
	return _pager().current_tab() != top or BaseTab.sub != sub or absf(_pager().pos - pos) > 0.5

func _jitter_tap(p: Vector2) -> void:
	_down(p)
	await _frames(1)
	_move(p + Vector2(3, 2), Vector2(3, 2))
	await _frames(1)
	_move(p + Vector2(5, 3), Vector2(2, 1))
	await _frames(2)
	_up(p + Vector2(5, 3))

func _freeze_hunt() -> void:
	var cases := ["tap", "jitter", "fast", "fling-then-tap", "tap-then-at-once", "scrolled-down", "sheet"]
	for c in cases:
		for dirx in [-1.0, 1.0]:
			# start on Base > Loadout, page at the top
			_pager().show_now(1)
			BaseTab.sub = 0
			_base().refresh(true)
			await _frames(20)
			var sc := KineticScroll.of(_pager().get_parent())
			if sc != null:
				sc.scroll_to(0.0, false)
			await _frames(10)
			match c:
				"tap":
					await _tap(_sub_cell(1))
				"jitter":
					await _jitter_tap(_sub_cell(1))
					await _frames(20)
				"fast":
					await _tap(_sub_cell(1))
				"fling-then-tap":
					await _tap(_sub_cell(1))
					await _swipe(Vector2(240, 700), Vector2(0, -300), 4)
					await _jitter_tap(_sub_cell(1))
					await _frames(3)
				"tap-then-at-once":
					await _jitter_tap(_sub_cell(1))
					await _frames(2)
				"scrolled-down":
					await _tap(_sub_cell(1))
					await _swipe(Vector2(240, 700), Vector2(0, -300), 10)
					await _frames(40)
				"sheet":
					await _tap(_sub_cell(1))
					var grid := _base().get("_grid") as Control
					await _jitter_tap((grid.get_child(0) as Control).get_global_rect().get_center())
					await _frames(40)
					for btn in root.find_children("*", "Button", true, false):
						var bb := btn as Button
						if bb.is_visible_in_tree() and bb.text == "Close":
							await _tap(bb.get_global_rect().get_center())
							break
					await _frames(40)
			var top := _pager().current_tab()
			var pos := _pager().pos
			var sub := BaseTab.sub
			var at := Vector2(240, 520)
			if c == "fast":
				# the first move is already past SLOP (a quick flick on the phone)
				_down(at)
				await _frames(1)
				_move(at + Vector2(40.0 * dirx, 1), Vector2(40.0 * dirx, 1))
				await _frames(1)
				_move(at + Vector2(160.0 * dirx, 2), Vector2(120.0 * dirx, 1))
				await _frames(1)
				_up(at + Vector2(160.0 * dirx, 2))
				await _settle()
			else:
				await _swipe(at, Vector2(200.0 * dirx, 3), 6)
			_expect(_moved_since(top, pos, sub), "freeze hunt '%s', swipe %s: the swipe moved something" % [c, "left" if dirx < 0.0 else "right"])
			var pg := _pager()
			_expect(absf(pg.pos - roundf(pg.pos)) < 0.01, "freeze hunt '%s': the pages rest on a page (not stuck between)" % c)
			_expect(_body_home() and Gesture.owner() == null, "freeze hunt '%s': the body rests at its place, nobody holds the touch" % c)

# SW_ONLY=settle (review 2026-12-04, finding 1): on Drone's first sub-tab a swipe right goes to Base; a swipe left on
# Base BEFORE the top tabs have settled must move Base's sub-tabs, not the Drone page's (still drawn off to the side)
func _settle_case() -> void:
	for round_i in 2:
		DroneTab.sub = 0
		BaseTab.sub = 0
		_base().refresh(true)
		_pager().show_now(2)
		await _frames(40)
		var at := Vector2(240, 560)
		_down(at)
		await _frames(1)
		var p := at
		for i in 6:
			var np := at + Vector2(220.0 * float(i + 1) / 6.0, 1)
			_move(np, np - p)
			p = np
			await _frames(1)
		_up(p)
		await _frames(3 + round_i * 4)   # (the top tabs still settling)
		var moving := absf(_pager().pos - roundf(_pager().pos)) > 0.01
		await _swipe(at, Vector2(-200, 2), 6)
		_expect(_pager().current_tab() == 1 and BaseTab.sub == 1 and DroneTab.sub == 0, "settle round %d (pager still moving: %s): a swipe left on Base while the top tabs settle opens Buildings; Drone's sub-tab stays (drone sub %d)" % [round_i + 1, str(moving), DroneTab.sub])
		_expect(_body_home() and Gesture.owner() == null, "settle round %d: the body rests at its place, nobody holds the touch" % (round_i + 1))

func _body_home() -> bool:
	var body := _base().get("_body") as Control
	return body != null and absf(body.position.x) < 0.5 and not body.has_meta("sub_slide")

# SW_ONLY=store: a swipe left / right on the Store's Supplies page moves its sub-tabs; at the last one the top tabs
func _store() -> void:
	await _frames(90)
	var st := current_scene
	var pg: TabPager = st.find_children("*", "TabPager", true, false)[0] as TabPager
	print("store probe: top %d, supplies sub %d" % [pg.current_tab(), int(st.get("_supply_tab"))])
	var at := Vector2(240, float(OS.get_environment("SW_Y")) if OS.get_environment("SW_Y") != "" else 560.0)   # (SW_Y: swipe lower, under the sideways lists)
	var subs := 0
	for c in st.find_children("*", "TabStrip", true, false):
		var ts := c as TabStrip
		if ts.style == TabStrip.SUB and ts.is_visible_in_tree():
			subs = ts.cells.size()
	for k in subs - 1:
		await _swipe(at, Vector2(-220, 2))
		var ok := int(st.get("_supply_tab")) == k + 1 and pg.current_tab() == 2
		print(("  ok   " if ok else "  FAIL ") + "store: swipe left -> supplies sub %d (top %d, sub %d)" % [k + 1, pg.current_tab(), int(st.get("_supply_tab"))])
		if not ok:
			_fails.append("store %d" % k)
	await _swipe(at, Vector2(-220, 2))
	var last_ok := pg.current_tab() == 3
	print(("  ok   " if last_ok else "  FAIL ") + "store: at the last sub-tab a swipe left is the top tabs' (top %d)" % pg.current_tab())
	if not last_ok:
		_fails.append("store last")
	print("SWIPE OK" if _fails.is_empty() else "SWIPE FAIL (%d)" % _fails.size())
	quit(0 if _fails.is_empty() else 1)
