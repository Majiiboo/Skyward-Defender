class_name SheetDrag
extends Node
# DRAG A SHEET DOWN TO CLOSE IT (Rudy 2026-12-02: "the line on top looks like I can drag it down, but it does not
# react; make it a drawer like the Android app drawer"). Every house sheet (UIKit.sheet_frame) and the weapon
# drawer (gear.gd) get one of these as a child of their layer:
#   - a finger on the sheet that travels DOWN more than SLOP px takes the sheet with it, 1:1; pulling up past
#     where it rests gives a short rubber band; the dim fades with the drag
#   - its list scrolls as before; when the list is at its top and the finger keeps pulling down, the drag
#     passes to the sheet (as on Android)
#   - let go past 30 % of its height, or with a downward flick: it slides out and closes through the SAME path
#     as Back and a tap outside (so on_close runs once); otherwise it settles back with an overshoot-free ease
#   - a tap stays a tap: nothing is taken before SLOP px of travel, and once the sheet is taken the button
#     under the finger is told the finger left (it never fires after a drag)
# It reads only mouse events (on the phone they come from the finger: emulate_mouse_from_touch is on) in
# _input, before the controls see them. Nothing runs between touches: no _process, no per-frame allocation.
# Only the TOP sheet answers a touch: the one opened last of those still shown (_open, not the order _input runs
# in: a sheet hosted inside another one's page would otherwise lose its touches to the older one), and only when
# no Moment or pod opening ("sheet_cover" group) sits over it.

const SLOP := 10.0            # px of travel before a touch counts as a drag (Gesture.SLOP, the same for lists)
const CLOSE_PART := 0.3       # let go past this share of the height = close
const FLICK_V := 900.0        # px/s downward at release = close (when it has moved at least FLICK_MIN)
const FLICK_MIN := 24.0
const RUBBER := 26.0          # the furthest it can be pulled above where it rests
const LIP := 40.0             # the sheet reaches this far below the screen, so a pull upwards shows no gap

static var _claim: int = 0    # the press a sheet took (the top sheet sees a press first and claims it)
static var _open: Array = []  # every SheetDrag, oldest first (the last one shown is the top)

var layer: Control
var dim: Control
var slider: Control
var panel: Control
var sc: KineticScroll         # the sheet's list (phase 3: a KineticScroll with hand_top: at its top a pull down is ours)
var dismiss: Callable
var _test_scroll := -1        # smoke: stands in for the list's scroll position (no layout headless)

var _down := false            # a finger went down on this sheet
var _dragging := false        # ... and took it
var _start := Vector2.ZERO
var _pull_from := 0.0         # the finger's height when the list was last scrolled (the pull counts from here)
var _in_list := false
var _inner_at := -1            # this press: 1 = a list inside the body under it is scrolled down, 0 = not, -1 = not looked yet
var _grab_y := 0.0            # finger y when the drag began
var _grab_off := 0.0          # the slider's y then
var _last_y := 0.0
var _last_t := 0.0
var _vel := 0.0               # px/s, smoothed
var _synthetic := false
var _tw: Tween
var _dim_tw: Tween
var _base := 0.0              # where the sheet was when the finger took it (mid-rise: part way up)

static func attach(p_layer: Control, p_dim: Control, p_slider: Control, p_panel: Control, p_sc: KineticScroll, p_dismiss: Callable) -> SheetDrag:
	var d := SheetDrag.new()
	d.name = "SheetDrag"
	d.layer = p_layer
	d.dim = p_dim
	d.slider = p_slider
	d.panel = p_panel
	d.sc = p_sc
	d.dismiss = p_dismiss
	p_layer.add_child(d)
	p_layer.set_meta("sheet_drag", d)
	if p_sc != null:
		p_sc.hand_top = true   # the list hands a pull down at its top to the sheet (through Gesture)
	_open.append(d)
	return d

# the layer of the sheet on top now (null when none is open): a list under it does not take a touch (kinetic_scroll.gd)
static func top_layer() -> Control:
	for i in range(_open.size() - 1, -1, -1):
		var o: Variant = _open[i]
		if not is_instance_valid(o):
			continue
		var sd: SheetDrag = o as SheetDrag
		if sd != null and sd._active() and not sd._covered():
			return sd.layer
	return null

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_open.erase(self)

# the top sheet: the newest one still shown and not closing
func _is_top() -> bool:
	for i in range(_open.size() - 1, -1, -1):
		var o: Variant = _open[i]
		if not is_instance_valid(o):
			_open.remove_at(i)
			continue
		var sd: SheetDrag = o as SheetDrag
		if sd != null and sd._active():
			return sd == self
	return true

static func _z(c: CanvasItem) -> int:
	var z := 0
	var n: Node = c
	while n is CanvasItem:
		z += (n as CanvasItem).z_index
		if not (n as CanvasItem).z_as_relative:
			break
		n = n.get_parent()
	return z

# a Moment or a pod opening drawn over this sheet: the touch is theirs
func _covered() -> bool:
	if not is_inside_tree():
		return false
	for n in get_tree().get_nodes_in_group("sheet_cover"):
		var c: CanvasItem = n as CanvasItem
		if c == null or c.is_queued_for_deletion() or not c.is_visible_in_tree():
			continue
		if layer.is_ancestor_of(c) or (c.is_greater_than(layer) and _z(c) >= _z(layer)):
			return true
	return false

# the visible height of the sheet (its lip below the screen left out)
func height() -> float:
	if panel == null or not is_instance_valid(panel):
		return 400.0
	return maxf(panel.size.y - (LIP if panel.has_meta("lip") else 0.0), 120.0)

static func _headless() -> bool:
	return DisplayServer.get_name() == "headless"

# OPENING: a smooth rise (ease-out) once the sheet knows its own height, the dim fading in with it
# The height is read only once the layout has run: a sheet is built inside a tap, and process_frame comes BEFORE
# the deferred sorts and fit_h are flushed (on a 120 Hz phone often with no physics step between to flush them),
# so the first frame can still read 0. It waits two frames, then until the panel has a size (a few at most).
func rise() -> void:
	if _headless() or not is_inside_tree():
		if dim != null and is_instance_valid(dim):
			dim.modulate.a = 1.0
		return
	var secs: float = 0.18 if Perf.lite() else 0.28
	slider.position.y = 2000.0   # out of sight while the layout settles
	if dim != null and is_instance_valid(dim):
		dim.modulate.a = 0.0
		_dim_tw = dim.create_tween()
		_dim_tw.tween_property(dim, "modulate:a", 1.0, secs)
	var h := 0.0
	for i in 6:
		await get_tree().process_frame
		if not is_instance_valid(slider) or not is_instance_valid(panel) or not is_inside_tree() or _dragging or layer.has_meta("closing"):
			return
		if i >= 1:
			h = maxf(panel.size.y, panel.get_combined_minimum_size().y) - (LIP if panel.has_meta("lip") else 0.0)
			if h > 1.0:
				break
	if h <= 1.0:   # never known: from the bottom of the screen, so it never pops in half shown
		h = get_viewport().get_visible_rect().size.y
	slider.position.y = h + 16.0
	_tw = slider.create_tween()
	_tw.tween_property(slider, "position:y", 0.0, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _input(ev: InputEvent) -> void:
	feed(ev)

func _active() -> bool:
	if dim is BaseButton and (dim as BaseButton).disabled:   # (the weapon drawer marks itself closing this way)
		return false
	if not is_instance_valid(layer) or not (layer.is_inside_tree() or _headless()) or layer.has_meta("closing") or layer.is_queued_for_deletion():
		return false
	var n: Node = layer   # shown, up to its window (a page Home keeps hidden does not answer)
	while n is CanvasItem:
		if not (n as CanvasItem).visible:
			return false
		n = n.get_parent()
	return true

func _scrolled() -> bool:
	if _test_scroll >= 0:
		return _test_scroll > 0
	return sc != null and is_instance_valid(sc) and sc.scroll_y > 0.5

# is there a vertical list inside the sheet (not the body's own) under point p that is scrolled down? (looked at only
# when a pull would start, once a press: the deepest list claims, so this touch stays the list's)
func _inner_scrolled(p: Vector2) -> bool:
	if _inner_at >= 0:
		return _inner_at == 1
	_inner_at = 0
	if panel == null or not is_instance_valid(panel) or not panel.is_inside_tree():
		return false
	for n in panel.find_children("*", "Control", true, false):
		var ks := n as KineticScroll
		if ks == null or ks == sc or ks.horizontal or not ks.is_visible_in_tree():
			continue
		if ks.scroll_y > 0.5 and ks.get_global_rect().has_point(p):
			_inner_at = 1
			return true
	return false

# one input event (from _input; smoke calls it directly, with `t` = the time in seconds). True = it was taken.
func feed(ev: InputEvent, t: float = -1.0) -> bool:
	if _synthetic or Gesture.sending() or not _active():
		return false
	var now: float = t if t >= 0.0 else float(Time.get_ticks_usec()) / 1000000.0
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return false
		if mb.pressed:
			var id: int = mb.get_instance_id()
			if _claim == id or not _is_top() or _covered():
				_down = false
				return false   # a sheet (or a Moment) above this one has it
			_claim = id
			_down = panel != null and panel.get_global_rect().has_point(mb.position)
			_dragging = false
			_start = mb.position
			_pull_from = mb.position.y
			_in_list = sc != null and is_instance_valid(sc) and sc.get_global_rect().has_point(mb.position)
			_inner_at = -1
			_last_y = mb.position.y
			_last_t = now
			_vel = 0.0
			return false
		if not _down:
			return false
		_down = false
		if not _dragging:
			return false
		_dragging = false
		Gesture.release(self)
		if absf(mb.position.y - _last_y) > 0.5 or now - _last_t > 0.08:   # (a lift right where the last move was keeps its speed)
			_track(mb.position.y, now)
		_let_go()
		_handled()
		return true
	if ev is InputEventMouseMotion and _down:
		var mm: InputEventMouseMotion = ev
		if not _dragging:
			if _in_list and _scrolled():
				_pull_from = mm.position.y   # the list is scrolling: the pull to close counts from where it reaches its top
			var dy: float = mm.position.y - _pull_from
			var dx: float = absf(mm.position.x - _start.x)
			# the hand-over at the list top goes through Gesture: the sheet takes the touch only when nobody owns it
			# (the list releases it when it reaches its top with the finger still pulling down)
			# (a list INSIDE the body under the finger, scrolled down, is the deepest list: it scrolls back up first)
			if dy > SLOP and dy > dx and not (_in_list and _scrolled()) and not _inner_scrolled(_start) and Gesture.claim(self):
				_begin(mm.position.y, now)
			else:
				_last_y = mm.position.y
				_last_t = now
				return false
		_track(mm.position.y, now)
		_follow(mm.position.y)
		_handled()
		return true
	return false

func _handled() -> void:
	if is_inside_tree():
		get_viewport().set_input_as_handled()

func _begin(y: float, now: float) -> void:
	_dragging = true
	if _tw != null and _tw.is_valid():
		_tw.kill()
	if _dim_tw != null and _dim_tw.is_valid():   # (the opening fade would fight the drag's own dim)
		_dim_tw.kill()
	_grab_y = y
	_grab_off = maxf(slider.position.y, 0.0)
	_base = _grab_off   # taken mid-rise: only what the finger adds counts toward closing
	_dim_to(_grab_off)
	_last_y = y
	_last_t = now
	if is_inside_tree() and not _headless():
		_cancel_gui.call_deferred()

# the control under the finger is told the finger moved away and lifted, so a button never fires after a
# drag and a list ends its own scroll (its real lift is eaten by the sheet)
func _cancel_gui() -> void:
	if not is_inside_tree():
		return
	_synthetic = true
	Gesture.cancel_press(get_viewport())   # (the one "finger left" of the game: lists and the pager ignore it too)
	_synthetic = false

func _track(y: float, now: float) -> void:
	var dt: float = now - _last_t
	if dt > 0.0005:
		var v: float = (y - _last_y) / dt
		_vel = v if dt > 0.08 else lerpf(_vel, v, 0.6)   # a long still hold forgets the earlier speed
	_last_y = y
	_last_t = now

func _follow(y: float) -> void:
	var off: float = _grab_off + (y - _grab_y)
	if off < 0.0:   # above where it rests: a short rubber band
		off = -RUBBER * (1.0 - exp(off / (RUBBER * 2.5)))
	slider.position.y = off
	_dim_to(off)

func _dim_to(off: float) -> void:
	if dim != null and is_instance_valid(dim):
		dim.modulate.a = clampf(1.0 - maxf(off, 0.0) / height(), 0.0, 1.0)

func offset() -> float:
	return slider.position.y

func _let_go() -> void:
	var off: float = slider.position.y
	var h: float = height()
	var pulled: float = off - _base   # (a drag taken mid-rise starts part way down: that part is not a pull)
	Haptic.drop()   # (phase 7) the sheet snaps, away or back: the phone's own gesture-end tick
	if pulled > h * CLOSE_PART or (_vel > FLICK_V and pulled > FLICK_MIN):
		layer.set_meta("fling_v", maxf(_vel, 0.0))
		if dismiss.is_valid():
			dismiss.call()
		else:
			UIKit.close_sheet(layer)
		return
	# back to rest: soft, no overshoot
	if _headless() or not is_inside_tree():
		slider.position.y = 0.0
		_dim_to(0.0)
		return
	_tw = slider.create_tween().set_parallel(true)
	var secs: float = clampf(0.14 + absf(off) / 1400.0, 0.14, 0.26)
	_tw.tween_property(slider, "position:y", 0.0, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if dim != null and is_instance_valid(dim):
		_tw.tween_property(dim, "modulate:a", 1.0, secs)

# CLOSING (Back, a tap outside, a button, a drag): the sheet slides down out of sight from wherever it is, the
# dim fades, then the layer goes. Faster after a flick (it keeps the finger's speed). Called by UIKit.close_sheet.
static func slide_out(layer: Control, slider: Control, panel: Control) -> void:
	var h: float = maxf(panel.size.y if is_instance_valid(panel) else 600.0, 200.0)
	var dist: float = maxf(h + 24.0 - slider.position.y, 40.0)
	var v: float = float(layer.get_meta("fling_v", 0.0))
	var secs: float = 0.22
	var tw := layer.create_tween().set_parallel(true)
	if v > 0.0:
		secs = clampf(dist / maxf(v, 1400.0), 0.1, 0.22)
		tw.tween_property(slider, "position:y", slider.position.y + dist, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(slider, "position:y", slider.position.y + dist, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for c in layer.get_children():
		if c is Control:
			var ctl: Control = c
			ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if ctl != slider:
				tw.tween_property(ctl, "modulate:a", 0.0, secs)
	tw.chain().tween_callback(layer.queue_free)
