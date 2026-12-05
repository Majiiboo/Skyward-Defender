class_name KineticScroll
extends Control
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node through UIKit.mo())

# THE HOUSE LIST (MOTION-STANDARD.md 2.3 "Scroll" and 3.3, phase 3). It replaces every ScrollContainer in the menus.
# It is NOT a ScrollContainer: one content child sits under a Node2D "mover" (Node2D positions are not snapped to
# whole canvas units, so the list moves by screen pixels, not 2.25-pixel steps), the list clips it and moves it.
#  - The finger: read in _input (before any control). Nothing is taken before Gesture.SLOP; the direction is decided
#    once there (Gesture.axis: sideways only within 30 degrees of horizontal). The deepest list that can still move
#    that way claims the touch (Gesture.claim); at its end it hands the rest to the list around it (or, for a sheet's
#    list at its top, to the sheet: hand_top). Claiming tells the control under the finger it left (Gesture.
#    cancel_press): a button never fires after its touch became a scroll. Then the list follows the finger 1:1 in
#    float units.
#  - The release speed comes from a VelocityTracker (least squares over the last 100 ms, 0 when the finger rested).
#  - The FLING is analytic: y(t) = y0 + v0 * TAU * (1 - exp(-t / TAU)), so it glides v0 * TAU in all and never ends
#    with a jolt (it stops when what is left is under half a screen pixel). Speeds under V_MIN do not fling, over
#    V_MAX are capped. The same at every frame rate.
#  - EDGES: a list stretches (One UI / Android 12+: the content scales along the axis up to 1 + STRETCH_MAX,
#    anchored at the pulled edge); a map (edge_mode 1) rubber-bands by moving. The pull meets a growing resistance
#    (resist()); a fling into an edge is absorbed into it (an EDGE spring starting at the fling's speed); the release
#    springs back with EDGE.
#  - CATCH: a touch on a list moving faster than CATCH_V, or on a stretched edge, only catches it (Gesture.catch):
#    the touch is marked handled, nothing under the finger sees it (no button, no stage, no platform), and the list
#    is held under the finger from there.
#  - A thin overlay bar (3 u, TEXT at 35 %, 3 u from the edge, at least 32 u long) fades in while it moves (FADE) and
#    out 0.6 s after it stops (FADE_SLOW). It takes no layout room.
#  - Code jumps: scroll_to(y) glides with EDGE (any touch stops it and takes its speed); follow(target) keeps a moving
#    thing in view (the Expedition hero's hop); ensure_visible(control).
#  - remember(key): ScrollMemory puts the list back where it was before its first picture, and keeps where it rests.
#    Content that changes height keeps the top visible row in place (the anchor-row rule); keep_across_refill() holds
#    the position across a clear-and-refill.
#  - scroll_vertical / scroll_horizontal: the old ScrollContainer reads keep working (get = the offset rounded, set =
#    a jump), so a page can move over one line at a time.
# Use:
#   var ks := KineticScroll.new()
#   ks.set_content(list)          (or add_child(list): the list is adopted under the mover at the end of the frame)

signal scroll_started
signal scroll_ended

const SLOP := Gesture.SLOP         # the only tap-or-drag threshold in the game
const TAU := 0.32                  # fling time constant: glide distance = v0 x TAU
const V_MIN := 60.0                # u/s: slower releases do not fling
const V_MAX := 8000.0
const CATCH_V := 80.0              # a touch on a list moving faster than this only catches it
const STRETCH_MAX := 0.06          # the most an edge stretches (lists) / the furthest a map band moves, x the view length
const BAR_W := 3.0
const BAR_GAP := 3.0
const BAR_MIN := 32.0
const BAR_ALPHA := 0.35
const BAR_HIDE_S := 0.6
const WHEEL_STEP := 90.0           # PC mouse wheel (tests and the editor)
const WANT_MS := 900               # a remembered / held place waits this long for the content to grow tall enough

enum { IDLE, DOWN, DRAG, PASSED }

@export var horizontal := false
@export var edge_mode := 0         # 0 stretch (lists), 1 rubber band (maps)
var show_bar := true
var hand_top := false              # a sheet's list: a pull down at its top belongs to the sheet (SheetDrag)
var content: Control = null

var scroll_y: float:               # the float offset (get = where it is; set = a jump)
	get:
		return _y
	set(v):
		scroll_to(v, false)
var scroll_vertical: int:          # compatibility shim for old code: get = the offset rounded, set = a jump
	get:
		return 0 if horizontal else roundi(_y)
	set(v):
		if not horizontal:
			scroll_to(float(v), false)
var scroll_horizontal: int:
	get:
		return roundi(_y) if horizontal else 0
	set(v):
		if horizontal:
			scroll_to(float(v), false)

var _mover: Node2D
var _bar: Control
var _y := 0.0                      # the offset along the axis (0 .. max_scroll)
var _over := 0.0                   # past an edge: < 0 before the start, > 0 past the end (u of visible pull)
var _state := IDLE
var _start := Vector2.ZERO
var _last := Vector2.ZERO
var _vt := VelocityTracker.new()
var _caught := false               # this touch caught a moving list
var _dragged := false              # this touch scrolled it
var _flinging := false
var _f_t := 0.0
var _f_y0 := 0.0
var _f_v0 := 0.0
var _follow: Callable = Callable()
var _active := false               # something moves (drag, fling, spring, follow)
var _held := false                 # Motion.hold while moving or the bar is still up
var _bar_wait := 0.0
var _bar_on := false
var _want := -1.0                  # a place waiting for the content to be tall enough (remember, keep_across_refill)
var _want_until := 0
var _mem_key := ""
var _layout_queued := false
var _anchor: Control = null
var _anchor_at := 0.0
var _lay := {}                     # content child id -> its place along the axis after the last sort
var _last_cmin := Vector2(-1, -1)

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS
	_mover = Node2D.new()
	_mover.name = "Mover"
	add_child(_mover)
	_bar = Control.new()
	_bar.name = "Bar"
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.modulate.a = 0.0
	_bar.visible = false
	_bar.draw.connect(_draw_bar)
	add_child(_bar)
	child_entered_tree.connect(_on_child)
	set_process(false)

static func mo() -> MotionT:
	return UIKit.mo()

# the one content child (a VBox, a grid, a map ...): sized by the list, moved by the mover
func set_content(c: Control) -> void:
	if c == content:
		return
	if content != null and is_instance_valid(content):
		_unhook(content)
		if content.get_parent() == _mover:
			_mover.remove_child(content)
	content = c
	_lay.clear()
	if c == null:
		_queue_layout()
		return
	if c.get_parent() != null:
		c.get_parent().remove_child(c)
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.position = Vector2.ZERO
	_mover.add_child(c)
	c.minimum_size_changed.connect(_on_content_min)
	if c is Container:
		(c as Container).pre_sort_children.connect(_anchor_pick)
		(c as Container).sort_children.connect(_anchor_fix)
	_sync_theme()
	_last_cmin = Vector2(-1, -1)
	update_minimum_size()
	_queue_layout()

func _unhook(c: Control) -> void:
	if c.minimum_size_changed.is_connected(_on_content_min):
		c.minimum_size_changed.disconnect(_on_content_min)
	if c is Container:
		var ct := c as Container
		if ct.pre_sort_children.is_connected(_anchor_pick):
			ct.pre_sort_children.disconnect(_anchor_pick)
		if ct.sort_children.is_connected(_anchor_fix):
			ct.sort_children.disconnect(_anchor_fix)

# a Control added straight to the list (old code: scroll.add_child(list)) becomes its content at the end of the frame
func _on_child(n: Node) -> void:
	if n == _mover or n == _bar or not (n is Control):
		return
	_adopt_child.call_deferred(weakref(n))

func _adopt_child(w: WeakRef) -> void:
	var n := w.get_ref() as Control
	if n != null and n.get_parent() == self and n != _bar:
		set_content(n)

# the list that holds node n (n itself when it is one), null when none
static func of(n: Node) -> KineticScroll:
	while n != null:
		if n is KineticScroll:
			return n as KineticScroll
		n = n.get_parent()
	return null

# ------------------------------------------------------------------------------------------------ sizes and layout

func _along(v: Vector2) -> float:
	return v.x if horizontal else v.y

func view_len() -> float:
	return size.x if horizontal else size.y

func content_len() -> float:
	if content == null or not is_instance_valid(content):
		return 0.0
	return _along(content.size)

func max_scroll() -> float:
	return maxf(content_len() - view_len(), 0.0)

func _get_minimum_size() -> Vector2:
	if content == null or not is_instance_valid(content):
		return Vector2.ZERO
	var cm := content.get_combined_minimum_size()
	return Vector2(0.0, cm.y) if horizontal else Vector2(cm.x, 0.0)

func _on_content_min() -> void:
	update_minimum_size()
	_queue_layout()

func _queue_layout() -> void:
	if _layout_queued:
		return
	_layout_queued = true
	_layout.call_deferred()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			_queue_layout()
		NOTIFICATION_ENTER_TREE, NOTIFICATION_THEME_CHANGED:
			_sync_theme()
		NOTIFICATION_EXIT_TREE:
			_keep_place()
			if _held:
				_held = false
				mo().release(self)
			_state = IDLE
		NOTIFICATION_VISIBILITY_CHANGED:
			if not is_visible_in_tree() and _state != IDLE:
				if Gesture.owned_by(self):
					Gesture.release(self)
				_state = IDLE

# the content's size: across the axis it fills the list; along it, its own minimum (at least the view when it asks
# to EXPAND), as ScrollContainer did
func _layout() -> void:
	_layout_queued = false
	if content == null or not is_instance_valid(content):
		_apply()
		return
	var cm := content.get_combined_minimum_size()
	if cm != _last_cmin:
		_last_cmin = cm
		update_minimum_size()
	var cs := Vector2.ZERO
	if horizontal:
		cs.x = maxf(cm.x, size.x) if content.size_flags_horizontal & Control.SIZE_EXPAND else cm.x
		cs.y = maxf(cm.y, size.y) if content.size_flags_vertical & Control.SIZE_FILL else cm.y
	else:
		cs.x = maxf(cm.x, size.x) if content.size_flags_horizontal & Control.SIZE_FILL else cm.x
		cs.y = maxf(cm.y, size.y) if content.size_flags_vertical & Control.SIZE_EXPAND else cm.y
	# across the axis, content that does not fill sits as its flags say (centred, or at the end)
	var cross_flags := content.size_flags_vertical if horizontal else content.size_flags_horizontal
	var room := (size.y - cs.y) if horizontal else (size.x - cs.x)
	var off := 0.0
	if not (cross_flags & Control.SIZE_FILL) and room > 0.0:
		off = roundf(room * 0.5) if cross_flags & Control.SIZE_SHRINK_CENTER else (room if cross_flags & Control.SIZE_SHRINK_END else 0.0)
	var cp := Vector2(0.0, off) if horizontal else Vector2(off, 0.0)
	if content.position != cp:
		content.position = cp
	if content.size != cs:
		content.size = cs
	_clamp()
	_apply()

func _clamp() -> void:
	var m := max_scroll()
	if _flinging or _state == DRAG or mo() != null and mo().moving(self, "@scroll"):
		return   # (the finger or a glide owns the place: a waiting place never pulls the list from under them; a glide
		# that crosses the new end is turned into the edge by its own step)
	if _want >= 0.0:
		if not is_visible_in_tree():   # (a tab page built later, hidden till then: the wait starts when it shows)
			_want_until = maxi(_want_until, Time.get_ticks_msec() + WANT_MS)
		if Time.get_ticks_msec() > _want_until:
			_want = -1.0
		else:
			_y = minf(_want, m)
			if m + 0.5 >= _want:
				_want = -1.0
			return
	_y = clampf(_y, 0.0, m)

# screen pixels per canvas unit (the S25 at 480 u wide: about 2.25)
func _px() -> float:
	if not is_inside_tree():
		return 1.0
	return maxf(get_viewport().get_final_transform().get_scale().y, 0.01)

# put the content where the offset says (and the stretch, and the bar)
func _apply() -> void:
	if _mover == null:
		return
	var vl := view_len()
	var m := max_scroll()
	var y := clampf(_y, 0.0, m)
	var mx := STRETCH_MAX * maxf(vl, 1.0)
	var o := clampf(_over, -mx, mx)
	var pos := -y
	var sc := 1.0
	if absf(o) > 0.001:
		if edge_mode == 0:
			sc = 1.0 + absf(o) / maxf(vl, 1.0)   # at most 1 + STRETCH_MAX
			var anchor := 0.0 if o < 0.0 else vl
			pos = anchor - sc * (anchor + y)
		else:
			pos = -(y + o)
	else:
		var px := _px()
		pos = roundf(pos * px) / px   # on screen pixels (text stays crisp), never whole canvas units
	if horizontal:
		_mover.position = Vector2(pos, 0.0)
		_mover.scale = Vector2(sc, 1.0)
	else:
		_mover.position = Vector2(0.0, pos)
		_mover.scale = Vector2(1.0, sc)
	_place_bar(y, m, o)

# ------------------------------------------------------------------------------------------------ the edge maths

# the pull past an edge with resistance: `over` (u of visible pull, signed) plus a finger step `d`. Pulling further
# meets (1 - |over| / mx)^2 of the step, so it never reaches mx; easing back is 1:1.
static func resist(over: float, d: float, mx: float) -> float:
	if mx <= 0.0:
		return 0.0
	if absf(over) < 0.0001 or signf(d) == signf(over):
		var f := 1.0 - minf(absf(over) / mx, 1.0)
		return clampf(over + d * f * f, -mx * 0.999, mx * 0.999)
	return over + d

# how far a fling glides in all, and after t seconds (the analytic fling)
static func fling_total(v0: float) -> float:
	return v0 * TAU

static func fling_at(v0: float, t: float) -> float:
	return v0 * TAU * (1.0 - exp(-t / TAU))

# ------------------------------------------------------------------------------------------------ the finger

func _input(ev: InputEvent) -> void:
	if Gesture.sending():
		return
	# the screen touch itself (Godot 4.7's buttons answer it too): while this list holds the touch (a scroll or a
	# catch) nothing under the finger sees it. The mouse event made from a touch comes first, so the list has
	# already decided when the touch arrives.
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		if _state == DRAG and Gesture.owned_by(self) and is_inside_tree():
			if mo() != null:
				mo()._input(ev)   # (Motion runs last and would not see a handled touch: its finger count and timing)
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_down(mb.position)
			else:
				_up(mb.position)
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT):
			_wheel(mb)
		return
	if ev is InputEventMouseMotion and (_state == DOWN or _state == DRAG):
		if ((ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			# (overnight review 2026-12-05, as TabPager and TabStrip): with a mouse, a lift handled on the way (a
			# drawer took the drag) left the list "down", and plain hover then scrolled it. A finger's moves always
			# carry the left button. The lost lift lets go where the finger last was.
			if _state == DRAG:
				_up(_last)
			else:
				_state = IDLE
			return
		_move((ev as InputEventMouseMotion).position)

# is the point on this list, on screen, with nothing over it (a sheet, a Moment, a pod opening)?
func _hit(p: Vector2) -> bool:
	if not is_visible_in_tree() or content == null:
		return false
	var n: Node = self
	while n != null:   # inside every clipping parent too (a list scrolled partly out of the list around it)
		if n is Control and (n == self or (n as Control).clip_contents) and not (n as Control).get_global_rect().has_point(p):
			return false
		n = n.get_parent()
	if is_inside_tree():
		for c in get_tree().get_nodes_in_group("sheet_cover"):
			var ci := c as CanvasItem
			if ci != null and ci.is_visible_in_tree() and not ci.is_queued_for_deletion() and not ci.is_ancestor_of(self):
				return false
	var top := SheetDrag.top_layer()
	if top != null and not top.is_ancestor_of(self):
		return false
	return true

# something drawn over the list takes a touch there (the bottom bar over a page's list, a guide's card): looked at
# only when a touch would CATCH the list (a press is not seen by the GUI yet when the list decides that)
func _above_at(p: Vector2) -> bool:
	var n: Node = self
	while n.get_parent() != null:
		var par := n.get_parent()
		var after := false
		for c in par.get_children():
			if c == n:
				after = true
				continue
			if not after or not (c is CanvasItem) or not (c as CanvasItem).is_visible_in_tree():
				continue
			if c is Control and _takes(c as Control, p):
				return true
			for d in c.find_children("*", "Control", true, false):
				if _takes(d as Control, p):
					return true
		n = par
	return false

static func _takes(c: Control, p: Vector2) -> bool:
	return c.mouse_filter != Control.MOUSE_FILTER_IGNORE and c.is_visible_in_tree() and c.get_global_rect().has_point(p)

# the control the touch went to is ours (read at SLOP: by then the GUI has seen the press)
# (overnight review 2026-12-05, as TabPager._covered and TabStrip._sw_keeps): on a phone the hover moves only with
# drag events that reach the GUI, so it can be left from an EARLIER touch (the bar button tapped a moment ago, a row
# of a list scrolled before a pop-up opened). A hover that does not hold the point this touch landed on says
# nothing about it; and even one that does may be stale, so what is drawn over the list there (a UIKit.dialog's
# layer, a guide's card) is looked at too, the way the GUI itself picks (tree order).
func _ours_now() -> bool:
	if not is_inside_tree():
		return true
	var hov := get_viewport().gui_get_hovered_control()
	if hov != null and not hov.get_global_rect().has_point(_start):
		hov = null
	if hov != null and not (hov == self or is_ancestor_of(hov)):
		return false
	return not _above_at(_start)

func _now_us() -> int:
	return Time.get_ticks_usec()

func _down(p: Vector2) -> void:
	_state = IDLE
	_caught = false
	_dragged = false
	if not _hit(p):
		return
	_want = -1.0   # (the finger is on the list: from here the place is where the user puts it, not a waiting one)
	var v := speed()
	var stretched := absf(_over) > 0.5
	if absf(v) > 0.01 or stretched or _follow.is_valid() or _flinging:
		if _above_at(p):
			return   # (the touch is for what is drawn over the list there: the list keeps moving)
		_stop_motion()
	_vt.reset()
	_vt.add(_now_us(), p)
	_start = p
	_last = p
	if (absf(v) > CATCH_V or stretched) and Gesture.claim(self):
		# CATCH: this touch only stops the list (nothing under the finger sees it); it holds the list from here
		_caught = true
		_dragged = true
		_state = DRAG
		Gesture.catch(get_viewport())
		_begin_active()
		scroll_started.emit()
		return
	_state = DOWN

func _move(p: Vector2) -> void:
	if _state == DOWN:
		_vt.add(_now_us(), p)
		var travel := p - _start
		var ax := Gesture.axis(travel)
		if ax == Gesture.AXIS_NONE:
			return
		var mine := Gesture.AXIS_X if horizontal else Gesture.AXIS_Y
		if ax != mine or not _wants(-_along(travel)) or not _ours_now() or not Gesture.claim(self):
			_state = PASSED
			return
		_state = DRAG
		_dragged = true
		_want = -1.0
		_last = p
		Gesture.cancel_press(get_viewport())   # the button or row under the finger lets go: this touch is a scroll
		_begin_active()
		scroll_started.emit()
		# the travel past SLOP moves the list on this very event (the answer is on the next picture; the first
		# SLOP of travel only decided what the touch is, as on Android)
		var along := _along(travel)
		var past := absf(along) - SLOP
		if past > 0.0:
			_drag_by(-signf(along) * past)
		if _state == DRAG:
			get_viewport().set_input_as_handled()
		return
	if _state == DRAG:
		_vt.add(_now_us(), p)
		var d := -_along(p - _last)
		_last = p
		_drag_by(d)
		if _state == DRAG and is_inside_tree():
			get_viewport().set_input_as_handled()

func _up(p: Vector2) -> void:
	var was := _state
	_state = IDLE
	if was != DRAG:
		return
	_vt.add(_now_us(), p)
	var v := -_along(_vt.velocity())
	if Gesture.owned_by(self):
		Gesture.release(self)
	if is_inside_tree():
		get_viewport().set_input_as_handled()
	_let_go(v)

# does this list want a drag going `dir` (> 0 = toward its end)? It does when it can move that way; at its end it
# leaves it to the list (or pager, or sheet) around it, and when nothing around can take it, it stretches.
func _wants(dir: float) -> bool:
	var m := max_scroll()
	if m <= 0.5:
		return false
	if (dir > 0.0 and _y < m - 0.5) or (dir < 0.0 and _y > 0.5):
		return true
	if hand_top and not horizontal and dir < 0.0:
		return false
	return _outer() == null

# the list (or for a sideways list, the tab pager) around this one that moves the same way
func _outer() -> Node:
	var n := get_parent()
	while n != null:
		if n is KineticScroll and (n as KineticScroll).horizontal == horizontal and (n as KineticScroll).max_scroll() > 0.5:
			return n
		if horizontal and n is TabPager:
			return n
		n = n.get_parent()
	return null

func _drag_by(d: float) -> void:
	var m := max_scroll()
	var mx := STRETCH_MAX * maxf(view_len(), 1.0)
	if absf(_over) > 0.0001:
		if signf(d) == signf(_over):
			_over = resist(_over, d, mx)
			_apply()
			return
		var no := _over + d
		if signf(no) == signf(_over):
			_over = no
			_apply()
			return
		d = no   # eased back over the edge: the rest scrolls
		_over = 0.0
	var ny := _y + d
	if ny < 0.0:
		_y = 0.0
		_edge(ny, mx)
	elif ny > m:
		_y = m
		_edge(ny - m, mx)
	else:
		_y = ny
	_apply()

# the finger pushed `left` past an edge
func _edge(left: float, mx: float) -> void:
	if _state == DRAG and hand_top and not horizontal and left < 0.0 and not _caught:
		# a sheet's list at its top: the rest of this pull is the sheet's (SheetDrag takes it after its own SLOP)
		_state = PASSED
		if Gesture.owned_by(self):
			Gesture.release(self)
		return
	var outer := _outer()
	if _state == DRAG and outer is KineticScroll:
		_state = PASSED
		if Gesture.owned_by(self):
			Gesture.release(self)
		(outer as KineticScroll)._adopt(_last, left)
		return
	_over = resist(_over, left, mx)

# a list inside this one reached its end: this one takes the touch from here
func _adopt(at: Vector2, left: float) -> void:
	if not Gesture.claim(self):
		return
	_stop_motion()
	_state = DRAG
	_dragged = true
	_last = at
	_vt.reset()
	_vt.add(_now_us(), at)
	_begin_active()
	scroll_started.emit()
	_drag_by(left)

func _let_go(v: float) -> void:
	v = clampf(v, -V_MAX, V_MAX)
	if absf(_over) > 0.0001:
		if absf(v) >= V_MIN and signf(v) != signf(_over) and max_scroll() > 0.5:
			# a flick back toward the content from inside a stretch: the stretch springs home from rest and the
			# flick glides the list (handed to the edge spring it would overshoot past 0 and stretch the far edge)
			_spring_over(0.0)
			fling(v)
		else:
			_spring_over(v)
	elif absf(v) >= V_MIN and max_scroll() > 0.5:
		fling(v)

func _wheel(mb: InputEventMouseButton) -> void:
	if not _hit(mb.position) or max_scroll() <= 0.5:
		return
	var dir := 0.0
	if horizontal:
		dir = -1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
	else:
		if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			return
		dir = -1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
	var from := _goal if mo() != null and mo().moving(self, "@scroll") else _y
	scroll_to(from + dir * WHEEL_STEP * maxf(mb.factor, 1.0))
	get_viewport().set_input_as_handled()

# ------------------------------------------------------------------------------------------------ motion

# the list's speed now (u/s along its axis): a fling, a scroll_to glide or an edge spring
func speed() -> float:
	if _flinging:
		return _f_v0 * exp(-_f_t / TAU)
	if mo() == null:
		return 0.0
	if mo().moving(self, "@scroll"):
		return float(mo().velocity(self, "@scroll"))
	if mo().moving(self, "@over"):
		return float(mo().velocity(self, "@over"))
	return 0.0

func moving() -> bool:
	return _active

# stop every motion where it is (a touch, a jump)
func _stop_motion() -> void:
	_flinging = false
	_follow = Callable()
	if mo() != null:
		mo().stop(self, "@scroll")
		mo().stop(self, "@over")
	_want = -1.0

# a fling with speed v (u/s along the axis, > 0 toward the end)
func fling(v: float) -> void:
	v = clampf(v, -V_MAX, V_MAX)
	if absf(v) < V_MIN:
		return
	_flinging = true
	_f_t = 0.0
	_f_y0 = _y
	_f_v0 = v
	_begin_active()

func _fling_step(dt: float) -> void:
	_f_t += dt
	var e := exp(-_f_t / TAU)
	var y := _f_y0 + _f_v0 * TAU * (1.0 - e)
	var v := _f_v0 * e
	var m := max_scroll()
	if y < 0.0 or y > m:
		# into an edge: the speed at that moment is absorbed into the stretch (or the map's band)
		_flinging = false
		_y = clampf(y, 0.0, m)
		_over = 0.0
		_spring_over(v)
		_apply()
		return
	_y = y
	if absf(_f_v0 * TAU * e) < 0.5 / _px():   # less than half a screen pixel left
		_flinging = false
		_y = clampf(_f_y0 + _f_v0 * TAU, 0.0, m)
	_apply()

# the stretch / band goes back with EDGE, starting at speed v
func _spring_over(v: float) -> void:
	if mo() == null:
		_over = 0.0
		_apply()
		return
	_over_sign = signf(_over)
	var s := mo().drive(self, &"over", _over, 0.0, MotionT.EDGE, _paint_over)
	if s != null:
		s.x = _over
		s.v = v
	_begin_active()

var _over_sign := 0.0   # the side the stretch springs home from: it never crosses to the other edge
func _paint_over(x: float) -> void:
	if _over_sign != 0.0 and signf(x) == -_over_sign:
		x = 0.0   # (home: an overshoot would stretch the far edge for a moment)
	_over = x
	_apply()

func _paint_scroll(x: float) -> void:
	_y = clampf(x, 0.0, max_scroll())
	_apply()

# a code jump: glide to y with EDGE (any touch stops it and takes its speed), or jump when animated is false
func scroll_to(y: float, animated := true) -> void:
	var m := max_scroll()
	var t := clampf(y, 0.0, m)
	if not animated or not is_inside_tree() or mo() == null or mo().reduced:
		_stop_motion()
		_over = 0.0
		_y = t
		if y > m + 0.5:   # (not laid out tall enough yet: the place waits for the content)
			_want = y
			_want_until = Time.get_ticks_msec() + WANT_MS
		_apply()
		_keep_place()
		return
	# a glide already running is RETARGETED (it keeps its speed); a fling, a follow or a stretch stop where they are
	_flinging = false
	_follow = Callable()
	_want = -1.0
	if absf(_over) > 0.0001:
		mo().stop(self, "@over")
		_over = 0.0
	_drive_to(t)

var _goal := 0.0   # where the scroll_to glide is going
func _drive_to(t: float) -> void:
	_goal = t
	mo().drive(self, &"scroll", _y, t, MotionT.EDGE, _paint_scroll)
	_begin_active()

# keep a moving thing in view: target.call() gives the offset wanted (the Expedition hero's hop). Callable() ends it;
# the glide then settles on the last place. Any touch ends it too.
func follow(target: Callable) -> void:
	_follow = target
	if target.is_valid():
		_begin_active()

func _follow_step() -> void:
	var t: Variant = _follow.call()
	if typeof(t) != TYPE_FLOAT and typeof(t) != TYPE_INT:
		_follow = Callable()
		return
	_drive_to(clampf(float(t), 0.0, max_scroll()))

# scroll the least that shows control c (with a margin)
func ensure_visible(c: Control, margin: float = 12.0, animated := true) -> void:
	if c == null or content == null or not content.is_ancestor_of(c):
		return
	var at := content.get_global_transform().affine_inverse() * c.get_global_rect().position
	var a0 := _along(at)
	var a1 := a0 + _along(c.size)
	var vl := view_len()
	if a0 - margin < _y:
		scroll_to(a0 - margin, animated)
	elif a1 + margin > _y + vl:
		scroll_to(a1 + margin - vl, animated)

# put the list back where it was (ScrollMemory) before its first picture, and keep where it rests
func remember(key: String) -> void:
	if _mem_key != "" and _mem_key != key:   # (a sub-tab switch: the old key keeps where it was)
		_keep_place()
	elif _mem_key == key:
		return
	_mem_key = key
	var at := ScrollMemory.at(key)
	if _active:
		_stop_motion()
	_over = 0.0
	_y = maxf(at, 0.0)   # (never seen: from its top)
	if at > 0.0:
		_want = at
		_want_until = Time.get_ticks_msec() + WANT_MS
	_apply()
	_queue_layout()

# (where it is; a place still waiting for content only while the list is not on show, i.e. the content may not have
# been laid out yet: on show, a waiting place that was never reached is not where the user left the list)
func _keep_place() -> void:
	if _mem_key != "":
		ScrollMemory.put(_mem_key, _want if _want >= 0.0 and not is_visible_in_tree() else _y)

# the list now shows another tab's (or sub-tab's) content in place: the old key keeps where it was, the new key takes
# over from here WITHOUT moving the list (the tab change has placed it already: the TabPager's re-base, a refill)
func rekey(key: String) -> void:
	if key == _mem_key:
		return
	_keep_place()
	_mem_key = key

func memory_key() -> String:
	return _mem_key

# the content is about to be cleared and refilled: the list stays where it is (not clamped while it is short)
func keep_across_refill() -> void:
	_want = maxf(_want, _y)
	_want_until = Time.get_ticks_msec() + WANT_MS

# a touch on this list was a catch or a scroll (map tap tests: then it is not a tap)
func is_catching() -> bool:
	return _caught or _dragged or (_state == DRAG)

# the anchor-row rule: a row above the view that grows (a picture arrives) must not push what is on show
# Rows are compared by where the LAST SORT put them (_lay), never by where they are drawn now: an entrance (UIKit.
# reveal, slide_in, swap_in) moves a row by hand for a moment, and a re-sort that puts it back is not a layout shift
# (review fix: the list jumped by the rise for good). A row the container has not placed yet is not an anchor.
func _anchor_pick() -> void:
	_anchor = null
	if content == null or _y <= 0.5 or _state == DRAG:
		return
	for c in content.get_children():
		var cc := c as Control
		if cc == null or not cc.visible:
			continue
		var id := cc.get_instance_id()
		if not _lay.has(id):
			continue
		var at := float(_lay[id])
		if at + _along(cc.size) > _y:
			_anchor = cc
			_anchor_at = at
			return

func _anchor_fix() -> void:
	var a := _anchor
	_anchor = null
	_lay.clear()
	if content != null and is_instance_valid(content):
		for c in content.get_children():
			if c is Control:
				_lay[c.get_instance_id()] = _along((c as Control).position)
	if a == null or not is_instance_valid(a) or a.get_parent() != content:
		return
	var d := _along(a.position) - _anchor_at
	if absf(d) < 0.01:
		return
	_y = clampf(_y + d, 0.0, max_scroll())
	if _flinging:
		_f_y0 += d
	_apply()

# ------------------------------------------------------------------------------------------------ the frame

func _begin_active() -> void:
	_active = true
	if not _held and is_inside_tree() and mo() != null:
		_held = true
		mo().hold(self)
	set_process(true)

func _process(dt: float) -> void:
	if _flinging:
		_fling_step(minf(dt, MotionT.MAX_DT))
	if _follow.is_valid():
		_follow_step()
	var springs := mo() != null and (mo().moving(self, "@scroll") or mo().moving(self, "@over"))
	var now_active := _flinging or springs or _follow.is_valid() or _state == DRAG
	if now_active:
		_bar_wait = BAR_HIDE_S
		return
	if _active:
		_active = false
		_y = clampf(_y, 0.0, max_scroll())
		_over = 0.0
		_apply()
		_keep_place()
		scroll_ended.emit()
	# the bar fades 0.6 s after the list stops
	if _bar_on:
		_bar_wait -= dt
		if _bar_wait > 0.0:
			return
		_bar_on = false
		if mo() != null:
			mo().to(_bar, "modulate:a", 0.0, MotionT.FADE_SLOW)
		else:
			_bar.modulate.a = 0.0
	if _held and mo() != null:
		_held = false
		mo().release(self)
	set_process(false)

# ------------------------------------------------------------------------------------------------ the bar

func _place_bar(y: float, m: float, o: float) -> void:
	if _bar == null:
		return
	if not show_bar or m <= 0.5:
		if _bar.visible:
			_bar.visible = false
		return
	var vl := view_len()
	var l := maxf(vl * vl / (vl + m) - absf(o), BAR_MIN)
	var at := (vl - l) * clampf(y / m, 0.0, 1.0)
	if o < 0.0:
		at = 0.0
	if horizontal:
		_bar.position = Vector2(at, size.y - BAR_GAP - BAR_W)
		_bar.size = Vector2(l, BAR_W)
	else:
		_bar.position = Vector2(size.x - BAR_GAP - BAR_W, at)
		_bar.size = Vector2(BAR_W, l)
	if _active and is_inside_tree():
		if not _bar.visible:
			_bar.visible = true
		if not _bar_on:
			_bar_on = true
			_bar_wait = BAR_HIDE_S
			if mo() != null:
				mo().to(_bar, "modulate:a", 1.0, MotionT.FADE)
			else:
				_bar.modulate.a = 1.0

func _draw_bar() -> void:
	var s := _bar.size
	var r := BAR_W * 0.5
	var col := Color(UIKit.TEXT, BAR_ALPHA)
	if horizontal:
		_bar.draw_rect(Rect2(r, 0.0, maxf(s.x - BAR_W, 0.0), s.y), col)
		_bar.draw_circle(Vector2(r, r), r, col, true, -1.0, true)
		_bar.draw_circle(Vector2(s.x - r, r), r, col, true, -1.0, true)
	else:
		_bar.draw_rect(Rect2(0.0, r, s.x, maxf(s.y - BAR_W, 0.0)), col)
		_bar.draw_circle(Vector2(r, r), r, col, true, -1.0, true)
		_bar.draw_circle(Vector2(r, s.y - r), r, col, true, -1.0, true)

# ------------------------------------------------------------------------------------------------ tests

# step the list's own motion by dt (tools/dev/motion_unit.gd: no tree, no frames)
func step_for_test(dt: float) -> void:
	_process(dt)

func over_for_test() -> float:
	return _over

func drag_for_test(d: float) -> void:
	_state = DRAG
	_drag_by(d)

func lift_for_test(v: float) -> void:
	_state = IDLE
	_let_go(v)

# ------------------------------------------------------------------------------------------------ the theme

# Godot hands a Control's theme down only through Controls and Windows, and the content sits under a Node2D mover, so
# it would lose the theme its page set (Home's game_theme.tres: the default font size, the button boxes). The theme
# the list itself sees is given to the content (never over a theme the content has of its own).
func _sync_theme() -> void:
	if content == null or not is_instance_valid(content) or not is_inside_tree():
		return
	if content.theme != null and not content.has_meta("ks_theme"):
		return
	var t: Theme = null
	var n: Node = self
	while n != null and t == null:
		if n is Control:
			t = (n as Control).theme
		elif n is Window:
			t = (n as Window).theme
		n = n.get_parent()
	if content.theme != t:
		content.theme = t
		if t != null:
			content.set_meta("ks_theme", true)
		elif content.has_meta("ks_theme"):
			content.remove_meta("ks_theme")
