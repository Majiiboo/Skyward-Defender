# Longevity map

Written 4 Dec 2026 for Rudy, Luna and Claude. It maps every track that keeps a player coming back: what pulls at each point, where tracks stall, what is missing, and what to do next. It comes from seven readings of the game as it is now (dev469), plus the review and plan files.

How to read the numbers:
- **Measured** means it came from a test run.
- **Model** means a hand-made plan model.
- **Estimate** means Claude worked it out from prices and rates.
- "The light player" plays about 20 minutes a day. "The regular player" plays about an hour.
- The new hero side (Recruit Beacons, shard unlocks, the hero part line, hero chips) has **not been measured at all** since it was built on 3-4 Dec. The pace models also disagree. The newer economy run puts stage 60 at about day 44-51 for the light player. The older careful model (dev462) puts it at about day 68. Read every day number as a rough guide.

---

## 1. The short version

- **The first two weeks are rich.** Something new opens every one or two stages up to stage 25. Cards open fast, and a second and third hero arrive by about day 3. This part works.
- **After about day 12 the game grows mostly in numbers.** By then almost every new way to play is open: all power cards and evolutions, all buildings and themes, every mode.
- **The big wall is stages 45-60**, about days 25-50 for the light player. About ten tracks stall at once there, all waiting on the same coins. Only the daily jobs, the weekly event and Patrol keep moving.
- **After stage 60 (about week 7) nothing new arrives.** The unlock list ends at stage 57 and the Home goal line runs dry. Recruit Beacon income drops from about 19 to about 8 a week. Hero Cores start to slow every hero track at the same time.
- **The danger zone is roughly week 7 to week 22.** Every track is slow, nothing is new, and the far goals are months away: Ember, red stars, weapon Lv.30.
- **The game pushes players toward one hero.** Each new hero starts from zero on levels, weapon, mastery and cards, with no catch-up. The modes reward the single best hero. The Wingmate, the one feature that rewards owning several heroes at once, is built but switched off.
- **Nothing comes after the top.** Lv.100, red 5, weapon Lv.30, a full Star Chart and all chips each end with nothing after them. There is no finish-line sink.
- **Customisation is a pillar, but it is nearly empty.** It holds 13 skins and 2 colourways. Play earns no look except the five-star look. A free player can buy everything by month 3-6, just as the other tracks run out.
- **Several rewards look alive but are dead.**
  - Weapon chips almost never have a free slot.
  - Today's Mission's third step was never earned in testing.
  - The Veteran colourway has no art.
  - Pilot level stops mattering around day 19.
- **What to do first:** this is Luna's order, and the data supports it.
  1. Spend one cycle adding no new systems.
  2. Make the breadth we have matter: Heat on cleared planets, one reason to rotate heroes, and Horde and Boss Rush that grow with you.
  3. Measure where players stop.
  4. Grow the roster on that evidence.

---

## 2. The clocks

Every track, grouped by how often it pays.

**Labels:**
- **PLAY-CHANGING** means it changes how you play.
- **numbers** means it makes you stronger.
- **materials** means it is the price of something else.
- **cosmetic** means it is a look only.

### Every session

| Track | What you get | Opens at | State |
|---|---|---|---|
| Campaign stages 1-60 | PLAY-CHANGING: a new planet, enemy family and boss every 10 stages | Stage 1 | Built |
| Power cards and their 5 levels (inside a fight) | PLAY-CHANGING, resets each stage | Stage 1 | Built |
| Evolutions in a fight (main card + partner), hero signatures | PLAY-CHANGING, about 1.4 a fight (measured) | Stage 1-2 | Built |
| Base cards and bonds (inside a fight) | PLAY-CHANGING | Stage 5 | Built |
| Weapon mastery (kills) | numbers; step 5 is PLAY-CHANGING | Stage 1 | Built |
| Hero quests (10 steps per hero) | numbers (shards, coins); promises a Veteran colourway | With each hero | Built, colourway art missing |
| Hero contracts | numbers (shards) | Stage 6 | Built |
| Repeat quests | numbers | Stage 3 | Built |
| Horde | numbers (coins); milestones pay once | Stage 12 | Built |
| Boss Rush | numbers (coins); milestones pay once | Stage 21 | Built |
| Season Pass XP | feeds the monthly track | Stage 8 | Built |
| Early hero, weapon and building levels | numbers | Stage 1 | Built |

### Daily

| Track | What you get | Opens at | State |
|---|---|---|---|
| Daily quests (8 a day) | numbers, about 15 crystals, a Keycard on the 3rd | Stage 1 | Built |
| Today's Mission and its 7-day streak | numbers, the weekday's part line | Stage 7 | Built |
| Daily gift (7-day loop) | numbers | Stage 1 | Built |
| Daily Spin | numbers | Stage 4 | Built |
| Today's Deals | numbers | Stage 6 | Built |
| Free Daily Pack, free Uncommon pod | materials | Stage 1 | Built |
| Patrol (up to 3 collects a day) | materials | Stage 4 | Built |
| Forge daily crafts | materials | Stage 11 | Built |
| Research Lab timers | numbers; the keystones are PLAY-CHANGING | Stage 12 | Built |
| Expedition (at most one new one a day) | PLAY-CHANGING run deck; prizes | Stage 15 | Built |
| Welcome-back gift | numbers | Always | Built |
| Fuel refill | a gate, not a reward | Stage 5 | Built |

### Weekly

| Track | What you get | Opens at | State |
|---|---|---|---|
| Weekly Event and its points track | numbers, Recruit Beacons; 2 weeks in 6 hand everyone a set hero (PLAY-CHANGING) | Stage 18 | Built, 6 themes repeat |
| Event token store | numbers, shards | Stage 18 | Built |
| Free Weekly Pack | Keycards | Stage 10 | Built |
| Featured hero (double share in beacons) | collection | Stage 10 | Built |
| Legendary-tagged beacon (top of the event, every 4th week) | collection | Stage 18 | Built |
| Sunday beacon from Today's Mission | collection, effectively dead (step 3 is never earned) | Stage 7 | Built |
| A weekly quest track or catch-up for missed days | none | none | **Missing** |

### Monthly

| Track | What you get | Opens at | State |
|---|---|---|---|
| Season Pass (30 tiers, free and premium) | numbers | Stage 8 | Built, same rewards each season |
| 30-day gift track (mystery pods) | day 30: shards for a hero you choose (PLAY-CHANGING) | Stage 1 | Built |
| Free Monthly Pack | numbers | Stage 10 | Built |

### Long grind (weeks to months)

| Track | What you get | Opens at | State |
|---|---|---|---|
| Hero roster: 12 heroes through Recruit Beacons | PLAY-CHANGING | Stage 10 | Built; 8 more heroes planned |
| Beacon luck counter (Legendary shards every 100 opens) | collection | Stage 10 | Built |
| Hero levels 1-100 and milestones | numbers; twin shot (Lv.35), pierce (Lv.50) and bursts (Lv.60) are PLAY-CHANGING | Stage 1 | Built |
| Star ladder: gold 1-5, red 1-5 | numbers and perks; star 5 is PLAY-CHANGING (Specialty weapon, five-star look) | About stage 4 | Built |
| Hero parts (Suit Patch, Servo Joint, Hero Core) | materials | Hero Lv.5 | Built |
| Hero chip slots (5 per hero) | numbers | Star 1 | Built |
| Weapon levels 1-30 | numbers | Stage 1 | Built |
| Weapon parts (Scrap Barrel, Focus Lens, Prime Coil) | materials | Stage 3 | Built |
| Star Chart (40 stars) | numbers; 4 new cards at 10/20/30/40 stars | Heroes page | Built |
| Building levels 1-10 | numbers; Lv.5 perk and Lv.10 evolution are PLAY-CHANGING | Stage 5 | Built |
| Drone levels and drone stars | numbers | Pilot Lv.8 | Built |
| Research Tree | numbers; keystones PLAY-CHANGING | Stage 12 | Built |
| Elite Campaign | numbers (double enemy health) | Stage 25 | Built |
| Rank Trials (10 ranks) | numbers (+6% per rank) | Stage 9 | Built |
| Element Trials (6 ladders of 5) | numbers, shards | Stage 9 | Built |
| Expeditions 1-12, then endless | PLAY-CHANGING runs | Stage 15 | Built |
| Collection book | crystals | Stage 1 | Built |
| Gold trophies | crystals | Stage 1 | Built |
| Legendary pod find (every 30 Epic opens) | materials | About stage 10 | Built |

### One-time

| Track | What you get | Opens at | State |
|---|---|---|---|
| Base pods 2-4 | PLAY-CHANGING | Stages 5 / 10 / 18 | Built |
| The 9 buildings | PLAY-CHANGING | Stages 5 to 25 | Built |
| 5 base themes and their pulse powers | PLAY-CHANGING | Stages 19-26 | Built |
| Core Pulse | PLAY-CHANGING | Stage 7 | Built |
| Drone bodies and pods; support drone | PLAY-CHANGING | Pilot Lv.8; stage 14 | Built |
| Cards unlocked by hero level (to Lv.25) and evolutions (to Lv.30) | PLAY-CHANGING | Hero Lv.1-30 | Built |
| Ability upgrades (3 per hero) | the 3rd is PLAY-CHANGING | Hero page | Built |
| Weapon shapes II and III | PLAY-CHANGING | Weapon Lv.10 / Lv.20 | Built |
| Hero capstone at weapon Lv.30 | PLAY-CHANGING | Weapon Lv.30 | Built |
| Specialty weapon | PLAY-CHANGING | Hero star 5 | Built |
| Weapon chips (14, bought once) | PLAY-CHANGING, but almost never a free slot | Stage 1 | Built |
| Hero chips (13, bought once) | numbers | Stage 1 | Built |
| Research keystones | PLAY-CHANGING | Late in the tree | Built |
| Stage Bounties (55) | crystals, parts | Stage 6 | Built |
| Star chests (18) and story notes (18) | numbers; story | Stage 1 | Built |
| Career missions (10) | numbers | Stage 1 | Built, ends at stage 30 |
| Mode unlocks and the "Next up" card | PLAY-CHANGING | Stages 3-57 | Built |
| Looks: 13 skins and 2 colourways | cosmetic | Stage 1 | Built, thin |
| Five-star look | cosmetic | Hero star 5 | Built |
| Loadouts (3) | convenience | Stage 13 | Built |

### Planned or switched off

| Track | What you get | State |
|---|---|---|
| Heat 1-10 on cleared planets | PLAY-CHANGING | Idea, not decided |
| Campaign stages 61-100 (four new planets) | PLAY-CHANGING | Planned, not built |
| 8 more heroes (a 20-hero roster) | PLAY-CHANGING | Planned |
| Spare red-5 shards turned into beacons | collection | Planned, not built |
| Hero Cores and other top parts in Supplies; a Focus Lens drop on boss stages | materials | Planned, not built |
| Research levels inside nodes | numbers | Planned, not built |
| Building Lv.11-15, scrap exchange, drone parts | numbers | Planned, not built |
| Free looks from the Season, trophies, events, modes; mode medals | cosmetic | Planned, not built |
| Player name, titles, frames, Wardrobe level | identity | Planned, not built |
| New card families, the Dark card, Sealed Draft day | PLAY-CHANGING | Ideas |
| Ranked weekly tournaments, guilds | PLAY-CHANGING | After launch |
| Store badges (Google Play / Game Center), rewarded ads, real-money store | identity, extras | Written, switched off |

---

## 3. A player's first 90 days

This is the light player (about 20 minutes a day), using the newer economy run where it exists. **(est.)** marks an estimate.

| When | Where he is | What pulls now (close) | What is far |
|---|---|---|---|
| **Day 1** | Stages 1-8 | A new thing every stage or two: AUTO (3), Spin and Patrol (4), the Base (5), elements, Bounties, contracts and Deals (6), Core Pulse and Today's Mission (7), Season Pass (8). Most cards open fast. The first evolution (his signature) comes in fight one or two. Bronze trophies give about 73 crystals on day one. | The first boss; a second hero |
| **Day 3** | About stage 10-20 (stage 10 on day 2) | First boss: Sparks joins free and 10 Recruit Beacons give a first open-10, so a third hero is likely. Then the Forge (11), Horde and the Research Lab (12), Loadouts (13), Expedition (15), the 4th pod and the Weekly Event (18, about day 4). | Hero Lv.20 is the cap at star 2. From here to about stage 25 **no new cards open** (est.) |
| **Week 1** | About stage 24-26 | 3 heroes (model). Star 3 (about day 7). Boss Rush (21), Elite (25). All 9 buildings and every base theme can be built by stage 26 (est. day 7-10). Weapon Lv.9 (model). Mission streak at full. One hero-quest ladder done (est.) | Weapon shape II (Lv.10) |
| **Week 2** | About stage 30 (day 11-12) | 4 heroes. Weapon Lv.10-12, so shape II arrives (est. day 8-10). The last cards and evolutions (hero Lv.25-30, est. day 5-12). Career missions finish (est. day 12). Day 14 of the 30-day track: an Epic chip. | Research keystones, star 4 |
| **Month 1** | Stage 40 (day 22-23), stage 50 (day 30) | 6 heroes: all Uncommons and the first wanted Rare (model). Star 4 (about day 30). Weapon Lv.14-16. 16 Star Chart stars (measured). Season tier 30 (est. day 22-25). Day 30: 50 shards for a hero you choose. Mastery step 5 at about stage 45-48 (measured). | **The stage 45-60 wall begins.** Star 5, weapon Lv.20 |
| **Month 2** | Stage 60 at about day 44-51 (the older model: day 68) | First Epic hero (about week 7, model). Weapon Lv.18 at stage 60 (measured). Hero Lv.37 at stage 60 (one run). Research done (est. day 35-45). The last unlock (Expedition 12, stage 57). Buildings around Lv.8 (model). | Star 5 (est. day 60-90). After stage 60, beacons drop to about 8 a week |
| **Month 3** | Past stage 60: Elite, Rank Trials, Expeditions, events | All Rare heroes (est. week 8-9), both Epics (est. week 9-10). Star 5: the Specialty weapon and the five-star look (est.). Weapon Lv.19 (model), shape III after Lv.20 (est. week 10+). A Legendary pod find (est. month 3). | Ember (model about week 22, week 25 if the top of the event is missed). Hero Cores for Lv.45+ and star 5+. Red stars, weapon Lv.30, buildings Lv.10 (model day 90-180), Lv.100 |

**What this shows:** days 1-12 are packed, and month 1 still has close goals. From about week 7 every close goal is a slow number (the next weapon level, the next building level), while the play-changing goals sit far away: the Specialty and five-star look at star 5, shape III, Ember. That breaks the rule "the next goal close, the far goals far". Here the next goal is far too.

---

## 4. Walls

### The four zones

| Zone | When | What stalls | How bad |
|---|---|---|---|
| **A. The star-2 level cap** | Stages 10-25, about days 2-7 | Hero Lv.20 is the cap until star 3. Cards and evolutions stop opening. The shards for the next star are the wait. | Mild. Many new modes and buildings open in the same days, so it is hidden. |
| **B. The stage 45-60 stack** (danger 1) | About days 25-50 | Campaign wins fall to about 6 / 4 / 3 / 1 of 16 at stages 45 / 50 / 55 / 60 (measured). On the same coins at the same time: a hero level takes up to 7 fights; star 5 costs 80,000 coins and 100 shards; weapon Lv.10-20 gives no new way to play for about 85,000 coins; mastery step 5 needs 60,000 coins and 120,000 kills; buildings Lv.7-10 cost 11,000-21,000 coins a level; Lab tiers 4-5. Also Elite 51-60, late Bounties, Expeditions 10-12, Rank Trials 4-5, Element Trials step 5. | **Severe.** About ten tracks stall at once. Only dailies, the weekly event and Patrol move. |
| **C. The post-60 dead zone** (danger 2) | About week 7 to week 22 | No new stages, story or unlocks. Recruit Beacons drop from about 19 to about 8 a week. Hero Cores are needed from hero Lv.45 and star 5 (125 Cores to Lv.100, plus stars). Hero chip slots 4 and 5 wait on red stars. Coin cost per hero level grows steeply. Horde and Boss Rush do not grow with you. Pilot level, career missions and early trophies are already finished. | **Severe.** Every hero track slows together and nothing is new. |
| **D. The emptiness** | Months 3-6 | Every look already bought (crystals pile to 4,300-7,100 at six months, model). Buildings and Lab full. Every hero but Ember owned. Alloy, Cells and essence piled into the tens of thousands with nowhere to go. | Not a wall but nothing to do. Only daily and weekly chores are left. |

### Single-track walls worth knowing

| Wall | When | Note |
|---|---|---|
| Fuel | Week 1, for players who play an hour or more | 15-19 minutes of waiting a day, in the week they are keenest. Never again after week 4. |
| Research timer jumps | After stage 12 | 10 minutes, then 2 h, 8 h, 16 h, 24 h. Rudy called the jump "a shock". Levels inside nodes (planned) would smooth it. |
| Weapon Lv.20-30 parts | Post-campaign | Focus Lenses and Prime Coils have no regular drop; the planned boss-stage Lens drop is not built. |
| Ember, the only Legendary hero | About week 22 (model) | Hangs on one source: the event's top tier and the luck counter. Nobody has checked that a light player reaches the top tier. |
| Legendary pod find | About every 3 months | "On the long side" (review). |
| Hero chip slots | Slot 4 at red 1 (est. day 120-180) | The Mythic chip opens at stage 50 with nowhere to put it for months. |

---

## 5. The endgame

A player with a maxed main hero (Lv.100, red 5, weapon Lv.30, buildings Lv.10) has these left:

| What is left | Is anything new in it? | Does it grow? |
|---|---|---|
| Level the other 11 heroes | New heroes, but the same climb each time | Yes, but slowly and with no catch-up |
| Elite Campaign | The same 60 stages with double enemy health | Ends at Elite 60 |
| Rank Trials to the top rank (Singularity) | No | Ends |
| Expeditions past 12 | Generated names, a flat prize, +4% health each | Endless, never measured |
| Horde and Boss Rush | No | **No.** Enemies are built from your best stage, so a stronger kit climbs no higher. |
| Today's Mission, Weekly Event, Season Pass | 14 Mission scenarios, 6 event themes, the same Season rewards | They repeat |
| Buy the remaining looks | 13 skins, 2 colourways | Ends |
| Patrol | No | Flat |

**What is missing at the top:**
- **A finish-line sink.** Nothing turns the piles (coins, spare shards, Alloy, Cells, pilot XP) into anything. Each pile grows forever with no use.
- **Content that scales.** No mode gets harder as you get stronger. Heat, harder Expeditions and tougher bosses are only ideas.
- **Goals of your own choosing.** No mastery looks, no titles, no Legend step for a red-5 hero.
- **A reason to keep a second hero going.** See section 6.
- **New things on a schedule.** The event has 6 themes on repeat. The Season pays the same every month. No new looks arrive unless Luna paints them.
- **Something to show.** No player name, title, frame or trophy shelf, and the store badges are not wired.

Every answer to this is planned but unbuilt: Campaign 100, Heat, the Legend step, Colossus Week, Hero Trials, ranked play, guilds. The plan's long-term hope rests on 8 more heroes, which would also arrive in the same "same climb again" shape.

---

## 6. Rotation

### What pushes players to use many heroes, weapons and modes today

| Pull | Strength |
|---|---|
| Hero quests and contracts, one set per hero | Good, but both finish quickly for the hero you play, and they overlap (same counts, same reward) |
| Element Trials: each ladder needs a hero of that element | Good, the only mode that demands variety |
| Boss and Elite shards go to the owned hero the planet is weak to | Mild |
| Elements: x1.2 strong, x0.9 weak | Mild, on purpose (a favourite hero must stay viable) |
| Recruit Beacons spread shards across all heroes; the featured hero doubles | Feeds collecting, not playing |
| Weekly Event: 2 weeks in 6 hand everyone a set hero | Good, but only 2 in 6 |
| Day 30 of the gift track: shards for a hero you choose | Mild |
| Hero chips, the Star Chart and the Research Tree count for every hero | Good: a second hero is partly kitted for free |
| The free weapon refund moves levels between heroes | Makes switching cheap, but nothing builds up across heroes |
| Collection book: the heroes and cards pages | Mild |
| Base themes: 5 sets with different pulse powers | In theory; levels live on each building, so most players settle on one set |

### What pushes players toward one hero

| Push | Why it matters |
|---|---|
| Every new hero restarts at Lv.1, with steep coin prices and no catch-up | The biggest one. A second hero is a full re-climb. |
| Each weapon has its own 430,000-coin climb and its own 120,000-kill mastery | A second hero realistically never sees shape III, his capstone or mastery 5 |
| The card ladder restarts per hero | Only his hero card and signature are new |
| Season premium shards, deal shards and stage-offer shards go only to the hero on duty | They pile power onto one hero |
| Campaign, Elite, Horde, Boss Rush, Bounties, Expedition and Mission all reward the best-kitted hero | Yet hero choice decides late wins: 0 of 6 against 5 of 6 at stage 60 with the same kit (measured) |
| The Wingmate is switched off | The feature that would reward owning several heroes at once |
| All 12 signature evolutions give the same power (+25% damage, -15% damage taken) | Collecting signatures gives a new look but nothing different to play |
| Drone stars are kept per body | Switching drones restarts a 505,000-coin climb (soon in effect, once the star cap is switched on) |

**Net result:** the game rewards *owning* many heroes, but not *playing* them. Luna's point holds: once the best hero is maxed, the other eleven have no job.

---

## 7. Gaps and recommendations, in order

**Labels:**
- **Horizontal** means new options.
- **Vertical** means bigger numbers.
- **Luna art** is counted in pictures. Every count is an estimate.

**1. Freeze new systems for one cycle** (Luna)
- **Why:** the data backs her. Many tracks are built but half-done or unmeasured: hero progression, chips, keystones, the Expedition re-tune. "Breadth dilutes."
- **Cost:** none. It is a decision.
- **Type:** neither.

**2. Break up the stage 45-60 stack** (Claude; already KNOWN OPEN 1)
- **Why:** no wall where every track stalls at once. "Patience is key" only works if something still moves.
- **What:** in the planned big balance pass, stagger the costs rather than only lowering them. Move one play-changing unlock into the stretch, for example a cheaper path to star 5 or weapon shape III earlier. Give the weapon one new step between Lv.10 and Lv.20.
- **Cost:** balance pass (already planned), small code.
- **Type:** vertical, but it unblocks horizontal goals.

**3. Heat on cleared planets** (Luna's first pick; Claude agrees)
- **Why:** it makes the existing 60 stages last. It is a reason to return to old planets, and it is content that grows with you.
- **What:** a dial from 1 to 10 per planet: more bugs or a Mission twist each step, a bit more pay, a Heat badge.
- **Cost:** medium code, a handful of badge pictures, one balance run.
- **Type:** horizontal. It is far cheaper than Campaign 100, and it fills the post-60 dead zone.

**4. Make Horde and Boss Rush grow with you** (found in the data)
- **Why:** today a stage-60 kit climbs *fewer* Horde waves than a stage-20 kit. Their milestones are gone after a few runs. Horde also pays about 3x a campaign stage per Fuel, so it becomes the coin farm.
- **What:** build their enemies from the kit, or let them use the Heat dial, and add milestones that keep coming.
- **Cost:** small-medium code, no art, one balance run.
- **Type:** horizontal.

**5. One reason to rotate heroes** (Luna; Claude)
- **What:** pick one, and see question 3.
  - **Hero spotlight:** the week's featured hero (already chosen for beacons) also earns double quest progress and shards in fights.
  - **Turn the Wingmate on.**
  - **Catch-up for a second hero (the Training Link idea):** he levels cheaply up to a few levels below your best hero.
- **Why:** a maxed best hero makes the other eleven pointless. This is also the cheapest way to make the 8 future heroes worth adding.
- **Cost:** small code each, no art, a balance check.
- **Type:** horizontal.

**6. Fix the dead and broken rewards** (found in the data)
- **Why:** each one is a goal a player sees, chases and finds empty. That costs trust.
- **Cost:** mostly small code, no art, except the Veteran colourway (about 12 small Luna jobs, or drop the promise).
- **The list:**
  - **Weapon chips** have almost no free slot: slot 1 holds the weapon's own shape, and slot 2 comes after the campaign. Give chips a window, for example a chip slot of their own from weapon Lv.10.
  - **The "pilot untouched" step** in Today's Mission was never earned in testing, so the Sunday beacon is dead. Campaign star 3 uses the same rule and may be near unreachable late. Loosen it (for example "lost less than a tenth of health").
  - **The Veteran colourway**, the top hero-quest reward, has no art.
  - **The Lv.95 hero milestone** repeats "twin shot", which does nothing the second time.
  - **Spare shards after red 5** have no use. Build the planned turn-in for beacons.
  - **Pilot level** stops mattering on about day 19. Give the overflow a use (the "Renown" bar idea).
  - **Career missions** stop at stage 30. Add planets 4-6.
  - **The Collection book** does not count evolutions or bonds, the most exciting card content.
  - **Rank Trials** open 10-15 stages too early, so the player hits a cliff and then waits. Also, rank 7 is harder than rank 8 after it.
  - **The Specialty row** on the weapon ladder says "Legendary". Now that Legendary is a hero rarity, it should say "five stars".
  - **Daily rewards** (gift, quests, spin) pay the same at stage 60 as at stage 5. Let them grow with the stage.
  - **The Home line "A new hero can join"** may still check the old coin rule. Check it.

**7. Free looks earned by play** (Claude; review of customisation)
- **Why:** customisation is a pillar, and it is the best kind of sideways growth. Today play earns no look except the five-star look.
- **What:** start with one source: a colourway on the last free Season tier each month. Then gold trophies, then mode medals (a Horde trail, a Boss Rush frame, an Expedition banner).
- **Cost:** small code. Luna: one colourway a month (est. a small job per hero look), and mode medals about 12 pictures.
- **Type:** horizontal, cosmetic.

**8. A finish-line sink** (Luna)
- **Why:** with nothing after the top, the most loyal players stop. Rudy wants the game to last a lifetime.
- **What:** one overflow track that turns the piles into something small and steady.
  - Spare shards, pilot XP and Alloy feed a Renown or Legend step.
  - The rewards are cosmetic marks, titles and an occasional beacon.
  - Also a Paint Shop, where Alloy, Cells and essence make colourways.
- **Cost:** medium code. Luna: a few marks and frames.
- **Type:** horizontal (cosmetic) where possible, not +2%.

**9. Smooth the post-60 parts wall** (found in the data)
- **Why:** Hero Cores, Focus Lenses and Prime Coils gate every late track, with few regular sources. Suit Patches pile up early while Servo Joints run short.
- **What:** build the planned top parts in Supplies and the boss-stage Lens drop, then tune the part line in the balance pass.
- **Cost:** small code, balance.
- **Type:** vertical.

**10. A small, regular content drop** (Claude; Luna)
- **Why:** "new things on a clock" keeps players coming back for years. Today the event repeats every 6 weeks and the Season pays the same every month.
- **What:** one new event theme a month, one new look line on a regular beat, and a mode-of-the-week twist.
- **Cost:** small code per item. Luna: a steady small load (the real limit).
- **Type:** horizontal.

**11. Measure where players stop** (Luna)
- **Why:** nothing on the hero side has been run. The two pace models disagree by about 3 weeks on stage 60. The crystal balance since beacons arrived is unknown.
- **What:** one economy run with the new hero side, and a model of a player past stage 60. After launch: real data on where people quit.
- **Cost:** test runs only.

**12. Campaign 100** (already planned)
- **Why:** new planets are the strongest play-changing content.
- **Cost:** large in Luna's art (four planets of enemies, mini-bosses, bosses and skies; est. 100+ pictures) and large in balance. It also sits on top of the unsolved stage 45-60 wall.
- **When:** after Heat.
- **Type:** horizontal.

**13. Grow the roster, on evidence** (Luna; Claude)
- **Why:** heroes are the best play-changing unlock. But about 50 pictures per hero is the real limit (8 heroes is about 400 pictures), and a roster growing faster than it can be finished means lots half-done.
- **What:** grow only after 5 (rotation) and 11 (measuring).
- **Cost:** the largest Luna cost, plus balance.
- **Type:** horizontal.

**14. An identity layer, then social** (review of customisation; social roadmap)
- **Why:** ranked play and guilds need something to show first.
- **What:** player name, titles from trophies, planets and ranks, and a few frames. Wire the store badges.
- **Cost:** small-medium code. Luna: frames, about 10-15 pictures.
- **Type:** horizontal.

**Also found in the data, smaller:**
- **Alloy and Plasma Cells pile up** with almost no outlet since 4 Dec.
- **Fuel binds only in week 1**, and only for keen players. A bigger tank in week 1 would fix that.
- **Nothing covers a missed day.** The weekend player ends with fewer heroes (9 against 12 on day 90, model).
- **The Season Pass is a fixed 30-day window.** A late starter gets a partial first season.
- **Rook Ceremonial costs the same as a Neon skin but does not fly in the fight.**
- **The paperwork total for the Star Chart** (795,000 coins) does not match its prices (910,200).

---

## 8. Rules of thumb for every new idea

Hold each new idea against these before building it.

1. **Which clock is it on?** Session, daily, weekly, monthly, long grind or one-time? If its clock is already crowded, move it.
2. **Does it change how you play?** If it only adds +x%, it must lead to something that does.
3. **Is the next step close?** It should be reachable in a session or two, with the far end far.
4. **When does it stall?** If that is stages 45-60 or the weeks after stage 60, move it. Never add a wall where others already are.
5. **Sideways or upward?** Prefer new options (heroes, cards, modes, looks) over bigger numbers.
6. **Does it reward using more than one hero or mode,** or does it push to one?
7. **What happens after the last step?** Overflow, a sink, a look? Never a silent end.
8. **Can a free player earn it by playing?** Money buys speed, never the ceiling. Ads are extras only.
9. **How many of Luna's pictures does it need?** Can it reuse art we have?
10. **Can we measure it before it ships,** and will it be finished? Or is it one more half-done thing?
11. **Does it add text to the fight screen?** If so, no.

---

## 9. Questions for Rudy

1. **Freeze new systems for one cycle** (Luna's proposal), and spend it on making what exists matter? Yes or no.
2. **Heat on cleared planets first, or Campaign 100 first?** (Claude and Luna both lean Heat first, then 100.)
3. **Which rotation hook?** A weekly hero spotlight, turning the Wingmate on, or cheaper levels for a second hero up to your best one?
4. **What is the finish line for a maxed player?** Cosmetic marks and titles (a Legend step), an endless number that keeps paying small rewards, or both?
5. **Should looks be earnable by play** (a Season colourway each month, trophies, mode medals)? It means a steady small job for Luna every month.
6. **Roster at launch:** 12 heroes, adding one every few weeks once we see where players stop, or 20 heroes at launch (about 400 more pictures)?

---

## Appendix: every track in detail, and where it lives

### Heroes

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Hero roster (12, shard unlocks) | Long grind | 40/50/75/100/160 shards by rarity; Sparks free at stage 10; Ember about week 22 (model) | Built | heroes.gd, beacons.gd, monthly.gd |
| Recruit Beacons | Session / weekly | About 19 a week to week 7, about 8 after stage 60 (model); luck counter every 100 opens; 50 / 450 crystals | Built | beacons.gd, runs.gd, bossrush.gd, events.gd |
| Hero levels 1-100 and milestones | Session, then long grind | 5,054,990 coins to Lv.100; Hero Cores from Lv.45 | Built (Lv.95 milestone dead) | heroes.gd, materials.gd |
| Star ladder gold 1-5, red 1-5 | Long grind | 1,410 shards, 1,342,000 coins, 21 Hero Cores | Built | gates.gd, heroes.gd |
| Hero part line | Daily / weekly | Patches oversupplied, Servo Joints short at stage 60 | Built | materials.gd, runs.gd, forge.gd |
| Ability upgrades | One-time | 10 / 25 / 45 shards | Built | heroes.gd |
| Hero chips | One-time, slots on stars | 13 chips, 96,400 coins; slots at stars 1/3/5/red 1/red 3 | Built | hero_chips.gd |
| Hero quests | Session, one-time per hero | 106 shards, 7,100 coins, 20 crystals each | Built (Veteran look missing) | hero_quests.gd, skins.gd |
| Hero contracts | Session, long tail | 193 shards per hero | Built | contracts.gd |
| Weapon mastery | Long grind | 300 to 120,000 kills; 95,500 coins | Built | mastery.gd |
| Star Chart | Long grind | 40 stars, about 910,000 coins; cards at 10/20/30/40 | Built | talents.gd, star_chart.gd |
| Wingmate | Every fight | Half passive + an ability firing by itself | Built, switched off | heroes.gd |

### Weapons

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Weapon level 1-30 | Session, then long grind | 430,650 coins to Lv.30; cap 10/15/20/25/30 by hero star | Built | gear_data.gd, arsenal.gd, weapon_steps.gd |
| Shapes II and III | One-time | Weapon Lv.10 / Lv.20 | Built | weapon_steps.gd, chips.gd |
| Hero capstone | One-time | Weapon Lv.30 | Built | weapon_steps.gd |
| Specialty weapon | One-time | Hero star 5 | Built | arsenal.gd, battle.gd |
| Weapon chips (14) | One-time | 115,200 coins; tiers at stages 8/20/35/50 | Built, no slot window | chips.gd |
| Weapon part line | Session / daily | 27 Barrels, 25 Lenses, 5 Coils to Lv.30 | Built, unmeasured | materials.gd, bounties.gd |
| The Forge | Daily | 10 Barrels, 10 Rotors, 5 Patches a day | Built | forge.gd, materials.gd, parts.gd |
| Alloy, Cells, Void Cores | Every fight | Alloy and Cells pile up | Built | materials.gd, patrol.gd |
| Old gear sets | None | Paid out as coins | Dead | gear_data.gd |
| Scrap exchange, building Lv.11-15, drone parts | None | None | Planned | SCRAP-ECONOMY-PLAN.md |

### Base, drone, Research

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Base pods 2-4 | One-time | Stages 5 / 10 / 18 | Built | base.gd |
| 9 buildings | One-time | 24,800 coins; stages 5-25 | Built | base.gd |
| Building levels 1-10, perks, evolutions | Long grind | 66,150 coins per building to Lv.10 | Built | base.gd |
| Base themes and pulse powers | One-time, then a choice | 5 themes; Starfall has no dressed core | Built | base.gd, backdrop.gd |
| Core Pulse | One-time | Stage 7; 70 s wait | Built | base.gd, battle.gd |
| Drone bodies and pods | One-time | Pilot Lv.8-20; 3 bought bodies | Built | drone_data.gd |
| Drone levels | Session | 26,600 coins to Lv.20 | Built | drone_data.gd |
| Drone stars | Long grind | 505,500 coins per body to red 5 | Built | gates.gd, drone_data.gd |
| Support drone | One-time | Needs the Hangar | Built | drone_data.gd |
| Research Tree and keystones | Daily timers | About 24.5 days of lab time; about 386,500 coins | Built, unmeasured | research.gd, research_tree.gd, research_page.gd |
| Levels inside Research nodes | None | None | Planned | RESEARCH-TREE-PLAN.md |
| Loadouts | One-time | 3 slots | Built | loadouts.gd |

### Cards

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Card unlocks by hero level | One-time per hero | 21 cards, hero Lv.1-25 | Built | cards.gd |
| Evolution unlocks by hero level | One-time per hero | 9 evolutions, hero Lv.5-30 | Built | cards.gd |
| Card levels in a fight | Session | 5 levels; resets each stage | Built | cards.gd, battle.gd |
| Evolving in a fight | Session | About 1.4 a fight (measured) | Built | battle.gd, cards.gd |
| Hero cards and signatures | Session | 12 each; signatures all the same power | Built | cards.gd, battle.gd |
| Base cards and bonds | Session | 9 each; at most 4 a fight | Built | cards.gd |
| Star Chart cards | Long grind | At 10/20/30/40 stars | Built | talents.gd, cards.gd |
| Card book | One-time | Shows what is open | Built | hero_cards.gd |
| New card families, the Dark card, Sealed Draft | None | None | Ideas | BRAINSTORM-2026-12-04.md |

### Modes

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Campaign 1-60 | Session | Stage 60 about day 44-68 for the light player | Built | battle.gd, stage_data.gd, campaign.gd, stage_map.gd |
| Star chests and story notes | One-time | 18 chests, 270 crystals; 18 notes | Built | campaign.gd |
| Elite Campaign | Long grind | Double health, 8 Fuel | Built | stage_data.gd, stage_map.gd |
| Stage Bounties | One-time | 55, about 630 crystals | Built | bounties.gd |
| Expedition ladder | Daily | 12 named, then endless | Built | runs.gd, run_map.gd, route_cards.gd, exp_land.gd |
| Horde | Session | Waves 24-32 whatever the kit | Built | horde.gd |
| Boss Rush | Session | Rounds 19-29 whatever the kit | Built | bossrush.gd |
| Rank Trials | Long grind | 10 ranks, +6% each | Built | promotion.gd |
| Element Trials | One-time per step | 6 ladders of 5 | Built | promotion.gd |
| Today's Mission | Daily | Won 84 of 84; step 3 never earned | Built | promotion.gd |
| Weekly Event and token store | Weekly | 400 points; 6 themes repeat | Built | events.gd |
| Patrol | Several a day | Flat pay from stage 20 to 60 | Built | patrol.gd |
| Mode unlocks and Next card | One-time | Stages 3-57 | Built | unlocks.gd, goals.gd |
| Campaign 61-100 | None | None | Planned | CAMPAIGN-100-PLAN.md |
| Heat, mode medals, Elite Mutations | None | None | Ideas | BRAINSTORM-2026-12-04.md |

### Economy

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Coins | Session | Income falls to about 0.21 by stage 60 | Built | stage_data.gd, progress.gd |
| Crystals | Daily | About 34 a day, 53 with the event | Built | progress.gd, codex.gd, season.gd |
| Fuel | Refills over time | 60 tank, 1 every 6 minutes | Built | energy.gd |
| Supply Pods and Keycards | Daily / weekly | Epic find every 50 Uncommon opens, Legendary every 30 Epic | Built | store.gd, chest_reveal.gd, rewards.gd |
| Daily quests, repeat quests, career, trophies | Daily / one-time | Career ends at stage 30; trophies 600 crystals | Built | progress.gd |
| Collection book | One-time | 500 crystals | Built | codex.gd |
| Season Pass | Monthly | 30 tiers; premium 800 crystals | Built | season.gd, season_page.gd |
| Daily gift and 30-day track | Daily / monthly | Day 30: 50 shards of a chosen hero | Built | progress.gd, monthly.gd |
| Daily Spin, Today's Deals, free packs | Daily / weekly / monthly | None | Built | spin.gd, deals.gd, store.gd |
| Stage offers, crystal packs | Real money | Switched off | Off | stage_offers.gd, store.gd, build_info.gd |
| Welcome-back gift | On return | 300 coins + 2 crystals a day away | Built | welcome.gd |
| Pilot level | Session | Lv.60 about day 19; last door Lv.55 | Built, dead late | turrets.gd, gates.gd |
| Rewarded ads | Per fight | Switched off | Off | ads.gd |

### Identity and looks

| Track | Clock | Key numbers | State | Lives in |
|---|---|---|---|---|
| Themed skins | One-time buys | 13 skins at 300 crystals | Built, thin | skins.gd, gear.gd, store.gd |
| Colourways | One-time buys | 2 (Rook) at 120 crystals | Built, thin | skins.gd |
| Five-star look | One-time per hero | At star 5 | Built | skins.gd, pilot_rig.gd |
| Poses and the win pose | Every win | 37 pose pictures | Built | pilot_rig.gd, battle.gd |
| Profile picture and card | Passive | No name, title or frame | Built | hub.gd |
| Free look sources | None | None | Planned, unused hook | skins.gd |
| Store badges | None | 30 badges | Written, not wired | achievements.gd |
| Name, titles, frames, Wardrobe level | None | None | Planned | REVIEW-customisation.md |
| Ranked play, guilds | Weekly | None | After launch | ROADMAP-SOCIAL.md |
| Home background fight | Always on | Rewards nothing | Built | afk_wallpaper.gd |
