extends SceneTree
# EVERY WAY INTO A FIGHT, PLAYED TO ITS END (a regression check before a release build).
# Headless, on made-up saves, by autopilot: one fight of every mode, every hero with every weapon
# class, every building, bond and evolution, a lost fight, the end screens and the Try window.
# Prints one PASS / FAIL line per case and a summary; the exit code is 1 when anything failed.
#
# Run it with a SEPARATE save folder (it refuses to run without one, so the real save is safe):
#   printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="skybound_side_modes"\n' > override.cfg
#   godot --headless --path . --script res://tools/dev/modes_check.gd
#   rm override.cfg
# Settings (environment variables):
#   MODES_ONLY="normal,elite"   only the cases whose name contains one of these words
#   MODES_LIST=1                print the case names and stop
#   MODES_SELFTEST=1            raises one script error on purpose in every fight: every case must then FAIL
# The whole list is 71 cases, about 100 fights (about three minutes in one go). Several copies can run side by
# side when each has its own save folder: on Windows give each its own APPDATA (the save folder sits under it):
#   APPDATA="C:/tmp/a" MODES_ONLY=normal godot ... &   APPDATA="C:/tmp/b" MODES_ONLY=event godot ... &
# NOT covered: the menu buttons that start a fight (the driver writes the save keys they write; only the
# Expedition runs on its real map page), Back to Hub, game speed x1.5 / x2, auto-advance, sound, and
# anything a person has to SEE (drawing runs, about once a second of fight time, but nobody looks at it).
#
# What a case checks: no script error while it ran (a Logger counts them), the fight ENDS (a stall
# = nothing killed, hurt, spawned or cleared for STALL_S of fight time, or MAX_T passed), health,
# shield and hull never NaN / negative / above their maximum, a card pick always has a card to
# take, the end screen is built, and the save afterwards is sane for that mode (coins never lower,
# stages unlock only after a normal win, a special mode unlocks nothing, a reward pays once, a
# loadout event week leaves the player s own hero, weapons and base untouched...).
# A LOST fight is not a failure by itself: the bots are not there to prove the balance.

const DT := 1.0 / 30.0
const STEPS_PER_FRAME := 30       # one second of fight time per engine frame, so the fight is also DRAWN about once a second
const MAX_T := 900.0              # a fight still running after this much fight time has stalled
const STALL_S := 60.0             # nothing killed, hurt, spawned or cleared for this long = stalled
const SPEED := 420.0              # how fast a thumb slides him (the manual bot, as in balance_sim)
const SAVE := "user://skybound_save.json"
const HORDE_TO := 12              # Horde is played to this wave, then ended
const RUSH_TO := 3                # Boss Rush (endless) is played until this many rounds are cleared, then ended
const GEN_EVOS := ["storm_volley", "railstorm", "thunder_lance", "flak_wall", "gem_barrage", "guardian_wing", "afterburner", "prism_shot", "cluster_storm"]
# four buildings at a time: every building once in slot 1 (it shapes the Core Pulse), every link at least once
const BASE_SETS := [
	["shield_gen", "plating", "repair_bay", "medbay"],
	["repair_bay", "medbay", "shield_gen", "plating"],
	["armory", "radar", "hangar", "reactor"],
	["medbay", "repair_bay", "armory", "hangar"],
	["plating", "shield_gen", "reactor", "refinery"],
	["hangar", "reactor", "armory", "radar"],
	["reactor", "shield_gen", "refinery", "radar"],
	["radar", "refinery", "armory", "hangar"],
	["refinery", "radar", "medbay", "plating"],
]
# what is the player s own: a borrowed-kit event week must leave all of it as it was
const OWN_KEYS := ["hero", "arsenal", "base", "chips", "mastery", "talents", "research", "research_tree", "promotion", "drone", "contracts"]
# the modes that are not the campaign: their saves have Elite picked on Home (it must not leak into the
# mode), and after each one a plain fight is started the way Home s PLAY does (it must be the stage again)
const SPECIAL := ["daily", "bossrush", "horde", "event", "promo", "etrial", "run", "bounty", "lose_bounty"]
const WATCH := ["pilot_hp", "pilot_hp_max", "shield", "shield_max", "hull", "hull_max", "damage_mult", "fire_rate_mult", "_coins_f", "run_xp", "time_alive"]

# counts the errors the engine reports while a case runs (a "SCRIPT ERROR" line = ERROR_TYPE_SCRIPT)
class ErrLog extends Logger:
	var script_errors := 0
	var engine_errors := 0
	var texts: Array = []
	var _m := Mutex.new()
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		_m.lock()
		if error_type == Logger.ERROR_TYPE_SCRIPT or error_type == Logger.ERROR_TYPE_ERROR:
			if error_type == Logger.ERROR_TYPE_SCRIPT:
				script_errors += 1
			else:
				engine_errors += 1
			if texts.size() < 4:
				texts.append("%s%s (%s:%d %s)" % ["SCRIPT ERROR: " if error_type == Logger.ERROR_TYPE_SCRIPT else "ERROR: ", rationale if rationale != "" else code, file.get_file(), line, function])
		_m.unlock()
	func _log_message(_message: String, _error: bool) -> void:
		pass

var _elog: ErrLog
var cases: Array = []
var c: Dictionary = {}
var b: Node = null
var before: Dictionary = {}       # the save as the case began
var _prev: Dictionary = {}        # the save after the fight before this one (cases of several fights)
var fails: Array = []
var notes: Array = []
var results: Array = []
var steps := 0
var phase := 0
var picks := 0
var evos := 0
var draws := 0
var fights := 0
var _state := "idle"              # "fight", "wait_page" / "wait_battle" (the Expedition changes scenes for real), "done"
var _wait := 0
var _last_sig := ""
var _last_change := 0.0
var _hx := -1.0
var _stop_at := -1.0
var _once := {}
var _t0 := 0
var _fight_s := 0.0
var _outcome := ""
var _run_seen: Array = []
var _prize_wait := 0
var _file0 := ""
var _host: Control = null
var _real_bonds := 0
var _after_play := false          # the fight running now is the plain one started after a special mode
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	# never play on the real save: without an override.cfg that names a separate save folder, stop here
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)) or String(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")) == "":
		push_error("modes_check: no override.cfg with a custom user dir; it would play on the real save. Refused.")
		quit(1)
		return
	rng.seed = 20261125
	_build()
	var only := OS.get_environment("MODES_ONLY")
	if only != "":
		var keep: Array = []
		for cs in cases:
			for w in only.split(",", false):
				if String(cs.name).contains(w):
					keep.append(cs)
					break
		cases = keep
	if OS.get_environment("MODES_LIST") == "1":
		for cs in cases:
			print(cs.name)
		quit()
		return
	_elog = ErrLog.new()
	OS.add_logger(_elog)
	print("MODES save folder: %s   (%d cases)" % [OS.get_user_data_dir(), cases.size()])
	_next_case()

# ------------------------------------------------------------------ the list
func _add(name: String, kind: String, o: Dictionary = {}) -> void:
	o["name"] = name
	o["kind"] = kind
	cases.append(o)

func _build() -> void:
	for st in [1, 3, 6, 12, 25, 45, 60]:
		_add("normal_%02d" % st, "normal", {"stage": st})
	for st in [10, 30]:
		_add("elite_%02d" % st, "elite", {"stage": st})
	_add("elite_cap", "elite_cap", {"stage": 10})
	for sc in Promotion.SCENARIOS:   # Today s Mission: every scenario once (each brings its own twists; some reshape the waves)
		_add("daily_" + String(sc.id), "daily", {"su": 26, "scenario": String(sc.id)})
	_add("bossrush", "bossrush", {"su": 31})
	_add("horde", "horde", {"su": 16})
	for th in Events.THEMES:
		_add("event_" + String(th.id), "event", {"su": 14, "theme": String(th.id)})
	_add("promo_rank0", "promo", {"rank": 0})
	_add("promo_rank1", "promo", {"rank": 1})
	_add("etrial_frost_0", "etrial", {"el": "frost", "step": 0})
	_add("expedition", "run", {"su": 18, "planet": 0})   # a strong kit: this case is here to play a WHOLE expedition (three stages) on the real page
	for st in [6, 7, 8, 9, 10, 23]:   # one stage of each of the six restrictions (Bounties.kind_of)
		_add("bounty_%02d_%s" % [st, Bounties.kind_of(st)], "bounty", {"stage": st})
	for hid in Heroes.ORDER:
		for cls in Arsenal.classes(hid):   # (one weapon a hero)
			_add("hero_%s_%s" % [hid, cls], "hero", {"hero": String(hid), "cls": String(cls)})
	for i in BASE_SETS.size():
		_add("base_%d_%s" % [i + 1, BASE_SETS[i][0]], "base", {"set": i})
	_add("lose_normal", "lose", {"stage": 12})
	_add("lose_bounty", "lose_bounty", {"stage": 8})
	_add("cards_dry", "dry", {})
	for i in Heroes.ORDER.size():   # the Try window: every hero, with his one weapon
		_add("try_%s_%s" % [Heroes.ORDER[i], Arsenal.first(Heroes.ORDER[i])], "preview", {"hero": String(Heroes.ORDER[i]), "cls": String(Arsenal.first(Heroes.ORDER[i]))})

# ------------------------------------------------------------------ made-up saves
# A player who has cleared everything below stage `su`, with about the kit that goes with it
# (`plus` = that many stages further on: a stronger player). Not the simulator s careful fair kit:
# a plain, slightly generous one, because these fights are here to run, not to measure balance.
func _kit(su: int, hero: String = "rook", cls: String = "", plus: int = 0) -> Dictionary:
	var n := clampi(su + plus, 1, 60)
	var hl := clampi(n, 1, 60)
	var star := clampi(int(ceil(hl / 10.0)), Heroes.arrive_star(hero), Gates.MAX_STAR)
	var wcap := int(Arsenal.CAPS[clampi(star, 1, Arsenal.CAPS.size()) - 1])
	var wl := clampi(n / 2 + 1, 1, mini(wcap, GearData.MAX_LEVEL))
	if cls == "" or not Arsenal.classes(hero).has(cls):
		cls = String(Arsenal.first(hero))
	var owned: Array = ["rook"]
	if hero != "rook":
		owned.append(hero)
	var briefed: Array = []
	if su > 1:
		for a in StageData.area_index(clampi(su - 1, 1, StageData.MAX_STAGE)) + 1:
			briefed.append(a)
	var d := {"version": SaveIO.VERSION, "selected_stage": clampi(su, 1, StageData.MAX_STAGE), "selected_elite": false, "stage_unlocked": su, "coins": 1000, "crystals": 100,
		"energy": 30, "energy_t": Time.get_unix_time_from_system(), "auto_play": true, "areas_briefed": briefed,
		"pilot_xp": Turrets.xp_for_level(clampi(roundi(n * 0.55) + 1, 1, 60)) if n > 1 else 0,
		"hero": {"selected": hero, "owned": owned, "levels": {hero: hl}, "def": {hero: 1}, "tiers": {hero: maxi(star - Heroes.arrive_star(hero) + 1, 1)}, "shards": {}, "wing": "", "ability": {}},
		"arsenal": {hero: {"equipped": cls, "owned": [cls], "levels": {cls: wl}}}, "one_weapon": true}
	var slots: Array = ["", "", "", ""]
	var levels := {}
	var k := 0
	for id in Base.ORDER:   # the buildings he can have by now, on the slots that are open
		if k < Base.SLOTS and su > int(Base.BUILDINGS[id].from) and Base.slot_open(k, su):
			slots[k] = id
			levels[id] = clampi(n / 6 + 1, 1, Base.MAX_LEVEL)
			k += 1
	if k > 0:
		d["base"] = {"slots": slots, "levels": levels}
	return d

func _read() -> Dictionary:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

func _write(d: Dictionary) -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func _file_text() -> String:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	return f.get_as_text() if f else ""

# ------------------------------------------------------------------ a case begins
func _next_case() -> void:
	_drop_battle()
	if cases.is_empty():
		_summary()
		return
	c = cases.pop_front()
	fails = []
	notes = []
	phase = 0
	picks = 0
	evos = 0
	draws = 0
	fights = 0
	_fight_s = 0.0
	_outcome = ""
	_run_seen = []
	_real_bonds = 0
	_after_play = false
	_stop_at = -1.0
	_t0 = Time.get_ticks_msec()
	_elog.script_errors = 0
	_elog.engine_errors = 0
	_elog.texts = []
	print("CASE BEGIN %s" % c.name)
	_begin()

func _begin() -> void:
	var d: Dictionary = {}
	match String(c.kind):
		"normal":   # the first stages on a new player s kit; later ones a little ahead, so the win path is the one usually played
			d = _kit(int(c.stage), "rook", "", 0 if int(c.stage) <= 6 else 4)
			d["selected_stage"] = int(c.stage)
			d["stage_unlocked"] = int(c.stage)
		"elite":   # Elite bugs are far tougher: a player well past this stage (Elite is capped by his Standard progress)
			d = _kit(int(c.stage) + 12)
			d["selected_stage"] = int(c.stage)
			d["selected_elite"] = true
			d["elite_unlocked"] = int(c.stage)
		"elite_cap":   # Elite stage 10 with Standard cleared only as far as 10: the top of his Elite ladder
			d = _kit(int(c.stage) + 1, "rook", "", 12)
			d["selected_stage"] = int(c.stage)
			d["selected_elite"] = true
			d["elite_unlocked"] = int(c.stage)
		"daily":
			d = _kit(int(c.su), "rook", "", 6)
			d["daily_test"] = String(c.scenario)
			d["selected_mode"] = "daily"
		"bossrush":
			d = _kit(int(c.su), "rook", "", 10)
			d["selected_mode"] = "bossrush"
		"horde":
			d = _kit(int(c.su), "frost", "main", 20)
			d["selected_mode"] = "horde"
		"event":   # his own kit is nothing like the borrowed ones, so "untouched afterwards" means something
			d = _kit(int(c.su), "sparks", "twin", 4)
			d["talents"] = 5
			d["mastery"] = {"sparks:twin": {"kills": 77, "level": 1}}
			d["event_theme_test"] = String(c.theme)
			d["selected_mode"] = "event"
		"promo":
			d = _kit(int(Promotion.RANKS[int(c.rank)].stage), "rook", "", 10)
			d["promotion"] = int(c.rank)
			Promotion.start(d, int(c.rank))
		"etrial":
			d = _kit(12, Promotion.etrial_hero(String(c.el)), "", 12)
			Promotion.start_etrial(d, String(c.el), int(c.step))
		"run":
			d = _kit(int(c.su))
		"bounty", "lose_bounty":
			d = _kit(maxi(int(c.stage) + 8, 12))
			if not Bounties.start(d, int(c.stage)):
				_fail("Bounties.start refused stage %d on a save that has cleared it" % int(c.stage))
		"hero":   # stage 20 with every hero owned, a wingmate beside him, every evolution open (hero Lv.29)
			d = _kit(20, String(c.hero), String(c.cls), 9)
			d["selected_stage"] = 20
			var wing: String = Heroes.ORDER[(Heroes.ORDER.find(String(c.hero)) + 1) % Heroes.ORDER.size()]
			d.hero.owned = Heroes.ORDER.duplicate()
			d.hero.levels[wing] = 20
			d.hero["wing"] = wing
		"base":   # four buildings at level 10: perk and evolution on, links live
			var i := int(c.set)
			d = _kit(25, String(Heroes.ORDER[i % Heroes.ORDER.size()]), "", 5)
			d["selected_stage"] = 25
			var lv := {}
			for id in BASE_SETS[i]:
				lv[id] = Base.MAX_LEVEL
			d["base"] = {"slots": Array(BASE_SETS[i]).duplicate(), "levels": lv}
		"lose":
			d = _kit(int(c.stage))
		"dry":   # a hero bought a minute ago (level 1) taken into stage 20: how many cards are there for him?
			d = _kit(21, "sparks")
			d["selected_stage"] = 20
			d.hero.levels["sparks"] = 1
			d.hero.tiers["sparks"] = 1
			d.arsenal["sparks"].levels = {"sidearm": 1}
		"preview":
			d = _kit(30, String(c.hero), String(c.cls))
			d["special_test"] = true   # his Specialty weapon fires in the window too
	if String(c.kind) != "run":   # an Expedition attempt waits in the save while he plays anything else (checked in _check_save)
		var er := Runs.new_run(2, 777)
		Runs.take_prizes(d, er, [String(Runs.prize_offers(d, er)[0])])
		er["hp"] = 0.4
		er["lives"] = 2
		d["run"] = er
		d["exped"] = {"done": 1, "next_at": 0, "lock_at": 0}
	if SPECIAL.has(String(c.kind)):
		d["selected_elite"] = true   # Elite is what Home has picked: no special mode may be fought in Elite because of it
	_write(d)
	before = _read()
	_prev = before
	if not fails.is_empty():
		_end_case()
		return
	match String(c.kind):
		"run":
			change_scene_to_file("res://run_map.tscn")   # the real map page, as the Modes card opens it
			_state = "wait_page"
			_wait = 0
		"preview":
			_file0 = _file_text()
			FightPreview.save = FightPreview.make_save(Progress.read(), String(c.hero), String(c.cls), ["special", "split", "over"])
			_host = Control.new()
			root.add_child(_host)
			_host.add_child(FightPreview.make_view(_host, 300.0))
			var vp: Node = _host.get_child(0)
			_adopt(vp.get_child(0))
			_stop_at = 5.0
			_expect(bool(b._preview), "the fight in the Try window does not know it is a preview")
		_:
			_spawn_battle()
			match String(c.kind):
				"hero": _stop_at = 25.0
				"base": _stop_at = 45.0
				"dry": _stop_at = 30.0

func _spawn_battle() -> void:
	var nb: Node = load("res://battle.tscn").instantiate()
	if nb.get_script() == null or not nb.has_method("_start_stage"):
		_fail("battle.gd did not load (a script error)")
		_end_case()
		return
	root.add_child(nb)
	_adopt(nb)

func _adopt(nb: Node) -> void:
	b = nb
	b.set_process(false)        # the driver steps the fight itself, DT at a time
	b.set_process_input(false)
	b.draw.connect(func(): draws += 1)
	steps = 0
	_last_sig = ""
	_last_change = 0.0
	_hx = -1.0
	_once = {}
	_state = "fight"

func _drop_battle() -> void:
	if b != null and is_instance_valid(b):
		b.queue_free()
	b = null
	if _host != null and is_instance_valid(_host):
		_host.queue_free()
	_host = null
	if current_scene != null and is_instance_valid(current_scene):
		current_scene.queue_free()
		current_scene = null
	_state = "idle"

# ------------------------------------------------------------------ frames
func _process(_d: float) -> bool:
	match _state:
		"fight":
			if b == null or not is_instance_valid(b) or not b.is_inside_tree():
				return false
			if steps == 0 and b.waves.is_empty() and not bool(b.get("_preview")):
				return false   # _ready has not run yet
			for i in STEPS_PER_FRAME:
				if not _step():
					_fight_over()
					return false
		"wait_page":   # the Expedition: the map page is the current scene once the change has gone through
			_wait += 1
			if current_scene != null and current_scene.has_method("_works_sheet"):
				_run_page(current_scene)
			elif _wait > 120:
				_fail("the Expedition map page never opened")
				_end_case()
		"wait_battle":
			_wait += 1
			if current_scene != null and current_scene.has_method("_start_stage"):
				_adopt(current_scene)
			elif _wait > 120:
				_fail("the Expedition fight never opened")
				_end_case()
	return false

func _step() -> bool:
	steps += 1
	if steps == 5 and OS.get_environment("MODES_SELFTEST") == "1":
		var broken := {}
		print(broken["a key that is not there"])   # a script error ON PURPOSE: every case must then say FAIL (proves the error counter works)
	if b.paused:   # the planet brief: the fight waits for a tap on Launch
		if not _press(b, "Launch"):
			_fail("the fight is paused and there is no Launch button to tap")
			return false
		if not notes.has("planet brief shown and launched"):
			notes.append("planet brief shown and launched")
	if b._supply_open:   # a supply drop: take one of the two
		b._supply_pick(rng.randi() % maxi(b._supply_offer.size(), 1))
	if not _drain():
		return false
	_bot()
	_tick()
	if not fails.is_empty():
		return false
	b._process(DT)
	if not _sane():
		return false
	if b.game_over or b.stage_cleared:
		return false
	if _stop_at > 0.0 and b.time_alive >= _stop_at:
		return false
	return _alive()

# every card pick that is open is answered (an evolution pick can open on top of a card pick)
func _drain() -> bool:
	var guard := 0
	while b.picking and not b._supply_open:
		guard += 1
		if guard > 20:
			_fail("card picks kept opening (20 in a row)")
			return false
		if not _pick():
			return false
	return true

# takes the card he holds least of (so a fight walks through as many different cards as it can)
func _pick() -> bool:
	var offer: Array = b._offer()
	if offer.is_empty():
		var held := 0
		for k in b.card_levels:
			held += int(b.card_levels[k])
		_fail("a card pick opened with NO card on offer at %ds (hero Lv.%d, in-fight level %d, %d card levels held): the player cannot leave that screen" % [int(b.time_alive), int(b._hero_lv), int(b.run_level), held])
		return false
	var best := String(offer[0])
	var low := 999.0
	for id in offer:
		var s := float(int(b.card_levels.get(id, 0))) + rng.randf() * 0.5
		if Cards.BONDS.has(id):
			s -= 10.0   # a bond that is ready is taken
		if s < low:
			low = s
			best = String(id)
	if Cards.is_evo(best):
		evos += 1
	if Cards.BONDS.has(best):
		_real_bonds += 1
	picks += 1
	b._pick_card(best)
	return true

# a card, evolution or bond put straight into the fight (through the fight s own _pick_card)
func _force(id: String) -> void:
	if not (Cards.CARDS.has(id) or Cards.FUSIONS.has(id) or Cards.BONDS.has(id)):
		_fail("the driver asked for a card that does not exist: " + id)
		return
	if not Cards.CARDS.has(id) and b.card_levels.has(id):
		return
	if Cards.CARDS.has(id) and int(b.card_levels.get(id, 0)) >= int(Cards.CARDS[id].max):
		return
	b._pick_card(id)
	_drain()

# ------------------------------------------------------------------ who flies
func _bot() -> void:
	if b.auto_on:   # the game s own autopilot flies, and presses the ability and the Core Pulse
		b.dragging = false
		return
	# AUTO is not open yet (the first stages) or not in the save: a player in MANUAL, as in balance_sim
	if steps % 8 == 0:
		_manual()
	b.dragging = true
	if _hx >= 0.0:
		b._drag_by(Vector2(clampf(_hx - b.soldier_pos.x, -SPEED * DT, SPEED * DT), 0))
	if b._ult_t <= 0.0 and b._ability_open() and b.enemies.size() >= 4:
		b._core_tap()   # (CORE TAP merge: one tap on the core fires whatever is ready)
	if b._pulse_t <= 0.0 and b._pulse_open() and b.shield < b.shield_max * 0.6 and b.enemies.size() >= 4:
		b._core_tap()

func _threat(p0: Vector2, tx: float) -> float:
	var worst := 9999.0
	for k in 8:
		var t := 0.1 * k
		var p := Vector2(move_toward(p0.x, tx, SPEED * t), p0.y)
		for s in b._strikes:
			if float(s.t) < 1.3:
				worst = minf(worst, p.distance_to(s.pos) - b.STRIKE_R + 24.0)
		for eb in b.enemy_bullets:
			worst = minf(worst, (eb.pos + eb.vel * t).distance_to(p))
		for e in b.enemies:
			if not b._is_boss(e):
				worst = minf(worst, (e.pos + e.vel * t).distance_to(p) - 6.0)
	return worst

func _manual() -> void:
	var p: Vector2 = b.soldier_pos
	var here := _threat(p, p.x)
	_hx = -1.0
	if here < 24.0:   # something is coming: slide to the safest spot
		var best_d := here
		for i in range(-8, 9):
			var tx := clampf(p.x + i * 22.0, 30.0, b.FIELD_W - 30.0)
			var dd := _threat(p, tx) - absf(tx - p.x) * 0.02
			if dd > best_d:
				best_d = dd
				_hx = tx
		return
	var best_s := -1e9   # else under the lowest bug
	for e in b.enemies:
		if e.pos.y < 100.0 or e.pos.y > p.y - 20.0:
			continue
		var s: float = e.pos.y - absf(e.pos.x - p.x) * 0.6
		if s > best_s:
			best_s = s
			_hx = clampf(e.pos.x, 30.0, b.FIELD_W - 30.0)

# ------------------------------------------------------------------ what a case does at set moments
func _first(key: String, at: float) -> bool:
	if _once.has(key) or b.time_alive < at:
		return false
	_once[key] = true
	return true

func _base_down() -> void:   # the base falls: through the fight s own damage, as bugs would do it
	b._pulse_live = 0.0
	for i in 8:
		if b.hull <= 0.0:
			break
		b._hurt_base(100000.0)
	if b.hull > 0.0:
		notes.append("the base did not fall to eight huge hits; hull set to 0 by hand")
		b.shield = 0.0
		b.hull = 0.0

func _fire_ability() -> void:
	b._ult_t = 0.0
	var n0: int = b._abilities_used
	b._use_ability()
	_expect(b._abilities_used == n0 + 1, "the hero ability did not fire when it was ready")

func _fire_pulse() -> void:
	b._pulse_t = 0.0
	b._pulse_live = 0.0
	b._use_pulse()
	_expect(b._pulse_live > 0.0, "the Core Pulse did not fire when it was ready")

func _tick() -> void:
	if _after_play:
		return
	if SPECIAL.has(String(c.kind)) and _first("not_elite", 0.0):
		_expect(not bool(b.elite), "Elite was picked on Home and this %s fight is being fought in Elite" % String(c.kind))
	match String(c.kind):
		"elite_cap":
			if _first("win", 3.0):
				b._dbg_win()   # the win screen at once (the game s own capture hook): this case is about its buttons
		"hero": _tick_hero()
		"base": _tick_base()
		"bounty": _tick_bounty()
		"lose", "lose_bounty":
			if phase == 0 and _first("down", 8.0):
				_base_down()
		"bossrush":
			if b.wave_index >= RUSH_TO and _first("down", 0.0):
				_base_down()
		"horde":
			if phase == 0 and b.wave_index >= HORDE_TO - 1 and _first("down", 0.0):
				_base_down()
			if phase == 1 and b.wave_index >= 2 and _first("down", 0.0):
				_base_down()
		"event":
			if _first("kit", 0.0) and Events.has_loadout():
				var lo: Dictionary = Events.theme().loadout
				_expect(bool(b._kit_on), "a loadout week, but the fight did not take the borrowed kit")
				_expect(String(b._hero_id) == String(lo.hero), "the borrowed hero should be %s, the fight has %s" % [String(lo.hero), String(b._hero_id)])
				_expect(String(GearData.WEAPON_CLASS.get(b.weapon_id, "")) == String(lo.weapon_class), "the borrowed weapon should be a %s, the fight has %s" % [String(lo.weapon_class), String(b.weapon_id)])
				for i in 4:
					_expect(String(b._base_slots[i]) == String(lo.base[i]), "borrowed base slot %d should be %s, is '%s'" % [i + 1, String(lo.base[i]), String(b._base_slots[i])])
		"dry":
			if b.time_alive > 1.0 and steps % 10 == 0:
				b._gain_xp(b._xp_need())   # a card pick three times a second: far more picks than any stage gives
				b._c2a_since = 100.0   # (c2a: the pick bank would gather these into a few stops of four; here every pick is to open at once, so the pool does run dry)
				b._c2a_wait = 100.0

func _tick_bounty() -> void:
	if not _first("rule", 0.0):
		return
	var kind := Bounties.kind_of(int(c.stage))
	_expect(String(b.bounty) == kind, "the fight has bounty '%s', the stage carries '%s'" % [String(b.bounty), kind])
	match kind:
		"no_ability": _expect(not b._ability_open(), "Bare Hands: the ability is still open")
		"no_pulse": _expect(not b._pulse_open(), "Quiet Core: the Core Pulse is still open")
		"three_slots": _expect(not bool(b._base_open[3]) and String(b._base_slots[3]) == "", "Short Deck: base slot 4 is not dark")
		"glass":
			var full: float = float(Heroes.stats(before).get("hp", 100.0))
			_expect(b.pilot_hp_max < full * 0.95, "Glass Hero: his health is not cut (%d of %d)" % [int(b.pilot_hp_max), int(full)])

func _tick_hero() -> void:
	var t: float = b.time_alive
	var hid := String(c.hero)
	var hc := Cards.hero_card(hid)
	if _first("start", 0.0):
		_expect(String(b._hero_id) == hid, "the fight has hero %s" % String(b._hero_id))
		_expect(String(GearData.WEAPON_CLASS.get(b.weapon_id, "")) == String(c.cls), "the fight has weapon %s, not his %s" % [String(b.weapon_id), String(c.cls)])
		# the wingmate is switched off in the game (Heroes.WINGMATE): then nobody may ride along, even with one saved
		_expect((String(b._wing_id) != "") == Heroes.WINGMATE, "the wingmate is %s but Heroes.WINGMATE is %s" % ["in the fight" if String(b._wing_id) != "" else "missing", str(Heroes.WINGMATE)])
	if t >= 2.0 and t < 19.0 and steps % 60 == 0:
		b._gain_xp(b._xp_need())   # a card pick every two seconds, so evolution picks come up inside the 25 s
	if t >= 3.0 and hc != "" and steps % 20 == 0:
		_force(hc)                 # his own card, up to its top level
	if _first("ability", 4.0):
		_fire_ability()
	if _first("wing", 6.0):
		b._wing_t = 0.0            # the wingmate fires on the next crowd
	if _first("pulse", 8.0):
		_fire_pulse()
	if _first("evos", 10.0):       # his signature and three of the nine evolutions (every class meets all nine across the heroes)
		var i: int = Heroes.ORDER.find(hid) * 3 + Arsenal.ORDER.find(String(c.cls))
		for k in 3:
			_force(GEN_EVOS[(i + k) % GEN_EVOS.size()])
		_force("sig_" + hid)
		if b.card_levels.has("afterburner"):
			_force("overdrive")
	if _first("od", 14.0) and int(b._od_need) > 0:
		b._od_t = b._od_len        # Overdrive is firing (Afterburner leaves its wake while it does)
	if _first("ability2", 18.0):
		_fire_ability()
	if _first("buttons", 20.0):    # the pause menu, the Your cards list and the AUTO button, each opened and closed
		b._toggle_pause()
		_expect(bool(b.paused), "the pause button did not pause the fight")
		b._toggle_pause()
		_expect(not bool(b.paused), "the pause menu did not resume the fight")
		b._toggle_cards()
		_expect(bool(b.paused), "the Your cards list did not open")
		b._toggle_cards()
		_expect(not bool(b.paused), "the Your cards list did not close")
		var auto0: bool = b.auto_on
		b._toggle_auto()
		_expect(bool(b.auto_on) != auto0, "the AUTO button did nothing")
		b._toggle_auto()

func _tick_base() -> void:
	var bset: Array = BASE_SETS[int(c.set)]
	if _first("start", 0.0):
		for i in 4:
			_expect(String(b._base_slots[i]) == String(bset[i]), "base slot %d should hold %s, holds '%s'" % [i + 1, String(bset[i]), String(b._base_slots[i])])
		for id in bset:
			_expect(b._base_perks.has(id), "%s at level 10 has no perk in the fight" % String(id))
			_expect(b._bld_evo.has(id), "%s at level 10 is not evolved in the fight" % String(id))
		var want: Dictionary = Base.themes_for(bset)   # the themes these four make (Base.THEMES)
		for th in want:
			_expect(int(b._themes_on.get(th, 0)) == int(want[th]), "the theme %s is not live at step %d" % [String(th), int(want[th])])
	if _first("bcards", 1.0):      # each building s own base card
		for id in bset:
			for cid in Cards.CARDS:
				if bool(Cards.CARDS[cid].get("bcard", false)) and String(Cards.CARDS[cid].building) == String(id):
					_force(cid)
					_expect(b._bcards.has(cid), "the base card %s is not live after it was taken" % String(cid))
	if _first("pairs", 2.0):       # each building s paired attack card to its top: its bond comes up on the evolution picks this opens
		for bid in Cards.BONDS:
			if bset.has(String(Cards.BONDS[bid].building)):
				var pc := String(Cards.BONDS[bid].card)
				for n in int(Cards.CARDS[pc].max):
					_force(pc)
	if _first("bonds", 3.0):       # a bond the picks did not bring is put in by hand
		for bid in Cards.BONDS:
			if bset.has(String(Cards.BONDS[bid].building)):
				_force(bid)
				_expect(b._bonds.has(bid), "the bond %s is not live after it was taken" % String(bid))
	if _first("evos", 4.0):
		for k in 3:
			_force(GEN_EVOS[(int(c.set) * 3 + k) % GEN_EVOS.size()])
		_force("core_overload")
		_force("core_overload")
	if _first("ability", 5.0):
		_fire_ability()
	if _first("pulse", 6.0):
		_fire_pulse()
	if _first("break", 18.0):      # the shield breaks (Aegis Dome, the emergency shield, the reflect)
		b._pulse_live = 0.0
		b._hurt_base(b.shield + 1.0)
	if _first("low", 24.0):        # the hero is nearly down (Trauma Ward)
		b.pilot_hp = maxf(b.pilot_hp_max * 0.2, 1.0)
	if _first("pulse2", 30.0):
		_fire_pulse()
	if _first("hull", 36.0):
		b._pulse_live = 0.0
		b._hurt_base(6.0)

# ------------------------------------------------------------------ is the fight healthy?
func _sane() -> bool:
	for k in WATCH:
		var v: float = float(b.get(k))
		if is_nan(v) or is_inf(v) or v < -0.001:
			_fail("%s became %s at %ds (wave %d)" % [k, str(v), int(b.time_alive), int(b.wave_index) + 1])
			return false
	if b.pilot_hp > b.pilot_hp_max + 0.01 or b.shield > b.shield_max + 0.01 or b.hull > b.hull_max + 0.01:
		_fail("more than the maximum at %ds: health %.1f / %.1f, shield %.1f / %.1f, hull %.1f / %.1f" % [int(b.time_alive), b.pilot_hp, b.pilot_hp_max, b.shield, b.shield_max, b.hull, b.hull_max])
		return false
	if b.pilot_hp_max <= 0.0 or b.damage_mult <= 0.0 or b.fire_rate_mult <= 0.0:
		_fail("a number that must be above zero is not: max health %.2f, damage x%.3f, fire rate x%.3f" % [b.pilot_hp_max, b.damage_mult, b.fire_rate_mult])
		return false
	var sp: Vector2 = b.soldier_pos
	if is_nan(sp.x) or is_nan(sp.y) or is_inf(sp.x) or is_inf(sp.y):
		_fail("the hero s position became %s" % str(sp))
		return false
	if steps % 15 == 0:
		for e in b.enemies:
			var ep: Vector2 = e.pos
			if is_nan(float(e.hp)) or is_inf(float(e.hp)) or is_nan(ep.x) or is_nan(ep.y) or is_inf(ep.x) or is_inf(ep.y):
				_fail("a %s has health %s at %s (wave %d, %ds)" % [String(e.type), str(e.hp), str(ep), int(b.wave_index) + 1, int(b.time_alive)])
				return false
	return true

func _alive() -> bool:
	var hp_sum := 0.0
	for e in b.enemies:
		hp_sum += float(e.hp)
	var sig := "%d|%d|%d|%d|%d|%d" % [int(b.kills), int(b.wave_index), b.enemies.size(), b.wave_queue.size(), int(hp_sum), b._lanes.size()]
	if sig != _last_sig:
		_last_sig = sig
		_last_change = b.time_alive
	if b.time_alive - _last_change > STALL_S:
		_fail("STALLED: nothing changed for %d s at %ds (wave %d of %d, %d bugs on the field, %d waiting)%s" % [int(STALL_S), int(b.time_alive), int(b.wave_index) + 1, b.waves.size(), b.enemies.size(), b.wave_queue.size(), _left()])
		return false
	if b.time_alive > float(c.get("max_t", MAX_T)):
		_fail("did not end within %d s of fight time (wave %d of %d, %d bugs on the field, %d waiting)%s" % [int(c.get("max_t", MAX_T)), int(b.wave_index) + 1, b.waves.size(), b.enemies.size(), b.wave_queue.size(), _left()])
		return false
	return true

func _left() -> String:
	var out := ""
	var n := 0
	for e in b.enemies:
		if n >= 5:
			break
		n += 1
		out += "; %s %s at %s hp %.1f/%.1f state %s" % [String(e.type), String(e.get("variant", "-")), str(Vector2(e.pos).round()), float(e.hp), float(e.hp_max), String(e.state)]
	return out

# ------------------------------------------------------------------ a fight is over
func _fight_over() -> void:
	_fight_s += b.time_alive
	fights += 1
	var won: bool = b.stage_cleared
	var lost: bool = b.game_over
	var kind := String(c.kind)
	if _after_play:   # the plain fight started after a special mode, the way Home s PLAY starts one
		if fails.is_empty():
			_expect(not b._is_trial() and not bool(b.horde), "after the %s fight, Home s PLAY started that mode AGAIN instead of the stage" % kind)
			_expect(int(b.stage) == int(before.get("selected_stage", 1)), "after the %s fight, Home s PLAY started stage %d, Home has stage %d picked" % [kind, int(b.stage), int(before.get("selected_stage", 1))])
			_expect(bool(b.elite) == bool(before.get("selected_elite", false)), "after the %s fight, Home s Standard / Elite pick changed" % kind)
		_end_case()
		return
	if (kind == "normal" or kind == "lose") and phase == 1:   # the few seconds played after Next stage / Retry
		_end_case()
		return
	_outcome = "WON" if won else ("LOST" if lost else "stopped")
	if lost and not _once.has("down"):
		notes.append("lost by itself in wave %d of %d: %s" % [int(b.wave_index) + 1, b.waves.size(), "the base fell" if b.hull <= 0.0 else "the hero fell"])
	if not fails.is_empty():   # the fight itself went wrong: the save says nothing more
		_end_case()
		return
	if kind == "preview":
		_expect(_file_text() == _file0, "the Try window changed the save file")
		_expect(not won and not lost, "the Try window ended (it should start over by itself)")
		_end_case()
		return
	var after := _read()
	if won or lost:
		_check_end_screen()
	_check_save(after, won, kind)
	var su0 := int(before.get("stage_unlocked", 1))
	var su1 := int(after.get("stage_unlocked", 1))
	var again := false   # the case has another fight to play
	match kind:
		"normal":
			var st := int(c.stage)
			if won:
				_expect(su1 == maxi(st + 1, su0), "after a win of stage %d stage_unlocked is %d" % [st, su1])
				var stars: int = int(Dictionary(after.get("stars", {})).get(str(st), 0))
				_expect(stars >= 1 and stars <= 3, "stage %d won with %d stars saved" % [st, stars])
				_expect(int(after.get("pilot_xp", 0)) > int(before.get("pilot_xp", 0)), "a first clear gave no pilot XP")
				if st >= StageData.MAX_STAGE:
					_expect(_find_button(b, "Next stage") == null, "a Next stage button after the last stage")
				elif FM.win_detour(after, st):
					# THE FIRST MINUTES (10 Dec): the first win of a NEW save has ONE button, BUILD ("Your base awaits"); it
					# leads Home, where the walk to the first building runs (never in a fight: this tool cannot get stuck in it)
					_expect(_find_button(b, "BUILD") != null and _find_button(b, "Next stage") == null and _find_button(b, "Play again") == null, "the first win of a new save: one button, BUILD (no Next stage, no Play again)")
					_expect(Dictionary(Base.read(after).levels).is_empty() and bool(b._fm_off), "a new save's stage 1: no building, the core asleep")
				elif fails.is_empty():   # the Next stage button: the next stage starts, paid for, and Home follows
					_expect(_press(b, "Next stage"), "no Next stage button after a win")
					_expect(int(b.stage) == st + 1 and not b.stage_cleared and b.time_alive < 0.01, "Next stage did not start stage %d" % (st + 1))
					var s2 := _read()
					_expect(int(s2.get("selected_stage", 0)) == st + 1, "Next stage left Home on stage %d" % int(s2.get("selected_stage", 0)))
					_expect(int(s2.get("energy", 0)) == int(after.get("energy", 0)) - Energy.cost(false, st + 1), "Next stage: power %d -> %d, stage %d costs %d" % [int(after.get("energy", 0)), int(s2.get("energy", 0)), st + 1, Energy.cost(false, st + 1)])
					phase = 1
					_stop_at = 4.0
					again = true
			else:
				_expect(su1 == su0, "a lost stage moved stage_unlocked from %d to %d" % [su0, su1])
		"elite_cap":
			var top: int = StageData.elite_top(after)
			_expect(int(after.get("elite_unlocked", 1)) == int(c.stage) + 1 and su1 == su0, "an Elite win: elite_unlocked %d, stage_unlocked %d -> %d" % [int(after.get("elite_unlocked", 1)), su0, su1])
			if _find_button(b, "Next stage") != null and int(c.stage) + 1 > top:
				_press(b, "Next stage")
				notes.append("NOT A FAIL, FOR THE OWNER: after an Elite win at the top of the Elite ladder (Standard cleared to %d, so Elite goes to %d), Next stage %s Elite %d" % [su0 - 1, top, "starts" if bool(b.elite) and int(b.stage) == int(c.stage) + 1 and not b.stage_cleared else "does not start", int(c.stage) + 1])
		"elite":
			_expect(su1 == su0, "an Elite fight moved stage_unlocked from %d to %d" % [su0, su1])
			_same(before, after, "stars", "an Elite fight wrote stage stars")
			if won:
				_expect(int(after.get("elite_unlocked", 1)) == int(c.stage) + 1, "an Elite win left elite_unlocked at %d" % int(after.get("elite_unlocked", 1)))
			else:
				_same(before, after, "elite_unlocked", "a lost Elite fight moved the Elite ladder")
		"lose":
			_expect(lost, "the base was brought down but the fight did not end as lost")
			_expect(su1 == su0, "a lost stage moved stage_unlocked from %d to %d" % [su0, su1])
			_same(before, after, "stars", "a lost stage wrote stars")
			_expect(_end_title() == "BASE LOST", "the lost screen says '%s'" % _end_title())
			if fails.is_empty():   # Retry starts the stage over
				_expect(_press(b, "Retry"), "no Retry button on the lost screen")
				_expect(not b.game_over and int(b.wave_index) == 0 and b.time_alive < 0.01, "Retry did not start the stage over")
				_expect(int(_read().get("energy", 0)) == int(after.get("energy", 0)) - Energy.cost(false, int(c.stage)), "Retry did not cost the stage s power")
				phase = 1
				_stop_at = 6.0
				again = true
		"daily":
			_special(after, su0, su1, kind)
			if won and phase == 0:
				_expect(int(after.get("daily_day", -1)) == Promotion.day(), "the daily win did not mark today")
				var stp := Promotion.daily_steps_taken(after)   # Today s Mission: three steps, each paid once a day; a fresh save wins day 1 of a streak
				_expect(stp >= 1 and Promotion.daily_streak(after) == 1, "the mission win: %d steps taken, streak %d" % [stp, Promotion.daily_streak(after)])
				var cr0 := 0
				var cr1 := 0
				for si in stp:
					cr0 += int(Promotion.daily_step_reward(before, si, 0).get("crystals", 0))
					cr1 += int(Promotion.daily_step_reward(before, si, 1).get("crystals", 0))
				var got := int(after.get("crystals", 0)) - int(before.get("crystals", 0))
				_expect(got >= cr0 and got <= cr1, "the mission reward (%d steps): crystals %d -> %d (wanted +%d to +%d)" % [stp, int(before.get("crystals", 0)), int(after.get("crystals", 0)), cr0, cr1])
				_expect(_mat(after, "key_u") == _mat(before, "key_u"), "the mission reward (%d steps): step 2 pays Alloy, no Keycard" % stp)
				_expect(int(after.get("coins", 0)) >= int(before.get("coins", 0)) + 200 + 30 * int(b.stage), "the daily reward: coins %d -> %d" % [int(before.get("coins", 0)), int(after.get("coins", 0))])
				again = _win_again(after)
			elif won and phase == 1:
				_expect(int(after.get("crystals", 0)) == int(_prev.get("crystals", 0)) and _mat(after, "key_u") == _mat(_prev, "key_u"), "the daily reward was paid a second time on the same day")
			else:
				_same(before, after, "daily_day", "a lost daily challenge marked the day as won")
		"bossrush":
			_special(after, su0, su1, kind)
			# the endless ladder: it only ends by falling; the rounds cleared are the score
			var n: int = int(b.wave_index)
			var br: Dictionary = after.get("bossrush", {}) if after.get("bossrush") is Dictionary else {}
			_expect(not won, "an endless Boss Rush ended as a win")
			if n < RUSH_TO:
				notes.append("the hero fell by himself after %d rounds (the driver ends it at %d)" % [n, RUSH_TO])
			_expect(int(br.get("n", 0)) == n and (n == 0 or float(br.get("t", 0.0)) > 0.0), "a rush of %d rounds saved %s" % [n, str(br)])
			_expect(int(br.get("paid", 0)) == (n / BossRush.MILE) * BossRush.MILE, "milestones paid to %d after %d rounds" % [int(br.get("paid", 0)), n])
			_expect(int(after.get("coins", 0)) >= int(before.get("coins", 0)) + BossRush.round_coins(BossRush.stage(before)) * n, "a rush of %d: coins %d -> %d" % [n, int(before.get("coins", 0)), int(after.get("coins", 0))])
		"horde":
			_special(after, su0, su1, kind)
			var reached: int = int(b.wave_index) + 1
			if phase == 0:
				if reached < HORDE_TO:
					notes.append("the hero fell by himself in wave %d (the driver ends it at %d)" % [reached, HORDE_TO])
				_expect(int(after.get("best_horde", 0)) == reached, "Horde ended in wave %d, best_horde saved as %d" % [reached, int(after.get("best_horde", 0))])
				_expect(_end_title() == "WAVE %d" % reached and _end_has("NEW BEST"), "the Horde end screen says '%s' (no NEW BEST?) after a first run" % _end_title())   # (w2_end: an endless run ends on its result)
				_expect(_press(b, "Retry"), "no Retry button on the Horde end screen")
				c["best"] = reached
				phase = 1
				again = true
			else:   # a second, shorter run must not lower the best
				_expect(reached < int(c.best), "the second Horde run went as far as the first (driver)")
				_expect(int(after.get("best_horde", 0)) == int(c.best), "a second Horde run to wave %d overwrote the best of %d with %d" % [reached, int(c.best), int(after.get("best_horde", 0))])
				_expect(_end_title() == "WAVE %d" % reached and not _end_has("NEW BEST"), "a shorter second Horde run shows '%s' (or a NEW BEST)" % _end_title())
		"event":
			_special(after, su0, su1, kind)
			var ev: Dictionary = after.get("event", {}) if after.get("event") is Dictionary else {}
			var want: int = Events.points_for(won, b.hull / maxf(b.hull_max, 1.0), b._hp_share())
			_expect(int(ev.get("points", 0)) == want and want > 0, "event points saved %d, the fight earned %d" % [int(ev.get("points", 0)), want])
			_expect(int(ev.get("week", -1)) == Events.week(), "the event points are filed under week %d, this is week %d" % [int(ev.get("week", -1)), Events.week()])
			_expect(int(after.get("event_tokens", 0)) == int(before.get("event_tokens", 0)) + want, "event tokens %d -> %d for %d points" % [int(before.get("event_tokens", 0)), int(after.get("event_tokens", 0)), want])
			_expect(String(Events.theme().id) == String(c.theme), "the forced theme %s was not the one fought (%s)" % [String(c.theme), String(Events.theme().id)])
			if Events.has_loadout():
				for k in OWN_KEYS:
					_same(before, after, k, "a borrowed-kit week changed the player s own '%s'" % k)
		"promo":
			_special(after, su0, su1, kind)
			if won:
				_expect(int(after.get("promotion", 0)) == int(c.rank) + 1, "a won trial of rank %d left promotion at %d" % [int(c.rank), int(after.get("promotion", 0))])
				_expect(int(after.get("pilot_xp", 0)) >= int(before.get("pilot_xp", 0)) + Promotion.XP_BONUS, "a promotion gave no XP bonus")
				_expect(_end_title() == "PROMOTED!", "the promotion screen says '%s'" % _end_title())
			else:
				_same(before, after, "promotion", "a lost trial changed the rank")
		"etrial":
			_special(after, su0, su1, kind)
			var el := String(c.el)
			var steps_done: int = int(Dictionary(after.get("etrials", {})).get(el, 0)) if after.get("etrials") is Dictionary else 0
			if won:
				_expect(steps_done == int(c.step) + 1, "a won element step %d left the ladder at %d" % [int(c.step), steps_done])
				var hid := Promotion.etrial_hero(el)
				_expect(Heroes.shards(Heroes.read(after), hid) == Heroes.shards(Heroes.read(before), hid) + int(Promotion.ETRIAL_SHARDS[int(c.step)]), "the element step paid no hero shards")
				_expect(_mat(after, Materials.essence_of(el)) == _mat(before, Materials.essence_of(el)) + 2, "the element step paid no essence")
				_expect(int(after.get("coins", 0)) >= int(before.get("coins", 0)) + int(Promotion.ETRIAL_COINS[int(c.step)]), "the element step paid no coins")
			else:
				_expect(steps_done == 0, "a lost element step moved the ladder")
		"bounty":
			_special(after, su0, su1, kind)
			again = _check_bounty(after, won)
		"lose_bounty":
			_special(after, su0, su1, kind)
			_expect(lost, "the base was brought down but the bounty fight did not end as lost")
			_same(before, after, "bounties", "a lost bounty was written as done")
			_expect(int(after.get("energy", 0)) == int(before.get("energy", 0)) + Energy.cost(false, int(c.stage)), "a lost bounty: power %d -> %d (its %d should come back)" % [int(before.get("energy", 0)), int(after.get("energy", 0)), Energy.cost(false, int(c.stage))])
			_expect(_end_title() == "BOUNTY FAILED", "the lost bounty screen says '%s'" % _end_title())
		"hero":
			# (2026-12-02: no "evolution every three hero cards" any more; an evolution comes when its main card is at the
			# top and its partner was taken once, so a short fight may see none. His signature is still checked below.)
			if evos == 0:
				notes.append("no evolution was ready in %d picks (main card + partner rule)" % picks)
			_expect(picks >= 6, "only %d card picks in the fight" % picks)
			if Heroes.WINGMATE:
				_expect(b._wing_t > 0.0, "the wingmate never fired (%d bugs on the field at the end)" % b.enemies.size())
			_expect(b.card_levels.has("sig_" + String(c.hero)), "his signature evolution is not in the fight")
			var hc := Cards.hero_card(String(c.hero))
			_expect(int(b.card_levels.get(hc, 0)) == int(Cards.CARDS[hc].max), "his own card %s stopped at level %d" % [hc, int(b.card_levels.get(hc, 0))])
		"dry":   # the pool ran dry and the fight went on (a pick with nothing to take would have failed the case in _pick)
			_expect(b._offer().is_empty(), "the card pool never ran dry in %d picks: this case did not test what it is for" % picks)
			if bool(b.picking): print("DRYDBG offer=", b._offer(), " evo_due=", b._evo_due, " panel=", b._card_panel.visible, " ready=", Cards.evos_ready(b._hero_id, b._hero_lv, b.card_levels, b._drone_on), " bonds=", Cards.bonds_open(b.card_levels, b._fielded()))
			_expect(not bool(b.picking), "the fight is waiting on a card pick with nothing to offer")
			notes.append("the pool ran dry after %d picks; the fight played on to %ds" % [picks, int(b.time_alive)])
		"base":
			for bid in Cards.BONDS:
				if BASE_SETS[int(c.set)].has(String(Cards.BONDS[bid].building)):
					_expect(b._bonds.has(bid), "the bond %s was not live at the end" % String(bid))
			notes.append("%d of 4 bonds came up on evolution picks by themselves" % _real_bonds)
		"run":
			_special(after, su0, su1, kind)
			var run: Dictionary = after.get("run", {}) if after.get("run") is Dictionary else {}
			_expect(not run.is_empty(), "no run in the save after an Expedition fight")
			if won:
				_expect(bool(run.get("alive", false)) or bool(run.get("won", false)), "a won stop left the run dead")
				_expect(bool(run.get("won", false)) or Runs.stage_i(run) * 10 + int(run.get("step", 0)) > int(c.get("step_before", 0)), "a won stop did not move the run on (%d -> stage %d step %d)" % [int(c.get("step_before", 0)), Runs.stage_i(run), int(run.get("step", 0))])
			else:
				_expect(not bool(run.get("won", false)) and (Runs.over(run) or Runs.lives_left(run) < int(c.get("lives_before", Runs.max_lives(run)))), "a lost stop cost neither a life nor the run")   # (against his lives before the fight: Spare Wings can hold him above LIVES)
			if fails.is_empty():   # the end screen s one button leads back to the map
				_prev = after
				if _press(b, "Continue") or _press(b, "See the run"):
					b = null   # the scene change frees the fight
					_state = "wait_page"
					_wait = 0
					return
				_fail("no Continue / See the run button on the Expedition end screen")
	_prev = after
	if again and fails.is_empty():
		steps = 0
		_last_sig = ""
		_last_change = 0.0
		_once = {}
		return   # the same fight node plays on (Retry / Play again / Next stage started a stage)
	if fails.is_empty() and SPECIAL.has(kind) and kind != "run":
		_drop_battle()   # the mode is over; now what Home s PLAY does next
		_after_play = true
		_spawn_battle()
		_stop_at = 2.0
		return
	_end_case()

# a mode that is not the campaign: no stage opens, no stars, the Elite ladder stays
func _special(after: Dictionary, su0: int, su1: int, kind: String) -> void:
	_expect(su1 == su0, "a %s fight moved stage_unlocked from %d to %d" % [kind, su0, su1])
	_same(before, after, "stars", "a %s fight wrote stage stars" % kind)
	_same(before, after, "elite_unlocked", "a %s fight moved the Elite ladder" % kind)
	_same(before, after, "selected_stage", "a %s fight changed the stage picked on Home" % kind)

func _check_end_screen() -> void:
	var ep: Control = b._end_panel
	_expect(ep != null and ep.visible and ep.get_child_count() >= 2, "the fight ended but no end screen was built")
	_expect(_end_title() != "", "the end screen has no title")
	if not notes.has("end screen: " + _end_title()):
		notes.append("end screen: " + _end_title())

func _check_save(after: Dictionary, _won: bool, kind: String) -> void:
	if after.is_empty():
		_fail("the save file is empty or unreadable after the fight")
		return
	if kind != "run":   # LEAVE, GET STRONGER, COME BACK: nothing but its own fights may touch an Expedition attempt
		_same(before, after, "run", "a %s fight changed the Expedition attempt waiting in the save" % kind)
		_same(before, after, "exped", "a %s fight changed the Expedition ladder" % kind)
	_expect(int(after.get("coins", 0)) >= int(before.get("coins", 0)), "coins went DOWN: %d -> %d" % [int(before.get("coins", 0)), int(after.get("coins", 0))])
	_expect(String(after.get("selected_mode", "normal")) == "normal", "the save still asks for mode '%s' after the fight" % String(after.get("selected_mode", "")))
	for k in ["coins", "crystals", "energy", "pilot_xp", "stage_unlocked", "best_score", "best_kills", "event_tokens"]:
		var v: float = float(after.get(k, 0))
		_expect(not is_nan(v) and not is_inf(v) and v >= 0.0, "the save has %s = %s" % [k, str(after.get(k))])
	for block in ["parts", "materials"]:
		if after.get(block) is Dictionary:
			for k in after[block]:
				var v: float = float(after[block][k])
				_expect(not is_nan(v) and v >= 0.0, "the save has %s.%s = %s" % [block, String(k), str(after[block][k])])
				if before.get(block) is Dictionary and kind != "run":
					_expect(v >= float(Dictionary(before[block]).get(k, 0)), "%s.%s went down: %s -> %s" % [block, String(k), str(Dictionary(before[block]).get(k, 0)), str(v)])

# a bounty: paid once, and never again
func _check_bounty(after: Dictionary, won: bool) -> bool:
	var st := int(c.stage)
	var done_n := 0
	for s in Bounties._done_list(after):
		done_n += 1 if int(s) == st else 0
	if not won:
		_expect(done_n == 0, "a lost bounty is in the done list")
		notes.append("bounty fight lost by itself")
		return false
	var res: Dictionary = b._bounty
	if phase == 0:
		if bool(res.get("paid", false)):
			var r := Bounties.reward(st)
			_expect(done_n == 1, "a paid bounty is in the done list %d times" % done_n)
			_expect(int(after.get("crystals", 0)) == int(before.get("crystals", 0)) + int(r.crystals), "the bounty: crystals %d -> %d, the reward is %d" % [int(before.get("crystals", 0)), int(after.get("crystals", 0)), int(r.crystals)])
			for k in r:
				if String(k) != "crystals":
					_expect(_mat(after, String(k)) == _mat(before, String(k)) + int(r[k]), "the bounty: %s %d -> %d, the reward is %d" % [String(k), _mat(before, String(k)), _mat(after, String(k)), int(r[k])])
			_expect(_end_title() == "BOUNTY WON", "a paid bounty shows '%s'" % _end_title())
			return _win_again(after)
		_expect(done_n == 0 and String(res.get("why", "")) != "", "an unpaid bounty win: done %d, why '%s'" % [done_n, String(res.get("why", ""))])
		notes.append("won but not paid: " + String(res.get("why", "")))
		return false
	_expect(not bool(res.get("paid", true)), "the bounty paid a second time")
	_expect(done_n == 1, "after a second win the bounty is in the done list %d times" % done_n)
	_expect(int(after.get("crystals", 0)) == int(_prev.get("crystals", 0)), "a second bounty win paid crystals again")
	for k in Bounties.reward(st):
		if String(k) != "crystals":
			_expect(_mat(after, String(k)) == _mat(_prev, String(k)), "a second bounty win paid %s again" % String(k))
	return false

# "Play again" on the win screen, then the same fight won at once (the game s own capture hook):
# whatever pays once must not pay now. True = the caller should let that second ending be checked.
func _win_again(after: Dictionary) -> bool:
	if not fails.is_empty():
		return false
	if not _press(b, "Play again"):
		_fail("no Play again button on the win screen")
		return false
	_expect(not b.stage_cleared and int(b.wave_index) == 0, "Play again did not start the fight over")
	_prev = _read()
	_expect(int(_prev.get("coins", 0)) == int(after.get("coins", 0)), "Play again changed the coins")
	phase = 1
	b._dbg_win()
	_check_end_screen()
	var kind := String(c.kind)
	var a2 := _read()
	_check_save(a2, true, kind)
	if kind == "daily":
		var t0 := Promotion.daily_steps_taken(_prev)   # the second win is a clean one (all three steps): it pays only the steps the first did not
		_expect(Promotion.daily_steps_taken(a2) == 3, "a clean second win left the steps at %d" % Promotion.daily_steps_taken(a2))
		var due := 0
		for si in range(t0, 3):
			due += int(Promotion.daily_step_reward(_prev, si, 0).get("crystals", 0))
		_expect(int(a2.get("crystals", 0)) == int(_prev.get("crystals", 0)) + due and _mat(a2, "key_u") == _mat(_prev, "key_u"), "a mission step was paid a second time on the same day (steps before %d: crystals %d -> %d, due %d)" % [t0, int(_prev.get("crystals", 0)), int(a2.get("crystals", 0)), due])
		_expect(Promotion.daily_streak(a2) == 1, "a second win on the same day moved the streak")
	else:
		_check_bounty(a2, true)
	notes.append("played again and won again: nothing paid twice")
	return false

# ------------------------------------------------------------------ the Expedition, on its real page
func _run_page(page: Node) -> void:
	var d := _read()
	var run: Dictionary = Runs.active(d)
	if run.is_empty():
		if d.get("run") is Dictionary and bool(d.run.get("claimed", false)):
			_run_done(d)
			return
		if _run_seen.has("start"):
			_fail("the run vanished from the save")
			_end_case()
			return
		_run_seen.append("start")
		page._start(int(c.planet))   # the planet s START button
		var d2 := _read()
		_expect(not Runs.active(d2).is_empty() and int(Runs.active(d2).get("exp", 0)) == 1 and int(Runs.active(d2).get("stages", 0)) == 3, "START did not begin expedition 1 (3 stages)")
		_expect(int(d2.get("energy", 0)) == int(d.get("energy", 0)) - Energy.STAGE_COST, "a run should cost one stage of power: %d -> %d" % [int(d.get("energy", 0)), int(d2.get("energy", 0))])
		if not fails.is_empty():
			_end_case()
		return   # the page has filled itself again: the next frame takes the first stop
	if Runs.over(run):
		c["run_final"] = run.duplicate(true)
		c["coins_before_collect"] = int(d.get("coins", 0))
		if not (_press(page, "COLLECT") or _press(page, "CLOSE")):
			_fail("the run is over but the page has no COLLECT button")
			_end_case()
		return
	if Runs.prize_due(run):   # THE ELITE PRIZE (2026-11-27): its sheet opens by itself half a second after the page; take the first card
		if not page._sheet_take.is_valid():
			_prize_wait += 1
			if _prize_wait > 3000:
				_fail("a won elite left a prize, but its sheet never opened on the map page")
				_end_case()
			return
		_prize_wait = 0
		_expect(page._sheet_pick.size() >= 2, "the elite prize sheet has no cards to pick from")
		var offers: Array = Runs.prize_offers(d, run)
		var n0 := RouteCards.count(run)
		var picks := Runs.prize_picks(d, run)
		var kind_p := String(run.get("prize_k", "fight"))
		page._dbg_pick(0)
		var rp: Dictionary = Runs.active(_read())
		_expect(not Runs.prize_due(rp), "taking the elite prize left it waiting")
		_expect(RouteCards.count(rp) == n0 + picks and picks == (2 if kind_p == "elite" else Runs.start_picks(int(run.get("exp", 1))) if kind_p == "card" else 1), "the %s pick did not add %d Expedition card(s): %d -> %d" % [kind_p, picks, n0, RouteCards.count(rp)])
		_expect(Runs.card_levels(rp).is_empty(), "campaign cards were carried in an Expedition under its own cards")
		_expect(int(rp.get("step", -1)) == int(run.get("step", 0)), "taking the elite prize moved the run on")
		notes.append("pick after a %s: %d of %s" % [kind_p, picks, str(offers)])
		if not fails.is_empty():
			_end_case()
		return
	if page.get("_ld") != null and not _run_seen.has("stone"):   # THE LANDED MAP left on a stone (a crash mid-hop, an old save): he must still have somewhere to go
		_run_seen.append("stone")
		_ld_stone_check(page, run)
		if not fails.is_empty():
			_end_case()
			return
	var kinds: Array = Runs.nodes(run, int(run.get("step", 0)))
	# straight up his own lane (the standard lane from the pad) unless a kind not yet seen is on offer
	var own := 1 if int(run.get("step", 0)) == 0 else int(run.get("at", 0))
	var kind := Runs.kind_at(run, int(run.get("step", 0)) + 1, own) if Runs.links(run).has(own) else String(kinds[0])
	var wants := ["card", "works", "supply", "rest"]
	if int(run.get("step", 0)) >= 3:
		wants.append("elite")   # an elite only once he carries some cards: it is a real risk now, and this case is here to play a WHOLE run
	for want in wants:   # every kind of stop once, when the map offers it
		if kinds.has(want) and not _run_seen.has(want):
			kind = want
			break
	if not _run_seen.has(kind):
		_run_seen.append(kind)
	var step0 := int(run.get("step", 0))
	c["step_before"] = Runs.stage_i(run) * 10 + step0
	c["lives_before"] = Runs.lives_left(run)   # (a lost stop must cost one: compared after the fight)
	c["stops"] = String(c.get("stops", "")) + ("" if String(c.get("stops", "")) == "" else ", ") + kind
	page._take(kind)   # what tapping that stop does
	if Runs.is_fight(kind):
		_state = "wait_battle"
		_wait = 0
		return
	# a station (the Star Route, 2026-11-26): its bottom sheet is up; pick the first offer and press its one gold button
	_expect(page._sheet_take.is_valid(), "the %s sheet has no button to take it" % kind)
	_expect(kind == "rest" or page._sheet_pick.size() >= 2, "the %s sheet has no offers to pick from" % kind)
	var cards0 := 0
	for id in Runs.card_levels(run):
		cards0 += int(Runs.card_levels(run)[id])
	page._dbg_pick(0)
	var r2: Dictionary = Runs.active(_read())
	if RouteCards.on(run):
		cards0 = RouteCards.count(run)
	if kind == "card":
		var cards1 := 0
		for id in Runs.card_levels(r2):
			cards1 += int(Runs.card_levels(r2)[id])
		if RouteCards.on(r2):
			cards1 = RouteCards.count(r2)
		_expect(cards1 == cards0 + 1, "the Signal beacon did not add a card to the run (%d -> %d)" % [cards0, cards1])
	_expect(int(r2.get("step", -1)) == step0 + 1, "the %s stop did not move the run on (step %d -> %d)" % [kind, step0, int(r2.get("step", -1))])
	if not fails.is_empty():
		_end_case()

# every stepping stone of the next gap he could stand on (run.on set, run.to not): the landed map offers a stop
func _ld_stone_check(page: Node, run: Dictionary) -> void:
	var real: Dictionary = page.run
	var busy: bool = page._busy
	var landing: bool = page._landing
	page._busy = false
	page._landing = false
	var tried := 0
	for k in Runs.SLOTS:
		var r := run.duplicate(true)
		r.erase("to")
		r["on"] = k
		if Runs.links(r).is_empty():
			continue   # (no stone in that slot)
		tried += 1
		page.run = r
		var cs: Array = page._ld_choices()
		_expect(not cs.is_empty(), "the landed map left on stone %d offers no stop (crash mid-hop: the run would be stuck)" % k)
		for ch in cs:
			_expect(Runs.links(r).has(int(ch[1])), "the landed map on stone %d offers a stop it does not reach (%d)" % [k, int(ch[1])])
	page.run = real
	page._busy = busy
	page._landing = landing
	notes.append("landed map on a stone: %d stone(s) checked, each offers a stop" % tried)

func _run_done(d: Dictionary) -> void:
	var run: Dictionary = c.get("run_final", {})
	var won := bool(run.get("won", false))
	var reward := Runs.reward(run)
	_outcome = "EXPEDITION BEATEN (%d stages)" % int(run.get("stages", 0)) if won else "ATTEMPT LOST at stage %d stop %d" % [Runs.stage_i(run) + 1, int(run.get("step", 0)) + 1]
	notes.append("stops taken: " + String(c.get("stops", "")))
	_expect(not won or (int(run.get("stages_done", 0)) == int(run.get("stages", 0)) and int(run.get("stages", 0)) == Runs.stages_of(int(run.get("exp", 1)))), "a beaten expedition cleared %d of %d stages" % [int(run.get("stages_done", 0)), int(run.get("stages", 0))])
	_expect(int(d.get("coins", 0)) == int(c.get("coins_before_collect", 0)) + int(reward.get("coins", 0)), "COLLECT: coins %d -> %d, the reward is %d" % [int(c.get("coins_before_collect", 0)), int(d.get("coins", 0)), int(reward.get("coins", 0))])
	var wins: int = Runs.done(d)
	_expect(wins == (1 if won else 0), "expeditions beaten is %d after a %s attempt" % [wins, "won" if won else "lost"])
	_expect(int(d.get("stage_unlocked", 1)) == int(before.get("stage_unlocked", 1)), "the Expedition moved stage_unlocked")
	_same(before, d, "stars", "the Expedition wrote stage stars")
	if won:
		_expect(int(d.get("crystals", 0)) == int(before.get("crystals", 0)) + int(reward.crystals), "a won run: crystals %d -> %d" % [int(before.get("crystals", 0)), int(d.get("crystals", 0))])
	_end_case()

# ------------------------------------------------------------------ small helpers
func _mat(d: Dictionary, k: String) -> int:
	return int(Materials.read(d).get(k, 0))

func _same(a: Dictionary, z: Dictionary, key: String, text: String) -> void:
	if JSON.stringify(a.get(key)) != JSON.stringify(z.get(key)):
		_fail("%s (%s -> %s)" % [text, JSON.stringify(a.get(key)).left(140), JSON.stringify(z.get(key)).left(140)])

func _fail(text: String) -> void:
	if fails.size() < 8:
		fails.append(text)

func _expect(ok: bool, text: String) -> void:
	if not ok:
		_fail(text)

func _find_button(n: Node, text: String) -> Button:
	if n.is_queued_for_deletion():   # an end screen that was just replaced is still there until the frame ends
		return null
	if n is Button and (n as Button).is_visible_in_tree() and String((n as Button).text).begins_with(text):
		return n as Button
	for ch in n.get_children():
		var f := _find_button(ch, text)
		if f != null:
			return f
	return null

func _press(n: Node, text: String) -> bool:   # a tap on the button that starts with `text`
	var btn := _find_button(n, text)
	if btn == null or btn.disabled:
		return false
	btn.pressed.emit()
	return true

# w2_end: a label on the end card reads exactly `text`
func _end_has(text: String) -> bool:
	return b != null and b._end_panel != null and _has_label(b._end_panel, text)

func _has_label(n: Node, text: String) -> bool:
	if n.is_queued_for_deletion():   # (the card of the run before is still there until the frame ends)
		return false
	if n is Label and String((n as Label).text) == text:
		return true
	for ch in n.get_children():
		if _has_label(ch, text):
			return true
	return false

func _first_label(n: Node) -> String:
	if n.is_queued_for_deletion():
		return ""
	if n is Label and String((n as Label).text) != "":
		return String((n as Label).text)
	for ch in n.get_children():
		var t := _first_label(ch)
		if t != "":
			return t
	return ""

func _end_title() -> String:
	return _first_label(b._end_panel) if b != null and b._end_panel != null else ""

# ------------------------------------------------------------------ a case is over
func _end_case() -> void:
	if _elog.script_errors > 0:
		fails.insert(0, "%d SCRIPT ERROR(s), the first: %s" % [_elog.script_errors, String(_elog.texts[0]) if not _elog.texts.is_empty() else "?"])
	elif _elog.engine_errors > 0:
		notes.append("%d engine error line(s), the first: %s" % [_elog.engine_errors, String(_elog.texts[0]) if not _elog.texts.is_empty() else "?"])
	if fights > 0 and draws == 0 and String(c.kind) != "preview":
		notes.append("never drawn")
	var ok := fails.is_empty()
	var line := "%s  %-28s %-9s %4.0fs fight, %2d fights, %2d picks, %d evo picks, %4.1fs real" % ["PASS" if ok else "FAIL", String(c.name), _outcome, _fight_s, fights, picks, evos, (Time.get_ticks_msec() - _t0) / 1000.0]
	print(line)
	for f in fails:
		print("      FAIL: " + String(f))
	for n in notes:
		print("      note: " + String(n))
	results.append({"name": String(c.name), "ok": ok, "line": line, "fails": fails.duplicate(), "notes": notes.duplicate()})
	_next_case()

func _summary() -> void:
	_state = "done"
	var bad := 0
	print("\nSUMMARY")
	for r in results:
		print(r.line)
		for f in r.fails:
			print("      FAIL: " + String(f))
		bad += 0 if r.ok else 1
	print("\nMODES %s: %d of %d cases passed" % ["OK" if bad == 0 else "FAILED", results.size() - bad, results.size()])
	OS.remove_logger(_elog)
	quit(0 if bad == 0 else 1)
