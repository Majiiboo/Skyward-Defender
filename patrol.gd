class_name Patrol
extends RefCounted
# Patrol: offline farming (Rudy, dev135). The pilot farms a stage you have cleared, one wave
# every WAVE_S seconds, whether the game is open or closed, and each cleared wave adds its
# drops to the Patrol store. Mostly coins; now and then that stage's element, rarer the
# higher it is: Alloy on any stage, Cells from stage 11, Cores from stage 21. Later: rare gear
# copies for merging.
# Kept stingy on purpose (Rudy, dev136: leaving it for a day must not give everything):
#   - an hour pays about COIN_RATE of one clear of that stage, elements are rare;
#   - full speed for FULL_S after a collect, half speed until HALF_S, a quarter until CAP_S,
#     then nothing more until you collect (checking in now and then pays best);
#   - at most DAY_CAP_S of farming counts per day, and at most DAY_WORTH_S of it at full speed,
#     however often you collect.
# Save: "patrol": {"stage": n, "since": unix time of the last count, "stored_s": seconds
# farmed since the last collect, "store": {coins, alloy, cell, core} as fractions,
# "day": day number, "day_s": seconds counted that day, "day_w": full-speed seconds counted that day,
# "day_fills": instant fills bought that day}. (Old saves also hold "day_claims": no longer read, dropped on the next count.)

# COLLECT ANY TIME, FILL WITH FUEL (Rudy 2026-12-05, REVIEW-pn5b-patrol.md). "1 collect left today" confused players
# (you could wait and collect again). Now collecting is free and not counted: collect whatever is stored whenever you
# like. The free income stays where it was: the old best day was two collects six hours apart = 9 hours' worth at full
# speed, and DAY_WORTH_S holds every day to exactly that (without it, a collect every 3 hours would give 12).
# NEW: up to two INSTANT FILLS a day for Fuel (Energy.PATROL_FILL: 5, then 10): each pays at once what a full store
# pays (6 hours' worth at full speed), on top of what is stored, outside the day's limits.

# TWO COLLECTS A DAY (LONGEVITY-MAP.md item 7, Rudy 2026-12-04: the daily list capped at about 6-8 things). It was
# 3 collects, full speed 2 h, half to 6 h, a quarter to 8 h: the best day was three collects four hours apart
# (12 h counted, 3 + 3 + 3 = 9 hours' worth at full speed). Now the store is bigger and stays at full speed longer:
# two collects six hours apart give 4.5 + 4.5 = the SAME 9 hours' worth; one collect a day gives 6 (was 4.5).
# The daily ceiling (DAY_CAP_S) is unchanged. REVIEW-fz-chores.md has the before / after table.
const WAVE_S := 30.0
const WAVES_PER_HOUR := 3600.0 / WAVE_S
const FULL_S := 3.0 * 3600.0    # (was 2 h)
const HALF_S := 6.0 * 3600.0
const CAP_S := 12.0 * 3600.0    # the store holds half a day (was 8 h)
const DOT_S := 6.0 * 3600.0     # the red dot shows once six hours of loot have built up (a good haul: half the store)
const DAY_CAP_S := 12.0 * 3600.0
const DAY_WORTH_S := 9.0 * 3600.0   # full-speed seconds a day can farm at most: the old best day (two collects 6 h apart)
const COIN_RATE := 0.4

# what one cleared wave of `stage` adds at full speed (fractions add up over many waves)
static func per_wave(stage: int) -> Dictionary:
	var coins := 0.0
	for wave in StageData.waves(stage):
		for spec in wave:
			if not StageData.is_boss(String(spec[0])):
				coins += float(StageData.ENEMIES[spec[0]].get("coins", 0)) * float(spec[1])
	var out := {"coins": coins * COIN_RATE * StageData.coin_pay(stage) / WAVES_PER_HOUR, "alloy": 0.02 + 0.0003 * stage}
	if stage >= 11:
		out["cell"] = 0.0015 + 0.00004 * (stage - 11)
	if stage >= 21:
		out["core"] = 0.0003 + 0.00001 * (stage - 21)
	# a gear copy of that stage's set now and then (dev139; about one every 3-4 hours at
	# full speed, rarity by stage: GearData.roll_drop)
	out["gear"] = 0.002 + 0.00004 * stage
	# materials (materials.gd, dev189): the two lines trickle from planet 2 on, the planet's own
	# essence very slowly (about one a day at full speed)
	if stage >= 11:
		out["barrel"] = 0.0012 + 0.00002 * stage
		out["rotor"] = 0.0012 + 0.00002 * stage
	# the hero line (HERO-PROGRESSION-PLAN.md section 9): a trickle of Suit Patches from stage 3
	if stage >= Materials.HERO_PARTS_FROM:
		out["suitpatch"] = 0.0012 + 0.00002 * stage
	out[Materials.essence_of(String(Heroes.family(stage).weak))] = 0.0004
	# LOOK SHARDS (skins.gd, the look ladder): about Skins.SHARD_PATROL_DAY a full day (DAY_WORTH_S at full speed), 2 a fill
	out[Skins.SHARD] = Skins.SHARD_PATROL_DAY / (DAY_WORTH_S / WAVE_S)
	return out

# speed at this many seconds since the last collect: 1, then 0.5, then 0.25
static func speed_at(stored_s: float) -> float:
	return 1.0 if stored_s < FULL_S else (0.5 if stored_s < HALF_S else 0.25)

# full-speed seconds earned while the store goes from `from_s` to `to_s`
static func _full_speed_s(from_s: float, to_s: float) -> float:
	var total := 0.0
	for seg in [[0.0, FULL_S, 1.0], [FULL_S, HALF_S, 0.5], [HALF_S, CAP_S, 0.25]]:
		var a := maxf(from_s, float(seg[0]))
		var b := minf(to_s, float(seg[1]))
		if b > a:
			total += (b - a) * float(seg[2])
	return total

# the seconds after `from_s` it takes to farm `worth` full-speed seconds (the inverse of _full_speed_s; stops at CAP_S)
static func _time_for_worth(from_s: float, worth: float) -> float:
	var t := 0.0
	var w := maxf(worth, 0.0)
	for seg in [[0.0, FULL_S, 1.0], [FULL_S, HALF_S, 0.5], [HALF_S, CAP_S, 0.25]]:
		var a := maxf(from_s, float(seg[0]))
		var b := float(seg[1])
		if b <= a:
			continue
		var k := float(seg[2])
		if w <= (b - a) * k:
			return t + w / k
		t += b - a
		w -= (b - a) * k
	return t

static func today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

static func read(save: Dictionary) -> Dictionary:
	var p = save.get("patrol", {})
	if typeof(p) != TYPE_DICTIONARY:
		p = {}
	var best := maxi(1, int(save.get("stage_unlocked", 1)) - 1)   # the highest cleared stage
	var store = p.get("store", {})
	# ">=": a phone clock set BACK must not give a fresh day of farming or fills (the save's day is then ahead of today)
	var same_day: bool = int(p.get("day", -1)) >= today()
	var day_s: float = float(p.get("day_s", 0.0)) if same_day else 0.0
	# (an old save has no "day_w": its day's raw seconds stand in, never less than what full speed could have farmed)
	var day_w: float = float(p.get("day_w", day_s)) if same_day else 0.0
	return {"stage": clampi(int(p.get("stage", best)), 1, best), "since": float(p.get("since", Time.get_unix_time_from_system())),
		"stored_s": float(p.get("stored_s", 0.0)), "store": store if typeof(store) == TYPE_DICTIONARY else {},
		"day": maxi(today(), int(p.get("day", -1))), "day_s": day_s, "day_w": day_w,
		"day_fills": int(p.get("day_fills", 0)) if same_day else 0}

# the multiplier the Research Tree's Patrol Maps / Deep Patrols give (RESEARCH-TREE-PLAN.md)
static func _more(save: Dictionary) -> float:
	return 1.0 + float(Research.bonus(save).patrol)

# Count the waves farmed since the last count (slower as the store fills, capped, and
# within today's limits) into the store. Changes `save`.
static func tick(save: Dictionary) -> Dictionary:
	var p := read(save)
	var now := Time.get_unix_time_from_system()
	var from := float(p.stored_s)
	var add := clampf(now - float(p.since), 0.0, maxf(0.0, minf(CAP_S - from, DAY_CAP_S - float(p.day_s))))
	var worth := _full_speed_s(from, from + add)
	var worth_left := maxf(0.0, DAY_WORTH_S - float(p.day_w))
	if worth > worth_left:   # the day's full-speed worth is reached: the store stops here until tomorrow
		add = minf(add, _time_for_worth(from, worth_left))
		worth = worth_left
	var waves := worth / WAVE_S
	var pw := per_wave(int(p.stage))
	var more := _more(save)
	for k in pw:
		p.store[k] = float(p.store.get(k, 0.0)) + float(pw[k]) * waves * more
	p.stored_s = from + add
	p.day_s = float(p.day_s) + add
	p.day_w = float(p.day_w) + worth
	p.since = now
	save["patrol"] = p
	return p

# whole amounts ready to collect
static func ready(p: Dictionary) -> Dictionary:
	var out := {}
	for k in p.store:
		var n := int(floor(float(p.store[k])))
		if n > 0:
			out[k] = n
	return out

# Collect (free, any time): whole amounts into the save, fractions kept for next time, full speed again.
static func claim(save: Dictionary) -> Dictionary:
	var p := tick(save)
	var got := ready(p)
	if got.is_empty():
		return {}
	for k in got:
		p.store[k] = float(p.store[k]) - float(got[k])
	_pay(save, got, int(p.stage))
	p.stored_s = 0.0
	save["patrol"] = p
	return got

# whole amounts into the save; what used to be weapon copies is salvage now (Arsenal): coins by the rarity rolled
static func _pay(save: Dictionary, got: Dictionary, stage: int) -> void:
	if got.has("gear"):
		var rng := RandomNumberGenerator.new()
		for i in int(got.gear):
			got["coins"] = float(got.get("coins", 0)) + StageData.salvage_coins(String(GearData.roll_drop(stage, rng).rarity), stage)   # through the income dial like a fight's pile (2026-12-02 round 3)
		got.erase("gear")
	Progress.grant(save, got)

# the drone has farmed all today allows (DAY_WORTH_S at full speed, or DAY_CAP_S of time): nothing more until the day changes
static func day_done(p: Dictionary) -> bool:
	return float(p.get("day_w", 0.0)) >= DAY_WORTH_S - 1.0 or float(p.get("day_s", 0.0)) >= DAY_CAP_S - 1.0

# ---- instant fills (Fuel)
static func fills_left(p: Dictionary) -> int:
	return maxi(0, Energy.PATROL_FILL.size() - int(p.get("day_fills", 0)))

# the Fuel the next fill costs today (0 = none left today)
static func fill_cost(p: Dictionary) -> int:
	var n := int(p.get("day_fills", 0))
	return int(Energy.PATROL_FILL[n]) if n >= 0 and n < Energy.PATROL_FILL.size() else 0

# what a FULL store of `stage` pays (fractions): the store's whole capacity worth at full speed
static func full_store(save: Dictionary, stage: int) -> Dictionary:
	var waves := _full_speed_s(0.0, CAP_S) / WAVE_S
	var pw := per_wave(stage)
	var more := _more(save)
	var out := {}
	for k in pw:
		out[k] = float(pw[k]) * waves * more
	return out

# Fill now: pays a full store at once for the day's next Fuel price, on top of what is stored (the store, its clock
# and the day's limits are untouched; the fractions join the store). {} = none left today or not enough Fuel.
static func fill(save: Dictionary) -> Dictionary:
	var p := tick(save)
	var cost := fill_cost(p)
	if cost <= 0 or int(save.get("stage_unlocked", 1)) <= 1 or not Energy.try_spend(save, cost):
		return {}
	# (Rudy's 7 Dec note 11: after a fill COLLECT lit up gold again for a crumb. The fill's leftover fractions joined
	# the store's own fractions and often made a whole 1. Now the store's fraction joins the fill instead: the whole
	# part of that sum is paid, only the new fraction stays, so what the store holds in whole amounts is unchanged.)
	var got := {}
	var full := full_store(save, int(p.stage))
	for k in full:
		var had := float(p.store.get(k, 0.0))
		var had_whole := floorf(had)
		var sum := had - had_whole + float(full[k])
		var n := int(floor(sum))
		if n > 0:
			got[k] = n
		p.store[k] = had_whole + sum - float(n)
	p.day_fills = int(p.day_fills) + 1
	save["patrol"] = p
	_pay(save, got, int(p.stage))
	return got

static func set_stage(save: Dictionary, stage: int) -> void:
	var p := tick(save)   # what was farmed so far stays in the store
	p.stage = stage
	save["patrol"] = p
