# REVIEW fmb: every new player ends up with a first building

10 Dec 2026. DESIGN-DECISIONS.md row 10.l ("Yes, always build"). Built on `m487b` (the reviewed first-minutes build:
REVIEW-fm.md, REVIEW-rv_fm1.md, REVIEW-rv_fm2.md). Branch `worktree-wf_b336d9b2-3a3-1`. Not merged, not pushed, no APK.
**Nothing here was played by hand or seen on a phone.** Every run below was a real game window on the PC, pressed by a
tool where a finger would press; the pictures are in `captures_review/fmb/` (on this PC, not in git).

## What changed for a new player

**1. He cannot start his second fight without a first building.**
- The walk is as it was. **SKIP** still ends the words, the hand and the dim for good, at any step.
- But the choice of three is no longer skipped with them. From then on, anything that would start a fight takes him to
  the Base page instead, with the three cards already up and the one line "Choose your first building". No dim of the
  walk, no hand. Nothing is charged (no Fuel is taken, nothing is written) before he is taken there.
- On that path a tap outside the cards does nothing. The phone's Back closes them and puts him on Home, where FIGHT
  leads there again. The bottom bar stays free: he can go to Store, Heroes or Quests whenever he likes.
- He picks one, presses BUILD: it is free, it flies to its pad, the base wakes, as before. After that nothing of this
  ever shows again and FIGHT is a fight.
- "Anything that would start a fight" = Home's FIGHT, the Campaign map's PLAY (and a Bounty), Today's Mission, Horde,
  Boss Rush, the Weekly Event, Ranks, Element Trials, an Expedition (START, and a fight stop of one under way), a
  quest's "Go", "Next stage" and "Play again" on a fight's end card, and CONTINUE on the "Continue your fight?"
  question. They all go through one door in the code, so a way in added later is covered without thinking of it.
- **A save already in the bad state** (new-style save, stage 1 or more won, no building, walk skipped under the old
  rule) is led the same way on its next FIGHT tap. Checked on a made-up save at stage 2, 3 and 27.
- If he SKIPs while the three cards are already up (he tapped the pad himself), they stay up and can still be closed
  there with a tap outside, as before: he is not trapped on a page he walked to himself. The forced version only comes
  from a tap that wanted a fight.

**2. Home is dark from its first frame on the visit the walk is due.** The walk used to start 0.6 s after Home
arrived, and FIGHT could be tapped in that gap. Now the dim is there on the very first frame (with SKIP), the page is
asleep to the finger, and after the same 0.6 s the hand and the ring come up as before. A visit where no walk is due
gets no dim at all, not for one frame (there is nothing added to the page).
With the crash question ("Continue your fight?") on that same visit: Home is dark at once, the question comes up
clear over it, and the walk points once the question is answered.

**3. The cards stand Shield Generator, Armory, Repair Bay.** Only where they stand. The rule under them is untouched:

| First choice (free) | Opens after stage 5 for 800 | Opens after stage 8 for 1,500 | Small print once it is picked |
|---|---|---|---|
| Shield Generator | Repair Bay | Armory | "Repair Bay after stage 5, Armory after stage 8." |
| Armory | Shield Generator | Repair Bay | "Shield Generator after stage 5, Repair Bay after stage 8." |
| Repair Bay | Shield Generator | Armory | "Shield Generator after stage 5, Armory after stage 8." |

The small line is true for every choice (an automatic check reads the line off the screen and compares it with the
rule that opens the buildings).

## What did NOT change

- An older save (the mark "fm" = 0): nothing. No walk, no dim, no forced choice, even if it owns no building at all.
- Dev mode: nothing.
- No enemy, price, reward or damage number. No new text in a fight. Luna's art is untouched.
- Every fix of the two reviews is kept: the half second in which the cards take no tap, the Reduce motion path, the
  walk picking up where the game was closed, the choice standing under the base on a tall screen.
- Stage 1 itself, the win card with its one BUILD button, the stage 2 lesson.

## How it is built (for whoever works here next)

- **The walk engine has a reusable "must" step** (guide_walk.gd). A step marked `"must": true` is never skipped: SKIP
  ends the pointing, and the save remembers the step is still owed (`GuideWalk.owed`). The engine never traps the
  player on a page; the page that owns the walk decides the kindest moment to ask, and calls `GuideWalk.settle` when
  the thing is done. For "base1" the must step is the choice of three, and the moment is "the next tap that wants a
  fight". A later walk gets the same by writing one word in its table.
- **The walk can start on a page's first frame** (`GuideWalk.begin(host, id, lead)`): the page is dark and asleep for
  `lead` seconds, then the first step points. No lead when the step picked up does not dim anyway.
- **One door for every fight**: `FM.gate(page)` in first_minutes.gd, asked by `Energy.try_play` (every fight that
  costs Fuel passes it, including the free ones), by the crash question's CONTINUE and by an Expedition stop.
  `FM.must_build(save)` is the rule itself: new save, stage 1 won, no building, not dev mode.
- base_tab.gd: `first_build(forced, on_back)`; hub.gd: the first-frame start, `_fm_force_tick` (opens the choice once
  the Base page stands); run_map.gd and energy.gd: one line each.
- Files of the other build were not touched (chips, gear, hero_chips, motion, modes, store, quests, rewards, ui_kit,
  tab_kit, nav_dock).

## What I ran (real presses, pictures in captures_review/fmb/)

`bash tools/dev/fmb_all.sh` runs them all again. The name in front is the pictures' prefix.

| Run | What was tried | Result |
|---|---|---|
| `a1` | New save back from stage 1. FIGHT tapped in Home's first frames. Then SKIP on Home, FIGHT | The early tap does nothing (Home is already dark). After SKIP, FIGHT opens the Base page with the three cards up. Armory, BUILD: free. FIGHT is then stage 2 |
| `e` | Three quick taps on FIGHT and one on Store in Home's first six frames | Nothing happens; the walk then points as usual |
| `b` | SKIP on the Base page (pad lit), Home, FIGHT, two taps outside the cards, Back, FIGHT | Taps outside do nothing. Back is Home. FIGHT leads there again |
| `c` | SKIP with the three cards up | They stay; closed there with a tap outside (allowed). Home, FIGHT: the forced cards. Shield Generator built |
| `d` | SKIP after the building (the "Back to Home" step) | The walk is simply over. FIGHT is a fight |
| `walk` | The whole walk without SKIP | As before, ends in stage 2 |
| `b2` | Game closed in the forced state, opened again | Home (the Supply Pod hello comes, as on any visit after a SKIP). FIGHT: the three cards. Repair Bay built |
| `r1` | Bad-state save, stage 27: Campaign map, stage 27, PLAY | Base page, three cards |
| `r2` | Same save: Today's Mission, FIGHT | Base page, three cards |
| `r3` | Same save: Horde, START | Base page, three cards |
| `r4` | Same save: Expedition, START | Base page, three cards; no attempt started, no Fuel taken |
| `r5` | Bad-state save in a fight of stage 2 (as if started before this build): won, "Next stage" | Base page, three cards |
| `r7` | Same stage 27 save: Quests, "Go" on "Fight 10 minutes" | Base page, three cards |
| `r6` | Bad-state save with a fight to continue: CONTINUE | Base page, three cards; Back is Home |
| `res1` | New save, walk due, and a fight to continue | Home dark at once, the question clear over it. CONTINUE: three cards. Back: Home, the walk points at Heroes again |
| `res2` | Same, "No, leave it" | The walk points |
| `rm` | Reduce motion: SKIP, FIGHT, tap outside, Back, FIGHT, Armory, BUILD | The same, without the movement |
| `h854` | 480 x 854: first frame, walk, SKIP, FIGHT, Back | The same; the cards stand in the middle of the screen as they always did at this height |
| `old` | An older save (stage 27): Home's first frames, FIGHT | No dim on any frame, FIGHT is a fight |
| `new` | A brand-new save from nothing: stage 1, BUILD, Home (FIGHT tapped twice at once), SKIP, FIGHT, Shield Generator, stage 2 | All as meant; stage 2 starts with the Shield Generator on its pad and the lesson comes |

All at 480 x 960 unless named.

## Checks run

- Quick check: **SMOKE OK, 0 failures**, with a new block `fmb:` at the end of tools/dev/smoke.gd (about 40 checks:
  the engine's must step, who must build and who never, the card order, the lock-back table, the small print for
  each choice read off the page, Home dark on the frame it is added, SKIP then FIGHT then Back then FIGHT then BUILD,
  an older save and a built save with no dim and no gate, and that every way into a fight in the code passes the door).
- One check of review 1 read the code for the old 1.4 s timer after the crash question; it now reads for the new
  first-frame start. Its meaning is the same.
- Long check, alone, save folder `skybound_sim_fmb`: **MODES OK, 78 of 78** (run on the final code).
- override.cfg deleted before the commit.

## What was NOT checked

- A phone, a finger, a first-time player. The tool knows where to press.
- Sound.
- An Expedition already under way on a bad-state save (its next fight stop). The gate is one line there and an
  automatic check reads that it stands before the fight starts, but I did not drive it: such a save can only come from
  a test build.
- Boss Rush, the Weekly Event, Ranks, Element Trials, a Bounty and "Play again" were not each pressed. They pay their
  Fuel through the same one door as the ones I did press (the automatic check reads every fight start in the code for
  it), so I expect the same; not seen.
- Battery saver (it shares Reduce motion's path; only Reduce motion was run).
- Screens other than 480 x 960 and 480 x 854.
- The crash question on a bad-state save, after he has built: the note is kept, so the question comes again the next
  time Home is opened from scratch. If he taps FIGHT first, a new fight starts and the note is replaced, as it always
  was. Read in the code, not driven to the end.

## Things I noticed, not changed

1. **Behind the title "Choose your first building" a faint second "Your first building" can be read** (the page's own
   card under the dark, about 5% bright; `a1_4_forced_choice.png`). It was there before this build (review 2's layout).
   Small; one line to hide the page's card while the choice is up, if you mind it.
2. After a forced BUILD he stands on the Base page with his building and no pointer back to Home (he pressed SKIP, so
   the walk is gone). The Home button is one tap away. Say if you want the "Back to Home" hand to come back for this
   one case.
3. On a bad-state save far in (stage 27), the small print still says "The other two come back after stage 5 and after
   stage 8". True, but for him they are open at once. Only a test save can be there.

## Open questions for Rudy

1. **Back from the forced cards goes Home.** As you asked. The other honest choice was "Back does nothing"; Home felt
   kinder.
2. **After SKIP, Home looks normal** (the Supply Pod card and its hello come on the next visit, as before 10.l). Only
   FIGHT leads to the cards. Home's goal line still says "Choose your first building". Fine, or should FIGHT wear a
   small mark until he has built?
3. Noticed items 1 and 2 above.

## Files

- Rules and engine: guide_walk.gd (must step, owed / settle, the lead), first_minutes.gd (SHOW, must_build, gate, lead).
- Pages: hub.gd (first-frame start, the forced way, the crash question), base_tab.gd (forced choice, card order,
  settle on BUILD), energy.gd and run_map.gd (the door).
- Tools: tools/dev/fmb_run.sh, tools/dev/fmb_all.sh (every run above). Checks: tools/dev/smoke.gd, block `fmb:`.
