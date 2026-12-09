extends SceneTree
# THE REVIEWER'S PASS over the Heroes column, "Crew Shelf" (DESIGN-DECISIONS R8; REVIEW-column2.md, "Review").
# It opens the Heroes page inside the real Home, sends REAL taps (mouse events at a point on the screen, not a call
# into the page), reads the page's numbers and the picture's pixels, and saves sheets of the column at true scale.
# A real window, never --headless, and ONLY with an override.cfg that has its own save folder (it writes saves):
#   bash tools/dev/column2_run.sh win 960 --script res://tools/dev/column_review.gd     (and 800, 1100)
# Env: CR_OUT (folder, default res://captures_review/rv_column2/), CR_ONLY (part names, comma separated:
# scroll, view, states, taps, old, nodes).
# Prints "CR ok ..." / "CR FAIL ..." lines and "CR DONE: n fails".

const BASE_SAVE := "res://tools/dev/save_heroes1.json"
const CROP_W := 132   # the column and a little of the stage beside it

var _out := ""
var _vh := 0
var _fails := 0
var _only: PackedStringArray = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("column_review.gd: no override.cfg with a custom user dir: refused (it writes saves)")
		quit(1)
		return
	_run()

func _wait(n: int) -> void:
	for i in n:
		await process_frame

func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails += 1
	print("CR %s @%d: %s" % ["ok" if cond else "FAIL", _vh, what])

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _all_ids() -> Array:
	var out: Array = []
	for hid in Heroes.list():
		out.append(String(hid))
	return out

# a made-up save of today: `own` owned, `sel` on duty, `asc` ready to ascend, `can` = locked heroes who can join
func _save(own: Array, sel: String, asc: Array = [], can: Array = []) -> Dictionary:
	var sv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE_SAVE))
	var hb: Dictionary = sv.hero
	hb["owned"] = own
	hb["selected"] = sel
	hb["tiers"] = {}
	hb["shards"] = {}
	var lv := {}
	for i in own.size():
		lv[own[i]] = maxi(2, 24 - i * 3) if i < 7 else 1 + (i * 7) % 9
	for k in lv.keys():
		lv[k] = mini(int(lv[k]), Heroes.level_cap(Heroes.read(sv), String(k)) - 1)
	hb["levels"] = lv
	for id in asc:
		hb["levels"][id] = Heroes.level_cap(Heroes.read(sv), String(id))
		hb["shards"][id] = 999
	for id in can:
		hb["shards"][id] = 9999
	sv["coins"] = 900000
	sv["version"] = 8
	var have := Parts.read(sv)
	for k in have.keys():
		have[k] = 999
	for id in asc:
		var nd: Dictionary = Gates.need("hero", 2, Heroes.element_of(String(id)))
		for k in (nd.mats as Dictionary):
			have[k] = 999
	Parts.write(sv, have)
	return sv

func _open(sv: Dictionary) -> Control:
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(sv))
	f.close()
	root.set_meta("hub_tab", "NavGear")
	change_scene_to_file("res://hub.tscn")
	await _wait(55)
	return _by_script(root, "gear.gd") as Control

func _shot() -> Image:
	return root.get_texture().get_image()

func _crop(img: Image, gp: Control) -> Image:
	var colm := gp.find_child("HeroColumn", true, false) as Control
	var r := Rect2i(colm.get_global_rect().grow_individual(0, 8, 0, 4))
	r.size.x = CROP_W
	return img.get_region(r.intersection(Rect2i(Vector2i.ZERO, img.get_size())))

func _sheet(parts: Array, per_row: int, name: String, zoom: int = 1) -> void:
	if parts.is_empty():
		return
	var w: int = (parts[0] as Image).get_width()
	var h: int = (parts[0] as Image).get_height()
	var rows: int = int(ceil(float(parts.size()) / float(per_row)))
	var cols: int = mini(per_row, parts.size())
	var sh := Image.create(cols * (w + 6) + 6, rows * (h + 6) + 6, false, (parts[0] as Image).get_format())
	sh.fill(Color(0.3, 0.05, 0.3))   # (a loud gap colour: never mistaken for the page)
	for i in parts.size():
		sh.blit_rect(parts[i], Rect2i(0, 0, w, h), Vector2i(6 + (i % per_row) * (w + 6), 6 + int(i / float(per_row)) * (h + 6)))
	if zoom > 1:
		sh.resize(sh.get_width() * zoom, sh.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	sh.save_png(_out.path_join("%s_%d.png" % [name, _vh]))

# a REAL tap: press and release at a point of the screen
func _tap(at: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		root.push_input(ev)
		await _wait(2)

func _face(gp: Control, id: String) -> Button:
	return gp.find_child("ColFace_%s" % id, true, false) as Button

func _duty() -> String:
	return String(Heroes.read(Progress.read()).selected)

func _run() -> void:
	await _wait(2)
	_vh = int(root.get_visible_rect().size.y)
	_out = OS.get_environment("CR_OUT")
	if _out == "":
		_out = ProjectSettings.globalize_path("res://captures_review/rv_column2/")
	DirAccess.make_dir_recursive_absolute(_out)
	_only = OS.get_environment("CR_ONLY").split(",", false)
	root.get_node("Motion").call("set_user_reduced", false)
	for part in ["scroll", "view", "states", "taps", "old", "nodes", "final"]:
		if _only.has(part) or (_only.is_empty() and part != "final"):
			await call("_part_" + part)
	root.get_node("Motion").call("set_user_reduced", false)
	print("CR DONE @%d: %d fails" % [_vh, _fails])
	quit()

# ---- 18 owned: the whole column, a row at a time and half a row off; nothing cut, the spine stays ----
func _part_scroll() -> void:
	var gp: Control = await _open(_save(_all_ids(), "rook"))
	var cs: KineticScroll = gp.get("_col_scroll")
	var faces: Array = gp.get("_roster_faces")
	var spine := gp.find_child("HeroSpine", true, false) as Control
	var slot: float = (faces[0] as Control).size.y
	var rows: int = int(floor((cs.size.y - float(gp.COL_PAD)) / slot))
	_ok(faces.size() == 18 and slot >= 80.0 and slot >= 50.0 and is_equal_approx((faces[0] as Control).size.x, float(gp.COL_W)),
		"18 slots, each %s (touch area the column's width, 50 or more tall); %d whole rows in a list %.0f tall; scroll %.0f" % [str((faces[0] as Control).size), rows, cs.size.y, cs.max_scroll()])
	var sy0: float = spine.get_global_rect().position.y
	var parts: Array = []
	var y := 0.0
	var cut := 0
	var steps := 0
	while true:
		cs.scroll_to(minf(y, cs.max_scroll()), false)
		await _wait(6)
		parts.append(_crop(_shot(), gp))
		# every slot that is whole in the window: its bust (at rest or viewed) is inside the window and inside its slot
		var win := cs.get_global_rect()
		for i in faces.size():
			var fb := faces[i] as Control
			var fr := fb.get_global_rect()
			if fr.position.y >= win.position.y - 0.5 and fr.end.y <= win.end.y + 0.5:
				var br: Rect2 = gp.call("_shelf_bust_rect", fb, String((gp.get("_roster_ids") as Array)[i]), float(fb.get_meta("lift", 0.0)))
				if fr.position.y + br.position.y < win.position.y - 0.5 or br.position.y < -0.5 or br.position.x < -0.5 or br.end.x > float(gp.COL_W) + 0.5:
					cut += 1
					print("CR   cut: slot %d at scroll %.0f, bust %s" % [i, cs.scroll_y, str(br)])
		steps += 1
		if y >= cs.max_scroll():
			break
		y += slot * (float(maxi(rows - 1, 1)) + (0.5 if steps == 1 else 0.0))
	_ok(cut == 0, "18 owned, %d scroll stops: no bust of a whole slot leaves its slot, the column or the list's window" % steps)
	_ok(is_equal_approx(spine.get_global_rect().position.y, sy0) and not cs.is_ancestor_of(spine), "the spine did not move while the list scrolled")
	# the very end: the window's top rests in the empty foot of the row above (0 to 2.5 before a row begins), not through its level
	var top_in: float = INF
	for f in faces:
		var d: float = (f as Control).get_global_rect().position.y - cs.get_global_rect().position.y
		if d >= -0.5 and d < top_in:
			top_in = d
	_ok(is_equal_approx(cs.scroll_y, cs.max_scroll()) and top_in <= 2.5, "at the very end of the list the top row is whole and the row above shows at most its empty foot (%.1f)" % top_in)
	_sheet(parts, 12, "rv_18_scrolled")

# ---- 18 owned: a REAL tap on every bust VIEWS him and never equips; each viewed hero pictured ----
func _part_view() -> void:
	var gp: Control = await _open(_save(_all_ids(), "rook"))
	var cs: KineticScroll = gp.get("_col_scroll")
	var ids: Array = gp.get("_roster_ids")
	var faces: Array = gp.get("_roster_faces")
	var slot: float = (faces[0] as Control).size.y
	var parts: Array = []
	var bad := 0
	var over := 0
	for i in ids.size():
		var id := String(ids[i])
		cs.scroll_to(clampf(slot * float(i) - slot, 0.0, cs.max_scroll()), false)
		await _wait(5)
		var fb := faces[i] as Control
		var br: Rect2 = gp.call("_shelf_bust_rect", fb, id, 0.0)
		await _tap(fb.get_global_rect().position + br.get_center())
		await _wait(26)
		if String(gp.get("_view_id")) != id or _duty() != "rook" or not is_equal_approx(float(fb.get_meta("lift", 0.0)), 1.0):
			bad += 1
			print("CR   tap on %s: viewed %s, on duty %s, lift %s" % [id, gp.get("_view_id"), _duty(), str(fb.get_meta("lift", -1.0))])
		# the viewed head against the level text of the slot above (the text's box: 14 tall, ending 2 over the slot's end)
		var vr: Rect2 = gp.call("_shelf_bust_rect", fb, id, 1.0)
		if vr.position.y < -0.5:
			over += 1
		await _wait(4)
		parts.append(_crop(_shot(), gp))
	_ok(bad == 0, "a real tap on each of the 18 busts VIEWS that hero (lift complete) and leaves Rook on duty")
	_ok(over == 0, "no viewed bust reaches over the top of its own slot")
	_sheet(parts, 9, "rv_18_each_viewed")

# the colour of the rarity channel on screen, at its middle
func _channel_px(gp: Control, id: String) -> Color:
	var fb := _face(gp, id)
	var at: Vector2 = fb.get_global_rect().position + Vector2(float(gp.COL_W) * 0.5 - 14.0, float(gp.call("_shelf_seat_y", fb)) + 3.5)
	return _shot().get_pixelv(Vector2i(at))

# ---- the states and their combinations, 7 owned ----
func _part_states() -> void:
	var seven: Array = _all_ids().slice(0, 7)
	var parts: Array = []
	# (a) Rook on duty and viewed
	var gp: Control = await _open(_save(seven, "rook", ["ember"], ["gizmo"]))
	var spot: String = Spotlight.hero(Progress.read())
	print("CR   this week's Spotlight hero: ", spot)
	var c_rest := {}
	for id in seven:
		c_rest[id] = _channel_px(gp, String(id))
	parts.append(_crop(_shot(), gp))
	# (b) Frost viewed, Rook equipped
	await _tap(_face(gp, "frost").get_global_rect().get_center())
	await _wait(30)
	parts.append(_crop(_shot(), gp))
	var same := true
	for id in seven:
		var c: Color = _channel_px(gp, String(id))
		var d: float = absf(c.r - (c_rest[id] as Color).r) + absf(c.g - (c_rest[id] as Color).g) + absf(c.b - (c_rest[id] as Color).b)
		if d > 0.02:
			same = false
			print("CR   channel of %s changed: %s -> %s" % [id, str(c_rest[id]), str(c)])
	_ok(same and String(gp.get("_view_id")) == "frost" and _duty() == "rook", "Frost viewed, Rook on duty: the rarity channel of all seven is the same pixel colour as before")
	# (c) Equip (the real button): the tick goes to Frost
	var eq := gp.find_child("EquipHero", true, false) as Button
	_ok(eq != null and eq.is_visible_in_tree(), "the Equip button shows for a viewed hero who is not on duty")
	if eq != null:
		await _tap(eq.get_global_rect().get_center())
		await _wait(30)
	_ok(_duty() == "frost" and bool(gp.call("_face_state", "frost").in_use) and not bool(gp.call("_face_state", "rook").in_use), "a real tap on Equip puts Frost on duty (on duty: %s)" % _duty())
	parts.append(_crop(_shot(), gp))
	var c2: Color = _channel_px(gp, "frost")
	_ok(absf(c2.r - (c_rest["frost"] as Color).r) + absf(c2.g - (c_rest["frost"] as Color).g) + absf(c2.b - (c_rest["frost"] as Color).b) <= 0.02, "viewed + equipped: Frost's rarity channel is still its colour (%s)" % str(c2))
	# (d) Ember: Legendary, ascend-ready, not viewed, then viewed
	var cs: KineticScroll = gp.get("_col_scroll")
	cs.scroll_to(cs.max_scroll(), false)
	await _wait(8)
	var f_em := _face(gp, "ember")
	var asc := f_em.get_node_or_null("AscendBadge") as Control
	_ok(asc != null and asc.visible and Heroes.rarity("ember") == 5, "Ember (Legendary) ready to ascend wears the arrow")
	var c_e0: Color = _channel_px(gp, "ember")
	parts.append(_crop(_shot(), gp))
	await _tap(f_em.get_global_rect().get_center())
	await _wait(30)
	var c_e1: Color = _channel_px(gp, "ember")
	_ok(String(gp.get("_view_id")) == "ember" and absf(c_e0.r - c_e1.r) + absf(c_e0.g - c_e1.g) + absf(c_e0.b - c_e1.b) <= 0.02, "Ember viewed + ascend-ready: the rarity channel keeps its colour (%s -> %s)" % [str(c_e0), str(c_e1)])
	parts.append(_crop(_shot(), gp))
	# (e) Spotlight + ascend on ONE hero (the arrow wins), Spotlight alone, NEW, NEW + ascend, quest marks (viewed and not)
	var faces: Array = gp.get("_roster_faces")
	var ids: Array = gp.get("_roster_ids")
	f_em.set_meta("spot", true)                                  # Ember: Spotlight AND ascend
	(faces[4] as Control).set_meta("spot", true)                 # Nyx: Spotlight alone
	gp.call("_quest_mark", f_em, "ember", true)                  # Ember: quest + ascend + viewed
	gp.call("_quest_mark", faces[3], String(ids[3]), true)       # Hollow: quest alone
	gp.call("_pin_new", faces[3], Vector2(0, 0))                 # Hollow: NEW
	for i in [3, 4, 5]:
		gp.call("_shelf_layout", faces[i])
	await _wait(8)
	_ok(String(gp.call("_shelf_corner", f_em)) == "ascend" and String(gp.call("_shelf_corner", faces[4])) == "spot" and String(gp.call("_shelf_corner", faces[3])) == "new",
		"upper right: Ember (Spotlight + ascend) shows the arrow, Nyx the spark, Hollow NEW")
	parts.append(_crop(_shot(), gp))
	cs.scroll_to(maxf(float((faces[3] as Control).position.y) - 8.0, 0.0) if _vh < 900 else cs.scroll_y, false)
	await _wait(6)
	await _tap((faces[3] as Control).get_global_rect().position + (gp.call("_shelf_bust_rect", faces[3], String(ids[3]), 0.0) as Rect2).get_center() + Vector2(8, 8))
	await _wait(30)
	_ok(String(gp.get("_view_id")) == String(ids[3]), "a tap on the lower right of a bust that wears a quest mark and NEW still views him")
	parts.append(_crop(_shot(), gp))
	# (f) reduce motion: the lift lands on the next frame
	root.get_node("Motion").call("set_user_reduced", true)
	var f_sp := _face(gp, "sparks")
	cs.scroll_to(0.0, false)
	await _wait(6)
	var ev_at: Vector2 = f_sp.get_global_rect().get_center()
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = ev_at
		ev.global_position = ev_at
		root.push_input(ev)
	await _wait(1)
	_ok(String(gp.get("_view_id")) == "sparks" and is_equal_approx(float(f_sp.get_meta("lift", 0.0)), 1.0), "reduce motion: one frame after a real tap Sparks is viewed and his lift is complete (%.2f)" % float(f_sp.get_meta("lift", 0.0)))
	root.get_node("Motion").call("set_user_reduced", false)
	await _wait(10)
	parts.append(_crop(_shot(), gp))
	_sheet(parts, 9, "rv_states")
	_sheet(parts, 9, "rv_states_x2", 2)
	# (g) the drawer: grid, a locked hero who can join (red dot), the quiet arrow, the tick
	gp.call("_all_heroes")
	await _wait(45)
	var dots := 0
	var g_arrow := false
	for f in gp.get("_grid_faces"):
		if not is_instance_valid(f):
			continue
		var dn := (f as Node).get_node_or_null("Dot") as CanvasItem
		if dn != null and dn.visible:
			dots += 1
		var ab := (f as Node).get_node_or_null("AscendBadge") as CanvasItem
		if String((f as Node).name) == "GridFace_ember" and ab != null and ab.visible:
			g_arrow = true
	_ok(dots >= 1 and g_arrow and (gp.get("_grid_faces") as Array).size() == 18, "the drawer: 18 tiles, the red dot on a hero who can join (%d), the arrow on Ember" % dots)
	_shot().save_png(_out.path_join("rv_drawer_%d.png" % _vh))

# ---- taps on every part of a slot: its whole width and height views (except the quest mark's own area) ----
func _part_taps() -> void:
	var gp: Control = await _open(_save(_all_ids().slice(0, 7), "rook"))
	var fb := _face(gp, "frost")
	var r := fb.get_global_rect()
	var pts := {"left edge": Vector2(r.position.x + 2.0, r.get_center().y), "right edge": Vector2(r.end.x - 2.0, r.get_center().y), "level text": Vector2(r.get_center().x, r.end.y - 4.0),
		"top": Vector2(r.get_center().x, r.position.y + 2.0), "strip": Vector2(r.get_center().x, r.position.y + float(gp.call("_shelf_seat_y", fb)) + 2.0)}
	var miss: Array = []
	for k in pts.keys():
		await _tap(_face(gp, "rook").get_global_rect().get_center())
		await _wait(10)
		await _tap(pts[k])
		await _wait(10)
		if String(gp.get("_view_id")) != "frost":
			miss.append(k)
	_ok(miss.is_empty() and _duty() == "rook" and r.size.x >= float(gp.COL_W) - 0.5 and r.size.y >= 50.0, "a real tap anywhere in Frost's slot (%s, %s) views him, never equips (missed: %s)" % [str(r.size), ", ".join(pts.keys()), str(miss)])

# ---- an old, thin save: two heroes, no levels, no version ----
func _part_old() -> void:
	var gp: Control = await _open({"stage_unlocked": 12, "coins": 500, "hero": {"selected": "sparks", "owned": ["rook", "sparks"]}})
	_ok(gp != null and (gp.get("_roster_faces") as Array).size() == 2 and _duty() == "sparks" and String(gp.get("_view_id")) == "sparks", "an old thin save (two heroes, no levels, no version) opens: 2 slots, Sparks on duty and viewed")
	if gp != null:
		_crop(_shot(), gp).save_png(_out.path_join("rv_old_save_%d.png" % _vh))

# ---- nodes on beside nodes off, the same save, three times bigger ----
func _part_nodes() -> void:
	var parts: Array = []
	for off in [false, true]:
		var gp: Control = await _open(_save(_all_ids().slice(0, 7), "rook", ["hollow"]))
		if off:
			gp.set_meta("col_nodes_off", true)
		await _tap(_face(gp, "frost").get_global_rect().get_center())
		await _wait(30)
		_shot().save_png(_out.path_join("rv_nodes_%s_page_%d.png" % ["off" if off else "on", _vh]))
		parts.append(_crop(_shot(), gp))
	_sheet(parts, 2, "rv_nodes_on_left_off_right")
	_sheet(parts, 2, "rv_nodes_on_left_off_right_x3", 3)

# ---- the owner's pictures (CR_OUT = captures_review/column_final_built/): the page, 18 scrolled, a 3x crop, before / after ----
func _part_final() -> void:
	var gp: Control = await _open(_save(_all_ids().slice(0, 7), "rook", ["ember"]))
	await _tap(_face(gp, "frost").get_global_rect().get_center())
	await _wait(30)
	var img := _shot()
	img.save_png(_out.path_join("final_7_heroes_frost_viewed_rook_on_duty_%d.png" % _vh))
	var z := _crop(img, gp)
	z.resize(z.get_width() * 3, z.get_height() * 3, Image.INTERPOLATE_NEAREST)
	z.save_png(_out.path_join("final_column_3x_%d.png" % _vh))
	gp = await _open(_save(_all_ids(), "rook", ["ember"]))
	var cs: KineticScroll = gp.get("_col_scroll")
	var slot: float = ((gp.get("_roster_faces") as Array)[0] as Control).size.y
	var parts: Array = []
	for y in [0.0, slot * 2.5, slot * 7.0 + 2.0, cs.max_scroll()]:
		cs.scroll_to(minf(float(y), cs.max_scroll()), false)
		await _wait(8)
		if parts.size() == 1:
			_shot().save_png(_out.path_join("final_18_heroes_scrolled_page_%d.png" % _vh))
		parts.append(_crop(_shot(), gp))
	_sheet(parts, 4, "final_18_heroes_scrolled_top_half-slot_middle_end")
	if _vh != 960:
		return
	gp = await _open(JSON.parse_string(FileAccess.get_file_as_string(BASE_SAVE)))
	var after := _shot()
	var before := Image.load_from_file(OS.get_environment("CR_BEFORE")) if OS.get_environment("CR_BEFORE") != "" else null
	if before != null:
		before.convert(after.get_format())
		var sheet := Image.create(before.get_width() + after.get_width() + 72, maxi(before.get_height(), after.get_height()) + 48, false, after.get_format())
		sheet.fill(Color(0.012, 0.02, 0.035))
		sheet.blit_rect(before, Rect2i(Vector2i.ZERO, before.get_size()), Vector2i(24, 24))
		sheet.blit_rect(after, Rect2i(Vector2i.ZERO, after.get_size()), Vector2i(48 + before.get_width(), 24))
		sheet.save_png(_out.path_join("final_before_left_after_right_960.png"))
