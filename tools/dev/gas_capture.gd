extends SceneTree
# THE THORNWING'S WALL OF POISON, PICTURE BY PICTURE (REVIEW-gas.md). A stage-5 fight is set up with the Thornwing
# alone (battle.gd _dbg_thorn "wall"), its wall is breathed and falls past the hero, who is flown by the autopilot,
# and a picture is saved at the steps asked for (60 steps = one second). It also prints, for every picture, where
# the wall is and how many puffs / draw calls the frame took. It needs its OWN save folder and a window:
#   sed 's/skybound_sim/skybound_sim_gas/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
#   GAS_OUT=captures_review/gas/after GAS_AT=20,50,58,62,68 godot --path . --resolution 480x960 --script res://tools/dev/gas_capture.gd
# GAS_AT   steps after the Thornwing starts to rear at which a picture is taken (the wall is breathed at step 57)
# GAS_TAG  a word in front of each picture's name      GAS_REDUCED=1  Reduce motion      GAS_PERF=saver  Battery saver
# GAS_HERO_X  where the hero stands at the start (200)   GAS_STAY=1  the hero does not move (to see the wall hit him)
# SIM_THORN3_OFF=gas  the wall as it was before the gas (battle.gd reads it): the "before" pictures
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _set_up := false
var _out := ""
var _grab := {}
var _sim := 0
var _due: Array = []

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("gas_capture: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_out = _env("GAS_OUT", "captures_review/gas/after")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	for s in _env("GAS_AT", "20,50,60,70,90,150").split(",", false):
		_due.append(int(s))
	var hid := "rook"
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": 5, "selected_elite": false, "stage_unlocked": 5, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": _env("GAS_PERF", "balanced"), "reduce_motion": _env("GAS_REDUCED", "0") == "1",
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: 5}, "def": {hid: 1}, "tiers": {hid: 0}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: 2}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": ["shield_gen", "repair_bay", "", ""], "levels": {"shield_gen": 2, "repair_bay": 1}},
		"selected_mode": "normal", "hints_on": false}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	Promotion.TWISTS = false
	Engine.max_fps = 0
	seed(1)
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(load("res://battle.gd"))
	root.add_child(b)

func _process(_d: float) -> bool:
	if b == null or not b.is_inside_tree() or b.waves.is_empty():
		return false
	if not _set_up:
		_set_up = true
		b.set_process(false)
		b.set_process_input(false)
		b.auto_on = true
		b.rng.seed = 1
		b._start_stage()
		var mo := UIKit.mo()
		if mo != null:
			mo.set_user_reduced(_env("GAS_REDUCED", "0") == "1")
		for i in 30:
			b._process(DT)
		b._dbg_thorn("wall")
		b.soldier_pos.x = float(_env("GAS_HERO_X", "200"))
		if b.enemies[0].has("sig"):   # the same lane in every run, whatever the dice said: a short slide to his right
			b.enemies[0].sig.gap = b.soldier_pos.x + float(_env("GAS_GAP", "130"))
		if _env("GAS_OVERLAY", "0") == "1":
			_overlay_on()
	_frame += 1
	if _grab.has(_frame - 2):
		var p := "res://%s/%s.png" % [_out, String(_grab[_frame - 2])]
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(p))
		var wl: Array = b._thorn_walls
		print("picture: %s step %d wall %s hero %.0f,%.0f hp %.2f draw calls %d" % [p, _sim, ("y %.0f born %.2f fade %.2f gap %.0f" % [float(wl[0].y), float(wl[0].born), float(wl[0].fade), float(wl[0].gap)]) if not wl.is_empty() else "none",
			b.soldier_pos.x, b.soldier_pos.y, float(b.pilot_hp) / float(b.pilot_hp_max), int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))])
		_grab.erase(_frame - 2)
	if not _grab.is_empty():
		return false   # the fight stands still until its picture is saved
	if _due.is_empty():
		quit()
		return false
	var keep: Vector2 = b.soldier_pos
	b.shield = b.shield_max
	b.hull = b.hull_max
	for e in b.enemies:
		e.atk_t = 99.0   # it does nothing but this wall
	b._process(DT)
	if _env("GAS_STAY", "0") == "1":
		b.soldier_pos = keep
	_sim += 1
	b.queue_redraw()
	if _ov != null:
		_ov.queue_redraw()
	if _sim >= int(_due[0]):
		_grab[_frame] = "%s%03d" % [_env("GAS_TAG", "gas_"), int(_due.pop_front())]
	return false

# ---- rv_gas: WHAT HURTS, drawn over the picture (GAS_OVERLAY=1; this tool only, nothing of it is in the game).
# For every wall: RED = where the hero's MIDDLE is hurt (battle.gd _thorn_tick: within THORN_WALL_H / 2 + 8 of the
# wall's middle, more than THORN_GAP / 2 - 10 from the lane's middle); WHITE = the same as a solid thing the hero's
# body (28 x 16) would touch; BLUE = the lane's two edges; the yellow cross = the hero's middle. Faint = a wall
# that no longer hurts (thinning away, or it has hit once). GAS_GAP=n: the lane's middle this far from the hero (130).
var _ov: Node2D = null

func _overlay_on() -> void:
	_ov = Node2D.new()
	_ov.z_index = 4000
	b.add_child(_ov)
	_ov.draw.connect(_overlay_draw)

func _overlay_draw() -> void:
	var fw: float = b.FIELD_W
	for w in b._thorn_walls:
		var y: float = float(w.y)
		var g: float = float(w.gap)
		var live: bool = float(w.fade) >= 1.0 and not bool(w.hit)
		var red := Color(1.0, 0.15, 0.15, 0.95 if live else 0.35)
		var hh: float = b.THORN_WALL_H * 0.5 + 8.0
		var hx: float = b.THORN_GAP * 0.5 - 10.0
		_ov.draw_rect(Rect2(0.0, y - hh, g - hx, hh * 2.0), red, false, 1.0)
		_ov.draw_rect(Rect2(g + hx, y - hh, fw - g - hx, hh * 2.0), red, false, 1.0)
		var wh := Color(1.0, 1.0, 1.0, 0.8 if live else 0.3)
		_ov.draw_rect(Rect2(0.0, y - hh + 8.0, g - hx - 14.0, hh * 2.0 - 16.0), wh, false, 1.0)
		_ov.draw_rect(Rect2(g + hx + 14.0, y - hh + 8.0, fw - g - hx - 14.0, hh * 2.0 - 16.0), wh, false, 1.0)
		for sx: float in [g - b.THORN_GAP * 0.5, g + b.THORN_GAP * 0.5]:
			_ov.draw_line(Vector2(sx, y - 60.0), Vector2(sx, y + 60.0), Color(0.3, 0.7, 1.0, 0.9), 1.0)
	var p: Vector2 = b.soldier_pos
	_ov.draw_line(p - Vector2(5.0, 0.0), p + Vector2(5.0, 0.0), Color(1.0, 1.0, 0.2), 1.0)
	_ov.draw_line(p - Vector2(0.0, 5.0), p + Vector2(0.0, 5.0), Color(1.0, 1.0, 0.2), 1.0)
