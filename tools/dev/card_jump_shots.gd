extends SceneTree
# Pictures of the card book's jump (Rudy's phone notes 2026-12-04, item 2): an evolution's sheet, then a tap on one
# of its pieces, the book turned to that card with the gold ring on it, then that card's own sheet.
#   sed 's/skybound_sim/skybound_sim_pn_cards/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   CJ_OUT=<folder> CJ_HERO=rook CJ_EVO=storm_volley CJ_PIECE=rapid_pulse CAP_SAVE=tools/dev/save_rich.json \
#     godot --path . --script res://tools/dev/card_jump_shots.gd
#   rm override.cfg
# Writes <folder>/cj_1_evo.png (the evolution's sheet), cj_1b_press.png (the piece held down: squeezed, lit edge), cj_2_ring.png (the card ringed), cj_3_card.png (its sheet).

var _f := 0
var _t0 := 0
var _out := ""
var _gear: Node = null
var _hit: Button = null
var _down := 0

func _initialize() -> void:
	var sv := OS.get_environment("CAP_SAVE")
	if sv != "" and not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("card_jump_shots.gd: no override.cfg with a custom user dir, CAP_SAVE refused")
		quit(1)
		return
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(f.get_as_text())
			out.close()
	_out = OS.get_environment("CJ_OUT")
	if _out == "":
		_out = "user://"
	DirAccess.make_dir_recursive_absolute(_out)
	change_scene_to_file("res://gear.tscn")

func _env(k: String, d: String) -> String:
	var v := OS.get_environment(k)
	return v if v != "" else d

func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(_out.path_join(name))
	print("card_jump_shots: ", _out.path_join(name))

func _process(_dt: float) -> bool:
	_f += 1
	if _f == 12:
		_gear = current_scene
		var evo := _env("CJ_EVO", "storm_volley")
		_gear.call("_dbg_cards_page", _env("CJ_HERO", "rook"), "%d" % Cards.KIND_ORDER.find("evo"), evo)
	elif _f == 70:
		_shot("cj_1_evo.png")
		var hit: Button = null
		for c in _gear.get_children():
			var b := (c as Node).find_child("Go_" + _env("CJ_PIECE", "rapid_pulse"), true, false) as Button
			if b != null:
				hit = b
		if hit == null:
			print("card_jump_shots: no Go_ button found")
			quit(1)
			return true
		_hit = hit
		hit.button_down.emit()   # (a finger held on the piece: the house squeeze and the lit edge, then the tap)
		_down = Time.get_ticks_msec()
	elif _down > 0 and _t0 == 0 and Time.get_ticks_msec() - _down >= 300:
		_shot("cj_1b_press.png")
		_hit.button_up.emit()
		_hit.pressed.emit()
		_t0 = Time.get_ticks_msec()
	elif _t0 > 0 and _f > 70:
		var ms := Time.get_ticks_msec() - _t0
		if ms >= 650 and not has_meta("s2"):
			set_meta("s2", true)
			_shot("cj_2_ring.png")
		elif ms >= 1500 and not has_meta("s3"):
			set_meta("s3", true)
			_shot("cj_3_card.png")
			quit(0)
	return false
