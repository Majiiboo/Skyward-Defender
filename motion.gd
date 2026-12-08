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

# ---- the tokens (k, z); settle = within 1 % of the target ----
const PRESS_IN := Vector2(3800, 1.0)     # 0.11 s  button squeeze, press highlight in
const PRESS_OUT := Vector2(1400, 0.6)    # 0.20 s  button release (one soft overshoot)
const SNAP := Vector2(1000, 0.8)         # 0.18 s  tab pill, bottom-bar notch, toggle knob
const SPATIAL := Vector2(700, 0.9)       # 0.19 s  sheet opening, dialog scale, page slide after a tap, toast
const SETTLE := Vector2(700, 1.0)        # 0.25 s  anything a finger lets go of
const PAGE := Vector2(450, 1.0)          # 0.31 s  full-page push and pop
const GROW := Vector2(300, 0.9)          # 0.30 s  container transform into or out of a fight
const EDGE := Vector2(500, 1.0)          # 0.30 s  list overscroll return, scroll_to
const FADE := Vector2(1600, 1.0)         # 0.17 s  opacity, tint, dim, blur mix
const FADE_SLOW := Vector2(800, 1.0)     # 0.23 s  scroll bar fading out, big layer fades
const VALUE := Vector2(300, 1.0)         # 0.38 s  bars, counters, the wallet
const POP := Vector2(800, 0.6)           # 0.27 s  reward or icon pop, NEW chip, badge, the "no" nudge
const MAX_DT := 1.0 / 30.0
# the settle times of the table (seconds to within 1 % of the target): tools/dev/motion_unit.gd checks them.
# SNAP: the table says 0.18 s (the envelope's estimate); measured exactly, its 1.5 % overshoot comes back inside
# 1 % at 0.20 s, so 0.20 is the number checked (k and z are the table's, unchanged).
const SETTLE_S := {"PRESS_IN": 0.11, "PRESS_OUT": 0.20, "SNAP": 0.20, "SPATIAL": 0.19, "SETTLE": 0.25, "PAGE": 0.31,
	"GROW": 0.30, "EDGE": 0.30, "FADE": 0.17, "FADE_SLOW": 0.23, "VALUE": 0.38, "POP": 0.27}
const TOKENS := {"PRESS_IN": PRESS_IN, "PRESS_OUT": PRESS_OUT, "SNAP": SNAP, "SPATIAL": SPATIAL, "SETTLE": SETTLE,
	"PAGE": PAGE, "GROW": GROW, "EDGE": EDGE, "FADE": FADE, "FADE_SLOW": FADE_SLOW, "VALUE": VALUE, "POP": POP}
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
	s.snap = reduced and preset != FADE and preset != FADE_SLOW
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
	return preset == FADE or preset == FADE_SLOW or prop.ends_with(":a") or prop.contains("modulate")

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
