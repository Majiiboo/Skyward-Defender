# Visual check: the fight's end screens, pause and card picks (v_fight, 2026-12-03)

Third checking round of the night: what the player SEES. I captured each page on a normal phone (480x960)
and a short one (480x800), looked at every picture, fixed what was clearly wrong in battle.gd and captured
again. Pictures are in `captures_review/v_fight/` (not in git).

## What I looked at
- Win, first clear (stage 27) and win, replay (stage 26): `win_first_960`, `win_first_800`, `win_replay_960`.
- Loss, HERO DOWN and BASE LOST, with the gold Ascend button: `lose_hero_960/800`, `lose_base_960`.
- Pause menu: `pause_960/800`. Leave pop-up, Campaign: `leave_960/800`. Leave pop-up, Expedition: `run_leave_960`.
- Expedition loss (LIFE LOST): `run_lose_960`.
- Card pick: normal `cards_960`; first evolution alone `evo_lone_960`; evolution among two cards `evo_mix_960/800`.
- Bounty won and failed: `bounty_win_960`, `bounty_lose_960`.

Everything fits on both phone sizes: nothing cut off, nothing off screen, one gold button a card, Oxanium titles,
Inter text, glass cards over the dimmed fight.

## Fixes
1. **The loss card said the same thing twice.** Gold line "Ascend Rook, then try again." sat right above the gold
   button "Ascend Rook". Now, when that button is there, the line gives the short fight tip instead
   ("Keep moving: dodge their shots." after HERO DOWN, "Catch the low enemies first." after BASE LOST).
   With no upgrade to pay for, nothing changes (the line still names the upgrade or gives a tip).
   Before: `lose_hero_960`, `lose_base_960`. After: `after_lose_hero_960/800`, `after_lose_base_960/800`.
2. **LIFE LOST never said how many lives were left.** The Leave pop-up says "It costs a life", but the card
   after a lost Expedition fight did not say what remains. It now has one small red line: "2 lives left".
   Before: `run_lose_960`. After: `after_run_lose_960/800`.
3. **Bounty reward line.** It read "BOUNTY REWARD: 12 crystals + 2 Arc Charge" and then "3 Scrap Barrel" on the
   next line with no "+", and said BOUNTY a third time (title, line above, reward). Now "REWARD: 12 crystals +
   2 Arc Charge / + 3 Scrap Barrel", the same as Today's Mission.
   Before: `bounty_win_960`. After: `after_bounty_win_960/800`.

## For Luna
Nothing on these pages looked wrong. The card emblems, the evolution emblem (Storm Volley), the loot icons
(parts, Arc Charge) and the stat-chip icons all read well at their size.

## Seen, left alone (your call or another area)
- The evolution card is tight: Storm Volley's two number lines wrap ("A fan of 11 bolts every / 6 s") and end
  about 10 px above the card's bottom. It fits; shorter stat wording in cards.gd would make it airier.
- The test save (a stage 27 save without Sparks) shows "SPARKS JOINS YOU" on a replay win: that is the old-save
  hand-over of the free hero (Heroes.boss_gift), correct, but a new player would only see it on stage 10.
- Pause menu: the twist line and the two modifier lines are three colours in a row (gold, green, red). Readable,
  but busy; left as is.

## Not checked
- The crash-resume ask on Home: it lives in hub.gd, not battle.gd.
- Elite, Horde, Boss Rush, Today's Mission, event and trial end cards; AREA COMPLETE with a boss trophy;
  EXPEDITION OVER / EXPEDITION WON; a card pick with the "x2 · AD" offer or the ad refresh.
- Motion (the pictures are taken after the animations settle); a real phone; sound.
