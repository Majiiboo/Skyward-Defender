# REVIEW thorn3: Luna's painted spine, her mist and gap cap in the Thornwing's wall; "Milestones"; the Battle tab not gold

9 Dec 2026. Built on its own branch, not pushed. Checked on the PC only: smoke, the long check of every mode, and
about 250 pictures (87 before / after sheets, the ones named below looked at). NOT checked: a phone, sound.
Nothing about the rules of the fight changed: see "Gameplay". Rudy's yes for the paintings: 9 Dec ("yes, have Luna
paint the spine and the wall pieces"); the other two items are DESIGN-DECISIONS 9.e and 9.g.

## A. The venom spine (ART-QUEUE 9.1, STANDINS S1)

**Before.** The one enemy shot still drawn by code: a gold stick with a green bar on a flat green dot, with the code
ring stamped on its head.

**Now.** Luna's painting (art_src/thornwing2/thorn_spine_v2.webp) flies in its place, for the fan AND the aimed
shots (they are the same kind of shot).
- New cutter: `tools/cut_thornwing2.gd` writes `fx/boss/thorn_spine.png`. The black is keyed away softly; the dark
  bottle-green core stays SOLID (the bright outline closes it in, so it is not taken for background; smoke checks
  the middle of the core is fully opaque). Cropped to what is lit and scaled; nothing is redrawn.
- No code ring on it, and the dark edge under it that every painted shot got in shots2. It points along its flight.
- Size: 16 wide and about 67 long on screen with its drips (the code needle was 34 long, its ring 20 across). Her
  picture has its glow and three drips inside it, so the same width as before would have left a 6 px sliver; 16 is
  the size at which the outline AND the dark core both read at 480 wide.
- Where it hits did not move: the shot's own point is 6 px behind the tip of the picture, exactly where it was on
  the code needle. The hit circle, speed, spread and damage are untouched.
- If the file is missing: the code needle and its ring, as before.

**How it reads, plainly.** Sheets `spine_*` and `fight_*`. It is clearly a hostile thing and clearly the
Thornwing's: bright venom-green outline, dark middle, pointing at you. Never confused with the hero's shots (his
are blue-white or gold and go up). On the bright ice planet it stands out as well as on the dark Hive sky.
Two honest notes: (1) it is all GREEN. The brief of 9 Dec asked for a bone-gold thorn with a green tip; her v2 is a
green seed-shaped thorn with a dark core. I think it reads better against the gold Thornwing than a gold one would,
but it is not what the words said. (2) It is quieter than the ring was at 480 wide: a thin shape instead of a
round target. Three to five of them 100 px apart are easy to see; a single aimed one is the quietest.

## B. The wall (ART-QUEUE 9.2, STANDINS S7)

Two new paintings, cut by the same cutter:
- `fx/boss/thorn_mist.png` from thorn_mist_v3.png (1024 x 512, not tileable on purpose): keyed by brightness, with
  a soft fade to nothing baked into the last 12% at the left and the right end (and a short one top and bottom), so
  copies overlap with no seam.
- `fx/boss/thorn_gap_cap.png` from thorn_gap_cap_v2.webp: the dark vines kept solid, the two pockets of sky between
  the vines at the left edge keyed away, the left end faded so the vines grow out of the wall's own band; cropped
  so the thorns' tips are the picture's right edge.

| | Before (shots2) | Now |
|---|---|---|
| Body | her 5 Dec vine band laid twice (a taller dim copy behind) | **her mist**: copies half a copy apart, two layers (a larger, dimmer one upside down behind) drifting opposite ways at different speeds (8 and 5 px a second); her vine band on top, once, a little dimmer so the mist reads as the body |
| At the gap | her black curled end piece in a lighter tint | **her gap cap** at each side, mirrored on the right so the thorns point INTO the gap; untinted, drawn a touch brighter than painted, on the same soft light: the brightest thing in the wall |
| The gap's edge | the two posts | the two posts (unchanged, whole life), and the thorns' tips touch them: the cap's right edge is ON the gap's edge the hit code uses (gap middle -/+ 48) |
| Mist at the gap | the band stopped under the curl | the mist thins to nothing over the last 30 px before the gap's edge and is never inside the gap |
| The breath (0.45 s) | the band thinning in 6 slices | the mist thins smoothly at the breath's two fronts (one smooth ramp, no slices: the hairlines of shots2 are gone from the mist); the vine band on top keeps its slices |
| Reduce motion | nothing drifts; fades in whole | the same: the mist stands still |
| Battery saver | one band | one layer of mist, one band |
| A file missing | - | no mist file: the two bands of shots2; no cap file: her curled end piece where it was; neither (or no spine): exactly the look before this branch. Captured: sheets/fallback_* |

**How it reads, plainly.** Sheets `wall_*` and `gap_*`. It is a wall of poison now, not a ribbon: a soft green body
about 70 px tall round the bright band. The knots are the first thing the eye finds on the Hive sky and on the ice
planet, and they say "the wall ends HERE" far better than the black curls did. The gap is clean.
Honest notes: (1) the mist's soft outer halo is taller than the strip that hurts (about 44 px): the edge of the halo
does not hurt, the bright band does. I kept it modest for that reason; larger looked better and lied more.
(2) For two or three frames of the breath a cap can show a moment before its own mist reaches it (it fades in when
the breath's front is near, as the curl did). (3) The vine band still thins in slices for those 0.45 s. (4) The
band on top is her 5 Dec picture and its own yellow-green mist still shows under the new one; if Luna paints a vine
strand WITHOUT mist, the new mist would carry the body alone.

**Frame cost** (one wall in mid-sky on an empty Hive sky, draw calls a frame, the same at 480 and 864 wide):

| | no wall | one wall | the wall's cost |
|---|---|---|---|
| Before | 191.2 | 196.0 | +4.8 |
| Now | 191.2 | 198.0 | **+6.8** |
| Before, battery saver | 188.2 | 193.0 | +4.8 |
| Now, battery saver | 188.2 | 195.0 | +6.8 |

Two more draw calls for a wall: all the whole mist copies go to the screen in one go, the few soft pieces (at the
gap's edge and at the breath's fronts) in another, the caps in one. The time of a frame was not measured (the PC
caps every windowed run at about 31 ms; needs a phone).

## Gameplay: nothing changed, and how that is shown

- battle.gd is changed only inside the Thornwing block: `_thorn_reset` (loads the two new pictures), the constants
  of the drawing, `_thorn_draw_art_wall`, and three new drawing functions (`_thorn_ramp`, `_thorn_mist_run`,
  `_thorn_draw_mist`). Not one line outside it (the card-pick builder's area is untouched).
- `_thorn_tick` (when and where the wall hurts) and `_thorn_threat` (what the autopilot reads) are byte for byte
  what they are on main: same length (1524 and 601 characters), same fingerprint; smoke now checks both, so any
  later edit to them fails the check. `_thorn_sig`, `_thorn_start`, `_thorn_rear`, `_thorn_reach`,
  `_thorn_wall_marks` (the posts and dashes) are also identical to main.
- The same seeded fights were played before and after and the state of the fight written down every 250 steps
  (the random generator's state, the hero's place, bugs and shots in the air, every wall's height and gap, fans,
  walls and wall hits, kills): stage 5 with three seeds (to the end: steps 6117, 6997, 6267) and stage 8.
  103 lines before, 103 after, **no line differs** (captures_review/thorn3/before/trace.txt, after/trace.txt).
  The picture run of stage 5 fell on the same steps too (4958, 5048, 5138) at both sizes.
- No text added to the fight screen. None of Luna's art is redrawn: keyed, cropped, scaled, placed, mirrored,
  faded at the ends, laid in layers, moved.

## C. The Quests tab "Trophies" is now "Milestones" (DESIGN-DECISIONS 9.e)

- quests.gd: the third tab's name. Nothing else about it: the same medals, the same crystals (5 / 15 / 40), the
  same ids, the same save key (`trophies_claimed`), the same tab number for every link that opens it.
- Lines that send the player there: Sources ("Milestones and the Collection book (Quests)"), the crystals note on
  Home ("Earned from quests, milestones, ..."), the old profile card's button that opens that tab.
- The Trophy Wall and its button on the profile keep the name Trophies.
- **One thing for Rudy:** the Career tab already has a sub-tab called **Milestones** (Career > Heroes | Milestones |
  Endless: the one-time career goals). So Quests now has "Milestones" (the medals) and "Career > Milestones" (the
  goals): two places with one name again, which is what 9.e set out to end. I did not rename the sub-tab (not asked,
  not decided). My suggestion: the Career sub-tab becomes "Goals". Also: "Milestones" just fits its pill at 480
  wide (sheets/quests_bar_quests_tab.png); the red dot sits over the last letter.
- Left alone on purpose: skins.gd says "Trophies" as the source of a look that a trophy would give (no look uses it
  today, and it may mean the Wall); What's New history (it is about the Trophy Wall); README-RUDY.md's old blocks.

## D. The BATTLE tab is not gold when open (DESIGN-DECISIONS 9.g)

- The matte bar (the one the game ships since dev483) already showed Battle's name in the same pale text as every
  other open tab; its before and after are the same picture (sheets/bar_bar_home.png). What was still gold was in
  the code behind it, and that is now gone everywhere:
  - nav_dock.gd: the "gold" value handed to the crystal bar's shader is 0 always (`BATTLE_GOLD`); it was 1 while
    Battle was open (a warm ring and rim).
  - hub.gd: the Battle name was gold on the crystal bar and on the old flat bar; both now use the same cyan as
    every tab. Sheet: sheets/bar_bar_home_crystal.png (the old crystal bar, switched on for the picture).
- Nothing else about the bar moved: size, float, seat, lift, icons.
- Not changed, said plainly: on the old crystal bar the Battle ring still "breathes" when open and the Battle icon
  is a little larger when open (1.22 against 1.15). Both are motion / size, not colour, and the crystal bar is off.

## Smoke checks added (prefix "thorn3:", about 30)

The spine is her picture and gets no ring; drawn along its flight; its core solid; its size and hit point; the
fan's and the aimed spines are one kind. The wall's hit line, thickness, gap, speed, rear time, damage unchanged and
the two rule functions byte-identical. The mist picture's ends are empty; the mist stops AT the gap's edge on both
sides; two layers, one on battery saver, still under Reduce motion. The cap's right edge on the gap's edge,
mirrored on the right, its thorns reaching the picture's edge. The fallbacks (source, and a run with the three
pictures switched off). The tab is Milestones, the Wall is Trophies, rewards and keys unchanged. The bar's gold
value is 0 and no bar paints Battle's name gold.

## Files

- New: tools/cut_thornwing2.gd; fx/boss/thorn_spine.png, thorn_mist.png, thorn_gap_cap.png (+ .import);
  tools/dev/thorn3_all.sh, thorn3_sheets.sh, thorn3_bar.sh; this file.
- Changed: battle.gd (Thornwing block only), quests.gd, sources.gd, hub.gd, nav_dock.gd, tools/dev/smoke.gd,
  tools/dev/shots2_capture.gd (two new modes: `fan`, `wallcost`; `S2_TRACE` writes the fight's state),
  tools/dev/scroll_memory_check.gd (a message), ART-QUEUE.md 9.1 / 9.2, STANDINS.md S1 / S7.
- A test dial is left in: SIM_THORN3_OFF="spine mist cap" plays as if those pictures were missing.

## Pictures (captures_review/thorn3/, git-excluded)

- sheets/: left = before, right = after. spine_* (the row of every shot, a fan in the air; hive and ice; 480 and
  864), fight_* (a real stage 5 fight), wall_* (hive, hive_reduced, hive_saver, ice, hive_low = the wall down at
  the hero by the base: rear, seven exhale frames, mid-sky, near the hero), gap_* (the gap close up), bar_*,
  quests_*, fallback_*.
- before/, after/: the single frames (w480, w864, bar, trace). fallback/: the looks with files switched off.
- The 864-wide pictures come out 864 x 1759 (the PC's screen is shorter than 1872).

## For Luna (nothing is blocking)

1. Does the spine being all green (no bone-gold) match what she meant? It reads well; only asking because the
   brief said gold with a green tip.
2. If she wants the wall to be all hers of 9 Dec: one vine strand WITHOUT mist round it (same size and style as
   the vines in her gap cap), to replace the 5 Dec band whose own yellow-green mist still shows through.
3. The cap is mirrored in code for the right side. If she would rather have a second, different knot, the slot
   would be `thorn_gap_cap_r.png` (not built).

## NOT checked

- A phone: frame rate, how the 16 px spine reads in a hand, the mist's drift at 60 or 120 Hz.
- The time of a frame (only the draw calls are exact).
- The enraged (faster) wall and a wall thinning away, in pictures (same drawing code).
- Two walls on screen at once (the cost should double: +13.6).
- The aimed spine in a picture of its own (the fan and the real fight show the same shot).
- The Thornwing in Horde, Boss Rush and Expedition in pictures (the long check plays those modes).
- The Quests page on a phone narrower in units than 480 (the tab name is long).
- Sound: untouched.

## Review (independent, 9 Dec 2026, branch review-thorn3)

**Verdict: good to merge.** One small look fix made by the reviewer (below). Nothing about the fight's rules moved.

### What the reviewer checked, and how

- **No gameplay change, checked again with other fights.** `_thorn_tick`, `_thorn_threat`, `_thorn_sig`,
  `_thorn_start`, `_thorn_rear`, `_thorn_reach`, `_thorn_wall_marks`, `_thorn_draw_walls`, `_thorn_draw_spine`,
  `_c1_draw_cores` and `_c1_shot_tex` are the same bytes as before this branch (each function compared with the
  copy at commit 20fddf20). Then three seeded stage 5 fights the builder did NOT use (seeds 4 and 7, and seed 5 with
  a weak kit: hero 4, weapon 1), written down every 100 steps, played once on the OLD fight code and once on the
  new: 223 lines each, **no line differs** (random generator, hero position, bugs, shots, every wall's height and
  gap, fans, walls, kills). Played a third time after the reviewer's fix: still identical.
- **The whole diff read.** battle.gd is changed only inside the Thornwing block; nothing near the card-pick flow.
  The new constants are read only by the drawing functions. tools/dev/smoke.gd has no duplicate function names.
- **Own pictures** (captures_review/rv_thorn3/, not the builder's): the row of every shot, a fan on the Hive sky and
  on the ice planet, a real stage 5 fight (another seed), the wall from rear to hero (hive, Reduce motion, battery
  saver, ice, low by the base), at 480 and 864 wide; "before" sets with the three pictures switched off; the bar
  and the Quests page on the old and the new menu code. Each one looked at.
- **Draw calls measured again:** no wall 191.2, one wall 198.0 (+6.8) now; +4.8 before; battery saver +6.8. The
  builder's numbers hold, the same at 480 and 864.

### What the pictures show

- **Spine.** Reads as a hostile shot: a bright venom-green seed with a dark core, its sharp point toward the hero,
  drips trailing behind. Nothing like the hero's shots (thin blue-white, going up). It is the longest ordinary
  shot in the row (about 67 long against 40-50 for the others), but only its point hurts, so it looks bigger than
  it is, never smaller. Clear at 480 on both skies. No ring.
- **Wall.** Clearly a wall of green mist with vines now; the old one was a ribbon. No seam between mist copies, no
  hard edge, nothing stretched (the mist keeps its 2:1 shape, the cap its own shape; the right cap is a plain
  mirror). The gap is the first thing the eye finds: it is the only break, with a knot, a soft light and a post on
  each side. The mist stops short of the gap and nothing green is inside it. Reduce motion: the same wall,
  standing still, fading in whole. Battery saver: one mist layer, a little thinner, still reads.
- **Honest note on "the cap is the brightest thing":** her knot is DARK vines with a pale-green rim. With its soft
  light behind it does stand out, but the lime vine band beside it is the more saturated colour. The gap still
  wins the eye because it is the only break. Not a code matter: see "For Luna" below.
- **Bar.** The matte bar (the one in the game) is the same picture before and after: Battle open was already in
  the same pale text as Quests open. On the old crystal bar (switched off) the name went from gold to the cyan of
  every tab and the warm ring is gone. The small gold arc still visible is part of Luna's Battle ICON (it is there
  when the tab is closed too): icons are frozen, left alone.
- **Quests.** The tab reads "Milestones" and fits its pill at 480; the page under it is unchanged (2 / 30 medals,
  same medals). No other user-visible text still sends the player to a "Trophies" tab in Quests (every string in
  the game scripts that says Trophy / Trophies was listed and read: what is left is the Trophy Wall, its button,
  icon file names, save keys, and skins.gd's unused "Trophies" source word).

### Fixed by the reviewer

1. **The cap no longer shows a moment before its own mist.** While the wall was breathed out, the far side's knot
   popped in two or three frames ahead of the mist (the builder said so). It now fades in on the same ramp as the
   mist at that spot, so knot and mist arrive together; once the breath has passed it is whole for the wall's whole
   life, as before. Looks only (inside `_thorn_draw_art_wall`); the fallback without her pictures is untouched.
   One smoke check added. Picture: captures_review/rv_thorn3/sheets/exh_fix.png.
2. A stale comment on the spine's drawing ("once it is painted").

### Left as it is, for Rudy

- **Two places are called Milestones now:** the Quests tab (the medals) and the sub-tab Career > Milestones (the
  one-time goals). 9.e was meant to end "two places, one name". Suggestion: the Career sub-tab becomes "Goals".
  Not changed: not decided.
- The Milestones tab's icon is still a trophy cup.
- The vine band on top still thins in slices for the 0.45 s of the breath (the mist under it is smooth, so the
  slices are hard to see now).

### For Luna, from the review (nothing blocks the merge)

- If the knot should truly be the brightest thing in the wall: a version of thorn_gap_cap with a brighter, more
  lit rim and thorn tips (same shape, same size, same black background), or the vine strand without its own
  yellow-green mist that the builder already asks for (then the band beside the knot gets quieter by itself).
- Is the all-green spine what she meant? (the brief said bone-gold with a green tip). It reads well as it is.

### NOT checked by the reviewer

- A phone: frame rate, the 16 px spine in a hand, the mist's drift. Sound.
- The time of a frame (draw calls only).
- In pictures: the enraged wall, a wall fading away, two walls at once, the Thornwing in Horde / Boss Rush /
  Expedition (the long check plays them; same drawing code).
- The Quests page narrower than 480 units.

## Vine strand (9 Dec)

Built after the review above, on its own branch. PC only: smoke, the long check of every mode, 83 before / after
sheets. Looks only; nothing about the fight's rules moved.

**What it is.** Luna painted the clean vine strand asked for above (art_src/thornwing2/thorn_vine_strand.png: three
thorned vines weaving, NO mist of their own). It now lies on the wall's mist in place of her 5 Dec band, whose own
yellow-green mist showed through and competed with the knot at the gap.

- **Cutter** (tools/cut_thornwing2.gd -> fx/boss/thorn_vine_strand.png, 543 x 160): the black margins outside the
  vines' cut ends are cropped away (cut from x 78 to 945 of her picture, 4 px inside each hard end). The black
  between the vines is made clear, the vines stay solid. Her vines have shadows that are almost black, so brightness
  alone could not tell shadow from sky; what does: the sky is exact black nearly everywhere, a shadow is speckled
  (measured in her picture: sky patches 77-97% exact black, shadows 57% at most; the line is drawn at 67%). In the
  middle of the cut picture 67% is solid vine and 28% is clear. A soft fade to nothing is baked into the last 20% of
  each end. The other three pictures the cutter writes came out the same bytes as before.
- **In the wall** (battle.gd, Thornwing drawing block only: `_thorn_draw_strand`, eight constants, one load line, and
  `_thorn_mist_run` takes how far apart copies lie): copies 0.8 of a copy apart, so each faded end lies exactly over
  the next copy's faded end and they cross-fade (no seam, no doubled vine ends). 48 tall on screen thorn tip to thorn
  tip, the weave of vines about 30: the hero is hurt within 44 (the wall's 28 plus his 8 either side), the knot is 52.
  Tinted from her yellow-olive to the knot's venom green and drawn at x0.94 at its strongest colour against the
  knot's x1.15. It thins away on the mist's own smooth ramp at the breath's two fronts (the old band's six slices are
  gone) and under the knot's vines: gone 40 px short of the gap's edge, so nothing of it is ever in the gap. It
  drifts along the wall at the band's old speed; under Reduce motion it stands still; battery saver draws it once,
  as it drew the band. It does not bob (the old band's pieces bobbed 2 px each; cross-fading copies must stay level).
- **No strand file:** her 5 Dec band, drawn exactly as before (the same lines, now under an `else`). The test dial
  SIM_THORN3_OFF=strand plays that way; the "before" pictures were taken with it.

**Frame cost** (one wall in mid-sky on an empty Hive sky, draw calls a frame, the same at 480 and 864 wide):

| | no wall | one wall | the wall's cost |
|---|---|---|---|
| Before (the band) | 191.2 | 198.0 | +6.8 |
| Now (the strand) | 191.2 | 199.0 | **+7.8** |
| Before, battery saver | 188.2 | 195.0 | +6.8 |
| Now, battery saver | 188.2 | 196.0 | +7.8 |

One more draw call: the whole copies go to the screen in one go (as the band did), the few thinning pieces (always
two under the knots, two more during the breath) in another. The time of a frame was not measured (needs a phone).

**How it reads, plainly** (captures_review/strand/sheets/, left = before, right = after).
- The yellow ribbon is gone. The wall is now green mist with dark thorned vines running through it, all one green,
  and the knot at each side of the gap is clearly the brightest, thickest thing: the eye goes to the gap first.
- The breath's front is soft now on the vines as well (sheets exhale_*): they thin out with the mist.
- Same on the ice planet, with Reduce motion (fades in whole, stands still) and on battery saver.
- Honest notes: (1) the strand's vines are thinner than the knot's vines (about 9 px against 13), so where they meet
  you can see thin vines run in under thick ones. It reads as vines tying into a knot, not as a cut, but it is not
  one unbroken vine. Making the strand taller would fix it and would make the wall look taller than what hurts.
  (2) The knot's own left end still fades over a short 14 px; at 864 wide that edge can be found if you look for it.
  (3) The old band was a bright lime stripe; the new vines are dark with a lit rim, so the BRIGHT part of the wall is
  now the mist (about 70 tall, soft) and the knots. The strip that hurts is marked by the dark vines, which are
  exactly that tall. At 480 wide the vines are fine lines; they read, but they are quiet.
  (4) "Knot brighter than strand", measured on the pictures as drawn: the brightest tenth of the knot 0.94 against the
  strand's about 0.8; on average they are close (both are dark vines with a lit rim). The knot wins by size, rim
  and its soft light, not by a big number.

**Smoke checks added** (prefix "strand:", 10): the strand is cut, imported, loaded and drawn when present; the band
when missing (source and the dial); solid vines, clear between, faded ends; copies 0.8 apart; as tall as what
hurts and never taller than the knot; the knot drawn brighter and the strand tinted green; thins on the mist's ramp
at the gap and the fronts, no slices; still under Reduce motion; `_thorn_tick` and `_thorn_threat` the same bytes
as before (same length, same fingerprint) and reading nothing of the strand. The thorn3 checks all still pass.

**Files.** New: fx/boss/thorn_vine_strand.png (+ .import), tools/dev/strand_all.sh, tools/dev/strand_sheets.sh.
Changed: tools/cut_thornwing2.gd, battle.gd (Thornwing drawing block), tools/dev/smoke.gd, ART-QUEUE.md 9.2,
STANDINS.md S7, this file.

**Looked at** (of the 83 sheets): the gap close-up at 864 (hive, ice, battery saver) and 480 (hive), exhale frames
5 (Reduce motion), 10 and 22 at 864, the whole field near the hero at 480 (hive) and mid-sky at 480 (ice). The
rest were made and are in the folder; NOT each one opened.

**NOT checked.** A phone (frame rate, how fine the vines are in a hand, the drift at 60 / 120 Hz). The time of a
frame. In pictures: the enraged wall, a wall fading away, two walls at once. A seeded fight traced step by step
before and after (the drawing uses no random numbers and the two rule functions are the same bytes; thorn3 did
trace them). The 480-wide gap close-up sheets are cropped a little high (the wall sits at their bottom edge); the
wall_w480 sheets show it whole. Luna has not seen it in the wall yet.

**For Luna (nothing blocking).** If the joint at the knot should be perfect: the knot's vines and the strand's vines
at the same thickness (either a strand with thicker vines, or a knot whose three vines leave its left edge thinner).

### Review of the vine strand (independent, 9 Dec 2026, branch review-strand)

**Verdict: good to merge. The strand beats the old band in every state I looked at; nothing in the game's code
needed fixing.**

- **Scope.** The whole diff against 41174552 read: battle.gd only inside the Thornwing drawing block (one load
  line, eight constants, `_thorn_draw_strand`, one extra argument on `_thorn_mist_run` whose default is the old
  value, the old band kept under an `else`), the cutter, smoke, two capture scripts, three docs, the new picture.
  Nothing else.
- **Rules.** `_thorn_tick` and `_thorn_threat` cut out of the file before and after: the same fingerprints. Two
  seeded stage 5 fights (seeds 1 and 2, to their end, step 8009 for seed 2) played with the battle.gd of before
  and of now, the fight's state written every 250 steps: 64 lines each, **no line differs**
  (captures_review/rv_strand/trace/). Smoke OK, 0 failures; the thorn3 and strand checks pass.
- **The cutter** run again: writes the same bytes for the strand and for the other three pictures. The cut
  picture is her painting at its own proportions (867 x 256 of hers -> 543 x 160): not stretched or squashed.
- **Draw calls**, measured again: 198.0 -> 199.0 with one wall (battery saver 195.0 -> 196.0), the same at 480
  and 864 wide. One more.
- **Own pictures** (captures_review/rv_strand/: 57 frames a width before and after, 83 sheets, stacked into
  strips). Opened: every gap close-up (Hive, Reduce motion, battery saver, ice; 480 and 864); all seven breath
  frames on the Hive at 864 and at 480; the breath with Reduce motion, on battery saver and on the ice planet at
  864 (all seven each); at 480 the first four with Reduce motion, all seven on the ice planet and frames 22-40
  on battery saver; mid-sky and near the hero on the Hive (864, 480), the ice planet (864), Reduce motion and
  battery saver (480), low by the base (864, 480); plus close-ups at 2.6x-4x of the knot's joint and of where
  two copies cross-fade.
  NOT opened (about 15 of the 83, each the same state as one I did open at the other width): at 480 the breath
  with Reduce motion frames 22-40 and battery saver frames 1-16; mid-sky / near the hero at 864 with Reduce
  motion and battery saver; the ice planet's whole field at 480.
- **What I see.** Better than the band everywhere: the lime ribbon with its own mist is gone, the wall is one
  green, and the gap is the first thing the eye finds (the two knots and the posts are the brightest, thickest
  pieces; the vines between are dark with a thin lit rim). No seam and no doubled vine ends where copies
  overlap, at 4x either (the one vine stub you can find mid-wall is in Luna's painting: a pruned branch). No hard
  edge at the breath's front: the vines thin out with the mist, frame after frame, no jump between frames. With
  Reduce motion it fades in whole and stands still. Thickness: the weave of vines is about as tall as the old
  band and thorn tip to thorn tip it is 48 against the 44 that hurts; the wall looks neither thicker nor thinner
  than before.
- **The one soft spot: the joint at the knot.** At 864 wide, if you look for it, the knot's three thick vines
  end about 14 px before their picture's edge and the strand's thinner vines run on from under them. It reads
  as vines tying into a knot, and the old band had the same joint (thin black brambles under the same thick
  ends), so it is not worse. I tried the cheap fix (the knot's inner end fading over 26 px instead of 14): the
  thick ends dissolve a little more softly, but the strand's vines then show through the half-faded knot vines
  as a double. Not clearly better, so taken out again; the knot picture is untouched. The real fix is Luna's
  (the "For Luna" note above: the same vine thickness in both pictures).
- **Fixed by the reviewer (tools only).** The 480-wide sheets were cropped too high (the wall sat on the bottom
  edge of the gap close-ups and left the breath sheets after frame 16): crops moved in tools/dev/strand_sheets.sh.
  Both capture scripts take STRAND_KEY (another save folder and picture folder), so a reviewer's set does not
  overwrite the builder's.
- **NOT checked.** A phone (how fine the vines are in a hand, the drift, frame time). The enraged wall, a wall
  fading away, two walls at once, in pictures. Sound. Luna has not seen it in the wall.
