# Audit: menu motion and feel (au_motion, 10 Dec 2026)

An audit only. No game code was changed. Pictures are in `captures_review/au_motion/` (not in git).
Read by code, measured on the PC with `tools/dev/menu_probe.gd` and `tools/dev/motion_probe.gd`, and looked at
frame by frame with `tools/dev/capture.gd --write-movie` (60 pictures a second, so 6 frames = 0.1 s).

## The short version

The game already has a motion standard (MOTION-STANDARD.md) and a spring core (`motion.gd`: twelve named
tokens). About half of it is built. What is built is good and matches the standard:

- every menu button squeezes and springs back, with the tap sound and the phone's tick (one hook for the whole game);
- tab strips and sub-tabs (the pill slides, pages follow the finger);
- drawers (open, drag, flick, Back mid-open: all 1 frame latency in the probe);
- pop-up cards and toasts; bars and the Store wallet rolling to their value;
- the hint boxes; the Heroes page level-up (hero flashes, rings at his feet, the three stats roll).

What is NOT built is exactly what a player still feels as "not premium":

1. changing page from the bottom bar blinks through an empty dark screen;
2. most numbers still jump (coins on Heroes, Base, Drone and Home; levels; prices);
3. reward moments are well staged but land softly: no weight by rarity, and nothing in the hand
   (the whole pod opening has ONE vibration);
4. 171 old fixed-time animations are still in the menu code with 50 different durations.

Phases 5, 6, 8 and 9 of the standard (kept pages, page slide, reward moments, the sweep) were never built.
This audit does not ask for those big phases now: findings 1 to 15 are the small versions that get most of
the feel; the big versions are listed at the end.

Already decided or being built, so NOT re-reported here: the menu stutter and lost taps (SETTLED 10 Dec row 11;
my numbers for it are in section 2 for whoever builds it), the first minutes and guided tutorials, the Thornwing
gas, the Recruit banner, the welcome-back boxes, the "now you have" line, sound itself (later; this audit only
lists WHERE a sound is needed).

## 1. The standard I measured against

- `captures_review/au_motion/home_early_f80.png`, `heroes_early_f100.png`, `heroes_rich_f100.png`: Home and Heroes
  as they are today (early save and rich save).
- `captures_review/au_motion/levelup_early_strip.png`: LEVEL UP on the Heroes page, six frames. This is the best
  "you did something" moment in the menus: the hero lights up on the very next frame, rings spread at his feet,
  ATTACK / HEALTH / DEFENCE roll to their new values over about 0.4 s. Everything else should answer like this.
- MOTION-STANDARD.md section 2 (the tokens and the families).

## 2. What I measured (PC, 60 Hz; the phone is the truth)

Bottom bar (motion_probe, second round, pictures already cached):

| Change | Frames until something moves | Longest frame | Standard |
|---|---|---|---|
| to Heroes | 2 | 92 ms | 1 frame, no long frame |
| to Store | 2 | 50 ms | |
| to Quests | 2 | 34 ms | |
| to Modes | 2 | 77 ms | |
| back to Home | 2 | 19 ms | |

Full pages through the veil (menu_probe): Campaign first open 201 ms longest frame, 2nd time fine; Settings 18-20 ms;
Research 24-60 ms; Season 38-56 ms; every "back to Home" 84-92 ms. (This is the stutter of SETTLED row 11.)

Families that PASS at 1 frame latency: sheet open / close / drag / flick / Back mid-open, the drop-down menu, the
toast, Settings and Store tab strips. (Several are marked FAIL in the probe for "process 2.3-2.6 ms over a 1.5 ms
budget": other programs were running on this PC, I would not read anything into under 3 ms.)

Unlock moment: 1 frame latency, but 7.8 ms of work and a 45 ms frame inside its entrance.

Resting: Settings rests (0 redraws a second). Home never rests (61 redraws a second: the live fight behind it, by
design) and the Research page keeps drawing 15.7 times a second with nothing moving.

The probe itself is partly out of date: its "press" row looks for a Home button that no longer exists, and two
Heroes tab rows see no motion. So the safety net does not check press and tabs on the two standard pages today.

## 3. Every animation time in the menus (the table asked for)

Counted over 36 menu scripts. Springs first (the standard), then what is left of the old way.

### On the standard (springs, `motion.gd`)

| Token | Settles in | Overshoot | Used today by |
|---|---|---|---|
| PRESS_IN | 0.11 s | none | every button squeeze |
| PRESS_OUT | 0.20 s | soft | every button release |
| SNAP | 0.18 s | 1.5 % | tab pill, sub-tab pill, reward tiles when a tap hurries them |
| SPATIAL | 0.19 s | almost none | sheet open, pop-up card, toast |
| SETTLE | 0.25 s | none | sheet let go, pager let go |
| FADE | 0.17 s | none | press tint, dialog and hint fades, pulse glow |
| VALUE | 0.38 s | none | bars (glide_bar), count_up, Store wallet |
| POP | 0.27 s | 9.5 % | pulse, the "no" dip of a greyed button |
| EDGE | 0.30 s | none | list edges, scroll_to |
| PAGE, GROW, FADE_SLOW | 0.31 / 0.30 / 0.23 s | | defined, almost unused (their phases were not built) |

### Still the old way (fixed-time tweens): 181 of them, 50 different durations

| Group | Where | Durations found | Easing found |
|---|---|---|---|
| Page change (veil) | flow.gd | out 0.13, in 0.24 | sine in / sine out |
| Bar page in / out | ui_kit.gd enter / leave | in: fade 0.22, slide 0.24 (side) or 0.30 (rise); out 0.16 | cubic out / sine in |
| Bar notch | nav_dock.gd | 0.30 (named curve) | the standard's EMPH_DECEL (good) |
| List entrances | ui_kit.gd reveal, slide_in, swap_in, fade_rows, cross_fade | fade 0.22 / 0.17 / 0.16 / 0.20, move 0.28 / 0.20 / 0.18; stagger 35 ms (reveal), 20 ms (under sub-tabs), 30 ms (sheet rows), no cap on rows in reveal | cubic out, or none (linear) |
| "Pop" of one thing | gear.gd (5 places), star_chart, commander, ui_kit sheet head, pop_new, rewards tiles, moment | 0.22, 0.24, 0.25, 0.28, 0.30, 0.32, 0.34, 0.35, 0.45, 0.50 | TRANS_BACK (19 places; the standard bans it) |
| Coins flying | ui_kit.gd fly_reward | burst 0.22, wait 0.08 + 0.045 a coin, flight 0.38 | cubic out, cubic in |
| Counting numbers | quests wallet 0.6, Rewards.small 0.6, Expedition 0.6, Forge 0.35 | | cubic out or linear (the Store and Heroes stats use the VALUE spring instead) |
| Reward card | rewards.gd | first tile at 0.12 s, then one every 0.09 s (0.05 s past eight), fade 0.10, grow 0.24 from 30 % size, shine 0.38, "tap to continue" 0.25 | back out / sine |
| Unlock moment | moment.gd | layer fade 0.2, rays 0.5, picture 0.45, text lines start 0.25 s then one every 0.12 s, each 0.3; leave 0.15 / 0.2 | back out, cubic out, sine in |
| Pod opening | chest_reveal.gd (its own named times) | drop 0.38, unlock 0.9 / 1.1 / 1.4 by tier, open 0.42, deal 0.24, turn 0.20, rise 0.28, flip 0.24, leave 0.24, summary 0.32 | hand-made curves in its own loop |
| Title screen | title.gd | 33 tweens, all scaled from one length | expo / cubic / sine (a scripted show: fine) |
| Ambient loops | store glow 2.2, breathe 0.9, quest glow 0.8, moment bob 1.4, rays 24 | | sine |
| Dead code | hub.gd lines 2490-2900 (the old bar icons) | about 30 tweens | never runs now; it only inflates the count |

Easing pairs in use: back-out 19, cubic-out 17, sine in-out 11, sine-out 9, sine-in 6, expo-out 5, cubic in-out 3,
cubic-in 3, quad-in 2, quart-out 1, and 88 tweens with no easing at all (a constant speed: fine for a fade,
stiff for anything that moves or grows).

## 4. Press feedback, haptics and sound: who has what

Press state: every `Button` in every menu gets the house press through one hook (`UIKit.press_hook`). Not covered:

| Tap target | Press look | Tick in the hand | Sound |
|---|---|---|---|
| Bottom bar icons | own (icon lights, plays its move) | NONE | generic tap |
| Campaign stage nodes (drawn, stage_map.gd) | NONE | NONE | generic tap |
| Expedition platforms (run_map.gd) | NONE (the hero hops afterwards) | NONE | generic tap |
| Trophy Wall items (marked no_press) | NONE | NONE | none |
| Check boxes and switches | the knob | NONE | generic tap |
| Research tree nodes | own | yes | yes |

Haptics by interaction: press yes; greyed button yes; tab settle yes; sheet grab / drop yes; buy / claim / upgrade /
merge yes (through the sound's name); Research yes. NONE for: the bottom bar, a pod opening (one 14 ms buzz at the
keycard click, nothing for the doors, the cards, an Epic or a Legendary), the reward card, the unlock moment, a
hero level-up on the page beyond the "upgrade" tick, coins landing in the counter, a star or a stage node.

WHERE a sound is needed and none (or only the generic tap) plays today. Which sound: later, with the sound pass.

1. a drawer opening, and closing;
2. a bottom-bar page change (now the same tap as any button);
3. a full page change (Campaign, Settings...) and Back;
4. a tab strip settling on a tab;
5. a toast;
6. a number counting (a soft roll) and a bar reaching its end;
7. coins landing in the counter (today one "coin" a few times while they fly, nothing on the landing);
8. a reward tile by rarity (today every tile is the same "coin", pitched up a step);
9. the unlock moment leaving; its picture landing (one "unlock" at the start today);
10. a switch or check box;
11. a NEW chip popping in;
12. a Campaign node / Expedition platform chosen (generic tap today);
13. a hero level-up on the page has "upgrade"; a level that reaches a milestone has nothing extra.

## 5. Findings, ranked by how much a player feels them

### 1. Changing page from the bottom bar blinks through an empty dark screen
- Picture: `bar_early_strip.png` (twelve frames of Home to Store). Frame 1 Home; frame 2 (two frames later) the whole
  screen is plain navy: Home, its planet and its sky are simply gone; then the Store fades up out of the dark, its
  rows arriving one after another; the Legendary row is still faint 0.4 s after the tap.
- Why below the standard: the standard says the wallpaper never moves, the old page slides and fades as the new one
  arrives, and the two are never both half-gone. Here Home is cut in one frame and the screen is empty for about
  0.1 s. Five taps a minute, every session: this is the single most-seen motion in the game.
- Smallest fix: Home leaves the same way a tab page does (fade 0.1 s with a 30-unit slide away from the tapped
  side) instead of being hidden; one shared sky stays behind all five pages; the new page starts its fade when
  the old one is under 30 %; the page arrives as ONE piece (no row stagger on a bar change).
- Files: hub.gd `_show_view`, `_show_home`, `_set_home_visible`; ui_kit.gd `enter`, `leave`. Effort M.
- Luna: no. Rules or economy: no.

### 2. Coins, levels and prices jump instead of counting
- Picture: `levelup_early_strip.png`: the three stats roll nicely, but in the same frames the coins go 900 to 810,
  "Lv.1" to "Lv.2" and the price 90 to 120 in one frame each.
- Where: Heroes, Base, Drone and Forge share one wallet (`gear.gd _paint_wallet`) that is thrown away and rebuilt on
  every spend; Home's top counters are set as text (`hub.gd` lines 3120-3127, 3352). Only the Store wallet rolls.
  Quests and `Rewards.small` do count, but by rebuilding the whole wallet row on every frame of 0.6 s (36 rebuilds),
  on a different curve from the Store's.
- Why below the standard: "Values roll (VALUE), changed rows pulse with POP". Money leaving is the moment a player
  most wants to see.
- Smallest fix: `gear.gd _paint_wallet` calls `UIKit.wallet_roll` when a wallet already stands (as store.gd line 647
  does); Home's three counters go through `UIKit.count_up`; quests.gd `_wallet_to` and rewards.gd `small` call
  `wallet_roll` too; the level label gets `UIKit.pulse`, the price a `count_up`.
- Files: gear.gd, hub.gd, quests.gd, rewards.gd (one helper each). Effort S.
- Luna: no. Rules: no.

### 3. Reward moments are silent in the hand
- Picture: `pod_e_strip.png` (an Epic pod, sixteen frames: the keycard, the orb, the deal, the Void Core shown off
  with rays, the summary). It looks premium. On the phone it would give ONE 14 ms buzz in about eight seconds.
- Why below the standard: section 2.3 "Reward moment": the phone's CONFIRM tick when a reward lands, the heavy tick
  for Epic and up. `haptic.gd` already has `tick`, `confirm`, `heavy`; nobody calls them from the moments.
- Smallest fix: keycard in = tick; doors open = confirm; each plain card turned = tick; an Epic shown off = heavy;
  Legendary = heavy twice (80 ms apart); reward card: tick a tile, confirm on the last; unlock moment: confirm when
  the picture lands; coins landing in a counter: one tick.
- Files: chest_reveal.gd (lines 663, 722, 785, 999-1032), rewards.gd (596, 610), moment.gd (143), ui_kit.gd
  `fly_reward`. Effort S. Can only be judged on the phone.
- Luna: no. Rules: no.

### 4. The reward card treats a rare prize like a coin
- Picture: `patrol_card_strip.png` (ignore the green moment behind it: my test hook put the card over it). Seven
  tiles arrive left to right, each growing from 30 % in 0.24 s with the same shine; the blue Look Shards tile (the
  best thing on the card) arrives last only by luck and exactly like the coins. Then a 12-point "TAP TO CONTINUE".
- Why below the standard: no anticipation (nothing hints that something good is coming), no impact (the best tile
  has no weight), no settle (the card itself never reacts).
- Smallest fix, in `Rewards.card`: sort plain to best; tiles pop on the POP spring; before the best tile (Rare and
  up) a 0.15 s hold, then it lands 10 % bigger with its rarity colour flashing through the card's rays, and the
  card dips 2 % and springs back (one `kick`); then the continue line.
- Files: rewards.gd `card` (lines 586-610), `shine`. Effort S.
- Luna: no. Rules: no (same prizes, same order of granting).

### 5. The unlock moment arrives slowly and softly
- Pictures: `home_rich_f80.png` (Sparks joins) and `bar_store_strip.png` (its entrance over 0.4 s: the name is there,
  the line of text fades in, the gold button is only a ghost by the last frame).
- What happens: picture grows 0.45 s, then five things fade in one every 0.12 s starting at 0.25 s. The gold
  button is fully there about 1.0 s after the moment starts, "Later" at 1.1 s. Nothing marks the landing: no
  flash, no ring, no tick. The probe also sees a 45 ms frame inside the entrance.
- Why below the standard: a moment should hit (0.3 s), then let you act. A second is long when four of these can
  come in the first hour, and the button looks disabled while it fades.
- Smallest fix: dim first (0.08 s), picture pops with POP and one ring of light runs out from behind it as it
  lands (drawn, as the rays are), haptic confirm; chip, name, line 60 ms apart; the gold button in by 0.45 s.
- Files: moment.gd `show` (lines 25-68, 128-143). Effort S.
- Luna: no. Rules: no.

### 6. Lists arrive in a slow trickle, and each page has its own speed
- Picture: `bar_early_strip.png` bottom row: the Store's rows come in one by one over 0.4 s.
- Code: `UIKit.reveal` 35 ms a row, 0.22-0.28 s each, no limit on rows (12 call sites); `fade_rows` 30 ms a row up
  to twelve rows, so a sheet's last row is in at 0.62 s; `slide_in` and `swap_in` 0.17-0.20 s. The standard:
  16 ms a row, at most 8 rows, all done inside 0.3 s, and never after a bar change.
- Smallest fix: one rewrite of `reveal` and `fade_rows` on the tokens (stagger 16 ms, cap 8, rise 8 units, FADE +
  SPATIAL); the four helpers keep their names so no page changes.
- Files: ui_kit.gd lines 536-623, 1878-1890. Effort S.
- Luna: no. Rules: no.

### 7. Base and Drone upgrades rebuild the page instead of answering
- Code-read, not captured: `base_tab.gd _level_up` and `drone_tab.gd _level_up` call `refresh()`, which builds
  the tab again; the level, the stat and the price are simply different on the next frame. Only the sparks off the
  pod (Base) or the drone's swell (Drone) say something happened. Compare `levelup_early_strip.png` on Heroes.
- Why below the standard: the same action (pay coins, gain a level) feels rich on Heroes and flat two tabs away.
- Smallest fix: after `refresh()`, find the tapped card again (`UIKit.tapped_place` / `at_place` exist for this),
  `pulse` it, and `count_up` its level and its main number from the old value.
- Files: base_tab.gd, drone_tab.gd, tab_kit.gd. Effort M.
- Luna: no. Rules: no.

### 8. Coins fly to the counter, and the counter does not notice
- Picture: `quest_claim_strip.png` last three frames: coins stream from five quest cards up to the wallet; the
  wallet text changes 12.5k to 12.6k with no bump.
- Smallest fix: in `UIKit.fly_reward`, when a coin lands: `pulse` the counter (1.08) for the first and every third
  coin, one haptic tick on the first. Flight times onto the named curves (out 0.15, in 0.30).
- Files: ui_kit.gd `fly_reward` (1569-1602), rewards.gd `counter_pos`. Effort S.
- Luna: no. Rules: no.

### 9. Full pages change by fading to dark and back, the same forwards and backwards
- Picture: `flow_map_strip.png` (Home to Campaign): Home dims, two frames of plain navy, Campaign fades up. About
  0.45 s. Back to Home is the same fade plus an 84-92 ms frame (section 2).
- Why below the standard: no direction, so going deeper and coming back feel identical; the eye loses its place.
  It is tidy and even, so this is lower than findings 1-8.
- Smallest fix (keeps the veil): the new page slides in 40 units from the right while the veil opens, a page
  reached by Back from the left; veil out 0.10 s. The real fix is the page stack (big idea B).
- Files: flow.gd, ui_kit.gd `enter` (a direction passed through `UIKit.go`). Effort S.
- Luna: no. Rules: no.

### 10. Tap targets that are drawn, not buttons, have no press and no tick
- Campaign stage nodes, Expedition platforms, Trophy Wall items; the bottom bar has its look but no tick; switches
  have no tick (table in section 4).
- Smallest fix: one helper `UIKit.press_drawn(owner, key)` that drives a 0..1 "pressed" value on PRESS_IN /
  PRESS_OUT for a drawn item (it scales its node 0.95 while down), plus `Haptic.tick()` in `hub.gd _on_nav_tap`,
  the two maps' tap handlers and the switch.
- Files: stage_map.gd (around 1024-1082), run_map.gd (2122-2212), trophy_wall.gd, hub.gd 2417, ui_kit.gd. Effort M.
- Luna: no. Rules: no.

### 11. Nineteen different "pops"
- The same idea (a thing pops in) is written 19 times with TRANS_BACK and ten different lengths from 0.22 to 0.50 s:
  the level number, the star, the commander's face, the sheet's head picture, NEW chips, reward tiles, the moment
  picture. A player does not see numbers; he feels that pages were made at different times.
- Smallest fix: `UIKit.pop(ctl, from_scale)` on the POP spring (one overshoot of 9.5 %, 0.27 s) and replace the 19.
  Delete the dead old-bar code in hub.gd (lines 2490-2900), about 30 tweens that never run.
- Files: gear.gd (996, 1255, 6426, 7582), star_chart.gd 114, commander.gd 192, ui_kit.gd (1977, 2313), rewards.gd
  598, moment.gd (40, 63), research_page.gd, forge.gd, hub.gd. Effort M (mechanical).
- Luna: no. Rules: no.

### 12. The Quests wallet and small claims rebuild the wallet every frame
- Player sees: nothing wrong on a fast PC; on a phone it is 36 rebuilt rows in 0.6 s right while coins are flying,
  a likely source of small hitches in the claim moment (not measured on a phone).
- Fix is part of finding 2 (`wallet_roll`). Listed apart because it is a performance risk, not a look.
- Files: quests.gd 357-373, rewards.gd 503-515. Effort S.

### 13. Sound hooks are missing where the motion is
- The thirteen places in section 4. Smallest fix now (before the sound pass): add the named, silent hooks
  (`Sfx.play("sheet_open")` and so on, falling back to nothing) at those places, so the sound pass only has to make
  sounds, not hunt for the places.
- Files: sfx.gd (names), sheet_drag.gd, hub.gd, flow.gd, tab_pager.gd, ui_kit.gd (toast, count_up, fly_reward),
  moment.gd, rewards.gd. Effort S.

### 14. The motion probe no longer checks the two standard pages
- Its press row and two Heroes tab rows find nothing to measure since the Home and Heroes makeovers (section 2), so
  a regression there would pass unseen. Also: the Research page redraws 15.7 times a second at rest.
- Fix: point the press row at the FIGHT button and the Heroes rows at the new strip; find Research's loop.
- Files: tools/dev/motion_probe.gd, research_page.gd / research_tree.gd. Effort S.

### 15. The pod opening's last beat: COLLECT just closes
- Picture: `pod_e_strip.png` last frame. After the best show in the game, the summary's gold COLLECT closes with a
  0.16 s fade; coins fly only if a page wallet is on screen.
- Smallest fix: on COLLECT each tile lifts and shrinks toward the top of the screen 40 ms apart (0.25 s), then
  the layer fades; confirm tick. A small "it is yours now".
- Files: chest_reveal.gd (around 663-680, 774). Effort S.
- Luna: no. Rules: no.

## 6. Proposed motion token set

Do NOT invent a second set: the twelve tokens in `motion.gd` are right and are already what the good parts
use. What is missing is a handful of numbers for lists and shows, and helpers that own them so no page writes a
number again.

Durations and easings (existing, keep): PRESS_IN 0.11, PRESS_OUT 0.20, SNAP 0.18, SPATIAL 0.19, SETTLE 0.25,
PAGE 0.31, FADE 0.17, FADE_SLOW 0.23, VALUE 0.38, POP 0.27 (seconds to settle). Timed shows: SHORT 0.15,
MEDIUM 0.30, LONG 0.45 on the curves EMPH_DECEL (arrive), EMPH_ACCEL (leave), STANDARD (move).

To add to `motion.gd`:

| Name | Value | For |
|---|---|---|
| STAGGER | 0.016 s a row, at most 8 rows | lists and sheet rows arriving |
| STAGGER_SHOW | 0.06 s an item, whole run at most 0.5 s | reward tiles, the moment's lines |
| RISE | 8 units | a row's rise as it fades in |
| SHIFT | 30 units | a page's sideways step on a bar change or a push |
| POP_FROM | 0.85 | the size a popped thing starts at (today: 0.2, 0.3, 0.4, 0.8...) |
| OVERSHOOT | POP's own 9.5 % (never TRANS_BACK) | every pop |
| HOLD_BEST | 0.15 s | the pause before the best prize lands |
| BUMP | 1.08 | a counter or card answering |
| LEAVE_K | 0.6 | an exit takes 0.6 of its entrance |

Helpers that should own them (all in ui_kit.gd unless said):

| Helper | Owns | Replaces |
|---|---|---|
| `UIKit.list_in(box, from)` | STAGGER, RISE, FADE, SPATIAL | reveal, reveal_under, fade_rows, slide_in, swap_in |
| `UIKit.pop(ctl, from = POP_FROM)` | POP | the 19 TRANS_BACK pops, pop_new |
| `UIKit.count_up` / `wallet_roll` (exist) | VALUE | every hand-made count; every wallet rebuild |
| `UIKit.land(counter)` | BUMP, POP, one tick | nothing today (finding 8) |
| `UIKit.page_swap(old, new, dir)` | SHIFT, FADE, SPATIAL | enter / leave on bar changes |
| `UIKit.press_drawn(owner, key)` | PRESS_IN, PRESS_OUT | nothing today (finding 10) |
| `Rewards.land(tile, rank)` | STAGGER_SHOW, HOLD_BEST, POP, haptic by rarity | the tile tweens in rewards.gd; the show-off in chest_reveal can call it for its haptic |
| `Motion.timed` (exists) | SHORT / MEDIUM / LONG + curves | raw `tween_property(.., 0.xx)` in shows |

## 7. The 15 highest-value places to apply it (in this order)

1. hub.gd `_show_view` / `_show_home`: the bar change without the dark blink (finding 1).
2. gear.gd `_paint_wallet`: the wallet rolls on Heroes, Base, Drone, Forge (finding 2).
3. hub.gd Home counters (Fuel, coins, crystals): count and bump (findings 2, 8).
4. chest_reveal.gd: haptics on the keycard, the doors, each card, the show-off (finding 3).
5. rewards.gd `card`: best last, hold, pop, the card's dip (finding 4).
6. moment.gd `show`: land in 0.3 s, button by 0.45 s, ring and tick (finding 5).
7. ui_kit.gd `reveal` + `fade_rows`: 16 ms, 8 rows, 0.3 s (finding 6).
8. ui_kit.gd `fly_reward`: the counter catches the coins (finding 8).
9. base_tab.gd `_level_up`: the card pulses, its numbers roll (finding 7).
10. drone_tab.gd `_level_up`: the same (finding 7).
11. quests.gd `_wallet_to` + rewards.gd `small`: wallet_roll, no rebuilds (finding 12).
12. gear.gd level label and LEVEL UP price on the Heroes page: pulse and count (finding 2).
13. flow.gd + `UIKit.enter`: a direction for forward and for Back (finding 9).
14. stage_map.gd and run_map.gd tap handlers: a press and a tick for nodes and platforms (finding 10).
15. `UIKit.pop` and the 19 TRANS_BACK places, starting with gear.gd and the sheet head (finding 11).

## 8. Already fine (leave alone)

- The button press everywhere (squeeze by size, held 70 ms, late inside lists, the "no" dip).
- Tab strips and sub-tab pills; the swipe between tab pages.
- Drawers: open, drag, flick, Back mid-open; the dim follows the drawer.
- Pop-up cards and toasts.
- The hint boxes (they grow out of the thing they point at).
- The pod opening's staging and pacing (`pod_e_strip.png`); only its haptics and last beat are in the findings.
- The Heroes page level-up (`levelup_early_strip.png`).
- The quest "Claim all" cascade (`quest_claim_strip.png`): cards turn green one after another, coins stream up.
- The title screen (a scripted show on its own clock).
- The bottom bar's notch glide (already on the standard's named curve).

## 9. Bigger ideas (not for this pass unless Rudy wants them)

A. Kept pages (the standard's Phase 5): the five bar pages are built once and kept, so a bar tap moves on the next
   frame and nothing is rebuilt. This is the real cure for both the blink (finding 1) and the 34-92 ms frames.
   Large and risky (hub.gd assumes pages are rebuilt); finding 1 is its small cousin.
B. A page stack with slide-over and a thumb-following Back (Phase 6) for Campaign, Settings, Research, Season,
   Forge, Expedition, replacing the dark veil.
C. One "level-up family": Heroes, weapon, building, drone, research and rank all answer with the same three beats
   (the thing flashes, its numbers roll, one ring), sized by how big the step is, so upgrading anything feels like
   the same reward.
D. Rarity as a feel, everywhere: one ladder of weight (Common: tick, Rare: pop + glow, Epic: hold + rays + heavy
   tick, Legendary: flash + shake + double tick) used by pods, beacons, reward cards, quest prizes and shop buys.
E. A coin and crystal "bank" motion: the counter briefly shows "+250" beside itself while it rolls, on every page,
   so the player always sees what just changed without any "now you have" text (fits Rudy's note 12).

## 10. Not checked

- Nothing on a phone: 120 Hz, real touch latency, every haptic, the frozen blur, heat.
- Sound by ear.
- The Base and Drone upgrade (finding 7) and the Campaign / Expedition node taps (finding 10) were read in code, not
  captured.
- Forge, Research tree, Season, Star Chart, Beacon page, Trophy Wall, Settings: their tweens are in the table, but
  I did not watch them frame by frame.
- Battery saver and "Reduce motion" paths.
- The fight's own screens (pause, card pick, end screens): outside this part.
- The rich-save captures have the "new hero" moment standing over Home, and two test hooks opened things under or
  over it (`bar_store_strip.png`, `patrol_card_strip.png`): read those for timing, not for layering.
