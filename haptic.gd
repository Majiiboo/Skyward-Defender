class_name Haptic
extends RefCounted
# THE ONE WAY TO TOUCH THE MOTOR (MOTION-STANDARD.md sections 2.3 and 3.10). Every menu tick goes through these
# names, so phase 7 only has to fill in _system():
#   tap()      a confirmed button tap             (KEYBOARD_TAP)
#   tick()     a small chip, a tab settling, the bottom bar (CLOCK_TICK)
#   confirm()  a gold button that completes something: buy, claim, upgrade (CONFIRM)
#   reject()   a disabled button tapped           (REJECT)
#   grab()     a finger takes a sheet             (GESTURE_START)
#   drop()     a drag dismisses a sheet           (GESTURE_END)
#   heavy()    an Epic-or-better reward lands     (EFFECT_HEAVY_CLICK)
# (phase 7) These are the phone's own system ticks, played through Native (View.performHapticFeedback, at the
# strength set in the phone). Where Native is missing (the PC, an APK without the plugin and without
# AndroidRuntime) they stay silent: a raw motor buzz feels cheap next to them. Settings > Vibration is honoured.
# buzz(ms) is the old raw buzz the pod and fight moments have: it stays as it was (Sfx.buzz calls it); the
# purchase / claim / upgrade sounds take confirm() instead once Native is there (sfx.gd SYSTEM_CONFIRM).

enum { KEYBOARD_TAP, CLOCK_TICK, CONFIRM, REJECT, GESTURE_START, GESTURE_END, HEAVY_CLICK }

static var fired := 0          # how many ticks were asked for this session (tests read it)
static var last := -1          # the last effect asked for (tests read it)

static func tap() -> void:
	_fire(KEYBOARD_TAP)

static func tick() -> void:
	_fire(CLOCK_TICK)

static func confirm() -> void:
	_fire(CONFIRM)

static func reject() -> void:
	_fire(REJECT)

static func grab() -> void:
	_fire(GESTURE_START)

static func drop() -> void:
	_fire(GESTURE_END)

static func heavy() -> void:
	_fire(HEAVY_CLICK)

# true once the phone's own haptic effects can be played (phase 7: the Native bridge)
static func available() -> bool:
	return Native.available()

# our names -> android.view.HapticFeedbackConstants (heavy has no View tick of its own: the long-press thud)
const SYSTEM := {
	KEYBOARD_TAP: Native.KEYBOARD_TAP,
	CLOCK_TICK: Native.CLOCK_TICK,
	CONFIRM: Native.CONFIRM,
	REJECT: Native.REJECT,
	GESTURE_START: Native.GESTURE_START,
	GESTURE_END: Native.GESTURE_END,
	HEAVY_CLICK: Native.LONG_PRESS,
}

static var _held := -1          # a tap / tick waiting for the end of this frame (-1 = none)
static var _strong_frame := -1  # the frame a CONFIRM or REJECT went out

# A light tick (tap, tick) waits for the end of the frame: when the same tap also buys, claims or upgrades (or is
# refused), the CONFIRM / REJECT replaces it instead of stacking a third pulse on top (review 2026-12-03: a gold
# buy button gave KEYBOARD_TAP + CONFIRM at once, a muddy buzz).
static func _fire(effect: int) -> void:
	fired += 1
	last = effect
	if not Sfx.haptics or not available():
		return
	var frame := Engine.get_process_frames()
	if effect == CONFIRM or effect == REJECT:
		_held = -1
		_strong_frame = frame
		_system(effect)
		return
	if effect == KEYBOARD_TAP or effect == CLOCK_TICK:
		if _strong_frame == frame:
			return
		var tree := Engine.get_main_loop() as SceneTree
		if tree != null:
			if not tree.process_frame.is_connected(_flush):
				tree.process_frame.connect(_flush, CONNECT_ONE_SHOT)
			_held = effect
			return
	_system(effect)

static func _flush() -> void:
	var effect := _held
	_held = -1
	if effect >= 0:
		_system(effect)

# View.performHapticFeedback(effect) through Native (it respects the phone's own strength setting)
static func _system(effect: int) -> void:
	Native.haptic(int(SYSTEM.get(effect, Native.KEYBOARD_TAP)))

# The raw motor buzz (Settings > Vibration). 10-20 ms = a small thing, 30-60 = a big one. Kept as it was for the
# purchase and pod moments until the system ticks replace it (phase 7).
static func buzz(ms: int) -> void:
	if Sfx.haptics and ms > 0 and not OS.has_feature("editor") and DisplayServer.get_name() != "headless":
		Input.vibrate_handheld(mini(ms, 80))
