# Reward moments: one "you got something" for the whole game (2026-11-30, branch worktree-agent-ac0e8e7c8df7d8688)

Rudy: "I want consistency all over. When you open the new pods and chests, I want consistency over
that... make them lively and more detailed... give it flavour... it should be fun." Held to DESIGN-BAR:
one focal point, few words, air, one family, calm motion.

## The three levels (the rule from now on)

| Level | When | What the player sees | The one line to call |
|---|---|---|---|
| SMALL | a routine claim: a quest, a deal, a purchase, a common spin wedge | no pop-up, never blocks: coins and crystals fly from the button to their counters, anything else pops up beside the button as a small picture "+n" and drifts away, a soft tick | `Rewards.small(self, button_or_point, reward)` (add `{"before": {"coins": c0, "crystals": x0}}` and a page with a `_wallet` counts up) |
| MEDIUM | several items or a milestone: gift day, free pack, stage bundle, season tiers, event prize, a rare spin wedge, monthly gift | one compact card in the middle: a title, the items as tiles arriving one by one with a short shine, "tap to continue"; a tap before they are all in lands them at once; on close coins and crystals fly to the counters | `Rewards.card(self, "Title", reward, {"save": d})` (also `"sub"`, `"foot"`, `"tier"`, `"pic"`, `"on_close"`) |
| BIG | opening a pod: Store x1 / x10, the Home pod, the monthly Legendary pod, a campaign star chest | the pod drops in and settles (squash, a ring of dust), the lock ring on its seam lights round while it trembles, the halves slide apart with a small shake, the core flares and Luna's burst rises, the items fly out of the core one by one as tiles; Epic and better arrive face down, tremble, flip in a burst of rays (a longer beat and a flash for Legendary); more than six items = a quick cascade with the best held for last; the tiles stay as the summary grid | `ChestReveal.show(self, tier, reward, on_close, {"save": d, "count": n, "title": "...", "badge": "star"})` |

GRANT FIRST, THEN SHOW: the tiles read "Now 12.5k" from the save after the grant.

The tile (one look at every level, `Rewards.tile`): a box in the rarity colour, the real picture (the
hero's face for shards, the keycard, the material, the weapon), the amount, its name (not on coins and
crystals: the picture says it), "Now n" = how many you hold, a bar toward the hero's next step for
shards, a gold NEW chip on a first one.

Rarity has one colour everywhere: `Rewards.rarity_col` = GearData.RARITY. A pod's tier is a rarity
(`Rewards.tier_col`): Uncommon green, Epic purple, Legendary gold. (The old reveal showed the Uncommon
pod in Rare blue.)

Timing (measured in captures at 10 frames a second):
- Before the first item leaves the core: Uncommon 1.2 s, Epic 1.4 s, Legendary 1.95 s.
- A Legendary pod with five items, two of them Legendary: about 5.3 s to the summary if you never tap.
- A TAP AT ANY MOMENT SKIPS TO THE SUMMARY; a second tap closes. Nothing forces a wait.
- The same tier opened again in one session plays 1.5 times as fast (seen: `big_e_twice_lite.png`).
- Battery saver (Perf.lite): half the rays, 6 sparks instead of 22, no shake, no shine band, 4 flying
  icons instead of up to 14. Same clarity.

Sound: only names that exist in sfx.gd (tap, coin, claim, merge, unlock, reveal). "reveal_rare" is not in
sfx.gd on main; the Legendary flip uses it by itself the day it is added (one guarded line in
chest_reveal.gd `_flip_fx`). NOBODY HAS HEARD ANY OF IT.

## The Legendary rings (the known flaw): fixed
Cause: the Legendary base picture held the two gold rings (keyed with black discs inside them) and the
closed halves carry their own ring stubs, so both showed at once. `tools/cut_pods.gd` now cuts the rings
out of the base into `icons/pod_l_rings.png` (light only, no black) and `HomeProp._draw_pod` brings them
in only as the pod opens. Seen shut and open in `big_l.png`. Only `pod_l_base.png` changed among the
existing pictures (the other cut files came out byte-identical).

## Inventory: every place a reward is given

| Place | Before | Now | Level | Same family? |
|---|---|---|---|---|
| Store pod x1 / x10 (store.gd `_chest_fx`) | full-screen reveal, lid lift, cards, wait to the end | the pod opening, x10 titled "x10" | BIG | yes |
| Home pod overlay (hub.gd `_open_home_chest`) | gold text floating up 1.2 s | the pod opening, then the overlay returns | BIG | yes |
| Monthly day-21 Legendary pod (store.gd) | reveal | the pod opening | BIG | yes |
| Campaign star chest (stage_map.gd `_claim_chest`) | bottom sheet "Chest opened" + a sentence + GOT IT | the pod opening with a gold star on the lock, titled STAR CHEST; 1st of a planet = Uncommon pod, 2nd Epic, 3rd Legendary | BIG | yes |
| Daily gift / attendance day (store.gd, two places) | gold text, 0.9 s | reward card "Daily gift" | MEDIUM | yes |
| Free packs daily / weekly / monthly (store.gd, three places) | gold text | reward card with the pack's name | MEDIUM | yes |
| Stage offer bought (store.gd) | "Bought: name" | reward card with the bundle | MEDIUM | yes |
| Monthly marks 7 and chip fallback (store.gd + monthly.gd returns "reward") | gold text | reward card "Monthly gift" | MEDIUM | yes (a chosen chip or hero still shows the old text: it is not an item list) |
| Season claim (season_page.gd) | pill toast 2.2 s; shards and materials were LEFT OUT of the text | reward card "Season rewards", everything counted (`Rewards.sum`) | MEDIUM | yes |
| Weekly event prize (modes.gd) | sound only | reward card "Event reward" | MEDIUM | yes |
| Daily Spin (spin_sheet.gd) | text under the wheel | text kept + common wedge flies to the counters; a rare wedge (5% or less) = card "Jackpot" | SMALL / MEDIUM | yes |
| Welcome back (welcome.gd) | two icon + number pairs | the same sheet, the gift as two reward tiles | (sheet) | yes |
| Crystal offers, part deals, today's deals, event store (store.gd) | "+ ..." / "Bought: ..." text | flies to the counters | SMALL | yes |
| In-fight supply crate (battle.gd `_draw_crate`) | already the Uncommon pod picture | unchanged, no new fight text | picture | yes |
| Quest claim (quests.gd 252-280) | flies + a toast | NOT TOUCHED (file being rebuilt) | SMALL | half: see below |
| Contract claim (quests.gd 331), Codex claim (374, 499), trophies | toast | NOT TOUCHED | SMALL | no |
| Patrol collect (hub.gd 1810 `_patrol_toast`) | gold text | NOT TOUCHED | MEDIUM | no |
| Expedition collect (run_map.gd ~2199) | its own page | NOT TOUCHED (not my file) | MEDIUM | no |
| End screens: daily, bounty, boss rush, horde, event points, shards, materials (battle.gd ~4322) | text lines and icon rows on the end card | NOT TOUCHED: they are part of the end card, and adding a pop-up over it would be one more thing | (in place) | acceptable |
| Research done, level up, ascend, base built, mastery (gear.gd, research_page.gd) | toast / own moment | NOT TOUCHED: upgrades, not item rewards | - | - |
| Unlock moments (moment.gd) | full screen, one picture | unchanged; it is the family's "new thing" screen, not an item reward | - | - |

### The one line for the owners of what I did not convert
- quests.gd 275-280 (quest claim): replace the three `UIKit.fly_reward` branches and the toast with
  `Rewards.small(self, b, reward, {"before": {"coins": c0, "crystals": x0}})` (it counts `_wallet` up itself).
- quests.gd 331 (contract shards): `Rewards.small(self, get_local_mouse_position(), reward)`.
- quests.gd 374 and 499 (trophy / Collection crystals): `Rewards.small(self, get_local_mouse_position(), {"crystals": got})`.
- quests.gd daily meter "All 5" prize: `Rewards.card(self, "Daily quests done", reward, {"save": d})`.
- quests.gd 171: nothing to change, `chest_closed` already IS the Uncommon pod picture (seen in a capture).
- hub.gd 1810 (Patrol collect): `Rewards.card(self, "Patrol", g, {"save": sv})` in place of `_patrol_toast`.
- run_map.gd ~2199 (Expedition collect): `Rewards.card(self, "Expedition", got, {"save": d})`.
- A pod won anywhere (a mode, a quest, the season): `ChestReveal.show(self, "e", Store.chest_open_in(d, "e", "gift"))` after `Progress.write(d)`.
- battle.gd end screen rows: `Rewards.tile(item, Vector2(78, 104), d)` for each of `Rewards.items(reward)` if the tiles are wanted there.

## Old boxes, chests and keys (the owner's note after a stage)
Looked at by capture: the win screen (no chest picture on it), the Home pod overlay, Store > Offers,
Quests daily meter, Welcome back (`after_stage_pages.png`, `welcome.png`), and all the candidate files
side by side (`old_pictures.png`).

Changed:
- Store free packs and the "weekly bundle" tile: the blue glass crates and the gold crate -> the pod of
  their worth (daily Uncommon, weekly Epic, monthly Legendary, starter Epic), one table: `Rewards.PACK_PIC`.
- Store old gift panel: `chest3d_closed.png` (the old 3D chest) -> the pod.
- Home overlay title "CHEST" -> "SUPPLY PODS".
- Expedition "Supply cache" stop (runs.gd line 48): the purple pack icon -> the pod icon.
- HomeProp no longer loads the old chest pictures at all when the pod exists (they were loaded on every
  Home visit); the old chest is a guarded stand-in only.
(The STAGE CLEARED moment and the stage offer card were already swapped on main.)

Still a box on screen, NOT changed (no pod-family picture exists; the artist should repaint):
- `icons/ic_gift.png` (a dark crate with a bow): the Offers tab, the Daily Spin tile, Welcome back "free
  spin", the Daily Challenge and Weekly event cards and their unlock moments.
- `icons/ic_pack.png` (three purple slabs with a gold band): "Spare deck" in the fight and Expedition, two
  "soon" tiles in the Store.
- `icons/gifts.png` (a wrapped present): the Gifts button on Home, a Store teaser.
- `icons/nav3/store*.png`: the nav bar's Store icon is a flat chest with a latch.
- `icons/coins_4.png`: a burlap sack of coins (reads medieval).
- `icons/chest.png` (a dark crate) is the fallback icon of two cards (Reinforced Hull, Shield Recharge).

Words still saying key / chest (not my files, one word each): deals.gd "3 Uncommon Keys" / "Epic Key",
events.gd "Uncommon Key", store.gd PACKS_FREE "2 keys", forge.gd "Patrol and chests bring more",
modes.gd 142 "Chest or message waiting". Star chests keep the word chest on purpose.

Old picture files no game code reads any more (can be left out of the build):
`icons/chest3d_closed.png`, `icons/chest3d_body.png`, `chest3d_lid.png`, `chest3d_burst.png`,
`icons/chest3d_u_body / _lid / _burst.png`, `chest3d_e_*`, `chest3d_l_*` (nine), `icons/pack_daily.png`,
`pack_weekly.png`, `pack_monthly.png`, `pack_starter.png`, `pack_stage.png`, `icons/chest.svg`,
`icons/gifts.svg`. (store.gd `_chest_fx` still has dead code after its `return` that names chest2 / HomeProp:
harmless, the store's owner can delete it.)

## Pictures for the artist (same style as the pods, plain black background)
1. `ic_gift.webp` 512 x 512: a small sealed gift capsule in the pod family (round shell, one glowing band,
   a short ribbon of light instead of a bow), replaces the crate with a bow.
2. `ic_pack.webp` 512 x 512: a stack of three flat supply cartridges held by a glowing clip, pod metal.
3. `pack_daily.webp`, `pack_weekly.webp`, `pack_monthly.webp`, `pack_starter.webp` 768 x 768: cargo
   capsules in the pod family, green / purple / gold / the starter with a pilot helmet on it (then
   `Rewards.PACK_PIC` goes back to "pack_<id>").
4. `nav3_store_*` (body, lid, latch, open; the same 1024 canvas as the other nav3 icons): the nav Store
   icon as a pod whose two halves part, in the flat navy + one accent style of the nav set.
5. `coins_4.webp` 768 x 768: the biggest coin pile in a metal canister instead of a cloth sack.
6. `pod_star_badge.webp` 256 x 256 (optional): a gold star medallion for the star chest's lock; today it is
   drawn in code (a plain gold star in a ring).
7. `gifts.webp` 512 x 512 (optional): the Home Gifts button as a gift capsule.

## Captures (captures_review/, not committed)
`big_l.png` (800), `big_u_1040.png`, `big_x10_e.png` (800), `big_x10_l_1040.png`, `star_e.png`,
`big_l_skip.png` (the tap-to-skip, over Home), `big_e_twice_lite.png` (battery saver, then the faster
repeat), `medium_800.png`, `medium_1040.png`, `medium_big.png`, `medium_big_1040.png`, `small.png`,
`welcome.png`, `after_stage_pages.png`, `old_pictures.png`.
Tool: `tools/dev/reward_capture.gd` (RW=small | card | cardbig | big:l | x10:e | star:e | welcome, plus
",skip", ",lite", ",twice").

## Not checked
- Nothing on a phone. No sound heard.
- The real button paths were not tapped by hand: the Home overlay's "Open" rows, the star chest pill, the
  season Claim button, the event Claim, the pack FREE buttons, a real spin. Each was shown through the
  capture tool with a sample reward on that page (or its `_dbg_` hook); smoke passes.
- The coins flying to the counters after a card or a pod closes (the frames end before the close).
- SMALL in the Store uses the tap position (`get_local_mouse_position`): right on a phone tap, not seen there.
- NEW is a guess from the count ("you had none before this"): a material spent down to zero and won again
  shows NEW again.
- A reward of more than 16 kinds at 480 x 800 (the tiles shrink to 72 px wide, then would overlap the pod).

## For Rudy to decide
- The packs now show pods. If the blue glass crates read fine to you as space cargo, it is one table to
  put back (`Rewards.PACK_PIC`).
- Star chests open as pods (Uncommon, Epic, Legendary by the 10 / 20 / 30 mark) with a gold star. Their
  contents did not change.
- The "PITY ITEM INSIDE" line: keep the word "pity", or call it "BONUS ITEM"?
