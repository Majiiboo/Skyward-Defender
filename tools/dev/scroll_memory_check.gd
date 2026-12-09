extends SceneTree
# SCROLL PLACES (review fixes of motion phase 3): checks, on the real pages, that
#  1. a page opened by a link to a tab opens at its top, whatever another tab left (Quests via a hero's ladder);
#  2. a page opened plainly comes back where its open tab was left (Quests, Daily);
#  3. a tab change keeps the list where it is and gives it the new tab's key (Quests: Daily -> Milestones);
#  4. the hero card book stores the open kind when it closes and opens there again;
#  5. an entrance (UIKit.reveal) that is re-sorted mid-rise does not shift a scrolled list (the anchor row).
# Needs an override.cfg (its own save folder). Headless is fine:
#   godot --headless --path . --script res://tools/dev/scroll_memory_check.gd   -> SCROLL MEMORY OK / FAIL lines
var _fails := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg: refused")
		quit(1)
		return
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(f.get_as_text())
	out.close()
	_run.call_deferred()

func _ok(ok: bool, msg: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + msg)
	if not ok:
		_fails += 1

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _open(path: String) -> Node:
	if current_scene != null:
		current_scene.queue_free()
		current_scene = null
		await _wait(2)
	var sc: Node = (load(path) as PackedScene).instantiate()
	root.add_child(sc)
	current_scene = sc
	await _wait(8)
	return sc

func _run() -> void:
	# 1. a link to a tab: the top of what was asked for
	ScrollMemory.put("quests/2", 1800.0)
	ScrollMemory.put("quests/1/heroes", 400.0)
	root.set_meta("quests_hero", "rook")
	var q: Node = await _open("res://quests.tscn")
	var ks: KineticScroll = q.get("_scroll")
	_ok(ks.scroll_y < 0.5 and ks.memory_key() == "quests/1/heroes", "Quests by a hero's ladder link opens at its top (%.0f, key %s)" % [ks.scroll_y, ks.memory_key()])
	# 2. opened plainly: where the open tab was left (as far as its content reaches)
	ScrollMemory.put("quests/0", 300.0)
	q = await _open("res://quests.tscn")
	ks = q.get("_scroll")
	var want := minf(300.0, ks.max_scroll())
	_ok(absf(ks.scroll_y - want) < 1.0 and ks.memory_key() == "quests/0", "Quests opened plainly comes back to Daily's place (%.0f, want %.0f)" % [ks.scroll_y, want])
	# 3. a tab change: no jump, the new key
	var at := ks.scroll_y
	q.call("_pick_tab", 2)
	await _wait(2)
	_ok(ks.memory_key() == "quests/2" and absf(ScrollMemory.at("quests/0") - at) < 1.0, "Quests Daily -> Milestones: Daily's place kept (%.0f), key now %s" % [ScrollMemory.at("quests/0"), ks.memory_key()])
	# 4. the card book: the open kind's place is kept when it closes (a hero whose first kind is taller than the sheet)
	var g: Node = await _open("res://gear.tscn")
	var hid := ""
	var kind := 0
	var lay: Node = null
	var cs: KineticScroll = null
	for h in Heroes.ROSTER.keys():
		for k in Cards.KIND_ORDER.size():
			g.call("_dbg_cards_page", String(h), str(k))
			await _wait(12)
			lay = g.find_child("HeroCards", true, false)
			cs = _cards_list(lay)
			if cs != null and cs.max_scroll() > 40.0:
				hid = String(h)
				kind = k
				break
			if lay != null:
				lay.free()
		if hid != "":
			break
	if hid == "":
		print("SKIP  card book: no kind of any hero is taller than the sheet with this save")
	else:
		var key := "cards/%s/%d" % [hid, kind]
		var to := minf(200.0, cs.max_scroll())
		cs.scroll_to(to, false)
		lay.queue_free()
		await _wait(2)
		_ok(absf(ScrollMemory.at(key) - to) < 1.0, "card book (%s): the open kind's place is kept on close (%.0f, want %.0f)" % [hid, ScrollMemory.at(key), to])
		g.call("_dbg_cards_page", hid, str(kind))
		await _wait(12)
		cs = _cards_list(g.find_child("HeroCards", true, false))
		_ok(cs != null and absf(cs.scroll_y - to) < 1.0, "card book: it opens on that kind where it was left (%.0f)" % (cs.scroll_y if cs != null else -1.0))
	# 5. an entrance re-sorted mid-rise does not move a scrolled list
	var host := Control.new()
	host.size = Vector2(480, 800)
	root.add_child(host)
	var list := KineticScroll.new()
	list.size = Vector2(480, 800)
	host.add_child(list)
	var v := VBoxContainer.new()
	for i in 30:
		var r := Control.new()
		r.custom_minimum_size = Vector2(0, 100)
		v.add_child(r)
	list.set_content(v)
	await _wait(3)
	list.scroll_to(1000.0, false)
	await _wait(2)
	UIKit.reveal(v)
	await _wait(4)   # (mid-rise)
	v.queue_sort()
	await _wait(2)
	_ok(absf(list.scroll_y - 1000.0) < 0.5, "an entrance re-sorted mid-rise leaves the list where it was (%.2f)" % list.scroll_y)
	host.queue_free()
	print("SCROLL MEMORY " + ("OK" if _fails == 0 else "FAIL (%d)" % _fails))
	quit(0 if _fails == 0 else 1)

func _cards_list(lay: Node) -> KineticScroll:
	if lay == null:
		return null
	for n in lay.find_children("*", "Control", true, false):
		if n is KineticScroll and (n as KineticScroll).memory_key().begins_with("cards/"):
			return n as KineticScroll
	return null
