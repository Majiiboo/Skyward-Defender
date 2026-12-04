# Luna's job 7 in the fight: the base's powers and the hero's cast

Brief: branch luna-refs, "luna/7 base powers, casts, supply drop, enemy marks/BRIEF - base powers, casts, supply drop, enemy marks.txt".
Her renders are in `art_src/fx7/`. Parts A (base powers) and B (the cast flare and aura) are now in the fight.
Only the pictures changed. No damage, timing, radius, cooldown or balance number changed, and the fight screen
has no new text.

## What each picture replaced
| Moment | Before | Now |
|---|---|---|
| **Core Pulse**, any pulse | a thin drawn circle leaving the core | her **core_pulse_wave** (white, tinted in the pulse colour), drawn as light at the same size and speed (21 to 171 px radius over 0.6 s). The nova burst on top stays as it was. |
| **Fortress, Bastion Burst** | the nova ring, 520 to 1560 px | her **bastion_wave**: the steel arc rises off the core, 260 to 760 px wide over 0.8 s, fading |
| **War Machine, Missile Barrage** | eight nova blasts on the bugs (no missile was ever drawn) | twelve of her **missiles** fly from the core to their bugs, one after another (0.04 s apart, 0.25 s each). The flame flickers through her three **missile_flame** frames, and her **missile_blast** goes off where each one lands, at the old blast's size (46 px growing x1.8 over 0.35 s). The damage still lands the moment the pulse fires, as before, so a bug can die just before its missile arrives. |
| **Lifeline Surge** | two nova rings tinted green (one on the hero, one on the core) | her green **lifeline_wave** in both places, its ring as wide as the old ring, in her own colours |
| **Starfall, Nova Burst** | Luna's white-gold nova ring | the same ring, plus her **nova_star** flaring over the hero (300 px growing x1.5 over 0.7 s) |
| **Prospector, Gold Rush** | the nova ring tinted gold, 520 to 1560 px | her **gold_burst** ring of glints, about 290 px growing to 570. At the old ring's size her glints blew up into blurry blobs (`prospector.png`), so it is smaller (`prospector_after.png`). |
| **Every hero's ability** | a nova ring and a spark burst on the hero | the same, plus her **cast_flare** (three frames, 0.45 s, 150 px tall, 110 for a wingmate's assist) bursting up from his feet in his element colour, and her **power_aura** looping (four frames, 12 a second, 104 px wide) round him for 1 s, or for the whole of a timed move (Volley, Phase Storm, Night Watch, Mirror Image). The aura is for the hero you fly, not the wingmate. |

If a picture is missing, that moment falls back to exactly what was drawn before. This was checked: with `fx/base/` and
`fx/cast/` moved away, smoke passed and the captures showed the old nova blasts (`war_machine_without_pictures.png`,
`cast_without_pictures.png`).

## Not wired yet
- **supply_pod_open**: it is cut (`fx/supply/pod_open.png`) but NOT shown. The falling supply drop is still the Uncommon
  chest picture, so a drop pod opening after a closed chest would not match. Also, the reward choice covers the screen
  straight after the crate breaks. Show it when her closed `supply_pod` and its damage stages arrive.
- Not painted yet, so not cut: execute_slash, supply_pod / supply_pod_hit, core_crack / core_blast, every enemy mark.

## How it was cut (`tools/cut_fx7.gd`, built on `cut_fx6.gd`)
- Light pictures: the background grey is taken off and the light stays on black, for the additive layer. The pulse
  wave, lifeline wave, nova star, gold burst and missile blast are each cut to a square round the canvas middle
  (512 px; the blast is 128). The bastion arc is cut to its lit part (512 wide).
- Frame sets (missile flame, cast flare, aura) are cut to one box round all frames, so nothing jumps between frames.
- Solid pictures (missile, opened pod): black is keyed to see-through (`_solid`) and cropped tight. The missile is
  96 px long and drawn 40 px on the normal layer over the bugs; its flame is drawn as light.
- Code: `battle.gd` `_fx7_load`, `_fx7_pic`, `_fx7_add`, `_fx7_missile`, `_draw_fx7` (light) and `_draw_fx7_solid`
  (missiles). There is a new capture hook: `CAP_CALL="_dbg_fx7|<what>"`, where what = plain, fortress, war_machine,
  lifeline, starfall, prospector or cast. It repeats every 1.5 s, with six still bugs on screen.

## Captures (captures_review/fx7/, git-excluded)
`src_sheet.png` (her renders), `plain.png` + `plain_zoom.png` + `plain_zoom2.png` (Core Pulse wave), `fortress.png`,
`war_machine.png` + `war_zoom.png` (missiles; the flame sat a little low) + `war_zoom_after.png`, `lifeline.png`,
`starfall.png`, `prospector.png` (glints too big) + `prospector_after.png`, `cast.png` + `cast_zoom.png`, and the two
`*_without_pictures.png` fallbacks.

## Tests
- SMOKE OK, with and without the pictures.
- modes_check: MODES OK 78 of 78.

## Not checked
- A phone: frame rate with twelve missiles and their flames, and how the light reads on a small screen.
- A real fight by hand. The captures use a debug hook on a test save (stage 26, still bugs), not a played stage.
- The Core Pulse wave is partly hidden by the nova burst that fires with it. Both are kept; whether the wave alone
  reads better is Rudy's call.
- The missiles land up to about 0.7 s after the damage (the salvo plus the flight), so a bug can die before its missile
  arrives. Making the damage wait for the missile would change gameplay, so it was not done.
- The aura's ring sits round his feet (her ring is drawn in perspective). If it should sit higher, change one number:
  `+ 16.0` in `_draw_fx7`.
- The colours of the white pictures for every hero's element were not each looked at. Only Rook (energy blue) was captured.
- The sounds are unchanged.

## Fixed after review
- **War Machine missiles landed on empty sky or behind their bugs.** The damage is still done at the press, as
  before (no number of the power changed). Now:
  - each missile **follows its bug** while the bug lives, and keeps the last spot if the bug is finished first
    (`_fx7_step`, the missile keeps its bug in `"e"`);
  - the salvo is **quicker**: 0.015 s apart and 0.18 s of flight (was 0.04 and 0.25), so the twelfth missile lands
    about 0.35 s after the press (was about 0.69 s); a bug the barrage finishes pops at most that long before its
    missile arrives;
  - only the **first two missiles on the same bug burst** (`"blast"`): a lone boss no longer stacks twelve additive
    bursts into a white spot.
- New capture hooks: `CAP_CALL="_dbg_fx7|war_one"` (all twelve missiles on one still bug, as on a boss) and
  `"_dbg_fx7|war_moving"` (six bugs that keep flying). Looked at: `captures_review/fx7fix/war_machine*.png`,
  `sheet_war_one.png` + `one_zoom.png` (one soft burst on the bug, not white), `sheet_war_moving.png` (bursts sit on
  the moving bugs).
- SMOKE OK; MODES OK 78 of 78.
- Not checked: a real boss fight (the capture uses one plain bug with a lot of health), a phone.
