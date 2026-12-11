# REVIEW-rv_gas: second look at the Thornwing's gas (decision 10.d, 10 Dec 2026)

The builder's report is REVIEW-gas.md. This is the independent review: I did not take his numbers, I ran my own.
Branch `review-gas` = main (as of the q_boss / q_aim / q_chips merges) + his branch + the fixes below.

**Verdict: good to merge.** The gas plays exactly as the vine wall did, and after the fixes it reads as one rolling
cloud. Nobody has seen it on a phone or played it by hand; that is Rudy's.

## 1. Did anything that plays change? No (my own proof)

- **The diff.** Against main, battle.gd differs only inside the Thornwing's wall code: the new gas block, three
  small hooks (`_thorn_reset` loads the pictures, `_thorn_draw` draws the gas warning, `_thorn_draw_walls` draws the
  gas) and one more number noted on a wall ("oy", the mouth's height, read by the drawing only). `_thorn_tick` (what
  hurts) and `_thorn_threat` (what the autopilot reads) are untouched. Everything else in the branch is the cutter,
  the pictures, tools, the smoke test and two reports.
- **Seeded fights, letter for letter against MAIN's own battle.gd** (tools/dev/rv_fight_trace.gd, stage 5, AUTO).
  Not "gas on / gas off" in the same file: main's real file was put in place for the "before" runs.
  - With the tool's usual strong hero the Thornwing dies after one wall, so I gave the tool a weaker kit
    (new dials FT_LV / FT_TIER / FT_WLV; hero Lv.3, no stars, weapon Lv.1) and made it print the Thornwing's own
    counts. Four seeds, 31 to 41 lines each, 2 to 5 walls and 5 to 10 fans of spines a fight, 16 walls in all:
    **identical to main, every line** (won at steps 11738, 8887, 11859, 10461).
  - Before main moved on, the same on the older main: 3 seeds with the weak kit + 3 with the strong kit, identical.
- **30 fights each way, stage 5, today's kit** (tools/balance_sim.gd; NOT seeded, so batches differ by luck):

| | wins | hero's lowest health, average (worst) | time |
|---|---|---|---|
| main, by hand ("human") | 30 / 30 | 98% (81%) | 123 s |
| gas, by hand | 30 / 30 | 93% (61%) | 123 s |
| main, AUTO | 30 / 30 | 82% (35%) | 122 s |
| gas, AUTO | 30 / 30 | 90% (61%) | 125 s |

  By hand the gas batch came out 5 points lower, on AUTO 8 points higher: opposite ways, so it is luck between
  unseeded batches, not the gas (the bots do not see pictures, and the seeded fights are identical). All 120 won.

## 2. What you see against what hurts (overlay pictures, tool only)

tools/dev/gas_capture.gd got a switch `GAS_OVERLAY=1` that draws, over the picture, where the hero is hurt
(red = where his MIDDLE is hurt, white = the same as a solid thing his body would touch, blue = the lane's edges).
It lives in the capture tool; nothing of it is in the game (the smoke test checks that).
Pictures: `captures_review/gas/rv_sheet_4_what_hurts.png`, `rv_ov_fall.png`, `rv_ov_lane.png`, `rv_ov_hit.png`,
`rv_ov_birth.png`, also with the lane on the other side near the screen's edge (`rv_overlay/left_*.png`).

- The gas covers the white box everywhere; the lane between the blue lines is clear.
- Measured in the pictures (tools/dev/gas_measure.gd, three moments): the cloud's glowing lower edge lies 23 to 24 px
  under the wall's middle (it hurts at 22). At the lane the gas is plain to see up to x 276-278 on the left and from
  x 382-383 on the right; the hero is hurt once his side reaches 278 / 382. **He is not hurt where no gas shows.**
- The hero standing outside the lane: untouched with the wall 24 px above his middle, hit (100% -> 83%, poison)
  within the next four steps, the moment the bright rim reaches his middle (`rv_ov_hit.png`).
- Forgiving, as it was with the vines: the hero's head is already in the cloud when the rim reaches his middle and
  he is hurt (the rule counts his middle, not his helmet). So the gas never hurts EARLIER than it looks; if anything
  a moment later.
- One thing that is as it always was: the wall can hurt across its whole width from its first moment, while the
  cloud takes 0.7 s to spread from the mouth to the screen's edges (the vine wall took 0.45 s). In that time the
  thin wisp marks the line. The wall is then still up by the Thornwing, far above where the hero flies.

## 3. How it looked, and what I changed

Looking at the builder's pictures the way Rudy would on a phone, the gas did NOT yet read as gas: it read as a
hedge, a row of round emerald bushes standing on a glowing ruler line. Causes, and the fixes (all in the gas block of
battle.gd; Luna's pictures are only tinted, faded, cropped and placed, nothing is redrawn):

| What was weak | Fix |
|---|---|
| Her puffs are emerald, her front piece is olive green; at full strength each puff stood out as a separate ball | Puffs and lane columns tinted to the front's hue (`THORN_GAS_TINT`) and drawn fainter (`THORN_GAS_PUFF_A` 0.55, `THORN_GAS_COL_A` 0.8); the mirrored front copy behind is stronger (0.75, was 0.5). Now it is ONE cloud with a lumpy, moving top |
| At birth her front piece was squashed to 55% of its height (a flat smear) | The front now keeps its shape (never under about 0.8 or over 1.15 of its painted height) and thickens in STRENGTH instead |
| The warning's wisp was 26 rows of her picture squashed into 7 px, and lay 22 px ABOVE where the cloud's rim then appeared: two parallel lines at birth | The wisp is a thin strip of her bright rim in its own shape (5 px) and lies exactly where the cloud's rim will be: the cloud grows onto it |
| The two small columns of the warning hung above the line like two little bushes | They stand on the wisp, rising from it |
| After making the puffs fainter the gas was too thin to see where the hero starts to be hurt at the lane (7 px short) | The cloud now thins over 18 px (was 26) and ends 3 px inside the lane's edge (`THORN_GAS_LANE_IN`); measured again: gas shows where it hurts, to within 2 px. 90 of the lane's 96 px stay clear |
| The drops under the rim (her low-quality copies, 8 px) read as small sprouts hanging below the line that hurts | Left out for now (`THORN_GAS_DRIPS := 0`); asked of Luna as clean pictures |

Before / after of the review: `captures_review/gas/rv_zoom_b0.png` (builder) against `rv_after_z4.png`;
the whole sequence: `rv_sheet_1_warning_birth.png`, `rv_sheet_2_fall_lane.png`, `rv_sheet_3_end.png`;
motion: `rv_strip_motion.png` (four moments 0.4 s apart: the top rolls, the front slides);
vine wall against gas: `rv_before_after_z.png`.

What I checked and found fine:
- **Does it move?** Yes: the two fronts slide opposite ways, every puff drifts, turns and breathes on its own clock.
- **Seams, hard edges, a rectangle showing through?** None found. The front's copies cross-fade; the top is soft.
- **Repeated identical puffs?** Three shapes, each turned, mirrored and sized differently; no two alike side by side.
- **Her art distorted?** Front: 0.82 to 1.13 of its painted height. Puffs: never (they grow evenly). The lane
  columns breathe 6% taller. Wisp: its own shape.
- **Reduce motion** (`rv_sheet_5_reduce_motion.png`): the gas is there, nothing drifts, it fades in whole.
- **Battery saver** (`rv_sheet_6_battery_saver.png`): thinner cloud (every second puff, one front), lane still plain.
- **480 x 854** (`rv_sheet_854.png`): the same, the wall ends above the dome as it should.
- **The old look**: with `const THORN_GAS := false` the vine wall, its dotted line and posts come back
  (`rv_switch_off_z.png`); also with the test dial `SIM_THORN3_OFF=gas`.

## 4. What it costs (my own run)

tools/dev/gas_perf.gd, the Thornwing + 41 bugs, a wall on screen nearly all the time, 1200 frames, 480 x 960:

| | the wall's own drawing | the whole field's drawing | 2D draw calls |
|---|---|---|---|
| vine wall | 0.083 ms | 2.00 ms | 535 |
| gas | 0.128 ms | 2.03 ms | 537 |
| vine wall, Battery saver | 0.039 ms | 1.94 ms | 536 |
| gas, Battery saver | 0.046 ms | 1.97 ms | 538 |
| gas, Reduce motion | 0.128 ms | 2.06 ms | 534 |

About +0.05 ms and 2 or 3 draw calls a frame: far inside the 1 ms allowed. As the builder found, the time BETWEEN
frames cannot be read on this PC (the window is paced at 33 ms whatever is drawn), so this is script time and draw
calls, not a frame rate.

## 5. Tests

- Smoke: SMOKE OK (0 failures) on the branch after merging the newest main; new block `rv_gas` at the end
  (`_check_rv_gas`: one cloud, her art in its own shape, gas where it hurts at the lane, no drops, the overlay in
  the tool only, the gas block rolls no dice and reads nothing of the hero).
- Long check: tools/dev/modes_check.gd run alone on the final code: MODES OK, 78 of 78.
- The smoke test of main and of the gas were in conflict at the end of the file (everyone adds there): resolved
  by taking main's file whole and putting the two gas blocks after it.

## 6. Not checked

- **Not seen on a phone, not played by hand.** Every picture is from this PC.
- Frame rate on a phone.
- The grown Thornwing of Horde / Boss Rush / Expedition (same wall code) was not pictured; nor two walls at once,
  nor a window wider than the field.
- The 30-fight batches are not seeded (see section 1).

## 7. For Rudy

1. **Does it read as poison gas on the phone?** On the PC it now reads as a rolling green bank with a glowing lower
   edge. Some of her puffs still show round swirls (like a rose) when you look closely; softer puffs from Luna would
   finish it (asked below). Not a blocker.
2. **The cloud is a band, not a funnel.** It is born at his mouth and spreads sideways along the line while it
   falls; it does not widen from a point all the way down, because the wall hurts across the whole width from its
   first moment (the rule we were told not to touch). Say if you want the true funnel: that changes the rule.
3. **The glowing lower edge is a straight line** (it is Luna's rim, not code, and it is the line that hurts).
   If you would rather have a ragged lower edge, that is a new front piece from Luna.
4. **The square sparks at his mouth** when he breathes (visible for a moment inside the burst) and the thin ring are
   older effects. The sparks are code-drawn dots; removing them touches the fight's dice, so I left them. Say if
   they should go (it needs its own careful change).
5. **No drops** under the cloud for now. Bring them back when Luna's clean ones are in, or leave them out for good?
6. Back to the vine wall: `const THORN_GAS := false` in battle.gd.

## 8. For Luna (exact asks)

1. **Puffs 1, 2 and 4 again, softer** (512 x 512, plain black): the same shapes, but fewer and larger swirls, no
   dark lines inside, no bright crisp lobe edges, and in the SAME olive-yellow green as thorn_gas_front.png (the
   puffs are emerald, the front is olive; today a tint in code brings them together). On screen they are 50 to 75 px.
2. **The three drops as clean PNGs**, 64 x 128, plain black, the front's olive green (the .webp copies are blocky).
   Until then no drops are drawn.
3. Optional: **the front piece with about 25% empty black above the cloud** (today it runs off the top of the
   picture, so its top is faded in the cutter instead of using her own edge).
4. Optional: **the round burst (puff 5) in the front's olive green**, so it melts into the cloud it turns into.
5. Not used: thorn_vine_strand_veins.png.

## 9. Files

- battle.gd: the gas block ("THE POISON IS GAS"); the review's changes are marked `rv_gas`.
- tools/dev/gas_capture.gd: `GAS_OVERLAY=1`, `GAS_GAP=n`. tools/dev/rv_fight_trace.gd: `FT_LV`, `FT_TIER`, `FT_WLV`,
  prints the Thornwing's counts at the end.
- tools/dev/smoke.gd: `_check_rv_gas` at the end.
- Pictures: captures_review/gas/rv_* (not in git; they live in this worktree's folder).

Long check (tools/dev/modes_check.gd, run alone on the final code): **MODES OK: 78 of 78 cases passed.**
