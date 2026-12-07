# Patrol page (7 Dec 2026)

Built from SETTLED-2026-12-07.md, section "Patrol page". Quick check: SMOKE OK, with a new "PATROL PAGE" block.
Pictures at 480 x 960 on the PC (captures_review/patrol/, not in git).

## What changed

| | Before | After |
|---|---|---|
| Where | A pop-up sheet on Home (hub.gd `_patrol_open` / `_patrol_fill`) | Its own page, `patrol_page.gd` / `patrol_page.tscn`. The Home Patrol drone opens it. Back (and the phone's Back) go to Home. |
| Top | A small drone picture and "Stage 20 · Rust Fields" | A wide header: our Patrol drone (Luna's drone pieces, rotors spinning) bobbing over the planet of your best stage (Luna's sky and planet pictures for that planet). |
| Why | Nothing | "Patrol", then "Stage 20 · rises with every stage you clear", then "Clear Stage 21 to raise your rates". On stage 60 only the first line. |
| Rates | "An hour here brings" and up to four small chips | One strip: coins an hour and one headline item an hour (the rarest item that comes at least every two hours; today that is Alloy at every stage). |
| Store | A thin bar and "7h 20m / 12h" | The 12 h store in THREE parts: full speed 3 h, half speed 3 h, a quarter 6 h, with 3 / 2 / 1 small arrows on them. It fills left to right. "7h 20m of 12h" at its end, or a gold "Store full" (and the bar turns gold). |
| Loot | Chips that wrapped onto lines | TEN fixed slots in two rows: dark metal tiles, the item's tier as a coloured light on the frame, the count in the corner. They fill as loot lands, plainest first (the house order), empty ones stay dark. A tap on one names it. |
| Buttons | Gold COLLECT, "Claim again ⚡5", Close | Gold COLLECT (free, any time, greyed while nothing whole is stored) and dark "Claim again · ⚡ 5 Fuel" (then 10) with a small "2 left today" / "1 left today" badge; "Back tomorrow" when both are used. |
| Also | | Your Fuel shows top right. The page looks again every 30 s (one wave), so loot lands while you watch. When the drone has farmed all a day allows, a small line says "The drone rests until tomorrow." |

Rules NOT changed: patrol.gd and energy.gd are untouched. Collect is free and not counted, two fills a day (5, then 10
Fuel), no crumb COLLECT after a fill, the Home red dot (six hours stored) as before. After a collect or a fill the
same Rewards card shows as before.

Code: the whole old sheet (about 200 lines in hub.gd) is gone; `_patrol_open` now just changes to the page. The page
was added to the pages Home loads ahead (WARM).

## Smoke
- Updated: the PN5B Patrol checks now open the page (and also check the "2 left today" / "1 left today" badge and that
  it is gone at "Back tomorrow"); the Homeinfo check "the chips wrap" now checks the ten slots hold a full store of
  every kind and the page fits a 480 screen.
- New block "PATROL PAGE": Home opens the page and the old sheet code is gone; Back, the header, the rates, one gold
  button; the WHY line and the nudge on stage 20, no nudge on stage 60; "7h 20m of 12h" and "Store full"; ten slots,
  plainest first, a count in the corner; COLLECT lit / greyed; the coin rate is a wave's coins x 120 waves; weapon
  salvage alone still shows the coin slot with a "+".

## FOR RUDY: the WHY line is not true for coins
"Rises with every stage you clear" is true for every item (Alloy, Cells, Cores, parts, essence), but NOT for coins.
Patrol's coins an hour (patrol.gd, unchanged) follow the enemies of the stage, and later stages send fewer, tougher
bugs. Measured (coins an hour, no Research):

stage 10: 82 · 16: 138 (the most) · 20: 116 · 21: 91 · 25: 72 · 35: 51 · 41: 100 · 45: 71 · 50: 66 · 60: 72

So on stage 20 the page says "Clear Stage 21 to raise your rates", and stage 21 pays 91 coins an hour instead of 116.
I did not change it: Patrol's numbers belong to the balance pass. Two easy ways out for the balance pass: make Patrol's
coins grow with the stage (for example never less than the stage before), or change the line.

## Not checked
- Not on a phone: the touch sizes, how the header's motion feels, the phone's Back gesture on this page.
- Opening the page from the Home drone was not pressed end to end (smoke checks the code is there and opens the page
  itself). The "Show me" on the Patrol unlock moment now also opens the page; not pressed.
- Luna has not seen it. The header is made from her existing pictures (drone pieces, the planet's stars and ground);
  a painted Patrol header could replace it later (no brief written).
- The "not enough Fuel" sheet from Claim again was not pressed on this page (it is the same Energy.show_short as before).
- In one smoke run a Store check ("Supplies: every coin pack in full with a comma", Store area, not this one) printed a
  FAIL with "1/1 this week", yet the run ended "SMOKE OK (0 failures)"; the run before passed it. It ran after my
  pictures had written saves into the same test folder, so it may depend on what the test save holds. Not looked into.
- A few "Lambda capture ... was freed" errors print during the Homeinfo smoke block. The Patrol page alone, opened and
  freed the same way, prints none; they come from elsewhere in that block (most likely the Fuel sheet). Not looked into.
