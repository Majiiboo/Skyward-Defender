class_name FieldGuide
extends RefCounted
# THE FIELD GUIDE (2026-12-07, Rudy's phone notes 4-5: "a simple version here, and a fuller information page under
# the hamburger menu for people who want to read"; SETTLED-2026-12-07.md, REVIEW-elements.md "7 Dec"). One sheet, two
# sub-tabs, pictures over words:
#   Planets   one row per planet: Luna's painted horizon, its name (or "Planet 3" until reached: no spoilers), its
#             stages, three of its enemies' faces, and the element that is STRONG there (green chip). The planet
#             you are on is ringed.
#   Elements  the six elements: the enemy kind each is strong against, its essence (a tap: where it drops) and its
#             heroes (ElementsChart._fill_all). The first-time commander guide ("elements" tour) plays here.
# Opens from Home's menu (hub.gd _menu_popup), the foot of Home's simple element sheet, the hero page's
# "All elements" button and the Forge's Elements button (ElementsChart.show(host, stage, 1)).
# No rule lives here: everything is read from Heroes (FAMILIES), StageData and Codex.

const TAB_PLANETS := 0
const TAB_ELEMENTS := 1
const STAGES_PER_PLANET := 10

static func show(host: Control, tab: int = TAB_PLANETS) -> void:
	var fr := UIKit.sheet_frame(host, Callable(), UIKit.SURF_NONE, {"name": "FieldGuide"})
	var layer: Control = fr.layer
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	v.add_child(UIKit.popup_title("Field Guide"))
	var first := Hints.tour_due(Progress.read(), "elements")
	if first:
		tab = TAB_ELEMENTS
	var content := VBoxContainer.new()
	content.name = "GuideContent"
	content.add_theme_constant_override("separation", 6)
	var tabs_slot := VBoxContainer.new()
	var paint := func(i: int, self_ref: Callable) -> void:
		for c in tabs_slot.get_children():
			tabs_slot.remove_child(c)
			c.queue_free()
		tabs_slot.add_child(UIKit.sub_tabs(["Planets", "Elements"], i, func(k: int): self_ref.call(k, self_ref)))
		for c in content.get_children():
			content.remove_child(c)
			c.queue_free()
		var sv := Progress.read()
		if i == TAB_PLANETS:
			if Hints.tour_on(layer) != null:   # the guide is about the Elements list: it ends with it (and plays again next time)
				Hints.tour_on(layer).queue_free()
				layer.remove_meta("tour")
			_fill_planets(content, sv)
		else:
			ElementsChart._fill_all(content, int(sv.get("selected_stage", sv.get("stage_unlocked", 1))), sv)
	v.add_child(tabs_slot)
	v.add_child(content)
	paint.call(tab, paint)
	var close := UIKit.ghost_button("Close", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(close)
	if first:   # the guide, once the sheet has slid up
		# weak references: a lambda of a static function outlives a sheet closed within 0.45 s
		var wc: WeakRef = weakref(content)
		var wl: WeakRef = weakref(layer)
		layer.get_tree().create_timer(0.45).timeout.connect(func():
			var c := wc.get_ref() as Control
			var l := wl.get_ref() as Control
			if c != null and l != null and c.find_child("ElementList", true, false) != null:   # (not when Planets was tapped first: the guide points at the Elements list)
				Hints.tour(l, "elements", ElementsChart._tour_targets(c)))

# the planet key of area p ("hive", "scrap" ...: skies/<key>_planet.webp)
static func planet_key(p: int) -> String:
	return Backdrop.planet_of(String(StageData.sector(p * STAGES_PER_PLANET + 1).get("bg", "hive_a")))

# a crop of Luna's planet painting (800 x 500, the horizon across its middle, the sky above keyed away); null when
# the picture is missing
static func planet_tex(p: int, region: Rect2) -> Texture2D:
	var path := "res://skies/%s_planet.webp" % planet_key(p)
	if not ResourceLoader.exists(path):
		return null
	var at := AtlasTexture.new()
	at.atlas = load(path)
	at.region = region
	return at

# a picture in a rounded frame that clips it (the frame's dark fill shows through the painting's keyed sky)
static func _framed(tex: Texture2D, sz: Vector2, edge: Color, dark: bool) -> PanelContainer:
	var f := PanelContainer.new()
	f.custom_minimum_size = sz
	f.clip_contents = true
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_theme_stylebox_override("panel", UIKit.box(Color(0.03, 0.05, 0.1), edge, 12, 1))
	if tex != null:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if dark:   # not reached yet: a dark shape only
			t.self_modulate = Color(0.16, 0.18, 0.24)
		f.add_child(t)
	return f

# a wide band: the planet's horizon with its name over the sky (Home's simple element sheet)
static func planet_banner(p: int) -> Control:
	var b := _framed(planet_tex(p, Rect2(40, 110, 720, 240)), Vector2(0, 92), Color(1, 1, 1, 0.08), false)
	b.name = "PlanetBanner"
	var mc := MarginContainer.new()
	mc.add_theme_constant_override("margin_top", 8)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nl := UIKit.title(String(StageData.AREAS[p].name), 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	nl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	nl.add_theme_constant_override("outline_size", 6)
	mc.add_child(nl)
	b.add_child(mc)
	return b

# three of a planet's own bugs: two of its ranks and its boss (StageData.FAMILY_ROLES / FAMILY_BOSS)
static func enemy_ids(p: int) -> Array:
	var out: Array = []
	for id in [StageData.family_unit(p, "scout"), StageData.family_unit(p, "spitter"), StageData.family_boss(p, false)]:
		if StageData.ENEMIES.has(String(id)) and not out.has(String(id)):
			out.append(String(id))
	return out

# Planets: one row a planet
static func _fill_planets(v: VBoxContainer, save: Dictionary) -> void:
	var here := StageData.area_index(int(save.get("selected_stage", save.get("stage_unlocked", 1))))
	var list := VBoxContainer.new()
	list.name = "PlanetList"
	list.add_theme_constant_override("separation", 6)
	v.add_child(list)
	for p in Heroes.FAMILIES.size():
		var seen := ElementsChart.reached(p, save)
		var weak := String(Heroes.FAMILIES[p].weak)
		var row := PanelContainer.new()
		row.name = "Planet_%d" % p
		var rb := UIKit.box(Color(UIKit.CARD_HI, 0.55 if p == here else 0.32), UIKit.CYAN if p == here else Color(1, 1, 1, 0.06), 14, 2 if p == here else 1)
		rb.content_margin_left = 6
		rb.content_margin_right = 8
		rb.content_margin_top = 6
		rb.content_margin_bottom = 6
		row.add_theme_stylebox_override("panel", rb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		# the planet
		h.add_child(_framed(planet_tex(p, Rect2(210, 80, 380, 380)), Vector2(64, 64), Color(1, 1, 1, 0.1), not seen))
		# its name, its stages, its bugs
		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lv.add_theme_constant_override("separation", 2)
		var nl := UIKit.title(ElementsChart._planet_name(p, save), 16, UIKit.TEXT if seen else UIKit.SOFT)
		nl.clip_text = true
		lv.add_child(nl)
		lv.add_child(UIKit.label("Stages %d-%d" % [p * STAGES_PER_PLANET + 1, (p + 1) * STAGES_PER_PLANET], 11, UIKit.SOFT))
		var faces := HBoxContainer.new()
		faces.name = "Faces"
		faces.add_theme_constant_override("separation", 4)
		for id in enemy_ids(p):
			var ft := TextureRect.new()
			ft.texture = Codex.enemy_tex(String(id))
			ft.custom_minimum_size = Vector2(26, 26)
			ft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ft.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ft.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not seen:   # a silhouette until you get there
				ft.self_modulate = Color(0.05, 0.06, 0.1, 0.9)
			faces.add_child(ft)
		lv.add_child(faces)
		h.add_child(lv)
		# the element strong here: a green chip, its name under it
		var sv := VBoxContainer.new()
		sv.name = "Strong"
		sv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sv.add_theme_constant_override("separation", 2)
		var chip := PanelContainer.new()
		chip.custom_minimum_size = Vector2(44, 40)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		chip.add_theme_stylebox_override("panel", UIKit.box(Color(ElementsChart.GREEN, 0.14), Color(ElementsChart.GREEN, 0.7), 12, 1))
		var ic := TextureRect.new()
		ic.texture = UIKit.element_icon(weak)
		ic.custom_minimum_size = Vector2(26, 26)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(ic)
		sv.add_child(chip)
		var en := UIKit.label(Heroes.element_name(weak), 11, ElementsChart.GREEN, HORIZONTAL_ALIGNMENT_CENTER)
		en.custom_minimum_size = Vector2(58, 0)
		sv.add_child(en)
		if not seen:
			sv.modulate = Color(1, 1, 1, 0.4)
		h.add_child(sv)
		list.add_child(row)
	var key := HBoxContainer.new()
	key.alignment = BoxContainer.ALIGNMENT_CENTER
	key.add_theme_constant_override("separation", 5)
	# (review 2026-12-07: the empty green square before this line read as a checkbox; the words carry the green now)
	key.add_child(UIKit.label("Strong here:", 11, ElementsChart.GREEN))
	key.add_child(UIKit.label("a small bonus. Any levelled hero wins.", 11, UIKit.SOFT))
	v.add_child(key)
