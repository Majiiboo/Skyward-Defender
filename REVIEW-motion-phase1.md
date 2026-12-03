# Motion, phase 1: the motion core and the frame policy (2026-12-03)

MOTION-STANDARD.md is the plan. This round built its phase 1, plus the part of phase 0 that can be done on the PC.
Nothing you SEE in the menus moves differently yet: this is the engine room the next phases build on. What you
may NOTICE: menus now draw at your screen's full speed while anything moves, and draw nothing at all once a
menu page stands still.

## What changed, in plain English

1. **One motion engine for the whole game (`motion.gd`, called `Motion`).** It holds the twelve motion "tokens"
   of the standard (PRESS_IN, SNAP, SPATIAL, SETTLE, PAGE ... POP): the only motion numbers menu code may use
   from now on. Every moving thing will be a little "spring": it always knows its speed, a new target never
   stops it first, and it moves the same at 30, 60 or 120 frames a second (the maths is solved exactly, not
   stepped). No page uses it yet; phase 2 moves the press, tabs, pop-ups and toasts onto it.
2. **Three helpers for touches**: `velocity_tracker.gd` (how fast your finger was going when it let go, read
   from the last tenth of a second), `gesture.gd` (one rule for "is it a tap or a drag", "sideways or up and
   down", "who owns this touch", "this touch only stops the list, it presses nothing"). Lists and drawers
   start using them in phases 3 and 4.
3. **The frame rate in the menus is now Motion's job** (the old "PerfIdle" that dropped the menus to 30 frames
   after 4 seconds is gone, folded into Motion):
   - while anything moves, a finger is down, or a show is playing: no cap, the screen's full speed;
   - once everything has been still for a moment (and at least 1.5 s after your last touch): the game draws
     NOTHING until something changes or you touch the screen ("parked"). The first touch wakes it at once;
   - a screen that keeps drawing by itself because some of its loops are not on Motion yet (Home: the far-off
     battle, the pods, the PLAY reactor, the nav icon) is held to 30 frames a second after 4 s, exactly as
     before. Phase 8 puts those loops on Motion; then Home parks too.
4. **The fight keeps its own frame cap** (Battery saver 30, Balanced 60, Full no cap), unchanged on this PC
   and on 60 / 120 Hz screens. New: if a phone's screen rate is not a multiple of the cap (a 90 Hz screen with
   Balanced), the cap moves UP to one that is (90; changed after review, see the end), so frames come evenly
   and the fight is never slower than the mode says. Your S25 is 120 / 60 Hz: no change.
   A paused fight, a card pick or an end screen count as menus (they park when still).
5. **The menu wallpaper** (stars, motes, asteroids, shooting stars behind every page) used to redraw every
   second frame, which made the dust step at 30 a second. It now moves at full speed while you use the
   screen and holds still 8 s after your last touch. Battery saver: a still wallpaper (no "ambient" loops).
6. **Settings > Frame counter** now shows three numbers: frames a second, the screen's refresh rate, and the
   "1% low" (how fast the slowest frames are). Example: `118 fps  120 Hz  1% low 97`.
7. **An on-phone frame log** (`motion_meter.gd`, dev mode only): every frame's length, the screen rate and what
   was moving, written to `motion_log.csv` in the game's folder, with the median, the 99th-percentile and the
   worst frame per kind of motion. Read it with
   `adb exec-out run-as com.skybound.defender cat files/motion_log.csv` (a debug build). It draws nothing.
8. **Checks that keep it honest** (both in the smoke test):
   - `tools/dev/motion_unit.gd`: the same spring gives the same curve at 30, 60 and 120 frames a second; a new
     target keeps the speed; every token settles in its time; the finger-speed reader is right on made-up
     samples; the fight cap rule;
   - the "lint ratchet" (`tools/dev/motion_lint.txt`): for every menu script, how many old-style animations it
     has (in all: 142 `create_tween`, 33 bouncy `TRANS_BACK`, 194 timed `tween_property` ... see the file). A number may only go DOWN; new menu
     motion must go through Motion. Phase 9 brings them to zero.
9. **Measuring tool** `tools/dev/motion_probe.gd` (grew out of menu_probe.gd and the five measuring scripts of
   the audit): drives every kind of motion with real synthetic touches, and prints for each: how many frames
   until something moved, the main thread's work per frame, frame times, draw calls, PASS / FAIL against the
   standard's PC targets. Also fixed: menu_probe.gd crashed when a tab rebuilt its page.
10. Android setting "agile input flushing" switched on (touch samples reach the game as they happen, not once a
    frame; it does nothing on the PC). And while a finger is down in the menus every touch sample now keeps its
    own time (needed for the finger-speed reader). Both only matter on the phone.

## Before and after (this PC, Balanced, 60 Hz monitor; "process" = main-thread work of the worst frame)

The measured rows are the second (warm) round. Latency = frames from the touch reaching the game to the first
frame that shows movement (1 = the very next picture, the target).

| What | Before (dev462) | After (phase 1) | Target (PC) |
|---|---|---|---|
| Settings left alone: frames drawn a second | 30 | **0** (PASS) | 0 |
| Research left alone | 30 (same rule as Settings) | **0** (PASS) | 0 |
| Home left alone | 30 | 30 (loops not on Motion yet; phase 8) | 0 |
| First touch on a parked screen | drawing again next loop | drawing again next loop | 1 loop |
| Fight, Balanced: cap / frames a second | 60 / 60 | **60 / 60** (unchanged) | unchanged |
| Fight, Battery saver / Full | 30 / no cap | 30 / no cap (unchanged) | unchanged |
| Button press: latency, worst work | 1 frame, 3.9 ms | 1 frame, 5.2 ms | 1, 1.5 ms |
| Bottom bar to Heroes: latency, worst work | 2 frames, 152 ms | 2 frames, 161 ms | 1, 1.5 ms |
| Bottom bar to Store | 2, 85 ms | 2, 84 ms | 1, 1.5 ms |
| Sub-tab Heroes > Forge | 1, 93 ms | 1, 81 ms | 1, 1.5 ms |
| Sheet "fuel" open: latency, build | 3 frames, 5.9 ms | 3 frames, 7.0 ms | 1, 5 ms |
| Sheet "welcome back" open: latency, build | 3, 14.3 ms | 3, 14.2 ms | 1, 5 ms |
| Menu drop-down open | 1, 5.5 ms | 1, 3.9 ms | 1, 1.5 ms |
| Store list fling: latency, glide after lift | 1, 507 u | 1, 507 u | 1 |
| Unlock moment | 1, 7.9 ms | 1, 7.6 ms | 1, 2 ms |
| Page change to Settings: tap to settled | about 1 050 ms | about 1 050 ms | a slide (phase 6) |

What the table says: phase 1 changes WHEN the game draws, not how pages are built, so the tap-to-movement
numbers are the same as before (the PC varies by a few ms run to run; the probe's own bookkeeping adds about
1 ms to the "work" of the first frames). The slow numbers (a bottom-bar tap building a whole page: 85-160 ms,
sheets starting 3 frames late) are what phases 2 to 6 fix; they FAIL now, as they did before. The probe prints
the full table; both runs are summed up above.

## Decisions taken on the way (tell me if you want them otherwise)

- **Settle time of SNAP**: the standard's table says 0.18 s; measured exactly, SNAP's small overshoot comes back
  within 1 % at 0.20 s. The motion numbers (stiffness and damping) are the table's, unchanged; the check uses
  0.20 s.
- **The safety net stays**: a screen that keeps drawing with nothing registered as moving (Home today) is held
  to 30 a second after 4 s without a touch, as before. A truly still screen gets no cap (it draws nothing, and
  without a cap it notices your touch within about 7 ms).
- **A parked screen still checks for touches** about 145 times a second without drawing (that is how Godot's
  "low-processor" mode works; the standard accepts it for the fast wake). Drawing costs far more than that,
  but it is worth a battery check on the phone (below).
- **Pixel snapping (`gui/common/snap_controls_to_pixels`) left ON.** The standard turns it off only after the
  phase 0 phone check (text and icons crisp at rest on the S25, spike a). Not done: it needs the phone.
- **Reduced motion** works inside Motion (moves jump to their end, fades stay), but nothing switches it on
  yet: reading Android's "Remove animations" needs the Native bridge (phase 0 spike d / phase 7).
- The shooting star that is crossing the wallpaper when it parks disappears at once (one frame) rather than
  finishing its flight. It is faint and rare (one every 4-9 s); tell me if you ever notice it.

## Not checked

- **Nothing on the phone.** The phone half of phase 0 (the real refresh rate in the menus, whether Samsung's
  Game Optimizing Service holds the game at 60, SurfaceFlinger frame times, the six spikes a-f) still needs
  the S25 and you. So REVIEW-motion-baseline.md does not exist yet; this file has the PC baseline.
- Godot does not ask Android for 120 Hz by itself (that is phase 7, the Native bridge); "no cap" on the phone
  may still mean 60 until then.
- Home does not park yet (phase 8); the Store, Heroes, Quests and Modes tabs live inside Home, so they don't
  either. Pages opened on their own (Settings, Research, Season, Star Chart, Forge, Campaign, Expedition)
  park; Settings and Research were measured.
- The on-phone log (motion_meter.gd) was only read on the PC; reading it through adb on a debug build is not
  tried.
- (Checked: the long check, modes_check.gd, every way into a fight played to its end: MODES OK, 78 of 78. Smoke: SMOKE OK.)

## What must be felt on the phone

1. Settings > Frame counter on: does it read 120 Hz while you scroll or open things in the menus, and does the
   counter stop changing when you leave a page alone (Settings, Research)? Turn on the developer option
   "Show refresh rate" if you can.
2. Battery and heat: 10 minutes left on the Settings page and 10 minutes on Home, compared with dev462 (Home
   should be the same as before, Settings should be cooler).
3. The menu wallpaper's dust and stars: do they look smoother than before while you use the page, and does
   nothing jump when they stop 8 s after your last touch or start again on your next touch?
4. A fight in Balanced feels exactly as before (60), and the pause menu / card pick / end screen still answer
   at once.
5. Dragging lists and drawers: no difference expected yet, but tell me if anything feels off (agile input and
   per-sample touches are now on).

## Fixed after review

A code review of phase 1 found seven real problems; all seven are fixed (smoke has new rows for them).

1. **The Weapon page's Try window dropped to 30 frames a second** after 4 s without a touch (the safety net
   capped it; the old PerfIdle never did). Now the window holds Motion at full rate while it is open, and the
   safety net never caps while an old timed animation or a fight preview runs. Smoke checks it (preview open,
   5 s without a touch: still no cap; the row fails on the old code with "max_fps 30").
2. **Fight cap on 90 Hz phones (a decision for you, Rudy):** phase 1 had made Balanced 45 on a 90 Hz screen
   (the nearest even step). Until the Native bridge (phase 7) can ask the screen to switch to 60, the cap now
   only moves UP to an even step: Balanced = 90 on a 90 Hz screen, 72 on a 144 Hz monitor, 60 on 60 / 120 Hz
   (your S25: no change). The screen rate is read once when a fight starts, not every frame, so an adaptive
   screen changing mode cannot move the cap in the middle of a fight.
3. **The on-phone frame log could grow without end** in dev mode (about 25 MB an hour). It now starts again
   whenever it passes 4 MB, checked at every write.
4. **Home judders for half a second after every pause in touching** (low-processor mode came on before the
   "does this screen still draw by itself?" check had run). Low-processor mode now waits for that check, and
   its answer is kept across touches on the same screen (a new screen is checked afresh).
5. **On the PC, a drawer dragged closed with the mouse left Motion thinking a finger was still down** (the
   drawer ate the release). Motion now drops the mouse "finger" as soon as the button is really up. Phones
   were not affected.
6. **stop() / velocity() on something not moving gave a plain 0** even for a position or a colour; they now
   give a zero of the right kind (Vector2.ZERO, a clear Color, 0). Checked in the unit rows.
7. **Starting or stopping a spring from inside another spring's paint** (likely in phase 2: a counter that
   pops the wallet icon) could skip or double-step springs. Springs are now stepped from a snapshot; a spring
   started there takes its first step next frame, and one retargeted after it settled is not dropped. Checked
   in the unit rows.

Re-measured on the PC after the fixes (motion_probe, press / sheet / parked / fight): the same numbers as the
table above (Settings and Research park at 0 redraws, Home held to 30 after 4 s, the fight at 60, first touch
wakes in 1 loop). Not checked: a 90 Hz phone, a long dev-mode session on the phone.
