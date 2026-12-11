extends SceneTree
# W1_MOTION CAPTURES (10 Dec): frame strips of the motions this pass changed, so before and after can be laid side by
# side. Each sequence is one PNG: eight small frames in a row, the frame number under each in the file name's order.
# Needs a window, an override.cfg with its own save folder and a fixed clock:
#   sed 's/skybound_sim/skybound_sim_w1_motion/' tools/sim_override.cfg > override.cfg
#   printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   WC_TAG=after WC_SAVE=tools/dev/save_rich.json godot --path . --fixed-fps 60 --script res://tools/dev/w1_motion_cap.gd
# Env: WC_TAG (before / after: part of the file names), WC_SAVE (the save to start from; "early" = a new save),
# WC_REDUCED=1 (the game's own Reduce motion on), WC_ONLY (comma list of sequence names).
# Output: captures_review/w1_motion/<save>_<sequence>_<tag>.png

var OUT := "res://captures_review/w1_motion/"
var _hub: Node = null
var _tag := "after"
var _sv := "rich"
var _only: PackedStringArray = PackedStringArray()

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("w1_motion_cap.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	if OS.get_environment("WC_OUT") != "":
		OUT = "res://captures_review/%s/" % OS.get_environment("WC_OUT")   # (review: another folder)
	_tag = OS.get_environment("WC_TAG") if OS.get_environment("WC_TAG") != "" else "after"
	_only = OS.get_environment("WC_ONLY").split(",", false)
	var sv := OS.get_environment("WC_SAVE")
	var d: Dictionary = {}
	if sv == "" or sv == "early":
		_sv = "early"
		d = {"stage": 4, "coins": 900, "crystals": 60, "tutorial_done": true}
	else:
		_sv = "rich"
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var j = JSON.parse_string(f.get_as_text())
			if typeof(j) == TYPE_DICTIONARY:
				d = j
	d["hints_on"] = false
	d["sound_on"] = false
	d["music_on"] = false
	if OS.get_environment("WC_REDUCED") == "1":
		d["reduce_motion"] = true
		_sv += "_reduced"
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_run.call_deferred()

func _want(name: String) -> bool:
	return _only.is_empty() or _only.has(name)

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	for i in 90:
		await process_frame
	_hub = current_scene
	for i in 4:
		for nm in ["Moment", "WhatsNew", "Welcome"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

# run `start`, then keep the picture of each frame in `at` (frames after the start) as one strip
func _strip(name: String, start: Callable, at: Array) -> void:
	var shots: Array = []
	start.call()
	var f := 0
	var last: int = at[at.size() - 1]
	while f <= last:
		await process_frame
		f += 1
		if at.has(f):
			await RenderingServer.frame_post_draw
			shots.append(root.get_texture().get_image())
	if shots.is_empty():
		return
	var first: Image = shots[0]
	var w := 240
	var h := int(round(float(first.get_height()) * float(w) / float(first.get_width())))
	var sheet := Image.create(w * shots.size() + 4 * (shots.size() - 1), h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for i in shots.size():
		var im: Image = shots[i]
		im.convert(Image.FORMAT_RGBA8)
		im.resize(w, h, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(i * (w + 4), 0))
	var path := "%s%s_%s_%s.png" % [OUT, _sv, name, _tag]
	sheet.save_png(ProjectSettings.globalize_path(path))
	print("strip %s  frames %s" % [path, str(at)])

func _settle(n: int = 50) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	await _home()
	var host := _hub as Control
	var keep: Array = [null]
	if _want("card"):
		await _strip("card", func() -> void:
			keep[0] = Rewards.card(host, "PATROL", {"coins": 500, "alloy": 3, "cell": 2, "crystals": 20, "look_shard": 4, "herocore": 1}), [3, 9, 15, 24, 36, 48, 66, 90])
		if keep[0] != null and is_instance_valid(keep[0]):
			UIKit.dialog_close(keep[0] as Control)
		await _settle()
	if _want("card_plain"):
		await _strip("card_plain", func() -> void:
			keep[0] = Rewards.card(host, "CLAIMED", {"coins": 250, "alloy": 2}), [3, 9, 15, 24, 36, 48, 66, 90])
		if keep[0] != null and is_instance_valid(keep[0]):
			UIKit.dialog_close(keep[0] as Control)
		await _settle()
	if _want("moment"):
		await _strip("moment", func() -> void:
			keep[0] = Moment.show(host, {"title": "Research Lab", "text": "Permanent upgrades for every fight.", "tex": UIKit.ic("ic_crystal", "ui_crystal"), "go_text": "SHOW ME", "go": func() -> void: pass}), [2, 5, 9, 14, 20, 28, 45, 70])
		await _strip("moment_leave", func() -> void:
			if keep[0] != null and is_instance_valid(keep[0]) and (keep[0] as Node).has_meta("back"):
				((keep[0] as Node).get_meta("back") as Callable).call(), [1, 3, 5, 7, 9, 11, 14, 18])
		await _settle()
	if _want("sheet"):
		var sh: Array = [{}]
		await _strip("sheet", func() -> void:
			sh[0] = UIKit.sheet(host, {"title": "Supply drop", "sub": "What is inside.", "pic": UIKit.ic("ic_coin", "ui_coin"), "lines": ["Coins", "Alloy", "Cells", "Crystals", "A keycard", "Look Shards"]}), [2, 4, 7, 10, 14, 18, 24, 40])
		var sl: Variant = (sh[0] as Dictionary).get("layer", null)
		await _strip("sheet_close", func() -> void:
			if sl is Node and is_instance_valid(sl):
				UIKit.close_sheet(sl as Node), [1, 3, 5, 7, 9, 11, 14, 18])
		await _settle()
	if _want("pod"):
		var pod: Array = [null]
		pod[0] = ChestReveal.show(host, "e", {"coins": 800, "alloy": 4, "cell": 3, "crystals": 15, "herocore": 1}, Callable(), {"paid": "free"})
		await _settle(30)
		var op: Node = pod[0]
		if op != null and is_instance_valid(op):
			# (the opening may be the layer itself or sit inside it)
			var target: Node = op if op.has_method("_skip") else null
			if target == null:
				for c in op.find_children("*", "", true, false):
					if c.has_method("_skip"):
						target = c
			if target != null:
				target.call("_skip")
				await _strip("pod_summary", func() -> void: pass, [2, 8, 14, 20, 28, 40, 60, 80])
				await _strip("pod_collect", func() -> void: target.call("_close", false), [1, 4, 7, 10, 13, 16, 20, 26])
		await _settle()
	if _want("toast"):
		await _strip("toast", func() -> void: UIKit.toast(host, "Saved", UIKit.ic("ic_coin", "ui_coin")), [1, 3, 5, 8, 12, 20, 60, 110])
		await _settle(40)
	if _want("small"):   # a small claim: coins fly to the counter (Home's own counters, then the Store's wallet)
		await _strip("small_home", func() -> void: Rewards.small(host, Vector2(240, 620), {"coins": 300, "crystals": 5}), [2, 8, 14, 20, 26, 32, 38, 50])
		await _settle()
		_hub.call("_on_nav_tap", "NavStore", String(_hub.get("NAV_PATHS").get("NavStore", "")))
		for i in 900:
			if _hub.get("_current_view") != null and String(_hub.get("_current_view_name")) == "NavStore":
				break
			await process_frame
		await _settle(80)
		var store: Control = _hub.get("_current_view") as Control
		if store != null:
			var sv: Dictionary = Progress.read()
			var c0 := int(sv.get("coins", 0))
			var x0 := int(sv.get("crystals", 0))
			await _strip("small_store", func() -> void: Rewards.small(store, Vector2(240, 620), {"coins": 300, "crystals": 5}, {"before": {"coins": c0, "crystals": x0}}), [2, 14, 26, 30, 34, 38, 44, 56])
		await _settle()
		_hub.call("_on_nav_tap", "NavBattle", "")
		await _settle()
	if _want("bar"):
		await _strip("bar_store", func() -> void: _hub.call("_on_nav_tap", "NavStore", String(_hub.get("NAV_PATHS").get("NavStore", ""))), [1, 3, 5, 8, 11, 15, 20, 30])
		await _settle()
		await _strip("bar_quests", func() -> void: _hub.call("_on_nav_tap", "NavQuests", String(_hub.get("NAV_PATHS").get("NavQuests", ""))), [1, 3, 5, 8, 11, 15, 20, 30])
		await _settle()
		_hub.call("_on_nav_tap", "NavBattle", "")
		await _settle()
	if _want("levelup"):   # the Heroes page: LEVEL UP spends coins (the wallet at the top is rebuilt by the page)
		_hub.call("_on_nav_tap", "NavGear", String(_hub.get("NAV_PATHS").get("NavGear", "")))
		for i in 900:
			if _hub.get("_current_view") != null and String(_hub.get("_current_view_name")) == "NavGear":
				break
			await process_frame
		await _settle(80)
		var page: Node = _hub.get("_current_view")
		var lv: Button = null
		for b in page.find_children("*", "Button", true, false):
			if (b as Button).is_visible_in_tree() and not (b as Button).disabled and String((b as Button).text).to_upper().contains("LEVEL UP"):
				lv = b as Button
		if lv == null:
			print("levelup: no LEVEL UP button found on the Heroes page")
		else:
			await _strip("levelup", func() -> void: lv.pressed.emit(), [1, 3, 6, 10, 15, 21, 30, 45])
		if lv == null and page.has_method("_dbg_page_level"):   # (the page's own capture hook: one level, as a press does it)
			await _strip("levelup", func() -> void: page.call("_dbg_page_level", "1"), [1, 3, 6, 10, 15, 21, 30, 45])
		await _settle()
		_hub.call("_on_nav_tap", "NavBattle", "")
		await _settle()
	if _want("flow"):
		var flow := root.get_node("Flow")
		await _strip("flow_campaign", func() -> void: flow.call("go", "res://stage_map.tscn"), [2, 5, 8, 11, 14, 18, 24, 36])
		await _settle(40)
		await _strip("flow_back", func() -> void: flow.call("go", "res://hub.tscn"), [2, 5, 8, 11, 14, 18, 24, 36])
		await _settle(60)
		await _strip("flow_settings", func() -> void: flow.call("go", "res://settings.tscn"), [2, 5, 8, 11, 14, 18, 24, 36])
		await _settle(40)
		await _strip("flow_settings_back", func() -> void: flow.call("go", "res://hub.tscn"), [2, 5, 8, 11, 14, 18, 24, 36])
		await _settle(40)
	if _only.has("fight"):   # (review: only when asked by name) Home into a fight and back: the same Flow, the biggest change of picture
		var flow2 := root.get_node("Flow")
		await _strip("flow_fight", func() -> void: flow2.call("go", "res://battle.tscn"), [2, 12, 18, 24, 34, 48, 62, 80])
		for i in 600:   # (the first fight of a run takes over a second to load: wait until Flow is done)
			if not bool(flow2.get("busy")):
				break
			await process_frame
		await _settle(40)
		await _strip("flow_fight_back", func() -> void: flow2.call("go", "res://hub.tscn"), [2, 4, 6, 8, 10, 12, 16, 30])
		await _settle(40)
	print("W1 CAPTURES DONE")
	quit(0)
