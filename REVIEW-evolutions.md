# Evolutions review (2026-11-25)

About 3,000 fights played by the test player on dev369. Four evolutions had numbers changed; nothing
else in the game was touched. Every evolution still does on screen what it did; only how hard it hits
changed (and Storm Volley's bursts are one shot shorter).

Words used below:
- **Share** = the part of ALL the damage dealt in a fight that one evolution did, when it was the ONLY
  evolution of that fight (the test player takes it about 20 seconds in, at its first evolution pick).
- **Shield low** = the lowest the base shield got in a fight (100% = never touched, 0% = gone).
- The test player steers by hand with a fair kit for the stage: Rook with his pistol, unless it says otherwise.

## What was wrong

1. **Nobody could see how strong an evolution was.** The fight counted all of it as "the hero". Now every
   evolution has its own line in the damage list on the end screen, under its own name, and the test
   player prints it for every fight. (That list also left out chain sparks, blast damage and shatters.
   They are now in the hero's line.)
2. **Three were too strong on their own.** Storm Volley did 36% of all the damage in a stage-30 fight,
   Prism Shot 31%, Cluster Storm 23%. The line I worked to: about 10 to 18% each, none much above 22%.
3. **Most of an evolution's strength is not the thing you see.** Storm Volley's fan did 3%; the other 33%
   was its two extra burst shots and a +15% fire rate the card never mentions. A signature is its +25%
   damage (18 of its 19 points); the ring does 0 to 3%. Thunder Lance is mostly its extra pierce (16 of
   19); the rods do 4%. Flak Wall is its two side shots (16 of 17); the wall itself does under 1%.
4. **Guardian Wing looked weak and was not.** Its wingmen did only 5%, but it also mended 1% of the shield
   every second, which made it one of the safest picks. And the drone's bonuses were multiplied into a
   wingman's shot twice.
5. **Afterburner does nothing unless you already hold the Overdrive card.** With Overdrive it is worth
   about 7%, all from the longer Overdrive; the burning wake does under 1%.

With the usual five or six evolutions in a fight, they did about half of all the damage together (47 to
54% at stages 20 to 60). Now 39 to 48%. Only about 10 points of that is what you see; the rest is their
plain numbers.

## What I changed

| Evolution | Before | After |
|---|---|---|
| **Storm Volley** | Bursts grow by two shots, plus a hidden +15% fire rate. Share 36%. | Bursts grow by ONE shot, no hidden fire rate. Share 19%. The fan is untouched. The card text now says "one shot". |
| **Prism Shot** | Each of the two split bounces carries half of the shot. Share 31%. | Each carries a quarter. Share 21%. |
| **Cluster Storm** | A homing shard hits as hard as a plain shard. Share 23%. | It hits at 85%. Share 21%. (I tried 70% first: at stage 30 the chain of bursts died and it won only 17 fights of 24, so I went back up.) |
| **Guardian Wing** | Mends 1% of the shield a second. The drone's bonuses counted twice in a wingman's shot. | Mends 0.5% a second. Bonuses counted once. Taken alone the wingmen hit exactly as before (6 to 7%). With Drone Barrage at its top, a wingman's shot is now worth about 8 hero shots, not 38. |
| Railshot, Thunder Lance, Flak Wall, Hunter Swarm | 12%, 19 to 24%, 17%, 10% | Not changed: inside the line. |
| The six signatures | 17 to 21% | Not changed: inside the line. |
| Afterburner | 0% | Not changed: numbers cannot fix it (see "For you to decide"). |

## Table 1. Each evolution alone: share of all damage

12 fights a cell, 24 for the changed ones. For the evolutions I did not change, "before" and "after" are
two measurements of the same thing, so the gap between them is the noise.

| Evolution | Stage 30: before | Stage 30: after | Stage 45: before | Stage 45: after | Shield low alone, after (30 / 45) |
|---|---|---|---|---|---|
| **Storm Volley** | 36% | **19%** | 36% | **22%** | 43% / 60% |
| **Prism Shot** | 31% | **21%** | 22% | **13%** | 43% / 46% |
| **Cluster Storm** | 23% | **21%** | 20% | **19%** | 45% / 59% |
| **Guardian Wing** (the wingmen; the mend is extra) | 6% | **7%** | 5% | **4%** | 51% / 73% |
| Thunder Lance | 19% | 24% | 15% | 14% | 58% / 62% |
| Flak Wall | 17% | 16% | 16% | 19% | 49% / 72% |
| Railshot | 12% | 12% | 9% | 9% | 36% / 54% |
| Hunter Swarm | 10% | 8% | 11% | 11% | 31% / 83% |
| Afterburner | 0% | 0% | 0% | 0% | 11% / 49% |
| Afterburner, holding Overdrive | not counted | 7% | not counted | 8% | 4% / 48% |
| No evolution at all | - | - | - | - | 15% / 42% |

Before the changes the shield low alone was: Storm Volley 44% / 66%, Prism Shot 65% / 74%, Cluster Storm
53% / 65%, Guardian Wing 60% / 75%. With no evolution, stage 30 is won 13 times in 24.

The signatures, each with its own hero (24 fights a cell; not changed):

| Hero, signature | Share (30 / 45) | Of which the ring | Shield low with it (30 / 45) | With no evolution (30 / 45) |
|---|---|---|---|---|
| Rook, Crossfire | 20% / 19% | 2% / under 1% | 18% / 71% | 15% / 42% |
| Sparks, Storm Coil | 21% / 19% | 3% / under 1% | 23% / 83% | 8% / 68% |
| Frost, Absolute Zero | 18% / 18% | slows only | 22% / 22% | 25% / 10% |
| Hollow, Event Horizon | 19% / 19% | under 1%, and about 4% of his health back in a whole fight | 59% / 66% | 48% / 38% |
| Nyx, Blood Moon | 19% / 19% | marks only, about nothing | 56% / 72% | 34% / 60% |
| Ember, Inferno | 17% / 18% | under 1% | 19% / 31% | 15% / 19% |

With the ring left on and the +25% taken away, a signature measured about the same as no evolution at
all (12 fights a hero and stage; two of the twelve cells read higher, which I would not trust on 12
fights). So the rings that slow, heal and mark are not worth more than a damage evolution: they are
worth close to nothing.

## Table 2. Whole stages, nothing forced

The test player takes whatever evolutions it usually takes (five or six from stage 20). Before: 36 fights
a stage. After: 24 fights a stage, 48 for stages 8 to 20.

| Stage | Player | Before: won | Before: shield low | After: won | After: shield low |
|---|---|---|---|---|---|
| 8 | hand | 36 / 36 | 81% | 48 / 48 | 81% |
| 12 | hand | 36 / 36 | 55% | 48 / 48 | 45% |
| 20 | hand | 36 / 36 | 35% | 45 / 48 | 34% |
| 30 | hand | 36 / 36 | 56% | 24 / 24 | 53% |
| 35 | hand | 30 / 36 | 39% | 22 / 24 | 42% |
| 45 | hand | 36 / 36 | 69% | 24 / 24 | 71% |
| 60 | hand | 35 / 36 | 53% | 24 / 24 | 57% |
| 20 | AUTO | 34 / 36 | 36% | 43 / 48 | 25% |
| 45 | AUTO | 36 / 36 | 60% | 24 / 24 | 60% |

The game is not easier anywhere. It is a little harder at stage 12 (shield low 55% to 45%, still always
won) and around stage 20: by hand it now loses about 1 fight in 16 where it lost none in 36, on AUTO 1 in
10 where it lost 1 in 18. That is Storm Volley: up to stage 20 it is one of only a few evolutions a
player has. No stage became unwinnable, so I did not touch stage difficulty. The small rises at 35, 45
and 60 are inside the noise: the same setting measured twice gave 24% and then 40% at stage 20.

## For you to decide

1. **Afterburner.** A player without the Overdrive card can be offered it, take it, and get nothing. Even
   a wake twice as wide, lasting twice as long and burning six times harder did under 2%: the wake lies
   where the hero has been, and bugs are not there. Simplest fix: let Afterburner bring an Overdrive of
   its own when you have none (as Thunder Lance brings its own pierce). That is a small behaviour change,
   so I left it for you.
2. **The signature rings are close to decoration**, and so are Flak Wall's wall and Thunder Lance's rods.
   If you want what you see to carry the evolution, power has to move from the plain number into the
   effect (for example +20% damage and a ring three times as strong). Your call; not done.
3. **Thunder Lance is now the strongest single pick at stage 30** (shield low 58%, won 36 of 36). Nearly
   all of that is the extra pierce, which is one whole pierce: it cannot be made a little smaller.
4. **Hunter Swarm drills bosses.** It is ordinary at stage 30 and the safest single pick at stage 45
   (shield low 83%, fights end about 25 seconds sooner). Left alone.
5. **The weapon in hand changes a lot** (stage 30, 8 fights a cell). With the launcher Cluster Storm does
   32% and Storm Volley 26%; with twin pistols Flak Wall does 3% and Storm Volley 8%. I tuned for the
   pistol only.
6. **An evolution on top of its own card goes over the line.** Cluster Storm with Shrapnel at level 4:
   37 to 43%. Prism Shot with Ricochet at level 3: 31% at stage 30. Say if you want that capped.
7. **Two faults I found and did not fix, because they are outside this job.** Taking the Split Shot card
   after Flak Wall wipes out Flak Wall's two side shots. And the Guard Wing base card and the Carrier
   Strike bond count the drone's bonuses twice, the way the wingmen did.

## What I could not measure

- **How it looks and feels.** Nothing was on a phone. The end-screen damage list was checked in one
  picture (the names show: Railshot, Hunter Swarm, Cluster Storm).
- **Other heroes with the nine shared evolutions.** Only Rook, and his other three weapons only at
  stage 30. The signatures were run with their own heroes.
- **Rings and the wake for a player who flies into the swarm.** The test player hovers low and kills bugs
  before they come close. Made to hover in the middle of the screen, the two rings that hit hardest
  (Rook's and Sparks') rose to 5 and 7%, and it lost far more fights, so I trust that number little.
- **Two of the counts are fair estimates, not exact:** Thunder Lance's extra pierce and Afterburner's
  longer Overdrive.
- **Shield numbers are noisy.** Twelve fights of the same setting can differ by 15 points. The damage
  shares are much steadier (2 to 4 points), which is why the tuning leans on them.
- The test player rarely takes the Overdrive, Shrapnel and Ricochet cards by itself. For the lines that
  mention them I handed it those cards in a side copy of the test player that is not in the game folder.

## How the runs were done

Every test run had its own save folder (the names all start with "skybound_sweep_evo"), so several could
run side by side. The real save was never touched. The test player itself only got new printed lines.
