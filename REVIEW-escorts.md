# Boss escorts (2026-12-04)

Rudy approved the idea on 2026-12-03. Balancing is put off until the new enemies, heroes and stages are
in (Rudy, 2026-12-04), so the numbers below are a first guess. Nothing was tuned by simulation.

## What it does
While a boss is up, small groups of her planet's own regular bugs fly in from the sides and go for the HERO.
- **Where:** campaign boss stages only (planet bosses at 10, 20 ... 60 and the mini-bosses at 5, 15 ...),
  including Elite and a bounty on a boss stage. In an Expedition, only at its boss stop (not at a Champion stop).
  NOT in Boss Rush, Horde, the Try window, or the young bosses that turn up halfway through ordinary stages.
- **Who:** the boss's own family (StageData.FAMILY_BOSS → family_unit). The Caldera Queen sends Cinder Flies
  or Comets, the Hive Mother sends Scouts or Divers, and so on. A group is either the family's small flyers
  (65%) or its divers (35%). In a group of 3-4, the last bug may be the family's shooter (30%), which spits
  like any shooter. Escorts are plain bugs: no armoured or shielded variants, so no "new variant" card pops up
  during a boss fight.
- **How they move:** in on the flank curve the Enemy Brains already use, from both sides at once (a pincer).
  Each one ends its curve about 170 px above the hero, follows him for 1-2 s, then locks on with the same
  red dashed line the Divers use. After 0.55 s it dives at where he was. If the dive lands, it does 0.8 of a
  Spitter glob and the bug bursts on him (no drop). If it misses, it climbs back above him and tries again.
  Hunters never hit the base, so they are a threat to the hero, not to the dome.
- **What they give:** shot down, an escort drops its normal XP gem and coins, so a level-up and a card pick
  (or an evolution) can come in the middle of a boss fight. This uses the usual pick flow; there is still no
  pick while a planet boss is going down. Expedition fights using Expedition cards still drop no XP, as before.
- **When:** the first group comes 6 s after she has arrived, then one every 10-15 s. The wait is x0.7 below
  half her health and x0.5 below a quarter. No more than 8 escorts are alive at once. The Hive Mother already
  hatches Scouts, so her groups are halved (at least 1) and her waits are x1.5. They stop the moment she falls.
- **Screen:** no new text. The only new thing drawn is the existing lock-on line, now also on hunting escorts.

## The dials (battle.gd, the BOSS ESCORTS block after _boss_move)
ESCORT_FIRST 6, ESCORT_EVERY [10, 15], ESCORT_HALF 0.7, ESCORT_QUARTER 0.5, ESCORT_N [2, 4], ESCORT_CAP 8,
ESCORT_HIVE_N 0.5, ESCORT_HIVE_EVERY 1.5, ESCORT_DIVER 0.35, ESCORT_SHOOTER 0.3, ESCORT_WAIT [1.0, 2.2],
ESCORT_LOCK 0.55, ESCORT_ABOVE 170, ESCORT_DIVE 3.2, ESCORT_HIT 0.8. `SIM_ESCORTS=0` turns them off, for a
before-and-after in the balance pass. (The name ESCORT_HOLD was already taken by the wedge formations, so
the hunters' wait is called ESCORT_WAIT.)

## Cost
There is no per-frame allocation. Once a frame, one pass over the enemy list finds the boss and counts the
escorts. A group is made only when one is due (2-4 dictionaries every 10-15 s, the same as any bug spawn;
enemies are not pooled anywhere in this game, so escorts are not pooled either). The hunter move uses only
floats and Vector2 values.

## Checked
- Smoke: SMOKE OK. modes_check: MODES OK, 78 of 78 (own save folder).
- Quick sanity run, NOT balance (Rook, SIM_KIT=auto, SIM_PILOT=auto, 3 fights a stage):
  - Stage 10: one fight reached the Hive Mother. 9 escorts sent, all 9 shot down, 0 dives landed, 1 card
    pick during the boss. The other two lost their base in wave 7, before the boss.
  - Stage 30: one fight reached the Caldera Queen. 39 sent, 39 shot down, 0 landed, 2 picks during the boss.
    The other two lost their base before the boss.
  - Stage 60: all three lost their base in wave 3, long before the boss, so escorts never came into play.
    This matches KNOWN OPEN 1 (the auto kit cannot hold stage 60) and is not caused by escorts.
  - No script errors and nothing exploded.
- Pictures (captures_review/escorts/, git-excluded; tools/dev/escort_capture.gd, AUTO on, hero and base
  kept topped up): a first stage 30 run (looked at, then cleared; it was before escorts became plain bugs) and ESC_TOUGH=1, where
  escorts cannot be shot down (tough/, sheet_tough.png). In a headless run of it, 14 escorts
  were sent and 9 dives landed in about 50 s; in the pictures the red edge flashes. Comets close in on him from the flank, tilt toward him and dive.
  A stage 10 run (Hive Mother): 4 sent, 3 shot down, 2 picks during the boss.

## Not checked / for the balance pass
- **They may be too easy for AUTO:** in the sim and in the normal capture, every escort was shot down
  before it landed a dive. Rook auto-aims, and a bug hanging 170 px above him is an easy target. Dials to
  try later: ESCORT_ABOVE (hang higher or off to the side), ESCORT_WAIT (dive sooner), ESCORT_DIVE,
  and escort health.
- Not played by hand, not seen on a phone, not heard.
- An Expedition boss stop was not seen with escorts. modes_check played the Expedition fights without
  errors, but nobody looked at one.
- Whether the shooter in a group should spit at the base too (it does, one shot in three, like every
  shooter) is a taste question.

## Fixed after review
- `_escort_tick` built a new empty Dictionary every frame (`var boss: Dictionary = {}`) on every boss stage,
  even before the boss arrived. It now finds the boss by index (`bi`) and takes a reference to it, so there is
  no allocation per frame. Same behaviour: escort capture at stage 30 still sent 9 escorts (all shot down by
  AUTO); smoke OK; modes check 78 of 78 (a first run failed one case only because the escort capture shared its save folder at the same time; rerun alone: all pass).
