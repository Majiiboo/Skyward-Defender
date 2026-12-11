# REVIEW of w2_campaign (10 Dec night): the two Campaign route mock-ups + the boss on the stage sheet

Reviewer's branch: review-w2_campaign (m487e + the builder's branch worktree-wf_1e40cc0e-01b-4 + two small fixes).

## Verdict: GOOD TO MERGE
The shipped game does not change apart from one thing that is meant to be live: a boss stage's sheet now shows its
boss. The two mock-ups (A "three rows a planet", B "one long road") only appear on a test build when Dev mode picks
them, so tonight's build still opens today's map.

## What I checked (not taking the builder's word)
- **The whole diff against m487e.** Only stage_map.gd, settings.gd (one button on the Dev tab, only when Dev mode is
  on), the new campaign_route.gd, smoke and test tools. No rule, reward, price, unlock, star count, chest content,
  enemy or fight number changed. No fight reads any changed file (battle.gd only names settings.gd in a comment), so
  modes_check was not needed.
- **Real presses** (tools/dev/rv_w2c.gd, a finger as the tap-storm test sends it) on a fresh save, a stage 8 save, a
  stage 40 save and a rich save (all 60 cleared), both mock-ups: the stage to play is on screen on opening; one tap
  opens one stage sheet; a fast double tap still opens ONE; closing leaves nothing behind; a drag scrolls and opens
  nothing; a fast double tap on a ready star chest claims ONE chest. Reduce motion: the "next planet" scroll is a jump.
  All passed (RV_W2C OK) after the fix below.
- **Sizes:** 480 x 960, 480 x 854 and 864 wide (pictures below). Nothing is cut off or overlapping at any of them.
- **The live boss banner** (sheet_boss_met / unmet / mini pictures of the builder): Luna's boss large in a soft light,
  his name under it; a boss never met is a dark shape with "???". Looks right and fits on a 854-tall screen.

## What I fixed
1. **A bug: tapping an already OPENED star chest opened the NEXT one.** In the mock-ups, a tap on any chest of a
   planet claimed the next ready chest, even when you tapped one you had already opened. Today's map only answers a
   tap on a ready chest. Now the mock-ups do the same: only a ready chest opens; an opened one or one still to earn
   shows the planet sheet. (Nothing about what a chest gives or costs changed.)
2. **Look: the road opened with its planet cut in half by the bottom of the screen** (and the commander button sat on
   it). Now the road opens with the whole planet standing above the foot of the screen, the stage to play still in
   view. Before: the builder's `captures_review/w2_campaign/early_road.png` (old); after:
   `captures_review/rv_w2_campaign/early_road_after.png`, `far_road_after.png`. The comparison sheet
   `captures_review/w2_campaign/campaign_compare.png` was remade with this.
3. A dead leftover expression in the planet-name line was removed (no visible change).

## Honest look verdict
- **A (rows)** is the cleaner, more "premium" of the two: one planet a screen, the planet big at the top, its ten
  stages and three chests in tidy rows, the story strip under it. Reads at a glance. On a wide screen it is excellent.
- **B (road)** feels more like a journey and the story strips sit naturally on it, but it is sparser: one screen
  shows half a planet and 6-8 stages with a lot of empty sky, and on a fresh save the planet's name sits under the top
  bar until you scroll.
- Both are good enough to judge honestly. Neither is "finished": the story strips are empty frames until Luna paints
  them.

## Pictures (captures_review/)
- `w2_campaign/campaign_compare.png`: the one picture for Rudy (today / rows / road, stage 8 and stage 40), remade.
- `rv_w2_campaign/`: early_rows_after, early_road_after, far_rows_after, far_road_after (480 x 960), fresh_rows,
  fresh_road (new player), early_rows_854, early_road_854 (480 x 854), far_rows_864w, far_road_864w,
  far_current_864w (864 wide).

## NOT checked
- Nothing on a phone; no frame time of the long road on a phone (it draws all 60 stages once, then only the current
  stage moves; should be light).
- The "planet cleared" moment followed by the scroll to the next planet was not seen in a picture (the Reduce motion
  jump was checked by code).
- The commander replay button (bottom left) still floats over the route while scrolling: it can cover a strip's corner
  or a planet's name for a moment. It is the page's own button; left as is.

## Open questions for Rudy (the builder's, still open)
1. A (rows) or B (road)? Settings > Dev > Dev mode on > "Campaign route" (Today / Rows / Road) shows them with your
   real progress; the pick stays when you turn Dev mode off.
2. Chests drawn after stages 3, 6 and 10, needing 10 / 20 / 30 stars: keep, or move them?
3. The boss banner on boss sheets is live: say if you want it smaller.

## Smoke
New last block `rv_w2_campaign:` (an opened chest claims nothing, the ready one claims; the road opens with the planet
whole). SMOKE OK (0 failures).
