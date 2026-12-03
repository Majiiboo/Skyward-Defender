extends Node
# FLOW (2026-11-25, Rudy: "I want animations to be amazing, from screen to screen, from menu to menu").
# Every change of screen goes through here (UIKit.go), so they all move the same way and none is a hard cut:
#   1. a navy veil closes over the old screen (OUT_S) while the next screen is loaded on another thread;
#   2. the screen is swapped while the veil is fully closed, and gets two frames to build itself, so any
#      hitch from building a big page happens where nothing is moving and nobody can see it;
#   3. the veil opens (IN_S) as the new page rises in (UIKit.enter).
# Input is swallowed while the veil closes and while it is shut, so a double tap cannot start two changes;
# once the new page is built it takes touches at once, while the veil is still opening.
# Without a window (tests, the balance player) the change is immediate.

const OUT_S := 0.13
const IN_S := 0.24
const VEIL := Color(0.027, 0.047, 0.094)

var busy := false
var _layer: CanvasLayer
var _veil: ColorRect
var _fade: Tween          # the veil opening over a page that can already be used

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
	UIKit.surface(_veil, UIKit.SURF_NONE, "page", Vector2(0.5, 0.3))   # the veil is a lit navy, not a flat one (rule 7)
	UIKit.surface_hook(get_tree())   # every card, sheet and dim of every page gets its depth as it is built
	UIKit.press_hook(get_tree())     # ... and every menu button the house press (MOTION-STANDARD.md 2.3, phase 2)

func go(path: String) -> void:
	if busy:
		return
	var tree := get_tree()
	if DisplayServer.get_name() == "headless":
		tree.change_scene_to_file(path)
		return
	busy = true
	if _fade != null and _fade.is_valid():
		_fade.kill()   # a page left again while the veil was still opening over it
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.visible = true
	ResourceLoader.load_threaded_request(path)
	var tw := create_tween()
	tw.tween_property(_veil, "color:a", 1.0, OUT_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tw.finished
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
	var packed = ResourceLoader.load_threaded_get(path) if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED else null
	if packed is PackedScene:
		tree.change_scene_to_packed(packed)
	else:
		tree.change_scene_to_file(path)
	await tree.process_frame
	await tree.process_frame
	await tree.process_frame
	# The new page is there and built: from here on it can be TOUCHED, and it can be left again. The veil
	# only finishes fading over it. (Rudy 2026-11-26: "I have to click more than once": a tap in the first
	# third of a second on a new page was swallowed by the veil while it opened; measured with
	# tools/dev/tap_test.gd TAP_MODE=open: lost up to 6 frames after arriving, now only while it is hidden.)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	_fade = create_tween()
	_fade.tween_property(_veil, "color:a", 0.0, IN_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fade.tween_callback(func(): _veil.visible = false)
