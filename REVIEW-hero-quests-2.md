# Hero quests, round 2: each hero's own quests, and the Store without "coming soon" (2026-12-02)

## What changed, in plain words
1. **Every hero now has quests of his own.** Before, all twelve ladders were the same (kill, win, use the
   ability...). Now steps 5 and 9 of each ladder are about what that hero does best. Same ten steps, same
   rewards; step 5 replaced "Max 3 cards", step 9 replaced "Kill 2,000 enemies".

   | Hero | His own quest | Step 5 | Step 9 |
   |---|---|---|---|
   | Rook | Fire shots | 3,000 | 15,000 |
   | Sparks | Arc (a bolt that jumps on) | 1,500 | 6,000 |
   | Frost | Slow enemies | 600 | 2,500 |
   | Hollow | Blast enemies (the one hit and each caught around it) | 2,000 | 8,000 |
   | Nyx | Land crits | 1,500 | 6,000 |
   | Ember | Burn enemies | 400 | 1,800 |
   | Orbit | Kill from far off | 200 | 900 |
   | Patch | Hit with stray bolts (Loose Screws, scrap, shrapnel) | 600 | 2,500 |
   | Tundra | Fire ice shells | 1,500 | 6,000 |
   | Inkwell | Coat enemies in ink | 700 | 3,000 |
   | Mirage | Kill with wisps | 600 | 2,500 |
   | Blaze | Kill up close | 60 | 800 |

2. **The Store shows no crystal packs and no "coming soon".** One switch, `BuildInfo.REAL_PURCHASES`
   (off). While it is off, the crystal pack tiles are not built at all (both the current page and the old
   one). Turn it on only once Google Play Billing works.

## How the goals were set (measured)
One fight per hero on stages 5 and 20 (balance_sim, SIM_KIT=auto, human pilot). His own count per kill:

| Hero | stage 5 | stage 20 |
|---|---|---|
| Rook shots | 6.6 | 4.9 (lost early) |
| Sparks arcs | 2.5 | 1.8 |
| Frost slowed | 1.0 | 0.8 |
| Hollow blast | 3.7 | 2.6 |
| Nyx crits | 2.1 | 2.1 |
| Ember burned | 0.8 | 0.5 |
| Orbit far kills | 0.4 | 0.2 |
| Patch stray hits | 1.1 | 0.8 |
| Tundra shells | 3.2 | 0.6 |
| Inkwell coated | 1.0 | 1.0 |
| Mirage wisp kills | 1.0 | 0.8 |
| Blaze close kills (280 px) | 0.07 | 0.27 (0.58 on stage 12) |

Step 5 = that rate times about 700 kills (it comes just after "Kill 500"); step 9 = times about 3,000
(where "Kill 2,000" stood). "Close" was 210 px first: Blaze got 1 close kill in 100 on stage 5, so it is
280 px now (the outer edge of Point Blank). "Far" is 360 px (Long Shot's crit range).

## How it is counted (battle.gd)
- One whole number for the fight (`_hq_n`), counted only for the hero on duty, only for his own shots (not
  the drone, not a building), at the spot where the effect already happens: `_fire` (shots, shells), the
  frost / burn lines of a hit (newly slowed / newly burning only), the crit check, the `_chain` of a bolt,
  the blast loop, `_hk_coat` (newly coated), and one small `_hq_hit` after a hit (stray bolts, far / close /
  wisp kills). No allocation; heroes whose kind does not match skip with one int compare.
- Added once at the end with the rest of the ladder (`HeroQuests.add`, "mine").
- **Try window:** `_hq_k` is 0 there, and the Try window never reaches the end-of-fight tally.
- **Resume after a crash:** the count is kept in the resume note ("hq") with the kills and put back; it is
  only added at the end, so a resumed fight counts once.
- An old save starts his own kind at zero. A hero already standing on step 5 or 9 keeps that one step's
  old quest ("Max 3 cards" / "Kill 2,000 enemies"), so a claim he had earned stays his (once per save:
  hero_q "v" = 2, that hero marked "legacy"); his own kind starts on the next one.

## Review fixes (2026-12-02)
- Blaze's own goals were out of line (300 close kills at step 5 meant about 4,300 kills at the stage-5
  rate). Now set by the same rule as the others: 60 at step 5, 800 at step 9.
- Old saves keep an earned step 5 / step 9 claim (above). Smoke checks it.
- Smoke OK, modes_check 78 of 78 after the fixes.

## Pictures (captures_review/)
- hq2_quests_frost.png: Frost on step 5, "Slow 600 enemies", 410 / 600.
- hq2_quests_orbit.png: Orbit on step 9, "Kill 900 from far off", 560 / 900.
- hq2_store_main.png, hq2_store_offers.png, hq2_store_event.png: no crystal packs, no "soon" anywhere.

## Checks
- Smoke: SMOKE OK, with new checks (every hero has his own kind with words and a picture, it sits on his
  ladder with growing goals, it counts for the hero on duty only, the Store switch follows BuildInfo).
- modes_check: MODES OK, 78 of 78 cases passed.

## Not checked
- Goals rest on ONE fight per hero on two stages; a hand player will differ (Rook's and Tundra's shot
  counts depend on how long a fight lasts; Blaze's close kills on how low he flies).
- Not played by hand; no phone.
- The Store's main page was captured at the top only; the lower part (coins, supplies) was checked by
  reading the code (the crystals header there was already behind the switch).
- store.gd still holds old page code (`_fill_offers`, `_teaser`, `_fill_exchange*`) with "coming soon"
  words; nothing calls it (the Store has three tabs: Store, Offers, Event). Left alone: outside this job.
- Patch's stray bolts need his Loose Screws card or his scrap burst; Sparks' arcs need a bolt that sparks.
  Both showed up in the measured fights, but a player who never takes those may count slowly.

## Taste questions for Rudy
- Should the hero's own steps stand out on the ladder (a small badge or his colour)? Now they look like
  any other step.
- Two own steps per hero, or three (one more in place of "Evolve a card")?
