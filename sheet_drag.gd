class_name SheetDrag
extends Node
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node through UIKit.mo())
# THE DRAWER (MOTION-STANDARD.md 2.3 "Sheet / drawer", phase 4; Rudy 2026-12-02: "make it a drawer like the Android
# app drawer"). Every house sheet (UIKit.sheet_frame: the bottom drawers, the weapon drawer, the Expedition station
# sheet) gets one of these as a child of its layer. The sheet's place is ONE number, its offset below where it rests
# (0 = open, its height + LIP = out of sight), moved by a spring (Motion.drive) or by the finger, and nothing else:
#   - opening: from its own height (just out of sight) to 0 with SPATIAL, once the sheet knows that height: read just
#     before the first picture is drawn, and the first step is taken in that same picture (latency 1 frame);
#   - the dim and the frozen blur behind it (frost.gd) are not animated: every frame they are worked out from how
#     far the sheet has risen (_paint), so they are always in step with it, whatever moves it;
#   - a finger on the sheet that travels more than Gesture.SLOP takes it and moves it 1:1; above its rest it
#     rubber-bands (L * (1 - 1 / (x * 0.55 / L + 1)), L = RUBBER); a spring running then (mid-open, mid-close) stops
#     under the finger with no jump;
#   - let go: it closes when more than 30 % down or moving down faster than 600 u/s (VelocityTracker: a least-squares
#     fit of the last 100 ms), with SETTLE starting at the finger's own speed; otherwise SETTLE back to 0 with it
#     (an upward flick carries on into a small overshoot and settles);
#   - Back, a tap outside, the X, a button: SETTLE to height + LIP from wherever it is (keeping any speed it has).
#     One close path: on_close (a dismissal) runs once, when it has gone. A drawer the player sent away himself
#     (a drag, a tap outside, Back) can be caught again while it leaves: it comes back under the finger and its
#     on_close never runs. One closed by its own button cannot (what the button did is done);
#   - its list scrolls as before; at the list's top a pull down passes to the sheet (KineticScroll.hand_top and
#     Gesture: one owner per touch);
#   - a tap stays a tap: nothing is taken before SLOP, and once the sheet is taken the control under the finger is
#     told the finger left (it never fires after a drag);
#   - `locked` (the Expedition station sheet: it stays until he takes what it offers): the finger moves it, with a
#     rubber band both ways, and it always settles back.
# Haptics: Haptic.grab() when the finger takes it, Haptic.drop() when it is let go.
# It reads only mouse events (on the phone they come from the finger: emulate_mouse_from_touch is on) in _input,
# before the controls see them. Between touches nothing of it runs but the spring, and only while the sheet moves.
# Only the TOP sheet answers a touch: the one opened last of those still shown (_open), and only when no Moment or
# pod opening ("sheet_cover" group) sits over it.

const SLOP := 10.0            # canvas units of travel before a touch counts as a drag (Gesture.SLOP, lists too)
const CLOSE_PART := 0.3       # let go past this share of the height = close
const FLICK_V := 600.0        # u/s downward at release = close (when it has moved at least FLICK_MIN)
const FLICK_MIN := 24.0
const RUBBER := 26.0          # L of the rubber band: it can never be pulled further than this above its rest
const LIP := 40.0             # the sheet reaches this far below the screen, so a pull upwards shows no gap
const MAX_V := 4000.0         # a release speed handed to the spring is kept under this

static var _claim: int = 0    # the press a sheet took (the top sheet sees a press first and claims it)
static var _open: Array = []  # every SheetDrag, oldest first (the last one shown is the top)

var layer: Control
var dim: Control
var slider: Control
var panel: Control
var sc: KineticScroll         # the sheet's list (a KineticScroll with hand_top: at its top a pull down is ours)
var dismiss: Callable
var locked := false
var shadow: CanvasItem        # Luna's soft shadow over the sheet's top edge: it fades with the dim
var _test_scroll := -1        # smoke: stands in for the list's scroll position (no layout headless)

var _down := false            # a finger went down on this sheet
var _dragging := false        # ... and took it
var _start := Vector2.ZERO
var _pull_from := 0.0         # the finger's height when the list was last scrolled (the pull counts from here)
var _in_list := false
var _inner_at := -1           # this press: 1 = a list inside the body under it is scrolled down, 0 = not, -1 = not looked yet
var _grab_y := 0.0            # finger y when the drag began
var _grab_raw := 0.0          # the offset then, before the rubber band (so taking it inside the band does not jump)
var _base := 0.0              # where the sheet was when the finger took it (mid-rise: part way up)
var _vt := VelocityTracker.new()
var _vel := 0.0               # u/s at the last release (tests)
var _last_us := 0
var _prev_y := 0.0            # the finger's y at the event before this one
var _synthetic := false
var _rising := false          # waiting for its height before the first picture
var _rise_tries := 0
var _risen := false           # the opening has started (a close before that just frees it)
var _leaving := false         # on its way out
var _gone := false
var _held := false            # a press stopped its spring (mid-open, mid-settle): not taken yet, a lift is still a tap
# THE TOUCH THAT OPENED IT (drawerfix, 2026-12-03, Rudy on his S25: "tap a Base pod: the drawer shows and goes at once;
# hold it: it goes when I lift"). On a phone one touch arrives twice: first the mouse press Godot makes from it, then
# the screen touch itself (Godot 4.7's buttons answer both). A drawer opened ON PRESS (a Base pod, a long-press) is
# built by the first; the second then lands on the fresh dim (or a card in the sheet), which takes it, and its lift
# "taps" the dim: the drawer closed itself. So a sheet born while a finger is down keeps that touch away from its own
# controls until it lifts (Motion still counts the finger); the dim closes only on a press that began after it.
var born_down := false        # a finger was down when this sheet was built, and that touch has not ended yet
var _born_mouse_up := false   # ... its (Godot-made) mouse release has been seen
static var test_finger := -1  # smoke: 1 = "a finger is down now" (no Input state when events are pushed by hand)

static func attach(p_layer: Control, p_dim: Control, p_slider: Control, p_panel: Control, p_sc: KineticScroll, p_dismiss: Callable) -> SheetDrag:
	var d := SheetDrag.new()
	d.name = "SheetDrag"
	d.layer = p_layer
	d.dim = p_dim
	d.slider = p_slider
	d.panel = p_panel
	d.sc = p_sc
	d.dismiss = p_dismiss
	d.born_down = finger_down()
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
		if RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
			RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)

# the top sheet: the newest one still shown and not closing
func _is_top() -> bool:
	for i in range(_open.size() - 1, -1, -1):
		var o: Variant = _open[i]
		if not is_instance_valid(o):
			_open.remove_at(i)
			continue
		var sd: SheetDrag = o as SheetDrag
		if sd != null and (sd._active() or sd._catchable()):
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

static func _mo() -> MotionT:
	return UIKit.mo()

# ------------------------------------------------------------------ where it is, and what follows from it

func offset() -> float:
	return slider.position.y if is_instance_valid(slider) else 0.0

# the one place the sheet is moved: the dim, its frost and the top shadow follow how far it has risen
func _paint(y: float) -> void:
	if not is_instance_valid(slider):
		return
	slider.position.y = y
	var shown := clampf(1.0 - maxf(y, 0.0) / height(), 0.0, 1.0)
	if dim != null and is_instance_valid(dim):
		dim.modulate.a = shown
	if shadow != null and is_instance_valid(shadow):
		shadow.modulate.a = shown
	if _leaving and y >= height() - 0.5:
		_finish()

func _spring(from: float, to: float, preset: Vector2, v0: Variant = null) -> MSpring:
	var mo := _mo()
	if mo == null or _headless() or not is_inside_tree():
		_paint(to)
		return null
	var s := mo.drive(self, &"sheet", from, to, preset, _paint)
	if s != null and v0 != null:
		s.v = clampf(float(v0), -MAX_V, MAX_V)
	mo.tag("sheet")
	return s

func _stop() -> float:
	var mo := _mo()
	if mo == null:
		return 0.0
	return float(mo.stop(self, "@sheet"))

# ------------------------------------------------------------------ opening

# OPENING: the sheet waits out of sight until the layout has given it its height (just before the first picture is
# drawn: the deferred sorts and fit_h have run by then), then rises from its height to 0 with SPATIAL, its first step
# in that same picture. The dim starts at nothing (it follows the sheet).
func rise() -> void:
	if _headless() or not is_inside_tree():
		_paint(0.0)
		return
	_risen = false
	_paint(maxf(get_viewport().get_visible_rect().size.y, 400.0) * 2.0)   # out of sight while the layout settles
	_rising = true
	_rise_tries = 0
	if not RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
		RenderingServer.frame_pre_draw.connect(_on_pre_draw)

# shown in place, open, with no opening (a drawer replacing another one where it stands)
func open_now() -> void:
	_risen = true
	_paint(0.0)

func _on_pre_draw() -> void:
	if not _rising or _gone or not is_instance_valid(panel) or not is_instance_valid(slider) or not is_inside_tree():
		RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
		_rising = false
		return
	_rise_tries += 1
	var h := maxf(panel.size.y, panel.get_combined_minimum_size().y) - (LIP if panel.has_meta("lip") else 0.0)
	if h <= 1.0 and _rise_tries < 4:
		return   # no size yet (a few frames at most)
	RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	_rising = false
	if _dragging:
		return
	_risen = true
	# from just out of sight: its own height (the lip under the screen is never part of the travel, so the very first
	# step already shows the sheet's edge)
	var from := h if h > 1.0 else get_viewport().get_visible_rect().size.y
	_paint(from)
	if _leaving:   # (closed before it ever showed)
		_finish()
		return
	Sfx.play("sheet_open")   # (w1_motion: a named hook, silent until the sound pass makes it)
	var s := _spring(from, 0.0, MotionT.SPATIAL)
	if s != null and not _mo().reduced:
		# the FIRST step is taken in this very frame (the frame of the tap that opened it: MOTION-STANDARD.md 2.3,
		# "every family answers on the first frame after the touch"); Motion steps it from the next frame on. The step
		# is one frame of the screen's time, never the build's own length (the first-frame rule's point).
		s.step(clampf(get_process_delta_time(), 1.0 / 144.0, MotionT.MAX_DT))
		s.born = -1
		_paint(s.x)

# ------------------------------------------------------------------ closing

# CLOSING (Back, a tap outside, a button, a drag): from wherever it is (and with whatever speed it has, or the
# finger's speed after a flick) to height + LIP with SETTLE; the layer goes once the sheet is out of sight.
# Called by UIKit.close_sheet.
func leave() -> void:
	if _gone:
		return
	_leaving = true
	# closed while a finger holds it (Back, a close from code): the finger lets go of it, so only the leaving spring
	# moves it from now on (the lift then goes to nobody: the control under it was told the finger left)
	if _dragging:
		Gesture.release(self)
	_dragging = false
	_down = false
	_held = false
	var v0: float = float(layer.get_meta("fling_v", 0.0)) if is_instance_valid(layer) else 0.0
	if is_instance_valid(layer):
		layer.remove_meta("fling_v")
	if _headless() or not is_inside_tree() or not _risen:
		if not _rising or _headless() or not is_inside_tree():
			_finish()
		return   # (still waiting for its height: it goes as soon as it knows it)
	var mo := _mo()
	var y := offset()
	Sfx.play("sheet_close")   # (w1_motion: a named hook, silent until the sound pass makes it)
	if mo != null and mo.moving(self, "@sheet"):
		_spring(y, height() + LIP, MotionT.SETTLE)   # retargeted: the spring keeps its own speed (Back mid-open)
	elif absf(v0) > 1.0:
		_spring(y, height() + LIP, MotionT.SETTLE, v0)   # a finger threw it: its own speed, the let-go spring
	else:
		# (w1_motion) closed by a TAP (Back, a button, a tap outside) from rest: the pop-up close token, CLOSE (0.15 s,
		# quicker than it opened in 0.20 s). It was SETTLE (0.25 s) for every close.
		_spring(y, height() + LIP, MotionT.CLOSE)

func _finish() -> void:
	if _gone:
		return
	_gone = true
	_stop()
	if not is_instance_valid(layer):
		return
	var cb: Variant = layer.get_meta("dismiss_cb") if layer.has_meta("dismiss_cb") else null
	layer.remove_meta("dismiss_cb")
	if _headless() or not is_inside_tree():
		layer.queue_free()
	else:
		# out of sight: hidden now, its nodes freed in the NEXT frame, so the motion's last picture is not the one that
		# pays for freeing a long sheet (about 1 ms on this PC for Welcome back)
		layer.visible = false
		var lay := layer
		get_tree().process_frame.connect(func() -> void:
			if is_instance_valid(lay):
				lay.queue_free(), CONNECT_ONE_SHOT)
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()

# a drawer on its way out that the player sent away himself can be caught again
func _catchable() -> bool:
	return _leaving and not _gone and _risen and is_instance_valid(layer) and layer.has_meta("dismissed") and layer.is_inside_tree() and not layer.is_queued_for_deletion()

# caught while leaving: it is a sheet again (its controls answer, on_close will not run)
func _come_back() -> void:
	_leaving = false
	layer.remove_meta("closing")
	layer.remove_meta("dismissed")
	layer.remove_meta("dismiss_cb")
	UIKit.hear_again(layer)

# ------------------------------------------------------------------ the finger

func _input(ev: InputEvent) -> void:
	if born_down and _opening_touch(ev):
		return
	feed(ev)

static func finger_down() -> bool:
	if test_finger >= 0:
		return test_finger == 1
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

# the rest of the touch that opened this sheet: its screen-touch events reach no control of the sheet (true = eaten)
func _opening_touch(ev: InputEvent) -> bool:
	if Gesture.sending():
		return false
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (ev as InputEventMouseButton).pressed:
			born_down = false   # a new press: that touch is over
		else:
			_born_mouse_up = true
		return false
	if ev is InputEventScreenTouch:
		var st := ev as InputEventScreenTouch
		if st.pressed and _born_mouse_up:
			born_down = false   # (a phone that sends the touch before its mouse press: this is a new touch)
			return false
		if not st.pressed:
			born_down = false
	elif not (ev is InputEventScreenDrag):
		return false
	var mo := _mo()
	if mo != null and is_instance_valid(mo):
		mo._input(ev)   # (Motion runs last and would not see a handled touch: its finger count)
	_handled()
	return true

# a sheet that must stay where it is for now (the Daily spin while its wheel turns: it switches its dim off): the finger
# does not take it. It is still the top sheet (nothing under it answers either).
func _frozen() -> bool:
	return dim != null and is_instance_valid(dim) and dim is BaseButton and (dim as BaseButton).disabled

func _active() -> bool:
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

# the panel's rect on screen where it is NOW (a sheet caught while it moves: its rect moves with the slider)
func _on_sheet(p: Vector2) -> bool:
	return panel != null and is_instance_valid(panel) and panel.get_global_rect().has_point(p)

# one input event (from _input; smoke calls it directly, with `t` = the time in seconds). True = it was taken.
func feed(ev: InputEvent, t: float = -1.0) -> bool:
	if _synthetic or Gesture.sending():
		return false
	var catching := _catchable()
	if not _active() and not catching:
		return false
	if _frozen() and not _dragging:
		_down = false
		_held = false
		return false   # (still the top sheet in _is_top: a sheet under it does not take this press either)
	var now_us: int = int(t * 1000000.0) if t >= 0.0 else Time.get_ticks_usec()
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
			_down = _on_sheet(mb.position)
			_dragging = false
			_start = mb.position
			_pull_from = mb.position.y
			_in_list = sc != null and is_instance_valid(sc) and sc.get_global_rect().has_point(mb.position)
			_inner_at = -1
			_vt.reset()
			_vt.add(now_us, mb.position)
			_last_us = now_us
			_prev_y = mb.position.y
			_held = false
			if _down and catching:
				# a drawer leaving that the finger lands on: it stops under the finger and is a sheet again
				_come_back()
				_begin(mb.position.y, now_us)
				_handled()
				return true
			if _down and _mo() != null and _mo().moving(self, "@sheet"):
				# (mid-open or mid-settle: the spring stops under the finger now, but nothing is TAKEN before SLOP: the
				# press goes on to the control under it, and a lift before SLOP is a tap; the drag takes over past SLOP)
				_stop()
				_held = true
			return false
		if not _down:
			return false
		_down = false
		if not _dragging:
			if _held:   # a tap on a sheet that was moving: it goes on from where the finger stopped it
				_held = false
				if not _leaving and not _gone:
					_spring(offset(), 0.0, MotionT.SETTLE)
			return false
		_dragging = false
		Gesture.release(self)
		if absf(mb.position.y - _prev_y) > 0.5:   # (a lift where the last move was is no new sample: a finger that rested
			_vt.add(now_us, mb.position)          # 40 ms before lifting has no speed, VelocityTracker.REST_US)
		_let_go(now_us)
		_handled()
		return true
	if ev is InputEventMouseMotion and _down:
		var mm: InputEventMouseMotion = ev
		_vt.add(now_us, mm.position)
		_last_us = now_us
		var prev := _prev_y
		_prev_y = mm.position.y
		if not _dragging:
			if _in_list and _scrolled():
				_pull_from = mm.position.y   # the list is scrolling: the pull to close counts from where it reaches its top
			var dy: float = mm.position.y - _pull_from
			var dx: float = absf(mm.position.x - _start.x)
			var up_ok: bool = (locked or _held) and -dy > SLOP and -dy > dx and not _in_list   # (a sheet stopped mid-rise can be pushed on up)
			# the hand-over at the list top goes through Gesture: the sheet takes the touch only when nobody owns it
			# (the list releases it when it reaches its top with the finger still pulling down)
			# (a list INSIDE the body under the finger, scrolled down, is the deepest list: it scrolls back up first)
			if ((dy > SLOP and dy > dx) or up_ok) and not (_in_list and _scrolled()) and not _inner_scrolled(_start) and Gesture.claim(self):
				# taken: the sheet moves with this very move, from where the finger was the move before (as Android's
				# drawers do: it answers in the frame the slop is passed, and never jumps by the slop)
				_begin(maxf(prev, _pull_from) if dy > 0.0 else minf(prev, _pull_from), now_us)
			else:
				return false
		_follow(mm.position.y)
		_handled()
		return true
	return false

func _handled() -> void:
	if is_inside_tree():
		get_viewport().set_input_as_handled()

# the band above the rest (and, locked, below it): x units pulled -> how far it goes
static func _band(x: float) -> float:
	return RUBBER * (1.0 - 1.0 / (x * 0.55 / RUBBER + 1.0))

static func _unband(r: float) -> float:   # the inverse: how far the finger had pulled to get r
	var rr := minf(absf(r), RUBBER - 0.01)
	return RUBBER / 0.55 * rr / (RUBBER - rr)

func _begin(y: float, _now_us: int) -> void:
	var was_dragging := _dragging
	_held = false
	_dragging = true
	if _rising:   # (a finger before the first picture: it opens from where it waits, under the finger)
		_rising = false
		_risen = true
	_stop()   # a spring running (mid-open, mid-close, settling) stops under the finger: no jump
	var off := offset()
	_grab_y = y
	if off < 0.0:
		_grab_raw = -_unband(-off)
	elif locked and off > 0.0:
		_grab_raw = _unband(off)
	else:
		_grab_raw = off
	_base = maxf(off, 0.0)   # taken mid-rise: only what the finger adds counts toward closing
	_paint(off)
	if not was_dragging:
		Haptic.grab()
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

func _follow(y: float) -> void:
	var raw: float = _grab_raw + (y - _grab_y)
	var off := raw
	if raw < 0.0:   # above where it rests: the rubber band
		off = -_band(-raw)
	elif locked:    # a sheet that stays: down is a rubber band too
		off = _band(raw)
	_paint(off)

func _let_go(now_us: int) -> void:
	var off: float = offset()
	var h: float = height()
	var pulled: float = off - _base   # (a drag taken mid-rise starts part way down: that part is not a pull)
	_vel = _vt.velocity(now_us).y
	Haptic.drop()   # (phase 7) the sheet snaps, away or back: the phone's own gesture-end tick
	if _leaving:   # (closed under the finger: it goes on out, never back to rest with its controls deaf)
		_spring(off, height() + LIP, MotionT.SETTLE, maxf(_vel, 0.0))
		return
	if not locked and (pulled > h * CLOSE_PART or (_vel > FLICK_V and pulled > FLICK_MIN)):
		if is_instance_valid(layer):
			layer.set_meta("fling_v", maxf(_vel, 0.0))
		if dismiss.is_valid():
			dismiss.call()
		else:
			UIKit.close_sheet(layer)
		return
	# back to rest, with the finger's own speed
	_spring(off, 0.0, MotionT.SETTLE, _vel)
