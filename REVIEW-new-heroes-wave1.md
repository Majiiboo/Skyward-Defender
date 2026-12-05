# Wave 1 of the new heroes: the framework, Cinder, Tusk and Prism (2026-12-05)

Rudy said yes to six new heroes (SETTLED-2026-12-05.md). This build adds all six to the game's hero table and fully
builds three of them: **Cinder, Tusk and Prism**. Arc, Solstice and Berg have their table entry and menu pictures;
their fight kit is left for a second builder (TODO hooks below).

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

## TODO for builder B (Arc, Solstice, Berg)

Look for "TODO wave 1, builder B" in heroes.gd (PASSIVES, ABILITIES, the ROSTER note), arsenal.gd (SETS) and
battle.gd (HERO_WPN). For each hero:
1. Add the same rows Cinder has. Grep `"cinder"` across heroes.gd, arsenal.gd, gear_data.gd, shots.gd,
   weapon_steps.gd, cards.gd, hero_quests.gd, sfx.gd and battle.gd.
2. Add him to `Heroes.KIT_DONE`. `_check_wave1` then checks his whole kit.
3. Berg must stay sideways of Rook and Tundra (Legendary edge only, no tougher build: the smoke band check).
4. Solstice's spark-orbs: at most 3-4 alive, cheap to draw (stand-ins on the light layer).

His menu pictures are already cut.
