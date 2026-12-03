# Ready for Luna's job 5: the death pop and the shots of Orbit, Tundra, Inkwell and Blaze

Brief: branch luna-refs, "luna/5 death pop and shots/BRIEF - death pop and the four new heroes' shots.txt".
Her pictures do not exist yet. Until they do, the fight looks exactly as today (checked with a capture: the thin
ring and the dots on every enemy death, the code-drawn shots).

## What happens when her pictures arrive

1. Put her files, under the names in the brief, in `art_src/fx5/` (.png or .webp both work):
   `death_pop_0..4`, `death_sparks`, `orbit_lance/hit/bits`, `tundra_boulder/burst/hit/bits`,
   `inkwell_stream/stream_end/hit/bits`, `blaze_ball/hit/bits`.
2. Cut: `godot --headless --path . --script res://tools/cut_fx5.gd`, then `godot --headless --import --path .`.
   A file not there yet is skipped with a line ("not delivered yet, skipped"); nothing else changes.
3. That is all. The game picks each picture up the moment its file exists:
   - **Every enemy death** plays her five pop frames over the same 0.4 s the ring lasted, as big as the ring grew,
     tinted the same colour, on the light (additive) layer like fx/impact.png. Its sparks fly the same way, each
     one of her four spark pictures turned the way it flies. Only enemy deaths: other bursts (hero hit, gems,
     bosses' own effects) keep the ring and dots for now.
   - **Orbit's sniper round**: her feather tracer over the same length as the code tracer.
   - **Tundra's ice shell, Blaze's flame-claw**: drawn like Frost's boulder and Ember's fireball (same sizes); the
     claw still leans left or right like the code claws.
   - **Inkwell's stream**: her ribbon and splashing front, exactly like the first six's streams.
   - **Hits, bursts and bits** of all four: through the same code as the first six.

## How the cutter treats her pictures (tools/cut_fx5.gd)
- Pop: one square round the canvas middle that holds the lit part of all five frames (the same square for each,
  so the burst never jumps), saved 256 px. Sparks and bits: the four biggest separate shapes on the canvas, read
  top row first, left to right, each 64 px (like fx/shots/*_bit_*). If they touch and fewer than four are found,
  it cuts the canvas in quarters and says so.
- Shots: the same squares, keying and sizes as tools/cut_shots.gd uses for the first six, turned so the point
  faces right. The lance is cut to what is lit and turned the same way.

## Tests
- Smoke (`_check_fx5_prep`): the cutter loads; an enemy death without the pictures is today's ring and 7 dots
  (with them: her pop, no ring, 7 sparks); a shot picture is only used when its file exists; every shape of the
  four heroes (pellet, ball, stream, boulder, lance, normal and big) plus their streams really draws. SMOKE OK
  without the pictures and with throwaway ones.
- Throwaway test: Frost's and Ember's shot renders were copied in as her files, cut with the new cutter, and a
  fight captured (capture hook `CAP_CALL=_dbg_fx5`: a row of deaths at each stage of the pop). The frames played,
  tinted, and the sparks showed. All throwaway files were removed before the commit.

## Not checked
- Her real pictures (they do not exist). Once they come: look at a fight. The pop is drawn as big as the ring's
  LAST size all through its 0.4 s (the ring started small), so her biggest frame should fill her canvas less
  than the first-six shots do, or the pop may read too big; if so, one number in battle.gd `_draw_death_pops`.
- The lance's height comes from her picture's own shape: a wide feather would draw wide.
- The spark split on her real sheet, and Inkwell's stream strip width (cut_shots.gd narrows some elements'
  strips; Inkwell uses the default until seen).
- A phone (extra draw calls on a crowded screen: a pop and up to 12 sparks per death are pictures now).

## Orbit's shot made visible (2026-12-03)
Report: in a recorded fight Orbit's shot read as a long thin violet line from him to a bug with a small white
flash at the hit, and Luna's feather was not seen.

What it really was (measured with a temporary print in `_fire` and in the Satellite's tick, removed again):
- **Orbit never fired in that recording.** The capture (`CAP_SCENE=res://battle.tscn`, AUTO off) plays the fight
  in MANUAL, and in MANUAL he fires only while a finger is down. `_fire` was not called once in 5 seconds.
- **The violet line is the drone's beam**, not his round: `_draw_drone_light` in battle.gd draws `_drone_beam`
  (set near battle.gd line 5617: colour (0.8, 0.5, 1.0), 0.18 s, a 3 px line with a 1 px white core) from the
  drone, which flies just beside him, to the bug it hits. The small violet ring at its start is the drone; the
  white flash at the far end is the drone's hit. The test save (tools/dev/save_rich.json) has a drone on.
- With AUTO on (`CAP_SET="auto_on=1"`) he fires his sniper round once a second (`shape=lance key=orbit`), and
  all of Luna's pictures already show: `Shots._draw_lance` draws `fx/shots/orbit_lance.png` (about 171 x 52 px
  on the 480-wide screen, point first, her blue-gold trail behind), `orbit_hit.png` bursts as a star splash at
  the hit and `orbit_bit_0..3` fly off as feathers, through the same `_shot_fx` path as the first six.

So no game code was changed: his shot already draws as her pictures, and the drone's beam is the drone's look.
Pictures: captures_review/orbit_shot_before.png (the reported recording: no shot of his, the drone's violet
beam), captures_review/orbit_shot_after.png (the same fight with AUTO on: the feather flying up, the star splash
and the feather bits at the hit).

To record his shot next time, add `CAP_SET="auto_on=1"` to the capture line (frames ~120-160 show a round fly
and land).

Not checked: a phone; MANUAL play with a real finger (same `_fire`, so it should look the same); whether the
drone's violet beam beside Orbit's blue feather reads as his shot to a player (a taste question for Rudy).
