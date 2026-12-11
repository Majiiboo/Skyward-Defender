# Review "w1_store": Store, Quests and the small menus (10 Dec 2026)

Built from AUDIT-au_store.md, findings 2, 3, 6, 7, 8, 9, 10, 11, 12 and 13. Branch `worktree-wf_3d9e0535-423-3`,
not merged, not pushed, no APK.

**Nothing that costs or pays was changed**: no price, reward, unlock stage, odds or fight rule. This is layout and
display only, and the quick check now holds the prices in place (coin packs, crystal packs, Fuel top-up, the
milestone rewards, the Collection rewards).

How it was checked: SMOKE OK (0 failures) with new checks named `w1_store:`; every changed page captured at
480 x 960 before and after, with the early save (stage 5) and the rich save (stage 27), and each picture looked at.
Pictures are in `captures_review/w1_store/` (`b_` = before, `a_` = after). To take them again:
`bash tools/dev/w1_store_all.sh a_` (about 25 minutes).

**NOT checked**: nothing was seen moving (stills only), nothing on a phone, no sound. The long check
(modes_check, 78 fights) was not run: no fight code was touched. The touch-size tool was not run; the new things you
tap were sized by hand at 50 or more (the slim gifts line, the Explorer row, the trophies).

---

## What changed, finding by finding

### 2. Supplies: no long scroll, no holes
Before: `b_supplies_rich.png`, `b_supplies_scroll_rich.png`, `b_supplies_scroll2_rich.png`, `b_supplies_early.png`
After: `a_supplies_rich.png`, `a_supplies_coins_rich.png`, `a_supplies_parts_rich.png`, `a_supplies_early.png`

- Seven sections down one page became **three sub-tabs**: "Free & deals", "Coins & Fuel", "Parts". Each fits one
  screen at 480 x 960; nothing needs scrolling.
- Free & deals: the free things share ONE row (Daily Pack, Daily Spin, Weekly Pack, Monthly Pack: as many as are
  open). Under it today's three deals with their clock, then the Season Pass banner with the season's clock.
- A thing that would stand alone is a wide card now: the Fuel top-up, and the Daily Pack for an early player (it
  was one tile beside two holes).
- Four special parts stand two by two (they were three and one).
- An early player sees one line for what opens next ("Weekly and Monthly Pack · Stage 17") instead of an empty page.
- Every "where do I get this" link still works: it opens the sub-tab that holds the section it asked for.
- Gone: the "This week" and "This month" headers with their clocks. The week's clock is not shown any more; a
  claimed pack still says "Back in ..." when tapped. (Question 4 below.)

### 3. Milestones IS the Trophy Wall
Before: `b_quests2_rich.png`, `b_quests2_early.png`, `b_quests2_trophy.png` (the medal grid), `b_trophy_rich.png`
After: `a_quests2_rich.png`, `a_quests2_early.png`, `a_quests2_trophy.png`, `a_quests2_sheet_rich.png`,
`a_quests2_claimed_rich.png`, `a_trophy_rich.png` (the wall as its own page: unchanged)

- The medal grid is retired. Quests > Milestones shows the wall itself: Luna's statues on their plinths, the
  spotlight, the six boss plaques, the five shelves.
- **Every reward and claim rule is exactly as it was**: the same ten milestones, the same Bronze / Silver / Gold
  numbers, 5 / 15 / 40 crystals, paid by the same code, saved under the same key. The quick check plays it: one
  tap pays exactly that trophy's tiers, a second tap pays nothing more, Claim all pays every one that waits.
- A trophy with crystals waiting wears a gold pill on its board; a tap takes them. Any other tap opens its sheet,
  which now also shows what each tier gives ("Bronze 5 · Silver 15 · Gold 40") and a "Go" button.
- The summary card on top stays (its count and Claim all). It reads "20 / 30 milestones" (was "medals").
- A shelf with something to claim wears a red dot on its chip; the tab opens on the first such shelf. Claim all
  also pays the shelves you are not looking at.
- Explorer ("Reach planets") has no statue: when the wall was built it "became the six boss plaques". It is one
  row under the plaques, with its three pips and its crystals. (Question 1, and an ask for Luna.)
- Home > face > Trophies still opens the wall as its own page, for show, nothing paid there. That button lives in
  hub.gd, which was locked for this build. (Question 2.)

### 6. Crystals tab
Before: `b_crystals_rich.png`. After: `a_crystals_rich.png`

- Seven grey "Coming soon" buttons became ONE calm band at the top. The tiles carry no button until crystals are
  really sold (a tap still says why).
- The six packs have six names: Crystal Shard, Handful, Stash, Pile, Hoard, Vault (60 to 10,000). Names only: the
  prices and amounts are untouched. (Question 3.)
- The Speed Pack is a wide card under the six, like the Starter Pack on top, so no tile stands alone.
- The biggest pack still shares a picture with the 4,500 pack until Luna paints one; the game picks hers up by
  itself when the file is there (ask 1).

### 7. Looks: a wardrobe
Before: `b_looks_rich.png`, `b_looks_early.png`. After: `a_looks_rich.png`, `a_looks_early.png`

- Each look is a tall card, two across (312 tall, 380 when there is one row only; they were 145 wide with the hero
  90 px tall). The look's showcase pose stands on a lit floor in the look's own colour; the look's name is the
  title, the hero's name small above it, one pill: the price, "Owned" or "Worn".
- An odd last look takes the whole width (pose left, words right), so no card stands beside a hole.
- A head line "Wardrobe · 0 / 3 yours" and one quiet line for what is still to come ("10 more looks · New heroes").
- A tap still opens the look's preview sheet, where you buy or wear it. Nothing is bought on the card itself.
- The stage (light and floor) is drawn by code; Luna's poses are only placed and scaled.

### 8. Field Guide > Elements: the cut line (bug)
Before: `b_pop_guide1_rich.png`. After: `a_pop_guide1_rich.png`

- "Electric Essence · you have 0" was cut by the hero faces. It is the essence's picture and the number now, which
  always fits. A tap on it still opens "where it drops", which names it.
- This is in elements_chart.gd, the file the audit named for this finding.

### 9. Collection
Before: `b_quests4_early.png`, `b_quests4_rich.png`. After: `a_quests4_early.png`, `a_quests4_rich.png`,
`a_quests4_heroes_rich.png`, `a_quests4_bosses_early.png`

- The four rewards on the bar carry the crystal picture ("+10" of what?).
- The "???" line under every unknown tile is gone. Something still to find is the quiet outline of its own shape
  (the same shade as an unearned trophy on the wall), using the whole tile, with one small "?" in the corner.
- The ones you can meet on the planet you are on say where, in one word ("Hive World").

### 10. Pods tab: the pods without scrolling
Before: `b_pods_rich.png`. After: `a_pods_rich.png` (a gift to take), `a_pods_slim_rich.png` (gift taken)

- The Recruit banner is 150 tall (was 210), still the biggest thing on the tab and picture-led: Luna's platform at
  its whole height on the right, the words on the card's own dark on the left.
- The Daily gifts card folds to one slim line ("Daily gifts · Day 13 of 30 >") once today's is taken; it stands
  tall again the moment there is something to claim (124 tall, was 142).
- Under the banner the "Supply pods" header is dropped (each card says "Pod").
- Result at 480 x 960: all three pods are on the first screen, in both states. (In the pictures the commander's
  one-time hint box lies over the third pod; that box was there before and goes with a tap.)

### 11. Fuel sheet
Before: `b_pop_fuel_rich.png`. After: `a_pop_fuel_rich.png`

- With the bar full, "+30 Fuel · 50 crystals" is the dark second-rank button, not gold. With a low bar, and on the
  "not enough Fuel" sheet, it stays gold. What it does and costs is unchanged. (Hiding it when full would be a rule
  change, so only the colour moved.)

### 12. Patrol page
Before: `b_patrol_early.png`. After: `a_patrol_early.png`, `a_patrol_loot.png`

- Nothing stored yet: one calm line, "First loot in 2 min", instead of ten flat black boxes. The time is worked out
  from the drone's real rates.
- With loot stored: the ten slots stand as before, the empty ones in the kit's quiet see-through alloy with a light
  top edge (they were the page's only flat black).

### 13. What's New
Before: `b_pop_whatsnew_early.png`. After: `a_pop_whatsnew_early.png`

- A line picks its picture by its topic (fight, Store, base, rewards, menus) from pictures already in the game.
  This build's eight lines now wear four different pictures; five of them wore the same purple planet.

---

## Not done, and why

- **Finding 13, second half (the Home menu sheet: icons and a divider)**: it lives in hub.gd, locked for this build.
- **Finding 3, the door from Home**: the Trophies button on the profile sheet (hub.gd, locked) still opens the wall
  as its own page. One small change there would make it open Quests > Milestones instead.
- **Finding 11, the note in hub.gd** above the Fuel sheet still says "its gold button" (a comment only; locked).
- **Finding 5** (daily quests): yours to decide, not touched.
- **Findings 1 and 14** (Season page, Daily Spin wheel): they need paintings; the asks are below.
- **Finding 4** (bottom bar): not in this task.
- The explorer's own sheet was not captured (the capture hook taps it like a player, which claims its crystals;
  `a_quests2_claimed_rich.png` shows the wall just after that claim).

## Older checks I had to change

Six older quick-check lines described the old Supplies page ("one page, seven headers in order", "This week and This
month each say how long is left", "3 across") and the banner filling the whole card. They now describe the new
layout. No check about money, rewards or rules was loosened.

## Questions for Rudy

1. **Explorer**: a row under the boss plaques (as built), or a statue of its own on a shelf (needs Luna, ask 2)?
2. **One door or two**: should Home > face > Trophies open Quests > Milestones, so there is one wall in one place?
3. **Crystal pack names**: Shard, Handful, Stash, Pile, Hoard, Vault. Keep, or your own?
4. **Supplies clocks**: only today's deals and the Season Pass still say "Ends in". Do you want the week's time
   back on the Weekly Pack tile?
5. **Collection shapes**: the outlines are easier to read than the old black shapes. Fine, or too much of a spoiler?
6. **Looks**: the cards open the preview sheet (buy or wear there). The audit also floated "try it on in a real
   ten-second fight"; that is a bigger idea, not built.

## Asks for Luna

1. **Biggest crystal pack** (finding 6): `crystals_6.png`, the 10,000 pack. A vault or crate overflowing with the
   purple crystals; same angle, light and plain black background as her five piles (`icons/crystals_1..5`), same
   canvas size as `crystals_5`. The game shows it as soon as the file is cut into `icons/`.
2. **Explorer trophy** (finding 3, only if Rudy wants a statue): `trophy_t_explorer`, a statue for "Reach planets"
   (a small planet with a flag or ring on a trophy stem), in the family of her other trophies, same canvas and
   angle as `trophy_t_hunter`, plain black background.
3. **Daily Spin wheel** (finding 14): three pieces on plain black, front view, dark detailed metal with small light
   hints like the pods: `spin_rim` (the outer ring, about 640 x 640, the middle left black for the wedges),
   `spin_hub` (the centre cap, about 200 x 200), `spin_pointer` (the pointer at the top, about 120 x 160).
4. **Season header** (finding 1, optional): one wide painting for the season "Void Watch", about 448 x 160 shown
   size (paint at three times that), plain black background at the edges so it can fade into the page.

## Review (second reviewer, 10 Dec, branch `review-w1_store`)

**Verdict: good to merge.** The full check is in REVIEW-rv_w1_store.md; in short:

- **Nothing that costs or pays moved.** No file that holds prices, rewards, odds or unlocks changed at all; in
  store.gd and energy.gd only sizes and names changed. The reshaped cards were played on a test save: the wide Daily
  Pack pays the pack once, the wide Fuel card and the dark Fuel button still cost 50 crystals for +30, a trophy,
  the Explorer row and Claim all each pay once under a real double tap.
- **The locked files are untouched** (battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd).
- **Fixed, a real bug**: a link to a Supplies section that is not open yet ("Parts" before the Forge, the Weekly
  Pack before stage 17) left the sub-tabs stuck on one sub-tab. It lets go now (store.gd), with three quick checks.
- **Fixed, a fit**: Quests > Milestones scrolled by 13 px at 480 x 960; the wall inside Quests is 16 px shorter and
  the tab fits one screen (trophy_wall.gd).
- SMOKE OK (0 failures, new checks `rv_w1_store:`); MODES OK: 78 of 78; fast taps with real touches: 0 of 66 lost,
  0 wrong; the touch-size tool finds none of the new controls under 50.
- Own pictures, before and after, early and rich save, 480 wide and at a phone's sharpness (864 x 1728), Reduce
  motion on: `captures_review/rv_w1_store/`. Every changed page is clearly better than it was; the one thin page is
  Supplies > Free for an early player (one card and one line), raised as a question.
- Still not checked by anyone: motion, a phone, sound.

## Files

store.gd (Supplies sub-tabs, Crystals, Looks, Pods), quests.gd (Milestones embeds the wall, Collection),
trophy_wall.gd (the embedded mode), energy.gd (the Fuel button's rank), patrol_page.gd, whats_new.gd,
elements_chart.gd (the one line of finding 8), tools/dev/smoke.gd (checks `w1_store:` at the end, six older checks
updated), tools/dev/w1_store_shot.sh and w1_store_all.sh (the pictures), two small test saves
(tools/dev/save_w1_pods.json, save_w1_patrol.json). deals.gd, codex.gd and trophies.gd needed no change.
