extends SceneTree
# HERO CHECK (2026-11-30, REVIEW-heroes-twelve.md): every hero through the same short fight, piece by piece,
# so "does his passive / ability / card / signature / specialty weapon / wingmate half do anything" has a number.
#
# THE BENCH: a real fight (battle.tscn) at stage HC_STAGE (30) with bug health x HC_HP (3, so there is always
# something to shoot), AUTO flying him, every hero at the SAME level (HC_LV 30), the SAME step (Epic, the
# lowest step all twelve can stand on), his first weapon at the SAME level (HC_WLV 10), no base buildings,
# no element advantage (forced to x1), no card picks (gem XP off). He and the base cannot die: what he WOULD
# have lost is counted. Each test runs HC_T (45) seconds of game time.
#
# Tests (HC_TESTS, comma list; default all):
#   base     the passive alone (at Epic his hero card is in hand at level 1: the same for everyone)
#   ab0 ab3  his ability fired every 12 s, with 0 and with 3 upgrades; what the first use did, on one line
#   card     his hero card at levels 2, 3, 4, 5 (the 5th = its top effect)
#   sig      his signature evolution taken at the start
#   spec     his Specialty weapon (save "special_test")
#   wing     him as WINGMATE beside Rook (beside Sparks when he is Rook): half his passive, his ability by itself
#
# Run (own save folder first: an override.cfg whose folder name contains "sim"):
#   HC_HERO=orbit,gizmo HC_TESTS=base,ab0 godot --headless --path . --script res://tools/dev/hero_check.gd
# Lines start with "HC"; "dps" = hero damage a second, "taken" = health he would have lost a minute,
# "base" = shield + hull the base would have lost a minute.

const DT := 1.0 / 30.0
var _stage := 30
var _t_max := 45.0
var _hp := 3.0
var _lv := 30
var _wlv := 10
var _queue: Array = []
var b = null
var _cur: Dictionary = {}
var _steps := 0
var _taken := 0.0
var _base_lost := 0.0
var _dodged := 0
var _ab_n := 0
var _ab_line := ""
var _probe: Dictionary = {}
var _probe_t := -1.0
var _wing_fires := 0
var _seen := {}           # things seen at least once in this run (bullets of a lane, special objects, ring effects)
var _max := {}            # the most at one moment
var _errors := 0
var _runs := 1            # HC_RUNS: every test this many times; the "HCS" lines at the end are the averages
var _cls := ""            # HC_WEAPON: sidearm / twin / main / heavy for everyone (default: each hero s ONE weapon, below)
# ONE WEAPON A HERO (Rudy 2026-11-30): rook pistol, sparks twins, frost stream, hollow launcher, nyx rifle, ember flame
# stream, orbit sniper, gizmo launcher, tundra cannon, inkwell sprayer, mirage pistol, blaze twin blasters. When the
# Arsenal itself knows this (classes(hid) with one entry), Arsenal.first answers the same and this map can go.
const ONE_WEAPON := {"rook": "sidearm", "sparks": "twin", "frost": "main", "hollow": "heavy", "nyx": "main", "ember": "main",
	"orbit": "main", "gizmo": "heavy", "tundra": "heavy", "inkwell": "main", "mirage": "sidearm", "blaze": "twin"}
var _sum := {}            # "hero test" -> [[dps, taken a minute, base lost a minute, kills], ...]
var _keys: Array = []

func _summary() -> void:
	if _runs < 2:
		return
	print("HCS averages over %d runs each (dps = hero damage a second, +- = the spread between runs)" % _runs)
	for k in _keys:
		var rows: Array = _sum[k]
		var m := [0.0, 0.0, 0.0, 0.0]
		for r in rows:
			for i in 4:
				m[i] += float(r[i]) / rows.size()
		var sd := 0.0
		for r in rows:
			sd += pow(float(r[0]) - float(m[0]), 2.0) / maxf(rows.size() - 1.0, 1.0)
		print("HCS %-16s dps %6.1f +- %4.1f  kills %5.1f  taken %5.0f/min  base %5.0f/min" % [String(k), float(m[0]), sqrt(sd), float(m[3]), float(m[1]), float(m[2])])

func _env(k: String, def: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else def

func _initialize() -> void:
	var ud := OS.get_user_data_dir().to_lower()
	if not ud.contains("sim"):
		push_error("hero_check: user data dir is %s; put an override.cfg with its own save folder (name it ...sim...) in the project first" % OS.get_user_data_dir())
		quit(1)
		return
	Promotion.TWISTS = false
	_stage = int(_env("HC_STAGE", "30"))
	_t_max = float(_env("HC_T", "45"))
	_hp = float(_env("HC_HP", "3"))
	_lv = int(_env("HC_LV", "30"))
	_wlv = int(_env("HC_WLV", "10"))
	_runs = maxi(int(_env("HC_RUNS", "1")), 1)
	_cls = _env("HC_WEAPON", "")
	var bs = load("res://battle.gd")
	bs.CROWD_HP = bs.CROWD_HP * _hp
	var heroes: Array = Array(_env("HC_HERO", ",".join(Heroes.ORDER)).split(",", false))
	var tests: Array = Array(_env("HC_TESTS", "base,ab0,ab3,card,sig,spec,wing").split(",", false))
	for h in heroes:
		if not Heroes.ROSTER.has(String(h)):
			continue
		for t in tests:
			for r in _runs:
				if String(t) == "card":
					for l in [2, 3, 4, 5]:
						_queue.append({"hero": String(h), "test": "card", "lv": l})
				else:
					_queue.append({"hero": String(h), "test": String(t)})
	print("HC bench: stage %d, bug health x%.1f, hero Lv.%d Epic, weapon Lv.%d, %d s a test, AUTO, element x1. Save folder: %s" % [_stage, _hp, _lv, _wlv, int(_t_max), OS.get_user_data_dir()])
	_next()

func _save_for(c: Dictionary) -> Dictionary:
	var hid := String(c.hero)
	var duty := hid
	var d := {"selected_stage": _stage, "selected_elite": false, "stage_unlocked": _stage + 1, "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5],
		"turrets": {"loadout": ["", "", "", ""]}, "coins": 0, "auto_play": true, "base": {"slots": ["", "", "", ""], "levels": {}}}
	var hero := {"selected": hid, "owned": ["rook", "sparks", hid], "levels": {}, "def": {}, "tiers": {}, "shards": {}, "ability": {}, "wing": ""}
	if String(c.test) == "wing":
		duty = "sparks" if hid == "rook" else "rook"
		hero.selected = duty
		hero.wing = hid
		hero.ability[hid] = 0
	for id in [duty, hid]:
		hero.levels[id] = _lv
		hero.def[id] = 1
		hero.tiers[id] = maxi(4 - Heroes.arrive_star(id) + 1, 1)   # Epic for everyone
	if String(c.test) == "ab3":
		hero.ability[hid] = 3
	d["hero"] = hero
	var cls := _cls if Arsenal.ORDER.has(_cls) else String(ONE_WEAPON.get(duty, Arsenal.first(duty)))
	d["arsenal"] = {duty: {"equipped": cls, "owned": Arsenal.ORDER.duplicate(), "levels": {cls: _wlv}}}
	d["chips"] = {"owned": [], "fit": {Arsenal.key(duty, cls): ["", "", ""]}}   # no chips: the weapon s plain shot
	if String(c.test) == "spec":
		d["special_test"] = true
	return d

func _next() -> void:
	if b:
		b.queue_free()
		b = null
	if _queue.is_empty():
		_summary()
		print("HC done, %d problem(s)" % _errors)
		quit(1 if _errors > 0 else 0)
		return
	_cur = _queue.pop_front()
	Heroes.WINGMATE = String(_cur.test) == "wing"
	var d := _save_for(_cur)
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	b = load("res://battle.tscn").instantiate()
	if b.get_script() == null or not b.has_method("_start_stage"):
		push_error("hero_check: battle.gd failed to load")
		quit(1)
		return
	root.add_child(b)
	b.auto_on = true
	b.set_process(false)
	b.set_process_input(false)
	_steps = 0
	_taken = 0.0
	_base_lost = 0.0
	_dodged = 0
	_ab_n = 0
	_ab_line = ""
	_probe = {}
	_probe_t = -1.0
	_wing_fires = 0
	_seen = {}
	_max = {}

func _process(_d: float) -> bool:
	if b == null or not b.is_inside_tree():
		return false
	if _steps == 0 and b.waves.is_empty():
		return false
	if _steps == 0:
		_begin()
	for i in 240:
		if not _step():
			_finish()
			_next()
			return false
	return false

# after the stage has started: the things a test switches on
func _begin() -> void:
	var hid := String(_cur.hero)
	b._elem_mult = 1.0
	_cur["gem_xp"] = float(b._gem_xp_mult)   # (read before it is switched off)
	b._gem_xp_mult = 0.0
	match String(_cur.test):
		"card":
			var cid := Cards.hero_card(hid)
			while int(b.card_levels.get(cid, 0)) < int(_cur.lv):
				b._pick_card(cid)
				_close_pick()
		"sig":
			b._pick_card("sig_" + hid)
			_close_pick()
		"ab0", "ab3":
			b._ult_cd = 12.0
			b._ult_t = 6.0
		"wing":
			b._wing_t = 6.0

func _close_pick() -> void:
	if b.picking:
		b._evo_due = 0
		b._card_panel.visible = false
		b.picking = false

func _snap() -> Dictionary:
	var s := {"n": 0, "hp": 0.0, "frozen": 0, "slowed": 0, "burning": 0, "marked": 0, "y": 0.0, "ids": {}, "shots": b.enemy_bullets.size(), "coins": 0,
		"shield": float(b.shield), "dmg": float(b.stat_pilot_dmg), "ult_t": float(b._ult_t)}
	for e in b.enemies:
		if String(e.type) == "crate":
			continue
		s.n += 1
		s.hp += maxf(float(e.hp), 0.0)
		s.ids[int(e.id)] = [float(e.hp), float(e.pos.y)]
		if float(e.get("freeze_t", 0.0)) > 0.0: s.frozen += 1
		if float(e.get("slow_t", 0.0)) > 0.0: s.slowed += 1
		if float(e.get("burn_t", 0.0)) > 0.0: s.burning += 1
		if float(e.get("mark_t", 0.0)) > 0.0: s.marked += 1
	for g in b.gems:
		if g.get("coin", false):
			s.coins += 1
	return s

# what one use of an ability did: the bugs as they were just before, and one second after
func _ab_report(before: Dictionary, who: String) -> String:
	var a := _snap()
	var lost := 0.0
	var dead := 0
	var shove := 0.0
	var alive := {}
	for e in b.enemies:
		alive[int(e.id)] = e
	for id in before.ids:
		var was: Array = before.ids[id]
		if alive.has(id):
			lost += maxf(float(was[0]) - maxf(float(alive[id].hp), 0.0), 0.0)
			shove += float(was[1]) - float(alive[id].pos.y)
			if float(alive[id].hp) <= 0.0:
				dead += 1
		else:
			lost += float(was[0])
			dead += 1
	var n: int = maxi(int(before.n), 1)
	return "%s on %d bugs: health gone in 1 s %.0f%% (%d down), frozen %d->%d, slowed %d->%d, burning %d->%d, marked %d->%d, moved up %.0f px each, enemy shots in the air %d->%d, loose coins %d->%d, shield %+.0f, timed move %.1fs '%s', phantoms %d, ink %.1fs, timed effects %d" % [
		who, int(before.n), 100.0 * lost / maxf(float(before.hp), 1.0), dead, int(before.frozen), int(a.frozen), int(before.slowed), int(a.slowed), int(before.burning), int(a.burning),
		int(before.marked), int(a.marked), shove / n, int(before.shots), int(a.shots), int(before.coins), int(a.coins), float(a.shield) - float(before.shield),
		float(b._ult_live), String(b._ult_kind), int(b._phantoms), float(b._ink_t), b._hk_ab.size()]

func _step() -> bool:
	_steps += 1
	if b._supply_open:
		b._supply_pick(0)
	_close_pick()
	if b.paused:
		push_error("hero_check: the battle paused itself")
		_errors += 1
		return false
	# he and the base cannot die: top them up, and count what was lost
	b.pilot_hp = b.pilot_hp_max
	b.shield = b.shield_max
	b.hull = b.hull_max
	var test := String(_cur.test)
	if (test == "ab0" or test == "ab3") and b._ult_t <= 0.0 and b._ability_open() and _probe_t < 0.0:
		var n := 0
		for e in b.enemies:
			if b._can_hurt(e):
				n += 1
		if n >= 4:
			_probe = _snap()
			b._use_ability()
			_probe_t = 1.0
			_ab_n += 1
	if test == "wing":
		var wt: float = b._wing_t
		if wt < 0.2 and _probe_t < 0.0:
			_probe = _snap()
		b._process(DT)
		if float(b._wing_t) > wt + 1.0:   # it jumped back up: his assist has just fired
			_wing_fires += 1
			_probe_t = 1.0
			b._wing_t = 14.0
	else:
		b._process(DT)
	_taken += maxf(float(b.pilot_hp_max) - float(b.pilot_hp), 0.0)
	_base_lost += maxf(float(b.shield_max) - float(b.shield), 0.0) + maxf(float(b.hull_max) - float(b.hull), 0.0)
	if _probe_t >= 0.0:
		_probe_t -= DT
		if _probe_t < 0.0 and _ab_line == "":
			_ab_line = _ab_report(_probe, "first use")
	_watch()
	return float(b.time_alive) < _t_max and not b.game_over and not b.stage_cleared

func _note(k: String, n: int = 1) -> void:
	_seen[k] = int(_seen.get(k, 0)) + n

# things that only show for a moment
func _watch() -> void:
	for bl in b.bullets:
		if bl.has("_hc"):
			continue
		bl["_hc"] = true
		_note("shots")
		var lane := int(bl.get("lane", 0))
		if lane == 44 or lane == 45: _note("arm shots")
		if lane == 40: _note("stray bolts")
		if lane == 41: _note("wisps")
		if lane >= 50 and lane <= 52: _note("phantom shots")
		if lane == 49: _note("ring seekers")
		if bl.get("paw", false): _note("paw shots")
		if bl.get("pierce", false) or int(bl.get("pierce_left", 0)) > 0: _note("piercing shots")
		if bl.get("lucky", false): _note("crit shots")
	for o in b._sp_objs:
		if not o.has("_hc"):
			o["_hc"] = true
			_note("special " + String(o.kind))
	var in_ring := 0
	var ring_fx := 0
	var slowed := 0
	var coated := 0
	for e in b.enemies:
		if float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0:
			slowed += 1
		if float(e.get("coat_until", 0.0)) > float(b.time_alive):
			coated += 1
		if Vector2(e.pos).distance_to(b.soldier_pos) - float(e.r) <= float(b.SIG_R):
			in_ring += 1
			if float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0 or float(e.get("burn_t", 0.0)) > 0.0 or float(e.get("mark_t", 0.0)) > 0.0 or float(e.get("coat_until", 0.0)) > float(b.time_alive):
				ring_fx += 1
	if in_ring > 0: _note("bug-moments in the ring")
	if ring_fx > 0: _note("of them with an effect on")
	_max["slowed at once"] = maxi(int(_max.get("slowed at once", 0)), slowed)
	_max["coated at once"] = maxi(int(_max.get("coated at once", 0)), coated)
	_max["streak"] = maxi(int(_max.get("streak", 0)), int(b._streak))
	_max["ring bonus %"] = maxi(int(_max.get("ring bonus %", 0)), roundi(float(b._sig_bonus) * 100.0))

# the passive as the battle holds it, and (after the fight) a direct probe of the ones that need one
func _passive_line() -> String:
	var hid := String(_cur.hero)
	var bits: Array = ["gem XP x%.2f" % float(_cur.get("gem_xp", 1.0)), "coins x%.2f" % float(b._coin_mult), "crit %.0f%%" % (float(b._crit_rate) * 100.0),
		"max health %d" % int(b.pilot_hp_max), "DEF %.0f%%" % (float(b._def) * 100.0), "magnet %d px" % int(b.magnet_radius)]
	if b.frost_level > 0 or float(b._chill_bonus) > 0.0: bits.append("chill on (+%.0f pts)" % (float(b._chill_bonus) * 100.0))
	if hid == "hollow" or String(_cur.test) == "wing": bits.append("pierces every %d" % int(b._pierce_every))
	if float(b._far_sight) > 0.0: bits.append("far sight +%.0f%%" % (float(b._far_sight) * 100.0))
	if float(b._arms) > 0.0: bits.append("arms %.0f%%" % (float(b._arms) * 100.0))
	if float(b._dodge) > 0.0: bits.append("dodge %.0f%%" % (float(b._dodge) * 100.0))
	if float(b._pride) > 0.0: bits.append("pride %.1f%% a step" % (float(b._pride) * 100.0))
	# direct probes
	if float(b._dodge) > 0.0:   # 2000 hits: how many miss
		var miss := 0
		for i in 2000:
			b.inv_t = 0.0
			b.pilot_hp = b.pilot_hp_max
			b._hurt_pilot(10.0)
			if float(b.pilot_hp) >= float(b.pilot_hp_max):
				miss += 1
		bits.append("PROBE %d of 2000 hits missed" % miss)
	if true:   # one 10-point hit: what gets through (the stage s own enemy-hit multiplier is in it)
		b.inv_t = 0.0
		var got := 0.0
		for i in 40:   # (a dodge can eat it: take the worst of 40)
			b.inv_t = 0.0
			b.pilot_hp = b.pilot_hp_max
			b._hurt_pilot(10.0)
			got = maxf(got, float(b.pilot_hp_max) - float(b.pilot_hp))
		bits.append("PROBE a 10-point hit costs him %.1f" % got)
	if float(b._far_sight) > 0.0 or float(b._pride) > 0.0:
		var e_top := {"pos": Vector2(240.0, 60.0), "type": "scout", "hp": 100.0, "hp_max": 100.0, "id": -5}
		var e_low := {"pos": Vector2(240.0, float(b.BASE_Y) * 0.8), "type": "scout", "hp": 100.0, "hp_max": 100.0, "id": -6}
		var fb := {"shape": "pellet", "lucky": true}
		bits.append("PROBE a 100 hit on a bug high up does %.0f, low down %.0f" % [float(b._hk_pre(fb, e_top, 100.0)), float(b._hk_pre(fb.duplicate(), e_low, 100.0))])
	return ", ".join(bits)

func _card_vars() -> String:
	var hid := String(_cur.hero)
	var names: Array = {"rook": ["_twin_every", "_twin_dmg"], "sparks": ["_weld_count", "_weld_every"], "frost": ["_freeze_level", "_shatter"], "hollow": ["pierce_level", "_phase_bonus"],
		"nyx": ["_crit_rate", "_crit_dmg"], "ember": ["_burn_level", "_burn_spread"], "orbit": ["_far_card", "_far_crit"], "gizmo": ["_screw_every", "_screw_rico", "_screw_dmg"],
		"tundra": ["_paw_every", "_paw_slow", "_paw_freeze"], "inkwell": ["_stain", "_stain_slow", "_stain_blind"], "mirage": ["_wisp_every", "_wisp_dmg", "_wisp_jump"],
		"blaze": ["_fury", "_fury_shove", "_fury_burn"]}.get(hid, [])
	var bits: Array = []
	for n in names:
		if n in b:
			bits.append("%s=%s" % [String(n), str(b.get(n))])
	return " ".join(bits)

func _finish() -> void:
	var t: float = maxf(float(b.time_alive), 1.0)
	var hid := String(_cur.hero)
	var test := String(_cur.test)
	var tag := test + (str(int(_cur.lv)) if test == "card" else "")
	var seen: Array = []
	for k in _seen:
		seen.append("%s %d" % [String(k), int(_seen[k])])
	for k in _max:
		if int(_max[k]) > 0:
			seen.append("%s %d" % [String(k), int(_max[k])])
	var key := "%s %s" % [hid, tag]
	if not _sum.has(key):
		_sum[key] = []
		_keys.append(key)
	_sum[key].append([float(b.stat_pilot_dmg) / t, _taken * 60.0 / t, _base_lost * 60.0 / t, float(b.kills)])
	var ev := ""
	for k in b._dmg_by:
		if String(k).begins_with("sig_"):
			ev = "  ring damage %.1f%% of his" % (100.0 * float(b._dmg_by[k].get("dmg", 0.0) if b._dmg_by[k] is Dictionary else b._dmg_by[k]) / maxf(float(b.stat_pilot_dmg), 1.0))
	print("HC %-8s %-6s dps %6.1f  kills %3d  taken %5.0f/min  base %5.0f/min  wave %d  special %.1f%%%s  [%s]" % [hid, tag, float(b.stat_pilot_dmg) / t, int(b.kills), _taken * 60.0 / t, _base_lost * 60.0 / t,
		int(b.wave_index) + 1, 100.0 * float(b.stat_special_dmg) / maxf(float(b.stat_pilot_dmg), 1.0), ev, ", ".join(seen)])
	match test:
		"base":
			print("HC %-8s   passive: %s" % [hid, _passive_line()])
			print("HC %-8s   card in hand at Epic: %s" % [hid, _card_vars()])
		"card":
			print("HC %-8s   card Lv.%d: %s" % [hid, int(b.card_levels.get(Cards.hero_card(hid), 0)), _card_vars()])
		"ab0", "ab3":
			print("HC %-8s   ability x%d, %s" % [hid, _ab_n, _ab_line if _ab_line != "" else "NEVER FIRED"])
			if _ab_n == 0:
				_errors += 1
		"sig":
			print("HC %-8s   signature: ring '%s', damage x%.2f, DEF %.0f%%, fed him %.0f" % [hid, String(b._sig_aura), float(b.damage_mult), float(b._def) * 100.0, float(b._sig_fed)])
			if String(b._sig_aura) == "":
				_errors += 1
		"spec":
			if float(b.stat_special_dmg) <= 0.0 and not _seen.keys().any(func(k): return String(k).begins_with("special ")):
				print("HC %-8s   SPECIALTY NEVER FIRED (id '%s')" % [hid, String(b._sp_id)])
				_errors += 1
		"wing":
			print("HC %-8s   as wingmate of %s: fired %d times; %s; duty stats: %s" % [hid, String(b._hero_id), _wing_fires, _ab_line if _ab_line != "" else "no first-use reading", _passive_line()])
			if _wing_fires == 0:
				_errors += 1
