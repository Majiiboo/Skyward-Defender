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

const KINDS := ["kills", "wins", "ability", "bosses", "maxed", "evolve", "held"]

const STEPS := [
	{"kind": "kills",   "goal": 100,  "reward": {"coins": 150,  "shards": 3}},
	{"kind": "wins",    "goal": 5,    "reward": {"coins": 200,  "shards": 4}},
	{"kind": "ability", "goal": 25,   "reward": {"coins": 250,  "shards": 5}},
	{"kind": "kills",   "goal": 500,  "reward": {"coins": 350,  "shards": 6}},
	{"kind": "maxed",   "goal": 3,    "reward": {"coins": 450,  "shards": 8}},
	{"kind": "bosses",  "goal": 3,    "reward": {"coins": 600,  "shards": 10, "crystals": 5}},
	{"kind": "evolve",  "goal": 1,    "reward": {"coins": 800,  "shards": 12}},
	{"kind": "held",    "goal": 10,   "reward": {"coins": 1000, "shards": 15, "crystals": 5}},
	{"kind": "kills",   "goal": 2000, "reward": {"coins": 1300, "shards": 18}},
	{"kind": "kills",   "goal": 8000, "reward": {"coins": 2000, "shards": 25, "crystals": 10}},
]

# short words: "Kill 500 bugs"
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
	return UIKit.ic("ic_rank")

static func _all(save: Dictionary) -> Dictionary:
	var a = save.get("hero_q", {})
	return a if typeof(a) == TYPE_DICTIONARY else {}

static func _of(save: Dictionary, hero: String) -> Dictionary:
	var h = _all(save).get(hero, {})
	return h if typeof(h) == TYPE_DICTIONARY else {}

static func count(save: Dictionary, hero: String, kind: String) -> int:
	return maxi(int(_of(save, hero).get(kind, 0)), 0)

static func step(save: Dictionary, hero: String) -> int:
	return clampi(int(_of(save, hero).get("step", 0)), 0, STEPS.size())

static func owned(save: Dictionary, hero: String) -> bool:
	return Heroes.ROSTER.has(hero) and Heroes.owned(Heroes.read(save), hero)

# After a fight: what the hero on duty did. run = {kills, won, ability, boss (bool), maxed, evolve, held (bool)}
static func add(save: Dictionary, hero: String, run: Dictionary) -> void:
	if not Heroes.ROSTER.has(hero):
		return
	var all := _all(save).duplicate()
	var h := _of(save, hero).duplicate()
	var won := bool(run.get("won", false))
	h["kills"] = int(h.get("kills", 0)) + maxi(int(run.get("kills", 0)), 0)
	h["ability"] = int(h.get("ability", 0)) + maxi(int(run.get("ability", 0)), 0)
	h["maxed"] = int(h.get("maxed", 0)) + maxi(int(run.get("maxed", 0)), 0)
	h["evolve"] = int(h.get("evolve", 0)) + maxi(int(run.get("evolve", 0)), 0)
	if won:
		h["wins"] = int(h.get("wins", 0)) + 1
		if bool(run.get("boss", false)):
			h["bosses"] = int(h.get("bosses", 0)) + 1
		if bool(run.get("held", false)):
			h["held"] = int(h.get("held", 0)) + 1
	all[hero] = h
	save["hero_q"] = all

# one step as it stands: {i, kind, goal, progress, reward, text, state "done" | "ready" | "live" | "next" | "later"}
static func entry(save: Dictionary, hero: String, i: int) -> Dictionary:
	var s: Dictionary = STEPS[i]
	var at := step(save, hero)
	var kind := String(s.kind)
	var prog := count(save, hero, kind)
	var goal := int(s.goal)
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
	for hid in Heroes.ORDER:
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
