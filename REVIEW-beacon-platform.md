# The Recruit Beacon gets its own place (5 Dec 2026)

Decided by Rudy and Luna (IDEAS-EXPEDITION-BEACON.md section 2): beacons are core to the game, not a Store item.
They now have a screen of their own, the **Beacon Platform**, reached from a living beacon on Home.

## What changed, in plain English

**Luna's two new pictures are in the game** (`tools/cut_beacon_stage.gd`, run it again if she repaints them):
- `art_src/beacons/beacon_platform.png` -> `backdrops/beacon_platform.webp` (960 x 1440, the page background).
- `art_src/beacons/beacon_beam.png` -> `fx/beacon_beam.png` (white light with see-through black, tinted in code:
  cyan-white for an open, violet for an Epic, gold for a Legendary).

**1. The beacon on Home** (`beacon_prop.gd`, placed by `hub.gd _beacon_button`)
- Luna's beacon stands bottom-left, low beside PLAY, opposite the pods (top right). It covers no button and not the hero.
- It is alive: the dome breathes slowly, a soft glow lies on the ground under it, and the dome glows more as the luck
  counter fills. From 90 of 100 opens it hums: a quicker pulse and rings of light rising off the dome.
- A small badge shows the beacons held; the house red dot shows while a beacon can be opened; the word RECRUIT under it.
- It shows after the first mini-boss (stage 5), or as soon as a beacon is held. A tap opens the Beacon Platform.

**2. The Beacon Platform** (`beacon_page.gd` + `beacon_page.tscn`)
- Luna's platform fills the screen. Top: Back, RECRUIT, crystals. Bottom: the wanted hero (left), "Legendary in 37"
  and an Odds button (right), the beacons held, OPEN and OPEN 10, a tagged beacon's own OPEN, the stage-20 guarantee line.
- The gold button is the best open you can do (OPEN 10 when 10 are held, else OPEN, else what crystals can buy).
- Crystals keep today's prices (50 / 450) and daily limits (10 / 2), and always ask before spending.
- The odds drawer (with the wanted hero picker) moved here from the Store unchanged: odds are always one tap away.
- Back returns where you came from (Home, the Store, or the hero you were looking at).

**3. The reveal** (the settled rules; REPLACED the same evening by a cards-only reveal with no hero figure, and the
tagged OPEN became a small chip: see REVIEW-beacon-cards.md)
- ONE charge on the disc (light gathers, the ring brightens, about 1 s) and ONE cyan beam for the whole open.
- The results land as cards, flipping in fast left to right. Open 10: rows of five, the bonus card last on its own row.
- Common and Uncommon just flip in. Rare: a short flash. Epic: the line pauses, the card comes forward and grows over a
  violet beam for about 1 s (or a tap). The open-10's bonus card ALWAYS gets that pop, whatever its rarity.
- Legendary: the row dims; on the disc a charge, a GOLD beam, the hero's own pose rising as a white silhouette that
  fills with his colours, a burst ring, then his card; then the row finishes.
- A hero who joined with this open lands first and wears a quiet NEW tag; he keeps the NEW dot in the roster until
  you visit him (that already worked). Every card shows the hero's face, the shards it brought and his shard bar filling.
- A tap skips the animation that runs; "Skip all" (open 10) jumps to the finished row; a skipped Legendary still shows
  his card for a beat. With Android's "Remove animations" the finished row shows at once.
- After the row: Done, and OPEN 10 MORE / OPEN ANOTHER when you can. A hero who joined gets his "A NEW HERO JOINS YOU"
  moment on the next tap.

**4. Quick access**: a locked hero on the Heroes page has a **Recruit** button beside Unlock (not for the gift hero,
who comes free with the first boss, and not once his shards are enough to unlock).

**5. The Store** lost its beacon bay; it keeps one small "Recruit Beacons · 24 ->" link under the pods.

**6. Rules unchanged**: odds, luck counter, wanted hero, the stage-20 guarantee, daily limits, the gift hero rule all
stay in `beacons.gd`. The only addition there: an open-10 now also says who got its bonus result (`bonus_hero`), so
the platform can show that card last. The pods keep their own opening (`chest_reveal.gd`); its beacon branch is now
unused.

## Pictures (captures_review/, 480 x 960)
- `bp_home.png` - Home with the beacon (23 held + 1 Epic-tagged, 93 of 100 opens: humming).
- `bp_platform.png` - the Beacon Platform, idle.
- `bp_epic_pop.png` - an open-10 mid-row, the Epic card popped over the violet beam.
- `bp_legend_rise.png`, `bp_legend.png`, `bp_legend_card.png` - the Legendary ceremony: white silhouette, filling with
  colour, his card.
- `bp_row.png` - a finished open-10 row with Done / OPEN 10 MORE.
- `bp_854_pair.png` - the platform and a finished row on a shorter phone (480 x 854).
- `bp_store.png` - the Store's small link. `bp_recruit.png` - Recruit on a locked hero.

What I looked at and fixed: the glow ring is drawn on Luna's painted ring (measured on the cut picture); the picture is
lifted so the disc sits above the buttons; a popped card was being shrunk back by its own landing (fixed); the row did
not dim for a Legendary while a card was still landing (fixed); the white silhouette showed full colour (shader fixed).

## Checks
- Smoke: SMOKE OK. New `_check_beacon_platform`: the ceremony by rarity and the bonus rule, the landing order, an open-10
  naming its bonus hero; Home's beacon (finger-sized, on the left, covers no button, badge, hum, dot); the page (OPEN,
  OPEN 10, one gold button, wanted, luck, Odds, guarantee, tagged OPEN, picture covers the screen, disc above the
  buttons, the odds drawer and the wanted pick refilled in place, a real open-10 to its finished row); the Store link;
  the Recruit button.
- The old Store-bay checks were moved to the platform; the "again asks before crystals" check now reads the platform.

## Not checked
- Not on a phone: the frame rate of the reveal, the look on a real screen, touch on Skip all.
- Not listened to: the sounds are the house ones (card, reveal, reveal_rare, merge, unlock), never heard together.
- The long check (modes_check.gd) was not run.
- A Legendary pose for every hero was not looked at one by one (only Ember's); all twelve have heroes/<id>/pose.png.
- Luna has not seen it. Her idea list also had a "new hero" ring and a rising silhouette glow as pictures: code draws
  the silhouette from the pose; no new picture was needed yet.

## Second look (review, 5 Dec 2026)
Checked and fine: crystal opens always ask first (dev mode opens are free, so no question there); prices, daily
limits, odds, the luck counter, the guarantee and the gift hero rule are untouched (beacons.gd only names the bonus
hero, same dice order); every reward is dealt once, in beacons.gd, before the show starts, so skipping can never
lose or double one; the ceremony rule (none / flash / pop / full, the bonus card always pops, a Legendary bonus gets
the full show); the Home beacon covers no button; the Store link and the Recruit button open the right place.
Fixed:
- "Where do I get this" still sent beacon lines to the Store's pods page; they now open the Beacon Platform.
- The top Back on the finished row skipped the "A NEW HERO JOINS YOU" moment; it now shows first (Back again leaves).
- Skip all pressed during a Legendary's ceremony gave his card no beat; it now gets the same short beat.
- After a screen size change the finished row stayed on its old places (slots were worked out after moving).
- The Wanted button's hero face did not show (a stretched icon in a button as wide as its words).
