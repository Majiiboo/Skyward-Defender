# Store art: app icon, store banner, boot logo

Made on 2026-11-25 by **placing pictures the game already has** (Luna's heroes, planets, star field, base and bugs) inside Godot, adding soft light, and setting the name in the game's title font. Nothing was painted or redrawn.

There are three icon candidates (A, B, C), two banner candidates (A, B) and one boot logo. Nothing is wired into the game yet: pick, then copy the files you want to where they are needed.

This folder has a `.gdignore` file, so Godot does not import these pictures or pack them into the game.

## The candidates

- **Icon A**: Frost's helmet and face, big, over the storm planet.
- **Icon B**: the base's core inside a ring of light.
- **Icon C**: Ember, whole figure, over the ice planet.
- **Banner A**: the name on top, Rook, Frost and Ember lined up over the storm planet.
- **Banner B**: the fight as you play it. Frost from behind, firing up into a formation of bugs over the base. The name is small, on the left.

## What each file is for

`X` is A, B or C.

| File | What it is | Where it goes |
|---|---|---|
| `icon_X_512.png` | The store icon. A full square, no see-through pixels. | Play Console > Store listing > App icon |
| `icon_X_fg_432.png` | The icon's front layer (the subject on a see-through background) | `export_presets.cfg`, line 57: `launcher_icons/adaptive_foreground_432x432` |
| `icon_X_bg_432.png` | The icon's back layer (sky and light, no see-through pixels) | `export_presets.cfg`, line 58: `launcher_icons/adaptive_background_432x432` |
| `icon_X_192.png` | The old-style icon for Android 7 and older, corners rounded | `export_presets.cfg`, line 56: `launcher_icons/main_192x192` |
| `icon_A_mono_432.png` | Optional one-colour layer for Android 13 "themed icons". A stand-in, icon A only. | `export_presets.cfg`, line 59: `launcher_icons/adaptive_monochrome_432x432` (or leave it empty) |
| `feature_A_1024x500.png`, `feature_B_1024x500.png` | The store banner ("feature graphic") | Play Console > Store listing > Feature graphic |
| `splash_logo.png` | The boot logo on a see-through background | `project.godot`: `application/boot_splash/image`, with `application/boot_splash/bg_color` set to the navy `#070c18` |
| `splash_logo_on_navy.png` | The same logo on the navy | Anywhere that cannot show a see-through picture |

Notes for wiring:

- A phone shows only the middle 288 pixels of the two 432-pixel layers and cuts them to its own shape (round, rounded square). Each subject sits inside the middle 264 pixels, which no phone cuts.
- The boot logo is 720 pixels wide. If it looks too wide on a phone, set `application/boot_splash/stretch_mode` so the picture is not stretched. Not tried in an exported build.
- `export_presets.cfg` lines 71 to 74 (`splash_screen/...`) are Android's own start-up screen. No pictures were made for those. Setting its background colour to the same navy would avoid a black flash.

## My pick

**Icon A**, with **Banner A** on the store page.

- At 48 pixels, A is the only icon that still shows a face. It is one round shape in three colours: white helmet, orange beak, dark blue sky.
- B is the cleanest shape, but it could belong to any space app. Nothing in it says "characters".
- C turns into an orange smudge at 48 pixels. A whole figure is too much for an icon.
- Banner A shows three heroes and the name large. Banner B shows the real game and works as a second choice or for adverts.

One thing to know: the game's first hero is Rook, but his dark armour disappears on a dark sky at icon size. That is why the icon uses Frost.

## The size rules, checked on Google's pages

- **Store icon**: 512 x 512, 32-bit PNG, at most 1024 KB. Fill the whole square: Google rounds the corners itself (30% of the icon's size) and adds the shadow. No badges or words about ranking, price or deals.
- **Feature graphic**: 1024 x 500, JPEG or 24-bit PNG with no see-through pixels. Keep what matters in the middle. No words like "Best", "#1", "Free", "New". Avoid a picture that is mostly white, black or dark grey. Do not make it a copy of the icon.
- **Adaptive icon**: two layers of 108 x 108 dp (432 pixels at the sharpest screen size). The subject is at most 66 dp (264 pixels) wide; the outer 18 dp on each side is for the phone's mask.

Sources:

- https://support.google.com/googleplay/android-developer/answer/9866151
- https://developer.android.com/distribute/google-play/resources/icon-design-specifications
- https://developer.android.com/develop/ui/views/launch/icon_design_adaptive

Every file here was checked for its pixel size, its colour depth and its see-through pixels.

## How to remake them

From the project folder, with an `override.cfg` that sets a separate save folder (the usual rule for dev runs):

1. `godot --headless --path . --script res://tools/dev/store_art/prep.gd`
   Cuts bigger versions of a few pictures into `tools/dev/store_art/_cache/` (not in git).
2. `godot --path . --script res://tools/dev/store_art/render.gd`
   A window pops up for a second. Writes every picture in this folder.
3. `godot --path . --script res://tools/dev/store_art/sheet.gd`
   Makes one contact sheet of all candidates. Set `SHEET_OUT` to choose where it is saved.

To move or resize something, change the numbers in `render.gd`. Icons are laid out in shares of the icon's width, banners in pixels. The name is `GAME_NAME` at the top.

## What a painted, purpose-made icon would do better

- **It would be built for 48 pixels.** These are menu pictures reused. Frost's frost crystals and thin light lines vanish at icon size. An icon painted for the job has a bigger face, thicker shapes and a strong light on the edge.
- **One light for everything.** Hero, planet and sky were each lit on their own, so the light on Frost does not match the planet behind him.
- **Sharper source.** Frost's bust picture is 512 pixels, used at almost full size. Her frame cuts the shoulders, so they fade out at the sides.
- **Action poses.** In Banner A all three heroes stand the same way, weapon up, facing us. A painted banner would have them overlap and move.
- **One style.** Banner B puts the 3D-style hero next to the older painted bugs.
- **A real one-colour icon.** `icon_A_mono_432.png` is cut out by brightness and looks like a stencil. A proper themed icon is a flat drawn shape.
- **Rook on the icon**, lit so he reads on a dark sky.

None of this has been looked at on a phone or uploaded to the Play Console.
