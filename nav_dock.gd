class_name NavDock
extends Control
# The bottom bar: THE FLOATING CRYSTAL (Rudy chose it 2026-12-02: "I like B, plus the names").
# One shader quad (nav_crystal.gdshader, never reads the screen): a deep glass bar floating over the page,
# and a raised round socket under the OPEN tab. The bar's top edge swells up round the socket; when a tab is
# tapped the socket itself glides there (a springy slide with one soft overshoot), the open icon rises into
# its bowl as it arrives and the old one settles back down (NavIcon.seat, fed by hub.gd from seat_of()).
#
# How it is used (hub.gd does this for you):
#   dock.setup(nav_bar_node)                 # follow that bar's rectangle
#   dock.snap_to_tab(button, edge)           # place the socket instantly
#   dock.slide_to_tab(button, edge)          # glide the socket there
# edge is kept for older callers; the socket always centres on its tab.

@export var bump_h := 22.0          # room kept above the bar for the socket's bump and its glow
@export var bump_w := 70.0          # the socket's footprint (notch_x is its left edge)
var play_mode := false              # (kept for hub.gd; the clean Home has its own round PLAY)

# Left edge of the socket's footprint in this node's own pixels.
var notch_x := 0.0

const CRYSTAL := preload("res://nav_crystal.gdshader")
const NAV_STYLE := "floating"       # the one look now (the old glass pill + blur was removed 2026-12-02)
const F_SIDE := 10.0           # the bar sits this far in from the screen sides
const F_TOP := 10.0            # ... starts this far below the NavBar's top
const F_BOTTOM := 10.0         # ... ends this far above the screen bottom (plus the phone's gesture bar)
const F_SOCKET_R := 33.0       # the socket's radius (its lens is 5 px less)
const F_LIFT := 10.0           # the socket's centre sits this far above its tab's centre; the open icon rides up as much
const SLIDE_S := 0.36          # the glide's length
const SEAT_R := 44.0           # an icon starts to rise when the socket is this close (about half a tab)

var battle_tab: Control        # Battle (the breathing ring and the warm touch when it is open)
var bottom_pad := 0.0          # the phone's gesture bar, in game units (hub.gd sets it)
var slide_p := 1.0             # 0..1 through a slide (drives the stretch)

var _bar: Control
var _tab: Control
var _tween: Tween
var _slide_wait := 0           # frames to hold before a glide starts
var _slide_from := 0.0
var _slide_to := 0.0
var _trail_x := 0.0            # the streak's end: lags behind the socket, catches up at rest
var _mat: ShaderMaterial

# THE OPEN TAB'S BOWL (Rudy 2026-12-07: "try removing the black circle round the active icon": it touched the
# edges of some icons). 0 = the old glass lens in a dark groove with a lit ring; 1 = the lit ring only; 2 = no
# circle at all, a soft light under the risen icon. NAV_BOWL (env) overrides it for captures.
const BOWL := 2

static func bowl() -> int:
	return int(OS.get_environment("NAV_BOWL")) if OS.has_environment("NAV_BOWL") else BOWL

static func is_floating() -> bool:
	return UIKit.CLEAN

# The phone's gesture bar / navigation buttons, in game units (0 on a PC). SAFE_TEST_BOT pretends one.
# Costly on Android (JNI): callers cache it and ask again only on a window size change (hub.gd _nav_inset).
# NOT CHECKED ON A PHONE: with immersive mode on (export) it is probably 0; a swipe-up that shows the bars
# for a moment does not resize the window, so the cached value (and the bar) stays put.
static func gesture_inset(vp: Viewport) -> float:
	if OS.has_environment("SAFE_TEST_BOT"):
		return float(OS.get_environment("SAFE_TEST_BOT"))
	if not OS.has_feature("mobile"):
		return 0.0
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var win: Vector2i = DisplayServer.window_get_size()
	if win.y <= 0 or safe.size.y <= 0:
		return 0.0
	return clampf((win.y - safe.end.y) * vp.get_visible_rect().size.y / float(win.y), 0.0, 48.0)

func setup(bar: Control) -> void:
	_bar = bar
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UIKit.CLEAN:
		_mat = ShaderMaterial.new()
		_mat.shader = CRYSTAL   # (kept for the run: compiled once, night round 6)
		material = _mat
		_mat.set_shader_parameter("bowl_style", bowl())
	_follow_bar()

func snap_to_tab(tab: Control, _edge: int) -> void:
	_slide_wait = 0
	_tab = tab
	_kill_tween()
	notch_x = _target_x()
	slide_p = 1.0
	_trail_x = notch_x + bump_w * 0.5

func slide_to_tab(tab: Control, _edge: int) -> void:
	_tab = tab
	_kill_tween()
	_slide_from = notch_x
	_slide_to = _target_x()
	slide_p = 0.0
	# the glide starts two frames late: the tapped page is built in this very frame, and that
	# hitch used to land in the middle of the bounce (Rudy, dev265: "it gets stuck, then goes back")
	_slide_wait = 2

static func _back_out(t: float) -> float:   # ease with a small overshoot (like cubic-bezier .3,1.35,.5,1)
	var c := 1.05   # a small overshoot: one soft settle, no second wobble
	var u := t - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u

# The socket's centre, in this node's own pixels.
func socket_centre() -> Vector2:
	var y := 0.0
	var ref: Control = _tab if _tab != null and is_instance_valid(_tab) else battle_tab
	if ref != null and is_instance_valid(ref):
		y = ref.get_global_rect().get_center().y - global_position.y - F_LIFT
	return Vector2(notch_x + bump_w * 0.5, y)

# How far the socket stands under this tab: 1 = right under it, 0 = half a tab away or more (smooth).
func seat_of(tab: Control) -> float:
	if tab == null or not is_instance_valid(tab):
		return 0.0
	var dx := absf(tab.get_global_rect().get_center().x - global_position.x - socket_centre().x)
	var t := clampf(1.0 - dx / SEAT_R, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _update_crystal(delta: float) -> void:
	var pill := Rect2(F_SIDE, bump_h + F_TOP, size.x - F_SIDE * 2.0, size.y - bump_h - F_TOP - F_BOTTOM - bottom_pad)
	_param("pill", Vector4(pill.position.x, pill.position.y, pill.size.x, pill.size.y))
	var sc := socket_centre()
	_param("socket", Vector3(sc.x, sc.y, F_SOCKET_R if _tab != null else 0.0))
	# the streak: its end follows the socket a little late, so a glide leaves light that shrinks back into it
	_trail_x = lerpf(_trail_x, sc.x, 1.0 - exp(-delta * 7.0))
	if absf(_trail_x - sc.x) < 0.5:
		_trail_x = sc.x
	_param("trail_x", _trail_x)
	# the stretch: wide and low on the way, a small rebound as it lands
	var p := clampf(slide_p, 0.0, 1.0)
	var kx := NavIcon._k(p, [[0.0, 1.0], [0.3, 1.16], [0.72, 0.96], [1.0, 1.0]])
	var ky := NavIcon._k(p, [[0.0, 1.0], [0.3, 0.92], [0.72, 1.03], [1.0, 1.0]])
	_param("sock_k", Vector2(kx, ky))
	var on_battle := battle_tab != null and is_instance_valid(battle_tab) and seat_of(battle_tab) > 0.0 and _tab == battle_tab
	_param("gold", seat_of(battle_tab) if _tab == battle_tab else 0.0)
	_param("pulse", 0.0 if (Perf.lite() or not on_battle or slide_p < 1.0) else 1.0)   # (Battery saver: the screen is not redrawn each frame)

# a shader value is sent only when it changed (2026-12-02 perf audit: seven a frame at rest kept Battery saver
# from resting on the tab pages)
var _sent := {}

func _param(key: String, v: Variant) -> void:
	if _sent.has(key) and _sent[key] == v:
		return
	_sent[key] = v
	_mat.set_shader_parameter(key, v)

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null

func _process(delta: float) -> void:
	_follow_bar()
	if _slide_wait > 0:
		_slide_wait -= 1
		if _slide_wait == 0:
			_tween = create_tween()
			_tween.tween_property(self, "slide_p", 1.0, SLIDE_S)
	if slide_p < 1.0 and _slide_wait == 0:
		notch_x = lerpf(_slide_from, _slide_to, _back_out(slide_p))
	# Layout can settle after first load (safe areas, tall phones). If we are
	# not mid-slide, keep the socket glued to the open tab.
	if _tab != null and is_instance_valid(_tab) and _slide_wait == 0 and (_tween == null or not _tween.is_running()):
		var x := _target_x()
		if absf(x - notch_x) > 0.5:
			notch_x = x
	if _mat != null:
		_update_crystal(delta)

func _follow_bar() -> void:
	if _bar == null:
		return
	var r := _bar.get_global_rect()
	var p := Vector2(r.position.x, r.position.y - bump_h)
	var s := Vector2(r.size.x, r.size.y + bump_h)
	if global_position != p:
		global_position = p
	if size != s:
		size = s
		queue_redraw()

func _target_x() -> float:
	var max_x := maxf(size.x - bump_w, 0.0)
	var cx := _tab.get_global_rect().get_center().x - global_position.x
	return clampf(cx - bump_w * 0.5, 0.0, max_x)

# ---- drawing -------------------------------------------------------------

func _draw() -> void:
	if size.x < 10.0 or size.y < 10.0:
		return
	if UIKit.CLEAN:   # one rectangle, nav_crystal.gdshader paints it all
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
		return
	# (the old look, UIKit.CLEAN false: flat, full width, a faint line on top)
	var fb := Rect2(0.0, bump_h, size.x, size.y - bump_h)
	draw_rect(fb, Color(UIKit.T_BG.lerp(UIKit.T_PANEL, 0.5), 0.98))
	draw_line(Vector2(0.0, bump_h), Vector2(size.x, bump_h), UIKit.T_BORDER, 1.0)
