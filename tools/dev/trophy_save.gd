extends SceneTree
# Writes tools/dev/save_trophy.json: the rich test save with a veteran's numbers and a Trophy Wall block, so the
# wall's captures show every state (earned at each tier, a new tier, not earned, a found and an unfound secret,
# beaten and unbeaten bosses). TS_NEW=1 leaves one tier "not looked at yet" (the glow and the NEW chip).
#   godot --headless --path . --script res://tools/dev/trophy_save.gd
func _initialize() -> void:
	var f := FileAccess.open("res://tools/dev/save_rich.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	d["hints_on"] = false
	d["sound_on"] = false
	d["music_on"] = false
	d["stage_unlocked"] = 34
	d["elite_unlocked"] = 7
	d["pilot_xp"] = 60000
	var s: Dictionary = d.get("stats", {})
	s["kills"] = 41250.0
	s["kills_diver"] = 730.0
	s["bosses"] = 6.0
	s["perfect"] = 12.0
	s["cards"] = 640.0
	s["gems"] = 5200.0
	s["seconds"] = 3600.0 * 11.4
	d["stats"] = s
	var stars := {}
	for i in range(1, 34):
		stars[str(i)] = 3 if i % 3 != 0 else 2
	d["stars"] = stars
	d["horde"] = {"v": Horde.V, "best": 22, "score": 900, "paid": 0}
	d["bossrush"] = {"v": BossRush.V, "n": 9, "t": 300.0, "paid": 0}
	d["runs_won"] = {"e1": 2, "e2": 1, "e3": 1}
	d["boss_trophies"] = [5, 10, 15, 20, 25, 30]
	var today := Progress.today()
	d[Trophies.KEY] = {"seen": {"_open": 1}, "dates": {"t_hunter": [0, today - 12, today - 1], "t_veteran": [0, today - 3]},
		"spot": "t_hunter", "heroes": ["rook", "frost", "sparks", "nyx"], "themes": ["fortress"], "evos": ["storm_volley", "railstorm"],
		"far": 33, "under": 1, "sec": {"closecall": today - 5, "barehands": today}}
	Trophies.sync(d)
	var tw := Trophies.block(d)
	var st := Trophies.states(d)
	for id in st:
		tw.seen[id] = int(st[id].tier)
	if OS.get_environment("TS_NEW") == "1":
		tw.seen["t_divers"] = 1
		tw.seen["barehands"] = 0
	d[Trophies.KEY] = tw
	var o := FileAccess.open("res://tools/dev/save_trophy.json", FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()
	for id in st:
		print("%-12s %8.1f tier %d" % [id, float(st[id].value), int(st[id].tier)])
	print("wall ", Trophies.percent(d))
	quit()
