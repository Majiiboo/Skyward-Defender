class_name Horde
extends RefCounted
# HORDE, THE CLIMB (Rudy 2026-11-26: "Horde: a steeper climb and milestone rewards"). Endless waves, every wave
# clearly tougher AND bigger than the one before, and past LATE_FROM the health compounds, so a run is a climb of
# some minutes that ends: the wave you reach is the score.
#   a BOSS every BOSS_EVERY waves: the young boss, then the grown one, of each enemy family you have met,
#   in campaign order, round and round.
#   COINS for every wave cleared (battle, through the income dial), a barrel + a rotor per ten waves every run
#   (Materials.horde_drop; its Keycard is dropped by battle since 2026-12-02: a key every run, won or lost, was a
#   farm, REVIEW-economy-2.md), and the FIRST time you reach each milestone (every MILE waves) crystals and a key.
# Not a trial (battle `horde`): it pays like a fight, but gives no stars and opens no stage.
# THE PAGE (mode_page.gd _horde since 2026-12-07; it was the sheet modes.gd _horde_sheet, Rudy 2026-11-27): tapping Horde opens your best wave, the prize track, three
# numbers and START. No continue: a run always starts fresh, that is the mode.
#
# GROWS WITH YOU (LONGEVITY-MAP.md item 5, 2026-12-04; REVIEW-fz-modes.md). Until then the bugs were built from
# your OWN best stage (its wave list, its bug health), so a better kit met tougher bugs and the climb stayed flat
# (measured: a stage-20 kit reached wave 31, a stage-60 kit wave 33). Now:
#   ONE SCALE FOR EVERYONE. Wave k is as tough for every player: the role counts of SCALE_STAGE's waves, its bug
#   health (battle sets `scale` at the start of the fight: SCALE_STAGE's bug health over your stage's, so your
#   planet's other dials do not move it) times the climb. Your KIT decides how high you get, so a stronger kit
#   climbs higher, and every kit gain after stage 60 still shows as waves.
#   WHO comes is still yours: the bugs of each family you have met take turns, FAM_SPAN waves each, in the
#   order their bosses close the waves (boss_at).
#   A START THAT FITS YOUR KIT (start_wave): a strong player does not wade through waves his kit kills in a blink.
#   The run starts at the highest milestone where the bugs are no tougher than START_K of your own campaign bugs,
#   or START_GAP waves under your best on this scale (at most BEST_LIFT above the first), whichever is higher. The wave number stays the true one
#   (the score and the milestones count it), the coins and drops of a run count only the waves you fought.
#   PRIZES THAT KEEP COMING: the milestone ladder has no end; past LATE_PRIZE_FROM every tenth wave adds a Recruit
#   Beacon and every twentieth a Hero Core (the parts a post-60 player is short of).
#   RECORDS: bests set before this change were set against bugs of the player's own stage, so they cannot be
#   compared. The best on this scale lives in "horde" {"best", "score", "v": 2} and starts empty; the old
#   top-level "best_horde" is kept as the all-time number of waves FOUGHT in one run (never lowered: achievements
#   and "played" read it; a run that starts further up counts only the waves it fought).
#   Below SCALE_STAGE (Horde opens at stage 12) a player meets his own stage (scale_stage), as before the change.
# Save "horde": {"paid": the furthest milestone paid, "runs": runs played, "kills": the most kills in one run,
# "best": the best wave on this scale, "score": the best score on it, "v": 2}.

static var HP_STEP := 0.05     # bug health, a wave (0.08 until 2026-12-02 modes re-check, REVIEW-modes-2.md; was 0.04 before that); dials for the simulator: SIM_HORDE="step,late,count,from"
static var HP_LATE := 1.10     # and from LATE_FROM this much again, wave on wave (1.18 until 2026-12-02 modes re-check: after difficulty pass 2 a run lasted 4-5.5 min; was 1.09 until 2026-11-30: a stage-60 kit climbed for 21 minutes; REVIEW-modes-jobs.md)
static var LATE_FROM := 8      # (was 6 until 2026-12-02)
static var COUNT_STEP := 0.03  # more bugs, a wave (0.05 until 2026-12-02) (was 15% a LAP of the stage's wave list)
const COUNT_MAX := 3.0         # never more than this many times a wave's own count
const BOSS_EVERY := 10
const MILE := 5                # a milestone every this many waves

# ---- GROWS WITH YOU (LONGEVITY-MAP.md item 5) ----
const V := 2                   # the scale's version in the save ("horde".v); a best from before it is not shown
static var SCALE_STAGE := 20   # the one strength every Horde is built at (role counts and bug health of this stage); SIM_HORDE_SCALE
static var START_K := 0.75     # the run starts where a bug has at most this share of the health of your own campaign bugs; SIM_HORDE_START_K
static var START_GAP := 30     # or this many waves under your best on this scale (whichever is higher); SIM_HORDE_GAP
static var BEST_LIFT := 10     # but the best lifts the start at most this many waves above the stage's own start: a run starts with no
							   # cards, and a start 20 under the best was lost in its first waves (measured, REVIEW-fz-modes.md); SIM_HORDE_LIFT
const FAM_SPAN := 20           # each family you have met holds the sky this many waves (its young boss closes its 10th, its grown one its 20th)
const LATE_PRIZE_FROM := 40    # milestones from this wave also pay a Recruit Beacon every 10 waves and a Hero Core every 20
static var scale := 1.0        # set by battle at the start of every fight (_fz_modes_start): the scale over your stage's bug health; 1 outside Horde

# the stage whose strength a Horde fight is built at for a player whose fight is built at `stage`: SCALE_STAGE, but
# never above his own (review 2026-12-04: Horde opens at stage 12, and a stage-12 to 19 player was met by stage-20
# bugs, about 1.14x his own health and fuller waves, at the moment the mode is new). Below SCALE_STAGE he meets his
# own stage as before the change; from SCALE_STAGE on everyone meets the same scale.
static func scale_stage(stage: int) -> int:
	return clampi(stage, 1, SCALE_STAGE)

# the climb alone: how much tougher wave k (0-based) is than the scale's own bugs
static func climb(k: int) -> float:
	k = maxi(k, 0)
	return (1.0 + HP_STEP * k) * pow(HP_LATE, maxi(k - LATE_FROM, 0))

# what battle multiplies a Horde bug's health by: the climb on the one scale (`scale` is set for the fight)
static func hp(k: int) -> float:
	return scale * climb(k)

static func count(k: int) -> float:
	return minf(1.0 + COUNT_STEP * maxi(k, 0), COUNT_MAX)

# the families you have met (1 = the Hive only): every planet you reached adds its own
static func families(stage: int) -> int:
	return clampi(StageData.area_index(stage) + 1, 1, StageData.FAMILY_BOSS.size())

# the boss that closes wave k (0-based), or [] when that wave has none: [id, young?]
static func boss_at(stage: int, k: int) -> Array:
	if k <= 0 or (k + 1) % BOSS_EVERY != 0:
		return []
	var n := (k + 1) / BOSS_EVERY - 1
	var fam := (n / 2) % families(stage)
	var young := n % 2 == 0
	return [String(StageData.FAMILY_BOSS[fam][0 if young else 1]), young]

# the family whose bugs fill wave k: the one whose bosses close this stretch of waves
static func family_at(stage: int, k: int) -> int:
	return (maxi(k, 0) / FAM_SPAN) % families(stage)

# wave k of the climb: the role counts of the scale's stage (StageData.role_waves: no family, no boss), given to
# the family of this stretch (tougher families send fewer: StageData.FAMILY_COUNT), grown by count(k), and the boss
static func wave(stage: int, k: int) -> Array:
	var src: Array = StageData.role_waves(scale_stage(stage))
	var fam := family_at(stage, k)
	var out: Array = []
	for spec in src[maxi(k, 0) % src.size()]:
		var role := String(spec[0])
		var n := int(ceil(int(spec[1]) * count(k)))
		var u := StageData.family_unit_at(fam, role, stage) if fam > 0 else role
		if u == "" or u == role:   # the Hive, or a bug of this family you have not met yet: the Hive's own
			out.append([role, n])
		else:
			out.append([u, maxi(roundi(n * float(StageData.FAMILY_COUNT[fam])), 1)])
	var b := boss_at(stage, k)
	if not b.is_empty():
		out.append([String(b[0]), 1])
	return out

# the stage a Horde fight is built at (his planet, pay and hits; battle _load does the same): his best Standard stage
static func stage_of(save: Dictionary) -> int:
	return clampi(int(save.get("stage_unlocked", 1)) - 1, 1, StageData.MAX_STAGE)

# where a run starts (0-based wave index; 0 = the first wave): the higher of a start that fits your stage's bugs
# and START_GAP under your best on this scale, at a milestone. `stage` = the stage the fight is built at.
static func start_wave(save: Dictionary, stage: int) -> int:
	var own: float = StageData.hp_mult(stage, false) / StageData.hp_mult(scale_stage(stage), false)   # your campaign bugs, in the scale's units
	var kit := 0
	var k := MILE
	while k < 400 and climb(k) <= START_K * own:
		kit = k
		k += MILE
	var by_best := mini(((best(save) - START_GAP) / MILE) * MILE, kit + BEST_LIFT)
	return maxi(maxi(kit, by_best), 0)

static func _h(save: Dictionary) -> Dictionary:
	var h = save.get("horde", {})
	return h if typeof(h) == TYPE_DICTIONARY else {}

static func paid(save: Dictionary) -> int:
	return maxi(int(_h(save).get("paid", 0)), 0)

# the best wave REACHED on this scale (0 = none yet; a best from before the scale is not counted)
static func best(save: Dictionary) -> int:
	var h := _h(save)
	return maxi(int(h.get("best", 0)), 0) if int(h.get("v", 1)) >= V else 0

static func best_score(save: Dictionary) -> int:
	var h := _h(save)
	return maxi(int(h.get("score", 0)), 0) if int(h.get("v", 1)) >= V else 0

# the numbers of the Horde sheet: runs played and the most kills in one run (counted from 2026-11-27)
static func stats(save: Dictionary) -> Dictionary:
	var h := _h(save)
	return {"runs": maxi(int(h.get("runs", 0)), 0), "kills": maxi(int(h.get("kills", 0)), 0)}

# what the milestone at wave `m` pays the first time: more the further up, an Epic key at every twentieth; past
# LATE_PRIZE_FROM a Recruit Beacon every tenth wave and a Hero Core every twentieth (no end: the ladder goes on)
static func mile_reward(m: int) -> Dictionary:
	var r := {"crystals": 5 + 5 * (m / MILE)}
	if m % 20 == 0:
		r["key_e"] = 1
	else:
		r["key_u"] = 1
	if m >= LATE_PRIZE_FROM and m % 10 == 0:
		r["beacon"] = 1
	if m >= LATE_PRIZE_FROM and m % 20 == 0:
		r["herocore"] = 1
	return r

static func next_mile(save: Dictionary) -> int:
	return (paid(save) / MILE + 1) * MILE

# a run REACHED wave `reached` (1-based) with `score`, having started at wave index `from` (Horde.start_wave): keeps
# the best on this scale and the all-time numbers (never lowered). The all-time "best_horde" counts the waves the run
# actually FOUGHT (reached - from), so the achievement "Survive 20 waves" and "played" mean what they say when a
# strong kit starts further up (review 2026-12-04; a run from wave 1 counts as before). Returns true for a new best
# on this scale.
static func record(save: Dictionary, reached: int, score: int, from: int = 0) -> bool:
	var h := _h(save).duplicate()
	# (a run that started further up and fell in that very wave cleared nothing of its own: no best, no NEW BEST;
	# overnight modes review, finding 5. A run from wave 1 counts as before)
	var nb := reached > best(save) and (from <= 0 or reached > from + 1)
	if int(h.get("v", 1)) < V:   # the first run on this scale: the old best stays only as the all-time number
		h["best"] = 0
		h["score"] = 0
		h["v"] = V
	if nb:
		h["best"] = reached
	h["score"] = maxi(int(h.get("score", 0)), score)
	save["horde"] = h
	save["best_horde"] = maxi(int(save.get("best_horde", 0)), maxi(reached - maxi(from, 0), 0))
	save["best_horde_score"] = maxi(int(save.get("best_horde_score", 0)), score)
	return nb

# settle a run that CLEARED `cleared` waves (the true wave number, whatever wave it started at): pays every
# milestone reached for the first time. Returns {"reward", "miles"} (reward {} when none was new). `from` = the wave
# index it started at (Horde.start_wave): a run that cleared no wave past it pays no milestone; the skipped ones wait
# for a run that clears one (overnight modes review, finding 5)
static func finish(save: Dictionary, cleared: int, kills: int = 0, from: int = 0) -> Dictionary:
	var p := paid(save)
	var st := stats(save)
	var reward := {}
	var miles := 0
	var m := (p / MILE + 1) * MILE
	while m <= cleared and cleared > maxi(from, 0):
		var mr := mile_reward(m)
		for k in mr:
			reward[k] = int(reward.get(k, 0)) + int(mr[k])
		p = m
		miles += 1
		m += MILE
	var h := _h(save).duplicate()
	h["paid"] = p
	h["runs"] = int(st.runs) + 1
	h["kills"] = maxi(int(st.kills), kills)
	save["horde"] = h
	if miles > 0:
		Progress.grant(save, reward)
	return {"reward": reward, "miles": miles}
