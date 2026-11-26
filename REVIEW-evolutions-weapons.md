# Evolutions on every weapon (2026-11-25)

REVIEW-evolutions.md balanced the evolutions for Rook with his pistol only. This is the same check for
the other three weapons: the twin pistols, the rifle (the stream) and the launcher. About 3,900 fights
by the test player. Only evolution numbers changed. No weapon, no stage and no bug was touched.

Words used below:
- **Share** = the part of ALL the damage of a fight that one evolution did, when it was the ONLY
  evolution of that fight (taken about 20 seconds in).
- **Shield low** = the lowest the base shield got in a fight (100% = never touched).
- Two numbers in a cell = stage 30 / stage 45.
- The test player steers by hand with a fair kit for the stage.

## The short version

1. **The weapon decided how good an evolution was.** With the launcher, Storm Volley did 25% of all
   damage; with the twin pistols 7%. Flak Wall did 12% with the pistol and 2% with the twins. Cluster
   Storm did 15% with the launcher and 6% with the twins.
2. **Why:** what an evolution does is counted in "one of the hero's shots". One shot is a small thing on
   the twins (two small balls) and the rifle (a fast stream of small bolts), and a huge thing on the
   launcher (one big shell). So the same evolution was weak on two weapons and strong on the third.
3. **The fix:** each evolution now has its own factor per weapon, on the thing the evolution does
   itself. After it, every evolution lands within about 3 points of its pistol value on all four
   weapons. That is as close as 12 fights can measure.
4. **Read this before the tables: the "12 to 22%" line of the last review no longer fits the game.**
   Since that review the bosses were given far more health (a separate job, merged after it). A boss
   fight is now a big part of all the damage of a stage, and evolutions that work on crowds (Cluster
   Storm, Prism Shot, Thunder Lance) do nothing to a lone boss. So the SAME pistol evolutions that
   measured 21% then measure 7 to 10% now. I checked this: with the boss health set back, Cluster Storm
   reads 16% and Prism Shot 23% again. They are as strong against the waves as that review left them.
   So I used **the pistol as the yardstick** and brought the other three weapons to it. I did not raise
   everything back up to 12 to 22%: that would make every stage easier. It is your call (see "For you
   to decide", 1).
5. **Both known faults are fixed** (Split Shot wiping Flak Wall; the drone bonus counted twice in the
   Guard Wing base card and the Carrier Strike bond). The first one had a side effect worth knowing:
   see "Flak Wall" below.
6. **Stages did not get easier with the pistol, and none became unwinnable.** With the twins and the
   rifle they are a little safer (their evolutions were weak before). Table 3.

## Table 1. BEFORE: each evolution alone, Rook, by weapon

12 fights a cell. Share of all damage, stage 30 / stage 45.

| Evolution | Pistol | Twin pistols | Rifle | Launcher |
|---|---|---|---|---|
| Storm Volley | 15% / 15% | **7% / 7%** | 19% / 16% | **24% / 26%** |
| Railshot | 13% / 6% | **5% / 5%** | 7% / 7% | 9% / 9% |
| Thunder Lance | 7% / 9% | 7% / 12% | 4% / 15% | 7% / 13% |
| Flak Wall | 10% / 14% | **2% / 4%** | **5% / 9%** | **4% / 7%** |
| Hunter Swarm | 11% / 11% | 11% / 10% | 11% / 11% | **21% / 15%** |
| Guardian Wing (the wingmen) | 9% / 4% | 4% / 3% | 5% / 5% | 8% / 6% |
| Cluster Storm | 11% / 10% | **5% / 7%** | **5% / 9%** | 12% / **18%** |
| Prism Shot | 7% / 7% | 6% / 11% | 6% / 8% | 8% / **16%** |
| Crossfire (his signature) | 20% / 20% | 20% / 20% | 20% / 20% | 20% / 20% |

Bold = clearly out of line with the pistol. The signature is the same everywhere, because it is a plain
"+25% damage".

## Table 2. AFTER: each evolution alone, Rook, by weapon

12 fights a cell (Flak Wall 16). Where the pistol's rules did not change, its "after" is simply a second
measurement of the same thing, so the gap between table 1 and table 2 in that column shows the noise
(up to about 4 points).

| Evolution | Pistol | Twin pistols | Rifle | Launcher |
|---|---|---|---|---|
| Storm Volley | 19% / 19% (not changed) | 15% / 16% | 15% / 14% (not changed) | 14% / 15% |
| Railshot | 9% / 7% (not changed) | 8% / 9% | 7% / 12% | 10% / 9% (not changed) |
| Thunder Lance | not changed, see table 1 | not changed | not changed | not changed |
| Flak Wall | 16% / 18% | 15% / 14% | 14% / 15% | 13% / 14% |
| Hunter Swarm | 12% / 10% (not changed) | 11% / 10% (not changed) | 10% / 10% (not changed) | 15% / 10% |
| Guardian Wing (the wingmen) | 8% / 4% (not changed) | 7% / 4% | 5% / 6% | 8% / 4% |
| Cluster Storm | 7% / 10% (not changed) | 8% / 11% | 9% / 11% | 11% / 15% |
| Prism Shot | 7% / 9% (not changed) | 7% / 12% (not changed) | 5% / 9% (not changed) | 5% / 14% |
| Crossfire | not changed, 20% everywhere | | | |

No evolution is a dead pick on one weapon and the best pick on another any more. What is left is the
difference BETWEEN evolutions, which is the same on every weapon: Storm Volley, Flak Wall and the
signature sit at 14 to 20%, the rest at 7 to 12% (see "the short version", 4).

### Other heroes (after the changes; 12 fights a cell)

| Evolution | Sparks, twin pistols | Frost, rifle (stage 30 only, see below) | Ember, launcher |
|---|---|---|---|
| Storm Volley | 16% / 16% | **28%** | 6% / 11% |
| Railshot | 13% / 9% | 8% | 6% / 9% |
| Thunder Lance | 7% / 8% | 6% | 7% / 10% |
| Flak Wall (measured one step before its final numbers) | 10% / 7% | 18% | 5% / 7% |
| Hunter Swarm | 19% / 14% | 12% | 6% / 8% |
| Guardian Wing | 7% / 6% | 6% | 3% / 4% |
| Cluster Storm | 11% / 11% | 10% | 9% / 16% |
| Prism Shot | 7% / 7% | 4% | 7% / 15% |
| Their signature | 20% / 20% | 19% | 8% / 13% |

- **Sparks with the twins** reads like Rook with the twins. Hunter Swarm is a little higher on him.
- **Ember with the launcher** reads low across the whole column, her signature too (8% where everyone
  else has 20%). That is not the weapon: her fire does more than half of her damage, and no evolution
  gets credit for fire. Measured against her own signature, her evolutions are in the same order as
  Rook's with the launcher.
- **Frost with the rifle:** Storm Volley reads 28% at stage 30, against 15% for Rook with the same
  rifle. I could not explain it for certain. Most likely it is the Burst Fire card (see "For you to
  decide", 3). Not changed.
- **Frost with the rifle loses stage 45 nearly every time** (1 win in 12 with no evolution, 1 to 6 wins
  in 12 with one). Shares from fights that end early mean little, so I left his stage 45 out. This is a
  hero and weapon problem, not an evolution problem, and outside this job. The same goes for **Sparks
  with the twins at stage 30** (1 win in 12 with no evolution, 0 to 5 in 12 with one evolution).

## Table 3. Whole stages, nothing forced

The test player takes whatever evolutions come up. Rook. "Before" and "after" were both run today on
the same game, old numbers against new numbers.

| Stage | Weapon, player | Before: won | Before: shield low | After: won | After: shield low |
|---|---|---|---|---|---|
| 8 | pistol, hand | 12 / 12 | 87% | 12 / 12 | 76% |
| 20 | pistol, hand | 44 / 48 | 19% | 37 / 48 | 15% |
| 30 | pistol, hand | 12 / 12 | 38% | 12 / 12 | 29% |
| 45 | pistol, hand | 24 / 24 | 69% | 12 / 12 | 69% |
| 60 | pistol, hand | 48 / 48 | 59% | 46 / 48 | 50% |
| 20 | pistol, AUTO | 34 / 36 | 21% | 29 / 36 | 22% |
| 45 | pistol, AUTO | 11 / 12 | 52% | 12 / 12 | 52% |
| 30 | twins, hand | 12 / 12 | 57% | 12 / 12 | 58% |
| 45 | twins, hand | 12 / 12 | 63% | 12 / 12 | 71% |
| 30 | rifle, hand | 11 / 12 | 45% | 12 / 12 | 56% |
| 45 | rifle, hand | 11 / 12 | 34% | 12 / 12 | 43% |
| 30 | launcher, hand | 12 / 12 | 77% | 12 / 12 | 74% |
| 45 | launcher, hand | 12 / 12 | 89% | 12 / 12 | 94% |

How to read it:
- **Stage 8 and stage 20 with the pistol run exactly the same rules before and after.** None of the
  evolutions I changed is open that early with a pistol in hand (I checked which ones came up: Storm
  Volley, Railshot, Thunder Lance and the signature, all four untouched for the pistol). So the gap at
  stage 20 (44 of 48 against 37 of 48 by hand, 34 of 36 against 29 of 36 on AUTO) is luck between two
  sets of fights of the same thing. It is a bigger swing than I expected, and it is the honest size of
  the noise at that stage: stage 20 is a boss stage that the test player wins about 5 times in 6.
- **Stage 60 with the pistol** lost 2 fights of 48 where it lost none of 48, and the shield sat 9
  points lower. The pistol's Flak Wall is the only thing that changed for it. Not easier; if anything a
  touch harder.
- **Twins and rifle** are a little safer than before (the shield about 10 points higher at stage 45,
  no fight lost). That is the intended effect: their evolutions were the weak ones.
- **Launcher**: the same as before. It was already the safest weapon and still is.

## Every number changed

All in battle.gd, in the evolution block (the new table is called EVO_CLASS). "x 1.8" means that part
of the evolution hits 1.8 times as hard as it does with the pistol.

| Evolution | What the factor is on | Pistol | Twins | Rifle | Launcher |
|---|---|---|---|---|---|
| Railshot | the beam | 1 | x 2.6 | x 1.8 | 1 |
| Storm Volley | the fan of bolts | 1 | x 1.5 | 1 | 1 |
| Storm Volley | its extra burst shot | as before | the twins also fire 10% faster (new) | as before | the small shell it adds hits at half strength (new) |
| Flak Wall | its own two side shots | x 0.65 | x 4.5 | 1 | x 2.0 |
| Hunter Swarm | a hunter's drilling | 1 | 1 | 1 | x 0.6 |
| Guardian Wing | a wingman's shot | 1 | x 1.6 | x 1.3 | x 0.75 |
| Cluster Storm | a homing shard | 1 | x 1.8 | x 1.4 | x 0.6 |
| Prism Shot | a split bounce | 1 | 1 | 1 | x 0.75 |

Thunder Lance, Afterburner and the six signatures: no change. Their shares were already about the same
on all four weapons.

Why Storm Volley needed two extra rules: most of it is the extra burst shot, and that is a different
thing on each weapon. On the pistol it is one more shot in a burst. On the twins it is one more ball
among three, and it slows the trigger, so it was worth almost nothing. On the launcher it is a whole
extra shell.

### Flak Wall (fault 1, and what it uncovered)

- **The fault:** taking the Split Shot card after Flak Wall threw away Flak Wall's two side shots. Fixed:
  the card now adds its own side shots to Flak Wall's two.
- **What it uncovered:** this happened in about half of the test fights, so every earlier Flak Wall
  number was an average of "working" and "silently switched off". When it always works, the pistol's
  Flak Wall does about 20% of all damage, not 12%. And its two side shots also sped up with every level
  of the Split Shot card.
- **What I did:** Flak Wall's own two side shots now always fire on every 4th volley, whatever the Split
  Shot card's level (the card's own side shots still speed up with the card). And with the pistol they
  hit at 65% of what they did. Result: 16 to 18% with the pistol, 13 to 15% on the other three. It is
  now steady in every fight, where before it was either about 20% or nothing.

### Guard Wing base card and Carrier Strike bond (fault 2)

Both shots had the drone's bonuses multiplied in twice (once when fired, once when they hit). Now once.
So that a plain Hangar gives exactly what it gave before, the base numbers moved: the Guard Wing shot
from 0.6 to 0.72 of a hero shot, a Carrier Strike missile from 2.5 to 3.0. What changes for a player:
with Drone Barrage at its top level these two no longer hit about eight times too hard.

### The test player (tools/balance_sim.gd)

One new switch, SIM_EVO_FORCE=1: it takes the wanted evolution even when the hero's level has not
unlocked it yet. At stage 30 the test kit's Rook is level 26, and Cluster Storm (level 28) and Guardian
Wing (level 30) were not open, so they could not be measured there without it.

## For you to decide

1. **Do you want the weaker evolutions raised?** By today's measure Railshot, Thunder Lance, Hunter
   Swarm, Guardian Wing, Cluster Storm and Prism Shot do 7 to 12% each on every weapon; Storm Volley,
   Flak Wall and the signatures 14 to 20%. The low ones are low because the long boss fights dilute them,
   not because they are weak against the waves: Prism Shot and Thunder Lance still give the safest
   shield of all single picks with the pistol at stage 30 (shield low 37% and 35%, against 7% with no
   evolution). Raising them would make the waves easier. If you want it anyway, the clean way is to make
   them do something to a boss. Not done.
2. **Flak Wall with the pistol** is now reliable and sits at 16 to 18%. If that is more than you want,
   the 0.65 is the number to lower.
3. **Storm Volley depends on the Burst Fire card, on every weapon.** With no Burst Fire card its one
   extra shot nearly doubles the pistol's burst (1 shot becomes 2): about 30% of his shots. With Burst
   Fire at its top it is a fifth shot among four: under 10%. So it is strongest for the player who did
   NOT build toward it. That is the opposite of point 6 in the last review, and probably what is behind
   Frost's 28%. A fix would be a rule change (for example: Storm Volley adds a fixed share of a burst),
   so I left it.
4. **Frost with the rifle at stage 45 and Sparks with the twins at stage 30 lose nearly every fight**
   with a fair kit and a single evolution (see above). With all their evolutions they may be fine; I did
   not run that. Worth a look in the heroes job.
5. Still open from the last review, untouched here: Afterburner does nothing without the Overdrive card;
   the rings, the wall and the rods are close to decoration; an evolution on top of its own card goes
   over the line.

## What I did NOT test

- **Nothing was on a phone.** Nothing was looked at in a picture either: these are number changes only.
- **Hollow and Nyx** were not run at all. Sparks only with the twins, Frost only with the rifle, Ember
  only with the launcher. None of the other heroes "before" the changes.
- **Only stages 30 and 45** for the single-evolution tables.
- **Thunder Lance and the signatures** were measured before only; I did not change them, so I did not
  run them again. **Afterburner** was not measured by weapon (it does nothing without the Overdrive
  card, as the last review found).
- **The other heroes' Flak Wall** was measured one step before its final numbers (the rhythm rule and
  the last two factors came after). Rook's four Flak Wall cells are on the final numbers.
- **The two fault fixes were not driven in a test of their own.** The Flak Wall fix shows in the numbers
  (the pistol's Flak Wall jumped from 12% to 21% the moment the card stopped wiping it). The Guard Wing
  and Carrier Strike fix is by reading the code: the test player's base has no Hangar, so those two
  never fire in its fights.
- **Weapon levels and chips:** only what the fair kit has for the stage (weapon level 14 at stage 30),
  with the weapon's own chips. A much higher weapon level, or other chips, was not tried.
- **Whole stages with the other heroes** were not run, and whole stages with the twins, rifle and
  launcher only at 30 and 45.
- **Noise.** A share from 12 fights moves by up to 4 points between two runs of the same thing, and a
  win count at stage 20 by more than I would like (see table 3). Differences smaller than that between
  two weapons in table 2 mean nothing.
- The final game check (smoke) ends "SMOKE OK".

## How the runs were done

Every run had its own save folder (all named "skybound_sweep_wpn_..."), deleted afterwards. The real
save was never touched.
