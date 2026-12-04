# Expedition 1: "you land on the planet" (prototype, 2026-12-04)

Rudy approved a full Expedition overhaul: the map is the planet's painted surface, the stops are landmarks,
the hero travels the path. This is the WORKING PROTOTYPE FOR EXPEDITION 1 (Quiet Threshold) ONLY, so it can
be played on the phone. Expeditions 2-12 keep today's floating board until their art exists.

## What you will see

1. **The landing.** The first time the expedition's map opens, the screen starts white with clouds, the
   map rushes up from far above and the hero drops onto Luna's landing pad (about 1.2 s). A tap skips it.
   It plays once per attempt (not on later visits, not for stage 2 and 3: those keep the "STAGE 2 OF 3"
   fly-on).
2. **The map is Luna's painting**, edge to edge, bright, scrolling up and down with the same smooth list
   as the rest of the game. It opens at the bottom (or where the hero is) and follows him.
3. **Stops are her landmarks on the clearings**: a bug nest = a fight; the red spiked fortress = an elite,
   a champion (a little bigger) or an enraged pack (both also glow red underneath); the crash site with the
   scrap on the ground = a supply cache; the landing pad = the start; the boss waits at the glowing gate.
   No floating wreckage between stops any more.
4. **Choices**: where a row offers two to four stops they stand side by side around that clearing. The
   gold dotted way from the hero runs along the painted path and forks after the clearing between.
5. **States**: cleared stops stay lit with a small green tick and white footsteps behind him; the stops he
   can go to now breathe gently with a gold ring; later stops are a little soft; stops he passed by fade.
6. **Tap a breathing stop**: a short sheet with her picture, its name, one line, and one gold GO. Tap
   outside to put it away. After GO the hero travels the winding path there (about 0.85 s, the map follows)
   and the fight starts as today, or the station sheet opens as today.
7. **Coming back from a fight** the map opens where he stands; the stop he won lights up with its tick.

## What to try on the phone

- Start Expedition 1 and watch the landing; start another attempt and tap during the landing to skip it.
- Scroll the map with a flick: does it feel like the other lists? Is the gate at the top worth scrolling to?
- Tap a stop you cannot reach yet (it says "Not on your way" or what it is). Hold a stop: it says what it is.
- Pick a stop in a row of three or four: is it clear which ones you can go to?
- Win a fight and come back: is it clear where you are and what you have cleared?
- Leave the phone still for 10 s on the map: the breathing should stop (battery), a touch wakes it.

## Rules: what changed and what did not

Nothing in the rules of a run changed: lives, rewards, Expedition cards, prizes, leaving a fight costs a
life, the 24-hour clock, the three stages. ONE THING TO DECIDE: the floating board had stepping stones between
the rows, with a dead end and two retreats. On the landed map the hero travels the painted path instead, so
the stones are not shown: the game still writes the hops over them, taking the shortest way (never into the
dead end), and the retreat button is hidden. So on Expedition 1 you can no longer walk into the dead end by
mistake. The slipstream (the launcher that skips a row) is still there: it shows as a stop two rows ahead with
cyan chevrons and a cyan dotted way, and the sheet says "Slipstream: skips a stop". If you want the stones and
the dead-end gamble back on the landed maps, Luna would need to paint small stepping places along the paths.

## Stand-in art (until Luna's pictures arrive tonight)

| Stop / layer | Shown now | Luna's picture (drop into art_src/exp1/, run tools/cut_exp1.gd, then --import) |
|---|---|---|
| Boss | her bug nest, 1.5x bigger, tinted red, red glow | lm_boss.png |
| Healing station | her old green cross emblem on a disc of light | lm_camp.png |
| Field works | her old wrench emblem on a disc of light | lm_trader.png |
| Signal beacon (free card) | her old card emblem on a disc of light | lm_mystery.png |
| The hero travelling | the hero himself flying (as on the board) | lm_rover.png (then the rover drives, the hero hides) |
| Mist | none | exp1_mist.png (white mist on black: it drifts over the land) |
| Landing clouds | a white haze and soft light parting (code light, no picture) | her cloud layer was sent back |

The names are already wired: once a picture is cut, it shows with no code change. (If her names for the
stations are meant differently, e.g. "trader" for the supply cache, it is one line in exp_land.gd LM_OF.)

## How it is built (for the next session)

- exp_land.gd (ExpLand): the clearings of her picture measured by eye on a 50 px grid, which clearing each row
  stands on (rows on the pad and the four clearings nearest the middle; the rest are where the path runs
  between rows), the landmark per kind with fallbacks, the path spline.
- run_map.gd, the `_ld_*` functions at the end: drawing, taps, the GO sheet, the travel (Motion.timed
  STANDARD 0.85 s), the landing (Motion.timed EMPH_DECEL 1.2 s), the hop writing. The floating board is
  untouched for every other expedition.
- Her picture is drawn 1.6 page widths wide (the middle shows; all clearings fit), with 96 px of its own top
  edge stretched above it so the gate clears the top strip. The top strip floats on a soft dark shade.
- Phone memory: route/exp1/map.png is imported VRAM compressed (ETC2 on the phone, about 0.8 MB of video
  memory instead of 6 MB); the landmarks are cut at 360 px.
- Drawing: the map is redrawn only while something moves (the travel, the landing, the rings, the breathing).
  The breathing is a Motion.ambient loop: it stops 8 s after the last touch and the screen parks. (The board of
  the other expeditions still redraws every frame, as before.)
- Captures: tools/dev/exp1land_capture.gd (EL_SEED, EL_STEPS, EL_LZ, EL_CALL, EL_SHOTS, header has the rest).
  Pictures in captures_review/exp1land/ (git-excluded): landing_strip, start, mid, choice_row, sheet, boss,
  travel_strip at 480 x 1040 and 480 x 960.

## Not checked

- Not on a phone: frame rate, how the breathing parks, touch sizes of the smaller landmarks near the top.
- Not played by hand through a whole attempt in a window (modes_check plays one through the page's own way in).
- The landing's first frames: on a slow phone the page's load could eat part of the dive (it waits for the
  first drawn frame before it starts).
- Sound: the landing and the travel use the existing tap / upgrade sounds; nobody has listened.
- The 3-4 wide rows near the top crowd the boss a little; the hero standing beside a stop can cover the stop
  next to it.

## Fixed after review (2026-12-04)

1. **A run could get stuck on the landed map.** If the game died during an Expedition 1 fight (or an old board
   save stopped mid-hop), he came back standing on a stepping stone right beside the stop he had left. The map
   then offered nothing, tapping that stop said "Not on your way", and there was no retreat or slipstream:
   the run could not move. Now, on a stone, every stop that stone reaches is offered (run_map.gd
   `_ld_choices`); travelling there writes no hops and the stop opens as usual. modes_check checks it on the
   real page: every stone of the next gap, each must offer at least one stop it really reaches.
2. **Rows of 3 or 4 overlapped and stood in the water.** Each row now owns two clearings of her path and two
   grass spots beside them (exp_land.gd ROW_SPOTS, measured on her picture with a 50 px grid laid over it,
   all clear of the streams); a row of n takes n of them (PICKS; one stop still stands on the middle clearing).
   Landmarks in a row of 3 are 8% smaller, of 4 14% smaller. Her empty left-hand clearings are used now.
   The rover still drives her painted path: from clearing to clearing in order, stepping off it where nearest
   for a grass spot (no turning back). The top row stays clear of the boss and the header.
3. **He covered the stop beside him.** He now stands in front of (below) his own landmark.

Pictures (captures_review/exp1land/, git-excluded): s8_bot_960 and s8_top_960 (rows 3/4/3/3), s6_step1_960
(a row of four, standing on it), s8_step2_1040 (standing on the left grass spot of a row of four).
Not checked: a phone; a crash by hand (the stuck case is checked by modes_check, not by killing the game).
An old board save left on a DEAD-END stone (only possible by hopping by hand on the board before this build)
still has no way on: the landed map has no retreat button.
