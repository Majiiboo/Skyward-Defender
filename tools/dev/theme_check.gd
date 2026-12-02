extends SceneTree
# BASE THEMES in a real fight (Base.THEMES, 2026-12-02): for each whole theme, a mixed base and Nova Burst,
# a stage starts with that base; the check reads what the fight was told (live themes, the colour, the
# pulse kind) and fires the Core Pulse into a crowd of bugs to see that its power does something.
#   cp override (its own save folder!) ; godot --headless --path . --script res://tools/dev/theme_check.gd
# Prints THEME CHECK OK or the failures.

var fails := 0
const CASES := [
	["fortress", ["shield_gen", "plating", "repair_bay", "reactor"], ""],
	["war_machine", ["armory", "radar", "reactor", "hangar"], ""],
	["lifeline", ["medbay", "repair_bay", "shield_gen", "hangar"], ""],
	["prospector", ["refinery", "radar", "armory", "plating"], ""],
	["mixed", ["shield_gen", "medbay", "armory", "refinery"], ""],
	["nova", ["shield_gen", "medbay", "armory", "refinery"], "nova"],
]

func _expect(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL: ", what)

func _initialize() -> void:
	var ud := OS.get_user_data_dir().to_lower()
	if not (ud.contains("sim") or ud.contains("sweep")):
		push_error("theme_check: use an override.cfg with its own save folder")
		quit(1)
		return
	_go.call_deferred()

func _go() -> void:
	await process_frame
	for c in CASES:
		await _one(String(c[0]), Array(c[1]), String(c[2]))
	print("THEME CHECK OK" if fails == 0 else "THEME CHECK FAILED (%d)" % fails)
	quit()

func _one(name: String, slots: Array, pick: String) -> void:
	var lv := {}
	for id in slots:
		lv[String(id)] = 3
	var d := {"selected_stage": 30, "stage_unlocked": 30, "pilot_xp": 100000, "areas_briefed": [0, 1, 2, 3, 4, 5], "coins": 0,
		"base": {"slots": slots, "levels": lv}}
	if pick != "":
		d["pulse_pick"] = pick   # (an old save's pick: it must change nothing now)
	var f := FileAccess.open("user://skybound_save.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var b: Node = load("res://battle.tscn").instantiate()
	root.add_child(b)
	b.set_process(false)
	b.set_process_input(false)
	for i in 30:
		b._process(1.0 / 30.0)
	var want: Dictionary = Base.themes_for(slots)
	_expect(JSON.stringify(b._themes_on) == JSON.stringify(want), "%s: the fight's themes %s, the base's %s" % [name, str(b._themes_on), str(want)])
	var full := Base.full_theme_for(slots)
	_expect(String(b._theme_full) == full and (Color(b._theme_col).a > 0.0) == (full != ""), "%s: whole theme '%s' and its colour" % [name, String(b._theme_full)])
	_expect(bool(b._nova_on), "%s: Nova Burst's own button is open after stage %d" % [name, Base.NOVA_FROM])
	if full != "":
		_expect(String(b._pulse_theme) == full and String(b._pulse_kind) == "", "%s: the pulse is the theme's power" % name)
	else:
		_expect(String(b._pulse_kind) == String(slots[0]), "%s: pod 1 shapes the pulse" % name)
	# a crowd, then the pulse
	b.enemies.clear()
	for i in 12:
		b._spawn("scout", Vector2(40.0 + i * 34.0, 300.0 + (i % 3) * 120.0))
	b._spawn("hulk", Vector2(240, 500))
	for e in b.enemies:
		e["arrived"] = true
	b.pilot_hp = b.pilot_hp_max * 0.4
	b.shield = b.shield_max * 0.3
	var n0: int = b.enemies.size()
	var hp0 := 0.0
	for e in b.enemies:
		hp0 += float(e.hp)
	var ph0: float = b.pilot_hp
	var sitter: Dictionary = b.enemies[0]   # one scout sits on the shield as a picker
	sitter["picker"] = true
	sitter["pick_at"] = Vector2(sitter.pos)
	sitter["pick_t"] = 1.0
	b._pulse_t = 0.0
	b._use_pulse()
	var wait: float = b._pulse_t
	for i in 3:
		b._process(1.0 / 30.0)
	if full == "fortress" and float(sitter.hp) > 0.0:
		_expect(not sitter.has("pick_at"), "fortress: a picker on the shield is knocked off, not put straight back")
	var hp1 := 0.0
	for e in b.enemies:
		hp1 += float(e.hp)
	print("%-12s themes %-40s pulse %-12s wait %5.1f s  did %8.1f  bugs %d -> %d  hp %.0f -> %.0f  hero %.0f -> %.0f" % [name, str(b._themes_on), String(b._pulse_theme) if b._pulse_theme != "" else String(b._pulse_kind), wait, float(b._pulse_shaped), n0, b.enemies.size(), hp0, hp1, ph0, float(b.pilot_hp)])
	_expect(wait > 0.0, "%s: the pulse went off" % name)
	if pick == "nova":   # Nova Burst, its own button: a fresh crowd, then the button
		for i in 10:
			b._spawn("scout", Vector2(40.0 + i * 40.0, 300.0))
		for e in b.enemies:
			e["arrived"] = true
		b._nova_t = 0.0
		var pulse_t: float = b._pulse_t
		b._use_nova()
		var left := 0
		for e in b.enemies:
			left += 1 if float(e.hp) > 0.0 and e.type != "crate" else 0
		print("%-12s nova cleared %d, %d left, wait %.0f s; pulse wait %.1f -> %.1f" % [name, int(b._nova_did), left, float(b._nova_t), pulse_t, float(b._pulse_t)])
		_expect(left == 0 and float(b._nova_did) >= 10.0 and float(b._nova_t) > 120.0, "%s: Nova Burst clears the screen and waits long" % name)
		_expect(is_equal_approx(pulse_t, float(b._pulse_t)), "%s: Nova Burst leaves the Core Pulse alone" % name)
	match full:
		"fortress": _expect(float(b._pulse_shaped) >= 10.0, "fortress: the bugs were thrown back")
		"war_machine": _expect(float(b._pulse_shaped) > 0.0 and hp1 < hp0, "war machine: the missiles hit")
		"lifeline": _expect(float(b.pilot_hp) > ph0, "lifeline: the hero healed")
		"prospector": _expect(float(b._pulse_shaped) > 0.0, "prospector: coins dropped")
	b.queue_free()
	await process_frame
