# REVIEW: the last check of the evolution collection (key "rv_evobook", 9 Dec, night)

This is the independent review of the builder's work "evobook" (REVIEW-evobook.md), done before it is merged.
Branch with the result: `review-evobook`. Nothing was pushed.

## What it is

The card book now doubles as a collection of evolutions (approved, DESIGN-DECISIONS N1):

- An evolution you have **taken at least once in a fight** shows in full: emblem, name, what it does, its recipe,
  and how often ("x3 taken" on its row, "Taken 3 times · 2 with Rook" in its sheet).
- One you have **never taken** shows its emblem as a dark shape, "Not yet discovered" for a name, and its recipe
  whole (the two cards in it are still buttons that take you to them). A quiet "?" stands where the count will be.
- The Evolutions tab says "5 of 27 discovered" at its top right, and under the rule one thin bar with
  "With Rook: 3 of 10 taken".
- It is a record. Nothing is given for discovering.

## How to reach it

Heroes > the Cards square of the hero > last sub-tab "Evolve". Tap a row for its sheet. The "Hero" sub-tab shows his
signature the same way; a plain card's sheet shows the evolution it leads to the same way.

Pictures for you: `captures_review/evobook_final/` (15 pictures, numbered 1 to 9, at 800 / 960 / 1100 tall where
it matters). My working captures: `captures_review/rv_evobook/`.

## What I checked, and how

- **Merged on top of main, base bbce34c9: BASE_OK.**
- **Nothing is granted.** The builder's smoke check compares the whole save before and after an evolution: only
  "evo_found" moves. I also took an evolution through the real pick in a real fight scene (the game's own
  `_pick_card`, not the shortcut the builder used): the save gained `"evo_found":{"storm_volley":{"rook":1}}`,
  coins and crystals unchanged, and nothing new appears on the fight screen.
- **Every way an evolution is applied** (battle.gd): a pick counts once. A fight resumed after a crash, an
  Expedition carrying its cards into the next fight, the "take it twice" ad offer and the Weapon page's Try window
  do not count again. The one added line in battle.gd is the last line of `_fuse`, as asked.
- **Old saves.** I looked for anything in the save that names which evolutions were taken: the Collection book's
  "cards_seen" only accepts plain cards (an evolution is refused there), the achievements and the hero quests only
  count how many. The builder was right: nothing can be inferred, an old save starts at "0 of 27".
- **Saves I built:** no save at all, a dev481-shaped save (no record), a mid-game record, an end-game record with
  every evolution plus junk in it (an evolution id that does not exist, a plain card's id, an entry of the wrong
  shape, a hero that does not exist, counts over 1000), a record that is not a dictionary. The book opens on all
  of them and counts right: "0 of 27", "4 of 27", "27 of 27" (junk never counts, "999+" for a big count); the
  hero's own line is right for Rook, Frost and Berg. These are now in smoke.
- **Pictures:** I read every capture. Nothing sits under the bottom bar at 800, 960 or 1100. The dark shapes are
  Luna's own emblems with a tint (nothing redrawn), their edges are clean, no halo or box around any of them.
  One gold accent at most on screen (the evolution's name); the Close button is the quiet outline one; the sheets
  are the kit's sheets; the bar is the kit's bar. Calm.
- **Touch:** the touch audit tool cannot open the card book (the builder said so; true). In smoke I measure, with
  that tool's own rules, at the smallest screen (480 x 800): all seven sub-tabs of the book, the discovered sheet,
  the undiscovered sheet and a plain card's sheet. Nothing under 50 x 50.
- **Back:** a tap on a row opens exactly one sheet; the phone's Back (the game's own Back routine) closes that
  sheet and leaves the book open on Evolutions. The jumps from a recipe to its cards were already in smoke and
  still pass, also from an undiscovered sheet.
- **Reduce motion:** the work adds no motion of its own. The only moving thing is the kit's bar fill, which runs
  through the Motion system (the one Reduce motion switches off). Read in the code, not seen by eye.
- **Smoke: SMOKE OK** (builder's block EVOBOOK + my block RV_EVOBOOK). **Long check: MODES OK: 78 of 78.** In 26 of
  its 78 cases the fight took one or more evolutions through the real pick, so the record line ran in real fights
  of every mode without breaking one (the builder thought none did).

## What I changed

1. **The total of the count** ("n of 27"). It counted every evolution in the game's tables, whether or not its
   hero is released. Today all 18 heroes are out, so the number is the same (27), but the next unreleased hero
   would have added a signature nobody could take, and the collection could never be completed. It now counts the
   9 shared evolutions and the signature of each hero a player can meet (`HeroCards.collection()`). No picture
   changed (checked: the capture after the change is identical to the one before).
2. **Smoke block RV_EVOBOOK** (the checks above).

That is all. I found no bug in the builder's work.

## NOT checked

- **A phone.** The dark shape on the dark sheet reads well on the PC. On a locked row (the hero's level is too low)
  the whole row is dimmed as before, and there the dark shape is faint; in daylight on a phone it may vanish. The
  words "Not yet discovered" and the padlock still say what it is.
- **The small pause when the record is written.** Taking an evolution now writes the save once more, in the
  fight. On this PC that is about 10 ms with a small save. It lands inside the short freeze the evolution already
  has, so I do not expect it to be felt, but only a phone can say.
- A full fight played by hand to an evolution pick (I called the real pick in a real fight scene instead).
- Reduce motion by eye.
- The six newest heroes' signatures (Cinder, Tusk, Prism, Arc, Solstice, Berg) still borrow the emblem of the
  hero card they grow from. Their dark shape is therefore that card's shape.

## For you (not built)

1. **Old saves open on "0 of 27".** True for every player, you and your wife included. The honest alternative
   does not exist (the save never said which ones). Leave it, or say one line in What's New ("the card book now
   remembers the evolutions you take").
2. **An undiscovered evolution no longer says what it does.** Before tonight the book told everyone. This is the
   approved design ("dark silhouette, recipe readable"), but a planner loses information he had. If you would
   rather keep the effect readable and hide only the picture and name, it is a two-line change.
3. **Six signature emblems for Luna** (pic_sig_cinder, _tusk, _prism, _arc, _solstice, _berg): a brief, not code.
4. **A first-discovery moment** on the result screen (not in the fight) would make a new find feel like one.
5. **Seen in passing, not part of this work:** at 01:05 tonight five capture runs from another night job started
   without their own save folder. The capture tool refused them, as it is built to, and this PC's real save is
   byte-for-byte what it was on 3 Dec (only its backup copy was refreshed, identical). Nothing lost, but the
   night jobs share one scratch folder and can step on each other's helper scripts; worth a look in the morning.
