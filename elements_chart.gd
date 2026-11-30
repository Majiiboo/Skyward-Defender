class_name ElementsChart
extends RefCounted
# THE ELEMENTS SHEET (2026-11-10; rebuilt 2026-11-30, REVIEW-elements.md). One pop-up that answers in two
# seconds "which hero do I bring to this planet?":
#   1. THIS PLANET, big: the element with a BONUS here (its bugs are weak to it: +20% damage) with the faces of
#      the two heroes who carry it, and the element that is A LITTLE WEAKER here (they resist it: -10%) with its two. Small on purpose: any hero wins anywhere.
#      A hero you do not own is dimmed; when you own neither, a line says so.
#   2. the hero ON DUTY and the verdict in the same words the Weapon page uses (ADVANTAGE / RESISTED / NO BONUS).
#   3. every planet, small: its weakness (green) and what it resists (red), the one you are on ringed.
# ElementsChart.show(host, stage). No rule lives here: everything is read from Heroes (FAMILIES, element_mult).

const GREEN := Color(0.44, 0.94, 0.72)
const RED := Color(1.0, 0.45, 0.5)

static func _icon(el: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UIKit.element_icon(el)
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

# a hero's face (his portrait; Rook: head and shoulders of his turn frame, as on the Heroes page)
static func _face_tex(id: String) -> Texture2D:
	var p := Heroes.art_path(id, "portrait.png")
	if ResourceLoader.exists(p):
		return load(p)
	if Heroes.art_id(id) == Heroes.DEFAULT and ResourceLoader.exists("res://pilot_turn/commander_3.png"):
		var tf: Texture2D = load("res://pilot_turn/commander_3.png")
		var at := AtlasTexture.new()
		at.atlas = tf
		var s := tf.get_size()
		at.region = Rect2(s.x * 0.08, 0.0, s.x * 0.84, s.y * 0.6)
		return at
	return UIKit.element_icon(Heroes.element_of(id))

# one hero: his face in a rounded square edged in `edge`, his name under it; dimmed when not owned
static func _hero_cell(id: String, px: float, edge: Color, have: bool) -> Control:
	var cell := VBoxContainer.new()
	cell.add_theme_constant_override("separation", 1)
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(px, px)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.clip_contents = true
	frame.add_theme_stylebox_override("panel", UIKit.box(UIKit.CARD_HI, Color(edge, 0.8 if have else 0.3), 12, 1))
	var t := TextureRect.new()
	t.texture = _face_tex(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.self_modulate = Heroes.tint(id)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(t)
	cell.add_child(frame)
	var nl := UIKit.label(String(Heroes.ROSTER[id].name), 11, UIKit.TEXT if have else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.custom_minimum_size = Vector2(px + 14.0, 0)
	nl.clip_text = true
	cell.add_child(nl)
	if not have:
		frame.modulate = Color(1, 1, 1, 0.38)
	return cell

static func heroes_of(el: String) -> Array:
	var out: Array = []
	for id in Heroes.ORDER:
		if Heroes.element_of(String(id)) == el:
			out.append(String(id))
	return out

# one side of the answer: BRING (green) or LEAVE AT HOME (red): the element, what it does, its heroes
static func _side(head: String, el: String, col: Color, what: String, hs: Dictionary) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(col, 0.1), Color(col, 0.55), 16, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lv.add_theme_constant_override("separation", 1)
	lv.add_child(UIKit.title(head, 11, col))
	var er := HBoxContainer.new()
	er.add_theme_constant_override("separation", 6)
	er.add_child(_icon(el, 26.0))
	er.add_child(UIKit.title(Heroes.element_name(el), 19, UIKit.TEXT))
	lv.add_child(er)
	var any := false
	for id in heroes_of(el):
		if Heroes.owned(hs, id):
			any = true
	lv.add_child(UIKit.label(what if any else "%s  ·  none owned yet" % what, 11, UIKit.SOFT))
	h.add_child(lv)
	for id in heroes_of(el):
		h.add_child(_hero_cell(id, 46.0, col, Heroes.owned(hs, id)))
	return p

# the verdict chip, in the Weapon page's words
static func verdict(mult: float) -> Array:
	if mult > 1.0:
		return ["ADVANTAGE", GREEN]
	if mult < 1.0:
		return ["RESISTED", RED]
	return ["NO BONUS", UIKit.SOFT]

# one small line for another sheet (Home's "This stage"): "Bring [icon] Fire  ·  Rook [NO BONUS]"
static func bring_row(stage: int, save: Dictionary) -> Control:
	var fam: Dictionary = Heroes.family(stage)
	var hs := Heroes.read(save)
	var duty := Heroes.selected(hs)
	var dv: Array = verdict(Heroes.element_mult(Heroes.element_of(duty), stage))
	var r := HBoxContainer.new()
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 6)
	r.add_child(UIKit.label("Bring", 12, UIKit.SOFT))
	r.add_child(_icon(String(fam.weak), 18.0))
	r.add_child(UIKit.label(Heroes.element_name(String(fam.weak)), 13, GREEN))
	r.add_child(UIKit.label("·", 12, UIKit.SOFT))
	r.add_child(_icon(Heroes.element_of(duty), 16.0))
	r.add_child(UIKit.label(String(Heroes.ROSTER[duty].name), 12, UIKit.TEXT))
	r.add_child(UIKit.chip(String(dv[0]), dv[1]))
	return r

static func show(host: Control, stage: int) -> void:
	var save := Progress.read()
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.add_child(layer)
	var dim := Button.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.01, 0.024, 0.055, 0.66)
	for st in ["normal", "hover", "pressed", "focus"]:
		dim.add_theme_stylebox_override(st, ds)
	dim.pressed.connect(func(): UIKit.close_sheet(layer))
	layer.add_child(dim)
	var sheet := PanelContainer.new()
	var ss := UIKit.box(UIKit.CARD, Color(1, 1, 1, 0.06), 28)
	ss.corner_radius_bottom_left = 0
	ss.corner_radius_bottom_right = 0
	ss.content_margin_left = 18
	ss.content_margin_right = 18
	ss.content_margin_top = 14
	ss.content_margin_bottom = 22
	sheet.add_theme_stylebox_override("panel", ss)
	sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var slider := Control.new()
	slider.set_anchors_preset(Control.PRESET_FULL_RECT)
	slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(slider)
	slider.add_child(sheet)
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.2)
	slider.position.y = 700.0
	slider.create_tween().tween_property(slider, "position:y", 0.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	sheet.add_child(v)
	var here := StageData.area_index(stage)
	var fam: Dictionary = Heroes.family(stage)
	var hs := Heroes.read(save)
	# 1. this planet: what to bring, what to leave at home
	v.add_child(UIKit.popup_title(String(StageData.AREAS[here].name)))
	v.add_child(UIKit.label(String(fam.name), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_side("SMALL BONUS", String(fam.weak), GREEN, "Hits %d%% harder here" % roundi((Heroes.WEAK_MULT - 1.0) * 100.0), hs))
	v.add_child(_side("A LITTLE WEAKER", String(fam.resist), RED, "Hits %d%% softer here" % roundi((1.0 - Heroes.RESIST_MULT) * 100.0), hs))
	# 2. the hero on duty
	var duty := Heroes.selected(hs)
	var dv: Array = verdict(Heroes.element_mult(Heroes.element_of(duty), stage))
	var dr := HBoxContainer.new()
	dr.alignment = BoxContainer.ALIGNMENT_CENTER
	dr.add_theme_constant_override("separation", 7)
	dr.add_child(UIKit.label("On duty:", 12, UIKit.SOFT))
	dr.add_child(_icon(Heroes.element_of(duty), 18.0))
	dr.add_child(UIKit.label(String(Heroes.ROSTER[duty].name), 13, UIKit.TEXT))
	dr.add_child(UIKit.chip(String(dv[0]), dv[1]))
	v.add_child(dr)
	# 3. every planet, small: weak to (green), resists (red)
	var key := HBoxContainer.new()
	key.alignment = BoxContainer.ALIGNMENT_CENTER
	key.add_theme_constant_override("separation", 6)
	key.add_child(UIKit.label("All planets  ·", 11, UIKit.SOFT))
	key.add_child(UIKit.label("weak to", 11, GREEN))
	key.add_child(UIKit.label("·", 11, UIKit.SOFT))
	key.add_child(UIKit.label("resists", 11, RED))
	v.add_child(key)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	var su := int(save.get("stage_unlocked", 1))
	for p in Heroes.FAMILIES.size():
		var f: Dictionary = Heroes.FAMILIES[p]
		var reached: bool = su > p * 10 or DevTools.on
		var row := PanelContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rb := UIKit.box(Color(UIKit.CARD_HI, 0.6 if p == here else 0.3), UIKit.CYAN if p == here else Color(1, 1, 1, 0.04), 12, 1)
		rb.content_margin_left = 10
		rb.content_margin_right = 6
		rb.content_margin_top = 4
		rb.content_margin_bottom = 4
		row.add_theme_stylebox_override("panel", rb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		var nl := UIKit.label(String(StageData.AREAS[p].name) if reached else "Planet %d" % (p + 1), 12, UIKit.TEXT if reached else UIKit.SOFT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		h.add_child(nl)
		for pair in [[String(f.weak), GREEN], [String(f.resist), RED]]:
			var chip := PanelContainer.new()
			chip.add_theme_stylebox_override("panel", UIKit.box(Color(pair[1], 0.14), Color(pair[1], 0.7), 10, 1))
			chip.custom_minimum_size = Vector2(30, 26)
			var ic := _icon(String(pair[0]), 18.0)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			chip.add_child(ic)
			if not reached:
				chip.modulate = Color(1, 1, 1, 0.35)
			h.add_child(chip)
		row.add_child(h)
		grid.add_child(row)
	v.add_child(grid)
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 38)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	v.add_child(close)
