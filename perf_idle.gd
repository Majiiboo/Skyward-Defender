extends Node
# PerfIdle (autoload, store build 2026-11-28: Rudy's phone ran hot). The game redraws the whole screen every
# frame whether or not anything is touched. This node watches for touches; after REST_AFTER seconds without
# one it asks Perf to rest (the frame cap drops to Perf.REST_FPS, 30), and the first touch after that puts
# the full rate back at once. It never rests while a fight is being played, nor while a fight preview (the
# Try window, drawn in a SubViewport) is on screen.
#
# It changes no rule and no picture: only how many times a second the same pictures are drawn while the
# player is not touching the phone. REST_AFTER is the one dial.

const REST_AFTER := 4.0

var _still := 0.0
var _meter_t := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(_event: InputEvent) -> void:
	_still = 0.0
	if Perf.resting:
		Perf.set_resting(false)

func _process(delta: float) -> void:
	_meter_t -= delta
	if _meter_t <= 0.0:
		_meter_t = 1.0
		if DevTools.on:   # the on-phone frame log (motion_meter.gd), dev mode only
			MotionMeter.ensure(self)
	if Perf.resting:
		if not may_rest():   # (a fight began without a touch: Auto next stage)
			_still = 0.0
			Perf.set_resting(false)
		return
	_still += minf(delta, 0.25)
	if _still < REST_AFTER:
		return
	if may_rest():
		Perf.set_resting(true)
	else:
		_still = REST_AFTER - 1.0   # look again in a second

func may_rest() -> bool:
	var tree := get_tree()
	var sc := tree.current_scene
	if sc == null:
		return false
	if String(sc.scene_file_path).ends_with("battle.tscn"):
		# a fight rests only while it stands still: the pause menu or an end screen left open
		return bool(sc.get("paused")) or bool(sc.get("game_over")) or bool(sc.get("stage_cleared")) or bool(sc.get("picking"))   # (a card pick left open stands still too)
	# a long motion still playing (a pod opening, an unlock moment, a page or sheet moving): keep it smooth.
	# Such nodes join the group "motion" and leave it (or are freed) when they are done (2026-12-02).
	if tree.get_node_count_in_group("motion") > 0:
		return false
	# a fight preview running inside a page (FightPreview): keep it smooth
	return tree.root.find_children("*", "SubViewport", true, false).is_empty()
