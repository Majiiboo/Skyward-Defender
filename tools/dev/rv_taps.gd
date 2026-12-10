extends "res://tools/dev/tap_storm.gd"
# THE REVIEWER'S TAPS for pn_menus (REVIEW-pn_menus.md "Review"): what a thumb can do WHILE a bar tap waits for its
# page to be read from disk, and at the edges of the bar's new touch area. Same needs as tap_storm.gd (a window, an
# override.cfg with its own save folder). Env: TS_SAVE, RV_OUT (folder for pictures, default captures_review/rv_pn_menus).
#   WAIT+POP    Heroes tapped in Home's first third of a second, then Gifts on Home while the page is still coming
#   WAIT+TAB    Heroes, then Store on the bar while waiting: Store must be the page at the end (the later tap wins)
#   WAIT+FIGHT  Heroes, then FIGHT while waiting: no fight starts, no Fuel is taken, Heroes opens
#   DRAG        down on one tab's name, lifted on another's: nothing opens
#   TWICE       the same name tapped twice, 3 frames apart: the page is built once
#   EDGES       the gap between two columns, the very bottom of the bar, far left / right: which tab opens

var _out := "captures_review/rv_pn_menus"

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	root.get_texture().get_image().save_png("res://%s/%s.png" % [_out, nm])

func _fresh_home(wait: int) -> void:
	(load("res://hub.gd") as GDScript).set("_packed", {})
	await _home(wait)
	await _clear_popups()

func _slot(tab: String) -> Rect2:
	return ((_hub.call("_nav_btn", tab) as Control).get_parent() as Control).get_global_rect()

func _name_at(tab: String) -> Vector2:
	var r := _slot(tab)
	return r.position + r.size * Vector2(0.5, 1.22)

func _until_view(tab: String, frames: int = 900) -> bool:
	for i in frames:
		if String(_hub.get("_current_view_name")) == tab and _page() != null and not bool(_hub.get("_transitioning")):
			return true
		await process_frame
	return false

func _state() -> String:
	return "view=%s page=%s transitioning=%s popup=%s modals=%d" % [_hub.get("_current_view_name"), _page() != null, _hub.get("_transitioning"), _hub.call("_popup_open"), (_hub.call("_modals_up") as Array).size()]

func _run() -> void:
	if OS.get_environment("RV_OUT") != "":
		_out = OS.get_environment("RV_OUT")
	var tag := OS.get_environment("RV_TAG")
	var bad := 0
	if OS.get_environment("RV_MOMENT") != "1":   # (only the first case of a run finds the pages unread: RV_MOMENT=1 runs WAIT+MOMENT in its place)
		await _fresh_home(20)
		var gifts := _hub.find_child("GiftsButton", true, false) as Button
		await _tap((_hub.call("_nav_btn", "NavGear") as Control).get_global_rect().get_center())
		await _frames(6)
		var waiting := bool(_hub.get("_transitioning")) and _page() == null
		if gifts != null and gifts.is_visible_in_tree():
			await _tap(gifts.get_global_rect().get_center())
		await _frames(20)
		var mid := _state()
		await _shot("wait_pop_mid" + tag)
		for i in 900:
			if not bool(_hub.get("_transitioning")):
				break
			await process_frame
		await _frames(60)
		await _shot("wait_pop_end" + tag)
		var pop_and_page: bool = _page() != null and (bool(_hub.call("_popup_open")) or (_hub.call("_modals_up") as Array).size() > 0)
		print("WAIT+POP   was waiting=%s gifts=%s | mid: %s | end: %s%s" % [waiting, gifts != null, mid, _state(), "   <-- a pop-up over a page that came under it" if pop_and_page else ""])
		if pop_and_page or bool(_hub.get("_transitioning")):
			bad += 1
	else:   # WAIT+MOMENT: Home's own arrival moment comes up while the tap waits: it stays over HOME, the tap gives way
		await _fresh_home(20)
		await _tap((_hub.call("_nav_btn", "NavGear") as Control).get_global_rect().get_center())
		await _frames(6)
		var was_waiting: bool = bool(_hub.get("_transitioning")) and _page() == null
		_hub.call("_hero_gift_moment")
		for i in 900:
			if not bool(_hub.get("_transitioning")):
				break
			await process_frame
		await _frames(60)
		await _shot("wait_moment_end" + tag)
		var home_kept: bool = _page() == null and (_hub.call("_modals_up") as Array).size() == 1 and not bool(_hub.get("_transitioning")) and (_hub.get("_nav_queued") as Array).is_empty()
		print("WAIT+MOMENT was waiting=%s: %s (%s)" % [was_waiting, "the moment stays over Home, no page under it" if home_kept else "WRONG", _state()])
		if not home_kept or not was_waiting:
			bad += 1
		await _clear_popups()
		await _tap(_name_at("NavGear"))   # and the bar is alive after it
		if not await _until_view("NavGear"):
			print("  WRONG: the bar is dead after the moment")
			bad += 1
	# ---- WAIT+TAB ----
	await _fresh_home(20)
	await _tap((_hub.call("_nav_btn", "NavGear") as Control).get_global_rect().get_center())
	await _frames(6)
	await _tap(_name_at("NavStore"))
	var ok := await _until_view("NavStore")
	await _frames(40)
	print("WAIT+TAB   Heroes then Store while waiting: %s (%s)" % ["Store is open" if ok and String(_hub.get("_current_view_name")) == "NavStore" else "WRONG", _state()])
	if not ok:
		bad += 1
	# ---- WAIT+FIGHT ----
	await _fresh_home(20)
	var fuel0 := int(Energy.update(Progress.read()))
	var fight: Button = null
	for n in _hub.find_children("*", "Button", true, false):
		if n is PlayReactor and (n as Control).is_visible_in_tree():
			fight = n
	await _tap((_hub.call("_nav_btn", "NavGear") as Control).get_global_rect().get_center())
	await _frames(6)
	if fight != null:
		await _tap(fight.get_global_rect().get_center())
	var up := await _until_view("NavGear")
	await _frames(60)
	var still_home_scene: bool = current_scene == _hub and is_instance_valid(_hub)
	var fuel1 := int(Energy.update(Progress.read()))
	print("WAIT+FIGHT fight button=%s: Heroes open=%s, still the menu=%s, Fuel %d -> %d" % [fight != null, up, still_home_scene, fuel0, fuel1])
	if not up or not still_home_scene or fuel0 != fuel1:
		bad += 1
	# ---- DRAG ----
	await _home()
	var a := _name_at("NavGear")
	var b := _name_at("NavModes")
	await _tap(a, b - a)
	await _frames(45)
	var none: bool = String(_hub.get("_current_view_name")) == "" or _page() == null
	print("DRAG       down on HEROES' name, up on MODES' name: %s (%s)" % ["nothing opens" if none else "WRONG", _state()])
	if not none:
		bad += 1
	# ---- TWICE ----
	await _tap(_name_at("NavQuests"))
	await _frames(3)
	await _tap(_name_at("NavQuests"))
	await _until_view("NavQuests")
	var first_page := _page()
	await _frames(60)
	var same: bool = _page() == first_page and String(_hub.get("_current_view_name")) == "NavQuests"
	print("TWICE      QUESTS' name tapped twice: %s" % ("one page, built once" if same else "WRONG: built again"))
	if not same:
		bad += 1
	await _shot("bar_quests_open" + tag)
	# ---- EDGES ----
	_open("NavBattle")
	await _frames(60)
	var bar := (_hub.get_node("NavBar") as Control).get_global_rect()
	var sg := _slot("NavGear")
	var sb := _slot("NavBattle")
	var spots := {
		"the gap between HEROES and FIGHT, nearer HEROES": Vector2(sg.end.x + (sb.position.x - sg.end.x) * 0.25, sg.get_center().y),
		"the very bottom of the bar under MODES": Vector2(_slot("NavModes").get_center().x, bar.end.y - 2.0),
		"the far left end of the bar": Vector2(bar.position.x + 3.0, sg.get_center().y),
		"the far right end of the bar": Vector2(bar.end.x - 3.0, sg.get_center().y),
		"2 units above the bar over QUESTS": Vector2(_slot("NavQuests").get_center().x, bar.position.y - 2.0),
	}
	print("EDGES      bar %s, slots %.0f wide, %.0f apart" % [bar, sg.size.x, sb.position.x - sg.end.x])
	for sp in spots:
		await _tap(spots[sp])
		await _frames(50)
		var nm := String(_hub.get("_current_view_name"))
		print("  %-48s at %s -> %s" % [sp, spots[sp], nm if nm != "" and _page() != null else "nothing"])
		_open("NavBattle")
		await _frames(60)
	await _shot("bar_home" + tag)
	print("RV TAPS: %d wrong" % bad)
	quit(0)
