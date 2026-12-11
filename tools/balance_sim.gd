extends SceneTree
# Plays real battle stages headless and prints how they went, for balancing.
#
# Run it with a SEPARATE save folder, so your own coins and unlocks are untouched:
# put tools/sim_override.cfg next to project.godot as override.cfg, then
#   godot --headless --path . --script res://tools/balance_sim.gd
# and delete override.cfg afterwards. The script refuses to run on the real save.
#
# Settings (environment variables):
#   SIM_STAGES  "1-10" or "1,2,5"        SIM_RUNS  runs per stage (3)
#   SIM_PILOT   "afk"   = finger never down, MANUAL: he stands still and fires straight up
#               "auto"  = finger never down, AUTO on: the in-game autopilot plays
#               "human" = a player in MANUAL: flies under bugs, dodges, 0.25 s reactions (the others are older bots)
#               "dodge" = a player who mostly lets auto-aim work, drags (firing
#                         straight up) out of the way of shots and divers, and drags
#                         over to gems that are close when it is safe
#               "skilled" = dodges only when a shot will really hit, never chases gems
#                         (the strongest way to play: auto-aim stays on almost all the time)
#               "human"   = "skilled" with a 0.25 s reaction time and about one dodge in three missed
#   SIM_TURRETS loadout, e.g. "sentry,,," (default: a new player's loadout)
#   SIM_LEVEL   turret level (1)
#   SIM_KIT     "auto" = what a real player of TODAY's economy owns when he first tries that stage (2026-12-08: read
#               from tools/kits_today.json, see "TODAY'S KIT" below and COMBAT-BASELINE.md; SIM_PLAYER, SIM_EXTRAS)
#               "walk" = the old auto kit (_auto_kit's walk of 2026-11-18: first-clear coins x SIM_WEALTH; out of date)
#               "expect" / "econ" = the older tuning kits (see _old_prices)
#   SIM_WEALTH  (walk only) what he has earned, as a multiple of first-clear income (1.5; 1.0 = first clears only)
#   SIM_BASE    the buildings he fields, in building order ("shield_gen,repair_bay,armory,medbay"; "none")
#   SIM_FM / SIM_FIRST  the first minutes (10 Dec): SIM_FM=old = an older save (Shield Generator by default on stages
#               1-5, the old stage-1 lesson); SIM_FM=new SIM_FIRST=armory = a new save whose first building is the
#               Armory, alone (see "THE FIRST MINUTES" in _write_save). Unset: stage 1 has no building, the core asleep.
#   SIM_THEMES=0  the base themes (Base.THEMES) give nothing
#   SIM_HERO / SIM_WEAPON / SIM_WLV / SIM_STAR / SIM_CHIPS  another hero, weapon class, weapon level, step, chips
#   SIM_PROMO   "0-9" or "2,5": promotion trials by rank index instead of stages (dev144); the
#               kit is the one for the trial's base stage, ranks below it already won
#   SIM_KIT_PLUS n: the auto kit of a player n stages further on (a stronger player, dev144)
#   SIM_ELITE_MODE=1: play the stages in Elite (dev166; no more editing this file for it)
#   SIM_HEAT=n: play the stages at Heat n (heat.gd; the planet counted as cleared by a player whose best stage is
#               SIM_HEAT_TOP, default 60). A stage-60 kit on planet 1: SIM_STAGES=10 SIM_KIT=auto SIM_KIT_PLUS=50
#   SIM_WAYS=0: the enemy families lose their own habits (battle FAMILY_WAYS); each run prints a "ways:" line of how often each happened
#   SIM_WAYS_OFF=hive,scrap,magma,crystal,plasma,sentinel: only those families lose their habit (to weigh one alone)
#   SIM_BRAINS=0: the ENEMY BRAINS off (battle.gd: sidestep, flank, leader, aim, bearer; REVIEW-enemy-brains.md);
#               SIM_BRAINS_OFF=flank,leader leaves only those out; SIM_BRAIN_SHARE=0.5 halves every share.
#               The "ways:" line counts them under "b_..." keys (read by battle.gd itself, nothing to set here)
#   SIM_STYLES=0: the ENEMY STYLES off (ENEMY-VARIETY-PLAN.md: every family plays its role its own way); the fight as
#               it was before them. SIM_STYLES_OFF=darts,lob,missile,burst,drone,conveyor,rebuild,crane puts only
#               those back. The "ways:" line counts stinger_stops, lobs, clutches, rebuilds, bursts, darts, and each
#               stage's summary prints their average a run ("styles avg:").
#   SIM_SPOTS=0 / SIM_MISSILES=0: no target circles / no homing missiles (battle.gd SPOTTERS AND HOMING MISSILES);
#               the "ways:" line counts spotters, spots, spot_hits, launchers, missiles, msl_down, msl_popped
#   SIM_SP=0: no SET-PIECES (battle.gd: the swarm ring on stage 9, the meteor lane on 29, the firing line on 59); the
#               "ways:" line counts sp_hive / sp_magma / sp_sentinel (it came), sp_ring_hits, sp_meteors, sp_meteor_hits,
#               sp_meteors_landed, sp_riders_dropped / _landed, sp_beams, sp_beams_told, sp_beam_hits, sp_spawns_go
#
# Prints one line per run and a summary per stage.

const DT := 1.0 / 30.0
static var MAX_T := 600.0   # (SIM_MAXT: an endless mode needs longer)

var stages: Array = []
var runs := 3
var pilot := "afk"
var loadout: Array = []
var tlevel := 1
var queue: Array = []          # [stage, run]
var b: Node = null
var cur: Array = []
var results := {}              # stage -> Array of run dicts
var steps := 0
var r := {}
var human_move := 0.0
var human_x := -1.0
# per-wave log (REVIEW-base-collapse.md): one WV line per wave when SIM_WAVELOG=1
var _wl := OS.get_environment("SIM_WAVELOG") == "1"
var _w := {}
var _w_seen := {}
var _mode := "idle"
# what-if switches for the test player (sim only; the game is not changed):
#   SIM_PICK=dmg   takes the plain damage cards first, never a defensive card while one is offered
#   SIM_LOW=n      the human bot hovers n px above the base line (the game starts him at 200)
#   SIM_SHARP=1    the human bot decides every 0.13 s and never misses a decision
#   SIM_TOUGH=0    the dev272 tougher-bugs dials off (battle TOUGH_ON), to see how much they weigh
#   SIM_FIRE_CARRY=0  the hero fires at the old frame-bound pace (the time past each shot thrown away, before 2026-12-03)
var _pick_mode := OS.get_environment("SIM_PICK")
var _low := float(OS.get_environment("SIM_LOW")) if OS.get_environment("SIM_LOW") != "" else 0.0
var _sharp := OS.get_environment("SIM_SHARP") == "1"
#   SIM_WEAK=n     (review 2 of the first minutes) a WEAK human bot: his thumb is n times slower and he decides n times less often (3 = a clumsy first-timer)
var _weak := maxf(float(OS.get_environment("SIM_WEAK")), 1.0) if OS.get_environment("SIM_WEAK") != "" else 1.0
const DMG_FIRST := ["heavy_bolts", "rapid_pulse", "burst_fire", "split_shot", "rook_twin", "piercing_rounds", "chain_spark", "killer_instinct", "seeker", "hot_rounds", "frost_rounds", "shield_recharge", "reinforced_hull"]

func _initialize() -> void:
	Promotion.TWISTS = false   # no daily stage twists in a sweep: the numbers must not change with the date
	if OS.get_environment("SIM_TOUGH") == "0":
		load("res://battle.gd").TOUGH_ON = false
	if OS.get_environment("SIM_FIRE_CARRY") == "0":   # the old frame-bound fire pace (before 2026-12-03), to compare
		load("res://battle.gd").FIRE_CARRY = false
	if OS.get_environment("SIM_WAVES") != "":   # what-if dials for the card rework
		StageData.WAVE_MULT = float(OS.get_environment("SIM_WAVES"))
	var bs = load("res://battle.gd")   # the crowd dials (more enemies on screen)
	if OS.get_environment("SIM_CROWD") != "": bs.CROWD = float(OS.get_environment("SIM_CROWD"))
	if OS.get_environment("SIM_CROWD_HP") != "": bs.CROWD_HP = float(OS.get_environment("SIM_CROWD_HP"))
	if OS.get_environment("SIM_PACE") != "": bs.CROWD_PACE = float(OS.get_environment("SIM_PACE"))
	if OS.get_environment("SIM_CAP") != "": bs.CROWD_CAP = int(OS.get_environment("SIM_CAP"))
	if OS.get_environment("SIM_LATE") != "": bs.CROWD_LATE = float(OS.get_environment("SIM_LATE"))
	if OS.get_environment("SIM_VAN") != "": bs.VANGUARD = float(OS.get_environment("SIM_VAN"))
	if OS.get_environment("SIM_CROWD_FROM") != "": bs.CROWD_FROM = float(OS.get_environment("SIM_CROWD_FROM"))
	if OS.get_environment("SIM_WAVE_T") == "0": bs.WAVE_T_ON = false   # the wave timer off (2026-12-02)
	if OS.get_environment("SIM_EVO_MAIN_W") != "": Cards.EVO_MAIN_W = float(OS.get_environment("SIM_EVO_MAIN_W"))
	if OS.get_environment("SIM_EVO_SOLO") == "1": Cards.EVO_NEED_PARTNER = false
	# AIM FOR THIS (10.i, REVIEW-q_aim.md): SIM_AIM=<evolution id> or "sig" (the hero's own signature) marks it as the
	# player's aim, as the card book does; SIM_AIM_W = its weight (Cards.AIM_W, 1.6; 1 = the mark does nothing);
	# SIM_AIM_FOLLOW=1 = the test player also TAKES an aimed card whenever one is offered (a player who set an aim would)
	if OS.get_environment("SIM_AIM") != "": Cards.AIM_TEST = OS.get_environment("SIM_AIM")
	if OS.get_environment("SIM_AIM_W") != "": Cards.AIM_W = float(OS.get_environment("SIM_AIM_W"))
	if OS.get_environment("SIM_SIG_SOLO") == "1": Cards.SIG_SOLO = true
	if OS.get_environment("SIM_SIG_OLD") == "1": bs.SIGP_OLD = true   # the old flat signature (+25% damage, -15% taken) instead of each hero's own power (2026-12-04)
	if OS.get_environment("SIM_MAIN_TOP") != "": Cards.MAIN_TOP = int(OS.get_environment("SIM_MAIN_TOP"))
	if OS.get_environment("SIM_EVO_PARTNER_W") != "": Cards.EVO_PARTNER_W = float(OS.get_environment("SIM_EVO_PARTNER_W"))
	if OS.get_environment("SIM_WAVE_T_EARLY") != "": bs.WAVE_T_EARLY = float(OS.get_environment("SIM_WAVE_T_EARLY"))
	if OS.get_environment("SIM_WAVE_T_LATE") != "": bs.WAVE_T_LATE = float(OS.get_environment("SIM_WAVE_T_LATE"))
	if OS.get_environment("SIM_CROWD_FULL") != "": bs.CROWD_FULL = float(OS.get_environment("SIM_CROWD_FULL"))
	if OS.get_environment("SIM_CRES_DMG") != "": bs.CRES_DMG = float(OS.get_environment("SIM_CRES_DMG"))
	if OS.get_environment("SIM_CROWD_BOSS") != "": bs.CROWD_BOSS = float(OS.get_environment("SIM_CROWD_BOSS"))
	if OS.get_environment("SIM_BOSS_TUNE") != "":   # "20:1,0.8,1.3;40:0.8,1,1" = by stage: attacks, time between broods, health
		for part in OS.get_environment("SIM_BOSS_TUNE").split(";", false):
			var nums := part.get_slice(":", 1).split(",")
			bs.BOSS_TUNE[int(part.get_slice(":", 0))] = [float(nums[0]), float(nums[1]), float(nums[2])]
	if OS.get_environment("SIM_CROWD_EARLY") != "": bs.CROWD_EARLY = float(OS.get_environment("SIM_CROWD_EARLY"))
	if OS.get_environment("SIM_GENTLE_FROM") != "": bs.GENTLE_FROM = int(OS.get_environment("SIM_GENTLE_FROM"))
	if OS.get_environment("SIM_GENTLE_W0") != "": bs.GENTLE_W0 = float(OS.get_environment("SIM_GENTLE_W0"))
	if OS.get_environment("SIM_GENTLE_STEP") != "": bs.GENTLE_STEP = float(OS.get_environment("SIM_GENTLE_STEP"))
	if OS.get_environment("SIM_EARLY_PICKS") != "": bs.EARLY_PICKS = int(OS.get_environment("SIM_EARLY_PICKS"))
	if OS.get_environment("SIM_EARLY_XP") != "": bs.EARLY_XP = float(OS.get_environment("SIM_EARLY_XP"))
	if OS.get_environment("SIM_CROWD_W0") != "": bs.CROWD_WAVE0 = float(OS.get_environment("SIM_CROWD_W0"))
	if OS.get_environment("SIM_CROWD_WSTEP") != "": bs.CROWD_WAVE_STEP = float(OS.get_environment("SIM_CROWD_WSTEP"))
	if OS.get_environment("SIM_SPECIAL_WAVE") != "": bs.SPECIAL_WAVE_FROM = int(OS.get_environment("SIM_SPECIAL_WAVE"))
	if OS.get_environment("SIM_FORM") == "0": bs.FORMATIONS = false
	if OS.get_environment("SIM_BUILD_UP") != "":   # "scavenger:0.1,20,0.6;nightmare:0.06,16,0.8" = per hit, how deep, how long it holds (WeaponSteps.BUILD_UP, REVIEW-sparks-nyx.md)
		for part in OS.get_environment("SIM_BUILD_UP").split(";", false):
			var kv := part.split(":")
			var nums := kv[1].split(",")
			for c in Dictionary(WeaponSteps.BUILD_UP.get(kv[0], {})):
				WeaponSteps.BUILD_UP[kv[0]][c] = {"ramp_hit": float(nums[0]), "ramp_max": int(nums[1]), "ramp_hold": float(nums[2])}
	if OS.get_environment("SIM_THEMES") == "0": Base.THEMES_ON = false   # the base themes (Base.THEMES) give nothing: what they are worth
	# the late-level dials (REVIEW-buildings-2.md): SIM_BLD_K = Base.LATE_K (0 = the old straight line),
	# SIM_DRONE_FROM = DroneData.WPN_FROM (99 = the old 0.8 shot), SIM_LAB_W = "1,1,1,1,1" Research.LEVEL_W (old)
	if OS.get_environment("SIM_BLD_K") != "": Base.LATE_K = float(OS.get_environment("SIM_BLD_K"))
	if OS.get_environment("SIM_BLD_CUBE") != "": Base.LEVEL_CUBE = int(OS.get_environment("SIM_BLD_CUBE"))   # the building price curve (20)
	if OS.get_environment("SIM_DRONE_FROM") != "": DroneData.WPN_FROM = int(OS.get_environment("SIM_DRONE_FROM"))
	if OS.get_environment("SIM_DRONE_LATE") != "": DroneData.LATE_LEVEL = float(OS.get_environment("SIM_DRONE_LATE"))   # 0 = the old straight line
	if OS.get_environment("SIM_DRONE_STAR") != "": DroneData.STAR_EXTRA = float(OS.get_environment("SIM_DRONE_STAR"))   # 0 = Gates' +8% a star only
	if OS.get_environment("SIM_LAB_W") != "":
		var lw: Array = []
		for x in OS.get_environment("SIM_LAB_W").split(","):
			lw.append(float(x))
		Research.LEVEL_W = lw
	if OS.get_environment("SIM_AUTO_FIRE") != "": bs.AUTO_FIRE = float(OS.get_environment("SIM_AUTO_FIRE"))   # the AUTO dials (REVIEW-auto-late.md)
	if OS.get_environment("SIM_AUTO_LATE") != "": bs.AUTO_LATE = float(OS.get_environment("SIM_AUTO_LATE"))
	if OS.get_environment("SIM_AUTO_LEVEL") != "": bs.AUTO_LEVEL = float(OS.get_environment("SIM_AUTO_LEVEL"))
	if OS.get_environment("SIM_AUTO_CONE") != "": bs.AUTO_CONE = float(OS.get_environment("SIM_AUTO_CONE"))
	if OS.get_environment("SIM_AI_MISS") != "": bs.AI_MISS = float(OS.get_environment("SIM_AI_MISS"))
	if OS.get_environment("SIM_AI_BEAT") != "": bs.AI_BEAT = float(OS.get_environment("SIM_AI_BEAT"))
	for bk in ["HIT_HERO_STAGE", "VANGUARD", "BOSS_HP", "BOSS_STAGE_HP", "BOSS_WALL", "MINI_HP", "BOSS_ATK", "BOSS_LAY", "BOSS_PLANET_ATK", "BOSS_PLANET_LAY", "BOSS_FIRST_HP", "BOSS_PLANET_HP", "THORN_WALL_SPEED", "THORN_SPINE_DMG", "THORN_WALL_DMG"]:   # the boss dials (REVIEW-bosses.md): SIM_BOSS_HP, SIM_BOSS_WALL, SIM_MINI_HP, SIM_BOSS_ATK, SIM_BOSS_LAY
		if OS.get_environment("SIM_" + bk) != "": bs.set(bk, float(OS.get_environment("SIM_" + bk)))
	if OS.get_environment("SIM_HORDE") != "":   # the Horde climb: step,late,count,from
		var hd := OS.get_environment("SIM_HORDE").split(",")
		Horde.HP_STEP = float(hd[0])
		Horde.HP_LATE = float(hd[1])
		Horde.COUNT_STEP = float(hd[2])
		Horde.LATE_FROM = int(hd[3])
	# HORDE AND BOSS RUSH GROW WITH YOU (LONGEVITY-MAP.md item 5): the one scale and the start (horde.gd, bossrush.gd).
	# SIM_HORDE_BEST / SIM_RUSH_BEST = a best already on the scale (a second run: it starts START_GAP under it)
	if OS.get_environment("SIM_HORDE_SCALE") != "": Horde.SCALE_STAGE = int(OS.get_environment("SIM_HORDE_SCALE"))
	if OS.get_environment("SIM_HORDE_START_K") != "": Horde.START_K = float(OS.get_environment("SIM_HORDE_START_K"))
	if OS.get_environment("SIM_HORDE_GAP") != "": Horde.START_GAP = int(OS.get_environment("SIM_HORDE_GAP"))
	if OS.get_environment("SIM_HORDE_LIFT") != "": Horde.BEST_LIFT = int(OS.get_environment("SIM_HORDE_LIFT"))
	if OS.get_environment("SIM_RUSH_SCALE") != "": BossRush.SCALE_STAGE = int(OS.get_environment("SIM_RUSH_SCALE"))
	if OS.get_environment("SIM_RUSH_GAP") != "": BossRush.START_GAP = int(OS.get_environment("SIM_RUSH_GAP"))
	if OS.get_environment("SIM_STEEP") != "":
		load("res://battle.gd").XP_STEEP = int(OS.get_environment("SIM_STEEP"))
	var _ud := OS.get_user_data_dir().to_lower()
	if not (_ud.contains("sim") or _ud.contains("sweep")):   # "sweep": a side sweep s own folder (skybound_side_sweep2_a ...)
		push_error("balance_sim: user data dir is %s; use tools/sim_override.cfg as override.cfg so the real save is not touched" % OS.get_user_data_dir())
		quit(1)
		return
	var pr := OS.get_environment("SIM_PROMO")
	if pr != "":
		if pr.contains("-"):
			for i in range(int(pr.get_slice("-", 0)), int(pr.get_slice("-", 1)) + 1):
				promos.append(i)
		else:
			for p in pr.split(","):
				promos.append(int(p))
	var s := OS.get_environment("SIM_STAGES")
	if s == "":
		s = "1-10"
	# "1-10", "1,2,5" or both in one list: "1-12,20,30" (2026-12-08: a mixed list used to be read as ONE range ending
	# at stage 122030..., which filled the memory; every piece is now read on its own and kept inside the campaign)
	for piece in s.split(",", false):
		var p := String(piece).strip_edges()
		var a := int(p.get_slice("-", 0))
		var z := int(p.get_slice("-", 1)) if p.contains("-") else a
		for i in range(clampi(a, 1, StageData.MAX_STAGE), clampi(z, 1, StageData.MAX_STAGE) + 1):
			if not stages.has(i):
				stages.append(i)
	runs = int(OS.get_environment("SIM_RUNS")) if OS.get_environment("SIM_RUNS") != "" else 3
	pilot = OS.get_environment("SIM_PILOT") if OS.get_environment("SIM_PILOT") != "" else "afk"
	var lo := OS.get_environment("SIM_TURRETS")
	loadout = Array(lo.split(",")) if lo != "" else ["sentry", "", "", ""]
	while loadout.size() < 4:
		loadout.append("")
	tlevel = int(OS.get_environment("SIM_LEVEL")) if OS.get_environment("SIM_LEVEL") != "" else 1
	kit_auto = ["auto", "walk", "expect", "econ"].has(OS.get_environment("SIM_KIT"))
	if not promos.is_empty():
		stages = []
		for pi in promos:
			stages.append(1000 + pi)   # trials are listed as 1000 + rank in the summary
			for i in runs:
				queue.append([1000 + pi, i])
	else:
		for st in stages:
			for i in runs:
				queue.append([st, i])
	if OS.get_environment("SIM_KITS") == "1":   # no fights: only print the kit the test player has at each stage of SIM_STAGES
		for st in stages:
			var kd := {}
			_auto_kit(kd, st)
			print("KIT stage %2d: %s" % [st, r_kit])
		quit()
		return
	print("SIM pilot=%s turrets=%s lvl=%d runs=%d" % [pilot, loadout, tlevel, runs])
	print("SIM save folder: %s%s" % [OS.get_user_data_dir(), ("  evolution wanted: " + _evo_want) if _evo_want != "" else ""])
	_next()

func _write_save(stage: int) -> void:
	var promo := stage - 1000 if stage >= 1000 else -1
	if promo >= 0:
		stage = int(Promotion.RANKS[promo].stage)
	var levels := {}
	for t in loadout:
		if t != "":
			levels[t] = tlevel
	# stage_unlocked = stage: a player meeting this stage for the first time, so only the
	# mounts opened by stages before it are open (Turrets.mount_open); every turret type is
	# unlocked (pilot_xp), the loadout says which ones stand on the base
	var d := {"selected_stage": stage, "selected_elite": OS.get_environment("SIM_ELITE_MODE") == "1", "stage_unlocked": stage, "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"turrets": {"loadout": loadout, "levels": levels, "owned": loadout}, "coins": 0}
	d["auto_play"] = pilot == "auto"   # in the save too: the stage start reads it back (a first run used to fall to manual, standing still)
	if kit_auto:
		_auto_kit(d, stage)
	if OS.get_environment("SIM_MODE") != "":   # an endless mode (horde, bossrush) at this stage s kit: the wave reached is the result
		d["selected_mode"] = OS.get_environment("SIM_MODE")
		d["stage_unlocked"] = stage + 1
		MAX_T = float(OS.get_environment("SIM_MAXT")) if OS.get_environment("SIM_MAXT") != "" else 3600.0
		if OS.get_environment("SIM_HORDE_BEST") != "":   # (a second Horde run: a best already on the one scale)
			d["horde"] = {"v": Horde.V, "best": int(OS.get_environment("SIM_HORDE_BEST"))}
		if OS.get_environment("SIM_RUSH_BEST") != "":
			d["bossrush"] = {"v": BossRush.V, "n": int(OS.get_environment("SIM_RUSH_BEST")), "t": 600.0}
	# SIM_HEAT=n (heat.gd): the stage at Heat n, played by a player whose best cleared stage is SIM_HEAT_TOP (60): the
	# planet counts as cleared, steps below n as cleared, n chosen. Pair it with SIM_KIT_PLUS for a stage-60 kit on an
	# early planet (stage 10 + SIM_KIT_PLUS=50). Heat.SIM forces the step in the fight itself.
	if Heat.SIM >= 0:
		var htop := int(OS.get_environment("SIM_HEAT_TOP")) if OS.get_environment("SIM_HEAT_TOP") != "" else StageData.MAX_STAGE
		d["stage_unlocked"] = maxi(int(d.get("stage_unlocked", 1)), htop + 1)
		d["heat"] = {str(Heat.planet_of(stage)): {"best": maxi(Heat.SIM - 1, 0), "pick": Heat.SIM}}
	for kv in OS.get_environment("SIM_SAVE").split(",", false):   # SIM_SAVE="event_theme_test=glass_arsenal,daily_test=open_sky": extra save keys (text values)
		d[kv.get_slice("=", 0)] = kv.get_slice("=", 1)
	if promo >= 0:
		Promotion.start(d, promo)
		d["promotion"] = promo
	_coins_in = int(d.get("coins", 0))
	_parts_in = d.get("parts", {}) if d.get("parts") is Dictionary else {}
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

var _coins_in := 0
var _parts_in := {}

func _read_sim_save() -> Dictionary:
	var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

# SIM_KIT=auto: what a sensible player owns when meeting `stage` for the first time.
#
# REWRITTEN 2026-11-18 (REVIEW-base-collapse.md, option A). What changed against the old kit:
# - NO TURRETS. The old kit put 40% of its coins into turrets, which left the game on 2026-11-10.
# - THE REAL PRICES, read from the game: Heroes.level_cost, GearData.upgrade_cost (+
#   Materials.weapon_need), Base.build_cost / level_cost / level_parts, Gates.need for an ascend.
#   The old kit counted a weapon level at twice its price and ignored parts.
# - THE REAL INCOME. The old coin table (ECONOMY.md, dev109) was from before the wave bounty, the
#   salvage coins and the longer stages: a stage pays about four times that today. INCOME below
#   was measured with this script (the "earned:" line of every run), 2 runs a stage, 2026-11-18.
# - HOW HE SPENDS (changed 2026-11-25, REVIEW-heroes-weapons.md): he plays the stages IN ORDER and
#   KEEPS what he bought, so the kit of a stage is never weaker in any part than the kit of the stage
#   before. (Until then the kit was rebuilt from nothing for every stage with everything earned so
#   far, and an ascend was paid first: at stages 13, 22, 35 and 50 the weapon fell by 2 to 10 levels
#   and the buildings by one or two.) After every stage the coins he just earned are split:
#   HERO_SHARE of them are the hero s (his next level; at his level cap they are SAVED for the
#   ascend, which he takes when the savings cover it and the stage has given him the shards), the
#   rest is for the weapon in hand and the base, which TAKE TURNS (one weapon level, then the
#   cheapest next building level), so neither stands still while the other climbs. A new building is
#   bought the moment a slot is free and his whole wallet covers it, savings included.
#   So an ascend is paid out of savings, never out of the weapon s or the base s coins.
# - Parts are a wallet too (alloy, cells, cores, 3 merge into 1 of the next; barrels are crafted).
# - His pilot level is the one his XP so far gives (it used to be the maximum).
# Still ASSUMED, not derived: WEALTH (x1.5 on first-clear income, for replays, lost fights, Patrol,
# daily rewards and chests) and the stage at which he has the shards for each ascend (STAR_FROM).
# Left out: the drone s levels and the talent map (both stay at their start).
#
# One first clear of a stage: [stage, coins, alloy, cells, cores, pilot XP]. The sampled stages are
# mostly boss stages (every fifth), which pay a cell and a sure salvage; OFF_BOSS trims the others.
const INCOME := [[1, 100, 3, 0.0, 0.0, 130], [3, 150, 3.5, 0.0, 0.0, 209], [5, 350, 8, 2.0, 0.0, 375], [8, 610, 10, 2.0, 0.0, 668],
	[10, 700, 14, 3.0, 0.0, 796], [12, 940, 19, 3.0, 0.0, 965], [15, 1350, 21, 2.0, 0.0, 1338], [20, 1970, 40, 3.0, 0.5, 1890],
	[25, 1430, 34, 4.0, 0.0, 1705], [30, 2110, 50, 9.0, 0.5, 2406], [35, 2040, 36, 5.0, 0.0, 2127], [40, 3010, 65, 11.0, 0.5, 2903],
	[45, 2690, 48, 6.0, 0.0, 2372], [50, 3900, 78, 10.0, 0.5, 3245], [55, 2830, 64, 8.0, 0.0, 2767], [60, 4000, 76, 13.0, 1.0, 3333]]
const OFF_BOSS_COINS := 0.85    # a stage that is not a fifth stage: no sure salvage
const OFF_BOSS_PARTS := 0.15    # and almost no cells or cores (measured 0 at stages 8 and 12)
const WEALTH := 1.5             # SIM_WEALTH overrides (1.0 = first clears only, nothing else)
# the stage from which he has the shards and essences for his 2nd .. 5th step (as the old kit assumed)
const STAR_FROM := [10, 20, 35, 50]
# the hero s part of every stage s coins (levels, then savings for the ascend); the rest is the weapon s and the
# base s. SIM_HERO_SHARE overrides (0.65 = a player who puts his hero first: Rook is Legendary at stage 56,
# with 3 to 4 weapon levels less on the way; at 0.5 he has 28,000 of its 40,000 coins saved at stage 60)
const HERO_SHARE := 0.5
const CAP_SHARE := 0.8  # the hero's part while he stands at his level cap with the ascend open (see the walk)
# THE BASE HE FIELDS, in the order he builds it (SIM_BASE="a,b,c,d" overrides, "none" = no base).
# Everything about the base is in _base_start / _base_options / _base_write, so when buildings
# become cards taken during the fight only those three need to change.
const BASE_WANT := ["shield_gen", "repair_bay", "armory", "medbay"]

var kit_auto := false
var promos: Array = []
var _wkit := ""
var _bkit := ""
var r_kit := ""

# what one first clear of `stage` pays: {coins, alloy, cell, core, xp}
static func _income(stage: int) -> Dictionary:
	var a: Array = INCOME[0]
	var z: Array = INCOME[-1]
	for i in INCOME.size() - 1:
		if stage >= int(INCOME[i][0]) and stage <= int(INCOME[i + 1][0]):
			a = INCOME[i]
			z = INCOME[i + 1]
			break
	var k := clampf(float(stage - int(a[0])) / maxf(float(int(z[0]) - int(a[0])), 1.0), 0.0, 1.0)
	var boss := stage % 5 == 0
	return {"coins": lerpf(a[1], z[1], k) * (1.0 if boss else OFF_BOSS_COINS), "alloy": lerpf(a[2], z[2], k),
		"cell": lerpf(a[3], z[3], k) * (1.0 if boss else OFF_BOSS_PARTS), "core": lerpf(a[4], z[4], k) * (1.0 if boss else OFF_BOSS_PARTS),
		"xp": lerpf(a[5], z[5], k)}

static func _wealth_mult() -> float:
	return float(OS.get_environment("SIM_WEALTH")) if OS.get_environment("SIM_WEALTH") != "" else WEALTH

# what clearing `st` puts in his pocket: coins, parts, materials (all x `mult`) and "xp"; `rng` must be
# the one seeded generator, called in stage order
static func _stage_pay(st: int, mult: float, rng: RandomNumberGenerator) -> Dictionary:
	var inc := _income(st)
	var got := {"xp": float(inc.xp)}   # no multiplier: most of it is the first-clear bonus
	for k in ["coins", "alloy", "cell", "core"]:
		got[k] = float(inc[k]) * mult
	var drop := Materials.stage_drop(st, false, rng)   # barrels, rotors, essences: the game s own rule
	for k in drop:
		got[k] = float(got.get(k, 0.0)) + float(drop[k]) * mult
	return got

# everything earned before meeting `stage`, as a wallet: coins, parts, materials, and "xp"
static func _wealth_before(stage: int) -> Dictionary:
	var mult := _wealth_mult()
	var w := {"coins": 0.0, "alloy": 0.0, "cell": 0.0, "core": 0.0, "xp": 0.0}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for st in range(1, stage):
		var got := _stage_pay(st, mult, rng)
		for k in got:
			w[k] = float(w.get(k, 0.0)) + float(got[k])
	for k in w:
		if k != "xp":
			w[k] = floorf(float(w[k]))
	return w

# make sure the wallet holds `n` of `k`, merging parts (3 into 1) or crafting (Materials.RECIPES) on the way
static func _obtain(w: Dictionary, k: String, n: float) -> bool:
	var guard := 0
	while float(w.get(k, 0.0)) < n and guard < 200:
		guard += 1
		var made := false
		for src in Parts.MERGE:
			if String(Parts.MERGE[src]) == k and _obtain(w, String(src), float(Parts.MERGE_COST)):
				w[src] = float(w[src]) - float(Parts.MERGE_COST)
				w[k] = float(w.get(k, 0.0)) + 1.0
				made = true
				break
		if not made:
			for rc in Materials.RECIPES:
				if not Dictionary(rc.makes).has(k) or float(w.coins) < float(rc.coins):
					continue
				var ok := true
				for nk in rc.needs:
					if not _obtain(w, String(nk), float(rc.needs[nk])):
						ok = false
						break
				if ok:
					for nk in rc.needs:
						w[nk] = float(w[nk]) - float(rc.needs[nk])
					w.coins = float(w.coins) - float(rc.coins)
					w[k] = float(w.get(k, 0.0)) + float(rc.makes[k])
					made = true
					break
		if not made:
			return false
	return float(w.get(k, 0.0)) >= n

# pay `coins` and `need` out of the wallet if it can (parts merged or crafted as needed); true = paid
static func _pay(w: Dictionary, coins: float, need: Dictionary) -> bool:
	var t := w.duplicate()
	if float(t.coins) < coins:
		return false
	t.coins = float(t.coins) - coins
	var keys: Array = need.keys()
	keys.sort_custom(func(x, y): return _rank(String(x)) > _rank(String(y)))   # the rarest first, so a merge does not eat what a cheaper line needs
	for k in keys:
		if not _obtain(t, String(k), float(need[k])):
			return false
		t[k] = float(t[k]) - float(need[k])
	for k in t:
		w[k] = t[k]
	return true

static func _rank(k: String) -> int:
	return 3 if Materials.is_material(k) else Parts.ORDER.find(k)

# the coins `coins` + `need` would really take out of the wallet (the price and any crafting on the way),
# or -1 when the parts cannot be had whatever he pays
static func _price(w: Dictionary, coins: float, need: Dictionary) -> float:
	var t := w.duplicate()
	t.coins = 1.0e9
	return (1.0e9 - float(t.coins)) if _pay(t, coins, need) else -1.0

# ---- the base of the kit (the only part that knows how buildings are owned and placed)
func _base_want() -> Array:
	var e := OS.get_environment("SIM_BASE")
	if e == "none":
		return []
	return Array(e.split(",")) if e != "" else BASE_WANT.duplicate()

func _base_start(stage: int) -> Dictionary:
	var base := {"slots": ["", "", "", ""], "levels": {}}
	_base_options(base, stage, true)   # what costs nothing (the Shield Generator) is simply there
	return base

# the next things he could buy for the base: [{coins, parts, kind "build" / "blevel", id}]; with
# `free_only`, buildings that cost nothing are built on the spot instead
func _base_options(base: Dictionary, stage: int, free_only: bool = false) -> Array:
	var out: Array = []
	var slot := -1
	for i in Base.SLOTS:
		if Base.slot_open(i, stage) and String(base.slots[i]) == "":
			slot = i
			break
	if slot >= 0:
		for id in _base_want():
			if not Base.BUILDINGS.has(id) or base.levels.has(id) or stage <= int(Base.BUILDINGS[id].from):
				continue
			if Base.build_cost(id) == 0:
				base.levels[id] = 1
				base.slots[slot] = id
				return _base_options(base, stage, free_only)
			if not free_only:
				out.append({"coins": float(Base.build_cost(id)), "parts": {}, "kind": "build", "id": id, "slot": slot})
			break   # one at a time, in his order
	if not free_only:
		for id in base.levels:
			var lv := int(base.levels[id])
			if lv < Base.MAX_LEVEL and base.slots.has(id):
				out.append({"coins": _p_base(lv), "parts": Base.level_parts(lv), "kind": "blevel", "id": id})
	return out

func _base_buy(base: Dictionary, o: Dictionary) -> void:
	if String(o.kind) == "build":
		base.levels[o.id] = 1
		base.slots[int(o.slot)] = o.id
	else:
		base.levels[o.id] = int(base.levels[o.id]) + 1

func _base_write(d: Dictionary, base: Dictionary) -> String:
	d["base"] = {"slots": base.slots, "levels": base.levels}
	var bits: Array = []
	for id in base.slots:
		if String(id) != "":
			bits.append("%s %d" % [String(id), int(base.levels[id])])
	return "base " + (" + ".join(bits) if not bits.is_empty() else "none")

# SIM_KIT=expect: THE KIT A STAGE EXPECTS (REVIEW-difficulty-final.md). The stages are tuned against this
# kit, whatever the Store charges today: it is the kit the walk below buys at the prices of 30 November 2026
# (before the longer-game rebalance raised them), and through stage 19 never less than what a new player
# really holds there (REVIEW-first-30-minutes.md: the first Trial ascends Rook early; EARLY below).
# SIM_KIT=auto stays "what first clears x WEALTH buy at TODAY's prices": the gap between the two is how
# much replaying the economy asks for.
var _old_prices := OS.get_environment("SIM_KIT") == "expect" or OS.get_environment("SIM_KIT") == "econ"
const OLD_ASCEND := [2000.0, 6000.0, 15000.0, 40000.0]
# [stage, hero level, step, weapon level, the level of each of the four buildings]
const ECON := [[20, 20, 2, 9, 4], [30, 26, 3, 12, 5], [40, 30, 4, 14, 6], [50, 35, 4, 16, 7], [60, 39, 4, 18, 8]]
# stage met: [hero level, weapon level] a new player holds (he is Uncommon, cap 20, from stage 5)
const EARLY := {2: [2, 1], 3: [3, 2], 4: [6, 2], 5: [11, 3], 6: [15, 3], 7: [16, 4], 8: [18, 5], 9: [20, 6], 10: [20, 7], 11: [20, 8], 12: [20, 8], 13: [20, 8], 14: [20, 9], 15: [20, 9], 16: [20, 9], 17: [20, 9], 18: [20, 9], 19: [20, 9]}

func _p_hero(l: int) -> float:
	return float(60 + 30 * l) if _old_prices else float(Heroes.level_cost(l))

func _p_weapon(l: int) -> float:
	return float(120 * l) if _old_prices else float(GearData.upgrade_cost(l))

func _p_base(lv: int) -> float:
	return float(150 * lv * (lv + 1) / 2 + 100) if _old_prices else float(Base.level_cost(lv))

func _p_ascend(star_to: int, now: float) -> float:
	return float(OLD_ASCEND[star_to - 2]) if _old_prices and star_to >= 2 and star_to - 2 < OLD_ASCEND.size() else now

# PLAYER BUILDS OF EQUAL SPEND (SIM_BUILD). The budget is what the expected kit of the stage costs at TODAY's
# prices (coins only: parts and materials are taken as had). Each build spends that budget by weights; the
# next coin always goes to the part furthest under its share that can still buy something, so a part that is
# capped (the weapon by the hero's step, the hero by the shards of the stage) passes its coins on.
#   hero   his levels and ascends first        weapon  the weapon first (its cap follows the hero's step)
#   base   buildings first                     toys    drone, research lab and star chart first
#   neglect  a little of everything, a sixth of the coins never spent
const BUILDS := {
	"hero":    {"hero": 0.7, "weapon": 0.15, "base": 0.15},
	"weapon":  {"weapon": 0.6, "hero": 0.25, "base": 0.15},
	"base":    {"base": 0.6, "hero": 0.25, "weapon": 0.15},
	"toys":    {"drone": 0.2, "research": 0.2, "talents": 0.2, "hero": 0.2, "weapon": 0.1, "base": 0.1},
	"drone":   {"drone": 0.35, "weapon": 0.35, "hero": 0.2, "base": 0.1},   # the drone levelled with the weapon (REVIEW-buildings-2.md round 2)
	"neglect": {"hero": 1.0, "weapon": 1.0, "base": 1.0, "drone": 1.0, "research": 1.0, "talents": 1.0, "keep": 0.17},
}

func _build(bname: String, stage: int, hid: String, el: String, hl0: int, star0: int, wl0: int, base0: Dictionary, star_max: int, plevel: int) -> Dictionary:
	var was_old := _old_prices
	_old_prices = false   # today's prices from here on
	# the budget: the expected kit at today's prices
	var budget := 0.0
	for l in range(1, hl0):
		budget += float(Heroes.level_cost(l))
	for s in range(Heroes.arrive_star(hid) + 1, star0 + 1):
		budget += float(Gates.need("hero", s, el).coins)
	for l in range(1, wl0):
		budget += float(GearData.upgrade_cost(l))
	for id in base0.levels:
		budget += float(Base.build_cost(String(id)))
		for l in range(1, int(base0.levels[id])):
			budget += float(Base.level_cost(l))
	var wts: Dictionary = BUILDS[bname]
	var left: float = budget * (1.0 - float(wts.get("keep", 0.0)))
	var spent := {"hero": 0.0, "weapon": 0.0, "base": 0.0, "drone": 0.0, "research": 0.0, "talents": 0.0}
	var hl := 1
	var star := Heroes.arrive_star(hid)
	var wl := 1
	var base := _base_start(stage)
	var drone := 1
	var dstar := 1
	var research := {}
	var talents := 0
	var guard := 0
	while guard < 2000:
		guard += 1
		# what each part could buy next: [coins, what]
		var opts := {}
		if hl < Gates.level_cap("hero", star):
			opts["hero"] = [float(Heroes.level_cost(hl)), "level"]
		elif star < star_max:
			opts["hero"] = [float(Gates.need("hero", star + 1, el).coins), "ascend"]
		if wl < mini(int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1]), GearData.MAX_LEVEL):
			opts["weapon"] = [float(GearData.upgrade_cost(wl)), "level"]
		var bbest: Variant = null
		for o in _base_options(base, stage):
			if String(o.kind) == "build":
				bbest = o
				break
			if bbest == null or float(o.coins) < float(bbest.coins):
				bbest = o
		if bbest != null:
			opts["base"] = [float(bbest.coins), bbest]
		if DroneData.unlocked(plevel):
			if drone < mini(Gates.level_cap("drone", dstar), DroneData.MAX_LEVEL):
				opts["drone"] = [float(DroneData.upgrade_cost(drone)), "level"]
			elif dstar < star_max:
				opts["drone"] = [float(Gates.need("drone", dstar + 1, "ion").coins), "star"]
		if stage > Research.RESEARCH_FROM:
			var rid := ""
			for id in Research.ORDER:   # the lowest project first (a whole node at a time: levels inside nodes, 2026-12-04, split a node's price without changing it; the sim has no lab clock)
				if int(research.get(id, 0)) < Research.MAX_LEVEL and (rid == "" or int(research.get(id, 0)) < int(research.get(rid, 0))):
					rid = String(id)
			if rid != "":
				opts["research"] = [float(Research.cost(int(research.get(rid, 0)))), rid]
		if talents < Talents.SIZE and plevel >= Talents.door(talents + 1):
			opts["talents"] = [float(Talents.cost(talents + 1).coins), "star"]
		var pick := ""
		var low := 1.0e18
		for c in opts:
			var wgt := float(wts.get(c, 0.0))
			if wgt <= 0.0 or float(opts[c][0]) > left:
				continue
			var ratio: float = (float(spent[c]) + float(opts[c][0])) / wgt
			if ratio < low:
				low = ratio
				pick = String(c)
		if pick == "":
			break
		left -= float(opts[pick][0])
		spent[pick] = float(spent[pick]) + float(opts[pick][0])
		match pick:
			"hero":
				if String(opts.hero[1]) == "level":
					hl += 1
				else:
					star += 1
			"weapon": wl += 1
			"base": _base_buy(base, opts.base[1])
			"drone":
				if String(opts.drone[1]) == "level":
					drone += 1
				else:
					dstar += 1
			"research": research[String(opts.research[1])] = int(research.get(String(opts.research[1]), 0)) + 1
			"talents": talents += 1
	_old_prices = was_old
	var rl := 0
	for id in research:
		rl += int(research[id])
	return {"hl": hl, "star": star, "wl": wl, "base": base, "drone": drone, "dstar": dstar, "research": research, "rlevels": rl, "talents": talents,
		"budget": budget, "spent": budget * (1.0 - float(wts.get("keep", 0.0))) - left}

func _auto_kit(d: Dictionary, stage: int) -> void:
	stage += int(OS.get_environment("SIM_KIT_PLUS")) if OS.get_environment("SIM_KIT_PLUS") != "" else 0
	var total := _wealth_before(stage)   # his pilot XP, and the check that the walk below was paid exactly this much
	var plevel := Turrets.pilot_level(int(total.xp))
	d["pilot_xp"] = int(total.xp)
	# SIM_HERO / SIM_WEAPON: any hero with any of his four weapon classes (default: Rook, the pistol he comes with)
	var hid := OS.get_environment("SIM_HERO")
	if not Heroes.ROSTER.has(hid):
		hid = "rook"
	var cls := OS.get_environment("SIM_WEAPON")
	if not Arsenal.classes(hid).has(cls):   # (one weapon a hero: any other class is his own)
		cls = String(Arsenal.first(hid))
	var el := Heroes.element_of(hid)
	# his step: he starts on his grade s step and ascends when he is at the cap, the stage has given
	# him the shards (STAR_FROM), his pilot level opens the door (Gates.door) and his savings cover it
	var star := Heroes.arrive_star(hid)
	var star_top := maxi(star, STAR_FROM.size() + 1)   # the last step this kit climbs
	if OS.get_environment("SIM_STAR") != "":   # a forced step costs nothing
		star = int(OS.get_environment("SIM_STAR"))
		star_top = star
	var hl := 1
	var wl := 1
	var base := _base_start(1)
	# THE WALK: he clears stage 1, 2, .. stage - 1, is paid for each, and spends before the next one.
	# What he bought stays bought.
	var w := {"coins": 0.0, "alloy": 0.0, "cell": 0.0, "core": 0.0}
	var hero_pot := 0.0      # the part of w.coins that is the hero s (HERO_SHARE of every stage s coins)
	var turn := "weapon"     # whose turn it is in the other part: the weapon s or the base s
	var xp := 0.0
	var earned := 0.0
	var share := float(OS.get_environment("SIM_HERO_SHARE")) if OS.get_environment("SIM_HERO_SHARE") != "" else HERO_SHARE
	var cap_share := float(OS.get_environment("SIM_CAP_SHARE")) if OS.get_environment("SIM_CAP_SHARE") != "" else CAP_SHARE
	var mult := _wealth_mult()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for st in range(1, stage):
		var got := _stage_pay(st, mult, rng)
		xp += float(got.xp)
		earned += float(got.coins)
		for k in got:
			if k != "xp":
				w[k] = float(w.get(k, 0.0)) + float(got[k])
		var now := st + 1   # the stage he meets next: what is open to him now
		var plv := Turrets.pilot_level(int(xp))
		var star_max := star
		for i in STAR_FROM.size():
			if now >= int(STAR_FROM[i]) and plv >= Gates.door(i + 2):
				star_max = maxi(star_max, i + 2)
		star_max = mini(star_max, star_top)
		if hl < Gates.level_cap("hero", star) or star < star_top:
			# at his level cap with the ascend open to him (the game's own "next goal" line says Ascend), he saves
			# harder: CAP_SHARE of the stage's coins instead of HERO_SHARE (SIM_CAP_SHARE; = SIM_HERO_SHARE for the old kit)
			var capped: bool = hl >= Gates.level_cap("hero", star) and star < star_max
			hero_pot += float(got.coins) * (maxf(cap_share, share) if capped else share)
		var guard := 0
		while guard < 400:
			guard += 1
			var hcap := Gates.level_cap("hero", star)
			# a new building first (a big step a player takes as soon as he can): the whole wallet pays, his savings too
			var build: Variant = null
			var blevel: Variant = null
			for o in _base_options(base, now):
				if String(o.kind) == "build":
					build = o
				elif blevel == null or float(o.coins) < float(blevel.coins):
					blevel = o
			if build != null and _pay(w, float(build.coins), {}):
				_base_buy(base, build)
				hero_pot = minf(hero_pot, float(w.coins))
				continue
			# the hero s part: his next level; at his cap the ascend, out of what he has saved
			var room := 1.0e12   # the most the hero s part can use now
			if hl < hcap:
				if hero_pot >= _p_hero(hl) and _pay(w, _p_hero(hl), {}):
					hero_pot -= _p_hero(hl)
					hl += 1
					continue
			elif star < star_top:
				var nd := Gates.need("hero", star + 1, el)   # the shards and essences are what STAR_FROM stands for
				if star < star_max and hero_pot >= _p_ascend(star + 1, float(nd.coins)) and _pay(w, _p_ascend(star + 1, float(nd.coins)), {}):
					hero_pot -= _p_ascend(star + 1, float(nd.coins))
					star += 1
					continue
				room = _p_ascend(star + 1, float(nd.coins))   # he saves no more than the ascend costs
			else:
				room = 0.0   # nothing left for the hero to buy: his coins are the weapon s and the base s
			hero_pot = minf(hero_pot, room)
			if build != null:
				break   # the rest is held back for the building
			# the other part: the weapon and the base take turns
			var wopt: Variant = null
			if wl < mini(int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1]), GearData.MAX_LEVEL):
				var need := Materials.weapon_need(wl, el)
				wopt = {"coins": _p_weapon(wl), "parts": need, "kind": "weapon"}
			if wopt == null and blevel == null:   # neither can grow: these coins are the hero s too
				if hero_pot < minf(float(w.coins), room):
					hero_pot = minf(float(w.coins), room)
					continue
				break
			var bought := false
			for part in (["weapon", "base"] if turn == "weapon" else ["base", "weapon"]):
				var o: Variant = wopt if part == "weapon" else blevel
				if o == null:
					continue   # it cannot grow now (its cap): the other one goes
				var p := _price(w, float(o.coins), o.parts)
				if p < 0.0:
					continue   # short of parts whatever he pays: the other one goes meanwhile
				if p <= float(w.coins) - hero_pot and _pay(w, float(o.coins), o.parts):
					if part == "weapon":
						wl += 1
					else:
						_base_buy(base, o)
					turn = "base" if part == "weapon" else "weapon"
					bought = true
				break   # only coins are missing: he waits for them
			if not bought:
				break
	if absf(floorf(earned) - float(total.coins)) > 0.5:   # honest: not a coin more than _wealth_before says he earned
		push_error("balance_sim: the kit walk was paid %d coins, the income table says %d" % [int(earned), int(total.coins)])
	# SIM_KIT=auto (c0base, 2026-12-08): TODAY'S KIT replaces the walk's (see "TODAY'S KIT" further down)
	var today_txt := ""
	if OS.get_environment("SIM_KIT") == "auto":
		var row := _today_row(stage)
		if stage <= TODAY_FRESH_TO or row.is_empty():   # the first fights (Home is quiet, nothing to claim or buy yet): a brand-new save
			hl = 1
			wl = 1
			if OS.get_environment("SIM_STAR") == "":
				star = Heroes.arrive_star(hid)
			base = _base_start(stage)
			d["pilot_xp"] = int(total.xp) if row.is_empty() else int(row.get("pilot_xp", 0))
			today_txt = "a brand-new save" if not row.is_empty() else "NO tools/kits_today.json row: a brand-new save"
			if row.is_empty():
				push_error("balance_sim: tools/kits_today.json has no '%s' row for stage %d (see COMBAT-BASELINE.md, 'Making the kit file again')" % [_today_player(), stage])
		else:
			if OS.get_environment("SIM_STAR") == "":
				star = maxi(Heroes.arrive_star(hid), int(row.get("star", 1)))   # (a hero of a higher grade keeps his own step)
			hl = clampi(int(row.get("hl", 1)), 1, Gates.level_cap("hero", star))
			wl = clampi(int(row.get("wl", 1)), 1, mini(int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1]), GearData.MAX_LEVEL))
			var sb := OS.get_environment("SIM_BASE")
			if sb == "none":
				base = {"slots": ["", "", "", ""], "levels": {}}
			elif sb == "":   # (a SIM_BASE list keeps the walk's buildings: the what-if of another loadout)
				base = {"slots": ["", "", "", ""], "levels": {}}
				var rb: Dictionary = row.get("base", {})
				var rslots: Array = rb.get("slots", [])
				var rlevels: Dictionary = rb.get("levels", {})
				for i in mini(rslots.size(), Base.SLOTS):
					var bid := String(rslots[i])
					if bid != "" and Base.BUILDINGS.has(bid) and Base.slot_open(i, stage) and stage > int(Base.BUILDINGS[bid].from):
						base.slots[i] = bid
						base.levels[bid] = clampi(int(rlevels.get(bid, 1)), 1, Base.MAX_LEVEL)
			d["pilot_xp"] = int(row.get("pilot_xp", int(total.xp)))
			# what the old kits left out (a real player holds them): the drone's level and step, the Research tree,
			# the Star Chart and the weapon's mastery. SIM_EXTRAS=0 leaves them out (the bare kit, to compare).
			if OS.get_environment("SIM_EXTRAS") != "0":
				# (review, 9 Dec) ONLY WHAT THE GAME HAS OPENED BY THIS STAGE. The economy model that wrote the file let
				# its player buy drone levels by pilot level (the old gate) and Star Chart stars with no gate at all, so
				# the rows of stages 7-12 hold one star and a drone level no real player can have yet (Unlocks "drone" =
				# stage 9 cleared, "talents" = stage 12 cleared, "research" = stage 16 cleared). Left out until then.
				var rd: Dictionary = {}
				var ungated := OS.get_environment("SIM_GATES") == "0"   # (SIM_GATES=0: the row as the model wrote it, to compare)
				if ungated or stage > Unlocks.stage_of("drone"):
					rd = row.get("drone", {})
				var rt: Dictionary = {}
				if ungated or stage > Unlocks.stage_of("research"):
					rt = row.get("research_tree", {})
				var chart_n := 0
				var chart_tracks: Dictionary = {}
				if ungated or stage > Unlocks.stage_of("talents"):
					chart_n = int(row.get("talents", 0))
					chart_tracks = row.get("talent_tracks", {})
				d["drone"] = {"level": int(rd.get("level", 1)), "stars": {"scout": int(rd.get("star", 1))}}
				d["research_tree"] = {"done": rt.get("done", []), "lv": rt.get("lv", {})}
				d["talents"] = chart_n
				d["talent_tracks"] = chart_tracks
				var rm: Dictionary = row.get("mastery", {})
				d["mastery"] = {Arsenal.key(hid, cls): {"kills": int(rm.get("kills", 0)), "level": int(rm.get("level", 0))}}
				today_txt = "drone Lv.%d, research %d nodes, chart %d stars, mastery %d; " % [int(rd.get("level", 1)), Array(rt.get("done", [])).size(), chart_n, int(rm.get("level", 0))]
			today_txt += "today's economy, %s player, day %d, fight %d" % [_today_player(), int(row.get("day", 0)), int(row.get("fight", 0))]
		plevel = Turrets.pilot_level(int(d["pilot_xp"]))
	if OS.get_environment("SIM_WLV") != "":
		wl = int(OS.get_environment("SIM_WLV"))
	if _old_prices and EARLY.has(stage) and OS.get_environment("SIM_STAR") == "":   # the new player's real kit is the floor early
		hl = maxi(hl, int(EARLY[stage][0]))
		wl = maxi(wl, int(EARLY[stage][1]))
		if hl > Gates.level_cap("hero", star):
			star = 2
	if OS.get_environment("SIM_HLV") != "":   # a forced hero level (with SIM_STAR for the step it needs): "what if he is far ahead on levels"
		hl = int(OS.get_environment("SIM_HLV"))
	# SIM_KIT=econ: THE KIT THE ECONOMY DELIVERS (the economy model, 2026-12-01, after income was slowed: what its
	# 20-minutes-a-day player arrives with). From stage 20 it replaces the kit above; between its five stages the
	# numbers are read off a straight line. Below stage 20 it is the expected kit.
	if OS.get_environment("SIM_KIT") == "econ" and stage >= 20:
		var ea: Array = ECON[0]
		var ez: Array = ECON[ECON.size() - 1]
		for i in ECON.size() - 1:
			if stage >= int(ECON[i][0]) and stage <= int(ECON[i + 1][0]):
				ea = ECON[i]
				ez = ECON[i + 1]
				break
		var ek := clampf(float(stage - int(ea[0])) / maxf(float(int(ez[0]) - int(ea[0])), 1.0), 0.0, 1.0)
		hl = int(lerpf(float(ea[1]), float(ez[1]), ek))
		star = int(ez[2]) if (ek >= 1.0 or hl > Gates.level_cap("hero", int(ea[2]))) else int(ea[2])   # the next step as soon as his level needs it
		wl = int(lerpf(float(ea[3]), float(ez[3]), ek))
		if OS.get_environment("SIM_HLV") != "": hl = int(OS.get_environment("SIM_HLV"))   # (the what-if switches still win)
		if OS.get_environment("SIM_WLV") != "": wl = int(OS.get_environment("SIM_WLV"))
		if OS.get_environment("SIM_STAR") != "": star = int(OS.get_environment("SIM_STAR"))
		var eb := int(lerpf(float(ea[4]), float(ez[4]), ek))
		base = {"slots": BASE_WANT.duplicate(), "levels": {}}
		for bid in BASE_WANT:
			base.levels[bid] = eb
	# SIM_BUILD (REVIEW-difficulty-final.md, "Bosses against different builds"): the SAME coins as the kit above
	# costs at today's prices, spent another way. Needs SIM_KIT=expect. "balanced" (or unset) = the kit above.
	var bname := OS.get_environment("SIM_BUILD")
	if BUILDS.has(bname):
		var sm := Heroes.arrive_star(hid)   # the step the stage's shards and his pilot level allow
		for i in STAR_FROM.size():
			if stage >= int(STAR_FROM[i]) and plevel >= Gates.door(i + 2):
				sm = maxi(sm, i + 2)
		var got := _build(bname, stage, hid, el, hl, star, wl, base, mini(sm, maxi(star, STAR_FROM.size() + 1)), plevel)
		hl = int(got.hl)
		star = int(got.star)
		wl = int(got.wl)
		base = got.base
		d["drone"] = {"level": int(got.drone), "stars": {"scout": int(got.dstar)}}
		d["research"] = {"levels": got.research}
		d["talents"] = int(got.talents)
		_bkit = " | build %s: %d of %d coins spent; drone Lv.%d, research %d levels, chart %d stars" % [bname, int(got.spent), int(got.budget), int(got.drone), int(got.rlevels), int(got.talents)]
	# SIM_DRONE_LV / SIM_DRONE_STARS: force the drone (Scout) to a level and stars over any kit (an endgame drone)
	if OS.get_environment("SIM_DRONE_LV") != "":
		d["drone"] = {"level": int(OS.get_environment("SIM_DRONE_LV")), "stars": {"scout": int(OS.get_environment("SIM_DRONE_STARS"))}}
		_bkit += " | drone forced Lv.%s, %s stars" % [OS.get_environment("SIM_DRONE_LV"), OS.get_environment("SIM_DRONE_STARS")]
	# the save: "tiers" holds the steps climbed (1 = none), Heroes.tier adds his grade
	d["hero"] = {"selected": hid, "owned": ["rook", hid] if hid != "rook" else ["rook"], "levels": {hid: hl}, "def": {hid: 1},
		"tiers": {hid: maxi(star - Heroes.arrive_star(hid) + 1, 1)}, "shards": {}}
	d["arsenal"] = {hid: {"equipped": cls, "owned": [cls], "levels": {cls: wl}}}
	d["turrets"] = {"loadout": ["", "", "", ""]}
	_wkit = _bkit
	_bkit = ""
	if OS.get_environment("SIM_HERO") != "" or OS.get_environment("SIM_WEAPON") != "":
		_wkit = " %s %s" % [hid, cls]
	# SIM_CHIPS (2026-11-16): what sits in the weapon s three slots: unset = its own chips (the default),
	# "none" = empty, or three ids by comma ("shape3,cap,over"); general chips are owned for the run
	var sim_chips := OS.get_environment("SIM_CHIPS")
	if sim_chips != "":
		var row: Array = ["", "", ""]
		var own: Array = []
		if sim_chips != "none":
			var parts := sim_chips.split(",")
			for i in mini(parts.size(), 3):
				row[i] = String(parts[i])
				if Chips.CHIPS.has(String(parts[i])):
					own.append(String(parts[i]))
		d["chips"] = {"owned": own, "fit": {Arsenal.key(hid, cls): row}}
		if row.has("special"):
			d["special_test"] = true   # the Specialty chip without earning the mastery
	# SIM_SOCKET=<chip id> (decision 10.h, 10 Dec 2026): a bought chip in the weapon's ROUND socket (Chips.CHIP_SLOT), on
	# top of the weapon's own chips as its level gives them (it does nothing while the socket is shut at that level).
	# SIM_HCHIPS="keen,plating": the hero chips in his slots, in order (owned for the run; a shut slot reads empty).
	var sim_sock := OS.get_environment("SIM_SOCKET")
	if sim_sock != "" and Chips.CHIPS.has(sim_sock):
		var srow: Array = Chips.defaults(wl)
		srow[Chips.CHIP_SLOT] = sim_sock
		d["chips"] = {"owned": [sim_sock], "fit": {Arsenal.key(hid, cls): srow}}
		_wkit += " | socket %s (%s)" % [sim_sock, "open" if Chips.slot_open(wl, Chips.CHIP_SLOT) else "SHUT at Lv.%d" % wl]
	var sim_hc := OS.get_environment("SIM_HCHIPS")
	if sim_hc != "":
		var hrow: Array = []
		for p in sim_hc.split(","):
			hrow.append(String(p))
		d["hero_chips"] = {"owned": hrow.duplicate(), "fit": {hid: hrow}}
		_wkit += " | hero chips %s (%d slots at %d stars)" % [sim_hc, HeroChips.slots_for(hid, star), star]
	# SIM_BLV="3,3,3,3" (2026-12-08): force the level of the buildings standing in slots 1-4 (a what-if on any kit)
	if OS.get_environment("SIM_BLV") != "":
		var blv := OS.get_environment("SIM_BLV").split(",")
		for i in mini(blv.size(), Base.SLOTS):
			if String(base.slots[i]) != "":
				base.levels[String(base.slots[i])] = clampi(int(blv[i]), 1, Base.MAX_LEVEL)
	# THE FIRST MINUTES (10 Dec, first_minutes.gd; REVIEW-fm.md). Unset: stage 1 is a save of the new first minutes (no
	# building, the core asleep, no core tap); every later stage as before (the kit's own base, the core lit).
	#   SIM_FM=old   an OLDER save: on stages 1-5 the Shield Generator every base started with stands on pad 1 (the
	#                kit left it out before: its "from" is 5), the core is lit, stage 1 has the old lesson and its rush
	#   SIM_FM=new   a save of the new first minutes; SIM_FIRST=<shield_gen|repair_bay|armory> = the building it chose,
	#                ALONE on pad 1 at Lv.1 from stage 2 on; stage 2 is its lesson fight, later stages have the core lit
	var sim_fm := OS.get_environment("SIM_FM")
	if sim_fm == "old":
		d["fm"] = 0
		if stage <= int(Base.BUILDINGS.shield_gen.from) and not base.levels.has("shield_gen") and String(base.slots[0]) == "":
			base.slots[0] = "shield_gen"
			base.levels["shield_gen"] = 1
	elif sim_fm == "new":
		d["fm"] = 1
		var sim_first := OS.get_environment("SIM_FIRST")
		if stage > 1 and Base.BUILDINGS.has(sim_first):
			base = {"slots": [sim_first, "", "", ""], "levels": {sim_first: 1}}
			d["fm_pick"] = sim_first
			if stage > 2:
				d["core_taught"] = true
	var btxt := _base_write(d, base)
	# the same opening as the old kit line ("hero Lv.n n-star DEF n, weapon Lv.n, ..."), the base in the turrets place
	r_kit = "hero Lv.%d %d-star DEF 1, weapon Lv.%d, %s, pilot Lv.%d, %d coins spare%s" % [hl, star, wl, btxt, plevel, int(w.coins),
		(" (%d saved for his next step)" % int(hero_pot)) if (hl >= Gates.level_cap("hero", star) and star < star_top and hero_pot >= 1.0) else ""] + _wkit
	if today_txt != "":   # (the same opening; the walk's "coins spare" says nothing about this kit)
		r_kit = "hero Lv.%d %d-star DEF 1, weapon Lv.%d, %s, pilot Lv.%d, %s" % [hl, star, wl, btxt, plevel, today_txt] + _wkit

# ---------------------------------------------------------------------------------------------- TODAY'S KIT (c0base)
# SIM_KIT=auto since 2026-12-08 (COMBAT-PLAN.md Pass 0, COMBAT-BASELINE.md): WHAT A REAL PLAYER OF TODAY'S ECONOMY OWNS
# the first time he tries each stage. It is not worked out here any more: it is READ from tools/kits_today.json, which
# tools/dev/economy_check.gd writes (ECON_KITLOG=1 ECON_KITFILE=res://tools/kits_today.json). That script plays a test
# player through the whole game with the game's OWN rules (every price, reward, quest, pod, gift, Patrol, Fuel, door
# and timer is called from the game's code, nothing copied), and notes his hero level and step, weapon level,
# buildings, drone, Research tree, Star Chart, mastery and pilot XP at the moment each stage is first tried.
#   SIM_PLAYER  regular (default) = one sitting a day until the Fuel runs out, an hour at most
#               light             = 20 minutes a day (he meets stages 10-13 a day later, so a little stronger there)
#               regular_rush / light_rush = the same players never held back by their kit: they try every next stage
#                                   at once and are counted as winning it. The WEAKEST kit the economy can leave a
#                                   player with (from about stage 25 on far below the others).
#   SIM_EXTRAS=0  the kit without drone levels, research, Star Chart and mastery (the old kits never had them)
#   SIM_GATES=0   the row exactly as the model wrote it (review, 9 Dec: by default the drone, the Star Chart and Research
#                 are left out until the stage that opens them in the game: Unlocks "drone" 9, "talents" 12, "research" 16)
# Stages 1 and 2 are a brand-new save: Home is quiet until stage 2 is cleared (hub.gd quiet_home), so nothing has been
# claimed or bought (the economy script opens its free pod before the first fight; a real new player cannot).
# Another hero (SIM_HERO) gets the same levels; a hero of a higher grade keeps his own step; the weapon is capped by
# the step as in the game. MAKE THE FILE AGAIN after any change to prices, rewards, income or Fuel:
# tools/dev/combat_baseline.sh kits
# WHY THE WALK WENT (it is still there as SIM_KIT=walk): its income table was measured on 18 November, before the
# income dial (StageData.COIN_PAY: a stage-30 fight pays a third, a stage-60 fight a fifth of it), and it knew only
# stage coins x 1.5: no quests, pods, gifts, trophies, Patrol or shards. So it was about right through stage 13 by
# luck (too rich in stage coins, blind to everything else) and too WEAK from stage 20 on: stage 40 hero 25 / weapon 12 /
# buildings 4-4-3-3 against today's 30 / 13 / 6-6-6-6, stage 60 hero 30 3-star / 16 / 5-4-4-4 against 39 4-star / 18 / 8-8-8-8.
# The other old kit (SIM_KIT=expect / econ) is wrong the other way EARLY: its EARLY table gives hero 20 / weapon 8 at
# stage 12 (the 30 November prices and an early first Trial), where today's player has hero 10-13 / weapon 4-5.
const TODAY_FILE := "res://tools/kits_today.json"
const TODAY_FRESH_TO := 2
static var _today := {}

static func _today_player() -> String:
	return OS.get_environment("SIM_PLAYER") if OS.get_environment("SIM_PLAYER") != "" else "regular"

static func _today_row(stage: int) -> Dictionary:
	if _today.is_empty() and FileAccess.file_exists(TODAY_FILE):
		var all = JSON.parse_string(FileAccess.get_file_as_string(TODAY_FILE))
		if all is Dictionary and all.get("players") is Dictionary:
			_today = all["players"]
	var rows = _today.get(_today_player(), {})
	if not (rows is Dictionary):
		return {}
	var row = rows.get(str(clampi(stage, 1, StageData.MAX_STAGE)), {})
	return row if row is Dictionary else {}

func _next() -> void:
	if b:
		b.queue_free()
		b = null
	if queue.is_empty():
		_summary()
		quit()
		return
	cur = queue.pop_front()
	_write_save(cur[0])
	b = load("res://battle.tscn").instantiate()
	if b.get_script() == null or not b.has_method("_start_stage"):
		push_error("balance_sim: battle.gd failed to load (script error), stopping")
		quit(1)
		return
	root.add_child(b)
	b.auto_on = pilot == "auto"   # AUTO only for the "auto" pilot; every other bot plays in MANUAL
	b.set_process(false)
	b.set_process_input(false)
	_evo_seen = 0
	_fm_at = -1.0
	_evo_locked_said = false
	_sim_bonus = false
	_sim_owed = false
	_dry_snap = 2
	_evo_taken = 0
	_evo_from = {}
	steps = 0
	r = {"stage": cur[0], "won": false, "t": 0.0, "wave": 0, "waves": 0, "hearts_lost": 0.0, "min_hull": 100.0,
		"first_heart_wave": -1, "first_base_wave": -1, "kills": 0, "lvl": 1, "cards": [], "pilot_dmg": 0.0, "turret_dmg": 0.0,
		"hit_bullet": 0, "hit_diver": 0, "base_hits": 0}

func _process(_d: float) -> bool:
	if b == null or not b.is_inside_tree():
		return false
	if steps == 0 and b.waves.is_empty():
		return false   # _ready not run yet
	# the engine switches a node's own _process back ON when its _ready runs, and for the first fight of a
	# sweep that is after _next() switched it off: switched off again here, every frame, so the fight is
	# only ever stepped by this script (it used to be stepped twice a frame in that first fight)
	if b.is_processing():
		b.set_process(false)
		b.set_process_input(false)
	for i in 300:      # 10 s of game time per frame
		if not _step():
			_finish()
			_next()
			return false
	return false

# what-if switches for the evolutions (sim only): SIM_EVO_ONE_IN=2 takes only every second evolution pick
# earned (as if it took six hero cards, not three), SIM_EVO_MAX=n takes at most n in a stage
var _evo_one_in := maxi(int(OS.get_environment("SIM_EVO_ONE_IN")), 1)
var _evo_max := int(OS.get_environment("SIM_EVO_MAX")) if OS.get_environment("SIM_EVO_MAX") != "" else 99
var _evo_seen := 0
var _fm_at := -1.0   # THE FIRST MINUTES: the fight time the core lesson came at (-1 = it did not come)
var _evo_taken := 0
var _pk_lvl := 1
var _pk_log: Array = []
var _pk_t: Array = []     # the fight clock at each card stop (the BL line of _finish)
var _evo_t := -1.0        # the fight clock at the first evolution taken

func _step() -> bool:
	steps += 1
	# SIM_ELEMX=1.2 / 1.0 / 0.9: the same hero and kit as if his element were the one this planet is weak to,
	# neutral, or the old resisted case (Heroes.WEAK_MULT; RESIST_MULT is 1.0 since 2026-12-07, 0.9 kept as a what-if): "what is the right hero worth here?"
	if steps == 1 and OS.get_environment("SIM_ELEMX") != "":
		b._elem_mult = float(OS.get_environment("SIM_ELEMX"))
	if b._supply_open:   # a supply drop: the bot takes the first offer
		b._supply_pick(0)
	if b.picking:
		_pick()
	var hp_before: float = b.pilot_hp
	var hull_before: float = b.hull
	var shield_before: float = b.shield
	if b.paused:
		push_error("balance_sim: battle is paused (briefing/menu), stopping")
		return false
	if b._fm_lesson and b._lesson == 3:
		if _fm_at < 0.0:
			_fm_at = float(b.time_alive)   # (when the lesson came, for the run's "first minutes" line)
		if steps % 9 == 0:   # THE FIRST MINUTES: the lesson's tap (the world waits for it), about a third of a second late; every pilot takes it (afk too: the lesson is not his to refuse)
			b._core_tap()
	if pilot == "dodge" or pilot == "skilled":
		_dodge()
	elif pilot == "human":
		# a player in MANUAL (2026-11-10): finger down, he flies under the bug he wants and fires straight
		# up, and slides away from shots; decides every 0.25 s and misses about one decision in three
		if (steps % 4 == 0) if _sharp else (steps % int(8.0 * _weak) == 0 and randf() > 0.3):
			_manual_decide()
		# his ability: on a crowd or a boss, as soon as it is ready
		if b._ult_t <= 0.0 and b._ability_open() and b.enemies.size() >= 5:
			b._core_tap()   # (CORE TAP merge: one tap on the core fires whatever is ready)
		if b._pulse_t <= 0.0 and b._pulse_open() and b.shield < b.shield_max * 0.6 and b.enemies.size() >= 5:
			b._core_tap()
		b.dragging = true
		if human_x >= 0.0:
			b._drag_by(Vector2(clampf(human_x - b.soldier_pos.x, -SPEED * DT / _weak, SPEED * DT / _weak), 0))
		if _low > 0.0:
			b._drag_by(Vector2(0, clampf(b.BASE_Y - _low - b.soldier_pos.y, -SPEED * DT, SPEED * DT)))
		b._ways_dip(DT)   # FAMILY WAYS: he comes down to clear Hive pickers off the shield, as the autopilot does
		if b._sp_goal_y() >= 0.0:   # SET-PIECES: the swarm ring's gap is at the ring's middle height
			b._drag_by(Vector2(0, clampf(b._sp_goal_y() - b.soldier_pos.y, -SPEED * DT, SPEED * DT)))
	b._process(DT)
	if _wl:
		_wave_log()
	if b.run_level < _pk_lvl or b.time_alive < 1.0:   # a new run: start the pick log over
		_pk_lvl = 1
		_pk_log = []
		_pk_t = []
		_evo_t = -1.0
	if b.run_level > _pk_lvl:   # when each card pick is EARNED (c2a: since the pick bank a level no longer stops the fight at once; the stops are read from the fight itself, below)
		_pk_lvl = b.run_level
		_pk_log.append("%d:%ds/w%d" % [b.run_level - 1, int(b.time_alive), b.wave_index + 1])
	if b.pilot_hp < hp_before:
		r.hearts_lost += hp_before - b.pilot_hp   # HP lost (the column keeps its name)
		if r.first_heart_wave < 0:
			r.first_heart_wave = b.wave_index + 1
	if b.hull < hull_before or b.shield < shield_before:
		r.base_hits += 1
		if r.first_base_wave < 0:
			r.first_base_wave = b.wave_index + 1
	r.min_hull = minf(r.min_hull, b.hull)
	r["min_shield"] = minf(float(r.get("min_shield", 100.0)), 100.0 * b.shield / maxf(b.shield_max, 1.0))
	r["min_hp"] = minf(float(r.get("min_hp", 100.0)), 100.0 * maxf(b.pilot_hp, 0.0) / maxf(b.pilot_hp_max, 1.0))   # the lowest his health got, as a share
	if b.game_over or b.stage_cleared:
		return false
	return b.time_alive < MAX_T

# THE CARD PICKS OF THE TEST PLAYER, rewritten 2026-11-18 for the cards of dev335 (types, five-level
# offensive cards, any three hero cards earn an evolution pick). The old wish list put Aegis and the
# base cards ahead of damage cards it did not know, and fed one card blindly. Now:
# - an evolution pick: his own signature first, then EVO_ORDER, with a lift for one that builds on
#   a card he already holds;
# - a normal pick: every card on offer gets a score = what it is worth (CARD_VALUE: damage cards
#   high, defence low), plus a lift for damage in the first picks of a stage, plus a NEED lift for
#   a defensive card when the hero s health, the shield or the hull is low (nothing heals for free
#   any more), minus a little for each level already held, so he spreads; one more nudge toward a
#   hero card when it is the third one (it brings the evolution pick).
const CARD_VALUE := {
	"heavy_bolts": 9.0, "burst_fire": 9.0, "rapid_pulse": 8.5, "split_shot": 7.5, "full_magazine": 7.5, "arc_tether": 6.0, "target_lock": 5.5, "guard_wing": 5.0, "reflective_barrier": 4.0, "spiked_hull": 3.0, "coolant_vent": 4.0, "field_repairs": 3.5, "low_orbit_care": 3.0, "focus_fire": 7.0,
	"piercing_rounds": 7.0, "chain_spark": 6.5, "killer_instinct": 5.5, "radar_sweep": 5.5, "seeker": 5.5, "frost_rounds": 5.0,
	"drone_barrage": 4.5, "drone_uplink": 4.0, "magnet": 4.0, "nova_burst": 4.0, "reactor_surge": 3.5, "core_overload": 3.0, "mirror_shell": 3.0,
	"aegis": 3.5, "shield_recharge": 3.5, "field_medic": 3.0, "reinforced_hull": 3.0, "shield_surge": 3.0, "stim_pack": 3.0, "second_wind": 3.0,
	"nanobots": 2.5, "plate_up": 2.5, "rich_seam": 1.0, "salvage": 1.0,
}
const HERO_CARD_VALUE := 9.0    # his own five-level card
const EVO_ORDER := ["storm_volley", "railstorm", "thunder_lance", "flak_wall", "gem_barrage", "guardian_wing", "cluster_storm", "afterburner", "prism_shot"]
# SIM_EVO=<id> (2026-11-18): the bot takes THIS evolution at its first evolution pick once the hero has
#   unlocked it (it is handed the card even when the three on offer do not show it, so every run measures
#   it from the same moment: the third hero card), and the picks line says "EVOLVE <id> at ..s/w..".
# SIM_EVO_SKIP=<id,id>: evolutions the bot never takes (a clean "without them" run to compare against).
var _evo_want := OS.get_environment("SIM_EVO")
# SIM_EVO_NONE=1 (REVIEW-q_aim.md): the test player never takes an evolution but KEEPS PICKING: where one is on offer he
# takes the best plain card beside it. (SIM_EVO_MAX=0 is not that test: it closes the pick without any card, and a ready
# evolution sits in every later pick, so that player takes no card at all from then on.)
var _evo_none := OS.get_environment("SIM_EVO_NONE") == "1"
var _aim_follow :=OS.get_environment("SIM_AIM_FOLLOW") == "1"   # (10.i) the test player takes a card of his aimed recipe whenever it is offered
var _evo_skip: Array = Array(OS.get_environment("SIM_EVO_SKIP").split(",", false))
var _evo_locked_said := false
# SIM_EVO_FORCE=1: SIM_EVO is taken even when the hero s level has not unlocked it yet (to measure it at any stage)
var _evo_force := OS.get_environment("SIM_EVO_FORCE") == "1"
const EARLY_PICKS := 4          # "early in a stage": damage first

# for the "damage:" line of a run (who did the damage): all the damage dealt so far, and what had been
# dealt when each evolution was taken
var _evo_from := {}

func _dmg_all() -> float:
	var t := 0.0
	for k in b._dmg_by:
		t += float(b._dmg_by[k])
	return t

func _evo_score(id: String) -> float:
	var v := 10.0 if id.begins_with("sig_") else 8.0 - float(maxi(EVO_ORDER.find(id), 0))
	var off := String(Cards.FUSIONS[id].parts[0])
	if int(b.card_levels.get(off, 0)) > 0:   # it builds on a card he holds
		v += 2.0 + 0.5 * int(b.card_levels.get(off, 0))
	if id == "guardian_wing" and b.shield < b.shield_max * 0.4:
		v += 3.0
	return v

func _card_score(id: String) -> float:
	if not Cards.CARDS.has(id):
		return 0.0
	var lv := int(b.card_levels.get(id, 0))
	var v := HERO_CARD_VALUE if id == Cards.hero_card(b._hero_id) else float(CARD_VALUE.get(id, 3.0))
	var hp: float = b.pilot_hp / maxf(b.pilot_hp_max, 1.0)
	var sh: float = b.shield / maxf(b.shield_max, 1.0)
	var hu: float = b.hull / maxf(b.hull_max, 1.0)
	var left := 1.0 - float(b.wave_index) / maxf(float(b.waves.size()), 1.0)   # how much of the stage is still to come
	var need_hp := clampf((0.8 - hp) / 0.5, 0.0, 1.0)      # 0 above 80% health, 1 at 30% and under
	var need_sh := clampf((0.6 - sh) / 0.5, 0.0, 1.0)      # 0 above 60% shield, 1 at 10% and under
	var need_hu := clampf((1.0 - hu) / 0.5, 0.0, 1.0)      # the hull only loses points once the shield is gone
	match id:
		"field_medic": v += 10.0 * need_hp * (0.4 + 0.6 * left)    # slow healing: worth most with a long way to go
		"aegis", "stim_pack": v += 9.0 * need_hp                   # health back now
		"second_wind": v += 6.0 * need_hp
		"reinforced_hull": v += 9.0 * maxf(need_sh, need_hu)       # repaired now
		"shield_surge": v += 9.0 * need_sh
		"shield_recharge": v += 10.0 * need_sh * (0.4 + 0.6 * left)
		"nanobots", "plate_up": v += 9.0 * need_hu
	if Cards.type_of(id) != "def" and v >= 5.0 and r.cards.size() < EARLY_PICKS:
		v += 2.0   # firepower first: his weakest minutes meet the full stream of bugs
	v -= 0.6 * lv   # spread
	if int(Cards.CARDS[id].max) >= 5 and lv == int(Cards.CARDS[id].max) - 1:
		v += 2.0    # the next pick is its top level
	if Cards.evolves_to(id) != "" and Cards.unlock_level(Cards.evolves_to(id)) <= b._hero_lv and not b.card_levels.has(Cards.evolves_to(id)):
		v += 1.0 + 1.2 * lv   # a main card: at its top level (and its partner once) its evolution is offered; once started he
								# drives it to the top (it outweighs the spread above): what the partner badge teaches (2026-12-02)
	if Cards.partner_for(id, b.card_levels) != "" and lv == 0:
		v += 2.5    # the partner of a main card held: one level of it is all the evolution needs
	if _aim_follow and Cards.aim_needs(id, String(b._aim), b.card_levels) and Cards.within_reach(String(b._aim), String(b._hero_id), int(b._hero_lv)):
		v += 6.0    # (SIM_AIM_FOLLOW) a card of the recipe he aims for: he takes it
	return v

# BUILDING CARDS (dev338: the base is built during the fight). "bld:<id>" places a building the
# save owns on a free pod (a free pick: another one follows at once) or strengthens the one that
# stands; "bevo:<id>" is a building evolution (any three building cards earn one).
const BLD_VALUE := {"armory": 7.0, "repair_bay": 4.0, "shield_gen": 3.5, "medbay": 3.5, "plating": 3.0}

# [need_hp, need_sh, need_hu]: 0 = fine, 1 = urgent
func _needs() -> Array:
	var hp: float = b.pilot_hp / maxf(b.pilot_hp_max, 1.0)
	var sh: float = b.shield / maxf(b.shield_max, 1.0)
	var hu: float = b.hull / maxf(b.hull_max, 1.0)
	return [clampf((0.8 - hp) / 0.5, 0.0, 1.0), clampf((0.6 - sh) / 0.5, 0.0, 1.0), clampf((1.0 - hu) / 0.5, 0.0, 1.0)]

func _bld_score(cid: String) -> float:
	var id := Cards.bld_id(cid)
	var n := int(b.card_levels.get(cid, 0))
	if n == 0 and not Cards.is_bevo(cid):
		return 100.0   # a new building for a free pod: always, it costs no hero card
	var nd := _needs()
	var v := float(BLD_VALUE.get(id, 3.0))
	match id:
		"shield_gen": v += 9.0 * float(nd[1])
		"repair_bay": v += 6.0 * maxf(float(nd[1]), float(nd[2]))
		"medbay": v += 8.0 * float(nd[0])
		"plating": v += 8.0 * float(nd[2])
	if Cards.is_bevo(cid):
		return v
	if n == Cards.BLD_MAX - 1:
		v += 1.5   # its last upgrade brings its special
	return v

# The fight draws the three cards itself when a pick opens, and that draw uses up two things: the
# "hero cards only" rule after a new building (_bld_bonus) and the count of picks without a
# building on offer (_bld_dry). The test player draws again to see an offer, so both are put
# back first; without this a new building would cost a hero card and the first pick of a stage
# would not bring a building.
var _sim_bonus := false   # the last card taken was a new building: this pick is hero cards only
var _sim_owed := false    # this pick opened inside the last one (an evolution, the pick after a building)
var _dry_snap := 2

func _pick() -> void:
	_sim_bonus = false
	_sim_owed = false
	var offer: Array = b._offer()
	var best: String = offer[0]
	var top := -1e9
	var evo := false
	var hero_evo := false
	for id in offer:
		if Cards.is_evo(id) and not (_evo_none and Cards.FUSIONS.has(id)):
			evo = true
		if Cards.FUSIONS.has(id) and not _evo_none:
			hero_evo = true
	for id in offer:
		var s := -1.0
		if Cards.FUSIONS.has(id):
			s = -2.0 if _evo_none else (-0.5 if _evo_skip.has(id) else _evo_score(id))
		elif Cards.is_bevo(id) or Cards.is_bld(id):
			s = _bld_score(id) if (Cards.is_bevo(id) or not evo) else -1.0
		elif not evo:
			s = _card_score(id)
		if s > top:
			top = s
			best = id
	if hero_evo and _evo_want != "" and (Cards.evos_open(b._hero_id, b._hero_lv, b.card_levels, b._drone_on).has(_evo_want) or (_evo_force and not b.card_levels.has(_evo_want))):
		best = _evo_want
	elif hero_evo and _evo_want != "" and not b.card_levels.has(_evo_want) and not _evo_locked_said:
		_evo_locked_said = true
		_pk_log.append("(%s not open: hero Lv.%d, needs Lv.%d)" % [_evo_want, b._hero_lv, Cards.unlock_level(_evo_want)])
	if hero_evo:   # the what-if switches SIM_EVO_ONE_IN / SIM_EVO_MAX: this evolution pick is passed over, as if it had not been earned
		_evo_seen += 1
		if _evo_seen % _evo_one_in != 0 or _evo_taken >= _evo_max:
			b._evo_due = maxi(b._evo_due - 1, 0)
			b._card_panel.visible = false
			b.picking = false
			b._owed_pick()
			_sim_owed = b.picking
			return
		_evo_taken += 1
	if _pick_mode == "auto":   # c2a: the card AUTO takes by itself when nobody picks (battle.gd c2a_choice): "is AUTO's own pick stronger than a player's?"
		best = String(b.c2a_choice(offer, b.card_levels, b._hero_id, b._hero_lv))
	if Cards.is_evo(best):
		_pk_log.append("EVOLVE %s at %ds/w%d" % [best, int(b.time_alive), b.wave_index + 1])
		if _evo_t < 0.0:
			_evo_t = float(b.time_alive)
		_evo_from[best] = _dmg_all()   # (for the "damage:" line only) the damage dealt before it was taken
	if _pick_mode == "dmg" and not Cards.is_evo(best) and top < 100.0:
		var di := 99
		for id in offer:
			var dk := DMG_FIRST.find(id)
			if dk >= 0 and dk < di:
				di = dk
				best = id
	r.cards.append(best)
	_sim_bonus = Cards.is_bld(best) and int(b.card_levels.get(best, 0)) == 0
	b._pick_card(best)
	_sim_owed = b.picking

# A human-ish player: lets auto-aim work, and when an enemy shot or a diving bug will
# come close in the next 0.7 s, puts a finger down and slides sideways to the safest
# spot (firing straight up while dragging), then lifts the finger again. When nothing
# is coming, it drags over to gems that are close.
const SPEED := 420.0     # how fast a thumb slides him (px/s)
const SAFE := 30.0       # how close a shot may pass (his hit size is 14)

func _threat_dist(p0: Vector2, target_x: float) -> float:
	# smallest distance between him (sliding toward target_x) and any shot or diving bug
	var worst := 9999.0
	for k in 15:
		var t := 0.05 * k
		var px := move_toward(p0.x, target_x, SPEED * t)
		var p := Vector2(px, p0.y)
		for s in b._strikes:   # a planet hazard about to land
			if float(s.t) < 1.3:
				worst = minf(worst, p.distance_to(s.pos) - b.STRIKE_R + 24.0)
		for eb in b.enemy_bullets:
			if String(eb.get("kind", "")) == "lob":   # ENEMY STYLES: a lob hurts only where it lands (its shadow ring): a mark, not a straight shot
				worst = minf(worst, b._lob_threat(p, k, eb.to, float(eb.lT) - float(eb.lt)))
				continue
			if String(eb.get("kind", "")) == "msl" and float(eb.get("fuel", 0.0)) <= 0.0:
				continue   # HOMING MISSILES: a tumbling one is harmless (a live one is a shot like any other, a little bigger)
			var ebp: Vector2 = eb.pos + eb.vel * t
			if String(eb.get("kind", "")) == "msl":
				worst = minf(worst, ebp.distance_to(p) - b.MSL_AI_OFF)
				continue
			if String(eb.get("kind", "")) == "crescent":   # the Monolith's crescent is CRES_W wide, not a point: he flew straight into it at stage 40
				worst = minf(worst, Vector2(maxf(absf(ebp.x - p.x) - b.CRES_W * 0.5, 0.0), ebp.y - p.y).length())
				continue
			worst = minf(worst, ebp.distance_to(p))
		worst = minf(worst, b._ways_threat(p, t))   # FAMILY WAYS: a Nimbus about to strike
		worst = minf(worst, b._thorn_threat(p, t))   # a Thornwing's wall of poison: be in its gap
		worst = minf(worst, b._spot_threat(p, k))   # SPOTTERS: a target circle about to land
		worst = minf(worst, b._sp_threat(p, k))   # SET-PIECES: the ring's Scouts, a meteor lane's circle, a beam
		for m in b._boss_marks():   # a boss's target mark that has stopped following him: the shot is coming there
			worst = minf(worst, p.distance_to(m) - b.BOSS_MARK_R)
		for e in b.enemies:
			if b._ai_diver(e) and e.state != "fly":   # (any family's diver with the ENEMY STYLES on, as the autopilot)
				worst = minf(worst, (e.pos + e.vel * t).distance_to(p) - 8.0)
			elif e.type != "hive_mother":
				worst = minf(worst, (e.pos + e.vel * t).distance_to(p) - 6.0)
	return worst

func _dodge() -> void:
	var p: Vector2 = b.soldier_pos
	var here := _threat_dist(p, p.x)
	var safe: float = 24.0 if pilot != "dodge" else SAFE
	if here < safe:
		var best_x := p.x
		var best_d := here
		for i in range(-10, 11):
			var tx := clampf(p.x + i * 18.0, 30.0, b.FIELD_W - 30.0)
			# prefer small moves and the middle of the screen a little
			var d := _threat_dist(p, tx) - absf(tx - p.x) * 0.02 - absf(tx - b.FIELD_W * 0.5) * 0.01
			if d > best_d:
				best_d = d
				best_x = tx
		b.dragging = true
		b._drag_by(Vector2(clampf(best_x - p.x, -SPEED * DT, SPEED * DT), 0))
		return
	# safe: go and get a gem that is close and above the base (moving means a finger on
	# the screen, so auto-aim pauses), as long as no shot is anywhere near
	var best: Variant = null
	var bd := 150.0
	if here > 90.0 and pilot == "dodge":
		for g in b.gems:
			var dg: float = g.pos.distance_to(p)
			if dg < bd and g.pos.y < b.BASE_Y - 90.0:
				bd = dg
				best = g.pos
	if best != null and bd > 12.0:
		b.dragging = true
		b._drag_by((best - p).limit_length(360.0 * DT))
	else:
		b.dragging = false

func _manual_decide() -> void:
	var p: Vector2 = b.soldier_pos
	var here := _threat_dist(p, p.x)
	human_x = -1.0
	_mode = "idle"
	if here < 24.0:
		_mode = "dodge"
		var best_d := here
		for i in range(-10, 11):
			var tx := clampf(p.x + i * 18.0, 30.0, b.FIELD_W - 30.0)
			var d := _threat_dist(p, tx) - absf(tx - p.x) * 0.02 - absf(tx - b.FIELD_W * 0.5) * 0.01
			if d > best_d:
				best_d = d
				human_x = tx
				_mode = "hunt"
		return
	if b._sp_goal_x() >= 0.0:   # SET-PIECES: the swarm ring: out to the gap's side, as the autopilot
		human_x = b._sp_goal_x()
		_mode = "ring"
		return
	# the bug to line up on: the lowest one, the near ones first
	var best_s := -1e9
	var speed: float = float(b.WEAPONS[b.weapon_id].speed)
	for e in b.enemies:
		if e.pos.y < 100.0 or e.pos.y > p.y - 20.0:
			continue
		var s: float = b._hunt_y(e) - absf(e.pos.x - p.x) * 0.6   # (ENEMY STYLES: a bolt being pulled to a machine first, as the autopilot)
		if s > best_s:
			var tx: float = clampf(e.pos.x + e.vel.x * ((p.y - e.pos.y) / speed), 30.0, b.FIELD_W - 30.0)
			if _threat_dist(p, tx) >= 24.0:
				best_s = s
				human_x = tx
				_mode = "hunt"

func _finish() -> void:
	if _wl:
		_wave_flush()
		print("RUN stage %d run %d %s cards %s" % [cur[0], cur[1], "WIN" if b.stage_cleared else ("hp" if b.pilot_hp <= 0.0 else "hull"), ",".join(r.cards)])
		_w = {}
	r.won = b.stage_cleared
	r.t = b.time_alive
	r.wave = b.wave_index + (0 if b.stage_cleared else 1)
	r.waves = b.waves.size()
	r.kills = b.kills
	r.lvl = b.run_level
	print("    picks (n:time/wave): " + " ".join(_pk_log))
	if OS.get_environment("SIM_CARDS") == "1":
		print("    cards held: ", b.card_levels, "  hero Lv.", b._hero_lv, "  ready: ", Cards.evos_ready(b._hero_id, b._hero_lv, b.card_levels, b._drone_on), "  open: ", Cards.evos_open(b._hero_id, b._hero_lv, b.card_levels, b._drone_on))
	r.pilot_dmg = b.stat_pilot_dmg
	r.turret_dmg = b.stat_turret_dmg
	if b.stat_special_dmg > 0.0:
		print("    specialty: %.1f%% of the hero damage" % (100.0 * b.stat_special_dmg / maxf(b.stat_pilot_dmg, 0.001)))
	r.hit_bullet = b.stat_hit_bullet
	r.hit_diver = b.stat_hit_diver
	r.pxp = b._xp_gain
	var why := "WIN" if r.won else ("hp" if b.pilot_hp <= 0.0 else ("hull" if b.hull <= 0.0 else "timeout"))
	r["why"] = why
	if why == "timeout":   # what was left on screen (a stuck bug shows up here)
		for e in b.enemies:
			print("  left: %s %s at %s hp %.1f/%.1f state %s shield %.1f queue %d" % [e.type, e.get("variant", "-"), str(Vector2(e.pos).round()), e.hp, e.hp_max, e.state, float(e.get("shield_hp", 0.0)), b.wave_queue.size()])
	print(("[%s] " % r_kit if kit_auto else "") + "stage %2d run %d  %-7s wave %2d/%2d  %5.0fs  hp lost %3.0f (shots %d, divers %d)  hull min %3.0f  first heart w%s base w%s  kills %3d  lvl %2d  pilot %3.0f%%  cards %s" % [
		r.stage, cur[1], why, r.wave, r.waves, r.t, r.hearts_lost, r.hit_bullet, r.hit_diver, r.min_hull,
		str(r.first_heart_wave), str(r.first_base_wave), r.kills, r.lvl,
		100.0 * r.pilot_dmg / maxf(r.pilot_dmg + r.turret_dmg, 0.001), ",".join(r.cards.slice(0, 6))])
	print("    shield min %3.0f%%  hero health min %3.0f%%  runners caught %d, hits on the base %d, most on screen %d" % [float(r.get("min_shield", 100.0)), float(r.get("min_hp", 100.0)), b._runners_caught, r.base_hits, b.stat_peak])
	if OS.get_environment("SIM_FM") != "":   # THE FIRST MINUTES: did the core lesson come in this fight and when; what was left of the base
		var fm_txt := ("at %.0fs" % _fm_at) if _fm_at >= 0.0 else ("none (no building)" if float(b._fm_sleep) > 0.5 else ("none" if bool(b._fm_off) else "not due"))
		print("    FM lesson %s; core lit at the end: %s; hull left %3.0f%%, shield left %3.0f%%" % [fm_txt, "no" if bool(b._fm_off) else "yes", 100.0 * float(b.hull) / maxf(float(b.hull_max), 1.0), 100.0 * float(b.shield) / maxf(float(b.shield_max), 1.0)])
	# ONE LINE A FIGHT FOR THE COMBAT BASELINE (c0base, tools/dev/combat_baseline.sh reads only these): stage, run,
	# how it ended (WIN / hull = the base fell / hp = the hero fell / timeout = the sim's own limit), seconds, wave
	# reached / waves, card stops, seconds to the first stop, the longest and the shortest gap between two stops,
	# stops in the first 30 s, seconds to the first evolution (-1 = none), most bugs on screen, lowest hull %, lowest hero health %
	var gap_min := -1.0
	var gap_max := -1.0
	var early := 0
	_pk_t = b.c2a_stop_t.duplicate()   # c2a: the card STOPS, from the fight's own count (a stop may hold several picks)
	for i in _pk_t.size():
		if float(_pk_t[i]) <= 30.0:
			early += 1
		if i > 0:
			var g := float(_pk_t[i]) - float(_pk_t[i - 1])
			gap_min = g if gap_min < 0.0 else minf(gap_min, g)
			gap_max = maxf(gap_max, g)
	# (c2a: three more at the end: cards offered through stops, picks still banked when the fight ended, the most picks one stop held)
	print("BL %d %d %s %.0f %d %d %d %.0f %.1f %.1f %d %.0f %d %.0f %.0f %d %d %d" % [int(r.stage), int(cur[1]), why, float(r.t), int(r.wave), int(r.waves), _pk_t.size(),
		float(_pk_t[0]) if not _pk_t.is_empty() else -1.0, gap_min, gap_max, early, _evo_t, int(b.stat_peak), float(r.min_hull), float(r.get("min_hp", 100.0)),
		int(b.c2a_cards), int(b._c2a_bank), int(b.c2a_most)])
	print("    untouched: the hero lost %.1f%% of his health in all (battle _hp_lost / pilot_hp_max)" % (100.0 * float(b._hp_lost) / maxf(b.pilot_hp_max, 1.0)))   # (the third star / mission step: LONGEVITY-MAP.md item 3)
	print("    ways: %s" % str(b._ways_n))   # FAMILY WAYS: how often each family habit happened
	r["ways"] = Dictionary(b._ways_n).duplicate()   # (ENEMY STYLES: their counters averaged in the summary)
	if int(b.stat_thorn.get("fans", 0)) + int(b.stat_thorn.get("walls", 0)) > 0:
		print("    thornwing: %s" % str(b.stat_thorn))   # the Hive mini-boss: fans thrown, walls breathed, walls that caught him
	if b.esc_sent > 0:
		print("    escorts: %d sent, %d shot down, %d dived into him, card picks during the boss %d" % [b.esc_sent, b.esc_killed, b.esc_hits, b.esc_picks])   # BOSS ESCORTS (REVIEW-escorts.md)
	var sb: Dictionary = b.stat_boss   # the boss fight itself (battle.gd _boss_stat, REVIEW-bosses.md)
	if not sb.is_empty():
		print("    boss %s%s: %s after %.0fs in the fight (weak point open %.0fs); meanwhile the hero lost %.0f%% of his health and the base %.0f%% of shield + hull; lowest then: hero %.0f%%, shield %.0f%%" % [
			"young " if bool(sb.mini) and String(sb.id) == "hive_mother" else "", String(sb.id), "DOWN" if bool(sb.dead) else "still alive", float(sb.secs), float(sb.weak),
			100.0 * float(sb.hero) / maxf(b.pilot_hp_max, 1.0), 100.0 * float(sb.base) / maxf(b.shield_max + b.hull_max, 1.0), 100.0 * float(sb.min_hp), 100.0 * float(sb.min_shield)])
		r["boss"] = {"secs": float(sb.secs), "dead": bool(sb.dead), "hero": 100.0 * float(sb.hero) / maxf(b.pilot_hp_max, 1.0), "base": 100.0 * float(sb.base) / maxf(b.shield_max + b.hull_max, 1.0),
			"min_hp": 100.0 * float(sb.min_hp), "min_shield": 100.0 * float(sb.min_shield)}
		# BOSS PACE (2026-12-02, REVIEW-sparks-nyx.md): a fight lost at the boss says nothing of how far he got, so the
		# share of her health taken is printed too, and the time a whole kill would have taken at that pace
		var left := 0.0
		if not bool(sb.dead):
			for e in b.enemies:
				if int(e.id) == int(sb.eid):
					left = clampf(float(e.hp) / maxf(float(e.hp_max), 1.0), 0.0, 1.0)
		var pace := float(sb.secs) / maxf(1.0 - left, 0.01)
		print("    boss pace: %.0f%% of her health taken in %.0fs = a whole kill in about %.0fs" % [100.0 * (1.0 - left), float(sb.secs), pace])
		r["boss"]["pace"] = pace
	# WHO DID THE DAMAGE (2026-11-25, REVIEW-evolutions.md; battle _dmg_by = the list of the end screen). Each
	# evolution of this fight: what it did itself as a share of ALL the damage dealt, "+ n%" = what its plain
	# numbers added to the hero s and the drone s own shots (battle _dmg_lift), and in brackets both together
	# as a share of the damage dealt since it was taken.
	var d_all := maxf(_dmg_all(), 0.001)
	var d_bits: Array = []
	r["evo_share"] = {}
	for c in r.cards:
		if not Cards.FUSIONS.has(c):
			continue
		var d_own: float = float(b._dmg_by.get(c, 0.0))
		var d_lift: float = float(b._dmg_lift.get(c, 0.0))
		var d_since: float = maxf(d_all - float(_evo_from.get(c, 0.0)), 0.001)
		d_bits.append("%s %.1f%%%s (%.1f%% since taken)" % [c, 100.0 * d_own / d_all, (" + %.1f%%" % (100.0 * d_lift / d_all)) if d_lift > 0.0 else "", 100.0 * (d_own + d_lift) / d_since])
		r.evo_share[c] = [100.0 * d_own / d_all, 100.0 * d_lift / d_all, 100.0 * (d_own + d_lift) / d_since]
	print("    damage: %s  | all %d in %ds: hero %.1f%%, drone %.1f%%, base %.1f%%%s" % [", ".join(d_bits) if not d_bits.is_empty() else "no evolution", int(d_all), int(b.time_alive),
		100.0 * float(b._dmg_by.get("hero", 0.0)) / d_all, 100.0 * float(b._dmg_by.get("drone", 0.0)) / d_all, 100.0 * float(b._dmg_by.get("base", 0.0)) / d_all,
		(("  | the void ring gave back %d health (%.0f%% of his full health)" % [int(b._sig_fed), 100.0 * b._sig_fed / maxf(b.pilot_hp_max, 1.0)]) if b._sig_fed > 0.0 else "")
		+ (("  | the ice shell stopped %d hits" % int(b._sigp_blocked)) if int(b._sigp_blocked) > 0 else "")])   # (Tundra's signature power, 2026-12-04)
	r["kit"] = r_kit
	r["built"] = b._base_slots.filter(func(sid): return String(sid) != "").size()   # buildings standing at the end
	r["evos"] = 0
	r["picks"] = r.cards.size()
	r["aim"] = String(b._aim)
	r["aim_got"] = String(b._aim) != "" and r.cards.has(String(b._aim))
	for c in r.cards:
		if Cards.FUSIONS.has(c):
			r.evos += 1
		if Cards.is_bevo(c):
			r["bevos"] = int(r.get("bevos", 0)) + 1
		if Cards.is_bld(c):
			r["bcards"] = int(r.get("bcards", 0)) + 1
	# what the stage paid (the save the fight wrote, against what the sim put in it): the income
	# table INCOME below was measured from these lines
	var after := _read_sim_save()
	var pa: Dictionary = after.get("parts", {}) if after.get("parts") is Dictionary else {}
	print("    earned: coins %d, alloy %d, cell %d, core %d, pilot XP %d" % [int(after.get("coins", 0)) - _coins_in, int(pa.get("alloy", 0)) - int(_parts_in.get("alloy", 0)),
		int(pa.get("cell", 0)) - int(_parts_in.get("cell", 0)), int(pa.get("core", 0)) - int(_parts_in.get("core", 0)), int(r.pxp)])
	if not results.has(r.stage):
		results[r.stage] = []
	results[r.stage].append(r)

const STYLE_KEYS := ["stinger_stops", "lobs", "clutches", "pickers", "pecks", "rebuilds", "bursts", "darts"]

func _summary() -> void:
	print("\nSUMMARY pilot=%s" % pilot)
	print("stage  win  avg time  avg wave  hp lost  hull min  pilot dmg share  pilot XP  (sum of wins, level)")
	var total_xp := 0.0
	for st in stages:
		var rs: Array = results.get(st, [])
		if rs.is_empty():
			continue
		var w := 0; var t := 0.0; var wv := 0.0; var hl := 0.0; var hm := 0.0; var ps := 0.0; var px := 0.0; var pw := 0
		for x in rs:
			w += 1 if x.won else 0
			t += x.t; wv += x.wave; hl += x.hearts_lost; hm += x.min_hull
			ps += x.pilot_dmg / maxf(x.pilot_dmg + x.turret_dmg, 0.001)
			if x.won:
				px += x.pxp
				pw += 1
		var n := float(rs.size())
		# pilot XP of a winning run here, and the running total for a player who wins each stage once
		var avg_xp := px / maxf(pw, 1)
		total_xp += avg_xp
		print("%5d  %d/%d  %7.0fs  %4.1f/%-3d  %11.1f  %8.0f  %14.0f%%  %8.0f  (%5.0f, Lv %d)" % [st, w, rs.size(), t / n, wv / n, rs[0].waves, hl / n, hm / n, 100.0 * ps / n, avg_xp, total_xp, Turrets.pilot_level(int(total_xp))])
		var sm := 0.0; var sw := 100.0; var hw := 100.0; var ev := 0.0; var lh := 0; var lb := 0
		var hm2 := 0.0; var hw2 := 100.0
		var bc := 0.0; var be := 0.0; var bs := 0.0
		for x in rs:
			sm += float(x.get("min_shield", 100.0)); sw = minf(sw, float(x.get("min_shield", 100.0))); hw = minf(hw, x.min_hull); ev += float(x.get("evos", 0))
			hm2 += float(x.get("min_hp", 100.0)); hw2 = minf(hw2, float(x.get("min_hp", 100.0)))
			bc += float(x.get("bcards", 0)); be += float(x.get("bevos", 0)); bs += float(x.get("built", 0))
			lh += 1 if String(x.get("why", "")) == "hp" else 0
			lb += 1 if String(x.get("why", "")) == "hull" else 0
		var sty: Array = []   # ENEMY STYLES (ENEMY-VARIETY-PLAN.md): how often each new move happened, a run on average
		for sk in STYLE_KEYS:
			var sn := 0.0
			for x in rs:
				sn += float(Dictionary(x.get("ways", {})).get(sk, 0))
			if sn > 0.0:
				sty.append("%s %.1f" % [sk, sn / n])
		if not sty.is_empty():
			print("       styles avg: " + ", ".join(sty))
		print("       shield min avg %3.0f%% (worst %3.0f%%)  hull worst %3.0f  hero health min avg %3.0f%% (worst %3.0f%%)  evolutions avg %.1f  buildings built avg %.1f, building cards %.1f, building evolutions %.1f  lost: hero %d, base %d  kit: %s" % [sm / n, sw, hw, hm2 / n, hw2, ev / n, bs / n, bc / n, be / n, lh, lb, String(rs[0].get("kit", ""))])
		# AIM FOR THIS (10.i) and the fights without any evolution (REVIEW-q_aim.md)
		var a_n := 0; var a_w := 0; var z_n := 0; var z_w := 0; var pk := 0.0
		for x in rs:
			pk += float(x.get("picks", 0))
			if bool(x.get("aim_got", false)):
				a_n += 1
				a_w += 1 if x.won else 0
			if int(x.get("evos", 0)) == 0:
				z_n += 1
				z_w += 1 if x.won else 0
		var a_id := String(rs[0].get("aim", ""))
		print("       picks avg %.1f  no evolution at all: %d of %d runs (won %d of them)  aim %s (x%.2f%s): taken in %d runs (won %d of them)" % [pk / n, z_n, rs.size(), z_w, a_id if a_id != "" else "none", Cards.AIM_W, ", followed" if _aim_follow else "", a_n, a_w])
		var bn := 0; var bsec := 0.0; var bdead := 0; var bhero := 0.0; var bbase := 0.0; var bmh := 0.0; var bms := 0.0   # the boss fight itself (REVIEW-bosses.md)
		for x in rs:
			if x.has("boss"):
				bn += 1; bsec += float(x.boss.secs); bdead += 1 if bool(x.boss.dead) else 0; bhero += float(x.boss.hero); bbase += float(x.boss.base)
				bmh += float(x.boss.min_hp); bms += float(x.boss.min_shield)
		if bn > 0:
			print("       BOSS reached in %d of %d runs, beaten %d; in the fight avg %.0fs; meanwhile hero lost avg %.0f%% of his health, base avg %.0f%% of shield + hull; lowest then avg: hero %.0f%%, shield %.0f%%" % [bn, rs.size(), bdead, bsec / bn, bhero / bn, bbase / bn, bmh / bn, bms / bn])
			var paces: Array = []   # the time a whole kill takes at the pace he had (fights of 30 s or more: a shorter one says little)
			for x in rs:
				if x.has("boss") and float(x.boss.secs) >= 30.0:
					paces.append(float(x.boss.get("pace", x.boss.secs)))
			if not paces.is_empty():
				paces.sort()
				var pm: float = (float(paces[int((paces.size() - 1) / 2.0)]) + float(paces[int(paces.size() / 2.0)])) * 0.5
				print("       BOSS PACE a whole kill in: median %.0fs (fastest %.0fs, slowest %.0fs, %d fights)" % [pm, float(paces[0]), float(paces[-1]), paces.size()])
		# who did the damage, averaged over the runs in which each evolution was taken (see the "damage:" line of a run)
		var es := {}
		for x in rs:
			var sh: Dictionary = x.get("evo_share", {})
			for c in sh:
				if not es.has(c):
					es[c] = [0.0, 0.0, 0.0, 0]
				for i in 3:
					es[c][i] += float(sh[c][i])
				es[c][3] += 1
		var eb: Array = []
		for c in es:
			var en := float(es[c][3])
			eb.append("%s %.1f%% + %.1f%% = %.1f%% (%.1f%% since taken, %d runs)" % [c, es[c][0] / en, es[c][1] / en, (es[c][0] + es[c][1]) / en, es[c][2] / en, int(es[c][3])])
		if not eb.is_empty():
			print("       damage share avg: " + "   ".join(eb))

# ---- per-wave log (SIM_WAVELOG=1), written for REVIEW-base-collapse.md: what arrived in each wave,
# how fast the hero dealt with it, where he stood, and what the base and he had left at its end.
# The "base:" part needs the dbg_base counter in battle.gd (not in the game by default): without
# it that part is simply empty.
func _wave_reset() -> void:
	_w = {"w": b.wave_index, "t0": b.time_alive, "k0": b.kills, "d0": b.stat_pilot_dmg, "n": 0, "sx": 0.0, "sxx": 0.0,
		"lost": 0, "pot": 0.0, "dodge": 0, "hunt": 0, "idle": 0, "en": 0, "off": 0.0, "offn": 0, "hp_in": 0.0, "bugs": 0, "run": 0, "low": 0,
		"dr0": float(b.get("dbg_drain")) if b.get("dbg_drain") != null else 0.0, "rc0": b._runners_caught, "hb0": b.stat_hit_bullet, "hd0": b.stat_hit_diver}

func _wave_log() -> void:
	if _w.is_empty():
		_w_seen = {}
		_wave_reset()
	if b.wave_index != int(_w.w) and not (b.game_over or b.stage_cleared):
		_wave_flush()
		_wave_reset()
	var p: Vector2 = b.soldier_pos
	for g in b.gems:   # XP gems about to blink out uncollected
		if not g.get("coin", false) and float(g.life) <= DT * 1.01 and b._vacuum_t <= 0.0:
			_w.lost += 1
			pass
	var wp: Dictionary = b._weapon()
	_w.pot += float(wp.damage) * b.damage_mult * (1.0 + (2.0 / float(wp.charge) if int(wp.get("charge", 0)) > 0 else 0.0)) / (float(wp.interval) / b.fire_rate_mult) * DT
	_w.n += 1
	_w.sx += p.x
	_w.sxx += p.x * p.x
	_w[_mode] += 1
	_w.en += b.enemies.size()
	var low_y := -1.0
	var low_x := 0.0
	var near := false
	for e in b.enemies:
		if not _w_seen.has(e.id):
			_w_seen[e.id] = true
			_w.hp_in += float(e.hp_max)
			_w.bugs += 1
			if e.has("runner"):
				_w.run += 1
		if e.pos.y > b.BASE_Y - 260.0 and String(e.type) != "crate":
			near = true
		if e.pos.y > low_y and e.pos.y > 100.0 and e.pos.y < p.y - 20.0 and String(e.type) != "crate":
			low_y = e.pos.y
			low_x = e.pos.x
	if near:
		_w.low += 1
	if low_y >= 0.0:
		_w.off += absf(low_x - p.x)
		_w.offn += 1

func _wave_flush() -> void:
	if _w.is_empty() or int(_w.n) == 0:
		return
	var n := float(_w.n)
	var dur: float = maxf(b.time_alive - float(_w.t0), 0.01)
	var mx: float = float(_w.sx) / n
	var base := ""
	var dbg: Variant = b.get("dbg_base")
	if dbg != null:
		for k in dbg:
			if String(k).begins_with("%d|" % (int(_w.w) + 1)):
				base += " %s=%dx/%.0f" % [String(k).get_slice("|", 1), int(dbg[k][0]), float(dbg[k][1])]
		var dr: float = float(b.get("dbg_drain")) - float(_w.dr0)
		if dr > 0.05:
			base += " wrecker_drain=%.0f" % dr
	print("WV st %d run %d w %d/%d kind %s dur %.0f kills %d dps %.1f hp_in %.0f bugs %d runners %d caught %d meanx %.0f sdx %.0f dodge %.0f hunt %.0f idle %.0f en %.1f off %.0f near %.0f shield %.0f hull %.0f hp %.0f herohits %d+%d lvl %d xplost %d potdps %.1f | base:%s" % [
		cur[0], cur[1], int(_w.w) + 1, b.waves.size(), (String(b._wave_kind_for(int(_w.w))) if String(b._wave_kind_for(int(_w.w))) != "" else "-"), dur,
		b.kills - int(_w.k0), (b.stat_pilot_dmg - float(_w.d0)) / dur, float(_w.hp_in), int(_w.bugs), int(_w.run), b._runners_caught - int(_w.rc0),
		mx, sqrt(maxf(float(_w.sxx) / n - mx * mx, 0.0)), 100.0 * _w.dodge / n, 100.0 * _w.hunt / n, 100.0 * _w.idle / n,
		float(_w.en) / n, float(_w.off) / maxf(float(_w.offn), 1.0), 100.0 * _w.low / n,
		100.0 * b.shield / maxf(b.shield_max, 1.0), 100.0 * b.hull / maxf(b.hull_max, 1.0), 100.0 * b.pilot_hp / maxf(b.pilot_hp_max, 1.0),
		b.stat_hit_bullet - int(_w.hb0), b.stat_hit_diver - int(_w.hd0), b.run_level, int(_w.lost), float(_w.pot) / dur, base])
