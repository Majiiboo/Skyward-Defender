# Store build review: size, heat, icon and splash

Written 2026-11-28 on branch `worktree-agent-a4be0a7784aa781df`. Nobody exported a build or ran this on a phone for this review. Every number below says whether it was **measured** on the build PC or **inferred**.

## The short version

- **Size.** The game's pictures and sounds, as they are packed into the build, went from **120.3 MB to 100.3 MB** (measured). 213 pictures that no code can reach are now left out of the build. Nothing was deleted from the project.
- **Heat.** A new player already gets a 60 frames-a-second cap, so an uncapped frame rate is not the cause. The cause is that the game redraws every pixel of the screen 60 times a second, in several see-through layers, even when nobody touches it. Two fixes are in. The bigger one: after 4 seconds without a touch, outside a running fight, the game drops to 30 frames a second, and the first touch brings 60 back.
- **Icon and splash.** The penguin icon (candidate A from `store_listing/art/`) is now wired into both Android export presets, and the game starts on dark navy with the name logo in place of the engine's grey logo screen. If you prefer icon B or C, one command swaps it.

## Part 1: size

### How it was measured

Godot does not pack the PNG files themselves. It packs its own converted copy of each one (in `.godot/imported/`). I imported the project and added up those copies, file by file. Folders with a `.gdignore` (`art_src`, `store_listing/art`, `store_listing/screenshots`, `store_assets`) are never packed.

| | Before | After |
|---|---|---|
| Pictures, sounds and fonts in the build (measured) | 120.3 MB, 1,794 files | 100.3 MB, 1,581 files |
| Scripts and scenes (measured as source, they pack smaller) | about 3 MB | about 2.3 MB (the `tools/` folder no longer ships) |

**What a player downloads (inferred, not measured).** Add the engine itself: roughly 20 to 30 MB for one phone type. So the Play download should be near **125 MB, down from near 145 MB**. The `Android Play` preset makes an .aab, and Play then sends each phone only its own engine copy. The test APK carries two engine copies and is bigger. The first real export will give the true number: check it in Play Console's app bundle explorer.

### What is in the build, by folder (before, measured)

| Folder | MB | Files |
|---|---|---|
| heroes | 48.7 | 349 |
| enemies | 12.3 | 368 |
| gear | 8.6 | 158 |
| skies | 7.1 | 72 |
| cards | 6.5 | 87 |
| fx | 5.4 | 169 |
| icons | 5.0 | 214 |
| turrets | 3.9 | 62 |
| pilot | 3.1 | 21 |
| base | 2.9 | 31 |
| pilot_turn | 2.8 | 16 |
| talents | 2.5 | 21 |
| pilot_rig | 2.4 | 42 |
| backdrops | 2.3 | 7 |
| drone | 1.3 | 39 |
| music, fonts, route, forge, ui, the rest | 5.4 | |

### The 30 biggest files in the build (before, measured)

| Size | File |
|---|---|
| 558 KB | music/menu.wav |
| 524 KB | skies/hive_clouds.webp |
| 505 KB | backdrops/hive_b.webp |
| 495 KB | fonts/Inter-Variable.ttf |
| 488 KB | talents/sky_dome.png |
| 474 KB | forge/machine.png |
| 473 KB | gear/platform.png (now left out) |
| 458 KB | gear/platform_rim.png (now left out) |
| 455 KB | talents/sky_rifle.png |
| 444 KB | talents/sky_watcher.png |
| 442 KB | talents/sky_hive.png |
| 436 KB | skies/scrap_clouds.webp |
| 416 KB | heroes/ember/t3/turn_8.png |
| 415 KB | gear/platform_floor.png (now left out) |
| 415 KB | skies/sentinel_clouds.webp |
| 414 KB | skies/scrap_planet.webp |
| 402 KB | skies/sentinel_planet.webp |
| 401 KB | skies/crystal_clouds.webp |
| 399 KB | heroes/ember/t3/turn_7.png |
| 398 KB | skies/hive_planet.webp |
| 388 KB each | heroes/gizmo/turn_1 to turn_5 and ref.png (six files; ref.png now left out) |
| 387 KB | backdrops/hive_a.webp |
| 383 KB | heroes/hollow/t3/turn_1.png |
| 366 KB each | heroes/tundra/turn_4, turn_5 |

No single file is the problem. The weight is the number of hero pictures.

### What is now left out of the build (certain)

Left out with the export presets' `exclude_filter` (both presets), not deleted. The files stay in the project, so the cutter tools, the store-art tool and git history are untouched, and putting one back is a matter of removing its name from that line.

| Group | Files | MB saved | Why it is certain |
|---|---|---|---|
| `heroes/*/parts/` (the 16 loose body parts per hero) | 80 | 5.2 | No code builds a path into `parts/`. The per-hero parts rigs were cancelled on 2026-11-06. |
| `turrets/` (all turret art) | 62 | 3.9 | No code loads from `turrets/` since the turrets were scrapped. |
| `heroes/*/ref.png` (Luna's reference picture of each hero) | 11 | 3.3 | Only the cutter tools read them. |
| `base/base_strip*`, `strip_nodome`, `dome_*` (the old turret deck and its domes) | 13 | 2.2 | The names appear nowhere in the game's code. |
| `heroes/rook/skins/` (Rook's Ceremonial skin) | 9 | 1.9 | Skins are not built yet; no code reads the folder. **Take this off the list the day skins are built.** |
| `gear/platform*` (the old round platform), `gear/orb_*` | 8 | 1.4 | The platform's drawing class is never created (the hero stand replaced it); the orbs were never loaded. |
| 17 card pictures for cards that no longer exist (the 13 turret cards, Bastion, Wingman, Quick Study, Storm Wing) | 17 | 1.3 | A card picture is found by the card's id, and these ids are in no table. |
| `cards/frame_*` (the old card frames) | 6 | 0.7 | Cards are drawn in code since dev335; the frame paths are only listed in a table nobody reads. |
| `fx/shot_<turret>` (six turret shot pictures) | 6 | 0.05 | No loader. |
| **Total** | **213** | **20.0** | |

Also left out, for tidiness (they weigh almost nothing): `tools/*` (the dev scripts and their test saves were being packed), `store_listing/*`, `store_assets/*`, `rig_test.*`, `*.md`.

`art_src/`, `captures_review/` and the `LUNA-*.md`, `REVIEW-*.md` and other notes were already not shipping: `art_src` has a `.gdignore`, `captures_review` is not in the repository, and Godot does not pack `.md` files.

**How I checked that nothing needed is gone.** The smoke test passing is not enough, so I also physically moved all 213 pictures and their import files out of the project and then:

1. ran the smoke test: `SMOKE OK (0 failures)`, no engine error;
2. opened 33 pages headless with the rich test save and looked for load errors: Home, the four Heroes tabs, both Workshop tabs, the Weapon page, Level Up, Ascend, Talents, hero Cards, Base details, Ability, Stats, four Store tabs, five Quests tabs, Modes, Campaign, Expedition, Star chart, Forge, Settings, Season, Research, and a fight. No error;
3. ran three whole stage-25 fights (Rook, Frost, Ember) in the simulator: no error.

I confirmed the method catches a missing picture by removing one that is needed (`base/core.png`): errors appeared at once. Then I put everything back.

**Not checked:** that Godot's exporter applies the filter the way its documentation says, because I cannot export. On the first export, the bundle should be about 20 MB lighter. If it is not, the filter line needs another spelling and nothing else is affected.

### Probably unused (not touched: someone should confirm)

| Group | MB in the build | Why I did not remove it |
|---|---|---|
| The armour pictures in `gear/` (boots, chest, gauntlets, helmet, jetpack of six sets, three looks each plus the older flat one) | 4.8 | Heroes replaced the armour, but `gear.gd` still has an item grid that can ask for any gear picture, and old saves list armour as equipped. Needs a look by whoever works in `gear.gd`. |
| `pilot/` (the old painted pilot poses) | 3.1 | The new rig draws the pilot, but `pilot_sprite.gd` loads these 21 pictures by name when the game starts. Leaving them out would break the game unless that file is changed first. |
| Duplicate frames of the six new heroes | about 5.5 | Each of Orbit, Patch, Tundra, Inkwell, Mirage and Blaze has five "turn" files, but only two different pictures among them (checked byte for byte). The game asks for all five names. If `pilot_rig.gd` fell back to frame 1 when a frame is missing, three files per hero could go. Luna's real frames will replace them anyway. |
| `talents/nebula_1` to `_3` | 0.45 | A fallback for star-chart skies that now have their own pictures. |
| A handful of small icons whose names appear in no code (`tab_turrets`, `ui_badge`, `ic_weak`, `key_l`, `play_small.svg`) | under 0.1 | Too small to be worth the risk. |

### Import settings: ideas, none applied

All 1,788 pictures use lossless compression. That is why what you see is exactly what Luna made. Nothing here could be changed without some risk to the look, so I changed nothing.

| Idea | Estimated saving | Risk |
|---|---|---|
| Lossy WebP at high quality for the hero turn frames and portraits (about 38 MB after the cut) | 20 to 28 MB | Soft edges and glows can show faint blocks. Needs Luna or you to compare on a phone, hero by hero. The biggest single saving left. |
| The same for skies, backdrops and star-chart skies (about 12 MB) | 6 to 8 MB | Low: they are drawn dimmed and blurred by motion. Still a visible-quality decision. |
| Switch off mipmaps on the 140 pictures that have them (icons, old pilot, some enemies) | under 1 MB, and about a third less picture memory for those | They exist so small drawings do not shimmer. Could make small icons look rougher. |
| Halve the resolution of pictures drawn small | unknown | None are wildly oversized: the largest are 640 pixels tall heroes shown large on the Heroes page. I found no 2048-pixel picture drawn at 100 pixels. |

## Part 2: heat

### What a new player gets (measured from the code)

- `perf.gd`: the default mode is **Balanced = 60 frames a second**. It is set by Home when the game starts (`hub.gd` line 118) and it is an engine-wide setting, so it holds in every scene: fights, Expedition, Heroes, Store. Battery saver (30) reaches every scene the same way.
- So the likeliest cause, an uncapped or 120 frame default, is **not** what is happening, unless the phone was set to "Full" in Settings.

### The causes, ranked (my judgement; nothing here was measured on a phone)

1. **Everything is redrawn at full rate, always.** The game draws at the phone's full screen resolution. Behind every page sits a sky made of about six see-through, screen-sized layers (stars twice, clouds twice, planet, glow, then a darkening layer and two shades in menus). The phone repaints all of that 60 times a second whether you are playing or reading a page. Asking for fewer redraws of single items does not help: the engine repaints the whole screen each frame regardless. Only fewer frames, fewer layers or fewer pixels help.
   **Fixed in part:** the idle rest below.
2. **The bottom bar's blur copied the whole screen every frame.** To blur what is behind the glass bar, Home made a copy of the entire screen in the middle of each frame, on every tab. On a phone's graphics chip that interruption is costly.
   **Fixed in part:** the copy is now only the bar's own rectangle (about a tenth of the screen). In Battery saver the copy is off entirely and the bar is a plain dark pill.
3. **The fight itself** (`battle.gd`): the same sky, plus bugs, shots, light layers and a very large drawing routine run by script every frame. I found no wasteful mistakes of the usual kind: no picture is loaded while drawing and the heavy texts are cached. It is simply a lot of drawing. Not changed (another builder is in that file).
4. **Home runs a small battle behind the menu** at full rate. Small cost by itself; the idle rest covers it.
5. Not causes: the frosted-glass shader (`frost.gdshader`) has been switched off since dev146; the Home battle is already stopped and hidden while another tab is open.

### What was applied

| Change | File | What it does |
|---|---|---|
| **Idle rest** | `perf_idle.gd` (new, registered in `project.godot`), `perf.gd` | After 4 seconds without a touch, the frame cap drops to 30. Any touch puts it back at once. It never rests during a running fight. It does rest on a pause menu or an end screen left open. It never rests while the weapon Try window is showing. Applies to Balanced and Full. |
| **Smaller screen copy for the bar** | `nav_dock.gd` | The bar tells Home's screen-copy node to copy only the bar's rectangle. I compared captures: the bar looks the same. |
| **Battery saver: no blur at all** | `nav_dock.gd`, `nav_glass_flat.gdshader` (new) | In Battery saver the bar is a flat dark pill with the same rim and blue capsule, and the screen copy is off. |

Checked: a headless test of the rest logic (rests on Home after 4 s, a touch wakes it, a running fight never rests, a paused fight does, a fight that resumes without a touch goes back to full rate); captures of Home in Balanced and Battery saver; the smoke test.

**What you may notice:** if you leave Home alone for a few seconds, the far-off battle and the turning PLAY ring move a little less smoothly until you touch the screen. If that bothers you, the dial is `REST_AFTER` in `perf_idle.gd` (seconds before it rests) and `REST_FPS` in `perf.gd`.

**To find out how much it helped:** switch on Settings > Frame counter, play ten minutes on Balanced, and tell me whether the phone is cooler and what number the counter shows in a fight. If fights are still hot, the next step is in the list below.

### Recommended, not applied (files other builders are in, or changes to the look)

| Where | Change | Why |
|---|---|---|
| `hub.gd`, where `NavBackBuffer` is created (about line 1052) | Create it with `copy_mode = BackBufferCopy.COPY_MODE_RECT` from the start. Or, bolder: drop the blur for everyone and use the flat pill. | Today the dock corrects it one frame later, which works. Dropping the blur removes the mid-frame copy completely; the pill looks almost the same on the dark sky. A look decision, so yours. |
| `backdrop.gd`, `draw_sky_layers` | In Battery saver, skip the cloud layer and the glow layer, and draw the star layer without see-through blending. | Removes two to three of the six screen-sized layers in every scene, fights included. Changes the look a little, only in Battery saver. |
| `battle.gd`, `_process` and `_draw` | In Battery saver, also halve the additive light layer's effects, not only the shards. Consider a "30 in menus, 60 in fights" option as a fourth mode. | The fight is where the phone works hardest, and Battery saver changes little there today besides the frame cap. |
| `menu_backdrop.gd` | Fold the darkening layer into the sky's own colour instead of a separate screen-sized dark layer. | One layer fewer behind every menu page. I did not do it because the result is not pixel-identical. |
| Project-wide (risky) | Draw the game at a lower resolution on very sharp screens (1440-pixel-wide phones) and scale up. | Would cut the work by half on those phones, but needs the whole game drawn into a smaller surface. Text could look soft. Only if the above is not enough. |
| `settings.gd` | Add one line under Performance: "The game eases off by itself when you are not touching it." | So the idle rest is not a surprise. |

## Part 3: icon and splash

### What the project had

- No project icon, no launcher icons in either export preset: an installed build showed the engine's default icon.
- No boot picture: the engine's own grey logo screen, then black.
- `store_listing/art/` already held three icon candidates (A penguin, B base core, C Ember), two store banners and a name logo, all made on 2026-11-25 from Luna's pictures, with sizes checked against Google's rules. None was wired in.

### What is in place now

Icon **A** (Frost the penguin over the storm planet), which is the pick argued in `store_listing/art/README.md`. Nothing was painted: `tools/make_store_assets.gd` only copies the chosen candidate and places the logo.

| File | What it is | Where it is used |
|---|---|---|
| `store_assets/icon_512.png` | Store icon, 512 x 512, solid | You upload it in Play Console |
| `store_assets/icon_192.png` | Old-style launcher icon | Both export presets: `launcher_icons/main_192x192` |
| `store_assets/icon_fg_432.png` | Adaptive icon, front layer (subject inside the middle 264 pixels) | Both presets: `adaptive_foreground_432x432` |
| `store_assets/icon_bg_432.png` | Adaptive icon, back layer, solid | Both presets: `adaptive_background_432x432` |
| `store_assets/icon_mono_432.png` | One-colour layer for Android 13 themed icons | **Not wired.** It is a rough stand-in; left empty on purpose |
| `store_assets/feature_1024x500.png` | Store banner (banner A) | You upload it in Play Console |
| `icon.png` | Project icon (a copy of the 192) | `project.godot`: `application/config/icon` |
| `boot_splash.png` | The name logo in the middle of a see-through 1024 square | `project.godot`: `application/boot_splash/image`, background navy `#070c18` |

Also set to the same navy in both presets: `screen/background_color` and `splash_screen/background_color`, so there is no black flash before the logo.

`store_assets/` has a `.gdignore`, so nothing in it is packed into the game; the exporter reads the icon files straight from disk.

**To use icon B or C instead:** `ICON=B godot --headless --path . --script res://tools/make_store_assets.gd` (or `ICON=C`), then commit. No other file changes.

**Not checked (needs a real export and a phone):** that the icon shows correctly in round and squircle masks, and how the boot logo sits on screen. If the logo looks too big or too small, change the square's size (`SPLASH_SIZE`) in the tool: a bigger square makes the logo smaller.

### What to ask Luna for, if you want a purpose-made icon later

The current icon is a menu picture reused. A painted one would read better at small sizes. Ask for:

1. **Front layer:** 432 x 432 PNG, see-through background. One hero's head and shoulders, with the whole subject inside the middle 264 x 264 pixels (the phone cuts the rest). Bigger face, thicker shapes, a bright light on the edge.
2. **Back layer:** 432 x 432 PNG, no see-through pixels, dark navy sky with a planet's curve. Nothing important in the outer 72 pixels on each side.
3. **Store icon:** 512 x 512 PNG, the two layers put together, filling the whole square with no rounded corners (Google rounds them).
4. **One-colour layer:** 432 x 432, a flat white shape of the same head on a see-through background, inside the middle 264 pixels.
5. Optional: Rook instead of Frost, lit so his dark armour reads on a dark sky.

## What only you can do for Google Play

The full step-by-step is in `store_listing/CHECKLIST.md`. The short list:

- [ ] **The keystore and its password.** Yours alone. Keep the file and the password in two safe places that are not the build PC, never in the repository. Without them the game can never be updated.
- [ ] **The Play Console developer account** (the one-time fee and Google's identity check), and the closed test with 12 testers for 14 days that a new personal account must run before going public.
- [ ] **The store listing:** paste the texts from `store_listing/LISTING.md`; upload `store_assets/icon_512.png`, `store_assets/feature_1024x500.png` and the eight screenshots in `store_listing/screenshots/`.
- [ ] **The privacy policy link:** put `store_listing/privacy-policy.html` online, fill in your name, email and date, and give Play Console the address.
- [ ] **The content rating form** and the **Data safety form:** answers are prepared in `store_listing/CONTENT-RATING.md` and `DATA-SAFETY.md`.
- [ ] **Pick the icon** (A is wired; say if you want B or C).
- [ ] **On the first export:** note the bundle's size in the app bundle explorer and tell me, so the 20 MB saving is confirmed and not just expected.
- [ ] **On the phone:** ten minutes with the frame counter on, and tell me whether it still runs hot, and where (menus or fights).
- [ ] Nothing to do for the developer shortcuts: `build_info.gd` already has `DEV := false` (checked), which is what a public build needs.

## Files changed on this branch

- New: `perf_idle.gd`, `nav_glass_flat.gdshader`, `tools/make_store_assets.gd`, `store_assets/` (seven files and a `.gdignore`), `icon.png`, `boot_splash.png`, this review.
- Changed: `perf.gd`, `nav_dock.gd`, `project.godot` (the PerfIdle autoload, icon, boot splash), `export_presets.cfg` (exclude filter, launcher icons, navy start colours in both presets; version numbers untouched).
- Deleted: nothing.
