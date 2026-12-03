# The twelve heroes against each other (2026-12-02)

The aim (CLAUDE.md "favourite hero viable", BALANCE.md T6): any levelled hero beats every planet; no dud, no
must-have; each keeps his own way of fighting. Measured every hero with his own one weapon and the kit the
economy gives by that stage, by hand, then tuned the ones far from the middle. Files changed: `weapon_steps.gd`,
`heroes.gd` (three passive numbers), `battle.gd` (three fire numbers on bosses: two abilities and Ember's own
card), `tools/dev/smoke.gd` (two checks), `BALANCE.md`.

## In short

- **Before, the roster split in two.** At stage 60 the win rate ran from **18%** (Inkwell) to **100%** (Sparks,
  Tundra), the middle at 46%. Boss times ran from **59 s** (Blaze) to **356 s** (Patch): six times. Early on, the
  starter Rook won only **half** his fights at stages 15 and 30 and Orbit **one in eight** at stage 30, while
  nearly everyone else won them all.
- **After:** at stage 60 every hero wins at least **54%** (the middle 84%); boss times run 68 s to 249 s, and
  ten of the twelve sit between 103 s and 194 s. Rook and Orbit win 75-100% at stages 15-45.
- **Still outside the band** (named, not hidden): at stage 60 Ember, Orbit and Blaze (54-56%) against the
  launchers, Rook, Sparks and Frost (93-100%). Orbit kills bosses fastest (68 s) and Tundra slowest (249 s): that
  is their role (the sniper, the tank), but it is wider than the 20% aim.
- **The rule that drove most of it:** heroes with a crowd trick (bursts, blasts, chills) held the waves and
  were slow on a boss; heroes with a burn on a boss's own health or a single-target weapon were the reverse.
  So the slow ones got a **build-up on one bug** (the Sparks/Nyx machinery, a boss lift that a crowd barely
  feels) and the crowd-weak ones got **crowd-only** help (bursts, side shots, a hotter flame), not plain damage.

## How it was measured

`tools/balance_sim.gd`, `SIM_KIT=expect` (the kit the economy gives by that stage: stage 15 hero Lv.20
Uncommon, weapon Lv.9; stage 30 Lv.30 Rare, weapon 13; stage 45 Lv.40 Epic, weapon 20; stage 60 Lv.50
Legendary, weapon 24; the same base for everyone), `SIM_PILOT=human`, `SIM_HERO=<id>` (his one weapon).
8 fights a stage at 15/30/45, **16 at 60** (24 for the last Ember and Mirage tries). Each run in its own save
folder, 24 at a time.

**Read the numbers with the noise in mind.** Nyx was never changed, and her stage 60 win rate read 43%, 68%,
87% and 75% in four sets of 16. Boss times on 8 fights move by about 30% between sets (Hollow at stage 15 read
111 s, then 69 s, with nothing changed). So a gap under ~20 points in wins, or ~30% in boss time, is not a
finding. Boss time = the median "whole kill" pace of fights that reached the boss and lasted 30 s or more.

Planets of the four stages: 15 Scrap (weak to Electric, resists Void), 30 Magma (Ice / Fire), 45 Plasma
(Dark / Energy), 60 Sentinel (Energy / Dark).

## Before and after, per hero

Wins (% of fights) · boss time (s) · lowest hero health · lowest shield (averages).

| Hero | Stage | Before | After |
|---|---|---|---|
| **Rook** (pistol) | 15 | 50% · 42 · 72% · 12% | 88% · 47 · 67% · 53% |
| | 30 | 62% · 88 · 86% · 23% | 100% · 74 · 86% · 38% |
| | 45 | 75% · 37 · 88% · 30% | 100% · 38 · 90% · 43% |
| | 60 | 87% · 122 · 73% · 32% | 100% · 126 · 65% · 44% |
| **Sparks** (twins) | 15 | 100% · 88 · 52% · 36% | 100% · 90 · 52% · 47% |
| | 30 | 100% · 148 · 67% · 12% | 100% · 146 · 52% · 26% |
| | 45 | 100% · 54 · 86% · 84% | 100% · 52 · 88% · 84% |
| | 60 | 100% · 151 · 55% · 40% | 93% · 161 · 45% · 35% |
| **Orbit** (sniper) | 15 | 62% · 85 · 52% · 0% | 75% · 46 · 69% · 19% |
| | 30 | 12% · 193 · 85% · 4% | 75% · 80 · 73% · 11% |
| | 45 | 87% · 45 · 89% · 23% | 75% · 38 · 90% · 15% |
| | 60 | 31% · 83 · 84% · 6% | 56% · 68 · 80% · 13% |
| **Patch** (launcher) | 15 | 100% · 87 · 60% · 59% | 100% · 84 · 70% · 59% |
| | 30 | 62% · 241 · 55% · 26% | 88% · 154 · 70% · 28% |
| | 45 | 100% · 57 · 78% · 86% | 100% · 59 · 88% · 90% |
| | 60 | 50% · 356 · 19% · 17% | 100% · 194 · 35% · 40% |
| **Frost** (stream) | 15 | 100% · 90 · 60% · 39% | 100% · 49 · 67% · 48% |
| | 30 | 100% · 170 · 65% · 22% | 88% · 128 · 67% · 16% |
| | 45 | 100% · 83 · 82% · 70% | 100% · 62 · 90% · 70% |
| | 60 | 43% · 297 · 53% · 3% | 93% · 148 · 52% · 24% |
| **Tundra** (launcher) | 15 | 100% · 88 · 76% · 42% | 88% · 84 · 74% · 41% |
| | 30 | 75% · 189 · 77% · 16% | 75% · 178 · 77% · 20% |
| | 45 | 100% · 74 · 92% · 66% | 100% · 57 · 92% · 79% |
| | 60 | 100% · 168 · 76% · 35% | 93% · 249 · 77% · 26% |
| **Hollow** (launcher) | 15 | 100% · 110 · 89% · 54% | 100% · 70 · 92% · 56% |
| | 30 | 75% · 213 · 87% · 11% | 75% · 163 · 86% · 21% |
| | 45 | 100% · 60 · 92% · 89% | 100% · 49 · 92% · 84% |
| | 60 | 81% · 256 · 93% · 33% | 100% · 182 · 93% · 50% |
| **Inkwell** (stream) | 15 | 100% · 50 · 68% · 24% | 100% · 72 · 74% · 26% |
| | 30 | 75% · 156 · 57% · 8% | 100% · 100 · 82% · 29% |
| | 45 | 100% · 71 · 84% · 41% | 100% · 61 · 86% · 63% |
| | 60 | 18% · 277 · 83% · 4% | 75% · 140 · 67% · 24% |
| **Nyx** (blades), not changed | 15 | 100% · 49 · 70% · 25% | 88% · 47 · 66% · 40% |
| | 30 | 87% · 67 · 81% · 44% | 62% · 63 · 87% · 27% |
| | 45 | 100% · 32 · 93% · 60% | 100% · 40 · 92% · 51% |
| | 60 | 43% · 133 · 81% · 9% | 75% · 127 · 76% · 18% |
| **Ember** (fire stream) | 15 | 100% · 41 · 83% · 54% | 100% · 48 · 83% · 46% |
| | 30 | 100% · 62 · 92% · 50% | 100% · 100 · 91% · 32% |
| | 45 | 100% · 39 · 92% · 44% | 100% · 66 · 90% · 31% |
| | 60 | 31% · 75 · 93% · 12% | 54% · 135 · 88% · 13% (24 fights) |
| **Mirage** (wisps) | 15 | 100% · 48 · 63% · 71% | 100% · 64 · 75% · 61% |
| | 30 | 100% · 137 · 76% · 20% | 100% · 107 · 77% · 44% |
| | 45 | 100% · 42 · 88% · 82% | 100% · 39 · 91% · 79% |
| | 60 | 43% · 237 · 52% · 11% | 70% · 148 · 57% · 27% (24 fights) |
| **Blaze** (claws) | 15 | 100% · 60 · 69% · 24% | 100% · 58 · 77% · 24% |
| | 30 | 100% · 62 · 90% · 42% | 100% · 89 · 90% · 27% |
| | 45 | 100% · 40 · 88% · 30% | 100% · 57 · 89% · 21% |
| | 60 | 50% · 59 · 89% · 7% | 56% · 103 · 85% · 5% |

The middle (median) of the twelve, before -> after:

| Stage | Wins | Boss time | Slowest / fastest boss |
|---|---|---|---|
| 15 | 100% -> 100% | 72 -> 61 s | 2.7x -> 2.0x |
| 30 | 81% -> 94% | 152 -> 104 s | 3.9x -> 2.8x |
| 45 | 100% -> 100% | 50 -> 55 s | 2.6x -> 1.7x |
| 60 | 46% -> 84% | 160 -> 144 s | 6.0x -> 3.7x (1.9x without Orbit and Tundra) |

## What changed and why

| Hero | Change | File | Why |
|---|---|---|---|
| Rook | Lv.5 step "Sharp sights" also: an enemy killed by a charged shot bursts into **3 bolts** (his own Lv.30 Prism, which gives 6, comes early and small) | weapon_steps.gd STEPS_BY_HERO "ion" | Lost half his fights at 15 and 30 in the waves. A crowd-only lift. |
| Orbit | Far Sight passive **+30%** (was +20%) | heroes.gd | The crowd walked past his one round a second (shield 0-4% at 15 and 30) |
| Orbit | Lv.5 step: crit +3% **and attack +10%** | weapon_steps.gd | same |
| Orbit | Shape II "Steady hand" now also bursts the first bug into **3 feathers**; shape III "Splinter round" **8 feathers** (was 5) | weapon_steps.gd | Stage 30 was 1 of 8; the feathers only touch the crowd |
| Frost | Build-up on one bug: +1.2% a hit, up to +120% | weapon_steps.gd BUILD_UP | Boss 297 s at stage 60 (twice the middle) |
| Inkwell | Build-up +1% a hit, up to +80% | BUILD_UP | Boss 277 s at 60 (a first try at 1.2% x 100 made him too fast) |
| Inkwell | Side shots every 4th volley at **40%** (was 25%) | heroes.gd | Lost the stage 60 waves: 18% |
| Patch | Build-up +6% a gear hit, up to +96% | BUILD_UP | Boss 356 s at 60, slowest at 30 (first try +144% took his wins from 50% to 100%) |
| Hollow | Build-up +4% a shell hit, up to +64% | BUILD_UP | Boss 256 s at 60, 213 s at 30 |
| Mirage | Build-up +3% a wisp hit, up to +60% | BUILD_UP | Boss 237 s at 60 |
| Mirage | Shape III "Two decoys": each copy at **70%** (was 40%) | weapon_steps.gd | Lost the stage 60 waves (43%); 55% was not enough |
| Sparks | Shape II/III burst share **30%** (was 35%) | weapon_steps.gd | Won every stage 60 fight; a small trim of the crowd side only |
| Ember | Shapes II/III burn **three times** as hard (was twice) | weapon_steps.gd | Collapsed in the early waves at 60 (31%); making Flashover leap more often did nothing measurable and was put back |
| Ember | Firestorm on a boss **1%** of her health a second (was 3%); on bugs 17% (was 14%) | battle.gd ability | Killed every boss in about half the middle time |
| Ember | His own card Afterburn on a boss **0.4%** a second (was 1%) | battle.gd (his card) | same; the bugs burn as before |
| Blaze | Roar on a boss **0.7%** a second (was 1.5%) | battle.gd ability | Boss 59 s at 60 (0.4x the middle) |
| Blaze | Pride **+5%** per ten-kill streak step (was +3%) | heroes.gd | Lost the waves at 45-60 |

Texts that the player sees were changed with the numbers: Rook's and Orbit's Lv.5 step, Orbit's two shapes,
Ember's "Burns three times as hard", the hero page's "Far enemies take +30% damage"; the passive lines read the
new numbers by themselves. No new text on the fight screen; the build-up shows as the thin ring that already
closes round a bug for Rook, Sparks and Nyx.

## Not checked

- **AUTO** (only by hand), the under-levelled and the "econ" kit, stages other than 15/30/45/60, Elite, Expeditions,
  promotion and element trials, Horde, Boss Rush. The four lifted streams and launchers may now clear those faster.
- **The difficulty dials were tuned on Rook.** Rook already won 87% at stage 60; most others now sit near him, so
  the middle of the twelve at stage 60 went from 46% to 84%. That is the point of this pass, but it eases
  CLAUDE.md known open 1 (stage 45-60 too hard for the economy kit) for everyone who is not Rook: the
  difficulty side should re-measure with a mix of heroes, not Rook alone.
- 8 fights at stages 15-45 and 16-24 at 60 are a measurement of the big gaps only (see the noise note).
- Evolutions and the hero cards at their top levels were not looked at one by one; the fire heroes' burn numbers
  on bugs (stream, Afterburn, Firestorm) were left as they were.
- Nothing seen on a phone or by eye; no fight pictures taken.

## Open for Rudy (small taste questions)

1. Should Orbit stay "the boss sniper" (fastest boss, weakest in the waves) and Tundra "the tank" (safest in the
   waves, slowest boss)? If not, both need another step toward the middle.
2. Ember, Orbit and Blaze are still the three weakest at stage 60 (about 55% against a middle of 84%). The next
   lever would be their weapon rows in battle.gd (HERO_WPN / ELEM_WPN), which this pass did not touch.
