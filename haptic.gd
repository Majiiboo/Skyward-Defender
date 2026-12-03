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
# SILENT FOR NOW: the standard keeps menu haptics off until the phone's own system ticks can be played (the
# Native bridge, phase 7); a raw motor buzz feels cheap next to them. Settings > Vibration is honoured here.
# buzz(ms) is the old raw buzz the purchase and pod moments already had: it stays exactly as it was (Sfx.buzz
# calls it) until the system ticks replace it.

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
	return false

static func _fire(effect: int) -> void:
	fired += 1
	last = effect
	if not Sfx.haptics or not available():
		return
	_system(effect)

# phase 7: View.performHapticFeedback(effect) through Native (it respects the phone's own strength setting)
static func _system(_effect: int) -> void:
	pass

# The raw motor buzz (Settings > Vibration). 10-20 ms = a small thing, 30-60 = a big one. Kept as it was for the
# purchase and pod moments until the system ticks replace it (phase 7).
static func buzz(ms: int) -> void:
	if Sfx.haptics and ms > 0 and not OS.has_feature("editor") and DisplayServer.get_name() != "headless":
		Input.vibrate_handheld(mini(ms, 80))
