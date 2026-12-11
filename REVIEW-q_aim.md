# REVIEW q_aim: "Aim for this" (DECISION 10.i)

Built 10 Dec on branch `worktree-wf_43de58b2-a9f-3`. SMOKE OK (0 failures), MODES OK 78 of 78.
Nothing was played by hand or seen on a phone.

## What changed, in plain words

- **Card book, an evolution's own sheet:** under the recipe (A + B = C) there is now a small outline button,
  **"Aim for this"**. Tap it and it reads **"Aiming for this"**; one quiet line under it says "Its two cards come up
  more often in picks". Tap again to clear. It is the third-rank button: Close stays the sheet's main button.
- **One aim a hero.** Marking another evolution moves the aim. Each hero keeps his own (save key `evo_aim`).
- **The quiet mark:** in the Evolutions list, the aimed recipe's row wears the kit's small crosshair in its top left
  corner (the existing icon `icons/st_aim.png`, 18 px, no words).
- **Only an evolution that is open for this hero** can be marked (a locked one has no button; another hero's
  signature can never be an aim).
- **In a fight:** the aimed recipe's two cards, its main card and its partner, are 1.6 times as likely to be dealt
  (`Cards.AIM_W := 1.6` in cards.gd, one named dial). It is a preference only:
  - nothing is put into a slot for the aim, no level or rule is skipped;
  - the extra weight stops once the recipe has what it needs (main card at level 3, partner taken once), once the
    evolution is taken, and it never counts for an evolution not yet open at the hero's level;
  - every older rule is as it was (EVO_MAIN_W x3, the partner x4, the partner dealt once the main card is at 3,
    the ready evolution in the middle slot).
- **On the fight's pick cards:** a card the aimed recipe still needs, and the aimed evolution's own card, wear the
  same small crosshair in the top left corner (beside the partner badge when that is there). No words were added to
  the fight screen.

Files: cards.gd (the dial, the save helpers, the weight), hero_cards.gd (the button and the mark), battle.gd
(4 small places: one variable, read from the save at the start of a fight, passed to the one draw, the small mark in
`_make_card`), tools/balance_sim.gd (SIM_AIM, SIM_AIM_W, SIM_AIM_FOLLOW, SIM_EVO_NONE, one more summary line),
tools/dev/aim_sim.gd (new), tools/dev/smoke.gd (one block at the end, `_check_q_aim`). No other file touched.
No price, reward or other number changed.

Pictures (not committed): the Evolutions list with the mark and the sheet with the button were captured and looked
at; they read as intended. The capture had an unrelated tutorial tip over part of the list.

## Does the aim work? (draw simulation, tools/dev/aim_sim.gd)

2,000 fights' worth of picks for each cell; Rook, Sparks and Frost; for each stage two aims (the hero's signature,
and the newest shared evolution open at that level: Railshot at 10, Thunder Lance at 20, Guardian Wing at 50).
Share of fights in which the AIMED evolution was completed by the last pick:

| Stage | No aim | Aim marked, player picks as before | Player just takes those cards (no weight) | Aim marked AND player takes its cards |
|---|---|---|---|---|
| 10 | 30% | 44% | 52% | 73% |
| 20 | 40% | 57% | 58% | 76% |
| 50 | 22% | 35% | 43% | 65% |

Split by kind of aim (no aim -> aim marked, player picks as before):

| Stage | Signature | Shared evolution |
|---|---|---|
| 10 | 44% -> 64% | 15% -> 25% (Railshot) |
| 20 | 51% -> 72% | 28% -> 43% (Thunder Lance) |
| 50 | 40% -> 60% | 4% -> 10% (Guardian Wing; 62% when the player also takes its cards) |

So the mark alone lifts the aimed evolution by about 10 to 20 points, and it is never certain: even a player who
marks it AND takes its cards every time misses it in about one fight in four. That is ChatGPT's condition
(a preference, not a guarantee).

The same thing counted in REAL simulated fights (tools/balance_sim.gd, Rook, his signature Crossfire as the aim):
taken in 43% of fights at stage 10 without the aim and 62% with it; 52% and 73% at stage 20; 96% and 100% at stage 50.
(The draw simulation is lower at stage 50 because it does not model the head start a 4-star Rook has on his own card.)

## Fights that end with NO evolution at all

| Stage | Draw sim, no aim | Draw sim, aim marked | Draw sim, aim marked + taken | Real fights (Rook), no aim | Real fights, aim marked |
|---|---|---|---|---|---|
| 10 | 13% | 9% | 6% | 14% (45 of 320) | 8% (20 of 240) |
| 20 | 2.5% | 1.5% | 1% | 3% (10 of 318) | 1% (3 of 239) |
| 50 | 2.6% | 2.3% | 1.5% | 0% (0 of 80) | 0% (0 of 80) |

**Why it happens (stage 10, no aim, draw sim):** a stage 10 fight has only about 12 picks, and an evolution needs four
of them on the right two cards (main card three times, partner once). Of the 13%: about 6 points are fights where no
main card reached level 3; about 4 points had a main card ready but the player took something else than the partner;
about 3 points got both only at the very last pick, so the evolution was never offered. At stages 20 and 50 a fight
has about 18 picks and it is rare.

**Does a fight without an evolution lose?** At stage 10, yes, nearly always: of the 45 real fights without one,
1 was won (2%); fights with at least one were won 22% of the time. Two forced tests (80 fights each, Rook):

| | Stage 10 wins | Stage 50 wins |
|---|---|---|
| Normal play | 19% | 78% |
| Never takes an evolution, keeps picking plain cards (new switch SIM_EVO_NONE=1) | 4% | 44% |
| The old switch SIM_EVO_MAX=0 | 0% | 4% |

Two things to know here:
1. **The old switch overstates it.** SIM_EVO_MAX=0 does not only refuse the evolution, it closes the pick without
   any card, and because a ready evolution sits in every later pick, that player takes NO card for the rest of the
   fight (4.7 picks at stage 50 instead of 17). If the audit's "cannot be won without an evolution" came from that
   switch, most of it is this side effect. I did not check which switch the audit used.
2. Even with the fair test an evolution matters a lot: stage 50 drops from 78% to 44%. Part of that is that a
   refused evolution keeps the middle slot, so every later pick is a choice of two cards, not three.

The losses are the base falling (not the hero dying) in every one of these tests.

## Win rate with the aim set (tools/balance_sim.gd, SIM_AIM)

Rook, his signature as the aim, "regular player" kit of today's economy, a player flying by hand (SIM_PILOT=human).

| Stage | No aim | Aim marked (x1.6) | Aim marked and its cards always taken |
|---|---|---|---|
| 10 | 19% (61 of 320) | 18% (44 of 240) | 21% (17 of 80) |
| 20 | 51% (162 of 318) | 59% (142 of 239) | 64% (51 of 80) |
| 50 | 78% (62 of 80) | 75% (60 of 80) | 75% (60 of 80) |

Stages 10 and 50: no change that the test can see (the noise at these counts is about 5 to 8 points).

**Stage 20 I cannot call, and I want that said plainly.** The fights were run in three batches and they disagree:

| Stage 20 batch | No aim | Aim marked x1.6 |
|---|---|---|
| First (80 fights each) | 34% | 68% |
| Second (79 each; "no aim" here = aim set with weight x1.0, the same game) | 53% | (x1.15: 56%, x1.3: 63%, x1.45: 51%; Storm Volley as the aim at x1.6: 56%) |
| Third (159 each, run side by side) | 58% | 55% |

The first batch says +34 points, the third (twice as large, run side by side) says no difference, and the second
shows no trend with the weight. The code path for "no aim" was the same in all three; I found no reason for the
first batch's low "no aim" figure and cannot rule out chance. Pooled, it is +8 points with a noise of about 4.

**What I propose:** keep x1.6 for Rudy's play test, and have the reviewer re-measure stage 20 with 400 or more fights
an arm before anyone trusts either number. If that confirms more than about 5 points, the fallback is **x1.3**
(one line: `Cards.AIM_W`); in the draw simulation x1.3 gives roughly half of the lift (numbers below), so it should
give about half the win change too. I did not find a weight that is proven to stay under 5 points, because the
measurement itself is not steady enough at stage 20.

Draw simulation, Rook only, share of fights reaching the aimed evolution from the mark alone:

| Stage | No aim | x1.3 (500 fights a cell) | x1.6 (2,000 a cell) |
|---|---|---|---|
| 10 | 32% | 40% (+7) | 48% (+16) |
| 20 | 41% | 52% (+10) | 58% (+17) |
| 50 | 23% | 32% (+8) | 36% (+13) |

## What was NOT checked

- Nothing by hand, nothing on a phone. The button's look and the mark's size (18 px) were only seen in two captures.
- The small crosshair on a fight's pick card was NOT captured or seen at all; only the code path ran (smoke, modes).
- Win rates only for Rook with his signature (and one batch with Storm Volley). No other hero, no AUTO pilot,
  no Expedition, Horde or Boss Rush (the aim does apply there: the same draw).
- The draw simulation is a model: nobody is hurt in it, so "healing when low" picks are missing, and it does not
  know a starred hero's head start on his own card.
- The same crosshair icon is the picture of the Seeker and Far Reach cards. On those two cards the corner mark sits
  on a card with the same symbol; it was not looked at.
- When AUTO takes a card by itself (after the wait), it does not know about the aim; it picks as before.

## Open questions for Rudy

1. Is x1.6 the feel you want? (About +15 points on reaching the aimed evolution from the mark alone.)
2. The on state is only the words "Aiming for this" and a slightly brighter button. Enough, or should it be clearer?
3. When two evolutions are ready at once, the middle slot shows them in the game's fixed order. Should the aimed one
   come first? (Not built: it is outside this task. It would only change the order, both are still offered.)
4. A small crosshair icon of its own from Luna, so it is not the Seeker / Far Reach picture? (A brief, if you want it.)
5. Stage 10: 14% of fights end without any evolution and those are nearly all lost. The aim brings that to 8%.
   Whether stage 10 fights should be longer or evolutions easier there is a balance question for the balance pass.
