# Size and look check (2026-12-03, night)

You asked: is the hero the right size next to the enemies and on the screen, and do the menus
(sizes, buttons, boxes, how things open, the overall look) look right? Three checks were run: one
measured the fight, one measured every menu, one gathered the published rules and reference games.
Nothing in the game was changed.

How to read the numbers: the game is 480 "game pixels" wide on every phone. On your S25 Ultra
that is about 480 x 1040, and 1 game pixel is about 0.15 mm. So 60 game pixels is about 9 mm,
roughly a thumb tip.

---

## 1. The fight: hero and enemy sizes

**Verdict: YES, the sizes are right. Leave the hero as he is.**

| | On screen (game px) | Share of screen width | On your phone |
|---|---|---|---|
| Rook (typical hero) | 49 x 67 | 10% | about 7.5 x 10 mm |
| Smallest heroes (Sparks, Patch) | about 45-47 wide | 9-10% | about 7 mm wide |
| Biggest heroes (Tundra bear, Ember with wings) | 79-95 wide | 16-20% | 12-15 mm |
| Small bugs (scout, mite, mote...) | about 50-65 wide | about hero size | |
| Middle bugs (drifter, hulk, crust...) | 70-105 wide | 1.4-2x the hero (1.6-1.7x late game) | |
| Mini-bosses | 137-171 wide (Thornwing 88) | 3-4x the hero | |
| Planet bosses | 157-373 wide | 65-78% of the screen, 6-7x the hero | |

Compared with the references:
- **The hero, 10% of the screen width**, sits in the middle of the usual band for this kind of
  game (about 8-12% for Archero / Survivor.io-style heroes and classic vertical shooters). Note:
  no game publishes these numbers; the band is an estimate from how those games look.
- **Small bugs the hero's size, elites 1.5-2x, bosses much bigger**: that is the usual
  ladder, and yours follows it. You can tell small bug, middle bug, mini-boss and boss apart at a
  glance. Your planet bosses are bigger than the usual estimate (35-60% of the width); that
  suits a "small hero against a giant" boss fight and nothing looked cramped.
- **His hit circle is smaller than his picture** (14 px against a 49 px wide body), the forgiving
  choice every good shooter makes. Big heroes like Tundra are NOT easier to hit; the circle is the
  same for all.
- **Your thumb never has to cover him.** A thumb is wider than the hero (about 60-90 px against
  49), but the drag moves him by how far your finger moves, so your finger can sit anywhere below him.
- **Crowds:** at stages 45-55 with 30-38 bugs on screen, the swarm fills the top half and the hero
  stays clear below it in every capture, on both screen shapes.
- **Next to the base:** the hero is about a third of the core's width. Looks right.

The heroes differ in size on purpose (small and quick against big and slow). Ember and Tundra are
about twice Sparks's width, and none of them looks wrong next to the enemies.

**Optional changes (your taste, not fixes):**
1. **Thornwing (stage 5 mini-boss) is slim**: 88 px wide, about the width of a regular middle
   bug, while the other mini-bosses are 137-171. Its boss bar and ring still mark it. If you want it
   to read more like a boss: size 104 -> 120 (stage_data.gd), which makes it about 101 x 194.
   Its hit circle stays the same. Small job. Leave it if you like the slim wasp.
2. **Ember**: only if he feels too big on your phone, build scale 1.15 -> 1.05 (about 87 x 89 px).
   Looks only; his hit circle does not change. I would not change it unasked.

**Two notes, no action needed:**
- The hero always starts (and on AUTO stays) at the same height, about 56-61% down the screen,
  on every phone. The code meant "200 px above the base", which on your tall phone would be lower.
  It looks fine and all the balance tuning was done at this height, so changing it would change the
  feel of AUTO. Only change it on purpose.
- Blaze's own fire bursts wash him out for a moment when they go off right next to him
  (picture 16). Only worth a look if you find Blaze hard to follow.

---

## 2. The menus

**Verdict: they look good and fit.** Every page, tab, sheet and pop-up that was opened fits on
both screen shapes (including your S25's tall shape). Nothing is cut off or hidden behind the bottom
bar. The screens look like one family: one gold main button on almost every screen, dark second
buttons, outline thirds, the same rounded corners, the same side margins on almost every page.

**How things open, measured, against the published rules (200-300 ms for a pop-up):**
- Sheets rise in about 0.24 s, with the page behind dimmed and blurred. On target.
- Tabs slide in about 0.18 s, the lit pill gliding along. On target.
- The bottom bar's glow glides in 0.36 s with one soft settle. Fine for a small flourish.
- The pod opening plays step by step (keycard, light, orb, doors, cards) and every step reads.

**Main buttons are finger-sized**: PLAY 104, gold buttons 46-58 tall, bottom bar 56 x 56, Back 76 x 44.
The Android rule is about 56 game px for main buttons; your gold ones are at or near it.

### Fix list, most important first

| # | What | Where | Why it matters | Job |
|---|---|---|---|---|
| 1 | **Bug: the bottom bar still works during a pod opening.** A tap on it (tested: MODES) jumps away and cuts the show off. The rewards are already saved, but the reveal and "Open another" are skipped. | hub.gd _on_nav_tap: ignore bar taps while the opening is up (it already marks itself as a cover) | A player who taps by accident loses the best moment of the game. The only one to fix before release. | Medium |
| 2 | **Smallest text too small**: Home side labels (PODS, PATROL, SEASON, LAB, GIFTS), Modes tags (NEW TODAY...), NEW chips, the reward tiles in a pod opening, "WHAT YOUR LAB GIVES NOW", Quests BONUS. They are 9-11 px. | hub.gd, modes.gd, ui_kit.gd new_chip, rewards.gd / chest_reveal.gd, research_page.gd | Hard to read at arm's length. The rules put the smallest text at about 13-14 px here; at least raise these to 12. | Small |
| 3 | **Tab strips a little short**: 38 px for page tabs, 36 for sub-tabs. | tab_strip.gd: 38 -> 44, 36 -> 40 | The most-tapped small control in the game. Pages move down a few px. | Small |
| 4 | **Star Chart is the one page still built the old way**: narrower margins (12 instead of 16), a smaller Back (70 x 33), and "All bonuses" 28 px tall sitting on the swipe-home strip at the bottom. | star_chart.gd | A swipe home can hit "All bonuses", and the page looks slightly off next to the others. | Small |
| 5 | **Forge**: narrow margins (12), and the "i" on each part is a 22 px dot. A miss lands on the part and merges it instead. | forge.gd | An accidental merge. Keep the dot's look, give it a bigger invisible tap area. | Small |
| 6 | **Home menu button 34 x 34**, the smallest on Home, and its menu holds only Settings. | hub.gd | Make it 44 like the pills next to it; maybe open Settings directly. | Small |
| 7 | **Other short tap areas** (30-38 tall): Standard/Elite, "Rook is ready to ASCEND", the weakness chip, the hero's element chip, Try, Mastery, Reset, Skip, Research START. | hub.gd, gear.gd, settings, chest_reveal.gd, research_page.gd | Grow the tap area to 44 without changing the look. | Small |
| 8 | **"Have a code?"** is a thin strip pinned under every Store tab. It eats list room and cuts the Legendary Pod card in half on a shorter phone. | store.gd | Move it to the end of the Store list (or Settings > About). | Small |
| 9 | **Research has no gold button**: three dark STARTs, no single "do this". | research_page.gd | Make the first START you can afford gold (the one-gold-button rule). | Small |
| 10 | **Headers behave differently**: on Modes and Quests the title scrolls away; on Store and Heroes it stays. | modes.gd, quests.gd | Small consistency point. Pick one way for all. | Small |

None of these needs Luna. All are small number changes except #1.

### Done (2026-12-03, late night): fix list items 1 to 10
1. **Bottom bar during a pod opening**: a bar tap does nothing while a pod opening is on (hub.gd `_pod_show_up`, checked
   first in `_on_nav_tap`); once the opening closes the bar works again. Tested headless: a MODES tap during the
   opening left Home and the opening in place; the same tap after it went to Modes.
2. **Smallest text to 12 px**: Home side labels (PODS, PATROL, SEASON, GIFTS, and LAB in research_badge.gd), the
   Home NEXT chip, Modes corner tags, every NEW chip (ui_kit.gd new_chip and the reward tile's NEW), Quests BONUS,
   "WHAT YOUR LAB GIVES NOW". Pod opening: the tray under the card stack may now be full size (was at most 80%),
   so a few tiles read at 12 px while the cards turn; a 10-item pod's tray still shrinks to fit (a passing preview,
   the summary after it is all 12 px and up).
3. **Tab strips**: 38 -> 44 (page tabs), 36 -> 40 (sub-tabs), tab_strip.gd.
4. **Star Chart**: 16 px side margins, the house Back (76 x 44), "All bonuses" 44 tall, and the page's bottom margin
   adds the phone's swipe-strip height (NavDock.gesture_inset) so it is clear of it.
5. **Forge**: 16 px side margins. The "i" dot already had a clear 44 x 44 tap area around it (it was added in an
   earlier round); its look is unchanged.
6. **Home menu button**: 44 x 44, round, like the pills beside it (icon 18).
7. **Short tap areas now 44 tall, same look** (new UIKit.tap_tall: the button grows, its drawn box is pulled in by a
   negative expand margin): Home's weakness chip, the enemies chip, Standard / Elite (the toggle's 44 is all
   finger now, the lit capsule still 38), "Rook is ready to ASCEND"; the hero's element chip (the other chips of
   that row keep their own height); Try; Mastery; Settings Reset; the pod opening's Skip; Research START. The rows
   holding them grew by the difference (a few px; Home's stage block about 30 px in all).
8. **"Have a code?"** is the last line of the Store tab's list (a 44 px outline button), no longer pinned under
   every tab.
9. **Research**: when the bench has no suggestion of its own (equal prices, a new lab), the first START of the open
   group you can pay is gold (and its card has the gold edge); the others stay dark. With a suggestion, the gold
   START stays on the bench as before.
10. **Headers**: Modes and Quests now keep Back, the title (and on Quests the wallet and tabs) fixed and only the
   list scrolls, as Store, Heroes and the Lab already did.

Not checked: a real phone (the swipe strip, touch), sound, the Skip button in a picture (the capture stops hide
it; its size is from the code), the Store's last line on a short phone. Pictures: `captures_review/menufix/`
(b_* before, a_* after).

### Fixed after review
- Home's weakness chip (the snowflake next to the stage name): fix 7 made its finger area 44 px but kept the pill
  drawn 30 tall. Home repaints the chip with fresh boxes when it shows (and when the element edge changes), and
  those boxes were drawn the full 44 tall again. The repaint now pulls them back in to 30 (hub.gd `_paint_weak`).
  The other Home chips (goal, enemies) are never repainted, so they keep their size.
- The Lab could still open with no gold START (fix 9): when two cheapest projects cost the same (nothing is
  "suggested") and the open group had nothing you can start, no button was gold and no tab had a dot. Now the page
  opens on the first group with something to start, and in that case the other groups with a START get a dot
  (research_page.gd `_has_startable`).
- Not checked: a picture of either; smoke and the long modes check passed.

### Your decisions (taste, not faults)
- **Mint FREE buttons in the Store.** Mint is a fourth button colour next to gold, dark and outline.
  On the Store tab the gold daily gift and the mint FREE pod both shout "tap me"; on Offers there
  are two mint FREE and no gold. Keep mint as "free", or make a ready FREE claim gold?
- **Empty sky on Home on your tall phone.** About 40% of the screen between the stage line and
  PLAY is empty sky. It looks calm, not broken. Keep it, or stand the chosen hero's showcase pose
  there (already cut, no new art)?
- **Thornwing size** and **Ember size**: see section 1.

---

## 3. What only your phone can tell

- **How the hero feels under your thumb when you steer by hand.** Every fight here ran on AUTO.
- **Whether the small text (item 2) and the short buttons (items 3-7) feel small** to you. The mm
  sizes are worked out from the S25's specs, not measured on it. If you have Samsung's screen zoom
  turned up, the game does NOT get bigger with it.
- **The real gesture strip at the bottom** (item 4 sits on it) and the notch at the top.
- **Motion live and with sound.** The timings were read frame by frame, not watched at full speed.
- **Blaze's fire** hiding him for a moment, and whether **Ember** feels too big.
- Not looked at in this check: Elite, Enraged and Champion fights, Expedition, Horde, Boss Rush,
  Neon looks other than Rook and Tundra, the drone, the shortest phone shape, and some pages
  (Daily Spin, Season, the Base sub-tabs, the Campaign stage sheet, Settings Fight/About).

---

## Pictures to look at

All in `captures_review/size_audit/` (on the PC, not in the game).

Fight (`fight_scale/`):
- `01_lineup_heroes_and_enemies_true_scale.png`: all 12 heroes next to each family's bugs, true size
- `02_lineup_minibosses_bosses_true_scale.png`: heroes next to the mini-bosses and bosses (Thornwing
  is drawn too small in this one; in the fight it is about 1.5x this)
- `11_rook_stage45_crowd30.png`, `12_tundra_stage45_crowd34.png`, `14_orbit_stage55_crowd38.png`: big crowds
- `13_sparks_stage45.png` (smallest hero), `15_ember_stage25.png` (widest hero)
- `20` to `23`: the four planet bosses; `24_mini_thornwing_rook.png`, `25_mini_wrecker_frost.png`
- `26_tall_480x1040_rook_stage45.png`, `27_tall_480x1040_ember_stage25.png`: your phone's shape
- `16_blaze_stage35_fx_over_hero.png`: Blaze's fire over him
- `30_zoom_x2_rook_sparks_rookneon_tundraneon.png`, `31_zoom_x2_thornwing.png`: close-ups
- `measure.txt`: every measurement

Menus:
- `02_main_pages_480x1040.png` (your phone's shape) and `01_main_pages_480x960.png`
- `03_sheets_popups_480x1040.png`, `04_tabs_480x1040.png`, `05_full_pages_480x1040.png`
- `06_motion_sheet_rise_fuel.png`, `07_motion_level_sheet_and_weapon_page.png`,
  `08_motion_pod_opening.png`, `10_motion_bottom_bar_glide_gesture24.png`,
  `11_motion_tab_heroes_to_base.png`, `12_motion_tab_store_to_offers.png`: frame strips of things opening
- `09_bug_bar_tap_during_pod_opening_leaves_store.png`, `09b_pod_opening_bar_still_live.png`: the bug in item 1
- `raw_1040/` and `raw_960/`: every page full size, each with a .txt listing its button and text sizes
