# REVIEW rv_pn_menus: the independent review of pn_menus (10 Dec)

What was reviewed: the builder's work on two of Rudy's play notes of 10 Dec (numbers 11 and 12): reward boxes that
said "Now 16.5k" under what you got, and menu taps that did nothing or froze the screen. His write-up is
REVIEW-pn_menus.md. Branch of this review: `review-pn_menus` (main + the builder's branch + my fixes).

**Verdict: good to merge.**

Everything here was measured on this PC with scripted touches. NOTHING was tried on a phone.
My pictures: `captures_review/rv_pn_menus/` (all looked at).

## What the builder changed, and whether it holds

| Claim | Checked how | Result |
| --- | --- | --- |
| Reward tiles no longer print "Now N" | Read the code; searched every script for "now / you have / total" lines; my own pictures of Patrol's card, the Daily bonus card, a ten-pod summary and the win screen, 480 and 864 wide | Holds. One shared tile, so every reward pop-up changed together. Amount, name, NEW tag stay. Nothing is cut off; the name still fits under the bigger picture (also a new automatic check) |
| No amount changed | Read the whole change against main | Holds. Only the tile's drawing changed. No fight, economy, unlock or save file is touched |
| Bar: a tap on a tab's name or beside the icon was lost | Ran his tap test on the OLD code, then the new | Old: 15 of 35 lost. New: 0 of 35 |
| A small sideways slip cancelled a button inside sliding pages | Same | Old: 27 of 27 lost (slips of 11, 13, 15 units). New: 0 of 27. A 19-unit slide is still a swipe. A real swipe turns the page as often as before (2 of 6 in his test, old and new) |
| The freeze on a first tab tap | Same | Old: longest frame 2,179 ms. New: 151 ms. The page still takes about 2.5 s to arrive in that worst case; the screen stays alive |
| Whole tap storm | Same | New: 0 of 219 lost |

Frame times of ordinary page changes: I did not measure them again (this PC was busy with other builds, so the
numbers would be noise). The builder's table says they are unchanged, and the code agrees: nothing in an ordinary
page change was touched.

## Tried to break it

| Try | Result |
| --- | --- |
| Reduce motion on | 1 "lost" of 219, the test's own fault (fix 3: a late first page); bar and in-page run again after: 0 of 80 |
| A fresh save (nothing unlocked) | the same: 1 of 170, then 0 of 80 |
| An old, small save | 1 "lost" of 215, the same first tap; not run again after the test was corrected |
| 864 wide | 0 of 167 lost; reward boxes and the bar look right |
| Tap Heroes, then Store, while Heroes is still being read | Store opens (the later tap wins) |
| Tap Heroes, then FIGHT, while Heroes is still being read | No fight starts, no Fuel is taken (60 -> 60), Heroes opens |
| Finger down on HEROES' name, lifted on MODES' name | Nothing opens (right) |
| The same name tapped twice quickly | The page is built once |
| The gap between two tabs, the far ends, the very bottom of the bar | The nearest tab opens. 2 units above the bar: nothing |
| A pop-up of Home's own arrives while a tab tap waits | WRONG before my fix 1, right after |

## Fixed in the review

1. **A page could slide in under a pop-up.** Home shows its own pop-ups about half a second after it appears (a
   new hero joins you, a stage offer, what is new). With the builder's change a tab tap may now wait up to 2.5 s for
   its page. If one of those pop-ups came up during the wait, the page arrived UNDER it: "A NEW HERO JOINS YOU"
   stood over the Store. Now the pop-up keeps Home under it and the tab tap gives way (the same rule the game already
   uses when a tab is tapped during a pod opening). The bar lights Home again and works as soon as the pop-up closes.
   Picture: `wait_moment_end.png`.
2. **A script error** when Home is replaced in the same instant as a tab tap. It was in the game before this work;
   the new tap test brought it out on a fresh save. The tap now simply stops.
3. **The tap test** (tools/dev/tap_storm.gd) counted a page that came LATE as a lost tap when it was run without
   its first part. It now waits for a page that is still being read.

Added: tools/dev/rv_taps.gd (the "tried to break it" taps above, repeatable), and "rv_pn_menus:" checks at the end
of the quick check.

## Checks

- Quick check: SMOKE OK (0 failures), with the builder's and my new checks.
- Long check, alone in its own save folder: MODES OK, 78 of 78.
- No fight file changed, so no fight trace was needed. The only thing a fight shares with this work is the reward
  tile on an end screen (no "Now" line there either).
- whats_new_history.gd: the builder regenerated it with the project's own tool; the only change is the dev485
  entry that was missing.

## NOT checked

- A phone. The freeze is longer there, thumbs are not scripts, and whether these were the causes Rudy felt is only
  known after he plays.
- The bottom of the bar next to the phone's own gesture bar: the whole bar is a touch area now, down to its edge.
- How a swipe between pages feels with its later start (17 units instead of 10).
- Sound and haptics.
- Each reward pop-up one by one (I opened four; all use the same tile).
- Main moved on while I worked (Rook's fight figure was merged). This branch holds main as it was at my start;
  run the quick check again after merging.

## Things to know (not changed)

- While a tab waits for its page (only in Home's first seconds), FIGHT and the Home buttons do nothing. That is the
  game's own rule during any page change; the wait is just longer in this one case.
- Inside sliding pages a tap now counts with a slip of up to 16 units. That includes price buttons. Big crystal
  spends still ask first.
- The Campaign map and the Expedition map still cancel a tap at 10 units, because there a slide moves the map. Not
  tested here.
- Rudy's wider request (Recruit Beacon as a big button or page, a Patrol-full pop-up, a daily-gift pop-up, polish
  of the other menus) is not part of this step.

## Open questions for Rudy

1. After playing the next build: is there still a place where you tap twice? Tell us the page and the button.
2. A hero's shard bar on a reward tile ("12 / 20" to his next star) was kept. Keep it?
3. "You have N" where you SPEND (Forge, Store shelf, crystal purchase): keep, or shorten too?
