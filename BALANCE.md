# Skybound Defender: the balance sheet

Every number that shapes how hard, how fast and how rewarding the game is, in one place.
Values were read from the code at commit 5893271 (2026-12-02). Measured results come from
the REVIEW-*.md files and PHONE-NOTES.md, each with its date.

Contents:
1. How to use this sheet
2. The targets
3. The areas: Hero, Weapon, Power cards, Base, Drones & Research, Enemies, AUTO & feel,
   Economy, Store & pods, Modes
4. Known problems
5. Change log

---

## 1. How to use this sheet

- Each table row is one **dial**: a named number in one file.
- To change it: open the file, find the name (search for it), change the number.
- "Scales by" says what makes the dial grow (stage, level, star...) or "flat".
- Line numbers drift. Search by the name, not the line.
- After a change: run the smoke check (must print SMOKE OK), then re-measure.
- Write every change in the **Change log** at the bottom: old, new, why, result.

Tools to re-measure (always copy `tools/sim_override.cfg` to `override.cfg` first,
delete it after, so Rudy's real save is never touched):
- `tools/balance_sim.gd`: plays stages. SIM_STAGES, SIM_RUNS, SIM_PILOT=human|auto|afk,
  SIM_KIT=auto, SIM_HERO, SIM_WEAPON, SIM_WLV, SIM_MODE=horde|bossrush. Many dials can be
  overridden with SIM_* (named in the tables below). Read its header.
- `tools/dev/expedition_sim.gd`: plays whole Expeditions.
- `tools/dev/economy_check.gd`: the day-by-day income model (coins, crystals, pods, pace).
- `tools/dev/theme_check.gd`: base themes.
- `tools/dev/modes_check.gd`: plays every way into a fight (long, 10+ min, background).

A rule of thumb: 4 runs a stage is a hint, 16+ is a measurement.

---

## 2. The targets

What the game should feel like, as testable numbers where possible.

| # | Target | How to measure |
|---|---|---|
| T1 | Stage 60 in about 7 weeks (51 days) for a 20-minute-a-day player. Rudy: "leave the pace at 7 weeks until I run a test run." | economy_check.gd |
| T2 | Difficulty comes from MORE ENEMIES ON SCREEN, not harder hits. | crowd dials, not hit dials |
| T3 | AUTO is never safer than by hand, at any stage. | balance_sim AUTO vs human, shield low |
| T4 | An under-levelled player on AUTO must NOT win stage 20 (target 0 of 16). | balance_sim, kit 8 stages under |
| T5 | AUTO may win early and when well levelled. | balance_sim |
| T6 | A favourite hero is viable anywhere: elements are a small boost only (x1.2 / x0.9). Any levelled hero beats every planet. | balance_sim per hero, per planet |
| T7 | Money buys speed, never the ceiling. Pilot-level doors keep the ceiling. | review of store items |
| T8 | Ads are rewarded only: they give extra, never block. | ads.gd use sites |
| T9 | No free healing: hero and base do not regenerate by themselves. Healing from a building, drone, card or station the player chose is fine (Rudy, 2026-12-01). | WAVE_PATCH stays 0.0 |
| T10 | One enemy family a planet, with its own boss. | stage_data.gd FAMILY_* |
| T11 | Epic pods are earned, not bought. Legendary very rare. | crystal routes to key_e |
| T12 | Day one 60 crystals; a steady day about 34. | economy_check.gd |
| T13 | Epic hero by about stage 35; Legendary with hero Lv.45 by stage 60. | economy_check kit on arrival |
| T14 | Stage 50 needs about hero 40 / weapon 21; the economy must deliver it. | balance_sim + economy_check |
| T15 | Evolutions: main card at its top (now level 3 of 5) + partner taken once (Rudy, 2026-12-02). Enough evolutions that stages 10+ are winnable. | balance_sim, evolutions a fight |
| T16 | Fights last about 5-6 minutes (measured 2026-12-02). | balance_sim fight time |
| T17 | Cards are for the HERO; the base is a loadout set before the fight. | design rule |
| T18 | No new text on the fight screen. | design rule |
| T19 | Second hero free on the first boss win (stage 10). | Heroes.GIFT_STAGE |

---

## 3. The areas

### 3.1 Hero

Files: heroes.gd, gates.gd, talents.gd, mastery.gd, contracts.gd, hero_quests.gd, battle.gd.

**Elements**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| WEAK_MULT | heroes.gd | 1.20 (was 1.35) | Damage on a planet weak to his element (also abilities) | flat |
| RESIST_MULT | heroes.gd | 0.90 (was 0.75) | Damage on a planet that resists him | flat |
| FAMILIES | heroes.gd | weak/resist per planet | P1 solar/frost, P2 scavenger/void, P3 frost/solar, P4 void/scavenger, P5 nightmare/ion, P6 ion/nightmare | planet |

**Level**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| PER_LEVEL | heroes.gd | atk 0.03, rate 0.01, aim 0.015, recovery 0.02, magnet 2 px | Stat x (1 + per x (lv-1)) | linear, level |
| BASE_HP | heroes.gd | 100 | HP = 100 x tough x (1+0.02(lv-1)) x star power | level, star |
| HP_PER_LEVEL | heroes.gd | 0.02 | +2% HP a level | linear |
| DEF_PER / DEF_CAP | heroes.gd | 0.008 / 0.5 | DEF a level; cap reached at Lv.64 | linear |
| MILESTONE_EVERY | heroes.gd | 5 | A bonus every 5 levels (12 in a loop) | level |
| LEVEL_CUBE | heroes.gd | 0.2 | Coins next level: 60 + 30L + round(0.2L³/10)x10 | cubic |
| MAX_LEVEL | heroes.gd | 100 | Hard cap (real cap = 10 x star) | - |

Milestones: Lv.5 crit +3%, 10 HP +15%, 15 crit dmg +15%, 20 dmg +4%, 25 base dmg taken -4%,
30 fortress +6%, 35 twin every 6th shot, 40 crit +3%, 45 HP +15%, 50 pierce 1, 55 dmg +5%,
60 bursts of 2, then the list repeats.

Coins to reach a level (total): Lv.10 2,300 · Lv.20 14,080 · Lv.30 52,660 · Lv.40 147,440 ·
Lv.50 339,840 · Lv.60 683,250 · Lv.100 5,054,990.

**Stars (rarity steps)**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| GOLD_STEP | gates.gd | 0.08 | Power per gold star past the first | star |
| RED_STEP | gates.gd | 0.12 | Power per red star (Mythic); star 10 = x1.92 | star |
| CAP_STEP.hero | gates.gd | 10 | Level cap = 10 x star | star |
| DOOR | gates.gd | 0,5,12,20,28,35,40,45,50,55 | Pilot level needed for star 1..10 | star |
| NEED.hero.coins | gates.gd | 2k,10k,30k,80k,120k,170k,230k,300k,400k | Coins for stars 2-10 (1,342,000 total) | star |
| NEED.hero.shards | gates.gd | 5,15,40,100,150,200,250,300,350 (was ...300,400,500, 2026-12-02) | Shards for stars 2-10 (1,410 total; was 1,710) | star |
| NEED.hero.essence | gates.gd | 0,5,10,20,30,40,50,60,80 | Essences (295 total) | star |
| NEED.hero.coil | gates.gd | 0,0,0,1,2,3,4,5,6 | Prime Coils (21 total) | star |

Star perks: 2 = passive x1.5, 3 = +1 free refresh, 4 = starts with his card,
5 = evolved look + passive x2, 6 = Mythic aura, 10 = passive x3.
A grade-4 hero starts on star 4 (never pays for stars 2-4).

**Roster (grade, price, build: size / speed / tough)**

| Hero | Grade | Price | Build |
|---|---|---|---|
| rook | 1 | free | 1.0 / 1.0 / 1.0 |
| sparks | 1 | 2500c + 12 alloy, or 60 cr | 0.9 / 1.15 / 0.9 |
| orbit | 1 | 3000c + 14 alloy, or 70 cr | 0.95 / 1.0 / 0.85 |
| gizmo (Patch) | 1 | 4500c + 18 alloy, or 90 cr | 0.9 / 1.15 / 0.9 |
| frost | 2 | 8000c + 20 alloy + 6 cell, or 160 cr | 1.12 / 0.88 / 1.25 |
| tundra | 2 | 10000c + 24 alloy + 8 cell, or 190 cr | 1.25 / 0.8 / 1.45 |
| hollow | 3 | 18000c + parts, or 320 cr | 0.95 / 1.1 / 0.85 |
| inkwell | 3 | 20000c + parts, or 340 cr | 0.95 / 1.0 / 0.95 |
| nyx | 4 | 40000c + parts, or 650 cr | 0.9 / 1.2 / 0.9 |
| ember | 4 | 650 cr only (premium) | 1.15 / 0.85 / 1.3 |
| mirage | 4 | 42000c + parts, or 680 cr | 0.9 / 1.25 / 0.8 |
| blaze | 4 | 42000c + parts, or 680 cr | 1.15 / 0.95 / 1.2 |

Gift: GIFT_HERO "sparks", GIFT_STAGE 10, GIFT_LEVEL 1 (was 10).

**Passives** (base value, x passive_mult by star): rook gem XP 0.15 · sparks coins 0.20 ·
frost chill 0.15 · hollow pierce every 5th · nyx crit 0.05 · ember HP 0.20 · orbit far
sight 0.20 (0.30 on 2026-12-02, back to 0.20 on 12-03: it hit bosses too) · Patch coins 0.10 + magnet 45 px · tundra DEF 0.15 (cap 0.75) · inkwell side
shots 0.40 (was 0.25) · mirage dodge 0.12 (max 0.5) · blaze pride 0.05 (was 0.03) per 10-kill streak (max 5).
(Changed 2026-12-02, REVIEW-heroes-balance.md.)
The numbers used live in `_apply_passive` (heroes.gd), not in PASSIVES.

**Ability**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| ABILITY_CD | heroes.gd | 40 s | Wait = max(40 - 2(star-1), 22) | star |
| CD_HERO_PER | heroes.gd | 0.02 every 10 lv | -2% wait every 10 hero levels | level |
| CD_WEAPON | heroes.gd | 0.05 at weapon Lv.15 | -5% wait, once | step |
| CD_NEW_CAP | heroes.gd | 0.3 | Cap on hero + weapon cut | - |
| ABILITY_UP_COST | heroes.gd | 10, 25, 45 shards | Ability upgrades 1-3 | - |
| _ult_t at start | battle.gd | 12 s (0 with Reactor perk) | First wait each fight | flat |
| HERO_UNIT | battle.gd | 0.8 | Ability hit = 0.8 x damage_mult | damage |

No overall floor on the ability wait once base, theme, Research, Star Chart and cards stack.

**Star Chart, Mastery, shards**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| SIZE | talents.gd | 40 stars | 4 constellations of 10 | - |
| cost(n) | talents.gd | 300n(1+n/10.0) | Coins a star; 795,000 total. Smooth (checked 2026-12-02: star 9 5,130, star 10 6,000; the code always divided by 10.0, problem 11 was a misreading; smoke checks it) | star |
| KILLS | mastery.gd | 300, 2.5k, 12k, 45k, 120k | Kills for mastery steps 1-5 | step |
| COST | mastery.gd | 500, 2k, 8k, 25k, 60k | Coins for mastery steps (95,500) | step |
| CONTRACTS_FROM | contracts.gd | 6 | Contracts open after stage 6 | - |
| KINDS | contracts.gd | wins/kills/ability, 5 marks | 193 shards per hero in all | - |
| hero quests | hero_quests.gd | 10 steps | 106 shards, 7,100c, 20 cr per hero | - |
| boss shards | battle.gd | 3 boss, 2 mini, +1 Elite | To the hero weak-matching the planet | flat |

**Connects to**
- Fed by: coins (levels, stars, chart, mastery), parts and essences, shards, pilot XP
  (star doors), crystals (heroes), stage progress (gift, contracts, AUTO).
- Feeds: every fight number through Heroes.stats; card unlocks by hero level; the POWER
  label; the Stats sheet.

**Measured now**
- 2026-12-01 REVIEW-difficulty-final: stage 50, economy kit (hero 35 Epic, weapon 16) wins
  2 of 9; hero 40 + weapon 21 wins 6 of 6. Stage 60, hero 40 Epic + weapon 20 wins 4 of 6.
- REVIEW-heroes-twelve: dps at stage 30 ranges Blaze 16.3 to Patch 26.6. All 200 fights at
  stages 20/30/45 won. Ember HP 369 vs Rook 225.
- 2026-12-02 REVIEW-sparks-nyx: stage 60 boss, Sparks 199 s (+12% vs Rook), Nyx 180 s
  (+2%). Crowd stages 58-59: Sparks 64%, Nyx 25-27%.
- REVIEW-cooldowns: expected kits get -4% / -6% / -13% ability wait at stages 15/30/45.
  "A small help, no balance change."
- REVIEW-elements: measured at the OLD x1.35 / x0.75. Not re-measured at 1.2 / 0.9.

**Open questions**
- Floor on the ability wait? (REVIEW-cooldowns asks Rudy.)
- ~~Is 1,710 shards per hero for star 10 reachable?~~ 2026-12-02 (REVIEW-economy-2): the
  hero you PLAY is never held back by shards: boss and Elite wins on the planets weak to his
  element pay him again and again (the regular test player held 686 spare Rook shards on
  day 49). A second hero has about 415 from finite sources (contracts 193, hero quests 106,
  trial ladder 115) plus 30 a week from the event store. Star 10 now asks 1,410.
- Hit recovery has no cap (Rook Lv.100: 2.98 s invulnerable; Tundra 4.3 s). Intended?

---

### 3.2 Weapon

Files: arsenal.gd, gear_data.gd, weapon_steps.gd, chips.gd, mastery.gd, parts.gd,
materials.gd, battle.gd (WEAPONS, ELEM_WPN, HERO_WPN).

One weapon per hero: rook/mirage sidearm, sparks/blaze twin, hollow/Patch/tundra heavy,
frost/nyx/ember/orbit/inkwell main.

**Level and cost**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| CAPS | arsenal.gd | 10, 15, 20, 25, 30 | Weapon cap by hero star 1-5 | star |
| SPECIAL_STAR | arsenal.gd | 5 | Star that opens the Specialty | - |
| SLOT_STAT.Weapon.per | gear_data.gd | 0.06 | Damage x (1 + 0.06 x wlv); Lv.30 = x2.80 | linear |
| UPGRADE_CUBE | gear_data.gd | 2.0 | Coins: 120L + round(2L³/10)x10 | cubic |
| need(L) | parts.gd | from L10: alloy 18+9x, cell 4+x, core 2+x/3 | Parts a level (x = L-9) | level |
| weapon_need | materials.gd | barrel from 15, lens 20, coil + essence 25 | Material line | level |

Totals to reach: Lv.10 9,450c / 63 alloy · Lv.20 95,000c / 738 alloy / 105 cell / 38 core ·
Lv.30 430,650c / 2,313 alloy / 300 cell / 106 core + 45 barrels, 18 lenses, 5 coils, 5 ess.

**Fire rows (battle.gd WEAPONS)**

| Row | Used by | Interval | Damage | Per-level pace |
|---|---|---|---|---|
| laser_pistol | sidearm | 0.22 s | 0.8 | none |
| dual_minis | twin | 0.22 s | 0.52 x2 | none |
| pulse_cannon | heavy | 0.6 s | 2.6 | rate_per_level 0.012 (+35% at Lv.30) |
| frost_rifle | main | 0.1 s | 0.56 | rate_per_level 0.015 (+43.5% at Lv.30) |

Hero overlays on top (ELEM_WPN, HERO_WPN in battle.gd): e.g. Rook damage 0.9 with build-up
+5% a hit up to +30%; Nyx interval 0.45, damage 0.84, burst 3; Orbit interval 1.0, damage
3.2, splash 78; Blaze 4 bolts of 0.48, range 380.

**Milestones, chips, mastery**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| LEVELS | weapon_steps.gd | 5,10,15,20,25,30 | 5/15/25 always on; 10/20 need shape chip; 30 needs cap chip | level |
| BUILD_UP | weapon_steps.gd | Sparks 0.02/80/1.2; Nyx 0.04/32/0.8; since 2026-12-02 also Frost 0.012/100/0.6, Inkwell 0.01/80/0.6, Patch 0.06/16/1.6, Hollow 0.04/16/1.6, Mirage 0.03/20/1.0 (REVIEW-heroes-balance.md) | Build-up on the ONE bug hit (a boss lift; halved at shape II, nothing before Lv.10) | chip |
| SLOT_LEVELS | chips.gd | 10, 20, 30 | Weapon levels that open chip slots | level |
| RATE | chips.gd | sidearm 1, twin 1, main 3, heavy 0.4 | Chip fires every max(2, every x RATE) shots | class |
| RATE_HERO | chips.gd | orbit 0.3, nyx 2.0 | Overrides RATE | hero |
| RARITY cost | chips.gd | 800 / 2.5k / 7k / 18k / 45k | Chip price common..mythic | rarity |
| RARITY gate | chips.gd | stage 0 / 8 / 20 / 35 / 50 | Stage to clear for the chip | rarity |
| SPECIALS | arsenal.gd | 6-14 s cooldowns | Specialty weapon (with chip, star 5+) | hero |

General chips fire every N shots: frag 8, drill 6, cryo 8, fire 8, sure 10, arc 10,
guard 20, bounty 25, split 9, leech 15, mark 12, over 12 (x2.5), stun 14, reaper 20.

Mastery steps (per class): about +8% damage, then rate, crit, crit damage, then a class trick.

**Connects to**
- Fed by: hero star (cap, Specialty), coins, alloy/cell/core, barrels/lenses/coils
  (Horde, Patrol, Forge), essences, kills (mastery).
- Feeds: Heroes.stats damage; the ability wait (Lv.15); the expected kit stages are
  tuned against (weapon 9 at stage 20, 13 at 30, 17 at 40, 19 at 45).

**Measured now**
- 2026-12-01 REVIEW-difficulty-final: "weapon-first wins". Economy gives weapon 16 at
  stage 50 where 21 is needed. Stage 60 economy kit (39/18) wins 0 of 9.
- 2026-12-02 REVIEW-sparks-nyx: stage 60 boss kill, Rook 177 s, Sparks 199 s, Nyx 180 s,
  Hollow 278 s (slowest), Orbit 155 s.
- REVIEW-heroes-twelve: stage-45 shield left 68% (Blaze) to 95% (Tundra).
- REVIEW-signature-weapons: Try-range dps at weapon Lv.20 between 17 and 25.
- REVIEW-economy (2026-12-01): weapon on day 30 is Lv.20 (20-min player), 28 (hour).

**Open questions**
- Main and heavy weapons gain 35-44% fire rate by Lv.30; sidearm and twin gain nothing.
  Even this out, or keep?
- Is the -5% ability wait at weapon Lv.15 felt at all?
- Specialty damage numbers were never inventoried or measured.

---

### 3.3 Power cards and evolutions

Files: cards.gd, battle.gd (`_pick_card`, `_offer`, `_fuse`, `_xp_need`).

**Draw and picks**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| WEIGHTS | cards.gd | common 60, uncommon 28, epic 10, legendary 2 | Draw weight by rarity | flat |
| CARDS.max | cards.gd | 5 (base cards 1) | Levels a card can take | card |
| UNLOCK | cards.gd | Lv.1-25 by card | Hero level a card opens at | hero level |
| EVO_UNLOCK | cards.gd | Lv.5-30 by evolution | Hero level an evolution opens at | hero level |
| EVO_MAIN_W | cards.gd | 3.0 (SIM_EVO_MAIN_W) | Extra weight on a started main card (x9 total) | - |
| EVO_PARTNER_W | cards.gd | 4.0 (SIM_EVO_PARTNER_W) | Extra weight on the partner | - |
| REFRESH_CRYSTALS | battle.gd | 5, 10, 20, 40 | Paid refresh prices in a fight | per refresh |
| DOUBLE_CHANCE | battle.gd | 0.2 | Chance of "x2 for an ad" | flat |

**XP per pick**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| _xp_need | battle.gd | 8 + 7(level-1) | XP for the next pick | run level |
| XP_STEEP | battle.gd | 18 (SIM_STEEP) | Past run level 18, x1.5 per level | run level |
| GEM_XP | stage_data.gd | 2, 4, 7, 12 | XP by gem tier | tier |
| GENTLE_FROM | battle.gd | 10 (SIM_GENTLE_FROM) | From this stage: gentle crowd ramp, cheap first picks | stage |
| EARLY_PICKS / EARLY_XP | battle.gd | 6 / 0.4 | First 6 picks cost 40% from stage 10 | stage |
| CROWD | battle.gd | 2.1 | Gem XP is divided by the crowd, so picks stay flat | stage |

**Evolution rule**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| MAIN_TOP | cards.gd | 3 (SIM_MAIN_TOP) | Main card level that makes the evolution ready | - |
| EVO_NEED_PARTNER | cards.gd | true (SIM_EVO_SOLO) | Partner must be taken once | - |
| SIG_SOLO | cards.gd | false | Signature needs no partner if true | - |
| BOND_AT | cards.gd | 3 | Card level for a bond (with its building) | - |
| SIG_DMG | battle.gd | 1.25 | Every signature: damage x1.25, DEF +0.15 (cap 0.75) | flat |

Evolutions (main + partner): storm_volley burst_fire + rapid_pulse · railstorm
piercing_rounds + far_reach · thunder_lance chain_spark + heavy_bolts · flak_wall split_shot
+ point_blank · gem_barrage seeker + magnet · guardian_wing drone_barrage + shield_recharge ·
afterburner overdrive + hair_trigger · prism_shot ricochet + killer_instinct · cluster_storm
shrapnel + heavy_caliber. Plus one signature per hero.

Key card values (levels 1-4 / level 5): rapid_pulse rate x1.10 / x1.15 · heavy_bolts damage
x1.15 / x1.20 · hair_trigger rate x1.16, dmg x0.94 / x1.25 · heavy_caliber dmg x1.18,
rate x0.93 / x1.25 · killer_instinct crit dmg +0.20, crit +0.03 / +0.30, +0.05 ·
field_medic 1% HP every 5,4,3,2,1.5 s · shield_recharge 1-4.5%/s after 2.5 s unhit.

**Connects to**
- Fed by: hero level (unlocks), hero stats (gem XP, refreshes, start card), talents,
  buildings (base cards, bonds), the drone, the weapon shape, the crowd, trials (x1.25 XP).
- Feeds: in-fight damage, rate and HP, so the win rate of every stage; the Expedition
  (its own cards replay campaign cards and fusions).

**Measured now**
- 2026-12-02 PHONE-NOTES: old rule (every 3 hero cards) gave 4-6 evolutions a fight; the
  new main + partner rule 0.3-1. Wins of 4, stages 12/20/30/40: 1 / 1-2 / 1-2 / 0-1.
- 2026-12-02 PHONE-NOTES (after the gentle start, 12:23): stages 10/20/30/40/50 won
  3/3/2/2/2 of 4 (old rule 2/3/4/4 at 10-40). Stages 15/25/35/45: 4/4/4/3. Fights 5-6 min.
- REVIEW-evolutions (old rule): evolutions did 39-48% of all damage at stages 20-60. With
  no evolution, stage 30 won 13 of 24.
- NOT measured: the current mix (gentle start + 5 levels on every card + MAIN_TOP 3 +
  EVO_MAIN_W 3 + partner dealing). Built after the last numbers.

**Open questions**
- THE OPEN DECISION (PHONE-NOTES.md): how many evolutions should a fight give under the
  new rule? Options measured there.
- Should EVO_MAIN_W apply while the evolution is still locked by hero level?

---

### 3.4 Base, Core Pulse and themes

Files: base.gd, battle.gd (`_bld_apply`, `_bld_themes`, Core Pulse).

**Buildings**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| SLOTS | base.gd | 4 | Pods on the base | - |
| SLOT_OPENS_AFTER | base.gd | 0, 5, 10, 18 | Stage to clear for each slot | stage |
| MAX_LEVEL | base.gd | 10 | Building cap | - |
| LEVEL_CUBE | base.gd | 20 | Coins: 150·lv(lv+1)/2 + 100 + 20lv³ (66,150 to Lv.10; was 25,650) | cubic |
| amount / LATE_K | base.gd | per x (lv + 0.15·max(lv-4,0)²) | Building bonus: Lv.1-4 a straight line, Lv.8 x1.3, Lv.10 x1.54 of per x lv (2026-12-02; was per x lv). Refinery, Repair Bay and Radar stay per x lv (LINEAR) | grows faster late |
| REPAIR_CAP | battle.gd | 0.2 | The most the Repair Bay and its theme mend a wave (before the below-half perk doubles it), like the Med Bay's 0.2 | - |
| ABILITY_FLOOR | battle.gd | 0.5 | The Reactor, base themes and the lab together never cut the ability wait below half (known problem 14, partly) | - |
| PERK_LEVEL / EVO_LEVEL | base.gd | 5 / 10 | Perk and evolution levels | - |
| BASE_SHIELD / BASE_HULL | battle.gd | 140 / 100 | Shield and hull before gear | gear |
| WAVE_PATCH | battle.gd | 0.0 | Free shield mend after a wave: OFF (no free healing) | - |

| Building | Opens after | Cost | Per level | Lv.10 |
|---|---|---|---|---|
| shield_gen | 5 | 0 | shield +8% | +123% (was +80%) |
| repair_bay | 5 | 800 | mend 1.5%/wave | 15%/wave (straight line; the fight caps all repair at 20% a wave, REPAIR_CAP) |
| armory | 8 | 1500 | damage +3% | +46% (was +30%) |
| medbay | 10 | 2000 | HP +5% (+heal 2%/wave) | +77% (heal capped at 20%; was +50%) |
| plating | 12 | 2500 | hull +8%, base dmg -1.6% | +123%, -25% (was +80%, -16%) |
| hangar | 14 | 3000 | drone +10% | +154% (was +100%) |
| reactor | 16 | 4000 | ability +4%, pulse -2% | +62%, -20% (ability was +40%; pulse cut stays linear). Buildings + lab together at most halve the ability wait (battle.gd ABILITY_FLOOR 0.5) |
| radar | 20 | 5000 | warning +8% | +80% (straight line) |
| refinery | 25 | 6000 | coins +4% | +40% (stays a straight line: income) |

Perks (Lv.5): shield back once at 30% · repairs x2 under half hull · crit +0.05 · second
wind at 50% HP · runners half damage · drone x1.2 · ability ready at start · caught runner
pays x2 · +2 alloy a stage.

Evolutions (Lv.10): Aegis Dome (freeze 3 s within 300 px when the shield breaks) ·
Nanoforge (1% shield / 4 s after 8 s unhit) · War Forge (every 12th shot crits) · Trauma
Ward (15% back below 30%, once a wave) · Bastion Plate (first base hit a wave does nothing)
· Carrier Deck (drone +25% rate) · Overdrive Core (pulse +2 s) · Deep Scan (runners at half
HP) · Mother Lode (every 10th coin x5).

**Themes** (totals at 2 / 3 / 4 of 4 buildings fielded; all live themes stack)

| Theme | 2 of 4 | 3 of 4 | 4 of 4 |
|---|---|---|---|
| fortress | dr 0.05 | dr 0.10, shield 0.10 | dr 0.15, shield 0.20, pulse 0.20 |
| war_machine | dmg 0.05 | dmg 0.08, ult 0.10 | dmg 0.12, ult 0.15, drone 0.25 |
| lifeline | hp 0.08 | hp 0.12, mend 0.4 | hp 0.15, mend 0.5, pulse 0.10 |
| prospector | coins 0.06 | coins 0.10, crit 0.04 | coins 0.16, crit 0.05, pulse 0.15 |
| starfall | crit 0.03 | crit 0.05, dmg 0.04 | crit 0.06, dmg 0.06 (Nova: wait x2.2) |

**Core Pulse**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| PULSE_FROM | base.gd | 7 | Opens after stage 7 | - |
| PULSE_CD | battle.gd | 70 s | Wait, x _pulse_cd_mult (floor 0.4) | buildings |
| first charge | battle.gd | 20 s | First pulse ready (not scaled, even for Nova) | flat |
| PULSE_T | battle.gd | 4 s | Wall time: nothing hurts the base | cards, evo |
| PULSE_REACH | battle.gd | 300 px | Catch zone above the base line | flat |
| pulse effect | battle.gd | freeze 2 s, -15% HP; boss slow 0.4; shield +5% | What it does | flat |
| PULSE_* shapes | battle.gd | WALL_ADD 1.5, MEND 0.08, DMG 1.25/5 s, HEAL 0.12... | Slot-1 building shapes the pulse. "First guesses" | - |
| TP_* / NOVA_* | battle.gd | missiles 12, heal 0.20, Nova boss 0.15 | Whole-theme pulses. "First guesses" | - |

**Connects to**
- Fed by: coins, alloy/cell/core, stage progress (slots, buildings, pulse).
- Feeds: shield, hull, base damage taken, hero HP, damage, crit, drone, ability and pulse
  waits, coins, between-wave healing. Base cards and bonds in the card draw.

**Measured now**
- 2026-12-01 REVIEW-difficulty-final: base-first wins 23% overall vs weapon-first 73%. At
  stage 40, base-first (about 100,000 coins in buildings) wins 1 of 6 vs 5 of 6.
  "Either the buildings must do more per level late, or cost less."
- 2026-12-02 REVIEW-buildings-2 (same coins spent four ways, human pilot, today's game; the game
  is harder overall than on 12-01, so every build wins less). Before (8 fights a cell, stages
  20/35/50): weapon-first 8/24, base-first 4/24, toys 3/24, balanced 7/24. After LATE_K and
  the drone/lab changes (16 a cell): weapon-first 17/48 (35%), base-first 18/48 (38%), toys
  3/48 (6%), balanced 24/48 (50%). Base-first now level with weapon-first overall, but wins
  nothing at stage 50 (0/16): it never pays for the Epic ascend, so its weapon is capped at 18.
- 2026-12-02 REVIEW-buildings-2 round 2 (corrects the line above: its before and after had
  different fight counts, and base-first's stage 20 jump was noise). Same 16 fights a cell both
  sides: weapon-first 21/48 -> 15/48, base-first 8/48 -> 15/48, balanced 26/48 -> 22/48. Base-first
  gains at 20 and 35 only; at 50 it is 0/16 before and after: unproven late. Noise about 6 in 48.
- REVIEW-base-themes (wins of 4, stages 10/20/30/40): mixed base, themes on 1/0/1/1, off
  1/3/1/2. Lifeline after the cut -/3/0/3, "still the strongest; watch it". War Machine
  1/1/0/0. Prospector and Starfall never measured.
- REVIEW-cooldowns: Reactor + drone pulse cuts top out about -28%.

**Open questions**
- Buildings late: more per level (done 2026-12-02, LATE_K) or also cheaper (LEVEL_CUBE, not
  touched: it is the economy's pace dial)?
- Base-first loses stage 50 because its hero stays Rare. Fine ("neglect the hero, hit a wall"), or
  should the build planner of a real player be nudged to the ascend?
- Starfall's Nova clears the whole screen 20 s into every fight. Intended?
- Lifeline: still too strong?

---

### 3.5 Drones and Research Lab

Files: drone_data.gd, research.gd, gates.gd, battle.gd.

**Drone**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| UNLOCK_LEVEL | drone_data.gd | pilot Lv.8 | Opens the drone | - |
| MAX_LEVEL | drone_data.gd | 20 (cap = 2 x star) | Drone level cap | star |
| level_mult / LATE_LEVEL | drone_data.gd | 1 + 0.25(lv-1) + 0.3·max(lv-6,0) | Damage: Lv.10 x4.45, Lv.20 x9.95 (2026-12-02; was x3.25 / x5.75; Lv.1-6 unchanged) | grows faster late |
| star_power / STAR_EXTRA | drone_data.gd | Gates +8% a star, +0.25 a star for gold stars 3-5 only | Drone star: 5 stars x2.07 (was x1.32), 10 stars x2.67 (was x1.92; the red stars add only Gates' +8%, review fix); 1-2 stars unchanged | star |
| shot_base / WPN_FROM | drone_data.gd | 0.8 x max((1+0.06·weapon lv)/(1+0.06·5), 1) | The drone's shot follows the hero's weapon level: Lv.10 x1.23, Lv.20 x1.69, Lv.30 x2.15 (2026-12-02; was a flat 0.8) | weapon level |
| upgrade_cost | drone_data.gd | 140 x level | Coins (26,600 to Lv.20) | linear |
| MILESTONES | drone_data.gd | Lv.5 rate x1.2, Lv.10 dmg x1.25 | Steps | level |
| PULSE_PER | drone_data.gd | 0.005 | Pulse wait -0.5% a level | level |
| NEED.drone.coins | gates.gd | 1.5k ... 150k | Coins per drone star | star |

Bodies (rate / dmg / range): scout 1.3/0.8/380 · striker 1.0/1.15/520 · warden 0.8/1.0/420 ·
spark 1.15/0.9/400 (6000c or 120 cr) · wisp 1.0/1.0/460 (14000c or 280 cr) · bat
1.2/1.1/520 (30000c or 520 cr).
Pods: blaster 0.7 s x0.45 · beam 1.4 s x1.4 · repair 1.5 shield/s · magnet 150 px ·
missile 2.2 s x1.6.
Drone shot = shot_base (0.8 up to weapon Lv.5, then with the weapon) x pod x body x level x star, x Hangar and others.
Support drone (with a Hangar, its level): guard every max(10.5 - 0.5lv, 5) s; medic
0.004 + 0.0006lv HP/s; collect 170 + 14lv px.

**Research Lab**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| RESEARCH_FROM | research.gd | 12 | Opens after stage 12 | - |
| MAX_LEVEL | research.gd | 5 | Levels per old project (8 projects = the tree's 40 "old" nodes) | - |
| node_levels | research.gd | tier 1-3 steps 3, tier 4-5 steps 2, root and keystones 1 (X1, X2: 2, a +1 crit node cannot give three +0.5% steps) | Levels inside a node (Rudy 2026-12-04, plan section 13); 131 levels in the tree with one keystone of each pick | node |
| WAIT_S | research.gd | root 1 min; tier 1: 1, 3, 5 min; tier 2: 10, 15, 30 min; tier 3: 45 min, 1 h 30, 3 h; tier 4: 6 h, 10 h; branch keystones 16 h; tier 5: 24 h, 36 h; cross keystones 48 h | Wait per level (replaces TIME_S, the per-tier wait; OLD_TIME_S 10 min .. 24 h is kept only for a node running when the levels landed). All of it 38.9 days of lab time on one bench (was 24.5) | level |
| SPLIT_3 / SPLIT_3_SMALL / SPLIT_2 / GAIN_STEP | research.gd | 20/30/50; 25/35/40; 40/60; 0.5% | A node's gain and price shared over its levels, growing. Each level's gain rounded to 0.5% and never under it; small nodes (level 1 would read under 0.5%) take 25/35/40; the last level takes the rest (exact). Prices rounded so the levels add up to the node | level |
| COST | research.gd | 500, 1.5k, 4k, 9k, 20k | Coins for a WHOLE node by tier, split over its levels (280,000 for the old 40; 386,500 for the tree) | node |
| PARTS | research.gd | tier 2-5: 150/15 ... 2800/400 alloy/cell | Parts for a whole node, split over its levels | node |
| RUSH_MIN / RUSH_FLOOR | research.gd | 1.5 / 2 | Rush = max(min left / 1.5, 2) crystals, per level | time |

| LEVEL_W | research.gd | 1, 1, 2, 3, 4 | What each level weighs of "per" (2026-12-02; was 1 each). Salvage (coins) stays 1 each | level |

Projects at Lv.5 (11 x per): shield +33%, hull +33%, damage +22%, HP +33%, crit +11%, drone +55%,
ability +33%; coins +15% (Salvage stays a straight line). Before 2026-12-02: +15/15/10/15/5/25/15/15.
Lv.1-2 unchanged.

**Connects to**
- Fed by: coins, parts, essences and drone materials, crystals (rush, bodies), pilot level.
- Feeds: drone damage, pulse wait, all the Research multipliers (applied last).

**Measured now**
- 2026-12-01 REVIEW-difficulty-final: "toys" (drone, research, star chart) win 1, 2 and 1
  of 6 at stages 20-40. They lose against weapon-first.
- 2026-12-02 REVIEW-materials: the lab's Alloy/Cell cost never stops a lab level; lowest
  point about 1,900 Alloy in week 3.
- 2026-12-02 REVIEW-buildings-2: toys 3/24 before, 3/48 after (stages 20/35/50). The drone's
  share of damage rose from about 5.5% to 8.4% (stage 50: 5% to 7-9%); toys still fall in the
  waves. They put 20% into the Star Chart (not changed here) and their hero and weapon lag
  (stage 50: hero 30 Rare, weapon 15 against weapon-first's 30 Epic, weapon 24). Not solved.
  A drone strong enough to close that gap would be the best buy for every player who also
  levels his weapon, so it was not pushed further.
- 2026-12-02 round 2 (16 fights a cell before and after): toys 7/48 -> 4/48, NOT fixed. A new
  build that levels the drone with the weapon (SIM_BUILD=drone) 8/48 -> 15/48 (stage 50: 1 -> 9
  of 16), level with weapon-first. Endgame drone (Lv.20, 10 stars, stage 60): 7.6% of all damage
  on average, 19.8% at most; red stars no longer carry STAR_EXTRA.

**Open questions**
- The drone is cheap (26,600 to Lv.20) next to a building (66,150 to Lv.10). Add a cube?
- Toys still lose: tune the Star Chart (talents.gd), or accept that the hero and weapon come first?
- More drone damage moves its share slowly (a test at x10 star power: 21% in one wave fight,
  4% in a boss fight). A guess, not checked: against a crowd of small bugs much of a big shot is
  overkill, and a late fire-rate step (like the Lv.5 x1.2) would do more. Not tried.
- The Repair Pod heals a flat 1.5/s at every stage. Scale it?

---

### 3.6 Enemies, stages, waves, bosses

Files: stage_data.gd, battle.gd.

**Stage curve**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| MAX_STAGE | stage_data.gd | 60 | Last stage | - |
| hp_mult | stage_data.gd | x1.07 (1-5), x1.08 (6-10) | Bug health per stage | stage |
| HP_A | stage_data.gd | 1.05 (SIM_HP_A; was 1.06) | Health growth a stage, 11-30 | stage |
| HP_B | stage_data.gd | 1.03 (SIM_HP_B; was 1.035) | Health growth a stage after 30 | stage |
| ELITE_HP | stage_data.gd | 2.0 (SIM_ELITE) | Elite health (full from wave 5) | wave |
| speed_mult | stage_data.gd | +3% a stage, cap x1.6 | Bug speed | stage |
| _wave_count | stage_data.gd | 5, 7, 11, then 13 / 16 | Waves per stage | stage |
| waves() extra | stage_data.gd | +1 per 2 stages to 30, then per 4 | Extra bugs (21 at stage 60) | stage |
| WAVE_MULT | stage_data.gd | 1.0 (SIM_WAVES) | Wave count multiplier | - |

hp_mult values (since difficulty pass 2): s1 1.0, s10 1.93, s20 3.14, s30 5.11, s40 6.86, s50 9.22, s60 12.40 (were s20 3.45, s30 6.18, s40 8.71, s50 12.29, s60 17.34).

**Toughness and hits (battle.gd)**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| NO_TURRET_HP | battle.gd | 0.64 | Health cut (1.0 at s5 to 0.64 at s20) | stage |
| TOUGH_HP / TOUGH_LATE | battle.gd | 1.15 / 1.05 | Tougher bugs, easing to 1.05 by s30 | stage |
| HIT_HERO | battle.gd | 1.6 | Bug hits on the hero (eased in to s6) | stage |
| HIT_HERO_STAGE | battle.gd | 0.01 (was 0.03) | +1% hero damage a stage after 6 (x1.54 at s60; was x4.19) | stage |
| HIT_BASE | battle.gd | 1.15 | Bug hits on the base, back to 1.0 by s30 | stage |
| base_dmg | stage_data.gd | 10-16 per bug | Contact damage on the base | flat |
| GOO_DMG | battle.gd | 25 | Spitter glob; unit for boss shots | flat |

**The crowd (more enemies on screen)**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| CROWD | battle.gd | 2.1 | Bug count multiplier (XP, coins divided by it) | stage |
| CROWD_HP | battle.gd | 0.7 (was 0.8) | Health of each crowd bug | stage |
| CROWD_PACE | battle.gd | 1.6 (was 1.8) | Bigger groups, shorter gaps | stage |
| CROWD_CAP | battle.gd | 28 | Field count before the next group waits | stage |
| CROWD_FROM / FULL | battle.gd | 5 / 8 | Crowd starts after 5, full from 8 | stage |
| CROWD_EARLY | battle.gd | 0.9 | Extra helping, peak at s9-10, gone by 18 | stage |
| CROWD_LATE | battle.gd | 20 | Past 30, +1 crowd step every 20 stages | stage |
| CROWD_WAVE0 / CROWD_WAVE_STEP | battle.gd | 0.4 / 0.1 | Ramp in a stage below s10 | wave |
| GENTLE_W0 / STEP | battle.gd | 0.15 / 0.1 (step was 0.06) | Ramp in a stage from s10: full strength from wave 10 (was never full on 11- and 13-wave stages) | wave |
| CROWD_BOSS | battle.gd | 1.0 | Crowd on boss stages: OFF | - |
| WAVE_T_EARLY / LATE | battle.gd | 20 s / 12 s | Wave timer pushes the next wave | stage |

Count multiplier at full ramp: s9-10 x3.09, s18-30 x2.1, s40 x2.65, s50 x3.2, s60 x3.75.

**Families (one a planet)**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| FAMILY_EASE | stage_data.gd | 0.5, 0.65, 0.8, 0.9 | New family's share on planet stages 1-4 | stage |
| FAMILY_COUNT | stage_data.gd | 1.0, 0.85, 0.78, 0.68, 0.62, 0.9 (was 1.0, 0.9, 0.85, 0.8, 0.8, 0.78; Sentinel 0.78 -> 0.9 in round 2) | Count on the new family's part | planet |
| UNIT_FROM | stage_data.gd | rivet 13 ... lancet 55 | First stage of each family bug | - |
| FAMILY_BOSS | stage_data.gd | thornwing/hive_mother ... overseer/prime | Mini and boss per planet | - |

**Variants, ways, brains (from about stage 11)**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| variant chance | battle.gd | 0.06 + 0.006(s-5), max 0.32 | Chance a bug is armoured/shielded/booster/healer | stage |
| VANGUARD | battle.gd | 0.3 | Armoured lead share from s31, full at s50 | stage |
| PICK_* / SALV_* / DRIP_* / WARD_* / BOLT_* | battle.gd | see code | Family habits from stage 11 (SIM_WAYS) | - |
| brains | battle.gd | sidestep 11, flank 13, leader 16, aim 19, bearer 23 | Smarter bugs, half share at first | stage |
| RUNNER_* | battle.gd | from 3, speed 165, HP 2.4, dmg 6 | Runner lane | stage |
| SUPPLY_FROM | battle.gd | 6 | Supply crate every 3rd wave | - |
| SPECIAL_FROM | battle.gd | 8 | Special waves (about 26% of eligible) | - |

**Bosses**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| BOSS_STAGE_HP | battle.gd | 25 | Boss health on boss stages | - |
| BOSS_CURVE | battle.gd | 1:0.8, 5:0.8, 10:0.95, 20:2.3, 30:2.55, 40:3.8, 50:3.6, 60:3.4 | x BOSS_STAGE_HP | stage |
| BOSS_FIRST_HP | battle.gd | 1.4 (was 2.75) | Stage 10 boss (Standard) | - |
| BOSS_PLANET_HP / ATK / LAY | battle.gd | 1.75 / 2.0 / 0.6 | Planet bosses: health, attack rate, brood gap | - |
| BOSS_TUNE | battle.gd | per boss [atk, lay, hp] | 20 [1.3,0.75,0.85] · 30 [1.3,0.6,0.75] · 40 [1.3,0.6,0.65] · 50 [1.5,0.6,1.15] · 60 [1.15,0.6,1.15] (round 1 had 20 0.65, 50 0.75; before pass 2: 20 [..,1.35] · 30 [1.5,..,1.35] · 40 [..,1.0] · 50 [..,1.2] · 60 [..,1.0]) | stage |
| BOSS_WALL | battle.gd | 1.5 | Extra on planet bosses from 10 | - |
| BOSS_HP / MINI_HP | battle.gd | 3.4 / 0.48 | Bosses outside boss stages; mini share | - |
| HM_EVERY | battle.gd | 2.7 s | Time between boss attacks | enrage |
| WEAK_MULT | battle.gd | 2.5 | Damage on an open weak point | flat |

Planet boss health (listed hp x BOSS_CURVE x BOSS_TUNE hp x hp_mult; the shared BOSS_STAGE_HP, BOSS_PLANET_HP and BOSS_WALL left out): s20 392, s30 664, s40 1,217, s50 2,978, s60 4,074 since difficulty pass 2 round 2 (round 1: s20 300, s50 1,942; before: 685, 1,447, 2,383, 4,142, 4,956). The stage 60 boss has 1.37x the stage 50 boss (round 1 2.1x, before 1.2x). Stage 10: BOSS_FIRST_HP 1.4.

**Connects to**
- Fed by: hero, weapon, card and base power; mode factors (Promotion, Runs, Horde, Boss
  Rush, Events, daily).
- Feeds: coins and XP per kill; every mode reuses waves(); the Expedition uses role_waves().

**Measured now**
- 2026-12-01 REVIEW-difficulty-final (before the 12-02 changes): ordinary stages 12+ won
  88 of 102 (86%); planet bosses 45 of 54 (83%). Economy kit at bosses 20/30/40/50/60:
  9/9, 9/9, 5/9, 2/9, 0/9, "base down before the boss, every time".
- 2026-12-02 PHONE-NOTES (newest): stages 10/20/30/40/50 won 3/3/2/2/2 of 4; stages
  15/25/35/45 won 4/4/4/3.
- REVIEW-family-ways: habits on vs off, within noise. REVIEW-enemy-brains: no drop in wins.
- REVIEW-hive-miniboss: Thornwing stage 5 won 16 of 16 by hand and on AUTO.
- 2026-12-02 REVIEW-difficulty-2 (all of today's changes together, Rook, expected kit, 24
  fights a stage by hand, 16 on AUTO): by hand stages 5-60 won 24/16/18/15/21/20/16/18/18/23/23/19
  of 24 (80%); AUTO 16/9/12/11/11/11/11/8/7/16/13/12 of 16 (71%).
- 2026-12-02 difficulty pass 2 ROUND 2 (stage 20 boss 0.85, stage 50 boss 1.15, Sentinel count 0.9,
  AUTO misses 45%, AUTO_LATE 0.65), Rook, expected kit, 24 fights a stage by hand: stages
  5/10/15/20/25/30/35/40/45/50/55/60 won 24/18/23/15/17/20/16/14/18/22/20/19 (226/288, 78%). The
  same 24 fights with every pre-pass-2 dial put back (SIM_ env): 24/6/21/6/14/1/13/9/13/14/18/20
  (159/288, 55%). Stages 11-14 by hand: 17/22/19/19 of 24. Stage 10 is won 18 of 24 but the
  shield ends at 1% on average: tight. Cpt. Frost (12 a stage) 10/20/30/40/50/60: 2/2/8/10/5/4
  (before pass 2: 0/0/-/-/0/1): Frost is far weaker than Rook at the expected kit (T6), boss
  kills 4-7 minutes. Economy kit: see problem 1.

**Open questions**
- (answered 2026-12-02: HIT_HERO_STAGE 0.01.)
- (answered 2026-12-02: the stage 60 boss is now the toughest.)

---

### 3.7 AUTO and fight feel

Files: battle.gd, heroes.gd, energy.gd, unlocks.gd.

**Unlocks and speed**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| AUTO_FROM | battle.gd | 3 | AUTO opens after stage 3 | - |
| ABILITY_FROM | battle.gd | 0 | Ability from stage 1 | - |
| _speeds | battle.gd | x1, x1.5 after s10, x2 with Speed Pack | Game speeds | - |

**AUTO aim and fire**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| AUTO_FIRE | battle.gd | 0.75 (SIM_AUTO_FIRE) | AUTO fires at 75% of hand rate to s30 | stage |
| AUTO_LATE | battle.gd | 0.65 (was 0.70) | Slides to 65% by s45 | stage |
| AUTO_LEVEL | battle.gd | 0.0 | Share of the per-level AUTO bonus (none) | - |
| AUTO_CONE | battle.gd | 1.2 (off) | Aim cone if below 1.2 | - |
| aim_turn_speed | battle.gd | 10 x aim | Gun turn speed | level |
| aim_error | battle.gd | 0.05 / aim | Shot spread | level |
| aim_lead_accuracy | battle.gd | 0.92 | How much it leads a moving bug | flat |
| ASSIST | battle.gd | 0.26 rad | Hand shots bend to a bug this close to the line | flat |

**Movement**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| _move_mult | heroes.gd build.speed | 0.8 to 1.25 | Drag 1:1 with the finger x this | hero |
| AI_SPEED | battle.gd | 420 px/s | AUTO dodge slide (x build speed; since pass 2 its look-ahead uses the same x build speed, and it sees the Monolith crescent as a 150 px bar) | hero |
| AI_HUNT_SPEED | battle.gd | 170 px/s | AUTO flying under a bug | hero |
| decision tick | battle.gd | AI_BEAT 0.25 s, AI_MISS 45% skipped (was 30%; SIM_AI_BEAT, SIM_AI_MISS) | AUTO decides 4 times a second | flat |
| dodge trigger | battle.gd | 24 px, look-ahead 0.7 s | When AUTO dodges | flat |
| MAGNET_BASE | battle.gd | 90 px | Pickup reach before stats | level |

**AUTO ability and pulse rules**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| ability rule | battle.gd | boss or 6+ bugs, then 1 s delay | When AUTO fires the ability | - |
| pulse rule | battle.gd | shield < 60%, 4+ bugs in reach, 1 s delay | When AUTO fires the pulse | - |

**Feel and power**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| hit-stop | battle.gd | 0.03-0.4 s, world x0.2 | Pause on big hits (boss kill 0.18) | event |
| shake | battle.gd | decay 3.5, x Settings | Screen shake | setting |
| LESSON_RUSH / SLOW | battle.gd | 9 scouts / 0.06 | Ability lesson on stage 1 | - |
| MAX / REGEN_S | energy.gd | 60 / 360 s | Power bar; 1 token every 6 min | time |
| STAGE_COST / ELITE_COST | energy.gd | 5 / 8 | Power per fight | - |
| FREE_STAGES | energy.gd | 4 | Stages 1-4 free | - |
| REFILL / REFILL_PRICE | energy.gd | 30 for 50 crystals | Refill | - |

**Connects to**
- Fed by: hero aim, rate, speed, ability wait; the weapon; cards; the base; enemy threats.
- Feeds: T3 and T4; the sim's human pilot (same 420 px/s, 0.25 s, 30% misses); power gates
  every fight.

**Measured now**
- 2026-12-01 REVIEW-difficulty-final: "AUTO is never safer than by hand at any stage, and
  it is clearly worse from stage 35 on." Kit on level, wins of 24: Sharp 22, Hand 21, AUTO
  16. Eight stages under: 8 / 7 / 3. Stage 10 boss, new kit: by hand 8/9, AUTO 2/6.
- Under-levelled AUTO at stage 20: 2 of 16 (REVIEW-auto-late, 2026-11-18) and 2 of 6
  (difficulty-final). T4 is NOT cleanly met.
- 2026-12-02 REVIEW-difficulty-2: under-levelled AUTO at 20 won 15 of 32 (worse: stage 20 is
  easier for everyone). On-level AUTO 71% against 80% by hand over stages 5-60.
- 2026-12-02 pass 2 round 2: AUTO (16 a stage) 5-45 with AI_MISS 0.45: 16/9/7/4/5/6/8/6/8 of
  16; 50/55/60 with the final dials 10/9/13 of 16, and at 60 with AUTO_LATE 0.65 22 of 32
  (by hand 39 of 48). About 53% against 78% by hand. Under-levelled AUTO at 20: 5 of 32.
  AUTO wins fewer than the hand pilot on every stage but 5 (both all). Its lowest shield is
  under the hand pilot's everywhere but stage 10 (2% vs 1%) and 45 (27% vs 23%), inside noise.
- REVIEW-first-30-minutes: nobody loses anything in the first 37 minutes.
- Not measured anywhere: hit-stop, drag feel, x1.5, the lesson on a phone.

**Open questions**
- T4: block an under-levelled AUTO at stage 20 harder? (Cause: hero cap Lv.20 from stage 9
  to 22 makes "8 under" nearly the same kit.)
- (done 2026-12-02: AUTO sees the crescent; its dodge uses the real slide speed.)

---

### 3.8 Economy and quests

Files: stage_data.gd, battle.gd, progress.gd, hero_quests.gd, patrol.gd, season.gd,
monthly.gd, spin.gd, promotion.gd, welcome.gd, campaign.gd, materials.gd, gear_data.gd.

**Fight income**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| COIN_PAY | stage_data.gd | see below | THE income dial: x fight coins | stage |
| ENEMIES.coins | stage_data.gd | bugs 1-2; bosses 24-56 | Coins per kill (divided by crowd) | flat |
| STREAK_MAX | battle.gd | 50 | +1% coins per streak kill, max +50% | streak |
| TWIST_COINS | promotion.gd | 1.2 | Twisted stage pays more | - |
| DROP_COINS | gear_data.gd | 150 / 400 / 900 / 1800 / 3500 | Salvage drop coins, x COIN_PAY since 2026-12-02 (StageData.salvage_coins) | rarity, stage |
| drop_chance | gear_data.gd | 1.0 every 5th / Elite, else 0.35 | Salvage chance | stage |
| Salvage card | battle.gd | +15% a level, +25% top (x the fight's pay) | Was ADDED to the multiplier (+150% at stage 60); now a share of it, the same % everywhere | card level |
| stage clear alloy | battle.gd | 2 + stage/10 (+2 Refinery perk) | Alloy per clear | stage |

COIN_PAY (stage: multiplier, straight lines between; 2026-12-02): 8: 1.0 · 20: 0.54 ·
30: 0.335 · 40: 0.305 · 41-45: 0.48 · 46: 0.29 · 55: 0.31 · 56: 0.255 · 60: 0.21.
(Was 1.0 / 0.5 / 0.3 / 0.25 / 0.42 / 0.25 / 0.25 / 0.17 with salvage outside it. Every coin
a fight pays now goes through it: bugs, pickups, salvage, Boss Rush rounds, Patrol. Rows
raised so a won fight pays what it did, within 4% a planet.)

Price curves that set how many fights a purchase takes: hero LEVEL_CUBE 0.2, weapon
UPGRADE_CUBE 2.0, base LEVEL_CUBE 20, star coins (gates.gd), mastery, Research (see the
areas above).

**Daily and recurring**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| DAILY_COUNT | progress.gd | 8 (was 5, 2026-12-02) | Daily quests a day | - |
| DAILY_POOL | progress.gd | 14 quests, 40-100c, some 3 cr | Daily quest rewards (cut to about 2/3) | flat |
| DAILY_ALL_BONUS | progress.gd | 200c + 10 cr | All dailies done | - |
| DAILY_KEY_AT | progress.gd | 3rd claim: 1 key_u | Daily keycard | - |
| ATTEND | progress.gd | 7-day loop: 25 cr + 1,250c a week | Login track | day |
| TROPHY_REWARD | progress.gd | 5 / 15 / 40 cr per tier | 600 cr for all 30 | one-time |
| TROPHIES t_hunter tiers | progress.gd | 200 / 3,000 / 30,000 kills (was 2,000 / 20,000, 2026-12-02) | Enemy Hunter cups; Silver kept off day one | kills |
| REPEAT | progress.gd | grows 25% a level | Repeat quests | level |
| DAILY_CRYSTALS | promotion.gd | 3 + streak, and 2 | Today's Mission crystals | streak |
| SEGMENTS | spin.gd | EV 2.2 cr + 276c a spin | Daily spin | flat |
| GIFT_DAY | welcome.gd | 300c + 2 cr a day away | Welcome-back gift (max 3 days) | - |
| CHEST_CRYSTALS | campaign.gd | 5, 10, 30 | Star chests per planet | planet |

**Hero quests, Patrol, Season, Monthly**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| hero quests | hero_quests.gd | 7,100c, 106 shards, 20 cr | Per hero, 10 steps | flat |
| COIN_RATE | patrol.gd | 0.4 | An hour of Patrol pays about 0.4 of a clear | stage |
| Patrol salvage | patrol.gd | StageData.salvage_coins (x COIN_PAY, 2026-12-02 round 3; was DROP_COINS flat) | Coins for the salvage piles a collect rolls; an hour at full speed: s20 180 -> 160, s40 221 -> 127, s60 389 -> 134 coins | stage |
| FULL_S / HALF_S / CAP_S | patrol.gd | 2 h / 6 h / 8 h | Full speed, half, cap | time |
| PATROL_COST | energy.gd | 5 | Power to collect | - |
| TIER_XP | season.gd | 250 (was 100) | Season XP per tier, 30 tiers | - |
| PREMIUM_COST | season.gd | 800 cr | Premium track (650 cr come back) | - |
| XP_WIN / LOSS / QUEST | season.gd | 30 / 10 / 20 | Season XP sources | - |
| MARKS | monthly.gd | 7, 14, 21, 30 | 30-day gift: keys, chip, Legendary pod, hero | day |

**Connects to**
- Fed by: the fight (kill coins x every coin bonus), crowd dials (more bugs, more
  pickups), time loops.
- Feeds: every price in the game; the kit the stages are measured against (Known open 1).

**Measured now** (2026-12-02 REVIEW-pods round 2, the current COIN_PAY)
- 20 min a day: stage 20 day 4, stage 40 day 23, stage 60 day 51 (7.3 weeks). An hour a
  day: day 15 / day 33. Careless: day 56.
- Coins per won fight (20 min): s5 366, s15 904, s30 970, s45 1,169, s60 2,437.
- Fights per hero level: 1.8 / 2.0 / 4.5 / 7.0 / 5.4.
- Crystals: day 1 = 60 (20 min), 132 (hour); day 30 = 1,403 / 1,466. Steady day 34.
- Kit on arrival: s40 day 23 Lv30 Epic, weapon 14; s50 day 35 Lv35 Epic, weapon 16;
  s60 day 51 Lv39, weapon 18, base 8s.
- "No fight was re-run with the new dial."
- REVIEW-materials (2026-12-02): stage-60 days unchanged (51 / 32 / 13).
- 2026-12-02 REVIEW-economy-2 (49 days, economy_check, salvage inside the dial): stage 60
  on day 49 (light, 7.0 weeks), 31 (regular), 13 (heavy), 13 (skilled), 56 (careless),
  35 (fights only), 31 (never finds trials). Won fight at s40 / s50 / s60 (light): 994 /
  1,392 / 2,312 coins (boss stages pay a little less, the stages between a little more).
  Crystals 33.3 a day without the event, 52.8 with it; daily quests 14.6 of it.
- 2026-12-02 REVIEW-economy-3 (after buildings round 2 and difficulty round 2; fight pay
  re-measured, boss trophies now paid in the model; no game dial changed): stage 60 on day
  43 (light, 6.1 weeks), 26 (regular), 11 (heavy), 11 (skilled), 28 (careless), 28 (fights
  only), 24 (never finds trials). The speed-up is the building round (Armory late levels,
  Lab weights) counted as damage: with those dials at the old lines it is day 50 / 29 / 49.
  The new fight table moved it one day. Judged by hero + weapon + buildings alone (as if
  Lab, Chart and mastery did nothing in a fight): day 68 / 38 / 53. Epic pods 2.3 a week
  (light; boss trophies counted now), all earned. Day one 88 crystals (target 60).
- 2026-12-02 REVIEW-economy-3 round 2 (after its review): the fight table re-measured with
  12 fights at every row and LOST fights counted (a first clear pays for its lost tries in
  time and power). Stage 60 on day 44 (light, 6.3 weeks), 25 (regular), 11 (heavy), 13
  (skilled), 28 (careless), 29 (fights only), 25 (never finds trials). With the win shares
  of balance_sim's econ kit (no Lab, Chart, mastery): light 45. Day one 73 crystals (Enemy
  Hunter Silver moved to 3,000 kills: the extra bugs had brought it to day one). Income
  what-if at stages 30-55: x0.85 -> day 45, x0.75 -> day 48.
- KNOWN MISS, day one: 73 crystals against the 60 target (it was 73 before difficulty
  round 2 too). Day one is 30 trophies (Bronze cups), 20 career, 15 star chests, 5 daily
  challenge, 3 daily quests. Not cut: Rudy's call (the cups are the first thing a new
  player claims).

**Open questions**
- RUDY'S DECISION (2026-12-02, REVIEW-economy-3): the model's light player now clears
  stage 60 in 6.3 weeks (day 44), not 7 (day 49). The move comes from how the model values
  the building round-2 dials (Base.LATE_K, Research.LEVEL_W) as damage; a fight with the
  economy player's real Lab, Chart and mastery has not been played (balance_sim cannot
  yet). Income barely moves it (x0.75 at stages 30-55 only gets day 48), and the same
  kit without Lab/Chart/mastery loses 50-60 (balance_sim econ kit: 3/12, 0/12, 1/12).
  Options: (a) accept about 6.3 weeks; (b) cut income at 30-55 by a quarter for about
  7 weeks; (c) wait for balance_sim to play the full economy kit, then decide. NOT accepted
  yet: do not read 6.3 weeks as the target.
- Known open 1: match economy and difficulty at stages 45-60 (more income, or easier
  stages, or cheaper weapon levels). Rudy wants to play a test run first.
- ~~DAILY_COUNT 8 and the reward cut came after the 34-a-day model.~~ Re-measured
  2026-12-02: 33.3 a day without the event (the model's 34).

---

### 3.9 Store and Supply Pods

Files: store.gd, deals.gd, stage_offers.gd, materials.gd, parts.gd, chest_reveal.gd.

**Pods**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| KEY_CHESTS.u | store.gd | key_u or 40 cr; free every 24 h | Uncommon Pod | - |
| u.rolls | store.gd | 45% 600c, 22% 6 alloy, 15% 2 cell, 12% barrel+rotor, 6% 3 cell | Main prize (no crystals) | flat |
| KEY_CHESTS.e | store.gd | key_e ONLY (crystals 0; was 120 cr, 2026-12-02); no free open | Epic Pod, earned only | - |
| e.rolls | store.gd | 32% 2500c, 24% 5 cell, 16% core, 16% ess, 12% 80 cr | Main prize | flat |
| KEY_CHESTS.l | store.gd | 300 cr only | Legendary Pod | - |
| l.rolls | store.gd | 38% 6000c+2 core, 30% 3 ess, 22% 7000c, 10% 400 cr | Main prize | flat |
| POD_COUNTER | store.gd | u 50, e 30 | Every Nth open pays the bonus find | opens |
| POD_LUCKY | store.gd | u 0.02, e 0.01 | Random bonus find | flat |
| Buy 10 | store.gd | price x 9 | 10% off for ten | - |

Bonus finds: Uncommon = key_e + core + ess + 3,600c. Epic = 3 core + 3 ess + 7,000c + 150 cr.

**Crystal shop and deals**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| OFFERS | store.gd | 600c / 30 cr; 2000c / 90 cr | Coins for crystals (20-22 c a cr) | - |
| COIN_CR | deals.gd | 20 | THE price table: a crystal = 20 coins everywhere (2026-12-02) | - |
| SHARD_CR / XP_CR | deals.gd | 6 / 0.2 | A hero shard / a Season XP point in crystals | - |
| worth() | deals.gd | coins/20 + Parts/Materials crystals + shards x6 + XP x0.2 | What any bundle is worth; deals and stage offers are priced off it (smoke checks) | - |
| Speed Pack | store.gd | 300 cr once (also $2.99) | x2 game speed | - |
| Parts.KINDS | parts.gd | alloy 2, cell 6, core 15 cr | Unit crystal price | - |
| key prices | materials.gd | key_u 40 cr (key_e 120 = its worth; NOT sold) | Keycards for crystals | - |
| KEY_DEALS | store.gd | empty: no keycard sold (was key_u x1, x3, x5; before that x1, key_e x1, x5) | Store keycards; the Keycards sub-tab is gone, the big square sells the planet essence | - |
| PACKS_FREE | store.gd | daily 300c+3 alloy; weekly 3 cell+2 key_u; monthly 20 cr+core+ess | Free packs (weekly/monthly after s10) | - |
| DEALS_FROM | deals.gd | 6 | Today's Deals open | - |
| deals pool / OFF | deals.gd | 9 deals at worth x0.66, rounded down to 5 cr / 50c (34-44% off) | 2 crystal + 1 coin deal a day (was key_e 80 cr, 3 cores 70, 6000c 45) | - |
| stage offer / OFF | stage_offers.gd | 600k + 800(2+k/3) c + shards 8+2k + cells 2k + cores k/3 (the key_u were turned into coins 2026-12-02 round 3); worth x0.5 | Every 5th stage, once: 85 cr (s5) ... 495 cr (s60) (was 1500k c + key_e k/2, 60+30k cr) | stage |
| PACKS | store.gd | 60/$0.99, 330/$4.99, 720/$9.99, 1600/$19.99, 4500/$49.99 | Real money: 61-90 cr a dollar, rising with size (was 81/60/65/70/64) | - |
| REAL_MONEY | store.gd | false | Real-money packs hidden | - |

**Where Keycards come from**: first clear of boss stages (key_e on 10s, key_u on 5s),
Elite (real chance 9.75%), Horde and Boss Rush milestones (first time only; the Horde key
every run was removed 2026-12-02), daily quests, the FREE daily spin (key_u x1 and x3; a
paid spin never lands on a key), event track and shop, season free track (key_u, key_e at
tier 30), star chests, 30-day gift, the free weekly pack, Expedition prizes, Forge (5 key_u
+ 1,500c = 1 key_e), the Epic find of a Keycard-opened Uncommon Pod. **No Keycard of either
kind is sold** (2026-12-02 round 3): not in the Store, deals, stage offers, season premium or
paid spins, and the Epic find of an Uncommon Pod opened with crystals holds a Void Core in
place of its Epic Keycard. So the Forge path (5 key_u -> key_e) only ever eats earned keys.
smoke checks every shop and both pod paths.

**Connects to**
- Fed by: keycards and crystals from almost everything; the selected stage sets the
  pod's essence.
- Feeds: coins, parts, materials, essences, shards; the Uncommon counter feeds key_e.

**Measured now** (2026-12-02 REVIEW-pods, model economy_check.gd)
- Uncommon pods 2.6 a day (20 min), 3.0 (hour). Epic pods 1.9 / 2.8 a week.
- Epic find about every two weeks; Legendary find about every three months.
- Crystals back per crystal-bought pod: Uncommon now 0, Epic 15 of 120, Legendary 40 of
  300. Smoke fails at 35%+.
- Rarity steps (20 min): Rare about day 2, Epic day 6, Legendary day 12.
- 2026-12-02 REVIEW-economy-2 (49 days): Epic pods a week light 1.7, regular 2.0, heavy
  3.0, skilled 1.9 (before 1.8 / 2.3 / 3.1 / 1.9); Uncommon 3.2-3.7 a day. The Epic Pod
  is opened by Keycard only (its 15-crystal average payback is now measured against the
  key's 120 worth).

**Open questions**
- ~~T11 says Epic pods are earned only, but key_e can be bought~~ Removed 2026-12-02
  (REVIEW-economy-2). Left: the Forge recipe 5 key_u -> key_e with Store key_u (200 cr +
  1,500c). Close it in materials.gd if Rudy wants it airtight.
- Legendary find every 30 Epic opens: "on the long side" (reviewer).

---

### 3.10 Modes

Files: runs.gd, route_cards.gd, horde.gd, bossrush.gd, promotion.gd, events.gd,
bounties.gd, unlocks.gd.

**When things open (stage to clear)**: ability 0 · AUTO 3 · base 5 · patrol 6 · bounties 6
· pulse 7 · Today's Mission 7 · season 8 · Forge 8 · trials card 9 · twists 10/11 · Horde
12 · Research 12 · Expedition 15 · Event 18 · Boss Rush 21 · Elite 25 (+ pilot Lv.10) ·
drone pilot Lv.8.

**Expedition**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| RUN_FROM | runs.gd | 15 | Mode opens | - |
| OPEN_AT | runs.gd | 16,20,24,27,31,35,38,42,46,50,54,58 | Stage needed for expedition n | expedition |
| LIVES | runs.gd | 3 | Lives an attempt | - |
| LIFE_MEND / LIFE_EASE | runs.gd | 0.5 / 0.8 | Lost life lifts to 50%; bugs x0.8 per life lost | lives |
| DIFF | runs.gd | 11,15,19,20,23,26,27,29,30,32,33,34 | Campaign stage each expedition borrows | expedition |
| RUN_HP / STEP_HP | runs.gd | 0.6 / 0.12 | Base ease; +12% per row | row |
| STAGE_UPS | runs.gd | table per expedition | Health per board vs board 1 | board |
| EXP_HP / EXP_LATE | runs.gd | 0.06 / 0.4 from 8 | Health per expedition | expedition |
| ELITE_HP / CHAMP_HP | runs.gd | 1.5 / 2.0 | Elite x1.5, champion x3.0 | - |
| RAGE_CHANCE | runs.gd | 0.35 + 0.03/exp, max 0.6, from 5 | Enraged pack chance | expedition |
| HIT_STEPS | runs.gd | 0,0,0,0.15, then 0.45 | Hits grow per board | board |
| PRIZE_CRYSTALS | runs.gd | 10 ... 40 (275 total) | First-clear crystals | expedition |
| RATE/CRIT/DR/ULT caps | route_cards.gd | 3.0 / 0.6 / 0.6 / 0.4 | Expedition card caps | - |

**Horde and Boss Rush**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| HORDE_FROM | modes.gd | 12 | Horde opens | - |
| HP_STEP / HP_LATE | horde.gd | 0.05 / 1.10 from wave 8 | Bug health per wave | wave |
| COUNT_STEP / MAX | horde.gd | 0.03 / 3.0 | More bugs per wave | wave |
| BOSS_EVERY | horde.gd | 10 | Boss every 10th wave | wave |
| MILE | horde.gd | 5 | Crystals 5+5(m/5) and a key_u per milestone, once | wave |
| horde run drop | battle.gd | barrel + rotor per 10 waves (key_u removed 2026-12-02) | Every run, won or lost | wave |
| RUSH_FROM | bossrush.gd | 21 | Boss Rush opens | - |
| RUSH_HP / STEP / LATE | bossrush.gd | 0.9 / 0.2 / 1.22 from round 12 | Boss health per round | round |
| ROUND_SHARE | bossrush.gd | 0.6 x the stage's kill-coin floor x COIN_PAY, the best of it over stages 21..yours (never less later) | Coins a round: 143 (s21-29), 155 (s30-44), 161 (s45-60); a 27-round run 3,861-4,347, more than one s60 campaign win (2,312). Was COINS 200 flat, undialled | round, stage |

**Promotion, Mission, Event, Bounties**

| Dial | File | Value | What it does | Scales by |
|---|---|---|---|---|
| PER_RANK | promotion.gd | 0.06 | +6% damage and base per rank (max +60%) | rank |
| rank trials | promotion.gd | 10 ranks, health x1.3-1.95, bugs x1.3 (ranks 1-2), 1.7-2.8 (3-10) | Trial difficulty | rank |
| ETRIAL_HP / ETRIAL_COUNT | promotion.gd | 1.2-1.6 / 1.2,1.2,1.2,2.4,2.6 | Element trials at 10-50 | step |
| ETRIAL_SHARDS | promotion.gd | 10, 15, 20, 30, 40 | Element trial shards | step |
| DAILY_HP | promotion.gd | 1.15 | Today's Mission bug health | - |
| EVENT_HP | events.gd | 1.1 | Weekly event bug health | - |
| EVENT_WIN | events.gd | 20 points (+5, +5) | Points a win | - |
| TRACK | events.gd | 10 steps to 400 points | Week: 2,500c, 5 key_u, 80 cr, key_e | week |
| GLASS_HP | bounties.gd | 0.6 | Glass Hero bounty | - |
| bounty reward | bounties.gd | essence, barrels, 5+2a cr | Once per stage | planet |

**Connects to**
- Fed by: stage_unlocked (opens everything, sets fight stages), pilot level (ranks),
  StageData waves and health, battle boss dials, the campaign cards (Expedition).
- Feeds: crystals, keycards, materials, shards, permanent rank power.

**Measured now**
- 2026-12-02 REVIEW-expedition-retune: wins with the "waits for his stage" kit,
  expeditions 1-12: 94, 94, 94, 81, 75, 75, 69, 62, 56, 69, 56, 31%. Expedition 12 "a coin
  toss weighted against him". Then OPEN_AT was added (day-by-day player hit a wall).
- 2026-11-30 REVIEW-modes-jobs: Horde 6.9 / 9.2 / 12.4 min at stage-20/40/60 kits. Boss
  Rush 11.9 min / 27 rounds. Mission won 249 of 252. Anomaly weeks on AUTO 9 of 36.
- 2026-12-02 difficulty pass 2 round 2 (the campaign dials HP_A/HP_B, FAMILY_COUNT, crowd,
  HIT_HERO_STAGE are shared): expedition_sim 1-4 (4 attempts each, human, fair kit) with the
  new dials won 16 of 16, with the old dials 15 of 16; lives lost 4 against 2 (noise); ends
  of fights about the same. Promotion trials (rank index 2 and 5, 8 fights): 8/8 both ways,
  lowest shield 43% / 80% new against 20% / 60% old: a little easier. Element trials, the
  daily and events were not measured (no sim for them).
- 2026-12-02 REVIEW-modes-2 (after difficulty pass 2, then re-tuned; human, Rook): expeditions
  1-12 at their OPEN_AT kits won 7, 7, 8, 7 / 13 of 16 / 7, 7, 6 of 8 / 13, 13, 10, 8 of 16
  (88% early, 50% at 12). Horde (expect kit) waves 26 / 30 / 29 / 36 / 34 at stages 20-60,
  6.5 to 9 min (was 16-20 waves, 4-5.5 min after pass 2). Boss Rush 22-26 rounds, 7-11 min.
  Rank trials, expected kit 79 of 80, economy kit 25 of 30 (losses at ranks 5-9). Element
  trials 4-5 8/8 with the lowest shield 31-45% (was 65-73%). Mission 126 of 126. The modes
  have NO campaign crowd (battle _crowd), so bug health barely moves them; bug numbers do.
- Never measured: the coin balance of Horde, Boss Rush, Elite and the Expedition.

**Open questions**
- Horde (2026-12-02 modes re-check): runs 6.5-9 min, short of the 9.2 / 12.4 min targets at stage-40 / 60 kits;
  accept, or measure 0.04 / 1.12 / 0.025 from 10 with more runs? Its new milestone rewards (+105 crystals,
  3 key_u, maybe 1 key_e) are not in economy_check yet.
- Expedition 12: DIFF[11] 34 -> 33 no longer needed (2026-12-02 modes re-check: 12 won 8 of 16 after EXP_LATE 0.4).
- The Capacitor field work still cuts Pulse and ability waits 15%, against the 2026-12-02
  "no cooldown card" decision. Does it count?
- Expeditions re-measured after the evolution rule and difficulty pass 2 (REVIEW-modes-2.md).

---

### 3.11 Unlock pacing

Files: unlocks.gd (the table, `next_up`), goals.gd. Rudy 2026-12-02: never everything at once, never
20 hours of nothing. Locked things are hidden; one "Next" card names the next one (Home and its page).
"Stage" = the stage you clear. Only the rows marked * moved; the rest are other files' own numbers.

| Stage | Opens | Was |
|---|---|---|
| 3 | AUTO, Repeat quests | same |
| 4 | Daily Spin, Patrol * | Daily Spin |
| 5 (boss) | The Base: pod 2, Shield Generator, Repair Bay; first stage offer | same |
| 6 | Elements, Bounties, Hero contracts, Deals | + Patrol |
| 7 | Core Pulse, Today's Mission | same |
| 8 | Season Pass, Armory, Uncommon chips | + Forge |
| 9 | Trials and Promotion | same |
| 10 (boss) | Second hero, planet 2, pod 3, Med Bay, twists, speed x1.5, Weekly and Monthly packs | same |
| 11 | Forge * | nothing |
| 12 | Horde, Research Lab, Hull Plating | + Loadouts |
| 13 | Loadouts * | nothing |
| 14 | Hangar | same |
| 15 (boss) | Expedition | same |
| 16 | Reactor | same |
| 18 | Weekly event, pod 4 | same |
| 19 | Expedition 2 | same |
| 20 (boss) | Planet 3, Radar, Epic chips | same |
| 21 | Boss Rush | same |
| 23 | Expedition 3 | same |
| 25 (boss) | Elite (Modes and the Home switch *), Refinery | Home switch at pilot Lv.10 |
| 26, 30, 34, 37, 41, 45, 49, 53, 57 | Expeditions 4-12 | same |
| 30, 40, 50 (bosses) | Planets 4, 5, 6 (50: Mythic chips) | same |
| 35 | Legendary chips | same |
| pilot Lv.8 | Drone (about stage 7-12) | same |

Late game the Next card never points more than four stages ahead. Anything already open on a
save stays open (save "unlocks_kept"); a mode already played stays.

---

## 4. Known problems

Most important first. "Fix" means a suggestion, not a decision.

1. **Stages 45-60 are too hard for the kit the economy delivers. STILL OPEN.** Eased for the
   EXPECTED kit only (REVIEW-difficulty-2): by hand stages 45/50/55/60 won 18/22/20/19 of 24.
   The ECONOMY kit (SIM_KIT=econ, Rook, by hand, 16 fights, after pass 2 round 2) still loses:
   stages 40/45/50/55/60 won 9/6/4/3/1 of 16, the shield at 0-1% from stage 50, hero health
   about 82% (the base falls in the waves, not to the boss). The fix is the economy (more
   kit by stage 45) or a gentler late crowd, not the boss dials.
   2026-12-02 REVIEW-economy-3: the ECON table (balance_sim) is NOT what the economy model's
   20-minute player holds. He arrives at 50 with Lv.33 / weapon 15 / buildings 7 PLUS 16 Star
   Chart talents, 32 Lab levels and weapon mastery: his kit number 7.34 is level with the
   expected kit (7.02), but only 5.77 of it is hero + weapon + buildings (ECON kit 6.14).
   balance_sim never gives a kit the Lab, Chart or mastery, so nobody has measured whether
   he really wins 45-60. Next step: SIM_KIT=econ with his research, talents and mastery.
2. **The evolution rule broke stages 10+ and the current mix was never measured.** Under
   main + partner, 0.3-1 evolutions a fight (was 4-6). The gentle start, five levels per
   card and MAIN_TOP 3 were built after the last numbers. Rudy's open decision.
3. **Most balance numbers predate the 2026-12-02 changes.** Difficulty-final came before
   one family a planet, FAMILY_COUNT, the gentle start, the wave timer and brains.
   REVIEW-elements is at x1.35 / x0.75. Expeditions predate the evolution rule. The daily
   quest change came after the crystal model. Re-measure everything together.
4. **"Toys" lose to weapon-first late (buildings: half fixed 2026-12-02).** Late building
   levels now give more (LATE_K), the drone's shot follows the weapon level and its late
   levels and stars weigh more, the lab's Lv.3-5 weigh more (REVIEW-buildings-2). Measured:
   (round 2, 16 fights a cell before and after, stages 20/35/50) weapon-first 15/48, base-first
   15/48 (was 8/48), drone-and-weapon 15/48 (was 8/48), balanced 22/48 (was 26/48). Base-first
   still 0/16 at stage 50
   (no Epic ascend): unproven late. Toys NOT fixed: 4/48 (was 7/48). Noise is about 6 in 48.
5. ~~**Hero hits grow x4.19 by stage 60**~~ FIXED 2026-12-02: HIT_HERO_STAGE 0.01 (x1.54 at 60);
   lowest hero health at stage 60 by hand 9% -> 61%.
6. ~~**The crowd never reaches full strength from stage 10 on.**~~ FIXED 2026-12-02: GENTLE_STEP
   0.1, full from wave 10 (an 11-wave stage reaches 0.96 in its last wave). Paid for with
   CROWD_HP 0.7, CROWD_PACE 1.6, HP_A 1.05, HP_B 1.03 (REVIEW-difficulty-2).
7. **"Under-levelled AUTO must not win stage 20" is NOT met (round 2: about as before).** After
   pass 2 round 1 it won 15 of 32 (was 2 of 16). Round 2 (stage 20 boss hp 0.65 -> 0.85, AUTO
   misses 45% of its decisions, was 30%) brought it to 5 of 32 (16%); on-level AUTO 4-19 of
   16-32 (25-59%), by hand 15 of 24. Zero needs the decision below. Cause
   unchanged: "8 stages under" at 20 is hero Lv.20, weapon 8, buildings 2/2/1 against Lv.20,
   weapon 9, 3/3/3 + Med Bay 1. AUTO_FIRE 0.70 did not help (9 of 16). Needs a decision (a real
   gap in the kit, or a different test), not a dial. FIXED 2026-12-02: AUTO now sees the
   Monolith's crescent as a 150 px bar and its look-ahead uses the real slide (420 x build).
8. ~~**Epic Keycards can be bought with crystals**~~ FIXED 2026-12-02 (REVIEW-economy-2):
   no deal, Store tile, stage offer, premium tier, paid spin or crystal open of the Epic
   Pod sells one; smoke checks every shop. The Forge path (5 bought key_u -> key_e) closed
   2026-12-02 round 3: no Keycard of either kind is sold, paid spins skip the key wedges, and
   a crystal-opened Uncommon Pod's Epic find holds a Void Core in place of the Epic Keycard.
9. ~~**Coins leak past the income dial.**~~ FIXED 2026-12-02: the Salvage card multiplies
   (+15% a level, +85% at most, at every stage); salvage drops and Boss Rush rounds go
   through COIN_PAY (rows raised so a won fight pays what it did); Horde keys only from its
   milestones. Round 3: Patrol's salvage piles go through the dial too, and a Boss Rush
   round never pays less at a later stage.
10. ~~**Shop prices disagree.**~~ FIXED 2026-12-02: one price table (Deals.COIN_CR 20,
    Deals.worth): deals 34-44% off their worth, stage offers 50%, the Store at worth,
    real-money packs 61-90 crystals a dollar rising with size. Smoke checks the rule.
11. ~~**Star Chart price jumps**~~ NOT A BUG (checked 2026-12-02): talents.gd has always
    divided by 10.0; star 9 costs 5,130, star 10 6,000. Smoke now checks the curve.
12. **Main and heavy weapons gain 35-44% fire rate by Lv.30; sidearm and twin gain none.**
    Nyx's burst gets it as a side effect of her row.
13. **Shard supply vs demand** (eased 2026-12-02): star 10 now asks 1,410 (was 1,710; +80
    for the ability). Measured: the hero you play is never shard-bound (boss and Elite wins
    on his planets repeat; 686 spare Rook shards on day 49). A second hero has about 415
    from finite sources plus 30 a week from the event store: his red stars are months away.
14. **No floor on the ability wait;** hit recovery has no cap (Tundra Lv.100: 4.3 s
13. **Shard supply vs demand:** a grade-1 hero needs 1,710 shards for star 10 (+80 for
    the ability); finite sources give about 300. Not measured.
14. **No floor on the ability wait** (buildings + lab now floored at half, ABILITY_FLOOR; hero steps, cards, modes still not); hit recovery has no cap (Tundra Lv.100: 4.3 s
    invulnerable after a hit).
15. **Starfall's Nova clears the screen 20 s into every fight** (first charge not scaled
    by NOVA_WAIT_K 2.2). Theme pulses, slot-1 shapes and building evolutions are all
    "first guesses", never balanced. Med Bay heal cap 0.2 is passed by Lifeline (30%).
16. ~~**BOSS_CURVE dips after stage 40**~~ FIXED 2026-12-02: BOSS_TUNE hp 60 1.15, 50 0.75; the
    stage 60 boss now has 2.1x the stage 50 boss's health (was 1.2x).
17. **Stale player text:** the hold text says "every third hero card earns an evolution";
    several card descriptions (nyx_mark, salvage, core_overload, frost_freeze, second_wind,
    mirror_shell) do not match the code.
18. **Hive pickers and other early habits barely appear** (Hive bugs exist only to stage
    14; pickers from 11). MIX_ALL_FROM 60 endgame branch is dead.
19. **Fight-screen text** still drawn: "TRAUMA WARD +N", "EMERGENCY SHIELD", "SHIELD +N",
    healing "+N" (T18).
20. **Dead dials to clear out:** GRADES mult, TIER_BONUS, ROSTER "stage", PER_LEVEL
    auto_fire, HIT_BASE_STAGE, EVO_EVERY, _evo_due path, railgun / laser_rifle rows, store
    CHESTS, Expedition ROUTE_* and others. They mislead anyone reading the code.
21. **Hero spread at stage 60 (narrowed 2026-12-02, review fixes 12-03, REVIEW-heroes-balance.md).** Expected
    kit, by hand: the middle hero wins 83% (was 46%) and kills the boss in 144 s; eight of twelve within 20%
    of that. Ember is the one clearly below (38-50% over two sets of 48), Blaze 62%; Patch, Hollow 100%.
    Boss time 110 s (Orbit) to 240 s (Tundra, 48 fights). Orbit about 60% at stage 15 (no crowd help
    before Lv.10). Rook is not changed (the anchor of the difficulty dials), but he read 65% at stage 30
    over 48 fights against 20 of 24 in REVIEW-difficulty-2. Re-measure problem 1 with a mix of heroes.
    AUTO not measured per hero.

---

## 5. Change log

One row per dial change. Fill "measured result" after the re-measure.

| Date | Dial (file) | Old | New | Why | Measured result |
|---|---|---|---|---|---|
| | | | | | |
| 2026-12-02 | KEY_CHESTS.e.crystals (store.gd) | 120 | 0 (Keycard only) | Epic pods earned only (T11) | Epic pods a week: light 1.8 -> 1.7, regular 2.3 -> 2.0 (the spin's key_e left too) |
| 2026-12-02 | KEY_DEALS (store.gd) | key_u 1, key_e 1, key_u 5 | key_u 1, 3, 5 | Epic earned only | smoke: no shop sells key_e |
| 2026-12-02 | Deals.POOL (deals.gd) | key_e 80 cr; 3 cores 70; 6,000c 45 cr; ... | no key_e (8 cells 30 cr); every row worth x0.66 by COIN_CR 20 | One price table | deals 37-44% off their worth |
| 2026-12-02 | StageOffers.offer (stage_offers.gd) | 1500k c + key_e k/2, cost 60+30k ("was" x3) | 600k c + cells 2k, cost worth x0.5 | Epic earned only; late offers were ~20% of worth | s5 85 cr (worth 170) ... s60 495 (worth 996); all 12 = 3,445 cr (was 3,060) |
| 2026-12-02 | Season premium tiers 5..30 (season.gd) | key_e 1 (x5), key_e 2 at 30 | key_u 3 (x5), key_u 6 at 30 | Premium is bought with crystals | - |
| 2026-12-02 | Spin.SEGMENTS (spin.gd) | key_e 1 (w 3) | key_u 3 (w 3) | Paid spins sold a key_e chance | a paid spin worth 29.5 cr for 30 |
| 2026-12-02 | PACKS (store.gd, real money, hidden) | 80/300/650/1400/3200 | 60/330/720/1600/4500 | "Best value" was not the best rate | 61/66/72/80/90 cr a dollar |
| 2026-12-02 | Salvage card (battle.gd) | _coin_mult += 0.15/0.25 | x(1+total)/(1+before) | Was +150% at stage 60 | +85% at most, every stage |
| 2026-12-02 | salvage drop coins (battle.gd, StageData.salvage_coins) | DROP_COINS flat | x COIN_PAY | Leak past the dial | stage 60 Legendary 3,500 -> 735 |
| 2026-12-02 | COIN_PAY (stage_data.gd) | 8:1, 20:.5, 30:.3, 40:.25, 41-45:.42, 46-55:.25, 60:.17 | 8:1, 20:.54, 30:.335, 40:.305, 41-45:.48, 46:.29, 55:.31, 56:.255, 60:.21 | Keep a won fight's pay with salvage inside the dial | planets within 4%; stage 60 day: light 51 -> 49, regular 31 -> 31, heavy 13 -> 13, careless 57 -> 56 |
| 2026-12-02 | BossRush COINS -> ROUND_SHARE (bossrush.gd) | 200 a round flat | 0.6 x kill floor x COIN_PAY | Leak past the dial | 143 (s21) ... 93 (s60) a round; a 27-round run ~3,300 (was 5,400) |
| 2026-12-02 | Horde run drop (battle.gd) | key_u per 10 waves every run | none (milestones keep theirs) | A key every run, won or lost, was a farm | not measured (test players skip Horde) |
| 2026-12-02 | NEED.hero.shards (gates.gd) | ..., 300, 400, 500 (1,710) | ..., 250, 300, 350 (1,410) | Red stars a wall for a second hero | the played hero was never shard-bound |
| 2026-12-02 | KEY_DEALS (store.gd) round 3 | key_u 1, 3, 5 | none (Keycards sub-tab gone; the big square sells the planet essence) | 5 bought key_u + 1,500c at the Forge = an Epic Keycard for ~200 cr | smoke: no keycard sold anywhere |
| 2026-12-02 | Deals.POOL keys_u / key_coin (deals.gd) | 3 key_u 75 cr; 1 key_u 500c | 2 cores + 4 cells 35 cr (worth 54); 1 core 150c (worth 300) | Same Forge path | priced by the rule (worth x0.66) |
| 2026-12-02 | StageOffers.offer key_u (stage_offers.gd) | key_u 2+k/3 | +800 coins a key (2+k/3) | Same Forge path | worth and price follow (half off) |
| 2026-12-02 | Season premium keys (season.gd) | key_u 3 (x5), 2 (x6), 6 at 30 | coins 2,400 / 1,600 + 2 cells / 4,800 | Premium is bought with crystals | - |
| 2026-12-02 | Spin paid odds (spin.gd has_key / weight) | a paid spin could land on key_u 1 or 3 | a paid spin skips the key wedges (free spin unchanged) | Same Forge path | paid spin worth 24.8 cr for 30 (free 29.5); taking the keys off the FREE spin too cost the light player 2 days to stage 60 (51 -> 53), so it keeps them |
| 2026-12-02 | Uncommon Pod Epic find (store.gd chest_open_in) | key_e whatever paid for the open | crystal-opened: a Void Core in place of the key_e | A crystal open moved the counter to a key_e | smoke checks both paths |
| 2026-12-02 | Patrol salvage (patrol.gd) | GearData.drop_coins (undialled) | StageData.salvage_coins (x COIN_PAY) | The last coin path past the dial | Patrol an hour: s20 180 -> 160, s40 221 -> 127, s60 389 -> 134; stage 60 day: regular 31 -> 32, others unchanged |
| 2026-12-02 | BossRush.round_coins (bossrush.gd) | dialled rule, fell late (143 s21 -> 93 s60) | best of the rule over stages 21..yours | The mode got worse the further you got | 143 / 155 / 161 a round; a 27-round run at s60 4,347 (> a 2,312 campaign win) |
| 2026-12-02 | Base.amount / LATE_K (base.gd) | per x lv | per x (lv + 0.15·max(lv-4,0)²); Refinery stays straight | Late building levels cost cubically but gave a straight line; base-first lost to weapon-first (REVIEW-buildings-2) | Stages 20/35/50, same coins: base-first 4/24 before, 18/48 after; weapon-first 8/24, 17/48. Base-first still 0/16 at 50 |
| 2026-12-02 | DroneData.shot_base / WPN_FROM (drone_data.gd, battle.gd) | 0.8 flat | 0.8 x max((1+0.06·weapon lv)/1.3, 1) | The drone used the old pistol number at every stage | Toys drone share 5.5% -> 8.4% (with the two below) |
| 2026-12-02 | DroneData.level_mult / LATE_LEVEL (drone_data.gd) | 1 + 0.25(lv-1) | + 0.3·max(lv-6,0) | Late drone levels | as above |
| 2026-12-02 | DroneData.star_power / STAR_EXTRA (drone_data.gd) | Gates +8% a star | + 0.25 a star from the 3rd | Late drone stars cost 10,000s of coins for +8% | as above; toys 3/24 before, 3/48 after |
| 2026-12-02 | Research.LEVEL_W (research.gd) | 1,1,1,1,1 | 1,1,2,3,4 (Salvage stays 1 each) | Lab Lv.3-5 (4k-20k coins, 4-24 h) gave the same as Lv.1 | Not separable from the drone rows; balanced kit (no lab) 7/24 before, 24/48 after (noise and the building change) |
| 2026-12-02 | DroneData.star_power (drone_data.gd) | +0.25 a star from the 3rd, red stars too | gold stars 3-5 only | Review: a drone with 10 red stars was x3.92 (old x1.92) on top of the other drone boosts, unmeasured | Stage 60, expected kit, drone forced Lv.20 10 stars: 15/16 won (drone Lv.1: 12/16), drone 7.6% of all damage on average, 19.8% at most: never the main source |
| 2026-12-02 | Base.LINEAR (base.gd) | refinery | refinery, repair_bay, radar | Review: Repair Bay Lv.10 mended 23% (46% under half hull) a wave with no cap; the Radar warned 123% earlier | Repair Bay Lv.10 back to 15%, Radar +80% |
| 2026-12-02 | REPAIR_CAP (battle.gd, new) | none | 0.2 a wave (before the below-half perk) | Like the Med Bay's 0.2 cap: themes could push repair past it | in the round-2 sweep below |
| 2026-12-02 | ABILITY_FLOOR (battle.gd, new) | none | buildings + lab at most halve the ability wait | Reactor Lv.10 (/1.62) and lab Lv.5 (/1.33) together cut it to 46% | in the round-2 sweep below |
| 2026-12-02 | (round-2 sweep, all of the above) | - | - | REVIEW-buildings-2 round 2: same 16 fights a cell before (dials off: SIM_BLD_K=0 SIM_DRONE_FROM=99 SIM_DRONE_LATE=0 SIM_DRONE_STAR=0 SIM_LAB_W=1,1,1,1,1) and after, stages 20/35/50 | weapon 21/48 -> 15/48, base 8 -> 15, toys 7 -> 4, balanced 26 -> 22, drone+weapon (new SIM_BUILD=drone) 8 -> 15. Base-first and drone-first now level with weapon-first; toys unfixed; base-first 0/16 at 50 both times; the balanced kit is NOT eased (13/16 -> 12/16 at stage 50) |
| 2026-12-02 | HIT_HERO_STAGE (battle.gd; now a static var, SIM_HIT_HERO_STAGE) | 0.03 (x4.19 at s60) | 0.01 (x1.54 at s60) | T2: more enemies, not harder hits (problem 5) | REVIEW-difficulty-2, all rows below measured together: human 24 fights a stage, AUTO 16, Rook, SIM_KIT=expect. Lowest hero health at s60 9% -> 61%; no hero death at 60 (was 1 of 8) |
| 2026-12-02 | GENTLE_STEP (battle.gd) | 0.06 (never full on 11/13-wave stages) | 0.1 (full from wave 10) | Problem 6: the crowd never reached full strength | (with the rows below) human wins stages 10-60: 207/264 (78%), was 46/88 (52%) |
| 2026-12-02 | BOSS_FIRST_HP (battle.gd) | 2.75 | 1.4 | Stage 10 boss took 4 min, base fell in 7 of 8 | stage 10 by hand 1/8 -> 16/24, boss kill 246 s -> 130 s; AUTO 0/6 -> 9/16 |
| 2026-12-02 | BOSS_TUNE hp (battle.gd) | 20 1.35, 30 1.35, 40 1.0, 50 1.2, 60 1.0; 30 atk 1.5 | 20 0.65, 30 0.75, 40 0.65, 50 0.75, 60 1.15; 30 atk 1.3 | Boss walls (3-5 min bosses); problem 16 (60 weaker than 50) | boss kill s20 173 -> 88 s, s30 332 -> 106, s40 170 -> 112, s50 296 -> 134, s60 144 -> 135; by hand s20 2/8 -> 15/24, s30 0/8 -> 20/24, s50 4/8 -> 23/24, s60 7/8 -> 19/24 |
| 2026-12-02 | CROWD_HP (battle.gd) | 0.8 | 0.7 | Pay for the full ramp with weaker bugs, same count (T2) | in the sweep: CROWD_HP 0.7 alone +3 human wins of 144 (noise); together with the rows below the 25-45 stages went from ~50% to 67-88% |
| 2026-12-02 | CROWD_PACE (battle.gd) | 1.8 | 1.6 | Bunched arrivals broke the base in waves 6-10 | round K vs I (same otherwise): human 104 -> 118 of 144 |
| 2026-12-02 | HP_A / HP_B (stage_data.gd) | 1.06 / 1.035 | 1.05 / 1.03 | Base fell in the waves at 20-45 | hp_mult s30 6.18 -> 5.11, s60 17.34 -> 12.40 |
| 2026-12-02 | FAMILY_COUNT (stage_data.gd; now a static var, SIM_FAMILY_COUNT) | 1, 0.9, 0.85, 0.8, 0.8, 0.78 | 1, 0.85, 0.78, 0.68, 0.62, 0.78 | One family a planet made 25, 35, 40, 45 the hard stages (each planet's 5th stage also brings its new diver) | by hand s25 6/8 -> 21/24, s35 6/8 -> 16/24, s40 3/8 -> 18/24, s45 3/8 -> 18/24 |
| 2026-12-02 | CROWD_LATE (battle.gd) | 20 | 17 tried, kept 20 | Stages 50-60 won 92-96% by hand | 17 dropped stage 45 to 7 of 24; not taken |
| 2026-12-02 | AUTO_FIRE / AUTO_LATE (battle.gd) | 0.75 / 0.70 | unchanged | AUTO_LATE 0.75 made AUTO safer than by hand at 50 and 60 (T3); AUTO_FIRE 0.70 did not stop the under-levelled kit at 20 (9 of 16) | - |
| 2026-12-02 | AUTO dodge (battle.gd _ai_threat, _auto_pilot) | look-ahead at a flat 420 px/s; crescent seen as a point; a slide could overshoot (x build twice) | look-ahead and slide at 420 x build speed, no overshoot; the crescent is a 150 px bar | Problem 7 (AUTO rules) | AUTO wins 10-60: 20/66 (30%) -> 121/176 (69%) with all rows; by hand 80%. Under-levelled AUTO at 20: 2/16 -> 15/32 (T4 NOT met, see problem 7) |
| 2026-12-02 (round 2) | AI_MISS (battle.gd, new static var, SIM_AI_MISS; AI_BEAT 0.25 also a dial now) | 0.3 (a flat number) | 0.45 | T3: after the dodge fixes AUTO came level with the hand player (s15, s20, s35, s50) | stage 20, 32 fights a cell: on-level AUTO 24 -> 19 (boss 0.65), under-levelled AUTO 13 -> 6; campaign AUTO 5-60 (16 a stage) 137/192 (71%) -> 101/192 (53%), by hand 78% |
| 2026-12-02 (round 2) | BOSS_TUNE 20 hp (battle.gd) | 0.65 | 0.85 | T4 (under-levelled AUTO won 13-15 of 32) | under-levelled AUTO 5/32; by hand 27/32 (0.65) -> 24/32 (0.85) -> 15/24 in the final run; boss kill 89 -> 115-118 s |
| 2026-12-02 (round 2) | BOSS_TUNE 50 hp (battle.gd) | 0.75 | 1.15 | Stage 50 won 23-24 of 24 by hand; the 50 -> 60 boss step was 2.1x | 50 hp 0.95 / 1.15 / 1.3: by hand 24 / 23 / 21 of 24 (the boss is not where 50 is lost); final 22/24, boss kill 134 -> 186 s; step to 60 now 1.37x |
| 2026-12-02 (round 2) | FAMILY_COUNT Sentinel (stage_data.gd) | 0.78 | 0.9 | Stage 55 won 23-24 of 24 by hand | 0.85 / 0.9 / 0.95: stage 55 21 / 19 / 20 of 24, stage 60 21 / 18 / 18; final 55 20/24, 60 19-20/24 |
| 2026-12-02 (round 2) | AUTO_LATE (battle.gd) | 0.70 | 0.65 | T3 at stage 60: AUTO won 38 of 48, by hand 39 of 48 | AUTO at 60: 22 of 32 (69%); at 50 9/16, at 55 12/16 |
| 2026-12-02 (modes re-check) | EXP_LATE (runs.gd) | 0.25 | 0.4 | After difficulty pass 2 expeditions 9-12 were won 14, 12, 13, 10 of 16 (late not a real challenge) | REVIEW-modes-2, same seeds: 13, 13, 10, 8 of 16 |
| 2026-12-02 (modes re-check) | DIFF[4] (runs.gd) | 24 | 23 | The biggest step of the ladder (20 -> 24) | expedition 5: 12 -> 13 of 16 (noise-sized) |
| 2026-12-02 (modes re-check) | HP_STEP / HP_LATE / LATE_FROM / COUNT_STEP (horde.gd) | 0.08 / 1.18 / 6 / 0.05 | 0.05 / 1.10 / 8 / 0.03 | A run lasted 3.8-5.5 min (waves 16-20) after pass 2 | waves 26-36, 6.5-9 min at stage-20..60 kits; late targets still SHORT (stage-40 kit 6.8 vs 9.2 min, stage-60 kit 9.0 vs 12.4; open for Rudy); +105 crystals and 3 key_u (maybe a key_e at 40) of milestones, once a player, not yet in economy_check |
| 2026-12-02 (modes re-check) | RANKS count (promotion.gd) | 1.3, 1.3, 1.3, 1.3, 1.3, 1.35, 1.4, 1.45, 1.5, 1.6 | 1.3, 1.3, 1.7, 2.4, 2.4, 2.4, 2.0, 2.6, 2.7, 2.8 | Every rank won 4/4, shield mostly above half; health x2.4 changed nothing | expected kit 79/80 (lowest shield down on 3, 5, 6, 7), economy kit 25/30; fights up to 226 s (was 164) |
| 2026-12-02 (modes re-check) | ETRIAL_COUNT (promotion.gd; now one per step) | 1.2 | 1.2, 1.2, 1.2, 2.4, 2.6 | Steps 4-5 won 12/12 with the shield never below half | steps 4-5 8/8, lowest shield 45% / 31% |
| 2026-12-02 (heroes) | STEPS_BY_HERO "ion" sidearm Lv.5 (weapon_steps.gd) | crit +3% | crit +3% + shatter 3 (Prism early) | Rook lost half of stages 15/30 (8 fights) | Rook 15/30/45/60: 50/62/75/87% -> 88/100/100/100% (8 fights); 24 fights: 15 96%, 30 92%. TAKEN BACK 2026-12-03 (row below) |
| 2026-12-02 (heroes) | orbit passive far_sight (heroes.gd) | 0.20 | 0.30 | Orbit's crowd got through (stage 30 1 of 8) | with the two rows below: Orbit 62/12/87/31% -> 75/75/75/56% (8-16 fights); 24 fights: 15 50%, 30 54%, 60 54%, boss 73 s. TAKEN BACK 2026-12-03 |
| 2026-12-02 (heroes) | STEPS_BY_HERO orbit main Lv.5 (weapon_steps.gd) | crit +3% | crit +3%, atk +10% | same | (above). TAKEN BACK 2026-12-03 |
| 2026-12-02 (heroes) | FORMS orbit main splinter (weapon_steps.gd) | II 0, III 5 | II 3, III 8 | same | stage 30 1/8 -> 6/8 |
| 2026-12-02 (heroes) | BUILD_UP frost / inkwell / gizmo / void / mirage (weapon_steps.gd) | none | 0.012x100 / 0.01x80 / 0.06x16 / 0.04x16 / 0.03x20 (hold 0.6 / 0.6 / 1.6 / 1.6 / 1.0) | Stage 60 boss 237-356 s against a middle of ~150 | stage 60 boss: Frost 297 -> 148, Inkwell 277 -> 140, Patch 356 -> 194, Hollow 256 -> 182, Mirage 237 -> 148 s |
| 2026-12-02 (heroes) | inkwell passive arms (heroes.gd) | 0.25 | 0.40 | Inkwell won 18% at 60 | with build-up: 18% -> 75% |
| 2026-12-02 (heroes) | FORMS mirage sidearm III echo_dmg (weapon_steps.gd) | 0.4 | 0.7 | Mirage lost the stage 60 waves | with build-up: 43% -> 70% (24 fights; 0.55 gave 46%) |
| 2026-12-02 (heroes) | FORMS scavenger twin splash_share (weapon_steps.gd) | 0.35 | 0.30 | Sparks won 32 of 32 at 60 | 15 of 16 twice; boss unchanged (151 -> 161 s) |
| 2026-12-02 (heroes) | FORMS solar main burn_x (weapon_steps.gd) | 2.0 | 3.0 | Ember collapsed in the early stage 60 waves | NOT the cause of the 31% -> 54% read then: Afterburn replaced the stream's fire on every hit, so burn_x never reached a bug the stream hit (the 54% is noise; the same build read 50% over 48). Reaches bugs only since the fire rule (2026-12-03 rows); no lift measurable. leap_every 12 -> 8 -> 5 tried, no effect (Flashover was the only place burn_x worked), back to 12 |
| 2026-12-02 (heroes) | Firestorm burn (battle.gd _ability_effect) | boss 0.03, bug 0.14 | boss 0.01, bug 0.17 | Ember killed bosses in half the middle time | On a boss it lasted about 0.1 s (the next stream bolt put it out) until the fire rule; now it burns its 4-6 s. Ember's boss with all three rows: 75 -> 123 s at 60 (48 fights, before and after the fire rule) |
| 2026-12-02 (heroes) | Afterburn boss burn (battle.gd, Ember's card) | 0.01 | 0.004 | same | (above); since 2026-12-03 it adds to the stream's fire instead of replacing it |
| 2026-12-02 (heroes) | Roar boss burn (battle.gd _hk_ability) | 0.015 | 0.007 | Blaze stage 60 boss 59 s (0.4x the middle) | 59 -> 103 s, but only because every claw re-lit the boss at the Roar's rate for the rest of the fight (a permanent burn, not 4 s). With the fire rule (2026-12-03) the Roar burns its 4 s: boss 106 -> 138 s at 60 (48 fights), the middle is 144 s, so 0.007 was kept |
| 2026-12-02 (heroes) | blaze passive pride (heroes.gd) | 0.03 | 0.05 | Blaze lost the waves at 45/60 | 45: 100 -> 100%, 60: 50 -> 56% (within noise) |
| 2026-12-03 (hero review) | How fire burns (battle.gd _ignite / _ignite_under / _fire_out, every fire write) | each fire wrote its own way: most kept the hottest rate ever lit on the bug (never cleared), Afterburn and its spread, jump and burning ground replaced the fire (=) | the hottest fire burns its own time; a cooler one waits underneath on its own clock and carries on after; a fire that is out is out | Review of the hero pass: Afterburn put out Ember's hotter stream; Blaze's 4 s Roar stayed lit all fight | 48 fights at 60, before -> after: Ember 50% -> 38% (13+11 -> 9+9 of 24: noise), boss 123 -> 123 s; Blaze 54% -> 62%, boss 106 -> 138 s; Blaze 45 83% -> 83% (48), 30 100% -> 83% (24), boss 84 -> 110 s; Ember 30 100% -> 100%, 45 96% -> 92% (24) |
| 2026-12-03 (hero review) | stream burn_x (battle.gd, the stream's fire) | x burn_x on bugs and bosses | on bugs only (a boss keeps 0.4%) | Keep the pass's boss nerf now that Afterburn no longer pins a boss at 0.4% | (in the row above) |
| 2026-12-03 (hero review) | Afterburn spread / overcharged jump / burning ground on a boss (battle.gd) | 0.01 | 0.004 | Same as Afterburn itself on a boss | (in the row above) |
| 2026-12-03 (hero review) | STEPS_BY_HERO "ion" (weapon_steps.gd) | Lv.5 crit +3% + shatter 3 | removed (Rook uses STEPS.sidearm: crit +3%) | Rook is the anchor of every difficulty dial; the lift rested on 8 fights and put him at 92-96% (24) | Rook 15: 83% (48), 30: 65% (48); 45 and 60 as in REVIEW-difficulty-2 |
| 2026-12-03 (hero review) | orbit passive far_sight (heroes.gd) and Lv.5 step atk (weapon_steps.gd) | 0.30 and +10% | 0.20 and none | Plain damage hit bosses too; he was already the fastest boss killer (73 s at 60, middle 144) | with the row below |
| 2026-12-03 (hero review) | FORMS orbit main splinter (weapon_steps.gd) | II 3, III 8 | II 6, III 12 | His crowd help is the feathers only | 48 fights: without the lifts and with 3/8 stage 30 48%, 60 60%, boss 86 s; with 6/12 30 69%, 60 79%, boss 110 s (II 8 / III 12: 30 54% over 24). Stage 15 60% (48, nothing live before Lv.10), 45 88% (24) |
| 2026-12-03 (hero review) | (no dial) Tundra stage 60 re-run | | | The pass read 168 s then 249 s with nothing changed | 48 fights: 94%, boss 240 s (the slowest; his role, REVIEW question 1) |
| 2026-12-03 (gameplay polish, item 5) | Hero fire pace (battle.gd FIRE_CARRY, new switch; the sim's SIM_FIRE_CARRY=0 gives the old pace) | after a shot the timer was set to the full wait and the time past the shot was lost: a gun fired on whole frames only (frost rifle Lv.16 every 0.100 s at 30 fps, 0.083 s at 60; Lv.14 every 0.100 s at BOTH) | the time past the shot is carried (at most a frame): every gun fires at its own written pace at any frame rate and at x2 speed | A bug: the pace depended on the frame rate, weapon level and game speed (REVIEW-gameplay-polish.md item 5). No number changed | Sim at 30 fps, economy kit (SIM_KIT=econ), human, old -> new: Frost (fastest gun) stage 40 3/3 -> 3/3 (boss 245 -> 155 s), 50 1/3 -> 2/3, **60 3/9 -> 8/9**; Sparks (twins) 40 3/3 -> 3/3 (boss 259 -> 184 s), 50 2/3 -> 1/3, 60 1/3 -> 1/3; Rook 40 2/3 -> 2/3, 50 0/3 -> 1/3, 60 0/3 -> 1/3. AUTO 8 stages under (SIM_KIT=expect SIM_KIT_PLUS=-8) stage 20: 0/12 -> 2/12 (REVIEW-difficulty-final.md had 2/6 before). Hints only (3-12 fights a cell). Frost jumps clear at 60; Rudy 2026-12-03: KEEP as is (true pace everywhere; re-tune Frost only if his test run says so) |
| 2026-12-02 | (none: model only) economy_check MEASURED (tools/dev/economy_check.gd) | 30 Nov table (auto kit, 2 runs) | 2 Dec table (expected kit, human, 6 runs a stage; ECON_MEAS=old for the old one) | Difficulty round 2 changed fight length and bug counts (REVIEW-economy-3) | boss stages 30-40% longer, early stages 1.5-2x the bugs; light player stage 60 day 42 -> 43 |
| 2026-12-02 | (none: model only) boss trophy in economy_check | not paid | paid on the first clear of 10..60 (battle.gd boss_trophy_reward) | The model left out 340 crystals, 6 Epic Keycards and 6,000 coins | light stage 60 day 44 -> 42; Epic pods 1.7 -> 2.3 a week |
| 2026-12-02 (econ-3 round 2) | (none: model only) economy_check MEASURED (tools/dev/economy_check.gd) | 2 Dec table: won fights only, 6 a stage | MEASURED_1202B: expected kit, human, 12 fights at all 24 rows (288), won-fight averages PLUS the share won and a lost fight's length; a first clear is charged its lost tries (time and power, no pay). ECON_MEAS=won = the table before, ECON_MEAS=econ = win shares of SIM_KIT=econ, ECON_LOSS=0 = never lost | Review: the won-only table understated time where pace matters | light stage 60 day 43 -> 44 (lost tries 0.6 h in all); with the econ kit's win shares 45; regular 26 -> 25, heavy 11, skilled 12 -> 13, careless 26 -> 28 |
| 2026-12-02 (econ-3 round 2) | Enemy Hunter trophy tiers (progress.gd TROPHIES t_hunter) | 200 / 2,000 / 20,000 kills | 200 / 3,000 / 30,000 | Difficulty round 2 put 1.5-2x the bugs in early fights, so Silver (15 cr) fell on day one: day-one crystals 73 -> 88 | day one 88 -> 73 (light; the 15 crystals come on day 2 as before). Still above the 60 target, as it was before round 2 |
| 2026-12-02 (econ-3 round 2) | COIN_PAY 30-55 what-if (ECON_PAY, NOT applied) | as now | x0.85 / x0.75 at stages 30-55 | Would income bring the light player back to 7 weeks? | light stage 60 day 44 -> 45 (x0.85) / 48 (x0.75): the pace hardly moves with income; left for Rudy (Open questions 3.8) |
| 2026-12-04 (phone notes item 1) | Research.TIME_S (research.gd) | 1 min, 30 min, 4 h, 12 h, 24 h | 10 min, 2 h, 8 h, 16 h, 24 h (costs unchanged) | Rudy 2026-12-04: slower. He had tiers 1-2 of every branch done by about stage 15 | Not measured in a sim (no fight number changes; the tree only fills more slowly). A tier-1 rush is now 7 crystals (was 2) |
| 2026-12-04 | Research levels inside nodes (research.gd WAIT_S, node_levels, SPLIT_*; RESEARCH-TREE-PLAN.md section 13) | one step a node, wait by tier (TIME_S 10 min .. 24 h) | tier 1-3 steps 3 levels, tier 4-5 steps 2, root and keystones 1; waits per level 1 min (root) .. 48 h (cross keystones); gains and prices split 20/30/50 (small nodes 25/35/40) or 40/60, each level at least +0.5%, totals unchanged; each level started by hand, one bench | Rudy 2026-12-04: levels inside nodes (a 1-minute node then a 30-minute one was a shock). Tier 1 now about 1 h of lab time, tier 2 about 11 h, the whole tree 38.9 days (was 24.5) | economy_check (ECON_ONLY=regular), before -> after: stage 30 day 7 -> 8, stage 60 day 27 -> 28; after 30 days 31 nodes done -> 17 nodes done (53 of 131 levels); coins left 27.4k -> 13.8k (more coin goes into cheap early levels). No fight number changes; balance deferred to the big pass |
| 2026-12-04 (phone notes item 9) | Recruit Beacon odds (beacons.gd SINGLE / BONUS) | one open 40/30/20/8/2 (Common..Legendary); open-10 bonus Rare 60 / Epic 34 / Legendary 6 | one open 42/30/22/5/1; bonus 74/23/3; luck counter (25 Legendary shards) every 100 opens, was 50 (review: the counter paid 85-90% of Legendary shards, so the odds alone slowed Ember only 8-11%) | Rudy 2026-12-04: Legendary and the rarer heroes should be rarer | The odds screen reads the same tables. Average shards an open 6.7 -> 6.8. Legendary shards a 100 opens: singles 60 -> 30, with open-10s 64.8 -> 32.4 (half). First Legendary (HERO-PROGRESSION-PLAN.md section 8) about week 14 -> about week 22 (model, not simulated) |
| 2026-12-10 (decision 10.j, c6_quests) | The daily quest deal (progress.gd deal_daily, daily_chances) | 8 tasks drawn at random from the open pool: a day could hold "Destroy 40" beside "Destroy 120", "Clear 2 stages" beside "Clear 5" (54% of days on a rich save, 62% with the Base open and the Forge not) | one task a kind (kind = the counter): always one Destroy task and one Clear-stages task, leaning a little to the bigger (56-59%); a task that pays crystals keeps its old chance (8 in 14); the other single tasks 61% (was 57%). No reward amount, count or bonus changed. A new player's six tasks (four kinds) are dealt as before | Rudy 10 Dec, "Yes, all five" (AUDIT-au_store.md 5) | tools/dev/quests_deal_sim.gd, a full day's task rewards, 100,000 days, before -> after: rich coins 471.5 -> 471.2, pilot XP 333.9 -> 332.9 (-0.3%), crystals 4.59 -> 4.56; Base-open save coins 482.9 -> 483.1, XP 359.9 -> 357.7 (-0.6%), crystals 3.69 -> 3.69; early save 360 / 350 / 0 unchanged. Days with two of a kind: 54% / 62% -> 0 (early: every day, as before) |
| 2026-12-10 (review rv_c6_quests) | The daily quest deal, only the case no save has today (more than 8 tasks open but fewer than 8 kinds; progress.gd deal_from) | the extra tasks all came from the kind with the most tasks left (three of one kind, one of another) | the extra tasks go to the kind dealt least so far (two and two) | the task said "repeat as little as possible"; found by dealing made-up lists | No number moves for any save today. Re-measured by arithmetic (tools/dev/rv_quests_deal.gd): rich day coins 471.43 -> 471.43, crystals 4.57 -> 4.57, pilot XP 334.29 -> 332.86 (-0.43%, the builder's -0.3% carried luck); stage 7 coins 483.08 -> 483.08, crystals 3.69 -> 3.69, XP 360.00 -> 357.69 (-0.64%). Dealt over 300,000 days the OLD draw paid 4.59 crystals a day on a rich save (a hair over its arithmetic), the new one 4.57: about one crystal less in fifty days |
| 2026-12-10 (c1_weapon, decision 10.g) | Weapon shape levels (WeaponSteps.SHAPE_LEVELS / LEVELS_NOW, GearData.weapon_form; takes effect once chips.gd SLOT_LEVELS / OWN_LEVEL say 6 and 14: tools/dev/c1_weapon_chips.patch, chips.gd is held by another build) | shape II at weapon Lv.10, shape III at Lv.20; small perks at 5, 15, 25; capstone 30; own chip sockets at 10 / 20 / 30 | shape II at Lv.6, shape III at Lv.14; small perks at 10, 20, 25; capstone 30; own chip sockets at 6 / 14 / 30. No enemy, price or damage number touched | Rudy 10 Dec ("Yes, all five"): the regular player's weapon is Lv.8 at stage 20, 11 at 30, 18 at 60, so he saw one change in 60 stages and never the second | Regular kit, Rook, by hand / AUTO, wins before -> after: stage 10 13% -> 18% / 6% -> 4% (no real change, weapon Lv.4); 13 75% -> 67% / 67% -> 58% (none); 20 65% -> 61% / 15% -> 25%; 30 and 40 unchanged (92-100% / 83-92%); 50 79% -> 96% / 50% -> 98%; 60 50% -> 100% / 29% -> 100% (a walkover: reported, not retuned). Sparks / Frost / Hollow by hand at 20: 0 -> 29%, 0 -> 29%, 38% -> 79%; at 50 they won 96-100% already. Under-levelled AUTO at 20 (hero 14, weapon 6): 6% -> 6%. REVIEW-c1_weapon.md |
| 2026-12-10 (review of c1_weapon, decision 10.g) | No dial changed. One save step added: WeaponSteps.settle_fit / mark_fit (called from save_io.gd), once the shapes have moved | an old save's hand-filled weapon at Lv.14-19 kept shape II until FIT was tapped | it gets shape III once (chips kept; Lv.20+ and later choices left alone) | The task: "an existing save at Lv.14-19 simply has the new shape" | Re-measured, regular kit, before -> after (shapes 10/20 -> 6/14, still waiting for chips.gd). Rook by hand / AUTO: stage 10 17% -> 17% / 4% -> 8%; 13 75% -> 63% / 63% -> 58% (weapon Lv.4, no real change); 20 49% -> 61% / 10% -> 24% (with the builder's runs 57% -> 61% / 12% -> 24%); 30 96% -> 92% / 83% -> 79%; 40 100% -> 96% / 83% -> 83%; 50 78% -> 100% / 56% -> 100%; 60 29% -> 100% / 17% -> 100%. The other 17 heroes by hand: stage 20 23% -> 40%, stage 50 68% -> 75%; on AUTO at 20 12% -> 20%. Under-levelled AUTO at 20 (hero 14, weapon 6): Rook 17% -> 4%, Hollow 10% -> 31% (reported, not retuned). MODES OK 78/78 in both states. REVIEW-rv_c1_weapon.md |
