# Review 2 of "the first minutes" (a new player's eyes, and the numbers)

10 Dec 2026. Branch `review-fm` = main + the builder's work + review 1 (`review-fm1`) + this review's changes.
The builder's write-up is REVIEW-fm.md, review 1 is REVIEW-rv_fm1.md. Spec: DESIGN-DECISIONS.md rows 10.a, 10.b,
10.c, 10.f; SETTLED-2026-12-10.md; play notes 9, 10, 23, 26.

**Verdict: good to merge.** I filmed a brand-new save from the title screen to the end of stage 2 and looked at it
as someone who has never seen the game. The order is right and every step is clear. Four things were weak to the
eye; all four are changed here (looks only, no rule touched). The numbers were measured again from scratch, with a
weak player added: none of the three buildings is a trap and none is a must-pick.
Nobody has played it by hand or seen it on a phone yet. That is still the real test.

## The film

- Contact sheet, 24 frames in order: `captures_review/rv_fm2/first_minutes_contact_sheet.png`
  (the frames' file names are listed in `captures_review/rv_fm2/first_minutes_sheet_frames.txt`).
- The whole film, a picture every third of a second, 328 pictures: `captures_review/rv_fm2/film2/`
  (the first take, before my changes: `captures_review/rv_fm2/film/`).
- Made by `bash tools/dev/rv_fm2_film.sh` (480 x 960, real speed, a tool presses where a finger would).
- captures_review/ is not in git: the pictures are on this PC, in this worktree.

## What a new player now sees, frame by frame

| Frames | What is on screen | Clear where to tap, and why? |
|---|---|---|
| 1-2 | Title, TAP TO START | Yes. |
| 3 | Home: one stage card, one gold FIGHT, nothing else | Yes. Nothing competes. |
| 4-5 | Stage 1. "HOLD TO FIRE, DRAG TO FLY" for the first seconds. The base at the bottom is dark | Yes. The dark base reads as a big sleeping machine under the horizon (see "For Luna"). |
| 6 | Win card: stars, rewards, "Your base awaits", one gold BUILD | Yes. It reads as a reward, not a block. |
| 7 | Home for about half a second as it always looks | See question 1: the only frame where the game is not yet pointing. |
| 8 | Home dimmed, the hand on the Heroes button, "Your base awaits" | Yes. |
| 9 | Base page dimmed, the empty pad ringed, "Tap the empty pad" | Yes. |
| 10-12 | Three cards rise out of the pad and stand under the sleeping base. One line each. BUILD is grey until one is picked, then gold, and the small print names what comes back when | Yes. It now looks like an event (changed, see below). |
| 13 | The other two fold away, the building flies up to its pad | Yes. |
| 14-15 | A ring of light runs across the base, the page gets brighter, the building's card appears | It lands. About a second and a half of "look what you did". |
| 16 | "Back to Home", the hand on the Home button | Yes. |
| 17 | Home: FIGHT ringed, "Your base fights with you" above the stage card | Yes (changed: the words used to lie across the card). |
| 18-19 | Stage 2. The base is lit, the building glows on its pad, only the core is dark | Yes. |
| 20 | The world slows, a white hand points at the core, rings pulse on it. No words | Yes. |
| 21-23 | The tap: a burst from the base and from the hero, then the core shines and stays lit | It lands well. The best moment of the three minutes. |
| 24 | Normal win card: Next stage / Play again / Home | Yes. |

Timing on this PC: title to stage 1 about 12 s; stage 1 about 55 s; the walk about 12 s of taps (the tool is
quick; a person will take 20 to 30 s); stage 2 about 43 s, the lesson at second 35. No dead second found except
the half second of frame 7.

## What I changed (looks and timing only)

1. **The choice of three now stands under the base, and the base stays in the picture.** Before, the three cards
   stood in the middle of an almost black screen, right on top of the base: the pad they "rise from" and the base
   he is building on were gone, and half the screen was empty. Now the dark lets the sleeping base through at the
   top, its pad still breathing, the three cards stand under it, and the building is seen flying up onto its pad.
   On a screen too short for that (under about 880 high) it stays in the middle as before.
2. **No gold CHOOSE flashing after BUILD.** For a blink after BUILD the page's own "Your first building / CHOOSE"
   card showed, lit and gold, although he had just built. The choice now stays until the building has landed.
3. **"Your base fights with you" no longer lies across the stage card.** It covered the card's Enemies row. It
   stands just above the card. (The walk engine got one small new answer for this, `walk_clear`, for later walks.)
4. **The dim is a little deeper** (76% instead of 66%). On the dimmed Home the gold FIGHT bar was still the loudest
   thing on screen, louder than the lit Heroes button. **The pointing glove is drawn half again as bright** (light
   only, Luna's picture untouched): it was hard to see on the dimmed page.

Not changed: any rule, price, stage, enemy, reward, word, or anything an existing save sees. An older save never
meets the choice or the walk, so none of the four touches it.

Checked after the changes: Reduce motion (cards simply stand, the building simply on its pad), 480 x 854 (the
choice in the middle, as before), 480 x 1067 and 864 x 960 (under the base). Pictures:
`captures_review/rv_fm2/var_sheet.png`, `w1_wake.png`, `w1_sheet.png`.

## The numbers, measured again

Tool: tools/balance_sim.gd through `tools/dev/rv_fm2_measure.sh`. Kit: what today's economy gives at that stage.
Three pilots:
- **Test player**: the tool's own (flies under the bugs, dodges, quarter-second reactions).
- **Autopilot**: the game's AUTO. (Not in the game before stage 3; measured because the brief asks. The tool's
  first AUTO fight of a batch is a dud that never fires, before and after alike; it is left out, hence 29 and 9.)
- **Weak player** (new, `SIM_WEAK=12`): the test player with a thumb twelve times slower who decides twelve times
  less often. He lets a lot through. It is a made-up player, not a person; read it as "someone struggling".

"Shield left" and "hull left" = how much of the base was left at the end of the fight, on average.

**Stage 1, before (Shield Generator by default, the old lesson) and after (no building, base asleep)**

| Stage 1, 30 fights | Before | After |
|---|---|---|
| Test player | 30/30 won, 61 s, shield 100%, hull 100% | 30/30 won, 57 s, shield 100%, hull 100% |
| Autopilot | 29/29 won, 63 s, shield 100%, hull 100% | 29/29 won, 60 s, shield 100%, hull 100% |
| Weak player | 30/30 won, 90 s, shield left 60% (worst fight 14%), hull 100% | 30/30 won, 83 s, shield left 72% (worst 43%), hull 100% |

Stage 1 is not harder without the building. For the weak player it is slightly kinder, because the old lesson's
rush of nine extra Scouts is gone. No fix needed, none applied.

**Stages 2 to 5 with each of the three as the ONLY building**

Test player, 10 fights a row: every row 10/10, hull never touched.

| Test player | Before | Shield Generator | Armory | Repair Bay |
|---|---|---|---|---|
| Stage 2 | 45 s, shield 100% | 44 s, 100% | 44 s, 100% | 46 s, 100% |
| Stage 3 | 47 s, 100% | 47 s, 98% | 47 s, 99% | 46 s, 100% |
| Stage 4 | 78 s, 98% | 81 s, 98% | 80 s, 100% | 78 s, 100% |
| Stage 5 (Thornwing) | 124 s, 99% | 123 s, 99% | 121 s, 98% | 118 s, 100% |

Autopilot, 10 fights a row: every fight won (9/9 on stage 2, 10/10 on stages 3 to 5), shield left 100% and hull
100% in every row, for all three and before. On stage 5 the hero's health dipped to about 86-90% in every row.

Weak player (stages 2 and 5: 10 fights a row; stages 3 and 4: 30 fights a row):

| Weak player | Before | Shield Generator | Armory | Repair Bay |
|---|---|---|---|---|
| Stage 2 | 10/10, shield 47%, hull 100% | 10/10, 56%, 100% | 10/10, 54%, 100% | 10/10, 54%, 99% |
| Stage 3 | 29/30, shield 26%, hull 97% | 30/30, 27%, 97% | 29/30, 27%, 96% | 30/30, 25%, 98% |
| Stage 4 | 18/30, shield 2%, hull 46% | 16/30, 2%, 35% | 13/30, 0%, 25% | 15/30, 6%, 49% |
| Stage 5 | 0/10 | 0/10 | 1/10 | 0/10 |

**Read plainly:**
- **Each of the three holds on its own.** For a normal player and for the autopilot there is no difference at all.
- **No choice is a trap and none is a must-pick.** Even for the weak player the three sit within a few fights of
  each other and of "before" (stage 4: 16, 13 and 15 wins of 30, against 18 before; with 30 fights a gap of 3 to 5
  is chance). If anything the Armory is the least forgiving for someone who lets everything through (it gives the
  base nothing), which is what one would expect, and it is small.
- The weak player loses stage 5 every time, before and after alike. That is the made-up player being very weak,
  not this change.
- At level 1 a building is a small thing (8% shield, 1.5% mended a wave, 3% damage). The choice matters for
  "it is MY base", not for winning. That fits the spec ("all the choices are safe picks").
- Nothing was retuned. No enemy number was changed.

A note on review 1's table: my first run had the same kind of print mistake (a column read wrong when a number had
two digits). Fixed in my script before the numbers above were taken; the raw lines are in
`captures_review/rv_fm2/measure.txt` and `measure_weak34.txt`.

## Home shortcuts (note 23)

Home captured on saves at stage 2, 8, 12 and 20 (`captures_review/rv_fm2/short_sheet.png`):

| Save at stage | Top right shows |
|---|---|
| 2 | nothing yet (no hole, no empty frame) |
| 8 | GIFTS, at the right edge |
| 12 | RECRUIT, GIFTS, side by side at the right edge (Lab is not open: no gap where it will stand) |
| 20 | RECRUIT, LAB, GIFTS |

No hole, and the order holds: Lab took its place between the other two when it opened.

## Checks run

- Quick check: **SMOKE OK**, 0 failures, with a new block `rv_fm2:` (9 checks) at the end of tools/dev/smoke.gd.
- Long check, alone in save folder rv_fm2, on the final code: **MODES OK, 78 of 78**.
- override.cfg deleted. Nothing merged into main, nothing pushed, no APK.

## What was NOT checked

- A phone, a finger, a real first-time player. The film was driven by a tool that knows where to press, so it
  cannot show hesitation. That is exactly what the wife's fresh-eyes test is for.
- Sound.
- The film was made with the Armory only (and one walk with the Repair Bay, one with the Shield Generator under
  Reduce motion). The stage 2 lesson was filmed with the Armory only.
- In my film the lesson came on the last wave with the bugs far from the base (the tool's flyer keeps them away),
  so "the wave is blown away" was not seen, only the hand, the burst and the core lighting. Review 1 saw the same.
- Screens between 854 and 960 high: the choice switches from "middle" to "under the base" at about 880; I looked
  at 854, 960 and 1067, not at the switch itself.
- Battery saver after my changes (Reduce motion was looked at; they share the same code path).
- The weak player is made up. Its numbers say "the three are alike", not "a struggling person wins stage 4".

## Open questions for Rudy

All of the builder's and review 1's questions stand. From a new player's eyes I would put these first:

1. **The half second on Home before the walk points** (frame 7). Home arrives looking normal, gold FIGHT and all,
   then dims. A quick thumb can tap FIGHT in that gap and play stage 2 with no building. My view: close it (dim
   from the first frame on that one visit). It is small, but it is the only moment in three minutes where the
   game is not leading. Not done here because it touches how Home opens; say yes and it is a short job.
2. **The win card of stage 1.** "Your base awaits" is small grey-white text over a big gold BUILD. It works. If
   you want it to feel more like a prize, the line could be bigger or gold. Wording is yours.
3. **"LEVEL UP 270"** shows on the new building's card the moment it lands, and he has 25 coins. It is true and it
   teaches there is more, but it is the first thing he cannot afford. Fine, or hide the price until he can pay?
4. **Home's stage card on that first visit says "New base slot: Slot 2, after stage 5"** before he has built on
   slot 1. True, harmless, but an odd first thing to read about the base. Leave it, or keep that line back until
   the first building stands?
5. **Card order**: built as Shield Generator, Repair Bay, Armory; SETTLED says Shield Generator, Armory, Repair
   Bay (review 1's question, still open).
6. **The pointing glove drawn brighter** and **the deeper dim** are my calls; say if you want them back.

## Asks for Luna

Nothing blocks.
- **The pointing hand.** The walk uses her new dark glove; the stage 2 lesson uses her older white hand. In the
  film the white hand is far easier to see, and the two do not look like the same game. One light, rim-lit hand
  for both would be best (same size and fingertip place as icons/tutorial_pointer.png). Until then the glove is
  drawn brighter by code.
- **The sleeping base in stage 1** (frame 4-5 of the sheet). It reads as a dark machine under the horizon, which
  is right, but it is close to a plain silhouette. Her eye on whether 37% is the right darkness, or whether one
  tiny cold standby light on the dome (painted, not code) would say "asleep" better than "off".
- **The three choice cards** now stand under the base with the pad glowing above them. A painted socket ring for
  the pad (the builder's ask) matters more now that the pad stays on show.

## Files

- Looks: base_tab.gd (the choice under the base, the veil, the choice stays until the building lands),
  guide_walk.gd (walk_clear, the dim, the brighter glove), hub.gd (walk_clear for the last step).
- Tools: tools/dev/rv_fm2_film.sh (the film), rv_fm2_run.sh, rv_fm2_measure.sh (the numbers);
  tools/dev/rv_fm_drive.gd got RW_FILM (a picture every n frames); tools/balance_sim.gd got SIM_WEAK (a weak test
  player) and prints "hull left / shield left" for an older save too.
- Checks: tools/dev/smoke.gd, block `rv_fm2:` at the end.
