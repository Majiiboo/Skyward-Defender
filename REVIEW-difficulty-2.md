# Difficulty pass 2 (2026-12-02)

What this was: a balance pass over the campaign, stages 1-60, after today's other changes
(cards with 5 levels, one enemy family a planet, smarter bugs, the economy and buildings
re-tune). Only dials changed, plus two small fixes to how AUTO dodges. Every change has a row
in BALANCE.md (section 3.6 / 3.7 and the Change log).

## In one paragraph

Before, the expected player (the kit the economy gives at the 7-week pace) won about half his
fights by hand and AUTO about a third. The boss stages were walls (stage 30: 0 of 8 by hand)
and bugs hit the hero four times harder at stage 60 than at stage 6. Now the same player wins
**80% by hand** and **71% on AUTO**, no stage is below 63% by hand, the bosses die in about
1.5-2.5 minutes instead of 3-5, and bug hits on the hero grow only by half over the whole game.
In exchange, the crowd now reaches full strength in every stage (it never did from stage 10 on),
and each crowd bug is a little weaker. **One target is NOT met and got worse:** an
under-levelled player on AUTO wins stage 20 about half the time (see "Not fixed" below).

## What changed

| Dial | Was | Now | Why |
|---|---|---|---|
| Hero hits growth a stage (HIT_HERO_STAGE) | +3% a stage (x4.19 at stage 60) | +1% (x1.54) | "More enemies, not harder hits" |
| Crowd ramp inside a stage (GENTLE_STEP) | +6% a wave, never full | +10% a wave, full from wave 10 | The crowd never reached full strength |
| Health of each crowd bug (CROWD_HP) | 0.8 | 0.7 | Pays for the full crowd: same number of bugs, weaker each |
| How bunched a wave arrives (CROWD_PACE) | 1.8 | 1.6 | The base broke in waves 6-10 under bunched arrivals |
| Bug health growth (HP_A / HP_B) | 6% a stage to 30, 3.5% after | 5% / 3% | Base fell in the waves at stages 20-45 |
| Family count (FAMILY_COUNT) | 1, 0.9, 0.85, 0.8, 0.8, 0.78 | 1, 0.85, 0.78, 0.68, 0.62, 0.78 | Machine, Magma, Crystal, Plasma planets were the hard ones |
| Stage 10 boss health (BOSS_FIRST_HP) | 2.75 | 1.4 | Took 4 minutes, base fell in 7 of 8 |
| Planet boss health (BOSS_TUNE) | 20: 1.35, 30: 1.35, 40: 1.0, 50: 1.2, 60: 1.0 | 0.65, 0.75, 0.65, 0.75, 1.15 | 3-5 minute bosses; stage 60's boss was weaker than 50's |
| Stage 30 boss attack rate | 1.5 | 1.3 | Part of the stage 30 wall |
| AUTO dodge | assumed 420 px/s for everyone; crescent seen as a dot | the real slide (420 x the hero's build); crescent seen as a 150 px bar | It misjudged its dodges and flew into the Monolith's crescent |

Tried and NOT kept: more crowd past stage 30 (CROWD_LATE 17: stage 45 fell to 7 of 24);
AUTO keeping 75% fire rate late (AUTO_LATE 0.75: AUTO became safer than by hand at 50 and 60);
AUTO at 70% fire rate early (AUTO_FIRE 0.70: did not stop the under-levelled player at stage 20).

## Before and after: by hand

Rook, the expected kit (SIM_KIT=expect). Before: 8 fights a stage. After: 24 fights a stage.
"Shield" and "hero" are the lowest point in a fight, averaged. "Boss" is the median time to
kill the boss (every 5th stage it is the last wave).

| Stage | Wins before | Wins after | Shield before / after | Hero before / after | Boss kill before / after | Fight length after |
|---|---|---|---|---|---|---|
| 5 | 8/8 (100%) | 24/24 (100%) | 98% / 94% | 95% / 96% | 37 s / 38 s | 2.0 min |
| 10 | 1/8 (13%) | 16/24 (67%) | 2% / 4% | 82% / 74% | 246 s / 130 s | 4.3 min |
| 15 | 7/8 (88%) | 18/24 (75%) | 36% / 26% | 62% / 68% | 58 s / 47 s | 3.0 min |
| 20 | 2/8 (25%) | 15/24 (63%) | 12% / 15% | 45% / 74% | 173 s / 88 s | 3.8 min |
| 25 | 6/8 (75%) | 21/24 (88%) | 22% / 34% | 84% / 88% | 42 s / 38 s | 2.8 min |
| 30 | 0/8 (0%) | 20/24 (83%) | 0% / 18% | 62% / 78% | 332 s / 106 s | 4.7 min |
| 35 | 6/8 (75%) | 16/24 (67%) | 18% / 20% | 81% / 90% | 56 s / 46 s | 2.7 min |
| 40 | 3/8 (38%) | 18/24 (75%) | 2% / 20% | 71% / 78% | 170 s / 112 s | 4.5 min |
| 45 | 3/8 (38%) | 18/24 (75%) | 6% / 16% | 84% / 88% | 37 s / 40 s | 3.1 min |
| 50 | 4/8 (50%) | 23/24 (96%) | 0% / 24% | 38% / 70% | 296 s / 134 s | 5.3 min |
| 55 | 7/8 (88%) | 23/24 (96%) | 12% / 44% | 69% / 90% | 47 s / 40 s | 2.9 min |
| 60 | 7/8 (88%) | 19/24 (79%) | 31% / 26% | 9% / 61% | 144 s / 135 s | 5.0 min |
| **All** | **54/96 (56%)** | **231/288 (80%)** | | | | |

## Before and after: AUTO

Before: 6 fights a stage. After: 16.

| Stage | Wins before | Wins after | Shield after | Hero after | By hand after |
|---|---|---|---|---|---|
| 5 | 6/6 | 16/16 | 93% | 96% | 100% |
| 10 | 0/6 | 9/16 (56%) | 7% | 67% | 67% |
| 15 | 3/6 | 12/16 (75%) | 42% | 62% | 75% |
| 20 | 1/6 | 11/16 (69%) | 12% | 62% | 63% |
| 25 | 2/6 | 11/16 (69%) | 36% | 86% | 88% |
| 30 | 1/6 | 11/16 (69%) | 22% | 78% | 83% |
| 35 | 1/6 | 11/16 (69%) | 25% | 90% | 67% |
| 40 | 0/6 | 8/16 (50%) | 8% | 74% | 75% |
| 45 | 1/6 | 7/16 (44%) | 8% | 88% | 75% |
| 50 | 2/6 | 16/16 (100%) | 22% | 77% | 96% |
| 55 | 6/6 | 13/16 (81%) | 34% | 85% | 96% |
| 60 | 3/6 | 12/16 (75%) | 12% | 71% | 79% |
| **All** | **26/72 (36%)** | **137/192 (71%)** | | | **80%** |

AUTO is now "a bit worse than a person" on the whole (71% against 80%), and much less far
behind at stages 25-45 than before (it used to lose the base in waves 5-7 there).
**Watch:** at stages 15, 20, 35 and 50 AUTO came out level with or a little above the hand
player (for example stage 20: 69% against 63%; stage 15: lowest shield 42% against 26%).
With 16 and 24 fights that is inside the noise (about plus or minus 2-3 wins), but T3 ("AUTO
never safer than by hand") is not proven at those stages.

## Under-levelled AUTO at stage 20 (target: 0 of 16): NOT met

| | Before | After |
|---|---|---|
| Kit 8 stages under (SIM_KIT_PLUS=-8), AUTO, stage 20 | 2 of 16 | 15 of 32 (47%) |
| On-level kit, AUTO, stage 20 | 1 of 6 | 11 of 16 (69%) |

Stage 20 was a wall for everyone before, so the under-levelled player lost too. Now that it is
beatable, he wins about half the time. The reason is the one BALANCE.md already gave: "8 stages
under" at stage 20 is almost the same kit (hero Lv.20 both times, weapon 8 against 9, buildings
2/2/1 against 3/3/3 plus a Med Bay), because the hero is capped at Lv.20 from stage 9 to about
22. Making AUTO fire slower (70%) did not change it (9 of 16). No dial fixes this without
making stage 20 a wall again. It needs a decision: either a real gap between the two kits
(for example the Lv.20 cap lifting earlier, so a player who keeps up is clearly stronger), or
a different test (for example "15 stages under").

## What else improved

- Bosses: the stage 10 boss now dies in about 2 minutes (was 4); stage 30 in 1.8 (was 5.5);
  stage 50 in 2.2 (was 4.9). The boss stages are no longer walls, and the stage 60 boss now
  has the most health of all (before, she had only 1.2 times the stage 50 boss; now 2.1 times).
- Hero health: the lowest point at stage 60 went from 9% (and a death in 1 of 8) to 61%.
  Stage 50 from 38% to 70%. Bug hits on the hero still grow, but only by half over the game.
- The crowd: it now reaches full strength from wave 10 in every stage from 10 on.
- Evolutions a fight went up a little on their own (stages 10-45: 1.1-1.8 by hand, was
  1.0-1.5), because fights last longer.

## Still open

- **Stages 50 and 55 are on the easy side** (96% by hand; the aim is 70-85%). Adding crowd
  past stage 30 (CROWD_LATE 17) made stage 45 a wall again, so it was left. A dial only for
  the last planet (FAMILY_COUNT for the Sentinel family, now 0.78) is the next thing to try.
- **Stage 20 and 35 by hand are the lowest** (63% and 67%), just under the aim.
- **Fights are still short** (T16, 5-6 minutes): ordinary stages 2.7-3.1 minutes, boss stages
  3.8-5.3 minutes.
- Each planet's 5th stage (25, 35, 45, 55) brings its new diver (comet, spike, flash, lancet,
  UNIT_FROM). That is why those stages were the hard ones; worth a look in a fight.

## Not checked

- Only Rook. Other heroes, the economy kit (SIM_KIT=econ) and the under-levelled kit by hand
  were not measured.
- Only stages 5, 10, ..., 60. Stages in between were not played.
- Noise: 24 fights by hand and 16 on AUTO is still about plus or minus 2-3 wins a stage.
- Other modes: the enemy health curve (HP_A / HP_B), FAMILY_COUNT and the hero-hit dial are
  also read by Expeditions, element trials, the daily and events, so those got a little easier
  too. modes_check plays every mode to its end, but their balance was not measured. Horde and
  Boss Rush do not use the crowd dials.
- Not on a phone and not by a person: all numbers come from the simulator's test pilots.
- How it feels: a fuller screen of weaker bugs may feel different; nobody has looked.
