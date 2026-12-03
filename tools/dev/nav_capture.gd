extends SceneTree
# THE BOTTOM BAR in pictures (nav_dock.gd, the floating crystal): every tab open, then six frames of the
# socket gliding from Store to Quests. Uses the sim save folder, never the real save:
#   cp tools/sim_override.cfg override.cfg   (and a 480 x 960 window, see tools/dev/capture.gd)
#   NAV_OUT=C:/.../captures_review godot --path . --script res://tools/dev/nav_capture.gd --fixed-fps 60
#   rm override.cfg
# Env: NAV_OUT (folder, a Windows-style path), NAV_SAVE (save json, default tools/dev/save_rich.json),
#      SAFE_TEST_BOT=24 (pretend a phone gesture bar).

const STEPS := [["NavGear", "heroes"], ["NavModes", "modes"], ["NavQuests", "quests"], ["NavStore", "store"]]
const SLIDE_AT := [0.04, 0.22, 0.42, 0.62, 0.82]   # slide_p values to catch (the sixth frame is at rest)

var _out := ""
var _hub: Node
var _f := 0
var _step := -1
var _wait := 0
var _slide := false
var _slide_i := 0
var _slide_rest := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("nav_capture.gd: no override.cfg with a custom user dir, refused")
		quit(1)
		return
	_out = OS.get_environment("NAV_OUT")
	if _out == "":
		_out = ProjectSettings.globalize_path("res://captures_review")
	DirAccess.make_dir_recursive_absolute(_out)
	var sv := OS.get_environment("NAV_SAVE")
	if sv == "":
		sv = "res://tools/dev/save_rich.json"
	var f := FileAccess.open(sv, FileAccess.READ)
	if f:
		var o := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
		o.store_string(f.get_as_text())
		o.close()
	change_scene_to_file("res://hub.tscn")

# pop-ups that would cover the bar (the gift hero's moment, the commander's comms cards, first-time tours)
func _clear_popups() -> void:
	for pat in ["Moment", "Hint", "Tour_*", "WhatsNew*"]:
		for n in current_scene.find_children(pat, "", true, false):
			n.queue_free()

func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(_out.path_join("navfinal_%s.png" % name))
	# the bar alone, twice as big (to judge the edges)
	var h := 170 * img.get_height() / 960
	var bar := img.get_region(Rect2i(0, img.get_height() - h, img.get_width(), h))
	bar.resize(bar.get_width() * 2, bar.get_height() * 2, Image.INTERPOLATE_NEAREST)
	DirAccess.make_dir_recursive_absolute(_out.path_join("navfinal_bars"))
	bar.save_png(_out.path_join("navfinal_bars/%s.png" % name))
	print("saved ", name)

func _tap(tab: String) -> void:
	var path: String = _hub.NAV_PATHS.get(tab, "")
	_hub._on_nav_tap(tab, path)

func _process(_d: float) -> bool:
	if current_scene == null:
		return false
	_hub = current_scene
	_f += 1
	if _f % 5 == 0 and not _slide:
		_clear_popups()
	if _f == 150:
		_shot("home")
		_step = 0
		_tap(STEPS[0][0])
		_wait = 110
		return false
	if _step >= 0 and _step < STEPS.size():
		_wait -= 1
		if _wait == 0:
			_shot(STEPS[_step][1])
			_step += 1
			if _step < STEPS.size():
				_tap(STEPS[_step][0])
				_wait = 110
			else:   # Store is open: glide to Quests
				_tap("NavQuests")
				_slide = true
		return false
	if _slide:
		var dock: Node = _hub.get("_nav_dock")
		var p: float = dock.get("slide_p")
		var waiting: int = dock.get("_slide_wait")
		if _slide_i < SLIDE_AT.size() and waiting == 0 and p >= SLIDE_AT[_slide_i] and p < 1.0:
			_shot("slide_%d" % (_slide_i + 1))
			_slide_i += 1
		elif p >= 1.0 and waiting == 0 and _slide_i > 0:
			_slide_rest += 1
			if _slide_rest == 20:
				_shot("slide_6")
				_slide = false
				_wait = 5
		return false
	if _step >= STEPS.size() and not _slide:
		_wait -= 1
		if _wait <= 0:
			quit(0)
			return true
	return false
