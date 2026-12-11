extends SceneTree
# THE REVIEWER'S TAPS for q_aim, "Aim for this" (REVIEW-rv_q_aim.md). Real touches through the window on the card
# book's Evolve tab, an evolution's sheet and its toggle, on three saves: an OLDER one (tools/dev/save_rich.json, made
# long before the aim existed), a FRESH one (no file at all) and a BROKEN one ("evo_aim" not a dictionary / naming
# nonsense). Needs a window and an override.cfg with its own save folder (+ [display] 480x960 lines).
#   godot --path . --script res://tools/dev/rv_aim.gd        RV_OUT = folder for pictures (captures_review/rv_q_aim)
# Prints one line a case and "RV_AIM OK" or "RV_AIM FAILED (n)".

var _out := "captures_review/rv_q_aim"
var _host: Control
var _bad := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_aim.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	if OS.get_environment("RV_OUT") != "":
		_out = OS.get_environment("RV_OUT")
	Input.emulate_mouse_from_touch = true
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	root.get_texture().get_image().save_png("res://%s/%s.png" % [_out, nm])

func _say(ok: bool, msg: String) -> void:
	if not ok:
		_bad += 1
	print("%s  %s" % ["ok  " if ok else "BAD ", msg])

func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = root.get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)

# a thumb: down, `hold` frames, up
func _tap(p: Vector2, hold: int = 2) -> void:
	_touch(p, true)
	await _frames(hold)
	_touch(p, false)
	await process_frame

func _write(d) -> void:
	if d == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://skybound_save.json"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://skybound_save.bak"))
		return
	(d as Dictionary)["hints_on"] = false
	(d as Dictionary)["sound_on"] = false
	(d as Dictionary)["music_on"] = false
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()

func _rich() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://tools/dev/save_rich.json"))
	return d as Dictionary

func _book(hero: String) -> Control:
	for c in _host.get_children():
		c.queue_free()
	await _frames(2)
	var book := HeroCards.show(_host, hero, Progress.read())
	await _frames(30)
	(book.get_meta("pick_tab") as Callable).call(Cards.KIND_ORDER.find("evo"))
	await _frames(30)
	return book

func _marks(book: Control) -> Array:
	var out: Array = []
	for m in (book.get_meta("body") as Control).find_children("AimMark", "TextureRect", true, false):
		if (m as Control).is_visible_in_tree():
			out.append(String(m.get_meta("evo", "")))
	return out

# the row of an evolution tapped for real: its sheet (null when none came up)
func _open_row(book: Control, evo: String) -> Control:
	var row := (book.get_meta("body") as Control).find_child("Recipe_" + evo, true, false) as Control
	if row == null:
		return null
	var sc := row.get_parent()
	while sc != null and not (sc is KineticScroll):
		sc = sc.get_parent()
	if sc != null:
		var r := row.get_global_rect()
		var v := (sc as Control).get_global_rect()
		if r.end.y > v.end.y - 8.0 or r.position.y < v.position.y:
			(sc as KineticScroll).scroll_to(maxf(row.position.y - 40.0, 0.0), false)
			await _frames(4)
	await _tap(row.get_global_rect().get_center())
	await _frames(40)
	return _sheet()

func _sheet() -> Control:
	var best: Control = null
	for c in _host.get_children():
		if String(c.name).begins_with("CardDetail") and not c.is_queued_for_deletion() and not c.has_meta("closing"):
			best = c as Control
	return best

func _toggle(sheet: Control) -> Button:
	return (sheet.find_child("AimToggle", true, false) as Button) if sheet != null else null

func _aim(hero: String) -> String:
	return Cards.aim_of(Progress.read(), hero)

func _close(sheet: Control) -> void:
	if sheet != null and is_instance_valid(sheet):
		UIKit.close_sheet(sheet)
	await _frames(30)

func _run() -> void:
	DevTools.on = false
	_host = Control.new()
	_host.size = Vector2(480, 960)
	root.add_child(_host)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.09)
	bg.size = Vector2(480, 960)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	root.move_child(bg, 0)
	await _frames(5)

	# ---------------------------------------------------------------- 1. THE OLDER SAVE
	var old := _rich()
	_say(not old.has("evo_aim"), "older save: it has no aim record (made before the feature)")
	_write(old)
	var keys0 := Progress.read().keys()
	var book: Control = await _book("rook")
	_say(_marks(book).is_empty() and _aim("rook") == "", "older save: the book opens, no row marked, no aim")
	await _shot("old_1_list_none")
	var sh: Control = await _open_row(book, "storm_volley")
	var tg := _toggle(sh)
	_say(sh != null and tg != null and tg.is_visible_in_tree(), "older save: a real tap on the Storm Volley row opens its sheet with the toggle")
	if tg != null:
		await _shot("old_2_sheet_off")
		var on_screen := Rect2(Vector2.ZERO, Vector2(480, 960)).encloses(tg.get_global_rect())
		_say(on_screen and tg.get_global_rect().size.y >= 50.0, "the toggle is whole on the screen and 50 to the touch (%s)" % tg.get_global_rect())
		# ONE real tap
		await _tap(tg.get_global_rect().get_center())
		await _frames(6)
		_say(tg.text == HeroCards.AIM_ON and _aim("rook") == "storm_volley", "one real tap: on, saved (%s)" % _aim("rook"))
		await _shot("old_3_sheet_on")
		# A FAST DOUBLE TAP (two touches four frames apart): a toggle goes on then off, the save and the row agree with the button
		var before := _aim("rook")
		await _tap(tg.get_global_rect().get_center(), 1)
		await _tap(tg.get_global_rect().get_center(), 1)
		await _frames(6)
		var want_on := tg.text == HeroCards.AIM_ON
		_say((_aim("rook") == "storm_volley") == want_on and _aim("rook") == before, "fast double tap: the button, the save and the start agree (button %s, save '%s')" % ["on" if want_on else "off", _aim("rook")])
		# TEN TAPS as fast as a finger drums: the end state is the start state (even count), nothing else in the save moved
		for i in 10:
			await _tap(tg.get_global_rect().get_center(), 1)
		await _frames(6)
		_say(_aim("rook") == before and (tg.text == HeroCards.AIM_ON) == (before == "storm_volley"), "ten fast taps: back where it started, button and save agree")
		# down and up in the SAME frame, twice
		_touch(tg.get_global_rect().get_center(), true)
		_touch(tg.get_global_rect().get_center(), false)
		_touch(tg.get_global_rect().get_center(), true)
		_touch(tg.get_global_rect().get_center(), false)
		await _frames(8)
		_say((_aim("rook") == "storm_volley") == (tg.text == HeroCards.AIM_ON), "two touches inside one frame: button and save agree (save '%s')" % _aim("rook"))
		if _aim("rook") != "storm_volley":
			await _tap(tg.get_global_rect().get_center())
			await _frames(6)
		# a tap that slides off the button does not flip it
		var c := tg.get_global_rect().get_center()
		_touch(c, true)
		await _frames(2)
		var mv := InputEventScreenDrag.new()
		mv.index = 0
		mv.position = root.get_final_transform() * (c + Vector2(0, -140))
		mv.relative = Vector2(0, -140)
		Input.parse_input_event(mv)
		await _frames(2)
		_touch(c + Vector2(0, -140), false)
		await _frames(8)
		_say(_aim("rook") == "storm_volley", "a touch that slides off the toggle changes nothing")
		# a tap on the toggle WHILE the sheet is closing: whatever it does, button text and save must agree, no crash
		UIKit.close_sheet(sh)
		await _frames(2)
		if is_instance_valid(tg):
			await _tap(tg.get_global_rect().get_center(), 1)
		await _frames(40)
		_say(_marks(book) == ([_aim("rook")] if _aim("rook") != "" else []), "a tap as the sheet closes: the list's mark still matches the save (marks %s, save '%s')" % [_marks(book), _aim("rook")])
	if _aim("rook") != "storm_volley":
		var f0 := Progress.read()
		f0[Cards.AIM_KEY] = Cards.aim_put(f0, "rook", "storm_volley")
		Progress.write(f0)
		book = await _book("rook")
	_say(_marks(book) == ["storm_volley"], "the list shows the mark on Storm Volley only (%s)" % [_marks(book)])
	await _shot("old_4_list_marked")
	# MOVE the aim with real taps: his signature
	sh = await _open_row(book, "sig_rook")
	tg = _toggle(sh)
	if tg != null:
		_say(tg.text == HeroCards.AIM_OFF, "another evolution's sheet says 'Aim for this' while the aim is elsewhere")
		await _tap(tg.get_global_rect().get_center())
		await _frames(6)
		_say(_aim("rook") == "sig_rook" and _marks(book) == ["sig_rook"], "marking another evolution MOVES the aim: one a hero (%s)" % [_marks(book)])
		await _shot("old_5_sig_on")
	else:
		_say(false, "his signature's sheet has no toggle")
	await _close(sh)
	# the book closed and opened again: it remembers; another hero has his own
	book = await _book("rook")
	_say(_marks(book) == ["sig_rook"], "book reopened: still marked")
	var sv := Progress.read()
	var same := true
	for k in keys0:
		if not sv.has(k):
			same = false
	var added: Array = []
	for k in sv:
		if not keys0.has(k):
			added.append(k)
	_say(same and added.has("evo_aim"), "the save lost no key; new ones: %s (the book's own records beside 'evo_aim')" % [added])
	var other := ""
	for h in ["sparks", "frost", "nyx", "ember", "hollow"]:
		if Heroes.owned(Heroes.read(sv), h):
			other = h
			break
	if other != "":
		book = await _book(other)
		_say(_marks(book).is_empty() and _aim(other) == "", "%s's book: no mark (the aim is per hero)" % other)
		sh = await _open_row(book, "sig_rook")
		_say(sh == null, "%s's book has no row for Rook's signature" % other)
		sh = await _open_row(book, "storm_volley")
		tg = _toggle(sh)
		if tg != null:
			await _tap(tg.get_global_rect().get_center())
			await _frames(6)
			_say(_aim(other) == "storm_volley" and _aim("rook") == "sig_rook", "%s aims at Storm Volley, Rook keeps his own" % other)
		else:
			print("      (%s cannot mark Storm Volley at his level: %s)" % [other, "sheet" if sh != null else "no sheet"])
		await _close(sh)

	# ---------------------------------------------------------------- 2. A FRESH SAVE (no file)
	_write(null)
	book = await _book("rook")
	_say(_marks(book).is_empty() and _aim("rook") == "", "fresh save: the book opens, nothing marked")
	await _shot("new_1_list")
	sh = await _open_row(book, "sig_rook")
	tg = _toggle(sh)
	_say(sh != null, "fresh save: his signature's sheet opens")
	if tg != null:
		await _tap(tg.get_global_rect().get_center())
		await _frames(6)
		_say(_aim("rook") == "sig_rook" and SaveIO.exists(), "fresh save: a Lv.1 Rook can aim at his signature; the save file is made and carries it")
		await _shot("new_2_sig_on")
	else:
		print("      (fresh save: no toggle on his signature)")
	await _close(sh)
	var locked := ""
	for f in HeroCards.evolutions("rook"):
		if Cards.unlock_level(String(f)) > 1:
			locked = String(f)
			break
	if locked != "":
		sh = await _open_row(book, locked)
		_say(sh != null and _toggle(sh) == null, "fresh save: %s (still locked for a Lv.1 hero) has no toggle" % locked)
		await _shot("new_3_locked")
		await _close(sh)

	# ---------------------------------------------------------------- 3. BROKEN RECORDS
	for broken in [5, "storm_volley", ["rook"], {"rook": 7}, {"rook": "burst_fire"}, {"rook": "sig_frost"}, {"rook": "no_such"}, {"nobody": "storm_volley"}]:
		var d := _rich()
		d["evo_aim"] = broken
		_write(d)
		book = await _book("rook")
		var okb := _marks(book).is_empty() and _aim("rook") == ""
		sh = await _open_row(book, "storm_volley")
		tg = _toggle(sh)
		if tg != null:
			await _tap(tg.get_global_rect().get_center())
			await _frames(6)
			okb = okb and _aim("rook") == "storm_volley" and typeof(Progress.read().get("evo_aim")) == TYPE_DICTIONARY
		else:
			okb = false
		await _close(sh)
		_say(okb, "broken record %s: read as no aim, and a tap writes a clean one (%s)" % [JSON.stringify(broken), JSON.stringify(Progress.read().get("evo_aim"))])
	_write(null)
	print("RV_AIM %s" % ("OK" if _bad == 0 else "FAILED (%d)" % _bad))
	quit(1 if _bad > 0 else 0)
