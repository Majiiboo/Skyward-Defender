# REVIEW follow3: the seven agreed fixes (9 Dec 2026)

ChatGPT and Luna looked at the captures of combat Pass 1 and of the Heroes page and agreed on seven small fixes.
This is those seven and nothing else. Built on its own branch, not pushed. The build number is unchanged.

- No price, reward, unlock, difficulty, damage number or timing was changed. No new text on the fight screen.
- No art was redrawn: Luna's pictures are only keyed, tinted (a brightness curve), placed and scaled.
- Checked on the PC only: SMOKE OK (0 failures), the long check (see the end), and before/after pictures of every
  fix, all looked at (`captures_review/follow3/`). NOT checked: a phone.

## The seven, in plain words

### 1. The heavy dome cracks are less neon
Under a quarter hull Luna's heavy cracks were bright cyan on the red warning light: that read as electricity, not as
broken glass. They are now cut at about 70% of their light. The places where the cracks branch (her brightest
pixels) stay a touch brighter than the lines, so the fracture still catches light.

| | Before | After |
|---|---|---|
| Heavy cracks, average light | 1.00 | 0.70 (lines 0.60, junctions up to 0.86 to 0.90) |
| Fine web (under half a hull) | 1.00 | 1.00: the file is byte for byte the same |

How: one brightness curve in the cutter (`tools/cut_base_wounds.gd`, numbers in `CRACKS`, `JUNC_FROM`, `JUNC_FULL`).
The cracks are exactly as solid as before (their see-through is untouched), only less lit. The dimming in the base
fall still applies on top.
Verdict from the pictures: reads as cracked glass now; the junctions still glint.

### 2. The runner's lane is quieter inside
(The brief called it the "boss attack lane"; the lane with edges and direction arrows in the fight is the gold lane a
runner comes down, so that is what I changed. Say so if another lane was meant.)
The flat gold light between the edges is lowered to 45% of what it was. Luna's arrows painted inside the lane keep
all of their brightness, and the two edge lines and the arrowheads at the top (the warning sheet) are untouched.

| Lane brightness inside (screen, 0 to 1) | Before | After |
|---|---|---|
| lane just announced | 0.30 | 0.20 |
| half way | 0.35 | 0.23 |
| runner about to come | 0.41 | 0.27 |

(Measured on real fight frames, so bugs and shots inside the strips make it approximate: about a third less light
overall, the flat fill alone 55% less.)
How: a second copy of her lane picture made by a brightness curve (`tools/cut_lane_quiet.gd` ->
`fx/pack2/lane_quiet.png`); the fight takes it when it is there. Her original picture is unchanged.
Verdict: clearly lower, the arrows and edges read as before. Also looked at on the bright grid planet (stage 52).

### 3. The critical hull arc stands apart from the red glow
What I found: it was worse than "red on red". The fight draws the hull arc first and the base after it, and the big
red warning light behind the dome is wide enough to lie OVER the top of the arc. So the remaining hull was being
washed red by the very light that says "critical".
Now, under a quarter hull: the remaining pieces are drawn once more on top of that red light, each on a dark
keyline, in a paler, hot colour with a near-white line along its middle. The short far-apart pieces (the shape
that says "critical" without colour) are unchanged, and the colour token of the state is still the warning red.
Verdict: the remaining hull is now the clearest thing in the red area, at 20%, 15% and 6%, with Reduce motion and
on battery saver. It is pale pink-white rather than red: if that is too far from "warning red", `HULL_HOT_K` in
backdrop.gd (0.6) is the one number to lower.

### 4. The base fall's brightest moment is a little softer
Only the first burst: the flash inside the dome as it gives way (0.42 -> 0.28) and the warm ring that goes out from
it (80% of its light). The shards, the pods popping one by one, the dying light, the 1.25 seconds and the tap to
skip are untouched.

| The area round the base in the brightest frame | Before | After |
|---|---|---|
| average brightness | 0.57 | 0.49 (15% less) |
| share of near-white pixels | 24% | 13% |

From the fourth frame on the two runs differ by less and less; the last third of the fall is the same.
Verdict: softer, still clearly the moment the dome breaks. It is a small change by design ("a little").

### 5. The red light never lies over Luna's cracks
The cracks are now the LAST thing drawn on the core: after the red critical light (behind and round the dome, and at
the eye) and after a whole theme's glow at the eye, which used to be drawn over them (War Machine's is orange-red).
Nothing tints them except the base fall. A smoke check holds the order.
One thing I left: the short warm pulse along the bottom edge when the base is HIT still passes thinly over the whole
installation for a third of a second (orange, not the red wash; it was already thinned in the Pass 1 review).

### 6. Platform lights: each element's own colour again, equal loudness by strength only
The earlier fit bent each colour's saturation to make the six equally loud, and the colours lost themselves. Now the
COLOUR is chosen and only the STRENGTH is found by measurement (the same measuring tool; new mode `M2_MODE=glowfit1`).

| Element | Colour now | Strength at 1 star / 5 stars |
|---|---|---|
| Laser | a deep saturated cyan (saturation 0.88; the palette's is 0.80) | 1.00 / 1.00 |
| Electric | its palette green, untouched | 0.98 / 0.94 |
| Ice | clearly PALER, an icy near-white blue (0.20; the palette's is 0.40) | 0.78 / 0.80 |
| Void | its palette purple, untouched | 1.15 / 1.17 |
| Dark | its palette colour, untouched | 1.57 / 1.63 |
| Fire | the clear amber the earlier fit found (unchanged) | 1.10 / 1.04 |

Measured loudest / faintest of the six (what the light adds to the bare stage):

| | Before (the marks2 fit) | After, 1 star | After, 5 stars |
|---|---|---|---|
| lightness and colour together | 1.01 x | 1.01 x | 1.02 x |
| lightness alone | 1.01 x | 1.10 x | 1.10 x |
| colour alone | 1.03 x | 1.92 x | 2.22 x |

"Colour alone" is far apart on purpose: Ice is meant to be pale and Void and Dark deep. Overall loudness is equal
within 2%, lightness within 10% (the brief allowed about 1.1). The average loudness is the same as before.
By eye (`after/glow1`, `after/glow5`): Ice and Laser are now easy to tell apart (pale grey-blue against deep blue);
Ice does not look louder or fainter than the others to me, but it is the least colourful, as intended.
**One thing to know about Dark:** the brief says "back to its violet". Dark's own colour in the game's palette is a
red (the same red as its chip and its shots). I restored exactly that, with no change of hue; on the blue stage it
reads as a deep crimson, not violet and not the rose of the earlier fit. If the team wants a violet Dark, that is a
change of the element's colour itself, not of this fit.

### 7. No pose wider than 300
`POSE_MAX_W` is now a true cap for every hero. The old rule "never under full size" kept two heroes over it.

| Hero (480 x 960) | Before | After |
|---|---|---|
| Solstice | 320 wide x 290 tall, from x 88 | 300 x 272, from x 98 (6% smaller) |
| Berg | 304 x 290, from x 96 | 300 x 286, from x 98 (1% smaller) |
| the other 16 | | unchanged |

The same at 1100. At 800 nobody reaches 300, so nothing changed there. Probe: HPROBE OK at 800, 960 and 1100
(before, Solstice failed it at 960).
Her head: Solstice was already the smallest-bodied hero on the page; 6% smaller she still sits in the family next to
Cinder and Berg (`7_pose_solstice_before_after_family.png`), but her head is the smallest of the eighteen. I would
call it acceptable; a pose with the wings a little more closed (the earlier ask for Luna) would give her size back.

## Where it is in the code

- battle.gd: ONLY inside the two marked blocks. c1warn block: `_c1_lane_quiet()` and its one call in `_c1_sheets`.
  C1BASE block: `C1B_FALL_FLASH`, `C1B_FALL_RING` and the two lines that use them. Nothing else, 13 lines added.
- backdrop.gd: "THE HULL ARC" (critical look, `HULL_KEY*`, `HULL_HOT*`, `hull_over_wash`), and the cracks' call moved
  to after the theme's glow.
- gear.gd: `STAND_LIGHT` / `stand_light` (a saturation under 0 = the palette's own), the pose cap in
  `PilotShowcase._draw_pose`.
- tools/cut_base_wounds.gd (the light curve), tools/cut_lane_quiet.gd (new), base/dome_crack_2.png (recut),
  fx/pack2/lane_quiet.png (new), tools/dev/marks2_shots.gd (`glowfit1`, the "both together" ratio).
- tools/dev/smoke.gd: a new block `_check_follow3` (one or more checks per fix); three older checks
  changed on purpose: the two that said a pose "never shrinks under its full size", and the platform light's range
  of strengths (now 0.7 to 1.7).

## Pictures (captures_review/follow3/, git-excluded)

| File | Shows |
|---|---|
| `1_3_5_critical_before_after_x3.png` | the dome at 15% hull, before / after, three times its size |
| `1_3_5_states_before.png`, `..._after.png` | 20%, 15% (the light's low point), 6%, Reduce motion, battery saver, a base hit |
| `1_3_5_after_warmachine_magma_and_ice.png` | after only: a War Machine base on the magma planet, a plain base on the grid planet |
| `2_lane_before_after.png` | three lanes (just announced, half way, about to come): before, after, after on stage 52 |
| `4_fall_before.png`, `4_fall_after.png` | five moments of the fall |
| `before/glow1`, `before/glow5`, `after/glow1`, `after/glow5` | the six platform lights at one star and at five |
| `7_pose_solstice_before_after_family.png` | Solstice before / after, Cinder, Berg before / after, Rook |
| `after/stage960`, `stage800`, `stage1100`, `after/probe_*.txt` | all 18 heroes on the stage, with the measured boxes |
| `before/`, `after/` (hull, lane, fall) | every single frame; `f3_drive.gd`, `run.sh`, `sheets.sh` take them again |

## NOT checked

- A phone: everything is from PC pictures at 480 wide. On a phone look at: the heavy cracks (are they still bright
  enough in daylight?), the pale critical hull pieces, the six platform lights (phone screens push saturated reds
  and blues: Dark at strength 1.6 is the one to watch).
- The fall was compared on Rust Field (stage 12) only, with a plain base; Reduce motion has no flash at all (as
  before), battery saver was not re-captured for the fall.
- The lane was looked at on two planets (stages 12 and 52), not on the magma or ice-white skies.
- Dressed cores other than War Machine (Fortress, Lifeline, Prospector) with the new crack order: same code path,
  not captured.
- Platform lights on battery saver (only rings are drawn there; the Pass before measured them less equal in that
  mode, and this fit was not made for it). Lights measured with the hero hidden, at 960 only.
- Skins' poses against the 300 cap (only basic poses were probed).
- Sound, haptics, a real finger: nothing here touches them.

## Checks

- **SMOKE OK (0 failures)** on the final code.
- **MODES OK: 78 of 78 cases passed** (tools/dev/modes_check.gd, in its own save folder, on the final code).
  A first run said 77 of 78 (the case "cards_dry"): that was my own doing, I ran other Godot tools on the same save
  folder while it played. Run again alone in a fresh folder: 78 of 78.
- **LOSE MODES OK: 11 cases, 0 failures** (tools/dev/base_fall_modes.gd: the fall still takes 1.27 s in every mode).
- HPROBE OK at 800, 960 and 1100 (all 18 heroes on the stage).

## Review (9 Dec, second pair of eyes; branch review-follow3)

I did not take the builder's word. I read every changed line, ran both cutters again, and took my own before and
after pictures (`captures_review/rv_follow3/`, with the scripts that make them): the rust planet (stage 12), the
white ice planet (stage 35), the magma planet (stage 25), a whole Fortress base, Reduce motion, battery saver, and
the Heroes page at 480 x 800, 960 and 1100.

**Verdict: all seven fixes do what was asked and read in the pictures. I changed no game code; I added one smoke
check.**

### What I looked at, fix by fix

| Fix | My pictures | Does it read? |
|---|---|---|
| 1 heavy cracks | stages 12 and 35, Fortress on 35 and 25, before / after at three times the size | Yes. Before: bright cyan, like electricity. After: pale grey-green glass; the branching points still catch light. |
| 2 lane fill | 12 and 35 (before / after), 25, 35 with Reduce motion | Yes. The inside is clearly darker; the two edge lines, the arrowheads at the top and Luna's small arrows inside are as clear as before. |
| 3 critical hull arc | 20%, 15%, 6% hull on 12 and 35; Fortress; Reduce motion; battery saver; a base hit | Yes. Pale pieces on a black keyline, the clearest thing in the red area on every planet, also on white ice. They are pale pink-white, no longer red (note 2 below). |
| 4 fall burst | 12 and 35, before / after, frame by frame | Yes: a little softer, still the moment the dome breaks. Reduce motion: no flash at all, as before. |
| 5 red light under the cracks | all of the above | Yes. The cracks lie on top of the red light and keep their own colour. |
| 6 platform lights | the six lights at one and at five stars, at 800, 960 and 1100; battery saver; the light as it was before any fit | Yes. Six different colours again: deep blue-cyan, green, pale grey-blue, purple, crimson, amber. |
| 7 pose cap | all 18 heroes measured at 800, 960 and 1100 | Yes. HPROBE OK three times, nobody over 300. Solstice's head is the smallest but still in the family. |

### My numbers (they agree with the builder's, within the noise of a live fight)

| | Before | After |
|---|---|---|
| Lane inside, stage 12 (announced / half way / about to come) | 0.32 / 0.35 / 0.40 | 0.20 / 0.23 / 0.31 |
| Lane inside, stage 35 (white planet) | 0.32 / 0.40 / 0.44 | 0.23 / 0.29 / 0.30 |
| Fall, brightest frame, stage 12: average / near-white share | 0.57 / 24% | 0.49 / 13% |
| Fall, brightest frame, stage 35 (white planet) | 0.66 / 35% | 0.59 / 24% |
| Platform lights, loudest / faintest, lightness and colour together | 1.40 x with no fit at all | 1.01 to 1.02 x at one and five stars, at all three screen heights |
| Platform lights, lightness alone | 1.53 x with no fit | 1.09 to 1.10 x |
| Platform lights on battery saver (rings only) | | 1.11 x together, 1.17 x lightness |
| Solstice at 960 and 1100 | 320 x 290 | 300 x 272 |
| Berg at 960 and 1100 | 304 x 290 | 300 x 286 |

The other sixteen heroes measure exactly what REVIEW-marks2.md recorded (Ember, Cinder, Arc and Inkwell were already
at 300). At 800 the widest pose is Solstice at 268.

### The hard rules

- battle.gd: four small changes, all between the start of the c1warn block and the END C1BASE line. 13 lines added,
  2 changed, nothing outside the two blocks.
- No price, reward, unlock, difficulty, damage or timing changed. The fall is still 1.25 s. No text added to the fight.
- No art redrawn: both cutters only multiply the brightness of Luna's own pixels. Run again, they give back exactly
  the committed pictures, and the fine web (dome_crack_1.png) is untouched.
- tools/dev/smoke.gd has no function defined twice.

### What I added

One smoke check: the "hull pieces drawn again over the red light" note only works on the same canvas in the same
frame, so Home's calm battle or a preview can never draw a stray arc.

### For Rudy and the advisers (not wrong, but yours to judge)

1. **Dark is crimson, not violet.** The brief said "back to its violet". Dark's colour in the game is a red (the same
   as its chip and its shots). Before any fit that red was so faint on the blue stage that it looked wine-violet; at
   equal loudness it is clearly crimson. The builder kept the game's colour, which I think is right for this fix. A
   violet Dark means changing the element's colour everywhere: a decision, not a fit.
2. **The critical hull pieces are pale pink-white on black**, not red. They read at a glance, which was the ask, but
   they look a little like a striped bar. One number softens it (`HULL_HOT_K` in backdrop.gd, 0.6 now).
3. **Ice is the least colourful light** (pale grey-blue). Equal by measurement; by eye a little quieter than Laser
   next to it. That is the intended trade (lightness, not hue, separates them).
4. On the Fortress base the cracks run over the armour plates (already on your list as item 13). Unchanged here.
5. Solstice's platform light is Electric green under a violet hero. Not part of this fix, but it shows in the pictures.

### Not checked by me either

- A phone. Sound. A fight played by hand.
- Skins' poses against the 300 cap (basic poses only).
- The cracks on the Lifeline, Prospector, War Machine and Starfall cores (I captured Fortress and the plain core).
- With Reduce motion or battery saver on, the core's eye stays blue under a quarter hull while the red light shows
  round the dome. It was like that before this work; I left it.

### Checks on the final code (mine)

- **SMOKE OK (0 failures)**, with the added check.
- **MODES OK: 78 of 78 cases passed** (run alone, in its own save folder, on the final code).
- HPROBE OK at 800, 960 and 1100.
