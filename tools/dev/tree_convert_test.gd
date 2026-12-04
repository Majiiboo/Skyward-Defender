extends SceneTree
# THE OLD-SAVE CONVERSION TEST (RESEARCH-TREE-PLAN.md section 7). An old Lab save ("research": {"levels": {project:
# 0..5}, "active": project}) must give EXACTLY the same eight stats once read as tree nodes: not lower, not higher.
# Runs every level of every project, every project running, and TREE_N random mixes (default 20,000). No save is
# written. Run: godot --headless --path . --script res://tools/dev/tree_convert_test.gd   -> TREE CONVERT OK

func _initialize() -> void:
	var n := int(OS.get_environment("TREE_N")) if OS.get_environment("TREE_N").is_valid_int() else 20000
	var bad := 0
	var cases := 0
	# every level of every project, alone, idle and running
	for pid in Research.ORDER:
		for k in range(0, Research.MAX_LEVEL + 1):
			for running in [false, true]:
				var r := {"levels": {pid: k}}
				if running:
					r["active"] = pid
					r["done_at"] = Research.now() + 600
				bad += _one(r)
				cases += 1
	# random mixes
	var rng := RandomNumberGenerator.new()
	rng.seed = 4122026
	for t in n:
		var lv := {}
		for pid in Research.ORDER:
			if rng.randf() < 0.85:
				lv[pid] = rng.randi_range(0, Research.MAX_LEVEL)
		var r := {"levels": lv, "hw": rng.randi_range(0, 2000000000)}
		if rng.randf() < 0.3:
			r["active"] = String(Research.ORDER[rng.randi_range(0, Research.ORDER.size() - 1)])
			r["done_at"] = Research.now() + rng.randi_range(-9999, 99999)
		bad += _one(r)
		cases += 1
	# junk never breaks it
	for junk in [null, 5, "x", [], {"levels": "x"}, {"levels": {"nope": 3, "optics": 99}}, {"levels": {"optics": -4}}]:
		var sv := {"research": junk}
		var b := Research.bonus(sv)
		cases += 1
		if float(b.crit) > Research.amount("optics", 5) + 0.000001 or float(b.crit) < 0.0:
			bad += 1
	print("%d cases, %d differ" % [cases, bad])
	print("TREE CONVERT OK" if bad == 0 else "TREE CONVERT FAILED")
	quit(0 if bad == 0 else 1)

# 0 when the tree gives exactly what the old Lab gave, 1 otherwise (printed)
func _one(r: Dictionary) -> int:
	var sv := {"research": r}
	var want := {}
	var cnt := 0
	var lv: Dictionary = r.get("levels", {})
	for pid in Research.ORDER:
		var l: int = clampi(int(lv.get(pid, 0)), 0, Research.MAX_LEVEL)
		if String(r.get("active", "")) == pid:
			l = mini(l + 1, Research.MAX_LEVEL)   # a running project finishes, free (it was paid for)
		cnt += l
		var st := String(Research.PROJECTS[pid].stat)
		want[st] = float(want.get(st, 0.0)) + Research.amount(String(pid), l)
	var got := Research.bonus(sv)
	var rr := Research.read(sv)
	var ok := (rr.done as Array).size() == cnt and String(rr.active) == "" and int(rr.hw) == maxi(int(r.get("hw", 0)), 0)
	for st in want:
		ok = ok and absf(float(got[st]) - float(want[st])) < 0.000001
	for k in Research.NEW_STATS:
		ok = ok and float(got[k]) == 0.0
	for pid in Research.ORDER:   # the levels the page shows are the old ones
		var l2: int = clampi(int(lv.get(pid, 0)), 0, Research.MAX_LEVEL) + (1 if String(r.get("active", "")) == pid else 0)
		ok = ok and Research.level(rr, String(pid)) == mini(l2, Research.MAX_LEVEL)
	if not ok:
		print("DIFFERS: ", r, " -> ", got)
		return 1
	return 0
