class_name Native
extends RefCounted
# THE ONE BRIDGE TO THE PHONE (MOTION-STANDARD.md section 3.10, phase 7). Off Android every call does nothing.
#   set_frame_rate(hz)  ask the panel for hz while the menus move (0 = no preference: the panel drops by itself)
#   max_refresh()       the panel's highest rate (120 on an S25 Ultra; the current rate off Android)
#   haptic(kind)        the phone's own touch tick (View.performHapticFeedback), at the strength set in the phone
#   animator_scale()    Developer options > Animator duration scale (0 = "Remove animations" -> Motion.reduced)
# Two ways in, tried in this order:
#   1. our own Android plugin "StarholdNative" (android_plugin/, built into addons/starhold_native/bin/): all four,
#      everything that touches a View or the window on Android's UI thread.
#   2. without it (an APK built without Gradle): Godot's own AndroidRuntime + JavaClassWrapper give the haptic
#      tick and the animator scale; the frame-rate request is then a no-op.
# Haptic.* is the only caller of haptic(); Motion is the only caller of set_frame_rate().

# android.view.HapticFeedbackConstants (the plugin turns the Android 11 ones into older ticks on older phones)
const LONG_PRESS := 0
const KEYBOARD_TAP := 3
const CLOCK_TICK := 4
const GESTURE_START := 12
const GESTURE_END := 13
const CONFIRM := 16
const REJECT := 17

static var _looked := false
static var _plugin: Object = null     # way 1
static var _rt: Object = null         # way 2: the AndroidRuntime singleton
static var _asked := -1.0             # the last rate asked for (only changes go to the phone)
static var _max := -1.0
static var asked_n := 0               # how many frame-rate requests went out (tests and the meter read it)

static func _find() -> void:
	if _looked:
		return
	_looked = true
	if OS.get_name() != "Android":
		return
	if Engine.has_singleton("StarholdNative"):
		_plugin = Engine.get_singleton("StarholdNative")
	elif Engine.has_singleton("AndroidRuntime"):
		_rt = Engine.get_singleton("AndroidRuntime")

# true when the phone's own haptics can be played (either way in)
static func available() -> bool:
	_find()
	return _plugin != null or _rt != null

# true when frame-rate requests reach the panel (the plugin only)
static func can_set_rate() -> bool:
	_find()
	return _plugin != null

# which way in: "plugin", "runtime" or "none" (the Settings frame counter and REVIEW notes show it)
static func route() -> String:
	_find()
	return "plugin" if _plugin != null else ("runtime" if _rt != null else "none")

static func set_frame_rate(hz: float) -> void:
	hz = maxf(hz, 0.0)
	if is_equal_approx(hz, _asked):
		return
	_asked = hz
	if not can_set_rate():
		return
	asked_n += 1
	_plugin.call("setFrameRate", hz)

# the rate last asked for (0 = no preference, -1 = never asked)
static func asked_rate() -> float:
	return _asked

static func max_refresh() -> float:
	if _max > 0.0:
		return _max
	var hz := 0.0
	if can_set_rate():
		hz = float(_plugin.call("maxRefresh"))
	if hz <= 0.0:
		hz = DisplayServer.screen_get_refresh_rate()
	if hz > 0.0:
		_max = hz   # (kept: the panel's modes do not change while the game runs)
	return maxf(hz, 0.0)

static func haptic(kind: int) -> void:
	_find()
	if _plugin != null:
		_plugin.call("haptic", kind)
	elif _rt != null:
		_runtime_haptic(kind)

static func animator_scale() -> float:
	_find()
	if _plugin != null:
		return float(_plugin.call("animatorScale"))
	if _rt != null:
		return _runtime_animator_scale()
	return 1.0

# ------------------------------------------------------------------------------------------- way 2 (no plugin)

# Godot's documented pattern: the call runs on Android's UI thread through a Runnable made from a Callable.
static func _runtime_haptic(kind: int) -> void:
	var act: Object = _rt.call("getActivity")
	if act == null:
		return
	var tick := func() -> void:
		var win: Object = act.call("getWindow")
		if win == null:
			return
		var view: Object = win.call("getDecorView")
		if view != null:
			view.call("performHapticFeedback", kind)
	var run: Object = _rt.call("createRunnableFromGodotCallable", tick)
	if run != null:
		act.call("runOnUiThread", run)

static func _runtime_animator_scale() -> float:
	var act: Object = _rt.call("getActivity")
	if act == null:
		return 1.0
	var cr: Object = act.call("getContentResolver")
	var glob: JavaClass = JavaClassWrapper.wrap("android.provider.Settings$Global")
	if cr == null or glob == null:
		return 1.0
	var v: Variant = glob.call("getFloat", cr, "animator_duration_scale", 1.0)
	return float(v) if (v is float or v is int) else 1.0
