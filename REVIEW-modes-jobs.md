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
| **Boss Rush** | "How many bosses can I take?" No waves, no breaks: a test of single-target damage. | Until you fall: SEE NUMBERS | 200 coins a round (the best coin mode), prizes the first time at rounds 4, 8, 12 ... | Never (a personal best) | Stage 20 cleared |
| **Horde** | "How far can I climb?" Crowds that grow every wave: a test of crowd damage and of the base. | Until you fall: SEE NUMBERS | A barrel, a rotor and a key per ten waves EVERY run (the material farm), prizes the first time at waves 5, 10, 15 ... | Never (a personal best) | Pilot Lv.5 |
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

NUMBERS_BELOW
