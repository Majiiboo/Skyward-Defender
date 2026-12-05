class_name HeroQuests
extends RefCounted
# HERO QUESTS (Rudy 2026-12-02: "each hero to have its own quests that you can unlock, like destroy 100
# bugs with Sparks"). Every hero has a LADDER of ten quests done with HIM on duty. One step is live at a
# time; claiming it opens the next. Only a hero you own can claim (a locked hero shows his ladder shut).
# Counting: battle.gd calls add() once at the end of every fight (campaign and every mode; not the Try
# window, not a borrowed-kit week) for the hero on duty. The tallies are lifetime counts from the day
# this was added (an old save starts at zero), so a later step can already be done when it opens.
# Save "hero_q": {hero: {"kills", "wins", "ability", "bosses", "maxed", "evolve", "held": n, "step": steps claimed}}.
# Pays the hero's own shards and coins, a few crystals on steps 6, 8 and 10 (REVIEW-hero-quests.md).
# HIS OWN QUESTS (2026-12-02, REVIEW-hero-quests-2.md): steps 5 and 9 ("mine") are a kind that fits the hero
# (MINE): Frost slows enemies, Orbit kills from far off... battle.gd counts it for the hero on duty only (one
# int, no allocation) at the spot where the effect already happens; the CODE_* says which spot.

const KINDS := ["kills", "wins", "ability", "bosses", "maxed", "evolve", "held"]

# which spot in the fight counts a hero's own kind (battle.gd _hq_k)
const CODE_SHOTS := 1   # a volley fired (_fire)
const CODE_ARC := 2     # a hit of his bolt that arcs on (_chain)
const CODE_SLOW := 3    # an enemy newly slowed by his shot
const CODE_BLAST := 4   # an enemy caught in his blast (the one hit and each one around)
const CODE_CRIT := 5    # a critical hit of his shot
const CODE_BURN := 6    # an enemy newly set burning by his shot
const CODE_STRAY := 7   # a hit by a stray bolt or loose scrap (lanes 40 and 47, shrapnel)
const CODE_COAT := 8    # an enemy newly coated in ink
const CODE_FAR := 9     # a kill by his shot, far from him
const CODE_CLOSE := 10  # a kill by his shot, close to him
const CODE_WISP := 11   # a kill by one of his wisps (his own bolts)
const CODE_SPLIT := 12  # his beam splits where it strikes (Prism, wave 1: battle.gd _hk_refract)
const CODE_CHAIN := 13  # his lightning jumps to an enemy (Arc: battle.gd _hk_chain)
const CODE_MOTE := 14   # a kill by one of her motes (Solstice: battle.gd _mote_zap)
const CODE_AURA := 15   # a kill by his shot inside his frost aura (Berg)
const FAR_PX := 360.0     # (Long Shot's full-crit range)
const CLOSE_PX := 280.0   # (Point Blank's outer edge; 210 px gave Blaze 1 in 100 kills on stage 5)

# hero: [kind, code, goal at step 5, goal at step 9]. Goals from one measured fight a hero on stages 5 and 20
# (SIM_KIT=auto, human pilot; REVIEW-hero-quests-2.md): his own count per kill there, times about 700 kills for
# step 5 (just after "Kill 500") and about 3,000 for step 9 (where "Kill 2,000" stood).
const MINE := {
	"rook":    ["shots",  CODE_SHOTS, 3000, 15000],
	"sparks":  ["arcs",   CODE_ARC,   1500, 6000],
	"frost":   ["slowed", CODE_SLOW,  600,  2500],
	"hollow":  ["blast",  CODE_BLAST, 2000, 8000],
	"nyx":     ["crits",  CODE_CRIT,  1500, 6000],
	"ember":   ["burned", CODE_BURN,  400,  1800],
	"orbit":   ["far",    CODE_FAR,   200,  900],
	"gizmo":   ["stray",  CODE_STRAY, 600,  2500],
	"tundra":  ["shells", CODE_SHOTS, 1500, 6000],
	"inkwell": ["coated", CODE_COAT,  700,  3000],
	"mirage":  ["wisps",  CODE_WISP,  600,  2500],
	"blaze":   ["close",  CODE_CLOSE, 60,   800],
	# wave 1 (2026-12-05): goals set by likeness, NOT measured yet (REVIEW-new-heroes-wave1.md)
	"cinder":  ["blast",  CODE_BLAST, 2000, 8000],   # (like Hollow's shell)
	"tusk":    ["close",  CODE_CLOSE, 150,  1200],   # (his reach is short: more of his kills are close than Blaze's)
	"prism":   ["splits", CODE_SPLIT, 1500, 6000],   # (about one split a hit, like Sparks' arcs)
	"arc":     ["chains", CODE_CHAIN, 2000, 8000],   # (about two jumps a bolt in a crowd)
	"solstice": ["motes", CODE_MOTE,  600,  2500],   # (like Mirage's wisps)
	"berg":    ["aura",   CODE_AURA,  80,   700],    # (his aura is small: like Blaze's close kills)
}

# a "mine" step takes the hero's own kind; "tier" picks its goal in MINE (2 = step 5, 3 = step 9)
const STEPS := [
	{"kind": "kills",   "goal": 100,  "reward": {"coins": 150,  "shards": 3}},
	{"kind": "wins",    "goal": 5,    "reward": {"coins": 200,  "shards": 4}},
	{"kind": "ability", "goal": 25,   "reward": {"coins": 250,  "shards": 5}},
	{"kind": "kills",   "goal": 500,  "reward": {"coins": 350,  "shards": 6}},
	{"kind": "mine",    "goal": 0, "tier": 2, "reward": {"coins": 450,  "shards": 8}},
	{"kind": "bosses",  "goal": 3,    "reward": {"coins": 600,  "shards": 10, "crystals": 5}},
	{"kind": "evolve",  "goal": 1,    "reward": {"coins": 800,  "shards": 12}},
	{"kind": "held",    "goal": 10,   "reward": {"coins": 1000, "shards": 15, "crystals": 5, "look_shard": 10}},   # (Look Shards: skins.gd)
	{"kind": "mine",    "goal": 0, "tier": 3, "reward": {"coins": 1300, "shards": 18}},
	{"kind": "kills",   "goal": 8000, "reward": {"coins": 2000, "shards": 25, "crystals": 10, "look_shard": 20}},
]

# the hero's own kind ("" for an unknown hero) and the spot in the fight that counts it (0 = none)
static func mine_kind(hero: String) -> String:
	return String(MINE[hero][0]) if MINE.has(hero) else ""

static func code(hero: String) -> int:
	return int(MINE[hero][1]) if MINE.has(hero) else 0

# a step's kind and goal for this hero ("mine" resolved)
static func step_kind(hero: String, s: Dictionary) -> String:
	if String(s.kind) == "mine":
		var k := mine_kind(hero)
		return k if k != "" else "kills"
	return String(s.kind)

static func step_goal(hero: String, s: Dictionary) -> int:
	if String(s.kind) == "mine":
		return int(MINE[hero][int(s.get("tier", 2))]) if MINE.has(hero) else 500
	return int(s.goal)

# short words: "Kill 500 enemies"
static func text(kind: String, goal: int) -> String:
	var n := _nice(goal)
	match kind:
		"kills":
			return "Kill %s enemies" % n
		"wins":
			return "Win %s stages" % n
		"ability":
			return "Use ability %s times" % n
		"bosses":
			return "Beat %s bosses" % n
		"maxed":
			return "Max %s cards" % n
		"evolve":
			return "Evolve a card" if goal <= 1 else "Evolve %s cards" % n
		"held":
			return "Win %s with the base above half" % n
		"shots":
			return "Fire %s shots" % n
		"arcs":
			return "Arc %s times" % n
		"slowed":
			return "Slow %s enemies" % n
		"blast":
			return "Blast %s enemies" % n
		"crits":
			return "Land %s crits" % n
		"burned":
			return "Burn %s enemies" % n
		"far":
			return "Kill %s from far off" % n
		"stray":
			return "Hit %s with stray bolts" % n
		"shells":
			return "Fire %s ice shells" % n
		"coated":
			return "Coat %s enemies in ink" % n
		"wisps":
			return "Kill %s with wisps" % n
		"close":
			return "Kill %s up close" % n
		"splits":
			return "Split %s beams" % n
		"chains":
			return "Chain lightning to %s enemies" % n
		"motes":
			return "Kill %s with motes" % n
		"aura":
			return "Kill %s in his frost aura" % n
	return kind

# the picture of a kind (pictures already in the game)
static func pic(kind: String) -> Texture2D:
	match kind:
		"kills":
			return _load("res://enemies/scout.png", "ic_kills")
		"wins":
			return UIKit.ic("q_stage", "ic_trial")
		"bosses":
			return _load("res://enemies/hive_mother.png", "ic_rank")
		"maxed":
			return _load("res://cards/pic_burst_fire.png", "ic_rank")
		"ability":
			return UIKit.ic("st_rate", "ic_energy")
		"evolve":
			return UIKit.ic("ic_energy", "ic_rank")
		"held":
			return UIKit.ic("st_def", "ic_base")
		"shots":
			return UIKit.ic("el_energy", "ic_rank")
		"arcs":
			return UIKit.ic("chip_arc", "el_electric")
		"slowed":
			return UIKit.ic("chip_cryo", "el_ice")
		"blast":
			return UIKit.ic("el_void", "ic_rank")
		"crits":
			return UIKit.ic("st_crit", "el_dark")
		"burned":
			return UIKit.ic("chip_fire", "el_fire")
		"far":
			return UIKit.ic("st_aim", "ic_rank")
		"stray":
			return UIKit.ic("chip_frag", "ic_rank")
		"shells":
			return UIKit.ic("el_ice", "ic_rank")
		"coated":
			return UIKit.ic("role_control", "ic_rank")
		"wisps":
			return UIKit.ic("role_swarm", "ic_rank")
		"close":
			return UIKit.ic("role_striker", "ic_rank")
		"splits":
			return UIKit.ic("chip_split", "el_energy")
		"chains":
			return UIKit.ic("chip_arc", "el_electric")
		"motes":
			return UIKit.ic("role_swarm", "el_electric")
		"aura":
			return UIKit.ic("chip_cryo", "el_ice")
	return UIKit.ic("ic_rank")

static func _all(save: Dictionary) -> Dictionary:
	var a = save.get("hero_q", {})
	return a if typeof(a) == TYPE_DICTIONARY else {}

# OLD SAVES (before his own kind, hero_q without "v"): a hero standing on step 5 or 9 then keeps that one
# step's old quest ("Max 3 cards" / "Kill 2,000 enemies", "legacy" = the step), so a claim he had earned
# stays his. Once per save; a later step uses his own kind.
const V := 2
const OLD := {4: ["maxed", 3], 8: ["kills", 2000]}

static func _migrate(save: Dictionary) -> void:
	var a = save.get("hero_q", null)
	if typeof(a) == TYPE_DICTIONARY and int((a as Dictionary).get("v", 0)) >= V:
		return
	var all: Dictionary = (a as Dictionary).duplicate(true) if typeof(a) == TYPE_DICTIONARY else {}
	for hid in all.keys():
		var h = all[hid]
		if typeof(h) != TYPE_DICTIONARY:
			continue
		var at := int((h as Dictionary).get("step", 0))
		if OLD.has(at):
			(h as Dictionary)["legacy"] = at
	all["v"] = V
	save["hero_q"] = all

# the step's kind and goal, an old save's kept step included
static func _kind_goal(save: Dictionary, hero: String, i: int) -> Array:
	if OLD.has(i) and int(_of(save, hero).get("legacy", -1)) == i:
		return OLD[i]
	var s: Dictionary = STEPS[i]
	return [step_kind(hero, s), step_goal(hero, s)]

static func _of(save: Dictionary, hero: String) -> Dictionary:
	var h = _all(save).get(hero, {})
	return h if typeof(h) == TYPE_DICTIONARY else {}

static func count(save: Dictionary, hero: String, kind: String) -> int:
	return maxi(int(_of(save, hero).get(kind, 0)), 0)

static func step(save: Dictionary, hero: String) -> int:
	return clampi(int(_of(save, hero).get("step", 0)), 0, STEPS.size())

static func owned(save: Dictionary, hero: String) -> bool:
	return Heroes.released(hero) and Heroes.owned(Heroes.read(save), hero)   # (a new hero not released yet has no ladder: Heroes.released)

# After a fight: what the hero on duty did. run = {kills, won, ability, boss (bool), maxed, evolve, held (bool), mine (his own kind)}
static func add(save: Dictionary, hero: String, run: Dictionary) -> void:
	if not Heroes.released(hero):
		return   # (a dev-mode fight with a new hero not released yet leaves no tally in the save)
	_migrate(save)
	var all := _all(save).duplicate()
	var h := _of(save, hero).duplicate()
	var won := bool(run.get("won", false))
	var k: int = Spotlight.QUEST_K if Spotlight.on(save, hero) else 1   # THE WEEKLY SPOTLIGHT (LONGEVITY-MAP.md 4c): his progress counts double
	h["kills"] = int(h.get("kills", 0)) + maxi(int(run.get("kills", 0)), 0) * k
	h["ability"] = int(h.get("ability", 0)) + maxi(int(run.get("ability", 0)), 0) * k
	h["maxed"] = int(h.get("maxed", 0)) + maxi(int(run.get("maxed", 0)), 0) * k
	h["evolve"] = int(h.get("evolve", 0)) + maxi(int(run.get("evolve", 0)), 0) * k
	var mk := mine_kind(hero)   # his own kind (battle.gd counts it for him only)
	if mk != "" and int(run.get("mine", 0)) > 0:
		h[mk] = int(h.get(mk, 0)) + int(run.mine) * k
	if won:
		h["wins"] = int(h.get("wins", 0)) + k
		if bool(run.get("boss", false)):
			h["bosses"] = int(h.get("bosses", 0)) + k
		if bool(run.get("held", false)):
			h["held"] = int(h.get("held", 0)) + k
	all[hero] = h
	save["hero_q"] = all

# one step as it stands: {i, kind, goal, progress, reward, text, state "done" | "ready" | "live" | "next" | "later"}
static func entry(save: Dictionary, hero: String, i: int) -> Dictionary:
	_migrate(save)
	var s: Dictionary = STEPS[i]
	var at := step(save, hero)
	var kg := _kind_goal(save, hero, i)
	var kind := String(kg[0])
	var prog := count(save, hero, kind)
	var goal := int(kg[1])
	var state := "later"
	if i < at:
		state = "done"
	elif i == at:
		state = "ready" if prog >= goal and owned(save, hero) else "live"
	elif i <= at + 2:
		state = "next"
	var rw: Dictionary = (s.reward as Dictionary).duplicate(true)
	rw["shards"] = {hero: int(rw.get("shards", 0))}
	return {"i": i, "kind": kind, "goal": goal, "progress": prog, "reward": rw, "text": text(kind, goal), "state": state}

static func ladder(save: Dictionary, hero: String) -> Array:
	var out: Array = []
	for i in STEPS.size():
		out.append(entry(save, hero, i))
	return out

static func finished(save: Dictionary, hero: String) -> bool:
	return step(save, hero) >= STEPS.size()

static func claimable(save: Dictionary, hero: String) -> bool:
	if finished(save, hero) or not owned(save, hero):
		return false
	return String(entry(save, hero, step(save, hero)).state) == "ready"

# heroes with a step ready to take
static func ready_count(save: Dictionary) -> int:
	var n := 0
	for hid in Heroes.pool():
		if claimable(save, String(hid)):
			n += 1
	return n

# take the live step (pays once, opens the next); returns the reward ({} = nothing to take)
static func claim(save: Dictionary, hero: String) -> Dictionary:
	if not claimable(save, hero):
		return {}
	var e := entry(save, hero, step(save, hero))
	var all := _all(save).duplicate()
	var h := _of(save, hero).duplicate()
	h["step"] = step(save, hero) + 1
	all[hero] = h
	save["hero_q"] = all
	Progress.grant(save, e.reward)
	return e.reward

static func _nice(v: int) -> String:   # 2000 -> "2,000"
	var s := str(v)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

static func _load(path: String, fallback: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return UIKit.ic(fallback, "ic_rank")

# ------------------------------------------------------------------ THE VETERAN LOOK (LONGEVITY-MAP.md item 3e, 2026-12-04)
# The top of the ladder promises his VETERAN colourway (skins.gd "basic/veteran", CW_SOURCE "quest": his the day the
# ladder is done). Luna paints it as a colourway of his pose: art_src/poses/<id>_basic_veteran_pose.png (and
# _portrait.png), cut by tools/cut_pose.gd into heroes/<id>/skins/basic/veteran/. Until a hero's picture is in, the
# ladder card says "coming soon" and nothing pretends to be it (no stand-in art); the day it lands, a hero whose
# ladder is done owns it at once (Skins.owned), and the card shows his picture.
const VETERAN := "basic/veteran"

static func veteran_ready(hero: String) -> bool:
	return Skins.available(hero, VETERAN)

# his veteran picture (the roster portrait first, else the pose, else his first turn frame); null while the LOOK is not
# in (veteran_ready: what the Looks drawer lists). Fixed after review: a portrait cut on its own (cut_pose.gd cuts
# _portrait and _pose from separate files) once showed "Yours" and a Looks button while the drawer had no Veteran look.
static func veteran_tex(hero: String) -> Texture2D:
	if not veteran_ready(hero):
		return null
	var dir := Skins.dir_of(hero, VETERAN)
	for f in ["portrait.png", "pose.png", "turn_1.png"]:
		if ResourceLoader.exists(dir + String(f)):
			return load(dir + String(f))
	return null
