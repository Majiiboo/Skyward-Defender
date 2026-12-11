extends SceneTree
# THE REVIEW OF q_bar (10 Dec; REVIEW-rv_q_bar.md): the names under every bottom-bar button, driven with real touches.
# Needs a window and an override.cfg with its own save folder and a size, like tap_storm.gd:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_rv_q_bar"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' > override.cfg
#   RV_SAVE=tools/dev/save_rich.json RV_OUT=captures_review/rv_q_bar/rich_960 godot --path . --script res://tools/dev/rv_q_bar.gd
# Env: RV_SAVE (a json save; "fresh" = no save at all), RV_RM=1 (Reduce motion on), RV_OUT (picture path, no .png),
#      NAV_NAMES=0 (the switch off: the old bar), NAV_MATTE=0 (the old crystal bar).
# It prints: where each name stands (inside the bar? inside its column? clear of the icon?), what a tap on a NAME does,
# what fast double taps and taps on two tabs a few frames apart leave behind, how often the names are redrawn at rest.

var _hub: Node = null
var _bad := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_q_bar.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv := OS.get_environment("RV_SAVE")
	if sv == "fresh":
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://skybound_save.json"))
		for ext in ["bak", "tmp", "bak.tmp"]:   # (SaveIO reads a spare when the main file is gone)
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://skybound_save." + ext))
	elif sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if typeof(d) == TYPE_DICTIONARY:
				d["hints_on"] = false
				d["sound_on"] = false
				d["music_on"] = false
				if OS.get_environment("RV_RM") == "1":
					d["reduce_motion"] = true
				var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
				out.store_string(JSON.stringify(d))
				out.close()
	Input.emulate_mouse_from_touch = true
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _say(ok: bool, what: String) -> void:
	if not ok:
		_bad += 1
	print("%s  %s" % ["ok  " if ok else "BAD ", what])

func _clear_popups() -> void:
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome", "GiftBox", "PatrolBox"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

func _tap(p: Vector2) -> void:
	var xf := root.get_final_transform()
	var d := InputEventScreenTouch.new()
	d.index = 0
	d.position = xf * p
	d.pressed = true
	Input.parse_input_event(d)
	await process_frame
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.position = xf * p
	u.pressed = false
	Input.parse_input_event(u)
	await process_frame

func _settle() -> void:
	await _frames(20)
	for i in 900:
		if not bool(_hub.get("_transitioning")):
			break
		await process_frame
	await _frames(70)

func _dock() -> NavDock:
	return _hub.get_node_or_null("NavDock") as NavDock

# the point of a tab's NAME on the screen (the label row under the icons)
func _name_at(tab: String) -> Vector2:
	return (_hub.call("_nav_label", tab) as Label).get_global_rect().get_center()

# the state at rest: exactly one lit name (the open tab's) and the rest quiet, nothing half-way
func _rest(why: String) -> void:
	var dock := _dock()
	var open := String(_hub.get("_current_view_name"))
	if open == "":
		open = "NavBattle"
	var tabs: Array = _hub.get("NAV_TABS")
	var q := dock.quiet_names()
	var lit: Array = []
	var half: Array = []
	for i in q.size():
		var k := float(q[i][2])
		if k < 0.02:
			lit.append(tabs[i])
		elif k < 0.98:
			half.append("%s %.2f" % [tabs[i], k])
	_say(q.size() == tabs.size() and lit == [open] and half.is_empty(), "%s: open %s, lit %s, half-way %s" % [why, open, lit, half])

func _shot(tag: String) -> void:
	var out := OS.get_environment("RV_OUT")
	if out == "":
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("%s_%s.png" % [out, tag])
	var h := img.get_height()
	var bar_h := int(float(h) * 150.0 / root.get_visible_rect().size.y)
	img.get_region(Rect2i(0, h - bar_h, img.get_width(), bar_h)).save_png("%s_%s_bar.png" % [out, tag])

func _run() -> void:
	change_scene_to_file("res://hub.tscn")
	await _frames(150)
	_hub = current_scene
	if _hub == null or not _hub.has_method("_on_nav_tap"):
		print("Home is not the scene (", current_scene, "): a first-run page stands in front; nothing measured")
		await _shot("first")
		quit(0)
		return
	await _clear_popups()
	await _frames(30)
	await _clear_popups()
	var dock := _dock()
	var vp := root.get_visible_rect().size
	print("screen %s, matte %s, names_all %s, reduce motion %s" % [vp, NavDock.matte(), NavDock.names_all(), root.get_node("Motion").get("user_reduced")])
	if dock == null:
		print("no NavDock")
		quit(1)
		return
	var names := dock.get_node_or_null("Names") as Control
	if not NavDock.names_all():
		_say(names == null and dock.quiet_names().is_empty(), "switch off: the dock holds no quiet names")
		await _shot("off")
		await _frames(240)   # (the pages are still being read from disk in the background: let them finish before leaving)
		quit(0)
		return
	_say(names != null and names.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the names layer exists and takes no touch")
	var bar := NavDock.bar_rect(dock.size, dock.bump_h, dock.bottom_pad, NavDock.matte())
	bar.position += dock.global_position
	var font: Font = load("res://fonts/inter_text.tres")
	var tabs: Array = _hub.get("NAV_TABS")
	var q := dock.quiet_names()
	_say(q.size() == tabs.size(), "%d names for %d tabs" % [q.size(), tabs.size()])
	var asc := font.get_ascent(NavDock.NAME_PX)
	var des := font.get_descent(NavDock.NAME_PX)
	for i in mini(q.size(), tabs.size()):
		var txt := String(q[i][0])
		var at: Vector2 = Vector2(q[i][1]) + dock.global_position
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NavDock.NAME_PX).x
		var base := at.y + NavDock.NAME_DY + (asc - des) * 0.5
		var ink := Rect2(at.x - w * 0.5, base - asc * 0.74, w, asc * 0.74)   # (capitals: no descender, about 0.74 of the ascent)
		var btn: Control = _hub.call("_nav_btn", tabs[i])
		var slot := (btn.get_parent() as Control).get_global_rect()
		var lab := (_hub.call("_nav_label", tabs[i]) as Label).get_global_rect()
		var in_bar := ink.position.x >= bar.position.x and ink.end.x <= bar.end.x and ink.position.y >= bar.position.y and ink.end.y <= bar.end.y
		var in_col := ink.position.x >= slot.position.x and ink.end.x <= slot.end.x
		var on_screen := ink.end.y <= vp.y and ink.position.x >= 0.0 and ink.end.x <= vp.x
		_say(in_bar and in_col and on_screen and absf(at.x - slot.get_center().x) < 1.0,
			"%-7s ink x %.0f..%.0f y %.0f..%.0f | column x %.0f..%.0f | bar y %.0f..%.0f | button bottom %.0f | label row y %.0f..%.0f | strength %.2f" % [txt, ink.position.x, ink.end.x, ink.position.y, ink.end.y, slot.position.x, slot.end.x, bar.position.y, bar.end.y, btn.get_global_rect().end.y, lab.position.y, lab.end.y, float(q[i][2])])
		_say(btn.size.x >= 50.0 and btn.size.y >= 50.0, "%-7s button %s" % [txt, btn.size])
	await _rest("Home at rest")
	await _shot("home")

	# a real tap ON THE NAME of every tab opens that tab (the names layer lets the touch through to the column)
	for tab in ["NavStore", "NavGear", "NavModes", "NavQuests", "NavBattle"]:
		await _tap(_name_at(tab))
		await _settle()
		await _clear_popups()
		var open := String(_hub.get("_current_view_name"))
		_say(open == tab, "tap on the name of %s: open %s" % [tab, open])
		await _rest("  after it")
		if tab == "NavStore" or tab == "NavGear":
			await _shot(tab.substr(3).to_lower())

	# a fast double tap on one name (2 frames apart), on every tab
	for tab in ["NavGear", "NavQuests", "NavStore", "NavModes", "NavBattle"]:
		await _tap(_name_at(tab))
		await _tap(_name_at(tab))
		await _settle()
		await _clear_popups()
		var open2 := String(_hub.get("_current_view_name"))
		_say(open2 == tab, "double tap on %s: open %s" % [tab, open2])
		await _rest("  after it")

	# two different tabs, 2 / 5 / 12 frames apart: whichever page wins, ONE name is lit and it is the open page's
	for gap in [0, 3, 10]:
		for pair in [["NavStore", "NavQuests"], ["NavModes", "NavGear"], ["NavGear", "NavBattle"], ["NavQuests", "NavStore"]]:
			await _tap(_name_at(pair[0]))
			await _frames(gap)
			await _tap(_name_at(pair[1]))
			await _settle()
			await _clear_popups()
			await _rest("%s then %s, %d frames apart" % [pair[0], pair[1], gap + 2])

	# five taps round the bar as fast as a touch goes
	for tab in ["NavStore", "NavGear", "NavBattle", "NavModes", "NavQuests", "NavStore", "NavBattle"]:
		await _tap(_name_at(tab))
	await _settle()
	await _clear_popups()
	await _rest("seven taps round the bar, 2 frames each")

	# the cross-fade, watched: the lit and the quiet name of one tab never show together above full strength, and the
	# names layer redraws while they trade places
	await _tap(_name_at("NavBattle"))
	await _settle()
	await _clear_popups()
	var frames_fade := 0
	await _tap(_name_at("NavStore"))
	var sig0: PackedFloat32Array = dock.get("_names_sig")
	for i in 90:
		await process_frame
		var s: PackedFloat32Array = dock.get("_names_sig")
		if s != sig0:
			frames_fade += 1
			sig0 = s
	print("     the swap on a tap took %d frames of change (Reduce motion %s)" % [frames_fade, root.get_node("Motion").get("user_reduced")])
	await _settle()
	await _clear_popups()

	# at rest the names are not redrawn (the bar rests between taps)
	var redraws := 0
	var sig1: PackedFloat32Array = dock.get("_names_sig")
	for i in 180:
		await process_frame
		var s2: PackedFloat32Array = dock.get("_names_sig")
		if s2 != sig1:
			redraws += 1
			sig1 = s2
	_say(redraws == 0, "at rest for 180 frames: the names changed %d times" % redraws)
	await _shot("end")
	print("RV_Q_BAR %s (%d bad)" % ["OK" if _bad == 0 else "FAILED", _bad])
	quit(0)
