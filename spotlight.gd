class_name Spotlight
# THE WEEKLY HERO SPOTLIGHT (LONGEVITY-MAP.md item 4c, Rudy said yes 2026-12-04). The week's featured hero is the
# one the Recruit Beacons already give a double share (Beacons.featured: the weekly event's hero, from Events.open
# on). While he is the hero ON DUTY he also earns double hero-quest progress (HeroQuests.add) and extra shards from
# the fights he wins (battle.gd _end_run). A small Spotlight chip marks him on the Heroes page, and Home's goal
# line names him on one Home visit a day (Goals.next, goal_due) when he is owned and not on duty. It pushes players to fly more than one hero.

const QUEST_K := 2          # hero-quest progress while he flies: this many times
const SHARDS_WIN := 1       # shards of his from every fight he wins on duty (not a trial)
const SHARDS_BOSS_K := 2    # ... and his boss / Elite shards (when they go to him) this many times
const COL := Color(1.0, 0.62, 0.86)   # the chip's colour: a warm pink, apart from NEW's gold and Catch-up's mint

# this week's spotlight hero ("" = none: the weekly event is not open yet)
static func hero(save: Dictionary) -> String:
	return Beacons.featured(save)

static func on(save: Dictionary, hid: String) -> bool:
	return hid != "" and hero(save) == hid

# the shards a won fight with him on duty adds on top: `boss_n` = the boss / Elite shards that went to him
static func extra_shards(boss_n: int) -> int:
	return SHARDS_WIN + boss_n * (SHARDS_BOSS_K - 1)

# HOME'S GOAL LINE, ONCE A DAY (review fix 2026-12-04): the line is due until a Home visit has shown it today
# (hub.gd marks it with goal_shown; that visit keeps it, Goals.next keep_spot). Before, it held the goal line all week.
const GOAL_DAY_KEY := "spot_goal_day"
static func goal_due(save: Dictionary) -> bool:
	return int(save.get(GOAL_DAY_KEY, -1)) != Progress.today()

static func goal_shown(save: Dictionary) -> void:
	save[GOAL_DAY_KEY] = Progress.today()
