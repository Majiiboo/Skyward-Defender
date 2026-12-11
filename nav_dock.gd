class_name NavDock
extends Control
# The bottom bar. SINCE 9 DEC IT IS THE MATTE BAR (MATTE below, nav_matte.gdshader, REVIEW-navbar.md): the kit's calm
# panel with a selected seat and a mark that glide to the open tab. Everything below about the socket describes the
# look before it, kept behind MATTE = false; the matte bar uses the same moving parts (notch_x, slide_p, seat_of).
# THE FLOATING CRYSTAL (Rudy chose it 2026-12-02: "I like B, plus the names").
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
const MATTE_SH := preload("res://nav_matte.gdshader")

# THE MATTE BAR (9 Dec, DESIGN-DECISIONS.md H7: "the bottom bar refined once for the whole game"; REVIEW-navbar.md).
# true = the kit's calm matte panel: T_PANEL, the one 1 px T_BORDER edge, no glow, no gradient, no raised socket; the
# open tab = a soft T_SEL_FILL seat, a short T_SELECT mark on the top edge, its name, and its icon a touch higher.
# false = the floating crystal exactly as it was (nav_crystal.gdshader). NAV_MATTE=0/1 (env) overrides it for captures.
const MATTE := true
const M_SIDE := 16.0           # the matte bar lines up with the pages' 16-unit margin (the cards and the main button)
const M_TOP := 0.0              # ... starts at the NavBar's top (the pages end there; the open icon and the mark both fit inside)
const M_BOTTOM := 6.0           # ... ends this far above the screen bottom (plus the phone's gesture bar); the names sit 4 lower than in the crystal (hub.gd _nav_pad_bottom), clear of the icons
const M_RADIUS := 16.0
const M_LIFT := 2.0            # the open icon sits this little higher (the crystal's was F_LIFT, up into its socket)
const M_TILE := Vector2(68.0, 5.0)   # the selected seat: its width, its inset from the bar's top and bottom
const M_SEAT_K := 0.82             # how much of T_SEL_FILL the seat shows over the panel (sweep1, 9 Dec: 18% quieter; it was 1.0)
const M_MARK := Vector2(28.0, 3.0)   # the selection mark on the top edge: width, height

static var _matte_on := -1   # read once (hub.gd asks every frame): -1 = not read yet, 0 = the crystal, 1 = matte

static func matte() -> bool:
	if _matte_on < 0:
		if OS.has_environment("NAV_MATTE"):
			_matte_on = 0 if OS.get_environment("NAV_MATTE") == "0" else 1
		else:
			_matte_on = 1 if MATTE else 0
	return _matte_on == 1

# how far the open icon rides up (hub.gd hands it to NavIcon.lift)
static func open_lift() -> float:
	return M_LIFT if matte() else F_LIFT

# the bar's own rectangle inside a dock of this size (the dock reaches bump above the NavBar's top)
static func bar_rect(dock_size: Vector2, bump: float, pad: float, is_matte: bool) -> Rect2:
	if is_matte:
		return Rect2(M_SIDE, bump + M_TOP, dock_size.x - M_SIDE * 2.0, dock_size.y - bump - M_TOP - M_BOTTOM - pad)
	return Rect2(F_SIDE, bump + F_TOP, dock_size.x - F_SIDE * 2.0, dock_size.y - bump - F_TOP - F_BOTTOM - pad)
const NAV_STYLE := "floating"       # the one look now (the old glass pill + blur was removed 2026-12-02)
const F_SIDE := 10.0           # the bar sits this far in from the screen sides
const F_TOP := 10.0            # ... starts this far below the NavBar's top
const F_BOTTOM := 10.0         # ... ends this far above the screen bottom (plus the phone's gesture bar)
const F_SOCKET_R := 33.0       # the socket's radius (its lens is 5 px less)
const F_LIFT := 10.0           # the socket's centre sits this far above its tab's centre; the open icon rides up as much
const SLIDE_S := 0.36          # the glide's length
const SEAT_R := 44.0           # an icon starts to rise when the socket is this close (about half a tab)
const BATTLE_GOLD := 0.0       # the crystal bar's "gold" value while Battle is open: 0 = the same cyan as every tab (DESIGN-DECISIONS 9.g, 9 Dec: gold is the ONE main action of a screen, FIGHT)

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
var _matte := false            # the matte bar is on (read once in setup)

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
		_matte = matte()
		_mat.shader = MATTE_SH if _matte else CRYSTAL   # (kept for the run: compiled once, night round 6)
		material = _mat
		if _matte:   # every colour is a kit token (ui_kit.gd): the shader mixes nothing of its own
			_mat.set_shader_parameter("c_panel", UIKit.T_PANEL)
			_mat.set_shader_parameter("c_border", UIKit.T_BORDER)
			_mat.set_shader_parameter("c_select", UIKit.T_SELECT)
			_mat.set_shader_parameter("c_sel_fill", UIKit.T_SEL_FILL)
			_mat.set_shader_parameter("sel_k", M_SEAT_K)
			_mat.set_shader_parameter("radius", M_RADIUS)
			_mat.set_shader_parameter("tile", M_TILE)
			_mat.set_shader_parameter("mark", M_MARK)
		else:
			_mat.set_shader_parameter("bowl_style", bowl())
	_names_setup()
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
	if _matte:
		var mo := UIKit.mo()
		if mo != null and mo.reduced:   # REDUCE MOTION: the mark is simply there (no glide)
			snap_to_tab(tab, _edge)
			return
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
	var pill := bar_rect(size, bump_h, bottom_pad, _matte)
	_param("pill", Vector4(pill.position.x, pill.position.y, pill.size.x, pill.size.y))
	var sc := socket_centre()
	if _matte:   # the matte bar: where the open tab is, and a slight stretch of its mark on the way; nothing else moves
		_param("socket", Vector3(sc.x, sc.y, 1.0 if _tab != null else 0.0))
		var mp := clampf(slide_p, 0.0, 1.0)
		_param("sock_k", Vector2(NavIcon._k(mp, [[0.0, 1.0], [0.4, 1.3], [1.0, 1.0]]), 1.0))
		return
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
	_param("gold", BATTLE_GOLD)   # thorn3 (DESIGN-DECISIONS 9.g): Battle open shows like every other tab, no warm touch (it was seat_of(battle_tab) while Battle was open)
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
			var mo := UIKit.mo()
			if _matte and mo != null:   # the matte bar: the Motion standard's own curve, no overshoot (it holds the frame rate while it runs)
				_tween = mo.timed(self, "slide_p", 1.0, UIKit.MotionT.MEDIUM, UIKit.MotionT.EMPH_DECEL)
			else:
				_tween = create_tween()
				_tween.tween_property(self, "slide_p", 1.0, SLIDE_S)
	if slide_p < 1.0 and _slide_wait == 0:
		notch_x = lerpf(_slide_from, _slide_to, slide_p if _matte else _back_out(slide_p))
		if _matte and (_tween == null or not _tween.is_running()):   # the curve's last step can stop a hair short of 1: the glide is over
			slide_p = 1.0
	# Layout can settle after first load (safe areas, tall phones). If we are
	# not mid-slide, keep the socket glued to the open tab.
	if _tab != null and is_instance_valid(_tab) and _slide_wait == 0 and (_tween == null or not _tween.is_running()):
		var x := _target_x()
		if absf(x - notch_x) > 0.5:
			notch_x = x
	if _mat != null:
		_update_crystal(delta)
	_names_follow()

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

# ---- EVERY TAB'S NAME (q_bar, 10 Dec; PREMIUM-PLAN B row 6, Luna: "lit only on the selected one") --------------
# Before: only the open tab showed its name (hub.gd NAV_NAME_OPEN_ONLY fades the other four labels out), so four of
# the five bar buttons were a picture to guess at. Now the dock writes the name of every tab that is NOT open, quiet:
# Inter 600, NAME_PX, the secondary text token at NAME_K. It reads hub.gd's own labels (their words, their place) and
# shows each quiet name by exactly as much as hub.gd has faded its lit one out, so the two trade places on a tap and
# nothing here moves by itself (Reduce motion: hub.gd's fade is the only motion, and it follows the house rule).
# The names stand in the label row the bar always kept free: no icon moves or shrinks, no touch area changes.
# NAMES_ALL false (or NAV_NAMES=0 in the environment, for captures) = as it was: the open tab's name only.
const NAMES_ALL := true
const NAME_PX := 11             # (the house floor for a phone: nothing under 11; the lit name is Oxanium 12)
const NAME_K := 0.86            # the quiet strength: this much of T_TEXT2 (the lit name is T_TEXT)
const NAME_DY := -2.0           # Inter sits lower in its line than Oxanium: the quiet and the lit names share one foot line
const NAME_ROW := "NavVBox/NavLabelRow"

static var _names_on := -1
static var _name_font: Font = null

static func names_all() -> bool:
	if _names_on < 0:
		if OS.has_environment("NAV_NAMES"):
			_names_on = 0 if OS.get_environment("NAV_NAMES") == "0" else 1
		else:
			_names_on = 1 if NAMES_ALL else 0
	return _names_on == 1

class NameRow extends Control:
	var dock: NavDock
	func _draw() -> void:
		if dock != null:
			dock._draw_names(self)

var _names: NameRow
var _names_sig := PackedFloat32Array()

func _names_setup() -> void:
	if not UIKit.CLEAN or not names_all() or _names != null:
		return
	if _name_font == null:
		_name_font = load("res://fonts/inter_text.tres")
	_names = NameRow.new()
	_names.name = "Names"
	_names.dock = self
	_names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_names.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_names)

# the quiet names to draw now: [text, centre (in the dock's own units), strength 0..1] for each tab
func quiet_names() -> Array:
	var out: Array = []
	var row: Node = _bar.get_node_or_null(NAME_ROW) if _bar != null else null
	if row == null or _names == null:
		return out
	for c in row.get_children():
		var l := c as Label
		if l == null or l.text == "" or not l.is_visible_in_tree():
			continue
		out.append([l.text, l.get_global_rect().get_center() - global_position, clampf(1.0 - l.modulate.a, 0.0, 1.0)])
	return out

# redrawn only when a name's place or strength changed (Battery saver: the bar rests between taps)
func _names_follow() -> void:
	if _names == null:
		return
	var sig := PackedFloat32Array()
	for q in quiet_names():
		var at: Vector2 = q[1]
		sig.append(at.x)
		sig.append(at.y)
		sig.append(float(q[2]))
	if sig != _names_sig:
		_names_sig = sig
		_names.queue_redraw()

func _draw_names(ci: CanvasItem) -> void:
	for q in quiet_names():
		var k: float = float(q[2]) * NAME_K
		if k <= 0.01:
			continue
		var txt: String = q[0]
		var at: Vector2 = q[1]
		var w := _name_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_PX).x
		var base := at.y + NAME_DY + (_name_font.get_ascent(NAME_PX) - _name_font.get_descent(NAME_PX)) * 0.5
		ci.draw_string(_name_font, Vector2(at.x - w * 0.5, base).round(), txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_PX, Color(UIKit.T_TEXT2, k))
