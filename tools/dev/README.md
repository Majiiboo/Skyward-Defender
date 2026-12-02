# Dev helpers (headless Godot scripts used while building and checking)

Godot: C:\Users\rudyd\Desktop\Godot_v4.7.2-stable_win64_console.exe (call it G below).

- `bump_build.sh N`: sets build 1.0-devN in export_presets.cfg, CLAUDE.md and README-RUDY.md.
- `contact_sheet.gd`: images side by side on grey. Env: CDIR (folder), CFILES (comma list),
  CW (cell width px), CCOLS (columns), OUTP (output png). `G --headless --script tools/dev/contact_sheet.gd`
- `crop.gd`: crop + scale several frames side by side. Env CROP="out x y w h scale in1 in2 ...".
  Use Windows paths (C:/...) inside the env value.
- `gaps.gd`: prints empty column runs of a picture (GF=path): checks that Luna's tiers don't touch.
- `montage.gd`: MONT="dir out cols x y w h scale f0 f1 ...".

Screen captures of a scene: write a small SceneTree script that writes a test save and
changes scene, put override.cfg = tools/sim_override.cfg + "[display] window/size/mode=0"
next to project.godot (the sim save folder, so the real save is never touched), run
`G --path . --script that.gd --write-movie out/f.png --quit-after N`, then delete override.cfg.
- `smoke.gd`: loads every script and runs rule checks (energy, gear rarity/merging/drops,
  loadouts, card pictures). `G --headless --path . --script res://tools/dev/smoke.gd`; exit 1 on failure.
  Run it before every build.
- `capture.gd`: screenshot of a menu page with a made-up save (save_rich.json) in the sim save
  folder; CAP_AUTOPICK=1 + CAP_SCENE=res://battle.tscn + --write-movie x.avi --quit-after N = a
  battle movie that picks its own cards (pull frames with ffmpeg). Headless runs with sound end
  with "N ObjectDB instances leaked": audio playbacks the dummy driver never closes, harmless.
  folder. Env CAP_SCENE, CAP_PAGE (Gear tab), CAP_WS (Workshop sub-tab), CAP_SAVE; see the file head.
- `turn_capture.gd`: the pilot alone, swinging his aim left to right over a second (checks the
  turn-around). `bug_capture.gd`: the four Hive bugs drawn large and animating (tune EnemyRig
  part placement). Both via --write-movie like capture.gd.
- Art cutters for Luna's parts: tools/cut_parts_r1.gd (animation parts round 1), tools/cut_turn.gd
  (pilot turn frames, kept aligned on one canvas per suit), tools/cut_turret_light.gd (the glow
  cut out of each turret picture). Run each headless, then `G --headless --import --path .`.
- Chains that end in a commit must stop on "SCRIPT ERROR": capture the smoke output and exit
  before committing (dev162 shipped a parse error for one commit when a chain did not).
- `menu_probe.gd`: the MENU smoothness probe (2026-12-01). Opens Home in a window with save_rich.json, taps every
  bottom tab and opens the full pages through Flow, twice, and prints per change the worst frame and every frame
  over 25 ms (f<n>:<ms>, n = frames after the tap). Needs a window and an override.cfg with its own save folder
  (the command is at the top of the file). MP_ALONE=1 times only the first-ever Heroes page load.
  It "touches" every frame so PerfIdle's 30 fps rest does not read as stutter.
