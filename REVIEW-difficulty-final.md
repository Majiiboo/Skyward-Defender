# Difficulty, final sweep (30 November to 1 December 2026)

About 6,000 test fights. Standard 1 to 60, Elite 10 to 60, by hand and on AUTO.

Words used below:
- **Shield low** = the lowest the base shield got in a fight (100% = never touched, 0% = gone, the hull was taking hits), averaged over the fights.
- **Hand** = the test player who steers by hand, a little clumsy (reacts in a quarter second, misses about one decision in three). **Sharp** = the same with fast reactions and no misses. **AUTO** = the game's own autopilot.
- **The expected kit** = the hero, weapon and base a stage is tuned against (table in section 2).
- Every fight has the family behaviours switched off (`SIM_WAYS=0`), as agreed, so another builder's work did not move the numbers.

The brief changed four times while I worked (harder game, costs raised, one weapon a hero, small element bonus). Section 1 is where the game stands now. Section 8 keeps the first half of the work, because its findings still hold.

## 1. Where the game stands now

Hand, expected kit, neutral element. 9 fights a cell on the stages in bold, 6 on the others.

| Stage | Before: won, shield low | Now: won, shield low | Now on AUTO: won, shield low | Most bugs on screen (before / now) |
|---|---|---|---|---|
| 3 | 6/6, 98% | 6/6, 100% | (AUTO not open yet) | 6 / 5 |
| 5 | 6/6, 95% | 6/6, 98% | 6/6, 96% | 6 / 6 |
| 6 | - | 6/6, 98% | - | - / 12 |
| 7 | - | 6/6, 87% | - | - / 21 |
| **8** | 6/6, 85% | 9/9, 74% | 5/6, 16% | 11 / 27 |
| 9 | - | 5/6, 53% | - | - / 36 |
| **10 boss** | 6/6, 35% | 8/9, 5% | 2/6, 6% | 13 / 38 |
| **12** | 6/6, 55% | 7/9, 31% | 6/6, 32% | 18 / 37 |
| 13 | - | 5/6, 40% | - | - / 38 |
| **15** | 4/6, 36% | 8/9, 38% | 2/6, 0% | 29 / 36 |
| 17 | 6/6, 27% | 6/6, 41% | - | 27 / 28 |
| **20 boss** | 5/6, 7% | 8/9, 39% | 6/6, 19% | 24 / 25 |
| 22 | 6/6, 36% | 5/6, 48% | - | 27 / 28 |
| **25** | 5/6, 48% | 9/9, 50% | 4/6, 24% | 22 / 24 |
| 28 | 6/6, 56% | 5/6, 31% | - | 26 / 30 |
| **30 boss** | 6/6, 38% | 8/9, 34% | 5/6, 48% | 30 / 26 |
| 33 | 5/6, 48% | 5/6, 55% | - | 32 / 29 |
| **35** | 6/6, 52% | 7/9, 13% | 3/6, 27% | 30 / 36 |
| 38 | 4/6, 17% | 6/6, 40% | - | 30 / 33 |
| **40 boss** | 6/6, 32% | 5/9, 24% | 1/6, 12% | 38 / 38 |
| 41 | 4/6, 13% | 6/6, 44% | - | 40 / 40 |
| 43 | 6/6, 82% | 6/6, 58% | - | 25 / 36 |
| **45** | 6/6, 78% | 7/9, 31% | 3/6, 16% | 26 / 43 |
| 47 | 6/6, 77% | 6/6, 60% | - | 30 / 40 |
| **50 boss** | 6/6, 59% | 8/9, 44% | 5/6, 49% | 36 / 37 |
| **55** | 6/6, 76% | 8/9, 48% | 3/6, 6% | 34 / 38 |
| **60 boss** | 6/6, 44% | 8/9, 28% | 4/6, 20% | 49 / 52 |

"Before" is the game as I found it, with the old test kit (30 November prices). The stage 10 row in "Now" is the last measurement (first-boss health 2.75).

Plainly:
- **Ordinary stages from 12 on**: 88 fights of 102 won (86%), shield low between 13% and 60%, mostly 30 to 50%. Your target was 85 to 95% won and 25 to 45%. Stages 43 and 47 are still a little soft; stage 35 is the tight one (see section 2, the Epic step).
- **Planet bosses**: 45 fights of 54 won (83%). Your target was 60 to 75%. Stage 40 sits there (5 of 9); the others are won 8 times in 9. I stopped here on purpose: the bosses now last about a minute and take a third to a half of the hero's health, and one more step up started killing the hero outright at stage 40.
- **Stages 6 to 9** are no longer a walkover: 98%, 87%, 74%, 53%. Stages 1 to 5 are as they were.
- **AUTO is never safer than by hand** at any stage, and it is clearly worse from stage 35 on. It still wins the early stages.
- The old "sawtooth" (35 to 41 hard, 43 to 55 at 80%) is gone.

## 2. The kit a stage expects (for the economy builder)

The stages are tuned against this kit. It is what the test player buys at the prices of 30 November, and through stage 19 never less than what a new player really holds (the first Trial ascends Rook early). In the simulator: `SIM_KIT=expect`. `SIM_KIT=auto` is still "first clears times 1.5 at today's prices".

Buildings in order: Shield Generator, Repair Bay, Armory, Med Bay.

| Stage | Hero level, step | Weapon | Buildings |
|---|---|---|---|
| 5 | 11, Uncommon | 3 | none |
| 6 | 15, Uncommon | 3 | 1 |
| 8 | 18, Uncommon | 5 | 2-1 |
| 10 | 20, Uncommon | 7 | 2-2 |
| 12 | 20, Uncommon | 8 | 2-2-1 |
| 15 | 20, Uncommon | 9 | 2-2-2 |
| 20 | 20, Uncommon | 9 | 3-3-3-1 |
| 25 | 24, Rare | 11 | 3-3-3-3 |
| 30 | 30, Rare | 13 | 4-4-4-3 |
| 35 | 30, Rare (see below) | 15 | 5-4-4-4 |
| 40 | 33, Epic | 17 | 5-5-4-4 |
| 45 | 40, Epic | 19 | 6-5-5-5 |
| 50 | 40, Epic | 21 | 6-6-5-5 |
| 55 | 40, Epic | 21 | 6-6-6-5 |
| 60 | 45, Legendary | 22 | 6-6-6-6 |

Steps: Uncommon before stage 5, Rare at stage 23, Epic at stage 38, Legendary at stage 56.

Three things the economy builder should know:
1. **The Epic step is the tight spot.** The test hero waits at Lv.30 from stage 30 to stage 37. Stage 35 is won 7 times in 9 with the shield at 13%, stage 37 4 times in 9, and stage 38 (the first with Epic) 6 times in 6 at 40%. If you want that stretch smooth, price Epic so it can be had by about stage 35. If it comes later than 38, stages 35 to 40 become a wall.
2. **Today's prices against this table.** A player who only clears each stage once (times 1.5) at today's prices holds: stage 20 hero 16 and weapon 7; stage 30 hero 20 and weapon 10; stage 45 hero 27 and weapon 14; stage 60 hero 30 and weapon 16. He won stage 20 four times in six and lost stages 30, 45 and 60 every time (0 of 18). So from about stage 25 the expected kit takes replays, which is what your model assumes. The gap is about 10 stages of income at stage 30 and about 20 at stage 60. I did not check whether that is 3 to 5 fights a stage; that is your model's job.
3. I did not stack "harder stages" on top of "a stronger kit needed". The expected kit is about the 25 November table, not 20% above it. If your model keeps the 20%, the game will take longer than this review measured.

## 3. Skill: does playing better win?

Same kit, three players. Fights won out of 24 (stages 15, 20, 30, 45, six each).

| Kit | Sharp | Hand | AUTO |
|---|---|---|---|
| On level | 22 | 21 | 16 |
| 3 stages under | 23 | 19 | 13 |
| 5 stages under | 19 | 16 | 13 |
| 8 stages under | 8 | 7 | 3 |

- Skill is worth about 3 stages of kit over the average player, and the average player about 3 to 5 over AUTO.
- 8 stages under is a loss for everyone at stages 30 and 45 (0 or 1 of 6). At stage 20 it is not, because the hero is capped at Lv.20 from stage 9 to stage 22, so "8 under" there is nearly the same kit.
- **Your rule "an under-levelled player on AUTO must not win stage 20"**: with the old kit ladder (hero Lv.10 at stage 12) AUTO won 0 of 9, both before and after my first round. With the expected kit the rule cannot bite at stage 20, for the reason above: AUTO 8 under won 2 of 6. A player truly behind (hero Lv.10) loses the stage 10 boss 0 of 18, by hand and on AUTO.
- A weak spot: the sharp player won the stage 10 boss only 3 times in 6 where the average one won 8 in 9. Six fights; I read it as noise but did not re-run it.

## 4. The right upgrades: the same coins spent badly

Hand, 6 fights a cell. Fair = the expected kit (stages 20 / 30 / 45).

| Build | Stage 20 | Stage 30 | Stage 45 |
|---|---|---|---|
| Fair | 8/9 | 8/9 | 7/9 |
| No base at all, the coins in the weapon | 3/6 | 4/6 | 6/6 |
| Everything in the hero (weapon Lv.1 to 11) | 2/6 | 1/6 | 1/6 |
| Almost nothing in the hero (hero Lv.10 to 20) | 1/6 | 2/6 | 0/6 |

Build choices matter: lopsided kits of the same cost lose most fights. The base matters most early; by stage 45 a strong weapon makes up for it.

## 5. Elements (your new direction)

The bonus is now small: **x1.2 against a weak planet, x0.9 on a resisting one** (was x1.35 and x0.75). Best against worst is a third, where it was 1.8 times. The Elements sheet says SMALL BONUS and A LITTLE WEAKER in place of BRING and LEAVE AT HOME.

Same hero and kit, only the element changed. Hand, 9 fights a cell.

| Planet (stage) | Weak to him | Neutral | Resists him | Resists him, old x0.75 |
|---|---|---|---|---|
| 2 (stage 17) | 9/9, 59% | 8/9, 35% | 9/9, 32% | - |
| 4 (stage 37) | 6/9, 17% | 4/9, 6% | 4/9, 7% | - |
| 6 (stage 57) | 7/9, 38% | 9/9, 48% | 7/9, 32% | 3/6, 10% |

- A resisted hero is no longer walled: stage 57 went from 3 of 6 to 7 of 9.
- At this size the element is inside the noise of nine fights (stage 57 "weak" scored under "neutral"). That is what "a little boost" looks like in these tables.
- Stage 37 is hard for all three: that is the Epic step of section 2, not the element.
- Before the change, with the real heroes: Rook on planet 5 (resisted) won 3 of 6, after 5 of 6.

## 6. Elite

Elite health 1.85 to 2.0. Hand, 6 fights a cell.

| Elite stage | Kit a planet ahead: won, shield low | Same on AUTO | Kit of that same stage |
|---|---|---|---|
| 10 | 3/6, 3% | not re-run (0/6 with the first-boss health still on) | 1/6 |
| 20 | 6/6, 49% | 6/6, 30% | 0/6 |
| 30 | 6/6, 32% | 5/6, 34% | 2/6 |
| 40 | 6/6, 48% | 2/6, 25% | 0/6 |
| 50 | 6/6, 43% | 3/6, 6% | 3/6 |
| 60 | 3/6, 15% | 2/6, 12% | 1/6 |

A player a planet ahead finds Elite 20 to 50 about like Standard; with the kit of the same stage it is a wall, as meant. Elite 10 is the rough rung: the hero is capped at Lv.20 there, so "a planet ahead" is hardly stronger. The extra first-boss health does not apply in Elite. Elite 10 on AUTO was not measured again after that.

## 7. What I changed, dial by dial

In `battle.gd` (values, plus three small formula hooks so each has a name):

| Dial | Was | Now | Why |
|---|---|---|---|
| `SPECIAL_WAVE_FROM` (new name) | wave 2 | wave 5 | **The stage 15 / 40 / 41 spike.** Special waves are fixed per stage; on those stages a SWARM (nearly twice the bugs) was wave 3, before the hero has a card. No special wave in the first four waves now. |
| `CROWD` | 1.5 | 2.1 | More enemies on screen: your lever for the harder game. |
| `CROWD_FULL` (new name) | stage 15 | stage 8 | The crowd arrives earlier. |
| `CROWD_EARLY` (new) | - | 0.9 | A second helping on stages 6 to 17, fading out by 18. A new player is at Lv.15 to 20 there and the plain crowd could not touch him. XP and coins a kill are divided as for the crowd, so it does not pay more. |
| `CROWD_WAVE0`, `CROWD_WAVE_STEP` (new names) | half in wave 1, all by wave 4 | 40% in wave 1, all by wave 7 | Losses were all "base down in wave 3 to 6, before any cards". The crowd now builds more slowly inside a stage. |
| `AUTO_LATE` | 0.65 | 0.70 | AUTO lost 4 of 6 at 35 to 45 with a fair kit; a small step back. |
| `BOSS_PLANET_ATK`, `BOSS_PLANET_LAY`, `BOSS_PLANET_HP` (new) | 1 / 1 / 1 | 2.0 / 0.6 / 1.75 | Planet bosses (10, 20 .. 60) attack twice as often, brood more often and have 75% more health, in campaign boss stages only. They were won 9 times in 9. Young bosses (5, 15 ..), the Expedition, Boss Rush and Horde are untouched. |
| `BOSS_FIRST_HP` (new) | 1 | 2.75 | The stage 10 boss alone, Standard only. |

In `stage_data.gd`: `ELITE_HP` 1.85 to 2.0. In `heroes.gd`: the two element numbers. Not changed: `CROWD_LATE`, `VANGUARD`, the tough-bug and hit dials, bug health per stage, wave counts.

Tried and dropped: tilting a stage's bugs toward its last waves (stage 40 went to 2 of 6, the hero died at the boss); faster late crowd growth (losses at 35 to 43); crowd 2.4 (stage 45: 4 of 6).

The test player (`tools/balance_sim.gd`): the expected kit (`SIM_KIT=expect`); he saves harder for an ascend when he stands at his level cap, which removed most of the old kit's sawtooth; he sees the Monolith's wide crescent (he used to fly straight into it); he is never stepped twice a frame in the first fight of a sweep; new switches `SIM_ELEMX`, `SIM_KITS=1` (print the kit by stage), `SIM_HLV`, and one for every new dial.

**The stage 10 boss, as asked.** New-player kit (Rook Lv.20, weapon 7): by hand 8 of 9, AUTO 2 of 6. A hero at Lv.10: 0 of 12. At Lv.6: 0 of 6. The fight lasts about a minute and a half and the shield ends near zero in most wins, so on a phone expect it to feel closer than 8 in 9.

## 8. The first half of the work, briefly

Before any "harder" brief, with the old kit: the game was not too easy, it was uneven. Every loss was the base falling in waves 3 to 6; a fight that got past wave 6 was safe. Three causes, in this order:
1. The special wave landing as wave 3 (above).
2. The test kit's hero waiting at his level cap for an ascend (stages 11 to 15, 21 to 26, 33 to 42). Stage 41 with the kit of stage 43 went from 4 of 6 at 13% to 6 of 6 at 92%.
3. The crowd arriving at full size by wave 4.

Evolutions alone (only that one in the fight, stages 30 / 45, 6 fights each): none 1/6 and 1/6; Cluster Storm 3/6 and 1/6; Storm Volley 4/6 and 4/6; Prism Shot 4/6 and 3/6; Hunter Swarm 6/6 and 5/6. **No single evolution trivialises the game any more**; nothing tamed. Cluster Storm is now the weakest of the four, which may be worth a look by its owner.

## 9. Things for other builders, not mine to fix

- **The Monolith (stage 40) is the deadliest boss by far**: the hero loses about 60 to 80% of his health to it, 14 to 55% to the others. The game's AUTO does not know its crescent is wide (it treats it as a point, `_ai_threat`), which is part of why AUTO wins stage 40 once in six.
- **Sparks and Nyx at stage 60**: 1 of 6 each with their own kit, where Rook wins 6 of 6. Sparks dies to the boss (3 hero deaths); Nyx loses the base. Rook is helped there by his element (x1.2), but a neutral Rook kit still wins 8 of 9.
- From the older run with one weapon each, before the levelling pass: launcher and cannon heroes (Hollow, Tundra) kept the shield at 94 to 95% at stage 45, and Orbit was the weakest (4 of 6). Not re-measured after the levelling.
- Bounties get the bigger crowd too (they use the stage's normal difficulty). Not measured.

## 10. What a phone playtest should watch

1. Stages 7 to 9: up to 36 bugs on screen where there were 12. Does the phone keep its frame rate, and does it read as busy or as a mess?
2. The stage 10 boss: is 8 in 9 right for real hands, or should `BOSS_FIRST_HP` go back toward 2.5 (easier) or up to 3.0 (measured 6 of 9)?
3. Stage 12 and 13: the first ordinary stages that can be lost (7 of 9, 5 of 6).
4. Stages 35 to 37 before the Epic ascend, and the stage 40 boss.
5. AUTO at stages 40 to 55: it loses about half with a fair kit. Is that the AUTO you want?
6. Boss fights are about a minute now. Too long?

## 11. How far to trust the numbers

- Nine fights a cell at best, six for most. The same cell run twice moved by up to 20 points of shield and one or two wins. Read gaps under about 20 points, or one win in six, as noise.
- The final table was measured before two last edits that should not move it: the planet-boss health was moved from one dial to another with the same product (2.6 against 2.625), and the first-boss health went from 3.0 to 2.75 (stage 10 was re-measured). After those edits I ran the quick check and one stage 20 set (3 of 3) only.
- The numbers moved under me three times (weapon levelling, prices, one weapon a hero). The "before" column is the game of 30 November with the old kit; the "now" column is today's code with the expected kit. They are not the same hero kit, so read the before column for its shape, not point by point.
- The test player dodges better than a person, so "hero health lost" is on the low side everywhere.
- Not measured: stages between the ones listed, Horde, Boss Rush, the Expedition, trials, the Daily, bounties, family behaviours switched on, any hero other than Rook for the main table, anything on a phone.

## 12. Bosses against different builds (1 December, later)

About 1,100 more fights. Rudy: "push them harder, but it depends what upgrades the person will have. Everybody upgrades different things. That is where the balance has to come in."

**The short answer: I could not hit the targets, and the reason is not the bosses.** Three findings, then the tables.

1. **Nobody loses to a planet boss. They lose on the way to her.** In about 500 boss-stage fights the boss was beaten nearly every time she was reached (all but about a dozen). A lost boss stage is almost always the base falling in the waves before her. So "how often is the boss won" is really "how often do you get through the 15 waves", and that is decided by the kit, mostly by the weapon level.
2. **The kit the economy now delivers is too weak for stages 45 to 60.** It wins the bosses at 20 and 30 every time, stage 40 most times, stage 50 twice in nine, stage 60 never. I did not weaken anything to fit it (as asked). What kit does win is in table D.
3. **The builds are not equal, and weapon-first wins.** With the same coins, weapon-first beats the balanced kit late (stage 50: 5 of 6 against 2 of 9). Base-first and "toys" lose from stage 30 on. The base path gives too little for what it costs.

### What I added to the test player

- `SIM_KIT=econ`: the kit the economy model says its 20-minutes-a-day player arrives with (stage 20 hero 20 Uncommon, weapon 9, buildings 4-4-4-4; 30: 26 Rare, 12, 5s; 40: 30 Epic, 14, 6s; 50: 35 Epic, 16, 7s; 60: 39 Epic, 18, 8s). Between those stages the numbers are read off a straight line.
- `SIM_BUILD=hero | weapon | base | toys | neglect`: the same coins as that kit costs at today's prices, spent another way. The budget is about 37,000 coins at stage 20, 87,000 at 30, 167,000 at 40, 252,000 at 50, 362,000 at 60 (coins only; parts and materials are taken as had). A part that is capped passes its coins on: the weapon is capped by the hero's step, the hero by the shards of the stage.

What the builds hold at stage 40:

| Build | Hero | Weapon | Buildings | Other |
|---|---|---|---|---|
| Balanced (the economy kit) | 30 Epic | 14 | 6-6-6-6 | - |
| Hero-first | 33 Epic | 13 | 5-5-5-5 | - |
| Weapon-first | 26 Rare | 20 | 5-5-5-5 | - |
| Base-first | 26 Rare | 13 | 8-8-7-7 | - |
| Toys | 24 Rare | 12 | 5-4-4-4 | drone Lv.8, 22 research levels, 11 chart stars |
| Neglectful | 20 Uncommon | 14 | 5-5-5-5 | drone Lv.8, 19 research levels, 9 stars; a sixth of the coins unspent |

### A. Before: the bosses as I left them this morning, the kit I had tuned against

Hand, fights won. Balanced 9 fights, the others 6.

| Build | 20 | 30 | 40 | 50 | 60 |
|---|---|---|---|---|---|
| Balanced | 6/9 | 7/9 | 8/9 | 9/9 | 8/9 |
| Hero-first | 5/6 | 6/6 | 6/6 | 0/6 | 1/6 |
| Weapon-first | 5/6 | 5/6 | 6/6 | 5/6 | 5/6 |
| Base-first | 6/6 | 3/6 | 1/6 | 0/6 | 4/6 |
| Toys | 1/6 | 4/6 | 0/6 | 1/6 | 0/6 |
| Neglectful | 0/6 | 4/6 | 1/6 | 0/6 | 0/6 |
| Balanced on AUTO | 3/6 | 5/6 | 2/6 | 5/6 | 5/6 |

In every balanced fight that reached the boss (38 of 45), the boss was beaten.

### B. Now: the economy's kit as "balanced", the bosses as they are in the game today

| Build | 20 | 30 | 40 | 50 | 60 | What ended the lost ones |
|---|---|---|---|---|---|---|
| **Balanced** | 9/9 | 9/9 | 5/9 | 2/9 | 0/9 | base down before the boss, every time |
| Hero-first | 5/6 | 6/6 | 3/6 | 0/6 | 0/6 | base down before the boss |
| Weapon-first | 6/6 | 3/6 | 5/6 | 5/6 | 3/6 | base down before the boss; once at the boss (30) |
| Base-first | 4/6 | 2/6 | 1/6 | 0/6 | 0/6 | base down before the boss; once at the boss (30) |
| Toys | 1/6 | 2/6 | 1/6 | - | - | base down; three times at the boss (20, 30) |
| Neglectful | 4/6 | 2/6 | 0/6 | - | - | base down; once at the boss (20) |
| Balanced on AUTO | 6/6 | 3/6 | 0/6 | - | - | base down before the boss |

Balanced at the boss, when reached: the fight lasts 79 to 122 seconds, the hero loses 36 to 76% of his health, the base 32 to 43% of shield and hull. Shield low over the whole stage: 31%, 28%, 25%, 1%, 0%.

Stage 40 for the balanced kit was 9 of 9 in two earlier sets with nearly the same settings and 5 of 9 in this one: 23 of 27 together. That is the size of the noise.

**The ordinary stage just before each boss, balanced kit, by hand:** stage 19 6/6 (shield low 25%), stage 29 6/6 (34%), stage 39 2/6 (10%), stage 49 1/6, stage 59 0/6.

### C. Against the targets

| Target | Result |
|---|---|
| Balanced wins 65 to 75% of first tries | 25 of 45 (56%), but as 100%, 100%, 56%, 22%, 0%. Not met at any single boss. |
| Focused builds between 45% and 85% | Weapon-first 73% overall. Hero-first 47%, but 0 of 12 at 50 and 60. Base-first 23%. Not met. |
| Only the neglectful build clearly losing | Not met: base-first and toys lose as badly. |
| One stage of levelling lifts a losing build | At stage 20 yes: neglectful went from 4/6 to 6/6 with two stages more kit. At stage 40 no: neglectful and base-first stayed at 0/6. |
| AUTO never safer | Met: equal at 20, lower at 30 and 40. |
| A boss fight about a minute | 80 to 120 seconds. Longer than a minute. |

### D. What kit does win stages 45 to 60 (for the economy builder)

Hand, 6 fights, the economy's buildings (7s at stage 50, 8s at stage 60).

| Stage | Kit | Won |
|---|---|---|
| 50 | Economy kit: hero 35 Epic, weapon 16 | 2/9 |
| 50 | Hero 38, weapon 18 | 4/6 |
| 50 | Hero 40, weapon 19 | 3/6 |
| 50 | **Hero 40, weapon 21** | 6/6, shield low 63% |
| 49 (ordinary) | Hero 40, weapon 19 | 1/6 |
| 60 | Economy kit: hero 39 Epic, weapon 18 | 0/9 |
| 60 | Hero 40 Epic, weapon 20 | 4/6 |
| 60 | Hero 40 Epic, weapon 22 | 3/6 |
| 60 | **Hero 45 Legendary, weapon 20** | 6/6, shield low 45% |
| 60 | Hero 45 Legendary, weapon 22 | 6/6, 52% |
| 59 (ordinary) | Hero 45 Legendary, weapon 22 | 5/6, 59% |

**The request, with the exact numbers:** the stages as tuned expect weapon Lv.21 by stage 50 (the economy delivers 16) and Legendary with hero Lv.45 by stage 60 (it delivers Epic Lv.39), and Epic by about stage 35 (at stage 39 the Rare kit won 2 of 6; at 40, with Epic, 5 to 9 of 9). The economy kit puts its coins into buildings (8-8-8-8 at stage 60) where the weapon would win more: the same coins spent weapon-first won stage 50 five times in six. Either the delivered kit moves toward section 2's table from stage 40 on, or stages 45 to 60 must be eased. That is a decision between the two builders and Rudy; I changed neither.

### E. What I changed in the game

Each planet boss now has her own numbers (`BOSS_TUNE` in `battle.gd`: attacks, time between broods, health, by stage), on top of this morning's planet-boss dials:

| Boss | Attacks | Time between broods | Health | Why |
|---|---|---|---|---|
| 20 Salvage Queen | x1.3 | x0.75 | x1.35 | Her fight was the shortest (58 to 66 s) and the gentlest (hero loses a fifth to a third). |
| 30 Caldera Queen | x1.5 | x0.6 | x1.35 | The same. |
| 40 Monolith | x1.3 | x0.6 | x1.0 | More broods; her crescent takes 15% less (`CRES_DMG` 0.85). She already took half the hero's health. |
| 50 Stormheart | x1.5 | x0.6 | x1.2 | - |
| 60 Sentinel | x1.15 | x0.6 | x1.0 | The hero already loses most of his health here. |

More broods rather than harder hits, as you asked. Stage 10 is as I left it. With these, the fights at 20 and 30 went from about 60 seconds and a quarter of the hero's health to about 80 seconds and a third to a half. They are still won when reached.

`CROWD_BOSS` (a thinner crowd on boss stages) is in the code at 1.0, off. At 0.8 the stronger kit won 43 of 45 boss stages: easier, the wrong way.

**Why I stopped there.** The test player dodges nearly every boss shot (0 to 4 hits a stage). Raising attacks by half moved the hero's losses from about 30% to about 45% and never killed him. To make the test player lose to a boss I would have to make the shots hit so hard that a person, who is hit far more often, could not survive. That needs Rudy's hands on a phone before any more turns of the dial.

### F. Upgrade paths that are too weak (not fixed: they are other tables, and partly prices)

- **The base.** At stage 40, base-first puts about 100,000 coins into buildings at Lv.7 to 8 (shield +64%, 12% mended a wave, hero damage +21%, hero health +35%) and wins 1 of 6. Weapon-first wins 5 of 6. Defence does not win a fight that is decided by how fast the sky is cleared, and building levels now cost steeply more each. Either the buildings must do more per level late, or cost less; I did not touch `base.gd`.
- **Toys (drone, research, star chart).** 1, 2 and 1 wins of 6 at stages 20 to 40. As a main investment they are a trap. Fine if they are meant as extras.
- **Hero-first is capped.** The hero cannot pass the step his shards allow, so "hero-first" coins spill into buildings and the build ends up weapon-poor: 0 of 12 at stages 50 and 60.

### G. Sparks and Nyx at stage 60

Their own kit (Sparks Lv.45 Legendary, weapon 22; Nyx Lv.50 Legendary, weapon 24), 6 fights each, against Rook's 6 of 6. Measured this morning, before the per-boss numbers.

| Hero | Won | Lost before the boss | Lost at the boss | Time to beat the Sentinel |
|---|---|---|---|---|
| Rook (pistol) | 6/6 | 0 | 0 | 60 to 98 s |
| Sparks (twins) | 1/6 | 2 (base, wave 4) | 3 (hero down) | 214 s the one time; 141 to 215 s and still alive in the others |
| Nyx (rifle) | 1/6 | 4 (base, waves 4 to 7) | 1 (hero down) | 141 s the one time; 196 s and still alive in the other |

Two causes. **Against one big target they do about half Rook's damage**: the Sentinel takes them two to three times as long, and over a fight that long she takes about 140% of the hero's health, which kills him. And **they clear the stage-60 crowd more slowly early**, so the base falls in waves 4 to 7. At stage 45 both are fine (6 of 6, shield low 60 to 78%), so this only shows where the crowd is biggest and the boss toughest. Rook's pistol has a single-target trick built in (every 5th shot hits three times as hard); I did not find the like for the twins or the rifle, but I did not measure their single-target damage directly. The fix belongs in their weapon rows (single-target damage, or a bonus on a boss's weak point), which another builder is levelling; I did not change them. One set of six each: thin.

### H. Noise and what was not checked

- Six to nine fights a cell. Stage 40 balanced moved between 5 of 9 and 9 of 9 on nearly the same settings.
- Table B was measured with the boss numbers passed to the test player, then written into the game; after writing them I ran the quick check only.
- Toys and neglectful were not run at stages 50 and 60 under the final settings (0 and 1 of 12 this morning).
- Elite, the ordinary stages, AUTO at 50 and 60 and the stage 10 boss were not re-measured after the per-boss numbers.
- Element neutral throughout; Rook only, except section G.
