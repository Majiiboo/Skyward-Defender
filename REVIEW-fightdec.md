# Fight decisions of 2026-12-03: red glow on tougher bugs, bigger Thornwing

## 1. Tougher bugs glow red
Your decision: tougher bugs should glow red so you can tell them apart.

- **Where:** every fight where the bugs are tougher than normal:
  - an **Elite** stage (all of its bugs are tougher, so all of them glow)
  - in an Expedition: an **elite fight**, a **Champion** stop (its waves and its mini-boss), and an **Enraged pack** platform (the red one on the board)
- **Look:** a soft red light behind each bug's own picture. It shows as a red rim around the body and pulses slowly, with each bug on its own beat. The bug picture itself is not tinted. Bosses and mini-bosses in those fights get the same light, sized to how big they are drawn.
- **Unchanged:** ordinary fights, Horde, Boss Rush, events, daily and trials. The armoured, shielded, booster and healer variants already have their own marks, so they were left alone.
- No new text on the fight screen. Each bug costs one small picture that groups with the others, and nothing new is created each frame.
- Code: battle.gd `TOUGHER BUGS GLOW RED` (`_tough_fight`, `_draw_tough_glow`, settings `TOUGH_GLOW_*`).

## 2. Thornwing drawn bigger
- stage_data.gd: Thornwing size 104 -> 120. A new `hit_size` of 104 keeps **its hit circle exactly as before**. battle.gd now reads `hit_size` when an enemy has one, and only the Thornwing has it.
- At its old height, the bigger body put its tail against the boss bar. It now hovers 28 px lower (`THORN_HOVER_DROP`), and the tail clears the bar by about 9 px. Its angry phase is still 80 px lower again, as before.

## Pictures (captures_review/fightdec/, 480x1040)
- `before_elite26.png` / `after_elite26_glow.png`, `after_elite26_glow_b.png`: Elite stage 26, before and after.
  On the first attempt the glow was solid red discs. It was softened to the light rim you see now.
- `before_thornwing.png` / `after_thornwing_120.png`: stage 5 (normal, no glow), Thornwing 104 vs 120.
- `after_elite_thornwing_glow.png`: Elite stage 5, the Thornwing with its red light.

## Checks
- Smoke: SMOKE OK. Long check (modes_check.gd): MODES OK, 78 of 78.

## Not checked
- An Expedition Enraged pack or Champion fight was **not captured**. Those fights use the same small check (`_run_kind()` and `Runs.raged`), but nobody has seen them.
- Not seen on a phone. On a phone, check that the pulse reads but does not distract, and check the frame rate with 40+ glowing bugs.
- No balance sim was run. Two small effects: the Thornwing sits 28 px lower, so it is a touch closer to the hero, and with a slightly bigger body its spines start from a tip a little lower down.
