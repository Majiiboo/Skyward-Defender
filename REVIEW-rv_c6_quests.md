# REVIEW of c6_quests (second look): no two daily quests of the same kind

10 Dec 2026. Decision 10.j (DESIGN-DECISIONS.md 0.10; the finding is AUDIT-au_store.md number 5). Branch
`review-c6_quests` = main + the builder's branch `worktree-wf_d2d717c9-56d-2` + this review. Not merged into main,
not pushed, no APK. Nothing was seen in the game or on a phone.

**Verdict: good to merge.**

**Effect on difficulty, in one sentence:** none: no fight number changed, and a player who finishes all eight
quests every day earns the same coins and crystals as before and 1 to 2 pilot XP a day less (under 1%).

## What the builder changed (checked line by line against main)

Six files: progress.gd (the deal only), tools/dev/quests_deal_sim.gd (new), tools/dev/smoke.gd (checks at the end),
REVIEW-c6_quests.md, BALANCE.md (one line), one .uid file. No locked file was touched (quests.gd included).

- The table of the fourteen daily tasks (texts, goals, rewards), the six new-player tasks, "eight a day", the
  all-done bonus (200 coins, 10 crystals), the Keycard on the third claim and the weekly track are **word for word
  as on main**. A smoke check now holds the table's sums (coins 825, pilot XP 585, crystals 8, goals 886).
- Only the draw changed: a day holds one task of each kind (kind = the thing counted), with the chances set so the
  day pays the same.
- A day already dealt stays as dealt; the new rule starts at the next deal.

## What this review changed

1. **A small fault in a case no save has today.** If one day the list had more than eight tasks but fewer than
   eight kinds, the extra tasks were all taken from the kind with the most tasks left: three of one kind and one of
   another where two and two were possible. The task said "repeat as little as possible", so the extra tasks now go
   to the kind dealt least so far. It changes nothing for any save today (every list past stage 5 has 11 or 12
   kinds).
2. The deal can now be handed a list directly (`Progress.deal_from`), so that case could be tested at all. The
   builder had written it but never run it.
3. A second measuring tool, tools/dev/rv_quests_deal.gd, that does not reuse the builder's: it works the pay out
   by arithmetic as well as by dealing, tries odd lists, and plays a dealt day through a real save file.
4. Smoke checks "rv_c6_quests:" at the end of tools/dev/smoke.gd.

## The numbers, measured again

A full day's eight task rewards, average. The all-done bonus and the Keycard are the same every day and left out.

**By arithmetic (each task's chance times its reward: no luck in it)**

| Save | | Before | After | Change |
|---|---|---|---|---|
| New player (stage 1 to 5, 6 tasks) | coins / XP / crystals | 360 / 350 / 0 | 360 / 350 / 0 | none |
| Stage 6 to 13 (13 tasks) | coins | 483.08 | 483.08 | none |
| | pilot XP | 360.00 | 357.69 | -0.64% |
| | crystals | 3.69 | 3.69 | none |
| Forge open (14 tasks) | coins | 471.43 | 471.43 | none |
| | pilot XP | 334.29 | 332.86 | -0.43% |
| | crystals | 4.57 | 4.57 | none |

**By dealing 1,000 days (as the task asked), the builder's tool, run again by me:** the same figures as his report,
to the digit (early 360 -> 360; mid coins 483.7 -> 482.7, XP 363.1 -> 358.9, crystals 3.59 -> 3.62; rich coins
470.9 -> 469.8, XP 334.3 -> 333.8, crystals 4.56 -> 4.47).

**By dealing 300,000 days with my tool (three different starting days)**

| Save | | Before | After | Change |
|---|---|---|---|---|
| Stage 7 | coins | 482.83 | 483.06 | +0.05% |
| | pilot XP | 359.80 | 357.67 | -0.59% |
| | crystals | 3.69 | 3.69 | 0 |
| Stage 40 | coins | 471.55 | 471.26 | -0.06% |
| | pilot XP | 334.00 | 332.78 | -0.36% |
| | crystals | 4.59 | 4.57 | -0.4% |

| Days with two quests of one kind | Before | After |
|---|---|---|
| New player | every day | every day |
| Stage 7 | 62% | none in 300,000 |
| Stage 40 | 55% | none in 300,000 |

Each task's share of days matched its intended chance to within 0.34 of a point. No task twice on a day, never
fewer than eight, and the same day always deals the same quests (0 wrong in 300,000 days for each save).

### Where my figures differ from the builder's

- **Rich save, pilot XP.** He reports -0.3% (100,000 days) and -0.1% (1,000 days). The true figure is **-0.43%**
  (334.29 -> 332.86, 1.4 XP a day): arithmetic is right, his runs carried luck. Still under 1%.
- **Rich save, crystals.** He calls the 4.59 -> 4.56 drop "sampling luck: the chance is unchanged". The chance IS
  unchanged, but it is not all luck: the OLD draw, over any long stretch of real days, paid about 4.59 crystals a
  day where arithmetic says 4.57 (its random pick leaned a hair). The new draw pays the 4.57. So the honest change
  is about **-0.02 crystals a day, one crystal in about fifty days**. Too small to act on; said here so the number
  is not a surprise later.

## Old saves, fresh saves, heroes

| Tried | Result |
|---|---|
| Fresh save (no keys in it at all, stage 1) | six tasks, dealt exactly as before |
| Stage 5 (Base open, still the new player's list) | six tasks, as before |
| Stage 7 | 13 tasks, 11 kinds, no twins |
| Old save at stage 9 with the Forge kept open from the old unlock table | 14 tasks, no twins |
| Old save at stage 9 from before the "kept open" list existed | 14 tasks, no twins |
| A save file with today's day already dealt, twins and one claim in it | shown as dealt; claiming the twin paid its own 80 coins and 80 XP; a third claim went through |
| The same save one day later | dealt by the new rule, eight kinds |
| A five-quest day dealt before the 2 Dec update | stays five |
| A day dealt while the phone's clock was ahead | not dealt again |
| Lists no save has (12 tasks in 10 kinds; 11 in 6; 9 in 2; 9 in 3; 10 and 20 singles; 9 in 8) | always eight different tasks, every kind in, the fewest repeats possible |

Heroes and weapon levels: the deal reads only the stage reached and which pages are open. It reads no hero, no
weapon and no level, so the 18 heroes and the in-between weapon levels cannot change it; nothing to try there.

## Checks run

- SMOKE OK (0 failures), with the builder's "c6_quests:" checks and the new "rv_c6_quests:" ones.
- The long check, alone in save folder rv_c6_quests: MODES OK, 78 of 78 cases passed.
- tools/dev/rv_quests_deal.gd: ALL GOOD at 1,000 and at 100,000 days a start.

## NOT checked

- The Quests page was not opened, in the game or on a phone. It reads the same list of ids as before; only which
  ids are in it changed.
- tools/dev/economy_check.gd still deals its test days with its own copy of the old draw (it already ignored
  which pages are open). Its income differs from the game's by the figures above, under 1%. Not changed, not re-run.
- In the case no save has today (fewer kinds than slots), the day's PAY is not held level (one made-up list paid
  356 coins where the old draw paid 320). Only "fewest repeats" is kept there. It would need a look if the task
  list is ever cut down.

## Questions for Rudy

1. **The new player (before stage 6) still sees both pairs every day.** His list has six tasks in four kinds and
   all six are dealt, so the picture in the audit ("Destroy 120" beside "Destroy 40") is exactly what he still gets
   on his first days. The builder's three options stand (leave it; four quests for less pay; add two simple tasks
   such as "Collect 80 gems" and "Fight for 10 minutes" to his list). I agree with adding two tasks: it is the only
   option that removes the twins for him without cutting his pay. It changes what a new player is paid (six
   quests' worth becomes six different ones), so it needs your yes.
2. **A "Destroy" quest still sits beside "Shoot down 10 Divers" or "Destroy 15 Spitters" on about nine days in
   ten** (measured: 88% of days on a rich save, 92% at stage 7). They count different things, so by the rule as
   built they are different kinds. If they read as twins to you, say so: with Divers and Spitters folded into
   Destroy there are ten kinds for eight quests, which still works.
3. Every day now has exactly one Destroy quest and one Clear-stages quest (before: none, one or both). That is
   what keeps the coins level. Fine as a daily backbone?
