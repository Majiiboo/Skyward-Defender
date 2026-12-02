# Alloy, Cells and the pilot level (2 December 2026)

CLAUDE.md "Known open" item 5: Alloy and Plasma Cells pile up, and pilot XP does nothing once the pilot is level 60. This is what I measured, what I changed and what I did not check.

## How I measured

`tools/dev/economy_check.gd` plays test players day by day with the game's own prices, drops and timers. I ran it for 49 days (7 weeks) on today's main (dev416), before and after the change:

- **light**: one 20-minute sitting a day (the player the 7-week pace is about)
- **bare**: an hour a day of fights and quests only, no Store freebies
- **regular**: an hour a day with every free thing claimed
- **heavy**: about two hours a day

## What piled up (before the change)

Alloy / Cells in hand, after everything the player buys with them (weapon, base and drone levels, the Forge):

| Player | Week 1 (day 7) | Week 3 (day 21) | Week 7 (day 49) | Stage 60 cleared |
|---|---|---|---|---|
| light (20 min) | 1,619 / 165 | 7,130 / 1,088 | 24,374 / 4,319 | day 51 |
| bare (60 min) | 4,582 / 648 | 18,114 / 3,150 | 73,339 / 14,084 | day 36 |
| regular (60 min) | 4,013 / 536 | 19,387 / 3,368 | 69,284 / 12,326 | day 32 |
| heavy (2 h) | 14,882 / 2,509 | 78,892 / 14,410 | 220,335 / 39,808 | day 13 |

Why: every player is held up by **coins**, never by Alloy. Each fight from stage 30 pays 60 to 185 Alloy, and the things that take Alloy (a weapon or drone level, a building, a turret-era price) take far less than that. The one recipe that eats the pile (the Forge's Hero Shards, 300 Alloy + 30 Cells) also costs 6,000 coins, so a coin-starved player never uses it.

**What that means for a fix:** anything that turns Alloy into strength or coins makes the coin brake weaker and speeds the game up. So the sink must not hand back coins or power. It has to ask for Alloy and Cells where the player already spends coins.

## What I added: the Research Lab is built from Alloy and Cells

Research levels 2 to 5 now also ask for Alloy and Cells, on top of the coins (level 1 stays coins only). The lab's own projects are called Hull Alloy and Shield Cells, so it fits.

| Lab level | Coins (unchanged) | Alloy (new) | Cells (new) |
|---|---|---|---|
| 1 | 500 | - | - |
| 2 | 1,500 | 150 | 15 |
| 3 | 4,000 | 500 | 60 |
| 4 | 9,000 | 1,400 | 175 |
| 5 | 20,000 | 2,800 | 400 |
| all 40 levels | 276,000 | 38,800 | 5,200 |

- The lab cards and the level list show the Alloy and Cells as pictures with numbers next to the coins, red when you are short (`research_page.gd`).
- Short of Alloy, the lab says "350 Alloy needed" and takes nothing. Crystals do not stand in for them here.
- Files: `research.gd` (`PARTS`, `parts`, `parts_short`, the check and the payment), `research_page.gd`.

### After the change

| Player | Week 1 | Week 3 | Week 7 | Stage 60 cleared |
|---|---|---|---|---|
| light | 1,319 / 135 | 1,930 / 488 | 7,974 / 2,319 | day 51 (same) |
| bare | 4,132 / 603 | 12,914 / 2,550 | 54,139 / 11,684 | day 36 (same) |
| regular | 3,413 / 476 | 14,187 / 2,768 | 36,084 / 7,926 | day 32 (same) |
| heavy | 9,465 / 1,837 | 53,958 / 11,127 | 181,165 / 34,502 | day 13 (same) |

- **The pace did not move at all.** Every player clears every stage on the same day, buys the same research levels and spends the same coins. The light player's coin spending matches to the coin.
- **For the 7-week player the pile is gone.** He uses about two thirds of his Alloy along the way, and his lowest point (about 1,900 Alloy in week 3) never stops a lab level. A heavier lab price (I tried it) started to bite in week 3, so this is about the limit.
- **Heavier players still pile up**, more slowly. The lab is a one-off 38,800 Alloy, and an hour-a-day player earns that in about three weeks. For them the Forge's Hero Shards stays the bottomless sink.

## Pilot XP past level 60

**Before:** the pilot level stopped at 60 (`turrets.gd`), and the 20-minute player gets there on day 19, a month before the campaign ends. From then on every fight's XP did nothing, and Home's profile showed things like "60,000 / 8,750 XP to level 61" for good.

**Now:** the level goes on climbing past 60 on the same curve (each level 150 XP more than the one before). Nothing is gated past 60: hero stars open by level 55, the Star Chart by 40, rank trials by 60. So it is a veteran's number and nothing else, and it costs no balance. The test players reach pilot level 112 (light), 179 (regular) and 313 (heavy) on day 49. A safety cap sits at 999. Levels 1 to 60 need exactly the XP they always did (smoke checks this level by level).

I did not give levels past 60 a reward. The XP is written by the fight (`battle.gd`, not mine to change), and coins would speed up the game. If you want a small prize for every 10 levels past 60 (a keycard, say), that is a short change in `battle.gd`.

### Dead code removed from turrets.gd

The old turrets became the base's buildings in dev346. `turrets.gd` still had their fight numbers, stars, prices and buying (about 170 lines, 30 functions). Nothing in the game or the tools called them, and I removed them. What is left is what is still used: the pilot level, the first-clear XP bonus, reading an old save's turrets (Base pays their old tracks back in coins), the turret list and the mount rule.

## Checks

- `smoke.gd`: SMOKE OK. New checks: lab level 1 is coins only and levels 2-5 also take Alloy and Cells; short of Alloy it says how much and takes nothing (no crystals); a start pays coins, Alloy and Cells; the whole lab takes at least 15,000 Alloy and 2,000 Cells; pilot levels 1-60 need the old XP exactly; levels 61 and 150 exist and the cap is 999; every pilot-level door is at 60 or below.
- `economy_check.gd` (light, bare, regular, heavy, 49 days each), before and after: the tables above.
- A picture of the lab page at 480 wide (cards and the level list): the extra numbers fit on one line and turn red when short.

## Not checked

- On a phone, and by hand in the lab. I looked at one headless picture.
- The long check (`modes_check.gd`). Nothing it plays touches the lab or the removed turret code, but I did not run it.
- How Home's level ring and the profile pop-up look at level 100+ (they show the number. I did not take a picture).
- The careless and "lost" test players (I ran light, bare, regular and heavy).
- Expedition, Horde and the other modes pay Alloy too. The test players do not play them, so real players will have somewhat more Alloy than the tables show. That only makes the lab price easier to meet.

## Your call

- **The hour-a-day and heavier players still pile Alloy.** Two options if you want more: (a) an exchange at a poor rate in the Forge, for example 250 Alloy + 25 Cells for 250 coins, at most four a day (at most about one fight's coins a day, so the pace moves by under a day), or (b) take the 6,000 coins off the Hero Shards recipe (heroes would climb faster after stage 60). I built neither, because both give something back.
- Should every 10 pilot levels past 60 pay something small?
