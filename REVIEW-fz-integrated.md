# The freeze, all together (4 Dec 2026)

The seven freeze items of LONGEVITY-MAP.md were built side by side, each on its own branch. This note is about
putting them into ONE build and checking that they work together. Not pushed, not on a phone yet.

## What is in (one line each; each item has its own REVIEW-fz-<item>.md with the detail)

1. **Measure** (REVIEW-fz-measure.md, MEASURE-2026-12-04.md): numbers only, nothing in the game changed.
2. **Fewer daily chores** (REVIEW-fz-chores.md): 8 daily stops instead of about 11. The Daily Pack and the Spin moved to
   Supplies > Today (one red dot). Patrol fills with 2 collects instead of 3 (the best day pays the same). A new
   **Week** tab in Quests with six goals and a prize ladder.
3. **Keep the promises** (REVIEW-fz-promises.md): a round **"Any chip" slot** on every weapon from Lv.10; the third star
   is now "Lose under 10% health"; Lv.95 gives a Veteran edge; spare shards at red 5 turn into beacons.
4. **Horde and Boss Rush grow with you** (REVIEW-fz-modes.md): one strength for everyone, a start wave that fits your kit,
   prizes that never end (Horde pays a beacon every 10 waves and a Hero Core every 20 from wave 40), records start fresh.
5. **Heat** (REVIEW-fz-heat.md): after stage 60, every planet can be replayed at Heat 1-10 (more bugs, tougher bugs,
   twists, more pay, a first-clear prize, badges at 5 and 10).
6. **Every hero worth playing** (REVIEW-fz-rotation.md): each signature has its own power; heroes more than 10 levels
   behind your best level up at half the coins ("Catch-up"); the weekly **Spotlight** hero gets 2x quests and shards.
7. **Core tap** (REVIEW-fz-core.md): the round ability button is gone; one tap on the core fires the hero's move and the
   base layer, each on its own timer, shown as two rings round the core.

## Where two items touched the same thing, and how they now work together

- **Weapon line on the Heroes page** (promises + catch-up): both changed the same two lines. Kept both: it counts the
  new round slot ("Chip slots 2 / 4" at Lv.10) and charges the Catch-up price.
- **Signatures + core tap**: Rook's free Volley and Blaze's free Roar run on their own timers and never press the core.
  When you tap the core while Rook's free Volley runs, his own Volley takes over as before. Nothing clashes.
- **Heat + Horde** (both change how many and how tough the bugs are): Heat is only read on a plain Campaign stage; Horde,
  Boss Rush, Expeditions, Trials and bounties never see it. Horde's own one-strength scale is untouched by Heat.
- **Spotlight shards + spare shards** (rotation + promises): the Spotlight's extra shards are ordinary shards, so at red 5
  they simply count toward the spare-shard beacons.
- **Home's goal line** (modes + Heat): the modes item left a note "Heat slots in here once it lands". It has landed, so
  I added it: once the Campaign is beaten, **one day in three** Home's line says "Heat 1 is open: Hive World" (the first
  planet with a Heat step still to clear). A tap selects that planet's boss stage, and PLAY fights at the planet's Heat.
  An Expedition under way still comes first, and the other days keep the Expedition, Boss Rush and Horde lines.
  (goals.gd, HEAT_GOAL_EVERY = 3.)
- The quick-check lists of all seven items were kept, one after another, plus one new block of my own.

## Checked

- **SMOKE OK** (0 failures) with every item's checks and 7 new ones for the joins above.
- **Long check: MODES OK, 78 of 78** (every way into a fight played to its end). It ran on the merged build before the
  small Home goal-line addition; that addition is menu-only and smoke passed after it.
- **Balance, nothing exploded.** Same test player, same kit, 6 fights a stage, the build before the freeze against this one:

| Stage | Before: by hand | After: by hand | Before: AUTO | After: AUTO |
|---|---|---|---|---|
| 7 | 6/6 | 5/6 | 2/6 | 6/6 |
| 8 | 4/6 | 3/6 | 1/6 | 3/6 |
| 9 | 4/6 | 3/6 | 2/6 | 2/6 |
| 10 (boss) | 0/6 | 1/6 | 0/6 | 1/6 |
| 11 | 3/6 | 3/6 | 1/6 | 1/6 |
| 12 | 5/6 | 4/6 | 3/6 | 1/6 |
| **All** | **22/36** | **19/36** | **9/36** | **14/36** |

  Six fights a stage swing a lot, so these are "about the same". AUTO came out a little better than before (one core tap
  now fires whatever is ready), but it is still below a person overall (14 against 19), so "AUTO never safer" holds.
  Stages 1-6 won every time by hand (2 fights each). The stage-10 boss is still the coin flip MEASURE found.
- **Stage 55 with a stage-60 kit** (the sim's kit: hero Lv.30, 3 stars, weapon Lv.16): before 0 of 4, after 0 of 7. In
  both the base falls in wave 3-4 of 13 (before 3.3, after 3.7-4.0 on average). That is the known stage 45-60 wall
  (KNOWN OPEN 1, the big balance pass), unchanged by the freeze.
- **Pictures** (scratchpad fz_caps/integrated, PC captures 480 x 960), all looked at:
  - core_rings_fight.png: the core in a fight with both timers full: the bright gold glow, no ability button bottom left;
    the stage card already says "Lose under 10% health".
  - core_tap_fight.png: one tap: the hero bursts, the core's rings drop to empty and start again.
  - heat_map.png: the Campaign map of a stage-60 player: the orange "HEAT 10" plate on a planet banner, its badges.
  - heat_sheet.png: the Heat sheet at 6 (More enemies, Like stage 46, Pay x1.6, the two twists, one gold PLAY button).
  - weapon_chip_slot.png: the Ion Pistol at Lv.10: three hex slots, a thin line, the round "Any chip" slot.
  - quests_week.png: Quests > Daily > Week: 0/6, the prize ladder at 2, 4 and 6, the goals in tiles.
  - horde_milestone.png: the Horde sheet: FRESH START (old best wave 48), prizes at 40-65 with beacons and Hero Cores,
    Start wave 11.
  - heroes_spot_catchup.png: the Heroes page: the mint "Catch-up" chip on LEVEL UP (140 coins), the pink "Spotlight"
    chip under Mirage in the roster.

## What to try on the phone

1. Tap the core in a fight: hero move and base layer together; then a drag that starts on the core (it must not fire).
2. A weapon at Lv.10: put a bought chip in the round slot.
3. Quests > Daily > Week; Store > Supplies (the pack and the spin are there now); Patrol with two collects.
4. A second hero far behind your best: the Catch-up price. The Spotlight hero: double quest progress, shards on a win.
5. Horde and Boss Rush from a late save: the start wave, FRESH START, the new prizes.
6. Heat needs stage 60 beaten (or dev mode): the plate on the map, the sheet, a Heat fight, its end card.

## Not checked

- Nothing on a phone, nothing by ear, nobody has played the merged build by hand.
- The balance runs are small (6 fights a stage); the big balance pass still has to measure the new signature powers,
  the core's theme tastes, Heat steps against the Expedition's pay, and the Week prizes in the economy model.
- The new Home Heat line was checked in the quick check, not seen in a picture (it needs a stage-60 save on the right day).
- One hint bubble ("His element", "This week") covers part of a page on a first visit; that is the normal first-visit
  tutorial, not new.

## Art Luna needs (collected from the seven items)

- `icons/heat_badge_5.png` and `icons/heat_badge_10.png`: the Heat 5 and Heat 10 badges (today the silver and gold
  trophy rings stand in). Optional: a small Heat icon (a flame dial) for the map plate, which is text only today.
- The **Veteran look**: `art_src/poses/<id>_basic_veteran_pose.png` for all 12 heroes (rook, sparks, frost, hollow, nyx,
  ember, orbit, gizmo, tundra, inkwell, mirage, blaze); optional small portraits. The quest row says "Coming soon" until then.
- Nothing else: core tap, chores, modes and the signatures use pictures the game already has.

## Questions for you

The seven item notes each end with their own questions (third star at 10% or 25%, Heat cleared on the boss stage or any
stage, gold for "base ready", the 12 signature powers, old Horde bests). One more from joining them:
- Home's line names an open Heat step one day in three once the Campaign is beaten. More often, less often, or never?
