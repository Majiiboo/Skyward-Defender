# rv_ectrim: the review of the trimmed end cards (11 Dec 2026, night)

The builder's pass (REVIEW-ectrim.md, branch worktree-wf_cbae0ce4-c45-1) gives the end card three sizes: a short card
for a repeat win, a card with the fight's numbers folded behind one quiet "Fight details" row for an ordinary win, and
the fuller card for a first clear and a planet boss. I read the whole change, tried to break it, fixed what I found and
looked at every picture as a player.

**Verdict: good to merge** (branch `review-ectrim` = m488b + the builder's branch + my fix).

## What I found

### Fixed: an opened "Fight details" could push the buttons off a short phone
The fold had no ceiling. Opening it adds up to about 200 px (five damage rows and four building pictures). On a short
phone (or one with a notch and a gesture bar, which take room from the game) a fuller ordinary win, opened, became
taller than the screen: measured at 480 x 720, the card's bottom went to 717 of 720 with nothing to spare, and one more
line on the card (a pilot level-up, a gift) would have pushed Home and Play again under the screen edge, where nobody
can tap them.

Now the rows inside the fold sit in their own small list. It is as tall as the rows when there is room (every phone we
capture: nothing changes there); when there is not, it is cut to what fits and the rows scroll inside it, so the card
always ends 12 px above the bottom with every button on the screen. Picture: `probe_fixed_open_680.png` (480 x 680,
the fullest details: the base pictures scroll under the damage rows; the buttons stay).

### Fixed (small): a quick second tap on the row while the card was still sliding
Open and close each start a short slide. A second tap during the first slide started a second slide on top of the first
one; both ran to their end, and the card could land a frame or two late. Now the new tap stops the old slide where it is
and takes over.

### Checked and fine
- **Pays once.** Every reward is paid and saved by `_end_run` before the card exists; the new code only reads the stars
  the stage had before (`_ec_stars_was`, read, never written). Opening, closing, double-tapping: the save is unchanged
  (coins, unlocked stage, stars), tested.
- **Tap to finish.** While the card is arriving, a see-through catcher over the screen takes the tap and only finishes
  the show; the row ignores a press until the show is over. Tested with a real phone tap.
- **Double taps.** A quick double tap on "Fight details" (0.1 s apart, the card still moving) presses no other button
  (Next stage, Play again, Home, Auto next were all watched). Once opened, the spot where the row was holds no other
  button, so a late second tap cannot hit "Next stage". The main buttons themselves are unchanged from w2_end (its
  review tested their double taps).
- **Reduce motion.** The fold opens and closes at once: no slide, no fade, the card straight in its place. A repeat card
  under Reduce motion is the one short fade (0.09 s). Tested.
- **Fight behaviour.** Seeded fight traces (tools/dev/rv_fight_trace.gd) on stages 3 and 12: identical, letter for
  letter, between m488b and this branch.
- **Looks** (every picture at 480 x 960 and 480 x 854): the repeat card is short and calm; the "Fight details" row is
  quiet (small grey words, hairlines, a chevron); the receipt no longer lists "0 soaked / 0 mended"; first clear, boss
  and losses keep their full story; the dots read as a quiet "where you are".

## Smaller things I left (for Rudy, not blocking)
1. A repeat win where this fight earned fewer stars (say one) shows one lit star and no goals that say why. The map
   keeps the three. I think that is right for a farm card, but it reads a little odd.
2. On a phone too short for the opened details, the list cuts through the base pictures at its lower edge (no soft fade
   there). Only on very short screens; scroll to see them.
3. The builder's questions stand: a planet boss farmed at three stars gets the short card (no boss picture); its title
   stays AREA COMPLETE; the ordinary card keeps its three goals.

## Pictures
`captures_review/rv_ectrim/`: `before_*` and `after_*` (the builder's, before and after his pass), `rv_*` (this branch,
the same cases: normal8 = ordinary win, repeat8, first12, boss10, boss10r, hero12 = hero down, loss12 = base lost, and
normal8_open = the details opened), at 960 and 854. **`rv_compare_sheet.png`**: before / after, both heights, six cases.
`probe_open_720.png` (the fold before the fix, nearly off the screen) and `probe_fixed_open_680.png` (after).

## Checks
- SMOKE OK, 0 failures; the new `rv_ectrim` block runs last (tools/dev/rv_ectrim_only.gd runs it alone with the
  builder's block).
- MODES OK: 78 of 78 (tools/dev/modes_check.gd, alone).
- tools/dev/rv_ectrim_probe.gd: the fullest ordinary win opened on the screen size of the override (prints where the
  card and the lowest button end).

## NOT checked
- No phone, no real finger: the feel of the fold, the scroll inside it on a short phone.
- Mode win cards (Mission, Trial, Bounty, Event, Expedition, Promotion) not captured; they fold like an ordinary win.
