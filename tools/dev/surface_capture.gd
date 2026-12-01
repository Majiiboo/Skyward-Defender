extends SceneTree
# Pictures and numbers for the SURFACES pass (REVIEW-surfaces.md): opens a page, shows one of the kit's
# pop-ups over it, or measures what the page costs to draw.
# Needs its own save folder and a real window (override.cfg, as tools/dev/capture.gd):
#   SURF_SCENE=res://hub.tscn SURF=confirm CAP_SAVE=tools/dev/save_rich.json \
#     godot --path . --script res://tools/dev/surface_capture.gd --write-movie out/x.png --fixed-fps 30 --quit-after 60
# SURF = sheet | confirm | toast | moment | whatsnew | none
# Home may open with an unlock moment of its own: it is sent away, unless SURF_KEEP=1 (then it IS the picture).
# SURF_PROBE=1: no picture; after 90 frames it measures 240 and prints the draw calls and the frame time
#   (put window/vsync/vsync_mode=0 in override.cfg, run WITHOUT --write-movie).
# SURF_ACCENT = a colour as html ("ffc845") for the sheet / moment accent.

var _frames := 0
var _calls := 0.0
var _prims := 0.0
var _t0 := 0
var _n := 0

func _initialize() -> void:
	var sv := OS.get_environment("CAP_SAVE")
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("surface_capture.gd: no override.cfg with a custom user dir")
		quit(1)
		return
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(f.get_as_text())
			out.close()
	for pair in OS.get_environment("CAP_META").split(",", false):
		root.set_meta(pair.get_slice("=", 0), int(pair.get_slice("=", 1)))
	var scene := OS.get_environment("SURF_SCENE")
	change_scene_to_file(scene if scene != "" else "res://hub.tscn")

func _accent() -> Color:
	var a := OS.get_environment("SURF_ACCENT")
	return Color.html(a) if a != "" else UIKit.RARITY["epic"]

func _process(_delta: float) -> bool:
	if current_scene == null:
		return false
	_frames += 1
	var host := current_scene as Control
	if _frames < 50 and host != null and OS.get_environment("SURF_KEEP") == "":   # Home may open with an unlock moment: away with it
		for c in host.get_children():
			if c.name.begins_with("Moment") and OS.get_environment("SURF") != "moment":
				c.free()
	if _frames == 12 and host != null:
		match OS.get_environment("SURF"):
			"sheet":
				UIKit.sheet(host, {"title": "Supply pods", "kicker": "Commander", "sub": "Stage 45  ·  Eye of Ion",
					"pic": UIKit.ic("ic_crystal", "ui_crystal"), "pic_px": 96, "pic_col": _accent(),
					"lines": ["One free pod a day.", "Keycards open the better ones."],
					"chips": [[UIKit.ic("ic_coin", "ui_coin"), "1,240"], [UIKit.ic("ic_crystal", "ui_crystal"), "36"]],
					"rows": [[UIKit.ic("ic_coin", "ui_coin"), "Coins", "x2"], [UIKit.ic("ic_crystal", "ui_crystal"), "Crystals", "12"]],
					"main": ["OPEN", func(): pass], "second": ["All pods", func(): pass]})
			"confirm":
				UIKit.confirm(host, "Reset the Star Chart?", "Every point comes back. It costs 50 crystals.", "RESET")
			"toast":
				UIKit.toast(host, "+1,240 coins", UIKit.ic("ic_coin", "ui_coin"), UIKit.GOLD, 30.0)
			"whatsnew":
				WhatsNew.show(host)
			"moment":
				Moment.show(host, {"title": "Research Lab", "text": "One project at a time. It keeps running while the game is closed.",
					"tex": UIKit.ic("ic_crystal", "ui_crystal"), "col": _accent(), "say": true, "go": func(): pass})
	if OS.get_environment("SURF_PROBE") == "1":
		Engine.max_fps = 0   # Home sets a frame cap (Perf): measured without it
		if _frames == 90:
			_t0 = Time.get_ticks_usec()
		elif _frames > 90 and _frames <= 330:
			_calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			_prims += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			_n += 1
		if _frames == 330:
			var ms := float(Time.get_ticks_usec() - _t0) / 1000.0 / 240.0
			print("SURF_PROBE %s %s: %.0f draw calls, %.0f primitives, %.2f ms a frame (%.0f fps uncapped)" % [OS.get_environment("SURF_SCENE"), OS.get_environment("SURF"), _calls / _n, _prims / _n, ms, 1000.0 / ms])
			quit()
	return false
