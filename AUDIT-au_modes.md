# Audit: Campaign and Modes (part "au_modes", 10 Dec 2026)

An audit only: no game code was changed. Pictures are in `captures_review/au_modes/` (480 x 960, made-up saves in
their own save folder; the real save was never touched). Measured against Home and the Heroes page as they are today
(`ref_home_mid.png`, `ref_heroes_mid.png`), DESIGN-BAR.md and the notes of 10 Dec.

Saves used: fresh (stage 1), early (stage 8, Rudy's point in his play notes), stage 16, mid (stage 26), late
(stage 46, every mode open), plus made-up Expedition states (picker, a run on Expedition 1 and 5, beaten, failed).

Already decided or being built, so NOT re-reported as new: the U-shaped Campaign route (two mock-ups coming), the
Today's Mission page rework (SETTLED row 7; finding 2 only adds what the pictures show on top of it), first minutes,
Thornwing gas, Recruit banner, welcome-back box, lost taps.

## The short version

- The Modes hub and the pages' TOP halves are at the standard: Luna's tiles and banners carry them.
- The weak half is the END of every mode. The fight's end card tells the mode's real prize as a line of small text
  and shows the ordinary coins as the pictures. A promotion, a beaten planet and a beaten expedition, the three
  biggest moments in this area, are the plainest screens in it.
- "What is different about this fight" is hidden behind unlabelled icons on four pages.
- Ranks opens scrolled past its own painting and name.

## Findings, ranked by how much a player feels it

### 1. Every mode's end card says the real prize in small text and shows the small pay as pictures
- Pictures: `end_daily_win.png`, `end_trial.png`, `end_event.png`, `end_rank.png`.
- What a player sees: after Today's Mission the card stacks four lines in three colours ("LONE WOLF · step 3 of 3",
  "TODAY'S REWARD: 615 coins + 6 crystals + 3 Suit Patch", "STREAK · day 1", "STAGE 7 · RING GAP") and then three
  picture chips that show the stage's ordinary coins, XP and a keycard. The Element Trial does the same ("FIRST CLEAR:
  300 coins + 2 Laser Essence + 10 Rook shards" as text). A grey "+45 season XP" line sits above everything.
- Why below the standard: rule 2 (a picture, not a sentence) and rule 1 (one focal point). The thing he played the
  mode FOR is the hardest thing to read on the card.
- Smallest fix: in the mode branches of the end card, show the mode's prize as ONE row of reward pictures (the same
  `Rewards.token` the mode pages use) in place of the text lines, keep one small line (mode name and step), and move
  the season XP into the chip row or drop it from the card.
- Files: battle.gd `_show_end` (the daily, etrial, event, bounty, horde and rush branches, about lines 7700-7770).
- Effort: M. Luna: no. Rules or economy: no.

### 2. Today's Mission page: what the pictures add to the agreed rework
- Pictures: `mission_early.png`, `mission_late.png`.
- Confirmed: the banner's top edge is a hard cut through the hologram ring (only the foot fades; the corners are
  rounded by the shader, the top is not faded).
- Also seen: (a) the two twist icons have no words, so "what is different today" needs a tap and then a toast that
  disappears; (b) step 3 reads "Lose under 25% health", which reads like an order to lose; (c) the button says
  "FIGHT · Stage 7" on a save whose current stage is 8 (the code fights the stage BEFORE the one you are on, and one
  lower again when that is a boss stage), so the number matches nothing the player knows; (d) "Today's prize" is one
  keycard picture with a "3" and no word; the three step prizes are small unlabelled pictures.
- Smallest fix: add a top fade to the banner shader (the foot fade already exists); twists as short rows with words
  (finding 3); step 3 worded "Keep 75% health"; the button just "FIGHT", with the place as a small line above it
  ("Ring Gap · your last cleared stage"); the prize row shows all of today's prizes side by side with amounts.
- Files: mode_page.gd `BANNER_SHADER`, `_scene`, `_mission`, `_twists`; promotion.gd `untouched_text`.
- Effort: S to M. Luna: only if the top fade still cuts the ring badly (then a re-cut of mode_mission_scene with more
  sky above the ring). Rules: no (hand-made daily fights stay "later, Rudy's call").

### 3. "What is different" is hidden behind unlabelled icons on four pages
- Pictures: `mission_early.png`, `trials_late.png`, `ranks_late.png`, `event_late.png`.
- What a player sees: one green and one red square with a small picture. Nothing says "enemies move faster" until
  he taps one. Several different twists also borrow the same icon (the "thick shells" picture stands for five
  different twists, good and bad ones), so even a learned icon does not mean one thing.
- Why below the standard: the two-second test. The twist IS the mode's identity on Mission, Trials, Ranks and Event.
- Smallest fix: `_twists` draws each twist as a short row: icon, name, the one-line effect ("Swift enemies · move 25%
  faster"), green or red. Two or three rows fit where the icon row is now; the tap-for-toast goes.
- Files: mode_page.gd `_twists` (one function, used by all four pages).
- Effort: S. Luna: not needed for the fix; LATER about ten small twist icons for the mission-only twists that borrow
  one (list in promotion.gd MODS, the entries with an "icon" key). Rules: no.

### 4. Ranks opens scrolled past its own painting and name
- Pictures: `ranks_late.png`, `ranks_mid.png` (the page exactly as it opens).
- What a player sees: no banner, no word "Ranks". The page starts mid-list at "Win a hard fight once", then ten rows
  that each repeat "+6% attack · +6% base". Luna's Ranks painting (icons/mode_ranks_scene.png) exists and is the first
  thing on the page, but the page jumps down to the next rank at the bottom of the climb as it opens.
- Why below the standard: every other mode page opens on its painting and name; ten identical lines break rule 2.
- Smallest fix: do not scroll on open. Under the banner show: the rank he holds and his total bonus, the NEXT rank big
  with its twists, the two ranks above it dimmed, and a small "All ranks" that unfolds the rest. Say the bonus once
  ("Every rank: +6% attack, +6% base, for good").
- Files: mode_page.gd `_ranks`, `_rank_row`, the `ensure_visible` call at the end of `_build`.
- Effort: S to M. Luna: no. Rules: no.

### 5. A promotion is a permanent upgrade and ends on the ordinary small card, without the insignia
- Picture: `end_rank.png`.
- What a player sees: "PROMOTED!", "RANK: CADET", "For good: +6% attack · +6% base" as three text lines on the same
  card as any stage. Luna painted ten rank insignia; none is shown at the moment the rank is won.
- Why below the standard: "worth upgrading" needs the permanent wins to feel big. This is one of only ten in the game.
- Smallest fix: after the card (or in place of its text lines) the existing achievement moment with the new insignia
  large, the rank's name, and the bonus line; then the normal buttons.
- Files: battle.gd `_show_end` (the `_promoted` branch); UIStates.achievement (already used by Campaign);
  Promotion.insignia.
- Effort: S. Luna: no (the insignia exist). Rules: no.

### 6. "Planet cleared" is plain for a once-in-ten-stages moment
- Picture: `camp_cleared.png`.
- What a player sees: the planet small on a flat grey disc, "PLANET CLEARED", "Next: Magma World", an outline "Got
  it". No stars earned, no chest, no look at what comes next.
- Why below the standard: rule 7 (the flat grey disc), and rule 4 (show what is next: the next planet and its boss
  are painted and not shown).
- Smallest fix: the planet on its own glow instead of the disc; under the title the stars he earned on this planet
  (n of 30) and its three chests lit or dark; the next planet's picture small and dark with its name; the button gold.
- Files: stage_map.gd `_planet_cleared`; ui_states.gd `achievement` (the disc behind "tex").
- Effort: S to M. Luna: no. Rules: no (it shows what exists, it pays nothing new).

### 7. A beaten Expedition ends on a small card at the top of an empty page
- Pictures: `exp_won1.png`, `exp_lost5.png` (the reward card after COLLECT, `exp_collect.png`, is good).
- What a player sees: a short card pinned under the header, six tiny chips for the biggest prize in the game, two
  thirds of the screen empty, the planet he just beat nowhere. The failed one says "Locked for 8 h, then a new roll".
- Why below the standard: no focal picture, and the picker one screen earlier is the best-looking page in this area.
- Smallest fix: centre the card; the expedition's planet (already painted) above the title; the prize as reward
  pictures at the size the mode pages use; wording "Try again in 8 h · a new map".
- Files: run_map.gd (the attempt-over view, around line 2744); runs.gd line 1874 (the wording).
- Effort: M. Luna: no. Rules: no.

### 8. Horde and Boss Rush pages are twins and do not say what is special
- Pictures: `horde_late.png`, `bossrush_late.png`.
- What a player sees: the same layout twice. The biggest thing on each is a grey "NO RUN YET". "Start wave 11" is not
  explained (why 11?). The prize track is six identical keycard pictures with a "2" or a "4". The lower 40% is empty.
  Boss Rush never shows a boss.
- Why below the standard: identity in one glance. Words carry it ("Wave after wave", "Boss after boss") while the
  page has room for pictures.
- Smallest fix: Boss Rush: a row of boss faces in the order he will meet them, beaten ones lit, the next one ringed.
  Horde: the start wave as one plain line ("You start at wave 11: you have already beaten the ones before"). Show
  the big "best" block only when there is a best; until then the track is the focal point.
- Files: mode_page.gd `_horde`, `_rush`, `_best_block`, `_numbers`, `_track`.
- Effort: M. Luna: no new painting; her twelve boss busts (art_src/bosses, not wired) would be the right faces: a
  cutting job. Rules: no.

### 9. The endless modes always end on a red "OVER" and a row of zeros
- Pictures: `end_horde.png`, `end_rush.png` (ended by the test after three seconds, so the zeros are honest here; a
  short real run shows the same card).
- What a player sees: "HORDE OVER" in red, "HORDE · WAVE 11 REACHED · BEST 0" in small orange capitals, three chips
  "+0 +0 0". These modes can only end by losing, so every run ends on a failure screen.
- Smallest fix: the wave or round reached as the big number of the card, neutral colour (gold on a new best, as
  now); under it the prize track from the mode's page with the step just passed lighting up, or "next prize: wave 5";
  hide chips that are zero.
- Files: battle.gd `_show_end` (horde and boss_rush branches); mode_page.gd `_track` could be shared.
- Effort: M. Luna: no. Rules: no.

### 10. The Modes hub is one tile on an empty page from stage 7 to 12, and the tiles' lines mix three jobs
- Pictures: `modes_early.png`, `modes_late.png`, `modes_in_hub.png`.
- What a player sees early: Campaign, one tile, then nothing. Nothing says more modes are coming (rule 4, and the
  standing rule "hide locked things plus ONE next-up teaser").
- What he sees late: the line under each name is sometimes what you do ("Endless waves", "Every boss in a row"),
  sometimes what you get ("Hero shards"), sometimes a state ("Expedition 1", "Rookie").
- Smallest fix: (a) after the open tiles, ONE dark tile: the next mode's picture dimmed, a padlock, "Stage 12".
  (b) one job for the line on every tile: what it pays ("Crystals, daily", "Hero shards", "The big prize pod",
  "Keycards", "Stronger for good", "Event prizes").
- Files: modes.gd `_build_clean`, `_tile`, `_short`.
- Effort: S. Luna: no. Rules: no. NOTE: the old "Next ... after stage N" text pill was taken out on 7 Dec from
  Rudy's notes; a dimmed tile is a different thing, but it needs his yes.

### 11. The stage sheet on Campaign: one confusing goal, thin rewards, a boss stage that does not show its boss
- Pictures: `camp_card_early.png`, `camp_card_boss.png`.
- What a player sees: the third star reads "Lose under 25% health". The sheet does not say what the stars are for.
  The reward line is only "First clear +220 XP". Boss stage 20 shows five small "?" discs, the same as any stage.
- Smallest fix: "Keep 75% health" (one text, also used by Today's Mission and the win card); a small chest mark at
  the end of the star rows ("stars open this planet's chests"); on a boss stage the boss large at the top of the
  sheet (a dark shape until met, his painting and name after).
- Files: promotion.gd `untouched_text`; stage_map.gd `_open_card`, `_face`.
- Effort: S. Luna: no. Rules: no.

### 12. Campaign page besides the U: too many tiny marks on a stage, and the star chests are the faintest thing
- Pictures: `camp_mid.png`, `camp_early.png`, `camp_locked.png`.
- What a player sees: a cleared stage carries a green tick, three small stars, and from stage 6 a gold star badge
  that means "a bounty waits" (a gold star beside star ratings; nothing teaches it). Locked stages carry a tiny
  padlock each. There are three commander faces on one page (two story notes and the replay button). The star bar
  with the three chests, the page's reward, is a thin dark line at the very bottom.
- To carry into the two route mock-ups: no tick (stars already say cleared); the bounty mark its own shape, not a
  star; locked stages simply dim (one padlock on the next gate, not ten); the three chests as places ON the route
  (after stages 3, 6 and 10 for example) instead of a foot bar; one story mark a planet.
- Files: stage_map.gd `_draw_node`, `_draw_foot`, `_draw_note`.
- Effort: S inside the route rebuild (M on its own). Luna: no. Rules: no (the chests' star prices stay).
- Fine as it is: the planet itself, the neighbour planets in the corners, the locked planet (`camp_locked.png`),
  the planet sheet (`camp_planet.png`), the Elite view (`camp_elite.png`).

### 13. Bounties have no face
- Pictures: `camp_card_boss.png` (the only place a bounty shows), `camp_mid.png` (the gold star badges).
- What a player sees: a row inside the sheet of a cleared stage: "Bounty · First Hand. No card refreshes." with three
  rewards. There is no list, no count, no tile. By stage 26 twenty bounties wait and the only way to find the good
  ones is to tap stages one by one.
- Smallest fix (no new system): in the planet's own sheet a line "Bounties 3 / 10" and the open ones as small chips
  that jump to their stage; in the stage sheet the bounty row gets its restriction icon larger and the words "Play
  again with one rule".
- Files: stage_map.gd `_open_planet`, `_bounty_row`; bounties.gd (read only).
- Effort: S to M. Luna: one small bounty mark for the route (LATER, with the route art). Rules: no.

### 14. Expedition: the picker does not say what the mode is, the prize is a list, and the look changes at Expedition 4
- Pictures: `exp_pick1.png`, `exp_pick_prize.png`, `exp_run1.png`, `exp_run5.png`.
- What a player sees: the picker is beautiful, and says "3 stages, 3 lives, 24 h", but not the thing that makes the
  mode different (you choose a path; cards and health carry over). The prize is a pod picture with "x6"; its sheet
  is eight plain rows of text. Expeditions 1 to 3 land on Luna's painted ground; from 4 on it is the floating board:
  good on its own, but it will read as a step back right after the painted ones.
- Also: on the painted map the hero's own figure is hard to find; "Abandon" sits bottom centre, where every other
  page has its main button.
- Smallest fix: one line under the name ("Choose your path. Cards and health carry over."); the prize sheet as the
  reward-picture grid the collect card already uses; "Abandon" moved into the top bar's corner as a small item.
- Files: run_map.gd (picker foot, `_dbg_pk_prize`'s sheet, the run view's foot button).
- Effort: S. Luna: ground kits for Expeditions 4 to 12 are the real fix for the change of look (the same kit as
  art_src/exp1_kit: one ground painting and its stop pieces per expedition): a big art job, LATER. Rules: no.

### 15. Weekly Event: the page does not say how points are earned
- Picture: `event_late.png`; end card `end_event.png`.
- What a player sees: "Hunt in the dark.", a prize at 20 points, two unlabelled twists, "0 points", ten prizes, "FIGHT
  · Stage 44". Nothing says a win pays 20 points and a clean win more, so he cannot tell how many fights the week asks.
- Smallest fix: under the points bar one line: "A win: 20 points. A clean win: more." and the bar's end labelled with
  the next prize's number. Twists per finding 3. The button "FIGHT" with the stage as a small line (as finding 2).
- Files: mode_page.gd `_event`.
- Effort: S. Luna: no. Rules: no.

## Already fine (leave alone)

- Modes hub with several modes open (`modes_late.png`): Luna's tiles, one banner, calm, clearly a family with Home.
- Element Trials page (`trials_late.png`): the clearest mode page; prize, element grid, who flies, one button.
- Expedition picker (`exp_pick5.png`, `exp_pick5_locked.png`): the best page in this area.
- Expedition's painted map (`exp_run1.png`) and the station sheets (`exp_fresh1.png`, `exp_station.png`).
- The reward card after COLLECT (`exp_collect.png`).
- Campaign's planet sheet (`camp_planet.png`), Heat sheet (`camp_heat.png`), story note sheet.
- The plain stage-cleared card (`end_camp_win.png`) and the loss card with its tip (`end_camp_lose.png`).
- The Mission page's streak pips and step rows (the idea is right; only the words and labels need the work above).

## Bigger ideas (separate from the findings)

1. ONE shared "mode result" moment: the mode's painting behind the card, the prize as pictures, and that mode's own
   ladder moving in front of him (the track step lights, the streak pip fills, the rank insignia lands). Every mode
   would end by showing progress on the thing it is for. Findings 1, 5, 7 and 9 are its pieces.
2. Boss Rush as a boss gallery: Luna's twelve busts as the ladder on the page; a boss beaten in the Rush lights up.
   It gives the busts a second home besides the planned boss defeat card.
3. The star chests as places on the new Campaign route, and the slot for a story strip between planets, designed
   into both route mock-ups from the start.
4. A slim "today" row on the Modes hub (three small dots: Mission, Event, Expedition) so a daily player sees in one
   glance what still pays today, without re-sorting the tiles (the fixed order stays).
5. Each mode page says what to upgrade for it in one tappable line ("Needs an Electric hero", "Recommended Lv 50",
   "Your base matters here"), so modes pull the player toward levelling, and levelling has a visible purpose.

## Not checked

- No phone: frame rate, touch sizes and real motion were not judged (stills only; no page change or animation was
  watched).
- The fight end cards were forced after about three seconds of play, so the pay shown is small; real long runs of
  Horde and Boss Rush, the Expedition fight cards (LIFE LOST, STOP CLEARED), a Bounty fight and an Elite stage were
  not captured.
- Today's Mission after its three steps, the Event with points and a claim waiting, Trials with a finished ladder,
  Ranks with ranks won: read in the code, not captured.
- The first-time hint boxes (the test saves have hints off), sound, screens shorter than 960.
- Expeditions 2 and 3 on their painted ground, and stations other than the two captured.
