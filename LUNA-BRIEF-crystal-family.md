# Luna brief: the CRYSTAL WORLD enemy family (planet 4), in parts

Hi Luna! This brief has everything you need; no earlier brief or message is required.

## What this is for
The game is six planets of ten stages. Planet 1 has your Hive bugs. Planet 2 added your Scrap
Belt machines. Planet 3 added your Magma creatures. Planet 4 is the Crystal World, and it gets
its own family: creatures of LIVING CRYSTAL. Families STACK: the bugs, the machines and the
Magma creatures never leave, the crystal creatures join them in small numbers on planet 4 and
grow, so all four families must look right side by side and be told apart at a glance.

The game moves every enemy as PIECES (a body plus its moving parts), exactly as your earlier
families move today, and breaks a killed enemy into its own chunks. That is why each creature
below is asked for whole AND in pieces: 31 pictures in all, listed by name at the end.

The world they live in: the Crystal World is a frozen planet. White-blue ice, tall ice spires
that glow cyan, a dark blue sky with pale blue ice rocks drifting across it. In the story its
crystals hum: they pass a signal on from planet to planet. Sharp shards also rain from its
sky. This family is that crystal, awake and angry.

## Match your earlier families (open these first)
Six of your own pictures are in this folder. Please open them before you start:
- `STYLE_small_creature_whole.webp`: your Cinder Fly from the Magma family, whole. This is the
  camera, the finish and the size in the picture that I need again.
- `STYLE_piece_body.webp` and `STYLE_piece_wing.webp`: the same Cinder Fly in pieces: its body
  with no wings, and one wing alone. Flip between the three pictures. The body and the wing
  sit at exactly the same place, and at the same size, as in the whole picture. The wing is
  small and far to the left in its own picture, and that is right. Every piece below should
  be made this way.
- `STYLE_boss_whole.webp`: your Caldera Queen, whole. This is how a boss fills its picture.
- `WORLD_crystal.webp`: your painting of the Crystal World, as the fight shows it behind the
  enemies. Look how BLUE and white it is. That is why this family must NOT be blue.
- `COLOUR_violet_crystals.webp`: your older painting of the same planet (the game still uses
  it on the map). Look only at the colour of its crystals: violet with pink. That is the
  family's colour. Make it stronger and brighter than in that painting.

Same rules as your earlier families:
- Glossy rendered 3D, seen from directly ABOVE, the front pointing DOWN the picture (at the
  bottom edge). In the game the enemies come down the screen and we look down on their backs.
  Every creature lies FLAT in its picture, so that we see its whole length. Nothing points
  toward the camera.
- Plain black background, one creature or one piece per picture, nothing cut off. No floor,
  no shadow, no text.
- A WHOLE picture: the creature in the middle, filling about 70-80% of the picture.
- Light from above, and a thin pale-lilac rim light on the outer edges (not a blue one), so
  the dark sides still have an edge against the black.
- SOLID crystal, cut in flat faces with sharp edges, like a polished gemstone that you cannot
  see through. Not clear glass and not ice: I cut the black background away, and anything
  see-through would be cut away with it.
- THE FAMILY'S COLOURS: VIOLET crystal with a PINK light inside.
  - The crystal is strong violet, like an amethyst: `#A64DFF`. The faces that look up at us
    are lighter, pale lilac `#E5CCFF`. The faces in shadow are deep indigo-violet `#381670`,
    never black. The sharp edges catch a thin white-lilac line `#F6EEFF`.
  - The light is hot pink `#FF45C8`, and white-pink `#FFE0F7` in its hottest middle. Every
    creature has ONE heart of this light (I say where, each time). It glows like a hot coal
    inside the crystal, and a few thin pink lines may run out from it. The crystal around it
    stays solid violet.
  - About four fifths of a creature is violet crystal, one fifth is pink light.
  - (The Hive bugs are green and amber, the machines are rust and steel with cyan lamps, the
    Magma creatures are black rock with red-orange lava, and the world itself is blue ice.
    So: NO blue, cyan, turquoise or ice-white. NO green. NO yellow, gold, amber, orange or
    red. NO rust, steel or grey metal. NO black bodies. NO rainbow colours.)
- Bold, simple shapes. In the game a small creature is only about an eighth of the phone
  screen wide, the mini-boss about half, the boss about three quarters. Fine detail is lost.
- Our own designs; never another game's.

Files go in `art_src/crystal/`. Whole pictures 512 x 512 (the two bosses 1024 x 1024). A piece
picture is the SAME size as its whole picture. Chunk rows 1536 x 512. All `.webp`, with
exactly the names below.

## How to make a piece picture (one rule)
A piece picture is the WHOLE picture with everything else painted black. The piece stays
where it is. It stays the size it is. It is the same drawing, not a new one. (The three
Cinder Fly pictures in this folder show it.)
- Do not move a piece to the middle of its picture. Do not make a small piece bigger.
- Where the part you took away was hiding something, paint what is under it (I say what, each
  time).
- "Left" and "right" always mean the left and right side of the PICTURE as you look at it.
- If a piece comes out in another place, but is the same drawing at the same size, send it: I
  can move a piece. I cannot use a piece that is a different drawing or another size. (The
  Smelter's body and claws came at another size than its whole picture, so the game can only
  show the Smelter as one picture. I would love both bosses of this family to move.)

## 1. The five creatures (each takes a role the game already knows)
| id | Name | Role in the fight | Look | Pictures (one each) |
|---|---|---|---|---|
| `sliver` | Sliver | fast, weak, comes in swarms (the Cinder Fly's job) | a small pointed shard with a thin fin on each side | `sliver_whole`, `sliver_body`, `sliver_fin` |
| `geode` | Geode | slow, tough, bursts into small pieces when it dies (the Crust Back's job) | a ball of stone split in two, with a glowing crystal heart inside | `geode_whole`, `geode_body`, `geode_shell_l`, `geode_shell_r` |
| `lancer` | Lancer | hangs back and shoots at the pilot (the Spitfire's job) | a wide crystal head with one long spike, and a bud on its back that lights up before it fires | `lancer_whole`, `lancer_body`, `lancer_bud_full`, `lancer_bud_empty` |
| `spike` | Dagger | locks on and dives at the base (the Comet's job) | a long sharp blade of crystal with a white-pink point | `spike_whole`, `spike_body`, `spike_trail` |
| `shardling` | Shardling | the small piece a Geode bursts into (the Hot Coal's job) | a tiny jagged burr of crystal with a hot heart | `shardling_whole` only |

Each one in detail. Each whole picture is also that creature's portrait in the game's
collection book.

### The Sliver (`sliver`): 3 pictures and a chunk row
Small, fast and weak. They come many at a time.

Shape: a small cross. A short pointed shard for a body, with one fin sticking out on each
side. With its fins out it is wider than it is long.
- The body is ONE crystal shaped like a spearhead (or a kite). Its sharp point is at the
  bottom. Its back end, at the top, is blunt. It is about twice as long as it is wide. A thin
  bright ridge runs down its middle, from the back end to the point.
- The two fins are thin flat blades of crystal, each a long narrow triangle. They stick
  straight out to the left and to the right from the widest part of the body. Each fin is a
  little more than half as long as the body.
- The light: the heart is a small spot of pink light in the middle of the body, between the
  two fins. The fins are the palest part of the creature: pale lilac, a little pink toward
  their tips, with a thin white edge. They must show clearly, because the game flaps them.

| File | What is in the picture |
|---|---|
| `sliver_whole` | The whole Sliver: the body and both fins. |
| `sliver_body` | The body alone, no fins. The sides of the body, where the fins were joined, are complete. (Made like `STYLE_piece_body`.) |
| `sliver_fin` | ONE fin alone: the LEFT one. Its wide end, where it joins the body, is at its RIGHT. Its tip points at the left edge of the picture. In its place, at its size. The game mirrors it for the other side and flaps both. (Made like `STYLE_piece_wing`.) |

### The Geode (`geode`): 4 pictures and a chunk row
Slow and tough. When it dies it bursts into a few Shardlings.

Shape: a ball of stone, a little longer than it is wide, like a nut or an egg. It is split
in two from top to bottom, and it is starting to open.
- Two shell halves of rough STONE, one on the left and one on the right. Each is like half a
  walnut shell with its round side toward us. The stone is dusty violet-grey (`#645480`, and
  darker `#322848` in its hollows), rough and matt, with a few small violet crystals growing
  out of it. It is the only stone in the family. Not black (that is the Magma rock), not
  brown, not pale blue ice.
- The gap: the two halves do not touch. The gap between them runs from top to bottom. It is
  about one eighth as wide as the Geode at the top, and a little wider at the BOTTOM. (The
  bottom is its front.)
- The heart inside: a ball of short, thick violet crystals packed tightly together, white-pink
  in its middle. We see it glow through the gap. Along the inner edge of each shell half
  grows a row of small sharp crystals, as inside a real geode, lit pink by the heart. (It is
  a split stone, not a mouth with teeth.)
- The light: all the pink light is in the gap. The outside of the shells does not glow.

| File | What is in the picture |
|---|---|
| `geode_whole` | The whole Geode: both shell halves and the glowing gap between them. |
| `geode_body` | The heart alone, as if both shell halves had been lifted away: a complete round ball of crystals, white-pink in the middle, violet at its outside. A little smaller than the whole Geode, in the same place. No stone at all. |
| `geode_shell_l` | The LEFT shell half alone, with its row of small crystals along its inner (right) edge. In its place, at its size. |
| `geode_shell_r` | The RIGHT shell half alone, with its row of small crystals along its inner (left) edge. In its place, at its size. |

(A small thing from last time: the Crust Back arrived with its head at the top, and I turned
it over. For the Geode, the WIDE end of the gap is at the bottom of the picture.)

### The Lancer (`lancer`): 4 pictures and a chunk row
It hangs back and shoots at the player's pilot. Before it fires, the bud on its back opens
and lights up, so the player can see the shot coming and move.

Shape: a thick letter T lying flat. A wide head at the top, and ONE long spike that points
at the bottom edge of the picture. It is longer than it is wide.
- The head is one wide flat crystal with six sides, at the top. It is the widest part of the
  creature. A short crystal point sticks out and down from each side of it, like two small
  shoulders.
- The spike is one long, thin, perfectly straight crystal. It grows from the bottom of the
  head, exactly in the middle, and ends in a needle point near the bottom of the picture. It
  is as long as the head is tall. It is the creature's gun: the shot leaves from its point.
  (The game draws the shot itself. Please do not paint a lance, a beam or a flash.)
- The bud sits on the middle of the head, facing us: a round bud of five short crystal
  petals, in a shallow round socket. It is about a third as wide as the head. This is the
  heart.
- The light: the bud glows pink, white-pink in its middle. One thin pink line runs from the
  bud down the middle of the spike to its point.

| File | What is in the picture |
|---|---|
| `lancer_whole` | The whole Lancer with its bud FULL: open and bright. |
| `lancer_body` | The body alone: the head, its two small side points and the spike. NO bud: where the bud sat, paint its empty socket, a shallow round bowl of dark violet crystal with a thin pink rim. The pink line in the spike is faint. |
| `lancer_bud_full` | The bud alone, FULL: its five petals spread open like a star, the middle blazing white-pink, a soft pink glow close around it. In its place, at its size. |
| `lancer_bud_empty` | The bud alone, EMPTY: its five petals closed into a small tight knob, dull violet, with only a faint pink glimmer in the seams. About two thirds as wide as the full bud, with its middle on the same spot. |

### The Dagger (`spike`): 3 pictures and a chunk row
It stops, locks on to the player's base, then falls on it point first, very fast.

Shape: an arrow with no shaft. A long blade that points at the bottom edge of the picture,
with three short points at its back end. It is about three times as long as it is wide.
- The blade is one long crystal. It is widest about a third of the way down from its back
  end, then narrows in one long straight line to a needle point at the bottom. A thin bright
  ridge runs down its middle.
- The tail: at the back end (the top), three short crystal points spread like the feathers of
  an arrow. One points straight up, one leans left, one leans right.
- The light: the heart is in the POINT. The last fifth of the blade glows white-pink and
  fades upward into the violet. A thin pink line follows the ridge up to the tail.

| File | What is in the picture |
|---|---|
| `spike_whole` | The Dagger alone, with no trail behind it. |
| `spike_body` | The same picture once more. (This creature has no loose parts, but the game needs a picture with this name. You can save `spike_whole` a second time as `spike_body`.) |
| `spike_trail` | Its trail of light alone, with NO crystal in the picture. It points UP the picture: widest and brightest at the BOTTOM, where it leaves the Dagger's tail, and thinning to nothing toward the top. Hot pink in the middle, violet at its sides, with a few tiny four-point sparkles inside it. About as long and as wide as the Dagger itself. In the middle of the picture, not touching any edge. Only light on black. |

### The Shardling (`shardling`): 1 picture
The small piece a Geode bursts into. The player has to shoot them before they reach the base.
- A jagged little burr of crystal: FIVE sharp splinters of different lengths, pointing out in
  different directions from one knot in the middle. Like a thorn ball, or a crooked little
  star. Uneven and broken, never tidy.
- The knot in the middle is the heart: hot pink, white-pink at its centre. The splinters are
  violet with pale tips.
- About as wide as it is tall, because the game spins it as it falls.
- In the game it is tiny, about a third of a Sliver. But paint it BIG: it fills about half of
  its picture, so that it stays sharp when the game shrinks it.
- It must never look like a neat cut jewel. (The game has small gems that the player
  collects: your blue and purple gems. A Shardling is a danger. It has to look sharp and
  broken, with a hot heart.)

One picture: `shardling_whole`.

### The chunk rows
Plus, for sliver, geode, lancer and spike: `<id>_chunks.webp` (1536 x 512): SIX broken pieces
of that creature in a row. The game throws them when it dies.
- Think of six boxes side by side, each 256 pixels wide and 512 tall. ONE piece in the middle
  of each box. No piece, and no glow, reaches into the next box: I cut the row apart at the
  black gaps between the pieces.
- All six about the same size, each about 300 pixels tall. No needle-thin pieces: each one is
  at least a third as wide as it is tall. (The game shows them all at one size.)
- What the six are: a broken slab of crystal, a sharp splinter, a piece of a fin (or of the
  shell, the bud, the tail), a lump of body with a little pink light in it, a cluster of two
  or three small points, and one glowing pink piece of the heart. For the Geode, three of the
  six are pieces of its stone shell.

## 2. The mini-boss: the Refractor (every picture 1024 x 1024; the chunk row 1536 x 512)
A ring of crystal plates floating around a core, the size of three Geodes. The game turns
the ring slowly. When the core opens, the plates spread apart and Shardlings pour out of it.
That is also the moment the player can hurt it.

Shape: a round core in the exact middle of the picture, and SIX flat plates around it, like
six petals that do not touch. It is as wide as it is tall. No arms, no legs, no face.
- The core is a round dome of dark violet crystal, a little less than half as wide as the
  whole Refractor. It is CLOSED by six shutters of crystal that meet in the middle, like the
  slices of a pie. A thin line of pink light shows in every seam. This is the heart.
- The six plates are all the same. Each is a flat slab of polished crystal with its corners
  cut off, about twice as long as it is wide. Its length is about three quarters of the
  core's width. They sit like six numbers on a clock: at 1, 3, 5, 7, 9 and 11 o'clock. Each
  has one long side facing the core. So there is NO plate at 12 o'clock and NO plate at
  6 o'clock.
- The top of each plate is one big flat face that shines pale lilac, like a mirror made of
  amethyst, with one white glint across it. Not silver, not chrome, not metal. Around that
  face is a bevelled violet rim, and along the inner long edge (the one facing the core) a
  thin line of pink light.
- Everything FLOATS. There is a clear black gap between the core and every plate, and between
  neighbouring plates, about half as wide as a plate is wide. No crystal joins them, and only
  a very faint pink glow may show in the gaps.

| File | What is in the picture |
|---|---|
| `refractor_whole` | The whole Refractor: the CLOSED core and the six plates around it. |
| `refractor_body` | The core alone, CLOSED. No plates. In its place, at its size. |
| `refractor_ring` | The six plates alone, in their places. No core: black in the middle. |
| `refractor_plate` | ONE plate alone: the one at 3 o'clock (the middle of the right side). In its place, at its size. |
| `refractor_core_open` | ONLY the core, OPEN. The six shutters have folded outward like the petals of a flower. Inside is a bowl of white-pink light, brightest in the middle, with a ring of small crystal points around its rim. The game lays this picture over the closed core, so it must fit it: the same middle point, and the same width or a tiny bit wider. |
| `refractor_chunks` | The chunk row (1536 x 512, six pieces, made like the rows above). Two of the six are pieces of a plate with its pale lilac face. |

## 3. The boss: the Monolith Queen (every picture 1024 x 1024; the chunk row 1536 x 512)
The biggest crystal of the planet, awake: a huge crowned crystal with two blade arms. The
game swings her arms. Her core opens to let Slivers out into the fight (like the Caldera
Queen's crater and the Salvage Queen's cargo hold), and that is the moment the player can
hurt her.

Shape: a giant spearhead wearing a crown, with a blade arm at each side. She lies flat in
the picture: her sharp point toward the bottom edge, her crown toward the top edge. We look
down on her back. With her crown and her arms she is about as wide as she is long.
- The main crystal is one huge thick crystal with six sides, about one and a half times as
  long as it is wide. Its lower third narrows to a sharp point at the bottom. A thin bright
  ridge runs down the middle of its lower half.
- The crown: at her back end (the top), SEVEN smaller crystals fan out like the points of a
  crown, or the rays of a rising sun. The middle one is the longest and points straight at
  the top edge. The others get shorter toward the sides and lean outward.
- The core is a big round dome in the upper half of the main crystal, just below the crown,
  about half as wide as the main crystal. It is CLOSED by six shutters like the slices of a
  pie, with pink light in every seam (the same idea as the Refractor's core, but bigger).
  This is the heart.
- The two arms: one at each side of the main crystal. Each arm is a line of THREE floating
  crystals that starts level with the core and runs toward the bottom edge of the picture,
  beside the main crystal: first a short thick crystal, then a second one below it, and last
  one long flat BLADE with a sharp point, curved a little inward like a sickle. Each arm is
  about two thirds as long as the main crystal. The right arm is the mirror image of the left.
- Everything FLOATS. There is a clear black gap between each arm and the main crystal, and a
  small gap between the three crystals of an arm. No joints, and no crystal joins them.
- The light: the pink is in the seams of the core. Thin pink lines run from the core down the
  ridge to her point, and one thin pink line follows the cutting edge of each blade. The tips
  of the crown are pale lilac.

| File | What is in the picture |
|---|---|
| `monolith_whole` | The whole Queen: the main crystal, the crown, the CLOSED core and both arms. |
| `monolith_body` | The main crystal with its crown and its CLOSED core. NO arms. In its place, at its size. |
| `monolith_arm_l` | The LEFT arm alone: its three crystals, the blade at the bottom. In its place, at its size. |
| `monolith_arm_r` | The RIGHT arm alone: the mirror image of the left arm. In its place, at its size. |
| `monolith_core_open` | ONLY the core, OPEN. The six shutters have folded outward like the petals of a flower. Inside is a bowl of white-pink light, brightest in the middle, with a ring of small crystal points around its rim. The game lays this picture over the closed core, so it must fit it: the same middle point, and the same width or a tiny bit wider. |
| `monolith_chunks` | The chunk row (1536 x 512, six pieces, made like the rows above). One of the six is a point of her crown, one is a piece of a blade. |

## Common mistakes to avoid
- Ice. The world is ice, the family is NOT: no blue, no cyan, no clear white crystal. Violet
  crystal, pink light.
- See-through crystal or glass. It disappears when I cut the black away. Solid, like a
  gemstone.
- A neat cut jewel. It would look like the gems the player collects. These are sharp, uneven
  and alive.
- Too much glow: if the whole body glows pink it becomes a blob of light. Mostly violet
  crystal, with the pink only in the heart and a few thin lines.
- A creature that reads as a bug, a machine or a rock monster: no legs, no feelers, no eyes,
  no faces, no metal, no rotors, no lava.
- A piece painted as a new picture: a different drawing, another size, moved to the middle or
  made bigger.
- A view from the side or from the front, or a spike that points at the camera: everything
  from directly above, lying flat, front DOWN.
- A floor, a shadow, mist, loose sparkles or light rays far from the creature, a glow that
  reaches the edge of the picture, reflections of a room or a sky, rainbow colours, text.

## Checklist
- [ ] Sliver: 3 pictures + chunks. Geode: 4 + chunks. Lancer: 4 + chunks.
      Dagger: 3 + chunks. Shardling: 1.
- [ ] Refractor: 6 pictures. Monolith Queen: 6 pictures.
- [ ] 31 pictures in all, top-down, front down, black backgrounds, violet crystal with pink
      light, exact names, in `art_src/crystal/`.

The 31 names (each ends in `.webp`):
- `sliver_whole`, `sliver_body`, `sliver_fin`, `sliver_chunks`
- `geode_whole`, `geode_body`, `geode_shell_l`, `geode_shell_r`, `geode_chunks`
- `lancer_whole`, `lancer_body`, `lancer_bud_full`, `lancer_bud_empty`, `lancer_chunks`
- `spike_whole`, `spike_body`, `spike_trail`, `spike_chunks`
- `shardling_whole`
- `refractor_whole`, `refractor_body`, `refractor_ring`, `refractor_plate`,
  `refractor_core_open`, `refractor_chunks`
- `monolith_whole`, `monolith_body`, `monolith_arm_l`, `monolith_arm_r`,
  `monolith_core_open`, `monolith_chunks`

Thank you! If time is short: the Sliver, the Geode with its Shardling, and the Lancer first
(the first stages of the planet use only those), then the Dagger, then the two bosses.
