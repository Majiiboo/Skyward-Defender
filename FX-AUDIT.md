# FX audit: which effects in the fight are still drawn by code (dev369)

Rudy asked: the fire that leaves "a platform of fire across the screen" looks flat next to Luna's
art; find every effect like it and get renders made. This is the list.

How it was done: every draw call in `battle.gd`, `backdrop.gd`, `enemy_rig.gd`, `hero_fight.gd`
and `pilot_rig_view.gd` was read, then each effect was forced on in the REAL fight (a side save
folder, never the real save) and looked at in a screenshot. No game code was changed.

## The short answer

- **53 things looked at.** 8 already use Luna's pictures. **45 are drawn by code** with plain
  circles, lines, boxes and triangles.
- Of those 45: **27 should become renders**, 3 can be fixed in code with pictures Luna already
  made, 15 are fine as they are (thin lines, small marks, the HUD).
- One of Luna's own pictures needs redoing too: the big burst ring is small and cut off at its
  top and bottom edges.
- That comes to **33 new pictures in two packs**: `LUNA-BRIEF-fx-pack-1.md` (11 pictures, the
  ones seen all the time: fire, ice, the beam, the wall, lightning, the burst) and
  `LUNA-BRIEF-fx-pack-2.md` (22 pictures, the rest). The folders to send are on the Desktop:
  `Luna fx pack 1` and `Luna fx pack 2`.
- **The five that look worst:** the burning patches, the Afterburner's burning wake, the Railshot
  beam, the Flak Wall, and the lava pool / ice field discs. The picture
  `TODAY_fire_next_to_your_fire_stream.png` (in `Luna fx pack 1`) shows the problem in one look:
  Luna's fire stream beside the code's fire patches.

Priority: **1** = seen all the time and looks worst, **2** = seen often, **3** = rare or small.

## Every effect

### Fire and ice

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 1 | Burning patch (Ember's Firestorm; a burning bug that dies) | A flat orange oval with six triangle flames | Replace | 1 |
| 2 | Burning wake (Afterburner evolution) | A chain of see-through orange discs | Replace | 1 |
| 3 | Lava pool (the fire cannon's Lv.30 chip) | A flat disc with a thin ring; reads brown, not lava | Replace | 1 |
| 4 | Ice patch (the ice cannon's Lv.30 chip, the Snow Globe) | A flat blue disc with a thin ring and five small flakes | Replace | 1 |
| 5 | Slow fields of the energy and electric cannons | The same flat disc in their colour | Replace | 2 |
| 6 | Bugs on fire | A red tint and four flat triangle flames about 10 px tall | Replace | 1 |
| 7 | Chilled (slowed) bugs | A blue tint and a few flat white spikes | Replace | 1 |
| 8 | Frozen or stunned bugs (also what the Core Pulse does) | A ring of flat white spikes and a faint circle | Replace | 1 |
| 9 | Marked bugs (every hit on them is a crit) | **Nothing at all is drawn** | New picture | 2 |

### Evolutions and cards

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 10 | Railshot's held beam | Three flat boxes from the gun to the top of the screen and a white disc | Replace | 1 |
| 11 | Flak Wall | A thin orange line, a faint band and popping dots | Replace | 1 |
| 12 | Thunder Lance rods | A gold pin with a ball on the bug (the big reach ring is a thin line: fine) | Replace the rod | 2 |
| 13 | Hunter Swarm's latched hunters | Gold dots 9 px wide with a short tail: hard to see at all | Replace | 2 |
| 14 | The hero's signature aura | A thin ring, six short arcs and a faint disc | Replace | 2 |
| 15 | Guardian Wing's two wingmen | A flat pale-gold disc behind each drone that washes it out | Fix in code | 2 |
| 16 | Storm Volley's fan, Prism split, Cluster shards, card shots | Luna's shot pictures | Already Luna | - |
| 17 | Overdrive meter, magnet ring, hot muzzle, Aegis rim | A small bar, a faint ring, a small dot, a soft outline | Fine | - |

### Lightning and bursts

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 18 | Lightning arcs (Chain Spark, Sparks' Overload, Tesla Coil, rods, hunters jumping, healer bugs, bonds) | A jagged line 2 px wide with a white line inside | Replace | 1 |
| 19 | The big burst ring (abilities, Core Pulse, emergency shield, hazards landing, bonds: 34 places) | Luna's picture, but small (256 px) and its glow runs past the top and bottom edges of the picture, so a hard straight edge shows when it is drawn big | Redo the picture | 1 |
| 20 | Small sparks and thin rings on a hit | Dots 4 px wide and one thin ring | Fine (tiny) | 3 |
| 21 | Hit splashes, muzzle flashes | Luna's pictures | Already Luna | - |

### The base

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 22 | The shield dome's body, its flash when hit, the Core Pulse wall | A very faint honeycomb of lines, a faint fill, a white outline | Replace (one shell picture) | 2 |
| 23 | The shield and hull meter arcs on the dome | Thin bright arcs that shorten | Fine (they are meters) | - |
| 24 | Core Pulse button ring, gold ring on a pod, evolution rings, pod flash, link lines, beads on the arms | Thin lines over Luna's base | Fine | - |
| 25 | Arc Tether line | A thin gold line | Fine | - |
| 26 | Coolant Vent | A thin dashed line and drifting specks | Replace (a mist) | 3 |
| 27 | Soft lights (under the guard drone, round an arriving boss) | Soft stacked discs | Fine | - |

### Warnings

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 28 | Runner lane | A flat gold band down the screen with dashes and two chevrons | Replace | 2 |
| 29 | The runner's speed streaks | Three straight gold lines and a chevron | Replace | 2 |
| 30 | Planet hazard: the warning circle | A faint disc, two rings, four ticks | Fine (a clear warning) | - |
| 31 | Planet hazard: the landing (falling scrap, eruption, shard rain, lightning, targeting laser) | The same burst ring in five colours: nothing falls, erupts or fires | Replace (five pictures) | 2 |
| 32 | Diver lock-on line, Spitter ring, Hive Mother's mouth warning, boss weak-point reticle | Thin lines and small rings | Fine | - |
| 33 | Hive Mother's hatching burst | Eight purple lines and a disc | Fix in code | 3 |
| 34 | Glows on the machine bosses (Queen, Smelter, Caldera) | Flat pulsing discs | Fix in code | 3 |

### Enemy shots and one enemy

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 35 | Hive Mother's goo | A magenta disc with a white rim and a dark stub behind it | Replace | 2 |
| 36 | Her poison glob | A green disc with a ring | Replace | 2 |
| 37 | Lava glob (Spitfire) | An orange disc | Replace | 2 |
| 38 | Rivet (Rivet Gun) | A thin line | Replace | 2 |
| 39 | Spore pod (an ENEMY, still drawn in code) | Three purple discs | Replace | 2 |
| 40 | Spitter's goo | Luna's picture | Already Luna | - |

### Bug variants

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 41 | Armoured bug | Flat grey bands across its back, like bandages | Replace | 2 |
| 42 | Shielded bug | A flat disc with honeycomb lines and a rim | Replace | 2 |
| 43 | Booster's chevrons and links, healer's cross | Small flat marks above the bug | Fine (small marks) | 3 |

### On the hero, pickups, the rest

| # | Effect | How it is drawn today | Verdict | Pri |
|---|---|---|---|---|
| 44 | Poison haze on the hero | A faint green disc, a ring, four bubbles | Fine (rare) | 3 |
| 45 | Guard drone's bubble and block flash, Medic's line, drone beams | Thin lines | Fine | - |
| 46 | The hero's shadow | A faint disc | Fine | - |
| 47 | Gems and coins | Luna's pictures, with a short streak and glitter lines | Already Luna | - |
| 48 | Part pickups | A dark disc and a thin ring round Luna's icon | Fine | - |
| 49 | Bugs breaking into chunks | Luna's chunks | Already Luna | - |
| 50 | Supply crate | Luna's chest, a faint disc, a health line | Already Luna | - |
| 51 | Health bars, boss bar, damage numbers, red edge when hurt, the buttons | HUD | Fine | - |
| 52 | The six Specialty weapons | Luna's pictures, with thin reach rings | Already Luna | - |
| 53 | Twinkling stars and the shooting star | Dots and lines over Luna's skies | Fine | - |

## Things that look wrong for a reason art will not fix (for the lead, in code)

1. **The drone's bolt is drawn as a fat blob, and at high levels as a smear across the screen.**
   In `_draw_fx` the plain-bolt path sizes a bolt by `bw = 1 + (damage_mult - 1) * 1.6` with no
   limit, and its thickness grows with `bw` twice. The limit added for the hero's own shots
   (`minf(bw, 2.0)` in the `Shots.draw` call) never reaches this path, which the drone's bolts
   still use. Seen: at `damage_mult` 2.9 (hero Lv.8) the bolt is wider than it is long; with a
   hero and weapon at Lv.30 it is a yellow streak half the screen wide, every time the drone
   fires. The same path also tints the drone's bolt in the HERO's colour, though a drone has an
   element of its own.
2. **Marked bugs show nothing.** `mark_t` is set in a dozen places (Nyx's Execute and her
   passive, the Radar's Target Lock, the Hunter Net bond, the Mark chip, the Radar-shaped Core
   Pulse) and is never drawn. The player cannot see which bugs take crits. Pack 2 has a mark
   picture; until then Luna's `spec_mark` at 30 px would do.
3. **The burst ring is cut off.** `fx/nova.png` is 256 x 163 and its rays and glow run past the
   top and bottom edges of the picture (the edge pixels are still half bright). The big uses
   (Whiteout at 720 px, the Core Pulse at 830 px, the emergency shield) show a hard straight edge
   above and below, and the picture is blurry at that size. Pack 1 has a clean, bigger one; until
   then, keep it under about 300 px.
4. **Bugs on fire can hardly be seen.** The flames are about 10 px tall and orange on orange
   bugs. On the Magma bugs they vanish. Bigger, and the new picture.
5. **Latched hunters can hardly be seen.** 9 px gold dots. Bigger, and the new picture.
6. **The wingmen sit on flat gold discs** that hide the drone art. The base's guard drone already
   uses a soft light (`Backdrop.soft_glow`); the wingmen can use the same.
7. **All five planet hazards land the same way.** The names promise scrap, an eruption, shards,
   lightning and a laser; the screen shows one burst in five colours. Pack 2 has the five.
8. **Enemy shots drag a dark square stub.** The wide see-through line behind the goo, poison and
   lava globs reads as a small dark flag. It goes away with the new shot pictures (drop the line).
9. **The Flak Wall is drawn 18 px thick but hurts over about 40 px.** Draw the new strip at the
   real size.
10. Three small swaps that need no new art: the Hive Mother's hatching burst can use Luna's
    `pop` or `crush` picture; the flat glow discs on the Queen, Smelter and Caldera can use
    `soft_glow`; the 4 px hit sparks can use her `spark` picture or the hero's `bit` pieces.
11. Not an effect, seen while reading: in `_read_save` the line `DevTools.on = ...` stands after
    a `return` and never runs.

## How the new pictures go in (for the lead)

- Every picture is a kind the game already animates: a light picture on black (the cutters turn
  brightness into see-through, as `tools/cut_special.gd` does), a solid object keyed off black,
  a strip that repeats (drawn like `spec_beam`, or along a path like the stream in
  `Shots._strip`), or four pieces on one picture (cut like the `bits`).
- Fire and ice on the ground must sit UNDER the bugs. They can be drawn where
  `_draw_fire_patches` and `_draw_patches` draw now (the cut pictures have see-through, so the
  normal layer works), or on a second light layer placed under the bugs for more glow.
- The burning wake is already a list of points, so it can be a ribbon of the new `fx_fire_trail`
  strip (the stream's ribbon code), which will look far better than discs in a row. The fire
  patch is also painted to overlap itself, as a fallback.
- Elements: nothing needs six painted versions. Fire and ice are painted in their own colours
  (a burn is always fire and a freeze is always ice, whichever hero causes it). Everything that
  belongs to "whoever is the hero" (beam, flare, burst ring, lightning, aura, slow field, mark,
  dome) is painted WHITE and tinted with the hero's element colour in code; white light tints
  cleanly, a coloured picture does not.
- Suggested home for the source files: `art_src/fx/`, cut to `fx/ground/`, `fx/status/` and so on
  by a new `tools/cut_fx.gd`.
