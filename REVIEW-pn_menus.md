# REVIEW pn_menus: reward boxes say less; menu taps and freezes (10 Dec)

From Rudy's play notes of 10 Dec (dev485, his phone), numbers 11 and 12:
"sometimes clicking through the menus I'd get a short freeze or short stutter, or I'd have to click twice" and
"it says what you're getting in Patrol, and then it says now you have this much. It doesn't need to say that."

Everything below was measured on this PC with scripted touches. NOTHING was tried on a phone.
Pictures and the raw numbers: `captures_review/pn_menus/` (before_* and after_*).

## 1. Reward boxes: what you got, nothing else

Before: every reward tile had a third line, "Now 16.5k", "Now 31", "Now 4".
After: the tile shows the picture, the amount (x250) and the name. The NEW tag stays. A hero's shard bar (12 / 20
toward his next star) stays, because it says how far the next star is, not how much you hold.
The picture in the tile is a little bigger, to use the room the line left.
No amount was changed.

It was ONE place in the code (the shared reward tile, `Rewards.tile` in rewards.gd; the switch is
`Rewards.SHOW_HAVE`, now false). Every reward pop-up uses that tile, so all of these changed together:

| Where | What shows it |
| --- | --- |
| Patrol: Collect and Claim again | the "Patrol" card |
| Quests: Daily bonus / Weekly chest | the bonus card |
| Store: Daily gift, Day prize, free packs, gift codes | the card |
| Store and Home: every pod opening (1 or 10), the 30-day gift pod | the summary sheet at the end of the opening |
| Season: tier rewards | the "Season rewards" card |
| Modes: Event reward | the card |
| Expedition: prize / stages cleared | the card |
| Spin: Jackpot | the card |
| Campaign: Star chest | the pod opening's summary |
| The fight's win screen | its reward tiles (so the fight end screen has fewer words too) |

Checked and left alone, because they are not reward boxes:
- small claims (a quest, a deal): icons fly to the counters, no words at all;
- the Recruit Beacon reveal: no "now" text, only the shard bar filling;
- "You have 12" in the Forge, in "Where do I get this", on the Elements chart; "Have 3" on a Store shelf row;
  "(You have 360.)" when you confirm a crystal purchase; "Now: ..." on the weapon compare. These tell you what you
  hold BEFORE you spend. Say if you want those gone too.

## 2. Taps that did nothing, and the freeze

I wrote a test that taps like a thumb does (tools/dev/tap_storm.gd): on the name under an icon, beside the icon,
with a small sideways slip, right after a page opens, quickly one after the other.

### Three causes found and fixed

**a. The bottom bar: only the icon was a button.**
The button was the 56 x 56 square of the icon. The bar draws a wider lit seat (68) and the tab's NAME under it.
A thumb on the name, or just beside the icon, hit nothing.
- Before: 15 of 35 taps lost (name, left end, right end of each tab).
- After: 0 of 35. The whole column of a tab, name included, now opens it. Same sound, same motion, same queue.

**b. Buttons inside pages that slide sideways: a small slip of the thumb cancelled the tap.**
Heroes, Store, Quests and Modes have pages you can swipe sideways. If the thumb slid more than 10 units sideways
while tapping (about 1.7 mm on your phone), the game decided "this is a swipe", cancelled the button, moved the
page a hair and let it spring back. Nothing happened: you tap again.
- Before: a tap with an 11, 13 or 15 unit sideways slip: 9 of 9 lost, on every button tried (hero tiles, Store
  cards, a 300-crystal price button, the quests' "Go").
- After: 0 of 9 lost at 11, 13 and 15. At 19 units it is a swipe, as it should be (9 of 9 do not press).
- How: sliding pages now take a touch after 17 units sideways instead of 10. Android itself does this (a pager
  waits twice as long as a list: 16 dp against 8 dp; 17 units is about 16 dp on your phone). Up-and-down scrolling is
  unchanged (10). Pages that are still sliding are caught at once as before. A swipe starts 7 units later; the page
  does not jump when it starts.

**c. The freeze: tapping a tab in Home's first seconds.**
Home reads the big pages from disk in the background after it shows. If you tapped Heroes before that was done,
the tap read the page itself and the whole screen stood still.
- Before: longest frame 2,414 ms (Heroes tapped a third of a second after Home showed). In the old probe: 1,965 ms.
- After: longest frame about 150 ms. The page still needs the same 2.4 s to arrive in that worst case, but the
  screen keeps moving, the tapped icon lights at once, and a second tap is kept, not lost.
- In real play the title screen already reads these pages while you look at the logo, so this bites only when you
  tap START and then a tab very quickly, or on a slow start. It happens at most once per start of the game.

### Numbers, before and after (this PC)

| Test | Before | After |
| --- | --- | --- |
| Bar, 5 spots on each tab (35 taps) | 15 lost | 0 lost |
| In-page button, thumb slips 11-15 units sideways (27 taps) | 27 lost | 0 lost |
| In-page button, thumb slips 0-9 units (14 taps before, 18 after) | 0 lost | 0 lost |
| Top tab tapped 1-24 frames after its page opened (15 taps) | 0 lost | 0 lost |
| Top tabs tapped 4 and 10 frames apart (52 taps) | 0 lost | 0 lost |
| Tab cells with a slipping thumb, sideways or down (74 taps before, 72 after) | 2 lost (a fault of the test: a cell on a page off screen) | 0 lost |
| Old bar test (menu_probe MP_TAPS: 40 taps, 12 quick pairs) | 0 missed, 0 wrong | 0 missed, 0 wrong |
| A real swipe (40 and 120 units) turns the page | 2 of 6 | 2 of 6 (the same: the swipe did not get worse) |
| First tap on Heroes, Home just shown: longest frame | 2,414 ms | about 150 ms |
| Whole storm | 17 of 176 lost (in-page slips not yet in it) | 0 of 219 lost |

Frame times when changing page (longest frame, ms; 16-17 is perfect on this screen):

| Change | Before, first time | After, first time | Second time (both) |
| --- | --- | --- | --- |
| Heroes tab | 1,965 | 112 | 59-67 |
| Store tab | 72 | 50 | 25-35 |
| Modes tab | 95 | 89 | 69-81 |
| Quests tab | 51 | 52 | 36-37 |
| Campaign (page) | 183 | 183 | 41 |
| Research / Season / Settings | 50 / 38 / 18 | 49 / 37 / 17 | 22-25 / 30-33 / 17-18 |
| Back to Home from a page | 78-89 | 80-85 | the same |
| Heroes sub-tabs Base / Drone / Forge | 28 / 39 / 41 | 26 / 39 / 36 | 17-18 |
| Every other sub-tab (Store, Quests) | 17-18 | 17-18 | 17-18 |

### What I looked at and did NOT change

- Page changes (flow.gd): taps are blocked only while the dark veil closes and is shut (about a quarter second);
  the new page takes touches as soon as it is built. Already right.
- Bar taps during a page change are already kept and carried out after (0 lost at any speed).
- The press animation never blocks a button. No double-tap guard with a long window was found.
- A tap on a list that is still gliding only stops the list (like every phone). Kept.
- The one long frame when a tab opens (Heroes about 60, Modes about 70-80 ms here; a phone is slower) is the page
  being built. It happens before anything moves, by design. Making those two pages cheaper to build is real work
  on its own; not done here.
- Coming back Home from a full page costs one frame of about 80 ms each time. It falls while the veil is shut, so it
  is not seen, but it makes the change a little longer. Not changed.
- Campaign's first open: 183 ms, under the veil. Not changed.

## Files

- rewards.gd (the tile; `SHOW_HAVE`), chest_reveal.gd (comments only)
- hub.gd: `_nav_bar_input` / `_nav_col` (the whole column), `_load_page` / `_page_waits` (no freeze), the warm-up
  now uses the same loader
- gesture.gd: `PAGE_SLOP`, `page_axis()`; tab_pager.gd and tab_strip.gd use it
- tools/dev/tap_storm.gd (new test), tools/dev/menu_probe.gd (waits for a page read in the background)
- tools/dev/smoke.gd: "pn_menus:" checks at the end
- whats_new_history.gd: regenerated with the project's own tool (tools/make_whats_new.gd). The quick check was
  failing on main since dev485 because the dev485 block was missing from it; nothing else in it changed.

Quick check: SMOKE OK (0 failures). The long check (modes_check) was NOT run: nothing in a fight was touched except
that the win screen's reward tiles lost their "Now" line.

## NOT checked

- A phone. All numbers are from this PC, which is much faster than a phone: the freezes are longer there, and
  whether these three causes are the ones Rudy felt can only be told by playing.
- The bar's new touch area with the phone's gesture bar at the bottom of the screen.
- How swiping feels with the later start (17 instead of 10 units). It is Android's own distance, but only a thumb
  can judge it.
- Reward pop-ups were looked at in three captures (a 3-item card, a 7-item card, a pod summary). The others use the
  same tile and were not each opened.
- Sound and haptics.

## Open questions for Rudy

1. A hero's shard bar on a reward tile ("12 / 20" toward his next star): keep it (as now), or remove that too?
2. "You have N" where you SPEND (Forge, Store shelf, crystal purchase): keep, or shorten there as well?
3. After playing: do you still have to tap twice anywhere? If yes, tell me which page and which button; the new
   test can be pointed at it.
4. If Home's first seconds still feel stuck on the phone, the next step is to make the title screen wait until the
   four tab pages are read (a slightly longer logo, no wait later). Want that?

## Review (10 Dec, independent reviewer; branch review-pn_menus; full text in REVIEW-rv_pn_menus.md)

Verdict: **good to merge.** I read the whole change, ran the builder's tests again on the old and the new code, and
tried to break it. The builder's numbers hold. Two small things fixed, one test corrected.

- Checked again on this PC, old code against new: bar 15 of 35 lost -> 0; in-page slips 27 of 27 lost -> 0; first
  Heroes tap, longest frame 2,179 ms -> 151 ms. Whole storm 0 of 219 lost. Also no real loss with Reduce motion on, on a
  fresh save, on an old small save, and on an 864-wide screen.
- Reward boxes looked at in my own pictures (Patrol, Daily bonus, a ten-pod summary, the win screen; 480 and 864
  wide): no "Now" line, nothing cut off, the name still fits.
- Nothing outside the menus changed: no fight file, no amount, no unlock. Quick check SMOKE OK; long check
  MODES OK 78 of 78.

Fixed in the review:
1. A pop-up of Home's own (a new hero joins, a stage offer, what is new) could come up while a tab tap was waiting
   for its page, and the page then slid in UNDER the pop-up. Now the pop-up keeps Home under it and the tab tap
   gives way; the bar works again as soon as the pop-up is closed.
2. A script error when Home was replaced in the same instant as a tab tap (it was there before this work; the new
   test found it).
3. The tap test counted a LATE first page as a lost tap when run without its first part. Corrected.

Still open (unchanged): nothing was tried on a phone.
