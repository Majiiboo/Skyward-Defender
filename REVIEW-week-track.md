# The Week track rebuilt (Quests > Daily > Week), 2026-12-05

Rudy decided on 5 Dec: **10 weekly goals and 5 chests on a straight track.** This is that build.

## What changed, in plain words

**Before:** six weekly goals, a box at the top ("This week / Any day counts" with a ring), then a "WEEK PRIZES"
card with three chests. The chest with three rewards wrapped onto two lines and sat higher than the others.

**After:** one card on top, then the goal tiles as before.
- Top line: **"Week prizes · 5 / 10"** on the left, **"New week in 1 d 4 h"** on the right.
- Under it, ONE straight bar with a small notch for each of the ten goals. It fills up to the goals you have claimed.
- Five chests sit ON the bar at goals 2, 4, 6, 8 and 10. Each is a little bigger than the one before. They are all
  centred on the same line, whatever they hold.
- Under each chest, what it holds on ONE line (small picture + number, e.g. "1.5k" coins).
- A chest your finished-but-unclaimed goals will open has a soft gold glow behind it and gives a small shake now and
  then. A paid chest shows the open picture and a green tick, its rewards faded.
- When you claim a goal, the bar slides to the next notch and its end flashes once.
- When two or more goals are ready, a gold "Claim all · n" button sits under the bar (the only gold button; the
  goal tiles' own Claim buttons turn to outlines, as on the Today page).
- All ten done: the bar turns gold, every chest has its tick, the top line says "Week done · 10 / 10" until Monday.
- The "This week / Any day counts" box is gone. The hint that opens the first time says it instead.
- Battery saver or the phone's "Remove animations": no shake, no slide, no flash (the bar just shows where it is).

## The ten goals

| # | Goal | Counts | Note |
|---|------|--------|------|
| 1 | Finish 14 daily quests | daily quests claimed | as before |
| 2 | Win 10 fights | wins | was 12 |
| 3 | Destroy 800 enemies | kills | was 1,000 |
| 4 | Defeat 3 bosses or mini-bosses | boss kills | was 4 |
| 5 | Fight 45 minutes | fight time | was 60 |
| 6 | Buy 8 upgrades | upgrades | was 10 |
| 7 | **Open 5 supply pods** | pods opened (Store, Home, prize pods) | new |
| 8 | **Upgrade the base 3 times** | base buildings built or levelled | new |
| 9 | **Play 3 fights in Modes** | Horde, Boss Rush, Expedition, Trials, Today's Mission, event, bounty, Elite | new; needs Today's Mission open (stage 7 cleared) |
| 10 | **Merge or craft 3 times** | Forge merges and crafts | new; needs the Forge (stage 11 cleared) |

The old six were made a little easier so all ten fit in about 4-5 good days.

**No impossible goal.** The week opens at stage 6. A player whose Modes or Forge are still shut gets a stand-in for
that goal for the whole week: "Win 3 fights with 3 stars" instead of the Modes goal, "Pick 40 power cards" instead of
the Forge goal. The choice is made when the week starts, so a goal never changes under you mid-week.

New counters: a fight in Modes now counts (`mode_fights`); a pod now counts itself wherever it opens (before, only
the Store counted pods; Home's pod button did not).

## The five chests

| Chest | At | Holds |
|-------|----|-------|
| 1 | 2 goals | 600 coins + 5 crystals |
| 2 | 4 goals | 1 Uncommon Keycard + 2 Suit Patches |
| 3 | 6 goals | 1,500 coins + 5 crystals |
| 4 | 8 goals | 1 Uncommon Keycard + 1 Servo Joint |
| 5 | 10 goals | **1 Epic Keycard** + 10 crystals |

**There is no Rare Keycard in the game** (only Uncommon `key_u` and Epic `key_e`). So chest 4 holds an Uncommon
Keycard and a hero part, and the big last chest holds the Epic Keycard.

## Before / after totals (a full week)

| | Before (6 goals + 3 steps) | After (10 goals + 5 chests) |
|---|---|---|
| Coins | 6 x 250 + 600 + 1,500 = **3,600** | 10 x 150 + 600 + 1,500 = **3,600** |
| Pilot XP | 6 x 150 = **900** | 10 x 90 = **900** |
| Crystals | 5 + 5 + 10 = **20** | 5 + 5 + 10 = **20** |
| Uncommon Keycards | **2** | **2** |
| Suit Patches | **2** | **2** |
| Servo Joint | 0 | **1** (new) |
| Epic Keycard | 0 | **1** (new) |
| Season XP (20 a goal) | 120 | 200 |

So the week pays the same coins, XP, crystals and Uncommon keys; the two new chests add one Servo Joint and one
Epic Keycard. **Watch the Epic Keycard:** Epic pods are "earned only"; one a week for finishing all ten is the
biggest change here. If it is too much, swap it for 2 Uncommon Keycards (one line in progress.gd).

Every number is a dial for the balance pass, all in progress.gd: `WEEKLY_PAY` (each goal), `WEEKLY` (goal sizes),
`WEEKLY_LADDER` (chests), `WEEKLY_FROM` (stage 6).

## Old saves

A save in the middle of an old six-goal week carries over in place: claims are kept under the new names
(w_win12 -> w_win10 and so on), the four new goals count from the moment of the update, and chests already paid stay
paid (the old steps were at 2 / 4 / 6, the same places as the new first three chests). Nothing pays twice. Checked in
smoke with an old save holding all six claims and three paid steps: 10 goals, 6 claimed, nothing to claim again, the
8th claim pays chest 4 once.

## Checked

- SMOKE OK (0 failures), with a new check `_check_week_track` in tools/dev/smoke.gd: ten goals, stand-ins at stage 6,
  totals, chests at 2/4/6/8/10, the old-save carry-over, the two new counters, and the look (5 chests centred on one
  line, every reward on one line inside the card, nothing overlapping, chests growing, no "This week" box, one gold
  button at most). The older checks were updated for the new names.
- Captures at 480 x 960, looked at: mid-week (5 of 10, two ready, chest 3 glowing, Claim all) and all done (gold bar,
  five ticks). Nothing wraps, chests level, readable.

## Not checked

- On a phone (the shake and the bar slide were not watched moving; captures are still pictures).
- That a fight in every mode really reaches the new counter in play (the code passes it from the one end-of-fight
  write all modes use; checked in smoke through Progress.record_run_in, not by playing each mode).
- Whether ten goals fit in 4-5 days for a real player (not simulated).
- The motion lint said one count in quests.gd went down; the ratchet file was not lowered.

## Files

progress.gd (goals, chests, carry-over, counters), quests.gd (the track card), store.gd (pods count themselves),
battle.gd (a fight in Modes is marked), sources.gd (stand-in goals listed), hints.gd and whats_new.gd (wording),
tools/dev/smoke.gd.
