# Ready for Luna's job 6: the newer heroes' abilities, the boss explosion, the menu shadows

Brief: branch luna-refs, "luna/6 abilities, boss blast, menu shadows/BRIEF - abilities, boss blast, menu shadows.txt".
Her pictures do not exist yet. Until they do, the fight looks exactly as today (checked with a capture before and
after the change: the same stand-in shapes for every ability; smoke prints that no job-6 picture is loaded).
No damage, duration, radius, slow, timing or balance number was changed: pictures only. No text on the fight screen.

## What happens when her pictures arrive

1. Put her files, under the names in the brief, in `art_src/fx6/` (.png or .webp both work):
   `avalanche_front_0..2`, `ink_cloud_0..2`, `roar_wave`, `junk_fall`, `mirage_phantom_0..1`, `night_watch_ring`,
   `boss_blast_0..5`, `boss_shock`, `boss_debris`, `shadow_sheet_top`, `shadow_card`, `press_glow`.
2. Cut: `godot --headless --path . --script res://tools/cut_fx6.gd`, then `godot --headless --import --path .`.
   A file not there yet is skipped with a line ("not delivered yet, skipped"); nothing else changes.
3. That is all. The game picks each picture up the moment its file exists (loaded once a run, `battle.gd _fx6_load`),
   each one on its own: a half-delivered set mixes her pictures with the stand-ins of the rest.
   - **Avalanche (Tundra)**: her band repeated sideways across the sky, its bright front on the code front, the powder
     trailing down the same ~150 px; it drifts sideways slowly and cycles her three frames at 10 a second while the
     wall sweeps up over its 0.7 s.
   - **Ink Cloud (Inkwell)**: the same nine drifting blots, each one of her three blots (blot 1, 2, 3, 1, ...), as wide
     as the code blots, slowly turning, fading in and out as the code blots did, for the cloud's 4 / 6 s.
   - **Roar (Blaze)**: her half ring, its bottom middle on Blaze, as wide as the outer code arc as it opens over 0.6 s,
     fading the same way.
   - **Junk Storm (Patch)**: each falling piece is her scrap, nose first along the same fall line, its streak where
     the code streak was (62 px tall).
   - **Mirror Image (Mirage)** and the **Echo Shot decoy** (it shares the phantom look): her foxfire figure, 56 px
     tall where the stand-in shape stood, flickering between her two frames, with the stand-in's pulsing / fading.
   - **Night Watch (Orbit)**: her ring round him, as wide as the code ring (x1.3 for the feathers outside it), turning
     slowly, pulsing with the code ring's size.
   - **A planet boss falling**: the slow chain of bursts across her body is unchanged. At the final burst her six
     blast frames play over 0.9 s (the old burst's longest light: its last ring) in place of the five novas, growing
     to 640 px; her shock picture replaces each of the three wide rings (same sizes, same fade); every fifth thrown
     piece of the burst (8 of 40) is one of her four debris pictures, turning as it flies, the rest stay dots. The
     same random numbers are drawn, so the loot rain and everything after are as today.
   - **Menu shadows**: cut only, to `ui/shadow_sheet_top.png`, `ui/shadow_card.png`, `ui/press_glow.png` as WHITE on
     transparent masks (alpha = how bright she painted it), so the menu motion work can tint them. Nothing uses them yet.

## How the cutter treats her pictures (tools/cut_fx6.gd, built on tools/cut_fx5.gd's keying)
- Every picture: the background grey taken off, light on black (the fight's additive light layer).
- Avalanche: the whole canvas width (her left and right edges meet), the rows lit in any frame (one band for all
  three, so the front does not jump), 512 px wide.
- Ink blots: each in a square round what is lit, 256 px. Roar and junk: cut to what is lit (512 / 96 px).
- Phantom: one box round what is lit in both frames, 128 px tall. Night Watch ring: a square round the canvas middle.
- Boss blast: one square round the canvas middle holding all six frames (like the death pop), corners faded, 512 px.
  Shock: a square round the middle, 512 px. Debris: the four separate pieces (cut_fx5 `_four`), 64 px each; if
  they touch, the canvas is cut in quarters and it says so.
- Shadows: sheet top = whole width, lit rows, 512 wide; card = square round the middle; press glow = lit part.

## Tests
- Smoke (`_check_fx6_prep`): the cutter loads; each ability / blast / shock / debris picture is loaded only when its
  file exists (it prints what is in). SMOKE OK without the pictures and with throwaway ones.
- Capture hook `CAP_CALL="_dbg_fx6|abil"` (every ability at once, again every 0.5 s, no damage), `"_dbg_fx6|watch"`
  (Night Watch's ring), `"_dbg_fx6|boss"` with `CAP_SET="stage=30"` (a planet boss falls at once, in the middle).
- Throwaway test: other fx pictures (nova, merge_ring, merge_shock, shooting_star, pop, impact, gravity_ring,
  merge_flash) were copied in under her names, cut with the new cutter, and captured: avalanche band tiled across
  the top, ink blots, roar ring, junk pieces, Night Watch ring, the boss blast frames growing and the shock ring all
  drew from pictures. All throwaway files (art_src/fx6, fx/ability, fx/boss/blast/shock/debris, ui shadows) were
  removed before the commit, re-imported, smoke and a capture again showed today's stand-ins.

## Not checked
- Her real pictures (they do not exist). Once they come: look at each moment in a fight. The sizes above are guesses
  against the stand-ins: if a picture reads too big or small, one number each in battle.gd (`_hk_draw`: 178 band
  height, x2.2 blot, 62 junk, x1.3 ring; `_hk_phantom_pic`: 56; `BOSS_BLAST_PX`, `DEBRIS_PX`).
- The roar picture is anchored with its BOTTOM middle on Blaze: if she paints the half ring with room under it, the
  wave will start above him.
- Ink smoke on the ADDITIVE layer can only add light: her deep violet will read as a violet glow, not a dark cloud.
  Same as the stand-in; if it must darken the sky it needs its own normal-blend layer (ask Rudy after seeing it).
- The debris pieces live 0.4 s like the burst's dots (they are those dots): they may be barely seen.
- A phone (extra pictures: nine 150 px blots, a 640 px blast).
- The phantoms beside Mirage in a real fight (captured only with throwaway art that was not a figure).
