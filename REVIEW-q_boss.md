# REVIEW q_boss: bosses out from under their health bar, the Salvage Queen's sweep warns 0.6 s

Decision 10.k (DESIGN-DECISIONS.md, approved 10 Dec). Branch `worktree-wf_43de58b2-a9f-1`. Nothing pushed, exported
or merged. Files changed: battle.gd (one block of dials, four lines that used the old numbers), tools/dev/smoke.gd
(one new block at the end). New tools only for checking: tools/dev/q_boss_shots.gd/.sh (pictures), q_boss_sheet.gd/.sh
(sheets), q_boss_sim.sh and q_boss_sum.sh (the before/after fights). enemy_rig.gd was NOT touched.

## 1. What changed

**Bosses hover lower.** Every boss used to hover with its middle 210 px down the screen. The boss bar ends 155 px
down (with a row of cards above it), and the big bosses reach 145 to 170 px above their middle, so the top third of
each planet boss sat behind its own bar. Now every boss hovers where its TOP is 160 px down, just under the bar. A
taller boss therefore hovers lower than a small one. The boss also lands at that height when she makes her entrance
(no second slide afterwards).

| Boss | stage | middle before | middle now | lower by | when angry (under half health): before -> now |
|---|---|---|---|---|---|
| Thornwing (mini) | 5 | 238 | 246 | 8 | 318 -> 318 |
| Hive Mother | 10 | 210 | 248 | 38 | 290 -> 290 |
| Wrecker (mini) | 15 | 150 (bobs 26 up and down) | 282 (same bob) | 132 | its own move, no angry drop |
| Salvage Queen | 20 | 210 | 320 | 110 | 290 -> 320 |
| Smelter (mini) | 25 | 210 | 240 | 30 | 290 -> 290 |
| Caldera Queen | 30 | 210 | 304 | 94 | 290 -> 304 |
| Refractor (mini) | 35 | 210 | 232 | 22 | 290 -> 290 |
| Monolith Queen | 40 | 210 | 324 | 114 | 290 -> 324 |
| Tempest (mini) | 45 | 210 | 248 | 38 | 290 -> 290 |
| Stormheart | 50 | 210 | 328 | 118 | 290 -> 328 |
| Overseer (mini) | 55 | 210 | 250 | 40 | 290 -> 290 |
| Sentinel | 60 | 210 | 332 | 122 | 290 -> 332 |

- Under half health a boss used to drop 80 px. She still comes down to 290, but the five tall planet bosses already
  hover lower than that, so they stay where they are: they no longer "step closer" when angry.
- A young boss (the smaller copy in the middle of an ordinary stage) is drawn smaller, so it hovers higher than the
  grown one. One of a Boss Rush pair hovers 26 px lower again, because the second bar sits under the first.
- The same move runs in the Expedition, Horde and Boss Rush, so bosses hover lower there too.
- The Wrecker moved the most (150 -> 282): its rotors were fully behind its bar. Its trip down to a pod and back is
  shorter now, and its rivet fans start 132 px closer to the hero.

**The Salvage Queen's sweep.** Her own move (a fast volley of 8 rivets raked across the hero) showed its glow at her
two gun ports for 0.45 s before the first rivet: the shortest warning of any planet boss. It is 0.6 s now. Same glow,
same rivets, no new picture, no text. (For the record the others: Monolith slash 0.7 s, Tempest and Overseer 0.7 s,
Sentinel beam 0.9 s; the Refractor's spiral, a mini-boss, is 0.5 s and was left alone.)

No other number, price, reward or rule was changed. `SIM_BOSS_LOW=0` and `SIM_QUEEN_WARN=0.45` put the old fight back
(for the simulator and the pictures only).

## 2. Pictures (captures_review/q_boss/, not in git)

All twelve bosses, called at once with a card row up (the lowest the bar ever sits), at 480x960 and 480x854:
`before_960_full.png` / `after_960_full.png`, `before_854_full.png` / `after_854_full.png` (at full health),
`after_*_angry.png`, `after_*_mark.png` (just after a health mark), `after_*_sig1.png` (her own attack in the air),
`zoom_854_full.png` (the strip under the bar, enlarged), `queen_warn.png` (the Queen's glow, before and after).

What I saw:
- Before: Queen, Caldera, Monolith, Stormheart and Sentinel had their top third behind the bar; the Hive Mother's
  head and the Wrecker's rotors too; the four other mini-bosses touched it.
- After: all twelve are whole under the bar at both sizes, at full health, angry and at a health mark.
- Attacks still leave from the right part and aim at the hero: the Monolith's crescent from her blade, the Sentinel's
  beam from the eye, the Overseer's pincers from its grippers, the Stormheart's balls from his claws, the Tempest's
  spokes from its plates, the Queen's rivets from her gun ports, the Wrecker's claw reaches its pod.
- The hero's shots hit as before (the damage numbers show on every boss). The health mark's flash on the bar and the
  escorts flying in from the top corners look as they did.
- At 480x854 the tallest (the Sentinel) ends about 500 px down; the hero's usual place is 586. There is room, but it
  is the tightest screen: about 85 px between the Sentinel's legs and the hero.
- A boss shrinks for a blink each time it is hit, so in some pictures it looks 10-20 px clear of the bar and in
  others just under it. The heights were set for the boss at rest.

The warning times were read from the running fight: "her sweep shows 0.60 s before it fires" (0.45 before).

## 3. Did the boss stages get easier or harder? (tools/balance_sim.gd, today's kit, same seeds both sides)

Two batches, 20 and 24 fights a stage, by hand ("human") and on AUTO: 44 fights each side per stage, 1,232 in all.
The first batch (sim_first/) ran with the final heights (within 2 px); the second (sim/) with heights 10 to 24 px higher for the tall
bosses (an earlier measurement). Both are added together below. Stage 15 is in because the Wrecker moved most.

Stages won, of 44:

| Stage | by hand before | by hand after | AUTO before | AUTO after |
|---|---|---|---|---|
| 10 Hive Mother | 7 | 7 | 3 | 4 |
| 15 Wrecker | 43 | 43 | 43 | 40 |
| 20 Salvage Queen | 21 | 19 | 4 | 5 |
| 30 Caldera Queen | 38 | 43 | 41 | 36 |
| 40 Monolith Queen | 44 | 44 | 35 | 35 |
| 50 Stormheart | 32 | 34 | 21 | 18 |
| 60 Sentinel | 9 | 11 | 15 | 12 |

How noisy this is: the two "before" batches, the same game twice, differ by more than any before/after gap (AUTO on
stage 60 won 4 of 20, then 11 of 24). So on wins **no stage moved beyond noise**, by hand or on AUTO.

What did move, a little: **the hero is hit more while a tall boss is up.** Share of his health lost during the boss
fight, by hand (batch 1, batch 2):

| Stage | before | after |
|---|---|---|
| 10 | 30%, 32% | 39%, 35% |
| 15 | 19%, 12% | 12%, 9% |
| 20 | 39%, 35% | 42%, 51% |
| 30 | 28%, 26% | 39%, 32% |
| 40 | 31%, 28% | 34%, 37% |
| 50 | 60%, 52% | 67%, 78% |
| 60 (only 4-6 fights reach her) | 53%, 59% | 97%, 60% |

That is the expected effect of a boss 100 px closer: her shots arrive about a third of a second sooner. It is the same
direction in both batches on stages 20 to 50 (5 to 15 points of his health a fight), so I take it as real, but it did
not turn into lost stages. The base loses about 10 points more on 40 and 50, nothing clear elsewhere. The boss fight
itself is not longer or shorter beyond noise, with one exception: on AUTO at stage 20 it ends about 20 s sooner in both
batches (AUTO loses that stage nearly every time on both sides; he now falls sooner). I did NOT retune anything.

If you want the old pressure back, the smallest fix is one dial: the speed of a boss's aimed shots (BOSS_AIM_SPEED)
about 10% slower for the five tall bosses, which gives back the lost reaction time. I would wait for your play notes
first: the sim's hand player has a fixed 0.25 s reaction, a person reads the warnings better.

The Queen's longer warning is inside these numbers (stage 20): no visible change in wins.

## 4. Checks

- Smoke: SMOKE OK, 0 failures, with a new block `_check_q_boss` at the end (every boss's top under the bar, never
  higher than before, the angry heights, a young boss, a Boss Rush pair, the Wrecker, the entrance lands where she
  hovers, the old fight still there behind SIM_BOSS_LOW=0, the Queen's 0.6 s and her same 8 rivets).
- Long check (tools/dev/modes_check.gd, every way into a fight): see the result at the end of this file.

## 5. NOT checked

- Nothing on a phone, nothing played by hand. All pictures are from the PC at 480x960 and 480x854.
- Screens taller than 960 or shorter than 854; a phone with a notch (the bar moves with the safe area: not looked at).
- Boss Rush pairs, Horde bosses, Expedition bosses and Champions, Elite and Heat: the lower hover applies there
  (same code) but I took no pictures and ran no before/after fights for them. The long check only proves they still
  run to their end.
- A young boss in the middle of an ordinary stage: its height is worked out (smaller picture, higher hover) and
  tested as a number, not looked at in a picture.
- The Queen's warning by feel: 0.6 s is measured, whether it now feels fair is for your thumb.
- Other heroes than Rook in the pictures; the sim used each stage's "today" kit only.

## 6. Open questions for Rudy

1. **Angry bosses no longer step closer** on planets 2 to 6 (they already hover below the old angry height). Fine,
   or should a tall boss still drop a little (say 20 px) under half health? That would be 20 px lower than anything
   before, so a bit more pressure again.
2. **The Sentinel on a short screen** (480x854) fills most of the sky between the bar and the hero. It was already
   that big; it is only lower. If it feels cramped on your phone the fix is art size (drawing her a little smaller),
   not height: say so and it goes on the list.
3. **The Wrecker** now hangs mid-sky (282) instead of at the very top (150). Its fans reach the hero sooner. The sim
   shows no change on stage 15, but look at it when you play.
4. **The hero takes 5-15 points more damage** from the tall bosses (section 3). Leave it, or slow their aimed shots
   by about 10%?
5. The Refractor's spiral warns 0.5 s (mini-boss, not part of 10.k). Bring it to 0.6 s as well?

## 7. Long check result

MODES OK: 78 of 78 cases passed (run alone, with the final heights; the one line that keeps the Thornwing's angry height at
318, as it was before, went in after that run: smoke covers it, the long check was not run again for it).
