# Review: one motion file and the reward moments (w1_motion, 10 Dec 2026)

Branch `worktree-wf_3d9e0535-423-4`. Not merged, not pushed, no APK. Built from AUDIT-au_motion.md and the motion
numbers in BRAINSTORM-2026-12-10.md. Display and feel only: no price, reward, unlock, odds or fight rule changed.

Pictures are in `captures_review/w1_motion/` (not in git). Each is a strip of eight small frames of one motion, left
to right in time, taken at 60 pictures a second. `rich_` = tools/dev/save_rich.json, `early_` = a new player's
save, `rich_reduced_` = the game's own Reduce motion switched on. `_before` = the game as it was, `_after` = now.
They are made by a new tool, `tools/dev/w1_motion_cap.gd` (its header says how to run it).

## The short version

- The shared motion helpers now take every time, distance and curve from ONE table at the top of `motion.gd`.
  Counted by the project's own motion lint, in the files of this pass: hand-timed animations 43 to 5 (the five are
  slow background loops kept on purpose), hand-written curves 32 to 2, the old "pop with overshoot" 5 to 0. Pages
  that call the shared helpers move alike from now on; the animations pages wrote for themselves are still theirs
  (list under "What was NOT done").
- A button presses to 0.97 in 0.06 s and comes back in 0.10 s with no bounce. Only real rewards bounce.
- Coins count instead of jumping, on Heroes, Base, Drone, Forge, Store and Quests, without touching those pages.
- The reward card gives its best prize weight by rarity. The unlock moment lands in a tenth of a second and its gold
  button is there at 0.43 s (it was 1.0 s). COLLECT at the end of a pod opening now has a last beat.
- Full pages no longer fade through a dark screen, and forward and Back move in opposite directions.
- Nothing was seen on a phone. Every haptic added here can only be judged there.

## The token set (finding 11)

One block at the top of `motion.gd`, "THE ONE TOKEN SET". These are the reviewer's numbers.

| What | Seconds | Curve |
|---|---|---|
| a button going down | 0.06 | no bounce |
| a button coming back | 0.10 | no bounce |
| a selection, a tint, a fade | 0.15 | entrance |
| a tab changing | 0.18 | entrance |
| a page changing | 0.22 | entrance in, exit out |
| a pop-up or drawer opening | 0.20 | entrance |
| a pop-up or drawer closing | 0.15 | exit |
| an ordinary upgrade, a number counting | 0.35 | entrance |
| a big moment | 0.6 to 1.0 | a scripted show, a tap skips it |
| a reward landing | 0.27 | the one bounce |

Entrances are cubic ease-out, exits quadratic ease-in, anything continuous is sine in-out. A pressed button is 0.97
of its size. A list is staggered 0.025 s an item and the last item never starts later than 0.12 s. A menu entrance
moves 10 units. Reduce motion is one 0.09 s fade and nothing else moves, grows or bounces.

The springs the good parts of the game already used were re-tuned so that each settles in its token's time (the
press was 0.11 / 0.20 s with an overshoot, a page 0.31 s, a count 0.38 s). `tools/dev/motion_unit.gd` checks those
times on every smoke run, so they cannot drift.

Helpers that own the numbers (all in `motion.gd`; a page calls these and writes no number):
`arrive`, `depart`, `fade_to`, `slide_from`, `list_in`, `tween`, `grow_in` (ordinary things), `pop`, `bump` (rewards:
the bounce), `answer` (the one thing a tap changed swells and settles, no bounce), `roll` (a number counts),
`stagger`, `show_step`, `ease_of`, and the table `WEIGHT` (the ladder of weight by rarity).

Moved onto it: `ui_kit.gd` (press, reveal, reveal_under, slide_in, swap_in, pulse, cross_fade, enter, leave,
fly_reward, count_up, close_sheet, fade_rows, sheet head picture, pop_new, dialog close, the gold button's sheen),
`flow.gd`, `moment.gd`, `rewards.gd`, `chest_reveal.gd` (its fades and its last beat), `sheet_drag.gd` (a tapped
close), `motion_fx.gd` (the card glint), `nav_icon.gd` (the press). `tab_pager.gd` and `tab_strip.gd` were already on
the right tokens (tab 0.18 s): they only got their sound hook. No public function of `ui_kit.gd` was renamed or
removed; six were added (`press_drawn`, `pressed_k`, `pressed_scale`, `tap_drawn`, `count_to`, `land`), and
`fly_reward` takes one more optional value (the counter that answers).

Kept long on purpose: the pod opening's own staging (drop, unlock, deal, show-off: the audit calls it already
right), the slow turn of the rays and the picture's bob in the unlock moment, the "ready, tap it" swell, the sheen
that crosses a gold button every few seconds, the floating "+n" of a reward that is not coins (1.0 s).

## Finding by finding

### 2. Coins, levels and prices count
- Pictures: `early_levelup_before.png` (the coin total at the top right reads 810 on the very first frame) and
  `early_levelup_after.png` (it goes 896, 878, 849, 826, 815, 811, 810 over a third of a second),
  `rich_small_store_after.png` (coins fly to the Store's
  wallet, the wallet rolls 16.1k to 16.3k and 300 to 305, and swells as they land).
- One count-up for the whole game: `Motion.roll` (0.35 s). `UIKit.count_up` is now only its old name.
- Heroes, Base, Drone and Forge throw their coin counter away and build a new one on every spend. Their page
  files were not mine to edit, so the shared counter itself now remembers: a total that replaces one still on
  screen with another number starts at the old number and counts to the new one. Every page that uses the standard
  coin or crystal total gets it with no change of its own.
- `Rewards.small` (a routine claim) used to rebuild the whole wallet row on every frame for 0.6 s, 36 rebuilt rows
  while coins flew. It now rolls the wallet that stands there (this was the audit's finding 12).
- Reward tiles: an amount of ten or more counts up from nothing as its tile lands (`rich_card_after.png`: x123,
  x388, x489, x500). Small amounts do not count: "x0, x1, x3" read as a glitch in the first try.
- New helper for the pages: `UIKit.count_to(label, 120)` or `UIKit.count_to(label, 7, "Lv.%s")`.
- NOT done, because the drawing lives in files I do not own (the helper is ready, each is a one-line call):

| Where | File | What still jumps |
|---|---|---|
| Home's three top counters (Fuel, coins, crystals) | hub.gd (about lines 3120-3127 and 3352) | set as text |
| Heroes: the level "Lv.2" and the LEVEL UP price | gear.gd | `early_levelup_after.png`: the coins count, these two still jump |
| Base and Drone: level, stat, price on an upgrade | base_tab.gd, drone_tab.gd | the tab is rebuilt (audit finding 7, deferred) |
| Quests: its wallet | quests.gd `_wallet_to` | still rebuilds its wallet every frame of its own count |

### 4. The reward card gives a rare prize more weight
- Pictures: `rich_card_before.png` and `rich_card_after.png`, `early_card_after.png`; a plain card
  `rich_card_plain_after.png`.
- One ladder of weight by rarity, `Motion.WEIGHT`, read through `Rewards.weight(rarity)` and `Rewards.feel(rarity)`:

| Rarity | Breath before it | Swell as it lands | The card gives | Its colour in the rays | In the hand |
|---|---|---|---|---|---|
| Common, Uncommon | none | none | no | no | a small tick |
| Rare | 0.15 s | 6 % | 1 % | faint | the firm tick |
| Epic | 0.15 s | 10 % | 2 % | strong | the heavy tick |
| Legendary, Mythic | 0.30 s | 14 % | 3 % | full | the heavy tick twice |

- The card now sorts its prizes plain to best, so the best one always lands last (it used to be last "only by
  luck"). Tiles land 60 ms apart (it was 90 ms), each with the reward bounce. Before the best prize there is the
  breath; then it lands bigger, a burst of its colour runs through the rays behind the card, and the whole card
  gives and springs back. Then "TAP TO CONTINUE". A tap before that still lands everything at once.
- The same ladder now drives the phone's tick in the pod opening (a plain card: tick; an Epic shown off: the heavy
  tick; a Legendary: twice).

### 5. The unlock moment arrives on time and firmly
- Pictures: `rich_moment_before.png`, `rich_moment_after.png`, leaving `rich_moment_leave_after.png`, Reduce motion
  `rich_reduced_moment_after.png`.
- Before: the picture grew for 0.45 s, the words came one every 0.12 s, the gold button was fully there at about
  1.0 s and looked disabled while it faded. Now: the page dims in 0.10 s; the picture and its rays land with the
  reward bounce; one ring of light runs out from behind the picture; the phone gives its firm tick; the words and
  the buttons follow 60 ms apart. The gold button is fully there at 0.43 s, "Later" at 0.49 s.
- Leaving takes 0.15 s both ways (it was 0.2 and 0.15 on two different curves).
- The 45 ms frame the audit saw inside its entrance did not show on this PC (17 to 19 ms, see the numbers below).

### 6. Lists arrive with the one stagger
- Pictures: `rich_bar_store_before.png` and `rich_bar_store_after.png` (the Store's rows: all in by frame 11, it was
  frame 20), `rich_sheet_after.png` (a drawer's rows).
- `UIKit.reveal`, `reveal_under`, `fade_rows`, `slide_in`, `swap_in` keep their names and all use `Motion.list_in`
  or its parts: 25 ms a row, the last row no later than 0.12 s after the first, a 10-unit rise. It was 35 ms a row
  with no limit (the twelfth row began at 0.39 s) and, in drawers, 60 ms then 30 ms a row (the last row in at 0.62 s).
- The rows no longer wait a frame to be laid out: each reads its place as its own move begins and rides on top of
  it, so a container can lay it out at any time without the move leaving it out of place.

### 8. The counter answers when coins land
- Pictures: `rich_small_store_after.png` (frame 5: the wallet is swollen as the coins arrive), `rich_small_home_after.png`.
- `UIKit.land(counter)`: the counter swells 8 % with the reward bounce, for the first coin of a stream and every
  third after it, and the phone ticks once for the first. `Rewards.fly` hands the counter over, so every claim in
  the game gets it. On Home the counter that swells is Home's own button (found from outside hub.gd); its NUMBER
  still does not count, see the table under finding 2.
- The flight is on the tokens: out in 0.15 s, home in 0.35 s. Under Reduce motion nothing flies; the total answers.

### 9. Full pages: forward and Back differ, no fade through dark
- Pictures: `rich_flow_campaign_before.png` / `_after.png`, `rich_flow_back_before.png` / `_after.png`,
  `rich_flow_settings_*`, Reduce motion `rich_reduced_flow_campaign_after.png`.
- Before: Home dimmed, two frames of plain navy, the new page faded up; about 0.45 s; the same both ways.
- Now: the screen as it stands is kept as one still picture, the new page is built under it (so the hitch of
  building it stays hidden, as before), then the old picture fades and steps away while the new page fades in and
  comes the other way. Forward: old page to the left, new page from the right. Back: the reverse. The screen is
  never empty, and the new page is fully there about 0.2 s sooner (the 0.13 s the veil took to close is gone).
- Battery saver keeps the navy veil (no picture is read back there). `Flow.SNAPSHOT = false` brings the veil back
  for everyone, should the phone say so.
- The page's sideways step is 24 units, not the 8 to 12 of the brainstorm: with 12 the direction could not be felt
  on a whole page. It is one token (`PAGE_SHIFT`) if you want it smaller.

### 10. Drawn tap targets press and tick
- New in `ui_kit.gd`: `UIKit.press_drawn(who, key, down)`, `pressed_k`, `pressed_scale`, `tap_drawn()`. A page that
  draws its own tap targets calls the first on finger down and up and scales the item by the third. Same times as
  a button.
- Done in my files: the bottom-bar icons now press (0.97 while a finger is down) and give one small tick when a tab
  opens by a touch; check boxes and switches give a tick.
- NOT done (files I do not own; each is three lines with the helper): Campaign stage nodes (stage_map.gd),
  Expedition platforms (run_map.gd), Trophy Wall items (trophy_wall.gd).

### 12. The pod opening's last beat: COLLECT lands
- Pictures: `rich_pod_collect_before.png` / `_after.png`, `early_pod_collect_after.png`.
- Before: a 0.16 s fade. Now: the phone confirms, every prize lifts off the sheet and shrinks away upward one after
  the other, the button and the sheet let go, the layer fades, and the coins stream on to the counter from where
  their tiles went. About a third of a second in all. "Open another" keeps the short fade.

### 13. Where sound and haptic hooks are, and where they are still missing
No new sound was made. Where the table says "named hook", the code now calls `Sfx.play("<name>")` with a name that
has no sound yet: `Sfx.play` does nothing for an unknown name, so it is silent today and the sound pass only has to
add a sound under that name. Haptics all go through `haptic.gd`.

| Place | Sound now | Named hook added | Haptic now | Still missing, and where |
|---|---|---|---|---|
| A drawer opening | none | `sheet_open` | grab / drop on a drag only | a sound |
| A drawer closing | none | `sheet_close` | drop on a drag | a sound |
| Bottom-bar page change | the generic tap | `bar_change` | NEW: a small tick | a sound of its own |
| A full page opening | none | `page_open` | none | a sound; a tick is a question for the phone |
| Back to Home | none | `page_back` | none | a sound |
| A tab strip settling | the tap | `tab_settle` | a tick (was there) | a sound of its own |
| A toast | none | `toast` | none | a sound |
| A number counting, a bar reaching its end | none | none | none | a soft roll; one place to add it: `Motion.roll` |
| Coins landing in a counter | "coin" while they fly | `coin_land` | NEW: one tick | a landing sound |
| A reward tile landing | "coin", pitched up a step | none | NEW: by rarity (the ladder) | a sound by rarity: `Rewards.feel` is the one place |
| The reward card's best prize | "reveal" at the card's start | none | NEW: firm / heavy / heavy twice | a sound at the landing |
| The unlock moment starting | "unlock" | none | none | nothing |
| Its picture landing | none | `moment_land` | NEW: the firm tick | a sound |
| The unlock moment leaving | the button's tap | `moment_close` | the button's | a sound |
| A switch or check box | the generic tap | `toggle` | NEW: a tick | a sound of its own |
| A NEW chip popping in | none | none | none | a sound and a tick; one place: `UIKit.pop_new` |
| Pod: keycard in | "tap" low | none | a 14 ms buzz (was there) | nothing |
| Pod: doors open | "merge" / "claim" | none | the firm tick, through the sound (was there) | nothing |
| Pod: a plain card turned | "coin" | none | NEW: a tick | nothing |
| Pod: an Epic or Legendary shown off | "reveal" (+ "unlock") | none | NEW: heavy / heavy twice | nothing |
| Pod: COLLECT | "claim" earlier, at the summary | `collect` | NEW: the firm tick | a sound |
| A Campaign node or Expedition platform chosen | the generic tap | none | none | stage_map.gd, run_map.gd (not mine): `UIKit.tap_drawn()` |
| A Trophy Wall item | none | none | none | trophy_wall.gd (not mine) |
| A hero level-up on the page | "upgrade" | none | the firm tick, through the sound | a milestone level has nothing extra (gear.gd) |
| Home's counters catching coins | "coin" | `coin_land` | NEW: one tick | nothing |

### 14. The menu probe checks the standard pages again
- `tools/dev/menu_probe.gd` now, on every run: presses Home's FIGHT button and times the squeeze and the release;
  presses every tab of the Heroes strips and checks the pill moved; opens and closes a drawer, a dialog, the reward
  card, the unlock moment and a toast and reports the worst frame of each. A row that finds nothing to measure
  prints "PROBE STALE" and the run ends with exit code 2, so a page makeover can no longer make a check pass by
  disappearing. `MP_ONLY=std` runs only this part, `MP_ONLY=pages` only the full pages.
- It also waits for a page that is still being read from disk before going back (it used to stand on the wrong
  scene and never finish when that happened).
- The audit's stale rows are in `tools/dev/motion_probe.gd`, which is not one of my files. Its "page" row watches
  the navy veil, which no longer moves when pages change, so that row needs pointing at the new picture
  (`Flow._shot`). Its Research-page "15.7 redraws a second at rest" is also untouched (research_page.gd).

## Frame times, before and after (this PC, 60 Hz, tools/dev/menu_probe.gd)

One caution first. Other builds were running Godot on this PC at the same time, and the same code measured twice
gave very different numbers (Back to Home, unchanged code: 83 to 100 ms in one run, 141 to 163 ms in another). So
I ran old and new back to back and give those pairs. Read them as "the same or better", not to the millisecond.

Pop-ups and the standard pages (worst frame of each, ms; 16.7 is one frame):

| | Before | After |
|---|---|---|
| Home FIGHT: frames until it squeezes | 1 | 1 |
| Home FIGHT: frames until at rest after a real-length press | 12 | 9 |
| Heroes strip, each tab: frames until the pill moves | 2 | 2 |
| Heroes strip, worst frame | 17.3 to 17.7 | 17.1 to 17.2 |
| drawer open / close | 17.3 / 17.3 | 17.3 / 17.2 |
| dialog open / close | 20.6 / 18.0 | 17.1 / 17.1 |
| reward card open / close | 17.2 / 17.5 | 17.1 / 17.1 |
| unlock moment open / close | 17.9 / 17.3 | 17.1 / 17.4 |
| toast | 18.2 | 17.1 |

Page changes (worst frame, ms; first time a page is opened, then once it is cached):

| | Before (first / cached) | After (first / cached) |
|---|---|---|
| open Campaign | 140 to 201 / 40 to 47 | 153 to 196 / 40 to 67 |
| open Settings | 19 / 17 to 21 | 18 to 30 / 17 to 18 |
| open Research | 44 to 53 / 23 to 25 | 42 to 53 (142 in one run) / 21 to 27 |
| open Season | 38 to 48 / 30 to 33 | 34 to 45 (73 in one run) / 30 to 33 |
| back to Home | 78 to 100 | 79 to 97 (single frames of 110 to 125 after Campaign in one run, 116 in another) |
| bottom bar: Heroes / Store / Modes / Quests (cached) | 85 / 53 / 84 / 37 | 77 / 54 / 82 / 46 |

(Ranges are over three runs of each. The single high frames, the first Research and Season of one run and Back
from Campaign in another, did not repeat in the other runs: Back from Campaign was 82 to 87 ms three times in the
last one. I read them as this PC being busy but cannot prove it. They are the numbers to watch on the phone.)

The long frame of a full page now falls on the frame of the tap (it used to fall eight frames later, under the
veil); in both cases nothing is moving on screen while it happens. Taking the still picture costs about 2 ms here.
That is the one new cost of this pass and it is NOT measured on a phone, where reading the screen back is slower.

### Tap storm (tools/dev/tap_storm.gd): the task asked for 0 lost taps, and I cannot show 0

The tool does not report 0 on the UNCHANGED game on this PC today, so "still 0" could not be shown. What I can show
is that old and new lose the same taps:

| Section | Unchanged game | With this pass |
|---|---|---|
| BAR when it runs first (35 taps) | 0 lost | 0 lost |
| BAR when it runs after FIRST (35 taps) | 1 lost, both runs (the "centre" row) | 1 lost in 4 runs (the same row); 2 lost in 1 run (one more on the "name" row) |
| SOON (15), FAST (52), SLIDE (72) | not re-run on the old code | 0 lost, both runs |
| INPAGE (45 taps that should press) | 14 lost | 14 lost: the same three buttons every time |
| SWIPE (not in the total) | 2 of 6 turned | 2 and 3 of 6 turned |

- INPAGE: the three buttons are on Store (a 100 x 78 and a 448 x 150 button) and Heroes (an 88 x 88 button). They
  are lost the same way before and after, at every slide distance including a plain tap, so this looks like the test
  picking buttons that sit under something, or a real fault that is already on main. Either way it is not from this
  pass and not in my files; someone should look at it (REVIEW-pn_menus.md reported 0).
- BAR after FIRST: the same one tap is lost on the unchanged game. The one extra lost tap came once in five runs of
  the new code (175 bar taps) against none in two runs of the old (70). That is too few runs to call it either
  way, and other builds were loading the PC throughout; it did not happen again in three more tries. Treat it as
  open, not as cleared.
- In ONE of the new-code runs hub.gd printed an error of its own twice (`_animate_nav_in`, line 1970: Home waits two
  frames after it is built, and the test had already replaced Home by then). It did not show in the other new run
  or in the old one. A full page now changes on the frame of the tap instead of eight frames later, which may make
  that race in the test easier to hit; in play Flow swallows touches for three frames after a change, so a player
  cannot leave Home that fast. hub.gd is not my file: the wait there should check that Home is still in the tree.

## Reduce motion and Battery saver

- Reduce motion (the game's switch, or Android "Remove animations"): every helper is the 0.09 s fade and nothing
  moves, grows, bounces, flies or turns. Seen in `rich_reduced_*_after.png` (card, moment, drawer, pod, pages).
- Battery saver: the helpers show the end state at once, as before; the navy veil is kept for page changes.

## What was NOT done, and why

1. Findings 1 and 7 of the audit (the bottom-bar blink through dark; Base and Drone rebuilding on an upgrade):
   excluded by the task (hub.gd, base_tab.gd, drone_tab.gd). `rich_bar_store_after.png` still shows the dark frame.
2. Home's counters, the Heroes level and price, Base and Drone numbers, the Quests wallet do not count yet (table
   under finding 2): their drawing is in files I do not own.
3. The press and tick for Campaign nodes, Expedition platforms and Trophy Wall items (finding 10): their files.
4. The other old pops, in page files: gear.gd (4), hub.gd (7, most in dead code), star_chart.gd, commander.gd,
   title.gd (1 each). `Motion.pop` replaces each with one line. The audit also asks to delete the dead old-bar code
   in hub.gd (about lines 2490 to 2900).
5. `tools/dev/motion_probe.gd` (not my file): its stale rows, and its "page" row that watches the veil.
6. The 13 named sound hooks are silent: no sound was made (the task said no new sounds).
7. `tools/dev/motion_lint.txt`: I lowered only the rows of my own files. The lint says ten more counts went down in
   other files since it was last written; that is for whoever owns them.

## Not checked and open points

- A phone. Nothing here was seen or felt on one: the haptics, 120 Hz, the cost of the still picture at a page
  change, whether 0.06 / 0.10 s reads as crisp or as too quick under a real thumb.
- Sound by ear.
- Lost taps: not shown to be 0 (see "Tap storm" above). The same taps are lost before and after, plus one extra
  bar tap once in five runs.
- The pod opening was looked at for Epic only (`rich_pod_*`), not Uncommon, Legendary or "Open 10".
- The reward card was looked at with six and with two prizes, not with one prize or more than eight.
- Flow's new page change was looked at for Campaign and Settings; Research, Season, Forge, Expedition, Beacon,
  Trophy Wall, Star Chart and going into a fight use the same code and were only run through the probe.
- A full playthrough by hand.

## Questions for Rudy

1. One press size for every button (0.97), as the brainstorm asks. Before, a small tile went to 0.95 and a
   full-width button only to 0.98. On a full-width gold button 0.97 is a bigger squeeze than you are used to
   (about 13 units narrower while held). Keep one size, or bring the size rule back?
2. The page's sideways step is 24 units (the brainstorm says 8 to 12 for menu entrances). Smaller?
3. Reward tiles: amounts of ten or more count up, smaller ones do not. Right?
4. The best prize of a card: Legendary holds 0.30 s before it lands. Too long for a card you see many times a day?
5. COLLECT now takes about a third of a second to finish instead of a sixth. Worth it?
6. A full page opening and Back have no tick in the hand (only the button's own tap). Want one?

## Asks for Luna

None. Nothing here needs a new painting. (The ring of light behind the unlock picture and the colour burst behind
the reward card are drawn light, like the rays they sit with, not art.)

## Review (independent, 10 Dec; branch review-w1_motion; the full write-up is REVIEW-rv_w1_motion.md)

Verdict: good to merge.

- Read the whole diff against main. The locked files (battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd) are
  untouched; no data table is touched; no helper of ui_kit.gd was renamed or removed (141 on main, the same 141
  here plus 9 new).
- Paid and granted, old code against new code on a test save in a real window (tools/dev/rv_w1_motion_pay.gd:
  quest claims one by one and CLAIM ALL, the daily gift, a level bought with coins; rich save, early save, Reduce
  motion): identical line for line. A pod's COLLECT, a reward card and an unlock moment's gold button, each
  pressed twice: each ran its callback once.
- Frame times (menu_probe) and lost taps (tap_storm) run again, old and new back to back: the same. tap_storm
  loses 15 of 219 on main and the same 15 here; I did not see the extra bar tap or the hub.gd error the builder
  saw once.
- My own before / after strips of every changed motion (rich and early save, 480 and 864 wide, Reduce motion) are
  in captures_review/rv_w1_motion/; each was looked at. Card, moment, page change, COLLECT, the counted coin total
  and the small claim are each clearly better; drawer, toast and the bottom bar look as before.
- One real fault fixed: going into the first fight of a session, the still picture of Home stood frozen for the
  whole load (1.3 s on the PC). Flow now fades it to the navy veil when the next screen is not ready after 0.2 s,
  as main did; quick page changes keep the cross-over.
- Also fixed: under Reduce motion "TAP TO CONTINUE" stood on a reward card before its prizes (the shared helper
  dropped every wait; it keeps it now), and the bright band still swept over gold buttons (off under Reduce motion).
- Added: 9 `rv_w1_motion:` smoke checks; two small tools (rv_w1_motion_pay.gd, rv_w1_motion_wait.gd); the capture
  tool takes an output folder and a "fight" strip.
- Still open, as the builder says: a phone (above all the cost of the still picture at a page change, and the
  haptics), sound by ear, and the 15 taps that main itself loses.
