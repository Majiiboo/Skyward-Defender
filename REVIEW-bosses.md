# Bosses: what was wrong, what they do now (2026-11-25)

Rudy: "Make sure the bosses are actual bosses and you kind of hit some milestone when you beat them,
but also they are a challenge ... an animation of them when they first come in." And later: "they can
put a target on you and shoot you specifically no matter where you are on the screen ... their shots
should be calculated."

All numbers below come from the test player ("human" = plays by hand, with the kit a sensible player
has at that stage), 2 or 3 fights a stage. Three fights is a small sample: read the numbers as "about".

## What was wrong

**The bosses died in a few seconds.** By the last wave the hero holds a dozen cards and two or three
evolutions, and the boss had the health of a slightly bigger bug.

| Stage | Boss | Seconds it lasted | Hero's health lost to it | Lowest shield during it |
|---|---|---|---|---|
| 5 | young Hive Mother (mini) | 4 | 0% | 93% |
| 10 | Hive Mother | 8 | 0% | 66% |
| 15 | Wrecker (mini) | 2 | 0% | 99% |
| 20 | Salvage Queen | 3 | 0% | 100% |
| 25 | Smelter (mini) | 1 | 0% | 99% |
| 30 | Caldera Queen | 2 | 0% | 100% |
| 40 / 50 / 60 | Hive Mother | 2 / 4 / 5 | 0-3% | 95-100% |

Three more things found on the way:
- Only the Hive Mother ever fired at the hero. The Salvage Queen and the Caldera Queen only released helpers.
- Every shot of the Hive Mother that missed the hero landed on the base. In a longer fight that alone
  took the whole shield in a minute while the hero was never touched. It was not a choice the player
  could do anything about.
- The boss arrival sound was started again on every frame while a boss hovered.

## What a boss does now

**Health.** On a boss stage (every 5th) the boss has its own health dial, which grows with the stage,
because the hero's end-of-stage firepower grows faster than bug health. A young boss in the middle of
an ordinary stage, in Horde and in Boss Rush is unchanged: how hard an ordinary stage is stays your dial.

**Attacks, in a fixed round with a warning before each** (all three planet bosses; shots are the
Hive Mother's goo, the Queen's rivets, the Caldera Queen's lava):
1. AIMED: a thin ring closes on the hero and follows him (1.15 s on planet 1, down to 0.8 s later), a
   thin line runs from the boss to it, both in the boss's colour, no words. Then the ring stops, a
   little ahead of where he is heading, turns white, and 0.3 s later two fast shots (three when she is
   angry) fly to that spot. Moving after the ring stops dodges it; standing still does not.
2. FAN: a spread of five slow shots (seven when angry).
3. AIMED again.
4. HER OWN: the Hive Mother's poison, the Salvage Queen's quick burst of rivets, the Caldera Queen's
   wide rain of lava across the whole sky.
5. AT THE BASE: the same ring, on the dome, then a volley of five at the base.
6. FAN.
Between attacks she still releases her helpers (her weak point is open then, as before) and, under
half health, launches kamikazes.
- A shot aimed at the hero that misses now dies on the force field without hurting the base. Only the
  volley she aims at the base hurts it.
- A mini-boss (young Hive Mother, Smelter) knows a small fan and, every third attack, one aimed shot.
  The Wrecker is unchanged in what it does (it grabs a pod); it only lives longer.
- The autopilot (AUTO) and the test players treat a ring that has stopped as a danger and move out.

**The entrance (planet bosses, stage 10, 20 ... 60), 2.6 seconds.** The bugs on the field scatter off
to the sides (they come back with the rest of the wave), every shot in the air is gone, the sky dims,
a shaft of light in her colour falls from the top and she comes down slowly, drawn half again as big,
while the screen trembles and the phone buzzes. Warning stripes slide in across the top and the
bottom. Her NAME lands once, large, between two thin lines. Her health bar slides in and fills. Then a
ring of light, the stripes leave, and the fight is on. She cannot be hurt until then, and nothing is
left on the field that could hurt the hero. It is the same length on a replay. The only new text is
her name.

**The little introduction (mini-bosses, and a young boss mid-stage), 1.3 seconds.** One stripe with
the name on it slides across under the top bar. The fight does not stop.

**The defeat (planet bosses).** Her last health goes: a beat of slow motion, a chain of bursts runs
across her body for 1.3 seconds, quickening, then she bursts in a white flash and her pieces fly
(the artist's own pieces: wings, claws, arms, chunks). Every small bug left dies with her, the rest of
the wave is called off, and a rain of coins and gems is thrown high and flies to the hero. Then the
stage ends as it always did.

**The milestone: a BOSS TROPHY.** The first time each planet boss stage is cleared in Standard, once:

| Stage | Trophy |
|---|---|
| 10, 20, 30 | 40 crystals + 1 Epic key |
| 40, 50 | 60 crystals + 1 Epic key |
| 60 | 100 crystals + 6,000 coins, 2 Void Cores and a lens (a Legendary chest's worth) |

It shows on the win screen as its own gold line, "BOSS TROPHY", with the rewards as icons. It is
written in the save as "boss_trophies" and cannot be paid twice (the smoke test checks this). Elite,
bounties and the other modes do not pay it.

## Before and after

| Stage | Boss | Seconds before | Seconds now | Won (fair kit) | Lowest hero health during it | Lowest shield during it |
|---|---|---|---|---|---|---|
| 5 | young Hive Mother | 4 | 18-26 | 4 of 4 | 100% | 95-100% |
| 10 | Hive Mother | 8 | 50-56 | 8 of 8 | 83-100% | 49-59% |
| 15 | Wrecker | 2 | 24-35 | 4 of 4 | 64-83% | 55-91% |
| 20 | Salvage Queen | 3 | 44-48 | 7 of 8 (the loss came before the boss) | 47-90% | 75-80% |
| 25 | Smelter | 1 | 18-26 | 4 of 4 | 85-92% | 92% |
| 30 | Caldera Queen | 2 | 51-68 | 8 of 8 | 78-80% | 72-85% |
| 40 | Hive Mother | 2 | 75 | 2 of 2 | 75% | 87% |
| 60 | Hive Mother | 5 | 70-78 | 4 of 4 | 72-80% | 87% |

- AUTO with a fair kit: won stages 10, 20 and 30, two of two each, the boss in 48-51 seconds.
- A kit eight stages behind: at stage 10 by hand it won 4 of 6 with the shield at 0%; on AUTO it lost
  3 of 3 (the boss was reached every time and beaten once). At stages 20 and 30 a kit that far behind
  never reaches the boss: it loses in waves 3 to 5, as before this work.
- Stage 50 was not measured: the test kit loses it in waves 4-5 for a reason of its own (it spends
  its coins on the fifth ascend), with or without this work.

**Honest reading.** The bosses now last as long as asked and a fair kit wins. But the test player
dodges better than a person: it is rarely pushed below half health, so "clearly threatened" is proven
for the Salvage Queen (hero down to 47%) and for the Hive Mother at stage 10 (shield down to about
half), and only partly for the others. A real thumb will be hit more often than the test player. I
left the attack numbers on the gentle side for that reason; they are one dial each (below) once you
have felt it on the phone.

## The dials (battle.gd)

| Name | Was | Now | What it does |
|---|---|---|---|
| BOSS_STAGE_HP | (new) | 25 | health of a boss on a boss stage, times its listed health |
| BOSS_CURVE | (new) | x0.8 at stage 5, 0.95 at 10, 2.3 at 20, 2.55 at 30, 3.8 at 40, 3.6 at 50, 3.4 at 60 | how that grows by stage |
| BOSS_HP | 3.4 | 3.4, now only for young bosses mid-stage, Horde, Boss Rush | unchanged |
| BOSS_WALL | 1.5 | 1.5 | the planet boss on top (unchanged) |
| MINI_HP | 0.48 | 0.48 | a mini-boss's share (unchanged) |
| HM_EVERY | 3.6 s | 2.7 s | seconds between a boss's attacks (it used to be the Hive Mother's only) |
| BOSS_ROUND / BOSS_ROUND_MINI | (new) | aim, fan, aim, special, base, fan / fan, aim, fan | the order of attacks |
| BOSS_LOCK | (new) | 1.15, 1.0, 0.9, 0.85, 0.8, 0.8 s by planet | how long the ring follows him |
| BOSS_LOCK_HOLD | (new) | 0.3 s | from the ring stopping to the shot |
| BOSS_LOCK_LEAD | (new) | 0.22 s | how far ahead of him the ring stops |
| BOSS_AIM_SPEED | (new) | 470 | speed of an aimed shot |
| BOSS_LAY | (new) | 1.0 | time between broods (1 = as before) |
| BOSS_ENTER_T / BOSS_INTRO_T | (new) | 2.6 s / 1.3 s | the entrance / the little introduction |
| BOSS_DIE_T | (new) | 1.3 s | the chain of bursts before she bursts |

The test player has matching switches (SIM_BOSS_STAGE_HP, SIM_BOSS_HP, SIM_BOSS_WALL, SIM_MINI_HP,
SIM_BOSS_ATK, SIM_BOSS_LAY) and prints a "boss" line after every fight.

## Not tested

- Nothing on a phone: not the buzz, not how the entrance feels, not whether a thumb can dodge the ring.
- Sound: nobody has heard it.
- Stage 50, Elite boss stages, a bounty on a boss stage, the Expedition boss stop.
- Boss Rush and Horde were left on the old boss health on purpose and not run. Their bosses do get the
  new attacks.
- The Wrecker's longer life (24-35 s) was measured, but not looked at in a picture beyond its introduction.
- The "NEW ENEMY" card for a boss met for the first time now waits until the entrance is over: read in
  code, not seen in a picture.
- The Salvage Queen and Caldera Queen defeat and win screen were not captured (the Hive Mother's were).
- Planets 4 to 6 reuse the Hive Mother, so her name comes up three more times.

## Art that would make the bosses better (one line each, for a brief)

1. An ENRAGED version of each planet boss (Hive Mother, Salvage Queen, Caldera Queen): the same body
   with cracks and glowing seams, for under half health.
2. A boss DEATH EXPLOSION sheet: 8 frames of a large burst on black, plus one white-hot core flash.
3. A WARNING-STRIPE strip that tiles sideways, in the game's style, replacing the code-drawn stripes.
4. A TARGET MARK: a small ring with four ticks, on black, white so the game can tint it per boss.
5. Boss SHOTS per boss, larger than the small bugs' shots: a heavy rivet for the Queen, a lava
   mortar for the Caldera Queen, and a longer goo glob for the Hive Mother.
6. A BOSS TROPHY icon per planet boss (three), for the win screen line and later a trophy shelf.
7. A WRECKER grab effect and its own shot, so the mini-boss can get an aimed attack too.
8. Their own bosses for planets 4, 5 and 6, so the Hive Mother does not return three times.
9. A boss NAME PLATE: a dark banner with thin lines for the name to land on.
