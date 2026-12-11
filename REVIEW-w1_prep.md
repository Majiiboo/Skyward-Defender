# Review "w1_prep": the preparation pages (10 Dec 2026)

What this is: the build of ten findings from the audit AUDIT-au_base.md (numbers 1, 3, 4, 5, 6, 8, 9, 10, 13 and 15)
on the Weapon page and its chips, the Drone tab, the Forge, the Research Lab and the Star Chart.

The rule of the job: display and layout only. No price, reward, unlock, odds or fight rule was changed, and the
quick check now holds a line that says so (drone level price, the price of star 1 and star 12, chip prices, the
drone's shot, "three make one" in the Forge are checked against their old values).

Checked: the quick check prints SMOKE OK, with 33 new "w1_prep:" check lines. Every changed page was captured at 480 wide
on three saves (an early one, a middle one, a rich one) and each picture was looked at. Pictures are in
`captures_review/w1_prep/` ("before_..." and "after_...").

## What changed, finding by finding

### 1. One price, shown one way
Before: six pages showed "what it costs and do I have it" six ways. "9/2" meant "you have 9, it needs 2".
Now there is one pattern, built once (in tab_kit.gd) and used by all of them:
- the gain on one line above the button, in green ("ATK +6% → +12%", "Lv.2 gives Damage 1.1 → 1.3");
- the parts it asks for as small pills right there: the picture, the number NEEDED and a green tick when you have
  enough; red "have/need" only when you are short. A tap on a pill still says where to find the part;
- the gold button = the verb, the coin picture, the number: "UPGRADE (coin) 120", "CHART (coin) 4320",
  "START (coin) 150", "LEVEL UP (coin) 140", "UNLOCK (coin) 14.0k", "BUY (coin) 800".
  When you are short of coins the button is dark and its number reads red.

Where it is now:
- Weapon page: `before_weapon_early.png` -> `after_weapon_early.png`. The price pill above the button is gone.
- Weapon mastery and chip BUY: the same button (`after_weapon_vet_info.png`, `after_chips_early.png`).
- Star Chart: `before_star_vet.png` -> `after_star_vet.png`. "CHART · 4320 coins" in words and the second "Price"
  row are gone. Parts (from star 11 on) are pills on the card.
- Research bench: `before_research_vet.png` -> `after_research_vet.png`. The coin pill at the bottom left moved into
  START.
- Drone card: `before_drone_mid.png` -> `after_drone_mid.png`, and the UNLOCK of a chassis (`after_drone_vet_preview.png`:
  its parts are pills now, and the one you are short of shows red; the old button hid that).
- Forge: its gold button already read "CRAFT x1 (coin) 200". The needs card now uses the same pills (finding 3).

### 3. The Forge: two sub-tabs and a clear top card
Before (`before_forge_vet_refine.png`, `before_forge_vet_scroll.png`): one long list: READY NOW with nine rows, the
Refine chain a full screen down, the recipes under that. The needs card had no heading and grey text.
Now:
- Under the machine: a card headed FOR YOUR NEXT UPGRADES, white text, tight rows, a tick when a need is met.
- Under it: the same sub-tab strip the Base has, Refine | Craft.
- Refine (`after_forge_vet_refine.png`): the chain Alloy -> Cells -> Cores alone. It fits one screen. When the base
  is short of something refining can make, that plan's card stands above the chain.
- Craft (`after_forge_vet_craft.png`, `after_forge_vet_craft_scroll.png`): READY NOW holds only recipes, each on two
  lines with its name, what the part is for in two words ("Weapon levels", "Drone levels", "Hero levels") and the
  recipe in pictures. Under it NOT YET: the recipes that lack something, what they lack in red. A recipe that is
  ready is not listed a second time.
- A refine step no longer has a READY NOW card: its line of the chain has the same button.
- The machine, the craft moment and the gold button are untouched.
Not perfect: Craft still scrolls. With eight recipes ready (the rich save) it is about a screen and a half; with a
normal save (`after_forge_mid_craft.png`, `after_forge_early_craft.png`) READY NOW and the start of NOT YET are on the
first screen and the rest of the eleven recipes is under it. It was three screens.

### 4. The chip sheet
Before (`before_chips_vet.png`): seventeen unnamed shapes and an empty box "Tap a chip for details".
Now (`after_chips_vet.png`, `after_chips_vet_slot.png`, `after_chips_early.png`): three small headers, YOURS, BUY and
LATER. Every chip you own or can buy wears its name. The sheet opens with a chip already picked (the one in the
slot; if the slot is empty, the first chip you can fit, else the first you can pay for), so the words under the grid
are there at once. Buying a chip uses the one price button.

### 5. The Drone's numbers
Before: "0.4 ATTACK" (0.4 of what?), the same gain sentence twice, a gold round icon with "-0.5%" that looked like a
coin discount, and "Power +0%" on the ladder.
Now (`after_drone_early.png`, `after_drone_mid.png`, `after_drone_vet.png`):
- The first tile is DAMAGE / S: the damage the drone does each second. It is worked out from the same numbers the
  fight uses (its shot, twice for the Twin Blaster's two bolts, divided by the time between shots). A first drone
  reads 1.1 instead of 0.4. The fight itself is unchanged; only what the page shows.
- "FIRE RATE 0.54 s" is now "RELOAD 0.54 s" (it is the wait between shots).
- The gain stands once, on the green line above LEVEL UP.
- The chip reads "Pulse wait -3%" in words. The gold Fuel picture is gone from it.
- The ladder (`before_drone_vet_ladder.png` -> `after_drone_vet_ladder.png`): no "Power +0%"; the star you have and
  the next one are open, the rest are behind one row "8 more stars" (this is also the ladder item of finding 15).

### 6. "Hangar on your base"
Before (`before_drone_vet_wingman.png`): a dim card with those four words, and a drawer of three dim cards all
labelled "Hangar".
Now (`after_drone_vet.png`, `after_drone_vet_wingman.png`, `after_drone_vet_wingman_pick.png`): the card says
"Build the Hangar ›". Its drawer shows Guard, Collector and Medic by name with what each does ("Blocks hits",
"Brings pickups", "Heals your hero"); a tap on one shows its number. The button "Build the Hangar" goes to the Base
tab and opens the Hangar's own sheet, which has the BUILD button. This needed no change in the Base's file.

### 8. The rail button
`before_ref_heroes.png` -> `after_heroes_vet.png`: the button on the Heroes page reads "Star Chart", the name of the
page it opens. (The big title that stays "HEROES" on every tab was left: it is the naming question the audit put to
Rudy, and it lives in a part of the file that was not mine.)

### 9. Red dots only for NEW or FREE (in my files)
- The Star Chart's dot (on the rail button, and through it on Home's Heroes tab) lit whenever you could afford a
  star, so it was on for good. It now lights only for the very first star of a chart you have never used.
- The Star Chart's four tabs no longer all carry a dot (`before_star_vet.png` -> `after_star_vet.png`); at most one
  does, in that same first-star case.
- The Drone's ASCEND button lost its dot; the lit gold button says it.
- The Forge's new sub-tabs carry no dots.
Left as they are, because they are something new or free: NEW dots on drone parts, the dot on an empty chip socket
you can fill with a chip you already own, the mastery dot when the kills for a step are in.

### 10. The weapon upgrade, and its cap
Before (`before_weapon_fx_f13.png`, `before_weapon_fx_f16.png`): one thin white line across the picture. At the cap
a dead grey bar "Lv.10 cap · ascend Rook" (`before_weapon_vet.png`).
Now (`after_weapon_vet_fx_f13.png` to `_f34.png`): "ATK" counts up from the old number, the gain ("+6%") rises off it
in green, and the light behind the weapon swells once in the hero's element colour (the white line stays). Battery
saver: none of it. Reduce motion: the number simply changes.
At the cap (`after_weapon_vet.png`): the line says "Lv.10 is its cap" and the bar is a real button, "ASCEND ROOK",
that opens the hero's ASCEND sheet.

### 13. Research labels
Before (`before_research_vet.png`): "+3%" with no word, and link lines running through the labels.
Now (`after_research_vet.png`): a small dark plate sits behind each node's words. The node you can research now and
the one you have picked say their stat in one word: "Hull +3%", "Health +3%", "Drone +5%". Finished nodes keep the
bare number so the map stays calm.

### 15. The small sweep (the two items in my files)
- The mastery sheet (`before_weapon_vet_info.png` -> `after_weapon_vet_info.png`): one line says what mastery is,
  the five steps are larger and readable, and the button reads "Reset weapon to Lv.1" with "You get its coins and
  parts back. Mastery stays." above it.
- The Drone ladder: see finding 5.

## What was NOT done, and why

1. The Base card does not use the one price pattern yet. Its file (base_tab.gd) was locked for another build. A
   note at the top of the "price" section of tab_kit.gd says exactly what to swap there.
2. "Which pod?" cutting a name ("Shield Genera...") is in that same locked file.
3. The first-visit box "Your base": the audit says to remove it when the guided walk is built, not to polish it.
4. The Hero card's own LEVEL UP still carries its gain inside the button. That part of the Heroes file was not mine.
5. Red dots that come from files I did not own: the Forge tab's dot at the top (it lights whenever a merge is
   possible, which is nearly always), the Ability dot, the hero's ASCEND dot, the Base sub-tab dots.
6. The Forge's first-time guide for Craft still says "Load puts it in the forge" and "All you can make this minute
   sits at the top". Both are still true, but the guide's text lives in hints.gd, which was not mine, so it was not
   reworded for the new tabs.
7. The big page title "HEROES" on every tab (see finding 8).
8. Not checked: anything on a phone (touch, frame rate), sound, motion between tabs by eye (stills and frames only),
   a real paid upgrade by hand (the checks press the buttons in code), tools/dev/modes_check.gd (the long check; no
   fight code was touched).

## Questions for Rudy

1. The Forge as two sub-tabs reverses the "one list" you settled on 7 Dec. The audit asked for it because the list
   had grown to three screens. Keep the two tabs?
2. Drone damage is now shown as damage a second (1.1 for a first drone). The other honest choice was "X% of your
   hero's damage". Is damage a second the one you want?
3. "RELOAD 0.54 s" in place of "FIRE RATE 0.54 s": is the word right for you?
4. The Star Chart's red dot now shows only before the first star. After that nothing on Home tells you a star can be
   charted. Is that calm enough, or too quiet?
5. On the price pattern the gain sits on the line above the button. The Hero card still has it inside the button.
   Which one should win everywhere?
6. Should the page title follow the tab (BASE, DRONE, FORGE) or go? (The audit's own question, still open.)

## Asks for Luna

1. A small Core Pulse icon: `icons/ic_pulse.png`, 64 x 64, plain black background. The pulse as a ring of light
   bursting out of the base's core, in the cyan of the shield, readable at 15 px. It drops in front of "Pulse wait
   -3%" on the Drone card with no code change (the words stand alone until then).
2. Nothing else: no finding of this batch needed a new painting.

## Review (10 Dec, a second pair of eyes; branch `review-w1_prep`; the full account is REVIEW-rv_w1_prep.md)

Verdict: **good to merge.**

- **Nothing paid or granted changed.** The whole diff was read; the only table touched is the Forge's four group
  names. The locked files are untouched. A new tool, `tools/dev/rv_w1_prep_pay.gd`, pressed the real buttons (weapon
  UPGRADE, mastery, chip BUY, CHART, research START, drone LEVEL UP / ASCEND / UNLOCK, Forge refine and craft) on a
  test save with main's code and with this branch: the save changed by the same values both times.
- **Fast taps:** `tools/dev/rv_w1_prep_taps.gd` double- and triple-taps the nine new controls with real touches:
  9 of 9 fine (nothing paid twice, never two sheets, the Forge strip and its list stay in step).
- **The look:** own before/after pictures of every changed page (early, rich, veteran and short-of-coins saves, 480
  wide and at 864 pixels, Reduce motion) in `captures_review/rv_w1_prep/`. Every page is clearly better; nothing is
  cut off or crowded.
- **Two small fixes:** on the mastery sheet the line about what a reset gives back now stands under its button (it
  stood above it); with Reduce motion on, a weapon upgrade no longer runs the line of light across the picture.
- **Smoke:** SMOKE OK with 4 more checks (`rv_w1_prep:`). **Long check:** see REVIEW-rv_w1_prep.md, last section.
- Left as it was: the chassis UNLOCK button stays gold when you are short (a press offers the crystal price, as
  before). For Rudy: the two-tab Forge and the quieter Star Chart dot are his to confirm.
