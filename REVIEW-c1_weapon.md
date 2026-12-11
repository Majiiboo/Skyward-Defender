# REVIEW c1_weapon: the weapon changes how it fires at Lv.6 and Lv.14

Decision 10.g (DESIGN-DECISIONS.md 0.10, Rudy 10 Dec: "Yes, all five"). Branch `worktree-wf_d2d717c9-56d-1`.
Not merged, not pushed, no APK.

## READ THIS FIRST: one small step is still open

The two "how it fires" changes of a weapon are CHIPS (shape II and shape III). The fight asks `chips.gd` at which
weapon level a shape chip is earned. `chips.gd` is on the list of files another build is working on (decision 10.h,
"chips earlier", lives in the same lines), so I did not change it.

So this branch is built to FOLLOW `chips.gd`:

- **As committed** (chips.gd still says Lv.10 and Lv.20): the game plays exactly as before. Nothing moved yet.
  The quick check prints `c1_weapon: ... WAITING: chips.gd still earns the shapes at Lv.10 and Lv.20`.
- **Once three numbers in chips.gd change** (file `tools/dev/c1_weapon_chips.patch`, 6 lines:
  `git apply tools/dev/c1_weapon_chips.patch`): the shapes come at Lv.6 and Lv.14 in the fight, the small perks move
  to Lv.10, 20 and 25, and the weapon track, the chip sockets, the "New chip" box and the NEW chips all follow by
  themselves. The quick check then prints `c1_weapon: ... the shapes are at Lv.6 and Lv.14`.

The quick check passes in both states (SMOKE OK, 0 failures, run in both). Every number measured below was measured
with the patch in.

The patch, in words, if it no longer applies after the chips build lands:
`SLOT_LEVELS` 10, 20, 30 becomes 6, 14, 30; `OWN_LEVEL` shape2 10 becomes 6, shape3 20 becomes 14; and
`defaults()` reads those numbers instead of its own 10 / 20 / 30.

## What changes for the player (once the patch is in)

| Weapon level | Before | After |
|---|---|---|
| 5 | small perk 1 | nothing |
| 6 | nothing | **shape II (fires a new way)**, first chip socket |
| 10 | shape II, first chip socket, the round chip socket | small perk 1, the round chip socket |
| 14 | nothing | **shape III**, second chip socket |
| 15 | small perk 2, Fast recharge | Fast recharge |
| 20 | shape III, second chip socket | small perk 2 |
| 25 | small perk 3 | small perk 3 |
| 30 | capstone, third socket | capstone, third socket |

- All 18 heroes follow the same rule (checked one by one in the quick check: six different named steps each, the two
  shapes on Lv.6 and 14, three small perks between, capstone at 30, nothing lost and nothing doubled at Lv.30).
- Never two changes on one level. With the Fast recharge row at Lv.15 the longest wait between two steps is five
  levels, as before (6, 10, 14, 15, 20, 25, 30). The first step is at Lv.6, it was Lv.5.
- A Common hero (weapon cap Lv.10) now gets shape II. Shape III needs weapon Lv.14, so the second step of the star
  ladder (cap 15); before it needed the third (cap 20).
- Existing saves: nothing is refunded and nothing is taken. A weapon at Lv.6-9 fires in shape II, a weapon at
  Lv.14-19 in shape III, the next time it is used. Two small things to know:
  - A weapon at Lv.5-9 loses its first small perk until Lv.10 (for Rook: +3% crit), a weapon at Lv.15-19 its second
    until Lv.20. That is the decision ("the small perks take the freed levels"); the shape is worth far more.
  - If the player once re-arranged a weapon's sockets BY HAND, his choice is kept: a Lv.14-19 weapon like that keeps
    shape II until he taps FIT on the Lv.14 step (it wears a NEW chip). This is how a hand-arranged weapon always
    behaved when it reached a new shape.
- NEW chips on old saves: a save that had already seen the old Lv.10 row counts the Lv.6 row as seen. Only a shape
  the weapon really did not have before shows NEW.

## What I changed (files)

- `weapon_steps.gd`: the decided levels (`SHAPE_LEVELS` 6 and 14, `LEVELS_NOW` 6, 10, 14, 20, 25, 30), `moved()`
  (true once chips.gd says 6 and 14), the order of the steps, and the carry-over of seen NEW chips.
- `gear_data.gd`: `weapon_form(level)` reads the two levels from the chips instead of its own 10 / 20.
- `heroes.gd`, `arsenal.gd`: comments only.
- `tools/dev/smoke.gd`: 13 old checks that named Lv.5 / 10 / 15 / 20 now hold in both states; new block
  `c1_weapon:` at the end.
- `tools/dev/c1_weapon_chips.patch`: the open step.
- No enemy, price, income or damage number was touched.

Texts: every label that names these levels is computed (the weapon track, "Slot at Lv.%d", "Weapon Lv.%d", the
"CHIP SLOT" box in gear.gd and chips.gd), so they follow by themselves. I found no hard-written "Lv.10" or "Lv.20"
for a weapon in the Field Guide, hints, quests or What's New. Only code comments in locked files still say 10 / 20
(battle.gd line 47, chips.gd lines 3-5, gear.gd line 4893).

## Measured (tools/balance_sim.gd, SIM_KIT=auto = the regular player's kit of today, hero Rook)

Wins out of fights. "Before" = shapes at 10 / 20, "after" = 6 / 14. Same kit, same enemies.

| Stage | Weapon | By hand, before | By hand, after | AUTO, before | AUTO, after | What changed for this kit |
|---|---|---|---|---|---|---|
| 10 | Lv.4 | 21 of 168 (13%) | 31 of 168 (18%) | 3 of 48 | 2 of 48 | nothing (weapon under Lv.6) |
| 13 | Lv.4 | 18 of 24 | 16 of 24 | 16 of 24 | 14 of 24 | nothing |
| 20 | Lv.8 | 47 of 72 (65%) | 44 of 72 (61%) | 11 of 72 (15%) | 18 of 72 (25%) | gains shape II, loses +3% crit |
| 30 | Lv.11 | 24 of 24 | 22 of 24 | 21 of 24 | 19 of 24 | nothing (shape II + perk 1 both ways) |
| 40 | Lv.13 | 24 of 24 | 23 of 24 | 20 of 24 | 22 of 24 | nothing |
| 50 | Lv.16 | 38 of 48 (79%) | 46 of 48 (96%) | 24 of 48 (50%) | 47 of 48 (98%) | gains shape III, loses small perk 2 |
| 60 | Lv.18 | 12 of 24 (50%) | 24 of 24 | 7 of 24 (29%) | 24 of 24 | gains shape III, loses small perk 2 |

Other heroes, by hand, the same regular kit (24 fights a cell):

| Hero (weapon) | Stage 20 before | Stage 20 after | Stage 50 before | Stage 50 after |
|---|---|---|---|---|
| Sparks (twins) | 0 of 24 | 7 of 24 | 23 of 24 | 24 of 24 |
| Frost (rifle) | 0 of 24 | 7 of 24 | 24 of 24 | 24 of 24 |
| Hollow (launcher) | 9 of 24 | 19 of 24 | 24 of 24 | 24 of 24 |

Under-levelled at stage 20 (hero Lv.14 instead of 17, weapon Lv.6 instead of 8, Rook):

| | Before | After |
|---|---|---|
| AUTO | 3 of 48 (6%) | 3 of 48 (6%) |
| By hand | 4 of 24 | 8 of 24 |

### In plain words

- **Stages 1 to 19: no change.** The regular player's weapon is Lv.4 at stages 10 and 13, below Lv.6. Stage 10 is
  still the wall it was (about one win in seven by hand). The 13% against 18% at stage 10 is luck, not the change:
  the kit and the code path are identical there, and a repeat of 96 fights each way gave 15 and 14 wins.
- **Stage 20: about the same for Rook** (by hand 65% and 61%; AUTO 15% and 25%, inside the noise of 72 fights). His
  shape II (every 4th bolt charged instead of every 5th) is a modest change. **Clearly easier for the three other
  heroes I tried**: Sparks and Frost from 0 wins in 24 to 7, Hollow from 9 to 19. Their shape II does more (a burst
  that slows, a freeze, a wider blast), and their build-up on one big target (the stage 20 boss) starts with
  shape II.
- **Stages 30 and 40: no change.** At weapon Lv.11 and 13 the player had shape II and one small perk before, and has
  the same two now. The small differences in the table are luck.
- **Stages 50 and 60: much easier for Rook.** Stage 50 by hand from 4 wins in 5 to nearly always, AUTO from 1 in 2
  to nearly always. Stage 60 from 1 in 2 (by hand) and 3 in 10 (AUTO) to 24 of 24 both. Reason: Rook's shape III
  ("Lance shot": charged bolts fly through every enemy) clears the crowds that used to bring the base down in the
  waves. Before, the regular player never had a shape III at all (weapon Lv.18 at stage 60, shape III at 20).
- **The AUTO rule holds.** "An under-levelled player on AUTO must not win stage 20": 3 wins in 48 before and after.
  AUTO is never better than by hand at stage 20.

### Walkover: stages 50 and 60 with Rook (reported, NOT changed)

Stage 60 at 24 of 24 for both pilots with the regular kit is a walkover, and goes against "stage 60 hard for every
hero" (3 Dec). I did not retune anything. Smallest fixes, for Rudy to choose in the balance pass (decision 10.g
itself says "baseline re-measured after"):

1. More enemies on screen at stages 45-60 (the crowd dial, CROWD_* in battle.gd). It is Rudy's own rule for
   difficulty, and those stages were tuned when nobody had a shape III. My pick.
2. Or soften Rook's Lance shot alone (the charged bolt flies through two or three enemies instead of all). Smaller,
   but it only fixes Rook, and the other three heroes already won stage 50 at 23-24 of 24 BEFORE this change.

That last point matters: with today's regular kit Sparks, Frost and Hollow win stage 50 nearly always even before
this change. So the late game is easier than the 1 Dec notes say, shapes or no shapes; this change only brings Rook
up to them.

## NOT checked

- Nothing was played by hand or seen on a phone. The weapon page was only checked by the quick check (the track
  shows Lv.6 done, 10 done, 14 in use, 20 next for a Lv.17 weapon); no picture of it was taken or looked at.
- Only Rook at all stages; Sparks, Frost and Hollow at stages 20 and 50 by hand only. The other 14 heroes were not
  fought with, only their data checked. AUTO with heroes other than Rook was not measured (Hollow at stage 20 would
  be the one to look at: 19 of 24 by hand).
- The light player's kit (weapon Lv.8 at 20, 9 at 30-40, 10 at 50, 12 at 60) was not measured. He gets shape II
  from stage 20 on and never shape III, so I expect "like stage 20" throughout.
- Expedition, Horde, Boss Rush, trials: not measured. They use the same weapon, so they get easier wherever the
  weapon is Lv.6-9 or Lv.14-19.
- The long check (modes_check.gd) was not run: no fight code changed.
- The second own-chip socket now opens at Lv.14 instead of 20 (it comes with shape III, as the page expects). The
  test player never buys a chip, so a bought chip in that socket six levels sooner is not in the numbers.

## Questions for Rudy

1. Stage 50-60 with Rook is now a walkover. More enemies at 45-60 in the balance pass (my pick), or soften the
   Lance shot?
2. The first chip socket now opens at weapon Lv.6 with shape II, the second at Lv.14 with shape III. Decision 10.h
   wants the first socket at Lv.5. Should the socket and shape II both sit at Lv.6, or the socket at 5 and the
   shape at 6? (I would keep them together: one moment, one box.)
3. The round socket for bought chips stays at weapon Lv.10 in this branch (10.h is the build that moves it).
4. A weapon at Lv.5-9 on an old save loses its first small perk until Lv.10 (it gains the shape at 6). Fine as it
   is, or give the perk at Lv.6 too until the next balance pass?

## Review (second look, branch review-c1_weapon; the full notes are REVIEW-rv_c1_weapon.md)

Verdict: **good to merge; the one open step is still chips.gd** (held by another build, not edited here either).
Until `tools/dev/c1_weapon_chips.patch` is in, the game plays exactly as before.

- Read the whole diff against main: only the order and the levels of the weapon's steps changed, no perk, shape,
  enemy, price or damage number; none of the locked files differs from main.
- All 18 heroes, fresh saves and old saves checked in the quick check in both states (new block `rv_c1_weapon:`).
  SMOKE OK and MODES OK 78 of 78, each as committed and with the patch in.
- **Fixed:** an old save whose weapon slots were filled by hand (a bought chip in the round socket is enough) kept
  shape II at Lv.14-19 until the player tapped FIT. Now such a weapon gets shape III once, his chips stay, and after
  that the choice is his (`WeaponSteps.settle_fit` / `mark_fit`, called from `save_io.gd`). So the line above
  ("keeps shape II until he taps FIT") is no longer true for old saves; it is still true for a weapon that reaches
  Lv.14 from now on with hand-filled slots (the "CHIP SLOT 2" moment offers it, as it always did at Lv.20).
- **Measured again** (about 2,900 fights a state). The builder's numbers hold. Three corrections:
  1. Stage 20 with Rook on AUTO is not "inside the noise": both our runs together give 12% before and 24% after.
     By hand it is about the same (57% and 61%).
  2. The light player's weapon is Lv.16 at stage 50 and Lv.18 at 60 in the kit file (not 10 and 12), so he gets
     shape III too: stage 50 17 of 24 -> 24 of 24, stage 60 11 of 24 -> 24 of 24.
  3. The AUTO rule was only tried with Rook. Hollow, under-levelled (hero 14, weapon 6), on AUTO at stage 20:
     5 of 48 before, 15 of 48 after. Reported, not changed.
- All 17 other heroes at stage 20 by hand: 23% -> 40% of fights won; at stage 50: 68% -> 75%. Four heroes (Frost,
  Hollow, Inkwell, Blaze) won stage 60 16 of 16 before this change; Rook (7 of 24 -> 24 of 24) and Nyx (5 of 16 ->
  13 of 16) now join them.
