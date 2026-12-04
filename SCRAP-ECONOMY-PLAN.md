# Scrap economy plan (for Rudy to decide)

Date: 3 December 2026. This is a plan only. Nothing in the game has changed yet.

> **Note (3 Dec, later): partly superseded by HERO-PROGRESSION-PLAN.md.** Where the two differ, that plan wins:
>
> | This plan | Now (HERO-PROGRESSION-PLAN.md) |
> |---|---|
> | Fold each three-step line into one scrap | **Dropped.** The part lines are kept, three tiers each. |
> | Coins first, scrap from the later levels | **Changed:** parts start from about level 5 on every line. |
> | Hero Scrap | **Replaced** by a new hero line: Suit Patch, Servo Joint, Hero Core. |
> | Scrap exchange in the Forge | Kept in a new shape: Alloy makes tier-1 parts, with daily limits. |
>
> Rudy approved this plan's other picks (every mode a "home" part, more variety in how things are earned;
> building levels 11-15, drone parts and guild donations stay ideas for later).

## The short version

- The game already has half of what you asked for. It just has the wrong names and too many small items.
  - Weapons already use their own line (Scrap Barrel, Focus Lens, Prime Coil).
  - Drones already use their own line (Rotor, Gyro, Flight Core).
  - Heroes use shards and element essence.
  - Buildings use only the shared Alloy, Cells and Cores.
- My plan: **four scraps, one per thing you upgrade**: Weapon Scrap, Drone Scrap, Base Scrap and Hero Scrap.
  - The three-step lines become one scrap each.
  - Alloy becomes Base Scrap.
  - Hero Scrap is the only new item.
  - Cells and Cores stay as the shared rare parts.
- The item count drops from 17 to 14, even with Hero Scrap added. You get more variety in how you earn things, and less clutter in your bag.
- Coins pay for the early levels. Scrap joins in at the later levels.
- Every mode gets a "home" scrap, so each mode has a reason to play it.
- New uses: building levels 11 to 15, drone parts, a scrap exchange in the Forge, and guild donations later.

---

## 1. What exists today

### The items

| Item | Shown as | Used for today |
|---|---|---|
| Alloy | "Alloy Scrap" | Weapon, drone and building levels; Research Lab levels 2-5; Forge recipes |
| Cell | "Plasma Cell" | The same, but fewer; also crafting essence |
| Core | "Void Core" | High weapon, drone and building levels; Prime Coil; Flight Core; essence |
| Scrap Barrel, Focus Lens, Prime Coil | weapon line | Weapon levels from Lv.15, 20 and 25. Prime Coil also pays for hero stars. |
| Rotor, Gyro, Flight Core | drone line | Drone levels from Lv.5, 10 and 15; drone stars |
| 6 essences | one per element | Hero, drone and old turret stars; weapon levels from Lv.25 |
| Hero shards | per hero | Hero stars |
| Uncommon / Epic Keycard | keycards | Supply Pods |

### What each track costs today

| Track | Max level | Coin price per level | Parts and materials |
|---|---|---|---|
| Hero level | 100 | 60 + 30 x level + a cube | **Coins only, all the way to 100** |
| Weapon level | 30 | 120 x level + 2 x level cubed | Alloy from Lv.4, Cells from Lv.6, Cores from Lv.8; Barrels from Lv.15, Lenses from Lv.20, a Coil and an essence from Lv.25 |
| Drone level | 20 | 140 x level | The same Alloy, Cells and Cores; Rotors from Lv.5, Gyros from Lv.10, a Flight Core from Lv.15 |
| Building level | 10 | about 150-26,000 (cubic) | Alloy, Cells and Cores, all small |
| Research Lab | 5 per project | 500 to 20,000 | Lab level 2: 150 Alloy + 15 Cells. Lab level 5: 2,800 Alloy + 400 Cells. All 40 levels: 38,800 Alloy. |

### Where Alloy and Cells come from

- **Every fight:** bug drops and the salvage pickup. Each stage clear pays 2 Alloy, plus 1 for every 10 stages.
- **Refinery perk:** +2 Alloy for each stage cleared.
- **Patrol:** an Alloy trickle, Cells from stage 11, Cores from stage 21.
- **Pods, rewards and shop:** Uncommon, Epic and Legendary pods, the Daily and Weekly Pack, the spin wheel, season tiers, rank trials, quests, and Today's Deals ("30 Alloy" for 750 coins, "8 Plasma Cells" for 600 coins).

### Where they go

Levels, the Research Lab, and the Forge (barrels and rotors cost 10 Alloy each; Hero Shards cost 300 Alloy + 30 Cells + 6,000 coins).

### The problem

Coins are what hold every player back, never Alloy. At an hour a day, a player holds about 54,000 Alloy and 11,700 Cells at week 7 (REVIEW-materials.md). Heavy players hold 180,000. Anything that turns the pile into coins or power speeds up the game. So any new use has to sit where the player already spends coins, or come in very small amounts.

---

## 2. The four scraps

| Scrap | Pays for | Coins alone are enough up to | Made from today's | Luna icon idea |
|---|---|---|---|---|
| **Weapon Scrap** | Weapon levels; the exchange | Weapon Lv.9 | Scrap Barrel, Focus Lens, Prime Coil | A bent gun barrel with bolts and a spring. Warm orange-gold metal. |
| **Drone Scrap** | Drone levels, drone stars, drone parts | Drone Lv.4 | Rotor, Gyro, Flight Core | A broken rotor blade with a wire. Teal light on dark metal. |
| **Base Scrap** | Building levels, levels 11-15, the Research Lab, Forge Hero Shards | Building Lv.4, Lab Lv.1 | Alloy (one for one) | A riveted hull plate with a shield-blue edge light |
| **Hero Scrap** (new) | Hero levels from Lv.31 | Hero Lv.30 (the end of Rare) | nothing (new) | A cracked visor or armour piece from a hero's suit. Silver with a gold rim. |

**What stays:**
- Cells and Cores stay as the shared rare parts, in the same amounts as today.
- Essences stay. With your renames: "Laser Essence", "Ice Essence" and so on.
- Shards and Keycards stay.
- Hero stars stay as they are: coins, shards, essence and Coils. The Coil part becomes Weapon Scrap.

**Two kinds of scrap amount.**
- Base Scrap is the common, bulk scrap. Like Alloy today, it comes in hundreds.
- The other three are rarer and come in tens.
- One Weapon or Drone Scrap is worth one of today's Scrap Barrels or Rotors.

### How old saves convert (done once, on load)

| Old item | New item |
|---|---|
| 1 Alloy | 1 Base Scrap. The saved name stays "alloy", so the Lab and its prices are unchanged. |
| 1 Scrap Barrel, 1 Focus Lens, 1 Prime Coil | 1, 3 and 12 Weapon Scrap (a Lens was 3 Barrels; a Coil was 3 Lenses plus a Core) |
| 1 Rotor, 1 Gyro, 1 Flight Core | 1, 3 and 12 Drone Scrap |
| (none) | Hero Scrap: a welcome gift of 30, so a hero above Lv.30 does not hit a wall at once |

The game is not out yet, so only your save and the test saves convert. That is why the rates can be simple.

---

## 3. Where each scrap is earned (every mode has a reason)

| Where | Base | Weapon | Drone | Hero | Notes |
|---|---|---|---|---|---|
| Campaign, any fight | as today's Alloy | 1 per win from stage 10 | 25% chance of 1 from stage 16 | 1 per win from stage 21 | Base is the campaign's home scrap |
| Campaign boss stage (every 5th) | +50 | +2 | +1 | +2 | On top of the keycard and essence |
| Elite | x2 | **x2, plus 3 + stage/10** | x2 | x2 | **Weapon Scrap's home** |
| Horde | 50 per 10 waves | - | **3 per 10 waves** | - | **Drone Scrap's home** (today: 1 Rotor per 10 waves) |
| Boss Rush | - | 2 per boss | - | **2 per boss** | Weapons and heroes |
| Bounties | - | 2 + level (today Barrels, Lenses, Coils) | - | - | Weapon |
| Expedition | - | - | - | **1 per platform, 3 per Champion, 15 for the whole expedition** | **Hero Scrap's home** (the hero's journey). Today it pays Barrels, Lenses or Coils. |
| Patrol (idle) | trickle | small trickle | small trickle | - | As today, renamed |
| Today's Mission | - | one kind a day, by weekday | (same) | (same) | Mon Weapon, Tue Drone, Wed Base, Thu Hero... |
| Element trials | - | - | - | - | Essence, unchanged |
| Weekly Event shop | bundles | bundles | bundles | bundles | For event tokens |
| Pods | Uncommon | Uncommon / Epic | Uncommon | Epic | They take the place of today's Alloy, Barrel and Rotor rolls |
| Daily quests, season tiers, spin, rank trials | - | - | - | - | Today's Alloy rewards become a scrap of that day's kind |
| Refinery perk | +2 a stage | - | - | - | Renamed only |

---

## 4. What scrap pays for (first numbers, to be tuned with the economy test)

Cells, Cores and essence stay as today in every price. Only the scrap column is new.

### Weapon levels (max 30)

| Levels | Coins (as today) | Weapon Scrap per level |
|---|---|---|
| 1-9 | 120 - 2,500 | none (coins only) |
| 10-14 | 3,200 - 7,200 | 3 |
| 15-19 | 8,600 - 16,000 | 6 |
| 20-24 | 18,400 - 30,500 | 12 |
| 25-29 | 34,300 - 52,300 | 24 (+ essence as today) |
| **All levels** | | **about 225** |

### Drone levels (max 20) and drone stars

| Levels | Coins | Drone Scrap per level |
|---|---|---|
| 1-4 | 140 - 560 | none |
| 5-9 | 700 - 1,260 | 2 |
| 10-14 | 1,400 - 1,960 | 5 |
| 15-19 | 2,100 - 2,660 | 12 |
| **All levels** | | **about 95** |
| Drone stars 2 to 10 | as today | 2 / 4 / 6 / 10 / 15 / 20 / 25 / 30 / 40 (in place of Rotors, Gyros and Flight Cores) |

### Building levels (max 10 today, 15 with levels 11-15)

| Levels | Coins | Base Scrap per level |
|---|---|---|
| 1-4 | as today | none |
| 5-6 | as today | 20 / 40 |
| 7-8 | as today | 70 / 110 |
| 9-10 | as today | 160 / 230 |
| **To Lv.10** | 66,150 | **630 per building** |
| **11-15 (new)** | 35,000 / 45,000 / 60,000 / 80,000 / 100,000 | 600 / 800 / 1,100 / 1,500 / 2,000, plus 2 / 3 / 4 / 5 / 6 Cores |

- Levels 11 to 15 open at pilot level 45 **and** after stage 40. Play opens the ceiling; money only speeds you there.
- Each of these levels adds a little more than Lv.10 did. That helps the base-first player, who loses today (KNOWN OPEN 1).
- The Research Lab is unchanged: Lab level 2 costs 150 Base Scrap, Lab level 5 costs 2,800, all 40 levels 38,800.

### Hero levels (max 100)

| Levels (star) | Hero Scrap per level |
|---|---|
| 1-30 (Common to Rare) | none (coins only) |
| 31-40 (Epic) | 3 |
| 41-50 (Legendary) | 6 |
| 51-60 (Mythic I) | 10 |
| 61-80 (Mythic II-III) | 15 |
| 81-100 (Mythic IV-V) | 25 |
| **To Lv.50 / all levels** | **90 / about 990** |

### Drone parts (new)

There are three part slots on the drone. Each part has 5 levels. The slots open at drone Lv.10.

| Part | Gives | Drone Scrap, levels 1-5 | Coins, levels 1-5 |
|---|---|---|---|
| Engine | Drone fire rate +4% per level | 10 / 20 / 40 / 70 / 110 | 2k / 5k / 12k / 25k / 45k |
| Gun Mount | Drone damage +5% per level | same | same |
| Battery | Core Pulse wait -1% per level | same | same |

Levels 4 and 5 also take 1 and 2 Cores. All three parts at full: 750 Drone Scrap.

### The scrap exchange (a new Forge tab)

| Trade | Rate | Daily limit |
|---|---|---|
| Base Scrap to Weapon or Drone Scrap | 10 Base + 200 coins = 1 (the old Barrel and Rotor recipe) | 10 a day |
| Base Scrap to Hero Scrap | 15 Base + 300 coins = 1 | 5 a day |
| Weapon Scrap to Drone Scrap, either way | 3 = 1 | 10 a day |
| Any scrap back to Base Scrap | 1 = 5 | none |
| Base Scrap + Cells to coins | 250 Base + 25 Cells = 250 coins | 4 a day (at most about one fight's coins) |
| Forge Hero Shards | 300 Base + 30 Cells + 6,000 coins = 5 shards (as today) | none |

Every trade loses value, and nothing trades in a circle, so it cannot be farmed. Keycards can never be made from scrap.

### Guild donations (later, after launch: ROADMAP-SOCIAL.md)

Players donate scrap to the guild for guild XP and guild shop points. That gives the post-campaign pile a use. Nothing will be built now.

---

## 5. Pacing and your rules

- **The 7-9 week player.** Scrap must not slow the 20-minute player before stage 60. His scrap should arrive at about the same time as his coins, the way the Lab was sized. I will check this with `tools/dev/economy_check.gd` (light, bare, regular and heavy players, 49 days) before and after. The goal is stage 60 on the same day as now (day 51 for the light player).
- **Where scrap is meant to bite.** Past the campaign: hero Lv.51+, levels 11-15, drone parts. That is where players choose a mode for its scrap.
- **Stage 60 and your Rook 6-of-6 note.** Levels 11-15 and drone parts add power. They will be built TOGETHER with the stage-60 re-tune, and measured in `balance_sim.gd`. The target is about 1-2 wins in 6 with a realistic kit, also for a player beyond that kit. That is why they come late in the order below.
- **Money buys speed, not the ceiling.** Crystals can buy a small scrap crate once a day in Today's Deals, and can stand in for missing scrap at a price. Levels 11-15, hero Mythic levels and the drone-part slots stay behind pilot-level and star doors that only play opens.
- **No free healing.** Scrap never heals. A Repair Bay or Med Bay at Lv.11-15 heals more, but the player chose that building, which your 1 December rule allows.
- **Rewarded ads only.** Optional: once a day, an ad doubles one fight's scrap. It gives extra and never blocks.
- **Epic Pods are earned.** Scrap cannot be traded into keycards. The only keycard recipe stays 5 Uncommon = 1 Epic.

---

## 6. What it costs to build, in order

| Step | What | Main files | Size |
|---|---|---|---|
| 1 | **Names and merge only (no balance change).** Four scraps, the lines folded, old saves converted, the essence renames ("Laser Essence" and the rest) done at the same time | materials.gd, parts.gd, gates.gd (drone NEED), sources.gd, rewards.gd, forge.gd (recipes), store.gd, deals.gd, bounties.gd, runs.gd, patrol.gd, horde.gd/battle.gd drops, season.gd, spin.gd, promotion.gd, progress.gd, the save loader, smoke.gd | Medium, one session |
| 2 | **Hero Scrap:** hero levels from Lv.31, the earn spots, Expedition as its home | heroes.gd, gear.gd (level button), battle.gd (fight-end levelling and drops), runs.gd, bossrush.gd, sources.gd, economy_check | Medium |
| 3 | **Each mode's home scrap** and Today's Mission by weekday; the "where to get it" lists | materials.gd drops, horde, bossrush, bounties, promotion.gd (daily), events.gd shop, sources.gd | Small to medium |
| 4 | **Scrap exchange tab** in the Forge | forge.gd, materials.gd | Small |
| 5 | **Building levels 11-15**, together with the stage-60 re-tune | base.gd, base_tab.gd, battle.gd (base numbers), balance_sim | Medium, plus balance runs |
| 6 | **Drone parts** | drone_data.gd, drone_tab.gd, battle.gd (drone stats) | Medium |
| 7 | Daily scrap crate in Deals, optional ad double | deals.gd, ads.gd | Small |
| Later | Guild donations | after launch | - |

Every step: smoke, then economy_check, then a commit.

**Luna briefs.** Each picture is on a plain black background. Files go to art_src first, then through a cutter.

1. **Hero Scrap icon** (`mat_hero_scrap`). This is the only one the game needs now.
2. A matching set of 4 scrap icons (`mat_weapon_scrap`, `mat_drone_scrap`, `mat_base_scrap`, plus Hero), so the four look like one family. Until then, her Scrap Barrel, Rotor and Alloy icons stand in.
3. Three drone part icons: Engine, Gun Mount, Battery.
4. A badge for building levels 11-15 (an "overdrive" level ring).
5. Optional: a picture of the exchange machine for the Forge tab.

---

## 7. Your decisions (my pick first)

1. **Fold the three-step lines into one scrap each?** (Barrel/Lens/Coil become Weapon Scrap, Rotor/Gyro/Flight Core become Drone Scrap.)
   *My pick: yes.* There are fewer items, the bag is clearer, and the crafting steps between them go.
2. **Alloy becomes Base Scrap, one for one, and Cells and Cores stay as the shared rare parts?**
   *My pick: yes.* The Lab keeps its prices, and old saves need no tricky maths.
3. **Plain names (Weapon / Drone / Base / Hero Scrap) or themed names (for example Gunmetal, Rotor Scrap, Hull Plate, Suit Plate)?**
   *My pick: plain.* A player knows at once what each one is for. Luna's icons give them character.
4. **Hero Scrap on hero LEVELS from Lv.31 only, with hero stars left as they are (shards and essence)?**
   *My pick: yes.* Heroes already have two star items, and a third there would be too much.
5. **When should building levels 11-15 open?**
   *My pick: pilot level 45 and stage 40, built together with the stage-60 re-tune,* so the extra base power is counted when we make stage 60 a 1-2 in 6 fight.
6. **Another new collectible on top of the four scraps?**
   *My pick: not now.* Hero Scrap is already new. A guild item (a "Guild Seal" for donations and the guild shop) fits better when guilds are built.

## Not checked

- None of the numbers above have been run yet. They are first guesses, sized against REVIEW-materials.md and REVIEW-economy.md. Step 1 changes no numbers. Steps 2-6 each get an economy_check run before you see them.
- The Expedition, Horde and Boss Rush earn rates were not measured, because the test players do not play those modes.
