extends SceneTree
# Pictures of the ENEMY SHOTS and of the THORNWING'S WALL in the real fight (REVIEW-shots2.md).
# It needs its OWN save folder (override.cfg with a custom user dir) and a window:
#   sed 's/skybound_sim/skybound_sim_shots2/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
#   S2_MODE=row S2_STAGE=35 S2_OUT=captures_review/shots2/x godot --path . --script res://tools/dev/shots2_capture.gd
#   (add --resolution 864x1872 for a phone's sharpness)       rm override.cfg
# S2_MODE:
#   row    every hostile shot kind in two rows (ordinary, then the bosses'), high in the sky and again over the ground
#   fight  the stage played by the autopilot; a picture whenever S2_MIN enemy shots are in the air (at most S2_N, 90 frames apart)
#   thorn  the Thornwing's wall from the rear to the hero (S2_WALL_Y: the hero's height above the base)
# S2_STAGE (the planet behind it), S2_OUT (folder), S2_REDUCED=1 (Reduce motion), S2_PERF=saver (battery saver),
# S2_SEED, S2_MAX (fight: frames played at most), S2_FROM (fight: no picture before this frame)
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _set_up := false
var _out := ""
var _mode := "row"
var _shots := 0
var _last := -999
var _grab := {}     # frame -> name: the picture of that frame is saved one frame later (it has been drawn by then)
var _hold := 0
var _wall_f := -1
var _sim := 0

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

# S2_THEME=fortress: a whole base theme fielded (review); S2_SELMODE=horde|bossrush; S2_SPEED=1.5|2 (the fight's own speed)
func _slots() -> Array:
	var th := _env("S2_THEME", "")
	if th != "" and Base.THEMES.has(th):
		return (Base.THEMES[th].bld as Array).duplicate()
	return ["shield_gen", "repair_bay", "armory", "hangar"]

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("shots2_capture: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_mode = _env("S2_MODE", "row")
	_out = _env("S2_OUT", "captures_review/shots2")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	var stage := int(_env("S2_STAGE", "8"))
	var hid := _env("S2_HERO", "rook")
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": stage, "selected_elite": false, "stage_unlocked": stage, "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": _env("S2_PERF", "balanced"), "reduce_motion": _env("S2_REDUCED", "0") == "1",
		"hero": {"selected": hid, "owned": ["rook", hid] if hid != "rook" else ["rook"], "levels": {hid: int(_env("S2_HLV", "12"))}, "def": {hid: 1}, "tiers": {hid: 4}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": Arsenal.ORDER.duplicate(), "levels": {cls: int(_env("S2_WLV", "3"))}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": _slots(), "levels": {"shield_gen": 6, "repair_bay": 6, "armory": 6, "hangar": 6, "plating": 6, "reactor": 6, "radar": 6}},
		"selected_mode": _env("S2_SELMODE", "normal"),
		"drone": {"body": "striker", "pod": "beam", "level": 6}}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	var mo := UIKit.mo()
	if mo != null:
		mo.apply_save(d) if mo.has_method("apply_save") else mo.set_user_reduced(_env("S2_REDUCED", "0") == "1")
	Promotion.TWISTS = false
	Engine.max_fps = 0
	seed(int(_env("S2_SEED", "1")))
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(load("res://battle.gd"))
	root.add_child(b)

func _save(name: String) -> void:
	var p := "res://%s/%s.png" % [_out, name]
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(p))
	print("picture: ", p)

func _process(_d: float) -> bool:
	if b == null or not b.is_inside_tree() or b.waves.is_empty():
		return false
	if not _set_up:
		_set_up = true
		b.set_process(false)
		b.set_process_input(false)
		b.auto_on = true
		b.rng.seed = int(_env("S2_SEED", "1"))
		b.game_speed = float(_env("S2_SPEED", "1"))
		b._start_stage()
		var mo := UIKit.mo()
		if mo != null:
			mo.set_user_reduced(_env("S2_REDUCED", "0") == "1")
	_frame += 1
	if _grab.has(_frame - 2):
		_save(String(_grab[_frame - 2]))
		_grab.erase(_frame - 2)
		if _grab.is_empty() and _hold < 0:
			quit()
			return false
	if b._supply_open:
		b._supply_pick(0)
	if b.picking:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	b.pilot_hp = b.pilot_hp_max
	b.shield = b.shield_max
	b.hull = b.hull_max
	match _mode:
		"row":
			_row()
		"thorn":
			_thorn()
		"stress":
			_stress()
		"fan":
			_fan()
		"wallcost":
			_wallcost()
		_:
			_fight()
	return false

# ---- the frame cost of the shots' drawing: S2_N shots of every kind standing in the sky of an empty fight, redrawn
# for 600 frames; prints the draw calls and the time of a frame. Run it with SIM_SHOT_RING_ALL=1 (the ring on
# everything, no dark edge: before shots2) and without.
var _st_t0 := 0
var _st_calls := 0
func _stress() -> void:
	if _frame < 40:
		b._process(DT)
		return
	if _frame == 40:
		b.wave_spawn_t = 99.0
		b.wave_queue.clear()
		b.enemies.clear()
		b.time_alive = maxf(float(b.time_alive), 8.0)
		b._process(DT)
		b.enemy_bullets.clear()
		b.bullets.clear()
		var kinds := ["laser", "laser", "laser", "arc", "shard", "goo", "lava", "rivet", "bossgoo", "poison", "laser", "shard"]
		var n := int(_env("S2_N", "60"))
		for i in n:
			b.enemy_bullets.append({"pos": Vector2(20.0 + fmod(float(i) * 37.0, 440.0), 150.0 + fmod(float(i) * 53.0, 560.0)), "vel": Vector2(30.0 * sin(float(i)), 150.0), "kind": kinds[i % kinds.size()], "ph": float(i), "boss": false, "base": false})
	b.queue_redraw()
	if _frame == 100:
		_st_t0 = Time.get_ticks_usec()
	if _frame > 100:
		_st_calls += RenderingServer.viewport_get_render_info(root.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	if _frame == 700:
		print("picture: stress %d shots, ring-on-all %s: %.1f draw calls a frame, %.3f ms a frame (everything)" % [(b.enemy_bullets as Array).size(), str(b.SHOT_RING_ALL), float(_st_calls) / 600.0, float(Time.get_ticks_usec() - _st_t0) / 600000.0])
		_save("stress_%s" % ("ring_all" if b.SHOT_RING_ALL else "shots2"))
		quit()

# ---- every hostile shot kind, standing still (the fight is not stepped once they are placed)
func _row() -> void:
	if _frame < 40:
		b._process(DT)
		return
	if _frame == 40:
		b.wave_spawn_t = 99.0
		b.wave_queue.clear()
		b.enemies.clear()
		b.enemy_bullets.clear()
		b.bullets.clear()
		b.soldier_pos = Vector2(240.0, b.BASE_Y - 150.0)
		b.time_alive = maxf(float(b.time_alive), 8.0)   # (the stage-start star card is gone)
		b._process(DT)
		b.enemy_bullets.clear()
		b.bullets.clear()
		for y: float in [250.0, b.BASE_Y - 330.0]:
			var kinds := ["goo", "lob", "lava", "rivet", "laser", "arc", "shard", "spine", ""]
			for i in kinds.size():
				var eb := {"pos": Vector2(40.0 + 50.0 * i, y), "vel": Vector2(0.0, 150.0), "kind": kinds[i], "ph": float(i), "boss": false, "base": false}
				if kinds[i] == "lob":
					eb["lt"] = 0.5
					eb["lT"] = 1.0
					eb["to"] = eb.pos + Vector2(0.0, 100.0)
				b.enemy_bullets.append(eb)
			var boss := ["bossgoo", "poison", "laser", "arc", "shard", "orb", "orb", "msl"]
			for i in boss.size():
				var eb2 := {"pos": Vector2(36.0 + 52.0 * i, y + 80.0), "vel": Vector2(0.0, 150.0), "kind": boss[i], "ph": float(i), "boss": true, "base": false}
				if i == 6:
					eb2["big"] = true
					eb2.pos = Vector2(eb2.pos) + Vector2(12.0, 0.0)
				if boss[i] == "msl":
					eb2["fuel"] = 1.0
					eb2["nobase"] = true
					eb2.pos = Vector2(eb2.pos) + Vector2(24.0, 0.0)
				b.enemy_bullets.append(eb2)
			b.enemy_bullets.append({"pos": Vector2(240.0, y + 150.0), "vel": Vector2(0.0, 150.0), "kind": "crescent", "ph": 0.0, "boss": true, "base": false})
		b.queue_redraw()
		_grab[_frame + 2] = _env("S2_TAG", "row")
		_hold = -1
		return
	b.queue_redraw()

# ---- a real fight on the autopilot
func _fight() -> void:
	if not _grab.is_empty():
		return   # the fight stands still until its picture is saved
	if b.stage_cleared or b.game_over or _sim > int(_env("S2_MAX", "9000")) or _shots >= int(_env("S2_N", "4")):
		print("fight ended at step %d with %d pictures" % [_sim, _shots])
		quit()
		return
	for step in 8:   # several steps of the fight to one drawn frame, until a picture is due
		if b._supply_open:
			b._supply_pick(0)
		if b.picking:
			var offer: Array = b._offer()
			if not offer.is_empty():
				b._pick_card(offer[0])
		b.pilot_hp = b.pilot_hp_max
		b.shield = b.shield_max
		b.hull = b.hull_max
		b._process(DT)
		_sim += 1
		if _env("S2_TRACE", "") != "" and (_sim % int(_env("S2_TRACE", "250")) == 0 or b.stage_cleared or b.game_over):   # thorn3: the fight's state, to compare two builds step for step
			var ws := ""
			for w in b._thorn_walls:
				ws += "(%.2f %.2f %s)" % [float(w.y), float(w.gap), str(w.hit)]
			print("picture: trace %s step %d rng %d hero %.3f,%.3f bugs %d shots %d walls %s thorn %s score %s" % [_env("S2_TAG", ""), _sim, b.rng.state, b.soldier_pos.x, b.soldier_pos.y, (b.enemies as Array).size(), (b.enemy_bullets as Array).size(), ws, str(b.stat_thorn), str(b.get("kills"))])
		if b.stage_cleared or b.game_over:
			return
		var n := 0
		var want: String = _env("S2_KIND", "")
		for eb in b.enemy_bullets:
			var p: Vector2 = eb.pos
			if p.x > 0.0 and p.x < 480.0 and p.y > 120.0 and p.y < float(b.BASE_Y) - 60.0 and (want == "" or String(eb.get("kind", "")) == want):
				n += 1
		if _sim >= int(_env("S2_FROM", "300")) and n >= int(_env("S2_MIN", "6")) and _sim - _last >= 90:
			_last = _sim
			_shots += 1
			_grab[_frame] = "%s_%d_f%d_n%d" % [_env("S2_TAG", "fight"), _shots, _sim, n]
			return

# ---- the Thornwing's wall, staged with the game's own hook
func _thorn() -> void:
	if _frame < 40:
		b._process(DT)
		return
	var tag: String = _env("S2_TAG", "thorn")
	if _frame == 40:
		b.bullets.clear()
		b._dbg_thorn("wall")
		b.auto_on = false
		b.soldier_pos = Vector2(float(_env("S2_HERO_X", "200")), float(b.BASE_Y) - float(_env("S2_WALL_Y", "200")))
	var e: Dictionary = b.enemies[0] if not (b.enemies as Array).is_empty() else {}
	b._process(DT)
	if _wall_f < 0 and not (b._thorn_walls as Array).is_empty():
		_wall_f = _frame
		for k: int in [1, 5, 10, 16, 22, 28, 40]:
			_grab[_frame + k] = "%s_exhale_%02d" % [tag, k]
		_grab[_frame + 150] = "%s_midsky" % tag
	if _wall_f < 0 and e.has("sig"):
		var k: float = 1.0 - float(e.sig.t) / maxf(float(e.sig.max), 0.01)
		if k >= 0.5 and not _grab.values().has(tag + "_rear_50") and _shots == 0:
			_shots = 1
			_grab[_frame] = tag + "_rear_50"
		if k >= 0.92 and _shots == 1:
			_shots = 2
			_grab[_frame] = tag + "_rear_92"
	if _wall_f > 0 and not (b._thorn_walls as Array).is_empty() and _shots < 3:
		if float(b._thorn_walls[0].y) > float(b.soldier_pos.y) - 46.0:
			_shots = 3
			_grab[_frame] = tag + "_near_hero"
	if _wall_f > 0 and (_frame - _wall_f > 700 or ((b._thorn_walls as Array).is_empty() and _grab.is_empty())):
		quit()

# ---- thorn3 (REVIEW-thorn3.md): a fan of spines in the air, staged with the game's own hook (S2_MODE=fan)
func _fan() -> void:
	if _frame < 40:
		b._process(DT)
		return
	if _frame == 40:
		b.bullets.clear()
		b._dbg_thorn("fan")
		b.auto_on = false
		b.soldier_pos = Vector2(200.0, float(b.BASE_Y) - 200.0)
		_grab[_frame + 2] = "%s_fan_a" % _env("S2_TAG", "thorn")
		_grab[_frame + 50] = "%s_fan_b" % _env("S2_TAG", "thorn")
		_hold = -1
	b.bullets.clear()
	b._process(DT)

# ---- thorn3: what ONE wall on screen costs to draw (S2_MODE=wallcost): an empty sky for 300 frames, then the same
# sky with a breathed-out wall in mid-sky for 300 frames; prints the draw calls a frame of both
var _wc_a := 0
var _wc_b := 0
var _wc_wall: Array = []
func _wallcost() -> void:
	if _frame < 40:
		b._process(DT)
		return
	if _frame == 40:
		b.bullets.clear()
		b._dbg_thorn("walldrift")
		b.auto_on = false
		_wc_wall = (b._thorn_walls as Array).duplicate(true)
		b._thorn_walls.clear()
		b.bullets.clear()
		b.enemy_bullets.clear()
	if _frame == 400:
		b._thorn_walls = _wc_wall.duplicate(true)
	b.time_alive = float(b.time_alive) + DT   # (the fight itself stands still; only the wall's drift moves)
	b.queue_redraw()
	var calls: int = RenderingServer.viewport_get_render_info(root.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	if _frame > 80 and _frame <= 380:
		_wc_a += calls
	if _frame > 440 and _frame <= 740:
		_wc_b += calls
	if _frame == 741:
		print("picture: wallcost (%s): %.1f draw calls a frame with no wall, %.1f with one wall (+%.1f)" % [_env("S2_TAG", ""), float(_wc_a) / 300.0, float(_wc_b) / 300.0, float(_wc_b - _wc_a) / 300.0])
		_save("%s_wallcost" % _env("S2_TAG", "thorn"))
		quit()
