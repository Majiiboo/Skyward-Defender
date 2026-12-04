# Enemy variety plan: every family plays its own way

2026-12-04. A plan only: nothing in the game has changed yet. Written after Rudy's note:
*"the bugs and salvage enemies have similar minds and are just copies of each other with different skins ...
the enemy that rushes down has the same style and does the same thing."*

## 1. The short version

- **Rudy is right, and the code shows it.** Five of each family's seven enemies are the Hive's enemy with another
  picture: same path, same warning, same timing. Only the numbers change. The six divers (Hive Diver, Scrap Dart,
  Comet, Dagger, Flash, Lancet) run the very same lines of code. The Hive Mother and the Salvage Queen are one boss.
- **The fix:** give each family a **personality** and make every role follow it: how it flies, how it attacks,
  how it warns you. Shared basics stay where they are fine (everyone still dies to bullets; small pieces still drift down).
- **Every diver gets its own way of rushing** (section 3). The current "stop, red line, dive straight" is kept
  for ONE family only: the Sentinels, who are the disciplined, laser-guided ones.
- **Hive and Scrap go first** as the test: new Stinger, Dart, Rivet Gun, Mite, Hulk, the Queen's moves and a
  stronger Scrap habit ("Rebuild"). Then you play it. Only then the other four families.
- **Their "minds" are split too, not only their moves** (section 3b): today every family also shares the same
  formations, the same "enemy brains" (sidestep, flank, leader, aim, bearer) and the same shooter dodge, so a Mite
  flinches exactly like a Scout. Each family now gets its own few.
- **No new text, no harder hits.** Warnings are motion, glows and lines. Where an attack gets busier, it still
  lands at most as hard as one hit today. Hive and Scrap need **no** new picture for certain (one maybe: a Hulk
  hatch); the later four need one (lava pool), maybe two.

## 2. One personality per family

Two planets side by side must never feel alike. **Hive is alive and messy; Scrap is a machine and precise.** After
that the rule is not "living, then built" (Crystal and Plasma are neither): it is that **neighbours never share a
way of moving**: twitchy (Hive), right angles (Scrap), heavy falls (Magma), symmetry (Crystal), jumps (Plasma),
in step (Sentinel).

| # | Family | Personality (one line) | How it moves, in a word |
|---|---|---|---|
| 1 | **Hive** (bugs) | A living swarm that floods and multiplies: eggs, broods, buzzing darts | wobbly, twitchy, organic curves |
| 2 | **Scrap** (machines) | Salvage robots that rebuild each other: wrecks get turned back into fighters | straight lines, right angles, stop-and-go, steady speeds |
| 3 | **Magma** | Slow heavy bodies that crash in from above and leave burning ground behind | falls, lobs, crashes; heavy then sudden |
| 4 | **Crystal** | Splitting and mirroring: one becomes two, pairs move as mirror images | clean geometric glides, symmetry |
| 5 | **Plasma** | Fast, erratic lightning: blinks, zigzags, strikes | jumps, jagged paths |
| 6 | **Sentinel** | A disciplined army: formations, lock-on lines, lasers | rigid lines, in step, perfectly aimed |

## 3. Per family, per role: what changes

**S** = stays as it is today (fine, or already its own). **NEW** = new behaviour. Timings are starting values;
the balance pass tunes them.

### The divers / rushers (Rudy's example, the worst copy)

| Family | Diver | NEW way of rushing | Its warning (no words) | On arrival |
|---|---|---|---|---|
| Hive | Diver ("Stinger") | **Three short darts** toward the dome, like a wasp. From today's lock height (24% of the sky) it splits the way to its dome spot into three equal darts at today's dive speed (2x cruise), with a 0.4 s hover-twitch stop between them. Each dart re-aims at its dome spot (it wobbles off line a little in each stop). | Wings snap shut (the existing `fold` of draw_bug) and the body stretches just before each dart; they spread again in each stop. In each stop a short faint green flick (a third of the next dart's length) points the way. **No red line**: the red dashed line and ring belong to the Sentinel only. | Hits the dome. Three stop windows (1.2 s in all, today 0.6 s) to shoot it: easier to catch than today. |
| Scrap | Dart | **Missile on a wide curve.** Spawns alone at a top corner (never in a formation, sides take turns) and flies a curve fixed at launch (the curve the flankers already fly, `_flank_start`, its end set on the dome over one pod). It does not steer after launch, so it cannot orbit or miss, and never stops. | The flame (existing "flame" piece) flares bright at launch; the rim of the pod it is coming for glows amber until it lands or dies. | Hits the dome over that pod. Shootable as it sweeps across his column. Speed set so corner-to-dome takes no less time than today's fly + lock + dive. |
| Magma | Comet | **Meteor.** Enters from the top edge at a slant and falls without ever stopping (alone, never in a formation). | 0.8 s before, a hot glow at the top edge where it will enter and a glowing spot on the dome where it will land. | Hits the dome. Its whole fall takes about as long as today's fly + lock + dive (it never stops, so it flies slower than today's dive). |
| Crystal | Dagger | **Splits when killed** (Luna, 4 Dec: Bloom multiplies while alive, Crystal when destroyed). Glides down in a clean straight line; shot down above the lower third, it breaks into two half-size slivers that dive on in a V (each half as tough). | It flashes white for a moment as it breaks. | Each half hits the dome for half damage. |
| Plasma | Flash | **Zigzag bolt.** Dives down a jagged lightning path of 4-5 corners, worked out once at the start. | The path shows first as a FAINT, brief, crackly jagged line (never a clean dashed line, or it reads like the Sentinel: Luna, 4 Dec), 0.6 s before it moves, drawn with the lightning lines the fight already draws (`zaps` / `_blinks`), not with its trail picture (that stays on its tail). | Hits the dome at the end of the line. |
| Sentinel | Lancet | **Today's lock-and-dive is kept here,** now as a squad: the Lancets of one spawn group get one squad number when they are made; when the first reaches lock height, all of them lock on side-by-side spots and dive together. | Today's red dashed line and ring, all at once. | Hits the dome. |

**Boss escorts** (the hunters that dive at the HERO during a boss, `_escort_step`) today all do the same thing
whatever the family: hang above him, red line, dive. They follow the family style, and **no escort may be harder
to dodge than today's** (each still lands at most one ESCORT_HIT):

| Family | Escort hunter |
|---|---|
| Hive | Stinger: two darts close in to a spot ABOVE him, only the third (after the wing-snap) goes for where he is at that moment. It never re-aims mid-dart. |
| Scrap | Dart: a fixed curve from the side aimed at where he was at launch; never steers. |
| Magma | Comet: falls on the glowing spot where he stood when the glow appeared, 0.8 s later. |
| Crystal | Dagger: splits above him; the two halves dive either side of where he was (a gap in the middle). Each half half the hit. |
| Plasma | Flash: its jagged path, shown 0.6 s first, ends where he was. |
| Sentinel | Lancet: today's red line and dive. |

### Hive (planet 1): keep it simple, it is the first planet

| Role | Enemy | Change |
|---|---|---|
| Fodder | Scout | S (random darts). **The Hive's habit moves to its own planet:** today pickers (Scouts that peck the shield) start at stage 11, so they are only ever seen on the Scrap planet. Start them at stage 6 at a small share, so the Hive has its own habit at home and the Scrap planet loses it. |
| Tank | Drifter | S (weave, sidesteps). |
| Shooter | Spitter | **NEW: a lob.** Its goo flies in a slow arc (it grows as it rises, shrinks as it falls) toward the spot where he was at the spit, with a plain ring (its shadow) on that spot from the spit on. It hurts **only where it lands** (a small splash, about his size), never in flight; it can still be shot in the air. Every third spit still lobs onto the dome, as today. Same damage as today's glob. It still dodges your bolts (alive). |
| Diver | Stinger | NEW, see the diver table. |
| Mini-boss | Thornwing | S (already its own). |
| Boss | Hive Mother | **NEW: a clutch.** Instead of popping Scouts straight out of her back, she drops a **clutch**: her own egg-sac piece (`hive_sacs_full`, a third of its size) that drifts down and hatches after 2.5 s into the same 3-4 hatchlings as today (the sac turns to `hive_sacs_empty`, then the usual hatch). Shoot the clutch (about two bolts' worth) to stop all of them. At most 2 clutches alive. Her sacs on her back show empty until the next lay, as today. Today's "HATCHING!" shout stays as it is; nothing new is written. Organic sway stays. |

### Scrap (planet 2): the machines

| Role | Enemy | Change |
|---|---|---|
| Fodder | Mite | **NEW: drone moves.** Straight line, hard stop (0.3 s hover), turn 90 degrees, straight line: only straight down or straight sideways, **never diagonal, never a wobble**, steady speed (unlike the Scout's fading side-darts and the Spark Mote's snap-hops, it is always seen travelling). The whole Mite tilts toward where it is going; rotors keep their blur. Its pace down the screen stays its speed. |
| Tank | Hulk | **NEW: steady conveyor.** Comes straight down at an even speed (no weave), and stops only to **Rebuild** (below). |
| Shooter | Rivet Gun | **NEW: bursts.** Slides on a straight rail sideways, stops, its pod fills (the existing pod full/empty), then fires a fast burst of 3 rivets along one line, 0.12 s apart. **Damage:** each rivet keeps today's rivet damage; after a hit he cannot be hit again for a moment (`inv_t`), so a burst lands **at most once**: the same as one rivet today (a "third each" would have made it a third, because the second and third rivet land in that moment). No dodging (a machine). Every third burst still goes for the dome, as today. |
| Diver | Dart | NEW, see the diver table. |
| Habit | **Rebuild** (replaces "mend and plate") | Junk Bolts come as today (every Hulk death, 2; 10% of Mite, Rivet Gun and Dart deaths, 1). A living Hulk within reach (today's SALV_R) pulls a bolt in along today's weld line (the bolt does the looking, as today: no new search over every bug). **One bolt = one Mite.** When the bolt arrives, the Hulk stops, its two side panels swing out, sparks at its middle (today's weld sparks), and 1.5 s later a Mite grows out of its front (40% to full size, rotors spinning up) and flies off. Shoot the bolt (one hit) or the Hulk to stop it. **Caps:** at most 2 Hulks rebuilding at once, at most 6 Mites rebuilt a wave; a **rebuilt Mite never leaves a bolt** (no endless loop). Rebuilt Mites give gems like any Mite (as hatchlings do). This is "more enemies on screen", not harder hits. It also drops today's plating. If the panels swinging out do not read as "opening" in the captures, Luna paints one picture (section 4), no code stand-in. |
| Mini-boss | Wrecker | S (already its own). |
| Boss | Salvage Queen | **NEW: a crane on a rail.** She moves side to side at a fixed speed and stops at each end (no sway). Her hold cycle stays today's (Mites, same count, same timing), now only at a stop. When angry, her Darts come as a **pair at every other stop** instead of one every 7 s (about the same Darts a minute), on their curves. Junk Bolts in her reach are pulled to her along the weld line (her arms swing in) and come back out of her hold as Mites (same one-bolt-one-Mite rule and caps). Her attack order: `["burst", "aim", "burst", "special", "base", "burst"]` in place of the shared `BOSS_ROUND` fans (a "burst" = three rivets on one line, the same one-hit rule). Her rivet-sweep special stays. Today's "RELEASING!" shout stays as it is; nothing new is written. |

Also: today the Scrap planet's first stages still send Hive Spitters (until 13) and Hive Divers (until 15).
Mite, Hulk and Rebuild show from stage 11, so the planet feels like machines at once; bringing the Rivet Gun and
the Dart in one stage earlier (12 and 14) is an option (question 4).

### Magma, Crystal, Plasma, Sentinel (after the test)

| Family | Fodder | Tank | Shooter | Mini-boss / boss |
|---|---|---|---|---|
| Magma | Cinder Fly: **NEW ember drift**: floats down slowly, flares bright, dashes straight down, floats again. Drips stay. | Crust Back: **NEW**: at half health its two plates crack open (existing plate pieces slide apart) and it speeds up. | Spitfire: **NEW mortar**: lobs lava at a spot shown by a glowing circle; it leaves a small lava pool there for 2 s that hurts the hero only if he sits in it. | Smelter and Caldera Queen: heavy: sink low and rise again instead of swaying; Caldera's lava rain lands on warned spots. |
| Crystal | Sliver: **NEW mirror pairs**: come as left/right mirror twins that move as each other's reflection. Kill one, the other carries on alone. | Geode: S (the ward). | Lancer: **NEW**: its shard splits into three at mid-sky (a small fan, gaps between). | Refractor and Monolith Queen: stand still and send mirrored copies of each attack from both sides (each side half of today's shots, so the same number in all). |
| Plasma | Spark Mote: S (blink). | Nimbus: S (lightning strike). | Arc Caster: **NEW spark mine**: a slow ball that stops at the hero's height and pops in a small ring after 1 s; the ring grows as the warning. | Tempest and Stormheart: blink between three spots instead of swaying (a flash at the spot it will appear). |
| Sentinel | Probe: S (the wedge). | Bulwark: **NEW marching line**: three come down as one row with one gap, in step. | Gunner: **NEW**: a thin aiming line for 0.5 s, then a straight laser shot along it. | Overseer and Prime: hold still and swing their shields (existing Prime shield pieces); Prime's beam stays. |

The three "step out of the marked spot" shooters (Hive lob, Magma mortar, Plasma mine) are on planets 1, 3 and 5,
never side by side, and look different: the Hive goo shows only a shadow and leaves nothing; the Spitfire's shell is
heavier and slower, lands on a glowing circle and leaves a pool; the Arc mine stops in the air at his height and its
ring grows.

### 3b. Their minds: formations, brains and the shooter dodge, per family

Today three more things are the same for every family, and they are a big part of "similar minds": the formation
shapes (`FORM_SHAPES`: row, vee, column, stairs, arc, for everyone), the ENEMY BRAINS (`SS_KINDS` gives the same
lean-and-dash to Scouts, Mites, Cinders, Slivers, Motes and Probes; flank, leader, aim and bearer roll for any
family), and the bolt dodge (`_spitter_dodge` runs for every "hover" shooter, the Rivet Gun and the Gunner too).
The brains start at stage 11 and later, so planet 1 is not touched; the Scrap planet is where they made Mites act
like bugs. Per family, with today's shares and start stages kept:

| Family | Formation shapes (held as today unless said) | Brains it may roll | Shooter dodges bolts? |
|---|---|---|---|
| Hive | arc, vee; held loosely (each bug bobs in its place) | sidestep (Scout, Drifter), leader | yes (Spitter) |
| Scrap | row, column; held rigid, then they leave one by one at right angles | bearer (front machine carries the plate), aim (Rivet Gun) | no |
| Magma | column (a falling file) | flank | no (heavy) |
| Crystal | vee, arc, always mirror-even | flank (both sides at once, mirrored) | no |
| Plasma | any, held half as long (breaks into blinks) | sidestep (as a blink hop, not a lean) | yes (Arc Caster, as a blink) |
| Sentinel | wedge, row; held longest (today's ESCORT_HOLD) | leader, aim, bearer | no |

Darts, Comets and Flashes never spawn in formations (corner, top edge, own path). Moving a brain to other families
changes balance a little: measure with `SIM_BRAINS_OFF` before and after (step 4).

## 4. How it reads on screen (and what Luna has to paint)

All of this is done by **moving Luna's existing pieces**, plus the kind of lines and glows the fight already draws
(dashed lines, rings, shadows). No new art is drawn in code.

| Behaviour | Pieces that move | New picture from Luna? |
|---|---|---|
| Stinger darts | Hive Diver wings fold and spread (its "fold" pose exists) | no |
| Spitter lob | Spitter sac full/empty (exists); the goo's shadow is a plain ring | no |
| Hive clutch | `hive_sacs_full` / `hive_sacs_empty` (her own egg sacs, exist) at a third size, then the hatchling (exists). NOT hive_lay_1..4: those are whole pictures of the Mother herself, unused, not loose eggs | no |
| Mite drone moves | whole Mite tilts, rotors blur (exist) | no |
| Hulk Rebuild | Hulk side panels swing out (two panel pieces exist), bolt (exists), Mite grows out (exists). The panels are thruster panels, not doors: if the captures do not read as "opening", Luna paints **a Hulk with its front hatch open** (laid over like `queen_hold_open`) | **maybe** |
| Rivet bursts | Rivet pod full/empty (exist), muzzle | no |
| Dart curve | Dart flame flares (exists); the target pod's rim glow is a drawn glow | no |
| Queen crane | Queen arms and hold (exist), weld line (exists) | no |
| Comet meteor | Comet flame (exists) | no |
| Dagger split | Dagger picture at half size | no |
| Flash zigzag | Flash body and trail (exist); the path is the fight's lightning lines | no |
| Crust Back cracks | Crust plates slide apart (exist) | maybe: a glowing core under the plates, if the body under them does not read |
| Spitfire lava pool | none | **yes: one lava pool picture** (top-down, about 96 px, plain black background) |
| Sliver mirror pairs, Bulwark line, Gunner laser, blinking bosses | existing pieces only | no |

So for Hive and Scrap: **no new pictures for certain**, one maybe (the Hulk hatch, decided from the captures in
step 5). For the later four: one, maybe two. The old wish for a "plate patch" picture (REVIEW-family-ways.md) is no
longer needed.

## 5. AUTO: how the autopilot answers

AUTO must handle each new move, and must never be safer than a person (the balance sim checks human vs auto).

What AUTO really does today (`_auto_pilot`, `_ai_threat`): four decisions a second, it dodges by guessing every
shot and bug flies **straight on** for 0.7 s, stays out of a few marked spots (`_strikes`, `_boss_marks`, the
Nimbus line through `_ways_threat`, the Thornwing wall), and otherwise flies under **the lowest bug**. There is no
"dive target" logic to build on. So:

| New move | AUTO's answer | Built on |
|---|---|---|
| Stinger darts, Dart curve, Comet, Flash zigzag, Lancet squad, Dagger halves | Nothing new: they fly toward the dome, so the hunt for the lowest bug already goes under them | the hunt |
| Spitter lob, Spitfire mortar, Arc mine, lava pool | Moves out of the marked spot. These shots must be **left out** of the straight-line guess (a lob in flight is harmless and does not fly straight) and **added as marks** (spot, radius, time to land), read the way `_ai_threat` reads `_strikes` | the marks AUTO already reads |
| Rivet bursts, Gunner laser | Steps off the line: the burst is three ordinary straight shots, the laser a mark along its line during the 0.5 s warning | the straight-line guess / a line mark like `_ways_threat` |
| Hive clutch | Nothing new: a falling clutch is a low "bug" the hunt goes under | the hunt |
| Rebuild | A bolt being pulled counts as 120 px lower in the hunt, so AUTO goes for it first | one line in the hunt |
| Escorts (per family) | Straight-line guess for the Dart and Stinger; the Comet's spot and the Flash's path as marks | as above |
| Mirror Slivers, Bulwark line | Nothing special | none |

(`_ai_threat` gives the Hive "diver" its own size by name; that check becomes "any diver".)

Every new move also reports to the balance sim, as the family habits do today, so we can measure it.

## 6. Difficulty

The rule stays: **more enemies on screen, not harder hits.**

- **More enemies, good:** Rebuild (new Mites), Hive clutches, Dagger split, Queen's rebuilt Mites. Each has a cap
  (Rebuild: 2 at once, 6 a wave, rebuilt Mites leave no bolt; clutches: 2 alive; Dagger halves count as bugs).
- **Same damage, spread out:** Rivet bursts (land at most once, like one rivet), split Daggers (half each on the dome).
- **Escorts:** never harder to dodge than today's (see the escort table).
- **Easier to read than today:** the Stinger's three stops, the Spitter's slow lob. Planet 1 must stay gentle.
- **Flagged as risky, measure first:** the Comet (no stop, so a longer warning), the Spitfire lava pool (it closes
  space; keep it small and short), the Crust Back speeding up, pickers from stage 6 on the first planet.
- The numbers wait for the big balance pass, as agreed. Each family is measured with its new moves on and off
  before its art goes in.

## 7. Build order

| Step | What | Where | Size |
|---|---|---|---|
| 1 | Give each enemy its own style **without changing its role**: keep `"move"` as it is (`"dive"`, `"hover"`, `"flit"`, `"scurve"`: `_is_diver`, `_lunging`, the tilt, the brains, `stage_intel.gd` and the sims all read it) and add a style field read inside that arm: `"rush"` (darts, missile, meteor, split, zigzag, lock), `"fire"` (lob, burst, mortar, fan3, mine, laser), `"way"` (waypoint, conveyor, ember, mirror, march). Draw the red lock line (battle.gd, the diver line near `_draw_enemy`) only for `rush == "lock"`. Per-family `FORM_SHAPES`, brains and dodge (3b). Every style behind one dial (`SIM_STYLES=0` = today) for before/after. | battle.gd, stage_data.gd | small-medium |
| 2 | **Hive:** Stinger, Spitter lob, clutch, pickers from stage 6, Stinger escort | battle.gd, enemy_rig.gd | medium |
| 3 | **Scrap:** Mite, Hulk + Rebuild, Rivet bursts, Dart curve, Queen crane, Dart escort | battle.gd, enemy_rig.gd, stage_data.gd | medium-large |
| 4 | AUTO answers and sim counters for 2-3 (`_ways_count` keys: stinger_stops, lobs, clutches, rebuilds, bursts, darts); measure human vs auto, each style on and off | battle.gd (autopilot), tools/balance_sim.gd | small |
| 5 | Check: smoke, the long modes check, fight pictures of each new move (a `_dbg_ways`-style staging per move), frame times with 45+ bugs (section 7b), and decide the Hulk hatch picture | tools/dev | small |
| 6 | **A test build for you to play planets 1-2.** Stop here until your notes. | | |
| 7 | Magma, Crystal, Plasma, Sentinel, one at a time, same steps; Luna's lava pool brief | as above | about one Scrap-sized step each |

Expedition, Horde, Boss Rush, Today's Mission and events use the same enemies, so they get the new moves for free.
But an Expedition rolls the families role by role, and past stage 60 (`MIX_ALL_FROM`) every family shares every
role: one sky can hold all six rush styles at once. Capture a stage-61 sky in step 5 and check it still reads.

### 7b. Speed with 40-50 bugs

- No loop over every bug inside one bug's move (that is 2,500 steps a frame at 50 bugs). Squads get a number at
  spawn; Rebuild keeps today's "the bolt looks for a machine" loop (bolts are few); the Queen uses the same one.
- Paths are worked out once, at spawn or at the warning (curve points, zigzag corners in a PackedVector2Array),
  never every frame. No new Dictionary or Array a frame (the performance rule already in battle.gd).
- At most 6 drawn rush warnings at once (glows, flicks, jagged lines, red lines); past that a bug keeps only its
  own tell (flame, wings). The lightning lines keep their cap of 40.
- Measure before and after at stage 55 and stage 61 with 45+ bugs (PC frame times, then the phone as in the
  12-02 session).

## 8. The four new families (CAMPAIGN-100-PLAN.md) stay their own

The new four already move differently by design (schools, pulses, swoops, burrows, linked pairs). To keep them clear
of the six above:

| New family | Closest old one | Kept apart by |
|---|---|---|
| Reef (schools) | Sentinel (formations) | A school is a loose wavy ribbon behind a leader; Sentinels are rigid lines. The Manta's wide swoop must not copy the Dart's curve: the Manta glides low and flat, the Dart turns from a top corner. |
| Bloom (Snapjaw lunge, Podling split) | Crystal (Dagger split) | The Podling splits sideways at half health; the Dagger splits in a V at mid-sky. Keep only one "split" per planet pair; they are 4 planets apart. |
| Dune (hops, burrow) | Hive (Stinger stops) | Skipper hops are arcs with landings; the Stinger hovers in the air. Burrow is unique. |
| Lumen (Flicker turns, Prism bounce, Twinlights) | Plasma (zigzag), Crystal (mirror pairs) | Flicker turns at random angles; Flash follows a shown jagged path. Twinlights are joined by a thread and revive; mirror Slivers are not joined and never revive. |

Rule for the future: **no two neighbouring planets share a diver style or a shooter style.**

## 9. Questions for Rudy

1. Is the Hive/Scrap split right: bugs = twitchy swarm, machines = straight-line robots that rebuild each other?
2. OK to **replace** the Scrap habit "mend and plate up" with **Rebuild** (Hulks turn wrecks into new Mites)?
3. Pickers (Scouts pecking the shield) from **stage 6** on the Hive planet, so the Hive has its habit at home?
4. Bring the Rivet Gun and the Dart in one stage earlier (12 and 14), so the Scrap planet stops looking like
   the Hive in its first stages?
5. Keep today's "stop, red line, dive" for the **Sentinel** Lancet only (as a squad), with every other family
   rushing its own way?

**Answers (Rudy, 2026-12-04): yes to all five.** Rivet Gun from stage 12, Dart from stage 14. Build steps 1-6 for
Hive and Scrap now. Luna's two changes are taken for later (see the Crystal Dagger and Plasma Flash rows).

## 10. Changed after review (2026-12-04, a second read against the code)

- **Minds, not only moves (new 3b):** formations, enemy brains and the bolt dodge were shared by all six families
  and the plan left them alone; on the Scrap planet they made Mites sidestep like Scouts. Split per family.
- **Escorts were one vague line:** today's escort code is one shared "hang, red line, dive" for every family. Now a
  table per family, with "never harder to dodge than today".
- **Rivet bursts:** "a third each" would have made a burst do a third of today's damage (`inv_t` swallows the
  second and third rivet). Now: today's damage per rivet, a burst lands at most once.
- **Hive eggs:** hive_lay_1..4 are whole pictures of the Mother, not eggs. The clutch now uses her own egg-sac
  pieces (`hive_sacs_full` / `_empty`): still no new picture. Capped at 2.
- **Rebuild:** made buildable: one bolt = one Mite, where it comes out, caps, rebuilt Mites leave no bolt (it could
  have looped forever). The Hulk's panels are thrusters, not doors: one "maybe" picture listed for Luna.
- **Queen:** said how her Mite cycle, the Dart pairs and the bolts share her hold (same Darts a minute as today),
  and wrote out her attack order.
- **Divers:** Stinger timings and its own green flick (the red line is the Sentinel's alone); the Dart flies a
  curve fixed at launch (a true homing missile with a slow turn can circle for ever) and lights the pod it targets;
  Comet and Dart no faster than today's whole dive; the Flash path uses the fight's lightning lines.
- **AUTO table rewritten:** there is no "dive target" logic today; AUTO hunts the lowest bug and guesses straight
  lines. Lobs, mortars, mines and pools must leave that guess and become marks, like the planet strikes.
- **Spitter lob:** hurts only where it lands; it keeps every third shot on the dome.
- **Build step 1:** keep each enemy's `move` (the role many places read) and add a style field, or the AUTO, the
  tilt, the brains and stage_intel.gd stop knowing a Dart is a diver. One dial for all styles.
- **New 7b (speed)** and the note on mixed skies (Expedition, past stage 60).
- **Wording:** "living, then built" did not fit Crystal and Plasma; the rule is now "neighbours never share a way of
  moving". The three marked-spot shooters (planets 1, 3, 5) say what keeps them apart. Crystal bosses' mirrored
  attacks halve each side so the shot count stays.
