# Modes sweep (2026-12-02): Expedition, Horde, Trials, Quests, Campaign

Part of the "go over the game, make sure everything works" sweep. My area: the Modes page, the Expedition
(runs, its map, its cards), Horde, Boss Rush, Promotion and Trials, the weekly event, bounties, the Campaign
trail, Quests, Patrol and the Collection. Seven claimed bugs were checked one by one: all seven were real and
are fixed. Four open items were looked at: three built, one was already done.

Pictures (not committed, in `captures_review/sweep_modes/`): `modes00000044.png` (Modes page),
`over00000029.png` (Expedition beaten screen), `collect00000039.png` (its prize card), `wings00000049.png`
(the map with four lives and a fight that was left), `bonus00000049.png` (the daily bonus card),
`qtab000000049.png` / `qtab100000049.png` / `qtab400000049.png` (Quests: Daily, Career, Collection),
`camp00000059.png` (Campaign trail), `tabs_zoom.png` and `subtabs_zoom.png` (the sub-tab problem below).

## 1. Bugs fixed

1. **Leaving an Expedition fight stranded the run.**
   Before: hop onto a fight, then Pause > Home > Leave (or the phone kills the game). Back on the map the hero
   stood where he was, but every hop said "debris" or "hop to a stepping stone first" and Retreat did nothing.
   The only ways out were Abandon (the attempt lost, locked for 8 hours) or waiting out the 24-hour clock.
   After: when the Expedition opens it sees the fight that never finished and puts him back where he stood
   before he landed. No life is lost (the fight wrote nothing), a short line says "Fight not finished · Land
   there again to restart it", and tapping the platform starts the same fight again. If he got there by a
   slipstream, the launcher throws him straight back into it, as a launcher always does.

2. **Horde with too little power broke the next Campaign stage.**
   Before: START with too little power said "Not enough power", but a "Horde" note stayed in the save; the next
   PLAY on Home or on a Campaign stage started a Horde climb instead (and charged the stage's power for it).
   After: the note is written only once the fight is paid for, as Today's Mission, Boss Rush and the event do.

3. **Spare Wings was thrown away when he still had all three lives.**
   Before: 3 lives + the Spare Wings card = 4, but the next lost fight left 2. The card only worked after a loss.
   After: 4 lives (four gold wings on the map, "Lives 4 / 4"); a loss leaves 3.

4. **A quick double tap on a station took it twice.**
   Before: on a Supply cache, Healing station, Field works or Signal beacon, a second tap on the gold button
   while the sheet slid away paid again (double coins) and moved him a second row on without playing it. Near
   the top it could put him on the boss row without the boss fight, and the board got stuck.
   After: a station is taken once (the save checks he still stands on it before anything is paid), and a
   closing sheet ignores taps.

5. **A slipstream onto an Enraged pack fought it as a plain fight.**
   Before: the red platform was fought with the normal crowd and paid a plain card.
   After: it is an Enraged pack whichever way he arrives (more enemies, a better card).

6. **An element trial kept the trial's hero on duty for everything after.**
   Before: Rook on duty, play the Ice trial: Frost is put on duty for it and stays there. The next Campaign
   stage was flown with Frost, maybe far under-levelled, without the player choosing him.
   After: the trial borrows the hero. Opening Modes, the Campaign or the Expedition puts the hero from before
   back on duty. A hero the player picked himself after the trial stays. **Home needs one line from the lead**
   (section 5) so that PLAY on Home straight after a trial also uses the right hero.

7. **The "attempt over" screen gave the wrong wait.**
   Before: it always said "Expedition 3 opens in 24 h" or "Locked for 8 h, then a new roll", even when the
   attempt had ended hours ago (a run that timed out while he was away could already be open), and even when
   the next expedition was really waiting for a campaign stage.
   After: the real time left ("Expedition 3 opens in 4 h"), "Expedition 3 opens after stage 23" when the
   campaign is the gate, "Expedition 3 is open" or "Ready to try again" when the wait is over.

## 2. Built

1. **Campaign stage plates: already done.** The menu pass of 2026-12-02 gave them quiet depth (the stage to
   play is a lit gold plate, cleared stages a calm chip edged in cyan, boss plates in their colour; all with a
   soft shadow, light from the top and a lit top edge). Seen in `camp00000059.png`. I only removed two unused
   leftovers of the old flat plates.
2. **Quests hints where they belong.** The Collection hint now shows when the Collection tab is opened (it
   showed on the Daily tab), and the Hero contracts hint when Career > Heroes is opened, where the contracts
   are. The Daily tab shows neither. One hint at a time, each once, as before.
3. **Claims in the Rewards family.**
   - Quests: every claim (daily, milestones, endless, hero quests, contracts, trophies, Collection) now pays
     out the family's small way: coins and crystals fly to the wallet, which counts up; anything else (pilot
     XP, shards, a Keycard) pops up beside the button as its picture and "+n". It was a gold line of text.
   - The daily bonus is now a reward card ("Daily bonus", the tiles, tap to close). Before, the Keycard that
     the third claim pays was never shown at all, and the all-done prize was folded into the last claim.
   - Expedition: COLLECT now shows the prize as a reward card ("Expedition prize", the tiles), over the ladder.
   - Patrol: its Collect button lives in Home (hub.gd), not my file: one line for the lead (section 5).
4. **Modes icons.** The Expedition wore Promotion's rank chevron. It now shows the purple planet that its
   unlock announcement and its "Next up" card already use. No new art.

## 3. Rejected

None of the seven claims. All were real.

## 4. Checks

- Smoke: SMOKE OK, with new checks for every fix (a left fight, the Horde order, Spare Wings, a station taken
  once, the slipstream onto an Enraged pack, the trial hero coming back, the wait text, the Expedition picture,
  the Rewards family calls, the Quests hints). A few older checks were taught that a station is now taken only
  when he stands on it (they used to take one he had never landed on).
- The long check, the cases this touches: expedition (a whole run, 3 stages, 11 fights), horde,
  etrial_frost_0 and normal_01: 4 of 4 pass.

## 5. For the lead (files that are not mine)

1. `hub.gd` `_ready`: after `var ps := Progress.read()` add `Promotion.etrial_restore(ps)` (the
   `Progress.write(ps)` a few lines down already saves it). Then PLAY on Home right after a trial uses the hero
   from before.
2. `hub.gd` Patrol Collect (the `claim.pressed` handler, about line 2113): replace
   `_patrol_toast("+ " + Progress.reward_text(g))` with
   `Rewards.card(self, "Patrol", g, {"save": s, "pic": load("res://icons/patrol.png")})`.
   `_patrol_toast` is then unused.
3. `ui_kit.gd` `sub_tabs` (a problem I found, not on the list): the light pill under the chosen sub-tab is drawn
   from the buttons' sizes before the row has laid them out, and nothing draws it again. On the Campaign page
   the "Standard" pill sits small at the left beside its word (`tabs_zoom.png`), and in Quests > Career the
   chosen "Milestones" has no pill at all (`subtabs_zoom.png`). Fix: in the loop that makes the buttons add
   `b.resized.connect(row.queue_redraw)`. I tried that line in a capture (then took it out again, the file is
   not mine): both rows come out right (`subtabs_fix_zoom.png`).

## 6. Not checked

- Nothing on a phone. No sound heard (the claims now use the family's soft tick, not the old "claim" sound).
- The left-fight fix was checked with the save logic and a picture made from a test save. The real path
  (Pause > Home > Leave, then open the Expedition) was not played by hand.
- The double tap was checked in the save logic, not with a real finger on a phone.
- The Horde fix was checked by reading the code and a smoke check of its order, not by pressing START with
  too little power.
- Quests: the claim flights were not watched moving, only the bonus card as a still. A "Claim all" of eight
  daily quests now flies about as many coins per quest as a single claim does (it used to fly fewer while
  claiming all); not watched on a slow phone.
- The full long check (71 cases) was not run, only the four cases above.

## 7. For Rudy to decide

1. Leaving an Expedition fight is now free: you start the same fight over, like leaving a Campaign stage. That
   also means a fight that goes badly can be left and tried again without losing a life. Should leaving cost a
   life? (One change in the fight's Leave button; the pop-up would then say so.)
2. The Expedition's picture on Modes is the purple planet. If you would rather have one of Luna's Expedition
   pictures (the fight emblem, the boss platform), it is one word (`modes.gd EXPEDITION_PIC`).

## 8. Fixed after review (2026-12-03)

A review of this sweep found two real problems. Both are fixed as far as my files go; each needs a few lines in
a file that is not mine (below, for the lead).

1. **Leaving an Expedition fight made lives free.** The fix in section 1 put a left fight back with no cost, so a
   fight going badly could be left from pause and tried again fresh: "three lives" never came into play.
   Now: `Runs.leave_fight(run)` counts a deliberate Leave as a lost fight (one life, as losing it), and
   `Runs.unland` only meets a fight the game died in, which stays free. `Runs.LEAVE_COSTS` (true) is the switch if
   Rudy wants leaving free again (section 7, question 1). **Needs battle.gd** (lead):
   - `_confirm_leave`, the `go.pressed` handler, before `UIKit.go(...)`:
     `if run_mode and not game_over and not stage_cleared:` then
     `var d := _read_save()`, `var r: Dictionary = d.get("run", _run)`, `if Runs.leave_fight(r): _write_save({"run": r})`.
   - Same function: when `run_mode and Runs.LEAVE_COSTS`, title "LEAVE THE FIGHT?" and the line
     "It costs a life." instead of "You will restart it from wave 1.".
   Until that lands, leaving is still free (as before this review).
2. **A trial's borrowed hero came back over the player's own choice.** Nothing dropped the note when he picked a
   hero himself, so keeping Frost after an Ice trial and flying him from Home could end with Rook silently back
   on duty the next time Modes opened. Now: `Promotion.etrial_keep(save)` drops the note; Quests' hero Go calls it.
   **Needs, from the lead** (one line each, `Promotion.etrial_keep(data)` before the save is written):
   - `gear.gd` `_select_hero` (a hero picked in the hero list);
   - `gear.gd` after `Heroes.unlock(...)` succeeds (a bought hero is put on duty);
   - `loadouts.gd` `apply`, where the kit's hero is put on duty;
   - and section 5 item 1 (`Promotion.etrial_restore(ps)` in `hub.gd _ready`), so Home's PLAY and the other pages
     agree straight after a trial.
- Smoke: SMOKE OK, with new checks (a left fight costs one life once, a station costs nothing, a chosen hero is
  never swapped back, Quests calls `etrial_keep`). The new life check was seen to fail when broken on purpose.
- Not checked: the Leave button itself (its lines are the lead's), nothing on a phone, no long check run.
