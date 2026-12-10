# REVIEW rook10: Rook's torso, jetpack and jet fire in the fight (10 Dec)

Rudy, on a new save on his phone: "his jetpack doesn't show ... it looks like he has no torso, his legs are attached
directly to his arms ... there's no fire from his jetpack. It's a main thing."

Looks only. Nothing the fight plays with was changed (proof below). Not merged, not pushed, no APK.
Pictures are in `captures_review/rook10/` (that folder is not in git).

## The cause (three things, none of them a recent break)

1. **Rook's body piece was the wrong shape from the start.** In the fight a hero is put together from separate
   pieces Luna painted (helmet, body, arms, legs). Her separate body piece for Rook was painted from higher up than
   her approved whole picture of him: a collar ring on top, a small squat pack, two small thrusters tucked under it.
   On her whole picture the backpack is a tall block with two big thrusters that fills the space between helmet and
   legs. With the squat piece, at 60 pixels tall he read as a helmet sitting on arms and legs. It has been like this
   since Rook was first built this way on 17 Nov (nothing regressed).
2. **His flame picture was a sliver.** Luna's flame piece for Rook is 10 x 34 pixels in the game; on screen that is
   about 1.5 pixels wide and 3 long: invisible. Nyx (12 x 23) and Sparks (14 x 32) had the same problem. The twelve
   later heroes' flames are 30 to 97 wide and they show.
3. **Layer order.** On her whole picture the pack lies over the lower rim of the helmet. The game drew the helmet
   over the body, which hid the top of what little pack there was.

It is NOT a squash applied to every hero (there is none), and the other heroes' bodies are fine (checked all 18).

Also noticed: the "short rifle". Rook's weapon in the game is his pistol (his class is sidearm); the long rifle on
Luna's whole picture is not the weapon he carries. Left as it is; see the questions.

## What changed

- **Rook's body** is now cut out of Luna's own whole picture: the backpack, both thrusters with their fins, and the
  hips. On her picture all of that lies in front of the arms and legs, so it comes out as one clean piece. Nothing
  is repainted. New tool: `tools/cut_fight_whole.gd` (it also saves a check picture with the cut lines drawn in).
- **The pack is drawn over the helmet's lower rim**, as on her picture (his Neon looks keep their hood on top).
- **Flames for Rook, Sparks and Nyx** are cut from the flames Luna painted on their whole pictures (Rook cyan,
  Sparks green, Nyx red), enlarged to the size the other heroes' flames have, with soft edges. Rook's two flames
  start at the two nozzles as painted. They still flicker, grow when he flies forward or uses his ability, and
  shorten when he backs up, as before.
- **Every hero with jets** gets a small pool of light in his flame's own colour at each nozzle, brighter the harder
  the jet burns. Without it a thin jet was lost against the hero's lit outline at phone size. It is capped so the
  big flames (Tundra, Blaze) do not turn into a white blob.
- The old cutter (`tools/cut_frost_fight.gd`) no longer makes these pieces, so a re-cut cannot put the small ones back.
- New check tools: `tools/dev/fight_sheet.gd` (the contact sheet below) and `tools/dev/rig_trace.gd` (the proof).
- `whats_new_history.gd`: the dev485 entry was missing on main and made the quick check fail; regenerated with the
  project's own tool (one line added, nothing else).

## Before and after (look at these)

Each sheet row = one hero: the game figure big, Luna's whole picture, then the real fight figure at real size in
eight moves (still, right, left, forward, back, firing, hit, ability) and three of them enlarged.

| Picture | What it shows |
| --- | --- |
| `before_0.png` / `after_0.png` | Rook, Sparks, Nyx: before and after |
| `after_0_light.png` | the same three on a pale sky |
| `fit_after_zoom.png` | the new Rook large (compare with the lead's `fit.png` in the main folder) |
| `moves_rook.png` | Rook in eight moves, from the moves tool (`fight_capture.gd`) |
| `fight_rook_1..3.png`, `fight_rook_N_hero.png` | a real stage 3 fight on AUTO, and the hero enlarged |
| `before_1..5.png` / `after_1..5.png` | the other fifteen heroes |
| `look_rook_neon.png`, `look_rook_arcade.png`, `look_rook_toxic.png` | Rook's three Neon looks |
| `look_neon_jets.png` | the other Neon looks that have jets |
| `cut_rook.png`, `cut_sparks.png`, `cut_nyx.png` | where the cuts were made on Luna's pictures |
| `trace_before.txt`, `trace_after.txt` | the proof (below) |

## All 18 heroes and Rook's looks: torso, pack, flame

| Hero | Torso | Pack | Flame at phone size |
| --- | --- | --- | --- |
| Rook | fixed (was missing) | fixed (was hidden) | fixed (was invisible) |
| Sparks | fine | none (one thruster under the body) | fixed (was a speck) |
| Nyx | fine | under her cape, as painted | fixed (was invisible) |
| Frost, Tundra, Blaze, Cinder, Tusk, Prism, Arc, Solstice, Berg | fine | fine | fine, a little clearer with the nozzle light |
| Gizmo (Patch), Inkwell | fine | fine | small before, reads now |
| Mirage | fine | none (small boot jets, as painted) | small, reads now; it is small on her picture too |
| Hollow, Ember, Orbit | fine | none | no jets by design (he drifts, they fly on wings) |

Rook's looks: Veteran, Ceremonial and the tier-3 look have no fight pieces of their own, so they fly in his normal
pieces and are fixed with him. Neon Runner, Arcade and Toxic have their own pieces (cut on 3 Dec) and already showed
a torso and pack; they borrow his normal flame, so their jets now show too (in cyan).

## Proof that the fight plays the same

- `tools/dev/rig_trace.gd` flies every hero and every look (31 in all) through the same fixed script of moves,
  shots, hits and abilities, 900 steps each, and adds up the point his bolts start from at every step. Run with the
  original pieces and code, then with the new: the two files are the same, letter for letter.
- The hit box, speed and damage live in the fight code (`battle.gd`), which was not touched; it only asks the figure
  for the fire point.
- Rook's size, neck, arm, hand, legs and helmet numbers are unchanged, and the quick check now holds them.
- Quick check: SMOKE OK, with eight new "rook10:" checks at the end.

Why a trace and not a recorded fight: fights use dice (bug paths, drops), so two real fights never match.

## NOT checked

- Not seen on a phone. Everything was looked at on the PC at the phone's size (480 wide).
- The long check (every way into a fight, 78 runs) was not run: no fight code changed.
- The Home background fight and the Expedition map were not captured. Home uses the same figure, so it changes with
  it; the Expedition map draws its own jets and is unchanged.
- Motion was judged from still frames, not a video.
- Bright skies: only one pale test background (`after_0_light.png`), not every planet.

## Questions for Rudy

1. Rook's flames at rest: are they the right size now, or would you like them longer or shorter?
2. The nozzle light is on every hero with jets. Keep it for all, or only for the three that were fixed?
3. Rook carries his pistol in the fight; Luna's whole picture shows a long rifle. Is the pistol right?
4. Rook's Neon looks now burn cyan (his normal flame). Fine, or should each look get a flame in its own colours?

## Asks for Luna (none is blocking)

1. **A bigger painted flame for Rook, Sparks and Nyx.** What is in now is her own small flame from the whole
   picture, enlarged about twice, so it is a little soft seen large. Ask: one flame each on plain black, pointing
   straight down, about 120 wide and 300 long, same colours as on the whole picture (cyan, green, red).
2. **Rook's legs.** His separate leg pieces end in a round cap that shows as a small dark oval under the hips. A
   pair of legs with the upper thigh painted in (as on the whole picture) would close it. Small; only visible large.
3. Optional, if Rudy wants it: flames in the Neon colours for Rook's three Neon looks.

## Review (independent, 10 Dec; branch review-rook10; full write-up in REVIEW-rv_rook10.md)

**Verdict: good to merge.** Nothing in the fix was changed by the review.

- **The cause is confirmed** with the reviewer's own before and after pictures (main's old files put back, then the
  new ones): the old body piece showed a collar ring and a tucked-in pack, the three flame pictures were slivers,
  the helmet was drawn over the pack. Not a recent break. One correction: the old and new body pieces are almost the
  same size (141 x 106 and 143 x 108); "squat" describes what is painted in them, not their measurements.
- **Would Rudy see a torso, a jetpack and fire?** On the PC at phone size, yes: `captures_review/rv_rook10/
  fight_zoom_before_after.png` shows the same moment of a real fight with the old and the new look side by side.
- **The fight plays the same, proved on real fights.** The report said real fights cannot be compared because of the
  dice; they can, with fixed dice. New tool `tools/dev/rv_fight_trace.gd` plays a real fight for 2,400 steps and
  prints positions, fire point, kills, damage, shots and hits. Old look against new look: Rook stage 12, Nyx stage
  25, Sparks stage 33 and Tundra stage 8 are the same, letter for letter. The builder's fire-point trace also
  repeats the same before and after.
- **Quick check:** SMOKE OK, 0 failures (four "rv_rook10:" checks added). **Long check**, alone in its own save
  folder: MODES OK: 78 of 78 cases passed.
- **All 18 heroes and Rook's three Neon looks looked at.** Weakest fire, not broken and the same as before: Frost
  (pale on a white suit), Mirage (small, as painted), Blaze and Arc (painted orange, comes out near white).
- **Small:** the builder's check "the body piece is the tall pack" would also pass with the old piece (same size);
  the pictures carry that proof.
- **Still not checked:** a phone, motion as video, every planet's sky, the Home background fight. The Recruit and
  Gifts spacing from the same message is a separate step.
