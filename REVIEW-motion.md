# Motion pass (2026-12-02)

Rudy: "I want smoothness overall, not just menu to menu: the way things move, open, hover and react."
This branch sits on top of the drawer branch (sheet_drag.gd: a sheet follows the finger, closes on a pull or a
flick, and slides out the way it came). It uses the motion audit's list. Everything below respects Battery
saver (Perf.lite): there the extra motion is shorter or skipped.

## What moves better now

**Menus**
- **Sheets are all drawers now.** Three sheets were built by hand: the Quests sheet (trophies, collection),
  the legal and credits sheet, and the weapon drawer on the Heroes page. They now rise by their own height,
  can be dragged down by the handle, and slide back down the way they came, exactly like every house sheet.
  The weapon drawer used its own timings (in 0.24 s, out 0.18 s). It now uses the house timings. The
  Expedition station sheets slide back down when they close. They still cannot be pulled away, because a
  station sheet stays until he takes what it offers. One shared handle (UIKit.sheet_grip).
- **Home tabs move sideways.** The new page slides in 40 px from the side of the tab he tapped. The old one
  slides 30 px the other way. So the page and the bar's gliding notch agree. Before, every tab change rose
  from below.
- **Tabs.** On a page's main tab strip, the open tab now widens over 0.24 s and the old one narrows (it used
  to jump). On a row of sub-tabs, the lit pill glides from the old tab to the new one with a small overshoot.
  The row is still rebuilt on each pick; the row remembers which tab was open before.
- **Buttons.** A press now darkens the button a touch as it squeezes. Fast taps no longer leave two
  animations fighting over its size (a small jitter before).
- **Bars glide.** Sheet bars, the hero level bar on the Heroes page, the weapon mastery bar, the Patrol bar
  and the stage-intel bars fill up to their value when they appear. After a level-up, the hero bar glides
  from the old level to the new one.
- **Unlock moment.** "Show me" no longer cuts to the next page. The moment steps back and fades (0.15 s), then
  takes you there. "Later" shrinks the picture while it fades. The lines rise 10 px as they fade in.
- **Supply pods.** A plain card now turns over on a soft ease, with a small lift while it is edge-on and a
  glint as its face comes round (it turned at a constant speed before). A tap during the unlock beat plays
  the rest of the beat 4 times faster. Before, it jumped, so the keycard and the doors snapped open. The
  pod doors run about 3% past their stops and settle back. The stack of cards and the show-off rays now
  move at the same speed at 30, 60 or 120 frames a second (they used to run twice as fast at 120).
- **No stutter mid-show.** The phone drops to 30 frames a second when nobody has touched it for 4 seconds.
  This no longer happens while a pod opening or an unlock moment is still playing. A page or effect can
  join the group "motion" to stay at full speed while it moves.

**The fight** (no new text anywhere)
- **The card pick no longer cuts away.** The card he took shrinks and flies to its place in the small card
  row at the top. An evolution flies into the hero instead, and his body pops as it lands. The other two
  cards drop and fade, and the title and buttons fade. The fight starts again at once, while all this
  plays.
- **When the pick opens,** the title and its line drop into place and the buttons and hint fade in after the
  third card. Before, they appeared in one frame.
- **An evolution gets a beat of hit-stop** (0.15 s). Before, only the smaller "overcharge" pick had one.
- **Hero HP bar.** On a hit, a pale chunk shows what was lost. It holds for a quarter second, then shrinks,
  and the bar blinks white. **XP bar.** It glides to its value. On a level-up it runs to the end, blinks and
  starts again from the left.
- **Core Pulse.** The wall fades over its last 0.3 s (it used to snap off). Its ring of light shoots out
  fast and slows down. When the charge becomes ready, the gold ring pops and a soft gold ring breaks off it.
- **Boss landing.** She comes down 10 px past her place and settles back. The shake, the roar and the shock
  ring hit as she lands (before, she stopped dead).
- **End screen.** Its rows (loot, objectives, damage, buttons) arrive one after another instead of all at once.

**For whoever works on motion next:** ui_kit.gd now has one place for motion: T_QUICK / T_MOVE / T_BAR,
back_out() (the bottom bar's overshoot curve), chase() (a frame-rate-fair "move toward"), glide_bar(),
sheet_grip(). Smoke checks them (_check_motion).

## Not done (and why)
- Shield ripple where a shot lands, and a real shield shatter. These are in backdrop.gd, which another
  builder is editing. They also need Luna's pictures (below).
- A hit bug is not pushed along the shot. Its drawing reads its position in many places. Moving it safely
  needs its own careful pass.
- A cross-fade between whole screens with no navy blink (flow.gd). It costs one screen-sized picture for a
  third of a second. Worth trying, but not blind.
- The HUD card row's slot does not pop when the flying card lands.
- No squash of the boss on landing (her size is one number in the drawing code).
- No counting-up numbers on the end screen.
- The bottom-bar tabs cannot be swiped sideways yet.

## Luna (brief written: Desktop "Luna to-do 3 Dec/4 motion extras")
In order: a cracked shield overlay (the first, as a check), the shield broken into 8 shards, a honeycomb
ripple ring for a hit on the shield, a 3-frame white impact spark (the game colours it per element), a gold
evolve burst, a card glint stripe, a boss landing dust ring, a gold "ready" flare for the core, and a puff of
steam for the pod doors. Left out: a "hurt" face for each of the twelve heroes. It is a lot of pictures for a
0.3 s moment.

## Not checked
- **Nothing was seen on a phone.** No frame-time measurement was taken.
- One movie of a fight (900 frames, autopick) played without errors. No level-up happened in it, so the
  card pick leaving, the HP chunk and the XP wrap were **not seen** in a picture.
- The menus were not captured. The tab glide, the sideways pages, the drawers, the pod flip and the Moment
  are checked only by smoke (it builds them and checks their wiring), not by eye.
- modes_check (the long check) was not run.
