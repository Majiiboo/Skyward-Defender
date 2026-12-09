# REVIEW: the small sweep of 9 Dec (key "sweep1")

Small fixes the team settled (Claude, ChatGPT, Luna). Nothing here changes a price, a cost, a reward, an unlock,
a number of the fight, or what a button does. No art was redrawn: Luna's pictures are only tinted and placed.
Not pushed.

## What changed

### A. Trophy Wall
- **A1. The "Wall 49%" text and its small bar are gone** from the top of the page. Nothing replaces them: the top is
  Back and TROPHIES.
- **A2. The Secrets shelf no longer says "1 secret left" / "Every secret found".** The same line is gone from the
  sheet of a secret you have not found. An unfound secret is still a blank "?" on a dark plinth, and its sheet still
  says "Found by playing, not by looking."
- **A3. The thin progress bar under each shelf trophy is gone.** The name and the three tier diamonds stay. The
  progress to the next tier is still inside the sheet you get when you tap a trophy (unchanged).
- **A4. An empty boss plaque holder is much darker.** It is Luna's plaque drawn at about 36% brightness, with its
  cyan frame held back a little more than the rest, so it no longer glows next to the spotlight. A lit plaque (boss
  beaten) is exactly as before.
- **A5. Checked, nothing to fix.** Every trophy stands ON its plinth: its foot is placed 17% of the plinth's height
  below the plinth's top edge, so it always overlaps the top face (never floating, never behind). All plinths in a row
  are drawn from the same bottom line, whatever their metal, so they sit on one shelf line. A trophy is never tinted
  by its tier: an earned one is Luna's picture untouched; one not earned yet is the dark outline (as before).
- **A6. The older "Trophies" button is dead code, left alone.** hub.gd has an old top bar (`_build_home`) whose
  profile sheet has a Trophies button that goes to the Quests tab. That old Home is only built when the switch
  `UIKit.CLEAN` is false, and it is fixed to true, so nobody can reach it. The Home you play has one Trophies button
  (profile picture, then Trophies), and it opens the wall.

### B. Evolution collection (Heroes, a hero's Cards, the Evolve tab)
- **B1. One count fewer.** On the Evolve tab the line at the bottom now says only "21 of 37 cards open". It used to
  add "4 of 10 evolutions", a third evolution count on one screen. The top right ("3 of 27 discovered") and the
  hero's line ("With Rook: 3 of 10 taken") stay. On every other tab the bottom line is as it was.
- **B2. Quiet borders.** The recipe rows had a purple border each. They now wear the same quiet grey-blue border as
  every other card; the evolution's own emblem carries the colour.
- **B3. "Lv.3" on the main card.** In every recipe (the rows, an evolution's sheet, a card's "Evolves" row, the
  Signature row) the main card wears a small dark "Lv.3" tag at its top right corner. The number is read from the
  game's own rule (main card at level 3, or the card's top level if it has fewer; the partner is needed once, so it
  has no tag). The ingredient pictures of an undiscovered evolution are still shown in full.
- **B4. One quiet line for an empty collection.** While nothing at all is discovered (every old save starts there),
  a line under the header says: "Evolutions you take in a fight from now on appear here." It goes away with the
  first evolution taken. No pop-up.

### C. Bottom bar
- The lighter "seat" behind the open tab shows 18% less of its colour (it was the full selected fill).
- Checked: opening another tab moves no icon sideways and the bar keeps its height (a new automatic check, and the
  pictures of all five tabs line up).

### D. Home
- **D1. One wording.** The Patrol page said "Store full", Home's Patrol card said "Storage full". Both say
  "Storage full" now.
- **D2. A card alone takes the whole row.** On stages 2 to 6 the Supply Pod card stood in the right half of its row
  with an empty left half. It now fills the row, with its picture and words centred together, until Patrol opens
  (stage 7); then the two cards share the row in halves exactly as before. WHEN each card appears did not change.

## Pictures (480 wide, at 960 and 800 tall)

Before: `captures_review/sweep1/before/`   After: `captures_review/sweep1/after/`   (same file names in both)

| File | Shows |
|---|---|
| wall_battle_960 / _800 | the wall of a veteran: header, plaques (three lit, three empty), shelf without bars |
| wall_fresh_960 / _800 | a new player's wall: six empty holders, now dark |
| wall_secrets_960 / _800 | the Secrets shelf without the "left" line |
| wall_secret_sheet_960 / _800 | an unfound secret's sheet without the "left" line |
| wall_trophy_sheet_960 / _800 | a tapped trophy's sheet: the progress is still there |
| evo_tab_960 / _800 | the Evolve tab with three discovered: borders, Lv.3 tags, shorter bottom line |
| evo_tab0_960 / _800 | the Evolve tab with nothing discovered: the new quiet line |
| evo_sheet_960, evo_sheet_hid_960 (+ _800) | a discovered and an undiscovered evolution's sheet (Lv.3 tag) |
| cards_tab_960 / _800 | another tab of the book: its bottom line is unchanged |
| nav_home, nav_NavStore, nav_NavGear, nav_NavModes, nav_NavQuests (_960 / _800) | the bar with each tab open |
| patrol_full_960 / _800 | the Patrol page with a full store: "Storage full" |
| home_s2 ... home_s7 (_960 / _800) | Home on stages 2 to 7: the Supply Pod alone (2 to 6), then two cards (7) |

To take them again: `OUT=captures_review/sweep1/after bash tools/dev/sweep1_shots.sh`.

## Checks
- SMOKE OK, with a new "sweep1" block (the wall has no percent, no bar, no "left" line; the empty holder's tint; the
  quiet line shows only on an empty collection; the bottom line per tab; the row border; the Lv tag equals the game's
  rule; the seat's strength; tabs do not move; one card takes the row, two share it; one wording).
- One older check was changed on purpose: it expected "3 secrets left" on the Secrets shelf; it now expects no such
  line. Another expected "Store full" on the Patrol page; it now expects "Storage full".
- The long check (every way into a fight): MODES OK: 78 of 78.
- I looked at every after picture at 960 and 800.

## What was NOT checked
- A phone. The darker empty holders and the quieter seat were judged on PC pictures only; on a phone in daylight
  the empty holders may read as almost black.
- The Lv.3 tag on every hero's recipes: I looked at Rook's. A card whose top level is below 3 would show its own top
  level; a card with one level shows no tag.
- D2 with Patrol open but the Supply Pod not: that cannot happen in play (the pod opens at stage 2, Patrol at 7).
- Sound, a full playthrough by hand.

## Seen, not touched (for Rudy)
- On the Evolve tab a discovered row still has a soft purple light on its surface (not a border). The brief asked
  for the border only; say if the light should go too.
- A recipe locked by hero level is still dimmed (ingredients included); only "undiscovered" keeps full ingredients.
- The Patrol page at 800 tall: the second row of loot tiles is partly under the COLLECT button. It was so before
  this sweep (see the before picture).
- The Trophy Wall still works out the "wall share" inside (trophies.gd `percent`); it is simply not shown any more.

## Review (independent second pass, 9 Dec, branch review-sweep1)

A second builder read every changed line and took his own pictures. Verdict: **the work does what was asked and
nothing else; no fix was needed.**

- **The owner's rule holds.** No price, cost, reward, unlock, fight number or button behaviour is touched. The changed
  files are trophy_wall.gd, hero_cards.gd, nav_dock.gd, nav_matte.gdshader, patrol_page.gd, hub.gd (Home's operations
  row only) and the smoke test. No Heroes page file, battle.gd or backdrop.gd. Nothing reads or writes the save
  differently, so old saves are unaffected.
- **Nothing was removed beyond the brief.** Gone: the wall percent and its bar, the secrets count (shelf and sheet),
  the bar under a shelf trophy, the evolutions half of the book's bottom line on the Evolve tab. The progress bar
  inside a tapped trophy's sheet is still there (picture wall_trophy_sheet).
- **A6 confirmed:** the old "Trophies" button that goes to Quests is inside the old Home, which is never built
  (the switch UIKit.CLEAN is fixed to true). Left alone.
- **B3 confirmed against the rule in cards.gd:** an evolution is offered when its main card (the first of the two)
  is at level 3 (or the card's top level if lower) and the partner was taken once. The tag shows exactly that number,
  on the main card only.
- **My own pictures:** all 22 screens at 480 x 800, 960 and 1100 (66 pictures) in `captures_review/rv_sweep1/after/`.
  Looked at: no cut text, nothing new under the bottom bar, no overlap. The "Lv.3" tag sits on the corner of the main
  card and does not cover its art. "Storage full" fits beside the Patrol bar at 480 wide. The lone Supply Pod card is
  centred at all three heights and stage 7 shows two equal halves. The bar is the same size with each tab open.
  (I opened about twenty of the 66 at full size, at least one of every screen; not every height of every screen.)
- **Touch sizes:** nothing tappable was added or made smaller; the "Lv.3" tag cannot be tapped (taps go through to the row).
- **Checks after the merge with main:** SMOKE OK (0 failures); MODES OK: 78 of 78.

Still for Rudy to look at (unchanged from the builder's list): the soft purple light left on a discovered recipe row;
the Patrol page at 800 tall, where the second row of loot is partly under COLLECT (it was so before this sweep);
DESIGN-DECISIONS.md 0.1 ("fixed halves") wants one line saying a lone card now takes the row, once approved; the
empty plaque holders want a look on a real phone (they may read almost black in daylight).
