extends SceneTree
# REVIEW of w2_campaign (REVIEW-rv_w2_campaign.md): drives the two route mock-ups with REAL presses (root.push_input):
# a tap opens one stage sheet, a fast double tap still one, a drag scrolls and opens nothing, a fast double tap on a
# ready star chest claims ONE chest, a tap on an already opened chest claims nothing; on a fresh, an early, a far and a
# rich save; Reduce motion makes the scroll-on a jump. Run with an override.cfg (its own save folder):
#   godot --headless --path . --script res://tools/dev/rv_w2c.gd   -> prints RV_W2C OK / FAILED

var fails := 0

func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("  FAIL: ", what)

func _initialize() -> void:
	Input.emulate_mouse_from_touch = true
	_run()

func _save(nm: String) -> Dictionary:
	if nm == "fresh":
		return {"hints_on": false}
	if nm == "rich":
		var st := {}
		for s in range(1, 61):
			st[str(s)] = 3
		return {"stage_unlocked": 61, "selected_stage": 60, "hints_on": false, "stars": st, "tips": ["campaign", "bounty"],
			"campaign": {"seen_upto": 60}}
	var f := FileAccess.open("res://tools/dev/save_w2c_%s.json" % nm, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	return d

var _last := Vector2.ZERO

# a thumb, as tools/dev/tap_storm.gd sends it (a touch, the mouse emulated from it)
func _press(at: Vector2, down: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = 0
	ev.pressed = down
	ev.position = root.get_final_transform() * at
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	_last = at

func _move(at: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = 0
	ev.position = root.get_final_transform() * at
	ev.relative = root.get_final_transform().basis_xform(at - _last)
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	_last = at

func _frames(n: int) -> void:
	for k in n:
		await process_frame

func _layers(sm: Node) -> int:
	return sm.get_child_count()   # (root gains SfxPool on the first sound: not a leftover)

func _open(kind: String, save: Dictionary) -> Control:
	Progress.write(save.duplicate(true))
	root.set_meta("campaign_route", kind)
	var sm: Control = (load("res://stage_map.tscn") as PackedScene).instantiate()
	sm.set("_dbg_no_note", 1)
	root.add_child(sm)
	await _frames(10)
	return sm

func _run() -> void:
	await process_frame
	var vh := float(root.get_visible_rect().size.y)
	for sv in ["fresh", "early", "far", "rich"]:
		for kind in ["rows", "road"]:
			var tag := "%s %s" % [sv, kind]
			var sm: Control = await _open(kind, _save(sv))
			var rt = sm.get("_route")
			_ok(rt != null, tag + ": the mock-up is up")
			if rt == null:
				sm.queue_free()
				continue
			var fs: int = rt._focus_stage()
			var gp: Vector2 = (rt.content as Control).get_global_transform() * rt.node_pos(fs)
			var top: float = sm.get("_top_h")
			_ok(gp.y > top + 20.0 and gp.y < vh - 40.0, "%s: stage %d to play is on screen on opening (y %.0f)" % [tag, fs, gp.y])
			# one real tap -> one sheet
			var base := _layers(sm)
			_press(gp, true)
			await _frames(2)
			_press(gp, false)
			await _frames(30)
			_ok(bool(sm.call("_card_open")), tag + ": a real tap on the stage opens its sheet")
			var one := _layers(sm)
			sm.call("_close_card")
			await _frames(40)
			# a fast double tap (both in one frame, then again two frames later) -> still one sheet
			_press(gp, true)
			_press(gp, false)
			await process_frame
			_press(gp, true)
			_press(gp, false)
			await _frames(30)
			_ok(bool(sm.call("_card_open")) and _layers(sm) == one, "%s: a fast double tap opens ONE sheet (%d vs %d)" % [tag, _layers(sm), one])
			sm.call("_close_card")
			await _frames(40)
			if _layers(sm) != base:
				var nm := ""
				for c in root.get_children():
					nm += " " + String(c.name)
				print("   (%s children:%s)" % [tag, nm])
			_ok(_layers(sm) == base, "%s: the sheet leaves nothing behind (%d vs %d)" % [tag, _layers(sm), base])
			# a drag scrolls and opens nothing
			var sc: KineticScroll = rt.scroll
			var y0 := float(sc.scroll_vertical)
			var from := Vector2(240.0, vh * 0.5)
			var dir := -1.0 if y0 < sc.max_scroll() * 0.5 else 1.0   # (away from the end it stands at)
			_press(from, true)
			for k in 12:
				await process_frame
				_move(from + Vector2(0, dir * 16.0 * (k + 1)))
			_press(from + Vector2(0, dir * 192.0), false)
			await _frames(40)
			_ok(absf(float(sc.scroll_vertical) - y0) > 60.0 and not bool(sm.call("_card_open")), "%s: a drag scrolls (%.0f -> %.0f) and opens no sheet" % [tag, y0, float(sc.scroll_vertical)])
			# chests: a fast double tap on a ready one claims ONE; a tap on an opened one claims nothing
			var d := Progress.read()
			for ci in (rt._chest as Array).size():
				var c: Dictionary = rt._chest[ci]
				var a := int(c.a)
				if int(c.k) != Campaign.chests_taken(d, a) or int(sm.get("_earned")[a]) <= int(c.k):
					continue
				sc.scroll_to(float(c.p.y) - sc.size.y * 0.5, false)
				await _frames(4)
				var cp: Vector2 = (rt.content as Control).get_global_transform() * Vector2(c.p)
				var t0 := Campaign.chests_taken(Progress.read(), a)
				_press(cp, true)
				_press(cp, false)
				_press(cp, true)
				_press(cp, false)
				await _frames(20)
				_ok(Campaign.chests_taken(Progress.read(), a) == t0 + 1, "%s: a fast double tap on planet %d's ready chest claims one (%d -> %d)" % [tag, a + 1, t0, Campaign.chests_taken(Progress.read(), a)])
				break
			sm.queue_free()
			await _frames(3)
	# a tap on a chest already opened claims nothing (it opens the planet sheet)
	var sv2 := _save("far")
	var sm2: Control = await _open("rows", sv2)
	var rt2 = sm2.get("_route")
	for c in rt2._chest:
		var a := int(c.a)
		var d := Progress.read()
		if int(c.k) < Campaign.chests_taken(d, a) and int(sm2.get("_earned")[a]) > Campaign.chests_taken(d, a):
			var t0 := Campaign.chests_taken(d, a)
			rt2.tap_at(c.p)
			await _frames(10)
			_ok(Campaign.chests_taken(Progress.read(), a) == t0, "far rows: a tap on planet %d's OPENED chest %d claims nothing (%d -> %d)" % [a + 1, int(c.k) + 1, t0, Campaign.chests_taken(Progress.read(), a)])
			break
	sm2.queue_free()
	await _frames(3)
	# Reduce motion: the scroll-on to the next planet is a jump
	var rd := _save("early")
	rd["reduce_motion"] = true
	UIKit.mo().set_user_reduced(true)
	for kind in ["rows", "road"]:
		var sm3: Control = await _open(kind, rd)
		var rt3 = sm3.get("_route")
		rt3.scroll_to_area(3, true)
		await process_frame
		var want: float = clampf(rt3._scroll_for(31), 0.0, (rt3.scroll as KineticScroll).max_scroll())
		_ok(absf(float((rt3.scroll as KineticScroll).scroll_vertical) - want) < 2.0, "reduce %s: the scroll-on is a jump" % kind)
		sm3.queue_free()
		await _frames(3)
	UIKit.mo().set_user_reduced(false)
	root.remove_meta("campaign_route")
	print("RV_W2C %s (%d failures)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
