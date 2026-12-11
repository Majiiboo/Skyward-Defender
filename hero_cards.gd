class_name HeroCards
extends RefCounted
# THE HERO S CARD BOOK (2026-11-18; rebuilt 2026-12-02, Rudy: "break it down by kind ... reorder the
# numbers in order ... for the evolution cards, show the 2 cards that connect to that evolution").
# A sheet on the Heroes screen for the hero being looked at, in sub-tabs (Cards.KIND_ORDER): Offense,
# Defense, Healing, Utility, Hero (his own card and his signature), Base (one card per building) and
# Evolutions. A tile is the card s gradient in its colour, its picture, its name and its levels as pips;
# a card he cannot have yet is dimmed under a padlock and the one condition ("Lv.8", "Drone", "Chart 10", "Pulse", "Not built").
# A tap opens the card: its five levels in order, 1 to 5, and the evolution it belongs to as a recipe,
# [main card] + [partner] = [evolution]. The Evolutions tab is that list of recipes.
# HeroCards.show(host, hero_id, save) -> the layer. The rules live in cards.gd (UNLOCK, EVO_UNLOCK,
# open_for, kind_of, level_lines); this file only shows them.

const COLS := 5
const TILE := Vector2(82, 112)
const GOLD := Color(1.0, 0.82, 0.32)
const LOCK_COL := Color(0.78, 0.83, 0.92)
const TAB_ICON := {"off": "st_atk", "def": "st_def", "heal": "st_hp", "util": "st_magnet", "base": "ic_base", "evo": "ic_energy"}
const EVO_RULE := "Main card to level 3 + its partner once"
const DRONE_CARDS := ["drone_barrage", "guardian_wing"]
# THE EVOLUTION COLLECTION (key evobook, 9 Dec; DESIGN-DECISIONS N1; REVIEW-evobook.md). An evolution TAKEN at least
# once in any fight, with any hero (Cards.evo_found, written by battle.gd _fuse), shows in full: emblem, name, what it
# does, recipe, how many times taken. One never taken shows its emblem as a dark shape with "Not yet discovered" under
# it, its recipe still whole (the recipe is the invitation). The Evolutions tab counts the whole collection
# ("7 of 27 discovered") and has one quiet line for the hero whose book it is. A record only: nothing is granted.
const HID_NAME := "Not yet discovered"
const HID_HINT := "Take it in a fight to see what it does"
const SHADE_COL := Color(0.015, 0.03, 0.06, 0.92)   # the tint that turns an emblem into a dark shape
const SHADE_GRAD := 0.5                            # how much of the card's colour stays behind that shape
const FRESH_LINE := "Evolutions you take in a fight from now on appear here."   # (sweep1: the one quiet line of an empty collection; an old save starts at 0)

# the basic cards of this hero, his own first, then by the level they open at (smoke and the Star Chart)
static func basics(hero_id: String) -> Array:
	var own := Cards.hero_card(hero_id)
	var out: Array = []
	for id in Cards.CARDS:
		var d: Dictionary = Cards.CARDS[id]
		if not Cards.is_hero_card(String(id)) or d.has("talent") or String(id) == own:
			continue
		if d.has("hero") and String(d.hero) != hero_id:
			continue
		out.append(String(id))
	var order: Array = Cards.CARDS.keys()
	out.sort_custom(func(a, b):
		var la := Cards.unlock_level(a)
		var lb := Cards.unlock_level(b)
		return la < lb if la != lb else order.find(a) < order.find(b))
	if own != "":
		out.push_front(own)
	return out

# his evolutions: his own signature and every shared one, by the level they open at
static func evolutions(hero_id: String) -> Array:
	var out: Array = []
	for f in Cards.FUSIONS:
		if String(f).begins_with("sig_") and String(f) != "sig_" + hero_id:
			continue
		out.append(String(f))
	var order: Array = Cards.FUSIONS.keys()
	out.sort_custom(func(a, b):
		var la := Cards.unlock_level(a)
		var lb := Cards.unlock_level(b)
		if la != lb:
			return la < lb
		var sa := String(a).begins_with("sig_")
		if sa != String(b).begins_with("sig_"):
			return sa   # his own first among the ones open from the start
		return order.find(a) < order.find(b))
	return out

# when a card opens for this hero, for sorting: his signature s partner at once, Star Chart cards last
static func _open_key(id: String, hero_id: String) -> int:
	var t: int = int(Cards.def(id).get("talent", 0))
	if t > 0:
		return 1000 + t
	return 1 if Cards.open_for(id, hero_id, 1) else Cards.unlock_level(id)

# the cards of one kind (Cards.KIND_ORDER) for this hero, the ones he has soonest first
static func of_kind(kind: String, hero_id: String) -> Array:
	if kind == "evo":
		return evolutions(hero_id)
	var out: Array = []
	for id in Cards.CARDS:
		var sid := String(id)
		if Cards.kind_of(sid) != kind:
			continue
		var d: Dictionary = Cards.CARDS[sid]
		if d.has("hero") and String(d.hero) != hero_id:
			continue
		out.append(sid)
	var order: Array = Cards.CARDS.keys()
	out.sort_custom(func(a, b):
		var ka := _open_key(String(a), hero_id)
		var kb := _open_key(String(b), hero_id)
		return ka < kb if ka != kb else order.find(a) < order.find(b))
	return out

# "" when the card is open for him now, else the short word for the tile ("Lv.8", "Drone", "Chart 10",
# "Pulse", "Not built"). ctx: hero, lvl, drone, talents; "pulse" (the Core Pulse is open, default yes) and
# "built" (the buildings on his base; no key = not checked): the same things the fight's draw reads
static func _note(id: String, ctx: Dictionary) -> String:
	var d: Dictionary = Cards.def(id)
	var t: int = int(d.get("talent", 0))
	if t > int(ctx.get("talents", 99)):
		return "Chart %d" % t
	if not Cards.open_for(id, String(ctx.get("hero", "")), int(ctx.get("lvl", 99))):
		return "Lv.%d" % Cards.unlock_level(id)
	if DRONE_CARDS.has(id) and not bool(ctx.get("drone", true)):
		return "Drone"
	var bld := String(d.get("building", ""))
	if bld == "*pulse" and not bool(ctx.get("pulse", true)):
		return "Pulse"
	if ctx.has("built") and Base.BUILDINGS.has(bld) and not (ctx.built as Array).has(bld):
		return "Not built"
	return ""

# the same thing in a sentence, for the card s own sheet
static func _why(id: String, ctx: Dictionary) -> String:
	var parts: Array = []
	var d: Dictionary = Cards.def(id)
	var t: int = int(d.get("talent", 0))
	if t > int(ctx.get("talents", 99)):
		parts.append("Opens on the Star Chart (%d stars)" % t)
	if not Cards.open_for(id, String(ctx.get("hero", "")), int(ctx.get("lvl", 99))):
		parts.append("Opens at hero Lv.%d" % Cards.unlock_level(id))
	if DRONE_CARDS.has(id) and not bool(ctx.get("drone", true)):
		parts.append("Needs a drone")
	var bld := String(d.get("building", ""))
	if bld == "*pulse" and not bool(ctx.get("pulse", true)):
		parts.append("Opens with the Core Pulse (after stage %d)" % Base.PULSE_FROM)
	if ctx.has("built") and Base.BUILDINGS.has(bld) and not (ctx.built as Array).has(bld):
		parts.append("Put the %s in your base" % String(Base.BUILDINGS[bld].name))
	return "  ·  ".join(PackedStringArray(parts))

static func note_for(id: String, hero_id: String, hero_level: int, has_drone: bool, talents: int = 99) -> String:
	return _note(id, {"hero": hero_id, "lvl": hero_level, "drone": has_drone, "talents": talents})

static func text_for(id: String, hero_id: String, hero_level: int, has_drone: bool, talents: int = 99) -> String:
	return _why(id, {"hero": hero_id, "lvl": hero_level, "drone": has_drone, "talents": talents})

# (the older calls, for any hero: kept for smoke)
static func lock_note(id: String, hero_level: int, has_drone: bool) -> String:
	return note_for(id, "", hero_level, has_drone)

static func lock_text(id: String, hero_level: int, has_drone: bool) -> String:
	return text_for(id, "", hero_level, has_drone)

# the shot shape of this hero s weapon (an offensive card reads differently per weapon: Cards.CLASS_STEPS)
static func shape_of(hero_id: String) -> String:
	var cls: Array = Arsenal.classes(hero_id)
	return Shots.shape_of(Heroes.style_of(hero_id), String(cls[0])) if not cls.is_empty() else ""

# the picture: Luna s own when painted, else what the card borrows; an evolution without one
# shows the card it grew from (as the pick in the fight does)
# kept for the run by card (night round 6): the card book loaded every picture again each time it opened
static var _pic_keep := {}
static func pic(id: String) -> Texture2D:
	if not _pic_keep.has(id):
		_pic_keep[id] = _pic_find(id)
	return _pic_keep[id]

static func _pic_find(id: String) -> Texture2D:
	var own := "res://cards/pic_%s.png" % id
	if ResourceLoader.exists(own):
		return load(own)
	if Cards.FUSIONS.has(id):
		return pic(String(Cards.FUSIONS[id].parts[0]))
	var path := String(Cards.def(id).get("pic", ""))
	return load(path) if path != "" and ResourceLoader.exists(path) else null

static func color_of(id: String) -> Color:
	return Cards.COLOR.fusion if Cards.FUSIONS.has(id) else Cards.TYPE_COLOR[Cards.type_of(id)]

# the card s gradient (its colour bright at the top sinking to navy, like the pick in the fight), drawn
# behind `c` with rounded corners of `rad`; `fade` < 1 keeps only a breath of the colour (a locked card)
static func _paint_grad(c: Control, id: String, rad: float, fade: float) -> void:
	var fusion := Cards.FUSIONS.has(id)
	var edge := color_of(id)
	var foot := Color(0.09, 0.05, 0.15) if fusion else Color(0.04, 0.065, 0.12)
	var stops: Array = [[0.0, (GOLD if fusion else edge).lerp(Color.WHITE, 0.1)], [0.24, edge.darkened(0.42)], [0.6, foot.lerp(edge, 0.16)], [1.0, foot]]
	c.draw.connect(func():
		var w: float = c.size.x
		var h: float = c.size.y
		var y := 1.0
		while y < h - 1.0:
			var y2: float = minf(y + 3.0, h - 1.0)
			var cols: Array = []
			for yy in [y, y2]:
				var u: float = yy / h
				var cc: Color = stops[-1][1]
				for k in stops.size() - 1:
					if u <= float(stops[k + 1][0]):
						cc = (stops[k][1] as Color).lerp(stops[k + 1][1], (u - float(stops[k][0])) / (float(stops[k + 1][0]) - float(stops[k][0])))
						break
				cols.append(foot.lerp(cc, fade))
			var ym: float = (y + y2) * 0.5
			var dy: float = maxf(rad - ym, ym - (h - rad))
			var inset: float = 1.0 + (rad - sqrt(maxf(rad * rad - dy * dy, 0.0)) if dy > 0.0 else 0.0)
			c.draw_polygon(PackedVector2Array([Vector2(inset, y), Vector2(w - inset, y), Vector2(w - inset, y2), Vector2(inset, y2)]), PackedColorArray([cols[0], cols[0], cols[1], cols[1]]))
			y = y2)

static func _lock_badge(note: String, px: float) -> VBoxContainer:
	var lock := VBoxContainer.new()
	lock.alignment = BoxContainer.ALIGNMENT_CENTER
	lock.add_theme_constant_override("separation", 0)
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pl := TextureRect.new()
	pl.texture = UIKit.ic("ui_padlock")
	pl.custom_minimum_size = Vector2(0, px)
	pl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pl.modulate = LOCK_COL
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.add_child(pl)
	var nl := UIKit.title(note, 13, LOCK_COL, HORIZONTAL_ALIGNMENT_CENTER)
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.add_child(nl)
	return lock

# one tile: the gradient, the picture, the name, its levels as pips (a base card: its building instead);
# a locked one dimmed under a padlock and its note
static func _tile(id: String, note: String) -> Button:
	var locked := note != ""
	var edge := color_of(id)
	var d: Dictionary = Cards.def(id)
	var b := Button.new()
	b.custom_minimum_size = TILE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	b.add_theme_stylebox_override("normal", UIKit.box(Color(0, 0, 0, 0), Color(edge, 0.3 if locked else 0.9), 12.0, 1 if locked else 2))
	b.add_theme_stylebox_override("hover", UIKit.box(Color(1, 1, 1, 0.03), Color(edge, 0.45 if locked else 1.0), 12.0, 1 if locked else 2))
	b.add_theme_stylebox_override("pressed", UIKit.box(Color(1, 1, 1, 0.1), Color.WHITE, 12.0, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var grad := Control.new()
	grad.set_anchors_preset(Control.PRESET_FULL_RECT)
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grad.show_behind_parent = true
	_paint_grad(grad, id, 11.0, 0.3 if locked else 1.0)
	b.add_child(grad)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 5
	v.offset_right = -5
	v.offset_top = 7
	v.offset_bottom = -6
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var icon := TextureRect.new()
	icon.texture = pic(id)
	icon.custom_minimum_size = Vector2(0, 46)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if locked:
		icon.modulate = Color(0.55, 0.6, 0.7, 0.14)
	v.add_child(icon)
	var name_l := UIKit.label(String(d.name), 11, Color(1, 1, 1, 0.5) if locked else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.max_lines_visible = 2
	name_l.add_theme_constant_override("line_spacing", -3)
	name_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_l)
	var top := int(d.get("max", 1))
	if top > 1:
		var pc := CenterContainer.new()
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pips := TabKit.pips(top, top, Color(edge.lerp(Color.WHITE, 0.35), 0.35 if locked else 0.9))
		pc.add_child(pips)
		v.add_child(pc)
	elif d.has("bcard") and Base.BUILDINGS.has(String(d.get("building", ""))):
		var bl := UIKit.label(String(Base.BUILDINGS[String(d.building)].name).replace("Generator", "Gen."), 11, Color(Cards.BLD_COLOR, 0.45 if locked else 0.9), HORIZONTAL_ALIGNMENT_CENTER)
		bl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(bl)
	if locked:
		var lock := _lock_badge(note, 24)
		lock.set_anchors_preset(Control.PRESET_TOP_WIDE)
		lock.offset_top = 8
		lock.offset_bottom = 54
		b.add_child(lock)
	UIKit.press_fx(b)
	return b

# a small card picture on its gradient (the pieces of a recipe); `ring` = the card being looked at; `go` = a tap
# takes you to it: a small chevron in a dark disc at its lower right corner says so
static func _mini(id: String, px: float, dim: bool, ring: bool, go: bool = false, shade: bool = false) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(px, px)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad := Control.new()
	grad.set_anchors_preset(Control.PRESET_FULL_RECT)
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint_grad(grad, id, 10.0, 0.3 if dim else (SHADE_GRAD if shade else 1.0))
	box.add_child(grad)
	var edge := Panel.new()
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0), Color.WHITE if ring else Color(color_of(id), 0.3 if dim else (0.45 if shade else 0.85)), 10.0, 2 if ring else 1))
	box.add_child(edge)
	var tr := TextureRect.new()
	tr.name = "Emblem"
	tr.self_modulate = SHADE_COL if shade else Color.WHITE   # (never taken: Luna's emblem as a dark shape, tinted only)
	tr.texture = pic(id)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 5
	tr.offset_top = 5
	tr.offset_right = -5
	tr.offset_bottom = -5
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dim:
		tr.modulate = Color(0.55, 0.6, 0.7, 0.3)
	box.add_child(tr)
	if go:
		var disc := Panel.new()
		disc.name = "GoMark"
		disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.add_theme_stylebox_override("panel", UIKit.box(Color(0.03, 0.05, 0.1, 0.92), Color(UIKit.CYAN, 0.55), 9.0, 1))
		disc.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		disc.offset_left = -15
		disc.offset_top = -15
		disc.offset_right = 3
		disc.offset_bottom = 3
		var ch := TextureRect.new()
		ch.texture = Icons.get_icon("chev_r")
		ch.set_anchors_preset(Control.PRESET_FULL_RECT)
		ch.offset_left = 3
		ch.offset_top = 3
		ch.offset_right = -3
		ch.offset_bottom = -3
		ch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.add_child(ch)
		box.add_child(disc)
	return box

static func _sign(text: String, px: float) -> Label:
	var l := UIKit.title(text, 20, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.custom_minimum_size = Vector2(16, px)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# one evolution as a recipe: [main card] + [partner] = [evolution], names under the pictures. With `tap` (a card s
# own sheet, Rudy's phone notes 2026-12-04 item 2) every piece but the card being looked at (`here`, `ring`) is a
# button "Go_<id>" that calls tap(id): picture and name together, lit while pressed. Only cards of this hero s book
# (`hero_id`) answer: another hero s card never shows, so it is never a way out of his book.
static func _recipe(f: String, px: float, dim: bool, ring: String = "", tap: Callable = Callable(), here: String = "", hero_id: String = "", hid: bool = false) -> HBoxContainer:
	var parts: Array = Cards.FUSIONS[f].parts
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pieces: Array = [String(parts[0]), "+", String(parts[1]), "=", f]
	for p in pieces:
		var sp := String(p)
		if sp == "+" or sp == "=":
			row.add_child(_sign(sp, px))
			continue
		var go := tap.is_valid() and sp != here and sp != ring and in_book(sp, hero_id)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 3)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var veil := hid and sp == f   # (an evolution never taken: its emblem a dark shape, its name kept back)
		var pic_box := _mini(sp, px * (1.12 if sp == f else 1.0), dim, sp == ring, go, veil)
		# (sweep1) THE LEVEL THE RULE NEEDS, on the main card only: the evolution is ready with its main card at
		# Cards.evo_level (level 3, or the card's top when it has fewer); the partner is needed once, so it wears none
		if sp == String(parts[0]) and Cards.CARDS.has(sp) and Cards.evo_level(sp) > 1:
			pic_box.add_child(_need_tag(Cards.evo_level(sp), dim))
		col.add_child(pic_box)
		var nm := UIKit.label(HID_NAME if veil else String(Cards.def(sp).name), 11, Color(1, 1, 1, 0.45) if dim else (UIKit.SOFT if veil else (GOLD if sp == f else UIKit.TEXT)), HORIZONTAL_ALIGNMENT_CENTER)
		nm.name = "PieceName"
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.max_lines_visible = 2
		nm.add_theme_constant_override("line_spacing", -3)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(nm)
		if not go:
			row.add_child(col)
			continue
		# the button holds the picture and its name (they squeeze with it): the house press (UIKit.press_fx: the tap
		# sound, the haptic tick, the squeeze held back inside a scroller so a scroll does not flash it), and a lit
		# edge that comes with the squeeze, never before it (review 2026-12-04: a bare button lit on finger-down)
		var hit := TapButton.new()
		hit.name = "Go_" + sp
		hit.focus_mode = Control.FOCUS_NONE
		hit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var none := StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			hit.add_theme_stylebox_override(st, none)
		var lit := Panel.new()
		lit.name = "Lit"
		lit.set_anchors_preset(Control.PRESET_FULL_RECT)
		lit.offset_left = -2
		lit.offset_right = 2
		lit.offset_top = -3
		lit.offset_bottom = 2
		lit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lit.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.07), Color(color_of(sp).lerp(Color.WHITE, 0.35), 0.85), 12.0, 1))
		lit.modulate.a = 0.0
		hit.add_child(lit)
		col.set_anchors_preset(Control.PRESET_FULL_RECT)
		hit.add_child(col)
		hit.custom_minimum_size = col.get_combined_minimum_size()
		col.minimum_size_changed.connect(func() -> void: hit.custom_minimum_size = col.get_combined_minimum_size())
		UIKit.press_fx(hit)
		hit.button_down.connect(func() -> void: _lit_soon(weakref(hit)))
		hit.button_up.connect(func() -> void: _lit_to(hit, 0.0))
		hit.pressed.connect(func() -> void: tap.call(sp))
		row.add_child(hit)
	return row

# the small quiet "Lv.3" tag on a recipe's main card (sweep1): a dark pill hanging off the picture's top right corner (most of it beside the picture, over the "+" gap: the art stays readable)
static func _need_tag(lv: int, dim: bool) -> PanelContainer:
	var tag := PanelContainer.new()
	tag.name = "NeedLv"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.pill(Color(UIKit.T_BG, 0.92), 8, Vector2(5, 0))
	sb.border_color = UIKit.T_BORDER
	sb.set_border_width_all(1)
	tag.add_theme_stylebox_override("panel", sb)
	var l := UIKit.label("Lv.%d" % lv, 11, UIKit.T_TEXT2, HORIZONTAL_ALIGNMENT_CENTER)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(l)
	tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.offset_right = 16
	tag.offset_top = -9
	if dim:
		tag.modulate.a = 0.55
	return tag

# a recipe piece's lit edge follows the house squeeze: it shows once the press look is on (UIKit sets "press_in"
# when it squeezes, PRESS_DELAY_MS after the touch inside a scroller), so a finger that starts a scroll never lights it
static func _lit_soon(w: WeakRef) -> void:
	var b := w.get_ref() as Button
	if b == null or not b.is_inside_tree():
		return
	var wait := float(UIKit.PRESS_DELAY_MS + 15) / 1000.0 if UIKit._in_scroller(b) else 0.0
	if wait <= 0.0:
		_lit_check(w)
		return
	b.get_tree().create_timer(wait).timeout.connect(func() -> void: _lit_check(w))

static func _lit_check(w: WeakRef) -> void:
	var b := w.get_ref() as Button
	if b != null and bool(b.get_meta("press_held", false)) and int(b.get_meta("press_in", -1)) >= 0:
		_lit_to(b, 1.0)

static func _lit_to(b: Button, a: float) -> void:
	if not is_instance_valid(b):
		return
	var lit := b.get_node_or_null("Lit") as Control
	if lit == null:
		return
	var mo := UIKit.mo()
	if mo == null:
		lit.modulate.a = a
	else:
		mo.to(lit, "modulate:a", a, UIKit.MotionT.FADE)

# the Evolutions tab s row: the recipe on a lit card, a padlock chip at the right when it is not open yet
# `times` (the collection): how often it was taken in a fight; 0 = never, its emblem a dark shape; above 0 the
# count stands at the right ("x3" over "taken") unless the padlock is there; -1 = not asked, shown in full
static func _recipe_row(f: String, note: String, times: int = -1) -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 104)
	b.clip_contents = true
	var fc: Color = Cards.COLOR.fusion
	# (sweep1: the row wears the ONE quiet structural border, pressed = the same border on a lifted fill, as the kit's
	# cards do; the evolution's own emblem carries the colour. It was a purple border on every row.)
	var sb := UIKit.box(Color(UIKit.CARD_HI, 0.55), UIKit.T_BORDER, 16.0, 1)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", UIKit.box(Color(UIKit.CARD_HI, 0.85), UIKit.T_BORDER, 16.0, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.surface(b, Color(fc, 0.0 if note != "" or times == 0 else 0.5))   # (the light is for what he has: open and, with the collection, discovered)
	var badge := note != "" or times >= 0   # (with the collection every row keeps the right column: the recipes line up down the list)
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 54 if badge else 8)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 6)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(_recipe(f, 50.0, note != "", "", Callable(), "", "", times == 0))
	b.add_child(m)
	b.set_meta("found", times)
	# AIM FOR THIS (10.i): the quiet mark of the one evolution this hero aims for: the kit's small crosshair in the
	# row's top left corner. Every row carries it, hidden; _aim_marks shows the one (no words, not a button).
	var am := TextureRect.new()
	am.name = "AimMark"
	am.texture = UIKit.ic("st_aim")
	am.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	am.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	am.mouse_filter = Control.MOUSE_FILTER_IGNORE
	am.position = Vector2(6, 6)
	am.size = Vector2(18, 18)
	am.visible = false
	am.set_meta("evo", f)
	b.add_child(am)
	if note != "":
		var lock := _lock_badge(note, 20)
		lock.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		lock.offset_left = -54
		lock.offset_right = -6
		b.add_child(lock)
	elif times > 0:
		var cnt := VBoxContainer.new()
		cnt.name = "Taken"
		cnt.alignment = BoxContainer.ALIGNMENT_CENTER
		cnt.add_theme_constant_override("separation", -2)
		cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		cnt.offset_left = -54
		cnt.offset_right = -6
		var n_l := UIKit.title("x%d" % times if times < 1000 else "999+", 15, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		n_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt.add_child(n_l)
		var w_l := UIKit.label("taken", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		w_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt.add_child(w_l)
		b.add_child(cnt)
	elif times == 0:   # never taken: a quiet "?" where the count will stand
		var q := UIKit.title("?", 18, Color(UIKit.SOFT, 0.7), HORIZONTAL_ALIGNMENT_CENTER)
		q.name = "Unknown"
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		q.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		q.offset_left = -54
		q.offset_right = -6
		b.add_child(q)
	UIKit.press_fx(b)
	return b

# a level list: a number in a small circle, then what that pick gives; the top level in gold
static func _level_rows(lines: Array, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(UIKit.CARD_HI, 0.5), UIKit.T_BORDER, 14.0, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	UIKit.surface(p, Color(col, 0.4))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	for i in lines.size():
		var top := i == lines.size() - 1 and lines.size() > 1
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var num := PanelContainer.new()
		num.add_theme_stylebox_override("panel", UIKit.pill(Color(GOLD if top else col, 0.2), 12, Vector2.ZERO))
		num.custom_minimum_size = Vector2(26, 24)
		num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		num.add_child(UIKit.title("%d" % (i + 1), 13, GOLD if top else col.lerp(Color.WHITE, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
		h.add_child(num)
		var l := UIKit.label(String(lines[i]), 14, UIKit.TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(l)
		v.add_child(h)
	return p

static func _caption(text: String) -> Label:
	return UIKit.title(text.to_upper(), 11, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER)

# a card s own sheet: its levels 1 to 5 in order, and the evolutions it is a part of as recipes
static func detail(host: Control, id: String, ctx: Dictionary) -> Dictionary:
	_cancel_jump(ctx)   # (a card he opened himself wins over a jump still waiting to land: one sheet, never two)
	var hero_id := String(ctx.get("hero", ""))
	var d: Dictionary = Cards.def(id)
	var fusion := Cards.FUSIONS.has(id)
	var col := color_of(id)
	var lock := _why(id, ctx)
	var top := int(d.get("max", 1))
	var sub := lock
	if sub == "":
		sub = "" if fusion else ("%d levels" % top if top > 1 else "Taken once")
	var rec := _rec(ctx)   # THE COLLECTION: an evolution never taken keeps its name and what it does back
	var times := Cards.evo_times(rec, id) if fusion else -1
	var hid := times == 0
	var r := UIKit.sheet(host, {"title": HID_NAME if hid else String(d.name), "kicker": "Evolution" if fusion else String(Cards.KIND_NAME.get(Cards.kind_of(id), "")),
		"sub": sub, "pic": pic(id), "pic_px": 84, "pic_col": Color(col, 0.35) if hid else col, "close": "Close"})
	var layer: Control = r.layer
	layer.name = "CardDetail"
	layer.set_meta("found", times)
	var body: VBoxContainer = r.body
	if lock != "":
		var subl := _find_label(body, sub)
		if subl != null:
			subl.add_theme_color_override("font_color", LOCK_COL)
	if hid:   # its emblem as a dark shape (a tint on Luna's picture; self_modulate: the sheet's own landing fades modulate)
		var big := _find_pic(body, pic(id))
		if big != null:
			big.name = "Emblem"
			big.self_modulate = SHADE_COL
	# FLAVOUR + NUMBERS (Rudy 2026-12-02): one short line of what it is, the numbers under it, small
	var dl := UIKit.label(HID_HINT if hid else Cards.flavour(id), 14, UIKit.SOFT if hid else UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(dl)
	# a piece of a recipe takes you to that card in the book (phone notes 2026-12-04 item 2: _go, jump_to)
	var go := func(pid: String) -> void: _go(host, ctx, layer, pid)
	if fusion:
		if not hid:
			body.add_child(UIKit.stat_list(Cards.stats(id)))
		body.add_child(_caption("Recipe"))
		body.add_child(_recipe(id, 52.0, false, "", go, id, hero_id, hid))
		body.add_child(UIKit.label(EVO_RULE, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		if lock == "" and aim_can(id, hero_id):
			body.add_child(_aim_toggle(host, id, ctx))
		if times > 0:
			var tl := UIKit.label(_taken_line(rec, id, hero_id), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			tl.name = "TakenLine"
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.add_child(tl)
		return r
	if top > 1:
		body.add_child(_level_rows(Cards.level_lines(id, String(ctx.get("shape", ""))), col))
	else:
		body.add_child(UIKit.stat_list(Cards.stats(id)))
	var bld := String(d.get("building", ""))
	if d.has("bcard") and Base.BUILDINGS.has(bld):
		body.add_child(UIKit.sheet_row(UIKit.ic(String(Base.BUILDINGS[bld].get("icon", "ic_base")), "ic_base"), "Needs the " + String(Base.BUILDINGS[bld].name), "", Cards.BLD_COLOR))
	# the evolutions this card is part of (for this hero)
	var evs: Array = []
	for f in evolutions(hero_id):
		if Array(Cards.FUSIONS[f].parts).has(id):
			evs.append(f)
	if not evs.is_empty():
		body.add_child(_caption("Evolves"))
		for f in evs:
			body.add_child(_recipe(String(f), 46.0, _note(String(f), ctx) != "", id, go, id, hero_id, Cards.evo_times(rec, String(f)) == 0))
	return r

# ------------------------------------------------------------------ AIM FOR THIS (DECISION 10.i, 10 Dec; REVIEW-q_aim.md)
# ONE evolution a hero can be marked as the aim, on its own sheet under the recipe: an outline button (third rank:
# the sheet's Close stays its main button), "Aim for this" / "Aiming for this". In a fight the recipe's two cards
# then come up more often (Cards.AIM_W), never for certain. Saved per hero (Cards.AIM_KEY); a second tap clears it,
# marking another evolution moves it. Only an evolution that is open for this hero can be marked.
const AIM_OFF := "Aim for this"
const AIM_ON := "Aiming for this"
const AIM_LINE := "Its two cards come up more often in picks"

# an evolution of this hero's own book (a shared one, or his signature)
static func aim_can(id: String, hero_id: String) -> bool:
	return hero_id != "" and Cards.aim_ok(id, hero_id) and evolutions(hero_id).has(id)

# the aim this book shows (ctx "aim"; a ctx made without it reads the save once)
static func aim_now(ctx: Dictionary) -> String:
	if typeof(ctx.get("aim")) != TYPE_STRING:
		ctx["aim"] = Cards.aim_of(SaveIO.read() if SaveIO.exists() else {}, String(ctx.get("hero", "")))
	return String(ctx["aim"])

# the toggle was tapped: the file and the book's own copy both carry the new aim ("" = cleared)
static func aim_tap(ctx: Dictionary, id: String) -> String:
	var hero_id := String(ctx.get("hero", ""))
	var f := Progress.read()
	var all := Cards.aim_put(f, hero_id, id)
	f[Cards.AIM_KEY] = all
	Progress.write(f)
	ctx["aim"] = String(all.get(hero_id, ""))
	return String(ctx["aim"])

static func _aim_toggle(host: Control, id: String, ctx: Dictionary) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "AimBox"
	v.add_theme_constant_override("separation", 4)
	var b := UIKit.ghost_button(AIM_OFF, 13)
	b.name = "AimToggle"
	b.icon = UIKit.ic("st_aim")
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 18)
	b.custom_minimum_size = Vector2(190, 50)   # (a hit area of 50, as the touch audit asks)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	var l := UIKit.label(AIM_LINE, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	l.name = "AimLine"
	v.add_child(l)
	# (rv_q_aim: ON used to differ from OFF by one word only. ON is now the kit's SELECTED look, the selection-blue
	# fill and edge of UIKit.T_SEL_FILL / T_SELECT: still an outline-rank control, never gold, and it reads at a glance)
	var off_box: StyleBox = b.get_theme_stylebox("normal")
	var on_box: StyleBoxFlat = UIKit.box(UIKit.T_SEL_FILL, UIKit.T_SELECT, 14)
	var paint := func() -> void:
		var on := aim_now(ctx) == id
		b.text = AIM_ON if on else AIM_OFF
		b.set_meta("aim_on", on)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, on_box if on else off_box)
		b.self_modulate = Color(1, 1, 1, 1.0) if on else Color(1, 1, 1, 0.82)
		l.modulate.a = 1.0 if on else 0.7
	paint.call()
	b.pressed.connect(func():
		aim_tap(ctx, id)
		paint.call()
		_aim_marks(book_of(host, ctx), ctx))
	return v

# the recipe rows under `root` show the mark on the aimed one only
static func _aim_marks(root: Node, ctx: Dictionary) -> void:
	if root == null or not is_instance_valid(root):
		return
	var aim := aim_now(ctx)
	for n in root.find_children("AimMark", "TextureRect", true, false):
		(n as TextureRect).visible = aim != "" and String(n.get_meta("evo", "")) == aim

# the collection's record this book reads (ctx "found", Cards.evo_found); a ctx made without it (a capture hook)
# reads the save once
static func _rec(ctx: Dictionary) -> Dictionary:
	if typeof(ctx.get("found")) != TYPE_DICTIONARY:
		ctx["found"] = Cards.evo_found(SaveIO.read() if SaveIO.exists() else {})
	return ctx["found"]

# "Taken 3 times", and what this hero had of it when the book is his: "2 with Rook" / "not yet with Rook"
static func _taken_line(rec: Dictionary, id: String, hero_id: String) -> String:
	var n := Cards.evo_times(rec, id)
	var out := "Taken once" if n == 1 else "Taken %d times" % n
	if not Heroes.ROSTER.has(hero_id) or String(id).begins_with("sig_"):   # (a signature is his alone: nothing to add)
		return out
	var mine := Cards.evo_times(rec, id, hero_id)
	var who := String(Heroes.ROSTER[hero_id].name)
	if mine <= 0:
		return out + "  ·  not yet with " + who
	return out if mine == n else out + "  ·  %d with %s" % [mine, who]

# the picture a sheet's head shows (UIKit.sheet_head), found by its texture
static func _find_pic(n: Node, tex: Texture2D) -> TextureRect:
	if n is TextureRect and (n as TextureRect).texture == tex:
		return n as TextureRect
	for c in n.get_children():
		var f := _find_pic(c, tex)
		if f != null:
			return f
	return null

static func _find_label(n: Node, text: String) -> Label:
	if n is Label and (n as Label).text == text:
		return n as Label
	for c in n.get_children():
		var f := _find_label(c, text)
		if f != null:
			return f
	return null

static func _grid(ids: Array, ctx: Dictionary, host: Control) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for id in ids:
		var sid := String(id)
		var t := _tile(sid, _note(sid, ctx))
		t.name = "Tile_" + sid
		_pin(ctx, sid, t)
		t.pressed.connect(func():
			_seen(ctx, sid, t)
			detail(host, sid, ctx))
		grid.add_child(t)
	for i in (COLS - ids.size() % COLS) % COLS:   # fill the last row so its tiles keep their width
		var gap := Control.new()
		gap.custom_minimum_size = TILE
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(gap)
	return grid

static func _count_open(ids: Array, ctx: Dictionary) -> int:
	var n := 0
	for id in ids:
		n += 1 if _note(String(id), ctx) == "" else 0
	return n

# fill the body with one tab
static func _fill(body: VBoxContainer, kind: String, ctx: Dictionary, host: Control) -> void:
	TabKit.clear(body)
	var hero_id := String(ctx.hero)
	var ids := of_kind(kind, hero_id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var t := UIKit.title(String(Cards.KIND_NAME[kind]), 15, UIKit.TEXT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var rec := _rec(ctx)
	# THE COLLECTION: the Evolutions tab counts every evolution in the game ("7 of 27 discovered": each hero's
	# signature lives in his own book), the other tabs what is open for him (on those the book's foot still says how many
	# evolutions are open)
	var cl := UIKit.label(found_text(rec) if kind == "evo" else "%d of %d open" % [_count_open(ids, ctx), ids.size()], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	cl.name = "Count"
	head.add_child(cl)
	body.add_child(head)
	if kind == "evo":
		if Cards.evo_count(rec, collection()) == 0:   # (sweep1: an old save starts at 0: one quiet line says why, until the first one is taken)
			var fresh_l := UIKit.label(FRESH_LINE, 12, UIKit.SOFT)
			fresh_l.name = "FreshLine"
			fresh_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.add_child(fresh_l)
		body.add_child(UIKit.label(EVO_RULE, 12, UIKit.SOFT))
		# the quiet line for the hero whose book this is: how many of HIS evolutions he has taken himself
		var mine := UIKit.sheet_bar(float(Cards.evo_count(rec, ids, hero_id)), float(ids.size()), hero_text(rec, hero_id), UIKit.T_TEXT2)
		mine.name = "HeroLine"
		body.add_child(mine)
		for f in ids:
			var sf := String(f)
			var row := _recipe_row(sf, _note(sf, ctx), Cards.evo_times(rec, sf))
			row.name = "Recipe_" + sf
			_pin(ctx, sf, row)
			row.pressed.connect(func():
				_seen(ctx, sf, row)
				detail(host, sf, ctx))
			body.add_child(row)
		_aim_marks(body, ctx)
		UIKit.fade_rows(body)
		return
	if kind == "base":
		body.add_child(UIKit.label("One per building in your base, taken once", 12, UIKit.SOFT))
	body.add_child(_grid(ids, ctx, host))
	if kind == "hero":   # his own card leads to his signature: show the recipe under it
		var sig := "sig_" + hero_id
		if Cards.FUSIONS.has(sig):
			body.add_child(_caption("Signature"))
			var row := _recipe_row(sig, _note(sig, ctx), Cards.evo_times(rec, sig))
			row.name = "Recipe_" + sig
			_pin(ctx, sig, row)
			row.pressed.connect(func():
				_seen(ctx, sig, row)
				detail(host, sig, ctx))
			body.add_child(row)
			_aim_marks(body, ctx)

# ------------------------------------------------------------------ NEW CHIPS (2026-12-02 sweep; REVIEW-unlocks.md)
# A card that has opened for this hero since his book was first looked at (a hero level, a Star Chart star, the
# drone, the Core Pulse) wears the gold NEW chip (UIKit.pin_new) on its tile, on its sub-tab and on the Cards
# square of the Heroes page, until it is tapped. Save "new_seen" (Unlocks.news), one list a hero, "card:<hero>":
# the first look takes what is open then as seen, so an old save, or a hero who has just joined, is not covered
# in chips. A base card waiting only for its building counts as open (that comes and goes with the base layout).
const NEW_CAT := "card:"

# what the book reads about this player (the same things the fight's draw reads)
static func ctx_for(save: Dictionary, hero_id: String) -> Dictionary:
	return {"hero": hero_id, "lvl": 99 if DevTools.on else Heroes.level(Heroes.read(save), hero_id),
		"drone": DroneData.open(save),
		"talents": 99 if DevTools.on else Talents.count(save), "shape": shape_of(hero_id),
		"pulse": Base.pulse_open(save), "built": _built(save),
		"found": Cards.evo_found(save),   # (the collection: which evolutions were taken in a fight, and how often)
		"aim": Cards.aim_of(save, hero_id)}   # (AIM FOR THIS: the one evolution this hero aims for, "" = none)

# every evolution the collection counts: the shared ones and the signature of each hero a player can meet (review
# rv_evobook: a signature whose hero is not released yet stays out of the total, so "n of m" can always be filled)
static func collection() -> Array:
	var out: Array = []
	for f in Cards.FUSIONS:
		var sf := String(f)
		if sf.begins_with("sig_") and not Heroes.shown(sf.trim_prefix("sig_")):
			continue
		out.append(sf)
	return out

# the collection in words: the whole game's count, and this hero's own
static func found_text(rec: Dictionary) -> String:
	var all := collection()
	return "%d of %d discovered" % [Cards.evo_count(rec, all), all.size()]

static func hero_text(rec: Dictionary, hero_id: String) -> String:
	var ids := evolutions(hero_id)
	return "With %s: %d of %d taken" % [String(Heroes.ROSTER[hero_id].name) if Heroes.ROSTER.has(hero_id) else "This hero", Cards.evo_count(rec, ids, hero_id), ids.size()]

# every card and evolution of his book that is open now (keys of the NEW chips)
static func open_ids(save: Dictionary, hero_id: String) -> Array:
	var ctx := ctx_for(save, hero_id)
	var out: Array = []
	for k in Cards.KIND_ORDER:
		for id in of_kind(String(k), hero_id):
			var n := _note(String(id), ctx)
			if (n == "" or n == "Not built") and not out.has(String(id)):
				out.append(String(id))
	return out

# his cards that are NEW (open, not tapped yet); none for a hero he does not have, none in dev mode. The first
# ask writes the list of what is open now into `save` (Unlocks.news): the caller keeps it.
static func news(save: Dictionary, hero_id: String) -> Array:
	if DevTools.on or not Heroes.ROSTER.has(hero_id) or not Heroes.owned(Heroes.read(save), hero_id):
		return []
	return Unlocks.news(save, NEW_CAT + hero_id, open_ids(save, hero_id))

# a NEW card was tapped: its chip goes (here, in the file, and on the tab and square that counted it)
static func _seen(ctx: Dictionary, id: String, ctl: Control) -> void:
	var fresh: Array = ctx.get("new", [])
	if not fresh.has(id):
		return
	fresh.erase(id)
	Unlocks.opened({}, NEW_CAT + String(ctx.get("hero", "")), id)
	UIKit.unpin_new(ctl)
	_tabs_news(ctx)

# the book's tabs look again at what is NEW (the painter lives on the book's layer, not in ctx: a lambda kept in
# the dictionary it reads would hold itself, and both would outlive the book)
static func _tabs_news(ctx: Dictionary) -> void:
	var lay = ctx.get("layer", null)
	if lay is Node and is_instance_valid(lay) and (lay as Node).has_meta("on_seen"):
		var cb = (lay as Node).get_meta("on_seen")
		if cb is Callable and (cb as Callable).is_valid():
			(cb as Callable).call()

# the NEW chip a tile or a row wears (inside its edge: the tiles clip what hangs over). Kept in the book's own
# drawing order (the kit lifts its chip three layers up, over the card's sheet opened above the book)
static func _pin(ctx: Dictionary, id: String, ctl: Control) -> void:
	if Array(ctx.get("new", [])).has(id):
		_pin_low(ctl, Vector2(5, 5))

static func _pin_low(ctl: Control, inset: Vector2) -> void:
	var chip := UIKit.pin_new(ctl, inset)
	if chip != null:
		chip.z_index = 0

# the buildings standing on his base as the fight sees them (battle _apply_base: an open slot with a building)
static func _built(save: Dictionary) -> Array:
	var b := Base.read(save)
	var su := int(save.get("stage_unlocked", 1))
	var out: Array = []
	for i in Base.SLOTS:
		var id := String(b.slots[i])
		if id != "" and Base.slot_open(i, su):
			out.append(id)
	return out

static func show(host: Control, hero_id: String, save: Dictionary) -> Control:
	var ctx := ctx_for(save, hero_id)
	ctx["new"] = news(save, hero_id)   # the cards that opened since he last looked (NEW chips)
	var r := UIKit.sheet_frame(host)
	var layer: Control = r.layer
	layer.name = "HeroCards"
	ctx["layer"] = layer   # (its tabs' NEW painter: _tabs_news)
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	var sc := KineticScroll.of(body)
	var col := sc.get_parent() as VBoxContainer
	# the head stays put above the scroller: his name and level, and the sub-tabs
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	col.move_child(head, sc.get_index())
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 8)
	var el := TextureRect.new()
	el.texture = UIKit.element_icon(Heroes.element_of(hero_id))
	el.custom_minimum_size = Vector2(22, 22)
	el.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	el.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(el)
	top.add_child(UIKit.popup_title("%s  ·  Cards" % String(Heroes.ROSTER[hero_id].name)))
	if not DevTools.on:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 12, Vector2(9, 2)))
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.add_child(UIKit.title("Lv.%d" % int(ctx.lvl), 12, UIKit.CYAN))
		top.add_child(chip)
	head.add_child(top)
	var names: Array = []
	var icons: Array = []
	var counts: Array = []
	for k in Cards.KIND_ORDER:
		names.append("Evolve" if k == "evo" else String(Cards.KIND_NAME[k]))   # (the strip s open tab is too narrow for "Evolutions")
		icons.append(UIKit.element_icon(Heroes.element_of(hero_id)) if k == "hero" else UIKit.ic(String(TAB_ICON.get(k, "st_atk"))))
		counts.append(of_kind(String(k), hero_id).size())
	var badges: Array = []
	# the foot: the whole book in one line. (sweep1: on the Evolve tab only the cards half: that tab already counts
	# evolutions twice, the collection and this hero's own, and a third count beside them confused)
	var all_b: Array = []
	for k in ["off", "def", "heal", "util", "hero", "base"]:
		all_b.append_array(of_kind(k, hero_id))
	var evs := evolutions(hero_id)
	var foot_cards := "%d of %d cards open" % [_count_open(all_b, ctx), all_b.size()]
	var foot_all := foot_cards + "  ·  %d of %d evolutions" % [_count_open(evs, ctx), evs.size()]
	var foot_l := UIKit.label(foot_all, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	foot_l.name = "FootLine"
	var tabs := UIKit.tabs(names, func(i: int):
		foot_l.text = foot_cards if String(Cards.KIND_ORDER[i]) == "evo" else foot_all
		# each kind keeps where it was scrolled to for the session (MOTION-STANDARD 2.3, phase 3): the list's memory
		# stores the old kind's place and puts the new kind back where it was (it also stores the open kind's place
		# whenever it rests and when the sheet closes)
		_fill(body, String(Cards.KIND_ORDER[i]), ctx, host)
		sc.remember("cards/%s/%d" % [hero_id, i])
		for j in badges.size():
			(badges[j] as Control).visible = j != i
		layer.set_meta("tab", i)
		_tabs_news(ctx), 0, [], [], icons)   # (a tab with NEW cards keeps its chip in place of its count)
	tabs.name = "Tabs"
	head.add_child(tabs)
	# each tab s count, a small number at its top right corner (the open tab says its count in the body)
	var map: Array = tabs.get_meta("tab_map", [])
	for j in tabs.get_child_count():
		var i: int = int(map[j]) if j < map.size() else j
		var bt := tabs.get_child(j) as Control
		var bl := UIKit.label("%d" % int(counts[i]), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
		bl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		bl.offset_left = -22
		bl.offset_right = -5
		bl.offset_top = 1
		bl.offset_bottom = 14
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bl.visible = i != 0
		bt.add_child(bl)
		badges.append(bl)
	# a sub-tab holding NEW cards wears the NEW chip where its count stood, until each of them is tapped
	var tab_news := func():
		if not is_instance_valid(tabs):
			return
		var fresh: Array = ctx.get("new", [])
		for j in tabs.get_child_count():
			var i: int = int(map[j]) if j < map.size() else j
			var bt := tabs.get_child(j) as Control
			var any := false
			for id in of_kind(String(Cards.KIND_ORDER[i]), hero_id):
				if fresh.has(String(id)):
					any = true
					break
			if any:
				_pin_low(bt, Vector2(-2, -9))
			else:
				UIKit.unpin_new(bt)
			if j < badges.size():
				(badges[j] as Control).visible = not any and i != int(layer.get_meta("tab", 0))
	layer.set_meta("on_seen", tab_news)
	tab_news.call()
	foot.add_child(foot_l)
	# one height for every tab (the sheet does not jump as tabs change), as tall as the phone allows
	var fit := func():
		if not is_instance_valid(sc) or not is_instance_valid(host):
			return
		sc.custom_minimum_size.y = maxf(host.size.y - 120.0 - foot.get_combined_minimum_size().y - head.get_combined_minimum_size().y - 24.0, 160.0)
	body.minimum_size_changed.connect(fit)
	body.resized.connect(fit)
	head.minimum_size_changed.connect(fit)
	foot.minimum_size_changed.connect(fit)
	fit.call_deferred()
	layer.set_meta("tab", 0)
	layer.set_meta("pick_tab", func(i: int):
		var bt := tabs.get_child(map.find(i)) as Button
		if bt != null:
			bt.pressed.emit())
	_fill(body, String(Cards.KIND_ORDER[0]), ctx, host)
	sc.remember("cards/%s/0" % hero_id)   # the kind it opens on comes back where it was left
	# what jump_to needs to find a card in the book (phone notes 2026-12-04 item 2)
	layer.set_meta("ctx", ctx)
	layer.set_meta("host", host)
	layer.set_meta("body", body)
	layer.set_meta("scroll", sc)
	return layer

# ------------------------------------------------------------------ JUMP TO A CARD (Rudy's phone notes 2026-12-04, item 2)
# "In an evolution (A + B = C), tapping A or B should take you to that card's page." A piece of a recipe in a card s
# own sheet is a button (_recipe "Go_<id>"): the sheet closes, the book turns to that card s sub-tab, the list glides
# the card into view, a gold ring blinks on it (a plain tween: it shows with lighter visuals too), then the card s
# own sheet opens (a locked card says why, as always). The Evolutions tab s rows still open the evolution itself.
# HOOK for the card deck to come: jump_to(book, id, on_land) calls on_land(the sheet's dictionary: layer, body, foot)
# once the card s sheet is open, the place for a "Swap in" button.
const JUMP_OPEN_S := 0.75   # how long the ring shows on its own before the card s sheet rises over it
const JUMP_RING_S := 1.9    # the whole ring, from first blink to gone

# the card is in this hero s book (his own sub-tabs show it): another hero s card is not
static func in_book(id: String, hero_id: String) -> bool:
	if not Cards.FUSIONS.has(id) and not Cards.CARDS.has(id):
		return false
	return of_kind(Cards.kind_of(id), hero_id).has(id)

# the open book this sheet was opened from: the one its ctx names, else the newest one on `host` for the same hero
static func book_of(host: Node, ctx: Dictionary) -> Control:
	var lay = ctx.get("layer", null)
	if lay is Control and is_instance_valid(lay) and _book_live(lay as Control):
		return lay as Control
	if host == null or not is_instance_valid(host):
		return null
	for i in range(host.get_child_count() - 1, -1, -1):
		var c := host.get_child(i) as Control
		if c != null and String(c.name).begins_with("HeroCards") and _book_live(c) \
				and String((c.get_meta("ctx") as Dictionary).get("hero", "")) == String(ctx.get("hero", "")):
			return c
	return null

static func _book_live(book: Control) -> bool:
	return is_instance_valid(book) and not book.is_queued_for_deletion() and not book.has_meta("closing") and book.has_meta("ctx")

# a piece of a recipe was tapped in the sheet `sheet`: close it and go to that card (no book behind it: the card s
# own sheet opens in its place)
static func _go(host: Control, ctx: Dictionary, sheet: Control, id: String) -> void:
	UIKit.close_sheet(sheet)
	var book := book_of(host, ctx)
	if book == null or not jump_to(book, id):
		detail(host, id, ctx)

# turn the book `book` (HeroCards.show) to card `id`, ring it and open its sheet; false when it is not in his book
static func jump_to(book: Control, id: String, on_land: Callable = Callable()) -> bool:
	if book == null or not _book_live(book):
		return false
	var ctx: Dictionary = book.get_meta("ctx")
	if not in_book(id, String(ctx.get("hero", ""))):
		return false
	var k := Cards.KIND_ORDER.find(Cards.kind_of(id))
	if int(book.get_meta("tab", 0)) != k:
		(book.get_meta("pick_tab") as Callable).call(k)
	var n := int(book.get_meta("jump_n", 0)) + 1   # (a second jump before this one lands takes over)
	book.set_meta("jump_n", n)
	_land(weakref(book), id, n, on_land)
	return true

static func _jump_live(book: Control, n: int) -> bool:
	return _book_live(book) and int(book.get_meta("jump_n", 0)) == n

# any card sheet opened in the book (a tile, a row, the landing itself) ends a jump still waiting to land
# (review 2026-12-04: a tap on the ringed tile in the ring's wait opened its sheet, then the landing opened a second)
static func _cancel_jump(ctx: Dictionary) -> void:
	var lay = ctx.get("layer", null)
	if lay is Node and is_instance_valid(lay) and (lay as Node).has_meta("jump_n"):
		(lay as Node).set_meta("jump_n", int((lay as Node).get_meta("jump_n", 0)) + 1)

# the book a landing waits on, held weakly across its awaits (a book closed meanwhile is freed: null then, never a
# freed object handed to the typed helpers); null too when a newer jump took over or the book is closing
static func _book_at(w: WeakRef, n: int) -> Control:
	var b := w.get_ref() as Control
	if b == null or not _jump_live(b, n):
		return null
	return b

# a card sheet he opened himself sits over the book (not one that is closing)
static func _sheet_over(book: Control) -> bool:
	var host := book.get_parent()
	if host == null:
		return false
	for i in range(book.get_index() + 1, host.get_child_count()):
		var c := host.get_child(i)
		if String(c.name).begins_with("CardDetail") and not c.is_queued_for_deletion() and not c.has_meta("closing"):
			return true
	return false

# the card s tile (or its evolution row) in the open sub-tab
static func _spot(book: Control, id: String) -> Control:
	var body := book.get_meta("body") as Control
	if body == null or not is_instance_valid(body):
		return null
	return body.find_child(("Recipe_" if Cards.FUSIONS.has(id) else "Tile_") + id, true, false) as Control

static func _land(w: WeakRef, id: String, n: int, on_land: Callable) -> void:
	var book := _book_at(w, n)
	if book == null:
		return
	var tree := book.get_tree()
	if tree == null:
		return
	# two frames: the sub-tab is filled and its scroll memory has put the list back; the glide starts from there
	await tree.process_frame
	await tree.process_frame
	book = _book_at(w, n)
	if book == null:
		return
	var spot := _spot(book, id)
	if spot == null:
		return
	var sc = book.get_meta("scroll", null)
	if sc is KineticScroll and is_instance_valid(sc):
		(sc as KineticScroll).ensure_visible(spot, 28.0, true)
	ring(spot)
	await tree.create_timer(JUMP_OPEN_S).timeout
	book = _book_at(w, n)
	if book == null or not is_instance_valid(spot) or _sheet_over(book):
		return
	var ctx: Dictionary = book.get_meta("ctx")
	_seen(ctx, id, spot)
	var r := detail(book.get_meta("host") as Control, id, ctx)
	if on_land.is_valid():
		on_land.call(r)

# a gold ring that blinks twice on a tile or row and fades ("JumpRing"), and the tile swells once (the swell is
# skipped with lighter visuals, the ring is not)
static func ring(spot: Control) -> void:
	var old := spot.get_node_or_null("JumpRing")
	if old != null:
		old.name = "JumpRingOld"
		old.queue_free()
	var rad := 16.0 if String(spot.name).begins_with("Recipe_") else 12.0
	var p := Panel.new()
	p.name = "JumpRing"
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(Color(GOLD, 0.24), GOLD.lerp(Color.WHITE, 0.25), rad, 4))
	p.modulate.a = 0.0
	spot.add_child(p)
	_ring_step(weakref(p), 0)
	UIKit.pulse(spot, 1.08)

# the ring's blinks one after the other through Motion (fades: they run with lighter visuals and with reduced
# motion too): in, down, in, held a moment, out, gone
const RING_STEPS := [1.0, 0.35, 1.0, -1.0, 0.0]   # (-1 = hold)
# (the ring is held by a weak reference: a book closed mid-blink frees it, and the next step then simply ends)
static func _ring_step(w: WeakRef, k: int) -> void:
	var p := w.get_ref() as Panel
	if p == null or p.is_queued_for_deletion() or not p.is_inside_tree():
		return
	var mo := UIKit.mo()
	if k >= RING_STEPS.size():
		p.queue_free()
		return
	if mo == null:   # (no Motion: it simply shows, then goes)
		p.modulate.a = 1.0
		p.get_tree().create_timer(JUMP_RING_S).timeout.connect(func() -> void: _ring_step(w, RING_STEPS.size()))
		return
	var a := float(RING_STEPS[k])
	if a < 0.0:
		p.get_tree().create_timer(maxf(JUMP_RING_S - 0.75, 0.2)).timeout.connect(func() -> void: _ring_step(w, k + 1))
		return
	mo.to(p, "modulate:a", a, UIKit.MotionT.FADE_SLOW if k == RING_STEPS.size() - 1 else UIKit.MotionT.FADE)
	mo.then(p, "modulate:a", func() -> void: _ring_step(w, k + 1))
