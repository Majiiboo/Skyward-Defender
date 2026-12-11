# REVIEW of fmb: "every new player ends up with a first building" (decision 10.l)

10 Dec 2026. An independent second look at the build described in REVIEW-fmb.md, with the aim of breaking it.
Branch `review-fmb` = `m487b` + the builder's branch + the fixes below. Not merged into main, not pushed, no APK.
**Nothing here was played by hand or seen on a phone.** Every run was the real game in a window on the PC, pressed by a
tool where a finger would press. Pictures: `captures_review/rv_fmb/` (on this PC, not in git).

## Verdict: good to merge

The three parts of the decision do what Rudy approved, and I could not get a new player into a fight without a
building, nor get him stuck, by any route I tried. I found no blocker. I fixed four small things (below).

## What I tried, and what happened

A "new save" below = a save that has just won stage 1 and owns no building. "The cards" = the choice of three.

**Every way into a fight with no building**

| Tried | Result |
|---|---|
| Home, SKIP, FIGHT | Base page, the cards up. No fight, no Fuel taken |
| Five fast taps on FIGHT | One set of cards, not two; no fight |
| Home's small "Choose your first building" line (tapped after SKIP) | Base page with its CHOOSE button (a way forward that is not forced) |
| Modes, Campaign, stage 2, PLAY (new save) | The cards |
| Campaign, stage 1 played again, PLAY (new save) | The cards |
| Quests, "Go" on "Clear 5 stages" (new save) | The cards |
| The crash question's CONTINUE, walk still due | The cards; SKIP pressed there keeps them; Back = Home; FIGHT = the cards again |
| ... same save closed and opened after building | The question comes back, CONTINUE is the fight, the building standing |
| A lost fight's "Retry" (save put inside a stage 2 fight with no building) | The cards |
| That loss card's "Build on the base" | The Base page |
| Element Trials, Ranks (CHALLENGE), the Weekly Event (made-up save at stage 27 with no building) | The cards, each |
| (The builder pressed: Campaign map at stage 27, Today's Mission, Horde, Expedition START, win card "Next stage") | The cards, each |

On a real new save the Modes page shows only Campaign, so the mode tiles can only matter for a made-up save.
AUTO: it lives inside the fight and opens at stage 3, so it is never reached without a building.

**Trying to slip past or get stuck**

| Tried | Result |
|---|---|
| Taps on FIGHT, Store, Map, Modes, the goal line and the top corner from Home's very first frame to well into the walk | Nothing answers; the walk stays where it was |
| Taps outside the forced cards | Nothing |
| Taps on a card and on BUILD in the cards' first half second | Nothing picked |
| A card tapped twice, BUILD tapped twice | One building, free |
| Store, Heroes, Home on the bar while the cards are up | All open; the cards go with the page; FIGHT brings them back |
| Back, twice fast | Home, nothing else closes |
| Game closed with the forced cards up, opened again | Home, clear from its first frame (no walk is due any more); FIGHT = the cards |
| Game closed while the building is still flying to its pad | Opened: the building stands, FIGHT is a fight |
| Game closed in the walk at the pad step, opened | Home dark from its first frame, the way to the base lit |
| SKIP pressed in the blink after BUILD | The walk is over, nothing owed (see fix 2) |

There is always a way forward: FIGHT leads to the cards, Back or the bar leads away from them, and Home's own line
and the pad lead to them too. I found no state with a dead screen.

**Settings and sizes:** Reduce motion, Battery saver, 480 x 854 (short), 864 x 960 (wide): the whole path each
(first-frame dim, SKIP, FIGHT, cards, Back or build; with the two settings also on into stage 2). All as meant. The
small print under the cards was read off the pictures, one choice a size, and is true: Armory (480 x 854): "Shield
Generator after stage 5, Repair Bay after stage 8"; Repair Bay (864 x 960): "Shield Generator after stage 5, Armory
after stage 8"; Shield Generator (480 x 960): "Repair Bay after stage 5, Armory after stage 8". The automatic check
reads all three off the page against the rule that opens the buildings.

**The first-frame dim:** filmed frame by frame. On the visit the walk is due, Home is dark on the first frame that
shows it (after the stage 1 win card, and on a reopened game). On visits with no walk due (after SKIP, with a
building, an older save) there is no dark frame at all.

**Older saves are untouched**
- An older save at stage 27: no dim on any frame, FIGHT is a fight.
- A save of an OLD BUILD (it has no first-minutes mark at all), stage 1 won, no building: marked "older" the moment it
  meets this build, no walk, no dim, FIGHT is a fight.
- The same seeded fight on stages 3 and 12 gives letter-for-letter the same trace with this build and with `m487b`
  (tools/dev/rv_fight_trace.gd). No fight code was touched.

## What I fixed

1. **A ghost title behind the cards.** On a tall screen the page's own "Your first building" showed faintly right
   behind "Choose your first building" (the builder noted it; it was there before his build). To a first-time player
   it reads as a glitch on the very screen we send him to. The dark under the base is now solid; nothing reads
   through. (base_tab.gd, one number.)
2. **SKIP pressed right after BUILD left a wrong note in the save.** The save said "first building still owed" for a
   player whose building stood. Nothing went wrong on screen today (the rule looks at the building, not at the note),
   but the note is the reusable part of the engine, and a later walk would trust it. Fixed in the engine (a step done
   a blink ago is not written down as owed) and on Home (it settles the note at once when the building stands).
3. **The forced way could give up while the Heroes page was still loading.** It waits at most 8 seconds for the Base
   page. Those 8 seconds also ran while the page was being read from disk (a tap in Home's first seconds on a slow
   phone) or while the bar tap waited behind a pod opening. Past them he would have arrived on the Base page with no
   cards up. Not a trap (the pad and FIGHT still lead to the cards), but not what was meant. The 8 seconds now count
   only while nothing is happening.
4. The run tool can now take keys out of a save (to make "a save of an old build").

## Left as it is, for Rudy (the builder's questions stand; my view on each)

1. **Back from the forced cards goes Home.** Good as built: it is the kind version, and FIGHT leads back.
2. **After a forced BUILD he stands on the Base page with no pointer to Home.** I would leave it: he pressed SKIP, so
   he said he does not want pointers, and the bar is right there.
3. **After SKIP the next Home visits greet him with the Supply Pod hello** while Home's line still says "Choose your
   first building". Not wrong, two things asking at once. Could wait until he has built; say if you want it.
4. **SKIP while the cards are already up from his own tap on the pad:** they can still be closed with a tap outside.
   Fine: the strict version comes the moment he taps FIGHT.
5. The engine's "must" step is built as "SKIP ends the pointing, the step stays owed, the page that owns the walk
   picks the moment to ask". That is the reusable property asked for. The walk does not itself drag the player to
   the step; for this walk the door in front of every fight does that.

## Checks run

- Quick check: **SMOKE OK, 0 failures**, with a new block `rv_fmb:` at the end of tools/dev/smoke.gd (called last):
  the must step with SKIP before, at and after it; an old build's save; the forced way waiting for the page; three
  fight requests at once giving one set of cards; BUILD twice giving one free building; Back after BUILD; the solid
  dark under the base.
- Long check (tools/dev/modes_check.gd), run alone on the final code, save folder `skybound_sim_rvfmb`:
  **MODES OK, 78 of 78**.
- Seeded fight traces, stages 3 and 12, against `m487b`: the same.
- `bash tools/dev/rv_fmb_all.sh [group]` runs every driven case of this review again (tools/dev/rv_fmb_run.sh is one
  run, tools/dev/rv_fmb_sheet.sh cuts a filmed run into a contact sheet). override.cfg deleted before the commit.

## What was NOT checked

- A phone, a finger, a real first-time player. Sound.
- How long the Heroes page really takes to load on a slow phone after a tap in Home's first seconds (fix 3 is by
  reading the code and an automatic check, not by a slow phone).
- An Expedition already under way on a save with no building (its next fight stop). One line of the same door, read
  in the code; only a test save can be there.
- Boss Rush and a Bounty were not pressed (they pay through the same door; the automatic check reads every fight
  start in the code for it). "Play again" as such does not exist on the cards I saw: the loss card says "Retry"
  (pressed), the win card "Next stage" (the builder pressed it).
- Screen sizes other than 480 x 960, 480 x 854 and 864 x 960.
- The Try window on the Heroes page (a small demo fight, not a real one) was not looked at on a save with no building.

## Files

- Fixes: base_tab.gd (the dark under the base), guide_walk.gd (SKIP at a step done a blink ago), hub.gd (the 8
  seconds; Home settles the note).
- Checks and tools: tools/dev/smoke.gd (block `rv_fmb:`), tools/dev/rv_fmb_run.sh, tools/dev/rv_fmb_all.sh,
  tools/dev/rv_fmb_sheet.sh, tools/dev/rv_fm_drive.gd (RW_DROP).
- None of the files held by the other build were edited. No enemy, price, reward or damage number changed; no
  fight-screen text; Luna's art untouched. CLAUDE.md, README-RUDY.md, What's New and the build number untouched.
