extends SceneTree
# BOSS ESCORTS (REVIEW-escorts.md): a boss fight with its escorts, AUTO on, pictures every ESC_EVERY frames.
#   cp tools/sim_override.cfg override.cfg (its own save folder), then (windowed, it draws):
#   ESC_STAGE=30 ESC_HP=0.45 godot --path . --script res://tools/dev/escort_capture.gd --fixed-fps 30
# ESC_STAGE the boss stage, ESC_HP the boss's health share held (below 0.5 = the quicker escort pace),
# ESC_OUT folder (captures_review/escorts), ESC_FROM / ESC_TO / ESC_EVERY frames. The hero and base are
# kept topped up so the fight runs on; the first card is taken at every pick. ESC_TOUGH=1: escorts cannot
# be shot down (to see the dives land); ESC_NOPIC=1: no pictures (headless).
var _frames := 0
var _from := 240
var _to := 1500
var _every := 20
var _out := "captures_review/escorts"

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("escort_capture.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_from = int(OS.get_environment("ESC_FROM")) if OS.has_environment("ESC_FROM") else _from
	_to = int(OS.get_environment("ESC_TO")) if OS.has_environment("ESC_TO") else _to
	_every = int(OS.get_environment("ESC_EVERY")) if OS.has_environment("ESC_EVERY") else _every
	_out = OS.get_environment("ESC_OUT") if OS.has_environment("ESC_OUT") else _out
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var st: int = int(OS.get_environment("ESC_STAGE")) if OS.has_environment("ESC_STAGE") else 30
	d["selected_stage"] = st
	d["stage_unlocked"] = maxi(int(d.get("stage_unlocked", 1)), st)
	d["auto_play"] = true
	d["auto_hinted"] = true
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()
	change_scene_to_file("res://battle.tscn")

func _process(_d: float) -> bool:
	var b := current_scene
	if b == null or not b.has_method("_dbg_boss_now"):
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
	var hp_k: float = float(OS.get_environment("ESC_HP")) if OS.has_environment("ESC_HP") else 0.45
	for e in b.enemies:
		if b._is_boss(e) and e.get("arrived", false):
			e.hp = maxf(float(e.hp), float(e.hp_max) * hp_k)
		elif e.has("escort") and OS.has_environment("ESC_TOUGH"):   # (a check of the dive: escorts that cannot be shot down)
			e.hp_max = 1e6
			e.hp = 1e6
	if _frames >= _from and _frames <= _to and (_frames - _from) % _every == 0 and not OS.has_environment("ESC_NOPIC"):
		var img := root.get_texture().get_image()
		img.save_png("res://%s/f%04d.png" % [_out, _frames])
	if _frames == _to:
		print("ESC capture: sent %d, shot down %d, dived into him %d, picks during the boss %d" % [b.esc_sent, b.esc_killed, b.esc_hits, b.esc_picks])
		quit(0)
	return false
