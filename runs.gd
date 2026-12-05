class_name Runs
extends RefCounted
# EXPEDITION: the run (2026-11-10; IDEAS-overhaul.md 1, Rudy: "yes, start it"). Instead of one
# stage and back to Home, a RUN is STEPS stops across one planet. What you build carries from stop
# to stop: the power cards, the hero's health, the base's shield and hull. Lose a fight and the run
# is over; you keep the coins you picked up and collect a reward for how far you got. Beating the
# boss opens the next planet's expedition.
# THE STAR ROUTE (2026-11-26, Rudy: "a traveller mode ... stepping stones ... choose which path to
# take"): the stops are PLATFORMS on a branching map made once from the run's seed (run.map): a start
# platform, STEPS - 1 rows of one to four platforms (a different LAYOUT every run; see THE MAP) and
# one boss platform. A platform links straight up its lane and, at a few places, across to the lane
# beside it; from where he stands the hero may fly only along a link. Kinds: fight, elite fight (a
# win pays an ELITE PRIZE), healing station (rest; ONE a map), supply cache, field works, signal
# beacon (card: one of three power cards, carried like a card picked in a fight), boss.
# Each planet has ROUTES routes (I, II, III), each opened by winning the one before: tougher bugs,
# more coins and keys. Winning Route I opens the next planet (as before).
# It is a MODE beside the campaign (battle `run_mode`, counted as a trial: no stars, no stage unlocks).
# Save "run": the state below. Save "runs_won": {"<planet>": wins of Route I, "<planet>_<route>": wins}.

# THE LADDER (2026-11-27, Rudy: "the purpose of an expedition is to reach the last platform, where the
# biggest wave and the boss wait"; "when you beat it, you beat it"). The mode is a LADDER OF NAMED
# EXPEDITIONS that never ends (exp_name): exactly ONE is open, the next not yet beaten; a beaten one is
# ticked and cannot be entered again; the next opens NEXT_OPENS_HOURS after the win. An expedition is
# SEVERAL STAGES (stages_of: 3, 4 or 5), each ONE BOARD of ROWS rows of stops ending in a FINAL
# PLATFORM (the biggest wave and a boss). Win it and he flies on to the next stage: a new board, a new
# roll (next_stage). Everything carries: cards, health, shield, hull, field works, retreats, lives.
# WHO HE FACES IS RANDOM (run.fams / run.fams2: a lead enemy family a stage, a second one from
# expedition SECOND_FROM); HOW TOUGH IT IS comes from the expedition (diff_stage, step_hp), never from
# the family. THREE LIVES and a CLOCK (ATTEMPT_HOURS from the start). Out of lives or time, or
# abandoned: the attempt is over, the expedition locks for LOCK_HOURS and reopens re-rolled.
# Rewards are first-clear only (prize); a failed attempt pays coins by stages cleared.
# Save "exped": {"done": expeditions beaten, "next_at": unix when the next opens, "lock_at": unix until
# the open one is locked}. Save "run": the attempt under way. Save "runs_won" {"e<n>": 1} feeds the
# "Win an Expedition" trophy (and its old planet keys are read once, by migrate). No planet is named
# anywhere in the mode; the old Routes I / II / III are gone (ROUTE_* stay only as unused dials).
const RUN_FROM := 15         # opens once this stage is cleared (was 5: modes spaced out, Rudy 2026-12-02)
const ROWS := 4              # rows of stops on a board before its final platform
const STEPS := ROWS + 1      # stops on a board; the last one is the final platform
const NEXT_OPENS_HOURS := 24 # the next expedition opens this long after a win (48, 72, 168: the ladder reads well at any)
const ATTEMPT_HOURS := 24    # an attempt must be finished within this, counted from when it STARTED (Rudy 2026-11-27: "if after the 24 hours you still do not beat it, it resets completely")
const SECOND_FROM := 3       # from this expedition on a stage also rolls a second enemy family
const KINDS := {
	"start":  {"name": "Landing pad", "text": "Where the route begins", "icon": "ic_base", "col": Color(0.6, 0.68, 0.8)},
	"fight":  {"name": "Fight", "text": "A short battle. Win: a card", "icon": "role_striker", "col": Color(0.31, 0.88, 1.0)},
	"elite":  {"name": "Elite fight", "text": "Tougher enemies. Win: pick two cards", "icon": "ic_elite", "col": Color(0.71, 0.55, 1.0)},
	"champ":  {"name": "Champion", "text": "A mini-boss. Win: a Legendary card", "icon": "ic_elite", "col": Color(1.0, 0.36, 0.3)},
	"rest":   {"name": "Healing station", "text": "Mend the hero or the base", "icon": "st_hp", "col": Color(0.44, 0.94, 0.72)},
	"supply": {"name": "Supply cache", "text": "Take one of two", "icon": "ic_chest_u", "col": Color(1.0, 0.78, 0.27)},
	"works":  {"name": "Field works", "text": "Build an upgrade onto the base", "icon": "ic_base", "col": Color(0.55, 0.8, 1.0)},
	"card":   {"name": "Signal beacon", "text": "A free card: take one of three", "icon": "st_xp", "col": Color(1.0, 0.56, 0.78)},
	"boss":   {"name": "Final platform", "text": "The biggest wave and a boss", "icon": "ic_trial", "col": Color(1.0, 0.4, 0.45)},
}
const WAVES := {"fight": 4, "elite": 5, "champ": 3, "boss": 3}   # (a champion: three short waves, then its mini-boss arrives with a last one)
static var ELITE_HP := 1.5          # with the Expedition cards (2026-11-27): an elite is met with the few cards the platforms have paid, not a stage s worth (was 2.7 when cards were picked inside the fights)
# what a supply cache offers on the map (two of these). HEALING IS RARE (2026-11-27): the two mending
# offers are PARTIAL (they were "to full") and a cache never offers both of them: the one Healing
# station stays the only big mend on a route.
const CACHE_HEAL := 0.25     # Medkit: this share of the hero's health back
const CACHE_PATCH := 0.2     # Repair crew: this share of the shield and of the hull back
const REST_HP := 0.4         # the Healing station
const REST_BASE := 0.3
const CACHE := {
	"heal":    {"name": "Medkit", "text": "Hero +25% health", "icon": "st_hp"},
	"patch":   {"name": "Repair crew", "text": "Shield and hull +20%", "icon": "st_def"},
	"refresh": {"name": "Spare deck", "text": "+2 card refreshes", "icon": "ic_pack"},
	"coins":   {"name": "Bounty", "text": "A purse of coins", "icon": "ic_coin"},
}

# ROUTES PER WORLD: Route I is the Expedition as it was; II and III are the same planet with tougher
# bugs (ROUTE_HP on top of step_hp), a danger lane that opens with an elite more often, and more coins and keys at the
# end. Crystals are NOT scaled (the economy review flagged Expedition crystals; Rudy decides).
const ROUTES := 1              # (the Routes I / II / III are gone; the generator s tables keep their first row)
const ROUTE_NAMES := ["I", "II", "III"]
const ROUTE_HP := [1.0, 1.35, 1.75]
const ROUTE_COINS := [1.0, 1.5, 2.0]

static func route_of(_run: Dictionary) -> int:
	return 0   # (the routes are gone: every board is made by the first row of the old tables)

# ------------------------------------------------------------------ THE LADDER
# twelve names of our own, then a generator that never ends: an adjective and a noun by the number,
# no pair again within 400 expeditions
const NAMES := ["Quiet Threshold", "Ember Crossing", "Hollow Meridian", "Glass Horizon", "Iron Lullaby", "Drifting Lantern",
	"Broken Compass", "Pale Furnace", "Silent Armada", "Storm Ledger", "Last Lighthouse", "Zero Parallel"]
const NAME_A := ["Amber", "Distant", "Sunken", "Burning", "Frozen", "Wandering", "Shattered", "Golden", "Nameless", "Waking",
	"Crimson", "Patient", "Hidden", "Restless", "Ashen", "Bright", "Lonely", "Thunder", "Velvet", "Faded"]
const NAME_B := ["Passage", "Beacon", "Tide", "Anchor", "Reckoning", "Harbour", "Signal", "Vigil", "Descent", "Frontier",
	"Mirror", "Orbit", "Chorus", "Bastion", "Wake", "Summit", "Drift", "Verdict", "Garden", "Engine"]

static func exp_name(n: int) -> String:
	if n <= NAMES.size():
		return String(NAMES[maxi(n, 1) - 1])
	var p := ((n - NAMES.size() - 1) * 37) % (NAME_A.size() * NAME_B.size())   # 37 shares no factor with 400: every pair once before any repeats
	return "%s %s" % [String(NAME_A[p % NAME_A.size()]), String(NAME_B[p / NAME_A.size()])]

static func exp_title(n: int) -> String:
	return "Expedition %d  ·  %s" % [n, exp_name(n)]

static func stages_of(n: int) -> int:
	return 3 if n <= 3 else (4 if n <= 8 else 5)

static func _exped(save: Dictionary) -> Dictionary:
	var e = save.get("exped", {})
	return e if typeof(e) == TYPE_DICTIONARY else {}

# how many expeditions are beaten; the one open is the next
static func done(save: Dictionary) -> int:
	return maxi(int(_exped(save).get("done", 0)), 0)

static func open_n(save: Dictionary) -> int:
	return done(save) + 1

# EACH EXPEDITION WAITS FOR ITS CAMPAIGN STAGE (2026-12-02): the re-tune (REVIEW-expedition-retune.md) is measured with
# the kit a player has at these stages; a player who took one a day after the last met a wall from expedition 3. So
# expedition n opens once campaign stage OPEN_AT[n - 1] is reached (the same table as tools/dev/expedition_sim.gd FAIR_STAGE).
const OPEN_AT := [16, 20, 24, 27, 31, 35, 38, 42, 46, 50, 54, 58]

static func open_stage(n: int) -> int:
	return int(OPEN_AT[clampi(n - 1, 0, OPEN_AT.size() - 1)]) if n <= OPEN_AT.size() else int(OPEN_AT[OPEN_AT.size() - 1])

# RECOMMENDED PLAYER LEVEL (Rudy 2026-12-05, SETTLED-2026-12-05.md "Rudy's answers"): NOTHING SCALES TO THE PLAYER.
# Every expedition keeps its fixed difficulty (DIFF, diff_stage); from expedition 2 on it only SHOWS the player level
# it is meant for, so he knows what to aim for. He may still try it, and win it, below that: no warning, no block.
# "Player level" = the pilot level, the number Home's avatar shows as YOUR level (Turrets.pilot_level of pilot_xp).
# HOW THE TABLE WAS MADE (REVIEW-expedition-reclevel.md): each expedition is tuned against the kit of campaign stage
# OPEN_AT (REVIEW-expedition-retune.md). tools/dev/economy_check.gd's REGULAR test player (one sitting a day) has this
# pilot level when he reaches that stage (between his days, read straight), rounded to 5. Three expeditions that
# kit won only about half the time or less (9, 11, 12) read the level of a few stages later (49, 57, 60), and 10 is
# put one step above 9. Expedition 1 is the intro: 0 = no recommendation. Past the table: REC_LV_STEP an expedition.
# Re-derive after the balance pass (the pilot level a stage brings moves with the economy).
const REC_LV := [0, 25, 30, 35, 50, 55, 60, 70, 85, 90, 105, 115]
const REC_LV_STEP := 5

static func rec_level(n: int) -> int:
	if n < 1:
		return 0
	if n <= REC_LV.size():
		return int(REC_LV[n - 1])
	return int(REC_LV[-1]) + REC_LV_STEP * (n - REC_LV.size())

static func player_level(save: Dictionary) -> int:
	return Turrets.pilot_level(int(save.get("pilot_xp", 0)))

static func rec_met(save: Dictionary, n: int) -> bool:
	return player_level(save) >= rec_level(n)

# "Recommended Lv 25": the word quiet, the level in the number font, gold when his level meets it and soft red below.
# null for an expedition without one (the intro). `short` = the level alone ("Lv 25"), for a locked ladder row: there
# the level below his reads soft, not red (three red numbers on a calm page read as warnings; capture check 2026-12-05).
static func rec_tag(save: Dictionary, n: int, size_px: int = 15, short: bool = false) -> HBoxContainer:
	var lv := rec_level(n)
	if lv <= 0:
		return null
	var col: Color = UIKit.GOLD if rec_met(save, n) else (UIKit.SOFT if short else UIKit.RED)   # (a locked row ahead stays quiet below it)
	var h := HBoxContainer.new()
	h.name = "RecLv"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not short:
		var w := UIKit.label("Recommended", maxi(size_px - 2, 11), UIKit.SOFT)
		w.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(w)
	var t := UIKit.title("Lv %d" % lv, size_px, col)
	t.name = "Lv"
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	return h

static func stage_ok(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) >= open_stage(open_n(save))

# seconds until the open expedition can be entered: after a win it waits (wait_s), after a failed
# attempt it is locked (locked_s). Dev mode ignores both.
static func wait_s(save: Dictionary) -> int:
	return 0 if DevTools.on else maxi(int(_exped(save).get("next_at", 0)) - now(), 0)

static func locked_s(save: Dictionary, _planet: int = 0) -> int:
	return 0 if DevTools.on else maxi(int(_exped(save).get("lock_at", 0)) - now(), 0)

static func can_start(save: Dictionary) -> bool:
	return open(save) and active(save).is_empty() and wait_s(save) <= 0 and locked_s(save) <= 0 and stage_ok(save)

# "35 min", "21 h", "2 d 4 h": a wait of any length reads well
static func span_text(s: int) -> String:
	if s < 3600:
		return "%d min" % maxi((s + 59) / 60, 1)
	var h := (s + 1800) / 3600
	if h < 24:
		return "%d h" % h
	return ("%d d %d h" % [h / 24, h % 24]) if h % 24 > 0 else ("%d d" % (h / 24))

# begin the open expedition: a new attempt, re-rolled (layouts, families, fights)
static func start(save: Dictionary, rng: RandomNumberGenerator = null) -> Dictionary:
	var run := new_run(open_n(save), fresh_seed(save, 0, rng))
	save["run"] = run
	return run

# AN OLD SAVE (the planets and Routes I / II / III), once: Route I won on planet p = expedition p + 1
# beaten; a run under way in the old form is ended kindly (paid for the stops it cleared, no lock);
# the planet-keyed lockout is dropped. Returns what the old run paid ({} = nothing was under way).
static func migrate(save: Dictionary) -> Dictionary:
	var paid := {}
	var old = save.get("run", {})
	if typeof(old) == TYPE_DICTIONARY and old.has("planet") and not old.has("exp"):
		if not bool(old.get("claimed", false)):
			var n := int(old.get("cleared", 0))
			paid = {"coins": 120 * n * (int(old.get("planet", 0)) + 1)}
			if n >= 3:
				paid["key_u"] = 1
			if int(paid.coins) > 0:
				Progress.grant(save, paid)
			else:
				paid = {}
		save.erase("run")
	if not save.has("exped"):
		var won = save.get("runs_won", {})
		var best := 0
		if typeof(won) == TYPE_DICTIONARY:
			for p in StageData.AREAS.size():
				if int(won.get(str(p), 0)) > 0:
					best = p + 1
		save["exped"] = {"done": best, "next_at": 0, "lock_at": 0}
	save.erase("run_lock")
	return paid

# ------------------------------------------------------------------ WHO HE FACES, HOW TOUGH
# THE FAMILIES (StageData.FAMILY_ROLES: 0 hive, 1 scrap, 2 magma, 3 crystal, 4 plasma, 5 sentinel).
# Each stage of an expedition rolls a LEAD family (never the same twice running): its sky is the
# board's, its bosses are the stage's (its mini-boss before the last stage, its big boss on the last).
# From expedition SECOND_FROM a stage also rolls a SECOND family that takes second_share of each role.
const FAMILIES := 6
static func _roll_families(run: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed0", 1)) * 6007 + int(run.get("exp", 1)) * 211 + 13
	var fams: Array = []
	var fams2: Array = []
	var last := -1
	for s in int(run.get("stages", 3)):
		var f := rng.randi() % FAMILIES
		if f == last:
			f = (f + 1 + rng.randi() % (FAMILIES - 1)) % FAMILIES
		last = f
		fams.append(f)
		var g := (f + 1 + rng.randi() % (FAMILIES - 1)) % FAMILIES
		fams2.append(g if int(run.get("exp", 1)) >= SECOND_FROM else -1)
	run["fams"] = fams
	run["fams2"] = fams2

static func stage_i(run: Dictionary) -> int:
	return clampi(int(run.get("stage", 0)), 0, maxi(int(run.get("stages", 1)) - 1, 0))

static func last_stage(run: Dictionary) -> bool:
	return stage_i(run) >= int(run.get("stages", 1)) - 1

static func family(run: Dictionary) -> int:
	var f = run.get("fams", [])
	return clampi(int(f[stage_i(run)]), 0, FAMILIES - 1) if f is Array and stage_i(run) < f.size() else 0

static func family2(run: Dictionary) -> int:
	var f = run.get("fams2", [])
	return clampi(int(f[stage_i(run)]), -1, FAMILIES - 1) if f is Array and stage_i(run) < f.size() else -1

# the share of each role the second family takes: a quarter at first, half by expedition 10
static func second_share(run: Dictionary) -> float:
	if family2(run) < 0:
		return 0.0
	return lerpf(0.25, 0.5, clampf(float(int(run.get("exp", 1)) - SECOND_FROM) / float(10 - SECOND_FROM), 0.0, 1.0))

# THE CONTENT STAGE: the campaign stage whose SKY, hazard, element weakness and boss manners this
# fight borrows (the lead family's planet: its zone A before the last stage, its zone B on it). The
# fight's waves are NOT that stage's: fight_waves builds them. Its toughness is diff_stage's.
static func content_stage(run: Dictionary) -> int:
	return clampi(family(run) * 10 + (10 if last_stage(run) else 5), 1, StageData.MAX_STAGE)

static func boss_mini(run: Dictionary) -> bool:
	return not last_stage(run)

static func boss_id(run: Dictionary) -> String:
	return StageData.family_boss(family(run), boss_mini(run))

# THE CHAMPION'S MINI-BOSS (Rudy 2026-11-27: "a few short waves, and then there's a mini boss at the end ...
# one of the harder stages"): the young boss of the stage's SECOND family, or of another family the seed
# picks, so it is never the one waiting on the final platform.
static func champ_boss(run: Dictionary) -> String:
	var f := family2(run)
	if f < 0 or f == family(run):
		f = (family(run) + 1 + absi(int(run.get("seed", 1)) * 7 + stage_i(run)) % (FAMILIES - 1)) % FAMILIES
	return StageData.family_boss(f, true)

# a runner (battle: the bug that streaks down a lane) of this stage's families
static func runner_kind(run: Dictionary, rng: RandomNumberGenerator) -> String:
	var f := family2(run) if rng.randf() < second_share(run) else family(run)
	return StageData.family_unit(f, "scout")

# THE DIFFICULTY STAGE: the campaign stage whose TOUGHNESS a fight has (bug health and speed, hits on
# the hero and the base, the crowd, how many bugs a wave holds, armoured and shielded variants). It is
# set by the EXPEDITION (DIFF: where expedition n starts), a stage further each stage of it, half a
# stage a row, the seed's stage earlier or later (vary), ELITE_UP for an elite, FINAL_UP for a final
# platform. Past expedition 12 it stays at the top of DIFF and the bugs gain LATE_HP of health an
# expedition (late_hp): a gentle rise that never ends.
# EXPEDITION 1 IS FOR A PLAYER JUST PAST CAMPAIGN STAGE 15 (the mode opens there: RUN_FROM); EXPEDITION 12 NEEDS A LATE-GAME HERO (about stage 58).
static var DIFF := [11, 15, 19, 20, 23, 26, 27, 29, 30, 32, 33, 34]   # (2026-12-02 MODES RE-CHECK after difficulty pass 2, REVIEW-modes-2.md: 5th 24 -> 23, the biggest step of the ladder (20 -> 24) for a kit that climbs evenly. 2026-12-02 RE-TUNE: the first eight a few stages up, 9 and 11 unchanged (9 got harder only through its board table, STAGE_UPS), 10 a stage up, 12 a stage down; the mode opens after stage 15 now and every player meets expedition 1 with at least a stage-16 kit; was 5, 8, 11, 15, 21, 23, 25, 28, 30, 31: REVIEW-expedition-retune.md. 2026-11-30 evening: RE-BASED from 23, 26, 32, 36, 41, 49, 51, 55 after the economy change made the fair hero much weaker at the same campaign stage (stage 46: level 27 three stars, was level 38 four stars); expedition 10 had fallen from 9 of 16 to 1 of 16. A first correction, NOT a full re-tune: REVIEW-expedition-balance-2.md. Earlier: 2026-11-30: 7th 33 -> 32, 10th 46 -> 49, the fair hero is weak at one and strong at the other; 2026-11-28, REVIEW-expedition-balance.md: the first eight were 6, 9, 13, 17, 21, 26, 31, 36: the first four lower, the 5th and 7th higher; a static var so the test player can put the old table back)
static var FINAL_UP := 2
static var FIRST_UP := 0   # (see diff_stage: the first board s final platform and elites)
static var LATE_HP := 0.04
static func diff_base(n: int) -> int:
	return int(DIFF[clampi(n, 1, DIFF.size()) - 1])

static func late_hp(n: int) -> float:
	return 1.0 + LATE_HP * maxi(n - DIFF.size(), 0)

static func diff_stage(run: Dictionary, kind: String = "") -> int:
	if kind == "":
		kind = String(run.get("node", "fight"))
	var d := diff_base(int(run.get("exp", 1))) + stage_i(run)
	var first := stage_i(run) == 0   # THE FIRST BOARD IS THE GENTLEST (2026-11-30): its final platform and its elites are fought FIRST_UP stages up, not FINAL_UP / ELITE_UP (fewer bugs: he has one to seven cards)
	if kind == "boss":
		return clampi(d + (FIRST_UP if first else FINAL_UP), 1, StageData.MAX_STAGE)
	d += eff_step(run) / 2 + int(vary(run).stage)
	if kind == "elite" or kind == "champ":
		d += (FIRST_UP if first and kind == "elite" else ELITE_UP) + (CHAMP_UP if kind == "champ" else 0)
	if kind == "fight" and raged(run):
		d += RAGE_UP
	return clampi(d, 1, StageData.MAX_STAGE)

# AN ENRAGED PACK (Rudy 2026-11-30: "by chance, there could be a platform that has enemies on it, and the enemies
# could have an advantage or be tougher ... glowing red ... in later, more difficult expeditions it can be a random
# platform ... It could be very random"). From expedition RAGE_FROM on, each board has a chance (rage_chance: it
# rises a little with the expedition) that ONE ordinary fight platform after row 1, on any way, forced or not, is
# enraged. It is a FLAG on the platform ({"rage": true}), not a kind: is_fight / kind_at answer "fight" as ever, and
# a run saved before this has no flag and plays unchanged. Taking it sets run.rage until the stop is cleared or lost.
# Harder by MORE BUGS first (every wave RAGE_CROWD times as many, fought RAGE_UP stages further up), RAGE_HP of health
# on top. It pays an elite-grade offer (uncommon cards where a plain fight offers commons), one pick.
static var RAGE_FROM := 5
static var RAGE_CHANCE := 0.35
static var RAGE_CHANCE_STEP := 0.03   # more for every expedition past RAGE_FROM
static var RAGE_CHANCE_MAX := 0.6
static var RAGE_UP := 1
static var RAGE_CROWD := 1.35
static var RAGE_HP := 1.0
const RAGE_NAME := "Enraged pack"
const RAGE_TEXT := "An angry swarm. Win: a better card"
static func rage_chance(n: int) -> float:
	return 0.0 if n < RAGE_FROM else minf(RAGE_CHANCE + RAGE_CHANCE_STEP * (n - RAGE_FROM), RAGE_CHANCE_MAX)

static func raged(run: Dictionary) -> bool:
	return bool(run.get("rage", false))

static func rage_at(run: Dictionary, row: int, i: int) -> bool:
	var m := rows(run)
	return row >= 0 and row < m.size() and i >= 0 and i < m[row].size() and bool(m[row][i].get("rage", false))

# rolled when a board is made (ensure_map), with dice of its own so the board's layout is what it was
static func _place_rage(run: Dictionary) -> void:
	var m = run.get("map")
	if not (m is Array) or m.size() < STEPS + 1:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 7411 + 313
	if rng.randf() >= rage_chance(int(run.get("exp", 1))):
		return
	var opts: Array = []
	for r in range(2, STEPS):
		for j in m[r].size():
			if String(m[r][j].get("k", "")) == "fight":
				opts.append([r, j])
	if not opts.is_empty():
		var o: Array = opts[rng.randi() % opts.size()]
		m[int(o[0])][int(o[1])]["rage"] = true

# the later families are tougher bug for bug (a Bulwark has nearly twice a Drifter's health and bursts
# into three): FAMILY_EASE takes that out of their health, so the roll is who he faces, not how hard.
static var FAMILY_EASE := [1.0, 0.94, 0.86, 0.8, 0.78, 0.74]
static func family_ease(run: Dictionary) -> float:
	var a := float(FAMILY_EASE[family(run)])
	var s := second_share(run)
	return lerpf(a, float(FAMILY_EASE[family2(run)]), s) if s > 0.0 else a

# and their shots fly faster (goo 135 px a second, a Sentinel laser 230), so they hit the hero more
# often: FAMILY_HIT takes that out of what an enemy hit does to him (battle _enemy_hit, run mode only)
static var FAMILY_HIT := [1.0, 0.9, 0.95, 0.9, 0.7, 0.6]
# AND THE HITS ON THE HERO GROW WITH THE BOARDS (2026-11-30): + HIT_STEP a board after the first. His health cards
# multiply (Flight Suit +25% each), so from the second board on nothing could hurt him and winners ended at full health.
# By the expedition (HIT_STEPS; the last entry serves every later one): none on expeditions 1 to 3, where a
# low-level hero's own health is already what gives out (measured at 0.3: winners ended at 38 to 54% health and
# every lost attempt was the hero). HIT_STEP 0 or more = that value for every expedition (the test player).
static var HIT_STEPS := [0.0, 0.0, 0.0, 0.15, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45]
static var HIT_STEP := -1.0
static func hit_step(n: int) -> float:
	return HIT_STEP if HIT_STEP >= 0.0 else float(HIT_STEPS[clampi(n, 1, HIT_STEPS.size()) - 1])
static func hit_ease(run: Dictionary) -> float:
	var a := float(FAMILY_HIT[family(run)])
	var s := second_share(run)
	return (lerpf(a, float(FAMILY_HIT[family2(run)]), s) if s > 0.0 else a) * (1.0 + hit_step(int(run.get("exp", 1))) * stage_i(run))

# THE WAVES OF A FIGHT (battle run mode): the role waves of the difficulty stage (StageData.role_waves:
# how many of each role, no family yet), a slice of them (a fight WAVES long, starting where the seed
# says: vary; the final platform its last ones, the very last made BIG_WAVE bigger), each role then
# given to the stage's families, and on the final platform the stage's boss with the last wave.
static var BIG_WAVE := 1.15   # (2026-11-30: was 1.3; the last boss lives longer now, FINAL_BOSS_LIFE)
static var FINAL_FROM := 0.45
static func fight_waves(run: Dictionary, kind: String = "") -> Array:
	if kind == "":
		kind = String(run.get("node", "fight"))
	var cut := trim_waves(StageData.role_waves(diff_stage(run, kind)), kind, run)
	var lead := family(run)
	var sec := family2(run)
	var share := second_share(run)
	var out: Array = []
	for w in cut.size():
		var wave: Array = []
		var big: bool = kind == "boss" and w == cut.size() - 1
		for spec in cut[w]:
			var total := roundi(int(spec[1]) * ((BIG_WAVE_MINI if boss_mini(run) else BIG_WAVE) if big else (RAGE_CROWD if kind == "fight" and raged(run) else 1.0)))
			var k := mini(roundi(total * share), total) if sec >= 0 else 0
			if total - k > 0:
				wave.append([StageData.family_unit(lead, String(spec[0])), total - k])
			if k > 0:
				wave.append([StageData.family_unit(sec, String(spec[0])), k])
		if big:
			wave.append([boss_id(run), 1])
		out.append(wave)
	if kind == "champ":   # its mini-boss, with a small escort
		out.append([[StageData.family_unit(lead, "scout"), 4], [champ_boss(run), 1]])
	return out

# FIELD WORKS (2026-11-10): the base is built up DURING a run. A Field works stop offers three
# of these; the one you take is bolted on for the rest of the run (run.boosts {id: n}, each up
# to UPGRADE_MAX times) and applied by battle _run_begin. They stand in the danger and standard lanes.
const UPGRADE_MAX := 3
const UPGRADES := {
	"bulwark":   {"name": "Bulwark", "text": "Shield +20%", "icon": "st_def", "per": 0.2},
	"armour":    {"name": "Armour belt", "text": "Hull +20%, base hits -8%", "icon": "ic_base", "per": 0.2},
	"guns":      {"name": "Gun racks", "text": "Hero damage +10%", "icon": "st_atk", "per": 0.1},
	"medic":     {"name": "Field medic", "text": "Hero health +15%", "icon": "st_hp", "per": 0.15},
	"capacitor": {"name": "Capacitor", "text": "Core Pulse and ability 15% sooner", "icon": "ic_energy", "per": 0.15},
	"salvage":   {"name": "Salvage rig", "text": "Coins +25%", "icon": "ic_coin", "per": 0.25},
}

static func boosts(run: Dictionary) -> Dictionary:
	var b = run.get("boosts", {})
	return b if typeof(b) == TYPE_DICTIONARY else {}

static func boost(run: Dictionary, id: String) -> int:
	return clampi(int(boosts(run).get(id, 0)), 0, UPGRADE_MAX)

# the seed of what a station offers: fixed by the run, the stop and the platform (two stations in one
# row do not offer the same)
static func _offer_seed(run: Dictionary, a: int, b: int) -> int:
	return int(run.get("seed", 1)) * a + int(run.get("step", 0)) * b + int(run.get("to", 0)) * 7

# the three a Field works stop offers (fixed by the seed and the stop; maxed ones are left out)
static func works_offers(run: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 53, 1543)
	var pool: Array = []
	for id in UPGRADES:
		if boost(run, String(id)) < UPGRADE_MAX:
			pool.append(id)
	var out: Array = []
	while out.size() < 3 and not pool.is_empty():
		var k: int = rng.randi() % pool.size()
		out.append(pool[k])
		pool.remove_at(k)
	return out

static func take_works(run: Dictionary, id: String) -> bool:
	if not at_station(run, "works"):
		return false
	if UPGRADES.has(id) and boost(run, id) < UPGRADE_MAX:
		var b := boosts(run)
		b[id] = boost(run, id) + 1
		run["boosts"] = b
	_advance(run)
	return true

# A STATION IS USED ONCE (sweep 2026-12-02): he stands on a station of this kind that he has not used yet (the
# map writes run.node when he lands; _advance clears it). The take_* calls check it first: a quick second tap on
# a sheet's gold button, while the sheet slid away, took the station again (paid twice, and _advance flew him
# a second row on without playing it). False = nothing was taken.
static func at_station(run: Dictionary, kind: String) -> bool:
	return bool(run.get("alive", true)) and String(run.get("node", "")) == kind

static func open(save: Dictionary) -> bool:
	return DevTools.on or int(save.get("stage_unlocked", 1)) > RUN_FROM or not active(save).is_empty()   # (an Expedition already under way stays reachable)

# THE CARDS HE STARTS WITH: one of three on expeditions 1-4, two of three on 5-8, all three from 9 (a
# later expedition s first fights are thick with bugs: he does not meet them with a single card)
static var START_STEP := 4
static func start_picks(n: int) -> int:
	return clampi(1 + (maxi(n, 1) - 1) / maxi(START_STEP, 1), 1, 3)

static var RC_NEW := true   # (the checks turn it off to test an attempt from before the Expedition cards)
# an attempt at expedition n (1 ..): its first stage's board is made, its families rolled, its clock started
static func new_run(n: int, run_seed: int, _route: int = 0) -> Dictionary:
	n = maxi(n, 1)
	var run := {"exp": n, "stage": 0, "stages": stages_of(n), "seed0": run_seed, "seed": run_seed, "step": 0, "hp": 1.0, "shield": 1.0, "hull": 1.0, "cards": {}, "boosts": {},
		"refreshes": 0, "alive": true, "won": false, "cleared": 0, "stages_done": 0, "node": "", "claimed": false, "lives": LIVES, "start": now()}
	if RC_NEW:
		run["prize"] = 0   # A CARD TO START WITH: the attempt opens with a free pick (the beacon s kind), so he never meets the first fight with nothing
		run["prize_k"] = "card"
		run["prize_n"] = start_picks(n)
		run["rc"] = {}   # EXPEDITION CARDS (RouteCards): this attempt plays by them
	_roll_families(run)
	ensure_map(run)
	return run

# the attempt under way or waiting to be collected ({} = none; a run in the old planet form is not one:
# migrate ends it the first time the page opens)
static func active(save: Dictionary) -> Dictionary:
	var r = save.get("run", {})
	return r if typeof(r) == TYPE_DICTIONARY and r.has("exp") and not bool(r.get("claimed", false)) else {}

# HE FLIES ON: the stage's final platform is won and it was not the last stage. A new board (a seed of
# its own, never the family of layout he just left), the next stage's families; he stands on its
# landing pad with everything he carries. run.flew = the stage he arrived at, until the page has shown it.
static func next_stage(run: Dictionary) -> void:
	var was := String(run.get("shape", ""))
	run["stage"] = int(run.get("stage", 0)) + 1
	run["stages_done"] = int(run.get("stages_done", 0)) + 1
	var sd := int(run.get("seed0", 1)) * 31 + int(run.stage) * 7919
	for attempt in 40:
		if shape_of(sd + attempt * 613) != was:
			sd += attempt * 613
			break
	run["seed"] = sd % 2000000000 + 1
	for k in ["map", "board", "at", "path", "stones", "on", "trail", "to", "skip", "no_board", "shape"]:
		run.erase(k)
	run["step"] = 0
	run["node"] = ""
	run.erase("rage")
	run["flew"] = int(run.stage)
	ensure_map(run)

# THE CLOCK: seconds of the attempt left (dev mode: never runs out)
static func time_left(run: Dictionary) -> int:
	if DevTools.on or not run.has("start"):
		return ATTEMPT_HOURS * 3600
	return maxi(int(run.start) + ATTEMPT_HOURS * 3600 - now(), 0)

# out of time: the attempt is over (the page asks when it opens; a fight under way is played out first)
static func tick(run: Dictionary) -> bool:
	if run.is_empty() or not bool(run.get("alive", true)) or time_left(run) > 0:
		return false
	run["alive"] = false
	run["won"] = false
	run["timeout"] = true
	run["ended"] = int(run.get("start", now())) + ATTEMPT_HOURS * 3600
	return true

# ------------------------------------------------------------------ THE MAP
# run.map = rows, bottom to top: row 0 = [start], rows 1 .. STEPS - 1 = ONE TO FOUR platforms each,
# row STEPS = [boss]. A platform = {"k": kind, "to": [indexes in the next row], "l": its way}. The hero
# stands on platform run.at of row run.step (step = rows passed); run.path = the index he stood on in
# each row (-1 = a row he was thrown over).
# EVERY RUN A DIFFERENT LAYOUT (2026-11-27, Rudy: "it doesn't have to be a standard three-line; not
# every platform you go on, you have three choices ... it can be two at one point, or just one way
# that you can take, and this is the only way through ... an RNG mixes and matches the layout"). The
# seed picks a FAMILY of shape (SHAPES; never shown to the player) and then bends it: any row may have
# 1 to 4 stops. A row of ONE stop is a FORCED row everyone must pass (usually a fight or an elite,
# sometimes a Field works or a Signal beacon): two at most a board, never two running, never row 1.
# THE WAYS: every platform is on a way, by where it sits in its row: "d" the RISKIER way (elite fights,
# each paying an ELITE PRIZE, and the Signal beacon / Field works of that side), "s" the SAFER, poorer
# way (fewer fights, supply caches, and the Healing station when the board has one), "m" in between
# (plain fights, now and then a station; a forced row is always "m"). Which side is risky is the seed's
# choice and may swap after a forced row.
# RULES (smoke checks them over 200 seeds a route):
#   - row 1 is fights only (the risky side's may be an elite) and has at least two stops
#   - a platform links to the platform(s) of its own way ahead, else to the nearest; now and then a
#     second or third link. NEVER between "d" and "s": to change sides you pass through the middle,
#     so the Healing station is never one hop from the riskiest way
#   - HEALING IS RARE: a board has ONE Healing station or NONE (NO_HEAL: none on about a quarter of
#     Route I boards, a third of Route II, half of Route III), never in rows 1-2 ("you don't heal
#     right away"), in rows HEAL_ROWS on the safer way, never on a forced row
#   - every link can be WALKED over the stepping stones (see THE BOARD), every platform can be reached
#     and leads on, and no path fights fewer than MIN_FIGHTS times, the boss counted
# A run begun before the lanes keeps the map it has (no "l"): everything reads a map by its links only.
const SHAPES := ["lanes", "diamond", "split", "hourglass", "zigzag", "four"]
const SHAPE_ROWS := {
	"lanes":     [3, 3, 3, 3],
	"diamond":   [2, 3, 3, 2],
	"split":     [2, 2, 2, 2],
	"hourglass": [3, 2, 1, 3],
	"zigzag":    [2, 2, 2, 2],   # its row MID_ROW is a middle row ("m", "m"): the two sides swap there
	"four":      [3, 4, 4, 3],
}
const WIDE := 4                 # the most stops in a row
const BEND := 0.3               # the chance that a row is one stop wider or narrower than its family says
const HEAL_ROWS := [2, 3, 4]      # never in a stage's first row
const MID_ROW := 2               # the zigzag's middle row
const SINGLES := 1               # forced one-stop rows a board, at most
const NO_HEAL := [0.4, 0.4, 0.4]   # the share of boards with NO Healing station, by route
const MIN_FIGHTS := 3            # the final platform counted
const DANGER_FIRST_ELITE := [0.5, 0.6, 0.7]   # the chance that the risky way OPENS with an elite, by route
const DANGER_PLAIN := [1, 0, 0]                # plain fights among the risky way's later fights, by route
const EXTRA_LINK := 0.22        # the chance that a platform gets one more way on
const FORCED_KINDS := ["fight", "fight", "fight", "fight", "elite", "elite", "works", "card"]

# where a stop sits across the map (a share of its width), by how many stops its row has
const STOP_X := {1: [0.5], 2: [0.3, 0.7], 3: [0.2, 0.5, 0.8], 4: [0.14, 0.38, 0.62, 0.86]}
static func stop_x(n: int, i: int) -> float:
	var xs: Array = STOP_X.get(clampi(n, 1, WIDE), [0.5])
	return float(xs[clampi(i, 0, xs.size() - 1)])

static func shape_of(run_seed: int, route: int = 0) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 7717 + route * 31 + 3
	return String(SHAPES[rng.randi() % SHAPES.size()])

static func _ok_ways(a: String, b: String) -> bool:
	return not ((a == "d" and b == "s") or (a == "s" and b == "d"))

static func build_map(run_seed: int, route: int = 0) -> Array:
	for attempt in 60:
		var m := _build_try(run_seed, route, attempt)
		if not m.is_empty() and min_fights(m) >= MIN_FIGHTS:
			return m
	# (never reached in 200 seeds x 3 routes: the plain three lanes, every stop a fight)
	var fb: Array = [[{"k": "start", "to": [0, 1, 2], "l": ""}]]
	for r in range(1, STEPS):
		var row: Array = []
		for c in 3:
			row.append({"k": "elite" if c == 0 and r > 1 else "fight", "to": [c] if r < STEPS - 1 else [0], "l": ["d", "m", "s"][c]})
		fb.append(row)
	fb.append([{"k": "boss", "to": [], "l": ""}])
	return fb

static func _pick_rows(pool: Array, n: int, rng: RandomNumberGenerator, apart: bool = false) -> Array:
	var left := pool.duplicate()
	var out: Array = []
	while out.size() < n and not left.is_empty():
		var r: int = left[rng.randi() % left.size()]
		left.erase(r)
		if apart:
			left.erase(r - 1)
			left.erase(r + 1)
		out.append(r)
	return out

# the ways of a row of n stops, the risky side on the left (flip = on the right)
static func _row_ways(n: int, flip: bool, middle: bool) -> Array:
	var w: Array = ["m"]
	match n:
		2: w = ["m", "m"] if middle else ["d", "s"]
		3: w = ["d", "m", "s"]
		4: w = ["d", "m", "m", "s"]
	if flip:
		w.reverse()
	return w

static func _build_try(run_seed: int, route: int, attempt: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 9176 + route * 486187 + 17 + attempt * 104729
	route = clampi(route, 0, ROUTES - 1)
	var last := STEPS - 1
	var shape := shape_of(run_seed, route)
	# the widths: the family's, bent
	var wd: Array = [1]
	wd.append_array(SHAPE_ROWS[shape])
	var mid_row := MID_ROW if shape == "zigzag" else -1
	var singles := 0
	for r in range(1, STEPS):
		if r != mid_row and rng.randf() < BEND:
			wd[r] = clampi(int(wd[r]) + (1 if rng.randf() < 0.5 else -1), 1, WIDE)
		if int(wd[r]) == 1 and (r == 1 or int(wd[r - 1]) == 1 or singles >= SINGLES):
			wd[r] = 2
		if r > 1 and int(wd[r - 1]) == 1 and int(wd[r]) > 3:   # a forced row never fans out to four ways on
			wd[r] = 3
		singles += 1 if int(wd[r]) == 1 else 0
	# the ways: the risky side may swap after a forced row or a middle row
	var flip := rng.randf() < 0.5
	var rows: Array = [[{"k": "start", "to": [], "l": ""}]]
	for r in range(1, STEPS):
		var ways := _row_ways(int(wd[r]), flip, r == mid_row)
		var row: Array = []
		for w in ways:
			row.append({"k": "fight", "to": [], "l": String(w)})
		rows.append(row)
		if r == mid_row or (int(wd[r]) == 1 and rng.randf() < 0.5):
			flip = not flip
	rows.append([{"k": "boss", "to": [], "l": ""}])
	# the links
	for j in rows[1].size():
		rows[0][0].to.append(j)
	for p in rows[last]:
		p["to"] = [0]
	for r in range(1, last):
		var a: Array = rows[r]
		var b: Array = rows[r + 1]
		var na := a.size()
		var nb := b.size()
		var lk: Array = []   # [i, j]
		for i in na:
			var same: Array = []
			var near: Array = []
			var best := 9.0
			for j in nb:
				if not _can_link(na, i, nb, j) or not _ok_ways(String(a[i].l), String(b[j].l)):
					continue
				if String(a[i].l) == String(b[j].l):
					same.append(j)
				var dx := absf(stop_x(na, i) - stop_x(nb, j))
				if dx < best - 0.01:
					best = dx
					near = [j]
				elif dx < best + 0.01:
					near.append(j)
			for j in (same if not same.is_empty() else near):
				lk.append([i, j])
		for j in nb:   # a platform no way leads to: from the nearest below
			var got := false
			for l in lk:
				got = got or int(l[1]) == j
			if got:
				continue
			var near: Array = []
			var best := 9.0
			for i in na:
				if not _can_link(na, i, nb, j) or not _ok_ways(String(a[i].l), String(b[j].l)):
					continue
				var dx := absf(stop_x(na, i) - stop_x(nb, j))
				if dx < best - 0.01:
					best = dx
					near = [i]
				elif dx < best + 0.01:
					near.append(i)
			for i in near:
				lk.append([i, j])
		if r == mid_row:   # the zigzag's middle row: either side from either platform
			for i in na:
				for j in nb:
					if not lk.has([i, j]):
						lk.append([i, j])
		if _gap_plain(_want_of(lk, na), na, nb).is_empty():
			return []
		for i in na:   # now and then one more way on, where the stones can carry it
			if rng.randf() >= EXTRA_LINK:
				continue
			var opts: Array = []
			for j in nb:
				if _can_link(na, i, nb, j) and _ok_ways(String(a[i].l), String(b[j].l)) and not lk.has([i, j]):
					opts.append(j)
			if opts.is_empty():
				continue
			var more := lk.duplicate()
			more.append([i, int(opts[rng.randi() % opts.size()])])
			if not _gap_plain(_want_of(more, na), na, nb).is_empty():
				lk = more
		for l in lk:
			a[int(l[0])].to.append(int(l[1]))
		for p in a:
			p.to.sort()
			if p.to.is_empty():
				return []
	# the kinds
	var dl: Array = []   # [row, index] of the later rows, by way
	var ml: Array = []
	var sl: Array = []
	for r in range(1, STEPS):
		for i in rows[r].size():
			var p: Dictionary = rows[r][i]
			if rows[r].size() == 1:
				if r > 1:
					p["k"] = String(FORCED_KINDS[rng.randi() % FORCED_KINDS.size()])
				continue
			match String(p.l):
				"d":
					p["k"] = "elite" if (r > 1 or rng.randf() < float(DANGER_FIRST_ELITE[route])) else "fight"
					if r > 1:
						dl.append([r, i])
				"s":
					if r > 1:
						sl.append([r, i])
				_:
					if r > 1:
						ml.append([r, i])
	var put := func(list: Array, n: int, kinds: Array, rows_ok: Array) -> void:
		var pool: Array = []
		for e in list:
			if String(rows[int(e[0])][int(e[1])].k) in ["fight", "elite"] and (rows_ok.is_empty() or rows_ok.has(int(e[0]))) and String(rows[int(e[0])][int(e[1])].get("x", "")) == "":
				pool.append(e)
		var used_rows := {}
		var k := 0
		while k < n and not pool.is_empty():
			var e: Array = pool[rng.randi() % pool.size()]
			pool.erase(e)
			if used_rows.has(int(e[0])):
				continue
			used_rows[int(e[0])] = true
			rows[int(e[0])][int(e[1])]["k"] = String(kinds[k % kinds.size()])
			k += 1
	var cw: Array = ["card", "works"] if rng.randf() < 0.5 else ["works", "card"]
	put.call(dl, 2 if dl.size() >= 5 else (1 if dl.size() >= 2 else 0), cw, [])
	var plain := int(DANGER_PLAIN[route]) if dl.size() >= 3 else 0
	put.call(dl, plain, ["fight"], [])
	if plain > 0:   # (a plain fight put on an elite: mark nothing, it simply is one)
		pass
	var mw: Array = ["works", "card"] if rng.randf() < 0.5 else ["card", "works"]
	put.call(ml, (2 if rng.randf() < 0.5 else 1) if ml.size() >= 4 else (1 if ml.size() >= 2 else 0), mw, [])
	if rng.randf() >= float(NO_HEAL[route]):
		put.call(sl, 1, ["rest"], HEAL_ROWS)
	put.call(sl, 2 if sl.size() >= 5 else (1 if sl.size() >= 2 else 0), ["supply"], [])
	_place_champ(rows, rng)
	return rows


# A CHAMPION (2026-11-27, Expedition cards): on some boards ONE elite of the riskier way, late in the
# board, is a CHAMPION: much harder (CHAMP_HP on top of an elite, CHAMP_UP stages further up), paying a
# LEGENDARY pick. Never forced: its row has another stop, and every platform that leads to it has
# another way on.
static var CHAMP_CHANCE := 0.6
static var CHAMP_HP := 2.0   # (2026-11-28: was 1.5; its mini-boss lived about 15 s, now mostly 20 to 40)
static var CHAMP_UP := 1   # (2026-11-28: was 2; fewer bugs beside a tougher mini-boss: it was the base that fell, before the mini-boss even arrived)
static func _place_champ(m: Array, rng: RandomNumberGenerator) -> void:
	if rng.randf() >= CHAMP_CHANCE:
		return
	var opts: Array = []
	for r in range(maxi(ROWS - 1, 2), ROWS + 1):
		if m[r].size() < 2:
			continue
		for j in m[r].size():
			if String(m[r][j].k) != "elite" or String(m[r][j].get("l", "")) != "d":
				continue
			var free := true
			for p in m[r - 1]:
				if _has(p.get("to", []), j) and Array(p.get("to", [])).size() < 2:
					free = false
			if free:
				opts.append([r, j])
	if not opts.is_empty():
		var o: Array = opts[rng.randi() % opts.size()]
		m[int(o[0])][int(o[1])]["k"] = "champ"
static func _want_of(lk: Array, na: int) -> Dictionary:
	var want := {}
	for i in na:
		want[i] = []
	for l in lk:
		if not want[int(l[0])].has(int(l[1])):
			want[int(l[0])].append(int(l[1]))
	for i in want:
		want[i].sort()
	return want

# the fewest fights any path of a map meets, the boss counted
static func min_fights(m: Array) -> int:
	var best: Array = [0]
	for r in range(m.size() - 1, -1, -1):
		var row: Array = []
		for p in m[r]:
			var least := 0
			var tos: Array = p.get("to", [])
			if r < m.size() - 1 and not tos.is_empty():
				least = 99
				for j in tos:
					least = mini(least, int(best[int(j)]))
			row.append(least + (1 if is_fight(String(p.get("k", "fight"))) else 0))
		best = row
	return int(best[0])

# the way of a platform: "d" riskier, "m" in between, "s" safer ("" = the pad, the boss, or a map from
# before the lanes)
static func lane_at(run: Dictionary, row: int, i: int) -> String:
	var m := rows(run)
	if row < 0 or row >= m.size() or i < 0 or i >= m[row].size():
		return ""
	return String(m[row][i].get("l", ""))

static func has_ways(run: Dictionary) -> bool:
	var m := rows(run)
	return m.size() > 1 and not m[1].is_empty() and String(m[1][0].get("l", "")) != ""

# ------------------------------------------------------------------ THE BOARD: stepping stones and debris
# (2026-11-27, Rudy: "I don't like the lines in between the platforms. I want to build it like it's
# an area ... obstacles: debris that's blocking this or blocking that, and you have to maze through
# it ... empty platforms that you have to travel to in order to get to a certain one ... once you go
# forward, you can't go back, [except] an amount of times that you retrace your steps".)
# Between each row of stops and the next lies a GAP with a half-row of small empty STONES in SLOTS
# places across the map (SLOT_X). A stone TOUCHES the stops within TOUCH of it, below and ahead, and
# the stone in the slot beside it. The hero moves ONE HOP at a time: stop -> a stone that touches it,
# stone -> the stone beside it, stone -> a stop ahead that it touches. A stone costs nothing and
# triggers nothing.
# run.board = one gap after each row 0 .. STEPS - 1 (run.bv = BOARD_V, the format):
#   {"s": [1/0 x SLOTS]  the stone is there,
#    "i": [[stop indexes] x SLOTS]  the stops BELOW that may hop onto the stone (every other touching gap: DEBRIS),
#    "o": [[stop indexes] x SLOTS]  the stops AHEAD the stone may hop to,
#    "x": [1/0 x SLOTS - 1]         stone k and stone k + 1 may hop to each other}
# The board is the map made solid: the stops a platform can REACH through its gap are exactly its
# links of THE MAP. On top of that a map has DEAD_MIN .. DEAD_MAX DEAD-END stones: a stone a stop can
# hop onto with every way on blocked (no stop ahead, no stone beside). Nothing is hidden: the debris
# round it is on the board to see.
# NO GOING BACK, EXCEPT RETREATS: he has RETREATS a run; one steps him back one hop the way he came
# (from a stone to the stone or the stop before it; a stop already used stays used, and there is no
# retreat from a stop: its row is behind him). A dead end cannot be hopped onto without a retreat left.
# Where he stands: run.on = the stone's slot (absent = on the stop run.at), run.trail = where he was
# before each hop of this gap (-1 = the stop), run.stones = the stones walked in each gap behind him.
# A run from before the board (no run.board) flies stop to stop along its links as it always did.
const SLOTS := 5
const SLOT_X := [0.1, 0.3, 0.5, 0.7, 0.9]
const TOUCH := 0.22
const BOARD_V := 2
const RETREATS := 2
const DEAD_MIN := 1
const DEAD_MAX := 1

# (a board read back from the save holds floats: compare as whole numbers)
static func _has(arr: Array, c: int) -> bool:
	for v in arr:
		if int(v) == c:
			return true
	return false

static func touches(n: int, i: int, k: int) -> bool:
	return absf(stop_x(n, i) - float(SLOT_X[k])) <= TOUCH

# a stone could join stop i of a row of na to stop j of a row of nb
static func _can_link(na: int, i: int, nb: int, j: int) -> bool:
	for k in SLOTS:
		if touches(na, i, k) and touches(nb, j, k):
			return true
	return false

# what a gap must allow: {stop below: [stops ahead]}
static func _gap_want(m: Array, r: int) -> Dictionary:
	var out := {}
	for i in m[r].size():
		var tos: Array = []
		for j in m[r][i].get("to", []):
			tos.append(int(j))
		tos.sort()
		out[i] = tos
	return out

# the stops ahead a stone leads to, the stones beside it walked through
static func _stone_reach(g: Dictionary, k: int) -> Array:
	var seen := {k: true}
	var todo: Array = [k]
	var out: Array = []
	while not todo.is_empty():
		var s: int = todo.pop_back()
		for c in g.o[s]:
			if not out.has(int(c)):
				out.append(int(c))
		for n in [s - 1, s + 1]:
			if n >= 0 and n < SLOTS and not seen.has(n) and int(g.s[n]) == 1 and int(g.x[mini(s, n)]) == 1:
				seen[n] = true
				todo.append(n)
	out.sort()
	return out

static func _gap_dead(g: Dictionary, k: int) -> bool:
	return int(g.s[k]) == 1 and _stone_reach(g, k).is_empty() and int(g.get("slip", {}).get("k", -1)) != k

# a gap holds the rules: what each stop reaches is what the map says, every stone can be hopped onto
# from a stop, a dead end is a plain cul-de-sac, and there are `dead` of them
static func _gap_ok(g: Dictionary, want: Dictionary, dead: int) -> bool:
	var n := 0
	var deads := 0
	for k in SLOTS:
		if int(g.s[k]) == 0:
			continue
		n += 1
		if Array(g.i[k]).is_empty():
			return false
		if _stone_reach(g, k).is_empty():
			deads += 1
			if (k > 0 and int(g.x[k - 1]) == 1) or (k < SLOTS - 1 and int(g.x[k]) == 1):
				return false
	if n < 2 or deads != dead:
		return false
	for c in want:
		var got: Array = []
		for k in SLOTS:
			if int(g.s[k]) == 1 and _has(g.i[k], int(c)):
				for a in _stone_reach(g, k):
					if not got.has(a):
						got.append(a)
		got.sort()
		if got != want[c]:
			return false
	return true

static func _gap_blank() -> Dictionary:
	var g := {"s": [], "i": [], "o": [], "x": []}
	for k in SLOTS:
		g.s.append(0)
		g.i.append([])
		g.o.append([])
		if k < SLOTS - 1:
			g.x.append(0)
	return g

# the plain gap for a set of links, no stone beside another used: each stone takes the stops below and
# ahead of it whose every pairing is a wanted link, the stone that carries the most new links first.
# {} = these links cannot be laid over the stones (the map maker then leaves the last one out)
static func _gap_plain(want: Dictionary, na: int, nb: int) -> Dictionary:
	var g := _gap_blank()
	var left: Array = []
	for i in want:
		for j in want[i]:
			left.append([int(i), int(j)])
	var free: Array = range(SLOTS)
	while not left.is_empty():
		var best_k := -1
		var best_i: Array = []
		var best_o: Array = []
		var best_n := 0
		for k in free:
			var below: Array = []
			var ahead: Array = []
			for i in na:
				if touches(na, i, k):
					below.append(i)
			for j in nb:
				if touches(nb, j, k):
					ahead.append(j)
			for bi in range(1, 1 << below.size()):
				for bo in range(1, 1 << ahead.size()):
					var ins: Array = []
					var outs: Array = []
					for q in below.size():
						if bi & (1 << q):
							ins.append(below[q])
					for q in ahead.size():
						if bo & (1 << q):
							outs.append(ahead[q])
					var ok := true
					var fresh := 0
					for i in ins:
						for j in outs:
							if not want[i].has(j):
								ok = false
							elif left.has([i, j]):
								fresh += 1
					if ok and fresh > best_n:
						best_n = fresh
						best_k = k
						best_i = ins
						best_o = outs
		if best_k < 0:
			return {}
		free.erase(best_k)
		g.s[best_k] = 1
		g.i[best_k] = best_i
		g.o[best_k] = best_o
		for i in best_i:
			for j in best_o:
				left.erase([i, j])
	var n := 0
	for k in SLOTS:
		n += int(g.s[k])
	if n < 2:   # a gap has two stones at least: the one way through over two stones
		for k in free:
			for i in na:
				if n < 2 and int(g.s[k]) == 0 and touches(na, i, k):
					for j in want[i]:
						if n < 2 and int(g.s[k]) == 0 and touches(nb, j, k):
							g.s[k] = 1
							g.i[k] = [i]
							g.o[k] = [j]
							n += 1
	return g if n >= 2 else {}

static func _gap_random(na: int, nb: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _gap_blank()
	for k in SLOTS:
		if rng.randf() < 0.72:
			g.s[k] = 1
			for i in na:
				if touches(na, i, k) and rng.randf() < 0.6:
					g.i[k].append(i)
			for j in nb:
				if touches(nb, j, k) and rng.randf() < 0.55:
					g.o[k].append(j)
	for k in SLOTS - 1:
		if int(g.s[k]) == 1 and int(g.s[k + 1]) == 1 and rng.randf() < 0.3:
			g.x[k] = 1
	return g

static func build_board(m: Array, run_seed: int, route: int = 0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed * 5413 + route * 92821 + 71
	var gaps := m.size() - 1
	var n_dead := DEAD_MIN + rng.randi() % (DEAD_MAX - DEAD_MIN + 1)
	var dead_gaps := _pick_rows(range(1, gaps), n_dead, rng, true)
	var board: Array = []
	var placed := 0
	for r in gaps:
		var want := _gap_want(m, r)
		var na: int = m[r].size()
		var nb: int = m[r + 1].size()
		var need := 1 if placed < DEAD_MAX and (dead_gaps.has(r) or (placed < DEAD_MIN and r >= gaps - 2)) else 0
		var g := {}
		for attempt in 400:
			var t := _gap_random(na, nb, rng)
			if _gap_ok(t, want, need):
				g = t
				break
		if g.is_empty():
			g = _gap_plain(want, na, nb)
			if g.is_empty():
				return []   # (the map maker only makes links the stones can carry: not reached)
			if need == 1:   # a dead end on a free slot beside a stop, when the plain gap leaves one
				need = 0
				for k in SLOTS:
					for i in na:
						if need == 0 and int(g.s[k]) == 0 and touches(na, i, k):
							var t3: Dictionary = g.duplicate(true)
							t3.s[k] = 1
							t3.i[k] = [i]
							if _gap_ok(t3, want, 1):
								g = t3
								need = 1
		placed += need
		board.append(g)
	_place_slips(m, board, rng)
	return board

# SLIPSTREAMS (2026-11-27, Rudy: "maybe there's a way where you can skip past a certain section, by
# mistake or on purpose, but then it makes the next battle a little more difficult because you
# didn't do a battle before and collect a power card from there"). SLIP_MIN .. SLIP_MAX a board: a
# LAUNCHER stone in a gap (gap.slip = {"k": its slot, "to": the platform it lands on, TWO rows ahead})
# that a stop below may hop onto like any stone. Standing on it throws him over the next row onto its
# landing platform, which then opens like any stop. The row between is PASSED, not cleared: no card,
# no prize, no reward for it (the reward counts stops CLEARED), and the fight he lands in is a row
# further on, so tougher by STEP_HP, met with what he has. No other penalty.
# Rules: it never lands on the boss (he reaches the boss row by row) or on the Healing station; the
# stop below and the landing are never "d" and "s" (the safest way never throws him onto the
# riskiest, nor the other way); it lands no more than SLIP_REACH across the map from the launcher;
# and even over a slipstream no path fights fewer than MIN_FIGHTS times.
const SLIP_MIN := 1
const SLIP_MAX := 1
const SLIP_REACH := 0.33

static func _place_slips(m: Array, board: Array, rng: RandomNumberGenerator) -> void:
	var rows_n := m.size() - 1   # the boss row
	# the fewest fights from the pad up to and with each stop, and from each stop on to the boss
	var upto: Array = [[0]]
	for r in range(1, m.size()):
		var row: Array = []
		for j in m[r].size():
			var least := 99
			for i in m[r - 1].size():
				if _has(m[r - 1][i].get("to", []), j):
					least = mini(least, int(upto[r - 1][i]))
			row.append(least + (1 if is_fight(String(m[r][j].k)) else 0))
		upto.append(row)
	var onward: Array = []
	onward.resize(m.size())
	onward[rows_n] = [1]
	for r in range(rows_n - 1, -1, -1):
		var row: Array = []
		for p in m[r]:
			var least := 99
			for j in p.get("to", []):
				least = mini(least, int(onward[r + 1][int(j)]))
			row.append(least + (1 if is_fight(String(p.k)) else 0))
		onward[r] = row
	var want_n := SLIP_MIN + rng.randi() % (SLIP_MAX - SLIP_MIN + 1)
	var gaps: Array = range(1, rows_n - 2)   # it lands in rows 3 .. the last row before the boss
	var placed := 0
	var spare := 1 if want_n > 1 else 0   # two on a board: one fight to spare each, in case both are ridden
	while placed < want_n and not gaps.is_empty():
		var r: int = gaps[rng.randi() % gaps.size()]
		gaps.erase(r)
		var g: Dictionary = board[r]
		var na: int = m[r].size()
		var nb: int = m[r + 2].size()
		var opts: Array = []
		for k in SLOTS:
			if int(g.s[k]) == 1:
				continue
			for i in na:
				if not touches(na, i, k):
					continue
				for j in nb:
					var land: Dictionary = m[r + 2][j]
					if String(land.k) == "rest" or not _ok_ways(String(m[r][i].l), String(land.l)) or absf(stop_x(nb, j) - float(SLOT_X[k])) > SLIP_REACH:
						continue
					if int(upto[r][i]) + int(onward[r + 2][j]) < MIN_FIGHTS + spare:
						continue
					opts.append([k, i, j])
		if opts.is_empty():
			continue
		var o: Array = opts[rng.randi() % opts.size()]
		g.s[int(o[0])] = 1
		g.i[int(o[0])] = [int(o[1])]
		g["slip"] = {"k": int(o[0]), "to": int(o[2])}
		placed += 1

# the launcher of gap r: {"k", "to"} ({} = none)
static func slip_of(run: Dictionary, r: int) -> Dictionary:
	var g := gap(run, r)
	var s = g.get("slip", {})
	return s if typeof(s) == TYPE_DICTIONARY and s.has("k") else {}

# he stands on a launcher: the platform, two rows ahead, it will throw him to (-1 = he does not)
static func slip_to(run: Dictionary) -> int:
	var s := slip_of(run, int(run.get("step", 0)))
	if s.is_empty() or on_stone(run) != int(s.k) or run.has("to") or not bool(run.get("alive", true)):
		return -1
	return int(s.to)

# the slipstream throws him: the landing platform is his stop now (run.to, run.node, run.skip). "" = no launcher under him
static func go_slip(run: Dictionary) -> String:
	var j := slip_to(run)
	if j < 0:
		return ""
	var row := int(run.get("step", 0)) + 2
	var k := kind_at(run, row, j)
	run["to"] = j
	run["node"] = k
	run["skip"] = true
	if k == "fight" and rage_at(run, row, j):   # an ENRAGED PACK, as go() marks it (a launcher may land on the red platform:
		run["rage"] = true                      # it was fought as a plain fight and paid a plain card)
	else:
		run.erase("rage")
	return k

# THE FIGHT HE LANDED ON BUT NEVER FOUGHT TO ITS END (sweep 2026-12-02): left from the pause menu, or the game
# died in it. A fight reports to the run only when it ends (fight_done), so the run still says "landed there"
# (run.to, a fight's node) and nothing would ever start that fight again: every hop was refused and Retreat
# did nothing. He is put back where he stood before he landed (the stone or stop he flew from, its retreats and
# lives untouched): the fight wrote nothing, so tapping it again starts the same fight over. True = it changed.
static func unland(run: Dictionary) -> bool:
	if run.is_empty() or not bool(run.get("alive", true)) or not run.has("to") or not is_fight(String(run.get("node", ""))):
		return false
	run.erase("to")
	run.erase("skip")
	run.erase("rage")
	run["node"] = ""
	return true

# LEAVING A FIGHT ON PURPOSE (review of the sweep, 2026-12-03): unland puts a left fight back for free, so a fight
# going badly could be left from pause and tried again fresh, lives untouched ("three lives" never came into play).
# The fight's Leave button (battle.gd _confirm_leave, when run_mode) calls leave_fight before it goes Home: a
# deliberate Leave counts as a lost fight (a life, as fight_done(false)), and unland only ever meets a fight the
# game died in, which stays free. LEAVE_COSTS = false makes leaving free again (Rudy's call, REVIEW-sweep-modes.md).
const LEAVE_COSTS := true

# he leaves the fight he landed on from the pause menu: a life, as a lost fight. True = it cost one (the caller
# writes the run). Nothing for a station or a run not standing on a fight.
static func leave_fight(run: Dictionary) -> bool:
	if not LEAVE_COSTS or run.is_empty() or not bool(run.get("alive", true)) or not run.has("to") or not is_fight(String(run.get("node", ""))):
		return false
	lose_life(run)
	return true

# the rows behind him when his stop's fight starts: a slipstream's landing is one row further on
static func eff_step(run: Dictionary) -> int:
	return int(run.get("step", 0)) + (1 if bool(run.get("skip", false)) else 0)

static func has_board(run: Dictionary) -> bool:
	return run.get("board") is Array and run.board.size() == STEPS and int(run.get("bv", 0)) == BOARD_V

static func gap(run: Dictionary, r: int) -> Dictionary:
	return run.board[r] if has_board(run) and r >= 0 and r < STEPS else {}

# the stone he stands on (-1 = he stands on a stop)
static func on_stone(run: Dictionary) -> int:
	return int(run.get("on", -1)) if has_board(run) else -1

static func retreats_left(run: Dictionary) -> int:
	return clampi(int(run.get("retreats", RETREATS)), 0, RETREATS)

static func is_dead_end(run: Dictionary, r: int, k: int) -> bool:
	var g := gap(run, r)
	return not g.is_empty() and k >= 0 and k < SLOTS and _gap_dead(g, k)

# THE HOPS open to him now: {"stones": [slots of this gap], "stops": [indexes in the next row]}
static func hops(run: Dictionary) -> Dictionary:
	var out := {"stones": [], "stops": []}
	var step := int(run.get("step", 0))
	if not has_board(run) or not bool(run.get("alive", true)) or prize_due(run) or step >= STEPS or run.has("to"):
		return out
	var m := rows(run)
	var g := gap(run, step)
	var k := on_stone(run)
	if k < 0:
		var at := clampi(int(run.get("at", 0)), 0, m[step].size() - 1)
		for s in SLOTS:
			if int(g.s[s]) == 1 and _has(g.i[s], at) and (retreats_left(run) > 0 or not _gap_dead(g, s)):
				out.stones.append(s)
		return out
	for n in [k - 1, k + 1]:
		if n >= 0 and n < SLOTS and int(g.s[n]) == 1 and int(g.x[mini(k, n)]) == 1:
			out.stones.append(n)
	for c in g.o[k]:
		out.stops.append(int(c))
	return out

# he hops onto stone k of the gap ahead (or beside him). False = debris, no stone, or not a neighbour
static func hop(run: Dictionary, k: int) -> bool:
	if not hops(run).stones.has(k):
		return false
	var trail: Array = run.get("trail", []) if run.get("trail") is Array else []
	trail.append(on_stone(run))
	run["trail"] = trail
	run["on"] = k
	return true

static func can_retreat(run: Dictionary) -> bool:
	return has_board(run) and on_stone(run) >= 0 and retreats_left(run) > 0 and bool(run.get("alive", true)) and not run.has("to") and run.get("trail") is Array and not run.trail.is_empty()

# where a retreat would put him: a stone's slot, or -1 = back on the stop he left
static func retreat_to(run: Dictionary) -> int:
	return int(run.trail[-1]) if can_retreat(run) else -2

static func retreat(run: Dictionary) -> bool:
	if not can_retreat(run):
		return false
	var back := int(run.trail.pop_back())
	if back < 0:
		run.erase("on")
	else:
		run["on"] = back
	run["retreats"] = retreats_left(run) - 1
	return true

# OFF A DEAD END ON THE LANDED MAP (overnight modes review, finding 4): the landed map (exp_land.gd) has no stepping
# stones and no retreat button, and its rover never drives into a dead end, but a run from the floating board (an
# older save) can be left standing on one: no stop ahead, nothing to tap, only Abandon. He is put back on the stop he
# hopped from, free (the landed map shows no retreats to spend). True = the run changed (write it).
static func off_dead_end(run: Dictionary) -> bool:
	if on_stone(run) < 0 or not bool(run.get("alive", true)) or run.has("to") or not links(run).is_empty():
		return false
	run.erase("on")
	run["trail"] = []
	return true

# the stones to hop over, in order, to reach stop i of the next row from where he stands ([] and he
# is beside it already, or there is no way): the shortest way, never through a dead end
static func route_to(run: Dictionary, i: int) -> Array:
	if not has_board(run):
		return []
	var m := rows(run)
	var step := int(run.get("step", 0))
	var g := gap(run, step)
	if g.is_empty() or step + 1 >= m.size():
		return []
	var todo: Array = []
	var k0 := on_stone(run)
	if k0 >= 0:
		todo.append([k0, []])
	else:
		for s in hops(run).stones:
			todo.append([int(s), [int(s)]])
	var seen := {}
	while not todo.is_empty():
		var cur: Array = todo.pop_front()
		var s: int = cur[0]
		if seen.has(s):
			continue
		seen[s] = true
		if _has(g.o[s], i):
			return cur[1]
		for n in [s - 1, s + 1]:
			if n >= 0 and n < SLOTS and int(g.s[n]) == 1 and int(g.x[mini(s, n)]) == 1 and not seen.has(n):
				todo.append([n, cur[1] + [n]])
	return []

# the map of a run, made if it is missing (an old save with a run under way: the hero is put on the
# row his step says, on a platform a path from the start reaches). Returns true when it changed the run.
static func ensure_map(run: Dictionary) -> bool:
	var m = run.get("map")
	if m is Array and m.size() == STEPS + 1 and run.has("at") and run.get("path") is Array:
		if not has_board(run) and not run.has("no_board") and m[1] is Array and not m[1].is_empty() and String(m[1][0].get("l", "")) != "":
			run["board"] = build_board(m, int(run.get("seed", 1)), route_of(run))   # a map with ways from before this board format
			run["bv"] = BOARD_V
			run.erase("on")
			run.erase("trail")
			if not has_board(run):
				run["no_board"] = true   # (its links cannot be laid over the stones: it keeps its dotted lanes)
			return true
		return false
	run["map"] = build_map(int(run.get("seed", 1)), route_of(run))
	_place_rage(run)
	run["shape"] = shape_of(int(run.get("seed", 1)), route_of(run))
	run["bv"] = BOARD_V
	var path: Array = [0]
	var at := 0
	for r in range(mini(int(run.get("step", 0)), STEPS)):
		var to: Array = run.map[r][at].to
		at = int(to[0]) if not to.is_empty() else 0
		path.append(at)
	run["at"] = at
	run["path"] = path
	run["board"] = build_board(run.map, int(run.get("seed", 1)), route_of(run))
	run.erase("on")
	run.erase("trail")
	return true

static func rows(run: Dictionary) -> Array:
	ensure_map(run)
	return run.map

static func kind_at(run: Dictionary, row: int, i: int) -> String:
	var m := rows(run)
	if row < 0 or row >= m.size() or i < 0 or i >= m[row].size():
		return ""
	return String(m[row][i].get("k", "fight"))

# the platforms of the next row he may fly to from where he stands (indexes)
static func links(run: Dictionary) -> Array:
	var m := rows(run)
	var step := int(run.get("step", 0))
	if step < 0 or step >= m.size() - 1:
		return []
	var at := clampi(int(run.get("at", 0)), 0, m[step].size() - 1)
	var out: Array = []
	if on_stone(run) >= 0:   # on a stepping stone: the stops it leads to, the stones beside it walked through
		for c in _stone_reach(gap(run, step), on_stone(run)):
			out.append(int(c))
		return out
	for j in m[step][at].get("to", []):
		out.append(int(j))   # (a save read back from JSON holds floats)
	return out

static func can_go(run: Dictionary, i: int) -> bool:
	return bool(run.get("alive", true)) and not prize_due(run) and links(run).has(i)   # an elite prize is taken before he flies on

# he flies to platform i of the next row: the stop is his now (run.to, run.node). Returns its kind, "" = no lane
static func go(run: Dictionary, i: int) -> String:
	if not can_go(run, i):
		return ""
	var k := kind_at(run, int(run.get("step", 0)) + 1, i)
	run["to"] = i
	run["node"] = k
	if k == "fight" and rage_at(run, int(run.get("step", 0)) + 1, i):   # an ENRAGED PACK
		run["rage"] = true
	else:
		run.erase("rage")
	return k

# the first linked platform of a kind (-1 = none): for the checks and the old "take this kind" callers
static func link_of_kind(run: Dictionary, kind: String) -> int:
	for j in links(run):
		if kind_at(run, int(run.get("step", 0)) + 1, int(j)) == kind:
			return int(j)
	return -1

# the kinds of stop on offer: at the hero's own stop the platforms he can reach, for any other stop
# every platform of that row (kept for the checks that read a run stop by stop)
static func nodes(run: Dictionary, step: int) -> Array:
	var out: Array = []
	if step == int(run.get("step", 0)):
		for j in links(run):
			out.append(kind_at(run, step + 1, int(j)))
		return out
	var m := rows(run)
	if step + 1 >= 0 and step + 1 < m.size():
		for p in m[step + 1]:
			out.append(String(p.get("k", "fight")))
	return out

static func is_fight(kind: String) -> bool:
	return WAVES.has(kind)

# the stage number battle runs a fight at: its DIFFICULTY stage (see diff_stage). What the fight shows
# (families, sky, boss) is content_stage / fight_waves: the two are separate.
static func stage_for(run: Dictionary, kind: String) -> int:
	return diff_stage(run, kind)

static var ELITE_UP := 1   # an elite is fought this many stages further up: more bugs, not only more health (2026-11-28: was 2; a first-board elite, met with one to four cards, broke the base far more often than the stops round it)

# WHO YOU FACE VARIES (2026-11-27, Rudy: "an RNG mixes and matches ... where the battles are, who
# you're facing"): fixed by the run's seed and the stop (so a fight tried again after a lost life is
# the same fight), a stop's fight is built from the stage one EARLIER, the same, or one LATER than its
# row says ("stage": -1 / 0 / +1; the first row always 0: a gentle start), and its waves are a slice
# of that stage starting 0, 1 or 2 waves in ("wave"; an elite 0 or 1): later waves of a stage are
# bigger and mix its kinds differently. The boss fight is always the planet's last waves.
static func vary(run: Dictionary) -> Dictionary:
	var row := eff_step(run) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 977 + row * 131 + int(run.get("to", run.get("at", 0))) * 17 + 9
	var st := (rng.randi() % 3) - 1
	var wv := rng.randi() % 3
	return {"stage": 0 if row <= 1 else st, "wave": wv}

# the bugs toughen as the run goes on, because your cards do too: +STEP_HP a stop
static var STEP_HP := 0.12
static var RUN_HP := 0.6           # EXPEDITION CARDS (2026-11-27): no cards are picked inside a fight, so the first stop s bugs are well under the campaign s (it was 1.1 when they were); the rows, stages and stops then climb past it
static var BOSS_HP := 1.0     # the final platform s bugs on top of that
# THE BOSS AND THE ELITES GROW WITH THE CARDS CARRIED (tried 2026-11-27 for the later planets, where a
# high-level hero collects so many cards that every way beats the boss): their bugs gain CARD_HP of
# health for every card level carried beyond CARD_FREE, up to x CARD_HP_CAP. CARD_HP 0 = off.
# ON since 2026-11-28 (REVIEW-expedition-balance.md): from the second board on a fair hero was never touched again and
# ended every long expedition at full health; this is the dial that leaves the first board alone.
static var CARD_HP := 0.05   # (0.0 = off until 2026-11-28, then 0.15; 0.05 since 2026-11-30: the board table carries the climb now, and at 0.15 the final platforms and elites were spikes that ended most lost attempts)
static var CARD_FREE := 14   # (was 16)
static var CARD_HP_CAP := 1.5   # (was 3.0, then 2.5)
# THE ORDINARY FIGHTS GROW WITH THE CARDS TOO, more gently (2026-11-30, REVIEW-expedition-balance-2.md): CARD_HP_PLAIN
# for a plain fight or a champion, never on the first board (stage 0). 0 = off.
static var CARD_HP_PLAIN := 0.0
static func card_hp(run: Dictionary) -> float:
	var hard := String(run.get("node", "")) in ["boss", "elite"]
	var per := CARD_HP if hard else (CARD_HP_PLAIN if stage_i(run) > 0 else 0.0)
	if per <= 0.0:
		return 1.0
	var n := RouteCards.count(run) if RouteCards.on(run) else 0   # (2026-11-28: under the Expedition cards run.cards is empty, so this counted nothing and the dial was dead)
	for id in card_levels(run):
		n += int(card_levels(run)[id])
	return minf(1.0 + per * maxi(n - CARD_FREE, 0), CARD_HP_CAP)

# THE FIRST BOARD IS THE GENTLEST (2026-11-30): he meets it with one to five cards, so its plain fights and elites
# have FIRST_HP of their health (its final platform FIRST_FINAL_HP). An under-levelled kit gets through it and
# fails further up, at a champion or a boss.
static var FIRST_HP := 0.85
static var FIRST_FINAL_HP := 0.65
static func first_ease(run: Dictionary) -> float:
	if stage_i(run) > 0:
		return 1.0
	return FIRST_FINAL_HP if String(run.get("node", "")) == "boss" else FIRST_HP

# A LOST LIFE WEARS THE ENEMY DOWN TOO (2026-11-30): the fight he takes right after a lost life has LIFE_EASE of its
# bug health for every life lost since he last cleared a stop (run.falls). 1.0 = off.
static var LIFE_EASE := 0.8
static func life_ease(run: Dictionary) -> float:
	return pow(LIFE_EASE, clampi(int(run.get("falls", 0)), 0, LIVES))

# (the ladder: + STAGE_HP for every stage of the expedition behind him, on top of the row's; the
# family's ease; the gentle rise past expedition 12)
static var STAGE_HP := 0.0
# THE STAGES CLIMB BY MULTIPLYING (x STAGE_MULT a stage), because the Expedition cards stack by multiplying:
# a hero who fought everything keeps ahead of it, one who took the safe way falls behind stage by stage.
static var STAGE_MULT := 1.8   # (2026-11-28: was 1.6; the cards outgrew it)
# A TABLE IN ITS PLACE (2026-11-30, REVIEW-expedition-balance-2.md): the bug health of board 1, 2, 3, 4, 5 against board 1.
# The cards do not grow evenly: the damage and fire-rate cards come early and then reach their caps, so the hero's
# firepower jumps over the first two boards and flattens. An even x1.8 a board was a wall on board 1 and a walk
# after it. Empty = the old rule (STAGE_MULT to the power of the board).
# One row an expedition (the last row serves every later one), because the fair hero's own strength does not climb
# evenly either (weak just before he ascends, strong just after).
static var STAGE_UP: Array = []           # (the test player: one row for every expedition of a sweep; empty = STAGE_UPS)
# (2026-12-02 RE-TUNE, REVIEW-expedition-retune.md: measured against the kit a player has when each one opens now that the
# mode opens after stage 15. Was [1, 2.2, 4.6], [1, 2.5, 5.5] x2, [1, 2.5, 5.5, 10.5], [1, 3.2, 8.5, 20] x3, [1, 3.4, 9.5, 23],
# [1, 2.8, 6.7, 14, 25], [1, 5.2, 16, 36, 66], [1, 4.3, 12.2, 27.5, 51], [1, 4.6, 13.2, 31, 58]: 1 to 9 were won every time
# and 10 was a spike, its row far steeper than 9's and 11's.)
static var STAGE_UPS: Array = [[1.0, 2.8, 5.8], [1.0, 4.0, 8.8], [1.0, 5.8, 14.5], [1.0, 4.8, 11.0, 22.0], [1.0, 4.5, 12.0, 28.0], [1.0, 4.8, 12.8, 30.0], [1.0, 4.9, 13.0, 30.5], [1.0, 5.1, 14.2, 34.5],
	[1.0, 4.8, 11.5, 24.0, 42.0], [1.0, 4.8, 13.0, 28.5, 53.0], [1.0, 4.3, 12.2, 27.5, 51.0], [1.0, 4.0, 11.0, 25.0, 45.0]]
static func stage_up(i: int, n: int = 1) -> float:
	var row: Array = STAGE_UP
	if row.is_empty() and not STAGE_UPS.is_empty():
		row = STAGE_UPS[clampi(n, 1, STAGE_UPS.size()) - 1]
	if row.is_empty():
		return pow(STAGE_MULT, i)
	return float(row[clampi(i, 0, row.size() - 1)])
# THE BOSSES DO NOT FOLLOW THAT TABLE: a boss's own health climbs BOSS_STEP a board (the old even rule), or the last
# boss of a long expedition would live for minutes (measured: 130 to 330 s at x27 and x81). boss_life carries it.
static var BOSS_STEP := 1.8
static func boss_damp(run: Dictionary) -> float:
	return pow(BOSS_STEP, stage_i(run)) / maxf(stage_up(stage_i(run), int(run.get("exp", 1))), 0.01)
# and a later expedition s bugs are tougher from its first stop: + EXP_HP an expedition (through 12; late_hp carries on from there).
# A late-game kit is strong enough that the first stop s ease (RUN_HP) would make the high expeditions a walk.
static var EXP_HP := 0.06
static var EXP_LATE := 0.4    # (0.25 until the 2026-12-02 modes re-check: after difficulty pass 2 expeditions 9-12 won 7, 7, 6, 5 of 8; REVIEW-modes-2.md) and this much more for every expedition past EXP_LATE_FROM: the kit of a late-game hero is far stronger
const EXP_LATE_FROM := 8
static func exp_hp(n: int) -> float:
	n = clampi(n, 1, DIFF.size())
	return 1.0 + EXP_HP * (n - 1) + EXP_LATE * maxi(n - EXP_LATE_FROM, 0)
static func step_hp(run: Dictionary) -> float:
	var node := String(run.get("node", ""))
	return card_hp(run) * first_ease(run) * life_ease(run) * (RAGE_HP if node == "fight" and raged(run) else 1.0) *(MINI_PLATFORM_HP if node == "boss" and boss_mini(run) else 1.0) * RUN_HP * (1.0 + STEP_HP * eff_step(run) + STAGE_HP * stage_i(run)) * stage_up(stage_i(run), int(run.get("exp", 1))) * family_ease(run) * late_hp(int(run.get("exp", 1))) * exp_hp(int(run.get("exp", 1))) * (BOSS_HP if node == "boss" else 1.0) * (ELITE_HP * CHAMP_HP if node == "champ" else 1.0)

# HOW LONG THE BOSS ITSELF LIVES (2026-11-28, REVIEW-expedition-balance.md). In an Expedition a boss has the
# OLD plain boss health (battle BOSS_HP 3.4: the campaign's far larger BOSS_STAGE_HP is skipped for every
# trial-type fight), so against the Expedition cards a champion's mini-boss lasts about 15 s and a final
# platform's boss about 8. These dials multiply the health of THE BOSS ALONE (never its escort).
# WIRED since 2026-11-30 (REVIEW-expedition-balance-2.md): battle.gd _boss_hp() starts with
#     if run_mode: return BOSS_HP * Runs.boss_life(_run, _run_kind())
# Raised TOGETHER with easing the bugs round the boss (MINI_PLATFORM_HP, BIG_WAVE_MINI, BIG_WAVE below): alone, a boss that lives longer broke the base.
static var CHAMP_BOSS_LIFE := 1.3   # a champion s mini-boss (was 1.0: it lives about 20 to 35 s now)
static var MINI_BOSS_LIFE := 4.5    # the young boss on the final platform of a stage that is not the last (was 1.0: 6 to 14 s; now about 20 to 30)
static var FINAL_BOSS_LIFE := 1.6   # the grown boss on the expedition's last platform (was 1.0)
# and so that a longer-lived young boss does not break the base, the ordinary bugs round it are eased: on the
# final platform of a board that is not the last, every bug has MINI_PLATFORM_HP of its health (the boss too:
# MINI_BOSS_LIFE is on top of it) and the last wave is BIG_WAVE_MINI times its size (the last board keeps BIG_WAVE).
static var MINI_PLATFORM_HP := 0.85
static var BIG_WAVE_MINI := 1.0
static func boss_life(run: Dictionary, kind: String = "") -> float:
	if kind == "":
		kind = String(run.get("node", "fight"))
	if kind == "champ":
		return CHAMP_BOSS_LIFE * boss_damp(run)
	if kind == "boss":
		return (MINI_BOSS_LIFE if boss_mini(run) else FINAL_BOSS_LIFE) * boss_damp(run)
	return 1.0

# a run's fights are short: the first waves of the stage; the boss fight is its last waves
static func trim_waves(waves: Array, kind: String, run: Dictionary = {}) -> Array:
	var n := int(WAVES.get(kind, 4))
	if waves.size() <= n:
		return waves
	if kind == "boss":
		var ff := clampi(int(waves.size() * FINAL_FROM), 0, waves.size() - n)   # the final platform: waves from the thick of the stage (its last ones are built for a hero with a whole stage of cards)
		return waves.slice(ff, ff + n)
	var from := 0
	if not run.is_empty():   # the slice of the stage this stop fights (never its last wave: that is the stage's own finale)
		from = clampi(mini(int(vary(run).wave), 1 if kind == "elite" else 2), 0, maxi(waves.size() - 1 - n, 0))
	return waves.slice(from, from + n)

# a stop that is not a fight, resolved on the map; `choice` = which supply offer
static func cache_offers(run: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 31, 977)
	var ids: Array = CACHE.keys()
	var a: int = rng.randi() % ids.size()
	var b: int = (a + 1 + rng.randi() % (ids.size() - 1)) % ids.size()
	if MENDS.has(ids[a]) and MENDS.has(ids[b]):   # never both mending offers: the second becomes a plain one
		b = ids.find("refresh") if rng.randf() < 0.5 else ids.find("coins")
	return [ids[a], ids[b]]

const MENDS := ["heal", "patch"]

# what: "hero" or "base" (Rudy 2026-11-27: "a chance to heal your hero or heal your shield for the base";
# whole already = it does nothing, the turn is spent), "both" = the old station
static func take_rest(run: Dictionary, what: String = "both") -> bool:
	if not at_station(run, "rest"):
		return false
	if what != "base":
		run["hp"] = minf(float(run.get("hp", 1.0)) + REST_HP, 1.0)
	if what != "hero":
		run["shield"] = minf(float(run.get("shield", 1.0)) + REST_BASE, 1.0)
		run["hull"] = minf(float(run.get("hull", 1.0)) + REST_BASE, 1.0)
	_advance(run)
	return true

static func take_cache(save: Dictionary, run: Dictionary, id: String) -> bool:
	if not at_station(run, "supply"):
		return false
	match id:
		"heal": run["hp"] = minf(float(run.get("hp", 1.0)) + CACHE_HEAL, 1.0)
		"patch":
			run["shield"] = minf(float(run.get("shield", 1.0)) + CACHE_PATCH, 1.0)
			run["hull"] = minf(float(run.get("hull", 1.0)) + CACHE_PATCH, 1.0)
		"refresh": run["refreshes"] = int(run.get("refreshes", 0)) + 2
		"coins": Progress.grant(save, {"coins": cache_coins(run)})
	_advance(run)
	return true

static func cache_coins(run: Dictionary) -> int:
	return 150 + 60 * mini(int(run.get("exp", 1)), 12) * (int(run.get("step", 0)) + 1)

# SIGNAL BEACON (2026-11-26): three power cards, take one. It goes into run.cards exactly as a card
# picked in a fight does (battle _run_begin puts run.cards back through _pick_card at the start of
# every fight that follows, so it also counts toward the "any three hero cards" evolution pick there).
# Drawn with the fight's own rules for the hero on duty at his level: never an evolution or a bond,
# never a base card (those need their building standing in a fight).
static func card_levels(run: Dictionary) -> Dictionary:
	var out := {}
	var c = run.get("cards", {})
	if typeof(c) == TYPE_DICTIONARY:
		for id in c:
			out[String(id)] = int(c[id])
	return out

static func card_offers(save: Dictionary, run: Dictionary) -> Array:
	if RouteCards.on(run):
		return RouteCards.offers(save, run, "card", _offer_seed(run, 131, 2203))
	var rng := RandomNumberGenerator.new()
	rng.seed = _offer_seed(run, 131, 2203)
	var h := Heroes.read(save)
	var hero := Heroes.selected(h)
	var lvl := 99 if DevTools.on else Heroes.level(h, hero)
	return Cards.draw(card_levels(run), 3, rng, 1 + mini(int(run.get("step", 0)), 6), false, [], hero, Talents.count(save), lvl)

static func take_card(run: Dictionary, id: String) -> bool:
	if not at_station(run, "card"):
		return false
	if RouteCards.on(run):   # EXPEDITION CARDS: the beacon's free pick
		RouteCards.take(run, id)
		_advance(run)
		return true
	if Cards.CARDS.has(id):
		var c := card_levels(run)
		if int(c.get(id, 0)) < int(Cards.CARDS[id].max):
			c[id] = int(c.get(id, 0)) + 1
		run["cards"] = c
	_advance(run)
	return true

# the stop is done: he stands on the platform he flew to (run.to; without one, the first lane)
static func _advance(run: Dictionary) -> void:
	var skip := bool(run.get("skip", false))
	var ln := links(run)
	if skip:   # thrown by a slipstream: the row between is passed, not cleared
		run["at"] = int(run.get("to", 0))
		var path2: Array = run.get("path", [0])
		path2.append(-1)
		path2.append(int(run.at))
		run["path"] = path2
	elif not ln.is_empty():
		var to := int(run.get("to", ln[0]))
		if not ln.has(to):
			to = int(ln[0])
		run["at"] = to
		var path: Array = run.get("path", [0])
		path.append(to)
		run["path"] = path
	run.erase("to")
	run.erase("skip")
	run.erase("falls")
	if has_board(run):   # the stones he walked in this gap are behind him now (the page draws the trail)
		var walked: Array = run.get("stones", []) if run.get("stones") is Array else []
		var here: Array = []
		if run.get("trail") is Array:
			for s in run.trail:
				if int(s) >= 0:
					here.append(int(s))
		if on_stone(run) >= 0:
			here.append(on_stone(run))
		walked.append(here)
		if skip:
			walked.append([])
		run["stones"] = walked
	run.erase("on")
	run.erase("trail")
	run["step"] = int(run.get("step", 0)) + (2 if skip else 1)
	run["cleared"] = int(run.get("cleared", 0)) + 1
	run["node"] = ""
	run.erase("rage")

# the battle reports a fight: the state it ended in carries on, or the run ends
static func fight_done(run: Dictionary, won: bool, hp_share: float, shield_share: float, hull_share: float, cards: Dictionary) -> void:
	if not won:
		lose_life(run)
		return
	run["hp"] = clampf(hp_share, 0.05, 1.0)
	run["shield"] = clampf(shield_share, 0.0, 1.0)
	run["hull"] = clampf(hull_share, 0.05, 1.0)
	if RouteCards.on(run):   # EXPEDITION CARDS: nothing is picked inside a fight; what the cards mend after a win
		var mend := RouteCards.after(run)
		run["hp"] = minf(float(run.hp) + float(mend.hp), 1.0)
		run["shield"] = minf(float(run.shield) + float(mend.shield), 1.0)
	else:
		run["cards"] = cards.duplicate()
	var kind0 := String(run.get("node", ""))
	var raged0 := kind0 == "fight" and raged(run)   # (an ENRAGED PACK: read before _advance clears it)
	var elite := kind0 == "elite" and not RouteCards.on(run)
	if elite:
		run["refreshes"] = int(run.get("refreshes", 0)) + 1
	var final := String(run.get("node", "")) == "boss"
	if final and last_stage(run):   # the last stage's final platform: the expedition is beaten
		run["won"] = true
		run["alive"] = false
		run["ended"] = now()
		run["stages_done"] = int(run.get("stages", 1))
	_advance(run)
	if final and bool(run.get("alive", true)):   # a stage's final platform: he flies on to the next stage
		next_stage(run)
	if elite:
		run["prize"] = int(run.get("step", 0))   # an ELITE PRIZE waits on the map (the stop it was won at)
	if RouteCards.on(run) and bool(run.get("alive", true)):   # EXPEDITION CARDS: every won fight pays a pick (prize_offers)
		run["prize"] = int(run.get("step", 0)) + 100 * int(run.get("cleared", 0))
		run["prize_k"] = "rage" if raged0 else kind0   # (an enraged pack pays an elite-grade offer, one pick: prize_offers)
		run.erase("prize_n")

# ELITE PRIZE (2026-11-27, Rudy: "if you face an elite wave, then you get something really worth it"):
# a won elite fight leaves run.prize in the save; back on the map a prize sheet offers three cards
# (the Signal beacon's rules: plain cards this hero may hold, never an evolution, a bond or a base
# card) and the one taken is carried at PRIZE_LEVELS levels at once, never past its top level. It
# waits in the save until it is taken (the page opens the sheet again; he cannot fly on before, see
# can_go) and take_prize erases it, so it is paid once.
const PRIZE_LEVELS := 2

static func prize_due(run: Dictionary) -> bool:
	return run.has("prize") and bool(run.get("alive", true))

static func prize_offers(save: Dictionary, run: Dictionary) -> Array:
	if not prize_due(run):
		return []
	if RouteCards.on(run):
		var pk := String(run.get("prize_k", "fight"))
		return RouteCards.offers(save, run, "elite" if pk == "rage" else pk, int(run.get("seed", 1)) * 211 + int(run.get("prize", 0)) * 3371 + 5)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 211 + int(run.get("prize", 0)) * 3371 + int(run.get("at", 0)) * 7 + 5
	var h := Heroes.read(save)
	var hero := Heroes.selected(h)
	var lvl := 99 if DevTools.on else Heroes.level(h, hero)
	return Cards.draw(card_levels(run), 3, rng, 1 + mini(int(run.get("step", 0)), 6), false, [], hero, Talents.count(save), lvl)

# how many levels a prize card would add now (PRIZE_LEVELS, fewer near its top level)
static func prize_gain(run: Dictionary, id: String) -> int:
	if not Cards.CARDS.has(id):
		return 0
	return clampi(int(Cards.CARDS[id].max) - int(card_levels(run).get(id, 0)), 0, PRIZE_LEVELS)

# take the prize ("" or a card not on offer = nothing, but the prize is still spent: an empty offer
# must not hold the run up). Returns the levels added; false-y 0 also when no prize was due.
static func take_prize(save: Dictionary, run: Dictionary, id: String) -> int:
	if not prize_due(run):
		return 0
	if RouteCards.on(run):
		return take_prizes(save, run, [id])
	var gain := prize_gain(run, id) if prize_offers(save, run).has(id) else 0
	if gain > 0:
		var c: Dictionary = run.get("cards", {}) if run.get("cards") is Dictionary else {}
		c[id] = int(c.get(id, 0)) + gain
		run["cards"] = c
	run.erase("prize")
	return gain

# EXPEDITION CARDS (RouteCards): every won fight leaves a pick (run.prize, run.prize_k = the stop it was:
# fight / elite / champ / boss). prize_picks = how many of the three he takes (an elite: TWO);
# take_prizes takes them (cards not on offer are ignored) and the prize is spent.
static func prize_picks(save: Dictionary, run: Dictionary) -> int:
	if not prize_due(run):
		return 0
	return mini(int(run.get("prize_n", RouteCards.picks_for(String(run.get("prize_k", "fight"))))), prize_offers(save, run).size()) if RouteCards.on(run) else 1

static func take_prizes(save: Dictionary, run: Dictionary, ids: Array) -> int:
	if not prize_due(run):
		return 0
	var offers := prize_offers(save, run)
	var left := prize_picks(save, run)
	var got := 0
	for id in ids:
		if got < left and offers.has(String(id)) and RouteCards.take(run, String(id)):
			got += 1
	run.erase("prize")
	run.erase("prize_k")
	run.erase("prize_n")
	return got

static func over(run: Dictionary) -> bool:
	return not run.is_empty() and not bool(run.get("alive", true))

# THE PRIZE of expedition n, paid ONCE (an expedition cannot be beaten twice): it grows with the
# number through expedition 12 (coins 1,000 a number; Uncommon keys 1 .. 4; an Epic key from
# expedition 3, two from 9; a weapon material: Scrap Barrels, then Focus Lenses from 5, Prime Coils
# from 9; crystals 10 .. 40, 275 over the twelve). Past 12 the prize is the same every time (PRIZE_LATE).
const PRIZE_CRYSTALS := [10, 10, 15, 15, 20, 20, 25, 25, 30, 30, 35, 40]
const PRIZE_LATE := {"coins": 8000, "key_u": 2, "key_e": 1, "crystals": 15, "suitpatch": 8, "servojoint": 4, "herocore": 2, "beacon": 3}
const CONSOLE_COINS := 250   # a failed attempt: this x the expedition's number (12 at most) for every stage cleared
static func prize(n: int) -> Dictionary:
	if n > PRIZE_CRYSTALS.size():
		return PRIZE_LATE.duplicate()
	n = maxi(n, 1)
	var out := {"coins": 1000 * n, "key_u": 1 + n / 4, "crystals": int(PRIZE_CRYSTALS[n - 1])}
	if n >= 3:
		out["key_e"] = 2 if n >= 9 else 1
	out["coil" if n >= 9 else ("lens" if n >= 5 else "barrel")] = 2
	# THE HERO LINE'S HOME (HERO-PROGRESSION-PLAN.md section 9, 2026-12-04; first numbers): Suit Patches, Servo Joints
	# from expedition 3, Hero Cores from 6
	out["suitpatch"] = 4 + n
	if n >= 3:
		out["servojoint"] = 1 + n / 3
	if n >= 6:
		out["herocore"] = 1 + (n - 6) / 3
	# RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8): 3 a first clear, an Epic-tagged beacon at expeditions 4, 8 and 12
	out["beacon"] = 3
	if n % 4 == 0:
		out["beacon_e"] = 1
	if Beacons.STELLAR_EXP.has(n):   # THE STELLAR BEACON (beacons.gd): one at the first clears of expeditions 2, 6 and 10
		out["stellar"] = 1
	return out

# what an attempt pays when it ends: beaten = the expedition's prize; failed = coins only, by the
# stages cleared (none cleared: nothing)
static func reward(run: Dictionary) -> Dictionary:
	if bool(run.get("won", false)):
		return prize(int(run.get("exp", 1)))
	var st := int(run.get("stages_done", 0))
	return {"coins": CONSOLE_COINS * mini(int(run.get("exp", 1)), 12) * st} if st > 0 else {}

# WHAT COMES NEXT, as the attempt-over screen says it (sweep 2026-12-02: it read "Expedition 3 opens in 24 h" and
# "Locked for 8 h" from the constants; the wait really runs from when the attempt ENDED, so one that timed out
# while he was away may be open again already, and the next expedition also waits for its campaign stage).
# The same sums collect writes (next_at, lock_at) and can_start reads (stage_ok); dev mode waits for nothing.
static func next_text(save: Dictionary, run: Dictionary) -> String:
	var n := int(run.get("exp", 1))
	var won := bool(run.get("won", false))
	var wait := 0 if DevTools.on else maxi(int(run.get("ended", now())) + (NEXT_OPENS_HOURS if won else LOCK_HOURS) * 3600 - now(), 0)
	if not won:
		return ("Locked for %s, then a new roll" % span_text(wait)) if wait > 0 else "Ready to try again"
	if not DevTools.on and int(save.get("stage_unlocked", 1)) < open_stage(n + 1):
		return "Expedition %d opens after stage %d" % [n + 1, open_stage(n + 1) - 1]
	return ("Expedition %d opens in %s" % [n + 1, span_text(wait)]) if wait > 0 else ("Expedition %d is open" % (n + 1))

# collect the reward of a finished run; returns it ({} = nothing to collect)
static func collect(save: Dictionary) -> Dictionary:
	var run := active(save)
	if run.is_empty() or not over(run):
		return {}
	var r := reward(run)
	if not r.is_empty():
		Progress.grant(save, r)
	var e := _exped(save).duplicate()
	var ended := int(run.get("ended", now()))
	if bool(run.get("won", false)):   # beaten for good: the next one opens NEXT_OPENS_HOURS after the win
		e["done"] = maxi(done(save), int(run.get("exp", 1)))
		e["next_at"] = ended + NEXT_OPENS_HOURS * 3600
		e["lock_at"] = 0
		var won = save.get("runs_won", {})
		if typeof(won) != TYPE_DICTIONARY:
			won = {}
		won["e%d" % int(run.get("exp", 1))] = 1   # (the "Win an Expedition" trophy counts these)
		save["runs_won"] = won
	else:   # a failed attempt: locked for LOCK_HOURS from the moment it ended, then re-rolled
		e["done"] = done(save)
		e["lock_at"] = ended + LOCK_HOURS * 3600
	save["exped"] = e
	run["claimed"] = true
	save["run"] = run
	if r.is_empty():
		r = {"coins": 0}   # (collected, with nothing in it)
	return r

# THREE LIVES, THEN A LOCKOUT (2026-11-27, Rudy: "maybe you have 3 chances to die and go back and do
# it ... after you completely lose, you don't get to try for another day ... but then it's not the
# same. It's completely different").
# A run has LIVES lives. A LOST FIGHT costs one and puts him back on the platform he flew from, as he
# was BEFORE that fight: a fight writes nothing to the run until it is won (fight_done), so the run in
# the save IS the snapshot: health, shield, hull, cards and field works are untouched by a loss; only
# the life is spent, and the stone he stood on is behind him (he is back on his stop). The stop he
# failed stays open: he may try it again (THE SAME FIGHT: its stage and waves are fixed by the seed,
# see vary) or go another way.
# Out of lives: the run is over (run-over screen, the reward for the stops cleared). ABANDONING a run
# is a lost run too (else abandon-and-restart would dodge the lockout).
# LOCKOUT: collecting a LOST run closes that planet's expedition (all its routes) for LOCK_HOURS from
# the moment it was lost; the next run there has a new seed, so a new layout. A WON run does not lock
# (LOCK_ON_WIN: one line to change). Dev mode ignores the lockout.
const LIVES := 3
const LOCK_HOURS := 8    # (Rudy 2026-11-27: 8, was 24: losing already costs the attempt and its cards; "come back tonight")
static var NOW := -1   # (the checks set a clock; -1 = the real one)
# A LOST LIFE MENDS (a dial, OFF at 0.0; REVIEW-expedition-balance.md): today a lost life gives nothing back, so a
# hero who reaches a forced platform at 5% health loses the same fight three times running and the three lives are
# worth one. Above 0, a lost life (not the last) lifts his health, the shield and the hull to at least this share.
static var LIFE_MEND := 0.5   # (2026-11-30: ON. With it and LIFE_EASE the fight after a lost life is won about 3 times in 4, without them 2 in 5)

static func now() -> int:
	return NOW if NOW >= 0 else int(Time.get_unix_time_from_system())

static func lives_left(run: Dictionary) -> int:
	return clampi(int(run.get("lives", LIVES)), 0, max_lives(run))

# the most lives this attempt can hold: LIVES and one for every life card held (Spare Wings). The cap was LIVES
# alone, so a life card taken with all three lives left was clamped away on the next loss (sweep 2026-12-02)
static func max_lives(run: Dictionary) -> int:
	var extra := 0
	var h := RouteCards.held(run)
	for id in h:
		extra += int(RouteCards.CARDS[id].get("life", 0)) * int(h[id])
	return LIVES + extra

static func lose_life(run: Dictionary) -> void:
	run["lives"] = lives_left(run) - 1
	run["lost"] = int(run.get("lost", 0)) + 1
	run["falls"] = int(run.get("falls", 0)) + 1   # (lives lost since he last cleared a stop: life_ease)
	if LIFE_MEND > 0.0 and lives_left(run) > 0:   # (off by default, see LIFE_MEND)
		for k in ["hp", "shield", "hull"]:
			run[k] = maxf(float(run.get(k, 1.0)), LIFE_MEND)
	run["node"] = ""
	run.erase("rage")
	run.erase("to")
	run.erase("skip")
	run.erase("on")
	run.erase("trail")
	if lives_left(run) <= 0:
		run["alive"] = false
		run["ended"] = now()

static func abandon(run: Dictionary) -> void:
	if bool(run.get("alive", true)):
		run["alive"] = false
		run["won"] = false
		run["ended"] = now()

# A NEW SEED EVERY RUN: never the seed of the run before, and a layout family other than the last
# one's, so two runs in a row cannot look the same (save "run_last" = {seed, shape})
static func fresh_seed(save: Dictionary, route: int, rng: RandomNumberGenerator = null) -> int:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var last = save.get("run_last", {})
	if typeof(last) != TYPE_DICTIONARY:
		last = {}
	var sd := 1
	for attempt in 40:
		sd = rng.randi() % 1000000 + 1
		if sd != int(last.get("seed", 0)) and shape_of(sd, route) != String(last.get("shape", "")):
			break
	save["run_last"] = {"seed": sd, "shape": shape_of(sd, route)}
	return sd
