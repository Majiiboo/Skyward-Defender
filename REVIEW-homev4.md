# REVIEW: Home V4 (8 Dec 2026)

What Rudy approved: ChatGPT's written Home specification, PAGE-SPECS.md section 1.12 ("Approve Home V4",
DESIGN-DECISIONS.md row 10), together with the approved parts of PAGE-SPECS.md section 1 (the six zones, the four
states, the acceptance checks). This pass builds it from Luna's existing pictures. No number, price, reward or rule of
the game changed. Old saves work: nothing new is saved, and an empty save opens the new Home (checked).

Built on branch `worktree-wf_45af6a25-ec8-1`, not pushed.

## What changed, in plain words

Home is now one tidy column, top to bottom:

1. **The top bar (about 76 high).** Your face on the left (the XP ring, the level, the rank badge), then Fuel, coins
   and crystals, then the menu top-right. The three currencies have **no box round them** any more, just the icon and
   the number, and each has a **fixed place**: on a new save, before Fuel is used, the coins and crystals do not slide
   over into Fuel's place.
2. **The world.** The planet at the top and the calm battle (your hero and this stage's bugs) now have a zone of their
   own, between the top bar and the mission card, and **all the spare height goes to it**. On a tall phone the world
   gets bigger; the cards and gaps do not. The battle's horizon now sits just above the mission card, so the hero
   flies in the open part of the screen instead of behind the buttons.
3. **The three shortcuts** (Recruit Beacon, Research Lab, Gifts) stand in a row of fixed places at the top-right of the
   world, each round, 54 across, with its word under it. A place that is not open yet stays empty and nothing moves.
4. **The mission card.** One card for the fight you are about to start. It answers four things:
   - *Where am I going:* "STAGE 25 · MAGMA WORLD", the stage name, the two stage arrows, a **"Map" button with its
     word**, and the "Next" line (the next thing you unlock).
   - *What am I facing:* "Enemies" with their faces (the Strip / Portraits test switch in Settings still works) and the
     element chip. When your hero on duty is strong on this planet, the chip now says **"Strong here"** in words
     (before it was only a thin green edge).
   - *What matters for this fight:* small chips: the threat ("Boss", "Armoured", "Swarm"... the same words as the
     Enemies sheet; at most two), then today's twists with their icon and name (green for a boost, red for a catch,
     the name always written) and the coins they add.
   - *What am I working toward:* the goal line ("Level up Rook"), with Standard / Elite beside it once Elite is open.
5. **Patrol and the Supply Pod** are two cards side by side, the same size, each with Luna's drone or pod picture large
   on its left, its name and one line: "Stage 25" / "374 coins waiting" for Patrol, "Free pod ready" / "Keycard ready"
   / "Free pod in 5h 12m" for the pod. Dark cards, no gold. A tap opens the same Patrol page and the same pods sheet
   as before.
6. **FIGHT** is a wide gold button, 64 high, across the page, with its Fuel cost on its right ("⚡ 5", or "FREE"). It is
   in exactly the same place on every Home (new player, mid game, boss stage, with an event strip). It does not move at
   rest; a press squashes it a little and when the fight starts a band of light crosses it once.
7. The bottom bar is unchanged.

**New players:** what is not open yet is hidden, not greyed: at stage 1 there are no arrows, no Elite, no element chip,
no Patrol card, no shortcuts and no chips; the world simply gets that room (about 40 more units at 960).

**Boss stages:** the same layout. The planet's own boss hangs in the world above the battle (her existing art), and the
card says "Boss".

**Short screens:** at 480 x 800 the gaps shrink from 12 to 8 and the two operation cards from 96 to 80 high first
(decoration). The mission card can also fold its chips into the Enemies row when they fit there. Text and touch sizes
never shrink. If a screen is so short that it still does not fit (checked at 480 x 600), the middle part (world,
mission card, operations) scrolls while the top bar, FIGHT and the bottom bar stay put.

**Live events:** there is now a slot for the slim event strip under the top bar. Nothing fills it yet (the live-event
system is LATER); when something does, its height comes out of the world and nothing else moves. The pictures with a
strip use a stand-in made only for the picture.

**Colours:** Home's own leftover colours are on the one token set now (REVIEW-tokens.md "not done" list): the glass
fill and edge, the XP ring (track + selection blue, it ran cyan to purple), the level badge, the word tags under the
shortcuts, the top bar's shade, the stage name, the Elite tag and segment, the enemy faces' frames, the Enemies sheet's
rows and bars, the menu's edge, the Fuel sheet's green (upgrade green now). The names CYAN, PURPLE, GOLD, MUTED,
GLASS_FILL and GLASS_LINE in hub.gd now point at tokens. **Elite's purple left the interface:** the Elite half of the
switch looks like the Standard half when picked (a light capsule, dark word); Elite's purple stays as the hue over the
world (world light, allowed), and the tag says "ELITE".

**Touch:** every Home control is at least 50 x 50 to the finger. The touch audit (`tools/dev/touch_audit.gd`) reads
**0 small on Home** (480 x 960 with the rich test save, and 480 x 800 with the fully unlocked save). REVIEW-fuelcap.md had
listed 13 at 44 (profile, menu, element chip, Fuel, coins, crystals, stage name, Map, Enemies, Standard, Elite, both
arrows). `UIStates.icon_button` is a TapButton now, so every future caller gets the 50 x 50 touch area too.

## Before / after

| | Before (main, a21fb714) | After (Home V4) |
|---|---|---|
| Layout | stage block top left, side column right, round gold FIGHT low, the battle behind everything | top bar, world zone, one mission card, two operations cards, wide FIGHT |
| Who gets a tall screen's extra height | the empty middle | the world (140 extra units at 1100 all go to it: checked) |
| Currencies | three dark pills | icon + number, fixed places, no box |
| Patrol, Pods | round buttons in the side column | two equal cards with Luna's drone and pod large |
| Shortcuts | Gifts and Lab in the column, Recruit bottom left beside FIGHT | one row of fixed places, top-right of the world |
| FIGHT | round "Reactor" disc 104 across, cost badge below | wide gold button 448 x 64, cost on it, gold corners |
| Element chip | an icon with a green edge when strong | the icon, plus "Strong here" in words when strong |
| Twists | a loose line of icons and words | chips, with the threat first |
| Map | a pill beside the name | a labelled button in the card's name row |
| Elite | purple capsule and purple words | the token capsule; purple stays in the world |
| Smallest Home touch area (audit) | 44 (13 controls, REVIEW-fuelcap.md) | 50 (0 under) |

Pictures (not in git): `captures_review/homev4/`
- `before/homev4_<state>_<h>.png`: today's Home from main (a21fb714) at 800 / 960 / 1100.
- `homev4_s25_800/960/1100.png`: mid game (stage 25 picked, 26 open).
- `homev4_f1_800/960.png`: a fresh save at stage 1.
- `homev4_s20_960.png`: a boss stage (20).
- `homev4_full_800/960.png`: everything open and waiting (stage 45, Elite open, Patrol loot, a free pod, beacons held).
- `homev4_event_full_800/960.png`: the same with a stand-in event strip.
- `homev4_elite_full_960.png`: the same in Elite.
- `homev4_r25_960.png`: Reduce motion on (a complete still picture).
- `homev4_strip_960.png` (A) and `homev4_portraits_960.png` (B): the two enemy previews.
- `homev4_wallpaper.mp4`: 4 seconds (60 frames, 15 a second) of the stage-25 Home at 960; the frames are in `rec/`.
- `homev4_contact_960.png`: the eight 960 states side by side; `homev4_before_after_s25.png` and
  `homev4_before_after_states.png`: before | after pairs.
- `bash tools/dev/homev4_shots.sh` takes them all again (`OUT=... ONLY=... HS=... REC=1`).

## Measured sizes (smoke check, stage 26 picked; game units)

| Region | 480 x 800 | 480 x 960 | 480 x 1100 |
|---|---|---|---|
| Top bar (screen top to its foot) | 76 | 76 | 76 |
| World zone | 232 | 368 | 508 |
| Mission card | 228 | 228 | 228 |
| Operations cards | 80 | 96 | 96 |
| FIGHT | 448 x 64 at y 632 | 448 x 64 at y 792 | 448 x 64 at y 932 |
| Gap FIGHT to the bottom bar | 14 | 14 | 14 |
| Bottom bar (its own height; with the 14 gap and its bump it is the spec's ~120) | 90 | 90 | 90 |
| Outer margins / gaps | 16 / 8 | 16 / 12 | 16 / 12 |

At stage 1 the mission card is about 210 (no arrows, chips or Elite) and the world about 40 more. With an event strip
the world gives up the strip's height plus 6; the card and FIGHT do not move (checked).

## Where every dev481 / A8 Home item is now (nothing removed)

| Item | Before | Now |
|---|---|---|
| Profile (face, XP ring, level, rank badge) and its sheet | top left | top left (same sheet) |
| Fuel (its sheet), coins (Store coin packs), crystals (Store Crystals) | pills top right | top bar fixed slots, no box (same taps) |
| Menu: What's New (with its dot), Field Guide, Settings | top right | top right (rows now 50 high) |
| Stage tag, stage name (opens the map) | top left block | mission card, first rows |
| Map (opens the Campaign map; its gold dot) | chip beside the name | labelled button in the card's name row |
| Stage arrows | the row under Enemies | the card's name row (from stage 2, as before) |
| Standard / Elite | the row under Enemies | the card's last row, beside the goal (once Elite is open, as before) |
| "Next" unlock line | under the name | under the name, in the card |
| Enemies (portraits or the strip; opens the Enemies sheet) | its own row | the card's Enemies row |
| Element chip (opens the planet sheet) | beside the stage tag | the Enemies row, right; "Strong here" in words when strong |
| Today's twists + coin bonus, Heat | a line under the arrows | chips in the card, after the threat |
| Goal line (one tap) | under the twists | the card's last row |
| Supply Pods (opens the pods sheet; the pod opens on the card) | top of the side column | Supply Pod card, right half |
| Patrol (opens the Patrol page; red dot; NEW once) | side column, from stage 6 | Patrol card, left half, from stage 6 |
| Gifts (red dot, leads to the right Store tab) | side column slot | shortcut row, right place, from stage 2 |
| Research Lab (ring, LAB / time / DONE tag, dot, NEW once) | side column slot | shortcut row, middle place, from stage 16 |
| Recruit Beacon (count badge, glow while beacons wait, red dot) | bottom left beside FIGHT | shortcut row, left place, from stage 11 |
| FIGHT (Fuel cost, never lost while a page changes) | round, low centre | wide gold button above the bar |
| Come-back gift and earned Fuel flying to the counters | to the pills | to the same counters |
| Unlock moments, hero gift moment, stage offer moment, crash resume question, Map guide | unchanged | unchanged |
| Season Pass, Starter Pack | already in the Store (A8) | unchanged |
| The Ascend arrow on the Heroes tab, the bottom bar | unchanged | unchanged |

## Checks

- **SMOKE OK (0 failures).** A new block "HOME V4" in `tools/dev/smoke.gd` builds Home inside a 480 x 800 / 960 /
  1100 (and 600) screen and checks: the six zones in order with nothing over another; the top bar about 76; FIGHT 64
  high across the 16 margins, just over the bar, **in the same place for the new player, mid game, boss and full
  states and with an event strip**; the world never under 140 and **all of a tall screen's extra height going to it**;
  Patrol and the pod as equal cards side by side with Luna's picture at least 64 high and no gold; the far battle
  standing in the world's zone; the short-screen cuts at 800; every Home button at least 50 x 50 at each height; the
  mission card holding the stage, a labelled Map, the arrows, Standard / Elite, Enemies, the element chip, today's
  twists by name and the goal; the currencies in fixed slots with no box; the profile left and the menu right; FIGHT
  still at rest, its Fuel cost, the one gold button, answering its launch and stopping again; the event strip taking
  room from the world only; the new player's hidden controls and bigger world; the boss in the world and "Boss" on the
  card; "Strong here" in words; the middle scrolling at 480 x 600 with FIGHT still on screen; hub.gd's old colours
  gone and its old names on the tokens; `UIStates.icon_button` a TapButton; an empty old save opening Home.
- Checks this change made wrong, updated: HOME A8's side column (now the shortcut row's fixed slots Recruit, Lab, Gifts
  that never move, and the operations row's Patrol and Pod halves); "the pods button carries its word" (now the pod
  card's name); "the beacon stands on the left, opposite the pods" (now: in its shortcut slot, covering nothing).
- **Touch audit:** 0 small on Home (960 rich save; 800 fully unlocked save).
- **Long check: MODES OK, 78 of 78** (modes_check.gd, own save folder, after the last code change).
- Motion: no new tween; the pod card's little bump on opening now goes through Motion (one tween fewer in hub.gd).
  FIGHT's press and launch are drawn by the button itself and stop at once at rest.

## NOT checked / left for later

- **No real phone.** Sizes are game units (50 units is about 48 dp on Rudy's S25 Ultra); no finger has tried them.
- **Nothing heard.** No sound changed.
- The event strip is a stand-in for the pictures only; the live-event system is LATER.
- Rudy has not seen any of it. Luna has not reviewed it.
- The Strip / Portraits choice is still the A/B test (both work in the card).

**Ideas seen while building (PROPOSED, not built):**
- Collect All on Home (game-wide review direction; where it lives is open).
- A Patrol card painting and a horizon haze band per planet (ChatGPT: "wait until this build has been seen"). The
  Hive and Scrap horizons are dark in the pictures, a haze would help them.
- Planet brightness per planet (the crown is the same strength everywhere).
- Boss state: a stronger feeling (for example a warmer light on the horizon) once Rudy has seen this one.
- The Patrol card could show its loot as icons instead of words.
- A compact form of the shortcut row (smaller words) if the planet's rim behind it feels crowded on Rudy's phone.

**Questions for Rudy:**
1. The Supply Pod card shows from stage 1 (Pods did in dev481 too). Acceptance check 7 says the first Home is "only the
   first-fight goal and FIGHT": should the pod card wait until the first win?
2. The threat chips ("Boss", "Armoured", "Swarm") are words that were only in the Enemies sheet before. Keep, or
   leave the threat to the enemy faces?
3. Elite no longer has purple in the interface (tokens). Happy with the purple world hue and the "ELITE" word only?
4. FIGHT is now a wide bar (the spec's 64), the round "Reactor" disc is gone. Does it feel as inviting on the phone?
5. The shortcuts sit over the lower rim of the planet. Fine, or would you rather have them lower, beside the horizon?
