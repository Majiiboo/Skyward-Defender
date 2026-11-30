# Campaign trail: the new look (2026-11-30)

Only `stage_map.gd` changed. No rule changed: stars, chests, notes, bounties, power costs and what
opens when are exactly as before (`campaign.gd` is untouched).
Before / after pictures: `captures_review/campaign_before.png`, `campaign_after_800.png`,
`campaign_after_1040.png`, `campaign_after_sheets.png`.

## What changed for the player
- **Stages are platforms.** Every stage is Luna's round platform (the one she painted for the
  Expedition board) with its number big on the deck. The path between them is her stepping stones.
- **Three states you can tell apart at a glance.**
  - Cleared: a cyan rim, lit stones behind it, three stars under it (gold = earned, dark = still to earn).
  - Next stage to play: the one bright thing on the screen. Gold rim that breathes, a soft beam, her
    landing ring widening, the hero standing on it, a gold PLAY chip over his head, a spark climbing
    the last stretch of path toward it.
  - Locked: dark platform, dim number, a small padlock.
- **Boss stages show the boss.** Stage 5 and 10 of each planet use Luna's bigger boss deck with the
  boss's own picture over it (a dark shape until you get there, dimmed once beaten). The words
  MINI-BOSS / BOSS are gone.
- **Each planet starts with a banner** (at its bottom, where you arrive): planet number, the element
  it is weak to, its name, its five enemies as small faces, and its stars as a bar with the three
  star-chest pods standing on it at 10 / 20 / 30. A ready pod is bigger, in a gold light that
  breathes: tap it. An opened pod is open with a green tick. A planet you have not reached shows dark
  shapes, a padlock and one condition ("Beat the Hive Mother").
- **A slim header** under the top bar always names the planet you are scrolling through, with its stars.
- **Story notes** are the commander's face in a ring beside the platform (gold and breathing with a
  "!" until read).
- **Bounties** are one small medal at the platform's shoulder: hollow gold ring = still to win, gold
  with a tick = won.
- **The page opens on the next stage** with a short glide up to it. A tapped platform dips, then its
  sheet slides up.
- **The stage sheet** now shows the stage's enemies as faces (dark "?" for ones never met), wave
  count, boss chip, weak-to chip, the three star goals as rows (lit and ticked when earned), what a
  first clear pays, one gold PLAY with its power cost, then "Set as my stage on Home" and the bounty.
- **The skies** sit on a layer behind the trail and move a little slower when you scroll. Luna's
  debris (wrecks over the Scrap Belt, rocks elsewhere) drifts at the sides and a few faint specks
  rise. The planets still blend into each other with no dividing line.
- **Elite** is the same trail in purple (purple rims and stones, a tick on cleared stages, a
  "5 / 10" bar on the banner instead of stars).
- The trail is about 60% longer than before (platforms need more room than rings).

## Held to the design bar
- One focal point: the gold PLAY stage. Gold is used for nothing else on the trail except stars and
  things ready to tap. Cleared is cyan on every planet (my first version used each planet's own
  colour; Scrap Belt and Magma are orange and looked like "play me").
- Only what is ready to tap moves: the next stage, a ready chest, an unread note. Platforms do not bob.
- Words removed: MINI-BOSS / BOSS labels, the "★ clear ★★ base above half ★★★ no damage" line, the
  chest pill sentence, "Chest opened" title.
- 16 px side margins; locked things are visible as dark shapes with a padlock.

## Measured
- Smoke check: OK.
- `tools/dev/scroll_test.gd` on the page: 15 of 15 places scrolled.
- `tools/dev/tap_test.gd` on the page: 3 of 3 buttons landed (Back, Standard, Elite).
- My own touch test on the platforms (real touch events, 6 px finger slide): 5 of 5 taps opened the
  sheet with no scroll; 5 of 5 drags of 140 px that started on a platform scrolled and opened nothing.
- Drawing: only platforms on screen are drawn (about 8 of 60). In battery saver the trail stops
  redrawing when nothing that breathes is on screen and the page is still.

## Not checked
- Not on a phone. Frame rate and heat not measured.
- The glide on opening and the tap dip were not watched as motion, only as still frames.
- Battery saver was checked in one capture only (no parallax, no debris, no specks; same clarity).
- A screen wider than 480 (tablet): the layout follows the width but was not captured.
- Sounds: the tap sound plays on a platform tap; not heard.
- The other builder's standard sheet in `ui_kit.gd`: this page still builds its own bottom sheet.
  Swap it over once that lands.

## Taste questions for Rudy
1. Cleared rims are cyan on every planet. Would you rather each planet light its platforms in its own
   colour (blue, orange, ice, green, teal)? It is one line to switch, but orange planets then compete
   with the gold "play here".
2. The banner sits at the START of a planet (below its first stage), so you meet it right after
   beating the previous boss. Before, the planet name was at the top of its band.
3. The faint rising specks and drifting debris are the only motion that is not "ready to tap". Keep,
   or take them away?
4. A boss you have beaten stays on its platform, dimmed. Alternative: remove it and leave the empty deck.
5. The three-star tick is gone (three gold stars say it). The bounty medal took its place at the
   shoulder. Too quiet, or right?
6. "Set as my stage on Home" is still a second button on the sheet. Is it still needed now that Home's
   PLAY always follows your furthest stage?
7. The Back button is 38 px tall (the tap test flags anything under 44). It is the same Back as on
   every other page, so I left it; it should be fixed for all pages at once.

## Pictures Luna could paint (none is needed for this to ship)
1. `route/platform_locked.png`, 256 x 169, same frame as `platform.png`: the same deck switched off
   (no lights, a closed iris or hatch in the middle). Today the lit deck is just drawn darker.
2. `route/platform_<planet>.png` x6 (`hive`, `scrap`, `magma`, `crystal`, `plasma`, `sentinel`),
   256 x 169, same frame and deck oval as `platform.png`: the deck themed to each planet (chitin and
   resin, welded scrap, basalt with lava seams, ice crystal, storm glass, black machine alloy). The
   shared graphite deck fits all six, so this is flavour only.
3. `backdrops/<planet>_tall.webp` for scrap, magma, crystal, plasma, sentinel, 720 x 2400: one tall
   sky per planet. Today those five planets repeat one 720 x 1280 picture twice, so the painting's
   own ground line shows once in the middle of the planet (visible on the Crystal World).
4. `icons/ic_bounty_open.png` and `ic_bounty_won.png`, 96 x 96 on black: a small medal, hollow and
   gold. Today it is a code ring and a gold dot with her tick.
5. `ui/commander_chip.png`, 128 x 128: the commander's face cut for a round frame (today the square
   portrait is cropped to a circle in code, which trims her hair).
