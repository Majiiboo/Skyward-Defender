extends SceneTree
# HEROES PAGE: every hero on the stage, measured (the heroes1 review, R2). Opens the real Home on the Heroes tab with
# every hero owned, puts each hero in view and prints his pose's VISIBLE box (the painted pixels, not the canvas)
# against the column of faces, the rail, his name box and the card; a picture of each when HP_OUT is set.
#   sed 's/skybound_sim/skybound_sim_probe/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   HP_OUT=captures_review/x godot --path . --script res://tools/dev/heroes_probe.gd ; rm override.cfg
# Ends with "HPROBE OK" or "HPROBE FAIL n". HP_ONLY=solstice,berg = only those heroes.

var _gp: Control
var _fails := 0
var _used := {}

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("heroes_probe.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var owned: Array = []
	var levels := {}
	var tiers := {}
	for id in Heroes.pool():
		if OS.get_environment("HP_LOCKED") != "1" or ["rook", "sparks"].has(String(id)):   # HP_LOCKED=1: only two owned, the rest stand locked
			owned.append(String(id))
		levels[String(id)] = 8
		tiers[String(id)] = 1
	levels["rook"] = 20   # at his cap: the card shows ASCEND
	tiers["rook"] = 2
	var s := {"hints_on": false, "stage_unlocked": 30, "selected_stage": 26, "coins": 90000, "crystals": 300, "pilot_xp": 200000,
		"hero": {"selected": "rook", "owned": owned, "levels": levels, "tiers": tiers, "shards": {"rook": 99}}}
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(s))
	out.close()
	root.set_meta("hub_tab", "NavGear")
	change_scene_to_file("res://hub.tscn")
	_run.call_deferred()

func _by_script(n: Node, file: String) -> Node:
	var sc: Script = n.get_script()
	if sc != null and sc.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _wait(n: int) -> void:
	for i in n:
		await process_frame

# the painted part of a pose picture, as fractions of its canvas
func _used_of(path: String) -> Rect2:
	if not _used.has(path):
		var tex: Texture2D = load(path)
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		var u := img.get_used_rect()
		_used[path] = Rect2(float(u.position.x) / img.get_width(), float(u.position.y) / img.get_height(), float(u.size.x) / img.get_width(), float(u.size.y) / img.get_height())
	return _used[path]

func _pose_box(sc: Control) -> Rect2:
	var path := String(sc.get("_pose_path"))
	if path == "" or path == "~" or sc.get("_pose") == null:
		return Rect2()
	var span: Vector2 = sc.get("_pose_span")
	var canvas_h: float = float(sc.pose_h) / maxf(span.y - span.x, 0.05)
	var cw: float = float(sc.pose_w)
	var plat: Control = sc.plat
	var feet := Vector2(sc.size.x * 0.5, plat.feet_y() - 2.0 + canvas_h * (1.0 - span.y))
	var u := _used_of(path)
	var local := Rect2(feet.x - cw * 0.5 + cw * u.position.x, feet.y - canvas_h + canvas_h * u.position.y, cw * u.size.x, canvas_h * u.size.y)
	return Rect2(sc.global_position + local.position, local.size)

func _run() -> void:
	await _wait(50)
	_gp = _by_script(root, "gear.gd") as Control
	if _gp == null:
		print("HPROBE FAIL: no Heroes page")
		quit(1)
		return
	var vh: float = root.get_visible_rect().size.y
	var outd := OS.get_environment("HP_OUT")
	var only := OS.get_environment("HP_ONLY").split(",", false)
	var stage := _gp.find_child("HeroStage", true, false) as Control
	var colm := _gp.find_child("HeroColumnList", true, false) as Control
	var nameb := _gp.find_child("HeroNameBox", true, false) as Control
	var panel: Control = _gp.get("_hero_panel")
	var sc: Control = _gp.get("_showcase")
	var rail_x := 99999.0
	for nm in ["WeaponRail", "StatsRail", "LoadoutBtn", "AbilityRail", "CardsRail", "TalentsRail"]:
		var r := _gp.find_child(nm, true, false) as Control
		if r != null and r.is_visible_in_tree():
			rail_x = minf(rail_x, r.get_global_rect().position.x + (r.size.x - float(_gp.RAIL_SQ)) * 0.5)   # the lit square of a rail button
	var dock := _by_script(root, "nav_dock.gd") as Control
	var dock_y: float = dock.get_global_rect().position.y if dock != null else vh
	print("HPROBE screen %d: stage %s, column right %.0f, rail left %.0f, bottom bar top %.0f" % [int(vh), str(stage.get_global_rect()), colm.get_global_rect().end.x, rail_x, dock_y])
	var base := {}
	for id in Heroes.pool():
		var hid := String(id)
		if not only.is_empty() and not only.has(hid):
			continue
		_gp.call("_tap_hero", hid)
		await _wait(14)
		var box := _pose_box(sc)
		var face_r: float = colm.get_global_rect().position.x + (float(_gp.COL_W) + float(_gp.COL_FACE)) * 0.5 + 3.0   # a face with its selection outline
		var elc := _gp.find_child("HeroElement", true, false) as Control   # the chip row under his name (the box itself has air under it)
		var name_b: float = (elc.get_global_rect().get_center().y + 15.0) if elc != null and elc.is_visible_in_tree() else nameb.get_global_rect().end.y   # (the chip is drawn 30 tall inside its finger area)
		var card_t: float = panel.get_global_rect().position.y
		var btn: Control = _gp.get("_level_btn")
		var btn_b: float = btn.get_global_rect().end.y if btn != null and btn.is_visible_in_tree() else 0.0
		var feet_g: float = sc.global_position.y + (sc.plat as Control).feet_y()
		var bad: Array = []
		if box.size.x > 0.0:
			if box.position.x < face_r:
				bad.append("over the faces by %.0f" % (face_r - box.position.x))
			if box.end.x > rail_x:
				bad.append("over the rail by %.0f" % (box.end.x - rail_x))
			if box.position.y < name_b:
				bad.append("over his name by %.0f" % (name_b - box.position.y))
			if box.end.y > card_t:
				bad.append("over the card by %.0f" % (box.end.y - card_t))
		else:
			bad.append("no pose picture")
		if btn_b > dock_y + 0.5:
			bad.append("button under the bottom bar by %.0f" % (btn_b - dock_y))
		for bn in ["RecruitButton", "UnlockGo"]:   # a locked hero's card: its one button over the bar too
			var lb := _gp.find_child(bn, true, false) as Control
			if lb != null and lb.is_visible_in_tree() and lb.get_global_rect().end.y > dock_y + 0.5:
				bad.append("%s under the bottom bar by %.0f" % [bn, lb.get_global_rect().end.y - dock_y])
		if base.is_empty():
			base = {"feet": feet_g, "name": nameb.global_position.y, "card": card_t}
		elif absf(feet_g - float(base.feet)) > 0.5 or absf(nameb.global_position.y - float(base.name)) > 0.5 or absf(card_t - float(base.card)) > 0.5:
			bad.append("SHIFT feet %.1f name %.1f card %.1f" % [feet_g - float(base.feet), nameb.global_position.y - float(base.name), card_t - float(base.card)])
		_fails += bad.size()
		print("HPROBE %-9s %s pose %3.0f x %3.0f at x %3.0f..%3.0f y %3.0f..%3.0f | name ends %3.0f feet %3.0f card %3.0f button ends %3.0f %s" % [hid, String(btn.text) if btn != null else "", box.size.x, box.size.y,
			box.position.x, box.end.x, box.position.y, box.end.y, name_b, feet_g, card_t, btn_b, ("  << " + ", ".join(bad)) if not bad.is_empty() else ""])
		if outd != "":
			DirAccess.make_dir_recursive_absolute(outd)
			root.get_texture().get_image().save_png("%s/h%d_%s.png" % [outd, int(vh), hid])
	if OS.get_environment("HP_TOUCH") == "1":
		await _touch_pass()
	print("HPROBE OK" if _fails == 0 else "HPROBE FAIL %d" % _fails)
	quit(0 if _fails == 0 else 1)

# HP_TOUCH=1 (with HP_LOCKED=1): the touch areas the touch audit never reaches (it opens Heroes on the equipped hero):
# a viewed hero (the Equip pill, the part chip), a locked hero's card, the All heroes drawer, the Ascend sheet.
# Under 50 x 50 = SMALL.
const TA := preload("res://tools/dev/touch_audit.gd")
func _touch(tag: String) -> void:
	var vp := root.get_visible_rect()
	var n := 0
	for x in _gp.find_children("*", "Control", true, false):
		var c := x as Control
		if not c.is_visible_in_tree() or not TA.pressable(c):
			continue
		var r := c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0 or r.end.x <= 1.0 or r.position.x >= vp.end.x - 1.0 or r.end.y <= 0.0 or r.position.y >= vp.end.y:
			continue
		var tr: Rect2 = TA.touch_rect(c)
		if tr.size.x >= 49.99 and tr.size.y >= 49.99:
			continue
		n += 1
		_fails += 1
		print("HPROBE SMALL %-14s %3.0f x %-3.0f (looks %.0f x %.0f) %s '%s' %s" % [tag, tr.size.x, tr.size.y, r.size.x, r.size.y, c.get_class(), TA.words(c), String(_gp.get_path_to(c)).right(70)])
	print("HPROBE touch %-14s %d small" % [tag, n])

func _touch_pass() -> void:
	_touch("equipped")
	_gp.call("_tap_hero", "sparks")
	await _wait(14)
	_touch("viewed")
	_gp.call("_tap_hero", "orbit")
	await _wait(14)
	_touch("locked")
	_gp.call("_tap_hero", "rook")
	await _wait(14)
	_gp.call("_all_heroes")
	await _wait(40)
	_touch("drawer")
	((_gp.get("_coll") as Dictionary).close as Callable).call()
	await _wait(40)
	_gp.call("_level_sheet")
	await _wait(40)
	_touch("ascend sheet")
	if is_instance_valid(_gp.get("_lvl_layer")):
		(_gp.get("_lvl_layer") as Node).queue_free()
	await _wait(10)
