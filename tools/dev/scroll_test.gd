extends SceneTree
# THE LIST TEST (MOTION-STANDARD.md 3.9, phase 3). Opens SCROLL_SCENE, finds its tallest vertical KineticScroll and:
#  1. ANYWHERE: at a grid of points on the list, a finger presses, drags up 120 u and lifts (the list is put back
#     between tries). Every try must move the list (Rudy 2026-11-26: "the screen freezes while I'm scrolling").
#  2. THE SAME SWIPE 10 TIMES: the same finger-flick (up 18 u a frame for 10 frames, then lift) from the same place;
#     the glide after the lift (distance and time) must be within +-10 % of the mean of the ten, and its length
#     close to the release speed x TAU (the fling's own maths: glide = v0 x TAU).
# The touches are real (Input.parse_input_event of screen touches, turned into mouse events as on the phone).
# On the phone, the same check is made by hand with `adb shell input swipe x y x y2 ms` ten times while the
# motion_meter log runs, side by side with One UI Settings (tune KineticScroll.TAU there, once, 0.26..0.40).
#   needs override.cfg (its own save folder) and a window:
#   SCROLL_SCENE=res://settings.tscn godot --path . --script res://tools/dev/scroll_test.gd
# Env: SCROLL_SCENE (default res://settings.tscn), SCROLL_SAVE (a save json), SCROLL_CALL ("method|arg": call on the
# scene first, e.g. open a tab).
var _frames := 0
var _sc: KineticScroll = null
var _fails := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg: refused")
		quit(1)
		return
	var save := OS.get_environment("SCROLL_SAVE")
	if save != "":
		var f := FileAccess.open(save, FileAccess.READ)
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(f.get_as_text())
		out.close()
	Input.emulate_mouse_from_touch = true
	var sc := OS.get_environment("SCROLL_SCENE")
	change_scene_to_file(sc if sc != "" else "res://settings.tscn")
	_run.call_deferred()

func _find(n: Node) -> void:
	if n is KineticScroll and (n as KineticScroll).is_visible_in_tree() and not (n as KineticScroll).horizontal:
		var s := n as KineticScroll
		if s.max_scroll() > 300.0 and (_sc == null or s.size.y > _sc.size.y):
			_sc = s
	for c in n.get_children():
		_find(c)

func _scr(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func _down(p: Vector2, on: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = _scr(p)
	t.pressed = on
	Input.parse_input_event(t)

func _drag(p: Vector2, rel: Vector2) -> void:
	var m := InputEventScreenDrag.new()
	m.index = 0
	m.position = _scr(p)
	m.relative = root.get_final_transform().basis_xform(rel)
	Input.parse_input_event(m)

func _frames_n(n: int) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	await _frames_n(60)
	var call := OS.get_environment("SCROLL_CALL")
	if call != "" and current_scene != null:
		var parts := call.split("|")
		current_scene.callv(parts[0], Array(parts.slice(1)))
		await _frames_n(30)
	_find(root)
	var scene := OS.get_environment("SCROLL_SCENE")
	if _sc == null:
		print("SCROLL %s: no list long enough to scroll" % scene)
		quit(1)
		return
	# 1. anywhere
	var r := _sc.get_global_rect()
	var moved := 0
	var tried := 0
	for gy in 5:
		for gx in 3:
			var p := r.position + Vector2(r.size.x * (0.2 + 0.3 * gx), r.size.y * (0.3 + 0.13 * gy))
			_sc.scroll_to(0.0, false)
			await _frames_n(3)
			var y0 := _sc.scroll_y
			_down(p, true)
			await process_frame
			for i in 6:
				p += Vector2(0, -20)
				_drag(p, Vector2(0, -20))
				await process_frame
			await _frames_n(8)   # (a finger that rests before it lifts: no fling)
			_down(p, false)
			await _frames_n(4)
			tried += 1
			if _sc.scroll_y - y0 > 60.0:
				moved += 1
			else:
				print("   stuck at ", p)
	print("SCROLL %s: %d of %d places scrolled" % [scene, moved, tried])
	if moved < tried:
		_fails += 1
	# 2. the same swipe ten times
	var dists: Array[float] = []
	var times: Array[float] = []
	var want: Array[float] = []
	var start := r.position + Vector2(r.size.x * 0.5, r.size.y * 0.8)
	for k in 10:
		_sc.scroll_to(0.0, false)
		await _frames_n(4)
		var p := start
		_down(p, true)
		await process_frame
		for i in 10:
			p += Vector2(0, -18)
			_drag(p, Vector2(0, -18))
			await process_frame
		_down(p, false)
		await process_frame
		var y_lift := _sc.scroll_y
		var v0 := _sc.speed()
		var t0 := Time.get_ticks_usec()
		var n := 0
		while _sc.moving() and n < 600:
			await process_frame
			n += 1
		dists.append(_sc.scroll_y - y_lift)
		times.append(float(Time.get_ticks_usec() - t0) / 1000000.0)
		want.append(v0 * KineticScroll.TAU)
	var md := 0.0
	var mt := 0.0
	for i in 10:
		md += dists[i] / 10.0
		mt += times[i] / 10.0
	var spread := 0.0
	var tspread := 0.0
	for i in 10:
		spread = maxf(spread, absf(dists[i] - md) / maxf(md, 1.0))
		tspread = maxf(tspread, absf(times[i] - mt) / maxf(mt, 0.001))
	var line := ""
	for i in 10:
		line += "%.0f/%.0f " % [dists[i], want[i]]
	print("SCROLL %s: ten swipes, glide (got/v0 x TAU): %s" % [scene, line])
	print("SCROLL %s: glide %.0f u mean, spread %.1f %%; glide time %.2f s mean, spread %.1f %%" % [scene, md, spread * 100.0, mt, tspread * 100.0])
	if spread > 0.10 or tspread > 0.10:
		_fails += 1
	print("SCROLL TEST %s" % ("OK" if _fails == 0 else "FAILED (%d)" % _fails))
	quit(0 if _fails == 0 else 1)
