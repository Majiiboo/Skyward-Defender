extends "res://tools/balance_sim.gd"
# Plays WHOLE EXPEDITIONS headless (Runs: every board, every stop, the stations answered, the cards
# picked) with the test player of tools/balance_sim.gd, and prints how each attempt went, for balancing.
#
# Run it with ITS OWN save folder (it refuses to run on the real save): copy tools/sim_override.cfg to
# override.cfg next to project.godot, change custom_user_dir_name to "skybound_sim_exped", then
#   godot --headless --path . --script res://tools/dev/expedition_sim.gd
# and DELETE override.cfg afterwards (never commit it).
# TWO SWEEPS AT ONCE: both would write the same save file. Give each its own APPDATA (Windows: the folder the
# custom user dir is made in), e.g. in Git Bash:  APPDATA="C:\\temp\\slotA" godot ...  and  APPDATA="C:\\temp\\slotB" godot ...
#
# Settings (environment variables):
#   EXP        which expeditions: "1-6" or "1,2,5"              (default 1-6)
#   EXP_RUNS   attempts an expedition                            (default 4)
#   EXP_SEED   the first attempt's seed; attempt i uses EXP_SEED + 7919 * i  (default 1000), so the same
#              boards, families and offers come back every time (the fights themselves still vary a little)
#   EXP_KIT_PLUS  n: the kit of a player n campaign stages further on (-n: under-levelled). The FAIR kit
#              of expedition n is balance_sim's auto kit on meeting campaign stage Runs.DIFF[n - 1]
#              (6, 9, 13, 17, 21, 26, ...): what a sensible player owns at the game's real prices.
#   EXP_KIT_STAGE n: that campaign stage's kit outright (overrides the rule above)
#   EXP_PATH   how he chooses his way:
#              "mixed" (default) = a sensible player: heals when hurt, takes free stations, takes an elite
#                                  or a champion only when healthy, else a plain fight
#              "safe"  = never an elite or a champion when there is another way
#              "bold"  = always the elite / champion when one is on offer
#              "champ" = steers for the board's champion when it has one (to measure that fight), else mixed
#   EXP_SET    dials of runs.gd for this sweep only, e.g. "RUN_HP=0.7,STEP_HP=0.1,CHAMP_HP=1.3"
#              (any `static var` of Runs; the file is not changed)
#   EXP_DIFF   the first entries of Runs.DIFF for this sweep, e.g. "6,9,13,17" (the table before 2026-11-28)
#   EXP_UP     Runs.STAGE_UP for this sweep, e.g. "1,3,7,14,24" (bug health of each board against the first);
#              "off" = the old even rule (STAGE_MULT to the power of the board)
#   EXP_QUIET=1 only the line per attempt and the summary (no line per stop)
#   EXP_STUBBORN=1  he tries a platform he lost at again and again (default: after a lost fight he takes
#              another way when there is one, as a player would)
#   (EXP_BOSS_HOOK is gone: battle.gd _boss_hp reads Runs.boss_life itself since 2026-11-30; put the old
#              bosses back with EXP_SET=CHAMP_BOSS_LIFE=1,MINI_BOSS_LIFE=1,FINAL_BOSS_LIFE=1)
#   SIM_PILOT  "human" (default here) or "auto"; SIM_HERO / SIM_WEAPON / SIM_WEALTH as in balance_sim
#
# Prints a line per stop (fights: stage of toughness, bug health multiplier, seconds, the hero's health /
# shield / hull after it and the lowest inside it, for a champion or a final platform how long its boss
# lived), a line per attempt and a summary per expedition.

var _exps: Array = []
var _n_runs := 4
var _seed0 := 1000
var _kit_plus := 0
var _path := "mixed"
var _quiet := false
var _todo: Array = []            # [expedition, attempt index]
var _att := {}                   # the attempt under way
var _fight := {}                 # the fight under way
var _sum := {}                   # expedition -> [attempt dicts]
var _champ_to := {}              # "row:i" -> true: a champion can be reached from that platform (this board)
var _lost_at := {}               # "board:row:i" -> true: he lost a fight on that platform in this attempt
var _stubborn := OS.get_environment("EXP_STUBBORN") == "1"

const CARD_WORTH := {"c_dmg": 6.0, "c_rate": 5.5, "c_crit": 4.0, "c_hp": 3.0, "c_shield": 3.0, "c_hull": 2.0, "c_coins": 0.5,
	"u_dmg": 8.0, "u_rate": 7.5, "u_heal": 6.0, "u_mend": 5.0, "u_guard": 4.0, "u_pierce": 6.0, "u_burst": 6.5, "u_split": 6.5, "u_chain": 6.0,
	"u_seeker": 5.0, "u_rico": 5.5, "u_shrap": 5.5, "e_wind": 7.0, "e_medic": 7.0, "e_pulse": 5.0, "e_life": 8.0, "e_shell": 8.0}
const HEAL_CARDS := ["c_hp", "u_heal", "e_medic", "e_wind", "e_shell"]
const BASE_CARDS := ["c_shield", "u_mend", "u_guard", "u_heal", "e_shell"]

func _initialize() -> void:
	Promotion.TWISTS = false
	var ud := OS.get_user_data_dir().to_lower()
	if not ud.contains("sim"):
		push_error("expedition_sim: user data dir is %s; copy tools/sim_override.cfg to override.cfg (dir name skybound_sim_exped) so the real save is not touched" % OS.get_user_data_dir())
		quit(1)
		return
	var s := OS.get_environment("EXP") if OS.get_environment("EXP") != "" else "1-6"
	if s.contains("-"):
		for i in range(int(s.get_slice("-", 0)), int(s.get_slice("-", 1)) + 1):
			_exps.append(i)
	else:
		for p in s.split(","):
			_exps.append(int(p))
	_n_runs = int(OS.get_environment("EXP_RUNS")) if OS.get_environment("EXP_RUNS") != "" else 4
	_seed0 = int(OS.get_environment("EXP_SEED")) if OS.get_environment("EXP_SEED") != "" else 1000
	_kit_plus = int(OS.get_environment("EXP_KIT_PLUS"))
	_path = OS.get_environment("EXP_PATH") if OS.get_environment("EXP_PATH") != "" else "mixed"
	_quiet = OS.get_environment("EXP_QUIET") == "1"
	pilot = OS.get_environment("SIM_PILOT") if OS.get_environment("SIM_PILOT") != "" else "human"
	kit_auto = true
	MAX_T = 900.0
	var bsc: Script = load("res://battle.gd")   # a few fight dials, as in balance_sim (to set the campaign dials of an older build: SIM_CROWD_HP, SIM_PACE, SIM_GENTLE_STEP, SIM_HIT_HERO_STAGE)
	for bk in [["SIM_CROWD_HP", "CROWD_HP"], ["SIM_PACE", "CROWD_PACE"], ["SIM_GENTLE_STEP", "GENTLE_STEP"], ["SIM_HIT_HERO_STAGE", "HIT_HERO_STAGE"], ["SIM_AI_MISS", "AI_MISS"]]:
		if OS.get_environment(bk[0]) != "":
			bsc.set(bk[1], float(OS.get_environment(bk[0])))
	var set_txt := OS.get_environment("EXP_SET")
	var rs: Script = load("res://runs.gd")
	for kv in set_txt.split(",", false):
		var k := kv.get_slice("=", 0).strip_edges()
		var v := kv.get_slice("=", 1).strip_edges()
		var was = rs.get(k)
		if was == null:
			push_error("expedition_sim: Runs has no dial %s" % k)
			quit(1)
			return
		rs.set(k, int(v) if typeof(was) == TYPE_INT else (v == "true" if typeof(was) == TYPE_BOOL else float(v)))
	var diff_txt := OS.get_environment("EXP_DIFF")   # "6,9,13,17": the first entries of Runs.DIFF for this sweep
	var k2 := 0
	for v2 in diff_txt.split(",", false):
		if k2 < Runs.DIFF.size():
			Runs.DIFF[k2] = int(v2)
		k2 += 1
	var up_txt := OS.get_environment("EXP_UP")   # "1,3,7,14,24": Runs.STAGE_UP for this sweep ("off" = the old STAGE_MULT rule)
	if up_txt == "off":
		Runs.STAGE_UP = []
		Runs.STAGE_UPS = []
	elif up_txt != "":
		Runs.STAGE_UP = []
		for v3 in up_txt.split(",", false):
			Runs.STAGE_UP.append(float(v3))
	for n in _exps:
		for i in _n_runs:
			_todo.append([n, i])
	print("EXPEDITION SIM  pilot=%s  path=%s  kit plus %d  runs %d  seed %d  dials: %s" % [pilot, _path, _kit_plus, _n_runs, _seed0, set_txt if set_txt != "" else "as in runs.gd"])
	print("  RUN_HP %.2f  STEP_HP %.2f  STAGE_MULT %.2f  EXP_HP %.2f  ELITE_HP %.2f  CHAMP_HP %.2f  BOSS_HP %.2f  ELITE_UP %d  CHAMP_UP %d  FINAL_UP %d  BIG_WAVE %.2f  WAVES %s" % [
		Runs.RUN_HP, Runs.STEP_HP, Runs.STAGE_MULT, Runs.EXP_HP, Runs.ELITE_HP, Runs.CHAMP_HP, Runs.BOSS_HP, Runs.ELITE_UP, Runs.CHAMP_UP, Runs.FINAL_UP, Runs.BIG_WAVE, str(Runs.WAVES)])
	print("  FIRST_HP %.2f  FIRST_FINAL_HP %.2f  FIRST_UP %d  CARD_HP %.2f (cap %.1f)  MINI_PLATFORM_HP %.2f  BIG_WAVE_MINI %.2f  boss life champ %.1f / young %.1f / last %.1f  LIFE_MEND %.2f  LIFE_EASE %.2f  HIT_STEP %s  board table %s  DIFF %s" % [
		Runs.FIRST_HP, Runs.FIRST_FINAL_HP, Runs.FIRST_UP, Runs.CARD_HP, Runs.CARD_HP_CAP, Runs.MINI_PLATFORM_HP, Runs.BIG_WAVE_MINI, Runs.CHAMP_BOSS_LIFE, Runs.MINI_BOSS_LIFE, Runs.FINAL_BOSS_LIFE,
		Runs.LIFE_MEND, Runs.LIFE_EASE, ("by expedition " + str(Runs.HIT_STEPS)) if Runs.HIT_STEP < 0.0 else str(Runs.HIT_STEP), str(Runs.STAGE_UP) if not Runs.STAGE_UP.is_empty() else ("by expedition" if not Runs.STAGE_UPS.is_empty() else "off"), str(Runs.DIFF)])
	print("  save folder: %s" % OS.get_user_data_dir())

# ------------------------------------------------------------------ the save
func _save() -> Dictionary:
	return _read_sim_save()

func _store(d: Dictionary) -> void:
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

# THE FAIR KIT: the campaign stage a player has reached when he meets expedition n (its own table, so
# moving Runs.DIFF does not move the test player with it).
# 2026-12-02: the mode opens after stage 15 now (Runs.RUN_FROM, was 5), so expedition 1 is met with a stage-16 kit at the
# least; the twelve are spread evenly from there to stage 58 (an assumption: about one expedition every 3-4 campaign
# stages). Was 6, 9, 13, 17, 21, 26, 31, 36, 41, 46, 51, 55. REVIEW-expedition-retune.md.
# NOT ENFORCED BY THE GAME (second pass, 2026-12-02): the next expedition opens a day after a win, whatever the campaign
# stage, so a player who takes each the day it opens meets them at about 16, 17, 19, 20, 22, 23, 24, 26 (1-8). Measure
# that player with EXP_KIT_STAGE (one expedition a process); his numbers are in the review's "The day-by-day player".
const FAIR_STAGE := [16, 20, 24, 27, 31, 35, 38, 42, 46, 50, 54, 58]
static func kit_stage(n: int, plus: int) -> int:
	var e := OS.get_environment("EXP_KIT_STAGE")
	return clampi((int(e) if e != "" else int(FAIR_STAGE[clampi(n, 1, FAIR_STAGE.size()) - 1]) + plus), 1, StageData.MAX_STAGE)

func _begin_attempt() -> void:
	var cur2: Array = _todo.pop_front()
	var n := int(cur2[0])
	var sd := _seed0 + 7919 * int(cur2[1]) + 104729 * n   # (other boards for every expedition)
	seed(sd * 13 + n)   # the bot's own dice
	var ks := kit_stage(n, _kit_plus)
	var d := {"selected_stage": ks, "selected_elite": false, "stage_unlocked": maxi(ks, Runs.RUN_FROM + 1), "pilot_xp": 0, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"turrets": {"loadout": ["", "", "", ""]}, "coins": 0, "auto_play": pilot == "auto"}
	_auto_kit(d, ks)
	d["exped"] = {"done": n - 1, "next_at": 0, "lock_at": 0}
	d["run"] = Runs.new_run(n, sd)
	_store(d)
	_att = {"exp": n, "i": int(cur2[1]), "seed": sd, "kit": r_kit, "ks": ks, "stops": [], "t": 0.0, "fights": 0, "lost": 0, "champs": [], "bosses": [], "low_hp": 1.0, "low_shield": 1.0, "low_hull": 1.0}
	_champ_map(d.run)
	_lost_at = {}
	print("\n=== %s  attempt %d  seed %d  kit of stage %d: %s" % [Runs.exp_title(n), int(cur2[1]) + 1, sd, ks, r_kit])
	print("    board 1: %s  families %s / %s" % [_board_text(d.run), str(d.run.fams), str(d.run.fams2)])

func _board_text(run: Dictionary) -> String:
	var bits: Array = []
	var m := Runs.rows(run)
	for r2 in range(1, m.size()):
		var row: Array = []
		for p in m[r2]:
			row.append(String(p.k))
		bits.append("/".join(row))
	return "  >  ".join(bits)

# which platforms of this board lead to (or are) a champion
func _champ_map(run: Dictionary) -> void:
	_champ_to = {}
	var m := Runs.rows(run)
	for r2 in range(m.size() - 1, 0, -1):
		for i in m[r2].size():
			var yes := String(m[r2][i].k) == "champ"
			for j in m[r2][i].get("to", []):
				yes = yes or _champ_to.has("%d:%d" % [r2 + 1, int(j)])
			if yes:
				_champ_to["%d:%d" % [r2, i]] = true

# ------------------------------------------------------------------ his choices
func _rc_score(id: String, run: Dictionary) -> float:
	var v := float(CARD_WORTH.get(id, 10.0 if id.begins_with("l_") else 9.0))
	if float(run.get("hp", 1.0)) < 0.6 and HEAL_CARDS.has(id):
		v += 3.0
	if float(run.get("shield", 1.0)) < 0.5 and BASE_CARDS.has(id):
		v += 3.0
	if float(run.get("hull", 1.0)) < 0.7 and id == "c_hull":
		v += 4.0
	return v - 0.5 * int(RouteCards.held(run).get(id, 0))

func _best_cards(offers: Array, run: Dictionary) -> Array:
	var o := offers.duplicate()
	o.sort_custom(func(a, z): return _rc_score(String(a), run) > _rc_score(String(z), run))
	return o

func _stop_score(kind: String, run: Dictionary, row: int, i: int) -> float:
	var hp := float(run.get("hp", 1.0))
	var sh := float(run.get("shield", 1.0))
	var hull := float(run.get("hull", 1.0))
	var hurt := hp < 0.55 or sh < 0.35 or hull < 0.6
	var healthy := hp >= 0.65 and sh >= 0.5 and hull >= 0.8
	var v := 0.0
	match kind:
		"fight": v = 2.0 if not Runs.rage_at(run, row, i) else (2.3 if healthy else 0.4)   # (an Enraged pack: a better card, taken when healthy like an elite)
		"elite": v = (2.6 if healthy else 0.5)
		"champ": v = (2.8 if healthy and hp >= 0.75 else 0.3)
		"card": v = 3.0
		"works": v = 2.9
		"supply": v = 3.2 if hurt else 1.6
		"rest": v = 6.0 if hurt else (2.2 if hp < 0.75 or sh < 0.6 else 0.4)
		"boss": v = 1.0
	match _path:
		"safe":
			if kind in ["elite", "champ"]:
				v = 0.1
		"bold":
			if kind in ["elite", "champ"]:
				v = 9.0
		"champ":
			if _champ_to.has("%d:%d" % [row, i]):
				v += 20.0
	if not _stubborn and _lost_at.has("%d:%d:%d" % [Runs.stage_i(run), row, i]):   # he lost here already: another way, when there is one
		v -= 30.0
	return v + randf() * 0.2

# one step of the attempt on the map: stations are settled here; returns true when a fight was started
func _map_step() -> bool:
	var d := _save()
	var run: Dictionary = Runs.active(d)
	if run.is_empty() or Runs.over(run):
		_end_attempt(d.get("run", {}))
		return false
	if int(run.get("flew", -1)) >= 0:   # a new board
		run.erase("flew")
		_champ_map(run)
		print("    board %d: %s  families %s / %s" % [Runs.stage_i(run) + 1, _board_text(run), str(Runs.family(run)), str(Runs.family2(run))])
	if Runs.prize_due(run):
		var offers: Array = Runs.prize_offers(d, run)
		var take := _best_cards(offers, run).slice(0, Runs.prize_picks(d, run))
		Runs.take_prizes(d, run, take)
		if not _quiet:
			print("      pick: %s  (of %s)" % [",".join(take), ",".join(offers)])
		d["run"] = run
		_store(d)
		return false
	var step := int(run.get("step", 0))
	var ln: Array = Runs.links(run)
	if ln.is_empty():
		push_error("expedition_sim: no way on from stage %d row %d" % [Runs.stage_i(run) + 1, step])
		Runs.abandon(run)
		d["run"] = run
		_store(d)
		return false
	var best := int(ln[0])
	var best_v := -1e9
	for j in ln:
		var v := _stop_score(Runs.kind_at(run, step + 1, int(j)), run, step + 1, int(j))
		if v > best_v:
			best_v = v
			best = int(j)
	var kind := Runs.go(run, best)
	var where := "b%d r%d %-6s" % [Runs.stage_i(run) + 1, step + 1, "RAGE" if Runs.raged(run) else kind]
	if Runs.is_fight(kind):
		d["run"] = run
		d["selected_mode"] = "run"
		_store(d)
		_fight = {"rage": Runs.raged(run), "where": where, "kind": kind, "board": Runs.stage_i(run) + 1, "row": step + 1, "at": best, "diff": Runs.diff_stage(run, kind),
			"hpx": Runs.step_hp(run) * (Runs.ELITE_HP if kind == "elite" else 1.0), "cards": RouteCards.count(run), "lives": Runs.lives_left(run)}
		_spawn()
		return true
	var note := ""
	match kind:
		"rest":
			var what := "hero" if float(run.get("hp", 1.0)) + 0.1 < minf(float(run.get("shield", 1.0)), float(run.get("hull", 1.0))) + 0.25 else "base"
			if float(run.get("hp", 1.0)) >= 0.999:
				what = "base"
			Runs.take_rest(run, what)
			note = "mends the " + what
		"supply":
			var offers2: Array = Runs.cache_offers(run)
			var pick := String(offers2[0])
			var bv := -1.0
			for id in offers2:
				var v2 := 1.0
				match String(id):
					"heal": v2 = 4.0 * (1.0 - float(run.get("hp", 1.0))) + 0.6
					"patch": v2 = 4.0 * (1.0 - minf(float(run.get("shield", 1.0)), float(run.get("hull", 1.0)))) + 0.6
					"refresh": v2 = 0.2
					"coins": v2 = 0.5
				if v2 > bv:
					bv = v2
					pick = String(id)
			Runs.take_cache(d, run, pick)
			note = "takes " + pick
		"works":
			var wo: Array = Runs.works_offers(run)
			var order: Array = ["guns", "medic", "bulwark", "armour", "capacitor", "salvage"]
			if float(run.get("shield", 1.0)) < 0.5:
				order = ["bulwark", "armour", "guns", "medic", "capacitor", "salvage"]
			var w := ""
			for id in order:
				if w == "" and wo.has(id):
					w = String(id)
			Runs.take_works(run, w)
			note = "builds " + w
		"card":
			var co: Array = Runs.card_offers(d, run)
			var c := String(_best_cards(co, run)[0]) if not co.is_empty() else ""
			Runs.take_card(run, c)
			note = "takes " + c
		_:
			Runs.take_rest(run, "both")
	_att.stops.append({"where": where, "kind": kind})
	if not _quiet:
		print("    %s  %s   -> hero %3.0f%%  shield %3.0f%%  hull %3.0f%%" % [where, note, 100.0 * float(run.hp), 100.0 * float(run.shield), 100.0 * float(run.hull)])
	d["run"] = run
	_store(d)
	return false

func _spawn() -> void:
	b = load("res://battle.tscn").instantiate()
	if b.get_script() == null or not b.has_method("_start_stage"):
		push_error("expedition_sim: battle.gd failed to load (script error), stopping")
		quit(1)
		return
	root.add_child(b)
	b.auto_on = pilot == "auto"
	b.set_process(false)
	b.set_process_input(false)
	steps = 0
	human_x = -1.0
	r = {"stage": 0, "won": false, "t": 0.0, "wave": 0, "waves": 0, "hearts_lost": 0.0, "min_hull": 1e9,
		"first_heart_wave": -1, "first_base_wave": -1, "kills": 0, "lvl": 1, "cards": [], "pilot_dmg": 0.0, "turret_dmg": 0.0,
		"hit_bullet": 0, "hit_diver": 0, "base_hits": 0}

func _process(_d: float) -> bool:
	if b == null:
		if _att.is_empty():
			if _todo.is_empty():
				_report()
				quit()
				return true
			_begin_attempt()
			return false
		for i in 40:   # stations and picks until a fight starts or the attempt ends
			if _att.is_empty() or _map_step():
				break
		return false
	if not b.is_inside_tree() or (steps == 0 and b.waves.is_empty()):
		return false
	if steps == 0 and not b.run_mode:
		push_error("expedition_sim: the fight did not start in run mode")
		quit(1)
		return true
	for i in 300:
		if not _step():
			_fight_over()
			return false
	return false

func _fight_over() -> void:
	var won: bool = b.stage_cleared
	var why := "WIN " if won else ("hero" if b.pilot_hp <= 0.0 else ("base" if b.hull <= 0.0 else "TIME"))
	var hp: float = maxf(b.pilot_hp, 0.0) / maxf(b.pilot_hp_max, 1.0)
	var sh: float = b.shield / maxf(b.shield_max, 1.0)
	var hl: float = maxf(b.hull, 0.0) / maxf(b.hull_max, 1.0)
	var min_hull: float = clampf(float(r.min_hull) / maxf(b.hull_max, 1.0), 0.0, 1.0)
	var f := _fight
	f["won"] = won
	f["why"] = why.strip_edges()
	f["t"] = float(b.time_alive)
	f["hp"] = hp
	f["shield"] = sh
	f["hull"] = hl
	f["wave"] = int(b.wave_index) + (0 if won else 1)
	f["waves"] = b.waves.size()
	f["in_hp"] = float(r.get("min_hp", 100.0)) / 100.0   # the lowest inside the fight
	f["in_shield"] = float(r.get("min_shield", 100.0)) / 100.0
	f["in_hull"] = min_hull
	if not won:
		_lost_at["%d:%d:%d" % [int(f.board) - 1, int(f.row), int(f.at)]] = true
	var boss_txt := ""
	var sb: Dictionary = b.stat_boss
	if not sb.is_empty():
		f["boss_s"] = float(sb.secs)
		f["boss_dead"] = bool(sb.dead)
		boss_txt = "  | %s %s after %.0fs (hero -%.0f%%, base -%.0f%% meanwhile)" % [String(sb.id), "down" if bool(sb.dead) else "ALIVE", float(sb.secs),
			100.0 * float(sb.hero) / maxf(b.pilot_hp_max, 1.0), 100.0 * float(sb.base) / maxf(b.shield_max + b.hull_max, 1.0)]
	elif String(f.kind) in ["champ", "boss"]:
		boss_txt = "  | its boss never arrived"
	if b.time_alive >= MAX_T and not won:
		for e in b.enemies:
			print("      left: %s at %s hp %.1f/%.1f state %s" % [e.type, str(Vector2(e.pos).round()), e.hp, e.hp_max, e.state])
		# a fight that ran out of time wrote nothing: count it as lost so the attempt goes on
		var d0 := _save()
		var run0: Dictionary = d0.get("run", {})
		Runs.lose_life(run0)
		d0["run"] = run0
		_store(d0)
	if not _quiet:
		print("    %s st%-2d x%.2f c%-2d  %s w%d/%d %4.0fs  hero %3.0f%% (low %3.0f%%)  shield %3.0f%% (low %3.0f%%)  hull %3.0f%% (low %3.0f%%)  hits on base %d%s" % [
			String(f.where), int(f.diff), float(f.hpx), int(f.cards), why, int(f.wave), int(f.waves), float(f.t), 100.0 * hp, float(r.get("min_hp", 100.0)),
			100.0 * sh, float(r.get("min_shield", 100.0)), 100.0 * hl, 100.0 * min_hull, int(r.base_hits), boss_txt])
	f["after_loss"] = bool(_att.get("prev_lost", false))   # the fight right after a lost life: is the second chance real?
	_att["prev_lost"] = not won
	_att.stops.append(f)
	_att.t = float(_att.t) + float(f.t)
	_att.fights = int(_att.fights) + 1
	if not won:
		_att.lost = int(_att.lost) + 1
		_att["last_loss"] = f
	if won:
		_att.low_hp = minf(float(_att.low_hp), hp)
		_att.low_shield = minf(float(_att.low_shield), sh)
		_att.low_hull = minf(float(_att.low_hull), hl)
	if String(f.kind) == "champ":
		_att.champs.append(f)
	if String(f.kind) == "boss":
		_att.bosses.append(f)
	b.queue_free()
	b = null
	_fight = {}

func _end_attempt(run: Dictionary) -> void:
	var won := bool(run.get("won", false))
	_att["won"] = won
	_att["end_hp"] = float(run.get("hp", 0.0))
	_att["end_shield"] = float(run.get("shield", 0.0))
	_att["end_hull"] = float(run.get("hull", 0.0))
	_att["lives"] = Runs.lives_left(run)
	_att["cards_n"] = RouteCards.count(run)
	var ll: Dictionary = _att.get("last_loss", {})
	_att["ended"] = "WON" if won else ("fell at board %d row %d %s (%s, wave %d/%d)" % [int(ll.get("board", 0)), int(ll.get("row", 0)), String(ll.get("kind", "?")), String(ll.get("why", "?")), int(ll.get("wave", 0)), int(ll.get("waves", 0))])
	print("  >> %s attempt %d: %s  | %d fights, %d lost, %.0f s of fighting, %d cards, lives left %d  | at the end hero %3.0f%%  shield %3.0f%%  hull %3.0f%%  | lowest after a won fight: hero %3.0f%%  shield %3.0f%%  hull %3.0f%%" % [
		Runs.exp_title(int(_att.exp)), int(_att.i) + 1, String(_att.ended), int(_att.fights), int(_att.lost), float(_att.t), int(_att.cards_n), int(_att.lives),
		100.0 * float(_att.end_hp), 100.0 * float(_att.end_shield), 100.0 * float(_att.end_hull), 100.0 * float(_att.low_hp), 100.0 * float(_att.low_shield), 100.0 * float(_att.low_hull)])
	print("     cards: %s  works: %s" % [str(RouteCards.held(run)), str(Runs.boosts(run))])
	if not _sum.has(int(_att.exp)):
		_sum[int(_att.exp)] = []
	_sum[int(_att.exp)].append(_att)
	_att = {}

func _mid(a: Array) -> String:
	return "-" if a.is_empty() else str(a[a.size() / 2])

func _report() -> void:
	print("\n================ SUMMARY  (pilot %s, path %s, kit plus %d)" % [pilot, _path, _kit_plus])
	for n in _exps:
		var a: Array = _sum.get(n, [])
		if a.is_empty():
			continue
		var wins := 0
		var lost := 0
		var t := 0.0
		var hp := 0.0
		var sh := 0.0
		var hl := 0.0
		var ends: Array = []
		var champ_t: Array = []
		var champ_w := 0
		var champ_n := 0
		var boss_t: Array = []
		var last_t: Array = []
		# by kind: fights, lost, seconds
		var kinds := {}
		var boards := {}   # "board rows [kind]" -> [fights, lost, sum of the lowest hero / shield / hull inside the fight, seconds]
		var hurt_n := 0    # attempts that lost at least one life, and how many of those still won
		var hurt_w := 0
		var again_n := 0   # fights right after a lost life, and how many of those were won
		var again_w := 0
		var rage := [0, 0, 0, 0.0, 0.0, 0.0]   # Enraged packs: fought, lost, attempts that ENDED on one, sum of the lowest hero / shield / hull inside
		for at in a:
			if int(at.lost) > 0:
				hurt_n += 1
				hurt_w += 1 if bool(at.won) else 0
			if not bool(at.won) and bool(at.get("last_loss", {}).get("rage", false)):
				rage[2] += 1
			for f0 in at.stops:
				if f0.has("t") and bool(f0.get("after_loss", false)):
					again_n += 1
					again_w += 1 if bool(f0.won) else 0
				if f0.has("t") and bool(f0.get("rage", false)):
					rage[0] += 1
					rage[1] += 0 if bool(f0.won) else 1
					rage[3] += float(f0.in_hp)
					rage[4] += float(f0.in_shield)
					rage[5] += float(f0.in_hull)
			wins += 1 if bool(at.won) else 0
			lost += int(at.lost)
			t += float(at.t)
			if bool(at.won):
				hp += float(at.end_hp)
				sh += float(at.end_shield)
				hl += float(at.end_hull)
			else:
				ends.append(String(at.ended))
			for f in at.stops:
				if not f.has("t"):
					continue
				var k := String(f.kind)
				if not kinds.has(k):
					kinds[k] = [0, 0, 0.0]
				kinds[k][0] += 1
				kinds[k][1] += 0 if bool(f.won) else 1
				kinds[k][2] += float(f.t)
				var bk := "%d %s" % [int(f.board), ("row 1-2" if int(f.row) <= 2 else "row 3-4") if k != "boss" else "final"]
				if k == "elite" or k == "champ":
					bk += " " + k
				if not boards.has(bk):
					boards[bk] = [0, 0, 0.0, 0.0, 0.0, 0.0]
				boards[bk][0] += 1
				boards[bk][1] += 0 if bool(f.won) else 1
				boards[bk][2] += float(f.in_hp)
				boards[bk][3] += float(f.in_shield)
				boards[bk][4] += float(f.in_hull)
				boards[bk][5] += float(f.t)
				if k == "champ":
					champ_n += 1
					champ_w += 1 if bool(f.won) else 0
					if f.has("boss_s") and bool(f.get("boss_dead", false)):
						champ_t.append(int(f.boss_s))
				if k == "boss" and f.has("boss_s") and bool(f.get("boss_dead", false)):
					if int(f.board) >= Runs.stages_of(n):
						last_t.append(int(f.boss_s))
					else:
						boss_t.append(int(f.boss_s))
		var w := maxi(wins, 1)
		print("Expedition %2d (kit of stage %d: %s)" % [n, int(a[0].ks), String(a[0].kit)])
		print("   won %d of %d  | fights lost in all %d  | %.0f min of fighting an attempt  | winners end at hero %.0f%%  shield %.0f%%  hull %.0f%%" % [wins, a.size(), lost, t / a.size() / 60.0, 100.0 * hp / w, 100.0 * sh / w, 100.0 * hl / w])
		var kb: Array = []
		for k in ["fight", "elite", "champ", "boss"]:
			if kinds.has(k):
				kb.append("%s %d fought, %d lost, %.0fs each" % [k, int(kinds[k][0]), int(kinds[k][1]), float(kinds[k][2]) / int(kinds[k][0])])
		print("   " + "  | ".join(kb))
		if champ_n > 0:
			print("   champion: %d met, %d won; its mini-boss lived %s s" % [champ_n, champ_w, str(champ_t)])
		boss_t.sort()
		last_t.sort()
		champ_t.sort()
		print("   final platforms: the young boss of an earlier board lived %s s (middle %s)  | the LAST boss lived %s s (middle %s)" % [str(boss_t), _mid(boss_t), str(last_t), _mid(last_t)])
		print("   lives: %d attempts lost a life, %d of them still won  | the fight right after a lost life: %d fought, %d won" % [hurt_n, hurt_w, again_n, again_w])
		if int(rage[0]) > 0:
			print("   enraged packs: %d fought, %d lost, %d attempts ENDED on one  | lowest inside the fight: hero %.0f%%  shield %.0f%%  hull %.0f%%" % [int(rage[0]), int(rage[1]), int(rage[2]),
				100.0 * float(rage[3]) / int(rage[0]), 100.0 * float(rage[4]) / int(rage[0]), 100.0 * float(rage[5]) / int(rage[0])])
		var bkeys: Array = boards.keys()
		bkeys.sort()
		for bk in bkeys:   # where the pressure is: a wall shows as a row that loses far more than the rows round it
			var v: Array = boards[bk]
			print("     board %-22s %3d fights, %2d lost (%3.0f%%)  %3.0fs  lowest inside the fight: hero %3.0f%%  shield %3.0f%%  hull %3.0f%%" % [bk, int(v[0]), int(v[1]), 100.0 * int(v[1]) / int(v[0]), float(v[5]) / int(v[0]),
				100.0 * float(v[2]) / int(v[0]), 100.0 * float(v[3]) / int(v[0]), 100.0 * float(v[4]) / int(v[0])])
		for e in ends:
			print("   lost: " + e)
