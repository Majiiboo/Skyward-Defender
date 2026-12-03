# The motion standard (2026-12-03)

Rudy: "as smooth as scrolling through my Samsung Android phone ... menus and boxes and drawers opening and
closing and moving, button clicks and style ... smooth it out now and make it the standard moving forward ...
not the easier way, the better way."

This file is THE rule for every moving thing outside the fight itself (menus, sheets, pop-ups, reward moments,
the bottom bar, and the pause / card pick / end screens inside a fight). DESIGN-BAR.md rule 6 points here.
It was written from four read-only audits (2026-12-03 night): the menu motion audit, the scrolling audit, the
PC frame-time measurements (probes in the worktree `.claude/worktrees/wf_3ca876b8-1c2-3/tools/dev/smooth_probe*.gd`,
uncommitted) and the Android / One UI comparison. Nothing in it was measured on the phone yet; Phase 0 does that.

---------------------------------------------------------------------------------------------------------------

## 1. The feel, in plain English (for Rudy)

Your phone feels smooth for five reasons, and the game today misses all five:

1. **It draws twice as often.** Your S25 Ultra draws 120 pictures a second while something moves. The game is
   capped at 60 in menus (Balanced), and drops to 30 after 4 seconds without a touch. From now on, menus draw
   at the screen's full speed whenever anything moves, and draw NOTHING when everything is still (that saves
   more battery than the 30 cap did).
2. **Things move like objects, not like clips.** On the phone a drawer you flick keeps the speed of your
   finger; a sheet you grab mid-way stops under your finger; a second tap changes where a thing is going
   without it stopping first. Today every animation is a fixed clip that can only be cut and restarted. We
   replace them with "springs": one small physics rule that every moving thing in the game shares.
3. **Nothing is built while you watch.** Today a bottom-bar tap throws the page away and builds a new one, and
   the motion waits for that build. From now on pages are built once, kept, and only updated; a tap moves
   something on the very next picture.
4. **Lists glide like the phone's lists.** A flick slows down gently, a list stretches a little at its ends and
   springs back, a touch on a moving list only catches it (it never presses the button under your finger), and
   every page remembers where you had scrolled.
5. **It feels like it under your thumb.** A light, crisp tick (the phone's own system ticks, at your phone's
   vibration strength) on taps, tab changes, a drawer snapping shut and a purchase.

One look for everything: the same press, the same drawer, the same pop-up, the same tab slide, everywhere.
After the last phase nothing in the menus may move any other way (a check in the smoke test enforces it).

---------------------------------------------------------------------------------------------------------------

## 2. The rules

### 2.1 Units and the spring

- Distances are canvas units (u): the 480-wide base. On the S25 Ultra at its default resolution 1 u is about
  0.86 dp, 2.25 screen pixels.
- Every spring has mass 1, a **stiffness k** and a **damping ratio z** (z = 1: arrives without overshoot;
  z < 1: one soft overshoot). How long a spring takes depends only on k and z, never on the distance in
  units, so the Material numbers carry over one-to-one.
- A spring always carries a **velocity**. Retargeting it keeps that velocity. A finger letting go hands its
  release velocity to the spring. A spring is never "killed and restarted".
- Springs are stepped with the exact closed-form solution (section 3.2), so they run identically at 30, 60, 90
  and 120 fps. A step never uses more than 1/30 s, and a spring born this frame takes its first step next
  frame (the "first-frame rule": a build frame can never make a motion start a third of the way in).

### 2.2 The tokens (the ONLY motion numbers allowed in menu code)

Constants in `motion.gd` as `Vector2(k, z)`. Settle = within 1 % of the target.

| Token         | k    | z    | settles | Used for |
|---------------|------|------|---------|----------|
| PRESS_IN      | 3800 | 1.0  | 0.11 s  | button squeeze, press highlight in |
| PRESS_OUT     | 1400 | 0.6  | 0.20 s  | button release (one soft overshoot, about 9 % of a 4 % squeeze: felt, not seen) |
| SNAP          | 1000 | 0.8  | 0.18 s  | tab pill, sub-tab pill, bottom-bar notch, toggle knob, segmented control (about 1.5 % overshoot) |
| SPATIAL       | 700  | 0.9  | 0.19 s  | sheet opening, dialog scale, page slide after a tap, toast |
| SETTLE        | 700  | 1.0  | 0.25 s  | anything a finger lets go of (sheet settle or dismiss, pager release, list snap) |
| PAGE          | 450  | 1.0  | 0.31 s  | full-page push and pop (slide-over), the old page shifting behind |
| GROW          | 300  | 0.9  | 0.30 s  | container transform into or out of a fight |
| EDGE          | 500  | 1.0  | 0.30 s  | list overscroll return, scroll_to |
| FADE          | 1600 | 1.0  | 0.17 s  | opacity, tint, dim, blur mix |
| FADE_SLOW     | 800  | 1.0  | 0.23 s  | scroll bar fading out, big layer fades |
| VALUE         | 300  | 1.0  | 0.38 s  | bars, counters, the wallet (a second buy mid-roll keeps rolling, no restart) |
| POP           | 800  | 0.6  | 0.27 s  | reward or icon pop, NEW chip, badge, the "no" nudge of a disabled button |

Settle thresholds (`eps`): position 0.1 u, scale 0.0005, rotation 0.001 rad, alpha 0.003. Velocity must also be
below eps x 10 per second.

Only scripted shows (pod opening, unlock Moment, evolution, the fight's own effects) may use timed curves, and
then only the named curves in `motion.gd`: EMPH_DECEL cubic-bezier(0.05, 0.7, 0.1, 1.0), EMPH_ACCEL
(0.3, 0.0, 0.8, 0.15), STANDARD (0.2, 0.0, 0.0, 1.0), with the durations SHORT 0.15 s, MEDIUM 0.30 s, LONG 0.45 s.
Godot has no bezier easing, so Motion evaluates the bezier itself through `tween_method`. TRANS_BACK, raw seconds
and raw TRANS/EASE pairs are banned in menu code.

### 2.3 Families

Every family answers on the FIRST frame after the touch (latency 1 frame), can be interrupted at any moment,
and keeps its velocity when interrupted.

**Button press** (every Button, tile, card, chip, icon button)
- Squeeze to `s = 1 - clamp(6 / max(w, h), 0.02, 0.05)` (a 104 px tile goes to 0.95, a full-width gold button to
  0.98: the same felt depth on every size), PRESS_IN. Tint (self_modulate) to 0.9 with FADE.
- Outside a scrolling list: the squeeze starts on touch-down. Inside one: 90 ms after touch-down (Android's tap
  timeout), or at release if the tap was quicker, so a scroll never dents the card it starts on.
- Release: back to 1.0 with PRESS_OUT from the current scale and velocity. The pressed look is held at least
  70 ms, so a fast tap still shows a whole press.
- A scroll taking the touch cancels the press: PRESS_OUT runs, no sound, no haptic, the button never fires.
- Sound and haptic on the confirmed tap (release), not on touch-down: `Sfx.play("tap")`, `Haptic.tap()`.
- Disabled button: a POP kick on scale (down to 0.97 and back), `Haptic.reject()`, the soft "no" sound.
- Button styleboxes: `pressed` and `hover` are the same as `normal` (Godot swaps those in one frame: a hard cut,
  and hover sticks after a tap on touch screens). The press look comes only from the springs.
- Haptic mapping: button = KEYBOARD_TAP (CLOCK_TICK for small chips), gold main button = CONFIRM only when it
  completes something (buy, claim, upgrade), otherwise KEYBOARD_TAP.

**Tab switch** (the page tab strip and the sub-tab pills: one component, TabStrip + TabPager)
- The strip is laid out once at fixed widths. Nothing in it animates a layout property (no
  `size_flags_stretch_ratio`, no `custom_minimum_size`).
- The open tab's highlight is one drawn pill that moves and resizes by itself, following the pager's position
  (a float, 0..n-1): it sits between tabs while the pages are between tabs. Labels and icons cross-fade their
  colour by distance to that position. No instant flip at frame 0.
- The content is a TabPager: tab pages side by side, swipeable. The finger moves them 1:1. On release: if the
  release speed is over 400 u/s, go one page in its direction, else to the nearest page; SETTLE carrying the
  finger's velocity.
- A tap on a tab: SPATIAL to that page. A tab more than one away is staged next to the current page on the
  correct side first, so the slide is always one page wide.
- A second tap or a grab mid-slide retargets from where things are.
- Haptic CLOCK_TICK when the pager settles on a new tab. No sound beyond the tap.
- Tab pages are built the first time they are seen (or in slices in the background right after the page
  shows), then kept. Switching back never replays an entrance and never resets the scroll.

**Bottom bar** (Home / Heroes / Store / Quests / Modes)
- Tap only, no swipe between the five (Material's rule for bottom navigation; the pages inside own sideways
  swipes and rosters).
- The five pages are kept alive (section 3.5). A tap starts the change the next frame:
  - shared axis X by bar order: the old page slides 30 u away from the new one and fades out with FADE; the
    new page starts 30 u on the other side and slides in with SPATIAL, its fade-in starting when the old
    page's opacity has fallen under 0.3 (they are never both half-visible);
  - both fade as ONE picture (canvas-group mode on during the change only, section 3.7);
  - the wallpaper and the bar itself never move.
- The notch rides one float (`nav_pos`) on SNAP; the crystal's stretch follows the spring's speed. Icons
  light and grow by their distance to `nav_pos`.
- A tap during a change retargets: the incoming page becomes the outgoing one from where it is. Nothing is
  queued.
- Haptic CLOCK_TICK on the tap.

**Sheet / drawer** (UIKit.sheet: every bottom drawer, the weapon drawer, the Expedition station sheet)
- Opens from `h + LIP` to 0 with SPATIAL. The dim, and the frosted blur behind it, are not tweened: they are
  computed every frame from how far the sheet has risen, so they are always in step with it.
- The finger takes the sheet after SLOP (10 u) of travel and moves it 1:1; above its rest it rubber-bands
  (`L * (1 - 1 / (x * 0.55 / L + 1))`, L = 26 u).
- Release: dismiss if it is more than 30 % down or moving down faster than 600 u/s; then SETTLE towards
  `h + LIP` starting at the finger's velocity. Otherwise SETTLE back to 0 with the finger's velocity (an upward
  flick carries on up into a small overshoot of the rubber band and settles).
- Back button, tap outside, the X: SETTLE towards `h + LIP` from rest. One close path (on_close runs once).
- Grab mid-open or mid-close: the spring stops under the finger with no jump.
- A list in a sheet at its top hands a downward pull to the sheet (as today).
- Predictive back (Android 14+, Phase 7): while the thumb swipes from the edge the sheet moves down by
  `progress * 48 u`, the dim drops by 30 %; cancel = SETTLE back; commit = dismiss with the current velocity.
- Haptic GESTURE_START when the finger takes the sheet, GESTURE_END when a drag dismisses it.

**Dialog / pop-up** (UIKit.dialog: confirm, the menu drop-down, the rewards card, the rarity moment's card)
- One centred card. Opens: scale 0.92 to 1 with SPATIAL, opacity with FADE, dim with FADE; pivot set from its
  size AFTER layout (the `pop_in` corner-growth bug cannot happen).
- Closes: scale to 0.96 with SNAP, opacity to 0 with FADE (exits are quicker than entrances).
- The card fades as one picture (canvas-group mode while fading).
- Toast: sits on a non-container wrapper; in = rise 16 u with SPATIAL + FADE; out = fade + sink 8 u; a new toast
  pushes the old one up and out while it comes in (no cut). One visible at a time.

**Page change** (Settings, Forge, Research, Season, Star Chart, Campaign, Expedition: section 3.6)
- Slide-over: the new page slides in from the right edge (x = W to 0) with PAGE; the page under it moves to
  x = -0.25 W with PAGE and a dim rect over it goes to 0.35 with FADE. No page is faded as a whole, so no double
  exposure and no canvas group is needed.
- Back: the reverse, starting at the current position and velocity. With predictive back (Phase 7) the top
  page follows the thumb (x = progress * 0.35 W, scale 1 to 0.95) and commits or cancels with SETTLE.
- The fight in and out (section 3.6): container transform with GROW; the navy veil only as a fallback when
  the fight's load is slower than the grow.

**List appear** (a page or tab shown the FIRST time, a sheet's rows)
- One entrance per change: the page or sheet moves; rows only fade (FADE) and rise 8 u (SPATIAL) through their
  MotionSlot (section 3.4), stagger 16 ms, only rows on screen, at most 8, so the whole entrance ends within
  0.3 s. Rows below the screen are simply there.
- Returning to a kept page or tab: no entrance at all.
- Content changing in place (a buy, a claim, an upgrade): never a rebuild. Values roll (VALUE), changed rows
  pulse with POP, inserted rows fade in while the rows below move down, removed rows fade and shrink to 0.96 while
  the rows below move up. Moves use FLIP (section 3.4).

**Scroll** (every list: KineticScroll, section 3.3)
- Follows the finger 1:1 at sub-pixel precision; release velocity from a least-squares fit of the last 100 ms.
- Fling: exponential friction, time constant TAU = 0.32 s (glide distance = v0 x TAU), velocity between 60 and
  8000 u/s, the same at every frame rate.
- Edges: stretch (One UI / Android 12+): the content scales along the axis up to 1.06, anchored at the pulled
  edge; a fling into an edge is absorbed into the stretch; release springs back with EDGE. Maps (Campaign
  trail, Expedition board) rubber-band by moving instead of stretching.
- A touch on a list moving faster than 80 u/s, or on a stretched edge, only catches it: no button, stage or
  platform under the finger sees that touch.
- One direction per gesture: decided once at SLOP; sideways only if |dx| > 1.73 |dy| (within 30 degrees of
  horizontal), otherwise vertical. The deepest scroller that can still move that way owns it; at its end it
  hands the rest to its parent.
- Thin overlay bar: 3 u wide, radius 1.5, TEXT colour at 35 %, 3 u from the edge, at least 32 u long; fades in
  while moving (FADE), out 600 ms after stopping (FADE_SLOW); takes no layout width.
- Code jumps (to the next stage, to "you are here") use `scroll_to(y)` with EDGE; any touch stops it and takes
  its velocity.
- Every list remembers its position per page / tab / sub-tab for the session.

**Reward moment** (Moment, rewards, chest_reveal, level up, evolution)
- These stay choreographed shows, but: their pieces pop with POP or SPATIAL springs; timed parts use the named
  curves and durations only; they start under the first-frame rule; a tap skips by retargeting every spring to
  its end and running the remaining timeline at 4x (a fast-forward, never a cut).
- The card or panel fades as one picture (canvas-group mode while fading).
- Rays, bobbing and sheen are "ambient" (section 3.8): they run at the panel rate while the moment is up (at most
  8 s), then come to rest.
- Haptic: CONFIRM when the reward lands; a heavier effect (EFFECT_HEAVY_CLICK) only for Epic and up.

### 2.4 Interruptibility, in one line each

| Family           | Grab mid-motion        | Second tap mid-motion      | Back mid-motion            |
|------------------|------------------------|----------------------------|----------------------------|
| Press            | n/a                    | retargets the same spring  | n/a                        |
| Tab / sub-tab    | the pager stops under the finger | retargets              | n/a                        |
| Bottom bar       | n/a                    | retargets (no queue)       | goes Home with the same motion |
| Sheet            | stops under the finger | n/a                        | dismisses from where it is |
| Dialog           | n/a                    | close retargets the open   | closes from where it is    |
| Page push / pop  | predictive back only   | a second push waits until the slide passes 80 % | pops from where it is |
| Scroll / fling   | caught, no tap         | n/a                        | n/a                        |
| Reward moment    | tap = fast-forward     | tap = fast-forward         | fast-forward, then close   |

---------------------------------------------------------------------------------------------------------------

## 3. The architecture

### 3.1 New files (project root, next to ui_kit.gd)

| File                     | Kind                        | What it is |
|--------------------------|-----------------------------|------------|
| `motion.gd`              | autoload `Motion`           | the tokens, every running spring, timed curves, the first-frame rule, the frame-rate policy, ambient loops, canvas-group fades, reduced motion |
| `motion_spring.gd`       | `class_name MSpring`        | one damped spring (float), exact step |
| `gesture.gd`             | `class_name Gesture` (static) | the one owner of a touch: slop, direction lock, claim, cancel children, catch |
| `velocity_tracker.gd`    | `class_name VelocityTracker`| ring buffer of (usec, pos), least-squares velocity over 100 ms |
| `kinetic_scroll.gd`      | `class_name KineticScroll`  | the house list (replaces every ScrollContainer in menus) |
| `scroll_memory.gd`       | `class_name ScrollMemory` (static) | positions per key for the session |
| `motion_slot.gd`         | `class_name MotionSlot`     | a container child whose inner content moves without layout fighting it |
| `tab_strip.gd` + `tab_pager.gd` | classes              | the one tab component (strip + swipeable pages) |
| `shell.gd`               | on hub.tscn's root          | kept tab pages, the page stack, the layers (pages, stack, sheets, moments, toasts) |
| `frost.gd` + `frost_kawase.gdshader` | class           | the frozen blur behind sheets and dialogs |
| `haptic.gd`              | `class_name Haptic` (static)| tap(), tick(), confirm(), reject(), grab(), drop(), heavy(); system effects through `Native`, else nothing |
| `native.gd`              | `class_name Native` (static)| the bridge to Android: frame rate, haptics, predictive back, animator scale |
| `tools/dev/motion_probe.gd`, `tools/dev/motion_unit.gd`, `tools/dev/scroll_test.gd` | tests | section 3.9 |
| `motion_meter.gd`        | dev overlay (DevTools.on)   | on-phone frame log, section 3.9 |

`MenuAnim` (menu_anim.gd) is deleted in Phase 2. `sheet_drag.gd` stays but is rebuilt on Motion + Gesture.
`perf_idle.gd` is folded into Motion's frame policy (Phase 1).

### 3.2 The spring core

```gdscript
class_name MSpring
extends RefCounted
# One damped spring, mass 1. Exact solution of x'' = -k (x - target) - 2 z sqrt(k) x', so it is
# frame-rate independent and never explodes. z is clamped to 0.3..1.0 (no overdamped case needed).
var x := 0.0
var v := 0.0
var target := 0.0
var k := 700.0
var z := 0.9
var eps := 0.1
var born := 0            # Engine.get_process_frames() when started; first step happens the frame after

func set_preset(p: Vector2) -> void:
	k = p.x
	z = clampf(p.y, 0.3, 1.0)

func step(dt: float) -> bool:   # true = settled (x snapped to target, v = 0)
	var w := sqrt(k)
	var c1 := x - target
	if z >= 0.999:
		var c2 := v + w * c1
		var e := exp(-w * dt)
		x = target + (c1 + c2 * dt) * e
		v = (c2 - w * (c1 + c2 * dt)) * e
	else:
		var wd := w * sqrt(1.0 - z * z)
		var c2 := (v + z * w * c1) / wd
		var e := exp(-z * w * dt)
		var cs := cos(wd * dt)
		var sn := sin(wd * dt)
		x = target + e * (c1 * cs + c2 * sn)
		v = e * ((c2 * wd - z * w * c1) * cs - (c1 * wd + z * w * c2) * sn)
	if absf(x - target) < eps and absf(v) < eps * 10.0:
		x = target
		v = 0.0
		return true
	return false
```

```gdscript
# motion.gd (autoload Motion, PROCESS_MODE_ALWAYS, process_priority -100 so springs apply before pages draw)
const PRESS_IN := Vector2(3800, 1.0)
const PRESS_OUT := Vector2(1400, 0.6)
const SNAP := Vector2(1000, 0.8)
const SPATIAL := Vector2(700, 0.9)
const SETTLE := Vector2(700, 1.0)
const PAGE := Vector2(450, 1.0)
const GROW := Vector2(300, 0.9)
const EDGE := Vector2(500, 1.0)
const FADE := Vector2(1600, 1.0)
const FADE_SLOW := Vector2(800, 1.0)
const VALUE := Vector2(300, 1.0)
const POP := Vector2(800, 0.6)
const MAX_DT := 1.0 / 30.0

# Drive a property. A spring already driving obj:prop is RETARGETED (keeps its velocity).
# prop uses Godot's indexed path: "scale", "position:y", "modulate:a", "self_modulate", "nav_pos" ...
# Vector2 / Color properties get one MSpring per component under the hood.
func to(obj: Object, prop: String, target: Variant, preset: Vector2, v0: Variant = null) -> void
func kick(obj: Object, prop: String, impulse: float, preset: Vector2) -> void   # velocity added, target unchanged
func velocity(obj: Object, prop: String) -> Variant                             # for hand-offs (finger to spring)
func stop(obj: Object, prop: String) -> Variant                                 # freeze where it is, return velocity
func moving(obj: Object, prop: String = "") -> bool
# A value that is not a property: a counter, a bar, the pager position. paint(x) is called each frame.
func drive(owner: Object, key: StringName, from: float, to: float, preset: Vector2, paint: Callable) -> MSpring
# Scripted shows only: a timed curve with the named bezier.
func timed(obj: Object, prop: String, target: Variant, secs: float, curve: int) -> Tween
# One-picture fades (3.7).
func group_fade(ctl: CanvasItem, alpha: float, preset: Vector2 = FADE) -> void
# Ambient loops (3.8).
func ambient(node: Node, run: Callable, park: Callable, max_secs: float = 8.0) -> void
# Keep the full frame rate while a long thing runs that is not a spring (a pod opening, a video, a fight preview).
func hold(owner: Object) -> void
func release(owner: Object) -> void
var reduced := false   # Android "Remove animations" / animator scale 0: springs jump to target, fades stay (FADE)
```

Springs live in one Dictionary keyed by `obj.get_instance_id()` + prop; a freed object drops its springs on
the next step. One `_process` steps them all with `min(delta, MAX_DT)`; a spring whose `born` is this frame
waits. No `create_tween()` per motion, no allocation per frame.

`UIKit.count_up`, `glide_bar`, `pulse`, `pop_in`, `press_fx`, `breathe`, `toast` keep their names during the
migration but call Motion inside (Phase 2), so pages keep working while they are moved one by one.

### 3.3 KineticScroll (the house list)

```gdscript
class_name KineticScroll
extends Control                    # clip_contents = true; NOT a ScrollContainer
signal scroll_started
signal scroll_ended
const SLOP := 10.0                 # Gesture.SLOP, the only tap-or-drag threshold in the game
const TAU := 0.32
const V_MIN := 60.0
const V_MAX := 8000.0
const CATCH_V := 80.0
const STRETCH_MAX := 0.06
@export var horizontal := false
@export var edge_mode := 0         # 0 stretch (lists), 1 rubber band (maps)
var content: Control               # the one child; its height = its minimum size; sized by us
var scroll_y: float                # the float offset (get/set)
var scroll_vertical: int           # compatibility shim for old code: get = int(scroll_y), set = jump
func scroll_to(y: float, animated := true) -> void          # EDGE spring, stopped by any touch
func follow(target: Callable) -> void                       # keep something in view (Expedition hero hop)
func remember(key: String) -> void                           # ScrollMemory, restored before the first draw
func keep_across_refill() -> void                            # content changes keep the same top row in place
func is_catching() -> bool                                   # for stage_map / run_map tap tests
func ensure_visible(c: Control) -> void
```

- Reads `InputEventScreenTouch` / `InputEventScreenDrag` in `_input` (mouse on the PC for tests), before any
  control. `Input.use_accumulated_input = false` while a gesture is live (every finger sample keeps its own
  time), back on at lift. Samples go into one VelocityTracker (least squares over 100 ms, at most 20 samples;
  speed 0 if the finger rested 40 ms before lifting). Also try `input_devices/buffering/agile_event_flushing`
  = true (Android; confirm the exact name in the 4.7 docs in Phase 0).
- Gesture flow: down -> if moving faster than CATCH_V or stretched: catch (the event is marked handled, the
  emulated mouse events of that touch are eaten, nothing below sees it) -> else let it through and wait for
  SLOP -> direction lock (Gesture) -> claim: cancel the press of whatever is under the finger (the same "finger
  left" event SheetDrag sends today, sheet_drag.gd:239-255) -> move 1:1.
- Fling is analytic: `y(t) = y0 + v0*TAU*(1 - exp(-t/TAU))`, so it never ends with a jolt; it ends when the
  remaining distance is under half a screen pixel. Crossing an edge mid-fling switches to the edge spring with
  the velocity at that moment.
- The offset is a float. At rest it snaps to the nearest SCREEN pixel (`round(y * s) / s`, s = the stretch
  scale), never to a whole canvas unit.
- Sub-pixel motion: Godot rounds Control positions to whole canvas units (`gui/common/snap_controls_to_pixels`,
  on by default), which is 2.25 screen pixels a step here. The standard turns it OFF project-wide (Phase 0
  checks text and icons stay crisp at rest on the phone). Fallback if it does not: the content sits under a
  `Node2D` mover (Node2D positions are not snapped) and the mover carries the offset.
- Content height changes (a picture arrives, a row grows) keep the top visible row in place (anchor-row
  rule), so nothing jumps.
- Replaces: `smooth_scroll`, `tap_fix`, `hold_scroll`, `_ws_keep_scroll`, every `scroll_vertical = 0` reset,
  every tween on `scroll_vertical` (stage_map.gd:184, run_map.gd:1096, 1122, 1665), and the tree-wide
  `node_added` hooks. Children keep their normal mouse filters.
- Campaign trail: split into chunks (one Control per planet, or per 800 u) that draw once and are only moved;
  only the chunk with something breathing redraws. Parallax reads the float `scroll_y`.

### 3.4 MotionSlot, FLIP and in-place updates

Containers own their children's position: writing `position` on a VBox child (today's `reveal`, `slide_in`,
`swap_in`) is overwritten by the next sort and causes the "jumped a bit" snaps. The rule: **a container child is
never animated directly.**

```gdscript
class_name MotionSlot
extends Control          # the container sizes this; it is not a Container, so it never re-lays out its child
var inner: Control       # the real row / tile, at (0,0), size = slot size, pivot = size/2 (kept on resized)
# Motion springs act on inner.position / inner.scale / inner.modulate only.
static func wrap(c: Control) -> MotionSlot
```

- UIKit's row and tile builders (`tile`, `sheet_row`, `next_card`, `num_chip`, the store tiles, quest rows, weapon
  rows) return slots, so every row in the game is animatable without layout fights.
- FLIP for list changes: record each slot's global position, apply the new layout (add / remove / reorder) in
  one go, read the new positions, set `inner.position = old - new`, spring it to 0 with SPATIAL. Pure transform
  after one layout pass.
- `UIKit.sync(box, items: Array, key: Callable, make: Callable, update: Callable)` reconciles a list by key: it
  adds, removes and moves only what changed (with FLIP), and calls `update(row, item)` on rows that stay. No
  page clears and refills a list as the answer to a tap again.
- Each row type has `refresh(data)`: it changes only texts, values and states that differ; numbers roll and
  bars glide with VALUE; a changed state pulses with POP.

### 3.5 Kept pages (the Shell)

hub.tscn's root becomes the Shell, with layers in this order: wallpaper, Tabs, Stack, bottom bar, Sheets,
Moments, Toasts.

- The five bar pages are instantiated once: Home at start, the other four in slices after Home is on screen
  (the `_warm_pages` slot), each slice at most 2 ms on the PC. Hidden pages: `visible = false`,
  `process_mode = PROCESS_MODE_DISABLED`. They are never freed while the Shell lives.
- Page hooks (every page script):
  ```gdscript
  func on_show(first: bool) -> void    # data may have changed while hidden: refresh in place (<= 2 ms PC)
  func on_hide() -> void               # park ambient loops, close own sheets
  func build_step() -> bool            # optional: one slice of a big build; true when done
  ```
- Data changes are found by a revision counter bumped by every save write (save_io.gd) plus a per-area
  counter where cheap; `on_show` does nothing when nothing it reads has changed.
- Building rule (also for timers): nothing is built, loaded or laid out on a frame the player is watching move.
  Things a page shows by itself later (the story note, an announcement) are built while hidden or in slices
  and only revealed.
- Shader and picture warm-up: during the title's loading, every menu material (each surface kind, dim, deep,
  nav icon, nav crystal, frost, pilot-rig shaders, Kawase) is drawn once on 1-pixel controls off-screen, and
  the five pages' pictures are touched so they upload while the logo shows.

### 3.6 The page stack and the fight

- `Shell.push(path, from: Control = null)` / `Shell.pop()`: Settings, Forge, Research, Season, Star Chart,
  Campaign and Expedition stop being scene changes. A pushed page is instantiated in slices BEFORE its slide
  starts (the tap answers at once with the press; the slide starts when the page is ready, target at most
  3 frames on the phone; the load starts on button_down, not on pressed). Pages already in `WARM` are
  pre-instantiated.
- Pages keep their own `page_bg` (opaque), so the slide-over never needs a fade.
- `UIKit.go` and `UIKit.to_tab` call the Shell; Flow (flow.gd) remains only for the fight.
- Into a fight: the tapped stage card / fight button grows into a full-screen panel in the planet's sky colours
  (GROW, from the card's rect) while the battle loads on its thread; when loaded, the battle appears under the
  panel and the panel fades (FADE). Navy veil only if the load is still running when the grow ends.
- Out of a fight: decided by measurement in Phase 6. Preferred: the Shell stays alive, hidden and disabled,
  under the root during the fight (instant return, Home never rebuilds), if the S25's memory (PSS) rises by
  less than 150 MB and the fight's frame times do not change. Otherwise the Shell is instantiated hidden during
  the end screen (which stands still) in slices, and the return shrinks the end screen into the stage card.

### 3.7 One-picture fades

Fading a parent's `modulate` fades each child separately (cards over backdrops show through each other).
Composite layers fade through Godot's canvas-group mode, switched on ONLY while they fade:
`RenderingServer.canvas_item_set_canvas_group_mode(ctl.get_canvas_item(), RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, ...)`
at the start of `Motion.group_fade`, back to DISABLED when the fade settles. At rest a layer costs nothing extra.
Phase 0 confirms this works in GL Compatibility and measures its cost on the phone; if it does not, the
fallback is a real CanvasGroup parent built into the dialog and moment roots only (short-lived layers).
Single items (an icon, a label) keep plain modulate.

### 3.8 Frame rate, rest and ambient loops

Motion owns the frame-rate policy (perf_idle.gd folds into it):

| State (menus)                                      | Engine.max_fps | low_processor_usage_mode | Panel request (Native) |
|----------------------------------------------------|----------------|--------------------------|------------------------|
| Moving: a spring runs, a finger is down, a fling, a hold | 0 (v-sync paces to the panel) | off | the panel's highest rate (120) |
| Still for 1.5 s: ambient loops park (they settle to a rest pose with FADE_SLOW) | 0 | off | 120 |
| Parked: nothing moves                              | 0              | on (nothing is redrawn unless something changes) | no preference (the panel drops by itself) |

- The first touch wakes everything within one low-processor sleep (about 7 ms).
- Ambient loops register with `Motion.ambient(node, run, park, max_secs)`: rays, bobbing, breathing, sheen,
  wallpaper drift, the nav icon float, Home's far-off battle (max_secs 20). They run at the panel rate while the
  screen is in use, for at most max_secs after the last touch, then park smoothly. They never step at 30 fps.
- menu_backdrop.gd's every-second-frame redraw goes (it made the motes step at 30 fps).
- The fight keeps the Perf mode, but any remaining cap must divide the panel rate
  (`DisplayServer.screen_get_refresh_rate()`), and Native asks the panel for that rate (Balanced fight: panel
  60, cap 60: even pacing). Saver: menus still move at the panel rate (springs are cheap), no ambient loops,
  fight 30.
- What Rudy decides: the Settings names (Balanced now means "menus at full speed while moving").
- Swappy frame pacing is Vulkan-only in Godot and does nothing with GL Compatibility; Godot does not ask Android
  for a high refresh rate by itself, and Android 15 / Samsung's Game Optimizing Service may hold a "Game"
  category app at 60. Hence Native (3.10). A side test of the Mobile (Vulkan) renderer is in Phase 7, measured
  on the phone before any decision.

### 3.9 Measuring

**Budgets** (the S25 Ultra at 120 Hz is the truth; the PC is a proxy about 3.5x faster):

| Family                     | Latency (touch -> first moved frame) | Every frame during the motion (phone) | PC proxy (TIME_PROCESS) |
|----------------------------|--------------------------------------|---------------------------------------|-------------------------|
| Press, tab, notch, scroll  | 1 frame                              | <= 8.3 ms, no missed v-sync           | <= 1.5 ms               |
| Sheet, dialog, toast       | 1 frame                              | <= 8.3 ms; the build frame BEFORE the motion may take <= 16.6 ms (one missed v-sync, before anything moves) | build <= 5 ms, motion <= 1.5 ms |
| Bottom-bar change          | 1 frame                              | <= 8.3 ms (pages are kept)            | <= 1.5 ms               |
| Page push / pop            | <= 3 frames (the page is built before it moves) | <= 8.3 ms                   | slices <= 2 ms          |
| Reward moment              | 1 frame                              | <= 8.3 ms, p99                        | <= 2 ms                 |
| Fight in                   | 1 frame (the grow starts)            | <= 8.3 ms during the grow; the load is threaded | n/a           |
| Parked menus               | n/a                                  | 0 frames drawn per second             | 0 redraws               |

**Tools**
- `tools/dev/motion_unit.gd` (headless, in smoke): MSpring gives the same curve at dt 1/30, 1/60, 1/120 (within
  0.5 u); retarget keeps velocity; settles inside the token's settle time; VelocityTracker on synthetic
  samples; KineticScroll fling distance = v0 x TAU within 2 %.
- `tools/dev/motion_probe.gd` (PC window, grows out of menu_probe.gd; fixes its freed-page crash at
  menu_probe.gd:236): drives every family by synthetic input and logs per frame: frame delta,
  `Performance.TIME_PROCESS`, draw calls, and the latency in frames from the input event to the first frame the
  target's transform changed. Prints PASS / FAIL against the PC proxy column. Run with an override.cfg.
- `motion_meter.gd` (in the game, DevTools.on): writes frame deltas, panel refresh rate, draw calls, p50 / p99 /
  worst per family into `user://motion_log.csv`; read with `adb exec-out run-as com.skybound.defender cat
  files/motion_log.csv` (debug build). The Settings frame counter also shows the refresh rate and the 1 % low.
- Phone runs repeatable through adb: `adb shell input swipe ...` (flings of fixed length and time),
  `adb shell input tap ...`; presented frames with `adb shell dumpsys SurfaceFlinger --timestats -clear -enable`
  then `-dump`; panel mode with developer option "Show refresh rate" and `adb shell dumpsys display`.
- `tools/dev/scroll_test.gd` (phone): the same swipe 10 times, glide distance and time must be within +-10 %
  of each other and close to One UI Settings side by side (tune TAU 0.26..0.40 there, once, for every list).

### 3.10 Native (Android)

One bridge, `native.gd`, with a GDScript fallback that does nothing on the PC:

```gdscript
class_name Native
static func available() -> bool
static func set_frame_rate(hz: float) -> void          # Surface.setFrameRate(hz, COMPATIBILITY_DEFAULT, CHANGE_FRAME_RATE_ONLY_IF_SEAMLESS) on API 30+; else preferredDisplayModeId
static func max_refresh() -> float
static func haptic(effect: int) -> void                # View.performHapticFeedback: KEYBOARD_TAP, CLOCK_TICK, CONFIRM, REJECT, GESTURE_START, GESTURE_END; respects the phone's own strength setting
static func animator_scale() -> float                  # Settings.Global ANIMATOR_DURATION_SCALE (0 = "Remove animations" -> Motion.reduced)
# predictive back (needs the plugin): signals back_started(edge), back_progress(p), back_cancelled, back_invoked
```

Two ways, tried in this order:
1. **No plugin** (Phase 0 spike): Godot 4.4+ has an `AndroidRuntime` singleton (the activity) and
   `JavaClassWrapper`, which can call `performHapticFeedback` and read the animator scale from GDScript. If
   the calls work from Godot's thread on the S25, haptics and reduced motion ship without any build change.
   Frame-rate requests and predictive back need the UI thread or a callback class, so they probably cannot.
2. **Our own Android plugin (v2)**, about 150 lines of Kotlin, no third-party code: source in `android_plugin/`
   (with .gdignore), the built .aar in `addons/starhold_native/`. Does all of the above on the UI thread and
   registers an `OnBackAnimationCallback` (manifest `android:enableOnBackInvokedCallback="true"`). First check
   whether Godot 4.7's own activity already registers a back callback that would clash. Needs Gradle builds
   (the "Android Play" preset has `use_gradle_build=true`; the test preset "Android" has it off and would switch)
   and downloads (section 5): Rudy approves first.

Haptics are OFF in menus until one of the two works: a raw motor buzz (`Input.vibrate_handheld`) feels cheap
next to the phone's own ticks. The existing purchase and pod buzzes stay as they are until then. All haptics go
through `Haptic.*`, honouring Settings > Vibration.

---------------------------------------------------------------------------------------------------------------

## 4. The build plan

One phase at a time (memory: usage-sparing, one-area-at-a-time). Each phase: commit per item, smoke before each
commit, motion_probe PASS for the families it touches, a phone check of its row in section 6, then Rudy plays it
before the next phase starts. Every phase leaves the game working: old helpers keep their names and call the new
core until the sweep.

### Phase 0: measure and settle the unknowns (no visible change)
- What: motion_probe.gd, motion_meter.gd, the frame counter's refresh rate and 1 % low. A baseline on the S25:
  real panel rate in menus in Balanced and Full, SurfaceFlinger timestats for: a bottom-bar tap to Heroes, a
  sheet open / drag / close, a Store fling, a page change to Settings and back, a reward moment.
- Spikes (throwaway scenes under tools/dev/, not shipped): (a) snap_controls_to_pixels off: text and icons at
  rest, side by side screenshots on the phone; (b) canvas-group mode switched on a Control in GL Compatibility,
  cost on the phone; (c) the frozen blur: the root ViewportTexture read into a quarter-size SubViewport once,
  two Kawase passes, cost on the phone; (d) AndroidRuntime + JavaClassWrapper: haptic tick, animator scale,
  `screen_get_refresh_rate`; (e) the agile-flushing setting name in 4.7; (f) Engine.max_fps = 0 in menus:
  does the panel run at 120 or is the app held at 60 (Game Optimizing Service)?
- Files: new tools only; project.godot untouched.
- Risk: none to the game. Output: REVIEW-motion-baseline.md with the numbers this standard is checked against.

### Phase 1: the motion core and the frame policy
- What: motion.gd (autoload), motion_spring.gd, velocity_tracker.gd, gesture.gd; the frame policy of 3.8 (Perf
  keeps the modes, PerfIdle's rest becomes Motion's park); ambient registry; reduced motion; snap setting per
  the spike; motion_unit.gd in smoke.
- Files: new files; perf.gd, perf_idle.gd (thin, then removed from autoloads), project.godot (autoload Motion,
  snap setting, agile flushing), menu_backdrop.gd (no half-rate redraw; registers as ambient),
  tools/dev/smoke.gd.
- Test: smoke + motion_unit; motion_probe parked-menu row (0 redraws); battery: 10 minutes on Home on the
  phone, battery temperature against the dev462 baseline.
- Risk: medium (frame policy touches every screen; the fight must keep its own cap: modes_check.gd in the
  background).

### Phase 2: press, tabs, dialog, toast, values (UIKit on the core)
- What: press_fx on springs with the size rule, the scroller-aware delay and cancel, sound on release; button
  styleboxes without pressed / hover swaps; MenuAnim deleted (hub.gd `pop_buttons` gone); TabStrip + TabPager
  (replaces `_clean_tabs` and `sub_tabs`); UIKit.dialog (pop_in, the drop-down MenuDrop, confirm); toast on a
  wrapper; count_up / glide_bar / pulse on VALUE and POP; the Store wallet rolls; Haptic.* calls in place (silent
  until Native works).
- Files: ui_kit.gd, menu_anim.gd (deleted), hub.gd (drop-down, pop_buttons), tab_kit.gd, store.gd (wallet),
  sfx.gd (buzz kinds behind Haptic).
- Test: motion_probe press / tab / dialog rows; capture.gd pictures of every page's tabs mid-slide; phone:
  fast double taps on tabs, a scroll that starts on a card (no dent, no click).
- Risk: medium (tab strips are on every page; pages that read the old row's children need small changes).

### Phase 3: KineticScroll everywhere
- What: kinetic_scroll.gd, scroll_memory.gd, overlay bar, catch, stretch, direction lock, scroll_to; swapped in
  at all 21 sites; stage_map and run_map glides onto scroll_to / follow and their tap tests onto is_catching;
  smooth_scroll, tap_fix, hold_scroll, _ws_keep_scroll deleted; Campaign trail cut into chunks.
- Files: forge.gd, gear.gd, hub.gd, modes.gd, quests.gd, research_page.gd, run_map.gd, season_page.gd,
  settings.gd, stage_map.gd, star_chart.gd, store.gd, ui_kit.gd (sheet body, helpers), hero_cards.gd,
  sheet_drag.gd (hand-over at the list top through Gesture).
- Test: motion_unit fling and edge math; scroll_test.gd on the phone side by side with One UI Settings (tune TAU
  once); phone: a tap on a gliding Store list buys nothing, the hero roster row inside Heroes never freezes the
  page, Campaign fling p99 <= 8.3 ms.
- Risk: high (every list; pages that read `get_v_scroll_bar()` or rely on ScrollContainer sizing). The
  `scroll_vertical` shim keeps old reads working; one page at a time, smoke after each.

### Phase 4: sheets, drawers and the frost
- What: SheetDrag on springs, VelocityTracker and Gesture; dim and frost from progress; frost.gd replaces the
  per-frame BackBufferCopy (and turns the frosted look back on for phones); the Expedition station sheet, the
  weapon drawer (its copy of sheet_frame), the rewards card and the rarity moment (gear.gd `_rarity_fx`) moved
  onto UIKit.sheet / UIKit.dialog; sheets open at their own height.
- Files: sheet_drag.gd, ui_kit.gd (sheet_frame, surface_mat dim), frost.gd + shader, run_map.gd, gear.gd,
  rewards.gd.
- Test: motion_probe sheet rows (open cold and warm, drag, flick, back mid-open); phone: flick-to-close keeps
  the finger's speed (no jump at release), frost cost on the open frame <= 4 ms phone.
- Risk: medium.

### Phase 5: the Shell, kept pages, in-place updates
- 5a: Shell layers, the five bar pages kept and built in slices, on_show / on_hide, shared-axis X with group
  fades, notch on SNAP, taps retarget; UIKit.enter / leave no longer used by bar pages. Pages whose data changed
  while hidden rebuild in on_show for now (measured; this is the temporary cost 5b removes).
- 5b, one page at a time (Store, Quests, Heroes weapon page, Research, Modes, Home): MotionSlot rows, UIKit.sync
  with FLIP, refresh(data); no clear-and-refill on a tap anywhere.
- Files: hub.gd (most), hub.tscn, shell.gd, nav_dock.gd, nav_icon.gd, gear.gd, store.gd, quests.gd, modes.gd,
  research_page.gd, ui_kit.gd (reveal / slide_in / swap_in / cross_fade become MotionSlot-based).
- Test: motion_probe bottom-bar row (worst frame was 40-64 ms PC, must be <= 1.5 ms process after warm-up);
  modes_check.gd in the background (every way into a fight still works); phone: Heroes tab tap moves on the
  next frame; buy five things fast in the Store: the wallet rolls, no flicker, scroll never jumps.
- Risk: high (hub.gd is large and many pages assume they are rebuilt; memory of five kept pages measured on the
  phone).

### Phase 6: the page stack and the fight transition
- What: Shell.push / pop for Settings, Forge (also out of Heroes' tab strip into the stack), Research, Season,
  Star Chart, Campaign, Expedition; UIKit.go onto the Shell; container transform into the fight; the return
  strategy of 3.6 chosen by its memory measurement; shader and picture warm-up in the title; the Campaign story
  note and Home announcements built while hidden.
- Files: shell.gd, flow.gd (fight only), ui_kit.gd (go, to_tab), settings.gd, forge.gd, research_page.gd,
  season_page.gd, star_chart.gd, stage_map.gd, run_map.gd, gear.gd, title.gd, battle.gd (the end screen hand
  back only), perf / Motion (current_scene checks).
- Test: motion_probe page rows (veil gone: tap to settled was 417-434 ms, first Campaign 783 ms); modes_check.gd;
  lesson_test.gd (the tutorials point at the right things); phone: Settings and back 20 times, memory stable.
- Risk: high (pages that call `get_tree().current_scene` or change_scene themselves; grep every one first).

### Phase 7: Native: refresh rate, haptics, predictive back
- What: native.gd + haptic.gd live; if the plugin is needed (it is for predictive back and frame-rate requests):
  android_plugin/, the .aar, Gradle builds for both presets, the manifest flag; predictive back on sheets and
  pages. Side test of the Mobile (Vulkan) renderer for Swappy pacing, measured, not switched without Rudy.
- Files: new plugin folders, native.gd, haptic.gd, export_presets.cfg, sheet_drag.gd, shell.gd.
- Test: on the phone only: "Show refresh rate" reads 120 while scrolling, drops when parked; every haptic kind
  felt once; predictive back on a sheet and a page.
- Risk: medium (build pipeline change; the test APK build gets slower). Needs Rudy's approval of the downloads.

### Phase 8: reward moments and ambient
- What: Moment, rewards, chest_reveal, level up, evolution: POP / SPATIAL pieces, named curves, fast-forward
  skip, group fades, ambient loops parked, haptics on landing.
- Files: moment.gd, rewards.gd, chest_reveal.gd, motion_fx.gd, hub.gd (announce), gear.gd.
- Test: capture.gd strips of each moment; motion_probe reward row; phone: open ten pods, skip half of them
  mid-way.
- Risk: low to medium (long choreographies; keep their look, change only how they move).

### Phase 9: the sweep
- What: delete reveal, reveal_under, slide_in, slide_under, swap_in, cross_fade, enter, leave, hold_scroll,
  back_out, T_QUICK / T_MOVE / T_BAR, the frame-wait awaits in front of motion, every remaining one-off tween in
  menu code; the lint below turned to zero; DESIGN-BAR.md rule 6 rewritten to point here; REVIEW-motion.md with
  before / after numbers per family; CLAUDE.md updated.
- The lint (in smoke.gd, added in Phase 1 as a ratchet): for every menu script, count `create_tween(`,
  `TRANS_BACK`, `set_trans(`, `tween_property(` with a numeric duration, `scroll_vertical =` and `ScrollContainer.new(`;
  the counts are stored in `tools/dev/motion_lint.txt` and may only go DOWN; in Phase 9 they must be 0 outside an
  allow-list (battle.gd, the fight's effects, chest_reveal.gd's timeline, which use Motion.timed).
- Test: smoke, modes_check, motion_probe all rows; one full playthrough on the phone by hand.
- Risk: low.

---------------------------------------------------------------------------------------------------------------

## 5. Plugins, downloads, assets, Luna

Nothing below is downloaded without Rudy naming it OK (memory: plugin-approval). Sizes marked "to check" are
read from the source page before asking.

| What | Source | Size | Needed? |
|------|--------|------|---------|
| Godot Android build template (for the plugin) | comes from the export templates already installed on this PC (Project > Install Android Build Template) | about 2 MB on disk, no download | only for Phase 7 option 2 |
| Gradle distribution + Android Gradle Plugin + Kotlin libraries (fetched by the first Gradle build) | services.gradle.org, Google Maven, Maven Central | Gradle about 130-140 MB; the libraries a few hundred MB in the Gradle cache (to check) | Phase 7 option 2 |
| JDK 17 and Android SDK platform 35 / build-tools, if not already installed for exporting | Adoptium / Android SDK manager | JDK about 190 MB, platform about 60 MB (to check what is present first) | Phase 7 option 2 |
| SmoothScroll addon | SpyrexDE/SmoothScroll on GitHub, Godot Asset Library #1399, MIT | small (to check) | NOT recommended: it cannot fix press-vs-scroll, catch, direction lock or the joint gesture with sheets. Read its constants only if Rudy wants. |
| UI sound set (soft tick, tab tick, sheet slide, toggle, confirm, reject) | Kenney "Interface Sounds", CC0, kenney.nl | about 1-3 MB (to check) | optional: today only "tap" exists; one consistent soft set makes presses feel finished. Our own synthesis in sfx.gd is the alternative. |

Everything else is written in-house: the spring core, KineticScroll, Gesture, the Kawase frost shader, the
Shell, the Native bridge and (if needed) the plugin's Kotlin. No paid assets.

**What Luna could paint** (a brief in a Desktop folder, plain black background, exact file names, one test
picture first):
1. Soft shadows as 9-slice pictures: under a sheet's top edge (`ui/shadow_sheet_top.png`, 512 x 96), around a
   dialog card (`ui/shadow_card.png`, 256 x 256, 64 px slices), under a raised tile (`ui/shadow_tile.png`,
   128 x 128). Pre-painted soft shadows cost nothing per frame and make lifting and dropping read as depth.
2. A press highlight: a soft rounded light (`ui/press_glow.png`, 256 x 128, white on black) laid over a pressed
   card at low opacity, so cards light up under the thumb the way One UI buttons do, not only shrink.
3. The bottom bar's icons in moving pieces (already her luna/3 job): the notch arrival can then move a piece
   (a turret turning, a lid lifting) instead of scaling a flat icon.
4. Reward moment layers kept separate (back glow, rays, the object, front sparkles), so they can move at
   different depths when a reward lands.
5. A fine grain tile (`ui/grain.png`, 128 x 128, grey noise) laid over the frost, so the blur does not band on
   the phone's 8-bit screen. (This one can also be generated by a tool; it is not character art.)

---------------------------------------------------------------------------------------------------------------

## 6. What only the phone can tell (Rudy's S25 Ultra)

The PC is a 60 Hz monitor, a mouse, a fast CPU and no vibration motor. These must be seen and felt on the phone,
each in the phase that builds it:

1. The real refresh rate in the menus (developer option "Show refresh rate"): 120 while moving, dropping when
   parked; whether Samsung's Game Optimizing Service holds the app at 60 (Phase 0, Phase 7).
2. Frame pacing: SurfaceFlinger timestats per family against section 3.9 (every phase).
3. The fling: length, glide-out and the stretch, side by side with One UI Settings; TAU tuned once (Phase 3).
4. Text and icon crispness at rest with pixel snapping off, and during slow motion (Phase 0, Phase 3).
5. Press feel: the 90 ms delay inside lists, no dent when a scroll starts on a card, the tap sound on release
   (Phase 2, Phase 3).
6. Haptics: every kind, at the phone's own strength, and that Settings > Vibration turns them off (Phase 7).
7. The frozen blur: how it looks, no banding, its cost on the open frame (Phase 4).
8. Canvas-group fades: cost and look in GL Compatibility on the phone's GPU (Phase 0, Phase 5).
9. Memory with five kept pages and the page stack, and (Phase 6) with the Shell kept during a fight.
10. Battery and heat: 10 minutes parked on Home and 10 minutes browsing, against the dev462 baseline
    (Phase 1, Phase 9).
11. Predictive back on sheets and pages with gesture navigation (Phase 7).
12. Shader first-use hitches after a fresh install (Phase 6 warm-up).
13. Draw calls on Home (396 on the PC): whether they cost real time on the phone's driver; if so, pack Home's
    small icons and chips into atlases (measured with motion_meter, after Phase 5).
14. "Remove animations" in Android accessibility: menus still work and fade instead of moving (Phase 1).
