extends SceneTree
# THE PROGRESSION-CARD DEVICE PASS IN ONE RUN (9 Dec, key "pgcard"; REVIEW-pgcard.md). capture.gd opens the game once a
# picture and writes every frame as a PNG; on a busy PC that is minutes a picture. This opens the game ONCE, walks Base,
# Drone, Forge and the Research Lab through their states at each screen height and saves one picture a state.
# It needs a window (not --headless) and an override.cfg with its own save folder:
#   sed 's/skybound_sim/skybound_sim_pgcard/' tools/sim_override.cfg > override.cfg
#   printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   PG_PRE=after godot --path . --script res://tools/dev/pgcard_shots.gd        (rm override.cfg after)
# Env: PG_PRE (the pictures' prefix, default "shot"), PG_H ("800,960,1100"), PG_ONLY (only names holding this),
# PG_SAVE (default tools/dev/save_pgcard.json), PG_DIR (default captures_review/pgcard).
# Pictures: <PG_DIR>/<PG_PRE>_<name>_<height>.png, and <PG_PRE>_<name>_sheet.png (every height side by side).
# It also prints "PG SMALL ..." for every control on screen whose touch area is under 50 x 50 (the drawers and sheets
# tools/dev/touch_audit.gd does not open).

# [name, where ("hub" = a Heroes tab inside Home, else a scene), Heroes tab or "", script to call on, method, args, seconds to wait]
const SHOTS := [
	["base_a", "hub", 1, "gear.gd", "_dbg_base", ["pod", "0"], 1.0],
	["base_lv9", "hub", 1, "gear.gd", "_dbg_base", ["pod", "1"], 1.0],
	["base_lv10", "hub", 1, "gear.gd", "_dbg_base", ["pod", "2"], 1.0],
	["base_empty", "hub", 1, "gear.gd", "_dbg_base", ["pod", "3"], 1.0],
	["base_picker", "hub", 1, "gear.gd", "_dbg_base", ["picker", "0,armory"], 2.0],
	["base_details", "hub", 1, "gear.gd", "_dbg_base", ["sheet", "shield_gen"], 1.6],
	["base_levelup", "hub", 1, "gear.gd", "_dbg_base", ["level", "0"], 1.05],
	["drone_a", "hub", 2, "gear.gd", "_dbg_drone", ["sub", "0"], 1.0],
	["drone_part", "hub", 2, "gear.gd", "_dbg_drone", ["part", "body,scout"], 1.8],
	["drone_weapon", "hub", 2, "gear.gd", "_dbg_drone", ["part", "pod,missile"], 1.8],
	["drone_level", "hub", 2, "gear.gd", "_dbg_drone", ["level", ""], 1.05],
	["drone_ladder", "hub", 2, "gear.gd", "_dbg_drone", ["ladder", ""], 1.6],
	["forge_a", "hub", 3, "", "", [], 1.2],
	["forge_short", "hub", 3, "forge.gd", "_dbg_recipe", ["coil", 1], 1.2],
	["forge_lens", "hub", 3, "forge.gd", "_dbg_recipe", ["lens", 1], 1.2],
	["forge_recipe", "hub", 3, "forge.gd", "_where", ["coil"], 1.6],
	["research_a", "res://research_page.tscn", "", "", "_dbg_at", ["X1", "1.0", "0"], 1.2],
	["research_open", "res://research_page.tscn", "", "", "_dbg_at", ["X1", "1.0", "1"], 1.4],
	["research_locked", "res://research_page.tscn", "", "", "_dbg_at", ["D3", "1.0", "0"], 1.2],
	["research_done", "res://research_page.tscn", "", "", "_dbg_at", ["D1", "1.0", "1"], 1.4],
	["research_key", "res://research_page.tscn", "", "", "_dbg_at", ["B-a", "1.0", "1"], 1.4],
	["research_over", "res://research_page.tscn", "", "", "_dbg_overview", [], 1.2],
]

var _save_text := ""

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("pgcard_shots.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var sv := OS.get_environment("PG_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_pgcard.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f == null:
		push_error("pgcard_shots.gd: no save at " + sv)
		quit(1)
		return
	_save_text = f.get_as_text()
	_run()

func _wait(secs: float, frames: int = 6) -> void:
	var t0 := Time.get_ticks_msec()
	var n := 0
	while n < frames or float(Time.get_ticks_msec() - t0) < secs * 1000.0:
		await process_frame
		n += 1

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null

func _run() -> void:
	var pre := OS.get_environment("PG_PRE")
	if pre == "":
		pre = "shot"
	var dir := OS.get_environment("PG_DIR")
	if dir == "":
		dir = "captures_review/pgcard"
	var out_dir := ProjectSettings.globalize_path("res://" + dir)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var hs_s := OS.get_environment("PG_H")
	if hs_s == "":
		hs_s = "800,960,1100"
	var only := OS.get_environment("PG_ONLY")
	var done := 0
	var small := 0
	for h_s in hs_s.split(",", false):
		var h := int(h_s)
		root.content_scale_size = Vector2i(480, h)
		DisplayServer.window_set_size(Vector2i(480, h))
		await _wait(0.3)
		for shot in SHOTS:
			var nm := String(shot[0])
			if only != "" and not nm.contains(only):
				continue
			Progress.write(Dictionary(JSON.parse_string(_save_text)))   # (through the game's own writer: its cache stays true)
			if String(shot[1]) == "hub":
				root.set_meta("hub_tab", "NavGear")
				root.set_meta("gear_page", int(shot[2]))
				change_scene_to_file("res://hub.tscn")
			else:
				change_scene_to_file(String(shot[1]))
			await _wait(1.6, 40)
			if String(shot[4]) != "":
				var on: Node = current_scene if String(shot[3]) == "" else _by_script(root, String(shot[3]))
				if on == null:
					print("PG: no node with script ", shot[3], " for ", nm)
				else:
					on.callv(String(shot[4]), Array(shot[5]))
			await _wait(float(shot[6]), 12)
			var img := root.get_texture().get_image()
			var path := "%s/%s_%s_%d.png" % [out_dir, pre, nm, h]
			img.save_png(path)
			small += _touch(nm, h)
			done += 1
			print("PG: ok ", path.get_file(), "  ", img.get_width(), "x", img.get_height())
	_sheets(out_dir, pre, hs_s.split(",", false), only)
	print("PG SHOTS: ", done, "   PG SMALL TOUCH: ", small)
	quit(0)

# THE TOUCH CHECK of the state on screen (the rule of tools/dev/touch_audit.gd, which walks pages and tabs but opens no
# drawer, sheet or picker): every visible control a finger can press, on screen, must take a touch at least 50 x 50.
const MIN := 50.0

static func _pressable(c: Control) -> bool:
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	if c is BaseButton or c is Slider or c is LineEdit or c is SpinBox:
		return true
	if c is ScrollContainer or c is KineticScroll or c is ScrollBar:
		return false
	if not c.get_signal_connection_list("gui_input").is_empty():
		return true
	var s: Script = c.get_script()
	while s != null:
		if s.get_script_method_list().any(func(m: Dictionary) -> bool: return String(m.name) == "_gui_input"):
			return true
		s = s.get_base_script()
	return false

static func _touch_rect(c: Control) -> Rect2:
	var r := c.get_global_rect()
	if c.get_script() == null or not c.has_method("_has_point"):
		return r
	var mid := c.size * 0.5
	var sc := c.get_global_transform().get_scale().abs()
	var ext := [0.0, 0.0, 0.0, 0.0]
	var dirs := [Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)]
	for i in 4:
		var d: Vector2 = dirs[i]
		var edge := absf(d.x) * mid.x + absf(d.y) * mid.y
		var k := 0.0
		while k < 40.0 and bool(c.call("_has_point", mid + d * (edge + k + 0.5))):
			k += 1.0
		ext[i] = k
	return r.grow_individual(float(ext[0]) * sc.x, float(ext[1]) * sc.y, float(ext[2]) * sc.x, float(ext[3]) * sc.y)

func _touch(nm: String, h: int) -> int:
	var vp := root.get_visible_rect()
	var n := 0
	for x in root.find_children("*", "Control", true, false):
		var c := x as Control
		if not c.is_visible_in_tree() or not _pressable(c):
			continue
		var gr := c.get_global_rect()
		if gr.size.x < 1.0 or gr.size.y < 1.0 or not vp.intersects(gr):
			continue
		var tr := _touch_rect(c)
		if tr.size.x >= MIN - 0.01 and tr.size.y >= MIN - 0.01:
			continue
		var words := ""
		if c is Button and String((c as Button).text).strip_edges() != "":
			words = String((c as Button).text).left(24)
		else:
			for l in c.find_children("*", "Label", true, false):
				if String((l as Label).text).strip_edges() != "":
					words = String((l as Label).text).left(24)
					break
		n += 1
		print("PG SMALL %s_%d  %dx%d (looks %dx%d)  %s  %s  %s" % [nm, h, roundi(tr.size.x), roundi(tr.size.y), roundi(gr.size.x), roundi(gr.size.y), c.get_class(), words, String(c.get_path()).right(70)])
	return n

# ONE SHEET A STATE: its pictures at every height side by side (<pre>_<name>_sheet.png), so a pass reads one picture a state
func _sheets(out_dir: String, pre: String, hs: PackedStringArray, only: String) -> void:
	for shot in SHOTS:
		var nm := String(shot[0])
		if only != "" and not nm.contains(only):
			continue
		var imgs: Array = []
		var w := 8
		var hmax := 0
		for h_s in hs:
			var img := Image.load_from_file("%s/%s_%s_%d.png" % [out_dir, pre, nm, int(h_s)])
			if img == null:
				continue
			img.convert(Image.FORMAT_RGBA8)
			imgs.append(img)
			w += img.get_width() + 8
			hmax = maxi(hmax, img.get_height())
		if imgs.is_empty():
			continue
		var sheet := Image.create(w, hmax + 16, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(0.4, 0.42, 0.48))
		var x := 8
		for img in imgs:
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, (img as Image).get_size()), Vector2i(x, 8))
			x += (img as Image).get_width() + 8
		sheet.save_png("%s/%s_%s_sheet.png" % [out_dir, pre, nm])
