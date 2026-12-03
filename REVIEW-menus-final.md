# The final menu pass (KNOWN OPEN 4): what I found, what I changed

Date 2026-12-03. Branch: see the hand-off. Pictures (480x960, not in git): `captures_review/menus_final/`
(`b_*` = before, `a_*` = after, `sheet*.png` = four pages side by side).

## The short version

Almost all of item 4 was ALREADY DONE by the menu pass of 2026-12-02 and the sweeps after it; the list in
CLAUDE.md was out of date. I checked each point against the game, page by page, and fixed the three small
things that were still off.

## Each point of item 4, checked

| Point | State I found | What I did |
|---|---|---|
| Remaining pop-ups onto the standard sheet | Done. Every pop-up of Home, Store, Heroes, Modes, Campaign, Quests, Research, Season, Star chart, Forge, Energy, Welcome, What's New, Legal goes through `UIKit.sheet` / `sheet_frame`. Two sheets are built by hand on purpose: the weapon page's drawer (it lives inside the weapon page) and the Expedition station sheet (it cannot be closed until you take something). Both already slide, dim and light up like the others. | Both now keep their last button above the phone's swipe-home strip, as every kit sheet does since the touch audit (they did not). |
| NEW chips and "what is next" | Done. One gold NEW chip (`UIKit.pin_new`) on new heroes, hero tabs, cards, looks, weapon steps, Home buttons, modes and Store tabs, gone after one tap (`Unlocks.news` / `opened`). One "Next" card on Home, Modes and the Base tab (`Unlocks.next_up`). | Nothing. |
| Home pods sheet with five buttons | Done. One gold button (the best open you can do now: the free pod, else your best keycard), one dark "All pods", Close. | Nothing (picture `b_pods.png`). |
| Campaign stage plates flat | Done. The plates are drawn with quiet depth (`stage_map.gd _deep_box`): the stage to play lit gold, cleared ones calm in their colour, locked ones a dark shape. | Nothing (picture `b_campaign.png`). |
| Quest / Patrol / Expedition claims on the Rewards family | Done for quests, hero quests, the daily bonus, Patrol and the Expedition prize. ONE GAP: coins taken at an Expedition Supply cache were paid with no sign at all. | They now fly up to the counter like every other claim (`Rewards.small`). |

## Before / after

1. **Expedition station sheet** (Supply cache, Healing station, Field works, Signal beacon, prizes).
   Before: on a phone with a swipe-home strip, TAKE sat right on the strip. After: it sits above it, the
   same gap every other sheet keeps. Pictures `b_station.png` and `a_station_inset.png` (the after picture is
   taken with a pretend 34 px strip; on the PC there is no strip, so nothing moves there).
2. **Weapon page drawer** (Weapon mastery, chips and the other drawers on the weapon page). Same fix;
   `a_winfo_inset.png`: "Reset for a full refund" now clears the strip.
3. **Supply cache coins**. Before: you tapped TAKE on "coins" and the sheet just closed; the coins were in
   your wallet but nothing said so. After: the coins fly up from where the sheet was, like a quest claim.

Every button keeps its meaning; no balance number changed; no new text anywhere.

## Skipped, and why

- The Expedition station sheet keeps its own head (icon + the station's name in its colour, in capitals)
  instead of the kit's white title: the colour IS the station, and it is the same on all of them.
- Modes: the small cyan "NEW TODAY" / "NEW WEEK" tags use the word NEW in a different colour from the gold
  NEW chip. They mean "fresh again", not "never opened". Left as they are; a question for you below.
- Research: when the lab is free there is no gold button (every project has a dark START). Making them all
  gold breaks "one gold button a screen"; picking one for you is a design choice. Left.
- The Campaign story note for Magma World says "like the bugs were." That is story text, not menu text;
  left for whoever owns the story (campaign.gd STORY).

## Not checked

- Nothing was seen on a phone. The swipe-strip gap was checked with a pretend strip on the PC only.
- The coins flying from a Supply cache were not seen moving (the capture tool can open the sheet but not
  take an offer in the same run); it uses the same call as every quest claim. The quick check (smoke) passes.
- The long check (`modes_check.gd`) was not run.

## For Rudy

1. Modes: should "NEW TODAY" / "NEW WEEK" become "TODAY" / "THIS WEEK", so NEW only ever means the gold chip?
2. Research: when the lab is free, should the first project's START be gold?
