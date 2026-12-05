# Wave 1 of the new heroes: all six built (2026-12-05)

Rudy said yes to six new heroes (SETTLED-2026-12-05.md). All six are in the game's hero table with their menu
pictures and their whole kit: **Cinder, Tusk and Prism** (first builder, sections below) and **Arc, Solstice and
Berg** (second builder, last section).

Nobody can meet them yet, not even in Rudy's save, until Luna paints their fight pieces (the release switch).

## The release switch

- The six are in `Heroes.ROSTER`, so every lookup works. They are NOT in `Heroes.ORDER`, the list of twelve that
  every player list walks.
- `Heroes.released(id)`: a new hero is released the day `heroes/<id>/fight/body.png` exists AND his kit is built
  (`Heroes.KIT_DONE`). No code change is needed on that day.
- `Heroes.pool()` = the twelve + released new heroes. Used by: the beacon pools, the Marks shop, the Star Dust step,
  the collection book, quest counts, the 30-day track, goals, trials, the Looks store.
- `Heroes.list()` = the pool + (in DEV MODE only) the built new heroes. Used by the Heroes page roster and the
  elements chart.
- Hero quests: an unreleased hero has no ladder, and a dev-mode fight with him writes no tally into the save.
- A new hero picked in dev mode falls back to Rook as soon as dev mode is off (`Heroes.read`, `Arsenal.raw_selected`).
- The store achievement "Full Squadron" still asks for 12. A smoke check compares it with `Heroes.pool().size()`, so
  the day wave 1 is released smoke fails until its goal and text are raised. That is on purpose.

## The heroes

All numbers are first guesses set next to the hero of the same class they are most like. None is measured. Each
sits inside the twelve's weapon band (a smoke check makes sure of that) and no tougher than the toughest of the
twelve. The balance pass tunes them with everyone else.

| | Cinder | Tusk | Prism |
|---|---|---|---|
| Rarity, element | Common, Fire | Common, Ice | Epic, Laser |
| Role | Bomber | Brawler | Trickster |
| Build (size / speed / tough) | 0.95 / 1.0 / 1.0 | 1.08 / 0.95 / 1.15 | 0.9 / 1.1 / 0.85 |
| Weapon (class underneath) | Ember Mortar (heavy) | Tusk Blaster (sidearm) | Refractor (rifle class, fires bolts) |
| Shot | 2.2 a bomb every 0.62 s, blast 56 px at 75% | 1.05 every 0.3 s, reach 340 px, up to +50% within 140 px | 0.95 every 0.24 s, splits into 2 rays at 40% |
| Passive | Blasts reach +15% further | Enemies within 260 px take +12% | Slowed, burning or dazzled enemies take +12% |
| Ability | Carpet Bomb: 8 bombs, 3x a shot each, burning 3 s | Tusk Charge: a barge up his lane, 4x, knock-back, stun 1 s | Kaleidoscope: 5 s, every hit splits into 3 |
| Ability upgrades | 12 bombs / twice as hard / burning ground | wider lane / twice as hard / frozen 2 s | 7 s / shots +30% / splits into 5 |
| Hero card | Salvo: every 5th..3rd shot lobs a second bomb at another enemy | Snow Tusks: close hits slow 15-45%, chilled close enemies take more | Split Beam: splits +20-40%, more rays, rays fly on |
| Signature (partner) | Bombardment (Shrapnel): a big firebomb on the crowd every 6 s | Iceberg (Reinforced Hull): a free small barge every 8 s | Spectrum (Split Shot): every 5th shot splits into 5 |
| Weapon shapes (Lv.10 / 20) | Wide blast / Sticky fire (every 3rd bomb leaves burning ground) | Big kick / Double tap | Sharp facets / Third ray |
| Lv.30 capstone | Cluster: 3 bomblets where a bomb lands | Cold kick: a charged slug freezes | Prismatic: a ray splits once more |
| Specialty | Mortar Nest: 5 bombs on the crowd | Ice Floe: a slab slides up his lane | Crystal Shard: a crystal splits light onto 3 enemies |
| Own quest | Blast 2,000 / 8,000 enemies | Kill 150 / 1,200 up close | Split 1,500 / 6,000 beams |
| Lv.95 veteran chip | Incendiary | Shock | Splitter |

How they fight:
- **Cinder's bombs are LOBBED** (`battle.gd _hk_lob`). A bomb is aimed at the enemy nearest his line of fire within
  640 px (where it will be when the bomb comes down), else a point ahead. It flies 0.6 s up and over, drawn bigger at
  the top of its arc, touching nothing on the way: it sails over the front line, plates and shields. A faint ring
  shows where it will land. Where it lands it becomes a short, wide shot, so whatever stands there takes the hit and
  the blast. Split Shot's and Burst Fire's copies land their own way. Cards that steer shots never bend the arc.
- **Tusk punches up close.** His slugs reach only 340 px and hit up to half again as hard within 140 px. Every 5th
  (the sidearm's charged shot) shoves its enemy back.
- **Prism's beam splits** (`_hk_refract`). Where a bolt strikes, two weaker rays fan out ahead of it, never back at
  him. A ray DAZZLES what it hits: for 0.8 s it cannot shoot (not a boss). His passive rewards hitting enemies that
  already suffer something (slowed, frozen, burning, marked, coated, ghost-flame, dazzled), so he pairs well with
  Ice and Fire buildings and cards.
- Cinder and Prism build up on one big target like Hollow and Mirage (`WeaponSteps.BUILD_UP`), because a blast and a
  split do little on a lone boss.

## What is drawn, and what is not

- **No Luna art was drawn in code.** The menu pictures are her approved concepts, only keyed, cropped and scaled
  (`tools/cut_new_heroes.gd`: one menu frame `turn_1.png` and a portrait; `tools/cut_pose.gd`: the Heroes-page
  pose). Cinder is keyed tightly, since he is a black salamander on black.
- In the fight each flies as the stand-in of his element's first hero, tinted in his colour, with the ART COMING
  chip: Cinder as Ember, Tusk as Frost, Prism as Rook.
- Their shots, Carpet Bomb, Tusk Charge, the Kaleidoscope ring and the three Specialties are code stand-ins on the
  light layer, like the second six's were. Luna's pictures replace them piece by piece (fx/shots/<id>_<piece>.png).
- No text was added to the fight screen.

## Captures (captures_review/, dev mode)

- `w1_heroes_page_cinder.png`: the Heroes page with Cinder on duty (his pose, "Common hero · Bomber · ART COMING"),
  and the three in the roster's last row (Prism in the Epic frame). The element tutorial bubble was still up.
- `w1_cinder_lob_1..3.png`: Cinder (the Ember stand-in) lobbing into a crowd: a burst, then a bomb at the top of its
  arc with its landing ring.
- `w1_cinder_fight_2.png`: a burst at the top of the sky. `w1_cinder_fight_4.png`: his card Salvo offered next to
  its signature partner, Shrapnel.
- `w1_prism_fight_2.png`: split rays fanning out from a struck enemy. `w1_tusk_fight_2.png`: Tusk as the Frost
  stand-in.

## Checks

- SMOKE OK; MODES OK (78 of 78). New smoke section `_check_wave1`: the roster, the release switch with dev mode off and on (pools, Marks shop,
  collection book, quests, fallback to Rook), every table entry of the three, the stat band, and their tricks on a
  battle node: a bomb aimed and landing, Carpet Bomb hurting, close hits harder, Tusk Charge hitting only his lane,
  the split, dazzle and the passive, and Kaleidoscope.
- `tools/dev/look_fight.gd` gained `LF_DEV=1` (dev mode, so a new hero flies) and `LF_CALL` / `LF_CALL_AT` (a capture
  hook mid-fight). `battle.gd _dbg_crowd` puts a crowd of tough bugs in front of him.

## Not checked

- No balance measured: no balance_sim runs, no win rates, no boss times. AUTO's reach for Tusk's short weapon is not
  checked (Blaze's is similar).
- The abilities, signatures and Specialties were run only in smoke, not seen in a real fight capture.
- Not played by hand, not seen on a phone, sounds not heard (each ability borrows a sound through Sfx.ALIAS).
- The hero's card book page, quests page and Weapon page with a new hero were not captured.
- Wingmate behaviour (switched off in the game) was not tried.

## Arc, Solstice and Berg (builder B, the same evening)

Built the same way as the first three, into every system: passive, ability and its three upgrades, the weapon and its
steps, two shapes and a Lv.30 capstone, the hero card and the signature, Specialty, own quest kind, veteran chip, sound
(borrowed through Sfx.ALIAS) and a shot look (a code stand-in on the light layer). All six are now in
`Heroes.KIT_DONE`, so dev mode shows all six. Players still meet none of them until Luna's fight bodies land.

| | Arc | Solstice | Berg |
|---|---|---|---|
| Rarity, element | Rare, Electric | Epic, Electric | Legendary, Ice |
| Role | Controller | Summoner | Tank / controller |
| Build (size / speed / tough) | 0.95 / 1.05 / 0.95 | 0.9 / 1.1 / 0.85 | 1.25 / 0.8 / 1.35 (was 1.4) |
| Weapon (class underneath) | Coil Rifle (rifle class, fires bolts) | Star Wand (sidearm, no charged shot) | Glacier Cannon (heavy, no blast) |
| Shot | 1.25 every 0.42 s; jumps on to 2 more at 45%, 150 px | 0.85 every 0.3 s; every 5th wakes a mote | 2.3 every 0.7 s; runs through 2 enemies, chills |
| Passive | What his lightning jumps to is slowed 15% | Her motes hit +20% harder | Frost aura (130 px): enemies in it slowed 15% (a boss half) |
| Ability | Storm Net: the 10 nearest held 2 s (a boss slowed), 5x a shot each | Constellation: 6 s, all her motes at once, firing twice as fast | Glacier: 5 s, the aura twice as wide, enemy shots in it shatter (a boss's slow down) |
| Ability upgrades | 14 enemies / twice as hard / held 3.5 s | 8 s / motes twice as hard / Supernova: each mote bursts at the end | 7 s / Flash Freeze: what is in it freezes 2 s / Calving: it bursts at the end, 5x a shot |
| Hero card | Forked Bolt: +1..+2 jumps, harder, further | Star Swarm: every 4th..3rd shot, faster, 4 motes at a time (Lv.3), harder | Glacial Aura: wider, enemies in it take +10..25%, enemy shots in it slow down (Lv.3) |
| Signature (partner) | Thunderhead (Chain Spark): lightning on the toughest enemy every 7 s, then 4 jumps; +1 jump | Nebula (Burst Fire): a mote wakes by itself every 5 s; mote sparks jump on | Ice Age (Piercing Rounds): every 9 s the aura freezes what is in it 1 s; aura +20% |
| Weapon shapes (Lv.10 / 20) | Long arc (jumps reach 195 px) / Fork (3 jumps) | Long-lived (motes 12 s) / Quick wake (every 4th) | Long spike (through 3) / Rime spike (freezes what it runs through 0.4 s) |
| Lv.30 capstone | Static hold: every jump stops its enemy 0.3 s | Bright swarm: motes fire 25% faster | Deep winter: the aura a third wider |
| Specialty | Tesla Coil: a coil beside him zaps the 2 nearest, each zap jumps once | Star Seed: a star in the thickest crowd pulses lightning 5 times | Frost Bloom: three bursts of ice spikes round him, freezing what they catch |
| Own quest | Chain lightning to 2,000 / 8,000 enemies | Kill 600 / 2,500 with motes | Kill 80 / 700 in his frost aura |
| Lv.95 veteran chip | Shock | Arc | Guard |

Signature partners are all different from every other hero's (Chain Spark, Burst Fire, Piercing Rounds).

How they fight:
- **Arc's lightning jumps** (`battle.gd _hk_jumps`). Where his bolt strikes, the lightning jumps to the nearest enemy
  in reach it has not touched yet, then on from there: a real chain, not a star. Each jump is drawn as a zap (the
  lightning every electric hero uses). A copy of his bolt (a twin, a bounce) does not jump again. On a lone boss there
  is nothing to jump to, so he builds up on one target like Prism (`WeaponSteps.BUILD_UP`).
- **Solstice's motes** (`_mote_wake`, `_mote_tick`, `_mote_zap`). Every 5th shot wakes one. It circles her in one of
  four fixed places and every 0.85 s fires a spark (0.55 of her shot, it never misses) at the nearest enemy within
  380 px. It lives 8 s. THE SUMMONER RULE: never more than 3 alive (4 with Star Swarm Lv.3, the hard top); when one
  more would wake, the oldest is renewed instead, so nothing piles up. A mote is two circles and a small cross, its
  spark a short zap: four motes cost about 16 draw calls a frame.
- **Berg's frost aura** (`_aura_tick`, `_aura_r`). A faint ring round him, 130 px, with six frost motes drifting on
  its edge. Four times a second it slows what is inside. His spike has no blast: it runs through two enemies and
  chills each one. Glacier doubles the ring for 5 s, and every enemy shot that enters it turns to ice and falls (a
  boss's shot only slows down).

Sideways, not stronger (each one checked in smoke):
- Weapon damage a second inside the twelve's band: Arc 2.98, Solstice 2.83 (plus her motes, about +60% with three
  up), Berg 3.29. The rest of each hero's damage needs something: a crowd (Arc's jumps), time to wake motes
  (Solstice), enemies coming close (Berg's aura).
- Berg against Tundra (the tank of his element): no more weapon damage a second (3.29 against 3.33), and less tough
  (1.35 against 1.45; Tundra also takes 15% less). Berg's tanking is his aura and Glacier, not his health. His
  Legendary edge is the rarity rule every hero has.

Small changes to shared fight code:
- A sidearm row may say `"charge": 0` (no charged shot). `_weapon()` and `menu_weapon()` drop the key, so the sidearm
  mastery cannot bring a charged shot back for Solstice.
- The +30% shot damage that every timed ability gives at upgrade 2 (Volley, Kaleidoscope...) is NOT given by
  Constellation or Glacier: their upgrade 2 says something else.
- New capture hook `battle.gd _dbg_crowd_ab`: the tough crowd, then the hero's ability at once.

Builder B's captures (captures_review/, dev mode, stage 12, AUTO; the game fills the left part of each picture):
- `w1b_arc_1.png`, `_2.png`: Storm Net just cast on the crowd (the net's lines between the held bugs, 89 a hit).
  `w1b_arc_3.png`: a bolt's lightning jumping from bug to bug (on the left, 42 and 63).
- `w1b_solstice_1.png`: a star spark and her first mote. `w1b_solstice_2.png`: Constellation, her motes round her.
  `w1b_solstice_3.png`: three motes round her, one sparking a bug (the violet zap).
- `w1b_berg_2.png`: Glacier: the doubled frost ring reaching up into the crowd, the bugs in it chilled.
- The stage's own "earn 3 stars" and "new enemy" cards cover part of the sky in some of them (they come with the
  stage, not with these heroes).

Builder B's checks: SMOKE OK. New section `_check_wave1_b` (on the battle node `_check_wave1` builds): Arc's jumps
(45%, never back, never out of reach, the slow), Forked Bolt 5, Storm Net holding the 10 nearest; Solstice's 5th shot
waking a mote, the cap of 3, Star Swarm 3 and Constellation filling to 4 and never past it, each mote its own place,
motes firing, Supernova spending them; Berg's aura slowing near and not far, Glacier doubling it and freezing with
Flash Freeze, enemy shots shattering (a boss's only slowed), Glacial Aura's reach and harm; Berg sideways of Tundra.
`_check_wave1` now walks all six for every table entry and the stat band; `_check_four_weapons` knows their classes.

Builder B did not check: balance (no balance_sim runs, no win rates, boss times or AUTO reach), Arc's net and
Solstice's motes against a real boss, Supernova, Calving, Thunderhead, Nebula, Ice Age and the three Specialties in a
real fight capture (smoke only), the card book, quests and Weapon pages with these three, a phone (the motes are
meant to be cheap; not measured), sound by ear. Arc and Solstice fly as the Sparks stand-in and Berg as Frost, so
in the fight Arc and Solstice look alike until Luna's pieces land.
