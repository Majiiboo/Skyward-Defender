extends SceneTree
# THE PICTURES AND MEASUREMENTS of REVIEW-marks2.md (the mark sweep on the Heroes column and stage). A real window,
# never --headless, and only with an override.cfg that has its own save folder (it writes saves):
#   M2_MODE=col  M2_OUT=captures_review/marks2/after bash tools/dev/marks2_run.sh win 960 --script res://tools/dev/marks2_shots.gd
#   M2_MODE=glow M2_OUT=...  (the platform's light for each of the six elements, measured, with a sheet to look at)
#   M2_MODE=glowfit          (the same, then it finds the numbers of gear.gd STAND_LIGHT: a saturation and a strength for each
#                            element at which all six add the same lightness and the same colour; M2_TL / M2_TC = other targets)
#   M2_MODE=drawer M2_OUT=... (the All heroes drawer with the Spotlight hero in its second row)
# M2_NEW=dot|chip = the column's NEW mark in that style (gear.gd COL_NEW); nothing = the game's own.
# col: the column's states, every picture a 2x crop of the column, the top of the list beside its end:
#   col_states_<h>.png       Rook equipped, Sparks viewed, Frost NEW, Hollow quest + ascend, Nyx quest + Spotlight,
#                            Ember ascend, Orbit Spotlight
#   col_everything_<h>.png   Rook viewed + equipped + NEW + quest + ascend-ready + Spotlight (every state at once),
#                            Sparks NEW + quest, Frost ascend + quest

const BASE_SAVE := "res://tools/dev/save_heroes1.json"

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("marks2_shots.gd: no override.cfg with a custom user dir: refused (it writes saves)")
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

func _save(n: int, asc: Array, sel: String) -> void:
	var sv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE_SAVE))
	var own: Array = []
	for hid in Heroes.list():
		if own.size() < n:
			own.append(String(hid))
	var hb: Dictionary = sv.hero
	hb["owned"] = own
	hb["selected"] = sel
	var lv := {}
	for i in own.size():
		lv[own[i]] = maxi(2, 24 - i * 3) if i < 7 else 1 + (i * 7) % 9
	hb["tiers"] = {}
	for k in lv.keys():
		lv[k] = mini(int(lv[k]), Heroes.level_cap(Heroes.read(sv), String(k)) - 1)
	hb["levels"] = lv
	hb["shards"] = {}
	for id in asc:
		hb["levels"][id] = Heroes.level_cap(Heroes.read(sv), String(id))
		hb["shards"][id] = 999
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
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(sv))
	f.close()

func _open() -> Control:
	root.get_node("Motion").call("set_user_reduced", false)
	root.set_meta("hub_tab", "NavGear")
	change_scene_to_file("res://hub.tscn")
	await _wait(50)
	var gp := _by_script(root, "gear.gd") as Control
	var st := OS.get_environment("M2_NEW")
	if gp != null and st != "":
		gp.set_meta("col_new_style", st)
	return gp

func _new(gp: Control, b: Control) -> void:
	if gp.has_method("_shelf_pin_new"):
		gp.call("_shelf_pin_new", b)
	else:
		gp.call("_pin_new", b, Vector2(0, 0))

func _col_crop(gp: Control) -> Image:
	var colm := gp.find_child("HeroColumn", true, false) as Control
	var img: Image = root.get_texture().get_image()
	var cr := Rect2i(colm.get_global_rect().grow_individual(2, 6, 30, 4)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var z := img.get_region(cr)
	z.resize(z.get_width() * 2, z.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return z

# the top of the list and its end, side by side (a short screen shows three slots at a time)
func _col_pair(gp: Control, path: String) -> void:
	var cs: KineticScroll = gp.get("_col_scroll")
	cs.scroll_to(0.0, false)
	await _wait(30)
	var a := await _col_crop_w(gp)
	var parts: Array = [a]
	var slot: float = ((gp.get("_roster_faces") as Array)[0] as Control).size.y
	var y := 0.0
	while y < cs.max_scroll() - 1.0:
		y = minf(y + slot * floorf(cs.size.y / slot), cs.max_scroll())
		cs.scroll_to(y, false)
		await _wait(30)
		parts.append(await _col_crop_w(gp))
	var w := 0
	for p in parts:
		w += (p as Image).get_width() + 8
	var sheet := Image.create(w, a.get_height(), false, a.get_format())
	sheet.fill(Color(0.012, 0.02, 0.035))
	var x := 0
	for p in parts:
		sheet.blit_rect(p, Rect2i(Vector2i.ZERO, (p as Image).get_size()), Vector2i(x, 0))
		x += (p as Image).get_width() + 8
	sheet.save_png(path)
	cs.scroll_to(0.0, false)

func _col_crop_w(gp: Control) -> Image:
	await _wait(2)
	return _col_crop(gp)

func _marks_print(gp: Control, tag: String) -> void:
	if not gp.has_method("_shelf_mark_rects"):
		return
	var faces: Array = gp.get("_roster_faces")
	var ids: Array = gp.get("_roster_ids")
	for i in faces.size():
		var m: Dictionary = gp.call("_shelf_mark_rects", faces[i])
		if not m.is_empty():
			print("M2 %s %-8s lv %s marks %s" % [tag, String(ids[i]), str(gp.call("_shelf_lv_rect", faces[i], String(ids[i]))), str(m)])

func _run() -> void:
	await _wait(2)
	var vh: int = int(root.get_visible_rect().size.y)
	var out := OS.get_environment("M2_OUT")
	if out == "":
		out = "captures_review/marks2/after"
	out = ProjectSettings.globalize_path("res://" + out)
	DirAccess.make_dir_recursive_absolute(out)
	var mode := OS.get_environment("M2_MODE")
	var suf := OS.get_environment("M2_NEW")
	if suf != "":
		suf = "_" + suf
	if mode == "col":
		# ---- the states, one a hero
		_save(7, ["hollow", "ember"], "rook")
		var gp: Control = await _open()
		gp.call("_tap_hero", "sparks")
		await _wait(10)
		var faces: Array = gp.get("_roster_faces")
		var ids: Array = gp.get("_roster_ids")
		_new(gp, faces[2])
		gp.call("_quest_mark", faces[3], String(ids[3]), true)
		gp.call("_quest_mark", faces[4], String(ids[4]), true)
		for i in faces.size():
			(faces[i] as Control).set_meta("spot", i == 4 or i == 6)
			gp.call("_shelf_layout", faces[i])
		await _col_pair(gp, out.path_join("col_states%s_%d.png" % [suf, vh]))
		_marks_print(gp, "states")
		root.get_texture().get_image().save_png(out.path_join("page_states%s_%d.png" % [suf, vh]))
		# ---- every state at once on one hero
		_save(7, ["rook", "frost"], "rook")
		gp = await _open()
		faces = gp.get("_roster_faces")
		ids = gp.get("_roster_ids")
		_new(gp, faces[0])
		_new(gp, faces[1])
		for i in 3:
			gp.call("_quest_mark", faces[i], String(ids[i]), true)
		for i in faces.size():
			(faces[i] as Control).set_meta("spot", i == 0)
			gp.call("_shelf_layout", faces[i])
		await _col_pair(gp, out.path_join("col_everything%s_%d.png" % [suf, vh]))
		_marks_print(gp, "everything")
	elif mode == "drawer":
		_save(7, ["ember"], "rook")
		var gp2: Control = await _open()
		gp2.call("_tap_hero", String(OS.get_environment("M2_VIEW")) if OS.get_environment("M2_VIEW") != "" else "rook")
		await _wait(10)
		gp2.call("_all_heroes")
		await _wait(20)
		for fb in gp2.get("_grid_faces"):   # the Spotlight on heroes of the first and second row (the pill by another hero's name)
			var nm := String((fb as Control).tooltip_text)
			if nm == "Nyx" or nm == "Ember" or nm == "Rook":
				(fb as Control).set_meta("spot", true)
				(fb as Control).queue_redraw()
		await _wait(40)
		var img: Image = root.get_texture().get_image()
		img.save_png(out.path_join("drawer_spotlight_%d.png" % vh))
		var z := img.get_region(Rect2i(0, 150, 480, 280))
		z.resize(960, 560, Image.INTERPOLATE_NEAREST)
		z.save_png(out.path_join("drawer_spotlight_x2_%d.png" % vh))
	elif mode == "glow" or mode == "glowfit" or mode == "glowfit1":
		_save(18, [], "rook")
		var gp3: Control = await _open()
		var plat: Control = gp3.get("_plat")
		var sc: Control = gp3.get("_showcase")
		var au = gp3.get("_aura")
		var crops: Array = []
		var got := {}
		var heroes := {"ion": "rook", "scavenger": "sparks", "frost": "frost", "void": "hollow", "nightmare": "nyx", "solar": "ember"}
		var c := Vector2(plat.size.x * 0.5, plat.size.y - 40.0)
		var rx: float = minf(plat.size.x * 0.38, float(plat.get("disc_w")) * 0.5)
		var rr := Rect2i(Rect2(plat.global_position + c - Vector2(rx * 1.35, rx * 0.62), Vector2(rx * 2.7, rx * 1.1)))
		if OS.get_environment("M2_LITE") == "1":   # (review) battery saver: the pooled light is not drawn, the rings and beads are
			Perf.apply("saver")
		for el in heroes.keys():
			gp3.call("_tap_hero", String(heroes[el]))
			await _wait(20)
			if OS.get_environment("M2_GLOW") != "":   # (review) the light at another star count: 0 = one star, 1 = five stars
				plat.set("glow", float(OS.get_environment("M2_GLOW")))
				var sl2: Array = gp3.call("stand_light", el, float(OS.get_environment("M2_GLOW")))   # (as _paint_hero does for a hero with those stars)
				plat.set("glow_col", sl2[0])
				plat.set("light_k", sl2[1])
			if OS.get_environment("M2_RAW") == "1":   # (review) the light as it was before marks2: the palette colour, strength 1
				plat.set("glow_col", Heroes.element_color(el))
				plat.set("light_k", 1.0)
			sc.visible = false
			if au != null and is_instance_valid(au):
				(au as CanvasItem).visible = false
			var m: Array = await _measure(plat, rr)
			got[el] = m
			print("M2GLOW %-10s (%-8s) light %s x %.2f | added: lightness dL %.4f  colour dC %.4f  both dE %.4f" % [
				el, Heroes.element_name(el), str(plat.get("glow_col")), float(plat.get("light_k")) if plat.get("light_k") != null else 1.0, m[0], m[1], m[2]])
			crops.append(m[3])
			sc.visible = true
		var sheet := Image.create((crops[0] as Image).get_width() * 2 + 8, ((crops[0] as Image).get_height() + 8) * 3, false, (crops[0] as Image).get_format())
		sheet.fill(Color(0.012, 0.02, 0.035))
		for i in crops.size():
			sheet.blit_rect(crops[i], Rect2i(Vector2i.ZERO, (crops[i] as Image).get_size()), Vector2i((i % 2) * ((crops[0] as Image).get_width() + 8), (i / 2) * ((crops[0] as Image).get_height() + 8)))
		sheet.save_png(out.path_join("glow_six_elements_%d.png" % vh))
		var t_l := 0.0
		var t_c := 0.0
		var lo_l := 9.0
		var hi_l := 0.0
		var lo_c := 9.0
		var hi_c := 0.0
		for el in got.keys():
			t_l += float(got[el][0]) / 6.0
			t_c += float(got[el][1]) / 6.0
			lo_l = minf(lo_l, float(got[el][0]))
			hi_l = maxf(hi_l, float(got[el][0]))
			lo_c = minf(lo_c, float(got[el][1]))
			hi_c = maxf(hi_c, float(got[el][1]))
		print("M2GLOW mean dL %.4f dC %.4f | loudest / faintest: lightness %.2f x, colour %.2f x" % [t_l, t_c, hi_l / lo_l, hi_c / lo_c])
		# (follow3) the loudness itself: dE, lightness and colour together
		var t_e := 0.0
		var lo_e := 9.0
		var hi_e := 0.0
		for el in got.keys():
			t_e += float(got[el][2]) / 6.0
			lo_e = minf(lo_e, float(got[el][2]))
			hi_e = maxf(hi_e, float(got[el][2]))
		print("M2GLOW mean dE %.4f | loudest / faintest, both together: %.2f x" % [t_e, hi_e / lo_e])
		if mode == "glowfit1":
			# (follow3) THE STRENGTH ALONE: every element keeps the colour gear.gd gives it (its own hue AND its own
			# saturation); only how strong its light is drawn is found, so that all six add the same dE (M2_TE = the target)
			if OS.get_environment("M2_TE") != "":
				t_e = float(OS.get_environment("M2_TE"))
			print("M2FIT1 target dE %.4f" % t_e)
			var line1 := ""
			for el in heroes.keys():
				gp3.call("_tap_hero", String(heroes[el]))
				await _wait(20)
				var gk: float = float(OS.get_environment("M2_GLOW")) if OS.get_environment("M2_GLOW") != "" else float(plat.get("glow"))
				plat.set("glow", gk)
				var sl3: Array = gp3.call("stand_light", el, gk)
				plat.set("glow_col", sl3[0])
				sc.visible = false
				var gain1: float = float(sl3[1])
				var m3: Array = []
				for it in 7:
					plat.set("light_k", gain1)
					m3 = await _measure(plat, rr)
					if it == 6:
						break
					gain1 = clampf(gain1 * pow(t_e / float(m3[2]), 0.9), 0.4, 2.2)
				print("M2FIT1 %-10s strength %.3f -> dL %.4f dC %.4f dE %.4f" % [el, gain1, m3[0], m3[1], m3[2]])
				line1 += "%s: %.3f, " % [el, gain1]
				sc.visible = true
			print("M2FIT1 strengths {", line1, "}")
		if mode == "glowfit":
			# find, for each element, the saturation and the strength of its light at which it adds the mean lightness and
			# the mean colour (M2_TL / M2_TC = other targets). The hue is the element's own and is never changed.
			if OS.get_environment("M2_TL") != "":
				t_l = float(OS.get_environment("M2_TL"))
			if OS.get_environment("M2_TC") != "":
				t_c = float(OS.get_environment("M2_TC"))
			print("M2FIT targets dL %.4f dC %.4f" % [t_l, t_c])
			var line := ""
			for el in heroes.keys():
				gp3.call("_tap_hero", String(heroes[el]))
				await _wait(20)
				if OS.get_environment("M2_GLOW") != "":   # (review) fit at another star count
					plat.set("glow", float(OS.get_environment("M2_GLOW")))
				sc.visible = false
				var base: Color = Heroes.element_color(el)
				var sat: float = (plat.get("glow_col") as Color).s
				var gain: float = float(plat.get("light_k"))
				var m2: Array = []
				for it in 9:
					plat.set("glow_col", Color.from_hsv(base.h, sat, 1.0))
					plat.set("light_k", gain)
					m2 = await _measure(plat, rr)
					print("M2FIT %-10s try %d: sat %.3f strength %.3f -> dL %.4f dC %.4f" % [el, it, sat, gain, m2[0], m2[1]])
					if it == 8:
						break
					gain = clampf(gain * pow(t_l / float(m2[0]), 0.9), 0.4, 2.2)
					sat = clampf(sat * pow(t_c / float(m2[1]), 0.8), 0.25, 1.0)
				line += "\"%s\": [%.2f, %.2f], " % [el, sat, gain]
				sc.visible = true
			print("M2FIT STAND_LIGHT := {", line, "}")
	print("M2 done ", mode, " @", vh)
	quit()

# sRGB -> OKLab (Bjorn Ottosson's matrices): x = L, y = a, z = b
func _oklab(c: Color) -> Vector3:
	var lc := c.srgb_to_linear()
	var l: float = 0.4122214708 * lc.r + 0.5363325363 * lc.g + 0.0514459929 * lc.b
	var m: float = 0.2119034982 * lc.r + 0.6806995451 * lc.g + 0.1073969566 * lc.b
	var s: float = 0.0883024619 * lc.r + 0.2817188376 * lc.g + 0.6299787005 * lc.b
	l = pow(maxf(l, 0.0), 1.0 / 3.0)
	m = pow(maxf(m, 0.0), 1.0 / 3.0)
	s = pow(maxf(s, 0.0), 1.0 / 3.0)
	return Vector3(0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)

# what the platform ADDS to the bare stage, pixel by pixel, in OKLab (a space made so that equal distances look
# equally different): [dL = how much lighter, dC = how much more colour, dE = both together, the last picture].
# The mean over a few frames (the beads travel, the light breathes a little)
func _measure(plat: Control, rr: Rect2i) -> Array:
	plat.set_process(false)   # the slow breath of the light (about 9 % up and down over 7 s) is held at its middle
	plat.set("t", 0.0)
	plat.queue_redraw()
	for ch in plat.get_children():
		(ch as CanvasItem).queue_redraw()
	plat.visible = false
	await _wait(4)
	var b0: Image = root.get_texture().get_image().get_region(rr)
	plat.visible = true
	var s_l := 0.0
	var s_c := 0.0
	var s_e := 0.0
	var shots := 6
	var keep: Image = null
	shots = 2
	for sidx in shots:
		await _wait(9)
		var im: Image = root.get_texture().get_image().get_region(rr)
		keep = im
		var n := 0
		var a_l := 0.0
		var a_c := 0.0
		var a_e := 0.0
		for y in range(0, im.get_height(), 2):
			for x in range(0, im.get_width(), 2):
				var p := _oklab(im.get_pixel(x, y))
				var q := _oklab(b0.get_pixel(x, y))
				var dl: float = p.x - q.x
				var dc: float = Vector2(p.y - q.y, p.z - q.z).length()
				a_l += absf(dl)
				a_c += dc
				a_e += sqrt(dl * dl + dc * dc)
				n += 1
		s_l += a_l / n
		s_c += a_c / n
		s_e += a_e / n
	return [s_l / shots, s_c / shots, s_e / shots, keep]
