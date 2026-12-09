# REVIEW rv_c1art: the independent review of Luna's combat art (c1art)

9 Dec 2026, branch review-c1art, not pushed. The builder's own write-up is REVIEW-c1art.md (its "Review" section at
the end points here).

## In short, in plain English

- Luna's two crack pictures for the dome are IN and they fit: inside the dome, no dark edges, clearly better than the
  code-drawn cracks.
- Luna's smoke wisp is IN, with one fix by the reviewer: it was invisible on the bright ice planet.
- Luna's ring for the enemy shots is NOT in (confirmed: too thin at shot size). The code stand-in stays; the repaint
  ask is in REVIEW-c1art.md, "For Luna".
- Nothing about money, rewards, unlocks, difficulty or damage changed. No new text on the fight screen.

## What I checked (my own pictures, all looked at)

- I read every changed line and the cutter.
- The cracks: no crack pixel outside the core's outline or on the rim; no dark fringe (0 dark-coloured pixels in
  either file; also looked at on a pale background). In real fights at 45% and 20% hull and through the fall, they
  read clearly better than the code zig-zags: on the plain core, on Fortress and on Prospector (the one the builder
  had not captured), moving, with Reduce motion, with Battery saver, at x1.5 speed, on a short screen (480 x 800), a
  tall one (480 x 1100), at phone sharpness (864 wide), and on three planets (Rust Field, the ice of Halo Verge
  stage 35, the lava of stage 22).
- The hostile shot: I cut Luna's ring again and looked at it at 10 to 48 px in three colours. Under about 20 px the
  rim is a hairline and the flare is gone. Rightly left out; the PNG is not in the game.

## One real problem found and fixed: the wisp vanished on bright ground

On the ice planet Luna's pale wisp could not be seen at all: worse than the code puffs, which had a dark heart.
Fix (backdrop.gd, WISP_SOOT and WISP_SOOT_W): her own wisp picture is drawn a second time underneath, tinted
near-black and half again as wide, as its soot. Nothing is redrawn: it is her picture, tinted. It now shows on ice as
dark smoke, and still as pale smoke on dark ground. One more picture drawn, only under half a hull.
A smoke check was added for it (the dark copy exists and is drawn before the pale one).

## For Rudy to look at (taste, not bugs)

- On Fortress the cracks run over the armour plates as well as the glass. It reads as "the armoured dome is
  cracked"; I left it in. If he dislikes it, the ask for Luna is a crack pair painted for the Fortress core.
- Both crack pictures cross the dark round "eye" at the front of the dome (the heavy one puts two sparkles in it).
  Fine at fight size.
- Under a quarter hull the heavy cyan cracks on the red light are the loudest thing at the bottom of the screen.

## Pictures (captures_review/rv_c1art/, git-excluded)

- rv_preview_cracks.png: the two overlays on core.png, on dark and on pale ground. rv_preview_wisp.png: the wisp.
- sheet_A.png: code cracks against Luna's: plain (code, hers), Fortress (code, hers with Reduce motion), Prospector;
  45%, 20%, two moments of the fall.
- sheet_B.png: Battery saver, x1.5 speed, the ice planet (the wisp invisible: BEFORE my fix), the lava planet.
- soot_st35/, soot_st12/: AFTER the wisp fix, ice and rust.
- sheet_sizes.png: 480 x 800 and 480 x 1100. sheet_misc.png: Battery saver and phone sharpness.
- rv_ring_sizes.png, rv_ring_cut.png: Luna's ring at shot sizes.

## Checks

SMOKE OK (0 failures) on the final code; the long check of every mode: see the structured report.

## NOT checked

- A phone.
- Frame cost: not measured (two or three extra pictures drawn, only while the hull is under half).
- Old saves: nothing in this change reads or writes the save, so none were tried.
- War Machine and Lifeline dressed cores by the reviewer (the builder's pictures only).
- The hostile ring in real fights by the reviewer (judged from the cut picture at shot sizes, which was enough).
- The wisp's dark copy on other planets than ice, rust and lava.
