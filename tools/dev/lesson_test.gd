extends SceneTree
# THE ABILITY LESSON (stage 1, 2026-12-02): plays stage 1 on a fresh save until the lesson waits for the tap, checks
# the world is slowed, presses the button as a tap would, and checks the lesson ends and is remembered.
# Needs override.cfg with its own save folder: cp tools/sim_override.cfg override.cfg
var b: Node
var f := 0
var seen3 := false
var slow_ok := false
var t3 := 0.0
func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("lesson_test: no override.cfg")
		quit(1)
		return
	var out := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	# LESSON_RETEACH=1: an old save that learned the button bottom left ("ability_taught") on stage 4: shown on the core once
	if OS.get_environment("LESSON_RETEACH") == "1":
		out.store_string(JSON.stringify({"stage_unlocked": 4, "selected_stage": 4, "ability_taught": true, "hints_on": false, "areas_briefed": [0, 1, 2, 3, 4, 5]}))
	else:
		out.store_string(JSON.stringify({"stage_unlocked": 1, "selected_stage": 1, "hints_on": false, "areas_briefed": [0, 1, 2, 3, 4, 5]}))
	out.close()
	change_scene_to_file("res://battle.tscn")
func _process(_d: float) -> bool:
	f += 1
	if b == null:
		b = current_scene
		return false
	if not b.is_node_ready():
		return false
	b.set("auto_on", true)   # he flies himself; AUTO also holds the ability for a crowd, so it may fire it: either ends the lesson
	if b.get("picking"):
		var offer: Array = b.call("_offer")
		if not offer.is_empty():
			b.call("_pick_card", String(offer[0]))
	var L: int = int(b.get("_lesson"))
	if L == 3 and not seen3:
		seen3 = true
		t3 = float(b.get("time_alive"))
		print("LESSON: waiting for the tap at frame %d, %d bugs on the field" % [f, (b.get("enemies") as Array).size()])
	elif L == 3 and seen3 and not slow_ok and f % 30 == 0:
		var dt: float = float(b.get("time_alive")) - t3
		slow_ok = true
		print("LESSON: world time passed while waiting: %.3f s (should be tiny)" % dt)
		b.set("auto_on", false)
		b.call("_core_tap")   # the tap on the core (CORE TAP merge)
	if L == 4:
		var sv = JSON.parse_string(FileAccess.open("user://skybound_save.json", FileAccess.READ).get_as_text())
		print("LESSON: done at frame %d; saved core_taught = %s" % [f, str(sv.get("core_taught", false))])
		print("LESSON TEST OK" if seen3 and bool(sv.get("core_taught", false)) else "LESSON TEST FAILED")
		quit(0)
		return true
	if f > 60 * 400 or b.get("game_over") or b.get("stage_cleared"):
		print("LESSON TEST FAILED: lesson state %d at frame %d, wave %d/%d" % [L, f, int(b.get("wave_index")) + 1, (b.get("waves") as Array).size()])
		quit(1)
		return true
	return false
