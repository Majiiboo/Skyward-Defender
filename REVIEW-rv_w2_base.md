# Review of w2_base (the Base page premium pass), 10-11 Dec

Branch `review-w2_base` = m487e + the builder's branch (worktree-wf_1e40cc0e-01b-3) + one fix of mine.
Verdict: **good to merge.**

## What I checked against m487e

- The whole diff. Only base_tab.gd, base_deck.gd, base.gd (three new display lists: the short "what it does" words,
  the Base / Hero / Attack roles, and a helper that sorts the fielded four by role), smoke.gd and two small test
  scripts changed. No price, unlock, reward, odds, enemy or damage number moved. The prices on the cards and in
  the sheets are the same numbers, only drawn the shared way.
- The fight never reads the new lists (a smoke check now makes sure of it). base.gd only gained new entries, so the
  fight plays exactly as before. MODES check run on its own: MODES OK, 78 of 78. SMOKE OK (0 failures)
  with the builder's "w2_base" block and my new "rv_w2_base" block at the end.
- The first-minutes choice of three, the forced first building and the walk are untouched (a save just after the walk
  shows the Base page as before: one pod, no pips, no Lab/Star Chart row: `c_1_loadout854.png`, `c_2_buildings854.png`).

## Pressed for real (tools/dev/rv_fm_drive.gd, a window like a finger)

Pictures in `captures_review/rv_w2_base/`.
- Rich save, 480x960: Buildings, the Hangar card, BUILD tapped twice fast. Paid once (12,500 -> 9,500), the sheet
  steps away, the Hangar flies to pod 4, the light lands, the Attack pip lights. Film: `a_build_film.png`.
- Reduce motion on: BUILD (no movement or light, the Hangar simply stands on its pod); then the Reactor with every pod
  full, BUILD tapped twice: paid once (9,500 -> 5,500), the sheet stays with "Place on a pod" and the second tap did
  NOT press it. Sets: a double tap on a folded set opens it and it stays open. A pip tapped: one short line ("Nothing
  fielded guards the hero"). Star Chart tile -> Star Chart -> Back -> Base tab. All in `b_sheet.png`.
- 480x854 on a save just after the first-minutes walk (`c_*`), 864x1536 on the rich save (`d_1_loadout864.png`: the
  base no longer climbs over the sub-tabs).

## What I changed (one thing)

**The landing had a hitch.** In the builder's own film the Hangar arrived on its pod and then sat there still for
about a third of a second before the light fell (the shared flight waits until it has settled to the last pixel).
On a phone that reads as a stall right at the best moment. The build moment now flies the picture on its own timed
curve (0.35 s, the "upgrade" time of the motion set) and the light falls the instant it touches down. Other pages
that use the shared flight are not touched. Before: the builder's `after_build_film.png` (frames 4-6 still);
after: `a_build_film.png` (touch-down at frame 3, light at frame 4).

## Is it clearly more premium?

Yes, overall.
- Building something is now a moment (light, ring, sparks, one buzz) instead of a toast. The best change here.
- Buildings: the unbuilt cards say what they do in three or four words, with the price as a neat corner chip.
- Lab | Star Chart as two half tiles reads tidier than one long Lab bar.
- Sets fit one screen; the live sets stay open on top.
- The Base / Hero / Attack pips are correct and readable but modest (small, quiet). Fine as a quiet hint; if you
  want them louder later, that is a look pass, not a fix.

## Not checked

- Nothing on a phone; the frame rate during the landing light; the sounds (not heard).
- The "Your base" first-visit box still sits over the Buildings grid on an early save (left on purpose, the audit
  removes it with the guided walks).
- A harmless error line at program exit in the test tool (run_map.tscn loading while the game quits) is not from this
  work.

## Open questions for Rudy (the builder's, I agree they are yours)

1. Reactor and Radar count as Attack in the pips. Or Reactor = Hero, Radar = Base?
2. The Hero page's LEVEL UP words are 20 px, every other price button 18 px. Make the Hero one 18 too?
3. Put the same Lab | Star Chart row at the foot of the Drone tab (one line)?
