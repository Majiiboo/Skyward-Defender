# Review: the screens of the fight (builder "fightui")

Every screen was captured at 480x800, 480x960 and 480x1100, at stage 1, stage 33 / 40 and stage 60 with
22 cards taken, a 7-digit score, a boss on the field and 19 kinds of loot on the win card; also
left-handed, and with a pretend camera cut-out (44 px) and gesture bar (34 px). Captures are in the
session scratch folder `fightui/out/` (names below; a8 = before, d / e / f / g = after; 8 / 9 / 11 = the
height; l8 = left-handed; s8 = with the cut-out and gesture bar). Nothing here changes a game rule.

## What was wrong and is fixed

**Win / lose card (all modes)** — `a8_win` → `g8_win`, `g9_win`, `d11_win`, `f8s_win`, `g9_lose`
- On a short phone a lucky boss win ran off the bottom: the buttons could not be reached. The card now
  measures itself. It drops what it can spare (the three star reasons first, then the damage list), sits
  centred, and only if it still does not fit does the part above the buttons scroll. Buttons are always on screen.
- Loot is laid out in centred rows: five big tiles a row, seven small ones when there are more than ten.
- Coins, pilot XP and kills are icon + number chips (kills keeps its small word: there is no kills picture).
  Numbers are grouped: +123,456.
- A lost fight and every trial mode no longer show three empty stars and three red crosses.
- One gold button on every end card: Next stage; after a loss Retry; after a won trial / daily / event Home.
- A long reward line (Daily, Bounty, Milestone, the trial hint) wraps inside the card instead of widening it.
- The damage list: all bars the same length, short numbers (1.8M, 535k), no per-second column.
- Boss Rush with no round cleared left an empty gap; Horde said the wave twice; NEW BEST! was red. Fixed.
- The Expedition card popped in with no motion; it slides in like the others. The dark behind fades in.
- Buttons are 44 px tall (were 40).

**Card pick and evolution pick** — `a8_evo` → `s8_evo`, `d11_evo`, `f8_cards`, `f8_cardinfo`
- A long evolution text (Flak Wall, Guardian Wing) spilled out under its card. The picture now gives way
  to the text (and the text goes one size down if needed); nothing leaves the card.
- The NEW ENEMY card, the streak counter and the boss bar showed through under the title. They are not
  drawn while a pick is open.
- The dark wash covers the whole screen (it stopped below a camera cut-out), fades in, and fades out when
  the card is taken; a Refresh does not blink.
- Refresh buttons are 44 px tall (were 34); the hint and the hold panel moved down to match.
- Card names sit on one line across the three (a MAX / EVOLVE card starts lower, so its picture is a little shorter).

**Supply drop** — `e8_supply`, `d11_supply`: same dark wash and fades; the NEW ENEMY card no longer shows through.

**Pause and Leave** — `a8_pause` → `f8_pause`, `f8_leave`, `d11_pause`
- Centred on any height (it hung from the top), air above the title, the dark fades in.
- "Crystal World · Wave 1 of 13 · 00:04" is two chips (wave, clock). The "Stars" heading and the
  "on track / ..." words are gone: the star says it; only a missed star is spelled out.
- Leave the stage: Stay is the gold button. All buttons 44 px.

**Your cards (the cards button)** — `b8_view` (before: ran off the screen with 22 cards) → `f8_view`, `d11_view`
- Five across, every cell the same size, level as "5 / 5" (gold at its top; the OVERCHARGED line is gone),
  centred, pops in like the pause menu, scrolls inside the box only when there are more than fit.

**HUD** — `a8_hud_late` → `f8_hud_late`, `d11_hud_late`, `l8_hud_late`, `s8_hud_late`
- The card row, the boss bar and the NEW ENEMY card overlapped. They now stack: card row, boss bar(s), card.
  A trial's twist lines move under a boss bar too.
- The score is grouped (1,234,567) and can no longer run into the health bar.
- A card with no picture would leave an empty square in the row: it gets a small diamond. (All 77 cards
  have a picture today; I could not reproduce the empty square.)
- Left-handed: the "AUTO ON / MANUAL" pop text appeared on the wrong side. Fixed.
- **Gesture bar**: the Core Pulse button sits on the core at the very bottom, inside the zone of a phone's
  home swipe. The base now lifts by the phone's bottom inset (0 on a PC, at most 48). NOT checked on a
  real phone: it depends on what Android reports.
- Next stage / Play again: the new stage fades in over 0.3 s instead of snapping.

## Checked, no fault found
- **Dragging the hero**: the finger's movement goes straight into his position in the same frame: no
  smoothing, no rounding to whole pixels, nothing that lags. One thing to know: a bulky hero moves less
  than the finger and a small one more (`_move_mult`, a game rule), so he does not stay exactly under it.
- **Shots** leave from the weapon's muzzle on the moving hero (twins alternate hands).
- Stage brief, NEW ENEMY card, ability / AUTO / speed / pause buttons (tap areas 50 px and up), boss bar
  with a long name, wave pips, streak: nothing clipped at the three heights.

## Not done / not checked
- Nothing was seen on a real phone. The sizes above are a PC window.
- The "x2 · AD" tag on a card is 26 px tall (another builder's feature); the pick closing has a fade of the
  dark, but the cards themselves still vanish at once (that line is in rule code I do not own).
- The win outro prints "STAGE CLEAR" two or three times on top of itself for one frame each (rule code).
- ui_kit.gd untouched. A wish for its owner: `UIKit.num()` writes 12.3k from 10,000; a grouped version
  ("12,345") would let the menus match the fight (battle has its own `_grp` / `_short` for now).

## Taste questions for Rudy
1. The **score** in the top bar: it is shown nowhere else (not on the win card). Remove it, or show it on the end card?
2. Pause: the three star lines are kept (star + sentence). Shorter still: three stars only?
3. End card on a short phone drops the star reasons and the damage list to fit. Right order to drop?
4. After a won Daily / Event / Trial the gold button is **Home**; after any loss it is **Retry**. Agree?
5. Lost fights show no stars at all now. Agree?

## A picture for Luna (only if wanted)
- `icons/ic_kills.png`, 96x96, on black, the style of ic_coin: a small bug with a cross-hair over it.
  It replaces the word KILLS on the end card.
