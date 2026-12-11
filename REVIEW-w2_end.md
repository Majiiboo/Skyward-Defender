# w2_end: the end cards and the base receipt (10-11 Dec 2026)

PREMIUM-PLAN-2026-12-10.md B1 (the base gets a receipt) and B4 (end cards); AUDIT-au_modes.md findings 1, 5, 6 (part),
7 (part), 9; AUDIT-au_depth.md findings 1 and 2. Branch: the w2_end worktree branch (see the report). Looks, motion and
clarity only: no rule, reward, price, unlock, odds, enemy, damage or timing changed.

Pictures: `captures_review/w2_end/` (480 x 960, made-up saves in their own save folder, real fights on AUTO, then
ended by a test hook). Each case has four pictures, taken 100 ms, 300 ms, 600 ms and about 1.2 s after the fight ended
(`<case>_006 / _018 / _036 / _070.png`). Contact sheets: `sheet_a.png` (wins, hero down), `sheet_b.png` (losses,
Horde, Boss Rush), `sheet_d.png` (Today's Mission, Horde, Boss Rush, hero down after the fixes),
`sheet_boss_timeline.png` (the boss win at 100, 300, 600 ms and the end). The "before" pictures are the audit's:
`captures_review/au_modes/end_daily_win.png`, `end_rank.png`, `end_horde.png`, `end_rush.png`, `end_camp_lose.png`.

## What changed, in plain words

### 1. One result moment for every mode (end_card.gd)
- Every end card now ARRIVES in the same order instead of all at once: the fight darkens, the title, the picture (a
  boss), the stars one after the other, the prizes with their numbers counting up, the mode's own progress moving,
  then the buttons last. ChatGPT's timings: a win about 1 second; a first clear about 1.1 s; a planet boss about 1.1 s;
  replaying a stage you already cleared about 0.4 s (so farming is quick); a loss 0.7 s with no bounce at all.
- A TAP FINISHES IT AT ONCE and does NOT press the button under your finger: while the card arrives, an invisible
  layer over the screen takes the tap. Proved in the smoke check with a real tap (as a phone sends it) on the Next
  stage button in the middle of the count-up: everything jumps to its end, the stage does not change, no coin is paid
  again. The next tap on the same spot starts the next stage, once; a double tap is still one step.
- All rewards are paid and saved when the fight ends, before the card is even built (as before). The card only shows
  them. Nothing in end_card.gd can pay or save (the smoke check reads the file to make sure).
- Reduce motion (Settings) and Battery saver: the whole card is one 0.09 s fade, numbers already at their end.
- The base fall (when the hull goes) still plays first; the card's show waits for it.

### 2. The mode's prize as pictures (audit finding 1)
- Today's Mission, Element Trials, Bounties, Horde and Boss Rush milestones: the prize that was a line of text
  ("TODAY'S REWARD: 615 coins + 6 crystals + 3 Suit Patch") is now a row of reward pictures with amounts that count
  up, under one small caption. Picture: `daily_070.png` (before: `end_daily_win.png`).
- The grey "+45 season XP" line is gone from the card; a new Season TIER still gets its gold line.

### 3. The mode's own ladder moving (audit "bigger idea" 1)
- A first Campaign clear: the planet's ten stages as dots, the one just won lighting (`first12_070.png`,
  `boss10_070.png`: all ten lit).
- Today's Mission: its three steps filling. Element Trials: the five steps. An Expedition: its stops.
- Horde: the bar to the next prize ("Next prize: wave 5 ... 1 / 5"). The Weekly Event: its points bar to the next prize.
- Boss Rush: Luna's busts of the bosses this run beat, lighting one after the other (from one boss down).

### 4. The endless modes end on their result, not a red OVER (audit finding 9)
- Horde: the big title is "WAVE 3" (white, gold on a new best with a small NEW BEST under it), then "HORDE · BEST n".
- Boss Rush: "ROUND 1" with the boss that stopped it, large. Tiles that would say "+0" are hidden.
- Pictures: `horde_070.png`, `rush_070.png` (before: `end_horde.png`, `end_rush.png`).

### 5. The loss card: the boss that won, large (Luna's idea)
- A lost fight shows the boss still out (or, if none was out, the planet's own boss, the leader of the family that
  took the base) large under the title, on a soft cool light. The title is a soft warm tone now, not a heavy red.
- Pictures: `loss12_070.png`, `close10_070.png`, `poor12_070.png`, `hero12_070.png`.

### 6. The boss defeat card with Luna's twelve busts
- tools/cut_boss_busts.gd cuts her twelve busts (art_src/bosses) to icons/boss_bust_<id>.png, 256 x 256, black keyed
  away. Nothing redrawn.
- Winning a boss or mini-boss stage shows the defeated boss's bust over the stars, with "Hive Mother defeated" under
  it (`boss10_070.png`).
- A won promotion shows the new rank's insignia large, landing with the one bounce (audit finding 5). Not captured.

### 7. THE BASE RECEIPT (fight_receipt.gd; PREMIUM-PLAN B1)
- Under the damage list, "YOUR BASE": one small picture of each building on the base with ONE number from this fight:
  Shield Generator "soaked", Repair Bay "mended", Med Bay "healed", Hull Plating "blocked", Armory "damage" (what its
  bonus added to the hero's damage), Hangar "drone" (the drone damage its bonus added), Reactor "abilities" (fired),
  Radar "runners" (caught), Refinery "coins" (what its bonus added). A building with nothing to show this fight is
  drawn quieter; on a loss, the one that did least is too.
- The same row is on the pause sheet, for the fight so far (`pause12_070.png`).
- HOW: the fight only gained a few counting lines where it already does these things (the shield taking a hit, the
  after-wave repair and heal, Nanoforge, Trauma Ward, Low Orbit Care, the plating's cut). Nothing reads them back.
- PROOF THE FIGHT IS UNCHANGED: tools/dev/w2_end_traces.sh plays stages 3 and 12, each with two base loadouts, on fixed
  dice, for a minute, printing every 300 frames where the hero is, the bugs, the bolts, kills, damage, shots, hits, and
  (tools/dev/w2_end_trace.gd, new) the shield, the hull and the hero's health summed every frame with the base NOT
  kept whole. Before and after this change: identical, letter for letter (8 traces).

### 8. ONE piece of advice after a loss, from what lost (loss_advice.gd; AUDIT-au_depth finding 2)
- Before: "Level up Rook" whatever happened. Now the card reads the cause:
  - the boss was nearly beaten (under 15%): "So close. Try again." (Retry is the gold button)
  - the boss was still nearly full (over 70%): the weapon ("Boss too tough · Weapon Lv.4")
  - the hull fell: an empty pad first ("Base fell · build a Hull Plating"), else the cheapest level of a defence
    building on the base ("Base fell · Repair Bay Lv.4"), then the weapon, then the hero
  - the hero fell AFTER being worn down over waves (he ended a wave under 70%): the Med Bay ("Worn down · Med Bay Lv.3");
    a hero who fell inside one wave is not helped by a heal after the wave, so then his level, then the weapon
  - nothing he can pay for: a loadout change only if he has one (a defence building he owns but did not field; another
    hero), else "Try again."
- Only advice he can pay for now, checked with the same rule its page uses. The gold button shows the price with the
  coin and opens that very place (the Heroes page, or the Base tab on that pod).
- Home's goal line says the same thing after a loss (goals.gd already had an "after a loss" branch; it now asks
  LossAdvice first). "So close" is not a goal, so Home then goes on as before.

## Files
New: end_card.gd, fight_receipt.gd, loss_advice.gd, tools/cut_boss_busts.gd, icons/boss_bust_*.png (12),
tools/dev/w2_end_trace.gd, w2_end_traces.sh, w2_end_cap.gd, w2_end_caps.sh, w2_end_only.gd.
Changed: battle.gd (the end card, the pause sheet, the counting lines listed above, `_dbg_ec` test hook), goals.gd (one
branch), tools/dev/smoke.gd (the w2_end block, last), tools/dev/modes_check.gd and base_fall_modes.gd (the Horde and
Boss Rush titles they expect).

## Checked
- SMOKE OK; the w2_end block: the receipt's arithmetic, ten loss-advice cases, Home's echo, a real end card with a real
  tap mid-show (finishes, presses nothing, pays nothing), the next tap starts the next stage once, Reduce motion is one
  fade, the timings, all twelve busts cut, the new files never pay or save.
- MODES OK: 78 of 78 (the Horde case now expects "WAVE n", with NEW BEST only on a new best).
- The seeded traces (stages 3 and 12): identical before and after.
- Pictures of every case listed above, at four moments of the show.

## NOT checked
- No phone: the feel of the timings, the tap-to-finish with a real finger, frame rate during the count-up.
- A promotion card, an Element Trial card, a Bounty card, a Weekly Event card and an Expedition card were not
  captured (built and covered by the modes check's fights, not looked at).
- The receipt's numbers in a long, late fight (the captures are 15-25 s fights, so most numbers are small). The trace
  at stage 12 shows them working (soaked 21, blocked 8, runners 6, armory +106 damage in one minute).
- Sound: nothing new.

## Open questions for Rudy
1. Should a building with "0" this fight be hidden from the receipt instead of drawn quieter?
2. The Hero Down card shows the planet's boss too (the family that won). Fine, or only on a base loss?
3. Today's Mission card is the tallest; on a phone shorter than 960 it drops the star reasons first. Want it shorter
   (for example no damage list on mode cards)?
4. Boss Rush's mode PAGE could use the same busts as its ladder (audit finding 8): not wired here (that page is
   another builder's file tonight). The busts are ready: EndCard.bust_tex(id).

## For Luna
- Nothing missing: all twelve boss busts exist and are used. (Orbit and Blaze are heroes; their busts are hero
  portraits, not boss art: the result card never needs them.)
