extends SceneTree
# WHAT DOES THE THORNWING'S WALL COST? (REVIEW-gas.md) A stage-5 fight with the Thornwing and a crowd of bugs kept
# at GP_BUGS (40), a wall of poison always on screen (a new one is breathed whenever the last has gone); the fight is
# stepped by hand for GP_FRAMES (1200) frames and what one frame costs is printed: the wall's own drawing
# (_thorn_draw_walls, script time), the whole field's drawing (_draw), and with a window the 2D draw calls and the
# time between frames. Needs its OWN save folder (and a window for the last two):
#   sed 's/skybound_sim/skybound_sim_gas/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
#   godot --path . --resolution 480x960 --script res://tools/dev/gas_perf.gd
# GP_PERF=saver  Battery saver     GP_REDUCED=1  Reduce motion     SIM_THORN3_OFF=gas  the wall before the gas
const DT := 1.0 / 60.0
var b: Node = null
var _set_up := false
var _n := 0
var _frames := 1200
var _calls := 0
var _calls_max := 0
var _t_last := 0
var _gaps: PackedInt64Array = []
var _bugs := 0
var _walls := 0

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("gas_perf: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_frames = int(_env("GP_FRAMES", "1200"))
	var hid := "rook"
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": 5, "selected_elite": false, "stage_unlocked": 5, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": _env("GP_PERF", "balanced"), "reduce_motion": _env("GP_REDUCED", "0") == "1",
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: 5}, "def": {hid: 1}, "tiers": {hid: 0}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: 1}}},
		"turrets": {"loadout": ["", "", "", ""]}, "base": {"slots": ["", "", "", ""], "levels": {}}, "selected_mode": "normal", "hints_on": false}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	Promotion.TWISTS = false
	Engine.max_fps = 0
	seed(1)
	var sub := GDScript.new()
	sub.source_code = "extends \"res://battle.gd\"\nvar gp_wall := 0\nvar gp_draw := 0\nvar gp_n := 0\nfunc _thorn_draw_walls() -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper()\n\tgp_wall += Time.get_ticks_usec() - t0\nfunc _draw() -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper()\n\tgp_draw += Time.get_ticks_usec() - t0\n\tgp_n += 1\n"
	if sub.reload() != OK:
		push_error("gas_perf: the timing script does not parse")
		quit(1)
		return
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(sub)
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
			mo.set_user_reduced(_env("GP_REDUCED", "0") == "1")
		b._dbg_thorn("walldrift")
		_t_last = Time.get_ticks_usec()
		return false
	var now: int = Time.get_ticks_usec()
	if _n > 60:
		_gaps.append(now - _t_last)
		var vp := root.get_viewport_rid()
		var c: int = RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		_calls += c
		_calls_max = maxi(_calls_max, c)
		_bugs += (b.enemies as Array).size()
		_walls += (b._thorn_walls as Array).size()
	_t_last = now
	if _n == 60:
		b.gp_wall = 0
		b.gp_draw = 0
		b.gp_n = 0
	if _n >= _frames + 60:
		var n: float = maxf(float(b.gp_n), 1.0)
		_gaps.sort()
		var sum := 0.0
		for g in _gaps:
			sum += float(g)
		print("GAS PERF %s  perf %s  reduce motion %s  %d frames  bugs on screen avg %.1f  walls on screen avg %.2f" % ["the wall BEFORE the gas" if OS.get_environment("SIM_THORN3_OFF").contains("gas") else "GAS", Perf.mode, _env("GP_REDUCED", "0"), _gaps.size(), float(_bugs) / _gaps.size(), float(_walls) / _gaps.size()])
		print("  the wall's own drawing (script)  %.3f ms a frame      the whole field's drawing (script)  %.3f ms a frame" % [float(b.gp_wall) / n / 1000.0, float(b.gp_draw) / n / 1000.0])
		print("  2D draw calls a frame  avg %.1f  most %d      between two frames  avg %.3f ms  middle %.3f ms  95th %.3f ms" % [float(_calls) / _gaps.size(), _calls_max, sum / _gaps.size() / 1000.0, float(_gaps[_gaps.size() / 2]) / 1000.0, float(_gaps[int(_gaps.size() * 0.95)]) / 1000.0])
		quit()
		return false
	# the crowd kept whole, a wall always falling, nobody dies
	var boss: Dictionary = {}
	for e in b.enemies:
		if String(e.type) == "thornwing":
			boss = e
			e.atk_t = 99.0
			e.hp = e.hp_max
	var want: int = int(_env("GP_BUGS", "40"))
	var guard := 0
	while (b.enemies as Array).size() < want + 1 and guard < 60:
		guard += 1
		b._spawn(["scout", "drifter", "spitter", "diver"][guard % 4])
	if not boss.is_empty() and (b._thorn_walls as Array).is_empty() and not boss.has("sig"):
		b._thorn_start(boss, "wall", false)
	b.pilot_hp = b.pilot_hp_max
	b.shield = b.shield_max
	b.hull = b.hull_max
	b._process(DT)
	b.queue_redraw()
	_n += 1
	return false
