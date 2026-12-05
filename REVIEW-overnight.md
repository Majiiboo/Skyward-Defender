# Overnight, 4-5 Dec 2026: what was found and fixed

The freeze was on (LONGEVITY-MAP.md): no new features, no balance numbers changed (but two Heat fixes made Heat
easier: see "Second look" at the end). Eight areas were checked by
reviewers; every bug below was confirmed against the code before it was fixed. Each area has its own file
(REVIEW-overnight-<area>.md) with the details. All eight are now in ONE branch and were checked together.

**45 fixes (43 different bugs: two were found by two areas each and are one fix now), 1 left for the phone.**
Nothing new on the fight screen.

## Fixed, by area

**Fight (3)** - REVIEW-overnight-fight.md
- The Evasive hero chip did nothing against a boss escort's dive (the dice were rolled every frame of the dive).
- Heat 10 could put about 130 bugs on screen at once. Now a Heat sky holds no more than stage 60's (about 68); the
  extra bugs still come, they wait their turn.
- The core-tap lesson could slow an AUTO fight to a crawl for an old save (yours). It now waits for you to play by hand.

**Heroes (3)** - REVIEW-overnight-heroes.md
- Anomaly weeks ("same kit for everyone") still used your own hero chips. Now everyone wears the default.
- The red "he can join" dot on the roster stayed after you unlocked the hero.
- Buying a hero chip did not redraw the hero panel.

**Research Lab (7)** - REVIEW-overnight-research.md
- The important one: a node that was running on your phone before "levels inside nodes" would finish as level 1
  only, so you would pay for levels 2 and 3 again. It now finishes the whole node. (The save review found the same
  bug; one fix.)
- Welcome back said "the research lab is free" when nothing could be started; the bench said "Lab busy" when it
  meant "Collect first"; a tap on the top bar's gap picked a hidden node; a cancelled touch (back-swipe) counted as
  a tap; two small speed fixes (the notch size and the Home badge).

**Economy (7)** - REVIEW-overnight-economy.md
- The 3-star daily quest said "Win untouched" (now "Win with 3 stars", the rule the game checks).
- Claiming a week goal right after Monday 00:00 showed coins flying that were never paid.
- Setting the phone clock back reset the beacon and Forge daily limits.
- "OPEN 10 MORE · 450" after a beacon opening (and "OPEN ANOTHER · 300" after a pod) spent crystals without asking.
- No Store-tab dot, and no CLAIM in the Gifts drawer, for a 30-day prize put off with "Later".
- The Store did not notice midnight (gift card and Daily Spin stayed "taken").

**Menus (5 of 6)** - REVIEW-overnight-menus.md
- A quick flick on a list right after a bar tap did nothing; a list could scroll under a pop-up.
- "Remove animations" still glided after a finger let go.
- A bottom-bar tap during a pod opening was lost (now it happens when the opening closes).
- Small: mouse-only list scroll (PC), hint watchers left behind on pages.

**Modes (6)** - REVIEW-overnight-modes.md
- Heat bugs on planets 1-3 were tougher than the "Like stage N" on the sheet (planet 1 about 1.5x). Now exact.
- Home's "Heat N is open" line could never be finished; it now opens that planet's Heat sheet.
- The Heat bug ceiling (same bug as the fight's, one fix).
- Expedition 1: a run saved on a dead-end stone by the old board could only be abandoned.
- Boss Rush and Horde said NEW BEST (and paid milestones) for a run that fought nothing.
- Expedition 1's mist jumped sideways after the map had rested.

**Saves (4)** - REVIEW-overnight-save.md
- Weapon reset on an old save paid back today's parts, not the Alloy, Cells and Cores you really spent.
- A fight resumed after a crash used the Heat picked now, not the one it was fought at.
- The old running Lab node (same as Research's).
- Dev mode left real progress behind in beacons, Heat, the Lab and hero chips.

**Menu looks (10)** - REVIEW-overnight-ui.md
- Research: the bench drawer was a big empty panel; tree names showed through the top bar; chips now a finger tall (44 px).
- Quests: three tabs were dark icons with no word (now icon + word on all four).
- Expedition 1's "Field works" tip covered the hero and named a stop that was not there.
- Level bars read "Lv.16 [full] 10"; Forge's two lines that seemed to disagree; Campaign's chest ring spilled over
  the card and its title was centred; a frozen "WAVE 1" behind the end card and a small "Auto next stage" tick;
  "What's New" spelt three ways.

## Not fixed, and why
- **A sub-tab swipe may hitch on its first frame** (menus). It takes a picture of the whole screen; on a phone that
  may cost tens of milliseconds. Not measured, and the real fix changes how pages build their sub-tabs: too big for
  the freeze without a phone measurement first.
- ~~Weapon refunds on YOUR phone's save~~: fixed after all in the second look (below).
- **Dev mode, older parts** (saves): free weapon, drone and building levels bought in dev mode still stay. Fixing it
  needs one rule for all of dev mode (for example, dev mode plays on a copy of the save): a bigger change.
- **No "pinch to zoom" tip on the Research overview** (looks): it would be new text.
- **Old pre-hero saves (Rook Lv.16 at 1 star)**: only the bar's wording changed; stars or a cap is your call (balance).
- **Balance**: no number changed, on purpose. But Heat got easier from two fixes and was not measured again (second
  look, below). See also "The balance pass".

## Checked together (this branch)
- The eight branches merged cleanly except where two of them fixed the same bug: the Heat bug ceiling (fight + modes:
  now one rule, both sets of checks pass) and the old running Lab node (research + save: one fix). The Research top
  bar keeps both its fixes (solid shade, now as tall as the bigger chips).
- Quick check: **SMOKE OK** (0 failures), with every area's new checks at the end.
- Long check: **MODES OK, 78 of 78** (every way into a fight, played to its end).
- Campaign balance unchanged (Heat was NOT checked: see the second look): stages 1-12, 6 fights a stage, by hand and on AUTO. By hand: stages 1-7 6 of 6, stage 10 boss
  3 of 6 (the "coin flip" of the balance plan). AUTO against the same test on last night's code, run side by side:
  the same within luck (stage 8: 4 of 12 now, 3 of 12 before; stage 10: 1 of 12, 0 of 12). The differences come from
  which cards were drawn. The kits were identical.
- Pictures looked at (480 x 960): Home, Heroes, Research, Store Supplies, Quests Week, a fight and its end card. All
  read right: Quests shows icon + word on its four tabs, the Research top bar is solid with finger-sized chips, the
  end card has nothing frozen behind it.
- Not checked: anything on a phone, and nothing was played by hand.

## Look at on the phone
1. Research Lab: if a node was running from before the levels update, collect it: it should finish ALL its levels.
   Also the bench drawer (closed and pulled up) and the solid top bar.
2. Tap a bottom-bar tab and flick the list at once; open a pop-up over a list and drag on it.
3. Swipe between sub-tabs (Base, Store, Quests): does the first frame hitch? (the one thing left open)
4. Quests: four tabs with icon + word. Store: the Gifts drawer and the tab dots.
5. A Heat fight at a high step: is the frame rate fine with up to about 69 bugs (a plain stage 60 reaches about 45)?
6. Open a pod, and tap the bottom bar while it plays: the tap should happen when it closes. If something comes up as
   it closes (a new hero, the reward cards, "Open 10 more?"), the tap is dropped and that stays.

## The balance pass
**BALANCE-PASS-PLAN.md** is the plan for the big balance pass (written tonight, no number changed). Its short
version: the pace is about right (stage 60 on about day 42), but the bumps are in the wrong places: the first boss
is a coin flip, stages 45-60 are a wall, the time after 60 is too easy, and four heroes cannot win stage 60. It ends
with six questions for you.

## Second look (5 Dec, morning)
A second reviewer read tonight's fixes and found ten slips. Eight are fixed, one is a wording fix, one stays open.
- **Weapon refunds on your phone's save: fixed.** The old-price note only ran for saves older than version 4, and
  dev465 had already brought your save to version 6. A new save step (version 7) notes it for every save that came
  over from dev462 or older. Not exact: weapon levels you bought in the day or so on dev465 count as old-priced too
  (the game has no record of which ones those were). A save started on dev465 or later is not touched.
- **A bar tap during a pod opening no longer tears down what comes up after it.** Before: tap the bar while a beacon
  opens, a new hero joins, and his "A NEW HERO JOINS YOU" card vanished a frame later; or "Open 10 more?" came up and
  the page changed under it, losing the purchase you just asked for. Now the tap still happens when the opening
  closes, unless the close put something up (a hero card, the reward cards, a question). Then the tap is dropped
  and what came up stays. "Open another" without crystals still waits for the next opening as before.
- **"Open another" for crystals keeps its short opening** after the new "Open 10 more · 900?" question (it played the
  long one).
- **The Heat sky ceiling is a hard one now.** It let 1 more bug through every time the sky was full, so a second
  group in the same moment and a Probe wedge's escort went over it (75 seen against 69). Now nothing comes past it.
- **Heat is easier than before tonight, and nobody measured it.** This report said "balance unchanged": that was
  only checked on stages 1-12. Two fixes changed Heat: planets 1-3 bugs now have the health their "Like stage N"
  says (planet 1 Heat 10 about 35% less health), and on planets 5-6 the ceiling means more Heat bugs make the fight
  longer, not the sky fuller. No number was changed back (the freeze); BALANCE-PASS-PLAN.md now says to measure
  Heat again before any Heat lever, and lists the ceiling as a lever (let it grow with the step, up to what a phone
  can draw).
- **The "Field works" tip on the Expedition board sits at the top now** (under the top bar and what you carry),
  not over the hero's start at the bottom. The first fix only stopped it showing on boards without that stop.
- **Research's top bar** is still solid (no tree names through it), with a quiet top-down shade instead of one flat
  colour (rule 7).
- **Still open: the sub-tab swipe picture** (menus, "Not fixed" above). It is not fixed on this branch; the menus
  count stays 5 of 6. It waits for a phone measurement.
- Checks: SMOKE OK (a "second look" block at the end checks each fix); MODES OK, 78 of 78. Not checked: a phone,
  anything by hand, Heat win rates.
