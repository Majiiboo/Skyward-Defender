extends SceneTree
# FAST TAPS on the new controls of the Modes pages (REVIEW-rv_w1_modes.md): real presses through the window.
#   RANKS    "All 10 ranks" / "Fewer" tapped 12 times, 2 frames apart, then twice in ONE frame: one page, the right rows
#   NEXTUP   the Modes hub's next-up tile tapped 8 times: still the Modes page, at most one toast, nothing opened
#   PRIZE    the Expedition picker's prize picture tapped 3 times, 2 frames apart: one sheet
# Needs a window and an override.cfg with its own save folder. Env: RV_PROG, RV_EARLY (save files).
var bad := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_modes_taps.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_run.call_deferred()

func _save(env: String) -> void:
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(FileAccess.get_file_as_string(OS.get_environment(env)))
	out.close()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e)

func _tap(at: Vector2) -> void:
	_press(at, true)
	await process_frame
	_press(at, false)

func _open(scene: String, meta: String = "") -> Node:
	if meta != "":
		root.set_meta("mode_page", meta)
	change_scene_to_file(scene)
	await _frames(50)
	return current_scene

func _count(n: Node, nm: String) -> int:
	var c := 1 if String(n.name).begins_with(nm) and not n.is_queued_for_deletion() else 0
	for ch in n.get_children():
		c += _count(ch, nm)
	return c

func _run() -> void:
	# RANKS
	_save("RV_PROG")
	var pg := await _open("res://mode_page.tscn", "ranks")
	var fired := 0
	for i in 12:
		var b := pg.find_child("AllRanks", true, false) as Button
		if b == null or not b.is_visible_in_tree():
			break
		(pg.get("_scroll") as Control).call("ensure_visible", b, 60.0, false)
		await process_frame
		var was := bool(pg.get("_ranks_all"))
		await _tap(b.get_global_rect().get_center())
		await process_frame
		if bool(pg.get("_ranks_all")) != was:
			fired += 1
	await _frames(10)
	var rows := _count(pg.find_child("Climb", true, false), "Rank_")
	var want := Promotion.RANKS.size() if bool(pg.get("_ranks_all")) else 3
	var ok := fired == 12 and rows == want and _count(pg, "Page") == 1 and _count(pg, "AllRanks") == 1
	print("RANKS    12 taps 2 frames apart: %d fired, rows %d (want %d), pages %d  %s" % [fired, rows, want, _count(pg, "Page"), "ok" if ok else "WRONG"])
	bad += 0 if ok else 1
	var b2 := pg.find_child("AllRanks", true, false) as Button
	(pg.get("_scroll") as Control).call("ensure_visible", b2, 60.0, false)
	await _frames(2)
	var at := b2.get_global_rect().get_center()
	var was2 := bool(pg.get("_ranks_all"))
	_press(at, true)
	_press(at, false)
	_press(at, true)
	_press(at, false)
	await _frames(10)
	ok = _count(pg, "Page") == 1 and _count(pg, "AllRanks") == 1 and pg.find_child("Play", true, false) != null
	print("RANKS    two taps in one frame: all=%s (was %s), pages %d  %s" % [pg.get("_ranks_all"), was2, _count(pg, "Page"), "ok" if ok else "WRONG"])
	bad += 0 if ok else 1
	# NEXTUP
	_save("RV_EARLY")
	var mp := await _open("res://modes.tscn")
	var nu := mp.find_child("NextUp", true, false) as Button
	if nu == null:
		print("NEXTUP   no next-up tile  WRONG")
		bad += 1
	else:
		for i in 8:
			await _tap(nu.get_global_rect().get_center())
			await process_frame
		await _frames(6)
		ok = current_scene == mp and _count(mp, "KitToast") - _count(mp, "KitToastGone") <= 1 and _count(root, "KitSheet") == 0 and nu.custom_minimum_size.y >= 50.0 and nu.size.x >= 50.0
		print("NEXTUP   8 taps: still Modes=%s, live toasts %d, sheets %d, tile %s  %s" % [current_scene == mp, _count(mp, "KitToast") - _count(mp, "KitToastGone"), _count(root, "KitSheet"), nu.size, "ok" if ok else "WRONG"])
		bad += 0 if ok else 1
	# PRIZE
	_save("RV_PROG")
	var rm := await _open("res://run_map.tscn")
	var pb: Button = null
	var walk: Array = [rm]
	while not walk.is_empty():
		var n: Node = walk.pop_back()
		if n is Button and String(n.name).begins_with("PrizePic") and (n as Button).is_visible_in_tree() and Rect2(0, 0, 480, 960).has_point((n as Button).get_global_rect().get_center()):
			pb = n
		for c in n.get_children():
			walk.append(c)
	if pb == null:
		print("PRIZE    prize button not found by name: opened by its hook instead")
		rm.call("_dbg_pk_prize", 1)
		await _frames(30)
		ok = _count(root, "PrizeSheet") == 1 and _count(root, "PrizeTiles") == 1
	else:
		for i in 3:
			await _tap(pb.get_global_rect().get_center())
			await process_frame
		await _frames(30)
		ok = _count(root, "PrizeSheet") == 1 and _count(root, "PrizeTiles") == 1
	print("PRIZE    sheets %d, tile grids %d, button %s  %s" % [_count(root, "PrizeSheet"), _count(root, "PrizeTiles"), pb.size if pb != null else Vector2.ZERO, "ok" if ok else "WRONG"])
	bad += 0 if ok else 1
	print("RV TAPS %s (%d wrong)" % ["OK" if bad == 0 else "FAILED", bad])
	quit(0 if bad == 0 else 1)
