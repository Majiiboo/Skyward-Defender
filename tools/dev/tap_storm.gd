extends SceneTree
# TAP STORM (10 Dec, Rudy on dev485: "sometimes ... I'd have to click twice. Not all the time"; REVIEW-pn_menus.md).
# Real touches (down, a slide, up) on the bottom bar and on every page's tab rows, in the ways a thumb really taps:
#   BAR      every bar button at its centre, on its name, and near the left / right end of its slot
#   SOON     a top tab tapped 1, 3, 6, 12, 24 frames after its page was opened from the bar (during the page's entrance)
#   FAST     the top tabs tapped one after the other, 4 and 10 frames apart (the pages still sliding)
#   SLIDE    a top tab and a pill sub-tab tapped with a thumb that slides 0 / 6 / 9 / 12 / 14 units sideways or down
#   FIRST    the first tap on Heroes right after Home shows (the pages still being read from disk): the longest frame
# A tap counts when the button's `pressed` fires (bar: when the page is the open one) within 40 frames.
# Needs a window and an override.cfg with its own save folder, like menu_probe.gd:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_taps"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\n' > override.cfg
#   godot --path . --script res://tools/dev/tap_storm.gd
#   INPAGE   an ordinary button inside sliding pages, the thumb slipping 3 .. 19 units sideways (19 is a swipe: no press)
#   SWIPE    a real sideways swipe still turns the page
# Env: TS_SAVE (default tools/dev/save_rich.json), TS_ONLY (first,bar,soon,fast,inpage,swipe,slide: comma separated).

const PAGES := ["NavGear", "NavStore", "NavQuests", "NavModes"]

var _hub: Node = null
var _fired := 0
var _lost_all := 0
var _n_all := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("tap_storm.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv := OS.get_environment("TS_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			d["hints_on"] = false
			d["sound_on"] = false
			d["music_on"] = false
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()
	Input.emulate_mouse_from_touch = true
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _clear_popups() -> void:
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome", "GiftBox", "PatrolBox"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

func _home(wait: int = 90) -> void:
	change_scene_to_file("res://hub.tscn")
	await _frames(wait)
	for i in 600:   # (a tap of the test may have started a page change: wait until Home is really the scene)
		if current_scene != null and current_scene.has_method("_on_nav_tap"):
			break
		if i % 60 == 59 and not bool(root.get_node("Flow").get("busy")):   # (the tapped button's own page change won: back to Home)
			change_scene_to_file("res://hub.tscn")
			await _frames(wait)
		await process_frame
	_hub = current_scene
	await _clear_popups()

# a thumb: down at p, `slide` travelled over three moves, up
func _tap(p: Vector2, slide: Vector2 = Vector2(0, 3)) -> void:
	var xf := root.get_final_transform()
	var d := InputEventScreenTouch.new()
	d.index = 0
	d.position = xf * p
	d.pressed = true
	Input.parse_input_event(d)
	await process_frame
	var last := p
	for k in 3:
		var at := p + slide * (float(k + 1) / 3.0)
		var m := InputEventScreenDrag.new()
		m.index = 0
		m.position = xf * at
		m.relative = xf.basis_xform(at - last)
		Input.parse_input_event(m)
		last = at
		await process_frame
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.position = xf * last
	u.pressed = false
	Input.parse_input_event(u)
	await process_frame

func _page() -> Node:
	return _hub.get("_current_view")

# the cells of the page's tab rows: [main cells, pill cells]
func _cells() -> Array:
	var main: Array = []
	var sub: Array = []
	var pg := _page()
	if pg == null or not is_instance_valid(pg):
		return [main, sub]
	for n in pg.find_children("*", "TabStrip", true, false):
		var ts := n as TabStrip
		if not ts.is_visible_in_tree():
			continue
		for c in ts.cells:
			if is_instance_valid(c) and c.is_visible_in_tree() and not c.disabled and c.get_global_rect().size.x > 20.0 and _seen(c):
				(main if ts.style == TabStrip.MAIN else sub).append(c)
	return [main, sub]

func _on_fired() -> void:
	_fired += 1

# one real tap on a button: did its `pressed` fire?
func _tap_btn(b: Button, slide: Vector2 = Vector2(0, 3)) -> bool:
	_fired = 0
	b.pressed.connect(_on_fired)
	await _tap(b.get_global_rect().get_center(), slide)
	for i in 40:
		if _fired > 0:
			break
		await process_frame
	if is_instance_valid(b) and b.pressed.is_connected(_on_fired):
		b.pressed.disconnect(_on_fired)
	return _fired > 0

func _count(label: String, lost: int, n: int) -> void:
	_lost_all += lost
	_n_all += n
	print("%-44s lost %2d of %3d" % [label, lost, n])

func _open(tab: String) -> void:
	_hub.call("_on_nav_tap", tab, String(_hub.get("NAV_PATHS").get(tab, "")))

# a bar page opened and really up (its first open may wait for the page to be read from disk)
func _open_wait(tab: String) -> void:
	_open(tab)
	for i in 900:
		if String(_hub.get("_current_view_name")) == tab and _page() != null:
			break
		await process_frame

func _want(key: String) -> bool:
	var only := OS.get_environment("TS_ONLY")
	return only == "" or only.split(",").has(key)

func _run() -> void:
	if _want("first"):
		await _first()
	await _home()
	# (q_bar, 10 Dec) HOME'S NEW-DAY GIFT BOX comes 1.5 s after Home shows (hub.gd BOX_WAIT, pn_home): exactly the frame
	# of the first bar tap below, so that one tap closed the box instead of opening Heroes ("bar, at its centre: lost
	# 1 of 7" in most runs; the box shows once a day, so never again in the run). The box has its turn, then it goes.
	await _frames(45)
	await _clear_popups()
	if _want("bar"):
		await _bar()
	if _want("soon"):
		await _soon()
	if _want("fast"):
		await _fast()
	if _want("inpage"):
		await _inpage()
	if _want("swipe"):
		await _swipe()
	if _want("slide"):
		await _slide()
	print("TAP STORM: %d of %d taps lost" % [_lost_all, _n_all])
	quit(0)

# FIRST: Home has only just shown and Heroes is tapped: the longest frame until the page is up, and how long it took
func _first() -> void:
	for wait in [20, 70]:
		(load("res://hub.gd") as GDScript).set("_packed", {})
		await _home(wait)
		await _clear_popups()   # (Home's own arrival pop-up may come up just now: it would take the tap)
		var btn: Control = _hub.call("_nav_btn", "NavGear")
		var t0 := Time.get_ticks_usec()
		await _tap(btn.get_global_rect().get_center())
		var worst := 0.0
		var last := Time.get_ticks_usec()
		var up_at := -1.0
		for i in 400:
			await process_frame
			var now := Time.get_ticks_usec()
			worst = maxf(worst, float(now - last) / 1000.0)
			last = now
			if up_at < 0.0 and _page() != null and String(_hub.get("_current_view_name")) == "NavGear":
				up_at = float(now - t0) / 1000.0
			if up_at >= 0.0 and float(now - t0) / 1000.0 > up_at + 400.0:
				break
		if up_at < 0.0:
			var names: Array = []
			for c in _hub.get_children():
				names.append(c.name)
			print("  NOT UP: transitioning=%s view=%s loading=%s status=%d children=%s" % [_hub.get("_transitioning"), _hub.get("_current_view_name"), (load("res://hub.gd") as GDScript).get("_loading"), ResourceLoader.load_threaded_get_status("res://gear.tscn"), names])
		print("FIRST tap on Heroes %2d frames after Home: longest frame %7.1f ms, page up after %7.1f ms" % [wait, worst, up_at])
		_open("NavBattle")
		await _frames(60)

func _bar() -> void:
	var lost := 0
	var n := 0
	var spots := {"centre": Vector2(0.5, 0.5), "name": Vector2(0.5, 1.22), "left end": Vector2(0.08, 0.5), "right end": Vector2(0.92, 0.5), "top edge": Vector2(0.5, 0.04)}
	for sp in spots:
		var l := 0
		var order := ["NavGear", "NavQuests", "NavStore", "NavModes", "NavBattle", "NavGear", "NavBattle"]
		for tab in order:
			var btn: Control = _hub.call("_nav_btn", tab)
			var slot := (btn.get_parent() as Control).get_global_rect()
			var f: Vector2 = spots[sp]
			await _tap(slot.position + slot.size * f)
			await _frames(45)
			for i in 900:   # (review: the first tap of a run without FIRST finds its page not read yet: it comes late, it is not lost)
				if String(_hub.get("_current_view_name")) == tab or not bool(_hub.get("_transitioning")):
					break
				await process_frame
			n += 1
			if String(_hub.get("_current_view_name")) != tab:
				l += 1
				var hov := root.gui_get_hovered_control()
				var kids: Array = []
				for c in _hub.get_children():
					kids.append(c.name)
				print("  BAR: %s at its %s: lost (open: '%s', transitioning %s, under the thumb: %s, Home holds %s)" % [tab, sp, _hub.get("_current_view_name"), _hub.get("_transitioning"), _hub.get_path_to(hov) if hov != null else NodePath("nothing"), kids])
		lost += l
		print("  bar, tapped at its %-10s lost %d of 7" % [sp, l])
	_count("BAR (5 spots a button)", lost, n)
	_open("NavBattle")
	await _frames(60)

func _soon() -> void:
	for after in [1, 3, 6, 12, 24]:
		var lost := 0
		var n := 0
		for tab in PAGES:
			var btn: Control = _hub.call("_nav_btn", tab)
			await _tap(btn.get_global_rect().get_center())
			# the page is the open one from the frame it is built
			for i in 30:
				if String(_hub.get("_current_view_name")) == tab and _page() != null:
					break
				await process_frame
			await _frames(after)
			var cells: Array = _cells()[0]
			if cells.size() < 2:
				continue
			n += 1
			if not await _tap_btn(cells[1] as Button):
				lost += 1
				print("  SOON: %s, its 2nd tab %d frames after the page came: lost" % [tab, after])
			await _frames(50)
		_count("SOON (%2d frames after the page came)" % after, lost, n)
	_open("NavBattle")
	await _frames(60)

func _fast() -> void:
	for gap in [4, 10]:
		var lost := 0
		var n := 0
		for tab in PAGES:
			await _open_wait(tab)
			await _frames(60)
			var k := (_cells()[0] as Array).size()
			for round in 2:
				for j in k:
					var cells: Array = _cells()[0]
					if j >= cells.size():
						break
					n += 1
					if not await _tap_btn(cells[(j + 1) % cells.size()] as Button):
						lost += 1
						print("  FAST: %s tab %d, %d frames after the last: lost" % [tab, (j + 1) % cells.size(), gap])
					await _frames(gap)
			await _frames(40)
		_count("FAST (top tabs %2d frames apart)" % gap, lost, n)
	_open("NavBattle")
	await _frames(60)

func _slide() -> void:
	for sl in [Vector2(0, 0), Vector2(6, 0), Vector2(9, 1), Vector2(12, 1), Vector2(14, 2), Vector2(0, 9), Vector2(1, 12), Vector2(2, 14)]:
		var lost := 0
		var n := 0
		for tab in PAGES:
			await _open_wait(tab)
			await _frames(70)
			for kind in 2:
				var cells: Array = _cells()[kind]
				if cells.size() < 2:
					continue
				for j in mini(cells.size(), 3):
					cells = _cells()[kind]
					if j >= cells.size():
						break
					n += 1
					if not await _tap_btn(cells[j] as Button, sl):
						lost += 1
						print("  SLIDE %s: %s %s tab %d: lost" % [sl, tab, "top" if kind == 0 else "pill", j])
					await _frames(45)
		_count("SLIDE (thumb slides %s)" % sl, lost, n)
	_open("NavBattle")
	await _frames(60)

# is the control's centre really on the screen (not on a page slid off to the side and clipped)?
func _seen(c: Control) -> bool:
	var p := c.get_global_rect().get_center()
	if not Rect2(Vector2.ZERO, root.get_visible_rect().size).has_point(p):
		return false
	var n := c.get_parent()
	while n != null:
		if n is Control and (n as Control).clip_contents and not (n as Control).get_global_rect().has_point(p):
			return false
		n = n.get_parent()
	return true

# the ordinary buttons of the open page that sit inside sliding pages (a TabPager) and are not tab cells
func _page_buttons() -> Array:
	var out: Array = []
	var pg := _page()
	if pg == null or not is_instance_valid(pg):
		return out
	for n in pg.find_children("*", "Button", true, false):
		var b := n as Button
		if b.disabled or not b.is_visible_in_tree() or b.has_meta("tab_name") or not _seen(b):
			continue
		var r := b.get_global_rect()
		if r.size.x < 40.0 or r.size.y < 30.0 or r.size.x > 470.0 and r.size.y > 600.0:
			continue
		var in_pager := false
		var up := b.get_parent()
		while up != null:
			if up is TabPager:
				in_pager = true
			up = up.get_parent()
		if in_pager:
			out.append(b)
	return out

var _skipped := {}

# does a thumb at the button's centre land on the button itself? (the engine's own answer: the control under the pointer)
func _on_top(b: Button) -> bool:
	if b.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	var m := InputEventMouseMotion.new()
	m.position = root.get_final_transform() * b.get_global_rect().get_center()
	m.global_position = m.position
	Input.parse_input_event(m)
	await process_frame
	await process_frame
	return is_instance_valid(b) and root.gui_get_hovered_control() == b

# INPAGE: an ordinary button inside sliding pages, tapped with a thumb that slides sideways (the page is opened afresh
# for every tap: the button may open something)
func _inpage() -> void:
	for sl in [Vector2(0, 3), Vector2(9, 1), Vector2(11, 1), Vector2(13, 2), Vector2(15, 2), Vector2(19, 3)]:
		var swipe: bool = absf(sl.x) >= Gesture.PAGE_SLOP
		var lost := 0
		var n := 0
		for tab in PAGES:
			for j in 3:
				await _home(40)
				await _open_wait(tab)
				await _frames(70)
				var bs := _page_buttons()
				if bs.is_empty():
					break
				# (q_bar, 10 Dec) only a button the thumb really lands on: a day cell of the gifts card lets the tap through
				# to its card on purpose (mouse_filter IGNORE), and a wide offer card carries its own button over its
				# centre. The 11-15 "lost" taps of every run were those, at every slide distance: the tap went to the
				# control on top, as it does under a thumb.
				var b: Button = null
				for k in bs.size():
					var cand := bs[((j * 5) + k) % bs.size()] as Button
					if await _on_top(cand):
						b = cand
						break
					if not is_instance_valid(cand):
						continue
					var key := "%s %s %s" % [tab, cand.name if not String(cand.name).begins_with("@") else StringName("(unnamed)"), cand.get_global_rect().size]
					if not _skipped.has(key):
						_skipped[key] = true
						var hov := root.gui_get_hovered_control()
						print("  (not a tap target: %s: %s)" % [key, "it lets the tap through to what holds it" if cand.mouse_filter == Control.MOUSE_FILTER_IGNORE else "its centre is under %s '%s'" % [hov.get_class() if hov != null else "nothing", (hov as Button).text.left(16) if hov is Button else ""]])
				if b == null:
					break
				var what := "'%s' %s" % [b.text.left(16), b.get_global_rect().size]
				n += 1
				if not await _tap_btn(b, sl):
					lost += 1
					if not swipe:
						print("  INPAGE %s: %s button %s: lost" % [sl, tab, what])
						if is_instance_valid(b):
							var hov := root.gui_get_hovered_control()
							print("    it is %s; under the thumb: %s; toggle %s, action_mode %d, filter %d" % [_hub.get_path_to(b), _hub.get_path_to(hov) if hov != null else NodePath("nothing"), b.toggle_mode, b.action_mode, b.mouse_filter])
		if swipe:   # (far enough to be a swipe of the pages: the button must NOT fire)
			print("%-44s %d of %d did not press (a swipe: as meant)" % ["INPAGE (thumb slides %s)" % sl, lost, n])
		else:
			_count("INPAGE (thumb slides %s)" % sl, lost, n)
	await _home()

# SWIPE (TS_ONLY=swipe): a real sideways swipe across each page still turns its top tab (the later takeover must not
# cost the swipe)
func _swipe() -> void:
	var lost := 0
	var n := 0
	for tab in PAGES:
		await _open_wait(tab)
		await _frames(70)
		var strip: TabStrip = null
		for s in _page().find_children("*", "TabStrip", true, false):
			if (s as TabStrip).style == TabStrip.MAIN and (s as TabStrip).is_visible_in_tree() and (s as TabStrip).pager != null:
				strip = s as TabStrip
		if strip == null:
			continue
		for len in [40.0, 120.0]:
			var was := strip.current
			var mid := strip.pager.get_global_rect().get_center()
			var xf := root.get_final_transform()
			var d := InputEventScreenTouch.new()
			d.index = 0
			d.position = xf * mid
			d.pressed = true
			Input.parse_input_event(d)
			await process_frame
			var last := mid
			for k in 6:
				var at := mid + Vector2(-len * float(k + 1) / 6.0, 2.0)
				var m := InputEventScreenDrag.new()
				m.index = 0
				m.position = xf * at
				m.relative = xf.basis_xform(at - last)
				Input.parse_input_event(m)
				last = at
				await process_frame
			var u := InputEventScreenTouch.new()
			u.index = 0
			u.position = xf * last
			u.pressed = false
			Input.parse_input_event(u)
			await _frames(50)
			n += 1
			if strip.current == was:
				lost += 1
				print("  SWIPE: %s, %d units: the tab did not turn" % [tab, int(len)])
	print("%-44s turned %d of %d (not in the total: compare it before and after a change; 40 units in a tenth of a second is on the edge of a flick, and the middle of a page may hold a sideways list)" % ["SWIPE (40 and 120 units sideways)", n - lost, n])
	_open("NavBattle")
	await _frames(60)
