# The Drone tab, rebuilt (7 Dec 2026)

This follows the "DRONE TAB" section of SETTLED-2026-12-07.md and your phone notes 4.5. The work is in
drone_tab.gd. drone_data.gd only gained the role names, which are display only. No number, price or rule
changed, and old saves open as before.

## What changed

**The tab now fits on one screen.** It is laid out to the height of your phone, so there is no empty
third at the bottom any more and nothing to scroll. The four sub-tabs (Drone / Bodies / Weapons /
Support) are gone.

**The stage (top part).**
- The drone is bigger, about 230 px wide (it was 168).
- It is built from the same moving pieces as in the fight: the propellers spin, the Wisp's and the
  Bat's wings beat, the glow on the Spark Bot, Wisp and Night Bat breathes, and it bobs and sways.
- It hovers over a pad made from the Hero tab's stand layers (Luna's pool and rings), tinted in the
  drone's element colour. A soft shadow under it shrinks and fades as it bobs up.
- Over it are its element, its name and a role name from body + weapon. A few examples: Striker +
  Missiles = ARTILLERY, Warden + Repair Pod = GUARDIAN, Scout + Blaster = SKIRMISHER, Spark Bot +
  Beam = ARC LANCER, Night Bat + Beam = ASSASSIN. Every other pair gets its weapon's word: Gunner,
  Sniper, Artillery, Mender or Salvager. The role does nothing in a fight.
- About every 2 seconds it shows its real job on three faint hologram rings, never on bugs. It uses
  the fight's own pictures where they exist (the drone bolt in its element, the muzzle flashes, the
  impact, the missile blast ring):
  - Blaster: two quick bolts.
  - Beam: an instant line.
  - Missiles: a curving shot and a blast.
  - Spark Bot: the hit jumps to the two other rings.
  - Wisp: the bolt carries on through the ring.
  - Night Bat: a crit flash every other hit.
  - Warden: a blue shield flickers now and then.
  - Repair Pod: green pulses fly onto a small shield arc.
  - Magnet Pod: coins drift in.
- The wingman circles beside the drone at a smaller size, passing in front of it and behind it.
- Under Battery saver and "Remove animations" none of this moves. The rings are hidden and the picture
  stands still. It also stops once the tab is off screen, and 12 seconds after your last touch.

**Sockets (the row under the stage).** Three cards: CHASSIS, WEAPON and WINGMAN. "Support" is now
called "Wingman" on this tab. Each card shows a picture, a name and one number. The NEW red dots that
used to be on the sub-tabs are now on these cards.
- No Hangar: the Wingman card is dim with a padlock and "Hangar on your base".
- A Hangar but no wingman picked: a pulsing ring with "Pick a wingman".

**The drawer.** Tap a socket and a drawer rises from the bottom with that slot's parts. Parts you own
come first. Bodies for sale come next, after a thin line, with their price. The one part your next
pilot level opens is last, with a padlock.
- Tap a part and the drone shows it live: it snaps in and fires with it soon after. The drone moves up
  so the drawer never covers it.
- Under the parts, the numbers against your drone as it flies now: green when better, red when worse.
- The one gold button is USE. A body for sale shows UNLOCK with its price and "or 280 crystals", as
  before. Your wingman in use shows "Send home".
- Close, or a tap above the drawer, puts everything back as it was.

**The card at the bottom.**
- A progression strip:
  - the body's five stars (red stars over them after the fifth);
  - "Lv.3";
  - the Pulse wait cut, as a small icon, once the Core Pulse is open;
  - a level track to Lv.20. Levels already reached are lit, the current one has a bright ring, the
    next one pulses, and levels past the star cap are dark. A gold gate with a padlock marks the cap.
    Lv.5 and Lv.10 have their icons (fire rate, damage), and Lv.20 has a gold frame;
  - one "Next:" line, for example "Next: Lv.5 Fire rate +20% · 2 to go", "Next: 3 Stars · cap Lv.6",
    or the next level's ATK once both milestones are behind you.
- A tap on the strip opens the whole ladder: both milestones, the Pulse wait per level, and all ten
  stars with their cap and power.
- Then three stat tiles: ATK, shot every, range. A Repair or Magnet Pod shows its job instead.
- Then the gold button. LEVEL UP is now the Hero page's own LEVEL UP button, at the same size with the
  price inside it. ASCEND appears at the cap, and MAX at the very top.
- A level up gets a short moment: the drone swells, a ring of its colour goes out, it fires at once,
  and a gold spark bursts on the new dot of the track. The ATK number still counts up.

## Pictures (in this worktree, captures_review/drone/, 480 x 960)
- Before: `before_a.png` (Striker + Missiles, today's page).
- After, main: `after_main.png` (a missile on its way), `new_a2.png`.
- After, the shows: `demo_spark.png` (Beam + the jump to two rings), `demo_wisp.png`,
  `demo_bat.png`, `demo_warden.png` (Repair Pod + shield arc), `demo_scout.png` (Magnet Pod, coins),
  `wisp_main.png`, `after_wisp.png`.
- Drawers: `drawer_pod.png` (Beam previewed: 3.0 -> 2.6 red, 2.20 s -> 1.40 s green, USE),
  `drawer_body.png` (Wisp for sale: UNLOCK + crystals), `after_drawer_body.png` (Spark Bot),
  `drawer_wing_nohangar.png`.
- States: `pick_wing.png` (Hangar, no wingman: "Pick a wingman"), `old_save.png` (an old Lv.6 drone
  with no stars saved: opens on ASCEND, nothing lost), `levelup.png` (the level-up moment),
  `ladder.png` (the ladder sheet), `after_saver.png` (Battery saver: still, no rings).

## Checks
- Smoke: SMOKE OK. New block "DRONE TAB" in tools/dev/smoke.gd (_check_drone_tab), 20 checks:
  - the sub-tabs are gone and there are three sockets;
  - the wingman card's two states (no Hangar, no pick);
  - the role names;
  - the Next line;
  - LEVEL UP is the hero page's button;
  - a preview leaves the save alone and closing drops it;
  - USE saves the pick;
  - owned bodies come before the ones for sale;
  - the page fills the view;
  - the show fires, and never under Battery saver;
  - an old Lv.6 save opens on ASCEND with its level kept.
- The motion ratchet: drone_tab.gd no longer makes any tween of its own (it was 1). I did not lower
  tools/dev/motion_lint.txt, so the other builders' merges do not clash on that file. It can be
  lowered after the merge with MOTION_LINT_WRITE=1.

## NOT checked
- On a phone: the frame rate of the stage while it shows its job, the drawer rising under a finger,
  touch sizes, and how it fits on a phone taller or shorter than 480 x 960.
- The LEVEL UP spot: it sits at the bottom of the screen (thumb reach). The Hero page is being rebuilt
  at the same time, so check after the merge that both buttons are in the same place. If the Hero
  page's button ends up higher, the Drone tab only needs its card moved.
- Sound by ear (taps and the upgrade sound are the same as before).
- The ASCEND moment itself (the shared rarity moment in gear.gd) is unchanged and was not pictured.
- The Wisp is tall, and its trailing fin reaches down to its pad. That is how the fight draws it.

## Questions for you
- The role names list (drone_data.gd ROLE_POD / ROLE_PAIR): keep these words, or choose them together?
- Should the button sit at the very bottom, as now, or straight under the drone?

## Optional art for Luna (code already waits for these files; today's pictures stand in)
- `res://drone/hover_pad.png`: a drone launch pad seen at the stand's angle, 1024 x 512 (the same
  2:1 layout as gear/stand_pool.png), on clear.
- `res://drone/target_holo.png`: a hologram practice target, 128 x 128, on clear.
- `res://drone/scout_glow.png`, `striker_glow.png`, `warden_glow.png`: glow layers like the Spark
  Bot's, at the same pixel scale as each hull picture (about 256 x 256, centred on the hull). The
  fight picks these up too.
