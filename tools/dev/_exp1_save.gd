extends SceneTree
# EXP_SEED=n: write a save holding a fresh Expedition 1 run of that seed (landing done)
func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg")
		quit(1)
		return
	var run := Runs.new_run(1, int(OS.get_environment("EXP_SEED")))
	run["lz"] = 1
	run.erase("prize")
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {}, "run": run})
	print("save ok")
	quit()
