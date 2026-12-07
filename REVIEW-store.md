# Store rebuild (7 Dec 2026)

Built from SETTLED-2026-12-07.md, section "Store", on top of the homeinfo and modes work (the Fuel card, the Crystals tab
that always shows, the coin tap, and the shared reward picture `Rewards.token_sheet`).
Quick check: SMOKE OK (0 failures), with a new block "STORE 7 DEC".
Pictures were taken at 480 x 960 on the PC (captures_review/store/, not in git).

## What changed

### Six tabs became five: Pods | Supplies | Looks | Crystals | Event

| Tab | What is on it now |
|---|---|
| **Pods** | <ul><li>The Daily gifts card (the 30-day drawer opens from it, as before)</li><li>The three pods as wide cards</li><li>The Beacons link</li><li>The stage bundles: one-time tiles that appear when earned and disappear when bought. Hidden while real purchases are off, as before.</li><li>A small "Have a code?" at the foot</li></ul> |
| **Supplies** | <p>One scrolling page in sections. Each time-boxed section header says how long is left ("Ends in 5 h 16 m", never a clock time):</p><ol><li>**Today**: the free Daily Pack first, then the Daily Spin, then the three deals.</li><li>**This week**: the free Weekly Pack.</li><li>**This month**: the Season Pass as a wide banner, then the free Monthly Pack.</li><li>**Coins**</li><li>**Fuel**</li><li>**Parts**</li><li>**Special parts**</li></ol> |
| **Looks** | Tapping a tile opens a small preview sheet right there: a big picture, the hero and the look, and one gold BUY. If he has enough Look Shards, "Use 250 Look Shards" is the second button. A look he already owns says WEAR IT. There is no more jump to the Heroes page. |
| **Crystals** | <ul><li>The Starter Pack as a wide card</li><li>The six crystal packs, each with "First time: +330, once"</li><li>The Speed Pack</li></ul> |
| **Event** | The event store. It shows only while the weekly event is live, as before. |

The Offers tab is gone. Its Weekly and Monthly packs moved into Supplies, and its stage bundles moved into Pods.

### One tile everywhere
- **The tile:**
  - Three across, all the same height.
  - The name is on top, then the picture, with the count in the picture's bottom-right corner.
  - Under the picture is the limit, where one exists: "1/1 today", "4/4 today", "2/3 this week" (how many are left).
  - At the bottom is one price pill: FREE, the price, Claimed, Bought, Done, Sold out, or Coming soon.
- **Peek:** a small "?" in the picture's top-right corner opens the shared reward sheet ("Inside"). It is on anything with contents: the free packs, a deal with two things in it, and the stage bundles.
- **Wide cards** are kept only for the pods, the Season Pass and the Starter Pack.
- **The Event tab** uses the same tiles. "2 left this week" became "2/3 this week".

### Honest prices
- **"was N" on a deal** shows only where N is a real price: what the same parts cost in Supplies today (struck through). That leaves "2 Cores + 4 Cells was 54", "8 Plasma Cells was 48" and "3 Void Cores was 45".
- **Deals with no "was":**
  - Coins: the bigger coin packs are cheaper than the "was".
  - Hero shards and Season XP: they are not sold on their own.
  - Coin-priced deals: nothing else is sold for coins.
- **Shouting removed:** the "-34%" chips on deals and the "+67% bonus" lines on the crystal packs are gone.
- **First-buy bonus:** the first time a crystal pack is bought, it pays its crystals twice, once per pack.
  - It is kept in the save flag "crystal_first".
  - `deliver_pack` in store.gd is what the billing path will call.
  - The line shows only while real purchases are on (or in a preview).

### Fixes
- **Speed Pack sold in one place:** the 300-crystal copy in Supplies is gone. The Crystals tile says "Owned" once he has it.
- **Every free timer turns at 00:00 UTC.**
  - Daily: the Daily Pack and the free Uncommon pod.
  - Weekly: the Weekly Pack, with the event week.
  - Monthly: the Monthly Pack, with the season's 30 days.
  - Before this, they waited a rolling 24 h, 7 days or 30 days from the claim.
  - A save in the middle of a wait never waits longer than before, only less.
- **Red dots:**
  - Pods: today's gift, a 30-day prize left for later, or the free pod.
  - Supplies: any free pack, the free spin, or Season Pass rewards waiting.
  - Looks, Crystals and Event sell only, so they have no dot.
- **Dead code removed:** the old chest crates, the old Offers, Shop and Exchange pages, the keycard deal list, the sub-tabs, and the old tile and price helpers. store.gd went from 3,079 to about 2,500 lines.
- **One name:** the event store sold "2 Power Cores". It is "2 Void Cores" now, the name everywhere else (events.gd, one word).
- **sources.gd:** no longer reads the keycard list that was removed.

### Old links keep working
- The root meta "store_tab" still takes the old numbers, and maps them to the new tabs:

  | Old number | Old tab | Opens now |
  |---|---|---|
  | 0 | Store | Pods |
  | 1 | Offers | Supplies |
  | 2 | Supplies | Supplies |
  | 3 | Looks | Looks |
  | 4 | Crystals | Crystals |
  | 5 | Event | Event |

  So Home's coin and crystal taps, the Home pods, the quests and the "where do I get this" Go buttons, and the event page all land where they meant to.
- "store_tab" can also be a tab name ("Crystals").
- The old "offers_tab" opens a section:
  - 1: This week
  - 2: This month (the Season page's Back uses it)
  - 3: the stage bundles on Pods
- "supply_kind" still opens a Supplies section by name. "Sale" is Today.

## Smoke checks changed
- These checks follow the new page now:
  - the Supplies order (Today, This week, This month, Coins, Fuel, Parts, Special parts)
  - "Ends in"
  - the coin numbers in the tile corner
  - the Today grid (the Daily Pack first)
  - the tab dots (five, Supplies keeps the weekly pack's dot)
  - the homeinfo tab numbers (Supplies 1, Crystals 3)
  - the daily-deal price pill (one list now)
  - the keycard-not-sold loops (they read the part lists)
  - the "deals shown once" check (Pods holds none)
- The new "STORE 7 DEC" block checks:
  - the tabs and the old-number map
  - the midnight UTC timers, including that no old wait grows
  - the duration text
  - the Speed Pack in one place
  - the first-buy bonus paying once
  - "was" only where it is real
  - the Void Core name
  - the dead code gone
  - the old Monthly link opening This month
  - the three clocks
  - each section's free pack first
  - every tile the same height, three across
  - the "?" opening the reward sheet
  - one gold button
  - the Crystals tiles (first-buy line, Speed Pack Owned)
  - a look bought in place from its sheet

## Not checked
- Nothing on a phone (touch sizes of the small "?", scrolling feel).
- **Stage bundles:** they only show while real purchases are on, so they were not seen in a picture. Their tile is built the same way as the others.
- **Real money:** the first-buy bonus has no real purchase path yet. `deliver_pack` is tested by smoke only.
- **Not run:** the long check (modes_check) and economy_check. No fight code was touched.
- **Hub.gd still has the old numbers** in its "store_tab" values (the map handles them). The comment in season_page.gd still says "Offers > Monthly". These are other areas' files, so they were not touched.
- **Prices and amounts are unchanged.** The balance pass comes later.
- The "Have a code?" button is small and centred. Rudy may want it even quieter.
- Luna has not reviewed the build.

## Small taste questions for Rudy
- The limit reads "1/1 today" (how many are left of how many). Clear enough, or "1 left today"?
- A claimed free pack stays on the page, dimmed and saying "Claimed", until the section's clock runs out. Keep it, or hide it?

## Review (7 Dec, second pair of eyes)
Merged on top of main (5e70726 is in the history). Read against SETTLED-2026-12-07.md "Store". Pictures at 480 x 960
in captures_review/rv_store/ (kept out of the repository): every tab, Supplies at four scroll places, the "?" sheet, a
look's sheet, the old links (Monthly, Coins, Special parts, Stage), and, with real purchases switched on for the
picture only (not committed), the stage bundles and the Crystals prices.

**Every settled point is there:**
- Five tabs. Event shows only while the event is live. Looks shows only with something on sale.
- Pods is in the settled order.
- Supplies is one page with three "Ends in" clocks. They match the event week and the season, all at 00:00 UTC.
- One tile, 3 across, with the limit printed, one price pill, and a "?" on things with contents.
- Wide cards only for the pods, the Season Pass and the Starter Pack.
- "was" only where it is real. Checked by hand: 54, 48 and 45 are what the same parts cost in Supplies.
- No % chips. The first-buy line shows.
- The Speed Pack is sold in Crystals only.
- Looks are bought in place.
- Dots on Pods and Supplies.
- "Power Cores" is gone.
- One gold thing a screen held in every picture.
- No new art: Luna's pictures are used as they are.

**Fixed here:**
- **The "?" was a 24 px touch target on top of a buy button.** A near miss landed on the tile and bought the deal at
  once (deals under 100 crystals do not ask). The "?" now catches touches over a 44 px square; it looks the same.
- **A link to Coins left "Coins" cut in half under the tabs again.** The builder's fix let go after 10 still frames,
  before the rows above had settled when the first frames came quickly. It now follows for at least 40 frames and
  0.6 s. Picture checked.
- **economy_check.gd still read the removed keycard list** (STORE.KEY_DEALS): it would have stopped there. Removed.
  A short run (ECON_DAYS=2) goes through and still says no Epic Keycard is sold.
- **Home's Starter button opened Pods**, but the Starter Pack is sold on Crystals. This was already wrong before; the
  button only shows once real purchases are on. It opens Crystals now.
- The pod card said "Free again in 4h 57m" while Supplies says "4 h 57 m". One style now.
- Old comments in hub.gd, mode_page.gd, season_page.gd and goals.gd named tabs that are gone. They point at the map now.

**Checked and fine:**
- Every sender of the old store_tab / offers_tab / supply_kind lands right: Home's coin and crystal taps, Gifts, the
  stage-offer moment, goals, quests, sources, beacons, the event page, and the Season page's Back to This month.
- A free pack, a deal or a look cannot be paid twice by a double tap: each re-reads the save and checks first.
- A claim made before this change never waits longer.
- The first-buy bonus pays once per pack.

**Still open:**
- When billing is built, it must call deliver_pack once per purchase: a purchase delivered twice would pay its crystals
  again. Also, a cloud copy picked from before a purchase forgets that pack's first-buy bonus was used.
- tools/dev/swipe_probe.gd still expects the old Supplies sub-tabs. Its store part will report FAIL; nothing else.
- Seven stage bundles show at once for a player at stage 40 on the day real purchases open (one per fifth stage).
- The Patrol page (SETTLED "Patrol page") was not part of this build.
- Not run: modes_check. Nothing was checked on a phone.
