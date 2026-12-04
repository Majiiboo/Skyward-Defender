# Freeze item 4: each hero worth playing (2026-12-04)

LONGEVITY-MAP.md item 4 (a, b, c). Rudy said yes to all three. The Wingmate stays off.

## What changed, in plain words

### a) A signature of his own
Before, every hero's signature evolution gave the same flat bonus: +25% damage and 15% less damage taken, plus a small trick.
That flat bonus is gone. Each signature now brings a power of its own, built from the hero's ability, passive or weapon.
His ring and his old trick stay as they were. Only effects the fight already draws are used, and there is no new text on the fight screen.

| Hero | Signature | The new power (card line) | Built from |
|---|---|---|---|
| Rook | Crossfire | A free 2 s Volley every 5 s | his Volley ability |
| Sparks | Storm Coil | Lightning hits 6 enemies every 2 s | his Overload ability |
| Cpt. Frost | Absolute Zero | Slowed enemies take +35% damage | his chill passive |
| Hollow | Event Horizon | Every shell bursts twice (the echo hits at 35%) | his void launcher |
| Nyx | Blood Moon | Finishes enemies under 30% health; crits hit 25% harder | her Execute ability and crit passive |
| Ember | Inferno | Burning ground on a crowd every 5 s | her Firestorm's burning ground |
| Orbit | Eclipse | Every 4th shot: 2.3x, pierces all | his sniper rifle |
| Patch | Scrap Halo | Each gem grabbed flings a bolt | his gem passive |
| Tundra | Permafrost | Ice shell blocks a hit; +30% while up (it grows back 6 s after it breaks; when it breaks, nearby enemies freeze) | the tank |
| Inkwell | Deep Ink | Coated enemies burst when they die (the burst coats the enemies around, so it can chain) | his ink |
| Mirage | Fox Lights | A fox-fire twin fires at 60% (Luna's phantom picture beside him) | his Mirror Image |
| Blaze | Corona | Every 15 kills: a free Roar (a lighter one: shove, short stun, short burn) | his Roar ability |

Hollow, Ember and Blaze first had other powers (a black hole, a fire breath, a roar around him only). The first two matched their Legendary Specialty weapons (Rift, Dragon Breath), and the third reached almost no enemies, so all three were changed.

**Measured** with the balance simulator: the test player, the "sensible" kit for that stage, and the signature taken at the first evolution pick. Two runs a hero a stage. The number is how much of all the damage after the pick came from the signature.

| Hero | Stage 30 old (flat +25%) | Stage 30 new | Wins at 30, old / new |
|---|---|---|---|
| Rook | 17.9% | 21.5% | 1/2, 1/2 |
| Sparks | 20.1% | 18.1% (at 12 per zap) | 1/2, 0/2 |
| Frost | 18.5% | 25.1% | 2/2, 2/2 |
| Hollow | 19.4% | 24.1% | 2/2, 2/2 |
| Nyx | 19.0% | 22.0% / 30.1% | 2/2, 2/2 then 0/2 |
| Ember | 11.7% | 20.9% | 2/2, 2/2 |
| Orbit | 16.9% | 19.8% | 0/2, 1/2 |
| Patch | 19.0% | 22.7% | 2/2, 1/2 |
| Tundra | 19.9% | 21.3% (the shell also stopped 4-5 hits a fight) | 1/2, 1/2 |
| Inkwell | 19.2% | 22.1% | 2/2, 2/2 |
| Mirage | 19.6% | 19.7% | 2/2, 1/2 |
| Blaze | 16.1% | 25.9% | 0/2, 2/2 |

- All wins at stage 30: old 17 of 24, new about 16-17 of 24. At stage 40: old 6 of 24, new 7 of 24. Most stage-40 losses come before the signature is taken.
- The new powers are set a little above the old 20% share. The old +25% also made his ability, ring and other evolutions stronger, and the flat 15% less damage taken is gone too.
- Two runs per case is a small sample, so single results swing a lot. The ranking is a rough guide, not exact.
- All numbers are named constants (battle.gd SIGP_*) for the big balance pass.

### b) Catch-up for second heroes
Some heroes are more than 10 levels below your best hero. For them, hero levels and weapon levels cost half the coins (Heroes.CATCHUP_GAP 10, CATCHUP_K 0.5).
Hero parts, weapon materials, stars and mastery are not included. Catch-up ends on its own once he is within 10 levels.
A small mint "Catch-up" chip sits at the left end of the LEVEL UP button, the Level Up sheet's button and the weapon's UPGRADE button.
Example: Sparks at Lv.6 with Rook at Lv.32 pays 140 coins instead of 280.
Resetting a weapon pays back only what was actually paid, so the half price cannot be farmed.

### c) Weekly hero spotlight
The spotlight hero is the week's featured hero, the one the Recruit Beacons already favour. It starts when the weekly event opens (after stage 18). While you fly him:
- Hero-quest progress counts double.
- Every fight he wins gives +1 of his shards, and his boss or Elite shards are doubled. They show with the loot on the end screen.
- He wears a pink "Spotlight" chip on his face in the Heroes roster.
- If you own him but fly someone else, Home's goal line says "Spotlight: fly <name> for 2x quests". (Changed after review: it now comes after every progress line and before the stage goal, on one Home visit a day. See below.)

## Checked
- SMOKE OK, with a new block of checks at the end (the 12 powers, catch-up prices, the refund guard, spotlight quests and shards).
- MODES OK, 78 of 78. One later number change (Sparks' zap from 14 to 12 hero shots) came after this run; smoke ran again after it.
- Captures, in the scratchpad fz_caps/rotation folder:
  - heroes_catchup_spotlight.png: the Catch-up chip and Mirage's Spotlight chip
  - levelup_sheet_catchup.png
  - weapon_upgrade_catchup.png
  - fight_sig_mirage.png: his fox twin
  - fight_sig_tundra.png: the ice shell ring
  - card_sig_mirage.png: the card text

## Not checked
- Home's Spotlight line was not seen in a capture. The test save had a free pod waiting, and that line comes first.
- The catch-up economy (how much faster a second hero grows), and the spotlight's extra shards against the shard ladder, were not measured.
- No measurement beyond stage 40, and none for AUTO. On a phone nothing was tried, and no one has played it by hand.
- A crash resume during the fight loses Tundra's shell and Blaze's kill count. They start fresh.

## Questions for Rudy
1. Do you like the 12 powers? Each one can be swapped for another if it does not feel like that hero.
2. Is half price the right size for catch-up, and is the gap of 10 levels right?
3. The spotlight line on Home now shows once a day, after the progress lines (set after review). Is that right?

## Art for Luna
No new art is needed. Everything uses pictures and effects the game already has.

## Fixed after review (2026-12-04, REVIEW-fz-rotationfx.md)
- Frost: "slowed enemies take +35%" now checks whether the enemy was slowed BEFORE his shot. His own shot's chill used to count, so every shot got the bonus.
- Nyx: her finishing blow is now a kill of its own. It no longer swells the hit's number, which fed Crit Arc and the arcs.
- Rook: the free Volley is the plain one. His ability upgrades now only boost the Volley he fires himself.
- Rook and Blaze: their free Volley or Roar is off in a bounty that turns abilities off.
- Home: the Spotlight line comes after "Level up", the shards, the base, a new hero, Today's Mission and the lab. It sits before the stage goal, and only on one Home visit a day. Before, from stage 19 on, it held the goal line all week.
- End screen: if the boss shards go to another hero, the Spotlight hero's own shards now get their own tile.
