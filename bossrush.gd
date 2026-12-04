class_name BossRush
extends RefCounted
# BOSS RUSH, AN ENDLESS LADDER (Rudy 2026-11-26: "Boss Rush includes all new bosses, endless, later
# two smaller bosses on screen"). Boss after boss with a few small enemies beside each (they drop the
# gems that feed your cards), no waves of ordinary enemies, no breaks, until the hero or the base
# falls. THE LINE is all twelve bosses in campaign order (each family's young boss, then its grown
# one). The first LAP is one boss at a time; from the second lap they come in PAIRS, both small
# (PAIR_HP of a boss's health each), one a side of the sky. It is fought at your best cleared stage's
# strength, each round tougher than the one before (hp).
# THE SCORE is how many rounds you clear (the time breaks a tie). Coins for every round; the FIRST
# time you reach each milestone (every MILE rounds) pays crystals and a key. Counted as a trial
# (battle `boss_rush`): no stars, no stage unlocks. Opens once stage RUSH_FROM is cleared.
# Save "bossrush": {"n": rounds in your best run, "t": its seconds, "paid": the furthest milestone paid}.

const RUSH_FROM := 21   # (was 20; modes spaced out 2026-12-02)
const RUSH_HP := 0.9
const RUSH_STEP := 0.2     # every round is this much tougher than the first
const LATE_HP := 1.22      # and from the second lap this much again, round on round (was 1.05 until 2026-11-30: a stage-60 kit lasted 23 minutes, 56 rounds; REVIEW-modes-jobs.md)
const PAIR_HP := 0.6       # each boss of a pair
const PAIR_GAP := 5        # a pair = the round's boss and the one this far down the line
const MILE := 4            # a milestone every this many rounds
const COINS := 200         # (the old flat pay of a round, kept for old readers; round_coins is what is paid)
# A ROUND PAYS THROUGH THE INCOME DIAL (2026-12-02, REVIEW-economy-2.md): ROUND_SHARE of the stage's kill-coin
# floor (its ordinary bugs x their coin value, as Patrol counts it) x StageData.coin_pay. It was a flat 200
# whatever the stage or the dial: 5,400 coins a 27-round run, about twice a campaign minute at stage 21.
const ROUND_SHARE := 0.6

# NEVER LESS LATER (2026-12-02 round 3): the dial falls faster than a stage's bug coins rise, so the raw rule paid
# 143 a round at stage 21 and 93 at 60: the mode got worse the further you got. A round pays the best of the
# rule over every stage from RUSH_FROM up to yours, so a full rush still pays more than a campaign win late on.
static func round_coins(stage_n: int) -> int:
	var best := _round_raw(stage_n)
	for s in range(mini(RUSH_FROM, stage_n), stage_n):
		best = maxi(best, _round_raw(s))
	return best

static func _round_raw(stage_n: int) -> int:
	var floor_c := 0.0
	for wave in StageData.waves(stage_n):
		for spec in wave:
			if not StageData.is_boss(String(spec[0])):
				floor_c += float(StageData.ENEMIES[spec[0]].get("coins", 0)) * float(spec[1])
	return maxi(roundi(ROUND_SHARE * floor_c * StageData.coin_pay(stage_n)), 1)

static func open(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RUSH_FROM

static func stage(save: Dictionary) -> int:
	return Promotion.daily_stage(save)

# the line: [id, young?] for all twelve, in campaign order
static func line() -> Array:
	var out: Array = []
	for f in StageData.FAMILY_BOSS.size():
		out.append([String(StageData.FAMILY_BOSS[f][0]), true])
		out.append([String(StageData.FAMILY_BOSS[f][1]), false])
	return out

static func bosses(_save: Dictionary = {}) -> Array:   # the ids of the line
	var out: Array = []
	for e in line():
		out.append(String(e[0]))
	return out

static func lap(k: int) -> int:
	return maxi(k, 0) / line().size()

static func is_pair(k: int) -> bool:
	return lap(k) >= 1

# who comes in round k: [[id, small?], ...] (one, or two from the second lap)
static func round_bosses(k: int) -> Array:
	var ln := line()
	var i := maxi(k, 0) % ln.size()
	if not is_pair(k):
		return [ln[i]]
	return [[String(ln[i][0]), true], [String(ln[(i + PAIR_GAP) % ln.size()][0]), true]]

# round k as a wave of the fight: a small escort of the boss's own family, then the boss or the pair
static func wave(k: int) -> Array:
	var i := maxi(k, 0) % line().size()
	var out: Array = [[StageData.family_unit(i / 2, "scout"), 3 + mini(k, 5)]]
	for b in round_bosses(k):
		out.append([String(b[0]), 1])
	return out

static func hp(k: int) -> float:
	return RUSH_HP * (1.0 + RUSH_STEP * maxi(k, 0)) * pow(LATE_HP, maxi(k - line().size() + 1, 0))

static func best(save: Dictionary) -> Dictionary:
	var b = save.get("bossrush", {})
	if typeof(b) != TYPE_DICTIONARY:
		return {"n": 0, "t": 0.0, "paid": 0}
	return {"n": maxi(int(b.get("n", 0)), 0), "t": maxf(float(b.get("t", 0.0)), 0.0), "paid": maxi(int(b.get("paid", 0)), 0)}

# what the milestone at `m` rounds pays the first time: more the further up, an Epic key at each whole lap
static func mile_reward(m: int) -> Dictionary:
	var r := {"crystals": 10 + 5 * (m / MILE), "herocore": 1, "beacon": 1}   # (a Hero Core at every milestone: Boss Rush is the hero line's top-part home, HERO-PROGRESSION-PLAN.md section 9) (a Recruit Beacon too: beacons.gd, plan section 8)
	if m % line().size() == 0:
		r["key_e"] = 1
	else:
		r["key_u"] = 1
	return r

static func next_mile(save: Dictionary) -> int:
	return (int(best(save).paid) / MILE + 1) * MILE

# settle a run: `down` rounds cleared, `t` seconds. Returns {"reward", "new_best", "first" (a milestone was paid), "miles"}
static func finish(save: Dictionary, down: int, t: float) -> Dictionary:
	var b := best(save)
	down = maxi(down, 0)
	var reward := {"coins": round_coins(stage(save)) * down}
	var miles := 0
	var m := (int(b.paid) / MILE + 1) * MILE
	while m <= down:
		var mr := mile_reward(m)
		for k in mr:
			reward[k] = int(reward.get(k, 0)) + int(mr[k])
		b.paid = m
		miles += 1
		m += MILE
	var new_best := down > 0 and (down > int(b.n) or (down == int(b.n) and (float(b.t) <= 0.0 or t < float(b.t))))
	if new_best:
		b.n = down
		b.t = t
	save["bossrush"] = b
	Progress.grant(save, reward)
	return {"reward": reward, "new_best": new_best, "first": miles > 0, "miles": miles}

# "3:07"
static func time_text(t: float) -> String:
	var s := int(round(t))
	return "%d:%02d" % [s / 60, s % 60]
