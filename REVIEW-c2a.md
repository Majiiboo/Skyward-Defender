NOT YET PLAYED BY HAND

# REVIEW c2a: the pick flow (COMBAT-PLAN.md, Pass 2, part A)

Built 9 Dec 2026 on its own branch, not pushed. Checked on the PC only: the quick check (SMOKE OK, 0 failures), the
long check of every mode (MODES OK: 78 of 78), the check that loses a fight in every mode (LOSE MODES OK, 11 cases),
a new check that plays real fights through a card stop (C2A CHECK OK, 4 cases), the combat baseline before and after
(about 3,300 fights in all), and seven pictures, all looked at. NOT checked: a phone, a thumb, sound by ear.

## In short (for Rudy)

1. **Half the card stops, the same cards.** From stage 4 a card is no longer offered the moment it is earned. It
   waits a few seconds and comes together with the next one: one stop, two cards (three at the start of stages 10
   and up). Measured over fights that were won, all three test heroes, by hand and on AUTO:

   | Stages | Card stops a fight, before | after | Cards a fight, before | after |
   |---|---|---|---|---|
   | 1 to 3 | 3.0 | 3.0 | 3.0 | 3.0 |
   | 4 to 9 | 8.4 | **5.0** | 8.4 | 8.3 |
   | 10 to 12 | 12.6 | **6.3** | 12.6 | 12.4 |
   | 20 | 18.0 | **9.9** | 18.0 | 17.9 |

2. **The start of a fight is left alone.** From stage 10 there were about 5 stops in the first 30 seconds (6 at stage
   20). Now 1.4 to 2.1. The first stop comes at 9 to 15 seconds instead of 5 to 10. Never a stop in the first 8
   seconds of a fight, and never two stops within 8 seconds of each other (3 seconds on a stage's last wave; before:
   often 0 to 4 seconds apart anywhere).
3. **Nobody wins more or less often.** 504 fights on the stages that can be lost (7 to 12 and 20): 284 won on the old
   build, 276 with the old flow played again, 281 with the new flow. Details and the cells that were looked at twice
   in section 3.
4. **After a stop the fight waits half a second for your thumb.** Everything stands still (bugs, shots, timers), the
   hero already follows the finger. It is not a shield: no time passes, nothing is skipped.
5. **A breath between waves.** 0.9 seconds before the next wave's first bug after a wave you really cleared, and a
   small new sound for "wave cleared". Written blind: nobody has heard it.
6. **On AUTO a card takes itself after 3 seconds.** It never refreshes, so it can never spend crystals or watch an
   ad. Touch the screen and the count starts again; it waits while a finger is down. Never in manual.
7. **A lost stage gives 2 of its 5 Fuel back**, on a Standard campaign stage you have not cleared yet. The loss card
   shows the Fuel bolt and "+2".

Nothing was added to the fight screen in words. Two small signs without words: a gold pip on the LV chip for each
card waiting, and on the pick screen a row of pips (which card of this stop you are on) and, on AUTO, a thin bar in
AUTO's blue that runs down to its own pick.

## 1. What changed, in plain words

**a. The card bank (from stage 4).** A level up still plays its sound and the LV number goes up, but the fight does
not stop. A small gold pip appears on the LV chip: a card is waiting. The stop opens:
- when the next level is half earned: you get the waiting card AND the next one, in one stop (one after the other,
  the screen stays dim between them, each under its own "LEVEL n" title, pips show where you are);
- at the start of stages 10 and up, where the first six levels come fast: when two cards wait, you get those two
  and the third. So the first stops come at the 2nd and the 5th level;
- at once when an evolution or a bond is ready to be taken (the big moment comes exactly when it did before);
- at once on a stage's last wave when there is no boss in it (the stage is about to end; a card held back there
  was simply lost);
- after 12 seconds if a card waits alone in a slow stretch.
Never more than four cards in one stop (two or three in practice).

**Why you get the next card a little early.** The first version only held cards back. That makes every card come
later than today, and the simulator showed it at once: Rook by hand on stages 8 to 12 fell from 33 wins in 60 to 19
in 60. The plan says fewer stops WITHOUT cutting the power of the cards, so the stop now also hands out the next card
before its level is finished, and that level then brings no card. Of the two cards of a stop one comes a few seconds
late and one a few seconds early; on average a card comes when it used to. No card is ever given twice, and a fight
gives the same number of cards (table above).

**b. Stages 1 to 3 keep one card a stop.** The plan's targets for them (2 stops on stage 1, 2 to 3 on stage 2, 3 to
4 on stage 3) are what these stages already have: measured 2.0 / 2.8 to 3.0 / 3.6 to 4.1. A new player meets his
first cards one at a time. The only change there: never two stops within 8 seconds.

**c. The safe return.** After the last card of a stop, and after a supply-drop choice, the world stands still for
half a second of real time (the speed button does not shorten it). The dim lifts, the card flies to its place, you
see the field. Bugs, shots, timers and both sides' guns wait. The hero can already be dragged, and because the drag
is relative nothing jumps. It cannot be used as a shield: it is the stop lasting half a second longer, nothing is
dodged for free except by moving, and the player cannot call up a stop. AUTO does not move in it, so AUTO gains
nothing from it. (This is how I read "about half a second to get the thumb back, no damage in it, cannot be
abused". It is NOT half a second of being unhittable while the bugs keep coming: that would be a shield.)

**d. The breath and the sound.** After a wave you cleared, the next wave's first bug comes after 0.9 seconds (it was
0.12). A wave that the wave timer pushed in over bugs still alive comes straight in, as before: it was not cleared.
New sound "wave cleared" (one soft bell with a higher shimmer, quieter than the next wave's call); the next wave's
call now sounds when its first bug arrives, not at the moment of the clear. Both through the sound roles in sfx.gd.
Rudy, note: on 2 Dec you asked for NO pause between waves. The approved plan of 8 Dec brings a short one back, for
cleared waves only. It makes a won fight 7 to 20 seconds longer (stages 4-9: 130 to 137 s; 10-12: 155 to 166 s;
stage 20: 340 to 361 s).

**e. AUTO picks by itself.** With AUTO on, an open pick takes a card after 3 seconds. The plan names no rule for
WHICH card, so this is mine: an evolution or a bond if one is offered; else the partner of a main card you hold; else
your hero's own card; else a main card you have started; else any card that is not a defence card; a defence card
last. Among equals the one you hold at the higher level, else the leftmost. It only ever takes a card: the refresh
button, crystals and ads are out of its reach. A touch anywhere starts the 3 seconds again and they do not run
while a finger is down (so holding a card to read it is safe). An ad you chose to watch pauses it.

**f. Fuel back.** Losing (BASE LOST or HERO DOWN) a Standard campaign stage that is not cleared yet gives 2 Fuel
back, written in the same moment as the loss (so nothing changes while the base falls), noted for Home's counter like
every other Fuel gain (the bolt flies to it). The loss card shows the bolt and "+2" under "Reached wave n of m".
Not for: a stage cleared before, Elite, Heat replays, Horde, Expeditions, Boss Rush, trials, Today's Mission, events,
bounties (a lost bounty already gives its whole cost back), the free stages 1 to 4 (nothing was paid), dev mode.
Leaving from the pause menu gives nothing back: that is not a loss and shows no card.
**Abuse check.** It can never give more than was paid: a lost try costs 3 instead of 5, so nothing loops and no Fuel
is made. The one thing it changes: a player who loses his newest stage on purpose, late in the fight, keeps the coins
he picked up for 3 Fuel instead of 5. He gives up the clear, the first-clear reward and the next stage (which pays
more) to do it, and it stops the moment he wins. I do not think it needs a guard; it is the same kindness a real
loss gets. If you want one: pay the 2 Fuel only when the fight reached at least half its waves.

**g. A crash in the middle.** The crash note now also keeps the cards that were waiting (and whether one had been
handed out early). A note from an older build has neither and simply starts with none waiting. Old saves need
nothing.

**Reduce motion and Battery saver:** nothing new moves. The pips are still pictures; the AUTO bar is a count, not
decoration, so it stays; the safe return and the breath are pauses, not motion.

## 2. The numbers, stage by stage

How to read: three numbers under "Won": the old build (before any of this), the old flow played again on the new
build (bank, safe return and breath switched off: `SIM_C2A=0`), and the NEW flow. Twelve fights each. "Card stops",
"first 30 s", "first stop", "shortest gap", "cards" and "first evolution" compare the old flow played again with
the new one, because the old baseline tool counted one stop too many in most won fights (see "Found on the way").
Kit: today's kit from the game (`SIM_KIT=auto`, the same file before and after: no economy change). "Most cards in
one stop": the 5 in one Sparks cell is from before the cap of four was added. The rows of stages 4 to 12 and 20
were played an hour before the last small changes (the cap of four, AUTO's card rule, the title of each pick); stages
1 to 3 and the 36-fight re-plays in section 3 are on the final code and agree with them.

### rook, by hand

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 1 | 12 / 12 / **12 of 12** | 2.1 -> **2.0** | 1.2 -> **1.0** | 19 -> 22 | 12 -> 11 | 2.1 -> 2.0 | 1 | none -> none |
| 2 | 12 / 12 / **12 of 12** | 2.8 -> **3.0** | 2.0 -> **2.0** | 13 -> 14 | 4 -> 8 | 2.8 -> 3.0 | 1 | none -> none |
| 3 | 12 / 12 / **12 of 12** | 4.0 -> **3.9** | 2.8 -> **2.4** | 13 -> 14 | 2 -> 3 | 4.0 -> 3.9 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 5.9 -> **3.4** | 2.7 -> **1.2** | 12 -> 16 | 3 -> 4 | 5.9 -> 5.8 | 2 | 54 (4) -> 61 (5) |
| 5 | 12 / 12 / **12 of 12** | 6.7 -> **4.2** | 2.7 -> **1.2** | 13 -> 16 | 2 -> 10 | 6.7 -> 7.0 | 2 | 70 (9) -> 74 (9) |
| 6 | 12 / 12 / **12 of 12** | 9.4 -> **5.6** | 2.8 -> **1.1** | 13 -> 17 | 4 -> 7 | 9.4 -> 9.4 | 2 | 87 (11) -> 81 (9) |
| 7 | 12 / 11 / **12 of 12** | 9.2 -> **5.7** | 2.5 -> **1.0** | 12 -> 18 | 3 -> 8 | 9.2 -> 8.9 | 2 | 89 (11) -> 101 (11) |
| 8 | 8 / 8 / **9 of 12** | 8.6 -> **5.3** | 2.4 -> **1.1** | 12 -> 18 | 4 -> 11 | 8.6 -> 8.8 | 2 | 99 (6) -> 87 (8) |
| 9 | 7 / 7 / **5 of 12** | 8.1 -> **4.4** | 2.3 -> **1.0** | 12 -> 17 | 1 -> 8 | 8.1 -> 6.9 | 2 | 108 (6) -> 109 (3) |
| 10 | 2 / 4 / **3 of 12** | 12.6 -> **6.1** | 5.2 -> **1.8** | 9 -> 14 | 0 -> 11 | 12.6 -> 12.6 | 3 | 68 (12) -> 65 (11) |
| 11 | 8 / 9 / **9 of 12** | 12.8 -> **5.8** | 4.8 -> **1.4** | 9 -> 15 | 0 -> 8 | 12.8 -> 11.5 | 3 | 62 (11) -> 68 (11) |
| 12 | 8 / 9 / **6 of 12** | 12.4 -> **5.6** | 5.3 -> **1.6** | 8 -> 14 | 1 -> 9 | 12.4 -> 11.3 | 3 | 66 (8) -> 49 (9) |
| 20 | 7 / 6 / **5 of 12** | 17.2 -> **9.6** | 6.0 -> **1.9** | 8 -> 9 | 0 -> 8 | 17.2 -> 18.1 | 3 | 65 (11) -> 80 (12) |

### rook, auto

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 3 | 12 / 12 / **12 of 12** | 4.2 -> **4.1** | 3.0 -> **2.8** | 12 -> 12 | 3 -> 7 | 4.2 -> 4.1 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 6.4 -> **4.0** | 3.0 -> **1.2** | 12 -> 16 | 2 -> 10 | 6.4 -> 6.8 | 2 | 59 (7) -> 67 (9) |
| 5 | 12 / 12 / **12 of 12** | 7.4 -> **4.0** | 3.1 -> **1.5** | 12 -> 15 | 2 -> 11 | 7.4 -> 7.5 | 2 | 55 (6) -> 70 (11) |
| 6 | 12 / 12 / **12 of 12** | 9.8 -> **6.0** | 2.9 -> **1.3** | 11 -> 16 | 3 -> 12 | 9.8 -> 9.8 | 2 | 70 (10) -> 71 (12) |
| 7 | 9 / 11 / **6 of 12** | 9.5 -> **4.9** | 3.0 -> **1.1** | 11 -> 16 | 4 -> 10 | 9.5 -> 7.8 | 2 | 80 (7) -> 95 (7) |
| 8 | 3 / 0 / **4 of 12** | 5.4 -> **4.5** | 2.4 -> **1.0** | 11 -> 17 | 4 -> 11 | 5.4 -> 7.1 | 2 | 170 (1) -> 99 (6) |
| 9 | 2 / 2 / **2 of 12** | 6.0 -> **3.8** | 2.4 -> **1.0** | 11 -> 17 | 5 -> 11 | 6.0 -> 5.6 | 2 | 141 (2) -> 151 (2) |
| 10 | 3 / 0 / **2 of 12** | 12.3 -> **6.2** | 5.2 -> **1.9** | 9 -> 11 | 0 -> 12 | 12.3 -> 12.5 | 3 | 66 (10) -> 73 (10) |
| 11 | 7 / 7 / **6 of 12** | 11.4 -> **5.6** | 4.8 -> **1.4** | 8 -> 11 | 0 -> 8 | 11.4 -> 10.8 | 3 | 52 (11) -> 62 (11) |
| 12 | 8 / 6 / **6 of 12** | 11.1 -> **5.4** | 5.0 -> **1.5** | 8 -> 12 | 1 -> 11 | 11.1 -> 10.8 | 3 | 50 (9) -> 58 (10) |
| 20 | 3 / 2 / **4 of 12** | 16.8 -> **9.7** | 6.0 -> **2.0** | 7 -> 10 | 0 -> 8 | 16.8 -> 16.8 | 3 | 104 (11) -> 68 (11) |

### sparks, by hand

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 1 | 12 / 12 / **12 of 12** | 2.0 -> **1.9** | 1.0 -> **1.0** | 19 -> 20 | 17 -> 20 | 2.0 -> 1.9 | 1 | none -> none |
| 2 | 12 / 12 / **12 of 12** | 2.8 -> **2.8** | 2.0 -> **1.9** | 13 -> 15 | 8 -> 8 | 2.8 -> 2.8 | 1 | none -> none |
| 3 | 12 / 12 / **12 of 12** | 3.7 -> **3.6** | 2.9 -> **2.2** | 13 -> 16 | 4 -> 3 | 3.7 -> 3.6 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 5.2 -> **3.2** | 2.4 -> **1.0** | 13 -> 19 | 3 -> 8 | 5.2 -> 5.2 | 2 | 56 (2) -> 64 (5) |
| 5 | 12 / 12 / **12 of 12** | 6.8 -> **4.0** | 2.7 -> **1.1** | 13 -> 17 | 2 -> 8 | 6.8 -> 6.7 | 2 | 80 (9) -> 112 (4) |
| 6 | 12 / 12 / **12 of 12** | 9.0 -> **4.8** | 2.8 -> **1.0** | 13 -> 18 | 2 -> 10 | 9.0 -> 8.2 | 2 | 73 (9) -> 75 (7) |
| 7 | 12 / 12 / **12 of 12** | 8.4 -> **5.2** | 2.4 -> **1.0** | 14 -> 18 | 3 -> 8 | 8.4 -> 8.4 | 2 | 101 (9) -> 91 (8) |
| 8 | 11 / 6 / **9 of 12** | 7.5 -> **5.5** | 2.3 -> **1.0** | 13 -> 18 | 4 -> 11 | 7.5 -> 8.7 | 2 | 105 (3) -> 116 (8) |
| 9 | 11 / 6 / **8 of 12** | 8.0 -> **4.9** | 2.4 -> **1.0** | 13 -> 19 | 4 -> 15 | 8.0 -> 8.1 | 2 | 86 (4) -> 109 (5) |
| 10 | 0 / 0 / **0 of 12** | 11.6 -> **5.2** | 5.0 -> **1.8** | 10 -> 14 | 0 -> 9 | 11.6 -> 11.5 | 3 | 52 (12) -> 71 (9) |
| 11 | 11 / 11 / **11 of 12** | 12.1 -> **6.0** | 4.4 -> **1.4** | 9 -> 12 | 0 -> 11 | 12.1 -> 12.0 | 3 | 67 (10) -> 77 (10) |
| 12 | 11 / 11 / **11 of 12** | 11.8 -> **6.0** | 4.6 -> **1.4** | 9 -> 14 | 1 -> 6 | 11.8 -> 11.6 | 5 | 57 (11) -> 76 (11) |
| 20 | 0 / 0 / **0 of 12** | 16.5 -> **8.8** | 5.8 -> **2.0** | 8 -> 10 | 0 -> 8 | 16.5 -> 16.4 | 3 | 63 (11) -> 97 (12) |

### sparks, auto

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 3 | 12 / 12 / **12 of 12** | 4.0 -> **4.0** | 2.7 -> **2.8** | 12 -> 12 | 4 -> 7 | 4.0 -> 4.0 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 6.0 -> **3.7** | 3.0 -> **1.1** | 12 -> 16 | 2 -> 6 | 6.0 -> 6.1 | 2 | 68 (5) -> 60 (4) |
| 5 | 12 / 11 / **12 of 12** | 7.2 -> **4.4** | 2.8 -> **1.1** | 11 -> 15 | 3 -> 14 | 7.2 -> 7.4 | 2 | 82 (9) -> 64 (8) |
| 6 | 12 / 12 / **12 of 12** | 9.2 -> **5.5** | 2.9 -> **1.2** | 11 -> 16 | 2 -> 8 | 9.2 -> 9.2 | 2 | 92 (9) -> 86 (10) |
| 7 | 10 / 9 / **11 of 12** | 8.2 -> **5.9** | 2.6 -> **1.0** | 12 -> 17 | 3 -> 8 | 8.2 -> 8.8 | 2 | 99 (8) -> 104 (11) |
| 8 | 2 / 7 / **4 of 12** | 7.3 -> **3.9** | 2.2 -> **1.0** | 11 -> 18 | 6 -> 11 | 7.3 -> 6.3 | 2 | 109 (3) -> 92 (4) |
| 9 | 0 / 5 / **6 of 12** | 6.7 -> **4.5** | 2.3 -> **1.0** | 11 -> 18 | 6 -> 8 | 6.7 -> 7.1 | 2 | 104 (2) -> 74 (5) |
| 10 | 0 / 0 / **0 of 12** | 11.2 -> **5.1** | 5.0 -> **1.7** | 9 -> 11 | 0 -> 15 | 11.2 -> 11.1 | 3 | 48 (10) -> 46 (7) |
| 11 | 10 / 7 / **7 of 12** | 10.7 -> **5.6** | 4.6 -> **1.4** | 9 -> 11 | 1 -> 6 | 10.7 -> 11.2 | 3 | 44 (7) -> 61 (9) |
| 12 | 9 / 7 / **8 of 12** | 10.6 -> **5.8** | 4.7 -> **1.6** | 9 -> 12 | 0 -> 8 | 10.6 -> 11.0 | 3 | 56 (8) -> 76 (7) |
| 20 | 0 / 0 / **0 of 12** | 16.1 -> **8.8** | 5.8 -> **2.0** | 8 -> 9 | 0 -> 8 | 16.1 -> 15.5 | 3 | 71 (10) -> 66 (11) |

### gizmo, by hand

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 1 | 12 / 12 / **12 of 12** | 2.0 -> **2.0** | 1.0 -> **1.0** | 18 -> 21 | 15 -> 17 | 2.0 -> 2.0 | 1 | none -> none |
| 2 | 12 / 12 / **12 of 12** | 2.9 -> **3.0** | 2.2 -> **2.1** | 12 -> 13 | 6 -> 8 | 2.9 -> 3.0 | 1 | none -> none |
| 3 | 12 / 12 / **12 of 12** | 3.9 -> **4.1** | 3.0 -> **2.8** | 12 -> 12 | 0 -> 5 | 3.9 -> 4.1 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 6.0 -> **3.5** | 3.0 -> **1.0** | 12 -> 17 | 0 -> 4 | 6.0 -> 5.8 | 3 | 51 (4) -> 67 (3) |
| 5 | 12 / 12 / **12 of 12** | 7.6 -> **4.6** | 2.9 -> **1.1** | 11 -> 15 | 3 -> 15 | 7.6 -> 7.6 | 2 | 72 (8) -> 81 (8) |
| 6 | 12 / 12 / **12 of 12** | 9.4 -> **5.5** | 2.9 -> **1.2** | 12 -> 16 | 1 -> 10 | 9.4 -> 9.4 | 2 | 78 (7) -> 79 (10) |
| 7 | 12 / 12 / **12 of 12** | 9.2 -> **5.2** | 3.0 -> **1.0** | 11 -> 16 | 4 -> 10 | 9.2 -> 9.2 | 2 | 83 (5) -> 70 (6) |
| 8 | 12 / 12 / **12 of 12** | 9.8 -> **5.6** | 2.9 -> **1.0** | 11 -> 18 | 3 -> 11 | 9.8 -> 9.8 | 2 | 85 (8) -> 91 (9) |
| 9 | 12 / 12 / **12 of 12** | 10.2 -> **5.9** | 2.9 -> **1.0** | 12 -> 17 | 3 -> 6 | 10.2 -> 10.5 | 2 | 93 (6) -> 102 (7) |
| 10 | 0 / 0 / **0 of 12** | 12.1 -> **5.2** | 5.5 -> **2.0** | 9 -> 12 | 1 -> 9 | 12.1 -> 12.2 | 3 | 67 (12) -> 73 (9) |
| 11 | 12 / 12 / **12 of 12** | 12.8 -> **6.1** | 5.2 -> **1.9** | 8 -> 10 | 0 -> 6 | 12.8 -> 12.7 | 3 | 75 (9) -> 60 (12) |
| 12 | 12 / 12 / **12 of 12** | 12.6 -> **6.1** | 5.2 -> **1.8** | 7 -> 11 | 0 -> 10 | 12.6 -> 12.6 | 3 | 76 (10) -> 54 (10) |
| 20 | 0 / 2 / **3 of 12** | 17.6 -> **9.5** | 6.0 -> **2.1** | 5 -> 9 | 0 -> 9 | 17.6 -> 17.6 | 3 | 75 (12) -> 95 (12) |

### gizmo, auto

| Stage | Won: old build / old flow again / NEW | Card stops: before -> after | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight | Most cards in one stop | First evolution (s): before -> after |
|---|---|---|---|---|---|---|---|---|
| 3 | 12 / 12 / **12 of 12** | 4.0 -> **4.0** | 2.9 -> **2.6** | 12 -> 11 | 1 -> 7 | 4.0 -> 4.0 | 1 | none -> none |
| 4 | 12 / 12 / **12 of 12** | 6.0 -> **3.4** | 2.8 -> **1.1** | 12 -> 16 | 4 -> 10 | 6.0 -> 5.9 | 2 | 49 (1) -> 64 (5) |
| 5 | 11 / 11 / **12 of 12** | 7.7 -> **4.5** | 2.8 -> **1.2** | 11 -> 16 | 3 -> 14 | 7.7 -> 7.7 | 3 | 51 (3) -> 63 (2) |
| 6 | 12 / 12 / **12 of 12** | 9.3 -> **5.4** | 2.8 -> **1.1** | 11 -> 16 | 3 -> 9 | 9.3 -> 9.2 | 2 | 77 (8) -> 66 (6) |
| 7 | 12 / 12 / **12 of 12** | 9.4 -> **5.5** | 3.0 -> **1.1** | 11 -> 16 | 4 -> 8 | 9.4 -> 9.2 | 2 | 95 (9) -> 79 (8) |
| 8 | 12 / 10 / **10 of 12** | 9.2 -> **5.7** | 3.0 -> **1.0** | 11 -> 17 | 4 -> 8 | 9.2 -> 9.2 | 2 | 96 (4) -> 69 (7) |
| 9 | 8 / 8 / **9 of 12** | 9.0 -> **5.9** | 3.0 -> **1.0** | 10 -> 17 | 6 -> 8 | 9.0 -> 9.2 | 2 | 86 (8) -> 80 (4) |
| 10 | 0 / 0 / **0 of 12** | 12.2 -> **5.7** | 5.3 -> **2.0** | 8 -> 11 | 1 -> 12 | 12.2 -> 12.1 | 3 | 60 (9) -> 84 (9) |
| 11 | 8 / 9 / **10 of 12** | 12.4 -> **6.0** | 5.0 -> **1.6** | 8 -> 13 | 0 -> 8 | 12.4 -> 12.3 | 3 | 99 (11) -> 76 (11) |
| 12 | 10 / 10 / **11 of 12** | 12.6 -> **6.0** | 5.1 -> **1.8** | 7 -> 10 | 2 -> 7 | 12.6 -> 12.2 | 3 | 97 (11) -> 70 (9) |
| 20 | 0 / 2 / **0 of 12** | 17.2 -> **9.0** | 6.0 -> **2.0** | 6 -> 9 | 0 -> 8 | 17.2 -> 17.2 | 3 | 90 (12) -> 88 (12) |

**Against the plan's targets** (stops a fight):

| | Target | Measured, the six cells |
|---|---|---|
| Stage 1 | 2 | 1.9 to 2.0 |
| Stage 2 | 2 to 3 | 2.8 to 3.0 |
| Stage 3 | 3 to 4 | 3.6 to 4.1 |
| Stages 10 to 12 | about 5 to 8 | 5.1 to 6.2 |
| Stage 20 | about 5 to 8 | 8.8 to 9.7 (above the target: see "For Rudy") |

**First evolution** (asked: unchanged, or reported). Unchanged within what 12 fights can show. Over all three heroes
by hand, stages 4 to 9: an evolution in 121 to 139 fights of 216 before, 125 after; it came at 82 to 83 seconds
before, 87 after. Stages 10 to 12: in 92 to 95 fights of 108 before, 92 after; at 65 to 72 seconds before, 66 after.
Stage 20 by hand: 68 to 74 seconds before, 91 after (36 fights; on AUTO it went the other way, 70 to 89 before, 75
after). Still none on stages 1 to 3, as before. Nothing was done to bring the first evolution to stage 3-4: that is
Pass 3.

## 3. Did it move who wins? (it must not)

All fights on stages 7 to 12 and 20, where fights can be lost. 84 fights a row.

| | Old build | Old flow, played again | NEW flow |
|---|---|---|---|
| Rook, by hand | 52 | 54 | 49 |
| Rook, AUTO | 35 | 28 | 30 |
| Sparks, by hand | 56 | 46 | 51 |
| Sparks, AUTO | 31 | 35 | 36 |
| Patch, by hand | 60 | 62 | 63 |
| Patch, AUTO | 50 | 51 | 52 |
| **All by hand (252)** | **168** | **162** | **163** |
| **All AUTO (252)** | **116** | **114** | **118** |

So: no change by hand, no change on AUTO, and AUTO is as far behind playing by hand as it was (about 46% against
65%). The same code played twice differs by more than old against new does.

Cells that moved by more than 3 fights against one of the two "before" columns, each played again with 36 fights:
- Rook on AUTO, stage 7: 9 and 11 before, 6 after. Played again: old flow 24 of 36, new flow 25 of 36. Noise.
- Sparks on AUTO, stage 9: 0 and 5 before, 6 after. Played again: old flow 10 of 36, new flow 6 of 36. Noise (this
  is the cell COMBAT-BASELINE.md already names as the wildest: 6, then 1, then 0 of 12 on the same code). By hand in
  the same run: old 30 of 36, new 25 of 36, so AUTO did not get safer than the hand there.

Which part does what (Rook by hand, stages 8, 9, 11 and 12, 24 fights each, 96 a row):

| | Won of 96 |
|---|---|
| Everything off (the old flow) | 53 |
| Only the safe return and the breath | 53 |
| Only the bank | 54 |
| Everything on | 60 |
| For comparison, a bank that only holds cards back (the first version, 12 fights a stage) | 19 of 60, where the old build won 33 of 60 |

**Is AUTO's own pick too good, or too bad?** Rook on AUTO, stages 7 to 12 and 20, 84 fights each:

| Who picks the cards | Won of 84 |
|---|---|
| The test player's own card sense (it knows which cards are strong and repairs the base when it is low) | 30 |
| AUTO's rule as built (firepower first, follows an evolution, never looks at the base) | 14 |
| A first, simpler rule (the card held at the highest level, else the first) | 5 |
| For comparison: by hand, with the test player's card sense | 49 |

So AUTO left to pick alone is clearly weaker than a player who picks for it: it can never be the safer way. The size
of that gap is a taste question for you (below). It also shows how much the choice of cards matters.

## 4. Pictures (captures_review/c2a/, not in git)

- `01_stop_first_of_three_auto_bar.png`: a stop of three, the first pick. Three pips over the title (this one gold
  and large, two to come as rings), "LEVEL 2", AUTO's bar half run down under the hint line.
- `02_stop_second_pick_card_flying.png`: the card AUTO took flies to the card row while the second pick ("LEVEL 3")
  arrives; the dim stays. First pip dim, second gold.
- `02b_stop_third_pick.png`: the third pick, "LEVEL 4".
- `04_fight_back_after_the_stop.png`: the fight after the stop: three cards in the row, the clock where it stopped.
- `03_bank_pips.png` and `03_bank_pips_zoom.png`: two cards waiting: two gold pips on the LV chip's bottom edge.
- `05_loss_card_fuel_back.png`: BASE LOST on an uncleared stage 12, the bolt and "+2" under "Reached wave 1 of 13".

Not pictured: the safe return (a still picture of a fight that stands still looks like any other frame); it is
measured in the check below.

## 5. The checks

- `tools/dev/smoke.gd`, new block `_check_c2a`: the rule for when a stop opens and with how many cards, stage by
  stage; the half second and the breath's length; AUTO only with AUTO on and only ever a card; which card AUTO takes;
  Fuel back in the one case and not in thirteen others; the crash note.
- `tools/dev/c2a_check.gd` (new), real fights:
  - AUTO on: three cards banked in the first seconds do not stop the fight; the stop opens at 8.0 s with four picks
    (three and one early); AUTO takes the first after 3.03 s, no crystal and no refresh spent; a touch starts its
    count again; after the last card the clock and every bug stand still while the hero can be moved, for 0.57 s (0.5
    plus the test's frame steps); the next level banks no second card for the one given early; the crash note
    holds what waits; the stage is lost: Fuel 20 to 22, the line on the card, the save does not change during the fall.
  - AUTO off: the pick still waits after 5 seconds, no bar.
  - A stage cleared before, lost: Fuel 20 to 20, no line.
  - A fight picked up from a crash note with two cards waiting: both offered, in one stop, 8 seconds in.
- `tools/dev/base_fall_modes.gd`: LOSE MODES OK, all 11 cases (the Fuel back is written with the loss, so "the save
  is the same before and after the fall" still holds).
- `tools/dev/modes_check.gd`: MODES OK: 78 of 78. One case of it had to be told about the bank: "cards_dry" forces a
  level three times a second to empty a new hero's card pool; the bank would gather those into a few stops of four
  and the pool never ran dry, so in that case every pick now opens at once. (It first caught a real fault: a stop
  with 20 and more picks in a row. That is why a stop now holds four at most.)

## 6. Found on the way

- **The baseline counted one card stop too many in most won fights.** It counted every level, and the level that
  comes from the gems flying in as a stage ends never opens a pick. So COMBAT-BASELINE.md's "3 stops on stage 1" was
  really 2, and "about 36 stops in the first 8.5 minutes" about 30 (fights that were lost were counted right).
  The tool now counts the stops the fight really opened, and has three new columns (cards offered, cards earned and
  not offered, most cards in one stop). The before numbers in this file were played again with the new count.
- The baseline tool's "Card stops" column therefore means something slightly different from 9 Dec on. I did not
  edit COMBAT-BASELINE.md (other builders are adding to it); whoever merges may copy section 2 of this file there.

## 7. Where this differs from the task as it was handed to me

- "The same number of cards, offered in fewer stops": done, but not by holding cards back only (that cut power, see
  1a). A stop gives the next card slightly early.
- Stage 20 lands at 9 to 10 stops, not "about 5 to 8".
- "Stages 1 to 8 smoothed": only the card rhythm (this part's job). The plan's other half of that line (stages 1 to
  5 are thin by accident, stage 6 triples the bugs) is enemy numbers and was NOT touched.
- "The plan's rule for which card" AUTO takes: the plan has none; the rule in 1e is mine.
- Fuel back: only on a real loss card, not on Leave from the pause menu.

## 8. For Rudy (yes / no each)

1. **AUTO's own card choice.** As built it wins about half as often as AUTO with a careful player's picks (14
   against 30 of 84). Leave it there (AUTO alone is the lazy way and costs something), or let it also repair the base
   when the base is low (closer to a careful player)?
2. **Stage 20 and later: 9 to 10 stops.** Fine, or go further (stops of three all through a long stage would give
   about 6 to 7, with each card waiting longer for its stop)?
3. **The breath between waves** brings back a pause you removed on 2 Dec, for cleared waves only. Judge it on the
   phone; 0.6 to 1.0 s is the plan's range, it is 0.9 now (one number).
4. **Stages 1 to 3** keep one card a stop. With the bank they would have 1.1 to 1.6 / 1.9 / 2.4 to 2.7 stops (one
   switch). Keep one at a time for a new player?
5. **Leave from the pause menu gives no Fuel back.** Right?
6. Do the gold pips on the LV chip and the blue AUTO bar read without words, on the phone?

## 9. Not checked

- A phone in the hand, a thumb, the frame rate. Whether half a second feels right for getting the thumb back.
- SOUND: "wave cleared" was written by its numbers; nobody has heard it, nor how it sits with the next wave's call.
- A fight played by a person. How two or three picks in a row FEEL (too long a stop? rushed on AUTO at 3 seconds?).
- The other 15 heroes (three were played: Rook, Sparks, Patch), stages 30 to 60 (the baseline was asked for stages
  1 to 12 and 20), and the other modes as numbers: Horde, Boss Rush, Expeditions and the rest only ran through the
  long check (they start, pick, end, save), their stop counts were not measured.
- The x1.5 speed button with the safe return (it is counted in real time by the code; not watched).
- AUTO's pick under a real ad network (only the dev-mode stand-in ad exists; it pauses the count).
- Reduce motion and Battery saver: read in the code (nothing new moves), not pictured.
- A crash note was checked by starting a fight from one, not by crashing the app and answering Home's question.
- One slip of mine: one small picture-cropping run was started without the test save folder. It reads and writes
  pictures only. The PC's own save file was not changed (same date and content as on 3 Dec; its backup copy was
  rewritten with the same content). The phone's save is not involved.

## Review (9 Dec, the independent second review; full report: REVIEW-rv_c2a.md)

Branch `review-c2a`. Every changed line read; about 1,450 fights of my own with the baseline tool; quick check
`SMOKE OK  (0 failures)`, long check `MODES OK: 78 of 78`, `C2A CHECK OK: 5 cases` on the final code.

**The builder's numbers hold** (Rook and Sparks, by hand and AUTO, 624 fights old flow and 624 new):

| Stages | Card stops a fight: before -> after | Stops in the first 30 s | Cards in a won fight | Shortest gap between two stops |
|---|---|---|---|---|
| 1 to 3 | 3.0 -> 3.0 | 2.0 -> 1.8 | 3.0 -> 3.0 | 1.8 s -> 3.0 s |
| 4 to 9 | 7.6 -> 4.6 | 2.6 -> 1.1 | 8.2 -> 8.2 | 2.0 s -> 3.7 s (last wave only; 8 s elsewhere) |
| 10 to 12 | 11.7 -> 5.6 | 4.9 -> 1.6 | 12.4 -> 12.2 | 0.2 s -> 6.6 s (last wave only) |
| 20 | 17.1 -> 9.3 | 5.9 -> 2.0 | 18.1 -> 18.4 | 0.0 s -> 8.0 s |

Wins on stages 7-12 and 20: by hand 96 -> 102 of 168, AUTO 70 -> 62 of 168, all 166 -> 164 of 336. The one cell that
moved by more than 3 (Rook on AUTO, stage 20: 4 -> 0 of 12) was played again: 4 of 24 old, 3 of 24 new. Noise. AUTO
is not safer. Horde (36 runs a side): 20.0 -> 11.4 stops, wave reached 23.7 -> 24.0. Boss Rush: 19.7 -> 12.2 stops.

**Four faults found and fixed** (one commit, each with a check):
1. AUTO took a card 3 s after the player let go of a card he was still reading (the read-more panel stays open).
   AUTO now waits while that panel is open.
2. The paid refresh's "tap to confirm" and AUTO's count both last 3 s: AUTO took a card the moment the confirm turned
   back. AUTO now waits while the confirm shows.
3. A finger already steering the hero when the stop opened was not seen as down: AUTO picked under it. Now it counts.
4. The wave breath put 7 to 20 s on the clock of the timed Swift Strike bounty ("Win in under 3:00"; stages 8-9 are
   won in about 165 s). No breath in that one bounty now.

**Nothing outside Pass 2 crept in** (no enemy numbers, health, damage, prices, unlock timing, fight-screen words;
the only reward change is the approved Fuel back).

**Where I read the builder's report differently:**
- "Not exploitable" for the Fuel back is true for Fuel, but a lost try now pays more coins per Fuel than a win
  (stage 10: about 167 against 132; stage 20: about 306 against 182). A question for Rudy, not changed.
- "The same number of cards" holds on average, but a stop hands one card out before its level is finished, which is
  a step beyond the plan's "several earned picks in one stop". Measured as even; for Rudy to accept.
- The 8 seconds between stops are fight seconds (4 real seconds on x2). Not changed.
