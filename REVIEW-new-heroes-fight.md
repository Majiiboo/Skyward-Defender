# The six new heroes fly as themselves (2026-11-30)

Branch `worktree-agent-a05d1b4d82df3bd81`. Luna's 58 fight pieces are cut and rigged. In a fight Orbit, Patch
(gizmo), Tundra, Inkwell, Mirage and Blaze are no longer a tinted stand-in of an old hero: each is built from
his own pieces and moves the way the first six do (leans into a drag, legs trail, head turns to the nearest
bug, weapon kicks, flinch on a hit, the pop of the ability).

Nothing in heroes.gd had to change: the stand-in (Heroes.fight_art_id / fight_tint) switches itself off for a
hero the moment `heroes/<id>/fight/body.png` exists, and the "ART COMING" chip on the Heroes page goes with it.
battle.gd was not touched. No text was added anywhere.

Proof pictures: `captures_review/newfight/<hero>_proof.png` (her whole picture | my rig at rest | three frames
of a real fight), `<hero>_moves.png` (still, right, left, climb, back, firing, heavy shot, hit, ability) and
`scale.png` (the new six beside Frost and Ember at the same setting).

## What each one looks like now

- **Tundra** (polar bear, Heavy). Round white body with the back plate, two fat thrusters with ice-blue flames,
  left arm held out, the frosted cannon on his right shoulder with the paw steadying it. Close to the whole
  picture. A white hero burned out under the brightening every hero gets in a fight, so he takes less of it.
- **Orbit** (owl, Rifle). Flies on his wings: they beat slowly, sweep back in a climb and fling wide on the
  ability, the way Ember's do. The fan of tail feathers swings. No jets. The long sniper rifle is under the
  right wing, as on the whole picture. Close to the whole picture.
- **Patch / gizmo** (raccoon, Heavy). Backpack of scrap with the one home-made rocket and its green flame, the
  big ringed tail swinging behind him over his left leg, the pipe launcher with its hopper of nuts on the shoulder.
- **Inkwell** (octopus, Rifle). The glass dome with the little octopus, four tentacles behind the dome that sway
  slowly, each on its own beat, and give only a little when he moves (calm, as asked). Mechanical arms, walker
  legs, one violet thruster flame, the ink sprayer in the right claw.
- **Mirage** (fox, Sidearm). Tall ears, the scarf and the flame-tipped tail trail softly behind a sideways
  move and stretch in a climb. Her two small boot flames ride her legs (they are in her boots, not on her back).
- **Blaze** (lion, Twin). The flame mane is his head piece: it only breathes (a 1% swell), nothing is drawn over
  it. Thin tail with its flame tip swings. Two thrusters with gold flames. See "Rudy to decide" for his arms.

## Same size, same hit area

Every hero is scaled by the same rule as the first six: head top to boot soles on his own whole picture fills
the same height on screen. (Mirage's tall ears and Blaze's mane count as "head", as Ember's horns do, so their
bodies come out a little smaller than Frost's; Tundra comes out wide.) The hit area lives in battle.gd and was
not touched.

## What is approximate (honest list)

Luna's tool did not cut the pieces out of the whole picture; it painted each piece again, smaller, in the
middle of its own picture. So every piece was brought back to its size on the whole (enlarged 1.0 to 1.3
times: a little soft if you look very close, not at fight size), and some pieces are a slightly different
shape from the whole:

- Tundra's body came as a plain fur egg, longer than on the whole, without the side straps; his pack is about
  15% smaller than on the whole so that the egg does not hang below his boots.
- Tundra's and Patch's raised right arm is mostly hidden behind the shoulder weapon (the same happens to
  Hollow, the old Heavy hero: the class carries the weapon on the shoulder).
- Patch's body has a tall patched dome above the gears: his pack sits lower on his back than on the whole.
- Orbit's wings are a little more drooped than on the whole; his legs are thinner.
- Inkwell's collar is narrower than on the whole (the dome overhangs it slightly).
- Mirage's body is longer than on the whole (there her legs are foreshortened); her pistol came straight, not curved.
- Blaze's blaster came long and thin (see below).
- Top-view weapons follow the first six's rule (carried big and close), so they are larger than the small
  weapons on the whole pictures.

Keying: white and light pieces showed a dark line all round (the black background left in the soft edge). The
cutter now gives half see-through edge pixels their own colour back for the new six (nothing is repainted).
A few dark specks remain on the edge of Patch's fur and tail and on Mirage's tail if you zoom far in.
Four flame pictures (gizmo, inkwell, mirage, blaze) have a hair-thin line down the whole picture: the cutter
takes only the box with the flame, so it does not show. The black inside the cuff ring of Blaze's blaster is
opened so his arm shows through.

## Rudy to decide

**Blaze's two arms.** His class is Twin (a blaster on each forearm), but Luna's approved whole picture shows
ONE blaster on the right arm and the big clawed gauntlet on the left. The first Twin hero (Sparks) gets his
right arm mirrored to the left. For Blaze I kept the gauntlet, because it is his look: the right shot leaves
the blaster, the left shot leaves the claws of the gauntlet, and each arm kicks in turn. If you would rather
have two blasters like Sparks, remove `"left_own": true` from his entry in hero_fight.gd (one word).
DECIDED 2026-12-03: two blasters (done, REVIEW-homeafk.md).

## What Luna could redo (none of it blocks; in order of how much it would help)

1. `blazefight_top_weapon.webp`: came as a long thin tube (about 1 wide to 5 long). It should be SHORT and FAT
   like the blaster on his whole picture: about 1 wide to 2 long, a wide mouth, and the cuff big enough for
   his forearm to pass through. 1024 x 1024, black background, seen from straight above, pointing up.
2. `tundrafight_body.webp`: came as a plain egg of fur. It should show his body as on the whole picture: the
   side straps and belt, the pack as wide as his head, the body ending just under the thrusters (not a long egg).
3. `gizmofight_body.webp`: the gears and the rocket should sit high on his back, right under the head, as on
   the whole picture (now there is a tall patched dome above them).
4. `miragefight_top_weapon.webp`: her pistol is curved on the whole picture; the piece is a straight bar.
5. For any future pieces: the same request as before, "the same picture with everything removed except this
   piece", so that size and shape match the whole.

## Tools added or changed

- `tools/cut_frost_fight.gd`: SETS rows for the six; per hero and per piece key strength, a box for a flame,
  a ring opener, `CUT_TO=<folder>` for a trial cut that does not touch the game's pictures.
- `tools/dev/fight_fit.gd` (new): lays the rig over Luna's whole picture at her picture's own size
  (`FIT_HERO=tundra FIT_OUT=...png`), with FIT_POSE for a move and FIT_MARK for the pivots.
- `tools/dev/fight_capture.gd`: `FC_HERO=<id>` shows any hero without a save.
- `hero_fight.gd`: the six SETS entries, plus small new dials used only by them: `lift` (a white hero),
  extras `rot` and kind `sway` (tentacles), arm `skew` (an arm painted at an angle), `boot_jets`, `breath`,
  `left_own`. The first six are drawn exactly as before (their pictures and numbers are untouched).

## Not checked

- Not on a phone. Not at 30 fps rest mode.
- The Home wallpaper, the Expedition board figure and the Campaign map figure use the same pieces; they load
  (smoke passes) but I did not look at them with the new six.
- The Weapons page showcase picture of each new weapon (`show_<class>.png` is cut) was not looked at.
- Specialty weapons, evolutions and the wingmate were not looked at with the new figures.
- `tools/dev/hero_check.gd` and `modes_check.gd` were not run: no number of any hero changed, only how he is drawn.
- Blaze was seen firing in one AUTO fight and in the hero viewer, but I did not confirm frame by frame that
  every second shot starts at the gauntlet's claws; nobody has played him by hand.
- Each hero was watched in ONE short AUTO fight (about 20 seconds of stage 26) and in the hero viewer; not in
  a boss fight, not through a whole stage.
