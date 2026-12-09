extends SceneTree
# c2a (REVIEW-c2a.md): THE PICK FLOW IN A REAL FIGHT. Headless; needs its OWN save folder (override.cfg), it refuses
# without one. Real fights are started the way the game starts them and driven through:
#   auto     AUTO on: three picks banked -> ONE stop; AUTO takes the first card by itself after 3 s (no crystals, no
#            refresh spent); a touch starts its count again; the stop ends with the safe return (the world stands still
#            for half a second, the hero can already be moved); a crash note keeps banked picks; the stage is then
#            LOST: 2 Fuel back, written with the loss, on the card, nothing changes during the base's fall.
#   manual   AUTO off: an open pick waits for the player for ever (no bar, no pick by itself).
#   cleared  a stage cleared before, lost: no Fuel back, no line on the card.
#   resume   a fight picked up from a crash note that holds two banked picks: they are offered, as one stop.
#   godot --headless --fixed-fps 30 --path . --script res://tools/dev/c2a_check.gd
const SAVE := "user://skybound_save.json"
var cases: Array = ["auto", "manual", "cleared", "resume", "review"]
var c := ""
var b: Node = null
var st := ""
var t := 0.0
var wall := 0.0
var w0 := 0.0
var total_fail := 0
var results: Array = []
var crystals0 := 0
var refresh0 := 0
var ta0 := 0.0
var pos0: Array = []
var hero0 := Vector2.ZERO
var energy0 := 0
var s1 := ""
var note := ""
var total0 := 0

func _initialize() -> void:
	if not bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false)):
		push_error("no override.cfg: refused")
		quit(1)
		return
	_next()

func _kit(sel: int, unlocked: int, auto: bool) -> Dictionary:
	var briefed: Array = []
	for a in 8:
		briefed.append(a)
	var seen: Array = []
	for eid in StageData.ENEMIES:
		seen.append(String(eid))
	for v in ["armoured", "shielded", "booster", "healer"]:
		seen.append("v_" + v)
	return {"version": SaveIO.VERSION, "selected_stage": sel, "selected_elite": false, "stage_unlocked": unlocked, "coins": 1000, "crystals": 100,
		"energy": 20, "energy_t": Time.get_unix_time_from_system(), "auto_play": auto, "auto_hinted": true, "hints_on": false, "areas_briefed": briefed, "seen_enemies": seen,
		"pilot_xp": Turrets.xp_for_level(12), "sound_on": false, "music_on": false,
		"hero": {"selected": "rook", "owned": ["rook"], "levels": {"rook": 20}, "def": {"rook": 1}, "tiers": {"rook": 2}, "shards": {}, "wing": "", "ability": {}},
		"arsenal": {"rook": {"equipped": String(Arsenal.first("rook")), "owned": [String(Arsenal.first("rook"))], "levels": {String(Arsenal.first("rook")): 8}}}, "one_weapon": true,
		"base": {"slots": ["shield_gen", "repair_bay", "armory", "plating"], "levels": {"shield_gen": 3, "repair_bay": 3, "armory": 3, "plating": 3}}}

func _next() -> void:
	b = null
	if cases.is_empty():
		print("C2A CHECK %s: %d cases, %d failures" % ["OK" if total_fail == 0 else "FAILED", results.size(), total_fail])
		for r in results:
			print("  ", r)
		quit(1 if total_fail > 0 else 0)
		return
	c = cases.pop_front()
	st = "load"
	t = 0.0
	note = ""
	var d: Dictionary = {}
	match c:
		"auto", "review": d = _kit(12, 12, true)
		"manual": d = _kit(12, 12, false)
		"cleared": d = _kit(12, 13, true)
		"resume":
			d = _kit(12, 12, true)
			d["resume_go"] = true
			d["resume"] = {"stage": 12, "elite": false, "wave": 2, "cards": {"rapid_pulse": 2}, "level": 4, "xp": 1.0, "picks": 0, "refreshes": 1,
				"hp": 0.8, "shield": 0.5, "hull": 0.9, "score": 100, "kills": 10, "coins": 5.0, "hero": "rook", "bank": 2}
	var o := FileAccess.open(SAVE, FileAccess.WRITE)
	o.store_string(JSON.stringify(d))
	o.close()
	print("CASE ", c)
	change_scene_to_file("res://battle.tscn")

func _fail(m: String) -> void:
	total_fail += 1
	print("  FAIL (", c, "): ", m)

func _expect(ok: bool, m: String) -> void:
	if not ok:
		_fail(m)

func _done() -> void:
	results.append("%s: done%s" % [c, ("  (" + note + ")") if note != "" else ""])
	_next()

func _save() -> Dictionary:
	var f := FileAccess.open(SAVE, FileAccess.READ)
	s1 = f.get_as_text() if f else ""
	var v = JSON.parse_string(s1)
	return v if typeof(v) == TYPE_DICTIONARY else {}

func _labels(n: Node, o: Array) -> void:
	if n is Label and String((n as Label).text) != "":
		o.append(String((n as Label).text))
	for k in n.get_children():
		_labels(k, o)

func _buttons(node: Node, o: Array) -> void:
	if node is Button and (node as Button).is_visible_in_tree():
		o.append(node)
	for k in node.get_children():
		_buttons(k, o)

func _offer() -> Array:
	var offer: Array = []
	for k in b._card_panel.get_children():
		if k.has_meta("pick_id") and not k.is_queued_for_deletion():
			offer.append(String(k.get_meta("pick_id")))
	return offer

func _bank(n: int) -> void:   # n levels, the way gems give them
	for i in n:
		b._gain_xp(b._xp_need() - b.run_xp + 0.01)

func _lose() -> void:
	b._pulse_live = 0.0
	for i in 12:
		if b.hull <= 0.0:
			break
		b._hurt_base(100000.0)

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
	if b._supply_open:
		b._supply_pick(0)
		return false
	if wall > 900.0:
		_fail("stuck in state " + st)
		quit(1)
		return true
	match st:
		"play":
			if c == "resume":
				if b.picking:
					return _resume_stop()
				t += d
				if t < 0.3:
					_expect(int(b._c2a_bank) == 2 and int(b.run_level) == 4 and int(b.wave_index) == 2, "the note's two banked picks did not come back (bank %d, level %d, wave %d)" % [int(b._c2a_bank), int(b.run_level), int(b.wave_index)])
					_expect(int(b.c2a_stops) == 0, "a stop in the first moment of a resumed fight")
				if t > 45.0:
					_fail("the resumed fight never offered its banked picks")
					_done()
				return false
			if b.picking:   # (a pick of the fight's own before the test begins: take it)
				if not _offer().is_empty():
					b._pick_card(String(_offer()[0]))
				return false
			t += d
			if t < 2.5:
				return false
			_expect(int(b.c2a_stops) == 0 and b._c2a_since < float(b.C2A_GAP), "a card stop in the first %.1f s of the fight" % t)
			if c == "cleared":
				energy0 = int(_save().get("energy", -1))
				_lose()
				st = "down"
				return false
			if c == "review":
				b.dragging = true   # (he steers the hero by hand with AUTO on; the finger stays down)
				b.game_speed = 2.0
				_bank(3)
				w0 = wall
				st = "rv_wait"
				return false
			_bank(3)
			_expect(int(b._c2a_bank) == 3 and not b.picking and int(b.run_level) == 4, "three levels did not bank three picks without stopping (bank %d, picking %s, level %d)" % [int(b._c2a_bank), str(b.picking), int(b.run_level)])
			st = "banked"
			w0 = wall
		"banked":   # the bank is full, but the fight is younger than C2A_GAP: it waits
			if b.picking:
				_expect(b.time_alive >= float(b.C2A_GAP) - 0.1 and int(b.c2a_stops) == 1 and int(b._c2a_total) >= 3 and int(b._c2a_left) == int(b._c2a_total) - 1 and int(b._c2a_bank) == 0 and int(b._c2a_debt) == 1,
					"the stop: at %.1f s (not before %.0f), %d stops, holding %d (three banked and one ahead of its level), %d still to open, debt %d" % [b.time_alive, float(b.C2A_GAP), int(b.c2a_stops), int(b._c2a_total), int(b._c2a_left), int(b._c2a_debt)])
				note = "the stop opened %.1f s into the fight" % b.time_alive
				total0 = int(b._c2a_total)
				crystals0 = int(_save().get("crystals", -1))
				refresh0 = int(b.refreshes)
				_expect(is_instance_valid(b._c2a_bar) == (c == "auto"), "AUTO's bar: %s" % ("missing" if c == "auto" else "shown in manual"))
				w0 = wall
				st = "first"
			elif wall - w0 > 15.0:
				_fail("the stop never opened")
				_done()
		"first":
			if c == "manual":
				if wall - w0 > 5.0:
					_expect(b.picking and int(b._c2a_done) == 0, "in manual the pick took a card by itself")
					note += "; manual: still waiting after 5 s"
					for i in total0:
						b._pick_card(String(_offer()[0]))
					_expect(not b.picking and int(b.c2a_stops) == 1 and int(b.c2a_cards) == total0, "%d cards by hand did not end the one stop" % total0)
					_done()
				return false
			if int(b._c2a_done) >= 1:
				var took: float = wall - w0
				_expect(took >= 2.9 and took <= 3.3, "AUTO took its card after %.2f s" % took)
				_expect(b.picking and int(b.c2a_stops) == 1 and int(b._c2a_left) == total0 - 2, "after AUTO's card the second pick of the same stop is not open")
				_expect(int(_save().get("crystals", -1)) == crystals0 and int(b.refreshes) == refresh0, "AUTO's pick spent a refresh or crystals")
				note += "; AUTO picked after %.2f s" % took
				w0 = wall
				st = "touch"
			elif wall - w0 > 5.0:
				_fail("AUTO never took a card")
				_done()
		"touch":   # two seconds in, a finger touches the screen: AUTO's count starts again
			if wall - w0 > 2.0:
				var ev := InputEventScreenTouch.new()
				ev.pressed = true
				ev.position = Vector2(240, 700)
				b._input(ev)
				_expect(is_zero_approx(b._c2a_auto_t) and b.picking and b._c2a_finger, "a touch did not start AUTO's count again")
				var up := InputEventScreenTouch.new()
				up.pressed = false
				up.position = Vector2(240, 700)
				b._input(up)
				_expect(not b._c2a_finger, "the finger's lift was not seen")
				w0 = wall
				st = "touched"
		"touched":
			if wall - w0 > 2.0:   # (4 s after this pick opened: without the touch AUTO would have taken it at 3)
				_expect(b.picking and int(b._c2a_done) == 1, "AUTO took the card although the player had touched the screen a second before")
				for i in total0 - 2:
					b._pick_card(String(_offer()[0]))
					_expect(b.picking and int(b._c2a_left) == total0 - 3 - i, "the next pick of the stop is not open")
				b._pick_card(String(_offer()[0]))
				_expect(not b.picking and int(b.c2a_stops) == 1 and int(b.c2a_cards) == total0, "the cards did not end the one stop (%d stops, %d cards of %d)" % [int(b.c2a_stops), int(b.c2a_cards), total0])
				_expect(is_equal_approx(b._c2a_hold, float(b.C2A_SAFE)), "no safe return after the stop")
				ta0 = b.time_alive
				hero0 = b.soldier_pos
				pos0 = []
				for e in b.enemies:
					pos0.append(Vector2(e.pos))
				w0 = wall
				st = "held"
		"held":
			if wall - w0 > 0.3 and wall - w0 < 0.4:
				var same: bool = b.enemies.size() == pos0.size()
				for i in mini(b.enemies.size(), pos0.size()):
					if Vector2(b.enemies[i].pos) != pos0[i]:
						same = false
				_expect(is_equal_approx(b.time_alive, ta0) and same, "the world moved in the safe return (clock %.3f -> %.3f, bugs %d -> %d)" % [ta0, b.time_alive, pos0.size(), b.enemies.size()])
				b.dragging = true
				b._drag_by(Vector2(24, 0))
				_expect(not is_equal_approx(b.soldier_pos.x, hero0.x), "the hero cannot be moved in the safe return")
			if b.time_alive > ta0:
				var held: float = wall - w0
				_expect(held >= 0.45 and held <= 0.62, "the safe return lasted %.2f s" % held)
				note += "; safe return %.2f s" % held
				b.dragging = false
				# a crash note keeps what is banked
				var lv0: int = b.run_level
				b._gain_xp(b._xp_need() - b.run_xp + 0.01)
				_expect(int(b.run_level) == lv0 + 1 and int(b._c2a_bank) == 0 and int(b._c2a_debt) == 0, "the level after a stop that handed a pick out ahead banked a second pick for it (bank %d, debt %d)" % [int(b._c2a_bank), int(b._c2a_debt)])
				b._c2a_bank = 2
				b._c2a_debt = 1
				var wi: int = b.wave_index
				b.wave_index = maxi(wi, 1)
				b._checkpoint()
				b.wave_index = wi
				var rz: Dictionary = _save().get("resume", {})
				_expect(int(rz.get("bank", -1)) == 2 and int(rz.get("debt", -1)) == 1, "the crash note does not hold the banked picks (%s)" % str(rz.get("bank", "none")))
				b._c2a_bank = 0
				b._c2a_debt = 0
				energy0 = int(_save().get("energy", -1))
				_lose()
				st = "down"
		"down":
			if not b.game_over:
				return false
			var sv := _save()
			var lbl: Array = []
			_labels(b._end_panel, lbl)
			var back: int = 0 if c == "cleared" else int(Energy.LOSS_BACK)
			var lvl: int = int(b._fuel_got)   # (a pilot level up in the same fight pays its own Fuel)
			_expect(int(sv.get("energy", -1)) == energy0 + back + lvl and int(sv.get("fuel_fly", 0)) == back + lvl and int(b._c2a_fuel_back) == back,
				"Fuel after the loss: %d (was %d, expected +%d), fly %d" % [int(sv.get("energy", -1)), energy0, back, int(sv.get("fuel_fly", 0))])
			_expect((b._end_panel.find_child("FuelBack", true, false) != null) == (back > 0) and (back == 0 or lbl.has("+%d" % back)), "the loss card's Fuel line: %s (labels %s)" % ["missing" if back > 0 else "shown although nothing came back", str(lbl)])
			note += "; lost: Fuel %d -> %d" % [energy0, int(sv.get("energy", -1))]
			w0 = wall
			st = "fall"
		"fall":
			if not b._c1b_fall_over and wall - w0 < 3.0:
				return false
			var before: String = s1
			_save()
			_expect(s1 == before, "the save changed during the base's fall")
			_done()
		_:
			return _review()
	return false

func _resume_stop() -> bool:
	_expect(int(b.c2a_stops) == 1 and int(b._c2a_total) >= 2 and b.time_alive >= float(b.C2A_GAP) - 0.1, "the resumed fight's stop: %d stops, holding %d, at %.1f s" % [int(b.c2a_stops), int(b._c2a_total), b.time_alive])
	note = "two banked picks offered as one stop %.1f s after the fight came back" % b.time_alive
	var n: int = int(b._c2a_total)
	for i in n:
		b._pick_card(String(_offer()[0]))
	_expect(not b.picking and int(b.c2a_cards) == n, "the resumed stop did not end after its %d cards" % n)
	_done()
	return false

# ---- (review) the case "review": what could take a card away from a player who is busy with the pick, and the safe
# return on the x2 speed button. AUTO on; the hero is being steered by hand (a finger down) when the stop opens.
func _review() -> bool:
	match st:
		"rv_wait":
			if b.picking:
				_expect(b._c2a_finger, "a finger that was steering the hero when the stop opened is not seen as down")
				total0 = int(b._c2a_total)
				w0 = wall
				st = "rv_finger"
			elif wall - w0 > 15.0:
				_fail("the stop never opened")
				_done()
		"rv_finger":
			if wall - w0 > 4.0:
				_expect(b.picking and int(b._c2a_done) == 0, "AUTO took a card under a finger that had never lifted")
				var up := InputEventScreenTouch.new()
				up.pressed = false
				up.position = Vector2(240, 700)
				b._input(up)
				_expect(not b._c2a_finger, "the finger's lift was not seen")
				b._card_info(String(_offer()[0]))   # he held a card: "read more" is open, and stays open after the finger lifts
				w0 = wall
				st = "rv_read"
		"rv_read":
			if wall - w0 > 4.0:
				_expect(b.picking and int(b._c2a_done) == 0, "AUTO took a card while the read-more panel was open")
				var info: Node = b._card_panel.get_node_or_null("CardInfo")
				_expect(info != null, "the read-more panel is not there")
				if info != null:
					info.free()
				var cf: Control = null
				for k in b._card_panel.get_children():
					if k.has_meta("refresh_confirm") and not k.is_queued_for_deletion():
						cf = k
				_expect(cf != null, "the pick has no paid-refresh confirm button")
				if cf != null:
					cf.visible = true   # (the paid refresh is asking: "tap to confirm")
				w0 = wall
				st = "rv_confirm"
		"rv_confirm":
			if wall - w0 > 4.0:
				_expect(b.picking and int(b._c2a_done) == 0, "AUTO took a card while the paid refresh was asking to confirm")
				for k in b._card_panel.get_children():
					if k.has_meta("refresh_confirm"):
						(k as Control).visible = false   # (it turned back by itself)
				w0 = wall
				st = "rv_auto"
		"rv_auto":
			if int(b._c2a_done) >= 1:
				var took: float = wall - w0
				_expect(took >= 2.9 and took <= 3.3, "left alone again, AUTO took its card after %.2f s" % took)
				note = "AUTO waited for the finger, the read-more panel and the confirm, then picked after %.2f s" % took
				for i in total0 - 1:
					b._pick_card(String(_offer()[0]))
				_expect(not b.picking and is_equal_approx(b._c2a_hold, float(b.C2A_SAFE)), "the stop did not end with the safe return")
				ta0 = b.time_alive
				w0 = wall
				st = "rv_held"
			elif wall - w0 > 5.0:
				_fail("AUTO never took a card once the player had let go")
				_done()
		"rv_held":
			if b.time_alive > ta0:
				var held: float = wall - w0
				_expect(held >= 0.45 and held <= 0.62, "on the x2 speed button the safe return lasted %.2f s of real time" % held)
				note += "; safe return at x2 speed %.2f s" % held
				_done()
			elif wall - w0 > 3.0:
				_fail("the fight never came back after the safe return")
				_done()
	return false
