# Buildings, drone and lab late in the game (2026-12-02)

The question: a player who spends his coins on buildings, the drone and the lab must do about as
well as one who spends them on the weapon (within about 10 points of win rate), never clearly
better, and the early game must not change.

## The short answer (corrected after a check, round 2 below)

- **Buildings: better at stages 20 and 35, unproven at 50.** With the same coins and the same
  number of fights before and after (16 a stage), base-first now wins 15 of 48, the same as
  weapon-first (15 of 48). Before it won 8 of 48. All of its gain is at stages 20 and 35.
- **Base-first still loses stage 50 every time** (0 of 16 before and after). That player never
  saves for the Epic ascend, so his weapon stops at Lv.18 while weapon-first's has Lv.24.
- **A player who levels his drone together with his weapon** (a new test build) went from 8 to
  15 of 48, level with weapon-first.
- **"Toys" (drone, lab, Star Chart first): NOT fixed.** 7 of 48 before, 4 of 48 after. He puts a
  fifth of his coins into the Star Chart (not mine to change), and his hero and weapon fall behind.
- **The expected (balanced) kit is not made easier:** 26 of 48 before, 22 of 48 after; stage 50
  13 of 16 before, 12 of 16 after. The big stage 50 jump in round 1 (3 of 8 to 14 of 16) was
  noise plus a game that changed on main, not these changes.
- Gaps under about 6 fights in 48 are noise: weapon-first moved from 21 to 15 with nothing that
  touches it (it keeps the drone at Lv.1 and the lab empty).
- The early game is unchanged: building levels 1 to 4, drone levels 1 to 6, drone stars 1 to 2,
  lab levels 1 to 2 and the drone's shot up to weapon Lv.5 give exactly what they gave before.

## What changed

1. **Late building levels give more** (base.gd, `LATE_K` 0.15). A building's level costs grow
   steeply (the 9th to 10th level costs 21,430 coins), but the bonus grew by the same amount each
   level, so late levels were poor buys. Now every level past the 4th adds a little more than the
   one before. At Lv.10, compared with before:
   - Shield Generator +123% (was +80%), Armory +46% (was +30%),
     Med Bay +77% (was +50%; its healing still stops at 20%), Hull Plating +123% (was +80%),
     Hangar +154%, Reactor's ability +62% (was +40%).
   - The Refinery (coins), the Repair Bay and the Radar stay as they were (round 2).
   - The building prices were not touched (`LEVEL_CUBE` 20 is the economy's pace dial).
2. **The drone's shot follows the hero's weapon** (drone_data.gd `shot_base`). It used to use the
   old pistol's 0.8 at every stage, so it fell behind as the hero grew. Now it grows with the
   weapon level like the weapon's own attack line, counted from weapon Lv.5: Lv.10 x1.23,
   Lv.20 x1.69, Lv.30 x2.15.
3. **Late drone levels and stars weigh more.** From Lv.7 each level adds 0.3 more (Lv.10 x4.45,
   was x3.25; Lv.20 x9.95, was x5.75). From the 3rd star each star adds 25% more on top of the
   usual 8%, up to the 5th star (5 stars x2.07, was x1.32; the red stars 6-10 add only the usual
   8%, round 2). The drone page shows the new numbers by itself.
4. **The lab's late levels weigh more** (research.gd `LEVEL_W`). Levels 3, 4 and 5 cost 4,000,
   9,000 and 20,000 coins and take 4, 12 and 24 hours, but gave the same as level 1. Now they
   count 2, 3 and 4 times. A project at Lv.5: shield, hull, health and ability +33% (were +15%),
   damage +22% (was +10%), crit +11% (was +5%), drone +55% (was +25%). Salvage Crews (coins)
   stays at +15%. The lab page shows the new numbers (picture: captures_review/buildings2_lab.png).

## The numbers, round 2 (the one to trust)

A check of round 1 found three problems: its before and after had different numbers of fights
(8 and 16 a stage), base-first's whole gain came from one noisy stage, and nobody had tried a
drone that is actually levelled. So round 2 runs everything again with the same 16 fights a stage
on both sides. "Before" is today's game with the new dials switched off (`SIM_BLD_K=0
SIM_DRONE_FROM=99 SIM_DRONE_LATE=0 SIM_DRONE_STAR=0 SIM_LAB_W=1,1,1,1,1`); the round 2 fixes
below are in both. Hand pilot, expected kit's coins spent each way. Fights won:

| Build | Before 20 / 35 / 50 | Before total | After 20 / 35 / 50 | After total |
|---|---|---|---|---|
| Weapon-first | 4 / 9 / 8 | 21/48 (44%) | 4 / 7 / 4 | 15/48 (31%) |
| Base-first | 2 / 6 / 0 | 8/48 (17%) | 6 / 9 / 0 | 15/48 (31%) |
| Drone with weapon (new) | 0 / 7 / 1 | 8/48 (17%) | 1 / 5 / 9 | 15/48 (31%) |
| Toys | 1 / 6 / 0 | 7/48 (15%) | 0 / 3 / 1 | 4/48 (8%) |
| Balanced (the expected kit) | 4 / 9 / 13 | 26/48 (54%) | 2 / 8 / 12 | 22/48 (46%) |

- Weapon-first dropped 6 with nothing that touches it: that is the size of the noise.
- Base-first and drone-with-weapon now sit level with weapon-first. Neither is clearly better.
- Base-first gains only at stages 20 and 35; stage 50 is 0 of 16 on both sides. Unproven late.
- Toys are not fixed (and may be slightly worse, within noise).
- The balanced kit did not get easier: stages 45-60 are not moved by these changes.
- The drone's share of all damage: drone-with-weapon 2.2% -> 5.9%, toys 4.2% -> 7.8%.

**An endgame drone** (stage 60, expected kit, drone forced to Lv.20 with 10 stars, `SIM_DRONE_LV`,
`SIM_DRONE_STARS`): 15 of 16 won against 12 of 16 with a Lv.1 drone. The drone did 7.6% of all
damage on average, 19.8% at most. It helps; it does not take over.

## Round 2 fixes (after the check)

1. **Drone red stars**: the extra 25% a star now stops at the 5th (gold) star. A drone with 10
   stars is x2.67 (round 1 had x3.92, the old game x1.92).
2. **Repair Bay and Radar stay straight lines**, like the Refinery. Round 1 made the Repair Bay
   mend 23% a wave (46% under half hull) with no cap. Back to 15% at Lv.10, and the fight now caps
   all repair at 20% a wave before the below-half perk (`REPAIR_CAP`, like the Med Bay's 0.2).
3. **The ability wait has a floor for buildings and lab**: the Reactor, base themes and lab
   together cut it at most in half (`ABILITY_FLOOR` 0.5). Hero steps, cards and modes are
   outside that floor (known problem 14 is only partly closed).

## Round 1 numbers (kept for the record; different fight counts, read with care)

| Build | Before (8 a stage) 20 / 35 / 50 | Before total | After (16 a stage) 20 / 35 / 50 | After total |
|---|---|---|---|---|
| Weapon-first | 2 / 4 / 2 | 8/24 (33%) | 4 / 6 / 7 | 17/48 (35%) |
| Base-first | 1 / 3 / 0 | 4/24 (17%) | 9 / 9 / 0 | 18/48 (38%) |
| Toys | 0 / 2 / 1 | 3/24 (13%) | 1 / 2 / 0 | 3/48 (6%) |
| Balanced (the expected kit) | 2 / 2 / 3 | 7/24 (29%) | 2 / 8 / 14 | 24/48 (50%) |

What the builds hold at stage 50: weapon-first hero 30 Epic, weapon 24, buildings 7-6-6-6;
base-first hero 30 Rare, weapon 18, buildings 10-9-9-9; toys hero 30 Rare, weapon 15, buildings
6-6-6-5, drone Lv.10, 27 lab levels, 15 chart stars.

The whole game is harder than on 1 December (every build wins less than in
REVIEW-difficulty-final), so compare the builds with each other, not with that file.

## What I did not check

- A real phone, a real hand. Only the test player.
- Stages other than 20, 35, 50 (and 60 for the endgame drone); AUTO; Horde, Boss Rush,
  Expedition, trials.
- Any other hero than Rook, any other drone body or pod than the Scout with the Twin Blaster.
- An endgame drone in Boss Rush or against a lone boss, where its share may be higher.

## For Rudy to decide

0. **Stages 45-60:** you asked for the late difficulty to stay as it is until your test run.
   Round 2 shows these changes do NOT ease the expected kit (stage 50: 13 of 16 before, 12 of 16
   after); they only let base- and drone-spending players catch up at stages 20-35. Still: say
   if you would rather hold these until your run.
1. Toys still lose. Make the Star Chart stronger late (another builder's file), or accept that
   the hero and his weapon come first?
2. Base-first loses stage 50 because the hero was never ascended. Fine as "neglect the hero and
   you hit a wall"?
3. Should building prices also come down late (`LEVEL_CUBE`)? I left them: it moves the 7-week pace.

## Dials to try (tools/balance_sim.gd)

`SIM_BLD_K` (0 = the old straight line), `SIM_BLD_CUBE` (building price curve), `SIM_DRONE_FROM`
(99 = the old 0.8 shot), `SIM_DRONE_LATE`, `SIM_DRONE_STAR`, `SIM_LAB_W` ("1,1,1,1,1" = old),
`SIM_DRONE_LV` + `SIM_DRONE_STARS` (force the drone), `SIM_BUILD=drone` (drone with weapon).
`tools/dev/bld_sweep.sh OUTDIR TAG weapon base toys balanced drone` runs the sweep.
