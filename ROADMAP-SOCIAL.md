# Ranked, tournaments and guilds (written 2026-12-03, NOT built)

Rudy's decision (2026-12-03): plan it now, keep it written, build nothing for it before launch. Launch, grow a
player base, look again about a month in, then ship ranked/tournaments (and later guilds) as an update. No server
money is spent while nobody is playing. Keep brainstorming here; add ideas at the bottom.

-----------------------------------------------------------------------------------------------------------------

## 1. Ranked and tournaments

Based on a breakdown Rudy shared (patterns from Archero 2 and Survivor.io), reviewed against this game.

### Keep
- **Everyone plays the same seeded run**: same waves, same planet, same card order. Skill and build decide.
- **Small weekly brackets** (about 30 players per tier), Bronze, Silver, Gold, Diamond, Mythic. Top 5 promote,
  bottom 5 demote, the middle stays.
- **A few free tickets a day; only the best run counts.** A bad run never punishes; risky builds are worth trying.
- **A weekly featured planet plus one or two rules** (we already have MODS from Today's Mission): makes players
  level more than one hero.
- **Rank tokens and a ranked shop** with cosmetics (rank skins, thruster trails, frames) through skins.gd.
- **Score**: kills + time bonus + hull bonus for a gauntlet, or total damage on a timed boss.

### Change
1. **Fairness beyond grouping by progress.** Rudy's rule: money buys speed, never the ceiling. So: bracket by
   power band AND cap stats inside ranked (a maxed hero and a well-built mid hero end up close). Skill and build
   decide, spending does not top every bracket.
2. **Empty brackets at launch-time numbers.** Fill empty slots with AI rivals, clearly labelled as AI, scored from
   the balance simulator at that power band. Never pass bots off as real players. (Rudy to confirm.)
3. **Anti-cheat checks the run, not just the score.** The client sends seed + inputs + loadout; the server checks
   bounds, and for the top places replays the run to confirm it. A modded APK cannot take the top 5.
4. **Determinism first.** Every GAMEPLAY random number must come from the run's seed; purely visual randomness
   uses a separate generator. Test: two runs with the same seed and inputs give the same score.

### Drop
- **The live-looking 1v1 Arena duel** (an AI copy of an opponent on the other side of a portrait screen): a second
  hero, base and enemy set, a whole new mode to balance. Replace it later with a **ghost race**: play the same seed
  as a nearby-rank player and race their recorded score; their build shows on the result screen.

### Build order (when the time comes)
1. Seeded runs (determinism + its test).
2. Weekly ranked challenge offline: featured planet and rules, score formula, tickets, best run counts, rank caps.
3. Local tier ladder with labelled AI rivals (the weekly loop can be felt before any server exists).
4. Online: sign-in, leaderboard service with brackets and weekly resets, run checking with replay for top places.
5. Rewards: rank tokens, ranked shop, rank cosmetics (a Luna job), end-of-week claim moment (Rewards family).
6. Later: ghost race.

### Decisions for Rudy (later)
- Leaderboard service: PlayFab (built for game leaderboards and brackets, free to start) is the lead candidate;
  Google Play Games leaderboards are free but have no brackets. Rudy creates the account himself.
- AI rivals in brackets (labelled): yes or no.
- Rank skins / trails from Luna.

-----------------------------------------------------------------------------------------------------------------

## 2. Guilds / clans (Rudy's idea, 2026-12-03)

A complete new system for after the player base exists.

### Rudy's idea, as he described it
- Players join a guild, play and build together inside it.
- Guilds unlock things together and progress; possibly a shared guild base built together.
- Guild progression gives members **permanent stats while they are in that guild**. Leaving or switching means the
  old guild's bonuses stop and the new guild's apply.
- Guild leaders set their own rules.

### First thoughts to brainstorm
- **Guild perks vs fairness**: guild stat bonuses should count in campaign and events but be capped or switched
  off inside ranked, so ranked stays about skill and build.
- **Guild hopping**: without a rule, players would hop to the strongest guild for its perks. A cooldown after
  joining before perks apply (e.g. 24 h), and perks that grow with time in the guild, reward staying.
- **Shared guild base**: fits the base-is-a-loadout design: members contribute materials (Alloy, Cells: today
  they pile up with nothing to spend them on, REVIEW-smalls.md) to guild buildings that give the guild perks.
  This could be the long-wanted late sink for Alloy and Cells.
- **What guilds do together**: a weekly guild boss with shared damage (everyone's best runs add up), guild quests,
  guild tournaments against other guilds later.
- **Leader tools**: join rules (open, approval, minimum stage), roles (leader, officers, members), kick, a short
  guild message. Chat needs moderation (reporting, word filter): it is a real cost and a store-policy matter.
- **Server needs**: the same backend as ranked (accounts, storage, weekly jobs), so ranked first, guilds after.

### Open questions
- Guild size cap (20? 30? 50?).
- Chat at all, or only preset messages and emotes at first (much cheaper and safer)?
- Guild cosmetics (banners, base colours) as a Luna job.

-----------------------------------------------------------------------------------------------------------------

## 3. Brainstorm notes (add below)
