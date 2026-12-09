extends SceneTree
# How heavy is the fight? Runs the real battle at a late, crowded stage on the autopilot for a fixed
# number of frames and prints what one frame costs: the fight's own script time (_process, _draw and
# the two layers _draw_fx / _draw_hud), split by function, what is on screen, and (with a window) what
# the renderer is asked to draw.
#
# It needs its OWN save folder (override.cfg with a custom user dir), like the simulator:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_perf_sim"\n' > override.cfg
# Headless (script cost only; the drawing code still runs, the picture is thrown away):
#   godot --headless --path . --script res://tools/dev/perf_probe.gd
# With a window (adds draw calls, the renderer's time and texture memory):
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
#   godot --path . --script res://tools/dev/perf_probe.gd
#   rm override.cfg
#
# Settings (environment variables):
#   PROBE_STAGE   the stage (55)            PROBE_FRAMES  frames measured (3600 = one minute at 60 a second)
#   PROBE_WARM    frames played first, not measured (1500: the crowd is whole from wave 4)
#   PROBE_SEED    the dice (1): the same seed plays the same fight, so two builds can be compared
#   PROBE_EVOS    1 = every evolution taken at the start (default), 0 = none
#   PROBE_HLV / PROBE_WLV  hero level (12) and weapon level (3): a weak kit keeps the sky full
#   PROBE_PERF    saver | balanced | full: the Settings performance mode (balanced)
#   PROBE_HERO    the hero (rook)           PROBE_SHOT=path.png  save one picture of the fight at the end (window only)
#   PROBE_OLD_SHAPES=1  circles and soft lights the old way (Backdrop.FAST_SHAPES off)   PROBE_CENSUS=1  see draw_census.sh
#   PROBE_SPLIT   0 = do not time the single functions (the totals are then free of the timers' own cost)
# The hero and the base cannot die while it runs (their health is put back every frame), so every
# run lasts the same number of frames.

const DT := 1.0 / 60.0
# functions timed one by one (name -> the arguments they take); all return nothing
const TICKS := ["_auto_pilot", "_aim_and_fire", "_update_drone", "_spawn_step", "_update_runners", "_update_strikes", "_update_patches",
	"_update_special", "_hk_tick", "_update_supply", "_update_support", "_update_streak", "_update_ability", "_update_pulse", "_update_wing",
	"_update_bullets", "_update_fire_patches", "_update_enemies", "_update_gems", "_update_shards", "_step_effects", "_pilot_motion",
	"_bc_tick", "_hevo_tick", "_hevo_tick2", "_hevo_tick3", "_hevo_tick4", "_evo_tick"]
const DRAWS := ["_draw", "_draw_fx", "_draw_hud", "_draw_core_base", "_draw_shards", "_hevo_draw", "_hevo_draw2", "_hevo_draw3", "_hevo_draw4",
	"_draw_drone", "_draw_pulse", "_draw_lanes", "_draw_strikes", "_draw_special", "_draw_special_solid",
	"_draw_auto_btn", "_draw_objectives_banner", "_draw_drone_light", "_draw_zaps", "_draw_lava_pools", "_draw_hurt_edge", "_draw_fire_patches", "_draw_wing_chip",
	"_draw_core_rings", "_draw_overdrive", "_draw_streak", "_draw_support", "_draw_move_tip", "_draw_guard", "_draw_guard_light", "_draw_bossfx", "_draw_poison", "_hk_draw"]
const DRAWS_E := ["_draw_enemy"]                      # (e: Dictionary)
const DRAWS_ES := ["_draw_status", "_draw_variant", "_draw_mark", "_draw_runner", "_draw_weak"]   # (e: Dictionary, size: float)

var b: Node = null
var _frame := 0
var _warm := 1500
var _frames := 3600
var _split := true
var _windowed := false
var _proc: PackedInt64Array = []
var _counts := {}
var _count_max := {}
var _rs := {}
var _rs_n := 0
var _mem0 := 0.0
var _obj0 := 0.0
var _t_start := 0
var _done := false
var _shot := ""
var _hid := "rook"
var _set_up := false

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("perf_probe: no override.cfg with a custom user dir; the real save is not touched, stopping")
		quit(1)
		return
	_windowed = DisplayServer.get_name() != "headless"
	_warm = int(_env("PROBE_WARM", "1500"))
	_frames = int(_env("PROBE_FRAMES", "3600"))
	_split = _env("PROBE_SPLIT", "1") != "0"
	_shot = _env("PROBE_SHOT", "")
	var stage := int(_env("PROBE_STAGE", "55"))
	var hid := _env("PROBE_HERO", "rook")
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": stage, "selected_elite": false, "stage_unlocked": stage, "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": _env("PROBE_PERF", "balanced"),
		"hero": {"selected": hid, "owned": ["rook", hid] if hid != "rook" else ["rook"], "levels": {hid: int(_env("PROBE_HLV", "12"))}, "def": {hid: 1}, "tiers": {hid: 4}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": Arsenal.ORDER.duplicate(), "levels": {cls: int(_env("PROBE_WLV", "3"))}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "hangar"], "levels": {"shield_gen": 6, "repair_bay": 6, "armory": 6, "hangar": 6}},
		"drone": {"body": "striker", "pod": "beam", "level": 6}}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	Engine.max_fps = 0   # as fast as it goes: the probe times the work, it does not wait for the screen
	Promotion.TWISTS = false
	if _env("PROBE_OLD_SHAPES", "0") == "1":   # the circles and soft lights drawn the old way (many one-off circles), to compare pictures and cost
		Backdrop.FAST_SHAPES = false
	seed(int(_env("PROBE_SEED", "1")))
	var scr: Script = load("res://battle.gd")
	if _split:
		var sub := GDScript.new()
		sub.source_code = _source()
		var err := sub.reload()
		if err != OK:
			push_error("perf_probe: the timing wrapper did not compile (a wrapped function changed its arguments?)")
			quit(1)
			return
		scr = sub
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(scr)
	root.add_child(b)
	_hid = hid
	print("PROBE stage %d  hero %s Lv.%s  weapon Lv.%s  perf %s  %s  warm %d + %d frames at 60 a second  split %s" % [stage, hid, _env("PROBE_HLV", "12"), _env("PROBE_WLV", "3"),
		Perf.mode, "window %s" % str(root.size) if _windowed else "headless", _warm, _frames, "on" if _split else "off"])

# a script that extends the fight and times the listed functions around the real ones
func _source() -> String:
	var s := "extends \"res://battle.gd\"\nvar _pp_sum := {}\nvar _pp_n := {}\nvar _pp_max := {}\nvar _pp_all := {}\nvar _pp_on := false\n"
	s += "func _pp(k: String, t0: int) -> void:\n\tif not _pp_on:\n\t\treturn\n\tvar d: int = Time.get_ticks_usec() - t0\n\t_pp_sum[k] = int(_pp_sum.get(k, 0)) + d\n\t_pp_n[k] = int(_pp_n.get(k, 0)) + 1\n\tif d > int(_pp_max.get(k, 0)):\n\t\t_pp_max[k] = d\n\tif k == \"_draw\" or k == \"_draw_fx\" or k == \"_draw_hud\":\n\t\tif not _pp_all.has(k):\n\t\t\t_pp_all[k] = PackedInt64Array()\n\t\t_pp_all[k].append(d)\n"
	for n in TICKS:
		s += "func %s(delta: float) -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper(delta)\n\t_pp(\"%s\", t0)\n" % [n, n]
	for n in DRAWS:
		s += "func %s() -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper()\n\t_pp(\"%s\", t0)\n" % [n, n]
	for n in DRAWS_E:
		s += "func %s(e: Dictionary) -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper(e)\n\t_pp(\"%s\", t0)\n" % [n, n]
	s += "func _draw_card_row(at: Vector2) -> void:
	var t0: int = Time.get_ticks_usec()
	super(at)
	_pp(\"_draw_card_row\", t0)
"
	for n in DRAWS_ES:
		s += "func %s(e: Dictionary, size: float) -> void:\n\tvar t0: int = Time.get_ticks_usec()\n\tsuper(e, size)\n\t_pp(\"%s\", t0)\n" % [n, n]
	return s

func _count(k: String, v: int) -> void:
	_counts[k] = int(_counts.get(k, 0)) + v
	_count_max[k] = maxi(int(_count_max.get(k, 0)), v)

func _process(_d: float) -> bool:
	if b == null or _done or not b.is_inside_tree() or b.waves.is_empty():
		return false   # (its _ready has not run yet)
	if not _set_up:
		# once its _ready has run: the probe steps it by hand, on seeded dice, with the evolutions on
		_set_up = true
		b.set_process(false)
		b.set_process_input(false)
		b.auto_on = true
		seed(int(_env("PROBE_SEED", "1")))
		b.rng.seed = int(_env("PROBE_SEED", "1"))
		b._start_stage()   # again, now on the seeded dice
		if _env("PROBE_EVOS", "1") != "0":
			for id in Cards.FUSIONS:
				if String(id).begins_with("sig_") and String(id) != "sig_" + _hid:
					continue
				b.card_levels[id] = 1
				b._fuse(id)
	if _frame == _warm:
		if _split:
			b._pp_on = true
		_mem0 = Performance.get_monitor(Performance.MEMORY_STATIC)
		_obj0 = Performance.get_monitor(Performance.OBJECT_COUNT)
		_t_start = Time.get_ticks_usec()
		if _env("PROBE_CENSUS", "0") == "1":   # (after tools/dev/draw_census.sh: who draws what)
			load("res://tools/dev/draw_census.gd").on = true
	if _frame >= _warm + _frames:
		_done = true
		if _env("PROBE_CENSUS", "0") == "1":
			var dc: Script = load("res://tools/dev/draw_census.gd")
			dc.on = false
			dc.frames = _frames
			dc.report()
		_report()
		return false
	_frame += 1
	# the test player: takes the first card and the first supply offered, cannot die
	if b._supply_open:
		b._supply_pick(0)
	if b.picking:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	b.pilot_hp = b.pilot_hp_max
	b.shield = b.shield_max
	b.hull = b.hull_max
	if b.stage_cleared or b.game_over or b.paused:
		push_error("perf_probe: the fight stopped at frame %d (cleared %s, over %s, paused %s); use fewer frames or a weaker kit" % [_frame, b.stage_cleared, b.game_over, b.paused])
		_done = true
		_report()
		return false
	var t0: int = Time.get_ticks_usec()
	b._process(DT)
	var dt: int = Time.get_ticks_usec() - t0
	if _frame > _warm:
		_proc.append(dt)
		_count("enemies", b.enemies.size())
		_count("hero bullets", b.bullets.size())
		_count("enemy bullets", b.enemy_bullets.size())
		_count("gems and coins", b.gems.size())
		_count("effects (fxs)", b.fxs.size())
		_count("sparks", b.sparks.size())
		_count("rings", b.rings.size())
		_count("floating numbers", b.floaters.size())
		_count("zaps", b.zaps.size())
		_count("death shards", b._shards.size())
		if _windowed:
			_rs_n += 1
			var vp: RID = root.get_viewport_rid()
			_rs_add("draw calls (2D)", RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
			_rs_add("primitives (2D)", RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME))
			_rs_add("objects (2D)", RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME))
	return false

func _rs_add(k: String, v: int) -> void:
	_rs[k] = int(_rs.get(k, 0)) + v
	_count_max["rs " + k] = maxi(int(_count_max.get("rs " + k, 0)), v)

func _ms(us: float) -> String:
	return "%.3f" % (us / 1000.0)

func _report() -> void:
	var n: int = maxi(_proc.size(), 1)
	var wall: float = float(Time.get_ticks_usec() - _t_start)
	var sum := 0
	var worst := 0
	for v in _proc:
		sum += v
		worst = maxi(worst, v)
	var sorted := _proc.duplicate()
	sorted.sort()
	var p99: int = sorted[mini(int(sorted.size() * 0.99), sorted.size() - 1)] if not sorted.is_empty() else 0
	print("")
	print("FRAME COST (milliseconds; a phone at 60 a second has 16.7 for everything)")
	# the middle frame is the honest number on a busy PC: one stall from another program moves the average, not the middle
	var mid: int = sorted[sorted.size() / 2] if not sorted.is_empty() else 0
	print("  %-28s %9s %9s %9s %9s" % ["", "middle", "average", "99 in 100", "worst"])
	print("  %-28s %9s %9s %9s %9s" % ["_process (the rules)", _ms(mid), _ms(float(sum) / n), _ms(p99), _ms(worst)])
	print("  %-28s %9s   (c2b: 95 in 100)" % ["_process, 95 in 100", _ms(sorted[mini(int(sorted.size() * 0.95), sorted.size() - 1)] if not sorted.is_empty() else 0)])
	if _split:
		var script_mid: float = float(mid)
		var script_total: float = float(sum) / n
		for k in ["_draw", "_draw_fx", "_draw_hud"]:
			if b._pp_n.has(k):
				var all: PackedInt64Array = b._pp_all[k]
				all.sort()
				print("  %-28s %9s %9s %9s %9s   (%d frames drawn)" % [k + (" (the field)" if k == "_draw" else (" (light layer)" if k == "_draw_fx" else " (top bar)")),
					_ms(all[all.size() / 2]), _ms(float(b._pp_sum[k]) / float(b._pp_n[k])), _ms(all[mini(int(all.size() * 0.99), all.size() - 1)]), _ms(float(b._pp_max[k])), int(b._pp_n[k])])
				print("  %-28s %9s   (c2b: 95 in 100)" % [k + ", 95 in 100", _ms(all[mini(int(all.size() * 0.95), all.size() - 1)])])
				script_mid += float(all[all.size() / 2])
				script_total += float(b._pp_sum[k]) / float(b._pp_n[k])
		print("  %-28s %9s %9s" % ["the fight script, all told", _ms(script_mid), _ms(script_total)])
	print("  %-28s %9s   (everything: script, engine, renderer; %d frames in %.1f s = %.0f a second)" % ["one whole frame, wall clock", _ms(wall / n), n, wall / 1.0e6, n * 1.0e6 / maxf(wall, 1.0)])
	if _split:
		print("")
		print("BY FUNCTION (average ms a frame, calls a frame, worst single call)")
		var keys: Array = b._pp_sum.keys()
		keys.sort_custom(func(x, y): return int(b._pp_sum[x]) > int(b._pp_sum[y]))
		for k in keys:
			print("  %-24s %8s %8.1f %9s" % [k, _ms(float(b._pp_sum[k]) / n), float(b._pp_n[k]) / n, _ms(float(b._pp_max[k]))])
	print("")
	print("ON SCREEN (average / most)")
	for k in _counts:
		print("  %-20s %7.1f %6d" % [k, float(_counts[k]) / n, int(_count_max[k])])
	print("  most enemies at once (the fight's own count): %d   wave %d of %d   run level %d" % [int(b.stat_peak), int(b.wave_index) + 1, b.waves.size(), int(b.run_level)])
	if _windowed and _rs_n > 0:
		print("")
		print("RENDERER (average / most a frame)")
		for k in _rs:
			print("  %-20s %8.1f %7d" % [k, float(_rs[k]) / _rs_n, int(_count_max["rs " + k])])
		print("  texture memory %.1f MB   video memory %.1f MB" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0])
	print("")
	print("MEMORY  static %.1f MB (%+.2f MB over the measured frames)   objects %d (%+d)   nodes %d" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		(Performance.get_monitor(Performance.MEMORY_STATIC) - _mem0) / 1048576.0, int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_COUNT) - _obj0), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	if _shot != "" and _windowed:
		root.get_texture().get_image().save_png(_shot)
		print("picture saved: ", _shot)
	quit()
