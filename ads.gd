class_name Ads
extends RefCounted
# REWARDED ADS, the one door (Rudy 2026-11-27: "ads, but not ads that hinder the game, just ads to give
# you extra"). An ad is ALWAYS the player's own choice and always pays something on top: a card
# refresh after the free one, both mends at a Healing station, a card taken twice. Nothing in the game
# ever waits behind one.
#   Ads.ready()                   can an ad be offered now? (false = every ad button is simply not built)
#   Ads.show(host, n, on_done)    plays n ads back to back, then calls on_done (only when ALL were watched)
# NO AD NETWORK IS WIRED IN YET (it needs Rudy's ad account and his OK for the plugin). Until then LIVE is
# false and a store build shows no ad buttons at all. With DEV MODE on (Settings) a short STAND-IN plays
# in an ad's place, so every one of these offers can be seen and tried.
# WHEN THE NETWORK COMES: set LIVE, and in show() hand the n watches to the plugin where the stand-in is.

static var LIVE := false
const STAND_IN_S := 1.4   # how long the stand-in "ad" lasts, each

static func ready() -> bool:
	return LIVE or DevTools.on

static func show(host: Node, n: int, on_done: Callable) -> void:
	if not ready() or host == null or not host.is_inside_tree():
		return
	n = maxi(n, 1)
	var layer := CanvasLayer.new()
	layer.layer = 90
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.94)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(dim)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	var head := UIKit.title("AD", 30, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var sub := UIKit.label("", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(head)
	v.add_child(sub)
	dim.add_child(v)
	layer.name = "AdStandIn"
	host.add_child(layer)
	layer.set_meta("left", n)
	_step(layer, sub, n, on_done)

# One stand-in ad, then the next; none left: the layer goes and on_done is paid. It waits on a tween BOUND TO THE
# LAYER (nothing runs once the layer is gone, the fight's pause and speed do not touch it) and calls itself again
# by name. (2026-12-02 sweep: it was a lambda calling itself through a local; a lambda copies a local when it is
# made, so the timer ran the empty placeholder, the "AD 1 of 1" screen never left and the reward never came.)
static func _step(layer: CanvasLayer, sub: Label, n: int, on_done: Callable) -> void:
	if not is_instance_valid(layer) or not layer.is_inside_tree():
		return
	var left: int = int(layer.get_meta("left", 0))
	if left <= 0:
		layer.queue_free()
		if on_done.is_valid():
			on_done.call()
		return
	sub.text = "A stand-in: no ad network yet  ·  %d of %d" % [n - left + 1, n]
	layer.set_meta("left", left - 1)
	var tw := layer.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_interval(STAND_IN_S)
	tw.tween_callback(_step.bind(layer, sub, n, on_done))
