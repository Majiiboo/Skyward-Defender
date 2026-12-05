class_name Achievements
extends RefCounted
# ACHIEVEMENTS for Google Play Games and Apple Game Center (the plan: store_listing/ADS-ACCOUNTS-PLAN.md,
# part 6). This file is only the LIST and one stub. It runs with NO plugin installed and nothing calls it yet.
# The in-game Trophies (Progress.TROPHIES) stay as they are: these are the platform's own badges on top.
#
# One table serves both stores, so every entry keeps to the tighter of the two rule sets:
#   points: a multiple of 5 (Google), at most 100 each and 1000 in total (Apple). This table adds up to 790,
#           which leaves room for new planets and heroes. Points can not be changed once an achievement is live.
#   count:  30 (Apple allows 100; Google asks for at least 10, and at least 4 that anyone earns in the first hour:
#           first_win, first_boss, first_evolution and kills_500 are those four).
#   inc:    true = the store shows progress. Google counts steps (goal = the number of steps, at most 10,000);
#           Apple takes a percentage (value x 100 / goal).
#   rule:   which number to compare with `goal`. The save keys each rule reads are listed above due().
# Our own "id" is used as the Apple achievement ID. Google makes up its own IDs: put them in PLAY_IDS.

const TABLE := [
	# --- the first hour
	{"id": "first_win",       "name": "First Light",        "text": "Win your first fight.",                            "rule": "best_stage",    "goal": 1,     "inc": false, "points": 5},
	{"id": "first_boss",      "name": "Boss Down",          "text": "Defeat your first boss.",                          "rule": "bosses_any",    "goal": 1,     "inc": false, "points": 10},
	{"id": "first_evolution", "name": "Something New",      "text": "Take an evolution in a fight.",                    "rule": "evolutions",    "goal": 1,     "inc": false, "points": 10},
	{"id": "kills_500",       "name": "Pest Control",       "text": "Destroy 500 enemies.",                             "rule": "kills",         "goal": 500,   "inc": true,  "points": 10},
	# --- the campaign: one for each planet cleared
	{"id": "planet_1",        "name": "Hive World Secured", "text": "Clear every stage of the Hive World.",             "rule": "best_stage",    "goal": 10,    "inc": false, "points": 15},
	{"id": "planet_2",        "name": "Scrap Belt Secured", "text": "Clear every stage of the Scrap Belt.",             "rule": "best_stage",    "goal": 20,    "inc": false, "points": 20},
	{"id": "planet_3",        "name": "Magma World Secured", "text": "Clear every stage of the Magma World.",           "rule": "best_stage",    "goal": 30,    "inc": false, "points": 25},
	{"id": "planet_4",        "name": "Crystal World Secured", "text": "Clear every stage of the Crystal World.",       "rule": "best_stage",    "goal": 40,    "inc": false, "points": 30},
	{"id": "planet_5",        "name": "Plasma Storm Secured", "text": "Clear every stage of the Plasma Storm.",         "rule": "best_stage",    "goal": 50,    "inc": false, "points": 40},
	{"id": "planet_6",        "name": "Sky Defender",       "text": "Clear the Sentinel World: all 60 stages.",         "rule": "best_stage",    "goal": 60,    "inc": false, "points": 60},
	# --- skill
	{"id": "perfect_10",      "name": "Untouchable",        "text": "Win 10 stages with 3 stars.",                      "rule": "perfect",       "goal": 10,    "inc": true,  "points": 25},
	{"id": "stars_90",        "name": "Rising Star",        "text": "Earn 90 stars.",                                   "rule": "stars",         "goal": 90,    "inc": true,  "points": 25},
	{"id": "stars_180",       "name": "Every Last Star",    "text": "Earn all 180 stars.",                              "rule": "stars",         "goal": 180,   "inc": true,  "points": 50},
	{"id": "elite_10",        "name": "Elite Wings",        "text": "Clear Elite stage 10.",                            "rule": "elite_stage",   "goal": 10,    "inc": false, "points": 30},
	# --- heroes
	{"id": "heroes_3",        "name": "Wingmates",          "text": "Own 3 heroes.",                                    "rule": "heroes_owned",  "goal": 3,     "inc": false, "points": 15},
	{"id": "heroes_all",      "name": "Full Squadron",      "text": "Own every hero.",                                  "rule": "heroes_all",    "goal": 0,     "inc": false, "points": 40},   # goal 0 = goal(): every hero players can meet (Heroes.pool(), 14 since Cinder and Tusk flew, 2026-12-05)
	{"id": "hero_legend",     "name": "Living Legend",      "text": "Raise any hero to 5 stars.",                     "rule": "hero_star_max", "goal": 5,     "inc": false, "points": 40},
	# --- builds made in a fight
	{"id": "evolutions_25",   "name": "Shape Shifter",      "text": "Take 25 evolutions.",                              "rule": "evolutions",    "goal": 25,    "inc": true,  "points": 20},
	{"id": "evo_triple",      "name": "Triple Threat",      "text": "Take 3 evolutions in one fight.",                  "rule": "evo_fight_max", "goal": 3,     "inc": false, "points": 20},
	{"id": "bond_first",      "name": "Stronger Together",  "text": "Take a bond in a fight.",                          "rule": "bonds",         "goal": 1,     "inc": false, "points": 10},
	{"id": "cards_500",       "name": "Stacked Deck",       "text": "Pick 500 power cards.",                            "rule": "cards",         "goal": 500,   "inc": true,  "points": 20},
	# --- modes
	{"id": "bounty_10",       "name": "Bounty Hunter",      "text": "Win 10 stage bounties.",                           "rule": "bounties",      "goal": 10,    "inc": true,  "points": 25},
	{"id": "horde_20",        "name": "Hold the Line",      "text": "Survive 20 waves in Horde.",                       "rule": "best_horde",    "goal": 20,    "inc": false, "points": 30},
	{"id": "bossrush_win",    "name": "Rush Hour",          "text": "Win a Boss Rush.",                                 "rule": "bossrush_wins", "goal": 1,     "inc": false, "points": 25},
	{"id": "run_win",         "name": "Expedition Leader",  "text": "Win an Expedition.",                               "rule": "runs_won",      "goal": 1,     "inc": false, "points": 20},
	# --- the long game
	{"id": "constellation_1", "name": "Stargazer",          "text": "Chart a full constellation: 10 stars of the star map.", "rule": "talents",   "goal": 10,    "inc": true,  "points": 20},
	{"id": "constellation_4", "name": "Sky Chart",          "text": "Chart all four constellations.",                   "rule": "talents",       "goal": 40,    "inc": true,  "points": 50},
	{"id": "kills_10000",     "name": "Exterminator",       "text": "Destroy 10,000 enemies.",                          "rule": "kills",         "goal": 10000, "inc": true,  "points": 40},
	{"id": "bosses_25",       "name": "Giant Slayer",       "text": "Defeat 25 planet bosses.",                         "rule": "bosses",        "goal": 25,    "inc": true,  "points": 30},
	{"id": "base_lv10",       "name": "Fortress",           "text": "Raise a base building to level 10.",               "rule": "base_level_max", "goal": 10,   "inc": false, "points": 30},
]

# Google Play makes up its own achievement IDs (they look like "CgkI..."). After the achievements are
# made in the Play Console, put them here: {our id: Google's id}. Apple uses our id as it is.
const PLAY_IDS := {}

static func by_id(id: String) -> Dictionary:
	for a in TABLE:
		if a.id == id:
			return a
	return {}

static func total_points() -> int:
	var n := 0
	for a in TABLE:
		n += int(a.points)
	return n

# THE NUMBER AN ACHIEVEMENT ASKS FOR. Its "goal", except "heroes_all" (Full Squadron): every hero a player can meet
# today, Heroes.pool().size() (the twelve, plus each new hero from the day his fight art lands: 14 since Cinder and
# Tusk, 2026-12-05). That number grows with every release, so Full Squadron is a plain UNLOCK, not counted in steps
# (Google fixes the steps once an achievement is live), and once it is earned it stays earned: an id in `already`
# (told to the store before) is never taken back, so a player who owned 12 of 12 keeps it when hero 13 arrives.
static func goal(a: Dictionary) -> int:
	if String(a.get("rule", "")) == "heroes_all":
		return Heroes.pool().size()
	return int(a.goal)

# the number a rule compares with goal(), for the rules that read the hero block
static func value(save: Dictionary, a: Dictionary) -> int:
	var h := Heroes.read(save)
	match String(a.get("rule", "")):
		"heroes_owned":
			return (h.owned as Array).size()
		"heroes_all":   # only heroes of the pool count (a hero still behind the release switch is no part of "every hero")
			var n := 0
			for id in Heroes.pool():
				if Heroes.owned(h, String(id)):
					n += 1
			return n
	return 0

# earned: reported before (kept for good), or reached now
static func earned(save: Dictionary, a: Dictionary, already: Array) -> bool:
	return already.has(String(a.id)) or value(save, a) >= goal(a)

# ==========================================================================================================
# STUB (lead): which achievements are earned by this save and not yet told to the store.
# `already` = the ids told to the store before (keep that list in the save, for example "ach_sent": [...]).
# It answers the ids to report now. It is empty until the rules below are connected.
#
# What each rule reads. "stats" = save.stats (what Progress.stat already reads):
#   best_stage      save.stage_unlocked - 1                      (Progress.stat "best_stage")
#   elite_stage     save.elite_unlocked - 1                      (the Elite ladder, StageData.elite_top)
#   kills           stats.kills            perfect   stats.perfect       cards   stats.cards
#   bosses          stats.bosses           (planet bosses)       bosses_any  stats.bosses_any  (mini-bosses too)
#   stars           the values of save.stars added up            (Progress.stat "stars")
#   heroes_owned    the size of save.hero.owned
#   heroes_all      how many heroes of Heroes.pool() are owned, against goal() = the size of the pool (value())
#   hero_star_max   the highest Heroes.tier(h, id) of the owned heroes, h = Heroes.read(save)  (5 = Legendary;
#                   it is the saved "tiers" count plus the hero's starting rarity, so do not read "tiers" raw)
#   bounties        the size of save.bounties.done
#   best_horde      save.best_horde
#   runs_won        how many values in save.runs_won are above 0 (one for each planet's Expedition won)
#   talents         save.talents                                 (a number: stars charted, 10 a constellation)
#   base_level_max  the highest value in save.base.levels
#   NEW counters, not in the save today (battle.gd would add them with Progress.bump at the end of a fight):
#   evolutions      stats.evolutions      evolutions taken, all fights
#   evo_fight_max   stats.evo_fight_max   the most evolutions taken in ONE fight (keep the highest)
#   bonds           stats.bonds           bonds taken
#   bossrush_wins   stats.bossrush_wins   Boss Rush lines won (save.bossrush only keeps the best line)
#
# Reporting (the plugin calls, for the lead):
#   Android: PlayGamesAchievementsClient  unlock_achievement(PLAY_IDS[id])  /  set_achievement_steps(PLAY_IDS[id], value)
#   iOS:     GKAchievement  percent_complete = minf(100.0, 100.0 * value / goal(a))   (goal(a), never the raw "goal": Full Squadron stores 0)  then  GKAchievement.report_achievement([a], callback)
#   Google keeps achievements earned offline and sends them later (Apple: not confirmed, so keep `already`
#   honest and try again). Report after a fight ends, not every frame.
# ==========================================================================================================
static func due(save: Dictionary, already: Array) -> Array:
	if save.is_empty() or already.size() >= TABLE.size():
		return []
	return []   # STUB: not connected yet
