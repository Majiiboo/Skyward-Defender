# Audit fixes, 2 December (bugs, phone speed, touch and reading)

The 2 December side jobs found three real bugs, a list of phone speed fixes and a list of touch and
reading fixes. This file says what was changed, what was left and why. Smoke: SMOKE OK (0 failures),
two new checks added. Pictures: captures_review/audit_*.png (taken with a pretend 48 px camera cutout at
the top and a 20 px gesture bar at the bottom).

## Bugs (all three fixed)
1. **The Elements guide never showed** (hints.gd). Every pop-up now has a small drag helper named
   "SheetDrag", and the guide hid itself whenever it saw anything named "...Sheet" next to it. So the
   Elements guide was always hidden, never finished, and the Elements pop-up always opened on
   "All elements". Now only real pop-ups count. Seen in audit_guide.png: the guide card and the hand show.
   New smoke check: a guide on a pop-up stays visible, and hides when another pop-up opens over it.
2. **The guide's ring was rebuilt every frame** (hints.gd). It is made once now, and the "is a pop-up
   over me" look-around runs about 7 times a second instead of every frame.
3. **"Take it twice" (the ad pick) made the cards vanish** (battle.gd `_pick_twice`). The cards now fly
   away as in a normal pick. One added line, nothing else in battle.gd's logic touched.

## Phone speed (done)
- **The save is no longer parsed again and again.** Home alone reads the save about 30 times. Now a read
  of the same file hands out a copy of the last parse; a write clears that. A stray second file opening
  in Progress.read is gone. New smoke check: each read is its own copy. The test tools that write the
  save file directly still work (the file's text is compared, not only its time).
- **All round dots use one picture** (backdrop.gd): sparks, glows and shots no longer break each other's
  draw batches. Tiny sparks may look a hair softer.
- **Campaign opens faster**: the bug pictures of a planet load when its plates are first drawn, not all
  six planets up front.
- **Home's 2-second hitch**: the weakness pill is repainted only when its colour changes; the red dots on
  the bottom bar are moved only when they move; a small list is no longer rebuilt every frame.
- **Bottom bar**: its shader values are sent only when they change (Battery saver can rest on the tab
  pages), and the shader skips the empty area away from the bar.
- **Fight lines**: the gem streaks, the glints and the diver's aim dashes are drawn without edge
  smoothing, so they batch with everything else (thin lines, hard to tell apart).

## Phone speed (skipped, and why)
- Drawing bugs in batches / packing their pieces in one picture: the biggest win, but it rewrites the
  fight's enemy drawing while another builder is in battle.gd. A job of its own.
- Keeping the bottom-tab pages alive instead of rebuilding them: changes how every page refreshes;
  worth doing, needs its own pass and a play test.
- Building the card-pick panel ahead of time, one shared card material, fewer per-frame copies in the
  fight: deeper changes inside battle.gd / ui_kit.gd; left for a later pass.
- Home writing the save once instead of 2-6 times on opening: each of those writers has its own reason;
  not touched.

## Touch and reading (done)
- **Nothing under the camera hole**: Campaign's top bar and Settings now start below it (every other
  page already did).
- **Nothing on the swipe-home strip**: every pop-up's bottom (its Close) and the title screen's Sign in
  and version now sit above the gesture bar.
- **Every Back button is 76 x 44** (one size, UIKit.BACK_SIZE) on Heroes, Store, Modes, Quests, Research,
  Forge, Expedition (both), Settings, Campaign, the Star Map and the weapon page.
- **Home**: Standard / Elite switch 44 tall, the stage arrows 44 round, the top-bar chips 44, the bottom
  bar's names 12 (were 10).
- **No text under 11**: big-font labels and shrink-to-fit labels stop at 11; the small numbers drawn on
  Modes, the reward bars and Expedition's card count are 11; a long hero-tile name is 11.
- **The Quick Merge note wraps** instead of running off the screen.
- **44 tall**: pop-up Close buttons (and the Try window's x, 44 x 44), quest Claim / Go, the hero claim,
  the Store's pod buttons, offers and sub-tabs, inventory filters (42, with 8 px gaps), loadout slots,
  the Forge's need chips and its "i" corner, the element picks (8 px apart), the Settings choice pills
  (8 px apart).
- Settings "soon" rows are less faded (easier to read).

## Touch (skipped)
- The bottom-bar names keep their glow on closed tabs (a look choice; Rudy picked this bar).
- Commander hint card "OK": the whole card already takes the tap; left as it is.

## Not checked
- Nothing on a phone. No frame times were measured after the changes (the speed gains above are the
  audit's estimates). Home in the pictures is behind a reward moment (the test saves always have one);
  the stage controls show through. modes_check was not run.
