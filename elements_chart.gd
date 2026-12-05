class_name ElementsChart
extends RefCounted
# THE ELEMENTS SHEET (2026-11-10; rebuilt 2026-11-30, REVIEW-elements.md). One pop-up that answers in two
# seconds "which hero do I bring to this planet?":
#   1. THIS PLANET, big: the element with a BONUS here (its bugs are weak to it: +20% damage) with the faces of
#      the two heroes who carry it, and the element that is A LITTLE WEAKER here (they resist it: -10%) with its two. Small on purpose: any hero wins anywhere.
#      A hero you do not own is dimmed; when you own neither, a line says so.
#   2. the hero ON DUTY and the verdict in the same words the Weapon page uses (STRONG HERE / WEAK HERE / NO BONUS; one wording, from the HERO's side, 2026-12-02).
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
		return ["STRONG HERE", GREEN]
	if mult < 1.0:
		return ["WEAK HERE", RED]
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

# ONE ELEMENT, SIMPLE (2026-12-03, Rudy on the hero page: the full list "strong on planet 6, strong on Scrap Belt,
# weak on planet 4" was too much). The element, what it is strong and weak against (the enemy kind, no planet
# numbers, no percentages) and, with a stage, how it does there. Opens from the hero page's element chip and the
# Weapon page's Strong here / Weak here pill; "All elements" opens the full guide below.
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
	var rs := planet_resisting(el)
	if ws >= 0:
		v.add_child(_one_line("Strong vs", String(Heroes.FAMILIES[ws].name), GREEN))
	if rs >= 0:
		v.add_child(_one_line("Weak vs", String(Heroes.FAMILIES[rs].name), RED))
	if stage > 0:   # how it does on the stage picked on Home
		var dv: Array = verdict(Heroes.element_mult(el, stage))
		var hr := HBoxContainer.new()
		hr.alignment = BoxContainer.ALIGNMENT_CENTER
		hr.add_theme_constant_override("separation", 7)
		hr.add_child(UIKit.label(String(StageData.AREAS[StageData.area_index(stage)].name) + ":", 12, UIKit.SOFT))
		hr.add_child(UIKit.chip(String(dv[0]), dv[1]))
		v.add_child(hr)
	var all := UIKit.ghost_button("All elements  ›", 13)
	all.custom_minimum_size = Vector2(0, 40)
	all.pressed.connect(func():
		UIKit.close_sheet(layer)
		show(host, stage if stage > 0 else 1, 1))
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	for b in [all, close]:
		(b as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)
	(fr.foot as VBoxContainer).add_child(foot)

# "Strong vs  Scrap machines" on a soft green (red) band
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

# THE EXPLAINER (2026-12-02, Rudy: "I don't really understand what elements we need. There was no introduction
# to elements"; REVIEW-crafting-elements.md). The sheet has two tabs now:
#   This planet   the answer for the stage in view (below, as before)
#   All elements  the six in one list: each element's heroes, the planet it hits harder (x1.2, Heroes.WEAK_MULT)
#                 and the one that resists it (x0.9, RESIST_MULT), its essence (the name the item carries) and where
#                 that essence comes from. The element of the hero on duty is ringed.
# The first time the sheet opens it lands on All elements and the commander walks through it (Hints.tour
# "elements"). It opens from Home's weakness icon, from the hero page (his element badge) and from the Forge.
static func show(host: Control, stage: int, tab: int = 0) -> void:
	# (menu pass 2026-12-02: the house sheet frame, UIKit.sheet_frame, as every pop-up: lit surface, handle,
	# the dim with its own screen copy, a body that scrolls on a short phone; Back closes it through the dim)
	var fr := UIKit.sheet_frame(host)
	var layer: Control = fr.layer
	layer.name = "ElementsSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	var first := Hints.tour_due(Progress.read(), "elements")
	if first:
		tab = 1
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	var tabs_slot := VBoxContainer.new()
	var paint := func(i: int, self_ref: Callable) -> void:
		for c in tabs_slot.get_children():
			tabs_slot.remove_child(c)
			c.queue_free()
		tabs_slot.add_child(UIKit.sub_tabs(["This planet", "All elements"], i, func(k: int): self_ref.call(k, self_ref)))
		for c in content.get_children():
			content.remove_child(c)
			c.queue_free()
		if i == 0:
			if Hints.tour_on(layer) != null:   # the guide is about the All elements list: it ends with it (and plays again next time)
				Hints.tour_on(layer).queue_free()
				layer.remove_meta("tour")
			_fill_planet(content, stage, Progress.read())
		else:
			_fill_all(content, stage, Progress.read())
	v.add_child(tabs_slot)
	v.add_child(content)
	paint.call(tab, paint)
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(close)   # Close pinned at the foot, as on every house sheet
	if first:   # the guide, once the sheet has slid up
		# weak references: a lambda of a static function outlives a sheet closed within 0.45 s ("Lambda capture
		# ... was freed"); the weakrefs come back empty instead
		var wc: WeakRef = weakref(content)
		var wl: WeakRef = weakref(layer)
		layer.get_tree().create_timer(0.45).timeout.connect(func():
			var c := wc.get_ref() as Control
			var l := wl.get_ref() as Control
			if c != null and l != null and c.get_child_count() > 0:
				Hints.tour(l, "elements", _tour_targets(c)))

# the controls the guide points at, found by name in the All elements list
static func _tour_targets(content: Control) -> Dictionary:
	var out := {}
	var list := content.find_child("ElementList", true, false)
	var key := content.find_child("ElementKey", true, false)
	if key != null:   # (step 1 explains the +20% / -10% line: the guide points at it, not the whole six-row list)
		out["list"] = key
	elif list != null:
		out["list"] = list
	var duty := content.find_child("DutyRow", true, false)
	if duty != null:
		out["duty"] = duty
		var ess := duty.find_child("Essence", true, false)
		out["essence"] = ess if ess != null else duty
	return out

# the planet that is weak to `el` (its bugs take more from it) / resists it: its index
static func planet_weak_to(el: String) -> int:
	for p in Heroes.FAMILIES.size():
		if String(Heroes.FAMILIES[p].weak) == el:
			return p
	return -1

static func planet_resisting(el: String) -> int:
	for p in Heroes.FAMILIES.size():
		if String(Heroes.FAMILIES[p].resist) == el:
			return p
	return -1

# a planet's name once reached, else "Planet 3" (no spoilers)
static func _planet_name(p: int, save: Dictionary) -> String:
	if p < 0:
		return "-"
	return String(StageData.AREAS[p].name) if (int(save.get("stage_unlocked", 1)) > p * 10 or DevTools.on) else "Planet %d" % (p + 1)

# All elements: the six, one row each
static func _fill_all(v: VBoxContainer, _stage: int, save: Dictionary) -> void:
	var hs := Heroes.read(save)
	var duty_el := Heroes.element_of(Heroes.selected(hs))
	# (2026-12-03, Rudy: too detailed: no percentages, no planet numbers; each row says the enemy kind instead)
	var head := UIKit.label("Each element is strong vs one enemy kind", 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(head)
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
		# strong vs / weak vs: the enemy kind (one a line: the names are longer than the old planet numbers)
		for pair in [["Strong vs ", planet_weak_to(e), GREEN], ["Weak vs ", planet_resisting(e), RED]]:
			if int(pair[1]) >= 0:
				var ml := UIKit.label(String(pair[0]) + String(Heroes.FAMILIES[int(pair[1])].name), 11, pair[2])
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
		var el_l := UIKit.label("%s  ·  you have %d" % [Materials.name_of(ess), int(Materials.read(save).get(ess, 0))], 11, UIKit.SOFT)
		el_l.clip_text = true
		el_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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

# This planet: what to bring, what to leave at home, the hero on duty, every planet small
static func _fill_planet(v: VBoxContainer, stage: int, save: Dictionary) -> void:
	var here := StageData.area_index(stage)
	var fam: Dictionary = Heroes.family(stage)
	var hs := Heroes.read(save)
	# 1. this planet: what to bring, what to leave at home
	v.add_child(UIKit.popup_title(String(StageData.AREAS[here].name)))
	v.add_child(UIKit.label(String(fam.name), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_side("STRONG HERE", String(fam.weak), GREEN, "More damage", hs))
	v.add_child(_side("WEAK HERE", String(fam.resist), RED, "Less damage", hs))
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
	key.add_child(UIKit.label("strong here", 11, GREEN))
	key.add_child(UIKit.label("·", 11, UIKit.SOFT))
	key.add_child(UIKit.label("weak here", 11, RED))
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
