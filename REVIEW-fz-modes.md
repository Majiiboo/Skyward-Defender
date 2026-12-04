# Horde and Boss Rush that grow with you (freeze item 5)

LONGEVITY-MAP.md item 5. Built 2026-12-04 in its own branch. No new art, no new text on the fight screen.

## What was wrong

Both modes built their bugs from **your own best stage**. A better kit met tougher bugs, so the climb stayed flat:
a stage-60 player got about as far as a stage-20 player. The Home goal line ended on "Beat your best in Horde",
a mode that did not grow.

## What changed (plain English)

1. **One scale for everyone.** Horde is now always built at stage-20 strength, Boss Rush at stage-21 strength
   (the stage where each one opens). Wave 30 is equally hard for every player. **Your kit decides how high you
   get**, so every level, star and weapon step now shows up as more waves, also after stage 60.
   Your planet, your pay and how hard a bug hits stay your own stage's.
2. **Horde shows the families you have met, in turns.** Twenty waves each, the same order as its bosses
   (Hive first, then Scrap, ...). Before, you only saw your current planet's bugs.
3. **A start that fits your kit.** A strong player no longer wades through waves he kills in a blink.
   The run starts at a milestone where the bugs are still easier than your own campaign bugs
   (a stage-60 player starts Horde at wave 11, Boss Rush at round 9). Your best record can lift the start a
   little more (Horde: 30 waves under your best, at most 10 waves higher; Boss Rush: one lap under your best).
   The wave number is the true one, so records and prizes count it. Coins and barrels count only the waves you
   actually fought. The sheet shows a new tile: **Start wave / Start round**.
4. **Prizes that keep coming.** The prize ladders never end. Horde from wave 40 now also pays a
   **Recruit Beacon every 10 waves and a Hero Core every 20** (the things a stage-60 player is short of).
   Boss Rush already paid a Hero Core and a beacon at every prize; unchanged.
5. **Records, honestly.** Old bests were set against bugs of your own stage, so they cannot be compared with the
   new scale. The board starts fresh: the sheet says **FRESH START** with "old best: wave 33" under it until you
   play once. Prizes you were already paid are **not** paid again. Achievements and "have you played it" keep
   reading your old all-time number, which is never lowered.
6. **Home goal line never ends on a dead end.** When everything else is done it now says, in this order:
   "Your Expedition is waiting" / "Expedition 13 is open", then "Boss Rush: a prize at round 36" or
   "Horde: a prize at wave 55" (the two take turns by day). Heat goes in front of these when it lands.

## Numbers (the game's test pilot, `balance_sim`, SIM_PILOT=human, SIM_KIT=expect; Rook)

"Post-60" = the stage-60 kit plus 30 more stages' worth of income (Lv.50, 5 stars, weapon 30, buildings 10).

**Horde, wave reached on a first run (minutes of fighting)**

| Kit | Before (3-4 runs) | After (4 runs) |
|---|---|---|
| Stage 20 | 31.0 (9.5 min) | 30.3 (8.7 min) |
| Stage 40 | 30.7 (6.9 min) | **43.8** (12.0 min) |
| Stage 60 | 33.3 (8.1 min) | **48.5** (11.1 min) |
| Post-60 | 44.3 (11.4 min) | **59.5** (14.2 min) |

**Boss Rush, round reached (minutes)**

| Kit | Before | After |
|---|---|---|
| Stage 22 | 21.7 (8.7 min) | 22.0 (8.1 min) |
| Stage 40 | 25.0 (9.6 min) | **28.8** (10.9 min) |
| Stage 60 | 27.0 (11.2 min) | **33.3** (11.2 min) |
| Post-60 | 33.8 (14.9 min) | **39.3** (15.0 min) |

So the climb now rises with the kit at every stage of the game, and the stage-20 player sees the same mode as before.

**Second runs (a best already on the board).** First try: start 20 waves under the best. Too deep: a run starts with
no power cards, and a stage-40 kit starting at wave 21 fell within 1-7 waves (4 of 4 runs); the post-60 kit starting
at wave 41 fell early in 3 of 4. So the start now sits 30 under the best and at most 10 waves above the stage's own
start. Re-measured (4 runs each): stage-40 kit with a best of 44 starts at wave 11 and reaches 38.5 (9.1 min);
stage-60 kit with a best of 48 starts at wave 16 and reaches 48.0 (9.8 min); post-60 kit with a best of 60 starts at
wave 21 and reaches 64.8 (14.8 min). No run fell in its first waves any more.
Boss Rush second runs from a lap under the best: stage-60 kit from round 21 reached 31.8 (9.3 min, first run 33.3);
post-60 kit from round 25 reached 37.5 (12.5 min, first run 39.3). Kept.

**Coins a run.** Horde first runs are longer for strong kits, so a run pays more (stage-40 kit about 6,900 coins
against 4,600 before; stage-60 about 7,900 against 6,300; post-60 about 12,400 against 9,200), but per minute it is
the same or a little lower. Boss Rush pays the same per round; strong kits fight more rounds.
The open question "Horde pays about 3x a stage" (REVIEW-realistic-modes.md) is untouched: that is the big balance pass.

## Checks and pictures

- SMOKE OK, with a new block at the end (`_check_fz_modes`: one scale, family turns, starts, old bests, late prizes,
  Boss Rush coins for rounds fought, the goal line). Long check: MODES OK, 78 of 78.
- Pictures (in the session scratchpad, fz_caps/modes/): `horde_sheet_old.png` (FRESH START, old best: wave 33,
  Start wave 11), `horde_sheet_new.png` (WAVE 52, Start wave 21, the wave-40 prize with beacon and Hero Core),
  `rush_sheet_old.png`, `rush_sheet_new.png`, `modes_page_new.png`. Nothing missing for Luna: the prize track
  uses the existing beacon and Hero Core icons.
- Files: horde.gd, bossrush.gd, goals.gd, modes.gd (sheets), unlocks.gd (one line), battle.gd (one new block
  "HORDE AND BOSS RUSH GROW WITH YOU" + 6 small edits), tools/balance_sim.gd (SIM_HORDE_BEST, SIM_RUSH_BEST and
  the scale dials), tools/dev/smoke.gd.

## Not checked

- No phone, no hand play. Only the test pilot, Rook, 3-4 runs a cell (runs vary by about +-6 waves).
- AUTO not measured in these modes (nothing in this change treats AUTO differently).
- Bug **hits** still follow your own stage (a stage-60 player's bugs hit the hero up to a third harder than a
  stage-20 player's at the same wave). The hero almost never falls in these modes (the base does), so I left it.
- The economy check (tools/dev/economy_check.gd) does not count Horde; the new late prizes (beacons, Hero Cores from
  wave 40) are not in it. A stage-60 kit reaches wave 40-50 on its first runs: about 2 beacons and 1 Hero Core once.
- Other heroes than Rook, and how other builders' Heat will sit with these modes.

## Questions for Rudy

1. Old Horde and Boss Rush bests: I started the boards fresh and show the old best small under "FRESH START".
   OK, or would you rather keep the old number as the best (it is a little unfair either way)?
2. First runs of strong kits last 11-15 minutes (from the second run on they are shorter). Fine, or start them higher?
3. Horde's late prizes (a beacon every 10 waves, a Hero Core every 20, from wave 40): too much, too little?

## Fixed after review (2026-12-04; REVIEW-fz-modesfx.md)

1. **Boss Rush "NEW BEST" on a tie (findings 1 and 4).** The start now rises with the best, so a rerun that only
   tied the best from a later round always had the shorter time and won the tie. The best now remembers the round it
   started at ("f"), and the time breaks a tie only between runs from the same start. More rounds is still a new
   best from any start. "Best time" on the sheet is the time of that one record run.
2. **"Survive 20 waves in Horde" (finding 2).** The all-time number the achievement reads now counts the waves a run
   actually fought (a run from wave 11 to 20 counts 10). Runs from wave 1 count as before. The best on the new scale
   (the sheet, the start) still counts the true wave number.
3. **Horde too hard for stages 12-19 (finding 3).** Horde opens at stage 12, but every run was built at stage 20.
   Now the scale is never above the player's own stage (Horde.scale_stage): below stage 20 he meets his own stage
   (its wave list and bug health), as before this item; from stage 20 everyone meets the one scale. The same guard
   is on Boss Rush in battle.gd (it opens at 21 = its scale, so nothing changes there today).
4. **Veterans' Modes cards (finding 5).** When prizes were already paid but the new board is still empty, the Horde
   and Boss Rush cards now say "Prize at wave 50" / "Prize at round 36" with the bar, not first-timer text.
