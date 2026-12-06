# Prism, Arc, Solstice and Berg fly as themselves, and are released (2026-12-05)

The last four heroes of wave 1 are cut from Luna's fight pieces and rigged exactly the way Cinder and Tusk were
earlier the same day (REVIEW-cinder-tusk-fight.md). In a fight each one is built from his own pieces and moves like
the others: he leans into a drag and settles, the head turns to the nearest bug and nods after a shot, the weapon
kicks, he flinches when hit and pops on the ability, and his own extras move his own way.

Because `heroes/<id>/fight/body.png` now exists for all four, the release switch (`Heroes.released`) opened for them
with no change to heroes.gd. **All six of wave 1 are now in the game for players: 18 heroes.**

## Pictures (captures_review/wave1fight/, not in git)

- `<id>_proof.png`: Luna's whole picture | the rig at rest at the same size | three moments of a real AUTO fight
  (stage 12), the hero three times bigger.
- `<id>_moves.png`: rest, right, left, climb, back up, firing, heavy shot, hit, ability; under it the hero at fight
  size beside Frost, Ember and Tundra (at rest and firing): the same size rule.
- `<id>_fight_1..3.png`: the whole fight screen. `heroes_page_<id>.png`: the Heroes page with dev mode OFF
  (save_rich): each one in the roster with his rarity and role, no ART COMING chip, Recruit / Unlock.
- The fit check (rig over the whole picture, tools/dev/fight_fit.gd) was run for each until the pieces sat right.

## What each one looks like now

- **Prism** (Epic, a rifle: class "main"). The big faceted crystal head on its metal collar, the dark pack with the
  blue core, two thrusters with pale flames, clear crystal arms and legs with their black straps; the left arm held
  out low, the crystal rifle up in the raised right hand. Luna painted the rifle at a slant, so its grip and muzzle
  are their own points (new dial: `top_grip` may be a point, with `top_muzzle`); his bolts leave the crystal tip.
- **Arc** (Rare, class "main"). The finned helmet and copper collar, the harness with the glowing core, the
  coil cannon up in his one raised hand. He has **no legs and no left arm**: the rig now draws neither when a kit
  has none. His torso is long on the whole picture (the coils wind round it), so the body picture is cut in two:
  the harness above, the two thrusters below (`jetpack`, set where the nozzles are on the whole, under the lowest
  coil). The two coils of his body **sway slowly on their own beats** (the same "sway" as Inkwell's tentacles); the
  tail fin swings between the jets.
- **Solstice** (Epic, class "sidearm"). The furry head with its two antennae, the harness with the star and
  the violet core, two small thrusters, short legs with metal boots; the big nebula wings beat slowly (the same
  wing beat as Orbit's). No left arm (under her wing on the whole). The forked wand is up in her raised right paw
  above the wing. Her motes (code light, drawn on the light layer over her) still read over the wings: white
  crosses with a glow, seen in the fight pictures.
- **Berg** (Legendary, class "heavy"). The glacier shell with the rune rim and the blue core is his body;
  his head **peeks out from under the shell** (new dial `head_under`: the head is drawn before the body). The frost
  cannon is held up in his raised right hand (`in_hand`, like Cinder), the left arm hangs with its claws out, the
  armoured legs splay out, the short tail swings between the two thrusters. Pale: he takes less of the fight
  brightening (`lift` 0.85, as Tusk).

## Same size, same hit area

Head top to lowest point on his own whole picture fills the same height on screen as everyone else: Prism 852 px of
his picture (crystal head top to crystal toes), Arc 820 (helmet fin to tail fin), Solstice 545 (fur top to boot
soles: her antennae and wings stick out, so she comes out WIDE, about the width of Ember with her wings spread),
Berg 635 (head top to tail tip). Checked beside Frost, Ember and Tundra in the moves pictures. The hit area lives in
battle.gd and was not touched.

## How the pieces were fitted (and what is approximate)

Luna painted every piece BIGGER than on the whole picture, so each is scaled down to its size there, measured on
landmarks of the whole (cores, collars, nozzles, bracers, boot bands, wing roots):
Prism body 0.57, head 0.52, arms 0.34 / 0.35, legs 0.58, rifle 0.48; Arc harness 0.42, thrusters 0.58, head 0.28,
arm 0.29, coils 0.4, tail fin 0.17, cannon 0.3; Solstice body 0.42, head 0.45, arm 0.25, legs 0.24, wings 0.52,
wand 0.36; Berg shell 0.6, head 0.33, arms 0.25, legs 0.34, tail 0.18, cannon 0.4.

- The weapons stand up straight at rest, as for every hero (the whole pictures hold them at a slant). Berg's cannon
  and Prism's rifle are slimmer than on the whole: that is how Luna painted the pieces.
- Prism's hand piece is painted open: the fingers lie over the rifle's black grip rather than round it.
- Arc's coil pieces are two S shapes; the whole picture winds the eel about four times round him. Two S shapes
  overlapped come close; the lower coil's cut end shows at his right side over the arm. If Rudy wants the exact
  winding of the whole, that is a redo for Luna (one coil piece painted as on the whole), not a code change.
- Arc's tail fin is a fan without the stem of the whole picture; it is turned over (the piece came fan up).
- Berg's head is painted from behind (tall); on the whole it is seen from above (short). Drawn under the shell, its
  lower half and its collar are hidden, so the visible part matches the whole.
- Solstice's antennae are a little closer together and shorter than on the whole.
- The flames are the usual short flame pictures under the nozzles (they stretch in a climb), not the long streaks of
  the whole pictures.

## Released: what changed for players

- All four are now in the beacon pools, the Marks shop, the roster, the hero quests (their own ladders), the
  collection book and every hero count; their own cards enter the card book. The ART COMING chip is gone.
- Counts follow `Heroes.pool()` (18 now): **Full Squadron** ("Own every hero", `Achievements.goal()`), the
  collection book's shares, the 30-day track's day-30 choice. Nothing hard-codes 12 or 14.
- **Recruit Beacons** (open for Rudy): Rare results are now shared by five (Arc joins), Epic by four (Prism and
  Solstice join Hollow and Nyx), Legendary by two (Berg joins Ember). So a WANTED Rare now gets 60% of the Rare
  results (was 62.5%), a wanted Ember 75% of the Legendary ones (was all of them), and a Legendary tag can now
  give Berg's shards. The rules did not change, only the pools grew.
- The 30-day track's day 30 leaves out Legendaries (as before): Berg is not offered there, like Ember.
- **The store listing text** (store_listing/LISTING.md, SCREENSHOTS.md) still says "twelve heroes": NOT changed,
  left for the next listing pass (Rudy).

## Code changed

- `tools/cut_frost_fight.gd`: SETS rows for prism, arc, solstice, berg (Arc's body cut into `body` and `jetpack`
  with boxes, every flame cut from a box).
- `hero_fight.gd`: SETS entries for the four; the rig copes with a kit with no legs (`leg_l` / `leg_r` absent) or no
  left arm (`flipper` absent), and loads only the pieces a kit names; `head_under`; `top_grip` as a point with
  `top_muzzle`. The other fourteen are drawn exactly as before (same order, same numbers).
- `tools/dev/smoke.gd`: the release checks now expect all six released; the held-back path still runs (Berg is
  played as unreleased for one block by faking his cached "fight body is in" answer, then restored and checked
  back in all pools, 18 heroes); every piece the four kits name exists; the beacon odds checks are worked out from
  the pools (Rares, Legendaries) instead of the old fixed numbers; day 30 counts the heroes below Legendary.

## Checks

- SMOKE OK (0 failures).
- The real fight, the proof and the moves pictures were looked at for all four; the Heroes page (dev mode off) was captured for all four and looked at for Berg.

## Not checked

- Not on a phone, not at 30 fps rest mode, not played by hand; `modes_check.gd` (the long check) was not run.
- Each was watched in one short AUTO fight (about 8 seconds of stage 12); not a boss fight, not a whole stage.
- The Home wallpaper, the Expedition board figure and the Campaign map figure use the same rig code; they were not
  looked at with these four (Arc without legs included). No skins or looks for them yet.
- The Weapons page showcase pictures (show_main / show_sidearm / show_heavy) are cut but were not looked at.
- Balance with 18 heroes in the pools (beacon odds per hero are lower) was not measured.

## Review (2026-12-05, branch review-rig4)

Looked again at every proof and moves picture, and at each hero drawn three times bigger over Luna's whole picture
(rest and climb, with and without the flames). The pieces line up with the whole for all four; the weapon is in the
hand; Arc's coils sway and Solstice's wings beat sensibly; the four come out the same size as the others (Solstice
wide with her wings). Released for players: in every pool, list and count (`Heroes.pool()`, 18); Full Squadron and
the collection book follow the pool; nothing earned is taken away (claimed book rewards and reported achievements
are kept); boss shards reach an owned new hero (`hero_for_planet_owned` walks the pool). Old saves need nothing.

Fixed:
- **Smoke skipped Berg's release checks.** The held-back block takes Berg out of the released list while it plays him
  as unreleased, so the per-hero release checks (owned, he flies for a player, has his quest ladder, a boss of his
  element pays his shards) ran for five of the six. They are now one helper (`_wave1_released_ok`), run for Berg
  too once he is back.
- Stale comments: "14 heroes" in achievements.gd and "builder B adds Arc, Solstice and Berg" in heroes.gd.
- Merged main (Expedition 2 landed kit, weapon side views): no conflicts, SMOKE OK.

Noted, not changed:
- **Prism's flames hardly show.** His nozzles sit over his clear crystal belly, and the flames are drawn as light
  (added on top): white-blue on white crystal comes out as a pale white streak, not the blue jets of the whole. They
  are there and stretch in a climb, but read weakly in a fight. Options for Rudy: Luna paints a deeper blue flame for
  him, or his flames are drawn as a picture over him instead of as light (a code dial). Left as is.
- Berg's tail piece is Luna's banded stub (not the tapered scaled tail of the whole) and his legs show their boot
  soles: that is how the pieces are painted.
