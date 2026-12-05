class_name DroneTab
extends VBoxContainer
# THE DRONE TAB of the Heroes page (2026-11-30, Rudy: "just as clean as the hero menu ... easy to pick
# and choose the different drones and what they do"). gear.gd keeps one of these in its Drone box and
# calls refresh(); everything about the tab is here. Four sub-tabs in place of one long scroll:
#   DRONE     the drone itself, large, hovering, with its three parts beside it as squares (Body,
#             Weapon, Support: a tap goes to that part's tab); one card under it: name, rarity, its two
#             numbers, the level bar, ONE gold button (LEVEL UP, or ASCEND at the cap).
#   BODIES    the six bodies as picture cards: element, one icon + number for what is special about it,
#             a tick on the one in use, a padlock + "Pilot Lv.14" or its price on the others.
#   WEAPONS   the five weapon pods, the same way.
#   SUPPORT   the second drone (a job, not a gun), flown while a Hangar stands on the base.
# A tap on any card opens ONE sheet: the picture, one short line, and the drone's numbers with this
# part against the part in use (green up, red down), then USE / UNLOCK.
# No rule, price or number lives here: DroneData has them all. Short words: DroneData.BODY_LINE etc.

var host                      # gear.gd: the save, the wallet, toasts, the cost button, paying
static var sub := 0
var _tabs_slot: VBoxContainer
var _body: VBoxContainer
var _shown := -1
var _stage: Control = null
var _bt: Texture2D            # the body and the weapon the stage draws
var _pt: Texture2D
var _glow := UIKit.CYAN
var _tm := 0.0
var _seen := {}               # what the Drone view last showed (level, body, pod): what differs is what moves
var _sheet: Control = null
const NAMES := ["Drone", "Bodies", "Weapons", "Support"]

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

func _dr() -> Dictionary:
	var d: Dictionary = host.drone
	return d

func _plv() -> int:
	return int(host.pilot_level)

func _coins() -> int:
	return int(host.coins)

func _body_tex(id: String) -> Texture2D:
	return load("res://drone/body_%s.png" % id)

func _pod_tex(id: String) -> Texture2D:
	return load("res://drone/pod_%s.png" % DroneData.pod_art(id))

func _support_tex(id: String) -> Texture2D:
	return load("res://drone/%s.png" % String(DroneData.SUPPORT[id].art))

func _el_col(body: String) -> Color:
	return UIKit.RARITY.get(DroneData.body_element(body), UIKit.CYAN)

func _pod_open(id: String) -> bool:
	return _plv() >= int(DroneData.PODS[id].unlock) or DevTools.on

# what is open now, for the NEW chip ("body:scout", "pod:beam")
func _open_ids() -> Array:
	var out: Array = []
	for id in DroneData.BODIES:
		if DroneData.body_open(_dr(), id, _plv()):
			out.append("body:" + String(id))
	for id in DroneData.PODS:
		if _pod_open(id):
			out.append("pod:" + String(id))
	return out

func _is_new(data: Dictionary, key: String) -> bool:
	return _open_ids().has(key) and not TabKit.seen(data, "drone", _open_ids()).has(key)

# ------------------------------------------------------------------ the tab
func refresh(arrive: bool = false) -> void:
	host._power_label.text = ""
	host._paint_wallet()
	if not DroneData.unlocked(_plv()):
		TabKit.clear(_tabs_slot)
		TabKit.clear(_body)
		_shown = -1
		_locked_view()
		return
	var data := _data()
	if TabKit.mark_seen(data, "drone", ["body:" + String(_dr().body), "pod:" + String(_dr().pod)], _open_ids()):
		host._write_data(data)
	var fresh: bool = arrive or _shown != sub
	_paint_tabs(data)
	if fresh or sub != 0:
		TabKit.clear(_body)
		_stage = null
	if fresh:
		_seen = {}
	_shown = sub
	match sub:
		0: _drone_view(fresh)
		1: _parts_grid(data, "body", fresh)
		2: _parts_grid(data, "pod", fresh)
		_: _support_view(data, fresh)
	if fresh and not arrive:
		UIKit.swap_in(_body, 0, 6.0)

func _paint_tabs(data: Dictionary) -> void:
	var nb := false
	var np := false
	for id in DroneData.BODIES:
		nb = nb or _is_new(data, "body:" + String(id))
	for id in DroneData.PODS:
		np = np or _is_new(data, "pod:" + String(id))
	var dots := [false, nb, np, false]
	var sig := "%d|%s" % [sub, dots]
	if String(_tabs_slot.get_meta("sig", "")) == sig and _tabs_slot.get_child_count() > 0:
		return
	_tabs_slot.set_meta("sig", sig)
	TabKit.clear(_tabs_slot)
	_tabs_slot.add_child(UIKit.sub_tabs(NAMES, sub, func(i: int):
		if i == sub:
			return
		sub = i
		Sfx.play("tap")
		refresh(), dots))

# not yet: the drone as a dark shape, a padlock, the one condition and how far along he is
func _locked_view() -> void:
	var p := UIKit.panel(22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var tr := TabKit.pic(_body_tex("scout"), 150.0, true)
	tr.custom_minimum_size = Vector2(0, 150)
	v.add_child(tr)
	v.add_child(UIKit.title("Drone", 24, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.locked_chip_row("Pilot Lv.%d" % DroneData.UNLOCK_LEVEL))
	v.add_child(UIKit.sheet_bar(float(_plv()), float(DroneData.UNLOCK_LEVEL), "Flies beside you and shoots with you."))
	_body.add_child(p)

# ------------------------------------------------------------------ DRONE
func _drone_view(fresh: bool) -> void:
	var dr := _dr()
	var body_id := String(dr.body)
	var pod_id := String(dr.pod)
	var lvl := int(dr.level)
	var was: Dictionary = _seen
	_seen = {"body": body_id, "pod": pod_id, "level": lvl}
	var new_kit: bool = not was.is_empty() and (String(was.body) != body_id or String(was.pod) != pod_id)
	var new_lvl: bool = not was.is_empty() and not new_kit and int(was.level) != lvl
	_bt = _body_tex(body_id)
	_pt = _pod_tex(pod_id)
	_glow = _el_col(body_id)
	if not is_instance_valid(_stage):
		_build_stage()
	else:
		_stage.queue_redraw()
		for c in _body.get_children():
			if c != _stage:
				_body.remove_child(c)
				c.queue_free()
	_paint_slots()
	if new_kit:
		UIKit.pulse(_stage.get_node("Drone"), 1.05)
	# the card: who it is, its two numbers, its level, one gold button
	var def: Dictionary = DroneData.BODIES[body_id]
	var p := UIKit.panel(22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(UIKit.title(String(def.name), 24, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	var tags := HBoxContainer.new()
	tags.alignment = BoxContainer.ALIGNMENT_CENTER
	tags.add_theme_constant_override("separation", 8)
	tags.add_child(TabKit.pic(UIKit.element_icon(DroneData.body_element(body_id)), 24.0))
	var dstar := DroneData.star(dr)
	tags.add_child(UIKit.chip(Gates.step_name(dstar), Gates.step_color(dstar)))
	v.add_child(tags)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 8)
	var nums := DroneData.numbers(dr, body_id, pod_id, lvl)
	if bool(nums.gun):
		var atk := TabKit.stat_chip(UIKit.ic("st_atk"), "ATK %.1f" % float(nums.dmg), "", 16)
		chips.add_child(atk)
		chips.add_child(TabKit.stat_chip(UIKit.ic("st_rate", "st_atk"), "%.2f s" % float(nums.every), "", 16))
		if new_lvl and not Perf.lite():   # the number counts up from the old level's
			var old_n := DroneData.numbers(dr, body_id, pod_id, int(was.level))
			var lab: Label = atk.find_children("*", "Label", true, false)[0]
			UIKit.count_up(lab, roundi(float(old_n.dmg) * 10.0), roundi(float(nums.dmg) * 10.0), func(n: int): lab.text = "ATK %.1f" % (n / 10.0), 0.4)
	else:
		var jc := DroneData.pod_chip(pod_id)
		chips.add_child(TabKit.stat_chip(UIKit.ic(String(jc[0])), String(jc[1]), "", 16))
	v.add_child(chips)
	# COOLDOWNS FROM LEVELLING: every drone level takes a little off the Core Pulse wait (shown once the pulse is open)
	var cdrow := HBoxContainer.new()
	if Base.pulse_open(_data()):
		cdrow.alignment = BoxContainer.ALIGNMENT_CENTER
		cdrow.add_child(TabKit.stat_chip(UIKit.ic("ic_energy"), Heroes.cd_line(DroneData.pulse_cut(lvl), "Pulse wait"),
			Heroes.cd_line(DroneData.pulse_cut(lvl + 1), "").strip_edges() if lvl < DroneData.level_cap(dr) else "", 14))
		v.add_child(cdrow)
	else:
		cdrow.free()
		cdrow = null
	if new_lvl:
		UIKit.pulse(chips, 1.08)
		if cdrow != null:
			UIKit.pulse(cdrow, 1.06)
	var dcap := DroneData.level_cap(dr)
	v.add_child(TabKit.level_bar(lvl, dcap, int(was.level) if new_lvl else -1))
	if lvl >= DroneData.MAX_LEVEL and dstar >= Gates.MAX_STAR:
		var mx := UIKit.ghost_button("MAX", 14)
		mx.disabled = true
		v.add_child(mx)
	elif lvl >= dcap:
		var why := DroneData.why_not_star(_data(), dr)
		var asc: Button = host._ascend_btn(why, "Lv.%d first" % dcap)
		asc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		asc.custom_minimum_size = Vector2(0, 56)
		asc.pressed.connect(func(): host._on_drone_star())
		v.add_child(asc)
		var need: HBoxContainer = host._need_row(DroneData.star_need(dr))
		v.add_child(need)
		Sources.tap_needs(asc, Dictionary(DroneData.star_need(dr).get("mats", {})), int(DroneData.star_need(dr).get("coins", 0)))
		if why == "":
			UIKit.breathe(asc, 1.02)
	else:
		var cost := DroneData.upgrade_cost(lvl)
		var needs: Dictionary = Materials.drone_need(lvl)   # (its line only since 2026-12-04)
		var up: Button = host._cost_btn("LEVEL UP", cost, needs, "", true, 18)
		up.disabled = _coins() < cost and not DevTools.on
		up.pressed.connect(_level_up)
		Sources.tap_needs(up, needs, cost)
		v.add_child(up)
		if not up.disabled and Parts.has_all(Parts.read(_data()), needs):
			UIKit.breathe(up, 1.02)
	_body.add_child(p)
	if fresh:
		UIKit.fade_rows(_body)
	elif new_kit:
		UIKit.swap_in(p, 0, 6.0)

func _level_up() -> void:
	var dr := _dr()
	var lvl := int(dr.level)
	var cost := DroneData.upgrade_cost(lvl)
	if not (_coins() >= cost or DevTools.on) or lvl >= DroneData.level_cap(dr):
		return
	var paid: bool = await host._pay_upgrade(cost, Materials.drone_need(lvl))
	if not paid:
		return
	dr.level = lvl + 1
	for m in DroneData.MILESTONES:
		if int(dr.level) == int(m[0]):
			host._milestone_toast("Drone Lv.%d: %s" % [m[0], m[1]])
	host._save_drone()
	Sfx.play("upgrade")
	Progress.bump("upgrades")
	refresh()

# the drone, large, on a soft light of its element; its parts as squares at its sides
func _build_stage() -> void:
	_stage = Control.new()
	_stage.custom_minimum_size = Vector2(0, 232)
	_body.add_child(_stage)
	_body.move_child(_stage, 0)
	var dv := Control.new()
	dv.name = "Drone"
	dv.set_anchors_preset(Control.PRESET_FULL_RECT)
	dv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dv.draw.connect(func():
		var mid := dv.size * 0.5
		for i in 14:   # a quiet light under it, in its element's colour (many thin steps: no rings to see)
			dv.draw_circle(mid + Vector2(0, 8), 118.0 - i * 7.5, Color(_glow, 0.012))
		if _bt == null or _pt == null:
			return
		var c := mid + Vector2(0, sin(_tm * 2.0) * 5.0)
		dv.draw_set_transform(c, sin(_tm * 0.8) * 0.16, Vector2.ONE)
		var bw: float = minf(168.0, 176.0 * _bt.get_width() / _bt.get_height())   # tall bodies (the Wisp) fit too
		var bh: float = bw * _bt.get_height() / _bt.get_width()
		var pw := 66.0
		var ph: float = pw * _pt.get_height() / _pt.get_width()
		dv.draw_texture_rect(_pt, Rect2(-pw * 0.5, -bh * 0.35 - ph * 0.5, pw, ph), false)
		dv.draw_texture_rect(_bt, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false)
		dv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE))
	_stage.add_child(dv)
	dv.resized.connect(func(): dv.pivot_offset = dv.size * 0.5)
	if not Perf.lite():   # it hovers; nothing under battery saver
		var tw := dv.create_tween().set_loops()
		tw.tween_method(func(val: float):
			_tm = val
			dv.queue_redraw(), 0.0, TAU * 2.0, 8.0)
	var slots := Control.new()
	slots.name = "Slots"
	slots.set_anchors_preset(Control.PRESET_FULL_RECT)
	slots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(slots)

# the three parts beside the drone: a tap goes to that part's tab
func _paint_slots() -> void:
	var slots: Control = _stage.get_node("Slots")
	TabKit.clear(slots)
	var dr := _dr()
	var sup := String(dr.get("support", ""))
	var sup_open: bool = DroneData.support_open(_data())
	var specs := [
		["Body", _body_tex(String(dr.body)), 1, false, false],
		["Weapon", _pod_tex(String(dr.pod)), 2, true, false],
		["Support", (_support_tex(sup) if sup != "" and sup_open else (UIKit.ic("ui_padlock") if not sup_open else null)), 3, true, not sup_open],
	]
	var y_right := 4.0
	for s in specs:
		var b := _slot_square(String(s[0]), s[1], bool(s[4]))
		var to: int = int(s[2])
		b.pressed.connect(func():
			sub = to
			Sfx.play("tap")
			refresh())
		slots.add_child(b)
		if bool(s[3]):
			b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			b.offset_left = -72.0
			b.offset_right = 0.0
			b.offset_top = y_right
			b.offset_bottom = y_right + 96.0
			y_right += 106.0
		else:
			b.position = Vector2(0.0, 4.0)

func _slot_square(text: String, tex: Texture2D, dim: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(72, 96)
	b.size = Vector2(72, 96)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var sq := PanelContainer.new()
	sq.add_theme_stylebox_override("panel", TabKit.card_style(UIKit.CYAN, false))
	sq.position = Vector2.ZERO
	sq.size = Vector2(72, 72)
	sq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sq)
	if tex != null:
		var tr := TabKit.pic(tex, 30.0 if dim else 56.0, dim)
		tr.position = Vector2(36, 36) - tr.custom_minimum_size * 0.5
		tr.size = tr.custom_minimum_size
		b.add_child(tr)
	else:   # nothing there yet: a plus
		var plus := Control.new()
		plus.position = Vector2(36, 36)
		plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plus.draw.connect(func():
			plus.draw_line(Vector2(-9, 0), Vector2(9, 0), UIKit.SOFT, 3.0, true)
			plus.draw_line(Vector2(0, -9), Vector2(0, 9), UIKit.SOFT, 3.0, true))
		b.add_child(plus)
	var l := UIKit.label(text, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(0, 76)
	l.size = Vector2(72, 18)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	UIKit.press_fx(b)
	return b

# ------------------------------------------------------------------ BODIES and WEAPONS
func _parts_grid(data: Dictionary, kind: String, fresh: bool) -> void:
	var dr := _dr()
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_body.add_child(grid)
	var defs: Dictionary = DroneData.BODIES if kind == "body" else DroneData.PODS
	var next_lv := 0          # the nearest part a pilot level opens: hidden until then, named on the Next card (2026-12-02)
	var next_def: Dictionary = {}
	var next_id := ""
	for id in defs:
		var def: Dictionary = defs[id]
		var is_body: bool = kind == "body"
		var open: bool = (DroneData.body_open(dr, id, _plv()) if is_body else _pod_open(id)) or String(dr[kind]) == String(id)
		var o := {"tex": _body_tex(id) if is_body else _pod_tex(id), "name": String(def.name), "h": 138.0,
			"col": _el_col(id) if is_body else UIKit.CYAN, "on": String(dr[kind]) == String(id), "sel": String(dr[kind]) == String(id)}
		if is_body:
			o["corner"] = UIKit.element_icon(DroneData.body_element(id))
			o["job"] = [UIKit.ic(String(DroneData.BODY_JOB[id][0])), String(DroneData.BODY_JOB[id][1])]
		else:
			var jc := DroneData.pod_chip(id)   # a gun shows the ATK the drone would have with it (the same number as the Drone card)
			var pn := DroneData.numbers(dr, String(dr.body), id, int(dr.level))
			o["job"] = [UIKit.ic(String(jc[0])), ("%.1f" % float(pn.dmg)) if bool(pn.gun) else String(jc[1])]
		if open:
			o["new"] = _is_new(data, kind + ":" + String(id))
		elif is_body and DroneData.is_bought(id):
			o["dim"] = true
			if DroneData.premium(id):
				o["price"] = UIKit.price(UIKit.ic("ic_crystal", "ui_crystal"), DroneData.crystal_price(id), int(data.get("crystals", 0)) >= DroneData.crystal_price(id), 13)
			else:
				var cc := int(Dictionary(def.cost).get("coins", 0))
				o["price"] = UIKit.price(UIKit.ic("ic_coin", "ui_coin"), cc, _coins() >= cc, 13)
		else:
			if next_lv == 0 or int(def.unlock) < next_lv:
				next_lv = int(def.unlock)
				next_def = def
				next_id = String(id)
			continue   # not open yet: not shown (Rudy 2026-12-02)
		var card := TabKit.pick_card(o)
		var pick := String(id)
		card.pressed.connect(func(): _part_sheet(kind, pick))
		grid.add_child(card)
	if next_lv > 0:
		var nc := UIKit.next_card({"name": String(next_def.name), "when": "pilot Lv.%d" % next_lv, "pic": _body_tex(next_id) if kind == "body" else _pod_tex(next_id)})
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_body.add_child(nc)
	if fresh:
		UIKit.fade_rows(grid)

func _open_sheet() -> Dictionary:
	if is_instance_valid(_sheet):
		_sheet.queue_free()
	var r := UIKit.sheet_frame(host)
	_sheet = r.layer
	_sheet.z_index = 30
	return r

# ONE PART: what it is in a line, and the drone with it against the drone as it flies now
func _part_sheet(kind: String, id: String) -> void:
	var data := _data()
	var dr := _dr()
	var is_body: bool = kind == "body"
	if TabKit.mark_seen(data, "drone", [kind + ":" + id], _open_ids()):
		host._write_data(data)
		_paint_tabs(data)
	var def: Dictionary = (DroneData.BODIES if is_body else DroneData.PODS)[id]
	var open: bool = DroneData.body_open(dr, id, _plv()) if is_body else _pod_open(id)
	var in_use: bool = String(dr[kind]) == id
	var r := _open_sheet()
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	UIKit.sheet_head(body, {"kicker": "Body" if is_body else "Weapon", "title": String(def.name), "pic": _body_tex(id) if is_body else _pod_tex(id), "pic_px": 104,
		"pic_col": _el_col(id) if is_body else UIKit.CYAN, "sub": String((DroneData.BODY_LINE if is_body else DroneData.POD_LINE)[id])})
	var lvl := int(dr.level)
	var now := DroneData.numbers(dr, String(dr.body), String(dr.pod), lvl)
	var then := DroneData.numbers(dr, id if is_body else String(dr.body), String(dr.pod) if is_body else id, lvl)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	body.add_child(rows)
	var side := func(a: float, c: float, more_is_better: bool) -> int:
		if absf(a - c) < 0.005:
			return 0
		return 1 if (c > a) == more_is_better else -1
	if in_use:   # nothing to compare: its numbers as they are
		if bool(now.gun):
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_atk"), "Damage", "", "%.1f" % float(now.dmg), 0))
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_rate", "st_atk"), "Shot every", "", "%.2f s" % float(now.every), 0))
		if is_body:
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_aim"), "Range", "", "%d" % roundi(float(now.range)), 0))
	else:
		if bool(now.gun) or bool(then.gun):
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_atk"), "Damage", ("%.1f" % float(now.dmg)) if bool(now.gun) else "none", ("%.1f" % float(then.dmg)) if bool(then.gun) else "none",
				side.call(float(now.dmg) if bool(now.gun) else 0.0, float(then.dmg) if bool(then.gun) else 0.0, true)))
		if bool(now.gun) and bool(then.gun):
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_rate", "st_atk"), "Shot every", "%.2f s" % float(now.every), "%.2f s" % float(then.every), side.call(float(now.every), float(then.every), false)))
		if is_body:
			rows.add_child(TabKit.cmp_row(UIKit.ic("st_aim"), "Range", "%d" % roundi(float(now.range)), "%d" % roundi(float(then.range)), side.call(float(now.range), float(then.range), true)))
	# what is its own: one icon + number
	var job: Array = DroneData.BODY_JOB[id] if is_body else DroneData.pod_chip(id)
	var special := {"scout": "Fire rate", "striker": "Damage", "warden": "Blocks a shot every", "spark": "Enemies each hit jumps to", "wisp": "Enemies a bolt passes through", "bat": "Crit rate"}
	var jname: String = String(special.get(id, "")) if is_body else {"repair": "Base shield mended", "magnet": "Pickup reach", "attack": ""}[DroneData.pod_job(id)]
	if jname != "" and (is_body and not ["scout", "striker"].has(id) or not is_body):
		rows.add_child(TabKit.cmp_row(UIKit.ic(String(job[0])), jname, "", String(job[1]), 0 if in_use else 1))
	if not is_body and def.has("splash"):
		rows.add_child(TabKit.cmp_row(UIKit.ic("st_aim"), "Blast", "", "%d" % roundi(float(def.splash)), 0 if in_use else 1))
	UIKit.fade_rows(rows)
	if in_use:
		var u := UIKit.ghost_button("In use", 14)
		u.custom_minimum_size = Vector2(0, 48)
		u.disabled = true
		foot.add_child(u)
	elif open:
		var use := UIKit.gold_button("USE", 17)
		use.custom_minimum_size = Vector2(0, 54)
		use.pressed.connect(func():
			_dr()[kind] = id
			host._save_drone()
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			sub = 0
			refresh())
		foot.add_child(use)
	elif is_body and DroneData.is_bought(id):
		var c: Dictionary = def.cost
		var ub: Button
		if DroneData.premium(id):
			ub = UIKit.gold_button("UNLOCK", 17)
		else:
			ub = host._cost_btn("UNLOCK", int(c.get("coins", 0)), DroneData.parts_needed(id), "", true, 17)
		ub.custom_minimum_size = Vector2(0, 62)
		ub.pressed.connect(func():
			UIKit.close_sheet(r.layer)
			_unlock(id))
		foot.add_child(ub)
		if DroneData.crystal_price(id) > 0:
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			row.add_child(UIKit.label("or", 12, UIKit.SOFT))
			row.add_child(UIKit.price(UIKit.ic("ic_crystal", "ui_crystal"), DroneData.crystal_price(id), int(data.get("crystals", 0)) >= DroneData.crystal_price(id), 13))
			var mh := Fair.hint(DroneData.crystal_price(id), 11)   # its real-money price while crystals are sold (fair.gd)
			if mh != null:
				row.add_child(mh)
			foot.add_child(row)
	else:
		foot.add_child(UIKit.locked_chip_row("Pilot Lv.%d" % int(def.unlock)))
	var cb := UIKit.ghost_button("Close", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	foot.add_child(cb)

# buy a body: coins + parts, or (asked first) its crystal price when short. The rules are DroneData's.
func _unlock(body: String) -> void:
	var def: Dictionary = DroneData.BODIES[body]
	var data := _data()
	var dr := DroneData.read(data)
	var why := DroneData.unlock(data, dr, body, false)
	if why != "":
		var price := DroneData.crystal_price(body)
		if price <= 0:
			host._toast(why)
			return
		var have := int(data.get("crystals", 0))
		var ok: bool = await host._confirm("Unlock %s?" % String(def.name), "%s\nUse %d crystals%s instead?" % [why, price, Fair.suffix(price)], "Use %d crystals" % price, have >= price, _body_tex(body))
		if not ok:
			return
		data = _data()
		dr = DroneData.read(data)
		why = DroneData.unlock(data, dr, body, true)
		if why != "":
			host._toast(why)
			return
	dr.body = body
	host.drone = dr
	data["drone"] = dr
	host._write_data(data)
	host.coins = int(data.get("coins", 0))
	Sfx.play("buy")
	Progress.bump("upgrades")
	host._toast("%s joins the hangar" % String(def.name))
	sub = 0
	refresh()

# ------------------------------------------------------------------ SUPPORT
func _support_view(data: Dictionary, fresh: bool) -> void:
	var dr := _dr()
	var open: bool = DroneData.support_open(data)
	var hl := DroneData.hangar_level(data)
	var cur := String(dr.get("support", ""))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	_body.add_child(grid)
	for sid in DroneData.SUPPORT_ORDER:
		var id := String(sid)
		var def: Dictionary = DroneData.SUPPORT[id]
		var jc := DroneData.support_chip(id, hl)
		var o := {"tex": _support_tex(id), "name": String(def.name), "h": 138.0, "col": def.col, "on": open and cur == id, "sel": open and cur == id,
			"job": [UIKit.ic(String(jc[0])), String(jc[1])]}
		if not open:
			o["lock"] = "Hangar"
		var card := TabKit.pick_card(o)
		card.pressed.connect(func(): _support_sheet(id))
		grid.add_child(card)
	var l := UIKit.label("A second drone with its own job." if open else "Field a Hangar on your base to fly one.", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(l)
	if fresh:
		UIKit.fade_rows(grid)

func _support_sheet(id: String) -> void:
	var data := _data()
	var def: Dictionary = DroneData.SUPPORT[id]
	var open: bool = DroneData.support_open(data)
	var hl := DroneData.hangar_level(data)
	var cur := String(_dr().get("support", ""))
	var r := _open_sheet()
	UIKit.sheet_head(r.body, {"kicker": "Support drone", "title": String(def.name), "pic": _support_tex(id), "pic_px": 104, "pic_col": def.col, "sub": String(DroneData.SUPPORT_LINE[id])})
	var jc := DroneData.support_chip(id, hl)
	var what := {"shield": "Blocks a hit every", "collector": "Pickup reach", "medic": "Hero health"}
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	r.body.add_child(rows)
	var nxt := DroneData.support_chip(id, hl + 1)
	rows.add_child(TabKit.cmp_row(UIKit.ic(String(jc[0])), String(what[id]), "", String(jc[1]), 0))
	if hl < Base.MAX_LEVEL:
		rows.add_child(TabKit.cmp_row(Base.pic("hangar"), "Hangar Lv.%d" % (hl + 1), String(jc[1]), String(nxt[1]), 1))
	if not open:
		r.foot.add_child(UIKit.locked_chip_row("Hangar on your base"))
	elif cur == id:
		var home := UIKit.teal_button("Send home", 14)
		home.custom_minimum_size = Vector2(0, 48)
		home.pressed.connect(func(): _set_support("", r.layer))
		r.foot.add_child(home)
	else:
		var go := UIKit.gold_button("FLY WITH ME", 17)
		go.custom_minimum_size = Vector2(0, 54)
		go.pressed.connect(func(): _set_support(id, r.layer))
		r.foot.add_child(go)
	var cb := UIKit.ghost_button("Close", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	r.foot.add_child(cb)

func _set_support(id: String, layer: Control) -> void:
	_dr()["support"] = id
	host._save_drone()
	Sfx.play("tap")
	UIKit.close_sheet(layer)
	refresh()

# ------------------------------------------------------------------ capture hooks (gear.gd passes them on)
func dbg(what: String, arg: String = "") -> void:
	match what:
		"sub":
			sub = int(arg)
			refresh(true)
		"part":   # "body,wisp" / "pod,repair"
			sub = 1 if arg.get_slice(",", 0) == "body" else 2
			refresh(true)
			_part_sheet(arg.get_slice(",", 0), arg.get_slice(",", 1))
		"support":
			sub = 3
			refresh(true)
			_support_sheet(arg if DroneData.SUPPORT.has(arg) else "medic")
		"level":
			sub = 0
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_dr().level = int(_dr().level) + 1
			refresh()
		"body":
			sub = 0
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_dr().body = arg
			refresh()
