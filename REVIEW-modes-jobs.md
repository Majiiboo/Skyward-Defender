# Every mode needs a job (2026-11-30)

An outside review said: "don't add systems; each mode needs a job". This is the list of every way
into a fight, what each one is FOR, where two of them were doing the same job, and what was changed.
Nothing was added to the list of modes.

## The table

| Mode | Its job: "why would I tap this today" | One session | What ONLY it pays | Resets | Opens |
|---|---|---|---|---|---|
| **Campaign** | Go further: the next stage, the story, new enemies. Everything else opens from here. | 1 to 7 min a stage | New stages, stars and star chests, story notes, the first-clear bonus, boss trophies, the planet's essence | Never (a stage's stars can be bettered) | From the start |
| **Elite Campaign** | The same road again, much tougher, for players whose kit has outgrown their Standard stage. | 2 to 8 min | Salvage on every win and the planet's essence on every win | Never | Pilot Lv.10 |
| **Expedition** | The long sit-down: one attempt across several boards where cards, health and the base carry over. | 20 to 40 min, over three lives and a clock | The first-clear prize of each named expedition | The next one opens some hours after a win; a failed one locks, then re-rolls | Stage 5 cleared |
| **Today's Mission** (was Daily Challenge) | The two-minute daily ritual: one odd, named scenario that everyone gets today. Keep the streak. | ONE fight, 2 to 7 min | Streak crystals (up to +7 a day), an Uncommon key a day | Every day (midnight UTC) | Stage 5 cleared |
| **Weekly Event** | The week's project: fill a ten-step track under one theme, a few fights a day; spend the tokens. | 15 to 20 fights over a week | Event tokens and the Event store (shards for the hero on duty, Epic key), the track's Epic keys | Every week | Stage 10 cleared |
| **Boss Rush** | "How many bosses can I take?" No waves, no breaks: a test of single-target damage. | Until you fall: about 10 to 12 min for a strong kit (see below) | 200 coins a round (the best coin mode), prizes the first time at rounds 4, 8, 12 ... | Never (a personal best) | Stage 20 cleared |
| **Horde** | "How far can I climb?" Crowds that grow every wave: a test of crowd damage and of the base. | Until you fall: 7 min early, 12 min for a strong kit | A barrel, a rotor and a key per ten waves EVERY run (the material farm), prizes the first time at waves 5, 10, 15 ... | Never (a personal best) | Pilot Lv.5 |
| **Pilot Ranks** (Promotion) | One very hard fight when you feel strong: win it once and you are stronger for good. | 4 to 6 min, maybe ten times in the whole game | +6% attack, shield and hull a rank, for ever | Never (ten ranks, each once) | Pilot Lv.5, each trial at its own level |
| **Element Trials** | Shards for ONE hero: only a hero of that element may fight, so it is the reason to raise a second hero. | 3 to 6 min, 30 fights in the whole game | That element's hero shards and its essence | Never (five steps an element; a replay pays half the coins) | With Pilot Ranks |
| **Stage Bounties** | A reason to go back to a stage you have beaten: the same stage under one handicap. | One stage | Rare materials (weakness essence, barrels, lens, coil) and crystals, once a stage | Never (one a stage, about fifty in all) | Stage 6 cleared, on the Campaign trail |

## Where two modes had the same job

1. **Daily Challenge and Weekly Event (the main one).** Both were "your best cleared stage, a little
   tougher, with a few twists from the same list of eleven". The Daily drew three twists by the date,
   the Event used a fixed pair for the week. Same fight, same twist icons, same reward kinds (coins,
   crystals, an Uncommon key). Only the event's points track told them apart, and that sat one tap deep.
   **Solved** (below): the Daily is now a named scenario with steps and a streak; the Event leads with
   its week, its points and its store.
2. **Horde and Boss Rush.** Both are endless ladders with a prize every few steps and now the same
   sheet. They stay apart by what they test and what they pay: Horde = crowds and materials every run,
   Boss Rush = single bosses and coins. Kept; their cards now say so in a few words.
3. **Pilot Ranks and Element Trials.** Both are ladders of hard one-off fights with twists. Apart by the
   pay (permanent power against shards) and by who may fight. Kept as they are; they share one corner of
   the page. If a mode ever has to go, Element Trials could become a tab of the Ranks sheet.
4. **Stage Bounties and Today's Mission.** Both are "a stage under a handicap". Bounties are a one-time
   checklist tied to the Campaign trail; the Mission changes daily. No change.
5. **Daily, Event and Boss Rush are all fought "at your best cleared stage".** That is one shared rule,
   not a shared job; it keeps them fair for everyone.

A fault found on the way, which had made the overlap worse: **four of the six advantages did nothing.**
Rapid fire, Sharpshooter, Reinforced and Overcharge were set before the hero's own numbers were read and
were then overwritten by them (battle.gd, the old lines 708-722). So a Daily Challenge, an event week,
a rank trial and a twisted Standard stage each showed a green advantage that gave nothing, and only the
red twists were real. Fixed (battle `_mods_late`); a twist's numbers now live in one table
(Promotion.MODS "fx").

## What was built

### Today's Mission (the old Daily Challenge)

One named scenario a day, the same for every player, from a hand-written list of fourteen; the days walk
the whole list before one repeats. Three steps, each paid once a day: **win** (coins by stage, 6 crystals,
plus one crystal for every day of your streak), **keep half the hull you started with** (an Uncommon key),
**pilot untouched** (more coins, 4 crystals). A replay on the same day pays only the steps not yet taken.
The **streak** counts days won in a row up to 7; a missed day takes one day off, never the lot.
A clean first win pays what the old mode paid (10 crystals, a key) plus the streak; the coins are half as
much again when all three steps are taken.

Each scenario judged for being buildable with the twist machinery (Promotion.MODS):

| Scenario | What it does | Built with | Test player, fair kit: wins of 6 at stage 12 / 28 / 46, lowest shield |
|---|---|---|---|
| Glass Morning | Bugs half health, pilot half health, shield halved | numbers only | 4 / 6 / 6 · shield 89-94% · the pilot is the risk (down to 27% at stage 12, two deaths) |
| Open Sky | Shield starts empty, coins x3 | numbers only | 6 / 6 / 6 · shield 0% by design, hull barely touched (worst 92%) |
| Dead Eye | Crit rate +40%, crits twice as hard, plain hits half | numbers only | 6 / 6 / 6 · shield 66 / 79 / 95% |
| Rush Hour | Two waves arrive as one, bugs 25% faster, cards faster | a new wave shape (Promotion.daily_waves) | 6 / 6 / 6 · shield 18 / 45 / 84%, hull hit at stage 12 (worst 66%) |
| Last Stand | Hull starts at 30%, shield halved, fire rate +25% | numbers only | 6 / 6 / 6 · shield 94 / 87 / 95%: the hull was never reached, so it is safer than it sounds |
| Heavy Hitters | 40% fewer bugs, each 1.8x as tough, crits easier | a bug-count number | 6 / 6 / 6 · shield 61 / 78 / 94% |
| Swarm Day | 1.8x the bugs at 55% health, cards faster | a bug-count number | 6 / 6 / 6 · shield 91 / 92 / 95%, the longest (3.4 to 7.4 min) |
| Quick Draw | Fire rate +50%, damage -25%, fast bugs | numbers only | 6 / 6 / 6 · shield 91 / 84 / 93% |
| Card Shark | Cards twice as fast, thick shells, double spit | numbers only | 6 / 6 / 6 · shield 92 / 96 / 96% |
| Iron Sky | Shield doubled, pilot half health | numbers only | 6 / 6 / 6 · the pilot is the risk (3% left once at stage 12) |
| Lone Wolf | No buildings, damage +40%, pilot health +50% | the existing Base offline twist | 6 / 6 / 5 · one pilot death at stage 46 |
| Gold Rush | Coins x2, fast bugs, double spit | numbers only | 6 / 6 / 6 · shield 61 / 86 / 92% |
| Spit Storm | Spitters three times as often, shield +50%, pilot +50% | numbers only | 6 / 6 / 6 · shield 91 / 83 / 100% |
| Ace Day | Ability three times as fast, fire rate -30% | numbers only | 6 / 6 / 6 · shield 75 / 82 / 94% |

Not built, on purpose: "Pacifist minute" (60 seconds without firing, then everything explodes) needs a
fire lock, a timer and an explosion in the fight: not a small hook. "Only crits do damage" became Dead
Eye's "plain hits do half", because drones, buildings and abilities have no crits and would do nothing.
The name "No Man's Sky" is another game's; the scenario is called Open Sky.

**How hard is it?** By design the first step is a ritual, not a wall: a fair kit wins 249 of 252 fights.
The second step (hull) is nearly always met too, because the base is rarely under real pressure with a
fair kit anywhere in the game (the older reviews say the same about the campaign). The third step
(untouched) was never met by the test player: he lost 40 to 330 health in every fight. So today the
steps read "easy, easy, very hard". The dial is Promotion.DAILY_HP (1.15, unchanged) or a scenario's own
"hp"; I left it alone because toughness is the owner's call after playing.

All fourteen were also played to the end in the regression check (tools/dev/modes_check.gd, one case a
scenario): no script error, the save correct, a second win the same day pays only the steps still open.

### Weekly Event

Unchanged in rules: the week's theme, the ten-step points track, a token a point, the Event store. Its
sheet now leads with the week (picture, name, time left), then your points, the NEXT reward and a bar
toward it; the Event store is one tap from the sheet. Its card shows the time left and the same bar.

**The two loadout weeks.** The kit they hand out is a whole hero, weapon and base at the level of your
stage, so it outgrows the bugs: one flat toughness cannot fit every stage. Measured with the test player
(human, 6 runs a cell), bug toughness against wins:

| Week | Stage 14 | Stage 30 | Stage 46 |
|---|---|---|---|
| Borrowed Wings at x1.7 (as it was) | 5 of 6, shield 37% | 6 of 6, shield 72% | 6 of 6, shield 90% |
| Borrowed Wings, searched | x2.1: 4 of 6 · x2.5: 0 of 6 | x2.6: 6 of 6 · x3.4: 3 of 6 | x3.2: 6 of 6 · x4.4: 5 of 6 |
| Glass Arsenal at x1.7 (as it was) | 6 of 6, shield 52% | 6 of 6, shield 57% | 6 of 6, shield 88% |
| Glass Arsenal, searched | x2.1: 6 of 6 · x2.5: 6 of 6 (shield 17%) | x2.6: 4 of 6 · x3.4: 4 of 6 | x3.2: 6 of 6 · x4.4: 6 of 6 (shield 14%) |

A first setting, a straight line by stage (Borrowed Wings x2.1 at stage 14 to x4.5 at 46, Glass Arsenal
x2.6 to x4.2), checked with 9 runs a cell:

| Week (first setting) | St.14 | St.22 | St.30 | St.38 | St.46 | St.58 |
|---|---|---|---|---|---|---|
| Borrowed Wings | 4 of 9 | 9 of 9 | 7 of 9 | 9 of 9 | 7 of 9 | 9 of 9 (shield 64%) |
| Glass Arsenal | 7 of 9 | **2 of 9** | **3 of 9** | 7 of 9 | 9 of 9 | 9 of 9 (shield 67%) |

A straight line does not fit: Glass Arsenal is weak at stages 22-30 (Ember's fire against the Magma
family, which resists it), and both kits run away from the bugs past stage 46. So the toughness is now a
list of measured points by stage, straight lines between (Events.THEMES "hp", Events.anomaly_hp):
Borrowed Wings x2.0 / 2.9 / 3.3 / 3.9 / 4.5 / 6.2 and Glass Arsenal x2.6 / 2.3 / 2.5 / 3.8 / 4.8 / 6.2 at
stages 14 / 22 / 30 / 38 / 46 / 58. The cells that changed, checked again (9 runs):

| Week (as set now) | St.14 | St.22 | St.30 | St.46 | St.58 |
|---|---|---|---|---|---|
| Borrowed Wings | 5 of 9 | 8 of 9 | (7 of 9, unchanged) | (7 of 9, unchanged) | 9 of 9, shield 40% |
| Glass Arsenal | (7 of 9, unchanged) | 7 of 9 | 8 of 9 | 9 of 9, shield 14% | not run again |

All cells together, by hand: about 4 wins in 5, so a little kinder than "2 of 3"; the shield falls to
a fifth or less in nearly every fight, so it is a real fight even when won. Stage 46 and later could
take more (9 of 9 there); I did not push further without more runs.

The cliff is sharp (Borrowed Wings at stage 14: x2.1 won 4 of 6 and 4 of 9, x2.5 won none), so "2 of 3"
can only be hit roughly.

On AUTO the loadout weeks are mostly lost (first setting, 6 runs a cell: 9 wins of 36). That is what a
"same kit for everyone" week is for, a test of play, but the owner should know it.

### Horde and Boss Rush

Both sheets and end screens were looked at in captures. Fixed: the end screen of both showed three empty
stars and "Clear the stage ✗ / Keep the hull ✗ / Take no damage ✗" and "Reached wave 1 of 1" (an endless
mode has no stage to clear), a NEW BEST was written in red, and the start-of-fight card said "EARN 3
STARS". All gone. Horde's prize line ("MILESTONE: 20 crystals + 1 Uncommon Keycard") shows and fits.
Boss Rush had no sheet (its card started the fight at once); it now has the same sheet as Horde: best run,
prize track, three numbers, START.

**How long is a Horde run?** Test player, the kit of that stage, 3 runs each:

| Late climb (Horde.HP_LATE) | Stage 20 kit | Stage 40 kit | Stage 60 kit |
|---|---|---|---|
| 1.09 (as it was) | 9.2 min, wave 28 | 15.3 min, wave 35 | **20.7 min**, wave 41 |
| 1.13 | 8.0 min, wave 24 | 11.4 min, wave 27 | 15.8 min, wave 32 |
| 1.16 | 6.9 min, wave 22 | not run | 14.0 min, wave 28 |
| **1.18 (set)** | 6.9 min, wave 21 | 9.2 min, wave 22 | **12.4 min**, wave 25 |

A late Horde wave takes about half a minute whatever its toughness (it is three times a stage's wave by
then), so the run gets shorter only by ending on an earlier wave. Players with an old best above these
waves keep it and keep their prizes; the prize track simply continues from where they are.

**Boss Rush was the longer one**, and nobody had measured it. Same test player, 3 runs each:

| Second-lap climb (BossRush.LATE_HP) | Stage 30 kit | Stage 60 kit |
|---|---|---|
| 1.05 (as it was) | 18.7 min, 48 rounds | **23.2 min**, 56 rounds |
| 1.16 | 12.0 min, 30 rounds | 15.4 min, 33 rounds |
| **1.22 (set)** | not run (about 10 min by the curve) | **11.9 min**, 27 rounds |

The first lap (twelve single bosses) is untouched; only the pairs of the second lap climb faster. A
strong player now falls early in the third lap instead of the fifth.

## The Modes page

Every card: a picture tile, the name, ONE line (where you stand), a thin bar toward the next rank, prize,
reward or step, and a small state in the corner: gold when something waits (REWARD WAITING), cyan when
something is new (NEW TODAY, NEW WEEK, NEW, TRIAL OPEN), grey when done (DONE TODAY). Order: Campaign,
then what has a reward waiting, then what is new, then the rest, then what is done for now. Modes still
to open are all shown as dark shapes with a padlock and their one condition ("Stage 10"). Only a picture
with something waiting or new moves (a slow breath). Captured with a new save (stage 7), a mid save
(stage 23) and a rich one (stage 60).

## Not done, and for the owner

- Today's Mission toughness (above): steps one and two are both easy today.
- The streak's crystals (up to +7 a day) are not in tools/dev/economy_check.gd, which still counts 10 a day.
- The four advantages that now work make every rank trial, element trial, event week and twisted stage
  that carries one a little EASIER than before (Rapid fire is +25% damage). Not re-measured for the trials.
- Expedition and Promotion share one picture on their cards (ic_rank). A picture for the Expedition card
  would fix it: `icons/ic_expedition.png`, 96 x 96, on black, the same badge style as ic_rank / ic_trial:
  a small route of three stepping stones rising to a star.
- The new mission twists borrow the eleven painted twist icons (two or three twists share a picture).
  Nineteen more would give each its own: `icons/tw_<id>.png`, 96 x 96, on black, the style of the existing
  tw_ icons, for thin_shells, frail, no_shield, jackpot, rich, deadeye, glancing, big_waves, breach, heavy,
  swarm, rapid2, light_rounds, card_rush, big_shield, lone, ace, slow_trigger, spit_storm.
- Nothing here was seen on a phone.
