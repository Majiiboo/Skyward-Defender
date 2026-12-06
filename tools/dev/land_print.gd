extends SceneTree
# A FINGERPRINT of the landed map's layout (exp_land.gd) and of the page's trails and filler (run_map.gd _ld_cached),
# so a change to the code can be checked to leave a kit's look EXACTLY as it was (REVIEW-landed-any-expedition.md).
#   cp tools/sim_override.cfg override.cfg (own save folder), then
#   LP_EXP=1 LP_N=60 godot --headless --path . --script res://tools/dev/land_print.gd
# Prints one hash per seed and one for all, then the page's hash for seed 777 (the smoke's page run).
func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("land_print.gd: no override.cfg with its own save folder: refused")
		quit(1)
		return
	var ex := int(OS.get_environment("LP_EXP")) if OS.get_environment("LP_EXP") != "" else 1
	var n := int(OS.get_environment("LP_N")) if OS.get_environment("LP_N") != "" else 60
	var all := ""
	for sd in range(1, n + 1):
		var l := ExpLand.for_run(Runs.new_run(ex, sd * 4271 + 9))
		if l == null:
			print("exp %d: no landed map" % ex)
			quit()
			return
		var s := ExpLand.print_of(l)
		all += s
		if sd <= 5:
			print("seed %d: %d" % [sd, hash(s)])
	print("exp %d, %d seeds: %d" % [ex, n, hash(all)])
	var run := Runs.new_run(ex, 777)
	run["lz"] = 1
	Progress.write({"stage_unlocked": 61, "hints_on": false, "tips": ["works", "rest", "card", "supply"], "exped": {}, "run": run})
	var rm: Control = (load("res://run_map.tscn") as PackedScene).instantiate()
	root.add_child(rm)
	for i in 3:
		await process_frame
	if rm.get("_ld") == null:
		print("page: no landed map")
	else:
		var cache: Dictionary = rm.call("_ld_cached")
		var ps := ""
		for w in cache.ways:
			ps += "%d:%d:%d %s %s|" % [int(w[0]), int(w[1]), int(w[2]), str(w[3]), String(w[6])]
		for f in cache.fill:
			ps += "%s %s %s|" % [str(f[0]), str(f[2]), str(f[3])]
		print("page (seed 777, width %.0f): %d" % [rm.call("_ld_w0"), hash(ps)])
	rm.queue_free()
	quit()
