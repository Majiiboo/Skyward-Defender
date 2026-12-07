class_name Unlocks
extends RefCounted
# Progressive disclosure (Rudy, dev168 fun pass: "too much to absorb, not enough play").
# Every system stays built, but a new player only SEES Play, the Pilot gear page, Quests and
# the Store. The rest appears one piece at a time as the player reaches it, each announced
# once on Home with a NEW pop-up that takes you there. Nothing here changes what a system
# does; it only decides when it is shown.
# UNLOCKS: id -> "stage" = the Standard stage that must be CLEARED (save stage_unlocked > n)
# or "level" = the pilot level; "name" + "text" for the pop-up; "go" = [nav tab, meta, index]
# like hub.gd's rail "go" (opens that page on that tab); "where" = the page it appears on
# (home, modes, heroes, base, drone, store, quests, fight): the Next up card of that page names it.
# Save "seen_new": ids already announced.
#
# HIDE WHAT IS LOCKED (Rudy 2026-12-02: "Whatever unlocks later, don't show it: under Modes a new player
# sees just the Campaign; when something unlocks, its card shows up. Spread out the unlocks so it is never
# everything at once and never 20 hours of nothing."). Locked things are not drawn at all (no dark shapes,
# no padlocks); ONE small card "Next: <thing> · stage N" names the very next unlock (next_up), on Home and on
# the page where it will appear. When it opens it pops in once (UIKit.pop_new) and wears the gold NEW chip
# (UIKit.pin_new) until it is opened once (news / opened below, save "new_seen").
# The pacing table (what opens when, before and after) is in BALANCE.md "Unlock pacing" and REVIEW-unlocks.md.
#
# THE ORDER OF THIS TABLE IS THE ORDER OF THE ANNOUNCEMENTS (first-hour review, 2026-11-25). Home
# announces ONE system a visit, the first one in this table that is open and not announced yet
# (fresh()), and a new player opens more than one a stage, so a queue builds up. What nothing else
# explains goes first: the buttons that appear IN THE FIGHT (ability, AUTO, Core Pulse, the daily
# twists), then what appears on Home or as a new tab with no pointer (the Base, Promotion and the
# Trials, the drone, Patrol).
# The modes and pages that have a hint card of their own (Hints) or a goal line (Goals) can wait a
# visit or two; the small ones come last. Goals.stage_goal names the FIRST entry of a stage, so
# within one stage keep the one worth naming first (stage 5: the Base; stage 8: the Season Pass).
#
# "quiet": true (first-30-minutes review, 2026-11-30) = the system opens on its stage as before but
# gets NO full-screen moment. Before this, every Home visit of the first twelve stages opened with a
# moment and six were still waiting after stage 12. Quiet ones are those a player is led to anyway:
# a goal line on Home (Daily Challenge, Season Pass, Research), a button with a red dot that appears
# on Home (Season, Research), a hint card on the page itself (Daily, weekly event, Season, Research),
# or a new tab of a page he already uses (Repeat quests, Loadouts). What is left is one moment a stage.
#
# A stage written here for a system that has its own gate (Runs.RUN_FROM, Events.EVENT_FROM, ...) is only
# the fallback: stage_of() reads the system's own number, so the two can never drift apart.

const UNLOCKS := {
	# the battle buttons and modes of 2026-11-10 (battle.gd ABILITY_FROM / AUTO_FROM, Promotion.DAILY_FROM / TWIST_FROM)
	"ability":   {"stage": 0,  "quiet": true, "name": "Hero ability", "go": [], "pic": "el_energy", "where": "fight",   # (stage 1 teaches it in the fight since 2026-12-02)
		"text": "Your hero's big move: tap the glowing core."},   # (CORE TAP merge 2026-12-04: it was a button bottom left)
	"auto":      {"stage": 3,  "name": "AUTO pilot", "go": [], "pic": "ic_energy", "where": "fight",
		"text": "Let the autopilot fly for you. Your own hands still do better."},
	"pulse":     {"stage": 7,  "name": "Core Pulse", "go": [], "pic": "st_def", "where": "fight",
		"text": "Your core tap now also shields the base and stuns enemies near it."},   # (CORE TAP merge 2026-12-04)
	"twists":    {"stage": 10, "name": "Daily twists", "go": [], "pic": "tw_rapid", "where": "home",
		"text": "Each day, stages get a twist: one boost, one catch, and more coins."},
	"turrets":   {"stage": 5,  "name": "The Base",   "go": ["NavGear", "gear_page", 1], "pic": "ic_base", "where": "heroes",
		"text": "Your base has a free slot. Build something to help it hold."},
	# ELEMENTS (2026-12-02, Rudy: "There was no introduction to elements"): the stage after the first boss, whose
	# win paid the first essence. Show me opens the hero page, where the commander points at his element badge
	# (Hints.tour "hero_element"), and the badge opens the explainer (ElementsChart, with its own guide)
	"elements":  {"stage": 6,  "name": "Elements",  "go": ["NavGear", "gear_page", 0], "pic": "el_fire", "where": "heroes",
		"text": "Every hero has an element: a small boost on some planets, never a must. Ranking up needs essence of his element."},
	# ONE NEW MODE ABOUT EVERY FIVE STAGES, NEVER TWO AT ONCE (Rudy + Luna, SETTLED-2026-12-07.md Modes 3): Today's
	# Mission 7, Element Trials 12, Expedition 15, Horde 20, Ranks 25, Weekly Event 30, Boss Rush 35, Elite 40. The old
	# shared "promotion" gate (Trials and Promotion together at 9) is split in two; open(save, "promotion") still reads
	# as "trials", and a save that had "promotion" open keeps BOTH (kept()).
	"trials":    {"stage": 12, "name": "Element Trials", "go": ["NavModes", "", 0], "pic": "ic_trial", "where": "modes",
		"text": "Win shards to ascend your heroes."},
	# the Expedition before the drone: it opens with the Base (stage 5) and was announced three stages late
	"run":       {"stage": 15, "name": "Expedition", "go": ["NavModes", "", 0], "pic": "modes_planet", "where": "modes",
		"text": "A run of fights in a row. Your cards and health carry over; a boss waits at the end."},
	# Horde and Boss Rush (2026-12-02, unlock pacing): they had no entry and opened with no word on Home
	"horde":     {"stage": 20, "name": "Horde", "go": ["NavModes", "", 0], "pic": "ic_kills", "where": "modes",
		"text": "Endless waves. See how far you get."},
	# RANKS (was Promotion, 2026-12-07): ten hard fights, each won once = stronger for good
	"ranks":     {"stage": 25, "name": "Ranks", "go": ["NavModes", "", 0], "pic": "ic_rank", "where": "modes",
		"text": "Win a hard fight, rank up for good."},
	"bossrush":  {"stage": 35, "name": "Boss Rush", "go": ["NavModes", "", 0], "pic": "ic_elite", "where": "modes",
		"text": "Every boss you have beaten, one after the other."},
	"drone":     {"level": 8,  "name": "Drone",     "go": ["NavGear", "gear_page", 2], "pic": "res://drone/body_scout.png", "where": "heroes",
		"text": "A sidekick that flies and shoots with you."},
	# Patrol only matters once you have been away, and its Home button wears a red dot then (loot to collect)
	# (unlock pacing 2026-12-02: 6 -> 4; stage 6 opened five things at once and stage 4 only the Daily Spin)
	"patrol":    {"stage": 4,  "quiet": true, "name": "Patrol",    "go": [], "pic": "patrol", "where": "home",
		"text": "Your drone gathers coins and parts while you are away."},
	"daily":     {"stage": 7,  "quiet": true, "name": "Today's Mission", "go": ["NavModes", "", 0], "pic": "ic_gift", "where": "modes",
		"text": "A new twist every day. Keep the streak going."},
	"season":    {"stage": 8,  "quiet": true, "name": "Season Pass", "go": [], "pic": "tab_trophies", "where": "home",
		"text": "Every fight moves you up a track of rewards."},
	"event":     {"stage": 30, "quiet": true, "name": "Weekly event", "go": ["NavModes", "", 0], "pic": "event", "where": "modes",
		"text": "A themed week with its own twists and rewards."},
	"research":  {"stage": 12, "quiet": true, "name": "Research Lab", "go": ["NavGear", "gear_page", 1], "pic": "ic_lab", "where": "home",
		"text": "Permanent upgrades that keep working while you are away."},
	# (unlock pacing 2026-12-02: 8 -> 11; stage 8 already opens the Season Pass and the Armory, and 11-14 had nothing)
	"workshop":  {"stage": 11, "name": "Forge",  "go": ["NavGear", "gear_page", 3], "pic": "tab_workshop", "where": "heroes",
		"text": "Refine three parts into a better one, and craft what high levels need."},
	"repeat":    {"stage": 3,  "quiet": true, "name": "Repeat quests", "go": ["NavQuests", "quests_tab", 1], "pic": "tab_repeat", "where": "quests",
		"text": "Goals that come back bigger every time you claim them."},
	"elite":     {"stage": 40, "name": "Elite",     "go": ["NavModes", "", 0], "pic": "ic_elite", "where": "modes",
		"text": "Your stages again, much tougher. Better loot."},
	# (unlock pacing 2026-12-02: 12 -> 13; stage 12 opens Research, Horde and Hull Plating)
	"loadouts":  {"stage": 13, "quiet": true, "name": "Loadouts",  "go": ["NavGear", "gear_page", 0], "pic": "tab_hero", "where": "heroes",
		"text": "Save three kits and switch in one tap."},
}

# THE STAGES BEFORE THE 2026-12-02 PACING (only the ones that moved LATER). An old save that has not been
# settled yet is judged by these, so nothing it had open is taken away (settle() then keeps them for good).
const MOVED_LATER := {"workshop": 8, "loadouts": 12,
	# the modes spread out on 2026-12-07 (SETTLED-2026-12-07.md Modes 3): their stages before it
	"trials": 9, "ranks": 9, "horde": 12, "event": 18, "bossrush": 21, "elite": 25}
# the gate split of 2026-12-07: what an old save calls "promotion" covers both
const SPLIT := {"trials": "promotion", "ranks": "promotion"}

# the stage that must be cleared for `id`: the system's own number when it has one (no drift), else the table's
static func stage_of(id: String) -> int:
	match id:
		"pulse":    return Base.PULSE_FROM
		"daily":    return Promotion.DAILY_FROM
		"season":   return Season.SEASON_FROM
		"research": return Research.RESEARCH_FROM
		"event":    return Events.EVENT_FROM
		"run":      return Runs.RUN_FROM
		"bossrush": return BossRush.RUSH_FROM
	return int(UNLOCKS.get(id, {}).get("stage", 0))

# is this system shown yet?
static func open(save: Dictionary, id: String) -> bool:
	if DevTools.on:
		return true
	if id == "promotion":
		id = "trials"   # (the old shared gate's name, still asked by older callers: the Element Trials)
	if not UNLOCKS.has(id):
		return true
	var u: Dictionary = UNLOCKS[id]
	var su := int(save.get("stage_unlocked", 1))
	if u.has("stage"):
		var s := stage_of(id)
		if not save.has("unlocks_kept") and MOVED_LATER.has(id):
			s = mini(s, int(MOVED_LATER[id]))   # an old save, not settled yet: the stage it was used to
		if su > s:
			return true
	if u.has("level") and Turrets.pilot_level(int(save.get("pilot_xp", 0))) >= int(u.level):
		return true
	# ONCE OPEN, ALWAYS OPEN: what an old save (or an earlier table) had open stays open
	if kept(save, id):
		return true
	# (the Workshop used to open as soon as three parts of a kind were held. That is the first fight, so
	# WORKSHOP was the first thing the game ever announced, with a red dot on Heroes for a merge that
	# eats the Alloy the first weapon levels need. It opens after its stage now: first-30-minutes review.)
	return false

# ONCE OPEN, ALWAYS OPEN: kept by an earlier visit (save "unlocks_kept", also under the old shared name SPLIT) or
# used already. The modes with a gate of their own (Events.open, BossRush.open) ask this too, so a mode a save
# already had never closes when its stage moves later (2026-12-07).
static func kept(save: Dictionary, id: String) -> bool:
	var k: Array = Array(save.get("unlocks_kept", []))
	return k.has(id) or (SPLIT.has(id) and k.has(String(SPLIT[id]))) or _used(save, id)

# a mode the player has already played stays on his page whatever its gate says now
static func _used(save: Dictionary, id: String) -> bool:
	match id:
		"elite":    return int(save.get("elite_unlocked", 1)) > 1
		"horde":    return int(save.get("best_horde", 0)) > 0
		"bossrush": return BossRush.played(save)
		"run":      return Runs.done(save) > 0 or not Runs.active(save).is_empty()   # (an Expedition already under way stays reachable)
		"ranks":    return Promotion.rank(save) > 0
		"trials":   return typeof(save.get("etrials", {})) == TYPE_DICTIONARY and not Dictionary(save.get("etrials", {})).is_empty()
	return false

# "Unlocks after stage 5" / "Unlocks at pilot Lv.8" for a teaser
static func hint(id: String) -> String:
	var u: Dictionary = UNLOCKS.get(id, {})
	if u.has("stage"):
		return "Unlocks after stage %d" % stage_of(id)
	if u.has("level"):
		return "Unlocks at pilot Lv.%d" % int(u.level)
	return ""

# systems that are open but have not been announced yet (in table order)
static func fresh(save: Dictionary) -> Array:
	var seen: Array = save.get("seen_new", [])
	var out: Array = []
	for id in UNLOCKS:
		if open(save, id) and not seen.has(id) and not (SPLIT.has(id) and seen.has(String(SPLIT[id]))) and not bool(UNLOCKS[id].get("quiet", false)):
			out.append(id)   # (a save that was told about "promotion" is not told about the two halves again)
	return out

static func mark_seen(save: Dictionary, id: String) -> void:
	var seen: Array = save.get("seen_new", [])
	if not seen.has(id):
		seen.append(id)
	save["seen_new"] = seen

# a fresh save from before this build: everything already open is taken as seen, so a
# veteran is not greeted with eight pop-ups in a row. Every call also KEEPS what is open
# (save "unlocks_kept"), so a later change of the table never takes a system away.
static func settle(save: Dictionary) -> void:
	if DevTools.on:
		return   # (dev mode opens everything: nothing of it is kept for when it is switched off)
	var kept: Array = save.get("unlocks_kept", [])
	var first_keep := not save.has("unlocks_kept")
	var open_now: Array = []
	for id in UNLOCKS:
		if open(save, id):
			open_now.append(id)
			if not kept.has(id):
				kept.append(id)
	save["unlocks_kept"] = kept
	if first_keep and int(save.get("stage_unlocked", 1)) > 1:
		# the systems this build adds to the table (Horde, Boss Rush) are not announced to a player who has them
		var seen0: Array = save.get("seen_new", [])
		for id in ["horde", "bossrush"]:
			if open_now.has(id) and not seen0.has(id) and save.has("seen_new"):
				seen0.append(id)
		if save.has("seen_new"):
			save["seen_new"] = seen0
	if save.has("seen_new"):
		return
	save["seen_new"] = open_now

# the picture for the unlock moment: a res:// path or an icon name ("pic"), else none
static func pic(id: String) -> Texture2D:
	var p := String(UNLOCKS.get(id, {}).get("pic", ""))
	return _tex(p)

static func _tex(p: String) -> Texture2D:
	if p == "":
		return null
	if p.begins_with("res://"):
		return load(p) if ResourceLoader.exists(p) else null
	return UIKit.ic(p)

# =====================================================================================================
# NEXT UP (2026-12-02): the very next thing the campaign opens, for the one small teaser card.
# next_up(save) = the nearest of everything; next_up(save, "modes") = the nearest that appears on Modes.
# {} when nothing is left (or dev mode). {"id", "name", "stage" (to clear), "when" ("stage 15" / "pilot Lv.8"),
# "pic" (Texture2D or null), "where"}.
# Besides the systems above it counts what a stage clear brings that a player looks forward to: a building,
# a base slot, a new planet, the second hero, the next Expedition and the chip rarities, so late in the
# game the card still has something a few stages away.
const DRONE_STAGE_GUESS := 9   # about where pilot Lv.8 comes (REVIEW-first-hour.md: "about stage 7" to "after 12")

static func milestones(save: Dictionary) -> Array:
	var out: Array = []
	if DevTools.on:
		return out
	var su := int(save.get("stage_unlocked", 1))
	var cleared := su - 1
	var plv := Turrets.pilot_level(int(save.get("pilot_xp", 0)))
	for id in UNLOCKS:
		if id == "ability" or open(save, id):
			continue
		var u: Dictionary = UNLOCKS[id]
		if u.has("level"):   # the drone: by pilot level; ordered at a guessed stage, never behind you
			out.append({"id": id, "name": String(u.name), "stage": maxi(DRONE_STAGE_GUESS, cleared + 1) + (1 if plv < int(u.level) - 2 else 0), "when": "pilot Lv.%d" % int(u.level), "pic": pic(id), "where": String(u.get("where", "home"))})
			continue
		var s := stage_of(id)
		out.append({"id": id, "name": String(u.name), "stage": s, "when": "after stage %d" % s, "pic": pic(id), "where": String(u.get("where", "home"))})
	var have_bld: Dictionary = Base.read(save).levels   # (every base starts with the Shield Generator: never "next" when it stands)
	# (Rudy's 7 Dec note 6: "Next Radar after stage 20" did not say what Radar is: a building and a slot now say so
	# themselves, "lead" in place of "Next", with the building's own picture shown as it is, "art")
	for bid in Base.ORDER:   # a new building (the Base tab)
		var bf := int(Base.BUILDINGS[bid].from)
		if su <= bf and not have_bld.has(String(bid)):
			out.append({"id": "bld_" + String(bid), "lead": "New building:", "name": String(Base.BUILDINGS[bid].name), "stage": bf, "when": "after stage %d" % bf, "pic": Base.pic(String(bid)), "art": true, "where": "base"})
	for i in Base.SLOT_OPENS_AFTER.size():   # a base slot
		var ss := int(Base.SLOT_OPENS_AFTER[i])
		if ss > 0 and su <= ss:
			out.append({"id": "slot_%d" % i, "lead": "New base slot:", "name": "Slot %d" % (i + 1), "stage": ss, "when": "after stage %d" % ss, "pic": UIKit.ic("ic_base"), "where": "base"})
	for a in range(1, StageData.AREAS.size()):   # a new planet
		if su <= a * 10:
			out.append({"id": "planet_%d" % a, "name": String(StageData.AREAS[a].name), "stage": a * 10, "when": "after stage %d" % (a * 10), "pic": UIKit.ic("modes_planet"), "where": "home"})
	if Heroes.gift_locked(save, Heroes.GIFT_HERO):   # the hero the first boss gives
		out.append({"id": "gift_hero", "name": String(Heroes.ROSTER[Heroes.GIFT_HERO].name), "stage": Heroes.GIFT_STAGE, "when": "after stage %d" % Heroes.GIFT_STAGE, "pic": UIKit.ic("tab_hero"), "where": "heroes"})
	if open(save, "run"):   # the NEXT Expedition to play, only while its campaign gate is still ahead (Runs.OPEN_AT: that stage reached, so one less cleared)
		var ni := Runs.done(save)
		if ni < Runs.OPEN_AT.size():
			var es := int(Runs.OPEN_AT[ni]) - 1
			if cleared < es:
				out.append({"id": "exp_%d" % (ni + 1), "name": "Expedition %d" % (ni + 1), "stage": es, "when": "after stage %d" % es, "pic": pic("run"), "where": "modes"})
	for r in Chips.RARITIES:   # a chip rarity in the weapon's shop
		var rs := int(Chips.RARITY[r].stage)
		if rs > 0 and su <= rs:
			out.append({"id": "chips_" + String(r), "name": "%s chips" % String(Chips.RARITY[r].name), "stage": rs, "when": "after stage %d" % rs, "pic": UIKit.ic("chip_core"), "where": "heroes"})
	for i in out.size():   # (a tie keeps the order above, the systems first: sort_custom alone may swap equal stages)
		(out[i] as Dictionary)["n"] = i
	# (note 6: "after stage 20" read oddly while ON stage 20: Home, which shows the stage, says "beat this stage"
	# itself, hub.gd _paint_goal; the Base tab and Modes show no stage, so they keep "after stage N")
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.stage) < int(y.stage) or (int(x.stage) == int(y.stage) and int(x.n) < int(y.n)))
	return out

static func next_up(save: Dictionary, where: String = "") -> Dictionary:
	for m in milestones(save):
		var md: Dictionary = m
		if where == "" or String(md.where) == where:
			return md
	return {}

# =====================================================================================================
# NEW CHIPS (2026-12-02): one gold NEW chip (UIKit.pin_new) on whatever has newly opened (a hero, a weapon
# step, a card, a Store item, a mode, a building, a skin) until it is opened once. Save "new_seen" =
# {category: [keys seen]}. The FIRST time a category is asked about, what is there now is taken as seen
# (an old save is not covered in chips; a new save takes its stage-1 things as seen on its first Home).
#   news(save, cat, keys)  -> the keys among `keys` that are NEW (writes the first-time list into `save`)
#   opened(save, cat, key) -> it was opened: the chip goes (in `save` AND in the save file)
static func news(save: Dictionary, cat: String, keys: Array) -> Array:
	var all: Dictionary = save.get("new_seen", {})
	if not all.has(cat):
		var first: Array = []
		for k in keys:
			first.append(String(k))
		all[cat] = first
		save["new_seen"] = all
		return []
	var seen: Array = all[cat]
	var out: Array = []
	for k in keys:
		if not seen.has(String(k)):
			out.append(String(k))
	return out

static func is_new(save: Dictionary, cat: String, key: String) -> bool:
	var all: Dictionary = save.get("new_seen", {})
	return all.has(cat) and not Array(all[cat]).has(key)

static func opened(save: Dictionary, cat: String, key: String) -> void:
	_add_seen(save, cat, key)
	var f := Progress.read()   # (the page's own copy and the file both carry it, so a later write of either keeps it)
	if _add_seen(f, cat, key):
		Progress.write(f)

static func _add_seen(d: Dictionary, cat: String, key: String) -> bool:
	var all: Dictionary = d.get("new_seen", {})
	var seen: Array = all.get(cat, [])
	if seen.has(key):
		return false
	seen.append(key)
	all[cat] = seen
	d["new_seen"] = all
	return true

# the first sight of a newly shown thing this session: it pops in once (UIKit.pop_new), then just stands
static var _popped := {}
static func first_sight(cat: String, key: String) -> bool:
	var k := cat + ":" + key
	if _popped.has(k):
		return false
	_popped[k] = true
	return true

# the mode cards, Home buttons and Heroes tabs that are open now (hub calls this on every Home visit, so a
# new save lists its stage-1 things before anything else opens, and everything later wears NEW)
static func baseline(save: Dictionary) -> void:
	var all: Dictionary = save.get("new_seen", {})
	for cat in ["mode", "home", "tab", "bld", "hero", "skin", "store"]:
		if not all.has(cat):   # (each list is worked out only the first time: Skins reads folders)
			news(save, cat, avail(save, cat))

# what is there now in a category (the keys the NEW chips use)
static func avail(save: Dictionary, cat: String) -> Array:
	match cat:
		"mode": return open_modes(save)
		"home": return open_home(save)
		"tab":  return open_tabs(save)
		"hero": return Array(Heroes.read(save).owned)
		"bld":
			var bld: Array = []
			for bid in Base.ORDER:
				if Base.can_build(save, String(bid)):
					bld.append(String(bid))
			return bld
		"skin":   # "<hero>:<look>" for every look he owns (the basic one is not news)
			var sk: Array = []
			for hid in Heroes.read(save).owned:
				for e in Skins.looks(String(hid)):
					var ed: Dictionary = e
					for k in [String(ed.key)] + Array(ed.get("cws", [])).map(func(c: Dictionary) -> String: return String(c.key)):
						if String(k) != "basic" and Skins.owned(save, String(hid), String(k)):
							sk.append("%s:%s" % [String(hid), String(k)])
			return sk
		"store":   # the Store's sections that open later (store.gd _new_here)
			var st: Array = []
			var store_s: GDScript = load("res://store.gd")
			var packs_locked: bool = store_s.call("free_locked", save, "pack_weekly")
			var real: bool = bool(store_s.get_script_constant_map().get("REAL_MONEY", false))
			var have := {"spin": Spin.open(save), "deals": Deals.open(save), "packs": real or not packs_locked,
				"stage": StageOffers.on() and not StageOffers.stages(save).is_empty(), "season": Season.open(save), "event": Events.open(save),
				"parts": open(save, "workshop"), "looks": not Skins.store_items(save).is_empty()}
			for k in have:
				if bool(have[k]):
					st.append(String(k))
			return st
	return []

static func open_modes(save: Dictionary) -> Array:
	var out: Array = ["standard"]
	# (in unlock order; the Ranks card keeps its old id "promotion", so the NEW chips a save has seen still match)
	for pair in [["daily", "daily"], ["trials", "trials"], ["run", "run"], ["horde", "horde"], ["promotion", "ranks"], ["event", "event"], ["bossrush", "bossrush"], ["elite", "elite"]]:
		if open(save, String(pair[1])):
			out.append(String(pair[0]))
	return out

static func open_home(save: Dictionary) -> Array:
	var out: Array = []
	for id in ["patrol", "season", "research"]:
		if open(save, id):
			out.append(id)
	return out

static func open_tabs(save: Dictionary) -> Array:
	var out: Array = []
	for id in ["turrets", "drone", "workshop"]:
		if open(save, id):
			out.append(id)
	return out
