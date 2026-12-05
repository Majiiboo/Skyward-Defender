# Freeze item 4: fixes after review (2026-12-04)

A review of "each hero worth playing" (REVIEW-fz-rotation.md) found 8 problems. Two pairs were the same problem, so 6 were fixed. All 6 were real.

## What changed, in plain words

1. **Frost's signature only helps against enemies that were already slowed.**
   His shots chill on every hit, and the game read the chill after his own shot had put it there. So every shot got +35%, the first one and boss hits included: a flat bonus, the kind item 4a set out to remove.
   Now the game looks at the enemy before the shot lands. The first shot on a fresh enemy does not get the bonus.
2. **Nyx's finishing blow is now a kill of its own.**
   Before, it swelled the hit's damage number to the enemy's whole remaining health. That bigger number then fed Crit Arc, the chain arcs and other "on hit" effects. One example: a hit arced about 290 damage to the next enemy instead of about 25.
   Now her shot lands as normal, and an enemy left under 30% health is then finished on its own. A shield bubble that is still up still holds it off.
3. **Rook's free Volley is the plain Volley.**
   His ability upgrades (1.3x damage at upgrade 2, piercing at 3) went into the free one too, making it about four times stronger than measured. Now the upgrades only boost the Volley he fires himself.
4. **Bounties that turn abilities off now turn off Rook's free Volley and Blaze's free Roar too.** Both run on the hero's own ability.
5. **Home's Spotlight line no longer takes over the goal line.**
   Before, from stage 19 on, it sat above "Level up" and almost every other goal, all week, every week.
   Now it comes after Level up, the shards, a free base slot, a new hero, Today's Mission and the lab. It sits just before "Clear stage N", and it shows on one Home visit a day. That visit keeps it until you leave Home.
6. **The Spotlight shards always show on the end screen.**
   If a boss stage's shards went to another hero (the one the planet is weak to), the Spotlight hero's +1 was added but not shown. Now it has its own tile next to the other hero's.

## Numbers before / after (balance simulator, stage 30, test player, sensible kit, 3 runs)
| Hero | Signature share before | After |
|---|---|---|
| Frost | 25.1% | 25.1% (1 of 3 runs took it; 3 of 3 wins) |
| Nyx | 22.0% / 30.1% | 20.3%, 17.9%, 18.5% (3 of 3 wins) |
| Rook | 21.5% (no upgrades) | the same: the simulator never buys ability upgrades. With 2-3 upgrades the free Volley was far above that and is now back to it |

Frost barely moves. His chill lasts 1.5 seconds and he fires fast, so after the first hit an enemy he is shooting is nearly always slowed. The card text is now true. If he still feels too strong in the big balance pass, the dial is SIGP_FROST_BRITTLE (0.35).

## Checked
- SMOKE OK. A new block of checks (`_check_fz_rotationfx`) sits at the end. The old checks for Frost and Nyx were rewritten to test the new behaviour.
- MODES OK, 78 of 78 (run after these changes).
- Captures, in the scratchpad fz_caps/rotationfx folder:
  - home_spot_line.png: the Spotlight line on Home when nothing else is waiting
  - home_levelup_first.png: the same player with coins: "Level up Rook" comes first
  - win_spotlight_shards.png: a boss win flying Mirage (the Spotlight hero) on a planet weak to Sparks. Sparks +3 and Mirage +1 each have a tile.

## Not checked
- Nobody has played it by hand or on a phone.
- Only stage 30 was measured; no other stages, and no AUTO runs.
- Rook's free Volley with ability upgrades was not measured: the simulator has no dial for upgrades. The code check makes sure it uses none.
- If an older save write on Home runs at the same moment, the "shown today" mark could be lost. The line would then show once more that day. This is harmless.

## Question for Rudy
- In a no-ability bounty, Rook's and Blaze's signatures do nothing; the other ten keep theirs. Is that fine? The other choice is to let the signature ignore that rule.

## Art for Luna
None needed.
