extends "res://tools/dev/smoke.gd"
# rv_ectrim: an ORDINARY win with the fullest "Fight details" (five damage sources, four busy buildings, a level-up line)
# opened on the screen this run has (override.cfg [display]): does the card stay on the screen, buttons included?
#   (override.cfg with a [display] block first) godot --headless --path . --script res://tools/dev/rv_ectrim_probe.gd

func _initialize() -> void:
	Fair.locale_override = "en_US"
	var keep := Progress.read()
	var d := _ectrim_save(1, 20)
	d.base = {"slots": ["shield_gen", "repair_bay", "armory", "medbay"], "levels": {"shield_gen": 4, "repair_bay": 3, "armory": 3, "medbay": 2}}
	d.pilot_xp = int(_env_i("RP_XP", 39990))
	Progress.write(d)
	var bt := Node2D.new()
	bt.set_script(load("res://battle.gd"))
	root.add_child(bt)
	for i in 6:
		await process_frame
	bt._dmg_by = {"hero": 400.0, "drone": 60.0, "armory": 40.0, "pulse": 30.0, "nova": 20.0, "spark": 10.0}
	bt._rcpt.note("armory", 0.25, 0.0)
	bt._rcpt.note("shield_gen", 0.4, 100.0)
	bt._rcpt.soak = 300.0
	bt._rcpt.mended = 120.0
	bt._rcpt.healed = 80.0
	bt._xp_gain = 900
	if OS.get_environment("RP_SAFE") != "":
		bt._safe_bot = float(OS.get_environment("RP_SAFE"))
	bt.coins_earned = 120
	bt._dbg_ec("win")
	bt._ec_show.finish()
	await process_frame
	var fd: Button = bt._end_panel.find_child("FightDetails", true, false) as Button
	var card: Control = bt._ec_card
	print("RP screen %.0f  safe_bot %.0f  card top %.0f h %.0f  fold %s" % [float(bt.FIELD_H), float(bt._safe_bot), card.position.y, card.size.y, str(fd != null)])
	if fd != null:
		_phone_tap(root, fd.get_global_rect().get_center())
		await process_frame
		await create_timer(0.4).timeout
		var last: Control = null
		for b in bt._end_panel.find_children("*", "Button", true, false):
			if (b as Button).is_visible_in_tree() and (last == null or (b as Control).get_global_rect().end.y > last.get_global_rect().end.y):
				last = b
		print("RP open: card top %.0f h %.0f bottom %.0f (room to %.0f); lowest button bottom %.0f" % [card.position.y, card.size.y, card.position.y + card.size.y,
			float(bt.FIELD_H) - float(bt._safe_bot), last.get_global_rect().end.y if last != null else -1.0])
		if OS.get_environment("RP_SHOT") != "":
			await process_frame
			root.get_texture().get_image().save_png(OS.get_environment("RP_SHOT"))
	Progress.write(keep)
	quit(0)

func _env_i(k: String, dv: int) -> int:
	return int(OS.get_environment(k)) if OS.get_environment(k) != "" else dv
