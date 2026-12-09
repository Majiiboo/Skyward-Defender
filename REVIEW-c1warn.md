# REVIEW c1warn: combat pass 1, the SEEING half (8 Dec 2026)

Built from COMBAT-PLAN.md pass 1 (approved 8 Dec). This is only the "can I see what is coming for me" half:
the base's readability, the base fall, boss warning timing, Core Pulse and the refresh confirm are the other
builder's (c1base). Nothing from passes 2-4 is in here. No new text on the fight screen.

Luna's rule, now true in the code: **filled light is yours, hollow light is coming for you.**

Pictures: `captures_review/c1warn/` (before and after of the same states; list at the end).

## 1. What was wrong (the audit, confirmed in the code)

The fight is painted as stacked sheets. Every ground warning (runner lanes, hazard circles, Spotter circles,
lob rings) and almost every enemy tell (the dive mark, the spit ring, the boss's target ring) was on the BOTTOM
sheet: under the bugs, under the hero and his glow, under enemy shots, under every explosion and under the damage
numbers. In `01_spot_before_after.png` (left half) a Spotter circle is closing on the hero under an explosion and
you cannot find it.

## 2. What changed

**a. One warning sheet, just under the HUD.** The order is now, bottom to top: the world, the hero, YOUR light,
enemy shots, the enemy's painted light, WARNINGS, the HUD. On the warning sheet: runner lanes (their edges and
arrowheads), hazard circles, Spotter circles, lob rings, the meteor lanes' circles, the Sentinel firing line's
lock line, and each enemy's tell (Stinger flick, the Dart's pod rim, the red dive line and mark, the spit ring,
a shooter's aim mark, the Nimbus strike line, the boss's target line and rings, the ghost of a slash, the rings
round a charging claw or mouth). Nothing but the HUD can cover a warning any more. Enemy shots are now above
your own light too (they were under it).

**b. Luna's danger grammar.** Every warning is drawn as strokes only (a ring, a line, never a soft filled glow)
with a dark edge under each stroke, so it reads on top of a white explosion as well as on a dark sky. The soft
discs that sat under some warnings stay on the ground, dim, under the hero (the lob's dark shadow, the circle's
dark floor, Luna's gold lane light). Only danger closes inward now:
- the lob's ring used to GROW with its shadow; it is now a fixed ring at the true splash size with a second
  ring closing onto it;
- the dive mark used to throb; it now closes as the dive nears;
- three friendly things that closed inward were changed: the Orbital strike's reticle (now a steady size,
  brightening), the Aegis band forming round the hero (now fades in at its final width), a fallback gravity
  swirl (turns instead of closing).
- Luna's gathering glow at a boss's mouth or claw is light, so it stays light; the WARNING is a new hollow ring
  closing on the same point.

**c. Hostile shots: a dark core in a bright rim, with a tail.** Every enemy shot (goo, lob, lava, poison, boss
goo, rivet, laser, arc, shard, plasma ball, Thornwing spine, the plain dot) now carries the same mark at its
head: a near-black core inside a bright ring in that enemy's colour, a short tail behind. The Monolith's wide
crescent gets a dark line along its middle instead. Luna's painted shots are untouched underneath; the mark is
placed over them. Your own shots stay filled light, so Solstice's violet bolts and a Lancer's violet shards no
longer look alike (`05_lancer_before_after.png`, `06_grammar.png`). Pickups are unchanged (soft, faceted,
sparkling, never dark-cored). A homing missile keeps its own look (it is a little Dart with a flame).

**d. The hero readable inside his own effects.**
- A thin dark outline round the fight hero, outside his blue rim (fight only; Home's background fight and the
  menus are unchanged).
- Your own light is held back right over him: inside a small circle round the hero the friendly light sheet
  keeps half its strength, fading to full a little further out. An ability or an explosion on top of him can
  no longer white him out (`04_ability_before_after.png`). Side effect, small: his bolts are a touch dimmer for
  the first few pixels off the muzzle, and a big ring of light shows a faint clearing where he stands.
- The same thin dark outline on the smallest machines: Shardlings and Slivers (Crystal), Hot Coals (Magma), and
  their cousins Junk Bolts, Static Beads, Nanites.
- The middle of the Magma sky is a little darker (a soft band, 30%).

**e. Damage numbers.** At most 20 on screen. From 10 on screen, a bug's hits add up for longer (0.7 s instead of
0.25 s), so each bug shows one number; at 20 a bug simply keeps adding up until there is room. Crits and big hits
(half a bug's health in one go) always show: on a full screen they replace the oldest small number. Numbers are
still on the world's sheet, so they can never cover a warning or a shot.

**f. The boss burst flash.** It was the whole screen white (90%) for half a second. Now a 32% flash for a fifth
of a second, and none at all with Reduce motion on.

## 3. Measured

Frame cost, a 45-bug field (stage 52, Rook on AUTO, bugs topped up to 45, 900 frames, PC, vsync off; two runs each):

| | middle frame | average | slowest 5% | draw calls |
|---|---|---|---|---|
| Before | 7.07 / 7.24 ms | 7.68 / 7.74 ms | 10.1 / 10.2 ms | 507 / 517 |
| After | 7.18 / 7.25 ms | 7.71 / 7.99 ms | 9.7 / 10.1 ms | 536 / 546 |

So about 30 more draw calls and no measurable change in frame time on the PC. A first version of the hero's
outline used eight copies of him and cost a full millisecond (620 draw calls); it now uses four and the blue rim
fills the gaps. This is a PC number: the phone has not been measured.

Quick check: SMOKE OK (0 failures), with a new block "c1warn" (sheet order, the pen, the dark core, the number
ceiling, the flash, the outline). One older check was updated: it said the enemy shots sit UNDER the light
sheet; they are above it now. Long check: MODES OK, 78 of 78 cases
passed (in its own save folder).

## 4. For Luna (one small picture)

`fx/hostile_core.png`: the hostile shot's head. The code draws a stand-in of the same layout until hers is
there; hers drops in with no code change.
- It flies UP its picture. The core's centre sits at 50% across, 30% down. The bright rim's outer edge is 27% of
  the picture's width from that centre. Below it, a short tail fading out to the bottom edge.
- Rim and tail WHITE or pale grey (the code tints them to each enemy's colour). Core near-black.
- Real transparency, NOT a black background: the core is black, so keying black away would eat it. About
  128 x 214 px is plenty.

## 5. Things that are different on purpose (say if any feels wrong)

1. Ground circles are now drawn OVER the hero and the bugs (their rings; the dark floors stay under). Earlier
   code put them under him on purpose so he was never hidden; they are thin rings now, so he is not hidden, but
   it is a change you will notice.
2. Luna's gold lane keeps its light on the ground; two thin gold edge lines and the arrowheads are what sits on
   top. Gold is still also the coin colour (the plan deferred a reserved danger colour).
3. The Hive ring's gap (set-piece, stage 9) was left on the ground: it marks the SAFE way out, not a danger.
4. The dark core covers the middle of Luna's small globs (goo, lava). If she would rather the whole shot be her
   one new sprite, that is a one-line change per shot.

## 6. Not checked

- A phone: frame time, whether a 1.2-pixel ring with a dark edge is thick enough on a small screen, the
  hero-clearing shader on the phone's graphics chip (it is one line of shader, but it has only run on the PC).
- Reduce motion and Battery saver were read in the code and covered by smoke, not looked at in pictures.
- Not seen in a picture: the Sentinel firing line's lock line (stage 59), the Thornwing, the boss's slash ghost
  and claw rings, the Stinger flick, the Dart's pod rim, the Monolith crescent's dark middle. (The new boss flash WAS
  seen: `raw/after/die/die_1.png`, the whole fight still visible through it.)
  They go through the same pen as the ones that were seen.
- The Magma sky band: the Magma sky is already mostly dark space, so the band changes little; orange bugs are
  lost against orange EXPLOSIONS more than against the sky. Left gentle on purpose.
- The damage-number ceiling was proven in smoke (60 bugs hit at once show 20), not counted in a live picture.
- Other friendly effects that might close inward were searched for by code pattern (rings whose radius falls),
  not by watching all 18 heroes' abilities.
- The balance simulators: damage numbers no longer draw from the fight's random stream when they are held back
  on a crowded screen, so a seeded simulation can differ from the pass 0 baseline by noise.

## 7. Where it is in the code

- battle.gd, banner "c1warn" at the end: the sheets (`_c1_sheets`, `_c1_redraw`), the pen (`_w_line`, `_w_arc`,
  `_w_poly`, `_w_ell`, drawn by `_c1_draw_warn`), the cores (`CORE_OF`, `_c1_draw_cores`, `_c1_core_tex`), the
  hero's clearing (`_c1_light_mat`, `HERO_CLEAR`), `_c1_bug_ink`, `_c1_sky_band`, the number ceiling
  (`DMG_CAP`, `_c1_dmg_float`), the flash (`BOSS_FLASH_A`, `BOSS_FLASH_T`), a capture hook `_dbg_c1warn`.
- Each warning helper now calls the pen in place of draw_line / draw_arc: `_draw_spot`, `_draw_strikes`,
  `_lob_shadows`, `_draw_lanes`, `_sting_draw`, `_mis_draw`, `_draw_boss_warn`, `_draw_boss_sig`,
  `_sp_draw_line`, `_sp_draw_ground`, `_draw_brains`, the dive mark and spit ring in `_draw_enemy`.
- pilot_rig_view.gd: `ink` (the outline layer), the Aegis band.
- tools/dev/smoke.gd: block "c1warn" at the end.

## 8. Pictures (captures_review/c1warn/)

- `01_spot_before_after.png`: a Spotter circle and a hazard circle under a friendly explosion (Ember, stage 24).
- `02_busy_before_after.png`: a busy late stage (52).
- `03_boss_before_after.png`: a boss's target mark on the hero (stage 30).
- `04_ability_before_after.png`: Ember's ability in a crowd (stage 44).
- `05_lancer_before_after.png`: Solstice against Lancers, Shardlings and Slivers (stage 35).
- `06_grammar.png`: every hostile shot in a row, three circles, a lane, an explosion on the hero.
- `raw/before/`, `raw/after/`: every frame taken (`raw/after/die/` = the softer boss flash).
- The folder is git-excluded: the pictures stay in this working copy, they do not travel with the branch.
