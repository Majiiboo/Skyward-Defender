# Visual check: Modes, Campaign, Expedition, Quests, Settings (2026-12-03, night, round 3)

What the player SEES on these pages, at a normal phone (480x960) and a short one (480x800), with an early
save (stage 5), a mid save (stage 27, tools/dev/save_rich.json) and a late save (stage 61).
All pictures are in `captures_review/v_modes/` (not in git). Names end in `_960` or `_800`;
the after-pictures start with `A_`.

## Fixed

1. **Settings, Fight and About tabs: the second card sat ON TOP of the first.**
   Opening Fight showed Performance and Frame counter lying over Damage numbers and Screen shake
   (only "Auto next stage" peeked out). Opening About hid the game name and build number under the links card.
   The cause was the cards' rise-in move: it read their places before the list had laid them out.
   Now a tab switch slides the new cards in from the side (the same move every other tab uses), and
   every card sits in its own place.
   Before: `set1_800.png`, `set1L_960.png`, `set2L_960.png`. After: `A_set1_960.png`, `A_set1_800.png`, `A_set2_800.png`, `A_set2_960.png`.

2. **Modes: the WAITING FOR YOU tag touched the gold play button.** On the Campaign card the tag lay over
   the top of the gold circle (worst on the early save). The tag sits 2 px higher and the circle of a card that
   wears a tag 5 px lower; they no longer touch. Same on NEW TODAY / NEW WEEK / TRIAL OPEN cards.
   Before: `modes_early_960.png`, `modes_mid_800.png`. After: `A_modes_early_960.png`, `A_modes_mid_800.png`.

3. **Expedition: the "Field works" hint showed on the attempt-over screen**, where there is no board and no
   field works. It now shows only while an expedition is under way.
   Before: `over_960.png`. After: `A_over_960.png`, `A_over_800.png`.

4. **Expedition: the hint card sat over the station sheets.** Opening a healing station, supply cache, field
   works or signal beacon while the hint was still up left the commander's card over the sheet's offers and its
   gold button. A sheet now sends the hint away, as every other page's pop-ups already did.
   Before: `sh_works_800.png`, `sh_card_800.png`, `sh_supply_800.png`, `sh_rest_960.png`. After: `A_sh_works_800.png`, `A_sh_works_960.png`.

5. **Expedition pages sat 4 px wider than every other page** (Back button 12 px from the edge instead of 16).
   Now the same side margin as Modes, Quests and Settings.
   Before: `run_960.png`, `board_960.png`. After: `A_run_960.png`, `A_board_960.png`, `A_board_800.png`.

Smoke: SMOKE OK after the fixes.

## Looked at and fine

- Modes early / mid / late: one gold button (Campaign), the Next up teaser on the early save, state tags. `modes_*`.
- Campaign trail and the stage sheet (`camp_*`, `camp_sheet_*`): one gold PLAY, star goals, the bounty row; fits the short phone.
- Expedition ladder, board, board with every station kind (`board_st_*`), the four station sheets.
- Quests: Daily (`q0_*`), Career milestones (`q1_*`), Trophies (`q2_*`), Endless (`q_rep_*`), Collection (`q4_*`), hero quests (`q_hero_*`).
- Settings General (`set0_*`), Dev (`set3_*`), Privacy and Licences sheets (`priv_*`, `lic_*`).
- Hint cards (the commander's card at the foot of Modes, Quests, the Expedition board).

## For Luna

- `modes_mid_960.png`, the Expedition card on Modes: its picture is `modes_planet` (a plain purple striped
  ball). Next to her detailed pictures on the other cards (the red beetle, the Boss Rush queen, the Horde
  wasp) it reads as a stock placeholder. Ask for an Expedition emblem in the same style as the others
  (a small vault-metal badge or a route map with a glowing path, plain black background).
- `board_960.png`, the Expedition board: the stepping stones (route/stone.png) read as flat grey ovals,
  dozens of them, the plainest thing on a busy, detailed board. A stone with some rock or metal detail
  and a faint rim light would sit better with her platforms.

## Not fixed (for Rudy, or outside my files)

- The "Next up" teaser says "stage 7" in lower case (`modes_early_960.png`: "Today's Mission · stage 7").
  The text comes from unlocks.gd (`"when": "stage %d"`), not my file. Suggested: "Stage %d" there
  (check no sentence uses it mid-line first).
- Campaign story note at stage 25 (campaign.gd STORY): "...being steered by it, like the bugs were." The
  house word is "enemies"; here it names the Hive family of planet 1, so it may be meant. Rudy's call.
- Privacy sheet says "no ads, no tracking ... does not use the internet". True today (ads are a stand-in,
  no cloud yet); it must be rewritten before rewarded ads or cloud saves go live.
- Expedition board: the "Fight not finished" note sits over the bottom of the boss platform, more on the short
  phone (`board_800.png`). The hint card at the foot covers the "Abandon" link for its 9 seconds (it does not
  block taps). Left as they are.
- Field works wording "Hull +20%, base hits -8%" is a little cryptic ("base takes 8% less"?); left, it comes
  from the run data.
- A capture hook only: quests.gd `_dbg_sub` / `_dbg_hero` open Career without moving the top tab
  highlight (pictures `q_hero_960.png`, `q_rep_800.png` show "Daily" lit). Real taps and a hero's
  "Quests" chip go through the tab row and are right.

## Not checked

- A phone (touch sizes, the blur behind sheets on a real device), by hand.
- Station sheets after their offers are taken; the prize sheet after a won elite; Elite Campaign tab.
- The bonus card of the last daily claim; trophy and collection entry sheets; What's New from Settings.
- Modes with a NEW chip on a mode that just opened (the saves used had every mode seen or none open).

## Fixed after review

- **Modes, fix 2 redone.** Moving the circle 5 px down on tagged cards put it off its card's centre (the
  circles of Campaign, Today's Mission and Scrap Rush sat lower than the rest, and below their own box).
  Now every circle is centred again; a card that wears a tag (WAITING FOR YOU, NEW TODAY, NEW WEEK,
  TRIAL OPEN, NEW) stands 6 px taller and its tag sits 1 px higher, so tag and circle keep a clear gap.
  After: `captures_review/v_modesf/modes_save_rich_960.png`, `modes_save_rich_800.png`.
- **Expedition, fix 4 follow-up.** A sheet sends the hint away, but the page can open a sheet by itself
  half a second after it opens (the prize after a won elite, or the station he landed on before the page
  closed). The "Field works" hint then flashed for under a second and was marked seen for good. On such an
  opening the hint now waits (still unseen) for a later visit. Logic only, checked by reading; smoke OK.
