# REVIEW: the evolution collection in the card book (key "evobook", 9 Dec)

Approved by Rudy on 9 Dec (DESIGN-DECISIONS.md row N1: "the Evolution collection in the card book, discovered vs
silhouettes, no new rewards").

## What it is

The card book already listed every evolution as a recipe (card A + card B = evolution C). Now it is also a
collection:

- **Taken at least once in any fight, with any hero:** the evolution shows in full. Its emblem, its name, what it
  does, its recipe, and how often you took it ("x3 taken" on its row; "Taken 3 times · 2 with Rook" in its sheet).
- **Never taken:** its emblem is a dark shape, its name reads "Not yet discovered", and what it does is kept back
  ("Take it in a fight to see what it does"). Its recipe stays whole and readable, and the two cards in it are still
  buttons that take you to them: the recipe is the invitation. A quiet "?" stands where the count will be.
- **The Evolutions tab** says "5 of 27 discovered" at its top right. That counts every evolution in the game (the
  9 shared ones and the 18 signatures, one per hero, each living in its own hero's book).
- **One quiet line per hero** under it: a thin bar and "With Rook: 3 of 10 taken" (how many of the ten evolutions in
  his book he has taken himself).
- The same two looks are used wherever an evolution appears in the book: the Evolutions tab, the Signature row on
  the Hero tab, the "Evolves" row in a plain card's sheet, and the evolution's own sheet.

It is a record and a reason to experiment. **Nothing is granted for discovering**: no reward, no currency, no
unlock, no change to what the fight offers. A first-discovery moment in the fight was left out on purpose (it would
add to the fight screen).

## How to reach it

Heroes > the Cards square of the hero you are looking at > the last sub-tab, "Evolve". Tap a row for the evolution's
sheet. The Hero sub-tab shows his signature the same way.

Pictures (480 wide, at 800, 960 and 1100 tall): `captures_review/evobook/` (evo_tab, sheet_found, sheet_hidden,
hero_tab, card_evolves).

## How it is recorded

- The save gets one small new entry, "evo_found": for each evolution, how many times each hero took it.
- It is written by ONE line at the very end of the fight's evolution function (battle.gd `_fuse`), which calls a
  helper in cards.gd (`Cards.evo_note`). It does not count inside the Weapon page's Try window, and a fight resumed
  after a crash does not count its earlier evolutions a second time.
- **Old saves:** they work unchanged and start with an EMPTY collection. I checked: the save never recorded WHICH
  evolutions were taken, only how many (the achievements counter), so nothing can be inferred. A player who has
  taken evolutions for weeks will see "0 of 27 discovered" until the next one is taken. The book says nothing false
  about it, but it may feel odd: see "For Rudy" below.
- Any evolution taken counts, in every mode (Campaign, Expedition, Horde, Boss Rush, trials, events).

## Files

- `hero_cards.gd`: the two looks, the count, the hero's line.
- `cards.gd`: the record's helpers only (at the end of the file).
- `battle.gd`: the single call (last line of `_fuse`).
- `tools/dev/smoke.gd`: one block "EVOBOOK" (the record, the fight's write, the book's looks, an old save, touch
  sizes).

## Checked

- SMOKE OK with the new block. MODES OK: 78 of 78 (the long check; its fights took no evolution, so it proves
  nothing broke, not that a real fight writes the record).
- Every picture in captures_review/evobook/ was looked at: nothing sits under the bottom bar at 800, 960 or 1100.
- Touch: every pressable control on the Evolutions tab and in an undiscovered evolution's sheet is at least
  50 x 50 (measured in smoke with the touch audit's own rules; the touch audit tool's walk does not open the card
  book, so it could not be used as it is).
- The dark shape is Luna's own emblem with a tint. No art was redrawn. Every one of the 27 evolutions has a picture
  (21 have their own sculpted emblem; the signatures of the six newest heroes, Cinder, Tusk, Prism, Arc, Solstice
  and Berg, show the emblem of the hero card they grow from, as they did before).

## NOT checked

- A phone. The dark shape on the dark sheet reads on the PC captures; on a phone in daylight it may be too faint.
- A real fight played by hand to the evolution pick (the write was tested by calling the fight's evolution
  function directly, in a test save).
- Reduce motion by eye: the only motion added is the kit's own bar fill (UIKit.sheet_bar), which already follows
  the setting.
- Dev mode shows the real record too (it does not pretend everything is discovered).

## For Rudy (not built, your call)

1. **Old saves start at zero.** If you would rather a long-time player did not open on "0 of 27", one option is to
   mark the hero-signature and shared evolutions as discovered when the achievements counter shows evolutions were
   taken. It would be a guess (we know how many, not which), so I did not do it.
2. **Hiding what an undiscovered evolution does** is the approved design, but before this build the book showed
   every evolution's effect to everyone, so a planner loses that. If you want the effect lines back for
   undiscovered ones (keeping only the dark emblem and the name hidden), it is a two-line change.
3. Six signatures (Cinder, Tusk, Prism, Arc, Solstice, Berg) have no emblem of their own and show the emblem of
   the hero card they grow from, so as a dark shape, and once discovered, they look like that card. That is a
   brief for Luna (6 emblems, pic_sig_<hero>), not something to fake in code.
4. A first-discovery moment (after the fight, on the result screen rather than in the fight) would make a new
   discovery feel like one. Not built: outside this job.

## Review (9 Dec, night: the last check before the merge; full text in REVIEW-rv_evobook.md)

An independent pass on this work. Result: **no bug found; one small change; SMOKE OK; MODES OK: 78 of 78.**

- **Nothing is granted:** confirmed twice (the save compared before and after; and an evolution taken through the
  real pick in a real fight scene: only "evo_found" appears, coins and crystals do not move, nothing new on the
  fight screen).
- **Counted once:** a pick counts; a crash resume, an Expedition carrying its cards on, the "take it twice" offer
  and the Try window do not count again.
- **Old saves:** I looked again for anything that names the evolutions taken (the Collection book's "cards_seen"
  refuses evolutions; achievements and hero quests only count). Nothing can be inferred: "0 of 27" is honest.
- **Saves built for the test** (none, dev481-shaped, mid-game, end-game with junk in the record, a broken record):
  the book opens on all of them and counts right. Now in smoke (block RV_EVOBOOK).
- **Changed:** the total of "n of 27 discovered" now counts only evolutions a player can meet (the 9 shared ones
  and the signature of each released hero). Same number today; it stops a future unreleased hero from making the
  collection impossible to finish.
- **Touch:** measured in smoke at 480 x 800 on all seven sub-tabs, both evolution sheets and a plain card's
  sheet: nothing under 50 x 50. (This closes the builder's "other sub-tabs and the discovered sheet not measured".)
- **Back:** the phone's Back closes the evolution's sheet and leaves the book on Evolutions (in smoke).
- **Pictures:** every capture read at 800 / 960 / 1100; nothing under the bottom bar; the dark shapes are clean
  tints of Luna's emblems. Final set for Rudy: `captures_review/evobook_final/`.
- **Still not checked:** a phone (the dark shape on a dimmed locked row is faint; the save write at the moment of
  an evolution is about 10 ms on this PC), Reduce motion by eye, a fight played by hand.
