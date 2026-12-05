# The look ladder and Look Shards (2026-12-05)

Settled by Luna and Claude, Rudy said "Yes, go" to the order (SETTLED-2026-12-05.md "After the research" item 4;
RESEARCH-ROSTER-SKINS-ENEMIES.md idea 8). Built in skins.gd, the Looks drawer (gear.gd), the Store's Looks tab.

## The rule
**Looks never change numbers.** No stats, no talents, same shot size. The drawer and the Store's Looks tab say it in
one line. Smoke checks it: wearing Ceremonial, Neon Runner, Arcade or Veteran leaves the hero's whole fight sheet
(damage, health, speed, everything in Heroes.stats) and his power exactly equal, and no look entry can hold a stat.

## The ladder (shown in the Looks drawer)
A row of four rungs under the picked look, then his looks grouped by rung. A rung is lit gold when he has a look of
it, white when one is painted for him, dim with "Soon" when none is painted yet. A tap says how the rung is had.
Rungs only order the looks: none is a gate for the next.

| Rung | What | Today |
|---|---|---|
| 1 Colourway | his Basic and Five-star looks and their recolours (Veteran ...) | in |
| 2 Galactic | the earned space-armour look, `heroes/<id>/skins/galactic/` | **no art yet**: the rung says "Soon". The day Luna's files land, the tile appears by itself, locked, "Hero quests"; the drawer says "Galactic · earned on hero quests". Earned like Veteran: his the day his hero quest ladder is done. Never sold. |
| 3 Effects | a look with its own shot colour and trail, same shape and size | **hook only**: a THEMED or LINES entry with `"shot": Color` sits on this rung, costs `FX_PRICE` / `SHARD_FX`, and tints his shots in the fight (`Shots.set_tint`, called in battle.gd `_hk_setup`). Colour only; Luna's painted shot pictures keep their colours. No look carries one yet. |
| 4 Themed | themed skins and theme lines (Ceremonial, Neon Runner ...) | in |

## Look Shards
A currency earned in play. It buys **a look you choose, at a fixed price shown on it**. Never a random skin draw:
no pod, spin, beacon or sale gives a look or Look Shards (smoke checks the code of each, and the old "Rare pod
find" source is gone from skins.gd).

Prices (dials in skins.gd; looks keep their crystal prices, with the real-money price beside them while crystals are
sold, Fair.money_text):

| Look | Look Shards | Crystals |
|---|---|---|
| Colourway | 100 (`SHARD_CW`) | 120 |
| Themed skin | 250 (`SHARD_SKIN`) | 300 |
| Effects look (none yet) | 300 (`SHARD_FX`) | 400 (`FX_PRICE`) |
| Galactic, Veteran, Five-star | not sold: earned | |

Where they come from (three existing places, modest; dials):

| Source | How much | Why this one |
|---|---|---|
| **Patrol** | about 3 a full day (`SHARD_PATROL_DAY`), 2 a Fuel fill | Every player has it from stage 1 and checks it daily: a slow, steady trickle that rewards coming back, not grinding. It rides the existing store, limits and Research bonus. |
| **Weekly Event track** | +10 at 100 points, +15 at 280 | A weekly goal for players past stage 18. Those two steps paid one thing each, so the extra fits their cells. (First tried on the Week track chests: their reward line was already full and three items overlapped, so it moved here.) |
| **Hero quests** | +10 at step 8, +20 at step 10 (30 a hero, once) | Looks belong to heroes: finishing a hero's ladder points at his looks (Veteran and Galactic come from the same ladder). 12 heroes = 360 over a lifetime. |

Pace (my estimate, not measured): an active player gets about 25-45 a week (Patrol 21-35 + event 0-25), plus the
quest bursts. A colourway in about 2-3 weeks, a themed skin in 6-8. Crystals stay the quick way.

The Fuel fill costs Fuel, and Fuel can be topped up with crystals, so crystals reach Look Shards indirectly (at most
4 a day, two fills). Kept: it is small, and the shards still buy only a chosen look.

## In the drawer
- Under the picture: the look's name. Then the ladder row. Then "Looks never change numbers." and his Look Shards
  (a tap opens "where to find it").
- A look for sale shows two buttons: the **gold** one pays with Look Shards when he has enough, else crystals (with
  "≈ $" while crystals are sold); the **dark** one below pays the other way. Short of shards it reads "120 / 250", so
  he sees how close he is.
- The Store's Looks tab: the same line and shard count on top; each tile shows the crystal price and "or 250" in
  Look Shards. A tile still opens the drawer (no stray tap spends anything).
- Look Shards stay out of the Forge's material lists (they are not Forge stock).

## Event looks
No look is event-only today. `SOURCE_TEXT["event"]` and `EVENT_NOTE` ("Event look · returns later") are ready: a look
whose source is "event" says it in the drawer.

## Old saves
Nothing in the save changes shape: owned and worn looks stay as they are (smoke checks one). Look Shards are a new
material, 0 on an old save.

## The icon (for Luna)
**In since the review (2026-12-05):** Luna's `icons/look_shard.png` landed on main (cut by tools/cut_beacon_icons.gd)
and is picked up by Materials "pic"; the star token is only the fallback now. Smoke checks the real icon is used.
The brief as it was written:
- One icon, `look_shard.png`, same size and style as `mat_suitpatch.png` / `mat_herocore.png` (a single object,
  centred, plain black background, nothing else in the picture).
- What: a small faceted shard of prism glass with a soft rainbow sheen inside, pink-violet leaning (the colour
  `Color(1.0, 0.55, 0.85)` in the code), one bright edge. It is about LOOKS (colour, style), so it should feel like
  a shard of a mirror or a stained-glass sliver, not a crystal (the crystal currency is blue-violet and must not be
  confused), and not a hero shard (`mat_shard.png`).
- Readable at 16 px (it sits beside numbers on buttons and chips).
- It is picked up by itself: drop it in `icons/` and run `--headless --import`.

## Checked
- SMOKE OK, with `_check_look_ladder`: looks never change a number (stats + power equal after each swap; no stat
  keys in look tables); the shot tint is colour only, only for his shot key, clears; four rungs, each look on its
  rung, Galactic only with its art and never sold, tied to the hero quest ladder; fixed prices both ways, every Store
  look has both; shard buys refused when short (nothing taken), paid once, a colourway needs its look, an earned look
  cannot be bought; Patrol pays 3 a full day, the event and quests pay, a reward grants them, they have sources, an
  icon and a reward colour; no random draw path; an old save keeps its looks.
- Captures (480x960, `captures_review/lookladder/`): the drawer short of shards (gold = crystals with "≈ $3.00",
  dark = "120 / 250"), the drawer with enough shards on a colourway (gold = "BUY 100" shards, dark = crystals), the
  Store's Looks tab, the hero quest step 10 card (four reward chips fit), the Weekly Event track.

## Not checked
- On a phone. Patrol's sheet with a Look Shard chip after a collect (the chips row is generic). The drawer with a
  Galactic or Effects look (none exists). The pace by play. Rudy's open question 6 (Look Shards free, or crystals
  only) is answered here as "free, from play, beside crystals": easy to change (remove the shard buttons).

## Review (2026-12-05, branch review-looks)
Hunted: a look changing a number, shards paid twice or below zero, hidden or moving prices, a random skin path,
crystals spent without asking, old saves losing looks, a cramped drawer, a weakened smoke.
- **Fixed: a crystal buy in the Looks drawer was one tap** (120-400 crystals). The Store's rule (store.gd
  CONFIRM_FROM) is that a big crystal spend asks once. The drawer now has two price buttons and the gold one pays
  shards or crystals by the balance, so a tap meant for shards could spend crystals. Now a crystal buy of 100 or
  more asks once ("Buy Neon Runner?", "300 crystals ≈ $3.00", Buy / Cancel). A shard buy does not ask (earned
  currency, price on the button). gear.gd `_looks_buy`, `_looks_ask`, `LOOK_CONFIRM_FROM`.
- **Fixed: stale icon note.** Luna's icon is in (main); materials.gd and this file no longer call it a stand-in.
- Smoke added: a crystal buy takes no shards and a shard buy no crystals; a look bought with shards is not charged
  crystals again; the drawer's crystal buy still asks, from at most the cheapest price; the real icon is used.
- Checked, fine: no stat key in any look; a shard buy refuses when short and Materials.add clamps at 0; quest and
  track steps pay once, Patrol keeps its fractions; prices are constants, shown on both buttons and the Store tiles;
  no pod, spin, beacon, deal or monthly path gives a look; old saves keep owned and worn looks; the drawer capture
  reads clearly (ladder row, rule line, wallet, two buttons pinned at the foot).
- Notes, latent (no look has a shot tint yet): the tint is keyed by the shot key, which for a hero whose kit is not
  built is his ELEMENT, so anything else drawn with that key would take it too; and the tint stays set after a fight
  until the next one starts (Home's background fight keeps the last fight's tint). Patrol's Research bonus also
  raises shard income a little.
