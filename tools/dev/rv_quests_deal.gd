extends SceneTree
# THE REVIEW'S OWN MEASURE OF THE DAILY QUEST DEAL (decision 10.j; REVIEW-rv_c6_quests.md). It does not reuse the
# builder's tool (tools/dev/quests_deal_sim.gd): it works the day's pay out twice, by arithmetic (EXACT: every
# task's chance times its reward) and by dealing RQ_DAYS days (default 1000) from three different first days, and
# compares each task's share of days with its exact chance. It also deals lists of tasks that no save has today
# (fewer kinds than slots), and plays a day already dealt through the real save file.
#   sed 's/skybound_sim/skybound_sim_rv_c6_quests/' tools/sim_override.cfg > override.cfg
#   Godot --headless --path . --script res://tools/dev/rv_quests_deal.gd
#   RQ_DAYS=200000 for the long run
# It stops without an override.cfg of its own save folder (part D writes a save).

var bad := 0

func _init() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("rv_quests_deal.gd: no override.cfg with a custom user dir; stopping")
		quit(1)
		return
	var days := 1000
	if OS.has_environment("RQ_DAYS"):
		days = maxi(1, int(OS.get_environment("RQ_DAYS")))
	DevTools.on = false
	var saves := [
		["fresh save (stage 1, no keys at all)", {}],
		["early (stage 3)", {"stage_unlocked": 3, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}],
		["stage 5 (Base open, still the new player's list)", {"stage_unlocked": 5, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}],
		["mid (stage 7)", {"stage_unlocked": 7, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}],
		["old save, stage 9, Forge kept open from the old table", {"stage_unlocked": 9, "unlocks_kept": ["workshop"], "unlocks_v": Unlocks.TABLE_V}],
		["old save, stage 9, from before 'unlocks_kept'", {"stage_unlocked": 9}],
		["rich (stage 40)", {"stage_unlocked": 40, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V}],
	]
	print("rv_quests_deal: %d days each from day 0, from today (%d) and from day 70000" % [days, Progress.today()])
	for row in saves:
		_save_row(String(row[0]), row[1], days)
	_odd_pools()
	_dealt_day()
	print("")
	print("rv_quests_deal: %s (%d bad)" % ["ALL GOOD" if bad == 0 else "PROBLEMS", bad])
	quit(0 if bad == 0 else 1)

# the draw as main has it (git show main:progress.gd, _roll_daily), from a list of tasks
func _old(pool_in: Array, day: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 7919
	var pool := pool_in.duplicate()
	var ids: Array = []
	while ids.size() < Progress.DAILY_COUNT and not pool.is_empty():
		var m: Dictionary = pool.pop_at(rng.randi() % pool.size())
		ids.append(m.id)
	return ids

func _rw(m: Dictionary, key: String) -> float:
	return float(Dictionary(m.reward).get(key, 0))

# the exact chance of every task under the new deal: {id: chance}
func _exact(pool: Array) -> Dictionary:
	var out := {}
	if pool.size() <= Progress.DAILY_COUNT:
		for m in pool:
			out[m.id] = 1.0
		return out
	var ch := Progress.daily_chances(pool)
	var by := {}
	for m in pool:
		var k := String(m.stat)
		if not by.has(k):
			by[k] = []
		by[k].append(m)
	for k in by:
		var ms: Array = by[k]
		if ms.size() == 1:
			out[ms[0].id] = float(ch.kinds[k])
			continue
		var top: Dictionary = ms[0]
		for m in ms:
			if _rw(m, "coins") > _rw(top, "coins"):
				top = m
		for m in ms:
			out[m.id] = float(ch.kinds[k]) * (float(ch.lean) if m == top else (1.0 - float(ch.lean)) / float(ms.size() - 1))
	return out

func _save_row(name: String, d: Dictionary, days: int) -> void:
	var pool := Progress.daily_pool(d)
	var kinds := {}
	for m in pool:
		kinds[String(m.stat)] = true
	var slots := mini(Progress.DAILY_COUNT, pool.size())
	var ex := _exact(pool)
	print("")
	print("== %s: %d tasks open, %d kinds" % [name, pool.size(), kinds.size()])
	# by arithmetic
	var was := float(slots) / float(maxi(1, pool.size()))
	var line := "   exact, a full day     "
	var sum_ch := 0.0
	for id in ex:
		sum_ch += float(ex[id])
	for key in ["coins", "pilot_xp", "crystals"]:
		var a := 0.0
		var b := 0.0
		for m in pool:
			a += was * _rw(m, key)
			b += float(ex[m.id]) * _rw(m, key)
		line += "%s %.2f -> %.2f (%s)   " % [key, a, b, ("%+.2f%%" % ((b / a - 1.0) * 100.0)) if a > 0.0 else "-"]
	print(line)
	if absf(sum_ch - float(slots)) > 0.0001:
		bad += 1
		print("   BAD: the chances add up to %.4f, not %d" % [sum_ch, slots])
	# by dealing
	var n := 0
	var tot_o := {}
	var tot_n := {}
	var per := {}
	var twin_o := 0
	var twin_n := 0
	var same := 0
	var wrong := 0
	var kills_and_kind := 0
	for day0: int in [0, Progress.today(), 70000]:
		for i in days:
			var day := day0 + i
			var o := _old(pool, day)
			var g := Progress.deal_daily(d, day)
			n += 1
			if o == g:
				same += 1
			if g != Progress.deal_daily(d, day) or g.size() != slots:
				wrong += 1
			for pair in [[o, tot_o, false], [g, tot_n, true]]:
				var seen := {}
				var ids_seen := {}
				var twin := false
				for id in pair[0]:
					var m := _def(String(id))
					if m.is_empty() or not pool.has(m) or ids_seen.has(id):
						if pair[2]:
							wrong += 1
						continue
					ids_seen[id] = true
					for key in ["coins", "pilot_xp", "crystals"]:
						pair[1][key] = float(Dictionary(pair[1]).get(key, 0.0)) + _rw(m, key)
					if seen.has(String(m.stat)):
						twin = true
					seen[String(m.stat)] = true
					if pair[2]:
						per[id] = int(per.get(id, 0)) + 1
				if twin:
					if pair[2]:
						twin_n += 1
					else:
						twin_o += 1
				if pair[2] and seen.has("kills") and (seen.has("kills_diver") or seen.has("kills_spitter")):
					kills_and_kind += 1
	line = "   dealt, %d days      " % n
	for key in ["coins", "pilot_xp", "crystals"]:
		var a2 := float(tot_o.get(key, 0.0)) / float(n)
		var b2 := float(tot_n.get(key, 0.0)) / float(n)
		line += "%s %.2f -> %.2f (%s)   " % [key, a2, b2, ("%+.2f%%" % ((b2 / a2 - 1.0) * 100.0)) if a2 > 0.0 else "-"]
	print(line)
	var worst := 0.0
	var worst_id := ""
	for m in pool:
		var gap := absf(float(per.get(m.id, 0)) / float(n) - float(ex[m.id]))
		if gap > worst:
			worst = gap
			worst_id = String(m.text)
	# (three standard errors of a share near 0.5 over n days, and never under half a point)
	var allow := maxf(0.005, 3.0 * 0.5 / sqrt(float(n)))
	print("   days with two of a kind: %d -> %d of %d; dealt as before on %d days; a Destroy task beside Divers or Spitters on %d days" % [twin_o, twin_n, n, same, kills_and_kind])
	print("   each task's share of days against its exact chance: worst gap %.2f points (%s), allowed %.2f" % [worst * 100.0, worst_id, allow * 100.0])
	if wrong > 0 or worst > allow:
		bad += 1
		print("   BAD: %d wrong deals, worst gap %.3f" % [wrong, worst])
	if pool.size() > Progress.DAILY_COUNT and twin_n > 0:
		bad += 1
		print("   BAD: %d days with two of a kind" % twin_n)

func _def(id: String) -> Dictionary:
	for m in Progress.DAILY_POOL:
		if String(m.id) == id:
			return m
	return {}

func _task(id: String, kind: String, coins: int, crystals: int = 0) -> Dictionary:
	var rw := {"coins": coins}
	if crystals > 0:
		rw["crystals"] = crystals
	return {"id": id, "text": id, "stat": kind, "goal": 1, "reward": rw}

# lists of tasks no save has today
func _odd_pools() -> void:
	print("")
	print("== lists no save has today (Progress.deal_from), 3000 days each")
	var p12: Array = []
	for m in Progress.DAILY_POOL:
		if not m.has("needs"):
			p12.append(m)
	var a: Array = []   # 11 tasks, 6 kinds: one kind of five, one of two, four singles
	for i in 5:
		a.append(_task("a%d" % i, "A", 10 * (i + 1)))
	a.append(_task("b0", "B", 30))
	a.append(_task("b1", "B", 60))
	for i in 4:
		a.append(_task("s%d" % i, "S%d" % i, 50))
	var b: Array = []   # 9 tasks, 2 kinds
	for i in 5:
		b.append(_task("x%d" % i, "X", 10 + i))
	for i in 4:
		b.append(_task("y%d" % i, "Y", 10 + i))
	var c: Array = []   # 10 singles that all pay crystals (nothing "free" to share the rest)
	for i in 10:
		c.append(_task("c%d" % i, "C%d" % i, 40, 2))
	var e: Array = []   # 20 singles
	for i in 20:
		e.append(_task("e%d" % i, "E%d" % i, 10 + i, 1 if i < 3 else 0))
	var f: Array = []   # 9 tasks, 8 kinds (one pair), every single pays crystals
	f.append(_task("f_a", "P", 10))
	f.append(_task("f_b", "P", 90))
	for i in 7:
		f.append(_task("f%d" % i, "F%d" % i, 40, 1))
	var g: Array = []   # three kinds of three: 9 tasks, 3 kinds
	for i in 9:
		g.append(_task("g%d" % i, "G%d" % (i % 3), 10 + i))
	for row in [["the real list without Base and Forge (12 tasks, 10 kinds)", p12], ["11 tasks, 6 kinds (5 + 2 + four singles)", a], ["9 tasks, 2 kinds (5 + 4)", b], ["10 singles, all paying crystals", c], ["20 singles", e], ["9 tasks, 8 kinds, the singles all pay crystals", f], ["9 tasks, 3 kinds of three", g]]:
		var pool: Array = row[1]
		var kind_of := {}
		var kinds := {}
		var size_of := {}
		for m in pool:
			kind_of[m.id] = String(m.stat)
			kinds[String(m.stat)] = true
			size_of[String(m.stat)] = int(size_of.get(String(m.stat), 0)) + 1
		# the least repeating that fills eight: every kind once, the rest spread as evenly as the kinds' sizes allow
		var want_max := 1
		if kinds.size() < Progress.DAILY_COUNT:
			var left := Progress.DAILY_COUNT
			var cnt := {}
			while left > 0:
				var low := -1
				var low_k := ""
				for k in kinds:
					if int(cnt.get(k, 0)) < int(size_of[k]) and (low < 0 or int(cnt.get(k, 0)) < low):
						low = int(cnt.get(k, 0))
						low_k = String(k)
				cnt[low_k] = int(cnt.get(low_k, 0)) + 1
				left -= 1
			for k in cnt:
				want_max = maxi(want_max, int(cnt[k]))
		var wrong := 0
		var most := 0
		var coins := 0.0
		var coins_was := 0.0
		for day in 3000:
			var ids := Progress.deal_from(pool, 20000 + day)
			var cnt2 := {}
			var seen := {}
			for id in ids:
				if not kind_of.has(id) or seen.has(id):
					wrong += 1
					continue
				seen[id] = true
				cnt2[kind_of[id]] = int(cnt2.get(kind_of[id], 0)) + 1
			var mx := 0
			for k in cnt2:
				mx = maxi(mx, int(cnt2[k]))
			most = maxi(most, mx)
			if ids.size() != Progress.DAILY_COUNT or cnt2.size() != mini(kinds.size(), Progress.DAILY_COUNT) or ids != Progress.deal_from(pool, 20000 + day):
				wrong += 1
			for id in ids:
				for m in pool:
					if m.id == id:
						coins += _rw(m, "coins")
			for id in _old(pool, 20000 + day):
				for m in pool:
					if m.id == id:
						coins_was += _rw(m, "coins")
		var ok := wrong == 0 and most == want_max
		if not ok:
			bad += 1
		print("   %-58s %s: most of one kind on a day %d (the least possible %d), wrong deals %d, coins a day %.1f -> %.1f" % [String(row[0]), "good" if ok else "BAD", most, want_max, wrong, coins_was / 3000.0, coins / 3000.0])

# a day already dealt, through the real save file (the sim folder): it stays, it can be claimed, the next day is new
func _dealt_day() -> void:
	print("")
	print("== a day already dealt in a save file (twins and a claim in it)")
	var keep := Progress.read()
	var day := Progress.today()
	var ids := ["d_kill40", "d_kill120", "d_stage2", "d_stage5", "d_gems80", "d_cards8", "d_divers10", "d_upgrade2"]
	var d := {"stage_unlocked": 40, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V, "coins": 1000, "crystals": 0, "pilot_xp": 0,
		"stats": {"kills": 500.0, "stages": 30.0},
		"daily": {"day": day, "ids": ids, "base": {"kills": 300.0, "stages": 27.0}, "claimed": ["d_kill40"]}}
	Progress.write(d)
	var r := Progress.read()
	DevTools.on = false
	var list := Progress.daily(r)
	var got: Array = []
	for q in list:
		got.append(q.def.id)
	var ok1 := got == ids and bool(list[1].done) and not bool(list[1].claimed) and bool(list[0].claimed) and bool(list[2].done) and not bool(list[3].done)
	var after := Progress.claim_daily("d_kill120")
	DevTools.on = false
	var ok2 := Array(after.daily.ids) == ids and Array(after.daily.claimed) == ["d_kill40", "d_kill120"] and int(after.coins) == 1080 and int(after.pilot_xp) == 80
	after = Progress.claim_daily("d_stage2")   # the third claim of the day: the Keycard
	DevTools.on = false
	var ok3 := int(after.coins) == 1130 and int(after.get("key_u", 0)) + int(Dictionary(after.get("keys", {})).get("u", 0)) >= 0 and Array(after.daily.claimed).size() == 3
	# the clock one day on: the save rolls to the new rule
	after.daily.day = day - 1
	Progress.daily(after)
	var ok4 := Array(after.daily.ids) == Progress.deal_daily(after, day) and Array(after.daily.claimed).is_empty()
	var kinds := {}
	for id in after.daily.ids:
		kinds[String(_def(String(id)).stat)] = true
	ok4 = ok4 and kinds.size() == Progress.DAILY_COUNT
	# a day dealt before the 2 Dec update (five quests): stays five
	var five := {"stage_unlocked": 40, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V, "daily": {"day": day, "ids": ["d_kill40", "d_kill120", "d_stage2", "d_boss1", "d_time10"], "base": {}, "claimed": []}}
	var ok5 := Progress.daily(five).size() == 5 and Array(five.daily.ids).size() == 5
	# a save whose clock was ahead (its dealt day is in the future): not dealt again
	var ahead := {"stage_unlocked": 40, "unlocks_kept": [], "unlocks_v": Unlocks.TABLE_V, "daily": {"day": day + 3, "ids": ["d_kill40", "d_kill120"], "base": {}, "claimed": []}}
	var ok6 := Progress.daily(ahead).size() == 2
	for row in [["the dealt day is shown as dealt, progress and claim kept", ok1], ["claiming one of the twins pays its own reward (80 coins, 80 XP)", ok2], ["a third claim goes through", ok3], ["the next day is dealt by the new rule (eight kinds)", ok4], ["a five-quest day from before 2 Dec stays five", ok5], ["a day dealt with the clock ahead is not dealt again", ok6]]:
		print("   %-66s %s" % [String(row[0]), "good" if bool(row[1]) else "BAD"])
		if not bool(row[1]):
			bad += 1
	if keep.is_empty():
		Progress.write({"stage_unlocked": 1})   # (leave the sim folder with a plain save, not this test's)
	else:
		Progress.write(keep)
