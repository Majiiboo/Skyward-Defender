class_name Gesture
extends RefCounted
# THE ONE OWNER OF A TOUCH (MOTION-STANDARD.md sections 2.3 and 3.3). Static helpers every gesture in the menus
# shares, so a scroll, a sheet drag and a pager all decide the same way:
#  - SLOP: the only tap-or-drag threshold in the game (10 canvas units of travel);
#  - axis(): the direction is decided ONCE, at SLOP: sideways only if |dx| > 1.73 |dy| (within 30 degrees of
#    horizontal), otherwise vertical;
#  - claim() / release(): one owner per touch; the deepest scroller that can still move claims first;
#  - cancel_press(): the control under the finger is told the finger left and lifted, so a button never fires
#    after its touch became a drag (the same "finger left" sheet_drag.gd sends);
#  - catch(): a touch on something still moving only stops it: the touch is handled, its press is cancelled, and
#    the rest of that touch's emulated mouse events are eaten (Motion._input does the eating) until it lifts.
# Phase 1 builds these; KineticScroll (phase 3) and SheetDrag (phase 4) are their users.

const SLOP := 10.0
const SIDEWAYS := 1.73        # tan(60 degrees): |dx| / |dy| above this is a sideways gesture
enum { AXIS_NONE, AXIS_X, AXIS_Y }
# PAGES THAT SLIDE SIDEWAYS TAKE A TOUCH LATER THAN A LIST DOES (10 Dec, Rudy on dev485: "I'd have to click twice.
# Not all the time"). Measured (tools/dev/tap_storm.gd INPAGE): a thumb that slid 11 units sideways while tapping a
# button (1.7 mm on his phone) was taken by the sliding pages at SLOP, and the button never fired: 9 of 9 lost. Android
# itself asks twice its tap distance before a pager takes a touch (paging slop 16 dp against 8 dp); 17 units ~ 16 dp.
# Lists keep SLOP. Users: TabPager and the pill row's swipe (TabStrip), through page_axis().
const PAGE_SLOP := 17.0

static var _owner_id := 0
static var catching := false     # read by Motion._input: emulated mouse events of the caught touch are eaten
static var _sending := false     # true while cancel_press pushes its own events (they must not be eaten)

# has the finger travelled far enough to be a drag (canvas units from where it landed)?
static func past_slop(travel: Vector2) -> bool:
	return travel.length() >= SLOP

# the gesture's axis from its travel: AXIS_NONE until SLOP, then AXIS_X or AXIS_Y
static func axis(travel: Vector2) -> int:
	if not past_slop(travel):
		return AXIS_NONE
	return AXIS_X if absf(travel.x) > SIDEWAYS * absf(travel.y) else AXIS_Y

# the same for pages that slide sideways: up and down is decided at SLOP as ever (the list's), sideways only once
# the finger has gone PAGE_SLOP sideways (AXIS_NONE until then: a tap with a small sideways slip stays a tap)
static func page_axis(travel: Vector2) -> int:
	var ax := axis(travel)
	if ax == AXIS_X and absf(travel.x) < PAGE_SLOP:
		return AXIS_NONE
	return ax

# one owner per touch: true when `who` now owns it (or already did)
static func claim(who: Object) -> bool:
	if who == null:
		return false
	var id := who.get_instance_id()
	if _owner_id != 0 and _owner_id != id and is_instance_id_valid(_owner_id):
		return false
	_owner_id = id
	return true

static func release(who: Object) -> void:
	if who != null and who.get_instance_id() == _owner_id:
		_owner_id = 0

static func owner() -> Object:
	return instance_from_id(_owner_id) if _owner_id != 0 and is_instance_id_valid(_owner_id) else null

static func owned_by(who: Object) -> bool:
	return who != null and _owner_id == who.get_instance_id()

# the end of a touch (Motion calls it when the last finger lifts)
static func touch_ended() -> void:
	var o := owner()
	_owner_id = 0
	catching = false
	# (phone note 2026-12-04, "the swipe sometimes freezes"): an owner still holding the touch when the last finger
	# is up never got its lift (an event handled on the way): it lets go now, so it is never left mid-drag
	if o != null and o.has_method("gesture_lost"):
		o.call_deferred("gesture_lost")

# the control under the finger is told the finger moved far away and lifted: a pressed button lets go without
# firing (a KineticScroll ignores these events: Gesture.sending)
static func cancel_press(vp: Viewport) -> void:
	if vp == null:
		return
	var far := Vector2(-99999, -99999)
	var mm := InputEventMouseMotion.new()
	mm.position = far
	mm.global_position = far
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	var mb := InputEventMouseButton.new()
	mb.position = far
	mb.global_position = far
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = false
	# (phase 3, found by the probe) Godot 4.7's buttons also answer the screen touch itself, not only the mouse
	# events made from it: the touch is let go far away too, or a button pressed by the touch would fire when the
	# finger lifts over it after a scroll
	var st := InputEventScreenTouch.new()
	st.index = 0
	st.position = far
	st.pressed = false
	_sending = true
	vp.push_input(mm)
	vp.push_input(mb)
	vp.push_input(st)
	_sending = false

static func sending() -> bool:
	return _sending

# a touch that lands on something still moving only catches it: nothing under the finger sees this touch
static func catch(vp: Viewport) -> void:
	if vp == null:
		return
	# (phase 3, found by the probe: the "finger left" events are pushed FIRST. Pushing an event resets the viewport's
	# "handled" flag, so a press marked handled before them reached the button under the finger after all.)
	cancel_press(vp)
	vp.set_input_as_handled()
	catching = true
