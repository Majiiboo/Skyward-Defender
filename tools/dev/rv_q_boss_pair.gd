extends SceneTree
# rv_q_boss (REVIEW-rv_q_boss.md): the two cases the build of q_boss did not look at in a picture.
#   RV_CASE=pair  : a Boss Rush pair (round RV_K, 12 and up), two small bosses under TWO health bars
#   RV_CASE=young : a young boss in an ordinary stage (RV_BOSS, called one wave before the last)
# It needs its OWN save folder (override.cfg) and a window:
#   RV_CASE=pair RV_K=17 RV_OUT=captures_review/rv_q_boss <godot> --path . --resolution 480x854 --script res://tools/dev/rv_q_boss_pair.gd
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _sim := 0
var _set_up := false
var _grab_at := -1
var _arrived_at := -1
var _case := "pair"

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_q_boss_pair: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_case = _env("RV_CASE", "pair")
	var hid := "rook"
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": 60, "selected_elite": false, "stage_unlocked": 60, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": "balanced", "reduce_motion": false,
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: 5}, "def": {hid: 1}, "tiers": {hid: 0}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: 2}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "medbay"], "levels": {"shield_gen": 2, "repair_bay": 1, "armory": 1, "medbay": 1}},
		"selected_mode": "bossrush" if _case == "pair" else "normal"}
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

func _bosses() -> Array:
	var out: Array = []
	for e in b.enemies:
		if b._is_boss(e):
			out.append(e)
	return out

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
	if _grab_at >= 0:
		if _frame >= _grab_at + 2:
			var p := "res://%s/rv_%s_%s.png" % [_env("RV_OUT", "captures_review/rv_q_boss"), _case, _env("RV_K", "17") if _case == "pair" else _env("RV_BOSS", "prime")]
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path(p))
			quit()
		return false
	if _sim > 6000:
		print("rv_q_boss_pair: ran out of time")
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
			b.wave_queue.clear()
			b.wave_spawn_t = 999.0
			if _case == "pair":
				b.wave_index = int(_env("RV_K", "17"))
				for rb in BossRush.round_bosses(b.wave_index):
					b._spawn(String(rb[0]))
			else:
				b.wave_index = maxi(b.waves.size() - 2, 0)
				b._spawn(_env("RV_BOSS", "prime"))
			if (b.card_levels as Dictionary).is_empty():   # a card row up: the boss bar at its lowest
				var o2: Array = b._offer()
				if not o2.is_empty():
					b._pick_card(o2[0])
		if _sim > 20:
			b.wave_spawn_t = 999.0
			var all_in := not _bosses().is_empty()
			for e in _bosses():
				e.lay_t = 99.0
				e.hp = e.hp_max
				if not e.get("arrived", false) or e.has("enter"):
					all_in = false
			if all_in and _arrived_at < 0:
				_arrived_at = _sim
		b._process(DT)
		_sim += 1
		if _arrived_at >= 0 and _sim - _arrived_at >= 150:
			for e in _bosses():
				var top: float = float(b.BOSS_TOP.get(String(e.type), 88.0)) * (float(b.BOSS_TOP_YOUNG) if e.get("mini", false) and (b.BOSS_TOP_BIG as Array).has(String(e.type)) else 1.0)
				print("rv_q_boss: %s %s mini %s pos %.0f,%.0f top (by the table) %.0f bar slot %d, its bar's frame ends at %.0f" % [_case, String(e.type), str(e.get("mini", false)), Vector2(e.pos).x, Vector2(e.pos).y,
					Vector2(e.pos).y - top, int(e.get("bar_slot", 0)), 155.0 + 26.0 * float(e.get("bar_slot", 0))])
			b.queue_redraw()
			_grab_at = _frame
			break
	return false
