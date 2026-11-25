# Luna brief: the PLASMA STORM enemy family (planet 5), in parts

Hi Luna! This brief has everything you need; no earlier brief or message is required.

## What this is for
The game is six planets of ten stages. Planet 1 has your Hive bugs. Planet 2 added your Scrap
Belt machines. Planet 3 added your Magma creatures. Planet 5 is the Plasma Storm, a gas giant
wrapped in lightning (its two zones are called Ion Fields and Storm Crown), and it gets its own
family: beings made of storm and energy. (Planets 4 and 6 get their own families in separate
briefs.) Families STACK: the bugs, the machines and the magma creatures never leave, the storm
beings join them in small numbers on planet 5 and grow, so all the families must look right
side by side and be told apart at a glance.

The game moves every enemy as PIECES (a body plus its moving parts), exactly as your bugs,
machines and magma creatures move today, and breaks a killed enemy into its own chunks. That is
why each being below is asked for whole AND in pieces.

## New for this family: a being of energy still needs a SOLID body
The game cuts every picture out of its black background and draws it over a dark sky. Whatever
is black, or fades away into black, becomes see-through. So a being that is only a glow would
have no shape in the game: just a smudge of light. And a glow cannot break into chunks.

So every being here has a HARD BODY, something you could pick up: a shell, plates or ribs of
STORM-GLASS. The energy lives INSIDE the glass. It shines out through windows and gaps, and it
jumps in short forks from one part to the next.

STORM-GLASS is our word for the family's one material: thick, dark BLUE glass, smooth and
glossy, with rounded edges, like an old blue medicine bottle or a wet pebble. You cannot see
through it, except where it is thin (a fin, a window): there the light inside shows through.

The idea of the family: the storm has grown bodies. Each being is one piece of a storm (a
spark, a cloud, a bolt, the eye, the heart) wearing a shell of glass that lightning melted
for it.

The test: imagine the light switched off. You must still see the whole being, as a dark blue
shape with a pale edge, and know which one it is.

## Match your earlier families (open these first)
In the folder with this brief:
- `STYLE_small_creature_whole.webp`: your Cinder Fly, whole. The camera, the size in the
  picture and the finish we want again.
- `STYLE_small_creature_body.webp` and `STYLE_small_creature_wing.webp`: the same Cinder Fly
  as pieces. See how each piece stays exactly where it sits on the whole picture, at the same
  size, with black everywhere else. The wing is tiny and far off to one side: that is correct.
- `STYLE_boss_whole.webp`: your Caldera Queen. The size and the weight a boss should have.
- `WORLD_plasma.webp`: your own Plasma Storm planet. It is on the screen behind this family:
  violet clouds, green and teal lightning.

Take from the four STYLE pictures the camera, the framing, the light, the black background and
the way the pieces line up. Do NOT take the rock, the cracks or the colours. Same rules as
those:
- Glossy rendered 3D, seen from directly ABOVE, the head or front pointing DOWN the picture.
  (From above: the camera looks straight down on the being's back, as a bird looks down on a
  turtle. Front DOWN: the end that leads when it flies is at the BOTTOM of the picture,
  because in the game the enemies fly down the screen.)
- Plain black background, one piece per picture, nothing cut off. The WHOLE being is centred
  and fills about 70-80% of its picture, however big or small it is in the game (the game
  sets the real sizes).
- Every piece at the SAME size and in the SAME place it has on the whole being. A piece
  picture is the whole picture with everything else painted out to black: not moved to the
  middle, not made bigger, not turned. (Like your Cinder Fly's wing.) Where another piece lay
  on top of it, paint in the part that was hidden.
- `_l` and `_r` in a file name mean the piece on the LEFT and on the RIGHT of the picture, as
  you look at it.
- Light from above, and your cool pale-blue rim light all the way round every glass piece,
  with no breaks. The game finds the edge of a piece by that line: where dark glass fades
  into the black background, the game eats a hole into the piece.
- THE FAMILY'S COLOURS, two only: dark BLUE storm-glass and YELLOW-WHITE lightning.
  - Storm-glass: `#0C1A45` in shadow, `#1B3C96` for most of it, `#3B6CE0` where the light
    catches it, and the pale edge line `#A9C4FF`. It must read as BLUE at a glance, never as
    black: think of blue ink, not of night.
  - Lightning and glow: lemon yellow `#FFE93B` at the outside, white-hot `#FFFCE8` in the
    middle. The yellow of a lemon, not of honey, gold or fire.
  - About three quarters of every body is dark glass. The light is the smaller part.
  - The same glass and the same light on all seven beings, so they read as one family.
  - NOT these colours, anywhere: violet, purple or pink (the planet's own sky; and planet 4's
    family will be pale violet crystal). Green, teal or cyan (the planet's lightning, the
    machines' lamps, and the player's own shots: an enemy must never look like a friendly
    shot). Orange, red, amber or brown (the magma creatures, the machines' rust, the Hive
    bugs). White or grey bodies (planet 6's family will be white, black and red machines).
- Our own designs; never another game's.

Files go in `art_src/plasma/`, as `.webp`, with exactly the names below. Whole pictures
512 x 512 (the two bosses 1024 x 1024), pieces 512. A boss piece is the 1024 whole picture with
the rest painted out, saved at half size; if it is easier to leave a boss piece at 1024, do:
both work.

## 1. The five beings (each takes a role the game already knows)
| id | Name | Role in the fight | Look | Pictures (one each) |
|---|---|---|---|---|
| `mote` | Spark Mote | fast, weak, comes in swarms (the Cinder Fly's job) | a small round ball of storm-glass with one bright window at the front, and two short fins of thin glowing glass | `mote_whole`, `mote_body` (no fins), `mote_fin` (ONE fin alone, the left one; the game mirrors it and flaps two) |
| `nimbus` | Nimbus | slow, tough, bursts into small pieces when it dies (the Crust Back's job) | a wide, heavy thundercloud of storm-glass in two shell halves; in the gap between the halves, three bright beads on a thread of lightning | `nimbus_whole`, `nimbus_body` (no shell halves: the under-body with the three beads and their sparks), `nimbus_shell_l`, `nimbus_shell_r` (each shell half alone, glass only) |
| `arcer` | Arc Caster | hangs back and throws lightning at the pilot (the Spitfire's job) | a teardrop of storm-glass ending in one thick prong pointing DOWN, with a round charge sac on its back; the sac swells before it throws | `arcer_whole` (the sac FULL), `arcer_body` (no sac), `arcer_sac_full` (the sac alone, swollen and bright), `arcer_sac_empty` (the sac alone, small and dim) |
| `flash` | Flash | locks on and dives at the base (the Comet's job) | a long thin blade of storm-glass with two kinks, shaped like a lightning bolt, with a white-hot tip and a short trail | `flash_whole` (with its short trail), `flash_body` (no trail), `flash_trail` (its lightning trail alone, pointing UP the picture) |
| `static` | Static Bead | the small piece a Nimbus bursts into (the Hot Coal's job) | a little bead of storm-glass with a spark inside and short crackles all round it; in the game about a third of the Spark Mote's size | `static_whole` only |

### The five, one by one

**Spark Mote (`mote`): a ball with two fins.**
- Outline: a round ball with two small pointed fins sticking out sideways. Nothing else.
- The ball: smooth, round storm-glass, like a marble.
- The window: on the front of the ball (the bottom of the picture), one round window about a
  third as wide as the ball. The spark inside shines through it: white in the middle, yellow
  at the rim. Two or three hair-thin forks of lightning crawl from the window over the glass.
- The fins: two short pointed blades of thin glass, one left, one right. They grow from the
  middle of the ball and point out sideways and a little back (up the picture). Each is about
  half as long as the ball is wide. Thin glass lets the light through, so the fins glow
  yellow with a white line down the middle, and are dark blue only at the root.
- What moves: the fins. The game flaps them fast, swinging them where they join the ball.
  `mote_fin` is the LEFT fin: its root at the right, its tip at the left.

**Nimbus (`nimbus`): a thundercloud in two halves.** (A nimbus is a heavy storm cloud.)
- Outline: wide and heavy, a little wider than it is long, with a bumpy edge like a
  thundercloud seen from above.
- The two shell halves: thick slabs of storm-glass, one left, one right. Their tops swell in
  soft round mounds, like clouds. The outer edge of each is five or six round bumps. The
  inner edge, facing the other half, is smooth and nearly straight.
- The gap: between the halves, running from the back to the front. Narrow at the back (top of
  the picture), a little wider at the front (bottom). The wide end is the FRONT.
- The core: in the gap, three bright beads in a row, white-hot with a yellow edge, joined by
  one thin thread of lightning. Short forks jump from the beads to the inner edges of the
  halves. (These three are the Static Beads it bursts into.)
- The under-body: below the halves, a plain smooth oval of storm-glass that carries the three
  beads. It shows only in the gap, and in the body picture.
- What moves: the two halves. The game slides them a little apart and together, as if the
  Nimbus breathes, so the gap opens and closes.

**Arc Caster (`arcer`): a teardrop with one prong and a bulb.**
- Outline: a spinning top, or a pear hanging upside down: round and wide at the back (top of
  the picture), narrowing to one thick spike at the front (bottom). A round bulb on the back.
- The body: a smooth teardrop of storm-glass, point down.
- The prong: the point of the teardrop, drawn out into one short thick spike about a quarter
  of the body's length. Its very tip is white-hot. ONE prong only: two would look like the
  jaws of a bug.
- The charge line: one thin bright yellow line down the middle of the back, from the bulb to
  the tip of the prong.
- The charge sac: a round bulb of thin glass sitting in a round cup on the wide back, in the
  upper third of the picture. FULL: about 40% as wide as the body, blazing, white in the
  middle and yellow at the rim, with forks of lightning pressing against the inside of the
  glass. EMPTY: the same bulb at two thirds of that width, dark blue and dull, with one faint
  yellow thread inside. In the body picture the cup is empty: a round dark hollow with a thin
  ring of yellow light round its rim.
- What moves: the sac. The game swaps empty for full and swells it just before the Arc Caster
  throws. The game draws the bolt it throws: do not paint a bolt leaving the tip.

**Flash (`flash`): a lightning bolt with a body.**
- Outline: long and thin, about four times as long as it is wide: a lightning bolt as a child
  draws it, a narrow blade with two sharp kinks. Overall it still points straight DOWN: tail
  at the top, tip at the bottom.
- The blade: storm-glass, smooth, thick down the middle and thin at the edges.
- The vein: one line of yellow-white light down the middle from tail to tip, following the
  two kinks.
- The tip: the lowest quarter of the blade gets hotter: yellow, then white-hot at the point.
- The trail: at the tail, a short jagged streak of yellow-white lightning. In `flash_whole`
  it is no longer than a quarter of the body.
- What moves: the trail. The game makes it flicker, and stretches it when the Flash dives.
  `flash_trail` is the trail alone, pointing UP: widest and brightest at the bottom, where it
  joins the tail, forking once or twice and thinning to nothing at the top. This one piece
  may be bigger than on the whole picture: let it fill most of the picture's height.

**Static Bead (`static`): a crackling bead.**
- A small round bead of storm-glass with a white-yellow spark in its middle. Five or six
  short forks of lightning crackle off it all round, none longer than the bead is wide.
- In the game it is tiny, but paint it at full size like the others (about 70% of the
  picture, forks included), so the detail is not lost. The game shrinks it.
- The game spins it as it falls, so it has no front: the same all the way round.

Plus, for mote, nimbus, arcer and flash: `<id>_chunks.webp` (1536 x 512): SIX broken pieces
of that being in a row, evenly spaced, not touching (a curved slab of shell, a piece of fin or
shell half, a splinter with a spark still caught in it, a lump of body, a small glass bead, one
small fork of lightning). The game throws them when it dies. Leave a clear strip of empty black
between each piece and the next, from the top of the picture to the bottom: the game cuts the
six apart along those strips.

## 2. The mini-boss: the Tempest (1024 x 1024 for the whole; pieces 512 x 512, the open eye 1024 wide)
A storm seen from above, the size of three Nimbus: six curved plates of storm-glass in a ring,
turning slowly round the eye of the storm, like a hurricane seen from space. (Its stage in the
game is called Eye of Ion.) When the plates swing open and the eye opens, it throws Static
Beads at the base.
- The eye: in the exact middle. It is the EYE OF A STORM: a round well of light. It is not an
  eyeball: no pupil, no eyelid, no lens. CLOSED, as it is most of the time: a low round lid
  of storm-glass covers the well, with one thin spiral slit of yellow light in it.
- The hub: a thick ring of storm-glass round the eye, like a ring doughnut.
- The six plates: thick slabs of storm-glass, each shaped like a comma or a curved leaf: wide
  near the hub, curving away to a blunt point, its outer edge bumpy like cloud tops. All six
  the same shape and size, evenly spaced, all curving the same way round (clockwise), like a
  pinwheel. They do NOT touch each other or the hub: a thin gap runs all round each plate,
  and short forks of yellow lightning jump across the gaps.
- Closed: in every picture here except `tempest_eye_open` the Tempest is CLOSED: the plates
  sit close in round the hub and the lid is on the eye. (The game swings the plates out.)
- It is round: it has no front, so there is no up or down to get wrong.
- Light it evenly from straight above, with no brighter side: the game turns the ring like a
  wheel, and a bright side would turn with it.

Pictures: `tempest_whole` (closed), `tempest_body` (the hub and the closed eye alone, no
plates), `tempest_plate` (ONE plate alone, the one at the very top of the ring, glass only;
the game copies it six times round the hub, turns the ring and swings the plates open),
`tempest_eye_open` (a 1024 picture, black except for the eye. ONLY the eye, wide OPEN: the lid
gone, the well blazing white with a yellow rim, small forks of lightning climbing over its
edge; at the same size and place as the closed eye on the whole picture, because the game
fades it in over the closed one), `tempest_chunks` (1536 x 512, six pieces in a row with clear
black strips between them, as above: for example half a plate, a piece of the hub, the cracked
lid of the eye, a splinter, a glass bead, a fork of lightning).

## 3. The boss: the Stormheart (1024 x 1024 for the whole; pieces 512, the open cage 1024 wide)
The heart of the storm itself: a huge ball of lightning held in a cage of storm-glass, on a
heavy body with a head at the front (pointing DOWN) and two arms. (Its stage is called Crown of
Storms.) The cage opens to throw Spark Motes into the fight (like the Hive Mother hatching, the
Salvage Queen's cargo hold and the Caldera Queen's crater).
- The heart: a great ball of energy in the middle of its back, white in the middle and yellow
  at the edge, with forks of lightning crawling over it. The brightest thing in the family.
- The cage: eight thick curved ribs of storm-glass that rise all round the heart and meet
  above its middle, like the arches of a crown. From above, the closed cage looks like a
  wheel with eight spokes, and the heart shines out through the eight gaps between them.
- The body: a broad round collar of storm-glass round the cage, about twice as wide as the
  cage, its back edge (top of the picture) bumpy like cloud tops.
- The head: at the front (bottom of the picture), a heavy blunt wedge of storm-glass like the
  bow of a boat, with two narrow slanting eye-slits of yellow-white light.
- The arms: one on each side, hanging DOWN the picture: a round shoulder ball at the top,
  just under the edge of the collar, and a claw at the bottom. Each arm is a thick limb of
  storm-glass in two parts (upper arm, forearm) with a rope of yellow-white lightning wound
  round it in a spiral. Each claw has three thick curved fingers of glass with white-hot
  tips. The arms hang clear at the sides: they never cross over the collar, the cage or the
  head. (The game swings each arm from its shoulder.)

Pictures: `stormheart_whole` (the cage CLOSED), `stormheart_body` (no arms, the cage CLOSED),
`stormheart_arm_l`, `stormheart_arm_r` (each arm alone, with its shoulder ball and its claw),
`stormheart_cage_open` (a 1024 picture, black except for the cage. ONLY the cage section,
OPEN: the eight ribs swung outward and lying back like the petals of an opened flower, the
heart bare and white-hot in the middle; at the same size and place as the closed cage on the
whole picture, because the game fades it in over the closed one), `stormheart_chunks`
(1536 x 512, six pieces in a row with clear black strips between them, as above: for example
a rib of the cage, a piece of the collar, a finger of a claw, a lump of the head, a splinter,
a fork of lightning).

## Common mistakes to avoid
- A being that is only light, or a clear glass ball with lightning inside (the plasma-ball
  lamp). Our glass is DARK and you cannot see through it: a solid body first, the light second.
- Too much glow: if the whole body glows yellow, its shape is lost and it looks like an amber
  Hive bug. Mostly dark blue glass, with the light only in the windows, the gaps, the fins,
  the sac and the tips.
- A being that reads as a bug, a machine, a rock or a crystal: no legs, no feelers, no veined
  wings; no bolts, panels, lenses or antennas; no rough stone, no cracks with light in them;
  no flat cut faces like a gem. These are smooth STORM-GLASS and LIGHTNING.
- The wrong colours. No violet, purple or pink. No green, teal or cyan: watch the places
  where yellow light meets blue glass, it likes to turn green there. No orange or red: the
  yellow glow must fade straight into blue, never through orange.
- Glass so dark that it is black, or a pale edge line with breaks in it.
- Lightning or haze that wanders away from the body or reaches the edge of the picture. Keep
  every spark short and close to the glass.
- Pieces at a different size from the whole picture, or moved to the middle of their picture.
- A view from the side or from the front: everything from directly above, front DOWN.
- A floor, a shadow, text.

## Checklist
- [ ] Spark Mote: 3 pictures + chunks. Nimbus: 4 + chunks. Arc Caster: 4 + chunks.
      Flash: 3 + chunks. Static Bead: 1.
- [ ] Tempest: 5 pictures. Stormheart: 6 pictures.
- [ ] Fronts at the BOTTOM of the picture: the Spark Mote's window, the wide end of the
      Nimbus's gap, the Arc Caster's prong, the Flash's tip, the Stormheart's head.
- [ ] 30 pictures in all, top-down, front down, black backgrounds, dark blue storm-glass with
      yellow-white lightning, exact names, in `art_src/plasma/`.

The 30 names (each one a `.webp`):
```
mote_whole        mote_body         mote_fin          mote_chunks
nimbus_whole      nimbus_body       nimbus_shell_l    nimbus_shell_r    nimbus_chunks
arcer_whole       arcer_body        arcer_sac_full    arcer_sac_empty   arcer_chunks
flash_whole       flash_body        flash_trail       flash_chunks
static_whole
tempest_whole     tempest_body      tempest_plate     tempest_eye_open  tempest_chunks
stormheart_whole  stormheart_body   stormheart_arm_l  stormheart_arm_r
stormheart_cage_open                stormheart_chunks
```

Thank you! If time is short: the Spark Mote, the Nimbus with its Static Bead and the Arc
Caster first (the first stages of the planet use only those), then the Flash, then the two
bosses.
