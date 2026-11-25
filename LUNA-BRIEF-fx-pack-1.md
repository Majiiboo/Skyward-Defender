# Luna brief: FX pack 1, fire, ice, a beam, a wall, lightning (11 pictures)

Hi Luna! This brief has everything you need; no earlier brief or message is required.

## What this is for

Your heroes, bugs, shots and worlds are rendered and glossy. But many of the EFFECTS in the fight
are still drawn by the game's code out of plain circles, boxes and triangles, and next to your
art they look flat.

Open `TODAY_fire_next_to_your_fire_stream.png` first. Your fire stream runs up the middle of the
screen and looks great. Around it you can see what the code draws: three "burning patches" (flat
orange ovals with triangle flames) and, beside the dragon, a "burning trail" (a row of orange
discs). That is the problem in one picture.

Rudy wants your painting in their place. You paint the pieces; the game moves them: it turns
them, scrolls them, pulses them, fades them and colours them. This is pack 1, the eleven that
are on the screen all the time. The rest is pack 2, its own brief.

## Open these first (in this folder)

**`TODAY_*.png`** = each effect as it looks in the game today. Only to show what each picture is
for and how big it is on the screen. Do not copy the look: those are the flat ones.

**`STYLE_*`** = six of YOUR OWN effect pictures that are already in the game. They are the look
to match, and they show the kinds of picture the game can use:

| File | What it is | Why it is here |
|---|---|---|
| `STYLE_fire_burst.webp` | your fire burst (`embershot_burst`) | your fire, seen from above: the fire in this pack should be this fire |
| `STYLE_fire_stream_strip.webp` | your fire stream (`embershot_stream`) | a STRIP: the game repeats it end to end and scrolls it |
| `STYLE_ice_burst.webp` | your ice burst (`frostshot_burst`) | your ice: the ice in this pack should be this ice |
| `STYLE_four_on_one.webp` | your ice bits (`frostshot_bits`) | FOUR pieces on ONE picture, one in each quarter |
| `STYLE_beam_strip.webp` | your orbital beam (`spec_beam`) | a beam strip |
| `STYLE_burst_ring_old.png` | the burst ring in the game today | picture 10 replaces it |

## The four kinds of picture in this pack

| Kind | What you paint | What the game does with it |
|---|---|---|
| **LIGHT** | Glowing light on pure black, like all the pictures above | Black becomes see-through; bright stays bright. It is added on top of the fight as light |
| **STRIP** | A light picture that runs straight up the MIDDLE, from the bottom edge to the top edge | The game stacks copies end to end and scrolls them, so the top edge must join the bottom edge with no seam |
| **FOUR FRAMES** | One picture cut into four equal squares (2 across, 2 down), with the same thing in the middle of each square at four moments, like four frames of a film | The game plays them in order 1, 2, 3, 4, 1, 2... and fades each into the next |
| **WHITE** | A light picture painted in white and pale grey only, no colour | The game colours it for each hero: ice blue for the penguin, orange for the dragon, green for Sparks, cyan for Rook, violet for Hollow, red for Nyx. White light takes any colour perfectly; a coloured picture cannot be recoloured |

**Colour or white?** There are six heroes, each with his own element and colour. Pictures 1 to 6
and 11 are painted in their OWN colours: fire is always fire and ice is always ice, whichever
hero causes it. Pictures 7 to 10 are used by all six heroes, each in his own colour, so they are
painted WHITE and the game colours them. Please do not paint six coloured versions of anything:
one white picture does the job better.

## The style

- **1024 x 1024**, `.webp`, the exact file name given, plain pure **BLACK** background. No text,
  no frame, no hero, no bugs.
- These are **LIGHT**: white-hot cores, coloured bodies, soft glow fading to black. No dark
  outlines, no shadows, and **no grey smoke** (grey smoke turns into grey fog in the game).
- Seen from **STRAIGHT ABOVE**, because the fight is seen from above. The strips are the
  exception: they run up the picture like your stream.
- **Soft edges that fade to black before the edge of the picture.** Nothing touches the edge
  (except a strip at the top and the bottom).
- Bold and readable when shrunk small; the size on the phone is given for each one.
- One family: the same fire as your fire shots, the same ice as your ice shots.
- Our own designs; never another game's.

## The eleven at a glance

The phone screen is 480 wide; "on the phone" is how wide the game shows the picture.

| # | File name | Kind | What it is | On the phone |
|---|---|---|---|---|
| 1 | `fx_fire_patch` | FOUR FRAMES | a patch of fire burning, seen from above | 120 wide |
| 2 | `fx_fire_trail` | STRIP | a line of fire left behind a hero | 70 wide, any length |
| 3 | `fx_bug_burning` | FOUR FRAMES | a wreath of flames on a burning bug | 40 to 110 wide |
| 4 | `fx_ice_patch` | LIGHT | a patch of ice | 125 to 190 wide |
| 5 | `fx_bug_chilled` | LIGHT | frost on a slowed bug | 40 to 110 wide |
| 6 | `fx_bug_frozen` | LIGHT | a block of ice round a frozen bug | 40 to 110 wide |
| 7 | `fx_beam` | STRIP, WHITE | a beam from the gun to the top of the screen | 50 wide, 700 tall |
| 8 | `fx_beam_flare` | WHITE | the flare where the beam leaves the gun | 60 wide |
| 9 | `fx_arc_bolts` | four on one, WHITE | four lightning bolts | 20 wide, up to 300 long |
| 10 | `fx_burst_ring` | WHITE | the big burst ring | 60 up to 800 wide |
| 11 | `fx_flak_wall` | STRIP | a wall of flak bursts | 240 long, 44 thick |

## FIRE (the dragon's colours: yellow-white, orange, dark red)

### 1. `fx_fire_patch` : a patch of fire (FOUR FRAMES) : THE IMPORTANT ONE

In the game: when the dragon uses her big move, patches of fire burn in the air for four seconds
and every bug that flies over one catches fire. The same picture is used where her cannon shot
lands and where a burning bug dies. Today: `TODAY_fire_patch.png` and `TODAY_lava_pool.png`.

What to paint: a pool of fire seen from **straight above**, as if you looked down into a bonfire
from a balcony. Like your `STYLE_fire_burst.webp`, but calm: a fire that sits and burns, not an
explosion flying apart.

- Cut the picture into four equal squares (2 across, 2 down; each square is 512 x 512). One fire
  in the MIDDLE of each square, about **420 across**, with black all round it. No flame may reach
  into the next square.
- The heart is yellow-white and broken into three or four hot spots, not one ball. Round it,
  orange flame. At the outside, dark red wisps and a few loose sparks.
- **8 to 12 tongues of flame licking OUTWARD from the middle in every direction**, like the
  petals of a ragged flower, all different lengths. No direction is "up": the game turns the
  picture, so it must look the same from every side.
- **The outer third is soft and dim and fades to black.** To make a line of fire the game lays
  several patches in a row, half on top of each other, and they must melt into one fire. No
  outline, no ring, no dark plate under it.
- Not too bright overall. The bugs fly over it and must still be seen. A small bright heart, a
  calm rest.

The four frames are the SAME fire at four moments: the same size, the same place in its square,
the same brightness. Only the tongues move: each one a little longer, shorter or bent compared
with the frame before.

- Order: top left = frame 1, top right = 2, bottom left = 3, bottom right = 4.
- Frame 4 must lead back into frame 1, because the game plays 1, 2, 3, 4, 1, 2... for as long as
  the fire burns.

The game fades each frame into the next, turns the fire slowly, grows it when it starts and
shrinks it when it dies.

### 2. `fx_fire_trail` : a line of fire (STRIP)

In the game: a hero with the Afterburner leaves a burning trail behind him as he flies, and bugs
that cross it catch fire. Today: `TODAY_fire_trail.png` (the row of discs).

What to paint: a river of fire seen from above, running straight up the MIDDLE of the picture
from the bottom edge to the top edge.

- About **380 wide**. The middle 150: bright, yellow-white to orange, uneven and broken, like a
  line of burning fuel. On both sides: orange flame with small tongues licking out to the LEFT
  and to the RIGHT all the way along. The sides are ragged and fade to black.
- It must touch the top edge and the bottom edge, and it must **LOOP**: the top edge has to join
  the bottom edge with no visible seam. The easiest way: the same width, brightness and texture
  all the way up, with no start and no end. No bright blob at either end.
- It is the cousin of your `STYLE_fire_stream_strip.webp`, but wider, lower and calmer. Your
  stream SHOOTS forward. This one LIES there and burns: its tongues go sideways, not forward.

The game bends the strip along the hero's path like a ribbon, scrolls it slowly so the flames
seem alive, and fades the old end away.

### 3. `fx_bug_burning` : a bug on fire (FOUR FRAMES)

In the game: a burning bug. Today the code puts four tiny triangle flames on it
(`TODAY_bugs_on_fire.png`); on the orange bugs you cannot even see them.

What to paint: a **wreath of flames** seen from above, laid over the bug.

- Four squares, as in picture 1. In each: a ring of fire about **440 across** in the middle of
  its square.
- **The MIDDLE of the ring is left black**, about 45% of its width. Black is see-through, so
  that is where the bug shows.
- 10 to 14 tongues rising from the ring and licking outward, uneven. A few sparks flying off.
- Brighter and hotter than picture 1. It has to be noticed on a bug that is itself orange.
- Four frames of the same wreath, the same rules as picture 1: same size, same place, only the
  tongues move, and frame 4 leads back into frame 1.

The game fits it to the bug, turns it and plays the frames.

## ICE (the penguin's colours: white, ice blue)

### 4. `fx_ice_patch` : a patch of ice (LIGHT)

In the game: where the penguin's cannon shot or his snow globe bursts, a patch of ice stays for
three seconds and slows every bug on it. Today: `TODAY_ice_patch.png` (two flat discs).

What to paint: a round sheet of ice seen from straight above, about **880 across**, centred.

- A frozen surface with pale cracks running out from the middle, like a cracked frozen pond.
  Frost feathers growing outward round the rim. A few sparkles.
- The rim is frost that feathers out into black, uneven like the edge of a snowflake. No clean
  circle, no outline.
- White and pale ice blue. **Calm and not too bright**: the bugs fly over it. Brightest in the
  cracks and the rim crystals; the flat ice between them stays dim.
- One picture is enough: ice does not flicker.

The game grows it quickly, holds it, fades it out, and turns it very slowly.

### 5. `fx_bug_chilled` : frost on a slowed bug (LIGHT)

In the game: a bug slowed by ice. Today: a few flat white spikes (`TODAY_chilled_bugs.png`).

What to paint: a **ring of frost** seen from above, about **860 across**, centred.

- **The MIDDLE is left black**, about 55% of its width, so the bug shows through.
- The ring is made of ice crystals and short icicle spikes pointing outward, all different
  lengths, with frost dust between them.
- White and ice blue.

The game lays it over the bug. The slower the bug, the brighter the frost.

### 6. `fx_bug_frozen` : a bug frozen solid (LIGHT)

In the game: a bug frozen solid for a few seconds. Today: a ring of flat spikes and a faint
circle (`TODAY_frozen_bugs.png`).

What to paint: a **block of clear ice** seen from above, big enough to hold a bug: a rough,
chunky crystal about **860 across**, roughly round, with flat faces like a rough-cut gem.

- This is LIGHT, so paint only what catches the light: bright white edges where the faces meet,
  a few strong glints, a pale blue haze inside.
- Between them it stays dark, so the bug is seen INSIDE the ice. Think of an ice cube with
  something frozen in it, lit from above.
- A crust of short spikes round the outside.

The game lays it over the frozen bug. When the ice breaks, your `STYLE_ice_burst.webp` plays.

## WHITE pictures (the game colours them for each hero)

Please paint these four in **white and pale grey only**. No blue, no orange, no colour at all.

### 7. `fx_beam` : a held beam (STRIP, WHITE)

In the game: every five seconds a hero with Railshot holds a beam for a second: a column of
light from his gun to the top of the screen that burns every bug in it. Today: three flat boxes
(`TODAY_rail_beam.png`).

What to paint: a beam running straight up the MIDDLE of the picture from the bottom edge to the
top edge, like your `STYLE_beam_strip.webp` but white.

- About **260 wide** in all. A white-hot core line about 50 wide. A soft pale glow round it that
  fades to black at the sides. Two or three thin bright threads twisting along it. Small flecks
  of light travelling in it.
- It must **LOOP**: the top edge joins the bottom edge with no seam. Even all the way up, no
  start and no end.

The game repeats it up the screen, slides it fast, and makes it swell and thin.

### 8. `fx_beam_flare` : where the beam leaves the gun (WHITE)

What to paint: a bright round flare seen from above, about **700 across**, centred. A white-hot
centre, short thick rays in every direction (uneven lengths), and a soft halo fading to black.

The game puts it on the gun's mouth while the beam fires and pulses it. A small one also shows
where the beam hits a bug.

### 9. `fx_arc_bolts` : four lightning bolts (four on one picture, WHITE)

In the game: lightning jumps from bug to bug all the time. Today it is a thin jagged line
(`TODAY_lightning_arcs.png`).

What to paint: four different lightning bolts, laid out like your `STYLE_four_on_one.webp`: the
picture cut into four equal squares (2 across, 2 down), one bolt in each.

- Each bolt runs from **the MIDDLE OF THE TOP EDGE of its square to the MIDDLE OF THE BOTTOM EDGE
  of its square**. It must start and end exactly at those two points: the game stretches a bolt
  between two bugs, so the two ends must be where it expects them.
- Jagged, with one or two short side branches. Each of the four a different shape.
- A white core with a very pale glow. It stays inside its own square; no branch may cross into
  the next square.

For every jump the game picks one of the four, stretches it between the two bugs, colours it
(blue-white, green or gold) and shows it for a fifth of a second.

### 10. `fx_burst_ring` : the big burst ring (WHITE)

In the game: the burst for every big moment. It plays when a hero uses his big move, when the
base fires its pulse, when the shield breaks. The game uses an older ring of yours
(`STYLE_burst_ring_old.png`). It is lovely, but it is small, it is tilted like an oval, and its
rays run off the top and the bottom of the picture: when the game draws it big you can see the
straight edge where the picture stops. Look at the top and the bottom of the burst in
`TODAY_burst_cut_off.png`.

What to paint: a new one, seen from **STRAIGHT ABOVE**.

- A perfect circle of white-hot light (a circle, not a tilted oval), about **560 across**,
  centred, with rays and sparks shooting outward from it in every direction and a few inward. The
  middle is darker.
- **Even the longest rays stop before the edge.** Black space all round; the whole burst fills
  about 85% of the picture. Nothing touches the edge.
- Crisp and detailed: the game shows it from tiny up to almost the full width of the screen.

The game grows it, fades it and colours it.

## FLAK

### 11. `fx_flak_wall` : a wall of flak (STRIP)

In the game: every eight seconds a wall of flak hangs in the air above the hero for a few
seconds. Bugs that fly through it are hurt and slowed. Today: a thin orange line with dots
(`TODAY_flak_wall.png`).

What to paint: a band of anti-aircraft fire: dozens of small explosions packed together. It runs
straight up the MIDDLE of the picture from the bottom edge to the top edge.

- About **300 wide**. Small round bursts overlapping each other: white-yellow hearts, orange
  bodies, dark red edges. Sparks and tiny glowing fragments between them.
- Lumpy, uneven sides that fade to black.
- It must **LOOP** (the top edge joins the bottom edge), and it is even all the way up: about as
  many bursts at the top as at the bottom.
- Fire and sparks only. No grey smoke.

The game turns it on its SIDE (a wall lying across the screen), scrolls it slowly and pops a few
extra bursts along it.

## Common mistakes to avoid

- **A fire seen from the side**: a campfire with its flames pointing to the top of the picture.
  Pictures 1 and 3 are seen from above: the tongues go outward all round.
- A hard outline, a ring or a plate under the fire or the ice.
- Grey or black smoke.
- A strip that does not loop: one that gets wider or narrower, has a bright blob at one end, or
  whose top does not match its bottom.
- The four frames at different sizes, or in different places in their squares, or one frame
  leaking into the next square.
- Colour in a WHITE picture.
- Anything that touches the edge of the picture (a strip may touch only the top and the bottom).
- Too bright all over. Pictures 1, 2 and 4 lie UNDER the bugs for seconds: a small bright heart,
  the rest calm.
- A lightning bolt that does not start at the middle of the top of its square and end at the
  middle of the bottom.

## What to send

Eleven files as `.webp`, exactly these names, into `art_src/fx/`:
`fx_fire_patch`, `fx_fire_trail`, `fx_bug_burning`, `fx_ice_patch`, `fx_bug_chilled`,
`fx_bug_frozen`, `fx_beam`, `fx_beam_flare`, `fx_arc_bolts`, `fx_burst_ring`, `fx_flak_wall`.

If you can only do a few first, send picture 1 (the fire patch) and picture 2 (the fire trail)
as a style check, and I will tell you how they look in the game before you paint the rest.

If your tool cannot keep four frames the same on one picture, paint them as four separate
pictures instead (`fx_fire_patch_1`, `fx_fire_patch_2`, `fx_fire_patch_3`, `fx_fire_patch_4`, and
the same for `fx_bug_burning`), each fire in the middle of its own 1024 x 1024 picture and all
four the same size. That works just as well.

If one comes out at another size or a little off-centre but looks good, send it anyway and tell
me. I cannot fix one painted from the wrong angle.

Thank you, Luna!
