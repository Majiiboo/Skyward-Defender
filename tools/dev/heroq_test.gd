extends SceneTree
# HERO QUESTS in a real fight (hero_quests.gd): a stage is started, a few kills are set, the fight is ended
# TWICE; the hero on duty's tallies must rise once, no other hero's. Writes a save: run ONLY with an
# override.cfg that points at its own save folder (the script stops without one).
#   godot --headless --path . --script res://tools/dev/heroq_test.gd
var b

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("heroq_test.gd: no override.cfg with a custom user dir, refused")
		quit(1)
		return
	var sv = JSON.parse_string(FileAccess.get_file_as_string("res://tools/dev/save_trial.json"))
	sv["selected_stage"] = 4
	sv["selected_elite"] = false
	sv["selected_mode"] = "normal"
	sv.erase("resume")
	sv.erase("hero_q")
	SaveIO.write(sv)
	var duty := String(Heroes.read(sv).selected)
	b = load("res://battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	for i in 30:
		b._process(1.0 / 60.0)
	b.kills = 37
	b._abilities_used = 2
	b._end_run(true)
	var d1 := SaveIO.read()
	var k1 := HeroQuests.count(d1, duty, "kills")
	var w1 := HeroQuests.count(d1, duty, "wins")
	b._end_run(true)   # a second call (a double tap of the end) must not count again
	var d2 := SaveIO.read()
	var ok := true
	if k1 != 37 or w1 != 1 or HeroQuests.count(d1, duty, "ability") != 2:
		ok = false
		print("FAIL: after the fight ", duty, " has ", d1.get("hero_q", {}))
	if HeroQuests.count(d2, duty, "kills") != 37 or HeroQuests.count(d2, duty, "wins") != 1:
		ok = false
		print("FAIL: counted twice: ", d2.get("hero_q", {}))
	var others := 0
	for hid in Heroes.ORDER:
		if String(hid) != duty:
			others += HeroQuests.count(d2, String(hid), "kills") + HeroQuests.count(d2, String(hid), "wins")
	if others != 0:
		ok = false
		print("FAIL: another hero counted: ", d2.get("hero_q", {}))
	print("hero on duty ", duty, ": ", d2.get("hero_q", {}).get(duty, {}))
	print("HEROQ TEST OK" if ok else "HEROQ TEST FAILED")
	b.free()
	quit(0 if ok else 1)
