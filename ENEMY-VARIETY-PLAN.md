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
- **No new text, no harder hits.** Warnings are motion, glows and lines. Where an attack gets busier, each hit is
  made smaller. Most of it uses Luna's existing pieces; about **one or two** new pictures in total.

## 2. One personality per family

Two planets side by side must never feel alike. The rule: **Hive is alive and messy; Scrap is a machine and
precise.** Every planet after that alternates the same way (living, then built, then living...).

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
| Hive | Diver ("Stinger") | **Three short darts** toward the dome, like a wasp: dart, stop 0.4 s and hover-twitch, dart, stop, final dart. Each dart re-aims at the dome. | Wings snap shut just before each dart; they spread again in each stop. | Hits the dome. Three stop windows to shoot it: easier to catch than today's single hover. |
| Scrap | Dart | **Homing missile on a wide curve.** Launched from a top corner, it steers toward a pod with a slow turning circle; it cannot turn sharply, so it sweeps across the sky. Never stops. | Its jet flame (existing "flame" piece) turns to show where it is heading; the flame flares bright at launch. | Hits the pod it chose. Shootable from the side as it sweeps across. |
| Magma | Comet | **Meteor.** Enters from the top edge at a slant and falls without ever stopping. | 0.8 s before, a hot glow at the top edge where it will enter and a glowing spot on the dome where it will land. | Hits the dome. Slightly slower than today because it never stops. |
| Crystal | Dagger | **Splits.** Glides down, and at mid-sky it cracks into two half-size Daggers that go down in a V (more enemies on screen, each half as tough). | It flashes white and shivers 0.4 s before splitting. | Each half hits the dome for half damage. |
| Plasma | Flash | **Zigzag bolt.** Dives down a jagged lightning path. | The path shows first as a faint jagged line (its existing trail picture), 0.6 s before it moves. | Hits the dome at the end of the line. |
| Sentinel | Lancet | **Today's lock-and-dive is kept here,** now as a squad: two or three Lancets lock on side-by-side spots at the same moment and dive together. | Today's red dashed line and ring, all at once. | Hits the dome. |

Boss escorts (the hunters that dive at the hero) use the same per-family style: a Stinger escort darts in three
steps, a Dart escort curves, and so on.

### Hive (planet 1): keep it simple, it is the first planet

| Role | Enemy | Change |
|---|---|---|
| Fodder | Scout | S (random darts). **The Hive's habit moves to its own planet:** today pickers (Scouts that peck the shield) start at stage 11, so they are only ever seen on the Scrap planet. Start them at stage 6 at a small share, so the Hive has its own habit at home and the Scrap planet loses it. |
| Tank | Drifter | S (weave, sidesteps). |
| Shooter | Spitter | **NEW: a lob.** Its goo flies in a slow arc (up, then down) and bursts where its shadow is. Slow and easy to read; it still dodges your bolts (alive). |
| Diver | Stinger | NEW, see the diver table. |
| Mini-boss | Thornwing | S (already its own). |
| Boss | Hive Mother | **NEW: eggs.** Instead of popping Scouts straight out, she lays a clutch of 3-4 eggs (her existing lay pictures) that drift down and hatch after 2.5 s. Shoot the eggs to stop them. Organic sway stays. |

### Scrap (planet 2): the machines

| Role | Enemy | Change |
|---|---|---|
| Fodder | Mite | **NEW: drone moves.** Straight line, stop, turn 90 degrees, straight line (waypoint hops), never a wobble. Its two rotors tilt toward where it is going. |
| Tank | Hulk | **NEW: steady conveyor.** Comes straight down at an even speed (no weave), and stops only to **Rebuild** (below). |
| Shooter | Rivet Gun | **NEW: bursts.** Slides on a straight rail sideways, stops, fires a fast burst of 3 rivets in a line. Each rivet does a third of a goo hit, so a whole burst hurts the same as one goo. No dodging (a machine). |
| Diver | Dart | NEW, see the diver table. |
| Habit | **Rebuild** (replaces "mend and plate") | Every Scrap death has a chance to leave a Junk Bolt (today: 10%, only some). A Hulk passing within reach pulls bolts in along a magnet line, opens its two panels, and 1.5 s later a **fresh Mite** rolls out. Shoot a bolt (one hit) or the Hulk to stop it. This is "more enemies on screen", and it reads at a glance. It also drops today's plating, which needed an extra picture. |
| Mini-boss | Wrecker | S (already its own). |
| Boss | Salvage Queen | **NEW: a crane on a rail.** She moves side to side at a fixed speed and stops at each end (no sway). At each stop her hold opens and she launches a pair of Darts (curving). Her arms grab Junk Bolts out of the sky and rebuild Mites from them. Her rivet-sweep special stays. Her attack order gets its own rhythm (bursts, not fans). |

Also: today the Scrap planet's first stages still send Hive Spitters (until 13) and Hive Divers (until 15).
Mite, Hulk and Rebuild show from stage 11, so the planet feels like machines at once; bringing the Rivet Gun and
the Dart in one stage earlier (12 and 14) is an option (question 4).

### Magma, Crystal, Plasma, Sentinel (after the test)

| Family | Fodder | Tank | Shooter | Mini-boss / boss |
|---|---|---|---|---|
| Magma | Cinder Fly: **NEW ember drift**: floats down slowly, flares bright, dashes straight down, floats again. Drips stay. | Crust Back: **NEW**: at half health its two plates crack open (existing plate pieces slide apart) and it speeds up. | Spitfire: **NEW mortar**: lobs lava at a spot shown by a glowing circle; it leaves a small lava pool there for 2 s that hurts the hero only if he sits in it. | Smelter and Caldera Queen: heavy: sink low and rise again instead of swaying; Caldera's lava rain lands on warned spots. |
| Crystal | Sliver: **NEW mirror pairs**: come as left/right mirror twins that move as each other's reflection. Kill one, the other carries on alone. | Geode: S (the ward). | Lancer: **NEW**: its shard splits into three at mid-sky (a small fan, gaps between). | Refractor and Monolith Queen: stand still and send mirrored copies of each attack from both sides. |
| Plasma | Spark Mote: S (blink). | Nimbus: S (lightning strike). | Arc Caster: **NEW spark mine**: a slow ball that stops at the hero's height and pops in a small ring after 1 s; the ring grows as the warning. | Tempest and Stormheart: blink between three spots instead of swaying (a flash at the spot it will appear). |
| Sentinel | Probe: S (the wedge). | Bulwark: **NEW marching line**: three come down as one row with one gap, in step. | Gunner: **NEW**: a thin aiming line for 0.5 s, then a straight laser shot along it. | Overseer and Prime: hold still and swing their shields (existing Prime shield pieces); Prime's beam stays. |

## 4. How it reads on screen (and what Luna has to paint)

All of this is done by **moving Luna's existing pieces**, plus the kind of lines and glows the fight already draws
(dashed lines, rings, shadows). No new art is drawn in code.

| Behaviour | Pieces that move | New picture from Luna? |
|---|---|---|
| Stinger darts | Hive Diver wings fold and spread (its "fold" pose exists) | no |
| Spitter lob | Spitter sac full/empty (exists); the goo's shadow is a plain ring | no |
| Hive eggs | hive_lay_1..4 (exist) and the hatchling | no |
| Mite drone moves | Mite rotors tilt (two rotor pieces exist) | no |
| Hulk Rebuild | Hulk panels open (two panel pieces exist), bolt picture (exists), Mite (exists) | no |
| Rivet bursts | Rivet pod full/empty (exist), muzzle | no |
| Dart curve | Dart jet flame swings (flame piece exists) | no |
| Queen crane | Queen arms and hold (exist) | no |
| Comet meteor | Comet flame (exists) | no |
| Dagger split | Dagger picture at half size | no |
| Flash zigzag | Flash trail picture (exists) | no |
| Crust Back cracks | Crust plates slide apart (exist) | maybe: a glowing core under the plates, if the body under them does not read |
| Spitfire lava pool | none | **yes: one lava pool picture** (top-down, about 96 px, plain black background) |
| Sliver mirror pairs, Bulwark line, Gunner laser, blinking bosses | existing pieces only | no |

So for Hive and Scrap: **no new pictures at all**. For the later four: one, maybe two. The old wish for a
"plate patch" picture (REVIEW-family-ways.md) is no longer needed.

## 5. AUTO: how the autopilot answers

AUTO must handle each new move, and must never be safer than a person (the balance sim checks human vs auto).

| New move | AUTO's answer | Built on |
|---|---|---|
| Stinger darts | Shoots it during its stops | today's dive targets |
| Spitter lob, Spitfire mortar, Arc mine | Moves out of the marked circle | today's bullet dodge, with a marked spot |
| Hive eggs | Shoots eggs when nothing lower threatens the base | target choice |
| Rebuild | Prefers a Hulk with bolts near it; shoots a bolt in its lane | target choice |
| Rivet bursts, Gunner laser | Steps off the line during the warning | today's bullet dodge |
| Dart curve, Comet, Flash zigzag, Lancet squad | Shoots the one closest to the dome first | today's dive targets (each new path reports its landing spot) |
| Dagger split | Treats the two halves as two divers | today |
| Lava pool | Avoids the pool's spot for its 2 s | the Nimbus strike warning |
| Mirror Slivers, Bulwark line | Nothing special | none |

Every new move also reports to the balance sim, as the family habits do today, so we can measure it.

## 6. Difficulty

The rule stays: **more enemies on screen, not harder hits.**

- **More enemies, good:** Rebuild (new Mites), Hive eggs, Dagger split, Queen's rebuilt Mites. Each gets a cap
  (for example at most 2 Mites rebuilding at once).
- **Same damage, spread out:** Rivet bursts (a third each), split Daggers (half each).
- **Easier to read than today:** the Stinger's three stops, the Spitter's slow lob. Planet 1 must stay gentle.
- **Flagged as risky, measure first:** the Comet (no stop, so a longer warning), the Spitfire lava pool (it closes
  space; keep it small and short), the Crust Back speeding up, pickers from stage 6 on the first planet.
- The numbers wait for the big balance pass, as agreed. Each family is measured with its new moves on and off
  before its art goes in.

## 7. Build order

| Step | What | Where | Size |
|---|---|---|---|
| 1 | Make the fight's move list per family (today every family borrows the Hive's moves), keeping today's dive for the Lancet | battle.gd (enemy moves), stage_data.gd | small |
| 2 | **Hive:** Stinger, Spitter lob, eggs, pickers from stage 6 | battle.gd, enemy_rig.gd | medium |
| 3 | **Scrap:** Mite, Hulk + Rebuild, Rivet bursts, Dart curve, Queen crane | battle.gd, enemy_rig.gd, stage_data.gd | medium-large |
| 4 | AUTO answers and sim counters for 2-3; measure human vs auto | battle.gd (autopilot), tools/balance_sim.gd | small |
| 5 | Check: smoke, the long modes check, fight pictures of each new move | tools/dev | small |
| 6 | **A test build for you to play planets 1-2.** Stop here until your notes. | | |
| 7 | Magma, Crystal, Plasma, Sentinel, one at a time, same steps; Luna's lava pool brief | as above | about one Scrap-sized step each |

Expedition, Horde, Boss Rush, Today's Mission and events use the same enemies, so they get the new moves for free.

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
