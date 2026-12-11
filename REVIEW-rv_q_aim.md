# Review of "Aim for this" (q_aim, DECISION 10.i)

Reviewer's notes for Rudy, 10 Dec. The builder's own notes are in REVIEW-q_aim.md; this file says what I found when
I tried to break it, what I changed, and what my own measurements say.

**Verdict: good to merge.** The feature does what was approved (a preference, never a guarantee). One thing needs
your eye before or after you play: at stage 20 the mark at x1.6 moves the win rate by about 8 points, which is
more than the 5 we said we would accept. Details and the weight I propose are below. Nothing else blocks it.

## What it is, in one paragraph

In the card book, on an evolution's sheet, there is a small outline button "Aim for this". One evolution a hero.
In a fight the two cards of that recipe come up more often in the picks (x1.6 on their chance). Nothing is ever
dealt for certain. The aimed row in the book and the aimed cards in a pick wear a small crosshair, no words.

## What I checked

- **The whole change against main.** Seven files, all inside the task: cards.gd, hero_cards.gd, battle.gd (four small
  places), the simulator, the new draw simulation, the smoke test, his notes. guide_walk.gd, hub.gd and base_tab.gd
  are untouched. No price, reward, rule or other number changed. EVO_MAIN_W and the partner weight are as they were.
- **Real touches** (tools/dev/rv_aim.gd, a window, touches sent through the screen, not the button's code): one tap,
  a fast double tap, ten taps drummed as fast as a finger can, two touches inside one frame, a touch that slides
  off the button, a tap while the sheet is closing. After each, the button, the mark in the list and the save file
  agree. No tap was lost or counted twice. Moving the aim to another evolution clears the first (one a hero).
- **An older save** (tools/dev/save_rich.json, made long before this): the book opens, nothing is marked, the first
  tap adds the record and no other part of the save is lost.
- **A fresh save** (no file at all): a level 1 Rook can aim at his own signature; an evolution still locked for his
  level has no button.
- **Damaged records** (eight kinds, such as a number where a name should be): see "What I fixed", number 1.
- **Pictures looked at as a player:** the book's Evolve tab with the mark, the sheet off and on, three card picks
  in a fight. They are in captures_review/rv_q_aim/ (not committed; that folder is kept out of git).
- **Smoke test:** SMOKE OK, 0 failures, with a new "rv_q_aim" block. **Long check:** MODES OK, 78 of 78.

## What I fixed

1. **A damaged save could stop a fight from starting.** If the aim record held a number instead of a name (only a
   hand-edited or corrupted save could), reading it was a script error, and it is read at the start of every fight.
   Now anything that is not a proper name simply means "no aim", and the next tap writes a clean record.
2. **"On" looked almost the same as "off".** The only difference was the words ("Aim for this" / "Aiming for this")
   and a slightly brighter button. On is now the kit's "selected" look: a soft blue fill and a blue edge. It is
   still an outline-rank control and never gold, so Close stays the one main button.
3. **The crosshair on a pick card now asks the same question as the weight.** Before, a card could in a rare case
   wear the mark while the weight was not being applied (an aim the hero cannot reach at his level). One line.
4. A stray spacing change on an unrelated line of fight code was put back as it was.

## The numbers, measured again

**How often the aimed evolution is reached (draw simulation, other seed, 2,000 fights a cell, 3 heroes, 2 aims each).**
His figures hold:

| Stage | No aim | Marked | Player takes its cards, no weight | Marked and its cards taken |
|---|---|---|---|---|
| 10 | 29% (his 30%) | 43% (44%) | 53% (52%) | 72% (73%) |
| 20 | 40% (40%) | 58% (57%) | 57% (58%) | 76% (76%) |

Stage 50 was still running when I wrote this; the cells that finished match his (for example Sparks, Guardian Wing:
4% with no aim, 10% marked).

Fights with no evolution at all, same simulation: stage 10 13% without the aim, 10% marked, 6% marked and taken;
stage 20 2.6%, 1.5%, 1.4%. Also his.

**Win rate in real simulated fights** (Rook, his signature as the aim, hand pilot, today's regular kit). Each of my
figures is 400 fights at stage 20 and 200 at stage 10, each batch on its own save folder so that runs side by side
cannot disturb each other.

| Stage 20 | Wins | Aimed evolution taken | Fights with no evolution |
|---|---|---|---|
| No aim | 203 of 400 = **51%** | (about 52%, his figure) | 22 (2 of them won) |
| Marked, x1.3 | 207 of 400 = **52%** | 64% | 13 |
| Marked, x1.6 | 237 of 400 = **59%** | 74% | 7 |
| Marked x1.6 and its cards always taken | 246 of 400 = **62%** | 81% | 7 |

| Stage 10 | Wins | Fights with no evolution |
|---|---|---|
| No aim | 36 of 200 = 18% | 30 (1 won) |
| Marked, x1.6 | 45 of 200 = 23% | 20 (1 won) |

What this says:

- **Stage 20, x1.6: about +8 points** (51% to 59%). My 400 and his pooled 318 / 239 give the same two figures, 51%
  and 59%, so together it is +8.5 with about 2.7 of noise either way. That is over the 5 points we set. His first
  batch (34% against 68%) was the odd one; I could not reproduce anything like it. One possible cause, not proven:
  several simulator runs sharing one save folder at the same time.
- **Stage 20, x1.3: about +1 point** (52% against 51%), inside the noise (about 3.5 points on 400 fights). The aimed
  evolution is still reached more often (64% against about 52%).
- **Stage 10:** +4.5 in my 200 fights, +1.5 when pooled with his 320 / 240. No change the test can see.
- **Stage 50:** not measured again (his: 78% against 75%, 80 fights each: no visible change).
- Why stage 20 moves most: it sits at a coin-flip win rate, where any extra strength shows, and Rook's signature
  is his strongest evolution (about a fifth of his damage once taken).

**The weight I propose if you want it under 5 points: x1.3** (one line, `Cards.AIM_W` in cards.gd). I did NOT change
it: the task said to start at x1.6, and how strong the mark should feel is your call. At x1.3 the mark alone lifts
the aimed evolution by about 8 to 10 points instead of about 17. If you would rather keep the stronger feel, x1.6 is
safe to play: it is help the player chose, it never guarantees anything, and the balance pass comes later anyway.

## What I did NOT check

- Nothing was played by hand or seen on a phone. Touches were sent by a script through a window on the PC.
- Win rates only for Rook with his signature as the aim. Not another hero, not a shared evolution as the aim, not
  the AUTO pilot, not Expedition, Horde or Boss Rush.
- Stage 50 win rates, and the stage 50 part of the draw simulation to its end.
- A second hero's book by real touches (the older test save owns only Rook); "one aim per hero" is covered by the
  smoke test through the save helpers instead.
- The cloud save. (Locally, the test save kept every one of its keys when the aim was written.)

## Things to know (not faults)

- **Expedition:** the cards you choose on the Expedition board between fights do not read the aim (that deck has its
  own draw). Picks inside any fight do. Left as built; say if the board should follow the aim too.
- **AUTO** picks its own cards and does not know about the aim (the builder said so too).
- When two evolutions are ready at once the aimed one is not put first (outside the task).
- The crosshair on a pick card is small and dark blue; on the orange cards it is easy to miss. That is "quiet" as
  asked, but if you want it noticed, a small icon of its own from Luna would do it (no code drawing).
- Seeker and Far Reach use the same crosshair picture as their card art, so an aimed Far Reach shows a small
  crosshair beside a big one.
- You can aim at an evolution you have not discovered yet (it shows as "Not yet discovered"). I think that is right:
  it is how you go looking for it.

## Open questions for you

1. x1.6 (about +8 points of wins at stage 20, the stronger feel) or x1.3 (about +1, a gentler nudge)?
2. Is the blue "on" look right, or do you want it quieter?
3. Should the Expedition board's card picks follow the aim as well?
4. A crosshair of its own from Luna for the mark?

## Files

Changed by the review: cards.gd (damaged record), hero_cards.gd (the "on" look), battle.gd (the mark's test, one
spacing line restored), tools/dev/smoke.gd (the "rv_q_aim" block, last), new tools/dev/rv_aim.gd (the touch test),
this file. Not pushed, not merged, no build number change.
