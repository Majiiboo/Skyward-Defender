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
const SOFT_TINT := Color(0.671, 0.734, 0.787)   # UIKit.TEXT times this = UIKit.SOFT (tokens: #9BAEC0 / #E7EDF4): a closed tab's name

var style := MAIN
var names: Array = []
var map: Array = []          # cell j -> names index
var cells: Array[Button] = []
var current := 0             # the names index that is open
var pos := 0.0               # the pill's place, in cells
var tap_from := 0.0          # where the pill was when the last tap came (a row rebuilt on that tap starts there)
var on_pick: Callable = Callable()
var pager: TabPager = null
var crowded := false         # icon on the closed tabs, name on the open one (fit_mode FIT_CROWDED)
enum { FIT_FULL, FIT_TIGHT, FIT_NAMES, FIT_CROWDED }
var fit_mode := FIT_FULL     # how the cells show, chosen by _fit per width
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
		var on_box := UIKit.box(UIKit.T_SEL_FILL, Color(UIKit.CYAN, 0.7), 19, 1)   # (tokens: the open tab = the SELECTED fill + its edge + its bright name, never the edge alone)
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
	if (_sw_pair or not _sw_movers.is_empty()) and not _sw_handing:
		_sw_abort()   # (a tap while a swipe settles: the pages go to their places, the tap opens its tab)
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

# decide once per width how the cells show: icon + name on every tab when they fit; else a smaller icon and name
# (tight); else the name alone on every tab (names); only when even the names do not fit, the crowded look (see
# _paint). (Overnight UI review 2026-12-05: Quests' four tabs went crowded, three dim icons with no word, while
# Heroes' four tabs showed icon + word.)
func _fit() -> void:
	if size.x <= 0.0 or is_equal_approx(size.x, _fit_w) or cells.is_empty():
		return
	_fit_w = size.x
	var cell_w := (size.x - float(get_theme_constant("separation")) * float(cells.size() - 1)) / float(cells.size())
	var fs := 14 if style == MAIN else 13
	var need := 0.0        # icon + name at the full size
	var need_tight := 0.0  # a smaller icon and name
	var need_name := 0.0   # the name alone
	var any_icon := false
	for j in cells.size():
		var l: Label = _names[j]
		var f := l.get_theme_font("font")
		var w := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 16.0
		var wt := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs - 1).x + 10.0
		need_name = maxf(need_name, w)
		if _icons[j] != null:
			w += 28.0
			wt += 22.0
			any_icon = true
		need = maxf(need, w)
		need_tight = maxf(need_tight, wt)
	fit_mode = FIT_FULL
	if any_icon and need > cell_w:
		if need_tight <= cell_w:
			fit_mode = FIT_TIGHT
		elif need_name <= cell_w:
			fit_mode = FIT_NAMES
		else:
			fit_mode = FIT_CROWDED
	crowded = fit_mode == FIT_CROWDED
	for j in cells.size():
		var ink := cells[j].get_node("Ink") as HBoxContainer
		var tr: TextureRect = _icons[j]
		var l: Label = _names[j]
		l.add_theme_font_size_override("font_size", fs - 1 if fit_mode == FIT_TIGHT else fs)
		ink.add_theme_constant_override("separation", 4 if fit_mode == FIT_TIGHT else 6)
		if tr != null:
			tr.visible = fit_mode != FIT_NAMES
			tr.custom_minimum_size = Vector2(18, 18) if fit_mode == FIT_TIGHT else Vector2(22, 22)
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
	if _sw_pair and _sw_snap != null:   # the outgoing sub-tab's page, under the row, while a swipe moves it
		draw_texture_rect(_sw_snap, Rect2(_sw_snap_rel.position + Vector2(_sw_off, 0.0), _sw_snap_rel.size), false)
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

# ----------------------------------------------------------------------------------------- SUB-TAB SWIPE
# (Rudy's phone note 6, 2026-12-04: "the top tabs swipe, the sub-tabs inside do not".) A row of SUB-tabs with no
# pager of its own (the Base tab's Loadout / Buildings / Sets, the Store's sections, the Forge ...) moves
# with a sideways swipe over the page under it, the way the top tabs do:
#  - the direction is decided once at Gesture.SLOP (sideways within 30 degrees); a vertical drag stays the list's;
#  - a sideways list inside the page (KineticScroll) is deeper, so it takes the swipe first while it can still move
#    and hands it on at its end; a slider or a text field keeps its touch;
#  - THE SAME MOTION AS THE TOP TABS (review 2026-12-04: no "out, blank, in"): the moment the direction is known, the
#    page under the row (its body: the controls after the row in its box, or after the box that holds it) is kept
#    as a picture where it stands, the next sub-tab opens (the page's own pick, as a tap does) and its body waits
#    one width to the side. Both follow the finger 1:1, side by side, and the pill follows them. On release over
#    SW_FLICK, or past half the width, they settle on the new sub-tab (SETTLE, with the finger's speed); otherwise
#    they settle back and the first sub-tab is opened again under its picture. A finger on a pair still settling
#    catches it where it is;
#  - at the first / last sub-tab a swipe that way is the top tabs' (the TabPager around the page takes it); with no
#    pager around, it rubber-bands and springs back.
# (Pages here build a sub-tab's body when it is picked, so only one body exists at a time: the outgoing one is its
# last picture, read once from the screen when the swipe starts.)
const SW_FLICK := 400.0       # u/s (= TabPager.FLICK)
const SW_PULL := 0.18         # how far past the first / last sub-tab a finger can pull (of the width)
var swipe := true
var _sw_down := false
var _sw_drag := false
var _sw_start := Vector2.ZERO
var _sw_last_x := 0.0         # the finger's last move (a lift there adds no speed sample)
var _sw_vt := VelocityTracker.new()
var _sw_dir := 0              # +1 = toward the next sub-tab (the finger goes left), -1 = the previous one
var _sw_edge := false         # no sub-tab that way and no pager around: a rubber band (the body alone)
var _sw_off := 0.0            # where the outgoing page is drawn, in units from its place (alone: the body)
var _sw_movers: Array[Control] = []
var _sw_spring: MSpring = null
var _sw_goal := 0.0
var _sw_then := Callable()    # what happens when the spring arrives
# the pair (a swipe toward another sub-tab): the outgoing page's picture + the incoming page's real body
var _sw_pair := false
var _sw_from := -1            # the names index the picture shows (the sub-tab the swipe started on)
var _sw_snap: Texture2D = null
var _sw_snap_rel := Rect2()   # where the picture sits, from the row's own top-left (canvas units)
var _sw_handing := false      # this row is opening a sub-tab itself (a rebuilt row hands the swipe on)
var _sw_wc := 0.0             # the screen width it last read (a row off the tree for a moment keeps it)

# a row taken off the page mid-slide by something else (the page built its row again: a red dot changed) leaves the
# body at its place: the incoming sub-tab simply shows
func _exit_tree() -> void:
	if _sw_handing:
		return   # (the row opened a sub-tab itself and the page built a new row: _sw_after_tap hands the swipe on)
	if not _sw_movers.is_empty() or _sw_pair:
		if OS.is_debug_build() and OS.get_environment("SW_DIAG") == "1":
			print("TabStrip: row left mid-slide (pair %s, off %.1f)" % [str(_sw_pair), _sw_off])
		_sw_abort()

func _sw_on() -> bool:
	return style == SUB and swipe and pager == null and cells.size() >= 2 and is_visible_in_tree()

func _sw_w() -> float:
	if is_inside_tree():
		_sw_wc = maxf(get_viewport_rect().size.x, 1.0)
	return _sw_wc if _sw_wc > 0.0 else maxf(size.x, 1.0)   # (off the tree for a moment: the width it last had)

# the page's body under the row: the controls after the row in its box; when the row is alone in a box of its own
# (the Base tab's tab slot), the controls after that box. Never past a list, a pager or a sheet.
func _sw_find() -> Array[Control]:
	var out: Array[Control] = []
	var n: Node = self
	for _depth in 3:
		var par := n.get_parent()
		if par == null or not (par is Control) or n is TabPager or n is KineticScroll:
			break
		var after := false
		for c in par.get_children():
			if c == n:
				after = true
				continue
			if after and c is Control and (c as Control).visible and not (c as Control).is_queued_for_deletion():
				out.append(c as Control)
		if not out.is_empty() or par is TabPager or par is KineticScroll or par.has_meta("sheet_drag"):
			break
		n = par
	return out

# the touch landed on the row or anywhere under it on its page (the empty room under a short body too: there a
# swipe would otherwise move the top tabs), inside every clipping parent, with no sheet over it
func _sw_hit(p: Vector2) -> bool:
	if p.y < get_global_rect().position.y:
		return false
	_sw_page = _sw_page_of()
	if _sw_page != null and not _sw_page.get_global_rect().has_point(p):
		return false
	var n: Node = get_parent()
	while n != null:
		if n is Control and (n as Control).clip_contents and not (n as Control).get_global_rect().has_point(p):
			return false
		n = n.get_parent()
	var top := SheetDrag.top_layer()
	if top != null and not top.is_ancestor_of(self):
		return false   # a sheet (or a drawer) is over the page
	for c in get_tree().get_nodes_in_group("sheet_cover"):
		var ci := c as CanvasItem
		if ci != null and ci.is_visible_in_tree() and not ci.is_queued_for_deletion() and not ci.is_ancestor_of(self):
			return false   # a pod opening, a Moment
	return true

# the page the row is on: the list it is on, else its OWN page of the top tabs (the pager's direct child, never the
# pager itself: review 2026-12-04, a neighbouring page's row, off screen while the top tabs settle, covered the whole
# pager and took a swipe meant for the page on show), else null (the screen)
var _sw_page: Control = null
func _sw_page_of() -> Control:
	var n: Node = self
	while n != null:
		var par := n.get_parent()
		if par is TabPager:
			return n as Control
		if par is KineticScroll:
			return par as Control
		n = par
	return null

# the touch is not the row's: something drawn over the page there (the bottom bar), or a slider or a text field that
# keeps a sideways touch. (The hover is read only where the touch landed: a hover left from an earlier touch on a
# phone says nothing about this one.)
func _sw_keeps(p: Vector2) -> bool:
	var hov := get_viewport().gui_get_hovered_control()
	if hov == null or not hov.get_global_rect().has_point(p):
		return false
	if _sw_page != null and is_instance_valid(_sw_page) and not (_sw_page == hov or _sw_page.is_ancestor_of(hov)):
		return true
	var n: Node = hov
	while n != null and n != self:
		if n is Slider or n is LineEdit:
			return true
		n = n.get_parent()
	return false

func _sw_pager() -> TabPager:
	var n := get_parent()
	while n != null:
		if n is TabPager:
			return n as TabPager
		n = n.get_parent()
	return null

func _input(ev: InputEvent) -> void:
	if style != SUB or pager != null or not swipe or Gesture.sending():
		return
	# the screen touch itself (Godot 4.7's buttons answer it too): while the row holds the touch nothing under the
	# finger sees it (as KineticScroll does)
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		if _sw_drag and Gesture.owned_by(self) and is_inside_tree():
			if mo() != null:
				mo()._input(ev)   # (Motion runs last and would not see a handled touch: its finger count)
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if mb.pressed:
			if _sw_drag:   # (its lift never came: it lets go where it is)
				_sw_let_go()
			_sw_down = _sw_on() and _sw_hit(mb.position)
			_sw_start = mb.position
			_sw_last_x = mb.position.x
			_sw_vt.reset()
			_sw_vt.add(Time.get_ticks_usec(), mb.position)
			return
		if not _sw_down:
			return
		_sw_down = false
		if _sw_drag:
			if absf(mb.position.x - _sw_last_x) > 0.5:   # (a lift where the last move was is no new sample: a finger
				_sw_vt.add(Time.get_ticks_usec(), mb.position)   # that rested before lifting has no speed, as SheetDrag)
			_sw_let_go()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion and _sw_down:
		var vp := get_viewport()
		var mm := ev as InputEventMouseMotion
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			# (review 2026-12-04: with a mouse, a lift handled on the way (a sideways list took it) left the row
			# "down", and plain hover then started a swipe. A finger's moves always carry the left button.)
			_sw_down = false
			if _sw_drag:
				_sw_let_go()
			return
		_sw_vt.add(Time.get_ticks_usec(), mm.position)
		_sw_last_x = mm.position.x
		var travel := mm.position - _sw_start
		if not _sw_drag:
			var ax: int = Gesture.axis(travel) if _sw_pair else Gesture.page_axis(travel)   # (a still row: the pages' later takeover, Gesture.PAGE_SLOP)
			if ax == Gesture.AXIS_NONE:
				return
			_sw_down = false
			if ax != Gesture.AXIS_X or not _sw_on():
				return
			if _sw_pair:   # a pair still settling: the finger catches it where it is, either way
				if _sw_keeps(_sw_start) or not Gesture.claim(self):
					return
				_sw_down = true
				_sw_catch(mm.position)
			else:
				var dir := 1 if travel.x < 0.0 else -1
				var to := map.find(current) + dir
				var can := to >= 0 and to < cells.size()
				if not can and _sw_pager() != null:
					return   # the first / last sub-tab: this swipe is the top tabs'
				if _sw_keeps(_sw_start) or not Gesture.claim(self):
					return
				_sw_down = true
				if can:
					_sw_begin_pair(dir, int(map[to]), mm.position)
				else:
					_sw_begin_band(dir, mm.position)
		_sw_follow(mm.position.x - _sw_start.x)
		vp.set_input_as_handled()   # (the viewport read first: a page that built its row again took this one off)

# the lift was lost (Gesture.touch_ended: the last finger is up and this row still held the touch)
func gesture_lost() -> void:
	if _sw_drag:
		_sw_down = false
		_sw_let_go()

func _sw_grab() -> void:
	_sw_drag = true
	mo().stop(self, "@pill")
	mo().stop(self, "@sw")
	_sw_spring = null
	_sw_then = Callable()
	Gesture.cancel_press(get_viewport())   # the button under the finger lets go: this touch is the row's
	Haptic.grab()
	mo().tag("tab")

# no sub-tab that way and no pager around: the body alone pulls a little and springs back
func _sw_begin_band(dir: int, at: Vector2) -> void:
	_sw_grab()
	_sw_dir = dir
	_sw_edge = true
	if _sw_movers.is_empty():
		_sw_set_movers(_sw_find())
	_sw_start = at - Vector2(_sw_off, 0.0)

# toward another sub-tab: the page on show becomes its picture, the next sub-tab opens one width to the side
func _sw_begin_pair(dir: int, to_i: int, at: Vector2) -> void:
	_sw_grab()
	_sw_dir = dir
	_sw_edge = false
	_sw_unhook()
	_sw_snap_take()
	_sw_hold_on()
	_sw_pair = true
	_sw_from = current
	_sw_off = 0.0
	_sw_start = at
	_sw_open(to_i)

# while the two pages slide, the box that holds the body keeps at least its height (a page of the top tabs is as tall
# as what it holds: a shorter incoming body would shrink it and cut the outgoing picture off)
var _sw_hold: Control = null
var _sw_hold_min := 0.0
func _sw_hold_on() -> void:
	_sw_hold_off()
	var body := _sw_find()
	if body.is_empty():
		return
	var par := body[0].get_parent() as Control
	if par == null:
		return
	_sw_hold = par
	_sw_hold_min = par.custom_minimum_size.y
	par.custom_minimum_size.y = maxf(_sw_hold_min, par.size.y)

func _sw_hold_off() -> void:
	if _sw_hold != null and is_instance_valid(_sw_hold):
		_sw_hold.custom_minimum_size.y = _sw_hold_min
	_sw_hold = null

# a finger on a pair still settling: it stays where it is under the finger
func _sw_catch(at: Vector2) -> void:
	_sw_grab()
	_sw_start = at - Vector2(_sw_off, 0.0)

# open names index i the way a tap does (the page's own pick); the page's own entrance stays out, the swipe slides
# the body. A page that builds its body or its row later in this frame (a deferred pick) is caught up by
# _sw_after_tap, which runs after it.
func _sw_open(i: int) -> void:
	var keep: Array[Node] = []
	var n := get_parent()
	while n != null and keep.size() < 5:
		keep.append(n)
		n = n.get_parent()
	_sw_handing = true   # (until _sw_after_tap: a page that builds its row again later in this frame hands it on)
	UIKit.swipe_in = true   # (cleared by _sw_after_tap, after any deferred build of the page)
	tap(i)
	if _sw_pair and is_inside_tree() and not is_queued_for_deletion():   # (built at once: it waits at the side now)
		var o := _sw_off
		_sw_set_movers(_sw_find())
		_sw_paint(o)
	_sw_after_tap.call_deferred(keep)

# the sub-tab is open: the row that now shows it (this one, or the one the page built in its place) takes the swipe on
func _sw_after_tap(keep: Array[Node]) -> void:
	UIKit.swipe_in = false
	_sw_handing = false
	var st: TabStrip = self
	if not is_inside_tree() or is_queued_for_deletion():
		st = null
		for a in keep:
			if not is_instance_valid(a) or not a.is_inside_tree():
				continue
			for c in a.find_children("*", "TabStrip", true, false):
				var ts := c as TabStrip
				if ts != self and ts.style == SUB and ts.pager == null and ts.names == names and not ts.is_queued_for_deletion() and ts.is_inside_tree():
					st = ts
					break
			if st != null:
				break
		if st == null:   # (the page took its row away: nothing to slide)
			_sw_hold_off()
			_sw_forget()
			return
		st._sw_adopt(self)
		_sw_forget()
	if st._sw_pair:   # (found again: a page that built its body later in this frame has a new one)
		var o := st._sw_off
		st._sw_set_movers(st._sw_find())
		st._sw_paint(o)
	elif not st._sw_drag and st._sw_snap != null:   # (settled back: the first sub-tab is open again under its picture)
		st._sw_snap = null
		st._sw_hold_off()
		st.queue_redraw()

# a new row of the same names takes over this row's swipe (its picture, its place, its finger)
func _sw_adopt(from: TabStrip) -> void:
	mo().stop(self, "@pill")   # (its own pill glide from the tap: the swipe places the pill)
	_sw_down = from._sw_down
	_sw_drag = from._sw_drag
	_sw_start = from._sw_start
	_sw_last_x = from._sw_last_x
	_sw_vt = from._sw_vt
	_sw_dir = from._sw_dir
	_sw_edge = from._sw_edge
	_sw_off = from._sw_off
	_sw_pair = from._sw_pair
	_sw_from = from._sw_from
	_sw_snap = from._sw_snap
	_sw_snap_rel = from._sw_snap_rel
	_sw_hold = from._sw_hold
	_sw_hold_min = from._sw_hold_min
	from._sw_hold = null
	_sw_page = _sw_page_of()
	if Gesture.owned_by(from):
		Gesture.release(from)
		Gesture.claim(self)
	queue_redraw()

# the old row lets the swipe go without touching the body (its new row has it)
func _sw_forget() -> void:
	mo().stop(self, "@sw")
	_sw_spring = null
	_sw_then = Callable()
	for m in _sw_movers:
		if not is_instance_valid(m):
			continue
		var par := m.get_parent() as Container
		if par != null and par.sort_children.is_connected(_sw_resort):
			par.sort_children.disconnect(_sw_resort)
	_sw_movers = []
	_sw_drag = false
	_sw_down = false
	_sw_pair = false
	_sw_snap = null
	Gesture.release(self)

# everything back at its place at once, the sub-tab that is open now stays (a tap on the row, a row taken away)
func _sw_abort() -> void:
	mo().stop(self, "@sw")
	_sw_spring = null
	_sw_then = Callable()
	_sw_drag = false
	_sw_down = false
	_sw_pair = false
	_sw_snap = null
	_sw_hold_off()
	_sw_unhook()
	Gesture.release(self)
	queue_redraw()

func _sw_follow(dx: float) -> void:
	var w := _sw_w()
	var off := dx
	if _sw_pair:   # between the two pages it follows 1:1; past either one, a band
		var lo := minf(0.0, -float(_sw_dir) * w)
		var hi := maxf(0.0, -float(_sw_dir) * w)
		if dx < lo:
			off = lo - _sw_band(lo - dx, w)
		elif dx > hi:
			off = hi + _sw_band(dx - hi, w)
		_sw_paint(clampf(off, lo - w * SW_PULL, hi + w * SW_PULL))
		return
	off = signf(dx) * _sw_band(absf(dx), w)   # (alone: past the first / last sub-tab, a band)
	_sw_paint(clampf(off, -w, w))

func _sw_band(past: float, w: float) -> float:
	return w * SW_PULL * (1.0 - 1.0 / (past / w / SW_PULL + 1.0))

func _sw_let_go() -> void:
	_sw_drag = false
	Gesture.release(self)
	var vx := _sw_vt.velocity(Time.get_ticks_usec()).x   # (now: a finger that rested before the lift has no speed)
	if not _sw_pair:
		_sw_spring_to(0.0, MotionT.SETTLE, vx, _sw_done)
		return
	var w := _sw_w()
	var away := -float(_sw_dir)   # the sign of the offset when the pages move toward the new sub-tab
	var f := _sw_off * away / w   # 0 = the first sub-tab in place, 1 = the new one in place
	var go := f > 0.5
	if absf(vx) > SW_FLICK:
		go = signf(vx) == away
	if go:
		_sw_spring_to(away * w, MotionT.SETTLE, vx, _sw_land)
	else:
		_sw_spring_to(0.0, MotionT.SETTLE, vx, _sw_back)

func _sw_spring_to(goal: float, preset: Vector2, v: float, then: Callable) -> void:
	_sw_goal = goal
	_sw_then = then
	_sw_spring = null
	mo().stop(self, "@sw")   # (a new motion starts from where the pages are now, with the speed given)
	if is_inside_tree() and not Perf.lite():
		_sw_spring = mo().drive(self, &"sw", _sw_off, goal, preset, _sw_step)
	if _sw_spring == null:
		_sw_step(goal)
		return
	_sw_spring.v = v
	_sw_spring.eps = 0.1

func _sw_step(x: float) -> void:
	_sw_paint(x)
	if _sw_drag or not _sw_then.is_valid():
		return
	if not is_equal_approx(x, _sw_goal) or (_sw_spring != null and not _sw_spring.settled()):
		return
	_sw_spring = null
	var t := _sw_then
	_sw_then = Callable()
	t.call()

# the pages drawn `off` units from the first one's place, and the pill as far along
func _sw_paint(off: float) -> void:
	_sw_off = off
	var mx := _sw_mx()
	for m in _sw_movers:
		if is_instance_valid(m):
			m.position.x = float(m.get_meta("sw_home", 0.0)) + mx
	var w := _sw_w()
	if _sw_pair:
		var jf := map.find(_sw_from)
		if jf >= 0:
			_paint(clampf(float(jf) - off / w, 0.0, float(cells.size() - 1)))
		queue_redraw()   # (the picture moves with it)
	elif not _sw_movers.is_empty():
		var j := map.find(current)
		if j >= 0:
			_paint(clampf(float(j) - off / w, 0.0, float(cells.size() - 1)))

# where the real body is drawn from its place: alone, at the offset; in a pair, one width to the side of the picture
func _sw_mx() -> float:
	return _sw_off + (float(_sw_dir) * _sw_w() if _sw_pair else 0.0)

# the body the row moves. A container that lays it out again mid-motion (a picture loading, a row growing) puts it
# back at its place: the offset goes on again right after (sort_children comes after the container's own layout).
func _sw_set_movers(list: Array[Control]) -> void:
	_sw_unhook()
	_sw_movers = list
	for m in _sw_movers:
		m.set_meta("sw_home", m.position.x)
		m.set_meta("sub_slide", true)   # (UIKit.swap_in / slide_in leave its place alone while the row moves it)
		var par := m.get_parent() as Container
		if par != null and not par.sort_children.is_connected(_sw_resort):
			par.sort_children.connect(_sw_resort.bind(par))

func _sw_resort(par: Container) -> void:
	var mx := _sw_mx()
	for m in _sw_movers:
		if is_instance_valid(m) and m.get_parent() == par:
			m.set_meta("sw_home", m.position.x)
			m.position.x += mx

func _sw_unhook() -> void:
	for m in _sw_movers:
		if not is_instance_valid(m):
			continue
		var par := m.get_parent() as Container
		if par != null and par.sort_children.is_connected(_sw_resort):
			par.sort_children.disconnect(_sw_resort)
		if m.has_meta("sw_home"):
			m.position.x = float(m.get_meta("sw_home"))
			m.remove_meta("sw_home")
		if m.has_meta("sub_slide"):
			m.remove_meta("sub_slide")
	_sw_movers = []
	_sw_off = 0.0

# the body alone is back at its place (a band at the first / last sub-tab)
func _sw_done() -> void:
	_sw_unhook()
	if not mo().moving(self, "@pill"):
		_paint(float(map.find(current)))

# the pair settled on the new sub-tab: its body is at its place, the picture is gone
func _sw_land() -> void:
	_sw_pair = false
	_sw_snap = null
	_sw_from = -1
	_sw_hold_off()
	_sw_unhook()
	Sfx.play("tab_settle")   # (w1_motion: a named hook, silent until the sound pass makes it)
	Haptic.tick()
	_paint(float(map.find(current)))
	queue_redraw()

# the pair settled back on the first sub-tab: it opens again (the page's own pick) under its picture, which goes
# once the page has built it (_sw_after_tap)
func _sw_back() -> void:
	var back_to := _sw_from
	_sw_pair = false
	_sw_from = -1
	_sw_unhook()   # (the incoming body back at its place: the page builds the first sub-tab there)
	_paint(float(maxi(map.find(back_to), 0)))
	if back_to < 0 or back_to == current:
		_sw_snap = null
		_sw_hold_off()
		queue_redraw()
		return
	_sw_open(back_to)
	mo().stop(self, "@pill")
	_paint(float(maxi(map.find(back_to), 0)))

# the page under the row as it is on screen now, read once from the last picture (one read when a swipe starts;
# nothing in a window-less run)
func _sw_snap_take() -> void:
	_sw_snap = null
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	var r := _sw_body_rect()
	if r.size.x < 2.0 or r.size.y < 2.0:
		return
	var vp := get_viewport()
	var tex := vp.get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img == null or img.is_empty():
		return
	var vr := vp.get_visible_rect()
	var k := Vector2(float(img.get_width()) / maxf(vr.size.x, 1.0), float(img.get_height()) / maxf(vr.size.y, 1.0))
	var p0 := Vector2i(((r.position - vr.position) * k).floor())
	var p1 := Vector2i(((r.end - vr.position) * k).ceil())
	p0 = p0.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()))
	p1 = p1.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()))
	if p1.x - p0.x < 2 or p1.y - p0.y < 2:
		return
	var part := img.get_region(Rect2i(p0, p1 - p0))
	_sw_snap = ImageTexture.create_from_image(part)
	var r_px := Rect2(Vector2(p0) / k + vr.position, Vector2(p1 - p0) / k)
	_sw_snap_rel = Rect2(r_px.position - get_global_position(), r_px.size)

# where the body is on screen: under the row, inside the page and every clipping parent, inside the screen
func _sw_body_rect() -> Rect2:
	var list := _sw_find()
	if list.is_empty():
		return Rect2()
	var r := list[0].get_global_rect()
	for m in list:
		r = r.merge(m.get_global_rect())
	var gr := get_global_rect()
	var top := gr.end.y
	if r.position.y < top:
		r.size.y -= top - r.position.y
		r.position.y = top
	var lim := get_viewport().get_visible_rect()
	var pg := _sw_page_of()
	if pg != null:
		lim = lim.intersection(pg.get_global_rect())
	var n: Node = get_parent()
	while n != null:
		if n is Control and (n as Control).clip_contents:
			lim = lim.intersection((n as Control).get_global_rect())
		n = n.get_parent()
	# (the page's full width: its margins slide with it, as the top tabs' pages do)
	r.position.x = lim.position.x
	r.size.x = lim.size.x
	return r.intersection(lim)
