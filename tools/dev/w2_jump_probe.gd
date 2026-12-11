extends SceneTree
# STABLE LAYOUTS (w2_polish item 2, 10 Dec). Opens each upgrade page on a test save, notes where every visible control
# stands, presses the page's real upgrade button, lets everything settle, and notes again. Prints every control that
# MOVED (its place or width changed) while it was not itself the thing that changed: those are the jumps a changing
# number or button state causes in what is around it. Run on the code before and after a change and compare.
#   sed 's/skybound_sim/skybound_sim_w2_polish/' tools/sim_override.cfg > override.cfg
#   (+ a [display] block 480 x 960, window mode 0: the layout must be a phone's)
#   PAY_DIR=<folder with early_coins.json and vet.json> godot --path . --script res://tools/dev/w2_jump_probe.gd
#   rm override.cfg
# Lines start with "JUMP ".

var _dir := ""

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("w2_jump_probe.gd: no override.cfg with a custom user dir")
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

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _find(n: Node, word: String, best: Array) -> void:
	if n is Button and (n as Button).is_visible_in_tree():
		var b := n as Button
		var hit: bool = b.text.begins_with(word)
		if not hit:
			for l in b.find_children("*", "Label", true, false):
				if String((l as Label).text).begins_with(word):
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

func _text(c: Control) -> String:
	if c is Label:
		return (c as Label).text
	if c is Button:
		return (c as Button).text
	return ""

# path -> [rect, text] of every visible control, inside the page (not the sheets that come and go)
func _snap(n: Node, out: Dictionary) -> void:
	if n is Control:
		var c := n as Control
		if not c.is_visible_in_tree():
			return
		out[str(c.get_path())] = [c.get_global_rect(), _text(c)]
	for k in n.get_children():
		_snap(k, out)

func _cmp(name: String, a: Dictionary, b: Dictionary, how: String) -> void:
	var changed := {}   # the controls whose own text changed (and their parents' rows are allowed to grow with them)
	for p in a:
		if b.has(p) and String(a[p][1]) != String(b[p][1]):
			changed[p] = true
	var moved: Array = []
	for p in b:
		if OS.get_environment("JUMP_ALL") == "1" and not a.has(p):
			print("JUMP   new %s h %.0f (%s)" % [String(p).replace(str(current_scene.get_path()), ""), (b[p][0] as Rect2).size.y, String(b[p][1])])
	for p in a:
		if OS.get_environment("JUMP_ALL") == "1" and not b.has(p):
			print("JUMP   gone %s" % String(p).replace(str(current_scene.get_path()), ""))
		if OS.get_environment("JUMP_ALL") == "1" and b.has(p) and changed.has(p) and absf((a[p][0] as Rect2).size.y - (b[p][0] as Rect2).size.y) > 0.5:
			print("JUMP   height (its text changed) %s %.0f -> %.0f" % [String(p).replace(str(current_scene.get_path()), ""), (a[p][0] as Rect2).size.y, (b[p][0] as Rect2).size.y])
		if not b.has(p) or changed.has(p):
			continue
		var ra: Rect2 = a[p][0]
		var rb: Rect2 = b[p][0]
		var dx := absf(ra.position.x - rb.position.x)
		var dy := absf(ra.position.y - rb.position.y)
		var dw := absf(ra.size.x - rb.size.x)
		var dh := absf(ra.size.y - rb.size.y)
		if OS.get_environment("JUMP_ALL") == "1" and dh > 0.5:
			print("JUMP   height %s %.0f -> %.0f" % [String(p).replace(str(current_scene.get_path()), ""), ra.size.y, rb.size.y])
		if dx > 0.5 or dy > 0.5 or dw > 0.5:
			# a container that only holds something that changed grows with it: report leaves (labels, buttons,
			# pictures) and say what moved them
			var c := root.get_node_or_null(NodePath(p))
			if c is Container and OS.get_environment("JUMP_ALL") != "1":
				continue
			var nm: String = String(p).get_file() if OS.get_environment("JUMP_ALL") != "1" else String(p).replace(str(current_scene.get_path()), "")
			moved.append("%s (%s) dx %.0f dy %.0f dw %.0f" % [nm,_text(c as Control) if c is Control else "", rb.position.x - ra.position.x, rb.position.y - ra.position.y, rb.size.x - ra.size.x])
	var ch: Array = []
	for p in changed:
		ch.append("%s '%s'->'%s'" % [String(p).get_file(), String(a[p][1]), String(b[p][1])])
	print("JUMP %s [%s] changed: %s" % [name, how, ", ".join(ch.slice(0, 8))])
	print("JUMP %s moved %d: %s" % [name, moved.size(), " | ".join(moved.slice(0, 40 if OS.get_environment("JUMP_ALL") == "1" else 14))])

func _case(name: String, save: Dictionary, scene: String, page: int, calls: Array, word: String, settle: int = 120) -> void:
	_wr(save)
	if page >= 0:
		root.set_meta("gear_page", page)
	change_scene_to_file(scene)
	await _wait(60)
	for c in calls:
		if current_scene.has_method(String(c[0])):
			current_scene.callv(String(c[0]), (c as Array).slice(1))
		await _wait(40)
	var a := {}
	_snap(current_scene, a)
	var how := _press(word)
	await _wait(settle)
	var b := {}
	_snap(current_scene, b)
	_cmp(name, a, b, how)

func _run() -> void:
	await _wait(2)
	var early := _load("early_coins")
	var vet := _load("vet")
	await _case("hero_level", early.duplicate(true), "res://gear.tscn", 0, [], "LEVEL UP")
	await _case("weapon_up", early.duplicate(true), "res://gear.tscn", 0, [["_dbg_weapons"]], "UPGRADE")
	var rich := vet.duplicate(true)
	rich["coins"] = 400000
	await _case("hero_level_vet", rich.duplicate(true), "res://gear.tscn", 0, [], "LEVEL UP")
	await _case("base_level", rich.duplicate(true), "res://gear.tscn", 1, [], "LEVEL UP")
	await _case("drone_level", rich.duplicate(true), "res://gear.tscn", 2, [], "LEVEL UP")
	await _case("star_chart", vet.duplicate(true), "res://star_chart.tscn", -1, [], "CHART", 150)
	var r := Research.read(vet)
	var node := ""
	for id in ResearchTree.NODES:
		if Research.state(r, String(id)) == "open" and Research.why_not_start(vet, r, String(id)) == "":
			node = String(id)
			break
	await _case("research_start", vet.duplicate(true), "res://research_page.tscn", -1, [["_dbg_at", node, "1.0", "1"]], "START")
	print("JUMP DONE")
	quit(0)
