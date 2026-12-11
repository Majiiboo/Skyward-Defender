class_name BaseDeck
extends Control
# The base as it stands in the fight (Luna's core and four pods, drawn by Backdrop.draw_core_base),
# the one big thing on the Base tab's Loadout: tap a pod to pick it. Under every pod its level (or a
# padlock and the stage that opens it); a whole base theme (Base.THEMES) colours the core and the pod rims; pod 1 is joined to
# the core by a row of gold beads, because the building there shapes the Core Pulse (Base.PULSE).
# No words on it but the levels (2026-11-30: themes and the pulse are pictures, not sentences).
# THE STAR OF THE PAGE (SETTLED 7 Dec, "BASE TAB"): drawn S = 1.3x here (the fight keeps 1.0) on a soft pool of
# light; the pod picked lifts 12% and glows in its building's colour while the other three step back; each level
# pill carries the building's stat icon; a level sends a spark burst off the pod (a new look: a bigger one).
# Its idle motion is an ambient loop (Motion.ambient): it parks with the screen, off screen and in battery saver,
# where the deck is drawn still and complete (the lift and the dim at their end, no flash left on).

signal pod_tapped(i: int)

const H := 262.0
const BASE_Y := 184.0
const S := 1.3              # the base's size on this page (Backdrop.draw_core_base `s`)
const LIFT_DIM := 0.6       # how far the pods not picked step back (Backdrop._dim_tint)

var pods: Array = []        # as Backdrop.draw_core_base wants them
var theme_tint := Color(0, 0, 0, 0)   # the colour of a theme fielded whole (alpha 0 = none)
var sel := 0                # the slot picked
var locked: Array = []      # per slot: "" or the words under a closed pod ("Stage 10")
var pulse := ""             # "" = no mark; "on" = slot 1 shapes the pulse; "off" = the pulse is not open yet
# THE FIRST MINUTES (first_minutes.gd, 10 Dec): before a new save's first building the deck is ASLEEP (Luna's base
# dimmed, the pool of light low) and its first pad wears a soft SOCKET ring that breathes ("something goes here"); when
# the building lands the base WAKES: a soft ring of light runs outward across the deck and the light rises (wake).
# The core's own light stays out until the fight's lesson (dark). Battery saver / Reduce motion: the ring stands
# still, the light is simply where it ends.
var sleep_to := 0.0         # 1 = asleep (set by the page: first_state)
var dark_to := 0.0          # 1 = the core's light out
var socket := -1            # the pad that asks for the first building (-1 = none)
var _sleep := 0.0
var _dark := 0.0
var _wake := -1.0           # 0..1 through the wake ring (-1 = none)
var _wake_at := 0
const WAKE_S := 0.9
var _t := 0.0
var _lock_tex: Texture2D
var _sparks: Array = []     # {"i": pod, "a": angle, "v": speed, "age": s, "life": s, "col": Color, "r": px}

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_lock_tex = UIKit.ic("ui_padlock")   # loaded now: a picture first loaded inside a draw shows white
	# (w2_base) on a page wider than 480 the base is drawn bigger (k = width / 480): the deck grows as tall with it and
	# the base stands as far down, so its pods no longer reach up over the sub-tabs (at 864 wide they did). 480 = as before.
	resized.connect(func() -> void:
		var want: float = H * _kw()
		if not is_equal_approx(custom_minimum_size.y, want):
			custom_minimum_size.y = want)

func _kw() -> float:
	return maxf(1.0, size.x / 480.0)

func _base_y() -> float:
	return BASE_Y * _kw()

func _ready() -> void:
	if UIKit.mo() != null:
		UIStates.idle(self, _run, _park)   # (the shared kit's idle tier: the deck is the star)

# may anything move now? (the Motion autoload is there, and neither battery saver nor "Remove animations" is on)
static func moving_ok() -> bool:
	var m := UIKit.mo()
	return m != null and m.ambient_allowed()

# new pod data from the page (the deck itself is kept, so its motion never restarts)
func show_pods(p: Array, theme_col: Color, lock_words: Array, picked: int, pulse_mark: String) -> void:
	var was := pods
	pods = p
	theme_tint = theme_col
	locked = lock_words
	sel = picked
	pulse = pulse_mark
	var still := not BaseDeck.moving_ok()
	for i in pods.size():
		var pd: Dictionary = pods[i]
		var id := String(pd.get("id", ""))
		if id != "" and Base.BUILDINGS.has(id):
			pd["icon"] = Base.stat_icon(id)   # loaded here, not in the draw
		var old: Dictionary = was[i] if i < was.size() else {}
		pd["lift"] = float(old.get("lift", 0.0))
		pd["dim"] = float(old.get("dim", 0.0))
		if still:   # nothing moves: the deck shows where it ends
			pd["lift"] = _lift_to(i)
			pd["dim"] = _dim_to(i)
			pd["flash"] = 0.0
	queue_redraw()

# THE FIRST MINUTES: how the deck stands (asleep 0..1, the core's light out 0..1, the pad that asks for a building).
# `now`: no easing (the page has just been built).
func first_state(sleep_k: float, dark_k: float, socket_pod: int, now: bool = false) -> void:
	sleep_to = sleep_k
	dark_to = dark_k
	socket = socket_pod
	if now or not BaseDeck.moving_ok():
		_sleep = sleep_to
		_dark = dark_to
	queue_redraw()

# the first building has landed on pad i: the ring of light runs out across the deck, the light rises
func wake(i: int) -> void:
	_wake_at = i
	_wake = 0.0 if BaseDeck.moving_ok() else -1.0
	queue_redraw()

# (w2_base, 10 Dec; AUDIT-au_base.md finding 2) A NEW BUILDING LANDS on pod i: a shaft of light falls onto the pad, the
# pad lights in the building's colour, one ring runs out round it and its sparks fly (the big burst). Once, LAND_S long
# (a big moment of the motion set, 0.6-1.0 s); the page takes taps the whole time. Reduce motion / Battery saver: none.
const LAND_S := 0.8
var _land := -1.0           # 0..1 through the landing (-1 = none)
var _land_at := 0
func land(i: int) -> void:
	if i < 0 or i >= pods.size() or not BaseDeck.moving_ok():
		return
	_land_at = i
	_land = 0.0
	burst(i, true)
	queue_redraw()

func landing() -> bool:
	return _land >= 0.0

# where the socket pad is on the screen, as a square a finger can hit (the guided walk lights it)
func socket_rect() -> Rect2:
	if socket < 0 or socket >= pods.size():
		return Rect2()
	var r: float = maxf(Backdrop.POD_D * 0.5 * (size.x / 480.0) * S + 8.0, 30.0)
	var sq := Rect2(pod_screen(socket) - Vector2(r, r), Vector2(r, r) * 2.0)
	var ring := socket_ring_rect(socket)   # (nightui) the walk lights the pad AND Luna's socket ring round it
	return sq if ring.size == Vector2.ZERO else sq.merge(Rect2(get_global_rect().position + ring.position, ring.size).grow(4.0))

func _lift_to(i: int) -> float:
	return 1.0 if i == sel and i < pods.size() and bool(Dictionary(pods[i]).get("open", false)) else 0.0

func _dim_to(i: int) -> float:
	return 0.0 if i == sel else LIFT_DIM

# a level went in on pod i: sparks fly off it in its colour (`big`: a new look, twice as many, further)
func burst(i: int, big: bool = false) -> void:
	if i < 0 or i >= pods.size() or not BaseDeck.moving_ok():
		return
	var col: Color = Color(Dictionary(pods[i]).get("col", UIKit.CYAN))
	var n := 28 if big else 16
	for j in n:
		var a := TAU * (float(j) + randf() * 0.6) / float(n)
		_sparks.append({"i": i, "a": a, "v": (230.0 if big else 160.0) * (0.6 + 0.6 * randf()), "age": 0.0,
			"life": (0.85 if big else 0.6) * (0.7 + 0.5 * randf()), "col": col.lerp(Color.WHITE, 0.35 + randf() * 0.4), "r": 2.2 + 1.6 * randf()})
	queue_redraw()

func _run(dt: float) -> void:
	_t += dt
	var f := 1.0 - exp(-dt * 12.0)
	for i in pods.size():
		var pd: Dictionary = pods[i]
		if float(pd.get("flash", 0.0)) > 0.0:   # a pod that just got a building or a level flashes once and settles (the page sets "flash")
			pd["flash"] = maxf(0.0, float(pd.flash) - dt * 2.4)
		pd["lift"] = lerpf(float(pd.get("lift", 0.0)), _lift_to(i), f)
		pd["dim"] = lerpf(float(pd.get("dim", 0.0)), _dim_to(i), f)
	var fs := 1.0 - exp(-dt * 3.0)   # (the base wakes over about a second)
	_sleep = lerpf(_sleep, sleep_to, fs)
	_dark = lerpf(_dark, dark_to, fs)
	if _wake >= 0.0:
		_wake += dt / WAKE_S
		if _wake >= 1.0:
			_wake = -1.0
	if _land >= 0.0:
		_land += dt / LAND_S
		if _land >= 1.0:
			_land = -1.0
	var j := 0
	while j < _sparks.size():
		var sp: Dictionary = _sparks[j]
		sp["age"] = float(sp.age) + dt
		if float(sp.age) >= float(sp.life):
			_sparks.remove_at(j)
			continue
		j += 1
	queue_redraw()

# the screen rests (or battery saver): the deck stops where it ends, complete
func _park() -> void:
	for i in pods.size():
		var pd: Dictionary = pods[i]
		pd["flash"] = 0.0
		pd["lift"] = _lift_to(i)
		pd["dim"] = _dim_to(i)
	_sparks.clear()
	_sleep = sleep_to
	_dark = dark_to
	_wake = -1.0
	_land = -1.0
	queue_redraw()

func _pod(i: int) -> Vector2:
	return Backdrop.pod_pos(i, size.x, _base_y(), S)

# where pod i is on the screen (a building flies there when it is placed)
func pod_screen(i: int) -> Vector2:
	return get_global_rect().position + _pod(i)

# a pod is TAPPED: picked on the lift, where it was pressed (2026-12-04: on the press, a swipe that started on the
# base picked a pod, and a second one opened the picker over the page, so the swipe went nowhere). A drag the
# pager or a list takes sends this control a lift far away (Gesture.cancel_press): no tap.
var _press_pod := -1
var _press_at := Vector2.ZERO

func _pod_at(p: Vector2) -> int:
	var k := size.x / 480.0
	for i in pods.size():
		if p.distance_to(_pod(i)) < maxf(40.0 * k * S, 30.0):
			return i
	return -1

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if mb.pressed:
			_press_pod = _pod_at(mb.position)
			_press_at = mb.position
			if _press_pod >= 0:
				accept_event()
			return
		var i := _press_pod
		_press_pod = -1
		if i >= 0 and mb.position.distance_to(_press_at) < Gesture.SLOP * 2.0 and _pod_at(mb.position) == i:
			pod_tapped.emit(i)
			accept_event()

# (nightui, 11 Dec) THE SOCKET RING: Luna's painted ring (fx/ui/pad_socket_ring.png, tools/cut_night_ui.gd), a thin
# dark-metal ellipse with cyan lights at a flat angle, laid on the deck round every EMPTY pad (open, nothing built), so
# the pad reads as sitting in a socket that waits for a building. Her ring is cut in two along its long middle (crop and
# place only): the far half is drawn BEFORE the base (the pad covers it), the near half AFTER it (it runs across the
# pad's foot), so the pad stands inside the ring. The pad that asks for the first building (`socket`) wears it at full
# light with a faint cyan glow under it, breathing gently (alpha and a few per cent of size, one breath in
# SOCK_BREATH_S; inside the motion set's ambient tier); every other empty pad wears it still and quieter. Reduce motion /
# Battery saver: still. Key, crop, scale, place, fade only: nothing of hers is redrawn.
const SOCK_TEX: Texture2D = preload("res://fx/ui/pad_socket_ring.png")
const SOCK_W := 1.24          # the ring's width / the pad's diameter
const SOCK_DY := 0.92         # its middle below the pad's middle, in pad radii: the near arc runs on the deck under the pad's rim, its tips out at the sides (rv_nightui; 0.62 laid it across the pad's face)
const SOCK_BREATH_S := 2.9
const SOCK_FACE_R := 1.1      # (rv_nightui) the asking pad's face light: its radius in pad radii ...
const SOCK_FACE_A := 0.09     # ... and its light, from this to twice this with the breath
const SOCK_FADE_S := 0.45     # (rv_nightui) a ring fades out over this when its pad gets its building
var _sock_k := {}             # pod -> its ring's light 0..1 (the fade)
var _sock_t := -1.0
const SOCK_IDLE_A := 0.85     # an empty pad that is not the one asked for (rv_nightui: 0.55 left only a grey thread on the dark deck)

# one breath of the asking socket, 0..1 (still: 0.7)
func _sock_breath() -> float:
	return 0.5 + 0.5 * sin(_t * TAU / SOCK_BREATH_S) if BaseDeck.moving_ok() else 0.7

func _sock_on(i: int) -> bool:
	var pd: Dictionary = pods[i]
	return bool(pd.get("open", false)) and pd.get("tex") == null

# (rv_nightui) a ring FADES out when its pad gets a building (over SOCK_FADE_S), not popping off; Reduce motion: at once.
# Called once a frame from the far pass.
func _sock_fade_step() -> void:
	var dt: float = clampf(_t - _sock_t, 0.0, 0.1) if _sock_t >= 0.0 else 0.0
	_sock_t = _t
	for i in pods.size():
		var on := 1.0 if _sock_on(i) else 0.0
		if not _sock_k.has(i) or on > 0.0 or not BaseDeck.moving_ok():
			_sock_k[i] = on   # (a ring comes back at once: a pad only empties when the page is rebuilt)
		else:
			_sock_k[i] = move_toward(float(_sock_k[i]), 0.0, dt / SOCK_FADE_S)

func _draw_sockets(ks: float, near: bool) -> void:
	var tw: float = SOCK_TEX.get_width()
	var th: float = SOCK_TEX.get_height()
	if not near:
		_sock_fade_step()
	for i in pods.size():
		var kf: float = float(_sock_k.get(i, 0.0))
		if kf <= 0.0:
			continue
		var pd: Dictionary = pods[i]
		if not bool(pd.get("open", false)):
			continue
		var a := SOCK_IDLE_A
		var sc := 1.0
		var br := 0.0
		if i == socket:
			br = _sock_breath()
			a = lerpf(0.72, 1.0, br)
			sc = lerpf(1.0, 1.04, br)
		a *= kf
		var r: float = Backdrop.POD_D * 0.5 * ks * (1.0 + 0.12 * clampf(float(pd.get("lift", 0.0)), 0.0, 1.0))
		var w: float = r * 2.0 * SOCK_W * sc
		var h: float = w * th / tw
		var c := _pod(i) + Vector2(0.0, r * SOCK_DY)
		if not near and i == socket:   # the asking pad: a faint cyan light on the deck under it, breathing with the ring
			Backdrop.soft_glow(self, c, w * 0.42, Color(0.35, 0.85, 1.0, (0.14 + 0.12 * br) * kf))
		if near and i == socket:   # (rv_nightui) ... and a soft cyan light on the pad's own face, so the pad that asks reads lit, not a black hole
			Backdrop.soft_glow(self, _pod(i), r * SOCK_FACE_R, Color(0.35, 0.85, 1.0, (SOCK_FACE_A + SOCK_FACE_A * br) * kf))
		var top := c - Vector2(w, h) * 0.5
		# a pod beside the core (its ring reaches under the dome): its near half is cut at the dome's edge (below), so it
		# does not run across the dome
		var behind: bool = Rect2(top, Vector2(w, h)).intersects(_core_rect())
		if near and not behind:
			draw_texture_rect_region(SOCK_TEX, Rect2(top + Vector2(0.0, h * 0.5), Vector2(w, h * 0.5)), Rect2(0.0, th * 0.5, tw, th * 0.5), Color(1, 1, 1, a))
		elif near:
			# (rv_nightui) a pod beside the dome (pads 2 and 3): its near half drawn last, but only the part of it OUTSIDE
			# the dome's own outline at that height (a crop of her ring, cut at the dome's edge), so the dome still stands
			# in front of it; before, the whole ring went behind the dome and the pad and none of it was seen
			var hr := Rect2(top + Vector2(0.0, h * 0.5), Vector2(w, h * 0.5))
			var sp := _dome_span(hr.position.y, hr.end.y)
			if sp.y <= sp.x:
				draw_texture_rect_region(SOCK_TEX, hr, Rect2(0.0, th * 0.5, tw, th * 0.5), Color(1, 1, 1, a))
			elif c.x < sp.x:   # the pod left of the dome: the ring up to the dome's left edge
				var x1: float = minf(sp.x, hr.end.x)
				if x1 > hr.position.x:
					var f: float = (x1 - hr.position.x) / w
					draw_texture_rect_region(SOCK_TEX, Rect2(hr.position, Vector2(x1 - hr.position.x, hr.size.y)), Rect2(0.0, th * 0.5, tw * f, th * 0.5), Color(1, 1, 1, a))
			elif c.x > sp.y:   # ... right of it: from the dome's right edge on
				var x0: float = maxf(sp.y, hr.position.x)
				if x0 < hr.end.x:
					var f0: float = (x0 - hr.position.x) / w
					draw_texture_rect_region(SOCK_TEX, Rect2(Vector2(x0, hr.position.y), Vector2(hr.end.x - x0, hr.size.y)), Rect2(tw * f0, th * 0.5, tw * (1.0 - f0), th * 0.5), Color(1, 1, 1, a))
		else:
			draw_texture_rect_region(SOCK_TEX, Rect2(top, Vector2(w, h * 0.5)), Rect2(0.0, 0.0, tw, th * 0.5), Color(1, 1, 1, a))

# the core picture's rect on the deck (as Backdrop._draw_core_art places it)
func _core_rect() -> Rect2:
	var kc: float = size.x / 480.0 * Backdrop.core_scale(S)
	var cw: float = Backdrop.CORE_W * kc
	var ch: float = cw * Backdrop.CORE_ASPECT
	var eye := Backdrop.core_eye(size.x, _base_y(), S)
	return Rect2(eye - Vector2(cw * Backdrop.CORE_EYE_IN.x, ch * Backdrop.CORE_EYE_IN.y), Vector2(cw, ch))

# (rv_nightui) the dome's own outline: the widest left..right of the core picture's opaque pixels between two heights
# (local), Vector2(x0, x1); x1 <= x0 = the dome is not there. Read once from base/core.png (imported lossless).
static var _core_img: Image = null
func _dome_span(y0: float, y1: float) -> Vector2:
	var cr := _core_rect()
	var key := Vector4(roundf(y0), roundf(y1), roundf(cr.position.y), roundf(cr.size.x))
	if _span_cache.has(key):
		return _span_cache[key]
	var out := _dome_span_scan(cr, y0, y1)
	if _span_cache.size() > 64:
		_span_cache.clear()
	_span_cache[key] = out
	return out

var _span_cache := {}

func _dome_span_scan(cr: Rect2, y0: float, y1: float) -> Vector2:
	if _core_img == null:
		var tx := Backdrop.base_art("core")
		if tx == null:
			return Vector2(1, 0)
		_core_img = tx.get_image()
		if _core_img == null:
			return Vector2(1, 0)
		if _core_img.is_compressed():
			_core_img.decompress()
	var iw := _core_img.get_width()
	var ih := _core_img.get_height()
	var lo := INF
	var hi := -INF
	for s in 5:
		var y: float = lerpf(y0, y1, float(s) / 4.0)
		var py := int((y - cr.position.y) / cr.size.y * ih)
		if py < 0 or py >= ih:
			continue
		for px in iw:
			if _core_img.get_pixel(px, py).a > 0.5:
				lo = minf(lo, cr.position.x + float(px) / iw * cr.size.x)
				break
		for q in iw:
			var px := iw - 1 - q
			if _core_img.get_pixel(px, py).a > 0.5:
				hi = maxf(hi, cr.position.x + float(px + 1) / iw * cr.size.x)
				break
	return Vector2(lo, hi) if hi > lo else Vector2(1, 0)

# where the socket ring of pod i lies on the deck (local; Rect2() = no ring there), for tests and the walk's light
func socket_ring_rect(i: int) -> Rect2:
	if i < 0 or i >= pods.size() or not _sock_on(i):
		return Rect2()
	var r: float = Backdrop.POD_D * 0.5 * (size.x / 480.0) * S
	var w: float = r * 2.0 * SOCK_W
	var h: float = w * SOCK_TEX.get_height() / float(SOCK_TEX.get_width())
	return Rect2(_pod(i) + Vector2(0.0, r * SOCK_DY) - Vector2(w, h) * 0.5, Vector2(w, h))

func _draw() -> void:
	var k := size.x / 480.0
	var ks := k * S
	var font := UIKit.title_font()
	var eye := Backdrop.core_eye(size.x, _base_y(), S)
	# the pool of light the base stands on: a wide soft ellipse under the core and the pods (a theme fielded whole
	# tints it), and a faint rim where it meets the page
	var pool_col := Color(theme_tint, 1.0) if theme_tint.a > 0.0 else Color(0.38, 0.62, 1.0)
	var pc := Vector2(size.x * 0.5, _base_y() - 8.0 * ks)
	draw_set_transform(pc, 0.0, Vector2(1.0, 0.3))
	var lit: float = lerpf(1.0, 0.3, _sleep) * lerpf(1.0, 0.8, _dark)   # THE FIRST MINUTES: the page's light (asleep: low; it rises a notch as the base wakes)
	for g in 10:
		var u := float(g) / 10.0
		draw_circle(Vector2.ZERO, lerpf(size.x * 0.5, size.x * 0.08, u), Color(pool_col, (0.03 + 0.016 * u) * lit))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var rim := PackedVector2Array()
	for q in 73:
		var qa := TAU * q / 72.0
		rim.append(pc + Vector2(cos(qa) * size.x * 0.45, sin(qa) * size.x * 0.45 * 0.3))
	draw_polyline(rim, Color(pool_col, 0.2 * lit), 1.5, true)
	# slot 1's conduit to the core: a row of gold beads running pod -> core, behind everything
	if pulse != "" and pods.size() > 0:
		var a := _pod(0)
		var col := UIKit.GOLD if pulse == "on" else UIKit.SOFT
		var bow := (a + eye) * 0.5 + Vector2(0, 26.0 * ks)
		for j in 9:
			var u := fposmod(j / 9.0 + (_t * 0.25 if pulse == "on" else 0.0), 1.0)
			var p := a.lerp(bow, u).lerp(bow.lerp(eye, u), u)
			draw_circle(p, 2.0 * ks, Color(col, 0.25 + 0.55 * sin(u * PI)))
	_draw_sockets(ks, false)   # (nightui) the far half of Luna's socket ring round every empty pad, BEFORE the base (the pad covers it)
	Backdrop.fm_sleep = _sleep
	Backdrop.fm_dark = _dark
	Backdrop.draw_core_base(self, size.x, _base_y(), size.y, _t, pods, 1.0, theme_tint, S)
	Backdrop.fm_sleep = 0.0
	Backdrop.fm_dark = 0.0
	_draw_sockets(ks, true)   # (nightui) ... and its near half AFTER the base, across the pad's foot
	if _wake >= 0.0 and _wake_at < pods.size():   # THE BASE WAKES: a soft ring of light runs out from the pad across the whole deck
		var wp := _pod(_wake_at)
		var we := 1.0 - pow(1.0 - _wake, 3.0)
		var wr := lerpf(Backdrop.POD_D * 0.5 * ks, size.x * 0.95, we)
		var wa := (1.0 - _wake) * (1.0 - _wake)
		draw_arc(wp, wr, 0.0, TAU, 96, Color(0.85, 0.95, 1.0, 0.75 * wa), 5.0, true)
		draw_arc(wp, wr - 6.0 * k, 0.0, TAU, 96, Color(0.6, 0.8, 1.0, 0.3 * wa), 12.0, true)
	if _land >= 0.0 and _land_at < pods.size():   # A NEW BUILDING LANDS (land): the shaft, the lit pad, one ring
		var lp := _pod(_land_at)
		var lr := Backdrop.POD_D * 0.5 * ks
		var lc: Color = Color(Dictionary(pods[_land_at]).get("col", UIKit.CYAN)).lerp(Color.WHITE, 0.35)
		var shaft: float = clampf(_land / 0.12, 0.0, 1.0) * clampf((0.55 - _land) / 0.35, 0.0, 1.0)   # up fast, gone by 0.55
		if shaft > 0.0:
			var top_w := lr * 0.35
			var poly := PackedVector2Array([lp + Vector2(-top_w, -lp.y), lp + Vector2(top_w, -lp.y), lp + Vector2(lr * 0.9, 0.0), lp + Vector2(-lr * 0.9, 0.0)])
			var cols := PackedColorArray([Color(lc, 0.0), Color(lc, 0.0), Color(lc, 0.34 * shaft), Color(lc, 0.34 * shaft)])
			draw_polygon(poly, cols)
		var glow: float = sin(clampf(_land, 0.0, 1.0) * PI)
		Backdrop.soft_glow(self, lp, lr * 1.6, Color(lc, 0.5 * glow))
		var ru: float = clampf((_land - 0.1) / 0.9, 0.0, 1.0)   # the ring leaves as the building touches down
		if ru > 0.0:
			var re := 1.0 - pow(1.0 - ru, 3.0)
			draw_arc(lp, lerpf(lr, lr * 2.6, re), 0.0, TAU, 64, Color(lc, 0.85 * (1.0 - ru)), 3.0 * k, true)
	for i in pods.size():
		var p := _pod(i)
		var pd: Dictionary = pods[i]
		var open: bool = bool(pd.get("open", false))
		var pk := ks * (1.0 + 0.12 * float(pd.get("lift", 0.0)))
		var r := Backdrop.POD_D * 0.5 * pk
		if i == sel and not open:   # a closed pod picked: a thin white ring that breathes (an open one glows in its colour)
			draw_arc(p, r + (4.0 + 1.5 * sin(_t * 3.0)) * k, 0.0, TAU, 48, Color(1, 1, 1, 0.7), 1.5, true)
		# its number, on a small dark disc at the top left of the pod
		var n := p + Vector2(-0.8, -0.8) * r
		draw_circle(n, 10.0, Color(0.04, 0.07, 0.13, 0.95))
		draw_arc(n, 10.0, 0.0, TAU, 20, Color(Color(pd.get("col", UIKit.CYAN)), 0.9) if open else UIKit.SOFT, 1.2, true)
		draw_string(font, n + Vector2(-10.0, 4.5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, UIKit.TEXT)
		# under the pod: its level on a small dark pill with the building's stat icon, or a padlock and the stage
		# that opens it (the two inner pods stand against the dome: theirs sits above them)
		var inner: bool = i == 1 or i == 2
		var under := p + (Vector2(0.0, -r - 23.0) if inner else Vector2(0.0, r + 5.0))
		var words: String = String(locked[i]) if i < locked.size() else ""
		if words != "":
			var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 16.0
			draw_style_box(UIKit.pill(Color(0.03, 0.05, 0.09, 0.85), 8, Vector2.ZERO), Rect2(under + Vector2(-w * 0.5 - 4.0, 0.0), Vector2(w + 8.0, 17.0)))
			if _lock_tex != null:
				draw_texture_rect(_lock_tex, Rect2(under + Vector2(-w * 0.5, 2.5), Vector2(12.0, 12.0)), false, Color(UIKit.SOFT, 0.95))
			draw_string(font, under + Vector2(-w * 0.5 + 15.0, 13.0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UIKit.SOFT)
		elif open and int(pd.get("level", 0)) > 0:
			var lv_txt := "Lv.%d" % int(pd.level)
			var gold: bool = bool(pd.get("evo", false))
			var ic: Texture2D = pd.get("icon", null)
			var tw := font.get_string_size(lv_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var w := tw + (17.0 if ic != null else 0.0) + 14.0
			var x0 := under.x - w * 0.5
			var faded := 1.0 - 0.35 * float(pd.get("dim", 0.0))
			draw_style_box(UIKit.pill(Color(0.03, 0.05, 0.09, 0.85), 8, Vector2.ZERO), Rect2(Vector2(x0, under.y), Vector2(w, 18.0)))
			var tx := x0 + 7.0
			if ic != null:
				draw_texture_rect(ic, Rect2(Vector2(tx, under.y + 2.5), Vector2(13.0, 13.0)), false, Color(1, 1, 1, faded))
				tx += 17.0
			draw_string(font, Vector2(tx, under.y + 13.5), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(UIKit.GOLD if gold else UIKit.TEXT, faded))
	# the sparks of a level (over everything)
	for sp in _sparks:
		var u: float = float(sp.age) / float(sp.life)
		var c: Vector2 = _pod(int(sp.i))
		var dir := Vector2(cos(float(sp.a)), sin(float(sp.a)))
		var d: float = float(sp.v) * float(sp.age) * (1.0 - 0.45 * u) * k
		var from := c + dir * (Backdrop.POD_D * 0.5 * ks + d)
		var a: float = 1.0 - u * u
		draw_line(from, from + dir * (8.0 + 10.0 * (1.0 - u)) * k, Color(Color(sp.col), a), float(sp.r), true)
		draw_circle(from + dir * (8.0 + 10.0 * (1.0 - u)) * k, float(sp.r) * 0.9, Color(1, 1, 1, a * 0.9))
