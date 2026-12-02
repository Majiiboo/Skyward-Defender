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

Only the NEW levelling cuts are capped: at most **30%** off each wait from them (Heroes.CD_NEW_CAP).
In practice they top out lower: hero + weapon -25% on the ability, Reactor + drone -28% on the pulse.
What the older sources give (the Reactor's ability line, the Lab, the Star Chart, themes) is never
taken back, and every new cut always counts on top of them.

(Changed after review: the first version held the WHOLE kit to 60% of the base wait. A late player
with a Reactor and the Lab already sat at that floor, so the new hero and weapon cuts did nothing in
the fight while the pages promised them, and part of what he had bought in the Lab and Star Chart was
wiped out. That floor is gone.)

Also fixed after review: the hero level sheet's "every N s" now shows the same total as the Stats
sheet (the selected hero with his whole kit; a hero not owned yet shows his step's wait with his
level cut only). The Reactor's and the drone's "Pulse wait" chips show only once the Core Pulse is
open, like the Stats line.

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
heroes.gd (the numbers, the cap on the new cuts, the Stats total: CD_*, cd_cut_hero, cd_cut_weapon, cd_line, cd_total),
base.gd (PULSE_PER, pulse_cut), drone_data.gd (PULSE_PER, pulse_cut), battle.gd (_bld_apply: the
Reactor's pulse cut; _cd_levelling: the drone's cut), gear.gd (Stats, hero level sheet,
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
- With no floor on the whole kit, a maxed late kit (Reactor, Lab, Star Chart, hero Lv.100) reaches
  about half the base ability wait. Fine, or should there be an overall floor again (lower than 60%)?
- Not re-measured after the floor came out: the sim kits have no Reactor, and their cuts never reached
  the old floor, so the table above is unchanged for them; a Reactor + Lab kit at stages 45-60 was not run.
