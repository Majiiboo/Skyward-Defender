# Modes re-check after difficulty pass 2 (2026-12-02)

Difficulty pass 2 (REVIEW-difficulty-2.md) changed hero hits, the crowd ramp, CROWD_HP / CROWD_PACE, HP_A / HP_B,
the boss numbers and AUTO. This pass measured every mode again and re-tuned the modes' OWN dials only (nothing of
the campaign). All numbers: the headless test player (`tools/balance_sim.gd`, `tools/dev/expedition_sim.gd`), Rook,
the "human" pilot. **Nothing here was played on a phone.** Smoke prints SMOKE OK.

## The short version

- **The modes have no campaign crowd.** battle `_crowd()` returns 1 for Horde, every trial, the Mission, Boss Rush and
  the Expedition. So pass 2's crowd changes did not reach them, but the easier bug health (HP_A / HP_B) and the softer
  hero hits did: the trials and the Mission got easier. And because their waves are thin, **bug health is a weak
  dial in them** (rank trials with health x2.4 instead of x1.3-1.95 were still won almost every time). Bug NUMBERS
  move them, as Rudy's rule says. The trials were re-tuned by bug numbers; the expeditions by bug health (EXP_LATE,
  their own late-game dial), Horde by its climb dials.
- **Expeditions**: still a smooth climb; 1-10 won 75-100%, the last two got easier than planned. Late ones now a
  little harder (EXP_LATE 0.25 -> 0.4), and the one step in the ladder that was too big smoothed (5th DIFF 24 -> 23).
  After: 12 is won half the time, 11 about 6 in 10.
- **Horde was too short** (a run lasted 4 to 5.5 minutes, the base falling around wave 16-20). Gentler climb: about
  6.5 to 9 minutes now, waves 26-36. **Still short of the late targets** (9 min against 12.4 at a stage-60 kit;
  the stage-40 kit 6.8 min against 9.2), and a better kit climbs only a little further: open, for Rudy (below).
- **Boss Rush**: fine, unchanged (7 to 11 minutes, 22-26 rounds, longer with a better kit).
- **Rank trials**: won every time by the expected kit, shield mostly above half. More bugs on ranks 3-10 (count
  1.3-1.6 -> 1.7-2.8). The expected kit still wins (79 of 80) but the fights are longer and some go close; the
  weaker **economy kit now loses 5 of 30**, all from rank 5 on: a real fight for the player the economy really makes.
- **Element trials**: steps 4 and 5 were a walk (shield never below half); more bugs there (1.2 -> 2.4 / 2.6).
- **Today's Mission**: 126 of 126 won; left alone (a daily ritual by design; Rudy's call, below).

## Expeditions 1-12

Kit = expedition_sim's fair kit, the campaign stage at which each opens (Runs.OPEN_AT: 16, 20, 24 ... 58). Path
"mixed". 8 attempts on seed set 9000; the expeditions that changed also on seed set 13000 (16 attempts). Same seeds
before and after, so the boards are the same.

| Exp | Kit stage | Before 2026-12-02 re-tune (old dials, REVIEW-expedition-retune) | Before (pass 2 in, this pass's dials not) | After |
|---|---|---|---|---|
| 1 | 16 | 94% | 7/8 | unchanged dials |
| 2 | 20 | 94% | 7/8 | unchanged |
| 3 | 24 | 94% | 8/8 | unchanged |
| 4 | 27 | 81% | 7/8 | unchanged |
| 5 | 31 | 75% | 12/16 (5/8 + 7/8) | **13/16** (6 + 7) |
| 6 | 35 | 75% | 7/8 | unchanged |
| 7 | 38 | 69% | 7/8 | unchanged |
| 8 | 42 | 62% | 6/8 | unchanged |
| 9 | 46 | 56% | 14/16 (7 + 7) | **13/16** (6 + 7) |
| 10 | 50 | 69% | 12/16 (7 + 5) | **13/16** (8 + 5) |
| 11 | 54 | 56% | 13/16 (6 + 7) | **10/16** (5 + 5) |
| 12 | 58 | 31% | 10/16 (5 + 5) | **8/16** (3 + 5) |

Read: pass 2 made the late expeditions much easier (12 from 31% to 63%), as it made the campaign's late stages.
The two dials only touch 5 (DIFF) and 9-12 (EXP_LATE: bug health x1.09 at 9, x1.15 at 10, x1.19 at 11, x1.23 at 12; at 12 from 2.66 to 3.26 times the base). 9 and 10 moved
within the noise (one attempt in 16); 11 and 12 came down to "a real challenge". With 8 to 16 attempts a cell, one
attempt either way is noise: 5's change is a smoothing, not a measured gain.

What ends a lost attempt: mostly the base on a final platform (boss) or an elite, rarely the hero; enraged packs
were won 39 of 41 times (before the change). Attempts take 8 minutes of fighting (1) to 20-24 (9-12).

## Horde

Kit SIM_KIT=expect at that stage. 3 runs before, 4 after. The wave reached is the score.

| Kit stage | Before (HP_STEP 0.08, HP_LATE 1.18 from 6, COUNT_STEP 0.05) | After (0.05, 1.10 from 8, 0.03) | Target (REVIEW-modes-jobs, 2026-11-30) |
|---|---|---|---|
| 20 | wave 16, 3.8 min | wave 26, 6.5 min | 6.9 min |
| 30 | not run | wave 30, 7.3 min | |
| 40 | wave 20, 4.9 min | wave 28-29, 6.8 min | 9.2 min |
| 50 | not run | wave 36, 8.1 min | |
| 60 | wave 20, 5.5 min | wave 34, 9.0 min | 12.4 min |

Also tried (3 runs at 20 / 40 / 60): 0.08, 1.12, 0.05 from 6: waves 20 / 23 / 28; 0.06, 1.10, 0.04 from 8: 23 / 25 / 28;
0.05, 1.12, 0.03 from 8: 24 / 29 / 33; 0.04, 1.12, 0.025 from 10: 29 / 32 / 33. The wave timer off (SIM_WAVE_T=0)
changed nothing (waves 11 / 18 / 22): the wave timer is not why runs got short. Every run ends with the base, the
hero is rarely hurt. The climb from a stage-20 kit to a stage-60 kit is still flat-ish (26 -> 34 waves): Horde is
built from your own stage's waves, so a better kit meets tougher bugs.

**Targets NOT met (open).** The stage-20 kit is on target (6.5 vs 6.9 min); the stage-40 kit (6.8 vs 9.2) and the
stage-60 kit (9.0 vs 12.4) are short, and the stage-40 kit lasted less than the stage-30 kit (6.8 vs 7.3; 3-4 runs a
cell, so that dip may be noise). The variant with the most late headroom (0.04, 1.12, 0.025 from 10: waves 29 / 32 / 33)
was tried with only 3 runs a cell and is not clearly better at the top. Left as is for Rudy to choose (For Rudy, 4):
more runs a cell first, or accept a run of 6.5-9 minutes.

**Rewards it moves (one time per player)**: reaching waves 25, 30, 35 pays 30 + 35 + 40 = 105 crystals and 3 Uncommon
Keycards more than before over the whole game, and a strong late kit now sometimes reaches wave 40 (45 crystals and
an Epic Keycard, Horde.mile_reward). NOT in the economy check (tools/dev/economy_check.gd was outside this pass's
files): Epic is meant to be earned (REVIEW-pods.md), so an economy_check run with these milestones is still owed. The per-run drop (a barrel and a rotor per ten waves)
pays a little more per run too.

## Boss Rush

Unchanged dials. Kit SIM_KIT=expect, 3 runs.

| Kit stage | Rounds | Minutes |
|---|---|---|
| 22 | 22.3 | 7.2 |
| 30 | 23.3 | 7.5 |
| 45 | 26.3 | 10.0 |
| 60 | 26.3 | 11.1 (was 27 rounds, 11.9 min on 2026-11-30) |

Smooth, ends in the third lap as designed. Every run ends with the base.

## Rank trials (Promotion)

Kit SIM_KIT=expect for the trial's stage (ranks 5-10 all fight at stage 60, so they share the stage-60 kit; a real
player meets them later with more). Health dials untouched; bug numbers raised.

| Rank | count before -> after | Before: won, lowest shield (avg) | After: won, lowest shield, fight | Economy kit after (SIM_KIT=econ) |
|---|---|---|---|---|
| 1 Cadet | 1.3 (same) | 4/4, 67% | 8/8, 50%, 130 s | 3/3 |
| 2 Pilot | 1.3 (same) | 4/4, 50% | 7/8, 42% | 3/3 |
| 3 Ace | 1.3 -> 1.7 | 4/4, 59% | 8/8, 57% | 3/3 |
| 4 Comet | 1.3 -> 2.4 | 4/4, 78% | 8/8, 76% (its twist Fortified doubles the shield) | 3/3 |
| 5 Meteor | 1.3 -> 2.4 | 4/4, 60% | 8/8, 49% | 2/3 |
| 6 Nova | 1.35 -> 2.4 | 4/4, 73% | 8/8, 64% | 2/3 |
| 7 Pulsar | 1.4 -> 2.0 | 4/4, 55% | 8/8, 24% (hero down to 28% once) | 1/3 |
| 8 Quasar | 1.45 -> 2.6 | 4/4, 82% | 8/8, 86% | 3/3 |
| 9 Supernova | 1.5 -> 2.7 | 4/4, 68% | 8/8, 67% | 2/3 |
| 10 Singularity | 1.6 -> 2.8 | 4/4, 65% | 8/8, 63%, 226 s | 3/3 |

Tried for all ranks at once: health x2.0 or x2.4 (counts as they were): only ranks 1-2 moved (2-3 of 4), 3-10 still
4 of 4 with the shield around half. Count 1.7 / 2.1 / 2.8 / 3.5 (health as it was): ranks 1-2 fell to 2 of 4 at
2.8-3.5 (so they keep 1.3), ranks 3-10 stayed 4 of 4 even at 3.5 for the expected kit. The expected kit (the
stage-60 kit at the old prices) is simply far above these trials; the economy kit is the one that feels them.
Fights are longer now (rank 10: 164 -> 226 s).

## Element trials

Kit SIM_KIT=expect at the step's stage (10, 20, 30, 40, 50), Rook (Ion). Before: 12 runs a step (4 + 8).

| Step | count before -> after | Before: won, lowest shield (avg) | After |
|---|---|---|---|
| 1 (stage 10) | 1.2 | 12/12, 99% | unchanged: still a walk |
| 2 (stage 20) | 1.2 | 10/12, 37% | unchanged |
| 3 (stage 30) | 1.2 | 9/12, 26% | unchanged |
| 4 (stage 40) | 1.2 -> 2.4 | 12/12, 73% | 8/8, 45% (one fight to 0%) |
| 5 (stage 50) | 1.2 -> 2.6 | 12/12, 65% | 8/8, 31% (one fight to 0%) |

Tried: health x1.6 on every step: no change. Count 1.5 / 2.5 / 3.2 on every step: steps 2-3 became walls at 2.5
(4 of 6), step 1 stayed a walk even at 3.2 (the stage-10 kit is a Lv.20 hero: the first Trial ascends Rook early).
ETRIAL_COUNT is now one number per step (it was one for all); the simulator can set SIM_ETRIAL_COUNT / SIM_ETRIAL_HP.

## Today's Mission

All 14 scenarios, 3 fights each at stages 12, 28 and 46, SIM_KIT=expect: **126 of 126 won**. Lowest shield mostly
55-98%; Rush Hour (two waves as one) the hardest (shield 0% once at stage 28, hull 60%); Last Stand starts the hull
at 30% and never loses any of it (lowest 32-39%), so "keep half the hull" is met there too. The hero's lowest health
was 44% (Iron Sky, stage 12). Not changed (DAILY_HP 1.15).

## Not checked

- Nothing on a phone, nothing by hand. AUTO was not measured in any mode (human pilot only).
- Events (weekly), Elite and bounties: not measured.
- Expeditions 1-4 and 6-8 were measured once (8 attempts, seed 9000) and their dials did not change. The
  "day-by-day player" (REVIEW-expedition-retune) was not re-measured: OPEN_AT now holds him to the planned stage.
- Rank trials with the economy kit BEFORE the change (only after: 25 of 30).
- The coins and materials of each mode (Horde's extra milestones above are counted by hand, not in economy_check).
- Other heroes than Rook (elements other than Ion for the element trials).

## For Rudy

1. Today's Mission is won every time by a fair kit, steps one and two nearly always. Keep it a ritual, or make it
   bite (more bugs in the scenarios, like the trials now)?
2. Element trial step 1 is a walk for anyone who reaches it. Fine as the door into the ladder?
3. Horde now pays its milestones 25, 30, 35 (and 40 for a strong kit) that most players did not reach before:
   about 105 crystals, 3 Uncommon and maybe 1 Epic Keycard more, once in the whole game. OK? (Not yet in the
   economy check.)
4. Horde runs are now 6.5-9 minutes, short of the 9.2 / 12.4 minutes planned for stage-40 / stage-60 kits, and a
   better kit climbs only a little further (26 -> 34 waves). Accept that, or measure the gentler late variant
   (0.04 / 1.12 / 0.025 from wave 10) with more runs a cell and take it if it holds?
