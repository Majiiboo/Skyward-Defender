extends Control
# Settings. Opened from Home's menu button. REBUILT 2026-11-26 (Rudy: "overpopulated, busy, a lot of
# words, a lot of numbers ... make some sub menus"; and the list sometimes would not scroll):
#   - sub-tabs General / Fight / About (+ Dev on a test build); the title and the tabs stay put,
#     only the tab's content sits in the scroll list;
#   - one short row a setting: its name, and a switch or a row of pills at the right. No help line
#     under every row: where one is needed it sits behind a small "i" (one open at a time);
#   - THE SCROLL FIX: every row was a card that swallowed the finger, so only a drag that began in the thin gap
#     between two cards moved the page. The lists are KineticScrolls now (motion phase 3): a drag works from anywhere.
# Save keys and what each control does are the same as before.

const TABS := ["General", "Fight", "About"]
const ROW_H := 52.0
const SIDE := 16

var d := {}
var _tab := 0
var _help := ""          # the row whose "i" is open ("" = none)
var _tabs_box: Control
var _scroll: KineticScroll
var _page: VBoxContainer
var _pages: Array[VBoxContainer] = []      # one list per tab (phase 2: kept in a TabPager)
var _scrolls: Array[KineticScroll] = []
var _pager: TabPager
var _fps: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)
	d = Progress.read()
	# a caller (or a capture) can ask for a tab: "settings_tab" on the tree root
	if get_tree().root.has_meta("settings_tab"):
		_tab = int(get_tree().root.get_meta("settings_tab"))
		get_tree().root.remove_meta("settings_tab")
	_tab = clampi(_tab, 0, _tab_names().size() - 1)
	_build()
	UIKit.enter(self)

# the Dev tab: the DEV MODE switch and the test switches on a test build (never in a store build),
# the developer shortcuts while BuildInfo.DEV is true
func _has_dev() -> bool:
	return not BuildInfo.store() or BuildInfo.DEV

func _tab_names() -> Array:
	var names: Array = TABS.duplicate()
	if _has_dev():
		names.append("Dev")
	return names

func _build() -> void:
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))   # below the status bar and camera hole (2026-12-02 audit)
	root.add_theme_constant_override("margin_bottom", 0)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	root.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(func(): UIKit.go(self, "res://hub.tscn"))
	top.add_child(back)
	top.add_child(UIKit.screen_title("Settings"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_fps = UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	top.add_child(_fps)
	col.add_child(top)
	_tabs_box = VBoxContainer.new()
	col.add_child(_tabs_box)
	# THE TAB PAGES (MOTION-STANDARD.md phase 2): one list per tab side by side in a TabPager under the strip; a tab
	# tap slides there, a sideways swipe moves them, a page is built when first seen and kept (with its scroll)
	var strip := UIKit.sub_tabs(_tab_names(), _tab, _pick_tab)
	_tabs_box.add_child(strip)
	var pages := {}
	for i in _tab_names().size():
		var sc := KineticScroll.new()   # the house list
		sc.remember("settings/%d" % i)   # each tab comes back where it was, for the session
		var pad := MarginContainer.new()
		pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pad.add_theme_constant_override("margin_top", 2)
		pad.add_theme_constant_override("margin_bottom", 20)
		sc.set_content(pad)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 12)
		pad.add_child(v)
		_scrolls.append(sc)
		_pages.append(v)
		pages[i] = sc
	_pager = UIKit.tab_pager(strip, pages, Callable(), false)
	col.add_child(_pager)
	_scroll = _scrolls[_tab]
	_page = _pages[_tab]
	_fill(true)
	_pager.mark_fresh(_tab)
	_pager.prepare = _prep_tab

# the TabPager's prepare: fill tab page i (first time or in place after a change elsewhere)
func _prep_tab(i: int, _first: bool) -> void:
	var keep := _tab
	_tab = i
	_page = _pages[i]
	_fill(false)
	_tab = keep
	_page = _pages[_tab]

# a tab was opened (the pager slides there and has filled it): the open tab's list is the one the page works on
func _pick_tab(i: int) -> void:
	if i == _tab:
		return
	_tab = i
	_help = ""
	_scroll = _scrolls[i]
	_page = _pages[i]

# rebuild the open tab. `arrive` = the cards rise in (a tab was opened); a switch only repaints.
func _fill(arrive: bool = false) -> void:
	for c in _page.get_children():
		_page.remove_child(c)
		c.queue_free()
	match String(_tab_names()[_tab]):
		"General": _fill_general()
		"Fight": _fill_fight()
		"About": _fill_about()
		"Dev": _fill_dev()
	if arrive:
		UIKit.reveal(_page)

# one save key flipped or set, then the tab repainted
func _save(key: String, v: Variant) -> void:
	d = Progress.read()
	d[key] = v
	Progress.write(d)

# ---- General: what you hear and feel, and the helpers
func _fill_general() -> void:
	_page.add_child(_card([
		_switch("Sound", "", bool(d.get("sound_on", true)), func(v: bool):
			_save("sound_on", v)
			Sfx.set_on(v)
			_fill()),
		_choice("Volume", "", [["Quiet", 0.3], ["Medium", 0.6], ["Full", 1.0]], float(d.get("sfx_vol", 1.0)), func(v):
			_save("sfx_vol", float(v))
			Sfx.set_volume(float(v))
			Sfx.play("coin")
			_fill()),
		_switch("Music", "", bool(d.get("music_on", true)), func(v: bool):
			_save("music_on", v)
			Music.set_on(v)
			if v:
				Music.play("menu")
			_fill()),
		_switch("Vibration", "", bool(d.get("haptics", true)), func(v: bool):
			_save("haptics", v)
			Sfx.haptics = v
			if v:
				if Haptic.available():
					Haptic.confirm()   # the phone's own tick, as every menu tick now
				else:
					Haptic.buzz(40)
			_fill()),
	]))
	var reset := UIKit.teal_button("Reset", 13)
	reset.custom_minimum_size = Vector2(76, 34)
	UIKit.tap_tall(reset, 44.0, 34.0)   # a 44 px finger area, drawn 34 as before (size check 2026-12-03)
	reset.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reset.pressed.connect(func():
		Tips.reset()
		Hints.reset()
		reset.text = "Done"
		reset.disabled = true)
	_page.add_child(_card([
		_switch("Left-handed", "Moves AUTO to the left.", bool(d.get("left_hand", false)), func(v: bool):
			_save("left_hand", v)
			_fill()),
		_switch("Hints", "Tips on new screens.", Hints.on(d), func(v: bool):
			_save("hints_on", v)
			_fill()),
		_row("Show hints again", reset),
	]))
	# COMFORT (DESIGN-DECISIONS.md A8 rows 3-4, REVIEW-home.md): REDUCE MOTION, independent of Battery saver (both off at
	# first). On: page slides become cuts and fades, nothing bobs or pulses by itself, Home's far battle stands still
	# (Motion.user_reduced, the same path as Android's "Remove animations"). Taps still answer.
	# ENEMY PREVIEW (A8 row 9): a TEMPORARY test switch for Rudy's phone, the stage's enemies on Home as today's
	# portraits or as the compact strip (save "enemy_preview": "portraits" / "strip"; hub.gd _paint_intel)
	_page.add_child(_card([
		_switch("Reduce motion", "Less movement in menus; Home's battle stands still.", bool(d.get("reduce_motion", false)), func(v: bool):
			_save("reduce_motion", v)
			var mo := UIKit.mo()
			if mo != null:
				mo.set_user_reduced(v)
			_fill()),
		_choice("Enemy preview", "A test: how Home shows the stage's enemies.", [["Strip", "strip"], ["Portraits", "portraits"]],
			String(d.get("enemy_preview", "portraits")), func(v):
				_save("enemy_preview", String(v))
				_fill()),
	]))

# ---- Fight: how a fight looks and runs (battle.gd reads these at the stage start)
func _fill_fight() -> void:
	_page.add_child(_card([
		_switch("Damage numbers", "", bool(d.get("dmg_numbers", true)), func(v: bool):
			_save("dmg_numbers", v)
			_fill()),
		_choice("Screen shake", "", [["Off", 0.0], ["Less", 0.5], ["Full", 1.0]], float(d.get("shake", 1.0)), func(v):
			_save("shake", float(v))
			_fill()),
		_switch("Auto next stage", "Keep playing after a win.", bool(d.get("auto_next", false)), func(v: bool):
			_save("auto_next", v)
			_fill()),
	]))
	_page.add_child(_card([
		_choice("Performance", "Saver lasts longest; Full looks smoothest.",
			[["Saver", "saver"], ["Balanced", "balanced"], ["Full", "full"]], Perf.read(d), func(v):
			d = Progress.read()
			Perf.set_mode(d, String(v))
			Progress.write(d)
			_fill()),
		_switch("Frame counter", "Frames per second, the screen's rate and the 1% low.", bool(d.get("show_fps", false)), func(v: bool):
			_save("show_fps", v)
			Perf.show_fps = v
			_fill()),
	]))

# ---- About: the build, what is new, and what a store build must carry (privacy, licences)
func _fill_about() -> void:
	var sb := _card_box()
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", sb)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 4)
	hv.add_child(UIKit.title(BuildInfo.GAME_FULL, 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	hv.add_child(UIKit.label("Build %s%s" % [BuildInfo.BUILD, "  ·  developer build" if BuildInfo.DEV else ""], 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	hv.add_child(UIKit.label("Art: Luna  ·  Design: Rudy  ·  Made with Godot Engine", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(hv)
	_page.add_child(head)
	_page.add_child(_card([
		_link(WhatsNew.TITLE, func(): WhatsNew.show(self)),
		_link("Privacy", func(): Legal.show_privacy(self)),
		_link("Licences", func(): Legal.show_licences(self)),
	]))
	if BuildInfo.SUPPORT_EMAIL != "":
		_page.add_child(UIKit.label("Help: %s" % BuildInfo.SUPPORT_EMAIL, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))

# ---- Dev: DEV MODE (Rudy, dev172: one switch, everything open and free, for trying things out) and
# the test switches, never in a store build (BuildInfo.store(): the "Android Play" export preset);
# the developer shortcuts (DevTools) only while BuildInfo.DEV is true
func _fill_dev() -> void:
	if not BuildInfo.store():
		var orange := Color(1.0, 0.6, 0.2)
		var dev_row := _row("Dev mode", _toggle(DevTools.on, func():
			d = Progress.read()
			d["dev_mode"] = not DevTools.on
			DevTools.on = bool(d.dev_mode)
			Progress.write(d)
			_fill(), orange),
			"Everything open and free: every hero, building, drone, weapon, mode and trial, with no fuel cost. Your real progress stays as it is.",
			Color(1.0, 0.75, 0.3) if DevTools.on else UIKit.TEXT)
		var card := _card([
			dev_row,
			# a test switch: the store build always uses the new hero
			_switch("New hero motion", "The penguin from above, in moving parts. Off is the old look.", bool(d.get("hero_new", true)), func(v: bool):
				_save("hero_new", v)
				HeroFight.on = v
				_fill()),
		])
		if DevTools.on:   # the Campaign route mock-ups (w2_campaign): Today's map, Rows or Road; kept when Dev mode goes off
			var rk := String(d.get("dev_route", StageMap.ROUTE))
			var words := {"current": "Today", "rows": "Rows", "road": "Road"}
			var rb := UIKit.ghost_button(String(words.get(rk, "Today")), 13)
			rb.name = "RouteMockButton"
			rb.custom_minimum_size = Vector2(84, 34)
			rb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			rb.pressed.connect(func():
				var i := StageMap.ROUTES.find(String(Progress.read().get("dev_route", StageMap.ROUTE)))
				_save("dev_route", StageMap.ROUTES[(i + 1) % StageMap.ROUTES.size()])
				_fill())
			var hair := ColorRect.new()
			hair.color = Color(1, 1, 1, 0.06)
			hair.custom_minimum_size = Vector2(0, 1)
			hair.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.get_child(0).add_child(hair)
			card.get_child(0).add_child(_row("Campaign route", rb, "Mock-ups to compare: Today's map, Rows (three rows a planet) or Road (one long road). Stays when Dev mode is off."))
			var sb := _card_box()
			sb.bg_color = Color(0.16, 0.11, 0.07, 0.94)
			sb.border_color = Color(orange, 0.55)
			card.add_theme_stylebox_override("panel", sb)
		_page.add_child(card)
	if BuildInfo.DEV:
		var rows: Array = []
		for spec in [
			["Rich wallet", "A big pile of coins, crystals, parts and fuel.", DevTools.rich],
			["Unlock everything", "All 60 stages with 3 stars, pilot level 40, Commander suit, Elite, every trial.", DevTools.unlock_all],
			["Gear copies", "Copies of every piece you own, to try merging: 9 Common and 3 each of Uncommon, Rare and Epic.", DevTools.gear_copies],
			["Fresh save", "Deletes the save: a brand-new player, hints and all. Tap twice.", DevTools.fresh],
		]:
			var b := UIKit.gold_button("Do it", 13)
			b.custom_minimum_size = Vector2(76, 34)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var fn: Callable = spec[2]
			var armed := [false]
			var fresh: bool = spec[0] == "Fresh save"
			b.pressed.connect(func():
				if fresh and not armed[0]:
					armed[0] = true
					b.text = "Sure?"
					return
				fn.call()
				b.text = "Done"
				b.disabled = true
				d = Progress.read())
			rows.append(_row(String(spec[0]), b, String(spec[1])))
		_page.add_child(_card(rows))

# ---- the pieces ----

func _card_box() -> StyleBoxFlat:
	var sb := UIKit.glass(20.0)
	sb.content_margin_left = 16
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb

# a flat card of rows, a hairline between two rows
func _card(rows: Array) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _card_box())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	for i in rows.size():
		if i > 0:
			var line := ColorRect.new()
			line.color = Color(1, 1, 1, 0.06)
			line.custom_minimum_size = Vector2(0, 1)
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(line)
		v.add_child(rows[i])
	p.add_child(v)
	return p

# one row: a short name, a small "i" when there is something to explain, the control at the right.
# The help line shows under the row only while its "i" is open.
func _row(name: String, control: Control, help: String = "", name_col: Color = UIKit.TEXT) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(0, ROW_H)
	h.add_theme_constant_override("separation", 6)
	var l := UIKit.label(name, 15, name_col)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	if help != "":
		h.add_child(_info_btn(name))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(sp)
	if control != null:
		h.add_child(control)
	v.add_child(h)
	if help != "" and _help == name:
		var hl := UIKit.label(help, 12, UIKit.SOFT)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long line would push the card past the right edge
		var hm := MarginContainer.new()
		hm.add_theme_constant_override("margin_bottom", 12)
		hm.add_theme_constant_override("margin_right", 6)
		hm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hm.add_child(hl)
		v.add_child(hm)
	return v

# the small "i": a thin ring with the letter, cyan while its line is open. A thumb-sized target.
func _info_btn(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(38, ROW_H)
	TouchPad.pad(b)   # (touch area 50 wide: REVIEW-fuelcap.md)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var open: bool = _help == id
	b.draw.connect(func():
		var c := Vector2(15.0, b.size.y * 0.5)
		var col: Color = UIKit.CYAN if open else Color(UIKit.SOFT, 0.75)
		b.draw_arc(c, 9.0, 0.0, TAU, 28, col, 1.5, true)
		b.draw_circle(c + Vector2(0, -4.0), 1.3, col)
		b.draw_line(c + Vector2(0, -1.5), c + Vector2(0, 4.5), col, 1.8, true))
	b.pressed.connect(func():
		_help = "" if open else id
		_fill())
	return b

# an on/off switch: a pill track, coloured when on, with a white knob that sits right
func _toggle(on: bool, on_press: Callable, col: Color = UIKit.CYAN) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(58, 44)
	TouchPad.pad(b)   # (touch area 50 tall: REVIEW-fuelcap.md)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var r := Rect2(Vector2(2.0, (b.size.y - 30.0) * 0.5), Vector2(54.0, 30.0))
		b.draw_style_box(UIKit.pill(col if on else Color(0.165, 0.22, 0.32), 15, Vector2.ZERO), r)
		var kx: float = r.position.x + (r.size.x - 15.0 if on else 15.0)
		b.draw_circle(Vector2(kx, r.get_center().y), 11.0, Color(1, 1, 1, 0.45 if b.disabled else 1.0)))
	b.pressed.connect(on_press)
	UIKit.press_fx(b)
	return b

# a row with a name and an On / Off switch (greyed when not built yet)
func _switch(name: String, help: String, on: bool, on_change: Callable, soon: bool = false) -> Control:
	var b := _toggle(on, func(): on_change.call(not on))
	b.disabled = soon
	var r := _row(name, b, help, UIKit.TEXT if not soon else UIKit.MUTED)
	if soon:
		r.modulate.a = 0.8   # (0.6 over MUTED was about 3:1 on the card; 2026-12-02 audit)
	return r

# a row with a name and a few pills to choose from: options = [[label, value], ...] (numbers or words)
func _choice(name: String, help: String, options: Array, current: Variant, on_pick: Callable) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for o in options:
		var on: bool = String(o[1]) == String(current) if o[1] is String else is_equal_approx(float(o[1]), float(current))
		var b := Button.new()
		b.text = String(o[0])
		b.custom_minimum_size = Vector2(64, 44)
		TouchPad.pad(b)   # (touch area 50 tall, never over the next pill: REVIEW-fuelcap.md)
		b.add_theme_font_size_override("font_size", 13)
		for c in ["font_color", "font_pressed_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(c, UIKit.GOLD_INK if on else UIKit.SOFT)
		var sb := UIKit.pill(UIKit.CYAN if on else Color(UIKit.CARD_HI, 0.8), 18, Vector2(10, 4))
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, sb)
		var val = o[1]
		b.pressed.connect(func(): on_pick.call(val))
		UIKit.press_fx(b)
		h.add_child(b)
	return _row(name, h, help)

# a row that opens something: the whole row is the button, a chevron at the right
func _link(name: String, open: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, ROW_H)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var l := UIKit.label(name, 15, UIKit.TEXT)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	b.draw.connect(func():
		var c := Vector2(b.size.x - 10.0, b.size.y * 0.5)
		b.draw_polyline(PackedVector2Array([c + Vector2(-4, -6), c + Vector2(2, 0), c + Vector2(-4, 6)]), UIKit.SOFT, 1.8, true))
	b.pressed.connect(open)
	UIKit.press_fx(b)
	return b

# the frame counter (Settings > Frame counter): frames a second, the panel's refresh rate and the 1 % low
# (motion_meter.gd), written twice a second (a label changed every frame would keep the screen from resting)
var _fps_t := 0.0

func _process(delta: float) -> void:
	if _fps == null:
		return
	if not bool(d.get("show_fps", false)):
		if _fps.text != "":
			_fps.text = ""
		return
	_fps_t -= delta
	if _fps_t > 0.0:
		return
	_fps_t = 0.5
	MotionMeter.track()
	var t := MotionMeter.counter_text()
	if _fps.text != t:
		_fps.text = t

# capture hooks (tools/dev/capture.gd CAP_CALL="_dbg_tab|2", "_dbg_help|1|Performance", "_dbg_licences", "_dbg_privacy")
func _dbg_tab(i: String) -> void:
	(_tabs_box.get_child(0) as TabStrip).tap(clampi(int(i), 0, _tab_names().size() - 1))   # (as a finger would: the pager slides)

func _dbg_help(i: String, id: String) -> void:
	_dbg_tab(i)
	_help = id
	_fill()

func _dbg_licences() -> void:
	Legal.show_licences(self)

func _dbg_privacy() -> void:
	Legal.show_privacy(self)
