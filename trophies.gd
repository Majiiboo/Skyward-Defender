# THE TROPHIES (TROPHY-WALL-PLAN.md): the table, what counts as earned, and the book-keeping. The page is
# trophy_wall.gd. Purely for show: NOTHING here pays, grants or unlocks anything.
#
# WHAT IS EARNED comes from the save. Most trophies read numbers the game already keeps (Progress.stat, the base,
# the Collection, looks, Horde, Boss Rush, Expeditions, the Elite ladder). The rest cannot be known from an old save,
# so they are RECORDED FROM NOW ON, once a fight, by note_run (called from Progress.record_run_in with the few facts
# battle.gd adds to the run: the hero, his health and the hull at the end, the ability count, the cards held).
# Save "tw": {"seen": {id: tier looked at}, "dates": {id: [day, day, day]} (0 = reached before the wall knew),
#   "spot": id, "heroes": [ids with a planet-boss win], "themes": [full themes won with], "evos": [evolutions
#   taken], "far": the furthest stage counted, "under": underdog wins, "sec": {secret id: day found}}.
# Six of the plan's thirty trophies need trackers inside the fight that do not exist yet, and a seventh (Against the
# Grain) describes a rule the game no longer has ("wait": true below): they
# are not on the wall until they can be earned (the plan: a plinth nobody can light makes the wall feel broken).
# The Starmetal tier is in the table ("star") but closed (STAR_OPEN): the plan ships no top tier before a sim.
# (No UIKit, no page class in here: progress.gd calls note_run, and the balance player loads it without a window.)
class_name Trophies

const KEY := "tw"
const TIER_NAMES := ["Bronze", "Silver", "Gold", "Starmetal"]
const PLINTHS := ["plinth_empty", "plinth_bronze", "plinth_silver", "plinth_gold", "plinth_star"]
const STAR_OPEN := false
const SHELVES := ["Battle", "Long Haul", "Skill", "Modes", "Secrets"]
const UNDER_LEVELS := 5       # Underdog: the hero on duty is this many levels under your best hero
const THREAD_HP := 0.05       # By a Thread: the hero's health at the end of a planet-boss win
const CLOSE_HULL := 0.10      # Close Call: the base at the end of a win
const EARNED_LOOKS := ["quest", "season", "event", "trophy"]   # Wardrobe: looks earned by play (never the Store)
const ARCHIVE_PAGES := ["enemies", "bosses", "turrets", "cards"]   # Archivist: not the heroes page (money speeds it)

# shelf: 0 Battle, 1 Long Haul, 2 Skill and Heroes, 3 Modes and Discoveries, 4 Secrets.
# "text": what one tier asks ("%s" = the tier's number); "one": the same line when that number is 1. "did": a secret's line once found.
const TROPHIES := [
	{"id": "t_hunter", "name": "Enemy Hunter", "shelf": 0, "text": "Destroy %s enemies", "tiers": [200, 3000, 30000], "star": 250000},
	{"id": "t_divers", "name": "Sky Shield", "shelf": 0, "text": "Shoot down %s Divers", "tiers": [50, 500, 5000], "star": 40000},
	{"id": "t_slayer", "name": "Boss Slayer", "shelf": 0, "text": "Beat %s planet bosses", "one": "Beat a planet boss", "tiers": [1, 5, 20], "star": 60},
	{"id": "t_flawless", "name": "Flawless", "shelf": 0, "text": "Win %s stages with 3 stars", "one": "Win a stage with 3 stars", "tiers": [1, 10, 40], "star": 100},
	{"id": "t_stars", "name": "Star Collector", "shelf": 0, "text": "Earn %s stars", "tiers": [30, 90, 180], "star": 0},
	{"id": "t_cards", "name": "Card Shark", "shelf": 0, "text": "Pick %s power cards", "tiers": [50, 500, 3000], "star": 20000},
	{"id": "t_gems", "name": "Gem Hoarder", "shelf": 1, "text": "Collect %s gems", "tiers": [500, 5000, 50000], "star": 400000},
	{"id": "t_veteran", "name": "Veteran", "shelf": 1, "text": "Reach pilot level %s", "tiers": [10, 25, 50], "star": 100},
	{"id": "t_time", "name": "Defender", "shelf": 1, "text": "Spend %s hours in battle", "one": "Spend 1 hour in battle", "tiers": [1, 10, 50], "star": 0},
	{"id": "architect", "name": "Architect", "shelf": 1, "text": "Reach %s building levels in all", "tiers": [20, 45, 70], "star": 90},
	{"id": "archivist", "name": "Archivist", "shelf": 1, "text": "Complete %s Collection pages", "one": "Complete a Collection page", "tiers": [1, 2, 3], "star": 4},
	{"id": "wardrobe", "name": "Wardrobe", "shelf": 1, "text": "Earn %s looks by playing", "tiers": [2, 5, 10], "star": 20},
	{"id": "scratch", "name": "Not a Scratch", "shelf": 2, "text": "Win %s stages with hero and base unhurt", "tiers": [1, 10, 40], "star": 25, "wait": true},
	{"id": "cleankill", "name": "Clean Kill", "shelf": 2, "text": "Beat %s planet bosses unhurt", "tiers": [1, 5, 20], "star": 20, "wait": true},
	{"id": "steady", "name": "Steady Hands", "shelf": 2, "text": "Win stage %s flying by hand", "tiers": [10, 25, 40], "star": 60, "wait": true},
	{"id": "autopilot", "name": "Autopilot Ace", "shelf": 2, "text": "Win stage %s on AUTO", "tiers": [10, 25, 40], "star": 60, "wait": true},
	{"id": "underdog", "name": "Underdog", "shelf": 2, "text": "Win %s new stages with a hero 5 levels under your best", "one": "Win a new stage with a hero 5 levels under your best", "tiers": [1, 5, 15], "star": 30},
	{"id": "everyhero", "name": "Every Hero", "shelf": 2, "text": "Beat a planet boss with %s different heroes", "tiers": [2, 4, 8], "star": 12},
	{"id": "horde", "name": "Horde Climber", "shelf": 3, "text": "Reach wave %s in Horde", "tiers": [10, 20, 28], "star": 34},
	{"id": "bossrush", "name": "Boss Rusher", "shelf": 3, "text": "Clear %s rounds of Boss Rush", "tiers": [8, 16, 22], "star": 26},
	{"id": "pathfinder", "name": "Pathfinder", "shelf": 3, "text": "Win %s different Expeditions", "one": "Win an Expedition", "tiers": [1, 3, 6], "star": 0},
	{"id": "elite", "name": "Elite", "shelf": 3, "text": "Clear %s Elite stages", "tiers": [5, 15, 30], "star": 45},
	{"id": "recipe", "name": "Recipe Book", "shelf": 3, "text": "Take %s different evolutions", "one": "Take an evolution", "tiers": [1, 0, 0], "star": 0},   # (Silver = a quarter, Gold = half of Cards.FUSIONS: recipe_tiers)
	{"id": "themes", "name": "Theme Master", "shelf": 3, "text": "Win with %s different full base themes", "one": "Win with a full base theme", "tiers": [1, 2, 3], "star": 5},
	{"id": "thread", "name": "By a Thread", "shelf": 4, "secret": true, "did": "Beat a planet boss with your hero under 5% health."},
	{"id": "closecall", "name": "Close Call", "shelf": 4, "secret": true, "did": "Won a stage with the base under 10%."},
	{"id": "comeback", "name": "Comeback", "shelf": 4, "secret": true, "did": "Beat the stage that stopped you three times.", "wait": true},
	{"id": "nova", "name": "Nova Storm", "shelf": 4, "secret": true, "did": "One Core Pulse destroyed 30 bugs.", "wait": true},
	{"id": "barehands", "name": "Bare Hands", "shelf": 4, "secret": true, "did": "Beat a planet boss without your ability."},
	{"id": "grain", "name": "Against the Grain", "shelf": 4, "secret": true, "did": "Beat a planet boss with the element she shrugs off.", "wait": true},   # (review rv_trophy: no element is resisted since 7 Dec, Heroes.FAMILIES "resist" is unused data: off the wall and not recorded until Rudy rewords or drops it)
]

# ================================================================================================== the data

static func def_of(id: String) -> Dictionary:
	for t in TROPHIES:
		if String(t.id) == id:
			return t
	return {}

# the trophies on the wall today (the ones waiting for a fight tracker are left out)
static func open_list() -> Array:
	var out: Array = []
	for t in TROPHIES:
		if not bool((t as Dictionary).get("wait", false)):
			out.append(t)
	return out

static func shelf_list(shelf: int) -> Array:
	var out: Array = []
	for t in open_list():
		if int(t.shelf) == shelf:
			out.append(t)
	return out

static func is_secret(t: Dictionary) -> bool:
	return bool(t.get("secret", false))

# the tier numbers of a trophy (secrets: one step)
static func tiers_of(t: Dictionary) -> Array:
	if is_secret(t):
		return [1]
	if String(t.id) == "recipe":
		var n := Cards.FUSIONS.size()
		return [1, maxi(ceili(n * 0.25), 2), maxi(ceili(n * 0.5), 3)]
	var out: Array = Array(t.tiers).duplicate()
	if STAR_OPEN and int(t.get("star", 0)) > 0:
		out.append(int(t.star))
	return out

# the save's block with every key in place (a copy: write it back with save[KEY] = it)
static func block(save: Dictionary) -> Dictionary:
	var raw = save.get(KEY, {})
	var b: Dictionary = (raw as Dictionary).duplicate(true) if typeof(raw) == TYPE_DICTIONARY else {}
	for k in ["seen", "dates", "sec"]:
		if typeof(b.get(k, null)) != TYPE_DICTIONARY:
			b[k] = {}
	for k in ["heroes", "themes", "evos"]:
		if typeof(b.get(k, null)) != TYPE_ARRAY:
			b[k] = []
	b["spot"] = String(b["spot"]) if typeof(b.get("spot", null)) == TYPE_STRING else ""   # (review rv_trophy: a number here stopped the page)
	b["far"] = _n(b.get("far", -1), -1)
	b["under"] = maxi(_n(b.get("under", 0), 0), 0)
	return b

static func _n(v: Variant, otherwise: int) -> int:
	return int(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else otherwise

# one trophy's number today. light = true skips the two that list folders and the whole Collection (the end of a
# fight never needs them: they only move in the menus)
static func value(save: Dictionary, id: String, light: bool = false) -> float:
	var tw := block(save)
	match id:
		"t_hunter": return Progress.stat(save, "kills")
		"t_divers": return Progress.stat(save, "kills_diver")
		"t_slayer": return Progress.stat(save, "bosses")
		"t_flawless": return Progress.stat(save, "perfect")
		"t_stars": return Progress.stat(save, "stars")
		"t_cards": return Progress.stat(save, "cards")
		"t_gems": return Progress.stat(save, "gems")
		"t_veteran": return Progress.stat(save, "pilot_level")
		"t_time": return Progress.stat(save, "hours")
		"architect":
			var n := 0
			var lv: Dictionary = Base.read(save).levels
			for b in lv:
				n += int(lv[b])
			return float(n)
		"archivist":
			if light:
				return -1.0
			var pages := 0
			for cat in ARCHIVE_PAGES:
				var c := Codex.count(save, String(cat))
				if int(c[1]) > 0 and int(c[0]) >= int(c[1]):
					pages += 1
			return float(pages)
		"wardrobe":
			return -1.0 if light else float(earned_looks(save))
		"underdog": return float(int(tw.under))
		"everyhero": return float(Array(tw.heroes).size())
		"horde": return float(Horde.best(save))
		"bossrush": return float(int(BossRush.best(save).n))
		"pathfinder":
			var won = save.get("runs_won", {})
			var e := 0
			if typeof(won) == TYPE_DICTIONARY:
				for i in range(1, 13):   # the twelve named expeditions (the endless one past 12 does not count)
					if int((won as Dictionary).get("e%d" % i, 0)) > 0:
						e += 1
			return float(e)
		"elite": return float(maxi(int(save.get("elite_unlocked", 1)) - 1, 0))
		"recipe": return float(Array(tw.evos).size())
		"themes": return float(Array(tw.themes).size())
	if is_secret(def_of(id)):
		return 1.0 if Dictionary(tw.sec).has(id) else 0.0
	return 0.0

# looks earned by play (hero quests, the season's free row, events, trophies), over every hero
static func earned_looks(save: Dictionary) -> int:
	var n := 0
	for hid in Heroes.pool():
		for e in Skins.looks(String(hid)):
			var all: Array = [e] + Array((e as Dictionary).get("cws", []))
			for one in all:
				var key := String((one as Dictionary).key)
				if key != "basic" and EARNED_LOOKS.has(String((one as Dictionary).source)) and Skins.owned(save, String(hid), key):
					n += 1
	return n

static func tier_for(t: Dictionary, v: float) -> int:
	var reached := 0
	var ts := tiers_of(t)
	for i in ts.size():
		if v >= float(ts[i]):
			reached = i + 1
	return reached

# every open trophy's state: {id: {"def", "value", "tier", "tiers", "seen", "dates"}}
static func states(save: Dictionary) -> Dictionary:
	var tw := block(save)
	var out := {}
	for t in open_list():
		var id := String(t.id)
		var v := value(save, id)
		out[id] = {"def": t, "value": v, "tier": tier_for(t, v), "tiers": tiers_of(t),
			"seen": int(Dictionary(tw.seen).get(id, 0)), "dates": _dates(tw, id)}
	return out

static func _dates(tw: Dictionary, id: String) -> Array:
	var raw = Dictionary(tw.dates).get(id, [])
	var out: Array = []
	if typeof(raw) == TYPE_ARRAY:
		for d in raw:
			out.append(int(d))
	return out

# [tiers reached, tiers open] over the wall (a secret is one tier; the boss plaques are shown, not scored)
static func percent(save: Dictionary) -> Array:
	var have := 0
	var total := 0
	var st := states(save)
	for id in st:
		have += int(st[id].tier)
		total += Array(st[id].tiers).size()
	return [have, total]

# THE BOOK-KEEPING: the day each tier was first reached. A tier already reached the first time the wall looks at a
# save gets day 0 ("before the wall": the save does not know when). True if the save changed.
static func sync(save: Dictionary, light: bool = false) -> bool:
	var first := not save.has(KEY)
	var tw := block(save)
	var changed := first
	var today := Progress.today()
	# (review rv_trophy) the two trophies a fight's light look skips are first read by the page: an old save that
	# fought once before it opened the wall had them dated that day although they were earned long before
	var first_full := not light and not bool(tw.get("full", false))
	if first_full:
		tw["full"] = true
		changed = true
	for t in open_list():
		var id := String(t.id)
		var v := value(save, id, light)
		if v < 0.0:
			continue
		var tier := tier_for(t, v)
		var ds := _dates(tw, id)
		while ds.size() < tier:
			ds.append(0 if first or (first_full and value(save, id, true) < 0.0) else today)
			changed = true
		if is_secret(t) and tier > 0 and int(Dictionary(tw.sec).get(id, 0)) > 0:
			ds[0] = int(tw.sec[id])
		if not ds.is_empty():
			tw.dates[id] = ds
	if int(tw.far) < 0:
		tw.far = maxi(int(save.get("stage_unlocked", 1)) - 1, 0)
		changed = true
	if changed:
		save[KEY] = tw
	return changed

# ONCE A FIGHT (Progress.record_run_in): the trophies no old save can answer are counted from here on.
# run = the fight's record; run.tw = {"hero", "kit" (a borrowed kit), "hp" and "hull" (shares left at the end),
# "abil" (abilities fired), "cards" (the card ids held at the end)}. Campaign fights only, except the evolutions.
static func note_run(save: Dictionary, run: Dictionary) -> void:
	var f = run.get("tw", null)
	if typeof(f) != TYPE_DICTIONARY:
		return
	var fresh := not save.has(KEY)
	sync(save, true)   # (a save's first meeting: what it already had is dated "before the wall", and "far" is set)
	var tw := block(save)
	var today := Progress.today()
	for cid in Array((f as Dictionary).get("cards", [])):
		if Cards.FUSIONS.has(String(cid)) and not Array(tw.evos).has(String(cid)):
			tw.evos.append(String(cid))
	var won := bool(run.get("won", false))
	var campaign := not bool(run.get("mode", false)) and not bool((f as Dictionary).get("kit", false))
	var hero := String((f as Dictionary).get("hero", ""))
	var stage := int(run.get("stage", 0))
	if won and campaign and hero != "" and stage > 0:
		var boss := String(run.get("boss", "")) == "boss"
		if boss and not Array(tw.heroes).has(hero):
			tw.heroes.append(hero)
		var live := Base.themes_live(save)
		for th in live:
			if int(live[th]) >= 4 and not Array(tw.themes).has(String(th)):
				tw.themes.append(String(th))
		if not fresh and stage > int(tw.far):   # a NEW furthest stage
			tw.far = stage
			var h := Heroes.read(save)
			var best := 0
			for hid in Heroes.pool():
				if Heroes.owned(h, String(hid)):
					best = maxi(best, Heroes.level(h, String(hid)))
			if Heroes.level(h, hero) <= best - UNDER_LEVELS:
				tw.under = int(tw.under) + 1
		var found: Array = []
		var hull := float((f as Dictionary).get("hull", 1.0))
		var hp := float((f as Dictionary).get("hp", 1.0))
		if hull > 0.0 and hull < CLOSE_HULL:
			found.append("closecall")
		if boss and hp > 0.0 and hp < THREAD_HP:
			found.append("thread")
		if boss and int((f as Dictionary).get("abil", 1)) <= 0:
			found.append("barehands")
		if boss and Heroes.element_of(hero) == String(Heroes.family(stage).get("resist", "")):
			found.append("grain")
		for sid in found:
			if bool(def_of(String(sid)).get("wait", false)):   # (review rv_trophy: a trophy that is not on the wall is not recorded either)
				continue
			if not Dictionary(tw.sec).has(sid):
				tw.sec[sid] = today
	save[KEY] = tw
	sync(save, true)

# the six planet bosses: [{"stage", "id", "name", "planet", "beaten"}] (beaten = the campaign is past her stage, or
# her first-clear prize is in "boss_trophies": the same fact, either way an old save answers it)
static func bosses(save: Dictionary) -> Array:
	var out: Array = []
	var paid: Array = []
	var bt = save.get("boss_trophies", [])
	if typeof(bt) == TYPE_ARRAY:
		for s in bt:
			paid.append(int(s))
	var su := int(save.get("stage_unlocked", 1))
	for stage in range(1, StageData.MAX_STAGE + 1):
		if StageData.boss_kind(stage) != "boss":
			continue
		var ai := StageData.area_index(stage)
		var bid := String(StageData.FAMILY_BOSS[clampi(ai, 0, StageData.FAMILY_BOSS.size() - 1)][1])
		out.append({"stage": stage, "id": bid, "name": String(StageData.AREAS[ai].get("boss", "Boss")),
			"planet": String(StageData.AREAS[ai].get("name", "")), "beaten": su > stage or paid.has(stage)})
	return out

# the trophy the spotlight shows: the one chosen (if still earned), else the highest tier, else ""
static func spotlight(save: Dictionary, st: Dictionary) -> String:
	var want := String(block(save).spot)
	if st.has(want) and int(st[want].tier) > 0:
		return want
	var best := ""
	var best_t := 0
	for t in open_list():
		var id := String(t.id)
		var tier := int(st[id].tier) * (1 if not is_secret(t) else 3)   # (a secret stands on gold)
		if tier > best_t:
			best_t = tier
			best = id
	return best

static func date_text(day: int) -> String:
	if day <= 0:
		return "Earned"
	var d := Time.get_date_dict_from_unix_time(day * 86400)
	return "%d %s %d" % [int(d.day), ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][int(d.month) - 1], int(d.year)]

static func plinth_of(t: Dictionary, tier: int) -> String:
	if tier <= 0:
		return "plinth_empty"
	return "plinth_gold" if is_secret(t) else String(PLINTHS[clampi(tier, 0, PLINTHS.size() - 1)])
