Plan, 4 Dec 2026, Claude with Luna's view. Built after the freeze cycle (LONGEVITY-MAP.md).

# Trophy Wall plan (Starhold)

Your idea, Rudy, with Luna's notes and mine, checked once against the code by a critic pass (36 points, all applied below).
Nothing is built yet. LONGEVITY-MAP.md decisions 6 (finish line: cosmetic marks and titles) and 7 (looks earned by play) are YES; the wall comes after the freeze cycle.

---

## 1. The short version

- A **Trophy Room**: a lit room with shelves. Each trophy stands on a plinth. Trophies you have not earned show as faint outlines.
- **30 trophies at launch**, in five shelves of six: Battle, Long Haul, Skill and Heroes, Modes and Discoveries, Secrets.
- **Four tiers:** Bronze, Silver, Gold and one rare top tier (working name **Starmetal**). Secrets have one tier.
- **Purely for show, from day one.** No trophy makes you stronger or pays crystals. The 600 crystals today's trophies pay move to Career quests with the same amounts and the same moments, so nobody loses anything and the economy does not move (question 2).
- **Money cannot fill the wall.** Nothing counts heroes owned, looks bought or anything from the Store. Trophies count what you did in a fight.
- **One spotlight plinth** for your proudest trophy: the seed of the show-off profile.
- **Titles and profile frames** come from trophies (cosmetic only). They show on the Home hero card and the end screen, not only in the profile pop-up.
- **Share my wall:** one button saves a picture of your room, your hero and your title, to share anywhere. Real show-off with no server.
- **The show-off profile** (tap a player's name, see their wall, hero and looks) waits for cloud saves and guilds. We save the right data now.
- **Size:** about 7-9 days for me (sims included), about 40 pictures for Luna (about 1.5 weeks at her pace).

---

## 2. What exists today, and what changes

| Thing | What it is today | What happens to it |
|---|---|---|
| **Trophies tab** (Quests, 3rd tab) | 10 trophies, 3 tiers each, in a 3-column grid. Each medal uses Luna's painted medal frames (icons/trophy_bronze/silver/gold.png) with the stat's picture inside and three tier lights. A row above reads "N / 30 medals"; ready tiles sort first. Each tier pays crystals: Bronze 5, Silver 15, Gold 40 (600 in all). | **Replaced by the wall.** Nine of the ten move onto it with the same ids and the same Bronze, Silver and Gold numbers. Explorer (planets reached) becomes the six boss plaques. The crystals move to Career quests (below). |
| **Boss trophies** | A one-time prize for the first clear of a boss stage, shown as a gold "BOSS TROPHY" row on the end screen. Since the Recruit Beacons it also pays mini-boss stages (5, 15 ... 55: 2 beacons), and an Elite boss stage's first clear shows the same row. All campaign firsts go into one save list, `boss_trophies`. | **Kept as they are.** The wall shows the six **planet-boss plaques** only: it filters `boss_trophies` to stages where `StageData.boss_kind(stage) == "boss"`, never the list's size. |
| **Achievements** | 30 platform badges (790 points) written for Google Play Games and Apple Game Center. Not wired: `due()` is a stub and only the quick check reads it. | **Kept separate.** Two of its four missing counters (`evolutions`, `evo_fight_max`) are cheap to add in the same end-of-fight write, so step 1 adds them. `bonds` and `bossrush_wins` stay open. Two names are aligned so one word means one thing: the badge "Untouchable" (10 three-star wins) becomes "Flawless Ten", "Giant Slayer" (25 planet bosses) becomes "Boss Slayer 25". "Triple Threat" (3 evolutions in one fight) stays a badge only, not a trophy. |
| **Career, repeat and hero quests, Collection (Codex)** | One-time goals and collection pay-outs. | **Career gains the 30 old trophy steps** (see below). The rest is unchanged; the wall reads some of their numbers. |
| **Promotion ranks** (Cadet to Singularity) | Not cosmetic: each rank gives +6% bolt damage and +6% base shield and hull, stacking; the profile pop-up shows that bonus under the rank. No badge picture. | **Unchanged.** A rank can later give a frame. |
| **Home profile pop-up** | Rank and level in the title, the hero face, the XP bar, five lifetime rows (highest stage, stars, enemies, bosses, hours), "Change picture" and "Trophies" buttons. No name, title or frame. | **Grows a little:** a frame around the face, a title under the rank, the spotlight trophy. "Trophies" opens the wall. |

### The crystals: my recommendation

- **Move them, do not cut them.** Today's 10 trophies x 3 tiers become 30 Career quest steps with the same thresholds and the same crystals (5 / 15 / 40). Same total (600), same moments, so the measured economy does not move. Day one pays about 25 crystals from these today (REVIEW-pods.md); it still will.
- **The wall pays nothing but looks** (titles, frames). That matches your words: "it's to show off your progression".
- Why now and not later: if the wall pays crystals at launch, taking them away later takes something from players. If we move them now, nobody ever notices.
- Old saves: every tier already claimed counts as claimed in Career too. Nothing is paid twice, nothing is taken back.

---

## 3. The wall

### Where it lives

- **Home: Quests, then the Trophies tab** (where it is now). Players know it, and Quests is where you go to collect.
- **Also the Home profile pop-up**, "Trophies" button.
- **Also the end screen**: a small trophy chip when a tier landed. Tap it to jump to that trophy.
- No Home button of its own: Home has enough buttons, and the wall is a place you visit a few times a week.

### The room

- **Not rows of tiles.** A dark room with a soft back wall and lit shelves (quiet gradient, DESIGN-BAR rule 7).
- **Top of the room:**
  - the **spotlight plinth**, larger, with a light beam from above;
  - the **six boss plaques** in a row (dark until that boss is beaten);
  - a line **"Wall 42%"** with a small fill bar.
- **Five shelves**, six trophies each, two rows of three. Shelf chips at the top jump between them (Battle, Long Haul, Skill, Modes, Secrets), so it never becomes a long scroll.
- **Each plinth:** the trophy picture (Luna's, bright neutral metal), the plinth in the tier's metal, a thin fill bar to the next tier (the numbers only when you tap).
- **Not earned yet:** a faint outline of the trophy's own shape on an empty plinth.
- **Secrets:** a blank plate until earned. The shelf shows only "4 secrets left". Once earned, the name, the picture and one line saying what you did appear ("hinted after the fact", as Luna said).
- **Newest:** a tier you have not looked at glows softly until you tap it.
- **Red dot (Quests button and tab):** only for a tier that unlocks something (a title, a frame) or a secret found. Plain tiers just glow on the wall. With about 30 counters ticking, a dot for every tier would be on all the time and dull the dot for real quests.
- **Points and frames are percentages** of the wall that is open, so adding trophies or 4th tiers later never changes what a frame means. A frame once earned is kept. The boss plaques do not count toward the percentage (they are shown, not scored).

### The tier look

| Tier | Plinth | Extra |
|---|---|---|
| Bronze | Warm bronze | none |
| Silver | Cool silver | none |
| Gold | Gold | a small gem |
| Starmetal | A strong lit colour, never dark (for example deep blue with light running through it) so it can never read as an empty slot | a bright gem and a slow glint |

Luna's existing medal frames (icons/trophy_bronze/silver/gold.png) are the colour reference for the plinth metals, so the tiers look the same across the game. The medals themselves retire with the old grid.

### Tapping a trophy

A standard sheet slides up:
- the trophy, large, on its plinth;
- what it counts, in one line;
- the tiers with their numbers: reached ones ticked, the next one with its fill bar. A 4th tier that is not open yet (Star Collector, Pathfinder) is simply not shown: no locked row, no blank number;
- what a tier unlocks (a title or frame, where there is one);
- two buttons: **Spotlight**, and **Go** (where you earn it). Secrets have no Go.

### First open for an old save

A veteran could have 20 or more tiers waiting at once. Instead of 20 glows, the first open plays one **"Your wall so far"** moment: the shelves fill one after another in a single sweep, then everything counts as seen. After that, glows work one by one.

---

## 4. The trophy list for launch (30)

**Pace I sized against** (LONGEVITY-MAP.md): stage 20 about day 4, stage 40 about day 22, stage 60 about week 7 for a light player; then Elite, Expedition, Boss Rush and Horde for months.

**One rule for every ladder:** Bronze in the first days, Silver around week 2, Gold around month 2, Starmetal around month 6 or later. For counts, each step is roughly 5 to 10 times the one before. Today's nine trophies keep their Bronze, Silver and Gold numbers (players carry them over); only their new Starmetal is set by the rule.

**Two words used below:**
- **Fair fight:** a campaign stage 10 or higher, and no more than 10 below your furthest stage. That stops farming stage 1.
- **Hard fight:** an Elite stage, a Boss Rush round, an Expedition Champion platform, or your furthest campaign stage itself. Top tiers of skill feats count only hard fights, so a maxed player cannot farm stages he out-powers.

**All numbers are first guesses.** Step 1 runs the simulator on every one. **No top tier ships until a sim shows a real, dedicated player gets it**; until then its plinth stays hidden. A dead plinth nobody can light makes the wall feel broken.

### Shelf 1: Battle (6), what you pile up by playing

| # | Trophy | Counts | Bronze / Silver / Gold / Starmetal | Reads |
|---|---|---|---|---|
| 1 | **Enemy Hunter** | Enemies destroyed | 200 / 3,000 / 30,000 / 250,000 | `kills` (exists) |
| 2 | **Sky Shield** | Divers shot down | 50 / 500 / 5,000 / 40,000 | `kills_diver` (exists) |
| 3 | **Boss Slayer** | Planet bosses beaten | 1 / 5 / 20 / 60 in hard fights | `bosses` (exists); Starmetal needs a hard-fight count (new) |
| 4 | **Flawless** | Stages won with 3 stars (cleared, base at least half, hero never hit) | 1 / 10 / 40 / 100 in hard fights | `perfect` (exists); Starmetal new |
| 5 | **Star Collector** | Stars earned | 30 / 90 / 180 / opens with Campaign 100 | `stars` (exists) |
| 6 | **Card Shark** | Power cards picked | 50 / 500 / 3,000 / 20,000 | `cards` (exists) |

Boss Slayer and Flawless count every win today, replays included. That is fine for their low tiers (20 and 40), but a top tier of 200 or 500 would mean "replay stage 10 on AUTO 500 times". So their Starmetal counts hard fights only.

### Shelf 2: Long Haul (6), what you built up

| # | Trophy | Counts | Bronze / Silver / Gold / Starmetal | Reads |
|---|---|---|---|---|
| 7 | **Gem Hoarder** | Gems collected | 500 / 5,000 / 50,000 / 400,000 | `gems` (exists) |
| 8 | **Veteran** | Pilot level | 10 / 25 / 50 / 100 (sim first: about 718k XP, not measured) | pilot level (exists) |
| 9 | **Defender** | Hours in battle | 1 / 10 / 50 (no 4th tier) | `hours` (exists) |
| 10 | **Architect** | All building levels added up (9 buildings, Lv.10 each) | 20 / 45 / 70 / 90 | base levels (exists) |
| 11 | **Archivist** | Collection pages completed (enemies, bosses, base, cards; not the heroes page) | 1 / 2 / 3 / 4 | Codex (exists) |
| 12 | **Wardrobe** | Looks earned by play (hero quests, events, trophies, the free row of a season); never Store looks or pod finds | 2 / 5 / 10 / 20 (set to the earned looks at launch) | Skins source (exists), needs a count |

Defender gets no Starmetal: a top tier for hours would reward leaving the phone on, not playing.
Archivist leaves out the heroes page because filling it means owning every hero, which Beacons and money speed up.

### Shelf 3: Skill and Heroes (6), how well you play, not how much

Bronze to Gold count fair fights; Starmetal counts hard fights.

| # | Trophy | Counts | Bronze / Silver / Gold / Starmetal | Reads |
|---|---|---|---|---|
| 13 | **Not a Scratch** | Stages won with the hero never hit AND the base never damaged | 1 / 10 / 40 / 25 in hard fights | `_hp_lost` (exists in battle.gd) + base damage taken in the fight (new) |
| 14 | **Clean Kill** | Planet bosses beaten with the hero unhit during the boss | 1 / 5 / 20 / 20 in hard fights | new |
| 15 | **Steady Hands** | Furthest stage won flown by hand the whole fight (AUTO never on) | stage 10 / 25 / 40 / 60 | new (a "best") |
| 16 | **Autopilot Ace** | Furthest stage won on AUTO the whole fight | stage 10 / 25 / 40 / 60 | new (a "best") |
| 17 | **Underdog** | New furthest stages won with a hero 5 or more levels under your best hero | 1 / 5 / 15 / 30 | new; needs a rule at build (the game has no "recommended power" today) |
| 18 | **Every Hero** | Different heroes you have beaten a planet boss with | 2 / 4 / 8 / 12 | new (a set of hero ids) |

- **Not a Scratch** is different from Flawless on purpose. Flawless already means "hero never hit and base at least half"; Not a Scratch asks for no damage to the base at all. Today's Mission already has a "Pilot untouched" step reading the same `_hp_lost`.
- **Steady Hands and Autopilot Ace** are a fair pair with the same ladder. The rule "AUTO is never safer than by hand" means the hand ladder is never harder to climb; the sim checks both.
- **Every Hero** rewards trying the roster ("favourite hero viable"). Money can speed up owning a hero, but the trophy needs you to win a boss fight with him.

### Shelf 4: Modes and Discoveries (6)

| # | Trophy | Counts | Bronze / Silver / Gold / Starmetal | Reads |
|---|---|---|---|---|
| 19 | **Horde Climber** | Best Horde wave | 10 / 20 / 28 / 34 | best Horde wave (exists) |
| 20 | **Boss Rusher** | Best Boss Rush rounds | 8 / 16 / 22 / 26 | Boss Rush best (exists) |
| 21 | **Pathfinder** | Different expeditions won (not wins; the endless one past 12 does not count) | 1 / 3 / 6 / 12 (opens after expeditions 5-12 are re-tuned) | `runs_won` keys (exists) |
| 22 | **Elite** | Elite stages cleared | 5 / 15 / 30 / 45 | Elite (exists) |
| 23 | **Recipe Book** | Evolutions discovered in a fight (the card book's recipes) | first / a quarter / half / all | new (a set of evolution ids) |
| 24 | **Theme Master** | Fights won with a full base theme, each theme once (fortress, war machine, lifeline, prospector, starfall) | 1 / 2 / 3 / 5 | new (a set of theme ids) |

**What the mode numbers mean, measured** (REVIEW-modes-2.md): a stage-20 kit already reaches Horde wave 26, a stage-50 kit wave 36, a stage-60 kit wave 34. Boss Rush gives 22.3 rounds with a stage-22 kit and 26.3 with a stage-45 or stage-60 kit. So both ladders are steep at the start and flat late: Horde Silver lands around stage 20, Boss Rush Gold mid-game. Their top tiers sit at the best measured result. The sim decides whether to keep them or swap the top tier for a harder feat (for example a Boss Rush to 26 with the base never under half).

**No daily-attendance trophy.** A "full 7-day Mission streak" trophy is dropped: it is a login chore, it fights "no fixed pace", and it cannot be defined cleanly (the streak caps at 7, a missed day takes only one day off, so after 7 it simply stays at 7).

### Shelf 5: Secrets (6), one tier each, a blank plate until found

| # | Trophy | What it really is | Reads |
|---|---|---|---|
| 25 | **By a Thread** | Beat a planet boss with the hero under 5% health | new |
| 26 | **Close Call** | Win a stage with the base under 10% | new |
| 27 | **Comeback** | Win your furthest stage after the base fell on it 3 times. Only real base-falls count: quitting, a pause-quit or an Expedition life lost do not. It means "beat the wall that stopped you". | new (base-falls on the furthest stage) |
| 28 | **Nova Storm** | One Core Pulse destroys 30 or more bugs at once | new (kills per pulse) |
| 29 | **Bare Hands** | Beat a planet boss without using the hero's ability once | new |
| 30 | **Against the Grain** | Beat a planet boss with a hero the boss's element is strong against | new |

Close Call and By a Thread are one-time secrets on purpose: as counters they would teach players to let bugs through. A secret lands on a gold plinth and counts as one point.

### Totals

24 shelf trophies: 21 with four tiers, 3 with three for now (Star Collector, Pathfinder, Defender) = 93 tiers. 6 secrets = 6. **99 tiers at launch.** The wall shows a percentage, so Campaign 100 or the Expedition re-tune can open tiers without moving anyone's frame.

**Dropped from the first draft, and why:** Explorer (now the boss plaques), Giant Killer (same idea as Boss Slayer), Exterminator (a third "kill bugs" count, and its Bronze waited for planet 6), Hero Collector and Hall of Heroes (count heroes owned or starred, which money speeds up), Untouchable (repeated Flawless), Dutiful (login chore), Triple Fusion (already the badge Triple Threat).

**Spare ideas for later trophies:** an Expedition won without losing a life; a full Champion route; Boss Rush or Horde cleared with each enemy family; beat Thornwing without the ability.

---

## 5. The earned moment

### Version 1: end screen only

- A small row on the end screen: the trophy picture(s) reached this fight, on their tier plinth. Tap to open it on the wall.
- Same place and size as the gold "BOSS TROPHY" row. The end screen may have text; the fight may not.
- **No pop inside the fight in version 1.** The fight screen is already full, and a pop landing mid-wave near the pause button is where a stressed thumb goes. Counts are only written at the end of the fight anyway.

### Later, after a phone test with you

- Luna's tiny pop (a trophy on its plinth, no words, a soft chime) can come back, but **only at the win moment or a wave break**, never during a wave, never during a boss entrance or a card pick. We try it on your phone first.

### On the wall (the reveal)

- The new tier's plinth glows. Tap it: the old plinth sinks, the new metal one rises, the trophy turns once and catches the light, a small tier plate ("Silver"), and the title or frame if one unlocks.
- The "small" reward moment of the existing three sizes. A Starmetal tier and a secret get the "medium" one.

---

## 6. Titles, profile frames and the showcase (cosmetic only)

### Titles (15 at launch, all named)

A word or two under your rank. Picked in a small sheet: the title, and "From: Enemy Hunter, Gold". Nothing else.

| Title | From |
|---|---|
| Bug Hunter | Enemy Hunter, Gold |
| Swarm's End | Enemy Hunter, Starmetal |
| Boss Slayer | Boss Slayer, Starmetal |
| Not a Scratch | Not a Scratch, Gold |
| Steady Hands | Steady Hands, Gold |
| Tactician | Autopilot Ace, Gold |
| Underdog | Underdog, Gold |
| Full Roster | Every Hero, Starmetal |
| Wall Breaker | Horde Climber, Gold |
| Hive Breaker | Boss Rusher, Gold |
| Pathfinder | Pathfinder, Gold |
| Elite Pilot | Elite, Gold |
| Fusion Master | Recipe Book, Starmetal |
| Trendsetter | Wardrobe, Gold (earned looks only) |
| Survivor | By a Thread (secret) |

### Profile frames (6 at launch)

A ring around your hero face.

| Frame | From |
|---|---|
| Bronze ring | 15% of the wall |
| Silver ring | 40% |
| Gold ring | 70% |
| Starmetal ring | 90% |
| Boss Hunter ring | All six boss plaques |
| Secret ring | All six secrets |

Rank and planet frames (REVIEW-customisation.md idea 5) can join later in the same slot.

### Where it shows NOW (offline, no server)

- **Home hero card:** your frame and title next to your hero.
- **End screen:** your frame and title by your hero face.
- **Home profile pop-up:** frame, title, spotlight trophy, your hero in the look you chose.
- **"Share my wall"** button on the wall: saves one picture (the room, your hero in his look, your title and frame) for social media. Free marketing. Saving a picture is plain Godot; opening the phone's share sheet may need a small Android plugin, which I would name to you with its source and size before downloading anything.

### The showcase

Saved as one thing: up to 3 trophies, a hero and a look, a title and a frame. Today only the first trophy shows (the spotlight); the other two wait for the show-off profile.

---

## 7. The show-off profile, LATER

Needs cloud saves and guilds. **Do not build any of this until cloud saves exist.**

### What it shows

- Name, title and frame; your hero in your chosen look, in its pose.
- Your 3 showcase trophies, large; wall percentage and the six boss plaques.
- A few records: furthest stage, best Horde wave, best Boss Rush, rank.
- A button to see the whole wall.

### Privacy

- The player chooses what shows (records, hours played, wall). Hours played is off by default.
- Never shown: spending, anything bought, the save itself. (The wall itself already counts nothing bought.)
- Names pass a word filter before they go online.

### What we save NOW so it is ready

- The tier reached for each trophy and **the date it was first reached** ("Gold since March").
- The showcase, the titles and frames owned, the ones worn.
- One small "public card" built from the save by one function. The profile will send only that card, never the whole save.
- No player name yet (question 5).

---

## 8. Art list for Luna

**Style for every trophy:** one object in bright neutral metal (no bronze, silver or gold of its own: the plinth shows the tier). Centred, plain black background, square, readable at 60 px. Made from Starhold's own things (the core and pods, keycards, bug shells, the hero's gear), so the wall feels like this game. Our own designs, nothing from another game. File name = the trophy's id.

### Batch 1: the test (7 pictures), checked on the phone before anything else

| File | What |
|---|---|
| trophy_t_hunter.png | A cup with a blaster crossed over a bug shell |
| plinth_bronze.png | A short plinth, warm bronze |
| plinth_silver.png | The same plinth, cool silver |
| plinth_gold.png | The same plinth, gold, a small gem on the front |
| plinth_star.png | The same plinth in a strong lit Starmetal colour with light running through it, a bright gem |
| plinth_empty.png | The same plinth, dark and unlit (the "not earned" slot) |
| plinth_spotlight.png | A wider, taller plinth for the spotlight, dark with a lit edge |

The check: all four tier plinths and the empty one side by side at phone size (about 60 px), with the faint outline (made in code from her picture's shape) on the empty one. Bronze, gold, Starmetal and empty must never blur together.

### Batch 2: the other 29 trophies

| File | Subject (first ideas; Luna's picks welcome) |
|---|---|
| trophy_t_divers.png | A shield with a falling Diver bug |
| trophy_t_slayer.png | A boss's horned skull on a stand |
| trophy_t_flawless.png | Three stars on a polished bar |
| trophy_t_stars.png | A star-shaped cup |
| trophy_t_cards.png | A fan of three power cards in metal |
| trophy_t_gems.png | A pile of gems on a dish |
| trophy_t_veteran.png | The hero's backpack thruster on a stand |
| trophy_t_time.png | An hourglass with the core's glow inside |
| trophy_architect.png | A tiny model of the base: core and four pods |
| trophy_archivist.png | An open field book with a bug drawing |
| trophy_wardrobe.png | A hero's helmet with a colour swatch fan beside it |
| trophy_scratch.png | A polished shield with the core shining behind it, not one mark |
| trophy_cleankill.png | A boss's broken crest on a stand |
| trophy_steady.png | A flight stick held in a gauntlet |
| trophy_autopilot.png | A small drone on a flight stick |
| trophy_underdog.png | A small hero badge standing on a big bug shell |
| trophy_everyhero.png | Twelve small hero marks around a medallion |
| trophy_horde.png | A tall stack of bug shells on a stand |
| trophy_bossrush.png | A row of small boss masks on a rack |
| trophy_pathfinder.png | A compass with a planet in the middle |
| trophy_elite.png | A cup with the red Elite emblem |
| trophy_recipe.png | Three power card emblems fused into one |
| trophy_themes.png | Five small building icons around a core |
| trophy_thread.png | A heart on a thin thread |
| trophy_closecall.png | A cracked core shield still standing |
| trophy_comeback.png | A cup with a crack mended in gold lines |
| trophy_nova.png | A burst of light out of the core |
| trophy_barehands.png | An empty ability slot, glowing |
| trophy_grain.png | Two element crystals, the small one breaking the big one |

### Batch 3: plaques and frames (7 pictures)

| File | What |
|---|---|
| boss_plaque.png | An empty wall plaque, dark metal, a round hole in the middle (the boss picture goes in it) |
| frame_bronze.png, frame_silver.png, frame_gold.png, frame_star.png | Round profile rings, see-through middle, on black |
| frame_boss.png | A ring with six small boss marks |
| frame_secret.png | A ring with a "?" motif |

**Total: 43 pictures.** At her pace (25-35 simple single-object pictures a week, LONGEVITY-MAP.md) that is about 1.5 weeks, batch 1 first.
**Not for Luna:** the room, the shelves, the outlines and the glow are menu work in code. If any of it looks off, it goes back to her as a brief, not a code workaround.

---

## 9. Build steps and size

**When:** after the freeze cycle. Luna's batch 1 can be done earlier so it is ready.

| Step | What | Claude | Luna |
|---|---|---|---|
| 1 | **Data and sims.** The 30 trophies, tiers, shelves, secrets, titles, frames. The 30 Career quest steps that take over the crystals (old claims carried over). The new counters written at the end of each fight: hard-fight boss wins and 3-star wins, untouched and no-base-damage wins, clean boss kills, best stage by hand and on AUTO, underdog wins, heroes with a boss win, evolutions found, themes won, the six secrets, plus `evolutions` and `evo_fight_max` for the badges. First-reached dates, the showcase, the public card. **Sim every threshold** and hide any top tier no real player reaches. Checks in the quick check. | 3 days | batch 1 |
| 2 | **The wall page.** Room, shelves, plinths, outlines, fill bars, spotlight, boss plaques, glows, the trophy sheet, the reveal, the first-open "your wall so far". | 2-3 days | batch 2 |
| 3 | **The earned moment.** The end-screen row, the red dot rule. | 0.5 day | |
| 4 | **Titles, frames and sharing.** The picker, the frame and title on the Home hero card, the end screen and the profile pop-up, "Share my wall". | 1-1.5 days | batch 3 |
| 5 | **Review.** Pictures of every state, an old-save test (a veteran's first open), a phone check with you, the economy check (crystals unchanged, now from Career). | 1 day | redos |

**Total: about 7-9 days for me, 43 pictures for Luna.**

Not in this plan: the fight pop (after a phone test), the show-off profile, a player name online, guilds.

---

## 10. Questions for Rudy

1. **Top tier name:** "Starmetal" (my pick, it ties to Starhold), or another word?
2. **The old crystals:** move the 600 into Career quests now, same amounts and moments, so the wall is cosmetic from day one (my pick), or keep them on the wall until the big balance pass?
3. **The fight pop:** end screen only for version 1 and try Luna's tiny pop on your phone later (my pick), or build the pop now (at the win moment only)?
4. **Looks from trophies:** should a few Starmetal tiers also give a named colourway for every hero (one a month fits Luna's pace), or keep trophies to titles and frames?
5. **Player name:** add a name you type now (shown on your card and in "Share my wall"), or wait until it can go online with the show-off profile?

---

## Where it lives (for Claude)

- Today's trophies: progress.gd (TROPHIES, TROPHY_REWARD, TIER_NAMES, TIER_COLORS, `trophies()`, `claim_trophy`, `stat()`, red dots at about line 380), save key `trophies_claimed` (tier claimed per id).
- Today's tab: quests.gd (tab index 2; `class Medal` with FRAMES = icons/trophy_*.png cut by tools/cut_luna67.gd; `_trophy_tile`, `_trophies`, `_trophy_sheet`, `stat_pic`, `_dbg_trophy`).
- New: trophies.gd (table, tiers, shelves, secrets, titles, frames, fair/hard fight rules, public card) and trophy_wall.gd (the page). Quests tab 2 opens the wall. Career quest steps for the old crystals.
- Per-fight data: battle.gd `_hp_lost` (third star = `_hp_lost <= 0.0`, about line 5300), the run record (`"perfect"` = won and 3 stars, about line 5374), `_end_run` / `_end_flush`, progress.gd `record_run_in` (adds `bosses`, `bosses_any`, `perfect` on every win, replays included).
- Boss plaques: battle.gd `boss_trophy_reward` / `boss_trophy_take` (also mini-boss stages via `Beacons.campaign_first`; Elite firsts via `Beacons.elite_first`), `_boss_trophy_row`, save `boss_trophies`; filter by `StageData.boss_kind(stage) == "boss"`.
- Profile: hub.gd `_profile_popup` (about lines 1010-1030), `_hero_face`, `_next_profile_pic`; new save keys `trophy_dates`, `showcase`, `titles`, `frames`, `title_on`, `frame_on`, plus the new trophy counters under `stats`.
- Looks: skins.gd (`grant`, SOURCE_TEXT has "trophy", CW_SOURCE; Wardrobe counts only non-store, non-pod sources).
- Platform badges: achievements.gd (add `evolutions`, `evo_fight_max`; rename `perfect_10` and `bosses_25`; `bonds`, `bossrush_wins` still open).
- Other reads: codex.gd (5 pages; Archivist uses 4), horde.gd, bossrush.gd, runs.gd (`runs_won` = one key per expedition, `"e<n>"`), promotion.gd (ranks; Mission streak NOT used), base.gd (THEMES, 9 buildings, MAX_LEVEL 10), cards.gd (FUSIONS for Recipe Book).
- Tests: tools/dev/smoke.gd (trophy stats and pictures), tools/dev/economy_check.gd (crystals now from Career), tools/balance_sim.gd and tools/dev/expedition_sim.gd (thresholds).
- Art: art_src/trophies/ (Luna's renders), a new tools/cut_trophies.gd, game pictures in icons/trophies/.
- Background: LONGEVITY-MAP.md (decisions 6, 7, 10), REVIEW-customisation.md (ideas 1, 4, 5, 14), REVIEW-modes-2.md, REVIEW-pods.md, ROADMAP-SOCIAL.md.

---

## Decisions (Rudy, 4 Dec 2026)

Yes to all five picks:
1. Top tier name: **Starmetal**.
2. The 600 old trophy crystals move to **Career quests** (same amounts, same moments); the wall is purely for show from day one.
3. Version 1: the earned moment on the **end screen**; Luna's tiny in-fight pop tried on the phone later.
4. Trophies give **titles and frames only** (no colourways).
5. **No typed player name yet**; it comes with the online show-off profile.
Built after the freeze cycle (LONGEVITY-MAP.md).

**Art cutting notes (5 Dec, all 43 pictures delivered):** the frames are on plain black with the same outline as
frame_bronze. Cut them with the careful key (only true black, `_solid(img, 1, 5, 2, true, 1500)`: it also clears the
closed middle). frame_boss and frame_secret have pure-black deep shadows on their lower half: cut them with the keyed
silver ring's alpha as their mask (same canvas, same outline), as cut_pose.gd does for the Veteran looks.
frame_bronze, frame_gold and frame_star were delivered with Luna's own see-through middle (alpha already in the file).
