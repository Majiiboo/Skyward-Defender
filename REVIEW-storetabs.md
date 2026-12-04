# Store tabs and real-money stage offers (2026-12-04, label storetabs)

Rudy: "Parts, Special and Looks sit at the bottom of the Store tab and nobody finds them." And: stage offers
should cost real money, never crystals.

## 1. The Store has top tabs now

Before: three tabs (Store, Offers, Event). The Store tab was one long list: daily gift, pods, coins, then a
"Supplies" header with Parts / Special / Looks pills right at the bottom, under the fold.

After: the top strip reads **Store | Offers | Supplies | Looks | Crystals | Event**, names only (no icons: with five
or six tabs there is no room for icon and name, and the strip would then show the closed tabs as icons alone,
which is exactly the "nobody finds it" problem).

| Tab | What is on it |
| --- | --- |
| Store | Today's daily gift card (its "Day 1 of 30" opens the 30-day drawer, as before), the three pods, "Have a code?" as the last line |
| Offers | Daily (daily pack, Daily Spin, today's deals) / Weekly / Monthly / Stage, unchanged |
| Supplies | Sub-tabs Coins (Coin Pouch, Coin Crate, Speed Pack) / Parts (once the Workshop is open) / Special (essences, barrels, rotors, lens) |
| Looks | Every hero skin and colourway, 300 crystals each; a tile opens that hero's Looks drawer, as before |
| Crystals | The real-money crystal packs and the Starter Pack |
| Event | The event store, unchanged |

- Every item and every price is the same as before; things only moved.
- A tab with nothing in it is hidden, not greyed: Looks while no look is for sale, Crystals while real purchases
  are off (today), Event while the weekly event is closed. So today a player sees five tabs at most.
- Tabs are the house TabStrip + TabPager: tap or swipe sideways, each page is built once and kept, and each tab
  (and each Supplies / Offers sub-tab) remembers where it was scrolled (ScrollMemory keys `store/<tab>/<sub>`).
- The NEW chip for Looks now sits on the Looks tab itself; Parts keeps its NEW chip on its sub-tab.
- Links into the Store were re-pointed: the Event store button in Modes opens the Event tab (index 5 now); Home's
  crystal counter opens the Crystals tab (it falls back to the Store tab while that is hidden); "where do I get
  this" sends coin packs, parts and specialty items to Supplies.
- Room for more: a new tab (Exchange) is a name in `TAB_NAMES` plus a `T_` number and its fill.

## 2. Stage offers are real money only

Before: every fifth stage opened a bundle priced in crystals (about half its worth: 85 crystals at stage 5, 495
at stage 60), with a code comment "until Google Play billing exists".

After (stage_offers.gd):
- Each offer has a store price by stage band, the same tier style as the crystal packs:

  | Stages | Price | Worth (crystals) | Worth per dollar |
  | --- | --- | --- | --- |
  | 5-10 | $0.99 | 170-236 | 172-238 |
  | 15-20 | $1.99 | 345-399 | 173-200 |
  | 25-35 | $2.99 | 453-616 | 151-206 |
  | 40-45 | $3.99 | 670-779 | 168-195 |
  | 50-55 | $4.99 | 833-887 | 167-178 |
  | 60 | $5.99 | 996 | 166 |

  The best crystal pack gives 90 crystals a dollar, so a stage offer is still about "half off", the best rate in
  the game, as it always was.
- They follow exactly the crystal packs' switch (BuildInfo.REAL_PURCHASES). While it is off (today):
  no Stage sub-tab under Offers, no "Stage N offer" moment on Home, no red dot for one, not listed in "where do I
  get this", no NEW chip. Nothing for real money is shown at all, as with the crystal packs.
- While it is on: the Stage sub-tab shows each bundle with its dollar price; a tap says "Opens with the Google
  Play release", exactly what a crystal pack tile does today. The crystal packs have no dev-mode stand-in
  purchase, so the stage offers have none either.
- `StageOffers.buy` no longer takes crystals: it is now the "deliver after a real purchase" step the billing code
  will call. Home's announcement text says "Worth 779 crystals, yours for $3.99".
- An offer opened while the switch is off is not lost: it waits, and the newest one is announced once billing
  is switched on.

## Checked

- SMOKE OK; smoke now checks: an offer never takes crystals, prices only go up with the stage, each offer is
  worth at least 1.5x the best crystal pack per dollar, no announcement while real purchases are off, the Gifts
  button leads to Offers > Stage only while offers are on sale.
- tools/dev/modes_check.gd: MODES OK, 78 of 78 (own save folder skybound_sim_storetabs).
- Pictures at 480x1040 and 480x960 in captures_review/storetabs/ (before_*, after_*, and realon_* with the switch
  flipped on for the picture only, then flipped back): the six-tab strip fits at 480 wide with every name
  readable; Supplies, Looks, Offers, Event and the Stage list look right.

## Not checked

- On a phone (touch, swipe between six tabs, frame times).
- The real billing path: none exists yet; when it is wired, the Stage tiles must call it, and on success
  `StageOffers.buy`.
- The price ladder is my pick (taste question for Rudy: cheaper at the top end, or a $6.99/$7.99 step for 55-60?).
- tools/dev/economy_check.gd was edited (stage offers are no longer a crystal sink) but not run.

## Fixed after review

- "Where do I get this" sent parts and specialty items to Store > Supplies > Coins (the sub-tab a plain
  Supplies link opens), a page without the item. Now sources.gd names the sub-tab that sells it
  ("supply_kind" meta: Parts for Alloy / Cell / Core, Special for Essences / Barrel / Rotor / Lens) and store.gd
  opens that sub-tab by name, so the link stays right whether the Workshop (and so Parts) is open or not. The coin
  pack line still opens Coins. Checked headless: each item's Go link carries the right name.
- tools/dev/capture.gd: CAP_META now also takes a name (`supply_kind=Parts`), not only numbers.
- Pictures in captures_review/storetabsfix/ (480x1040 and 480x960): before_* = what the old link showed (Coins),
  parts_* and special_* = the new links land on the page with the item.
- Left as it was: with the Workshop still closed, a part has no Parts sub-tab to show it, so its link falls back to
  Coins (as before; the part is not on sale then).
- SMOKE OK; MODES OK 78 of 78 (own save folder skybound_sim_storetabsfix).
