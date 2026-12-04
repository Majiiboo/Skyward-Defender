# The other modes, measured with a realistic kit (2026-12-03)

Rudy asked: "balance the other modes as well, like the boss fights."
This review covers Boss Rush, the campaign bosses and mini-bosses, Horde, Bounties, Today's Mission,
the element trials and the rank trials.

**Nothing in the game was changed.** This is measuring only. The tuning list below is a proposal for Rudy.

How it was measured:
- The headless test player (`tools/balance_sim.gd`), playing by hand (the "human" pilot). AUTO was not measured.
- The kit is the **economy kit** (SIM_KIT=econ): what a regular player has at that stage with the slower income.
  It is weaker than the "expected" kit earlier reviews used.
- Kit at stage 20: hero Lv20 (2 stars), weapon Lv9, buildings Lv4, pilot Lv16.
- Kit at stage 40: hero Lv30 (4 stars), weapon Lv14, buildings Lv6, pilot Lv30.
- Kit at stage 60: hero Lv39 (4 stars), weapon Lv18, buildings Lv8, pilot Lv41.
- About 470 fights in all, with the dev462 dials. Heroes: Rook, Ember, Sparks, Tundra, Nyx (not all in every mode).
- Nothing was played on a phone.

## The short version

1. **The hero almost never dies. The base does.** In every mode, every lost fight but one was the base falling.
   Rook, Ember and Nyx never died in a boss stage. That fits "more enemies, not harder hits".
2. **The bosses themselves are fair.** When the hero reaches a campaign boss, he beats her almost every time,
   in 30-50 s (mini-bosses) or 95-150 s (planet bosses). Only **Stormheart (stage 50)** is slow and dangerous.
3. **Late campaign losses happen in the waves before the boss.** That is KNOWN OPEN 1 (stages 45-60 too hard for
   the economy's kit), not a boss problem. Stage 60 boss stage: Rook 1 win in 6 (on target), Nyx 0 in 6 (below it).
4. **Three modes are too easy for the pay:** Today's Mission (84 of 84 won, even at stage 59),
   Bounties up to the mid game (48 of 48), and Horde, which is also **the best coin farm by about 3 times**.
5. **Horde and Boss Rush hardly grow with the kit.** A stage-60 player climbs no higher than a stage-40 player,
   because both modes build their enemies from your own best stage.
6. **Rank trials open too early.** A player can take a trial meant for 10-15 stages ahead and hits a wall.

## Mode by mode

### Campaign bosses and mini-bosses (6 runs a cell)

| Stage | Boss | Rook won | Rook kill time | Nyx won | Nyx kill time | What lost |
|---|---|---|---|---|---|---|
| 5 | Thornwing (mini) | 6/6 | 31 s | 6/6 | 32 s | - |
| 10 | Hive Mother | 6/6 | 114 s | 5/6 | 128 s | Nyx: base, during the boss |
| 15 | Wrecker (mini) | 5/6 | 52 s | 5/6 | 43 s | base, in the waves |
| 20 | Queen | 6/6 | 118 s | 6/6 | 124 s | - |
| 25 | Smelter (mini) | 5/6 | 32 s | **1/6** | 38 s | Nyx: base, waves 9-10 |
| 30 | Caldera | 6/6 | 100 s | 5/6 | 95 s | base, in the waves |
| 35 | Refractor (mini) | 5/6 | 48 s | 4/6 | 36 s | base, in the waves |
| 40 | Monolith | 5/6 | 105 s | **1/6** | 150 s | Nyx: base, waves 5-13 |
| 45 | Tempest (mini) | 2/6 | 34 s | 2/6 | 44 s | base, in the waves |
| 50 | Stormheart | 2/6 | **248 s** | **0/6** | never killed | base, mostly in the waves; once each during her |
| 55 | Overseer (mini) | 1/6 | 49 s | 0/6 | - | base, by wave 5 of 13 |
| 60 | Prime | 1/6 | 152 s | 0/6 | - | base, by wave 5 of 16 |

- **Too easy:** stages 5-20 (a regular kit wins nearly everything). Fine for the first planets.
- **Too hard:** stages 45-60 for everyone, and Nyx from stage 25. Losses are in the waves (KNOWN OPEN 1)
  and Nyx's weakness on single big targets (KNOWN OPEN 3).
- **Stormheart** is the only boss that is a problem on her own: 170-326 s for Rook, and Nyx never got her down.
- **Rewards vs effort:** a first boss clear pays 40-60 crystals and an Epic Keycard. Fair.

### Boss Rush (4 runs a cell)

Bosses come one at a time in rounds 1-12, then in pairs from round 13. Coins come every round.

| Hero | Kit 20: rounds / minutes | Kit 40 | Kit 60 |
|---|---|---|---|
| Rook | 21.5 / 7-10 | 25.3 / 10-13 | 24.8 / 9-12 |
| Ember | 21.0 / 8-10 | 22.8 / 10-20 | 22.8 / 12-19 |
| Sparks | 18.8 / 8-16 | 23.3 / 11-14 | 22.8 / 12-14 |
| Tundra | 22.0 / 9-14 | 27.0 / 18-26 | 29.0 / 18-36 |

- The first lap is easy for everyone: 11-25 s a boss.
- Every run ends in the pairs, rounds 19-34. The walls are Prime + Smelter (round 24) and Overseer + Queen (round 23).
- The hero died once in 48 runs (Sparks, kit 20). Every other run ended with the base.
- **Flat with the kit:** Rook gains nothing from kit 40 to kit 60.
- **Tundra drags:** he survives but kills slowly. His pair rounds take 65-74 s (others 33-48 s), so a run can last
  over half an hour. The plan was about 10-12 minutes for a strong kit.
- **Rewards vs effort:** about 150-160 coins a round, so a 25-round run pays about 3,900-4,300 coins. That is more
  than one stage-60 campaign win (about 2,300). Generous, but a run takes 10-15 minutes, so it is fair per minute.
- Verdict: **a real fight, not a walkover. Fine as it is.** Only the run length for slow heroes is worth a look.

### Horde (4 runs a cell; Rook and Ember)

| Kit | Wave reached (Rook / Ember) | Minutes | Coins every run | Milestone crystals (once) |
|---|---|---|---|---|
| 20 | 29 / 32 | 7-8 | 4,600-5,100 | 100-138, plus keys |
| 40 | 33 / 26 | 6-8 | 3,800-5,300 | 93-128 |
| 60 | 24 / 25 | 6.5-7 | 3,200-4,200 | 70-85 |

- **Too generous:** every run pays 3,200-5,300 coins for 5 Fuel, win or lose. A campaign stage pays 1,100-1,800
  for the same Fuel. Most of it is the wave purse (battle.gd, about line 1383: 20 + 4 x wave coins).
  `tools/dev/economy_check.gd` does not count Horde, so the economy model misses this.
- **Backwards with the kit:** the stage-60 player reaches FEWER waves (24-25) than the stage-20 player (29-32),
  and earns fewer milestone crystals. A stronger player meets tougher bugs and climbs less.
- **Short:** 6-8 minutes, against the 9-12 minutes planned for late kits.
- The hero ends every run at about 90% health. Only the base falls.

### Bounties (4 runs a cell; 12 a kit per hero)

| Kit | Bounties fought | Won (Rook / Ember) | Notes |
|---|---|---|---|
| 20 | stages 17-19 (glass, no ability) | 12/12, 12/12 | the rule hardly matters |
| 40 | stages 37-39 (swift, no refresh, glass) | 12/12, 12/12 | the Swift time limit was met with 75-100 s spare |
| 60 | stages 57-59 (three slots, no pulse, swift) | 2/12, 3/12 | the base falls in waves 4-10, the same as campaign 45-60 |

- **Too easy early, too hard late.** The restriction is meant to be the challenge, but it barely bites.
  The late wall is KNOWN OPEN 1, not the bounty.
- **Rewards vs effort:** 7-15 crystals, barrels, lenses and essence, once. Fair early; out of reach late.

### Today's Mission (14 scenarios, 84 fights)

| Kit | Won | Lowest shield | Hero health, lowest | Pay a win |
|---|---|---|---|---|
| 20 | 28/28 | mostly 70-98% | 79-98% | 1,400-3,200 coins, 4 crystals |
| 40 | 28/28 | 71-96% | 65-98% | 1,800-4,200 coins, 4 crystals |
| 60 | 28/28 | 8-89% | 77-98% | 2,300-5,100 coins, 4 crystals |

- **It cannot be lost.** It was won at stage 59 while campaign stage 60 is won 3 times in 8.
  The modes have no campaign crowd (`_crowd()` returns 1 for them).
- It pays 1.5-2 times a campaign stage in coins.
- **Step 3 ("hero untouched") was never earned.** The hero always takes some hits, so its 2 crystals are
  out of reach in practice.

### Element trials (4 runs a cell)

| Step (bug stage) | Kit 20 | Kit 40 | Kit 60 |
|---|---|---|---|
| 1 (10) | 8/8, nothing lost | 4/4 | 4/4 |
| 2 (20) | 8/8 | - | - |
| 3 (30) | 5/8, shield 8-14% | 8/8 | - |
| 4 (40) | Rook 0/4 | 8/8 | 8/8 |
| 5 (50) | - | 1/8 | 7/8, shield 14-28% |

- The step that matches your stage is easy. One step ahead is a wall. That shape is fine.
- Step 5 at kit 60 is the only real fight. Step 1 loses nothing at all.
- **Rewards vs effort:** rich. 10-40 hero shards a step (a boss stage gives 3), plus coins and essence.
  (Pay taken from promotion.gd, not measured: the sim fought steps 2-5 as replays.)

### Rank trials (4 runs a cell)

| Rank (bug stage) | Opens at pilot Lv | Kit 20 (Lv16) | Kit 40 (Lv30) | Kit 60 (Lv41) |
|---|---|---|---|---|
| 1 Cadet (15) | 3 | 8/8 | | |
| 2 Pilot (30) | 13 | Rook 0/4, Ember 3/4 | | |
| 3 Ace (40) | 18 | (not open) 2/8 | 8/8 | |
| 4 Comet (55) | 23 | | 3/8 | |
| 5 Meteor (60) | 28 | | 1/8 | 8/8, shield 2-13% |
| 6 Nova (60) | 33 | | | 5/8 |
| 7 Pulsar (60) | 38 | | | 6/8 |
| 8-10 (60) | 43-53 | | | about 7/8 each (not open yet at Lv41) |

- **Opens too early:** a rank opens about 10-15 stages ahead of the player who can first take it.
  A Lv16 player can take Pilot (stage-30 bugs); a Lv30 player can take Comet and Meteor (stages 55-60).
- **Uneven:** Pulsar (bug count x2.0) is easier than Nova before it (x2.4).
- Ember beat Rook in most trials (her +20% health passive and the Solar element).
- **Rewards vs effort:** fight coins below a stage, 250 pilot XP and +6% attack, shield and hull for good.
  Worth it; the permanent bonus is the real prize.

## Against Rudy's targets

| Target | Now |
|---|---|
| A challenge everywhere, but fair | Boss Rush, element trials and the bosses: yes. Mission, early Bounties, early Horde: no challenge. Rank trials: unfair (open early). |
| More enemies, not harder hits | Yes: the hero is almost never hit hard; the base falls under numbers. |
| Any levelled favourite hero viable | Mostly. Nyx falls behind from stage 25 and cannot kill Stormheart; Tundra makes Boss Rush very long. |
| AUTO never safer than by hand | **Not measured here.** |
| Rewarded ads only | Nothing in these modes blocks on an ad. Not re-checked in detail. |
| Stage 60 about 1-2 wins in 6, realistic kit | Rook 1/6 (on target). Nyx 0/6 (below). Campaign yardstick run: Rook 2/4, Ember 1/4 (a bit above). |
| Bosses a real fight, not where everyone dies | Yes. Players die in the waves BEFORE the boss, not at her. Stormheart is the exception. |

## PROPOSED tuning list (least risky first)

Nothing below is done. Items marked OPEN 1 wait until Rudy has played (as his notes ask).

| # | Change | Where | Why | Re-measure |
|---|---|---|---|---|
| 1 | Swap or smooth the bug counts of Nova (x2.4) and Pulsar (x2.0) so each rank is a little harder than the one before | promotion.gd, rank counts | Pulsar is easier than Nova | ranks 5-8 at kit 60, 4 runs each, 2 heroes |
| 2 | Today's Mission step 3: "hero above 75% health" instead of "untouched" | promotion.gd, daily steps | 2 crystals nobody can earn | the 14 scenarios once at kit 40 |
| 3 | Rank trials open later: pilot level that matches the trial's stage (for example Pilot at Lv20, Comet at Lv33, Meteor at Lv38) | promotion.gd, open levels | stop the early wall; the trial is met at the right time | ranks 2-5 at the new opening kit |
| 4 | Horde wave purse halved (20 + 4 x wave -> 10 + 2 x wave), and Horde added to the economy check | battle.gd ~1383, tools/dev/economy_check.gd | Horde pays 3x a stage for the same Fuel, every run | economy_check with Horde; Horde coins at kits 20/40/60 |
| 5 | Bounty rules bite harder: Swift limit 300 s -> about 220 s; Glass a bit glassier | bounties.gd | 48 of 48 won early, the rule did nothing | kits 20 and 40, 4 runs a bounty |
| 6 | Today's Mission gets a mild crowd (for example half of the campaign's crowd), so a late Mission can be lost now and then | battle.gd `_crowd()` for the daily | 84 of 84 won, even at stage 59 | the 14 scenarios, 3 runs each, kits 40 and 60 |
| 7 | Boss Rush pair health grows a little slower after round 20 (LATE_HP 1.22 -> about 1.15), or a soft time cap per round | bossrush.gd | Tundra's runs reach 36 minutes | Tundra and Rook at kits 40/60, 4 runs |
| 8 | Horde and Boss Rush scale from a fixed stage band instead of your best stage, so a stronger kit climbs higher | horde.gd, bossrush.gd | a stage-60 player climbs less than a stage-20 player | Horde and Boss Rush at kits 20/40/60, 4 runs, 3 heroes. **Biggest change; do last.** |
| 9 | Stormheart's health about -10% in BOSS_TUNE, only after Nyx's single-target fix (KNOWN OPEN 3) | battle.gd BOSS_TUNE | 248 s for Rook, never killed by Nyx | stage 50, 6 runs, Rook, Nyx, Sparks. OPEN 1/3 first |
| - | Late Bounties and stages 45-60 | KNOWN OPEN 1 | these losses are the waves, not the modes | after Rudy's test run |

## What was not measured, and how sure

- **Not measured:** AUTO; heroes other than Rook, Ember, Sparks, Tundra, Nyx (and Nyx only in campaign);
  Boss Rush coin and milestone pay (taken from BALANCE.md); Elite; the Expeditions (see REVIEW-modes-2.md);
  a phone; a person playing.
- **How sure:** 4 runs a cell in most modes, 6 in the campaign, 1 per Mission scenario.
  So 1 win against 2 is noise; 0-1 against 5-6 is real. The big findings (Mission cannot be lost, Horde pays 3x,
  early Bounties always won, Horde flat with the kit, the base and not the hero ends fights) are solid.
- **Bent numbers:** the sim's economy kit leaves large sums unspent at some stages (20,000-35,000 coins at
  stages 45-55), so late results may understate a player who spends everything.
  The element trial pay is read from the code, not measured.

## Decisions for Rudy (my pick first)

1. **Horde pay.** (a) Halve the wave purse so Horde is good money but not 3x a stage. *My pick.*
   (b) Keep it, but pay the purse only on your best run of the day. (c) Leave it.
2. **Today's Mission.** (a) Give it a little bite (a mild crowd) and make step 3 "hero above 75%". *My pick.*
   (b) Keep it a relaxed daily ritual that cannot be lost, only fix step 3.
3. **Rank trials.** (a) Open each rank at the pilot level where its stage is fair. *My pick.*
   (b) Keep them early as a stretch goal for players who want a wall.
4. **Horde and Boss Rush with a better kit.** (a) Rebuild them so a stronger kit climbs higher (a bigger job,
   after OPEN 1). *My pick.* (b) Accept that they measure skill at your own level, not your kit.
