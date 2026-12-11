# Review "w2_base": the Base page, premium pass (10 Dec 2026)

PREMIUM-PLAN-2026-12-10.md B5, AUDIT-au_base.md findings 2, 7, 11, 12, 15 (and 1 for the Base), AUDIT-au_depth.md
finding 4 (the pips). Looks, motion and clarity only: no rule, price, unlock, reward or number changed. The first
building's choice of three, the forced first building, the guided walk and the lock-back rule are untouched (a fresh
save was walked through them again, see "Checked").

Files: base_tab.gd, base.gd (display words only), base_deck.gd (the landing light, the deck on wide screens),
tools/dev/smoke.gd (one new block at the end, three old checks moved onto the shared price pattern),
tools/dev/w2_base_cap.sh and w2_base_drive.sh (the picture and press tools of this pass).

Pictures: `captures_review/w2_base/` (before_*.png = the page as it was; after_*.png and drive_*.png = now).

## What changed

1. **A new building is an event, not a toast.** Press BUILD in a building's sheet: the sheet steps away, the page turns
   to the Loadout with that pod picked and still bare, the building's picture flies from the sheet down onto the pod,
   and as it touches down a shaft of light falls on the pad, the pad lights in the building's colour, one ring runs
   out, its sparks fly, one firm buzz. About 0.8 s, once (a building is only built once). The "Hangar built" toast is
   gone. If every open pod is already taken, the sheet stays open and its picture answers with one ring of light.
   Reduce motion / Battery saver: no flight, no light; the building is simply on its pod.
   Pictures: `after_build_film.png` (ten frames), `drive_a_sheet.png` (pressed for real, a double tap).
2. **Coverage pips on the Loadout:** three small pips under the base, **Base / Hero / Attack**, lit by what the
   fielded buildings cover (Shield, Repair Bay, Hull Plating = Base; Med Bay = Hero; Armory, Hangar, Reactor, Radar =
   Attack; the Refinery covers none). Lit = a filled dot and a white word; dark = a hollow ring and a dim word (not
   colour alone). A pip that lights (a building placed) answers once. A tap says what covers it ("Attack: Hangar") or
   "Nothing fielded guards the hero". Shown once two pods are open; not during the first building's choice.
   Pictures: `before_loadout_rich.png` -> `after_loadout_rich.png`.
3. **An unbuilt building says what it does** in three or four words under its name ("Stronger drones", "Faster hero
   ability", "More coins a fight"); its price moved to a small chip in the top right corner (red when short).
   Pictures: `before_buildings_rich.png` -> `after_buildings_rich.png`.
4. **Research Lab | Star Chart from every Base sub-tab:** a row of two half tiles at the foot of Loadout, Buildings and
   Sets (each tile only once its page is open). The Lab keeps its ring, state line and red dot; the Star Chart tile says
   "12 / 40 stars". Back from either returns to the Heroes page on the Base tab (checked by pressing: `drive_a_7_star.png`
   -> `drive_a_8_back.png`). The same row is ready for the Drone tab as one call (see Open questions).
5. **The Base card and the building sheet use the one price pattern** (tab_kit.gd "price"): parts as pills with a tick
   when met and red "have/need" only when short, the gold button = LEVEL UP / BUILD + coin + number, the number red when
   short of coins. "Needs 46/40, 3/2" now reads "Needs 40 ✓ 2 ✓".
6. **"Which pod?"** no longer cuts "Shield Genera...": a long name takes two lines (`before_podsheet.png` ->
   `after_podsheet.png`).
7. **Sets without the long scroll:** sets with two or more fielded stay open and come first; the others fold to one
   60 px line (symbol, name, four small pictures, "1/4", a small down mark) and open on a tap (a second tap folds).
   Pictures: `before_sets_rich.png` -> `after_sets_rich.png`, `drive_c_sheet.png`.
8. **On a wide screen (864) the base no longer climbs over the sub-tabs:** the deck grows as tall as the base it draws.
   At 480 nothing moved. Picture: `wide_sheet.png`.

Found and fixed while pressing it: a double tap on BUILD with no free pod used to press "Place on a pod" (the button
that takes BUILD's place) with its second tap; a double tap on a folded set opened and shut it again. Both now take no
tap for a moment after the change.

## Checked

- SMOKE OK (0 failures), with the new "w2_base" block (built with real button presses: double tap on BUILD pays once,
  the tail of a double tap presses nothing, Sets fold and open, pips lit by role, the link row on all three sub-tabs,
  a first-minutes save shows neither pips nor links, the deck height at 864 and 480, no landing under Reduce motion).
- Three older smoke checks were moved onto the shared price pattern (they asked the Base LEVEL UP to have the Hero
  page's 20 px words; the shared pattern, as on the Drone card and the Lab bench, is 18 px; same height and place).
- MODES OK: 78 of 78 (modes_check.gd run alone, own save folder; base.gd is read by the fight, only words were added).
- Pressed in a window like a finger (tools/dev/rv_fm_drive.gd): a rich save (build with a free pod, double tap, the
  pips' toast, the Star Chart tile and Back), all pods full with Reduce motion on, 480x854, 480x960, 864 wide, a save
  just after the first-minutes walk, and a fresh first-minutes walk (choice of three, BUILD, on to Home's FIGHT).

## NOT checked

- Nothing seen on a phone; no frame-rate check of the landing light; the sound ("unlock" on landing) not heard.
- The flight waits on the shared fly spring to settle before landing (about 0.3 s of the picture resting on the pod
  before the light comes); it is TabKit.fly, shared with other pages, so it was left as it is.
- The Drone and Forge tabs do not have the Lab | Star Chart row yet (their files were not part of this task).
- The first-visit "Your base" box (it overlaps the deck on an early save) was left: the audit says it goes with the
  guided walks.

## Open questions for Rudy

1. The pips' split: Reactor and Radar count as **Attack** (the audit's measured split). They could be "Hero" (Reactor)
   and "Base" (Radar) instead. Your call.
2. The Hero page's LEVEL UP words are 20 px, every other page's price button 18 px. Make the Hero one 18 too?
3. Drone tab: one line puts the same Lab | Star Chart row at its foot
   (`var lr := BaseTab.links_row(host, _data(), 2)` then add it to the tab). OK to add in the Drone pass?
