# Review of the Modes pages build ("w1_modes"), 10 Dec 2026

Second look at the builder's work on branch `worktree-wf_3d9e0535-423-2`, done on branch `review-w1_modes`
(main + the builder's branch + my fixes). Not merged, not pushed, no APK.

**Verdict: good to merge.** Every page the builder touched is clearly better than before. Nothing that pays,
costs, unlocks or decides a fight was changed. I fixed three small things (below).

Pictures: `captures_review/rv_w1_modes/` (my own, not the builder's).
`before_<page>.png` is main, `after_<page>.png` is this branch. Endings: `_w864` = phone sharpness (864 wide),
`_rm` = Reduce motion on, `_h800` = a shorter screen. Saves: early (stage 8), rich (stage 27), late (stage 46),
and "prog" (stage 46 with progress in every mode: two mission goals won on a 3-day streak, four ranks, a Boss
Rush best of 5, a Horde best of wave 23, the Event at 45 points with a prize waiting). The builder had not
captured those progress states; they are here now.
Remake them: `bash tools/dev/rv_w1_modes_shots.sh after` (add `864`, or `RM=1`, or `H=800`).

## What I checked

1. **The whole diff against main.** Nine files: mode_page.gd, modes.gd, run_map.gd, promotion.gd (one line of
   words), the banner cutter, the mission banner picture, smoke.gd, the builder's notes and picture script.
2. **Locked files.** battle.gd, hub.gd, base.gd, base_tab.gd, unlocks.gd: no change at all.
3. **No rule moved.** A small tool (`tools/dev/rv_w1_modes_rules.gd`) prints every table these pages read: the ten
   ranks and their twists, the mission's goal pay at four streak lengths, Horde and Boss Rush prizes, the Boss
   Rush line and coins, the Event's ten prizes and its points, all twelve Expedition prizes, the stage each mode
   opens at, the Element Trial ladders. Then it presses the Event's "Claim reward" on the page itself with a
   test save and prints what the save gained. Run on main's files and on the branch's: **the two outputs are the
   same, line for line** (69 lines; the claim pays one Uncommon Keycard and moves "claimed" from 1 to 2, both
   times). Outputs kept in `captures_review/rv_w1_modes/rules/`.
4. **Fast taps on every new control** (`tools/dev/rv_w1_modes_taps.gd`, real presses through a window):
   "All 10 ranks" / "Fewer" 12 times two frames apart and twice in one frame (one page, right rows); the hub's
   next-up tile 8 times (still the Modes page, one toast, nothing opens); the Expedition prize picture 3 times
   (one sheet). All fine.
5. **Quick check:** SMOKE OK (0 failures), with a new block "rv_w1_modes" at the end.
6. **Long check** (every way into a fight, alone in its own save folder): see "Long check" at the end.

## Page by page (before -> after)

| Page | Pictures | Better? |
|---|---|---|
| Today's Mission | `before_mission_early` -> `after_mission_early`, `after_mission_rich`, `after_mission_prog` | Yes, clearly. The hologram is whole and melts into the page top and bottom. One glance says where, what is different, what you get, what to do. |
| Ranks | `before_ranks_prog` -> `after_ranks_prog`, `after_ranks`, `after_ranks_all` | Yes, the biggest jump. It opened on a list of ten identical lines; it now opens on the painting, your rank, and the next rank with its twists in words. |
| Boss Rush | `before_bossrush` -> `after_bossrush`, `after_bossrush_prog` | Yes. The line of twelve bosses (beaten ones lit with a tick, the next one ringed in gold) is the page now. |
| Horde | `before_horde` -> `after_horde`, `after_horde_prog` | Yes, but the least of the six: "NO RUN YET" is gone and the start wave is explained, yet the lower half of the page is still empty. |
| Weekly Event | `before_event_prog` -> `after_event_prog`, `after_event` | Yes. Twists in words, how points are earned, a plain FIGHT. |
| Element Trials | `after_trials` | Yes (only the twists changed). |
| Modes hub | `before_modes_early` -> `after_modes_early`; `before_modes_late` -> `after_modes_late` | Yes: the lone tile has a neighbour that says what comes next. |
| Expedition picker | `before_exp_pick` -> `after_exp_pick`; `before_exp_prize` -> `after_exp_prize` | Yes: one line says what the mode is; the prize is pictures. |

Against Home and Heroes: the pages use the same glass cards, the same two fonts, one gold button each, and
Luna's paintings carry the top of every page. Nothing is cut off at 480 x 960. On a shorter screen (800 tall)
the pages scroll under the FIGHT button, as they did before.

## What I fixed

1. **Weekly Event, a prize waiting:** the line read "45 / 40 points" over a full gold bar (you have more than the
   number you are told to reach). It now counts toward the next prize you have NOT reached: "45 / 70 points",
   the bar part-filled. The waiting prize is still said by "Ready to claim" and the Claim button.
   `after_event_prog.png`.
2. **Ranks, the next rank's "Stage 60" chip** stretched into a dark bar across the row. It is a small chip now.
   `after_ranks_prog.png`.
3. **Twist rows a size larger** (name 14, line 13; they were 13 and 12): "what is different" is the point of four
   pages, and small letters are on your open list.

## Not done, and why

- **Boss busts are not cut** (builder's note stands). Boss Rush shows Luna's fight pictures; Thornwing's is a
  thin shape and reads worst. The page picks up `icons/boss_bust_<id>.png` by itself once the twelve busts in
  `art_src/bosses` are cut (256 x 256, black keyed away). No page change needed after.
- **"Abandon" in the top corner of an Expedition run:** the run view was not in this task.
- **End cards and the Campaign page:** excluded by the task (battle.gd is locked; the route is being redesigned).
- **Horde's empty lower half:** needs a picture subject, not more words. See the ask for Luna.
- **The first-visit hint box** (the commander strip) covers the prize track on Boss Rush and the Event the first
  time each page is opened. It was so before this work; it goes after "OK".
- **The builder edited mode_page.gd, which the task's file list did not name.** Nearly every finding lives
  there, so it could not be done otherwise. Whoever merges: check no other wave-1 branch touched mode_page.gd.

## Not checked

- No phone: touch, frame rate, how the banner's fade looks on a real screen.
- No fight was played by hand from these pages (the long check plays them by script).
- Only two mission scenarios were on screen (Lone Wolf, Open Sky); a three-twist day was not seen.
- A screen narrower or shorter than 480 x 800.
- Sound.

## Questions for Rudy

1. **The next-up tile on the Modes hub** (`after_modes_early.png`): keep it? You took a "Next ... after stage N"
   text line out on 7 Dec; this is a dark tile with the mode's picture and a padlock. My view: keep it, the page
   no longer looks unfinished at stages 7 to 12. One switch turns it off (modes.gd TEASER).
2. **Tile lines say only what a mode pays now.** That drops "In progress" from the Expedition tile. An Expedition
   run has a 24 hour clock, so I would bring back a small "In progress" chip there (like the NEW chip). Yes or no?
3. **Boss Rush shows bosses you have not met yet** (dimmed, with names). A fair preview, or hide them until met?
4. **Today's Mission "Lone Wolf" has a twist also called "Lone wolf"** (`after_mission_early.png`), so the name is
   read twice. Rename the twist (for example "Solo pilot")? It is only a word, but it is your call.
5. **Horde: "You start at wave 11. The waves before it are too easy for you now."** Good, or too blunt?
6. **Horde's "Next prize: wave 5" on a save that starts at wave 11** (`after_horde.png`): the page was like this
   before, and the prizes for waves 5 and 10 are paid on the way. It may still read oddly. Leave it?
7. All six banners now fade at the top, not only Today's Mission. I agree with the builder: one family.

## Asks for Luna

1. **A look at `after_mission_early.png`:** is the hologram whole enough, does the planet under it read? No
   repaint is needed as far as I can see.
2. **Horde subject** (optional, for the empty lower half): `horde_subject.png`, about 896 x 320 on plain black
   (shown at 448 x 160): the swarm's wave marker or a broken barricade, lit from the top left, same dark alloy
   as her other props.
3. **Thornwing's bust** matters most among the twelve: his fight picture is the weakest tile in the Boss Rush line.
4. Later: the ten twist icons that borrow another twist's picture (list in promotion.gd MODS, entries with "icon").

## Long check

MODES OK: 78 of 78 cases passed (tools/dev/modes_check.gd, run alone in save folder skybound_sim_rv_w1_modes, after my
fixes). Every way into a fight from these pages still starts and ends as it should.
