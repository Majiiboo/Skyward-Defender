# REVIEW: w2_campaign (10 Dec night) — two Campaign route mock-ups + the boss on the stage sheet

PREMIUM-PLAN-2026-12-10.md B7. Rudy's play notes 10 Dec, 15-16: he likes the planets, not the U of stages round them,
and wants a coherent route with room for comic strips between planets.

## The one picture to look at
`captures_review/w2_campaign/campaign_compare.png`: three columns (TODAY'S MAP, A THREE ROWS A PLANET, B ONE LONG
ROAD), top row on a stage 8 save, bottom row on a stage 40 save (the planet 4 boss to play).

## What changed
1. **Two route mock-ups, OFF by default.** The game you ship tonight still opens today's map (the U). The switch is
   `StageMap.ROUTE := "current"` in stage_map.gd; "rows" and "road" are the mock-ups (new file campaign_route.gd).
   - **A: Three rows a planet** (Luna's idea). About one screen per planet, read top to bottom: the planet, its name
     and stars, then its ten stages in three back-and-forth rows (1-3 and a chest, 4-6 and a chest, 7-10 with the boss
     last), the third chest under the boss, then the road drops down the side into the next planet.
   - **B: One long road** (ChatGPT's idea). One winding road climbing from the bottom through all six planets; each
     planet stands large beside the road, half off the screen edge, its name above it.
   - **Both:** real stages and real save state (cleared with stars, the one gold stage to PLAY, the rest dim), the
     boss and mini-boss standing on their nodes, the three **star chests are places on the road** (after stage 3, 6
     and 10; a ready one glows gold and opens on a tap; the stars they need are unchanged: 10/20/30), a **story strip
     frame between every two planets** plus an "Opening" strip before planet 1 and a "Finale" after planet 6 (an
     empty three-panel comic frame over Luna's horizon of the next planet, marked "comic strip later"). The page
     scrolls (the house list feel, rubber band at the ends) and opens with the stage to play in view. A tap on a stage
     opens the normal stage sheet; on a planet or its name, the planet sheet; on a commander face, the story note.
   - Cleaner marks in both mock-ups (from the Campaign audit, finding 12): no green tick on a cleared stage (the stars
     already say it), no padlock on every locked stage (they just dim), the bounty is its own gold diamond instead of
     a star beside the star rating.
2. **How Rudy can try them on the phone:** Settings > Dev > (with Dev mode on) "Campaign route": Today / Rows / Road.
   The pick stays when Dev mode is switched off again (so you can see the mock-up with your real progress). A store
   build never reads it. Elite always shows today's map.
3. **LIVE (everyone gets this): a boss stage's sheet shows its boss.** At the top of the sheet of stages 5, 10, 15 ...:
   Luna's painting of the boss large in a soft light of his colour, his name under it. A boss you never met is a dark
   shape with "???" (no spoiler). Pictures: `sheet_boss_met.png` (stage 30), `sheet_boss_unmet.png` (stage 40),
   `sheet_mini_met.png` (stage 35). Plain stages are unchanged.

## Pictures (captures_review/w2_campaign/, all 480 x 960)
- `early_current.png`, `early_rows.png`, `early_road.png`: stage 8 save.
- `far_current.png`, `far_rows.png`, `far_road.png`: stage 40 save.
- `scroll_current.png` (today: planets 1-4 swiped), `scroll_rows.png`, `scroll_road.png`: four places down each route
  (single frames `strip_<route>_0..3.png`).
- `rows_tap_sheet.png`, `road_tap_sheet.png`: a tap on a stage in each mock-up opens the stage sheet.
- `settings_dev_route.png`: the switch in Settings > Dev.
- Remake them: `tools/dev/w2c_saves.gd` (the two saves), `tools/dev/w2c_shot.sh`, `tools/dev/w2c_compare.sh`.

## Rules, numbers, art
- No rule, reward, price, unlock, star count or chest content changed. The chests only moved on the page.
- Only Luna's pictures were placed (planets, clouds, pods, bosses, horizons). The road, plates, strip frames and the
  bounty diamond are drawn interface, like today's map.
- Motion: the opening jump, the scroll (house KineticScroll), the stage dip on tap, the node pulse and turning clouds
  (the same idle loop, parked after a while and off in Battery saver); Reduce motion makes the "planet cleared"
  scroll-on a jump.

## Checked
- Smoke: new block `_check_w2_campaign` (ROUTE stays "current"; both mock-ups: 60 stages, 18 chests, 7 strips, no
  stage overlapping another, a chest, a planet or a strip, inside the screen; opens with the stage to play in view;
  taps on a node and on a boss portrait; a tap opens the stage sheet; the boss banner met / never met / absent on a
  plain stage). Full smoke: SMOKE OK (0 failures).
- modes_check NOT run: no fight reads stage_map.gd, campaign_route.gd or settings.gd.

## NOT checked
- Nothing seen on a phone; no frame timing of the long road on a phone (it draws all 60 stages at once, the live
  part only the current stage; should be light, not measured).
- The "planet cleared" moment followed by the scroll-on was not captured in a mock-up (code path only).
- The replay button (commander face, bottom left) floats over the mock-ups and can sit over a planet's name on the
  road while scrolling (see `scroll_road.png`, second frame).
- Heat (cleared planets) has no chip on the mock-ups; it stays on the stage sheet's stepper.
- Elite never uses the mock-ups.

## Open questions for Rudy
1. **A (rows) or B (road)?** Claude leans to B for the story (the strips sit naturally on the road) and A for
   reading one planet at a time. Pick by looking at `campaign_compare.png` or on the phone.
2. The road reads bottom-up (you climb); rows read top-down. If you pick one, should it read the other way?
3. Chests after stages 3, 6 and 10 are only places on the page; the stars they need stay 10/20/30. OK, or should the
   chests sit where a perfect run would earn them (after 4, 7, 10)?
4. The story strips are empty frames now. The comic panels are Luna's (SETTLED 10 Dec row 14: later).

## For Luna (later, only if Rudy picks one)
- Comic strips: 7 strips, three panels each, about 3:1 wide (the frame is 448 x 112 on screen, so paint 1344 x 336
  or larger), plain black background around the panels: opening, the five planet changes, finale.
- A small bounty mark for the route (AUDIT-au_modes 13), about 64 x 64, plain black background (today a drawn gold
  diamond stands in).
