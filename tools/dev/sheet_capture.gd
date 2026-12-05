extends SceneTree
# SHEETS IN PICTURES (MOTION-STANDARD.md phase 4: "capture every sheet open, mid-drag and closed and look at them").
# Opens every kind of drawer and dialog the game has and saves strips of frames: the opening (before, then 1, 2, 4,
# 7, 12 and 30 frames after), a finger pulling the sheet down and holding it (mid-drag), letting go (it settles back),
# a flick that closes it, Back mid-open, and a drawer caught on its way out. Real synthetic touches, as on a phone.
# Needs a window and an override.cfg with its own save folder (480 x 960, see motion_probe.gd):
#   SC_OUT=captures_review/motion4 godot --path . --script res://tools/dev/sheet_capture.gd
# Env: SC_OUT (folder, default captures_review/sheets), SC_ONLY (home,dialog,reward,weapon,rarity,station: a comma
# list), SC_SAVE (default tools/dev/save_rich.json).

const AT := [0, 1, 2, 4, 7, 12, 30]
const SCALE := 0.5
const AG := preload("res://app_guard.gd")

var _out := "captures_review/sheets"
var _only: PackedStringArray = []
var _hub: Node = null
var _shots := 0
var _save := {}

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("sheet_capture.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var sv := OS.get_environment("SC_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	if typeof(d) == TYPE_DICTIONARY:
		_save = d
		_save["hints_on"] = false
		_save["sound_on"] = false
		_save["music_on"] = false
		_write(_save)
	if OS.get_environment("SC_OUT") != "":
		_out = OS.get_environment("SC_OUT")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	_only = OS.get_environment("SC_ONLY").split(",", false)
	Input.emulate_mouse_from_touch = true
	_run.call_deferred()

func _write(d: Dictionary) -> void:
	var o := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()

func _want(k: String) -> bool:
	return _only.is_empty() or _only.has(k)

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _scr(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func _touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = _scr(p)
	e.pressed = down
	Input.parse_input_event(e)

func _drag(p: Vector2, rel: Vector2) -> void:
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = _scr(p)
	m.relative = root.get_final_transform().basis_xform(rel)
	Input.parse_input_event(m)

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	await _wait(120)
	_hub = current_scene
	for i in 3:
		for nm in ["Moment", "WhatsNew", "Welcome", "MenuDrop"]:
			var pop := _hub.get_node_or_null(nm)
			if pop != null:
				pop.free()
		for s in _hub.find_children("KitSheet", "Control", true, false):
			s.free()
		await process_frame

func _scene(path: String) -> void:
	change_scene_to_file(path)
	await _wait(100)

# the frames of one act as a strip
func _strip(name: String, act: Callable, at: Array = AT) -> void:
	var frames: Array[Image] = []
	await RenderingServer.frame_post_draw
	frames.append(root.get_texture().get_image())
	await act.call()
	var t := 0
	for a in at.slice(1):
		while t < int(a):
			await RenderingServer.frame_post_draw
			t += 1
		frames.append(root.get_texture().get_image())
	_save_strip(name, frames)

func _save_strip(name: String, frames: Array[Image]) -> void:
	var w := int(frames[0].get_width() * SCALE)
	var h := int(frames[0].get_height() * SCALE)
	var out := Image.create(w * frames.size(), h, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		var im: Image = frames[i]
		im.convert(Image.FORMAT_RGBA8)
		im.resize(w, h, Image.INTERPOLATE_BILINEAR)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(w * i, 0))
	_shots += 1
	var path := "res://%s/%02d_%s.png" % [_out, _shots, name]
	out.save_png(ProjectSettings.globalize_path(path))
	print("saved ", path)

# the screen now, full size (to look at the frost, the grain and the soft shadows closely)
func _full(name: String) -> void:
	var im := root.get_texture().get_image()
	_shots += 1
	var path := "res://%s/%02d_%s.png" % [_out, _shots, name]
	im.save_png(ProjectSettings.globalize_path(path))
	print("saved ", path)

# the newest house drawer under `host` that is not leaving
func _top_sheet(host: Node) -> Control:
	var best: Control = null
	for n in host.find_children("*", "Control", true, false):
		if n.has_meta("sheet_drag") and not n.has_meta("closing"):
			best = n as Control
	return best

func _grip(s: Control) -> Vector2:
	var p := s.get_meta("panel") as Control
	return Vector2(p.get_global_rect().get_center().x, p.global_position.y + 14.0)

# open (strip), pull down 120 and hold (picture), let go (strip: it settles back), then close the way `how` says
func _sheet_case(tag: String, host_get: Callable, open: Callable, how: String = "outside") -> void:
	await _strip("%s_open" % tag, open)
	_full("%s_open_full" % tag)
	var host: Node = host_get.call()
	var s := _top_sheet(host)
	if s == null:
		print("%s: no sheet open" % tag)
		return
	var g := _grip(s)
	var frames: Array[Image] = []
	_touch(g, true)
	var p := g
	for i in 8:
		await process_frame
		p += Vector2(0, 15)
		_drag(p, Vector2(0, 15))
	for i in 3:
		await RenderingServer.frame_post_draw
	frames.append(root.get_texture().get_image())   # mid-drag, held 120 u down
	await process_frame
	_touch(p, false)
	var t := 0
	for a in [1, 3, 6, 10, 30]:
		while t < a:
			await RenderingServer.frame_post_draw
			t += 1
		frames.append(root.get_texture().get_image())
	_save_strip("%s_drag_hold_release" % tag, frames)
	s = _top_sheet(host)
	if s == null:
		return
	match how:
		"flick":   # a quick 90 u flick down: it goes, keeping the finger's speed
			await _strip("%s_flick_close" % tag, func() -> void:
				var q := _grip(s)
				_touch(q, true)
				for i in 4:
					await process_frame
					q += Vector2(0, 22)
					_drag(q, Vector2(0, 22))
				await process_frame
				_touch(q, false))
		"back":
			await _strip("%s_back_close" % tag, func() -> void: AG.close_top_sheet(host))
		"code":
			await _strip("%s_close" % tag, func() -> void: UIKit.close_sheet(s))
		_:   # a tap on the dim above it
			await _strip("%s_tap_outside_close" % tag, func() -> void:
				_touch(Vector2(240, 60), true)
				await process_frame
				await process_frame
				_touch(Vector2(240, 60), false))
	await _wait(30)

func _run() -> void:
	if _want("home"):
		await _home()
		await _sheet_case("fuel", func() -> Node: return _hub, func() -> void: _hub.call("_dbg_fuel"), "outside")
		await _sheet_case("whats_new", func() -> Node: return _hub, func() -> void: _hub.call("_dbg_whats_new"), "flick")
		# Back mid-open: three frames into the rise, Back: it goes down from where it is
		await _strip("fuel_back_mid_open", func() -> void:
			_hub.call("_dbg_fuel")
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			AG.close_top_sheet(_hub), [0, 1, 2, 4, 7, 12, 30])
		await _wait(30)
		# caught on its way out: a tap outside sends it away, two frames later a finger lands on it and holds it
		_hub.call("_dbg_fuel")
		await _wait(40)
		await _strip("fuel_caught_leaving", func() -> void:
			var s := _top_sheet(_hub)
			if s == null:
				return
			_touch(Vector2(240, 60), true)
			await process_frame
			_touch(Vector2(240, 60), false)
			await process_frame
			await process_frame
			await process_frame
			_touch(_grip(s) + Vector2(0, 140), true)
			for i in 6:
				await process_frame
			_touch(_grip(s) + Vector2(0, 140), false), [0, 1, 4, 10, 30])
		var s2 := _top_sheet(_hub)
		print("caught: sheet still open after the catch = %s" % str(s2 != null))
		if s2 != null:
			UIKit.close_sheet(s2)
		await _wait(30)
	if _want("dialog"):
		await _home()
		await _strip("drop_open", func() -> void: _hub.call("_menu_popup"))
		_full("drop_full")
		await _strip("drop_close", func() -> void: _hub.call("_menu_popup"))
		await _strip("confirm_open", func() -> void: UIKit.confirm(_hub as Control, "Buy the pack?", "300 crystals for the Epic pod.", "Buy"))
		_full("confirm_full")
		var c := _hub.get_node_or_null("KitConfirm") as Control
		if c != null:
			await _strip("confirm_close", func() -> void: UIKit.dialog_close(c))
		await _wait(20)
	if _want("reward"):
		await _home()
		await _strip("reward_open", func() -> void: Rewards.card(_hub as Control, "Daily gift", {"coins": 500, "crystals": 20, "parts": {"alloy": 3}}, {"sub": "Day 4 of 30"}), [0, 1, 2, 4, 7, 12, 30, 60])
		_full("reward_full")
		await _strip("reward_close", func() -> void:
			_touch(Vector2(240, 80), true)
			await process_frame
			_touch(Vector2(240, 80), false), [0, 1, 2, 4, 7, 12, 30])
		await _wait(30)
	if _want("weapon"):
		await _scene("res://gear.tscn")
		var gear := current_scene
		await _sheet_case("weapon_info", func() -> Node: return gear, func() -> void: gear.call("_dbg_winfo"), "outside")
		await _wait(30)
		await _scene("res://gear.tscn")
		gear = current_scene
		await _strip("chips_open", func() -> void: gear.call("_dbg_chips"))
		_full("chips_full")
		# a chip tapped: the drawer is rebuilt in place (no new rise; the frozen blur is kept)
		var wl: Node = gear.get_child(gear.get_child_count() - 1)
		await _strip("chips_replace_in_place", func() -> void:
			gear.call("_chip_sheet", wl, gear.call("_hero_id"), (gear.get("gear") as Dictionary).equipped["Weapon"], 2, "-"), [0, 1, 2, 4, 30])
		await _wait(20)
	if _want("rarity"):
		await _scene("res://gear.tscn")
		var g2 := current_scene
		await _strip("rarity_open", func() -> void: g2.call("_dbg_ascend"), [0, 1, 2, 4, 7, 12, 30, 60])
		_full("rarity_full")
		await _wait(50)
		await _strip("rarity_close", func() -> void:
			_touch(Vector2(240, 80), true)
			await process_frame
			_touch(Vector2(240, 80), false), [0, 1, 2, 4, 7, 12, 30])
		await _wait(20)
	if _want("station"):
		var d: Dictionary = _save.duplicate(true)
		var er := Runs.new_run(2, 777)
		er["hp"] = 0.6
		er["lives"] = 2
		d["run"] = er
		d["exped"] = {"done": 1, "next_at": 0, "lock_at": 0}
		_write(d)
		await _scene("res://run_map.tscn")
		var rm := current_scene
		await _wait(60)
		await _sheet_case("station_rest", func() -> Node: return rm, func() -> void: rm.call("_dbg_sheet", "rest"), "code")
		await _strip("station_card_open", func() -> void: rm.call("_dbg_sheet", "card"))
		_full("station_card_full")
		await _wait(20)
		_write(_save)
	print("SHEET CAPTURE DONE (%d strips)" % _shots)
	quit(0)
