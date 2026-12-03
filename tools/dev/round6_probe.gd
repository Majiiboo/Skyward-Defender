extends SceneTree
# ROUND 6 PROBE (night round 6): the save writes and leaks the round-6 fixes are about, measured headless.
#   1. FIGHT ENDS: a fight is made, runs a second on AUTO, then ends (lost and won in turn) by its own
#      _end_run; prints the real save writes that end made, how long it took, and the orphan nodes and
#      objects left once the fight is freed.
#   2. HOME: hub.tscn built and freed again and again: how long its build takes and how many real writes.
# Needs its own save folder (override.cfg), it writes a save:
#   cp tools/sim_override.cfg override.cfg
#   godot --headless --path . --script res://tools/dev/round6_probe.gd
#   rm override.cfg
# Env: R6_FIGHTS (10), R6_HOMES (8), R6_STAGE (12). SAVEIO_MEMO=1 turns on SaveIO's same-frame memo, which is
# off by default while a --script tool runs.

var _step := 0
var _b: Node = null
var _hub: Node = null
var _i := 0
var _wait := 0
var _fights := 10
var _homes := 8
var _stage := 12
var _end_us: Array = []
var _end_w: Array = []
var _orph: Array = []
var _objs: Array = []
var _home_us: Array = []
var _home_w: Array = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("round6_probe: no override.cfg with a custom user dir; the real save is not touched, stopping")
		quit(1)
		return
	if OS.get_environment("R6_FIGHTS") != "":
		_fights = int(OS.get_environment("R6_FIGHTS"))
	if OS.get_environment("R6_HOMES") != "":
		_homes = int(OS.get_environment("R6_HOMES"))
	if OS.get_environment("R6_STAGE") != "":
		_stage = int(OS.get_environment("R6_STAGE"))
	_put_save()
	Engine.max_fps = 0
	print("ROUND 6 PROBE  fights %d (stage %d)  homes %d  memo %s" % [_fights, _stage, _homes, OS.get_environment("SAVEIO_MEMO")])

func _put_save() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/dev/save_rich.json"))
	d["hints_on"] = false
	d["selected_stage"] = _stage
	d["selected_elite"] = false
	d["auto_play"] = true
	d["sound_on"] = false
	d["music_on"] = false
	d.erase("resume")
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func _process(_d: float) -> bool:
	match _step:
		0:   # a new fight
			if _i >= _fights:
				_step = 3
				_i = 0
				return false
			_b = Node2D.new()
			_b.name = "Battle"
			_b.set_script(load("res://battle.gd"))
			root.add_child(_b)
			_wait = 0
			_step = 1
		1:   # let it fly a second, then end it
			_wait += 1
			if _wait == 2:
				_b.set("auto_on", true)
			if _wait >= 60:
				var w0 := SaveIO.writes
				var t0 := Time.get_ticks_usec()
				_b.call("_end_run", _i % 2 == 1)   # lost, won, lost, ...
				_end_us.append(Time.get_ticks_usec() - t0)
				_end_w.append(SaveIO.writes - w0)
				_b.queue_free()
				_b = null
				_wait = 0
				_step = 2
		2:   # freed: count what is left
			_wait += 1
			if _wait >= 3:
				_orph.append(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)))
				_objs.append(int(Performance.get_monitor(Performance.OBJECT_COUNT)))
				_i += 1
				_step = 0
		3:   # Home, built and freed
			if _i >= _homes:
				_report()
				return true
			if _hub == null:
				var ps: PackedScene = load("res://hub.tscn")
				var w0 := SaveIO.writes
				var t0 := Time.get_ticks_usec()
				_hub = ps.instantiate()
				root.add_child(_hub)
				_home_us.append(Time.get_ticks_usec() - t0)
				_home_w.append(SaveIO.writes - w0)
				_wait = 0
			else:
				_wait += 1
				if _wait >= 4:
					_hub.queue_free()
					_hub = null
					_i += 1
	return false

func _avg(a: Array, from: int = 0) -> float:
	var s := 0.0
	var n := 0
	for i in range(from, a.size()):
		s += float(a[i])
		n += 1
	return s / maxf(n, 1.0)

func _report() -> void:
	print("FIGHT ENDS (lost on even, won on odd)")
	for i in _end_us.size():
		print("  fight %2d  %s  end %6.1f ms  real writes %d  then orphans %d  objects %d" % [i + 1, "won " if i % 2 == 1 else "lost", float(_end_us[i]) / 1000.0, int(_end_w[i]), int(_orph[i]), int(_objs[i])])
	print("  average end (fights 2+): %.1f ms, %.1f writes" % [_avg(_end_us, 1) / 1000.0, _avg(_end_w, 1)])
	print("HOME BUILDS")
	for i in _home_us.size():
		print("  home %d  build %6.1f ms  real writes %d" % [i + 1, float(_home_us[i]) / 1000.0, int(_home_w[i])])
	print("  average build (builds 2+): %.1f ms, %.1f writes" % [_avg(_home_us, 1) / 1000.0, _avg(_home_w, 1)])
	print("ROUND 6 PROBE DONE")
