extends SceneTree
# Made-up saves for the review pictures of the Modes pages (REVIEW-rv_w1_modes.md): the states the builder did not
# capture. Reads RV_IN (a save json), writes RV_OUT. RV_STATE = "progress": two of today's three mission goals won on
# a 3-day streak, four ranks won, a Boss Rush best of 5 rounds, a Horde best of wave 23, the Weekly Event at 45
# points with one prize unclaimed. RV_STAGE moves the stage; RV_RM=1 turns Reduce motion on. Writes no real save.
func _initialize() -> void:
	var f := FileAccess.open(OS.get_environment("RV_IN"), FileAccess.READ)
	var sv: Dictionary = JSON.parse_string(f.get_as_text())
	if OS.get_environment("RV_STAGE") != "":
		sv["stage_unlocked"] = int(OS.get_environment("RV_STAGE"))
	if OS.get_environment("RV_RM") == "1":
		sv["reduce_motion"] = true
	if OS.get_environment("RV_STATE") == "progress":
		var d := Promotion.day()
		sv["mission"] = {"last": d - 1, "streak": 3, "day": d, "steps": 2}
		sv["promotion"] = 4
		sv["bossrush"] = {"v": BossRush.V, "n": 5, "t": 312.0, "paid": 4, "f": 0}
		sv["horde"] = {"v": Horde.V, "best": 23, "score": 48210, "paid": 20, "kills": 912, "runs": 6}
		sv["event"] = {"week": Events.week(), "points": 45, "claimed": 1}
		sv["event_tokens"] = 45
	var out := FileAccess.open(OS.get_environment("RV_OUT"), FileAccess.WRITE)
	out.store_string(JSON.stringify(sv))
	out.close()
	quit()
