# Review 1 of "the first minutes" (flow, saves, trying to break it)

10 Dec 2026. Branch `review-fm1` = main + the builder's branch `worktree-wf_98ebe87d-104-1` + this review's fixes.
The builder's own write-up is REVIEW-fm.md; this file is the second look. Spec: DESIGN-DECISIONS.md rows 10.a, 10.b,
10.c, 10.f; SETTLED-2026-12-10.md; play notes 9, 10, 23, 26.

**Verdict: good to merge.** I read the whole change, then drove the game like a finger (real presses on the window,
no shortcuts through the code) through every way I could think of to break it. Four small things were wrong; all
four are fixed here and have an automatic check. Nothing changes for an existing save. Nobody has played it by hand
or seen it on a phone yet: that is still the real test.

## What a new player now sees, minute by minute

1. **Stage 1 (about a minute).** Only the hero. The base is there but asleep: dark, no light, no shield arc, bare pads.
   No base button, no base lesson. The base can still be hit and lost as before.
2. **The win card.** "Your base awaits" and ONE gold button, BUILD. It goes Home.
3. **Home, quiet.** The page dims, a hand points at the Heroes button: "Your base awaits". SKIP is top right. No
   Supply Pod card, no gift or Patrol box, no unlock pop-up on this visit (they come on the next one; I saw the Supply
   Pod hello arrive on the visit after).
4. **The Base page.** The empty pad wears a soft breathing ring: "Tap the empty pad".
5. **The choice.** Three cards rise out of the pad, same size, none picked: Shield Generator / Repair Bay / Armory,
   one line each, and small print saying the other two come back after stage 5 and after stage 8. Pick one, the gold
   BUILD lights. It is free.
6. **The base wakes.** The building flies onto the pad, the other two fold away, a ring of light runs across the deck
   and the page gets brighter. Then "Back to Home".
7. **Home again.** FIGHT is lit: "Your base fights with you". (New in this review: that pointer goes away by itself
   after 8 seconds.)
8. **Stage 2.** The base stands, its building lit, but the core is still dark. Once, the world slows and a hand
   points at the core. He taps: his move fires, the base's wall goes up, the core lights up and stays lit for good.

## What I tried, and what happened

Every row was a real run in a game window with pictures taken (folder `captures_review/rv_fm1/`, the name in
brackets is the picture prefix). "Driven like a finger" = tools/dev/rv_fm_drive.gd presses the window where the lit
control, a card or a button stands.

| Tried | Result |
|---|---|
| Brand-new save: Home, stage 1, win, BUILD, the walk, **each of the three choices**, stage 2 lesson (`a_`, `b_`, `skip1_`, `skip2_`, `rm_`, `bs_`) | Works for all three. One building, coins untouched. |
| **SKIP** at every step: on Home, on the Base page, with the choice open, after building (`skip1_` to `skip4_`) | The walk ends for good each time. The pad keeps its ring, the card under it shows a gold CHOOSE, the first building is still free. Reopened: no walk. |
| **Closing the game** at every step and reopening (`close1_` to `close3_`, `fix1_`) | It picks up where it was. **Found:** reopened on the pad step, Home pointed at the Heroes button but said "Tap the empty pad". **Fixed:** it says "Your base awaits" there. |
| **Losing stage 1**, then winning it (`lose1_`) | Loss card: Retry / Home, as before. The next win shows the BUILD card. |
| **Losing stage 2** before the lesson is taken (`lose2_`) | The core stays dark; the lesson comes again in the next fight and works. |
| **Winning stage 2 without taking the lesson** (it came, nobody tapped, the bugs died) (`far2_`) | Not marked as taught. It came again on stage 3 and was taken. |
| Winning stage 2 with no bug ever near the base (a good player) | The lesson still comes, on the last wave (the builder's extra rule, see questions). |
| **Old save far in** (stage 27, `old1_`) | No walk, core lit, its buildings kept. |
| **Old-build save with only stage 1 won** (`old3_`) | Marked "older" for good: Shield Generator kept, no walk, core lit, Base page still after stage 5. |
| **Reduce motion** (`rm_`, `fix2_`) | Cards simply stand, the building is simply on its pad, the lesson's light comes at once. **Found:** right after BUILD the whole page went dark for a blink. **Fixed.** |
| **Battery saver** (`bs_`) | Same as Reduce motion; works. |
| **480 and 864 wide** (`w864_`, `w864a_`) | Works at both. On 864 the three cards are wider and still equal. (The fight itself sits in the left half of a wide window; that is how every fight is today, not from this change.) |
| **Fast double taps** on a card, on BUILD, card + BUILD + other card (`taps1_`, `taps2_`) | One building, the one picked, free. |
| **A quick double tap on the pad** (`taps4_`, `fix3_`) | **Found:** the second tap landed on the card rising under the finger and picked the Shield Generator for him (the spec says none pre-selected), or could close the choice. **Fixed:** the choice ignores taps for its first half second. |
| **Back button**: on Home, on the Base page, with the choice open, after building (`back1_`) | Home: the walk stays as it is (Back on Home keeps its usual rule: a second press leaves). Base page: back to Home, the walk points at Heroes again. Choice: it closes, the pad asks again. Twice within two seconds on Home: the game closes as always; reopened, the walk is there. |
| **A tab tapped during the walk** (`tabs1_`) | While the page is dimmed, other tabs do not answer. With the choice open the bar is free: tapping Store closes the choice and the walk points back at Heroes. |
| **AUTO in the lesson fight** (a save that built late, `auto1_`) | The lesson fires by itself after about a second; the core lights. |
| **The crash question** ("Continue your fight?") while the walk is due (`res1_`, `fix4_`) | The question comes first. **Found:** after "No, leave it" that visit had no walk at all. **Fixed:** the walk starts once the question is gone. |
| FIGHT tapped in the first half second on Home, before the walk dims the page (`early_`) | He gets stage 2 with a sleeping base and no building. Nothing breaks; the walk comes the next time he is Home. See questions. |

## What this review changed (all small)

1. The choice of three takes no tap for its first half second (double tap on the pad).
2. A walk picked up on Home at the pad step says "Your base awaits", not "Tap the empty pad".
3. After BUILD the walk no longer falls back to "tap the pad" for a blink (it dimmed the page over the base waking).
4. After "No, leave it" on the crash question the walk starts on that same visit.
5. The last pointer ("Your base fights with you" on FIGHT) steps away after 8 seconds. It stood over Home's stage
   card, hiding its Enemies row, for as long as he stayed on Home.

New automatic checks: 14, at the end of tools/dev/smoke.gd (prefix `rv_fm1:`). One of the builder's checks waited
0.4 s before tapping a card; it now waits 0.75 s because of change 1.

## The lock-back rule, checked

For each of the three choices, by the rules and on the Base page:

| First choice (free) | Opens after stage 5 for 800 | Opens after stage 8 for 1,500 |
|---|---|---|
| Shield Generator | Repair Bay | Armory |
| Repair Bay | Shield Generator | Armory |
| Armory | Shield Generator | Repair Bay |

- Med Bay (stage 10, 2,000) and everything after it: unchanged. The second pad still opens after stage 5.
- The whole base costs what it did (0 + 800 + 1,500).
- "Next" lines are true: before the choice none of the three is listed as "to come"; after it the Base page names
  the first one back "after stage 5", then the other "after stage 8".
- No unlock told twice: a new save never gets the old "The Base" pop-up (the walk is its moment); after stage 5 it
  gets "Second base pad" once. An older save gets "The Base" after stage 5 as before and never "Second base pad".
- A new player who skips and only builds at stage 12: the first is still free; the other two are then open at once
  for 800 and 1,500.

Nothing else in the economy or the unlock list changed: I read the full difference of base.gd and unlocks.gd;
progress.gd and stage_data.gd are not touched at all.

One small side effect, not a rule change: stage 1 pays a new player about 18 less pilot XP (130, was 148), because
the old lesson's extra rush of 9 Scouts is gone.

## Existing fights are unchanged (proof)

The same fight with the same dice, stepped frame by frame, on main and on this branch, with an older save
(tools/dev/rv_fight_trace.gd, 3,000 frames, seed 7): **the printed traces are identical, letter for letter**, on
stage 3 (twice: as the tool makes it, and with AUTO open so the hero really fights), stage 12 and stage 30.

## Numbers measured

I ran the builder's measures again (tools/balance_sim.gd through tools/dev/rv_fm_measure.sh; 30 fights a row on
stage 1, 12 a row on stages 2 to 5; the tool's test player and the game's own autopilot). **They agree with the
builder's numbers.** "Shield low" = the lowest the base's shield got; the hull was never touched in a won fight.

| Stage 1 | Test player | Autopilot |
|---|---|---|
| Before (Shield Generator by default, the old lesson) | 30 of 30, 60 s, shield never under 100% | 29 of 30, 65 s |
| After (no building, base asleep) | 30 of 30, 57 s, shield never under 100% | 29 of 30, 62 s |

(The one autopilot loss in each row is the tool's known dud first fight: the autopilot never fires. It is there
before and after alike. AUTO is not in the game before stage 3 anyway.)

| Test player, 12 fights each | Before (default Shield Generator) | Only Shield Generator | Only Repair Bay | Only Armory |
|---|---|---|---|---|
| Stage 2 | 12/12, 45 s, shield 100% | 12/12, 45 s, 100% | 12/12, 44 s, 100% | 12/12, 46 s, 100% |
| Stage 3 | 12/12, 46 s, worst 96% | 12/12, 47 s, worst 96% | 12/12, 47 s, worst 95% | 12/12, 46 s, worst 95% |
| Stage 4 | 12/12, 80 s, worst 91% | 12/12, 79 s, worst 91% | 12/12, 81 s, worst 95% | 12/12, 79 s, worst 95% |
| Stage 5 (Thornwing) | 12/12, 121 s, worst 91%; hero's health low 90% on average (worst 61%) | 12/12, 121 s, worst 96%; hero 97% (worst 81%) | 12/12, 118 s, worst 92%; hero 94% (worst 61%) | 12/12, 125 s, worst 90%; hero 97% (worst 81%) |

Autopilot, stages 2 to 4, each building alone: every fight won except the dud first one (11 of 12 on stage 2, 12 of
12 on stages 3 and 4), shield never under 96%. (Two rows are missing from my print-out, cut by my own filter: the
autopilot on stage 4 with the Shield Generator alone, and the autopilot on stage 5. The builder's numbers for those
stand unchecked by me.)

**Each of the three holds on its own.** The differences are inside the noise. Nothing was retuned, no enemy number
was changed.

**The lesson on stage 2** (test player, 30 fights for each building): it came in every fight, between second 33 and
40 of a 45-second fight, so on the last wave. With nobody steering it comes at second 8 (10 of 10).

**A weak player on stage 1 (new in this review).** The tool's test player never lets a bug reach the base on stage
1, so its numbers cannot show what the missing Shield Generator costs a first-timer. I flew stage 1 with a very slow
thumb (he trails the lowest bug and arrives late; tools/dev/rv_fm_weak.sh), six fights before and six after:

| Slow thumb, stage 1 | Won | Lowest shield in each fight | Hull |
|---|---|---|---|
| Before (Shield Generator, old lesson with its rush of 9 Scouts) | 6 of 6 | 60%, 60%, 80%, 47%, 74%, 27% | never touched |
| After (no building, base asleep) | 6 of 6 | 71%, 93%, 29%, 29%, 50%, 71% | never touched |

Read: even a clumsy player wins stage 1 both ways with the hull untouched; the shield dips overlap (six fights is
few, and these runs depend on the PC's speed, so take it as "no visible difference", not a measurement). I see no
reason to give the sleeping base anything back.

## Checks run

- Quick check: SMOKE OK, 0 failures, with the builder's `fm:` block and this review's `rv_fm1:` block.
- Long check, alone in its own save folder (rv_fm1), on the code with this review's fixes: MODES OK, 78 of 78.
- Seeded fight traces: identical (above).

## What was NOT checked

- A phone. Touch, frame rate, how the dimmed page and the dark glove read on a real screen.
- A real first-time player. Every run here was driven by a tool that knows where to press.
- Sound by ear.
- Screens shorter than 960 high (only 480 x 960 and 864 x 960 were looked at).
- The walk when the Heroes page takes very long to load on a slow phone. By the code the dim lets go after 2.5 s
  without a target and comes back when the page is there; I saw the page take over a second on this busy PC and the
  walk waited correctly, but a full dim with nothing lit is what he sees meanwhile.
- Cloud save moving between an old build and this one.

## Open questions for Rudy

The builder's eight questions in REVIEW-fm.md all stand. I would add or underline:

1. **A player who never builds has no hero move, ever.** If he skips the walk and ignores the pad, the core stays
   dark in every fight and mode: no hero move, no Core Pulse, even on the stage 10 boss. Your note says placing the
   building "is the one thing that must happen". Today the game only nudges (pad ring, Home's goal line "Choose
   your first building", the loss card). My view: make SKIP skip the words but keep the pad step (he cannot leave
   the Base page without choosing), or give the dark core its light after stage 3 whatever he did.
2. **The lesson's last-wave rule.** A player who keeps every bug far from the base gets the lesson on the last wave
   with nothing near the base, so "the wave is blown away" is not what he sees (the hand, the tap and the light
   are). Without the rule a good player got no lesson at all. Fine as built?
3. **Card order.** Built: Shield Generator, Repair Bay, Armory (the buildings' own order). SETTLED says Shield
   Generator, Armory, Repair Bay. Say if it matters.
4. **FIGHT can be tapped in the first half second on Home**, before the walk dims the page: he then plays stage 2
   (and can go on with "Next stage") with a sleeping base. The walk waits for his next Home visit. Close that gap?
5. **The win card on stage 1 pays less XP** (130 against 148): fine?

## Asks for Luna

Nothing blocks. The builder's asks stand (a lighter pointing hand: her dark glove is hard to see on the dimmed
page even with the light behind it; a painted socket ring; her eye on the sleeping base). From my pictures I would
add: on the sleeping stage 1 the base is very dark against the planet (`a_02_s1_asleep.png`); her view on whether
it still reads as "a base" there.

## Files

- Fixes: base_tab.gd (deaf half second), guide_walk.gd (walk_line, the soft step's "for"), hub.gd (walk_line, the
  choice closing, the walk after the crash question).
- Tools: tools/dev/rv_fm_drive.gd (the finger), rv_fm_run.sh, rv_fm_all.sh (every "break it" run), rv_fm_weak.sh
  (a weak player on stage 1), rv_fm_measure.sh (the builder's numbers again); rv_fight_trace.gd got an optional
  FT_SU setting.
- Checks: tools/dev/smoke.gd, block `rv_fm1:` at the end.
