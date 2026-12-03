class_name Horde
extends RefCounted
# HORDE, THE CLIMB (Rudy 2026-11-26: "Horde: a steeper climb and milestone rewards"). Endless waves built
# from your best Standard stage's wave list. It used to be endless in the wrong way: the test player was
# still alive after an HOUR, at wave 140 to 190 (bug health +4% a wave, a few more bugs each lap). Now every
# wave is clearly tougher AND bigger than the one before, and past LATE_FROM the health compounds, so a
# run is a climb of some minutes that ends: the wave you reach is the score.
#   a BOSS every BOSS_EVERY waves: the young boss, then the grown one, of each enemy family you have met,
#   in campaign order, round and round.
#   COINS for every wave cleared (battle, through the income dial), a barrel + a rotor per ten waves every run
#   (Materials.horde_drop; its Keycard is dropped by battle since 2026-12-02: a key every run, won or lost, was a
#   farm, REVIEW-economy-2.md), and the FIRST time you reach each milestone (every MILE waves) crystals and a key.
# Not a trial (battle `horde`): it pays like a fight, but gives no stars and opens no stage.
# Save "best_horde" (the best wave), "best_horde_score", "horde": {"paid": the furthest milestone paid,
# "runs": runs played, "kills": the most kills in one run}. THE SHEET (modes.gd _horde_sheet, Rudy 2026-11-27):
# tapping Horde opens your best wave, the prize track, three numbers and START. No continue: a run always
# starts from nothing, that is the mode.

static var HP_STEP := 0.05     # bug health, a wave (0.08 until 2026-12-02 modes re-check, REVIEW-modes-2.md; was 0.04 before that); dials for the simulator: SIM_HORDE="step,late,count,from"
static var HP_LATE := 1.10     # and from LATE_FROM this much again, wave on wave (1.18 until 2026-12-02 modes re-check: after difficulty pass 2 a run lasted 4-5.5 min; was 1.09 until 2026-11-30: a stage-60 kit climbed for 21 minutes; REVIEW-modes-jobs.md)
static var LATE_FROM := 8      # (was 6 until 2026-12-02)
static var COUNT_STEP := 0.03  # more bugs, a wave (0.05 until 2026-12-02) (was 15% a LAP of the stage's wave list)
const COUNT_MAX := 3.0         # never more than this many times a wave's own count
const BOSS_EVERY := 10
const MILE := 5                # a milestone every this many waves

static func hp(k: int) -> float:
	k = maxi(k, 0)
	return (1.0 + HP_STEP * k) * pow(HP_LATE, maxi(k - LATE_FROM, 0))

static func count(k: int) -> float:
	return minf(1.0 + COUNT_STEP * maxi(k, 0), COUNT_MAX)

# the boss that closes wave k (0-based), or [] when that wave has none: [id, young?]
static func boss_at(stage: int, k: int) -> Array:
	if k <= 0 or (k + 1) % BOSS_EVERY != 0:
		return []
	var fams := clampi(StageData.area_index(stage) + 1, 1, StageData.FAMILY_BOSS.size())
	var n := (k + 1) / BOSS_EVERY - 1
	var fam := (n / 2) % fams
	var young := n % 2 == 0
	return [String(StageData.FAMILY_BOSS[fam][0 if young else 1]), young]

# wave k of the climb, from the stage's own wave list
static func wave(stage: int, k: int) -> Array:
	var src: Array = StageData.waves(stage)
	var body: Array = []
	for w in src:
		var has_boss := false
		for spec in w:
			if StageData.is_boss(String(spec[0])):
				has_boss = true
		if not has_boss:
			body.append(w)
	if body.is_empty():
		body = src
	var out: Array = []
	for spec in body[k % body.size()]:
		if StageData.is_boss(String(spec[0])):
			continue
		out.append([spec[0], int(ceil(int(spec[1]) * count(k)))])
	var b := boss_at(stage, k)
	if not b.is_empty():
		out.append([String(b[0]), 1])
	return out

static func paid(save: Dictionary) -> int:
	var h = save.get("horde", {})
	return maxi(int(h.get("paid", 0)), 0) if typeof(h) == TYPE_DICTIONARY else 0

# the numbers of the Horde sheet: runs played and the most kills in one run (counted from 2026-11-27)
static func stats(save: Dictionary) -> Dictionary:
	var h = save.get("horde", {})
	if typeof(h) != TYPE_DICTIONARY:
		h = {}
	return {"runs": maxi(int(h.get("runs", 0)), 0), "kills": maxi(int(h.get("kills", 0)), 0)}

# what the milestone at wave `m` pays the first time: more the further up, an Epic key at every twentieth
static func mile_reward(m: int) -> Dictionary:
	var r := {"crystals": 5 + 5 * (m / MILE)}
	if m % 20 == 0:
		r["key_e"] = 1
	else:
		r["key_u"] = 1
	return r

static func next_mile(save: Dictionary) -> int:
	return (paid(save) / MILE + 1) * MILE

# settle a run that CLEARED `cleared` waves: pays every milestone reached for the first time.
# Returns {"reward", "miles"} (reward {} when none was new)
static func finish(save: Dictionary, cleared: int, kills: int = 0) -> Dictionary:
	var p := paid(save)
	var st := stats(save)
	var reward := {}
	var miles := 0
	var m := (p / MILE + 1) * MILE
	while m <= cleared:
		var mr := mile_reward(m)
		for k in mr:
			reward[k] = int(reward.get(k, 0)) + int(mr[k])
		p = m
		miles += 1
		m += MILE
	save["horde"] = {"paid": p, "runs": int(st.runs) + 1, "kills": maxi(int(st.kills), kills)}
	if miles > 0:
		Progress.grant(save, reward)
	return {"reward": reward, "miles": miles}
