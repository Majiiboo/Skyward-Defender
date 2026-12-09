# REVIEW: one progression card on Base, Drone, Research and Forge ("pgcard"), 9 Dec 2026

Built overnight on its own branch. Not pushed. **No price, cost, unlock, reward, difficulty or rule changed, and no
button does something different.** This is about how the four pages show what they already knew. Old saves work as
before (nothing new is saved).

The pictures are in `captures_review/pgcard/` (not in git): `before_<state>_<height>.png` and
`after_<state>_<height>.png` at 480 x 800, 960 and 1100, plus `after_<state>_sheet.png` (the three heights side by
side). 22 states, 66 pictures after.

## What you will see

### 1. The same card on Base, Drone and the Research bench

The Heroes card already said two things on two lines (what this level gives, and the next milestone) and showed
the part a level asks for as a small chip you can tap. Base and Drone did not. Now all three read the same way, top
to bottom:

1. What it is and its level.
2. How strong it is (three number tiles, or one big line for a thing with one number).
3. **What this level gives**, in green.
4. **What it asks for**, as chips: the material's picture and **owned / needed** ("46/40" green, "6/70" red). **A
   tap on a chip opens "Where to find it".**
5. **The next milestone**, in gold.
6. One gold button.

The pieces live in one place (`tab_kit.gd`, the last section), so the next page that needs this card gets it for free.

### 2. Base (`after_base_a`, `_lv9`, `_lv10`, `_empty`, `_picker`, `_details`, `_levelup`)

- **Parts are chips now.** Before, a level's Alloy and Cells sat inside the gold button as bare numbers ("40", "2")
  with no sign of how many you had. Now the row over the button says "Needs 46/40  3/2". The coins stay in the button.
  The same chips are in Details.
- **The milestone is named in gold**: "Milestone Lv.10: Aegis Dome · 4 levels to go" (it said "Next: Lv.10 Aegis
  Dome"). Its box is a calm sunk panel now. It used to have a coloured frame that pulsed all the time; the small
  diamond on the level bar already pulses for "next", so the frame was a second moving thing saying the same.
- **Choosing a building shows three states.** On a pod = the gold pod number (as before). Available = plain. **Not
  built yet = dark with a padlock and "Build first"** (new). A tap on one of those opens its Details, where BUILD is.
  It cannot be placed. Buildings whose stage has not come stay hidden, as you asked on 2 Dec.
- The effect of a swap was already shown before PLACE (Shield 53% → 0, Damage 0 → +9%, the sets, the pulse). I left
  it as it is.
- "Remove from pod" is 50 tall now (it was 44, under a finger's height).

### 3. Drone (`after_drone_a`, `_part`, `_weapon`, `_level`, `_ladder`)

- The old single "Next:" line is now two: **"Lv.8 gives ATK 7.8 → 9.4"** (green) and **"Milestone Lv.10: Damage +25% ·
  3 to go"** (gold). At the cap: "Lv.8 is its cap at ★★★★" and "Next: ascend to ★★★★★ · cap Lv.10".
- The Rotors, Gyros and Essence a level or a star asks for are chips with owned / needed, tappable. At the cap they
  used to sit under the ASCEND button. They are above it now, so the button is the last thing on the card.
- **A short phone (480 x 800) was broken before this work**: ASCEND and its parts were under the bottom bar, and the
  drawer's gold button was cut off (`before_drone_a_800`, `before_drone_part_800`). Now the drone's stage gives up some
  height on a short phone and everything fits (`after_drone_a_800`). Taller phones look as before.
- **The drawer's gold button says EQUIP** (it said USE). Tapping a part still only shows it on the drone with the
  green and red numbers. Nothing is equipped until EQUIP. That was already true; the word now matches Heroes.
- The drawer's head says what the socket is for, in one short line: "Its body: element, reach and build." / "What it
  fires, or the job it does." / "A helper that flies beside it."

### 4. Research Lab (`after_research_a`, `_open`, `_locked`, `_done`, `_key`, `_over`)

- **Nodes.** What you can start now has a strong outline in its branch colour and breathes softly. A node that is
  open but not payable yet has the same outline, fainter. A locked node's picture and name are brighter than before,
  so you can read the tree ahead. The selected node has a blue ring (it was white). **A done node lost its glow and
  its second ring but keeps its green body and its green badge with the tick** (see "For you to decide", 1).
- **The bench under the tree.** The benefit line is no longer cut off mid-word ("A bug that hits the shield takes a
  jo…"). It takes two lines. For a node with levels it says what the next level gives: "Lv.2 of 2 gives Crit rate
  +0.5%".
- A new row, always there and always the same height, says the one requirement: for an open node its price as chips
  (owned / needed, tappable) and "Takes 3m"; for a locked node the padlock and "Needs Steady Grip, Rifled Barrel"; for
  a done node "All 3 levels researched". Before, the price was hidden until you pulled the bench up.
- The tree's layout is unchanged.

### 5. Forge (`after_forge_a`, `_short`, `_lens`, `_recipe`)

- **When you cannot craft, it says exactly what is missing.** The dark button said "NOT ENOUGH PARTS". It now says
  "FOCUS LENS: 3 MORE" (the review reworded the first try, "NEED 3 FOCUS LENS"). Under the machine, next to the thing being made, a small chip says "3 more" with the
  material's picture. A tap on the chip, or on the dark button, opens "Where to find it" for that material.
- **A recipe's "i" sheet**: the thing made is bigger at the top, and under it every ingredient is a chip with owned /
  needed (it was "3 + 1 + 800 → 1" with no sign of what you have).

### 6. A small effect when something goes up

On a Base level, a Drone level and a Research collect: the number counts up from the old value and a small green
"+14%" rises off it and fades, once, in about a second. Nothing keeps moving afterwards. It does not play under
Battery saver. Under Reduce motion the "+14%" shows still and fades.

## What I did not do, and why

- **The base installation is not larger.** At its current size the two outer pods already reach the screen edges on
  a 480-wide phone (a check in the game guards this). Bigger needs a different pod layout, which is a design change.
- **The Forge's ingredients are not "below" the thing made on the machine.** They sit in the sockets left and right
  of the chamber, because that is how Luna's machine is painted. They do show owned / required there (0/3, 1/1). The
  recipe sheet is where I could put them below.
- **The Research bench keeps its drawer shape.** It uses the card's pieces (the green line, the chips, one button),
  not the card's frame.
- **Heroes was not touched** (another builder had gear.gd tonight). Its card has the same rows but still its own
  chip code. Moving it onto the shared chips is a small follow-up.
- PAGE-SPECS.md still describes the old Base and Drone cards. I left the shared docs alone tonight.

## Checks

- Quick check: **SMOKE OK**. Six older checks named the old words ("Next: Lv.5", "four rows") and were updated. One
  new block, "PGCARD", has 33 checks: the chips, the row order, each page's states, that a level-up still
  costs its price once, that inspecting a drone part does not change the save, that the Forge spends nothing while
  something is missing.
- Long check: **MODES OK: 78 of 78** (details at the end of this file).
- Touch sizes: the touch audit lists **0 controls under 50** on Heroes (all tabs), Research and Forge at 800, 960
  and 1100. The audit opens no drawers or sheets, so my picture tool (`tools/dev/pgcard_shots.gd`) measures the same
  rule on every state it photographs: **0 small on all 66**. It found and I fixed four on the way (the new chips on
  the Drone card and in Details, the Forge's "3 more" chip, "Remove from pod").
- I looked at the pictures of all 22 states at the three heights. Nothing is under the bottom bar and no text is cut
  in them, with one exception I left: on a 480 x 800 phone the Base picker, with six comparison rows showing, has room
  for only half a row of buildings and you scroll. It was like that before.

## Not checked

- A real phone, a real finger, sound.
- The effect in motion. I saw it in still pictures (`after_base_levelup`, `after_drone_level`), not moving.
- Reduce motion and Battery saver on these pages by eye. The code skips or stills the effect, and a check reads that.
- The "Where to find it" sheet opening over Base Details. I raised it in code so it opens on top; I have no picture.
- A Research node gone dark after a pick of one of two (I had no save for it). Its row is built and the page runs,
  but I did not look at it. I did look at a running node and a ready one (`after_run_research_open_sheet.png`,
  `after_ready_research_open_sheet.png`).
- Drone bodies other than Striker and Scout, and a drone with a wingman.

## For you to decide

1. **Done research nodes: how quiet?** The brief for tonight said "done = quiet". Your phone note of 4 Dec said a
   finished node must be unmistakable, and that is why it got the big green badge. I kept the badge and the green
   body and only removed the glow and the second ring. If you want them quieter still (a grey-green body, a smaller
   tick), say so. I would not go further without you.
2. **EQUIP or USE** on the Drone drawer. One word; easy to put back.
3. **Drone LEVEL UP stays gold when a Rotor is missing** (it then offers crystals for the missing part), while Base's
   LEVEL UP goes dark when a part is missing. With the chips now showing "0/1" in red right above a gold button, the
   difference is easier to see. Making them the same would change what a button does, so I left both.
4. **A bigger base** needs a new pod layout (and probably a word with Luna). Worth a look in the Base design session.
5. The collapsed Research bench is about 40 px taller than before, because the price is now always visible. If you
   would rather have the tree's room back, the price can return to the pulled-up part.

## Long check (modes_check.gd)

**MODES OK: 78 of 78 cases passed**, in its own save folder. It ran before one last three-line safety edit in the
Research page (a done node is no longer asked for the price of a level it does not have). That page is a menu and no
fight reads it; the quick check was run again after the edit and is OK.

## Review (a second pair of eyes, 9 Dec, before merging)

A separate check of the builder's work on its own copy of the game. I read every changed line, took my own BEFORE
pictures (the five changed files put back to how they were) and AFTER pictures of the same 22 states at 480 x 800,
960 and 1100, and looked at the pairs.

**The pictures for you:** `captures_review/pgcard_final/<state>_<height>_before_after.png` (66 pictures, before on
the left, after on the right; the folder is not in git). Good ones to open first: `base_a_800`, `base_picker_1100`,
`drone_level_800`, `drone_part_800`, `forge_short_800`, `forge_recipe_800`, `research_a_800`, `research_locked_800`.

### Your rule for the night: kept

Nothing in the change touches a price, a cost, an unlock, a reward, a wait, a difficulty number or a rule. Every
number on the new card is read from where the game already kept it (the building, drone, research and recipe
prices). No button does something else than yesterday, and nothing was removed:

- LEVEL UP, ASCEND, START, PLACE and CRAFT: the same conditions for gold or dark, the same payment.
- The Drone drawer: EQUIP is yesterday's USE with a new word. Tapping a part only previews, as before.
- Taps were ADDED, none changed: a material chip opens "Where to find it"; the Forge's dark button does the same; a
  not-built building in the picker opens its Details (it was not shown in the picker at all before).
- The one new sentence with a number in it, the Drone's "Lv.8 gives Pulse wait -0.5%" (shown for a drone without a
  gun), is true: a drone level has always cut the pulse wait by 0.5%.
- Nothing new is saved, so old saves are untouched.

### What I changed

- **Forge, the dark button's words.** The builder's "NEED 3 FOCUS LENS" / "NEED 3 SCRAP BARREL" read wrong for more
  than one. It now says **"FOCUS LENS: 3 MORE"** (and "COINS: 800 MORE"), the same words as the small "3 more" chip
  under the machine. Words only.

Nothing needed reverting.

### Is it better? Page by page

- **Base: better.** The parts moved out of the gold button into "Needs 46/40  3/2", so you see what you have. The
  milestone box is calmer (no pulsing frame). The picker's "Build first" cards show what else exists.
- **Drone: better, a little fuller.** The card has two lines where it had one, so on 960 and 1100 the drone's stage
  is about 40 shorter. The real win is the short phone: before, ASCEND and its parts were under the bottom bar and
  the drawer's gold button was cut; now everything is on screen.
- **Research: better.** The bench says what the next level gives and what START costs without pulling it up. A done
  node is quieter but still plainly green with its tick.
- **Forge: better.** It names what is missing and lets you tap to find it.

### Small things I saw and left

- **Base Details on a 480 x 800 phone**: the new "Needs" row above LEVEL UP takes about 30 of height, so the fifth
  line of the list ("+ Long Wall") is half hidden until you scroll. On 960 and 1100 everything shows.
- **Drone on 480 x 800**: to make room the drone is drawn smaller and the three round sockets sit closer on its
  rotors. No word or button is covered.
- **Research bench pulled up on a long keystone** (Spiked Dome): the long sentence is on the strip (cut after two
  lines with "...") and again whole underneath, so it reads twice for the few nodes with a long sentence.
- The small green "+14%" that rises after a level-up sits just under the level bar for its second on screen.
- In the picker, "Build first" wears a padlock although the building is open to build. It reads as "cannot go on a
  pod yet", which is true, but elsewhere a padlock means "not unlocked yet".
- The Drone's line at its cap ("Lv.8 is its cap at 4 stars") is in the green that elsewhere means "you gain this".

### Checks I ran myself

- Quick check: **SMOKE OK (0 failures)** after my change (one check's words updated for the new Forge wording).
- Long check, run again at the very end on the final code, in its own save folder: **MODES OK: 78 of 78**.
- Touch sizes: the picture tool measured every control in all 66 states: **0 under 50**. The touch audit over the
  whole game at 800, 960 and 1100: nothing small on these pages (at 800 it lists one Settings button at 186 x 50,
  a rounding case, not part of this work).
- One gold button a screen on all four pages; nothing under the bottom bar at 800; Back and Close as before.
- Motion: the completion effect runs on the Motion autoload, plays nothing under Battery saver and shows still
  under Reduce motion (read in code; a smoke check covers it). No new loop; one old loop (the milestone box's
  pulsing frame) is gone.
- None of Luna's pictures was redrawn.

### Not checked by me either

A real phone, a finger, sound; the effect moving (stills only); a Research node gone dark after a pick of two; a
drone with a wingman; drone bodies other than Striker and Scout.
