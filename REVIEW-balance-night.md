# Balance check, night of 2026-12-03 (build dev457)

Measure only: no number was changed.

## Verdict: no regression

The campaign plays as BALANCE.md says. The same measurement as difficulty pass 2 round 2
(REVIEW-difficulty-2.md) gives the same total: 127 wins of 168, logged 127 of 168.

How it was measured (the round 2 way): `SIM_PILOT=human SIM_KIT=expect`, Rook (the default),
24 fights a stage, tools/balance_sim.gd, own save folder.

| Stage | Logged (round 2, of 24) | Now, dev457 (first 24) | Now, all fights | dev449, all fights |
|---|---|---|---|---|
| 10 | 18 (75%) | 17 | 35 of 48 (73%) | 37 of 48 (77%) |
| 13 | 19 (79%) | 19 | 61 of 80 (76%) | 66 of 80 (83%) |
| 20 | 15 (63%) | 13 | 47 of 80 (59%) | 61 of 80 (76%) |
| 30 | 20 (83%) | 19 | 19 of 24 | 21 of 24 |
| 40 | 14 (58%) | 17 | 17 of 24 | 19 of 24 |
| 50 | 22 (92%) | 22 | 22 of 24 | 22 of 24 |
| 60 | 19 (79%) | 20 | 20 of 24 | 21 of 24 |

Noise: 24 fights is about plus or minus 3 wins.

## The one thing to watch: stage 20

dev449 won stage 20 more often than tonight's build (76% against 59%, 80 fights each). That is
a gap of about 2.4 times the noise: maybe real, maybe luck. Tonight's 59% is close to the logged
63%, and round 2's own table had the same stage at 24 of 32 (75%) in another run, so the logged
number itself swings this much. Evolutions a fight were the same in both builds (about 1.4),
so the card-partner change (Cards.within_reach) did not show up as fewer evolutions.
No bisect was done: the gap was not clear enough to chase within the time.
To settle it: 64+ fights of stage 20 on each build.

## Why the fight builder saw stages 10 and 13 lost

Its fights used a much weaker kit than the one the stages are tuned for. With `SIM_KIT=auto`
(what first clears buy at TODAY's prices) the sim gives at stage 10 hero Lv.9, 1 star, weapon
Lv.4; the expected kit (`SIM_KIT=expect`) gives hero Lv.20, 2 stars, weapon Lv.7. Tonight with
SIM_KIT=auto: stage 10 won 0 of 6, stage 13 1 of 6, the same as the builder's numbers. With
the expected kit stage 13 is won about 3 times in 4, so 0 of 6 by chance would be about 1 in 5,000.
(Its review says "the expected kit"; its numbers fit the auto kit, or a save folder shared with
other builders running at the same time.)

## For Rudy

- Nothing to decide tonight.
- The gap between the two kits is old news (KNOWN OPEN 1): a player who only clears each stage
  once, at today's prices, is far behind at stage 10. That is the replay the economy asks for.
