# Horde and Boss Rush: fixes after the review (freeze item 5)

Five things the review found in "Horde and Boss Rush grow with you" (REVIEW-fz-modes.md). All five fixed.
No new art, no new text on the fight screen.

## What changed (plain English)

1. **Boss Rush no longer says NEW BEST for a run that only tied.** Your next run starts a lap under your best, so
   a run that merely matched the best skipped many rounds and always had the shorter time, and "won" on time.
   Now the time only decides between runs that started at the same round. More rounds is always a new best.
   "Best time" on the sheet is simply the time of your record run.
2. **"Survive 20 waves in Horde" means 20 waves again.** A strong player starts Horde further up (wave 11 at
   stage 60). The achievement used to count the wave number, so 9 waves of real fighting unlocked it. It now
   counts the waves you actually fought. Runs that start at wave 1 count exactly as before.
3. **Horde is no longer harder for stage 12-19 players.** Horde opens at stage 12, but every run was built at
   stage-20 strength (about 14% more bug health and fuller waves). Now nobody meets a scale above his own stage:
   below stage 20 you meet your own stage, as before this item; from stage 20 everyone meets the same scale.
4. **Veterans keep the "next prize" on the Modes cards.** After the update the boards start fresh, and the
   Horde / Boss Rush cards went back to first-timer text. Now they say "Prize at wave 50" / "Prize at round 36"
   with the progress bar, from the prizes you were already paid.

## Numbers (test pilot `balance_sim`, SIM_PILOT=human, SIM_KIT=expect, Rook, stage-15 kit, Horde, 3 runs each)

| Stage-15 kit | Waves reached | Minutes | Bugs killed |
|---|---|---|---|
| As reviewed (stage-20 scale) | 32.7 (37, 31, 30) | 10.0 | about 1,680 |
| After the fix (his own stage) | 31.3 (31, 31, 32) | 8.4 | about 1,270 |

Honest reading: the waves reached hardly moved (runs vary by about 6 waves). The stage-20 build sends more bugs,
and more bugs drop more gems, so he got more power cards and made up for the tougher bugs; the runs were longer.
The fix is about fairness, not the number: a new Horde player meets bugs of his own stage, his first prizes
(waves 5 and 10) are no harder than his campaign, and the run takes about as long as a stage.

## Checks and pictures

- SMOKE OK, with a new block at the end (`_check_fz_modes_fixes`). One old check was updated honestly: "wave 4 is
  the same for a stage-15 and a stage-60 player" is now "for a stage-20 and a stage-60 player" (below 20 he meets
  his own stage on purpose).
- Long check: MODES OK, 78 of 78.
- Pictures (session scratchpad, fz_caps/modesfx/): `modes_page_veteran.png` (a stage-60 veteran, fresh board:
  "Prize at round 36" and "Prize at wave 50" with bars), `rush_sheet_veteran.png` (FRESH START, old best 33,
  Start round 9). Nothing missing for Luna.
- Files: bossrush.gd (the best keeps its start round, "f"), horde.gd (scale_stage, record counts waves fought),
  battle.gd (3 one-line edits), modes.gd (the two cards), tools/dev/smoke.gd.

## Not checked

- No phone, no hand play. Only stage 15 was measured (not 12); 3 runs each.
- The Boss Rush tie rule was checked in smoke only, not seen on the end screen in a real run.
- A player who already earned "Hold the Line" keeps it (achievements are never taken back).

## Question for Rudy

None new. The three questions in REVIEW-fz-modes.md still stand.
