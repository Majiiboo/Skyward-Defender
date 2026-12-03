# Motion phase 7: Native (refresh rate and the phone's own haptics)

MOTION-STANDARD.md sections 3.8, 3.10 and Phase 7. Built 2026-12-03 on top of the motion core and phase 2.
Nothing was installed on the phone and nothing was pushed.

## What it does, in plain words
- **Menus at 120 Hz while they move.** As soon as a finger touches the screen or something in the menus moves,
  the game asks the S25's panel for its top rate (120). Once the menus are parked (nothing moving for 1.5 s
  after the last touch) it withdraws the request and the panel drops back by itself (to save battery).
- **The phone's own touch ticks.** Presses, tabs, sheets, purchases and "no" taps now use the same short,
  crisp ticks One UI uses (not the old motor buzz), at the strength set in the phone's own settings:
  - a button press: KEYBOARD_TAP (a small chip or icon: CLOCK_TICK)
  - a tab settling (Heroes, Store, Quests, Settings tabs): CLOCK_TICK
  - a sheet let go after a drag (it snaps closed or back): GESTURE_END
  - buy, claim, upgrade, merge: CONFIRM (these used to be a 12-15 ms motor buzz)
  - a greyed-out button tapped: REJECT
  - Settings > Vibration still turns all of it off; switching it on gives one CONFIRM tick.
  - Pod openings, the fight and the reward moments keep their old buzz exactly as before (phase 8 handles moments).
- **"Remove animations" is honoured.** If the phone's Developer options > Animator duration scale is "off"
  (or Accessibility > Remove animations), the game's menus switch to reduced motion (Motion.reduced). It is read at
  start and every time the game comes back to the front.
- **The fight:** unchanged. When a fight has a frame cap (Balanced 60, Saver 30) the game asks the panel for
  that same rate, so frames come evenly; with no cap it asks nothing, as before. No balance or fight-feel change.
- On the PC everything here does nothing.

## Which route
- **Route 1 (no plugin)** was checked in Godot 4.7.2's own Android library (read with the JDK's javap):
  `AndroidRuntime` gives the activity, `createRunnableFromGodotCallable` and the activity's `runOnUiThread`, so
  haptics and the animator scale ARE reachable from GDScript. The frame-rate request is not cleanly reachable
  (it needs the game's own drawing surface and, on older phones, a window field that JavaClassWrapper cannot
  set). Route 1 is kept in native.gd as the fallback for haptics and the animator scale if an APK is ever built
  without the plugin.
- **Route 2 (our own plugin) is what the APK uses**: `android_plugin/` (one Kotlin file, 156 lines,
  no third-party code), built to `addons/starhold_native/bin/StarholdNative.aar` (5.5 KB). It asks for the
  frame rate on the game's own surface (Surface.setFrameRate, "only if seamless", so the panel never blanks;
  older phones: the window's preferred display mode), plays View.performHapticFeedback, reads the panel's top
  rate and the animator scale. Everything that touches the screen runs on Android's UI thread. When the game
  comes back from the background the request is sent again (Android forgets it with the surface).
- **The test preset "Android" now uses Gradle builds** (`use_gradle_build=true`): a Godot v2 plugin (.aar)
  only gets into the APK through Gradle. I also set `compress_native_libraries=true` on the TEST preset only,
  otherwise the test APK grew to 315 MB (with it: 215 MB). The "Android Play" preset is untouched.

## Files
- native.gd (new, class Native): the bridge; plugin first, AndroidRuntime second, nothing on the PC.
- haptic.gd: available() is now Native.available(); each kind maps to the Android tick.
- motion.gd: the frame policy asks Native for the panel rate (moving) or no preference (parked / resting);
  read_reduced() from the animator scale.
- sfx.gd: buy / claim / upgrade / merge take Haptic.confirm() when Native is there (else the old buzz).
- sheet_drag.gd: Haptic.drop() when a dragged sheet is let go. settings.gd: the Vibration switch's sample tick.
- android_plugin/ (with .gdignore): the Kotlin source, Gradle files, Godot's own Gradle wrapper (copied from the
  4.7.2 build template). Rebuild with `bash tools/dev/build_native.sh`.
- addons/starhold_native/: plugin.cfg, export_plugin.gd (EditorExportPlugin, _get_android_libraries), bin/ .aar.
  Enabled in project.godot. (addons/* stays excluded from the game's pack; the .aar goes in through Gradle.)
- export_presets.cfg: preset "Android" Gradle on, native libraries compressed. .gitignore: Gradle work folders.

## Downloads (all from official sources, as Rudy approved)
| What | Source | Size |
|------|--------|------|
| Gradle 8.11.1 distribution | services.gradle.org | 137 MB zip (276 MB unpacked in ~/.gradle/wrapper) |
| Android Gradle Plugin 8.6.1, Kotlin 2.1.21 Gradle plugin and their libraries | Google Maven (dl.google.com), Maven Central, Gradle Plugin Portal | about 400 MB in ~/.gradle/caches/modules-2 |
| Godot's Android library 4.7.2 (compile only, not shipped twice) | Maven Central, org.godotengine:godot:4.7.2.stable | part of the above |
| Everything else Gradle keeps (transforms, build cache) | made on this PC | ~/.gradle total about 1 GB |
- Godot's Android build template: NOT downloaded; installed from the export templates already on this PC
  (`--install-android-build-template`) into `android/build/` of the worktree (git-ignored).
- JDK 17 and the Android SDK (platforms 35/36, build-tools 36.1.0) were already on the PC.

## The test APK
- `build/skybound-native-test.apk` in this worktree, 215 MB (215,308,379 bytes), version 1.0-dev462 (code 462),
  signed with the same Godot debug key as before (CN=Godot). Checked inside it: the plugin is registered in the
  manifest (org.godotengine.plugin.v2.StarholdNative) and its class is in the code. NOT installed.

## How to see it work on the phone
1. Settings > Developer options > "Show refresh rate" ON (a small number in the top-left corner).
2. Open the game, go to the menus and keep a finger moving (scroll the Store, swipe the Heroes tabs): the number
   should read 120. Let go and wait about 2 seconds: it should fall (60 or lower; Samsung's adaptive mode decides).
3. Haptics: tap a button (tiny tick), switch tabs (tick when the page settles), drag a sheet down and let go,
   buy something cheap (CONFIRM), tap a greyed-out button (REJECT). Then turn Settings > Vibration off: all gone.
   The strength follows Settings > Sounds and vibration > Vibration intensity > Touch interactions.
4. Reduced motion: Developer options > Animator duration scale "Animation off", return to the game: menus snap.
5. If the number stays at 60 while scrolling: the app is listed as a "Game" (package/app_category = Game), and
   Samsung's Game Optimizing Service may hold games at 60. Check Game Booster / Game Launcher settings first;
   the next thing to try would be a different app_category (Rudy's call; the Play Store category is set
   separately in the Play Console, this one only groups the app on the phone).

## Not done / not checked
- **Nothing was run on the phone**: the 120 Hz request, the ticks, and the animator-scale read are compiled and
  packaged but not felt or seen. If a tick never fires, the first suspect is the phone's own "Touch interactions"
  vibration being off (performHapticFeedback honours it on purpose).
- **Predictive back: not built.** Godot 4.7's activity already handles back through AndroidX's
  OnBackPressedDispatcher; a clean predictive back means our own callback above Godot's that forwards to the
  game's back and drives the sheet with the swipe progress. Doable in the plugin, but not clean in one step:
  left for a later round. The manifest flag `enableOnBackInvokedCallback` is NOT set.
- The Mobile (Vulkan) renderer side test for frame pacing (Phase 7 "side test"): not done.
- heavy() (Epic-or-better landing) maps to the long-press thud; it has no callers yet (phase 8).
- The first export in Rudy's own checkout needs the build template there once:
  Project > Install Android Build Template (or add `--install-android-build-template` to the export command),
  and the APK build is now slower (a Gradle build: about 1-2 minutes once the cache is warm).
- modes_check and motion_probe were not run for this phase (smoke OK).

## Fixed after review (2026-12-03)
1. **Frame-rate request stuck after a return from the background (Android 11+).** When the game came back, the
   request ran before the game's surface was made again and fell through to the window's preferred display mode,
   which outranks the surface vote: the panel then stayed at 120 Hz (or at the fight cap) until the app restarted.
   Now Android 11+ uses only the surface vote; while the surface is not ready it waits, and the surface tells it
   again once made (onGLSurfaceChanged). Every successful vote also clears any window preference left behind.
2. **Older phones (before Android 11) switched display mode at every park and wake** (a window relayout, maybe a
   blank on some panels). They now get no frame-rate request at all (they are almost all 60 Hz). The plugin was
   rebuilt (`bash tools/dev/build_native.sh`, about 14 s; Gradle cache already warm: nothing new downloaded).
3. **Gold buy / claim / upgrade buttons gave two system haptics at once** (the tap tick plus CONFIRM). A tap or
   tick now waits for the end of its frame; a CONFIRM or REJECT in the same frame replaces it (haptic.gd _fire).
Checked: plugin compiles, smoke OK, haptic.gd parses. NOT checked: any of it on a phone (felt or seen); the
test APK in build/ was not rebuilt.
