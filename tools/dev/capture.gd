extends SceneTree
# Screen capture of a menu scene with a made-up save (headless check of a page's layout).
# Uses the sim save folder, so the real save is never touched:
#   cp tools/sim_override.cfg override.cfg; printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
#   CAP_SCENE=res://gear.tscn CAP_PAGE=3 CAP_WS=1 CAP_SAVE=tools/dev/save_rich.json \
#     godot --path . --script res://tools/dev/capture.gd --write-movie out/gear.png --quit-after 40
#   rm override.cfg
# Env: CAP_SCENE (scene to open), CAP_PAGE (Gear tab: 0 Hero, 1 Base, 2 Drone, 3 Forge), CAP_WS (Workshop sub-tab),
# CAP_SAVE (json file copied over the sim save; none = keep what is there), CAP_AUTOPICK=1
# (battle: take the first card at every pick so a --write-movie run plays on).

func _initialize() -> void:
	var sv := OS.get_environment("CAP_SAVE")
	# never write a test save over the real one: without override.cfg (the separate save
	# folder) the capture stops here
	if sv != "" and not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("capture.gd: no override.cfg with a custom user dir, CAP_SAVE refused")
		quit(1)
		return
	if sv != "":
		var f := FileAccess.open(sv, FileAccess.READ)
		if f:
			var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
			out.store_string(f.get_as_text())
			out.close()
			print("save written from ", sv, " to ", ProjectSettings.globalize_path("user://skybound_save.json"))
	var page := OS.get_environment("CAP_PAGE")
	if page != "":
		root.set_meta("gear_page", int(page))
	var ws := OS.get_environment("CAP_WS")
	if ws != "":
		root.set_meta("gear_ws_tab", int(ws))
	# CAP_META="store_tab=1,quests_tab=2": any root metas a page reads on open
	for pair in OS.get_environment("CAP_META").split(",", false):
		var mv := pair.get_slice("=", 1)   # a number, or a name ("supply_kind=Parts")
		root.set_meta(pair.get_slice("=", 0), int(mv) if mv.is_valid_int() else mv)
	# CAP_FAIR=1: show the "≈ $" real-money lines although nothing is sold yet (Fair.preview); CAP_LOCALE=nl_BE: test a
	# phone locale (the Belgium rule, Fair.locale_override)
	if OS.get_environment("CAP_FAIR") == "1":
		Fair.preview = true
	if OS.get_environment("CAP_LOCALE") != "":
		Fair.locale_override = OS.get_environment("CAP_LOCALE")
	var scene := OS.get_environment("CAP_SCENE")
	change_scene_to_file(scene if scene != "" else "res://gear.tscn")
	# CAP_CALL="method|arg|arg": call that on the scene once it has settled (opens a pop-up)
	var call := OS.get_environment("CAP_CALL")
	if call != "":
		_pending = call.split("|")

func _scroll(n: Node, px: int) -> void:
	if n is KineticScroll and not (n as KineticScroll).horizontal:
		(n as KineticScroll).scroll_to(float(px), false)
	for c in n.get_children():
		_scroll(c, px)

var _pending := PackedStringArray()
var _frames := 0

# CAP_DRAG="start,dy,frames,let": at frame `start` a finger goes down on the handle of the top sheet
# (sheet_drag.gd), moves `dy` px down over `frames` frames, then lifts when let=1 (it stays down when 0).
# Real input through the window, so it runs the same path as a phone. With --write-movie every frame is a picture.
var _drag_from := Vector2.ZERO
func _drag_step() -> void:
	var spec := OS.get_environment("CAP_DRAG").split(",")
	if spec.size() < 4:
		return
	var start: int = int(spec[0])
	var dy: float = float(spec[1])
	var n: int = maxi(int(spec[2]), 1)
	var f: int = _frames - start
	if f < 0 or f > n:
		return
	if f == 0:
		var best: Control = null
		var walk: Array = [root]
		while not walk.is_empty():
			var nd: Node = walk.pop_back()
			if nd is Control and nd.has_meta("sheet_drag"):
				best = nd.get_meta("panel", null) as Control
			for c in nd.get_children():
				walk.append(c)
		if best == null:
			print("CAP_DRAG: no sheet open")
			return
		_drag_from = Vector2(best.get_global_rect().get_center().x, best.global_position.y + 10.0)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = _drag_from
		e.global_position = _drag_from
		root.push_input(e)
		return
	var m := InputEventMouseMotion.new()
	m.button_mask = MOUSE_BUTTON_MASK_LEFT
	m.position = _drag_from + Vector2(0, dy * float(f) / float(n))
	m.global_position = m.position
	root.push_input(m)
	if f == n and spec[3] == "1":
		var u := InputEventMouseButton.new()
		u.button_index = MOUSE_BUTTON_LEFT
		u.pressed = false
		u.position = m.position
		u.global_position = m.position
		root.push_input(u)

func _process(_delta: float) -> bool:
	# CAP_AUTOPICK=1: in a battle, take the first power card whenever the pick opens, so a
	# movie of a run plays on by itself (dev168)
	if OS.get_environment("CAP_AUTOPICK") == "1" and current_scene != null and current_scene.get("_supply_open") == true:
		current_scene._supply_pick(0)   # a supply drop: take the first offer
		return false
	if OS.get_environment("CAP_AUTOPICK") == "1" and current_scene != null and current_scene.get("picking") == true:
		var offer: Array = current_scene._offer()
		if not offer.is_empty():
			current_scene._pick_card(offer[0])
	if current_scene == null:
		return false
	_frames += 1
	# CAP_SET="_supply_tab=2,_x=1": int variables set on the scene before CAP_CALL runs
	# (pair it with CAP_CALL=_fill to open a sub-tab that has no root meta)
	if _frames == 9:
		for pair in OS.get_environment("CAP_SET").split(",", false):
			current_scene.set(pair.get_slice("=", 0), int(pair.get_slice("=", 1)))
	# CAP_SCROLL=600: scroll every list on the page down by that much (to see below the fold)
	if _frames == 30 and OS.get_environment("CAP_SCROLL") != "":
		_scroll(current_scene, int(OS.get_environment("CAP_SCROLL")))
	_drag_step()
	if _pending.is_empty():
		return false
	# CAP_AT=40: the frame CAP_CALL runs at (default 10). CAP_ON=gear.gd: call it on the first node whose script is
	# that file instead of on the scene (a page shown INSIDE Home with the bottom bar: CAP_SCENE=res://hub.tscn
	# CAP_META="hub_tab=NavGear" CAP_ON=gear.gd CAP_AT=40)
	var at_s := OS.get_environment("CAP_AT")
	if _frames == (int(at_s) if at_s != "" else 10):
		var args: Array = []
		for i in range(1, _pending.size()):
			args.append(_pending[i])
		var on: Node = current_scene
		var on_s := OS.get_environment("CAP_ON")
		if on_s != "":
			on = _by_script(root, on_s)
		if on == null:
			print("capture.gd: CAP_ON found no node with script ", on_s)
		else:
			on.callv(_pending[0], args)
		_pending = PackedStringArray()
	return false

func _by_script(n: Node, file: String) -> Node:
	var s: Script = n.get_script()
	if s != null and s.resource_path.get_file() == file:
		return n
	for c in n.get_children():
		var got := _by_script(c, file)
		if got != null:
			return got
	return null
