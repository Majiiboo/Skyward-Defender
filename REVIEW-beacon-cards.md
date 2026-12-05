# The Recruit Beacon reveal: cards only (5 Dec 2026, evening)

Rudy did not like the big hero figure standing on the platform. Settled with Luna: the whole reveal is CARDS on the
flat platform, with a bigger moment the rarer the card. Built in `beacon_page.gd` (the page from REVIEW-beacon-platform.md).

## Before and after

| Rarity | Before | Now |
|---|---|---|
| Common, Uncommon | flip in | flip in (unchanged) |
| Rare | flip with a white flash | flip, a soft light, then a **shine** (a slanted band of light) sweeps across the card |
| Epic, and the open-10's bonus card | landed in the row, then grew forward over a violet beam | the line pauses; the card **rises face down from the disc** to the middle in a **violet beam**, turns over, the shine sweeps across it, it holds about 1 s (or a tap), then flies to its place in the row |
| Legendary | row dims, gold beam, the hero's pose rose as a white silhouette and filled with colour, then his card | row dims, the disc **charges** (ring brightens gold), a **gold beam**; the card comes **down inside the beam face down** (its back edged in gold), turns over with a **burst ring** (fx/pack1/burst_ring.png) and **40 gold sparks**, a shine, holds **large** (2.5x, was 2.1x) for about 1.2 s (or a tap), then joins the row |

- **No hero figure any more**: the pose picture, the white-silhouette shader and HeroFeet are gone from the page (the
  shader was written inline in this page only, so nothing else lost it).
- The beams now draw ABOVE the dark tray behind the row (they were dimmed by it before); the burst ring and sparks draw
  over the cards, so they fly off the Legendary card instead of hiding behind it.
- Skip (tap) and **Skip all** work as before. A skipped Legendary still shows his card large in gold light for a beat.
  Android "Remove animations": the finished row at once (unchanged). NEW tag, shard bars, rows of five with the bonus
  card last: unchanged.
- **The tagged beacon** (Epic or Legendary tag): was a third wide button "OPEN Epic x1" under OPEN / OPEN 10. Now a
  small chip beside "22 held": the beacon picture with a small diamond tag of its rarity colour, reading
  **"Epic Beacon · Open"** ("Epic Beacon x2 · Open" when two are held). 44 px tall (finger-sized), about 165 px wide.

## Timings (seconds)
- Epic: pause 0.12, rise 0.38, turn 0.24, shine 0.55 inside a 0.95 hold, back to the row 0.22 (about 1.9 in all).
- Legendary: dim 0.25, charge 0.7, descend 0.8, turn 0.26 (burst ring 0.7, sparks 0.6-1.2 s each) in a 0.5 step, hold
  1.2, back 0.26 (about 3.5 in all).

## Pictures looked at (captures_review/, 480 x 960)
- `bc_platform.png`: the platform with the new chip beside the beacons held. Reads as a separate, smaller thing.
- `bc_epic_pop.png`: an Epic in the middle over the violet beam, the shine crossing it.
- `bc_legend_descend.png`: the Legendary card coming down face down in the gold beam, row dimmed.
- `bc_legend_flip.png`: just turned over, large, gold sparks flying off it.
- `bc_row.png`: the finished open-10 row (Legendary card with its gold edge in the top row, bonus card last).

Fixed after looking: in the first Legendary capture the burst ring and sparks were invisible (drawn under the large
card, and the sparks started inside it). They now start on the card's edge, fly faster, and draw over the cards.

## Checks
- SMOKE OK. New `_check_beacon_cards_only`: no pose / silhouette shader in the page; the shine band stays inside the card
  and is off it at both ends; the tag chip is its own chip beside the beacons held, smaller than OPEN, still 44 px tall,
  with its icon and the words "Epic Beacon ... Open"; and the whole open-10 show PLAYED (sped up x6, headless): the Epic
  rose face down below the middle, turned over in the middle at 2x size over a violet beam; the Legendary dimmed the
  row, came down face down above the middle in a gold beam, turned over at 2.5x, the burst ring and sparks ran; at the
  end every card is face up on its slot, no shine left, no sparks, Done shows.
- The earlier checks (ceremony by rarity, bonus rule, landing order, real open-10, Back, resize) still pass.

## Not checked
- Not on a phone: frame rate of 40 sparks plus the beams, how the shine looks on a real screen, touch on the chip.
- Not listened to: same house sounds as before (card, reveal_rare, upgrade, merge, unlock).
- The 854-tall phone layout was not captured again (the bottom zone is now shorter, since the chip shares the held line).
- Luna has not seen it. The tag on the chip's icon is a small diamond drawn by code on her beacon picture; if she wants a
  painted tag (one per rarity), that would replace it.
- The long check (modes_check.gd) was not run.
