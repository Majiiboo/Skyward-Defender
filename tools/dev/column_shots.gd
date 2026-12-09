extends SceneTree
# The pictures of the Heroes column, "Crew Shelf" (DESIGN-DECISIONS R8, REVIEW-column2.md): the Heroes page inside
# the real Home (bottom bar and all) in the states the row names, each with a 3x crop of the column beside it.
# A real window, never --headless, and ONLY with an override.cfg that has its own save folder (it writes saves):
#   bash tools/dev/column2_run.sh win 960 --script res://tools/dev/column_shots.gd
#   bash tools/dev/column2_run.sh win 800 --script res://tools/dev/column_shots.gd      (and 1100)
# Env: COLS_OUT (folder, default res://captures_review/column_built/), COLS_ONLY (shot names, comma separated),
# COLS_BEFORE (the "before" picture for the before/after sheet, taken at 960).
# Each window height takes the shots that list it.

const BASE_SAVE := "res://tools/dev/save_heroes1.json"
var SHOTS: Array = [
	{"name": "3_owned", "n": 3, "h": [800, 960, 1100]},
	{"name": "7_owned", "n": 7, "h": [800, 960, 1100]},
	{"name": "18_owned", "n": 18, "h": [800, 960, 1100]},
	{"name": "viewed_not_equipped", "n": 7, "view": "frost", "h": [960]},
	{"name": "viewed_and_equipped", "n": 7, "sel": "frost", "h": [960]},
	{"name": "legendary_ascend_ready", "n": 7, "asc": ["ember"], "view": "hollow", "scroll": 99.0, "h": [960]},
	{"name": "legendary_ascend_ready_viewed", "n": 7, "asc": ["ember"], "view": "ember", "h": [960]},
	{"name": "scrolled_half_a_slot", "n": 18, "scroll": 0.5, "view": "sparks", "h": [960]},
	{"name": "scrolled_to_the_end", "n": 18, "scroll": 99.0, "h": [960]},
	{"name": "closeups_orbit_mirage_blaze", "own": ["rook", "orbit", "mirage", "blaze", "sparks"], "view": "mirage", "h": [960]},
	{"name": "closeups_the_other_nine", "own": ["rook", "gizmo", "tundra", "inkwell", "cinder", "tusk", "prism", "arc", "solstice", "berg"], "view": "tundra", "h": [1100]},
	{"name": "nodes_off_fallback", "n": 7, "view": "frost", "nodes_off": true, "h": [960]},
	{"name": "marks_new_quest_spotlight", "n": 7, "view": "sparks", "asc": ["hollow"], "marks": true, "h": [960]},
	{"name": "reduce_motion_tap", "n": 7, "view": "frost", "reduce": true, "h": [960]},
	{"name": "all_heroes_drawer", "n": 7, "asc": ["ember"], "drawer": true, "h": [960]},
	{"name": "after_same_save_as_heroes1", "base": true, "h": [960]},
]

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("column_shots.gd: no override.cfg with a custom user dir: refused (it writes saves)")
		quit(1)
		return
	_run()

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _save_for(sh: Dictionary) -> Dictionary:
	var sv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE_SAVE))
	if bool(sh.get("base", false)):
		return sv
	var own: Array = sh.get("own", [])
	if own.is_empty():
		for hid in Heroes.list():
			if own.size() < int(sh.get("n", 3)):
				own.append(String(hid))
	var hb: Dictionary = sv.hero
	hb["owned"] = own
	hb["selected"] = String(sh.get("sel", own[0]))
	var lv := {}
	for i in own.size():
		lv[own[i]] = maxi(2, 24 - i * 3) if i < 7 else 1 + (i * 7) % 9
	hb["tiers"] = {}
	for k in lv.keys():   # (nobody over the cap of the star he arrives at)
		lv[k] = mini(int(lv[k]), Heroes.level_cap(Heroes.read(sv), String(k)) - 1)
	hb["levels"] = lv
	hb["tiers"] = {}
	hb["shards"] = {}
	for id in sh.get("asc", []):   # ready to ascend: at his cap, with the shards, parts and coins it asks
		var h := Heroes.read(sv)
		hb["levels"][id] = Heroes.level_cap(h, String(id))
		hb["shards"][id] = 999
	sv["coins"] = 900000
	sv["version"] = 8   # (SaveIO.VERSION: a made-up save of today, so no old-save step rewrites its stars)
	var have := Parts.read(sv)   # every part and material the next star could ask
	for k in have.keys():
		have[k] = 999
	for id in sh.get("asc", []):
		var nd: Dictionary = Gates.need("hero", 2, Heroes.element_of(String(id)))
		for k in (nd.mats as Dictionary):
			have[k] = 999
	Parts.write(sv, have)
	for id in sh.get("asc", []):
		print("COLSHOT ", sh.name, ": ", id, " why not ascend: '", Heroes.why_not_evolve(Heroes.read(sv), String(id), sv), "'")
	return sv

func _run() -> void:
	await _wait(2)
	var vh: int = int(root.get_visible_rect().size.y)
	var out := OS.get_environment("COLS_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://captures_review/column_built/")
	DirAccess.make_dir_recursive_absolute(out)
	DirAccess.make_dir_recursive_absolute(out.path_join("zoom"))
	var only := OS.get_environment("COLS_ONLY").split(",", false)
	for sh in SHOTS:
		if not (sh.h as Array).has(vh) or (not only.is_empty() and not only.has(String(sh.name))):
			continue
		var sv := _save_for(sh)
		var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(sv))
		f.close()
		root.get_node("Motion").call("set_user_reduced", false)
		root.set_meta("hub_tab", "NavGear")
		change_scene_to_file("res://hub.tscn")
		await _wait(50)
		var gp := _by_script(root, "gear.gd") as Control
		if gp == null:
			print("COLSHOT FAIL ", sh.name, ": no Heroes page")
			continue
		for id in sh.get("asc", []):
			print("COLSHOT ", sh.name, ": ", id, " ascend-ready = ", Heroes.ascend_ready(Progress.read(), Heroes.read(Progress.read()), String(id)), " rarity ", Heroes.rarity_name(String(id)), " why: ", Heroes.why_not_evolve(Heroes.read(Progress.read()), String(id), Progress.read()), " lv ", Heroes.level(Heroes.read(Progress.read()), String(id)), " cap ", Heroes.level_cap(Heroes.read(Progress.read()), String(id)), " tier ", Heroes.tier(Heroes.read(Progress.read()), String(id)), " owned ", Heroes.owned(Heroes.read(Progress.read()), String(id)))
		if bool(sh.get("nodes_off", false)):
			gp.set_meta("col_nodes_off", true)
		if bool(sh.get("reduce", false)):
			root.get_node("Motion").call("set_user_reduced", true)
		if sh.has("view"):
			gp.call("_tap_hero", String(sh.view))
			if bool(sh.get("reduce", false)):   # reduce motion: the lift is there on the very next frame
				await _wait(1)
				var fb := gp.find_child("ColFace_%s" % String(sh.view), true, false)
				print("COLSHOT reduce motion: one frame after the tap the lift is ", fb.get_meta("lift", -1.0))
		await _wait(8)
		if bool(sh.get("marks", false)):   # the marks that are hard to reach in a made-up save: shown by hand
			var faces: Array = gp.get("_roster_faces")
			gp.call("_pin_new", faces[2], Vector2(0, 0))
			gp.call("_quest_mark", faces[4], String((gp.get("_roster_ids") as Array)[4]), true)
			(faces[5] as Control).set_meta("spot", true)
			gp.call("_quest_mark", faces[3], String((gp.get("_roster_ids") as Array)[3]), true)   # (Hollow: quest AND ascend)
			for i in [2, 3, 4, 5]:
				gp.call("_shelf_layout", faces[i])
		var cs: KineticScroll = gp.get("_col_scroll")
		if sh.has("scroll") and cs != null:
			var slot: float = ((gp.get("_roster_faces") as Array)[0] as Control).size.y
			cs.scroll_to(minf(slot * float(sh.scroll), cs.max_scroll()), false)
		if bool(sh.get("drawer", false)):
			gp.call("_all_heroes")
		await _wait(40)
		var faces2: Array = gp.get("_roster_faces")
		var colm := gp.find_child("HeroColumn", true, false) as Control
		print("COLSHOT %s @%d: %d slots of %s, list %s, spotlight %s, scroll %.0f of %.0f" % [sh.name, vh, faces2.size(), str((faces2[0] as Control).size),
			str(cs.get_global_rect()), Spotlight.hero(Progress.read()), cs.scroll_y, cs.max_scroll()])
		var img: Image = root.get_texture().get_image()
		var nm := "column_%s_%d" % [String(sh.name), vh]
		img.save_png(out.path_join(nm + ".png"))
		var cr := Rect2i(colm.get_global_rect().grow_individual(0, 6, 34, 4))
		cr = cr.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		var z := img.get_region(cr)
		z.resize(z.get_width() * 3, z.get_height() * 3, Image.INTERPOLATE_NEAREST)
		z.save_png(out.path_join("zoom").path_join(nm + "_x3.png"))
		if bool(sh.get("base", false)):
			var bp := OS.get_environment("COLS_BEFORE")
			var before := Image.load_from_file(bp) if bp != "" else null
			if before != null:
				before.convert(img.get_format())
				var sheet := Image.create(before.get_width() + img.get_width() + 72, maxi(before.get_height(), img.get_height()) + 48, false, img.get_format())
				sheet.fill(Color(0.012, 0.02, 0.035))
				sheet.blit_rect(before, Rect2i(Vector2i.ZERO, before.get_size()), Vector2i(24, 24))
				sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(48 + before.get_width(), 24))
				sheet.save_png(out.path_join("column_before_after_sheet.png"))
				print("COLSHOT before/after sheet written (left: before, right: after)")
	root.get_node("Motion").call("set_user_reduced", false)
	print("COLSHOT done @", vh)
	quit()
