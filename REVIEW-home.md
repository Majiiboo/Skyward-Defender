# REVIEW: Home, the 8 Dec approvals (DESIGN-DECISIONS.md section 0, "A8" rows 3, 5, 6, 9)

This builds only what Rudy approved on 8 Dec for Home. The new Home layout (the mission card, the two operations
cards, the big planet) is NOT approved yet, so nothing was moved around beyond what the four rows ask. No number,
price or reward changed. Old saves work: the two new settings are off / today's look when the save has no key.

## What changed, in plain words

**1. The gold button says FIGHT (row 6).** It said PLAY. It is the same button in the same place: the Fuel cost
badge, Standard / Elite and the stage arrows are where they were and work as before. No hint or tutorial line named
the button "PLAY", so none had to change (checked: hints, goals, the commander, the unlock moments).

**2. The Home shortcuts are exactly Recruit Beacon, Gifts and the Research Lab (row 5).**
- Each has a FIXED place. The right column is now: Pods, then a Patrol place, a Gifts place and a Lab place. A place
  whose button is not open yet stays empty, so nothing under it moves up when something opens. The Recruit Beacon
  keeps its place bottom left, beside FIGHT.
- Each appears at its stage on the first-hour ladder, as before: Gifts after stage 2, Recruit after 11, the Lab after
  16 (Unlocks, unchanged).
- **Gifts stays once it is open.** Before, it came and went with the gift (it vanished when nothing was waiting). Now it
  is always in its place, with its red dot when the Store holds a gift. That is what "a fixed position once unlocked"
  asks for. Tell me if you would rather it hide again when nothing waits (one line in `hub.gd rail_claim`).
- Pods and Patrol are not shortcuts: the Home session calls them the two "operations" (its zone 04). They stay as they
  are until the new layout is approved.

**What left Home, and where it is now (nothing is lost):**

| Button that left Home | Where it is now |
|---|---|
| Season Pass | Store > Supplies > This month (its big banner was already there). Its unlock moment on Home still opens its page. Its red dot (rewards to claim) now lights the **Store** tab of the bottom bar. |
| Starter Pack | Store > Crystals (it was not shown on Home anyway: real money is not on sale yet). |
| Daily, Event, Promo, Ranks | Were already hidden on Home (Daily: the Quests tab says it; Ranks: Modes). No change. |

**3. Touch targets of at least 50 (row 4, the accessibility rule; the task asked 50 for Home).** Every Home control is
now at least 50 x 50 game units to the finger: the profile, Fuel / coins / crystals, the menu, the element chip, Map,
Enemies, Standard / Elite, the two arrows and the goal line (they were 44). They are DRAWN the same size as before;
only the area your finger can hit grew. The quick check measures every visible Home button on five saves.

**4. A calmer Home (row 3 + the calm battle of the Home session).**
- **FIGHT stands still.** The gold ring no longer turns and the disc no longer breathes. It still squashes when you
  press it and spins up with its shock ring when the fight starts (that is an answer to your tap, not decoration).
- **The far battle behind Home is calmer than a fight.** It never had damage numbers or screen shake. Now a hit throws
  no sparks, and a bug that is finished (or reaches the shield) fades out where it is, a little smaller, instead of a
  ring and seven sparks. A heavy weapon's kick is a normal one. The hero still flies, aims and shoots at this stage's
  bugs; shooting stars, the far ship and the boss on boss stages are unchanged.
- **The pod stands still** with no breathing light at rest (only its opening moves it). The Patrol drone keeps its
  hover, but only while idle motion may run.

**5. NEW: Settings > General > "Reduce motion"** (a comfort setting, off by default, separate from Battery saver).
With Reduce motion OR Battery saver on, the Home battle stops: you see a still picture of the world, the hero and the
bugs (not an empty hole). Reduce motion also works like Android's "Remove animations" everywhere: page slides become
cuts and fades, nothing bobs or pulses by itself (the open bottom-bar icon, the drone, idle loops), while taps still
answer at once. In the fight it does what "Remove animations" already did (no tumbling darts, a steady hero aura).
Save key: `reduce_motion` (true / false).

**6. A TEMPORARY test switch: Settings > General > "Enemy preview: Strip / Portraits" (row 9).** So you can try both on
your phone before anything is decided.
- **Portraits** (the default) = today: "Enemies" and up to five round portraits.
- **Strip** = a slimmer, lower row of up to six small bare enemy pictures (no word, no round frames; a boss has a short
  gold line under him; an enemy not met yet is a dark shape). It sits in the same place.
- Either one opens the same "Enemies" sheet when tapped, and both are 50 tall to the finger.
- Save key: `enemy_preview` ("portraits" / "strip"). This switch is meant to go away once you have chosen.

## Before / after

| | Before (dev481) | After |
|---|---|---|
| Gold button word | PLAY | FIGHT |
| FIGHT at rest | ring turning, disc breathing (redrawn every frame) | still; moves only on a press and on launch |
| Right column | Pods, Patrol, Season, Lab, (Gifts only while a gift waits) | Pods, then fixed places: Patrol, Gifts, Lab |
| Shortcuts on Home | Recruit, Season, Lab, Gifts (coming and going) | exactly Recruit, Gifts, Lab |
| Season Pass | Home button with its own dot | Store > Supplies > This month; its dot on the Store tab |
| Smallest Home touch target | 44 | 50 |
| Far battle, a kill | ring + 7 sparks; 3 sparks a hit | the bug fades out; no sparks |
| Reduce motion | Android's own setting only | also a game setting (Settings > General) |
| Enemy preview | portraits | portraits, or the strip (test switch) |

Pictures (not in git): `captures_review/home/`, 480 x 800, 960 and 1100. `f1_*` a fresh stage-1 save (800 and 1100), `s12_*` stage 12,
`s20_*` stage 20 (a boss stage), `s25_*` stage 24 (all three shortcuts open), `r12_*` stage 12 with Reduce motion on,
`x12_*` / `x20_*` the Strip on stages 12 and 20 (800 and 1100). The bottom-bar tabs were already 56.

## Checks
- Quick check: SMOKE OK. A new block "HOME A8" in `tools/dev/smoke.gd` checks: FIGHT on Home and no PLAY word left;
  the column's fixed places by stage (1, 3, 12, 17, 21) and that no place moves; Gifts / Recruit / Lab appear at their
  stages; no Season, Starter, Daily, Event, Promo or Ranks button on Home; every visible Home button at least 50 x 50;
  FIGHT does not move at rest but answers a press; Season rewards light the Store tab and its banner is in the Store;
  the far battle's kill fades with no ring or sparks; Reduce motion stops idle loops, the drone and the Home battle,
  and an old save has it off; the Strip shows, opens the Enemies sheet, and Portraits is the default; Settings shows
  both new rows. Two old checks were updated: "Gifts hides when nothing waits" is now "Gifts stays, with no dot".
- Long check: MODES OK, 78 of 78 (modes_check.gd, after the last change). Device pass: 480 x 800, 960 and 1100 read;
  nothing under the bottom bar, no cut text, no overlap (the Map chip ends about 20 px left of the Pods button).

## NOT checked / left for later
- **No real phone.** Touch sizes are game units, not measured in Android dp on a device (row 4 asks for that).
- Nothing was heard (no sound changed).
- Rudy has not seen the calm battle or the Strip yet: both are for his eyes on the phone.
- The Home layout itself (mission card, operations cards, planet size) is not approved, so it was not touched.
- Some colours in `hub.gd` are still the old palette (CYAN 0.18,0.9,1.0; PURPLE; GOLD 1.0,0.8,0.3; MUTED; GLASS_*;
  the Elite tint and segment colours). The token pass (row 1) did not touch hub.gd, and this pass did not either.
- The open bottom-bar icon still floats slowly in normal motion (it was approved with the bottom bar in dev480); under
  Reduce motion and Battery saver it stands still. Question for Rudy: should it stand still always ("the interface
  stays still")?
- The Map chip's gold dot, the Gifts red dot and the Patrol drone's hover are the only things on Home that can draw
  the eye by themselves; none of them pulses.
