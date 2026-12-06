# Two fixes from Luna's review of dev479 (2026-12-05)

## 1. Expedition 3's gate burns cold

On Hollow Meridian's landed map the boss gate glowed with the shared warm red-orange halo: the only warm thing on
a cold world. The gate's light is now a value of each kit:

- `exp_land.gd`: `BOSS_GLOW` (the halo from below, Color(1.0, 0.25, 0.2)) and `BOSS_COL` (the gate's own colour,
  Color(1.0, 0.4, 0.45) = `Runs.KINDS["boss"].col`: its open glow and a stand-in's disc) go into `KIT_BASE` as
  `boss_glow` / `boss_col`; `use_kit` copies them onto the map. Expedition 3 sets both to Color(0.82, 0.78, 1.0),
  a cold violet-white like her meridian seam.
- `run_map.gd _ld_draw_stop`: the boss stop reads `_ld.boss_glow` / `_ld.boss_col`. Champions and enraged packs
  keep the shared red (`ExpLand.BOSS_GLOW`): that is the danger language on every planet.
- Expeditions 1 and 2 are exactly as before (same colours, same layouts: the fingerprints still pass).
- The dark trails into the boss on Expedition 3 were already the kit's own elite accent (dusk-dark with violet-white
  edges, `dark` / `dark_edge`): no red there. The floating board's red boss glow (`_draw_map`) is not drawn on a
  landed map.
- When the gate is the next stop, its open glow is now pale violet-white mixed with the shared gold "you may go"
  light (and the gold ring), instead of pink-gold.

Pictures (captures_review/luna479/, not in git): `e3_top_before.png`, `e3_top_after.png`,
`e3_gate_open_after.png`, side by side in `e3_gate_before_after.png`.

## 2. Arc reads at fight size

At 60 px he was a dark teal smudge on the dark sky. Arc only (`hero_fight.gd` SETS "arc"):

- **Edge light** (`HeroFight.draw_edge`, a new layer in `pilot_rig_view.gd`): his own silhouette in electric cyan,
  added as light behind him and spread 1.6 px (at 60 px tall) all round, so a thin band hugs HIS shape (coils,
  helmet, cannon). Not a disc, so it does not read as a power-up or a bolt.
- **A faint wide glow** (`HeroFight.draw_aura`, on the existing light layer behind him): cyan, alpha 0.15.
- Both **flicker** gently and irregularly (a slow breath, a shimmer, now and then a brighter crackle); with
  "Remove animations" (`Motion.reduced`) the light holds still.
- **Brighter outline**: the rim layer takes `HeroFight.rim_of()` (Arc: electric cyan; everyone else the shared
  `PilotRig.RIM`, unchanged).
- **Brighter coils**: a new extras dial `lift` (1.18 on his two coils).
- No other hero or look carries any of these. `tools/dev/fight_proof.gd` draws the aura and edge too.

Pictures: `arc_moves_before.png` / `arc_moves_after.png` (moves, and fight size beside Cinder and Solstice),
`arc_fight_before_N.png` / `arc_fight_after_N.png` (+ `_hero` crops), side by side in `arc_before_after.png`.
In the real fight (stage 12) he is now found at a glance.

## Checks

- SMOKE OK (0 failures). New checks: the gate's light per kit (1 and 2 the old red exactly, 3 cold violet-white,
  the map takes the kit's); Arc's aura/edge/outline/coil lift present and subtle, and no other hero or look has
  any of it, other outlines the shared one.

## Not checked

- Not on a phone; not played by hand. "Remove animations" was not switched on in a capture (the code holds a
  steady 0.9). The edge draws his figure 8 more times a frame (Arc only): frame time not measured.
- The edge also fills the small gap between his two nozzles and his tail fin with light (a glow round the fin);
  it reads as a discharge at fight size. If Luna dislikes it, lower `edge_a` / `edge_d` in his kit.
- The Home background fight and other places that draw the fight figure show his light too (not looked at).
- `modes_check.gd` (the long check) was not run.

## Review (branch review-l479)

- Confirmed: Expeditions 1 and 2 keep the exact old red (smoke + fingerprints); Expedition 3's gate is cold. Arc's
  aura, edge, outline and coil lift are his alone (no other kit has "aura", "rim" or "lift"; the outline shader keeps
  `PilotRig.RIM` for everyone else). At fight size he reads as a figure with a thin electric outline, not a disc,
  a shot or a pickup. Smoke only gained checks.
- Fixed: the pale violet-white at the old red's strength washed the OPEN gate out in a milky white fog (a light
  colour over dark ground reads about twice as bright as the red at the same alpha). The gate light's alpha is now
  its strength (`gk` in run_map.gd `_ld_draw_stop`, on the halo and the open glow; 1 = the old red, so Expeditions
  1 and 2 are unchanged). Expedition 3 uses 0.6. Smoke: Expedition 3's strength must be 0.4-0.8, and a missing
  landed map now fails the check instead of passing it.
- Left as is (for Luna): Expedition 3's champion fortress still glows the shared warm red (the danger language,
  kept on purpose). If she wants it cold too, it is one more kit value.
- Pictures (not in git): captures_review/rvl479/e3_gate_open_builder.png vs e3_gate_open_review.png (gate open),
  e3_gate_far_builder.png vs e3_gate_far_review.png (gate further off).
