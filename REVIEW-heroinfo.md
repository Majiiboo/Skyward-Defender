# Hero info: element and weapon chip (2026-12-03)

Rudy's notes from dev464 on his phone, two items.

## 1. Element info was too detailed
Before: tapping the hero's element chip opened the whole Elements guide: six rows, each
"Strong on Planet 6 / Weak on Planet 5", a "+20% / -10% damage" key, and a "Bosses on Planet 6"
line.

Now:
- The hero's element chip opens a small sheet: the element's icon and name, one green line
  "Strong vs Sentinel AI", one red line "Weak vs Plasma beings", and how it does on the stage
  picked on Home (one chip: STRONG HERE / WEAK HERE / NO BONUS). "All elements" opens the full guide.
- The full guide (from Home's weakness icon, the Forge and that button) says the enemy kind,
  not planet numbers: "Strong vs Scrap machines", "Weak vs Crystal shards". No percentages.
  The "Bosses on Planet N" line is gone (the essence row is still tappable for where it drops,
  and the guide's lesson already says Bosses, Trials and the Forge give it).
- "This planet" tab: "+20% damage / -10% damage" became "More damage / Less damage".
- The lesson text: "Each enemy kind takes more from one element, less from another." and
  "Tap his element to see what it beats."
- The enemy kinds are the names the game already uses (Hive insects, Scrap machines, Magma
  creatures, Crystal shards, Plasma beings, Sentinel AI): no planet spoilers, no numbers.

## 2. Weapon page "ATK +24%  STRONG HERE"
What it was: ATK +24% is the weapon's level bonus. STRONG HERE was a separate, untappable chip
saying the hero's element is strong on the stage picked on Home. Side by side it read as one
thing.

Now: STRONG HERE is a pill with the element's icon, "Strong here" (green edge) or "Weak here"
(red edge), and a tap opens the same small element sheet, which names the planet and what the
element beats. Nothing shows when the element makes no difference there (as before).

## Pictures (captures_review/heroinfo/, 480x1040)
before_elements, after_elements (the full guide), after_hero_element (the new small sheet),
before_weapon55, after_weapon55, after_weapon_tap (the weapon pill tapped; stage 55 so Rook's
Laser is strong there).

## Checks
Smoke: SMOKE OK (0 failures). Modes check: MODES OK, 78 of 78.

## Not checked
- On a phone (touch, the sheet's blur).
- In the weapon-tap picture the blur behind the sheet shows the Heroes page, because the capture
  opens the Weapon page and taps the pill in the same frame; in play the Weapon page is behind it.
- The tour hint "His element" over the Weapon page in the captures was there before too (the
  test save has the lesson due); not changed.

## Fixed after review (heroinfofix)
- Weapon page, the ATK row: right after a chip went in, the row was ATK + "Strong here" pill + the chip's
  name + Mastery, about 495 px on a 452 px card. With a long name (e.g. "+ Orbital Strike") the whole page
  went wider than the screen and Mastery was cut off at the right edge (before_chip_note.png).
- Now, while the chip's name shows, the pill is just the element icon (still tappable), and a name that
  still does not fit ends in "..." instead of pushing the row out. When the name fades (about 2 s) it is
  removed, its room comes back and the pill fades back to "Strong here".
- Pictures (captures_review/heroinfofix/, 480x1040, stage 55, Rook): before_chip_note, after_chip_note
  ("+ Orbital Strike"), after_chip_note_xlong (a made-up very long name, ends in "..."), after_note_gone.
- Checks: SMOKE OK; MODES OK 78 of 78.
- Not checked: on the phone; the moment the pill fades back in was only seen as before and after pictures.
