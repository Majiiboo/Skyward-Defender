extends SceneTree
# The two saves of the w2_campaign captures (REVIEW-w2_campaign.md): EARLY = stage 8 to play (planet 1, a star chest
# ready), FAR = stage 40 to play (planet 4's boss, three planets cleared, some chests taken, one ready, bounties).
# Writes tools/dev/save_w2c_early.json and tools/dev/save_w2c_far.json. Reads nothing of the real save.
#   godot --headless --path . --script res://tools/dev/w2c_saves.gd

func _initialize() -> void:
	_write("res://tools/dev/save_w2c_early.json", 8, {"0": 0})
	_write("res://tools/dev/save_w2c_far.json", 40, {"0": 3, "1": 2, "2": 1, "3": 0})
	print("W2C SAVES OK")
	quit()

func _write(path: String, top: int, chests: Dictionary) -> void:
	var pattern := [3, 3, 2, 3, 1, 3, 2, 3, 3, 2]
	var stars := {}
	for s in range(1, top):
		stars[str(s)] = int(pattern[(s * 7 + s / 10) % pattern.size()])
	var seen: Array = []
	var read: Array = []
	for a in StageData.AREAS.size():
		if a * 10 + 1 > top:
			break
		for role in ["scout", "drifter", "spitter", "diver"]:
			seen.append(StageData.family_unit(a, role))
		for mini in [true, false]:
			var bs := a * 10 + (5 if mini else 10)
			if bs < top:
				seen.append(StageData.boss_id(bs, mini))
		for i in Campaign.STORY[a].size():
			if top > a * 10 + int(Campaign.STORY[a][i].at):
				read.append("%d/%d" % [a, i])
	var won: Array = []
	for s in range(6, top, 3):   # every third bounty won (the far save: both marks show)
		won.append(s)
	var d := {"_note": "w2_campaign captures: stage %d to play" % top,
		"coins": 5000, "crystals": 120, "pilot_xp": 900 * top, "stage_unlocked": top, "selected_stage": top,
		"energy": 60, "energy_t": 0, "hints_on": false, "stars": stars, "seen_enemies": seen,
		"campaign": {"seen_upto": top, "chests": chests, "read": read}}
	d["bounties"] = {"done": won}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d, " "))
	f.close()
