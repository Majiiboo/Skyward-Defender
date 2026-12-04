# Research Tree plan (for Rudy)

Date: 3 December 2026. This is a plan only. Nothing in the game has changed yet.
It turns the Research Lab into ONE big tree, as you asked. Revised the same day after a review
(section 12 says what changed).

---

## 1. The short version

- The Lab becomes **one tree**. No more Defence / Attack / Support tabs.
- It starts from one **root** and grows up in **three branches**: **Weapons & Hero**, **Base & Defence**,
  **Support & Economy**. Each branch has its own shape (a braid, a fan, a chain).
- It is a **maze**. Almost every node opens two more. From the middle up, almost every node needs
  **two** earlier nodes, and four step nodes need nodes from **two different branches**.
- **Today's 40 Lab levels become 40 step nodes**: the same stats, the same numbers, the same prices and times,
  level for level. So today's part of the tree costs exactly what the Lab costs now.
- **New on top**: 10 step nodes of new kinds (shots that pierce, stronger buildings, faster Core Pulse,
  faster drone, more Patrol loot) and **6 keystones** that change how you play.
- At the top of each branch you **pick one of two keystones** (you can swap later for a fee).
  Three more keystones sit between two branches, high up in both.
- Everything that works today stays: **one project at a time**, real timers (10 min, 2 h, 8 h, 16 h, 24 h since Rudy 2026-12-04: slower; was 1 min, 30 min, 4 h, 12 h, 24 h),
  **crystals rush**, costs in **coins + Alloy + Plasma Cells** (keystones also take **one Void Core**).
- **Old saves: exactly the same power.** Lab level 3 of a project becomes that stat's first three nodes. Nothing
  more, nothing less.
- **The Star Chart stays.** It is the pilot (instant, opens with pilot level, unlocks four power cards).
  The tree is the workshop. Some stats are in both today; the "All bonuses" sheet shows Lab + Chart = total.
- The page is a map you **drag and pinch**, root at the bottom, branches going up, **one gold START**.

---

## 2. Today's Lab and Star Chart

### The Research Lab today (research.gd, research_page.gd)

- Opens after stage 12. Eight projects, five levels each (40 levels).
- One project runs at a time. Level times: 10 min, 2 h, 8 h, 16 h, 24 h (Rudy 2026-12-04: slower; was 1 min, 30 min, 4 h, 12 h, 24 h).
- Level prices: 500, 1,500, 4,000, 9,000, 20,000 coins. Levels 2-5 also take Alloy and Cells.
- Rush: 1 crystal for every 1.5 minutes left (a 24 h level = 960 crystals).
- Deeper levels give more (weights 1, 1, 2, 3, 4), so Lv.5 gives 11 times the "per". Salvage Crews is flat (3% a level).

| Project | Lv.5 gives |
|---|---|
| Shield Cells | Base shield +33% |
| Hull Alloy | Base hull +33% |
| Ammunition | Hero damage +22% |
| Field Medicine | Hero health +33% |
| Optics | Crit rate +11 points |
| Drone Brains | Drone damage +55% |
| Power Grid | Ability charges 33% faster |
| Salvage Crews | Fight coins +15% |
| **All 40 levels** | **280,000 coins, 38,800 Alloy, 5,200 Cells, 16.7 days** (was 13.5 before Rudy 2026-12-04: slower) |

### The Star Chart today (talents.gd, star_chart.gd)

Four constellations of ten stars, bought at once (no timer), star k needs pilot level k, about 910,000 coins
for all 40. Every 10 stars unlock a power card.

| Constellation | All ten stars give |
|---|---|
| The Rifle | Damage +9%, crit rate +1.5 points, crit damage +8% |
| The Dome | Hero health +10%, base health +12% |
| The Watcher | Fire rate +7%, ability 8% faster |
| The Hive Mother | Gem XP +12%, coins +17%, pickup reach +10 px |

---

## 3. The tree

### Layout (on the phone: root at the bottom, three columns going up)

```
  [pick: A-a | A-b]    <K1>    [pick: B-a | B-b]    <K2>    [pick: C-a | C-b]
                \______________________<K3>______________________/   (K3 = a curved link over the top)

   A  Weapons & Hero         B  Base & Defence             C  Support & Economy
   a BRAID: two stats        a FAN: three stats, each      a CHAIN: drone, ability and
   twisting round each       node needs two neighbours     coins, each feeding the next
   other, pierce in the
   middle

        Q1 / Q2 (Core Pulse) between A and B      F1 / F2 (drone fire rate) between C and A
                                     (ROOT)
```

The tables below are the real tree. "Needs" = must be done first; two names = both.
"Tier" sets time and price (section 4). Letters: D damage, X crit, W pierce, H hero health, S shield,
U hull, G buildings, N drone, P ability, C coins, L Patrol, Q Core Pulse, F drone fire rate.

**Root**

| Id | Name | Gives | Tier | Needs |
|---|---|---|---|---|
| R | Lab Bench | Fight coins +3% (today's Salvage Lv.1) | 1 | - |

**Branch A: Weapons & Hero (a braid)**

| Id | Name | Gives | Tier | Needs |
|---|---|---|---|---|
| D1 | Hot Rounds | Hero damage +2% | 1 | R |
| X1 | Sharp Sights | Crit rate +1 | 1 | R |
| D2 | Steady Grip | Hero damage +2% | 2 | D1 |
| X2 | Laser Sights | Crit rate +1 | 2 | X1 |
| W1 | Rifled Barrel (new) | 5% of shots pass through one bug | 2 | D1 + X1 |
| D3 | Hollow Points | Hero damage +4% | 3 | D2 + W1 |
| X3 | Spotter Scope | Crit rate +2 | 3 | X2 + W1 |
| D4 | Tungsten Core | Hero damage +6% | 4 | D3 + X3 |
| X4 | Weak-Spot Scanner | Crit rate +3 | 4 | X3 + D3 |
| W2 | Rail Barrel (new) | Pierce chance +10% (15% in all) | 4 | W1 + D4 |
| D5 | Plasma Rounds | Hero damage +8% | 5 | D4 + X4 |
| X5 | Hunter's Eye | Crit rate +4 | 5 | X4 + D4 |

Damage 2+2+4+6+8 = **22%**, crit 1+1+2+3+4 = **11**: today's Ammunition and Optics, level for level.

**Branch B: Base & Defence (a fan)**

| Id | Name | Gives | Tier | Needs |
|---|---|---|---|---|
| H1 | Field Armour | Hero health +3% | 1 | R |
| S1 | Denser Cells | Base shield +3% | 1 | R |
| U1 | Hull Plates | Base hull +3% | 1 | R |
| H2 | Padded Suit | Hero health +3% | 2 | H1 + S1 |
| S2 | Shield Capacitors | Base shield +3% | 2 | S1 + U1 |
| U2 | Layered Hull | Base hull +3% | 2 | U1 + H1 |
| G1 | Tuned Workshops (new) | Every building's effect +5% | 2 | S1 + U1 |
| H3 | Ceramic Plates | Hero health +6% | 3 | H2 |
| S3 | Dome Emitters | Base shield +6% | 3 | S2 + G1 |
| U3 | Reinforced Frame | Base hull +6% | 3 | U2 + G1 |
| H4 | Hardened Suit | Hero health +9% | 4 | H3 + S3 |
| S4 | Dome Lattice | Base shield +9% | 4 | S3 + U3 |
| U4 | Bulkheads | Base hull +9% | 4 | U3 + H3 |
| G2 | Master Workshops (new) | Every building's effect +5% more | 4 | G1 + U4 |
| H5 | Bulkhead Suit | Hero health +12% | 5 | H4 + S4 |
| S5 | Twin Shell | Base shield +12% | 5 | S4 + U4 |
| U5 | Armoured Core | Base hull +12% | 5 | U4 + H4 |

Health, shield and hull each **33%**: today's Field Medicine, Shield Cells and Hull Alloy.

**Branch C: Support & Economy (a chain)**

| Id | Name | Gives | Tier | Needs |
|---|---|---|---|---|
| N1 | Drone Brains | Drone damage +5% | 1 | R |
| P1 | Power Grid | Ability charges 3% faster | 1 | R |
| N2 | Target Chips | Drone damage +5% | 2 | N1 |
| P2 | Suit Batteries | Ability charges 3% faster | 2 | P1 |
| C2 | Scrap Sorters | Fight coins +3% | 2 | N1 + P1 |
| L1 | Patrol Maps (new) | Patrol loot +10% | 2 | P2 + C2 |
| N3 | Drone Optics | Drone damage +10% | 3 | N2 |
| P3 | Grid Relays | Ability charges 6% faster | 3 | P2 |
| C3 | Wreck Hunters | Fight coins +3% | 3 | C2 |
| N4 | Hunter Drones | Drone damage +15% | 4 | N3 + P3 |
| P4 | Grid Overdrive | Ability charges 9% faster | 4 | P3 + C3 |
| C4 | Salvage Fleet | Fight coins +3% | 4 | C3 + N3 |
| L2 | Deep Patrols (new) | Patrol loot +10% more | 4 | L1 + C4 |
| N5 | Drone Uplink | Drone damage +20% | 5 | N4 + C4 |
| P5 | Grid Core | Ability charges 12% faster | 5 | P4 + N4 |
| C5 | Golden Salvage | Fight coins +3% | 5 | C4 + P4 |

Drone **55%**, ability **33%**, coins **15%** (with the root): today's Drone Brains, Power Grid, Salvage Crews.
The coin nodes keep today's tiers, so the last 6% of coins still costs a 16 h and a 24 h node.

**Step nodes between two branches (new kinds)**

| Id | Name | Gives | Tier | Needs |
|---|---|---|---|---|
| Q1 | Pulse Capacitor | The Core Pulse charges 10% faster | 2 | D2 (A) + H2 (B) |
| Q2 | Pulse Coils | The Core Pulse charges 10% faster more | 4 | Q1 + P4 (C) |
| F1 | Drone Feed | The drone fires 10% faster | 2 | X2 (A) + N2 (C) |
| F2 | Drone Autoloader | The drone fires 10% faster more | 4 | F1 + D4 (A) |

### Keystones

Each needs the **top** nodes named, so none comes early. Sizes are cut small and capped (section 8 measures them).

**Branch tops: pick one of two.** The other stays dark. Swapping later costs 20,000 coins (keystones only;
step nodes never refund).

| Id | Name | Does | Needs |
|---|---|---|---|
| A-a | Crit Arc | A crit also hits the nearest other bug for 25% of the hit. One jump a shot. It does not start Chain Spark (the card) chains | D5 + X5 |
| A-b | Hot Barrel | After 3 s of firing without a break, hero damage +8% until you stop | D5 + X5 |
| B-a | Spiked Dome | A bug that hits the shield takes a fixed jolt (30% of one hero shot). At most 4 jolts a second | H5 + S5 + U5 |
| B-b | Last Stand | Once a fight, when the hull drops under 25%, the shield refills by 20% (a chosen heal: fine by your healing rule) | H5 + S5 + U5 |
| C-a | Overclock | When your ability fires, the drone shoots twice as fast for 4 s (the ability itself is not faster) | N5 + P5 |
| C-b | Spotter Drone | The drone marks the biggest bug on screen; the hero's hits on it +10% | N5 + P5 |

**Between two branches** (each needs a top node in both)

| Id | Name | Does | Needs |
|---|---|---|---|
| K1 | Overwatch | Bugs close to the shield take +10% damage from the hero | X5 + H5 |
| K2 | Stasis Pulse | The Core Pulse slows the bugs it hits by 20% for 2 s (rules below) | S5 + P5 |
| K3 | Wingman Link | The drone shoots what the hero last hit and can crit, with the **Lab's** crit rate only (not chips, cards or the Chart) | N5 + D5 |

Stasis Pulse rules: the slow is taken with max() against frost and other slows, never added. A boss already
slowed by the pulse (2.5 s) gets the longer of the two, not both. With every base theme it slows what the
pulse hits; with Starfall's Nova Burst (clears the screen) it slows the bugs that are left. **To be honest: a
slow does make the bugs weaker.** It is the one keystone that does; it is in the list for you to keep or drop.

### Totals when everything is done

| | Today's Lab | Tree |
|---|---|---|
| The eight old stats | as in section 2 | **the same, node for node** |
| New step kinds | - | Pierce 15%, buildings +10%, Core Pulse 20% faster, drone fire rate 20% faster, Patrol loot +20% |
| Keystones | - | 3 picked + 3 between branches |
| Nodes | 40 levels | 50 step nodes + 6 keystones (9 drawn) |

Every new kind is new power on top of today and is measured before it ships. None of them is in the Star Chart.

---

## 4. Rules

| Rule | Plan |
|---|---|
| Projects at once | **One**, as today |
| Tiers (time, coins, parts) | 1: 10 min, 500. 2: 2 h, 1,500, 150 Alloy + 15 Cells. 3: 8 h, 4,000, 500 + 60. 4: 16 h, 9,000, 1,400 + 175. 5: 24 h, 20,000, 2,800 + 400 (today's prices) |
| Keystones | Tier 4 (16 h, 9,000 coins, 1,400 Alloy + 175 Cells) + **1 Void Core** each |
| Old part (40 nodes) | 280,000 coins, 38,800 Alloy, 5,200 Cells, about 16.7 days (today's times; 13.5 days before Rudy 2026-12-04: slower) |
| New part (10 nodes + 6 keystones) | 106,500 coins, 16,150 Alloy, 2,000 Cells, 6 Void Cores, about 7.8 days (was 5.6) |
| All | about 386,500 coins, 55,000 Alloy, 7,200 Cells, 6 Cores, about 24.5 days of lab time (was 19) |
| Rush | As today: 1 crystal for every 1.5 minutes left, at least 2, asks twice. All nodes about 23,500 crystals (was 18,300): money buys speed, never the ceiling |
| Opens | After stage 12, as today |
| Open means | Every node it needs is done |
| Choice | The order everywhere, and one real choice of two at each branch top |
| Refunds | **No** for step nodes (recommended): nothing is locked out, a wrong order only costs time. Keystone swap for a fee |
| Gold START | The next node on the path you were on, else the cheapest open one. A fresh tree has only the root open, so it suggests the root. No suggestion only on a real tie |

**Ability charge and your "no cooldown cards" rule.** The ability nodes (P1-P5) are a cut from levelling the Lab,
as today, not a card. The floor stays: the Lab, the Reactor and base themes together never cut more than half
(ABILITY_FLOOR, battle.gd `_apply_research`; the hero page shows the same in heroes.gd). Note: the Star Chart's
Watcher (8%) is cut before that point, so it sits outside the half floor, as today. The Core Pulse nodes (Q1, Q2)
and Overclock are not ability cuts. **I need your OK** (decision 2).

---

## 5. Star Chart: keep it, with its own job

**Recommendation: keep it.**

| | Research Tree | Star Chart |
|---|---|---|
| Job | **The workshop**: base, buildings, drone, Core Pulse, Patrol, weapon, keystones | **The pilot**: fire rate, crit damage, gem XP, pickup reach, four power cards |
| How it moves | Real timers, one at a time | At once, when you can pay |
| Held back by | Time, coins, base parts | Pilot level, coins, cores, essences, Prime Coils |
| Look | A dark lab blueprint | Luna's night skies |

Why not merge: the Chart has no timer and grows with pilot level (40 timed stars would add weeks); its four cards
hang on the star count; Luna's skies are done; old saves keep their stars.

**Honest rule.** Today both give **hero damage, crit rate, hero health, base health (the Dome +12%), ability speed
and coins**. These six stay shared and simply add up; the "All bonuses" sheet shows each as Lab + Chart = total.
From now on every NEW stat goes to one place only (the new kinds above are tree only). The other way, moving the
Dome's base health to a pilot stat, would mean converting stars people already own: decision 1b.

---

## 6. The screen

One page: **RESEARCH LAB**. Back and title on top. **The bottom bar is hidden on this page** (back returns),
so the map gets the screen.

**The map**
- Root at the bottom, three columns going up, branch keystones at the top of each column, K1 and K2 on the borders,
  K3 as a curved link over the top.
- Drag to move, pinch to zoom from **0.35x (the whole tree, an overview)** to 1.6x. In the overview a tap zooms in
  on that spot; from 0.75x up a tap selects a node (a 64 px node is then at least 48 px).
- No double-tap (it would slow every tap). No mini-map (the overview and the jump chips do its job).
- Inertia when you let go, a small stretch and spring back at the edge (MOTION-STANDARD.md, in 2D). Never jumps.
- Opens on the running node, else the suggested one, else the root.
- Three **jump chips**: Weapons, Base, Support. A tap glides there ("sub-tabs, not long scrolls" without cutting
  the tree in three).
- Links: dim grey while locked, branch colour once both ends are done, a slow light into the running node.
- Touch, in Godot terms: InputEventScreenTouch / ScreenDrag with finger indexes for drag and pinch,
  InputEventMagnifyGesture and the wheel on the PC. A tap selects only on release, with one finger and under 10 px
  of movement, so a pinch never selects. Check the project's "emulate mouse from touch" so a touch is not read twice.

**Node states**

| State | Look |
|---|---|
| Locked step node | Dark, small padlock, **the stat's icon** (no number) |
| Locked keystone | **Name and picture readable**, dimmed, padlock: you can plan a route to it |
| Open | Lit rim in the branch colour; breathes softly only if you can pay now |
| Running | A ring fills round it, time under it |
| Ready | Gold glow, breathes |
| Done | Full colour, its links glow |
| The keystone you did not pick | Dark, with "swap" on tap |

**The bench** (a SheetDrag drawer at the bottom)
- Collapsed: a thin strip with the selected node, its time and the gold button.
- Pulled up: picture, name, what it gives ("Base shield +6%"), price. It shows **only the parts this node takes**,
  red when you are short (no wallet row on top).
- **One gold button**: START or COLLECT. While busy: the running node and a dark RUSH (tap twice).
- A **timer chip** on the top bar while a node runs; tap it to glide there. A **Next** target glides to the suggestion.
- **All bonuses** (outline button): every total, Lab part and Chart part.

**Motion**: springs only. Starting: the picture flies into the bench ring. Collecting: the node pops, its links light
one after another, new open nodes fade in. Battery saver drops the breathing and the running light.

---

## 7. Old saves

Today's save: `"research": {"levels": {project: 0..5}, "active", "done_at", "hw", "last"}`.
New save: `"research_tree": {"done": [node ids], "active", "done_at", "hw", "last"}`.

The rule:
1. A project that is running finishes at once, free (it was paid for).
2. Lab level k of a project becomes **that stat's nodes 1..k** (e.g. Ammunition 3 = D1, D2, D3). Nothing else.
   It is the same thing, bought at the same price, so no stat goes up or down.
3. A converted node counts even if a node it would need (W1, say) is not done. That missing node simply stays
   open to buy. Nothing is given free.
4. The old "research" entry stays one version (and in the .bak), then goes.

A player with all 40 Lab levels has all 40 old nodes; the new kinds and keystones are his new goals.

The conversion test (new tool) runs every level of every project and a few thousand random mixes, and checks
that each stat is **exactly** what it was (not lower, not higher).

---

## 8. Pacing and what to re-measure

| Player | What changes for him |
|---|---|
| Light (about 20 min a day, 1-2 visits) | The old part has the same 8 tier-3 nodes as today (8 h each since Rudy 2026-12-04: slower; were 4 h), so the tree adds nothing to his calendar beyond that change. The new part is mostly 16 h nodes, which suit one visit a day |
| Regular (about 1 h a day) | Same as today for the old part (16.7 days since 2026-12-04); the new part adds about 7.8 days of lab time (was 5.6) |
| Heavy (crystals) | Reaches keystones first; crystals buy time only |

The old part prices each percent exactly as today, so income from coin nodes comes no earlier than today.
The new part adds Patrol loot (new income) and new power: KNOWN OPEN 1 (economy and difficulty matched) means it
must be measured, and you said to leave the pace until your test run.

To measure before it ships:
- **Smoke** (new `_check_research_tree`): for each old stat, node k = `Research.amount(id, k) - amount(id, k-1)`
  and the sum = `amount(id, 5)`; every node's needs exist; no loops; every node can be reached.
- **Conversion test** (section 7).
- **economy_check**, before and after, for the light, regular and heavy players: the same stages on the same days;
  nobody waits on the lab longer than today; **Void Core income per week** against the 6 keystone Cores plus their
  other uses (tier-3 parts, buildings Lv.8-9). If Cores already hold buildings back, the keystones take Cells instead.
- **balance_sim**: each keystone on and off, and each new kind, at stages 20, 35, 50, with **SIM_PILOT=human, auto
  and afk**. AUTO must never come out safer than by hand; Spiked Dome must not win AFK runs by itself; Crit Arc must
  not stack into the Chain Spark card / Thunder Lance unchecked; Wingman Link uses Lab crit only.
- The ability floor with Grid Core + Reactor + a theme.

---

## 9. Luna art list

On plain black, in the style of her building and part icons: dark detailed metal, coloured light as a hint, never toy-like.

| File | What | Size |
|---|---|---|
| icons/lab_*.png | **Already done**: the 8 project pictures, used by stat for the old nodes | - |
| tree/step_<kind>.png | Five new pictures: pierce, workshops, Core Pulse, drone feed, Patrol | 256 each |
| tree/node_frame_<a/b/c>.png | Round step-node frame per branch colour (gold-orange, cyan, green) | 256 |
| tree/node_frame_locked.png | The same frame, dark | 256 |
| tree/key_frame_branch.png | Bigger hexagon frame, heavier metal, a crown of light | 320 |
| tree/key_frame_cross.png | Frame split in two colours down the middle | 320 |
| tree/key_<id>.png | Nine keystone pictures (the six pick options and K1-K3) | 256 each |
| tree/root.png | A lab core on a bench, cyan glow | 320 |
| tree/bg_lab.png | Dark lab floor seen from above, faint circuit lines, three soft light pools going up | 1024 x 2048 |
| tree/link_glow.png | A short strip of light (white on black, tinted in the game) | 256 x 32 |

One test picture first (background + one frame), then the rest.

---

## 10. Build order

| Step | What | Files |
|---|---|---|
| 1 | Tree data and rules: nodes, needs, tiers, prices, rush, suggestion, keystone pick and swap. `Research.bonus()` still returns the same eight keys (plus the new kinds) | research.gd, new research_tree.gd |
| 2 | Old saves into nodes; the conversion test | research.gd `read`, new tools/dev/tree_convert_test.gd |
| 3 | Keep every caller working: events.gd (line 235 erases "research" for a fair event kit: it must also erase "research_tree"), heroes.gd (shown ability), welcome.gd (ready / idle), unlocks.gd, progress.gd red dot, goals.gd, base_tab.gd tile, research_badge.gd, hub.gd, gear.gd, tools/balance_sim.gd and tools/dev/economy_check.gd (they loop over Research.ORDER / level / cost), smoke.gd's lab checks | those files |
| 4 | The map control: drag, pinch, fling, edge spring, glide, overview zoom | new pan_zoom.gd (beside kinetic_scroll.gd, motion_spring.gd) |
| 5 | The page: nodes, links, states, bench drawer, START / COLLECT, timer chip, Next, jump chips, bar hidden. **Not done until pinch and fling are checked on a phone** | research_page.gd (rewritten) |
| 6 | New kinds and keystones in the fight, with their caps | battle.gd (next to `_apply_research`) |
| 7 | Measure: smoke, economy_check, balance_sim; BALANCE.md rows | tools |
| 8 | "All bonuses" sheet (Lab + Chart); Star Chart text names its job | research_page.gd, star_chart.gd |
| 9 | Luna's art (brief, then cut) | luna/ brief, tools/cut_tree.gd |
| 10 | Captures on phone sizes | captures_review/ |

Each step is committed on its own and passes smoke.

---

## 11. Decisions for Rudy (he approved all eight picks on 4 Dec)

1. **Star Chart: keep it as "the pilot"?** *My pick: keep it.*
   1b. The six stats both give today (damage, crit, hero health, base health, ability, coins): **leave them shared**
   and show Lab + Chart = total (my pick), or move the Dome's base health to a pilot stat and convert stars?
2. **Ability-charge nodes in the tree (33% in all, as today, half floor kept)?** *My pick: keep them.*
3. **Refunds?** *My pick: none for step nodes; a paid swap for the branch keystone pick.*
4. **Keystones: a real pick of one of two at each branch top?** *My pick: yes.* If you would rather have all of
   them, the choice in the tree is only the order, and I will say so on the page.
5. **Which keystones and new kinds?** Nine keystone ideas and five new kinds are listed. Stasis Pulse makes bugs
   weaker (a slow); Patrol loot is new income. *My pick: build all, measure, cut what fails.*
6. **Show the whole tree from day one?** *My pick: yes:* keystones with name and picture, locked step nodes with
   their stat icon, numbers only once open.
7. **Keystones cost 1 Void Core, or Cells instead if Cores turn out short?** *My pick: decide after economy_check.*
8. **Luna: one test picture first?** *My pick: yes.*

---

## 12. Changed after review

Taken:
- Hero damage added up to 19%, not 22%. Now each old stat's nodes are today's five levels, so every total is exact,
  and a smoke check compares each node against `Research.amount` so a typo cannot ship.
- Old-save conversion could not meet Ammunition Lv.5 and gave whole stats free through "bridge" nodes. Now level k
  becomes the stat's nodes 1..k and nothing else; the test checks "exactly equal". (The suggested paid-spend +
  legacy-bonus fix is not needed with this mapping.)
- Coins, crit and hero health had become cheap and early. The old part now keeps today's tier for every level, so
  each stat still needs its tier-4 and tier-5 nodes (16 h and 24 h since 2026-12-04; were 12 h and 24 h).
- Not a real maze. Now: almost every node opens two, almost every node from the middle up needs two, four step
  nodes cross branches, three different shapes, and a real keystone pick at each branch top.
- Only today's eight stats. Added five new kinds (pierce, buildings, Core Pulse, drone fire rate, Patrol loot),
  none of them in the Chart, all to be measured.
- The Chart split was not true (the Dome gives base health; six stats are shared). Now said plainly, decision 1b.
- "Chain Spark" was already a power card: renamed Crit Arc, kept apart from the card. Stasis Pulse now has rules
  per theme and against frost; the page no longer claims no keystone weakens bugs.
- Keystones were too big: cut down and capped (Spiked Dome 4 jolts a second, Wingman Lab crit only); tested with
  human, auto and AFK pilots.
- Crossing keystones were in the middle, not deep: now they need a top node of both branches.
- Missing callers (events.gd fairness, heroes.gd, welcome.gd, unlocks.gd, tools, smoke): in step 3.
- Too much on a 480-wide screen: bottom bar hidden, bench is a drawer, only the node's parts shown, overview zoom
  0.35x, mini-map dropped, one layout (root at the bottom).
- Double-tap dropped; the Godot touch inputs named; phone check before step 5 is done.
- A fresh tree now suggests the root.
- Locked keystones show name and picture, locked step nodes their stat icon.
- Void Cores: 1 per keystone, counted in economy_check first, Cells as the fallback.
- Light player: the old part keeps its 8 tier-3 nodes, as today (8 h each since 2026-12-04; were 4 h).

Not taken:
- "heroes.gd's shown ability power does not apply the floor": it does (heroes.gd line 130). The other half of that
  point was right and is now in section 4 (the Chart's Watcher sits outside the half floor).

## 13. Levels inside nodes (Rudy, 4 Dec 2026) — supersedes the per-tier waits

**Status: BUILT (4 Dec 2026).** research.gd (WAIT_S table, node_levels, level_gains / level_cost / level_parts /
level_time, save "lv" + "run_s"), research_page.gd (pips, "Level 2 of 3", each level's gain), research_badge.gd
("Hot Rounds Lv.2"), smoke `_check_research_levels`. What differs from the text below:
- **X1 and X2 (+1 crit each) have 2 levels, not 3:** three steps of at least +0.5% cannot add up to +1%. Every other
  tier 1-3 step node has 3. A shortened node takes its row's first waits (X1: 1, 3 min; X2: 10, 15 min).
- "Small node" = a node whose 20% level 1 would read under +0.5% (the +2% nodes: D1, D2, X3); they take 25/35/40.
- Counts: 131 levels in the tree (one keystone of each pick); lab time 38.9 days on one bench (was 24.5).
- A level already paid shows no price on the bench while it runs.

Rudy, after playing: jumping from a 1-minute node to a 30-minute one is a shock. Each node gets a few **levels**,
and the waits climb smoothly inside it and up the tree. Strong nodes stay a single unlock.

**How many levels**
- Tier 1, 2 and 3 step nodes: **3 levels**.
- Tier 4 and 5 step nodes: **2 levels**.
- The root (Lab Bench), every keystone: **1 level** (one-time unlock: "the really good ones").

**Waits per level** (starting values, tuned in the big balance pass)

| Where | Level 1 | Level 2 | Level 3 |
|---|---|---|---|
| Root | 1 min | | |
| Tier 1 | 1 min | 3 min | 5 min |
| Tier 2 | 10 min | 15 min | 30 min |
| Tier 3 | 45 min | 1 h 30 | 3 h |
| Tier 4 steps | 6 h | 10 h | |
| Branch keystones (A, B, C pairs) | 16 h | | |
| Tier 5 steps (the tops of the branches) | 24 h | 36 h | |
| Cross keystones K1-K3 (the strongest) | 48 h | | |

**Gains:** a node's whole gain stays what it is today, split over its levels and growing: 3 levels = 20% / 30% / 50%
of it, 2 levels = 40% / 60%. (A +6% node: +1.2%, then +1.8%, then +3%.) Prices split the same way, so the total
cost of the tree does not change. Each level shows its own small number; the node's tick turns green when ALL its
levels are done, and a node shows its level as pips (e.g. 2 of 3 filled).

**Opening:** the next node opens when the node below it is fully done (all levels), as today.

**Old saves:** a finished node counts as all levels done; a node in progress finishes as level 1 when its timer ends.

**Totals (one bench, everything done):** roughly 5-6 weeks of lab time (only one of each keystone pair can be held),
against about 3 weeks today. The early game is far gentler (tier 1 in about an hour, tier 2 in about 12 hours of
lab time), the end far longer. To be measured in the balance pass; a second bench is a possible later reward.

**Luna's review of section 13 (4 Dec), taken:**
- **Small numbers:** no level step may read as nothing (a +2% node split 20/30/50 gives +0.4%). Round each level's gain to
  at least a half percent (0.5 steps), and give small nodes a flatter split (25/35/40) so level 1 reads as a real number.
- ~~Auto-continue~~ **NOT built (Rudy, 4 Dec):** a player may want his coins for something else; each level is started by hand. Revisit later.
- **If players stall** at level 3s in the balance pass: open the next node at level 2 (the release valve).
- **Second bench: NO for now (Rudy, 4 Dec):** "patience is key", progression should be worth it when it finishes, not a rush. Keep it in mind for the balance pass.
