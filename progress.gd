class_name Progress
extends RefCounted
# Long-term progress: lifetime stats, daily missions, career missions and trophies, and
# the ONE function that grants rewards (grant), so the store, codes and (2.0) the inbox
# all give rewards the same way. Everything lives in the save file:
#   "stats":   {kills, kills_<type>, stages, bosses, minis, perfect, gems, cards, seconds, coins_total, runs}
#   "daily":   {"day": n, "ids": [...], "base": {stat: value at day start}, "claimed": [...]}
#   "career_claimed": [...], "trophies_claimed": {"<id>": tier claimed (1..3)}
# battle.gd calls record_run() at the end of every run.

const SAVE := "user://skybound_save.json"

# ---- daily missions: DAILY_COUNT a day picked from this pool (the same for everyone on that day)
const DAILY_POOL := [
	{"id": "d_kill40", "text": "Destroy 40 enemies", "stat": "kills", "goal": 40, "reward": {"coins": 40, "pilot_xp": 40}},
	{"id": "d_kill120", "text": "Destroy 120 enemies", "stat": "kills", "goal": 120, "reward": {"coins": 80, "pilot_xp": 80}},
	{"id": "d_stage2", "text": "Clear 2 stages", "stat": "stages", "goal": 2, "reward": {"coins": 50, "pilot_xp": 50}},
	{"id": "d_stage5", "text": "Clear 5 stages", "stat": "stages", "goal": 5, "reward": {"coins": 100, "pilot_xp": 100}},
	{"id": "d_gems80", "text": "Collect 80 gems", "stat": "gems", "goal": 80, "reward": {"coins": 45, "pilot_xp": 40}},
	{"id": "d_cards8", "text": "Pick 8 power cards", "stat": "cards", "goal": 8, "reward": {"coins": 40, "pilot_xp": 40}},
	{"id": "d_divers10", "text": "Shoot down 10 Divers", "stat": "kills_diver", "goal": 10, "reward": {"coins": 50, "pilot_xp": 45}},
	{"id": "d_spitters15", "text": "Destroy 15 Spitters", "stat": "kills_spitter", "goal": 15, "reward": {"coins": 50, "pilot_xp": 45}},
	{"id": "d_perfect1", "text": "Win a stage with 3 stars", "stat": "perfect", "goal": 1, "reward": {"coins": 65, "crystals": 3}},
	{"id": "d_time10", "text": "Fight for 10 minutes", "stat": "seconds", "goal": 600, "reward": {"coins": 65, "pilot_xp": 65}},
	{"id": "d_boss1", "text": "Defeat a boss or mini-boss", "stat": "bosses_any", "goal": 1, "reward": {"coins": 100, "crystals": 3}},
	# Gear page tasks (dev140; their Go buttons open the right Gear tab): gear.gd calls bump()
	{"id": "d_upgrade2", "text": "Buy 2 upgrades", "stat": "upgrades", "goal": 2, "reward": {"coins": 50, "pilot_xp": 40}},
	{"id": "d_turret1", "text": "Build or level a base building", "needs": "turrets", "stat": "turret_upgrades", "goal": 1, "reward": {"coins": 50, "pilot_xp": 40}},
	{"id": "d_merge1", "text": "Merge in the Forge", "needs": "workshop", "stat": "merges", "goal": 1, "reward": {"coins": 40, "crystals": 2}},
]
# A NEW PLAYER'S DAY (first-hour audit: "Shoot down 10 Divers" and "Defeat a boss" on day one meant nothing to
# him): until stage DAILY_NEW_UNTIL is open, the day is drawn from these only (destroy, pick cards, clear stages,
# level up); no enemy kinds, no boss (the first boss is stage 5). Rewards as in DAILY_POOL.
const DAILY_NEW_UNTIL := 6
const DAILY_NEW := ["d_kill40", "d_kill120", "d_stage2", "d_stage5", "d_cards8", "d_upgrade2"]
const DAILY_COUNT := 8  # (was 5: Rudy 2026-12-02 "8 to 10 a day, achievable"; each pays about two thirds of before, so a day pays about the same)
const DAILY_ALL_BONUS := {"coins": 200, "crystals": 10}   # for finishing all of them
# THE KEYCARD OF THE DAY (REVIEW-pods.md, 2026-12-01; Rudy: "every couple of things you do you can unlock
# another one"): the DAILY_KEY_AT-th daily quest claimed in a day also pays DAILY_KEY. The Quests page's bonus
# tile shows it as its first step.
const DAILY_KEY_AT := 3
const DAILY_KEY := {"key_u": 1}

# ---- career: one-time milestones
const CAREER := [
	# THE FIRST-HOUR CAREER QUESTS (Rudy 7 Dec, (e2)): win fights, build the first building, level the hero; they pay
	# Fuel, so a player who keeps playing earns his fights back (amounts: first guesses for the balance pass)
	{"id": "c_win3", "text": "Win 3 stages", "stat": "best_stage", "goal": 3, "reward": {"coins": 100, "fuel": 20}},
	{"id": "c_build1", "text": "Build your first building", "stat": "buildings", "goal": 2, "reward": {"coins": 150, "fuel": 20}},   # (the Shield Generator stands from the start: the first one BUILT is the second)
	{"id": "c_hero5", "text": "Level your hero to Lv.5", "stat": "hero_level", "goal": 5, "reward": {"coins": 100, "fuel": 20}},
	{"id": "c_stage5", "text": "Clear stage 5", "stat": "best_stage", "goal": 5, "reward": {"coins": 300, "crystals": 5}},
	{"id": "c_planet1", "text": "Complete the Hive World", "stat": "best_stage", "goal": 10, "reward": {"coins": 600, "crystals": 15}},
	{"id": "c_planet2", "text": "Complete the Scrap Belt", "stat": "best_stage", "goal": 20, "reward": {"coins": 1000, "crystals": 30}},
	{"id": "c_planet3", "text": "Complete the Magma World", "stat": "best_stage", "goal": 30, "reward": {"coins": 1500, "crystals": 40}},
	{"id": "c_kill500", "text": "Destroy 500 enemies", "stat": "kills", "goal": 500, "reward": {"coins": 400, "pilot_xp": 300}},
	{"id": "c_kill5000", "text": "Destroy 5,000 enemies", "stat": "kills", "goal": 5000, "reward": {"coins": 1500, "crystals": 30}},
	{"id": "c_level5", "text": "Reach pilot level 5", "stat": "pilot_level", "goal": 5, "reward": {"coins": 300}},
	{"id": "c_level10", "text": "Reach pilot level 10", "stat": "pilot_level", "goal": 10, "reward": {"coins": 800, "crystals": 10}},
	{"id": "c_stars30", "text": "Earn 30 stars", "stat": "stars", "goal": 30, "reward": {"coins": 500, "crystals": 10}},
	{"id": "c_perfect5", "text": "5 perfect stages", "stat": "perfect", "goal": 5, "reward": {"coins": 600, "crystals": 5}},
]

# ---- trophies: three tiers each (bronze, silver, gold), claimed for crystals
const TROPHIES := [
	{"id": "t_hunter", "name": "Enemy Hunter", "text": "Destroy enemies", "stat": "kills", "tiers": [200, 3000, 30000]},   # (was 2000 / 20000: difficulty round 2 put 1.5x the bugs in a fight, so Silver fell on day one; REVIEW-economy-3)
	{"id": "t_slayer", "name": "Boss Slayer", "text": "Defeat bosses", "stat": "bosses", "tiers": [1, 5, 20]},
	{"id": "t_flawless", "name": "Flawless", "text": "Perfect stages", "stat": "perfect", "tiers": [1, 10, 40]},
	{"id": "t_explorer", "name": "Explorer", "text": "Reach planets", "stat": "planets", "tiers": [2, 4, 6]},
	{"id": "t_stars", "name": "Star Collector", "text": "Earn stars", "stat": "stars", "tiers": [30, 90, 180]},
	{"id": "t_gems", "name": "Gem Hoarder", "text": "Collect gems", "stat": "gems", "tiers": [500, 5000, 50000]},
	{"id": "t_cards", "name": "Card Shark", "text": "Pick power cards", "stat": "cards", "tiers": [50, 500, 3000]},
	{"id": "t_veteran", "name": "Veteran", "text": "Pilot level", "stat": "pilot_level", "tiers": [10, 25, 50]},
	{"id": "t_divers", "name": "Sky Shield", "text": "Shoot down Divers", "stat": "kills_diver", "tiers": [50, 500, 5000]},
	{"id": "t_time", "name": "Defender", "text": "Hours in battle", "stat": "hours", "tiers": [1, 10, 50]},
]
const TROPHY_REWARD := [{"crystals": 5}, {"crystals": 15}, {"crystals": 40}]   # (was 10 / 25 / 60: ten bronze cups fell on day one, REVIEW-pods.md)
const TIER_NAMES := ["Bronze", "Silver", "Gold"]
const TIER_COLORS := [Color(0.85, 0.55, 0.3), Color(0.8, 0.85, 0.92), Color(1.0, 0.8, 0.3)]

# ------------------------------------------------------------------ save

static func read() -> Dictionary:
	if SaveIO.exists():   # (no second FileAccess.open here any more: SaveIO reads the file, 2026-12-02 perf audit)
		var d = SaveIO.read()
		if typeof(d) == TYPE_DICTIONARY and not (d as Dictionary).is_empty():
			DevTools.on = bool(d.get("dev_mode", false))   # the dev switch rides on the save
			return d
	return {}

static func write(d: Dictionary) -> void:
	SaveIO.write(d)   # the safe write (save_io.gd)

# ------------------------------------------------------------------ rewards

# The one place rewards are given: {coins, crystals, pilot_xp}. Returns the save.
static func grant(d: Dictionary, reward: Dictionary) -> Dictionary:
	d["coins"] = int(d.get("coins", 0)) + int(reward.get("coins", 0))
	d["crystals"] = int(d.get("crystals", 0)) + int(reward.get("crystals", 0))
	d["pilot_xp"] = int(d.get("pilot_xp", 0)) + int(reward.get("pilot_xp", 0))
	if int(reward.get("fuel", 0)) > 0:   # earned Fuel (Energy.gain: the first-hour career quests, the free Daily pack)
		Energy.gain(d, int(reward.fuel))
	# upgrade parts (Store, chests)
	for k in Parts.all_order():   # parts and materials (materials.gd) at the top level of a reward
		if int(reward.get(k, 0)) > 0:
			Parts.add(d, k, int(reward[k]))
	# materials as a block too: "materials": {id: n}
	var mb = reward.get("materials", {})
	if typeof(mb) == TYPE_DICTIONARY:
		for k in mb:
			Materials.add(d, String(k), int(mb[k]))
	# hero shards (heroes, dev172): "shards": {hero id: n}
	var sh = reward.get("shards", {})
	if typeof(sh) == TYPE_DICTIONARY and not sh.is_empty():
		var hh := Heroes.read(d)
		for hid in sh:
			Heroes.add_shards(hh, String(hid), int(sh[hid]))
		d["hero"] = Heroes.write(hh)
	# "gear": [{"id", "rarity"}, ...] used to be weapon copies; they are gone (Arsenal), each pays coins
	var gl = reward.get("gear", [])
	if typeof(gl) == TYPE_ARRAY:
		for piece in gl:
			if typeof(piece) == TYPE_DICTIONARY:
				d["coins"] = int(d.get("coins", 0)) + GearData.drop_coins(String(piece.get("rarity", "common")))
	return d

static func reward_text(reward: Dictionary) -> String:
	var parts: Array = []
	if int(reward.get("coins", 0)) > 0:
		parts.append("%d coins" % int(reward.coins))
	if int(reward.get("crystals", 0)) > 0:
		parts.append("%d crystals" % int(reward.crystals))
	if int(reward.get("pilot_xp", 0)) > 0:
		parts.append("%d XP" % int(reward.pilot_xp))
	for k in Parts.all_order():
		if int(reward.get(k, 0)) > 0:
			parts.append("%d %s" % [int(reward[k]), Parts.kind(k).name])
	var mb = reward.get("materials", {})
	if typeof(mb) == TYPE_DICTIONARY:
		for k in mb:
			if int(mb[k]) > 0:
				parts.append("%d %s" % [int(mb[k]), Materials.name_of(String(k))])
	var sh = reward.get("shards", {})
	if typeof(sh) == TYPE_DICTIONARY:
		for hid in sh:
			if Heroes.ROSTER.has(String(hid)):
				parts.append("%d %s shards" % [int(sh[hid]), Heroes.ROSTER[String(hid)].name])
	var gl = reward.get("gear", [])
	if typeof(gl) == TYPE_ARRAY:
		for piece in gl:
			if typeof(piece) == TYPE_DICTIONARY and GearData.ITEMS.has(String(piece.get("id", ""))):
				parts.append("%s %s" % [GearData.rarity_name(String(piece.get("rarity", "common"))), GearData.ITEMS[String(piece.id)].name])
	return " + ".join(parts)

# ------------------------------------------------------------------ stats

# run: {kills, kills_by_type {type: n}, won, stage, boss ("", "mini", "boss"), perfect,
# gems, cards, seconds, coins}
static func record_run(run: Dictionary) -> void:
	var d := read()
	record_run_in(d, run)
	write(d)

# the same count laid into a save already in hand (the end of a fight writes it with its own results in one
# write: battle.gd _end_flush, night round 6)
static func record_run_in(d: Dictionary, run: Dictionary) -> void:
	_roll_daily(d)
	_roll_weekly(d)   # (the week's goals take their starting values before this fight counts, as the day's do)
	var s: Dictionary = d.get("stats", {})
	var add := func(k: String, n: float): s[k] = float(s.get(k, 0.0)) + n
	add.call("runs", 1)
	add.call("kills", float(run.get("kills", 0)))
	var by: Dictionary = run.get("kills_by_type", {})
	for k in by:
		add.call("kills_" + String(k), float(by[k]))
	add.call("gems", float(run.get("gems", 0)))
	add.call("cards", float(run.get("cards", 0)))
	add.call("seconds", float(run.get("seconds", 0.0)))
	add.call("coins_total", float(run.get("coins", 0)))
	if run.get("mode", false):   # a fight in Modes (Horde, Boss Rush, Expedition, Trials, Today's Mission, the event...): the weekly goal "Play 3 fights in Modes"
		add.call("mode_fights", 1)
	if run.get("won", false):
		add.call("stages", 1)
		if run.get("perfect", false):
			add.call("perfect", 1)
		if run.get("boss", "") == "boss":
			add.call("bosses", 1)
		if run.get("boss", "") != "":
			add.call("bosses_any", 1)
	d["stats"] = s
	Trophies.note_run(d, run)   # the Trophy Wall's own counts (for show only: nothing is paid)

# Count a menu action (upgrades, turret_upgrades, merges) for missions. Reads and writes
# the save, so call it after the screen has saved its own changes.
static func bump(key: String, n: int = 1) -> void:
	var d := read()
	bump_in(d, key, n)
	write(d)

# the same count in a save already in hand (a pod opening counts itself: Store.chest_open_in)
static func bump_in(d: Dictionary, key: String, n: int = 1) -> void:
	_roll_daily(d)   # the day's quests take their starting values BEFORE this action, as record_run does (night round 2: the first upgrades after midnight never counted)
	_roll_weekly(d)
	var s: Dictionary = d.get("stats", {})
	s[key] = float(s.get(key, 0.0)) + n
	d["stats"] = s

# A ROLE IN EVERY FAMILY (sweep 2026-12-02): since each planet sends its own family (StageData.family_mix), the
# Hive's own Divers and Spitters stop coming after stage 14, so "Shoot down 10 Divers" could not move on any later
# planet (and the day's all-done bonus with it). These two count the role in every family: the Hive's Divers plus
# the Darts, Comets, Daggers, Flashes and Lancets that dive the same way (Spitters: Rivets, Spitfires...).
const ROLE_STATS := {"kills_diver": "diver", "kills_spitter": "spitter"}

# A stat's current value; some are worked out from the save, not counted.
static func stat(d: Dictionary, key: String) -> float:
	var s: Dictionary = d.get("stats", {})
	if ROLE_STATS.has(key):
		var n := 0.0
		for fr in StageData.FAMILY_ROLES:
			n += float(s.get("kills_" + String((fr as Dictionary).get(String(ROLE_STATS[key]), "")), 0.0))
		return n
	match key:
		"best_stage":
			return float(int(d.get("stage_unlocked", 1)) - 1)
		"pilot_level":
			return float(Turrets.pilot_level(int(d.get("pilot_xp", 0))))
		"planets":
			return float(StageData.area_index(int(d.get("stage_unlocked", 1))) + 1)
		"hours":
			return float(s.get("seconds", 0.0)) / 3600.0
		"buildings":   # buildings he owns (the Shield Generator counts: every base starts with it)
			return float(Dictionary(Base.read(d).levels).size())
		"hero_level":   # his best hero's level
			var hh := Heroes.read(d)
			var best := 0
			for hid in Heroes.pool():
				if Heroes.owned(hh, hid):
					best = maxi(best, Heroes.level(hh, hid))
			return float(best)
		"stars":
			var total := 0
			var st = d.get("stars", {})
			if typeof(st) == TYPE_DICTIONARY:
				for k in st:
					total += int(st[k])
			return float(total)
	return float(s.get(key, 0.0))

# ------------------------------------------------------------------ daily

static func today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

# New day: deal the day's quests (deal_daily) by the day number, and remember today's starting values.
static func _roll_daily(d: Dictionary) -> void:
	var day := today()
	var dl: Dictionary = d.get("daily", {})
	if dl.has("streak") and not dl.has("ids") and not d.has("mission"):   # Today's Mission's old record (it shared this key): moved, not lost
		d["mission"] = dl
		dl = {}
	if dl.has("ids") and int(dl.get("day", -1)) >= day:   # ">=": a clock set back does not roll (and pay) the same day's quests again
		return
	var ids := deal_daily(d, day)
	var base := {}
	for m in DAILY_POOL:
		base[m.stat] = stat(d, m.stat)
	d["daily"] = {"day": day, "ids": ids, "base": base, "claimed": []}

# the tasks this save can be dealt: only tasks whose page is open to this player ("needs" = an Unlocks id)
static func daily_pool(d: Dictionary) -> Array:
	var pool: Array = []
	var fresh := int(d.get("stage_unlocked", 1)) < DAILY_NEW_UNTIL   # a new player: only tasks he understands (first-hour audit)
	for m0 in DAILY_POOL:
		if fresh and not DAILY_NEW.has(String(m0.id)):
			continue
		if not m0.has("needs") or Unlocks.open(d, String(m0.needs)):
			pool.append(m0)
	return pool

# a task's KIND is the thing it counts (its "stat"): "Destroy 40 enemies" and "Destroy 120 enemies" are one kind
static func daily_kind(m: Dictionary) -> String:
	return String(m.stat)

# THE DAY'S DEAL (decision 10.j, Rudy 10 Dec: never two tasks of the same kind on one day; REVIEW-c6_quests.md).
# The ids of day `day` for this save (the same for every save with the same open tasks). Nothing is written.
#  - a pool no bigger than the day (a new player's six tasks): all of it, exactly as before (the day cannot be
#    filled without a twin, and dealing everything is the least repeating that still fills it).
#  - otherwise one task a kind. So that a full day PAYS what it did on average, the chances come from the pool
#    (daily_chances): a kind with two tasks is dealt as often as its two tasks were together (always, today) and
#    leans to its smaller task just enough that the day's coins come out the same; a task that pays crystals keeps
#    the chance it had (slots / pool); the other single tasks share the slots that are left.
#  - fewer kinds than slots in a bigger pool (no such pool today): one of every kind, then the kinds dealt least.
static func deal_daily(d: Dictionary, day: int) -> Array:
	return deal_from(daily_pool(d), day)

# the deal itself, from a list of open tasks (apart so that a check can hand it lists no save has today)
static func deal_from(pool_in: Array, day: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 7919
	var pool := pool_in.duplicate()
	var ids: Array = []
	if pool.size() <= DAILY_COUNT:   # (the old draw, call for call: such a day is dealt as it always was)
		while ids.size() < DAILY_COUNT and not pool.is_empty():
			var m: Dictionary = pool.pop_at(rng.randi() % pool.size())
			ids.append(m.id)
		return ids
	var kinds: Array = []      # kind names, in pool order
	var members := {}          # kind -> [task, ...], the biggest (by coins) first
	for m1 in pool:
		var k := daily_kind(m1)
		if not members.has(k):
			members[k] = []
			kinds.append(k)
		members[k].append(m1)
	for k1 in kinds:
		members[k1].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _d_coins(a) > _d_coins(b))
	var picked: Array = []     # the kinds dealt
	var lean := 0.5            # the chance that a kind of several tasks deals its biggest one
	if kinds.size() >= DAILY_COUNT:
		var ch := daily_chances(pool)
		lean = float(ch.lean)
		# exact chances and exactly DAILY_COUNT kinds: the kinds in a random order laid end to end, each as long as
		# its chance; one random start, then every whole step along the line lands in one kind (none is longer than 1)
		_d_shuffle(kinds, rng)
		var u := rng.randf()
		var at := 0.0
		for k2 in kinds:
			var to := at + float(ch.kinds[k2])
			if floorf(to - u) > floorf(at - u) and picked.size() < DAILY_COUNT:
				picked.append(k2)
			at = to
		for k3 in kinds:   # (a rounding hair at the end of the line)
			if picked.size() < DAILY_COUNT and not picked.has(k3):
				picked.append(k3)
	else:
		picked = kinds.duplicate()
	var dealt := {}            # kind -> how many of its tasks are in the day
	for k4 in picked:
		var ms: Array = members[k4]
		var at_i := 0
		if ms.size() > 1 and rng.randf() >= lean:
			at_i = 1 + rng.randi() % (ms.size() - 1)
		ids.append(ms.pop_at(at_i).id)
		dealt[k4] = 1
	while ids.size() < DAILY_COUNT:   # fewer kinds than slots: repeat as little as possible
		# (review rv_c6_quests: the next task comes from the kind dealt LEAST so far that still has a task, so the
		# repeats spread over the kinds; it used to come from the kind with the most tasks left, which piled them
		# on one kind: three of one and one of another where two and two were possible)
		var least := -1
		for k5 in kinds:
			if not Array(members[k5]).is_empty() and (least < 0 or int(dealt.get(k5, 0)) < least):
				least = int(dealt.get(k5, 0))
		if least < 0:
			break
		var cand: Array = []
		for k6 in kinds:
			if not Array(members[k6]).is_empty() and int(dealt.get(k6, 0)) == least:
				cand.append(k6)
		var kc: String = cand[rng.randi() % cand.size()]
		var ms2: Array = members[kc]
		ids.append(ms2.pop_at(rng.randi() % ms2.size()).id)
		dealt[kc] = int(dealt.get(kc, 0)) + 1
	_d_shuffle(ids, rng)
	return ids

# the chances behind deal_daily, for a pool with at least DAILY_COUNT kinds:
# {"kinds": {kind: the chance that the kind is dealt}, "lean": the chance that a kind of several tasks deals its biggest}
static func daily_chances(pool: Array) -> Dictionary:
	var was := float(DAILY_COUNT) / float(maxi(1, pool.size()))   # every task's chance under the old draw
	var members := {}
	for m in pool:
		var k := daily_kind(m)
		if not members.has(k):
			members[k] = []
		members[k].append(m)
	var ch := {}
	var used := 0.0
	var free: Array = []       # single tasks that pay no crystals: they share what is left
	var coins_was := 0.0       # a day's coins under the old draw, on average
	for k1 in members:
		var ms: Array = members[k1]
		for m1 in ms:
			coins_was += was * _d_coins(m1)
		if ms.size() > 1:
			ch[k1] = minf(1.0, was * float(ms.size()))
			used += float(ch[k1])
		elif int(Dictionary(ms[0].reward).get("crystals", 0)) > 0:
			ch[k1] = was
			used += was
		else:
			free.append(k1)
	var each := -1.0 if free.is_empty() else (float(DAILY_COUNT) - used) / float(free.size())
	if each < 0.0 or each > 1.0:   # (no such pool today) the shares do not fit: every single task the same chance
		var singles: Array = []
		used = 0.0
		for k2 in members:
			if Array(members[k2]).size() > 1:
				used += float(ch[k2])
			else:
				singles.append(k2)
		for k3 in singles:
			ch[k3] = clampf((float(DAILY_COUNT) - used) / float(singles.size()), 0.0, 1.0)
	else:
		for k4 in free:
			ch[k4] = each
	var coins_fix := 0.0       # the new draw's coins with no lean at all
	var coins_lean := 0.0      # what a full lean adds
	for k5 in members:
		var ms5: Array = members[k5]
		if ms5.size() == 1:
			coins_fix += float(ch[k5]) * _d_coins(ms5[0])
			continue
		var top := 0.0
		var rest := 0.0
		for m5 in ms5:
			top = maxf(top, _d_coins(m5))
			rest += _d_coins(m5)
		rest = (rest - top) / float(ms5.size() - 1)
		coins_fix += float(ch[k5]) * rest
		coins_lean += float(ch[k5]) * (top - rest)
	var lean := 0.5 if coins_lean <= 0.0 else clampf((coins_was - coins_fix) / coins_lean, 0.0, 1.0)
	return {"kinds": ch, "lean": lean}

static func _d_coins(m: Dictionary) -> float:
	return float(Dictionary(m.reward).get("coins", 0))

static func _d_shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t

# today's missions: [{def, progress, done, claimed}]
static func daily(d: Dictionary) -> Array:
	_roll_daily(d)
	var dl: Dictionary = d.daily
	var out: Array = []
	for id in dl.ids:
		for m in DAILY_POOL:
			if m.id == id:
				var p: float = stat(d, m.stat) - float(dl.base.get(m.stat, 0.0))
				out.append({"def": m, "progress": p, "done": p >= float(m.goal), "claimed": Array(dl.claimed).has(id)})
	return out

static func claim_daily(id: String) -> Dictionary:
	var d := read()
	for m in daily(d):
		if m.def.id == id and m.done and not m.claimed:
			_roll_weekly(d)   # (the weekly goal "Finish 14 daily quests" counts this claim: stats.daily_claimed)
			var dst: Dictionary = d.get("stats", {})
			dst["daily_claimed"] = float(dst.get("daily_claimed", 0.0)) + 1.0
			d["stats"] = dst
			d.daily.claimed.append(id)
			grant(d, m.def.reward)
			Season.add_xp(d, Season.XP_QUEST)   # a daily quest also moves the season pass
			if d.daily.claimed.size() == DAILY_KEY_AT:
				grant(d, DAILY_KEY)
			if d.daily.claimed.size() == Array(d.daily.ids).size():   # (the day's own count: a day rolled before an update may hold fewer)
				grant(d, DAILY_ALL_BONUS)
	write(d)
	return d

# ------------------------------------------------------------------ career and trophies

static func career(d: Dictionary) -> Array:
	var claimed: Array = d.get("career_claimed", [])
	var out: Array = []
	for m in CAREER:
		var p := stat(d, m.stat)
		out.append({"def": m, "progress": p, "done": p >= float(m.goal), "claimed": claimed.has(m.id)})
	return out

static func claim_career(id: String) -> Dictionary:
	var d := read()
	for m in career(d):
		if m.def.id == id and m.done and not m.claimed:
			var c: Array = d.get("career_claimed", [])
			c.append(id)
			d["career_claimed"] = c
			grant(d, m.def.reward)
	write(d)
	return d

# tier reached (0..3) and tier claimed for each trophy
static func trophies(d: Dictionary) -> Array:
	var claimed: Dictionary = d.get("trophies_claimed", {})
	var out: Array = []
	for t in TROPHIES:
		var v := stat(d, t.stat)
		var reached := 0
		for i in 3:
			if v >= float(t.tiers[i]):
				reached = i + 1
		out.append({"def": t, "value": v, "reached": reached, "claimed": int(claimed.get(t.id, 0))})
	return out

static func claim_trophy(id: String) -> Dictionary:
	var d := read()
	for t in trophies(d):
		if t.def.id == id and t.claimed < t.reached:
			var c: Dictionary = d.get("trophies_claimed", {})
			for tier in range(t.claimed, t.reached):
				grant(d, TROPHY_REWARD[tier])
			c[id] = t.reached
			d["trophies_claimed"] = c
	write(d)
	return d

# ------------------------------------------------------------------ attendance calendar
# (dev142, from Rudy's Slayer Legend notes) Seven days, one claim a day, a bigger gift on
# day 7, then the week starts again. Missing a day does not reset the week (gentle).
# Save: "attend": {"day": the next day to claim (1-7), "last": day number of the last claim}.
# Old saves: "gift_day" == today counts as today's claim.
const ATTEND := [
	{"coins": 100}, {"coins": 150}, {"crystals": 5}, {"coins": 200, "alloy": 3},
	{"crystals": 5}, {"coins": 300, "cell": 1}, {"coins": 500, "crystals": 15},   # (crystals were 5 / 10 / 25 a week, REVIEW-pods.md)
]

# {day: 1-7 (the one to claim next, or the one claimed today), claimable, claimed_today}
static func attend(d: Dictionary) -> Dictionary:
	var a = d.get("attend", {})
	if typeof(a) != TYPE_DICTIONARY:
		a = {}
	var day := clampi(int(a.get("day", 1)), 1, ATTEND.size())
	var last := int(a.get("last", -1))
	if last < 0 and int(d.get("gift_day", -1)) == today():
		last = today()
	var done_today := last >= today()   # ">=": a phone clock set back a day must not hand out the gift again
	# the cell lit today: the one just claimed, else the next to claim
	var shown := day if not done_today else (ATTEND.size() if day == 1 else day - 1)
	return {"day": shown, "next": day, "claimable": not done_today, "claimed_today": done_today}

static func claim_attend(d: Dictionary) -> Dictionary:
	var st := attend(d)
	if not st.claimable:
		return {}
	var reward: Dictionary = ATTEND[int(st.next) - 1]
	grant(d, reward)
	d["attend"] = {"day": (int(st.next) % ATTEND.size()) + 1, "last": today()}
	Monthly.note_claim(d)   # a day on the 30-day track
	return reward

# ------------------------------------------------------------------ attention (red dots)
# One rule for every red dot in the game (dev142): what has something to claim or do right
# now. Pages and Home read this; nothing else decides where a dot shows.
#   quests / quests_tabs [daily, career, trophies]: a finished task to claim
#   store: today's attendance gift
#   gear / gear_ws [parts, gear]: a merge is possible in the Workshop
#   patrol: a good haul stored (Patrol.DOT_S); collecting is free any time
static func attention(d: Dictionary) -> Dictionary:
	var q := [false, false, false, false]
	for m in daily(d):
		if m.done and not m.claimed:
			q[0] = true
	if weekly_ready(d) > 0:   # the week's goals sit under the Daily tab (Daily > Week): the SAME dot, not a new one
		q[0] = true
	for m in career(d):
		if m.done and not m.claimed:
			q[1] = true
	if Contracts.claimable(d):   # a hero contract ready to pay (shown in Career)
		q[1] = true
	if HeroQuests.ready_count(d) > 0:   # a hero quest step ready (hero_quests.gd; Career > Heroes)
		q[1] = true
	for t in trophies(d):
		if t.claimed < t.reached:
			q[2] = true
	for m in repeat(d):
		if m.done:
			q[3] = true
	var parts := Parts.read(d)
	var parts_merge := false
	for k in Parts.MERGE:
		if int(parts[k]) >= Parts.MERGE_COST:
			parts_merge = true
	var g := GearData.read(d)
	var gear_merge := false   # weapon copies are gone (Arsenal): nothing to merge; the dot now says a weapon can be unlocked
	var p := Patrol.tick(d.duplicate(true))   # a copy: looking must not count time
	var patrol: bool = float(p.stored_s) >= Patrol.DOT_S and not Patrol.ready(p).is_empty() and Unlocks.open(d, "patrol")   # the dot waits for a real haul (Rudy, dev271); collecting is free and not counted (2026-12-05)
	if not Unlocks.open(d, "workshop"):   # no dot for a page the player cannot see yet (Unlocks)
		parts_merge = false
		gear_merge = false
	if not Unlocks.open(d, "repeat"):
		q[3] = false
	q.append(Codex.claimable(d))   # the Collection tab: a category reward is waiting
	return {"quests": q[0] or q[1] or q[2] or q[3] or q[4], "quests_tabs": q, "store": bool(attend(d).claimable) or Monthly.waiting(d) or Spin.free_ready(d) or (bool(d.get("stage_offer_dot", false)) and StageOffers.on()),
		"gear": parts_merge or Arsenal.ready(d, Arsenal.raw_selected(d)) or Talents.ready_dot(d), "gear_ws": [parts_merge, gear_merge], "patrol": patrol, "modes": Events.open(d) and Events.claimable(d)}   # a talent node ready to buy (dev197)

# anything waiting to be claimed (for a red dot on Home)
static func has_claimable(d: Dictionary) -> bool:
	for m in daily(d):
		if m.done and not m.claimed:
			return true
	if weekly_ready(d) > 0:
		return true
	for m in career(d):
		if m.done and not m.claimed:
			return true
	for t in trophies(d):
		if t.claimed < t.reached:
			return true
	for m in repeat(d):
		if m.done:
			return true
	if HeroQuests.ready_count(d) > 0:
		return true
	return false

# ------------------------------------------------------------------ repeat quests
# (dev165, from the Slayer Legend notes) Goals that come back bigger each time they are
# claimed, so there is always a small target. A fresh quest counts the lifetime stat toward
# its first level (a veteran gets a welcome-back claim or two).
# Save: "repeat": {id: {"lv": n, "base": the stat's value when this level started}}.
const REPEAT := [
	{"id": "r_kills",  "text": "Destroy %d enemies",      "stat": "kills",      "goal": 150, "step": 100, "coins": 60,  "xp": 40},
	{"id": "r_stages", "text": "Clear %d stages",      "stat": "stages",     "goal": 3,   "step": 1,   "coins": 90,  "xp": 60},
	{"id": "r_gems",   "text": "Collect %d gems",      "stat": "gems",       "goal": 250, "step": 150, "coins": 50,  "xp": 40},
	{"id": "r_bosses", "text": "Defeat %d bosses",     "stat": "bosses_any", "goal": 2,   "step": 1,   "coins": 120, "crystals": 2},
	{"id": "r_cards",  "text": "Pick %d power cards",  "stat": "cards",      "goal": 25,  "step": 15,  "coins": 50,  "xp": 40},
]

# the reward grows a quarter per level, rounded to tens
static func repeat_reward(m: Dictionary, lv: int) -> Dictionary:
	var k := 1.0 + 0.25 * (lv - 1)
	var r := {"coins": int(round(float(m.coins) * k / 10.0)) * 10}
	if m.has("xp"):
		r["pilot_xp"] = int(round(float(m.xp) * k / 10.0)) * 10
	if m.has("crystals"):
		r["crystals"] = int(m.crystals) + (lv - 1) / 2
	return r

# [{def, lv, goal, progress, done, claimed (always false), reward, text}]
static func repeat(d: Dictionary) -> Array:
	var rp = d.get("repeat", {})
	if typeof(rp) != TYPE_DICTIONARY:
		rp = {}
	var out: Array = []
	for m in REPEAT:
		var st = rp.get(m.id, {})
		var lv: int = int(st.get("lv", 1)) if typeof(st) == TYPE_DICTIONARY else 1
		var base: float = float(st.get("base", 0.0)) if typeof(st) == TYPE_DICTIONARY else 0.0
		var goal: int = int(m.goal) + int(m.step) * (lv - 1)
		var p: float = stat(d, m.stat) - base
		out.append({"def": m, "lv": lv, "goal": goal, "progress": p, "done": p >= float(goal), "claimed": false,
			"reward": repeat_reward(m, lv), "text": String(m.text) % goal})
	return out

static func claim_repeat(id: String) -> Dictionary:
	var d := read()
	for m in repeat(d):
		if m.def.id == id and m.done:
			grant(d, m.reward)
			var rp = d.get("repeat", {})
			if typeof(rp) != TYPE_DICTIONARY:
				rp = {}
			rp[id] = {"lv": int(m.lv) + 1, "base": stat(d, m.def.stat)}
			d["repeat"] = rp
	write(d)
	return d

# ------------------------------------------------------------------ WEEKLY TRACK (LONGEVITY-MAP.md item 7)
# Rudy 2026-12-04: "cap the daily list at about 6-8 things, and a weekly track". Goals for the week, counted from ANY
# day of it, so a missed day costs nothing. Each goal pays on its own claim, and the number of goals claimed fills a
# straight track whose chests (WEEKLY_LADDER) pay by themselves, like the daily bonus.
# The week turns on MONDAY 00:00 UTC (the event week turns on Thursdays: events.gd week()). The Quests page shows it
# as Daily > Week. It opens once the first boss is beaten (WEEKLY_FROM), when the goals below mean something.
# REBUILT 2026-12-05 (Rudy: "10 weekly goals and 5 chests on a straight track", REVIEW-week-track.md): ten goals,
# each paying less, so the week pays about what the six did; four new goals send players round the game (pods, the
# base, Modes, the Forge). Every number below is a dial for the big balance pass.
# A goal with "needs" (an Unlocks id) whose page is still shut for this player is swapped for its "alt" for the
# whole week (chosen when the week starts, so a goal never changes under a player in mid-week).
# Save: "weekly": {"week": n, "v": 2, "ids": [the week's goal ids], "base": {stat: value at the week's start},
#                  "claimed": [ids], "paid": chests paid}.
const WEEKLY_FROM := 6   # stage_unlocked: stage 5 (the first boss) cleared
const WEEKLY_PAY := {"coins": 150, "pilot_xp": 90}   # each goal (was 250 + 150 for each of six: the week's total is the same)
const WEEKLY := [
	{"id": "w_daily14", "text": "Finish 14 daily quests", "stat": "daily_claimed", "goal": 14, "reward": WEEKLY_PAY},
	{"id": "w_win10", "text": "Win 10 fights", "stat": "stages", "goal": 10, "reward": WEEKLY_PAY},
	{"id": "w_kill800", "text": "Destroy 800 enemies", "stat": "kills", "goal": 800, "reward": WEEKLY_PAY},
	{"id": "w_boss3", "text": "Defeat 3 bosses or mini-bosses", "stat": "bosses_any", "goal": 3, "reward": WEEKLY_PAY},
	{"id": "w_time45", "text": "Fight 45 minutes", "stat": "seconds", "goal": 2700, "reward": WEEKLY_PAY},
	{"id": "w_up8", "text": "Buy 8 upgrades", "stat": "upgrades", "goal": 8, "reward": WEEKLY_PAY},
	{"id": "w_pods5", "text": "Open 5 supply pods", "stat": "chests", "goal": 5, "reward": WEEKLY_PAY},
	{"id": "w_base3", "text": "Upgrade the base 3 times", "stat": "turret_upgrades", "goal": 3, "reward": WEEKLY_PAY},
	{"id": "w_modes3", "text": "Play 3 fights in Modes", "stat": "mode_fights", "goal": 3, "reward": WEEKLY_PAY, "needs": "daily",
		"alt": {"id": "w_stars3", "text": "Win 3 fights with 3 stars", "stat": "perfect", "goal": 3, "reward": WEEKLY_PAY}},
	{"id": "w_forge3", "text": "Merge or craft 3 times", "stat": "merges", "goal": 3, "reward": WEEKLY_PAY, "needs": "workshop",
		"alt": {"id": "w_cards40", "text": "Pick 40 power cards", "stat": "cards", "goal": 40, "reward": WEEKLY_PAY}},
]
# the six goals of the first track were softened and renamed: a claim in an old save's week carries over (no pay twice)
# ("w_daily20" is the very first daily goal, before REVIEW-fz-choresfx.md made it 14: the same goal)
const WEEKLY_RENAMED := {"w_daily20": "w_daily14", "w_win12": "w_win10", "w_kill1000": "w_kill800", "w_boss4": "w_boss3", "w_time60": "w_time45", "w_up10": "w_up8"}
# the track's chests: goals claimed this week -> what that chest pays (once a week each). The old ladder's three steps
# sat at 2 / 4 / 6 too, so an old save's "paid" count keeps its meaning.
const WEEKLY_LADDER := [
	{"at": 2, "reward": {"coins": 600, "crystals": 5}},
	{"at": 4, "reward": {"key_u": 1, "suitpatch": 2}},
	{"at": 6, "reward": {"coins": 1500, "crystals": 5}},
	{"at": 8, "reward": {"key_u": 1, "servojoint": 1}},
	{"at": 10, "reward": {"stellar": 1, "crystals": 10}},
]
# THE STELLAR BEACON (beacons.gd, 2026-12-05; REVIEW-stellar-beacon.md): the last chest pays one, about 4 a month for a
# player who finishes the whole week. It takes the Epic Keycard's place (both 120 crystals in Materials): the week's
# value is unchanged. (A dial: keep the key too and the week grows by 120.)

# the week number: weeks start on Monday 00:00 UTC (day 0, 1 Jan 1970, was a Thursday: +3 puts each Monday on a multiple of 7)
static func week() -> int:
	return int(floor(float(today() + 3) / 7.0))

# seconds until the next Monday 00:00 UTC
static func week_left_s() -> int:
	return (week() + 1) * 7 * 86400 - 3 * 86400 - int(Time.get_unix_time_from_system())

static func weekly_open(d: Dictionary) -> bool:
	return DevTools.on or int(d.get("stage_unlocked", 1)) >= WEEKLY_FROM

# every goal the week can hold (the ten and their stand-ins)
static func weekly_defs() -> Array:
	var out: Array = []
	for m in WEEKLY:
		out.append(m)
		if (m as Dictionary).has("alt"):
			out.append(m.alt)
	return out

static func weekly_def(id: String) -> Dictionary:
	for m in weekly_defs():
		if String(m.id) == id:
			return m
	return {}

# the ten goals for this player: a goal whose page is still shut gives way to its stand-in
static func _weekly_pick(d: Dictionary) -> Array:
	var ids: Array = []
	for m in WEEKLY:
		if (m as Dictionary).has("needs") and not Unlocks.open(d, String(m.needs)):
			ids.append(String(m.alt.id))
		else:
			ids.append(String(m.id))
	return ids

# a new week: remember each goal's starting value (a clock set back does not roll, ">=", as with the daily quests).
# An old save's week (the six-goal track, no "ids") is carried over in place: renamed claims kept, the new goals
# counted from now, the chests already paid kept paid.
static func _roll_weekly(d: Dictionary) -> void:
	var wk := week()
	var w = d.get("weekly", {})
	if typeof(w) == TYPE_DICTIONARY and (w as Dictionary).has("base") and int((w as Dictionary).get("week", -1)) >= wk:
		if not (w as Dictionary).has("ids"):
			_migrate_weekly(d, w)
		return
	var base := {}
	for m in weekly_defs():
		base[m.stat] = stat(d, m.stat)
	d["weekly"] = {"week": wk, "v": 2, "ids": _weekly_pick(d), "base": base, "claimed": [], "paid": 0}

static func _migrate_weekly(d: Dictionary, w: Dictionary) -> void:
	var claimed: Array = []
	for id in Array(w.get("claimed", [])):
		var nid := String(WEEKLY_RENAMED.get(String(id), String(id)))
		if not claimed.has(nid):
			claimed.append(nid)
	var base: Dictionary = w.get("base", {}) if typeof(w.get("base", {})) == TYPE_DICTIONARY else {}
	for m in weekly_defs():
		if not base.has(m.stat):
			base[m.stat] = stat(d, m.stat)
	w["claimed"] = claimed
	w["base"] = base
	w["ids"] = _weekly_pick(d)
	w["paid"] = clampi(int(w.get("paid", 0)), 0, WEEKLY_LADDER.size())
	w["v"] = 2
	d["weekly"] = w

# this week's goals: [{def, progress, done, claimed}] (empty while the track is shut)
static func weekly(d: Dictionary) -> Array:
	if not weekly_open(d):
		return []
	_roll_weekly(d)
	var w: Dictionary = d.weekly
	var out: Array = []
	for id in Array(w.ids):
		var m := weekly_def(String(id))
		if m.is_empty():
			continue
		var p: float = stat(d, m.stat) - float(w.base.get(m.stat, stat(d, m.stat)))
		out.append({"def": m, "progress": p, "done": p >= float(m.goal), "claimed": Array(w.claimed).has(m.id)})
	return out

# goals claimed this week
static func weekly_claimed_n(d: Dictionary) -> int:
	var w = d.get("weekly", {})
	if typeof(w) != TYPE_DICTIONARY or int(w.get("week", -1)) < week():
		return 0
	return Array(w.get("claimed", [])).size()

# chests paid this week (the save's count; 0 once the week has turned)
static func weekly_paid(d: Dictionary) -> int:
	var w = d.get("weekly", {})
	if typeof(w) != TYPE_DICTIONARY or int(w.get("week", -1)) < week():
		return 0
	return int(w.get("paid", 0))

# the chest reached by `n` claims (0 = none yet)
static func weekly_step(n: int) -> int:
	var k := 0
	for i in WEEKLY_LADDER.size():
		if n >= int(WEEKLY_LADDER[i].at):
			k = i + 1
	return k

# goals done and not yet claimed
static func weekly_ready(d: Dictionary) -> int:
	var n := 0
	for m in weekly(d):
		if m.done and not m.claimed:
			n += 1
	return n

# claim a goal in a save in hand: pays it, and any chest it reaches. Returns what the CHESTS paid ({} = none).
static func claim_weekly_in(d: Dictionary, id: String) -> Dictionary:
	var paid_now := {}
	for m in weekly(d):
		if m.def.id == id and m.done and not m.claimed:
			d.weekly.claimed.append(id)
			grant(d, m.def.reward)
			Season.add_xp(d, Season.XP_QUEST)   # a weekly goal moves the season pass as a daily quest does
			var step := weekly_step(Array(d.weekly.claimed).size())
			while int(d.weekly.get("paid", 0)) < step:
				var rw: Dictionary = WEEKLY_LADDER[int(d.weekly.get("paid", 0))].reward
				grant(d, rw)
				for k in rw:
					paid_now[k] = int(paid_now.get(k, 0)) + int(rw[k])
				d.weekly["paid"] = int(d.weekly.get("paid", 0)) + 1
	return paid_now

static func claim_weekly(id: String) -> Dictionary:
	var d := read()
	claim_weekly_in(d, id)
	write(d)
	return d
