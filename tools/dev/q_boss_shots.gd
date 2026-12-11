extends SceneTree
# q_boss (REVIEW-q_boss.md): A STAGE'S BOSS UNDER ITS HEALTH BAR. The boss of stage QB_STAGE is called at once (no
# waves), with a card row up (the lowest place the boss bar takes), and pictures are saved: "full" (she has arrived and
# hovers), "sig0" / "sig1" (her own move: the warning, then the shots out), "angry" (below half health, settled),
# "mark" (just after a health mark). It also prints where she is and where her shots start, to compare two builds.
# It needs its OWN save folder and a window:
#   sh tools/dev/q_boss_shots.sh <out folder> <960|854> [VAR=value ...]     (SIM_BOSS_LOW=0 SIM_QUEEN_WARN=0.45 = before)
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _sim := 0
var _set_up := false
var _out := ""
var _grab := {}
var _plan: Array = []   # [step, what]
var _arrived_at := -1
var _stage := 10
var _warned := false
var _warn_from := -1
var _warn_max := 0.0

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("q_boss_shots: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_out = _env("QB_OUT", "captures_review/q_boss/shots")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	_stage = int(_env("QB_STAGE", "10"))
	var hid := "rook"
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": _stage, "selected_elite": false, "stage_unlocked": _stage, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": "balanced", "reduce_motion": false,
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: 5}, "def": {hid: 1}, "tiers": {hid: 0}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: 2}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "medbay"], "levels": {"shield_gen": 2, "repair_bay": 1, "armory": 1, "medbay": 1}},
		"selected_mode": "normal"}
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

func _save(name: String) -> void:
	var p := "res://%s/s%02d_%s.png" % [_out, _stage, name]
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(p))

func _boss() -> Dictionary:
	for e in b.enemies:
		if b._is_boss(e):
			return e
	return {}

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
	_frame += 1
	if _grab.has(_frame - 2):
		_save(String(_grab[_frame - 2]))
		_grab.erase(_frame - 2)
		if _plan.is_empty() and _grab.is_empty():
			quit()
		return false
	if not _grab.is_empty():
		return false
	if _sim > 9000:
		print("q_boss_shots: stage %d ran out of time" % _stage)
		quit()
		return false
	for step in 4:
		if b._supply_open:
			b._supply_pick(0)
		if b.picking:
			var offer: Array = b._offer()
			if not offer.is_empty():
				b._pick_card(offer[0])
		b.pilot_hp = b.pilot_hp_max
		b.shield = b.shield_max
		b.hull = b.hull_max
		b._intro = {}
		if _sim == 20:
			b.enemies.clear()
			b._dbg_boss_now()
			if (b.card_levels as Dictionary).is_empty():   # a card row up: the boss bar at its lowest
				var o2: Array = b._offer()
				if not o2.is_empty():
					b._pick_card(o2[0])
		var e := _boss()
		if _sim > 20 and not e.is_empty():
			e.lay_t = 99.0   # no brood: the pictures are of her and her own shots
			if _arrived_at < 0 and e.get("arrived", false) and not e.has("enter"):
				_arrived_at = _sim
				e.hp_max = float(e.hp_max) * 50.0   # she outlives the pictures
				e.hp = e.hp_max
				var special: int = (b._boss_round(e) as Array).find("special")
				_plan = [[150, "full"], [160, "do_sig:%d" % special], [160 + int(float(_env("QB_SIG0", "0.4")) * 60.0), "sig0"], [160 + int(float(_env("QB_SIG1", "1.5")) * 60.0), "sig1"],
					[420, "do_mark"], [434, "mark"], [440, "do_angry"], [800, "angry"]]
		b._process(DT)
		_sim += 1
		# "warn": her own move's warning, almost full (the Salvage Queen's sweep starts at her next stop, not at a set time);
		# the line also says how long the warning ran in all
		if _arrived_at >= 0 and not _warned and not e.is_empty() and e.has("sig") and String((e.sig as Dictionary).kind) != "spines" and String((e.sig as Dictionary).kind) != "wall":
			if _warn_from < 0:
				_warn_from = _sim
				_warn_max = float((e.sig as Dictionary).max)
			if float((e.sig as Dictionary).t) < 0.1:
				_warned = true
				print("q_boss: %s stage %d %s warn: her %s shows %.2f s before it fires (%d steps seen so far, boss shots out %d)" % [_env("QB_TAG", ""), _stage, String(e.type), String((e.sig as Dictionary).kind), _warn_max, _sim - _warn_from, (b.enemy_bullets as Array).size()])
				b.queue_redraw()
				_grab[_frame] = "warn"
				break
		if _arrived_at >= 0 and not _plan.is_empty() and _sim - _arrived_at >= int(_plan[0][0]):
			var what: String = String(_plan.pop_front()[1])
			e = _boss()
			if e.is_empty():
				print("q_boss_shots: stage %d lost its boss before %s" % [_stage, what])
				quit()
				return false
			if what.begins_with("do_sig"):
				e.atk_n = int(what.get_slice(":", 1))
				e.atk_t = 0.05
				e.erase("lock")
				e.atk_left = 0
			elif what == "do_mark":
				e.hp = float(e.hp_max) * 0.74   # past her first health mark
			elif what == "do_angry":
				e.hp = float(e.hp_max) * 0.45
			else:
				var mouth: Vector2 = b._boss_mouth(e)
				var shots := 0
				var top := 9999.0
				for eb in b.enemy_bullets:
					if eb.get("boss", false) or String(eb.get("kind", "")) == "rivet":
						shots += 1
						top = minf(top, float(Vector2(eb.pos).y))
				print("q_boss: %s stage %d %s %s boss %.0f,%.0f mouth %.0f,%.0f sig %s boss shots %d (highest at y %.0f) hero %.0f,%.0f field %.0f base_y %.0f bar %s" % [_env("QB_TAG", ""), _stage, String(e.type), what,
					Vector2(e.pos).x, Vector2(e.pos).y, mouth.x, mouth.y, String((e.sig as Dictionary).kind) if e.has("sig") else "-", shots, top if shots > 0 else -1.0,
					b.soldier_pos.x, b.soldier_pos.y, float(b.FIELD_H), float(b.BASE_Y), "cards" if not (b.card_levels as Dictionary).is_empty() else "no cards"])
				b.queue_redraw()
				_grab[_frame] = what
				break
	return false
