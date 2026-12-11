# REVIEW-gas: the Thornwing's poison is gas (decision 10.d, 10 Dec 2026)

> **Reviewed 10 Dec: REVIEW-rv_gas.md.** The review changed the look after this report was written: the puffs are
> tinted to the front piece's green and fainter (one cloud, not a row of bushes), the front piece is no longer
> squashed at birth, the warning's wisp lies where the cloud's rim will be, the gas ends 3 px inside the lane's edge
> (thinning over 18 px), and the drops are left out until Luna's clean ones are in. Where the two reports differ,
> that one is right.

Rudy's play note 25: the vine wall is static, its joints show, he dislikes code lines; "maybe smoke". Agreed with
ChatGPT and Luna (SETTLED-2026-12-10.md): the poison is GAS, born at the Thornwing's mouth. Luna painted the pieces
(art_src/thornwing_gas). This build puts them in the fight.

**In one line:** the wall looks different, it does not PLAY different. Where the gap is, how wide it is, how fast the
wall falls, what it hurts and how much are the lines of code they were; only the drawing changed.

## What you see now

1. **Warning (while it rears, 0.95 s as before).** Gas gathers at its mouth (Luna's round burst, growing). A thin
   glowing wisp of gas lies across the sky where the cloud will fall, open where the lane will be, and a small column
   of gas stands at each side of the lane. The dotted line and the two short posts are gone (both were lines drawn
   by code).
2. **Birth.** The burst swells out of its mouth for a moment (0.12 s), then the cloud spreads from the Thornwing to
   both edges of the screen in 0.6 s while it falls and thickens. The wisp still shows where the cloud has not come
   yet. (The vine wall took 0.45 s to spread.)
3. **The cloud.** Luna's front piece rides the wall with its bright rim on the lower edge: the leading edge. A second
   copy lies behind it, mirrored, drifting the other way. Behind both, her cloud puffs (three shapes), one every 46 px,
   each drifting, turning and breathing in size and strength on its own clock, so no two move alike; a thin row of
   puffs lies over the front so it is never one flat sheet; small drops fall from the rim.
4. **The lane.** Everything thins to nothing over 26 px and is gone at the lane's edge. Her tall column of gas stands
   at each edge, the brightest part (where the vine knots stood).
5. **The end.** Once the wall is past the hero (or the Thornwing is dead) the gas swells, lifts a little and thins
   away in 0.4 s. A thinning wall does not hurt (as before).

- **Reduce motion:** the gas is there, nothing drifts or turns; it fades in instead of spreading, the drops hang still.
- **Battery saver:** every second puff, no second front, no thin row over it, no drops.
- **The old vine wall is kept** behind a switch: `const THORN_GAS := true` in battle.gd (false = vines), and it also
  comes back by itself if one of the gas pictures is missing.

## What you see is what hurts (measured)

The wall hurts the hero when its middle is within 22 px of his middle (above or below) and his middle is more than
38 px from the lane's middle. The gas was laid on those lines, then measured in the saved pictures by colour
(tools/dev/gas_measure.gd):

| | where it hurts | where the gas is plain to see |
|---|---|---|
| lower edge (the leading edge) | 22 px under the wall's middle | 23 px under (20 to 31 along the wall; the furthest are the drops) |
| upper edge | 22 px above | 18 to 22 px above for half the wall; the puffs' tops reach up to 37 |
| lane, left edge | the gap's edge; he is hurt once his side is about 4 px inside it | 6 px before the gap's edge (x 276 for an edge at 282) |
| lane, right edge | the same | 4 to 5 px before it (x 382 to 383 for an edge at 378) |

So the gas stops 4 to 6 px short of the gap's edge on both sides, and the hero is hurt only once his side is about
4 px past that edge: he is never hurt where no gas shows, and a touch of his side on the cloud's very edge is
forgiven (as it was with the vines). The upper edge is uneven on purpose
(it is the puffs' tops): some puffs rise about 15 px above the line that hurts. That is the side the wall has already
left behind, and those tops are thin.

## Did the fight change? No.

- **A seeded fight, step for step** (tools/dev/pn_fight_phase.gd, stage 5, the autopilot, traced every 100 steps: the
  dice, the hero's place and health, the boss's health and place): three seeded fights (dice 1, 2 and 3; 448 to 566 trace lines each, one every 20 steps) are THE SAME LINE FOR LINE with the gas and with the vine wall: the same dice, the same path of the hero, the same boss health, won at the same step (9629, 8917, 11260). This is the proof that nothing that plays has moved.
- **30 fights each way, stage 5, today's kit** (tools/balance_sim.gd; these fights are NOT seeded, so two batches
  differ a little by luck):

| | wins | hero's lowest health, average (worst) | fight time | boss fight |
|---|---|---|---|---|
| before, played by hand ("human") | 30 / 30 | 96% (81%) | 120 s | 28 s, hero lost 4% |
| gas, played by hand | 30 / 30 | 97% (81%) | 123 s | 32 s, hero lost 3% |
| before, AUTO | 30 / 30 | 87% (42%) | 124 s | 30 s, hero lost 12% |
| gas, AUTO | 30 / 30 | 84% (61%) | 122 s | 28 s, hero lost 16% |

  All 120 fights were won. AUTO's average is 3 points lower with the gas and its worst fight 19 points better: that
  is luck between two unseeded batches (the seeded fights above are identical), not the gas.

- Smoke test: the same wall hits the same hero at the same step for the same health with the gas and with the vines,
  and the dice stand where they stood; the rule that hurts is checked word for word.

## What it costs

Measured with the Thornwing, 41 bugs on screen and a wall falling a little over half the time
(tools/dev/gas_perf.gd, 1200 frames, window 480 x 960, this PC):

| | the wall's own drawing | the whole field's drawing | 2D draw calls a frame |
|---|---|---|---|
| vine wall (before) | 0.051 ms | 1.96 ms | 550.7 |
| gas | 0.082 ms | 2.04 ms | 556.5 |
| vine wall, Battery saver | 0.060 ms | 1.90 ms | 524.1 |
| gas, Battery saver | 0.069 ms | 1.95 ms | 522.5 |
| gas, Reduce motion | 0.082 ms | 2.01 ms | 554.2 |

(A second pair of runs: gas 0.086 / 2.09 ms, vines 0.052 / 2.04 ms.) The gas costs about 0.03 ms of script and 6
draw calls a frame on average; with a wall on screen about 0.05 ms and 10 draw calls. Far inside the 1 ms allowed.
On Battery saver it costs the same as the vines.

Honest limit: the time between two frames could not be read on this PC (the window is paced at 33 ms whatever is
drawn, as CLAUDE.md warns when the screen sleeps), so the cost is the script time and the draw calls, not a frame
rate. NOT measured on a phone.

## The pieces and what was done to them

tools/cut_thorn_gas.gd (run it, then `--import`) writes fx/boss/thorn_gas_*.png. Nothing is redrawn: the black is
keyed to see-through by brightness alone (smoke keeps its soft edges, no hard matte), then cropped, scaled and faded.

| Luna's file | used as | what the cutter does |
|---|---|---|
| thorn_gas_front.png | the cloud's leading edge, the second copy behind it, and (a thin strip of its bright rim) the warning's wisp | ends fade over 20% so copies cross-fade with no seam; fades to nothing toward its top edge (her cloud runs off the top of the picture, which gave a straight cut) |
| thorn_gas_puff_1, 2, 4 | the cloud's body and its uneven top | cropped to the square round what is lit; the faintest haze fades at the square's edge |
| thorn_gas_puff_3 (tall column) | the column at each side of the lane, small in the warning | the same |
| thorn_gas_puff_5 (round burst) | the gas gathering at its mouth and the burst it is born from | the same |
| thorn_gas_drip_1..3.webp | small drops falling from the rim | keyed and cropped; they are the low-quality copies, so they are drawn only 8 px wide (fine at that size) |
| thorn_vine_strand_veins.png | NOT used | a vine behind the gas brought the old wall's look back; left out |

In the fight the pieces are only placed, scaled (the front is drawn a little flatter than painted: 256 x 58 for a
4 : 1 picture, so the cloud is as tall as what hurts), mirrored, turned, faded and moved. No tint: her green as painted.

## Code

- battle.gd, the block "THE POISON IS GAS" just above `_thorn_draw_walls` (constants `THORN_GAS*`, functions
  `_thorn_gas_*`, `_thorn_hash`). Touched outside it, all inside the Thornwing's own code: `_thorn_reset` loads the
  pictures; `_thorn_sig` notes the mouth's height on the wall ("oy", read by the drawing only); `_thorn_draw` draws
  the gas warning in place of the dotted line and posts; `_thorn_draw_walls` draws the gas, or the vine wall as it was.
- The gas rolls none of the fight's dice: every "random" number of a puff is worked out from the wall's gap and the
  puff's place, so it is the same every frame and a seeded fight plays the same.
- Test dial: `SIM_THORN3_OFF=gas` plays the vine wall (the "before" pictures were taken this way, on this build).
- New tools: tools/cut_thorn_gas.gd, tools/dev/gas_capture.gd (the wall picture by picture), tools/dev/gas_measure.gd
  (where the gas ends in a picture), tools/dev/gas_perf.gd (what the wall costs).
- Smoke: one block at the end, `_check_gas`. SMOKE OK (0 failures). Long check: MODES OK, 78 of 78.

## Pictures (captures_review/gas/, 480 x 960)

- `sheet_1_warning_birth.png` warning early, late, the last step before the breath, the breath (steps 20, 45, 56, 58).
- `sheet_2_birth_spread.png` the burst at its mouth and the cloud spreading (steps 62, 68, 76, 90).
- `sheet_3_fall_lane.png` mid-fall twice, then the wall reaching the hero's line with him in the lane (150, 250, 365, 375).
- `sheet_4_lane_end.png` past the hero, then thinning away over the dome (385, 430, 440, 456).
- `strip_motion.png` the band alone, 8 frames 0.2 s apart: the puffs turn, drift and breathe, the front slides.
- `side_045 / 068 / 090 / 250 / 375 / 440.png` before (left, the vine wall) and after (right, the gas) at the same step.
- `sheet_before.png` the vine wall at four of those steps.
- `sheet_hit.png` the hero standing OUTSIDE the lane: untouched at steps 350 and 356, hit at 358 (health 100% -> 83%,
  the moment the bright rim reaches his middle), 364.
- `sheet_reduce_motion.png`, `sheet_battery_saver.png`.
- Every single picture is in `after/`, `before/`, `strip/`, `reduced/`, `saver/`, `hit/`.

## Not checked

- Not seen on a phone, not played by hand. All pictures are from this PC at 480 x 960.
- Frame rate on a phone with the gas on screen (script time and draw calls only, on this PC).
- The Thornwing grown (Horde, Boss Rush, Expedition) uses the same wall; only stage 5 was pictured.
- Two walls on screen at once (an angry Thornwing can breathe a second before the first is gone): it draws, but was
  not pictured.
- A window wider than the field: the front piece runs past both sides as the vine wall did; the puffs stop about
  44 px outside the field.

## Open, for Rudy

1. **Does it read as gas?** On the PC it reads as a rolling bank of green smoke with a glowing lower edge. The puffs
   are richly detailed, and at 50 to 75 px some look a little leafy, like a hedge. If it reads that way on the phone,
   the fix is Luna's (softer puffs), not code.
2. **The column at each side of the lane** is the brightest part and marks the lane. Keep, or should the lane's edge
   be plain soft cloud?
3. **The drops** are small and easy to miss. Keep small, ask Luna for clean ones, or drop them.
4. **The ring and sparks at its mouth** when it rears and breathes are older effects (Luna's glow, and a code spark
   burst), left as they were: they are outside this job.

## For Luna (only if Rudy minds)

- Puffs 1, 2 and 4 at 50 to 75 px on screen: the inner swirls and dark veins read as leaves at that size. Ask: the
  same three puffs again, softer, with fewer and larger swirls and no dark lines inside, 512 x 512 on plain black.
- The front piece runs off the top of its picture. Ask (optional): the same front with 25% of empty black above the
  cloud, so its own top can be used instead of a fade.
- The three drops as clean 64 x 128 PNGs (the .webp copies are blocky when enlarged).
