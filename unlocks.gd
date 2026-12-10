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
#
# THE FIRST-HOUR LADDER (SETTLED-2026-12-07.md "FIRST-HOUR FIXES" (c), approved by Rudy 7 Dec): ONE new Home thing a
# stage, each with ONE moment that says in one sentence what it is for (b). The stage is the one to CLEAR:
#   1 the Base (10 Dec, the new first minutes: its moment is the guided walk; an older save keeps 5), 2 daily gift,
#   3 AUTO, 4 Fuel (stages cost from 5), 5 the second base pad (an older save: the Base), 6 Patrol, 7 Today's Mission (the Core Pulse stays a
#   fight lesson: quiet), 8 Elements, 9 Drone, 10 the second hero + planet 2 (Heroes.boss_gift: its own moment),
#   11 Recruit Beacon, 12 Element Trials, 13 Daily twists, 14 Forge, 15 Expedition, 16 Research Lab, 17 Season Pass +
#   the free weekly/monthly packs, 18 Spin and Deals. The Modes keep 7/12/15/20/25/30/35/40.
# Home shows ONE moment a visit (hub.gd _announce_new), the earliest stage first (fresh() is sorted by stage_of), never
# chained: a player who chains stages meets the rest on his next visits, in ladder order.
# EVERY HOME-VISIBLE BUTTON HAS AN ENTRY HERE (the rule for builders), so this table is the one source of when it shows.
#
# "quiet": true = it opens on its stage with no moment; it is taught where it is used (the Core Pulse in the fight, the
# repeat quests and Loadouts as a new tab, the Star Chart on the Heroes rail, the free packs and the deals beside the
# moment of their stage). Quiet ones are not named by the goal line or the Next line either (Goals, milestones).
#
# A stage written here for a system that has its own gate (Runs.RUN_FROM, Events.EVENT_FROM, ...) is only
# the fallback: stage_of() reads the system's own number, so the two can never drift apart.

const UNLOCKS := {
	"ability":   {"stage": 0,  "quiet": true, "name": "Hero ability", "go": [], "pic": "el_energy", "where": "fight",   # (stage 1 teaches it in the fight since 2026-12-02)
		"text": "Your hero's big move: tap the glowing core."},
	# 1: THE SUPPLY POD card on Home (H1, DESIGN-DECISIONS.md 0.1, 8 Dec): shown after the FIRST WIN, so the first Home is
	# the first-fight goal and FIGHT. Only the card waits: the free pod itself is kept (its timer and the Store's pods are
	# untouched, nothing is lost). An old save past stage 1 is not greeted (settle, H1_KEY).
	"pods":      {"stage": 1,  "name": "Supply Pod", "go": [], "pic": "chest2_u_closed", "where": "home",
		"text": "Your free pod is ready. Open it for gear."},
	# 2: THE DAILY GIFT (the 7-day calendar and the 30-day track, in the Store): the Gifts button and the Store's gift dot
	"gifts":     {"stage": 2,  "name": "Daily gift", "go": ["NavStore", "store_tab", 0], "pic": "ic_gift", "where": "home",
		"text": "A free gift every day in the Store."},
	"auto":      {"stage": 3,  "name": "AUTO pilot", "go": [], "pic": "ic_energy", "where": "fight",
		"text": "Let the autopilot fly for you."},
	"repeat":    {"stage": 3,  "quiet": true, "name": "Repeat quests", "go": ["NavQuests", "quests_tab", 1], "pic": "tab_repeat", "where": "quests",
		"text": "Goals that come back bigger every time you claim them."},
	# 4: FUEL (Energy): stage 5 is the first that costs (Energy.FREE_STAGES); its counter shows on Home from now
	"fuel":      {"stage": 4,  "name": "Fuel", "go": [], "pic": "res://icons/ic_bolt.svg", "where": "home",
		"text": "Stages cost 5 Fuel; it refills by itself and with every level."},
	# THE BASE. An OLDER save: the page opens after stage 5 with this moment, as before. A save of the NEW FIRST MINUTES
	# (first_minutes.gd, 10 Dec): the page opens after stage 1 (stage_for) and its moment is the guided walk itself
	# (guide_walk.gd "base1"), so this hello is never shown to it (fresh); what stage 5 brings it is "base2" below.
	"turrets":   {"stage": 5,  "name": "The Base",   "go": ["NavGear", "gear_page", 1], "pic": "ic_base", "where": "heroes",
		"text": "Your base has a free slot. Build something to help it hold."},
	# 5, the new first minutes only (open): the second pad, and the first of the two buildings he did not choose
	"base2":     {"stage": 5,  "name": "Second base pad", "go": ["NavGear", "gear_page", 1], "pic": "ic_base", "where": "heroes",
		"text": "A second pad is open. Build on it."},
	"patrol":    {"stage": 6,  "name": "Patrol",    "go": [], "pic": "patrol", "where": "home",
		"text": "Loot piles up while you are away: come back and collect it."},
	"daily":     {"stage": 7,  "name": "Today's Mission", "go": ["NavModes", "", 0], "pic": "ic_gift", "where": "modes",
		"text": "One new fight a day for crystals; win days in a row for more."},
	"pulse":     {"stage": 7,  "quiet": true, "name": "Core Pulse", "go": [], "pic": "st_def", "where": "fight",   # (quiet: it rides on the core tap stage 1 already taught; NO in-fight caption exists yet: the fight takes no new text)
		"text": "Your core tap now also shields the base and stuns enemies near it."},
	# ELEMENTS: Show me opens the hero page, where the commander points at his element badge (Hints.tour "hero_element")
	"elements":  {"stage": 8,  "name": "Elements",  "go": ["NavGear", "gear_page", 0], "pic": "el_fire", "where": "heroes",
		"text": "A hero is stronger on planets of his element."},
	"drone":     {"stage": 9,  "name": "Drone",     "go": ["NavGear", "gear_page", 2], "pic": "res://drone/body_scout.png", "where": "heroes",
		"text": "A sidekick that flies and shoots with you."},
	# 10: the second hero and planet 2 (Heroes.boss_gift, hub.gd _hero_gift_moment)
	"beacon":    {"stage": 11, "name": "Recruit Beacon", "go": [], "pic": "beacon_recruit", "where": "home",
		"text": "Open beacons to call new heroes."},
	"trials":    {"stage": 12, "name": "Element Trials", "go": ["NavModes", "", 0], "pic": "ic_trial", "where": "modes",
		"text": "Win shards to ascend your heroes."},
	# THE STAR CHART (Talents): its rail button on the Heroes page and its dot (it had no gate and lit a dot from minute two)
	"talents":   {"stage": 12, "quiet": true, "name": "Star Chart", "go": ["NavGear", "gear_page", 0], "pic": "ic_rank", "where": "heroes",
		"text": "Lasting boosts for every hero."},
	"twists":    {"stage": 13, "name": "Daily twists", "go": [], "pic": "tw_rapid", "where": "home",
		"text": "Each day, stages get a twist: one boost, one catch, and more coins."},
	"loadouts":  {"stage": 13, "quiet": true, "name": "Loadouts",  "go": ["NavGear", "gear_page", 0], "pic": "tab_hero", "where": "heroes",
		"text": "Save three kits and switch in one tap."},
	"workshop":  {"stage": 14, "name": "Forge",  "go": ["NavGear", "gear_page", 3], "pic": "tab_workshop", "where": "heroes",
		"text": "Three parts make one better part."},
	"run":       {"stage": 15, "name": "Expedition", "go": ["NavModes", "", 0], "pic": "modes_planet", "where": "modes",
		"text": "Fights in a row for a big prize; your cards and lives carry over."},
	"research":  {"stage": 16, "name": "Research Lab", "go": [], "pic": "ic_lab", "where": "home",
		"text": "Upgrades that finish while you are away."},
	# (Season Pass: its Home button left on 8 Dec, DESIGN-DECISIONS.md A8 row 5: it lives in Store > Supplies > This month;
	# its hello on Home still opens its page, hub.gd HELLO_GO)
	"season":    {"stage": 17, "name": "Season Pass", "go": [], "pic": "tab_trophies", "where": "store",
		"text": "Every fight moves you up a track of rewards."},
	# the free Weekly and Monthly packs in the Store (store.gd free_locked): they come with the Season Pass, quietly
	"packs":     {"stage": 17, "quiet": true, "name": "Free packs", "go": ["NavStore", "store_tab", 2], "pic": "pack_weekly", "where": "store",
		"text": "A free pack every week and every month."},
	"spin":      {"stage": 18, "name": "Spin and Deals", "go": ["NavStore", "store_tab", 2], "pic": "ic_gift", "where": "store",
		"text": "A free spin and three deals every day, in the Store."},
	"deals":     {"stage": 18, "quiet": true, "name": "Daily sale", "go": ["NavStore", "store_tab", 2], "pic": "ic_pack", "where": "store",
		"text": "Three deals a day."},
	"horde":     {"stage": 20, "name": "Horde", "go": ["NavModes", "", 0], "pic": "ic_kills", "where": "modes",
		"text": "Endless waves. See how far you get."},
	# RANKS (was Promotion, 2026-12-07): ten hard fights, each won once = stronger for good
	"ranks":     {"stage": 25, "name": "Ranks", "go": ["NavModes", "", 0], "pic": "ic_rank", "where": "modes",
		"text": "Win a hard fight, rank up for good."},
	"event":     {"stage": 30, "quiet": true, "name": "Weekly event", "go": ["NavModes", "", 0], "pic": "event", "where": "modes",
		"text": "A themed week with its own twists and rewards."},
	"bossrush":  {"stage": 35, "name": "Boss Rush", "go": ["NavModes", "", 0], "pic": "ic_elite", "where": "modes",
		"text": "Every boss you have beaten, one after the other."},
	"elite":     {"stage": 40, "name": "Elite",     "go": ["NavModes", "", 0], "pic": "ic_elite", "where": "modes",
		"text": "Your stages again, much tougher. Better loot."},
}

# THE STAGES BEFORE THE 2026-12-02 PACING (only the ones that moved LATER). An old save that has not been
# settled yet is judged by these, so nothing it had open is taken away (settle() then keeps them for good).
const MOVED_LATER := {"workshop": 8, "loadouts": 12,
	# the modes spread out on 2026-12-07 (SETTLED-2026-12-07.md Modes 3): their stages before it
	"trials": 9, "ranks": 9, "horde": 12, "event": 18, "bossrush": 21, "elite": 25}
# THE FIRST-HOUR LADDER (2026-12-07): table version 2 (save "unlocks_v"). What each system opened at before it; the
# drone opened at a pilot level (MOVED_2_LEVEL). A save played on an older build that has not met this table yet is
# judged by these too (old_rules), so what it already had stays: settle() keeps it for good, then marks the save 2.
# A brand-new save never reads them (no "unlocks_kept" yet, on stage 1).
const MOVED_2 := {"gifts": 0, "patrol": 4, "elements": 6, "beacon": 5, "twists": 10, "workshop": 8, "research": 12,
	"season": 8, "packs": 10, "spin": 4, "deals": 6, "talents": 0}
const MOVED_2_LEVEL := {"drone": 8}
const TABLE_V := 2
const H1_KEY := "unlocks_h1"   # (save) this save has met the table that holds the Supply Pod entry (settle)
# the entries with no moment before version 2 (new ones, or quiet then): an old save that has them open already is not
# greeted with their hello now (settle)
const HELLO_2 := ["gifts", "fuel", "patrol", "daily", "beacon", "research", "season", "spin"]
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
		"spin":     return Spin.SPIN_FROM
		"deals":    return Deals.DEALS_FROM
		"twists":   return Promotion.TWIST_FROM - 1   # (the twists ride on stages from TWIST_FROM: the one before is the one to clear)
	return int(UNLOCKS.get(id, {}).get("stage", 0))

# the same for THIS save: the Base page opens after stage 1 for a save of the new first minutes (FM), after the
# table's stage for an older one
static func stage_for(save: Dictionary, id: String) -> int:
	if id == "turrets" and FM.is_new(save):
		return FM.OPEN_AFTER
	return stage_of(id)

# a save played on a build before the first-hour ladder that has not been settled by this one: it keeps the old stages
# (MOVED_2). Every save that has met Home since 2026-12-02 carries "unlocks_kept"; a new save gets "unlocks_v" with it.
static func old_rules(save: Dictionary) -> bool:
	return int(save.get("unlocks_v", 0)) < TABLE_V and save.has("unlocks_kept")

# is this system shown yet?
static func open(save: Dictionary, id: String) -> bool:
	if DevTools.on:
		return true
	if id == "promotion":
		id = "trials"   # (the old shared gate's name, still asked by older callers: the Element Trials)
	if not UNLOCKS.has(id):
		return true
	if id == "base2" and not FM.is_new(save):
		return false   # (an older save met its base at stage 5 with "turrets": this one is not for it)
	var u: Dictionary = UNLOCKS[id]
	var su := int(save.get("stage_unlocked", 1))
	if u.has("stage"):
		var s := stage_for(save, id)
		if not save.has("unlocks_kept") and MOVED_LATER.has(id):
			s = mini(s, int(MOVED_LATER[id]))   # an old save, not settled yet: the stage it was used to
		var old2 := old_rules(save)
		if old2 and MOVED_2.has(id):
			s = mini(s, int(MOVED_2[id]))   # (the first-hour ladder: the same for a save from before it)
		if su > s:
			return true
		if old2 and MOVED_2_LEVEL.has(id) and Turrets.pilot_level(int(save.get("pilot_xp", 0))) >= int(MOVED_2_LEVEL[id]):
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

# systems that are open but have not been announced yet, in LADDER order (the stage that opened them, then the table):
# a player who chained stages meets them one a visit in the order he earned them (Core Pulse never before the Base)
static func fresh(save: Dictionary) -> Array:
	var seen: Array = save.get("seen_new", [])
	var out: Array = []
	for id in UNLOCKS:
		if id == "turrets" and FM.is_new(save):
			continue   # (the new first minutes: the guided walk IS the Base's moment; never told twice)
		if open(save, id) and not seen.has(id) and not (SPLIT.has(id) and seen.has(String(SPLIT[id]))) and not bool(UNLOCKS[id].get("quiet", false)):
			out.append(id)   # (a save that was told about "promotion" is not told about the two halves again)
	var order: Array = UNLOCKS.keys()
	out.sort_custom(func(a: String, b: String) -> bool:
		var sa := stage_of(a)
		var sb := stage_of(b)
		return sa < sb or (sa == sb and order.find(a) < order.find(b)))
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
	var upgrade := old_rules(save)   # (the first visit of a save from before the first-hour ladder: judged by the old stages once)
	var open_now: Array = []
	for id in UNLOCKS:
		if open(save, id):
			open_now.append(id)
			if not kept.has(id):
				kept.append(id)
	save["unlocks_kept"] = kept
	save["unlocks_v"] = TABLE_V
	# H1 (8 Dec): the Supply Pod card got its own entry ("pods", after the first win). The first settle of this build on a
	# save that is already past stage 1 takes it as seen: that player has had the card since his first Home, no hello now.
	# (A new save meets settle on its first Home, at stage 1, the card not open yet: it gets the one moment after its first win.)
	if not save.has(H1_KEY):
		save[H1_KEY] = 1
		if open_now.has("pods") and save.has("seen_new"):
			mark_seen(save, "pods")
	if upgrade and save.has("seen_new"):   # what had no moment before and is open already gets none now (no hello for old news)
		var seen2: Array = save.get("seen_new", [])
		for id in HELLO_2:
			if open_now.has(id) and not seen2.has(id):
				seen2.append(id)
		save["seen_new"] = seen2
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
const DRONE_STAGE_GUESS := 9   # (a "level" entry only: the drone opens by stage since the first-hour ladder)
const NOT_NEXT := ["elements", "fuel", "twists", "gifts", "pods", "base2"]   # (base2: "New base slot: Slot 2" below names it already)   # explainers: their moment tells them, the Next line does not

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
		# (first-hour review 7 Dec, finding 16: "Next" names a mode, a hero, a building or a planet he can look forward
		# to, never an explainer he will not act on: no quiet entry, no fight control, no Elements / Fuel / twists / gift)
		if bool(u.get("quiet", false)) or String(u.get("where", "")) == "fight" or NOT_NEXT.has(id):
			continue
		if u.has("level"):   # the drone: by pilot level; ordered at a guessed stage, never behind you
			out.append({"id": id, "name": String(u.name), "stage": maxi(DRONE_STAGE_GUESS, cleared + 1) + (1 if plv < int(u.level) - 2 else 0), "when": "pilot Lv.%d" % int(u.level), "pic": pic(id), "where": String(u.get("where", "home"))})
			continue
		var s := stage_for(save, id)
		out.append({"id": id, "name": String(u.name), "stage": s, "when": "after stage %d" % s, "pic": pic(id), "where": String(u.get("where", "home"))})
	var have_bld: Dictionary = Base.read(save).levels   # (an older save's base started with the Shield Generator: never "next" when it stands)
	var choosing: bool = FM.is_new(save) and FM.picked(save) == ""   # (the first building not chosen yet: "The Base" above names it; the three are ONE choice, not three things to come)
	# (Rudy's 7 Dec note 6: "Next Radar after stage 20" did not say what Radar is: a building and a slot now say so
	# themselves, "lead" in place of "Next", with the building's own picture shown as it is, "art")
	for bid in Base.ORDER:   # a new building (the Base tab)
		var bf := Base.from_of(save, String(bid))   # (this save's own stage: the two he did not choose come back after 5 and 8)
		if choosing and FM.TRIO.has(String(bid)):
			continue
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
