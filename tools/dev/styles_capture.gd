extends SceneTree
# ENEMY STYLES (ENEMY-VARIETY-PLAN.md step 5): pictures of each new move, staged by battle.gd _dbg_styles.
# Windowed (it draws), its own save folder:
#   cp tools/sim_override.cfg override.cfg; printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\n' >> override.cfg
#   SC_WHICH=stinger SC_STAGE=8 SC_OUT=C:/somewhere godot --path . --script res://tools/dev/styles_capture.gd --fixed-fps 30
#   rm override.cfg
# SC_WHICH: stinger, lob, clutch, mite, rebuild, burst, dart, queen, lancet (_dbg_styles), spots_two, spots_lesson,
# spots_missile (_dbg_spots: target circles and homing missiles), sp_hive / sp_magma / sp_sentinel (_dbg_setpiece: the set-pieces;
# SC_STAGE 9 / 29 / 59), or sky = a real fight's sky
# with nothing staged (SC_STAGE=61 for the mixed sky). SC_STAGE the stage (10), SC_OUT the folder (captures_review/
# styles), SC_FROM / SC_TO / SC_EVERY frames after the staging (0 / 90 / 6). SC_AUTO=1 keeps AUTO on (default off: the
# hero stands still in the middle and fires straight up). The hero and the base are kept topped up; the first card
# is taken at every pick. The pictures are named <which>_fNNNN.png.
var _frames := 0
var _stage_at := 150   # (after the stage card and the objectives banner have gone)
var _from := 0
var _to := 90
var _every := 6
var _out := ""
var _which := "stinger"

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("styles_capture.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	_which = OS.get_environment("SC_WHICH") if OS.has_environment("SC_WHICH") else _which
	_from = int(OS.get_environment("SC_FROM")) if OS.has_environment("SC_FROM") else _from
	_to = int(OS.get_environment("SC_TO")) if OS.has_environment("SC_TO") else _to
	_every = int(OS.get_environment("SC_EVERY")) if OS.has_environment("SC_EVERY") else _every
	_out = OS.get_environment("SC_OUT") if OS.has_environment("SC_OUT") else ProjectSettings.globalize_path("res://captures_review/styles")
	DirAccess.make_dir_recursive_absolute(_out)
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var st: int = int(OS.get_environment("SC_STAGE")) if OS.has_environment("SC_STAGE") else 10
	d["selected_stage"] = st
	d["stage_unlocked"] = maxi(int(d.get("stage_unlocked", 1)), st)
	d["auto_play"] = OS.get_environment("SC_AUTO") == "1"
	d["auto_hinted"] = true
	d["areas_briefed"] = [0, 1, 2, 3, 4, 5]   # (no planet briefing over the fight)
	if _which == "sky":
		_stage_at = int(OS.get_environment("SC_SKY_AT")) if OS.has_environment("SC_SKY_AT") else 900
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(d))
	out.close()
	change_scene_to_file("res://battle.tscn")

func _process(_d: float) -> bool:
	var b := current_scene
	if b == null or not b.has_method("_dbg_styles"):
		return false
	_frames += 1
	if b.get("picking") == true:
		var offer: Array = b._offer()
		if not offer.is_empty():
			b._pick_card(offer[0])
	if b.get("_supply_open") == true:
		b._supply_pick(0)
	b.hull = b.hull_max
	b.shield = b.shield_max
	b.pilot_hp = b.pilot_hp_max
	if _which != "sky":
		b.wave_spawn_t = 99.0
		if _frames == _stage_at and _which.begins_with("spots_"):   # SPOTTERS AND HOMING MISSILES: spots_two, spots_lesson, spots_missile (battle.gd _dbg_spots)
			b._dbg_spots(_which.substr(6))
		elif _frames == _stage_at and _which.begins_with("sp_"):   # SET-PIECES: sp_hive (SC_STAGE=9), sp_magma (29), sp_sentinel (59) (battle.gd _dbg_setpiece)
			b._dbg_setpiece(_which.substr(3))
		elif _frames == _stage_at:
			b._dbg_styles(_which)
	var f: int = _frames - _stage_at
	if f >= _from and f <= _to and (f - _from) % _every == 0:
		var img := root.get_texture().get_image()
		img.save_png(_out.path_join("%s_f%04d.png" % [_which, f]))
		if OS.get_environment("SC_LOG") == "1" and not b.enemies.is_empty():   # (where the first bugs are: a path in numbers)
			var at: Array = []
			for i in mini(b.enemies.size(), 3):
				at.append("%s %s %s" % [String(b.enemies[i].type), str(Vector2(b.enemies[i].pos).round()), String(b.enemies[i].state)])
			print("SC f%d: %s" % [f, " | ".join(at)])
	if f >= _to:
		print("SC %s: %d on screen, ways %s" % [_which, b.enemies.size(), str(b._ways_n)])
		quit(0)
	return false
