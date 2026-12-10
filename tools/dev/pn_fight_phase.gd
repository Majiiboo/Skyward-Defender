extends SceneTree
# pn_fight (REVIEW-pn_fight.md): A BOSS'S HEALTH MARK IN A REAL FIGHT. The stage is played by the autopilot from its
# first wave with a small kit (a new save's), seeded; when the boss passes a health mark, pictures are saved just
# before it and at set moments after it, and the whole fight is traced (the dice, the hero, the boss's health and
# place) to compare two builds step for step. It needs its OWN save folder and a window:
#   sh tools/dev/pn_fight_phase.sh <out folder> <480|864> VAR=value ...
# PN_STAGE (5), PN_SEED (1), PN_HLV (hero level, 5), PN_WLV (weapon level, 2), PN_TRACE (steps between trace lines, 100),
# PN_PICS=0 (trace only), PN_MAX (steps at most, 16000), PN_REDUCED=1 (Reduce motion), PN_PERF=saver, PN_TAG
const DT := 1.0 / 60.0
const AT := [-4, 3, 8, 14, 22, 32, 45, 62, 90, 150]   # steps after the mark at which a picture is taken
var b: Node = null
var _frame := 0
var _set_up := false
var _out := ""
var _grab := {}
var _sim := 0
var _mark_at := -1
var _marks := 0
var _due: Array = []
var _prev := 0
var _held := -1   # the picture "just before": taken every 4 steps is too many; the fight is replayed instead (see _before)

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("pn_fight_phase: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_out = _env("PN_OUT", "captures_review/pn_fight/phase")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	var stage := int(_env("PN_STAGE", "5"))
	var hid := _env("PN_HERO", "rook")
	var cls := String(Arsenal.first(hid))
	var d := {"selected_stage": stage, "selected_elite": false, "stage_unlocked": stage, "pilot_xp": 2000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": _env("PN_PERF", "balanced"), "reduce_motion": _env("PN_REDUCED", "0") == "1",
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: int(_env("PN_HLV", "5"))}, "def": {hid: 1}, "tiers": {hid: 0}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: int(_env("PN_WLV", "2"))}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": ["shield_gen", "repair_bay", "", ""], "levels": {"shield_gen": 2, "repair_bay": 1}},
		"selected_mode": "normal"}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	var mo := UIKit.mo()
	if mo != null:
		mo.apply_save(d) if mo.has_method("apply_save") else mo.set_user_reduced(_env("PN_REDUCED", "0") == "1")
	Promotion.TWISTS = false
	Engine.max_fps = 0
	seed(int(_env("PN_SEED", "1")))
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(load("res://battle.gd"))
	root.add_child(b)

func _save(name: String) -> void:
	var p := "res://%s/%s.png" % [_out, name]
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(p))
	print("picture: ", p)

func _boss() -> Dictionary:
	for e in b.enemies:
		if b._is_boss(e):
			return e
	return {}

func _trace(why: String) -> void:
	var e := _boss()
	var bs := "none"
	if not e.is_empty():
		bs = "%.4f/%.4f at %.3f,%.3f ph %s" % [float(e.hp), float(e.hp_max), Vector2(e.pos).x, Vector2(e.pos).y, str(e.get("c2b_ph", "-"))]
	print("picture: trace %s %s step %d rng %d hero %.3f,%.3f hp %.3f bugs %d shots %d boss %s kills %s speed %.2f hitstop %.3f" % [_env("PN_TAG", ""), why, _sim, b.rng.state,
		b.soldier_pos.x, b.soldier_pos.y, float(b.pilot_hp), (b.enemies as Array).size(), (b.enemy_bullets as Array).size(), bs, str(b.get("kills")), float(b.game_speed), float(b.hitstop)])

func _process(_d: float) -> bool:
	if b == null or not b.is_inside_tree() or b.waves.is_empty():
		return false
	if not _set_up:
		_set_up = true
		b.set_process(false)
		b.set_process_input(false)
		b.auto_on = true
		b.rng.seed = int(_env("PN_SEED", "1"))
		b._start_stage()
		var mo := UIKit.mo()
		if mo != null:
			mo.set_user_reduced(_env("PN_REDUCED", "0") == "1")
	_frame += 1
	if _grab.has(_frame - 2):
		_save(String(_grab[_frame - 2]))
		_grab.erase(_frame - 2)
	if not _grab.is_empty():
		return false   # the fight stands still until its picture is saved
	if b.stage_cleared or b.game_over or _sim > int(_env("PN_MAX", "16000")):
		_trace("end")
		print("fight ended at step %d: %s, %d marks" % [_sim, "won" if b.stage_cleared else ("lost" if b.game_over else "time"), _marks])
		quit()
		return false
	var pics: bool = _env("PN_PICS", "1") != "0"
	for step in (1 if (_mark_at >= 0 and pics) else 8):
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
		if _sim % int(_env("PN_TRACE", "100")) == 0:
			_trace("t")
		var n: int = int(b._c2b_n.phase)
		if n > _prev:
			_prev = n
			_marks += 1
			_mark_at = _sim
			_due = AT.duplicate()
			_trace("MARK")
			break
		if b.stage_cleared or b.game_over:
			break
	if _mark_at >= 0 and pics:
		b.queue_redraw()
		while not _due.is_empty() and _sim - _mark_at >= int(_due[0]):
			var at: int = int(_due.pop_front())
			if at >= 0:
				_grab[_frame] = "%s_mark%d_%03d" % [_env("PN_TAG", "s"), _marks, at]
		if _due.is_empty() and _grab.is_empty():
			_mark_at = -1
	return false
