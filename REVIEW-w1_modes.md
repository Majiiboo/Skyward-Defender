# Modes pages after the audit (part "w1_modes", 10 Dec 2026)

What this is: the Modes findings of AUDIT-au_modes.md that were mine to build (2, 3, 4, 8, 10, 14, 15), plus
SETTLED-2026-12-10 row 7 and play note 22 (Today's Mission). Display and layout only: no price, prize, unlock, odds or
fight rule was changed, and a smoke check says so.

Pictures: `captures_review/w1_modes/` (480 x 960), `before_<page>.png` and `after_<page>.png`. Saves: an early one
(stage 8), the rich test save (stage 27) and the same moved to stage 46 (every mode open). Remake them with
`bash tools/dev/w1_modes_shots.sh after`.

Quick check: SMOKE OK (0 failures), with a new block "w1_modes".

## What changed, finding by finding

### Today's Mission (row 7, note 22, finding 2): `before_mission_early.png` -> `after_mission_early.png`, `after_mission_rich.png`
- The banner is cut from higher up in Luna's painting, so the hologram ring is whole, and its top now fades softly
  into the page like its foot does. Nothing was repainted: it is a different crop of her picture
  (tools/cut_modes.gd, BAND_TOP) and a fade in the banner's shader.
- The page answers the four things at once, top to bottom:
  1. What you fight: the faces of that stage's enemies, the stage's name, "A stage you cleared, changed for today".
  2. What is different: each twist as a row with words ("+ Lone wolf: Damage +40%, pilot HP +50%").
  3. What you get: every item of today's prize side by side, each with its picture, amount and name.
  4. What to do: the three goals, each with what it pays (picture and amount) at the end of its row.
- The third goal reads "Keep 75% health" (it read "Lose under 25% health", which sounds like an order to lose). The
  rule is the same. The same words now show on the Campaign stage sheet and in the fight's goal list, because all
  three read one text.
- The button is a plain "FIGHT" (it said "FIGHT · Stage 7" on a save standing at stage 8).
- The line under the name is shorter: "A new fight every day."
- The mission system itself is untouched (your stage plus a scenario).

### What is different, in words (finding 3): `after_trials.png`, `after_ranks.png`, `after_event.png`
- On Today's Mission, Element Trials, Ranks and the Weekly Event the twists are rows now: icon, name, one line.
  Green and "+" for one that helps, red and "−" for one that hurts. The tap-for-a-toast is gone.

### Ranks opens on its painting and name (finding 4): `before_ranks.png` -> `after_ranks.png`, `after_ranks_all.png`
- The page no longer scrolls itself down when it opens.
- Under the banner: the rank you hold with your total bonus (or "No rank yet"), then ONCE "Every rank: +6% attack,
  +6% base, for good", then the next rank big with its twists in words and the two ranks above it dimmed.
- "All 10 ranks" unfolds the whole climb; "Fewer" folds it again.

### Horde and Boss Rush say what is special (finding 8): `before_horde.png` -> `after_horde.png`, `before_bossrush.png` -> `after_bossrush.png`
- The grey "NO RUN YET" is gone. The big "your best" block shows only when there is a best.
- Horde: two small facts with pictures ("A prize every 5 waves", "A boss every 10"), the boss that closes a wave
  stands beside that wave's number on the prize track, and the start wave is explained in one line ("You start at
  wave 11. The waves before it are too easy for you now."). The two number tiles show only once a run was played.
- Boss Rush: THE LINE, the twelve bosses in the order you meet them, six a row, with their names. A boss your best
  run got past is lit with a green tick, the next one to beat wears the gold ring, the rest wait dimmed. A caption
  says "After the 12: two at a time". Two facts under it: coins a round, a prize every 4 rounds.
- The line is built for Luna's busts: the page reads `icons/boss_bust_<id>.png` as soon as those files exist and
  falls back to her fight pictures until then (see "Not done").

### The Modes hub (finding 10): `before_modes_early.png` -> `after_modes_early.png`, `before_modes_late.png` -> `after_modes_late.png`
- One "next up" tile after the open ones: the next mode's picture dimmed, a padlock, its name, "Clear stage 12". A tap
  says "Clear stage 12 to open it". Only ever one. None when every mode is open.
- The small line on every tile now has one job, what the mode pays: "Crystals, every day", "Hero shards", "The big
  prize pod", "Crystals and Keycards", "Stronger for good", "Event prizes", "Hero Cores", "Essence and shards".

### Expedition picker (finding 14): `before_exp_pick.png` -> `after_exp_pick.png`, `before_exp_prize.png` -> `after_exp_prize.png`
- One line under the name: "Choose your path. Cards and health carry over."
- The prize sheet shows the house reward tiles (picture, amount, name) instead of rows of text.

### Weekly Event (finding 15): `before_event.png` -> `after_event.png`
- Under the points bar: "A win: 20 points. A clean win: up to 30. A loss: 5." (read from the rule, so it cannot drift).
- The points read "0 / 20 points" (the next prize's number), and the prize caption "Next prize: 20 points".
- The place and the week's twists as on Today's Mission; the button a plain "FIGHT".
- The "Event store" link and "Claim reward" are 50 high now (touch size).

## One thing outside my list of files
Almost every finding lives in `mode_page.gd` (the one script behind the six mode pages), which the task's file list
did not name. I edited it, since the findings cannot be done anywhere else; no other build was said to own it. I
also changed three older smoke checks that tested the old wording or layout (the third goal's words, the Horde and
Boss Rush prize captions, the mission's prize picture).

## Not done, and why
- Luna's boss busts are not cut. No cut version exists in the project, so Boss Rush shows her fight pictures for
  now (the Thornwing is a stand-in there). The cutting job: `art_src/bosses/boss_<id>_bust.png` (twelve, 1024 x 1024
  on black) -> `icons/boss_bust_<id>.png`, black keyed away, cropped to the bust, 256 x 256, for the ids thornwing,
  hive_mother, wrecker, queen, smelter, caldera, refractor, monolith, tempest, stormheart, overseer, prime; then an
  import. The page needs no change after that.
- "Abandon" moved into the top corner of an Expedition run (part of finding 14): that is the run view, and my task
  gave me the picker only.
- The end cards (findings 1, 5, 6, 7, 9) and the Campaign page (11, 12): not mine in this wave.
- Ten small twist icons for the mission-only twists that borrow another twist's icon (audit, finding 3 "later"):
  with the words beside them the borrowed icons no longer mislead, so this can wait.
- Horde's lower half is still empty on a tall screen. It now says what the mode is, but it has no picture subject of
  its own under the banner.

## Not checked
- No phone: touch, frame rate and how the banner's fade looks on a real screen were not seen.
- No fight was played from these pages by hand. The long check (modes_check, every way into a fight) was not run.
- Today's Mission after one, two or three goals are won; the Event with points and a prize waiting; Ranks with
  ranks already won; Boss Rush with a best run (lit bosses, ticks): built and read in code, not captured.
- Screens shorter than 960: Today's Mission fills a 960 screen almost exactly, so on a shorter phone the streak row
  sits under the fold (the page scrolls).
- The thirteen other mission scenarios (only Lone Wolf was on screen), three-twist days included.

## Questions for Rudy
1. The "next up" tile on the Modes hub: you took a "Next ... after stage N" text line out on 7 Dec. This is a dark
   tile with the picture, not a line of text. Keep it? (One switch turns it off: modes.gd TEASER.)
2. The tile lines now only say what a mode pays. That drops "Done today", "In progress" (Expedition), your rank's
   name and the event's time left from the tiles. Are any of those missed?
3. Horde's start line says "The waves before it are too easy for you now." Good, or too blunt?
4. Boss Rush: the bosses you have not met in the Campaign are shown too (dimmed, with names). Hide their names and
   faces until met, or is the line a fair preview?
5. Every mode banner now fades at its top, not only Today's Mission, so the six pages stay one family. Agreed?

## Asks for Luna
1. Nothing new to paint for this part. The mission banner works as a re-cut (her repaint is not needed).
2. A look, please, at `after_mission_early.png`: is the hologram whole enough, and does the planet under it read?
3. Later, small: a Horde subject for the page under the banner (for example the swarm's "wave marker", about
   448 x 160 on black) if she wants the page to have one; and the ten twist icons named in the audit.
4. Thornwing has no bust-quality fight picture; his bust in art_src/bosses fixes that once the busts are cut.

## Review (10 Dec, second look: branch review-w1_modes)

Verdict: good to merge. Full notes: REVIEW-rv_w1_modes.md. Pictures: `captures_review/rv_w1_modes/`.
- Checked: the whole diff; the locked files (untouched); every pay, prize, unlock and points table printed on main
  and on this branch and compared (the same, line for line), and the Event's Claim pressed on the page on both
  (pays one Keycard both times); fast taps on "All ranks", the next-up tile and the prize picture; SMOKE OK;
  the long check MODES OK: 78 of 78.
- Captured what the builder had not: the Mission with goals won, Ranks with ranks won, Boss Rush and Horde with
  a best run, the Event with a prize waiting; also 864 wide, Reduce motion and an 800-tall screen.
- Fixed: the Event read "45 / 40 points" with a prize waiting (now counts to the next prize not reached, "45 / 70");
  the next rank's "Stage 60" chip stretched into a bar (now a chip); twist rows one size larger (14 / 13).
- Left: bust cutting, Horde's empty lower half, the questions for Rudy (listed in REVIEW-rv_w1_modes.md).
