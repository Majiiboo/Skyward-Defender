extends SceneTree
# THE DAILY QUEST DEAL, OLD AGAINST NEW (decision 10.j: never two tasks of the same kind on one day;
# REVIEW-c6_quests.md). Deals QD_DAYS days (default 1000, from today on) for three saves: early (stage 3: the new
# player's six tasks), mid (stage 7: the Base open, the Forge not) and rich (stage 40: everything open), once with
# the draw as it was before 10 Dec (kept below, word for word) and once with Progress.deal_daily, and prints what
# a FULL day pays on average (the tasks' own rewards; the all-done bonus and the keycard of the day are the same
# on every day and are left out), how many days hold two of a kind, and how often each task is dealt.
#   cp tools/sim_override.cfg override.cfg
#   Godot --headless --path . --script res://tools/dev/quests_deal_sim.gd
#   QD_DAYS=100000 for the long run (the averages without the luck of 1,000 days)
# It writes nothing: no save is read or written (the saves are made here, in memory).

func _init() -> void:
	var days := 1000
	if OS.has_environment("QD_DAYS"):
		days = maxi(1, int(OS.get_environment("QD_DAYS")))
	DevTools.on = false   # (dev mode opens every page: the saves below would all be "rich")
	var day0 := Progress.today()
	print("quests_deal_sim: %d days from day %d, %d quests a day" % [days, day0, Progress.DAILY_COUNT])
	for row in [["early (stage 3)", {"stage_unlocked": 3, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}], ["mid (stage 7)", {"stage_unlocked": 7, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}], ["rich (stage 40)", {"stage_unlocked": 40, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}]]:
		_run(String(row[0]), row[1], day0, days)
	quit(0)

# the draw as it was before decision 10.j
func _old_deal(d: Dictionary, day: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 7919
	var pool: Array = []
	var fresh := int(d.get("stage_unlocked", 1)) < Progress.DAILY_NEW_UNTIL
	for m0 in Progress.DAILY_POOL:
		if fresh and not Progress.DAILY_NEW.has(String(m0.id)):
			continue
		if not m0.has("needs") or Unlocks.open(d, String(m0.needs)):
			pool.append(m0)
	var ids: Array = []
	while ids.size() < Progress.DAILY_COUNT and not pool.is_empty():
		var m: Dictionary = pool.pop_at(rng.randi() % pool.size())
		ids.append(m.id)
	return ids

func _def(id: String) -> Dictionary:
	for m in Progress.DAILY_POOL:
		if String(m.id) == id:
			return m
	return {}

func _tally(t: Dictionary, ids: Array) -> void:
	var seen := {}
	var twin := false
	for id in ids:
		var m := _def(String(id))
		var rw: Dictionary = m.reward
		for k in ["coins", "pilot_xp", "crystals"]:
			t[k] = float(t.get(k, 0.0)) + float(rw.get(k, 0))
		t["tasks"] = float(t.get("tasks", 0.0)) + 1.0
		var per: Dictionary = t.get("per", {})
		per[id] = int(per.get(id, 0)) + 1
		t["per"] = per
		var kind := Progress.daily_kind(m)
		if seen.has(kind):
			twin = true
		seen[kind] = true
	if twin:
		t["twin_days"] = int(t.get("twin_days", 0)) + 1
	var sorted := ids.duplicate()
	sorted.sort()
	if sorted.size() != ids.size() or _has_dupe(sorted):
		t["broken"] = int(t.get("broken", 0)) + 1

func _has_dupe(sorted: Array) -> bool:
	for i in range(1, sorted.size()):
		if sorted[i] == sorted[i - 1]:
			return true
	return false

func _run(name: String, d: Dictionary, day0: int, days: int) -> void:
	var pool := Progress.daily_pool(d)
	var kinds := {}
	for m in pool:
		kinds[Progress.daily_kind(m)] = true
	var a := {}
	var b := {}
	var same := 0
	for i in days:
		var o := _old_deal(d, day0 + i)
		var n := Progress.deal_daily(d, day0 + i)
		_tally(a, o)
		_tally(b, n)
		if o == n:
			same += 1
		if n != Progress.deal_daily(d, day0 + i):
			b["broken"] = int(b.get("broken", 0)) + 1   # (the same day must deal the same quests every time it is asked)
	var f := float(days)
	print("")
	print("== %s: %d tasks open, %d kinds" % [name, pool.size(), kinds.size()])
	print("   a full day, average        before     after    change")
	for k in ["coins", "pilot_xp", "crystals", "tasks"]:
		var x := float(a.get(k, 0.0)) / f
		var y := float(b.get(k, 0.0)) / f
		print("   %-22s %10.2f %9.2f   %s" % [k, x, y, ("%+.1f%%" % ((y / x - 1.0) * 100.0)) if x > 0.0 else "-"])
	print("   days with two of a kind    %6d     %6d    (of %d)" % [int(a.get("twin_days", 0)), int(b.get("twin_days", 0)), days])
	print("   days dealt exactly as before: %d; bad deals (a task twice, or a day that changes when asked again): %d" % [same, int(b.get("broken", 0))])
	print("   how often each task is dealt (share of days)    before   after")
	for m in pool:
		var id := String(m.id)
		print("     %-34s %6.1f%% %6.1f%%" % [String(m.text), 100.0 * float(Dictionary(a.get("per", {})).get(id, 0)) / f, 100.0 * float(Dictionary(b.get("per", {})).get(id, 0)) / f])
