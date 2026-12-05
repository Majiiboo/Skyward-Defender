# Cinder and Tusk fly as themselves, and are released (2026-12-05)

Luna's fight pieces for Cinder (the black salamander) and Tusk (the walrus) are cut and rigged, the same way as the
second six on 30 Nov (REVIEW-new-heroes-fight.md). In a fight each is built from his own pieces and moves like the
others: he leans into a drag and settles, the legs trail behind a move and stretch in a climb, the head turns to the
nearest bug and nods after a shot, the weapon kicks, he flinches when hit, and the ability makes him pop.

Because `heroes/<id>/fight/body.png` now exists, the release switch (heroes.gd `Heroes.released`) opened for both
with no change to heroes.gd: players can now meet them. Prism, Arc, Solstice and Berg have no fight pieces yet and
stay hidden (dev mode only), as before.

## Pictures (captures_review/wave1fight/, not in git)

- `cinder_proof.png`, `tusk_proof.png`: Luna's whole picture | the rig at rest at the same size | three moments of
  a real AUTO fight (stage 12, a crowd of tough bugs), the hero three times bigger.
- `cinder_moves.png`, `tusk_moves.png`: still, right, left, climb, back up, firing, heavy shot, hit, ability; under
  them the hero at fight size beside Frost, Ember and Tundra (resting, firing): the same size rule.
- `cinder_fit.png`, `tusk_fit.png`: the rig on grey | the rig laid half see-through over the whole picture | the whole
  picture (tools/dev/fight_fit.gd).
- `cinder_fight_2.png`, `tusk_fight_2.png`: the whole fight screen. `heroes_page_cinder.png`: the Heroes page with
  dev mode OFF: Cinder is in the roster, "Common hero · Bomber", no ART COMING chip, Recruit / Unlock buttons.

## What each one looks like now

- **Cinder** (Heavy class, Ember Mortar). Black skin with glowing spots, the collar ring, the pack with its orange
  core, two thrusters with orange flames, the left arm held out. The mortar is held UP in his raised right hand, as on
  the whole picture: the first heavy hero who does not carry the launcher on his shoulder (new kit dial `in_hand`).
  It still kicks and shoves like a heavy weapon, and his bombs leave its muzzle. His long tail sweeps out under his
  left boot and swings behind a sideways move like Mirage's and Blaze's.
- **Tusk** (Sidearm, Tusk Blaster). Brown fur, the fur ruff, the pale blue armour vest with its crystal, two ice
  thrusters with blue flames, the left arm hanging down at his side, the blaster up in the raised right hand. The small
  tail flipper between his boots sways behind a move. His armour is pale, so he takes less of the brightening every
  hero gets in a fight (`lift` 0.85, Tundra has 0.8), or the light blue burns out.

## Same size, same hit area

Head top to boot soles on his own whole picture fills the same height on screen as everyone else (Cinder 738 px of
his picture, Tusk 695). Checked side by side with Frost, Ember and Tundra in the moves pictures. The hit area lives in
battle.gd and was not touched.

## How the pieces were fitted (and what is approximate)

Luna painted each piece BIGGER than it is on the whole picture (each fills its own 1024 picture), so every piece is
scaled DOWN to its size on the whole: Cinder's body 0.47, head 0.33, arms 0.28 and 0.33, legs 0.42, tail 0.76,
mortar 0.26; Tusk's body 0.6, head 0.45, arms 0.36 and 0.4, legs 0.37, tail flipper 0.15, blaster 0.36. Each was
measured on landmarks of the whole (collar, pack core, nozzles, bracers, shoulder pads, boot soles), then laid over the
whole and moved until it sat right.

- On the whole picture both raised right arms point up and AWAY (short, foreshortened); Luna's arm pieces are painted
  long and flat. So the arm is turned a little so that its hand holds the weapon and its shoulder end hides under the
  pack. Cinder's forearm is longer than on the whole; Tusk's bracer sits a little left of where it is on the whole.
- Both heads are painted taller than on the whole (seen from above there): the collar / ruff sits where it should,
  the top of the head is a little higher.
- Cinder's tail came as a whole S. Only its lower hook shows on the whole picture (the upper curl would be under the
  body), so the cutter takes the lower half; the cut end is under his pack.
- Tusk's flame came pointing UP like a candle; it is turned over so the round end sits at the nozzle.
- The flames are shorter and wider than the long jets on the whole picture (a flame picture is drawn at one shape
  and stretches when he climbs); they start right under the nozzles.
- Cinder is keyed tightly (black on black): a few orange sparks Luna painted at the bottom of his left boot and his
  tail stay as specks.

## Released: what changed for players

- Both are now in the beacon pools, the Marks shop, the roster, the hero quests (their own ladder), the collection
  book and every hero count; their own cards enter the card book. The ART COMING chip is gone for both.
- **Full Squadron** (store achievement, achievements.gd) asked for 12. It is now `heroes_all`: "Own every hero",
  its number is `Achievements.goal()` = `Heroes.pool().size()` (14 now, growing with each release). Because that
  number grows, it is a plain unlock (not counted in steps: Google fixes the steps once an achievement is live), and
  `Achievements.earned()` keeps it for good once it was told to the store, so a player who owned 12 of 12 keeps it.
  Nothing reports achievements yet (`due()` is still the stub), so no player has it today.
- Collection book: its hero rewards are shares (a quarter, a half...), so with 14 the first is at 4 heroes. Rewards
  already taken are never taken back (a save that took all four with 12 of 12 keeps them, checked in smoke).
- Recruit Beacons: Cinder and Tusk are Commons, so a player who lacks them gets his Common results on them first (the
  "ones you lack first" rule). Before the first boss a Common result can now go to Cinder or Tusk as well as Rook;
  never to Sparks (the gift hero), as before.
- The store listing text (store_listing/LISTING.md, SCREENSHOTS.md) still says "twelve heroes": it is dated to dev436
  and was NOT changed. Rudy: update it with the next listing pass.

## Code changed

- `tools/cut_frost_fight.gd`: SETS rows for cinder and tusk (fits, tight key for Cinder, flame boxes, the tail's lower
  half), `flame_flip` (a flame turned over).
- `hero_fight.gd`: SETS entries for cinder and tusk; three small dials used only by them: `in_hand` (a heavy weapon
  in the raised hand, drawn under the arm like a rifle), a leg's own `rot` (a leg that hangs at a slant), the left
  arm's own `rot`. The other twelve are drawn exactly as before.
- `achievements.gd`: Full Squadron as above (`goal()`, `value()`, `earned()`).
- `tools/dev/smoke.gd`: the wave 1 release checks now follow the release (released = has a fight body), new checks
  that Cinder and Tusk are released, in the pools and the shop, with a quest ladder, own pieces and no ART COMING;
  the codex, beacon and roster checks count `Heroes.pool()` / `Heroes.list()` instead of twelve; Full Squadron kept
  after a release; collection rewards kept.
- `tools/dev/fight_proof.gd` (new): the proof and moves pictures.

## Checks

- SMOKE OK (0 failures).

## Not checked

- Not on a phone, not at 30 fps rest mode, not played by hand.
- `modes_check.gd` (the long check) was not run. No number of any hero changed; the pools and counts did.
- Each hero was watched in one short AUTO fight (about 10 seconds of stage 12); not a boss fight, not a whole stage.
- The Home wallpaper, the Expedition board figure and the Campaign map figure use the same pieces; they load (smoke)
  but were not looked at with Cinder or Tusk. Nor were their skins/looks (they have none yet), evolutions or the
  Weapons page showcase picture (show_heavy.png / show_sidearm.png are cut).
- Balance with the two in the pools (beacon odds for other Commons are lower now) was not measured.
- The Heroes page was seen for Cinder only (save_rich, dev mode off); the beacon, Marks shop, quests and collection
  pages with the two were checked in smoke, not looked at.

## Review (2026-12-05, second look)

- Cinder's mortar stood ON his fingertips (grip 0.85: the open claw ended where the mortar began, so it looked
  balanced on the hand, not held). Now `top_grip` heavy 0.72: the claw closes over the mortar's lower part and the
  mortar rises above the hand. Checked again with `fight_fit.gd` (rig over the whole picture).
  Luna's hand piece is painted open and her mortar is a plain straight tube (the whole has a grip and side tanks):
  if Rudy wants the exact look of the whole, that is a redo for Luna, not a code change.
- Boss shards: `Heroes.hero_for_planet_owned` walked only the twelve, so a player who owned Cinder (fire) or Tusk
  but no other hero of that element got that planet's boss shards for the hero he was flying instead. It now walks
  `Heroes.pool()` (the twelve first, so nothing changes for them; unreleased heroes still never get shards). New
  smoke check.
- `achievements.gd`: the iOS reporting note now says goal(a), not the raw "goal" (Full Squadron stores 0).
- Checked and fine: both line up with the whole (overlay), same size as Frost and Ember in the moves picture, flames
  under the nozzles, Tusk's gun in his paw; Prism, Arc, Solstice and Berg stay out of every pool; Full Squadron and
  the collection rewards are never taken back; the smoke checks were adapted, not loosened (the unreleased-hero
  checks now run on Prism).
- Open for Rudy: before the first boss a Common beacon result can now unlock Cinder or Tusk (never Sparks); the
  week's featured hero rotates through a longer list, so the current pick may change once.
