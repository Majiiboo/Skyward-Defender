extends Control
# The RESEARCH LAB page (Research; rebuilt 2026-11-30 at Rudy's word: "easier to find, easier to read").
# Top to bottom:
#   Back / RESEARCH LAB / coins / crystals
#   THE BENCH (stays put): a ring with the project's picture in it. Running = the ring fills and a clock
#     counts down once a second, with a Rush button; done = the ring is gold and COLLECT breathes; free =
#     an empty ring and one line from the commander.
#   WHAT YOUR LAB GIVES: the eight bonuses as picture + number, lit once you own a level of them.
#   Sub-tabs Defence / Attack / Support, and under them that group's projects as wide cards: picture, name,
#     five pips, "+3% → +6%", price, time, ONE button. A tap on the card itself opens its five levels.
# Nothing is rebuilt as a whole after a tap: the bench changes its own words, a card is swapped where it
# stands, numbers count. Nothing runs per frame while nothing moves (a one-second Timer while a project
# runs; tweens for motion). Battery saver (Perf.lite) drops the breathing and the flying picture.

const BENCH_ROW_H := 60.0          # the foot of the bench (the button or the commander): one height in every state
const RED := Color(1.0, 0.55, 0.55)   # a price you cannot pay reads red, everywhere

var d := {}
var _tab := 0
var _bench_mode := ""              # "free" | "run" | "done" | "reward"
var _ring: Ring
var _info: VBoxContainer           # the words beside the ring
var _foot: VBoxContainer           # the foot of the bench
var _clock: Label = null
var _rush: Button = null
var _rush_armed := false
var _coin_l: Label
var _crys_l: Label
var _totals := {}                  # stat -> {"lab": Label, "pic": TextureRect, "cell": Control, "id": project}
var _tabs_slot: VBoxContainer
var _list: VBoxContainer
var _scroll: KineticScroll = null   # the page's list (its place is kept per group: "research/<group>")
var _cards := {}                   # project id -> its card (only the open group)
var _fx: Control                   # flying pictures and toasts live here (not children of the page: the hint stays)
var _timer: Timer
var _back_to := "res://hub.tscn"

# ------------------------------------------------------------------------------------------------ pieces
# The ring on the bench. `shown` is what is drawn; set_share() glides it there. No _process.
class Ring extends Control:
	var mode := "free"
	var shown := 0.0:
		set(v):
			shown = v
			queue_redraw()
	var glow := 0.0:
		set(v):
			glow = v
			queue_redraw()
	var pic: TextureRect
	var _tw: Tween = null
	var _breath: Tween = null

	func _init() -> void:
		custom_minimum_size = Vector2(132, 132)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic = TextureRect.new()
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.size = Vector2(68, 68)
		pic.position = Vector2(32, 32)
		pic.pivot_offset = Vector2(34, 34)
		add_child(pic)

	func centre() -> Vector2:
		return global_position + Vector2(66, 66)

	func set_mode(m: String, tex: Texture2D) -> void:
		mode = m
		pic.texture = tex
		pic.modulate = Color(1, 1, 1, 0.28) if m == "free" else Color.WHITE
		if _breath != null:
			_breath.kill()
			_breath = null
		glow = 0.0
		if m == "done" and not Perf.lite() and is_inside_tree():
			_breath = create_tween().set_loops()
			_breath.tween_property(self, "glow", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
			_breath.tween_property(self, "glow", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
		queue_redraw()

	func set_share(v: float, secs: float, linear: bool = false) -> void:
		if _tw != null:
			_tw.kill()
			_tw = null
		if secs <= 0.0 or not is_inside_tree():
			shown = v
			return
		_tw = create_tween()
		var st := _tw.tween_property(self, "shown", v, secs)
		if not linear:
			st.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func pop() -> void:
		if Perf.lite() or not is_inside_tree():
			return
		pic.scale = Vector2(1.4, 1.4)
		pic.create_tween().tween_property(pic, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var c := Vector2(66, 66)
		var rad := 56.0
		var col: Color = UIKit.GOLD if (mode == "done" or mode == "reward") else UIKit.CYAN
		# a soft light behind the picture
		var back: float = 0.05 if mode == "free" else (0.09 + 0.05 * glow)
		for i in 4:
			draw_circle(c, 46.0 - i * 9.0, Color(col, back))
		if mode == "free":   # an empty socket: a broken ring
			for i in 24:
				var a: float = TAU * i / 24.0
				draw_arc(c, rad, a, a + TAU / 48.0, 4, Color(UIKit.CYAN, 0.32), 3.0, true)
			return
		draw_arc(c, rad, 0.0, TAU, 72, Color(1, 1, 1, 0.09), 9.0, true)
		if mode == "done" or mode == "reward":
			draw_arc(c, rad + 6.0, 0.0, TAU, 72, Color(col, 0.10 + 0.16 * glow), 5.0, true)
			draw_arc(c, rad + 10.0 + 2.0 * glow, 0.0, TAU, 72, Color(col, 0.05 + 0.08 * glow), 3.0, true)
			draw_arc(c, rad, 0.0, TAU, 72, col, 9.0, true)
			return
		var s: float = clampf(shown, 0.0, 1.0)
		var a0 := -PI * 0.5
		var a1: float = a0 + TAU * s
		if s > 0.002:
			draw_arc(c, rad, a0, a1, maxi(int(72.0 * s), 4), col, 9.0, true)
		draw_circle(c + Vector2(cos(a0), sin(a0)) * rad, 4.5, col)
		var head := c + Vector2(cos(a1), sin(a1)) * rad
		draw_circle(head, 4.5, col)
		draw_circle(head, 2.2, Color.WHITE)

# Five pips for a project's levels. They fill as it levels (gold when all five are in), the one being
# worked on is ringed; pop() swells the newest.
class Pips extends Control:
	var lv := 0
	var running := false
	var pop_k := 0.0:
		set(v):
			pop_k = v
			queue_redraw()

	func _init() -> void:
		custom_minimum_size = Vector2(5 * 15.0, 10)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func pop() -> void:
		if Perf.lite() or not is_inside_tree():
			return
		pop_k = 1.0
		create_tween().tween_property(self, "pop_k", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var full: bool = lv >= Research.MAX_LEVEL
		var on: Color = UIKit.GOLD if full else UIKit.CYAN
		for i in Research.MAX_LEVEL:
			var r := Rect2(i * 15.0, 2.0, 11.0, 6.0)
			if i < lv:
				if i == lv - 1 and pop_k > 0.0:
					r = r.grow(3.0 * pop_k)
				draw_style_box(UIKit.pill(on, 3, Vector2.ZERO), r)
			elif i == lv and running:
				draw_style_box(UIKit.box(Color(UIKit.CYAN, 0.25), UIKit.CYAN, 3, 1), r)
			else:
				draw_style_box(UIKit.pill(Color(1, 1, 1, 0.12), 3, Vector2.ZERO), r)

# a small clock face (no clock picture in the icon set)
class ClockMark extends Control:
	var col := UIKit.SOFT
	func _init() -> void:
		custom_minimum_size = Vector2(14, 14)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
	func _draw() -> void:
		var c := size * 0.5
		draw_arc(c, 5.5, 0.0, TAU, 20, col, 1.5, true)
		draw_line(c, c + Vector2(0, -3.5), col, 1.5, true)
		draw_line(c, c + Vector2(2.8, 0.8), col, 1.5, true)

# ------------------------------------------------------------------------------------------------ the page
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var tr := get_tree().root
	if tr.has_meta("lab_back"):   # opened from another page (Heroes > Base): Back returns there
		_back_to = String(tr.get_meta("lab_back"))
		tr.remove_meta("lab_back")
	d = Progress.read()
	MenuBackdrop.add_to(self)
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, 16)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	root.add_theme_constant_override("margin_bottom", 12)
	add_child(root)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	root.add_child(outer)
	outer.add_child(_top_bar())
	outer.add_child(_bench())
	var scroll := KineticScroll.new()   # the house list: a drag scrolls from anywhere (Rudy, dev265)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	_scroll = scroll
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	scroll.set_content(col)
	col.add_child(_totals_card())
	_tabs_slot = VBoxContainer.new()
	col.add_child(_tabs_slot)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	col.add_child(_list)
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.z_index = 30
	add_child(_fx)
	_timer = Timer.new()
	_timer.wait_time = 1.0
	_timer.timeout.connect(_on_tick)
	add_child(_timer)
	# open on the group that matters: the running project's, else the suggested one's
	var r := Research.read(d)
	var sug := Research.suggested(d, r)
	if String(r.active) != "":
		_tab = Research.group_of(String(r.active))
	elif sug != "":
		_tab = Research.group_of(sug)
	elif not _has_startable(_tab, r):   # a cost tie (nothing suggested) and nothing to start here: open where a START is gold
		for g in Research.GROUPS.size():
			if _has_startable(g, r):
				_tab = g
				break
	_scroll.remember("research/%d" % _tab)   # where the group the page opens on was left, for the session
	_paint_totals("")
	_build_tabs()
	_fill_list()
	_bench_state(false)
	UIKit.reveal(_list, 0.05, 14.0)   # arriving: the cards come in one after another
	UIKit.enter(self)
	Hints.show(self, ["research"])

func _top_bar() -> Control:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(func(): UIKit.go(self, _back_to))
	top.add_child(back)
	var ttl := UIKit.title("RESEARCH LAB", 22, UIKit.TEXT)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.clip_text = true
	top.add_child(ttl)
	var cp := _wallet_pill(UIKit.ic("ic_coin"), UIKit.num(int(d.get("coins", 0))))
	_coin_l = cp.get_meta("lab")
	top.add_child(cp)
	var xp := _wallet_pill(UIKit.ic("ic_crystal"), UIKit.num(int(d.get("crystals", 0))))
	_crys_l = xp.get_meta("lab")
	top.add_child(xp)
	return top

func _wallet_pill(icon: Texture2D, text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD, 0.85), 14, Vector2(9, 4)))
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := UIKit.iconed(icon, text, 13, UIKit.TEXT, 17.0)
	p.add_child(h)
	p.set_meta("lab", h.get_child(h.get_child_count() - 1))
	return p

# ------------------------------------------------------------------------------------------------ the bench
func _bench() -> Control:
	var card := PanelContainer.new()
	var sb := UIKit.box(Color(UIKit.CARD, 0.94), Color(UIKit.CYAN, 0.18), 22, 1)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	_ring = Ring.new()
	h.add_child(_ring)
	_info = VBoxContainer.new()
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.alignment = BoxContainer.ALIGNMENT_CENTER
	_info.add_theme_constant_override("separation", 5)
	h.add_child(_info)
	_foot = VBoxContainer.new()
	_foot.custom_minimum_size = Vector2(0, BENCH_ROW_H)
	_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_foot)
	return card

# what the bench shows now; `moved` = it changed because of something that happened (the new words arrive)
func _bench_state(moved: bool) -> void:
	var r := Research.read(d)
	var left := Research.left_s(r)
	var mode := "free" if left < 0 else ("done" if left == 0 else "run")
	_bench_mode = mode
	_clock = null
	_rush = null
	_rush_armed = false
	UIKit.clear(_info)
	UIKit.clear(_foot)
	if mode == "free":
		_timer.stop()
		var sug := Research.suggested(d, r)
		_ring.set_mode("free", UIKit.ic(String(Research.PROJECTS[sug].icon)) if sug != "" else Research.lab_pic())
		_ring.set_share(0.0, 0.0)
		_info.add_child(UIKit.title("The bench is free", 19, UIKit.TEXT))
		var all_done := true
		for id in Research.ORDER:
			if Research.level(r, String(id)) < Research.MAX_LEVEL:
				all_done = false
		var line := "Pick a project below."
		if all_done:
			line = "Everything is researched."
		elif sug != "":
			line = "Next up: %s" % String(Research.PROJECTS[sug].name)
		elif not Research.can_start_any(d):
			line = "Not enough coins or parts yet."
		_info.add_child(UIKit.label(line, 13, UIKit.SOFT))
		_foot.visible = sug != ""
		if sug != "":   # the bench offers the suggested project itself: the page's one gold button
			_info.add_child(_gain_chip(sug, Research.level(r, sug), false))
			var sb := UIKit.gold_button("START %s" % String(Research.PROJECTS[sug].name).to_upper(), 17)
			sb.custom_minimum_size = Vector2(0, 52)
			sb.pressed.connect(func(): _on_start(sug))
			_foot.add_child(sb)
	else:
		_foot.visible = true
		var id := String(r.active)
		var def: Dictionary = Research.PROJECTS[id]
		var lv := Research.level(r, id)
		_ring.set_mode(mode, UIKit.ic(String(def.icon)))
		_info.add_child(UIKit.title(String(def.name), 19, UIKit.TEXT))
		_info.add_child(UIKit.label("Level %d of %d" % [lv + 1, Research.MAX_LEVEL], 12, UIKit.SOFT))
		_info.add_child(_gain_chip(id, lv, mode == "done"))
		if mode == "run":
			var ch := HBoxContainer.new()
			ch.add_theme_constant_override("separation", 6)
			_clock = UIKit.title(Research.time_text(left), 26, UIKit.CYAN)
			ch.add_child(_clock)
			var lf := UIKit.label("left", 12, UIKit.SOFT)
			lf.size_flags_vertical = Control.SIZE_SHRINK_END
			ch.add_child(lf)
			_info.add_child(ch)
			_rush = UIKit.teal_button("", 14)
			_rush.custom_minimum_size = Vector2(0, 46)
			_rush.pressed.connect(_on_rush)
			_paint_rush(r)
			_foot.add_child(_rush)
			_ring.set_share(Research.share(r), 0.7)
			_timer.start()
		else:
			_timer.stop()
			_info.add_child(UIKit.title("READY", 22, UIKit.GOLD))
			var go := UIKit.gold_button("COLLECT", 18)
			go.custom_minimum_size = Vector2(0, 52)
			go.pressed.connect(_on_collect)
			_foot.add_child(go)
			_breathe(go)
			_ring.set_share(1.0, 0.0)
	if moved and not Perf.lite():
		UIKit.swap_in(_info, 0, 8.0)
		UIKit.swap_in(_foot, 0, 8.0)

# "Base shield  +3% → +6%" in one chip
func _gain_chip(id: String, lv: int, gold: bool) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var col: Color = UIKit.GOLD if gold else UIKit.CYAN
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(col, 0.14), 11, Vector2(10, 3)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 7)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(UIKit.label(String(Research.LABEL[id]), 12, UIKit.SOFT))
	h.add_child(UIKit.label(Research.gain_text(id, lv), 13, UIKit.TEXT))
	p.add_child(h)
	return p

func _paint_rush(r: Dictionary) -> void:
	if not is_instance_valid(_rush):
		return
	var c := Research.rush_cost(r)
	var short: bool = not DevTools.on and int(d.get("crystals", 0)) < c
	_rush.text = ("Tap again: spend %d crystals" % c) if _rush_armed else ("Rush  ·  %d crystals" % c)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		_rush.add_theme_color_override(k, RED if short else (UIKit.GOLD if _rush_armed else UIKit.TEXT))

# a slow swell on the one gold button of the bench
func _breathe(b: Button) -> void:
	if Perf.lite() or not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_instance_valid(b):
		return
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween().set_loops()
	tw.tween_property(b, "scale", Vector2(1.025, 1.025), 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE)

# once a second while a project runs: the clock, the ring, the rush price. Nothing else moves.
func _on_tick() -> void:
	if _bench_mode != "run":
		_timer.stop()
		return
	var r := Research.read(d)
	var left := Research.left_s(r)
	if left <= 0:
		Sfx.play("level")
		_bench_state(true)
		_ring.pop()
		_refresh_cards()
		return
	if is_instance_valid(_clock):
		_clock.text = Research.time_text(left)
	_ring.set_share(Research.share(r), 1.0, true)
	if not _rush_armed:
		_paint_rush(r)

# ------------------------------------------------------------------------------------------------ totals
func _totals_card() -> Control:
	var card := PanelContainer.new()
	var sb := UIKit.box(Color(UIKit.CARD, 0.8), Color(1, 1, 1, 0.05), 18, 1)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	card.add_child(v)
	v.add_child(UIKit.title("WHAT YOUR LAB GIVES NOW", 12, UIKit.SOFT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	v.add_child(row)
	for pid in Research.ORDER:
		var def: Dictionary = Research.PROJECTS[pid]
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 1)
		var pic := TextureRect.new()
		pic.texture = UIKit.ic(String(def.icon))
		pic.custom_minimum_size = Vector2(24, 24)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(pic)
		var l := UIKit.title("", 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		cell.add_child(l)
		row.add_child(cell)
		_totals[String(def.stat)] = {"lab": l, "pic": pic, "cell": cell, "id": String(pid)}
	return card

# the strip's numbers from the save; `bump` = the stat that just grew (it counts up and swells)
func _paint_totals(bump: String) -> void:
	var r := Research.read(d)
	for stat in _totals:
		var t: Dictionary = _totals[stat]
		var lv := Research.level(r, String(t.id))
		var l: Label = t.lab
		var pic: TextureRect = t.pic
		pic.modulate = Color.WHITE if lv > 0 else Color(1, 1, 1, 0.3)
		var ink: Color = Color(UIKit.SOFT, 0.6)
		if lv >= Research.MAX_LEVEL:
			ink = UIKit.GOLD
		elif lv > 0:
			ink = UIKit.TEXT
		l.add_theme_color_override("font_color", ink)
		var now := Research.pct(String(t.id), lv)
		if String(stat) == bump and lv > 0:
			var was := Research.pct(String(t.id), lv - 1)
			UIKit.count_up(l, was, now, func(n: int): l.text = "+%d%%" % n, 0.7)
			var cell: Control = t.cell
			UIKit.pulse(cell, 1.25)
		else:
			l.text = ("+%d%%" % now) if lv > 0 else ""

# ------------------------------------------------------------------------------------------------ projects
func _build_tabs() -> void:
	UIKit.clear(_tabs_slot)
	var r := Research.read(d)
	var sug := Research.suggested(d, r)
	var names: Array = []
	var dots: Array = []
	var here := sug == "" and _has_startable(_tab, r)   # (a cost tie: dot the groups with a START only while the open one has none)
	for g in Research.GROUPS.size():
		names.append(String(Research.GROUPS[g].name))
		var flag := false
		if g != _tab and String(r.active) == "":   # the lab is free: where is something to start?
			for id in Research.GROUPS[g].ids:
				if Research.why_not_start(d, r, String(id)) == "" and (sug == String(id) or (sug == "" and not here)):
					flag = true
		elif g != _tab and Research.left_s(r) == 0 and Research.group_of(String(r.active)) == g:
			flag = true   # the finished project sits in that group
		dots.append(flag)
	_tabs_slot.add_child(UIKit.sub_tabs(names, _tab, _on_tab, dots))

func _on_tab(i: int) -> void:
	if i == _tab:
		return
	var dir := 1 if i > _tab else -1
	_tab = i
	_build_tabs()
	_fill_list()
	UIKit.slide_in(_list, dir)

func _fill_list() -> void:
	if _scroll != null:
		_scroll.rekey("research/%d" % _tab)   # (another group in place: its rests are its own; the list does not jump)
	UIKit.clear(_list)
	_cards = {}
	for id in Research.GROUPS[_tab].ids:
		var c := _card(String(id))
		_cards[String(id)] = c
		_list.add_child(c)

# the open group's cards again, each swapped where it stands (no motion, no jump)
func _refresh_cards() -> void:
	for id in _cards.keys():
		var old: Control = _cards[id]
		if not is_instance_valid(old):
			continue
		var at := old.get_index()
		var fresh := _card(String(id))
		_list.remove_child(old)
		old.queue_free()
		_list.add_child(fresh)
		_list.move_child(fresh, at)
		_cards[id] = fresh
	_build_tabs()

func _card(id: String) -> Button:
	var r := Research.read(d)
	var def: Dictionary = Research.PROJECTS[id]
	var lv := Research.level(r, id)
	var active: bool = String(r.active) == id
	var ready: bool = active and Research.left_s(r) == 0
	var maxed: bool = lv >= Research.MAX_LEVEL
	var why := Research.why_not_start(d, r, id)
	var can: bool = why == ""
	var gold: bool = can and Research.suggested(d, r) == id   # one gold button a page: the suggested one
	# no suggestion (equal prices, a new lab): the first START of the open group you can pay is the gold one
	var row_gold: bool = can and id == _row_gold_id(r)
	var busy: bool = String(r.active) != "" and not active
	var short: bool = not can and not busy and not maxed and not active   # the coins, the Alloy or the Cells are missing
	var b := Button.new()
	b.name = "Card_" + id
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 92)
	var edge := Color(1, 1, 1, 0.06)
	if ready:
		edge = Color(UIKit.GOLD, 0.8)
	elif active:
		edge = Color(UIKit.CYAN, 0.9)
	elif gold or row_gold:
		edge = Color(UIKit.GOLD, 0.55)
	elif maxed:
		edge = Color(UIKit.GOLD, 0.25)
	var nb := UIKit.box(Color(UIKit.CARD, 0.9), edge, 22, 1)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, nb)
	b.add_theme_stylebox_override("pressed", UIKit.box(UIKit.CARD_HI, edge, 22, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): _info_sheet(id))
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12.0
	h.offset_right = -12.0
	h.offset_top = 10.0
	h.offset_bottom = -10.0
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	# the picture, on its own dark tile
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(68, 68)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_theme_stylebox_override("panel", UIKit.box(Color(0.03, 0.055, 0.11), Color(UIKit.GOLD if maxed else UIKit.CYAN, 0.22), 16, 1))
	var pic := TextureRect.new()
	pic.texture = UIKit.ic(String(def.icon))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm := MarginContainer.new()
	pm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		pm.add_theme_constant_override(m, 5)   # Luna's project pictures fill their square: a thin rim is enough
	pm.add_child(pic)
	tile.add_child(pm)
	h.add_child(tile)
	b.set_meta("tile", tile)
	# name + pips, the bonus, the price and the time
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 8)
	nh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nl := UIKit.title(String(def.name), 15, UIKit.TEXT)
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nh.add_child(nl)
	var pips := Pips.new()
	pips.lv = lv
	pips.running = active
	nh.add_child(pips)
	b.set_meta("pips", pips)
	v.add_child(nh)
	var chip := _gain_chip(id, lv, maxed)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(chip)
	if not maxed:
		var ph := HBoxContainer.new()
		ph.add_theme_constant_override("separation", 8)
		ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var poor_coins: bool = short and not DevTools.on and int(d.get("coins", 0)) < Research.cost(lv)
		var cost_row := UIKit.iconed(UIKit.ic("ic_coin"), UIKit.num(Research.cost(lv)), 12, RED if poor_coins else UIKit.TEXT, 15.0)
		cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ph.add_child(cost_row)
		_parts_price(ph, lv, short or busy, 15.0)   # the Alloy and Cells it also takes (2026-12-02)
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 4)
		th.mouse_filter = Control.MOUSE_FILTER_IGNORE
		th.add_child(ClockMark.new())
		th.add_child(UIKit.label(Research.time_text(Research.time_s(lv)), 12, UIKit.SOFT))
		ph.add_child(th)
		v.add_child(ph)
	else:
		v.add_child(UIKit.label("All five levels are in.", 12, UIKit.SOFT))
	# ONE button (or the word that says why there is none)
	var act: Control
	if ready:
		act = _state_word("READY", UIKit.GOLD)
	elif active:
		act = _state_word("RUNNING", UIKit.CYAN)
	elif maxed:
		act = _state_word("MAX", UIKit.GOLD)
	elif busy:
		act = _state_word("Lab busy", Color(UIKit.SOFT, 0.8))
	else:
		var sbn: Button
		if gold:
			sbn = UIKit.teal_button("START", 13)   # (the gold START for it is on the bench)
			sbn.add_theme_font_override("font", UIKit.title_font())
		elif row_gold:   # the bench offers nothing: this START is the page's one gold button (size check 2026-12-03)
			sbn = UIKit.gold_button("START", 13)
		elif can:
			sbn = UIKit.teal_button("START", 13)
			sbn.add_theme_font_override("font", UIKit.title_font())
		else:
			sbn = UIKit.ghost_button("START", 13)
			sbn.add_theme_font_override("font", UIKit.title_font())
			sbn.modulate = Color(1, 1, 1, 0.55)
		sbn.custom_minimum_size = Vector2(84, 42)
		UIKit.tap_tall(sbn, 44.0, 42.0)   # a 44 px finger area, drawn 42 as before (size check 2026-12-03)
		sbn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sbn.pressed.connect(func(): _on_start(id))
		act = sbn
	h.add_child(act)
	if busy and not maxed:
		tile.modulate = Color(1, 1, 1, 0.5)   # one project at a time: the others step back
		v.modulate = Color(1, 1, 1, 0.6)
	return b

# the project whose row START is gold: only while the bench is free and offers no suggestion of its own (then the
# bench has the gold START), the first one of the open group that can be started now; "" = none
func _has_startable(g: int, r: Dictionary) -> bool:
	if g < 0 or g >= Research.GROUPS.size():
		return false
	for gid in Research.GROUPS[g].ids:
		if Research.why_not_start(d, r, String(gid)) == "":
			return true
	return false

func _row_gold_id(r: Dictionary) -> String:
	if String(r.active) != "" or Research.suggested(d, r) != "":
		return ""
	for gid in Research.GROUPS[_tab].ids:
		if Research.why_not_start(d, r, String(gid)) == "":
			return String(gid)
	return ""

func _state_word(text: String, col: Color) -> Control:
	var l := UIKit.title(text, 13, col, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(84, 0)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# ------------------------------------------------------------------------------------------------ actions
func _on_start(id: String) -> void:
	d = Progress.read()
	var had := int(d.get("coins", 0))
	var why := Research.start(d, id)
	if why != "":
		Sfx.play("locked")
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("upgrade")
	UIKit.count_up(_coin_l, had, int(d.get("coins", 0)), func(n: int): _coin_l.text = UIKit.num(n), 0.5)
	# its picture flies up into the bench, then the bench takes it
	if Research.group_of(id) != _tab:   # started from the bench: show its group
		_tab = Research.group_of(id)
		_fill_list()
	var from := Vector2.ZERO
	var card: Control = _cards.get(id)
	if is_instance_valid(card) and card.size.x > 0.0:
		var tile: Control = card.get_meta("tile")
		from = tile.global_position + tile.size * 0.5
	_refresh_cards()
	if Perf.lite() or from == Vector2.ZERO:
		_bench_state(true)
		return
	_bench_mode = "flying"
	var fly := TextureRect.new()
	fly.texture = UIKit.ic(String(Research.PROJECTS[id].icon))
	fly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly.size = Vector2(52, 52)
	fly.pivot_offset = Vector2(26, 26)
	fly.position = from - _fx.global_position - Vector2(26, 26)
	_fx.add_child(fly)
	var to := _ring.centre() - _fx.global_position - Vector2(26, 26)
	var tw := fly.create_tween()
	tw.tween_property(fly, "position", to, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(fly, "scale", Vector2(1.3, 1.3), 0.42)
	tw.tween_callback(func():
		fly.queue_free()
		_bench_state(true)
		_ring.pop())

func _on_collect() -> void:
	d = Progress.read()
	var id := Research.collect(d)
	if id == "":
		return
	Progress.write(d)
	Sfx.play("claim")
	var r := Research.read(d)
	var lv := Research.level(r, id)
	# the reward moment on the bench: the picture pops, the bonus counts up
	_bench_mode = "reward"
	_foot.visible = true
	_timer.stop()
	UIKit.clear(_info)
	UIKit.clear(_foot)
	_ring.set_mode("reward", UIKit.ic(String(Research.PROJECTS[id].icon)))
	_ring.pop()
	_info.add_child(UIKit.title(String(Research.PROJECTS[id].name), 19, UIKit.TEXT))
	_info.add_child(UIKit.label("Level %d of %d  ·  done" % [lv, Research.MAX_LEVEL], 12, UIKit.GOLD))
	var big := UIKit.title("", 30, UIKit.GOLD)
	_info.add_child(big)
	_info.add_child(UIKit.label(String(Research.LABEL[id]), 12, UIKit.SOFT))
	UIKit.count_up(big, Research.pct(id, lv - 1), Research.pct(id, lv), func(n: int): big.text = "+%d%%" % n, 0.8)
	_foot.add_child(UIKit.label("Active in every fight.", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	# the card and the strip show it too
	if Research.group_of(id) != _tab:
		_tab = Research.group_of(id)
		_fill_list()
	_refresh_cards()
	var card: Control = _cards.get(id)
	if is_instance_valid(card):
		var pips: Pips = card.get_meta("pips")
		pips.pop()
	_paint_totals(String(Research.PROJECTS[id].stat))
	get_tree().create_timer(1.0 if Perf.lite() else 2.0).timeout.connect(func():
		if _bench_mode == "reward":
			_bench_state(true))

func _on_rush() -> void:
	d = Progress.read()
	var r := Research.read(d)
	if Research.left_s(r) <= 0:
		return
	if not DevTools.on and int(d.get("crystals", 0)) < Research.rush_cost(r):
		Sfx.play("locked")
		_toast("%d crystals needed" % Research.rush_cost(r))
		return
	if not _rush_armed:   # crystals are precious: the first tap asks, the second spends
		_rush_armed = true
		_paint_rush(r)
		var rb := _rush
		get_tree().create_timer(3.0).timeout.connect(func():
			if is_instance_valid(rb) and rb == _rush and _rush_armed:
				_rush_armed = false
				_paint_rush(Research.read(d)))
		return
	var had := int(d.get("crystals", 0))
	var why := Research.rush(d)
	if why != "":
		_toast(why)
		return
	Progress.write(d)
	Sfx.play("buy")
	UIKit.count_up(_crys_l, had, int(d.get("crystals", 0)), func(n: int): _crys_l.text = UIKit.num(n), 0.5)
	_timer.stop()
	_bench_mode = "rushing"
	if is_instance_valid(_rush):
		_rush.disabled = true
	if Perf.lite():
		_bench_state(true)
		_refresh_cards()
		return
	_ring.set_share(1.0, 0.45)
	var me: WeakRef = weakref(self)   # (the page left within half a second: nothing to update)
	get_tree().create_timer(0.5).timeout.connect(func():
		if me.get_ref() == null or not is_inside_tree():
			return
		_bench_state(true)
		_ring.pop()
		_refresh_cards())

# ------------------------------------------------------------------------------------------------ the info sheet
# all five levels of one project: what each gives, what it costs, how long it takes; yours are ticked
func _info_sheet(id: String) -> void:
	var r := Research.read(d)
	var def: Dictionary = Research.PROJECTS[id]
	var lv := Research.level(r, id)
	var active: bool = String(r.active) == id
	# (menu pass 2026-12-02: the house sheet frame, UIKit.sheet_frame, as every pop-up: lit surface, handle,
	# the dim with its own screen copy, a body that scrolls on a short phone; Back closes it through the dim)
	var fr := UIKit.sheet_frame(self)
	var layer: Control = fr.layer
	layer.name = "InfoSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := TextureRect.new()
	pic.texture = UIKit.ic(String(def.icon))
	pic.custom_minimum_size = Vector2(56, 56)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(pic)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.add_theme_constant_override("separation", 2)
	hv.add_child(UIKit.title(String(def.name), 22, UIKit.TEXT))
	var fl := UIKit.label(String(Research.FLAVOUR[id]), 12, UIKit.SOFT)
	fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(fl)
	head.add_child(hv)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)   # Close pinned at the foot, as on every house sheet
	v.add_child(head)
	for i in Research.MAX_LEVEL:
		var have: bool = i < lv
		var next: bool = i == lv
		var row := PanelContainer.new()
		var rs := UIKit.box(Color(UIKit.CARD_HI, 0.9 if next else 0.35), Color(UIKit.CYAN, 0.5) if next else Color(0, 0, 0, 0), 14, 1 if next else 0)
		rs.content_margin_left = 12
		rs.content_margin_right = 12
		rs.content_margin_top = 8
		rs.content_margin_bottom = 8
		row.add_theme_stylebox_override("panel", rs)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		row.add_child(rh)
		var mark_ink: Color = UIKit.SOFT
		if have:
			mark_ink = UIKit.GOLD_INK
		elif next:
			mark_ink = UIKit.TEXT
		var mark := UIKit.title(str(i + 1), 13, mark_ink, HORIZONTAL_ALIGNMENT_CENTER)
		var mp := PanelContainer.new()
		mp.custom_minimum_size = Vector2(26, 26)
		mp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var mark_bg: Color = Color(1, 1, 1, 0.1)
		if have:
			mark_bg = UIKit.GOLD if lv >= Research.MAX_LEVEL else UIKit.CYAN
		mp.add_theme_stylebox_override("panel", UIKit.pill(mark_bg, 13, Vector2.ZERO))
		mp.add_child(mark)
		rh.add_child(mp)
		var tl := UIKit.label(Research.text(id, i + 1), 13, UIKit.TEXT if (have or next) else UIKit.SOFT)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rh.add_child(tl)
		if have:
			rh.add_child(UIKit.label("Yours", 12, UIKit.CYAN if lv < Research.MAX_LEVEL else UIKit.GOLD))
		elif next and active:
			var rdy: bool = Research.left_s(r) == 0
			rh.add_child(UIKit.title("READY" if rdy else "RUNNING", 12, UIKit.GOLD if rdy else UIKit.CYAN))
		else:
			var poor: bool = next and not DevTools.on and int(d.get("coins", 0)) < Research.cost(i)
			var ink: Color = UIKit.SOFT
			if poor:
				ink = RED
			elif next:
				ink = UIKit.TEXT
			var pv := VBoxContainer.new()   # the coins, and under them the Alloy and Cells (2026-12-02)
			pv.add_theme_constant_override("separation", 2)
			pv.alignment = BoxContainer.ALIGNMENT_CENTER
			var cr := UIKit.iconed(UIKit.ic("ic_coin"), UIKit.num(Research.cost(i)), 12, ink, 15.0)
			pv.add_child(cr)
			if not Research.parts(i).is_empty():
				var pr := HBoxContainer.new()
				pr.add_theme_constant_override("separation", 6)
				_parts_price(pr, i, next, 13.0, UIKit.TEXT if next else UIKit.SOFT)   # red only for the part that is short, not for short coins
				pv.add_child(pr)
			rh.add_child(pv)
			var th := HBoxContainer.new()
			th.add_theme_constant_override("separation", 4)
			th.custom_minimum_size = Vector2(72, 0)
			th.add_child(ClockMark.new())
			th.add_child(UIKit.label(Research.time_text(Research.time_s(i)), 12, UIKit.SOFT))
			rh.add_child(th)
		v.add_child(row)

# the Alloy and Cells a level takes, as pictures with numbers; `check` = red when the save lacks them
func _parts_price(row: HBoxContainer, lv: int, check: bool, px: float, ink: Color = UIKit.TEXT) -> void:
	var need := Research.parts(lv)
	var short := Research.parts_short(d, lv) if check and not DevTools.on else {}
	for k in ["alloy", "cell"]:
		if not need.has(k):
			continue
		var pl := UIKit.iconed(Parts.icon(k), UIKit.num(int(need[k])), 12, RED if short.has(k) else ink, px)
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pl)

func _toast(text: String) -> void:
	var l := UIKit.label(text, 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.04, 0.09, 0.95), 16, Vector2(16, 10)))
	p.add_child(l)
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -40.0
	p.custom_minimum_size = Vector2(300, 0)
	_fx.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)

# ------------------------------------------------------------------------------------------------ capture hooks
func _dbg_tab(i: String = "") -> void:   # CAP_CALL="_dbg_tab|1"
	if i != "":
		_tab = int(i)
	_build_tabs()
	_fill_list()

func _dbg_info(id: String = "shield_cells") -> void:
	_info_sheet(id)

func _dbg_start(id: String = "hull_alloy") -> void:
	_tab = Research.group_of(id)
	_build_tabs()
	_fill_list()
	await get_tree().process_frame
	_on_start(id)

func _dbg_collect() -> void:
	_on_collect()

func _dbg_rush() -> void:
	_on_rush()
	_on_rush()
