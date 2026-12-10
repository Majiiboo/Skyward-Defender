# REVIEW rv_rook10: second look at the Rook fix (10 Dec)

An independent check of the builder's work in REVIEW-rook10.md (Rook's torso, jetpack and jet fire in the fight).
Branch `review-rook10` = main + the builder's branch + this review. Not merged, not pushed, no APK.
My pictures are in `captures_review/rv_rook10/` (not in git).

## Verdict: good to merge

Would Rudy, looking at his phone, now see a torso, a jetpack and fire? On the PC at the phone's size: yes.
Rook now shows a helmet, a backpack with its lit cyan panel between the arms, two thrusters, and two cyan flames
that grow when he flies forward. Before, the same frame showed a helmet on arms and legs and no fire at all.
Nobody has seen it on a phone yet; that is the one thing left.

I changed nothing in the builder's fix. I added one proof tool, four checks, and this write-up.

## The cause, checked with my own evidence

I put main's old files back, took pictures, then put the new ones back and took the same pictures.

- **The body piece.** Old: a collar ring with a small pack and thrusters tucked in (see `before_rook.png`, top row,
  left). New: the pack, thrusters and hips cut from Luna's own whole picture. The two pieces are almost the same
  SIZE (141 x 106 and 143 x 108); what differs is what is painted in them. So the builder's word "squat" is about
  the painting, not the measurements.
- **The flame.** Old flame pictures for Rook, Nyx and Sparks were 10 to 14 pixels wide. In the old pictures those
  three show no fire at real size; the other heroes with jets do. Confirmed.
- **Layer order.** The helmet used to be drawn over the pack. Confirmed in the code and the pictures.
- **Not a recent break.** Rook's body and flame pieces were last changed when he was first built from back-view
  pieces in November. Confirmed in the history.
- **Not a squash on every hero.** Confirmed: the other heroes' bodies read fine before and after.

## Proof that the fight plays the same

The builder wrote that a real fight cannot be compared because fights use dice. That is not right: the dice can be
fixed (the speed-measuring tool already does it). So I added `tools/dev/rv_fight_trace.gd`: a REAL fight on fixed
dice, 2,400 steps on AUTO, adding up every step where the hero is, where his bolts start, where the bugs are, and
printing kills, score, damage, shots and hits. Run twice on the same files it gives the same lines, so it is a
fair ruler. Then old look against new look:

| Fight | Old look vs new look |
| --- | --- |
| Rook, stage 12 | the same, letter for letter (89 kills, 159 shots, 419 damage both times) |
| Nyx, stage 25 | the same, letter for letter |
| Sparks, stage 33 | the same, letter for letter |
| Tundra, stage 8 (a hero who only got the nozzle light) | the same, letter for letter |

Also: the builder's own fire-point trace (all 18 heroes and 13 looks) is the same before and after when I run it;
the fight code file was not touched at all; and the fight only ever asks the figure for the fire point.

Files: `ft_before_*.txt`, `ft_after_*.txt`, `rig_before.txt`, `rig_after.txt`.

## Quick check and long check

- Quick check: SMOKE OK, 0 failures, with the builder's eight checks and four new ones ("rv_rook10:").
- Long check (every way into a fight, played to its end), run alone in its own save folder:
  MODES OK: 78 of 78 cases passed.

## Pictures (I looked at every one)

| Picture | What it shows |
| --- | --- |
| `fight_zoom_before_after.png` | THE ONE TO LOOK AT. The same moment of a real fight four times: stage 1 old, stage 1 new, stage 14 old, stage 14 new, enlarged four times |
| `fight_rook_s1.png`, `fight_rook_s14.png`, `fight_rook_s27.png` | the whole fight screen with the new Rook on three planets (and `..._before.png` of each) |
| `before_rook.png` / `after_rook.png` | Rook, Sparks, Nyx: big figure, Luna's whole picture, eight moves at real size, three enlarged |
| `after_rook_light.png` | the same three on a pale sky |
| `after_frost.png`, `after_orbit.png`, `after_inkwell.png`, `after_cinder.png`, `after_arc.png` | the other fifteen heroes |
| `before_others.png` | Tundra, Blaze, Patch, Inkwell, Mirage before, to compare the nozzle light |
| `look_rook_neon.png`, `look_rook_neon_arcade.png`, `look_rook_neon_toxic.png` | Rook's three Neon looks: hood still on top, cyan fire |

## All 18 heroes: what I saw

- Torso and pack: only Rook was wrong. Fixed.
- Fire: Rook, Sparks and Nyx had none at real size; all three show it now, in their own colours.
- Hollow, Ember and Orbit have no jets (as designed).
- Weakest of the rest, none of them broken:
  - **Frost**: his fire is pale blue-white on a white suit, so it is the hardest to see at rest. Clear when he flies
    forward. It was the same before.
  - **Mirage**: small boot jets, as painted.
  - **Blaze and Arc**: Luna painted orange fire; in the game it comes out nearly white with a little orange. It was
    the same before; the new nozzle light makes it slightly paler still.

## Small things I noticed (none blocks the merge)

- One of the builder's checks ("the body piece is the tall pack") would also pass with the old piece, because the
  two are the same size. The pictures prove the change; the check does not. My added checks hold the other facts
  (the pack ends above his soles, the Neon hood stays on top, the proof tools exist).
- Rook's helmet is still about half his height. That is Luna's design on her whole picture, not a fault.

## NOT checked

- A phone. Everything was judged on the PC at 480 wide.
- Motion as a video; I judged still frames of each move.
- Every planet's sky; I saw three planets and one pale test sky.
- The Home background fight was not captured (it draws the same figure through the same code).
- The first half of Rudy's message (Recruit and Gifts far apart on Home) is a different step; nothing here touches it.

## Questions for Rudy

1. On your phone: do you now see Rook's pack and fire at a glance? If the fire is still too small, it can be made
   longer without new art.
2. The soft light at the nozzles is now on every hero with jets. Keep it on all?
3. Rook's Neon looks burn cyan. Fine, or a flame in each look's colour (needs Luna)?
4. Rook holds his pistol in the fight; Luna's whole picture shows a long rifle. Is the pistol right?

## Asks for Luna (none blocking)

1. A larger painted flame each for Rook (cyan), Sparks (green) and Nyx (red): on plain black, pointing straight
   down, about 120 wide and 300 long. What is in now is her small flame from the whole picture, enlarged.
2. Frost: a flame with a stronger blue core, so it shows against his white suit.
3. Blaze and Arc: their flame pieces with a deeper orange, so the fire does not wash out to white in the game.
4. Optional: Neon-coloured flames for Rook's three Neon looks, if Rudy wants them.
