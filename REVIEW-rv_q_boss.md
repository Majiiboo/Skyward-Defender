# Review of q_boss (decision 10.k): bosses lower, the Salvage Queen's sweep warning

Branch `review-q_boss` = main + the build's branch + one small fix. Verdict: **good to merge.**
Nothing was pushed, exported or merged into main. Nothing was seen on a phone or played by hand.

## What the build changed (checked line by line)

- Only `battle.gd` (one block of dials and five lines), `tools/dev/smoke.gd` and new tools under `tools/dev/`.
  `enemy_rig.gd`, `guide_walk.gd`, `hub.gd` and `base_tab.gd` are untouched.
- No price, reward, health, damage or timing changed other than the two things asked for:
  where a boss hovers, and the Salvage Queen's sweep warning (0.45 s -> 0.60 s).
- Nothing is read from or written to the save, so an old save and a fresh save behave the same. A fight that is
  resumed after a crash starts its wave again, so no boss is left at an old height.
- There is no button or control in this change, so there was nothing to press or double-tap.

## What I checked myself

**Pictures (my own, not the build's), all twelve bosses and mini-bosses, at 480x854 and 480x960:**
full health, their own attack, just after a health mark, angry. Every boss is whole under its health bar.
Shots leave from the right parts, aim at the hero, the hero's shots land, the health-mark flash looks as before.
Before, at the old heights, the Sentinel, Stormheart, Monolith, Caldera and Salvage Queen had their top third
behind the bar and the Wrecker's rotors were fully behind it.

**The two cases the build did not look at in a picture** (new small tool `tools/dev/rv_q_boss_pair.gd`):
- A Boss Rush pair (two bars): Refractor + young Sentinel, Wrecker + young Monolith. Both bosses sit under both bars.
- A young boss in an ordinary stage (young Sentinel, young Salvage Queen): top just under the bar.

**The Queen's warning:** read from the running fight: 0.60 s now, 0.45 s with the old setting. Same glow at her
gun ports, same 8 rivets (10 when angry). No new text, no new picture.

**A phone with a camera cut-out:** the whole fight field, bar and boss together, is moved down by the cut-out, so the
boss stays under the bar there too (read in the code, not seen on a phone).

## One thing I fixed

- **The Wrecker in a Boss Rush pair.** With two health bars the second bar ends 26 px lower. The build moved the
  other bosses down for that, but not the Wrecker (it has its own movement code): at the top of its bob its rotors
  went about 19 px behind the second bar. It now hovers 26 px lower when it is one of a pair (308 instead of 282).
  Only Boss Rush pairs (second lap and later) are affected; stage 15 is unchanged.

## Numbers, measured again (my own fights, same tool as the build)

Stages won, before -> after. 14 fights a stage; stage 20 has 44 (14 + 30 more because it looked off at first).

| Stage (boss) | By hand | AUTO |
|---|---|---|
| 5 (Thornwing) | 14 -> 14 | 14 -> 14 |
| 10 (Hive Mother) | 1 -> 4 | 1 -> 2 |
| 15 (Wrecker) | 14 -> 14 | 14 -> 13 |
| 20 (Salvage Queen), of 44 | 21 -> 22 | 6 -> 1 |
| 30 (Caldera) | 12 -> 14 | 12 -> 12 |
| 40 (Monolith) | 13 -> 14 | 11 -> 10 |
| 50 (Stormheart) | 10 -> 13 | 9 -> 5 |
| 60 (Sentinel) | 5 -> 6 | 3 -> 0 |

- **By hand: no stage got harder or easier beyond noise.** With the build's 44 fights added, stage 20 by hand is
  42 -> 41 of 88.
- **AUTO, stage 60 (3 -> 0):** not the boss. In all 14 "after" fights the base fell in the waves before she arrived,
  and the same seeds already run differently before any boss is on screen. The build saw the same swing between two
  "before" batches. Noise.
- **AUTO, stage 50 (9 -> 5):** the boss was reached 10 times before and 7 after; of those she fell 9 and 5 times.
  Mostly waves again; the build's 44 fights had 21 -> 18. Not clear.
- **AUTO, stage 20:** 6 -> 1 of 44 here, 4 -> 5 of 44 in the build's fights: together 10 -> 6 of 88. AUTO loses
  this stage nearly every time on both sides, as Rudy's rule wants for an under-levelled player.
  What IS repeatable: on AUTO the hero loses more health while the Queen is up, 44% -> 62% and 46% -> 62% of his
  health in my two batches. She is 110 px closer to him, so her rivets arrive sooner than the autopilot moves.
  By hand it did not repeat (40% -> 50% in one batch, 46% -> 46% in the other).
- **Hero health lost to the tall bosses, by hand:** stage 30 22% -> 39%, stage 50 62% -> 78%, stage 40 40% -> 44%.
  This agrees with the build's finding: the hero is hit a little more by the tall bosses, yet wins did not drop.

Smallest fix if Rudy wants the old pressure back, NOT made here: slow the tall bosses' aimed shots a little
(one dial), or let AUTO keep a little more distance from a boss. I would wait for his play notes.

## Checks run

- Smoke: **SMOKE OK (0 failures)**, with the build's block and a new `rv_q_boss` block last (every boss has a
  height in the table; young bosses and pairs clear their bars; no boss rises when angry; the Wrecker pair fix; the
  other bosses' warnings, the angry height and the Thornwing's drop are as they were; the angry Queen's 10 rivets).
- Long check, run alone, after the fix: **MODES OK: 78 of 78.**

## What was NOT checked

- A phone, sound, a fight played by hand. Whether 0.6 s feels fair is for Rudy's thumb.
- Screens shorter than 854 or taller than 960.
- Horde bosses, Expedition bosses and Champions, Elite, Heat: same code, covered only by the long check
  (they run to the end) and by the numbers in smoke. No pictures.
- The Wrecker of a pair at the top of its bob in a picture (in my picture it was diving on a pod); the fix is
  checked as a number.
- The sim is not repeatable fight for fight, so small moves cannot be told from noise.

## Open questions for Rudy (the build's five stand; these two matter most)

1. On AUTO the hero takes clearly more hits from the Salvage Queen now (stage 20). Leave it, as AUTO is meant to
   lose there when under-levelled, or ease her aimed rivets a little?
2. The Sentinel on a short screen fills most of the sky between her bar and the hero (about 85 px between them).
   If it feels cramped on the phone, the fix is to draw her a little smaller, not to move her back up.
