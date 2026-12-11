# REVIEW c6_quests: no two daily quests of the same kind on one day

10 Dec 2026. Decision 10.j (DESIGN-DECISIONS.md 0.10; the finding is AUDIT-au_store.md number 5). Branch
`worktree-wf_d2d717c9-56d-2`, built on dev486. Not merged, not pushed, no APK. Nothing here was seen on a phone.

## What changed, in plain words

Until now the day's eight quests were pulled at random out of the open list. The list has two "Destroy" tasks
(40 and 120 enemies) and two "Clear stages" tasks (2 and 5), so more than half of all days showed a pair of
near-twins side by side.

Now a day holds **one task of each kind**. A "kind" is the thing the task counts: enemies destroyed, stages
cleared, gems, power cards, Divers, Spitters, 3-star wins, minutes fought, bosses, upgrades bought, base buildings,
Forge merges. Twelve kinds, eight quests a day.

- Every day now has exactly one Destroy task and exactly one Clear-stages task (before, a day had none, one or
  both of each).
- The other six quests come from the ten single tasks.
- No reward, no goal, no text was changed. Still eight quests, the same all-done bonus (200 coins, 10 crystals),
  the same Keycard on the third claim. The weekly track is untouched.
- A day already dealt in a save stays exactly as it is, twins and claims included. The rule starts with the next
  day's deal.
- The Quests page (quests.gd) was not touched.

### Why the chances are not simply "equal"

A day without twins pays differently unless the chances are set with care (the big Destroy and Clear tasks pay the
most coins; three single tasks are the only ones that pay crystals). So the deal works its chances out from the
tasks that are open:

| Task | Dealt before | Dealt now (everything open) |
|---|---|---|
| Destroy 40 enemies | 57% of days | 44% |
| Destroy 120 enemies | 57% | 56% |
| Clear 2 stages | 57% | 44% |
| Clear 5 stages | 57% | 56% |
| The three crystal tasks (3-star win, boss, Forge merge) | 57% | 57% (kept) |
| The seven other single tasks | 57% | 61% |

## The numbers (tools/dev/quests_deal_sim.gd)

What a FULL day's eight quests pay on average. The all-done bonus and the Keycard are the same every day and are
left out. "Rich" = stage 40, everything open (14 tasks). "Mid" = stage 7, the Base open but not the Forge (13
tasks). "Early" = stage 3, a new player (6 tasks).

1,000 days (as asked):

| Save | | Before | After | Change |
|---|---|---|---|---|
| Early | coins | 360.0 | 360.0 | none |
| Early | pilot XP | 350.0 | 350.0 | none |
| Early | crystals | 0 | 0 | none |
| Mid | coins | 483.7 | 482.7 | -0.2% |
| Mid | pilot XP | 363.1 | 358.9 | -1.1% |
| Mid | crystals | 3.59 | 3.62 | +0.9% |
| Rich | coins | 470.9 | 469.8 | -0.2% |
| Rich | pilot XP | 334.3 | 333.8 | -0.1% |
| Rich | crystals | 4.56 | 4.47 | -1.9% |

1,000 days still carry some luck (the old and the new deal are different draws on each day). The same over 100,000
days, which is the real average:

| Save | | Before | After | Change |
|---|---|---|---|---|
| Mid | coins | 482.9 | 483.1 | 0.0% |
| Mid | pilot XP | 359.9 | 357.7 | -0.6% |
| Mid | crystals | 3.69 | 3.69 | 0.0% |
| Rich | coins | 471.5 | 471.2 | -0.1% |
| Rich | pilot XP | 333.9 | 332.9 | -0.3% |
| Rich | crystals | 4.59 | 4.56 | -0.6% (luck: the chance is the same 8 in 14) |

Days that show two quests of the same kind:

| Save | Before | After |
|---|---|---|
| Early | every day | every day (see below) |
| Mid | 62% of days | none |
| Rich | 54% of days | none |

Coins and crystals are held exactly; pilot XP cannot be held exactly at the same time and comes out 1 to 2 XP a day
lower (0.3 to 0.6%). It is the smallest gap the arithmetic allows without a twin.

## The new player's day is NOT fixed by this

Until stage 6 a new player's list has only six tasks (Destroy 40, Destroy 120, Clear 2, Clear 5, Pick 8 cards, Buy 2
upgrades): four kinds. All six are dealt, as before, so he still sees both pairs every day. The instruction was to
"repeat as little as possible" and keep the day's pay; removing the twins there would mean a four-quest day that
pays a quarter to a half less (coins 360 -> 180 to 270). That is Rudy's call (question 1).

## Checked

- SMOKE OK, with new checks "c6_quests:" (600 days each for the rich and the mid save: eight tasks, none twice, no
  two of a kind, the same day deals the same quests every time it is asked; the average pay; reward amounts
  unmoved; the new player's day identical to the old deal; a day already dealt in a save keeps its tasks and claims;
  the next day uses the new rule).
- The sim above: 0 bad deals in 100,000 days for each save.

## NOT checked

- Not seen in the game or on a phone: the Quests page was not opened (it reads the same list of ids as before).
- The long modes check (MODES, 10+ minutes) was not run: nothing a fight reads was changed.
- tools/dev/economy_check.gd still models the day with the OLD draw (its own copy). Its long-run crystal and coin
  income is the same within the table above, so no result should move, but it was not re-run.
- A pool with fewer kinds than slots but more tasks than slots does not exist today; the code path for it (one of
  every kind, then the least-repeated kinds) is written but only reasoned about, not exercised by a real save.

## Questions for Rudy

1. **The new player's day (before stage 6)** still shows both pairs, because his list only has four kinds. Options:
   (a) leave it (as built); (b) deal him four quests a day without twins, and pay less; (c) add two or three simple
   tasks to the new-player list so six different kinds exist (for example "Collect 80 gems", "Fight for 10
   minutes", which he can understand on day one). My pick: (c), with your yes, in the balance pass.
2. **Every day now has a Destroy quest and a Clear-stages quest.** That is what keeps the pay level. Fine as a
   daily backbone, or would you rather they could be absent on some days (the day would then pay a little less in
   coins on average)?
3. "Shoot down 10 Divers" and "Destroy 15 Spitters" count as their own kinds (each has its own counter), so a day
   can still show "Destroy 120 enemies" with "Destroy 15 Spitters". Say so if those should count as Destroy tasks
   too (then only ten kinds are left for eight quests).

## Review (second look, 10 Dec; full text in REVIEW-rv_c6_quests.md, branch review-c6_quests)

Verdict: **good to merge.** No effect on difficulty: no fight number changed; a full day pays the same coins and
crystals and 1 to 2 pilot XP less (under 1%).

- The whole diff against main was read: only the draw changed. The task table, every reward, the count, the bonus,
  the Keycard step and the weekly track are as on main; no locked file was touched.
- The builder's 1,000-day figures came out the same to the digit when run again. Two corrections from a second
  tool (tools/dev/rv_quests_deal.gd) that works by arithmetic as well as by dealing:
  - rich save pilot XP is -0.43% (334.29 -> 332.86), not -0.3% / -0.1%;
  - the rich save's crystal drop is not only luck: the old draw paid about 4.59 a day over 300,000 days where its
    arithmetic says 4.57; the new one pays 4.57. About one crystal less in fifty days.
- One fix: in the case no save has today (more than eight tasks but fewer than eight kinds) the extra tasks piled
  onto one kind (three and one where two and two were possible); they now spread. `Progress.deal_from` was split
  out so this case could be run; it is no longer "only reasoned about".
- Tried: a fresh save, stage 5, stage 7, two shapes of old save with the Forge kept open, a save file with a dealt
  day holding twins and a claim (kept, claimable, new rule the next day), a five-quest day from before 2 Dec, a
  day dealt with the clock ahead. All good. Heroes and weapon levels are not read by the deal.
- SMOKE OK with "rv_c6_quests:" checks. MODES OK: 78 of 78 (run alone in save folder rv_c6_quests).
- Measured for question 3: a Destroy quest sits beside Divers or Spitters on about nine days in ten.
