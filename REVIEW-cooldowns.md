# Cooldowns from levelling (2026-12-02)

Rudy: "cooldown level ups and power ups could come from levelling up weapon, hero, buildings, drone
and stuff like that. I wouldn't want it as a card." Built: small cuts to the two waits in a fight
(the hero's ability button and the Core Pulse), earned only by levelling things in the menus.
No card, nothing new on the fight screen.

## What each thing gives

| What you level | What it cuts | How much | Where you see it |
|---|---|---|---|
| The hero | Ability wait | -2% at every 10th level (Lv.10, 20 ... 100; -20% at Lv.100) | Hero level sheet, under the ability line: "Ability wait -2% · -4% at Lv.20"; the "every N s" there now counts it |
| His weapon | Ability wait | -5% once, at weapon Lv.15 ("Fast recharge") | Weapon page, a new row on the ladder between Lv.10 and Lv.20 |
| The Reactor (base building) | Core Pulse wait | -2% a building level (-20% at Lv.10). It still speeds the ability as before (+4% a level) | Reactor sheet: a second chip "Pulse wait -2%" with the next level's number |
| The drone | Core Pulse wait | -0.5% a drone level (-10% at Lv.20), once the drone is unlocked | Drone tab, a chip under ATK: "Pulse wait -3% → -3.5%" |

The total is on the hero's **Stats** sheet in a new **Cooldowns** block: "Ability wait 39 s (-2%)",
"Pulse wait 68 s (-3%)" (the pulse line only once the pulse is open). It counts the whole menu kit:
the hero, the weapon, the Reactor, the themes, the Research Lab, the Star Chart and the drone.

## The cap

The whole menu kit can never take the ability wait below **60%** of the hero's own wait for his
rarity step, nor the Core Pulse below **60%** of its 70 s. (Heroes.CD_FLOOR.) Cards, Expedition boosts
and twists come after the cap and can still go further, as before.

Note: before this, nothing held the kit back. A maxed Reactor + a full Lab line + Star Chart + a theme
could already take the ability to about 45% of its base. With the cap such a kit now stops at 60%:
a small nerf at the very top end only. The 60% is easy to change in one place (heroes.gd CD_FLOOR).

## Measured (balance_sim, SIM_KIT=expect, human pilot, 6 runs a stage)

The "expect" kits: stage 15 = hero Lv.20, weapon Lv.9; stage 30 = hero Lv.30, weapon Lv.13;
stage 45 = hero Lv.40, weapon Lv.19. None of them has a Reactor. So the cuts these kits get are
-4%, -6% and -13% on the ability wait, and a tiny pulse cut from the drone.

| Stage | Before (wins) | After (wins) | Bosses beaten before → after |
|---|---|---|---|
| 15 | 3 of 6 | 4 of 6 | 3 → 4 |
| 30 | 1 of 6 | 2 of 6 | 1 → 2 |
| 45 | 3 of 6 | 3 of 6 | 3 → 3 |

"Before" is the same branch with the new numbers set to zero (same sim, same kits). With 6 runs a
stage one win either way is inside the noise: the honest reading is "a small help, no balance change".
That is what was asked for (modest). Stage 30 stays the hard one for this kit.

## Files
heroes.gd (the numbers, the cap, the Stats total: CD_*, cd_cut_hero, cd_cut_weapon, cd_line, cd_total),
base.gd (PULSE_PER, pulse_cut), drone_data.gd (PULSE_PER, pulse_cut), battle.gd (_bld_apply: the
Reactor's pulse cut; _cd_levelling: the drone's cut and the cap), gear.gd (Stats, hero level sheet,
weapon ladder), base_tab.gd (Reactor chip), drone_tab.gd (drone chip), tools/dev/smoke.gd (_check_cooldowns).

## Not checked
- On a phone, and by hand in a real fight (only the sim and headless pictures).
- modes_check (the long check) was not run.
- The sim kits have no Reactor, so the Reactor's pulse cut was not measured in a fight.
- The hero list on the Ability page ("ready every N s") still shows the plain wait for his step,
  not his level cut.
- Starfall's Nova Burst still waits longer on top of the cap (its own x factor in battle.gd);
  the Stats total does not show that.

## Small taste questions for Rudy
- Are -2% every 10 hero levels and -5% at weapon Lv.15 enough to feel, or too small to notice?
- Should the cap be 60% (as now) or lower so a maxed player feels every level?
