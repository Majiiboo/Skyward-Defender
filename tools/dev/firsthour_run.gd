extends SceneTree
# FIRST HOUR, SEEN (2026-12-07; FIRST-HOUR-2026-12-07.md's run, kept as a tool for REVIEW-firsthour.md): a brand-new save
# walked through the real game. Title, then Home after every stage 1..LAST (the fight started by Home's own PLAY, played
# by the autopilot, a loss taken as a win through battle.gd _dbg_win), pictures at the stages the audit asks for, every
# unlock moment captured then dismissed the way the phone's Back does (AppGuard). Windowed, with its own save folder:
#   sed 's/skybound_sim/skybound_sim_fhrun/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   godot --path . --script res://tools/dev/firsthour_run.gd   (FH_OUT = the picture folder; rm override.cfg after)
# The save it starts from is wiped first (a new player), so it refuses to run without override.cfg.
var OUT := ""
const SHOW := [0, 1, 2, 3, 4, 5, 6, 7, 10, 11, 12, 15]   # Home pictures after these stages (0 = first Home)
const PAGES := [1, 7, 12]                              # Modes and Heroes too
const FIGHTS := [1, 3, 4, 5, 10]                       # a fight picture at the start of these stages
var LAST := 15   # FH_LAST=20: go further (the Fuel measure of REVIEW-fuelcap.md reads stages 5, 10, 15, 20)
const AG := preload("res://app_guard.gd")

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg")
		quit(1)
		return
	OUT = OS.get_environment("FH_OUT")
	if OS.get_environment("FH_LAST").is_valid_int():
		LAST = int(OS.get_environment("FH_LAST"))
	if OUT == "":
		OUT = ProjectSettings.globalize_path("res://captures_review/firsthour/run/")
	if not OUT.ends_with("/"):
		OUT += "/"
	DirAccess.make_dir_recursive_absolute(OUT + "saves")
	for f in ["user://skybound_save.json", "user://skybound_save.json.bak", "user://skybound_save.bak"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	_run()

func _wait(s: float) -> void:
	await create_timer(s).timeout

func shot(name: String) -> void:
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OUT + name + ".png")
	print("SHOT ", name)

func texts(node: Node, out: Array) -> void:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return
	if node is Label and (node as Label).text.strip_edges() != "":
		out.append((node as Label).text.replace("\n", " / "))
	elif node is RichTextLabel and (node as RichTextLabel).get_parsed_text().strip_edges() != "":
		out.append("~" + (node as RichTextLabel).get_parsed_text().replace("\n", " / "))
	elif node is Button and (node as Button).text.strip_edges() != "":
		out.append("[" + (node as Button).text.replace("\n", " / ") + "]")
	for c in node.get_children():
		texts(c, out)

func dump(tag: String) -> void:
	var t: Array = []
	texts(root, t)
	print("TEXT ", tag, " :: ", " | ".join(t))
	var tops: Array = []
	if current_scene:
		for c in current_scene.get_children():
			if c is Control and (c as Control).visible:
				tops.append(String(c.name))
	print("LAYERS ", tag, " :: ", ", ".join(tops))

func overlay() -> Control:
	# the top modal on Home / a page: a Moment, a sheet, a tour layer
	if current_scene == null:
		return null
	for i in range(current_scene.get_child_count() - 1, -1, -1):
		var c := current_scene.get_child(i) as Control
		if c == null or not c.visible or c.is_queued_for_deletion() or c.has_meta("closing"):
			continue
		var n := String(c.name)
		if n.begins_with("Moment") or c.has_meta("back") or c.is_in_group("sheet_cover") or n.contains("Tour") or n.contains("Popup") or n.contains("Sheet"):
			return c
	return null

func find_type(n: Node, script_name: String) -> Node:
	var s = n.get_script()
	if s != null and (s as Script).get_global_name() == script_name:
		return n
	for c in n.get_children():
		var f := find_type(c, script_name)
		if f != null:
			return f
	return null

func save_copy(tag: String) -> void:
	var src := FileAccess.open("user://skybound_save.json", FileAccess.READ)
	if src == null:
		return
	var dst := FileAccess.open(OUT + "saves/" + tag + ".json", FileAccess.WRITE)
	dst.store_string(src.get_as_text())

func home_visit(st: int, record: bool) -> void:
	change_scene_to_file("res://hub.tscn")
	await _wait(0.6)
	if record:
		await _wait(0.9)
		await shot("%d_home_open" % st)
		dump("%d_home_open" % st)
	else:
		await _wait(1.0)
	# every moment / sheet that pops up by itself: captured, then closed the way Back does
	var n := 0
	for k in 8:
		await _wait(0.9)
		var ov := overlay()
		if ov == null:
			continue
		n += 1
		print("POPUP ", st, " #", n, " ", ov.name)
		await _wait(1.2)
		await shot("%d_popup%d_%s" % [st, n, String(ov.name).to_lower()])
		dump("%d_popup%d" % [st, n])
		AG.close_top_sheet(current_scene)
		await _wait(0.6)
	if record:
		await _wait(0.5)
		await shot("%d_home" % st)
		dump("%d_home" % st)
		var mk: Dictionary = (load("res://hub.gd") as GDScript).call("home_marks", Progress.read())
		var lit: Array = []
		for k in mk:
			if bool(mk[k]):
				lit.append(k)
		print("MARKS ", st, " :: ", ", ".join(lit), "  | GOAL ", String(Goals.next(Progress.read()).get("text", "")), "  | FUEL ", Energy.update(Progress.read()))
		save_copy("after_%d" % st)

func tab(st: int, nav: String, tag: String) -> void:
	current_scene._on_nav_tap(nav, String(current_scene.NAV_PATHS[nav]))
	await _wait(2.2)
	var m := 0
	for k in 4:
		var ov := overlay()
		if ov != null and String(ov.name) != "View" :
			m += 1
			print("TABPOP ", st, " ", tag, " ", ov.name)
		await _wait(0.8)
	await shot("%d_%s" % [st, tag])
	dump("%d_%s" % [st, tag])
	# close anything on the tab, then Home again (a fresh visit next)

func find_btn(n: Node, text: String) -> Button:
	if n is Button and (n as Button).is_visible_in_tree() and String((n as Button).text).begins_with(text):
		return n as Button
	for c in n.get_children():
		var f := find_btn(c, text)
		if f != null:
			return f
	return null

const DT := 1.0 / 30.0
func sim(b: Node) -> String:
	# the fight played out by the game's own autopilot, 30 steps a frame (as modes_check.gd); cards: the first offered
	b.set_process(false)
	var frames := 0
	while frames < 900:
		frames += 1
		for i in 30:
			if b.paused and b.get("_brief_panel") != null:
				var lb := find_btn(b, "Launch")
				if lb:
					lb.pressed.emit()
			if b._supply_open:
				b._supply_pick(0)
			var g := 0
			while b.picking and not b._supply_open and g < 20:
				g += 1
				var off: Array = b._offer()
				if off.is_empty():
					break
				b._pick_card(String(off[0]))
			if int(b.get("_lesson")) == 3:
				b._core_tap()
			b.auto_on = true
			b.dragging = false
			b._process(DT)
			if b.game_over or b.stage_cleared:
				b.set_process(true)
				return "won" if b.stage_cleared else "lost"
		await process_frame
	b.set_process(true)
	return "timeout"

func fight(st: int) -> void:
	var r := find_type(current_scene, "PlayReactor")
	if r == null:
		print("NO PLAY BUTTON at stage ", st)
		change_scene_to_file("res://battle.tscn")
	else:
		(r as Button).pressed.emit()
	await _wait(1.4)
	if current_scene == null or not String(current_scene.scene_file_path).ends_with("battle.tscn"):
		await _wait(1.0)
		dump("%d_noplay" % st)
		await shot("%d_noplay" % st)
		if current_scene == null or not String(current_scene.scene_file_path).ends_with("battle.tscn"):
			print("FIGHT DID NOT START at stage ", st)
			change_scene_to_file("res://battle.tscn")
			await _wait(1.4)
	await _wait(2.0)
	if FIGHTS.has(st):
		await shot("%d_fight_brief" % st)
		dump("%d_fight_brief" % st)
	var lb := find_btn(current_scene, "Launch")
	if lb:
		lb.pressed.emit()
	if FIGHTS.has(st):
		await _wait(3.0)
		await shot("%d_fight_start" % st)
		dump("%d_fight_start" % st)
	var b := current_scene
	var res: String = await sim(b)
	print("FIGHT ", st, " ", res, " t=", int(b.time_alive), " kills=", int(b.kills))
	if res != "won":
		await _wait(2.0)
		await shot("%d_fight_%s" % [st, res])
		dump("%d_fight_%s" % [st, res])
		# a real player would try again: the win is taken through the fight's own end (as if the retry went well)
		change_scene_to_file("res://battle.tscn")
		await _wait(2.0)
		var lb2 := find_btn(current_scene, "Launch")
		if lb2:
			lb2.pressed.emit()
		await _wait(0.5)
		current_scene.call("_dbg_win")
	await _wait(3.5)
	if [1, 3, 5, 10, 12, 15].has(st):
		await shot("%d_fight_end" % st)
		dump("%d_fight_end" % st)

func follow_goal(st: int) -> void:
	# a player who does what Home's goal line says: levelling his hero (Heroes page) with the coins he has
	var s := Progress.read()
	var g := Goals.next(s)
	print("GOAL ", st, " :: ", String(g.get("text", "")))
	var h := Heroes.read(s)
	var id := Heroes.selected(h)
	var n := 0
	while n < 30 and Heroes.level_up(s, h, id):
		n += 1
	if n > 0:
		s["hero"] = Heroes.write(h)
		Progress.write(s)
		print("LEVELLED ", id, " +", n, " to Lv.", Heroes.level(h, id), " coins left ", int(s.get("coins", 0)))

func _run() -> void:
	# THE TITLE of a brand-new player
	change_scene_to_file("res://title.tscn")
	await _wait(1.0)
	await shot("0_title_1s")
	await _wait(3.0)
	await shot("0_title_4s")
	await _wait(3.0)
	await shot("0_title_7s")
	dump("0_title")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = Vector2(240, 700)
	e.global_position = e.position
	e.pressed = true
	root.push_input(e)
	var u := e.duplicate()
	u.pressed = false
	root.push_input(u)
	await _wait(3.0)
	print("AFTER TAP: ", current_scene.scene_file_path if current_scene else "none")
	await shot("0_after_title_tap")
	await home_visit(0, true)
	for st in range(1, LAST + 1):
		await fight(st)
		await home_visit(st, SHOW.has(st))
		print("FUELAT ", st, " ", Energy.update(Progress.read()), " pilot Lv.", Turrets.pilot_level(int(Progress.read().get("pilot_xp", 0))))
		if PAGES.has(st):
			await tab(st, "NavModes", "modes")
			await home_visit(st, false)
			await tab(st, "NavGear", "heroes")
			await home_visit(st, false)
		follow_goal(st)
	print("FH2 DONE")
	quit(0)
