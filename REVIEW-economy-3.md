# Economy re-check after difficulty round 2 (2026-12-02)

Plain English for Rudy. The question: fights are won more often now and bosses die faster, so
did the 7-week pace move? Tool: tools/dev/economy_check.gd, 49 days, every test player.
No game number was changed. Only the measuring tool was corrected.

## The short version

- **On paper the pace got faster, not slower:** the 20-minute-a-day player now clears stage 60 on
  **day 43** (was day 49 yesterday). The hour-a-day player: day 26 (was 31).
- **The faster fights are NOT why.** The new fight measurements moved it by one day.
  The building round (later Armory levels and the Lab now give much more damage) moved it by
  about seven days. With those two dials put back to their old values, the light player is
  on day 50 again.
- **I did not slow the income down to win the days back.** I do not trust that number enough
  to act on it. See "Which side should move" below. The same tool, counting only hero + weapon +
  buildings, says day 68.
- Crystals: steady day unchanged (33 without the weekly event). Epic pods are still earned
  only: 2.3 a week for the light player. Before, the tool forgot the boss trophies.

## What I changed in the tool (tools/dev/economy_check.gd)

1. **Fight pay re-measured.** The table it uses for what a won fight pays and how long it takes
   came from 30 November. New table: balance_sim, expected kit, played by hand, 6 fights a
   stage at 25 stages (150 fights). `ECON_MEAS=old` still plays the old table.
   | | 30 Nov | 2 Dec |
   |---|---|---|
   | Stage 10 fight | 205 s, 368 bugs | 262 s, 744 bugs |
   | Stage 30 fight | 248 s | 311 s |
   | Stage 50 fight | 280 s | 362 s |
   | Stage 60 fight | 230 s | 322 s |
   | Coins a second, stages 20-55 | | about the same or a little more |
   Boss stages take 30-40% longer: the crowd now reaches full strength. The faster boss kill
   does not make up for that. Early stages have 1.5-2x the bugs. Coins still swing by about a
   third between fights (the salvage roll).
2. **Boss trophies are paid now.** The tool never paid them: 40-100 crystals and an Epic
   Keycard for each first clear of 10, 20 ... 60, plus 6,000 coins at 60. In all that is 340
   crystals and 6 Epic pods.
3. **A new section F** sets the kit the stages are tuned for (balance_sim) beside the kit this
   tool says a stage needs. Every "AT STAGE" line now also shows the **bare** kit number:
   hero + weapon + buildings, with no Star Chart, Lab or mastery.
4. New switches: `ECON_BARE=1` judges every stage by the bare kit (a worst case).
   `ECON_BLD_K` / `ECON_LAB_W` put the building round-2 dials back to see what they weigh.
   `ECON_KITS=0` skips section F.

## Numbers: the day stage 60 falls

| Player | Yesterday (REVIEW-economy-2) | Today, tool as it was | + boss trophies | + new fight table (NOW) | Now, old building dials | Now, bare kit only |
|---|---|---|---|---|---|---|
| Light (20 min a day) | 49 | 44 | 42 | **43** | 50 | 68 |
| Regular (an hour) | 31 | 27 | 26 | **26** | 29 | 38 |
| Heavy (2 h) | 13 | 12 | 11 | **11** | - | - |
| Skilled | 13 | 12 | 12 | **11** | - | - |
| Careless | 56 | 32 | 29 | **28** | 49 | 53 |
| Fights only | 35 | 31 | 31 | **28** | - | - |
| Never finds Trials | 31 | 26 | 25 | **24** | - | - |

Light player, the days to each stage (now): 10 on day 2, 20 on day 4, 30 on day 11, 40 on day 23,
45 on day 25, 50 on day 30, 60 on day 43. His hero goes Epic on day 23 at stage 39 (the target is
about stage 35). He reaches stage 60 Lv.37 Epic, not Legendary Lv.45. That second target is
missed, as it was before.

The careless player moved the most (56 -> 28). He buys whatever he can afford, so he puts a lot
into buildings and the Lab, and the building round made those count much more.

## Crystals and pods (light player, 49 days)

- A steady day: 33.3 crystals without the weekly event, 52.8 with it. Unchanged (target about 34).
- Day one: 88 crystals in the tool (the target is 60). It was 73 before today's changes: more
  bugs early means some kill trophies come sooner. Not re-checked by hand.
- 49 days in all: 2,294 crystals (none spent), of them 340 from boss trophies.
- Epic pods: 16 in 49 days (2.3 a week; yesterday 1.7). The extra ones are the boss-trophy
  Keycards the tool had forgotten. Nothing sells an Epic Keycard: they are all earned.

## Does the economy kit match the kit the stages are tuned for?

Section F, the kit number (the hero's damage with everything on top) at each stage:

| Stage | This tool says it needs | Expected kit (balance_sim), won by hand | Light player arrives with: whole kit / bare |
|---|---|---|---|
| 20 | 2.53 | 2.85, 15 of 24 | 3.25 / 2.92 |
| 30 | 4.20 | 4.32, 20 of 24 | 4.54 / 3.89 |
| 40 | 5.52 | 5.50, 18 of 24 | 6.26 / 5.11 |
| 45 | 6.60 | 6.65, 18 of 24 | 6.71 / 5.28 |
| 50 | 7.20 | 7.02, 22 of 24 | 7.34 / 5.77 |
| 60 | 8.64 | 8.51, 19 of 24 | 8.74 / 6.52 |

- **In damage, they agree.** What the tool asks for at each stage is within about 5% of the
  expected kit, and the light player arrives with about that much. The tool's "1.2x harder"
  guess (HARD), never measured before, now has a check: it matches the expected kit, which
  wins 70-90% of fights by hand.
- **The parts are different.** The expected kit at 50 is hero Lv.40, weapon 21, buildings about
  6. The light player has hero Lv.33, weapon 15, buildings 7. He makes up about a quarter of
  his damage from 16 Star Chart talents, 32 Lab levels and weapon mastery.
- **balance_sim's economy kit (SIM_KIT=econ, ECON table) is out of date.** At stage 60 it plays
  Lv.39 / weapon 18; the light player arrives with Lv.37 / weapon 17. It has no Lab, Chart or
  mastery at all, so its bare number at 60 is 7.24. That is why it wins only 1 of 16 at stage
  60 (Known problem 1). It is testing a weaker player than the one the economy makes.

### Which side should move

**balance_sim should move first.** Its economy kit must carry what the economy player really
holds (his research levels, talents and mastery). It should also read its levels from this
tool's output, not the old ECON table. Then play stages 40-60 by hand. Two outcomes:
- He wins most of them: the economy is fine, Known problem 1 is mostly solved, and the pace
  is really about 6 weeks. Then slow the income a little, mainly at stages 30-50, to get back
  to 7 weeks.
- He loses like the bare kit: the Lab, Chart and mastery are worth less in a fight than their
  damage number says. Then the real pace is somewhere between day 43 and day 68. Raise income
  (or make stages 45-60 gentler) as Known problem 1 says.

Changing the income now would mean betting on one of those two without a measurement. The task
said to tune only if the pace moved more than a few days. It did move (6 days), but all of the
move comes from how the tool values buildings and the Lab, which has never been checked in a
fight. So I left every game dial alone. That is a judgement call; say if you want the income cut
anyway.

## What was NOT checked

- No fight was played with the economy player's real kit (Lab, Chart and mastery included).
  balance_sim cannot do that yet, and it is not my file.
- The fight table is the expected kit, played by the hand bot. A weaker kit fights longer. Only
  won fights count. Some stages had only 2-3 wins out of 6 (stages 22, 35, 40, 60), so their
  rows are noisy (salvage rolls).
- The tool still only plays Rook, never loses a fight (lost fights pay nothing and take time),
  and skips Elite, Horde, Boss Rush, the Expedition and a second hero.
- Day-one crystals 88 against a target of 60 was not looked into.
- Not on a phone, not by a person.
