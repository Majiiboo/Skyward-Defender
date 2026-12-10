class_name Promotion
extends RefCounted
# Pilot ranks (Rudy, dev143, from the Slayer Legend notes): ten rank TRIALS. Each is one hard
# stage of WAVES waves built from a boss stage's wave list, with bugs far tougher than Elite
# and the boss at the end. Beat it and you are promoted for good: every rank gives PER_RANK
# more bolt damage and PER_RANK more base shield and hull, stacking (GearData.stats applies
# it). Not a stat you buy: a fight you have to win. A trial opens once its campaign stage is cleared
# (open_stage, since 2026-12-07; it was a pilot level), costs normal power tokens, and can be retried.
# Save: "promotion": ranks beaten (0-10). Modes starts a trial with start(); battle reads
# "selected_mode" == "promotion" + "promotion_rank" once and clears the mode again.

# RANKS (2026-12-07, SETTLED-2026-12-07.md Modes 4): "Promotion" is called Ranks everywhere, rank 2 is "Ensign" (it was
# "Pilot", the word the old pilot-level gate used too). A rank opens when its "stage" is CLEARED (open_stage; the late
# ones, all stage 60, also wait for the rank before them, as the ladder always did); no pilot level any more. Each rank
# has an insignia slot icons/rank_<id>.png (Luna; insignia() falls back to ic_rank, its own gold).
const RANKS := [
	{"id": "cadet",       "name": "Cadet",       "level": 10, "stage": 15, "hp": 1.3,  "count": 1.3},
	{"id": "ensign",      "name": "Ensign",      "level": 20, "stage": 30, "hp": 1.45, "count": 1.3},
	{"id": "ace",         "name": "Ace",         "level": 25, "stage": 40, "hp": 1.65, "count": 1.7},
	{"id": "comet",       "name": "Comet",       "level": 30, "stage": 55, "hp": 1.6,  "count": 2.4},
	{"id": "meteor",      "name": "Meteor",      "level": 35, "stage": 60, "hp": 1.7,  "count": 2.4},
	{"id": "nova",        "name": "Nova",        "level": 40, "stage": 60, "hp": 1.65, "count": 2.4},
	{"id": "pulsar",      "name": "Pulsar",      "level": 45, "stage": 60, "hp": 1.7,  "count": 2.0},
	{"id": "quasar",      "name": "Quasar",      "level": 50, "stage": 60, "hp": 1.75, "count": 2.6},
	{"id": "supernova",   "name": "Supernova",   "level": 55, "stage": 60, "hp": 1.85, "count": 2.7},
	{"id": "singularity", "name": "Singularity", "level": 60, "stage": 60, "hp": 1.95, "count": 2.8},
]
const PER_RANK := 0.06        # +6% bolt damage and +6% base shield / hull per rank (worth the fight)
# "level" is the RECOMMENDED pilot level, one per ten levels (Rudy, dev168: 10, then the 20s,
# 30s, 40s, 50s); "stage" is the stage a player of that level is around (balance sweep: Lv.10
# at stage 13-15, Lv.20 at 30, Lv.25 at 40, Lv.30 at 53-55, Lv.33 at 60), so the trial's bugs
# are that stage's bugs. Ranks past Lv.33 are endgame: stage 60 bugs with the "hp" and "count"
# rising. The trial is tuned for the recommended level ("level" is no longer shown or used as a gate).
# "hp" and "count" per rank: bug health and bug numbers on top of that stage's normal scaling.
# 2026-12-02 MODES RE-CHECK (REVIEW-modes-2.md): trials have no campaign crowd (battle _crowd skips them), so after
# difficulty pass 2 every rank was won 4 of 4 by the expected kit, the shield mostly above half, and raising "hp" to
# 2.4 changed nothing. "count" was 1.3-1.6; ranks 3-10 now bring more bugs (1.7-2.8), ranks 1-2 unchanged.
# "Turrets down" only on the first rank / step (stage 10-15, turrets ~10% of the damage); from
# stage 30 on it was a wall (0 of 3) wherever it sat.
# Tuned with the balance sim (dev168, human bot, the kit of a player at that stage): hp 1.2 wins
# every trial, 1.35-1.4 wins about half, 1.5 loses most (that was before the hero kit; with hero
# ATK + DEF levels in the sim kit, dev172, the same bot won 1.4 three of three, so every rank
# went up 0.15); a kit 12 stages weaker wins almost
# never (one Comet win in 3), a kit 8 stages stronger wins nearly always. Trials are a cliff:
# the real strategy is gear and turrets, not retries.
# (Elite is x1.85 health).
const GEM_XP_MULT := 1.25     # run XP comes faster in a trial: power cards sooner, a better run (Rudy)
const WAVES := 10
const XP_BONUS := 250         # pilot XP the first time a rank is won
const NO_RANK := "Rookie"

# the two difficulty knobs (the balance simulator can override them: SIM_PROMO_HP, SIM_PROMO_COUNT)
static func hp_mult(i: int) -> float:
	var e := OS.get_environment("SIM_PROMO_HP")
	return float(e) if e != "" else float(RANKS[clampi(i, 0, RANKS.size() - 1)].hp)

static func count_mult(i: int) -> float:
	var e := OS.get_environment("SIM_PROMO_COUNT")
	return float(e) if e != "" else float(RANKS[clampi(i, 0, RANKS.size() - 1)].count)

# "x1.7 to x2.4" for the ladder text
static func hp_range_text() -> String:
	var lo := 99.0
	var hi := 0.0
	for r in RANKS:
		lo = minf(lo, float(r.hp))
		hi = maxf(hi, float(r.hp))
	return "x%.1f to x%.1f" % [lo, hi]

static func rank(save: Dictionary) -> int:
	return clampi(int(save.get("promotion", 0)), 0, RANKS.size())

static func rank_name(save: Dictionary) -> String:
	var r := rank(save)
	return NO_RANK if r == 0 else String(RANKS[r - 1].name)

# the trial to take next (index into RANKS), -1 when every rank is won
static func next(save: Dictionary) -> int:
	var r := rank(save)
	return r if r < RANKS.size() else -1

# the campaign stage to CLEAR before rank `i` opens (its "stage"; no pilot level since 2026-12-07)
static func open_stage(i: int) -> int:
	return int(RANKS[clampi(i, 0, RANKS.size() - 1)].stage)

# rank `i` can be fought: it is the next one and its stage is cleared
static func rank_open(save: Dictionary, i: int) -> bool:
	return i >= 0 and i == next(save) and (DevTools.on or int(save.get("stage_unlocked", 1)) > open_stage(i))

static func unlocked(save: Dictionary) -> bool:
	return rank_open(save, next(save))

# THE INSIGNIA of rank `i` (Luna's icons/rank_<id>.png; until she paints them, the gold rank chevron)
static func insignia(i: int) -> Texture2D:
	var p := "res://icons/rank_%s.png" % String(RANKS[clampi(i, 0, RANKS.size() - 1)].id)
	return load(p) if ResourceLoader.exists(p) else UIKit.ic("ic_rank")

static func insignia_painted(i: int) -> bool:
	return ResourceLoader.exists("res://icons/rank_%s.png" % String(RANKS[clampi(i, 0, RANKS.size() - 1)].id))

# the stand-in's tint (none: see below); Luna's insignia are shown as painted
# (review 2026-12-07: the stand-in chevron is painted GOLD, so a tint over it turned muddy: a green Ace, brown
# Meteor to Singularity. It stays its own gold until Luna's ten insignia bring the rising grandeur; `i` kept for them.)
static func insignia_tint(_i: int) -> Color:
	return Color.WHITE

# damage and fortress multiplier for `ranks` ranks won
static func bonus(ranks: int) -> float:
	return 1.0 + PER_RANK * ranks

# what ONE rank gives, for good, printed under every insignia (fair play: no hidden stats, SETTLED-2026-12-07.md)
static func rank_gives() -> Array:
	return ["+%d%% attack" % roundi(PER_RANK * 100.0), "+%d%% base" % roundi(PER_RANK * 100.0)]

static func rank_gives_line() -> String:
	return "  ·  ".join(rank_gives())

static func bonus_text(ranks: int) -> String:
	return "+%d%% attack  ·  +%d%% base" % [roundi(PER_RANK * ranks * 100.0), roundi(PER_RANK * ranks * 100.0)]

# The trial's waves: WAVES waves spread over that boss stage's wave list (the boss wave stays
# last), every bug count x COUNT_MULT, bosses as they are. Same format as StageData.waves.
static func waves(i: int) -> Array:
	var src: Array = StageData.waves(int(RANKS[clampi(i, 0, RANKS.size() - 1)].stage))
	var n := src.size()
	var out: Array = []
	for k in WAVES:
		var idx := int(floor(float(k) * float(n - 1) / float(WAVES - 1)))
		var wave: Array = []
		for spec in src[idx]:
			var count := int(spec[1])
			if not StageData.is_boss(String(spec[0])):
				count = int(ceil(count * count_mult(i)))
			elif k != WAVES - 1 and idx == n - 1:
				continue   # the boss only on the last wave, even if an earlier slot maps to the boss wave
			wave.append([spec[0], count])
		out.append(wave)
	return out

# Modes: start the trial `i` (the save then sends battle into it once)
static func start(save: Dictionary, i: int) -> void:
	save["selected_mode"] = "promotion"
	save["promotion_rank"] = i

# battle: which trial the save asks for (-1 none), and the ask is used up
static func take(save: Dictionary) -> int:
	if String(save.get("selected_mode", "normal")) != "promotion":
		return -1
	save["selected_mode"] = "normal"
	return clampi(int(save.get("promotion_rank", 0)), 0, RANKS.size() - 1)

# a win of trial `i`: true when it was a promotion (the first time)
static func won(save: Dictionary, i: int) -> bool:
	if i == rank(save):
		save["promotion"] = i + 1
		return true
	return false

# ---- ELEMENT TRIALS (Rudy, dev172) ----
# Inside Promotion, one ladder per element. Only a hero OF THAT ELEMENT may fight it (the
# hero on duty). Each ladder is STEPS stages, each built from a boss stage one planet further
# on, so the ladder crosses every family: the element is strong on one planet and resisted
# on another, the real test. Bugs get ETRIAL_HP / ETRIAL_COUNT on top. The first clear of a
# step pays shards of that element's hero, coins and (on the last step) crystals; replays pay
# half the coins. Save "etrials": {element: steps cleared}; "selected_mode" == "etrial" +
# "etrial_el" / "etrial_step" once (take_etrial clears them), like the rank trials.
const ETRIAL_STAGES := [10, 20, 30, 40, 50]
const ETRIAL_HP := [1.2, 1.3, 1.4, 1.5, 1.6]
const ETRIAL_COUNT := [1.2, 1.2, 1.2, 2.4, 2.6]   # bug numbers on top, per step (all 1.2 until the 2026-12-02 modes re-check: steps 4-5 were won 8 of 8 with the shield above half; REVIEW-modes-2.md) (SIM_ETRIAL_COUNT: one value for every step)
const ETRIAL_SHARDS := [10, 15, 20, 30, 40]
const ETRIAL_COINS := [300, 600, 900, 1200, 1800]
const ETRIAL_CRYSTALS_LAST := 20
const ETRIAL_STEPS := 5

static func etrial_steps(save: Dictionary, el: String) -> int:
	var t = save.get("etrials", {})
	return clampi(int(t.get(el, 0)), 0, ETRIAL_STEPS) if typeof(t) == TYPE_DICTIONARY else 0

# the hero that carries this element (the first in the roster order)
static func etrial_hero(el: String) -> String:
	for id in Heroes.pool():
		if Heroes.element_of(id) == el:
			return id
	return Heroes.DEFAULT

# a hero of this element the player owns (the one on duty first), "" when none
static func etrial_owned_hero(save: Dictionary, el: String) -> String:
	var h := Heroes.read(save)
	var on := Heroes.selected(h)
	if Heroes.element_of(on) == el:
		return on
	for id in Heroes.pool():
		if Heroes.element_of(id) == el and Heroes.owned(h, id):
			return id
	return ""

# EVERY hero of this element he owns, the one on duty first (the Element Trials page lets him PICK, 2026-12-07)
static func etrial_owned_heroes(save: Dictionary, el: String) -> Array:
	var h := Heroes.read(save)
	var out: Array = []
	var first := etrial_owned_hero(save, el)
	if first != "":
		out.append(first)
	for id in Heroes.ORDER:
		if Heroes.element_of(id) == el and Heroes.owned(h, id) and not out.has(id):
			out.append(id)
	return out

# "" when the next step can be fought, else why not
static func etrial_why_not(save: Dictionary, el: String) -> String:
	if etrial_steps(save, el) >= ETRIAL_STEPS:
		return "Ladder complete"
	if etrial_owned_hero(save, el) == "":
		var en: String = String(Heroes.element_name(el))   # "an Electric hero", "an Ice hero"
		return "Needs %s %s hero" % ["an" if en.left(1).to_lower() in ["a", "e", "i", "o", "u"] else "a", en]
	return ""

# `hero` = who fought it: the shards are HIS when he is of that element (two heroes share an element since 2026-11-27;
# they used to go to the first of the element even when the player only owned and fought with the second)
static func etrial_reward(step: int, first: bool, el: String, hero: String = "") -> Dictionary:
	var k := clampi(step, 0, ETRIAL_STEPS - 1)
	var r := {"coins": int(ETRIAL_COINS[k]) if first else int(ETRIAL_COINS[k]) / 2}
	if first:
		r["shards"] = {(hero if hero != "" and Heroes.element_of(hero) == el else etrial_hero(el)): int(ETRIAL_SHARDS[k])}
		if k == ETRIAL_STEPS - 1:
			r["crystals"] = ETRIAL_CRYSTALS_LAST
	r["materials"] = {Materials.essence_of(el): (2 if first else 1)}   # the trial's own essence (materials.gd)
	return r

# the waves of step `k`: that boss stage's waves with more bugs (same shape as waves())
static func etrial_waves(k: int) -> Array:
	var src: Array = StageData.waves(int(ETRIAL_STAGES[clampi(k, 0, ETRIAL_STEPS - 1)]))
	var out: Array = []
	for wave in src:
		var w: Array = []
		for spec in wave:
			var count := int(spec[1])
			if not StageData.is_boss(String(spec[0])):
				count = int(ceil(count * etrial_count(k)))
			w.append([spec[0], count])
		out.append(w)
	return out

static func etrial_count(k: int) -> float:
	var e := OS.get_environment("SIM_ETRIAL_COUNT")
	return float(e) if e != "" else float(ETRIAL_COUNT[clampi(k, 0, ETRIAL_STEPS - 1)])

static func etrial_hp(k: int) -> float:
	var e := OS.get_environment("SIM_ETRIAL_HP")   # (the balance simulator's dial: one value for every step)
	return float(e) if e != "" else float(ETRIAL_HP[clampi(k, 0, ETRIAL_STEPS - 1)])

# Modes: start step `k` of the `el` ladder with that element's hero on duty. The hero he had on duty is noted
# (save "etrial_back" {was, put}) and goes back on duty afterwards (etrial_restore): the trial borrows the hero,
# it does not choose for him (sweep 2026-12-02: after an Ice trial every later stage was flown with Frost)
# `pick` = the hero he chose on the page (2026-12-07: no silent swap); "" or one not his / not of the element = the default
static func start_etrial(save: Dictionary, el: String, k: int, pick: String = "") -> void:
	var hid := pick if pick != "" and etrial_owned_heroes(save, el).has(pick) else etrial_owned_hero(save, el)
	if hid != "":
		var h := Heroes.read(save)
		var was := Heroes.selected(h)
		if was != hid:
			var back = save.get("etrial_back", {})
			if typeof(back) == TYPE_DICTIONARY and not back.is_empty() and String(back.get("put", "")) == was:
				was = String(back.get("was", was))   # two trials in a row: the hero from before the first one
			save["etrial_back"] = {"was": was, "put": hid}
		h.selected = hid
		save["hero"] = Heroes.write(h)
	save["selected_mode"] = "etrial"
	save["etrial_el"] = el
	save["etrial_step"] = k

# the hero a trial borrowed goes back: the one on duty before it. Only once no trial is waiting to start, and only
# while the trial's hero is still the one on duty (a hero he picked himself since stays). True = the save changed:
# the caller writes it. Called by the pages a fight starts from (Modes, Campaign, Expedition; Home too).
# A LEFTOVER FIGHT REQUEST (night round 2): every mode writes its ask (save "selected_mode") and goes straight to the
# fight, which takes it once. An ask whose fight never loaded (an older build wrote Horde's before the fuel was
# paid; Back while an Expedition hero was landing) stayed, and the next Campaign PLAY flew that mode instead.
# Home (on opening) and every Campaign PLAY clear it; a borrowed trial hero then goes back. True = the save changed.
static func clear_ask(save: Dictionary) -> bool:
	if String(save.get("selected_mode", "normal")) == "normal":
		return false
	save["selected_mode"] = "normal"
	etrial_restore(save)
	return true

static func etrial_restore(save: Dictionary) -> bool:
	if not save.has("etrial_back") or String(save.get("selected_mode", "normal")) == "etrial":
		return false
	var back = save.get("etrial_back")
	save.erase("etrial_back")
	if typeof(back) != TYPE_DICTIONARY:
		return true
	var h := Heroes.read(save)
	var was := String(back.get("was", ""))
	if Heroes.selected(h) == String(back.get("put", "")) and Heroes.ROSTER.has(was) and Heroes.owned(h, was):
		h.selected = was
		save["hero"] = Heroes.write(h)
	return true

# HE CHOSE A HERO HIMSELF (review 2026-12-03): the borrowed-hero note is dropped, so no page later puts the hero from
# before the trial back over his choice (he kept Frost after an Ice trial and flew him: opening Modes swapped Rook
# back in). Called wherever a hero is put on duty on purpose (Quests' hero Go here; the hero list, a new hero and a
# kit in gear.gd and loadouts.gd: see REVIEW-sweep-modes.md). True = the save changed.
static func etrial_keep(save: Dictionary) -> bool:
	if not save.has("etrial_back"):
		return false
	save.erase("etrial_back")
	return true

# battle: the element trial the save asks for ({} = none); the ask is used up
static func take_etrial(save: Dictionary) -> Dictionary:
	if String(save.get("selected_mode", "normal")) != "etrial":
		return {}
	save["selected_mode"] = "normal"
	var el := String(save.get("etrial_el", "ion"))
	return {"el": el if Heroes.ELEMENTS.has(el) else "ion", "step": clampi(int(save.get("etrial_step", 0)), 0, ETRIAL_STEPS - 1)}

# a win of step `k`: true the first time (the ladder moves on)
static func etrial_won(save: Dictionary, el: String, k: int) -> bool:
	var t = save.get("etrials", {})
	if typeof(t) != TYPE_DICTIONARY:
		t = {}
	if int(t.get(el, 0)) == k:
		t[el] = k + 1
		save["etrials"] = t
		return true
	return false

# ---- ADVANTAGES AND DISADVANTAGES (Rudy, dev172) ----
# Every rank trial and every element step carries one or two advantages and one or two
# disadvantages: named twists the fight is built around. battle.gd applies them (apply_mods),
# the ladders show them, the HUD announces them at the start.
const MODS := {
	"rapid":        {"name": "Rapid fire",     "good": true,  "text": "Fire rate +25%", "fx": {"fire_rate": 1.25}},
	"sharpshooter": {"name": "Sharpshooter",   "good": true,  "text": "Crit rate +20%", "fx": {"crit": 0.2}},
	"fortified":    {"name": "Fortified",      "good": true,  "text": "Base shield +50%", "fx": {"shield": 1.5}},
	"reinforced":   {"name": "Reinforced",     "good": true,  "text": "Pilot HP +50%", "fx": {"hero_hp": 1.5}},
	"turret_boost": {"name": "Quick charge",   "good": true,  "text": "The ability charges 50% faster", "fx": {"ability": 1.5}},
	"overcharge":   {"name": "Overcharge",     "good": true,  "text": "Power cards come 50% faster", "fx": {"xp": 1.5}},
	"swift_bugs":   {"name": "Swift enemies",     "good": false, "text": "Enemies move 25% faster", "fx": {"bug_speed": 1.25}},
	"thick_shells": {"name": "Thick shells",   "good": false, "text": "Enemies +25% health", "fx": {"bug_hp": 1.25}},
	"no_turrets":   {"name": "Base offline",   "good": false, "text": "No buildings on the base"},   # (was Turrets down; the id is kept for the tables)
	"double_spit":  {"name": "Double spit",    "good": false, "text": "Spitters spit twice as often", "fx": {"spit": 0.5}},
	"weak_shield":  {"name": "Cracked shield", "good": false, "text": "Base shield halved", "fx": {"shield": 0.5}},
	# TODAY'S MISSION only (2026-11-30, SCENARIOS below): bolder twists than a trial carries. "icon" borrows one of
	# Luna's eleven twist icons; "fx" are the numbers battle reads through fx() / fx_add().
	"thin_shells":  {"name": "Brittle enemies",   "good": true,  "text": "Enemies have half their health", "fx": {"bug_hp": 0.5}, "icon": "tw_thick_shells"},
	"frail":        {"name": "Glass pilot",    "good": false, "text": "Pilot HP halved", "fx": {"hero_hp": 0.5}, "icon": "tw_reinforced"},
	"no_shield":    {"name": "Shield down",    "good": false, "text": "The base shield starts empty", "fx": {"shield_start": 0.0}, "icon": "tw_weak_shield"},
	"jackpot":      {"name": "Jackpot",        "good": true,  "text": "Coins x3", "fx": {"coins": 3.0}, "icon": "ic_coin"},
	"rich":         {"name": "Rich pickings",  "good": true,  "text": "Coins x2", "fx": {"coins": 2.0}, "icon": "ic_coin"},
	"deadeye":      {"name": "Dead eye",       "good": true,  "text": "Crit rate +40%, crits hit twice as hard", "fx": {"crit": 0.4, "crit_dmg": 1.0}, "icon": "tw_sharpshooter"},
	"glancing":     {"name": "Glancing hits",  "good": false, "text": "Plain hits do half damage", "fx": {"damage": 0.5}, "icon": "tw_thick_shells"},
	"big_waves":    {"name": "Double waves",   "good": false, "text": "Waves arrive two at a time", "icon": "tw_swift_bugs"},
	"breach":       {"name": "Breached hull",  "good": false, "text": "The hull starts at 30%", "fx": {"hull_start": 0.3}, "icon": "tw_weak_shield"},
	"heavy":        {"name": "Heavy enemies",     "good": false, "text": "Fewer enemies, each far tougher", "fx": {"count": 0.6, "bug_hp": 1.8}, "icon": "tw_thick_shells"},
	"swarm":        {"name": "Swarm",          "good": false, "text": "Nearly twice the enemies, each weaker", "fx": {"count": 1.8, "bug_hp": 0.55}, "icon": "tw_swift_bugs"},
	"rapid2":       {"name": "Hair trigger",   "good": true,  "text": "Fire rate +50%", "fx": {"fire_rate": 1.5}, "icon": "tw_rapid"},
	"light_rounds": {"name": "Light rounds",   "good": false, "text": "Damage -25%", "fx": {"damage": 0.75}, "icon": "tw_thick_shells"},
	"card_rush":    {"name": "Card rush",      "good": true,  "text": "Power cards come twice as fast", "fx": {"xp": 2.0}, "icon": "tw_overcharge"},
	"big_shield":   {"name": "Iron dome",      "good": true,  "text": "Base shield doubled", "fx": {"shield": 2.0}, "icon": "tw_fortified"},
	"lone":         {"name": "Lone wolf",      "good": true,  "text": "Damage +40%, pilot HP +50%", "fx": {"damage": 1.4, "hero_hp": 1.5}, "icon": "tw_reinforced"},
	"ace":          {"name": "Ace",            "good": true,  "text": "The ability charges three times as fast", "fx": {"ability": 3.0}, "icon": "tw_turret_boost"},
	"slow_trigger": {"name": "Heavy trigger",  "good": false, "text": "Fire rate -30%", "fx": {"fire_rate": 0.7}, "icon": "tw_rapid"},
	"spit_storm":   {"name": "Spit storm",     "good": false, "text": "Spitters spit three times as often", "fx": {"spit": 0.34}, "icon": "tw_double_spit"},
}

# the numbers of a fight's twists: every multiplier of `key` in force, multiplied (1.0 when none) ...
static func fx(mods: Array, key: String) -> float:
	var v := 1.0
	for m in mods:
		if MODS.has(m) and MODS[m].has("fx") and MODS[m].fx.has(key):
			v *= float(MODS[m].fx[key])
	return v

# ... and the ones that add up ("crit", "crit_dmg"; 0.0 when none)
static func fx_add(mods: Array, key: String) -> float:
	var v := 0.0
	for m in mods:
		if MODS.has(m) and MODS[m].has("fx") and MODS[m].fx.has(key):
			v += float(MODS[m].fx[key])
	return v
# per rank trial (index into RANKS), good ones first
const RANK_MODS := [
	["rapid", "no_turrets"],
	["fortified", "swift_bugs"],
	["sharpshooter", "double_spit"],
	["overcharge", "thick_shells"],
	["turret_boost", "weak_shield"],
	["reinforced", "swift_bugs", "thick_shells"],
	["rapid", "sharpshooter", "no_turrets"],
	["fortified", "double_spit"],
	["overcharge", "thick_shells", "weak_shield"],
	["turret_boost", "swift_bugs", "double_spit"],
]
# per element step
const ETRIAL_MODS := [
	["rapid", "no_turrets"],
	["fortified", "swift_bugs"],
	["sharpshooter", "swift_bugs"],
	["overcharge", "double_spit"],
	["reinforced", "thick_shells", "weak_shield"],
]

# the mods of the fight: a rank trial (promo >= 0), an element step, or none
static func mods_for(promo: int, etrial: Dictionary) -> Array:
	if promo >= 0:
		return Array(RANK_MODS[clampi(promo, 0, RANK_MODS.size() - 1)])
	if not etrial.is_empty():
		return Array(ETRIAL_MODS[clampi(int(etrial.get("step", 0)), 0, ETRIAL_MODS.size() - 1)])
	return []

# "+ Rapid fire  − Swift bugs" (short, for a ladder row)
static func mods_short(mods: Array) -> String:
	var bits: Array = []
	for m in mods:
		if MODS.has(m):
			bits.append(("+ " if MODS[m].good else "− ") + String(MODS[m].name))
	return "   ".join(bits)

# the long form, one per line, for the pause menu and the start banner
static func mods_lines(mods: Array) -> Array:
	var out: Array = []
	for m in mods:
		if MODS.has(m):
			out.append("%s %s: %s" % ["ADVANTAGE" if MODS[m].good else "DISADVANTAGE", String(MODS[m].name).to_upper(), MODS[m].text])
	return out

# Luna's twist icons (icons/tw_<id>.png, cards round 2): green for an advantage, red for a
# disadvantage, so the colour says which without the words
const GOOD_COL := Color(0.55, 1.0, 0.6)
const BAD_COL := Color(1.0, 0.5, 0.55)
static func mod_icon(m: String) -> Texture2D:
	return UIKit.ic(String(MODS[m].get("icon", "tw_" + m)) if MODS.has(m) else "tw_" + m)

# a row of the twists as icon + name (a ladder row, a trial step); long = ": what it does" too
static func mods_row(mods: Array, size_px: int = 11, px: float = 20.0, long: bool = false, center: bool = false) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	if center:
		h.alignment = BoxContainer.ALIGNMENT_CENTER
	for m in mods:
		if MODS.has(m):
			var txt := String(MODS[m].name) + ((": " + String(MODS[m].text)) if long else "")
			h.add_child(UIKit.iconed(mod_icon(m), txt, size_px, GOOD_COL if MODS[m].good else BAD_COL, px))
	return h

# STAGE TWISTS (2026-11-10): from planet 2 on, a Standard stage carries one advantage and one
# disadvantage from the trial list, and the pair changes every day, so the same stage is not the
# same fight twice. Always a pair, so the day never turns a stage into a wall (the sweeps showed
# how thin the line is); the stage pays TWIST_COINS on the coins picked up. Boss stages (every
# 5th) keep their own show and have none. Home names today's pair under the stage; the battle
# banner and the pause menu already list modifiers.
const TWIST_FROM := 14   # (was 11; the first-hour ladder 2026-12-07: the twists open once stage 13 is cleared, Unlocks "twists")
const TWIST_GOOD := ["rapid", "sharpshooter", "fortified", "reinforced", "turret_boost", "overcharge"]
const TWIST_BAD := ["swift_bugs", "thick_shells", "double_spit", "weak_shield"]   # Turrets down stays a trial thing
const TWIST_COINS := 1.2
static var TWISTS := true   # the balance simulator switches them off, so its sweeps do not change with the date

static func day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

static func stage_twist(stage: int, d: int = -1) -> Array:
	if not TWISTS or stage < TWIST_FROM or stage % 5 == 0:
		return []
	if d < 0:
		d = day()
	var h: int = absi(hash(stage * 7919 + d * 104729))
	return [TWIST_GOOD[h % TWIST_GOOD.size()], TWIST_BAD[(h / 7) % TWIST_BAD.size()]]

# TODAY'S MISSION (2026-11-30, REVIEW-modes-jobs.md; it was the "Daily Challenge" of 2026-11-10: your best
# stage with three twists drawn by the date, which read the same as the Weekly Event). Now it is a small
# once-a-day RITUAL with its own face:
#   ONE NAMED SCENARIO A DAY, the same for every player: SCENARIOS below, hand-written, fourteen of them,
#   so two weeks pass before one comes round again. A scenario is a handful of MODS (their "fx" numbers do
#   the work in battle) and, for some, a different shape of waves (daily_waves).
#   THREE STEPS: win / win with at least half the hull you started with / win losing under a quarter of his health (UNTOUCHED_SHARE, Rudy 4 Dec).
#   Each step pays once a day (daily_step_reward); a replay on the same day pays only the steps not yet taken.
#   A STREAK of days won in a row, up to STREAK_MAX: each day of it adds a crystal to the first step.
#   A missed day takes ONE day off the streak, it never drops to nothing.
# It is fought on your best cleared Standard stage with bugs DAILY_HP tougher (times the scenario's own
# "hp"), never gives stars or opens stages (battle `daily`, counted as a trial). Opens once stage
# DAILY_FROM is cleared. Save "daily_day" = the day it was last won (kept from the old mode);
# "mission" (was "daily" until 2026-12-02): {"last": the day last won, "streak": n, "day": the day `steps` belongs to, "steps": 0-3}.
# A save key "daily_test" (a scenario id) forces that scenario, for tests and captures.
const DAILY_FROM := 7   # (was 5; modes spaced out, Rudy 2026-12-02: "five modes unlocked right after each other")
const DAILY_HP := 1.15
const STREAK_MAX := 7
const DAILY_STEPS := ["Win", "Keep half the hull", "Lose under 10% health"]   # (step 3 was "Pilot untouched"; its words come from UNTOUCHED_SHARE: read daily_step(i), never [2] directly)
const SCENARIOS := [
	{"id": "glass_morning", "name": "Glass Morning", "text": "Everything breaks fast today. You too.",
		"mods": ["thin_shells", "frail", "weak_shield"], "col": Color(0.62, 0.9, 1.0), "icon": "el_ice"},
	{"id": "open_sky", "name": "Open Sky", "text": "Nothing to hide behind, for better rewards.",
		"mods": ["jackpot", "no_shield"], "col": Color(1.0, 0.8, 0.3), "icon": "ic_coin"},
	{"id": "dead_eye", "name": "Dead Eye", "text": "Make every shot count.",
		"mods": ["deadeye", "glancing"], "col": Color(1.0, 0.5, 0.45), "icon": "tw_sharpshooter"},
	{"id": "rush_hour", "name": "Rush Hour", "text": "No time to breathe.",
		"mods": ["overcharge", "big_waves", "swift_bugs"], "col": Color(1.0, 0.62, 0.3), "icon": "tw_swift_bugs"},
	{"id": "last_stand", "name": "Last Stand", "text": "Already hurt. Hold the line.",
		"mods": ["rapid", "breach", "weak_shield"], "col": Color(1.0, 0.42, 0.42), "icon": "ic_base"},
	{"id": "heavy_hitters", "name": "Heavy Hitters", "text": "Few enemies today, each one a tank.",
		"mods": ["sharpshooter", "heavy"], "col": Color(0.75, 0.8, 0.9), "icon": "tw_thick_shells"},
	{"id": "swarm_day", "name": "Swarm Day", "text": "A sky full of enemies.",
		"mods": ["overcharge", "swarm"], "col": Color(0.6, 1.0, 0.55), "icon": "el_electric"},
	{"id": "quick_draw", "name": "Quick Draw", "text": "A light, fast trigger against fast enemies.",
		"mods": ["rapid2", "light_rounds", "swift_bugs"], "col": Color(0.4, 0.9, 1.0), "icon": "tw_rapid"},
	{"id": "card_shark", "name": "Card Shark", "text": "Cards at double speed. Build something silly.",
		"mods": ["card_rush", "thick_shells", "double_spit"], "col": Color(0.75, 0.6, 1.0), "icon": "tw_overcharge"},
	{"id": "iron_sky", "name": "Iron Sky", "text": "A huge shield over a pilot made of glass.",
		"mods": ["big_shield", "frail"], "col": Color(0.31, 0.88, 1.0), "icon": "tw_fortified"},
	{"id": "lone_wolf", "name": "Lone Wolf", "text": "The base is dark. It is all on the pilot.",
		"mods": ["lone", "no_turrets"], "col": Color(0.85, 0.85, 0.95), "icon": "el_dark"},
	{"id": "gold_rush", "name": "Gold Rush", "text": "Double coins, if you can keep up.",
		"mods": ["rich", "swift_bugs", "double_spit"], "col": Color(1.0, 0.85, 0.35), "icon": "ic_coin"},
	{"id": "spit_storm", "name": "Spit Storm", "text": "It rains spit. Keep moving.",
		"mods": ["fortified", "reinforced", "spit_storm"], "col": Color(0.6, 0.95, 0.5), "icon": "tw_double_spit"},
	{"id": "ace_day", "name": "Ace Day", "text": "Lean on your ability.",
		"mods": ["ace", "slow_trigger"], "col": Color(1.0, 0.7, 0.9), "icon": "tw_turret_boost"},
]
static var daily_force := ""   # a scenario id forced by the save key "daily_test" (picked up in daily_open / daily_stage)

static func daily_open(save: Dictionary) -> bool:
	daily_force = String(save.get("daily_test", ""))
	return DevTools.on or int(save.get("stage_unlocked", 1)) > DAILY_FROM

# the stage it is fought on: the furthest one cleared (never a boss stage: those keep their own show)
static func daily_stage(save: Dictionary) -> int:
	daily_force = String(save.get("daily_test", ""))
	var s := clampi(int(save.get("stage_unlocked", 1)) - 1, 1, StageData.MAX_STAGE)
	return s - 1 if s % 5 == 0 and s > 1 else s

# today's scenario. The days walk the whole list before one repeats (5 and 14 share no divisor)
static func daily_scenario(d: int = -1) -> Dictionary:
	if d < 0:
		for sc in SCENARIOS:
			if daily_force != "" and String(sc.id) == daily_force:
				return sc
		d = day()
	return SCENARIOS[(d * 5 + 3) % SCENARIOS.size()]

static func daily_mods(d: int = -1) -> Array:
	return Array(daily_scenario(d).mods)

static func daily_hp(d: int = -1) -> float:
	var e := OS.get_environment("SIM_DAILY_HP")   # (the balance simulator's dial)
	return (float(e) if e != "" else DAILY_HP) * float(daily_scenario(d).get("hp", 1.0))

# the stage's waves in today's shape: more or fewer bugs ("count"), and for Double waves two waves as one
static func daily_waves(stage: int, d: int = -1) -> Array:
	var mods := daily_mods(d)
	var cm := fx(mods, "count")
	var out: Array = []
	for wave in StageData.waves(stage):
		var w: Array = []
		for spec in wave:
			var n := int(spec[1])
			if not StageData.is_boss(String(spec[0])):
				n = maxi(int(ceil(n * cm)), 1)
			w.append([spec[0], n])
		out.append(w)
	if mods.has("big_waves"):
		var pairs: Array = []
		for i in range(0, out.size(), 2):
			var w2: Array = Array(out[i]).duplicate(true)
			if i + 1 < out.size():
				for spec in out[i + 1]:
					var found := false
					for s2 in w2:
						if String(s2[0]) == String(spec[0]):
							s2[1] = int(s2[1]) + int(spec[1])
							found = true
					if not found:
						w2.append([spec[0], int(spec[1])])
			pairs.append(w2)
		out = pairs
	return out

# until the next mission: "5h 12m" / "42m"
static func daily_left_text() -> String:
	var s := 86400 - int(Time.get_unix_time_from_system()) % 86400
	return ("%dh %02dm" % [s / 3600, (s % 3600) / 60]) if s >= 3600 else "%dm" % maxi(s / 60, 1)

static func daily_done(save: Dictionary) -> bool:
	return int(save.get("daily_day", -1)) >= day()   # ">=": a phone clock set back a day does not pay the challenge again

static func _daily(save: Dictionary) -> Dictionary:
	# its own save key "mission" (2026-12-02): it shared "daily" with the daily quests, and each broke the other
	# (Rudy's phone: a script error every 2 s on Home). An old mission record under "daily" is moved over once.
	if not save.has("mission"):
		var old = save.get("daily", {})
		if typeof(old) == TYPE_DICTIONARY and old.has("streak") and not old.has("ids"):
			save["mission"] = old
			save.erase("daily")
	var s = save.get("mission", {})
	if typeof(s) != TYPE_DICTIONARY:
		s = {}
	return {"last": int(s.get("last", -1)), "streak": clampi(int(s.get("streak", 0)), 0, STREAK_MAX),
		"day": int(s.get("day", -1)), "steps": clampi(int(s.get("steps", 0)), 0, 3)}

# the streak as it stands on day `d`: a day missed since the last win takes one off, never below nothing
static func daily_streak(save: Dictionary, d: int = -1) -> int:
	if d < 0:
		d = day()
	var s := _daily(save)
	if int(s.last) < 0:
		return 0
	return clampi(int(s.streak) - maxi(d - int(s.last) - 1, 0), 0, STREAK_MAX)

# the steps already taken today (0-3)
static func daily_steps_taken(save: Dictionary, d: int = -1) -> int:
	if d < 0:
		d = day()
	var s := _daily(save)
	return int(s.steps) if int(s.day) == d else 0

# THE THIRD STEP, LOOSENED (LONGEVITY-MAP.md item 3b, 2026-12-04): "pilot untouched" (not one point of health lost) was
# measured out of reach: the balance sim's human pilot (SIM_PILOT=human, SIM_KIT=auto) won 0 of 27 fights from stage 10
# on without a hit, also with the kit of a player 10 stages further on (REVIEW-fz-promises.md). It is now "lost less
# than a tenth of his health" (all he lost in the fight, healed or not, over his full health). One rule for the
# campaign's third star, Today's Mission step 3 (the Sunday beacon) and the weekly event's +5. A named number for the
# balance pass. Callers pass the SHARE (battle.gd _hp_share()), not the raw health.
const UNTOUCHED_SHARE := 0.25   # Rudy 2026-12-04: a quarter (a tenth was still not reached in 27 test wins)

static func untouched(hp_share: float) -> bool:
	return hp_share < UNTOUCHED_SHARE

# the words of that step, built from UNTOUCHED_SHARE so every page says the same number (fixed after review: the
# Mission page, its fight objectives and "Still open today" read a hard-coded "10%"; the stage map said "Take no damage")
static func untouched_text() -> String:
	return "Keep %d%% health" % roundi((1.0 - UNTOUCHED_SHARE) * 100.0)   # (was "Lose under 25% health": it read like an order to lose; audit of 10 Dec, w1_modes)

# Today's Mission step i (0..2) in words: read this, not DAILY_STEPS[i] (step 3 follows UNTOUCHED_SHARE)
static func daily_step(i: int) -> String:
	return untouched_text() if i == 2 else String(DAILY_STEPS[clampi(i, 0, DAILY_STEPS.size() - 1)])

# how many steps a fight reached: 0 lost, 1 won, 2 with half the starting hull left, 3 also under UNTOUCHED_SHARE of his health lost
# (the third needs the second: the steps are a ladder)
static func daily_steps(won: bool, hull_share: float, hp_share: float) -> int:
	if not won:
		return 0
	if hull_share < 0.5:
		return 1
	return 3 if untouched(hp_share) else 2

# what step i (0-2) pays; `streak` = the streak the win stands at (1-7), a crystal a day on the first step
const DAILY_CRYSTALS := [3, 2]   # the Daily Challenge's crystals: its first step (plus the streak) and its third (were 6 and 4, REVIEW-pods.md)
# `d` = the day (-1 = today): on a Thursday the middle step pays the HERO LINE in place of Alloy (HERO-PROGRESSION-PLAN.md
# section 9, 2026-12-04: one line a day by weekday; the other lines follow with build step 3)
static func daily_step_reward(save: Dictionary, i: int, streak: int = 0, d: int = -1) -> Dictionary:
	var st := daily_stage(save)
	match i:
		0: return {"coins": 200 + 30 * st, "crystals": int(DAILY_CRYSTALS[0]) + clampi(streak, 0, STREAK_MAX)}
		1:   # ONE PART LINE A DAY (HERO-PROGRESSION-PLAN.md section 9, steps 2 and 3; first numbers): Mon weapon,
			# Tue drone, Wed base, Thu hero; the other days Alloy as before
			var t1 := 3 + st / 10
			match line_day(d):
				"hero": return {"suitpatch": t1, "servojoint": 1} if st >= 25 else {"suitpatch": t1}
				"weapon": return {"barrel": t1, "lens": 1} if st >= 25 else {"barrel": t1}
				"drone": return {"rotor": t1, "gyro": 1} if st >= 25 else {"rotor": t1}
				"base": return {"alloy": 20 + 2 * st, "cell": 2 + st / 10}
			return {"alloy": 4 + st / 5}   # (was an Uncommon Keycard: Uncommon pods ran at 3 to 4 a day, REVIEW-pods.md)
		_:
			if beacon_day(d):   # Sundays: a Recruit Beacon too (HERO-PROGRESSION-PLAN.md section 9)
				return {"coins": 100 + 15 * st, "crystals": int(DAILY_CRYSTALS[1]), "beacon": 1}
			return {"coins": 100 + 15 * st, "crystals": int(DAILY_CRYSTALS[1])}

# Sunday (posmod(day, 7) == 3): the last step pays a Recruit Beacon too
const BEACON_WEEKDAY := 3
static func beacon_day(d: int = -1) -> bool:
	return posmod(day() if d < 0 else d, 7) == BEACON_WEEKDAY

# Thursday (unix day 0 was a Thursday)
const HERO_WEEKDAY := 0
static func hero_day(d: int = -1) -> bool:
	return posmod(day() if d < 0 else d, 7) == HERO_WEEKDAY

# the part line of day `d`'s middle step: posmod(day, 7) 0 = Thursday ... 4 = Monday, 5 = Tuesday, 6 = Wednesday
const LINE_DAYS := {0: "hero", 4: "weapon", 5: "drone", 6: "base"}
const LINE_DAY_NAMES := {"hero": "Thursdays", "weapon": "Mondays", "drone": "Tuesdays", "base": "Wednesdays"}
static func line_day(d: int = -1) -> String:
	return String(LINE_DAYS.get(posmod(day() if d < 0 else d, 7), ""))

# all three steps together, without the streak (what a clean first win pays; the economy check reads it)
static func daily_reward(save: Dictionary, d: int = -1) -> Dictionary:
	var out := {}
	for i in 3:
		var r := daily_step_reward(save, i, 0, d)
		for k in r:
			out[k] = int(out.get(k, 0)) + int(r[k])
	return out

# a win: true the first time today (marks the day and moves the streak)
static func daily_won(save: Dictionary, d: int = -1) -> bool:
	if d < 0:
		d = day()
	if int(save.get("daily_day", -1)) >= d:   # ">=": a clock set back never makes a new first win
		return false
	var s := _daily(save)
	s.streak = clampi(daily_streak(save, d) + 1, 1, STREAK_MAX)
	s.last = d
	if int(s.day) != d:
		s.day = d
		s.steps = 0
	save["mission"] = s
	save["daily_day"] = d
	return true

# settle a mission fight: pays every step reached that was not taken today, moves the streak on the
# first win of the day. Returns {"steps": reached this fight, "new": steps newly paid, "reward",
# "streak", "streak_up": the streak grew}
static func daily_finish(save: Dictionary, won: bool, hull_share: float, hp_share: float, d: int = -1) -> Dictionary:
	if d < 0:
		d = day()
	var got := daily_steps(won, hull_share, hp_share)
	if got <= 0:
		return {"steps": 0, "new": 0, "reward": {}, "streak": daily_streak(save, d), "streak_up": false}
	if int(_daily(save).day) > d or int(save.get("daily_day", -1)) > d:
		# the phone clock was set back past a day already played: nothing is paid again (night round 4)
		return {"steps": got, "new": 0, "reward": {}, "streak": daily_streak(save, d), "streak_up": false}
	var before := daily_streak(save, d)
	var first := daily_won(save, d)
	var s := _daily(save)
	var taken := int(s.steps) if int(s.day) == d else 0
	var reward := {}
	for i in range(taken, got):
		var r := daily_step_reward(save, i, int(s.streak), d)   # (the day it was played: its weekday picks the part line)
		for k in r:
			reward[k] = int(reward.get(k, 0)) + int(r[k])
	s.day = d
	s.steps = maxi(taken, got)
	save["mission"] = s
	if not reward.is_empty():
		Progress.grant(save, reward)
	return {"steps": got, "new": maxi(got - taken, 0), "reward": reward, "streak": int(s.streak), "streak_up": first and int(s.streak) > before}
