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

# ----------------------------------------------------------------------------------------- SUB-TAB SWIPE
# (Rudy's phone note 6, 2026-12-04: "the top tabs swipe, the sub-tabs inside do not".) A row of SUB-tabs with no
# pager of its own (the Base tab's Loadout / Buildings / Themes / Core, the Store's sections, the Forge ...) moves
# with a sideways swipe over the page under it, the way the top tabs do:
#  - the direction is decided once at Gesture.SLOP (sideways within 30 degrees); a vertical drag stays the list's;
#  - a sideways list inside the page (KineticScroll) is deeper, so it takes the swipe first while it can still move
#    and hands it on at its end; a slider or a text field keeps its touch;
#  - what sits under the row (the page's body: the controls after the row in its box, or after the box that holds
#    it) follows the finger 1:1 and the pill follows it; on release over SW_FLICK, or past half the width, the body
#    goes on out with the finger's speed (SETTLE), the next sub-tab opens (the page's own pick, as a tap does) and
#    its body comes in from the other side (SPATIAL); otherwise it springs back (SETTLE);
#  - at the first / last sub-tab a swipe that way is the top tabs' (the TabPager around the page takes it); with no
#    pager around, it rubber-bands and springs back.
const SW_FLICK := 400.0       # u/s (= TabPager.FLICK)
const SW_PULL := 0.18         # how far past the first / last sub-tab a finger can pull (of the width)
const SW_PAST := 1.35         # a body going out is aimed this far (of the width): it crosses the side at speed
var swipe := true
var _sw_down := false
var _sw_drag := false
var _sw_start := Vector2.ZERO
var _sw_last_x := 0.0         # the finger's last move (a lift there adds no speed sample)
var _sw_vt := VelocityTracker.new()
var _sw_dir := 0              # +1 = toward the next sub-tab (the finger goes left), -1 = the previous one
var _sw_edge := false         # no sub-tab that way and no pager around: a rubber band
var _sw_off := 0.0            # where the body is drawn, in units from its place
var _sw_movers: Array[Control] = []
var _sw_spring: MSpring = null
var _sw_goal := 0.0
var _sw_then := Callable()    # what happens when the spring arrives
var _sw_arriving := false     # the new body coming in: the pill stays on its tab

# a row taken off the page mid-slide (the page built its row again: a red dot changed) leaves the body at its place
func _exit_tree() -> void:
	if not _sw_movers.is_empty():
		if OS.is_debug_build() and OS.get_environment("SW_DIAG") == "1":
			print("TabStrip: row left mid-slide (arriving %s, off %.1f)" % [str(_sw_arriving), _sw_off])
		_sw_drag = false
		_sw_then = Callable()
		_sw_arriving = false
		_sw_unhook()

func _sw_on() -> bool:
	return style == SUB and swipe and pager == null and cells.size() >= 2 and is_visible_in_tree()

func _sw_w() -> float:
	return maxf(get_viewport_rect().size.x if is_inside_tree() else size.x, 1.0)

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
			if after and c is Control and (c as Control).visible:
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

# the page the row is on: the tab pager's page, else the list it is on (null: the screen)
var _sw_page: Control = null
func _sw_page_of() -> Control:
	var n: Node = get_parent()
	while n != null:
		if n is TabPager or n is KineticScroll:
			return n as Control
		n = n.get_parent()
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
		var mm := ev as InputEventMouseMotion
		_sw_vt.add(Time.get_ticks_usec(), mm.position)
		_sw_last_x = mm.position.x
		var travel := mm.position - _sw_start
		if not _sw_drag:
			var ax := Gesture.axis(travel)
			if ax == Gesture.AXIS_NONE:
				return
			_sw_down = false
			if ax != Gesture.AXIS_X or not _sw_on():
				return
			var dir := 1 if travel.x < 0.0 else -1
			var to := map.find(current) + dir
			var can := to >= 0 and to < cells.size()
			if not can and _sw_pager() != null:
				return   # the first / last sub-tab: this swipe is the top tabs'
			if _sw_keeps(_sw_start) or not Gesture.claim(self):
				return
			_sw_down = true
			_sw_begin(dir, not can, mm.position)
		_sw_follow(mm.position.x - _sw_start.x)
		get_viewport().set_input_as_handled()

# the lift was lost (Gesture.touch_ended: the last finger is up and this row still held the touch)
func gesture_lost() -> void:
	if _sw_drag:
		_sw_down = false
		_sw_let_go()

func _sw_begin(dir: int, edge: bool, at: Vector2) -> void:
	_sw_drag = true
	_sw_dir = dir
	_sw_edge = edge
	_sw_arriving = false
	mo().stop(self, "@pill")
	mo().stop(self, "@sw")
	_sw_spring = null
	_sw_then = Callable()
	if _sw_movers.is_empty():
		_sw_set_movers(_sw_find())
	_sw_start = at - Vector2(_sw_off, 0.0)   # (caught mid-spring: the body stays under the finger, no jump)
	Gesture.cancel_press(get_viewport())   # the button under the finger lets go: this touch is the row's
	Haptic.grab()
	mo().tag("tab")

func _sw_follow(dx: float) -> void:
	var w := _sw_w()
	var off := dx
	if _sw_edge or signf(dx) == float(_sw_dir):   # past the first / last, or back past where it started: a band
		var pull := absf(dx) / w
		off = signf(dx) * w * SW_PULL * (1.0 - 1.0 / (pull / SW_PULL + 1.0))
	_sw_paint(clampf(off, -w, w))

func _sw_let_go() -> void:
	_sw_drag = false
	Gesture.release(self)
	var w := _sw_w()
	var vx := _sw_vt.velocity(Time.get_ticks_usec()).x   # (now: a finger that rested before the lift has no speed)
	var to := map.find(current) + _sw_dir
	var go := false
	if not _sw_edge and to >= 0 and to < cells.size():
		var away := -float(_sw_dir)   # the sign of the offset when the body goes toward that sub-tab
		if absf(vx) > SW_FLICK:
			go = signf(vx) == away
		else:
			go = _sw_off * away > w * 0.5
	if go:
		_sw_spring_to(-float(_sw_dir) * w * SW_PAST, MotionT.SETTLE, vx, _sw_switch.bind(int(map[to]), _sw_dir, vx))
	else:
		_sw_spring_to(0.0, MotionT.SETTLE, vx, _sw_done)

func _sw_spring_to(goal: float, preset: Vector2, v: float, then: Callable) -> void:
	_sw_goal = goal
	_sw_then = then
	_sw_spring = null
	mo().stop(self, "@sw")   # (a new motion starts from where the body is now, with the speed given)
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
	if _sw_goal != 0.0:
		if absf(x) < _sw_w() - 1.0:   # (going out: aimed past the side, it is out the moment it crosses it, no slow creep)
			return
	elif not is_equal_approx(x, 0.0) or (_sw_spring != null and not _sw_spring.settled()):
		return
	_sw_spring = null
	var t := _sw_then
	_sw_then = Callable()
	if t.is_valid():
		t.call()

# the body drawn `off` units from its place, and the pill as far along
func _sw_paint(off: float) -> void:
	_sw_off = off
	for m in _sw_movers:
		if is_instance_valid(m):
			m.position.x = float(m.get_meta("sw_home", 0.0)) + off
	var j := map.find(current)
	if j >= 0 and not _sw_movers.is_empty() and not _sw_arriving:
		_paint(clampf(float(j) - off / _sw_w(), 0.0, float(cells.size() - 1)))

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
	for m in _sw_movers:
		if is_instance_valid(m) and m.get_parent() == par:
			m.set_meta("sw_home", m.position.x)
			m.position.x += _sw_off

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

# back at its place (a swipe that did not go, or the new body in)
func _sw_done() -> void:
	_sw_arriving = false
	_sw_unhook()
	if not mo().moving(self, "@pill"):
		_paint(float(map.find(current)))

# the body is out: the next sub-tab opens (the page's own pick, exactly as a tap) and its body comes in from the
# other side; a page that builds its row again on a pick hands the arrival to the new row
func _sw_switch(to_i: int, dir: int, v: float) -> void:
	var keep: Array[Node] = []
	var n := get_parent()
	while n != null and keep.size() < 4:
		keep.append(n)
		n = n.get_parent()
	_sw_unhook()
	Haptic.tick()
	UIKit.swipe_in = true   # (the page's own entrance stays out: the body slides in whole)
	tap(to_i)
	UIKit.swipe_in = false
	var st: TabStrip = self
	if not is_inside_tree() or is_queued_for_deletion():
		st = null
		for a in keep:
			if not is_instance_valid(a) or not a.is_inside_tree():
				continue
			for c in a.find_children("*", "TabStrip", true, false):
				var ts := c as TabStrip
				if ts != self and ts.style == SUB and ts.pager == null and ts.names == names and not ts.is_queued_for_deletion():
					st = ts
					break
			if st != null:
				break
	if st != null:
		st._sw_arrive(dir, v)

func _sw_arrive(dir: int, v: float) -> void:
	_sw_arriving = true
	_sw_set_movers(_sw_find())
	_sw_paint(float(dir) * _sw_w())
	if mo().reduced:
		_sw_done()
		return
	_sw_spring_to(0.0, MotionT.SPATIAL, v, _sw_done)
