extends SceneTree
# Scratch: the damage a weapon really deals per second on the Try window's firing range (no cards, no
# evolutions, no drone): RD_CASES="orbit:main,frost:main"  RD_WLV=20  RD_SECS=60
#   one  = one target that never dies (single-target damage)
#   five = the five targets, none ever dies (a crowd: piercing, blasts and fans count)
#   kill = the range as it is (targets of 3x a scout's health that come back): damage that is not overkill, and kills
const DT := 1.0 / 30.0
var cases: Array = []
var b: Node = null
var host: Control = null
var cur := {}
var t := 0.0
var d0 := 0.0
var kills0 := 0
var secs := 60.0
var wl := 20
var out: Dictionary = {}
var order: Array = []

func _initialize() -> void:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")).contains("sim"):
		push_error("range_dps: no sim override.cfg")
		quit(1)
		return
	if OS.get_environment("RD_SECS") != "":
		secs = float(OS.get_environment("RD_SECS"))
	if OS.get_environment("RD_WLV") != "":
		wl = int(OS.get_environment("RD_WLV"))
	for c in OS.get_environment("RD_CASES").split(",", false):
		order.append(c)
		for m in ["one", "five", "kill"]:
			cases.append({"hero": c.get_slice(":", 0), "cls": c.get_slice(":", 1), "mode": m, "key": c})
	_next()

func _kit(hero: String, cls: String) -> Dictionary:
	var star := maxi(3, Heroes.arrive_star(hero))
	return {"selected_stage": 20, "selected_elite": false, "stage_unlocked": 21, "coins": 1000, "crystals": 100, "auto_play": true, "pilot_xp": 0,
		"energy": 30, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"hero": {"selected": hero, "owned": ["rook", hero], "levels": {hero: 20}, "def": {hero: 1}, "tiers": {hero: maxi(star - Heroes.arrive_star(hero) + 1, 1)}, "shards": {}, "wing": "", "ability": {}},
		"arsenal": {hero: {"equipped": cls, "owned": ["sidearm", "twin", "main", "heavy"], "levels": {cls: wl}}}}

func _next() -> void:
	if host != null:
		host.queue_free()
		host = null
		b = null
	if cases.is_empty():
		for k in order:
			var r: Dictionary = out[k]
			print("RANGE %-16s one %6.2f  five %6.2f  kill %6.2f (%4.1f kills/min)   [dmg_mult %.2f rate %.2f]" % [k, r.one, r.five, r.kill, r.kpm, r.dm, r.rm])
		quit()
		return
	cur = cases.pop_front()
	var d := _kit(String(cur.hero), String(cur.cls))
	FightPreview.save = FightPreview.make_save(d, String(cur.hero), String(cur.cls), Chips.defaults(wl))
	host = Control.new()
	root.add_child(host)
	host.add_child(FightPreview.make_view(host, 300.0))
	b = host.get_child(0).get_child(0)
	b.set_process(false)
	b.set_process_input(false)
	t = -1.0

func _dmg() -> float:
	var s := 0.0
	for k in b._dmg_by:
		s += float(b._dmg_by[k])
	return s

func _process(_dl: float) -> bool:
	if b == null or not is_instance_valid(b) or not b.is_inside_tree():
		return false
	for i in 40:
		if t < 0.0:
			t = 0.0
		if String(cur.mode) != "kill":
			var keep: Array = []
			for e in b.enemies:
				if not e.has("dummy"):
					keep.append(e)
					continue
				if String(cur.mode) == "one" and int(e.dummy) != 1:
					continue
				e.hp = float(e.hp_max) * 1000.0
				keep.append(e)
			b.enemies = keep
		b._process(DT)
		t += DT
		if absf(t - 5.0) < DT * 0.5:
			d0 = _dmg()
			kills0 = int(b.kills)
		if t >= 5.0 + secs:
			var dps: float = (_dmg() - d0) / secs
			if not out.has(cur.key):
				out[cur.key] = {"one": 0.0, "five": 0.0, "kill": 0.0, "kpm": 0.0, "dm": float(b.damage_mult), "rm": float(b.fire_rate_mult)}
			out[cur.key][cur.mode] = dps
			if String(cur.mode) == "kill":
				out[cur.key]["kpm"] = float(int(b.kills) - kills0) * 60.0 / secs
			_next()
			return false
	return false
