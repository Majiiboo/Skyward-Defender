extends Node
# FLOW (2026-11-25, Rudy: "I want animations to be amazing, from screen to screen, from menu to menu").
# Every change of screen goes through here (UIKit.go), so they all move the same way and none is a hard cut.
#
# (w1_motion, 10 Dec 2026; AUDIT-au_motion.md finding 9: "full pages change by fading to dark and back, the same
# forwards and backwards".) NO FADE THROUGH DARK ANY MORE, AND FORWARD AND BACK DIFFER:
#   1. the screen as it stands is kept as ONE still picture on top (a snapshot; nothing visibly changes);
#   2. the next screen is loaded on another thread and swapped in UNDER that picture, and gets three frames to
#      build itself, so any hitch from building a big page happens where nothing is moving and nobody can see it;
#   3. the picture of the old page fades and steps away (T_CLOSE, the exit ease) while the new page fades in and
#      comes the other way (UIKit.enter, T_PAGE, the entrance ease): the two overlap, the screen is never empty.
#      FORWARD (a page opened from Home): the old page leaves to the LEFT, the new one comes from the RIGHT.
#      BACK (to Home): the old page leaves to the RIGHT, and what comes back comes from the LEFT.
# Reduce motion: the same without the steps (the one short fade). Battery saver: the old navy veil (no snapshot to
# read back), on the same tokens. SNAPSHOT = false brings the veil back everywhere.
# A screen that takes longer than T_OPEN to load (the first fight of a session) gets the veil too: the still picture
# fades to it instead of standing there like a page that stopped answering (the review of this pass, see go()).
# Input is swallowed while the screen is being swapped, so a double tap cannot start two changes; once the new page
# is built it takes touches at once, while the old picture is still leaving.
# Without a window (tests, the balance player) the change is immediate.
# Every time and distance is a token of motion.gd; this file writes none of its own.

const MT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node itself through UIKit.mo(): Flow is loaded before it)
const SNAPSHOT := true
const HOME := "res://hub.tscn"   # Home is the root of the menus: going there is Back, everything else is forward
const VEIL := Color(0.027, 0.047, 0.094)

var busy := false
var _layer: CanvasLayer
var _veil: ColorRect
var _shot: TextureRect    # the old page as a still picture
var _fade: Tween          # the veil opening, or the old picture leaving, over a page that can already be used

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 90
	add_child(_layer)
	_veil = ColorRect.new()
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(VEIL, 0.0)
	_veil.visible = false
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(_veil)
	_shot = TextureRect.new()
	_shot.name = "OldPage"
	_shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shot.stretch_mode = TextureRect.STRETCH_SCALE
	_shot.visible = false
	_shot.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(_shot)
	UIKit.surface(_veil, UIKit.SURF_NONE, "page", Vector2(0.5, 0.3))   # the veil is a lit navy, not a flat one (rule 7)
	UIKit.surface_hook(get_tree())   # every card, sheet and dim of every page gets its depth as it is built
	UIKit.press_hook(get_tree())     # ... and every menu button the house press (MOTION-STANDARD.md 2.3, phase 2)

# the screen as it stands, as a texture (null when it cannot be read)
func _snap() -> Texture2D:
	var vp := get_viewport()
	if vp == null:
		return null
	var img := vp.get_texture().get_image()
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)

func go(path: String) -> void:
	if busy:
		return
	var tree := get_tree()
	if DisplayServer.get_name() == "headless":
		tree.change_scene_to_file(path)
		return
	busy = true
	if _fade != null and _fade.is_valid():
		_fade.kill()   # a page left again while the last change was still finishing over it
	var dir := -1 if path == HOME else 1
	Sfx.play("page_back" if dir < 0 else "page_open")   # (named hooks: silent until the sound pass makes them)
	var tex: Texture2D = _snap() if SNAPSHOT and not Perf.lite() else null
	ResourceLoader.load_threaded_request(path)
	if tex != null:
		_veil.visible = false
		_shot.texture = tex
		_shot.position = Vector2.ZERO
		_shot.modulate.a = 1.0
		_shot.mouse_filter = Control.MOUSE_FILTER_STOP
		_shot.visible = true
	else:   # the veil (battery saver, or no picture to be had): it closes over the old screen first
		_shot.visible = false
		_veil.mouse_filter = Control.MOUSE_FILTER_STOP
		_veil.visible = true
		var tw := create_tween()   # (a fade is cheap: the veil fades in battery saver too, it never cuts)
		MT.eased(tw.tween_property(_veil, "color:a", 1.0, MT.T_CLOSE), MT.EXIT)
		await tw.finished
	# (review of w1_motion) A SLOW LOAD GETS THE CURTAIN. The still picture looks like a live page that has stopped
	# answering; the first fight of a session takes over a second to load (1.3 s measured on the PC,
	# tools/dev/rv_w1_motion_wait.gd; longer on a phone). When the next screen is not ready after T_OPEN, the picture
	# fades away (T_CLOSE) to the navy veil that stands behind it, as before this pass: the tap was seen to be taken,
	# and the new screen then opens from the veil. Quick changes (every menu page once read) never get this far.
	var t0 := Time.get_ticks_msec()
	var curtain := false
	var curtain_tw: Tween = null
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		if tex != null and not curtain and Time.get_ticks_msec() - t0 > int(MT.T_OPEN * 1000.0):
			curtain = true
			_veil.color.a = 1.0
			_veil.mouse_filter = Control.MOUSE_FILTER_STOP
			_veil.visible = true
			curtain_tw = UIKit.mo().fade_to(_shot, 0.0, MT.T_CLOSE)   # (the exit ease; null when it was simply set)
		await tree.process_frame
	if curtain:
		if curtain_tw != null and curtain_tw.is_valid():
			curtain_tw.kill()
		_shot_off()
		tex = null   # (from here on it is the veil's change: the page rises in as the veil opens)
	var packed = ResourceLoader.load_threaded_get(path) if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED else null
	UIKit.page_dir = dir if tex != null else 0   # (the new page's UIKit.enter reads it as it is built)
	if packed is PackedScene:
		tree.change_scene_to_packed(packed)
	else:
		tree.change_scene_to_file(path)
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	UIKit.page_dir = 0
	# The new page is there and built: from here on it can be TOUCHED, and it can be left again. The old picture
	# (or the veil) only finishes leaving over it. (Rudy 2026-11-26: "I have to click more than once": a tap in the
	# first third of a second on a new page was swallowed by the veil while it opened; measured with
	# tools/dev/tap_test.gd TAP_MODE=open: lost up to 6 frames after arriving, now only while it is hidden.)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	_fade = create_tween().set_parallel(true)
	UIKit.mo().hold(_fade)
	if tex != null:
		var secs: float = MT.T_REDUCED if UIKit.mo().reduced else MT.T_CLOSE
		MT.eased(_fade.tween_property(_shot, "modulate:a", 0.0, secs), MT.EXIT)
		if not UIKit.mo().reduced:
			MT.eased(_fade.tween_property(_shot, "position:x", -MT.PAGE_SHIFT * float(dir), secs), MT.EXIT)
		_fade.chain().tween_callback(_shot_off)
	else:
		MT.eased(_fade.tween_property(_veil, "color:a", 0.0, MT.T_PAGE), MT.ENTER)
		_fade.chain().tween_callback(func(): _veil.visible = false)

func _shot_off() -> void:
	_shot.visible = false
	_shot.texture = null   # (the picture is let go: a full-screen texture is not kept between changes)
	_shot.position = Vector2.ZERO
