extends SceneTree
# ECONOMY CHECK (2026-11-25, dev369): can a player who never pays reach everything?
#
# Run it with a SEPARATE save folder (it writes a made-up save while it plays its test players):
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_side_econ"\n' > override.cfg
#   godot --headless --path . --script res://tools/dev/economy_check.gd > economy.txt
#   rm override.cfg
# It refuses to run without that override (the real save is never touched).
# Settings (environment): ECON_DAYS (30) days printed one by one; ECON_MAX (240) days the test
# players go on for after that, to find the day stage 30 and stage 60 fall; ECON_ONLY=light|regular|heavy|bare|lost.
#
# What it prints:
#   A  what one fight pays, stage 1 to 60 (first clear and replay)
#   B  what every sink costs
#   C  crystals: what comes in by playing, what is priced in crystals, days of play for each
#   D  every part and material: who needs it, where it comes from (a need with no source = a soft lock)
#   E  three test players for 30 days (light / regular / heavy), day by day, then their milestones;
#      and two what-ifs on the regular one: "bare" (fights and quests only) and "lost" (he never
#      finds Trials or the Workshop, the only two sources of Rook's essence)
#
# RULES ARE NEVER COPIED: every price, reward, drop and timer is read from the game's own tables and
# static functions (Heroes, Gates, Parts, Materials, Arsenal, Base, Research, Talents, Mastery,
# Chips, Energy, Patrol, Progress, Season, Spin, Deals, StageOffers, Events, Bounties, Contracts,
# Campaign, Promotion, BossRush, Runs, Welcome, store.gd). Time passes for the test players by
# moving the save's own time stamps back, so Energy / Patrol / Research / the free chests refill
# exactly as the game refills them.
#
# TWO THINGS ARE MEASURED, NOT RULES (they live inside a running fight and cannot be called):
#   (2026-12-02: the table in use is MEASURED_1202B, which also holds the share of fights won and how long a lost
#   one lasts; a first clear pays for its lost tries. Switches ECON_MEAS=old|won|econ, ECON_LOSS=0. The lines below
#   describe the first table.)
#   MEASURED  what a WON fight paid and how long it took: tools/balance_sim.gd, SIM_KIT=auto
#             SIM_PILOT=human, 3 runs a stage, dev369, 2026-11-25 ("earned:" lines). Stages between
#             the measured ones are read off the nearest measured stages of the same zone.
#   D_REQ     how strong a kit must be to win a stage: the same sim with the hero held on one
#             rarity step (SIM_STAR=1..5) and with less income (SIM_WEALTH=1.0 / 0.5), 3 runs each.
# Re-measure both after any change to waves, bug health or coin drops.
# What a test player does NOT do (so the timelines are on the careful side): Elite, Horde, Boss
# Rush, the Expedition, rank trials, a second hero. He keeps Rook, the hero every player has.
# 2026-11-30 (REVIEW-economy.md): he also buys chips and levels the drone (two coin sinks that do
# not move his kit number); every day prints a second line with what he HOLDS; each player ends with
# the days to stages 10 / 20 / 30 / 45 / 60 and the first day each brake bit (power, coins, base
# levels, the pilot-level door, shards, essence). ECON_HOLDS=0 leaves the "holds" lines out.

const MENU_S := 25.0   # seconds between two fights (end screen, an upgrade, the next start)
# stage: [seconds, kills, card picks, coins, alloy, cells, cores, pilot XP] of one won first clear
const MEASURED_1130 := {
	# RE-MEASURED 2026-11-30 on the build after dev369 (2 runs a stage, human bot, auto kit; the averages).
	# Against the 2026-11-25 table: fights last a quarter to a half longer (stage 10 150 -> 205 s, 30 187 ->
	# 248 s, 60 156 -> 230 s), coins much the same except the last planet (stage 60 3,715 -> 9,800: its
	# salvage is Legendary). Coins swing by a third from run to run (salvage is a roll).
	# Stage 40 could NOT be re-measured: the auto kit lost it (see REVIEW-economy.md); its row is the old one with the time scaled.
	1: [55, 25, 3, 100, 2.5, 0.0, 0.0, 130], 2: [45, 49, 4, 45, 2.5, 0.0, 0.0, 187], 3: [50, 50, 4, 70, 2.5, 0.0, 0.0, 208],
	4: [81, 92, 7, 142, 5.5, 0.0, 0.0, 304], 5: [120, 119, 8, 366, 9, 2.0, 0.0, 406], 6: [120, 203, 10, 527, 9.5, 0.0, 0.0, 554],
	7: [130, 232, 10, 478, 9, 0.0, 0.0, 616], 8: [131, 274, 11, 618, 8.5, 0.0, 0.0, 712], 9: [140, 319, 12, 692, 10, 0.0, 0.0, 820],
	10: [205, 368, 15, 792, 16, 3.0, 0.0, 967], 12: [129, 427, 13, 850, 17, 0.0, 0.0, 1122], 15: [204, 700, 16, 1163, 32.5, 2.0, 0.0, 1760],
	18: [178, 864, 18, 1556, 37.5, 0.0, 0.0, 2155], 20: [236, 1034, 19, 1530, 52.5, 3.0, 1.0, 2567], 22: [149, 830, 17, 1421, 38.5, 5.0, 0.0, 2201],
	25: [188, 837, 17, 1566, 42.5, 8.0, 0.0, 2298], 28: [206, 1305, 20, 2614, 74.5, 12.0, 0.0, 3343], 30: [248, 1270, 20, 2498, 85, 12.5, 0.5, 3350],
	35: [193, 1034, 18, 2491, 58, 11.0, 0.0, 2997], 40: [240, 1602, 21, 2991, 87, 18.7, 0.3, 4377], 45: [163, 1371, 18, 1908, 82.5, 13.0, 0.0, 4046],
	50: [280, 2216, 21, 4274, 152, 30.0, 1.0, 6152], 55: [184, 1535, 18, 4364, 113, 23.0, 0.0, 4685], 60: [230, 2439, 20, 9828, 185, 36.5, 2.0, 6848],
}
# RE-MEASURED 2026-12-02 after difficulty round 2 (REVIEW-economy-3.md): balance_sim SIM_KIT=expect SIM_PILOT=human,
# 6 fights a stage, the averages of the WON ones (how many after each row). Coins are taken back through the dial
# (earned / StageData.coin_pay); the stage-60 boss trophy (6,000 coins, 2 cores) is taken out: this script pays it itself.
# Against 30 Nov: boss stages last 30-40% longer (10: 205 -> 262 s, 30: 248 -> 311, 50: 280 -> 362, 60: 230 -> 322),
# the early stages have 1.5-2x the bugs (GENTLE_STEP 0.1). Coins still swing by a third (the salvage roll).
# ECON_MEAS=old plays the 30 November table instead.
const MEASURED_1202 := {
	1: [57, 34, 3, 110, 2.7, 0.0, 0.0, 148], 2: [41, 49, 3, 96, 2.7, 0.0, 0.0, 187], 3: [45, 50, 4, 149, 3.0, 0.0, 0.0, 209],   # 6/6 6/6 6/6
	4: [75, 91, 6, 192, 4.7, 0.0, 0.0, 303], 5: [114, 100, 8, 330, 7.8, 2.0, 0.0, 368], 6: [124, 300, 10, 481, 11.5, 0.0, 0.0, 730],   # 6/6 6/6 6/6
	7: [136, 445, 10, 486, 15.7, 0.0, 0.0, 1002], 8: [140, 618, 11, 551, 20.7, 0.0, 0.0, 1337], 9: [151, 745, 12, 618, 24.2, 0.0, 0.0, 1596],   # 6/6 6/6 5/6
	10: [262, 744, 14, 886, 30.4, 3.0, 0.0, 1665], 12: [152, 761, 13, 818, 31.5, 0.0, 0.0, 1819], 15: [201, 857, 15, 1509, 40.4, 2.0, 0.0, 2183],   # 5/6 4/6 5/6
	18: [185, 915, 16, 1398, 40.0, 0.0, 0.0, 2344], 20: [323, 1235, 18, 2268, 55.8, 3.0, 0.2, 3077], 22: [166, 978, 16, 1289, 58.0, 9.0, 0.0, 2586],   # 6/6 4/6 2/6
	25: [190, 874, 15, 1984, 44.0, 9.8, 0.0, 2456], 28: [199, 1379, 18, 1704, 82.3, 11.8, 0.0, 3616], 30: [311, 1321, 18, 3320, 76.8, 14.8, 0.6, 3536],   # 4/6 6/6 5/6
	35: [179, 1013, 15, 2118, 61.7, 13.7, 0.0, 2984], 40: [312, 1738, 18, 5949, 117.0, 22.7, 1.0, 4746], 45: [200, 1170, 15, 3290, 82.2, 12.0, 0.0, 3653],   # 3/6 3/6 5/6
	50: [362, 2161, 18, 5972, 158.0, 22.2, 0.8, 6075], 55: [190, 2032, 18, 4074, 146.4, 23.4, 0.0, 5881], 60: [322, 3406, 20, 7636, 239.3, 42.0, 0.0, 9117],   # 6/6 5/6 3/6
}
# RE-MEASURED AGAIN 2026-12-02 (REVIEW-economy-3, round 2, after its review): the table above averaged WON fights only,
# 6 a stage, so a stage the kit loses half the time looked as quick as one it always wins. Now: balance_sim
# SIM_KIT=expect SIM_PILOT=human, 12 fights at every row (288 fights), the same build. Columns 1-8 are still the
# averages of the WON fights (coins through the dial as above, the stage-60 trophy out); column 9 = the share of
# the 12 the kit WON, column 10 = how long a LOST one lasted (seconds). _win_stage charges a first clear the lost
# tries (1/w - 1 of them: their time and their power, no pay). ECON_MEAS=won plays the table above (wins only),
# ECON_MEAS=econ this one with the win shares of balance_sim's SIM_KIT=econ (stages 35-60; see ECON_KIT_W).
const MEASURED_1202B := {
	1: [57, 34, 3, 73, 2.8, 0.0, 0.0, 148, 1.00, 0], 2: [42, 49, 4, 73, 2.8, 0.0, 0.0, 187, 1.00, 0], 3: [45, 50, 5, 121, 3.5, 0.0, 0.0, 208, 1.00, 0],   # 12/12 12/12 12/12
	4: [77, 92, 7, 204, 3.8, 0.0, 0.0, 304, 1.00, 0], 5: [120, 100, 8, 330, 6.8, 2.0, 0.0, 368, 1.00, 0], 6: [125, 300, 10, 582, 9.9, 0.0, 0.0, 732, 1.00, 0],   # 12/12 12/12 12/12
	7: [141, 443, 10, 506, 13.8, 0.0, 0.0, 998, 1.00, 0], 8: [138, 623, 11, 578, 21.5, 0.0, 0.0, 1340, 0.67, 100], 9: [146, 745, 12, 692, 23.6, 0.0, 0.0, 1594, 0.92, 97],   # 12/12 8/12 11/12
	10: [251, 736, 14, 941, 28.8, 3.0, 0.0, 1639, 0.75, 250], 12: [141, 770, 14, 842, 29.3, 0.0, 0.0, 1835, 0.83, 114], 15: [199, 835, 15, 1344, 45.5, 2.0, 0.0, 2149, 0.67, 80],   # 9/12 10/12 8/12
	18: [173, 954, 16, 1385, 42.8, 0.0, 0.0, 2418, 1.00, 0], 20: [314, 1184, 19, 2128, 68.1, 3.0, 0.3, 2987, 0.75, 220], 22: [164, 968, 16, 1384, 51.6, 8.0, 0.0, 2571, 0.83, 77],   # 12/12 9/12 10/12
	25: [186, 861, 15, 1457, 43.6, 9.1, 0.0, 2430, 0.67, 103], 28: [205, 1367, 18, 2126, 75.9, 12.1, 0.0, 3585, 0.75, 139], 30: [264, 1300, 18, 2440, 74.4, 13.5, 0.5, 3496, 0.67, 137],   # 8/12 9/12 8/12
	35: [208, 980, 15, 3343, 61.0, 10.6, 0.0, 2926, 0.67, 107], 40: [321, 1718, 19, 4647, 105.3, 16.7, 0.5, 4700, 0.50, 127], 45: [199, 1166, 15, 3036, 81.8, 13.1, 0.0, 3631, 0.92, 95],   # 8/12 6/12 11/12
	50: [385, 2171, 19, 6771, 151.9, 27.7, 0.6, 6088, 1.00, 0], 55: [186, 2021, 18, 4327, 147.7, 24.1, 0.0, 5850, 0.83, 130], 60: [372, 3423, 20, 8429, 253.9, 40.9, 0.8, 9169, 0.67, 126],   # 12/12 10/12 8/12
}
# SIM_KIT=econ (the economy player's hero, weapon and buildings WITHOUT his Lab, Star Chart and mastery), 12 fights a
# stage, 2026-12-02: [share won, seconds of a lost fight]. 55: 0 of 12 (held at 0.25, the floor _win_stage allows).
const ECON_KIT_W := {35: [0.75, 62], 40: [0.92, 146], 45: [0.67, 108], 50: [0.25, 101], 55: [0.0, 83], 60: [0.08, 71]}
static func _meas_table() -> Dictionary:
	match OS.get_environment("ECON_MEAS"):
		"old":
			return MEASURED_1130
		"won":
			return MEASURED_1202
		"econ":
			var t: Dictionary = MEASURED_1202B.duplicate(true)
			for st in ECON_KIT_W:
				var row: Array = t[st]
				row[8] = float(ECON_KIT_W[st][0])
				row[9] = float(ECON_KIT_W[st][1])
			return t
	return MEASURED_1202B
var MEASURED: Dictionary = _meas_table()
# the kit a stage needs (see _kit): [stage, kit number]; and the average level of the buildings fielded
const D_REQ := [[1, 1.0], [10, 1.45], [15, 1.9], [20, 2.3], [25, 2.9], [30, 3.5], [35, 4.1], [40, 4.6], [45, 5.5], [50, 6.0], [55, 6.6], [60, 7.2]]
const B_REQ := [[1, 0.0], [6, 0.5], [12, 1.0], [20, 2.0], [30, 3.0], [45, 4.0], [60, 5.0]]
const TRIAL_K := [0.85, 0.96, 1.05, 1.12, 1.2]   # an element trial step against the stage it is built from (steps 1 and 2 measured)
const TRIAL_S := [210.0, 270.0, 280.0, 290.0, 300.0]
const BASE_WANT := ["shield_gen", "repair_bay", "armory", "medbay"]   # what the test player builds, in order (the sim's order)
const PROFILES := [
	{"id": "light", "name": "LIGHT: one sitting of 20 minutes a day", "sessions": 1, "minutes": 20.0, "events": 1},
	{"id": "regular", "name": "REGULAR: one sitting a day, until the power runs out (an hour at most)", "sessions": 1, "minutes": 60.0, "events": 2},
	{"id": "heavy", "name": "HEAVY: three sittings a day, two hours in all", "sessions": 3, "minutes": 40.0, "events": 4},
	# THE THREE PLAYERS the balance is judged by (2026-12-01), all at an hour a day: they must stand clearly apart and none may be stuck
	{"id": "skilled", "name": "SKILLED: an hour a day, wins a stage with a kit 15% weaker, and buys what makes him strongest for the coin", "sessions": 1, "minutes": 60.0, "events": 2, "policy": "smart", "skill": 0.85},
	{"id": "careless", "name": "CARELESS: an hour a day, buys whatever he can afford in no order and never saves for an Ascend", "sessions": 1, "minutes": 60.0, "events": 2, "policy": "careless"},
	# two what-ifs on the regular player: how much do the free things carry, and what if he never finds the two places Rook's essence comes from
	{"id": "bare", "name": "FIGHTS ONLY: the regular player, but no Store freebies, no Patrol, no Daily Challenge, no event (quests claimed; he does use Trials and the Workshop)", "sessions": 1, "minutes": 60.0, "events": 0, "bare": true},
	{"id": "lost", "name": "NEVER FINDS TRIALS OR THE WORKSHOP: the regular player with every free thing, but no element trial, no merging, no crafting", "sessions": 1, "minutes": 60.0, "events": 2, "nocraft": true},
]

var STORE: GDScript = load("res://store.gd")
var rng := RandomNumberGenerator.new()
var sv := {}
var frac := {}
var notes: Array = []
var day_n := 0
var _spent := {}
var _got_crystals := {}
var _lost_e := 0.0   # power of lost tries not yet taken (see _win_stage)
var _lost_s := 0.0   # seconds spent on lost tries in all (printed at the end of a test player)
var _nocraft := false
var _bare := false
var _opts_left := 0        # how many things were still for sale when the test player last stopped buying (0 = coins have nowhere to go)
const MILESTONES := [5, 10, 15, 20, 30, 40, 45, 50, 60]
# PART E OF REVIEW-pods.md (2026-12-01): how many fights an upgrade takes, by how far the player is
const BANDS := [[1, 10], [11, 20], [21, 30], [31, 45], [46, 60]]
var _band_buys := {}
var _band_fights := {}
var _salv := {}
# what the fight's coins are after the income dial (StageData.COIN_PAY): MEASURED was taken with the dial at 1.0;
# the dial moves the bugs' coins; since 2026-12-02 (StageData.SALVAGE_DIALLED) the salvage pile too
func _pay(stage: int, coins: float) -> float:
	if _SD.get_script_constant_map().has("SALVAGE_DIALLED") and bool(_SD.get_script_constant_map()["SALVAGE_DIALLED"]):
		return coins * _coin_pay(stage)
	if not _salv.has(stage):
		_salv[stage] = _salvage_ev(stage, false)
	var sal: float = minf(float(_salv[stage]), coins)
	return (coins - sal) * _coin_pay(stage) + sal
# (read by name, so this script also runs on the game as it was BEFORE these dials existed: the "before" columns)
var _SD: Script = load("res://stage_data.gd")
var _PG: Script = load("res://progress.gd")
var _BT: Script = load("res://battle.gd")
var _pay_try: Array = []   # ECON_PAY="8:1,20:0.7,60:0.5" tries another income dial without touching the game
func _coin_pay(stage: int) -> float:
	if OS.get_environment("ECON_PAY") != "":
		if _pay_try.is_empty():
			for bit in OS.get_environment("ECON_PAY").split(","):
				_pay_try.append([float(bit.get_slice(":", 0)), float(bit.get_slice(":", 1))])
		return _lin(_pay_try, stage)
	return float(_SD.call("coin_pay", stage)) if _SD.get_script_constant_map().has("COIN_PAY") else 1.0
func _daily_key_at() -> int:
	return int(_PG.get_script_constant_map().get("DAILY_KEY_AT", 99))
func _daily_key() -> Dictionary:
	return _PG.get_script_constant_map().get("DAILY_KEY", {})
func _band() -> int:
	var cleared := int(sv.get("stage_unlocked", 1)) - 1
	for i in BANDS.size():
		if cleared <= int(BANDS[i][1]):
			return i
	return BANDS.size() - 1
var _policy := "cheap"     # how the test player spends: cheap | smart | careless (see _spend)
var _skill := 1.0          # the kit he needs against the average player (0.85 = he wins with a kit 15% weaker)
# ASSUMED, NOT MEASURED (2026-12-01): the owner asked for a harder game and the difficulty builder's numbers are
# not in yet, so past stage 10 a stage is taken to need a kit this much stronger than the 25 November table
# (the whole of it from stage 30). ECON_HARD=1.0 gives the old table back.
var HARD := float(OS.get_environment("ECON_HARD")) if OS.get_environment("ECON_HARD") != "" else 1.2

func _need(stage: int) -> float:
	return _lin(D_REQ, stage) * lerpf(1.0, HARD, clampf((stage - 10) / 20.0, 0.0, 1.0)) * _skill

func _initialize() -> void:
	var custom := bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false))
	if not custom or String(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")) == "":
		push_error("economy_check: no override.cfg with a custom user dir (see the top of this file); refusing to run on the real save")
		quit(1)
		return
	rng.seed = 369
	if OS.get_environment("ECON_KITFILE_TIDY") == "1" and FileAccess.file_exists(OS.get_environment("ECON_KITFILE")):   # only write the kit file out again, one line a stage (no test player is played)
		var kf = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("ECON_KITFILE")))
		if kf is Dictionary:
			_kit_write(OS.get_environment("ECON_KITFILE"), kf)
		quit()
		return
	# the building round-2 dials (REVIEW-buildings-2.md), as balance_sim reads them: ECON_BLD_K=0 and
	# ECON_LAB_W=1,1,1,1,1 give the straight lines back (they move the kit number this script judges by)
	if OS.get_environment("ECON_BLD_K") != "":
		Base.LATE_K = float(OS.get_environment("ECON_BLD_K"))
	if OS.get_environment("ECON_LAB_W") != "":
		var lw: Array = []
		for x in OS.get_environment("ECON_LAB_W").split(","):
			lw.append(float(x))
		Research.LEVEL_W = lw
	print("ECONOMY CHECK  build %s  save folder %s" % [BuildInfo.BUILD, OS.get_user_data_dir()])
	Promotion.TWISTS = false
	_section_income()
	_section_costs()
	_section_crystals()
	_section_materials()
	if OS.get_environment("ECON_KITS") != "0":
		_section_kits()
	var only := OS.get_environment("ECON_ONLY")
	for pf in PROFILES:
		if only == "" or only.split(",").has(String(pf.id)):
			_simulate(pf)
	quit()

# ------------------------------------------------------------------ F. the two sides of the kit (REVIEW-economy-3.md)
# The kits balance_sim plays the stages with (SIM_KITS=1 prints them; 2026-12-02 after difficulty round 2):
# [stage, hero level, step, weapon level, the four building levels]. EXPECT = SIM_KIT=expect (what the stages are
# tuned against); ECON = SIM_KIT=econ (balance_sim's ECON table, meant to be this script's light player).
# WR = won by hand in balance_sim (REVIEW-difficulty-2.md final runs; econ 16 fights, expect 24).
# Neither balance_sim kit holds talents (Star Chart), research or mastery; this script's players do.
const KITS_EXPECT := [[20, 20, 2, 9, [3, 3, 3, 1]], [25, 24, 3, 11, [3, 3, 3, 3]], [30, 30, 3, 13, [4, 4, 4, 3]], [35, 30, 3, 15, [5, 4, 4, 4]],
	[40, 33, 4, 17, [5, 5, 4, 4]], [45, 40, 4, 19, [6, 5, 5, 5]], [50, 40, 4, 21, [6, 6, 5, 5]], [55, 40, 4, 21, [6, 6, 6, 5]], [60, 45, 5, 22, [6, 6, 6, 6]]]
const KITS_ECON := [[20, 20, 2, 9, [4, 4, 4, 4]], [25, 23, 3, 10, [4, 4, 4, 4]], [30, 26, 3, 12, [5, 5, 5, 5]], [35, 28, 3, 13, [5, 5, 5, 5]],
	[40, 30, 4, 14, [6, 6, 6, 6]], [45, 32, 4, 15, [6, 6, 6, 6]], [50, 35, 4, 16, [7, 7, 7, 7]], [55, 37, 4, 17, [7, 7, 7, 7]], [60, 39, 4, 18, [8, 8, 8, 8]]]
const WR_EXPECT := {20: "15/24", 25: "21/24", 30: "20/24", 35: "16/24", 40: "18/24", 45: "18/24", 50: "22/24", 55: "20/24", 60: "19/24"}
const WR_ECON := {40: "9/16", 45: "6/16", 50: "4/16", 55: "3/16", 60: "1/16"}

# the kit number (see _kit) of a bare kit: hero, weapon and buildings only, no talents, research or mastery
func _kit_of(row: Array) -> float:
	var keep := sv
	var hid := "rook"
	var cls := Arsenal.equipped(Arsenal.read({}), hid)
	var lv: Array = row[4]
	var levels := {}
	for i in BASE_WANT.size():
		levels[BASE_WANT[i]] = int(lv[i])
	sv = {"stage_unlocked": int(row[0]), "coins": 0, "crystals": 0, "pilot_xp": 0,
		"hero": {"selected": hid, "owned": [hid], "levels": {hid: int(row[1])}, "def": {hid: 1}, "tiers": {hid: maxi(int(row[2]) - Heroes.arrive_star(hid) + 1, 1)}, "shards": {}},
		"arsenal": {hid: {"equipped": cls, "owned": [cls], "levels": {cls: int(row[3])}}},
		"base": {"slots": BASE_WANT.duplicate(), "levels": levels}}
	var k := _kit_full()
	sv = keep
	return k

# the test player's own hero, weapon and buildings as a bare kit (what balance_sim could play)
func _bare_now() -> float:
	var hs := Heroes.read(sv)
	var ar := Arsenal.read(sv)
	var b := Base.read(sv)
	var lv: Array = []
	for id in BASE_WANT:
		lv.append(Base.level(b, String(id)) if b.slots.has(id) else 0)
	return _kit_of([int(sv.get("stage_unlocked", 1)), Heroes.level(hs, _hid()), Heroes.tier(hs, _hid()), Arsenal.level(ar, _hid(), Arsenal.equipped(ar, _hid())), lv])

func _section_kits() -> void:
	print("\n==== F. THE KIT A STAGE IS TUNED FOR (balance_sim) AGAINST THE KIT THIS SCRIPT SAYS A STAGE NEEDS")
	print("stage | this script's need | EXPECT kit: number, won by hand | ECON kit: number, won by hand   (bare kits: no talents, research, mastery)")
	for i in KITS_EXPECT.size():
		var st := int(KITS_EXPECT[i][0])
		print("  %2d  |   %5.2f            | %5.2f  %-6s  (Lv.%d step %d, weapon %d) | %5.2f  %-6s  (Lv.%d step %d, weapon %d)" % [st, _need(st),
			_kit_of(KITS_EXPECT[i]), String(WR_EXPECT.get(st, "-")), int(KITS_EXPECT[i][1]), int(KITS_EXPECT[i][2]), int(KITS_EXPECT[i][3]),
			_kit_of(KITS_ECON[i]), String(WR_ECON.get(st, "-")), int(KITS_ECON[i][1]), int(KITS_ECON[i][2]), int(KITS_ECON[i][3])])

# ------------------------------------------------------------------ helpers
static func _lin(table: Array, x: float) -> float:
	if x <= float(table[0][0]):
		return float(table[0][1])
	for i in table.size() - 1:
		if x <= float(table[i + 1][0]):
			var k := (x - float(table[i][0])) / maxf(float(table[i + 1][0]) - float(table[i][0]), 0.001)
			return lerpf(float(table[i][1]), float(table[i + 1][1]), k)
	return float(table[-1][1])

static func _zone(stage: int) -> int:
	return 0 if stage <= 10 else (1 if StageData.area_stage(stage) <= 5 else 2)   # planet 1; a 13-wave stage; a 16-wave stage

# what a won first clear of `stage` paid, measured: {s, kills, picks, coins, alloy, cell, core, xp, exact}
func _meas(stage: int) -> Dictionary:
	var keys := ["s", "kills", "picks", "coins", "alloy", "cell", "core", "xp"]
	var lo := -1
	var hi := -1
	for m in MEASURED:
		if _zone(int(m)) != _zone(stage):
			continue
		if int(m) <= stage and (lo < 0 or int(m) > lo):
			lo = int(m)
		if int(m) >= stage and (hi < 0 or int(m) < hi):
			hi = int(m)
	if lo < 0:
		lo = hi
	if hi < 0:
		hi = lo
	var k := 0.0 if hi == lo else float(stage - lo) / float(hi - lo)
	var out := {"exact": MEASURED.has(stage)}
	for i in keys.size():
		out[keys[i]] = lerpf(float(MEASURED[lo][i]), float(MEASURED[hi][i]), k)
	# columns 9 and 10 (tables since REVIEW-economy-3 round 2): the share of fights the measured kit WON and how long a
	# LOST one lasted. Older tables have neither: every fight won (w 1).
	var lo_r: Array = MEASURED[lo]
	var hi_r: Array = MEASURED[hi]
	out["w"] = lerpf(float(lo_r[8]) if lo_r.size() > 8 else 1.0, float(hi_r[8]) if hi_r.size() > 8 else 1.0, k)
	out["s_lost"] = lerpf(float(lo_r[9]) if lo_r.size() > 9 else 0.0, float(hi_r[9]) if hi_r.size() > 9 else 0.0, k)
	return out

func _mc_drop(stage: int, elite: bool, n: int) -> Dictionary:
	var sum := {}
	for i in n:
		var d := Materials.stage_drop(stage, elite, rng)
		for k in d:
			sum[k] = float(sum.get(k, 0.0)) + float(d[k]) / n
	return sum

func _salvage_ev(stage: int, elite: bool) -> float:
	var t := 0.0
	for i in 400:
		t += GearData.drop_coins(String(GearData.roll_drop(stage, rng).rarity))
	return t / 400.0 * GearData.drop_chance(stage, elite)

static func _short(d: Dictionary) -> String:
	var bits: Array = []
	for k in d:
		var v: float = float(d[k])
		if v >= 0.005:
			bits.append("%s %s" % [("%.2f" % v) if v < 10.0 and v != floorf(v) else str(int(v)), String(k)])
	return ", ".join(bits) if not bits.is_empty() else "-"

static func _n(v: float) -> String:
	var s := str(int(round(v)))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

# ------------------------------------------------------------------ A: what a fight pays
func _section_income() -> void:
	print("\n==== A. WHAT ONE WON FIGHT PAYS (Standard). kill-coin floor = bugs x their coin value from the wave list; measured = a real fight (~ = read off neighbours)")
	print("stage waves  bugs  floor  salvage  | measured: sec  coins  alloy  cell  core  XP first / replay | power | drops every win (average)")
	var total := {"coins": 0.0, "xp": 0.0, "alloy": 0.0, "cell": 0.0, "core": 0.0, "s": 0.0}
	for s in range(1, StageData.MAX_STAGE + 1):
		var bugs := 0
		var floor_c := 0
		for wave in StageData.waves(s):
			for spec in wave:
				bugs += int(spec[1])
				floor_c += int(spec[1]) * int(StageData.ENEMIES[spec[0]].get("coins", 0))
		var m := _meas(s)
		var drop := _mc_drop(s, false, 300)
		if StageData.boss_kind(s) != "":
			drop["shards for " + Heroes.hero_for_planet(s)] = 3.0 if StageData.boss_kind(s) == "boss" else 2.0
		for k in total:
			total[k] += float(m[k])
		print("%5d %5d %5d %6d %8.0f  | %s%4.0f %6.0f %6.0f %5.1f %5.1f %6.0f / %-6.0f | %5d | %s" % [s, StageData.wave_count(s), bugs, floor_c, _salvage_ev(s, false),
			" " if m.exact else "~", m.s, m.coins, m.alloy, m.cell, m.core, m.xp, float(m.xp) - Turrets.first_clear_bonus(s), Energy.cost(false, s), _short(drop)])
	print("ALL 60 FIRST CLEARS TOGETHER: %s coins, %s pilot XP (pilot Lv.%d), %s alloy, %s cells, %s cores, %.1f hours of fighting" % [_n(total.coins), _n(total.xp),
		Turrets.pilot_level(int(total.xp)), _n(total.alloy), _n(total.cell), _n(total.core), float(total.s) / 3600.0])
	print("There is NO coin bonus for a first clear and NO cut for a replay: a replay pays the same coins, parts and drops; only the first-clear pilot XP is missing.")
	print("A LOST fight keeps the coins and parts picked up (battle _end_run) and the pilot XP of its kills; it pays no drops.")
	print("ELITE (8 power, from pilot Lv.10): every win drops salvage and 3 shards (4 on a boss stage); a 5th stage an Epic key and 2 essences. Example drops:")
	for s in [5, 10, 15, 25, 35, 45, 55]:
		print("   Elite %2d: salvage %4.0f coins, %s, shards for %s" % [s, _salvage_ev(s, true), _short(_mc_drop(s, true, 400)), Heroes.hero_for_planet(s)])

# ------------------------------------------------------------------ B: what things cost
func _sum_needs(into: Dictionary, need: Dictionary) -> void:
	for k in need:
		into[k] = int(into.get(k, 0)) + int(need[k])

# everything in `need` counted back to alloy and coins through the merges and recipes (what a player without drops would pay)
func _as_alloy(need: Dictionary) -> Dictionary:
	var out := {"alloy": 0.0, "coins": 0.0}
	var todo := need.duplicate()
	var guard := 0
	while not todo.is_empty() and guard < 200:
		guard += 1
		var k: String = todo.keys()[0]
		var n: float = float(todo[k])
		todo.erase(k)
		if k == "alloy":
			out.alloy += n
			continue
		var done := false
		for src in Parts.MERGE:
			if String(Parts.MERGE[src]) == k:
				todo[src] = float(todo.get(src, 0.0)) + n * Parts.MERGE_COST
				done = true
		if done:
			continue
		for rc in Materials.RECIPES:
			if Materials.makes(rc, k.trim_prefix("ess_")).has(k) and String(rc.id) != "key_e":
				out.coins += n * float(rc.coins)
				for nk in rc.needs:
					todo[nk] = float(todo.get(nk, 0.0)) + n * float(rc.needs[nk])
				done = true
				break
		if not done:
			out[k] = float(out.get(k, 0.0)) + n   # no way to make it
	return out

func _section_costs() -> void:
	print("\n==== B. WHAT EVERY SINK COSTS")
	print("-- HERO LEVELS (coins, Heroes.level_cost). The level cap is 10 a rarity step.")
	var acc := 0
	for lv in range(1, Heroes.MAX_LEVEL):
		acc += Heroes.level_cost(lv)
		if (lv + 1) % 10 == 0:
			print("   to Lv.%3d: %9s coins in all (the last level %d)" % [lv + 1, _n(acc), Heroes.level_cost(lv)])
	print("-- ASCEND, the rarity steps (Gates.need 'hero'): coins + his shards + essences of his element + Hero Cores (were Prime Coils); the door is a PILOT level")
	var tot := {"coins": 0, "shards": 0, "ess": 0, "coil": 0}
	for star in range(2, Gates.MAX_STAR + 1):
		var nd := Gates.need("hero", star, "ion")
		tot.coins += int(nd.coins)
		tot.shards += int(nd.shards)
		tot.ess += int(nd.mats.get("ess_ion", 0))
		tot.coil += int(nd.mats.get("herocore", 0))
		print("   %-10s (step %2d): %7s coins, %3d shards, %2d essences, %d Hero Cores; pilot Lv.%2d (%s pilot XP); cap Lv.%d, weapon cap Lv.%d  | so far: %s coins, %d shards, %d essences, %d Hero Cores" % [
			Gates.step_name(star), star, _n(nd.coins), int(nd.shards), int(nd.mats.get("ess_ion", 0)), int(nd.mats.get("herocore", 0)), Gates.door(star), _n(Turrets.xp_for_level(Gates.door(star))),
			Gates.level_cap("hero", star), int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1]), _n(tot.coins), tot.shards, tot.ess, tot.coil])
	print("   ability upgrades: %s shards of his own (three, bought in order)" % str(Heroes.ABILITY_UP_COST))
	print("-- HEROES TO UNLOCK (Heroes.UNLOCK_SHARDS): his own shards, by rarity (Sparks: the stage-%d gift)" % Heroes.GIFT_STAGE)
	for id in Heroes.ORDER:
		var hero: Dictionary = Heroes.ROSTER[id]
		print("   %-10s %-9s element %-9s: %s" % [String(hero.name), Heroes.rarity_name(id), String(hero.element), "free" if id == Heroes.DEFAULT else Heroes.cost_text(id)])
	print("-- WEAPONS: the 2nd / 3rd / 4th of a hero open at hero Lv.%s for %s coins. Levels (GearData.upgrade_cost + Materials.weapon_need):" % [str(Arsenal.OPEN_LEVEL.slice(1)), str(Arsenal.OPEN_COST.slice(1))])
	acc = 0
	var needs := {}
	for wl in range(1, GearData.MAX_LEVEL):
		acc += GearData.upgrade_cost(wl)
		var nd2 := Materials.weapon_need(wl, "ion")   # (its line only since 2026-12-04)
		_sum_needs(needs, nd2)
		if Arsenal.CAPS.has(wl + 1):
			var aa2 := _as_alloy(needs)
			print("   to Lv.%2d (cap of step %d): %7s coins + %s   [= %.0f alloy + %s craft coins if nothing dropped]" % [wl + 1, Arsenal.CAPS.find(wl + 1) + 1, _n(acc), _short(needs), aa2.alloy, _n(aa2.coins)])
	print("   mastery, per weapon: kills %s, coins %s" % [str(Mastery.KILLS), str(Mastery.COST)])
	var chip_line: Array = []
	var chip_total := 0
	for id in Chips.ORDER:
		chip_total += Chips.cost(id)
	for r in Chips.RARITIES:
		chip_line.append("%s %s coins after stage %d" % [String(Chips.RARITY[r].name), _n(Chips.RARITY[r].cost), int(Chips.RARITY[r].stage)])
	print("   chips (bought once, coins): %s; all %d general chips: %s coins" % ["; ".join(chip_line), Chips.ORDER.size(), _n(chip_total)])
	print("-- BASE: slots open after stage %s. Build costs: %s" % [str(Base.SLOT_OPENS_AFTER), ", ".join(Base.ORDER.map(func(id): return "%s %d (after stage %d)" % [String(Base.BUILDINGS[id].name), Base.build_cost(id), int(Base.BUILDINGS[id].from)]))])
	acc = 0
	needs = {}
	for lv in range(1, Base.MAX_LEVEL):
		acc += Base.level_cost(lv)
		_sum_needs(needs, Base.level_parts(lv))
		if [3, 5, 7, 10].has(lv + 1):
			print("   one building to Lv.%2d: %6s coins + %s   [= %.0f alloy]" % [lv + 1, _n(acc), _short(needs), _as_alloy(needs).alloy])
	# THE RESEARCH TREE with levels inside nodes (Rudy 2026-12-04): whole-node prices unchanged, waits per level
	var lab_coins := 0
	var lab_secs := 0
	var lab_picks := {}
	for lab_id in ResearchTree.ORDER:
		var lab_pk := String(ResearchTree.NODES[lab_id].get("pick", ""))
		if lab_pk != "":
			if lab_picks.has(lab_pk):
				continue
			lab_picks[lab_pk] = true
		lab_coins += Research.node_cost(String(lab_id))
		lab_secs += Research.node_time(String(lab_id))
	print("-- RESEARCH TREE (after stage %d): %d nodes, %d levels (one keystone of each pick), one bench; whole-node coins by tier %s; all of it %s coins and %.1f days of lab time; a rush is 1 crystal per %.1f minutes" % [
		Research.RESEARCH_FROM, ResearchTree.ORDER.size(), Research.levels_all(), str(Research.COST), _n(lab_coins), lab_secs / 86400.0, Research.RUSH_MIN])
	print("-- TALENT MAP: node N needs pilot Lv.N")
	acc = 0
	needs = {}
	for n in range(1, Talents.SIZE + 1):
		var c := Talents.cost(n)
		acc += int(c.coins)
		_sum_needs(needs, c.mats)
		if n % 10 == 0:
			print("   nodes 1-%2d: %8s coins + %s (node %d alone: %s)" % [n, _n(acc), _short(needs), n, Talents.cost_text(n)])
	var dead: Array = []
	for n in range(1, Talents.SIZE + 1):
		if String(Talents.node(n).stat) == "turret_dmg":
			dead.append(n)
	print("   NOTE nodes %s give 'Turret damage': turrets left the game on 2026-11-10 and nothing reads that number." % str(dead))
	print("-- DRONE (pilot Lv.%d): level cap 2 a step; level cost 140 x level; its steps (Gates.need 'drone') ask the BODY's essence:" % DroneData.UNLOCK_LEVEL)
	for star in [2, 3, 4, 5]:
		var dn := Gates.need("drone", star, DroneData.body_element("scout"))
		print("   step %d: %s coins + %s, pilot Lv.%d" % [star, _n(dn.coins), _short(dn.mats), Gates.door(star)])
	for id in DroneData.BODIES:
		if DroneData.is_bought(id):
			print("   body %-10s %s | or %d crystals" % [String(DroneData.BODIES[id].name), DroneData.cost_text(id), DroneData.crystal_price(id)])
	print("-- POWER: %d at most, +1 every %d minutes (empty to full in %.0f hours, %d a day); a stage %d, Elite %d, Patrol fills %d + %d (collect free); stages 1-%d free; %d power for %d crystals" % [
		Energy.MAX, int(Energy.REGEN_S / 60.0), Energy.MAX * Energy.REGEN_S / 3600.0, int(86400.0 / Energy.REGEN_S), Energy.STAGE_COST, Energy.ELITE_COST, int(Energy.PATROL_FILL[0]), int(Energy.PATROL_FILL[1]), Energy.FREE_STAGES, Energy.REFILL, Energy.REFILL_PRICE])

# ------------------------------------------------------------------ C: crystals
func _chest_ev(tier: String, n: int) -> Dictionary:
	var s := {"crystals": 2000000000, "selected_stage": 1, "materials": {"key_u": n + 10, "key_e": n + 10}}
	# (the Epic Pod has no crystal price since 2026-12-02: it is opened with its Keycard)
	var how := "crystals" if int(STORE.KEY_CHESTS[tier].crystals) > 0 else "key"
	var sum := {}
	for i in n:
		var r: Dictionary = STORE.chest_open_in(s, tier, how, rng)
		for k in r:
			if typeof(r[k]) == TYPE_INT or typeof(r[k]) == TYPE_FLOAT:
				sum[k] = float(sum.get(k, 0.0)) + float(r[k]) / n
	return sum

func _section_crystals() -> void:
	print("\n==== C. CRYSTALS")
	var ev := {}
	for t in STORE.CHEST_ORDER:
		ev[t] = _chest_ev(String(t), 4000)
		print("   one %s open pays on average (pity counted): %s   [%s%s]" % [String(STORE.KEY_CHESTS[t].name), _short(ev[t]), ("crystal price %d" % int(STORE.KEY_CHESTS[t].crystals)) if int(STORE.KEY_CHESTS[t].crystals) > 0 else "Keycard only", ", one free open a day" if bool(STORE.KEY_CHESTS[t].free) else ""])
	var daily := {}
	var q := 0.0
	for m in Progress.DAILY_POOL:
		q += float(Dictionary(m.reward).get("crystals", 0)) * Progress.DAILY_COUNT / Progress.DAILY_POOL.size()
	daily["daily quests (all %d done)" % Progress.DAILY_COUNT] = q + float(Progress.DAILY_ALL_BONUS.crystals)
	daily["Daily Challenge (after stage %d)" % Promotion.DAILY_FROM] = float(Promotion.daily_reward({"stage_unlocked": 20}).crystals) + float(ev["u"].get("crystals", 0.0))
	var att := 0.0
	for a in Progress.ATTEND:
		att += float(a.get("crystals", 0)) / Progress.ATTEND.size()
	daily["attendance calendar"] = att
	var sp := 0.0
	for i in Spin.SEGMENTS.size():
		var rw: Dictionary = Spin.SEGMENTS[i].reward
		sp += Spin.chance(i) * (float(rw.get("crystals", 0)) + float(rw.get("key_u", 0)) * float(ev["u"].get("crystals", 0.0)) + float(rw.get("key_e", 0)) * float(ev["e"].get("crystals", 0.0)))
	daily["free spin (after stage %d)" % Spin.SPIN_FROM] = sp
	daily["free Uncommon chest"] = float(ev["u"].get("crystals", 0.0))
	if bool(STORE.KEY_CHESTS["e"].free):
		daily["free Epic Pod"] = float(ev["e"].get("crystals", 0.0))
	daily["the day's Keycard (daily quest %d of %d)" % [_daily_key_at(), Progress.DAILY_COUNT]] = float(_daily_key().get("key_u", 0)) * float(ev["u"].get("crystals", 0.0))
	var pk := 0.0
	for p in STORE.PACKS_FREE:
		pk += (float(p.free.get("crystals", 0)) + float(p.free.get("key_u", 0)) * float(ev["u"].get("crystals", 0.0)) + float(p.free.get("key_e", 0)) * float(ev["e"].get("crystals", 0.0))) * STORE.DAY_S / float(p.every)
	daily["Daily, Weekly and Monthly Pack (crystals and what their Keycards pay)"] = pk
	daily["welcome-back gift (a day away)"] = float(Welcome.GIFT_DAY.crystals)
	var tr := 0.0
	for t in Events.TRACK:
		tr += float(Dictionary(t.reward).get("crystals", 0)) + float(Dictionary(t.reward).get("key_e", 0)) * float(ev["e"].get("crystals", 0.0)) + float(Dictionary(t.reward).get("key_u", 0)) * float(ev["u"].get("crystals", 0.0))
	var shop_c := 0.0
	for it in Events.SHOP:
		if Dictionary(it.give).has("crystals"):
			shop_c += float(it.give.crystals) * int(it.limit)
	daily["weekly event, whole track (%d points = about %d wins a week) + its store" % [int(Events.TRACK[-1].points), int(ceil(float(Events.TRACK[-1].points) / 25.0))]] = (tr + shop_c) / 7.0
	var se := 0.0
	for t in range(1, Season.TIERS + 1):
		se += float(Season.reward(t, false).get("crystals", 0))
	daily["Season free track (all %d tiers = %d season XP in 30 days)" % [Season.TIERS, Season.TIERS * Season.TIER_XP]] = se / 30.0
	var sum := 0.0
	print("-- COMING IN EVERY DAY (average crystals a day; keys counted as the crystals their chest pays)")
	for k in daily:
		sum += float(daily[k])
		print("   %5.1f  %s" % [float(daily[k]), k])
	print("   %5.1f  A DAY, everything claimed (%.1f without the weekly event)" % [sum, sum - (tr + shop_c) / 7.0])
	print("-- ONE TIME")
	var once := {}
	var c := 0
	for m in Progress.CAREER:
		c += int(Dictionary(m.reward).get("crystals", 0))
	once["career quests"] = c
	c = 0
	for st in HeroQuests.STEPS:   # (2026-12-02) every hero's own ten steps; counted for the two heroes a player usually plays
		c += int(Dictionary(st.reward).get("crystals", 0))
	once["hero quests (%d a hero; two heroes counted, %d for all %d)" % [c, c * Heroes.ROSTER.size(), Heroes.ROSTER.size()]] = c * 2
	c = 0
	for r in Progress.TROPHY_REWARD:
		c += int(r.crystals)
	once["trophies (%d x three tiers; gold tiers are months away)" % Progress.TROPHIES.size()] = c * Progress.TROPHIES.size()
	c = 0
	for x in Codex.CRYSTALS:
		c += int(x)
	once["collection book (%d pages)" % Codex.CATS.size()] = c * Codex.CATS.size()
	c = 0
	for a in StageData.AREAS.size():
		for k in 3:
			c += int(Campaign.chest_reward(a, k).crystals)
	once["campaign star chests (the third of a planet needs all 30 stars)"] = c
	c = 0
	for s in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
		c += int(Bounties.reward(s).crystals)
	once["stage bounties (55 of them)"] = c
	c = 0
	for n in range(BossRush.MILE, 25, BossRush.MILE):   # the endless ladder: its milestones through two laps
		c += int(BossRush.mile_reward(n).crystals)
	once["Boss Rush, milestones through 24 rounds"] = c
	once["element trials, last step x %d elements" % Heroes.ELEMENTS.size()] = Promotion.ETRIAL_CRYSTALS_LAST * Heroes.ELEMENTS.size()
	c = 0
	for code in STORE.CODES:
		c += int(Dictionary(STORE.CODES[code]).get("crystals", 0))
	once["redeem codes in store.gd CODES (%s)" % ", ".join(STORE.CODES.keys())] = c
	var osum := 0
	for k in once:
		osum += int(once[k])
		print("   %5d  %s" % [int(once[k]), k])
	print("   %5d  in all" % osum)
	print("-- REPEATABLE WITHOUT A DAILY LIMIT")
	for p in [1, 6, 12]:   # (the ladder: first-clear only, one a day at most; not repeatable any more)
		var run := {"exp": p, "stages": Runs.stages_of(p), "stages_done": Runs.stages_of(p), "won": true}
		var rr := Runs.reward(run)
		print("   Expedition %d BEATEN, once (one start = %d power for its %d stages): %s  -> about %.0f crystals with its keys opened" % [p, Energy.STAGE_COST, Runs.stages_of(p), _short(rr),
			float(rr.get("crystals", 0)) + float(rr.get("key_e", 0)) * float(ev["e"].get("crystals", 0.0)) + float(rr.get("key_u", 0)) * float(ev["u"].get("crystals", 0.0))])
	var m5 := _meas(5)
	var per_h := 3600.0 / (float(m5.s) + MENU_S)
	print("   %sstage 5 again and again (IF it cost no power; %.0f s a win): every win an Uncommon key, an essence, 2 shards, a cell and sure salvage -> %.0f wins an hour = %.0f keys = %.0f crystals an hour as Uncommon chests, %.0f an hour if three keys are crafted into an Epic key (500 coins); plus about %s coins an hour" % [
		("CLOSED (stage 5 costs %d power since 2026-11-30). It was: " % Energy.cost(false, 5)) if Energy.cost(false, 5) > 0 else "OPEN: ", float(m5.s), per_h, per_h, per_h * float(ev["u"].get("crystals", 0.0)), per_h / 3.0 * float(ev["e"].get("crystals", 0.0)), _n(per_h * (float(m5.coins) + float(ev["u"].get("coins", 0.0))))])
	print("   an Elite boss stage (8 power): an Epic key every win = %.0f crystals" % float(ev["e"].get("crystals", 0.0)))
	print("   a bounty LOST on purpose: CLOSED (battle _end_run: it gives the power back but keeps no coins and no parts; only the pilot XP of its kills stays)")
	var boss_day := int(86400.0 / Energy.REGEN_S) / Energy.STAGE_COST
	print("   a boss stage replayed with ALL of a day's power (%d wins, about %.1f hours): %d Uncommon Keycards (= %d Epic Keycards crafted = about %.0f crystals), %d essences, %d to %d shards of the hero on duty; the brake is power alone" % [
		boss_day, boss_day * (float(_meas(10).s) + MENU_S) / 3600.0, boss_day, boss_day / 3, boss_day / 3.0 * float(ev["e"].get("crystals", 0.0)), boss_day, boss_day * 2, boss_day * 3])
	print("-- PRICED IN CRYSTALS (days of play at %.0f a day, a regular player without the event; and at %.0f)" % [sum - (tr + shop_c) / 7.0, sum])
	var prices := {}
	prices["Season premium track (pays back %d crystals over its 30 tiers)" % _season_prem_crystals()] = Season.PREMIUM_COST
	for t in STORE.CHEST_ORDER:
		if int(STORE.KEY_CHESTS[t].crystals) > 0:   # (the Epic Pod: Keycard only)
			prices["%s, one open" % String(STORE.KEY_CHESTS[t].name)] = int(STORE.KEY_CHESTS[t].crystals)
	for o in STORE.OFFERS:
		prices["Store: %s (%s)" % [String(o.name), String(o.text)]] = int(o.price)
	prices["an extra spin (%d a day)" % Spin.EXTRA_MAX] = Spin.EXTRA_COST
	prices["%d power" % Energy.REFILL] = Energy.REFILL_PRICE
	prices["rushing a 24-hour research level"] = int(ceil(float(Research.WAIT_S["t5"][0]) / 60.0 / Research.RUSH_MIN))
	for id in DroneData.BODIES:
		if DroneData.is_bought(id):
			prices["drone body %s" % String(DroneData.BODIES[id].name)] = DroneData.crystal_price(id)
	# (stage offers are real money only since 2026-12-04: not a crystal sink any more)
	for p in Deals.POOL:
		if String(p.cur) == "crystals":
			prices["daily deal: %s" % String(p.name)] = int(p.cost)
	prices["one missing essence in an upgrade"] = int(Materials.KINDS["ess_ion"].crystals)
	prices["one missing Prime Coil"] = int(Materials.KINDS["coil"].crystals)
	var base_rate := sum - (tr + shop_c) / 7.0
	for k in prices:
		print("   %5d crystals = %5.1f days / %5.1f days   %s" % [int(prices[k]), float(prices[k]) / base_rate, float(prices[k]) / sum, k])
	print("-- REAL MONEY (store.gd PACKS: shown on the Store page today with a price, a tap says 'Opens with the Google Play release')")
	for p in STORE.PACKS:
		print("   %-16s %-28s %s" % [String(p[0]), String(p[1]), String(p[2])])
	for p in STORE.PACKS_FREE:
		print("   %s: the free part is real; its PAID part ('%s') is a 'SOON' tile / line" % [String(p.name), String(p.paid)])
	_section_price_table()

# THE ONE PRICE TABLE (2026-12-02, REVIEW-economy-2.md): every crystal price against its worth (Deals.worth),
# where an Epic Keycard can be bought, and the crystals a dollar of each real-money pack
func _section_price_table() -> void:
	print("-- THE PRICE TABLE: worth in crystals (a crystal = %d coins) against the price" % int(Deals.COIN_CR))
	for o in STORE.OFFERS:
		if Dictionary(o.get("reward", {})).has("coins"):
			print("   Store %-22s %5d crystals for %6d coins = %5.1f coins a crystal" % [String(o.name), int(o.price), int(o.reward.coins), float(o.reward.coins) / float(o.price)])
	for p in Deals.POOL:
		var w: float = Deals.worth(Dictionary(p.give))
		print("   deal  %-22s worth %6.0f, price %5d %-8s (%d%% off)" % [String(p.name), w * (float(Deals.COIN_CR) if String(p.cur) == "coins" else 1.0), int(p.cost), String(p.cur), Deals.off_percent(p)])
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		var so := StageOffers.offer(k * StageOffers.EVERY)
		print("   stage offer %2d: worth %4d crystals, price %s (real money)  %s" % [k * StageOffers.EVERY, int(so.was), String(so.price), Progress.reward_text(Dictionary(so.reward))])
	var epic_buy: Array = []
	for p in Deals.POOL:
		if Dictionary(p.give).has("key_e"):
			epic_buy.append("deal " + String(p.id))
	if int(STORE.KEY_CHESTS["e"].crystals) > 0:
		epic_buy.append("Epic Pod for %d crystals" % int(STORE.KEY_CHESTS["e"].crystals))
	for k in range(1, StageData.MAX_STAGE / StageOffers.EVERY + 1):
		if Dictionary(StageOffers.offer(k * StageOffers.EVERY).reward).has("key_e"):
			epic_buy.append("stage offers")
			break
	for t in range(1, Season.TIERS + 1):
		if Season.reward(t, true).has("key_e"):
			epic_buy.append("Season premium")
			break
	for sg in Spin.SEGMENTS:
		if Dictionary(sg.reward).has("key_e"):
			epic_buy.append("paid spins")
	print("   an Epic Keycard / Epic Pod for crystals: %s" % ("NOWHERE (earned only)" if epic_buy.is_empty() else ", ".join(epic_buy)))
	for p in STORE.PACKS:
		var nm := String(p[0])
		if nm.begins_with("Crystals x"):
			var n := int(nm.get_slice("x", 1))
			var usd := float(String(p[2]).trim_prefix("$"))
			print("   %-16s %5.1f crystals a dollar%s" % [nm, float(n) / usd, "  (labelled best value)" if String(p[1]).begins_with("best") else ""])

func _season_prem_crystals() -> int:
	var n := 0
	for t in range(1, Season.TIERS + 1):
		n += int(Season.reward(t, true).get("crystals", 0))
	return n

# ------------------------------------------------------------------ D: materials, needs against sources
func _section_materials() -> void:
	print("\n==== D. EVERY PART AND MATERIAL: where it comes from (a need with no source is a soft lock)")
	var weak := {}
	for f in Heroes.FAMILIES:
		weak[Materials.essence_of(String(f.weak))] = true
	for k in Parts.all_order():
		var src: Array = []
		var first_n := 0
		var first_e := 0
		var rate_n := 0.0
		for s in range(1, StageData.MAX_STAGE + 1):
			var dn := _mc_drop(s, false, 120)
			if float(dn.get(k, 0.0)) > 0.0 and first_n == 0:
				first_n = s
				rate_n = float(dn[k])
			if first_e == 0 and float(_mc_drop(s, true, 60).get(k, 0.0)) > 0.0:
				first_e = s
		if Parts.KINDS.has(k):
			src.append("bugs and stage clears (see table A)")
		if first_n > 0:
			src.append("stage wins from stage %d (%.2f a win there)" % [first_n, rate_n])
		if first_e > 0:
			src.append("Elite wins from stage %d" % first_e)
		for s in range(1, StageData.MAX_STAGE + 1):
			if float(Patrol.per_wave(s).get(k, 0.0)) > 0.0:
				src.append("Patrol from stage %d (%.2f an hour at full speed)" % [s, float(Patrol.per_wave(s)[k]) * Patrol.WAVES_PER_HOUR])
				break
		for rc in Materials.RECIPES:
			if Materials.makes(rc, String(k).trim_prefix("ess_")).has(k):
				src.append("CRAFT: %s + %d coins" % [_short(rc.needs), int(rc.coins)])
		for src_k in Parts.MERGE:
			if String(Parts.MERGE[src_k]) == k:
				src.append("MERGE: %d %s" % [Parts.MERGE_COST, String(src_k)])
		for s in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
			if Bounties.reward(s).has(k):
				src.append("bounties from stage %d" % s)
				break
		if String(k).begins_with("ess_"):
			var el := String(k).trim_prefix("ess_")
			src.append("the %s trial ladder: 2 a step, 5 steps, once, needs a %s hero (%s)" % [Heroes.element_name(el), Heroes.element_name(el), Promotion.etrial_hero(el)])
			if weak.has(k):
				src.append("chests / Store / Monthly Pack 'essence' while a planet weak to it is selected")
			else:
				src.append("NOT in any chest, pack or Store essence (those follow the selected planet's weakness, and no planet is weak to %s)" % Heroes.element_name(el))
		var who: Array = []
		for id in Heroes.ORDER:
			if Materials.essence_of(Heroes.element_of(id)) == k:
				who.append("%s's steps" % String(Heroes.ROSTER[id].name))
		for id in DroneData.BODIES:
			if Materials.essence_of(DroneData.body_element(id)) == k:
				who.append("the %s drone's steps" % String(DroneData.BODIES[id].name))
		var tn := 0
		for n in range(1, Talents.SIZE + 1):
			tn += int(Talents.cost(n).mats.get(k, 0))
		if tn > 0:
			who.append("talent map (%d in all)" % tn)
		if Materials.weapon_need(29, "ion").has(k) or Materials.weapon_need(10, "ion").has(k):
			who.append("weapon levels")
		if Materials.drone_need(19).has(k) or Materials.drone_need(5).has(k):
			who.append("drone levels")
		if Base.level_parts(9).has(k):
			who.append("base levels")
		if Heroes.level_parts(20).has(k) or Heroes.level_parts(70).has(k):
			who.append("hero levels")
		print("   %-14s needed by: %s\n                  sources: %s" % [Parts.kind(k).name, ", ".join(who) if not who.is_empty() else "(chest keys)" if String(k).begins_with("key") else "NOTHING", "; ".join(src) if not src.is_empty() else "NONE"])
	print("   hero shards: boss stages (2 on a 5th, 3 on a 10th) and every Elite win (+1) pay shards of the hero that PLANET is weak to:")
	var per := {}
	for a in StageData.AREAS.size():
		var hid := Heroes.hero_for_planet(a * 10 + 1)
		per[hid] = Array(per.get(hid, [])) + [String(StageData.AREAS[a].name)]
	for id in Heroes.ORDER:
		var ct := 0
		for kk in Contracts.KINDS:
			for x in Contracts.KINDS[kk].shards:
				ct += int(x)
		var tt := 0
		for x in Promotion.ETRIAL_SHARDS:
			tt += int(x)
		print("      %-10s planets: %-28s | contracts %d + his trial ladder %d, once | needs %d to the top step" % [String(Heroes.ROSTER[id].name), ", ".join(per.get(id, ["NONE"])), ct, tt, _shards_to_top(id)])
	var deal_sh := 0
	for p in Deals.POOL:
		if String(p.id) == "shards":
			deal_sh = int(p.cost)
	print("      for the hero on duty: event store %d a week, daily deal 12 for %d crystals (some days), stage offers, Season premium; boss and Elite wins on the planets weak to his element (repeatable)" % [10 * 3, deal_sh])

static func _shards_to_top(id: String) -> int:
	var n := 0
	for star in range(Heroes.arrive_star(id) + 1, Gates.MAX_STAR + 1):
		n += int(Gates.need("hero", star, "ion").shards)
	return n

# ------------------------------------------------------------------ E: the test players
func _out() -> void:
	Progress.write(sv)

func _shift(seconds: float) -> void:   # time passes: every time stamp in the save moves back
	if seconds <= 0.0:
		return
	if sv.has("energy_t"):
		sv["energy_t"] = float(sv.energy_t) - seconds
	if sv.get("patrol") is Dictionary and sv.patrol.has("since"):
		sv.patrol["since"] = float(sv.patrol.since) - seconds
	if sv.get("store_free") is Dictionary:
		for k in sv.store_free:
			sv.store_free[k] = int(sv.store_free[k]) - int(seconds)
	if sv.get("research") is Dictionary and sv.research.has("done_at"):
		sv.research["done_at"] = int(sv.research.done_at) - int(seconds)
	if sv.get("research_tree") is Dictionary and sv.research_tree.has("done_at"):
		sv.research_tree["done_at"] = int(sv.research_tree.done_at) - int(seconds)
		sv.research_tree["hw"] = int(sv.research_tree.get("hw", 0)) - int(seconds)

func _new_day() -> void:   # midnight: every day-numbered counter in the save moves back one day
	for key in ["spin", "deals", "patrol", "forge_daily"]:
		if sv.get(key) is Dictionary and sv[key].has("day"):
			sv[key]["day"] = int(sv[key].day) - 1
	if sv.get("attend") is Dictionary:
		sv.attend["last"] = int(sv.attend.get("last", -1)) - 1
	if sv.has("daily_day"):
		sv["daily_day"] = int(sv.daily_day) - 1
	if day_n % 7 == 1 and day_n > 1:
		for key in ["event", "event_shop"]:
			if sv.get(key) is Dictionary:
				sv[key]["week"] = int(sv[key].get("week", 0)) - 1
	if day_n % 30 == 1 and day_n > 1 and sv.get("season") is Dictionary:
		sv.season["n"] = int(sv.season.get("n", 0)) - 1

func _bump(key: String, n: int = 1) -> void:
	var s: Dictionary = sv.get("stats", {})
	s[key] = float(s.get(key, 0.0)) + n
	sv["stats"] = s

func _add_frac(k: String, v: float) -> void:
	frac[k] = float(frac.get(k, 0.0)) + v
	var whole := int(floor(float(frac[k])))
	if whole > 0:
		frac[k] = float(frac[k]) - whole
		Parts.add(sv, k, whole)

func _grant(tag: String, reward: Dictionary) -> void:
	_got_crystals[tag] = int(_got_crystals.get(tag, 0)) + int(reward.get("crystals", 0))
	Progress.grant(sv, reward)

func _hid() -> String:
	return Heroes.selected(Heroes.read(sv))

func _wkey() -> String:
	var hid := _hid()
	return Arsenal.key(hid, Arsenal.equipped(Arsenal.read(sv), hid))

# THE KIT NUMBER: the hero's damage as the game works it out (level, step, weapon level, talents,
# rank) with the Armory, the Ammunition research and the weapon's mastery on top
# ECON_BARE=1 (REVIEW-economy-3.md, a bound): judge every stage by the BARE kit (hero, weapon, buildings), as if the
# Star Chart, the Lab and mastery were worth nothing in a fight; balance_sim's kits never hold them
var _judge_bare := OS.get_environment("ECON_BARE") == "1"
func _kit() -> float:
	return _bare_now() if _judge_bare else _kit_full()

func _kit_full() -> float:
	var st := Heroes.stats(sv)
	return float(st.damage) * (1.0 + float(Base.stats(sv).damage)) * (1.0 + float(Research.bonus(sv).damage)) * (1.0 + float(Mastery.bonus(sv, _wkey()).atk))

func _base_txt() -> String:
	var b := Base.read(sv)
	var bl: Array = []
	for i in Base.SLOTS:
		if String(b.slots[i]) != "":
			bl.append(str(Base.level(b, String(b.slots[i]))))
	return "/".join(bl)

func _base_avg() -> float:
	var b := Base.read(sv)
	var n := 0
	var t := 0.0
	for i in Base.SLOTS:
		if Base.slot_open(i, int(sv.get("stage_unlocked", 1))):
			n += 1
			t += Base.level(b, String(b.slots[i])) if String(b.slots[i]) != "" else 0.0
	return t / maxf(n, 1.0)

# c0base (2026-12-08, COMBAT-BASELINE.md). ECON_KITLOG=1 prints one KITAT line the first time each stage is tried:
# what the test player owns right then (tools/balance_sim.gd's TODAY table, SIM_KIT=auto, is copied from these lines).
# ECON_RUSH=1 = he is never held back by his kit number: he tries (and is counted as winning) every next stage the
# moment time and Fuel allow, so his kit is the WEAKEST today's economy can leave a player with at each stage.
var _rush := OS.get_environment("ECON_RUSH") == "1"
var _kitlog := OS.get_environment("ECON_KITLOG") == "1"
var _kit_seen := {}
func _kit_log(stage: int, fights_so_far: int) -> void:
	if not _kitlog or _kit_seen.has(stage):
		return
	_kit_seen[stage] = true
	var hs := Heroes.read(sv)
	var ar := Arsenal.read(sv)
	var bb := Base.read(sv)
	var lv: Array = []
	for i in Base.SLOTS:
		lv.append(("%s:%d" % [String(bb.slots[i]), Base.level(bb, String(bb.slots[i]))]) if String(bb.slots[i]) != "" else "-")
	var dr := DroneData.read(sv)
	var rs := Research.read(sv)
	print("KITAT %d | day %d fight %d | hero %d star %d | weapon %d | base %s | drone %d dstar %d | research %d levels %d nodes | talents %d | chips %d | pilot %d | coins %d | kit %.2f bare %.2f | RAW %s" % [stage, day_n, fights_so_far,
		Heroes.level(hs, _hid()), Heroes.tier(hs, _hid()), Arsenal.level(ar, _hid(), Arsenal.equipped(ar, _hid())), " ".join(lv), int(dr.level), DroneData.star(dr),
		Research.levels_done_all(rs), (rs.done as Array).size(), Talents.count(sv), Array(Chips.read(sv).owned).size(), Turrets.pilot_level(int(sv.get("pilot_xp", 0))), int(sv.get("coins", 0)), _kit_full(), _bare_now(),
		JSON.stringify({"drone": sv.get("drone", {}), "research_tree": sv.get("research_tree", {}), "talents": sv.get("talents", 0), "chips": sv.get("chips", {}), "mastery": sv.get("mastery", {})})])
	var rt: Dictionary = sv.get("research_tree", {}) if sv.get("research_tree") is Dictionary else {}
	var ms: Dictionary = Mastery.read(sv, _wkey())
	var levels := {}
	var slots: Array = []
	for i in Base.SLOTS:
		slots.append(String(bb.slots[i]))
		if String(bb.slots[i]) != "":
			levels[String(bb.slots[i])] = Base.level(bb, String(bb.slots[i]))
	_kit_rows[str(stage)] = {"day": day_n, "fight": fights_so_far, "hl": Heroes.level(hs, _hid()), "star": Heroes.tier(hs, _hid()), "wl": Arsenal.level(ar, _hid(), Arsenal.equipped(ar, _hid())),
		"base": {"slots": slots, "levels": levels}, "drone": {"level": int(dr.level), "star": DroneData.star(dr)},
		"research_tree": {"done": rt.get("done", []), "lv": rt.get("lv", {})}, "talents": Talents.count(sv), "talent_tracks": sv.get("talent_tracks", {}),
		"mastery": {"level": int(ms.get("level", 0)), "kills": int(ms.get("kills", 0))}, "pilot_xp": int(sv.get("pilot_xp", 0)), "kit": snappedf(_kit_full(), 0.01), "kit_bare": snappedf(_bare_now(), 0.01)}

# ECON_KITFILE=res://tools/kits_today.json: the KITAT rows of every test player of this run are written into that file
# under the player's id ("regular", "light"; with ECON_RUSH=1 "regular_rush" ...); players already in the file stay.
var _kit_rows := {}
func _kit_file(player: String) -> void:
	var path := OS.get_environment("ECON_KITFILE")
	if path == "" or _kit_rows.is_empty():
		return
	var all := {}
	if FileAccess.file_exists(path):
		var old = JSON.parse_string(FileAccess.get_file_as_string(path))
		if old is Dictionary:
			all = old
	var players: Dictionary = all.get("players", {}) if all.get("players") is Dictionary else {}
	players[player + ("_rush" if _rush else "")] = _kit_rows.duplicate(true)
	all["players"] = players
	all["build"] = BuildInfo.BUILD
	all["made"] = Time.get_date_string_from_system()
	all["by"] = "tools/dev/economy_check.gd ECON_KITLOG=1 ECON_KITFILE=... (see COMBAT-BASELINE.md)"
	_kit_write(path, all)
	print("KITFILE %s: player %s, %d stages" % [path, player + ("_rush" if _rush else ""), _kit_rows.size()])

# the kit file as text: ONE LINE A STAGE (players and stages in order), so a change shows up as a few changed lines
func _kit_write(path: String, all: Dictionary) -> void:
	var players: Dictionary = all.get("players", {})
	var names: Array = players.keys()
	names.sort()
	var out := "{\n\"build\": %s,\n\"by\": %s,\n\"made\": %s,\n\"players\": {\n" % [JSON.stringify(all.get("build", "")), JSON.stringify(all.get("by", "")), JSON.stringify(all.get("made", ""))]
	for pi in names.size():
		var rows: Dictionary = players[names[pi]]
		var nums: Array = []
		for k in rows:
			nums.append(int(k))
		nums.sort()
		out += "\"%s\": {\n" % String(names[pi])
		for si in nums.size():
			out += "\"%d\": %s%s\n" % [int(nums[si]), JSON.stringify(rows[str(nums[si])]), "," if si < nums.size() - 1 else ""]
		out += "}%s\n" % ("," if pi < names.size() - 1 else "")
	out += "}\n}\n"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(out)
	f.close()

func _can_win(stage: int, k: float = 1.0) -> bool:
	return _kit() >= _need(stage) * k and _base_avg() >= _lin(B_REQ, stage) - 0.01

func _kills_by(stage: int, kills: float) -> Dictionary:
	var by := {}
	var total := 0.0
	for wave in StageData.waves(stage):
		for spec in wave:
			by[spec[0]] = float(by.get(spec[0], 0.0)) + float(spec[1])
			total += float(spec[1])
	for k in by:
		by[k] = roundf(float(by[k]) / maxf(total, 1.0) * kills)
	return by

# the bookkeeping every fight does (battle _end_run): mastery, contracts, season, the lifetime stats
func _after(stage: int, m: Dictionary, share: float, coins: int, special: bool, counts_boss: bool) -> void:
	var kills := float(m.kills) * share
	Mastery.add_kills(sv, _wkey(), int(kills))
	if Contracts.open(sv):
		Contracts.add(sv, _hid(), true, int(kills), int(float(m.s) / Heroes.ABILITY_CD) if int(sv.get("stage_unlocked", 1)) > 2 else 0)
	if Season.open(sv):
		Season.add_xp(sv, Season.XP_WIN + (Season.XP_SPECIAL if special else 0))
	_out()
	Progress.record_run({"kills": int(kills), "kills_by_type": _kills_by(stage, kills), "won": true, "stage": stage, "boss": StageData.boss_kind(stage) if counts_boss else "",
		"perfect": counts_boss and (stage <= 9 or _kit() >= 2.0 * _need(stage)), "gems": int(kills * 0.9), "cards": int(m.picks), "seconds": float(m.s), "coins": coins})
	sv = Progress.read()

func _coin_k() -> float:
	return float(Heroes.stats(sv).coins) * (1.0 + float(Base.stats(sv).coins)) * (1.0 + float(Research.bonus(sv).coins))

func _win_stage(stage: int) -> float:
	var first := stage >= int(sv.get("stage_unlocked", 1))
	var m := _meas(stage)
	var coins := int(_pay(stage, float(m.coins)) * _coin_k())
	sv["coins"] = int(sv.get("coins", 0)) + coins
	for k in ["alloy", "cell", "core"]:
		_add_frac(k, float(m[k]))
	var drop := Materials.stage_drop(stage, false, rng, first, Heroes.element_of(_hid()))
	for k in drop:
		Materials.add(sv, String(k), int(drop[k]))
	if StageData.boss_kind(stage) != "":
		var h := Heroes.read(sv)
		Heroes.add_shards(h, Heroes.hero_for_planet(stage), 3 if StageData.boss_kind(stage) == "boss" else 2)
		sv["hero"] = Heroes.write(h)
	sv["pilot_xp"] = int(sv.get("pilot_xp", 0)) + int(m.xp) - (0 if first else Turrets.first_clear_bonus(stage))
	var perfect := stage <= 9 or _kit() >= 2.0 * _need(stage)
	var stars: Dictionary = sv.get("stars", {})
	stars[str(stage)] = maxi(int(stars.get(str(stage), 0)), 3 if perfect else 2)
	sv["stars"] = stars
	if first:
		# THE BOSS TROPHY (battle.gd boss_trophy_reward): the first clear of 10, 20 ... 60 pays it once, on top
		# (missing from this script before 2026-12-02, REVIEW-economy-3.md: 340 crystals, 6 Epic Keycards, 6,000 coins)
		var trophy: Dictionary = _BT.call("boss_trophy_reward", stage)
		if not trophy.is_empty():
			_grant("boss trophies", trophy)
		sv["stage_unlocked"] = stage + 1
		sv["selected_stage"] = mini(stage + 1, StageData.MAX_STAGE)
		if stage == 30 or stage == 60 or stage == 10 or stage == 20:
			notes.append("day %d: stage %d cleared" % [day_n, stage])
	_after(stage, m, 1.0, coins, false, true)
	# THE LOST TRIES (REVIEW-economy-3 round 2): a first clear is tried with about the kit the stage is tuned for,
	# which wins only a share w of its fights. Each won first clear therefore also costs (1/w - 1) lost tries, at
	# their measured length and their power, and they pay nothing (the game pays a little: the careful side).
	# Replays are of a stage already beaten with a kit that has grown since: counted as won. ECON_LOSS=0 = never lost.
	if first and OS.get_environment("ECON_LOSS") != "0":
		var lost := 1.0 / clampf(float(m.w), 0.25, 1.0) - 1.0
		if lost > 0.0:
			_lost_e += lost * float(Energy.cost(false, stage))
			var whole := int(floor(_lost_e))
			if whole > 0 and Energy.try_spend(sv, whole):
				_lost_e -= float(whole)
			_lost_s += lost * float(m.s_lost)
			return float(m.s) + lost * float(m.s_lost)
	return float(m.s)

# a fight in a special mode on `stage`: the bugs' coins only (no salvage, no drops), fewer bugs (no crowd)
func _win_special(stage: int, seconds: float) -> float:
	var m := _meas(stage)
	var coins := int(float(m.coins) * 0.6 * _coin_pay(stage) * _coin_k())
	sv["coins"] = int(sv.get("coins", 0)) + coins
	_add_frac("alloy", float(m.alloy) * 0.5)
	sv["pilot_xp"] = int(sv.get("pilot_xp", 0)) + int((float(m.xp) - Turrets.first_clear_bonus(stage)) * 0.6)
	m["s"] = seconds if seconds > 0.0 else float(m.s)
	_after(stage, m, 0.6, coins, true, false)
	return float(m.s)

func _obtain(k: String, n: int) -> bool:   # make sure the save holds n of k: merge and craft with the game's own functions
	if _nocraft:
		return int(Parts.read(sv).get(k, 0)) >= n
	var guard := 0
	while int(Parts.read(sv).get(k, 0)) < n and guard < 400:
		guard += 1
		var made := false
		for src in Parts.MERGE:
			if String(Parts.MERGE[src]) == k and _obtain(String(src), Parts.MERGE_COST) and Parts.merge(sv, String(src), 1) > 0:
				_bump("merges")
				made = true
		if not made:
			for rc in Materials.RECIPES:
				var el := k.trim_prefix("ess_")
				if not Materials.makes(rc, el).has(k) or int(sv.get("coins", 0)) < int(rc.coins):
					continue
				var ok := true
				var keys: Array = Dictionary(rc.needs).keys()
				keys.sort_custom(func(x, y): return _rank(String(x)) > _rank(String(y)))
				for nk in keys:
					if not _obtain(String(nk), int(rc.needs[nk])):
						ok = false
						break
				if ok and Materials.craft(sv, rc, el) == "":
					_spent["crafting"] = int(_spent.get("crafting", 0)) + int(rc.coins)
					_bump("merges")
					made = true
					break
		if not made:
			return false
	return int(Parts.read(sv).get(k, 0)) >= n

static func _rank(k: String) -> int:
	return 3 if Materials.is_material(k) else Parts.ORDER.find(k)

func _obtain_all(need: Dictionary) -> bool:
	var keys: Array = need.keys()
	keys.sort_custom(func(x, y): return _rank(String(x)) > _rank(String(y)))
	for k in keys:
		if not _obtain(String(k), int(need[k])):
			return false
	return true

func _pay_note(tag: String, coins: int) -> void:
	if tag != "crafting":
		_band_buys[_band()] = int(_band_buys.get(_band(), 0)) + 1
	_spent[tag] = int(_spent.get(tag, 0)) + coins

# THE SENSIBLE PLAYER (what the Home goal line and the upgrade buttons push): an Ascend the moment
# it can be paid, a new building when a slot is free, otherwise always the cheapest next step
func _spend() -> void:
	var guard := 0
	while guard < 500:
		guard += 1
		var h := Heroes.read(sv)
		var hid := Heroes.selected(h)
		var el := Heroes.element_of(hid)
		var coins := int(sv.get("coins", 0))
		var reserve := 0   # coins he is SAVING for the Ascend (2026-11-30: cheapest-first alone never saved up for it)
		if Heroes.level(h, hid) >= Heroes.level_cap(h, hid) and Heroes.tier(h, hid) < Gates.MAX_STAR:
			var nd := Heroes.star_need(h, hid)
			if Gates.door_open(sv, Heroes.tier(h, hid) + 1) and Heroes.shards(h, hid) >= int(nd.shards):
				reserve = int(nd.coins) + 1000 * int(nd.mats.get(Materials.essence_of(el), 0))   # and for crafting its essences
				if _base_avg() < _lin(B_REQ, int(sv.get("stage_unlocked", 1))) - 0.01:
					reserve = 0   # (the base is what stops him: that comes first)
			if Gates.door_open(sv, Heroes.tier(h, hid) + 1) and coins >= int(nd.coins):
				if Heroes.shards(h, hid) < int(nd.shards) and Events.open(sv) and Events.shop_why_not(sv, "shards") == "":
					Events.shop_buy(sv, "shards")
					continue
				if Heroes.shards(h, hid) >= int(nd.shards):
					_obtain_all(nd.mats)
				h = Heroes.read(sv)
				if Heroes.can_evolve(h, hid, sv) and Heroes.evolve(h, hid, sv):
					sv["hero"] = Heroes.write(h)
					_pay_note("ascend", int(nd.coins))
					notes.append("day %d: %s is %s (stage %d)" % [day_n, String(Heroes.ROSTER[hid].name), Gates.step_name(Heroes.tier(h, hid)), int(sv.get("stage_unlocked", 1)) - 1])
					continue
		var b := Base.read(sv)
		var built := false
		for i in Base.SLOTS:
			if not Base.slot_open(i, int(sv.get("stage_unlocked", 1))) or String(b.slots[i]) != "":
				continue
			for id in BASE_WANT:
				if Base.owned(b, id) or not Base.can_build(sv, id):
					continue
				var bprice := Base.cost_of(sv, id)   # (this save's own price, read before the build: the first minutes, 10 Dec)
				if Base.build(sv, b, id) == "":
					Base.place(b, i, id)
					sv["base"] = Base.write(b)
					_pay_note("base", bprice)
					_bump("turret_upgrades")
					built = true
				break
			break
		if built:
			continue
		var opts: Array = []
		if Heroes.level(h, hid) < Heroes.level_cap(h, hid):
			opts.append({"c": Heroes.level_cost(Heroes.level(h, hid)), "k": "hero"})
		var a := Arsenal.read(sv)
		var cls := Arsenal.equipped(a, hid)
		var wl := Arsenal.level(a, hid, cls)
		if wl < mini(Arsenal.cap(sv, hid), GearData.MAX_LEVEL):
			opts.append({"c": GearData.upgrade_cost(wl), "k": "weapon"})
		for i in Base.SLOTS:
			var id := String(b.slots[i])
			if id != "" and Base.level(b, id) < Base.MAX_LEVEL:
				opts.append({"c": Base.level_cost(Base.level(b, id)), "k": "blevel", "id": id})
		# (review, 9 Dec: the Star Chart only from its stage, Unlocks "talents"; the model used to buy its first star at about stage 7)
		if Unlocks.open(sv, "talents") and Talents.next(sv) <= Talents.SIZE and Turrets.pilot_level(int(sv.get("pilot_xp", 0))) >= Talents.door(Talents.next(sv)):
			opts.append({"c": int(Talents.cost(Talents.next(sv)).coins), "k": "talent"})
		if Research.idle(sv):
			var rr := Research.read(sv)
			for id in ResearchTree.ORDER:   # (the Research Tree: every open node is an option, at its NEXT LEVEL's price)
				if Research.state(rr, String(id)) == "open":
					opts.append({"c": Research.next_cost(rr, String(id)), "k": "research", "id": String(id)})
		var ms := Mastery.next_step(sv, _wkey())
		if not ms.is_empty() and Mastery.kills(sv, _wkey()) >= int(ms.kills):
			opts.append({"c": int(ms.cost), "k": "mastery"})
		# the coin sinks that do not move the kit number: chips (bought once) and the drone
		var have_chips: Array = Chips.read(sv).owned
		for cid in Chips.ORDER:
			if not have_chips.has(cid) and int(sv.get("stage_unlocked", 1)) > int(Chips.RARITY[Chips.rarity_of(String(cid))].stage):
				opts.append({"c": Chips.cost(String(cid)), "k": "chip", "id": String(cid)})
		var dr := DroneData.read(sv)
		var drone_open := DroneData.open(sv)   # (review, 9 Dec: by STAGE as in the game, Unlocks "drone"; it was the old pilot-level gate, a stage early)
		if drone_open and int(dr.level) < mini(DroneData.level_cap(dr), DroneData.MAX_LEVEL):
			opts.append({"c": DroneData.upgrade_cost(int(dr.level)), "k": "drone"})
		elif drone_open and DroneData.star(dr) < Gates.MAX_STAR and Gates.door_open(sv, DroneData.star(dr) + 1) and Heroes.level(h, hid) < Heroes.level_cap(h, hid):
			opts.append({"c": int(DroneData.star_need(dr).coins), "k": "dstep"})   # (not while the hero waits at his cap: his step comes first)
		# the Forge's shard recipe (2026-12-01): when his next step waits on shards, spare Alloy and Cells become shards
		var srec: Dictionary = Materials.recipe(Materials.SHARDS)
		if not srec.is_empty() and not _nocraft and Heroes.level(h, hid) >= Heroes.level_cap(h, hid) and Heroes.tier(h, hid) < Gates.MAX_STAR \
				and Heroes.shards(h, hid) < int(Heroes.star_need(h, hid).shards) and Parts.has_all(Parts.read(sv), srec.needs):
			opts.append({"c": int(srec.coins), "k": "shards"})
		_opts_left = opts.size()
		# THREE WAYS TO SPEND (2026-12-01): "cheap" = the average player, always the cheapest next step, saving up
		# for an Ascend; "smart" = what makes him strongest for the coin (tried on a copy of the save), saving while
		# the next stage is out of reach; "careless" = whatever he can afford, in no order, never saving
		if _policy == "careless":
			reserve = 0
			opts.shuffle()
		else:
			opts.sort_custom(func(x, y): return int(x.c) < int(y.c))
		var bought := false
		if _policy == "smart":
			var next_s := int(sv.get("stage_unlocked", 1))
			var base_short := _base_avg() < _lin(B_REQ, next_s) - 0.01
			var best := {}
			var best_score := 0.0
			var kit_waiting := false
			for o in opts:
				if not ["hero", "weapon", "blevel", "talent", "mastery"].has(String(o.k)):
					continue
				if coins - reserve < int(o.c):
					if ["hero", "weapon"].has(String(o.k)):
						kit_waiting = true
					continue
				var keep: Dictionary = sv.duplicate(true)
				var k0 := _kit()
				var gain := 0.0
				if _buy(o):
					gain = (_kit() - k0) / k0
					if base_short and String(o.k) == "blevel":
						gain += 1.0
				sv = keep
				if gain / maxf(float(o.c), 1.0) > best_score:
					best_score = gain / maxf(float(o.c), 1.0)
					best = o
			if not best.is_empty():
				if _buy(best):
					_pay_note(String(best.k), int(best.c))
					continue
			if (kit_waiting or reserve > 0) and not _can_win(next_s):
				break   # he saves for what makes him stronger
		for o in opts:
			if coins - reserve < int(o.c):
				if _policy == "careless":
					continue
				break
			if _buy(o):
				bought = true
				_pay_note(String(o.k), int(o.c))
				break
		if not bought:
			break

# buy one thing on the save with the game's own functions: {k: hero | weapon | blevel | talent | research | mastery | chip | drone | dstep, c: coins, id}
func _buy(o: Dictionary) -> bool:
	var h := Heroes.read(sv)
	var hid := Heroes.selected(h)
	var el := Heroes.element_of(hid)
	var b := Base.read(sv)
	var dr := DroneData.read(sv)
	match String(o.k):
		"hero":
			# (2026-12-04 FIX, MEASURE-2026-12-04.md: since the hero part line, a hero level asks for Suit Patches / Servo
			# Joints / Hero Cores. The test player only spent what drops had given him, never crafted the Hero Core that
			# Lv.45+ asks for, and stood at Lv.45 from about day 80 to day 180. He now crafts what a level needs, as the
			# weapon and the drone already did.)
			if _obtain_all(Heroes.level_parts(Heroes.level(h, hid))) and Heroes.level_up(sv, h, hid):
				sv["hero"] = Heroes.write(h)
				_bump("upgrades")
				return true
		"weapon":
			var a := Arsenal.read(sv)
			var cls := Arsenal.equipped(a, hid)
			var wl := Arsenal.level(a, hid, cls)
			var need := Materials.weapon_need(wl, el)
			if _obtain_all(need) and Parts.pay(sv, int(o.c), need, false) == "":
				a = Arsenal.read(sv)
				a[hid].levels[cls] = wl + 1
				Arsenal.write(sv, a)
				_bump("upgrades")
				return true
		"blevel":
			if _obtain_all(Base.level_parts(Base.level(b, String(o.id)))) and Base.level_up(sv, b, String(o.id)) == "":
				sv["base"] = Base.write(b)
				_bump("turret_upgrades")
				return true
		"talent":
			return _obtain_all(Talents.cost(Talents.next(sv)).mats) and Talents.buy(sv) == ""
		"research":
			return Research.start(sv, String(o.id)) == ""
		"mastery":
			return Mastery.buy(sv, _wkey())
		"chip":
			return Chips.buy(sv, String(o.id))
		"shards":
			return Materials.craft(sv, Materials.recipe(Materials.SHARDS)) == ""
		"drone":
			var dneed := Materials.drone_need(int(dr.level))
			if _obtain_all(dneed) and Parts.pay(sv, int(o.c), dneed, false) == "":
				dr.level = int(dr.level) + 1
				sv["drone"] = dr
				_bump("upgrades")
				return true
		"dstep":
			if _obtain_all(DroneData.star_need(dr).mats) and DroneData.star_up(sv, dr) == "":
				sv["drone"] = dr
				return true
	return false

func _free_things(away_s: float) -> void:
	if _bare:
		_claims()
		return
	var gift := Welcome.gift_for(int(away_s)) if int(sv.get("stage_unlocked", 1)) > 3 else {}
	if not gift.is_empty():
		_grant("welcome back", gift)
	var att := Progress.claim_attend(sv)
	_got_crystals["attendance"] = int(_got_crystals.get("attendance", 0)) + int(att.get("crystals", 0))
	for t in ["u", "e"]:
		if STORE.free_left_s(sv, "chest_" + t, STORE.DAY_S) == 0:
			var r: Dictionary = STORE.chest_open_in(sv, t, "free", rng)
			_got_crystals["chests"] = int(_got_crystals.get("chests", 0)) + int(r.get("crystals", 0))
	for p in STORE.PACKS_FREE:
		if STORE.free_left_s(sv, "pack_" + String(p.id), int(p.every)) == 0:
			var c0 := int(sv.get("crystals", 0))
			STORE.claim_pack_in(sv, p)
			_got_crystals["packs"] = int(_got_crystals.get("packs", 0)) + int(sv.get("crystals", 0)) - c0
	if Spin.free_ready(sv):
		var c1 := int(sv.get("crystals", 0))
		Spin.spin(sv, rng)
		_got_crystals["spin"] = int(_got_crystals.get("spin", 0)) + int(sv.get("crystals", 0)) - c1
	_open_keys()
	if Unlocks.open(sv, "patrol"):
		var p := Patrol.tick(sv)
		if float(p.stored_s) >= Patrol.DOT_S:   # (collecting is free since 2026-12-05; the simulated player buys no fills)
			Patrol.claim(sv)
	if Research.ready(sv):
		Research.collect(sv)
	_claims()

func _open_keys() -> void:
	for t in ["u", "e"]:
		var key := String(STORE.KEY_CHESTS[t].key)
		var guard := 0
		while int(Materials.read(sv).get(key, 0)) > 0 and guard < 200:
			guard += 1
			var r: Dictionary = STORE.chest_open_in(sv, t, "key", rng)
			_got_crystals["chests"] = int(_got_crystals.get("chests", 0)) + int(r.get("crystals", 0))

func _claims() -> void:
	if Research.ready(sv):
		Research.collect(sv)
	if Season.claimable(sv):
		for r in Season.claim_all(sv):
			_got_crystals["season"] = int(_got_crystals.get("season", 0)) + int(Dictionary(r).get("crystals", 0))
	for a in StageData.AREAS.size():
		while Campaign.chest_ready(sv, a):
			_got_crystals["star chests"] = int(_got_crystals.get("star chests", 0)) + int(Campaign.claim(sv, a).get("crystals", 0))
	if Events.open(sv):
		while Events.claimable(sv):
			_got_crystals["event"] = int(_got_crystals.get("event", 0)) + int(Events.claim_next(sv).get("crystals", 0))
		while Events.shop_why_not(sv, "crystals") == "":
			Events.shop_buy(sv, "crystals")
			_got_crystals["event"] = int(_got_crystals.get("event", 0)) + 40
	var hid := _hid()
	var again := true
	while again and Contracts.open(sv):
		again = false
		for c in Contracts.list(sv, hid):
			if c.done:
				Contracts.claim(sv, hid, String(c.kind))
				again = true
	for m in Progress.career(sv):
		if m.done and not m.claimed:
			_out()
			var c0 := int(sv.get("crystals", 0))
			sv = Progress.claim_career(String(m.def.id))
			_got_crystals["career"] = int(_got_crystals.get("career", 0)) + int(sv.get("crystals", 0)) - c0
	for t in Progress.trophies(sv):
		if int(t.claimed) < int(t.reached):
			_out()
			var c1 := int(sv.get("crystals", 0))
			sv = Progress.claim_trophy(String(t.def.id))
			_got_crystals["trophies"] = int(_got_crystals.get("trophies", 0)) + int(sv.get("crystals", 0)) - c1
	if Unlocks.open(sv, "repeat"):
		var guard := 0
		var more := true
		while more and guard < 60:
			guard += 1
			more = false
			for m in Progress.repeat(sv):
				if m.done:
					_out()
					var c2 := int(sv.get("crystals", 0))
					sv = Progress.claim_repeat(String(m.def.id))
					_got_crystals["repeat quests"] = int(_got_crystals.get("repeat quests", 0)) + int(sv.get("crystals", 0)) - c2
					more = true
					break
	_open_keys()

func _waiting() -> String:
	var next := int(sv.get("stage_unlocked", 1))
	if next > StageData.MAX_STAGE:
		return "nothing: the campaign is finished"
	if _can_win(next):
		return "time or power (the next stage is within reach)"
	var h := Heroes.read(sv)
	var hid := Heroes.selected(h)
	var why := ""
	if Heroes.level(h, hid) >= Heroes.level_cap(h, hid):
		why = "ASCEND: " + Heroes.why_not_evolve(h, hid, sv)
	else:
		why = "coins for levels"
	if _base_avg() < _lin(B_REQ, next) - 0.01:
		why += " + base levels"
	return "stage %d needs kit %.2f, has %.2f: %s" % [next, _need(next), _kit(), why]

# the same answer as one word, so the first day of each can be found: what is the brake today?
func _waiting_cat(ran_dry: bool) -> String:
	var next := int(sv.get("stage_unlocked", 1))
	if next > StageData.MAX_STAGE:
		return "nothing (campaign done)"
	if _can_win(next):
		return "POWER" if ran_dry else "play time"
	var h := Heroes.read(sv)
	var hid := Heroes.selected(h)
	if _base_avg() < _lin(B_REQ, next) - 0.01 and _kit() >= _need(next):
		return "BASE levels"
	if Heroes.level(h, hid) < Heroes.level_cap(h, hid):
		return "COINS for hero levels"
	var why := Heroes.why_not_evolve(h, hid, sv)
	if why.begins_with("Pilot"):
		return "PILOT LEVEL door"
	if why.contains("shards"):
		return "SHARDS"
	if why.begins_with("Short of"):
		return "ESSENCE / COILS"
	if why.contains("coins"):
		return "COINS for the Ascend"
	return "other: " + why

func _simulate(pf: Dictionary) -> void:
	var days := int(OS.get_environment("ECON_DAYS")) if OS.get_environment("ECON_DAYS") != "" else 30
	var max_days := int(OS.get_environment("ECON_MAX")) if OS.get_environment("ECON_MAX") != "" else 240
	var now := Time.get_unix_time_from_system()
	sv = {"coins": 0, "crystals": 0, "stage_unlocked": 1, "selected_stage": 1, "pilot_xp": 0, "energy": Energy.MAX, "energy_t": now, "seen_new": []}
	frac = {}
	notes = []
	_spent = {}
	_band_buys = {}
	_band_fights = {}
	_got_crystals = {}
	_lost_e = 0.0
	_lost_s = 0.0
	_kit_seen = {}
	_kit_rows = {}
	_bare = bool(pf.get("bare", false))
	_nocraft = bool(pf.get("nocraft", false))
	_policy = String(pf.get("policy", "cheap"))
	_skill = float(pf.get("skill", 1.0))
	var dq := RandomNumberGenerator.new()
	var fights_total := 0
	var dry_first := -1
	var first_session_dry := false
	var stage30 := -1
	var stage60 := -1
	var reach := {}
	var first_wait := {}
	var wait_days := {}
	var idle_100k := -1
	var sold_out := -1
	_opts_left = 1
	print("\n==== E. TEST PLAYER  %s" % String(pf.name))
	print("day | stage hero                 wpn  base levels        pilot |   coins crystals | fights power left | crystals in today | waiting on")
	day_n = 0
	while day_n < max_days:
		day_n += 1
		if day_n > 1:
			_new_day()
		# today's five daily quests: the game's own pick (five out of the pool, without repeats), rolled per test day
		dq.seed = day_n * 7919
		var pool: Array = Progress.DAILY_POOL.duplicate()
		var five: Array = []
		while five.size() < Progress.DAILY_COUNT and not pool.is_empty():
			five.append(pool.pop_at(dq.randi() % pool.size()))
		var base_stat := {}
		for m in Progress.DAILY_POOL:
			base_stat[m.stat] = Progress.stat(sv, String(m.stat))
		var c_day0 := int(sv.get("crystals", 0))
		var fights := 0
		var events_left := int(pf.events)
		var ran_dry := false
		for si in int(pf.sessions):
			var gap := 86400.0 / float(pf.sessions)
			var budget := float(pf.minutes) * 60.0
			var played := 0.0
			_shift(gap if day_n > 1 or si > 0 else 0.0)
			_free_things(gap - float(pf.minutes) * 60.0 if day_n > 1 or si > 0 else 0.0)
			_spend()
			var n_in_session := 0
			while played < budget:
				var next := int(sv.get("stage_unlocked", 1))
				var kind := ""
				var stage := 0
				var k_et := Promotion.etrial_steps(sv, Heroes.element_of(_hid()))
				if not _bare and Promotion.daily_open(sv) and not Promotion.daily_done(sv) and _can_win(Promotion.daily_stage(sv), 1.05):
					kind = "daily"
					stage = Promotion.daily_stage(sv)
				elif not _nocraft and Unlocks.open(sv, "promotion") and k_et < Promotion.ETRIAL_STEPS and _can_win(int(Promotion.ETRIAL_STAGES[k_et]), float(TRIAL_K[k_et])):
					kind = "trial"
					stage = int(Promotion.ETRIAL_STAGES[k_et])
				elif Events.open(sv) and events_left > 0 and n_in_session % 3 == 2 and _can_win(Events.stage(sv), 1.05):
					kind = "event"
					stage = Events.stage(sv)
				elif next <= StageData.MAX_STAGE and (_rush or _can_win(next)):
					kind = "stage"
					stage = next
				else:
					kind = "stage"
					stage = clampi(next - 1, 1, StageData.MAX_STAGE)
				var cost: int = Energy.cost(false, stage) if kind == "stage" else Energy.STAGE_COST
				if cost > 0 and not Energy.try_spend(sv, cost):
					ran_dry = true
					if dry_first < 0:
						dry_first = day_n
						first_session_dry = day_n == 1 and si == 0
					break
				if kind == "stage" and stage == next:
					_kit_log(stage, fights_total + fights)
				var secs := 0.0
				match kind:
					"stage":
						secs = _win_stage(stage)
					"daily":
						secs = _win_special(stage, 0.0)
						if Promotion.daily_won(sv):
							_grant("daily challenge", Promotion.daily_reward(sv))
					"trial":
						secs = _win_special(stage, float(TRIAL_S[k_et]))
						var el := Heroes.element_of(_hid())
						var first := Promotion.etrial_won(sv, el, k_et)
						_grant("trials", Promotion.etrial_reward(k_et, first, el))
						notes.append("day %d: %s trial step %d won (stage %d)" % [day_n, Heroes.element_name(el), k_et + 1, next - 1])
					"event":
						secs = _win_special(stage, 0.0)
						Events.add_points(sv, Events.points_for(true, 1.0, 1.0))
						events_left -= 1
				fights += 1
				_band_fights[_band()] = int(_band_fights.get(_band(), 0)) + 1
				n_in_session += 1
				played += secs + MENU_S
				_shift(secs + MENU_S)
				_spend()
			_claims()
			_spend()
		# the day's quests
		var done := 0
		for m in five:
			if Progress.stat(sv, String(m.stat)) - float(base_stat[m.stat]) >= float(m.goal):
				done += 1
				_grant("daily quests", m.reward)
				Season.add_xp(sv, Season.XP_QUEST)
		if done >= _daily_key_at():
			_grant("daily quests", _daily_key())
		if done == Progress.DAILY_COUNT:
			_grant("daily quests", Progress.DAILY_ALL_BONUS)
		_claims()
		_spend()
		fights_total += fights
		var cleared := int(sv.get("stage_unlocked", 1)) - 1
		if stage30 < 0 and cleared >= 30:
			stage30 = day_n
		if stage60 < 0 and cleared >= 60:
			stage60 = day_n
		for ms_stage in MILESTONES:
			if not reach.has(ms_stage) and cleared >= int(ms_stage):
				reach[ms_stage] = "%d (fight %d, %s kills so far)" % [day_n, fights_total, _n(Progress.stat(sv, "kills"))]
				var hs := Heroes.read(sv)
				var ar := Arsenal.read(sv)
				var payf: float = _pay(int(ms_stage), float(_meas(int(ms_stage)).coins)) * _coin_k()
				var hc: int = Heroes.level_cost(Heroes.level(hs, _hid()))
				var wc: int = GearData.upgrade_cost(Arsenal.level(ar, _hid(), Arsenal.equipped(ar, _hid())))
				var asc: int = int(Heroes.star_need(hs, _hid()).coins) if Heroes.tier(hs, _hid()) < Gates.MAX_STAR else 0
				notes.append("AT STAGE %d (day %d): a won fight pays %s coins (dial %.2f), %s pilot XP; next hero level (Lv.%d) %s coins = %.1f fights; next weapon level %s = %.1f fights; next Ascend (%s) %s coins = %.0f fights; %d crystals so far; KIT hero Lv.%d %s, weapon Lv.%d, base %s, kit number %.2f (bare %.2f: no talents, research or mastery)" % [int(ms_stage), day_n, _n(payf), _coin_pay(int(ms_stage)), _n(float(_meas(int(ms_stage)).xp) - Turrets.first_clear_bonus(int(ms_stage))), Heroes.level(hs, _hid()) + 1, _n(hc), hc / maxf(payf, 1.0), _n(wc), wc / maxf(payf, 1.0), Gates.step_name(Heroes.tier(hs, _hid()) + 1), _n(asc), asc / maxf(payf, 1.0), int(sv.get("crystals", 0)), Heroes.level(hs, _hid()), Gates.step_name(Heroes.tier(hs, _hid())), Arsenal.level(ar, _hid(), Arsenal.equipped(ar, _hid())), _base_txt(), _kit(), _bare_now()])
		# what holds him back today, by kind: the first day of each is the day that system became the brake
		var cat := _waiting_cat(ran_dry)
		if not first_wait.has(cat):
			first_wait[cat] = day_n
		wait_days[cat] = int(wait_days.get(cat, 0)) + 1
		if idle_100k < 0 and int(sv.get("coins", 0)) >= 100000:
			idle_100k = day_n
		if sold_out < 0 and _opts_left == 0:
			sold_out = day_n
		if day_n <= days:
			var h := Heroes.read(sv)
			var hid := Heroes.selected(h)
			var b := Base.read(sv)
			var bl: Array = []
			for i in Base.SLOTS:
				if String(b.slots[i]) != "":
					bl.append(str(Base.level(b, String(b.slots[i]))))
			var a := Arsenal.read(sv)
			print("%3d | %5d %-4s Lv.%-3d %-9s %3d  %-18s %5d | %7s %8d | %6d %10d | %17d | %s%s" % [day_n, cleared, String(Heroes.ROSTER[hid].name), Heroes.level(h, hid), Gates.step_name(Heroes.tier(h, hid)),
				Arsenal.level(a, hid, Arsenal.equipped(a, hid)), "/".join(bl), Turrets.pilot_level(int(sv.get("pilot_xp", 0))), _n(sv.get("coins", 0)), int(sv.get("crystals", 0)), fights, Energy.update(sv),
				int(sv.get("crystals", 0)) - c_day0, _waiting(), "  [5 of 5 quests]" if done == Progress.DAILY_COUNT else ""])
			if day_n == 1:   # DAY ONE by source (REVIEW-economy-3 round 2: the target is 60; "other" = paid without a tag)
				var tagged := 0
				for k in _got_crystals:
					tagged += int(_got_crystals[k])
				print("      DAY ONE crystals %d by source: %s, other %d" % [int(sv.get("crystals", 0)), _short(_got_crystals), int(sv.get("crystals", 0)) - tagged])
			if OS.get_environment("ECON_HOLDS") != "0":   # what he holds at the end of the day (ECON_HOLDS=0 leaves the line out)
				var dr2 := DroneData.read(sv)
				print("      kit %.2f, the next stage needs %.2f | holds: %s | shards %d | drone Lv.%d step %d | chips %d" % [_kit(), _need(mini(int(sv.get("stage_unlocked", 1)), StageData.MAX_STAGE)), _short(Parts.read(sv)), Heroes.shards(h, hid), int(dr2.level), DroneData.star(dr2), Array(Chips.read(sv).owned).size()])
		if stage60 > 0 and day_n >= days:
			break
	var h2 := Heroes.read(sv)
	print("-- AFTER %d DAYS (%d fights): stage %d cleared, Rook Lv.%d %s, pilot Lv.%d, %s coins, %d crystals, talents %d, research %d of %d levels (%d nodes done)" % [day_n, fights_total, int(sv.get("stage_unlocked", 1)) - 1,
		Heroes.level(h2, "rook"), Gates.step_name(Heroes.tier(h2, "rook")), Turrets.pilot_level(int(sv.get("pilot_xp", 0))), _n(sv.get("coins", 0)), int(sv.get("crystals", 0)), Talents.count(sv),
		Research.levels_done_all(Research.read(sv)), Research.levels_all(), (Research.read(sv).done as Array).size()])
	print("   stage 30 cleared on day %s; stage 60 on day %s; power first ran out on day %s%s" % [str(stage30) if stage30 > 0 else "- (not in %d days)" % max_days, str(stage60) if stage60 > 0 else "- (not in %d days)" % max_days,
		str(dry_first) if dry_first > 0 else "-", " (in the very first sitting)" if first_session_dry else ""])
	var rl: Array = []
	for ms_stage in MILESTONES:
		rl.append("stage %d on day %s" % [int(ms_stage), str(reach[ms_stage]) if reach.has(ms_stage) else "-"])
	print("   DAYS TO REACH: %s" % ", ".join(rl))
	var wl: Array = []
	for cat in first_wait:
		wl.append("%s from day %d (%d days in all)" % [String(cat), int(first_wait[cat]), int(wait_days[cat])])
	print("   WHAT HELD HIM BACK, first day of each: %s" % "; ".join(wl))
	print("   coins: first day with 100,000 or more left over after buying everything he could: %s; first day with nothing at all left for sale: %s" % [str(idle_100k) if idle_100k > 0 else "-", str(sold_out) if sold_out > 0 else "-"])
	var bl2: Array = []
	for i in BANDS.size():
		if int(_band_fights.get(i, 0)) > 0:
			bl2.append("stages %d-%d: %d fights, %d upgrades = %.1f fights an upgrade" % [int(BANDS[i][0]), int(BANDS[i][1]), int(_band_fights.get(i, 0)), int(_band_buys.get(i, 0)), float(_band_fights.get(i, 0)) / maxf(float(_band_buys.get(i, 0)), 1.0)])
	print("   FIGHTS AN UPGRADE (anything bought with coins), by the stage he stood on: %s" % "; ".join(bl2))
	print("   coins spent on: %s" % _short(_spent))
	print("   crystals came from: %s   (none were spent)" % _short(_got_crystals))
	print("   lost tries (first clears with the kit the stage is tuned for): %.1f hours in all" % (_lost_s / 3600.0))
	print("   PODS OPENED in %d days (every Keycard used): Uncommon %d (%.1f a day), Epic %d (%.1f a week)" % [day_n, STORE.opens_of(sv, "u"), float(STORE.opens_of(sv, "u")) / day_n, STORE.opens_of(sv, "e"), float(STORE.opens_of(sv, "e")) * 7.0 / day_n])
	print("   materials in hand: %s" % _short(Parts.read(sv)))
	print("   shards in hand: %s" % _short(h2.shards))
	for nline in notes:
		print("   " + String(nline))
	_kit_file(String(pf.id))
