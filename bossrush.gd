class_name BossRush
extends RefCounted
# BOSS RUSH, AN ENDLESS LADDER (Rudy 2026-11-26: "Boss Rush includes all new bosses, endless, later
# two smaller bosses on screen"). Boss after boss with a few small enemies beside each (they drop the
# gems that feed your cards), no waves of ordinary enemies, no breaks, until the hero or the base
# falls. THE LINE is all twelve bosses in campaign order (each family's young boss, then its grown
# one). The first LAP is one boss at a time; from the second lap they come in PAIRS, both small
# (PAIR_HP of a boss's health each), one a side of the sky. It is fought at one strength for everyone
# (SCALE_STAGE, below), each round tougher than the one before (hp).
# THE SCORE is how many rounds you clear (the time breaks a tie). Coins for every round; the FIRST
# time you reach each milestone (every MILE rounds) pays crystals and a key. Counted as a trial
# (battle `boss_rush`): no stars, no stage unlocks. Opens once stage RUSH_FROM is cleared.
# Save "bossrush": {"n": rounds in your best run, "t": its seconds, "paid": the furthest milestone paid,
# "v": 2 (the one scale), "n_old": the best from before it, "f": the round the best run started at}.
#
# GROWS WITH YOU (LONGEVITY-MAP.md item 5, 2026-12-04; REVIEW-fz-modes.md). It used to be fought at your best
# stage's strength, so a better kit met tougher bosses (measured: a stage-22 kit cleared 21.7 rounds, a stage-60
# kit 27). Now every rush is built at ONE strength, SCALE_STAGE's (battle sets `scale` for the fight: SCALE_STAGE's
# bug health over your stage's): your kit decides how far you get. A strong kit starts further up the line
# (start_round: at most KIT_START_MAX from your stage, or START_GAP under your best on this scale); the round
# number stays the true one, coins count the rounds you fought. A best from before this scale is kept as "n_old"
# (it still counts as "played") and the board starts empty.

const RUSH_FROM := 35   # (was 20, then 21; one mode every five stages 2026-12-07, SETTLED-2026-12-07.md: enough bosses met by then)
const PAY_FROM := 21    # the round pay's floor counts from here (the old RUSH_FROM: moving the door did not change the pay)
# ---- GROWS WITH YOU (LONGEVITY-MAP.md item 5) ----
const V := 2                  # the scale's version in the save ("bossrush".v)
static var SCALE_STAGE := 21  # every rush is fought at this stage's bug health (RUSH_FROM: a new player meets the rush as before); SIM_RUSH_SCALE
static var START_K := 0.75    # a strong kit starts at the furthest milestone where a boss has at most this share of what one would at your own stage
const KIT_START_MAX := 8      # and never past this round from that alone (the first lap stays a warm-up of single bosses)
static var START_GAP := 12    # or a lap under your best on this scale, whichever is higher; SIM_RUSH_GAP
static var scale := 1.0       # set by battle at the start of every fight (_fz_modes_start); 1 outside Boss Rush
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
	for s in range(mini(PAY_FROM, stage_n), stage_n):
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
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RUSH_FROM or Unlocks.kept(save, "bossrush")   # (a save that had it keeps it)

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

# the climb alone: round k against the scale's own boss
static func climb(k: int) -> float:
	return RUSH_HP * (1.0 + RUSH_STEP * maxi(k, 0)) * pow(LATE_HP, maxi(k - line().size() + 1, 0))

# what battle multiplies a boss's health by: the climb on the one scale (`scale` is set for the fight)
static func hp(k: int) -> float:
	return scale * climb(k)

# the round a rush starts at (0-based; 0 = the first boss): the higher of a start that fits your stage (at most
# KIT_START_MAX) and START_GAP under your best on this scale, at a milestone. `stage` = the stage it is built at.
static func start_round(save: Dictionary, stage: int) -> int:
	var own: float = StageData.hp_mult(stage, false) / StageData.hp_mult(SCALE_STAGE, false)
	var kit := 0
	var k := MILE
	while k <= KIT_START_MAX and climb(k) / RUSH_HP <= START_K * own:
		kit = k
		k += MILE
	var by_best := ((int(best(save).n) - START_GAP) / MILE) * MILE
	return maxi(maxi(kit, by_best), 0)

static func _raw(save: Dictionary) -> Dictionary:
	var b = save.get("bossrush", {})
	return b if typeof(b) == TYPE_DICTIONARY else {}

# the best run ON THIS SCALE ({"n": 0} until a rush is fought on it) and the milestones paid (kept across the change)
static func best(save: Dictionary) -> Dictionary:
	var b := _raw(save)
	var now := int(b.get("v", 1)) >= V
	return {"n": maxi(int(b.get("n", 0)), 0) if now else 0, "t": maxf(float(b.get("t", 0.0)), 0.0) if now else 0.0, "paid": maxi(int(b.get("paid", 0)), 0),
		"f": int(b.get("f", -1)) if now else -1,   # the round the best run started at (finish: the time breaks a tie only from the same start)
		"n_old": maxi(int(b.get("n_old", 0)), 0) if now else maxi(int(b.get("n", 0)), 0)}

# has he ever cleared a round (on any scale): the NEW chip and the Modes order read this
static func played(save: Dictionary) -> bool:
	var b := best(save)
	return int(b.n) > 0 or int(b.n_old) > 0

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

# settle a run: `down` rounds cleared (the true round number), `t` seconds, `from` the round it started at (coins
# count only the rounds fought). Returns {"reward", "new_best", "first" (a milestone was paid), "miles"}
static func finish(save: Dictionary, down: int, t: float, from: int = 0) -> Dictionary:
	var b := best(save)
	b["v"] = V   # (this run counts on the one scale; best() kept the old best as n_old)
	down = maxi(down, 0)
	var reward := {"coins": round_coins(stage(save)) * maxi(down - maxi(from, 0), 0)}
	var miles := 0
	var m := (int(b.paid) / MILE + 1) * MILE
	# (a run that started further up, start_round, and fell before a boss of its own went down fought nothing: no
	# milestone, no best, no NEW BEST; `down` is the true round number, so "down > 0" no longer meant that. Overnight
	# modes review, finding 5)
	var fought := down > maxi(from, 0)
	while fought and m <= down:
		var mr := mile_reward(m)
		for k in mr:
			reward[k] = int(reward.get(k, 0)) + int(mr[k])
		b.paid = m
		miles += 1
		m += MILE
	# THE TIME BREAKS A TIE ONLY BETWEEN RUNS FROM THE SAME START (review 2026-12-04): a run's time counts only the
	# rounds it fought, and the start rises with the best (start_round), so a rerun that merely ties the best from a
	# later round always had the shorter time and said NEW BEST. The best keeps the round it started at ("f"; -1 =
	# not known, a best from before: no tie-break against it), and "Best time" stays the time of that one run.
	from = maxi(from, 0)
	var same_start := int(b.get("f", -1)) == from
	var new_best := fought and (down > int(b.n) or (down == int(b.n) and same_start and (float(b.t) <= 0.0 or t < float(b.t))))
	if new_best:
		b.n = down
		b.t = t
		b["f"] = from
	save["bossrush"] = b
	Progress.grant(save, reward)
	return {"reward": reward, "new_best": new_best, "first": miles > 0, "miles": miles}

# "3:07"
static func time_text(t: float) -> String:
	var s := int(round(t))
	return "%d:%02d" % [s / 60, s % 60]
