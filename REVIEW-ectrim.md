# ectrim: the end cards trimmed (11 Dec 2026, night)

ChatGPT played the new end cards as a demanding player and found them "the part that still feels most cheap because
they expose too much bookkeeping at once". A card should answer three things only: what happened, what I got, what I do
next. This pass trims the cards to that. Looks only: no reward, price, rule, unlock or fight behaviour changed; every
reward is still paid once, when the fight ends, before the card is built.

Pictures: `captures_review/ectrim/` (480 x 960 and 480 x 854, real fights on AUTO with made-up saves in their own save
folder). `before_<height>_<case>_070.png` and `after_<height>_<case>_070.png` (the card once its show is over;
`_018` = 300 ms into the show). **`compare_sheet.png`** = the comparison: six columns (ordinary win, repeat win, first
clear, planet boss, hero down, base lost), four rows (before 960, after 960, before 854, after 854).
**`details_open_sheet.png`** = the ordinary win with "Fight details" closed and opened, at both heights.
Also `boss10r` (a planet boss beaten again, two stars before: it keeps the full card).

## What changed, in plain words

### 1. The base receipt shows only buildings that did something
- "0 soaked", "0 mended" rows are gone. A building appears only if it really did something this fight.
- If none did anything: a win has no "YOUR BASE" section at all (see the planet boss card); a loss shows no receipt and
  keeps its advice line and gold button exactly as before.
- The pause sheet's receipt is unchanged (not an end card).

### 2. A repeat win is a short card
- A stage that already had three stars, won again with nothing new (no trophy, no level up, no new hero): title,
  the stage line, the three stars, the prize tiles, Next stage, the Auto next tick, Play again and Home. Nothing else:
  no goals list, no damage split, no receipt, no boss picture, no "planet cleared" lines.
- Its show is the quick one (about 0.4 s, as ChatGPT set it). A planet boss farmed at three stars counts as a repeat too
  (short card, quick show). If one of those wins brings something new (a pilot level, a trophy), it is not a repeat.

### 3. An ordinary win folds its details
- A win that is not a first clear and not a planet boss (a stage replayed with fewer than three stars, a mini-boss
  stage replayed, a mode win): the damage split and the base receipt sit behind ONE quiet row, "Fight details" with a
  small chevron and a hairline each side, closed by default.
- A tap opens it in place: the rows fade in under it and the card grows downward; if the phone has no room below, the
  card rises just enough (the hero's win pose rides up with it, or fades aside if he would meet the top bar). A second
  tap closes it and the card goes back exactly where it was. A tap while the card is still arriving only finishes the
  show (it does not open the row), as for every other button on the card.
- The three star goals stay on the ordinary card (they say how to earn the missing stars).

### 4. First clear and planet boss keep the fuller card
- Goals, damage split and receipt shown (the receipt filtered as in 1).

### 5. Progress dots are quiet
- The planet's ten stages (and the other modes' step dots) are small now (about 9 px instead of 22), on a faint track,
  in a softened tone of their colour; the one just won has a thin ring. They say where you are without competing with
  the title and the prizes.

### 6. Losses: same structure
- Title, the boss, prizes, damage, the receipt (only buildings that did something), "Reached wave", the one piece of
  advice and its gold button, Retry, Home: unchanged apart from rule 1.

## How
- battle.gd `_show_end`: three card sizes chosen by `_ec_repeat` (three stars before this fight, nothing new) and
  `_ec_full` (first clear or planet boss). The stars a stage had before the fight are read once, where the fight's
  end already reads them (`_ec_stars_was`; only read, never written). `_ec_kind` gives a repeat the quick show.
- `_ec_details` builds the fold; `_ec_refit` keeps the card on the screen when it opens or closes.
- `_receipt_view(..., busy_only)`: the end card asks only for buildings with a number above 0.
- end_card.gd `EndCard.pips`: smaller, quieter dots.

## Checked
- SMOKE OK (the new `ectrim` block runs last): a three-star stage gives the short card (no goals, damage, receipt,
  details; quick show; pays nothing more); a one-star stage folds the details closed; a real phone tap mid-show only
  finishes the show; a tap opens them (the card grows and stays on the screen), a second closes them (card back in place);
  opening and closing pays nothing; a first clear keeps the damage and shows only the building that did something; a
  loss keeps its advice and shows no receipt when the base did nothing; the dots are small.
- MODES OK: 78 of 78.
- The seeded fight traces (tools/dev/rv_fight_trace.gd) on stages 3 and 12: identical before and after, letter for
  letter.
- Pictures of every case above at 480 x 960 and 480 x 854.

## NOT checked
- No phone, no real finger: the feel of the fold opening, the quick repeat show.
- Not captured: Today's Mission, Element Trial, Bounty, Event and Expedition win cards (they now fold their details too:
  they are "ordinary" wins). Promotion card not captured.
- A very tall card that already scrolls on a short phone: the fold opens inside the scroll (code read, not seen).

## Open questions for Rudy
1. A planet boss farmed again at three stars now gets the short card (no boss picture). Keep, or always show the boss?
2. A repeat win on a boss stage still says "AREA COMPLETE" as its title (unchanged). Want "STAGE CLEARED" there?
3. Should the ordinary card also drop its three star goals (they are already ticked when all three stars are earned)?
