# The first hour, 7 Dec 2026 (for Rudy and Luna)

Two checks of a brand-new player's first hour, merged into one list:
- PLAY: a fresh save played by the game's own autopilot from the title to stage 15 (480x960), with a picture of
  every Home visit, pop-up, fight start and end card.
- CODE: a read of every unlock, hint, guide, goal line and red dot a new player meets up to stage 15.

The lens is SETTLED-2026-12-07.md: the HOME LAW ("Home shows what the player can do NEXT, not everything he could
do"), one new thing at a time ("never two at once"), every new mode says what it is for in ONE sentence, short
wording, and the page grammar (one star, one gold action, nothing covering it).

Pictures are in `captures_review/firsthour2/` (on the laptop only; that folder is not in git). Named
`<stage cleared>_<page>.png`.

## What is already good
- The title is clean, and no Welcome back or What's New pop-up appears in the first hour.
- The first Home says "Win your first fight" with PLAY marked FREE.
- The stage-1 lesson "HOLD TO FIRE, DRAG TO FLY" works, and the ability lesson needs no words.
- The Element Trials hello ("Win shards to ascend your heroes.") is the model one-sentence hello.
- The Modes grid follows the settled order with NEW chips.

## In short
The first hour talks too much in the wrong places and too little in the right ones. Home shows about 11 things to
tap. Unlock pop-ups pile up back to back. Yet Today's Mission, Fuel, Recruit, Patrol, Season and the Lab arrive with no
word at all. The goal line sends the player after optional loot while he keeps losing for want of a building.

---

## HIGH

### 1. The Campaign map guide gets stuck on screen (stage 7)
- **Moment:** the first Home visit after stage 7, right after the Core Pulse pop-up.
- **What he sees:** a one-step guide ("Campaign map: Replay stages for bounties and stars." + GOT IT). The phone's
  Back does not close it. If he taps a bottom-bar tab instead, the guide follows him there. On Heroes it covers the
  gold LEVEL UP button, while the Heroes page's own "His element" guide is open too: two guides on one screen.
- **Why it hurts:** the one gold action is hidden, two boxes talk at once, and Back does nothing (the check pressed
  Back 8 times). It counts as seen the moment it shows, so it never comes back to finish properly.
- **Fix:** hints.gd tour(): `layer.set_meta("back", <close>)` so AppGuard.close_top_sheet closes it. hub.gd
  _on_nav_tap / _setup_view_manager: free `Hints.tour_on(self)` when another page opens (or parent the tour to the
  page it belongs to). Mark it seen on GOT IT, not on show.
- **Pictures:** `7_heroes.png`, `7_popup1_tour_map_bounty.png` to `7_popup8_tour_map_bounty.png`

### 2. Four marks call him away before he has played once (first Home)
- **Moment:** the very first Home, before the first fight.
- **What he sees:** next to "Win your first fight" and the big PLAY: red dots on PODS (a new save has a free pod),
  on GIFTS (the Day-1 gift) and on the Store tab, a gold dot on the Map chip (the unread stage-1 story note), an
  element chip next to STAGE 1 (elements come at stage 6), the enemy Intel pill, and "Next AUTO pilot · after
  stage 3".
- **Why it hurts:** a stranger's eye goes to the red dots first, not to PLAY. The element chip shows a system that
  has not been introduced.
- **Fix:** a "first-fight mode" in hub.gd _refresh_dots / home_marks / rail_claim: while stage_unlocked <= 2, no
  Pods, Gifts or Store dots and no Gifts button. Campaign.fresh_note: treat the planet-1 note as read once the stage-1
  briefing has played. _build_home_clean / _paint_weak: hide the element chip until Unlocks.open(s, "elements").
- **Picture:** `0_home.png`

### 3. Home asks for about 11 taps, and flags the same reward two or three times (stages 2-15)
- **Moment:** every Home visit, worst at stages 5-15.
- **What he sees:** at stage 5: PODS dot, PATROL NEW, DAILY dot, GIFTS dot, gold Map dot, RECRUIT glowing with a
  dot beside PLAY, dots on the Store, Heroes and Quests tabs, a goal line and a Next line. At stage 12 the right rail
  has 6 buttons (PODS, PATROL, SEASON, LAB, DAILY, GIFTS), 3 NEW chips, and the daily-twist row. Doubles: DAILY = the
  Quests tab dot again, GIFTS = the Store dot again, PODS repeats the Store's free pod. Bounties get the Map dot, a
  guide AND the goal line. Today's Mission gets the goal line, a daily Modes dot AND its NEW chip. NEW chips on
  Patrol, Season and Lab stay until tapped (PATROL NEW from stage 4 to 15). The Lab's dot is lit almost all the time
  (it lights when any project is affordable, not only when one is done).
- **Why it hurts:** this breaks the HOME LAW. Many things compete with one goal line and PLAY.
- **Fix:** one signal per thing (hub.gd home_marks / _refresh_dots). Hide DailyButton and GiftsButton while the
  matching bar tab carries the dot (or drop the bar dot). Fold PODS into the Store dot. Bounties: Map dot + the one
  guide, no goal line. Mission: NEW chip on the first day, then no Modes dot (it is optional). Lab dot only when
  research is done (Research.ready). Home NEW chips expire after one visit. Cap the right rail at 3; the rest go one
  tap deeper, still there but quieter.
- **Pictures:** `5_home.png`, `12_home.png`

### 4. Unlock pop-ups arrive back to back, out of order, far from the stage that earned them
- **Moment:** any Home visit after a few stages played in a row with the end card's gold "Next stage".
- **What he sees:** on Home, one unlock pop-up opens the next as soon as it closes (hub.gd _announce_new chains
  them). In the check: stage 7 = Core Pulse then the map guide; stage 11 = Daily Twists then Forge. A player who chains
  stages 1 to 7 comes back to four full-screen pop-ups in a row, in table order (AUTO, Core Pulse, The Base,
  Elements), so Core Pulse is told before the Base it belongs to. After "Show me" the chain carries on on the other
  tab.
- **Why it hurts:** Rudy's rule is never two sheets in a row. The second message gets buried. (The unlocks.gd
  header even says "ONE system a visit"; the code does not do that.)
- **Fix:** in _announce_new drop the tree_exited chain: one pop-up per Home visit, sorted by Unlocks.stage_of(). Skip
  the map guide and tips on a visit where a pop-up already showed (a "moment this visit" flag). Better still: announce
  on the end card of the win that earned it, one line under the title ("NEW: The Base" + a dark SHOW ME); "Next
  stage" stays gold.
- **Pictures:** `11_popup1_moment.png`, `11_popup2_moment.png`, `7_popup1_moment.png`

### 5. Six new things arrive with no hello at all
- **Moment:** stages 4-12.
- **What he sees:**
  - **Today's Mission (stage 7)**, the first new mode, gets only a NEW chip on Modes (its unlock is "quiet"); its
    stage-7 visit goes to Core Pulse. Its words exist three times, slightly different, and none says what it pays.
  - **Fuel (stage 4):** the counter (60/60) and the 5-Fuel price on PLAY appear silently; "Next stage" charges it
    with no word.
  - **Recruit Beacon (stage 5):** glows beside PLAY with "2", later "12"; it is not in the unlock table at all.
  - **Patrol (4), Season (8), Lab (12):** a NEW chip only. Their unlock sentences exist but are never shown (quiet
    texts never display). Patrol's even mentions a drone the player does not have yet.
  - The "Auto next stage" tick appears on the stage-3 end card with no word.
- **Why it hurts:** SETTLED says every new mode arrives with NEW and a one-line hello giving its purpose and reward.
  A new currency and a random recruit system shown to a new player with no context.
- **Fix:** unlocks.gd: Today's Mission not quiet, one sentence: "Today's Mission: one new fight a day for crystals;
  win days in a row for more." (the same line in ModePage.LINES.mission; drop "mission" from mode_page.gd HINT). Add
  entries for Fuel ("Fuel: each stage costs 5; it refills by itself."), Recruit ("Recruit Beacon: open beacons to
  call new heroes."; BeaconPage.home_open reads Unlocks.open(save, "beacon"); add to Unlocks.open_home), Patrol
  ("Patrol: loot piles up while you are away."), Season ("Every fight moves you up a track of rewards.") and Lab
  ("Research: upgrades that finish while you are away."). For the small ones use a first-sight hint card on Home or
  the NEW chip's first tap, not a full pop-up, so the one-pop-up-a-visit rule holds. Rule for builders: every
  Home-visible button gets an Unlocks entry, so the unlock table is the one source.
- **Pictures:** `5_home.png`, `7_modes.png`, `12_home.png`

### 6. New things open in clusters on the same stage
- **Moment:** stages 4, 5, 7, 10 and 12.
- **What he sees:** stage 4: Patrol + Fuel + the Daily Spin (which adds the Gifts button and Store dots). Stage 5:
  The Base + Recruit + base slot 2. Stage 7: Core Pulse + Today's Mission. Stage 10: Sparks + Daily twists + planet 2
  + free weekly/monthly packs + x1.5 speed (silent) + Med Bay + slot 3. Stage 12: Element Trials + Research Lab +
  Hull Plating.
- **Why it hurts:** the settled pacing (one thing every few stages, never two at once) only covers the Modes. Home
  buttons, currencies and Store freebies still arrive in bunches.
- **Fix:** re-space in unlocks.gd and each system's own FROM constant so each stage brings at most ONE new thing on
  Home. For example: Spin with the gift track at 2; Recruit at 9; Season 8; twists 13; Forge 14; Research 16;
  weekly/monthly packs with the Season. Exact stages for Rudy to approve.
- **Pictures:** `5_home.png`, `10_home.png`, `12_home.png`

---

## MEDIUM

### 7. The goal line sends him after loot, not what he needs (stages 4-14)
- **Moment:** every Home visit from stage 4, especially after losses.
- **What he sees:** "A star chest is waiting in the Campaign" on every visit from 4 to 14. Meanwhile the run lost 9
  of 10 fights from stage 6 with the free base slot never built and 300-700 coins unspent. The chain puts research,
  season rewards, star chests, bounties, free pods and free packs above "Level up Rook" and "A base slot is free".
  Each of those already has its own dot. "Quests > Career" and "Spotlight ... for 2x quests" are jargon.
- **Why it hurts:** the ONE "what next" line is spent on errands the dots already announce; the real path (level
  up, build, next stage) is pushed down.
- **Fix:** goals.gd next(): never name anything that already has its own dot (pods, packs, season, research ready,
  mission, bounties). After a loss on the current stage rank "A base slot is free: build on it" and "Level up
  <hero>" first. The loss card's gold button names the empty base slot when there is one. Reword "Rook needs shards:
  hero quests".
- **Picture:** `10_home.png`

### 8. Fuel runs dry inside the first hour (stages 5-15)
- **Moment:** from stage 5, when stages start to cost 5 Fuel.
- **What he sees:** Fuel starts at 60; a lost stage is not refunded. After about 11 paid fights the bar read 5/60 at
  stage 16. A real player who retries his losses (this run lost 9 times) runs dry around stage 10-12.
- **Why it hurts:** a first-hour wall made of a currency nobody explained. The first "not enough Fuel" sheet becomes
  his introduction to Fuel.
- **Fix:** energy.gd / battle.gd _end_run: refund Fuel for a lost Campaign stage he has never cleared (or raise
  FREE_STAGES). Together with Fuel's hello (finding 5). Numbers go in the balance pass.
- **Picture:** `15_home.png`

### 9. The win card is a wall of unlabelled icons (stages 5 and 10)
- **Moment:** the stage 5 and stage 10 end cards.
- **What he sees:** stage 5: a BOSS TROPHY tile plus 9 part and material tiles. Stage 10 "AREA COMPLETE": season
  XP, "Hive World cleared!", next planet, 3 trophy tiles, coins/XP/kills, "SPARKS JOINS YOU" and 11 more tiles.
- **Why it hurts:** SETTLED Modes 6 says one picture per prize with a count, tap for the list. A new player cannot
  tell what the icons are, and the card fills the screen.
- **Fix:** battle.gd _show_end: fold parts and materials into ONE pod picture with a total count that opens the full
  list on tap. Keep coins, XP and the one headline (the new hero, the trophy).
- **Picture:** `10_fight_end.png`

### 10. Hint cards cover the gold LEVEL UP (Heroes page, stages 7 and 12)
- **Moment:** first visits to Heroes.
- **What he sees:** at stage 12 the "Heroes and planets: One element is strong on each planet. OK" card sits over
  LEVEL UP for its 9 seconds. At stage 7 "His element" covers the hero's face (and the stuck map guide covers LEVEL
  UP, finding 1).
- **Why it hurts:** the page's one gold action is the next step, and it is hidden.
- **Fix:** hints.gd show(): the caller in gear.gd passes a lift equal to the gold button's height (or a top
  position) so hint cards sit above the info card, never over the gold action.
- **Picture:** `12_heroes.png`

### 11. The Heroes page shows everything from minute two
- **Moment:** the first Heroes visit (the goal line sends him there at stage 2), and again at 12.
- **What he sees:** with one hero: Weapon, Loadout, Ability, Talents, Stats, Cards, a Looks hanger and All heroes.
  Loadouts open at 13; Talents (the Star Chart) has no unlock at all and lights a red dot on its rail AND on the
  Heroes tab from the first coins on. At stage 12: 7 marks (NEW chips on Base, Drone, Forge, Cards and Sparks' face,
  a dot on Talents, a "!" on Rook). "ATTACK +6%" at Lv.1 with no source; a bare "5/1" chip with a part icon.
- **Why it hurts:** a second coin sink with a red dot competes with LEVEL UP. "5/1" and "+6%" fail the "how strong is
  it" question.
- **Fix:** an Unlocks entry "talents" (e.g. stage 9, "Star Chart: lasting boosts for every hero."); hide its rail
  and dots until then. Show Loadout only from 13. Tab NEW chips clear on the first visit to the page. Write the part
  cost into the LEVEL UP price ("90 + 1 Alloy"), have/need.
- **Pictures:** `1_heroes.png`, `12_heroes.png`

### 12. The first fight stops before he has moved (stages 1 and 11)
- **Moment:** the very first fight.
- **What he sees:** the fight pauses on "INCOMING TRANSMISSION / HIVE WORLD / Planet 1 of 6", a typed message and a
  gold Launch. The same story is the Campaign note "First contact", which is what lights the Map dot on Home. Again
  at stage 11 for the Scrap Belt.
- **Why it hurts:** an uninvited sheet blocks the first touch of the game, and the same words appear twice.
- **Fix:** skip _maybe_brief on planet 1 ("HOLD TO FIRE, DRAG TO FLY" is the first fight's only voice), or keep it
  and mark the note read when it plays (then finding 2's Map dot goes too).
- **Picture:** `1_fight_brief.png`

### 13. Pop-up and guide words are too long, and terms clash
- **Moment:** the unlock pop-ups at 3, 6, 10, 11, 15 and their guides.
- **What he sees:** Sparks: three sentences of mechanics. Elements: two new terms in one pop-up ("ranking up",
  "essence"); "Ranking up" now clashes with the Ranks mode while Home and Heroes say ASCEND; the guide says "what it
  beats" though SETTLED dropped "weak"; it speaks of planets in one place and enemy kinds in another. Forge: seven
  guide boxes of 15-25 words with UI jargon ("NEED = you are short. Load puts it in the forge."). Expedition: no
  reward, and the Modes page repeats it straight after.
- **Why it hurts:** Rudy's short-wording rule and the one-sentence purpose rule.
- **Fix (new lines):**
  - Elements: "Elements: a hero is stronger on planets of his element." Essence moves to the Ascend sheet; "Ascend"
    replaces "Ranking up" everywhere; the guides say "planets" only. hero_element: "Tap to see where he is strong."
  - Sparks (hub.gd _hero_gift_moment): "Strong on Scrap Belt. Yours, free." (the mechanic lives in his Stats).
  - Expedition: "Expedition: three fights in a row for a big prize; your cards and lives carry over." Drop "run"
    from modes.gd _tips.
  - AUTO: "Let the autopilot fly." (or quiet, see 16).
  - Forge: each guide 2 steps of 10 words or fewer ("Three parts make one better part." / "Tap MAKE."); rewrite
    when the Forge becomes READY NOW / REFINE / CRAFT.
- **Pictures:** `6_popup1_moment.png`, `10_popup1_moment.png`, `11_popup2_moment.png`, `15_popup1_moment.png`

---

## LOW

### 14. The Modes tab is empty for six stages, and its tiles do not say what they are for
- **What he sees:** stages 1-6: the Campaign banner and a big empty page. From 7 the tile lines are "Iron Sky" (the
  day's twist) and "Hero shards", not purposes.
- **Fix:** modes.gd _build_clean: one locked silhouette tile for the next mode (Unlocks.next_up(save, "modes"):
  "Today's Mission · stage 7"), as the addendum asks. Tile line = purpose ("A new twist every day", "Earn shards to
  ascend"); the twist name moves to the mode page.
- **Pictures:** `1_modes.png`, `7_modes.png`

### 15. Fight controls are explained on Home; the twist row shows before its explanation
- **What he sees:** AUTO (3) and Core Pulse (7) are full-screen pop-ups on Home with only "Got it", far from the
  control. The daily-twist row appears on Home one visit before its pop-up (stage 10 went to Sparks).
- **Fix:** make "auto" and "pulse" quiet and teach them in the fight (AUTO's ring already breathes; add a one-line
  first-use caption like "HOLD TO FIRE, DRAG TO FLY"). Hide the twist row until "twists" is seen.
- **Pictures:** `3_popup1_moment.png`, `7_popup1_moment.png`, `10_home.png`

### 16. Small Home noise: the Next line, the rocks, the bare arrows
- **What he sees:** "Next" names explainers he never acts on (Elements, Core Pulse, Season Pass, Loadouts,
  "Drone · pilot Lv.8": the last pilot-level gate). It sits right above the goal pill: two lines pointing forward.
  The placeholder floating rocks (settled: delete) still drift on Home and Modes. A bare "‹ ›" pill under Enemies.
- **Fix:** Unlocks.milestones(): skip quiet entries and explainers, so Next names a mode, hero, building or planet;
  hide it when the goal pill is already a stage line. Gate the drone by stage. Delete the code-drawn rocks. Label the
  arrows or merge them into the Map chip.
- **Picture:** `1_home_open.png`

### 17. Code comments that disagree with the code (a trap for builders)
- **What:** unlocks.gd says "ONE system a visit" (the code chains). goals.gd STAGE_OPENS {10: "game speed x1.5"} is
  overwritten, so x1.5 opens silently. goals.gd says the Trial opens at pilot Lv.5 (it is stage 12). hints.gd says
  hints never appear on Home (map_bounty does). Tips.first is still called although Tips is off, so the card pick
  has no lesson beyond "Tap a card to take it · hold to read more".
- **Fix:** correct the comments, remove the dead Tips calls, decide whether x1.5 gets a NEW chip on the speed
  button.
- **Picture:** none

---

## Limits of this check
- Every pop-up was answered "Later", so the base was never built; the map, pods, quests, Patrol and Recruit were
  never opened (which is why the star-chest goal stuck and NEW chips lingered).
- The autopilot with no base lost from stage 6 (9 losses); losses were turned into wins without charging Fuel again,
  so a real player runs lower on Fuel than shown.
- Not checked: the Campaign story note, the bounty and mission pages, Patrol, the Recruit page, sound, a real phone,
  and the 480x800 / 480x1100 sizes.
- The driver and full log: `captures_review/firsthour2/fh2_driver.gd.txt`, `fh2_run.log`; saves after stages 0-15 in
  `captures_review/firsthour2/saves/`.
