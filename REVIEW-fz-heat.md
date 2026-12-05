# Heat on cleared planets (freeze item, 4 Dec 2026)

LONGEVITY-MAP.md item 6, the first item of the freeze. Built, measured, not yet played by hand.

## What it is, in plain words

- Once you have **beaten stage 60** (the whole Campaign), every planet shows a small orange **HEAT** chip on its banner on the Campaign map (changed after review: it used to open as soon as one planet was cleared).
- Tap the chip: the **Heat sheet**. Pick a step with **- 6 +** (OFF, then 1 to 10). It shows:
  - what the step does: "More enemies", "Like stage 46" (how tough the bugs are), "Pay x1.6", and its twists;
  - what the **first clear** of that step pays;
  - the planet's two **badges** (Heat 5 and Heat 10);
  - one gold button: **PLAY STAGE 10** (the planet's boss stage).
- The stage sheet of every stage on that planet has the same **HEAT - 6 +** row above PLAY. The whole planet plays at the step you picked.
- **Clearing a step = beating the planet's boss stage at it.** That opens the next step and pays the reward once. Your pick stays where you put it: the next step opens, and you move to it with + (changed after review).
- Nothing new on the fight screen. The end card says "STAGE 10 · HEAT 6" and shows a "HEAT 6 CLEARED" line with what it paid.

## What a step does

| Step | More bugs | Bug health | Twists | Pay |
|---|---|---|---|---|
| each step | +6% on top of the crowd | like a later stage (below) | | +10% coins and parts |
| 3 | | | + Swift enemies | |
| 6 | | | + Double spit | |
| 9 | | | + Cracked shield | |
| 10 | +60% | | all three | x2 |

- **How tough:** the bugs get the health of a "like stage". At Heat 10 that is your best stage + 10. In between it climbs step by step. So planet 1 at Heat 5, for a player who has beaten stage 60, plays like stage 40. Planet 6 at Heat 5 plays like stage 65.
- **It grows with you.** The like stage follows your best stage, and it keeps going past 60 (Campaign 100 later).
- **Owner rules kept:** more bugs, never harder hits. Enemy damage is untouched. The twists are existing ones, and none of them hits harder. No new text on the fight screen. One gold button on each screen.

## First-clear rewards (once per planet per step)

| Step | Pays |
|---|---|
| 1 | 1 beacon |
| 2 | 1 beacon, 1 Uncommon Keycard |
| 3 | 2 beacons, 1 Hero Core |
| 4 | 2 beacons, 1 Uncommon Keycard |
| 5 | 3 beacons, 2 Hero Cores, 1 Epic Keycard + **badge** |
| 6 | 2 beacons, 1 Hero Core |
| 7 | 2 beacons, 2 Uncommon Keycards |
| 8 | 3 beacons, 2 Hero Cores |
| 9 | 3 beacons, 1 Hero Core, 1 Epic Keycard |
| 10 | 4 beacons, 1 Epic-tagged beacon, 3 Hero Cores, 1 Epic Keycard + **badge** |

- One planet's whole ladder pays 23 beacons, 1 Epic-tagged beacon, 10 Hero Cores, 4 Uncommon and 3 Epic Keycards.
- All six planets pay 138 beacons and 60 Hero Cores, spread over months. For scale, the endless Expedition pays up to about 21 beacons and 14 Hero Cores a week.
- These are first numbers. They are named constants (heat.gd FIRST) for the big balance pass.

## Measured (balance sim, 8 fights each, boss stage of the planet)

Two kits, both from the sim's model:
- **A.** What the economy gives at stage 60 (SIM_KIT=auto): hero Lv.30, 3 stars, weapon Lv.16. **This kit cannot win stage 60 at all** (0 of 8; the base falls in wave 3). That is the known stage 45-60 wall, not Heat.
- **B.** A kit that beats stage 60 about half the time: hero Lv.40, 4 stars, weapon Lv.21 (SIM_KIT_PLUS=40).

Wins out of 8 (human player / AUTO):

| | Heat off | Heat 1 | Heat 2 | Heat 3 | Heat 5 | Heat 10 |
|---|---|---|---|---|---|---|
| Planet 1, kit A | 8 / 8 | 8 / 8 | not run | not run | 4 / 4 | 0 / 0 |
| Planet 1, kit B | 8 / 8 | 8 / 8 | not run | not run | 8 / 8 | 6 / 2 |
| Planet 6, kit A | 0 / 0 | 0 / 0 | not run | not run | 0 / 0 | 0 / 0 |
| Planet 6, kit B | 2 / 5 | 4 / 4 | 2 / 2 | 0 / 0 | 0 / 0 | 0 / 0 |

- **Planet 1** climbs as wanted: Heat 1 is easy, Heat 5 is a coin flip for kit A, Heat 10 is a real goal (kit A falls in wave 3, kit B wins 6 of 8 by hand).
- **Planet 6** is steep. Kit B wins Heat 1 as often as plain stage 60 and Heat 2 a quarter of the time. From Heat 3 it wins nothing: the base falls in wave 5. Heat 3 is where Swift enemies arrive, so that twist is the cliff. The steps above that are meant for a hero far past Lv.40. Whether the gap is too wide is a question for the big balance pass.
- **AUTO is never safer at Heat:** planet 1 Heat 10 with kit B, by hand 6 of 8, AUTO 2 of 8. (Plain stage 60 with kit B is the other way round, AUTO 5, by hand 2. That was already so before Heat; it goes on the measuring list.)
- **Pay:** planet 1, kit A, average coins a fight: Heat off about 885, Heat 1 about 975 (+10%), Heat 5 wins about 1030 (+16%). A tougher step pays less than its x1.5, because more bugs reach the base and drop nothing.

## Checks

- SMOKE OK (a new HEAT block at the end of smoke's list: the rules, the fight's numbers, a reward paid once, the badges, the sheet's one gold button, the stepper saves and stops at the right step).
- MODES OK, 78 of 78.
- Pictures (in the scratchpad, fz_caps/heat): the banner chip, the Heat sheet (planet 1 at Heat 6 and planet 2 at Heat 10), a stage sheet with the Heat row, and a real end card after clearing Heat 6.

## Not checked

- Not played by hand or on a phone.
- Home shows the Heat now (after review): "STAGE 10 · HEAT 6" in orange, and the step's twists and pay under it.
- The planet 6 numbers rest on one kit model. Nobody knows yet what kit a real player has at day 60-180.
- Heat and the endless Expedition both pay beacons and Hero Cores after stage 60. They have not been weighed against each other (LONGEVITY-MAP.md section 12 asks for this).

## Pictures needed from Luna

The game uses placeholders until she paints these:
- `icons/heat_badge_5.png`: the Heat 5 badge (today the silver trophy ring).
- `icons/heat_badge_10.png`: the Heat 10 badge (today the gold trophy ring).
- Optional: a small Heat icon (a flame dial) for the chip. Today the chip is text only.

The game picks up both badge files by name as soon as they exist. If you want a badge for each planet, that is 12 pictures.

## Questions for Rudy

1. Should a step clear by beating **the boss stage** (as built), or by beating **any stage** of the planet at that Heat?
2. On planet 6, today's late-game kit wins Heat 1 half the time and Heat 3 never (Swift enemies arrive at 3). Should we make the late planets gentler now (for example, move Swift enemies to Heat 4), or leave it for the big balance pass?
3. Should the first-clear rewards be bigger on later planets? Today every planet pays the same.

## Fixed after review (4 Dec 2026; details in REVIEW-fz-heatfx.md)

1. **Next stage and Play again read the Heat again.** Before, the Heat of the stage just won rode along: Next stage
   from planet 1's boss at Heat 5 played stage 11 (planet 2) at Heat 5, with stage-41 bug health, x1.5 pay, and it
   could clear a step on another planet the player never picked. Now every stage start reads the Heat for that stage
   (battle.gd `_start_stage`: `_heat_load(sv0)`).
2. **Play again plays the step you see on the map** (same fix, plus 4 below).
3. Same as 1 (the reviewer's second report of it).
4. **Heat opens after stage 60** (heat.gd `OPEN_TOP := 60`). Before, planet 1's Heat opened at stage 10, and since the
   bugs' toughness follows your best stage, a day-1 player could take planet 1's whole ladder (23 beacons, 10 Hero
   Cores, 7 Keycards: about 2,500 crystals of value) at "like stage" 11-20. Waiting made it harder. Now nobody sees
   Heat before the Campaign is done, and at that point the like stage is at least 60-based.
5. **No silent Heat.** Home's stage line says "STAGE 10 · HEAT 6" in orange with the step's twists and pay under it,
   and a step clear no longer moves the pick up by itself (the player moves it with +).
