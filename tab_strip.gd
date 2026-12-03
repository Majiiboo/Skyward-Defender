class_name TabStrip
extends HBoxContainer
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node through UIKit.mo())

static func mo() -> MotionT:
	return UIKit.mo()

# THE ONE TAB COMPONENT, part 1: the strip (MOTION-STANDARD.md 2.3 "Tab switch", phase 2). It replaces UIKit's
# _clean_tabs (a page's main tabs, style MAIN) and sub_tabs (the pills under them, style SUB); UIKit.tabs() and
# UIKit.sub_tabs() build one, so every page keeps calling them as before.
#  - Laid out ONCE at fixed widths: equal cells, nothing animates a layout property (the old open tab widened by
#    tweening size_flags_stretch_ratio: a relayout every frame).
#  - The open tab's highlight is ONE pill drawn by the strip, moving and resizing by itself with a float position
#    `pos` (in cells, 0..n-1): a TabPager drives it from its own position (the pill sits between tabs while the pages
#    are between tabs); without a pager the strip springs it with SNAP.
#  - Names and icons cross-fade their colour by their distance to `pos`. A strip too narrow for icon + name on
#    every tab (MAIN, with icons) shows the icon on the closed tabs and the name on the open one, crossing over.
#  - A tap: the pager (when there is one) slides to that page, then on_pick(names index) runs, as before.
# Compatible with the old rows: get_child(j) is cell j (a TapButton with meta "tab_name"), meta "tab_map" maps cells
# to names, UIKit.tab_dots / tab_button / pin_new work on it unchanged.

enum { MAIN, SUB }
const MAIN_H := 44.0   # (size check 2026-12-03: 38 -> 44, a finger-sized tab)
const SUB_H := 40.0
const SOFT_TINT := Color(0.6, 0.663, 0.74)   # UIKit.TEXT times this = UIKit.SOFT: a closed tab's name

var style := MAIN
var names: Array = []
var map: Array = []          # cell j -> names index
var cells: Array[Button] = []
var current := 0             # the names index that is open
var pos := 0.0               # the pill's place, in cells
var tap_from := 0.0          # where the pill was when the last tap came (a row rebuilt on that tap starts there)
var on_pick: Callable = Callable()
var pager: TabPager = null
var crowded := false         # icon on the closed tabs, name on the open one
var _icons: Array = []       # per cell: TextureRect or null
var _names: Array = []       # per cell: Label
var _bg: StyleBox = null
var _lit: StyleBox = null
var _off: StyleBox = null
var _fit_w := -1.0

static func make(p_names: Array, p_on_pick: Callable, selected: int, hidden: Array, icons: Array, p_style: int) -> TabStrip:
	var t := TabStrip.new()
	t.style = p_style
	t.names = p_names
	t.on_pick = p_on_pick
	t._build(selected, hidden, icons)
	return t

func _build(selected: int, hidden: Array, icons: Array) -> void:
	add_theme_constant_override("separation", 2 if style == MAIN else 8)
	if style == MAIN:
		_bg = UIKit.pill(Color(UIKit.CARD, 0.9), 22, Vector2.ZERO)
		var on_box := UIKit.box(Color(0.075, 0.13, 0.235), Color(UIKit.CYAN, 0.7), 19, 1)
		on_box.shadow_color = Color(UIKit.CYAN, 0.22)
		on_box.shadow_size = 7
		_lit = on_box
		UIKit.surface(self)   # the strip is lit from its top edge like a card (rule 7)
	else:
		_lit = UIKit.accented(UIKit.pill(UIKit.CARD_HI, 18, Vector2(8, 2)), UIKit.SURF_NONE)
		_off = UIKit.accented(UIKit.pill(Color(UIKit.CARD, 0.6), 18, Vector2(8, 2)), UIKit.SURF_NONE)
		set_meta("sub_tabs", true)   # (reveal_under looks for it)
	var empty := StyleBoxEmpty.new()
	for i in names.size():
		if hidden.has(i):
			continue
		var b := TapButton.new()
		b.text = ""
		b.set_meta("tab_name", String(names[i]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		b.custom_minimum_size = Vector2(0, MAIN_H if style == MAIN else SUB_H)
		for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(st, empty)
		var ink := HBoxContainer.new()   # icon + name, centred in the cell (a layout made once)
		ink.name = "Ink"
		ink.set_anchors_preset(Control.PRESET_FULL_RECT)
		ink.alignment = BoxContainer.ALIGNMENT_CENTER
		ink.add_theme_constant_override("separation", 6)
		ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ink)
		var tr: TextureRect = null
		if i < icons.size() and icons[i] != null:
			tr = TextureRect.new()
			tr.texture = icons[i]
			tr.custom_minimum_size = Vector2(22, 22)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ink.add_child(tr)
		var l := Label.new()
		l.text = String(names[i])
		l.add_theme_font_size_override("font_size", 14 if style == MAIN else 13)
		l.add_theme_color_override("font_color", UIKit.TEXT)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ink.add_child(l)
		add_child(b)
		b.resized.connect(queue_redraw)   # (the pill is drawn from the cells: redraw once they are laid out)
		cells.append(b)
		map.append(i)
		_icons.append(tr)
		_names.append(l)
		var k: int = i
		b.pressed.connect(func() -> void: tap(k))
		UIKit.press_fx(b)
	set_meta("tab_map", map)
	current = UIKit.tab_shown(names, selected, hidden)
	pos = float(maxi(map.find(current), 0))
	resized.connect(_fit)
	_paint(pos)
	if cells.size() <= 1 and style == MAIN:   # one tab only (the others not reached yet): nothing to switch, no strip
		visible = false

# the cell of a names index (-1 = hidden)
func cell_of(i: int) -> int:
	return map.find(i)

# a tap on the tab of names index i
func tap(i: int) -> void:
	var j := cell_of(i)
	if j < 0:
		return
	var changed := i != current
	current = i
	tap_from = pos
	if pager != null and is_instance_valid(pager) and pager.has_tab(i):
		pager.go(i)
	else:
		glide_to(float(j))
	if changed:
		mo().tag("tab")
	if on_pick.is_valid():
		on_pick.call(i)

# show names index i as open without a tap (a page that opens a tab by code)
func select(i: int, animate: bool = true) -> void:
	var j := cell_of(i)
	if j < 0:
		return
	current = i
	if animate:
		glide_to(float(j))
	else:
		mo().stop(self, "@pill")
		_paint(float(j))

# the strip's own pill spring (no pager driving it)
func glide_to(at: float) -> void:
	if not is_inside_tree() or Perf.lite():
		mo().stop(self, "@pill")
		_paint(at)
		return
	var s := mo().drive(self, &"pill", pos, at, MotionT.SNAP, _paint)
	if s != null:   # settle at 0.1 u and 1 u/s (MOTION-STANDARD 2.2) in CELLS, not 0.1 cell (review 2026-12-03)
		s.eps = 0.1 / maxf(size.x / float(maxi(cells.size(), 1)), 1.0)

# start the pill somewhere else first (a row rebuilt on a pick starts where the old one's pill was)
func start_at(at: float) -> void:
	_paint(at)

# the pill at `at` (cells); names and icons cross-fade by distance
func _paint(at: float) -> void:
	pos = at
	for j in cells.size():
		var on := 1.0 - clampf(absf(float(j) - at), 0.0, 1.0)
		var l: Label = _names[j]
		l.self_modulate = SOFT_TINT.lerp(Color.WHITE, on)   # (a tint, not a font colour: a colour override relays the text out every frame)
		var tr: TextureRect = _icons[j]
		if tr != null:
			tr.modulate = Color(1, 1, 1, lerpf(0.45, 1.0, on))
		if crowded and tr != null:
			# icon on the closed tabs, name on the open one, crossing over by distance (no layout change: both
			# sit at the cell's centre, one fading out as the other fades in)
			l.modulate.a = on
			tr.modulate.a = lerpf(0.45, 0.0, on)
	queue_redraw()

# decide once per width whether icon + name fit every cell; when not, the crowded look (see _paint)
func _fit() -> void:
	if size.x <= 0.0 or is_equal_approx(size.x, _fit_w) or cells.is_empty():
		return
	_fit_w = size.x
	var cell_w := (size.x - float(get_theme_constant("separation")) * float(cells.size() - 1)) / float(cells.size())
	var need := 0.0
	var any_icon := false
	for j in cells.size():
		var l: Label = _names[j]
		var f := l.get_theme_font("font")
		var w := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x + 16.0
		if _icons[j] != null:
			w += 28.0
			any_icon = true
		need = maxf(need, w)
	crowded = any_icon and need > cell_w
	for j in cells.size():
		var ink := cells[j].get_node("Ink") as HBoxContainer
		var tr: TextureRect = _icons[j]
		var l: Label = _names[j]
		if crowded and tr != null:
			# the icon and the name overlap at the centre: the name leaves the row and sits over the cell
			if l.get_parent() == ink:
				ink.remove_child(l)
				l.set_anchors_preset(Control.PRESET_FULL_RECT)
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				l.clip_text = true
				cells[j].add_child(l)
		elif l.get_parent() != ink:
			l.get_parent().remove_child(l)
			l.modulate.a = 1.0
			ink.add_child(l)
		l.clip_text = crowded and tr != null   # (in the row a clipped label would shrink to nothing)
	_paint(pos)

func _draw() -> void:
	if cells.is_empty():
		return
	if style == MAIN and _bg != null:
		draw_style_box(_bg, Rect2(Vector2.ZERO, size).grow(4.0))
	if style == SUB and _off != null:
		for c in cells:
			if c.size.x > 0.0:
				draw_style_box(_off, Rect2(c.position, c.size))
	var a := clampi(floori(pos), 0, cells.size() - 1)
	var b := clampi(a + 1, 0, cells.size() - 1)
	var f := clampf(pos - float(a), 0.0, 1.0)
	var ca := cells[a]
	var cb := cells[b]
	if ca.size.x <= 0.0:
		return
	draw_style_box(_lit, Rect2(ca.position.lerp(cb.position, f), ca.size.lerp(cb.size, f)))
