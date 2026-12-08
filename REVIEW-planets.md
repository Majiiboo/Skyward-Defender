# REVIEW: the Campaign as planets (7 Dec 2026, SETTLED-2026-12-07.md "CAMPAIGN AS PLANETS")

The long scroll of sixty platforms is gone. The Campaign page now shows ONE planet at a time, and it opens on the
planet you are playing. Nothing about stars, chests, story notes, bounties, Heat or Elite changed: only how the page
looks and how you move around it. Nothing new is saved.

## What you see

- **The planet, big, in the upper half.** It is Luna's Expedition painting of that planet: the same body each
  Campaign planet already wears at the top of Home (Hive = Expedition 7, Scrap = 5, Magma = 2, Crystal = 4,
  Plasma = 10, Sentinel = 12). Her cloud ring turns slowly over it. No new art, nothing redrawn: the pictures are the
  ones the Expedition picker already uses (`planets/exp_<n>_body.png` and `_clouds.png`).
- **The previous planet, small, in the top-left corner; the next one in the top-right.** Each has a small arrow
  beside it. Tap a corner planet, or swipe sideways anywhere, and the view glides: the big planet shrinks into its
  corner while the next one grows into the middle. This is also the "System" view, so there is no separate ring.
- **The ten stages as round stops on a curved route round the planet.** The route starts at the bottom, under the
  planet: stages 1 to 5 climb the left side, stages 6 to 10 climb the right side. Stage 5 (the mini-boss) and stage 10
  (the boss) are the two highest stops, a little bigger, with the mini-boss and the boss standing on them. The route
  never crosses the planet's face. The line between the stops is drawn in code: lit blue where you have been, gold into
  the stage you play next, faint dashes ahead.
- **The stops speak the shared kit's language:**
  - done: filled blue, its number, a green tick on its shoulder, its three stars under it
  - next: the ONE thing on the page that pulses (slowly), its number in gold, a gold PLAY under it
  - locked: dark, its number faint, a padlock on its shoulder
  - the stage you set for Home (when it is not the next one): the cool "selected" ring
  - a bounty still to win: a gold medal with a star on the stop's shoulder; won: a gold disc with a tick
- **The commander's face** sits beside stages 1, 5 and 10 once that story note is open (gold with a "!" while unread;
  it no longer pulses). Only a fresh note opens by itself, once, as before. The replay button stays in the bottom-left.
- **Under the planet:** PLANET 3, its name, its short tag. On a planet you have finished: the HEAT chip (tap it for the
  Heat sheet, as before). On a planet you have not reached: one line instead of "PLANET n", with a padlock:
  "Clear the Caldera Queen to land here".
- **At the foot:** the planet's stars (6/30) as a bar with its three star chests standing on it. A ready chest is lit
  gold (still, not pulsing): tap it to open it. On a planet not reached, the count and the chests are greyed.
- **Taps:** a stop opens the stage sheet exactly as before (PLAY, the bounty row, "Set as my stage on Home"). The planet
  or its name opens the planet sheet (its picture, enemies, bosses, star chests), as the old planet box did. A stop on a
  planet not reached still opens its sheet, which says "Clear stage N first".

## States, as tints of the same pictures (no new paintings)
- A planet not reached yet: the same body, dimmed and with most of its colour taken out.
- The planet you are on: full colour, a soft light of its own colour behind it.
- A finished planet: full colour and a warm glow ring.
- Elite: a purple-night wash over all six. The Standard | Elite tabs stay at the top; Elite has no stars or chests, so
  its foot shows "3/10" (how far up that planet you are).

## Beating stage 10
The next time you open the Campaign, it opens on the planet you just finished and plays a **PLANET CLEARED** moment
(the planet's picture, "Next: Crystal World"; a tap anywhere skips it). When it closes, the view glides to the next
planet, which starts dark and lights up into full colour. Then that planet's first story note opens, once.
It plays once per planet. It uses the visit mark the Campaign already kept ("seen_upto"), so an old save never sees an
old moment again. A save that has never opened the map since that mark existed only gets it for planet 1, right after
beating the Hive Mother.

## Moving
- Idle motion lives on the star only: the cloud ring and the next stop's slow pulse (and the boss you are about to fight
  stirs a little). It parks a few seconds after you stop touching the screen and never runs in Battery saver.
- A tap answers at once (the stop dips, then its sheet slides up). The glide is the one big move.

## Kept, all of it
Stage sheet, PLAY with its Fuel price, "Set as my stage on Home", bounties, star chests (and the chest opening), the
planet sheet, the story notes and the replay button, Heat after a planet is finished (and Home's "Heat N is open" line
still opens the right planet with its Heat sheet up), Elite, Back (Home, or Modes when you came from Modes). Home's Map
chip and the Modes Campaign banner still open this page. Dev mode still opens on the stage you picked.

## Pictures (captures_review/planets/, not in git; hints off, own save folder)
- `p24_800 / _960 / _1100`: a stage-24 save (Magma World on show).
- `locked4_800`: Plasma Storm, not reached (dark planet, dark stops, the "Clear ... to land here" line, greyed chests).
- `glide_800`: halfway between two planets.
- `sheet24_800`: the stage sheet from a tap on the next stop.
- `moment31_800`: the PLANET CLEARED moment.
- `elite_800`: Elite, planet 2 under the purple wash.
- `done_800`: everything finished, Hive World with its HEAT chip and badge.
- `new_800`: a brand-new save (the first story note opens over the page).

Device pass: nothing sits under a bottom bar (this page has none; the lowest thing, the chest numbers, ends about 36
units above the screen's bottom edge). No text is cut. Touch targets: stops 52 (a 26 radius), the corner planets
106 x 98, ready chests 60, story faces 50, the Heat chip 48 tall with its margin, replay 52. Fixed during the pass:
the "Clear ... to land here" line first sat lower, where the route narrows, and ran under two stops; it now stands where
PLANET n stands (the widest part of the bowl), and a quick check keeps every planet's name, tag and line clear of the
stops.

## Checks
- SMOKE OK (0 failures). A new PLANETS block in tools/dev/smoke.gd checks: the same body per planet as the Home crown
  (and that the pictures exist), the stage order on the arc, the moment-once rule (including old saves), the old scroll
  gone, the kit's states and motion tiers in use, only one thing pulsing, the page opening on the current planet, no
  stop on the planet's face or off the page, 5 and 10 at the high points with their bosses clear of the corners, names
  and lines clear of the stops on all six planets, the tints, the corner buttons (44+) and their glide, a locked stop's
  sheet, the stage sheet, the planet sheet, claiming a chest from the foot, the Heat chip, the whole PLANET CLEARED
  sequence (moment, glide, light-up, the new note, and no repeat on the next visit), and Elite's wash.
- Two older checks were updated because the page changed: "the boss stands centred" (now on its stop) and "a tap on
  the planet's box opens its sheet" (now its name). The motion ratchet is kept: no new tweens, the glide and the
  light-up go through Motion.
- MODES OK (78 of 78).

## Not done / not checked
- No real phone: the swipe, the glide's feel and the tap sizes were only tried on the PC.
- The planets' "extra" layers from the Expedition picker (moons, rings, meteors) are left out on purpose: they reach
  past the globe and would sit on the route. Only the body and the turning clouds are drawn.
- The glide is a plain slide-and-grow. If Rudy wants more (a faint painted atmosphere rim), that is Luna's, later, as
  the settled note says.
- Elite gets no "planet cleared" moment (Elite has no story either). Taste question for Rudy.
- If you beat two planet bosses between two visits (rare), only the newer one gets its moment.
- `tools/dev/trail_rest_probe.gd` and the Campaign part of `tools/dev/motion_probe.gd` measured the old scroll; the
  motion probe skips that part now (there is no scroll); the rest probe only opens the page and times it, and was not
  run this time (no frame-time numbers for the new page).
- Taste questions: the commander's face beside stage 5 and 10 sits between the boss stop and the planet; the chests on
  the foot bar are small (32-38 px), as they were on the old planet box.

## Review (7 Dec 2026, a second pair of eyes before the merge)

I checked this against SETTLED-2026-12-07.md (THE PAGE GRAMMAR, the GRAMMAR ADDENDUM, THE BIG OUTSIDE REVIEW, the
"only the one main next thing pulses" line and CAMPAIGN AS PLANETS) and REVIEW-kit.md, on main plus this branch. My
pictures are in captures_review/rv_planets/ (not in git). They use their own save folder (skybound_sim_rv_planets)
and hints are off: a stage-24 save at 480 x 800, 960 and 1100; a planet not reached (800, 1100); everything finished
(800, 1100); Elite (800, 960); a brand-new save with and without its first story note; the PLANET CLEARED moment; a
glide held halfway; and a save with a star chest waiting on an earlier planet.

**Two things were wrong. Both are fixed.**
1. **A star chest waiting on an earlier planet could not be seen.** Home's goal line says "A star chest is waiting in
   the Campaign" and opens this page. The page opens on the current planet (as it should), but the chest was on
   planet 1 and nothing pointed there. It happens easily: a player who reaches 20 stars on a planet and moves on
   without opening the map. Now the corner planet on that side carries the chest's own pod (Luna's picture on a dark
   disc with a thin gold ring) on its inner shoulder. It is still (it does not pulse) and it is a picture, not just a
   colour. Gliding over passes the mark along until the planet with the chest is on show (`wait_800.png`). The quick
   check has a new line for it.
2. **The phone's Back went straight Home and left two notes behind.** If the map was opened from Modes, the next visit
   from Home's Map chip came back to the Modes tab on Back. If it was opened on Elite, the next visit opened on Elite
   again. This was older than the planets work: the on-screen Back already forgot both, the phone's Back did not.
   The phone's Back now leaves the way the Back button does (`phone_back`). The quick check has a new line.

**Checked and fine**
- Every settled point is there. The page opens on the current planet. The planet is Luna's Expedition body with her
  clouds, the same body as the Home crown (the quick check keeps the two equal). The previous planet sits small and lit
  at the top left, the next small and dark at the top right. A tap or a swipe glides between them. The ten stages sit
  round the rim and across the foreground, never on the face. 5 and 10 are the bigger stops at the two high points,
  with their bosses on them. Story faces sit at 1, 5 and 10. The name and tag are under the planet. A planet not
  reached shows "Clear the Caldera Queen to land here", with its stops and chests dark. The PLANET CLEARED moment
  plays, then the glide, then the next planet lights up. The states are tints of the same picture.
- One difference from the settled text: the star chests stand on a star bar at the foot, not on the route itself.
  The chests open by stars, not by stages, so a chest on the route would sit at a stage it has nothing to do with. I
  think the bar is right; it is Rudy's call.
- The shared kit: the stops use the kit's pieces (`UIStates.tick`, `lock`, `LOCK_FILL` / `LOCK_EDGE`,
  `node_selected`, `pulse`, the idle loop and `achievement`). They are drawn by hand only because a stop carries its
  stage number, and the kit's `node()` has no room for one. No new look. The next stop is gold rather than the track's
  own colour, because gold is this page's one PLAY.
- Never by colour alone: done = a tick and stars; next = PLAY under it; locked = a padlock (the sheet says "Clear stage
  N first"); the stage set for Home = the cool selected ring; a planet not reached = the padlock line; a cleared
  planet = the Heat chip as well as its warm ring; a travelled route = a solid line, ahead = dashes.
- One gold action: the PLAY under the next stop. The ready chests are lit gold but are pictures to tap, not a second
  button. When everything is finished there is no PLAY at all.
- Idle motion: the clouds turn, the next stop's outline breathes, and its boss stirs when the next stop is a boss stop.
  All of it runs through `UIStates.idle`, parks and stays off in Battery saver. The story faces, chests, medals and
  corner marks are still.
- Old saves: nothing new is saved. The moment uses Campaign's visit mark. A save that has no mark sees a moment only
  for planet 1, right after the Hive Mother. The quick check covers both cases.
- Back: the Back button goes Home, or to the Modes tab when the map was opened from Modes (unchanged). A sheet closes
  first on the phone's Back. The Elite tabs reload the page.
- Luna's art is used as it is: the bodies and clouds, her pods, the bosses and the commander. Only the route, the
  rings, the chevrons and the marks are drawn in code, as the settled text says.
- Touch: stops 52, corner planets 106 x 98, ready chests 60, story faces 50, Heat chip 48, replay 52.
- Frame time (the old item left open): `tools/dev/trail_rest_probe.gd` at 480 x 960 on the stage-24 save. Opening:
  worst main thread 2.9 ms, worst frame 18.2 ms. At rest (idle running): main thread 2.0 ms on average, worst 2.8 ms,
  305 draw calls. The old scroll measured 3.2 ms and 519 draw calls (REVIEW-motion-phase3.md). This is a PC, not a
  phone.

**Open (for Rudy / Luna, not changed here)**
- The unbeaten bounty medals each have a soft gold glow. On a finished planet that is ten gold glows round the route
  (`done_800.png`). They were made easy to find on purpose (phone notes, Modes 6). If the page looks busy, the glow can
  go and the gold ring stay.
- The page's background tint keeps the colour of the planet it opened on while you glide to others. It is subtle.
- The commander's face beside 5 and 10 sits between the boss stop and the planet (the builder's note, agreed).
- Not changed: Elite has no PLANET CLEARED moment, and only the newer of two bosses beaten between visits gets one.
- No real phone: the swipe, the glide and the touch sizes were only tried on the PC.

**Checks:** SMOKE OK (0 failures) after the corner-mark fix. The phone-Back line (one function, one new quick-check line) was added after that run, and the long modes check was still running (38 of 78 cases passed, none failed) when this was written: run both again before the merge.
