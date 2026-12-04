extends SceneTree
# HOME AFK PROBE (Rudy's phone notes 2026-12-04, item 4): plays Home for HP_SECS seconds (default 200) with nobody
# touching it and logs, once a second, the far fight behind Home: where the hero is, how many shots he fired, how
# many bugs are on screen, and Motion's frame state. On the way it opens a page and comes back, sends the app to the
# background and back (with a 90 s gap on Motion's clock), and puts a pop-up over Home.
# It counts what Rudy saw:
#   frozen  seconds in which the hero did not move while Home was on screen (the 20 s park was this)
#   blind   shots fired while no bug was on screen
#   cut     shots that vanished in the open sky while still clearly drawn (the "invisible wall")
#   empty   seconds with no bug on screen at all
# Run (own save folder: override.cfg first; --fixed-fps runs it faster than real time):
#   sed 's/skybound_sim/skybound_sim_x/' tools/sim_override.cfg > override.cfg
#   godot --headless --fixed-fps 60 --path . --script res://tools/dev/home_afk_probe.gd
#   rm override.cfg
# Env: HP_SECS (length), HP_SAVE (a save copied in first, default tools/dev/save_rich.json).
# HP_LITE=1: battery saver / Remove animations: the still Home must hold no shot, muzzle flash or cone.
# over: frames with a bug drawn over the stage block (16:9 phones and tablets: set the window height in override.cfg).
# Prints HOME AFK OK when frozen == 0, blind == 0, cut == 0 and over == 0 (HP_LITE: still, no shot, no flash).

var _hub: Node = null
var _afk: Node = null
var _t := 0.0
var _frame := 0
var _secs := 200.0
var _next_log := 1.0
var _last_pos := Vector2.INF
var _moved_sec := false
var _shots_at := 0
var _frozen := 0
var _blind := 0
var _cut := 0
var _empty := 0
var _over := 0      # frames with a bug (or the boss) drawn over the stage block (its bottom: hub menu_floor)
var _misses := 0    # shots that flew on above the haze line (missed)
var _missed_sn := {}
var _shots_total := 0
var _lite := false  # HP_LITE=1: battery saver / Remove animations (no ambient steps): nothing may hang in the air
var _shots_sec := 0
var _blind_sec := 0
var _prev_bullets := {}   # sn -> [pos, alpha]
var _events := [[45.0, "page"], [58.0, "home"], [80.0, "background"], [81.0, "resume"], [110.0, "popup"], [125.0, "popup_close"]]
var _popup_layers: Array = []
var _on_page := false
var _prev_vis := -1
# HP_SHOTS=<folder> (windowed runs only, not --headless): pictures of the screen at these times
var _shot_dir := ""
var _shots_at_t: Array = [3.0, 12.0, 30.0, 30.1, 30.2, 30.3, 30.4, 30.5, 61.0, 90.0, 115.0, 135.0, 170.0]

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("home_afk_probe.gd: no override.cfg with a custom user dir, refused")
		quit(1)
		return
	var sv := OS.get_environment("HP_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var text := f.get_as_text()
		var d = JSON.parse_string(text)
		if typeof(d) == TYPE_DICTIONARY:   # Home on its own: no gift-hero moment and no What's New over it
			d["boss_gift"] = 2
			WhatsNew.mark(d)
			text = JSON.stringify(d)
		var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		out.store_string(text)
		out.close()
	_shot_dir = OS.get_environment("HP_SHOTS")
	if _shot_dir != "":
		DirAccess.make_dir_recursive_absolute(_shot_dir)
	if OS.get_environment("HP_SECS") != "":
		_secs = float(OS.get_environment("HP_SECS"))
	_lite = OS.get_environment("HP_LITE") == "1"
	if _lite and _motion() != null:
		_motion().set("ambient_off", true)
		_events.clear()   # (no page trips: the still picture itself is checked)
		print("HOME AFK PROBE: battery saver / Remove animations (no ambient steps)")
	change_scene_to_file("res://hub.tscn")

func _motion() -> Node:
	return root.get_node_or_null("Motion")

func _visible_bugs() -> int:
	var n := 0
	for e: Dictionary in _afk.get("_enemies"):
		if _afk.has_method("on_screen"):
			if bool(_afk.call("on_screen", e)):
				n += 1
		elif float((e.pos as Vector2).y) >= float(_afk.get("fly_top")) - 70.0:   # (the old fade-in: half drawn from here)
			n += 1
	return n

func _shot_alpha(p: Vector2) -> float:
	if _afk.has_method("shot_alpha"):
		return float(_afk.call("shot_alpha", p))
	return 1.0   # the old code drew every shot whole until it was cut

func _event(what: String) -> void:
	print("  [event %5.1f] %s" % [_t, what])
	var mo := _motion()
	match what:
		"page":
			_hub.call("_on_nav_tap", "NavQuests", "res://quests.tscn")
			_on_page = true
		"home":
			_hub.call("_on_nav_tap", "NavBattle", "")
			_on_page = false
		"background":
			root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		"resume":
			if mo != null:
				mo.set("_now", float(mo.get("_now")) + 90.0)   # the phone slept 90 s
			root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		"popup":
			var before := _hub.get_children()
			_hub.call("_dbg_power")   # the real "not enough fuel" sheet (a UIKit.sheet layer on the hub)
			for l in _hub.get_children():
				if not before.has(l):
					_popup_layers.append(l)
			print("    pop-up layers: %d" % _popup_layers.size())
		"popup_close":
			for l in _popup_layers:
				if is_instance_valid(l):
					UIKit.close_sheet(l as Node)
			_popup_layers.clear()

func _process(delta: float) -> bool:
	_frame += 1
	if _hub == null:
		if current_scene != null and current_scene.has_node("AFK"):
			_hub = current_scene
			_afk = _hub.get_node("AFK")
			print("HOME AFK PROBE: %d s, hub ready at frame %d" % [int(_secs), _frame])
		elif _frame > 600:
			print("HOME AFK PROBE: no hub")
			return true
		return false
	_t += delta
	if _frame == 90 and _afk.has_method("shot_alpha"):   # where the haze is: bugs come out of it, missed shots go into it
		var far: Node2D = _afk.get("_far")
		var gone := float(_afk.get("fly_top"))
		while gone > -3000.0 and float(_afk.call("shot_alpha", Vector2(240, gone))) > 0.0:
			gone -= 2.0
		print("  layout: size=%s fly_top=%d menu_floor(screen)=%d far layer at screen y %d; shots gone at far y %d = screen y %d" % [
			str((_afk as Control).size), int(float(_afk.get("fly_top"))), int(float(_afk.get("menu_floor"))),
			int(far.position.y), int(gone), int(far.position.y + gone * far.scale.y)])
	while not _events.is_empty() and _t >= float(_events[0][0]):
		_event(String(_events.pop_front()[1]))
	var home_on: bool = (_afk as CanvasItem).is_visible_in_tree()
	var pos: Vector2 = _afk.get("_soldier")
	if pos != _last_pos:
		_moved_sec = true
	_last_pos = pos
	# his shots: a new one with nothing on screen is blind; one gone while still clearly drawn and not on a bug is cut
	var sn: int = int(_afk.get("_shot_n"))
	var vis := _visible_bugs()
	if sn != _shots_at:
		_shots_sec += sn - _shots_at
		_shots_total += sn - _shots_at
		if vis == 0 and _prev_vis == 0:   # (nothing on screen this frame nor the last: the probe may run before or after the wallpaper)
			_blind_sec += sn - _shots_at
		_shots_at = sn
	var now := {}
	for b: Dictionary in _afk.get("_bullets"):
		now[int(b.sn)] = [b.pos, _shot_alpha(b.pos)]
	if home_on:
		for k: int in _prev_bullets:
			if not now.has(k):
				var last: Array = _prev_bullets[k]
				var lp: Vector2 = last[0]
				var near := false
				for e: Dictionary in _afk.get("_enemies"):
					if lp.distance_to(e.pos) < float(e.r) + 30.0:
						near = true
						break
				# (an enemy just burst there is gone from the list: a stop next to one of this frame's bursts is a hit)
				for r: Dictionary in _afk.get("_rings"):
					if lp.distance_to(r.pos) < float(r.r) + 30.0:
						near = true
						break
				var far_l: Node2D = _afk.get("_far")
				var sy: float = far_l.position.y + lp.y * far_l.scale.y   # (on screen: a shot that leaves past the top edge is not cut)
				if not near and float(last[1]) > 0.15 and sy > 0.0:
					_cut += 1
					if _cut <= 10:
						print("    cut shot at t=%.2f far %s, still %.2f drawn" % [_t, str(lp), float(last[1])])
	_prev_bullets = now
	_prev_vis = vis
	# a bug or the boss drawn over the stage block (its bottom is hub's menu_floor, in screen px); misses counted
	var mf: float = float(_afk.get("menu_floor"))
	var farn: Node2D = _afk.get("_far")
	if home_on and mf > 0.0 and farn != null:
		var ft: float = float(_afk.get("fly_top"))
		var over := false
		for e: Dictionary in _afk.get("_enemies"):
			var ey: float = float((e.pos as Vector2).y)
			var a := clampf((ey - (ft - 100.0)) / 60.0, 0.0, 1.0)
			if a > 0.25 and farn.position.y + (ey - float(e.size) * 0.35) * farn.scale.y < mf:
				over = true
		if String(_afk.get("_boss")) != "" and farn.position.y + (ft + 40.0 - 70.0) * farn.scale.y < mf:
			over = true
		if over:
			_over += 1
			if _over <= 5:
				print("    over the stage block at t=%.2f" % _t)
		for b: Dictionary in _afk.get("_bullets"):
			if float((b.pos as Vector2).y) < ft - 64.0 and not _missed_sn.has(int(b.sn)):
				_missed_sn[int(b.sn)] = true
				_misses += 1
	if _t >= _next_log:
		_next_log += 1.0
		var mo := _motion()
		var frozen_now := home_on and not _moved_sec
		if frozen_now:
			_frozen += 1
		if home_on and vis == 0:
			_empty += 1
		_blind += _blind_sec
		print("t=%3d %-5s hero=(%4d,%4d)%s shots=%2d blind=%d bugs=%d/%d bullets=%d  motion=%s fps_cap=%d low=%s" % [
			int(_t), "home" if home_on else "page", int(pos.x), int(pos.y), " FROZEN" if frozen_now else "",
			_shots_sec, _blind_sec, vis, (_afk.get("_enemies") as Array).size(), (_afk.get("_bullets") as Array).size(),
			String(mo.get("family")) if mo != null else "?", Engine.max_fps, str(OS.low_processor_usage_mode)])
		_moved_sec = false
		_shots_sec = 0
		_blind_sec = 0
	if _shot_dir != "" and not _shots_at_t.is_empty() and _t >= float(_shots_at_t[0]):
		var at := float(_shots_at_t.pop_front())
		var img := root.get_texture().get_image()
		if img != null and not img.is_empty():
			var p := "%s/home_t%05.1f.png" % [_shot_dir, at]
			img.save_png(p)
			print("    picture %s" % p)
	if _t >= _secs:
		print("HOME AFK PROBE: frozen=%d s, blind shots=%d, cut shots=%d, seconds with no bug on screen=%d, frames over the stage block=%d, shots fired=%d, missed (flew on off the top)=%d" % [
			_frozen, _blind, _cut, _empty, _over, _shots_total, _misses])
		if _lite:   # (the hero stands still on purpose here: only the still picture is checked)
			var still_ok: bool = int(_afk.get("_shot_n")) == 0 and (_afk.get("_bullets") as Array).is_empty() and float(_afk.get("_flash")) == 0.0 and float(_afk.get("_fire_t")) >= 0.16
			print("  battery saver: shots %d, bullets %d, flash %.2f, since last shot %.1f s, bugs %d -> %s" % [int(_afk.get("_shot_n")),
				(_afk.get("_bullets") as Array).size(), float(_afk.get("_flash")), float(_afk.get("_fire_t")), (_afk.get("_enemies") as Array).size(),
				"still OK" if still_ok else "SHOT HANGING"])
			print("HOME AFK OK" if still_ok and _over == 0 else "HOME AFK FAIL")
			return true
		print("HOME AFK OK" if _frozen == 0 and _blind == 0 and _cut == 0 and _over == 0 else "HOME AFK FAIL")
		return true
	return false
