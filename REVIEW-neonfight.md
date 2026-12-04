# Neon Runner in the fight (2026-12-04)

Question: does every hero's Neon Runner look fly and fire correctly in the fight, the way his basic look does?

## What was there already

REVIEW-customisation.md (and a line in CLAUDE.md) said the Neon fight pieces were "on disk but not fitted". That
was out of date. On 2026-12-03 all twelve were wired one by one: each has its own joint points in
`hero_fight.gd` LOOK_SETS ("rook/neon" ... "ember/neon"), measured on Luna's Neon fight picture, plus her Neon
weapon from above (`top_<class>.png`, tools/cut_skin_top.gd) and, where she painted one, its own jet flame. Rook's
Arcade and Toxic colourways use Rook Neon's joints. Both stale notes are corrected now.

So this round was a check of all twelve: flying and firing, next to the basic look, plus fixes where it was off.

## How it was checked

- **tools/dev/look_sheet.gd** (new): one picture per hero, basic look on top, Neon below, in eight moves (still,
  right, left, climb, back up, fire, fire again, ability). A cyan cross marks where his bolts start (the same
  `HeroFight.muzzle` the fight uses), with both guns marked for the two-gun heroes (Sparks, Blaze) and the one that
  just fired brighter. Under it, both looks at the real fight size.
  Pictures: `captures_review/neonfight/sheet_<hero>.png` (+ `sheet_rook_arcade.png`, `sheet_rook_toxic.png`).
- **tools/dev/look_fight.gd** (new): a real fight (stage 12, AUTO on) in the look, from a test save in its own
  folder, screen saved twice, plus the hero cut out three times bigger.
  Pictures: `captures_review/neonfight/fight_<hero>_1.png`, `_2.png`, `_hero.png` crops,
  `fight_heroes_sheet.png` (all twelve crops on one sheet).
- tools/dev/fight_fit.gd takes `FIT_SRC` now (Rook's Neon picture lives in art_src/skins_try/, not skins_in/).

I looked at every sheet and the real-fight sheet.

## Result per hero

| Hero | Neon in the fight | Muzzle |
|---|---|---|
| Rook | Right. Arm raised with the pistol, jets at the pack, legs swing | at the pistol tip |
| Rook Arcade / Toxic | Right (same joints, own colours) | at the pistol tip |
| Frost | Right. Cone blaster held up, pink sole flames | at the cone |
| Sparks | Right. Both arms up, a pistol in each, hood with antenna | each gun's tip, in turn |
| Hollow | Right. Cannon on the shoulder, halo, arm hidden as on the basic | at the cannon's mouth |
| Nyx | Right. Rifle up, tail swings | at the rifle tip |
| Ember | Right. Wings beat, tail swings, head flame | at the rifle tip |
| Tundra | **Fixed.** His raised claw stuck out beside the cannon like a wave; now tucked behind it like the basic look | at the cannon's mouth |
| Patch | Right. Disc launcher on the shoulder (the claw is part of Luna's weapon), tail | at the disc |
| Inkwell | Right. Dome, claw arm holds the long sprayer up | at the sprayer tip |
| Mirage | Right. Tail, green flames ride his sneakers | at the weapon tip |
| Blaze | Right. Two blasters (his gauntlet arm mirrored), mane, tail | each gun's tip, in turn |
| Orbit | **Fixed (two things).** His right wing was painted raised high with the left flat, so he flew lopsided: both wings now spread up evenly like the basic owl. The rifle stood up out of the middle of his hood: moved out to the hood's edge, where the basic one holds it | at the rifle tip |

Real fight (AUTO): all twelve fly in Neon; bolts and beams leave from the weapon (seen clearly on Frost, Ember, Inkwell
and Nyx). No new text anywhere; nothing in the fight changed except how these looks are drawn.

## The fixes (hero_fight.gd LOOK_SETS only)

- `tundra/neon` arm: `top_rot` 0.65 -> 0.2 (the arm points up behind the cannon; the cannon itself does not move).
- `orbit/neon` arm: at (625, 565) -> (655, 550) (the rifle sits at the hood's right edge; the small arm patch stays
  under the wing).
- `orbit/neon` wings: left `rot` 0.1 -> 0.3, right -0.1 -> 0.75 (the right wing turned down to mirror the left,
  both lifted a little). The wings still beat, sweep back in a climb and fling on the ability as before.

No art was drawn or changed.

## For Luna (nothing blocks; taste only)

1. **Blaze Neon jet flames are small.** Her Neon flame piece is a third the size of his basic one (it matches the
   small nozzles she painted), so he looks to fly on weak jets next to his basic look. If Rudy wants more push: a
   new Neon flame, "the same flame cut out of the whole picture at twice the size", 1024 black.
2. **Orbit Neon wings**, only if the turned right wing ever looks odd on the phone: a fight picture with both wings
   spread level and even, like his basic one. In my pictures the turned wing reads fine.

## Not checked

- On a phone (all pictures are from the PC window).
- Rook Arcade / Toxic in a real fight (sheets only; they share Rook Neon's joints and his fight was checked).
- The Try window and the Home wallpaper figure in a Neon look (they draw the same HeroFight figure).
- Long play: only a few seconds of each real fight were captured.
