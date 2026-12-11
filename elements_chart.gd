class_name ElementsChart
extends RefCounted
# THE ELEMENTS SHEET (2026-11-10; rebuilt 2026-11-30, REVIEW-elements.md; made SIMPLE 2026-12-07, Rudy's phone notes
# 4 and 5, SETTLED-2026-12-07.md, REVIEW-elements.md "7 Dec"). One pop-up from Home's element pill that answers in two
# seconds "which hero do I bring to this planet?":
#   1. the planet (its painted horizon and name),
#   2. ONE green STRONG HERE box: the element with a bonus here (its bugs are weak to it, Heroes.WEAK_MULT) and the
#      faces of the heroes who carry it (a hero you do not own is dimmed),
#   3. the hero ON DUTY and the verdict in the Weapon page's words (STRONG HERE / NO BONUS).
# No "weak here" any more: an element is a bonus or standard, never a tax (Heroes.RESIST_MULT 1.0). The full table
# (every planet, every element, the essences, the first-time guide) lives in the FIELD GUIDE (field_guide.gd), in
# Home's menu; the foot of this sheet and the hero page's element sheet open it.
# ElementsChart.show(host, stage). No rule lives here: everything is read from Heroes (FAMILIES, element_mult).

const GREEN := UIKit.T_UPGRADE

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
	var hname := String(Heroes.ROSTER[id].name)
	var nl := UIKit.label(hname, 11 if hname.length() <= 8 else 10, UIKit.TEXT if have else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)   # (a long name, "Cpt. Frost", lost its first and last letters under the small faces)
	nl.custom_minimum_size = Vector2(px + 18.0, 0)
	nl.clip_text = true
	cell.add_child(nl)
	if not have:
		frame.modulate = Color(1, 1, 1, 0.38)
	return cell

static func heroes_of(el: String) -> Array:
	var out: Array = []
	for id in Heroes.list():
		if Heroes.element_of(String(id)) == el:
			out.append(String(id))
	return out

# the green answer: STRONG HERE, the element, its heroes (no damage line under it: the head already says it, Rudy 2026-12-07)
static func _side(head: String, el: String, col: Color, hs: Dictionary) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "StrongBox"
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
	if not any:
		lv.add_child(UIKit.label("None owned yet", 11, UIKit.SOFT))
	h.add_child(lv)
	for id in heroes_of(el):
		h.add_child(_hero_cell(id, 46.0, col, Heroes.owned(hs, id)))
	return p

# the verdict chip, in the Weapon page's words (a bonus or nothing: no element is resisted since 2026-12-07)
static func verdict(mult: float) -> Array:
	if mult > 1.0:
		return ["STRONG HERE", GREEN]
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

# ONE ELEMENT, SIMPLE (2026-12-03, Rudy on the hero page: the full list was too much). The element, the enemy kind
# it is strong against (no planet numbers, no percentages) and, with a stage, how it does there. Opens from the
# hero page's element chip and the Weapon page's Strong here pill; "All elements" opens the Field Guide.
static func show_one(host: Control, el: String, stage: int = 0) -> void:
	var ecol := Heroes.element_color(el)
	var fr := UIKit.sheet_frame(host, Callable(), ecol, {"name": "ElementSheet"})
	var layer: Control = fr.layer
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 10)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 10)
	top.add_child(_icon(el, 44.0))
	top.add_child(UIKit.title(Heroes.element_name(el), 26, UIKit.TEXT))
	v.add_child(top)
	var ws := planet_weak_to(el)
	if ws >= 0:
		v.add_child(_one_line("Strong vs", String(Heroes.FAMILIES[ws].name), GREEN))
	if stage > 0:   # how it does on the stage picked on Home
		var dv: Array = verdict(Heroes.element_mult(el, stage))
		var hr := HBoxContainer.new()
		hr.alignment = BoxContainer.ALIGNMENT_CENTER
		hr.add_theme_constant_override("separation", 7)
		hr.add_child(UIKit.label(String(StageData.AREAS[StageData.area_index(stage)].name) + ":", 12, UIKit.SOFT))
		hr.add_child(UIKit.chip(String(dv[0]), dv[1]))
		v.add_child(hr)
	var all := UIKit.ghost_button("All elements  ›", 13)
	all.name = "AllElements"
	all.custom_minimum_size = Vector2(0, 40)
	all.pressed.connect(func():
		UIKit.close_sheet(layer)
		FieldGuide.show(host, FieldGuide.TAB_ELEMENTS))
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	for b in [all, close]:
		(b as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)
	(fr.foot as VBoxContainer).add_child(foot)

# "Strong vs  Scrap machines" on a soft green band
static func _one_line(head: String, what: String, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(col, 0.1), Color(col, 0.5), 14, 1)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	h.add_child(UIKit.label(head, 14, col))
	h.add_child(UIKit.title(what, 16, UIKit.TEXT))
	p.add_child(h)
	return p

# a small tappable pill: the element's icon and a word ("Strong here"), edged in `col`; a 44 px finger area
static func pill_button(el: String, text: String, col: Color) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	var eh := UIKit.iconed(UIKit.element_icon(el), text, 12, UIKit.TEXT, 18.0)
	eh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in eh.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	eh.set_anchors_preset(Control.PRESET_FULL_RECT)
	eh.alignment = BoxContainer.ALIGNMENT_CENTER
	eh.offset_top = 7.0
	eh.offset_bottom = -7.0
	b.add_child(eh)
	b.custom_minimum_size = Vector2(eh.get_combined_minimum_size().x + 20.0, 30)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := UIKit.pill(Color(col, 0.16), 15, Vector2(8, 2))
	sb.border_color = Color(col, 0.7)
	sb.set_border_width_all(1)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.tap_tall(b, 44.0, 30.0)
	UIKit.press_fx(b)
	return b

# THE SIMPLE PLANET SHEET (Home's element pill; 2026-12-07, Rudy: "All planets ... is too much information"). One
# screen, no tabs: the planet's horizon (Luna's painting, cropped) with its name, the STRONG HERE box, the hero on
# duty. Its foot opens the Field Guide (the full table) and closes. tab = 1 (the old "All elements" tab: the Forge's
# Elements button, capture hooks) opens the Field Guide on its Elements tab instead.
static func show(host: Control, stage: int, tab: int = 0) -> void:
	if tab == 1:
		FieldGuide.show(host, FieldGuide.TAB_ELEMENTS)
		return
	var here := StageData.area_index(stage)
	var fam: Dictionary = Heroes.family(stage)
	var hs := Heroes.read(Progress.read())
	var fr := UIKit.sheet_frame(host, Callable(), GREEN, {"name": "ElementsSheet"})
	var layer: Control = fr.layer
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 10)
	# the planet: its painted horizon under the name
	v.add_child(FieldGuide.planet_banner(here))
	# the green answer
	v.add_child(_side("STRONG HERE", String(fam.weak), GREEN, hs))
	# the hero on duty
	var duty := Heroes.selected(hs)
	var dv: Array = verdict(Heroes.element_mult(Heroes.element_of(duty), stage))
	var dr := HBoxContainer.new()
	dr.name = "OnDuty"
	dr.alignment = BoxContainer.ALIGNMENT_CENTER
	dr.add_theme_constant_override("separation", 7)
	dr.add_child(UIKit.label("On duty:", 12, UIKit.SOFT))
	dr.add_child(_icon(Heroes.element_of(duty), 18.0))
	dr.add_child(UIKit.label(String(Heroes.ROSTER[duty].name), 13, UIKit.TEXT))
	dr.add_child(UIKit.chip(String(dv[0]), dv[1]))
	v.add_child(dr)
	var guide := UIKit.ghost_button("Field Guide  ›", 13)
	guide.name = "FieldGuideButton"
	guide.custom_minimum_size = Vector2(0, 40)
	guide.pressed.connect(func():
		UIKit.close_sheet(layer)
		FieldGuide.show(host))
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	for b in [guide, close]:
		(b as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)
	(fr.foot as VBoxContainer).add_child(foot)   # pinned at the foot, as on every house sheet

# the controls the first-time guide points at, found by name in the Field Guide's Elements list
static func _tour_targets(content: Control) -> Dictionary:
	var out := {}
	var list := content.find_child("ElementList", true, false)
	var key := content.find_child("ElementKey", true, false)
	if key != null:
		out["list"] = key
	elif list != null:
		out["list"] = list
	var duty := content.find_child("DutyRow", true, false)
	if duty != null:
		out["duty"] = duty
		var ess := duty.find_child("Essence", true, false)
		out["essence"] = ess if ess != null else duty
	return out

# the planet that is weak to `el` (its bugs take more from it): its index
static func planet_weak_to(el: String) -> int:
	for p in Heroes.FAMILIES.size():
		if String(Heroes.FAMILIES[p].weak) == el:
			return p
	return -1

# a planet's name once reached, else "Planet 3" (no spoilers)
static func _planet_name(p: int, save: Dictionary) -> String:
	if p < 0:
		return "-"
	return String(StageData.AREAS[p].name) if reached(p, save) else "Planet %d" % (p + 1)

static func reached(p: int, save: Dictionary) -> bool:
	return int(save.get("stage_unlocked", 1)) > p * 10 or DevTools.on

# All elements (the Field Guide's Elements tab): the six, one row each: the element, the enemy kind it is strong
# against, its essence (a tap: where it drops), its heroes
static func _fill_all(v: VBoxContainer, _stage: int, save: Dictionary) -> void:
	var hs := Heroes.read(save)
	var duty_el := Heroes.element_of(Heroes.selected(hs))
	var list := VBoxContainer.new()
	list.name = "ElementList"
	list.add_theme_constant_override("separation", 6)
	v.add_child(list)
	for el in Heroes.ELEMENTS:
		var e := String(el)
		var mine := e == duty_el
		var row := PanelContainer.new()
		row.name = "DutyRow" if mine else "Row_" + e
		var rb := UIKit.box(Color(Heroes.element_color(e), 0.08), UIKit.CYAN if mine else Color(1, 1, 1, 0.06), 14, 2 if mine else 1)
		rb.content_margin_left = 10
		rb.content_margin_right = 8
		rb.content_margin_top = 6
		rb.content_margin_bottom = 6
		row.add_theme_stylebox_override("panel", rb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row.add_child(h)
		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.add_theme_constant_override("separation", 2)
		h.add_child(lv)
		# the element, and (for the hero on duty) a YOUR HERO tag
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		top.add_child(_icon(e, 24.0))
		top.add_child(UIKit.title(Heroes.element_name(e), 17, UIKit.TEXT))
		if mine:
			top.add_child(UIKit.chip("YOUR HERO", UIKit.CYAN))
		lv.add_child(top)
		# strong vs: the enemy kind
		var wp := planet_weak_to(e)
		if wp >= 0:
			var ml := UIKit.label("Strong vs " + String(Heroes.FAMILIES[wp].name), 11, GREEN)
			ml.clip_text = true
			lv.add_child(ml)
		# its essence and where it comes from
		var ess := Materials.essence_of(e)
		var er := HBoxContainer.new()
		er.name = "Essence"
		er.add_theme_constant_override("separation", 5)
		var ei := TextureRect.new()
		ei.texture = Materials.icon(ess)
		ei.custom_minimum_size = Vector2(18, 18)
		ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ei.mouse_filter = Control.MOUSE_FILTER_IGNORE
		er.add_child(ei)
		# (w1_store, audit finding 8: "Electric Essence · you have 0" was cut to "you l" by the hero faces on the rows
		# with four heroes. The essence's own picture and how many he holds always fit; its name is on the sheet a tap opens.)
		var el_l := UIKit.title(str(int(Materials.read(save).get(ess, 0))), 13, UIKit.T_TEXT2)
		el_l.name = "Have"
		el_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		el_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		er.add_child(el_l)
		er.mouse_filter = Control.MOUSE_FILTER_PASS
		Sources.tap(er, ess)   # a tap: every place it drops (sources.gd)
		lv.add_child(er)
		# his heroes, small
		for id in heroes_of(e):
			h.add_child(_hero_cell(id, 40.0, Heroes.element_color(e), Heroes.owned(hs, id)))
		list.add_child(row)
	var tip := UIKit.label("Tap an essence: every place it drops.", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(tip)
