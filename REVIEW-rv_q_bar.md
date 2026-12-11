# Review of q_bar: the names under the bar buttons, and the tap test's "lost taps" (10 Dec 2026)

**Verdict: good to merge.** I found nothing to fix in the game. I added checks and two small review tools; no game file
was changed by the review.

Branch: `review-q_bar` (main + the builder's branch `worktree-wf_43de58b2-a9f-4`).

## What the build changed (I read the whole difference against main)

Five files, nothing else:

| File | What |
|---|---|
| nav_dock.gd | the quiet names (86 new lines, nothing removed) |
| store.gd | 4 lines: the scroll-to-a-section stops when the Store has left the screen |
| tools/dev/tap_storm.gd | the tap test only taps what a thumb can really hit |
| tools/dev/smoke.gd | his check block |
| REVIEW-q_bar.md | his write-up |

hub.gd, guide_walk.gd, base_tab.gd and nav_icon.gd are untouched. No number, price, reward or rule changed. Nothing a
fight reads changed (battle.gd only mentions the Store in a comment), so the long fight check was not needed.

## 1. The names: measured again by me

A new review tool (tools/dev/rv_q_bar.gd) opens the real Home in a window and uses real touches.

| What I measured | Result |
|---|---|
| Names on the bar | 5 of 5 (before: 1 of 5) |
| Bar buttons | 56 x 56, as before |
| Where a quiet name stands (480 x 960) | inside the bar (bar 870 to 954, letters 936 to 944), centred on its column, never past its column's sides |
| A real tap ON a name | opens that tab, 5 of 5 (the names take no touch themselves; the column under them does) |
| A fast double tap on a name (2 frames apart) | 5 of 5 open the tab once, one lit name after |
| Two different tabs tapped 2, 5 and 12 frames apart | 12 of 12 end with ONE lit name, the open page's |
| Seven taps round the bar as fast as a touch goes | ends with one lit name, the open page's |
| The swap of bright and quiet name on a tap | about 19 frames (a third of a second); 7 to 8 frames with Reduce motion on |
| At rest for 3 seconds | the names are redrawn 0 times |
| Switch off (NAV_NAMES=0) | no names layer at all: the old bar |

Run on: 480 x 960, 480 x 854, 864 x 960, Reduce motion on, the old crystal bar, a rich save, an older save
(save_heroes1), a first-minutes save (save_fm_new) and no save at all. All of them: 0 bad lines.

I looked at the pictures as a player (captures_review/rv_q_bar/, not in git): Home, Store and Heroes at each size.
The quiet names read clearly, sit on one line with the lit name, do not touch the icons, and the lit tab still stands
out at a glance. On the old crystal bar they read too.

## 2. The lost taps: his finding holds

| Run (by me, on this branch) | Lost |
|---|---|
| main's OLD tap test | 11 of 243: the two Store buttons at all five slide distances, 1 bar tap (the same as his number) |
| his fixed tap test | 0 of 243 |

The fixed test says what it skips and why: "GiftDay4 (100 x 74): it lets the tap through to what holds it" and
"(448 x 150): its centre is under Button '300'". I checked both in the code: the day cells of the Daily gifts card are
built to pass the tap to the card (which opens the 30-day drawer), and the wide card has its price button over its
middle. So a thumb gets what it should in both places; the old test was listening on the wrong thing.

**The Store error: now reproduced and confirmed fixed.** He fixed it by reading the code and could not make it happen.
I could (tools/dev/rv_q_scroll.gd: the Store is taken off the screen while it scrolls to a section):

| store.gd | Result |
|---|---|
| main's (without his 4 lines) | the script error "process_frame on a null instance" every time, at store.gd lines 2083 and 2094 |
| this branch | clean, at 0, 1, 2, 5 and 20 frames into the scroll |

## Checks I added

- smoke: a new block "rv_q_bar" at the end (12 checks): the switch off leaves no names layer; a real press on a quiet
  name, a double press, and two tabs pressed in one frame each leave one lit name (also with Reduce motion); the names
  stand still at rest; a first-run save has its five names; the Store leaves the screen in mid-scroll and comes back
  whole. Smoke result: see the end of this file.
- tools/dev/rv_q_bar.gd (the windowed touch test above) and tools/dev/rv_q_scroll.gd (the Store error).

## Not checked

- Not seen on a phone. Size 11 grey on a small bright screen is the one thing I cannot judge from a PC.
- I did not run the tap test on dev486 itself (it needs a second full copy of the project). His "16 of 219 on dev486"
  is taken from his report; what I confirmed is that main's old test loses 11 on today's game and that every loss is
  one of his three explained cases. The gift card and gift box that cause them are part of dev486.
- The swap of the two names was measured in frames, not watched as a film. For about a third of a second both the
  bright and the quiet name of the two tabs involved are half-visible on top of each other (different letter shapes).
  At that speed I expect nobody sees it; with Reduce motion it is shorter still.
- The tap test's SWIPE line still says "turned 2 of 6" (the same on main; not counted, not part of this job). One of
  the four is a long 120-unit swipe on Quests that did not turn the page: worth a look another day.
- The long fight check: not run (nothing a fight reads changed).

## Small notes (nothing to fix now)

- The dock looks up the five names' places once a frame to know whether to redraw. It is a handful of reads and it
  redraws nothing at rest; if the bar ever shows up in a phone frame-time measurement, this is the place to make lazier.
- On a save with no fights at all the bar already shows all five tabs with their names (it did before, without names).

## Open questions for Rudy (his three stand; my view)

1. Capitals in Inter for the quiet names: I would keep them. They line up with the lit name and read as one row.
2. Strength 86%: fine on the PC. Judge it on the phone; `NavDock.NAME_K` is the one number to turn.
3. Home's daily gift box swallowing a bar tap in its first instant: real but rare (once a day, a 1.5-second window).
   Worth a small fix in hub.gd when the first-walk build there is done; not part of this job.

## Smoke

SMOKE OK (0 failures) on review-q_bar, with "q_bar: checked (0 failures)" and "rv_q_bar: checked (0 failures)"; 0 script errors in the log.
