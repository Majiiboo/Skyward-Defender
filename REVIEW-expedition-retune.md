# Expedition re-tune, expeditions 1 to 12 (2026-12-02)

Whole expeditions played headless by the test player (`tools/dev/expedition_sim.gd`, Rook, the "human" pilot,
the "mixed" way: heals when hurt, takes an elite or champion only when healthy). About 400 attempts in all.
Changed: `runs.gd` (two tables of numbers), `tools/dev/expedition_sim.gd` (the kit the test player brings),
`tools/dev/smoke.gd` (one check moved, one new). Smoke prints SMOKE OK. **Nothing here was played on a phone.**
It follows `REVIEW-expedition-balance-2.md` (read its "addendum" for what was there before).

## The short version

- **The Expedition now opens after stage 15** (Rudy's change today; it was stage 5). So a player meets
  expedition 1 with a stage-16 hero at the least, not a stage-6 one. The test player still brought the old
  stage-6 kit. I moved his kit to where a player really is (below), and measured again.
- **With the real kit, expeditions 1 to 9 were a walk**: won 8 of 8 almost everywhere, hardly a life lost,
  winners ending at about 90% health. **Expedition 10 was the spike** (won 3 of 8): its board table was about
  three times steeper than 9's and 11's.
- **Now it is a climb**: 1 to 3 won about 15 times in 16, sliding to about 60% at 8 and 9, about half to two
  thirds at 10 and 11, and 12 the hardest (about a third). No expedition jumps over the one before.
- I tuned only the difficulty numbers of each expedition (which stage's toughness it borrows, and how much
  harder each board is than the first). Enemy stats, cards, bosses, lives and the Enraged pack are untouched.

## The kit a player brings (the assumption everything rests on)

The test player is given what a sensible player owns on reaching a campaign stage (balance_sim's "auto kit",
at today's prices). Which stage, for which expedition:

| Expedition | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Campaign stage, before | 6 | 9 | 13 | 17 | 21 | 26 | 31 | 36 | 41 | 46 | 51 | 55 |
| Campaign stage, now | 16 | 20 | 24 | 27 | 31 | 35 | 38 | 42 | 46 | 50 | 54 | 58 |

Expedition 1 opens after stage 15; the next one a day after each win. I spread the twelve evenly from stage 16
to 58 (about one expedition every three or four campaign stages). **This is a guess**: a player who rushes
the ladder meets them weaker, one who waits meets them stronger. At stage 16 that kit is a level-13 hero
with a level-6 weapon; at stage 50 level 29, weapon 15; at stage 58 hardly more (level 30, weapon 16: he is saving
for his next Ascend), which is part of why expedition 12 is the hardest.

## Before and after

Before = today's game, the new kit, 8 attempts each on one seed set (11 and 12: 16, two seed sets).
After = the final numbers, 16 attempts each on two OTHER seed sets (9000 and 13000).
"Lives lost" = the average over all attempts (3 lives; losing the third ends the attempt).

| Expedition | Won before | Won after | Lives lost, before / after | Winners end, after (hero / shield) | Where the lost attempts ended, after |
|---|---|---|---|---|---|
| 1 | 8 of 8 | 15 of 16 (94%) | 0.0 / 0.4 | 81% / 77% | board 3 boss |
| 2 | 8 of 8 | 15 of 16 (94%) | 0.0 / 0.2 | 91% / 83% | board 2 boss |
| 3 | 8 of 8 | 15 of 16 (94%) | 0.0 / 0.3 | 90% / 81% | board 3 boss |
| 4 | 8 of 8 | 13 of 16 (81%) | 0.0 / 0.9 | 85% / 89% | boards 3-4: 2 bosses, an elite |
| 5 | 8 of 8 | 12 of 16 (75%) | 0.2 / 1.1 | 70% / 84% | boards 2-4: 2 bosses, 2 fights |
| 6 | 8 of 8 | 12 of 16 (75%) | 0.2 / 1.2 | 80% / 80% | boards 2 and 4: 3 bosses, a fight |
| 7 | 8 of 8 | 11 of 16 (69%) | 0.1 / 1.2 | 78% / 83% | boards 2 and 4: 3 bosses, 2 fights |
| 8 | 6 of 8 | 10 of 16 (62%) | 1.1 / 1.3 | 80% / 84% | boards 2-3: 3 bosses, an elite, 2 fights |
| 9 | 8 of 8 | 9 of 16 (56%) | 0.1 / 1.5 | 74% / 99% | boards 2-5, spread: 3 bosses, an elite, 3 fights |
| 10 | **3 of 8** | 11 of 16 (69%) | 2.0 / 1.3 | 78% / 89% | boards 2-5: 3 bosses, 2 fights |
| 11 | 9 of 16 | 9 of 16 (56%) (not changed) | 1.5 / 1.6 | 72% / 99% | boards 2-5, spread |
| 12 | 7 of 16 | 5 of 16 (31%) | 2.1 / 2.3 | 78% / 100% | every board, mostly elites and fights |

- **The climb**: 94, 94, 94, 81, 75, 75, 69, 62, 56, 69, 56, 31. Smooth from 1 to 9; 10 is now a little
  EASIER than 9 (a dip, not a spike: the fair hero ascends between them and is much stronger at 10's kit).
- **Where runs die**: never on board 1 from expedition 2 to 11 (12: one in eleven). Mostly at a board's
  final platform (its boss) or at an ordinary fight on board 2 or 3. No single platform type ends most attempts.
- **Lives**: from expedition 5 on a typical attempt loses one life; at 12 most attempts use all three.
- **Winners still end healthy** (about 70-90% hero, 80-100% shield). The previous review saw the same: the
  base is what ends attempts, so making winners end lower costs wins.

## Expedition 12, honestly

12 sits at about a third, under the "late ones a real challenge but finishable" aim of about 40%. I eased it
twice (board table and one difficulty stage down); on these two seed sets it stayed at 5 of 16 both times,
and before any easing it was 1 of 8 and 3 of 8 on them, but 7 of 16 on the other two seed sets. The seed (which
families, which board shapes) matters more there than the dial. **Finishable by a well-levelled player**:
yes, but a coin toss weighted against him. If it should be easier, `DIFF[11]` 34 to 33 is the next step
(not measured).

## What I changed

`runs.gd`:

| Dial | Was | Now | What it does |
|---|---|---|---|
| `DIFF` (the campaign stage whose toughness an expedition borrows: bug counts, speed, hits) | 5, 8, 11, 15, 21, 23, 25, 28, 30, 31, 33, 35 | 11, 15, 19, 20, 24, 26, 27, 29, 30, 32, 33, 34 | The first eight a few stages up (the kit is ten stages stronger now); 9 a stage down (the fair hero is weakest there, just before he ascends); 10 a stage up; 12 a stage down |
| `STAGE_UPS` (bug health of each board against the first, one row an expedition) | 1-3: x2.2-2.5 / x4.6-5.5; 4: 2.5 / 5.5 / 10.5; 5-8: 3.2-3.4 / 8.5-9.5 / 20-23; 9: 2.8 / 6.7 / 14 / 25; **10: 5.2 / 16 / 36 / 66**; 11: 4.3 / 12.2 / 27.5 / 51; 12: 4.6 / 13.2 / 31 / 58 | 1: 2.8 / 5.8; 2: 4 / 8.8; 3: 5.8 / 14.5; 4: 4.8 / 11 / 22; 5-8: 4.5-5.1 / 12-14.2 / 28-34.5; 9: 4.8 / 11.5 / 24 / 42; 10: 4.8 / 13 / 28.5 / 53; 11 unchanged; 12: 4 / 11 / 25 / 45 | Later boards harder for 1-9, 10 brought into line with 9 and 11, 12 eased |

Board 1 of every expedition is as it was (x1). Bosses do not follow the table (their own `BOSS_STEP` rule),
so their lives did not change.

`tools/dev/expedition_sim.gd`: `FAIR_STAGE` (the kit table above). `tools/dev/smoke.gd`: the check "expedition 1
starts at difficulty 5 to 10" is now "8 to the stage the mode opens at (15)"; a NEW check: on any board, an
expedition's bug health may be at most twice the one before's (the old expedition 10 was x2.2 on its board 2 and
x2.8 on its board 3, so the check would have caught it).

## Not checked

1. **One hero (Rook), one way of choosing (mixed), the "human" test player.** AUTO and the other eleven heroes
   not measured; nor the "safe" and "bold" ways; nor an under-levelled kit (the previous review's open point:
   where an under-levelled player fails).
2. **16 attempts a cell**: each figure can be two or three wins either way. 10 above 9 and 12 at 31% may partly be
   noise; tuning rounds used seed sets 1000 and 5000, the "after" column two others.
3. **The kit table is a guess** (above). If players reach expedition 10 nearer stage 46 than 50, 10 gets harder.
4. Today's campaign changes (one enemy family a planet, power cards in five levels, base themes): the Expedition
   rolls its own families and builds its own waves (`Runs.fight_waves`, `Runs.runner_kind`), so the family
   change does not reach it; the card and base changes reach it only through the real fight code, which the
   test player plays, so they are in these numbers.
5. Fights still last about a minute; whole attempts take 8 to 25 minutes of fighting (1 is about 8, 12 about 20).
6. Past expedition 12 (the last row and `LATE_HP`) not played.

## Running it again

As in the earlier reviews, plus: each sweep process needs its own `APPDATA` folder (two processes on one save
corrupt each other). `EXP_KIT_STAGE` overrides the kit, `EXP_DIFF` the whole DIFF table, `EXP_UP` one board row for
the whole sweep (so run one expedition a process to try a row per expedition).
