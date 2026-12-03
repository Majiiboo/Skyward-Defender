class_name Unlocks
extends RefCounted
# Progressive disclosure (Rudy, dev168 fun pass: "too much to absorb, not enough play").
# Every system stays built, but a new player only SEES Play, the Pilot gear page, Quests and
# the Store. The rest appears one piece at a time as the player reaches it, each announced
# once on Home with a NEW pop-up that takes you there. Nothing here changes what a system
# does; it only decides when it is shown.
# UNLOCKS: id -> "stage" = the Standard stage that must be CLEARED (save stage_unlocked > n)
# or "level" = the pilot level; "name" + "text" for the pop-up; "go" = [nav tab, meta, index]
# like hub.gd's rail "go" (opens that page on that tab).
# Save "seen_new": ids already announced.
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

const UNLOCKS := {
	# the battle buttons and modes of 2026-11-10 (battle.gd ABILITY_FROM / AUTO_FROM, Promotion.DAILY_FROM / TWIST_FROM)
	"ability":   {"stage": 0,  "quiet": true, "name": "Hero ability", "go": [], "pic": "el_energy",   # (stage 1 teaches it in the fight since 2026-12-02)
		"text": "The round button at the bottom left of a fight: your hero's big move, about every 40 seconds."},
	"auto":      {"stage": 3,  "name": "AUTO pilot", "go": [], "pic": "ic_energy",
		"text": "Tap AUTO in a fight and an autopilot flies and aims for you. Your own hands still beat it."},
	"pulse":     {"stage": 7,  "name": "Core Pulse", "go": [], "pic": "st_def",
		"text": "Tap the glowing core of your base in a fight: for 4 seconds nothing can hurt the base, and bugs close to it are stunned."},
	"twists":    {"stage": 10, "name": "Daily twists", "go": [], "pic": "tw_rapid",
		"text": "From stage 11 most stages carry one advantage and one disadvantage that change each day, and pay 20% more coins. Home shows them under the stage name."},
	"turrets":   {"stage": 5,  "name": "The Base",   "go": ["NavGear", "gear_page", 1], "pic": "ic_base",
		"text": "Two slots are open on your base. The Shield Generator stands on the first; build on the second. Each building gives one kind of help."},
	# ELEMENTS (2026-12-02, Rudy: "There was no introduction to elements"): the stage after the first boss, whose
	# win paid the first essence. Show me opens the hero page, where the commander points at his element badge
	# (Hints.tour "hero_element"), and the badge opens the explainer (ElementsChart, with its own guide)
	"elements":  {"stage": 6,  "name": "Elements",  "go": ["NavGear", "gear_page", 0], "pic": "el_fire",
		"text": "Every hero has an element. On each planet the bugs take a little more damage from one element: a small bonus, not a must. Bosses drop essence (a part in an element's colour); ranking up your hero needs essence of HIS element."},
	# pilot Lv.5 is about stage 4, when a hero who is levelled sensibly reaches his cap: this is the one
	# place that says where the shards and the essence for his Ascend come from (Modes > Trials)
	# (2026-11-30: Trials named first and what it pays said in numbers. Measured with the kit of a player
	# who has just cleared stage 4: the first Energy trial won 4 of 4, by hand and on AUTO, shield low 42-92%.)
	"promotion": {"stage": 9,  "name": "Trials", "go": ["NavModes", "", 0], "pic": "ic_rank",
		"text": "New in Modes. Trials: a tough fight for your hero. The first win pays 10 of his shards, and 5 shards let him ASCEND past Lv.10. Promotion: one very hard stage; a win makes you stronger for good."},
	# the Expedition before the drone: it opens with the Base (stage 5) and was announced three stages late
	"run":       {"stage": 15, "name": "Expedition", "go": ["NavModes", "", 0], "pic": "ic_rank",
		"text": "A ladder of expeditions, each several stages. Your cards and health carry from fight to fight; a boss waits on every last platform."},
	"drone":     {"level": 8,  "name": "Drone",     "go": ["NavGear", "gear_page", 2], "pic": "res://drone/body_scout.png",
		"text": "A sidekick that flies with you and shoots. Pick one and level it in Heroes > Drone."},
	# Patrol only matters once you have been away, and the Welcome back sheet says so then ("Patrol has loot to collect")
	"patrol":    {"stage": 6,  "quiet": true, "name": "Patrol",    "go": [], "pic": "res://drone/body_scout.png",
		"text": "Patrol farms your furthest stage while you are away: coins and parts. Collect them with the drone button on Home."},
	"daily":     {"stage": 7,  "quiet": true, "name": "Today's Mission", "go": ["NavModes", "", 0], "pic": "ic_gift",
		"text": "One named scenario a day, the same for everyone. Three steps to win, and a streak for coming back."},
	"season":    {"stage": 8,  "quiet": true, "name": "Season Pass", "go": [], "pic": "tab_trophies",
		"text": "Thirty tiers of rewards every 30 days. Every fight and daily quest moves you up. The trophy button on Home."},
	"event":     {"stage": 18, "quiet": true, "name": "Weekly event", "go": ["NavModes", "", 0], "pic": "ic_gift",
		"text": "A themed week: its own twists, and a track of ten rewards you fill by fighting in it."},
	"research":  {"stage": 12, "quiet": true, "name": "Research Lab", "go": ["NavGear", "gear_page", 1], "pic": "st_aim",
		"text": "Slow, permanent upgrades that run on real time, even while the game is closed. Heroes > Base > Core > Research."},
	"workshop":  {"stage": 8,  "name": "Forge",  "go": ["NavGear", "gear_page", 3], "pic": "ic_cell",
		"text": "Heroes > Forge: three of the same part make one better part, and recipes make what high levels need. A short guide shows you how."},
	"repeat":    {"stage": 3,  "quiet": true, "name": "Repeat quests", "go": ["NavQuests", "quests_tab", 1],
		"text": "Quests > Career, at the bottom: goals that come back bigger every time you claim them."},
	"elite":     {"stage": 25, "name": "Elite",     "go": ["NavModes", "", 0], "pic": "ic_elite",
		"text": "A second ladder from stage 1 with far tougher bugs and better drops."},
	"loadouts":  {"stage": 12, "quiet": true, "name": "Loadouts",  "go": ["NavGear", "gear_page", 0],
		"text": "Save three kits of hero, weapon and drone and switch in one tap."},
}

# is this system shown yet?
static func open(save: Dictionary, id: String) -> bool:
	if DevTools.on:
		return true
	if not UNLOCKS.has(id):
		return true
	var u: Dictionary = UNLOCKS[id]
	if u.has("stage") and int(save.get("stage_unlocked", 1)) > int(u.stage):
		return true
	if u.has("level") and Turrets.pilot_level(int(save.get("pilot_xp", 0))) >= int(u.level):
		return true
	# (the Workshop used to open as soon as three parts of a kind were held. That is the first fight, so
	# WORKSHOP was the first thing the game ever announced, with a red dot on Heroes for a merge that
	# eats the Alloy the first weapon levels need. It opens after its stage now: first-30-minutes review.)
	return false

# "Unlocks after stage 5" / "Unlocks at pilot Lv.8" for a teaser
static func hint(id: String) -> String:
	var u: Dictionary = UNLOCKS.get(id, {})
	if u.has("stage"):
		return "Unlocks after stage %d" % int(u.stage)
	if u.has("level"):
		return "Unlocks at pilot Lv.%d" % int(u.level)
	return ""

# systems that are open but have not been announced yet (in table order)
static func fresh(save: Dictionary) -> Array:
	var seen: Array = save.get("seen_new", [])
	var out: Array = []
	for id in UNLOCKS:
		if open(save, id) and not seen.has(id) and not bool(UNLOCKS[id].get("quiet", false)):
			out.append(id)
	return out

static func mark_seen(save: Dictionary, id: String) -> void:
	var seen: Array = save.get("seen_new", [])
	if not seen.has(id):
		seen.append(id)
	save["seen_new"] = seen

# a fresh save from before this build: everything already open is taken as seen, so a
# veteran is not greeted with eight pop-ups in a row
static func settle(save: Dictionary) -> void:
	if save.has("seen_new"):
		return
	var seen: Array = []
	for id in UNLOCKS:
		if open(save, id):
			seen.append(id)
	save["seen_new"] = seen

# the picture for the unlock moment: a res:// path or an icon name ("pic"), else none
static func pic(id: String) -> Texture2D:
	var p := String(UNLOCKS.get(id, {}).get("pic", ""))
	if p == "":
		return null
	if p.begins_with("res://"):
		return load(p) if ResourceLoader.exists(p) else null
	return UIKit.ic(p)
