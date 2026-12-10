# Audit: gameplay depth and progression (au_depth, 10 Dec 2026, build dev486)

An audit only: no game code was changed. Read from the code and data, and measured with the game's own test
player (tools/balance_sim.gd) where a claim needs a number. Pictures are in captures_review/au_depth/ (not in git).

What was NOT re-reported because it is already decided or being built: the first minutes and the first building as
a choice, the guided "do it once" walks, the Thornwing gas, the Recruit banner, the welcome-back box, lost taps
(PLAY-NOTES-2026-12-10.md, SETTLED-2026-12-10.md); and the balance items already in IMPLEMENTATION-QUEUE.md 4.02 to
4.12 (first boss a coin flip, the stage 45-60 wall, Sparks and Nyx at 60, late Expeditions). Where this audit
touches one of those, it says so and only adds what is new.

## In short (for Rudy)

1. **The game has plenty of systems. What it lacks is a way for the player to see which ones are working.** Three
   things decide whether a fight is won, and the game hides or under-sells all three:
   - **Evolutions.** A player who takes no evolution loses stage 10 and stage 50 every time and wins stage 30 three
     times in eight (with them: 4 in 17, 10 in 16, 8 in 8). Nothing in the menus lets you steer which one you get.
   - **Which four buildings stand on the base.** At stage 50 the usual four win 10 fights in 16. Of the five named
     sets at the same levels, only Lifeline holds (6 of 7). War Machine wins 1 in 10, Fortress 2 in 8, Prospector 0
     in 7, Starfall 0 in 8. The game presents all five as equals.
   - **Building levels.** At stage 50, buildings at level 1 lose 8 of 8; at level 7 (what a regular player has)
     10 of 16 are won; at level 10 it is 8 of 8 and the hull is never scratched.
2. **The upgrades the game tells you to buy are the ones you can feel least.** The Home goal line and the loss card
   say "Level up Rook". At stage 50, five more hero levels (about 52,600 coins) or three more weapon levels (about
   35,800 coins) made no difference I could measure in eight fights. The loss card never names a building, the
   weapon, a chip or the drone, whatever lost the fight.
3. **The drone is a whole upgrade line worth about 1% of your damage** (0.6% to 1.7% at stages 10, 30 and 50; 3.2%
   with a drone eight levels and four stars ahead of the player). Six bodies, five weapons, three wingmen, 20
   levels, stars, a building and a research line all feed that 1%.
4. **Sets as fielded give nothing you can measure** (the usual four are 3 of the Lifeline set: switching every set
   bonus off changed nothing: 10 of 16 both ways).
5. **What is already fine:** the Heroes page, the Level Up / Ascend sheet, the Weapon page and the Base page all
   show "now -> after" clearly and are at the standard. The building sheet lists every rule of a building in five
   clean rows. The trouble is not on the upgrade screens. It is that nothing AFTER a fight tells you what your
   upgrades did, and nothing BEFORE a fight tells you what this stage will test.

So the ten changes below are mostly about showing and steering, not new systems. Five of them (3, 5, 6, 8, 9) change
rules or the economy, and one more (4) has an optional rule part; those need Rudy's yes and are marked.

## How it was measured

- `SIM_KIT=auto SIM_HERO=rook SIM_PILOT=human`: Rook, flown by the test player who dodges like a person (a quarter
  second reaction, one dodge in three missed), with the kit a regular player of today's economy owns when he first
  meets the stage (tools/kits_today.json: stage 10 hero 10 / weapon 4 / buildings 2-2; stage 30 hero 24 (3 stars) /
  weapon 11 / 5-5-5-5; stage 50 hero 34 (4 stars) / weapon 16 / 7-7-7-7; drone 2 / 4 / 6).
- One thing changed at a time. Eight fights a cell (some cells 14 to 17, where an earlier run was kept).
  About 350 fights in all.
- **How much to trust it:** with eight fights, a gap of two wins is noise. Read the big gaps (0 of 8 against 8 of
  8) as real and the small ones (6 against 4) as "no difference shown". Stages 10, 30 and 50 are boss stages; stage
  30 is easy for this kit (8 of 8), so only large losses show there, and stage 10 is hard for a first-sitting
  player (4 of 17, known: queue 4.03), so only large gains show there.
- Rook, plus one check with Sparks at stage 50 on the same kit (8 of 8: she clears crowds better; her boss kill is
  slower, 269 s against 147 s). No other hero was played.

### The table (wins; "base" / "hero" = what lost the fights that were lost)

| What was changed | Stage 10 | Stage 30 | Stage 50 |
|---|---|---|---|
| Nothing (the regular player's kit) | 4 of 17 (base) | 8 of 8 | 10 of 16 (base) |
| No buildings at all | 0 of 16 | 2 of 8 (base) | 0 of 8 (base) |
| The same four buildings at level 1 | - | 7 of 8 | 0 of 8 (base) |
| The same four buildings at level 10 | - | 11 of 11 | 8 of 8, hull never under 100% |
| No evolution taken (ordinary cards only) | 0 of 8 | 3 of 8 (base) | 0 of 7 (base) |
| Set bonuses switched off | 2 of 15 | 7 of 8 | 10 of 16 |
| No drone levels, research, Star Chart or mastery | 2 of 14 | 7 of 8 | 2 of 8 (base) |
| Element bonus on (x1.2) | 6 of 14 | 8 of 8 | 6 of 8 |
| Weapon +3 levels (7 / 14 / 19) | 3 of 8 | 8 of 8 | 4 of 8 |
| Hero +5 levels (29 / 39) | at his cap | 7 of 8 | 6 of 8 |
| Drone at level 14 with 7 stars (player has 6 with 3) | - | - | 8 of 8 (drone 3.2% of damage) |
| War Machine set (Armory, Radar, Reactor, Hangar) | - | 7 of 8 | 1 of 10 (base 8, hero 1) |
| Fortress set (Shield, Plating, Repair Bay, Reactor) | - | 6 of 8 (hero 2) | 2 of 8 (hero 5, base 1) |
| Lifeline set (Med Bay, Repair Bay, Shield, Hangar) | - | - | 6 of 7 |
| Prospector set (Refinery, Radar, Armory, Plating) | - | - | 0 of 7 (base 6, hero 1) |
| Starfall set (Reactor, Radar, Refinery, Hangar) | - | - | 0 of 8 (base 7, hero 1) |
| All defence, no Armory (Shield, Repair Bay, Med Bay, Plating) | - | - | 6 of 8 |
| Sparks instead of Rook, same kit | - | - | 8 of 8, hull never under 100% |

Who did the damage (average of every baseline fight): hero 94 to 97%, drone 0.9 to 1.4%, the base 0%. An evolution,
once taken, does 10 to 29% of all damage in the fight on its own.

## Every source of power: cost, what it adds, can you see it, is it a choice

"Cost now" is the price of the next step for the regular player at stage 50 unless said. A stage-50 win pays about
950 to 1,250 coins and a full Fuel bar is 12 fights, so one full bar buys roughly one step of anything.

| Source | Cost now | What it really adds (measured where said) | Can the player SEE it mattered? | A choice, or a number? |
|---|---|---|---|---|
| **Hero level** (heroes.gd) | 8,940 coins + parts | +3% attack, +1% fire rate, +2% health, +0.8% defence a level; a perk every 5 levels. +5 levels at stage 50: no difference shown. | Before: yes ("ATK +6% -> +9%"). After a fight: no. | Number. It also opens cards (below), which the page does not sell. |
| **Stars / Ascend** (gates.gd) | 80,000 coins + 100 shards + essences + 1 Hero Core (to 5 stars) | +8% power, level cap +10, weapon cap +5; perks: passive x1.5 (2 stars), a free re-roll (3), starts with his own card (4), Specialty weapon (5). About one perk a planet. | Yes: the Ascend sheet is the best "you get" screen in the game (level_rich.png). | Number, but the perks change the fight. Good as it is. |
| **Weapon level** (gear_data.gd, weapon_steps.gd) | 10,110 coins + parts | +6% attack a level; the weapon changes SHAPE at level 10 and 20; a small perk at 5, 15, 25. +3 levels at stage 50: no difference shown. | Yes on the page (track, Preview). But the regular player reaches level 10 near stage 26 and level 20 after stage 60: ONE shape change in the whole campaign. | Number. See finding 8. |
| **Weapon chip (the round socket)** (chips.gd) | 800 to 45,000 coins once | One "every Nth shot" trick out of 14. | On the weapon page, yes. | **A real choice**, but the socket opens at weapon level 10 (about stage 26, day 4-5). |
| **Hero chips** (hero_chips.gd) | 800 to 45,000 coins once | 13 small perks; slots at 1, 3, 5 stars and red 1, red 3. | Emblems with prices; what a chip does only after a tap (hchips_rich.png). It sits inside the "Loadout" sheet. | **A real choice**, but ONE slot (the free Keen Eye) until 3 stars (about stage 26). |
| **Mastery** (mastery.gd) | 8,000 coins after 12,000 kills (step 3) | Attack +8%, crit +5%, fire rate +8% by step 3; step 5 changes the weapon's trick. | Weakly. | Number (kills decide when). |
| **Power cards** (cards.gd) | Free: picked in the fight | Everything. Without evolutions the kit cannot win stage 10 or 50. | In the fight, yes (the partner badge, the bond pips). On the end card: the evolution's damage bar. | **The biggest choice in the game, and all of it is made in the fight.** The Card Book only lists cards (cards_rich.png). |
| **Buildings** (base.gd) | 11,160 coins + 70 Alloy + 4 Cells (level 7 -> 8) | Survival. Level 1 against level 7 at stage 50: 0 of 8 against 10 of 16. | Before: yes ("Shield +41% -> +53%", base_rich.png). After a fight: **nothing**. The end card's damage list shows "base 0%". | **A real choice** (which four, which one on pod 1). But see findings 1 and 4. |
| **Sets** (base.gd THEMES) | Free: comes with the buildings | 2 or 3 of a set: nothing measurable. A full set of four swaps the Core Pulse for a named power. | The pod colours and the Pulse name change. | A choice, but two of the five are traps late (finding 4). |
| **Drone** (drone_data.gd) | 140 x level coins + parts; stars 4,000 to 25,000 | About 1% of damage. | **No.** The page says "ATTACK 0.7 / FIRE RATE 0.54 s" (drone_rich.png): a number in a unit nothing else uses. | Six bodies, five weapons, three wingmen: a lot of choice over 1%. Finding 3. |
| **Research** (research.gd, research_tree.gd) | 500 to 20,000 coins a node, Alloy and Cells, real waiting time | +2 to 5% lines. The regular player has 7 nodes of about 50 at stage 50. The keystones (the only choices) sit at the top, weeks away. | The "All bonuses" sheet adds it up. | Number during the campaign; a choice only after it. Fine as a long game; nothing to fix now. |
| **Star Chart** (talents.gd) | 300 x k x (1 + k/10) coins for star k (about 9,000 at star 13) | +1.5% damage or +1% fire rate or +2% health a star; a card at 10, 20, 30, 40 stars. | "All bonuses". | A mild choice (which of four constellations first). |
| **Research + Chart + mastery + drone levels together** | - | Taking them all away at stage 50: 2 of 8 instead of 10 of 16. So together they matter. | Not as a whole. | - |
| **Elements** (heroes.gd) | Free | x1.2 on one planet in six. Stage 10: 6 of 14 instead of 4 of 17. Nothing shown at 30 and 50. | The "Strong here" chip on Home. | Not a real choice in the Campaign: a second hero is 10 to 25 levels behind, so swapping to him loses more than x1.2 gives. This follows Rudy's rule (a bonus only) and is fine. It matters in Element Trials. |
| **Ability upgrades** (heroes.gd ABILITY_UPS) | 10, 25, 45 of his shards | The third changes what the ability does. | Yes. | **A real choice:** shards for the ability now, or for the next star. Good. |
| **Contracts, hero quests** (contracts.gd) | Free: play with the hero | Pay his shards. | Quests > Career. | Not power itself; a reason to fly a hero. Fine. |
| **Ranks** (promotion.gd, from stage 25) | A hard fight | +6% attack and +6% base per rank, for good. | Printed under the insignia. | Number, earned by skill. Good. |
| **Forge / parts** (forge.gd, parts.gd) | - | Not power: a top-up for part lines. Alloy and Cells still pile up (known: queue 4.12). | - | Finding 9. |

## Where is a decision BEFORE a fight that changes how the fight plays?

Today, in order of how much it changes the fight:

1. **The four buildings** (strong; measured above). Also decides which base cards can turn up in the fight (one per
   building) and, on pod 1, what the Core Pulse adds.
2. **The hero** (strong in principle: weapon class, ability, signature evolution). Rarely used, because the second
   hero is far behind and one weapon per hero means nothing to swap on the favourite.
3. **The weapon's round chip and the hero chips** (small but clear). Arrive around stage 26.
4. **The drone's parts** (about 1% of damage; the support weapons and wingmen do a little more for the base).
5. **Element** (a small bonus you get or do not get; not really chosen).
6. **Loadouts** (three saved kits from stage 13): a container, useful once 1 to 4 are worth switching.

**Missing:** any say over the cards. The single biggest thing in a fight (which evolution you reach) cannot be
prepared. Levelling the hero opens more cards (27 of 37 at hero level 24), which makes any ONE recipe a little
harder to complete, and the player cannot trim, favour or aim.

## Which modes ask for a different way of playing?

| Mode | Different, or Campaign again? |
|---|---|
| Expedition | **Different.** A run: you choose a path, cards and damage carry over, three lives. The only mode with decisions between fights inside it. |
| Today's Mission | **Different on most days:** 14 hand-written scenarios ("Lone Wolf" = no base, "Card Shark" = cards at double speed). Fought on your own best stage. Its page does not yet say what the day asks of you (already settled: row 7). |
| Bounties | **A small twist** on a stage you already beat (no ability, no Pulse, three pods, a time limit). Good, cheap variety. |
| Element Trials | **Half different:** boss stages, but flown by a hero of that element, so they make you use the roster. |
| Boss Rush | **Half different:** only bosses, so single-target heroes and boss chips shine. The page does not say so. |
| Horde | **Half different:** endless crowds, so crowd heroes shine. The page does not say so. |
| Weekly Event | Campaign again under two modifiers; **different** only on the two "Anomaly" weeks, where everyone flies the same lent hero and base. |
| Ranks | Campaign again, harder (a boss stage with modifiers). The reward (permanent +6%) is what makes it matter. |
| Elite, Heat | Campaign again, harder. |

So three modes play differently on their own, three would if their pages told you what they reward, and four are
the Campaign with the dial turned up. That is a fair spread for launch. The cheap win is finding 7.

## The ten changes, ranked by how much a player would feel them

Each: what is weak as a player sees it, why it is below the standard, the smallest fix, where, effort (S / M / L),
art needed, and whether it changes rules or the economy.

### 1. After a fight, show what the BASE did (not only who did damage)
- **Weak:** the win and loss cards list damage by source. The base never does damage, so it shows as nothing, yet
  it is what decides late fights (level 1 buildings: 0 of 8 at stage 50; level 10: 8 of 8). A player who just put
  11,000 coins into the Repair Bay is shown no sign it worked. Not captured (the end card needs a played fight);
  read from battle.gd `_dmg_rows` and the end card block near line 7878.
- **Why below the standard:** the Heroes and Base pages promise "+41% -> +53%" before you pay; the fight never
  pays that promise back. "Worth upgrading" needs the receipt.
- **Smallest fix:** under the DAMAGE rows, one row of the four pod pictures, each with ONE number from this fight:
  Shield Generator "soaked 1,240", Repair Bay "mended 610", Med Bay "healed 180", Armory "+2,300 damage",
  Hangar "drone +40%", Radar "9 runners warned". On a loss, the pod that did least is dimmed. End card and pause
  menu only; nothing new on the fight screen.
- **Where:** battle.gd: count per building where it acts (`_bld_apply`, the shield / repair / heal code), a new
  `_base_rows()` beside `_dmg_rows()`, shown in the end card and the pause sheet.
- **Effort:** M. **Art:** none (the building pictures exist). **Rules / economy:** no.

### 2. The loss card and the Home goal line name what actually lost the fight
- **Weak:** after a loss the card says "Level up Rook, then try again" (or "Build on the free slot", or Ascend).
  It never names a building level, the weapon, the Med Bay or a chip (battle.gd `_loss_fix`, goals.gd `next`).
  Home's goal chip says "Level up Rook" at stage 5 and at stage 30 alike (home_early.png, home_rich.png). Measured:
  nearly every loss at stages 10, 30 and 50 is the BASE falling, and hero levels are the weakest lever for that.
  The known stage-20 wall was a missing Med Bay; the card would not have said so.
- **Smallest fix:** choose the advice from the cause the fight already knows: hull reached zero -> the cheapest
  affordable level among Shield Generator / Repair Bay / Hull Plating (or "build one" if none stands); the hero
  fell -> Med Bay, then a hero level; the boss was still nearly full -> weapon level. One line, one gold button
  that opens that exact pod or page, as today.
- **Where:** battle.gd `_loss_fix` / `_loss_tip`; goals.gd `next` (the "last_lost" branch; save the cause with it).
- **Effort:** S to M. **Art:** none. **Rules / economy:** no.

### 3. The drone is worth about 1% of the fight (NEEDS RUDY'S YES: balance)
- **Weak:** drone_rich.png: a beautiful page that says "ATTACK 0.7". In every baseline fight the drone did 0.6 to
  1.7% of the damage; with a level-14, 7-star drone 3.2%. The Hangar building (+10% a level), the "Drone Brains"
  research line and the Drone Barrage card all multiply that 1%. A player who invests here is buying almost nothing
  and cannot tell.
- **Smallest fix, two parts:** (a) no rule change: replace "ATTACK 0.7" on the drone page with a number the player
  can compare ("about 1 hero shot in 20", or its share of damage in your last fight), and let finding 1's row show
  the drone's share honestly; (b) balance: raise the drone's shot so a drone kept level with the kit does about 8 to
  10% of the damage (DroneData.SHOT_BASE / level_mult; the simulator already has SIM_DRONE_* dials), then re-run
  the combat baseline. At about 10% the drone BODY's own element (each body has one, and bodies are cheap to swap)
  becomes the real "which planet am I on" decision that hero elements cannot be.
- **Where:** drone_data.gd (numbers), drone_tab.gd (the stat tiles), tools/dev/combat_baseline.sh to re-measure.
- **Effort:** S for the dial, M with the re-measure. **Art:** none. **Rules / economy:** YES (fights get a little
  easier for anyone with a levelled drone; the stage dials may need a nudge back).

### 4. Two of the five base sets are traps late on; the Base page should show what a loadout does NOT cover
- **Weak:** sets_rich.png / base_sheet_rich.png: the Sets tab sells five named sets as equal cards. At stage 50
  with the same building levels: the usual four 10 of 16, Lifeline 6 of 7, an all-defence four 6 of 8; War Machine
  1 of 10 (the base falls), Fortress 2 of 8 (the hero dies: no Med Bay), Prospector 0 of 7, Starfall 0 of 8. At
  stage 30 War Machine and Fortress still work (7 and 6 of 8). So four of the five sets the game invites you to
  complete lose late on, and the first time a player finishes the exciting attack set the game quietly starts
  beating him, with no hint why. A choice that matters is good; a named, promoted choice that is a trap is not.
- **Smallest fix (no rule change):** three small pips on the Loadout sub-tab, above the selected building card:
  **Base / Hero / Attack**, lit by what the four fielded buildings cover (Shield, Repair, Plating = Base; Med Bay =
  Hero; Armory, Hangar, Reactor, Radar = Attack). An unlit pip is the warning; no words needed beyond the three
  labels. Stage chips on Home already say "Boss / Armoured / Shooters"; this is the base's half of that sentence.
- **Bigger fix (NEEDS RUDY'S YES: rules):** let each full set patch its own hole a little, so all five are
  playable at 50: War Machine's missiles also mend the shield for a share of the damage they do; Fortress's
  Bastion Burst also heals the hero; Prospector's Gold Rush and Starfall's Nova Burst give the shield something
  back. Then re-measure the five sets at stages 30 and 50 (40 fights each). Prospector and Starfall may be meant
  as "farm an easy stage" sets; if so the Sets tab should say that in three words.
- **Where:** base_tab.gd (the pips), base.gd THEMES and battle.gd `_use_pulse` (the bigger fix).
- **Effort:** S for the pips, M for the set tuning. **Art:** none. **Rules / economy:** pips no; set tuning YES.

### 5. Let the player AIM for one evolution before the fight (NEEDS RUDY'S YES: rules)
- **Weak:** evolutions are the strongest thing in the game (no evolution: 0 of 8 at stage 10, 3 of 8 at 30, 0 of 7
  at 50) and which one arrives is the luck of the draw. In the stage-10 logs a fight that drew Railstorm took 53%
  of the boss's health; fights that drew Rook's own Crossfire killed her. The Card Book (cards_rich.png) is a
  catalogue: you can read recipes but do nothing with them, and its lower half is empty.
- **Smallest fix:** in the Card Book's Evolutions tab, one toggle per open evolution: "Aim for this" (one at a
  time, per hero). In the fight, the aimed recipe's MAIN card is one of the three in the first pick, and its two
  cards keep today's extra weight. Nothing else changes: you still have to take it to level 3 and find the
  partner. This is the pre-fight decision the game is missing, it uses only what exists, and it makes "hero level
  opened a new evolution" something you act on at once.
- **Where:** cards.gd `_weight` and the draw (one saved key per hero), hero_cards.gd (the toggle), battle.gd first
  pick. tools/balance_sim.gd already has SIM_EVO to measure it.
- **Effort:** M. **Art:** none. **Rules / economy:** YES (it lowers the swing of a fight; measure stages 10, 20
  and 50 before and after. It may also be the kindest fix for the stage-10 coin flip, queue 4.03).

### 6. Open the chip sockets earlier (NEEDS RUDY'S YES: unlock timing)
- **Weak:** chips are the cheapest, clearest "my build" lever (one of 14 weapon tricks; 13 hero perks), and for
  the first 25 stages the player has none to choose: the weapon's round socket opens at weapon level 10 (about
  stage 26, day 4 or 5) and the second hero chip slot at 3 stars (about stage 26). Until then the only chip is the
  free Keen Eye. Hero chips also live inside the sheet called "Loadout" (hchips_rich.png), shown as emblems and
  prices; you must tap each to learn what it does.
- **Smallest fix:** round socket at weapon level 5 (about stage 12), second hero chip slot at 2 stars (stage 12).
  The cheap Common chips (800 coins) then become the first "I chose this" purchase of planet 2. On the chip sheet,
  put the one-line effect under each emblem instead of only the price.
- **Where:** chips.gd `CHIP_SLOT_LEVEL`, hero_chips.gd `SLOT_STARS` ([1, 2, 4, 6, 8]), gear.gd chip sheets.
- **Effort:** S. **Art:** none. **Rules / economy:** YES (a small early power gain; check stages 12 to 20).

### 7. Each mode page says what kind of kit it rewards, and remembers the kit you used there
- **Weak:** Horde, Boss Rush and Element Trials play differently only if you bring a different hero or base, and
  nothing tells you. Mode pages have no "best with" line (mode_page.gd has none), so most players will fly the
  Campaign kit everywhere and feel the modes as "Campaign again".
- **Smallest fix:** one icon line on each mode page, in the page's existing "what it is" row: Horde "Crowds: wide
  shots, Repair Bay", Boss Rush "One big target: hard hitters", Trials "A hero of this element flies". And the
  mode remembers which of the three Loadouts was last used there and offers it on its page ("Kit: Boss kit").
- **Where:** mode_page.gd, loadouts.gd (a saved index per mode).
- **Effort:** S (the line) + M (remembered kit). **Art:** none. **Rules / economy:** no.

### 8. The weapon changes shape once in sixty stages (NEEDS RUDY'S YES: pacing)
- **Weak:** the best "my upgrade did something" moment in the game is the weapon changing how it fires (weapon
  page, weapon_rich.png: level 10 and level 20). The regular player's weapon is level 8 at stage 20, 11 at stage
  30 and 18 at stage 60. So he sees one shape change, near stage 26, and never the second during the Campaign.
  Between them is a long run of "+6%", each step under the noise of a fight (+3 levels at stage 50: no difference).
- **Smallest fix:** move the two shape changes to weapon level 6 and 14 (about stages 13 and 40 for the regular
  player), keeping the capstone at 30. The small perks take the freed levels. Queue 4.04 already wants a "level 15
  crowd-control milestone" for the late wall: this is the same idea, placed where players are.
- **Where:** gear_data.gd `FORM_LEVELS`, weapon_steps.gd `LEVELS` / STEPS order, chips.gd `OWN_LEVEL`.
- **Effort:** M (every hero's track shifts; the weapon page reads the tables). **Art:** none.
  **Rules / economy:** YES (power arrives earlier; re-run the baseline).

### 9. Alloy and Cells: give the pile a job that feeds the base (NEEDS RUDY'S YES: economy; known as queue 4.12)
- **Weak:** the base page shows "Needs 2,800 / 20" at stage 30 and "10.1k / 70, 640 / 4" at stage 50
  (base_rich.png, base_rich_late.png): the player holds a hundred times the Alloy a level asks for, and the level
  is blocked by coins alone. Parts read as noise, not as a resource.
- **Smallest fix:** on a building's LEVEL UP button, a second way to pay: half the coin price in Alloy and Cells at
  a fixed, shown rate. The base then becomes the thing you grow from what fights drop, which is also the upgrade
  that matters most late (finding 1). No new page, no new currency.
- **Where:** base.gd `level_up` / `why_not_level`, base_tab.gd (the button's second line), parts.gd.
- **Effort:** S to M. **Art:** none. **Rules / economy:** YES (it speeds the base; price it inside the 4.02 pass).

### 10. The stage's threat chips should point at an answer you own
- **Weak:** Home's stage card and the Enemies sheet say "Boss / Armoured / Shooters" (home_rich.png,
  intel_rich.png) and stop there. Half the Enemies sheet is empty. The chips name the test but not the answer, so
  they cannot start a decision.
- **Smallest fix:** in the Enemies sheet, under each chip, one line built from what the player owns: "Swarm ->
  Split Shot, Frag chip, Sparks", "Shooters -> Shield Generator, Inkwell", "Boss -> Boss Breaker chip, Armory on
  pod 1", with the owned ones lit and one unowned one greyed as a hint. A fixed table of about six rows; no fight
  rule changes.
- **Where:** hub.gd (the intel sheet, `_dbg_intel` shows it), a small table beside StageData's threat tags.
- **Effort:** M. **Art:** none. **Rules / economy:** no.

## Smaller findings (11 to 14)

14. **No page adds up where your power comes from.** "All bonuses" (research_bonus.png, chart_all.png) adds the
    Lab and the Star Chart only. Hero level, stars, weapon, buildings, mastery, ranks, chips and the drone are each
    on their own page in their own unit ("+132%", "Shield +41%", "ATTACK 0.7"). POWER was taken off the Heroes page
    on 7 Dec (one number a page) and only ever counted hero and weapon. Smallest fix: let the one "All bonuses"
    sheet grow two more columns (Hero + weapon, Base) so a player can see, for attack, health and base, what each
    system contributes. research_page.gd `_dbg_bonuses` sheet / star_chart.gd. M. No art. No rule change.

11. **Hero level's hidden value is cards, and the page does not say so.** The Level Up button says "ATK +6% ->
    +9%". What a level near 5, 10, 14, 15, 20 or 25 really buys is a new card or evolution (cards.gd UNLOCK,
    EVO_UNLOCK). Put the next unlock on the milestone line the page already has ("Lv.25: Shrapnel card").
    gear.gd hero card. S. No art. No rule change.
12. **Set bonuses at 2 and 3 of a set are too small to notice** (all set bonuses off: 10 of 16, the same as on).
    Either fold the 2 and 3 steps into something visible (a pod glow and one clear number on the Sets tab), or
    accept that only the full four matters and say so on the tab. base_tab.gd. S. No rule change unless the numbers
    are raised.
13. **Research and the Star Chart are fine as slow, quiet lines** and need no work in this milestone. Their only
    real choices (the six keystones) are weeks away for a regular player; that is acceptable for a long game.
    Nothing to do.

## What is already fine (do not spend time here)

- The Level Up / Ascend sheet (level_rich.png): "YOU GET" with before and after, the star perk in its own box,
  "YOU NEED" underneath. This is the model for every other upgrade.
- The Weapon page (weapon_rich.png): the track, Preview, "UPGRADE · ATK +72%".
- The Base Loadout page and the building sheet (base_rich.png, base_sheet_rich.png): pods with levels, "Shield
  +41% -> +53%", the next milestone, the Core Pulse line, and all five rules of a building in five rows.
- Ability upgrades (shards for the ability or for the next star): a real, readable choice.
- The in-fight card pick: the partner badge and bond pips already teach recipes without words.
- Elements as a bonus only: it does what Rudy asked (a favourite hero is viable everywhere).

## The simplest way to TEACH the dynamics

One idea carries all of it: **the game explains itself on the end card, in the player's own numbers** (findings 1
and 2), and the settled "do it once" walks cover the first-time actions. No new tutorial pages.

**By stage 5 the player should know three things:**
1. Fly under the bugs; holding fires. (Taught today.)
2. Gems give cards, and the same card again makes it stronger. (Taught by the pick itself.)
3. If the base's hull empties, you lose; buildings keep it standing. (The settled stage 1 / stage 2 walk teaches
   it. Finding 1's row then repeats it after every fight: "Shield Generator soaked 240".)

**By stage 10:**
4. A main card at level 3 plus its partner makes an evolution, and that is your biggest weapon. (The settled
   "first evolution" walk; finding 5 gives it a home in the menus.)
5. Coins go three ways: hero, weapon, base. When you lose, the card tells you which one. (Finding 2.)
6. The Core Pulse and the ability are for the moment the base is in trouble. (Taught today.)

**By stage 20:**
7. Four pods are a loadout: cover Base, Hero and Attack. (Finding 4's three pips.)
8. A hero is a little stronger on his own planet; you never have to swap. (The "Strong here" chip; enough.)
9. Chips are your own twist on a hero and his weapon. (Finding 6 brings them forward to stage 12.)
10. The stage card tells you what is coming, and the Enemies sheet what answers you own. (Finding 10.)

## Bigger ideas (not for this milestone unless Rudy wants them)

1. **A "bench" for cards:** let a hero sit out up to three cards he has opened, so a deck can be trimmed toward a
   plan. The natural next step after "Aim for" (finding 5). A rule change.
2. **A readiness line on the stage card:** three pips (Hero / Weapon / Base) against what the stage expects,
   read from the same kit file the simulator uses. Home was frozen after its review, so this waits for Rudy.
3. **Drone body by planet:** once the drone is worth about 10% (finding 3), show its element beside the hero's
   "Strong here" chip, so "which drone today" becomes the quick planet decision.
4. **Mode-only rules that force a different kit:** for example Horde bans the Core Pulse every fifth wave, or Boss
   Rush lets you swap the hero between bosses. Makes the half-different modes fully different. New rules.
5. **A second building line late on:** levels 11 to 15 for buildings behind red-star heroes, since buildings are
   what late difficulty actually tests. Economy.

## Not checked

- The end card itself was not captured (it needs a fight played to its end); its contents were read from the code.
- Only Rook was simulated (and Sparks once). The set results may differ for a tank or a crowd hero: Sparks on the
  usual four won 8 of 8 at stage 50, so a crowd hero may carry an attack set that Rook cannot.
- The drone was only measured as the Scout with the Twin Blaster (what the kit file holds). Other bodies and the
  support weapons were not played; the 1% figure is for the starting drone kept level with the player.
- Eight fights a cell: small gaps are noise (see "How much to trust it").
- "Aim for", earlier chips and earlier weapon shapes were not simulated: they are proposals with a way to measure.
- Nothing was played by hand or seen on a phone.
- The two made-up saves (mid30.json, late50.json) copy the regular player's kit at stages 30 and 50; their Alloy
  and Cell counts are a guess on the low side (REVIEW-economy.md measured 47,000 Alloy on day 30).

## Pictures (captures_review/au_depth/, 480 wide)

Reference for the standard: home_early.png, home_rich.png (a stage-30 save), hero_early.png, hero_rich.png,
level_rich.png. Audit pictures ("_rich" = the stage-30 save, "_late" = the stage-50 save): base_rich.png,
base_rich_late.png, base_sheet_rich.png, base_sets_rich.png (the Buildings sub-tab), sets_rich.png,
sets_rich_late.png, drone_rich.png, drone_rich_late.png, weapon_rich.png, weapon_early.png,
cards_rich.png, cards_early.png, evos_rich.png (the recipes tab of the Card Book), intel_rich.png, chips_rich.png,
hchips_rich.png, loadout_rich.png, forge_rich.png, research_bonus.png, chart_all.png. (base_early.png and
drone_early.png show the Hero page: on the stage-5 save the Base and Drone tabs are not open yet.) The saves used
are in captures_review/au_depth/saves/ (mid30.json, late50.json) plus tools/dev/save_pn_home_early.json.
