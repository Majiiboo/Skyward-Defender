# REVIEW shots2: enemy shots keep their paintings; the Thornwing's wall, with the art it has

9 Dec 2026. Built on its own branch, not pushed. Checked on the PC only: smoke, the long check of every mode, and
about 300 pictures (all the sheets looked at). NOT checked: a phone. Nothing about the rules changed: see "Gameplay".

Why: Rudy said enemy shots look like code and the Thornwing's poison wall is poorly designed and animated. ChatGPT
and Luna agreed on the two fixes below from the audit's captures (STANDINS.md S1, S2, S6, S7, S8, S19).

## A. Enemy shots

**Before.** Combat Pass 1 stamped a code ring with a dark middle and a short tail on the head of EVERY enemy shot.
It covered Luna's goo, boss goo, poison, lava, rivets, bolts and plasma balls, so every family read as the same ring.

**Now.**
- A shot that has a painting shows it untouched. No ring, nothing over it.
- Instead it gets a DARK EDGE: its own picture drawn once more underneath, near-black and 2.5 px larger all round
  (the smoke wisp's trick). The edges are on a sheet of their own right under the shots, so they sit over the
  ground, the bugs, the hero and all his light. One picture a shot, as the ring was.
- The ring stays ONLY on shots that are still drawn by code.

| Shot | Painting | Now |
|---|---|---|
| Spitter goo, lobbed goo | fx/goo.png | painting + dark edge |
| Hive Mother goo, poison glob | fx/pack2/shot_bossgoo, shot_poison | painting + dark edge |
| Lava glob, Scrap rivet | fx/pack2/shot_lava, shot_rivet | painting + dark edge |
| Laser, arc bolt, crystal shard (and the bosses' longer ones) | fx/boss/laser, arc, shard | painting + dark edge |
| Stormheart plasma ball, Monolith bow | fx/boss/orb_0..3, crescent | painting + dark edge (the bow's dark code line is gone too) |
| Homing missile | the little Dart | as before (never had a ring) |
| **Thornwing spine** | none | **code needle + ring**, until fx/boss/thorn_spine.png exists |
| **Catch-all dot** (a shot with no kind; no enemy fires it today) | none | **code dots + ring** |
| Any painted kind whose file is missing | - | code shape + ring (the old fallback) |

Those are all the kinds the fight has (I went through every branch of the shot drawing). Pure code today: the spine
and the catch-all, nothing else.

**Readability, said plainly** (sheets: captures_review/shots2/sheets/, left = before, right = after):
- Hive (stages 8, 10 with the Hive Mother), Magma (27), Storm (47): better. Her goo, pink boss goo, green poison and
  lava read as themselves and as hostile; yellow bolts stand out on the dark purple sky without help.
- Ice planet (35, the bright one): the crystal shards are pink-white on pale cloud. The dark edge does its job, they
  are clearly visible, and they look like crystal now. They are a little less loud than the pink rings were.
- Scrap (16): the rivet is Luna's small steel bolt with a cyan tail. It is visible, but it is the quietest shot in
  the game: steel-grey, 13 px wide. Before, the cyan ring made it loud. If Rudy finds it too quiet on his phone,
  the ask is a brighter rivet from Luna (a hot cyan or orange tip), not the ring back.
- Sentinels (58, 12-14 lasers in the air): **the weakest case.** A laser is a thin red bar. On the dark sky it reads
  well. Over the WHITE hulls of the Sentinel machines themselves it is a thin red line on white, and it has lost the
  ring "head" that showed where it is going. It is still told from the hero's shots at a glance (his are blue-white
  or gold and fly up; these are red and come down), but it is less eye-catching than before. If it bothers Rudy:
  Luna thickens the laser's head (a bright hot tip), or the dark edge is made wider for this one kind.
- Hero shots against hostile shots: never confused in any capture. Colour and direction separate them; the dark edge
  separates the hostile ones from his light where they overlap.
- At 480 wide (the PC's small picture) and at 864 wide (a phone's sharpness) the verdicts are the same; the paintings
  gain the most at 864.

**Frame cost.** Measured with a staged sky of 60 mixed shots (12 kinds interleaved, far more than any real fight:
stage 58 peaks at 12-14): 244 draw calls a frame before, 251 after (+7: one per picture kind, because the edges are
drawn kind by kind; my first version was +49 and was fixed). With no shots: the same (193). The time of a frame
could NOT be measured honestly today: the PC held every run at about 31 ms whatever was drawn (other builders
running, the screen asleep). The work is one picture a shot where the ring was one picture a shot, so I expect no
measurable difference; the draw calls are exact.

A test dial is left in: SIM_SHOT_RING_ALL=1 shows the ring on everything and no dark edge (how it was), for
before/after pictures.

## B. The Thornwing's wall (no new paintings)

| | Before | Now |
|---|---|---|
| Colour | olive-yellow | venom green (her pictures tinted; the black brambles stay black) |
| Arrival | the whole width blinks in under the Thornwing | breathed out: over 0.45 s the mist spreads sideways from the Thornwing to both edges, thickening as it goes |
| The gap | two black curls on a black sky; the warning's posts vanish when the wall is fired | the two posts ride the wall for its whole life (warning sheet, pale green with a dark edge); her two end pieces are the brightest part: lighter tint, a soft light behind each |
| Thickness | one thin ribbon, a visible seam where the band stops at the knot | her band twice (a taller, dimmer copy upside down behind, the two drifting opposite ways), about a fifth taller; both run on under the end piece to its curl, so the seam is gone |
| Rearing | flat green discs behind the body and at the tip | Luna's gathering glow (the one the other bosses use) in venom green at the tip; the discs stay only as the fallback |

- **While it is breathed out the wall can already hurt, over its whole width, as it always could.** So where the mist
  has not reached yet, the warning's green dashes stay lit until it has, and the gap's posts are there from the first
  frame. The exhale never hides where it hurts.
- **Reduce motion:** nothing drifts or bobs; the wall fades in whole (as before) under lit dashes; posts from the
  first frame. **Battery saver:** one band instead of two, no bob; still green, still breathed out, posts and lit end
  pieces. Both captured; the gap is clear in both.
- Looked at on the Hive planet (stage 5: rearing, seven exhale frames, mid-sky, at the hero) and on the bright ice
  planet (stage 35). Reads as a wall of poison now, and the gap is the first thing the eye finds.
- What is still not good, plainly: (1) the front of the breath is a straight cut edge behind a soft puff of light
  for those 0.45 s: with her band (a picture with its own length) I cannot make a ragged front; her seamless tile
  will. (2) The end piece's knot is still black on dark; only its rim and the light behind it carry it. (3) The
  glow's last frame has a ring about 150 px wide round the tip: it is her picture, it reads as "now", but it crosses
  the dashes for a moment.

## Gameplay: nothing changed, and how that is shown

- battle.gd is changed only inside the "c1warn" block and the Thornwing's own functions (_thorn_*); enemy_rig.gd
  only in draw_thornwing (one new argument that hides the flat discs). The wall's rules (_thorn_tick) and the
  autopilot's reading of it (_thorn_threat) are not touched: not one line.
- The wall got one new field, "ox" (where it is breathed from). Only the drawing reads it.
- New smoke checks: the hit test line, the wall's thickness, gap, speed and rear time are unchanged; a new wall hurts
  on its FIRST tick 39 px, 96 px and 300 px from the gap's middle (where the breath has not reached); 11 px inside the
  gap's edge is still safe; neither the hit nor the autopilot's function mentions the exhale.
- The same seeded fights were played before and after on stages 5, 8, 10, 16, 27, 35, 47, 58: every picture fell on
  the same step of the fight (same shots in the air, same step numbers), so the fights ran identically.
- No text was added to the fight screen. None of Luna's art is redrawn: her pictures are tinted, scaled, laid twice
  and put on a soft light.

## For Luna: the paintings that would finish it

1. **The venom spine** (STANDINS S1). The slot exists now: **fx/boss/thorn_spine.png**. The moment the file is in
   (and imported) the game draws it in place of the code needle, takes the ring off it and gives it the dark edge.
   - 256 x 640 on plain black, pointing UP. Its point at 12% from the top (about y 77), in the middle.
   - A barbed bone-gold thorn with a glowing poison-green tip and a short dripping green trail behind it.
   - Nothing thinner than 20 px: it is drawn 14 px wide and 35 px long.
   - Cutting: key the black, crop nothing (the code counts on 256 x 640 proportions and the point at 12%).
2. **The wall** (STANDINS S7). Not slotted yet (they need their own drawing, more than a fallback line). Names the
   code will look for, in fx/boss/:
   - **thorn_mist.png**: one seamless green mist tile, 1024 x 512, tileable SIDEWAYS (left edge meets right edge),
     fading to nothing at top and bottom, on black. No brambles in it. It replaces the stretched band and gives the
     breath a ragged front.
   - **thorn_gap_cap.png**: one lit gap end-cap, 256 x 256 on black, facing RIGHT (the code mirrors it for the other
     side). She proposed two; one mirrored is enough unless she wants them different, then **thorn_gap_cap_r.png**
     too. Bright, clear, readable at 60 px: this is the star of the wall.
   - Her vine pieces stay: thorn_wall_seg.png / thorn_wall_end.png as they are, laid over the mist.
3. Only if Rudy finds them too quiet on his phone: a hotter tip on the laser (fx/boss/laser.png) and on the rivet
   (fx/pack2/shot_rivet.png).

## Files

- battle.gd: c1warn block (_c1_shot_tex, _c1_draw_ink, the sheet _eb_ink, the skip in _c1_draw_cores, SHOT_INK,
  INK_P2, SHOT_RING_ALL) and the Thornwing block (_thorn_draw_walls, _thorn_draw_art_wall, _thorn_band,
  _thorn_wall_marks, _thorn_reach, _thorn_draw: the glow; _thorn_draw_spine and _thorn_reset: the spine slot;
  _thorn_sig: "ox").
- enemy_rig.gd: draw_thornwing takes `lit` (the fight shows Luna's glow, so the flat discs are not drawn).
- tools/dev/smoke.gd: about 40 new checks ("shots2:"); one old message reworded (a ring size for every kind is now the
  fallback, not "every shot has a core").
- tools/dev/shots2_capture.gd, shots2_run.sh, shots2_all.sh, shots2_sheets.sh: the capture tools (row of every shot,
  real fights, the wall's sequence, the 60-shot draw-call test, before/after sheets).

NOTE FOR THE MERGE: the dark edge places each copy with the same numbers the painting is drawn with (width, anchor),
which live in _draw_enemy_shots / _draw_bossfx, outside my block. Smoke checks that the two still agree; if someone
resizes a painted shot, the check says which.

## Pictures (captures_review/shots2/, git-excluded)

- sheets/: every before/after pair. shots_* = the staged row of every kind (dark planet, ice planet; high in the sky
  and low over the ground); fight_* = real fights (stages 5, 8, 10, 16, 27, 35, 47, 58) at 480 and 864 wide;
  wall_* = the wall (hive, hive_reduced, hive_saver, ice: rear, exhale frames, mid-sky, at the hero).
- before/, after/: the single frames (w480, w864, wall480, wall864). stress/: the 60-shot sky.
- The 864-wide pictures come out 864 x 1759 (the PC's screen is shorter than 1872), so the field in them is a little
  wider than a phone's; nothing else differs.

## NOT checked

- A phone (frame rate, how the thin shots read on a real screen in a hand).
- The time of a frame (see above): only the draw calls are exact.
- The enraged (faster) wall, and a wall that is thinning away, in pictures; the code path is the same.
- The Monolith's bow and the Stormheart's plasma balls in a real boss fight (staged row only); the boss versions of
  laser / arc / shard likewise.
- The lobbed goo and the missile in a real fight after the change (row only).
- Scrap stages 14, 15, 17, 18 (stage 16 was the Scrap capture).
- The Thornwing's stand-in body (used only if her pieces are missing) keeps its flat discs.
- Sound: untouched.

---

## Review (9 Dec 2026, second pair of eyes, branch review-shots2)

I did not take the builder's word. I read every changed line, made my own pictures (about 230, in
captures_review/rv_shots2/, sheets in its sheets/ folder) and tried to break the hard rules.

**Verdict: good to merge.** Two things fixed, both looks only. Nothing about the rules of the fight moved.

### Gameplay unchanged: how I checked
- The diff of battle.gd against main touches only: _thorn_reset (loads the spine slot), _thorn_sig (one new field
  "ox" on a wall), _thorn_draw, the wall's drawing functions, _thorn_draw_spine, and the c1warn block (the ring's
  skip, the new dark-edge sheet). _thorn_tick (when and where the wall hurts) and _thorn_threat (what the autopilot
  reads) are not in the diff at all; neither is any shot's hit code. enemy_rig.gd: draw_thornwing only.
- The wall still hurts from its first tick over its whole width (it always did; before, it faded in over 0.3 s while
  already dangerous). The new exhale takes 0.45 s, so for that time the warning's dashes stay on wherever the mist
  is not yet. Seen in every exhale picture: dashes ahead of the breath, posts from the first frame.
- Balance sim, stage 5 (the Thornwing), autopilot and the "human" test player, on main's fight code and on this
  branch (twice): 24 fights, 24 wins, 24 Thornwings down, 0 wall hits on every side. The sim is NOT repeatable run to
  run even on the same code (stage 58 autopilot gave 2 of 4 on main, 1 of 4 and 0 of 4 on this branch run twice), so
  it cannot prove "identical"; the proof is the diff. Four runs a side is too few to say anything about stage 58.
- No text added to the fight screen. Luna's pictures are tinted, scaled, sliced and laid twice; none is redrawn.

### What I fixed
1. **The breath's front was a straight cut edge** (the builder said so himself). Now her band thins away over the
   last 44 px before each front, in six thin slices of her own picture, each fainter. Only while the wall is being
   breathed out (0.45 s); a breathed-out wall draws each piece whole, as before. The mist is drawn half that
   distance further out than the dashes stop, so there is no bare stretch between the two. Honest note: at phone
   sharpness faint hairlines show between the slices for those frames; her seamless tile will end that.
2. **The laser over the Sentinels' white hulls** (stage 58) was the weakest shot. Its dark edge now stands out
   4.5 px instead of 2.5 (INK_MORE in battle.gd). Still her picture, still one picture, no ring.
3. Smoke: two new checks ("shots2 review:"), one updated; the hit and the autopilot's reading must not mention the
   new constant either. No duplicate functions in tools/dev/smoke.gd (261 functions, checked).
4. Capture tool: three new dials (S2_SPEED, S2_THEME, S2_SELMODE) and S2_KEY for the save folder.

### Are hostile shots still told from the hero's without the ring? Planet by planet
- Hive (8, 10): yes. Goo is purple with a light rim, the Mother's goo pink, poison green. **The one soft spot:** a
  Spitter's goo while it is still INSIDE a crowd of gold bugs, at 480 wide, is a dark purple shape among bugs and is
  quieter than the ring was; clear of the crowd it reads at once, and a lobbed one has its landing circle.
- Scrap (14, 16, 18): yes. The rivet is a white steel bolt on a dark sky; small, but nothing else looks like it.
- Magma (27): yes, the lava is the loudest shot in the game. Ice (35, the bright one): yes, pink crystal with a dark
  edge against pale cloud. Storm (47): yes, yellow bolts on purple.
- Sentinel (58): yes after fix 2; still the least loud (a thin red bar). Colour and direction separate it from the
  hero's blue-white and gold shots in every picture.
- The staged row (dark planet, ice planet, sky and over the ground): every kind has its own shape and colour now;
  the ring is left only on the spine and the catch-all dot, as asked.

### The wall
- Green, not olive. Breathed out from the Thornwing with a soft front. The posts ride it all the way down; the two
  end pieces sit on a soft light and are the first thing the eye finds, on the Hive sky, on the ice planet and over
  the Hive ground near the base. Thickness on screen matches the strip that hurts (about 44 px of the 480).
- Looked at: rearing (Luna's glow in green: better than the discs), seven exhale frames, mid-sky, at the hero, low
  over the ground with the hero in a corner, Reduce motion (fades in whole under lit dashes), battery saver (one
  band), x1.5 and x2 speed (the breath is simply quicker, dashes and posts still there), a themed base (Fortress),
  Boss Rush and Horde, 480 and 864 wide.
- Still not good, plainly: the end piece's knot is black on dark and is carried only by its rim and the light
  behind it; the glow's last ring is wide and crosses the dashes for a moment. Both wait for Luna's new pieces.

### Frame cost (my own measure, stage 58's sky)
- 60 mixed shots: 244 draw calls a frame with the ring on everything, 251 now (+7). 14 shots (stage 58's real
  peak): 205 and 212 (+7). Same at 480 and 864 wide. The +7 is one per picture kind, whatever the number of shots.
- Time of a frame: could not be measured here either (every windowed run sat at 30-31.5 ms, the PC's cap with the
  screen asleep, before and after alike). Needs a phone: `adb shell dumpsys SurfaceFlinger --timestats`.
- The soft front costs a few dozen thin extra slices for 0.45 s per wall (all the same picture, so they batch); not measured in draw calls.

### NOT checked by the review
- A phone. Frame time. Sound.
- The enraged (faster) wall and a wall thinning away, in pictures.
- The Monolith's bow, the plasma balls and the bosses' longer bolts in a real boss fight (staged row only).
- The Thornwing in a real Boss Rush or Horde fight reached by play: I staged the wall inside those modes with the
  game's own hook (same drawing code); the long check plays those modes to their end.
- The merge with the card-pick builder's battle.gd (the changes are confined to the Thornwing functions and the
  c1warn block, so it should be clean).
