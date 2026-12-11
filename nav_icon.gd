class_name NavIcon
extends Control
# One bottom-bar tab icon, drawn from Luna's parts (LUNA-BRIEF-nav-icons.md round 2, cut by
# tools/cut_nav3.gd into icons/nav3/<kind>_<part>.png, every part of an icon on the same square so
# they stack). The open tab is in full colour and plays its own MOVE when opened, then a small IDLE
# move every few seconds and a gentle float; closed tabs are soft grey shapes (nav_icon.gdshader).
# Moves follow Rudy's demo (claude.ai/artifact/96yTzLebGhRXcLsRL1dcve):
#   store   the supply pod hops, its two halves part on the core of light (rays from Luna's open picture),
#           sparks fly out; while the tab is open the halves stay a little apart
#   heroes  the pilot drops in, looks up, a shine runs across the visor, the ear light blinks
#   battle  the four ticks spin in and lock on, the red rings pulse, a ring ripples out
#   modes   the planet bobs, a shine runs along its ring, a moon orbits (behind it, then in front)
#   quests  the clip snaps down, the ticks pop in one by one, then the third (a quest to claim)
#
#
# ROUND 4 (Luna's new set, brief "Luna to-do 3 Dec/9 bottom bar icons"; cut by tools/cut_nav4.gd into
# icons/nav4/<kind>.png + <kind>_<piece>.png): a tab whose icons/nav4/<kind>.png is there uses it, else nav3
# as before (source_of). With all its pieces it plays its own short move (MOVE4_S) and a calm idle:
#   store   the lid lifts and the gem flashes      heroes  the visor lights and the helmet tilts
#   battle  the blasters cross in, the target pulses   modes  the ring spins round the planet
#   quests  the scroll unrolls a little and the medal swings
# Only the whole picture (pieces missing): a scale pop and a glow. Battery saver: idles half as often and
# half as big, no float. Every keyframe list is a const (nothing allocated a frame).
# hub.gd: NavIcon.pictures_ready() (all pictures there) -> icon := NavIcon.new(); icon.setup(kind);
#         icon.set_open(on, play_move)

const DIR := "res://icons/nav3/"
const PARTS := {
	"store": ["core", "left", "right", "open"],
	"heroes": ["body", "head", "visor", "light"],
	"battle": ["disc", "rings", "ticks"],
	"modes": ["ring_back", "planet", "ring_front"],
	"quests": ["board", "clip", "tick_1", "tick_2", "tick_3"],
}
const MOVE_S := 1.5                     # the open move's length
const IDLE_S := {"store": 4.2, "heroes": 3.8, "battle": 3.0, "modes": 5.0, "quests": 4.6}   # idle every n s
const IDLE_LEN := 1.3
const CLOSED_K := 0.82                  # a closed icon's size against an open one
const FILL := 0.86                      # an open icon's share of this control's short side
const FIT4 := {"store": 0.84, "quests": 0.92}   # Luna's nav4 icons that are wide and square-cornered: a little smaller, so they sit inside the round socket
const NECK := Vector2(0.5, 0.57)        # the pilot's head turns round this point
const STORE_OPEN_DX := 0.062            # the pod: how far each half moves to stand as on the open picture (tools/cut_nav3.gd prints it; the vault pod since 2026-12-01)
const STORE_REST := 0.3                 # ... and the share of that it keeps while the Store tab is open
# the moon's path = the ring (measured on Luna's two ring halves): centre, half axes, tilt
const RING_C := Vector2(0.495, 0.503)
const RING_A := 0.468
const RING_B := 0.11
const RING_TILT := 0.3473               # 19.9 degrees: her ring dips to the right
const SPARKS := [[-0.2, -0.2, 0.42], [0.02, -0.28, 0.48], [0.21, -0.19, 0.54], [-0.11, -0.1, 0.6], [0.13, -0.09, 0.66]]
const CYAN := UIKit.CYAN   # (tokens: selection blue; the hot cyan retired from the interface)

var kind := ""
var lit := 0.0                          # 0 closed (grey, small) .. 1 open (colour, full size)
var _tex := {}
var _moon: Texture2D
var _spark: Texture2D
var _box := {}                          # part -> used rect as shares of the square (pivots, shine bands)
var _open := false
var _move := -1.0                       # seconds into the open move (-1 = none)
var _idle := -1.0                       # seconds into an idle move (-1 = none)
var _idle_wait := 0.0
var _time := 0.0
var _mat: ShaderMaterial
# set by hub.gd for the floating crystal bar (nav_dock.gd): bigger icons, a closed look in soft full colour,
# and how far an open icon rides up into the socket's bowl
var big := 1.0                          # size against the old bar
var lift := 7.0                         # px an open icon rides up (clear of its name)
var lift_closed := 0.0                  # ... and a closed one
var soft := false
# seated = the size and the lift follow the SOCKET (1 = it stands right under this icon), not the tap: the icon
# rises into the bowl as the socket arrives and settles back down as it leaves. Colour still follows the tap.
var seated := false
var seat := 0.0:
	set(v):
		if absf(v - seat) > 0.0005 or absf(v - _seat_shown) > 0.0005:
			set_process(true)
		seat = v
var _seat_shown := 0.0

static var _boxes := {}   # picture path -> the part of it that is not see-through (0..1)

var _src := "nav3"                      # where this icon's pictures come from: "nav3", "nav4" (pieces), "nav4_whole"
var _lite := false                      # battery saver (Perf.lite) when set up: calmer idle, no float
var _still_idle := false                # reduced motion when set up (Motion.reduced): the open icon stands still between taps
var _move_len := MOVE_S
var _idle_len := IDLE_LEN
var _drawn_seat := -1.0                 # the seat and the colour the last frame was drawn at
var _drawn_lit := -1.0                  # (battery saver: no redraw while nothing moves)

# ---- round 4 (icons/nav4) ----
const DIR4 := "res://icons/nav4/"
const PARTS4 := {   # in drawing order (back to front); keep in step with tools/cut_nav4.gd SETS
	"store": ["body", "lid", "gem"],
	"heroes": ["helmet", "visor"],
	"battle": ["target", "left", "right"],
	"modes": ["ring_back", "planet", "ring_front"],
	"quests": ["scroll", "ribbon", "medal"],
}
const MOVE4_S := 1.1                    # a nav4 tap move's length
const IDLE4_LEN := 0.9                  # ... and its idle's
const WHOLE := "whole"                  # the key of the whole picture in _tex / _box
const TARGET_RING := Color(0.55, 0.92, 1.0)   # Battle's tap ripple: the cyan of the new ring (Rudy 2026-12-03: no red on the bar)
# keyframes [[t, value], ...] (consts: shared, read-only, never built a frame)
const K4_POP := [[0.0, 0.78], [0.22, 1.1], [0.42, 0.98], [0.55, 1.0]]
const K4_HOP := [[0.0, 0.06], [0.22, -0.06], [0.42, 0.0]]
const K4_GLOW := [[0.0, 0.0], [0.2, 1.0], [0.7, 0.0]]
const K4_BREATHE := [[0.0, 0.0], [0.4, 1.0], [0.8, 0.0]]
const K4_LID := [[0.0, 0.0], [0.18, 1.0], [0.55, 1.0], [0.8, 0.0]]
const K4_LID_IDLE := [[0.0, 0.0], [0.3, 0.45], [0.75, 0.0]]
const K4_FLASH := [[0.0, 0.0], [0.12, 1.0], [0.5, 0.0]]
const K4_TILT := [[0.0, 0.0], [0.2, -0.16], [0.45, 0.07], [0.65, 0.0]]
const K4_TILT_IDLE := [[0.0, 0.0], [0.35, -0.06], [0.85, 0.0]]
const K4_VISOR := [[0.0, 0.0], [0.15, 1.0], [0.6, 0.3], [0.8, 0.0]]
const K4_VISOR_IDLE := [[0.0, 0.0], [0.3, 0.6], [0.85, 0.0]]
const K4_IN := [[0.0, 1.0], [0.3, -0.1], [0.45, 0.0]]
const K4_FADE_IN := [[0.0, 0.0], [0.18, 1.0]]
const K4_PULSE := [[0.0, 0.0], [0.15, 1.0], [0.4, 0.0]]
const K4_PULSE_IDLE := [[0.0, 0.0], [0.3, 1.0], [0.7, 0.0]]
const K4_RECOIL := [[0.0, 0.0], [0.08, 1.0], [0.4, 0.0]]
const K4_RING_ROT := [[0.0, -0.6], [0.45, 0.06], [0.7, 0.0]]
const K4_RING_SY := [[0.0, 0.35], [0.45, 1.06], [0.7, 1.0]]
const K4_BOB := [[0.0, 0.0], [0.45, -1.0], [0.9, 0.0]]
const K4_UNROLL := [[0.0, 0.82], [0.3, 1.06], [0.5, 1.0]]
const K4_UNROLL_IDLE := [[0.0, 1.0], [0.35, 1.025], [0.8, 1.0]]
const K4_SWING := [[0.0, 0.0], [0.15, 0.35], [0.35, -0.22], [0.55, 0.12], [0.75, -0.05], [0.9, 0.0]]
const K4_SWING_IDLE := [[0.0, 0.0], [0.2, 0.12], [0.45, -0.08], [0.7, 0.03], [0.85, 0.0]]

# Which pictures a tab uses. has = "is this picture there" (ResourceLoader.exists in the game; smoke passes a
# made-up list). Luna's nav4 wins as soon as its whole picture is there; with every piece too it animates them.
static func pick_source(k: String, has: Callable) -> String:
	if PARTS4.has(k) and bool(has.call(DIR4 + k + ".png")):
		for p in PARTS4[k]:
			if not bool(has.call(DIR4 + "%s_%s.png" % [k, p])):
				return "nav4_whole"
		return "nav4"
	if not PARTS.has(k):
		return ""
	for p in PARTS[k]:
		if not bool(has.call(DIR + "%s_%s.png" % [k, p])):
			return ""
	if k == "modes" and not bool(has.call(DIR + "modes_moon.png")):
		return ""
	if k == "store" and not bool(has.call(DIR + "spark.png")):
		return ""
	return "nav3"

static func _exists(path: String) -> bool:
	return ResourceLoader.exists(path)

static func source_of(k: String) -> String:
	return pick_source(k, _exists)

static func pictures_ready() -> bool:
	for k in PARTS:
		if source_of(k) == "":
			return false
	return true

func setup(k: String) -> void:
	kind = k
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_src = source_of(k)
	_lite = Perf.lite()
	var mo := UIKit.mo()
	_still_idle = mo != null and mo.reduced   # REDUCE MOTION (Settings, or Android "Remove animations"): no idle moves, no float
	# (w1_motion, AUDIT-au_motion.md finding 10) THE ICON PRESSES: while a finger is down on its bar button the drawn
	# icon is the house pressed size (UIKit.press_drawn: 0.97, down in 0.06 s, back in 0.10 s, no bounce). The bar
	# button itself is left out of the press hook (the dock animates its own), so the icon had no press look at all.
	var bar_btn := get_parent() as BaseButton
	if bar_btn != null and not has_meta("press_wired"):
		set_meta("press_wired", true)
		bar_btn.button_down.connect(func() -> void: UIKit.press_drawn(self, "nav", true))
		bar_btn.button_up.connect(func() -> void: UIKit.press_drawn(self, "nav", false))
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	material = _mat
	_mat.set_shader_parameter("grey", 1.0)
	_mat.set_shader_parameter("soft", 1.0 if soft else 0.0)
	if _src.begins_with("nav4"):
		_move_len = MOVE4_S
		_idle_len = IDLE4_LEN
		_load(WHOLE, DIR4 + k + ".png")
		if _src == "nav4":
			for p in PARTS4[k]:
				_load(p, DIR4 + "%s_%s.png" % [k, p])
		return
	for p in PARTS[k]:
		_load(p, DIR + "%s_%s.png" % [k, p])
	_moon = _kl(DIR + "modes_moon.png")
	_spark = _kl(DIR + "spark.png")

# the pictures and the shader kept for the run (night round 6): Home is built again after every page and
# fight, and each build loaded the five icons and compiled the shader again
const SHADER := preload("res://nav_icon.gdshader")
static var _keep := {}
static func _kl(path: String) -> Texture2D:
	if not _keep.has(path):
		_keep[path] = load(path)
	return _keep[path]

func _load(p: String, path: String) -> void:
	var t: Texture2D = _kl(path)
	if t == null:
		return
	_tex[p] = t
	if _boxes.has(path):   # measured once a run: reading a picture back from the graphics card and
		_box[p] = _boxes[path]   # scanning it cost about 50 ms each time Home was built (2026-12-01)
		return
	var img := t.get_image()
	if img != null:
		var r := img.get_used_rect()
		var s := float(img.get_width())
		_box[p] = Rect2(Vector2(r.position) / s, Vector2(r.size) / s)
		_boxes[path] = _box[p]

# on = this tab is open; play = run its open move now
func set_open(on: bool, play: bool = false) -> void:
	# (w1_motion) the bar answers in the hand: one small tick as a tab is opened by a touch (not when Home is built)
	var m := UIKit.mo()
	if on and play and not _open and m != null and m.touched_within(0.5):
		Sfx.play("bar_change")   # (a named hook: silent until the sound pass makes it)
		Haptic.tick()
	_open = on
	if on and play:
		_move = 0.0
		_idle = -1.0
		_idle_wait = 0.0
	if not on:
		_move = -1.0
		_idle = -1.0
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	var target := 1.0 if _open else 0.0
	if lit != target:
		lit = move_toward(lit, target, delta * 4.0)
		_mat.set_shader_parameter("grey", 1.0 - lit)
	if _move >= 0.0:
		_move += delta
		if _move > _move_len:
			_move = -1.0
	elif _open and not _still_idle:
		_idle_wait += delta
		if _idle >= 0.0:
			_idle += delta
			if _idle > _idle_len:
				_idle = -1.0
		elif not _still_idle and _idle_wait > float(IDLE_S.get(kind, 4.0)) * (2.0 if _lite else 1.0):   # battery saver: half as often (reduced motion: never)
			_idle_wait = 0.0
			_idle = 0.0
	if seated:   # rising: follow the socket exactly; settling: ease down (a quick socket would drop it at once)
		if seat >= _seat_shown:
			_seat_shown = seat
		else:
			_seat_shown = lerpf(_seat_shown, seat, 1.0 - exp(-delta * 11.0))
			if _seat_shown - seat < 0.004:
				_seat_shown = seat
	if _open or lit > 0.0 or _move >= 0.0 or (seated and _seat_shown > 0.0):
		# battery saver with Luna's nav4 (no float, no orbiting moon): a still icon is not drawn again
		var still := (_lite or _still_idle) and _src != "nav3" and _move < 0.0 and _idle < 0.0 and lit == _drawn_lit and _seat_shown == _drawn_seat
		if not still:
			queue_redraw()
	else:
		set_process(false)

# ---- keyframes: [[t, value], ...], smooth between keys, held outside ----
static func _k(t: float, keys: Array) -> float:
	if t <= keys[0][0]:
		return keys[0][1]
	for i in range(1, keys.size()):
		if t <= keys[i][0]:
			var a: Array = keys[i - 1]
			var b: Array = keys[i]
			var u := (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.0001)
			u = u * u * (3.0 - 2.0 * u)
			return lerpf(a[1], b[1], u)
	return keys[keys.size() - 1][1]

# ---- drawing ----
var _side := 0.0
var _base := Transform2D()
var _alpha := 1.0

func _xf(pivot: Vector2, rot: float, scl: Vector2, off: Vector2 = Vector2.ZERO) -> Transform2D:
	var p := pivot * _side
	return Transform2D(rot, scl, 0.0, p + off * _side) * Transform2D(0.0, -p)

func _part(p: String, local := Transform2D(), col := Color.WHITE) -> void:
	if not _tex.has(p):
		return
	draw_set_transform_matrix(_base * local)
	col.a *= _alpha
	draw_texture_rect(_tex[p], Rect2(0, 0, _side, _side), false, col)

# the icon's top-right shoulder in this control's own pixels (hub.gd puts the red dot there)
func dot_point() -> Vector2:
	var up := _seat_shown if seated else lit
	var sd := minf(size.x, size.y) * FILL * lerpf(CLOSED_K, 1.0, up) * big
	return size * 0.5 + Vector2(sd * 0.36, -sd * 0.36 - lerpf(lift_closed, lift, up))

func _centre(p: String) -> Vector2:
	var r: Rect2 = _box.get(p, Rect2(0, 0, 1, 1))
	return r.get_center()

# a bright vertical band that sweeps across one part (the visor, the ring): the part drawn again,
# over-bright, through a moving window. u = 0..1 across the part.
func _shine(p: String, local: Transform2D, u: float) -> void:
	if u <= 0.0 or u >= 1.0 or not _tex.has(p):
		return
	var r: Rect2 = _box.get(p, Rect2(0, 0, 1, 1))
	var band := 0.1
	var x0 := r.position.x - band + (r.size.x + band) * u
	var x1 := minf(x0 + band, r.end.x)
	x0 = maxf(x0, r.position.x)
	if x1 <= x0:
		return
	var tsz: Vector2 = (_tex[p] as Texture2D).get_size()
	draw_set_transform_matrix(_base * local)
	var a := 0.85 * _alpha * sin(PI * clampf(u, 0.0, 1.0))
	draw_texture_rect_region(_tex[p], Rect2(x0 * _side, 0, (x1 - x0) * _side, _side),
		Rect2(x0 * tsz.x, 0, (x1 - x0) * tsz.x, tsz.y), Color(3.0, 3.0, 3.0, a))

func _draw() -> void:
	if kind == "" or size.x < 4.0:
		return
	var m := _move
	var i := _idle
	var up := _seat_shown if seated else lit
	_side = minf(size.x, size.y) * FILL * lerpf(CLOSED_K, 1.0, up) * big
	if _src != "nav3":
		_side *= float(FIT4.get(kind, 1.0))
	_drawn_seat = _seat_shown
	_drawn_lit = lit
	if _src != "nav3":
		_draw4(m, i, up)
		draw_set_transform_matrix(Transform2D())
		return
	# the whole icon: pop / drop / hop / bob on the open move, a slow float while open
	var s := 1.0
	var sx := 1.0
	var sy := 1.0
	var dy := 0.0
	_alpha = 1.0
	if m >= 0.0:
		if kind == "heroes":
			dy = _k(m, [[0.0, -0.55], [0.33, 0.04], [0.6, 0.0]])
			sx = _k(m, [[0.0, 0.9], [0.33, 1.08], [0.6, 1.0]])
			sy = _k(m, [[0.0, 0.9], [0.33, 0.9], [0.6, 1.0]])
			_alpha = _k(m, [[0.0, 0.0], [0.2, 1.0]])
		else:
			s = _k(m, [[0.0, 0.75], [0.3, 1.12], [0.5, 1.0]])
			dy = _k(m, [[0.0, 0.09], [0.3, -0.09], [0.5, 0.0]])
		if kind == "store":
			dy += _k(m - 0.2, [[0.0, 0.0], [0.14, -0.12], [0.32, 0.0], [0.42, -0.03], [0.52, 0.0]])
		elif kind == "modes":
			dy += _k(m - 0.3, [[0.0, 0.0], [0.55, -0.07], [1.1, 0.0]])
	elif _open and not _still_idle:
		dy = -0.025 * (0.5 - 0.5 * cos(TAU * _time / 3.2))
	var c := size * 0.5 + Vector2(0.0, dy * _side - lerpf(lift_closed, lift, up))   # an open icon sits higher, clear of its name under it (Rudy 2026-12-02: the letters ran over the icon)
	s *= UIKit.pressed_scale(self, "nav")   # (w1_motion: the house press, while a finger is down on the bar button)
	_base = Transform2D(0.0, Vector2(s * sx, s * sy), 0.0, c) * Transform2D(0.0, -Vector2(_side, _side) * 0.5)
	match kind:
		"store": _draw_store(m, i)
		"heroes": _draw_heroes(m, i)
		"battle": _draw_battle(m, i)
		"modes": _draw_modes(m, i)
		"quests": _draw_quests(m, i)
	draw_set_transform_matrix(Transform2D())

func _draw_store(m: float, i: float) -> void:
	# The supply pod (LUNA-BRIEF-last-boxes.md): the core of light, then the two shell halves over it.
	# part = how far the halves stand apart: 0 shut (a closed tab), STORE_REST while the Store tab is
	# open (the core shows through the seam), 1 = as far as on her open picture, which then fades in
	# over them for its three rays.
	var part := STORE_REST * lit
	var rays := 0.0
	var flash := 0.0
	if m >= 0.0:
		part = maxf(part, _k(m - 0.25, [[0.0, 0.0], [0.1, 1.0], [0.7, 1.0], [1.0, STORE_REST]]))
		rays = _k(m - 0.33, [[0.0, 0.0], [0.07, 1.0], [0.55, 1.0], [0.63, 0.0]])
		flash = _k(m, [[0.0, 0.0], [0.12, 1.0], [0.3, 0.0]])
	elif i >= 0.0:
		part = _k(i, [[0.0, STORE_REST], [0.3, 0.62], [0.9, STORE_REST]])
		flash = _k(i, [[0.0, 0.0], [0.3, 0.6], [0.8, 0.0]])
	var b := 1.0 + flash
	_part("core", Transform2D(), Color(b, b, b, 1.0))
	var dx := STORE_OPEN_DX * part * _side
	_part("left", Transform2D(0.0, Vector2(-dx, 0.0)))
	_part("right", Transform2D(0.0, Vector2(dx, 0.0)))
	if rays > 0.0:
		_part("open", Transform2D(), Color(1, 1, 1, rays))
	# sparks: all five on the move, one on an idle glint
	for n in SPARKS.size():
		var t := -1.0
		if m >= 0.0:
			t = (m - float(SPARKS[n][2])) / 0.8
		elif i >= 0.0 and n == 1:
			t = (i - float(SPARKS[n][2])) / 0.8
		if t <= 0.0 or t >= 1.0:
			continue
		var e := 1.0 - (1.0 - t) * (1.0 - t)
		var pos := Vector2(0.5 + float(SPARKS[n][0]) * e, 0.38 + float(SPARKS[n][1]) * e) * _side
		var sz := _side * 0.2 * lerpf(0.2, 1.0, e)
		var a := _k(t, [[0.0, 0.0], [0.25, 1.0], [1.0, 0.0]]) * _alpha
		draw_set_transform_matrix(_base * Transform2D(e * PI * 0.5, pos))
		draw_texture_rect(_spark, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(1, 1, 1, a))

func _draw_heroes(m: float, i: float) -> void:
	_part("body")
	var rot := 0.0
	var hy := 0.0
	if m >= 0.0:
		rot = _k(m - 0.35, [[0.0, 0.0], [0.25, -0.14], [0.5, 0.05], [0.7, 0.0]])
		hy = _k(m - 0.35, [[0.0, 0.0], [0.25, -0.03], [0.5, 0.0]])
	elif i >= 0.0:
		rot = _k(i, [[0.0, 0.0], [0.32, -0.07], [0.8, 0.0]])
	var head := _xf(NECK, rot, Vector2.ONE, Vector2(0.0, hy))
	_part("head", head)
	_part("visor", head)
	var blink := 1.0
	var bt := (m - 0.3) if m >= 0.0 else i
	if bt >= 0.0 and bt < 0.8 and (bt < 0.2 or (bt >= 0.4 and bt < 0.6)):
		blink = 0.1
	_part("light", head, Color(1, 1, 1, blink))
	if m >= 0.0:
		_shine("visor", head, (m - 0.6) / 0.6)
	elif i >= 0.0:
		_shine("visor", head, i / 0.7)

func _draw_battle(m: float, i: float) -> void:
	_part("disc")
	var rs := 1.0
	var ts := 1.0
	var tr := 0.0
	var ta := 1.0
	if m >= 0.0:
		rs = _k(m - 0.4, [[0.0, 1.0], [0.2, 1.18], [0.5, 1.0]])
		ts = _k(m, [[0.0, 1.7], [0.3, 0.95], [0.45, 1.0]])
		tr = _k(m, [[0.0, 0.785], [0.45, 0.0]])
		ta = _k(m, [[0.0, 0.0], [0.3, 1.0]])
	elif i >= 0.0:
		ts = _k(i, [[0.0, 1.0], [0.6, 0.88], [1.2, 1.0]])
		rs = _k(i - 0.5, [[0.0, 1.0], [0.2, 1.18], [0.5, 1.0]])
	var mid := Vector2(0.5, 0.5)
	_part("rings", _xf(mid, 0.0, Vector2(rs, rs)))
	_part("ticks", _xf(mid, tr, Vector2(ts, ts)), Color(1, 1, 1, ta))
	if m >= 0.45 and m < 1.15:
		var t := (m - 0.45) / 0.7
		draw_set_transform_matrix(_base)
		draw_arc(mid * _side, _side * 0.5 * lerpf(0.45, 1.45, t), 0.0, TAU, 48, Color(CYAN, 0.9 * (1.0 - t) * _alpha), 2.0, true)

func _draw_modes(m: float, i: float) -> void:
	# the moon rides the ring: behind the planet on the top half, in front on the bottom half
	var a := _time * 1.6
	var e := Vector2(cos(a) * RING_A, sin(a) * RING_B).rotated(RING_TILT)
	var front := sin(a) > 0.0
	var su := -1.0
	if m >= 0.0:
		su = (m - 0.25) / 0.8
	elif i >= 0.0:
		su = (i - 0.25) / 0.8
	_part("ring_back")
	_shine("ring_back", Transform2D(), su)
	if not front:
		_moon_at(RING_C + e)
	_part("planet")
	_part("ring_front")
	_shine("ring_front", Transform2D(), su)
	if front:
		_moon_at(RING_C + e)

func _moon_at(p: Vector2) -> void:
	if lit <= 0.0:
		return
	draw_set_transform_matrix(_base)
	var sz := _side * 0.12
	draw_texture_rect(_moon, Rect2(p * _side - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), false, Color(1, 1, 1, lit * _alpha))

func _draw_quests(m: float, i: float) -> void:
	_part("board")
	var cy := 0.0
	var csy := 1.0
	var t := m if m >= 0.0 else i
	if t >= 0.0:
		cy = _k(t, [[0.0, -0.22], [0.3, 0.04], [0.55, 0.0]])
		csy = _k(t, [[0.0, 1.0], [0.3, 0.85], [0.55, 1.0]])
	var clip_top := Vector2(_centre("clip").x, _box.get("clip", Rect2()).position.y)
	_part("clip", _xf(clip_top, 0.0, Vector2(1.0, csy), Vector2(0.0, cy * 0.5)))
	for n in [1, 2]:
		var ts := 1.0
		if m >= 0.0:
			ts = _k(m - (0.05 + 0.25 * n), [[0.0, 0.0], [0.25, 1.15], [0.35, 1.0]])
		var p := "tick_%d" % n
		_part(p, _xf(_centre(p), 0.0, Vector2(ts, ts)))
	if m >= 0.82:
		var t3 := m - 0.82
		var s3 := _k(t3, [[0.0, 0.0], [0.16, 1.25], [0.26, 1.0]])
		var a3 := _k(t3, [[0.0, 0.0], [0.16, 1.0], [0.52, 1.0], [0.65, 0.0]])
		_part("tick_3", _xf(_centre("tick_3"), 0.0, Vector2(s3, s3)), Color(1, 1, 1, a3))

# ---- round 4: Luna's nav4 set (icons/nav4) ----

# a point of one piece's box: fx, fy = 0..1 across it (0.5, 1.0 = the middle of its bottom edge)
func _piv(p: String, fx: float, fy: float) -> Vector2:
	var r: Rect2 = _box.get(p, Rect2(0, 0, 1, 1))
	return r.position + r.size * Vector2(fx, fy)

func _draw4(m: float, i: float, up: float) -> void:
	var s := 1.0
	var dy := 0.0
	_alpha = 1.0
	if m >= 0.0:
		s = _k(m, K4_POP)
		dy = _k(m, K4_HOP)
	elif _open and not _lite and not _still_idle:   # a slow float while open (none on battery saver or reduced motion)
		dy = -0.02 * (0.5 - 0.5 * cos(TAU * _time / 3.2))
	var c := size * 0.5 + Vector2(0.0, dy * _side - lerpf(lift_closed, lift, up))
	s *= UIKit.pressed_scale(self, "nav")   # (w1_motion: the house press)
	_base = Transform2D(0.0, Vector2(s, s), 0.0, c) * Transform2D(0.0, -Vector2(_side, _side) * 0.5)
	var amp := 0.5 if _lite else 1.0   # battery saver: idles half as big
	if _src == "nav4_whole":
		_draw4_whole(m, i, amp)
		return
	match kind:
		"store": _draw4_store(m, i, amp)
		"heroes": _draw4_heroes(m, i, amp)
		"battle": _draw4_battle(m, i, amp)
		"modes": _draw4_modes(m, i, amp)
		"quests": _draw4_quests(m, i, amp)

# only the whole picture: a pop (the shared one above) and a glow; idle = a breath and a shine
func _draw4_whole(m: float, i: float, amp: float) -> void:
	var glow := 0.0
	var br := 0.0
	var su := -1.0
	if m >= 0.0:
		glow = _k(m, K4_GLOW)
		su = (m - 0.3) / 0.6
	elif i >= 0.0:
		br = _k(i, K4_BREATHE) * amp
		su = i / 0.8
	var mid := _centre(WHOLE)
	var sc := 1.0 + 0.04 * br
	var xf := _xf(mid, 0.0, Vector2(sc, sc))
	_part(WHOLE, xf)
	if glow > 0.01:   # the same picture again, bright and a little bigger, fading: a soft bloom
		_part(WHOLE, _xf(mid, 0.0, Vector2.ONE * (1.0 + 0.07 * glow)), Color(1.8, 1.8, 1.8, 0.45 * glow))
	_shine(WHOLE, xf, su)

# the vault pod: the lid lifts on its back edge, the gem flashes (and rides the lid when it sits on it)
func _draw4_store(m: float, i: float, amp: float) -> void:
	var lid := 0.0
	var flash := 0.0
	var su := -1.0
	if m >= 0.0:
		lid = _k(m - 0.15, K4_LID)
		flash = _k(m - 0.25, K4_FLASH)
		su = (m - 0.35) / 0.45
	elif i >= 0.0:
		lid = _k(i, K4_LID_IDLE) * amp
		flash = _k(i - 0.1, K4_FLASH) * 0.5 * amp
		su = i / 0.6
	var lid_xf := _xf(_piv("lid", 0.5, 1.0), -0.1 * lid, Vector2.ONE, Vector2(0.0, -0.08 * lid))
	_part("body")
	_part("lid", lid_xf)
	var lr: Rect2 = _box.get("lid", Rect2())
	var on_lid := lr.has_point(_centre("gem"))
	var gs := 1.0 + 0.25 * flash
	var gem_xf := (lid_xf if on_lid else Transform2D()) * _xf(_centre("gem"), 0.0, Vector2(gs, gs))
	var b := 1.0 + 1.6 * flash
	_part("gem", gem_xf, Color(b, b, b, 1.0))
	_shine("gem", gem_xf, su)

# Rook's helmet: it tilts on its chin, the visor lights up (and glows), a shine runs across it
func _draw4_heroes(m: float, i: float, amp: float) -> void:
	var tilt := 0.0
	var vis := 0.0
	var su := -1.0
	if m >= 0.0:
		tilt = _k(m - 0.2, K4_TILT)
		vis = _k(m - 0.3, K4_VISOR)
		su = (m - 0.45) / 0.5
	elif i >= 0.0:
		tilt = _k(i, K4_TILT_IDLE) * amp
		vis = _k(i, K4_VISOR_IDLE) * amp
	var head := _xf(_piv("helmet", 0.5, 0.95), tilt, Vector2.ONE)
	_part("helmet", head)
	var b := 1.0 + 1.4 * vis
	_part("visor", head, Color(b, b, b, 1.0))
	if vis > 0.01:
		_part("visor", head * _xf(_centre("visor"), 0.0, Vector2.ONE * (1.0 + 0.08 * vis)), Color(1.6, 1.6, 1.6, 0.4 * vis))
	_shine("visor", head, su)

# two blasters swing in from the sides and cross over the target, which pulses and sends out a ring
func _draw4_battle(m: float, i: float, amp: float) -> void:
	var inn := 0.0
	var fade := 1.0
	var pulse := 0.0
	var recoil := 0.0
	if m >= 0.0:
		inn = _k(m, K4_IN)
		fade = _k(m, K4_FADE_IN)
		pulse = _k(m - 0.3, K4_PULSE)
	elif i >= 0.0:
		pulse = _k(i, K4_PULSE_IDLE) * amp
		recoil = _k(i - 0.1, K4_RECOIL) * amp
	var mid := _centre("target")
	var ts := 1.0 + 0.18 * pulse
	var tb := 1.0 + 0.8 * pulse
	_part("target", _xf(mid, 0.0, Vector2(ts, ts)), Color(tb, tb, tb, 1.0))
	_part("left", _xf(_centre("left"), -0.45 * inn, Vector2.ONE, Vector2(-0.35 * inn - 0.025 * recoil, 0.03 * recoil)), Color(1, 1, 1, fade))
	_part("right", _xf(_centre("right"), 0.45 * inn, Vector2.ONE, Vector2(0.35 * inn + 0.025 * recoil, 0.03 * recoil)), Color(1, 1, 1, fade))
	if m >= 0.4 and m < 1.05:
		var t := (m - 0.4) / 0.65
		draw_set_transform_matrix(_base)
		draw_arc(mid * _side, _side * 0.5 * lerpf(0.4, 1.35, t), 0.0, TAU, 48, Color(UIKit.T_SELECT if NavDock.matte() else TARGET_RING, 0.85 * (1.0 - t) * _alpha), 2.0, true)

# the ring swings open round the planet, its light runs one way along the back and the other way along
# the front (it reads as turning); the planet bobs
func _draw4_modes(m: float, i: float, amp: float) -> void:
	var rot := 0.0
	var sy := 1.0
	var bob := 0.0
	var su := -1.0
	if m >= 0.0:
		rot = _k(m, K4_RING_ROT)
		sy = _k(m, K4_RING_SY)
		bob = _k(m - 0.2, K4_BOB)
		su = (m - 0.3) / 0.7
	elif i >= 0.0:
		bob = _k(i, K4_BOB) * amp
		su = i / 0.8
	var pc := _centre("planet")
	var ring := _xf(pc, rot, Vector2(1.0, sy))
	_part("ring_back", ring)
	_shine("ring_back", ring, 1.0 - su)   # (su < 0: 1 - su > 1, no shine)
	_part("planet", _xf(pc, 0.0, Vector2.ONE, Vector2(0.0, 0.03 * bob)))
	_part("ring_front", ring)
	_shine("ring_front", ring, su)

# the scroll unrolls a little along its long side, the medal swings on its ribbon and glints
func _draw4_quests(m: float, i: float, amp: float) -> void:
	var un := 1.0
	var sw := 0.0
	var su := -1.0
	if m >= 0.0:
		un = _k(m, K4_UNROLL)
		sw = _k(m - 0.2, K4_SWING)
		su = (m - 0.6) / 0.4
	elif i >= 0.0:
		un = lerpf(1.0, _k(i, K4_UNROLL_IDLE), amp)
		sw = _k(i, K4_SWING_IDLE) * amp
	var r: Rect2 = _box.get("scroll", Rect2(0, 0, 1, 1))
	var scl := Vector2(un, 1.0) if r.size.x >= r.size.y else Vector2(1.0, un)
	_part("scroll", _xf(_centre("scroll"), 0.0, scl))
	var hang := _xf(_piv("ribbon" if _box.has("ribbon") else "medal", 0.5, 0.0), sw, Vector2.ONE)
	_part("ribbon", hang)
	_part("medal", hang)
	_shine("medal", hang, su)
