extends SceneTree
# SEEDED FIGHT TRACE, BASE EDITION (w2_end; from rv_fight_trace.gd, rv_rook10): a REAL fight (battle.gd) on fixed dice, stepped by hand at 1/60 s on AUTO, as
# tools/dev/perf_probe.gd does. Every frame it adds up where the hero is, where his bolts start (the muzzle), how
# many bugs and bolts are out and where the bugs are; every 300 frames it prints the running sums with the kills,
# the damage dealt, the shots fired and the hits taken. Run it before and after a change to a hero's LOOK:
# the lines must be the same, letter for letter. (The hero and the base cannot die, so every run is as long.)
#   cp tools/sim_override.cfg override.cfg   (it writes a save: never without it)
#   (FT_SU=n: the save has cleared up to stage n-1, so AUTO flies on stage 3: rv_fm1)
#   (w2_end: FT_BASE=shield_gen,medbay,plating,radar picks the four buildings)
#   FT_HERO=rook FT_STAGE=12 FT_FRAMES=2400 FT_SEED=1 godot --headless --path . --script res://tools/dev/rv_fight_trace.gd
const DT := 1.0 / 60.0
var b: Node = null
var _frame := 0
var _frames := 2400
var _set_up := false
var _done := false
var _hid := "rook"
var _sum_pos := 0.0
var _sum_muz := 0.0
var _sum_en := 0.0
var _n_bul := 0
var _sum_base := 0.0   # w2_end: the base is NOT kept whole here (only the hero): shield, hull and his health are summed every frame

func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_fight_trace: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	_frames = int(_env("FT_FRAMES", "2400"))
	var stage := int(_env("FT_STAGE", "12"))
	_hid = _env("FT_HERO", "rook")
	var cls := String(Arsenal.first(_hid))
	var d := {"selected_stage": stage, "selected_elite": false, "stage_unlocked": maxi(stage, int(_env("FT_SU", "0"))), "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"coins": 0, "auto_play": true, "sound_on": false, "music_on": false, "perf": "balanced",
		"hero": {"selected": _hid, "owned": ["rook", _hid] if _hid != "rook" else ["rook"], "levels": {_hid: 12}, "def": {_hid: 1}, "tiers": {_hid: 4}, "shards": {}},
		"arsenal": {_hid: {"equipped": cls, "owned": Arsenal.ORDER.duplicate(), "levels": {cls: 3}}},
		"turrets": {"loadout": ["", "", "", ""]},
		"base": {"slots": Array(_env("FT_BASE", "shield_gen,repair_bay,armory,hangar").split(",")), "levels": {"shield_gen": 6, "repair_bay": 6, "armory": 6, "hangar": 6, "medbay": 6, "plating": 6, "radar": 6, "reactor": 6, "refinery": 6}},
		"drone": {"body": "striker", "pod": "beam", "level": 6}}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	Perf.apply_from(d)
	Engine.max_fps = 0
	Promotion.TWISTS = false
	seed(int(_env("FT_SEED", "1")))
	b = Node2D.new()
	b.name = "Battle"
	b.set_script(load("res://battle.gd"))
	root.add_child(b)

func _process(_d: float) -> bool:
	if b == null or _done or not b.is_inside_tree() or b.waves.is_empty():
		return false
	if not _set_up:
		_set_up = true
		b.set_process(false)
		b.set_process_input(false)
		b.auto_on = true
		seed(int(_env("FT_SEED", "1")))
		b.rng.seed = int(_env("FT_SEED", "1"))
		b._start_stage()
	if _frame >= _frames:
		_done = true
		_line()
		print("FT END hero %s  PILOT_HEIGHT %s" % [_hid, b.PILOT_HEIGHT])
		if b.get("_rcpt") != null:   # (w2_end: the base receipt of this fight; an "RC" line, outside the FT lines the diff compares)
			print("RC ", b._receipt_rows(), "  waves_hurt ", b._rcpt.waves_hurt, "  cause ", b._loss_cause())
		quit()
		return false
	_frame += 1
	if b._supply_open:
		b._supply_pick(0)
	if b.picking:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	if float(b.pilot_hp) < float(b.pilot_hp_max) * 0.25:   # (the hero cannot die, but is hurt in between: the Med Bay has work; the base can fall)
		b.pilot_hp = b.pilot_hp_max
	_sum_base += float(b.shield) * 1.0003 + float(b.hull) * 0.9997 + float(b.pilot_hp) * 0.5

	if b.stage_cleared or b.game_over or b.paused:
		_done = true
		_line()
		print("FT STOPPED at frame %d (cleared %s, over %s, paused %s)" % [_frame, b.stage_cleared, b.game_over, b.paused])
		quit()
		return false
	b._process(DT)
	var sp: Vector2 = b.soldier_pos
	var mz: Vector2 = b._muzzle_world()
	_sum_pos += sp.x * 1.0001 + sp.y * 0.9999
	_sum_muz += mz.x * 1.0001 + mz.y * 0.9999
	for e in b.enemies:
		var p: Vector2 = e.pos
		_sum_en += p.x + p.y * 0.5 + float(e.get("hp", 0.0)) * 0.01
	_n_bul += b.bullets.size() + b.enemy_bullets.size() * 7
	if _frame % 300 == 0:
		_line()
	return false

func _line() -> void:
	print("FT %5d  hero %.4f  muzzle %.4f  bugs %.3f  bolts %d  kills %d  score %d  dmg %.2f  shots %d  hits %d  hit_bullet %d  hit_diver %d  dodges %d  wave %d  lvl %d  base %.4f  sh %.3f  hull %.3f" % [
		_frame, _sum_pos, _sum_muz, _sum_en, _n_bul, int(b.kills), int(b.score), float(b.stat_pilot_dmg), int(b.stat_shots), int(b.stat_hits),
		int(b.stat_hit_bullet), int(b.stat_hit_diver), int(b.stat_dodges), int(b.wave_index), int(b.run_level), _sum_base, float(b.shield), float(b.hull)])
