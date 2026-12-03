# The twelve heroes against each other (2026-12-02, review fixes 2026-12-03)

The aim (CLAUDE.md "favourite hero viable", BALANCE.md T6): any levelled hero beats every planet; no dud, no
must-have; each keeps his own way of fighting. Measured every hero with his own one weapon and the kit the
economy gives by that stage, by hand, then tuned the ones far from the middle. Files changed: `weapon_steps.gd`,
`heroes.gd` (passive numbers), `battle.gd` (fire numbers, and since 12-03 how every fire burns), `tools/dev/smoke.gd`,
`BALANCE.md`. A review of the pass found five problems; what was done about each is in the last section,
"Review fixes (2026-12-03)". The tables below are the state after those fixes.

## In short

- **Before, the roster split in two.** At stage 60 the win rate ran from **18%** (Inkwell) to **100%** (Sparks,
  Tundra), the middle at 46%. Boss times ran from **59 s** (Blaze) to **356 s** (Patch): six times.
- **Now:** at stage 60 the middle hero wins **83%** and kills the boss in **144 s**; eight of the twelve kill it
  within 20% of that (122-161 s). Eleven of twelve win 62% or more.
- **Still outside the band** (named, not hidden): **Ember** at stage 60 (38-50% in two sets of 48 fights; she loses
  the early waves); **Blaze** 62% at 60; **Orbit** at stage 15 (about 60%, before his feathers exist). On boss
  time **Tundra** is the slow one (240 s over 48 fights), Patch and Hollow 182-194 s.
- **The rule that drove most of it:** heroes with a crowd trick (bursts, blasts, chills) held the waves and
  were slow on a boss; heroes with a burn on a boss's own health or a single-target weapon were the reverse.
  So the slow ones got a **build-up on one bug** (the Sparks/Nyx machinery, a boss lift that a crowd barely
  feels) and the crowd-weak ones got **crowd-only** help (bursts, side shots, feathers), not plain damage.
- **Rook is not changed.** He is the hero every difficulty dial was measured with; a small lift for him was
  taken back (review fix 2).

## How it was measured

`tools/balance_sim.gd`, `SIM_KIT=expect` (the kit the economy gives by that stage: stage 15 hero Lv.20
Uncommon, weapon Lv.9; stage 30 Lv.30 Rare, weapon 13; stage 45 Lv.40 Epic, weapon 20; stage 60 Lv.50
Legendary, weapon 24; the same base for everyone; a grade-4 hero such as Ember or Blaze starts on his own
higher step), `SIM_PILOT=human`, `SIM_HERO=<id>` (his one weapon). The first pass: 8 fights a stage at
15/30/45, 16-24 at 60. The review fixes: 24 or 48 fights, one fight a process, each with its own save folder.

**Read the numbers with the noise in mind.** Win shares on 24 fights move by about 10-25 points between two sets
with nothing changed (Blaze stage 45: 23 of 24, then 17 of 24; Ember stage 60: 13, then 11). Boss times on 8-16
fights move by **up to about 50%** (Tundra stage 60 read 168 s and 249 s with nothing changed; 48 fights say
240 s). So on 8-16 fights a gap under ~20 points in wins, or under ~50% in boss time, is not a finding.
Boss time = the median "whole kill" pace of fights that reached the boss and lasted 30 s or more.

Planets of the four stages: 15 Scrap (weak to Electric, resists Void), 30 Magma (Ice / Fire), 45 Plasma
(Dark / Energy), 60 Sentinel (Energy / Dark).

## Before and after, per hero

Wins (% of fights) · boss time (s) · lowest hero health · lowest shield (averages). Fights per cell: 8 unless
marked. **"re-run"** = nothing of this pass is live for him at that stage (his weapon level is below the change,
or he was not changed at all): the two columns are the same hero twice, so the gap between them is noise.

| Hero | Stage | Before | After | Note |
|---|---|---|---|---|
| **Rook** (pistol) | 15 | 50% · 42 · 72% · 12% | 83% · 47 · 68% · 29% (48) | not changed (review fix 2): the same hero; his lift gave 96% (24) |
| | 30 | 62% · 88 · 86% · 23% | 65% · 97 · 83% · 16% (48) | not changed; with the lift 92% (24) |
| | 45 | 75% · 37 · 88% · 30% | not re-measured | not changed; REVIEW-difficulty-2: 18 of 24 |
| | 60 | 87% · 122 · 73% · 32% (16) | not re-measured | not changed; REVIEW-difficulty-2: 19 of 24 |
| **Sparks** (twins) | 15 | 100% · 88 · 52% · 36% | 100% · 90 · 52% · 47% | re-run (his shapes start at Lv.10) |
| | 30 | 100% · 148 · 67% · 12% | 100% · 146 · 52% · 26% | |
| | 45 | 100% · 54 · 86% · 84% | 100% · 52 · 88% · 84% | |
| | 60 | 100% · 151 · 55% · 40% (16) | 93% · 161 · 45% · 35% (16) | |
| **Orbit** (sniper) | 15 | 62% · 85 · 52% · 0% | 60% · 66 · 63% · 10% (48) | re-run (since 12-03 nothing of his is live before Lv.10) |
| | 30 | 12% · 193 · 85% · 4% | 69% · 93 · 72% · 13% (48) | feathers 6 at shape II |
| | 45 | 87% · 45 · 89% · 23% | 88% · 47 · 83% · 31% (24) | |
| | 60 | 31% · 83 · 84% · 6% (16) | 79% · 110 · 63% · 16% (48) | feathers 12 at shape III |
| **Patch** (launcher) | 15 | 100% · 87 · 60% · 59% | 100% · 84 · 70% · 59% | re-run (build-up from Lv.10) |
| | 30 | 62% · 241 · 55% · 26% | 88% · 154 · 70% · 28% | |
| | 45 | 100% · 57 · 78% · 86% | 100% · 59 · 88% · 90% | |
| | 60 | 50% · 356 · 19% · 17% (16) | 100% · 194 · 35% · 40% (16) | |
| **Frost** (stream) | 15 | 100% · 90 · 60% · 39% | 100% · 49 · 67% · 48% | re-run (build-up from Lv.10) |
| | 30 | 100% · 170 · 65% · 22% | 88% · 128 · 67% · 16% | |
| | 45 | 100% · 83 · 82% · 70% | 100% · 62 · 90% · 70% | |
| | 60 | 43% · 297 · 53% · 3% (16) | 93% · 148 · 52% · 24% (16) | |
| **Tundra** (launcher), not changed | 15 | 100% · 88 · 76% · 42% | 88% · 84 · 74% · 41% | re-run |
| | 30 | 75% · 189 · 77% · 16% | 75% · 178 · 77% · 20% | re-run |
| | 45 | 100% · 74 · 92% · 66% | 100% · 57 · 92% · 79% | re-run |
| | 60 | 100% · 168 · 76% · 35% (16) | 94% · 240 · 73% · 25% (48) | re-run; the 16-fight sets read 168 and 249 s |
| **Hollow** (launcher) | 15 | 100% · 110 · 89% · 54% | 100% · 70 · 92% · 56% | re-run (build-up from Lv.10) |
| | 30 | 75% · 213 · 87% · 11% | 75% · 163 · 86% · 21% | |
| | 45 | 100% · 60 · 92% · 89% | 100% · 49 · 92% · 84% | |
| | 60 | 81% · 256 · 93% · 33% (16) | 100% · 182 · 93% · 50% (16) | |
| **Inkwell** (stream) | 15 | 100% · 50 · 68% · 24% | 100% · 72 · 74% · 26% | side shots 40% live; the build-up is not (Lv.10) |
| | 30 | 75% · 156 · 57% · 8% | 100% · 100 · 82% · 29% | |
| | 45 | 100% · 71 · 84% · 41% | 100% · 61 · 86% · 63% | |
| | 60 | 18% · 277 · 83% · 4% (16) | 75% · 140 · 67% · 24% (16) | |
| **Nyx** (blades), not changed | 15 | 100% · 49 · 70% · 25% | 88% · 47 · 66% · 40% | re-run |
| | 30 | 87% · 67 · 81% · 44% | 62% · 63 · 87% · 27% | re-run |
| | 45 | 100% · 32 · 93% · 60% | 100% · 40 · 92% · 51% | re-run |
| | 60 | 43% · 133 · 81% · 9% (16) | 75% · 127 · 76% · 18% (16) | re-run (four sets of 16 read 43-87%) |
| **Ember** (fire stream) | 15 | 100% · 41 · 83% · 54% | 100% · 60 · 83% · 47% (24) | fire rule (review fix 1) |
| | 30 | 100% · 62 · 92% · 50% | 100% · 98 · 88% · 32% (24) | |
| | 45 | 100% · 39 · 92% · 44% | 92% · 64 · 92% · 36% (24) | |
| | 60 | 31% · 75 · 93% · 12% (16) | 38% · 123 · 90% · 12% (48) | the pass before the fire fix: 50% · 123 (48) |
| **Mirage** (wisps) | 15 | 100% · 48 · 63% · 71% | 100% · 64 · 75% · 61% | re-run (shapes and build-up from Lv.10) |
| | 30 | 100% · 137 · 76% · 20% | 100% · 107 · 77% · 44% | |
| | 45 | 100% · 42 · 88% · 82% | 100% · 39 · 91% · 79% | |
| | 60 | 43% · 237 · 52% · 11% (16) | 70% · 148 · 57% · 27% (24) | |
| **Blaze** (claws) | 15 | 100% · 60 · 69% · 24% | 88% · 71 · 71% · 18% (24) | fire rule (review fix 3) |
| | 30 | 100% · 62 · 90% · 42% | 83% · 110 · 84% · 13% (24) | the pass before the fire fix: 100% · 84 (24) |
| | 45 | 100% · 40 · 88% · 30% | 83% · 61 · 88% · 25% (48) | before the fire fix: 83% · 54 (48) |
| | 60 | 50% · 59 · 89% · 7% (16) | 62% · 138 · 79% · 10% (48) | before the fire fix: 54% · 106 (48) |

The middle (median) of the twelve, before -> now:

| Stage | Wins | Boss time | Slowest / fastest boss |
|---|---|---|---|
| 15 | 100% -> about 100% | (no claim: most rows are re-runs, and their boss times moved as much as the changed ones) | |
| 30 | 81% -> 85% | 152 -> 108 s | 3.9x -> 2.8x (Nyx 63 s, Tundra 178 s) |
| 45 | 100% -> 100% | 50 -> 55 s | 2.6x -> 1.7x |
| 60 | 46% -> 83% | 160 -> 144 s | 6.0x -> 2.2x (110-240 s); 1.8x without Tundra; 8 of 12 within 20% of the middle |

The stage 30 and 45 medians still lean on 8-fight cells for the eight heroes this review did not re-run.

## What changed and why

| Hero | Change | File | Why |
|---|---|---|---|
| Orbit | Shape II "Steady hand" now also bursts the first bug a round strikes into **6 feathers**; shape III "Splinter round" **12 feathers** (was 0 and 5 before the pass) | weapon_steps.gd | His crowd got through at stages 30 and 60; the feathers only touch the bugs round the one struck |
| Frost | Build-up on one bug: +1.2% a hit, up to +120% | weapon_steps.gd BUILD_UP | Boss 297 s at stage 60 (twice the middle) |
| Inkwell | Build-up +1% a hit, up to +80% | BUILD_UP | Boss 277 s at 60 (a first try at 1.2% x 100 made him too fast) |
| Inkwell | Side shots every 4th volley at **40%** (was 25%) | heroes.gd | Lost the stage 60 waves: 18% |
| Patch | Build-up +6% a gear hit, up to +96% | BUILD_UP | Boss 356 s at 60, slowest at 30 (first try +144% took his wins from 50% to 100%) |
| Hollow | Build-up +4% a shell hit, up to +64% | BUILD_UP | Boss 256 s at 60, 213 s at 30 |
| Mirage | Build-up +3% a wisp hit, up to +60% | BUILD_UP | Boss 237 s at 60 |
| Mirage | Shape III "Two decoys": each copy at **70%** (was 40%) | weapon_steps.gd | Lost the stage 60 waves (43%); 55% was not enough |
| Sparks | Shape II/III burst share **30%** (was 35%) | weapon_steps.gd | Won every stage 60 fight; a small trim of the crowd side only |
| Ember | Shapes II/III burn **three times** as hard (was twice) | weapon_steps.gd | Meant for her stage 60 waves. Until the fire fix it never reached a bug (review fix 1); now it does, on bugs only, and no lift is measurable |
| Ember | Firestorm on a boss **1%** of her health a second (was 3%); on bugs 17% (was 14%) | battle.gd ability | Killed every boss in about half the middle time |
| Ember | Her own card Afterburn on a boss **0.4%** a second (was 1%); its spread, its overcharged jump and the burning ground too (were 1%) | battle.gd (her card) | same; the bugs burn as before |
| Blaze | Roar on a boss **0.7%** a second for its 4 s (was 1.5%) | battle.gd ability | Boss 59 s at 60 (0.4x the middle). With the fire fix it now really lasts 4 s |
| Blaze | Pride **+5%** per ten-kill streak step (was +3%) | heroes.gd | Lost the waves at 45-60 |
| Everyone | **How fire burns** (battle.gd `_ignite` / `_fire_out`): the hottest fire burns its own time, a cooler one waits underneath and carries on after it, a fire that is out is out | battle.gd | Review fixes 1 and 3 |
| (taken back) | Rook's small Prism at Lv.5; Orbit's +10% attack at Lv.5 and Far Sight +30% (back to +20%) | weapon_steps.gd, heroes.gd | Review fixes 2 and 5 |

Texts that the player sees were changed with the numbers: Orbit's two shapes (six and twelve feathers), Ember's
"Burns three times as hard", the hero page's "Far enemies take +20% damage"; the passive lines read the numbers
by themselves. No new text on the fight screen; the build-up shows as the thin ring that already closes round a
bug for Rook, Sparks and Nyx.

## Not checked

- **AUTO** (only by hand), the under-levelled and the "econ" kit, stages other than 15/30/45/60, Elite, Expeditions,
  promotion and element trials, Horde, Boss Rush. The four lifted streams and launchers may now clear those faster.
  The fire rule also changes the fire of evolutions and Specialties that burn (Afterburner's wake, the solar ring,
  Ember's breath, Blaze's Solar Flare): measured only inside Ember's and Blaze's fights.
- **The difficulty dials were tuned on Rook,** and Rook is not changed by this pass, so those numbers stand for
  him. For the others the middle at stage 60 went from 46% to 83%: that is the point of the pass, but it eases
  CLAUDE.md known open 1 (stage 45-60 too hard for the economy kit) for a player who is not playing Rook; the
  difficulty side should re-measure with a mix of heroes, not Rook alone.
- **Rook at stage 30 read 65% over 48 fights** (16 and 15 of 24), against 20 of 24 in REVIEW-difficulty-2. Either
  something since that pass made stage 30 harder for him, or that set was a lucky one; worth a look by the
  difficulty side (not changed here).
- Eight heroes were not re-run in the review: their cells stay at 8 fights (16-24 at 60), which measures the big
  gaps only (see the noise note).
- Evolutions and the hero cards at their top levels were not looked at one by one.
- Nothing seen on a phone or by eye; no fight pictures taken.

## Open for Rudy (small taste questions)

1. **Tundra the tank:** over 48 fights at stage 60 he wins 94% (the safest) and takes 240 s on the boss (1.7x the
   middle, the slowest). Keep that as his role, or give him a build-up on one bug like Patch and Hollow (the
   lever is ready: one BUILD_UP row)?
2. **Ember** is now the one hero clearly below the rest at stage 60 (38-50% over two sets of 48; she loses the
   early waves to the crowd, her boss time is in the middle). Blaze 62%. The next lever would be their fire on
   bugs (Afterburn's levels, Firestorm on bugs) or their weapon rows in battle.gd (HERO_WPN / ELEM_WPN).
3. **Orbit before Lv.10** has no crowd help at all (about 60% at stage 15). His feathers start with his first
   shape; a small crowd trick at his Lv.5 step would need a new step key (not built).

## Review fixes (2026-12-03)

A review of the pass found five problems. Each was checked in the code and re-measured (24-48 fights a cell,
the pass as merged against the fixed build, same kit).

1. **Afterburn put out Ember's own flame (real, fixed).** Her card set a bug's fire to its own number on every hit
   (`=`), right after the stream lit it hotter, so "burns three times as hard" never reached a bug the stream hit;
   Firestorm on a boss lasted until the next bolt (about 0.1 s), and the burning ground reset bugs from
   Firestorm's 17% to 5% every frame. Fixed with the fire rule below; the stream's hotter flame is now for bugs
   only, so a boss keeps the 0.4% a second the pass gave her (Afterburn's spread, its overcharged jump and the
   burning ground on a boss: 0.4%, were 1%). Measured: stage 30 100% -> 100%, 45 96% -> 92%, 60 50% -> 38%
   (48 fights each; 13 and 11 of 24 before, 9 and 9 after: noise); boss time unchanged (123 s at 60). So the
   flame x3 lifts nothing measurable, and the pass's "31% -> 54%" for it was noise. Not tuned further (question 2).
2. **Rook's small Prism at Lv.5 (real, taken back).** It rested on 8-fight sets; 24-fight sets in
   REVIEW-difficulty-2 had him at 75-96% at stage 15 and 83% at 30, and with it he won 96% and 92% (24 fights),
   above the 70-85% aim, while he is the hero the difficulty dials and the economy check were measured with.
   Now: stage 15 83%, 30 65% (48 fights each). T4 needs no re-run (Rook is as he was).
3. **A fire's heat outlived its time (real, fixed).** Every fire kept the hottest rate ever lit on a bug, so after
   Blaze's first Roar each claw that touched the boss re-lit it at the Roar's rate for the rest of the fight: his
   boss number was a permanent burn, not the 4 s the Roar says. Now every fire in the fight goes through one rule
   (`_ignite`): the hottest burns until its own time runs out, a cooler one waits underneath on its own clock and
   carries on after it, and a fire that is out leaves nothing behind (`_fire_out`; smoke checks it). Measured:
   Blaze's stage 60 boss 106 -> 138 s (48 fights each; the middle is 144 s, so no re-tune of the Roar was needed),
   wins 54% -> 62%; stage 45 83% -> 83%, boss 54 -> 61 s; stage 30 100% -> 83%, boss 84 -> 110 s (24 each).
4. **Rows where nothing changed were read as results (real, fixed in this file).** The table now marks them as
   re-runs; the stage 15 spread claim is gone; the noise note says up to ~50% on boss time. Tundra re-run over 48
   fights at stage 60: 94%, 240 s. He really is the slowest boss killer; the 168 s "before" was the noisy set, so
   question 1 stays, on the solid number.
5. **Two of Orbit's lifts were plain damage that also hit bosses (real, fixed).** The +10% attack at Lv.5 and
   Far Sight +30% made the fastest boss killer faster (73 s at 60 against a middle of 144). Both taken back; his
   crowd help is now only the feathers, raised to 6 (shape II) and 12 (shape III). Measured over 48 fights: with
   the pass's three lifts stage 30 54% (24), 60 54% (24), boss 73 s; with neither and the old feathers 48% and 60%,
   86 s; now 69% and 79%, boss 110 s (8 at shape II gave 54% at 30 over 24, so 6 was kept).
