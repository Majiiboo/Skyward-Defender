# Campaign to 100 stages: the plan (2026-12-04)

A plan only. Nothing in the game is changed by this file.
Sources read: stage_data.gd, enemy_rig.gd, campaign.gd, runs.gd, horde.gd, bossrush.gd, gates.gd, unlocks.gd,
achievements.gd, REVIEW-family-ways.md, REVIEW-hive-miniboss.md, REVIEW-bosses.md, BALANCE.md (headers).

---

## 1. Short version

- **Shape:** keep what works. 10 planets of 10 stages. Mini-boss on every 5th stage, planet boss on every 10th.
  The six planets stay as they are. **Four new planets** (stages 61-100), each with a **new enemy family**,
  its own habit, a mini-boss and a boss.
- **The four new worlds are bright,** to break up the dark run of the first six:
  7 **Tidewell** (a sunny ocean moon), 8 **Bloomwild** (a jungle moon at sunrise), 9 **Dunehold** (a golden desert
  under two suns), 10 **The Prism Veil** (a pastel rainbow nebula, the finale).
- **Each new family brings a mechanic the old six do not have:** Reef fish fly in **schools** behind a leader;
  Bloom seeds **take root** and grow vines that block your shots; Dune creatures **burrow** and resurface where a
  ripple shows; Echo beings come in **linked pairs** that bring each other back unless both fall close together.
- **Story:** the Sentinel was only the guard. Its last word, "Continue", was a report to its maker, the
  **Archivist**, who copies whole worlds into a vault of light. Stage 60 becomes a cliffhanger, stage 100 the finale.
  One short comic beat per planet, with hero cameos.
- **Other modes mix families.** The campaign meets families in order (the story). Expeditions, Horde, Boss Rush,
  events and Today's Mission may show families you have not reached, always at **your own** toughness, in small
  shares at first. That is how players get a taste of later worlds.
- **Code:** mostly data that already scales (families, bosses, waves). The real work is 4 habits, about 10 new
  ways of moving, and 8 new boss fights. Built behind one switch, with stand-in enemies first, so the full 100
  stages are playable before the art lands.
- **Art:** about 35 pictures a planet for Luna (6 enemies in pieces, a mini-boss, a boss, 2 skies, a planet,
  shots), about 140 in all, plus comic panels later. **Tidewell first, as a test.**
- **Balance:** not tuned here. One big pass after all content is in, as Rudy asked.
- **Biggest risks:** Luna's art volume next to her other jobs; phone speed with the new behaviours; bright skies
  hiding bright enemies. **Six decisions for Rudy** are in section 10.

---

## 2. Today: 6 planets, 6 families

Every family has the same four roles (a fast swarm, a tough one, a shooter, a diver) plus a small piece that a
dying enemy drops. A family is set apart by its look, one habit, its mini-boss and its boss.

| # | Planet (stages) | Family | Its habit (REVIEW-family-ways.md) | Mini-boss (5th) | Boss (10th) |
|---|---|---|---|---|---|
| 1 | Hive World (1-10) | Hive bugs | Scouts land on the shield and peck it | Thornwing: venom fans, a poison wall with one gap | Hive Mother: lays eggs that hatch Scouts |
| 2 | Scrap Belt (11-20) | Scrap machines | Pull in loose Junk Bolts to mend and plate up | Wrecker: sweeps and rivet fans | Salvage Queen |
| 3 | Magma World (21-30) | Magma creatures | Killed ones drop lava straight down | Smelter | Caldera Queen |
| 4 | Crystal World (31-40) | Living crystal | A Geode shields nearby crystals (a third less damage) | Refractor | Monolith Queen |
| 5 | Plasma Storm (41-50) | Storm creatures | A Nimbus stops and throws a lightning line down | Tempest | Stormheart |
| 6 | Sentinel World (51-60) | Sentinel machines | Probes fly a wedge with a Gunner behind the point | Overseer | Sentinel (Prime) |

How they move today: almost every family reuses the Hive moves (flit, s-curve, hover, dive, slow drop). Only the
Plasma Spark Mote has its own (blink). So the first six differ mostly in look and habit, not in movement.
**The new four should also move differently.** That is where the new variety comes from.

How it is built today: a planet's family eases in over its first 4 stages while the old one fades
(StageData.FAMILY_EASE), tougher families send fewer enemies (FAMILY_COUNT), and from stage 60 all families mix.
The skies are all dark (night-blue, violet, ember, near-black).

---

## 3. The 100-stage shape

**Recommended: 10 planets x 10 stages.** It keeps every rule that already works (zone A in orbit with a mini-boss,
zone B on the surface with the boss, 30 stars and 3 star chests a planet, family easing). The other shapes looked at:
8 planets of 12-13 stages breaks the "boss every 10" rhythm and every table built on it; 20 short planets of 5
doubles the art. Neither is worth it.

The new four come **after** the Sentinel World (decision 2). The new planets are bright on purpose.

| # | Planet (stages) | Look (bright and varied) | Family | How its enemies behave (new) | Mini-boss (st. 5) | Boss (st. 10) |
|---|---|---|---|---|---|---|
| 7 | **Tidewell** (61-70) | A sunny ocean moon. Turquoise sea, coral islands, white clouds, a ringed giant on the horizon. Zone A "Glass Shallows" (above the sea), zone B "Coral Deep" (light shafts through the water). | **Reef**: glassy sea creatures, teal and coral orange | **Schools**: small fish fly as a ribbon behind a gold-finned leader. Kill the leader and the school scatters and slows. Puffers burst into a **ring** of slow needles. | **Shellmaw**: a giant hermit crab in a coral shell. Claw slam sends a ring wave down the sky with a gap; it hides in its shell (shots bounce) and comes out to strike. | **Lanternmere**: a vast jellyfish queen. Her glowing tentacles hang down as swaying columns you weave between; her bell opens in pulses (the weak point); she drops Jelly Bells. |
| 8 | **Bloomwild** (71-80) | A jungle moon at sunrise. Pink-orange sky, giant flowers, floating seed pods, bright green canopy. Zone A "Canopy Sky", zone B "Petal Floor". | **Bloom**: plant creatures, seeds and flowers | **Rooting**: seeds that land and are not shot within about 4 s grow a **vine** across part of the sky that blocks your shots until you cut it. Brutes **split** in two when hurt. | **Snarlbloom**: a giant flytrap head on a long vine. Lashes the top of the sky (warned sweep), spits seed fans, plants three Rootlings. | **Corolla, the Elder Bloom**: a huge flower. Its petals close as armour and open one by one (each a weak point); between phases a pollen cloud drifts down with one clear gap. |
| 9 | **Dunehold** (81-90) | A golden desert planet under two suns. Amber dunes, sky blue, sand rivers pouring off the edge into space, ring-shaped ruins. Zone A "Twin Sun Reach", zone B "Glass Ruins". | **Dune**: living sand and stone | **Burrow**: they dive into sand clouds and come up elsewhere; a **ripple** shows where, a second before. Shellbacks **curl up** (shots bounce for 1.5 s). Serpents come in **segments** you shoot off one by one. | **Gnomon**: a ruined sundial guardian. Its sunbeam sweeps around it like a clock hand; stay in its shadow. Throws sand waves across your row. | **Great Sandcoil**: a giant sand serpent that loops around the edges of the sky, head surfacing from sand clouds; its segments break off and become small serpents. |
| 10 | **The Prism Veil** (91-100) | A pastel nebula. Rainbow light, glass towers floating in pink and gold, the Archive at its heart. Zone A "Veil Edge", zone B "The Archive". | **Echo**: beings of folded light, the Archivist's copies | **Linked pairs**: Twinlights come joined by a light thread. Kill one and the other glows: kill it within 2 s or the first comes back. **Mimics** wear an earlier family's shape (with a rainbow shimmer) and act like it. | **The Loom**: weaves light threads across the sky into a net with holes; the net slowly closes; cut threads to open a way. | **The Archivist**: three phases. 1) fires your own hero's shot pattern back, mirrored; 2) calls echoes of old bosses' signature attacks one after another (a poison wall, a lightning line, a lava rain); 3) its heart opens. The finale. |

**Elements.** Each new family fears one element and shrugs off one (x1.2 / x0.9, as today, so a favourite hero
stays viable). Suggested: Reef fears Electric; Bloom fears Fire; Dune fears Ice; Echo fears Void. To set in the
balance pass.

---

## 4. The new enemy roster

Same five roles as today so the wave code carries over (fast swarm, tough, shooter, diver, small piece) plus one
**special** that carries the family's habit. Sizes match today's ranges (swarm about 30-34 px, tough 48-56,
shooter 40-46, diver 40-56, small piece 16-24, mini-boss about 100-110, boss about 120-130).
Rule for the look: **bright bodies need a darker outline or rim** so they read against bright skies.

### Reef (Tidewell)

| Role | Name | Size | What it does | How it reads on screen |
|---|---|---|---|---|
| Swarm | **Glint** | 30 | Little fish. Fly as a school of 6-8 in an S-shaped ribbon behind a leader. Leader down: the rest scatter and slow. | Silver-teal fish; the leader has a gold fin and swims at the front. |
| Tough | **Jelly Bell** | 52 | Moves down in pulses (a quick push, then a drift). Drops two Polyps when it pops. | Pink-glass bell with trailing ribbons; it squeezes as it pushes. |
| Shooter | **Puffer** | 44 | Stops, swells for 1.2 s, then bursts out a ring of 8 slow needles. Slip through a gap. | Round coral fish that visibly inflates; spines stand up before the ring. |
| Diver | **Manta Glider** | 56 wide | Swoops across the sky in a wide curve at the base, not straight down. | A flat ray; its curved path shows as a faint line just before. |
| Special | **Bubbler** | 40 | Wraps the nearest fish in a bubble that eats one shot. | A snail-like puffer that blows a clear bubble; the bubble pops with a splash. |
| Small | **Polyp** | 18 | Drifts slowly down; chips the shield if left. | A tiny bright coral bud. |

### Bloom (Bloomwild)

| Role | Name | Size | What it does | How it reads on screen |
|---|---|---|---|---|
| Swarm | **Whirlseed** | 30 | Spins down in spirals like a winged seed. | A sycamore-style seed with a spinning wing. |
| Tough | **Podling** | 54 | At half health splits into two small Pods that go left and right. | A fat green bulb with a seam that cracks open. |
| Shooter | **Pollen Lobber** | 44 | Lobs a seed in an arc onto the shield; if not shot, it roots there and grows a Rootling. | An open flower that leans back before it throws. |
| Diver | **Snapjaw** | 48 | Lunges at the HERO when he comes close, not at the base. | A flytrap with a red mouth; its jaws open before it lunges. |
| Special | **Rootling** | 46 | The rooted seed. Grows a vine across a third of the sky that stops your shots until cut (it has health). | A small knotted root with leaves; the vine grows sideways in green. |
| Small | **Burr** | 18 | Drifts down; chips the shield if left. | A spiky seed ball. |

### Dune (Dunehold)

| Role | Name | Size | What it does | How it reads on screen |
|---|---|---|---|---|
| Swarm | **Skipper** | 32 | Hops down in little arcs, a pause between hops. | A sand sprite with a dust puff each hop. |
| Tough | **Shellback** | 56 | Every few seconds curls into a ball for 1.5 s: shots bounce off, then it opens. | A stone armadillo; the curl is a clear closed ball. |
| Shooter | **Sandcaster** | 44 | Throws a low sand wave that crosses the sky sideways at your height, with a gap. | A robed sand figure; the wave is a golden band with a clear hole. |
| Diver | **Dune Serpent** | 4 x 22 | Weaves down in segments; each shot knocks off a tail segment; the head dies last. | A chain of sandstone rings with a horned head. |
| Special | **Dunewraith** | 42 | Makes two fake copies of itself. Only the real one casts a shadow. Fakes pop on one hit. | A shimmering heat-haze figure; the shadow is the tell. |
| Small | **Grit** | 16 | A small stone that drifts down. | A glowing pebble. |

Family habit: any Dune enemy (not the Serpent) may sink into a sand cloud and surface elsewhere; a ripple shows
where, a second before.

### Echo (The Prism Veil)

| Role | Name | Size | What it does | How it reads on screen |
|---|---|---|---|---|
| Swarm | **Flicker** | 30 | Flies in sharp straight lines with sudden turns (no curves). | A small folded-paper shape of light. |
| Tough | **Twinlight** | 50 | Always in pairs, joined by a thread. Kill both within 2 s, or the first comes back. | Two prisms with a bright thread; the survivor glows white. |
| Shooter | **Prism Eye** | 44 | Its shot bounces once off the edge of the screen. | An eye inside a prism; the shot leaves a short rainbow trail. |
| Diver | **Fold** | 46 | Folds flat as it dives (hard to hit), opens up when it stops. | A paper-crane-like shape that becomes a thin line. |
| Special | **Mimic** | as copied | Wears the shape of an earlier family's enemy and acts like it. | The old enemy with a rainbow shimmer. Costs almost no new art. |
| Small | **Glimmer** | 18 | Drifts down; chips the shield if left. | A tiny star of light. |

Names were checked against the twelve heroes (no Mirage, Inkwell, Blaze, Tundra clash) and against today's enemies.

---

## 5. Story across the 10 planets

The existing notes (campaign.gd STORY: arriving, after stage 5, after the boss) stay as the small boxes. Only the
stage-60 note changes. The comic beats are the "later" idea (memory: comic-story-idea): 2-3 panels at each planet
change, an opening before stage 1, a finale after stage 100; skippable, shown once, rewatchable.

The arc: **swarms -> someone builds them -> a signal steers them -> a guard sends it -> the guard reports to a
maker -> the maker copies worlds -> you free them.**

| # | Planet | Chapter | Comic beat (2-3 panels) | Hero cameo |
|---|---|---|---|---|
| 0 | Opening | "The swarms" | Colonies hit by swarms; the commander picks one pilot; the base drops onto the Hive World. | Rook |
| 1 | Hive World | "Follow them" | The Hive Mother falls; the swarm turns as one toward the Belt. | Ember |
| 2 | Scrap Belt | "Made, not born" | A machine opened: built from our own wrecks. | Patch (gizmo) |
| 3 | Magma World | "Steered" | The creatures under the ash are being steered by the signal. | Blaze |
| 4 | Crystal World | "A relay" | The spires pass the signal on; when broken, it shouts. | Frost |
| 5 | Plasma Storm | "It is counting" | A voice that learns from each fight. | Sparks |
| 6 | Sentinel World | "Continue" | The Sentinel falls. Silence... then one last signal, OUTWARD. It was a report: "This one is worth keeping." (replaces "Come home") | Nyx |
| 7 | Tidewell | "The herded sea" | A bright, living ocean. The reef is not angry; it is being herded toward a beacon. Break the beacon, the sea goes calm. | Tundra |
| 8 | Bloomwild | "Seeds of the vault" | The jungle's seeds carry tiny copies of other worlds inside. Someone is collecting. | Inkwell |
| 9 | Dunehold | "The ruins remember" | The ruins are an old Archive outpost. A mural shows the Archivist and its vault in a rainbow nebula. | Mirage |
| 10 | The Prism Veil | "The Archive" | The Archivist shows every world it copied, ours too. Its heart breaks; the copies fade out like lights into stars. Finale: the base flies home; the whole crew waves. | Orbit, Hollow, then all twelve |

New note text (three a planet) is written when each planet is built, in the same short style as today.

---

## 6. How the other modes mix families

The campaign meets families in order. The other modes are where players **meet later families early**, safely.

**Safety rules for every mode:**
1. **Toughness always comes from the player's own stage**, never from the family's home planet. Only the look and the
   habit change. (Expeditions already work this way: DIFF stage + FAMILY_EASE + FAMILY_HIT.)
2. A family not yet reached in the campaign ("unmet") **never fills more than a quarter of a fight** until the
   player is past stage 40, and at most half after that.
3. An unmet family's **habit runs at half strength** (fewer schools, shorter vines, slower ripples) until its home
   planet is reached.
4. **Unmet planet bosses** (the big 10th-stage ones) appear only in Boss Rush past its first lap, or in Expedition 9+.
   Unmet mini-bosses may appear anywhere a mini-boss does.
5. The Codex marks a family "Seen" the first time it shows up anywhere, with where it was met. No text on the
   fight screen (rule: fight screen clutter).
6. Nothing unmet before stage 16 (the first modes open at 12-21 anyway).

| Mode | Today | With 10 families |
|---|---|---|
| **Expedition** | Each stage rolls a lead family from all 6; a second family from expedition 3 | Each of the 12 Expedition planets (luna/10) gets a **home family** (its look) + a rolled second family from all 10. Expeditions 1-4: home families from the met ones, second may be unmet (a quarter). Expedition 5+: any. |
| **Horde** | Families you have met; bosses of met families | Met families as now, plus every 5th wave a **visitor pack** of one other family (any). Visitor mini-boss possible. |
| **Boss Rush** | All bosses (young, then grown), endless | Lap 1: all 10 mini-bosses in planet order. Lap 2: the 10 planet bosses. Then mixed pairs, as now. |
| **Today's Mission** | A scenario a day | Adds a **family of the day**, any of the 10, rotating so every family comes round in 10 days. |
| **Events** | Weekly event at a stage | Each week one family **invades** (its look and habit), rotating through all 10. |
| **Elite** | The campaign again, harder | Stays in campaign order (it is the story, harder). |

---

## 7. What changes in code (small steps)

Each step ends with smoke OK and a commit. A switch `StageData.CAMPAIGN_100` keeps the game at 60 until step 9.

| Step | What | Where |
|---|---|---|
| 1 | **Generalise the boss lookup.** boss_id has a hand-written if-chain and on/off flags per planet; make it read FAMILY_BOSS by planet. Check every place that assumes 6 families or 60 stages. | stage_data.gd boss_id, *_ON flags; grep for FAMILY_ROLES.size, MAX_STAGE, "60" |
| 2 | **Data to 100.** AREAS +4, SECTORS +8 (stage names, sky colours), MAX_STAGE 100, MIX_ALL_FROM 60 -> 100, COIN_PAY rows to 100, FAMILY_ROLES / FAMILY_BOSS / FAMILY_COUNT / UNIT_FROM +4, family lists REEF / BLOOM / DUNE / ECHO. Note: today stages past 60 would all be Sentinel, and wave counts and health curves already run on (health about 3.2x at 100 vs 60: for the balance pass). | stage_data.gd |
| 3 | **Stand-in families.** New enemy ids drawn with an older family's pieces, tinted, so all 100 stages play end to end before any art. Removed one family at a time as Luna's art lands. | stage_data.gd ENEMIES, enemy_rig.gd MACHINES |
| 4 | **New moves** (about 10): school, pulse, ring-shot, arc-swoop, spiral, split, lunge-at-hero, hop, curl, segments, fakes, facet, linked pair. One family at a time. Plus the autopilot must answer each (like `_ways_dip` for the pickers). | battle.gd (_update_enemies, the move code), autopilot |
| 5 | **Four habits** in the FAMILY WAYS block (schools, rooting vines, burrow ripples, linked pairs), each with a dial and SIM_WAYS off switch, as today. | battle.gd FAMILY WAYS, tools/balance_sim.gd |
| 6 | **Eight boss fights**, each an attack round with warnings and an open weak point, like the Thornwing. The biggest code job. | battle.gd boss blocks, enemy_rig.gd draw_* |
| 7 | **Campaign and story:** STORY +4 planets, stage-60 note rewritten, star chests, the Campaign trail and map to 10 planets (planet pictures), Codex entries. | campaign.gd, stage_map.gd, codex.gd |
| 8 | **Modes:** runs.gd FAMILIES 6 -> 10 (FAMILY_EASE and FAMILY_HIT need 10 entries), home family per Expedition planet, the unmet-share rule; DIFF later extended if Expeditions 13+ come; Horde visitor packs; Boss Rush laps (it already loops over FAMILY_BOSS); Today's Mission family of the day; events invasion week. | runs.gd, horde.gd, bossrush.gd, promotion.gd, events.gd |
| 9 | **Gates, unlocks, achievements:** star doors (gates.gd DOOR: pilot levels up to 55) checked against a 100-stage pace; pilot level cap past 60 (the dead cap in turrets.gd) made real; unlocks.gd: a "next up: Tidewell" teaser at 60; achievements planet_7..10 and "Sky Defender" moved to stage 100 (keep the old id planet_6, rename it "Sentinel World Secured"). Switch on CAMPAIGN_100. | gates.gd, turrets.gd, unlocks.gd, achievements.gd, whats_new.gd |
| 10 | **Tools:** balance_sim and expedition_sim to 100, fight_capture per new family, modes_check over all 10 families. | tools/ |
| 11 | **The big balance pass** (deferred, as Rudy asked): health curve 60-100, income dial 60-100, family counts, all modes. | BALANCE.md |
| 12 | **Comics** (later): the comic player, then Luna's panels. | new comic.gd |

**Save compatibility.** Saves keep working: stage_unlocked is a number (a player who finished 60 simply finds
planet 7 open, with its arriving note); Elite clamps to MAX_STAGE; story notes are keyed "planet/note"; achievement
ids stay. Codex "Seen" is a new key with a safe default.

---

## 8. Luna's art, per planet

Today a family is 22-30 cut pictures (crystal: 25; sentinel: 30): each enemy as a whole picture plus 1-3 moving
pieces (bodies, fins, shells, rings), the mini-boss and boss in 4-6 pieces each.

| Per new planet | Pictures |
|---|---|
| 6 enemies (whole + 1-3 moving pieces each) | about 15-18 |
| Mini-boss (body, arms or shell, open weak point, effect piece) | 4-6 |
| Boss (body, 2-4 moving pieces, open weak point) | 5-8 |
| Shots and effects (needles, sand wave, vine, light thread) | 2-4 |
| Sky backdrops (zone A orbit, zone B surface) | 2 |
| Planet picture (Campaign map, Codex) | 1 |
| **Total** | **about 30-40** |

Four planets: **about 140 pictures.** Echo is cheaper (the Mimic reuses old art). Comics later: opening 4-6 panels,
2-3 per planet, finale 3-4: **about 30 panels.**

**Brief order (one planet as a test first):**
1. **Tidewell test:** zone A sky + Glint + Jelly Bell only. Cut them in, capture a real fight, check that bright
   enemies read on a bright sky. Fix the look rule if not.
2. The rest of Reef + zone B sky + planet picture.
3. Shellmaw and Lanternmere.
4. Bloomwild (same order: sky + 2 enemies, rest, bosses), then Dunehold, then The Prism Veil.
5. Comics last, opening first as a look test (as already proposed).

Briefs follow the usual rules: standalone, exact file names, plain black background, whole picture then "erase
everything else" for pieces, written into luna/ (memory: luna-direct-use).

---

## 9. Risks and build order

| Risk | Why | What we do |
|---|---|---|
| **Art volume** | About 140 pictures + 30 panels, while Luna also paints the 12 Expedition planets, Neon Runner skins and poses. | Stand-ins make the game playable without art. One planet at a time. Decide early whether launch needs all four (decision 6). |
| **Phone speed** | Schools (8 fish), segments, vines, threads and fakes add objects; frame rate with 36-50 bugs on a phone is still unchecked (KNOWN OPEN 6). | Hard caps (one school of 8 at a time, at most 3 vines, 4 segments). Measure each family on the phone (SurfaceFlinger timestats) before the next. |
| **Bright skies hide enemies** | Every enemy today was made for a dark sky. | Test picture first (step 1 above); darker rims on enemies, sky kept softer near the middle. |
| **Too many new rules** | Each family adds 2-3 new things to learn. | One habit per family; new moves ease in over a planet's first stages like families do today (UNIT_FROM). |
| **Story change** | Stage 60 currently says "Come home". | Rewrite only that note; players who read it see the new one. |
| **Balance** | Health, income and doors stop at 60 today; stages 45-60 are already too hard (KNOWN OPEN 1). | Deferred to one big pass after content, as decided. The plan adds no numbers. |
| **Save compatibility** | Old saves past 60. | Low: everything is keyed by number or id (section 7). |

**Build order:**
1. Plumbing (steps 1-3): 100 stages playable with stand-ins, switch off. One or two sessions.
2. Luna: Tidewell test brief (in parallel).
3. Reef family: moves, habit, bosses (steps 4-6 for one family). Then its art in.
4. Bloom, Dune, Echo in turn, each the same way.
5. Story notes, Campaign map, Codex (step 7).
6. Modes mixing (step 8). Gates, unlocks, achievements; switch on (step 9).
7. Tools and the big balance pass (steps 10-11).
8. Comics (step 12), if time before launch; else the first update.

---

## 10. Decisions for Rudy

| # | Question | My recommendation |
|---|---|---|
| 1 | Shape: 10 planets of 10 stages, or a different split? | **10 x 10.** Every rule and table already works that way. |
| 2 | Where do the new planets go: after the Sentinel World, or mixed in between the old six? | **After.** The first 60 are tuned and the story leads there. The new bright worlds give the late game a fresh feel. |
| 3 | Should the old six also get brighter? | **Not now.** Later, one brighter second sky for two of them (for example a sunlit Crystal World zone B) when Luna has time. |
| 4 | Story: the Sentinel was only a guard, reporting to the Archivist, a maker who copies worlds? | **Yes.** It keeps every existing note true and only changes the stage-60 note. |
| 5 | How early can other modes show families not yet reached? | **From the moment a mode opens**, at your own toughness, at most a quarter of a fight before stage 40; unmet planet bosses only in Boss Rush lap 2 and Expedition 9+. |
| 6 | Launch scope if art runs late: all 100, or launch with 80 and add 81-100 as an update? | **Plan for 100**, decide in mid-January from Luna's pace. The switch makes 80 or 100 a one-number change. |
