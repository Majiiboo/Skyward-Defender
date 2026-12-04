# Heat: fixes after the review (4 Dec 2026)

A reviewer checked Heat (REVIEW-fz-heat.md) and found five problems. All five are fixed.

## What changed, in plain words

1. **Next stage no longer carries the Heat along.** Before: you beat planet 1's boss at Heat 5, tapped Next stage
   (or let Auto next stage do it), and stage 11 on planet 2 was ALSO played at Heat 5. Its bugs had stage-40 health
   (x3.57 of normal), +30% more bugs, Swift enemies, x1.5 pay, and the end card said "STAGE 11 · HEAT 5". It could
   even clear a Heat step on a planet you never set. The other way round happened too (no Heat where you had set one).
   Now every stage start looks up the Heat of THAT stage. Stage 11 after that win: normal health (x1.00), no Heat.
2. **Play again plays the step the map shows.** Same fix (and point 5).
3. (The same problem as 1, reported twice.)
4. **Heat now opens after stage 60.** Before, planet 1's Heat opened at stage 10. Because the Heat bugs grow with
   your best stage, a new player who had just beaten stage 10 met "like stage 11" at Heat 1 and "like stage 20" at
   Heat 10. So the whole reward ladder of a planet (23 beacons, 10 Hero Cores, 7 Keycards: about 2,500 crystals of
   value, against about 34 crystals a day) could be taken in the first days, and waiting made it HARDER. That is
   backwards: the rewards are meant for after stage 60.
   Now: Heat shows on every planet once you have beaten stage 60. At that point Heat 1 on planet 1 is like stage 16
   and Heat 10 like stage 70. (A literal 60, so the later Campaign 100 does not push the door back.)
5. **No hidden Heat on Home.** Before, Home's PLAY could start a Heat fight with nothing saying so, and every step you
   cleared moved your pick up by one by itself, so the next quest or star replay on that planet was harder without
   you choosing it. Now:
   - Home's stage line says **STAGE 10 · HEAT 6** in orange, and under it the step's twists and pay
     (for example "Swift enemies, Double spit, +60%") instead of today's normal twist pair, which a Heat fight never has.
   - A cleared step stays your pick. The next step opens; you move to it with **+** on the Heat sheet.

Nothing was added to the fight screen.

## Checks

- SMOKE OK. The Heat block in smoke was updated honestly (the "opens at stage 10" and "picks the next step for you"
  checks now check the new rules) and has new checks at its end: each stage start reads its own Heat before the
  twists, the next planet's stage plays at its own pick, Home shows the Heat.
- MODES OK, 78 of 78 (the fight changed).
- Pictures (scratchpad fz_caps/heatfx): `home_heat.png` (Home with STAGE 10 · HEAT 6 and its twists and +60%),
  `map_s30.png` (best stage 30: planet 1's banner has no Heat chip any more).

## Not checked

- Not played by hand or on a phone.
- The Next stage path was checked by a test of the code and the numbers, not by a picture of a real chain of fights.
- The balance numbers in REVIEW-fz-heat.md do not change: they were all measured with a stage-60 kit, which is past
  the new door.

## Question for Rudy

- Heat now opens after stage 60 (the whole Campaign). The longevity plan has Heat on planets 1-2 around weeks 11-13,
  which fits. Would you rather it opened earlier, for example planet 1's Heat at stage 40? Then the rewards would need
  a lower first-clear pay on the early steps.
