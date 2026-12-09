NOT YET PLAYED BY HAND

# REVIEW rv_c2a: the second review of the pick flow (COMBAT-PLAN.md, Pass 2, part A)

9 Dec 2026. Branch `review-c2a` (the builder's branch plus this review), not pushed. This is the independent check
of the work described in REVIEW-c2a.md. I read every changed line, played my own fights with the baseline tool (my
own save folders), tried to break it, and fixed what was really wrong. Checked on the PC only. Nobody has played it
on a phone, and nobody has heard the new sound.

## In short (for Rudy)

- **The builder's numbers hold.** My own fights (about 1,450) give the same picture: about half the card stops, the
  same number of cards, the first seconds of a fight left alone, and nobody wins more or less often.
- **I found four real faults and fixed them** (a card taken, or a clock running, when it should not):
  1. On AUTO, a card was taken away from a player who was still reading. Hold a card to read more, let go, keep
     reading: 3 seconds later AUTO took a card. Now AUTO waits while the read-more panel is open.
  2. On AUTO, the paid refresh's "tap to confirm" lasts 3 seconds, and AUTO's own count is also 3 seconds: AUTO took
     a card the very moment the confirm turned back. Now AUTO waits while the confirm is showing, then starts its 3
     seconds again.
  3. On AUTO, if you were steering the hero by hand when the stop opened (finger still on the glass), AUTO did not
     know a finger was down and took a card after 3 seconds under it. Now that finger counts.
  4. The new breath between waves made one bounty harder by accident: **Swift Strike** ("Win in under 3:00") counts
     the fight clock, and the breath put 7 to 20 seconds on it. Stages 8-9 are won in about 165 seconds against a
     limit of 180. In that bounty the next wave now comes straight in, as it always did.
- **Nothing outside the plan crept in.** No new enemy numbers, health, damage, prices, rewards or unlock timing; no
  new words on the fight screen; no free healing; no invulnerability. The only reward change is the approved one
  (2 of 5 Fuel back).
- **Three things to know before you play it** (more in section 5): the Fuel refund makes losing to a boss pay more
  coins per Fuel than winning a replay; a stop now and then gives one card slightly before it is earned; and on the
  x1.5 / x2 speed button the "8 seconds between stops" is 8 seconds of FIGHT time (5 or 4 real seconds).

## 1. What I changed (4 fixes, one commit)

| # | What was wrong | Now | How it is checked |
|---|---|---|---|
| 1 | AUTO took a card 3 s after you let go of a card you were reading (the read-more panel stays open after the finger lifts). | AUTO's count does not run while the read-more panel is open. A card you have read, you pick yourself. | Quick check (smoke) + a real fight in `tools/dev/c2a_check.gd`, case "review" |
| 2 | The paid refresh's confirm and AUTO's count both last 3 s: AUTO took a card the moment the confirm turned back. | AUTO waits while "tap to confirm" is showing; its 3 s start again afterwards. | Same two checks |
| 3 | A finger that was already steering the hero when the stop opened was not seen: AUTO picked under it. | That finger counts as down; AUTO waits until it lifts, then counts 3 s. | Same two checks |
| 4 | The wave breath slowed the Swift Strike bounty's clock by 7-20 s (limit 180 s on stages up to 10). | No breath in that one bounty. Every other fight keeps the breath. | Quick check (smoke) |

I ran the new "review" fight against the builder's code first: it failed on all three AUTO points (6 failures). On
the fixed code: `C2A CHECK OK: 5 cases, 0 failures`. Also added: the missing `tools/dev/c2a_check.gd.uid` file.

No number of the pick flow itself was changed (when a stop opens, how many cards, the half second, the 0.9 s breath,
the 3 s, the 2 Fuel).

## 2. My own numbers (before = the old flow played again on this build with `SIM_C2A=0`; after = the new flow)

Rook and Sparks, by hand and on AUTO, stages 1-12 and 20, 12 fights a cell, today's kit: 624 fights before, 624
after. (The builder also played Patch; I did not.)

| Stages | Card stops a fight, before | after | Cards in a won fight, before | after | Stops in the first 30 s, before | after | First stop, before | after | Shortest gap between two stops, before | after | A won fight lasts, before | after |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 to 3 | 3.0 | 3.0 | 3.0 | 3.0 | 2.0 | 1.8 | 15 s | 15 s | 1.8 s | 3.0 s | 49 s | 52 s |
| 4 to 9 | 7.6 | **4.6** | 8.2 | 8.2 | 2.6 | **1.1** | 12 s | 17 s | 2.0 s | 3.7 s | 129 s | 138 s |
| 10 to 12 | 11.7 | **5.6** | 12.4 | 12.2 | 4.9 | **1.6** | 9 s | 12 s | 0.2 s | 6.6 s | 159 s | 168 s |
| 20 | 17.1 | **9.3** | 18.1 | 18.4 | 5.9 | **2.0** | 8 s | 10 s | 0.0 s | 8.0 s | 340 s | 344 s |

(The gaps under 8 s in the "after" column are all on a stage's last wave, where the rule is 3 s so no card is lost
with the stage.) First evolution: stages 4-9 at 82 s before, 87 s after (in 165 and 163 fights of 288); stages 10-12
at 68 s and 67 s; stage 20 at 77 s and 76 s. Unchanged.

**Against the plan's targets:** stage 1: 2.0 stops (target 2). Stage 2: 2.8-3.0 (2-3). Stage 3: 3.2-3.8 by hand
(3-4). Stages 10-12: 5.2-6.2 (about 5-8). Stage 20: 8.9-9.8 (about 5-8: **above the target**, as the builder said).

**Who wins** (stages 7-12 and 20, where fights can be lost; 84 fights a row):

| | Old flow | New flow |
|---|---|---|
| Rook, by hand | 50 | 50 |
| Rook, AUTO | 36 | 28 |
| Sparks, by hand | 46 | 52 |
| Sparks, AUTO | 34 | 34 |
| **By hand (168)** | **96** | **102** |
| **AUTO (168)** | **70** | **62** |
| **All (336)** | **166** | **164** |

One cell moved by more than 3 fights: Rook on AUTO at stage 20 (4 of 12 before, 0 of 12 after). Played again with
24 fights each: old flow 4 of 24, new flow 3 of 24. I also re-played Rook on AUTO at stage 8 (4 then 1 of 12): old
flow 6 of 24, new flow 9 of 24. Both are noise. Put together with the builder's runs, Rook on AUTO won 33 of 84 on
the old flow (three runs: 35, 28, 36) and 29 on the new (two runs: 30, 28). So AUTO did not get safer; if anything
it is a hair behind, which is the safe side of the rule "AUTO never safer than by hand".

Stage by stage:

**Rook, by hand**

| Stage | Won of 12: before -> after | Card stops a fight | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight |
|---|---|---|---|---|---|---|
| 1 | 12 -> 12 | 2.1 -> 2.0 | 1.0 -> 1.0 | 20 -> 20 | 12 -> 13 | 2.1 -> 2.0 |
| 2 | 12 -> 12 | 3.1 -> 3.0 | 2.2 -> 2.0 | 13 -> 14 | 3 -> 6 | 3.1 -> 3.0 |
| 3 | 12 -> 12 | 3.9 -> 3.8 | 2.8 -> 2.3 | 13 -> 13 | 2 -> 4 | 3.9 -> 3.8 |
| 4 | 12 -> 12 | 5.9 -> 3.6 | 2.7 -> 1.2 | 12 -> 17 | 2 -> 7 | 5.9 -> 6.0 |
| 5 | 12 -> 12 | 7.0 -> 4.0 | 2.9 -> 1.3 | 12 -> 17 | 2 -> 8 | 7.0 -> 6.9 |
| 6 | 12 -> 12 | 9.1 -> 5.2 | 2.8 -> 1.0 | 12 -> 18 | 2 -> 12 | 9.1 -> 9.2 |
| 7 | 10 -> 11 | 9.1 -> 5.5 | 2.8 -> 1.0 | 12 -> 17 | 3 -> 8 | 9.1 -> 8.8 |
| 8 | 6 -> 6 | 7.6 -> 4.8 | 2.2 -> 1.0 | 13 -> 18 | 3 -> 8 | 7.6 -> 7.3 |
| 9 | 7 -> 9 | 8.2 -> 5.8 | 2.3 -> 1.0 | 13 -> 18 | 4 -> 8 | 8.2 -> 9.2 |
| 10 | 2 -> 1 | 12.2 -> 6.2 | 5.0 -> 1.6 | 10 -> 14 | 0 -> 10 | 12.2 -> 12.5 |
| 11 | 7 -> 7 | 11.9 -> 5.8 | 4.5 -> 1.4 | 8 -> 12 | 1 -> 10 | 11.9 -> 11.8 |
| 12 | 12 -> 9 | 13.1 -> 6.1 | 5.0 -> 1.7 | 8 -> 12 | 2 -> 12 | 13.1 -> 12.4 |
| 20 | 6 -> 7 | 18.2 -> 9.8 | 6.0 -> 2.1 | 7 -> 10 | 0 -> 8 | 18.2 -> 18.2 |

**Rook, on AUTO**

| Stage | Won of 12: before -> after | Card stops a fight | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight |
|---|---|---|---|---|---|---|
| 3 | 12 -> 12 | 4.1 -> 4.1 | 2.9 -> 2.8 | 12 -> 12 | 4 -> 3 | 4.1 -> 4.1 |
| 4 | 12 -> 12 | 6.5 -> 3.5 | 3.0 -> 1.4 | 11 -> 16 | 4 -> 4 | 6.5 -> 6.2 |
| 5 | 12 -> 12 | 7.6 -> 4.1 | 2.9 -> 1.4 | 12 -> 15 | 4 -> 12 | 7.6 -> 7.4 |
| 6 | 12 -> 12 | 9.9 -> 5.9 | 2.9 -> 1.2 | 12 -> 16 | 3 -> 10 | 9.9 -> 9.8 |
| 7 | 11 -> 11 | 9.0 -> 5.9 | 3.0 -> 1.2 | 11 -> 16 | 3 -> 8 | 9.0 -> 9.1 |
| 8 | 4 -> 1 | 6.8 -> 3.4 | 2.3 -> 1.0 | 11 -> 17 | 6 -> 8 | 6.8 -> 4.9 |
| 9 | 3 -> 3 | 5.8 -> 3.7 | 2.3 -> 1.0 | 11 -> 18 | 5 -> 16 | 5.8 -> 5.8 |
| 10 | 0 -> 1 | 12.4 -> 5.8 | 5.5 -> 1.8 | 9 -> 11 | 0 -> 12 | 12.4 -> 12.4 |
| 11 | 6 -> 7 | 11.0 -> 6.1 | 4.6 -> 1.6 | 8 -> 12 | 1 -> 7 | 11.0 -> 11.6 |
| 12 | 8 -> 5 | 12.1 -> 4.7 | 5.1 -> 1.8 | 8 -> 11 | 1 -> 13 | 12.1 -> 10.2 |
| 20 | 4 -> 0 | 17.7 -> 9.3 | 5.8 -> 2.0 | 7 -> 9 | 0 -> 8 | 17.7 -> 16.8 |

**Sparks, by hand**

| Stage | Won of 12: before -> after | Card stops a fight | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight |
|---|---|---|---|---|---|---|
| 1 | 12 -> 12 | 1.9 -> 2.0 | 1.0 -> 1.0 | 19 -> 21 | 16 -> 16 | 1.9 -> 2.0 |
| 2 | 12 -> 12 | 2.8 -> 2.8 | 2.1 -> 1.9 | 13 -> 14 | 7 -> 10 | 2.8 -> 2.8 |
| 3 | 12 -> 12 | 3.6 -> 3.2 | 2.4 -> 2.2 | 14 -> 13 | 2 -> 7 | 3.6 -> 3.2 |
| 4 | 12 -> 12 | 5.4 -> 3.1 | 2.7 -> 1.0 | 12 -> 20 | 3 -> 12 | 5.4 -> 5.2 |
| 5 | 12 -> 12 | 6.8 -> 4.0 | 2.8 -> 1.0 | 12 -> 18 | 2 -> 15 | 6.8 -> 6.6 |
| 6 | 12 -> 12 | 9.2 -> 5.1 | 2.7 -> 1.0 | 13 -> 17 | 4 -> 12 | 9.2 -> 8.7 |
| 7 | 11 -> 12 | 8.5 -> 5.3 | 2.3 -> 1.0 | 13 -> 18 | 3 -> 11 | 8.5 -> 8.8 |
| 8 | 9 -> 11 | 8.5 -> 5.4 | 2.3 -> 1.0 | 13 -> 19 | 4 -> 12 | 8.5 -> 8.9 |
| 9 | 7 -> 8 | 8.8 -> 5.4 | 2.5 -> 1.0 | 13 -> 20 | 3 -> 8 | 8.8 -> 8.7 |
| 10 | 0 -> 0 | 11.5 -> 5.2 | 5.1 -> 1.7 | 10 -> 14 | 0 -> 10 | 11.5 -> 11.8 |
| 11 | 10 -> 10 | 12.0 -> 5.9 | 4.8 -> 1.4 | 9 -> 13 | 0 -> 8 | 12.0 -> 11.9 |
| 12 | 9 -> 11 | 11.3 -> 5.8 | 4.9 -> 1.3 | 10 -> 13 | 1 -> 8 | 11.3 -> 11.7 |
| 20 | 0 -> 0 | 16.5 -> 8.9 | 6.0 -> 2.0 | 8 -> 10 | 0 -> 10 | 16.5 -> 16.3 |

**Sparks, on AUTO**

| Stage | Won of 12: before -> after | Card stops a fight | Stops in the first 30 s | First stop (s) | Shortest gap between two stops (s) | Cards offered a fight |
|---|---|---|---|---|---|---|
| 3 | 12 -> 12 | 3.9 -> 3.9 | 2.9 -> 2.4 | 12 -> 13 | 3 -> 7 | 3.9 -> 3.9 |
| 4 | 12 -> 12 | 6.1 -> 3.3 | 2.4 -> 1.0 | 12 -> 17 | 5 -> 8 | 6.1 -> 6.1 |
| 5 | 12 -> 12 | 7.3 -> 4.8 | 2.7 -> 1.2 | 12 -> 16 | 3 -> 9 | 7.3 -> 7.7 |
| 6 | 12 -> 12 | 9.1 -> 5.6 | 3.0 -> 1.1 | 12 -> 17 | 4 -> 10 | 9.1 -> 9.2 |
| 7 | 9 -> 11 | 8.4 -> 5.8 | 2.7 -> 1.0 | 12 -> 17 | 3 -> 10 | 8.4 -> 8.8 |
| 8 | 6 -> 4 | 7.4 -> 3.8 | 2.3 -> 1.0 | 11 -> 17 | 6 -> 14 | 7.4 -> 5.9 |
| 9 | 2 -> 3 | 5.6 -> 3.8 | 2.2 -> 1.0 | 11 -> 19 | 5 -> 8 | 5.6 -> 5.6 |
| 10 | 0 -> 0 | 11.2 -> 5.3 | 5.0 -> 1.8 | 10 -> 12 | 1 -> 14 | 11.2 -> 11.5 |
| 11 | 8 -> 6 | 10.5 -> 4.7 | 4.7 -> 1.6 | 9 -> 12 | 2 -> 8 | 10.5 -> 10.2 |
| 12 | 9 -> 10 | 11.2 -> 5.7 | 4.5 -> 1.6 | 9 -> 11 | 1 -> 11 | 11.2 -> 11.1 |
| 20 | 0 -> 0 | 16.2 -> 9.2 | 5.8 -> 2.0 | 8 -> 10 | 0 -> 8 | 16.2 -> 15.7 |


## 3. The other modes (the builder had not measured them)

Rook by hand with the stage-12 kit.

| Mode | Fights each | Card stops a run: old flow -> new | Stops in the first 30 s | Shortest gap between two stops | Cards a run | Wave reached |
|---|---|---|---|---|---|---|
| Horde | 36 | 20.0 -> 11.4 | 6.1 -> 2.0 | 0.1 s -> 8.0 s | 20.0 -> 20.0 | 23.7 -> 24.0 |
| Boss Rush | 6 | 19.7 -> 12.2 | 6.0 -> 1.8 | 0.0 s -> 8.0 s | 19.7 -> 20.5 | 15.7 -> 15.3 |

So the flood ends there too and nobody climbs further than before. (One small cell, "breath only, no bank", reached
wave 27.3 in 10 Horde runs. With 36 runs a side the full new flow shows no gain, so I read that cell as luck; if
Horde ever feels easier on the phone, the breath is the first thing to look at.) A Horde run is about 25 seconds
longer because of the breath.

- **Expeditions:** their fights have their own deck and no card picks, so the bank does nothing there. They get the
  breath, and the safe return after a supply-drop choice.
- **Today's Mission, Ranks, Element Trials, the weekly event, bounties:** short fights. They ran through the long
  check (start, pick, end, save: 78 of 78). Their stop counts were not measured one by one.
- **Boss Rush "best time":** the breath adds 0.8 s between bosses, so a new run is a few seconds slower than an old
  record over the same rounds. The time only breaks ties. Left as it is.

## 4. What I tried to break, and what happened

| Tried | Result |
|---|---|
| Speed button x1.5 / x2 with the safe return | The half second is real time: 0.57 s at x2 in a real fight (0.5 plus the test's frame steps). OK. |
| Speed button and the 8 seconds between stops | The 8 seconds are FIGHT seconds: 5.3 real seconds at x1.5, 4 at x2. The old flow counted the same way. Not changed; see section 5. |
| The safe return as a shield | It is not one: the fight clock and every bug stand still, no invulnerability is handed out, boss warnings do not run down in it (they count the world's own step), and the player cannot call up a stop. The one thing you gain is where the hero stands when the world starts again. AUTO does not move in it, so AUTO gains nothing. |
| A crash in the middle of a pick, or in the half second after it | The crash note is only written when a wave starts, never during a pick or the half second, so a resumed fight starts from the wave's beginning with the level, cards, cards waiting and "one card given early" all from the same moment. Checked by starting a fight from a note with two cards waiting (both offered, one stop). Not checked by really killing the app. |
| An old crash note / an old save | No new save keys. A note without the two new fields starts with nothing waiting. Fuel reads its usual defaults. OK. |
| AUTO: refresh, crystals, ads | AUTO's pick only ever calls "take this card". It cannot reach Refresh, the confirm, the ad buttons. Crystals before and after: the same. OK. |
| AUTO while the player is busy | Three faults, fixed (section 1). |
| AUTO off | The pick waits for ever, no bar. OK. |
| Battery saver | Pictured (04): the same pick, the same pips and bar. Nothing new moves except the bar counting down, which is information. |
| Reduce motion | That switch is for the menus and Home; the fight has nothing new that moves. Read in the code only. |
| The ad "take it twice" inside a stop | Counts as one pick of the stop and goes on to the next. Read in the code only (no ad network on the PC). |
| A refresh inside a stop | The same pick is dealt again, the pips stay where they were. Read in the code. |
| Fuel back: which fights | Only a lost Standard campaign stage that is still your newest. 13 other cases give nothing (won, cleared before, Elite, Heat, Horde, Expedition, Boss Rush, Today's Mission, event, Ranks, bounty, free stages 1-4, dev mode). Retry pays its 5 again, so nothing loops. OK. |
| Fuel back at a full tank | You paid 5, you get 2: never above what you had. OK. |
| Timed goals | Swift Strike was hit by the breath: fixed (section 1). "Fight for 10 minutes" quests fill a little sooner; harmless. |
| Did anything outside Pass 2 change? | Read every changed line: battle.gd (the bank, one-line hooks, nothing inside the c1warn block), energy.gd (one number: 2), sfx.gd (one sound), the test tools. No enemy numbers, no health or damage, no prices, no rewards except the Fuel back, no unlock timing, no new words in the fight. gear.gd, trophy_wall.gd, backdrop.gd untouched. |

## 5. For Rudy (the builder's six questions in REVIEW-c2a.md stand; these are mine)

1. **Losing to a boss now pays more coins per Fuel than winning.** A lost fight keeps the coins it picked up (it
   always did). Measured with Rook: lost at the boss of stage 10 = about 500 coins, a win = about 660. With the
   refund a lost try costs 3 Fuel, so that is about 167 coins a Fuel against 132 for a win. At stage 20: about 306
   against 182. Before the refund losing was the worse deal (100 against 132). It only works on your newest stage,
   and only while you do not clear it, so it is small. But it is a reason to lose on purpose that was not there
   before. Leave it (a stuck player gets a little more for his tries), or pay the 2 Fuel but cut a refunded loss's
   coins? Your call; I changed nothing.
2. **One card slightly early.** To keep the power the same, a stop hands out the next card a little before its
   level is finished (that level then gives none). If the fight ends before that level comes, the player had one
   card he had not quite earned. Measured: cards a won fight 8.2 / 12.4 / 18.1 before, 8.2 / 12.2 / 18.4 after, so
   it evens out. The plan's words were "several EARNED picks in one stop"; this is a small step beyond them, for a
   measured reason (holding cards back only was a real power cut: 19 wins of 60 against 33). OK?
3. **The speed button and the 8 seconds.** On x2 the stops are 4 real seconds apart at the closest. Keep (it is the
   speed you asked for), or count the 8 seconds in real time?
4. **AUTO and the read-more panel.** After my fix AUTO never takes a card while that panel is open, so a pick you
   started reading waits for you. I think that is what "the player can still pick first" means. Say if you would
   rather have AUTO take over again after a longer wait.
5. **A supply-drop choice and a card stop can still come back to back** (the 8 seconds only count card stops). It
   could happen before too. Not changed.

## 6. Pictures (captures_review/rv_c2a/, not in git; all four looked at)

- `01_stop_of_three_auto_bar.png`: a stop of three, first pick: three pips over "LEVEL 2", AUTO's blue bar under the
  hint line.
- `02_bank_pips_on_lv_chip.png`: two cards waiting: two gold pips under the LV chip. They are SMALL (about 5 pixels
  each); judge on the phone whether you see them at all.
- `03_loss_card_fuel_back.png`: BASE LOST on an uncleared stage 12: the bolt and "+2" under "Reached wave 1 of 13".
- `04_stop_battery_saver.png`: the same stop with Battery saver on.

## 7. The checks, on the final code

- Quick check: `SMOKE OK  (0 failures)` (with 10 new lines for the four fixes).
- Long check: `MODES OK: 78 of 78 cases passed` (its own save folder).
- `tools/dev/c2a_check.gd`: `C2A CHECK OK: 5 cases, 0 failures` (the new case "review" failed 6 times on the
  builder's code, as it should).
- Baseline tool: 624 fights old flow, 624 new flow, plus 96 re-played, 92 Horde and 12 Boss Rush runs.

## 8. NOT checked

- A phone, a thumb, the frame rate. Whether half a second is the right length. Whether 3 seconds is too quick to
  read three cards on AUTO.
- SOUND. "Wave cleared" was written by its numbers; nobody has heard it. In the Swift Strike bounty it now sounds
  0.1 s before the next wave's call (no breath there): may need a look by ear.
- A fight played by a person. How two or three picks in a row feel.
- The other 16 heroes (I played Rook and Sparks; the builder also Patch). Stages 30 to 60.
- Today's Mission, Ranks, Element Trials, the event and bounties as numbers (only through the long check).
- A real app crash on a phone answered through Home's question (the resume was started from a note).
- AUTO's pick under a real ad network (only the dev stand-in exists; AUTO waits while it plays).
- Two fingers on the glass at once during a pick (one lifting is read as "no finger down").
- The four AUTO fixes were tested by a script sending touches, not by a finger.
- The builder's note stands: one of his picture-cropping runs was started without the test save folder. He reports
  the PC's own save was not changed (its backup copy was rewritten with the same content). I did not look into
  the PC's real save folder; all my runs used their own folders (`skybound_sim_rv_c2a*`).
