# Second review of "w1_store": Store, Quests and the small menus (10 Dec 2026)

Branch `review-w1_store` (main + the builder's branch `worktree-wf_3d9e0535-423-3` + my fixes). Not merged, not
pushed, no APK. The builder's own write-up is REVIEW-w1_store.md; this is the independent check of it.

## Verdict: good to merge

Two things were wrong and are fixed here (one real bug, one fit). Everything else the builder reported holds.

- SMOKE OK (0 failures), with new checks named `rv_w1_store:` at the end of the quick check.
- MODES OK: 78 of 78, run alone in save folder `skybound_sim_rv_w1_store`.
- Fast taps with real touches: 0 of 66 lost, 0 wrong (tools/dev/rv_w1_taps.gd).
- Touch sizes (tools/dev/touch_audit.gd, 57 screens): none of the new things you tap is under 50. The tool lists two
  shelf chips of the stand-alone Trophies page at "179 x 50"; the same line shows on main (a rounding of 49.9 while
  the page comes in), so it is not from this work.

**NOT checked**: nothing was seen moving (stills only, Reduce motion on), nothing on a phone, no sound. The slim
"Daily gifts" line was not fast-tapped with real touches (it calls the same drawer as the tall card). The 30-day
drawer, the pod opening and the spin were not opened: this work did not touch them.

## 1. No price, reward, unlock, odds or rule changed: how that was proven

- **Files with numbers are untouched.** Against main there is no change at all in deals.gd, trophies.gd, codex.gd,
  progress.gd, patrol.gd, skins.gd, monthly.gd, season.gd, spin.gd, parts.gd, materials.gd, beacons.gd, fair.gd,
  stage_offers.gd, rewards.gd.
- **Locked files are untouched**: battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd (no difference against main).
- **store.gd and energy.gd**: every changed or added constant is a size or a name (banner 210 -> 150, card heights,
  the six crystal pack names, the map from a section to its sub-tab). The tables OFFERS, PACKS, PACKS_FREE,
  the parts lists, FREE_FROM, Energy.REFILL and REFILL_PRICE have no changed line.
- **Each claim or purchase the work reshaped was played on a test save** and compared with what the rule code pays:

| What | Played | Result |
|---|---|---|
| Daily Pack as a wide card (early player) | pressed, then pressed again | pays exactly what Store's pack code pays (+300 coins, +3 Alloy, its Fuel), once; second press pays nothing |
| Fuel top-up as a wide card | pressed at 10 Fuel | 50 crystals for +30, as before |
| Fuel sheet's dark button at a full bar | pressed at 60 / 60 | still 50 crystals for +30 (only its colour changed) |
| A trophy with crystals waiting | real double tap, 2 frames apart | paid once: +20 = its tiers; the second tap opens its sheet |
| Explorer row | real double tap | paid once: +5 = its tier |
| Claim all | real double tap | paid every waiting milestone once (+10 of 10), nothing left waiting |
| A look card | one tap, then a double tap | opens one preview sheet; nothing is bought on the card |

  The milestone numbers on the wall and in the quest table are the same ten ids with the same three steps
  (checked by reading both tables side by side; the builder's quick check holds it too).
- One thing to know, unchanged from before: the Fuel top-up asks no question (the Store only asks from 100
  crystals), so two quick taps on its card are two buys (100 crystals for +60). It was the same on the old tile.

## 2. What I fixed

1. **A real bug: the Supplies sub-tabs could get stuck.** A link that asks for a section that is not open yet
   ("Parts" before the Forge opens, the Weekly Pack before stage 17) opened the right sub-tab, but the link
   was never let go, so every tap on another sub-tab jumped straight back. An early player who came from a "where
   do I get this" button could not reach Free or Coins any more. Fixed in store.gd (`_fill_supplies`); three quick
   checks hold it (links to Parts, Week and Fuel at stage 5, then every sub-tab picked in turn).
2. **Milestones scrolled by 13 px at 480 x 960** (the last row of trophies sat on the bar's edge). The wall inside
   Quests is 16 px shorter now (room 258, a trophy 142, gaps 10), so the whole tab fits one screen with no scroll.
   Pictures: `a_miles_rich_480.png`, `a_miles_trophy_480.png`.

## 3. The pages, looked at one by one

Pictures: `captures_review/rv_w1_store/`. `b_` = main (before), `a_` = this branch (after), `_480` = the page as
filmed, `_864` = the same page at a phone's sharpness (864 x 1728). Early save (stage 5) and rich save (stage 27),
Reduce motion on. 52 before, 58 after; `t_*.png` are the pages right after the fast taps. About forty were looked
at one by one: every changed page before and after in at least one save at 480 (most after-pictures in both),
and three at 864 (the layout is the same page, only sharper). Not opened one by one: the second save of the
Crystals, Fuel, Field Guide and What's New pictures, and most of the 864 set.
To take them again: `bash tools/dev/rv_w1_store_all.sh a_` (about 10 minutes).

| Finding | Before -> after | Better? | Notes |
|---|---|---|---|
| 2 Supplies | `b_supplies_rich` (+ two scroll pictures) -> `a_supplies_rich`, `a_supplies_coins_rich`, `a_supplies_parts_rich` | Yes, clearly | Three sub-tabs, each one screen, no hole. Four free things on one row is tight but nothing is cut ("Monthly Pack" shrinks a little). |
| 2 Supplies, early | `b_supplies_early` -> `a_supplies_early` | Calmer, but thin | One wide card and one line ("Weekly and Monthly Pack, Stage 17"), then empty sky. Honest for stage 5; see question 1. |
| 3 Milestones | `b_miles_rich`, `b_miles_trophy` -> `a_miles_rich`, `a_miles_trophy`, `a_miles_early`, `a_miles_sheet_rich` | Yes, the biggest win | Luna's statues instead of near-black medals. One gold thing (Claim all), pills as outlines beside it. |
| 6 Crystals | `b_crystals_rich` -> `a_crystals_rich` | Yes | One calm band, six names, no grey buttons. The two biggest packs still share a picture (ask for Luna). |
| 7 Looks | `b_looks_rich`, `b_looks_early` -> `a_looks_rich`, `a_looks_early` | Yes, clearly | A wardrobe now; at phone sharpness the poses hold up (`a_looks_rich_864`). |
| 8 Field Guide | `b_guide_rich` -> `a_guide_rich` | Yes | Picture and number, nothing cut. |
| 9 Collection | `b_coll_early` -> `a_coll_early`, `a_coll_rich`, `a_coll_bosses_early` | Yes | Crystal picture on the rewards; no "???"; the current planet's four say its name. |
| 10 Pods | `b_pods_rich` -> `a_pods_rich`, `a_pods_slim` | Yes | Three pods on the first screen in both states. The banner is still the biggest thing on the tab. (The commander's one-time hint covers the third pod in the pictures; it was there before.) |
| 11 Fuel sheet | `b_fuel_rich` -> `a_fuel_rich` | Yes | No gold at a full bar. |
| 12 Patrol | `b_patrol_early` -> `a_patrol_early`, `a_patrol_loot` | Yes | One line instead of ten black boxes; empty slots quiet. |
| 13 What's New | `b_news_rich` -> `a_news_rich` | Yes, small | Four different pictures over eight lines. |

Nothing cut off, nothing overlapping, one gold button a screen at most, no flat black box left on these pages.
The new cards use the kit's own surfaces (the store tile, the glass card), so they follow the one-material rule;
the only code-drawn part is the light and the floor under a look, Luna's poses are only placed and scaled.

## 4. Not done, and why

- **Finding 13, the Home menu sheet** and **the Trophies door on the profile sheet**: both live in hub.gd, which
  was locked for this wave. Unchanged.
- Findings 1, 4, 5 and 14 were not part of this task (1 and 14 need paintings, 5 is your call, 4 is the bar).
- Entering Quests > Milestones now also counts as "having seen the wall" (the NEW marks on fresh trophies clear
  there as they do on the Trophies page). Display only; left as built.

## 5. Questions for Rudy (the builder's six stand; these are added)

1. **Supplies for an early player**: the Free sub-tab is one card and one line until stage 17 brings more. Fine, or
   should the coin packs sit under it until then?
2. **Fuel top-up, two quick taps = two buys** (no question under 100 crystals; unchanged). Do you want a question
   on it? That would be a rule change, so it was left.
3. **Explorer row**: it works and pays, but it is the one milestone without a statue. Statue from Luna, or keep?

## 6. Asks for Luna (unchanged from the builder's list)

1. `crystals_6.png`: the 10,000 crystal pack, a vault or crate overflowing with the purple crystals; same angle,
   light, plain black background and canvas size as `icons/crystals_5`. The game shows it as soon as it is in
   `icons/`.
2. `trophy_t_explorer` (only if Rudy wants a statue): a trophy for "Reach planets" (a small planet with a flag or
   a ring on a trophy stem), same family, canvas and angle as `trophy_t_hunter`, plain black background.
3. Daily Spin wheel (finding 14): `spin_rim` (about 640 x 640, the middle left black), `spin_hub` (about
   200 x 200), `spin_pointer` (about 120 x 160); front view, dark detailed metal with small light hints.
4. Season header (finding 1, optional): one wide painting for "Void Watch", shown at about 448 x 160 (paint at
   three times that), edges fading to plain black.

## Files of this review

store.gd (the link fix), trophy_wall.gd (three sizes), tools/dev/smoke.gd (`rv_w1_store:` checks at the end),
tools/dev/rv_w1_taps.gd (fast taps), tools/dev/rv_cap_sharp.gd + rv_w1_store_shot.sh + rv_w1_store_all.sh (the
pictures), REVIEW-w1_store.md (a "Review" section), this file.
