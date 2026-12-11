extends SceneTree
# THE FIRST MINUTES, DRIVEN LIKE A FINGER (review 1 of the first minutes, 10 Dec 2026). Opens Home (or a fight) on a
# made-up or brand-new save and works through a PLAN: real presses on the window where the guided walk's lit control,
# a card, BUILD, SKIP or a bar button stands, the phone's Back, a fight flown to a win or left to be lost, and a
# picture of the screen at any moment. The save is kept between runs unless asked, so "close the game here, open it
# again" is two runs. Needs an override.cfg with its own save folder (it stops without one). Run with a window (not
# --headless) for pictures.
#   RW_FRESH=1 (no save at all), RW_SAVE=file.json, RW_PATCH='{"reduce_motion":true}', RW_SCENE (default hub.tscn),
#   RW_OUT=captures_review/rv_fm1/name (folder + prefix of the pictures), RW_SPEED=3 (the fight's clock, not the menus'),
#   RW_SLOW=1.0 (a slow thumb in a fight this tool flies: px a frame; 6 when unset)
#   RW_FILM=20 (review 2: a picture every 20 frames into RW_OUT, named by frame and plan step; a film to cut into a contact sheet)
#   RW_PLAN="step;step;..." with:
#     wait:N            N frames
#     shot:name         a picture
#     state             one line: the save's first-minutes keys, the walk's step, what is lit, the pop-ups up
#     hole              wait for the walk to light a control, then press it     (holewait = wait only)
#                       hole:pad = wait until the PAD itself is lit (not the bar on the way to it); hole:fight etc. = that step
#     skip              press the walk's SKIP
#     gtab:1            press the Heroes page's tab 1 (Base), once the page is there
#     play              press Home's FIGHT button
#     name:Node         press the Control of that name (First_armory, FirstBuildGo, FirstChoose, FmBuild, NavStore ...)
#     name2:Node        press it twice, two frames apart (a fast double tap)
#     text:Words        press the visible Button whose text starts with Words
#     tap:x:y           press there
#     back              the phone's Back
#     scene:battle      wait until that scene is the one on show (battle / hub)
#     fight:win         fly the fight to its end card (steers at the lowest bug, takes the first card, taps the core
#                       when the lesson waits)        fight:lose = stand still and take the base down
#     fight:lesson      fly until the lesson waits (the world slowed), then stop there (no tap)
#     fight:nolesson    win it without ever tapping the core (bugs low on the screen are removed by the tool; its
#                       kills pay coins, so do not read the wallet after it)
#     fight:auto        let the game's own AUTO fly it to the end
#     core              press the core (a real press)
#     quit              stop here (the save stays: "the game was closed")
# Prints lines starting with "RW".

var _plan: PackedStringArray = PackedStringArray()
var _at := 0
var _f := 0          # frames in this step
var _frames := 0
var _out := ""
var _release: Array = []   # [frame, pos]
var _presses: Array = []   # [frame, pos]
var _hx := -1.0
var _lesson_seen := false
var _reach_max := 0
var _sh_min := 1.0
var _hull_min := 1.0
var _hp_min := 1.0
var _film := int(OS.get_environment("RW_FILM")) if OS.get_environment("RW_FILM") != "" else 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_fm_drive.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var sv := OS.get_environment("RW_SAVE")
	if OS.get_environment("RW_FRESH") == "1" or sv != "":
		for f in ["skybound_save.json", "skybound_save.bak", "skybound_save.tmp", "skybound_save.bak.tmp"]:
			if FileAccess.file_exists("user://" + f):
				DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + f))
	var d: Dictionary = {}
	if sv != "":
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(sv))
		if typeof(got) == TYPE_DICTIONARY:
			d = got
	elif FileAccess.file_exists("user://skybound_save.json"):
		var kept: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://skybound_save.json"))
		if typeof(kept) == TYPE_DICTIONARY:
			d = kept
	var patch: Variant = JSON.parse_string(OS.get_environment("RW_PATCH")) if OS.get_environment("RW_PATCH") != "" else null
	if typeof(patch) == TYPE_DICTIONARY:
		d.merge(patch as Dictionary, true)
	for k in OS.get_environment("RW_DROP").split(",", false):   # (review of fmb) RW_DROP=fm: keys taken OUT of the save ("a save of an old build")
		d.erase(k)
	if sv != "" or typeof(patch) == TYPE_DICTIONARY:
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(JSON.stringify(d))
		out.close()
	_plan = OS.get_environment("RW_PLAN").split(";", false)
	_out = OS.get_environment("RW_OUT")
	if _out != "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out.get_base_dir()))
	var scene := OS.get_environment("RW_SCENE")
	change_scene_to_file(scene if scene != "" else "res://hub.tscn")

func _save() -> Dictionary:
	var s: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://skybound_save.json")) if FileAccess.file_exists("user://skybound_save.json") else null
	return s as Dictionary if typeof(s) == TYPE_DICTIONARY else {}

func _press_at(at: Vector2) -> void:
	_presses.append([_frames + 1, at])
	_release.append([_frames + 3, at])

func _ev(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	root.push_input(e)

func _walk() -> Node:
	var sc := current_scene
	if sc != null and sc.has_meta("guide_walk") and is_instance_valid(sc.get_meta("guide_walk")):
		return sc.get_meta("guide_walk")
	return null

func _find(n: Node, nm: String) -> Control:
	if n == null:
		return null
	var c := n.find_child(nm, true, false)
	return c as Control if c is Control and (c as Control).is_visible_in_tree() else null

func _find_text(n: Node, text: String) -> Button:
	if n == null or n.is_queued_for_deletion():
		return null
	if n is Button and (n as Button).is_visible_in_tree() and String((n as Button).text).begins_with(text):
		return n as Button
	for ch in n.get_children():
		var f := _find_text(ch, text)
		if f != null:
			return f
	return null

func _state() -> String:
	var s := _save()
	var sc := current_scene
	var line := "scene=%s su=%s fm=%s pick=%s walks=%s base=%s coins=%s taught=%s seen_new=%s gift_box=%s" % [
		String(sc.scene_file_path).get_file() if sc != null else "-", str(s.get("stage_unlocked", "-")), str(s.get("fm", "-")), str(s.get("fm_pick", "-")),
		str(s.get("walks", "-")), str(Dictionary(s.get("base", {})).get("levels", "-")), str(s.get("coins", "-")), str(s.get("core_taught", "-")),
		str(s.get("seen_new", "-")), str(s.get("box_gift_day", "-"))]
	var w := _walk()
	if w != null:
		var dims := 0
		for d in w._dims:
			if (d as Control).visible:
				dims += 1
		line += "  WALK step=%s hole=%s dims=%d skip=%s" % [w.step_id(), str(Rect2i(w._hole)), dims, str(w._skip.visible)]
	else:
		line += "  WALK none"
	if sc != null and "_current_view_name" in sc:
		line += "  view=%s" % str(sc._current_view_name)
	var ups: Array = []
	for g in ["kit_modal", "sheet_cover"]:
		for n in get_nodes_in_group(g):
			if not ups.has(String(n.name)):
				ups.append(String(n.name))
	return line + "  up=" + str(ups)

func _shot(nm: String) -> void:
	if _out == "" or DisplayServer.get_name() == "headless":
		return
	var img := root.get_texture().get_image()
	img.save_png("res://%s_%s.png" % [_out, nm])

func _next() -> void:
	_at += 1
	_f = 0

func _battle() -> Node:
	var sc := current_scene
	return sc if sc != null and String(sc.scene_file_path).ends_with("battle.tscn") and "waves" in sc and not sc.waves.is_empty() else null

func _core_pos(b: Node) -> Vector2:
	return (b as Node2D).get_global_transform() * (b._core_eye() as Vector2) + Vector2(0, float(b._safe_top))

# one frame of a fight flown by this tool; true = it is over (an end card is up)
func _fly(b: Node, how: String) -> bool:
	if b.game_over or (b.stage_cleared and b._end_panel != null and b._end_panel.visible):
		return b._end_panel != null and b._end_panel.visible
	if b.picking and not b.paused:
		var offer: Array = b._offer()
		if not offer.is_empty() and _f % 20 == 0:
			b._pick_card(offer[0])
		return false
	if b._supply_open:
		b._supply_pick(0)
	if int(b._lesson) == 3:   # (the first-minutes lesson, or an older save's on stage 1)
		if not _lesson_seen:
			_lesson_seen = true
			print("RW the lesson waits at %.1f s: wave %d of %d, bugs in reach %d, on screen %d, pulse gift %s" % [float(b.time_alive), int(b.wave_index) + 1, b.waves.size(), int(b._fm_in_reach()), b.enemies.size(), str(b._fm_gift)])
		if how == "lesson":
			return true
		if how == "win" and _f % 30 == 0 and not b.auto_on:
			_press_at(_core_pos(b))
	_reach_max = maxi(_reach_max, int(b._fm_in_reach()))
	_sh_min = minf(_sh_min, float(b.shield) / maxf(float(b.shield_max), 1.0))
	_hull_min = minf(_hull_min, float(b.hull) / maxf(float(b.hull_max), 1.0))
	_hp_min = minf(_hp_min, float(b.pilot_hp) / maxf(float(b.pilot_hp_max), 1.0))
	if how == "auto":
		b.dragging = false
		return false
	if how == "lose":
		b.dragging = false
		if b.time_alive > 3.0 and not b.game_over:   # (the base is taken down by the game's own damage path)
			b.shield = 0.0
			b.hull = minf(float(b.hull), 1.0)
			b.pilot_hp = minf(float(b.pilot_hp), 1.0)
		return false
	if how == "nolesson":
		for e in b.enemies.duplicate():
			if float(e.pos.y) > 80.0 and not b._is_boss(e) and e.type != "crate" and b.enemies.has(e):
				b._kill(e)
	var low: Dictionary = {}
	for e in b.enemies:
		if low.is_empty() or float(e.pos.y) > float(low.pos.y):
			low = e
	if not low.is_empty():
		_hx = float(low.pos.x)
	b.dragging = true
	if _hx >= 0.0:
		var spd: float = float(OS.get_environment("RW_SLOW")) if OS.get_environment("RW_SLOW") != "" else 6.0   # (RW_SLOW=1.2: a slow thumb, px a frame)
		b._drag_by(Vector2(clampf(_hx - float(b.soldier_pos.x), -spd, spd), 0))
	return false

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_frames += 1
	if _film > 0 and _frames % _film == 0 and _out != "" and DisplayServer.get_name() != "headless":
		root.get_texture().get_image().save_png("res://%s_f%05d_%s.png" % [_out, _frames, (String(_plan[_at]).replace(":", "-") if _at < _plan.size() else "end")])
	for p in _presses.duplicate():
		if int(p[0]) <= _frames:
			_ev(p[1], true)
			_presses.erase(p)
	for r in _release.duplicate():
		if int(r[0]) <= _frames:
			_ev(r[1], false)
			_release.erase(r)
	if _at >= _plan.size():
		if _presses.is_empty() and _release.is_empty():
			print("RW END  ", _state())
			quit()
		return false
	_f += 1
	var step := String(_plan[_at])
	var op := step.get_slice(":", 0)
	var arg := step.get_slice(":", 1) if step.contains(":") else ""
	var sc := current_scene
	match op:
		"wait":
			if _f >= int(arg):
				_next()
		"shot":
			if _f >= 2:
				_shot(arg)
				_next()
		"state":
			print("RW %-10s %s" % [OS.get_environment("RW_TAG"), _state()])
			_next()
		"hole", "holewait":
			var w := _walk()
			var lit: bool = w != null and Rect2(w._hole).size != Vector2.ZERO and (w._dims[0] as Control).visible or (w != null and Rect2(w._hole).size != Vector2.ZERO and bool(w._step().get("soft", false)))
			if lit and arg == "pad":   # hole:pad / holewait:pad = the pad itself is lit (not the bar's button on the way to it)
				lit = w.step_id() == "pad" and Rect2(w._hole).position.y < 600.0 and not bool(sc.get("_transitioning"))
			elif lit and arg != "":
				lit = w.step_id() == arg
			if lit and _f >= 20:
				var hr := Rect2((w as Control).get_global_transform() * Rect2(w._hole).position, Rect2(w._hole).size)
				print("RW hole %s at %s (%s)" % [w.step_id(), str(Rect2i(hr)), "pressed" if op == "hole" else "seen"])
				if op == "hole":
					_press_at(hr.get_center())
				_next()
			elif _f > 600:
				print("RW TIMEOUT %s  %s" % [step, _state()])
				_next()
		"skip":
			var w2 := _walk()
			if w2 != null and w2._skip.visible:
				_press_at((w2._skip as Control).get_global_rect().get_center())
				print("RW skip pressed at step ", w2.step_id())
				_next()
			elif _f > 300:
				print("RW TIMEOUT skip (no walk or no SKIP)  ", _state())
				_next()
		"name", "name2", "text":
			var c: Control = _find(root, arg) if op != "text" else _find_text(root, arg)
			if c != null and _f >= 4:
				var at := c.get_global_rect().get_center()
				_press_at(at)
				if op == "name2":
					_presses.append([_frames + 4, at])
					_release.append([_frames + 6, at])
				print("RW press %s at %s (disabled %s)" % [arg, str(Vector2i(at)), str((c as Button).disabled) if c is Button else "-"])
				_next()
			elif _f > 300:
				print("RW TIMEOUT %s (not on show)  %s" % [step, _state()])
				_next()
		"tap":
			_press_at(Vector2(float(step.get_slice(":", 1)), float(step.get_slice(":", 2))))
			_next()
		"back":
			root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			print("RW back")
			_next()
		"scene":
			if sc != null and String(sc.scene_file_path).get_file().begins_with(arg) and _f >= 10:
				_next()
			elif _f > 900:
				print("RW TIMEOUT %s  %s" % [step, _state()])
				_next()
		"gtab":   # the Heroes page's tab n (1 = Base), once the page is on show
			var gv: Node = sc.get("_current_view") if sc != null and "_current_view" in sc else null
			var tb: Control = gv.call("walk_tab", int(arg)) if gv != null and is_instance_valid(gv) and gv.has_method("walk_tab") and not bool(sc.get("_transitioning")) else null
			if tb != null and tb.is_visible_in_tree() and _f >= 10:
				_press_at(tb.get_global_rect().get_center())
				print("RW press Heroes tab %s at %s" % [arg, str(Vector2i(tb.get_global_rect().get_center()))])
				_next()
			elif _f > 900:
				print("RW TIMEOUT gtab  ", _state())
				_next()
		"play":
			var pb: Control = sc.call("_walk_play") if sc != null and sc.has_method("_walk_play") else null
			if pb != null and pb.is_visible_in_tree() and _f >= 4:
				_press_at(pb.get_global_rect().get_center())
				print("RW press FIGHT at ", Vector2i(pb.get_global_rect().get_center()))
				_next()
			elif _f > 300:
				print("RW TIMEOUT play  ", _state())
				_next()
		"core":
			var b0 := _battle()
			if b0 != null:
				_press_at(_core_pos(b0))
			_next()
		"fight":
			var b := _battle()
			if b == null:
				if _f > 900:
					print("RW TIMEOUT fight (no fight on show)  ", _state())
					_next()
				return false
			if OS.get_environment("RW_SPEED") != "":
				b.game_speed = float(OS.get_environment("RW_SPEED"))
			if _f == 1:
				_lesson_seen = false
				_reach_max = 0
				_sh_min = 1.0
				_hull_min = 1.0
				_hp_min = 1.0
				print("RW fight starts: stage %d  sleep %.0f  dark %.0f  core tap off %s  lesson state %d  slots %s  auto %s" % [int(b.stage), float(b._fm_sleep), float(b._fm_dark), str(b._fm_off), int(b._lesson), str(b._base_slots), str(b.auto_on)])
			if _fly(b, arg) or _f > 60 * 400:
				var btns: Array = []
				_buttons(b._end_panel, btns)
				print("RW fight over: stage %d  won %s  lost %s  time %.0f s  lesson came %s  most bugs in reach %d  lowest shield %.0f%% hull %.0f%% hero %.0f%%  core tap off %s  dark %.2f  taps %d  end buttons %s" % [int(b.stage), str(b.stage_cleared), str(b.game_over), float(b.time_alive), str(_lesson_seen), _reach_max, 100.0 * _sh_min, 100.0 * _hull_min, 100.0 * _hp_min, str(b._fm_off), float(b._fm_dark), int(b._core_taps), str(btns)])
				_next()
		"quit":
			print("RW QUIT  ", _state())
			quit()
		_:
			print("RW unknown step ", step)
			_next()
	return false

func _buttons(n: Node, out: Array) -> void:
	if n == null or n.is_queued_for_deletion():
		return
	if n is Button and (n as Button).is_visible_in_tree() and String((n as Button).text) != "":
		out.append(String((n as Button).text))
	for ch in n.get_children():
		_buttons(ch, out)
