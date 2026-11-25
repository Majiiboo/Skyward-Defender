# Luna brief: THE FORGE (a merge machine, its light, a ball of energy, a burst of sparks: 4 pictures)

Hi Luna! This brief has everything you need; no earlier brief or message is required.

## What this is for

The game has a new page called the **Forge**. The player puts parts into a machine (three small
parts become one better part), presses a gold button, and the machine does its work in a big box
at the top of the screen: the parts fly into it, it spins up, there is a white flash, and the new
part rises out of it.

In this folder:

- `PAGE_now_1.png` and `PAGE_now_2.png`: the page today. The big box at the top is the forge.
  Picture 1 shows it waiting with parts in it. Picture 2 shows the moment the new part comes out.
- `OLD_merge_chamber.png` and the five other `OLD_merge_*.png`: the pictures you painted for the
  old merge animation. The game still uses them: the round ring in the middle of the box is your
  `merge_chamber`, the light is your swirl, ring, flash, shock and rays.
- `GUIDE_layout.png`: a drawing of where things must sit in the new machine picture.

Your old ring is lovely, but it is alone in a big dark box. The round slots beside it, the thin
lines and the glow are only drawn by the game's code. **We would like a real machine that fills
the box**, so the forge looks like the best thing in the game.

## The four pictures

| # | File | Size | What is in it | Background |
|---|---|---|---|---|
| 1 | `forge_machine.webp` | 1536 x 1024 | The whole forge machine, seen straight from the front. A solid object. | plain BLACK |
| 2 | `forge_machine_light.webp` | 1536 x 1024 | ONLY the lights of that same machine, in white. Everything else black. Same size, same place. | plain BLACK |
| 3 | `forge_core_sheet.webp` | 2048 x 256 | 8 squares in one row (256 x 256 each): a ball of live energy, white. | plain BLACK |
| 4 | `forge_sparks_sheet.webp` | 1536 x 256 | 6 squares in one row (256 x 256 each): a burst of sparks, from small to wide, white. | plain BLACK |

All four go to Rudy as `.webp` with exactly these names. (In the game's folders they are filed
under `art_src/forge/`.)

Please send **picture 1 first, alone**. When Rudy says "yes, that is the machine", make the other
three. That way nothing has to be painted twice.

---

## Picture 1: `forge_machine.webp` (1536 x 1024)

**Think of it as:** a wide workshop machine bolted to a wall, seen straight from the front, like
a big instrument panel with a round furnace door in the middle. Wide, not tall.

**The look:** the same 3D-rendered look as your `OLD_merge_chamber.png`: dark graphite metal,
bevelled edges, small bolts, panel lines, thin cyan light lines, a thin cool rim light. Real
metal, no brush strokes. Lit from above. Our own design; never another game's.

**What must be on it** (the numbers are pixels in the 1536 x 1024 picture; `GUIDE_layout.png`
shows the same thing as a drawing):

| Part | Where (pixels) | Where (percent) | What it is |
|---|---|---|---|
| THE MOUTH | a round opening 410 px across, its centre at x 768, y 410 | centre 50% across, 40% down; 40% of the picture's height wide | The open chamber in the middle. Inside it is DARK and EMPTY, like looking into a deep barrel, pure black in the very middle. The game puts its light and the parts in here. |
| THE RING | round the mouth, about 620 px across | about 60% of the picture's height | The heavy round frame of the mouth. This can be your old ring: thick metal, cyan lines, the three small prongs pointing in at 12, 4 and 8 o'clock. |
| SOCKET 1 | an empty round hole 190 px across, centre at x 210, y 256 | 13.7% across, 25% down | A round cup where the game places a part. Empty and dark inside, with a metal rim round it. |
| SOCKET 2 | the same, centre at x 1326, y 256 | 86.3% across, 25% down | |
| SOCKET 3 | the same, centre at x 210, y 566 | 13.7% across, 55.3% down | |
| SOCKET 4 | the same, centre at x 1326, y 566 | 86.3% across, 55.3% down | |
| FOUR PIPES | one from each socket to the ring | | A thick pipe or cable with a thin light line along it. The parts "travel" along it into the mouth. |
| THE BLANK SCREEN | a wide flat screen from x 40, y 784 to x 1496, y 984 | the bottom strip: 76.5% to 96% down, almost the full width | Dark glass, switched off, with NOTHING on it. The game writes its words here ("9 Alloy -> 3 Cells"). A thin metal frame round it is fine. |
| THE BODY | everything between | | Metal plates, vents, bolts, small dials, cables: whatever makes it look like one strong machine. It may reach close to the picture's edges, but leave about 20 px of black all round. |

**The four sockets are the most important measurement.** The game drops the player's parts
exactly on those four points. If a socket is 30 px off, the part sits beside its cup. The left
two must be a mirror of the right two.

**Keep the top right corner plain** (the box from x 1306, y 14 to x 1518, y 126): a small word
of the game sits there.

---

## Picture 2: `forge_machine_light.webp` (1536 x 1024)

The game makes the machine "breathe": its lights slowly pulse, and they blaze when it works. To
do that it needs the lights as their own picture.

**How to make it:** start from your finished picture 1. Keep everything that GLOWS (the thin
light lines, the lit rim of the mouth, the lit rims of the sockets, the lines along the pipes,
small indicator lamps). Paint everything else **pure black**. Do not move or resize anything:
when the game lays picture 2 over picture 1, every light must sit exactly on its place.

- Paint the light **white or very pale silver-blue**, not cyan. The game colours it (teal when
  it makes a Plasma Cell, gold for a Void Core, and so on). White can become any colour; cyan
  cannot.
- Let each light have a soft glow round it that fades to black.
- Nothing in the mouth, nothing on the blank screen.

---

## Picture 3: `forge_core_sheet.webp` (2048 x 256: 8 squares in a row)

The energy that lives in the mouth of the machine. The game shows the 8 squares one after
another, very fast, round and round, so the energy flickers like something alive. It also turns
and grows the picture itself, so you do not have to draw it turning.

| Square | What is in it |
|---|---|
| 1 to 8 | The SAME ball of crackling energy, the same size, in the same place: a bright white core, a soft glow round it, and 4 to 6 short arcs of lightning curling round it. **Only the arcs change:** in every square they are in different places. |

- Each square is 256 x 256. The ball sits exactly in the middle of its square and is about
  180 px across, so nothing touches the square's edge.
- White and very pale silver-blue on pure black. No colour.
- Square 8 must not look very different from square 1, because after 8 the game shows 1 again.

## Picture 4: `forge_sparks_sheet.webp` (1536 x 256: 6 squares in a row)

A small burst of sparks. The game plays the 6 squares once, quickly, every time a part drops
into the mouth, and a big one at the flash.

| Square | What is in it |
|---|---|
| 1 | A tiny, very bright star point in the middle. |
| 2 | The point is bigger, and 8 to 10 short sparks have just left it. |
| 3 | The sparks are a third of the way out, each a short bright streak pointing away from the middle. The middle is still bright. |
| 4 | The sparks are two thirds of the way out. The middle is fading. |
| 5 | The sparks are near the edge of the square (but not touching it), thinner, and a few tiny dots trail behind them. The middle is gone. |
| 6 | Only a few faint dots are left, far out. Almost black. |

- Each square is 256 x 256, the burst is centred in its square, nothing touches the edge.
- White on pure black. No colour.

---

## If you have time: one small fix (not needed for the four above)

In `OLD_merge_rays.png` the rays are cut off in a straight line on all four sides, as if by the
edge of the paper. If you can, please make it again as `forge_rays.webp` (1024 x 1024):
12 soft white rays from the centre, each fading to nothing well BEFORE the edge of the picture,
so it is round like a sun and no straight cut shows. White on pure black.

## Mistakes to avoid

- **The machine seen from an angle.** It must be straight from the front, flat on, like a
  drawing on a wall. No perspective, no floor, no shadow on the ground.
- **Sockets or mouth in other places** than the guide. Please check them with the numbers before
  you send it.
- **Something inside the mouth or the sockets** (a part, a flame, a glow). They must be empty
  and dark: the game fills them.
- **Words, numbers or symbols on the blank screen** or anywhere on the machine. The game writes
  its own.
- **Coloured light in pictures 2, 3 and 4.** It must be white so the game can colour it.
- **Picture 2 made from a new render.** It must be picture 1 with the metal painted black, or
  the lights will not line up.
- **Squares of different sizes in the sheets**, or a ball / burst that is not in the middle of
  its square. The game cuts the sheet into equal squares.
- **Light cut off at an edge.** Every glow fades to black before the edge of its picture or its
  square.
- A background that is dark grey or dark blue. It must be pure black.

## One check before you send picture 1

Open `GUIDE_layout.png` next to your picture. Are the mouth and the four sockets in the same
places, the same sizes, empty and dark? Is the bottom strip a blank screen? Is the machine flat
on from the front, and is the background pure black? Then it is right.

If one comes out in an interesting different way, send it too with `_alt` on the end of the name.

Thank you, Luna!
