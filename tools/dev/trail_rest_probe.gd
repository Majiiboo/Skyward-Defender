extends SceneTree
# THE CAMPAIGN TRAIL AT REST AND ON OPEN (review fix of motion phase 3): opens stage_map.tscn in a real window and
# logs (1) the open: the longest main-thread work and frame of its first 20 frames, (2) the page at rest with the next
# stage breathing on screen: the mean and worst main-thread work and the draw calls over 120 frames.
# "main thread" = from the start of a frame (process_frame) to the start of drawing (frame_pre_draw), as motion_probe.
# Needs an override.cfg with its own save folder and a [display] block (480 x 960), as capture.gd:
#   godot --path . --script res://tools/dev/trail_rest_probe.gd      (TP_SAVE: default tools/dev/save_rich.json)

var _f := 0
var _open_proc := 0.0
var _open_frame := 0.0
var _rest_proc: Array[float] = []
var _rest_dc: Array[float] = []
var _last_us := 0
var _proc_us := 0
var _pre_us := 0

func _initialize() -> void:
	if not ProjectSettings.get_setting("application/config/use_custom_user_dir", false):
		push_error("trail_rest_probe: no override.cfg with its own save folder")
		quit(1)
		return
	var sv := OS.get_environment("TP_SAVE")
	if sv == "":
		sv = "tools/dev/save_rich.json"
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(sv))
	if d is Dictionary:
		(d as Dictionary)["perf"] = "balanced"
		Progress.write(d as Dictionary)
	RenderingServer.frame_pre_draw.connect(func() -> void: _pre_us = Time.get_ticks_usec())
	process_frame.connect(func() -> void: _proc_us = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(_on_drawn)
	var sc: Node = (load("res://stage_map.tscn") as PackedScene).instantiate()
	sc.set("_dbg_no_note", 1)
	root.add_child(sc)
	current_scene = sc
	_last_us = Time.get_ticks_usec()

func _on_drawn() -> void:
	_f += 1
	var now := Time.get_ticks_usec()
	var frame_ms := float(now - _last_us) / 1000.0
	_last_us = now
	var proc := float(_pre_us - _proc_us) / 1000.0 if _pre_us > _proc_us else 0.0
	var dc := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	if _f >= 2 and _f <= 20:
		_open_proc = maxf(_open_proc, proc)
		_open_frame = maxf(_open_frame, frame_ms)
	if _f > 150 and _f <= 270:
		_rest_proc.append(proc)
		_rest_dc.append(dc)
	if _f == 271:
		var mean := 0.0
		var worst := 0.0
		for p in _rest_proc:
			mean += p
			worst = maxf(worst, p)
		mean /= maxf(float(_rest_proc.size()), 1.0)
		var dcm := 0.0
		for x in _rest_dc:
			dcm += x
		dcm /= maxf(float(_rest_dc.size()), 1.0)
		print("TRAIL open: worst main thread %.2f ms, worst frame %.1f ms (frames 2-20)" % [_open_proc, _open_frame])
		print("TRAIL rest: main thread mean %.3f ms, worst %.3f ms, draw calls %.0f (120 frames)" % [mean, worst, dcm])
		quit()
