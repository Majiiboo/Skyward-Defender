extends SceneTree
# c2b (REVIEW-c2b.md): PICTURES OF THE FIGHT FEEL. A real window (not headless); needs its OWN save folder
# (override.cfg with a custom user dir and a 480 x 960 window), it refuses without one.
#   every boss before a phase, in the hush, in phase 2 and (where escorts fly) phase 3; a row of deaths by the hero,
#   the drone and the base; the drone with its ring and eye-light.
#   C2B_OUT   the folder for the pictures (captures_review/c2b/normal)
#   C2B_MODE  normal | still (Reduce motion) | lite (Battery saver)      C2B_HERO  the hero (rook); C2B_STAGES="," = no bosses, only the deaths, drone and pods
#   C2B_STAGES  the boss stages to show ("5,10,15,20,25,30,35,40,45,50,55,60"); C2B_OFF=1 = the fight as c2a left it
#   godot --path . --script res://tools/dev/c2b_shots.gd
const SAVE := "user://skybound_save.json"
var out := "captures_review/c2b/normal"
var mode := "normal"
var hero := "rook"   # (review) C2B_HERO: the pictures with another hero (his element lights the deaths and the drone ring)
var jobs: Array = []
var job := ""
var b: Node = null
var st := "load"
var t := 0.0
var step := 0
var pick_t := 0.0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)) or DisplayServer.get_name() == "headless":
		push_error("c2b_shots: needs override.cfg (its own save folder) and a real window")
		quit(1)
		return
	if OS.get_environment("C2B_OUT") != "":
		out = OS.get_environment("C2B_OUT")
	if OS.get_environment("C2B_HERO") != "":
		hero = OS.get_environment("C2B_HERO")
	if OS.get_environment("C2B_MODE") != "":
		mode = OS.get_environment("C2B_MODE")
	var stages := OS.get_environment("C2B_STAGES") if OS.get_environment("C2B_STAGES") != "" else "5,10,15,20,25,30,35,40,45,50,55,60"
	for s in stages.split(",", false):
		jobs.append("boss:" + s)
	jobs.append("deaths:12")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + out))
	_next()

func _kit(su: int) -> Dictionary:
	var briefed: Array = []
	for a in 8:
		briefed.append(a)
	var seen: Array = []
	for eid in StageData.ENEMIES:
		seen.append(String(eid))
	for v in ["armoured", "shielded", "booster", "healer"]:
		seen.append("v_" + v)
	return {"version": SaveIO.VERSION, "selected_stage": su, "selected_elite": false, "stage_unlocked": maxi(su + 1, 30), "coins": 1000, "crystals": 100,
		"energy": 30, "energy_t": Time.get_unix_time_from_system(), "auto_play": true, "auto_hinted": true, "hints_on": false, "areas_briefed": briefed, "seen_enemies": seen,
		"pilot_xp": Turrets.xp_for_level(30), "sound_on": false, "music_on": false, "haptics": false,
		"reduce_motion": mode == "still", "perf": "saver" if mode == "lite" else "balanced",
		"hero": {"selected": hero, "owned": [hero], "levels": {hero: 40}, "def": {hero: 1}, "tiers": {hero: 4}, "shards": {}, "wing": "", "ability": {}},
		"arsenal": {hero: {"equipped": String(Arsenal.first(hero)), "owned": [String(Arsenal.first(hero))], "levels": {String(Arsenal.first(hero)): 16}}}, "one_weapon": true,
		"base": {"slots": ["shield_gen", "repair_bay", "reactor", "plating"], "levels": {"shield_gen": 6, "repair_bay": 6, "reactor": 6, "plating": 6}},
		"drone": {"body": "striker", "pod": "beam", "level": 6}}

func _next() -> void:
	if jobs.is_empty():
		print("C2B SHOTS DONE: ", out)
		quit(0)
		return
	job = jobs.pop_front()
	var d := _kit(int(job.get_slice(":", 1)))
	var o := FileAccess.open(SAVE, FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()
	Perf.apply_from(d)
	var mo = UIKit.mo()
	if mo != null:
		mo.set_user_reduced(mode == "still")
	st = "load"
	t = 0.0
	step = 0
	change_scene_to_file("res://battle.tscn")

func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png("res://%s/%s.png" % [out, name])
	print("  shot ", name)

func _buttons(node: Node, o: Array) -> void:
	if node is Button and (node as Button).is_visible_in_tree():
		o.append(node)
	for k in node.get_children():
		_buttons(k, o)

func _boss() -> Dictionary:
	for e in b.enemies:
		if b._is_boss(e):
			return e
	return {}

func _process(d: float) -> bool:
	if st == "load":
		var cs := current_scene
		if cs == null or not cs.is_node_ready() or not ("enemies" in cs) or cs == b:
			return false
		b = cs
		st = "play"
		return false
	if b == null or not is_instance_valid(b):
		return false
	if b._brief_panel != null and is_instance_valid(b._brief_panel):
		var bs: Array = []
		_buttons(b, bs)
		for x in bs:
			if String((x as Button).text).to_lower() == "launch":
				(x as Button).pressed.emit()
		return false
	if b.picking:
		pick_t += d
		if pick_t > 0.1:
			pick_t = 0.0
			var offer: Array = []
			for k in b._card_panel.get_children():
				if k.has_meta("pick_id"):
					offer.append(String(k.get_meta("pick_id")))
			if not offer.is_empty():
				b._pick_card(String(offer[0]))
			else:
				b._supply_pick(0)
		return false
	b.hull = b.hull_max
	b.shield = b.shield_max
	b.pilot_hp = b.pilot_hp_max
	b._intro = {}
	t += d
	if job.begins_with("boss:"):
		_boss_job()
	else:
		_deaths_job()
	return false

var hold := -1.0   # the boss's health is held at this share while the picture is set up (the hero would kill her)

func _boss_job() -> void:
	var tag := "boss%02d" % int(job.get_slice(":", 1))
	var e := _boss()
	if not e.is_empty() and hold > 0.0:
		e.hp = e.hp_max * hold
		b._boss_bar_hp = e.hp
	var nm := String(e.get("type", "x"))
	match step:
		0:
			hold = -1.0
			if t > 0.6:
				b.enemies.clear()
				b._dbg_boss_now()
				step = 1
		1:
			if not e.is_empty() and e.get("arrived", false) and not e.has("enter"):
				t = 0.0
				hold = 0.56   # just above half: the notch shows on the layer in use
				step = 2
		2:
			if t > 1.2:
				_shot("%s_%s_a_before" % [tag, nm])
				hold = 0.48
				t = 0.0
				step = 3
		3:
			if t > 0.45:
				_shot("%s_%s_b_hush" % [tag, nm])
				hold = 0.3
				step = 4
		4:
			if t > 2.2:
				_shot("%s_%s_c_phase2" % [tag, nm])
				if b._c2b_marks().size() < 2:
					_next()
					return
				hold = 0.23
				t = 0.0
				step = 5
		5:
			if t > 2.2:
				_shot("%s_%s_d_phase3" % [tag, nm])
				_next()

const DEATHS := ["hero", "drone", "base", ""]

func _deaths_job() -> void:
	if step == 0:
		if t > 6.5:
			_shot("drone")
			step = 1
			t = 0.0
		return
	var i: int = (step - 1) >> 1
	if i >= DEATHS.size():
		if step == 1 + DEATHS.size() * 2:
			b._pod_ping("plating")
			b._pod_ping("reactor")
			b._pod_ping("repair_bay")
			t = 0.0
			step += 1
		elif t > 0.15:
			_shot("pod_sparks")
			_next()
		return
	if (step - 1) % 2 == 0:
		if t > 0.7:
			b.enemies.clear()
			b.sparks.clear()
			b._pops.clear()
			b._dbg_c2b_deaths(String(DEATHS[i]))
			t = 0.0
			step += 1
	elif t > 0.12:
		_shot("deaths_%s" % (String(DEATHS[i]) if String(DEATHS[i]) != "" else "unknown"))
		t = 0.0
		step += 1
