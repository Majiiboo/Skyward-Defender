# Review of w1_motion (one motion file and the reward moments), 10 Dec 2026

Branch: `review-w1_motion` (main + the builder's `worktree-wf_3d9e0535-423-4` + my fixes).
Second pair of eyes on REVIEW-w1_motion.md. Plain summary first, details after.

## Verdict: good to merge

- Nothing a player pays or gets changed. Proven two ways (below).
- The locked files (battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd) are untouched: the diff against main
  names none of them.
- No shared helper of ui_kit.gd was renamed or removed (141 functions on main, the same 141 here plus 9 new ones;
  four helpers only had an unused argument marked as unused). A smoke check now holds this.
- One real fault found and fixed: the first fight of a session left a frozen picture of Home on screen for over a
  second (fix 0 below).
- SMOKE OK (0 failures), with 9 new `rv_w1_motion:` checks at the end of tools/dev/smoke.gd.
- MODES OK: 78 of 78 (run alone, on the final code).
- Frame times and lost taps are the same before and after on this PC (tables below).
- Nothing was seen on a phone, and nothing was heard.

## What I checked and how

### 1. Prices, rewards, unlocks, odds, rules

- The diff touches no data file: only chest_reveal.gd, flow.gd, moment.gd, motion.gd, motion_fx.gd, nav_icon.gd,
  rewards.gd, sheet_drag.gd, tab_pager.gd, tab_strip.gd, ui_kit.gd, and tools. I read every line of it. The
  changes in rewards.gd and chest_reveal.gd are in how a prize is SHOWN (order on the card, timing, the count);
  the grant is made by the caller before the picture, as before.
- Exercised on a test save, old code against new code, same starting save (new tool
  `tools/dev/rv_w1_motion_pay.gd`, in a real window so the animated paths run):
  - Quests: five daily tasks made ready, one claimed, a second claimed while the first still counts, then CLAIM ALL;
  - Store: today's daily gift;
  - Heroes: one level bought with coins (early save: 90 coins, the same);
  - a pod's COLLECT pressed twice and Back pressed on top, a reward card closed twice, an unlock moment's gold
    button pressed twice: each callback ran exactly once, and each layer was gone afterwards.
  Coins, crystals, Fuel, pilot XP, materials, parts, heroes, weapons, daily and weekly state after every step:
  identical line for line, on the rich save, on an early save (900 coins), and with Reduce motion on.
  Not exercised: a pod bought with crystals (the Store's test hook opened nothing on either code; the pod's reward
  is rolled and granted in store.gd, which this branch does not touch).

### 2. Speed and lost taps (this PC, 60 Hz, old and new run back to back, nothing else of mine running)

| What (tools/dev/menu_probe.gd, worst frame in ms) | Before | After |
|---|---|---|
| Drawer open / close | 17.3 / 17.2 | 17.3 / 17.1 |
| Dialog open / close | 17.1 / 17.2 | 17.0 / 17.1 |
| Reward card open / close | 17.2 / 17.3 | 17.1 / 17.0 |
| Unlock moment open / close | 17.3 / 17.1 | 17.1 / 17.3 |
| Toast | 17.0 | 17.0 |
| FIGHT press: squeezes after / at rest after release | 1 frame / 12 frames | 1 frame / 9 frames |
| Bottom tabs, round 2 (Heroes, Store, Modes, Quests) | 77, 54, 83, 41 | 75, 54, 84, 40 |
| Open Campaign (first / cached) | 146 / 41 | 152 / 40 |
| Open Settings | 17 / 17 | 17 / 17 |
| Open Research (first / cached) | 42 / 23 | 41 / 22 |
| Open Season (first / cached) | 37 / 33 | 38 / 33 |
| Back to Home (8 times) | 86 to 97 | 85 to 92 |

The long frame of a page change now falls on the first frame, under the still picture of the old page, where
nothing moves; before it fell eight frames in, under the dark veil. Nothing got slower.

Tap storm (tools/dev/tap_storm.gd, 219 taps): 15 lost before, the same 15 lost after (1 bar tap "at its centre"
when BAR runs after FIRST; 14 in-page taps on the same three buttons: Store 100 x 78 and 448 x 150, Heroes
88 x 88). SOON, FAST, SLIDE: 0 lost on both. So this pass loses no tap that main does not lose. I did NOT see the
builder's "one extra bar tap", nor the hub.gd error he saw once. The 15 are already on main and outside this
task's files: see "For Rudy". Run a third time after my Flow fix: the same 15, and the page rows of the probe
unchanged (Campaign 40, Settings 17, Research 22, Season 33, back to Home 79 to 83).

### 3. Pictures (captures_review/rv_w1_motion/, 144 strips, my own runs)

Taken with the builder's strip tool pointed at my folder (`WC_OUT`), on main's code ("before") and on this branch
("after"): rich save and early save at 480 wide, rich save at 864 wide, Reduce motion on both saves. Each strip is
eight frames of one motion. What I looked at and what I saw:

| Motion | Before | After | Verdict |
|---|---|---|---|
| Reward card, six prizes | `rich_card_before.png` | `rich_card_after.png`, `rich_card_after_w864.png` | Clearly better: prizes in order plain to best, amounts count up, the Hero Core lands last, bigger, with a burst of its colour. Nothing cut off at either width. |
| Reward card, two plain prizes | `early_card_plain_before.png` | `early_card_plain_after.png` | Better: quicker, the coins count; no false drama for plain prizes. |
| Unlock moment | `rich_moment_before.png` | `rich_moment_after.png`, `rich_moment_after_w864.png` | Clearly better: the gold button is solid by the fifth picture (it was a ghost until the last), the ring gives the landing a hit. |
| Home to Campaign, and Back | `rich_flow_campaign_before.png`, `rich_flow_back_before.png` | `rich_flow_campaign_after.png`, `rich_flow_back_after.png` | Better: no dark frames. For about five frames the old page shows through the new one (a cross-over); it reads as a quick dissolve, not as a fault. |
| Home into a fight, and back | (the builder took none) | `rich_flow_fight_after.png`, `rich_flow_fight_back_after.png` | Was a fault (Home frozen for the whole load); fixed, see fix 0. Into the fight: the old veil. Back to Home: the cross-over. |
| Home to Settings (early save) | `early_flow_settings_before.png` | `early_flow_settings_after.png` | Same as above. |
| Pod summary, COLLECT | `rich_pod_collect_before.png` | `rich_pod_collect_after.png`, `rich_pod_collect_after_w864.png` | Better: the prizes lift away one after the other, then Home and the flying coins. |
| LEVEL UP, the coin total | `early_levelup_before.png` (810 at once) | `early_levelup_after.png` (896, 878, 849 ... 810) | Better. |
| Small claim in the Store | `rich_small_store_before.png` | `rich_small_store_after.png` | Better: the wallet counts and swells as the coins land. |
| Drawer open and close | `rich_sheet_before.png` | `rich_sheet_after.png` | The same to the eye (the head picture no longer bounces). Fine. |
| Bottom bar to Store | `rich_bar_store_before.png` | `rich_bar_store_after.png` | Unchanged: still one dark frame (finding 1, not in this task). |
| Toast | `rich_toast_before.png` | `rich_toast_after.png` | Unchanged. |
| Reduce motion: card, moment, pages, pod | | `rich_reduced_*_after.png`, `early_reduced_*_after.png` | Nothing moves, grows or bounces; things fade in. Two faults found and fixed (below). |

No page's layout changed in this pass, so there is nothing new to hold against the one-material rule: the cards,
drawers and buttons are the same surfaces as on main. At 864 wide the unlock moment's gold button runs the whole
width, as Home's FIGHT bar does at that width; I left it alone.

## What I fixed (one real fault, three small things)

0. THE FIRST FIGHT OF A SESSION FROZE HOME FOR OVER A SECOND. The new page change keeps a still picture of the old
   page until the next screen is loaded. Menu pages load in a blink, but the fight does not: 1.3 s on this PC the
   first time (new tool tools/dev/rv_w1_motion_wait.gd), surely longer on a phone. All that time the player looked
   at a Home that seemed alive and answered nothing (first version of `rich_flow_fight_after.png`: eight identical
   pictures). On main the screen at least went to the navy veil at once. Fixed in flow.gd: when the next screen is
   not ready after 0.2 s (the "open" token), the still picture fades to the veil, exactly as before this pass, and
   the fight opens from the veil. Quick changes keep the new cross-over. Now: `rich_flow_fight_after.png` (Home,
   Home, Home dimming, veil) and `rich_flow_fight_back_after.png` (the fight crossing over to Home). The slow first
   read of Campaign on a cold start (about 0.15 s here) may also get the veil on a phone; that is the old look, not
   a fault.
1. Reduce motion, reward card: "TAP TO CONTINUE" stood there from the first frame, before the prizes had come in
   (`rich_reduced_card_after.png`, first picture). Cause: the shared timed helper dropped every wait under Reduce
   motion. A wait is timing, not movement: it is kept now (motion.gd `tween`). The same fix makes a pod summary's
   buttons wait for the summary under Reduce motion.
2. Reduce motion, gold buttons: the bright band still swept across a gold button every few seconds
   (`rich_reduced_moment_after.png`, pictures 4 and 5). It is off under Reduce motion now, as it already was in
   battery saver (ui_kit.gd `sheen`).
3. tools/dev/w1_motion_cap.gd: the output folder can be set (`WC_OUT`), and a "fight" strip can be asked for by
   name (Home into a fight and back).

   After the fixes: `rich_reduced_card_fixed.png`, `rich_reduced_moment_fixed.png`.

New: tools/dev/rv_w1_motion_pay.gd (the pay-and-grant comparison above), tools/dev/rv_w1_motion_wait.gd (how long
until the next screen is there); 9 smoke checks: the new sound names are silent, the wait is kept under Reduce
motion, the reward card shows each prize once with its own amount, a thrown-away card claims nothing, COLLECT
pressed twice is taken once, a slow screen gets the veil, no band under Reduce motion, the ui_kit.gd helpers are
all still there.

## What I checked in the code and found sound

- The 12 new sound names (page_open, page_back, toggle, coin_land, toast, collect, moment_land, moment_close,
  bar_change, sheet_open, sheet_close, tab_settle) are in no sound table and no alias: nothing new is heard.
  Haptics go through haptic.gd only.
- The count of the coin total when a page rebuilds it: it can only ever start from a stale number and end on the
  right one; it never shows a wrong final number. Only three callers build such a total (Heroes, the shared wallet,
  the Recruit page's crystals).
- COLLECT, the reward card and the unlock moment each refuse a second press while they leave.
- Flow keeps one full-screen picture only while a page changes and lets it go afterwards.
- The six "Lambda capture was freed" lines in the smoke log are on main too (the same six, same place).

## Not done, and why

- Everything the builder listed as not done stands (Home's own counters, the Heroes level and price, Base and Drone
  numbers, Campaign / Expedition / Trophy Wall press states, the old pops inside page files): those files belong
  to other builders in this wave.
- Not seen: Uncommon, Legendary and "Open 10" pods; a reward card with one prize or more than eight; Research,
  Season, Forge, Expedition, Beacon, Trophy Wall and Star Chart page changes by eye (probe only); the Campaign's
  planet-to-planet glide, which is now 0.22 s instead of 0.31 s because it rides on the page token.
- Not checked at all: a phone, sound, a playthrough by hand.

## For Rudy

1. The page change takes a still picture of the screen (about 2 ms on this PC). A phone reads its screen back more
   slowly; if a page change hitches on your phone, tell us: one switch (`Flow.SNAPSHOT`) brings the old veil back.
2. tap_storm loses 15 of 219 taps on main today, before this pass (three buttons inside Store and Heroes, and one
   bar tap). REVIEW-pn_menus.md said 0. It may be the test picking a button that sits under another, or a real
   fault that came in with dev486. Worth one look by whoever owns those pages.
3. The unlock moment now buzzes twice within a tenth of a second (its sound's own buzz, then the firm tick as the
   picture lands). Only a phone can say whether that feels like one hit or a stutter.
4. The builder's six questions in REVIEW-w1_motion.md stand (one press size 0.97, the 24-unit page step, which
   amounts count, the 0.30 s hold for a Legendary prize, the longer COLLECT, a tick on page changes).

## For Luna

Nothing.

## Checks run

- SMOKE OK (0 failures), after the fixes.
- MODES OK: 78 of 78 cases passed (tools/dev/modes_check.gd, alone, save folder skybound_sim_rv_w1_motion), run
  twice: once before and once after my last fixes.
- tools/dev/menu_probe.gd and tools/dev/tap_storm.gd: before and after, tables above.
- tools/dev/rv_w1_motion_pay.gd: before and after, rich, early, Reduce motion: identical.
