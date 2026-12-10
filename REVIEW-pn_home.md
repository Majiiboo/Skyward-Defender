# REVIEW pn_home: the two boxes on opening Home, and a big Recruit entry in the Store

10 Dec 2026. Rudy's play notes 18, 19 and 20 (PLAY-NOTES-2026-12-10.md). Branch `worktree-wf_278b39e6-9ac-3`, built
on dev485. Not merged, not pushed, no APK. Nothing here was seen on a phone.

## What changed, in plain words

### 1. Patrol full when you open the game (note 19)
When Home opens and the Patrol store is FULL (the same rule that makes the Patrol card say "Storage full"), a small
box slides up from the bottom:

- **Patrol is full**, with one line under it ("659 coins waiting", or "Loot waiting" when there are no coins).
- Gold **COLLECT**: the free collect, exactly the Patrol page's.
- Second button **Collect x2 · 5 Fuel**: the free collect AND the day's next "Claim again" in one tap, shown as one
  reward card. It costs what "Claim again" costs on the Patrol page (5 Fuel for the first of the day, 10 for the
  second) and uses up one of the day's two. The button is only there when a fill is left today and you have the Fuel.
- **Later**, or a tap outside, closes it.

No new prices, no new rewards: the box calls the Patrol page's own two functions.

### 2. Daily gift on a new day (note 20)
When Home opens and today's gift has not been taken, a box slides up with **seven days in a row**: the week of the
30-day gift track you are in (days 1-7, 8-14, 15-21, 22-28; on days 29 and 30 it shows 24-30). Days taken show a tick,
today's has the gold edge, the mystery pod days show the pod with "?".

- Tap **today's day**, or the gold **CLAIM**, to take it. You get the same reveal as in the Store (the small reward
  card on a plain day, a pod opening on a mystery day).
- **Later**, or a tap outside, closes it. The gift then waits in the Store as before (the Gifts button keeps its dot).

The day cells are the Store's own (the same drawing as the Store's gift card and its 30-day drawer) and the claim is
the Store's own claim. To share them, that code moved out of store.gd into a small new file, daily_gifts.gd; the
Store now calls it. What each day pays is untouched.

### Order and manners of the two boxes
- The gift box first. The Patrol box comes after the gift's reward card or pod has been closed (or straight away if
  there is no gift to show).
- Never before stage 1 is won. The gift box starts when the Gifts button appears on Home (stage 2 cleared), the
  Patrol box when Patrol opens (stage 6 cleared).
- Never on a visit that already showed something: the "Continue your fight?" question, the new-hero moment, a stage
  offer, or a "new system unlocked" moment. On such a visit no box comes at all; they come the next time Home opens.
- Never over a pop-up, a pod opening or a tab. If the Campaign map guide (the box with the pointing hand) is up, the
  boxes wait until you tap GOT IT, then come.
- Each box shows **once a day**. Once it has been shown, it is not shown again that day, whether you closed it or
  used it. Two new notes in the save remember this ("box_gift_day", "box_patrol_day"); an old save simply does not
  have them yet, which means "not shown yet".
- "Opening the game" here means every time Home opens (also when you come back from a fight). Because each box shows
  once a day, in practice you see each at most once a day, on the first quiet Home.
- Reduce motion: the boxes are the house sheet, which already follows that setting.
- This takes back the 5 Dec rule "no sheet on opening" for these two boxes only, because Rudy asked for them by name.

### 3. Recruit Beacon: a big entry in the Store (note 18)
Recruit already HAS its own full page (title RECRUIT, Back, the two doors Recruit / Stellar, Pick wanted, the luck
counter, Odds, OPEN and OPEN 10). What was small was the way in from the Store: one thin "Beacons · 3 →" line under the
pods. Now:

- The **first thing on the Store's Pods tab** is a wide picture card, 210 tall: Luna's beacon platform (the disc with
  its cyan ring, cut from her platform picture) with her beacon standing on it, glowing while beacons wait and
  wearing its count badge, as on Home. Words: **RECRUIT**, one line ("3 beacons ready" in gold, or "Call new heroes"),
  and "OPEN ›". A tap anywhere on it opens the Recruit page; Back returns to the Store.
- It is not gold (the page keeps its one gold button) and it shows no price and no odds: all of that stays on the
  Recruit page, unchanged (prices 50 / 450 and 120 / 1,080 crystals, the daily limits, the luck counter, the history,
  the odds sheet, the money line, the Belgium rule).
- Nothing was drawn in code: the card only places, crops and fades Luna's two pictures.
- The banner appears from the stage the beacon appears on Home (stage 11 cleared, or as soon as you have opened a
  beacon). **Before that the Store looks exactly as it did**, with the small link under the pods. Reason: the
  first-hour ladder deliberately keeps Recruit out of the first minutes; a big banner on top of the Store from minute
  one would undo that. This is one line to change if Rudy wants it from the start (question 1).

### One thing outside the three notes
The quick check failed before I changed anything: the "What's New" history file had not been regenerated for dev485.
I ran the project's own tool for it (tools/make_whats_new.gd); it added the one dev485 line. Nothing else changed.

## Before / after (pictures in captures_review/pn_home/, not in git)
| What | Before | After |
|---|---|---|
| Store, 480 wide | before_store_480.png | after_store_480.png |
| Store, 864 wide | before_store_864.png | after_store_864.png |
| Store before stage 11 (unchanged, small link) | - | after_store_early_480.png |
| Recruit page (not changed) | - | recruit_page_480.png, recruit_page_864.png |
| Home, gift box | before_home_480.png | gift_box_480.png, gift_box_864.png |
| Home, Patrol box | - | patrol_box_480.png, patrol_box_864.png |
| Home, third opening the same day: no box | - | third_open_no_box_480.png |
| A new-hero moment took the visit: no box | - | moment_first_no_box_480.png |
| The map guide is up: the boxes wait | - | guide_first_no_box_480.png |
| After CLAIM / after Collect x2 | - | gift_claimed_480.png, patrol_x2_480.png |

I looked at every one. The banner fills the card on a phone; on a wide screen the picture keeps its shape at the right
and fades into the card on the left, never stretched.

## Files
- daily_gifts.gd (new): the shared day cell, mystery pod picture, today's claim, and "which seven days".
- store.gd: the three gift functions now call daily_gifts.gd; `_beacon_banner()` and the small `BeaconBanner`
  picture class at the end; `_fill_pods` puts the banner first.
- hub.gd: the section "PN_HOME" at the end, and four lines in `_ready` that start it.
- tools/dev/smoke.gd: `_check_pn_home` at the end (19 checks); one older check now accepts the banner or the link.
- tools/dev/save_pn_home.json, save_pn_home_early.json: the two made-up saves for the pictures.
- whats_new_history.gd: the regenerated dev485 line (see above).

## Checks
- Quick check: SMOKE OK, with the new "pn_home:" checks (when each box is due, once a day, old saves, the manners,
  seven cells with one to tap, the Patrol box pays only through patrol.gd at its price, the banner's place, size and
  picture, Recruit's prices and limits unchanged).
- The long check (modes_check, every way into a fight) was NOT run: nothing in a fight changed.

## What was NOT checked
- Nothing on a phone: how the boxes feel on opening, the timing (they come 1.5 seconds after Home opens), the blur
  behind them, touch.
- The boxes with a real finger: closing by a tap outside and by the phone's Back were not pressed by hand (they are
  the house sheet's own behaviour, used all over the game).
- Days 14 and 30 from the Home box (the days with a choice of chip or hero): by reading only. After the pod, Home goes
  to the Store, where the choice waits at the head of the gift row. Not played.
- A mystery pod day (day 7) claimed from the Home box: not captured (it is the Store's own pod opening).
- Reduce motion with the boxes: not captured.
- The sheet's "Later" button is 40 tall and the second button 44 (the house sheet's sizes everywhere in the game),
  under the 50 the brief asks for. I did not change the shared sheet. The gold buttons, the day cells and the banner
  are all 50 or more.
- On an 864 x 960 screen the Recruit page's disc is cut by the bottom buttons (recruit_page_864.png). That is how the
  page was before; I did not touch it. A real wide phone is taller than that picture.

## Open questions for Rudy
1. **The banner before stage 11.** Now: hidden until the beacon appears on Home, the small link until then. Want the
   big banner from the first minute instead?
2. **"Collect x2 · 5 Fuel".** On the Patrol page the button says "Claim again". In the box one tap does both (collect,
   then claim again), so I called it "Collect x2". Keep, or another word?
3. **Shown once a day, even if you close it.** If you tap Later on the gift box it does not come back that day (the
   Gifts button still has its dot). Is that right, or should it come back on the next opening until you claim?
4. **After a moment, no box that visit.** If Home opens with a new-hero moment or an unlock moment, the boxes wait for
   the next time Home opens (the old rule "never two sheets in a row"). OK?
5. **Coming back from a fight counts as "opening".** The boxes can also appear when you return to Home from a fight
   (still once a day each). Or only on a true start of the app?
6. **Seven days = the week of the 30-day track.** On day 9 the box shows days 8-14. Or would you rather see "today and
   the next six"?
7. **Recruit page.** It already was a full page, so I left it alone. Anything on it you want changed?

## Review (10 Dec 2026, second look; full write-up in REVIEW-rv_pn_home.md)
**Good to merge.** An independent reviewer read the whole change, ran the quick check (SMOKE OK) and the long check
(MODES OK: 78 of 78), and played the boxes and the banner with real taps on the PC at 480 and 864 wide: fast double
taps pay once, a tap outside and the phone's Back close without paying, no box for a new player, an old save works,
nothing comes back the same day, day 14 from the box ends in the Store with its choice waiting.
- Fixed: under Reduce motion today's gift cell still swelled; it now stands still (gold edge kept).
- Not a problem after all: the "Later" and second buttons look 40 / 44 tall but answer to a finger over 50 (touch_pad.gd).
- Nothing outside the task changed (no fight, economy, reward, price or unlock-order file touched).
- Still open for Rudy: the questions above, plus "659 coins waiting" pays 775 (salvage is added on collecting).
