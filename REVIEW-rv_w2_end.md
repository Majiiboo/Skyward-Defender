# Review of w2_end: the end cards, the base receipt, the loss advice (11 Dec 2026)

Branch `review-w2_end` = m487e + the builder's branch (worktree-wf_1e40cc0e-01b-2, afdfc99c) + this review.
**Verdict: good to merge.**

## What I checked myself (not taken from his report)
- **The whole diff against m487e.** battle.gd gains only counting lines in the fight (the receipt adds numbers up and the
  fight never reads them back), the end card and pause sheet changes, and a `last_cause` note in the save next to
  `last_lost`. No reward, price, odds, unlock, enemy, damage or timing changed. goals.gd: Home's goal line after a loss
  now asks the same advice first (only when a cause was saved; old saves fall through to the old line).
- **The fight is identical.** I ran the seeded traces of stages 3 and 12 (two base loadouts each, base allowed to fall,
  60 s each, 8 traces) on m487e's battle.gd and on this branch: identical, line for line.
- **Real taps, phone order (mouse then touch), on a real LOSS card with the base falling** (new smoke block
  `rv_w2_end`): the 1st tap on the gold button only skips the base fall; the 2nd only finishes the show; nothing was
  pressed, no coins, Fuel or stage changed. Then three fast taps on Retry: the stage restarts once and Fuel is spent
  once. The builder's own block already proves the same for a WIN card (tap during the count-up, then a double tap).
- **Reduce motion on a real card**: one 0.09 s fade, finished at once. **Battery saver** takes the same path (code read).
- **Saves**: a fresh save (stage 1), an early save (stage 4, one pad built), a rich save (stage 12, 6000 coins), a poor
  save (0 coins), Today's Mission, Horde, Boss Rush, a planet boss win, a "so close" loss, the pause sheet.
- **Screens**: 480 x 960, 480 x 854 (the tall cards give up the damage list first, the buttons stay on screen) and 864 wide.

## What I changed
- **The advice's gold button now wears the house price button** (TabKit.price_btn, as on every Heroes and Base page):
  the coin sits beside the price. Before, the coin sat alone at the button's far right edge, away from its number.
  Before: `captures_review/rv_w2_end/loss12_070.png`. After: `loss12_fix_070.png`, `early4_070.png`, `w864_loss12_070.png`.
- Smoke block `rv_w2_end` (last in smoke.gd), `tools/dev/rv_w2_end_only.gd` (runs it alone), `tools/dev/rv_w2_end_caps.sh`
  (the review's pictures), and two early-save cases in `tools/dev/w2_end_cap.gd` (fresh1, early4).
- `tools/dev/w2_end_caps.sh`: the output folder can be chosen (OUT=...).

## The look, honestly
Clearly more premium than before. The old card ended an endless run on a red "HORDE OVER", printed mode prizes as a
line of text and told every loser "Level up Rook". Now: the boss who beat you stands large on a cool light, the Horde
ends on "WAVE 2 · NEW BEST", prizes are pictures that count up, the planet's ten stages light one by one, and the loss
names one real, affordable fix with its price. Pictures: `captures_review/rv_w2_end/` (first12, boss10, loss12_fix,
hero12, close10, poor12, horde, rush, daily, repeat8, pause12, fresh1, early4, h854_*, w864_*).

Weak spots I did not change (left for a later pass or for Rudy):
- For the first ~0.3 s of a win, the empty card frame stands before its rows fill in (`first12_018.png`). It is
  ChatGPT's order (card, then title, stars, prizes); on a phone it is a blink, but worth seeing by eye.
- A prize tile's name is cut short on small tiles ("Alloy ..." on Today's Mission, `daily_070.png`). That is the shared
  reward tile (rewards.gd), not this task's file.
- In a short fight the receipt shows several quiet zeros ("0 soaked, 0 mended"), also on a planet-boss win
  (`boss10_080.png`). His question to Rudy below covers it.

## Not checked
- No phone: the feel of the timings, a real finger, frame rate while numbers count up. Nothing played by hand.
- Not seen: promotion, Element Trial, Bounty, weekly Event and Expedition end cards (the modes check plays them to their
  end, nobody has looked at them).
- The fresh-save first win showed three buttons in my picture (`fresh1_070.png`); that part of the card is not this
  task's and unchanged, I did not dig into whether my made-up save counts as a "first win".
- At 864 wide the fight field and its dim stop at the field's right edge (`w864_loss12_070.png`); the same on m487e,
  not this task's.

## Open questions for Rudy (his, still open)
1. A building that did nothing this fight: hide it from the receipt, or keep it drawn quieter (as now)?
2. The Hero Down card shows the planet's boss even when a crowd took him down. Fine, or only on Base Lost?
3. After a loss where the hero fell, the advice now names the hero or weapon, not an empty base pad (the old card always
   said the empty pad first). Fine?
4. Wire Luna's busts into the Boss Rush page as its ladder?
