# The win pose (2026-12-04)

## What it does now (plain English, for Rudy)
When you WIN a fight, your hero now stands behind the result card: Luna's showcase pose rises up from
behind the card's top edge, gives one small proud bounce, and stays there, head and chest over the card.
- It is the pose of the look he wears: his basic pose, his tier 3 pose once evolved (5 stars), or a skin's
  own pose (Neon Runner, Ceremonial ...). Same rule as the Heroes page (PilotRig.pose_path).
- Only on wins. A lost fight (BASE LOST, HERO DOWN, LIFE LOST ...) looks exactly as before.
- No new text. Nothing of him is ever drawn over the card: the card's top edge cuts him off, so he reads as
  standing behind it. Rewards, stars, lines and buttons are untouched.
- To make room, a win card now sits lower on the screen (nearer your thumb), still at least 12 px above the
  bottom. A loss card stays where it was.

## How (for the next session)
- battle.gd, "THE WIN POSE" section after `_end_place`: `_win_pose_warm()` loads the texture at the stage start
  (called right after `PilotRig.set_gear` in the stage set-up; kept while the path is the same), never on
  the win frame. `_end_place(..., won)` moves the card down to give up to WIN_POSE_ROOM (200 u) under the
  HUD bar (HUD_H + WIN_POSE_TOP), and `_win_pose_show` puts a clipping Control (the room over the card) with
  one TextureRect in it, behind the card, over the dim.
- Size: WIN_POSE_SHOW = 0.72 of his figure (head to soles, HeroFeet.span) shows over the card; WIN_POSE_HEAD
  (12 %) of the room is left over his head for the spring's overshoot; a pose wider than the screen is
  shrunk to fit. Less than WIN_POSE_MIN (96 u) of room (a tall card on a short phone, or a card that already
  scrolls): no pose at all.
- Motion: two springs through the Motion autoload (`UIKit.mo()`, because battle.gd also compiles in
  `--script` test runs where the `Motion` name does not exist): position:y with POP (one soft overshoot,
  settled in about 0.27 s), modulate:a with FADE. It starts WIN_POSE_WAIT (0.18 s) after the card, from a
  one-shot SceneTreeTimer (no tween). Reduced motion: the springs jump. battle.gd is outside the motion
  lint (LINT_SKIP); the ratchet file is unchanged.
- Not in the Try window (`_preview`): no pose loaded.

## Checked
- Captures (captures_review/winpose/, git-excluded; `cap.sh <save> <height> <out>`, saves from `mk_saves.sh`):
  Rook basic, Frost tier 3 pose (6 stars), Blaze in Neon Runner, Rook in Ceremonial; each at 480x960 and
  480x1040 (Ceremonial at both over two runs), and a loss at both sizes (no pose, card where it was).
  `sheet_finals.png` = all of them; `sheet_motion_rook.png` = the rise, frames 18-79 (rises over ~8 frames,
  one small bounce, settled by about frame 34 at 60 fps).
- Looked at every final frame: he never covers the card, the HUD bar or the buttons; his head stays under the
  LV line; the cut line is the card's top edge.
- smoke.gd: SMOKE OK. modes_check.gd: MODES OK, 78 of 78 (own save folder skybound_sim_winpose).

## Not checked
- A phone. The frame cost is one textured rect and two springs for ~0.3 s; the texture (about 450-570 px
  wide, 620-630 tall) stays in memory for the whole fight (a few MB of VRAM at most).
- Very tall win cards (an area boss with trophy + many loot rows + damage list) at 480x960: by the rule they
  get a smaller pose or none; not captured.
- The captures win at wave 1 (`_dbg_win`), so the fight's dimmed "WAVE 1" banner shows behind his head. A real
  win comes after the last wave, when that banner is gone; not seen in a real played win.
- Borrowed art (a hero drawn from another hero's pictures, PilotRig.hero_tint): every hero has his own art
  now, so the pose is drawn untinted, like the Heroes page.

## Taste questions for Rudy
- Bigger or smaller? (WIN_POSE_ROOM 200 / WIN_POSE_SHOW 0.72.) A whole-body pose would need the card much lower.
- A soft glow behind him (his element colour, as the Heroes page halo for evolved heroes)? Left out to keep it
  quiet.

## Fixed after review
- A win card too tall for the pose was still pushed down. `_end_place` moved the card to its low place
  BEFORE checking the WIN_POSE_MIN room, so a tall card on a short phone (for example AREA COMPLETE with
  trophy, loot and damage list on a 480x853 phone) dropped about 100 px to the bottom edge with an empty
  band above it and no hero. Now the lower place is worked out first and used only when the pose really
  shows; a win card with no pose keeps the old centred place (0.46), exactly as before the win pose.
- Re-captured (captures_review/winposefix/, git-excluded; Rook, `_dbg_win`, card about 568 tall):
  480x960 unchanged (pose, card top 300); 480x790 small pose (about 110 of room); 480x740 no pose and the
  card centred (top about 79; before the fix it sat at about 160 with an empty band over it).
- smoke.gd: SMOKE OK. modes_check.gd: MODES OK, 78 of 78 (own save folder skybound_sim_winposefix).
