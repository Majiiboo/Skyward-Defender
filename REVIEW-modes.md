# Modes overhaul (7 Dec 2026)

From Rudy's phone notes (PHONE-NOTES-2026-12-07.md, Modes notes 1, 2, 3, 11, 12, 13, 14, 15 and 16) and the plan Claude and Luna settled (SETTLED-2026-12-07.md, Modes points 1 to 6).
Expedition (notes 4 and 5) and the Campaign map (notes 6 to 10) were other builders' jobs and are not in this branch.

## What changed, in plain words

### 1. The Modes page
- **Before:** a long list of wide cards that moved around every day. About four pictures grew and shrank. There were progress bars, tags like "NEW TODAY" and "NEW WEEK", and a "NEXT Boss Rush · after stage 21" pill at the bottom. Campaign was just a card with a squashed planet picture.
- **After:**
  - Campaign is one **wide banner** on top, showing the current planet's painting, "Campaign", and "Stage 45 · Eye of Ion".
  - When a star chest is ready, a gold line "Star chest ready" appears with a small chest. Tapping the banner opens the Campaign map. This banner is the only card with a progress line.
  - Under it, the other modes sit in a **2-column grid of square tiles**, always in the order they unlock: Today's Mission, Element Trials, Expedition, Horde, Ranks, Weekly Event, Boss Rush, Elite.
  - Each tile has a picture, the name, at most one short line, and a gold **NEW** chip right after the name.
  - When a reward is waiting, a small gold mark sits in the corner (an Expedition prize to collect, or an event reward to claim).
  - The event tile has a small "WEEKLY EVENT" line over the week's name.
  - Nothing grows or shrinks. There are no progress bars, no state tags and no Next pill.
- **When NEW shows:**
  - A mode that just opened, until you tap it.
  - Today's Mission until you win a step today.
  - The Weekly Event until you score a point this week.
- All the old page code is gone from modes.gd: the cards, the drawers, the reward silhouettes, and the old Promotion row (the file went from 1390 to about 380 lines).

### 2. Every mode has its own page (no more drawers)
- A new shared page, `mode_page.gd` / `mode_page.tscn`, is used by Today's Mission, Element Trials, Horde, Ranks, Weekly Event and Boss Rush. From top to bottom:
  1. A painted header. Until Luna paints it, it shows the mode's tile picture large on a lit card in the mode's colour.
  2. The name and one line about what the mode is.
  3. The prize as ONE picture.
  4. The mode's own few things, slimmed down from the old drawer.
  5. ONE gold button pinned at the bottom.
- **Back** always returns to the Modes tab, and so does the phone's Back gesture.
- **After a mode fight**, Home on the end card (and Leave in the pause menu) brings you back to that mode's page, not to Home.
- Expedition still opens its own map, and Elite opens the Campaign map on Elite.
- What each page holds:
  - **Today's Mission:**
    - today's scenario with its twists as icons (tap one to see what it does)
    - the three steps, each with its prize as one picture
    - the 7-day streak
    - gold "FIGHT · Stage N"
  - **Horde / Boss Rush:**
    - your best
    - the first-time prize track as six pictures (taken ones dimmed with a green tick)
    - three numbers
    - gold START
  - **Weekly Event:**
    - the twists, your points and a bar
    - the shared kit on a loadout week
    - the 10-step track as ten pictures
    - "Event store · N tokens" as a small link
    - Claim (teal) when a reward is ready
    - gold FIGHT
  - **Element Trials** and **Ranks:** see sections 5 and 6 below.

### 3. One picture per prize
- New helper `Rewards.token(reward, size)` in rewards.gd:
  - When the prize is one thing, it shows that thing's own icon.
  - Otherwise it shows Luna's **tier chest**: Uncommon, Epic or Legendary, picked by the best item inside.
  - A small gold count goes with it: the amount for one item, or how many things are inside a chest.
  - Tapping it opens a small "Inside" sheet with every item as the usual reward tiles, so nothing is hidden.
- It is used for the Horde and Boss Rush tracks, the Mission steps, the event track and its "next" prize, and the Element Trials step.
- The Expedition prize and the star chests belong to the other builders. They can call the same helper.

### 4. Unlock schedule: one new mode about every 5 stages, never two at once

| Mode | Before (opens after stage) | Now |
|---|---|---|
| Today's Mission | 7 | 7 |
| Element Trials | 9 (with Promotion) | **12** |
| Expedition | 15 | 15 |
| Horde | 12 | **20** |
| Ranks (was Promotion) | 9 (with Trials) | **25** |
| Weekly Event | 18 | **30** |
| Boss Rush | 21 | **35** |
| Elite | 25 | **40** |

- The shared "promotion" gate is split into **"trials"** and **"ranks"**. Older code that still asks for "promotion" gets the Element Trials.
- **Saves keep what they have.** A save that had Promotion open keeps both Trials and Ranks, and the event and Boss Rush stay open even though their own stage numbers moved. A save from before the "kept" list existed is judged by its old stages. Rudy needs a **fresh save** to see the new pacing.
- A save that was already told about Promotion does not get two new unlock pop-ups for Trials and Ranks.
- Boss Rush's coins per round are unchanged: they still count from stage 21 (`BossRush.PAY_FROM`), so moving the door did not change the pay.
- **First-hour check:**
  - The goal line still names the next unlock: "Clear stage 11: Forge", then "Clear stage 12: Element Trials", then "Clear stage 15: Expedition".
  - On stages 20, 30 and 40 the goal line names the new planet, so Horde, the event and Elite are announced by their unlock moment and NEW chip instead.
  - "Needs shards: win a Trial" now first appears after stage 12. Before that, the goal line points at Quests > Career, as it already did.

### 5. Ranks (was Promotion)
- **One name everywhere:** the tile, the page, the tips, the unlock moment, the fight banner ("RANK TRIAL · CADET") and the profile. Rank 2 "Pilot" is now **"Ensign"**.
- **Its own page:** the ten ranks as a **vertical climb**, with the top rank at the top.
  - Each rank has its insignia. Won ranks are lit, the next one is big with a gold glow, and the page opens scrolled to it.
  - "**+6% attack · +6% base**" is printed under EVERY rank.
  - The next rank shows its twists as icons (tap for one line).
  - There is one gold CHALLENGE button.
- **Gated by campaign stage:** a rank opens once its stage is cleared (Cadet 15, Ensign 30, Ace 40, Comet 55, the rest 60), and always after the rank before it. There is no pilot-level chip any more.
- **Rank badge:**
  - On Home, a small badge sits on the bottom-left of the profile icon (the level number stays bottom-right).
  - In the profile sheet, a new first row "Rank · 2 / 10" shows the badge (review: the name is already the title).
- The bonus line now reads "+12% attack · +12% base" everywhere, so it matches what is printed under each rank.

### 6. Element Trials
- Its own page with the six elements as a 3x2 grid of tiles: icon, name, and five dots for the steps won. Tap a tile to show that element.
- The step's prize is ONE picture: **that hero's shards** with the count. Tapping it lists everything (coins, essence, crystals on step 5).
- **"Who flies":** the faces of every hero of that element you own. You **pick** who flies, so there is no silent swap. The hero on duty is picked first when he fits. `Promotion.start_etrial(save, el, step, pick)` takes the pick.
- The borrowed hero still goes back on duty afterwards, as before.

### Also fixed
- **Today's Mission paid by the wrong weekday:** `Promotion.daily_finish` paid a step using **today's** weekday part line, not the fight's day. The smoke check "the same day, a clean win" failed on Mondays because of it. Fixed.

## Art Luna has not painted yet (each falls back to an existing picture meanwhile)
- `icons/mode_campaign_banner.png`: the Campaign banner. Stand-in: the current planet's painted horizon (`skies/<planet>_planet.webp`).
- `icons/mode_mission.png`, `mode_trials.png`, `mode_expedition.png`, `mode_horde.png`, `mode_ranks.png`, `mode_event.png`, `mode_bossrush.png`, `mode_elite.png`: the 8 tiles. Stand-ins:

  | Tile | Stand-in |
  |---|---|
  | mission | the day's twist icon |
  | trials | ic_trial |
  | expedition | modes_planet |
  | horde | the Spitter |
  | ranks | ic_rank |
  | event | the week's icon |
  | bossrush | the Hive Mother |
  | elite | ic_elite |

- `icons/mode_<id>_scene.png` for mission, trials, horde, ranks, event and bossrush: the page headers. Stand-in: the tile picture large on a lit card.
- `icons/rank_<id>.png` for cadet, ensign, ace, comet, meteor, nova, pulsar, quasar, supernova and singularity: the 10 insignia. Stand-in: the rank chevron (ic_rank), in its own gold for every rank (a tint over the gold picture turned muddy; review).

## Checked
- `tools/dev/smoke.gd`: **SMOKE OK**. There is a new block "MODES OVERHAUL", and these existing checks were updated for the change:
  - Promotion levels
  - the event, Boss Rush and beacon stages
  - "Horde: power first", which now checks mode_page.gd
  - the streak line
  - the fz Horde and Boss Rush next prize
- The new block checks:
  - the schedule, and that no two modes open at once
  - that old saves keep their modes
  - Ranks gated by stage
  - the picked Element Trials hero
  - the token pictures
  - that the Modes page builds its tiles in unlock order with NEW after the name and no gold button
  - that every mode page builds with Back, its scene, at most one gold button, and its prize picture
- `tools/dev/modes_check.gd` (every way into a fight, played to its end): **MODES OK: 78 of 78 cases passed**.
- **Looked at in pictures** (480x960, captures_review/modes/):
  - the Modes page on a stage-46 save (top and scrolled), with a chest and an event reward waiting, and on a stage-13 save
  - every mode page
  - the Home profile badge and the profile sheet

## NOT checked
- Nothing on a phone: touch sizes, scrolling feel, or the phone's Back gesture on a mode page. The new `phone_back` hook in app_guard.gd was not pressed on a device.
- The end-card Home and the pause-menu Leave returning to the mode page were checked in code only (smoke reads the source; modes_check plays the fights but does not press Home).
- Luna has not reviewed the build.
- No balance pass:
  - Ranks now open by stage, so Cadet (tuned for about stage 15) is met at stage 25 or later, and is easier than before.
  - Boss Rush is still fought at stage-21 strength but is first met after stage 35.
  - Horde first comes at stage 20.
  - The economy check (tools/dev/economy_check.gd) was not run on the new schedule; Trials pay shards later now.
- The Expedition tile's prize mark only shows for a finished attempt with a prize, as before. Expedition's own page was not touched (another builder).

## Small taste questions for Rudy
- A chest picture's gold number is how many things are inside. Is that clear, or should a chest show no number?
- Today's Mission shows "Today's prize" (all three steps together) and a picture on each step. Keep both, or only the steps?

## Review (7 Dec 2026, a second pair of eyes before the merge)

### What I checked
- Read the whole diff (modes.gd, mode_page.gd, rewards.gd token, unlocks.gd, promotion.gd, events.gd, bossrush.gd, battle.gd, hub.gd, app_guard.gd) against SETTLED-2026-12-07.md Modes 1-6 and Rudy's notes 1-3 and 11-16. Every point of this area is there.
- Old saves, by hand: a save from before the "kept" list at stage 27 (it keeps Trials, Expedition, Horde, Ranks, Event, Boss Rush and Elite); a settled save at stage 13 (only Mission and Trials); a stage-46 save. Events.open and BossRush.open ask Unlocks.kept, and Home settles every save on opening, so no mode a player had goes away.
- Back paths: the page's Back and the phone's Back (AppGuard closes a sheet first, then phone_back) go to the Modes tab; the end card and the pause menu go to the mode's page; an Expedition fight and the Try window still go Home.
- Pictures (480x960, captures_review/rv_modes/): the Modes page (stage 46 top and scrolled, the old stage-27 save, stage 13), all six mode pages, Element Trials with no hero of the element, Home with the rank badge, the profile sheet.

### What I fixed
- **The one-line hello sat right over the gold button** on Today's Mission, the Weekly Event and Boss Rush (you had to tap OK before you could play). Hints.show takes a `lift` now and a mode's page raises the card above its foot.
- **"Home" on the end card and in the pause menu took you to the mode's page**, not Home. The button now says "Back" when it goes to the mode's page, "Home" everywhere else (battle.gd _leave_page / _leave_word).
- **After an Element Trial** the page came back on the on-duty hero's element, not the one just fought. It comes back on the element you fought now (root meta "mode_page_el").
- **The rank stand-ins were muddy**: the gold chevron tinted cyan, orange and pink came out green and brown. It stays its own gold until Luna's ten insignia (won ones lit, the rest dark).
- **Profile sheet said the rank three times** (title, line, row). The row now reads "Rank 2 / 10" with the badge, the line under the title is the bonus only.
- **Element Trials with no hero of that element** said "Needs an Ice hero" twice (in the card and on the button); now once, on the button.

### Checks after the fixes
- tools/dev/smoke.gd: SMOKE OK (0 failures). tools/dev/modes_check.gd: MODES OK: 78 of 78 cases passed.

### Still open
- Nothing on a phone (touch, scrolling, the phone's Back on a mode page).
- The end card's "Back" and the pause menu's "Back" were checked in code only.
- The Ranks page opens scrolled to the next rank, so on an early rank the page's own header and name are scrolled away (as designed: "the next one big and scrolled into view"). Rudy may prefer it to open at the top.
- Balance of the new schedule (Cadet first met at 25, Boss Rush at 35 with stage-21 bugs) and economy_check on the new schedule: not run.
- Luna has not reviewed the build.
