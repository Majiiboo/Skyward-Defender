extends SceneTree
# A REAL FIGHT IN A LOOK (2026-12-04): writes a test save (tools/dev/save_rich.json + the hero on duty, the look
# owned and worn, AUTO on, a stage), opens battle.tscn and saves the screen a few times while the autopilot flies,
# so a look's fight pieces are seen in the real fight (bolts leaving the muzzle, the HUD, the bugs).
# Needs override.cfg (its own save folder: refused without) with a real window 480x960.
#   LF_HERO=orbit LF_LOOK=neon LF_STAGE=12 LF_OUT=C:/.../orbit godot --path . --script res://tools/dev/look_fight.gd
#   -> <LF_OUT>_1.png .. _3.png at LF_AT seconds ("5,8,11")

var _t := 0.0
var _shots: Array = []
var _n := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("look_fight.gd: no override.cfg with a custom user dir: refused (it writes a save)")
		quit(1)
		return
	var hero := OS.get_environment("LF_HERO")
	var look := OS.get_environment("LF_LOOK")
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var sv: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var h := Heroes.read(sv)
	if not (h.owned as Array).has(hero):
		(h.owned as Array).append(hero)
	h.selected = hero
	sv["hero"] = Heroes.write(h)
	if look != "":
		Skins.grant(sv, hero, look)
		var b: Dictionary = sv.get("looks", {})
		var on: Dictionary = b.get("on", {})
		on[hero] = look
		b["on"] = on
		sv["looks"] = b
	var st := int(OS.get_environment("LF_STAGE")) if OS.get_environment("LF_STAGE") != "" else 12
	sv["stage_unlocked"] = maxi(int(sv.get("stage_unlocked", 1)), st + 1)
	sv["selected_stage"] = st
	sv["selected_elite"] = false
	sv["auto_play"] = true
	sv["auto_hinted"] = true
	if OS.get_environment("LF_DEV") == "1":   # dev mode: a new hero not released yet flies too (Heroes.shown, wave 1)
		sv["dev_mode"] = true
		DevTools.on = true   # (already now: the save's first load brings the old test save up to date before it reads the switch)
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(sv))
	out.close()
	for s in OS.get_environment("LF_AT").split(",", false) if OS.get_environment("LF_AT") != "" else ["5", "8", "11"]:
		_shots.append(float(s))
	change_scene_to_file("res://battle.tscn")

var _called := false

func _process(delta: float) -> bool:
	_t += delta
	# LF_CALL=_dbg_crowd LF_CALL_AT=2: call a capture hook on the fight at that second (once)
	if not _called and OS.get_environment("LF_CALL") != "" and _t >= float(OS.get_environment("LF_CALL_AT") if OS.get_environment("LF_CALL_AT") != "" else "2"):
		_called = true
		if current_scene != null and current_scene.has_method(OS.get_environment("LF_CALL")):
			current_scene.call(OS.get_environment("LF_CALL"))
	if _n < _shots.size() and _t >= float(_shots[_n]):
		_n += 1
		var p := OS.get_environment("LF_OUT") + "_%d.png" % _n
		var img := root.get_texture().get_image()
		img.save_png(p)
		# and the hero alone, three times bigger (he is about 67 px tall in the fight)
		var b: Node = current_scene
		if b != null and "soldier_pos" in b:
			var sp: Vector2 = b.soldier_pos
			var r := Rect2i(Vector2i(sp) - Vector2i(80, 110), Vector2i(160, 190)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
			if r.size.x > 10 and r.size.y > 10:
				var c := img.get_region(r)
				c.resize(r.size.x * 3, r.size.y * 3, Image.INTERPOLATE_LANCZOS)
				c.save_png(p.replace(".png", "_hero.png"))
		print("look fight saved ", p, " hero ", PilotRig.fight_hero, " look ", PilotRig.fight_look_dir)
		if _n >= _shots.size():
			quit()
	return false
