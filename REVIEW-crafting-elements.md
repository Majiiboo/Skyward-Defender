# Merging, crafting and elements, made plain (2026-12-02)

Rudy's words: "The merging and the elements: I look at them now, all I click is 'all in' because I don't
understand anything ... There was no introduction to elements ... merging and crafting need a complete
overhaul. They need an introduction into what they do and how they work, where you get them from."

Nothing the economy depends on was removed. No item, recipe, price or drop changed. What changed is how
the pages explain themselves, what the gold button does, and one rule of "All in" (it now keeps a reserve).

## Before and after, in plain words

| | Before | After |
|---|---|---|
| Name | Tab "Workshop", page "FORGE", pop-up "Workshop" | "Forge" everywhere (tab, page, unlock pop-up, the daily quest line) |
| First visit | One pop-up at stage 8, nothing on the page | The commander walks you through it: 4 steps on Merge, 3 on Craft, the first time each tab opens. Her pointing hand (Luna's, from the stage-1 lesson) sits on the real control each step talks about |
| Goal | None on the page | One line under the tabs: "3 of the same part make 1 better part" / "Turn spare parts into what upgrades need", and a "?" that plays the guide again |
| What you need | Nothing; you had to remember | A strip: "Rook's weapon Lv.12: 300/45 Alloy, 40/7 Cells, 0/3 Cores" (red when short). On Craft also "Rook's next star: 0/5 essence". Tap any of them: where it drops |
| "All in" | Put EVERY Alloy and Cell in the forge; one press of MERGE turned them all into Cells and Cores (3 to 1, no undo), including the Alloy the next weapon levels needed | Renamed "All spare". It only takes what is beyond the parts of your hero's next 5 weapon levels, and the line under the machine says so: "Keeps 225 Alloy and 35 Cells for Sparks' next weapon levels." |
| Gold button (Merge) | "PUT PARTS IN" (did nothing by itself), then "MERGE" | Says what it will do and does it in one tap: "MERGE 6 INTO 2" when your next weapon level is short of Cores and you have Cells it does not need ("Makes the 2 Cores Rook's weapon Lv.11 is short of."); otherwise "MERGE 222 INTO 74" for every spare set; "NOTHING SPARE" when merging would eat what levels need (you can still tap parts in by hand) |
| Craft | Opened on nothing: "PICK A RECIPE"; the essence recipe started on Energy | Opens on the recipe that makes what your hero is short of (a gold NEED tag on its tile), the essence one already on HIS element; the gold button is "CRAFT x1 · 1000" |
| Recipe lines | "Weapon line, step 2. From Lv.20." | "For weapon levels from Lv.20. Three Scrap Barrels make one." (all nine say what they are FOR) |
| Where from | Only by tapping some chips elsewhere | Every tile has a small "i" (where it comes from: the existing Sources sheet with its Go buttons); every chip of the need strip too |
| Elements | A small icon on Home opened a chart about THIS planet only; nothing pointed to it | A new "Elements" unlock moment after stage 6 (the stage after the first boss, whose win paid the first essence). Show me opens the hero page, where the commander points at his element, which is now a button with its name ("Electric"). It opens the Elements sheet on a new tab, "All elements" |
| Elements sheet | One tab: this planet | Two tabs. "All elements": the six, one row each: its two heroes, "Strong on Magma World" (+20%), "Weak on Hive World" (-10%), its essence by name ("Frost Core (essence) · you have 0", tap: where it drops), "Bosses on Magma World · Ice Trial · Forge". The hero on duty's row is ringed and tagged YOUR HERO. The first time, the commander walks through it in 3 steps. Reachable from Home's icon, the hero page and the Forge (Craft tab, "Elements") |

The numbers on the sheet are read from heroes.gd (WEAK_MULT 1.2, RESIST_MULT 0.9), never typed.

Names: the essence renames (Energy -> Laser, "<Element> Essence") are still Rudy's open decision, so the
names stay, and the sheet explains them: every essence is shown as "<its name> (essence)" next to its element.

## The first-time guide text (what the commander says)

Forge, Merge tab (the first time the Forge opens):
1. **The Forge** (hand on the machine): "Three of the same part make one better part: Alloy Scrap to Plasma Cell, Cell to Void Core."
2. **What you need** (hand on the need strip): "What your hero's next weapon level asks for: have / need, red when short. Tap one to see where it drops."
3. **Your parts** (hand on the tiles): "Bugs drop Alloy, tough bugs Cells, bosses Cores. Tap a part to put it in. The i says where it comes from."
4. **Merge** (hand on the gold button): "The gold button makes what your next level is short of, or merges spare parts. It keeps what levels need."

Forge, Craft tab (the first time Craft opens):
1. **Craft** (hand on the recipes): "Recipes turn spare parts into what high levels and stars ask for. NEED = your hero is short of it."
2. **What it takes** (hand on the machine): "The forge shows have / need for the recipe you picked. Red is short. + and - pick how many."
3. **Make it** (hand on the gold button): "The gold button makes it. Essence: pick an element. Your hero's stars need HIS element."

Hero page (once Elements is unlocked):
1. **His element** (hand on the element button): "Tap his element: where he hits harder, the essence his stars need, and where it drops."

Elements sheet (the first time it opens; it lands on "All elements"):
1. **Six elements** (the list): "Every hero has one. Each planet's bugs take 20% more from one element and 10% less from another."
2. **Essence** (the essence line of your hero's row): "Each element has its essence. Your hero's stars need his own. Boss stages, Trials and the Forge give it."
3. **Any hero wins** (your hero's row): "The right element is a small boost, not a must. A levelled favourite wins anywhere."

Unlock moments: **Elements** (new, after stage 6): "Every hero has an element. Each planet takes 20% more from one element.
Bosses pay essence of it: your hero's stars need his own." **Forge** (was Workshop, after stage 8): "Heroes > Forge: three of the
same part make one better part, and recipes make what high levels need. A short guide shows you how."

How the guide behaves: it is the hint card grown into steps (hints.gd `Hints.tour`, Commander.card). It never dims the
screen and blocks nothing; a tap on the card is the next step; it shows once (the hint list in the save, the Settings
"Hints" switch and "Show hints again" both apply); a sheet opened over the page (an "i") hides it until the sheet closes.

## The merge_chamber.png "parse error"

Real, but not a broken file. It happened only in captures: the capture tool quits after N frames while Home is still
warming the Heroes page in the background (a threaded load of gear.tscn). The engine tears its resources down under
that load, and the first preload it meets fails "to parse". Making that preload a plain load just moved the error to
the next preload (the fonts), which proved it. Fix: Home skips the warm-up while a capture (a movie) is being written
(hub.gd `_warm_pages`). Captures of Home are clean now. On a phone the same could only happen if the game is closed in
its first second, and then it would only print a line to the log.

## Checked

- Smoke: SMOKE OK. New checks (`_check_forge_guide`): every guide has 1-4 short steps with a picture; a guide shows once
  and not with hints off; the reserve equals the next 5 weapon levels' parts; the empty forge's gold button makes the
  Cores the next level lacks and says so ("MERGE 9 INTO 3"); with nothing short it merges every spare set and says so;
  "All spare" leaves the reserve; the Merge guide starts on the machine; Craft opens on the essence of his element with
  NEED shown; the need strip is filled; the Elements sheet has six rows, the hero on duty and the guide's targets; every
  element is strong on one planet and resisted on one. The stage-6 unlock check now expects the Elements moment.
- Pictures (captures_review/craft_*.png), all looked at: before (merge, craft, elements, hero page, the Workshop unlock),
  after (merge with plenty, merge short of Cores, craft, the "i" sheet with the guide hidden, elements both tabs early and
  late in the game, the hero page, both unlock moments, a fresh stage-9 save on both tabs), and every guide step
  (craft_guide_merge_0..3, craft_guide_craft_0..2, craft_guide_elements_0..2, craft_guide_hero_element).
  Fixed from the pictures: the planet line of each element row was squeezed to nothing (clipped labels), long "drops"
  lines cut off, a hero's name clipped, the element button showed no icon, the "Your parts" step ringed the whole empty
  shelf instead of the tiles.
- modes_check (every way into a fight, played to its end): MODES OK, 78 of 78 cases passed. (The usual leak
  lines at exit, as before.)

## Not checked

- Nothing was seen on a phone: touch sizes of the small "i" (the button itself is 22 px; a 36 px clear pad around it
  takes the tap), the guide card's position under a notch, the hand's bob.
- Nobody has PLAYED through it: the stage-6 Elements moment followed by Show me, then the hero-page guide, then the
  sheet's own guide, in one real session (each piece was captured on its own).
- The reserve (5 next weapon levels) is a judgement call. It does not count the Research Lab, base buildings or the
  drone, which also take Alloy and Cells. Alloy still piles up by the thousand late on (REVIEW-materials.md), so the
  reserve should rarely bite; if it bites too early, RESERVE_LEVELS in forge.gd is the dial.
- The "make what the next level is short of" plan only looks at the hero on duty's WEAPON, not his star or the drone.
- The Forge's own "Go" from the Sources sheet of a part ("Forge: merge 3 Alloy Scrap") reopens the Forge you are on
  (as before).
- The old Workshop code inside gear.gd (MergeFX and the _ws_* boxes) is still there for tests; not removed.
- Sound of the guide (a tap sound per step) not listened to.

## Taste questions for Rudy

1. Do the essence renames now? "Frost Core (essence)" explains it, but "Ice Essence" would need no explaining.
2. Is "keep the next 5 weapon levels" the right amount to keep back from merging?
3. Should the Elements moment come at stage 6 (after the first boss) or straight after stage 5 with the Base?
