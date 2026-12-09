# REVIEW c1art: Luna's combat pictures, fitted into the slots Pass 1 left for them

9 Dec 2026. Built on its own branch, not pushed. Checked on the PC only: smoke (SMOKE OK), the long check of every
mode (MODES OK: 78 of 78), and pictures of every state, all looked at (captures_review/c1art/). NOT checked: a phone.

Luna sent four pictures (art_src/base_wounds/ and art_src/fx_combat/). Three are in the game. One is not.

## In short

| Her picture | Where it went | Verdict |
|---|---|---|
| dome_crack_1 (a fine pale web) | base/dome_crack_1.png: the dome under half a hull | IN. Reads as cracked glass; clearly better than the three code zig-zags. |
| dome_crack_2 (heavy bright cyan cracks) | base/dome_crack_2.png: the dome under a quarter | IN. The strongest of the four: a clear step up from _1, and it stands out against the red light. |
| smoke_wisp (one grey wisp) | base/smoke_wisp.png: over the first dark pod | IN. Finer and paler than the code puffs: see "The wisp" below. |
| hostile_core (a white ring with a flare) | fx/hostile_core.png: the enemy shot's dark core | NOT IN. Tried, compared, removed: the code stand-in reads better. A repaint ask for Luna is below. |

Nothing else changed: no numbers, no rewards, no text on the fight screen.

## 1. The cracks on the dome

**What the cutter does** (tools/cut_base_wounds.gd, new; nothing is redrawn): the black is keyed away by brightness
(a thin line keeps its soft edge and gets no dark fringe), then both pictures are taken from the SAME part of her
1024 picture and put on the SAME place of the core's canvas (400 x 263, the size of base/core.png), so the fine web
and the heavy cracks sit exactly over each other when the game fades from one to the other. Then they are cut to the
dome's GLASS: the core picture's own outline, less the rim with its lights (the dome stands on an ellipse; I measured
it on core.png).

**Does it fit the dome?** Yes, better than I expected.
- dome_crack_2 is painted in a dome shape almost exactly as wide and tall as the glass (hers 950 x 625, the glass
  352 x 232 at the same proportions). 96% of her cracks land on the glass; 4% (the tips at the two bottom corners)
  fell on the rim and were cut.
- dome_crack_1 is a flatter shape (a web seen from above). With the shared placement it lies on the front of the dome
  and leaves the top 30 px of the glass clean. 94% lands on the glass. It looks right: a web spreading from one
  impact above the core's eye.
- On the dressed cores (Fortress, War Machine, Lifeline: looked at; Prospector not captured) the cracks stay inside
  the dome. On Fortress they run over her armour plates: it reads as "the armoured dome is cracked", acceptable.

**Do they read better than the code cracks at fight size?** Yes.
- The code cracks are three (then nine) thin zig-zag lines: tidy, but they read as drawn lines, and at 45% hull they
  are easy to miss.
- Hers read as broken glass at a glance. At a phone's sharpness (captured at 1.8x; a phone is 2.25x or more) the fine
  web is crisp. On the PC's small 480-wide picture the web's outer twigs blur into a light haze near the eye; it still
  reads as "cracked", but that is the one place the fallback was tidier.
- Under a quarter the heavy cyan cracks against the red light are unmistakable, standing still too (Reduce motion).

**Two things I did that Rudy or Luna may want to change**
1. The fine web's brightness is lifted when it is cut (x2.6; the heavy one x1.5). Her lines are 3 px on a 950 px
   picture and the dome is drawn at a seventh of that, so without the lift the web was a faint mist. It is her
   picture, only stronger.
2. In the base fall her cracks now go to half their light as the dome goes dark (a tint, Backdrop.CRACK_FALL_DIM).
   Without it the dead dark dome carried blazing cyan cracks, which read as power, not as a wreck.

**What is different from the slot's description:** her _2 is a picture of its own, not "_1 plus more". The game
cross-fades between them (the fine web fades out as the heavy cracks fade in between 25% and 18% hull). It looks fine.

## 2. The wisp

Cropped to its bounds, her foot put at the bottom middle, 91 x 192. The game draws it 62 px tall on top of the first
pod that goes dark, swaying a little (standing still under Reduce motion and battery saver).

Honest verdict: it is in and it is prettier, but it is LESS visible than the code puffs. Hers is a thin pale wisp
(light on black, so it becomes light on whatever is behind it); the code puffs had a dark heart so they showed on a
bright planet too. On the dark Rust Field ground it shows clearly. On a bright planet it was NOT checked. If it is
lost there, the ask for Luna is a second wisp with darker, sootier smoke (see for Luna).

## 3. The hostile shot: tried, NOT shipped

The slot wants a shot that flies up its picture: a DARK core in a BRIGHT rim, a short tail below. Luna painted a
ring with a small flare on its right side.

What I tried: keyed the black round the ring, kept the dark middle solid, turned it so the flare points down as the
tail, squared it (96 x 96), drew it at the real shot sizes in each enemy colour, and captured the same things with
the code stand-in and with hers: the row of every shot kind, and real fights on stages 27 (lava), 36 (shards),
47 (arcs) and 58 (lasers, 50+ bugs on screen).

Why it is out:
- Her rim is 8% of the ring's radius. The small shots are drawn 5 to 7 px in radius, so her rim is UNDER HALF A PIXEL:
  a thin, dim circle. The stand-in's rim is a third of the radius (about 2 px): a bright solid ring. Side by side
  (sheet_core_row.png) the stand-in is clearly the easier one to see for lasers, arcs, shards and rivets; only the big
  poison and boss shots are about equal.
- Her flare is a small sparkle on the rim, not a tail: at shot size it disappears, so the shot loses its direction.
- The rule was "ship only if clearly at least as readable". It is not, so fx/hostile_core.png was removed again and
  the stand-in stays. The cutter keeps the trial (TRY_CORE=1) for the record. No frame-cost measurement was needed
  (nothing shipped; it would have been the same one picture per shot either way).

## For Luna

**hostile_core, a repaint** (the only real ask):
- Canvas 512 wide x 853 tall (3 : 5), plain black, the shot pointing UP.
- The core's middle at 256, 256 (half way across, 30% down).
- A near-black disc 88 px in radius, inside a THICK plain white rim from 88 px out to 138 px (the rim is a third of
  the whole radius: it must survive being drawn 10 px wide). A soft glow of at most 10 px outside the rim.
- Under it a short white tail, starting as wide as the disc and fading to nothing at the bottom of the canvas.
- White and grey only (the game tints it in each enemy's colour). No sparkles, no flare, no fine detail: at shot size
  anything thinner than about 25 px on this canvas is invisible.
- Her ring picture is lovely as a big effect; it is the size that defeats it, not the painting.

**Optional, only if Rudy finds the wisp too faint on bright planets:** a second smoke_wisp with dark sooty smoke
(grey-brown, not pale) on a plain MID-GREY background instead of black, so the dark parts can be kept.

**Optional:** a dome_crack_1 with about a third as many lines, each twice as thick, in the same flat-web shape: it
would stay crisp on small screens. Not needed for a phone.

## Checks added (tools/dev/smoke.gd, in the C1BASE block)

Both crack pictures exist and load; each is exactly on base/core.png's canvas (400 x 263); no crack pixel lies outside
the core's outline or on the rim; neither is empty; the critical one is the heavier; the wisp exists, stands upright,
its foot at the bottom middle; the cracks dim in the fall; fx/hostile_core.png is NOT there (so the stand-in's own
check keeps running). SMOKE OK (0 failures).

## Files

- tools/cut_base_wounds.gd (new): the cutter. Run it, then the import.
- base/dome_crack_1.png, base/dome_crack_2.png, base/smoke_wisp.png (new, with their .import files).
- backdrop.gd: the fall tint on her cracks (CRACK_FALL_DIM) and the comment of the slot. Nothing else.
- tools/dev/smoke.gd: the checks above.
- battle.gd: NOT changed.

## Pictures (captures_review/c1art/, git-excluded)

- sheet_before_after_480.png: code cracks (left) against Luna's (right) at 45%, 20%, on a plain and a Fortress base,
  and in the fall. The main comparison.
- sheet_themes.png: Fortress, War Machine, Lifeline at 45%, 20% and in the fall (1.8x).
- sheet_fall.png: the fall on a plain base, with Reduce motion, and Fortress with Reduce motion (before the fall tint).
- sheet_final.png: the final code: plain base, and Fortress with Reduce motion, 45% / 20% / three moments of the fall.
- preview_cracks.png, preview_wisp.png: the cut pictures alone and on core.png.
- sheet_core_row.png: every hostile shot kind, the stand-in (top) against Luna's ring (bottom), 4x.
- sheet_core_fights.png: real fights on stages 27, 36, 47, 58, stand-in and ring side by side.
- Folders before_* (code fallback), after_* and final_* (her art), core_before / core_luna (the shots): the single frames.

## NOT checked

- A phone. Everything was judged on PC captures (480 wide, and 864 wide to stand in for a phone's sharpness).
- The wisp and the cracks on a BRIGHT planet's ground (all base captures are on Rust Field, stage 12).
- The Prospector dressed core, and Starfall (which has no dressed core: it uses the plain one, which was checked).
- Battery saver (the wisp stands still there, the same code path as Reduce motion, which was captured).
- The frame cost of the cracks was not measured: it is one or two pictures drawn on the dome instead of up to nine
  short lines, only under half a hull.
- Goo, rivet and spine shots were compared only in the staged row, not in a real fight (stage 14 never had four shots
  in the air at once).

## Review

An independent reviewer went over this on 9 Dec (branch review-c1art): the cracks and the decision on the hostile
shot stand; ONE fix was made: the wisp was invisible on the bright ice planet, so her own picture now also lies
under it, tinted dark (backdrop.gd WISP_SOOT). So the line above "it is LESS visible than the code puffs" and the
optional second-wisp ask for Luna no longer apply. Full notes and pictures: REVIEW-rv_c1art.md.
