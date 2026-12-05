# Overnight fixes: modes (5 Dec 2026)

Six bugs in the modes (Heat, Expedition 1, Boss Rush, Horde) that reviewers found and checked against the code.
All six are fixed. No balance number was changed. Pictures of the fixed screens are in the scratchpad folder
`ov_caps/fixed/` (`heat_goal_sheet.png`, `exp1_deadend.png`).

## 1. Heat bugs were tougher than the sheet said
- **What was wrong:** the Heat sheet says "Like stage N", but on planets 1 to 3 the bugs had more health than stage N.
  Two of the game's early-stage health settings were still read from the planet's own low stage. Planet 1 was
  about 1.5 times tougher than the label, planet 2 between 1.1 and 1.3 times, and planet 3 up to 5% tougher.
- **What now:** Heat health uses every stage setting of the "like stage", the same way Horde and Boss Rush
  already did. "Like stage 70" now has exactly stage 70's health. Planets 4 to 6 do not change.
  Planet 1 at Heat 10 for a player who has beaten stage 60: health x8.7 before, x5.7 now (against plain stage 10).
- **Note:** planet-1 Heat is now easier than it was. The planet-1 numbers in REVIEW-fz-heat.md were measured
  with the old, wrong health, so the big balance pass should measure Heat again.

## 2. Home's "Heat N is open" line could never be finished
- **What was wrong:** tapping the line only selected the planet's boss stage on Home. PLAY then fought at the Heat
  already picked (a step already cleared, or no Heat at all), so the line stayed on Home.
- **What now:** tapping it opens the Campaign map on that planet with its Heat sheet already open, and + is ready for
  the step the line names. One tap on + and PLAY fights that step. The sheet opens after the map has faded in, so
  the blurred map shows behind it.

## 3. Heat 10 could put about twice as many bugs on screen as any fight we tested
- **What was wrong:** Heat raised the field limit (the number of bugs on screen before the next group waits) three
  times over: from about 69 at stage 60 to about 131.
- **What now:** under Heat the field limit stops at the stage-60 limit (69). Every Heat bug still comes, with the
  same health and pay. They only wait in line when the screen is full.
- **Measured on the PC (headless, stage 60, a weak kit):** plain stage 60 had at most 45 bugs at once. Heat 10 had
  at most 75 (a group can arrive just under the limit). The frame time on the PC was the same for both.

## 4. Expedition 1: a run left on a dead-end stone could only be abandoned
- **What was wrong:** the new painted map of Expedition 1 has no stepping stones and no Retreat button. A run saved
  on a dead-end stone by the older floating board opened with nothing to tap, and the only way out was Abandon.
- **What now:** when the painted map opens on such a run, the hero goes back to the stop he left. It is free,
  because this map has no retreats to spend. It happens once and is saved.

## 5. Boss Rush and Horde said NEW BEST for a run that fought nothing
- **What was wrong:** strong players start further up the ladder. Falling in that very first round still counted as
  a new best and paid the milestones that were skipped.
- **What now:** a run has to clear at least one round or wave of its own to set a best, show NEW BEST or pay a
  milestone. The skipped milestones are still paid, by the first run that clears a round. The Horde end card's
  "BEST" now shows the best that is saved. A run that starts at round 1 works as before.

## 6. Expedition 1: the mist jumped sideways after the map had rested
- **What was wrong:** the mist moved with the clock, but the map stops drawing after 8 seconds without a touch. On
  the next touch the mist jumped by the time that had passed (about 360 px after a minute).
- **What now:** the mist only moves while the map is being drawn. After a rest it carries on from where it stopped.

## Checks
- Smoke prints SMOKE OK, with a new "overnight modes" block (a check for each fix).
- The long modes check (every way into a fight, played to the end) passed: MODES OK, 78 of 78.

## Not checked
- None of this was tried on a phone. That includes Heat 10's frame rate with up to 75 bugs: the PC numbers are a
  guide only.
- The mist (fix 6) was checked in the code, not watched moving on screen.
- No real old save on a dead end (fix 4) was available. The test made one the way the old board did.
