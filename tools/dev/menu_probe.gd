extends SceneTree
# MENU PROBE (2026-12-01, Rudy on dev408: "the menus were very janky and stuttery").
# Opens Home in a real window, then goes through every bottom tab and every full page the way a player does,
# and records how long each frame took while it moves. Prints, per change: the worst frame, frames over 25 ms
# (a visible hitch at 60 a second) and how long building the page itself took.
# Needs a window and an override.cfg with its own save folder:
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_sim_menu"\n\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\n' > override.cfg
#   godot --path . --script res://tools/dev/menu_probe.gd
# Env: MP_SAVE (a save json to start from, default tools/dev/save_rich.json), MP_ROUNDS (default 2: the
# second round shows the cost once pictures are cached).

const TABS := ["NavGear", "NavStore", "NavModes", "NavQuests", "NavBattle"]
const PAGES := ["res://stage_map.tscn", "res://settings.tscn", "res://research_page.tscn", "res://season_page.tscn"]
const WATCH := 75   # frames watched after each change

var _hub: Node = null
var _log: Array = []      # [label, worst ms, hitches, build ms]
var _frames: Array = []
var _last := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("menu_probe.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	var sv := OS.get_environment("MP_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			d["hints_on"] = false
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()
	_run.call_deferred()

func _touch() -> void:
	var pi := root.get_node_or_null("PerfIdle")
	if pi != null:
		pi.call("_input", InputEventMouseMotion.new())

func _tick() -> void:
	_touch()
	var now := Time.get_ticks_usec()
	_frames.append(float(now - _last) / 1000.0)
	_last = now

func _watch(label: String, build_ms: float) -> void:
	_frames.clear()
	_last = Time.get_ticks_usec()
	for i in WATCH:
		await process_frame
		_tick()
	var worst := 0.0
	var hitches := 0
	for ms in _frames:
		worst = maxf(worst, ms)
		if ms > 25.0:
			hitches += 1
	_log.append([label, worst, hitches, build_ms])
	var slow := []
	for i in _frames.size():
		if _frames[i] > 25.0:
			slow.append("f%d:%d" % [i, int(_frames[i])])
	print("%-30s worst %6.1f  >25ms: %2d  %s  %s" % [label, worst, hitches, ("" if build_ms < 0 else "build %.1f" % build_ms), " ".join(slow)])

func _home() -> void:
	change_scene_to_file("res://hub.tscn")
	for i in 90:
		await process_frame
	_hub = current_scene
	# close anything Home opened on arrival (What's New, gifts)
	for i in 3:
		if _hub.has_method("_hide_panels"):
			_hub.call("_hide_panels")
		await process_frame

func _run() -> void:
	if OS.get_environment("MP_ALONE") == "1":
		await _alone()
		return
	await _home()
	var rounds := int(OS.get_environment("MP_ROUNDS")) if OS.get_environment("MP_ROUNDS") != "" else 2
	await _watch("Home, standing still", -1)
	for r in rounds:
		print("--- round %d: bottom tabs" % (r + 1))
		for tab in TABS:
			var path: String = _hub.get("NAV_PATHS").get(tab, "")
			_hub.call("_on_nav_tap", tab, path)
			await _watch("tab %s" % tab, -1)
		print("--- round %d: full pages (through Flow)" % (r + 1))
		for p in PAGES:
			var t0 := Time.get_ticks_usec()
			var flow := root.get_node("Flow")
			flow.call("go", p)
			await _watch("open %s" % p.get_file(), float(Time.get_ticks_usec() - t0) / 1000.0)
			flow.call("go", "res://hub.tscn")
			await _watch("back to Home", -1)
			_hub = current_scene
			for i in 3:
				_hub.call("_hide_panels")
				await process_frame
	# what building each tab page costs on its own
	print("--- building each tab page alone (load + instantiate + first frame)")
	for tab in ["NavGear", "NavStore", "NavModes", "NavQuests"]:
		var path: String = _hub.get("NAV_PATHS")[tab]
		var t0 := Time.get_ticks_usec()
		var v: Node = load(path).instantiate()
		var t1 := Time.get_ticks_usec()
		root.add_child(v)
		var t2 := Time.get_ticks_usec()
		await process_frame
		var t3 := Time.get_ticks_usec()
		print("%-14s instantiate %6.1f   _ready %6.1f   first frame %6.1f ms" % [tab, (t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0])
		v.queue_free()
		await process_frame
	print("MENU PROBE DONE")
	quit(0)

# MP_ALONE=1: only the first-ever build of the Heroes page, split into its parts (pictures vs drawing)
func _alone() -> void:
	await _home()
	var t0 := Time.get_ticks_usec()
	var v: Node = load("res://gear.tscn").instantiate()
	var t1 := Time.get_ticks_usec()
	root.add_child(v)
	var t2 := Time.get_ticks_usec()
	await process_frame
	var t3 := Time.get_ticks_usec()
	await process_frame
	var t4 := Time.get_ticks_usec()
	print("FIRST Heroes: instantiate %.1f  _ready %.1f  frame1 %.1f  frame2 %.1f ms" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0, (t4 - t3) / 1000.0])
	quit(0)
