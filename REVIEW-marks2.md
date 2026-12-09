# REVIEW: the mark sweep of 9 Dec (key "marks2")

Small fixes from the team's review of dev483 (ChatGPT and Luna agreed on every item): the marks in the Heroes
column, three things on the Heroes stage, two things on the Trophy Wall.

- Nothing here changes a price, a reward, an unlock, the difficulty, a damage number or what a button does.
- Nothing new is written to the save. No art was redrawn: Luna's pictures are only placed, scaled and tinted.
- The fight screen is untouched (battle.gd and backdrop.gd were not opened).
- Quick check: **SMOKE OK (0 failures)**, with a new "MARKS2" block. Long check: **MODES OK: 78 of 78**.
- Not pushed. The build number is unchanged.

## What changed

### A. The NEW mark in the hero column
It was the game's wide gold word pill (about 40 units wide), sitting over a 58-unit bust: the loudest thing in the
column, louder than the hero you are looking at. It is now a **small gold chip, 22 x 11 units, with the word NEW in
small capitals**, at the bust's upper right, where the ascend arrow would be.

I built and looked at both ideas from the brief:
- **a small gold dot** (11 units). The quietest. But a bare gold dot does not say what it is; next to the gold
  equipped tick it reads as a stray light, and the game already uses a dot (the red one) for "something to claim".
- **the compact chip** (22 x 11). About the same size as the quest disc (18) and the ascend arrow (15), and it still
  says NEW. **I picked this one.**

The dot is still in the code as a one-word switch (`COL_NEW` in gear.gd: "chip" or "dot") if you prefer it.

The order at the upper right is as before: NEW, then the ascend arrow, then the Spotlight spark. One at a time.
The All heroes drawer keeps the big word pill, as allowed.

One thing to know: the letters are 8 units tall. The kit's rule is "no text under 11". Three heavy capitals on gold
are still readable (about 18 pixels on a phone), and the brief asked for a small word, so I made this one exception.

### B. At most three marks on one bust
The places are now written down in one spot in the code and checked automatically:

| Place | Mark |
|---|---|
| upper left of the bust | the quest mark (gold disc with "!") |
| upper right of the bust | ONE of: NEW, the ascend arrow, the Spotlight spark |
| right edge | the blue chevron of the hero you are looking at |
| on the strip, right end (not on the bust) | the gold equipped tick |

The new automatic check builds a hero who is everything at once (viewed, equipped, NEW, a quest step ready, ready to
ascend, the week's Spotlight) and fails if: there are more than three marks on the bust, two marks touch, a mark
touches the "Lv.N" text, or a mark leaves the slot at its smallest height (80). It runs the three cases of the upper
right (NEW showing, then the arrow, then the spark).

### C. The Heroes stage (the big hero)

**C1. The "Spotlight" word pill.** On this build the stage itself has no Spotlight pill: the only Spotlight *word* on
the Heroes page is on a hero's tile in the All heroes drawer, so that is the one I changed (say so if you meant
another one). It was 11-unit letters in a 60 x 13 pill that sat over the top of his head. It is now 8-unit letters in
a pill about 45 x 10 (a little over half the area), centred on the tile's top edge. The "Lv" tab is at the tile's
foot, more than 60 units away; the check holds at least 6 units between them on any tile size. Same note as for NEW:
8-unit letters are under the kit's 11.

**C2. Breathing room for the widest heroes.** The big hero stands on x 248 of the 480-wide screen. The column ends at
x 92, the bust you are looking at ends at 86, the right-hand buttons start at 414. The widest poses were allowed
320 units and began at x 88: 2 units from the viewed bust, inside the column. The limit is now **300**, so a pose
begins at x 98 at the least: 12 from the viewed bust, 6 from the column, 16 from the right-hand buttons. That is
where Inkwell always stood.

Measured on a 480 x 960 screen (the same on 1100; on 800 nobody reaches the limit, so nothing changed there):

| Hero | Before (width, left edge) | After | Note |
|---|---|---|---|
| Ember | 318, x 89 | 300, x 98 | 6% smaller (332 tall -> 314) |
| Cinder | 320, x 88 | 300, x 98 | 6% smaller (310 tall -> 290) |
| Arc | 306, x 95 | 300, x 98 | 2% smaller |
| Berg | 320, x 88 | 304, x 96 | stopped by the "never under full size" rule |
| **Solstice** | 320, x 88 | **320, x 88: NOT changed** | at 320 she is exactly at her full size already |
| the other 13 | | unchanged | |

**Solstice is the open case.** The rule in the code (and in the brief) is that a hero is never drawn smaller than his
full size on a 960 screen or taller. Solstice's full size IS 320 wide (her wings), so she cannot get more room
without breaking that rule. Three ways out, your call: let her (only her) go about 6% under full size; ask Luna for
a pose with the wings a little more closed; or leave her.

**C3. The light under the hero: one loudness for all six elements.** The platform was lit with each element's
palette colour as it is. Those six colours are not equally loud as light on a dark stage. I measured what the
platform adds to the bare stage (hero hidden, in a colour space made for "how different does it look"):

| Element | Before: lightness added | Before: colour added | After: lightness | After: colour |
|---|---|---|---|---|
| Laser | 0.0361 | 0.0120 | 0.0367 | 0.0116 |
| Electric | 0.0366 | 0.0091 | 0.0367 | 0.0113 |
| Ice | 0.0414 | 0.0100 | 0.0364 | 0.0115 |
| Void | 0.0327 | 0.0166 | 0.0368 | 0.0115 |
| Dark | 0.0274 | 0.0132 | 0.0363 | 0.0114 |
| Fire | 0.0419 | 0.0075 | 0.0364 | 0.0113 |
| loudest / faintest | 1.53 x | 2.21 x | 1.02 x | 1.02 x |

So Fire added the MOST light but the LEAST colour: a pale yellow over the blue stage turns grey, which is why it
read as the faintest. Void and Dark added the most colour (Dark is what Mirage stands on). Now every element's light
keeps **its own hue** and takes a saturation and a strength found by measurement, so all six add the same lightness
and the same amount of colour (within 2%). The average loudness is the same as before: nothing got louder overall.

What that looks like (picture `glow_six_elements_960.png`, before and after):
- Fire is a clear amber-gold now instead of a grey-beige.
- Dark is a rose-red instead of a strong red; Void is a lighter lavender.
- **Ice and Laser now look almost the same.** Their palette hues are 4 degrees apart; before, Ice differed only by
  being paler. "Only the hue changes" makes them near twins. If you want Ice to stay visibly paler, say so (it
  would then be a little less colourful than the other five again).

Not touched: the platform still gets brighter with a hero's stars (that is a designed step, the same for every
element), and the small element effects round the hero (sparks, embers, frost) are as they were.

### D. Trophy Wall

**D1.** The trophy in the spotlight at the top stood on the tall dark spotlight plinth, while the same trophy on its
shelf stood on its tier's metal (gold). It now stands on the **same tier plinth** in both places. An empty spotlight
("Earn a trophy to light it") keeps the dark plinth.

**D2.** On the Secrets tab the second shelf row is empty, and it still drew its horizontal shelf line across the
panel. An empty row with nothing to say now draws **no line** (the row keeps its place, so the row above does not
move). A row that says "N more arrive in a later update" keeps its faint board, as before. The rule is the same on
every tab; today only Secrets has such a row.

## Pictures

All in `captures_review/marks2/`, `before/` and `after/`, same file names in both. 480 wide.

| File | Shows |
|---|---|
| `col_states_800 / _960 / _1100.png` | the column at twice its size, the top of the list beside its end: Rook equipped, Sparks viewed, Frost NEW, Hollow quest + ascend, Nyx quest + Spotlight, Ember ascend, Orbit Spotlight |
| `col_everything_800 / _960 / _1100.png` | the same, with Rook carrying every state at once; Sparks NEW + quest; Frost ascend + quest |
| `page_states_800 / _960 / _1100.png` | the whole Heroes page in the first of those states |
| `stage/h960_<hero>.png` | all 18 heroes, each viewed, at 480 x 960 |
| `after/stage/h800_... , h1100_...` | the seven widest heroes at 800 and 1100 (after only) |
| `glow_six_elements_960.png` | the platform alone for the six elements: Laser, Electric / Ice, Void / Dark, Fire |
| `drawer_spotlight_960.png`, `drawer_spotlight_x2_960.png` | the All heroes drawer with the Spotlight pill (I put it on three tiles by hand to see it in both rows; the game shows one) |
| `wall_battle_800 / _960 / _1100.png` | the wall's Battle tab: the spotlight on gold |
| `wall_secrets_800 / _960 / _1100.png` | the Secrets tab: no line under the empty row |

I looked at: the column sheets at all three heights (after), both NEW styles at 960, the drawer at twice its size,
Ember, Mirage and Solstice on the stage (after; Ember, Solstice and Frost before), the six-element sheet before and after, and the wall's two tabs at
800, 960 and 1100 (after) and 960 (before). I did not open every one of the 18 hero pictures at full size; the probe
measured all 18 (no hero over the column, the buttons, his name or the card).

To take them again:
- `M2_MODE=col M2_OUT=captures_review/marks2/after bash tools/dev/marks2_run.sh win 960 --script res://tools/dev/marks2_shots.gd`
  (also `M2_MODE=glow`, `drawer`; `M2_NEW=dot` shows the other NEW look; 800 and 1100 in place of 960)
- `HP_OUT=captures_review/marks2/after/stage bash tools/dev/marks2_run.sh win 960 --script res://tools/dev/heroes_probe.gd`
- `OUT=captures_review/marks2/after bash tools/dev/marks2_wall.sh`

## Checks

- **SMOKE OK (0 failures).** New block MARKS2 (14 checks): the everything-at-once hero (three marks on the bust, no
  overlap, none on the level, inside an 80-unit slot, in all three upper-right cases), each mark in its own place,
  the NEW mark's size, a tap still takes NEW off, the Spotlight pill's size and distance from the Lv tab, the 300
  limit with the "never under full size" rule still in the code, the six lights keep their element's hue, the
  spotlight plinth, the blank row.
- Three older checks were changed on purpose: the column's NEW check now builds the new mark; "a locked hero's
  platform glows in his element" now compares the hue (the light is no longer the raw palette colour); the drawer's
  Spotlight pill check expects the new pill.
- Touch targets: nothing tappable was added, moved or made smaller (the NEW mark and the pill cannot be tapped).

## What was NOT checked

- **A phone.** Everything is from this PC at 480 wide. The two 8-unit words (NEW in the column, Spotlight in the
  drawer) are the things to look at on a real screen.
- **The loudness of the six lights by eye on a phone.** They are equal by measurement on the PC picture; a phone
  screen shows saturated colours differently (red and blue often stronger).
- The light was measured at one star with the hero hidden. With more stars it is brighter by the same factor for
  every element; I did not re-measure at five stars.
- The NEW mark and the quest mark were put on by hand for the pictures (a made-up save cannot easily reach them).
  The real NEW path (a hero who has just joined) uses the same function; the automatic check covers the tap.
- Looks (skins) on the stage: a skin's pose can be wider or narrower than the basic one; only basic poses were measured.
- Reduce motion and battery saver on these pages. Sound. A real finger.
- The touch audit was not run again (nothing tappable changed).

## For Rudy

1. **Solstice** still sits 2 units from the viewed bust (see C2): pick one of the three ways out.
2. **Ice and Laser** platforms look nearly the same now (see C3): fine, or keep Ice paler?
3. **Dark's platform is rose-red, Void's is lavender**: that is what "equal loudness" does to them. Fine?
4. **NEW: chip or dot?** I chose the chip. The dot is one word away.
5. **8-unit letters** on the NEW chip and on the drawer's Spotlight pill: under the kit's 11. Accept as two
   exceptions, or should the Spotlight pill become the two sparkles the column already uses (no word at all)?
6. **C1**: I read "the Spotlight word pill near the hero's name" as the drawer's pill, because the stage has none in
   this build. Tell me if you saw one somewhere else.

## For Luna

- A Solstice pose with the wings a little more closed (about 300 wide at the same height) would solve C2 without
  breaking the size rule.
- A proper small "Spotlight" icon and a small "NEW" icon would be better than tiny words (the column's Spotlight is
  two code-drawn sparkles today).

## Long check

**MODES OK: 78 of 78 cases passed** (tools/dev/modes_check.gd, in its own save folder, on the final code).

## Review (independent reviewer, 9 Dec, branch review-marks2)

I read every changed line, took my own pictures (in `captures_review/rv_marks2/`) and looked at them, and tried
to break it. Verdict: **A, B, C1, C2, D1, D2 hold as the builder described. C3 had one real fault, now fixed.**

### What I found and fixed

1. **C3, the light under the hero: it was only equal at the builder's test heroes' own star counts.** The platform
   gets brighter with a hero's stars, and the six colours do not grow alike. The builder's numbers were fitted on
   six test heroes who arrive with one to four stars each (not "one star" as the report says), and one pair of
   numbers was used for every star count. Measured with the star count held:

   | Stars held at | Builder's numbers: loudest / faintest (lightness, colour) | After my fix |
   |---|---|---|
   | one star | 1.14 x, 1.17 x | 1.01 x, 1.03 x |
   | three stars | 1.07 x, 1.08 x | 1.01 x, 1.01 x |
   | five stars | 1.14 x, 1.27 x (Electric loudest, Fire faintest) | 1.01 x, 1.02 x |
   | (before marks2, five stars) | 1.52 x, 2.21 x | |

   Fix: each element now has two pairs of numbers, one fitted at one star and one at five, and the light slides
   between them with the hero's stars (gear.gd `STAND_LIGHT`, `stand_light(el, stars)`). Also measured at two and
   four stars: 1.01 x both. The table in section C3 above is the builder's and is superseded by this one.
   New smoke check: a five-star hero's platform takes the five-star numbers; the in-between is a straight slide.
2. **D1, small safety:** if a tier plinth picture were ever missing, the Spotlight would have had no plinth at all.
   It now keeps the dark one in that case.
3. The glow tool (tools/dev/marks2_shots.gd) got three switches for this: `M2_GLOW=0..1` (hold the star count),
   `M2_LITE=1` (battery saver), `M2_RAW=1` (the light as it was before marks2).

### What I checked and found fine

- **Column marks (A, B):** my own close-ups at 800, 960 and 1100. The NEW chip is small and readable at twice size,
  sits where the arrow would be, and the everything-at-once Rook shows quest disc, NEW, chevron and tick with clear
  air between them and the level text. I checked the mark boxes the smoke check uses against what is really drawn
  (quest disc 18, sparkles 15.5 x 15, arrow 15 + 1): they are honest. I agree with the chip over the dot.
- **C1:** I searched the Heroes page: the only "Spotlight" word is on a tile of the All heroes drawer (the column
  uses two sparkles, the stage has none). So the builder changed the right pill. It reads at twice size.
- **C2:** probe of all 18 heroes at 800, 960 and 1100: HPROBE OK at all three. I looked at all 18 at 960 on one
  sheet. Ember, Cinder, Arc now begin at x 98; Berg at 96; nobody else moved. The size rule in
  PilotShowcase._draw_pose is untouched.
- **D1, D2:** wall Battle and Secrets tabs at 800, 960, 1100: Spotlight on gold like its shelf; no line under the
  empty Secrets row; the first row did not move.
- Reduce motion: the marks are still drawings, nothing animates; the smoke check for B runs with Reduce motion on.
- Old saves: nothing new is written to or read from the save.
- **SMOKE OK (0 failures)** on the final code. Long check: see the structured report of this review.

### Still open (not fixed, on purpose)

- **Solstice** is still 2 units from the viewed bust at 960 and taller (x 88..408). Confirmed by my probe. The only
  ways out break the "never under full size" rule or need a new pose: Rudy's call / Luna's repaint.
- **Battery saver:** in that mode the soft pool of light under the feet is not drawn, only the rings, and the six
  are less equal there: colour 1.52 x (it was 2.14 x before marks2, so still better than before, but not "one
  loudness"). A separate fit for battery saver is possible if it matters.
- Ice and Laser platforms are near twins (hues 4 degrees apart), Dark is rose, Void is lavender: as the builder
  says. That is what "only the hue changes" gives; a taste question for Rudy and Luna.
- Two 8-unit words (NEW chip, drawer Spotlight pill) are under the kit's 11-unit minimum: need a phone look.

### Not checked by the reviewer

- A phone, a real finger, sound. Skins' poses against the 300 limit. The touch audit (nothing tappable changed).
- The equal loudness is by measurement on PC pictures at 480 x 960 with the hero hidden; not at 800 or 1100
  (the platform is the same drawing there), not by eye on a phone screen.
- x1.5 speed and a themed base do not apply (no fight or base code was touched).

### Reviewer's pictures (`captures_review/rv_marks2/`)

| File | Shows |
|---|---|
| `col_states_800/960/1100.png`, `col_everything_800/960/1100.png`, `page_states_*.png` | the column's marks at twice size |
| `drawer_spotlight_960.png`, `drawer_spotlight_x2_960.png` | the drawer's small Spotlight pill |
| `stage960/`, `stage800/`, `stage1100/` + `probe_*.txt` | all 18 heroes viewed, with the measured boxes |
| `sheet_18_960.png` | the 18 on one sheet |
| `sheet_light_after_fix.png` | Ember, Mirage, Rook, Tundra after the light fix |
| `glow_k0 ... glow_k1/glow_six_elements_960.png` | the six lights with the star count held (one to five stars) |
| `lite/`, `raw/` | battery saver; the light as it was before marks2 |
| `wall_battle_*.png`, `wall_secrets_*.png` | the Trophy Wall at 800, 960, 1100 |
