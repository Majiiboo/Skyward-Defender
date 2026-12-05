class_name BaseTab
extends VBoxContainer
# THE BASE TAB of the Heroes page (2026-11-30, Rudy: "just as clean as the hero menu ... easy to pick
# and choose the different buildings and what they do, so you don't have to read a paragraph").
# gear.gd keeps one of these in its Base box and calls refresh(); everything about the tab is here.
# Four sub-tabs in place of one long scroll:
#   LOADOUT    the base as it stands in the fight (BaseDeck) with the four fielded buildings ON it, and
#              one card for the pod picked: name, level as dots, one short line, "now -> next", one gold
#              LEVEL UP, Change, Details. Tap a pod to pick it; tap it again (or an empty one) to choose.
#   BUILDINGS  all nine as picture cards: level, one icon + number for the job, the pod it stands on,
#              a padlock and the stage for the closed ones, NEW on one that just opened.
#   THEMES     the four themes (Base.THEMES): each its four buildings as pictures (the fielded ones lit), its
#              2 / 3 / 4 bonuses with the reached ones lit, and the Core Pulse power the whole set gives.
#   CORE       the Core Pulse: what it does now (Nova Burst, a whole theme, or pod 1), the choice; the Lab.
# Choosing is always a comparison: the picker sheet shows the candidate against what stands there.
# No rule, price or number lives here: Base (base.gd) has them all. Short words: Base.LINE and friends.

var host                      # gear.gd: the save, the wallet, toasts, the cost button
static var sub := 0           # the sub-tab open (kept while the game runs)
var slot := 0                 # the pod picked on Loadout
var _tabs_slot: VBoxContainer
var _body: VBoxContainer
var _deck: BaseDeck = null
var _card_slot: VBoxContainer = null
var _grid: GridContainer = null
var _shown := -1              # the sub-tab _body holds now
var _sheet: Control = null    # the sheet open now (one at a time)
const NAMES := ["Loadout", "Buildings", "Themes", "Core"]

func _init(h = null) -> void:
	host = h
	add_theme_constant_override("separation", 10)
	_tabs_slot = VBoxContainer.new()
	add_child(_tabs_slot)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	add_child(_body)

# ------------------------------------------------------------------ the save
func _data() -> Dictionary:
	var d: Dictionary = host._read()
	return d

func _coins() -> int:
	return int(host.coins)

func _stage() -> int:
	return int(host.t_unlocked)

func _open(i: int) -> bool:
	return Base.slot_open(i, _stage()) or DevTools.on

func _write(data: Dictionary, b: Dictionary) -> void:
	data["base"] = Base.write(b)
	host._write_data(data)
	host.coins = int(data.get("coins", 0))

# the buildings the player could build or has: what counts as "open now" for the NEW chip
func _open_ids(data: Dictionary) -> Array:
	var out: Array = []
	for id in Base.ORDER:
		if Base.can_build(data, String(id)) or Base.read(data).levels.has(id):
			out.append(String(id))
	return out

# the buildings that count with these four slots (on open pods)
func _on_for(slots: Array) -> Array:
	var on: Array = []
	for i in Base.SLOTS:
		if String(slots[i]) != "" and _open(i):
			on.append(String(slots[i]))
	return on

# the themes live with these four slots: {theme: step 2 / 3 / 4}
func _themes_for(slots: Array) -> Dictionary:
	return Base.themes_for(_on_for(slots))

# put `id` on a pod; a building that stood on another pod trades places with the one here, so the
# base never loses a building by a move (Base.place alone leaves the old pod empty)
func _place(b: Dictionary, at: int, id: String) -> void:
	var was := String(b.slots[at])
	var old: int = b.slots.find(id) if id != "" else -1
	Base.place(b, at, id)
	if old >= 0 and old != at and was != "" and _open(old):
		b.slots[old] = was

# ------------------------------------------------------------------ the tab
func refresh(arrive: bool = false) -> void:
	var data := _data()
	var back := Base.migrate(data)
	if back > 0 or not data.has("base"):
		data["base"] = Base.write(Base.read(data))
		host._write_data(data)
		host.coins = int(data.get("coins", 0))
		if back > 0:
			host._toast("Turrets retired: %s coins back for your base" % UIKit.num(back))
	if TabKit.mark_seen(data, "base", [], _open_ids(data)):   # the first visit: what is open now is not "new"
		host._write_data(data)
	host._paint_wallet()
	if sub == 3 and not _core_open(data):
		sub = 0
	var fresh: bool = arrive or _shown != sub
	_paint_tabs(data)
	if fresh:
		TabKit.clear(_body)
		_deck = null
		_card_slot = null
		_grid = null
		_shown = sub
	match sub:
		0: _loadout(data, fresh)
		1: _buildings(data, fresh)
		2: _themes(data, fresh)
		_: _core(data, fresh)
	if fresh and not arrive:
		UIKit.swap_in(_body, 0, 6.0)

func _paint_tabs(data: Dictionary) -> void:
	var b := Base.read(data)
	var fresh_ids := _new_ids(data, b)
	var dots := [Research.open(data) and Research.wants(data), not fresh_ids.is_empty(), false, false]   # (the lab's dot: its tile is at the foot of Loadout)
	var names: Array = NAMES if _core_open(data) else NAMES.slice(0, 3)   # Core only once the pulse is open (hidden, not greyed: 2026-12-02)
	dots.resize(names.size())
	var sig := "%d|%s" % [sub, dots]
	if String(_tabs_slot.get_meta("sig", "")) == sig:
		return
	_tabs_slot.set_meta("sig", sig)
	TabKit.clear(_tabs_slot)
	_tabs_slot.add_child(UIKit.sub_tabs(names, sub, func(i: int):
		if i == sub:
			return
		sub = i
		Sfx.play("tap")
		refresh(), dots))

func _core_open(data: Dictionary) -> bool:
	return Base.pulse_open(data)   # (2026-12-04: the tab is the Core Pulse alone; the lab tile moved to Loadout)

# THE ONE NEXT CARD of the Base page (2026-12-02): the next building or pod a stage opens (Unlocks.next_up "base")
func _next_under(box: Control, data: Dictionary) -> void:
	var old := box.get_node_or_null("NextUp")
	if old != null:
		box.remove_child(old)
		old.queue_free()
	var nc := UIKit.next_card(Unlocks.next_up(data, "base"))
	if nc != null:
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(nc)

func _new_ids(data: Dictionary, b: Dictionary) -> Array:
	var was: Array = TabKit.seen(data, "base", _open_ids(data))
	var out: Array = []
	for id in Base.ORDER:
		if not b.levels.has(id) and Base.can_build(data, String(id)) and not was.has(String(id)):
			out.append(String(id))
	return out

# ------------------------------------------------------------------ LOADOUT
func _loadout(data: Dictionary, fresh: bool) -> void:
	var b := Base.read(data)
	if fresh:
		_deck = BaseDeck.new()
		_deck.pod_tapped.connect(_on_pod)
		_body.add_child(_deck)
		_card_slot = VBoxContainer.new()
		_body.add_child(_card_slot)
	var was: Array = _deck.pods
	var pods: Array = []
	var locked: Array = []
	for i in Base.SLOTS:
		var id := String(b.slots[i])
		var open := _open(i)
		var pd := {"open": open, "level": Base.level(b, id) if id != "" else 0, "flash": 0.0, "id": id}
		if id != "" and open:
			pd["col"] = Base.BUILDINGS[id].col
			pd["tex"] = Base.pic(id)
			pd["evo"] = Base.has_evo(b, id)
		if not fresh and i < was.size() and id != "" and open:
			var old: Dictionary = was[i]
			if String(old.get("id", "")) != id or int(old.get("level", 0)) != int(pd.level):
				pd["flash"] = 1.0   # this pod just got its building, or a level: it flashes once
			else:
				pd["flash"] = float(old.get("flash", 0.0))
		pods.append(pd)
		locked.append("")   # (a closed pod: no padlock and stage under it any more; its card names when it opens, 2026-12-02)
	var full := Base.full_theme_for(_on_for(b.slots))   # a whole theme: the base wears its colour
	# pod 1's beads to the core: only while pod 1 shapes the pulse (a whole theme or Nova Burst take its place)
	var pmark := "off" if not Base.pulse_open(data) else ("on" if Base.pulse_power(data) == String(b.slots[0]) else "")
	_deck.show_pods(pods, Base.theme_col(full) if full != "" else Color(0, 0, 0, 0), locked, slot, pmark)
	var old_id := String(_card_slot.get_meta("id", "-"))
	var old_lv := int(_card_slot.get_meta("lv", 0))
	TabKit.clear(_card_slot)
	var id_now := String(b.slots[slot]) if _open(slot) else ""
	var card := _pod_card(data, b, old_lv if old_id == id_now else -1)
	_card_slot.add_child(card)
	if _open(slot):
		_next_under(_card_slot, data)
	_card_slot.set_meta("id", id_now)
	_card_slot.set_meta("lv", Base.level(b, id_now) if id_now != "" else 0)
	if not fresh and old_id != id_now:
		UIKit.swap_in(card, 0, 6.0)
	_lab_tile(data)   # the Research Lab at the foot (2026-12-04: it was on the Core tab)

func _on_pod(i: int) -> void:
	var b := Base.read(_data())
	var again: bool = i == slot
	slot = i
	Sfx.play("tap")
	refresh()
	if _open(i) and (again or String(b.slots[i]) == ""):
		_picker(i)   # a second tap on a pod, or any tap on an empty one: choose what stands there

# the card of the pod picked: what stands there, in one glance
func _pod_card(data: Dictionary, b: Dictionary, from_lv: int) -> PanelContainer:
	var p := UIKit.panel(22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	if not _open(slot):
		var nc := UIKit.next_card({"name": "Pod %d" % (slot + 1), "when": "stage %d" % int(Base.SLOT_OPENS_AFTER[slot]), "pic": UIKit.ic("ic_base")})
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(nc)
		return p
	var id := String(b.slots[slot])
	if id == "":
		v.add_child(UIKit.title("Pod %d is empty" % (slot + 1), 22, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
		var pick := UIKit.gold_button("CHOOSE A BUILDING", 20)   # the same gold bar as LEVEL UP (gear.gd LEVEL_BTN_PX / _H), standing still
		pick.custom_minimum_size = Vector2(0, 56)
		pick.pressed.connect(func(): _picker(slot))
		v.add_child(pick)
		return p
	var def: Dictionary = Base.BUILDINGS[id]
	var lv := Base.level(b, id)
	v.add_child(UIKit.title(String(def.name), 24, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var lrow := HBoxContainer.new()
	lrow.alignment = BoxContainer.ALIGNMENT_CENTER
	lrow.add_theme_constant_override("separation", 8)
	var lvl := UIKit.title("Lv.%d" % lv, 14, UIKit.TEXT)
	lrow.add_child(lvl)
	lrow.add_child(TabKit.pips(Base.MAX_LEVEL, lv, def.col, [Base.PERK_LEVEL, Base.EVO_LEVEL]))
	v.add_child(lrow)
	var line := UIKit.label(Base.line(id), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(line)
	# what it gives: now -> next, then what is live on top (its themes, its pulse shape) as small gold chips
	var chips := HFlowContainer.new()
	chips.alignment = FlowContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("h_separation", 8)
	chips.add_theme_constant_override("v_separation", 6)
	var stat := TabKit.stat_chip(Base.stat_icon(id), "%s %s" % [Base.stat_name(id), Base.gain(id, lv)], Base.gain(id, lv + 1) if lv < Base.MAX_LEVEL else "", 16)
	chips.add_child(stat)
	var live: Dictionary = Base.themes_live(data)
	for th in Base.themes_of(id):   # its themes that are live: the theme's symbol and how many of four stand
		if live.has(th):
			chips.add_child(TabKit.live_chip(Base.theme_icon(th), "%s %d/4" % [Base.theme_name(th), int(live[th])]))
	if slot == 0 and Base.pulse_open(data) and Base.pulse_power(data) == id:
		chips.add_child(TabKit.live_chip(UIKit.ic("ic_energy"), "Pulse + %s" % Base.pulse_name(id)))
	v.add_child(chips)
	if from_lv > 0 and from_lv != lv:   # it just went up: the level and the number answer
		UIKit.pulse(lvl, 1.4)
		UIKit.pulse(stat, 1.1)
	var why := Base.why_not_level(data, b, id)
	if lv >= Base.MAX_LEVEL:
		var mx := HBoxContainer.new()   # nothing left to buy: its evolution, live, in place of the gold button
		mx.alignment = BoxContainer.ALIGNMENT_CENTER
		mx.add_child(TabKit.live_chip(Base.pic(id), "%s · MAX" % Base.evo_name(id)))
		v.add_child(mx)
	else:
		var up: Button = host._level_up_btn("LEVEL UP", Base.level_cost(lv), Base.level_parts(lv))   # the hero page's LEVEL UP (phone note 7)
		up.disabled = why != ""
		up.pressed.connect(func(): _level_up(id))
		Sources.tap_needs(up, Base.level_parts(lv), Base.level_cost(lv))   # short of a part: a tap on the dark button says where to find it
		v.add_child(up)   # (no breathing: the hero page's LEVEL UP stands still; the bar growing and shrinking read as a glitch)
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 8)
	var ch := UIKit.teal_button("Change", 14)
	ch.custom_minimum_size = Vector2(0, 46)
	ch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch.pressed.connect(func(): _picker(slot))
	act.add_child(ch)
	var more := UIKit.ghost_button("Details", 13)
	more.custom_minimum_size = Vector2(0, 46)
	more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	more.pressed.connect(func(): building_sheet(id))
	act.add_child(more)
	v.add_child(act)
	return p

# ------------------------------------------------------------------ BUILDINGS
func _buildings(data: Dictionary, fresh: bool) -> void:
	var b := Base.read(data)
	if fresh:
		_grid = GridContainer.new()
		_grid.columns = 3
		_grid.add_theme_constant_override("h_separation", 8)
		_grid.add_theme_constant_override("v_separation", 8)
		_body.add_child(_grid)
	var fresh_ids := _new_ids(data, b)
	var old := {}
	for c in _grid.get_children():
		old[String(c.get_meta("id", ""))] = String(c.get_meta("sig", ""))
	TabKit.clear(_grid)
	for bid in Base.ORDER:
		var id := String(bid)
		var def: Dictionary = Base.BUILDINGS[id]
		var own: bool = Base.owned(b, id)
		var lv := Base.level(b, id)
		var o := {"tex": Base.pic(id), "name": String(def.name), "col": def.col, "h": 138.0}
		if own:
			o["lv"] = lv
			o["job"] = [Base.stat_icon(id), Base.gain(id, lv)]
			o["up"] = Base.why_not_level(data, b, id) == ""
			if b.slots.has(id):
				o["badge"] = str(b.slots.find(id) + 1)
		elif not Base.can_build(data, id):
			continue   # not open yet: not shown (Rudy 2026-12-02); the Next card under the grid names the next one
		else:
			o["dim"] = true
			o["new"] = fresh_ids.has(id)
			o["price"] = UIKit.price(UIKit.ic("ic_coin", "ui_coin"), Base.build_cost(id), _coins() >= Base.build_cost(id) or DevTools.on, 13) if Base.build_cost(id) > 0 else UIKit.label("Free", 13, UIKit.TEXT)
		var card := TabKit.pick_card(o)
		var sig := "%s|%d|%s|%s" % [own, lv, o.get("badge", ""), o.get("lock", "")]
		card.set_meta("id", id)
		card.set_meta("sig", sig)
		card.pressed.connect(func(): building_sheet(id))
		_grid.add_child(card)
		if not fresh and old.has(id) and String(old[id]) != sig:
			UIKit.pulse(card, 1.06)   # only the card that changed answers
	_next_under(_body, data)
	if fresh:
		UIKit.fade_rows(_grid)

# ------------------------------------------------------------------ THEMES
# One card a theme: its symbol, name and how many of its four stand (2 / 3 / 4 lights it); the four
# building pictures (fielded = lit, not built = dark); the three steps as icon + number, the reached
# ones lit; the pulse the whole set gives. A whole theme wears its colour on the card's edge.
func _themes(data: Dictionary, fresh: bool) -> void:
	if not fresh:
		return
	var b := Base.read(data)
	var on: Array = _on_for(b.slots)
	var live: Dictionary = Base.themes_for(on)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	_body.add_child(rows)
	for th in Base.THEME_ORDER:
		rows.add_child(_theme_card(String(th), b, on, int(live.get(th, 0)), Base.pulse_open(data)))
	UIKit.fade_rows(rows)

func _theme_card(th: String, b: Dictionary, on: Array, step: int, p_open: bool) -> Button:
	var d: Dictionary = Base.THEMES[th]
	var tcol: Color = Base.theme_col(th)
	var n := Base.theme_count(th, on)
	var full: bool = n >= 4
	var row := Button.new()
	var sb := UIKit.glass(18)
	if full:
		sb.border_color = Color(tcol, 0.9)
		sb.set_border_width_all(2)
		sb.bg_color = Color(tcol.darkened(0.82), 0.96)
	elif step > 0:
		sb.border_color = Color(tcol, 0.45)
	for st in ["normal", "hover", "pressed", "disabled"]:
		row.add_theme_stylebox_override(st, sb)
	row.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 12)
	m.add_child(v)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_child(m)
	# the head: symbol, name, count
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := TabKit.pic(Base.theme_icon(th), 30.0, step == 0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(ic)
	var nm := UIKit.title(String(d.name), 17, tcol if step > 0 else UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(nm)
	var cnt := UIKit.chip("%d/4" % n, tcol if step > 0 else UIKit.SOFT)
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cnt)
	v.add_child(head)
	# the four buildings
	var pics := HBoxContainer.new()
	pics.alignment = BoxContainer.ALIGNMENT_CENTER
	pics.add_theme_constant_override("separation", 10)
	pics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bid in Array(d.bld):
		var id := String(bid)
		var cell := Control.new()
		cell.custom_minimum_size = Vector2(54, 54)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lit: bool = on.has(id)
		var own: bool = b.levels.has(id) or DevTools.on
		var bc: Color = Color(Base.BUILDINGS[id].col)
		cell.draw.connect(func():
			var c := cell.size * 0.5
			cell.draw_circle(c, 26.0, Color(bc, 0.16) if lit else Color(1, 1, 1, 0.04))
			cell.draw_arc(c, 26.0, 0.0, TAU, 40, Color(tcol, 0.95) if lit else Color(1, 1, 1, 0.12), 2.0 if lit else 1.0, true))
		var pp := TabKit.pic(Base.pic(id), 40.0, not own)
		pp.set_anchors_preset(Control.PRESET_CENTER)
		pp.offset_left = -20.0
		pp.offset_right = 20.0
		pp.offset_top = -20.0
		pp.offset_bottom = 20.0
		if own and not lit:
			pp.modulate = Color(1, 1, 1, 0.5)
		cell.add_child(pp)
		pics.add_child(cell)
	v.add_child(pics)
	# the three steps: 2, 3, 4 as a small badge and icon + number pieces; reached = lit
	for s in [2, 3, 4]:
		var reached: bool = step >= int(s)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge := UIKit.chip(str(s), tcol if reached else Color(UIKit.SOFT, 0.6))
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(badge)
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 10)
		fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for piece in Base.theme_lines(th, int(s)):
			var it := UIKit.iconed(UIKit.ic(String(piece.icon)), "%s %s" % [String(piece.num), String(piece.what)], 12, UIKit.TEXT if reached else UIKit.SOFT, 15.0)
			it.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not reached:
				it.modulate = Color(1, 1, 1, 0.6)
			fl.add_child(it)
		line.add_child(fl)
		v.add_child(line)
	# the pulse a whole set gives
	var pl := HBoxContainer.new()
	pl.add_theme_constant_override("separation", 8)
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pchip := TabKit.live_chip(UIKit.ic("ic_energy"), "Pulse: %s" % String(d.pulse), full and p_open)
	pchip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pl.add_child(pchip)
	v.add_child(pl)
	var say: String = String(d.pulse_short) if full else ("Field all four for its pulse." if n >= 2 else "Field two or more to light it.")
	row.pressed.connect(func(): UIKit.toast(host, say, Base.theme_icon(th), tcol if full else UIKit.TEXT))
	UIKit.press_fx(row)
	# a Button does not grow with its content: size it to the margin box once laid out
	row.custom_minimum_size = Vector2(0, 0)
	m.minimum_size_changed.connect(func(): row.custom_minimum_size.y = m.get_combined_minimum_size().y)
	row.custom_minimum_size.y = m.get_combined_minimum_size().y
	return row

# ------------------------------------------------------------------ CORE
func _core(data: Dictionary, fresh: bool) -> void:
	TabKit.clear(_body)
	var b := Base.read(data)
	var open: bool = Base.pulse_open(data)
	var id := String(b.slots[0])
	var power := Base.pulse_power(data)   # a theme, pod 1's building or ""
	var col: Color = Base.BUILDINGS[id].col if id != "" else UIKit.CYAN
	if Base.THEMES.has(power):
		col = Base.theme_col(power)
	var p := UIKit.panel(22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var core_tex: Texture2D = load("res://base/core.png") if ResourceLoader.exists("res://base/core.png") else UIKit.ic("ic_energy")
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, 132)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gc: Color = col if open else Color(0.4, 0.45, 0.55)
	holder.draw.connect(func():
		var c := holder.size * 0.5 + Vector2(0, 10)
		for i in 5:
			holder.draw_circle(c, 92.0 - i * 13.0, Color(gc, 0.03 + 0.018 * i)))
	var cp := TabKit.pic(core_tex, 132.0, not open)
	cp.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(cp)
	if open and ResourceLoader.exists("res://base/core_light.png"):   # its eye is lit once the pulse is yours (her light piece, same canvas)
		var eye := TabKit.pic(load("res://base/core_light.png"), 132.0)
		eye.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.add_child(eye)
	v.add_child(holder)
	# REBUILT 2026-12-04 (phone note 3, Rudy: "what is Core for?"): the tab is about the Core Pulse alone. The title
	# names it, one line says how to use it, then two rows: what EVERY pulse does, and the extra pod 1's building
	# (or a whole theme) adds, with the building's own picture and name. "Change Pod 1" opens the pod picker.
	v.add_child(UIKit.title("Core Pulse", 24, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var cl := UIKit.label(Base.CORE_LINE, 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)   # (CORE TAP: one tap, the hero's move + the pulse)
	cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(cl)
	if not open:
		v.add_child(UIKit.locked_chip_row("Stage %d" % Base.PULSE_FROM))
	_body.add_child(p)
	# PULSE: every pulse, whatever stands on pod 1 (icon + words, its cooldown with the cuts in)
	var wait: float = float(Heroes.cd_total(data, Base.PULSE_WAIT).pulse) * (Base.NOVA_WAIT if power == "starfall" else 1.0)
	var chips := HFlowContainer.new()
	chips.alignment = FlowContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 6)
	for pr in Base.pulse_row():
		chips.add_child(TabKit.stat_chip(UIKit.ic(String(pr[0]), "ic_energy"), String(pr[1]), "", 13))
	chips.add_child(TabKit.stat_chip(UIKit.ic("q_clock", "tab_daily"), "Cooldown %d s" % roundi(wait), "", 13))
	_body.add_child(_core_row("Pulse", UIKit.CYAN, chips))
	# + EXTRA: a whole theme's power, else pod 1's building, else nothing (one wording: Base.PLAIN)
	var ex := VBoxContainer.new()
	ex.add_theme_constant_override("separation", 10)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	ex.add_child(line)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var taste := Base.core_taste_for(_on_for(b.slots))   # CORE TAP: 2 or 3 of a theme add a taste of its power
	var kc: Color = UIKit.GOLD
	if Base.THEMES.has(power):
		kc = col
		line.add_child(_core_pic(Base.theme_icon(power), false))
		words.add_child(UIKit.title(Base.power_name(power), 17, col))
		var tl := UIKit.label(Base.power_short(power), 13, UIKit.TEXT)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(tl)
		words.add_child(UIKit.stat_list(Base.power_stats(power), HORIZONTAL_ALIGNMENT_LEFT))
		line.add_child(words)
		var fl := UIKit.label(Base.FULL_THEME_LINE, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ex.add_child(fl)
	elif id != "":
		line.add_child(_core_pic(Base.pic(id), false))
		words.add_child(UIKit.title("%s on Pod 1" % String(Base.BUILDINGS[id].name), 15, UIKit.TEXT))
		var et := UIKit.label(Base.extra_text(id), 13, UIKit.GOLD)
		et.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(et)
		line.add_child(words)
	else:
		kc = UIKit.SOFT
		line.add_child(_core_pic(UIKit.ic("ic_base"), true))
		words.add_child(UIKit.title("Pod 1 is empty", 15, UIKit.TEXT))
		if taste.is_empty():   # (only with no theme taste either: else the card said "no extra" and then listed one)
			words.add_child(UIKit.label("%s: no extra" % Base.PLAIN, 13, UIKit.SOFT))
		line.add_child(words)
	if not taste.is_empty():
		var tt := UIKit.label(Base.taste_text(taste), 13, Base.theme_col(String(taste.th)))
		tt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(tt)
	if open:
		var chg := UIKit.teal_button("Change Pod 1", 14)   # the Loadout's pod picker: names, trades, themes, the pulse
		chg.custom_minimum_size = Vector2(0, 46)
		chg.pressed.connect(func(): _picker(0))
		ex.add_child(chg)
	_body.add_child(_core_row("+ Extra", kc, ex))
	if fresh:
		UIKit.fade_rows(_body)

# one row of the Core tab: a small coloured heading, then what it holds, on a card
func _core_row(head: String, col: Color, content: Control) -> PanelContainer:
	var p := UIKit.panel(18)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(UIKit.title(head.to_upper(), 11, col))
	v.add_child(content)
	p.add_child(v)
	return p

# a picture on a faint ring (the building on pod 1, a theme's symbol)
func _core_pic(tex: Texture2D, dim: bool) -> Control:
	var tr := TabKit.pic(tex, 60.0, dim)
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return tr

# THE RESEARCH LAB tile (2026-12-04: from the Core tab to the foot of Loadout; it is on Home too)
func _lab_tile(data: Dictionary) -> void:
	var old := _body.get_node_or_null("LabTile")
	if not Research.open(data):
		if old != null:
			_body.remove_child(old)
			old.queue_free()
		return
	if old != null:
		_body.move_child(old, -1)
		(old.get_node("LabBadge") as ResearchBadge).refresh()
		return
	var lab: Button = ResearchBadge.tile(func():
		get_tree().root.set_meta("lab_back", "res://hub.tscn")
		get_tree().root.set_meta("hub_tab", "NavGear")   # Back returns to Home on the Heroes tab (with its bar)
		get_tree().root.set_meta("gear_page", 1)
		UIKit.go(host, "res://research_page.tscn"))
	lab.name = "LabTile"
	_body.add_child(lab)
	(lab.get_node("LabBadge") as ResearchBadge).refresh()

# ------------------------------------------------------------------ sheets
func _open_sheet() -> Dictionary:
	if is_instance_valid(_sheet):
		_sheet.queue_free()
	var r := UIKit.sheet_frame(host)
	_sheet = r.layer
	_sheet.z_index = 30   # above the first-time hint card (z 20)
	return r

# two things side by side with an arrow between: what stands there now, what would
func _versus(a_tex: Texture2D, a_name: String, b_tex: Texture2D, b_name: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	for side in [[a_tex, a_name, false], [b_tex, b_name, true]]:
		var sv := VBoxContainer.new()
		sv.custom_minimum_size = Vector2(150, 0)
		sv.add_theme_constant_override("separation", 2)
		var tr := TabKit.pic(side[0], 64.0 if bool(side[2]) else 48.0)
		tr.custom_minimum_size = Vector2(0, 64)
		if not bool(side[2]):
			tr.modulate = Color(1, 1, 1, 0.75)
		sv.add_child(tr)
		var nl := UIKit.title(String(side[1]), 13, UIKit.TEXT if bool(side[2]) else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.clip_text = true
		sv.add_child(nl)
		h.add_child(sv)
		if not bool(side[2]):
			var ar := UIKit.label(TabKit.ARROW, 20, UIKit.SOFT)
			ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(ar)
	return h

# CHOOSE what stands on a pod: the candidate against what is there, numbers side by side
func _picker(at: int) -> void:
	var data := _data()
	var b := Base.read(data)
	var cur := String(b.slots[at])
	var r := _open_sheet()
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	var head := {"kicker": "Pod %d" % (at + 1), "title": "Choose a building"}
	if at == 0 and Base.pulse_open(data) and Base.full_theme(data) == "":   # (a full theme replaces pod 1's extra: review 2026-12-04)
		head["sub"] = "It also adds the Core Pulse extra."
	UIKit.sheet_head(body, head)
	var cmp := VBoxContainer.new()
	cmp.add_theme_constant_override("separation", 6)
	body.add_child(cmp)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	var go := UIKit.gold_button("PLACE", 17)
	go.custom_minimum_size = Vector2(0, 54)
	go.disabled = true
	foot.add_child(go)
	var pick := [""]
	var cards := {}
	var show_cmp := func():
		TabKit.clear(cmp)
		var id: String = pick[0]
		if id == "":
			if cur != "":
				var now := HBoxContainer.new()
				now.alignment = BoxContainer.ALIGNMENT_CENTER
				now.add_child(TabKit.stat_chip(Base.pic(cur), "%s  Lv.%d" % [String(Base.BUILDINGS[cur].name), Base.level(b, cur)]))
				cmp.add_child(now)
			return
		var from: int = b.slots.find(id)
		cmp.add_child(_versus(Base.pic(cur) if cur != "" else UIKit.ic("ic_base"), String(Base.BUILDINGS[cur].name) if cur != "" else "Empty pod", Base.pic(id), String(Base.BUILDINGS[id].name)))
		var after: Dictionary = {"slots": b.slots.duplicate(), "levels": b.levels}
		_place(after, at, id)
		var stays: bool = cur != "" and after.slots.has(cur)   # a trade of places: nothing leaves the base
		if cur != "" and not stays:
			cmp.add_child(TabKit.cmp_row(Base.stat_icon(cur), Base.stat_name(cur), Base.gain(cur, Base.level(b, cur)), "0", -1))
		if from < 0 or not _open(from):
			cmp.add_child(TabKit.cmp_row(Base.stat_icon(id), Base.stat_name(id), "0", Base.gain(id, Base.level(b, id)), 1))
		var t0 := _themes_for(b.slots)
		var t1 := _themes_for(after.slots)
		for th in Base.THEME_ORDER:   # a theme that changes step: its count now -> then
			var s0 := int(t0.get(th, 0))
			var s1 := int(t1.get(th, 0))
			if s0 != s1:
				cmp.add_child(TabKit.cmp_row(Base.theme_icon(th), Base.theme_name(th), ("%d/4" % s0) if s0 > 0 else "", ("%d/4" % s1) if s1 > 0 else "off", 1 if s1 > s0 else -1))
		if Base.pulse_open(data):   # what the pulse would be: a whole theme takes over, or pod 1 changes its shape
			var d_after := data.duplicate()
			d_after["base"] = Base.write(after)
			var p0 := Base.pulse_power(data)
			var p1 := Base.pulse_power(d_after)
			if p0 != p1:
				cmp.add_child(TabKit.cmp_row(UIKit.ic("ic_energy"), "Pulse", Base.power_name(p0), Base.power_name(p1), 0))
		if cmp.get_child_count() == 1:
			cmp.add_child(TabKit.cmp_row(UIKit.ic("ic_base"), "Trades places with pod %d" % (from + 1), "", "same bonuses", 0))
		UIKit.fade_rows(cmp)
	var n := 0
	for bid in Base.ORDER:
		var id := String(bid)
		if id == cur or not Base.owned(b, id):
			continue
		n += 1
		var def: Dictionary = Base.BUILDINGS[id]
		var o := {"tex": Base.pic(id), "name": String(def.name), "col": def.col, "h": 116.0, "lv": Base.level(b, id),
			"job": [Base.stat_icon(id), Base.gain(id, Base.level(b, id))]}
		if b.slots.has(id):
			o["badge"] = str(b.slots.find(id) + 1)
		var card := TabKit.pick_card(o)
		cards[id] = card
		card.pressed.connect(func():
			pick[0] = id
			for k in cards:
				TabKit.mark(cards[k], Base.BUILDINGS[k].col, k == id)
			go.disabled = false
			Sfx.play("tap")
			show_cmp.call())
		grid.add_child(card)
	if n == 0:
		grid.visible = false
		body.add_child(UIKit.empty_state("Nothing else is built yet.", UIKit.ic("ic_base")))
		go.text = "SEE BUILDINGS"
		go.disabled = false
		go.pressed.connect(func():
			UIKit.close_sheet(r.layer)
			sub = 1
			refresh())
	else:
		go.pressed.connect(func():
			if pick[0] == "":
				return
			var id: String = pick[0]
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, at, id)
			_write(d2, b2)
			Sfx.play("tap")
			var from_pt: Vector2 = (cards[id] as Control).get_global_rect().get_center()
			UIKit.close_sheet(r.layer)
			_fly_to_pod(id, at, from_pt))
	if cur != "":
		var rm := UIKit.ghost_button("Remove from pod", 13)
		rm.custom_minimum_size = Vector2(0, 44)
		rm.pressed.connect(func():
			var d2 := _data()
			var b2 := Base.read(d2)
			Base.place(b2, at, "")
			_write(d2, b2)
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			refresh())
		foot.add_child(rm)
	show_cmp.call()
	UIKit.fade_rows(grid)

# the building travels to its pod, then the pod flashes (the deck is told once it lands)
func _fly_to_pod(id: String, at: int, from_pt: Vector2) -> void:
	slot = at
	if sub == 3:   # chosen from the Core tab ("Change Pod 1"): it stays, its + Extra row answers
		refresh()
		return
	if sub != 0:
		sub = 0
		refresh(true)
		_deck.pods[at]["flash"] = 1.0
		return
	if not is_instance_valid(_deck):
		refresh()
		return
	TabKit.fly(host, Base.pic(id), from_pt - host.get_global_rect().position, _deck.pod_screen(at) - host.get_global_rect().position, 72.0, 40.0, func(): refresh())

# ONE BUILDING: what it does, level by level, and the one thing to do with it
func building_sheet(id: String) -> void:
	var data := _data()
	if TabKit.mark_seen(data, "base", [id], _open_ids(data)):
		host._write_data(data)
		_paint_tabs(data)
	var r := _open_sheet()
	_fill_building(r, id, -1)

func _fill_building(r: Dictionary, id: String, from_lv: int) -> void:
	var data := _data()
	var b := Base.read(data)
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	TabKit.clear(body)
	TabKit.clear(foot)
	var def: Dictionary = Base.BUILDINGS[id]
	var own: bool = Base.owned(b, id)
	var lv := Base.level(b, id)
	var can: bool = Base.can_build(data, id)
	var o := {"title": String(def.name), "sub": Base.line(id), "pic_col": def.col}
	if from_lv < 0:
		o["pic"] = Base.pic(id)
		o["pic_px"] = 92
	else:   # a level went in: the picture stays where it is (no second entrance)
		var keep := TabKit.pic(Base.pic(id), 92.0)
		keep.custom_minimum_size = Vector2(0, 92)
		body.add_child(keep)
	UIKit.sheet_head(body, o)
	var lrow := HBoxContainer.new()
	lrow.alignment = BoxContainer.ALIGNMENT_CENTER
	lrow.add_theme_constant_override("separation", 8)
	var lvl := UIKit.title("Lv.%d" % lv if own else "Not built", 14, UIKit.TEXT if own else UIKit.SOFT)
	lrow.add_child(lvl)
	lrow.add_child(TabKit.pips(Base.MAX_LEVEL, lv if own else 0, def.col, [Base.PERK_LEVEL, Base.EVO_LEVEL]))
	if own and b.slots.has(id):
		lrow.add_child(UIKit.chip("Pod %d" % (b.slots.find(id) + 1), UIKit.CYAN))
	body.add_child(lrow)
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	var show_lv: int = maxi(lv, 1) if own else 1
	var stat := TabKit.stat_chip(Base.stat_icon(id), "%s %s" % [Base.stat_name(id), Base.gain(id, show_lv)], Base.gain(id, show_lv + 1) if own and lv < Base.MAX_LEVEL else "", 17)
	crow.add_child(stat)
	body.add_child(crow)
	if Base.pulse_cut(id, 1) > 0.0 and Base.pulse_open(data):   # COOLDOWNS FROM LEVELLING: the Reactor's levels also cut the Core Pulse wait (once the pulse is open)
		var prow := HBoxContainer.new()
		prow.alignment = BoxContainer.ALIGNMENT_CENTER
		prow.add_child(TabKit.stat_chip(UIKit.ic("ic_energy"), Heroes.cd_line(Base.pulse_cut(id, show_lv), "Pulse wait"),
			("-%d%%" % roundi(Base.pulse_cut(id, show_lv + 1) * 100.0)) if own and lv < Base.MAX_LEVEL else "", 14))
		body.add_child(prow)
	if from_lv > 0 and from_lv != lv:
		UIKit.pulse(lvl, 1.4)
		UIKit.pulse(stat, 1.12)
	# what else it can do: two milestones, its themes, its pulse shape; gold = live now
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	body.add_child(rows)
	rows.add_child(TabKit.mile_row(Base.pic(id), "Lv.%d perk" % Base.PERK_LEVEL, String(Base.PERK_SHORT[id]), own and Base.has_perk(b, id), "Lv.%d" % Base.PERK_LEVEL))
	rows.add_child(TabKit.mile_row(Base.pic(id), Base.evo_name(id), String(Base.EVO_SHORT[id]), own and Base.has_evo(b, id), "Lv.%d" % Base.EVO_LEVEL))
	var live: Dictionary = Base.themes_live(data)
	var on_now: Array = _on_for(b.slots)
	for th in Base.themes_of(id):   # the themes it belongs to: the others in it, and how many of four stand now
		var others: Array = []
		for ob in Array(Base.THEMES[th].bld):
			if String(ob) != id:
				others.append(String(Base.BUILDINGS[String(ob)].name))
		var on: bool = live.has(th)
		var cnt := UIKit.chip("%d/4" % Base.theme_count(th, on_now), Base.theme_col(th) if on else UIKit.SOFT)
		rows.add_child(TabKit.mile_row(Base.theme_icon(th), "%s theme" % Base.theme_name(th), "With " + ", ".join(others), on, "", cnt))
	var p_open: bool = Base.pulse_open(data)
	rows.add_child(TabKit.mile_row(UIKit.ic("ic_energy"), "+ %s" % Base.pulse_name(id), String(Base.PULSE_SHORT[id]), own and p_open and Base.pulse_power(data) == id, "Pod 1" if p_open else "Stage %d" % Base.PULSE_FROM))
	if from_lv < 0:
		UIKit.fade_rows(rows)
	# the one thing to do
	if not own:
		if not can:
			foot.add_child(UIKit.locked_chip_row("Stage %d" % int(def.from)))
		else:
			var bb: Button = host._level_up_btn("BUILD", Base.build_cost(id), {})
			bb.disabled = _coins() < Base.build_cost(id) and not DevTools.on
			bb.pressed.connect(func():
				if _build(id):
					_fill_building(r, id, 0))
			Sources.tap_needs(bb, {}, Base.build_cost(id))
			foot.add_child(bb)
	else:
		if lv < Base.MAX_LEVEL:
			var up: Button = host._level_up_btn("LEVEL UP", Base.level_cost(lv), Base.level_parts(lv))   # the hero page's LEVEL UP (phone note 7)
			up.disabled = Base.why_not_level(data, b, id) != ""
			up.pressed.connect(func():
				var was := Base.level(Base.read(_data()), id)
				if _level_up(id, true):
					if Base.level(Base.read(_data()), id) >= Base.EVO_LEVEL:
						UIKit.close_sheet(r.layer)
					else:
						_fill_building(r, id, was))
			Sources.tap_needs(up, Base.level_parts(lv), Base.level_cost(lv))
			foot.add_child(up)
		if not b.slots.has(id):
			var pl := UIKit.teal_button("Place on a pod", 14)
			pl.custom_minimum_size = Vector2(0, 46)
			pl.pressed.connect(func():
				UIKit.close_sheet(r.layer)
				_pod_sheet(id))
			foot.add_child(pl)
	var cb := UIKit.ghost_button("Close", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	foot.add_child(cb)

# WHICH POD for a building picked on the Buildings tab: the four pods with what stands on each
func _pod_sheet(id: String) -> void:
	var b := Base.read(_data())
	var r := _open_sheet()
	UIKit.sheet_head(r.body, {"title": "Which pod?", "pic": Base.pic(id), "pic_px": 72, "pic_col": Base.BUILDINGS[id].col, "sub": String(Base.BUILDINGS[id].name)})
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	r.body.add_child(row)
	var pod_tex: Texture2D = load("res://base/pod_1.png") if ResourceLoader.exists("res://base/pod_1.png") else UIKit.ic("ic_base")
	for i in Base.SLOTS:
		var cur := String(b.slots[i])
		var o := {"h": 112.0, "badge": str(i + 1), "col": Base.BUILDINGS[cur].col if cur != "" else UIKit.CYAN,
			"tex": Base.pic(cur) if cur != "" else pod_tex, "name": String(Base.BUILDINGS[cur].name) if cur != "" else "Empty"}
		if not _open(i):
			o["lock"] = "Stage %d" % int(Base.SLOT_OPENS_AFTER[i])
			o["name"] = "Pod %d" % (i + 1)
		var card := TabKit.pick_card(o)
		card.disabled = not _open(i)
		card.pressed.connect(func():
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, i, id)
			_write(d2, b2)
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			_fly_to_pod(id, i, Vector2.ZERO))
		row.add_child(card)
	var cb := UIKit.ghost_button("Cancel", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	r.foot.add_child(cb)

# ------------------------------------------------------------------ build and level (the rules are Base's)
func _build(id: String) -> bool:
	var data := _data()
	var b := Base.read(data)
	var why := Base.build(data, b, id)
	if why != "":
		host._toast(why)
		return false
	for i in Base.SLOTS:   # a new building goes straight onto the first free open pod
		if not b.slots.has(id) and String(b.slots[i]) == "" and _open(i):
			Base.place(b, i, id)
	_write(data, b)
	Sfx.play("buy")
	Progress.bump("turret_upgrades")
	host._toast("%s built" % String(Base.BUILDINGS[id].name))
	refresh()
	return true

func _level_up(id: String, _in_sheet: bool = false) -> bool:
	var data := _data()
	var b := Base.read(data)
	var why := Base.level_up(data, b, id)
	if why != "":
		host._toast(why)
		return false
	_write(data, b)
	Sfx.play("upgrade")
	Progress.bump("turret_upgrades")
	var lv := Base.level(b, id)
	if lv >= Base.EVO_LEVEL and Base.EVOS.has(id):   # level 10: the building evolves, with the full-screen moment
		evolved(id)
	elif lv == Base.PERK_LEVEL:
		host._milestone_toast(String(Base.PERK_SHORT[id]))
	# an ordinary level: the level and the number on the card answer, no toast
	refresh()
	return true

func evolved(id: String) -> void:
	Moment.show(host, {"title": "EVOLVED", "text": "%s\n%s" % [Base.evo_name(id), String(Base.EVO_SHORT[id])], "tex": Base.pic(id), "col": Base.BUILDINGS[id].col, "chip": String(Base.BUILDINGS[id].name)})

# ------------------------------------------------------------------ capture hooks (gear.gd passes them on)
func dbg(what: String, arg: String = "") -> void:
	match what:
		"sub":
			sub = int(arg)
			refresh(true)
		"pod":
			sub = 0
			slot = int(arg)
			refresh(true)
		"picker":
			sub = 0
			slot = int(arg.get_slice(",", 0))
			refresh(true)
			_picker(slot)
			if arg.contains(","):
				await get_tree().create_timer(0.5).timeout
				_dbg_press_card(arg.get_slice(",", 1))
		"sheet":
			sub = 1
			refresh(true)
			building_sheet(arg if Base.BUILDINGS.has(arg) else "shield_gen")
		"podsheet":
			sub = 1
			refresh(true)
			_pod_sheet(arg if Base.BUILDINGS.has(arg) else "shield_gen")
		"core":   # "slot1,slot2,slot3,slot4" ("-" = empty; the TEST save gets these four, each Lv.3), then the Core tab
			var d2 := _data()
			var b2 := Base.read(d2)
			var ids := arg.split(",")
			for i in mini(ids.size(), Base.SLOTS):
				var bid := String(ids[i]) if String(ids[i]) != "-" else ""
				b2.slots[i] = bid
				if bid != "" and not b2.levels.has(bid):
					b2.levels[bid] = 3
			_write(d2, b2)
			sub = 3
			refresh(true)
		"core_change":   # the Core tab's "Change Pod 1"
			sub = 3
			refresh(true)
			_picker(0)
		"level":
			sub = 0
			slot = int(arg)
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_level_up(String(Base.read(_data()).slots[slot]))
		"place":   # "pod,id": place it and watch it fly
			sub = 0
			slot = int(arg.get_slice(",", 0))
			refresh(true)
			await get_tree().create_timer(0.5).timeout
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, slot, arg.get_slice(",", 1))
			_write(d2, b2)
			_fly_to_pod(arg.get_slice(",", 1), slot, host.get_global_rect().get_center() + Vector2(0, 200))

# press the card in the open sheet whose name starts with `name` (captures only)
func _dbg_press_card(name: String) -> void:
	if not is_instance_valid(_sheet):
		return
	for n in _sheet.find_children("*", "Button", true, false):
		var btn: Button = n
		for l in btn.find_children("*", "Label", true, false):
			if String((l as Label).text).to_lower().begins_with(name.to_lower()):
				btn.pressed.emit()
				return
