extends SceneTree
# THE RESEARCH TREE IN A FIGHT (a probe, 2026-12-04): plays a stage on AUTO with the save in KS_SAVE (keystones in its
# "research_tree") and prints what each keystone and new kind did. Needs override.cfg (its own save folder).
#   KS_SAVE=path/to/save.json godot --headless --path . --script res://tools/dev/ks_probe.gd

var _n := 0
var _seen := {"overclock": false, "spike": false, "last_hit": false, "stand": false, "stasis": false, "spot": false, "hot": false, "arc": 0}
var _hp0 := {}
var _hot_best := 0.0   # Hot Barrel: the longest unbroken firing seen, and the slowest pace
var _pace := 0.0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("ks_probe.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv: Dictionary = {}
	if OS.get_environment("KS_SAVE") != "":
		var f := FileAccess.open(OS.get_environment("KS_SAVE"), FileAccess.READ)
		sv = JSON.parse_string(f.get_as_text())
	# HOT BARREL ON A SLOW GUN (review of the tree): KS_HERO picks the hero (e.g. orbit = one sniper round a second,
	# gizmo = a heavy gun), KS_KEYS="A-b,..." forces those keystones on in the fight whatever the save holds
	var hid := OS.get_environment("KS_HERO")
	if hid != "":
		var hh: Dictionary = Dictionary(sv.get("hero", {})).duplicate(true)
		var ow: Array = Array(hh.get("owned", ["rook"]))
		if not ow.has(hid):
			ow.append(hid)
		hh["owned"] = ow
		hh["selected"] = hid
		sv["hero"] = hh
	sv["auto_play"] = true
	sv["auto_hinted"] = true
	sv["stage_unlocked"] = maxi(int(sv.get("stage_unlocked", 1)), 60)   # (a save from nothing: the stage and AUTO open)
	sv["selected_stage"] = int(OS.get_environment("KS_STAGE")) if OS.get_environment("KS_STAGE").is_valid_int() else 20
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(sv))
	out.close()
	change_scene_to_file("res://battle.tscn")

func _process(_d: float) -> bool:
	var b := current_scene
	if b == null or b.get("_ks") == null:
		return false
	_n += 1
	if _n == 1 and OS.get_environment("KS_KEYS") != "":
		for k in OS.get_environment("KS_KEYS").split(","):
			b._ks[k] = true
	if b.get("_ks_pace") != null:
		_hot_best = maxf(_hot_best, float(b._ks_fire_t - b._ks_fire_from))
		_pace = maxf(_pace, float(b._ks_pace))
	if b.paused and b.get("picking") != true:   # the planet brief waits for Launch
		var l := _button(b, "Launch")
		if l != null:
			l.pressed.emit()
	if b.get("_supply_open") == true:
		b._supply_pick(0)
	if b.get("picking") == true:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	if b._ks_overclock > 0.0:
		_seen.overclock = true
	if b._ks_spikes < 3.99:
		_seen.spike = true
	if b._ks_last_hit >= 0:
		_seen.last_hit = true
	if b._ks_stand_used:
		_seen.stand = true
	if b._ks_spot_id >= 0:
		_seen.spot = true
	if b._ks_fire_t - b._ks_fire_from >= 3.0:
		_seen.hot = true
	for e in b.enemies:
		if float(e.get("slow", 0.0)) >= 0.199 and float(e.get("slow_t", 0.0)) > 2.0:
			_seen.stasis = true
	if b.get("_drone_beam") is Dictionary and Color(b._drone_beam.get("col", Color.BLACK)).is_equal_approx(Color(1.0, 0.85, 0.4)):
		_seen.arc = int(_seen.arc) + 1
	if _n == 30 or _n % 1200 == 0 or b.game_over or b.stage_cleared:
		print("frame %d: t %.1f bugs %d paused %s auto %s stage %d; keystones %s, pierce %.2f, drone rate x%.2f, pulse wait %.1f s, seen %s" % [_n, b.time_alive, b.enemies.size(), str(b.paused), str(b.auto_on), b.stage, str(b._ks.keys()), b._lab_pierce, b._lab_drone_rate, b._pulse_wait(), str(_seen)])
	if _n > 9000 or ((b.game_over or b.stage_cleared) and _n > 60):
		print("hero %s: Hot Barrel longest unbroken firing %.1f s (slowest pace %.2f s), hot %s" % [String(b.get("_hk")), _hot_best, _pace, str(_seen.hot)])
		print("KS PROBE DONE (stage over: %s)" % str(b.game_over or b.stage_cleared))
		quit(0)
	return false

func _button(n: Node, text: String) -> Button:
	if n is Button and String((n as Button).text).begins_with(text) and (n as Button).is_visible_in_tree():
		return n as Button
	for c in n.get_children():
		var f := _button(c, text)
		if f != null:
			return f
	return null
