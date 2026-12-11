# REVIEW of c1_weapon (second look): the weapon changes how it fires at Lv.6 and Lv.14

Decision 10.g (DESIGN-DECISIONS.md 0.10, Rudy 10 Dec). The builder's branch was `worktree-wf_d2d717c9-56d-1`
(his notes: REVIEW-c1_weapon.md). This review is on branch `review-c1_weapon`. Not merged, not pushed, no APK.

## Verdict

**Good to merge, with one step still open that this branch cannot do.**

The change is built right, but it is NOT live by this branch alone. The two "how it fires" changes are chips, and the
fight asks `chips.gd` at which weapon level they are earned. `chips.gd` is held by another build (decision 10.h lives
in the same lines), so neither the builder nor I changed it. Merged as it is, the game plays exactly as before. The
day three numbers in `chips.gd` change (the file `tools/dev/c1_weapon_chips.patch`, 6 lines), everything follows by
itself: the fight, the perks, the weapon track on the Heroes page, the sockets, the NEW chips, old saves.

The quick check says which state it found:
`rv_c1_weapon: ... WAITING for chips.gd ...; the patch's lines are still in chips.gd as it expects`.
If the chips build rewrites those lines first, it prints a NOTE that the patch must be redone by hand.

**The honest effect on difficulty, in one sentence:** stages 1-19 and 30-40 play the same, stage 20 gets a little
easier (clearly so for about half the heroes, Hollow most), and from about stage 43 to 60 Rook and Nyx go from losing
often to winning nearly always, which puts them where Frost, Hollow, Inkwell and Blaze already were before this change.

## What I checked, and how

1. **Only the decided thing changed.** I read the whole diff against main. Game files touched by the builder:
   `weapon_steps.gd` (the levels, the order of the steps, NEW chips carried over), `gear_data.gd` (one function now
   reads the two levels from the chips), `heroes.gd` and `arsenal.gd` (one comment each). No table of perks, shapes,
   capstones, enemies, prices or damage was edited: the 18 heroes' steps are the same rows in a new order. None of the
   30 locked files differs from main.
2. **All 18 heroes** (quick check, both states): six named steps each; the two shapes sit exactly on the two socket
   levels, with the chip in that socket carrying the same name as the row; the small steps have no socket; every small
   step is back by Lv.25; at Lv.30 the sum is what it was. Shape in the fight at Lv.1, 5, 6, 9, 10, 13, 14, 19, 20, 30
   is 1, 1, 2, 2, 2, 2, 3, 3, 3, 3 for every hero once the patch is in (1, 1, 1, 1, 2, 2, 2, 2, 3, 3 until then).
3. **Saves.** Fresh save: first weapon step shown at Lv.6, then 10, 14, 20. Old save, weapon untouched, Lv.6-9:
   shape II; Lv.14-19: shape III; level kept, nothing refunded, nothing taken. Old save with hand-filled slots: see
   "What I fixed". "A day already dealt": nothing here is dealt by the day (no quest, deal or mission reads these
   levels), so there is nothing to carry over.
4. **Texts.** I searched every script for a hard-written "Lv.10" / "Lv.20" about a weapon or its shape. Player-facing
   ones are all computed. Only comments in locked files still say 10 / 20 (battle.gd line 47, chips.gd lines 3-5,
   gear.gd lines 4893 and 6005).
5. **Quick check:** SMOKE OK (0 failures) as committed AND with the patch in.
   **Long check** (alone in save folder rv_c1_weapon): MODES OK 78 of 78 as committed AND with the patch in.
6. **Measured again myself** (below): about 2,900 fights, each state.

## What I fixed

**An old save whose weapon slots were filled by hand did not get the third shape.** The builder noted it and left it.
A weapon nobody touched wears its newest shape by itself. But a player who once put any chip into a slot (a bought
chip into the round socket at Lv.10 is the usual case) has a written row holding "shape II". At Lv.14-19 he would have
kept shape II until he found FIT on the Lv.14 step, which is not "simply has the new shape".

Now: once, when the shapes have moved, a hand-filled weapon at Lv.14-19 has its shape II turned into shape III. His
bought chips stay where they are. A weapon at Lv.20 or more is left alone (there he already had the choice), and after
this one time his choice is his again (he may go back to shape II). It waits for `chips.gd` like the rest, and it
does not use up the save's version number.
Files: `weapon_steps.gd` (`settle_fit`, `mark_fit`), `save_io.gd` (two lines calling them).

## The numbers (tools/balance_sim.gd, the regular player's kit of today, wins out of fights)

"Before" = shapes at Lv.10 / 20. "After" = Lv.6 / 14. Same kit, same enemies, my own runs.

### Rook

| Stage | Weapon | By hand, before | By hand, after | AUTO, before | AUTO, after |
|---|---|---|---|---|---|
| 10 | Lv.4 | 4 of 24 | 4 of 24 | 1 of 24 | 2 of 24 |
| 13 | Lv.4 | 18 of 24 | 15 of 24 | 15 of 24 | 14 of 24 |
| 20 | Lv.8 | 35 of 72 (49%) | 44 of 72 (61%) | 7 of 72 (10%) | 17 of 72 (24%) |
| 30 | Lv.11 | 23 of 24 | 22 of 24 | 20 of 24 | 19 of 24 |
| 40 | Lv.13 | 24 of 24 | 23 of 24 | 20 of 24 | 20 of 24 |
| 50 | Lv.16 | 56 of 72 (78%) | 72 of 72 | 40 of 72 (56%) | 72 of 72 |
| 60 | Lv.18 | 7 of 24 (29%) | 24 of 24 | 4 of 24 (17%) | 24 of 24 |

Against the builder's table: we agree everywhere except two readings.
- **Stage 20.** He wrote "about the same" (by hand 65% then 61%). His "after" and mine are the same (61%, and AUTO
  25% / 24%); our "before" differ (65% and 49%), which is luck on 72 fights. Put together (144 fights each): by hand
  57% then 61%, AUTO 12% then 24%. So by hand it is about the same; **on AUTO Rook wins stage 20 about twice as
  often** (one fight in eight, now one in four). That is a real, small easing, not noise.
- **Stage 60 before.** He had 12 of 24 by hand, I had 7 of 24. Both say "loses more often than not"; after is 24 of
  24 for both of us.
- The light player: the builder guessed his weapon is Lv.10 at stage 50. In the kit file it is Lv.16, the same as the
  regular player's, so he gets the third shape too: by hand stage 50 17 of 24 then 24 of 24, stage 60 11 of 24 then
  24 of 24 (stages 20-40 unchanged: 14 then 12, 22 then 24, 24 then 24).

### The other 17 heroes, the same kit (16 fights a cell)

| Hero | Stage 20 by hand | Stage 20 AUTO | Stage 50 by hand |
|---|---|---|---|
| Sparks | 0 -> 4 | 0 -> 1 | 15 -> 16 |
| Frost | 1 -> 3 | 0 -> 0 | 16 -> 16 |
| Hollow (48 fights) | 22 -> 35 | 15 -> 29 | 16 -> 16 (of 16) |
| Nyx | 9 -> 13 | 2 -> 6 | 6 -> 16 |
| Ember | 16 -> 16 | 15 -> 15 | 12 -> 15 |
| Orbit | 0 -> 6 | 0 -> 0 | 11 -> 15 |
| Patch (gizmo) | 0 -> 6 | 0 -> 1 | 15 -> 15 |
| Tundra | 5 -> 7 | 2 -> 2 | 15 -> 11 |
| Inkwell | 2 -> 10 | 2 -> 5 | 16 -> 16 |
| Mirage | 9 -> 13 | 4 -> 5 | 16 -> 16 |
| Blaze | 12 -> 14 | 6 -> 8 | 14 -> 15 |
| Cinder | 0 -> 0 | 0 -> 0 | 14 -> 14 |
| Tusk | 0 -> 0 | 0 -> 0 | 0 -> 0 |
| Prism | 0 -> 1 | 0 -> 0 | 7 -> 11 |
| Arc | 0 -> 1 | 0 -> 0 | 6 -> 9 |
| Solstice | 1 -> 0 | 0 -> 0 | 0 -> 0 |
| Berg | 1 -> 2 | 0 -> 0 | 6 -> 4 |

All 17 together (16 fights each, 272 a cell): stage 20 by hand 23% -> 40% of fights won; stage 20 on AUTO
12% -> 20%; stage 50 by hand 68% -> 75%.

Stage 60 by hand, eight heroes (16 fights): Frost, Hollow, Inkwell, Blaze 16 -> 16; Sparks 14 -> 16; Mirage 12 -> 11;
Ember 9 -> 10; **Nyx 5 -> 13**.

### Under-levelled at stage 20 (hero Lv.14 instead of 17, weapon Lv.6 instead of 8)

| | AUTO, before | AUTO, after | By hand, before | By hand, after |
|---|---|---|---|---|
| Rook | 8 of 48 (17%) | 2 of 48 (4%) | 5 of 24 | 9 of 24 |
| Hollow | 5 of 48 (10%) | 15 of 48 (31%) | 7 of 24 | 12 of 24 |

### In plain words

- **Stages 1-19: no change.** The weapon is under Lv.6 there.
- **Stage 20: a little easier.** For Rook by hand about the same, on AUTO twice as often. Clearly easier for Hollow,
  Inkwell, Orbit, Patch, Nyx, Mirage, Sparks (their second shape does more than Rook's).
- **Stages 30 and 40: no change.** The player had the second shape and one small perk there before, and has the
  same two now.
- **From about stage 43 (weapon Lv.14) to 60: Rook and Nyx change the most.** Rook at stage 60: from about one win
  in four to 24 of 24, by hand and on AUTO alike. Nyx at 50: 6 of 16 to 16 of 16. For most other heroes little
  changes, because they already won there: Frost, Hollow, Inkwell and Blaze won stage 60 16 of 16 BEFORE this change.
  So "stage 60 is a walkover" is not new with this change; it becomes true for Rook and Nyx too.
- **The AUTO rule** ("an under-levelled player on AUTO must not win stage 20"): holds for Rook (4%). **Hollow is the
  one to look at**: under-levelled on AUTO he won 10% before and wins 31% now. AUTO is still never better than by
  hand (31% against 50%).

### Reported, NOT changed (the task says report, do not retune)

1. **Hollow, under-levelled, on AUTO wins stage 20 about one fight in three.** Smallest fix I can propose: make
   Hollow's second shape ("Wide blast": the blast reaches a third further) widen it a little less (one number in
   the shape table), re-measure with
   `SIM_HERO=hollow SIM_HLV=14 SIM_WLV=6 SIM_PILOT=auto`. Or wait: decision 10.h re-checks stages 12-20 anyway.
2. **Stages 45-60 are a walkover for Rook (and several heroes were already).** The builder's pick stands and I agree:
   more enemies on screen at stages 45-60 in the balance pass (Rudy's own rule for difficulty), not a nerf of one shot.
3. **Tusk and Solstice won 0 of 16 at stage 20 AND at stage 50, before and after; Cinder, Prism, Arc, Berg won 0-2 of
   16 at stage 20.** Not from this change (their numbers are first guesses from 5 Dec), but it shows here.

## NOT checked

- Nothing was played by hand or seen on a phone. No picture of the weapon page was taken; the track was only read by
  the quick check.
- AUTO at stages 50-60 with heroes other than Rook. Stage 60 with only eight of the other heroes, by hand.
- Expedition, Horde, Boss Rush, trials: the long check plays each to its end (they run), but I did not measure how
  much easier they get. They use the same weapon, so: easier wherever the weapon is Lv.6-9 or Lv.14-19.
- The test player never buys a chip. The second own socket now opens at Lv.14 (it was 20); a bought chip in it six
  levels sooner is not in the numbers.
- The one-time fix for hand-filled slots was checked on built saves in the quick check, not on Rudy's real save.

## Left for the chips build (10.h) and the Heroes page (both locked here)

- `chips.gd`: apply `tools/dev/c1_weapon_chips.patch` (in words in REVIEW-c1_weapon.md). Until then nothing moves.
- `gear.gd`: with the patch in, the first own socket opens at Lv.6 with its "CHIP SLOT 1" moment, and the round
  socket for bought chips still opens at Lv.10, now with no moment of its own (the "Plus a slot for any chip" line
  was part of the Lv.10 moment). 10.h moves the round socket to Lv.5 and should give it its own word.
- Comments that still say Lv.10 / 20: battle.gd 47, chips.gd 3-5, gear.gd 4893 and 6005.

## Questions for Rudy

1. Hollow under-levelled on AUTO at stage 20 (one win in three): soften his second shape a little now, or look at it
   with the stage 12-20 re-check of decision 10.h? (My pick: with 10.h, one measurement for both.)
2. Stages 45-60: more enemies in the balance pass (builder's pick and mine)? Note it is not only Rook: four heroes
   won stage 60 every time before this change.
3. The first own socket at Lv.6 with the second shape, and decision 10.h's "first chip socket at Lv.5": I read 10.h
   as the ROUND socket for bought chips (Lv.10 today) moving to 5, so Lv.5 = a socket for a bought chip, Lv.6 = the
   weapon fires a new way. Two small moments one level apart. Is that what you want, or both at 5 or both at 6?
4. A weapon at Lv.5-9 on an old save loses its first small perk until Lv.10 (Rook: +3% crit) and at Lv.15-19 its
   second until Lv.20, while it gains the shape. That is the decision as written; the numbers above include it.
5. Tusk and Solstice cannot win stage 20 or stage 50 with the regular kit at all. For the balance pass?
