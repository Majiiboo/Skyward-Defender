# The small open items (3 December 2026)

CLAUDE.md "Known open" item 5 listed three small things. Two of them were already done on 2 December
(REVIEW-materials.md) and CLAUDE.md was not updated. This is what I found, the one thing I fixed,
and what is left for you.

## 1. The Store button of the bottom bar: seen at last

I took pictures of Home and of every tab with What's New and the other pop-ups cleared away
(`tools/dev/nav_capture.gd`, a well-stocked test save, a 480 x 960 window).

- On Home the Store button sits at the left of the bar with its red dot. Luna's picture there is a
  treasure chest. It reads well and matches the other four.
- With the Store open the chest sits in the round socket, lit, with STORE in cyan under it. The red dot
  sits on the socket's edge. Nothing is cut off and nothing overlaps.
- The glide from Store to Quests (six frames) runs smoothly with no jumps.

Nothing to fix here.

## 2. Pilot levels past 60: already open, one small fix

The cap at level 60 was removed on 2 December (REVIEW-materials.md). The pilot level now goes on
climbing on the same curve. `PILOT_MAX` (999) in `turrets.gd` only keeps the sums safe, and smoke already checks it.
Nothing dead is left to remove. The levels a pilot needs to open anything are all at 60 or below.

That review said nobody had looked at Home at level 100 or more. I looked, using a test save at level 120:

- **Fixed:** the level badge on the ring around your face (top left of Home) is a small circle. At
  three digits ("120") the number ran over its edge. The circle is now a little bigger and the
  number one size smaller once the level reaches 100. Levels 1 to 99 look exactly as before
  (before and after pictures were compared).
- The profile pop-up at level 120 is fine: "Level 120", the XP bar, "8400 / 17.8k XP to level 121".
  (The game writes numbers under 10,000 in full and bigger ones as "k". This is the same everywhere.)

## 3. Alloy and Cells piling up: I added nothing (any new use changes the balance)

Where they go today:

| Use | Alloy | Cells |
|---|---|---|
| Weapon and drone levels from 10 up (`parts.gd`) | yes | yes |
| Buildings and drone models (`drone_data.gd`) | yes | yes |
| Research Lab levels 2-5 (added 2 Dec, about 38,800 Alloy in all) | yes | yes |
| Forge: Scrap Barrel, Rotor, Coil and other materials | yes | some |
| Forge: Hero Shards (300 Alloy + 30 Cells + 6,000 coins for 5 shards) | yes | yes |
| Crafting essence (10 Cells + 2 Cores) | no | yes |

I looked for a use that was already planned but never connected. There is none. The old turret prices in
`turrets.gd` ask for Alloy, but turrets were dropped and nothing can be bought with them any more. Every
other idea gives something back (coins, shards or power), and that changes the pace. So this is a
proposal only:

- **(a) Scrap exchange in the Forge** (from REVIEW-materials.md): 250 Alloy + 25 Cells for 250 coins, at
  most four a day. That is at most one fight's coins a day.
- **(b) Hero Shards without the coins:** take the 6,000 coins off that Forge recipe. Players who play a
  lot would turn their pile into shards. Heroes would climb faster after stage 60.
- **(c) A small fix that changes no balance numbers, but is still your call:** Today's Deals can offer
  "30 Alloy" for 750 coins and "8 Plasma Cells" for 600 coins, even to a player holding 40,000 Alloy.
  These two deals could be skipped for a player who already has plenty (for example over 5,000 Alloy),
  and another deal shown instead. I did not build this: deals are the same for everyone on a given day,
  by design.

My pick: (a). Coins stay the brake and the piles get a use every day. But this needs your OK, because it
changes the pace a little.

## Not checked

- On a phone. These are headless pictures in a 480 x 960 window.
- The long check (`modes_check.gd`). Only the drawing of the level badge changed.
- Levels of 1,000 and up cannot happen (the cap is 999).

Checked: smoke, SMOKE OK (0 failures).
