extends SceneTree
# scratch: the stage's boss, made to run one attack of its round at frame BS_AT (BS_KIND = index in BOSS_ROUND)
var _frames := 0
func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		quit(1)
		return
	var f := FileAccess.open(OS.get_environment("BS_SAVE"), FileAccess.READ)
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(f.get_as_text())
	out.close()
	change_scene_to_file("res://battle.tscn")

func _process(_d: float) -> bool:
	var b := current_scene
	if b == null:
		return false
	_frames += 1
	if b.get("picking") == true:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	b.hull = b.hull_max
	b.shield = b.shield_max
	b.pilot_hp = b.pilot_hp_max
	if _frames == 20:
		b.enemies.clear()
		b._dbg_boss_now()
	if _frames > 20:
		b._lanes.clear()
		b._intro = {}
		for e in b.enemies:
			if b._is_boss(e):
				e.hp = e.hp_max * float(OS.get_environment("BS_HP"))
				e.lay_t = 99.0
				if _frames == int(OS.get_environment("BS_AT")):
					e.atk_n = int(OS.get_environment("BS_KIND"))
					e.atk_t = 0.05
					e.erase("lock")
					e.atk_left = 0
	return false
