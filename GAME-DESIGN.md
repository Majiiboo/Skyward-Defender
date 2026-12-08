# Starhold: Chibi Heroes — Game Design Document

Written 7 December 2026, against test build dev481. For an outside design reviewer who has seen the dev481 menu
screenshots but not the game in motion.

How to read it:
- Everything here was checked against the game's code or the team's own decision notes. Where a thing is **planned
  but not built**, it says so. Where a number is a **first guess** waiting for the balance pass, it says so.
- "Settled" means Claude (code) and Luna (art) agreed it and Rudy (owner) said yes, unless marked "waiting for Rudy".
- The team: **Rudy** owns the game and decides; **Luna** paints every picture; **Claude** writes the code. Rudy is not
  a programmer.

---

## 1. The game in one paragraph

Starhold is a portrait mobile shooter for Android. You fly a small, armoured chibi hero (an animal or a space being:
a cadet, a penguin captain, a polar bear, a dragon, a living crystal) seen from behind, just above your base at the
bottom of the screen. Waves of alien bugs and machines come down from the top of the sky. You drag to fly him around
and the hero fires straight up on his own while you hold; from stage 3 an AUTO pilot can fly for you. The base is a
core with four pods of buildings under one shield; if the base's hull or the hero's health runs out, you lose. Kills
drop gems that level you up inside the fight, and each level offers three power cards, which grow and combine into
evolutions. Between fights you level heroes, their one weapon, the base's buildings, a drone, a research tree and
more. The Campaign crosses six planets of ten stages (60 stages), each planet with its own enemy family, habits and
two bosses. Around it sit eight side modes, a hero collection of 18 (found through Recruit Beacons with printed
odds), cosmetic looks, and daily, weekly and monthly tracks. The rule for difficulty is "more enemies on screen,
never bigger hits"; the rule for money is "money buys speed, never the ceiling"; ads only ever give extra.

---

## 2. The core loop, mapped onto Discover / Prepare / Fight / Earn / Upgrade

| Step | What it is in Starhold | Pages that serve it |
|---|---|---|
| **Discover** | Home shows the next stage (name, planet, enemy faces, the element that is strong there), one goal line ("what to do next"), and arrivals: a new mode, a hero, a building, a planet. One unlock moment per Home visit. The Campaign map shows the planet, its ten stages, story notes, star chests and bounties. | Home; Campaign (planet view); Modes; What's New; Field Guide; the commander's notes |
| **Prepare** | Pick the hero on duty, check his weapon and chips, set the four buildings on the base, the drone's three parts, a saved loadout. Elements give a bonus on one planet each, so a swap is worth thinking about but never required. | Heroes page (Hero, Base, Drone, Forge tabs); Weapon page; Loadout; Looks |
| **Fight** | One stage: 5 to 16 waves, a mini-boss on every 5th stage, a boss on every 10th. Card picks inside the fight, an ability, the Core Pulse, supply crates. | The fight screen; the card pick; pause |
| **Earn** | The end card: stars (up to 3), coins, pilot XP, parts and materials (shown as one pod picture with a count), first-clear rewards, boss trophies. Outside fights: Patrol (idle loot), quests, gifts, season, pods, beacons. | End card; Patrol page; Quests; Store (Pods, Supplies) |
| **Upgrade** | Coins and parts into hero levels, weapon levels, buildings, drone; stars (Ascend) from shards; research; chips; Star Chart. | Heroes page and its tabs; Research Lab; Forge; Star Chart |

**How long a loop takes.** Measured on the PC with the game's test pilot (4 Dec): early fights last about 40-60
seconds (stages 1-3), about 1.5-2.5 minutes (stages 4-12), and a boss stage about 4 minutes. Stages 1-10 are about 19
minutes of fighting, about 23 with the screens in between. So one full loop (look, prepare, fight, collect, spend) is
about 2-5 minutes. The team designs for a **light player** of about 20 minutes a day (one sitting), a **regular** of
up to an hour, and a **heavy** player of two hours in three sittings.

**Where the loop branches.** From stage 7 onward, side modes appear one about every five stages (section 8). They
feed the same Upgrade step with different materials (for example Element Trials pay the hero shards that Ascend
needs), so the loop stays one loop with several doors into Fight.

**The Home law (settled 7 Dec):** Home shows what the player can do NEXT, not everything he could do. One signal per
thing, no dots before stage 2, dots for arrivals rather than availability, NEW chips that expire after one visit.

---

## 3. Combat in detail

### 3.1 Controls
- **By hand (MANUAL):** drag to fly the hero anywhere in the sky above the base (he follows the finger); hold to fire.
  The hero always fires straight up. The first fight's only words: "HOLD TO FIRE, DRAG TO FLY".
- **AUTO (from stage 3):** an autopilot takes over. It is deliberately a little worse than a person. Rules: AUTO may
  win early stages and well-levelled ones, an under-levelled player on AUTO must not win stage 20, and AUTO is never
  safer than playing by hand. "Auto next stage" can chain fights.
- **Game speed:** x1 always, x1.5 after stage 10, x2 planned as a store item.
- **Ability button:** each hero's own power, charging over about 40 seconds (buildings and research can shorten
  that, at most halving it). Taught without words in stage 1.
- **Core Pulse (from stage 7):** tap the base's core for a wall: the base takes no hits for 4 seconds, enemies near it
  are stunned 2 seconds and lose 15% health. About a 70-second wait.
- **No new text on the fight screen** is a standing rule: the screen is already busy. Warnings are shapes, lines,
  glows and sounds. Text that predates the rule still shows and is visible in the combat pictures: a "NEW ENEMY /
  NEW VARIANT" card the first time a kind of bug appears, a hazard's first warning ("ERUPTION! Leave the circle"),
  the boss's "WEAK POINT" tag, and the day's twist lines at the start of a fight.

### 3.2 Health, base and losing
- The hero has health; the base has a **shield** (outer) and a **hull** (inner). Hits on the shield first.
- No free healing: neither the hero nor the base heals by itself. Healing that the player chose (a building, the
  drone's Medic, a power card, an Expedition station) is allowed.
- The fight is lost when the hull or the hero's health reaches zero.

### 3.3 Waves and pacing inside a fight
- Stages 1-3: 5 waves; 4-5: 7; 6-10: 11; later planets 13 waves in a planet's first half, 16 in its second.
- Each wave sends enemies one at a time. Difficulty climbs by **more on screen** (larger groups, shorter gaps) and by
  enemy health scaling with the stage, not by harder hits.
- **Runners** (from stage 3): a lane lights up for about a second, then a fast enemy dashes for the base. The Radar
  building warns earlier.
- **Supply crates** (from stage 6): one crate every fifth wave, hanging for about 11 seconds; shoot it for a boost.
- **Kill streaks** build a counter (up to 50) that some heroes and cards use.
- **Planet hazards** (planets 2-6): falling scrap, eruptions, shard rain, lightning, a targeting laser. A circle lights
  near the hero, closes, then strikes everything inside, bugs too, so you can lead bugs into it.

### 3.4 Enemy families, one per planet
Every family fills the same four wave roles (a fast swarmer, a tough drifter, a shooter, a diver) plus a small piece
and two bosses. A new family eases in over a planet's first four stages while the previous one fades; past stage 60
all families mix.

| Planet (stages) | Family | Its habit (from stage 11 on) | How you see it | Your answer | Strong element here |
|---|---|---|---|---|---|
| 1 Hive World (1-10) | Hive insects (Scout, Drifter, Spitter, Diver) | Scouts land on your shield and peck it | They sit on the dome, sparking | Fly down and shoot them off | Fire |
| 2 Scrap Belt (11-20) | Scrap machines (Mite, Hulk, Rivet Gun, Dart) | A broken machine pulls in a loose bolt and repairs itself | A thin gold line from bolt to machine | Shoot the bolt in flight | Electric |
| 3 Magma World (21-30) | Magma creatures (Cinder Fly, Crust Back, Spitfire, Comet) | A killed Spitfire drops lava straight down | The falling drop | Don't sit under what you kill | Ice |
| 4 Crystal World (31-40) | Crystal shards (Sliver, Geode, Lancer, Dagger) | A Geode shields crystals near it (a third less damage) | Violet lines from the Geode | Break the Geode first | Void |
| 5 Plasma Storm (41-50) | Plasma beings (Spark Mote, Nimbus, Arc Caster, Flash) | A Nimbus stops and throws lightning down | A flickering dashed line fills in | Step out of the line | Dark |
| 6 Sentinel World (51-60) | Sentinel AI (Probe, Bulwark, Gunner, Lancet) | Probes fly in a wedge guarding a Gunner | The wedge holds its shape | Break the wedge | Laser |

Every planet has a 3-5 word tag shown on the Campaign: "Bug nests", "Ship graveyard", "Lava and ash", "Frozen crystal
spires", "A lightning storm", "A dead machine world".

**Known weakness (Rudy's note, 4 Dec):** apart from the numbers, five of each family's seven enemies still move like
the Hive's. A plan exists to give every family its own way of flying, attacking and warning; Hive and Scrap go first,
the other four wait for Rudy's play notes.

### 3.5 Target circles and homing missiles (built 5 Dec)
- **Spotters:** ordinary shooters that drop a shrinking target circle where the hero IS (it does not follow him).
  When the inner circle meets the outer ring, it hits. One language for every family; only the look changes.
- The lesson: the first circle comes alone in the late waves of stage 8. Then up to 1, 1, 2, 2, 3, 3 circles at once
  by planet, and the shrink time drops gently: 1.2, 1.1, 1.0, 0.95, 0.9, 0.9 seconds.
- Fairness rules in the code: no circles in the first 2 seconds of a wave; at most 3 circles and boss marks at once;
  circles never cover more than a small share of the flight area; a hero flying straight out at full speed always
  escapes. Rudy chose that circle edges MAY overlap (the skill is timing).
- **Homing missiles** (Scrap planet, from stage 14): a flash and a sound at launch, slow turning, limited fuel, at
  most 2 at once; they can be shot down and pay a little when you do. A missile that misses tumbles and explodes.
  Rudy chose that missiles do NOT damage other bugs.

### 3.6 Bosses and mini-bosses
Each planet has a young boss at stage 5 and a grown boss at stage 10:

| Planet | Mini-boss (stage 5) | Boss (stage 10) |
|---|---|---|
| Hive | Thornwing | Hive Mother |
| Scrap | Wrecker | Salvage Queen |
| Magma | Smelter | Caldera Queen |
| Crystal | Refractor | Monolith Queen |
| Plasma | Tempest | Stormheart |
| Sentinel | Overseer | Sentinel (fought on the stage called "The Sentinel") |

- A boss fights in rounds of moves: an aimed shot behind a lock-on mark that follows the hero and then stops (you
  dodge the mark, not the shot), a fan, a move of her own, and a move against the base. Mini-bosses have their own
  short round.
- Bosses bring escorts. Stronger "elite" bugs glow red.
- The stage-10 boss can be lost. Beating her the first time gives the second hero (Sparks) free.
- Measured (4 Dec): with the kit a real day-one player holds, the first boss is about a coin flip, about 20 minutes
  into the game. Almost nobody loses TO a boss late on; the base falls in the waves before her.

### 3.7 Set-pieces (built 5 Dec; stages 9, 29, 59)
A "quiet beat, then a burst" moment, once each, in a late stage of planets 1, 3 and 6. Always the same hush first: the
sky dims, a low hum, three seconds.
- **Hive, the swarm ring:** a ring of small, weak bugs closes in from every side around a gap you can read in advance;
  shooting widens the gap.
- **Magma, the meteor lane:** meteors cross diagonally, warned in the target-circle language; bugs ride them and drop
  off when a meteor is shot down.
- **Sentinel, the firing line:** a row of turrets slides in; beams show a thin lock-on line before they turn solid
  and sweep slowly; you weave between them.
Planets 2, 4 and 5 are planned for the first seasons after launch.

### 3.8 Power cards
- Kills drop XP gems (four sizes). Gems fill the fight's own level; each level opens a pick of **three cards** in
  Luna's painted frames. One free re-roll a fight; more cost a few crystals (5, 10, 20, 40), and a rewarded ad can
  give one.
- About 55 cards in kinds: Offence, Defence, Healing, Utility, Hero (each hero's own card), Base. The draw is
  weighted by card rarity (Common 60, Uncommon 28, Epic 10, Legendary 2).
- Cards unlock with the **hero's level** (for example Split Shot at hero Lv.10, Ricochet at 20), so levelling a hero
  widens his deck.
- Every growing card has **five levels**. There is no "cooldown" card: Rudy rejected it; cooldowns shrink through
  levelling outside the fight.
- Offensive cards read differently per weapon shape (a stream, a ball, a heavy shell).

### 3.9 Evolutions (main card + partner)
- An evolution is ready when its **main card reaches level 3** and its **partner card** has been taken once. The main
  card is weighted up in the draw; the partner is dealt once the main reaches 3.
- Nine shared evolutions (Storm Volley, Railshot, Thunder Lance, Flak Wall, Hunter Swarm, Guardian Wing, Afterburner,
  Prism Shot, Cluster Storm), each unlocking at a hero level.
- Every hero has a **signature evolution**: his own card + a partner, with a power of his own (Rook's "Crossfire",
  Sparks' "Storm Coil", Frost's "Absolute Zero", Berg's "Ice Age", and so on for all 18). A 4-star hero starts every
  fight with his own card.
- Evolutions are not announced with text on the fight screen (Rudy removed the banner).

### 3.10 The base and the Core Pulse in the fight
The four buildings set before the fight work on their own (shield, repairs between waves, hero damage, drone damage,
earlier warnings, more coins). The building on the FIRST slot adds its own twist to the Core Pulse (an Armory there
makes shots hit 25% harder for 5 s, a Radar marks caught enemies so every hit crits, and so on). A full set of four
matching buildings replaces the Pulse with that set's named power (section 6.1).

### 3.11 Hero abilities and Specialties
Each of the 18 heroes has one ability, for example:

| Hero | Ability | What it does |
|---|---|---|
| Rook | Volley | 4 s of rapid fire |
| Sparks | Overload | Lightning hits the 8 nearest enemies |
| Cpt. Frost | Whiteout | Freezes the whole sky 3 s (a boss is slowed) |
| Hollow | Phase Storm | 5 s of shots that pierce everything |
| Nyx | Execute | Finishes enemies under 40% health, marks the rest |
| Ember | Firestorm | Every enemy burns, burning ground |
| Inkwell | Ink Cloud | Enemies cannot shoot for 4 s |
| Mirage | Mirror Image | Two phantom copies fight beside her |
| Berg | Glacier | His slowing aura doubles and shatters enemy shots |

(The rest: Orbit Night Watch, Patch Junk Storm, Tundra Avalanche, Blaze Roar, Cinder Carpet Bomb, Tusk Tusk Charge,
Prism Kaleidoscope, Arc Storm Net, Solstice Constellation.) Each hero also has a passive (for example Rook +15% gem XP,
Tundra takes 15% less damage). The **Specialty** is each hero's ultimate weapon form, earned at five gold stars
(section 5).

### 3.12 End of the fight
- **Win card:** stars pop in (1 for the win, 1 for keeping the hull above half, 1 for the hero losing less than a
  quarter of his health), coins and pilot XP, parts and materials folded into ONE pod picture with a count (tap for
  the list), and one headline when there is one (a new hero, a boss trophy, a planet cleared). Gold "Next stage".
- **Loss card:** names the one thing that helps most (build the free base slot, level the hero).
- Star chests on the Campaign pay for collecting stars (section 8.1).

---

## 4. Heroes

### 4.1 The roster: 18 heroes
Twelve launched heroes plus six released on 5 December. All are animals or space beings in armour; the six new ones
were designed to read as space fighters through their gear (a collar seal or visor, one glowing tech piece, a star
insignia, thrusters).

| Hero | Who | Element | Rarity | Role / weapon class |
|---|---|---|---|---|
| Rook | Cadet of the Starhold Guard (the starter) | Laser | Common | sidearm |
| Sparks | Junkyard maintenance robot | Electric | Common | twin pistols |
| Cinder | Salamander bomber | Fire | Common | Bomber, heavy |
| Tusk | Walrus pup in frosted plate | Ice | Common | Brawler, sidearm |
| Patch | Raccoon tinkerer | Electric | Uncommon | Collector, heavy |
| Tundra | Polar bear in heavy plate | Ice | Uncommon | Tank, heavy |
| Inkwell | Octopus in a glass-domed walker | Void | Uncommon | Controller, rifle |
| Cpt. Frost | Penguin captain, decorated | Ice | Rare | rifle |
| Orbit | Owl, long-range scout | Laser | Rare | Sniper, rifle |
| Mirage | Fox in a cloak-suit | Dark | Rare | Trickster, sidearm |
| Blaze | Lion in gold-and-red armour | Fire | Rare | Brawler, twin |
| Arc | Eel knight | Electric | Rare | Controller, rifle |
| Hollow | What is left of a pilot | Void | Epic | heavy |
| Nyx | Night huntress | Dark | Epic | rifle |
| Prism | Living crystal from deep space | Laser | Epic | Trickster, rifle |
| Solstice | Nebula star-moth spirit | Electric | Epic | Summoner, sidearm |
| Ember | Dragon-kin in a flight harness | Fire | Legendary | rifle |
| Berg | "The Walking Glacier", an ancient frost tortoise | Ice | Legendary | Tank, heavy |

Counts: 4 Common, 3 Uncommon, 5 Rare, 4 Epic, 2 Legendary. A proposed tidy-up to 4/4/4/4/2 (Orbit down to Uncommon)
waits for the balance pass. Rudy's idea, agreed: the coolest-looking heroes should be the rarest. Free heroes: Rook at
the start, Sparks for the first boss (stage 10), a guaranteed Uncommon from the open-10 after stage 20, and 50 shards
of a chosen non-Legendary hero on day 30 of the gift track.

Wave 2 of heroes (planned): one new hero per season through the first year, bringing a seventh element (with its own
planet and family) and a support role. 24 is the horizon, not a deadline.

### 4.2 Elements: a bonus only
- Six elements: **Laser, Electric, Ice, Void, Dark, Fire**. Each planet's family is weak to one of them (table in 3.4).
- A hero on "his" planet deals **x1.2** damage. Everywhere else **x1.0**. Since 7 Dec there is **no "weak here"
  penalty** anywhere (it was x0.9): an element is a bonus or standard, never a tax on a favourite hero.
- The rule behind it (Rudy): any levelled favourite hero must be able to beat every planet.
- Home shows one "Strong here" chip; the full table lives in the Field Guide (Home menu).
- No seventh element yet: an element needs an enemy family weak to it, so it arrives with a new planet.

### 4.3 Rarity
Rarity means how rare a hero is to FIND. It never changes. A rarer hero arrives a little further up the star ladder
(Rare and Epic at 2 stars, Legendary at 3) and has a small stat edge that is biggest when he arrives and shrinks to
almost nothing at the top (a Legendary +13% shrinking to +5%). Shown as the colour of his card's border.

### 4.4 Stars and Ascend
Growth is shown as **stars only**: gold 1-5, then red 1-5 (ten steps). The action is called **Ascend**. Each star
raises the hero's level cap by 10 (Lv.10 at one star up to Lv.100 at red 5) and his power (+8% a gold star, +12% a red
one). A star costs coins, the hero's own shards, his element's Essence and, from five stars, Hero Cores; each star also
waits behind a pilot-level door (pilot Lv.5 for 2 stars up to Lv.55 for red 5). Money can speed the climb; the doors
are opened only by playing.

Star perks:

| Star | Perk |
|---|---|
| 2 | His passive x1.5 |
| 3 | +1 free card re-roll each fight |
| 4 | Starts every fight with his own card |
| 5 | His five-star look, passive x2, his Specialty weapon |
| Red 1-4 | A red aura, +12% power a star |

**Hero levels** cost coins; from about Lv.5 each level also needs hero parts (Suit Patch, then Servo Joint, then Hero
Core at the top). Stats shown: Attack, Health, Defence.

**Hero chips:** 13 small perks (for example Keen Eye +4% crit, Gem Magnet, Thick Plating), each bought once with coins
and fitted to any hero. Slots open with stars (1 at star 1 up to 5 at red 3). No cooldown cuts, no healing, no loot.

**Hero quests:** each hero has a ladder of ten quests done with him on duty; they pay his shards and, at the end, his
Veteran look. **Contracts** pay a hero's shards for his lifetime tallies. A weekly **Spotlight** hero earns double
quest progress and a double share in beacons, to push players to fly more than one hero.

### 4.5 Shards and unlocking
A hero is unlocked by collecting his shards: Common 40, Uncommon 50, Rare 75, Epic 100, Legendary 160. The roster shows
every hero with his shard bar. Further shards go into his stars.

### 4.6 Recruit Beacons (the one random system)
Beacons are the one way to NEW heroes. A beacon only ever gives hero shards. Every other shard source (boss wins,
trials, quests, contracts) pays heroes you already have.

**Recruit Beacon, one open (odds always shown):**

| Result | Chance | Shards |
|---|---|---|
| A Common hero | 42% | 8 |
| An Uncommon hero | 30% | 6 |
| A Rare hero | 22% | 6 |
| An Epic hero | 5% | 5 |
| A Legendary hero | 1% | 5 |

- **Open ten:** ten results plus a bonus result that is always Rare or better (Rare 74%, Epic 23%, Legendary 3%).
  Ten for the price of nine in crystals (50 for one, 450 for ten; daily limits).
- **Tagged beacons** ("Epic", "Legendary"): 15 shards of that rarity, no luck.
- **Wanted hero:** pick one Rare-or-better hero; half of the results of his rarity go to him.
- **Where beacons come from (all earned in play):** clearing a planet's boss the first time gives 10 beacons (stage
  60 also a Legendary-tagged one), a mini-boss stage 2, Elite boss stages a beacon or an Epic-tagged one, Expedition
  first clears, the event track, the 30-day gifts, some pods. They can also be bought with crystals.
- **Luck counter:** every 100 opens pays a Legendary result of 25 shards, whole to your wanted Legendary. It never
  resets. Home's beacon glows brighter as it fills.
- Common and Uncommon results go to heroes you do not own yet, so early pulls fill the roster.
- **Stellar Beacon:** a better second beacon (no Commons; Uncommon 40%, Rare 40%, Epic 16%, Legendary 4%; its open-10
  bonus always Epic or better; its own luck counter of 40). Earned rarely (the week track's last chest, Expeditions 2, 6
  and 10), also priced in crystals. Hard rule: no hero is ever Stellar-only.
- **Beacon Marks:** every open gives 1 Mark, never expiring. Marks buy five shards of ANY chosen hero (2 Marks for a
  Common lot up to 6 for a Legendary lot): about 200 opens buy a Legendary from zero. The sure route to the hero you
  want.
- **Star Dust:** shards a maxed hero can never use turn into Star Dust (3 to 1), which spends like Marks. Duplicates
  are never worthless. ("Star Dust" is a working name.)
- **The reveal:** the Recruit Beacon stands on Home opposite the pod; tapping it opens the Beacon Platform (Luna's
  landing-disc scene). Results are cards: Common and Uncommon just flip in, Rare brighter, Epic pops forward with a
  violet flash, Legendary gets the full show. Tap skips one, "Skip all" skips the rest.
- **Fair-play pack:** odds sheet in plain words, the last 100 results kept, the real-money price beside crystal prices
  (shown only once real purchases exist), and the Belgium rule (section 9.3).

### 4.7 Looks (skins) and Look Shards
Looks are cosmetic forever: no stats, no talents, same shot size (a test checks a look swap changes no number). The
look ladder:
1. **Colourway:** the basic and five-star looks and their recolours, named like themes (never "Red Rook").
2. **Galactic:** a new space-armour model earned on the hero's quest ladder (not painted yet; the six new heroes were
   designed galactic from day one).
3. **Effects:** a look with its own shot colour and trail (none exists yet).
4. **Themed:** themed skins and lines. Exists today: **Neon Runner** for all 12 launch heroes (they fly in it too),
   a **Veteran** look for all 12, and Rook's **Ceremonial**.

**Look Shards**, earned in play, buy a chosen look at a fixed, shown price. Never a random skin draw: no pod, spin or
beacon gives a look. Weapon looks travel with the hero's look line.

---

## 5. Weapons

- **One weapon per hero**, the one he was designed with (Rudy, 30 Nov): no switching. What grows is that weapon.
- Underneath, each weapon has a **class** that sets its shot shape: sidearm (a single shot, charged shots), twin
  pistols (fast pairs), rifle (a beam or spray; the game labels the class "Rifle") and heavy (lobbed shells with a
  blast). Element sets the material of the shot (fire, ice, lightning...).
- **Levels up to 30**, capped by the hero's stars (10 at one star, then 15, 20, 25, 30 at five stars). Weapon levels
  cost coins and, from about Lv.5, weapon parts (Scrap Barrel, Focus Lens, Prime Coil).
- **The track** (the Weapon page since dev481): one line from Lv.5 to Lv.30 and on to the Specialty, drawn in the
  shared state language (done, next, locked, final form in gold), with milestones bigger. Small sharpening perks on
  the way; at Lv.10 and Lv.20 the weapon changes SHAPE (how it fires); at Lv.30 a capstone from the hero's element.
- **Chips:** the shape changes and the capstone sit in the weapon's three own chip sockets. A fourth round socket
  (from Lv.10) takes one **general chip**: "every Nth shot" perks bought once with coins, each with a rarity (rarer =
  stronger, dearer, later). Chips are chosen before a fight; cards are picked during one.
- **Specialty:** each hero's ultimate weapon, opened at five gold stars, shown as the gold end node of the track (a dark
  silhouette until earned). A Preview lets you watch a locked form fire. Later, Luna paints a fully upgraded side view
  per hero. Open: two Specialties are both called "Tesla Coil" (Sparks, Arc); one gets renamed.
- **Mastery:** each weapon class has five mastery steps opened by kills made with that class, then bought with coins;
  the fifth changes the class's own trick.

---

## 6. The base, the drone, the Forge, research and the Star Chart

### 6.1 The base
A core with **four pods** (slots) under one shield. Slots open after stages 0, 5, 10 and 18; everyone starts with the
Shield Generator. Nine buildings, each Lv.1-10, a perk at Lv.5 and a named **evolution** at Lv.10:

| Building | Opens after stage | Does | Lv.5 perk | Lv.10 evolution |
|---|---|---|---|---|
| Shield Generator | 5 (owned from start) | Base shield + | Broken shield returns at 30% once | Aegis Dome (a breaking shield stuns nearby enemies) |
| Repair Bay | 5 | Mends shield and hull after every wave | Doubled below half hull | Nanoforge (a standing shield mends itself) |
| Armory | 8 | Hero damage + | Crit +5% | War Forge (every 12th shot crits) |
| Med Bay | 10 | Hero health +, a little healing per wave | Second wind once a fight | Trauma Ward |
| Hull Plating | 12 | Base hull +, base hits hurt less | Runners do half damage | Bastion Plate (first hit each wave does nothing) |
| Hangar | 14 | Drone damage + | Drone +20% | Carrier Deck |
| Reactor | 16 | Ability charges faster | Fights start with the ability ready | Overdrive Core (longer Pulse) |
| Radar | 20 | Runners and hazards warn earlier | Caught runners pay double | Deep Scan (runners arrive at half health) |
| Refinery | 25 | Coins from fights + | +2 Alloy a stage | Mother Lode |

**Sets** (named themes of four buildings; bonuses at 2, 3 and 4 of a set; a full set colours the base and replaces the
Core Pulse with its own power):

| Set | Buildings | Full-set Pulse |
|---|---|---|
| Fortress | Shield, Plating, Repair Bay, Reactor | Bastion Burst: every enemy shoved back and stunned |
| War Machine | Armory, Radar, Reactor, Hangar | Missile Barrage: 12 missiles on the toughest enemies |
| Lifeline | Med Bay, Repair Bay, Shield, Hangar | Lifeline Surge: a wave of healing |
| Prospector | Refinery, Radar, Armory, Plating | Gold Rush: enemies lose health and drop all coins |
| Starfall | Reactor, Radar, Refinery, Hangar | Nova Burst: clears the screen, long wait |

Base levels cost coins and the base parts Alloy, Plasma Cell and Void Core. Rule: the base is a **loadout tuned before
the fight**; there are no building cards.

**Settled 7 Dec, partly built in dev481:** the deck is the star of the Base tab (drawn larger, the picked pod lifts and
glows, the others dim but never disappear); every building gets **three visual tiers** (Lv.1-4 station, Lv.5-9
facility, Lv.10 the named evolution) as overlay art from Luna, falling back to today's picture until each is painted;
each building is to be repainted with its own silhouette readable at 50 px. The Lv.10 tier-up gets the full gold
achievement moment.

### 6.2 The drone
A companion flying beside the hero (opens after stage 9). Three sockets since dev481: **Chassis** (Scout, Striker,
Warden, Spark Bot, Wisp, Night Bat; each with its own element and behaviour), **Weapon** (Twin Blaster, Beam,
Missiles, Repair Pod, Magnet Pod) and **Wingman** (Guard, Collector, Medic). Levels to 20 (two per star), paid with
drone parts (Rotor, Gyro, Flight Core). A role name comes from chassis + weapon ("Artillery", "Guardian"). Settled: the
drone shows its real job on faint practice targets on its page.

### 6.3 The Forge
One page since dev481 (no Merge/Craft tabs): **Ready now** (everything makeable this minute, as picture recipes:
"10 Alloy + 200 coins -> 1 Scrap Barrel" with its own button), **Refine** (Alloy -> Plasma Cells -> Void Cores, keeping
a reserve) and **Craft** (tier-1 parts from Alloy with a daily limit; three tier-1 make a tier-2; three tier-2 plus a
Void Core make a tier-3). Purpose: a steady top-up, not a way around the part lines. Luna's 3:1 machine (two input
sockets, a chamber, an output tray) is queued.

### 6.4 The Research Lab (a tree)
Opens after stage 16. One tree from a root, three branches (Weapons & Hero, Base & Defence, Support & Economy) that
braid together: higher nodes need two earlier nodes, some from two branches. Nodes have levels inside them (1-3) and
the waits climb smoothly from 1 minute at the bottom to many hours near the top; 131 levels in all, about 39 days of
lab time on one bench. **One project at a time**, real timers, crystals can rush. Costs coins, Alloy and Plasma Cells;
the six **keystones** (pick one of two at the top of each branch, swappable for a fee) also take a Void Core and change
how you play. The page is a map you drag and pinch.

### 6.5 The Star Chart (Talents)
Four constellations of ten stars each (The Rifle: attack; The Dome: defence; The Watcher: tempo; The Hive Mother: the
hunt), bought instantly with coins, in order inside a constellation; the player picks which to advance. It unlocks
four power cards. Opens quietly after stage 12. The tree is "the workshop", the Chart "the pilot"; an "All bonuses"
sheet adds both.

### 6.6 Pilot level
Pilot XP comes from every fight. The pilot level is "your level" on Home's avatar, opens the star doors (4.4), and is
the number Expeditions recommend. Since 7 Dec each pilot level-up also refills 30 Fuel.

---

## 7. Progression and pacing

### 7.1 The unlock ladder (current code, approved 7 Dec)
One new Home thing per stage in the first hour; modes about every five stages, never two at once. Each arrives with a
NEW chip and a one-sentence hello saying what it is for. Stage numbers are "after clearing stage N".

| Stage | New |
|---|---|
| Start | First fight, the ability (taught in the fight) |
| 2 | Daily gift (and the 30-day gift track) |
| 3 | AUTO pilot |
| 4 | Fuel (stages cost Fuel from stage 5) |
| 5 | The Base (second slot, Repair Bay) |
| 6 | Patrol; bounties and hero contracts begin |
| 7 | Today's Mission; the Core Pulse (taught in the fight) |
| 8 | Elements; Armory |
| 9 | Drone |
| 10 | First boss beaten: Sparks joins free, planet 2, third slot, Med Bay, x1.5 speed |
| 11 | Recruit Beacon |
| 12 | Element Trials; Star Chart; Hull Plating |
| 13 | Daily twists; Loadouts |
| 14 | Forge; Hangar |
| 15 | Expedition |
| 16 | Research Lab; Reactor |
| 17 | Season Pass and the free weekly/monthly packs |
| 18 | Spin and Deals; fourth slot |
| 20 | Horde; Radar; next open-10 guarantees an Uncommon hero |
| 25 | Ranks; Refinery |
| 30 | Weekly Event |
| 35 | Boss Rush |
| 40 | Elite |
| 60 | Heat on every cleared planet |

### 7.2 Fuel
- **Fuel** gates Campaign and Elite play (and rank trials). The bar holds 60; +1 every 6 minutes (empty to full in 6
  hours); no stockpiling past the cap by waiting.
- Stages 1-4 are free; a stage costs 5, an Elite stage 8.
- Earned back (approved 7 Dec instead of refunding losses): +30 on every pilot level-up (may go a little over the
  cap), Fuel from the first-hour career quests, +10 in the free Daily pack. A crystal top-up (30 Fuel for 50 crystals,
  price for the balance pass). Every gain flies to the counter and shows "+30".
- Not taken: Fuel in pods (pods keep a predictable identity).
- Known: in the 7 Dec first-hour check a player who retries losses ran low around stages 10-16; the earned-Fuel fix
  answers that but is not yet measured.

### 7.3 Patrol (idle loot)
While you are away, your Patrol keeps fighting at the strength of your best stage: coins plus parts. Its own page
(dev480): the rate per hour with a nudge ("Clear Stage 21 to raise your rates"), a 12-hour store bar in three segments
(full speed 3 h, half speed 3 h, quarter speed 6 h) so slowing loot is visible without words, and ten loot slots that
fill. Gold COLLECT is free; "Claim again" adds a burst of loot now for 5 Fuel, then 10, twice a day. Settled wording:
say exactly what it does ("+6 h of loot now").

### 7.4 Daily, weekly and monthly loops
| Clock | Tracks |
|---|---|
| Daily | Daily quests (8 a day); Today's Mission and its 7-day streak; the daily gift; Patrol collects; the free Daily pack and free Uncommon pod; Spin and Today's Deals (from 18); Forge daily crafts; Research timers; daily stage twists (one boost, one catch, x1.2 coins) |
| Weekly | The Week track (10 goals, chests at 2, 4, 6, 8 and 10; the last pays a Stellar Beacon); the Weekly Event and its shop; the free Weekly pack; the featured/Spotlight hero |
| Monthly | The Season Pass (30 tiers over 30 days, free and premium rows; premium 800 crystals for now); the 30-day gift track (day 7 keycards, three beacons and coins, day 14 an Epic chip, day 21 a Legendary pod, day 30 50 shards of a chosen hero); the free Monthly pack |
| Long | Stars, research, Heat, hero quests, mastery, the Collection book, trophies |

The freeze round of 4 Dec capped the daily list at about 6-8 things (it was about ten chores).

### 7.5 Quests
Tabs: **Daily** (Today / Week), **Career** (the long goals, hero ladders, contracts), **Trophies**, **Endless**
(repeatable goals), **Collection** (every enemy, hero and building met, with small crystal rewards per quarter
filled).

### 7.6 Pace (measured and modelled, before the balance pass)
- Modelled 4 Dec: stage 60 at about day 42-51 for a light player, day 24 regular, day 11 heavy.
- A light player owns about 6 heroes by stage 60; after that the roster grew slowly (measured before the Marks shop
  existed).
- Pilot level is not a real gate for anyone who replays.
- No fixed pace target now (Rudy): every type of player should have fun.

---

## 8. Modes

The Modes page (dev480): Campaign as one wide painted banner on top, the only card with a progress line; the other
modes as a two-column grid of Luna's painted tiles, still, in fixed unlock order. Each mode opens its own page with a
painted header, one line of what it is, the reward as one picture, and one gold PLAY.

| Mode | Opens | In one line | Pays |
|---|---|---|---|
| Campaign | Start | The 60 stages, planet by planet | Everything; first clears; stars; story |
| Today's Mission | 7 | One new fight a day with a twist; three steps; a streak | Coins, crystals, the day's part line; a Sunday beacon |
| Element Trials | 12 | Six ladders, one per element, five steps each, flown by a hero of that element | That element's hero shards (for Ascend), coins, crystals |
| Expedition | 15 | A run of linked fights across a painted map, three lives, 24 hours | First-clear prizes: crystals, beacons, Stellar Beacons |
| Horde | 20 | Endless waves, each tougher and bigger; your wave is the score | Coins per wave, parts, milestone crystals and keycards |
| Ranks | 25 | Ten hard rank fights, Cadet to Singularity | +6% attack and +6% base per rank, for good (printed) |
| Weekly Event | 30 | Your best stage under the week's two twists, a points track | Event points, a 10-step track, event shop, beacons |
| Boss Rush | 35 | All twelve bosses in a line, then in pairs, endless | Coins per round, milestone crystals and keycards |
| Elite | 40 | The 60 stages again, harder, 8 Fuel | First-clear beacons (Epic-tagged for an Elite planet) |

### 8.1 Campaign (rebuilt as planets in dev481)
- The page opens on your **current planet**: Luna's planet painting big in the upper half, the previous planet small
  and lit at the left edge, the next small and dark at the right; arrows or a swipe glide between planets.
- The planet's ten stages sit as nodes on an arc round the rim and across the foreground (done = tick, next = the one
  pulsing thing, locked = dark); stage 5 and stage 10 are bigger nodes with the bosses' portraits. Story faces at
  stages 1, 5 and 10.
- **Story:** the commander (Luna's four portraits) sends three short notes a planet: arriving, after stage 5, after
  the boss. A fresh note opens once; older ones replay from a small button.
- **Star chests:** each planet holds 30 stars; chests at 10, 20 and 30.
- **Bounties** (from stage 6): every cleared stage carries ONE fixed restriction (Bare Hands, Glass Hero, First Hand,
  Swift Strike, Quiet Core, Short Deck); win it once for materials.
- **Planet cleared:** a moment, then the view glides to the next planet, which lights up.
- **Elite** reuses the six planets with a purple-night wash.
- **Heat** (after stage 60): a dial 1-10 on every cleared planet: more bugs, bugs as tough as later stages, fixed
  twists, more pay; clearing a step means beating that planet's boss at it; badges at Heat 5 and 10.
- Planned (approved 4 Dec, not built): **Campaign to 100 stages**, four bright new planets (an ocean moon, a jungle
  moon, a golden desert, a pastel nebula), each with a new family habit, and a story about the Sentinel's maker, the
  Archivist. Launch with 80 stages unless the first new family is ready in time. A planet opens only when all of its
  art is Luna's.

### 8.2 Expedition
- A **ladder of named expeditions**; exactly one is open: the next unbeaten one. Expedition 1 is the gentle intro;
  from Expedition 2 each shows a **recommended player level** (25, 30, 35, 50 ...). Nothing scales to the player.
- An expedition is 3 stages (Expeditions 1-3), then 4 (up to 8), then 5. Each stage is a board of four rows of stops
  linked by trails, ending in a final platform with the biggest wave and a boss. You choose your path.
- Stops: fight (a card), elite fight (two cards), champion (a Legendary card), healing station (one a board), supply
  cache (one of two), field works (an upgrade for the base), signal beacon (one of three cards), final platform.
- The Expedition has **its own card deck**: cards, hero health, shield and hull carry from stop to stop.
- **Three lives and 24 hours** from the start; out of lives or time and it locks for 8 hours and re-rolls. The next
  expedition opens 24 hours after a win. Enemy families are random per stage.
- **The page:** a planet picker (one big painted planet, swipe between them, beaten ones in colour with a tick).
- **Landed maps:** Expeditions 1, 2 and 3 are drawn on Luna's painted ground (Expedition 1 woodland, 2 "Ember
  Crossing" basalt and lava, 3 "Hollow Meridian" violet ash crater), with eight stop shapes you learn once (a nest, a
  cracked nest, a fortress, a vault, a pool, a gear rock, a lamp pylon, a gate). Expeditions 4 and later still use the
  older floating board until their kits are painted. Trail colours mean the same everywhere: gold calm, green supply,
  dark and cracked elite.
- Measured: past stage 60 the expeditions are too easy (won every time); their limit is time (13-28 minutes each).
  For the re-tune.

### 8.3 Today's Mission
Fought on your best cleared stage, a little tougher, with a scenario of the day. Three steps (win; keep half the hull;
the hero loses under a quarter of his health); each pays once a day. Win days in a row for a 7-day streak.

### 8.4 Element Trials
Six ladders, five steps each, built from boss stages one planet further on, so the ladder crosses every family. You
pick which of your heroes of that element flies. First clears pay that element's hero shards (10 to 40), coins, and
crystals on the last step.

### 8.5 Horde and Boss Rush
Both use **one scale for everyone**, so your kit decides how far you get and every gain after stage 60 still shows.
Horde: endless waves with a boss every few waves; a run always starts fresh. Boss Rush: the twelve bosses in campaign
order, one at a time on the first lap, in pairs after; score = rounds.

### 8.6 Ranks
Ten ranks: Cadet, Ensign, Ace, Comet, Meteor, Nova, Pulsar, Quasar, Supernova, Singularity. Each is one hard fight
built from a boss stage. Beat it and you are promoted for good: +6% attack and +6% base shield and hull per rank,
printed under every insignia and included in every total shown. Ranks open by campaign stage. Luna's ten insignia are
queued.

### 8.7 Weekly Event
A themed week: a name, two twists that set its mood (six themes rotate), points for wins (more for clean ones), a
10-step track, an event shop, a featured hero. The top tier pays an Epic-tagged beacon (a Legendary-tagged one every
fourth week). Measured: light and regular players never reach the top tier; for the balance pass.

### 8.8 Planned: live events and Charge Lines (not built)
- **Live events** (Rudy, 7 Dec): timed events after launch (30 or 60 days) with an intro moment, a mini-game for event
  tokens, an event pass (a free track finishable on free plays alone, plus a premium track that never sells power),
  an event shop and a clean ending where unspent tokens convert at a printed rate. A lean framework kept switched off.
  Trusted server time is a launch blocker for events (never the phone's clock).
- **Charge Lines**, the first event mini-game: a turn-based 6x6 board of glassy element cells; drag a line through 3+
  cells of one colour and your hero fires one shot per cell at a bug family crawling toward the core; 6+ leaves a
  Charged cell, 10+ a Nova cell that fires the real Core Pulse; one new family rule each day; five tries a day; same
  board seed for everyone. The "think, then draw" break from fighting.
- **Social** (ranked weekly brackets on one seeded run, tournaments, guilds): planned for after launch only.
- **Trophy Wall:** a lit room of 30 trophies on plinths, purely for show; Luna's 43 pictures are painted; built after
  the freeze.

---

## 9. Economy

### 9.1 Currencies and materials (the settled currency test)
A **currency** is quoted as a price AND shown in the wallet bar; a **material** is consumed by a specific recipe or
hero and appears only on the pages that use it. One currency per page (the one that page spends).

| Currencies | Where from | Where to |
|---|---|---|
| **Coins** | Every fight (through a per-stage income dial that slows from planet 2), Patrol, quests, packs | Every level: heroes, weapons, buildings, drone, chips, research, Star Chart, Forge recipes |
| **Crystals** (premium, also earned) | About 60 on day one, then about 34 a day from quests, Mission, expeditions, trophies, codex; later bought | Beacons, card re-rolls, rushing research, the Season premium row, Fuel top-up, Spin extras, deals |
| **Fuel** | Refills over time; level-ups; Daily pack | Campaign and Elite stages, Patrol's Claim again |
| **Beacon Marks** | 1 per beacon opened | Chosen hero shards |
| **Star Dust** | Unusable shards of maxed heroes, 3 to 1 | Chosen hero shards |
| **Event tokens** | The weekly event | The event shop (temporary: converts when an event ends) |

| Materials | Where from | Where to |
|---|---|---|
| Hero shards | Beacons; boss and Elite wins (hero on duty); trials; quests; contracts; Marks shop | Unlocking heroes, stars, ability upgrades |
| Essence (one per element) | Boss stages and Elite wins, Element Trial steps | Stars, top weapon levels |
| Weapon parts: Scrap Barrel, Focus Lens, Prime Coil | Fights, Patrol, pods, Forge | Weapon levels |
| Drone parts: Rotor, Gyro, Flight Core | The same | Drone levels and stars |
| Base parts: Alloy, Plasma Cell, Void Core | Every stage cleared (Alloy by the hundred), Refinery | Buildings, research, Forge |
| Hero parts: Suit Patch, Servo Joint, Hero Core | Fights, quests, expeditions, Forge | Hero levels and stars |
| Keycards (Uncommon, Epic) | Quests, Horde/Boss Rush milestones, bosses | Open Supply Pods |
| Recruit / Stellar Beacons | Planet clears, expeditions, tracks, events | Hero shards |
| Look Shards | Patrol, the Weekly Event track, hero quest ladders | Chosen looks (100 a colourway, 250 a themed skin) |

**Supply Pods:** Luna's vault pods (Uncommon, Epic, Legendary) opened with a matching keycard: the keycard slides into
the slot, light runs to the orb, bolts pull back, doors part, rewards are dealt as cards. A free Uncommon pod a day.
Counters: an Epic find every 50 Uncommon opens, a Legendary find every 30 Epic opens. Epic pods are earned only.

### 9.2 The store
Tabs (dev480): **Pods | Supplies | Looks | Crystals | Event** (Event only while one is live).
- **Pods:** the daily gift and 30-day track, the three pods, the link to the Beacon Platform, the stage bundles
  (one-time real-money tiles that appear every fifth stage cleared and stay until bought), "Have a code".
- **Supplies:** time-boxed sections with a countdown duration ("Ends in 6 h 12 m"): Today (free Daily pack, spin,
  deals), This week (free Weekly pack), This month (Season Pass, free Monthly pack), then coins, Fuel, parts.
- **Looks:** buy in place with a preview. **Crystals:** packs shown as "Coming soon"; a first-buy bonus printed once.
- Settled habits: one tile shape everywhere (name, picture, count, the limit printed: "1/3 today", one price pill, a
  "?" peek); honest prices ("was N" only for a real former price, no "-90%" shouting); no random box sells power
  (beacons stay the only random system, with odds, Marks and luck).
- **Real purchases are switched off** in every build so far. Stage bundles will be real money only, never crystals.

### 9.3 Fair play
- Odds shown before every random open, per hero, with all rules applied; the last 100 results kept.
- The real-money price ("≈ $0.50") beside any crystal price, once crystals are sold.
- **Belgium rule:** Belgium treats paid loot boxes as gambling, so where the phone is set to Belgium, bought crystals
  cannot buy a random result (beacons, pods, extra spins); earned beacons, keycards and the free spin still open.
- Spins show their odds on the wheel.

### 9.4 Ads
**Rewarded only:** an ad is always the player's choice and always gives extra (a card re-roll after the free one,
both mends at a healing station, a card taken twice). Nothing ever waits behind an ad. No ad network
is wired in yet (it needs Rudy's account); a store build shows no ad buttons at all.

### 9.5 Rules that shape the economy
- Money buys speed, never the ceiling: stars wait behind pilot-level doors opened only by play; every hero can be
  earned by play.
- Free for a lifetime; every player type should have fun (no fixed pace).
- Paid items that are random: odds, Marks (a sure route), luck counters, no hero exclusive to a paid beacon.

---

## 10. Art direction, the art pipeline and audio

### 10.1 Luna and the look
**Luna paints every picture** with an image tool (today in a Meta "Muse" chat, run in Rudy's browser). Claude never
redraws her art in code: pictures that do not match their brief go back to her ("redo over workaround"). Her style is
a soft, rendered, chibi 3D look: big-headed animal heroes in detailed armour, dark sci-fi metal with small coloured
light, painted planets and skies. The pod rule she set: tier colour as light and small hints on dark, detailed metal,
never one colour all over, never "toy-like".

**Settled visual identity (7 Dec, from the outside reviews):** the characters, weapons, planets and buildings carry the
colour; the interface is the supporting actor. The palette is the only interface colour set: Deep space #090F19
(ground), Dark alloy #121D2B (panels), Raised alloy #1D2B3C, Structural border #304052, Primary text #E8EDF5,
Secondary text #92A2B7, Selection blue #79BBD9, Action gold #F4C653, Upgrade green #70C99B, Warning red #D67575.
Luna's rule: "if it is drawn on the interface, it is palette; if it glows inside the world, it is the world's light".
A decoration budget of one glow per screen (the star's). Round element medallions (dark metal, the element as light
inside) are queued. Fonts: Inter (text) and Oxanium Heavy (titles, big numbers, main buttons).

**The page grammar (settled 7 Dec):** one star per page on a stage, everything else secondary but never hidden; one
info card at the bottom (name + chip, level + bar, at most three stat tiles, one "Next:" line, one gold action with
its price); one currency per page; one state language everywhere (done = lit and filled, in use = warm glow, selected
= cool frame + lift, next = outline with "N to go" and only the ONE main next thing pulses, locked = silhouette + name
+ one requirement, final form = gold frame); never a state by colour alone; motion in three tiers (idle only on the
star, interaction under 0.25 s, achievement 1-2 s and skippable); every upgrade shows have -> get and the price.

### 10.2 What exists (all painted by Luna)
| Area | What is painted and in the game |
|---|---|
| Heroes | 18 heroes: menu figures (showcase poses, most with portraits; Rook's portrait is queued), fight pieces seen from above, weapon side views, five-star looks |
| Looks | Neon Runner x12 (also in the fight), Veteran x12, Ceremonial (Rook), colourways; Galactic not painted |
| Enemies | All six families (four roles + small piece each) and all twelve bosses, Thornwing included |
| Worlds | Seven fight skies (two for Hive, one each for the rest); twelve Expedition planet paintings in three layers (body, clouds, extra), now also used for the Campaign and the Home planet; landed kits for Expeditions 1-3 |
| Base | The core and four pods, nine buildings (one look each; tiers to come), five set looks |
| Drone | Chassis, weapons and wingman pieces |
| Cards | Card frames, card backs, an emblem for every card |
| Store and rewards | Keycard vault pods (three tiers), keycards, packs, chests, parts and material icons, Marks |
| Interface | Bottom-bar icons, mode tiles x8 and the Campaign banner, the Beacon Platform scene, the commander's four portraits, title screen and logo, research style art |
| Waiting | 43 trophy pictures (wall not built); Expeditions 4-12 have planet paintings but no landed kits yet |

Luna's queue (7 Dec): rank insignia x10, Rook's portrait, six element medallions (jumped the queue), building
identities and tier overlays, the hero platform, weapon final forms (12 launch heroes, then 6), the 3:1 forge. Her
pace, by the team's estimate (4 Dec): about 25-35 simple pictures a week; a whole hero about 1.5-2 weeks; a new planet
with its family 2-3 weeks. Not yet measured against delivered work.

### 10.3 The pipeline
A brief (exact file names, plain black background, reference pictures) -> Luna renders -> the render is archived ->
a small cutter script keys out the black, crops and scales it into game pictures -> Claude places it and checks it
against the brief -> Luna reviews every build. Code adds motion on top of her stills (rigs from moving pieces, light,
particles, parallax) but never new drawings.

### 10.4 Audio
- **No real sound files exist.** Every sound effect is synthesized in code; the music is two placeholder loops
  ("menu", calm; "battle", driving) also made by a script.
- A sound pass (30 Nov) gave every sound a role and a loudness measured for a phone speaker, but **nobody has
  listened to the game by ear yet.**
- Proposed (not approved): sound tiers matching the motion tiers: silent idle, one soft tick family for
  interaction, ONE rising chime for every kind of achievement. Dropping a real file in place of a synthesized sound
  needs no code change.

---

## 11. Platform and tech facts that matter for design

- **Android only, portrait.** Engine Godot 4.7.2 with the GL Compatibility renderer (chosen for older phones).
- **Base width 480 units**; the height stretches with the phone. Every screen is checked at 480x800 (short phone),
  480x960 and 480x1100 (tall). Touch targets at least 44 units; nothing under the bottom bar.
- **Bottom bar:** Store, Heroes, Battle (Home), Modes, Quests.
- **Performance modes** in Settings: Battery saver (30 fps, lighter effects; all idle motion stops), Balanced (60 fps),
  Full throttle (90/120 on fast screens). Menus redraw only while something moves. Blur behind pop-ups is off on phones.
- **Comfort:** screen shake Off / Less / Full; haptics on supported phones. Reduce-motion and dim-flash options are
  proposed.
- **Offline game:** one save file on the phone (atomic writes with a backup), crash resume mid-fight, no server.
  Online features (cloud save, inbox, leaderboards, live events on trusted time) need a backend chosen later.
- **The phone:** Rudy plays test builds on his own phone and sends page-by-page notes (latest on dev479). No measured
  phone pass yet: frame rate with 36-50 bugs on screen, touch sizes on the new dev480/481 pages, and the team's own
  Android plugin (haptics, refresh rate) has never run on a phone.
- **Not shipped:** store builds need Rudy's own signing key; real purchases and ads are off; the store listing still
  says "twelve heroes".

---

## 12. Current status (7 December 2026, dev481)

### Built and checked on the PC
- The whole game described above, except where marked planned. Each build passes a quick check (smoke test) and a
  long check that plays every way into a fight to its end (78 of 78 ways).
- dev480: Home and Modes rebuilt (mode pages, fixed unlock order, the Expedition planet picker), Ranks, the Field
  Guide, the Patrol page, the Store tidy (five tabs), What's New as a timeline.
- dev481: the Heroes page (a left column of owned heroes, one compact right rail, the hero on a big stage, an "All
  heroes" collection with filters), the Weapon track, the Base, Drone and Forge redesigns, the shared kit (state
  language, info card, rails, glass panels, motion tiers, element medallion slot), the Campaign as planets, the
  first-hour fixes (unlock ladder, one signal per thing, one moment per visit, earned Fuel, the loot pod, a quiet first
  fight), Luna's mode tiles and Campaign banner.
- A first-hour audit (7 Dec) played a fresh save to stage 15 and listed 17 problems; most are fixed in dev481.

### Decided but not built
- The calm pass (the third outside review: "too many decorative treatments at once"; calmness scored lowest): the
  palette as the only interface colours, one glow per screen, at most one NEW chip per screen, "4 left today" instead
  of "4/4".
- Luna's art queue above; building tiers; weapon final forms; Galactic looks.
- Live events framework and Charge Lines; the Trophy Wall; Campaign to 100 stages; the other four families' own
  movement; set-pieces for planets 2, 4, 5.

### Open, waiting for Rudy or the balance pass
- **One big balance pass**, deliberately deferred until the new content is in. Every new number since 3 Dec is a
  first guess (beacon prices, Stellar odds, Marks prices, Fuel amounts, the six new heroes).
- Known from measurements: stages 45-60 are too hard for the kit the income delivers; the first boss is a coin flip for
  a new player; AUTO is much worse than a person at stages 8-9; endless Expeditions are too easy past 60; the weekly
  event's top tier is out of reach for most; an earlier check (1 Dec) found Sparks and Nyx weak at stage 60.
- Rudy's open questions: Stellar odds and price, Marks prices, the "Star Dust" name, whether Belgium's rule also
  covers pods, Solstice's colours (violet spirit vs. the blue-white of Electric), the rarity tidy-up (Orbit), whether
  Look Shards are free or crystal-only, whether leaving an Expedition fight should cost a life.

### Not checked anywhere
- A measured pass on a real phone of dev480 and dev481 (Rudy's last phone notes are on dev479).
- Sound, by ear.
- A full playthrough by hand from the title to stage 60.
- Real purchases, ads and store builds.
