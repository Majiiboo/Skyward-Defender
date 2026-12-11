extends SceneTree
# FAST TAPS ON THE NEW CONTROLS OF THE PREPARATION PAGES (review of w1_prep, 10 Dec). Real touches through the window
# (down, up a frame later), two or three of them a few frames apart, on: the Forge's Refine | Craft strip, the drone's
# "Build the Hangar", the ladder's "N more stars", the weapon's ASCEND at its cap, a chip's BUY, the Star Chart's
# CHART, the Lab's START, the drone's LEVEL UP, the weapon's UPGRADE. A fast double tap must never pay twice for one
# thing, open two sheets, or leave a strip and its list out of step.
# Needs a window and an override.cfg with its own save folder:
#   sed 's/skybound_sim/skybound_sim_taps/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   TAPS_DIR=<folder with early_coins.json and rich.json> godot --path . --script res://tools/dev/rv_w1_prep_taps.gd
# TAPS_OUT=<folder>: a picture after each test. Lines start with "TAPS "; the last one is "TAPS OK n of n" or "TAPS BAD".

var _dir := ""
var _out := ""
var _ok := 0
var _n := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_prep_taps.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_dir = OS.get_environment("TAPS_DIR")
	_out = OS.get_environment("TAPS_OUT")
	_run()

func _load(name: String) -> Dictionary:
	var f := FileAccess.open("%s/%s.json" % [_dir, name], FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	if typeof(d) != TYPE_DICTIONARY:
		push_error("no save " + name)
		return {}
	d["hints_on"] = false
	d["sound_on"] = false
	d["music_on"] = false
	return d

func _wr(d: Dictionary) -> void:
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()

func _rd() -> Dictionary:
	var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	return d if typeof(d) == TYPE_DICTIONARY else {}

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = root.get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)

# one quick tap: down, a frame, up
func _tap(p: Vector2) -> void:
	_touch(p, true)
	await process_frame
	_touch(p, false)
	await process_frame

# `times` taps on the same spot, `gap` frames apart
func _taps(p: Vector2, times: int, gap: int) -> void:
	for i in times:
		await _tap(p)
		await _frames(gap)

func _named(n: Node, name: String) -> Control:
	var best: Control = null
	for c in n.find_children(name, "Control", true, false):
		if (c as Control).is_visible_in_tree() and not c.is_queued_for_deletion():
			best = c
	return best

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

# sheets that are up (a sheet's layer carries the meta "sheet_drag")
func _sheets(n: Node) -> int:
	var k := 0
	if n is Control and n.has_meta("sheet_drag") and not n.is_queued_for_deletion() and (n as Control).is_visible_in_tree():
		k += 1
	for c in n.get_children():
		k += _sheets(c)
	return k

func _open(save: Dictionary, scene: String, page: int = -1) -> void:
	_wr(save)
	if page >= 0:
		root.set_meta("gear_page", page)
	change_scene_to_file(scene)
	await _frames(40)

func _say(name: String, good: bool, note: String) -> void:
	_n += 1
	if good:
		_ok += 1
	print("TAPS %-22s %s  %s" % [name, "ok " if good else "BAD", note])
	if _out != "":
		await _frames(2)
		root.get_texture().get_image().save_png("%s/taps_%s.png" % [_out, name])

func _run() -> void:
	await _frames(3)
	var rich := _load("rich")
	rich["coins"] = 60000
	var early := _load("early_coins")

	# 1. THE FORGE'S STRIP: twelve taps, Refine / Craft in turn, 2 frames apart; then each once, slowly
	await _open(rich.duplicate(true), "res://gear.tscn", 3)
	var fg := _by_script(root, "forge.gd")
	for i in 12:
		var strip := _named(fg, "ForgeSubTabs")
		var cells: Array = strip.get("cells")
		await _tap((cells[i % 2] as Control).get_global_rect().get_center())
		await _frames(2)
	await _frames(40)
	var tab := int(fg.get("_tab"))
	var step_ok: bool = (fg.get("_refine_box") as Control).visible == (tab == 0) and (fg.get("_tabs_slot") as Control).get_child_count() == 1
	var strip_now := int(_named(fg, "ForgeSubTabs").get("current"))
	var lost := 0
	for i in 6:
		var want := (int(fg.get("_tab")) + 1) % 2
		var cells2: Array = _named(fg, "ForgeSubTabs").get("cells")
		await _tap((cells2[want] as Control).get_global_rect().get_center())
		await _frames(20)
		if int(fg.get("_tab")) != want:
			lost += 1
	await _say("forge_strip", step_ok and strip_now == tab and lost == 0, "after the storm: tab %d, strip %d, list in step %s; slow taps lost %d of 6" % [tab, strip_now, str(step_ok), lost])

	# 2. "BUILD THE HANGAR": two taps 2 frames apart: the Base tab, ONE sheet
	await _open(rich.duplicate(true), "res://gear.tscn", 2)
	current_scene.call("_dbg_drone", "sub", "3")
	await _frames(40)
	var hg := _named(root, "GoHangar")
	if hg == null:
		await _say("go_hangar", false, "no GoHangar button (is the Hangar built in this save?)")
	else:
		await _taps(hg.get_global_rect().get_center(), 2, 2)
		await _frames(70)
		var bt: Object = current_scene.get("_base_tab")
		var page_now := int((current_scene.get("_tabs_row") as Object).get("current"))
		await _say("go_hangar", _sheets(root) == 1 and bt != null and page_now == 1, "sheets up %d, tab %d" % [_sheets(root), page_now])

	# 3. "N MORE STARS": two taps: every star once
	await _open(rich.duplicate(true), "res://gear.tscn", 2)
	current_scene.call("_dbg_drone", "ladder")
	await _frames(40)
	var ms := _named(root, "MoreStars")
	if ms == null:
		await _say("more_stars", false, "no MoreStars button")
	else:
		await _taps(ms.get_global_rect().get_center(), 2, 1)
		await _frames(30)
		var seen := {}
		var dup := false
		for c in root.find_children("Star*", "Control", true, false):
			if c.is_queued_for_deletion() or not String(c.name).trim_prefix("Star").is_valid_int():
				continue
			dup = dup or seen.has(String(c.name))
			seen[String(c.name)] = true
		await _say("more_stars", not dup and seen.size() >= 3 and _named(root, "MoreStars") == null, "%d star rows, twice %s" % [seen.size(), str(dup)])

	# 4. THE WEAPON AT ITS CAP: ASCEND tapped twice: one sheet
	var capd := rich.duplicate(true)
	await _open(capd, "res://gear.tscn", 0)
	current_scene.call("_dbg_weapons")
	await _frames(40)
	var ug := _named(root, "UpgradeGo") as Button
	if ug == null or not ug.has_meta("cap_go"):
		await _say("weapon_cap", ug != null, "the weapon is not at its cap in this save (nothing to test)")
	else:
		await _taps(ug.get_global_rect().get_center(), 2, 2)
		await _frames(60)
		await _say("weapon_cap", _sheets(root) == 1, "sheets up %d" % _sheets(root))

	# 5. A CHIP'S BUY: two taps a frame apart: paid once, owned once
	await _open(rich.duplicate(true), "res://gear.tscn", 0)
	current_scene.call("_weapons_screen")
	await _frames(20)
	var layer: Node = current_scene.get_child(current_scene.get_child_count() - 1)
	var c0 := int(current_scene.get("coins"))
	var chip := ""
	for cid in Chips.CHIPS:
		if Chips.why_not_have(_rd(), String(current_scene.call("_hero_id")), 10, String(cid)) != "" and Chips.why_not_buy(_rd(), String(cid)) == "":
			chip = String(cid)
			break
	current_scene.call("_chip_sheet", layer, current_scene.call("_hero_id"), current_scene.gear.equipped["Weapon"], 2, chip)
	await _frames(40)
	var cg := _named(root, "ChipGo")
	if cg == null or chip == "":
		await _say("chip_buy", false, "no ChipGo / no chip for sale")
	else:
		await _taps(cg.get_global_rect().get_center(), 2, 1)
		await _frames(40)
		var owned: Array = Dictionary(_rd().get("chips", {})).get("owned", [])
		await _say("chip_buy", c0 - int(_rd().get("coins", 0)) == Chips.cost(chip) and owned.count(chip) == 1, "%s: paid %d (price %d), owned %d time(s)" % [chip, c0 - int(_rd().get("coins", 0)), Chips.cost(chip), owned.count(chip)])

	# 6. THE STAR CHART'S CHART: three taps 2 frames apart: what is paid = the stars charted
	var sr := rich.duplicate(true)
	sr["stage_unlocked"] = 30
	await _open(sr, "res://star_chart.tscn")
	var s0 := _rd()
	var t0 := Talents.count(s0)
	var cb := _named(root, "ChartGo")
	if cb == null:
		await _say("star_chart", false, "no ChartGo")
	else:
		await _taps(cb.get_global_rect().get_center(), 3, 2)
		await _frames(150)
		var s1 := _rd()
		var paid := int(s0.get("coins", 0)) - int(s1.get("coins", 0))
		var due := 0
		for k in range(t0 + 1, Talents.count(s1) + 1):
			due += int(Talents.cost(k).coins)
		await _say("star_chart", paid == due and Talents.count(s1) >= t0 + 1 and _named(root, "ChartGo") != null, "stars %d -> %d, paid %d, due %d" % [t0, Talents.count(s1), paid, due])

	# 7. THE LAB'S START: two taps a frame apart: one project started, paid once
	var rs := rich.duplicate(true)
	var r := Research.read(rs)
	var node := ""
	for id in ResearchTree.NODES:
		if Research.state(r, String(id)) == "open" and Research.why_not_start(rs, r, String(id)) == "":
			node = String(id)
			break
	await _open(rs, "res://research_page.tscn")
	current_scene.call("_dbg_at", node, "1.0", "1")
	await _frames(50)
	var r0 := _rd()
	var due_r := Research.next_cost(Research.read(r0.duplicate(true)), node)
	var sb := _named(root, "StartGo")
	if sb == null:
		await _say("research_start", false, "no StartGo for %s" % node)
	else:
		await _taps(sb.get_global_rect().get_center(), 2, 1)
		await _frames(60)
		var r1 := _rd()
		await _say("research_start", int(r0.get("coins", 0)) - int(r1.get("coins", 0)) == due_r and String(Dictionary(r1.get("research_tree", {})).get("active", "")) == node,
			"%s: paid %d, price %d" % [node, int(r0.get("coins", 0)) - int(r1.get("coins", 0)), due_r])

	# 8. THE DRONE'S LEVEL UP: three taps 3 frames apart: what is paid = the levels gained
	await _open(early.duplicate(true), "res://gear.tscn", 2)
	var d0 := _rd()
	var lb := _named(root, "LevelUp")
	if lb == null:
		await _say("drone_level", false, "no LevelUp")
	else:
		var l0 := int(Dictionary(current_scene.get("drone")).get("level", 1))
		var dc0 := int(current_scene.get("coins"))
		for i in 3:
			var b2 := _named(root, "LevelUp")
			if b2 != null:
				await _tap(b2.get_global_rect().get_center())
			await _frames(3)
		await _frames(60)
		var d1 := _rd()
		var l1 := int(Dictionary(d1.get("drone", {})).get("level", 1))
		var due_d := 0
		for l in range(l0, l1):
			due_d += DroneData.upgrade_cost(l)
		await _say("drone_level", l1 > l0 and dc0 - int(d1.get("coins", 0)) == due_d, "Lv.%d -> %d, paid %d, due %d (was %d coins)" % [l0, l1, dc0 - int(d1.get("coins", 0)), due_d, int(d0.get("coins", 0))])

	# 9. THE WEAPON'S UPGRADE: three taps 3 frames apart: what is paid = the levels gained
	await _open(early.duplicate(true), "res://gear.tscn", 0)
	current_scene.call("_dbg_weapons")
	await _frames(40)
	var wid: String = current_scene.gear.equipped["Weapon"]
	var w0 := int(current_scene.call("_lvl", wid))
	var wc0 := int(current_scene.get("coins"))
	for i in 3:
		var ub := _named(root, "UpgradeGo")
		if ub != null:
			await _tap(ub.get_global_rect().get_center())
		await _frames(3)
	await _frames(60)
	var w1 := int(current_scene.call("_lvl", String(current_scene.gear.equipped["Weapon"])))
	var due_w := 0
	for l in range(w0, w1):
		due_w += int(current_scene.call("_wpn_price", l))
	await _say("weapon_upgrade", w1 > w0 and wc0 - int(_rd().get("coins", 0)) == due_w and _sheets(root) <= 1, "Lv.%d -> %d, paid %d, due %d" % [w0, w1, wc0 - int(_rd().get("coins", 0)), due_w])

	print("TAPS OK %d of %d" % [_ok, _n] if _ok == _n else "TAPS BAD %d of %d" % [_ok, _n])
	quit(0 if _ok == _n else 1)
