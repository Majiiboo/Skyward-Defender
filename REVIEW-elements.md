# The elements: what they do today, what was measured, what was fixed, what could come next

2026-11-30, branch `worktree-agent-af6239d34732a8035`. Written for Rudy; the code names are there for the next
builder.

## The short version

- The rule itself is simple and it WORKS: every planet's bugs are weak to one element (your hero hits 35%
  harder) and resist one (25% softer). Measured with the same hero, same kit, same stage, only the rule
  changed: see section 2. Bringing the right hero is worth about as much as being several stages stronger;
  bringing the wrong one turns a safe stage into one you can lose.
- Every element also has its own EFFECT on a bug (ice slows and freezes, fire burns, dark marks, electric
  arcs, energy builds up, void drains). All of them really land (tested for all twelve heroes with all four
  weapons, section 2). Two of the six showed nothing on the bug: FIXED (section 3).
- The table had one fault: Ice was resisted on two planets and Energy on none. FIXED, Rudy to confirm.
- Fire had one real bug: the fire of Ember's card and of burning ground took 5% of a BOSS's health every
  second, the same as from a small bug. FIXED and measured.
- The Elements sheet now answers "which hero do I bring" with faces, not a table (section 4).
- Five deeper ideas, ranked, at the end. None built.

---

## 1. The map: everything an element does today

### The six, side by side

| Element (code id) | Colour | Heroes | Planet WEAK to it (+35%) | Planet that RESISTS it (-25%) | Essence | Drone body |
|---|---|---|---|---|---|---|
| Energy (`ion`) | cyan | Rook, Orbit | 6 Sentinel World | 5 Plasma Storm (new, was nobody) | Energy Spark | Scout |
| Electric (`scavenger`) | green | Sparks, Patch | 2 Scrap Belt | 4 Crystal World | Arc Charge | Spark Bot |
| Ice (`frost`) | pale blue | Cpt. Frost, Tundra | 3 Magma World | 1 Hive World (was also planet 5) | Frost Core | Warden |
| Void (`void`) | purple | Hollow, Inkwell | 4 Crystal World | 2 Scrap Belt | Void Fragment | Wisp |
| Dark (`nightmare`) | red | Nyx, Mirage | 5 Plasma Storm | 6 Sentinel World | Dark Ember | Night Bat |
| Fire (`solar`) | gold-orange | Ember, Blaze | 1 Hive World | 3 Magma World | Solar Flare | Striker |

Where the rule lives: `Heroes.FAMILIES`, `WEAK_MULT 1.35`, `RESIST_MULT 0.75`, `Heroes.element_mult(el, stage)`.
The fight reads it once at the start (`battle._elem_mult` for the hero, `_drone_mult` for the drone: the drone
has its OWN element, from its body). It multiplies every hero hit: bolts, the ability, evolutions, the aura,
Specialty weapons, ghost-flame. In an Expedition the weakness comes from the family the run rolled for that
stop (`Runs.content_stage`), not from a planet.

What the player sees of it in a fight: the damage numbers. Orange = advantage, grey = resisted, white =
neither (`battle._dmg_col`). Nothing else, and no words (as agreed: no new text on the fight screen).

### What each element does to a bug (the first hero of each)

| Element | Rifle stream | Twin pistols, every 3rd | Signature ring (evolution) | Shows on the bug as |
|---|---|---|---|---|
| Ice | slows 15% for 1.5 s (more with his chill passive, cap 50%); later shape: every 16th bolt freezes 0.9 s | chills its bug | slows 40% inside the ring | icy blue tint + frost ring (Luna); a frozen bug sits in a block of ice |
| Fire | a light burn: 2% of its health a second for 1.2 s (0.4% on a boss) | sets its bug burning | burns 4% a second (0.5% boss) | red-orange tint + flames (Luna) |
| Dark | every 12th bolt marks the bug 0.4 s: every hit on a marked bug is a crit | marks 0.7 s | marks everything inside | a red reticle turning on the bug (Luna) |
| Electric | every 6th bolt arcs to a second bug at half damage | arcs to a second bug | zaps the nearest bug at x1.2 of a shot | a lightning line between the two bugs |
| Energy | builds up: +5% a hit while it stays on one bug, six steps (+30%) | a sure critical hit | hurts everything inside for 0.35 of a shot | WAS NOTHING. Now: a thin ring closes round the bug as the beam builds |
| Void | drains: every hit gives him 0.06% of his health back | heals him 0.4% | drains (0.15 of a shot) and heals 0.4% a bug | WAS NOTHING. Now: motes run from the bug to the hero |

Other places the element decides something:

- Pistol and launcher: the LOOK of the shot only (ice pellets, embers, sparks, needles, blades; Luna's shot
  pictures are painted for all six first heroes), plus one thing for Void: its big shot pulls bugs 16 px in.
- Lv.30 weapon capstones (`WeaponSteps.CAPSTONE`): four per element, all six elements filled, all twelve
  heroes filled. Ice: Shatter, Blizzard, Frostbite (+25% on slowed bugs), Ice field. Fire: Flare, Wildfire,
  Scorch (+25% on burning bugs), Lava pool. Dark: Execution, Flurry, Dread (marked bugs slowed), Terror.
  Electric: Static, Overvolt, Chain lightning, Charged ground. Energy: Prism, Crossfire, Burn through,
  Aftershock. Void: Splinter, Hunger, Devour, Singularity.
- Hero cards (one each, twelve of twelve), abilities (twelve of twelve), Specialty weapons (twelve of twelve),
  signature evolutions and rings (twelve of twelve), weapon names (twelve of twelve).
- Bonds (`battle._bond_flavour`): a shot a bond fires carries the hero's element: ice chills, fire burns,
  electric arcs, dark marks 0.7 s, void heals 0.3%, energy hits 20% harder.
- Chips any hero can fit that borrow an element's effect: Cryo (slow 30%), Incendiary (burn), Arc, Tracer
  (mark 1.5 s), Leech (heal 1%).
- Materials: one essence per element. A boss stage, an Elite win and a bounty pay the essence of the
  element that planet is WEAK to (so you farm an essence where its hero shines). Essences pay for hero
  steps, weapon levels from 25 and a few hero prices.
- Element Trials (Modes): one ladder of five per element, needs a hero of that element, pays that hero's
  shards. Shards on boss stages go to the hero of the planet's weakness (the one on duty if he matches).
- Talent map: essences in a fixed six-element cycle from star 21.
- NOT touched by elements at all: the base and its buildings, the Core Pulse, enemy shots, planet hazards.
  The bugs themselves have no element; only the PLANET has a weakness.

### The second six (Orbit, Patch, Tundra, Inkwell, Mirage, Blaze)

Checked every per-hero and per-element table in the code for them: `Heroes.ROSTER / PASSIVES / ABILITIES /
ABILITY_UPS`, `Arsenal.SETS / SPECIALS`, `Shots.HERO / HERO_STYLE`, `WeaponSteps.CAPSTONE / FORMS_BY_ELEMENT`,
`Cards` hero cards and signatures, `GearData.HERO_WEAPONS`, the fight's own tables. Nothing is missing: the
builder who added them filled all of them. They take the element's MULTIPLIER, colour family, essence, trial
and bond flavour from their element, but each fires his own way, on purpose:

| Hero | Element | What his shots do instead of the element's usual effect |
|---|---|---|
| Orbit | Energy | a thin ray whose hits crit more the longer it stays on a bug (same build-up idea as Rook; shares the new ring) |
| Patch | Electric | nuts, bolts and gears that bounce and knock coins out. Nothing electric about him except the bond arc |
| Tundra | Ice | a short blizzard that slows hard, icicles that freeze. The most "on element" of the six |
| Inkwell | Void | ink: a coated bug is slowed and takes 15% more damage. No drain |
| Mirage | Dark | ghost-flame: a bug keeps burning for a second after the ribbon leaves it. No mark |
| Blaze | Fire | heat that is far stronger up close; burns only with a later weapon shape |

So "Electric" means lightning for Sparks and junk for Patch; "Dark" means marks for Nyx and ghost-fire for
Mirage. That is a design choice already made ("I don't want them to have the same firing style") and it is
fine, as long as nobody expects the element to promise an effect. It promises a weakness, a colour and an
essence.

### Where the six are NOT treated alike (found)

1. FIXED. Ice was resisted on two planets (1 and 5), Energy on none. Now Plasma Storm resists Energy.
2. FIXED. Energy's build-up and Void's drain showed nothing on the bug.
3. FIXED. Fire from Ember's card (Afterburn), from fire spreading and from burning ground took 5% of a
   boss's health a second; every other fire in the game is cut to about a fifth on a boss.
4. FIXED. Burn damage ignored the element rule (it is a share of the bug's health), yet its numbers were
   coloured as if it obeyed. It obeys now: a resisted fire hero burns 25% softer, an advantaged one 35% harder.
5. NOT fixed, by design or outside my files:
   - A slow from ANY source looks like ice (ink, the void beam's later shape, Dread, the Shock chip's stun
     shows a block of ice). Reads fine for ice, odd for an electric stun. A tint by source would fix it.
   - The wingmate's ability hits with the DUTY hero's element, not the wingmate's own (`_ult_hit`). A Frost
     wingmate on Magma World gets no advantage unless the hero on duty is Ice too.
   - Nyx's hero card is called Marked Prey but marks nothing (it is crit rate and crit damage).
   - `cards.gd` "desc" of Deep Freeze still says 20% a level; the real number (and the text on the pick) is 12%.
   - Names that collide: the Fire essence is "Solar Flare" and Blaze's Specialty weapon is also "Solar Flare";
     the Dark essence is "Dark Ember" while Ember is the Fire hero. Suggest "Sunburst" for Blaze's weapon and
     "Dark Shard" for the essence (materials.gd, arsenal.gd: not my files).
   - "Energy" and "Electric" sound alike. The icons and colours differ (cyan bolt, green spark), but a new
     player will mix the words up. Worth a rename one day ("Light"?). Rudy decides.
   - In an Expedition the map does not show which element a stop is weak to (`run_map.gd` never asks).
   - The drone's element is real (its shots get the planet rule) but is only shown on the Drone page.
   - Bugs of an old family that turn up on a later planet take that PLANET's weakness, not their own
     family's. Simple, but it means "Hive insects are weak to Fire" is only true on Hive World.

RESULTS_PLACEHOLDER
