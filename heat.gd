class_name Heat
extends RefCounted
# HEAT ON CLEARED PLANETS (LONGEVITY-MAP.md item 6, Rudy 2026-12-04: "yes to all", first in the freeze).
# A dial 1..MAX on every planet whose ten stages are all cleared, once the Campaign is done (OPEN_TOP). Any stage of that planet can be played at the
# planet's chosen Heat (Campaign > the planet's banner, or the stage sheet); a Heat fight is the same stage with:
#   MORE BUGS: COUNT_STEP more a step on top of the crowd, and the crowd itself read at the Heat's "like stage"
#     (battle _crowd), so a planet-1 stage at Heat brings a late-game crowd.
#   TOUGHER BUGS BY THE STAGE SCALING (StageData.hp_mult, never harder hits): their health is the health of the
#     "like stage" (like_stage): CATCH of the way from this stage to YOUR best cleared stage at Heat MAX, plus
#     LIFT stages a step. It grows with the player (works past stage 60: hp_mult keeps climbing there).
#   A TWIST from some steps (TWISTS: existing Promotion.MODS disadvantages, no new hit damage). A Heat fight has
#     no daily stage twist; its own twists are fixed, so a step is the same fight every day.
#   MORE PAY: coins and parts x pay(h) (the stage's own income dial, then this).
# CLEARING a step = beating the planet's BOSS stage (its 10th) at it. That opens the next step and pays the step's
# FIRST-CLEAR reward once (FIRST). Heat 5 and Heat 10 cleared = the planet's two badges (BADGES; placeholder
# pictures: the silver and gold trophy icons until Luna paints the Heat badges).
# AUTO plays it as any fight; the balance simulator sets it with SIM_HEAT (tools/balance_sim.gd).
# Save "heat" = {"<planet index>": {"best": highest step cleared, "pick": the step chosen (0 = off)}}.
# First numbers (2026-12-04), for the big balance pass: REVIEW-fz-heat.md has what they measured.

const MAX := 10
const PLANET_STAGES := 10          # stages a planet (Campaign 100 keeps ten a planet)
const COUNT_STEP := 0.06           # bugs a step on top of the crowd (Heat 10 = +60%)
const LIFT := 1.0                  # stages of bug health a step on top of the catch-up
const CATCH := 1.0                 # at Heat MAX the bugs are as tough as your best stage (+ LIFT x MAX)
const PAY_STEP := 0.1              # coins and parts +10% a step (Heat 10 = x2)
const TWISTS := {3: "swift_bugs", 6: "double_spit", 9: "weak_shield"}   # from this step on (Promotion.MODS ids)
const BADGES := [5, 10]
# THE FIRST CLEAR OF EACH STEP, once a planet (sized to the post-60 economy, LONGEVITY-MAP.md section 12: the endless
# Expedition pays up to ~21 beacons and ~14 Hero Cores a week; one planet's whole ladder = 23 beacons, an Epic-tagged
# one, 10 Hero Cores, 4 Uncommon and 3 Epic Keycards; all six planets = 138 beacons and 60 Hero Cores over months)
const FIRST := [
	{"beacon": 1},
	{"beacon": 1, "key_u": 1},
	{"beacon": 2, "herocore": 1},
	{"beacon": 2, "key_u": 1},
	{"beacon": 3, "herocore": 2, "key_e": 1},
	{"beacon": 2, "herocore": 1},
	{"beacon": 2, "key_u": 2},
	{"beacon": 3, "herocore": 2},
	{"beacon": 3, "herocore": 1, "key_e": 1},
	{"beacon": 4, "beacon_e": 1, "herocore": 3, "key_e": 1},
]
const COL := Color(1.0, 0.52, 0.22)   # the Heat colour on the menus (ember orange)
# HEAT OPENS AFTER THE CAMPAIGN (review fix, 2026-12-04): its first-clear rewards are meant for after stage 60
# (LONGEVITY-MAP.md section 3: weeks 11-21), and the like stage follows your best stage, so an early opening paid
# the whole ladder in the first days and made waiting harder. A cleared planet shows Heat once your best cleared
# stage reaches OPEN_TOP. A literal 60 (not StageData.MAX_STAGE): Campaign 100 must not push the door back.
const OPEN_TOP := 60

# the balance simulator's dial (SIM_HEAT): -1 = off (the save decides)
static var SIM: int = int(OS.get_environment("SIM_HEAT")) if OS.get_environment("SIM_HEAT") != "" else -1

static func planets() -> int:
	return StageData.AREAS.size()

static func planet_of(stage: int) -> int:
	return StageData.area_index(stage)

static func boss_stage(a: int) -> int:
	return (a + 1) * PLANET_STAGES

# the highest stage cleared (past the last planet it keeps counting: Campaign 100 later)
static func top(save: Dictionary) -> int:
	return maxi(int(save.get("stage_unlocked", 1)) - 1, 0)

# Heat is open after the Campaign (OPEN_TOP), the same for every planet
static func open(save: Dictionary) -> bool:
	return DevTools.on or top(save) >= OPEN_TOP

# every stage of planet a cleared and Heat open (dev mode: every planet)
static func cleared(save: Dictionary, a: int) -> bool:
	if a < 0 or a >= planets():
		return false
	return DevTools.on or (open(save) and top(save) >= boss_stage(a))

static func _state(save: Dictionary, a: int) -> Dictionary:
	var h = save.get("heat", {})
	if typeof(h) != TYPE_DICTIONARY:
		return {}
	var p = h.get(str(a), {})
	return p if typeof(p) == TYPE_DICTIONARY else {}

static func best(save: Dictionary, a: int) -> int:
	return clampi(int(_state(save, a).get("best", 0)), 0, MAX)

static func pick(save: Dictionary, a: int) -> int:
	return clampi(int(_state(save, a).get("pick", 0)), 0, top_pick(save, a))

# the highest step that may be picked: one past the best cleared
static func top_pick(save: Dictionary, a: int) -> int:
	if not cleared(save, a):
		return 0
	return mini(clampi(int(_state(save, a).get("best", 0)), 0, MAX) + 1, MAX)

static func _put(save: Dictionary, a: int, key: String, v: int) -> void:
	var h = save.get("heat", {})
	if typeof(h) != TYPE_DICTIONARY:
		h = {}
	var p = h.get(str(a), {})
	if typeof(p) != TYPE_DICTIONARY:
		p = {}
	p[key] = v
	h[str(a)] = p
	save["heat"] = h

static func set_pick(save: Dictionary, a: int, n: int) -> int:
	var v := clampi(n, 0, top_pick(save, a))
	_put(save, a, "pick", v)
	return v

# the Heat this fight is played at: the planet's pick on a cleared planet (the simulator: SIM_HEAT)
static func for_fight(save: Dictionary, stage: int) -> int:
	if SIM >= 0:
		return clampi(SIM, 0, MAX)
	var a := planet_of(stage)
	return pick(save, a) if cleared(save, a) else 0

# ------------------------------------------------------------------ what a step does

# the stage whose toughness the bugs carry
static func like_stage(stage: int, h: int, top_stage: int) -> float:
	if h <= 0:
		return float(stage)
	var k := float(clampi(h, 0, MAX)) / float(MAX)
	return float(stage) + float(maxi(top_stage - stage, 0)) * CATCH * k + LIFT * float(h)

# bug health against the plain stage
static func hp(stage: int, h: int, top_stage: int) -> float:
	if h <= 0:
		return 1.0
	return StageData.hp_mult(roundi(like_stage(stage, h, top_stage)), false) / maxf(StageData.hp_mult(stage, false), 0.001)

# bugs on top of the crowd
static func count(h: int) -> float:
	return 1.0 + COUNT_STEP * float(maxi(h, 0))

# coins and parts
static func pay(h: int) -> float:
	return 1.0 + PAY_STEP * float(maxi(h, 0))

# the twists in force at step h (Promotion.MODS ids)
static func mods(h: int) -> Array:
	var out: Array = []
	for at in TWISTS:
		if h >= int(at):
			out.append(String(TWISTS[at]))
	return out

static func first_reward(h: int) -> Dictionary:
	if h < 1 or h > MAX:
		return {}
	return Dictionary(FIRST[h - 1]).duplicate()

# the badge picture of step 5 / 10. PLACEHOLDERS: the silver and gold trophies until Luna paints the Heat badges
# (icons/heat_badge_5.png, icons/heat_badge_10.png are picked up as soon as they exist)
static func badge_icon(step: int) -> String:
	var own := "heat_badge_%d" % (MAX if step >= MAX else 5)
	if ResourceLoader.exists("res://icons/%s.png" % own):
		return own
	return "trophy_gold" if step >= MAX else "trophy_silver"

# 0, 1 or 2 badges on planet a
static func badges(save: Dictionary, a: int) -> int:
	var n := 0
	for b in BADGES:
		if best(save, a) >= int(b):
			n += 1
	return n

# ------------------------------------------------------------------ the end of a Heat fight

# a WON fight at step h on `stage`: the boss stage of its planet clears the step the first time (best + 1), pays its
# reward into the save (Progress.grant) and returns {"step", "reward", "badge"}; anything else returns {}
static func won(save: Dictionary, stage: int, h: int) -> Dictionary:
	if h <= 0 or StageData.boss_kind(stage) != "boss":
		return {}
	var a := planet_of(stage)
	if not cleared(save, a) or h != best(save, a) + 1:
		return {}
	if top(save) < maxi(OPEN_TOP, boss_stage(a)):
		return {}   # cleared only by dev mode's switch: no step and no FIRST reward kept (they would outlive dev mode)
	_put(save, a, "best", h)
	# the pick STAYS (review fix): a step clear used to move it to h + 1, so the next replay of any stage of the planet
	# (a quest, stars, Home PLAY) was one step harder without the player choosing it. The next step is now open on
	# the Heat sheet's +, and only the player moves it.
	var rw := first_reward(h)
	Progress.grant(save, rw)
	return {"step": h, "reward": rw, "badge": BADGES.has(h)}

# a short line for a step: "Stage 45 toughness" (the sheet)
static func like_text(stage: int, h: int, top_stage: int) -> String:
	return "Like stage %d" % roundi(like_stage(stage, h, top_stage))
