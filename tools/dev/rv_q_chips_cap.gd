extends SceneTree
# THE REVIEWER'S PICTURES for q_chips (decision 10.h; REVIEW-rv_q_chips.md): the Weapon page of a new save at Lv.4, the
# real UPGRADE press to Lv.5 and its moment, the socket with NEW, its drawer; the hero chips at 1 and at 2 stars; an old
# save's Lv.7 weapon. Real presses through the window. Needs a window and an override.cfg with its own save folder:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_rv_q_chips"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' > override.cfg
#   godot --path . --script res://tools/dev/rv_q_chips_cap.gd
# Env: RV_OUT (folder for pictures, default captures_review/rv_q_chips).

var _out := "captures_review/rv_q_chips"

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_q_chips_cap.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	if OS.get_environment("RV_OUT") != "":
		_out = OS.get_environment("RV_OUT")
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + _out))
	root.get_texture().get_image().save_png("res://%s/%s.png" % [_out, nm])

func _tap(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		root.push_input(e, true)

func _save(stars: int, wlv: Dictionary, extra: Dictionary = {}) -> void:
	var s := {"hints_on": false, "sound_on": false, "music_on": false, "stage_unlocked": 15, "selected_stage": 14, "coins": 6000, "crystals": 40, "pilot_xp": 0,
		"materials": {"barrel": 6}, "hero": {"selected": "rook", "owned": ["rook", "sparks"], "levels": {"rook": 12, "sparks": 12}, "tiers": {"rook": stars, "sparks": 2}, "shards": {}}}
	s.merge(extra, true)
	Progress.write(s)
	var d := Progress.read()
	Arsenal.settle(d)
	var a := Arsenal.read(d)
	for h in wlv:
		a[h].levels[Arsenal.first(h)] = int(wlv[h])
	Arsenal.write(d, a)
	Progress.write(d)

func _gear() -> Control:
	change_scene_to_file("res://gear.tscn")
	await _frames(30)
	return current_scene as Control

func _run() -> void:
	# ---- a new save, weapon Lv.4
	_save(2, {"rook": 4})
	var gp: Control = await _gear()
	gp.call("_weapons_screen")
	await _frames(50)
	await _shot("1_weapon_lv4")
	var wl: Control = gp.get_child(gp.get_child_count() - 1)
	var ub := wl.get_meta("up_btn") as Button
	_tap(ub.get_global_rect().get_center())
	await _frames(8)
	await _shot("2a_moment_8_frames")
	await _frames(60)
	await _shot("2_moment")
	var got: Button = null
	for c in gp.get_children():
		if String(c.name).contains("Moment"):
			for b in c.find_children("*", "Button", true, false):
				got = b as Button
	if got != null:
		_tap(got.get_global_rect().get_center())
	await _frames(50)
	await _shot("3_weapon_lv5_new")
	wl = gp.get_child(gp.get_child_count() - 1)
	var sock := wl.find_child("ChipSlot", true, false) as Control
	print("socket rect ", sock.get_global_rect(), " NEW ", sock.get_node_or_null("NewChip") != null)
	_tap(sock.get_global_rect().get_center())
	await _frames(50)
	await _shot("4_drawer")
	# ---- the hero chips at 2 stars and at 1 star
	gp = await _gear()
	gp.call("_dbg_hero_chips")
	await _frames(50)
	await _shot("5_hero_chips_2_stars")
	_save(1, {"rook": 4})
	gp = await _gear()
	gp.call("_dbg_hero_chips")
	await _frames(50)
	await _shot("6_hero_chips_1_star")
	gp = await _gear()
	await _frames(30)
	await _shot("6b_heroes_page_1_star")
	# ---- an old save: weapon Lv.7, a bought chip owned
	_save(2, {"rook": 7, "sparks": 12}, {"chips": {"owned": ["frag"], "fit": {}}, "new_seen": {"tab": []}})
	gp = await _gear()
	await _frames(30)
	await _shot("7b_heroes_page_2_stars_old_save")
	gp.call("_weapons_screen")
	await _frames(50)
	await _shot("7_old_save_lv7")
	print("rv_q_chips_cap: pictures in ", _out)
	quit(0)
