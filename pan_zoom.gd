class_name PanZoom
extends Control
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node through UIKit.mo())

# THE MAP CONTROL (RESEARCH-TREE-PLAN.md section 6, step 4; MOTION-STANDARD.md "Scroll", in 2D). A view onto a world
# (world_size, in world units) that the finger drags and pinches. It draws nothing itself: the page draws the world
# through to_screen() / zoom (so pictures and words are drawn at their real size on screen and stay crisp at every
# zoom) and redraws on `moved`.
#  - Drag: one finger moves the world 1:1 after Gesture.SLOP. Pinch: two fingers zoom about their midpoint and pan with
#    it, from min_zoom (0.35, the whole tree) to max_zoom (1.6); a pinch past a limit meets resistance and springs back.
#  - Fling: the release speed (VelocityTracker) glides on analytically, y(t) = v0 TAU (1 - exp(-t / TAU)), the same at
#    every frame rate (KineticScroll's numbers). Past an edge the world stretches a little (KineticScroll.resist) and
#    springs back with EDGE; a fling into an edge is absorbed by an EDGE spring that starts at the fling's speed.
#  - Glide (glide_to): code jumps (jump chips, Next, the timer chip, open on a node, a tap in the overview) move pan
#    and zoom together on one SPATIAL spring. Any touch catches every motion where it is; that touch is not a tap.
#  - Tap: emitted on release only, with one finger, under SLOP of travel, when the touch did not catch a motion, so a
#    pinch or a drag never selects.
#  - Input: InputEventScreenTouch / ScreenDrag by finger index on the phone (the mouse events Godot makes from them are
#    ignored: DEVICE_ID_EMULATION), the mouse, the wheel, InputEventMagnifyGesture and PanGesture on the PC.
#  - The Motion park rule: nothing here runs between touches. Springs belong to Motion; the fling holds the frame rate
#    (Motion.hold) only while it glides, and _process is off when everything is still.

signal moved                      # the view changed: redraw
signal tapped(world: Vector2)     # a tap at this world point

const SLOP := Gesture.SLOP
const TAU := KineticScroll.TAU
const V_MIN := KineticScroll.V_MIN
const V_MAX := KineticScroll.V_MAX
const CATCH_V := KineticScroll.CATCH_V
const STRETCH := KineticScroll.STRETCH_MAX   # the most an edge stretches, x the view length
const ZOOM_BAND := 0.15                      # a pinch may go this share past a zoom limit (with resistance)
const WHEEL_K := 1.12

var world_size := Vector2(1000, 1600)
var min_zoom := 0.35
var max_zoom := 1.6
var zoom := 1.0
var off := Vector2.ZERO           # the view's top-left in screen units of the scaled world (world point x zoom)

var _fingers := {}                # index -> screen position (local)
var _start := Vector2.ZERO
var _travel := 0.0
var _dragging := false
var _caught := false
var _pinch := false
var _p_d0 := 1.0
var _p_z0 := 1.0
var _p_w := Vector2.ZERO          # the world point under the pinch's midpoint
var _last_mid := Vector2.ZERO
var _vt := VelocityTracker.new()
var _mouse_down := false
var _fling := false
var _f_t := 0.0
var _f_o0 := Vector2.ZERO
var _f_v0 := Vector2.ZERO
var _f_axis := [true, true]       # which axes still fling (one that met an edge is the EDGE spring's)
var _held := false
var _glide := {}                  # z0, z1, c0, c1 (world centres)

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(false)

static func mo() -> MotionT:
	return UIKit.mo()

# ------------------------------------------------------------------------------------------------ the geometry
func to_screen(w: Vector2) -> Vector2:
	return w * zoom - off

func to_world(s: Vector2) -> Vector2:
	return (s + off) / zoom

# the offsets the view may rest at, per axis: [lo, hi] (a world smaller than the view sits in its middle)
func _range(z: float) -> Array:
	var out := []
	for a in 2:
		var wl: float = world_size[a] * z
		var vl: float = size[a]
		if wl <= vl:
			var c := (wl - vl) * 0.5
			out.append(Vector2(c, c))
		else:
			out.append(Vector2(0.0, wl - vl))
	return out

func _clamped(o: Vector2, z: float) -> Vector2:
	var r := _range(z)
	return Vector2(clampf(o.x, r[0].x, r[0].y), clampf(o.y, r[1].x, r[1].y))

func _mx(a: int) -> float:
	return STRETCH * maxf(size[a], 1.0)

# one axis moved by d (screen units of offset) with the edge's resistance
func _band(o: float, d: float, lo: float, hi: float, mx: float) -> float:
	var ex := 0.0
	if o < lo:
		ex = o - lo
	elif o > hi:
		ex = o - hi
	if absf(ex) < 0.0001:
		var n := o + d
		if n < lo:
			return lo + KineticScroll.resist(0.0, n - lo, mx)
		if n > hi:
			return hi + KineticScroll.resist(0.0, n - hi, mx)
		return n
	var nex := KineticScroll.resist(ex, d, mx)
	return (hi if ex > 0.0 else lo) + nex

func _paint() -> void:
	moved.emit()

# where the view is now, for the page to keep (world centre and zoom)
func view_centre() -> Vector2:
	return to_world(size * 0.5)

# jump there now (no motion): open on a node
func show_at(world_c: Vector2, z: float) -> void:
	_stop_all()
	zoom = clampf(z, min_zoom, max_zoom)
	off = _clamped(world_c * zoom - size * 0.5, zoom)
	_paint()

# ------------------------------------------------------------------------------------------------ the glide
# pan and zoom together to a world centre and zoom, on one spring (SPATIAL); a touch stops it where it is
func glide_to(world_c: Vector2, z: float) -> void:
	z = clampf(z, min_zoom, max_zoom)
	_stop_fling()
	var m := mo()
	if m != null:
		m.stop(self, "@pz_x")
		m.stop(self, "@pz_y")
		m.stop(self, "@pz_z")
	_glide = {"z0": zoom, "z1": z, "c0": view_centre(), "c1": world_c}
	if m == null or not is_inside_tree():
		_glide_paint(1.0)
		return
	m.drive(self, &"pz_glide", 0.0, 1.0, MotionT.SPATIAL, _glide_paint)

func _glide_paint(u: float) -> void:
	if _glide.is_empty():
		return
	var z0: float = _glide.z0
	var z1: float = _glide.z1
	zoom = exp(lerpf(log(z0), log(z1), u))   # zoom moves evenly to the eye (a ratio a step, not a fixed amount)
	var c: Vector2 = Vector2(_glide.c0).lerp(Vector2(_glide.c1), u)
	off = _clamped(c * zoom - size * 0.5, zoom)
	_paint()

func moving() -> bool:
	var m := mo()
	return _fling or (m != null and (m.moving(self, "@pz_glide") or m.moving(self, "@pz_x") or m.moving(self, "@pz_y") or m.moving(self, "@pz_z")))

func _stop_all() -> void:
	_stop_fling()
	var m := mo()
	if m != null:
		for k in ["@pz_glide", "@pz_x", "@pz_y", "@pz_z"]:
			m.stop(self, k)
	_glide = {}

# ------------------------------------------------------------------------------------------------ the fling
func _start_fling(v: Vector2) -> void:
	var r := _range(zoom)
	_f_axis = [true, true]
	var any := false
	for a in 2:
		var lo: float = r[a].x
		var hi: float = r[a].y
		if off[a] < lo - 0.01 or off[a] > hi + 0.01:   # let go past an edge: it springs back, with the finger's speed
			_f_axis[a] = false
			_edge_spring(a, clampf(off[a], lo, hi), v[a])
		elif absf(v[a]) < V_MIN:
			_f_axis[a] = false
		else:
			any = true
	if not any:
		return
	_f_v0 = Vector2(clampf(v.x, -V_MAX, V_MAX), clampf(v.y, -V_MAX, V_MAX))
	_f_o0 = off
	_f_t = 0.0
	_fling = true
	set_process(true)
	if not _held and mo() != null:
		_held = true
		mo().hold(self)

func _stop_fling() -> void:
	_fling = false
	set_process(false)
	if _held:
		_held = false
		if mo() != null:
			mo().release(self)

func _edge_spring(a: int, to: float, v0: float) -> void:
	var m := mo()
	if m == null or not is_inside_tree():
		var o := off
		o[a] = to
		off = o
		_paint()
		return
	var key := &"pz_x" if a == 0 else &"pz_y"
	var s := m.drive(self, key, off[a], to, MotionT.EDGE, func(x: float) -> void:
		var o := off
		o[a] = x
		off = o
		_paint())
	if s != null:
		s.v = clampf(v0, -V_MAX, V_MAX)

func _process(delta: float) -> void:
	if not _fling:
		set_process(false)
		return
	_f_t += minf(delta, 1.0 / 30.0)
	var r := _range(zoom)
	var live := false
	var o := off
	for a in 2:
		if not _f_axis[a]:
			continue
		var v0: float = _f_v0[a]
		var n: float = _f_o0[a] + v0 * TAU * (1.0 - exp(-_f_t / TAU))
		var v: float = v0 * exp(-_f_t / TAU)
		var lo: float = r[a].x
		var hi: float = r[a].y
		if n < lo or n > hi:   # the fling meets an edge: an EDGE spring takes its speed into the stretch and back
			o[a] = n
			_f_axis[a] = false
			off = o
			_edge_spring(a, lo if n < lo else hi, v)
			continue
		o[a] = n
		if absf(v * TAU) > 0.25:   # (less than a quarter unit left to glide: done)
			live = true
		else:
			_f_axis[a] = false
	off = o
	_paint()
	if not live:
		_stop_fling()

# ------------------------------------------------------------------------------------------------ the finger
func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var st := ev as InputEventScreenTouch
		if st.pressed:
			_touch_down(st.index, st.position)
		else:
			_touch_up(st.index, st.position, st.canceled)   # (cancelled by the system: back swipe, shade pull)
		accept_event()
	elif ev is InputEventScreenDrag:
		var sd := ev as InputEventScreenDrag
		_touch_move(sd.index, sd.position)
		accept_event()
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return   # (the mouse events Godot makes from a touch: the touch itself is read above)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_down = true
				_touch_down(-1, mb.position)
			else:
				_mouse_down = false
				_touch_up(-1, mb.position)
			accept_event()
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			_stop_all()
			zoom_about(mb.position, zoom * (WHEEL_K if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / WHEEL_K))
			accept_event()
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION or not _mouse_down:
			return
		_touch_move(-1, mm.position)
		accept_event()
	elif ev is InputEventMagnifyGesture:
		var mg := ev as InputEventMagnifyGesture
		_stop_all()
		zoom_about(mg.position, zoom * mg.factor)
		accept_event()
	elif ev is InputEventPanGesture:
		var pg := ev as InputEventPanGesture
		_stop_all()
		off = _clamped(off + pg.delta * 8.0, zoom)
		_paint()
		accept_event()

# zoom to z keeping the world point under screen point f where it is (the wheel, the PC's pinch)
func zoom_about(f: Vector2, z: float) -> void:
	z = clampf(z, min_zoom, max_zoom)
	var w := to_world(f)
	zoom = z
	off = _clamped(w * zoom - f, zoom)
	_paint()

func _touch_down(i: int, p: Vector2) -> void:
	var was_moving := moving()
	_fingers[i] = p
	if _fingers.size() == 1:
		_start = p
		_travel = 0.0
		_dragging = false
		_pinch = false
		_caught = false
		_vt.reset()
		_vt.add(Time.get_ticks_usec(), p)
		if was_moving:
			# CATCH: a touch on a moving map only stops it where it is (it is never a tap)
			_caught = true   # (caught inside a stretch: it is held there, and goes back when let go)
			_stop_all()
	elif _fingers.size() == 2:
		_begin_pinch()

func _begin_pinch() -> void:
	_stop_all()
	_pinch = true
	_dragging = true
	var ps: Array = _fingers.values()
	var a: Vector2 = ps[0]
	var b: Vector2 = ps[1]
	_p_d0 = maxf(a.distance_to(b), 1.0)
	_p_z0 = zoom
	_last_mid = (a + b) * 0.5
	_p_w = to_world(_last_mid)
	Gesture.claim(self)

func _touch_move(i: int, p: Vector2) -> void:
	if not _fingers.has(i):
		return
	var prev: Vector2 = _fingers[i]
	_fingers[i] = p
	if _pinch and _fingers.size() >= 2:
		var ps: Array = _fingers.values()
		var a: Vector2 = ps[0]
		var b: Vector2 = ps[1]
		var mid := (a + b) * 0.5
		var raw := _p_z0 * a.distance_to(b) / _p_d0
		zoom = _soft_zoom(raw)
		# the world point that was under the midpoint stays under it (a pinch also pans)
		var o := _p_w * zoom - mid
		var r := _range(zoom)
		o.x = _band(clampf(o.x, r[0].x - _mx(0), r[0].y + _mx(0)), 0.0, r[0].x, r[0].y, _mx(0))
		o.y = _band(clampf(o.y, r[1].x - _mx(1), r[1].y + _mx(1)), 0.0, r[1].x, r[1].y, _mx(1))
		off = o
		_last_mid = mid
		_vt.add(Time.get_ticks_usec(), mid)
		_paint()
		return
	if _fingers.size() != 1:
		return
	_vt.add(Time.get_ticks_usec(), p)
	_travel = maxf(_travel, p.distance_to(_start))
	if not _dragging:
		if _travel < SLOP and not _caught:
			return
		if not Gesture.claim(self):
			return
		_dragging = true
		# the travel past SLOP moves the world on this very event (the first SLOP only decided what the touch is)
		var tr := p - _start
		var past := maxf(tr.length() - (0.0 if _caught else SLOP), 0.0)
		_drag_by(-tr.normalized() * past if tr.length() > 0.0 else Vector2.ZERO)
		return
	_drag_by(-(p - prev))

func _drag_by(d: Vector2) -> void:
	var r := _range(zoom)
	off = Vector2(_band(off.x, d.x, r[0].x, r[0].y, _mx(0)), _band(off.y, d.y, r[1].x, r[1].y, _mx(1)))
	_paint()

func _soft_zoom(raw: float) -> float:
	if raw < min_zoom:
		var lim := min_zoom * ZOOM_BAND
		var ex := min_zoom - raw
		return min_zoom - lim * (1.0 - 1.0 / (ex / lim + 1.0))
	if raw > max_zoom:
		var lim2 := max_zoom * ZOOM_BAND
		var ex2 := raw - max_zoom
		return max_zoom + lim2 * (1.0 - 1.0 / (ex2 / lim2 + 1.0))
	return raw

func _settled_off() -> Vector2:
	return _clamped(off, zoom)

func _touch_up(i: int, p: Vector2, canceled: bool = false) -> void:
	if not _fingers.has(i):
		return
	_fingers.erase(i)
	if _pinch:
		if _fingers.size() == 1:   # one finger lifted mid-pinch: the other drags on from where it is
			_pinch = false
			_start = _fingers.values()[0]
			_vt.reset()
			_vt.add(Time.get_ticks_usec(), _start)
			return
		if _fingers.is_empty():
			_pinch = false
			_end_drag(Vector2.ZERO, _last_mid)
		return
	if not _fingers.is_empty():
		return
	if Gesture.owned_by(self):
		Gesture.release(self)
	if canceled:   # the system took the finger: the gesture only ends (it settles where it is), never a tap or a fling
		_dragging = false
		_end_drag(Vector2.ZERO, p)
		return
	if _dragging:
		_vt.add(Time.get_ticks_usec(), p)
		_end_drag(-_vt.velocity(), p)
		_dragging = false
		return
	if not _caught and _travel < SLOP:
		tapped.emit(to_world(p))
	elif _caught:
		_end_drag(Vector2.ZERO, p)   # (a caught stretch goes back)

# let go: a zoom past its limit springs back about the last focus, then the edges and the fling
func _end_drag(v: Vector2, focus: Vector2) -> void:
	if Gesture.owned_by(self):
		Gesture.release(self)
	if zoom < min_zoom - 0.0001 or zoom > max_zoom + 0.0001:
		var zt := clampf(zoom, min_zoom, max_zoom)
		var w := to_world(focus)
		var c := w - (focus - size * 0.5) / zt
		glide_to(c, zt)
		return
	_start_fling(v)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		if not moving() and _fingers.is_empty():
			off = _clamped(off, zoom)
			_paint()
	elif what == NOTIFICATION_EXIT_TREE:
		_stop_fling()
		_fingers.clear()
		if Gesture.owned_by(self):
			Gesture.release(self)
