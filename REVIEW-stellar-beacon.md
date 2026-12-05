# The Stellar Beacon (5 Dec 2026)

Step 3 of SETTLED-2026-12-05.md, "After the research". Steps 1 and 2 (the fair-play pack and the beacon bundle) came first, as agreed.
Every Recruit rule is unchanged.

## What it is
- A second, better beacon. It gives only hero shards, like the Recruit Beacon.
- **The odds (balance dials, beacons.gd STELLAR):**

  | Rarity | Stellar | Recruit |
  |---|---|---|
  | Common | none | 42% (8 shards) |
  | Uncommon | 40% (8 shards) | 30% (6) |
  | Rare | 40% (8) | 22% (6) |
  | Epic | 16% (8) | 5% (5) |
  | Legendary | 4% (10) | 1% (5) |

  - **Open 10:** ten opens plus a bonus result that is always Epic or better (Epic 85%, Legendary 15%, 12 shards).
- **Its own luck counter:** a Legendary result (25 shards) every 40 Stellar opens. Like the Recruit counter, the whole result goes to
  your wanted hero when he is Legendary. The two counters never touch each other.
- **Same rules as Recruit:** the wanted hero, the featured hero, "heroes you lack first" for Uncommon results. You get 1 Mark for
  every beacon opened.
- **The hard rule (no hero is ever Stellar-only):** Stellar only changes the odds between heroes the Recruit Beacon already gives.
  Every hero stays in Recruit's odds, the luck counter and the Marks shop.
  - Smoke checks this three ways (Beacons.stellar_only, the odds shown, the shop).
  - The Stellar odds tab says it in a line: "Every hero also comes from Recruit Beacons and Marks."

**Why these numbers**, counting shard value at the Marks shop's prices:
- A Stellar open is worth about 1.7 times a Recruit open: about 7.0 against 4.1, luck counter included.
- It costs 2.4 times as much: 120 crystals against 50.
- What you pay for is rarity:
  - Epic or better comes 20% of the time (Recruit: 6%);
  - Legendary shards come about 1.0 an open (Recruit: about 0.3);
  - so a Legendary shard costs about 117 crystals instead of about 167.
- It is better for the chase, and no faster than Marks for everything else.

## Where it comes from (earned: "a few a month")
- **Quests > Week, the last chest (10 goals done):** 1 Stellar Beacon + 10 crystals. It takes the Epic Keycard's place.
  - Both are worth 120 crystals, so the week's value is unchanged. Smoke's "week: the total holds" passes as before.
  - About 4 a month for a player who finishes every week.
- **Expeditions 2, 6 and 10, first clear:** 1 each (Beacons.STELLAR_EXP), so 3 over the ladder.
- **Not used, and why:**
  - The Weekly Event top tier already pays a tagged beacon. Adding Stellar there too would double the rate to about 8 a month.
  - Trophies and career pay no beacons today.
  - Heat already pays Recruit beacons and an Epic tag.
- **Sold for crystals on the Platform:** 120 for one, 1080 for ten.
  - Limits: 3 singles and 1 open-10 a day, separate from Recruit's limits.
  - The question before buying names the price and the real-money line (Fair.suffix). The ≈ $ line under the buttons shows once
    crystals are really sold.
- **Belgium:** crystals cannot open a Stellar there, either. An earned one still opens. "Where to find it" offers no crystal line.

## The Platform: two doors
- **The doors:** under the title, two tabs, **Recruit** and **Stellar**. Each shows its beacon's picture and how many you hold.
  - The open door is lit in its colour: Recruit cyan, Stellar gold.
  - The foot below acts on the open door: its luck line, its beacons held, its OPEN / OPEN 10 and their prices.
- **The tagged beacons** (Epic and Legendary tags) are Recruit Beacons. Their chip is now inside the Recruit door, not a third thing
  beside the two. The stage-20 guarantee also stays in the Recruit door.
- **The Stellar door lights the platform violet,** with a thin gold line in the ring (light drawn over Luna's picture; nothing
  repainted).
- The page opens on the Stellar door when you hold only Stellar beacons, or when "where to find it" sends you there.
- **The reveal of a Stellar open:**
  - the charge is violet and the beam pale gold (gold-violet);
  - the card backs have a gold edge;
  - then exactly the same card ceremonies: Common/Uncommon flip, Rare shine, Epic pop, Legendary full show, the bonus card pops.
- The doors hide while the reveal and the finished row show, and come back with Done.
- **Odds sheet:** a Recruit tab and a Stellar tab at the top, opening on the door you were on. The Stellar tab shows:
  - its one-open odds per rarity and per hero;
  - the open-10 bonus;
  - its own luck rule;
  - the "every hero also comes from" line.
- **Pull history:** every entry records its door ("d"), and its line reads "Recruit", "Recruit · Epic tag" or "Stellar".
  Entries from before the doors read their door from the beacon kind.
- **Icon:** Luna's Stellar Beacon (art_src/beacons/stellar_beacon.png, a dark tower with gold trim and a violet star orb). It is
  cut to icons/stellar_beacon.png by tools/cut_beacons.gd (`CUT_ONLY=stellar` cuts only that one). No stand-in was needed.

## Checked
- **SMOKE OK, with new checks** (_check_stellar, _check_stellar_page):
  - every odds table sums to 100, and the per-hero odds shown sum to 100;
  - Stellar has no Common, more Epic and Legendary, and its bonus is always Epic or better;
  - no Stellar-only hero (three saves);
  - its own luck counter: the 40th open pays the wanted Ember, and the Recruit counter does not move (both ways);
  - Marks: 1 for every open, 10 for an open-10;
  - its price and day limits are separate from Recruit's; not enough crystals;
  - Belgium: crystals are refused, earned ones open, no crystal source line;
  - the history records the door, and old entries still read right;
  - the Week chest and the Expedition 2/6/10 prizes;
  - the material, its icon and its sources (the crystal line opens the Stellar door).
- **On the page:**
  - two doors, Recruit first;
  - the Recruit door holds the Epic-tag chip;
  - the Stellar door shows its own luck line, no tags, OPEN plus OPEN 10 for 1080, one gold button and the violet light;
  - the odds sheet opens on Stellar with its rules, and the Recruit tab refills in place;
  - a real Stellar open moves the right counter, gives a Mark and is written in the history;
  - the doors wait while the row shows and come back with Done;
  - Belgium on the Stellar door.
- **Captures (480x960)** in captures_review/stellar/:
  - platform_recruit.png
  - platform_stellar.png
  - odds_stellar.png
  - odds_stellar_rules.png (scrolled)
  - reveal_stellar_charge.png (the violet charge and gold beam)

## Not checked
- **Not checked on a phone.** The long modes check (modes_check.gd) was not run.
- **A full Stellar Legendary reveal was not captured.** It uses the existing Legendary show; only the opening charge is new.
- **Luna's dome:** her platform's dome is painted cyan, so on the Stellar door it reads mostly white-cyan with a violet halo; the
  ring is clearly violet-gold.
  - If Rudy wants the Stellar door to feel like a different place, Luna could paint a Stellar variant of the platform (or only its
    dome and ring as a light layer). This is a brief to write, not code.
- **Home and the Store link:** fixed in the review below.

## Review (5 Dec 2026, second look)
Hunted: odds, a Stellar-only hero, crystals spent without asking, Belgium, the two luck counters, Marks, the Week's value,
old saves, smoke, crowded screens. The rules hold: every table sums to 100, no hero is Stellar-only, the counters never
touch each other, a Mark an open, every crystal open asks first, Belgium blocks crystal opens (the foot, the "again"
button and Sources), the Week chest swaps two things both worth 120 crystals. Fixed:
- **Home's beacon** now hums for the fuller of the two luck counters (beacon_prop.gd), so a Stellar Legendary near shows.
- **The Store link** reads "Beacons · N" (store.gd): N counts Stellar beacons too.
- **Smoke:** an old save with no Stellar keys reads clean; Home's hum for the Stellar counter; the Store link's words.
Left as they are: the page title stays RECRUIT over both doors (it names what you do: recruit heroes). The Week track
no longer pays an Epic Keycard (one fewer a week): a question for Rudy below.

## Questions for Rudy
- **The odds:** 40 / 40 / 16 / 4 with no Common, and a Legendary every 40 Stellar opens. Is that right? (Dials.)
- **The price:** 120 crystals (1080 for ten), 3 singles and 1 open-10 a day?
- **The Week's last chest:** a Stellar Beacon in place of the Epic Keycard (same value). Or keep the key too, and the week grows by
  120?
- **One more source:** should the Weekly Event's top tier also give one now and then (every 4th week already gives a Legendary tag)?
