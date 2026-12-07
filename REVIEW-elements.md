# 7 Dec: no more "weak here", a simple element sheet, and a Field Guide

2026-12-07, Rudy's phone notes (Home, notes 4 and 5) and SETTLED-2026-12-07.md. Branch of the "elements" builder.
The older review (30 Nov) follows below, unchanged.

## What changed, in plain words
- **No hero is "weak" anywhere any more.** Before: on one planet per element your hero did 10% less damage (x0.9)
  and the game said so in red ("WEAK HERE", "Weak vs", a red edge, grey damage numbers). Now an element is either a
  bonus (x1.2, "Strong here", green) or plain (x1.0, "No bonus"). Your favourite hero is never taxed. In numbers: a
  hero on the planet that used to resist him now hits about 11% harder there than before (0.9 -> 1.0).
  Code: `Heroes.RESIST_MULT` is 1.0 and `Heroes.element_mult` no longer reads it, so every fight path in battle.gd
  turns neutral with no fight edits.
- **Home's element pill** (beside "STAGE 26 · MAGMA WORLD") opens ONE simple screen. Before: two tabs, a green and a
  red box with "More damage" / "Less damage", and an "All planets" grid. Now: the planet's painted horizon with its
  name, one green STRONG HERE box (the element and its heroes' faces, "None owned yet" when you have neither), the
  hero on duty with STRONG HERE or NO BONUS, and two buttons: **Field Guide ›** and Close. The pill's edge is green
  when your hero is strong here, no edge otherwise (the red edge is gone).
- **The Field Guide** (new, `field_guide.gd`): in Home's menu between What's New and Settings. Two tabs:
  - *Planets*: one row a planet: a crop of Luna's planet painting, its name ("Planet 4" until you get there, no
    spoilers), its stages, three of its enemies' faces (dark silhouettes until reached), and its strong element as a
    green chip. The planet you are on is ringed. One short line under the list: "Strong here: a small bonus. Any
    levelled hero wins."
  - *Elements*: the six elements: what each is strong against, its essence (tap: where it drops) and its heroes.
  - The first-time commander tour about elements now plays here (it opens on the Elements tab the first time).
- **Hero page / Weapon page**: the element sheet says only "Strong vs <enemy kind>" (the "Weak vs" line is gone);
  its "All elements ›" opens the Field Guide on its Elements tab. The Weapon page shows its pill only when the hero
  is strong on the selected stage (the red "Weak here" pill is gone). The Forge's Elements button opens the Field
  Guide too.
- **Words**: the tour line "takes more from one element, less from another" -> "takes more from one element"; the
  Home goal "Scrap Belt is weak to Sparks: fly him" -> "Sparks is strong on Scrap Belt: fly him"; the gift-hero moment
  "The machines of Scrap Belt are weak to him" -> "He is strong on Scrap Belt"; Home's info text drops "Resists".

## Checked
- SMOKE: every check passes except ONE that already failed before this work and has nothing to do with elements:
  "the same day, a clean win: steps 2 and 3 only, the streak stays" (Today's Mission). It expects "alloy" in the
  reward, the game now pays "barrel" (the scrap economy change). Left for whoever owns that area.
- A new smoke block "ELEMENTS 7 DEC" (tools/dev/smoke.gd, end of the file): no element below x1.0 on any planet, no
  WEAK HERE / Weak vs / More-Less damage / red anywhere in the element sheets or the Weapon page, no grey damage
  numbers, the simple sheet has no tabs and names the planet, the Field Guide lists six planets (each with its green
  element, enemy faces and painting) and six elements, the menu entry exists, "All elements" opens the Field Guide.
- Pictures looked at (480x960): the simple sheet on Magma World, the Field Guide's Planets tab and its Elements tab
  with the first-time tour, the hero page's element sheet, the Weapon page (no pill on a plain planet), the Home menu.

## NOT checked
- On a phone. Not played in a real fight by hand (the fight change is one number; nothing in battle.gd but the grey
  damage colour changed).
- Balance: the old resisted planets get about +11% damage for that element. Not measured; balance is deferred to the
  big pass anyway. tools/dev/elements_sim.gd SIM_ELEM=resist now plays the same as neutral.
- The enemy list sheet on Home still has its "Bring [element]" line (ElementsChart.bring_row): that note (7) belongs to
  the Home builder; bring_row still works and no longer can say WEAK HERE.
- `Heroes.FAMILIES[..].resist` is still in the data, unused (a tool still names it). Safe to delete later.

## Art
No new art needed. The Field Guide crops Luna's existing planet paintings (skies/<planet>_planet.webp).

## Review (7 Dec, branch review-elements)
- **Checked:** the diff against SETTLED-2026-12-07.md (Home notes 4-5): x0.9 is gone from every fight path (battle.gd
  reads only Heroes.element_mult; the drone too), no red / weak / "More damage" left in the element sheets, the
  Weapon page or Home's pill; no code still calls the removed ElementsChart.RED, planet_resisting or _fill_planet;
  Back paths (simple sheet -> Field Guide -> Close, hero sheet -> All elements, Forge -> Elements) all land on a
  sheet that closes back to the page. No save changes (the "elements" tour id is the same, so old players who saw it
  do not see it again). One gold button rule: the new sheets have none. No fight-screen text added.
- **Looked at** (480x960, captures_review/rv_elements/): the simple sheet on Magma World (no bonus) and Sentinel World
  (Rook strong), Home with the green-edged pill, the Field Guide's Planets tab at stage 26 and 55, its Elements tab,
  the first-time tour, the hero element sheet, the Weapon page, the Home menu. No overlaps, cut text or off-screen
  parts.
- **Fixed:**
  - The Field Guide's foot line had an empty green square before "Strong here: ..." that read as a checkbox; the words
    "Strong here:" are green instead.
  - The first-time tour could start on the Planets tab if it was tapped within 0.45 s (it now waits for the Elements
    list).
  - Hero chip "Planet Hunter" said "planets weak to his element": now "+10% damage where his element is strong".
  - The one smoke failure (Today's Mission "the same day, a clean win") was a real slip in promotion.gd: daily_finish
    paid the middle step by the REAL weekday, not the day it was settling (`d`). It now passes `d` on. In the game
    `d` is today, so players see no change; SMOKE OK again.
- **Still open:** Campaign planet boxes in stage_map.gd still say "weak to" (Modes note 7, the Modes builder's);
  Home's enemy list still has "Bring [element]" (Home note 7, the Home builder's); the dead non-CLEAN line in hub.gd
  _update_stage_label still writes "WEAK TO" (overwritten at once, never seen). Element Trials crossed a "resisting"
  planet on purpose (promotion.gd comment): that step is now plain, so the trials got a little easier; for the balance
  pass. Not on a phone.

---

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

### ONE WEAPON A HERO (the owner's change of 2026-11-30, being built by another builder)

Every hero keeps ONE weapon: Rook pistol, Sparks twins, Frost stream, Hollow launcher, Nyx rifle, Ember flame
stream, Orbit sniper, Patch launcher, Tundra cannon, Inkwell sprayer, Mirage pistol, Blaze twin blasters.
The tables above describe all four weapon classes as they are in the code today. What the change means for
the elements, from the test in section 2 (which effect lands with which weapon):

| Hero | His one weapon | Does his element's effect land with it today? |
|---|---|---|
| Frost | stream | YES: slows, later freezes |
| Ember | flame stream | YES: burns |
| Nyx | rifle | YES: marks |
| Sparks | twins | YES: arcs |
| Rook | pistol | NO. The energy build-up is on the rifle and the sure crit on the twins. His pistol does nothing "Energy" |
| Hollow | launcher | NO drain. Only the small pull of the black orb (not a status, shows nothing) |
| Orbit | sniper | yes IF the sniper is his focus ray (the build-up ring shows); his needle pistol has no effect |
| Patch | launcher | no status (it rolls and bursts): fine, he was never about the element |
| Tundra | cannon | YES: slows; the icicle ring |
| Inkwell | sprayer | YES if the sprayer is his ink jet (coat); his other weapons only slow |
| Mirage | pistol | NO: ghost-flame is on his twins and ribbon; the homing wisp pistol leaves nothing |
| Blaze | twin blasters | NO burn (10% of moments at best); burning was on his big shot |

So with one weapon each, two of the six ELEMENTS (Energy with Rook, Void with Hollow) and two more heroes
(Mirage, Blaze) lose their visible element effect unless the one-weapon builder moves it over. Suggested, for
that builder (not built here, it is their area): Rook's pistol builds up on one bug as his rifle did (the new
ring already draws for any shot that sets `e.ramp` and `e.ramp_at`); Hollow's blast drains each bug it catches
(set `e.drain_at`, the motes draw by themselves); Mirage's wisps leave ghost-flame; Blaze's every 3rd pair ignites.

---

## 2. Verified by running

### Advantage and resistance (does the rule change the result?)

Tool: `tools/dev/elements_sim.gd` (the ordinary fight simulator with the planet's weakness FORCED, so the
same hero with the same fair kit plays the same stage three ways). Human-style test player, MANUAL, 3 runs
a cell, stage 20 (a boss stage) and stage 38. 216 fights, each hero with the weapon he comes with. "Shield" =
the lowest the base shield got, average of the runs; "boss" = seconds the stage-20 boss fight lasted.

| Hero | Stage 20 ADVANTAGE | Stage 20 neither | Stage 20 RESISTED | Stage 38 adv. / neither / resisted |
|---|---|---|---|---|
| Rook | 3/3 won, shield 47%, boss 52 s | 3/3, 35%, 63 s | 2/3, 15%, 71 s | 3/3 58% · 3/3 15% · 2/3 18% |
| Sparks | 3/3, 55%, 56 s | 3/3, 17%, 80 s | 2/3, 6%, 115 s | 3/3 44% · 2/3 13% · 2/3 4% |
| Cpt. Frost | 3/3, 47%, 63 s | 3/3, 27%, 76 s | 3/3, 11%, 118 s | 3/3 16% · 2/3 19% · 1/3 0% |
| Hollow | 3/3, 68%, 66 s | 3/3, 46%, 76 s | 3/3, 41%, 83 s | 3/3 74% · 3/3 66% · 3/3 66% |
| Nyx | 3/3, 70%, 27 s | 3/3, 65%, 53 s | 3/3, 36%, 56 s | 3/3 68% · 3/3 81% · 3/3 64% |
| Ember (after the fire fix) | 3/3, 50%, 30 s | 3/3, 28%, 37 s | 2/3, 9%, 61 s | 3/3 69% · 3/3 36% · 2/3 18% |
| Orbit | 3/3, 56%, 41 s | 3/3, 44%, 44 s | 3/3, 59%, 63 s | 3/3 46% · 3/3 63% · 2/3 27% |
| Patch | 3/3, 66%, 67 s | 3/3, 32%, 102 s | 2/3, 16%, 111 s | 3/3 34% · 3/3 42% · 2/3 22% |
| Tundra | 3/3, 35%, 47 s | 3/3, 26%, 58 s | 1/3, 16%, 59 s | 3/3 61% · 3/3 20% · 2/3 0% |
| Inkwell | 3/3, 77%, 46 s | 3/3, 41%, 69 s | 3/3, 44%, 95 s | 3/3 79% · 3/3 21% · 3/3 37% |
| Mirage | 3/3, 79%, 43 s | 3/3, 72%, 43 s | 3/3, 56%, 67 s | 3/3 96% · 3/3 84% · 3/3 68% |
| Blaze | 3/3, 75%, 35 s | 3/3, 49%, 51 s | 3/3, 74%, 51 s | 3/3 73% · 3/3 74% · 3/3 59% |

All twelve together:

| | ADVANTAGE | neither | RESISTED |
|---|---|---|---|
| Fights won (of 72) | 72 | 70 | 58 |
| Stage 20: lowest shield, average | 60% | 40% | 32% |
| Stage 20: boss fight, average | 48 s | 63 s | 79 s |
| Stage 38: lowest shield, average | 60% | 44% | 32% |

Reading it: the rule is felt and it is the right size. With the advantage nobody lost a single fight and the
base kept about 60% of its shield; neutral is a normal, slightly tense stage; resisted costs one fight in
five and the boss takes two thirds longer than with the advantage. It never makes a stage impossible (a
strong hero like Mirage or Hollow still wins resisted), and it never makes one free. Three runs a cell is
noisy (Blaze and Orbit each show a cell out of order); the totals over twelve heroes are what to trust. No
change to 1.35 / 0.75 proposed.

### Does each element's effect land? (`tools/dev/elements_check.gd`)

The same simulator, watching the bugs for 45 seconds of stage 12 while one hero fires one weapon; the test
player takes only cards that put no status on a bug, passes every evolution and uses neither the ability nor
the Core Pulse, so what it sees comes from the WEAPON. All twelve heroes, four weapons, weapon Lv.1 and
Lv.30: 96 fights. Share of watched moments in which at least one bug carried the effect:

| Hero | Pistol | Twins | Rifle / stream | Launcher |
|---|---|---|---|---|
| Rook (Energy) | nothing | nothing on the bug (sure crits) | build-up 44% (8% at Lv.30) | nothing (a slow field at Lv.30) |
| Sparks (Electric) | arcs | arcs | arcs | few or no arcs (a slow field at Lv.30) |
| Frost (Ice) | slow 64% | slow 69% | slow 43-54%, freeze 7-13% | slow 23% |
| Hollow (Void) | nothing | drain / heal | drain 61% (31% at Lv.30, plus slow) | nothing |
| Nyx (Dark) | nothing | mark 51% | mark 7-10% | nothing seen |
| Ember (Fire) | nothing | burn 53% | burn 59% | burn 39% at Lv.30 only |
| Orbit | nothing | nothing | build-up 52% | slow field at Lv.30 |
| Patch | nothing | ricochets | nothing on the bug (coins) | nothing |
| Tundra | slow 50%, freeze 4% | slow 48-56% | slow 44-57% | slow 40-64% |
| Inkwell | slow 1-13% | slow 62% | slow 65%, coat 69% (blind at Lv.30) | slow 76-81% |
| Mirage | nothing | ghost-flame 52% | ghost-flame 54% | nothing |
| Blaze | nothing | burn 0-10% | nothing | burn 56% |

Every effect the game describes on the first six does land. Notes: (a) in a real fight Ember's pistol does
burn, but only because an Epic hero starts each fight with her Afterburn card; the pistol itself does nothing
"Fire". (b) Blaze's rifle shape "Furnace breath: up close the haze sets bugs alight" did not light a single
bug in two test fights; the test player may simply not fly close enough, so NOT CONFIRMED either way.
(c) Nyx's launcher capstone "bugs caught in the blast are marked 2 s" showed no mark at Lv.30 in one fight:
also NOT CONFIRMED. (d) The pattern that matters: the PISTOL carries no element effect for anyone but the
two ice heroes. See "one weapon a hero" above.

### The fire bug (found by the test above)

Ember starts every fight with Afterburn (her Epic step). Its fire took 5% of a bug's health a second, a boss
included: the stage-20 boss was down in 14 to 16 seconds whether the planet was weak to fire, neutral or
RESISTING it, against 50 to 80 seconds for most other heroes.

| Ember, stage 20 boss fight | ADVANTAGE | neither | RESISTED |
|---|---|---|---|
| before | 14 s | 16 s | 16 s |
| after (boss burn a fifth, fire obeys the planet rule) | 30 s | 37 s | 61 s |

After the fix she is still among the fastest boss killers with the advantage, level with Nyx (27 s), and no
longer ignores a planet that resists her. Stage wins before: 3/3, 3/3, 2/3 at stage 20 and 3/3 three times at
38; after: 3/3, 3/3, 2/3 and 3/3, 3/3, 2/3. Blaze's cells ran while this change went in and were not re-run.

---

## 3. What was fixed (all small; smoke OK)

- `heroes.gd` FAMILIES: Plasma Storm resists Energy (was Ice). Every element is now the weakness of one
  planet and resisted on one. RUDY: this makes Rook and Orbit 25% softer on planet 5 (stages 41-50) and the
  two ice heroes normal there. One word to turn back. `Heroes.TEST_FAMILY` is a test-only switch.
- `battle.gd` `_draw_elem_signs` (new, called beside the mark): the energy build-up ring and the void drain
  motes. Two lines set `e.drain_at`. No text.
- `battle.gd` fire: a boss burns at a fifth (four places that had no boss rule); the burn tick is multiplied
  by the planet rule like every other hit.
- `elements_chart.gd` rebuilt (section 4). `hub.gd`: the weakness pill gets a green or red edge for the hero
  on duty; the "This stage" sheet ends with one line "Bring Ice · Ember RESISTED".
- New test tools: `tools/dev/elements_sim.gd`, `tools/dev/elements_check.gd`.

NOT seen by eye: the new ring and motes in a running fight (they are drawn every frame the effect is on; no
capture was taken of a beam on a bug). Nothing here has been on a phone.

## 4. Readable for the player

Captured and looked at with a Magma World save (weak to Ice, resists Fire), Ember on duty, four heroes owned:

- Home: the small element pill beside "STAGE 26 · MAGMA WORLD" shows the Ice icon; it now has a RED edge
  because Ember is resisted there (green when the hero on duty is the one to bring, none otherwise).
- The Elements sheet (tap that pill): the planet's name, then two big rows. BRING: Ice, "Hits 35% harder
  here", the faces of Cpt. Frost (owned, bright) and Tundra (not owned, dim). LEAVE AT HOME: Fire, Ember and
  Blaze. Then "On duty: Ember RESISTED", then all six planets small with their two icons, the current one
  ringed. Before, it was six rows of chips and a list of names you had to cross-read.
- "This stage" sheet: ends with "Bring [Ice] · Ember RESISTED".
- Weapon page: the RESISTED chip beside ATK (unchanged, same words as the sheet).
- Heroes page: the element is an icon under the name, no verdict there (gear.gd is not my file; a small
  ADVANTAGE / RESISTED chip beside it would complete the set).

All of them agree. Only the Magma / Ember case was captured; the green edge, the "none owned yet" line and a
new player's sheet (Rook only, Hive World) were not looked at. Not done: tapping a hero's face on the sheet
to put him on duty (the natural next step: the sheet tells you whom to bring, one tap should bring him).

## 5. Five deeper ideas (not built), best value for the work first

How good games in this family make elements matter, in my own words: (1) the element is a KEY, not only a
number: an enemy guard or bar that the right element cracks, with a big visible payoff when it breaks;
(2) two different effects on one enemy set off something new, so a team of elements beats one; (3) each
effect has its own build-up rate and its own way of being cashed in, so "ice" plays differently from "fire"
rather than both being +35%. This game already has (3) in good shape. It has little of (1) and none of (2).

1. EFFECTS BITE HARDER WHERE THE PLANET IS WEAK (small work, clear gain). On a planet weak to Ice every slow
   lasts half again as long; on one that resists Ice it lasts half as long; the same for burn, mark, arc
   reach, drain. It reuses the table and every effect already built, and it makes the CHIPS matter (a Cryo
   chip on Magma World helps any hero). One multiplier where each status is set.
2. THE TEAM COUNTS: wingmate and drone (small work). Today only the hero on duty's element counts; the
   wingmate's ability even hits with the duty hero's element. Let the wingmate's ability use HIS element, and
   show three small element pips on the Elements sheet (hero, wingmate, drone) with their verdicts. Owning a
   second hero of the right element then helps even when he is not on duty.
3. CRACK THE BOSS (medium work, the biggest "moment"). Planet bosses already have a weak point that opens
   now and then (x2.5, gold reticle). Add a guard meter on the boss bar that only empties fast under the
   planet's weak element (slowly under anything else, hardly at all under the resisted one); when it empties
   the boss is stunned for 3 seconds with the weak point wide open. Bringing the right hero then changes HOW
   the boss fight goes, not only how long. No text needed: the meter and the existing reticle say it.
4. TWO EFFECTS MEET (medium to large work). A small fixed set of four, each with its own burst and no words:
   frozen + fire = the ice bursts and hurts the bugs around; chilled + lightning = the arc jumps to two more;
   burning + dark mark = the fire jumps to the nearest bug when the marked one dies; drained + energy
   build-up = the build-up starts half full. Sources of a second effect already exist (chips, bonds, the
   drone, the wingmate). Needs idea 2 first to be reachable often, and a balance pass.
5. BUGS KEEP THEIR OWN WEAKNESS (large work, later). Today a Hive insect on planet 4 takes planet 4's
   weakness. If each family kept its own, the mixed waves of late planets would ask for two elements (hero +
   drone or wingmate), and the damage-number colours would start to teach the families. It is the "right"
   model but it touches wave building, the Home sheet and the balance of every late stage.

Sources read for this section: [Honkai: Star Rail weakness break, explained](https://www.ginx.tv/en/?p=49031),
[its wiki page on Toughness](https://honkai-star-rail.fandom.com/wiki/Toughness),
[Genshin Impact elements and reactions](https://icy-veins.com/genshin-impact/elements-and-elemental-reactions),
[Roboquest status application](https://roboquest.wiki.gg/wiki/Burn),
[Ash Echoes element system](https://www.prydwen.gg/ash-echoes/guides/elements-and-reactions),
[Naavik on Survivor.io and Archero](https://naavik.co/deep-dives/survivorio-archeros-footsteps/). Nothing is
copied: no names, no numbers.

## What Rudy decides

1. Plasma Storm now resists Energy instead of Ice. Keep?
2. Rename "Energy" (too close to "Electric")? Rename Blaze's Specialty weapon and the Dark essence (name clashes)?
3. With one weapon a hero: should Rook's pistol, Hollow's launcher, Mirage's pistol and Blaze's blasters carry
   their element's effect? (My advice: yes, or two of the six elements show no effect at all.)
4. Which of the five ideas, if any.
