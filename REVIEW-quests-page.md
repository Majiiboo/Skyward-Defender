# Quests page rebuilt (2026-11-30)

Branch: `worktree-agent-a4bf8bbb54d2134e1`. Files: `quests.gd` (rewritten), `tools/dev/smoke.gd` (one new check).
No rule changed: the same quests, the same goals, the same rewards. Only how they are shown.

Pictures: `captures_review/quests/before_mid.png`, `before_other.png` (the old page) and
`captures_review/quests/after_*.png` (the new one). Single shots in `captures_review/quests/before/` and `after/`.

## What changed for the player

Every tab now opens on one small SUMMARY card and never on a long list.

**Daily**
- The summary: a ring cut in five pieces (cyan = taken, gold = ready, dark = to do), "Today", a clock
  "New tasks in 4 h 6 min", and a gold **Claim all** when two or more are ready.
- The five tasks are TILES, two across, each with its own picture (a bug for bug tasks, a Diver for Diver
  tasks, the gem, a card, the base building...), a short name, a thick bar with "n / m" at its end, the
  reward as small chips and one button (gold Claim, or a quiet Go that takes you where the task is done).
- The sixth tile is the BONUS pod ("All 5 done", 200 coins + 10 crystals). It fills as you claim and
  opens by itself with the fifth claim, as before.
- "Fight for 10 minutes" used to read "0/600" (seconds). It now reads "0 / 10 min".

**Career** has three sub-tabs (it opens on the one with something to take):
- **Heroes**: ONE card a hero in place of three rows: his face in his element's colour, his three
  contracts (Wins, Bugs, Ability) as small bars with the shards each pays, and one gold button that takes
  everything he has ready. The hero on duty comes first. Heroes with nothing ready are one slim line each
  (a tap opens the card); past three of those, the rest wait behind "More heroes · n". Heroes you do not own are one line of dark faces with a padlock and a button to
  the Heroes page. Before, only the hero on duty was shown at all.
- **Milestones**: ready ones first, then the ones in progress (closest first), and everything already
  taken folded into one slim green line, "Done · 3" (a tap opens and shuts it).
- **Repeat**: the five repeating goals, each with a "Lv.n" badge.

**Trophies**: a grid of medals, three across. The medal shows what the trophy counts (a bug, a boss, a
gem...) in a ring of its tier's colour with three tier lights; one you have not earned is a dark shape.
The summary counts medals ("15 / 30", Bronze / Silver / Gold). A ready trophy is gold-edged and a tap
takes it; any other tap opens a small sheet: the medal big, the three tiers, what each pays, a Go button.

**Collection**: the category pills now say how far each is ("Enemies 8/24"). The summary is a track with
the four rewards on it (+10, +15, +25, +50 crystals; taken ones ticked, a ready one gold). The entries
are bigger (four across). A tap on any entry opens a small sheet: the picture big, one line about it
(the enemy's intro line, the hero's blurb, what the building does, what the card does), or, for one you
do not have, where to find it and a button there.

**Motion**
- A claim never rebuilds or moves the page: only the one card that changed is swapped in place, coins
  and crystals fly to the wallet and the wallet counts up, the red dots and the summary catch up.
- **Claim all** pays the ready cards one after the other, quickly, each in its place.
- Bars fill from where you last saw them (in this session) to where they are now.
- Ready cards breathe softly; nothing else moves by itself.
- All of it is skipped in Battery saver. Nothing runs per frame when nothing is ready (the only timer is
  the reset clock, every 20 seconds).

**Held to the design bar (DESIGN-BAR.md), second pass: things taken away**
- ONE gold button a view: when two or more are ready, "Claim all" is the gold one and the cards' own
  Claim buttons are gold outlines.
- About six cards at most: Milestones shows the ready ones and the closest few; the far ones wait in one
  slim line "Later · n", the taken ones in "Done · n".
- Words cut: no helper sentence on Milestones, three words on Heroes and Repeat, no Bronze / Silver / Gold
  count row, no "n / m" under every trophy (the sheet has it), no icons beside Wins / Bugs / Ability, no
  floating "+ 400 coins" text (the coins fly and the wallet counts; only XP and shards are said in words).
- Colour only where it means something: gold = take it now, cyan = info, green = done. The purple on the
  bonus tile, the level badge and the XP chip is gone.
- Motion: the bobbing chips and the sweep of light on tiles are out.
- 16 px side margins. Locked parts of Career are shown as one slim padlock line each with the stage that
  opens them ("Hero contracts · Stage 6", "Repeat quests · Stage 3").

## Small fixes on the way (display only)
- The Career red dot now also lights for a ready Repeat quest (its own tab is hidden, so that dot was
  lost) and for a contract ready on a hero who is not on duty.
- Diver and Spitter tasks never got their own picture (the old check looked for "kill" first). Fixed.
- Pilot XP in a reward used an icon that read as a crystal. The chip now says "120 XP".

## What I did NOT check
- Nothing was seen on a phone; all captures are 480 x 800 and 480 x 1040 from the desktop build.
- I drove claims through the capture hooks (Claim all, one claim), not with a finger. Seen in captures:
  Claim all on Daily (4 of 5) and on Milestones, one Repeat claim levelling up in place. NOT seen: the
  fifth daily claim opening the bonus pod, a hero claim, a trophy claim, a Collection claim, and the
  "Done", "Later" and "More heroes" lines opened (the Done line was seen open in an earlier version).
- The pictures were not re-measured for speed on a phone; the page builds more nodes than before on the
  Collection (bigger tiles) and fewer on Career.
- Sound: the claim and coin sounds play as before; nobody has heard them in this layout.
- The Home red dot (progress.gd / contracts.gd) still only knows the hero ON DUTY. A contract ready on
  another hero shows a dot inside Quests (Career, Heroes) but not on Home. That rule lives in
  contracts.gd (another builder): `Contracts.claimable` would need to look at every owned hero.
- The small first-time hint card at the bottom still covers the lowest row until it is tapped away
  (that is hints.gd, unchanged).

## For the builder of ui_kit.gd
`UIKit.sheen` leaves a pale sliver in the bottom right corner of a gold button narrower than about
95 px (the band rests at 1.4 x the width, 38 px wide). I hide the band on my small Claim buttons;
the kit should park it fully outside.

## For the builder of the standard sheet (ui_kit.gd)
`quests.gd` has its own `_sheet(title) -> [layer, column]` (a copy of the Modes page's bottom sheet),
used by `_trophy_sheet` and `_entry_sheet`. When the standard sheet exists, `_sheet` is the single
place to switch over.

## Capture hooks
Root metas: `quests_tab` (0 Daily, 1 Career, 2 Trophies, 4 Collection; 3 = Career > Repeat),
`quests_sub` (0 Heroes, 1 Milestones, 2 Repeat), `book_cat` (0-4).
`CAP_CALL`: `_dbg_sub|repeat` (or a Collection category), `_dbg_done` (open the Done line),
`_dbg_trophy|n`, `_dbg_entry|n`, `_dbg_daily|n` (test saves: n daily tasks count as done),
`_dbg_claim_all`, `_dbg_claim_one`.
Note for captures: since the crash-recovery work, an empty test save is restored from the `.bak` beside
it. Delete `skybound_save*` in the test save folder before a "new player" capture.

## Taste questions for Rudy
1. Daily: tiles two across with the bonus pod as the sixth tile. Or would you rather have the pod big on
   top as a track (five steps, pod at the end)? There is only ONE daily reward milestone today (all
   five). A track with pods at 2 / 4 / 5 tasks would need new rewards: your call.
2. A daily STREAK does not exist in the rules (the 7-day gift in the Store does not reset when you miss
   a day). Do you want one (for example "3 days in a row: +10% daily coins")?
3. Trophies: a tap on a READY trophy takes it at once (no sheet). Good, or should every tap open the sheet?
4. Heroes: the gold button takes all of a hero's ready marks in one tap (same total as before, fewer taps). OK?
5. Finished milestones fold into "Done · n". Keep them reachable like this, or hide them for good?

## Pictures the artist could paint (none are needed for this to work)
All 96 x 96 px, plain black background, same style as the other `icons/` pieces:
- `icons/q_stage.png`: a stage flag or beacon, for "Clear n stages" (today: the crossed-swords trial icon).
- `icons/q_clock.png`: a small clock, for "Fight for 10 minutes" and the reset clock (today: the Daily tab icon).
- `icons/q_star.png`: one gold star, for "Earn 30 stars" (today: a star-map node).
- `icons/q_perfect.png`: a shield with a tick, for "no damage" tasks (today: the defence stat icon).
- `icons/q_xp.png`: a pilot XP mark that cannot be mistaken for a crystal (today the chip says "XP" in words).
- `icons/trophy_bronze.png`, `trophy_silver.png`, `trophy_gold.png` (192 x 192): a real medal frame per
  tier with an empty round middle (the game puts the bug / boss / gem picture in the middle). Today the
  ring is a thin line drawn in code.
