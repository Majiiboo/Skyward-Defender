# Audit "au_store": Store, Quests, Season, Patrol, Settings, Field Guide, What's New, title, the bottom bar

10 Dec 2026, build dev486. An audit only: no game code was changed.

How it was done: every page was captured at 480 x 960 with two made-up saves (EARLY = stage 5, 900 coins;
RICH = stage 46, 48,200 coins, 1,240 crystals, beacons, keycards, a full Patrol), 97 pictures; about 60 were looked at one by one (every page and tab in at least one state, most in
both; the rest are the second state of a page already seen).
Pictures are in `captures_review/au_store/` (names end `_early` / `_rich`). The standard they were held against is
today's Home (`home_rich.png`), the Heroes page (`heroes_rich.png`) and the new Recruit page (`beacon_rich.png`):
one big painted thing a page, one gold button, little text.

NOT checked: nothing was seen moving (stills only), nothing on a phone, no sound. Motion (page slides, sheet rise,
claim effects) is therefore not judged here. The Dev tab of Settings and the Modes pages are outside this part.
Left alone because they are already decided or being built (PLAY-NOTES / SETTLED 10 Dec): the Recruit banner and
page, the welcome-back boxes (gift + Patrol), the "now you have" line, lost taps, Today's Mission.

## The short version

The Store's first tab, Quests > Career, Patrol, Settings, the Field Guide's Planets tab, the title screen and the
pop-ups are in the family now. What is still clearly below Home and Heroes:
1. the Season page (a table of 60 small chips, and hard to find),
2. the Supplies tab (one long scroll of seven sections with holes in the grid),
3. Milestones vs the Trophy Wall (the same ten achievements twice, the good version hidden),
4. the bottom bar (four of five icons carry no name),
5. the Daily quests (eight equal cards, eight "Go" buttons, near-twin tasks).

## Findings, ranked by how much a player would feel it

### 1. The Season page is a spreadsheet, and it is buried  (M)
- Seen: `season_rich.png`, `season_scroll_rich.png`, `season_early.png`. Thirty rows of two small pills each; every
  row looks the same, tier 30 (the big prize) looks like tier 3. No mark for "you are here", no picture, the tier
  badge is a gold "0". The Premium column is simply greyed. When you cannot pay, the main button's words turn red
  ("UNLOCK PREMIUM · 800 crystals"), which reads as an error message.
- Finding it: after its unlock moment the only door is Store > Supplies > scroll down to "This month" > Open
  (`store1_scroll_rich.png`). Four actions for something a player should look at daily.
- Why below the standard: DESIGN-BAR 1 (no focal point), 2 (60 things compete), 4 (the page does not pull forward).
- Smallest fix: (a) rows in three clear states: claimed (dim, tick), READY (gold edge, breathes), ahead (normal);
  the list opens scrolled to your tier; (b) every 5th tier a taller row with the reward's picture, tier 30 a
  capstone card pinned at the top ("Final reward"); (c) a padlock on the Premium column head instead of grey
  pills; (d) the unlock button stays a calm dark button with a red PRICE only (UIKit.price), never red words;
  (e) a Season chip on Home's shortcut row (with Recruit / Lab / Gifts) carrying the red dot when a tier is ready.
- Files: season_page.gd `_fill`; hub.gd shortcut row + `_season_open`; store.gd `_season_banner` stays.
- Luna: optional, one wide header painting for the season ("Void Watch", about 448 x 160 on black). Not needed
  for (a)-(e).
- Rules / economy: no.

### 2. Supplies is one long scroll with holes in it  (M)
- Seen: `store1_rich.png`, `store1_scroll_rich.png`, `store1_scroll2_rich.png`, `store1_early.png`. Seven sections
  down one page (Today, This week, This month, Coins, Fuel, Parts, Special parts). Weekly Pack, Monthly Pack and
  Fuel each sit ALONE in a three-wide grid with two empty places beside them; Today has five tiles, so a hole too.
  For an early player the page is: one free pack, then six coin packs he cannot pay for (all prices red).
- Why: Rudy's menu rule (sub-tabs, not long scrolls), DESIGN-BAR 3 (air, grid).
- Smallest fix: three sub-tabs under the white strip with UIKit.sub_tabs: "Free & deals" (Daily Pack, Daily Spin,
  Weekly Pack, Monthly Pack on ONE row of free things, then today's deals, then the Season banner), "Coins & Fuel",
  "Parts". The existing section keys (`supply_kind`) map straight onto the sub-tabs, so every "where do I get
  this" link keeps working. A lone tile becomes a wide tile (as the Season banner already is).
- Files: store.gd `_section`, `_supply_head`, `_open_section`, `_scroll_to_section`, `_tile_grid`, `_pack_tile`,
  `_spin_tile`.
- Luna: no. Rules: no.

### 3. Milestones and the Trophy Wall show the same thing twice, and the good one is hidden  (S-M)
- Seen: `quests2_rich.png`, `quests2_early.png` (Quests > Milestones: a grid of medals; the locked ones are nearly
  black discs, the shape inside cannot be read), `trophy_rich.png` (the Trophy Wall: Luna's pedestals and statues,
  far better looking). The Wall opens ONLY from Home > face > Profile > Trophies (`pop_profile_early.png`), three
  taps deep, as a second-rank button. Milestones has no door to it. The Wall's Back goes to Home, not to where you
  came from.
- Why: DESIGN-BAR 5 (two pages doing one job differently), 4 (locked things should be visible dark shapes).
- Smallest fix: a "Trophy Wall" door in the Milestones summary card (right side, where "Claim all" sits when
  nothing is ready; a small picture of a pedestal); locked medals drawn with UIKit.LOCKED_TINT so the emblem reads;
  the Wall's Back returns to Quests > Milestones when opened from there (a root meta, as season_page does with
  `season_from_store`). After a medal claim, the reward card offers "See it on the Wall".
- Files: quests.gd `_trophies`, `_trophy_tile`, `_claim_trophy`; trophy_wall.gd `_back`, `phone_back`.
- Luna: the medal icon for the Milestones tab is already asked for; nothing new.
- Rules: no.

### 4. The bottom bar: four icons without a name  (S)
- Seen: every page picture (e.g. `home_early.png`). Only the open tab shows its word. The Store icon is still a
  treasure chest (the game has no chests, it has pods); the Quests icon reads as a telescope or a cannon; Modes is
  a planet. A new player has to tap each to learn it.
- Why: "easy to navigate"; DESIGN-BAR 1 (two-second test).
- Smallest fix: a small dim label (Inter, about 10 px, UIKit.SOFT) under all five, the open one bright as now.
  The bar is 80 px tall today; the icons can lose 4-6 px to make room.
- Files: nav_dock.gd (label visibility), nav_icon.gd (FIT4 sizes).
- Luna: the Store icon as a vault pod (asked for before in REVIEW-menus-polish.md 7.1, still open): 5 pieces on
  the nav4 canvas, same angle as the others.
- Rules: no. Taste: Rudy's call (the matte bar was approved without labels).

### 5. Daily quests: eight equal cards and eight "Go" buttons  (S-M)
- Seen: `quests0_rich.png`, `quests0_early.png`, `quests0_week_rich.png`. Every card has the same weight and its
  own dark "Go" button; nothing says "start here". The same day deals near-twins side by side with the same
  picture: "Destroy 120 enemies" next to "Destroy 40 enemies", "Clear 5 stages" next to "Clear 2 stages".
  The Bonus card sits alone on the last row.
- Why: DESIGN-BAR 2 (5-7 things), 1.
- Smallest fix: drop the Go button from the tiles (the whole card is the tap, a small chevron instead), which
  lets the reward chips and the bar breathe; move the Bonus into the "Today 0/8" summary card at the top (its
  ring already counts the tasks; the keycard prize sits at its right end); a READY card keeps its gold edge and is
  sorted first.
- Files: quests.gd `_task_card`, `_task_button`, `_daily_sum`, `_daily`.
- Separate, needs Rudy's yes (it changes which tasks are dealt, not their pay): never deal two tasks of the same
  kind on one day (`_daily_task` / the daily draw in progress.gd).
- Luna: no.

### 6. Crystals tab: seven "Coming soon" buttons and six tiles all called "Crystals"  (S)
- Seen: `store3_rich.png`. Home's crystal counter lands here. Seven grey "Coming soon" buttons; six tiles share
  one title; the 4,500 and the 10,000 packs use the same picture.
- Why: it is the money page; it should look the most finished, not the least. DESIGN-BAR 2.
- Smallest fix: one calm band at the top ("Opens with the Google Play release") and NO button on the tiles until
  then; give the six packs names in the family of the coin packs (Coin Pouch ... Coin Hoard are already nice);
  a distinct picture for the top pack.
- Files: store.gd `_fill_crystals`, `crystal_pile`.
- Luna: one painting, the biggest crystal pack (a vault or crate overflowing with the purple crystals, same angle
  and black background as `crystal_pile`'s five).
- Rules: no (names only; prices untouched).

### 7. Looks: the premium wardrobe is two small tiles on an empty page  (M)
- Seen: `store2_rich.png`. Two tiles 145 px wide with the hero about 90 px tall, then 550 px of empty sky. A line
  of text ("Looks never change numbers.") and a counter chip "0" with an unexplained icon. For an early player
  (`store0_early.png`) the Looks tab is already there at stage 5 with 60 crystals in his pocket.
- Why: Heroes shows the same figures 350 px tall on a platform. Customisation is "a big pillar" (Rudy); this is
  its shop window. DESIGN-BAR 1.
- Smallest fix: two-wide tall cards (about 216 x 300) using the look's showcase POSE (already cut for every look,
  heroes/<id>/skins/...), the theme line's name as the title ("Neon Runner"), the hero's name small; a tap opens
  the Heroes page on that look (try it on) instead of buying blind. The shard counter gets its word once
  ("Look Shards") in a sheet on tap.
- Files: store.gd `_fill_looks`, `_looks_head`; skins.gd `store_items` (already gives hero + key).
- Luna: no (the poses exist). Rules: no.

### 8. Field Guide > Elements: a line is cut by the hero chips  (S, a bug)
- Seen: `pop_guide1_rich.png`. On the rows with four heroes (Electric, Ice) "Electric Essence · you have 0" is cut
  to "you l" / "you have" by the hero faces. Six rows x (name, "Strong vs", essence line, up to four faces) is
  also a lot for one sheet.
- Smallest fix: the essence line becomes icon + number only (UIKit.num_chip), which always fits; "you have" goes.
- Files: elements_chart.gd line 348 (the `"%s  ·  you have %d"` label), field_guide.gd.
- Luna: no. Rules: no.

### 9. Collection: rewards without a picture, and a wall of "???"  (S)
- Seen: `quests4_rich.png`, `coll_heroes_rich.png`. The four milestones on the bar say "+10", "+15", "+25", "+50"
  with no icon: of what? (They are crystals: Codex.CRYSTALS.) Twenty-four tiles all say "???" under a silhouette
  that already has a "?" on it.
- Smallest fix: the crystal icon in front of each amount (UIKit.iconed, as the page's own claim chip at line 2195
  already does); drop the "???" label under unknown tiles (the dark shape + "?" says it), which also gives the
  silhouettes more room; a not-yet-met entry of the CURRENT planet gets the one condition ("Hive World").
- Files: quests.gd around 2158 (the step labels) and the book tile builder.
- Luna: no. Rules: no.

### 10. Pods tab: the pods start below the fold once Recruit is open  (S)
- Seen: `store0_rich.png`. Top to bottom: Recruit banner (210 px), Daily gifts strip (140 px), then "Supply pods";
  only one and a half pods fit, the Legendary one is cut by the bar. The daily gift is now offered in four places
  (the welcome-back box, Home's Gifts shortcut, this strip, the 30-day drawer).
- Smallest fix: keep the big Recruit banner (Rudy asked for it), but fold the gifts strip to one slim line
  ("Daily gifts · Day 4 of 30 >") once today's is taken; it only stands tall while there is something to claim.
- Files: store.gd `_gift_strip`, `_fill_pods`.
- Luna: no. Rules: no.

### 11. Fuel sheet: the gold button sells Fuel you do not need  (S)
- Seen: `pop_fuel_rich.png`. At 72 / 60 "Full" the one gold button on the sheet is "+30 FUEL · 50 CRYSTALS".
- Why: gold = "the thing to do now" (UIKit rule). Here it is a waste of crystals.
- Smallest fix: when Fuel is at or over the cap the buy button is the dark second-rank one and Close becomes the
  main action (or the button is hidden; that would be a rule change, so only the colour is proposed).
- Files: hub.gd `_fuel_sheet` / energy.gd. Rules: no (colour only).

### 12. Patrol page: flat black boxes  (S)
- Seen: `patrol_rich.png` (three empty cells), `patrol_early.png` (ten black squares and a grey COLLECT). The page
  is otherwise good: Luna's drone over the planet, rates as chips, one gold button.
- Why: DESIGN-BAR 7 (no plain surfaces): the empty cells are the only flat black on the page.
- Smallest fix: empty cells drawn with the kit's quiet surface (UIKit.surface, low alpha) or not drawn at all
  (the loot grid grows as things arrive); with nothing stored, one line under the timer ("First loot in 12 min")
  instead of a dead grid.
- Files: patrol_page.gd `_build` / `_fill`.
- Luna: no. Rules: no.

### 13. What's New and the Home menu: plain  (S)
- Seen: `pop_whatsnew_early.png` (five of eight lines carry the same purple planet ball as their picture),
  `pop_menu_early.png` (three bare words in a box, no pictures).
- Smallest fix: What's New picks its line picture by topic from icons that exist (fight, menu, hero, store, base);
  the Home menu rows get a small icon each (ic_news, ic_book, ic_gear) and a thin divider.
- Files: whats_new.gd (the per-line icon), hub.gd `_menu_popup`.
- Luna: no. Rules: no.

### 14. Daily Spin: a code-drawn wheel among painted things  (M, needs art)
- Seen: `pop_spin_rich.png`. Flat coloured wedges with a dotted rim; everything else a player opens daily (pods,
  keycards, the beacon) is Luna's dark detailed metal. In the early state (`pop_spin_early.png`) the FREE SPIN
  button is grey with no reason given (the spin opens later; the tile is hidden in the Store then, so this is
  only reachable by a link).
- Smallest fix: Luna paints the wheel's rim, hub and pointer (three pieces on black, front view, dark metal with
  small light hints like the pods); code keeps drawing the wedges inside, dimmer. A locked spin says its one
  condition with UIKit.locked_chip.
- Files: spin_sheet.gd. Rules: no.

## Already fine (no work proposed)

- Title screen (`title_early.png`): Luna's key art, logo, one loading bar. The best first impression in the game.
- Store > Pods for an early player (`store0_early.png`): three pods with pictures, one gold FREE, prices red when
  short. Reads in two seconds.
- Recruit page (`beacon_rich.png`): the standard.
- Quests > Career > Goals / Endless / Heroes (`quests1_rich.png`, `quests3_rich.png`, `quests_heroes_rich.png`):
  slim rows, gold edge when ready, Claim all.
- Week track (`quests0_week_rich.png`): the five pods on a rail are clear and tempting.
- Settings, three tabs (`settings0_early.png` ...): clean, short, consistent. Licences / Privacy sheets fine.
- Field Guide > Planets (`pop_guide0_early.png`): locked planets as dark shapes, the current one lit.
- Event tab (`store_event_rich.png`), Daily gifts drawer (`pop_gifts_early.png`), pod sheet, 30-day pick,
  profile sheet, welcome-back boxes (being reworked anyway).

## Navigation as a whole

Taps to the daily things, from Home (counted in the code and the captures):

| Daily thing | Taps | Note |
|---|---|---|
| Fight | 1 | |
| Daily gift | 2 | Gifts shortcut > Claim (or the welcome-back box) |
| Free pod | 2 | Supply Pod card > open |
| Patrol | 2 | card > Collect |
| Daily quests claim | 2 | Quests tab > Claim / Claim all |
| Daily Pack, Weekly Pack | 3 | Store > Supplies > tile |
| Daily Spin (4 a day) | 3 + 1 a spin | Store > Supplies > tile > spin |
| Season claim | 4 + a scroll | Store > Supplies > scroll > Open > Claim (finding 1) |
| Trophy Wall | 3 | face > Trophies; no door from Milestones (finding 3) |
| Settings | 2 | menu > Settings |

Back behaviour: consistent where checked. Store, Heroes, Modes, Quests live inside Home with the bar (no Back
button, the phone's Back goes Home). Season, Patrol, Trophy Wall, Settings, Recruit are full pages with the same
"Back" at top left; Season returns to the Store section it was opened from, the others to Home. The one odd one
is the Trophy Wall (it returns Home, not to the Profile sheet it came from). No dead ends were found.
Not checked by hand: the phone's Back key on each sheet (read in code only: AppGuard.go_back closes the top
sheet first).

## Bigger ideas (not for this pass; each needs Rudy)

1. ONE "DAILY" DOOR. A single sheet from Home ("Today") listing the day's free things with their state: gift,
   free pod, Daily Pack, spin, Patrol, quests to claim, Season tier ready. Each row one tap. It would replace
   hunting through three tabs and make the red dots mean one thing. (Navigation only, no new rewards.)
2. THE TROPHY WALL AS THE HOME OF MILESTONES. Retire the medal grid; Quests > Milestones becomes the Wall
   itself (Luna's statues), so there is one place and it is the good-looking one.
3. A SEASON ROAD. The Season as a painted road or tower of 30 steps with the hero's marker on it (the same
   language as the Campaign route being redesigned), instead of any table. Needs one Luna painting a season.
4. TRY BEFORE YOU BUY for Looks: tapping a look in the Store opens the hero in that look in a real ten-second
   fight preview (the Try window `_preview` already exists in battle.gd).
5. A STORE FRONT PAGE with one hero offer of the day painted large (today's best deal, or the free thing), the
   way Home has one focal FIGHT button; the tabs stay underneath.
