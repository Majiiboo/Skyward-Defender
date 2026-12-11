extends SceneTree
# w2_end: PICTURES OF THE RESULT MOMENT. A real fight (battle.tscn) on a made-up save plays on AUTO for EC_AT frames,
# then battle._dbg_ec(EC_END) ends it ("win", "boss", "loss", "hero", "pause"); pictures are taken EC_SHOTS frames
# after that (at 60 frames a second: 6 = 100 ms into the show), saved as <EC_OUT>_<frame>.png.
#   sed 's/skybound_sim/skybound_sim_w2_end/' tools/sim_override.cfg > override.cfg  (+ a [display] block 480 x 960)
#   EC_CASE=first12 EC_END=win EC_OUT=captures_review/w2_end/first12 godot --path . --fixed-fps 60 --script res://tools/dev/w2_end_cap.gd
# Cases (EC_CASE): first12, repeat8, boss10, loss12, hero12, poor12, horde, rush, daily, close10
var _f := 0
var _ended := -1
var _shots: Array = []
var _b: Node = null

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("w2_end_cap: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var case := _env("EC_CASE", "first12")
	var st := 12
	var su := 12
	var coins := 900
	var mode := "normal"
	match case:
		"repeat8":
			st = 8; su = 20
		"boss10", "close10":
			st = 10; su = 10
		"loss12", "hero12":
			su = 13; coins = 6000
		"poor12":
			su = 13; coins = 0
		"horde":
			su = 31; mode = "horde"
		"rush":
			su = 41; mode = "bossrush"
		"daily":
			su = 20; mode = "daily"
	var d := {"version": 8, "selected_stage": st, "selected_elite": false, "stage_unlocked": su, "coins": coins, "crystals": 100,
		"energy": 60, "energy_t": 4102444800, "auto_play": true, "auto_hinted": true, "hints_on": false, "sound_on": false, "music_on": false,
		"areas_briefed": [0, 1, 2, 3, 4, 5, 6, 7], "pilot_xp": 40000, "selected_mode": mode, "perf": "balanced",
		"seen_enemies": ["scout", "drifter", "spitter", "diver", "v_armoured", "v_shielded", "v_booster", "v_healer"],
		"hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 18, "sparks": 8}, "def": {"rook": 1}, "tiers": {"rook": 2}, "shards": {}, "wing": "", "ability": {}},
		"one_weapon": true, "fm_base": "shield_gen", "fm_walked": true,
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "medbay"], "levels": {"shield_gen": 4, "repair_bay": 3, "armory": 3, "medbay": 2}},
		"drone": {"body": "striker", "pod": "beam", "level": 3}}
	# (ectrim: an ORDINARY win = a stage cleared before with fewer than three stars; a REPEAT = already three stars;
	# boss10r = a planet boss beaten again, two stars before)
	if case == "normal8":
		d.selected_stage = 8
		d.stage_unlocked = 20
		d["stars"] = {"8": 1}
	elif case == "repeat8":
		d["stars"] = {"8": 3}
	elif case == "boss10r":
		d.selected_stage = 10
		d.stage_unlocked = 20
		d["stars"] = {"10": 2}
	if case == "fresh1" or case == "early4":   # (rv_w2_end: a fresh save's first win; an early loss, one pad built, one free)
		d.selected_stage = 1 if case == "fresh1" else 4
		d.stage_unlocked = 1 if case == "fresh1" else 4
		d.coins = 0 if case == "fresh1" else 400
		d.pilot_xp = 0 if case == "fresh1" else 300
		d.hero = {"selected": "rook", "owned": ["rook"], "levels": {"rook": 1 if case == "fresh1" else 3}, "def": {"rook": 1}, "tiers": {"rook": 1}, "shards": {}, "wing": "", "ability": {}}
		d.base = {"slots": ["shield_gen", "", "", ""], "levels": {"shield_gen": 1}}
		d.erase("drone")
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	for s in _env("EC_SHOTS", "6,18,36,70").split(","):
		_shots.append(int(s))
	change_scene_to_file("res://battle.tscn")

func _process(_d: float) -> bool:
	if current_scene == null:
		return false
	_b = current_scene
	_f += 1
	if _b.get("_supply_open") == true:
		_b._supply_pick(0)
	if _b.get("picking") == true:
		var offer: Array = _b._offer()
		if not offer.is_empty():
			_b._pick_card(offer[0])
	if _ended < 0 and _f == int(_env("EC_AT", "600")):
		if _env("EC_CASE", "") == "close10":   # the boss is out and nearly beaten
			_b._dbg_boss_now()
			for e in _b.enemies:
				if _b._is_boss(e):
					e.hp = float(e.hp_max) * 0.1
		_b._dbg_ec(_env("EC_END", "win"))
		_ended = _f
		if _env("EC_END", "") == "loss":   # (the base fall holds the card back ~1.2 s: the shots count from the card)
			_ended += 80
	if _ended >= 0:
		var k := _f - _ended
		if _env("EC_OPEN", "") != "" and k == int(_env("EC_OPEN", "0")):   # (ectrim: open "Fight details" in place, as a tap would)
			var fd: Button = _b._end_panel.find_child("FightDetails", true, false) as Button
			if fd != null:
				if _b._ec_show != null:
					_b._ec_show.finish()
				fd.pressed.emit()
			print("EC open details: ", fd != null)
		if _shots.has(k):
			var img := root.get_texture().get_image()
			var p := "%s_%03d.png" % [_env("EC_OUT", "captures_review/w2_end/cap"), k]
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + p.get_base_dir()))
			img.save_png(ProjectSettings.globalize_path("res://" + p))
			print("EC shot ", p, "  show t ", (_b._ec_show.t if _b.get("_ec_show") != null else -9.0), " of ", (_b._ec_show.total if _b.get("_ec_show") != null else -9.0))
		if k >= int(_shots.max()):
			quit()
	return false
