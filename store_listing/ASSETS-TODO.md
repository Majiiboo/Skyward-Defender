# Store pictures: what is done, and what still needs Luna

Written 2 December 2026 (build dev445). Plain list. The rules the pictures must follow are in SCREENSHOTS.md.

## Done, from Luna's art (nothing drawn by us)

| File | What it is | Made from |
|---|---|---|
| store_assets/icon_512.png | The store icon, 512 x 512, 513 KB (limit 1024 KB), no see-through, no text | Her app icon (Nyx firing between two bugs), scaled down. Same picture as the icon on the phone. |
| store_assets/feature_1024x500.png | The feature graphic, 1024 x 500, no see-through | Her title painting (the four heroes: Blaze the lion, the penguin, Nyx, Patch) on the left, blended into her stormy sky; her winged STARHOLD / CHIBI HEROES logo on the right. |
| store_assets/icon_192.png, icon_fg_432.png, icon_bg_432.png | Copies of the launcher icons the game already uses (res://icon/) | Her app icon. |
| store_assets/screens/01_home.png, 02_heroes.png, 03_fight.png | Three example screenshots, 1080 x 1920, real captures of the game | The game. See "Before upload" below. |

To remake the icon and the feature graphic: `godot --headless --path . --script res://tools/make_store_assets.gd` (with an override.cfg, as for every run). The numbers at the top of that file move the heroes band and the logo.

The old penguin monochrome icon (icon_mono_432.png) was deleted: it was never used, and it was the old icon.

## Would be better with a new picture from Luna (not blocking)

1. **A wide feature painting, 2048 x 1000 (twice 1024 x 500).** Her title painting is tall (for a phone), so the feature graphic is cut from it: the heroes are squeezed to the left and their band melts into a second piece of sky, with a soft seam where they meet. A painting made wide would be cleaner. What to ask for: the domed base with its four pods low in the frame, the swarm coming down from the top right, Blaze (the lion) and one or two other heroes firing upward from the left and the middle, the boss shadow in the sky, and the right third left as calm, dark sky with no bug or beam in it (the logo goes there). Plain painting, no text. Keep heads and the logo space away from the outer 5% of each edge (the store crops them).
2. **A monochrome icon (optional).** Android 13 and later can show icons in one colour ("themed icons"). The game has none for the new icon, so phones with that switch on show the normal icon, which is fine. If wanted: Nyx's helmet as a plain white shape on see-through, 432 x 432, centred in the middle 66%.
3. **Nothing else.** The logo cut-out (title/logo_full.png, 960 px wide) is big enough for every store use. Her original in art_src/title/logo_full.png has a black background; the cut-out is the one to use.

## Before upload (not Luna's job)

- **The bottom bar of the game is a plain white strip in today's captures.** Its shader (nav_crystal.gdshader, line 66: a `return` inside the fragment part, which Godot refuses) does not compile, so the bar is drawn white. 01_home.png and 02_heroes.png show it: do not upload them. Fix the shader, then retake. This probably shows on the phone too.
- **The eight screenshots in store_listing/screenshots/ are older** (the old bottom bar, six heroes). Retake all eight with `bash tools/dev/store_shots.sh store_listing/screenshots` after the bar is fixed, and look at each one.
- **The made-up player for the screenshots owns only six heroes** (tools/dev/store_shots_save.json). For "Twelve heroes" in shot 5 and Blaze as the face of the listing, add the six new heroes (blaze, orbit, gizmo, tundra, inkwell, mirage) to that save.
- **Alt text 5 says "a lion hero"** (Blaze). If the heroes shot shows Ember, change it to "a small dragon hero".
- **boot_splash.png still says "SKYBOUND DEFENDER".** It is switched off today (project.godot boot_splash/show_image=false), so no player sees it, but it should be replaced or deleted before launch.
