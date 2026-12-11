extends SceneTree
# WHAT IS PAID AND WHAT IS GRANTED (review of w1_prep, 10 Dec). Presses the real buttons of the preparation pages on a
# test save and prints, for each purchase, every value of the save that changed. Run it on the code BEFORE a change and
# on the code AFTER and compare the two print-outs: they must be the same (a page's look may change, its prices not).
# It finds a button by its WORD (its text, or a label inside it), so it runs on the old and the new layout alike.
#   sed 's/skybound_sim/skybound_sim_pay/' tools/sim_override.cfg > override.cfg
#   PAY_DIR=<folder with early_coins.json and vet.json> godot --headless --path . --script res://tools/dev/rv_w1_prep_pay.gd
#   rm override.cfg
# Lines start with "PAY ". Keys that are clocks or counters of visits are left out (SKIP).

const SKIP := ["done_at", "/hw", "saved_at", "energy_t", "last_", "_seen", "seen_", "play_s", "session", "hints", "whats_new", "opened", "visited", "_day", "day_", "tour"]

var _dir := ""

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_w1_prep_pay.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_dir = OS.get_environment("PAY_DIR")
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

func _flat(v, path: String, out: Dictionary) -> void:
	if typeof(v) == TYPE_DICTIONARY:
		for k in v:
			_flat(v[k], path + "/" + String(k), out)
	elif typeof(v) == TYPE_ARRAY:
		out[path] = JSON.stringify(v)
	else:
		out[path] = str(v) if typeof(v) != TYPE_FLOAT or float(v) != floorf(float(v)) else str(int(v))

func _diff(name: String, a: Dictionary, b: Dictionary, how: String) -> void:
	var fa := {}
	var fb := {}
	_flat(a, "", fa)
	_flat(b, "", fb)
	var keys := {}
	for k in fa:
		keys[k] = true
	for k in fb:
		keys[k] = true
	var ks: Array = keys.keys()
	ks.sort()
	var lines: Array = []
	for k in ks:
		var skip := false
		for s in SKIP:
			if String(k).contains(String(s)):
				skip = true
		if skip:
			continue
		var va := String(fa.get(k, "-"))
		var vb := String(fb.get(k, "-"))
		if va != vb:
			lines.append("%s: %s -> %s" % [k, va, vb])
	print("PAY %s [%s] %s" % [name, how, " | ".join(lines) if not lines.is_empty() else "nothing changed"])

func _wait(n: int) -> void:
	for i in n:
		await process_frame

# the last visible button that wears `word` (its own text, or a label inside it)
func _find(n: Node, word: String, best: Array) -> void:
	if n is Button and (n as Button).is_visible_in_tree():
		var b := n as Button
		var hit: bool = b.text.begins_with(word)
		if not hit:
			for l in b.find_children("*", "Label", true, false):
				if String((l as Label).text) == word:
					hit = true
		if hit:
			best.append(b)
	for c in n.get_children():
		_find(c, word, best)

func _press(word: String) -> String:
	var best: Array = []
	_find(root, word, best)
	if best.is_empty():
		return "no %s button" % word
	var b: Button = best[-1]
	if b.disabled:
		return "%s is off" % word
	b.pressed.emit()
	return "%s pressed" % word

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _open(scene: String, page: int = -1) -> void:
	if page >= 0:
		root.set_meta("gear_page", page)
	change_scene_to_file(scene)
	await _wait(30)

func _case(name: String, save: Dictionary, scene: String, page: int, calls: Array, word: String, settle: int = 60, presses: int = 1) -> void:
	_wr(save)
	var was := _rd()
	await _open(scene, page)
	for c in calls:
		var on: Node = current_scene
		if String(c[0]) == "forge":
			on = _by_script(root, "forge.gd")
			c = (c as Array).slice(1)
		if on == null or not on.has_method(String(c[0])):
			print("PAY %s: no hook %s" % [name, String(c[0])])
			continue
		on.callv(String(c[0]), (c as Array).slice(1))
		await _wait(30)
	var how: Array = []
	for i in presses:
		if word != "":
			how.append(_press(word))
		await _wait(settle)
	_diff(name, was, _rd(), ", ".join(how))

func _run() -> void:
	await _wait(2)
	var early := _load("early_coins")
	var vet := _load("vet")
	# --- the weapon: UPGRADE with coins, twice in a row, without coins, at the cap
	await _case("weapon_up", early.duplicate(true), "res://gear.tscn", 0, [["_dbg_weapons"]], "UPGRADE", 40, 2)
	var poor := early.duplicate(true)
	poor["coins"] = 5
	await _case("weapon_poor", poor, "res://gear.tscn", 0, [["_dbg_weapons"]], "UPGRADE")
	await _case("weapon_cap", vet.duplicate(true), "res://gear.tscn", 0, [["_dbg_weapons"]], "UPGRADE")
	await _case("weapon_cap_ascend", vet.duplicate(true), "res://gear.tscn", 0, [["_dbg_weapons"]], "ASCEND")
	# --- mastery: the kills are in
	var mv := vet.duplicate(true)
	var hid := String(Heroes.selected(Heroes.read(mv)))
	var a := Arsenal.read(mv)
	var mkey := Arsenal.key(hid, Arsenal.equipped(a, hid))
	Mastery.add_kills(mv, mkey, 100000)
	await _case("mastery", mv, "res://gear.tscn", 0, [["_dbg_winfo"]], "UNLOCK")
	var mp := mv.duplicate(true)
	mp["coins"] = 5
	await _case("mastery_poor", mp, "res://gear.tscn", 0, [["_dbg_winfo"]], "UNLOCK")
	# --- a chip: the first general chip for sale that he does not own, bought from the sheet
	var buy_id := ""
	var lv := Arsenal.level(a, hid, Arsenal.equipped(a, hid)) if a.has(hid) else 1
	for cid in Chips.CHIPS:
		if Chips.why_not_have(vet, hid, lv, String(cid)) != "" and Chips.why_not_buy(vet, String(cid)) == "":
			buy_id = String(cid)
			break
	print("PAY chip picked: ", buy_id, " cost ", Chips.cost(buy_id) if buy_id != "" else 0)
	for poor_chip in [false, true]:
		var cs := vet.duplicate(true)
		if poor_chip:
			cs["coins"] = 5
		_wr(cs)
		var was := _rd()
		await _open("res://gear.tscn", 0)
		current_scene.call("_weapons_screen")
		await _wait(20)
		var layer: Node = current_scene.get_child(current_scene.get_child_count() - 1)
		current_scene.call("_chip_sheet", layer, current_scene.call("_hero_id"), current_scene.gear.equipped["Weapon"], 2, buy_id)
		await _wait(30)
		var how := _press("BUY")
		await _wait(40)
		_diff("chip_buy_poor" if poor_chip else "chip_buy", was, _rd(), how)
	# --- the Star Chart
	await _case("star_chart", vet.duplicate(true), "res://star_chart.tscn", -1, [], "CHART", 90, 2)
	var sp := vet.duplicate(true)
	sp["coins"] = 5
	await _case("star_chart_poor", sp, "res://star_chart.tscn", -1, [], "CHART")
	# --- research: the first node that can be started
	var r := Research.read(vet)
	var node := ""
	for id in ResearchTree.NODES:
		if Research.state(r, String(id)) == "open" and Research.why_not_start(vet, r, String(id)) == "":
			node = String(id)
			break
	print("PAY research node: ", node)
	await _case("research_start", vet.duplicate(true), "res://research_page.tscn", -1, [["_dbg_at", node, "1.0", "1"]], "START")
	var rp := vet.duplicate(true)
	rp["coins"] = 5
	await _case("research_poor", rp, "res://research_page.tscn", -1, [["_dbg_at", node, "1.0", "1"]], "START")
	# --- the drone: LEVEL UP (early and veteran), a chassis UNLOCK, ASCEND
	await _case("drone_level_early", early.duplicate(true), "res://gear.tscn", 2, [], "LEVEL UP", 50, 2)
	await _case("drone_level_vet", vet.duplicate(true), "res://gear.tscn", 2, [], "LEVEL UP", 50, 2)
	var dp := vet.duplicate(true)
	dp["coins"] = 5
	await _case("drone_level_poor", dp, "res://gear.tscn", 2, [], "LEVEL UP")
	await _case("drone_ascend", vet.duplicate(true), "res://gear.tscn", 2, [], "ASCEND", 90)
	await _case("drone_unlock", vet.duplicate(true), "res://gear.tscn", 2, [["_dbg_drone", "part", "body,wisp"]], "UNLOCK", 90)
	await _case("drone_unlock_poor", dp.duplicate(true), "res://gear.tscn", 2, [["_dbg_drone", "part", "body,wisp"]], "UNLOCK", 90)
	# --- the Forge: a refine and a recipe, through the machine's own button
	await _case("forge_refine", vet.duplicate(true), "res://gear.tscn", 3, [["forge", "_dbg_go"]], "", 400)
	await _case("forge_craft", vet.duplicate(true), "res://gear.tscn", 3, [["forge", "_dbg_go", "", "coil", 1]], "", 400)
	await _case("forge_craft_lens2", vet.duplicate(true), "res://gear.tscn", 3, [["forge", "_dbg_go", "", "lens", 2]], "", 400)
	print("PAY DONE")
	quit(0)
