# Luna brief: the SENTINEL WORLD enemy family (planet 6), in parts

Hi Luna! This brief has everything you need; no earlier brief or message is required.

## What this is for
The game is six planets of ten stages. Planet 1 has your Hive bugs, planet 2 your Scrap Belt
machines, planet 3 your Magma creatures. Planet 6 is the LAST planet: the Sentinel World, a dead
machine planet wrapped in glowing grids. A cold machine mind lives there. It has watched the
whole war, and now it sends its own guards. This brief is for those guards. Families STACK: the
earlier families never leave, the Sentinel machines join them in small numbers on planet 6 and
grow, so all the families must look right side by side and be told apart at a glance.

The game moves every enemy as PIECES (a body plus its moving parts), exactly as your earlier
families move today, and breaks a killed enemy into its own chunks. That is why each machine
below is asked for whole AND in pieces.

THE ONE IDEA: these are the OPPOSITE of your Scrap Belt machines. Those are junk: rusty, dented,
bolted together from wrecks, no two alike. These are brand new: clean, smooth, exact, every one
identical, as if each left the factory a minute ago. White armour, black joints, one red eye.

## Match your earlier families (open these first)
Five pictures come with this brief. All five are your own work.
- `STYLE_magma_boss_whole.webp` and `STYLE_magma_boss_arm_piece.webp`: your Caldera Queen,
  whole, and the arm on the left of that picture as a piece. Use them for the CAMERA and the
  FINISH only (seen from above, front down, lit from above, on black), not for the shapes or
  the colours. Put the two side by side: the arm picture is the whole picture with everything
  except the arm taken away. The arm was not moved to the middle and was not made bigger.
  Please make every piece in this brief that way.
- `NOT_LIKE_scrap_mite.webp` and `NOT_LIKE_scrap_queen.webp`: your Scrap Mite and Salvage Queen.
  They are right for the Scrap Belt. Here they show what this family must NOT look like: rust,
  dents, rivets, patched plates, warning stripes, propellers, cracked glass, cyan lamps. They
  are for your eyes only: please do not give them to your image tool as a style to copy.
- `WORLD_sentinel.webp`: your painting of the Sentinel World. The machines fly in front of it:
  near-black, with teal grid lights. That is why they are WHITE with a RED eye: nothing stands
  out better against it. The teal belongs to the world, never to the machines.

Same rules as your earlier families:
- Glossy rendered 3D, seen from directly ABOVE, the front of the machine pointing DOWN the
  picture: its front at the BOTTOM edge, its back at the TOP edge.
- Plain black background, one piece per picture, nothing cut off. A WHOLE picture: the machine
  centred, filling about 70-80% of the picture. A PIECE picture: the piece at the SAME size it
  has on the whole machine and, if you can, in the SAME place. A small piece then looks small
  in its picture. That is correct: do not enlarge it to fill the picture.
- Under a piece that has been taken off, paint what was hidden (the back under the plates, the
  seat under the power cell). Paint the hidden end of a moving piece complete (the inner end of
  a wing, the shoulder of an arm): that end tucks under the body.
- Light from above. Shade the white: pure white only as small highlights where the light hits,
  pale grey on the slopes and sides, thin dark lines between panels. No blue or cyan rim light
  this time: keep the edge light plain white.
- THE FAMILY'S COLOURS, only three:
  - WHITE armour, smooth and glossy like new porcelain or a new white car: `#EEF1F5`, shaded
    with pale grey `#BCC3CC`.
  - MATT BLACK joints, sockets and inner frame: dark charcoal `#2A2D33`. Never pure black, and
    always with a thin pale edge of light. (The game cuts the black background away. A pure
    black part at the edge of a machine would be cut away with it.)
  - ONE colour of light: hard RED `#FF2A3C`, with pale pink-white `#FFE1E5` only in the very
    middle of a light. The red of a laser pointer or a stop light. If in doubt lean toward
    pink, never toward orange.

  (The Hive bugs are green and amber. The Scrap machines are rust and steel with cyan lamps.
  The Magma creatures are black rock with red-orange lava. Two more new families are pale
  violet crystal, and navy storm beings with yellow lightning. The player's own heroes and
  base shine cyan and blue. So: no green, amber, orange, yellow, cyan, teal, blue or violet
  anywhere, no rust, no bare steel, and keep most of each body WHITE so it never reads as a
  Magma creature.)
- THE EYE, the family's signature: every machine has exactly ONE. A round red lens set in a
  matt black ring, like the lens of a camera. Hard red, one small pale hot spot in its middle,
  a thin tight glow around it. The same eye on all seven machines, only bigger or smaller, and
  always the brightest thing on the machine. It is how the player knows "enemy" at a glance.
  Never two eyes, never a face or a mouth. (Only the Lancet differs: its eye is its red tip.)
- CLEAN AND EXACT: big smooth surfaces, a few razor-thin panel lines, perfect circles and
  straight lines. Every machine is perfectly symmetrical: its right half is the mirror of its
  left half. On the phone a Probe is smaller than a fingernail, so: few details, big shapes.
  Words that fit: brand new, factory fresh, smooth, seamless, minimal, exact, cold.
- Our own designs; never another game's.

Your Magma family went straight into the game. Two small slips from that set, easy to skip this
time: the Crust Back arrived front UP (we had to turn it over), and the Smelter's body and claws
arrived at a different size from its whole picture (so the game could not use them).

Files go in `art_src/sentinel/`, as `.webp`, with exactly the names below (small letters,
underscores). Whole pictures 512 x 512 (the two big machines 1024 x 1024), pieces 512.
In a file name `_l` means the LEFT side of the picture and `_r` the RIGHT side of the picture.

## 1. The five machines (each takes a role the game already knows)
| id | Name | Role in the fight | Look | Pictures (one each) |
|---|---|---|---|---|
| `probe` | Probe | fast, weak, comes in swarms | a small smooth white pod with ONE red eye near its front and two thin swept-back wings | `probe_whole`, `probe_body` (no wings), `probe_wing` (ONE wing alone, the one on the LEFT of the picture; the game mirrors it and moves two) |
| `bulwark` | Bulwark | slow, tough, bursts into small machines when it dies | a wide flat six-sided slab; on its back two thick white armour plates with a bar of red light between them | `bulwark_whole`, `bulwark_body` (no plates, the red bar fully showing), `bulwark_plate_l`, `bulwark_plate_r` (each plate alone) |
| `gunner` | Gunner | hangs back and shoots at the pilot | a floating gun: a compact white body, ONE long barrel pointing DOWN the picture, and a round power cell on its back that lights up before it fires | `gunner_whole`, `gunner_body` (no power cell), `gunner_cell_full` (the cell alone, lit bright red), `gunner_cell_empty` (the same cell alone, dark) |
| `lancet` | Lancet | locks on and dives at the base | a long thin white needle with a glowing red tip and two small tail fins | `lancet_whole`, `lancet_body` (no flame), `lancet_flame` (its thruster flame alone, pointing UP the picture) |
| `nanite` | Nanite | the small machine a Bulwark bursts into | a tiny white disc like a button, ONE red eye in the middle, three short stubby prongs; about a third of the Probe's size | `nanite_whole` only |

How to paint each one (always seen from above, its front at the bottom of the picture):

The Probe (`probe`)
- BODY: a small smooth white pod, like a river pebble. A little longer than it is wide. Its
  narrow end is the front.
- EYE: on top, near the front. About a quarter as wide as the body.
- WINGS: two thin flat blades, one on each side, swept back, so their tips point toward the
  top corners of the picture. White, with a pale grey edge. Each is joined to the body by a
  small matt black joint. From tip to tip they are about twice as wide as the body.
- WHAT MOVES: the wings. The game holds each wing at that joint and flicks it.
- `probe_body` is the pod with its eye and its two small joints. `probe_wing` is one whole
  wing, its inner end painted complete.

The Bulwark (`bulwark`)
- BODY: wide, flat and heavy. A six-sided white slab (a stretched hexagon), clearly wider than
  it is long, with clean slanted edges. Like a thick shield lying flat.
- PLATES: on its back two thick plates of white armour, a left one and a right one, mirror
  images. Together they cover almost the whole back. They meet in the middle along ONE
  straight line that runs from the back to the front.
- RED: in that line, a thin straight bar of hard red light. And its eye, small, on a short
  blunt white nose at the front.
- WHAT MOVES: the two plates. The game slides them a little apart and back together, slowly,
  like breathing. The red bar looks wider when they part.
- `bulwark_body` is the machine with both plates taken off: inside its white rim a matt
  charcoal back with a few neat straight ribs, and the whole red bar down its middle.

The Gunner (`gunner`)
- BODY: a compact white block. No wings, no propellers: it simply floats.
- BARREL: ONE long straight gun barrel comes out of the front of the body and points at the
  bottom edge of the picture. It lies flat, so we see its whole length. About as long as the
  body. White, with two thin matt black bands around it.
- SIDE PLATES: two short flat white plates, one on each side of the body.
- POWER CELL: on its back (toward the top of the picture) a round power cell: a white ring
  with a round glass window. About a third as wide as the body.
- From above the whole machine is shaped a little like a dagger pointing down: round cell at
  the top, side plates, long barrel.
- RED: its eye, in the middle of the body. And the window of the power cell.
- WHAT MOVES: the power cell. It is dark most of the time and lights up just before the
  Gunner fires. That is the player's warning. So `gunner_cell_full` has its window blazing
  hard red with a pale pink-white middle, and `gunner_cell_empty` is the SAME cell, same
  size, same place, with its window dark: almost black, only a faint deep-red glint
  (`#5C0A14`).
- `gunner_whole` shows the cell lit. `gunner_body` shows a round matt black seat where the
  cell sat. No picture is needed for its shot: the game draws that.

The Lancet (`lancet`)
- BODY: a long thin white needle pointing at the bottom edge of the picture. About four times
  as long as it is wide. Smooth, almost no lines.
- RED: its tip is a point of red glass that glows. That tip is its eye. Behind the tip, one
  thin matt black band.
- TAIL: near the top two small thin white fins, swept back, mirror images. At the very end a
  small nozzle, where the flame comes out.
- FLAME: a thin straight jet, pointing UP the picture. Pale pink-white in the middle, hard red
  at the edges, fading to nothing at the top. Straight and clean like the flame of a
  blowtorch, never a ragged orange fire.
- WHAT MOVES: the flame. The game makes it flicker and stretch.
- `lancet_whole` has the flame. `lancet_flame` is the flame alone: its wide bright end at the
  BOTTOM of the picture, its thin end at the TOP.

The Nanite (`nanite`)
- A small smooth white disc, like a shirt button. Its eye is in the middle and is big: half as
  wide as the disc. Three short stubby pale grey prongs stick out of its rim, evenly spaced.
- It tumbles as it falls (the game spins the picture), so keep it round and even: it must look
  right from every side.
- In the game it is tiny, so: very simple, very bold. Paint it filling the picture like the
  others.

Plus, for probe, bulwark, gunner and lancet: `<id>_chunks.webp` (1536 x 512): SIX broken pieces
of that machine in ONE row, side by side, evenly spaced, with clear black between them, none
touching and none above another (a curved shard of white armour, a piece of wing or plate or
barrel, the red eye lens still glowing, a piece of the black frame, a small white ring, a tiny
red spark of light). Clean breaks, like a broken china plate: no rust, no scorch marks, no
smoke. The game throws them when it dies.

## 2. The mini-boss: the Overseer (1024 x 1024 for the whole; pieces 512 x 512)
A command machine the size of three Bulwarks: a great white disc with one eye, two slim tool
arms, and a launch bay in its nose that opens to let Nanites out.
- BODY: a wide thick DISC of white armour, perfectly round, like a round shield lying flat,
  with a clean slanted rim and two thin ring-shaped panel lines.
- EYE: in the middle, on a raised round hub. About a fifth as wide as the disc.
- NOSE AND BAY: at the front (the bottom of the picture) a short square white nose block
  sticks out past the rim. On top of the nose is the launch bay, closed by two flat white
  doors that meet in one straight line.
- BACK: three small matt black engine slots in the rim.
- ARMS: two slim tool arms hang down the picture, one on each side of the nose. Each is two
  straight white tubes joined by a matt black ball at the elbow, and ends in a small gripper
  with three thin straight fingers.
- WHAT MOVES: the arms swing a little. The bay opens: the game fades the open picture in over
  the closed doors.

Pictures: `overseer_whole`, `overseer_body` (no arms, bay CLOSED), `overseer_arm_l`,
`overseer_arm_r` (each arm alone with its gripper, the shoulder end at the top),
`overseer_bay_open` (ONLY the bay section: the two doors slid apart into the nose, the bay dark
inside and lit hard red, two neat rows of tiny Nanites waiting in it; at the same size and
place as the closed bay on the body), `overseer_chunks` (1536 x 512, six pieces).

The piece pictures are half as big as the whole picture: the same layout made smaller, with
only the one piece showing, exactly as in `STYLE_magma_boss_arm_piece.webp`. If it is easier
for you to keep a piece at 1024 x 1024 like the whole picture, that is fine too. What matters:
a piece is never enlarged, and never painted at a size of its own.

## 3. The boss: the Sentinel (1024 x 1024 for the whole; pieces 512, the open core 1024 x 1024)
The machine mind itself, and the last boss of the whole game. (Its file names start with
`prime`: it is the prime machine, the first one, the one that built all the others.) It is
made of five parts. From the middle out:
1. THE EYE. One huge round red eye in the exact middle, a quarter as wide as the hull (the
   base plate, part 4). The same lens in a black ring as on every other machine, only giant.
2. THE DOME. Around the eye, a low dome of white armour made of SIX identical petals. From
   above: a circle cut into six equal slices that close tight around the eye, like a closed
   flower. The dome is a little more than half as wide as the hull.
3. THE RING. Around the dome, a flat ring of EIGHT identical white armour segments with a thin
   dark gap between each two. From above it is a perfect circle. It floats just above the hull
   and turns slowly, like a wheel.
4. THE HULL. Under all of that, a thick six-sided base plate (a hexagon) of pale grey armour,
   a little wider than the ring, so its six corners show outside the ring. Its back edge (top)
   is flat and carries two square white engine blocks. Its front edge (bottom) is flat and
   carries a short wedge-shaped nose. Its left corner and its right corner are the shoulders.
5. THE ARMS. Two heavy arms, one from each shoulder, hanging down the picture. Each is a thick
   white upper block, a matt black elbow, and then a long flat slab of white armour like a
   shield, with one thin straight line of red light down its middle.

WHAT MOVES: the ring turns, the arms swing, and the dome opens. When it opens, the six petals
pull back from the eye toward the ring, like a flower opening, and the bare CORE shows in the
middle: a ball of hard red light, clearly bigger than the eye (about one and a half times as
wide), pale pink-white at its centre, held in a matt black holder. Probes fly out of it, and it
is the moment the player can hurt it most. So the open picture must be clearly brighter and
redder than the closed one.

Pictures: `prime_whole` (everything, the dome CLOSED), `prime_body` (no arms and no ring: the
hull, the closed dome and the eye; where the ring was, a plain smooth matt charcoal track),
`prime_ring` (the ring alone: a perfect circle of eight identical segments, its middle EMPTY,
plain black like the background; the game turns this picture like a wheel, so it must be seen
from exactly above and be perfectly round), `prime_arm_l`, `prime_arm_r` (each arm alone with
its shield, the shoulder end at the top), `prime_core_open` (ONLY the dome section, open, the
red core showing, with no ring, no hull and no arms; at the same size and place as the closed
dome on the body; the open petals stay inside the ring), `prime_chunks` (1536 x 512, six
pieces). As for the Overseer, the 512 piece pictures are the whole picture's layout made half
as big.

## Common mistakes to avoid
- A machine that reads as a Scrap Belt machine: no rust, dents, scratches, dirt, weld lines,
  rivets, bolts, patches, warning stripes, loose cables, pipes, propellers or cracked glass.
- Bare metal: no steel grey, no chrome, no gunmetal. WHITE armour, matt black joints.
- Too much red: if red lines run all over a body it reads as a Magma creature. Red only where
  this brief says so: the eye, and the few lights named for that machine.
- The wrong red: orange-red, or yellow in the hot middle, is lava. Hard red, with pale
  pink-white in the middle.
- Any other colour of light or tint: cyan, teal, blue, green, amber, yellow, violet. Also a
  blue or cyan rim light, and white that turns cream or lilac.
- Two eyes, a face, a mouth. Legs with joints or feelers (that is a bug).
- Flat white like a sticker, or white so bright that the shapes disappear: shade it.
- Pure black parts that vanish into the black background.
- A left half that is not the mirror of the right half.
- Pieces at a different size from the whole picture, or a small piece enlarged to fill its
  picture.
- A view from the side, from the front, or tilted: everything from directly above, front DOWN.
- A floor, a shadow, a glow or smoke that reaches the edge of the picture, text, numbers, a
  logo, grid lines.

## Checklist
- [ ] Probe: 3 pictures + chunks. Bulwark: 4 + chunks. Gunner: 4 + chunks. Lancet: 3 + chunks.
      Nanite: 1.
- [ ] Overseer: 6 pictures. The Sentinel: 7 pictures.
- [ ] 32 pictures in all, top-down, front down, black backgrounds, white armour with matt black
      joints and ONE red eye each, exact names, `.webp`, in `art_src/sentinel/`.

All 32 names, to tick off:
- `probe_whole`, `probe_body`, `probe_wing`, `probe_chunks`
- `bulwark_whole`, `bulwark_body`, `bulwark_plate_l`, `bulwark_plate_r`, `bulwark_chunks`
- `gunner_whole`, `gunner_body`, `gunner_cell_full`, `gunner_cell_empty`, `gunner_chunks`
- `lancet_whole`, `lancet_body`, `lancet_flame`, `lancet_chunks`
- `nanite_whole`
- `overseer_whole`, `overseer_body`, `overseer_arm_l`, `overseer_arm_r`, `overseer_bay_open`,
  `overseer_chunks`
- `prime_whole`, `prime_body`, `prime_ring`, `prime_arm_l`, `prime_arm_r`, `prime_core_open`,
  `prime_chunks`

Thank you! If time is short: the Probe, the Bulwark with its Nanite, and the Gunner first (the
first stages of the planet use only those), then the Lancet, then the two big machines. And if
you would like to be sure of the look before painting all 32, send `probe_whole` alone first:
when its white, its black joints and its red eye are right, the rest follows the same recipe.
