extends SceneTree
# crash-resume test: play stage 8 to wave 3, drop the scene (a "crash"), check the note, resume, compare
var b
func _initialize() -> void:
	var sv = JSON.parse_string(FileAccess.get_file_as_string("res://tools/dev/save_trial.json"))
	sv["selected_stage"] = 8; sv["selected_elite"] = false; sv["selected_mode"] = "normal"; sv["auto_play"] = true
	sv["stage_unlocked"] = maxi(int(sv.get("stage_unlocked", 1)), 9)
	sv.erase("resume")
	SaveIO.write(sv)
	b = load("res://battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	var t := 0
	while b.wave_index < 3 and t < 60 * 400 and not b.game_over and not b.stage_cleared:
		if b.picking:
			b._pick_card(String(b.get("_offer_ids")[0]) if b.get("_offer_ids") != null and b.get("_offer_ids").size() > 0 else "rapid_pulse")
			b.picking = false
			if b._card_panel: b._card_panel.visible = false
		b._process(1.0 / 60.0)
		t += 1
	print("before: wave ", b.wave_index, " cards ", b.card_levels, " lvl ", b.run_level, " kills ", b.kills)
	var note = SaveIO.read().get("resume", {})
	print("note: ", note)
	var cards0: Dictionary = b.card_levels.duplicate(true)
	b.free()
	var d = SaveIO.read(); d["resume_go"] = true; SaveIO.write(d)
	b = load("res://battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	print("after: stage ", b.stage, " wave ", b.wave_index, " cards ", b.card_levels, " lvl ", b.run_level, " kills ", b.kills, " hp ", b.pilot_hp, "/", b.pilot_hp_max, " shield ", b.shield, "/", b.shield_max)
	print("CARDS SAME: ", str(b.card_levels) == str(note.get("cards", {})), " WAVE SAME: ", b.wave_index == int(note.get("wave", -1)))
	for i in 600:
		if b.picking:
			b.picking = false
		b._process(1.0 / 60.0)
	print("ran 10 s after resume, enemies ", b.enemies.size(), " go=", SaveIO.read().get("resume_go"))
	b._end_run(false)
	print("after end: note ", SaveIO.read().get("resume", "none"))
	quit()
