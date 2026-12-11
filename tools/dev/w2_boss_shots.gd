extends SceneTree
# w2_boss (REVIEW-w2_boss.md): A BOSS AT REST, IN HER TELL AND AT THE RELEASE, in a real fight (battle.gd), as
# tools/dev/q_boss_shots.gd calls her (no waves, no brood, a card row up). For the stage W2_STAGE it saves:
#   rest      she hovers, Rook on AUTO shooting her (the hit reaction shows here)
#   tell_a    her own move's warning, 0.35 s in (the body opening)
#   tell_b    the last frames before her own move fires (fully open; a signature move's own marks)
#   release   four frames after the first shot of it leaves (the body snapping shut)
#   mark      the aimed mark, stopped, a breath before her shots
# and prints, for each, the wind-up value the drawing reads (w2b_v), to compare two builds.
# SIM_W2B=0 = the look before this task (same build). It needs its OWN save folder and a window:
#   sh tools/dev/w2_boss_shots.sh <out folder> [VAR=value ...]
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _sim := 0
var _set_up := false
var _out := ""
var _grab := {}
var _stage := 10
var _arrived_at := -1
var _phase := ""        # what we wait for
var _t0 := -1           # the sim step it started
var _shots0 := 0
const SIG_BOSSES := ["monolith", "refractor", "tempest", "queen", "prime", "overseer", "stormheart", "thornwing"]

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("w2_boss_shots: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_out = _env("W2_OUT", "captures_review/w2_boss/after")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	_stage = int(_env("W2_STAGE", "10"))
	var hid := "rook"
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": _stage, "selected_elite": false, "stage_unlocked": _stage, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": "balanced", "reduce_motion": _env("W2_RM", "0") == "1",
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

func _boss_shots() -> int:
	var n := 0
	for eb in b.enemy_bullets:
		if eb.get("boss", false) or String(eb.get("kind", "")) == "rivet":
			n += 1
	return n

func _snap(what: String, e: Dictionary) -> void:
	var m: Vector2 = b._boss_mouth(e)
	print("w2_boss: %s stage %d %s %s wind %.2f sig %s hit_t %.2f mouth %.0f,%.0f hero %.0f,%.0f" % [_env("W2_TAG", ""), _stage, String(e.type), what, float(e.get("w2b_v", 0.0)),
		String((e.sig as Dictionary).kind) if e.has("sig") else ("charge" if e.has("charge") else ("lock" if e.has("lock") else "-")), float(e.get("hit_t", 0.0)),
		m.x, m.y, b.soldier_pos.x, b.soldier_pos.y])
	b.queue_redraw()
	_grab[_frame] = what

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
		if _phase == "done" and _grab.is_empty():
			quit()
		return false
	if not _grab.is_empty():
		return false
	if _sim > 12000:
		print("w2_boss_shots: stage %d ran out of time in %s" % [_stage, _phase])
		quit()
		return false
	for step in 2:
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
			if (b.card_levels as Dictionary).is_empty():
				var o2: Array = b._offer()
				if not o2.is_empty():
					b._pick_card(o2[0])
		var e := _boss()
		if _sim > 20 and not e.is_empty():
			e.lay_t = 99.0
			if _arrived_at < 0 and e.get("arrived", false) and not e.has("enter"):
				_arrived_at = _sim
				e.hp_max = float(e.hp_max) * 50.0
				e.hp = e.hp_max
				_phase = "rest"
		b._process(DT)
		_sim += 1
		if e.is_empty() or _arrived_at < 0:
			continue
		var since: int = _sim - _arrived_at
		match _phase:
			"rest":
				var calm: bool = not e.has("lock") and not e.has("sig") and not e.has("charge") and not bool(e.get("atk_w", false)) and int(e.get("atk_left", 0)) <= 0 and float(e.get("atk_t", 0.0)) > 0.7
				if since >= 150 and calm and (float(e.get("hit_t", 0.0)) > 0.0 or since >= 260) or since >= 600:
					_phase = "go_sig"
					_snap("rest", e)
					return false
			"go_sig":
				# her own move next, its warning from now (the attack and its warning keep their own times)
				if e.type == "wrecker":   # (no warning of its own: its fan comes when fan_t runs out, while it sweeps between grabs)
					e.grab_cd = 9.0
					e.fan_t = 0.9
					_phase = "warn_wait"
					_t0 = -1
					continue
				var special: int = (b._boss_round(e) as Array).find("special")
				if e.type == "thornwing":
					special = 0
				e.erase("lock")
				e.erase("sig")
				e.erase("charge")
				e.atk_left = 0
				e.atk_n = special
				e.atk_t = 0.05
				e.atk_w = false
				_phase = "warn_wait"
				_t0 = -1
			"warn_wait":
				if bool(e.get("atk_w", false)) or e.has("sig") or (e.type == "wrecker" and float(e.get("fan_t", 9.0)) <= 0.6):
					if _t0 < 0:
						_t0 = _sim
					if _sim - _t0 >= 21:
						_phase = "tell_b_wait"
						_shots0 = _boss_shots()
						_snap("tell_a", e)
						return false
			"tell_b_wait":
				# the frame before her first shot: the warning or the move's own wind-up nearly out
				var left: float = -1.0
				var own: bool = SIG_BOSSES.has(String(e.type))   # her own move follows the warning: the frame before ITS first shot
				if e.type == "wrecker":
					left = float(e.get("fan_t", 9.0))
				elif e.has("sig") and float((e.sig as Dictionary).get("sweep", -1.0)) < 0.0 and not bool((e.sig as Dictionary).get("fired", false)):
					left = float((e.sig as Dictionary).t)
				elif e.has("charge"):
					left = float((e.charge as Dictionary).t)
				elif bool(e.get("atk_w", false)) and not _sig_kind(e) and not own:
					left = float(e.get("atk_t", 0.0))
				if left >= 0.0 and left < 0.07:
					_phase = "rel_wait"
					_shots0 = _boss_shots()
					_snap("tell_b", e)
					return false
				if _boss_shots() > _shots0 or (e.has("sig") and float((e.sig as Dictionary).get("sweep", -1.0)) >= 0.0):
					_phase = "rel_wait"   # (missed the last frame: take the release)
			"rel_wait":
				if _t0 < 0:
					_t0 = _sim
				if _boss_shots() > _shots0 or (e.has("sig") and float((e.sig as Dictionary).get("sweep", -1.0)) > 0.0) or (e.has("sig") and bool((e.sig as Dictionary).get("fired", false))):
					_phase = "rel_n"
					_t0 = _sim
			"rel_n":
				if _sim - _t0 >= 4:
					_phase = "done" if e.type == "wrecker" else "go_mark"   # (the Wrecker has no mark)
					_snap("release", e)
					return false
			"go_mark":
				if not e.has("sig") and not e.has("charge") and int(e.get("atk_left", 0)) <= 0:
					var aim: int = (b._boss_round(e) as Array).find("aim")
					if e.type == "thornwing":
						aim = 3
					e.atk_n = aim
					e.atk_t = 0.05
					e.atk_w = false
					_phase = "mark_wait"
			"mark_wait":
				if e.has("lock") and float((e.lock as Dictionary).t) <= 0.0:
					_phase = "done"
					_snap("mark", e)
					return false
	return false

func _sig_kind(e: Dictionary) -> bool:
	return e.has("sig") or e.has("charge")
