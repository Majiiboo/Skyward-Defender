# Campaign to 100 stages: the plan (2026-12-04, revised after review the same day)

A plan only. Nothing in the game is changed by this file.
Sources read: stage_data.gd, enemy_rig.gd, campaign.gd, runs.gd, horde.gd, bossrush.gd, gates.gd, unlocks.gd,
achievements.gd, heroes.gd, turrets.gd, promotion.gd, events.gd, REVIEW-family-ways.md, REVIEW-hive-miniboss.md,
REVIEW-bosses.md, BALANCE.md (headers). What changed after the review is in section 11.

---

## 1. Short version

- **Shape:** keep what works. 10 planets of 10 stages. Mini-boss on every 5th stage, planet boss on every 10th.
  The six planets stay as they are. **Four new planets** (stages 61-100), each with a **new enemy family**,
  its own habit, a mini-boss and a boss.
- **The four new worlds are bright,** to break up the dark run of the first six:
  7 **Tidewell** (a sunny ocean moon), 8 **Bloomwild** (a jungle moon at sunrise), 9 **Dunehold** (a golden desert
  under two suns), 10 **Lumenfall** (a pastel rainbow nebula, the finale).
- **Each new family brings one habit the old six do not have:** Reef fish fly in **schools** behind a leader;
  Bloom seeds **take root** and grow a vine that blocks part of the sky; Dune creatures **burrow** and resurface
  where a ripple shows; Lumen beings come in **linked pairs**.
- **Difficulty stays "more on screen":** each new family has at most ONE trait that soaks shots, threats aim at the
  base or come in fixed patterns, and every family sends at least about 0.8 of a normal crowd (section 4).
- **Story:** the Sentinel was only the guard. Its last word was a report to its maker, the **Archivist**, who copies
  whole worlds into an archive of light. A NEW note after stage 60 is the cliffhanger, stage 100 the finale.
  Comics are **out of launch scope** (a later update).
- **Other modes mix families,** but never ahead of the safety rules: nothing unmet before stage 16, at most a
  quarter of a fight unmet before stage 40, always at the player's own toughness (section 6, row by row).
- **Code:** the plumbing first (a stage-count function and every six-family table grown together, so nothing
  crashes past 60), then per family: moves with a written contract, one habit, two boss fights.
- **Hard rule:** a planet opens to players only when its family, bosses and skies are all Luna's art. Stand-ins
  are dev-only.
- **Art:** about 45-55 pictures a planet (every enemy state and effect counted), about 200 in all.
  **Launch with 80 stages unless the full Reef family is in within about 2 weeks of the Tidewell test.**
- **Balance:** not tuned here. One big pass after all content is in, as Rudy asked. Items it must cover are
  marked **[balance pass]**.
- **Decisions for Rudy** are in section 10.

---

## 2. Today: 6 planets, 6 families

Every family fills the same four WAVE ROLES (scout = fast swarm, drifter = tough, spitter = shooter, diver), set in
StageData.FAMILY_ROLES and counted by waves() / role_waves(). The small piece is NOT a role: it is the `spawns` of an
enemy when it dies. A family's habit rides inside one of the four roles (the Geode and the Nimbus are drifters).

| # | Planet (stages) | Family | Its habit (REVIEW-family-ways.md) | Mini-boss (5th) | Boss (10th) |
|---|---|---|---|---|---|
| 1 | Hive World (1-10) | Hive bugs | Scouts land on the shield and peck it | Thornwing: venom fans, a poison wall with one gap | Hive Mother: lays eggs that hatch Scouts |
| 2 | Scrap Belt (11-20) | Scrap machines | Pull in loose Junk Bolts to mend and plate up | Wrecker: sweeps and rivet fans | Salvage Queen |
| 3 | Magma World (21-30) | Magma creatures | Killed ones drop lava straight down | Smelter | Caldera Queen |
| 4 | Crystal World (31-40) | Living crystal | A Geode shields nearby crystals (a third less damage) | Refractor | Monolith Queen |
| 5 | Plasma Storm (41-50) | Storm creatures | A Nimbus stops and throws a lightning line down | Tempest | Stormheart |
| 6 | Sentinel World (51-60) | Sentinel machines | Probes fly a wedge with a Gunner behind the point | Overseer | Sentinel (Prime) |

Moves today: almost every family reuses the Hive moves (flit, s-curve, hover, dive, slow drop); only the Spark Mote
blinks. **The new four should also move differently.** That is where the new variety comes from.

Elements today (heroes.gd FAMILIES, ids shown as names): each element is the weakness of exactly one planet and
resisted on exactly one (rule of 2026-11-30). Ids: solar = Fire, scavenger = Electric, frost = Ice, void = Void,
nightmare = Dark, ion = Laser.

---

## 3. The 100-stage shape

**Recommended: 10 planets x 10 stages.** It keeps every rule that already works (zone A in orbit with a mini-boss,
zone B on the surface with the boss, 30 stars and 3 star chests a planet, family easing). 8 planets of 12-13 breaks
the "boss every 10" rhythm and every table built on it; 20 short planets of 5 doubles the art.

The new four come **after** the Sentinel World (decision 2). The new planets are bright on purpose.

| # | Planet (stages) | Look (bright and varied) | Family | Habit | Mini-boss (st. 5) | Boss (st. 10) |
|---|---|---|---|---|---|---|
| 7 | **Tidewell** (61-70) | A sunny ocean moon. Turquoise sea, coral islands, white clouds, a ringed giant on the horizon. Zone A "Glass Shallows", zone B "Coral Deep". | **Reef**: glassy sea creatures, teal and coral orange | **Schools**: small fish fly as a ribbon behind a gold-finned leader. Leader down: the school scatters and slows. | **Shellmaw**: a giant hermit crab in a coral shell. Claw slam sends a ring wave down with a gap; it hides in its shell between attacks (its one soak) and comes out to strike. | **Lanternmere**: a jellyfish queen. Tentacles hang as swaying columns you weave between; her bell opens in pulses (the weak point); she drops Jelly Bells. |
| 8 | **Bloomwild** (71-80) | A jungle moon at sunrise. Pink-orange sky, giant flowers, floating seed pods, green canopy. Zone A "Canopy Sky", zone B "Petal Floor". | **Bloom**: plant creatures, seeds and flowers | **Rooting**: a seed not shot in time roots and grows ONE vine across one lane (rules in section 4). | **Snarlbloom**: a flytrap head on a long vine. Lashes the top of the sky (warned sweep), spits seed fans. | **Corolla, the Elder Bloom**: a huge flower. Petals open one by one (each a weak point); between phases a pollen cloud drifts down with one clear gap. |
| 9 | **Dunehold** (81-90) | A golden desert under two suns. Amber dunes, blue sky, sand rivers pouring off the edge into space, ring-shaped ruins. Zone A "Twin Sun Reach", zone B "Glass Ruins". | **Dune**: living sand and stone | **Burrow**: they dive into sand clouds and come up elsewhere; a **ripple** shows where, a second before. | **Gnomon**: a ruined sundial guardian. Its sunbeam sweeps like a clock hand toward the BASE (fixed speed, the shadow is safe). Throws sand fans in fixed patterns. | **Great Sandcoil**: a sand serpent that loops around the edges of the sky, head surfacing from sand clouds; its tail pieces break off as small serpents. |
| 10 | **Lumenfall** (91-100) | A pastel nebula. Rainbow light, glass towers in pink and gold, the Archive at its heart. Zone A "Halo Gate", zone B "The Archive". | **Lumen**: beings of folded light, the Archivist's copies | **Linked pairs**: Twinlights come joined by a light thread (rules in section 4). | **The Loom**: weaves light threads across the sky into a net with holes that slowly closes; cut threads to open a way. | **The Archivist**: three phases (section 4, bosses). The finale. |

**Elements** (heroes.gd FAMILIES rows, x1.2 / x0.9 as today). After this, every element is the weakness of at most
2 of 10 planets and resisted on at most 2; Dark and Laser heroes get a new home planet.

```
{"name": "Reef creatures",  "weak": "scavenger", "resist": "solar"},      # Electric in water; Fire fizzles
{"name": "Bloom plants",    "weak": "solar",     "resist": "void"},
{"name": "Dune creatures",  "weak": "ion",       "resist": "nightmare"},  # Laser melts sand to glass
{"name": "Lumen beings",    "weak": "nightmare", "resist": "ion"},        # light fears Dark, shrugs off Laser
```
Weak counts after: Electric 2, Fire 2, Laser 2, Dark 2, Ice 1, Void 1. Resist counts: Fire 2, Void 2, Dark 2,
Laser 2, Ice 1, Electric 1.

---

## 4. The new enemy roster

Each family fills the **same four wave roles** (scout, drifter, spitter, diver), so waves() and role_waves() carry
over unchanged. Its habit rides **inside a role**, as the Geode and Nimbus do. The small piece is a `spawns` (dropped
on death or "spawned by"), never a role. There is **no fifth role line.** Sizes match today's ranges.
Look rule: **bright bodies need a darker outline or rim** so they read against bright skies.

**Difficulty rules for every new family** (Rudy: more enemies on screen, not harder hits):
- At most **one** trait that soaks shots (marked SOAK below). Rudy confirms each before step 4 (decision 7).
- Threats aim at the **base**, or come in **fixed patterns** with a warning. None chases the hero.
- Each family's FAMILY_COUNT must measure **at or above about 0.8** so screens stay full **[balance pass]**.

### Reef (Tidewell) - habit: schools (scout)

| Role | Name | Size | What it does | Soak? |
|---|---|---|---|---|
| Scout | **Glint** | 30 | Little fish in a school of 6-8 (an S-ribbon behind a gold-finned leader). Leader down: the rest scatter and slow. | no |
| Drifter | **Jelly Bell** | 52 | Moves down in pulses. Spawns two Polyps when it pops. | no |
| Spitter | **Puffer** | 44 | Stops, swells 1.2 s, then a ring of 8 slow needles aimed down (fixed ring, gaps between). | no |
| Diver | **Manta Glider** | 56 wide | Swoops in a wide curve at the base, not straight down. | no |
| (spawned by Jelly Bell) | **Polyp** | 18 | Drifts down; chips the shield if left. | no |

SOAK: none in the family; the Bubbler (a shot-eating bubble) is **dropped**. Shellmaw's shell is the mini-boss soak.

### Bloom (Bloomwild) - habit: rooting (spitter)

| Role | Name | Size | What it does | Soak? |
|---|---|---|---|---|
| Scout | **Whirlseed** | 30 | Spins down in spirals like a winged seed. | no |
| Drifter | **Podling** | 54 | At half health splits into two small Pods that go left and right (more on screen). | SOAK (the one) |
| Spitter | **Pollen Lobber** | 44 | Lobs a seed in a warned arc toward the shield. Not shot in 4 s: it roots and becomes a Rootling. | no |
| Diver | **Snapjaw** | 48 | Opens its jaws (0.6 s tell), then lunges at **where the hero was 1 s ago**, then carries on to the base. | no |
| (spawned by Lobber seed) | **Rootling** | 46 | Grows one vine (rules below). | no |
| (spawned by death) | **Burr** | 18 | Drifts down; chips the shield if left. | no |

**Vine rules** (measure with SIM_WAYS on and off BEFORE the art):
- A vine covers **one lane** (about a sixth of the width, a horizontal band 24 px tall), not a third of the sky.
- It blocks **the hero's shots only**. Building shots, drone shots, cards and abilities pass through.
- Vine health = **2 scouts** at that stage. At most **3** vines at once; a 4th seed does not root (it falls as a Burr).
- Seeds on the shield: a Lobber's seed that reaches the shield roots there only while fewer than 3 vines exist.
- AUTO: if the hero's lane is blocked, it steers under the vine and cuts it when no enemy is lower than the vine;
  otherwise it slides to the nearest free lane. Measured AUTO win rate must not beat MANUAL (balance_sim human/auto).

### Dune (Dunehold) - habit: burrow (all but the Serpent)

| Role | Name | Size | What it does | Soak? |
|---|---|---|---|---|
| Scout | **Skipper** | 32 | Hops down in little arcs, a pause between hops. | no |
| Drifter | **Shellback** | 56 | Every few seconds curls for 1.5 s: shots bounce off, then it opens. | SOAK (the one) |
| Spitter | **Sandcaster** | 44 | Throws a sand fan **down toward the base** in a fixed pattern with a gap (not a wave at the hero's row). | no |
| Diver | **Dune Serpent** | 4 x 22 | Weaves down as 4 pieces; each piece is its own small enemy (killed pieces count). The head dies last. | no (counted as 4 enemies) |
| (spawned by death) | **Grit** | 16 | A small stone that drifts down. | no |

The **Dunewraith** (fakes) is **dropped**: a second soak. Burrow: an enemy is untargetable for at most 1 s while under,
and the ripple warns 1 s before it surfaces.

### Lumen (Lumenfall) - habit: linked pairs (drifter)

| Role | Name | Size | What it does | Soak? |
|---|---|---|---|---|
| Scout | **Flicker** | 30 | Sharp straight lines with sudden turns (no curves). | no |
| Drifter | **Twinlight** | 50 | Always two, joined by a thread. Kill one, the other glows: kill it within 2 s or the first comes back at **half** health, **once**. | SOAK (the one) |
| Spitter | **Prism Eye** | 44 | Its shot bounces once off the screen edge (fixed angle, shown by a short trail). | no |
| Diver | **Fold** | 46 | Thin while it dives (normal hit box, only the look folds), opens when it stops. | no |
| (spawned by death) | **Wisp** | 18 | Drifts down; chips the shield if left. | no |

**Mimic** (an earlier family's look with a rainbow shimmer) is not a role: from stage 95 a share of each role is
drawn from an earlier family's same role, tinted. Luna paints the shimmer as one overlay picture.

### The move contract (written per family before its step 4 starts)

Every new move states: the fields added to the enemy Dictionary, what counts as a kill, caps, and the AUTO answer.

| Move | New fields | Kill / pay (quests, gems, coins, score) | Cap | AUTO answer |
|---|---|---|---|---|
| school | `school` (int id), `lead` (bool) | each fish one kill | 1 school of 8 at a time | shoot the leader first when in lane |
| pulse | `pulse_t` | normal | - | none needed |
| ring-shot | `swell_t` | normal | 2 rings in the air | dodge to a ring gap (reuse the bullet dodge) |
| arc-swoop | `arc_c` (centre), `arc_dir` | normal | - | none (aims at base) |
| spiral | `spin_a` | normal | - | none |
| split | `split_done` | parent pays once, each Pod pays as a small piece | 2 Pods per parent | none |
| lunge (Snapjaw) | `lunge_t`, `lunge_at` (Vector2) | normal | 1 lunging at a time | step aside after the tell (same reaction delay as a person) |
| hop | `hop_t` | normal | - | none |
| curl | `curl_t` | normal | - | hold fire on a curled one if another target is in lane |
| segments | `chain` (head id), `seg_i` | each piece one kill, the head pays a diver's gem | 4 pieces, 2 serpents | none |
| burrow | `under_t`, `rise_at` | normal | 3 under at once | ignore while under |
| linked pair | `partner` (id), `revived` (bool) | each pays once; a revived one pays nothing again | 1 revive each | finish the glowing one first |
| fold | `fold` | normal | - | none |

Enemy-to-enemy links (`school`, `chain`, `partner`) are ids, looked up each frame; a missing partner = alone.

### Bosses

- **Shellmaw**: shell closed between attacks (its soak), out for 3 s after each claw slam.
- **Lanternmere**, **Snarlbloom**, **Corolla**, **Gnomon**, **Great Sandcoil**, **The Loom**: as in section 3, each an
  attack round with warnings and an open weak point, like the Thornwing.
- **The Archivist** (its own step, 13 below):
  1. **Mirror:** fires back ONE fixed pattern per weapon class (sidearm, twin pistols, rifle, heavy: 4 patterns, all
     tuned to the same damage per second and the same gaps), so every hero meets the same difficulty.
  2. **Echoes:** three old attacks in turn, reusing existing code: the Thornwing poison wall with one gap, the
     Nimbus/Tempest lightning line, the Magma lava drop. The builder first lifts each into its own function from
     battle.gd's boss and FAMILY WAYS blocks (names fixed in step 13 after reading them).
  3. **Heart:** the heart opens in pulses; the weak point.

---

## 5. Story across the 10 planets

The existing notes (campaign.gd STORY: arriving, after stage 5, after the boss) stay. Note "5/2" ("Come home") stays
as it is; the cliffhanger is a **NEW note**: STORY[6] at 0, "One last signal" (Tidewell's arriving note), so every
player sees it, including those who already read "5/2" (notes are keyed "planet/note" in mark_read).

The arc: **swarms -> someone builds them -> a signal steers them -> a guard sends it -> the guard reports to a
maker -> the maker copies worlds -> you free them.**

| # | Planet | Chapter | Note at arrival (and later comic beat) |
|---|---|---|---|
| 7 | Tidewell | "One last signal" / "The herded sea" | The Sentinel's last signal went OUTWARD: "This one is worth keeping." It points here. The reef is not angry; it is being herded toward a beacon. |
| 8 | Bloomwild | "Seeds of the archive" | The seeds carry tiny copies of other worlds inside. Someone is collecting. |
| 9 | Dunehold | "The ruins remember" | The ruins are an old Archive outpost. A mural shows the Archivist and its archive in a rainbow nebula. |
| 10 | Lumenfall | "The Archive" | The Archivist shows every world it copied, ours too. Its heart breaks; the copies fade like lights into stars. |

Note text (three a planet) is written when each planet is built, in today's short style. The comic beats (opening,
one per planet, finale, hero cameos) are the later update (memory: comic-story-idea), not launch.

---

## 6. How the other modes mix families

**Safety rules for every mode:**
1. **Toughness always comes from the player's own stage**, never the family's home planet.
2. An **unmet** family (home planet not reached) **never fills more than a quarter of a fight** before stage 40, and at
   most half after that.
3. An unmet family's **habit runs at half strength** (smaller schools, shorter vines, slower ripples).
4. **Unmet planet bosses** appear only in Boss Rush from lap 2 or Expedition 9+.
5. The Codex marks a family "Seen" the first time it shows up anywhere. No text on the fight screen.
6. **Nothing unmet before stage 16.**

| Mode | Today | With 10 families (follows rules 2 and 6) |
|---|---|---|
| **Expedition** | Each stage rolls a lead family from all 6; a second family from expedition 3 | Each Expedition planet gets a **home family**, always a MET one. Expeditions 1-4: second family met only (before stage 16) or unmet at 25%. Expeditions 5-8: home met, unmet only as the second family at 25%. Expedition 9+: unmet up to half, unmet bosses allowed. |
| **Horde** | Met families; boss_at cycles bosses of met families by area_index | Met families as now; families 7-10 join the boss cycle once reached (already true via area_index). From stage 16, every 5th wave a **visitor pack** (unmet allowed, within the quarter cap). |
| **Boss Rush** | line() = young then grown per family (12 entries); from lap 1 every round is a PAIR (PAIR_GAP 5) with LATE_HP 1.22 compounding | **Keep today's shape.** line() grows to young + grown for each family (20 entries), filtered: unmet families' young (mini) bosses only from lap 2, unmet grown (planet) bosses only from lap 2 (rule 4). Lap 1 is therefore only met families, as today. Longer line = pairs and LATE_HP start later: score scale and milestone pay **[balance pass]**. |
| **Today's Mission** | A scenario a day | A **family of the day**, rotating through **met** families only until stage 40; after 40 an unmet one may visit at most a quarter of the fight. |
| **Events** | Weekly event at a stage | The invading family rotates through **met** families until stage 40; after that an unmet one may invade as a quarter-share visitor, never the whole fight. |
| **Elite** | The campaign again, harder | Campaign order and families, stages up to max_stage(). |

**Past stage 60, per mode:** Elite uses its stage (up to max_stage()) and that stage's planet family. Horde uses the
player's campaign stage for toughness and met families. Boss Rush toughness comes from the player's stage, clamped to
max_stage(). The daily clamps to max_stage(). **MIX_ALL_FROM** (the endgame "every family mixes") is dead code today
(nothing reaches past 60) and stays dead at 100; it is set to 100 and left for a post-100 endgame.

---

## 7. What changes in code (small steps)

Each step ends with smoke OK and a commit. The switch is `StageData.CAMPAIGN_100` plus a per-planet open check.

| Step | What | Where |
|---|---|---|
| 1 | **Counts behind functions.** Add StageData.area_count() (6 or 10) and max_stage() (60 or 100), read from the switch and the open check. Replace every AREAS.size(), SECTORS.size() and MAX_STAGE read with them BEFORE any data grows. Generalise boss_id to read FAMILY_BOSS by planet. | stage_data.gd, stage_map.gd (bands, chunks), campaign.gd (star chests), goals.gd, unlocks.gd (planet teasers), battle.gd ("Planet %d of %d", stage+1 checks), sources.gd, runs.gd, codex.gd; grep the rest |
| 2 | **Data to 100, one atomic change.** AREAS +4, SECTORS +8, MAX_STAGE 100 (read only through max_stage()), COIN_PAY rows, FAMILY_ROLES / FAMILY_BOSS / FAMILY_COUNT / UNIT_FROM +4, family lists REEF / BLOOM / DUNE / LUMEN, **heroes.gd FAMILIES +4 rows** (section 3), **campaign.gd STORY +4 planets** (placeholder notes), **runs.gd FAMILIES 6 -> 10, FAMILY_EASE and FAMILY_HIT +4 entries**, battle.gd runner family (around line 8184). **New smoke check:** loop stages 1-100 calling Heroes.family, Campaign.note_open, StageData.waves and boss_id; must not error. | stage_data.gd, heroes.gd, campaign.gd, runs.gd, battle.gd, tools/dev/smoke.gd |
| 3 | **Stand-in families (dev-only).** New enemy ids drawn with an older family's pieces, tinted, only when DevTools.on. **Smoke fails if any open planet uses a stand-in id.** | stage_data.gd ENEMIES, enemy_rig.gd, smoke.gd |
| 4 | **New moves**, one family at a time, each with its contract row (section 4) and AUTO answer. Soak traits confirmed by Rudy first. | battle.gd (_update_enemies), autopilot |
| 5 | **Four habits** in the FAMILY WAYS block, each with a dial and SIM_WAYS off switch. Vines measured on/off before art. | battle.gd FAMILY WAYS, tools/balance_sim.gd |
| 6 | **Seven boss fights** (all but the Archivist), like the Thornwing. | battle.gd boss blocks, enemy_rig.gd draw_* |
| 7 | **Campaign:** real STORY notes (+ the "One last signal" note), star chests, Campaign trail and map to 10 planets, Codex entries and "Seen". | campaign.gd, stage_map.gd, codex.gd |
| 8 | **Modes:** home family per Expedition planet and the unmet-share rule, Horde visitors, Boss Rush line filter, Today's Mission and event rotation (section 6). | runs.gd, horde.gd, bossrush.gd, promotion.gd, events.gd |
| 9 | **Unlocks, achievements, save:** "next up: Tidewell" teaser at 60; achievements (below); save migration (below). Open planets one by one as their art is complete. | unlocks.gd, achievements.gd, save migration, whats_new.gd |
| 10 | **Tools:** balance_sim and expedition_sim to 100, fight_capture per new family, modes_check over all 10. | tools/ |
| 11 | **The big balance pass** (deferred): health curve 60-100 (about 3.2x at 100), income 60-100, FAMILY_COUNT >= 0.8, Boss Rush score and pay, star doors (decision 8), all modes. | BALANCE.md |
| 12 | **Comics** (after launch): the comic player, then Luna's panels. | new comic.gd |
| 13 | **The Archivist** (own step): lift the three echo attacks into functions, the 4 mirror patterns, the heart. | battle.gd |

**Save and names.**
- One-time migration: if stage_unlocked == 61 and selected_stage (and stage_std) == 60, move them to 61 so Home
  offers Tidewell and its arrival note (battle.gd only moves them when stage+1 <= MAX_STAGE).
- Achievements are tied to Play Games ids, so names are fixed before the store listing (decision 9). Proposal: keep
  planet_6 AND its name "Sky Defender" (earned under that name; it just means the Sentinel World now). New ids:
  planet_7 "Calm Seas" 70 pts, planet_8 "Weed Killer" 80, planet_9 "Sand Walker" 90, planet_10 "World Keeper" 100,
  plus campaign_100 "Archive Breaker" 100.
- Other keys are safe: stage_unlocked is a number, story notes are keyed "planet/note", Codex "Seen" is a new key with
  a safe default.

---

## 8. Luna's art, per planet

Every effect and enemy state is a Luna picture; code only adds a tint, scale, pulse or fade on top of her picture.

| Planet | Enemies (whole + moving pieces + second states) | Effects (Luna pictures) | Bosses | Skies, planet | Total |
|---|---|---|---|---|---|
| Tidewell | Glint, Glint leader fin, Jelly Bell (+ squeeze), Puffer (+ inflated, + spines), Manta (+ path line), Polyp: about 16 | needle, ring wave (claw), light shaft, bubble splash: 4 | Shellmaw: body, shell closed, claw, open weak point, slam wave (6); Lanternmere: bell, bell open, 3 tentacle columns, Jelly drop (7) | 2 skies, planet: 3 | **about 36 + 2 shot pieces = 38-45** |
| Bloomwild | Whirlseed (+ wing), Podling (+ cracked), Pod x1, Lobber (+ lean), seed, Snapjaw (+ open jaws), Rootling, vine (3 lengths), Burr: about 18 | vine growth stages (3), pollen cloud with gap, root burst: 5 | Snarlbloom: head, vine neck, sweep warning, seed fan (5); Corolla: centre, petal closed, petal open, pollen cloud (6) | 3 | **about 45-50** |
| Dunehold | Skipper (+ dust puff), Shellback (+ curled), Sandcaster (+ throw), sand fan, Serpent head + piece, Grit, burrow ripple, sand cloud: about 16 | ripple, sand cloud, sand fan, heat shimmer: 4 | Gnomon: body, dial, sunbeam, shadow (5); Sandcoil: head, body piece, tail, sand burst (6) | 3 | **about 45-50** |
| Lumenfall | Flicker, Twinlight (+ glowing survivor), light thread, Prism Eye (+ trail), Fold (+ folded), Wisp, Mimic shimmer overlay: about 12 | thread snap, revive flash, prism shot: 3 | Loom: body, thread, net piece (5); Archivist: body, 4 mirror shot pictures, heart closed/open, echo frame (10) | 3 | **about 45** |

**About 180-200 pictures for four planets** (up from the 140 first guessed). Comics (about 30 panels) are out of
launch scope.

**Measured gate (decision 6):**
1. **Tidewell test:** zone A sky + Glint + Jelly Bell. Cut them in, capture a real fight, check bright enemies read on
   a bright sky.
2. Time the **full Reef family** (enemies, effects, both bosses, skies, planet) from the test's OK, counting redo
   rounds (memory: art-redo-over-workaround).
3. **If Reef is in within about 2 weeks: plan for 100. If not: launch with 80** (Tidewell and Bloomwild), and add
   Dunehold and Lumenfall as an update. This replaces "decide in mid-January".

Briefs follow the usual rules: standalone, exact file names, plain black background, whole picture then "erase
everything else" for pieces, pushed to luna/ on GitHub (references reach her only that way).

---

## 9. Risks

| Risk | What we do |
|---|---|
| **Art volume** (about 200 pictures next to the Expedition planets, skins, poses, nav pieces) | The measured gate above; one planet at a time; no planet opens with stand-ins. |
| **Phone speed** (schools, pieces, vines, threads) | Hard caps in the move contract. Measure each family on the phone (SurfaceFlinger timestats) before the next. |
| **Bright skies hide enemies** | The Tidewell test first; darker rims; sky softer near the middle. |
| **Too many new rules** | One habit per family, one soak per family; new units ease in by UNIT_FROM. |
| **Harder hits instead of more enemies** | The difficulty rules in section 4; FAMILY_COUNT >= 0.8 measured. |
| **AUTO safer than by hand** | Each AUTO answer measured human vs auto in balance_sim before the family's art. |
| **Balance past 60** | Deferred to one big pass; stages 45-60 are already too hard (KNOWN OPEN 1). |

**Build order:**
1. Plumbing (steps 1-3): 100 stages playable in dev with stand-ins; players still see 60. One or two sessions.
2. Luna: Tidewell test brief (in parallel). Then the gate.
3. Reef: contract, moves, habit, bosses (steps 4-6 for one family). Then its art; then Tidewell may open.
4. Bloom, then Dune and Lumen if the gate says 100.
5. Story, Campaign map, Codex (step 7); modes (step 8); unlocks, achievements, migration (step 9).
6. The Archivist (step 13), tools and the balance pass (steps 10-11).
7. Comics after launch.

---

## 10. Decisions for Rudy (all nine approved as recommended, 4 Dec)

| # | Question | My recommendation |
|---|---|---|
| 1 | Shape: 10 planets of 10 stages? | **10 x 10.** |
| 2 | New planets after the Sentinel World, or mixed in? | **After.** |
| 3 | Should the old six also get brighter? | **Not now.** Later, one brighter second sky for two of them. |
| 4 | Story: the Sentinel reports to the Archivist, a maker who copies worlds? | **Yes.** Every old note stays true; the cliffhanger is a new note. |
| 5 | How early can other modes show unmet families? | **From stage 16**, at most a quarter before stage 40, met families only in Boss Rush lap 1 and Today's Mission / Events until 40. |
| 6 | Launch scope? | **The measured gate:** 100 if the full Reef family lands within about 2 weeks of the test, else 80 at launch. Comics after launch. |
| 7 | The one shot-soaking trait per family: Shellmaw's shell (boss), Podling split, Shellback curl, Twinlight revive (once, half health). OK? | **Yes**, with Bubbler and Dunewraith dropped. |
| 8 | Star doors (gates.gd DOOR tops out at pilot level 55, star 10): stages 61-100 add about 3.2x enemy health with no new ceiling. | Either **add Mythic doors** at the pilot levels reached around stages 70-100, or **keep the ceiling** and let gear and buildings carry it. My pick: decide in the balance pass after measuring, leaning to added doors. |
| 9 | Achievement names (fixed with Play Games ids): keep "Sky Defender" on planet_6, new planet_7..10 and campaign_100 as in section 7? | **Yes**, settle before the store listing. |

---

## 11. Changed after review (2026-12-04)

A review found 18 problems. All 18 were real and are fixed above; none was skipped. In short:
- Roles: four wave roles only; habits ride inside a role; small pieces are `spawns`; Rootling is "spawned by".
- Step 2 now grows every six-family table at once (heroes.gd FAMILIES, campaign.gd STORY, runs.gd tables,
  battle.gd runner family) with a stage 1-100 smoke loop; step 1 adds area_count() / max_stage() first.
- Elements written as heroes.gd rows with ids; each element weak/resisted on at most 2 planets.
- Mode table made to obey the safety rules row by row; Boss Rush keeps today's line/lap/pair shape.
- One soak trait a family (Bubbler and Dunewraith dropped), no hero-chasing threats (Snapjaw lunges at where the hero
  was 1 s ago, with a tell; Sandcaster and Gnomon aim at the base), FAMILY_COUNT >= 0.8.
- Vine rules (one lane, hero shots only, health, cap, AUTO answer) to measure before art.
- Archivist: one mirror pattern per weapon class; phase 2's three reused attacks named; its own step 13.
- Art recounted with every state and effect as a Luna picture (about 200); a measured 2-week gate for 80 vs 100;
  comics out of launch scope; planets open only on full Luna art, stand-ins dev-only with a smoke check.
- Story: the cliffhanger is a new note (STORY[6] at 0), not a rewrite of "5/2".
- Save: migration for players parked at stage 60; achievement names kept and new ids listed.
- Dropped the stale pilot-cap item (turrets.gd has no cap since 2026-12-02); DOOR made decision 8.
- Per-mode stage source past 60 written; MIX_ALL_FROM stays dead until a post-100 endgame.
- Names: "The Prism Veil" -> **Lumenfall** (clashed with Prism Depths and the Dust Veil stage), the Echo family ->
  **Lumen** (clashed with the Echo Vault stage), Glimmer -> **Wisp**, zone A "Veil Edge" -> "Halo Gate"; new names
  checked against SECTORS stage names, enemy names, heroes and the Codex.
- Every new move has a contract row (fields, kill/pay, cap, AUTO answer).
