class_name Energy
extends RefCounted
# Power tokens (Rudy, dev137): playing a stage and a Patrol fill cost tokens. They refill
# by themselves, one every REGEN_S up to MAX; rewards and refills can take you above MAX.
# Every way into a battle (Home, Modes, Stage Map, Quests, the end screen's Next / Retry)
# calls try_play() first; Patrol's Claim again (Fill now before 7 Dec) calls try_spend(PATROL_FILL[n]) (collecting is free since 2026-12-05).
# Save: "energy": tokens, "energy_t": unix time the next token started counting from.
# THE PLAYER'S WORD IS "FUEL" (2026-12-02 sweep): "power" also meant the hero's POWER rating and the power
# cards, so the currency got its own word (same lightning icon). Every screen takes it from WORD; the code
# keeps saying energy / power tokens.

const WORD := "Fuel"
const COL := Color(0.44, 0.94, 0.72)   # the bolt's colour (the "not enough" sheet, the "+30" on Home's counter)

static func bolt() -> Texture2D:   # the Fuel counter's own picture (icons/ic_bolt.svg)
	return load("res://icons/ic_bolt.svg")
const MAX := 60
const REGEN_S := 360.0          # one token every 6 minutes (empty to full in 6 hours)
const STAGE_COST := 5
const ELITE_COST := 8
const PATROL_FILL := [5, 10]   # Patrol's instant fills, the first and the second of the day (collecting is free: Patrol, 2026-12-05)
# The tutorial stages cost nothing in Normal mode (Rudy, dev138: stages 1-5). 2026-11-30 (REVIEW-economy.md):
# 1-4. Stage 5 is a BOSS stage: every win pays a Keycard, an essence, hero shards, a Cell and sure salvage,
# so a free stage 5 was an endless farm that power never limited (about 27 wins an hour: 27 Keycards and
# 54 shards an hour for nothing). It now costs power like every other boss stage; a new player starts with
# a full bar of 60, so his first run through 1-5 is not held up. Back to 5 = this one number.
const FREE_STAGES := 4
# FUEL IS EARNED BACK (Rudy 7 Dec, SETTLED-2026-12-07.md FIRST-HOUR FIXES (e1)-(e3); no Fuel in pods. A LOSS: since 8 Dec
# (COMBAT-PLAN.md section 5.1) a lost Standard campaign stage not cleared before gives LOSS_BACK back, below; it was
# "no refund on a loss",
# pods). First guesses for the balance pass:
const LEVEL_FUEL := 30          # (e1) every pilot level up (battle.gd _end_run, through level_gain): over MAX up to the cap below
# THE LEVEL-UP CAP (APPROVED 8 Dec, SETTLED-2026-12-07.md game-wide review "Fuel"; IMPLEMENTATION-QUEUE 4.01): a level up
# lifts Fuel to capacity + LEVEL_OVER at most (60 + 30 = 90). Fuel already above that is kept, never taken away. Every
# other source (quests, the Daily pack, the crystal refill) is not capped. Measured in REVIEW-fuelcap.md: the first-hour
# replay read 215 at stage 15 before, 90 after. A first number for the balance pass.
const LEVEL_OVER := 30
const LOSS_BACK := 2            # of a stage's STAGE_COST, on a lost uncleared Standard stage (battle.gd _c2a_loss_fuel)
const DAILY_PACK_FUEL := 10     # (e3) the free Daily pack in the Store (store.gd PACKS_FREE "daily")
# (e2) the first-hour career quests pay Fuel too: Progress.CAREER ("fuel" in a reward, Progress.grant)
const REFILL := 30              # tokens a crystal refill gives
const REFILL_PRICE := 50        # crystals

# FUEL IN USE (Home's counter, hub.gd fuel_shown; the Store's Supplies > Fuel card): once a stage the player can pick
# costs, or Patrol (which costs fuel) is open. Before that nothing asks for it, so nothing shows or sells it.
static func in_use(s: Dictionary) -> bool:
	return StageData.stage_top(s) > FREE_STAGES or Unlocks.open(s, "patrol")

# what a stage costs: Elite always pays; the first FREE_STAGES Normal stages are free (stage 0 = unknown, full price)
static func cost(elite: bool, stage: int = 0) -> int:
	if elite:
		return ELITE_COST
	return 0 if stage >= 1 and stage <= FREE_STAGES else STAGE_COST

# Tokens now, with the refill since last time counted in (changes `save`).
static func update(save: Dictionary) -> int:
	var now := Time.get_unix_time_from_system()
	var e := int(save.get("energy", MAX))
	var t := float(save.get("energy_t", now))
	if e < MAX:
		var gained := int((now - t) / REGEN_S)
		if gained > 0:
			e = mini(MAX, e + gained)
			t += gained * REGEN_S
	if e >= MAX:
		t = maxf(t, now)   # never backwards: a clock set back must not start the refill hours early (night round 4)
	save["energy"] = e
	save["energy_t"] = t
	return e

# seconds until the next token (0 when full)
static func next_in(save: Dictionary) -> int:
	var e := update(save)
	if e >= MAX:
		return 0
	return int(ceil(REGEN_S - (Time.get_unix_time_from_system() - float(save.energy_t))))

static func try_spend(save: Dictionary, n: int) -> bool:
	var e := update(save)
	if e < n:
		return false
	var was_full := e >= MAX
	save["energy"] = e - n
	if was_full:
		save["energy_t"] = maxf(Time.get_unix_time_from_system(), float(save.get("energy_t", 0.0)))   # the refill clock starts now (never backwards)
	return true

# Pay for a stage from the saved file; true = go ahead. Shows the "not enough" box on
# `parent` otherwise.
static func try_play(parent: Control, elite: bool, stage: int = 0) -> bool:
	# THE FIRST MINUTES (10.l): a new save with no building yet starts no fight; he is taken to the choice of three
	# instead, before anything is charged (first_minutes.gd FM.gate; never an older save, never dev mode)
	if FM.gate(parent):
		return false
	var c := cost(elite, stage)
	if DevTools.on:
		return true   # dev mode: power tokens never gate a fight
	if c <= 0:
		return true
	var s := Progress.read()
	if try_spend(s, c):
		Progress.write(s)
		return true
	show_short(parent, c)
	return false

# EARNED FUEL: `n` more, above MAX if it comes to that (the refill clock simply waits while it is over). Every gain is
# also noted in save "fuel_fly", so Home flies the bolt to its counter and shows "+n" as it lands (hub.gd _fly_fuel),
# whichever page or fight paid it.
static func gain(save: Dictionary, n: int) -> void:
	if n <= 0:
		return
	var e := update(save)
	save["energy"] = e + n
	save["fuel_fly"] = int(save.get("fuel_fly", 0)) + n

# the highest a level up can lift Fuel to (capacity + LEVEL_OVER)
static func level_cap() -> int:
	return MAX + LEVEL_OVER

# A PILOT LEVEL UP'S FUEL: LEVEL_FUEL a level gained, but only up to level_cap(); returns what was really added (0 when
# Fuel is already at or above the cap: nothing is taken away). Noted to fly to Home's counter as every gain.
static func level_gain(save: Dictionary, levels: int) -> int:
	if levels <= 0:
		return 0
	var room := maxi(0, level_cap() - update(save))
	var n := mini(LEVEL_FUEL * levels, room)
	gain(save, n)
	return n

static func refill(save: Dictionary) -> bool:
	if int(save.get("crystals", 0)) < REFILL_PRICE:
		return false
	save["crystals"] = int(save.get("crystals", 0)) - REFILL_PRICE
	save["energy"] = update(save) + REFILL
	return true

# seconds until the bar is full again (0 when full, or above MAX after a refill)
static func full_in(save: Dictionary) -> int:
	var e := update(save)
	if e >= MAX:
		return 0
	return next_in(save) + int(float(MAX - e - 1) * REGEN_S)

# "Full in 2h 18m" / "Full in 12m" / "Full" (the Fuel counter's sheet, Rudy's 7 Dec note 12)
static func full_text(save: Dictionary) -> String:
	var sec := full_in(save)
	if sec <= 0:
		return "Full"
	var mins := maxi(1, int(ceil(float(sec) / 60.0)))
	if mins >= 60:
		return "Full in %dh %dm" % [mins / 60, mins % 60]
	return "Full in %dm" % mins

# THE CRYSTAL TOP-UP as a sheet's button (Rudy's 7 Dec note 13: the Fuel counter's sheet and the "not enough" sheet
# both offer it; the Store sells it too, Supplies > Fuel): the gold "main" button when he can pay, else its price as
# chips with the price red (the family rule) and no button. `done` runs after a refill was paid and saved.
# (w1_store, audit finding 11) A FULL BAR DOES NOT SELL FUEL IN GOLD: gold means "the thing to do now", and at 60 / 60
# the top-up is a waste of crystals. With the bar full (and nobody short: `wanted` false) the same button is the dark
# second-rank one ("second"); what it does and costs is unchanged. The "not enough" sheet always asks in gold.
static func refill_offer(o: Dictionary, save: Dictionary, done: Callable, wanted: bool = false) -> void:
	var bolt: Texture2D = load("res://icons/ic_bolt.svg")
	if int(save.get("crystals", 0)) >= REFILL_PRICE:
		var calm: bool = not wanted and int(save.get("energy", 0)) >= MAX
		o["second" if calm else "main"] = [refill_label(), func():
			var s2 := Progress.read()
			if refill(s2):
				Progress.write(s2)
				if done.is_valid():
					done.call()]
	else:
		o["chips"] = [[bolt, "+%d" % REFILL], [UIKit.ic("ic_crystal", "ui_crystal"), str(REFILL_PRICE), UIKit.RED]]

static func refill_label() -> String:
	return "+%d %s  ·  %d CRYSTALS%s" % [REFILL, WORD.to_upper(), REFILL_PRICE, Fair.suffix(REFILL_PRICE)]

static func clock(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]

# The "not enough fuel" box: what you have, when the next one comes, a crystal refill.
static func show_short(parent: Control, need: int) -> void:
	var s := Progress.read()
	var have := update(s)
	# MENU PASS 2026-12-02: the house sheet (UIKit.sheet), as every pop-up. It was a box over a flat dim with no
	# tap-outside and no way for the phone's Back to close it. The refill is the one gold button when you can pay
	# for it; when you cannot, its price shows red as a chip (the family rule) and there is no button to press.
	var bolt: Texture2D = load("res://icons/ic_bolt.svg")
	var o := {"title": "Not enough %s" % WORD.to_lower(), "pic": bolt, "pic_px": 56, "pic_col": Color(0.44, 0.94, 0.72),
		"bar": [float(have), float(need), "%d / %d  ·  next in %s" % [have, need, clock(next_in(s))]],
		"close": "OK"}
	refill_offer(o, s, func(): parent.propagate_call("_on_energy_changed"), true)
	UIKit.sheet(parent, o)
