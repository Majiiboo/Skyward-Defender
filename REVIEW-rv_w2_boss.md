# REVIEW rv_w2_boss: second look at "bosses speak before they strike" (11 Dec 2026, overnight)

Branch: review-w2_boss = m487e + worktree-wf_1e40cc0e-01b-1 (w2_boss) + one small fix of mine.
Verdict: **good to merge.**

## What I checked myself (not taken from his report)

- **The whole diff against m487e.** Only battle.gd (drawing code: `_draw_enemy`, `_draw_elem_signs`, the three boss
  warning calls, the new `W2_BOSS` block), tools/dev/smoke.gd, his new picture tools and his REVIEW. enemy_rig.gd not
  touched. No rule, reward, price, unlock, odds, enemy, damage or attack timing changed: the new code only READS the
  boss timers (atk_t, sig, charge, lock, fan_t) and writes keys that only the drawing reads (`w2b_*`).
- **Her shots still leave where they did.** A boss's hands are measured from the size she is drawn at; he kept that
  size on the old flinch (`sz_hands`), so shot origins are unchanged. EnemyRig.posture (the open pose) does not move
  the hands either (`_boss_hands` and `machine_anchor` do not read it).
- **Seeded real-fight trace, stages 10, 20, 30** (Rook, seed 1, 20,000 frames each, boss reached): I ran it on m487e
  itself and on this branch. The 69 lines are identical letter for letter on all three stages.
- **Every picture of his** (captures_review/w2_boss/sheets s05 ... s60 in his worktree) looked at. The look is clearly
  better: before, a boss under fire was a bleached, throbbing shape (worst: Sentinel s60 and Stormheart s50, their
  detail washed out); after, she keeps her colours and detail, Rook's big cyan ring no longer cages her (s10, s15), and
  the warning rings are a little heavier. The open pose in the tell is subtle in stills (claws, arms, shields part a
  little); it should read better in motion.
- **Other screens and modes, my own pictures** in captures_review/rv_w2_boss/: `w480x854/s60_*` (short phone),
  `w864/s50_*` (864 wide), `rm/s10_*` (Reduce motion on). Same look at every size. (The dark strip at the right edge of
  the 854 and 864 pictures is my capture window, not the game.)
- No buttons or controls were changed by this task, so there was nothing to press or double-tap.

## What I changed

- **Reduce motion / Battery saver: no flash.** Under steady fire a boss can pulse up to 4 times a second. Normally
  that pulse is 22% brighter; under Reduce motion I lowered it to 8% (`W2B_HIT_BRIGHT_STILL`), under the 10% at
  which a light change counts as a "flash" for people sensitive to flashing. The size pulse and rim light were already
  off there. Normal play is unchanged.
- Smoke block `_check_rv_w2_boss` (last): the Reduce-motion pulse, the timing tokens, steady fire = a pulse every
  quarter second and no more (7 in 2 s), and the thicker pen never touches earlier strokes or thins a thick one.

## Results

- SMOKE OK (0 failures), both `w2_boss` and `rv_w2_boss` blocks 0 failures.
- MODES OK: 78 of 78 (modes_check.gd alone, on the final code).
- Seeded trace identical to m487e on stages 10, 20, 30 (run before my fix; my fix only changes one drawing number
  under Reduce motion, which the trace never uses).

## NOT checked

- A phone, and the motion itself played live (all pictures are single frames from a PC window).
- Horde, Boss Rush pairs, Expedition boss fights (same code, not captured).
- Fresh and rich saves: not relevant here (the fight look does not depend on the save beyond the stage).

## Small things for Rudy (none blocks the merge)

- **Shot starting point vs the drawn hand.** To keep the fight exactly the same, a boss's shots still start from
  where her hand WOULD be with the old 16% flinch, while she is now drawn at nearly full size. While she is being hit
  (most of the fight), her shots can start up to about 15 px inside her drawn claw or arm tip. In the pictures it is
  not noticeable, but it is a small mismatch. Fixing it moves where shots start (a fight change): your call.
- **Pulse rate in normal play.** Up to 4 small pulses a second (22% brighter) under steady fire. Much calmer than
  before (2.8 times as bright on every hit), but if you want it even calmer, 3 a second is one number.
- His own questions stand: a real 0.6 s warning for the Wrecker's rivet fan (a timing change), and whether the body
  should still open under Reduce motion (as built: yes, it is the warning).
