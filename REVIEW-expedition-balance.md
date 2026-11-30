# Expedition difficulty: measured and tuned (2026-11-28 to 30)

Whole expeditions were played headless by the test player, about 2,000 attempts and 23,000 fights in
all. Only `runs.gd` (numbers) and `tools/` were changed. Nothing in this review has been played on a phone.

## The short version

- **Expeditions 3 and 4 were too harsh, 5 and 7 too soft.** That is the "odd ones are off" suspicion,
  and the cause is the player, not the expedition rules: the fair test player is weakest just before
  he ascends (campaign stage 13, 17) and strongest just after a run of hero levels (stage 21, 31),
  while the expedition table climbed in even steps.
- **Every expedition is hardest on its FIRST board and a walk after it.** The cards multiply faster
  than the bugs toughen. Before the change a fair hero on expeditions 5 to 8 was never touched again
  after the first board and finished at full health.
- **A first-board elite and the champion broke the base** far more often than the stops round them
  (more bugs, met with one to four cards).
- **Bosses die in seconds** (a final platform's boss in about 8 s, a champion's mini-boss in about 14 s).
  This one needs one line in `battle.gd`, which I was not allowed to edit: see "Bug found".

After the changes a fair kit wins about 4 of 5 on every expedition 1 to 8, the last platform is a real
fight (its boss lives about 30 to 60 s), and the champion's mini-boss lives 20 to 25 s.

## Before and after, fair kit, "human" test player (24 attempts an expedition)

Three seed sets (1000, 5000, 9000), 8 attempts each. Seed 9000 was never used for tuning.

| Expedition | Kit (campaign stage) | Won before | Won after | Winners end, before (hero / shield) | Winners end, after |
|---|---|---|---|---|---|
| 1 | 6 | 17 of 24 | 20 of 24 | 81% / 85% | 74% / 79% |
| 2 | 9 | 16 of 24 | 19 of 24 | 73% / 91% | 74% / 82% |
| 3 | 13 | 16 of 24 | 20 of 24 | 74% / 83% | 70% / 83% |
| 4 | 17 | 10 of 24 | 17 of 24 | 75% / 91% | 79% / 81% |
| 5 | 21 | 22 of 24 | 18 of 24 | 97% / 96% | 86% / 98% |
| 6 | 26 | 19 of 24 | 20 of 24 | 99% / 99% | 98% / 98% |
| 7 | 31 | 22 of 24 | 20 of 24 | 99% / 99% | 88% / 93% |
| 8 | 36 | 19 of 24 | 19 of 24 | 98% / 99% | 90% / 98% |
| all | | 141 of 192 (73%) | 153 of 192 (80%) | | |

Where the attempts ended, after: almost always a final platform. Before, expedition 4 lost 12 of its
14 failed attempts on the first board's final platform.

### The last platform and the champion

| | Before | After |
|---|---|---|
| Boss of the LAST platform lives (median, expeditions 1-3 / 4-8) | 21-25 s / 13-18 s | 28-37 s / 27-57 s |
| Boss of an earlier final platform lives | 5-11 s | 6-14 s (unchanged: needs the battle.gd line) |
| Champion's mini-boss lives (median) | 14 s (14 of 57 inside 20-45 s) | 22 s (32 of 61 inside 20-45 s) |
| Champion fights won, fair kit | 57 of 58 | 62 of 66 on the ordinary path; 28 of 35 when he steers for it |
| First-board elites lost (expeditions 2-4) | 27 of 91 | 3 of 82 |

### Under-levelled and over-levelled

| Kit | Before | After |
|---|---|---|
| Expedition 1, kit of stage 3 (weaker than anyone can be: it opens after stage 5) | 7 of 16 | 16 of 24 |
| Expedition 2, kit of stage 6 | 3 of 16 | 15 of 24 |
| Expedition 1, kit of stage 10 | 16 of 16 | 20 of 24 |
| Expedition 2, kit of stage 13 | 13 of 16 | 24 of 24 |
| Expeditions 4 / 6 / 8, kit SIX stages under | not measured | 1 / 4 / 6 of 16 |

So the first two are now forgiving even for a weak kit (the brief asked for a forgiving first
expedition; expedition 2 came along with it). Six stages under, a player usually falls, but on the FIRST
board (its final platform or an early fight), not near the champion or the last boss.

## What I changed in runs.gd

| Dial | Was | Now | Why |
|---|---|---|---|
| `DIFF` (how tough expeditions 1 to 8 start, as a campaign stage) | 6, 9, 13, 17, 21, 26, 31, 36 | 5, 8, 11, 15, 23, 26, 33, 36 | Evens out the win rate against the fair kit. Expedition 1 at 6 won 16 of 24, at 5 20 of 24. Expedition 3 at 12 won 13 of 24, at 11 20 of 24. Expeditions 5 and 7 unchanged won 16 of 16. |
| `ELITE_UP` (stages an elite is fought further up) | 2 | 1 | First-board elites broke the base |
| `CHAMP_UP` | 2 | 1 | Fewer bugs beside the mini-boss: it was the base that fell before the mini-boss arrived |
| `CHAMP_HP` | 1.5 | 2.0 | The mini-boss lives 20 to 25 s |
| `STAGE_MULT` (bug health from one board to the next) | 1.6 | 1.8 | The cards outgrew it |
| `CARD_HP`, `CARD_FREE`, `CARD_HP_CAP` (final platforms and elites grow with the cards carried) | 0 (off), 16, 3.0 | 0.15, 14, 2.5 | The one dial that toughens the late boards and leaves the first alone |

Also in `runs.gd`:

- **A fix in `card_hp()`**: it counted the old campaign cards, which are empty under the Expedition
  cards, so the dial did nothing. It now counts the Expedition cards.
- `DIFF` became a `static var` (was `const`) so the test player can put the old table back.
- **Two new dials that change nothing until someone turns them on**: `LIFE_MEND` (0 = off) and
  `CHAMP_BOSS_LIFE` / `MINI_BOSS_LIFE` / `FINAL_BOSS_LIFE` (1.0, and not read by the fight yet).

Not changed: `RUN_HP`, `STEP_HP`, `ELITE_HP`, `WAVES`, `FINAL_UP`, `BIG_WAVE`, the healing amounts.
I tried `RUN_HP` 0.5, `FINAL_UP` 1, `BIG_WAVE` 1.15 and `FINAL_FROM` 0.3: none moved the first-board
losses beyond the noise.

`tools/dev/smoke.gd` line 1013 demanded that expedition 1 starts at stage 6 or more; it now allows 5.
Smoke prints SMOKE OK.

## Bug found (battle.gd, not fixed: I may not edit that file)

**`battle.gd`, `_boss_hp()` (about line 8900).** The campaign's larger boss health (`BOSS_STAGE_HP`) is
skipped for every trial-type fight, and an Expedition fight counts as one. So Expedition bosses keep the
old plain `BOSS_HP` 3.4, which the comment above that function says made bosses "go down in 1 to 9
seconds". Measured: 5 to 11 s for the mini-boss of a stage's final platform.

One line at the top of `_boss_hp()` would hand the dial to `runs.gd`:

    if run_mode: return BOSS_HP * Runs.boss_life(_run, _run_kind())

`Runs.boss_life` and its three dials are already there, at 1.0. Do not just set them high: I tried
mini-boss x3 and champion x1.5 with the sim (`EXP_BOSS_HOOK=1`, 8 attempts each). The mini-bosses then
lived 14 to 36 s, but expedition 1 fell from 8 of 8 to 5 of 8 and expedition 4 from 7 of 8 to 2 of 8,
because a living boss means more bugs reach the base. It would need gentler waves beside it.

## Things the owner should know

1. **Three lives are worth about one.** A lost fight gives nothing back, so a hero who reaches a forced
   platform at 5% health or with no shield loses the same fight three times running. Most failed
   attempts end exactly so. `LIFE_MEND` (a lost life lifts health, shield and hull to at least that share)
   is in as a dial, off. At 0.35 it did not clearly help (51 to 54 of 64, inside the noise), so I left it off.
2. **The base wears out on the first board and never again.** The shield does not mend, the first four
   fights are met with one to five cards, and the final platform is forced. From board 2 on the cards,
   the Repair Bay and the Med Bay keep everything near full. Expeditions 6 and 8 still end at 98%.
   Dials alone did not fix this without making the first board a wall.
3. **Fights are much the same length everywhere** (45 to 60 s): the bugs die as they arrive, so more
   bug health mostly shows on bosses.
4. The test player takes a platform he lost at only once, then goes another way if there is one.
   `EXP_STUBBORN=1` makes him retry; the first baseline (without this) had him lose three lives on a
   first-row elite in one attempt in six.

## How sure is this

- 24 attempts a cell. A result of 19 of 24 could honestly be anything from 15 to 22. Two runs of the
  SAME dials on the same seeds differed by up to 2 wins in 8.
- Only expedition 4 (10 to 17) and the 5 / 7 softening are clearly real. The rest is "not worse".
- **Expeditions 9 to 12 and beyond were not played at all.** `STAGE_MULT` 1.8 over five boards gives
  x10.5 on the last board (was x6.6), and `EXP_LATE` adds to it: these need a sweep before anyone meets them.
- One hero (Rook, pistol), one path policy, the "human" bot. AUTO was not measured.
- The fair kit is an assumption (balance_sim's auto kit at the stage of the old `DIFF` table).
  The 5 / 7 nudge leans on where that kit ascends; a real player may ascend earlier or later.
- Champion: 101 champion fights after the change, but only 5 to 19 an expedition.

## How to run the tool

    copy tools\sim_override.cfg override.cfg      (then change the folder name in it to skybound_sim_exped)
    set EXP=1-6
    set EXP_RUNS=4
    Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/dev/expedition_sim.gd
    del override.cfg

It refuses to run on the real save. About 15 to 30 seconds an attempt. Settings (all optional) are
listed at the top of `tools/dev/expedition_sim.gd`; the useful ones:

- `EXP` "1-6" or "1,2,5"; `EXP_RUNS` attempts each; `EXP_SEED` the first seed (same boards every time)
- `EXP_KIT_PLUS` -3 or 4: a kit that many campaign stages under or over
- `EXP_PATH` mixed (default), safe, bold, champ (steers for the champion)
- `EXP_SET` "CHAMP_HP=1.5,STAGE_MULT=1.6": any dial of `runs.gd` for this sweep only
- `EXP_DIFF` "6,9,13,17,21,26,31,36": the old difficulty table
- `SIM_PILOT` human (default) or auto

The numbers before the change come back with:

    EXP_DIFF=6,9,13,17,21,26,31,36
    EXP_SET=ELITE_UP=2,CHAMP_HP=1.5,CHAMP_UP=2,CARD_HP=0,CARD_FREE=16,CARD_HP_CAP=3,STAGE_MULT=1.6

It prints a line per stop (how tough, seconds, hero / shield / hull after it and the lowest inside it,
how long a boss lived), a line per attempt, and per expedition a table by board that shows a wall as a
row losing far more than the rows round it.
