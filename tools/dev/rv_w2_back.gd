extends SceneTree
# BACK KEEPS YOUR PLACE, WITH REAL PRESSES (review of w2_polish, 11 Dec). Through the window (a touch down, up a frame
# later): Heroes > Base scrolled down > the Lab tile > Back tapped TWICE fast -> Heroes > Base where it was left;
# Heroes with another hero in view > Star Chart > Back twice -> that hero; Store > Supplies scrolled > Season Pass >
# Back twice -> Supplies where it was left; the Lab's phone Back the same as its Back button.
# Needs a window and an override.cfg with its own save folder (as tools/dev/rv_w1_prep_taps.gd):
#   BACK_SAVE=<a rich save json> godot --path . --script res://tools/dev/rv_w2_back.gd
# BACK_OUT=<folder>: a picture after each test. Lines start with "BACK "; the last is "BACK OK n of n" or "BACK BAD".

var _ok := 0
var _n := 0
var _out := ""
var _save := {}

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w2_back.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_out = OS.get_environment("BACK_OUT")
	var f := FileAccess.open(OS.get_environment("BACK_SAVE"), FileAccess.READ)
	_save = JSON.parse_string(f.get_as_text())
	_save["hints_on"] = false
	_save["sound_on"] = false
	_save["music_on"] = false
	_run()

func _wr(d: Dictionary) -> void:
	var o := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = root.get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)

func _tap(p: Vector2) -> void:
	_touch(p, true)
	await process_frame
	_touch(p, false)
	await process_frame

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _button(n: Node, text: String) -> Button:
	for c in n.find_children("*", "Button", true, false):
		if (c as Button).text == text and (c as Control).is_visible_in_tree() and not c.is_queued_for_deletion():
			return c
	return null

func _say(name: String, good: bool, note: String) -> void:
	_n += 1
	if good:
		_ok += 1
	print("BACK %-16s %s  %s" % [name, "ok " if good else "BAD", note])
	if _out != "":
		await _frames(2)
		root.get_texture().get_image().save_png("%s/back_%s.png" % [_out, name])

# Home's tab page `file`: waits for it; if it has not come, taps the bar button `nav` (a real tap) and waits again
func _wait_page(file: String, nav: String) -> Node:
	for i in 120:
		var p := _by_script(root, file)
		if p != null:
			return p
		await process_frame
	var nb := root.find_children(nav, "Control", true, false)
	if not nb.is_empty():
		print("BACK (note) %s did not open by itself; tapping %s" % [file, nav])
		await _tap((nb[0] as Control).get_global_rect().get_center())
	for i in 180:
		var p := _by_script(root, file)
		if p != null:
			await _frames(40)
			return p
		await process_frame
	return null

func _scene_file() -> String:
	return current_scene.scene_file_path.get_file() if current_scene != null else ""

func _run() -> void:
	await _frames(3)
	# 1. HEROES > BASE > LAB > BACK (twice)
	_wr(_save.duplicate(true))
	root.set_meta("hub_tab", "NavGear")
	root.set_meta("gear_page", 1)
	change_scene_to_file("res://hub.tscn")
	await _frames(90)
	var g := await _wait_page("gear.gd", "NavGear")
	if g == null:
		print("BACK (debug) scene %s" % _scene_file())
		root.get_texture().get_image().save_png("%s/back_debug.png" % _out)
	var sc: KineticScroll = g.get("_page_scroll") if g else null
	var lab := (g.find_children("LabTile", "Control", true, false)[0] as Control) if g and not g.find_children("LabTile", "Control", true, false).is_empty() else null
	if sc == null or lab == null:
		await _say("lab", false, "no Heroes page or no Lab tile (gear %s, tile %s)" % [str(g != null), str(lab != null)])
	else:
		var want := clampf(lab.get_global_rect().position.y - (root.get_visible_rect().size.y - 180.0) + sc.scroll_y, 0.0, sc.max_scroll())
		sc.scroll_y = want
		await _frames(30)
		var y0 := sc.scroll_y
		await _tap(lab.get_global_rect().get_center())
		await _frames(80)
		var on_lab := _scene_file()
		var back := _button(current_scene, "Back")
		if back:
			var bp := back.get_global_rect().get_center()
			await _tap(bp)
			await _frames(2)
			await _tap(bp)
		await _frames(120)
		var g2 := _by_script(root, "gear.gd")
		var sc2: KineticScroll = g2.get("_page_scroll") if g2 else null
		var page := int((g2.get("_tabs_row") as Object).get("current")) if g2 else -1
		var y1 := sc2.scroll_y if sc2 else -1.0
		await _say("lab", on_lab == "research_page.tscn" and _scene_file() == "hub.tscn" and page == 1 and absf(y1 - y0) < 2.0,
			"went to %s; back on %s, Heroes tab %d, list at %.0f (left at %.0f of %.0f)" % [on_lab, _scene_file(), page, y1, y0, sc.max_scroll() if is_instance_valid(sc) else -1.0])

	# 2. THE LAB'S PHONE BACK, the same way
	if _scene_file() == "hub.tscn":
		var g3 := _by_script(root, "gear.gd")
		var lab3 := g3.find_children("LabTile", "Control", true, false)
		var y0b: float = (g3.get("_page_scroll") as KineticScroll).scroll_y
		if not lab3.is_empty():
			await _tap((lab3[0] as Control).get_global_rect().get_center())
			await _frames(80)
			if current_scene.has_method("phone_back"):
				current_scene.call("phone_back")
			await _frames(120)
			var g4 := _by_script(root, "gear.gd")
			var y1b: float = (g4.get("_page_scroll") as KineticScroll).scroll_y if g4 else -1.0
			var pg := int((g4.get("_tabs_row") as Object).get("current")) if g4 else -1
			await _say("lab_phone", _scene_file() == "hub.tscn" and pg == 1 and absf(y1b - y0b) < 2.0, "Heroes tab %d, list at %.0f (left at %.0f)" % [pg, y1b, y0b])

	# 3. HEROES (another hero in view) > STAR CHART > BACK (twice)
	_wr(_save.duplicate(true))
	root.set_meta("hub_tab", "NavGear")
	root.set_meta("gear_page", 0)
	change_scene_to_file("res://hub.tscn")
	await _frames(90)
	var gh := await _wait_page("gear.gd", "NavGear")
	var other := ""
	for id in Heroes.read(_save).owned:
		if String(id) != Heroes.selected(Heroes.read(_save)):
			other = String(id)
			break
	if gh == null or other == "":
		await _say("chart", false, "no Heroes page or no second owned hero")
	else:
		gh.call("_view_hero", other)
		await _frames(30)
		var rail := gh.find_children("TalentsRail", "Control", true, false)
		if rail.is_empty():
			await _say("chart", false, "no Star Chart rail button")
		else:
			await _tap((rail[0] as Control).get_global_rect().get_center())
			await _frames(80)
			var on_chart := _scene_file()
			var bb := current_scene.find_children("BackButton", "Control", true, false)
			if not bb.is_empty():
				var p := (bb[0] as Control).get_global_rect().get_center()
				await _tap(p)
				await _frames(2)
				await _tap(p)
			await _frames(120)
			var gh2 := _by_script(root, "gear.gd")
			var vid := String(gh2.get("_view_id")) if gh2 else ""
			var pg2 := int((gh2.get("_tabs_row") as Object).get("current")) if gh2 else -1
			await _say("chart", on_chart == "star_chart.tscn" and _scene_file() == "hub.tscn" and pg2 == 0 and vid == other,
				"went to %s; back on %s, Heroes tab %d, hero in view %s (wanted %s)" % [on_chart, _scene_file(), pg2, vid, other])

	# 4. STORE > SUPPLIES (scrolled) > SEASON PASS > BACK (twice)
	_wr(_save.duplicate(true))
	root.set_meta("hub_tab", "NavStore")
	root.set_meta("store_tab", 2)
	change_scene_to_file("res://hub.tscn")
	await _frames(90)
	var st := await _wait_page("store.gd", "NavStore")
	var heads: Dictionary = st.get("_supply_heads") if st else {}
	if st == null or not heads.has("Month"):
		await _say("season", false, "no Store or no Season Pass banner (store %s)" % str(st != null))
	else:
		var ban := heads["Month"] as Control
		var psc: KineticScroll = null
		var n: Node = ban.get_parent()
		while n != null and psc == null:
			if n is KineticScroll:
				psc = n
			n = n.get_parent()
		psc.scroll_y = psc.max_scroll()
		await _frames(30)
		var ys0 := psc.scroll_y
		var tab0 := int(st.get("tab"))
		await _tap(ban.get_global_rect().get_center())
		await _frames(80)
		var on_season := _scene_file()
		var sb := _button(current_scene, "Back")
		if sb:
			var sp := sb.get_global_rect().get_center()
			await _tap(sp)
			await _frames(2)
			await _tap(sp)
		await _frames(120)
		var st2 := _by_script(root, "store.gd")
		var ys1 := -1.0
		var tab1 := int(st2.get("tab")) if st2 else -1
		if st2:
			var pages: Array = st2.get("_tab_pages")
			var nn: Node = (pages[tab1] as Node).get_parent()
			while nn != null and not (nn is KineticScroll):
				nn = nn.get_parent()
			if nn:
				ys1 = (nn as KineticScroll).scroll_y
		await _say("season", on_season == "season_page.tscn" and _scene_file() == "hub.tscn" and tab1 == tab0 and absf(ys1 - ys0) < 2.0,
			"went to %s; back on %s, Store tab %d (was %d), list at %.0f (left at %.0f)" % [on_season, _scene_file(), tab1, tab0, ys1, ys0])

	print("BACK %s %d of %d" % ["OK" if _ok == _n else "BAD", _ok, _n])
	quit(0)
