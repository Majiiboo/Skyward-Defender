extends Node
# FLOW (2026-11-25, Rudy: "I want animations to be amazing, from screen to screen, from menu to menu").
# Every change of screen goes through here (UIKit.go), so they all move the same way and none is a hard cut:
#   1. a navy veil closes over the old screen (OUT_S) while the next screen is loaded on another thread;
#   2. the screen is swapped while the veil is fully closed, and gets two frames to build itself, so any
#      hitch from building a big page happens where nothing is moving and nobody can see it;
#   3. the veil opens (IN_S) as the new page rises in (UIKit.enter).
# Input is swallowed while it runs, so a double tap cannot start two changes.
# Without a window (tests, the balance player) the change is immediate.

const OUT_S := 0.13
const IN_S := 0.24
const VEIL := Color(0.027, 0.047, 0.094)

var busy := false
var _layer: CanvasLayer
var _veil: ColorRect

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

func go(path: String) -> void:
	if busy:
		return
	var tree := get_tree()
	if DisplayServer.get_name() == "headless":
		tree.change_scene_to_file(path)
		return
	busy = true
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
	var tw2 := create_tween()
	tw2.tween_property(_veil, "color:a", 0.0, IN_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw2.finished
	_veil.visible = false
	busy = false
