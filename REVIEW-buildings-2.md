# Buildings, drone and lab late in the game (2026-12-02)

The question: a player who spends his coins on buildings, the drone and the lab must do about as
well as one who spends them on the weapon (within about 10 points of win rate), never clearly
better, and the early game must not change.

## The short answer

- **Buildings: fixed overall.** With the same coins, base-first now wins as often as
  weapon-first (38% against 35%). Before it won half as often.
- **Base-first still loses stage 50 every time.** Not because of the buildings: that player never
  saves for the Epic ascend, so his weapon stops at Lv.18 while weapon-first's has Lv.24.
- **"Toys" (drone, lab, Star Chart first): not fixed.** The drone and the lab are stronger late,
  but this player still wins about one fight in sixteen. He also puts a fifth of his coins into
  the Star Chart (not mine to change), and his hero and weapon fall behind.
- The early game is unchanged: building levels 1 to 4, drone levels 1 to 6, drone stars 1 to 2,
  lab levels 1 to 2 and the drone's shot up to weapon Lv.5 give exactly what they gave before.

## What changed

1. **Late building levels give more** (base.gd, `LATE_K` 0.15). A building's level costs grow
   steeply (the 9th to 10th level costs 21,430 coins), but the bonus grew by the same amount each
   level, so late levels were poor buys. Now every level past the 4th adds a little more than the
   one before. At Lv.10, compared with before:
   - Shield Generator +123% (was +80%), Repair Bay 23% a wave (was 15%), Armory +46% (was +30%),
     Med Bay +77% (was +50%; its healing still stops at 20%), Hull Plating +123% (was +80%),
     Hangar +154%, Reactor's ability +62% (was +40%), Radar +123%.
   - The Refinery (coins) stays as it was, so income does not move.
   - The building prices were not touched (`LEVEL_CUBE` 20 is the economy's pace dial).
2. **The drone's shot follows the hero's weapon** (drone_data.gd `shot_base`). It used to use the
   old pistol's 0.8 at every stage, so it fell behind as the hero grew. Now it grows with the
   weapon level like the weapon's own attack line, counted from weapon Lv.5: Lv.10 x1.23,
   Lv.20 x1.69, Lv.30 x2.15.
3. **Late drone levels and stars weigh more.** From Lv.7 each level adds 0.3 more (Lv.10 x4.45,
   was x3.25; Lv.20 x9.95, was x5.75). From the 3rd star each star adds 25% more on top of the
   usual 8% (5 stars x2.07, was x1.32). The drone page shows the new numbers by itself.
4. **The lab's late levels weigh more** (research.gd `LEVEL_W`). Levels 3, 4 and 5 cost 4,000,
   9,000 and 20,000 coins and take 4, 12 and 24 hours, but gave the same as level 1. Now they
   count 2, 3 and 4 times. A project at Lv.5: shield, hull, health and ability +33% (were +15%),
   damage +22% (was +10%), crit +11% (was +5%), drone +55% (was +25%). Salvage Crews (coins)
   stays at +15%. The lab page shows the new numbers (picture: captures_review/buildings2_lab.png).

## The numbers

The test player plays by hand (`SIM_PILOT=human`), with the expected kit's coins spent four ways
(`SIM_KIT=expect SIM_BUILD=...`). Fights won:

| Build | Before (8 a stage) 20 / 35 / 50 | Before total | After (16 a stage) 20 / 35 / 50 | After total |
|---|---|---|---|---|
| Weapon-first | 2 / 4 / 2 | 8/24 (33%) | 4 / 6 / 7 | 17/48 (35%) |
| Base-first | 1 / 3 / 0 | 4/24 (17%) | 9 / 9 / 0 | 18/48 (38%) |
| Toys | 0 / 2 / 1 | 3/24 (13%) | 1 / 2 / 0 | 3/48 (6%) |
| Balanced (the expected kit) | 2 / 2 / 3 | 7/24 (29%) | 2 / 8 / 14 | 24/48 (50%) |

Two in-between rounds (8 fights a stage) gave weapon-first 10 and 8 of 24, base-first 8 and 12,
toys 3 and 1, balanced 13 and 8. Toys with stronger lab and drone dials (the ones now in the game)
won 9 of 48 over two rounds against 3 of 48 in the final round: that is how noisy one cell is.

What the builds hold at stage 50: weapon-first hero 30 Epic, weapon 24, buildings 7-6-6-6;
base-first hero 30 Rare, weapon 18, buildings 10-9-9-9; toys hero 30 Rare, weapon 15, buildings
6-6-6-5, drone Lv.10, 27 lab levels, 15 chart stars. The drone's share of all damage for toys rose
from about 5.5% to 8.4%.

Base-first's stage 20 jump (1 of 8 to 9 of 16) cannot come from these changes (its buildings there
are Lv.4-5, almost unchanged): it is noise. Read gaps under about 3 fights in 16 as noise.

The whole game is harder than on 1 December (every build wins less than in
REVIEW-difficulty-final), so compare the builds with each other, not with that file.

## What I did not check

- A real phone, a real hand. Only the test player.
- Stages other than 20, 35 and 50; AUTO; Horde, Boss Rush, Expedition, trials.
- Any other hero than Rook, any other drone body or pod than the Scout with the Twin Blaster.
- Whether the stronger late buildings and lab make stages 45 to 60 too easy for a player who has
  everything: the known problem there is the opposite (too hard), so I let it lean easier.
- The Reactor's bigger ability cut makes known problem 14 (no floor on the ability wait) a little
  worse.
- A player who levels his drone AND his weapon gets the most from the drone change; the sim's
  weapon-first and balanced kits keep the drone at Lv.1, so that player was not measured.

## Questions for Rudy

1. Toys still lose. Make the Star Chart stronger late (another builder's file), or accept that
   the hero and his weapon come first?
2. Base-first loses stage 50 because the hero was never ascended. Fine as "neglect the hero and
   you hit a wall"?
3. Should building prices also come down late (`LEVEL_CUBE`)? I left them: it moves the 7-week pace.

## Dials to try (tools/balance_sim.gd)

`SIM_BLD_K` (0 = the old straight line), `SIM_BLD_CUBE` (building price curve), `SIM_DRONE_FROM`
(99 = the old 0.8 shot), `SIM_DRONE_LATE`, `SIM_DRONE_STAR`, `SIM_LAB_W` ("1,1,1,1,1" = old).
`tools/dev/bld_sweep.sh OUTDIR TAG weapon base toys balanced` runs the sweep.
