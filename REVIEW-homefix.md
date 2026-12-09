# REVIEW: Home refinements H1-H8 (8 Dec 2026, evening)

What Rudy approved: DESIGN-DECISIONS.md section 0.1, rows H1 to H8 ("Approve all"): ChatGPT's review of the built
Home V4, with Luna's notes. This pass builds those rows on the Home V4 that is in main, and nothing else. No number,
price, reward or rule of the game changed. The bottom bar was left alone (it is refined once for the whole game, later).
No new art: every picture is Luna's, only placed.

Built on branch `worktree-wf_6f9a18d8-a71-1` (on top of 56fc9e30), not pushed. The build number was not raised.

## What changed, in plain words

**H1. The Supply Pod card waits for your first win.** A brand-new Home (stage 1) now shows the top bar, the world, the
mission card and FIGHT: no Supply Pod card, and no empty row where it would be (the world gets that room). After the
first win the card appears in its usual place, and that visit's one "new thing" moment is its hello: "SUPPLY POD. Your
free pod is ready. Open it for gear." with Show me (opens the pods sheet) and Later.
- Nothing is lost: only the card waits. The free pod is ready from the first second, exactly as before (its timer and
  the Store's pods are untouched).
- An old save that is already past stage 1 sees no change at all: the card is there, and no hello pops up. (The save
  gets one small new mark, "unlocks_h1", so the game knows it has been checked. Old saves need nothing.)
- It follows the existing rule "one unlock moment a visit, never chained": it is simply the first entry of the same
  ladder (Supply Pod after stage 1, daily gift after 2, AUTO after 3, ...).

**H2. Threat chips: small, neutral, still, three at most; "Mini-boss" by name.** A mini-boss stage (the 5th of a
planet) now says "Mini-boss"; the planet's boss stage (the 10th) says "Boss". The game's own rule decides which
(StageData.boss_kind), and the Enemies sheet uses the same words. Up to three threat chips show ("Mini-boss",
"Armoured", "Shooters"); it was two. On a day with twists the threats stay at two, so the chips keep to one line
(with three, the coin chip dropped onto a line of its own: seen in the pictures and fixed).

**H3. FIGHT: one flat matte gold.** The small gold corner ornaments are gone and the lighter upper half is gone: the
bar is one even gold from edge to edge (the gold token), with dark text. While your finger is down the gold goes a
little deeper and the bar squashes slightly, as before. It still never moves or pulses by itself.

**H4. Recruit / Lab / Gifts without the dark plaques.** The three shortcuts keep their row and their fixed places.
The word now stands just under its round button, in white, with no box behind it. I first tried bare words on all
six planets: they were weak over the Hive planet's bright green rim and the pale Crystal planet, and the far bugs fly
behind them. So, as the row says, the words carry a soft dark text shadow (not a plaque). With it they read on all six
(picture `homefix_shortcut_words_six_planets.png`).

**H5. Enemy preview.** Nothing to build: Portraits is already the default and the Strip / Portraits switch is still in
Settings > General. A check now guards both.

**H6. The hero in the Home wallpaper is 18% bigger.** Only he grew; the enemies, the shots and the planet are the same
size. It is one number (`HERO_HOME_K` in afk_wallpaper.gd; 1.0 puts him back).

**H7. Small refinements.**
- "Strong here" in words beside the element sigil: it was already built in Home V4; verified with an advantaged hero
  (Sparks on the Scrap Belt, picture `homefix_strong_960.png`). With Rook on the same stage the words do not show.
- The Patrol card says what is happening, from Patrol's real state: "Gathering" (the drone is out, nothing to collect
  yet), "374 coins waiting", "Storage full" (the 12-hour store is full: nothing more comes until you collect). Two
  rarer cases so the line is never untrue: "Loot waiting" (parts but no coins yet) and "Resting till tomorrow" (the
  day's farming is used up). It no longer says "Stage 25".
- The whole Patrol card and the whole Supply Pod card are the button (they were already; now a check guards it:
  nothing on the card swallows a tap).
- Standard / Elite: the picked half is now selection blue (the kit's "selected" look, the same as an open tab: the
  blue-tinted fill, a thin blue edge, the bright word) instead of a white pill with dark words.
- Big wallets: coins and crystals are written in full up to 999,999; from one million they use the game's short
  number ("1.2M", "12.5M"). I measured: not only 12,500,000 but also 9,999,999 ran past the fixed slot, so the short
  form starts at one million, not ten.

**H8. No new Home paintings.** None made, none needed.

## Before / after

| | Before (main, 56fc9e30) | After |
|---|---|---|
| Fresh Home, stage 1 | Supply Pod card alone in the right half | no card, no row; the world takes that room (the card's 96 and its 12 gap at 960) |
| First win | nothing new | the card appears with its one hello moment |
| Stage 25 (mini-boss) chip | "Boss" | "Mini-boss" |
| Stage 20 (planet boss) chip | "Boss" | "Boss" |
| Threat chips | two at most | three at most (two beside the day's twists) |
| FIGHT | two-tone gold, four corner ornaments | one flat matte gold, no ornaments, a deeper gold while pressed |
| Shortcut words | on dark plaques, half over the button | no plaque, under the button, white with a soft shadow |
| Home hero | 60 units tall in the far fight | 70.8 (18% bigger) |
| Patrol card line | "Stage 25" / "374 coins so far" / "374 coins waiting" | "Gathering" / "374 coins waiting" / "Storage full" |
| Standard / Elite picked | white pill, dark word | selection-blue fill and edge, bright word |
| 12,500,000 coins | "12,500,000", 3 units past its slot, touching the crystals | "12.5M", inside the slot |

Pictures (not in git): `captures_review/homefix/`
- `homefix_f1_960 / _800`: a fresh save at stage 1. `homefix_w1m_960`: the Supply Pod hello after the first win.
  `homefix_w1_960 / _800`: Home after it.
- `homefix_s20_960`: the planet's boss (stage 20). `homefix_s25_800 / _960 / _1100`: mid game on a mini-boss stage (25).
- `homefix_s23_960`: an ordinary stage with the day's twists. `homefix_full_960 / _800`: everything open and waiting
  (Elite open, Patrol "Storage full", a free pod, beacons). `homefix_elite_960`: Elite picked.
- `homefix_strong_960`: an advantaged hero ("Strong here"). `homefix_rich12m_960`: 12.5 million coins and crystals.
- `homefix_p1_960` ... `homefix_p6_960`: the six planets; `homefix_planets_960.png`: all six side by side;
  `homefix_shortcut_words_six_planets.png`: the three shortcut words on each planet, enlarged.
- `before/`: main's Home for the same saves (stage 25, fresh, full, 12M, planets 1 and 4);
  `homefix_before_after_s25.png`, `homefix_before_after_full.png`, `homefix_before_after_fresh.png` (before | fresh |
  the hello | after the first win).
- `bash tools/dev/homefix_shots.sh` takes them all again (`OUT=... ONLY=... HS=...`); `bash tools/dev/homefix_touch.sh`
  runs the Home touch audit.

## Checks

- **SMOKE OK (0 failures).** A new block "HOMEFIX" in `tools/dev/smoke.gd` (one block, about 40 checks) builds Home in
  a 480 x 800 / 960 / 1100 screen and checks: H1 (no card and no row at stage 1; the free pod still ready; the card in
  its half after the first win; FIGHT not moved; the hello is that visit's one moment; an old save and a very old save
  are not greeted), H2 (Mini-boss on 25, Boss on 20, every stage 1-60 named by the game's own rule, three chips at
  most, two beside twists, chips still and untouchable), H3 (flat gold token, no ornaments, dark text, the pressed
  shade, not stepped at rest), H4 (no plaque on the three words, the shadow, fixed slots, clear of the mission card),
  H5 (Portraits by default, the switch still there), H6 (the hero 18% bigger, the fight's scale and shots unchanged),
  H7 (Strong here with Sparks and not with Rook; the five Patrol lines from Patrol's state; whole cards tappable; the
  selected half on the selection tokens for Standard and for Elite; wallets of 888,888 to 2,000,000,000 inside their
  slots), and again every Home button 50 x 50, on screen and above the bottom bar at the three heights.
- Checks this change made wrong, updated (4): the unlock ladder list now starts with the Supply Pod; "announced once"
  marks it too; the Home A8 check "a Supply Pod half at stage 1" (the half is there, its card after the first win);
  the Home V4 check that FIGHT wore gold corners (now: it does not).
- **Touch audit: 0 small on Home** at 480 x 800, 960 and 1100, with four saves (the rich test save, just after the
  first win, everything open, the advantaged hero).
- **Device pass:** every picture above was looked at. Found and fixed while looking: the third threat chip pushed the
  coin chip onto its own line on a twist day (now two threats beside twists); bare shortcut words were weak on two
  planets (soft shadow). Nothing overlaps, no text is cut, nothing sits under the bottom bar.
- **Long check: MODES OK, 78 of 78** (modes_check.gd, its own save folder, after the last code change).
- Motion: no new tween anywhere; FIGHT's pressed shade is drawn by the button itself. Old saves: nothing to convert.

## NOT checked / left for later

- **No real phone.** No finger has pressed FIGHT, so the pressed gold was checked by its value, not seen in a picture.
  The H6 hero size and the H4 words want Rudy's eye on the phone.
- **Nothing heard.** No sound changed.
- Luna and ChatGPT have not seen these pictures.
- The first-win hello was captured with hints off (as every capture is); the commander's line shows in the picture.
- DESIGN-DECISIONS.md still says "APPROVED" for H1-H8, not "BUILT": I left the shared docs alone so this branch merges
  cleanly beside the Heroes work. CLAUDE.md, README-RUDY.md and What's New are not touched either (no build made).
- Smoke prints "motion lint: 10 count(s) went down" (it did before this change too): the ratchet file can be lowered
  at the next merge; not touched here.

**Seen, not changed (for Rudy or the next pass):**
- **From the first win until Patrol opens (stages 2 to 6) the Supply Pod card stands alone in the right half.** H1
  cured the very first Home, not these five stages. Fixed places are the rule, so I kept it. An easy cure, if Rudy
  wants it: until Patrol opens, let the pod card stand on the left, or span the row.
- The Patrol page itself says "Store full"; Home now says "Storage full" (the approved words). One of the two should
  follow the other.
- "183 coins waiting" fits on one line of the Patrol card at 960, "1234 coins waiting" takes two (nothing is cut).
- On two planets' sample stages the day's twists have long names ("Sharpshooter", "Thick shells") and the "+20%" coin
  chip still drops to a second line, as it did before this pass.
- On a boss stage the boss hangs partly behind the Recruit shortcut (as in Home V4).
- While taking the first two crops I ran Godot once without the separate save folder. The tool involved only cuts
  pictures and writes no save; I checked the PC's real save afterwards: it is byte-for-byte unchanged (only its backup
  copy was refreshed with the same content). Every later run used the separate folder.

**Questions for Rudy:**
1. The pod card alone on the right for stages 2-6: keep the fixed place, or left / full width until Patrol opens?
2. Shortcut words: white with a soft shadow. Clear enough on the phone, or do you miss the plaques?
3. The hero 18% bigger: keep, go to 15 or 20, or back?
4. Wallets: full numbers up to 999,999 and "1.2M" after. Fine, or would you rather see "1,234k"?

## Review (full review)

A second, independent pass (8 Dec, night) on branch `review-homefix-a`: the builder's branch merged on top of main
(base 56fc9e30 confirmed), every H row read in the code AND run, my own pictures taken and looked at one by one
(`captures_review/rv_homefixa/`, 31 pictures, not in git).

**Verdict: the eight rows are built as approved. Two real things found and fixed, nothing else changed.**

| Row | Checked how | Result |
|---|---|---|
| H1 | fresh stage 1 at 800 / 960; the hello; Home after the first win; three old save shapes | holds; one fix (below) |
| H2 | stages 20, 23, 25, 26, 45 and all six planets; every stage 1-60 by script | holds on stages 5 and 10 of a planet; one fix (below) |
| H3 | picture at rest and a picture WITH A FINGER DOWN (the builder had none) | flat gold, no ornaments, dark text; pressed = a slightly deeper gold, seen; never moves by itself |
| H4 | all six planets at 960, plus the Lab's running time ("2h 06m", cyan) over the pale Crystal planet | the three words read everywhere with the soft shadow; no plaque needed |
| H5 | code + the builder's check | Portraits by default, the Settings switch is there |
| H6 | pictures before / after; the constant | only the hero grew; `HERO_HOME_K` 1.0 puts him back |
| H7 | Sparks on stage 15 ("Strong here" shows), Rook there (does not); also Rook on the Sentinel World (shows: true); Patrol's five lines; Standard and Elite picked; 12.5M | holds |
| H8 | the diff: no picture added or changed | holds |

**Fixed in this review**

1. **"Boss" beside "Mini-boss" for the same creature.** From the third planet on, the planet's mini-boss also flies on
   its stages 2, 4, 6 and 8 (the Smelter of stage 25 is on 22, 24, 26 and 28; 16 such stages in all). Those stages
   still said "Boss", so stage 25 said "Mini-boss" and stage 26 said "Boss" for the very same Smelter. Now "Boss" is
   said only where a planet's boss stands; a sky whose only big one is a mini-boss says "Mini-boss" (the game's own
   list of mini-bosses and bosses decides, StageData.FAMILY_BOSS). Stages 5 and 10 of every planet are unchanged.
   Side effect, seen: "Mini-boss" is a longer word, so on those stages, on a day with twists, the "+20%" coin chip
   drops to a second line more often (nothing is cut; the builder already listed this wrap for long twist names).
2. **The hello said "Your free pod is ready" even when it was not.** The Store's pods are open from the first minute,
   so a player can open the free pod in the Store before his first win (and a dev481 save still at stage 1 may have
   opened it on Home already). The hello after the first win now says "Pods hold gear. A free one comes every day."
   in that case, and "Your free pod is ready. Open it for gear." only when one really waits (picture `rv_w1taken_960`).

**Checked and fine (no change)**
- Old saves, in the real Home, not only by rule: a dev481 save at stage 26 and one at stage 2 (the card was there
  before) keep the card and get NO hello; a very old save with no unlock list is not greeted; a dev481 save still at
  stage 1 loses the card until its first win (as approved) and its free pod is still there afterwards.
- Every Home entry is still a live button on a full save: profile, Fuel, coins, crystals, menu, Recruit, Lab, Gifts,
  Map, the two arrows, Enemies, the goal line, Patrol, Supply Pod, Standard / Elite, FIGHT.
- One gold action: FIGHT is the only gold-filled button on Home (the hello's own SHOW ME is gold while Home is dimmed
  behind it, which is the moment's rule).
- FIGHT held down: pressed, stays in its place (its small squash only), and stops being stepped after 0.3 s.
- The Patrol card's longest lines at 480 x 800 ("Resting till tomorrow", "125.4k coins waiting"): two lines at most,
  inside the card, nothing cut.
- Touch audit: 0 small on Home at 800 / 960 / 1100 with four saves. Nothing under the bottom bar, no overlap, no cut
  text in any of the 31 pictures.
- No new tween or timer (menu motion still only through Motion); no new colour (only UIKit.T_* tokens); Luna's
  pictures only placed.

**Checks:** a new block HOMEFIX-RVA in `tools/dev/smoke.gd` (13 checks: the two fixes, the old-save shapes in the real
Home, FIGHT under a finger, every entry live, one gold, the Patrol lines at 800). SMOKE OK (0 failures).
Long check after the last code change, in its own save folder: MODES OK: 78 of 78 cases passed.

**NOT checked in this review either:** a real phone (the pressed gold was seen in a PC picture, not under a thumb; the
18% hero and the shadowed words still want Rudy's eye); sound; Luna and ChatGPT have not seen the pictures. The pressed
picture was made with a mouse press held by a small throw-away script, not with a finger.

**Still open, as the builder listed (agreed, not changed):** the pod card alone on the right for stages 2-6 (question
1); "Storage full" on Home against "Store full" on the Patrol page; DESIGN-DECISIONS.md rows H1-H8 still read
APPROVED, not BUILT; CLAUDE.md, README-RUDY.md, What's New and the build number untouched; the motion-lint ratchet not
lowered (smoke still prints "10 count(s) went down", as before this work). One more for the list: the three helper
scripts `tools/dev/homefix_*.sh` use the save folder `skybound_sim_homefix` (safe, separate from the real save).
