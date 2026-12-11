extends Node
# MOTION (autoload `Motion`; MOTION-STANDARD.md sections 2 and 3, phase 1). One place for every moving thing
# outside the fight itself:
#  - the TOKENS (section 2.2): the only motion numbers menu code may use, as Vector2(stiffness k, damping z);
#  - every running SPRING (motion_spring.gd), stepped once a frame with the exact solution, so the same motion
#    looks the same at 30, 60, 90 or 120 frames a second. A spring is never killed and restarted: a new target
#    keeps its velocity; a spring born this frame takes its first step next frame (the first-frame rule);
#  - timed CURVES for scripted shows only (the three named beziers and three durations);
#  - one-picture fades (canvas-group mode only while fading);
#  - AMBIENT loops (rays, bobbing, the wallpaper's drift): they run while the screen is in use and park after;
#  - REDUCED motion (Android "Remove animations"): springs jump to their target, fades stay;
#  - the FRAME POLICY (section 3.8; perf_idle.gd folded in): in the menus the screen draws at the panel's full
#    rate while anything moves or a finger is down, and draws NOTHING once everything is still
#    (low-processor mode). The fight keeps its Perf mode's cap, made to divide the panel's rate.
#
# Old helpers (UIKit.press_fx, count_up, glide_bar ...) keep working as they are; phase 2 moves them onto this.

signal settled(obj: Object, prop: String)

# ================================================================================================ THE ONE TOKEN SET
# (w1_motion, 10 Dec 2026; AUDIT-au_motion.md finding 11, the reviewer's numbers in BRAINSTORM-2026-12-10.md.)
# EVERY time, distance and size a menu motion may use is in this block. A page never writes a number of its own: it
# calls one of the helpers further down (arrive, depart, fade_to, pop, bump, count, list_in, show_step ...), and the
# helper takes its number from here. The springs below are tuned so that each SETTLES in its token's time, so a thing
# on a spring and a thing on a timed curve that share a token take the same time.
#
#   what                         seconds   spring         curve when timed
#   a button going down          0.06      PRESS_IN       (no bounce)
#   a button coming back         0.10      PRESS_OUT      (no bounce: ordinary buttons never bounce)
#   a selection, a tint, a fade  0.15      FADE           ENTER
#   a tab changing               0.18      SNAP           ENTER
#   a page changing              0.22      PAGE           ENTER in, EXIT out
#   a pop-up or drawer opening   0.20      SPATIAL        ENTER
#   ... closing                  0.15      CLOSE          EXIT
#   an ordinary upgrade, a count 0.35      VALUE          ENTER
#   a big moment                 0.6-1.0   (a scripted show: T_MOMENT .. T_MOMENT_MAX, it can be skipped by a tap)
#   an achievement landing       0.27      POP            (the ONE bounce: real achievements only)
const T_PRESS := 0.06
const T_RELEASE := 0.10
const T_SELECT := 0.15
const T_TAB := 0.18
const T_PAGE := 0.22
const T_OPEN := 0.20          # a pop-up, a drawer: opening
const T_CLOSE := 0.15         # ... closing (an exit is quicker than its entrance)
const T_UPGRADE := 0.35
const T_MOMENT := 0.6         # a big moment: at least this ...
const T_MOMENT_MAX := 1.0     # ... and never longer than this before the player can act
const T_REDUCED := 0.09       # Reduce motion: every entrance and exit is this fade and nothing else
const PRESS_SCALE := 0.97     # a pressed button; no bounce on the way back
const STAGGER := 0.025        # a list: each item this much after the one before ...
const STAGGER_MAX := 0.12     # ... and the last one never later than this
const RISE := 10.0            # a menu entrance moves 8-12 units; this is the one distance
const PAGE_SHIFT := 24.0      # a whole page's sideways step (forward from the right, Back from the left)
const POP_FROM := 0.85        # the size a popped thing starts at
const BUMP := 1.08            # a counter or a card answering
const HOLD_BEST := 0.15       # the breath before the best prize of a card lands
const SHOW_STEP := 0.06       # a show (reward tiles, a moment's lines): one item after the other ...
const SHOW_MAX := 0.5         # ... the whole run inside this
# THE LADDER OF WEIGHT (AUDIT-au_motion.md finding 4): how much a prize weighs as it lands, by its rarity (0 common,
# 1 uncommon, 2 rare, 3 epic, 4 legendary, 5 mythic). ONE ladder for every reward card and every pod:
#   hold   the breath before it lands (seconds)       bump   how far it swells as it lands (1 = only the pop)
#   dip    how far the whole card gives under it      flash  how strongly its colour lights the rays behind the card
#   hand   the phone: "tick" a small tick, "confirm" the firm one, "heavy" the thud, "heavy2" the thud twice
const WEIGHT := [
	{"hold": 0.0, "bump": 1.0, "dip": 0.0, "flash": 0.0, "hand": "tick"},
	{"hold": 0.0, "bump": 1.0, "dip": 0.0, "flash": 0.0, "hand": "tick"},
	{"hold": HOLD_BEST, "bump": 1.06, "dip": 0.01, "flash": 0.4, "hand": "confirm"},
	{"hold": HOLD_BEST, "bump": 1.10, "dip": 0.02, "flash": 0.7, "hand": "heavy"},
	{"hold": HOLD_BEST * 2.0, "bump": 1.14, "dip": 0.03, "flash": 1.0, "hand": "heavy2"},
	{"hold": HOLD_BEST * 2.0, "bump": 1.14, "dip": 0.03, "flash": 1.0, "hand": "heavy2"},
]
const HEAVY_GAP := 0.08       # "heavy2": the second thud this long after the first
# the three eases: ENTER = cubic ease-out (entrances), EXIT = quadratic ease-in (exits), CONT = sine in-out (anything
# that goes on: a loop, a sweep, a thing travelling from one resting place to another)
enum { ENTER, EXIT, CONT }

# ---- the springs (k, z); settle = within 1 % of the target. z = 1 is no bounce at all. ----
const PRESS_IN := Vector2(12240, 1.0)    # 0.06 s  button squeeze, press highlight in
const PRESS_OUT := Vector2(4410, 1.0)    # 0.10 s  button release (w1_motion: no overshoot any more)
const SNAP := Vector2(1000, 0.8)         # 0.18 s  tab pill, bottom-bar notch, toggle knob
const SPATIAL := Vector2(700, 0.9)       # 0.19 s  sheet opening, dialog scale, page slide after a tap, toast
const CLOSE := Vector2(1960, 1.0)        # 0.15 s  a pop-up or a drawer closing after a tap (not a finger's throw: SETTLE)
const SETTLE := Vector2(700, 1.0)        # 0.25 s  anything a finger lets go of
const PAGE := Vector2(912, 1.0)          # 0.22 s  full-page push and pop
const GROW := Vector2(300, 0.9)          # 0.30 s  container transform into or out of a fight
const EDGE := Vector2(500, 1.0)          # 0.30 s  list overscroll return, scroll_to
const FADE := Vector2(1960, 1.0)         # 0.15 s  opacity, tint, dim, blur mix
const FADE_SLOW := Vector2(800, 1.0)     # 0.23 s  scroll bar fading out, big layer fades
const FADE_REDUCED := Vector2(5445, 1.0) # 0.09 s  every fade under Reduce motion
const VALUE := Vector2(360, 1.0)         # 0.35 s  bars, counters, the wallet, an upgrade's numbers
const POP := Vector2(800, 0.6)           # 0.27 s  an achievement landing: reward, NEW chip, badge; the "no" nudge
const MAX_DT := 1.0 / 30.0
# the settle times of the table (seconds to within 1 % of the target): tools/dev/motion_unit.gd checks them.
# SNAP: the table says 0.18 s (the envelope's estimate); measured exactly, its 1.5 % overshoot comes back inside
# 1 % at 0.20 s, so 0.20 is the number checked (k and z are the table's, unchanged).
const SETTLE_S := {"PRESS_IN": T_PRESS, "PRESS_OUT": T_RELEASE, "SNAP": 0.20, "SPATIAL": 0.19, "CLOSE": T_CLOSE, "SETTLE": 0.25,
	"PAGE": T_PAGE, "GROW": 0.30, "EDGE": 0.30, "FADE": T_SELECT, "FADE_SLOW": 0.23, "FADE_REDUCED": T_REDUCED, "VALUE": T_UPGRADE, "POP": 0.27}
const TOKENS := {"PRESS_IN": PRESS_IN, "PRESS_OUT": PRESS_OUT, "SNAP": SNAP, "SPATIAL": SPATIAL, "CLOSE": CLOSE, "SETTLE": SETTLE,
	"PAGE": PAGE, "GROW": GROW, "EDGE": EDGE, "FADE": FADE, "FADE_SLOW": FADE_SLOW, "FADE_REDUCED": FADE_REDUCED, "VALUE": VALUE, "POP": POP}
# a POP spring kicked from rest with speed v peaks at v * POP_PEAK (worked out from the spring's exact solution)
const POP_PEAK := 0.01766
# settle thresholds (eps): position 0.1 u, scale 0.0005, rotation 0.001 rad, alpha / colour 0.003
const EPS_POS := 0.1
const EPS_SCALE := 0.0005
const EPS_ROT := 0.001
const EPS_ALPHA := 0.003

# ---- timed curves: scripted shows only (pod opening, unlock Moment, evolution) ----
enum { EMPH_DECEL, EMPH_ACCEL, STANDARD }
const CURVES := [Vector4(0.05, 0.7, 0.1, 1.0), Vector4(0.3, 0.0, 0.8, 0.15), Vector4(0.2, 0.0, 0.0, 1.0)]
const SHORT := 0.15
const MEDIUM := 0.30
const LONG := 0.45

# ---- the frame policy ----
const STILL_S := 1.5        # after the last touch the screen never parks sooner than this
const REST_AFTER := 4.0     # safety net (the old PerfIdle rest): a screen still redrawing with nothing registered
                            # as moving (old looping tweens, pages not yet on Motion) is held to Perf.REST_FPS
const LEGACY_LOOK := 0.25   # how often the old-tween / preview checks run while waiting to park (seconds)
const LEAK_LOOK := 0.5      # how often a parked screen's drawing is counted
const LEAK_FPS := 10.0      # a parked screen drawing this often has an unregistered loop (see apply_policy)

var reduced := false        # Android "Remove animations" (animator scale 0, read through Native: read_reduced) OR the game's own
                            # "Reduce motion" (user_reduced): either one = reduced motion
# THE GAME'S OWN "REDUCE MOTION" (Settings > General, save "reduce_motion", default off; DESIGN-DECISIONS.md A8 rows 3-4,
# REVIEW-home.md): a comfort setting, independent of Battery saver. It works exactly like Android's "Remove animations":
# springs jump to their target (fades still fade), every ambient loop (idle bobbing, pulsing, Home's far battle) stops.
var user_reduced := false

# the save's "reduce_motion" switch (Settings calls it on a change; hub.gd and _ready read it from the save)
func apply_from(save: Dictionary) -> void:
	set_user_reduced(bool(save.get("reduce_motion", false)))

func set_user_reduced(on: bool) -> void:
	user_reduced = on
	read_reduced()
var family := "still"       # what is moving now (motion_meter.gd logs frames by it)
var parked := false         # nothing is drawn unless something changes
var resting := false        # the safety cap is on

var _springs := {}          # "id:prop" -> {id, path: NodePath, kind: int, s: Array[MSpring], paint: Callable, done: Callable, prop}
var _dead: Array[String] = []
var _dead_holds: Array[int] = []
var _holds := {}            # instance id -> true
var _ambient: Array = []    # [{id, run: Callable, park: Callable, max: float, on: bool, born: float}]
var _fingers := {}          # touch index -> true (index -1 = a real mouse button)
var _now := 0.0             # seconds since start (Motion's own clock)
var _touch_t := -100.0      # _now at the last input event
var _still := 0.0           # seconds with nothing moving
var _legacy_t := 0.0
var _legacy_busy := false
var _tag := ""
var _tag_until := 0.0
var _meter_t := 0.0
var _applied_fps := -1
var _applied_low := false
var _acc_off := false
var _drawn_n := 0           # frames that had something new to draw (RenderingServer.has_changed at pre-draw)
var _leak_n := 0
var _leak_t := 0.0
var _leaky := false
var _leak_known := false    # the parked screen's drawing has been counted once (low-processor mode waits for it)
var _fight_hz := -1.0       # the panel rate read once when a fight starts (-1 = not in a fight)
var _leak_scene := 0        # instance id of the scene the leak test measured
var _subvp := 0           # SubViewports in the tree now (a fight preview, a 3D picture): see _ready

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100   # springs apply before pages draw
	RenderingServer.frame_pre_draw.connect(func() -> void:
		if RenderingServer.has_changed():   # (a frame with something new in it, whether or not low-processor mode is on)
			_drawn_n += 1)
	_apply(0, false)
	user_reduced = bool(Progress.read().get("reduce_motion", false))   # (the game's own Reduce motion, from the first screen on)
	read_reduced()
	# (phase 2) the SubViewports in the tree are counted as they come and go: _legacy_moving() used to walk the whole
	# tree for them on the frame a motion settled (2-3 ms on this PC, the worst frame of a tab slide)
	var tree := get_tree()
	tree.node_added.connect(func(n: Node) -> void:
		if n is SubViewport and not n.has_meta("frost"):   # (phase 4: the frozen blur's passes draw once and idle)
			_subvp += 1)
	tree.node_removed.connect(func(n: Node) -> void:
		if n is SubViewport and not n.has_meta("frost"):
			_subvp = maxi(_subvp - 1, 0))
	_subvp = tree.root.find_children("*", "SubViewport", true, false).size()
	# (phase 4) the frozen blur's passes are made and their shaders compiled a moment after start, not on the first
	# sheet's open frame (frost.gd prewarm; nothing in battery saver or headless)
	tree.create_timer(1.0).timeout.connect(func() -> void: Frost.prewarm(get_tree()))

# ================================================================================================ springs

# Drive a property toward `target`. A spring already driving obj:prop is RETARGETED (it keeps its velocity).
# prop is Godot's indexed path: "scale", "position:y", "modulate:a", "self_modulate", "nav_pos" ...
# Vector2 and Color properties get one MSpring per component. v0 (optional) = the starting velocity (a finger's
# release speed handed over), same type as the property.
func to(obj: Object, prop: String, target: Variant, preset: Vector2, v0: Variant = null) -> void:
	_to(obj, prop, target, preset, v0, Callable())

func _to(obj: Object, prop: String, target: Variant, preset: Vector2, v0: Variant, done: Callable) -> void:
	if obj == null or not is_instance_valid(obj):
		return
	var key := _key(obj, prop)
	var path := NodePath(prop)
	if reduced and not _is_fade(prop, preset):
		_springs.erase(key)
		obj.set_indexed(path, target)
		if done.is_valid():
			done.call()
		return
	if reduced:   # (w1_motion) Reduce motion: what is left is a fade, and every fade is the one short one
		preset = FADE_REDUCED
	var tv := _split(target)
	var e: Dictionary = _springs.get(key, {})
	if e.is_empty():
		var cur := _split(obj.get_indexed(path))
		if cur.size() != tv.size():
			cur = tv.duplicate()
		var list: Array[MSpring] = []
		var eps := _eps_for(prop)
		for i in tv.size():
			var s := MSpring.new()
			s.x = float(cur[i])
			s.eps = eps
			s.born = _born()
			list.append(s)
		e = {"id": obj.get_instance_id(), "path": path, "kind": typeof(target), "s": list, "paint": Callable(), "done": done, "prop": prop}
		_springs[key] = e
	else:
		if done.is_valid():
			e["done"] = done
		e["kind"] = typeof(target)
	var springs: Array[MSpring] = e["s"]
	var vv := _split(v0) if v0 != null else PackedFloat64Array()
	for i in springs.size():
		var s: MSpring = springs[i]
		s.set_preset(preset)
		s.target = float(tv[i]) if i < tv.size() else s.target
		if i < vv.size():
			s.v = float(vv[i])

# THE FIRST FRAME (phase 2). A spring waits for the frame after the one it was born in (the first-frame rule: a
# frame that builds a page can never make its motion start a third of the way in) ... EXCEPT a spring a TOUCH
# started: touches are handled before this frame's step, so it takes its first step in this very frame and the
# answer is on the next picture (latency 1 frame, MOTION-STANDARD.md 2.3). _touched = an input event came since
# the last step.
var _touched := false

func _born() -> int:
	var f := Engine.get_process_frames()
	return -1 if _touched else f

# Run `done` once when obj:prop has settled (at once when nothing drives it). It is added to what already waits
# there (group_fade's own clean-up keeps running). A later retarget that brings its own clean-up replaces both.
func then(obj: Object, prop: String, done: Callable) -> void:
	var e: Dictionary = _springs.get(_key(obj, prop), {}) if obj != null and is_instance_valid(obj) else {}
	if e.is_empty():
		done.call()
		return
	var old: Callable = e["done"]
	e["done"] = func() -> void:
		if old.is_valid():
			old.call()
		done.call()

# A value that is not a property (a counter, a bar, the pager position): paint(x) is called each frame with the
# spring's value. A second call with the same owner and key retargets (from is then ignored).
func drive(owner_obj: Object, key: StringName, from: float, target: float, preset: Vector2, paint: Callable) -> MSpring:
	if owner_obj == null or not is_instance_valid(owner_obj):
		return null
	var k := "%d:@%s" % [owner_obj.get_instance_id(), String(key)]
	var e: Dictionary = _springs.get(k, {})
	var s: MSpring
	if e.is_empty():
		s = MSpring.new()
		s.x = from
		s.eps = EPS_POS
		s.born = _born()
		var list: Array[MSpring] = [s]
		e = {"id": owner_obj.get_instance_id(), "path": NodePath(), "kind": TYPE_FLOAT, "s": list, "paint": paint, "done": Callable(), "prop": "@" + String(key)}
		_springs[k] = e
	else:
		s = (e["s"] as Array[MSpring])[0]
		e["paint"] = paint
	s.set_preset(preset)
	s.target = target
	# reduced motion: snap. (overnight review 2026-12-05) Callers write the finger's speed (TabPager, SheetDrag,
	# PanZoom, the research bench) or the stretch (KineticScroll) into the spring AFTER this; s.snap makes its step
	# land on the target anyway, so nothing glides or overshoots with "Remove animations" on.
	s.snap = reduced and preset != FADE and preset != FADE_SLOW and preset != FADE_REDUCED
	if s.snap:
		s.x = target
		s.v = 0.0
	return s

# velocity added, target unchanged (a disabled button's "no" nudge, a flick on something at rest)
func kick(obj: Object, prop: String, impulse: float, preset: Vector2) -> void:
	if obj == null or not is_instance_valid(obj) or reduced:
		return
	var key := _key(obj, prop)
	if not _springs.has(key):
		_to(obj, prop, obj.get_indexed(NodePath(prop)), preset, null, Callable())
	var e: Dictionary = _springs.get(key, {})
	if e.is_empty():
		return
	for s in (e["s"] as Array[MSpring]):
		s.set_preset(preset)
		s.v += impulse

# the current velocity (0 / Vector2.ZERO / a transparent Color when nothing drives it, matching the property's
# own type): for hand-offs
func velocity(obj: Object, prop: String) -> Variant:
	if obj == null or not is_instance_valid(obj):
		return 0.0
	var e: Dictionary = _springs.get(_key(obj, prop), {})
	if e.is_empty():
		if prop.begins_with("@"):
			return 0.0
		return _join(typeof(obj.get_indexed(NodePath(prop))), PackedFloat64Array([0.0, 0.0, 0.0, 0.0]))
	var vs := PackedFloat64Array()
	for s in (e["s"] as Array[MSpring]):
		vs.append(s.v)
	return _join(int(e["kind"]), vs)

# freeze where it is now; returns the velocity it had (a finger grabbing a moving sheet)
func stop(obj: Object, prop: String) -> Variant:
	var v: Variant = velocity(obj, prop)
	if obj != null and is_instance_valid(obj):
		_springs.erase(_key(obj, prop))
	return v

# is obj:prop (or anything on obj, when prop is "") being driven?
func moving(obj: Object, prop: String = "") -> bool:
	if obj == null:
		return false
	if prop != "":
		return _springs.has(_key(obj, prop))
	var pre := "%d:" % obj.get_instance_id()
	for k: String in _springs:
		if k.begins_with(pre):
			return true
	return false

func count() -> int:
	return _springs.size()

# ================================================================================================ timed curves

# Scripted shows only: a timed curve with one of the named beziers (EMPH_DECEL, EMPH_ACCEL, STANDARD) and,
# by the standard, one of the durations SHORT / MEDIUM / LONG. Keeps the full frame rate while it runs.
func timed(obj: Object, prop: String, target: Variant, secs: float, curve: int) -> Tween:
	if obj == null or not is_instance_valid(obj):
		return null
	var path := NodePath(prop)
	_springs.erase(_key(obj, prop))
	var from: Variant = obj.get_indexed(path)
	var tw := (obj as Node).create_tween() if obj is Node else create_tween()
	var c: Vector4 = CURVES[clampi(curve, 0, CURVES.size() - 1)]
	tw.tween_method(func(u: float) -> void:
		if is_instance_valid(obj):
			obj.set_indexed(path, lerp(from, target, bezier(c, u))), 0.0, 1.0, maxf(secs, 0.001) * (0.0001 if reduced and not _is_fade(prop, FADE_SLOW) else 1.0))
	hold(tw)
	return tw

# cubic-bezier(x1, y1, x2, y2) eased value at progress u (0..1), the CSS way: find t with x(t) = u, return y(t)
static func bezier(c: Vector4, u: float) -> float:
	if u <= 0.0:
		return 0.0
	if u >= 1.0:
		return 1.0
	var t := u
	for i in 8:   # Newton
		var x := _cb(c.x, c.z, t) - u
		if absf(x) < 0.00001:
			return _cb(c.y, c.w, t)
		var dx := _cbd(c.x, c.z, t)
		if absf(dx) < 0.000001:
			break
		t -= x / dx
	var lo := 0.0   # bisection (a flat spot)
	var hi := 1.0
	t = clampf(t, 0.0, 1.0)
	for i in 30:
		var x2 := _cb(c.x, c.z, t)
		if absf(x2 - u) < 0.00001:
			break
		if x2 < u:
			lo = t
		else:
			hi = t
		t = (lo + hi) * 0.5
	return _cb(c.y, c.w, t)

static func _cb(p1: float, p2: float, t: float) -> float:
	var m := 1.0 - t
	return 3.0 * m * m * t * p1 + 3.0 * m * t * t * p2 + t * t * t

static func _cbd(p1: float, p2: float, t: float) -> float:
	var m := 1.0 - t
	return 3.0 * m * m * p1 + 6.0 * m * t * (p2 - p1) + 3.0 * t * t * (1.0 - p2)

# ================================================================================================ THE HELPERS THAT OWN THE TOKENS
# (w1_motion, 10 Dec.) Menu code calls these and writes no time, distance or ease of its own. Each one:
#  - does nothing but show the end state in battery saver (Perf.lite) and without a window;
#  - under Reduce motion is the one short fade (T_REDUCED) and no movement, no growth, no bounce;
#  - keeps the screen at its full frame rate while it runs (hold).

# nothing may move: battery saver, or no window to draw in
func still() -> bool:
	return Perf.lite() or DisplayServer.get_name() == "headless"

# the i-th item of a list arrives this long after the first (the one stagger: 25 ms an item, 120 ms at most)
static func stagger(i: int) -> float:
	return minf(STAGGER * float(maxi(i, 0)), STAGGER_MAX)

# the i-th of n items of a SHOW (reward tiles, the lines of a moment): 60 ms apart, the whole run inside SHOW_MAX
static func show_step(i: int, n: int) -> float:
	return minf(SHOW_STEP, SHOW_MAX / float(maxi(n, 1))) * float(maxi(i, 0))

static func eased(pt: PropertyTweener, kind: int) -> PropertyTweener:
	match kind:
		EXIT:
			return pt.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		CONT:
			return pt.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return pt.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func eased_m(mt: MethodTweener, kind: int) -> MethodTweener:
	match kind:
		EXIT:
			return mt.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		CONT:
			return mt.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return mt.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# the eased share (0..1) of progress u on one of the three eases: for motion a script steps by hand in its own loop
static func ease_of(u: float, kind: int) -> float:
	u = clampf(u, 0.0, 1.0)
	match kind:
		EXIT:
			return u * u
		CONT:
			return 0.5 - 0.5 * cos(PI * u)
	var m := 1.0 - u
	return 1.0 - m * m * m

# ONE timed change of a property on a token: Motion.tween(ctl, "position:y", y, Motion.T_PAGE, Motion.ENTER).
# `secs` is one of the T_ tokens. Under Reduce motion a fade takes T_REDUCED and anything else is simply there.
# Returns the Tween (null when it was set at once): chain a callback on it when something must follow.
func tween(obj: Object, prop: String, target: Variant, secs: float, kind: int = ENTER, delay: float = 0.0) -> Tween:
	if obj == null or not is_instance_valid(obj):
		return null
	var is_fade := prop.ends_with(":a") or prop.contains("modulate")
	if still() or not (obj is Node) or not (obj as Node).is_inside_tree() or (reduced and not is_fade):
		_springs.erase(_key(obj, prop))
		obj.set_indexed(NodePath(prop), target)
		return null
	_springs.erase(_key(obj, prop))
	var tw := (obj as Node).create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)   # (review: the wait is kept under Reduce motion: it is timing, not movement; "TAP TO CONTINUE" was there before the prizes)
	eased(tw.tween_property(obj, prop, target, minf(secs, T_REDUCED) if reduced else secs), kind)
	hold(tw)
	return tw

# a fade to `alpha` (T_SELECT unless said)
func fade_to(ctl: CanvasItem, alpha: float, secs: float = T_SELECT, delay: float = 0.0) -> Tween:
	return tween(ctl, "modulate:a", alpha, secs, EXIT if alpha < 0.5 else ENTER, delay)

# AN ENTRANCE: `ctl` fades in and comes `shift` units to its place (cubic ease-out, T_PAGE unless said). It is made
# see-through NOW (no frame of it standing there first) and its place is read when the move begins, so a container
# may lay it out in between; the place is the container's, the move rides on top of it.
func arrive(ctl: Control, delay: float = 0.0, shift: Vector2 = Vector2(0.0, RISE), secs: float = T_PAGE) -> void:
	if ctl == null or not is_instance_valid(ctl) or still():
		return
	ctl.modulate.a = 0.0
	if not ctl.is_inside_tree():
		ctl.modulate.a = 1.0
		return
	var tw := ctl.create_tween()
	hold(tw)
	if reduced:
		tw.tween_property(ctl, "modulate:a", 1.0, T_REDUCED)
		return
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(ctl, "modulate:a", 1.0, minf(secs, T_SELECT))
	if shift != Vector2.ZERO:
		eased_m(tw.parallel().tween_method(_rider(ctl, shift), 0.0, 1.0, secs), ENTER)

# the step of a slide that rides on top of a control's own place: position = its place + shift * (1 - k). Its place
# is read on the first step, and again whenever a container has put the control back since (so the move never
# fights a layout and never leaves the control out of place).
func _rider(ctl: Control, shift: Vector2) -> Callable:
	var home: Array = [Vector2.ZERO, false, Vector2.ZERO]   # [its place, read yet?, where the last step put it]
	return func(k: float) -> void:
		if not is_instance_valid(ctl):
			return
		if not bool(home[1]) or (home[2] as Vector2) != ctl.position:
			home[0] = ctl.position
			home[1] = true
		ctl.position = (home[0] as Vector2) + shift * (1.0 - k)
		home[2] = ctl.position

# only the move of an entrance (no fade): `ctl` comes `shift` units to its place, from now
func slide_from(ctl: Control, shift: Vector2, secs: float = T_PAGE) -> void:
	if ctl == null or not is_instance_valid(ctl) or still() or reduced or shift == Vector2.ZERO or not ctl.is_inside_tree():
		return
	var tw := ctl.create_tween()
	hold(tw)
	var ride := _rider(ctl, shift)
	ride.call(0.0)
	eased_m(tw.tween_method(ride, 0.0, 1.0, secs), ENTER)

# an ordinary thing GROWS IN (a sheet's head picture, a panel): it fades in and comes from `from` to full size on
# SPATIAL, without the bounce of pop (that one is for achievements)
func grow_in(ctl: Control, from: float = POP_FROM, delay: float = 0.0) -> void:
	if ctl == null or not is_instance_valid(ctl) or still() or not ctl.is_inside_tree():
		return
	ctl.modulate.a = 0.0
	ctl.scale = Vector2.ONE if reduced else Vector2(from, from)
	var tw := ctl.create_tween()
	hold(tw)
	if delay > 0.0 and not reduced:
		tw.tween_interval(delay)
	var go := func() -> void:
		if is_instance_valid(ctl):
			ctl.pivot_offset = ctl.size * 0.5
			to(ctl, "scale", Vector2.ONE, SPATIAL)
	tw.tween_callback(go)
	tw.tween_property(ctl, "modulate:a", 1.0, T_REDUCED if reduced else T_SELECT)

# the one thing a tap changed ANSWERS: a small swell to `amount` and back with NO bounce (an ordinary answer; bump
# is the bouncing one, for a reward). A second answer adds to the first.
const SWELL_PEAK := 0.013904   # a SETTLE spring (k 700, z 1) kicked from rest with speed v peaks at v * SWELL_PEAK
func answer(ctl: Control, amount: float = 1.06) -> void:
	if ctl == null or not is_instance_valid(ctl) or still() or reduced or not ctl.is_inside_tree():
		return
	ctl.pivot_offset = ctl.size * 0.5
	kick(ctl, "scale", (amount - 1.0) / SWELL_PEAK, SETTLE)

# AN EXIT: `ctl` fades out and goes `shift` units away (quadratic ease-in, T_CLOSE unless said), then `then` runs.
func depart(ctl: Control, shift: Vector2 = Vector2.ZERO, secs: float = T_CLOSE, then: Callable = Callable()) -> void:
	if ctl == null or not is_instance_valid(ctl):
		if then.is_valid():
			then.call()
		return
	if still() or not ctl.is_inside_tree():
		ctl.modulate.a = 0.0
		if then.is_valid():
			then.call()
		return
	var tw := ctl.create_tween().set_parallel(true)
	hold(tw)
	var t := minf(secs, T_REDUCED) if reduced else secs
	eased(tw.tween_property(ctl, "modulate:a", 0.0, t), EXIT)
	if shift != Vector2.ZERO and not reduced:
		eased(tw.tween_property(ctl, "position", ctl.position + shift, t), EXIT)
	if then.is_valid():
		tw.chain().tween_callback(then)

# A LIST ARRIVES: each item fades in and rises RISE units, STAGGER after the one before, the last one no later than
# STAGGER_MAX after the first (so a long list is in as quickly as a short one).
func list_in(items: Array, rise: float = RISE, secs: float = T_PAGE) -> void:
	var i := 0
	for it in items:
		if it is Control and is_instance_valid(it):
			arrive(it as Control, stagger(i), Vector2(0.0, rise), secs)
			i += 1

# AN ACHIEVEMENT LANDS (the one bounce in the menus: a prize, a NEW chip, a badge, an unlock's picture; never an
# ordinary button or page). It is see-through and small NOW, and after `delay` it fades in and springs to full size
# on POP. Its pivot is its centre. `from` = the size it starts at (POP_FROM unless said).
func pop(ctl: Control, from: float = POP_FROM, delay: float = 0.0, then: Callable = Callable()) -> void:
	if ctl == null or not is_instance_valid(ctl):
		return
	if still() or not ctl.is_inside_tree():
		ctl.scale = Vector2.ONE
		ctl.modulate.a = 1.0
		if then.is_valid():
			then.call()
		return
	ctl.modulate.a = 0.0
	ctl.scale = Vector2.ONE if reduced else Vector2(from, from)
	var tw := ctl.create_tween()
	hold(tw)
	ctl.set_meta("pop_tw", tw)
	if delay > 0.0:
		tw.tween_interval(delay)
	var land := func() -> void:
		if not is_instance_valid(ctl):
			return
		ctl.pivot_offset = ctl.size * 0.5
		to(ctl, "scale", Vector2.ONE, POP)
		if then.is_valid():
			then.call()
	tw.tween_callback(land)
	tw.tween_property(ctl, "modulate:a", 1.0, T_REDUCED if reduced else T_PRESS)

# a pop still waiting on `ctl` lands now, without its bounce (a tap that hurries a show); true when one was waiting
func pop_now(ctl: Control) -> bool:
	if ctl == null or not is_instance_valid(ctl):
		return false
	var tw: Variant = ctl.get_meta("pop_tw") if ctl.has_meta("pop_tw") else null
	var waiting: bool = tw is Tween and (tw as Tween).is_valid() and (tw as Tween).is_running()
	if waiting:
		(tw as Tween).kill()
	ctl.remove_meta("pop_tw")
	ctl.modulate.a = 1.0
	ctl.pivot_offset = ctl.size * 0.5
	to(ctl, "scale", Vector2.ONE, SNAP)
	return waiting

# SOMETHING ANSWERS (a counter that caught a coin, a card whose best prize landed, the one tile that changed): a POP
# swell to `amount` that settles by itself. A second bump adds to the first. Nothing under Reduce motion.
func bump(ctl: Control, amount: float = BUMP) -> void:
	if ctl == null or not is_instance_valid(ctl) or still() or reduced or not ctl.is_inside_tree():
		return
	ctl.pivot_offset = ctl.size * 0.5
	kick(ctl, "scale", (amount - 1.0) / POP_PEAK, POP)

# A NUMBER COUNTS to its new value (coins, a level, a price; T_UPGRADE on the VALUE spring): paint(n) is called with
# each whole number on the way and ends on `b`. `host` = the label the number is painted into (the count dies with
# it). A second count on the same host while it still rolls keeps rolling from the number on show. Under Reduce
# motion and in battery saver the new number is simply there.
func roll(host: Node, a: int, b: int, paint: Callable) -> void:
	var rolling := host != null and is_instance_valid(host) and moving(host, "@count")
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or (a == b and not rolling) or Perf.lite():
		if host != null and is_instance_valid(host):
			_springs.erase(_key(host, "@count"))
		paint.call(b)
		return
	var s := drive(host, &"count", float(a), float(b), VALUE, func(x: float) -> void:
		paint.call(roundi(x)))
	if s != null:
		s.eps = 0.45   # (a whole number on show: within half of the end it already reads the end)
		if not rolling:
			paint.call(b if s.snap else a)

# was the screen touched within the last `secs`? (a change a finger made, as against one the game made by itself)
func touched_within(secs: float) -> bool:
	return _now - _touch_t <= secs

# ================================================================================================ one-picture fades

# Fade a composite layer as ONE picture (cards over backdrops do not show through each other): canvas-group mode
# is switched on only while it fades and off when the fade settles (section 3.7).
# GROUP_MODE OFF (phase 2, seen in pictures on this PC, GL Compatibility): a pop-up card in canvas-group mode drew
# only its own box, every button and word inside it stayed invisible until the fade ended. Until phase 0's spike
# (b) settles it on the phone (or the fallback, a real CanvasGroup in the dialog root, is built), group_fade is a
# plain modulate fade: the children fade with the card, a little of the card shows through them half-way.
const GROUP_MODE := false
func group_fade(ctl: CanvasItem, alpha: float, preset: Vector2 = FADE) -> void:
	if ctl == null or not is_instance_valid(ctl):
		return
	var rid := ctl.get_canvas_item()
	if is_equal_approx(ctl.modulate.a, alpha) and not moving(ctl, "modulate:a"):
		return
	if not GROUP_MODE:   # (see GROUP_MODE: a plain fade, each child fading with its parent)
		_to(ctl, "modulate:a", alpha, preset, null, Callable())
		return
	RenderingServer.canvas_item_set_canvas_group_mode(rid, RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT)
	_to(ctl, "modulate:a", alpha, preset, null, func() -> void:
		if is_instance_valid(ctl):
			RenderingServer.canvas_item_set_canvas_group_mode(ctl.get_canvas_item(), RenderingServer.CANVAS_GROUP_MODE_DISABLED))

# ================================================================================================ ambient loops

# Register a loop that only decorates (rays, bobbing, breathing, sheen, the wallpaper's drift, the nav icon
# float, Home's far-off battle). run(delta) is called every frame while it runs; park() once when it stops.
# It runs while the screen is in use, for at most max_secs after the last touch, then parks (the node keeps its
# last pose, or eases to a rest pose with FADE_SLOW from park()). Never in battery saver or reduced motion,
# never while its node is hidden. A touch wakes it again.
# calm = true (Home's far-off battle only, Rudy's phone notes 2026-12-04: "the hero sometimes freezes"): past
# max_secs it does not park but keeps running CALM, the screen held to Perf.REST_FPS (30) instead of the panel's
# full rate. It still parks when hidden, in battery saver and in reduced motion.
func ambient(node: Node, run: Callable, park: Callable, max_secs: float = 8.0, calm: bool = false) -> void:
	if node == null or not is_instance_valid(node):
		return
	var id := node.get_instance_id()
	for a in _ambient:
		if int(a["id"]) == id and (a["run"] as Callable) == run:
			a["park"] = park
			a["max"] = max_secs
			a["calm"] = calm
			return
	_ambient.append({"id": id, "run": run, "park": park, "max": max_secs, "on": false, "born": _now, "calm": calm, "calm_on": false})

var _calm_n := 0   # calm loops running this frame (they hold the screen to REST_FPS, see apply_policy)

func calm_running() -> int:
	return _calm_n

func ambient_running() -> int:
	var n := 0
	for a in _ambient:
		if bool(a["on"]):
			n += 1
	return n

var ambient_off := false   # measuring tools only (motion_probe.gd): every ambient loop parked, to time a motion on its own

func _ambient_may_run() -> bool:
	return not reduced and not Perf.lite() and not ambient_off

# false in battery saver / reduced motion: an ambient loop gets no steps (a still picture must be complete on its own)
func ambient_allowed() -> bool:
	return _ambient_may_run()

func _step_ambient(dt: float) -> bool:
	var any := false
	var i := 0
	var allow := _ambient_may_run()
	_calm_n = 0
	while i < _ambient.size():
		var a: Dictionary = _ambient[i]
		var id := int(a["id"])
		if not is_instance_id_valid(id):
			_ambient.remove_at(i)
			continue
		var node := instance_from_id(id) as Node
		var shown := node != null and node.is_inside_tree() and (not (node is CanvasItem) or (node as CanvasItem).is_visible_in_tree()) and node.can_process()
		var live := allow and shown and _now - maxf(_touch_t, float(a["born"])) < float(a["max"])
		if live:
			a["on"] = true
			a["calm_on"] = false
			any = true
			(a["run"] as Callable).call(dt)
		elif allow and shown and bool(a.get("calm", false)):   # past its time: it goes on, calm (no park)
			a["on"] = false
			a["calm_on"] = true
			_calm_n += 1
			(a["run"] as Callable).call(dt)
		elif bool(a["on"]) or bool(a.get("calm_on", false)):
			a["on"] = false
			a["calm_on"] = false
			var pk: Callable = a["park"]
			if pk.is_valid():
				pk.call()
		i += 1
	return any

# ================================================================================================ holds

# Keep the full frame rate while a long thing runs that is not a spring (a pod opening, a video, a fight
# preview). Freed owners drop by themselves; a finished Tween too.
func hold(owner_obj: Object) -> void:
	if owner_obj != null:
		_holds[owner_obj.get_instance_id()] = true
		_wake()

func release(owner_obj: Object) -> void:
	if owner_obj != null:
		_holds.erase(owner_obj.get_instance_id())

func _held() -> bool:
	var found := false
	for id: int in _holds:
		if not is_instance_id_valid(id):
			_dead_holds.append(id)
			continue
		var o := instance_from_id(id)
		if o is Tween and not (o as Tween).is_valid():
			_dead_holds.append(id)
			continue
		found = true
		break
	for id in _dead_holds:
		_holds.erase(id)
	_dead_holds.clear()
	if found:
		return true
	return is_inside_tree() and get_tree().get_node_count_in_group("motion") > 0   # (the old way: chest_reveal.gd, moment.gd)

# a label for the frame log (motion_meter.gd): which family is moving now ("sheet", "tab" ...), kept 0.5 s
func tag(fam: String) -> void:
	_tag = fam
	_tag_until = _now + 0.5

# ================================================================================================ input

func _input(event: InputEvent) -> void:
	# (phase 3) the "finger left" events Gesture.cancel_press sends are not a finger: on the PC its release ended the
	# real mouse "finger" and with it the touch's owner, mid-scroll
	if Gesture.sending():
		return
	_touched = true
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_fingers[st.index] = true
		else:
			_fingers.erase(st.index)
			if _fingers.is_empty():
				Gesture.touch_ended()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		if (event as InputEventMouseButton).pressed:
			_fingers[-1] = true
		else:
			_fingers.erase(-1)
			if _fingers.is_empty():
				Gesture.touch_ended()
	# a caught touch (Gesture.catch): nothing under the finger sees the rest of it
	if Gesture.catching and event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION and not Gesture.sending():
		get_viewport().set_input_as_handled()
	_touch_t = _now
	_wake()

# the first touch wakes everything at once (within one low-processor sleep)
func _wake() -> void:
	_still = 0.0
	if parked or resting:
		parked = false
		resting = false
		Perf.resting = false
		apply_policy()

# ================================================================================================ the frame

func _process(delta: float) -> void:
	_now += delta
	var dt := minf(delta, MAX_DT)
	# a mouse release some node marked as handled never reaches Motion._input (it runs last): drop the mouse
	# "finger" once the button is really up (SheetDrag eats the release of a drawer dragged with the mouse)
	if _fingers.has(-1) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_fingers.erase(-1)
		if _fingers.is_empty():
			Gesture.touch_ended()
	_step_springs(dt, Engine.get_process_frames())
	_touched = false   # (springs started from here on wait for the next step: the first-frame rule)
	var amb := _step_ambient(dt)
	_meter_t -= delta
	if _meter_t <= 0.0:
		_meter_t = 1.0
		if DevTools.on:   # the on-phone frame log, dev mode only
			MotionMeter.ensure(self)
	# what is moving
	var fight := _fight_live()
	var fingers := not _fingers.is_empty()
	var held := _held()
	var moving_now := not _springs.is_empty() or fingers or held or amb
	if fingers and not fight and not _acc_off:   # every finger sample keeps its own time (VelocityTracker)
		_acc_off = true
		Input.use_accumulated_input = false
	elif (not fingers or fight) and _acc_off:
		_acc_off = false
		Input.use_accumulated_input = true
	if moving_now:
		_still = 0.0
		_legacy_busy = false
	else:
		_still += delta
	# the old tweens and a fight preview are looked at only while nothing else moves (they cost a look at the
	# tree): at once when the motion stops, then every LEGACY_LOOK, once a second while parked
	_legacy_t -= delta
	if not moving_now and not fight and (_legacy_t <= 0.0 or _still <= delta):
		_legacy_t = 1.0 if parked else LEGACY_LOOK
		_legacy_busy = _legacy_moving()
	family = _tag if _now < _tag_until else ("fight" if fight else ("touch" if fingers else ("moving" if not _springs.is_empty() or held else ("ambient" if amb else ("calm" if _calm_n > 0 else ("parked" if parked else "still"))))))
	apply_policy()

func _step_springs(dt: float, frame: int) -> void:
	# a snapshot of the keys: paint callbacks and setters may start (to / drive / kick) or stop springs while we
	# step; a spring added now takes its first step next frame (the first-frame rule), a stopped one is skipped
	for key: String in _springs.keys():
		if not _springs.has(key):
			continue
		var e: Dictionary = _springs[key]
		var id := int(e["id"])
		if not is_instance_id_valid(id):
			_dead.append(key)
			continue
		var obj := instance_from_id(id)
		var all := true
		var stepped := false
		for s in (e["s"] as Array[MSpring]):
			if s.born == frame:   # the first-frame rule: a spring born this frame waits for the next
				all = false
				continue
			stepped = true
			if not s.step(dt):
				all = false
		if not stepped:
			continue
		var vals := PackedFloat64Array()
		for s in (e["s"] as Array[MSpring]):
			vals.append(s.x)
		var val: Variant = _join(int(e["kind"]), vals)
		var paint: Callable = e["paint"]
		if paint.is_valid():
			paint.call(float(vals[0]))
		elif obj != null:
			obj.set_indexed(e["path"] as NodePath, val)
		if all:
			_dead.append(key)
	var dead := _dead.duplicate()
	_dead.clear()
	for key in dead:
		var e: Dictionary = _springs.get(key, {})
		if e.is_empty():
			continue
		var id := int(e["id"])
		if is_instance_id_valid(id):
			var rest := true   # (a paint or setter may have retargeted it after it settled: then it lives on)
			for s in (e["s"] as Array[MSpring]):
				if not s.settled():
					rest = false
			if not rest:
				continue
		_springs.erase(key)
		if is_instance_id_valid(id):
			var done: Callable = e["done"]
			if done.is_valid():
				done.call()
			settled.emit(instance_from_id(id), String(e["prop"]))

# for tools/dev/motion_unit.gd: step every spring by dt as frame `frame` (no frame policy)
func step_for_test(dt: float, frame: int) -> void:
	_step_springs(dt, frame)

# ================================================================================================ the frame policy

# a fight being played (not a pause menu, an end screen or a card pick left open: those are menus)
func _fight_live() -> bool:
	if not is_inside_tree():
		return false
	var sc := get_tree().current_scene
	if sc == null or not String(sc.scene_file_path).ends_with("battle.tscn"):
		return false
	return not (bool(sc.get("paused")) or bool(sc.get("game_over")) or bool(sc.get("stage_cleared")) or bool(sc.get("picking")))

# old tweens (finite ones: a looping tween is ambient, it may not keep the screen awake) and a fight preview
# (FightPreview draws in a SubViewport inside a page) keep the screen drawing
func _legacy_moving() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	for t in tree.get_processed_tweens():
		if t.is_running() and t.get_loops_left() >= 0:
			return true
	return _subvp > 0

# may the screen park now? (the old PerfIdle.may_rest)
func may_park() -> bool:
	return _springs.is_empty() and _fingers.is_empty() and not _held() and ambient_running() == 0 and not _legacy_busy and not _fight_live()

func apply_policy() -> void:
	if _fight_live():
		parked = false
		resting = false
		Perf.resting = false
		if _fight_hz < 0.0:   # the panel rate is read once when the fight starts (a JNI call on Android; an
			_fight_hz = MotionMeter.panel_hz()   # adaptive panel changing mode must not move the cap mid-fight)
		var cap := Perf.fight_cap(Perf.mode, _fight_hz)
		_apply(cap, Perf.mode == "saver")
		# (phase 7) the fight asks the panel only for its own cap (even pacing); uncapped it asks nothing, as before
		Native.set_frame_rate(float(cap) if cap > 0 else 0.0)
		return
	_fight_hz = -1.0
	# what the leak test learnt belongs to the screen it measured: a new scene is measured afresh
	var sc: Node = get_tree().current_scene if is_inside_tree() else null
	var sc_id: int = sc.get_instance_id() if sc != null else 0
	if sc_id != _leak_scene:
		_leak_scene = sc_id
		_leaky = false
		_leak_known = false
	var since_touch := _now - _touch_t
	var still := _still > 0.0 and not _legacy_busy and since_touch >= STILL_S
	if still and not parked:
		_leak_n = _drawn_n
		_leak_t = _now
	parked = still
	# a parked screen that still draws nearly every frame has a loop nobody registered (Home's far-off battle,
	# an old looping tween, a page not on Motion yet: phase 8 registers them). Low-processor mode would only make
	# that loop stutter (its sleep is added to every frame), so it stays off there; the safety net below caps it.
	# Low-processor mode waits until the screen has been measured once (_leak_known), and the answer is kept
	# across touches on the same scene, so a leaky screen never stutters for the first half second of each pause.
	# a calm loop (Home's far fight) draws on purpose: it is held to REST_FPS, and it is not counted as a leak (that
	# answer is kept for the scene, and would keep low-processor mode off on every page of the hub afterwards)
	var calm := _calm_n > 0
	if calm:   # (the count starts afresh when it stops)
		_leak_n = _drawn_n
		_leak_t = _now
	elif parked and _now - _leak_t >= LEAK_LOOK:
		_leaky = float(_drawn_n - _leak_n) / (_now - _leak_t) >= LEAK_FPS
		_leak_known = true
		_leak_n = _drawn_n
		_leak_t = _now
	# the safety net: after REST_AFTER without a touch, such a screen is held to the old rest cap, as before
	# phase 1. A truly still screen gets no cap: it draws nothing anyway, and without a cap its loop keeps
	# looking for a touch every few milliseconds (the first touch wakes it at once, section 3.8). Never while
	# an old finite tween or a fight preview runs (_legacy_busy: the old PerfIdle did not rest those either).
	resting = (calm and parked) or (since_touch >= REST_AFTER and (_leaky or not parked) and not _legacy_busy and _springs.is_empty() and not _held() and ambient_running() == 0 and _fingers.is_empty())
	Perf.resting = resting
	_apply(Perf.REST_FPS if resting else 0, parked and not calm and _leak_known and not _leaky)
	# (phase 7, section 3.8) the panel: its highest rate while anything moves or a finger was just there, no
	# preference once parked or held to the rest cap (the panel then drops by itself). Only changes reach the phone.
	if Native.can_set_rate():
		Native.set_frame_rate(0.0 if (parked or resting) else Native.max_refresh())

# (phase 7) Android "Remove animations" (Developer options, animator duration scale 0) -> reduced motion. Read at
# start and whenever the game comes back to the front (the phone's setting may have changed meanwhile).
func read_reduced() -> void:
	reduced = Native.animator_scale() <= 0.0 or user_reduced

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		read_reduced()

func _apply(fps: int, low: bool) -> void:
	if fps != _applied_fps or Engine.max_fps != fps:
		_applied_fps = fps
		Engine.max_fps = fps
	if low != _applied_low or OS.low_processor_usage_mode != low:
		_applied_low = low
		OS.low_processor_usage_mode = low

# ================================================================================================ helpers

static func _key(obj: Object, prop: String) -> String:
	return "%d:%s" % [obj.get_instance_id(), prop]

static func _is_fade(prop: String, preset: Vector2) -> bool:
	return preset == FADE or preset == FADE_SLOW or preset == FADE_REDUCED or prop.ends_with(":a") or prop.contains("modulate")

static func _eps_for(prop: String) -> float:
	var p := prop.to_lower()
	if p.contains("modulate") or p.ends_with(":a") or p.contains("color") or p.contains("alpha"):
		return EPS_ALPHA
	if p.contains("scale"):
		return EPS_SCALE
	if p.contains("rotation"):
		return EPS_ROT
	return EPS_POS

static func _split(v: Variant) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	match typeof(v):
		TYPE_VECTOR2, TYPE_VECTOR2I:
			var w: Vector2 = Vector2(v)
			out.append(w.x)
			out.append(w.y)
		TYPE_COLOR:
			var c: Color = v
			out.append(c.r)
			out.append(c.g)
			out.append(c.b)
			out.append(c.a)
		TYPE_FLOAT, TYPE_INT, TYPE_BOOL:
			out.append(float(v))
		_:
			out.append(0.0)
	return out

static func _join(kind: int, a: PackedFloat64Array) -> Variant:
	match kind:
		TYPE_VECTOR2, TYPE_VECTOR2I:
			return Vector2(a[0], a[1]) if a.size() >= 2 else Vector2.ZERO
		TYPE_COLOR:
			return Color(a[0], a[1], a[2], a[3]) if a.size() >= 4 else Color(0, 0, 0, 0)
		TYPE_INT:
			return float(a[0]) if a.size() > 0 else 0.0
		_:
			return float(a[0]) if a.size() > 0 else 0.0
