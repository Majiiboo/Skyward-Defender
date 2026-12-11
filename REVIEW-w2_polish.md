# w2_polish: the menu polish sweep (10 Dec, night)

ChatGPT's three additions (Back keeps your place, stable layouts, one locked state) plus two small items (the daily
gift box's first moment, the "All bonuses" sheet). Looks, motion and clarity only: no rule, reward, price, unlock,
odds or number of the game was changed. Branch: worktree-wf_1e40cc0e-01b-5 (on top of m487e).

Pictures: `captures_review/w2_polish/` (git-excluded). `pair_<name>.png` = BEFORE on the left, AFTER on the right
(480 x 960, the same save). `before_*` / `after_*` are the single pictures.

## 1. Back keeps your place

What it means: when you go from a page into a sub-page and press Back, you land on the same tab, the same hero and
the same scroll position you left, not at the top of the page. Each page I checked:

| Way in, then Back | Before | Now |
|---|---|---|
| Heroes > Hero tab > Star Chart > Back | a hard cut to Home, then the Heroes page from its top (the hero in view was already kept) | the house "back" slide, the Heroes page where you left it, same hero; the phone's Back does the same |
| Heroes > Base tab > Research Lab tile (at the BOTTOM of the Base tab) > Back | the Base tab from its top: you had to scroll down again | the Base tab where you left it; the phone's Back does the same (it went Home through the page's general rule) |
| Store > Supplies > Season Pass > Back | the Store jumped to the head of "This month" | the Store list where you left it |
| Store > Recruit banner (or the Beacons link) > Recruit page > Back | the Store's first tab from its top | where you left it |
| Modes > a mode's page / Campaign / Expedition > Back | already kept its place (Modes remembers its list) | unchanged, checked |
| Quests | no sub-page with a Back (claims are sheets; "Go" leads forward into a fight) | sheets close in place: fine |
| Settings | Back goes Home; each tab keeps its own scroll already | fine |
| Research Lab | its sheets (a node, All bonuses) close over the map in place | fine; opened again from Home it centres on the running node, as designed |
| Heroes > Forge, cards book, chips, stats | tabs and sheets inside the page | fine |

How: a page that sends you somewhere it expects you back from leaves a small "return" mark; when it is built again
and the mark is its own, it puts its lists back where they were instead of opening at the top (a link from elsewhere
still opens at the top, as before). The mark is removed by the first page that looks, so it can never linger.
(`UIKit.mark_return` / `take_return`; gear.gd, store.gd, research_page.gd, star_chart.gd.)

NOT changed (other files): the Recruit page opened from the HEROES page (an unowned hero's Recruit button) still
returns to the Heroes page from its top (beacon_page.gd); Campaign and Expedition already return to Modes.

## 2. Stable layouts (numbers that change no longer push things around)

Found with a new probe (`tools/dev/w2_jump_probe.gd`, run with `bash tools/dev/w2_jump.sh`): it opens each upgrade
page on a test save, notes where every control stands, presses the real upgrade button, waits two seconds and notes
again. Before:
- Heroes LEVEL UP: the coin counter at the top got 4 px narrower (60,000 -> 59,910 coins: digits of different widths)
  and pushed the whole wallet sideways; inside the gold button the word "LEVEL UP" slid 6 px left when the price went
  from 90 to 120.
- Star Chart CHART, Base LEVEL UP, Drone LEVEL UP, Research START: nothing beside the numbers moved on these saves.
After (`captures_review/w2_polish/jump_after.txt`): the wallet and the LEVEL UP word stand still.

How: (a) TABULAR FIGURES: in Inter (the text font) every digit is now as wide as an 8 for the page totals (measured:
"1111" was 28 units, "8888" 42; now both 42). Oxanium (titles, prices) already has even digits. (b) A STEADY SLOT:
coin totals and the price on a gold button never get narrower than four digits, so 900 -> 810 or 90 -> 120 keeps one
width; the price sits centred in its slot (`crop_levelup.png`: the price has a little air on its right now).
(`UIKit.steady_num`, `UIKit.tabular_font`; used by every page total, TabKit.price_btn and the Heroes/Base LEVEL UP.)

Still moving (found, not fixed):
- the Heroes info card grows 2 px after a level-up, so its contents shift 1 px down; I could not pin which row does it.
- Research: starting a node makes the bench's pulled-up part 18 px taller (it now shows the running state); with the
  bench open the strip rises by that much. A state change, not a number; left as it is.
- The weapon page and the Base pod card are rebuilt after an upgrade, so the probe cannot compare them control by
  control; both use the fixed price slot now.

## 3. One locked state

Every locked thing on my pages now says how to open it in the same words, on the same padlock chip:
"Clear stage N" (a stage that must be WON: the game opens these once stage N is cleared), "Reach pilot Lv.N",
"Chart N stars". Before, the same rule read "Stage 15", "stage 8", "after stage 17", "Opens at pilot Lv.N" (in gold)
or "10 stars" with no padlock.
- Modes: the next-up tile (`pair_modes_early.png`): its line is now the padlock chip.
- Ranks (`pair_ranks_early.png`): "Stage 15" -> "Clear stage 15".
- Store > Supplies (`pair_store_supplies_early.png`): "Weekly and Monthly Pack  [Stage 17]" -> "[Clear stage 17]";
  the Season Pass row's lock in Store too.
- Quests > Career: the "Next" card: "Repeat quests · stage 3" -> "Clear stage 3".
- Star Chart: a star behind a pilot level: the padlock chip "Reach pilot Lv.N" (was gold words); All bonuses: each
  power card not yet earned shows the padlock chip "Chart 10 stars".
- Heroes: the locked hero's face ("Clear stage 10" under Sparks) and the old weapon tiles.
Words come from the game's own unlock data (unlocks.gd read only).

NOT in my files (worth the same treatment): Base tab "NEW BASE SLOT: Slot 4 after stage 18" (base_tab.gd), the
Drone's "Hangar on your base" (drone_tab.gd), the Research bench's own padlock line (it draws its padlock in code,
ui_states.gd lock_line, the same idea in a slightly different picture).

## 4. Home's daily gift box ignores taps in its first quarter second

The box appears 1.5 s after Home opens. A bar tap that landed in that very instant used to close it (it then stays
away for the day). Now the box is deaf for its first 250 ms: a tap outside, CLAIM, Later or a day cell does nothing
in that moment (the tap is simply absorbed, nothing opens behind it). Then it works normally. Only the gift box (the
Patrol box comes later, after the gift, so it does not need it). The first-minutes walk code was not touched.
(`UIKit.deafen` / `UIKit.deaf`, DEAF_MS = 250; hub.gd `_gift_box`.)

## 5. "All bonuses" adds up where your power comes from

Both "All bonuses" sheets (Research Lab and Star Chart) now open on three small cards for the hero on duty:
ATTACK, HERO HEALTH and BASE HEALTH, each with its total ("x2.32") and the sources that make it: Hero level, Hero
stars, Weapon, Star Chart, Pilot rank, Research Lab, Buildings (and "Other" for what those do not explain, e.g. his
milestones and passive). Each row has a thin bar showing its share of the gain and its "+45%". A source that adds
nothing shows a dash, so the player sees where power COULD come from. No animation. The old Lab/Chart table follows
underneath, and when it is empty it says "Nothing yet: research a node or chart a star" instead of three headings
over nothing (`pair_bonus_lab_vet.png`, `pair_bonus_chart_vet.png`).
The numbers are the fight's own (heroes.gd stats, the Lab and the buildings as battle.gd applies them); smoke checks
that each card's rows multiply to its total. (TabKit.power_ledger / ledger_view.)
NOT counted in it: base set bonuses, power cards, elements, Expedition boosts, weapon mastery and chips (they live in
a fight or a mode, or have their own sheet).

## Proof that nothing paid changed

- `tools/dev/rv_w1_prep_pay.gd` (presses the real buttons: weapon UPGRADE, mastery, chip BUY, CHART, research START,
  drone LEVEL UP / ASCEND / UNLOCK, Forge refine and craft, each also when short of coins) on the code before and
  after: 24 lines, IDENTICAL (`captures_review/w2_polish/pay_before.txt`, `pay_after.txt`).
- `tools/dev/rv_w1_motion_pay.gd` (Store gift, a pod for crystals, reward cards, the level-up counter): 11 lines,
  IDENTICAL (`pay2_before.txt`, `pay2_after.txt`).
- SMOKE OK (0 failures); new block `_check_w2_polish` at the end of tools/dev/smoke.gd.
- MODES check: see the end of this file.

## Not checked

- Nothing on a real phone. The gift box's 250 ms was checked in code (smoke: a tap outside and CLAIM are ignored,
  then work), not with a finger.
- The Back cases were checked on the real Heroes page for the Lab (smoke) and by reading the code for the others;
  not walked through by hand in a window.
- Store pages after a Back from the Season Pass were not captured.

## Questions for Rudy

1. The price on a gold button now sits in a fixed slot (four digits wide): short prices get a little air on their
   right (`crop_levelup.png`). Fine, or would you rather it hug the coin and move a little when the price grows?
2. On the Modes next-up tile the padlock is now twice (the big one on the picture and the small one in the chip).
   Keep both, or drop the big one?
3. "Other" in All bonuses: keep the word, or name it ("Milestones and passive")?

## MODES check

`tools/dev/modes_check.gd` on the final code: MODES OK: 78 of 78 cases passed.
