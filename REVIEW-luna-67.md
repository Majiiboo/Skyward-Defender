# Luna's 67 pictures of 2026-11-30: what is in, where it shows, what she should redo

Branch: `worktree-agent-a90cc8bf05f5ce2be`, four commits (one per brief). No gameplay number changed.
Pictures of every step: `captures_review/luna67/` (`src_*` = her pictures as delivered, `*_cut_*` = after
cutting, on grey so holes and fringes show, `g1..g4_before_*` / `g1..g4_after_*` = the game).

**The count.** 67 files in Downloads, 64 different pictures: `gizmo_turn_front (1).webp`,
`orbit_turn_front (1).webp` and `orbit_turn_right (1).webp` are byte-for-byte the SAME file as the one
without "(1)" (checked with a file compare), so they are not second tries: one of each is filed, no `_alt`.
Nothing in Downloads was moved or deleted.

**In the game: 59 of 64. Filed but waiting: 5** (4 turn pictures that are off the brief, and
`coins_4`, which is in but has no offer that shows it). One picture is used mirrored (`blaze_evolved`).

Cutters: `tools/cut_luna67.gd` (new: groups 1, 2, 3; `ONLY=1|2|3`), `tools/cut_nav3.gd` (the Store icon),
`tools/cut_heroes.gd` (group 4). Sources are in `art_src/labquest/`, `art_src/boxes3/`, `art_src/nav3/`,
`art_src/special/`, `art_src/heroes/<id>/`.

---

## 1. Lab and quest icons (17 of 17 in)

| Picture | Where it shows now | Replaced |
|---|---|---|
| `ic_lab` | The Lab button on Home, the empty bench on the Lab page | a copper coil |
| `lab_shield_cells`, `lab_hull_alloy`, `lab_ammunition`, `lab_field_medic`, `lab_optics`, `lab_drone_ai`, `lab_power_grid`, `lab_salvage` | Each research project: its tile, the "what your lab gives now" strip, its sheet, the running ring | small stat icons blown up |
| `q_stage` | "Clear n stages", best stage, planet tasks | crossed swords |
| `q_clock` | Time tasks, and the "New tasks in ..." clock on Daily | the Daily tab icon |
| `q_star` | "Earn stars" tasks | a star-map node |
| `q_perfect` | "Take no damage" tasks | the defence icon |
| `q_xp` | The pilot XP reward chip on Quests (wings + number, the word "XP" is gone), "Pilot level n" tasks | the word "XP" |
| `trophy_bronze`, `trophy_silver`, `trophy_gold` | Every trophy on the Trophies tab and its sheet: her frame, the picture of what it counts in the empty middle. No medal yet = the bronze frame as a dark shape | a drawn ring |

- The three frames are cut with ONE box, so the middle sits in the same place (measured: centre 49.8% / 55.4%,
  radius 25.4% of the frame, identical for all three). The black middle and the black seen through the
  flask's clamp are keyed away.
- The middle is about half the medal wide, so the picture inside a trophy tile is small (about 28 px). It reads
  for the lit ones; say if you want the tiles bigger.
- **A bug found on the way and fixed:** the Daily tab's BONUS tile stopped the page from building (its reward
  is now a Keycard, which had no picture in that list: the tile and everything after it was missing, with a
  script error). It shows the Keycard now.

## 2. The last boxes (13 of 14 showing)

| Picture | Where it shows now |
|---|---|
| `ic_gift` (cyan gift capsule) | Store: the Offers tab icon, Daily Spin tile, code sheet, deals without a picture; Welcome back; unlock moments |
| `gifts` (gold gift capsule) | The Gifts button on Home |
| `ic_pack` (three cartridges) | The Collection tab of Quests, "Spare deck" in the fight and Expedition, Store fallbacks |
| `ic_kills` (bug in a cross-hair) | The end card of a fight: the third tile was the word KILLS, now a picture and the number |
| `pack_daily`, `pack_weekly`, `pack_monthly`, `pack_starter` | The Store's offer tiles (`Rewards.PACK_PIC` no longer sends them to a pod picture; the stage bundle keeps the Epic pod, no picture was asked for it) |
| `coins_4` | **Cut and in, but nothing shows it**: the Store uses pile 4 for a coin offer of 10,000 or more and the biggest today is 2,000 |
| `nav3_store`, `_left`, `_right`, `_core`, `_open` | The Store tab of the bottom bar |

- **The Store tab** (`nav_icon.gd`): a closed tab is the shut pod in grey. Tapped: it hops, the two halves
  slide apart as far as on her open picture (measured: 70 px of 1024 each), the core shows, her open picture
  fades in over them for its three rays, sparks fly, then the halves close to a small gap and STAY a little
  apart while the Store is open, the core glowing through the seam. Every few seconds the gap breathes.
  Her left + right laid over her core match her whole picture to the pixel.
- The old pictures are kept: `art_src/icons2/old/ic_gift_old.webp`, `ic_pack_old.webp`,
  `art_src/store2/<name>_old.webp` (five), `art_src/nav3/nav3_store_old.png`, `nav3_store_open_old.png`.
- The black shells (gold gift, weekly, monthly, the coin canister) are nearly as dark as the background: cut
  with a low key, checked on grey, no holes.
- Not touched, as told: `chest_reveal.gd`, `home_prop.gd`, the pod pictures. In `rewards.gd` only the one
  `PACK_PIC` line.

## 3. Specialty weapons of the six new heroes (9 of 9 in the fight)

| Picture | What it is in the fight now |
|---|---|
| `spec_moon` | The owl's Satellite: her moon circles him (solid), the shot line as before |
| `spec_mine` | The raccoon's Magnet Mine, tossed onto the bugs, turning slowly (solid, drawn over the bugs) |
| `spec_mine_pull` | Its pull: her green spiral, as wide as the pull reaches, spinning faster as the mine runs down |
| `spec_icewall` | The bear's Ice Wall in front of the base |
| `spec_tentacle` | The octopus's Tentacle: her coiled ring round the held bug, sized to the bug, over it |
| `spec_foxfire` | The fox's Fox Ring: six of her flames circling, heads first |
| `spec_flare` | The lion's Solar Flare: her ring of fire grown from small to its reach, fading |
| `spec_wisp` | The fox's ordinary shots (pistol): her wisp, head at the bullet, tail behind |
| `spec_bolts` | The raccoon's ordinary shots: nut, screw, washer and gear, tumbling |

- **The ice wall is set three times side by side.** Her picture is about three times as wide as it is high; one
  copy across the whole sky would stand 160 px tall and hide the bugs in front of the base. Three copies are
  57 px tall. Nothing is squashed. Say if you would rather have one tall wall.
- The tentacle's body is as black as the background it was painted on. A special cut keeps the body and
  removes only the empty middle; checked on grey.
- The moon had a glow of the hero's colour drawn over it that washed it out to cream; that glow is off when
  her picture is there.
- The raccoon's junk is drawn on the light layer like every shot, a little lifted: it reads as brass. Dark
  parts of a piece are see-through there, which is not visible on the night sky.
- What each weapon DOES is unchanged (same reach, same timing, same damage). No new text.
- The great wisp of the fox's heavy shot and the tether of the tentacle are still plain shapes (no picture
  was asked for them).

## 4. The six new heroes on the menu (20 of 24 in, 1 of them mirrored)

| | Weapon from the side | Turn right | Front | Five-star look |
|---|---|---|---|---|
| Orbit (owl) | in | in | in | in |
| Patch (raccoon) | in | in | in | in |
| Inkwell (octopus) | in | in | in | in |
| Tundra (bear) | in | in | **not used** | in |
| Mirage (fox) | in | in | **not used** | in |
| Blaze (lion) | in | **not used** | **not used** | in, **mirrored** |

- **Weapon**: `heroes/<id>/side_weapon.png`, on the Weapon page (the page already looked for it). Before, it
  showed a borrowed class picture.
- **The turn**: her front picture is the hero "turned a little to his left". Dragging him on the Heroes page
  now fades toward `turn_right` one way and the old picture the other way, with `turn_front` at rest. Before,
  the other way was a mirror (weapon in the wrong hand). For owl, raccoon and octopus the hero now STANDS
  straight on at rest; for bear and fox he stands as before and turns one way only; the lion is unchanged.
  Her heads and feet line up to the pixel (measured in the cutter's print-out).
- **Five stars**: no new system was needed. `heroes/<id>/t3/` and `portrait_t3.png` are what the first six
  use; the one picture stands at every facing (no turn at five stars), and the round face in the roster
  changes too.
- The owl is nearly as dark as the black he is painted on: the usual cut ate his legs and the rifle's stock
  (his old picture in the game was cut the same way, so very likely had the same holes). He has a lower key now; see
  `g4_cut_orbit.png`.

### For Luna to redo (5 pictures, exact names)

1. **`tundra_turn_front.webp`**: he holds the cannon UP beside his head and is painted smaller and slimmer.
   Wanted: the pose and size of his front picture (cannon held low, pointing to the viewer's left), only
   facing us straight on.
2. **`mirage_turn_front.webp`**: she stands upright, feet together, in a long coat, without the scarf.
   Wanted: the same striding pose, short jacket and scarf as her front picture, only facing us straight on.
3. **`blaze_turn_front.webp`** and 4. **`blaze_turn_right.webp`**: the blaster is on his LEFT arm (the
   viewer's right). On his approved picture and his fight figure it is on his RIGHT arm (the viewer's left),
   the clawed gauntlet on the other. Wanted: the same, with the blaster on the viewer's left.
5. **`blaze_evolved.webp`**: the same swap. It is IN the game mirrored, which puts the blaster back on the
   right arm (the small lion badge is mirrored too, nothing else tells). A repaint is optional. To show it as
   painted instead: empty `EVOLVED_FLIP` in `tools/cut_heroes.gd` and run the cutter.

Small things, no redo needed unless wanted: `orbit_evolved` keeps a black disc inside its halo ring (black
on the dark page, hardly seen); `orbit_turn_right` has a small gap at one leg (black leg on black);
`spec_wisp` is very thin (a bright head, a hair of a tail).

---

## For Rudy to decide

1. **Pilot XP wings**: they are on the Quests page only. The end card of a fight, the stage map and the reward
   pop-ups still show the purple XP gem (the pop-ups go through `rewards.gd`, which I was told to leave). One
   line each to switch; say the word.
2. **Sparks of the Store tab** are still the old chest's gold sparks over a cyan pod. Keep, or ask Luna for a
   cyan spark (`nav3_spark`, one small picture)?
3. **Blaze's five-star look mirrored**: fine, or wait for a repaint?
4. **Ice wall**: three small walls side by side, or one tall one?
5. **`coins_4`**: add a big coin offer so the canister is seen, or leave it for later?

## What I did NOT check

- Nothing was on a phone. All pictures were looked at in captures on this PC (480 x 960).
- The long check (`tools/dev/modes_check.gd`) was not run; smoke passed before each of the four commits.
- The Store tab's idle breathing and the claim animations on Quests: seen only as still frames of the
  opening move, not the idle.
- `pack_starter`, the "Spare deck" card, Welcome back and the unlock moments: the picture is in the file
  the page loads, but I did not open those places.
- The fox's ball / heavy shots and the raccoon's screw and washer in a real volley: only the pistol wisp,
  the gear and the nut were seen in a fight.
- The five-star look in the FIGHT: the fight figure is built from her fight pieces, so it does not change
  at five stars (the same as before this work).
- Frame rate with the new pictures (the pull spiral is 384 px, the flare 512 px, drawn once each).
