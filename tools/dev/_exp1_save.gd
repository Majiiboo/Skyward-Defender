extends SceneTree
# EXP_SEED=n: write a save holding a fresh Expedition 1 run of that seed (landing done); EXP_RAGE=r:i also marks
# fight i of row r an enraged pack
func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg")
		quit(1)
		return
	var run := Runs.new_run(1, int(OS.get_environment("EXP_SEED")))
	run["lz"] = 1
	run.erase("prize")
	var rg := OS.get_environment("EXP_RAGE")   # "r:i": mark that fight an enraged pack (Expedition 1 rolls none; captures)
	if rg != "":
		run["map"][int(rg.get_slice(":", 0))][int(rg.get_slice(":", 1))]["rage"] = true
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {}, "run": run})
	print("save ok")
	quit()
