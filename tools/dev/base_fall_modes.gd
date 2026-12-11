extends SceneTree
# c1base (REVIEW-c1base.md): THE BASE FALL IN EVERY MODE'S LOSE PATH. Headless; needs its OWN save folder (override.cfg), it refuses without one.
# For each mode: a real fight is started the way the game starts it (the save keys the menus write), played a few
# seconds, then the base is brought down through the fight's own damage. Checked: the loss is decided in that frame,
# the card is built and held back, the save does not change during the fall, nothing more is lost, the card shows
# after 1-1.5 s with the mode's own title, the crash note is gone. One case also skips the fall with a tap.
#   godot --headless --fixed-fps 30 --path . --script res://tools/dev/base_fall_modes.gd
const SAVE := "user://skybound_save.json"
var cases: Array = ["normal", "daily", "bossrush", "horde", "event", "promo", "etrial", "bounty", "run", "normal_skip", "normal_hero_down"]
var c := ""
var b: Node = null
var st := ""
var t := 0.0
var wall := 0.0
var fall_wall := 0.0
var s1 := ""
var fails := 0
var total_fail := 0
var pick_t := 0.0
var hull_at_end := 0.0
var results: Array = []

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg: refused")
		quit(1)
		return
	_next()

func _kit(su: int, hero: String = "rook") -> Dictionary:
	var owned: Array = ["rook"]
	if hero != "rook":
		owned.append(hero)
	var briefed: Array = []
	for a in 8:
		briefed.append(a)
	var seen: Array = []
	for eid in StageData.ENEMIES:
		seen.append(String(eid))
	for v in ["armoured", "shielded", "booster", "healer"]:
		seen.append("v_" + v)
	var d := {"version": SaveIO.VERSION, "selected_stage": su, "selected_elite": false, "stage_unlocked": su + 1, "coins": 1000, "crystals": 100,
		"energy": 30, "energy_t": Time.get_unix_time_from_system(), "auto_play": true, "auto_hinted": true, "hints_on": false, "areas_briefed": briefed, "seen_enemies": seen,
		"pilot_xp": Turrets.xp_for_level(12), "sound_on": false, "music_on": false,
		"hero": {"selected": hero, "owned": owned, "levels": {hero: 20}, "def": {hero: 1}, "tiers": {hero: 2}, "shards": {}, "wing": "", "ability": {}},
		"arsenal": {hero: {"equipped": String(Arsenal.first(hero)), "owned": [String(Arsenal.first(hero))], "levels": {String(Arsenal.first(hero)): 8}}}, "one_weapon": true,
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "plating"], "levels": {"shield_gen": 3, "repair_bay": 3, "armory": 3, "plating": 3}}}
	return d

func _next() -> void:
	if b != null and is_instance_valid(b):
		b = null
	if cases.is_empty():
		print("LOSE MODES %s: %d cases, %d failures" % ["OK" if total_fail == 0 else "FAILED", results.size(), total_fail])
		for r in results:
			print("  ", r)
		quit(1 if total_fail > 0 else 0)
		return
	c = cases.pop_front()
	fails = 0
	st = "load"
	t = 0.0
	var d: Dictionary = {}
	match c:
		"normal", "normal_skip", "normal_hero_down":
			d = _kit(12)
		"daily":
			d = _kit(26)
			d["daily_test"] = "dead_eye"
			d["selected_mode"] = "daily"
		"bossrush":
			d = _kit(31)
			d["selected_mode"] = "bossrush"
		"horde":
			d = _kit(16)
			d["selected_mode"] = "horde"
		"event":
			d = _kit(14)
			d["event_theme_test"] = String(Events.THEMES[0].id)
			d["selected_mode"] = "event"
		"promo":
			d = _kit(int(Promotion.RANKS[0].stage))
			d["promotion"] = 0
			Promotion.start(d, 0)
		"etrial":
			d = _kit(12, Promotion.etrial_hero("frost"))
			Promotion.start_etrial(d, "frost", 0)
		"bounty":
			d = _kit(16)
			if not Bounties.start(d, 8):
				_fail("Bounties.start refused")
		"run":
			d = _kit(20)
			var er := Runs.new_run(1, 777)
			Runs.take_prizes(d, er, [String(Runs.prize_offers(d, er)[0])])
			var kind := ""
			for i in 4:
				kind = Runs.go(er, i)
				if kind != "":
					break
			print("  run: first stop is a ", kind, ", lives ", er.get("lives", "?"))
			d["run"] = er
			d["exped"] = {"done": 0, "next_at": 0, "lock_at": 0}
			if Runs.is_fight(kind):
				d["selected_mode"] = "run"
			else:
				_fail("the expedition's first stop is not a fight (%s)" % kind)
	var o := FileAccess.open(SAVE, FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()
	print("CASE ", c)
	change_scene_to_file("res://battle.tscn")

func _fail(m: String) -> void:
	fails += 1
	total_fail += 1
	print("  FAIL (", c, "): ", m)

func _expect(ok: bool, m: String) -> void:
	if not ok:
		_fail(m)

func _save_text() -> String:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	return f.get_as_text() if f else ""

func _first_label(n: Node) -> String:
	if n is Label and String((n as Label).text) != "":
		return String((n as Label).text)
	for k in n.get_children():
		var s := _first_label(k)
		if s != "":
			return s
	return ""

func _buttons(node: Node, o: Array) -> void:
	if node is Button and (node as Button).is_visible_in_tree():
		o.append(node)
	for k in node.get_children():
		_buttons(k, o)

func _mode_on() -> bool:
	match c:
		"daily": return bool(b.daily)
		"bossrush": return bool(b.boss_rush)
		"horde": return bool(b.horde)
		"event": return bool(b.event_run)
		"promo": return int(b.promo) >= 0
		"etrial": return not (b.etrial as Dictionary).is_empty()
		"bounty": return String(b.bounty) != ""
		"run": return bool(b.run_mode)
	return not b._is_trial() and not bool(b.horde)

func _process(d: float) -> bool:
	wall += d
	if st == "load":
		var cs := current_scene
		if cs == null or not cs.is_node_ready() or not ("enemies" in cs) or cs == b:
			return false
		b = cs
		st = "play"
		t = 0.0
		return false
	if b == null or not is_instance_valid(b):
		return false
	if b._brief_panel != null and is_instance_valid(b._brief_panel):
		var bs: Array = []
		_buttons(b, bs)
		for x in bs:
			if String((x as Button).text).to_lower() == "launch":
				(x as Button).pressed.emit()
		return false
	if b.picking:
		pick_t += d
		if pick_t > 0.2:
			pick_t = 0.0
			var offer: Array = []
			for k in b._card_panel.get_children():
				if k.has_meta("pick_id"):
					offer.append(String(k.get_meta("pick_id")))
			if not offer.is_empty():
				b._pick_card(String(offer[0]))
			else:
				b._supply_pick(0)
		return false
	match st:
		"play":
			if not b.paused and not b.game_over and not b.stage_cleared:
				t += d
			if t > 6.0:
				_expect(_mode_on(), "the fight is not in its mode")
				_expect(b._c1b_fall < 0.0, "a fall before the base fell")
				if c == "normal_hero_down":
					b.pilot_hp = 0.0   # the hero falls, the base stands
				else:
					b._pulse_live = 0.0
					for i in 12:
						if b.hull <= 0.0:
							break
						b._hurt_base(100000.0)
					_expect(b.hull <= 0.0, "the base did not fall to the fight's own damage")
				st = "down"
		"down":   # the fight's own _process has seen the hull at 0 by now
			if not b.game_over:
				if wall > 600.0:
					_fail("the fight never ended")
					_done()
				return false
			s1 = _save_text()
			var sv: Dictionary = JSON.parse_string(s1)
			var ep: Control = b._end_panel
			_expect(ep != null and ep.visible and ep.get_child_count() >= 2, "the loss card was not built at once")
			_expect((sv.get("resume", {}) as Dictionary).is_empty() and not bool(sv.get("resume_go", false)), "the crash note is still in the save")
			if c == "normal_hero_down":
				_expect(b._c1b_fall < 0.0 and is_equal_approx(ep.modulate.a, 1.0) and _first_label(ep) == "HERO DOWN", "a fallen hero: no base fall, HERO DOWN at once (title %s)" % _first_label(ep))
				_done()
				return false
			_expect(b._c1b_fall >= 0.0 and not b._c1b_fall_over and ep.modulate.a <= 0.01 and b._c1b_cover != null, "the base fall did not start (fall %.2f, card alpha %.2f)" % [b._c1b_fall, ep.modulate.a])
			var h0: float = b.hull
			var sh0: float = b.shield
			var hp0: float = b.pilot_hp
			var coins0: int = int(b.coins_earned)
			b._hurt_base(500.0)
			b._hurt_pilot(50.0)
			_expect(is_equal_approx(b.hull, h0) and is_equal_approx(b.shield, sh0) and is_equal_approx(b.pilot_hp, hp0) and int(b.coins_earned) == coins0, "something was lost or earned in the fall")
			fall_wall = wall
			st = "fall"
			if c == "normal_skip":
				st = "skip"
		"skip":
			if wall - fall_wall > 0.2:
				var ev := InputEventMouseButton.new()
				ev.button_index = MOUSE_BUTTON_LEFT
				ev.pressed = true
				ev.position = Vector2(240, 400)
				ev.global_position = Vector2(240, 400)
				root.push_input(ev)
				if not b._c1b_fall_over:   # (headless: the engine hands no clicks to controls; the sheet's own signal then, as the tap would raise it)
					print("  (headless: the click did not travel; the tap sheet's signal is raised directly. A real window was checked by hand-driven capture, REVIEW-c1base.md)")
					b._c1b_cover.gui_input.emit(ev)
				st = "skipped"
		"skipped":
			_expect(b._c1b_fall_over and int(b._c1b_n.skip) == 1 and is_equal_approx(b._end_panel.modulate.a, 1.0) and wall - fall_wall < 0.6, "a tap did not skip the fall (over %s, skips %d, %.2f s)" % [str(b._c1b_fall_over), int(b._c1b_n.skip), wall - fall_wall])
			_done()
		"fall":
			if not b._c1b_fall_over:
				if wall - fall_wall > 3.0:
					_fail("the fall never ended")
					_done()
				return false
			var took: float = wall - fall_wall
			var title := _first_label(b._end_panel)
			var want: Array = {"normal": ["BASE LOST"], "daily": ["MISSION FAILED"], "bossrush": ["ROUND %d" % (int(b.wave_index) + 1)], "horde": ["WAVE %d" % (int(b.wave_index) + 1)], "event": ["EVENT LOST"],   # (w2_end: the endless modes end on their result)
				"promo": ["TRIAL FAILED"], "etrial": ["TRIAL FAILED"], "bounty": ["BOUNTY FAILED"], "run": ["LIFE LOST", "EXPEDITION OVER"]}.get(c, [])
			_expect(took >= 1.0 and took <= 1.5, "the fall took %.2f s" % took)
			_expect(is_equal_approx(b._end_panel.modulate.a, 1.0) and b._c1b_cover == null and b.position == Vector2(0, b._safe_top), "after the fall the card is not shown plainly")
			_expect(want.has(title), "the card's title is %s" % title)
			_expect(_save_text() == s1, "the save changed during the fall")
			_expect(b.game_over and not b.stage_cleared, "the fight is not over as a loss")
			if c == "run":
				var r2: Dictionary = (JSON.parse_string(_save_text()) as Dictionary).get("run", {})
				print("  run after the loss: lives ", r2.get("lives", "?"), " over=", Runs.over(r2) if not r2.is_empty() else "-")
			results.append("%s: %s after %.2f s" % [c, title, took])
			_done()
	return false

func _done() -> void:
	if c in ["normal_skip", "normal_hero_down"] and fails == 0:
		results.append("%s: ok" % c)
	print("  ", "PASS" if fails == 0 else "FAILED", " ", c)
	st = "wait"
	_next()
