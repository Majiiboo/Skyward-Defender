# Audit: the fight's feel and the bosses' tells (au_fight, 10 Dec 2026)

Audit only: no game code was changed. Measured against today's Home and Heroes pages, DESIGN-BAR.md, and the
principle agreed today for the Thornwing: "the body tells what is coming" and what you see is what hurts.

## How it was looked at

- Every one of the twelve bosses and mini-bosses was put into a real fight (battle.tscn, 480 x 960, Rook on AUTO,
  hero level 40) and each attack of its round was forced in turn; six pictures per attack (0.45 s to 3.8 s after the
  attack was called), plus the attack again under half health. About 390 pictures, joined into rows of six.
- Four ordinary fights were photographed every half second from start to end card: stage 2 with a strong kit (a
  win), stage 4 with a new player's kit, stage 27 with a mid kit, stage 50 with a weak kit (a loss).
- Pictures are in captures_review/au_fight/ (rows of six in captures_review/au_fight/sheets/). The scratch capture
  script is out/au_fight_cap.gd (out/ is not in git).
- Already decided or being built, so NOT re-reported here: the Thornwing's gas in place of the vine wall, the boss
  marks at half and a quarter health, Rook's fight figure (torso, jetpack), the first minutes, card pick pacing,
  sound. Combat Pass 3 and 4 (COMBAT-PLAN.md) are named where a finding is already in that plan.

## Not checked

- A phone in the hand. Everything is from a PC window at 480 x 960; "readable on a phone" is judged from line
  widths and contrast in the pictures, not from a real screen.
- Sound and phone buzz: not heard, not felt.
- Motion between pictures: the pictures are half a second apart, so smoothness (hero bank, recoil, the stars on the
  win card arriving) was read in the code, not seen.
- Only Rook was flown. The other 17 heroes were not looked at.
- The Wrecker's forced "special" did not fire: it was busy with its own dive to the base, so its burst was read in
  the code only. The broods (hatching, escorts) were held off in the boss pictures so the attacks could be seen.
- The boss entrance pictures have the stage's three-star card over them: that is my test calling the boss at the
  first second, not something a player sees.
- The Home reference pictures have a pop-up over them (daily gift, new hero); the Heroes page is the clean reference
  (ref_heroes_rich.png).
- Horde, Boss Rush, Expedition fights and the set-piece stages were not captured.

## The twelve bosses, attack by attack

All planet bosses share one round: AIM, FAN, AIM, SPECIAL, BASE, FAN (plus their brood). Mini-bosses: FAN, AIM, FAN,
SPECIAL. The Thornwing and the Salvage Queen have their own rounds.

The three shared attacks (every boss):

| Attack | The tell | Is the danger shown, does it match | Code-drawn mark | On a phone |
|---|---|---|---|---|
| AIM | A ring closes on the hero and follows him 0.8 to 1.15 s, stops, 0.3 s later the shots come. A line from the boss. | Yes, and it matches: the stopped mark is where the shots go. | All code (STANDINS S11). | Weak. The line is 1 to 1.6 px and the ring 1.6 px, in the boss's colour over a dark outline, so on Hive and Sentinel it reads dark maroon. |
| FAN | A glow gathers at the mouth or hands for 0.6 s with a ring closing on it. | The shots are the danger; nothing shows how wide the fan will be. | Luna's glow + a code ring. | Fine: the shots are slow (135 px a second) and painted. |
| BASE | The same mark, on the dome, then five shots at it. | Shown, but see finding 6: it is nearly invisible on the base's picture and the player can do nothing about it. | All code (S11). | Poor (b10_hive_mother_4base_0.png). |

Each boss's own move:

| Boss (stage) | Own move | Tell: how long, what moves, what lights | Danger shown and matching | Body tells it? | On a phone |
|---|---|---|---|---|---|
| Thornwing (5, mini) | Spine fan; poison wall (becoming gas) | Rears back 0.65 s (fan) or 0.95 s (wall), claws spread, tail tip lit | Fan: yes. Wall: being rebuilt | YES: the only boss whose body does it | Good (sheets/b05_thornwing_1spines.png) |
| Hive Mother (10) | One slow poison glob (two when angry) | 0.6 s green glow at the mouth | The glob is the danger; it is one 18 px ball | No | The glob is small for a boss's own move (sheets/b10_hive_mother_3special.png) |
| Wrecker (15, mini) | Rivet burst; its dive to grab a pod | Burst: 0.6 s glow. Dive: the body itself goes down | Dive: yes | Partly (the dive) | The boss is small; at the base it sits half off the left edge (sheets/b15_wrecker_3special.png) |
| Salvage Queen (20) | Sweep: 8 to 10 rivets raked across the hero; three-rivet burst | 0.45 s, two small glows at her gun ports | Nothing shows which way the rake runs | No | Shots fine, tell too short and small (sheets/b20_queen_3special.png) |
| Smelter (25, mini) | Gout: six lava clumps at mixed speeds | Only the 0.6 s mouth glow | The clumps are the danger | No | Fine, shots are painted and big |
| Caldera Queen (30) | Lava rain: 7 to 9 across the whole sky | 0.6 s mouth glow | The shots are the danger | No | Good, reads at once (sheets/b30_caldera_3special.png) |
| Refractor (35, mini) | Spiral: 12 to 18 shards off its turning plates | 0.5 s, one glow on a plate | Yes | The plates turn anyway | Good |
| Monolith Queen (40) | Slash: a wide crescent, two or three in a row | 0.7 s: a blade lights, a line, and a ghost of the crescent where it will land | YES, the best in the game: the ghost is the size of what hurts | Half (the blade glows, it does not swing) | Good (sheets/b40_monolith_3special.png) |
| Tempest (45, mini) | Spokes: six shots outward, twice | 0.7 s: lightning runs round its ring | Yes | The ring lights | Good (sheets/b45_tempest_3special.png) |
| Stormheart (50) | A plasma ball grows in each claw, then they are thrown | 0.9 s: the balls grow in his claws | Yes. The ball is drawn about twice the size that hits (in the player's favour) | YES in effect: the danger grows in his hands | Good (sheets/b50_stormheart_3special.png) |
| Overseer (55, mini) | Pincer: a shot each side of the hero, then both at him | 0.7 s: two 1 px lines and two small rings | Yes, it matches | No | Poor: dark red hairlines on dark teal (sheets/b55_overseer_3special.png) |
| The Sentinel (60) | Beam: sweeps the sky once in 1.6 s | 0.9 s: one thin dark line from the eye showing where the beam STARTS | Only the start. Nothing shows which way it sweeps or where it stops (a third of the sky is safe, the player cannot know which third) | No | Poor: the last boss has the faintest tell (b60_prime_3special_1.png) |

Short version: three bosses tell with their body or their own parts (Thornwing, Stormheart, Tempest), one has a
perfect danger preview (Monolith), and the other eight tell only with a small code ring or a glow at the mouth
while Luna's painting stays still. The Sentinel family, the end of the game, is the hardest to read.

## Findings, ranked by what a player would feel most

### 1. A boss being shot turns white and pumps in size, all fight long
- Seen: sheets/b60_prime_3special.png (frames 5 and 6 the Sentinel is a white cut-out), sheets/b50_stormheart_3special.png,
  sheets/b40_monolith_3special.png, sheets/b20_queen_3special.png.
- Every hit makes any enemy shrink 16% and flash to 2.8 times its brightness for 0.12 s. On a small bug that is a
  good blink. On a boss that is hit many times a second it means Luna's biggest paintings are bleached for a large
  share of the fight, and a body 230 px wide jitters by about 35 px. It also hides the glow that warns of the attack.
- Smallest fix: for bosses only, cap the flash near 1.25 and the shrink near 3%; keep the full blink for ordinary bugs.
- Where: battle.gd _draw_enemy (the "flinch" block, HIT_FLINCH_T). Effort S. No art. No rule change.

### 2. Eight of twelve bosses do not move before they attack
- Seen: sheets/b10_hive_mother_3special.png, sheets/b20_queen_3special.png, sheets/b30_caldera_3special.png,
  sheets/b55_overseer_3special.png, sheets/b60_prime_3special.png.
- The principle agreed today is that the body tells. Today only the Thornwing rears. Every other boss holds still
  while a small ring closes at its mouth.
- Smallest fix, no new art: every boss already has an "open" pose (claws wide, plates out, arms apart, furnace
  mouth ajar) that the phase marks use through EnemyRig.posture. Feed the wind-up into the same pose: the body opens
  over the 0.6 to 0.9 s of the warning and snaps shut on the frame it fires. The warning times do not change.
- Where: battle.gd (_boss_attack sets a 0..1 wind-up from atk_w / sig / charge / lock; _draw_enemy passes it),
  enemy_rig.gd (draw_machine, draw_hive_mother: add it to the posture terms). Effort M. No art to start; if a pose
  reads wrong on one boss, that boss goes to Luna. No rule change.

### 3. The Sentinel's beam shows where it starts, not where it goes
- Seen: b60_prime_3special_1.png, sheets/b60_prime_3special.png, sheets/b60_prime_5specialRAGE.png.
- The last boss's own move is a sweep across the sky. The tell is one 1.2 to 2.4 px dark red line on a dark teal
  sky. The player cannot see the direction or the end of the sweep, so the safe third of the sky is a guess.
- Smallest fix: during the 0.9 s warning draw the whole wedge the beam will cross as a faint hollow fan (edge
  lines at start and end, a few thin arcs between), brightest at the start edge, and let the eye's iris turn toward
  the start. The beam, its speed and its hit stay as they are.
- Where: battle.gd _draw_boss_sig ("beam"), using BEAM_SIG_ARC and BEAM_SIG_END. Effort S. A painted wedge from Luna
  would be better later (one soft red fan on black, 512 x 512, the eye at the top centre), not needed to ship.
  No rule change.

### 4. Warning marks are hairlines, and darkest where the game is hardest
- Seen: sheets/b55_overseer_3special.png (frames 2 and 3), b10_hive_mother_4base_0.png, sheets/b05_thornwing_3aim.png.
- The aim mark's line is 1 to 1.6 px and its ring 1.6 px. The Sentinel family's red and the Hive's pink come out
  dark maroon over the dark outline. Home and Heroes never use a line this thin for something that matters.
- Smallest fix: one pass on the warning pen for boss marks: ring 2.5 px, line 2 px, a brighter floor for the two
  dark families (mix the colour toward white by a third, as the Monolith's already reads). Keep them hollow.
- Where: battle.gd _draw_boss_warn, _draw_boss_sig, _boss_col (all through _w_line / _w_arc). Effort S.
  This is STANDINS S11 and S21: a painted reticle from Luna is the lasting answer. No rule change.

### 5. Big bosses sit under their own health bar and the top of the screen
- Seen: b60_prime_3special_1.png (the bar runs across the Sentinel's eye, his top is behind the HUD),
  sheets/b50_stormheart_3special.png, sheets/b30_caldera_3special.png, sheets/b40_monolith_3special.png.
- The bar and the name are drawn across the face of the four largest bosses, and damage numbers pile on top of the
  bar and the level strip (sheets/b35_refractor_3special.png, sheets/b45_tempest_3special.png). The painting is the
  premium thing on screen and it is the thing covered.
- Smallest fix: hover the large bosses lower, as the Thornwing already is (THORN_HOVER_DROP), by a drop taken from
  each body's height; and keep damage numbers from rising past the bar.
- Where: battle.gd _boss_move / _boss_arrives (hover height), _draw_boss_bar, the damage-number float. Effort S to M.
  Check: a lower boss is a little closer to the hero, so shots arrive sooner; measure boss stages before and after.
  That makes it a small tuning change: Rudy's yes if the numbers move.

### 6. The attack on the base cannot be seen, and cannot be answered
- Seen: b10_hive_mother_4base_0.png, sheets/b10_hive_mother_4base.png.
- The mark on the dome is a maroon ring lost in the base's own picture, and five shots follow. The comment in the
  code says it is there so the player "sometimes has to choose", but there is nothing to choose: he cannot block it.
- Smallest fix (look only): make the mark read on the dome (the same thicker, brighter mark as finding 4, and the
  pod it will hit lights for the warning).
- Bigger fix (a rule, Rudy's yes): let the hero's body, or a Core Pulse fired in the warning, stop the volley. Then
  the mark is a real decision. No art.
- Where: battle.gd _draw_boss_warn (lock.base), _boss_shots_fizzle. Effort S for the look, M for the rule.

### 7. Rook's own beam ring draws a big hollow circle round every boss
- Seen: every boss picture, clearest in b10_hive_mother_4base_0.png and sheets/b05_thornwing_1spines.png.
- A thin cyan ring about 180 px wide sits round the boss for the whole fight (his beam building up). The agreed
  light rule is "hollow light is coming for you, filled light is yours": this is the hero's own effect drawn in the
  shape reserved for danger, and it tangles with the real warning rings at the mouth.
- Smallest fix: on bosses draw it as a small filled gauge near the body (or a soft filled glow that brightens),
  not a full-size hollow ring; keep the ring on ordinary bugs where it is small.
- Where: battle.gd _draw_elem_signs. Effort S. No art. No rule change.

### 8. Early fights look empty and the hero's shots are hairlines
- Seen: early_4_042.png, sheets/early_a.png, sheets/win_a.png.
- On stages 2 to 4 the hero is about 45 px wide on a 960 px sky, his first weapon fires three thin short lines,
  and most of the screen is still stars. Next to the Heroes page (the hero 290 px tall, lit, on a platform) the
  fight is the least premium screen a new player sees, and it is the first one.
- Smallest fix: give the basic bolt a body: a brighter core about 4 px wide with a soft glow, and a short flash at
  the muzzle on each shot. Nothing about damage or rate changes. (Rook's figure is already being fixed; the count
  of bugs in the first stages is part of the first-minutes work.)
- Where: shots.gd (the "pellet" / "energy" drawing), battle.gd _kick for the flash. Effort S to M. A painted
  muzzle flash from Luna would lift it further: three frames, white-cyan on black, 128 x 128. No rule change.

### 9. The loss card is the plainest screen in the game
- Seen: sheets/ref_vs_end.png (the win card and the loss card side by side with the Heroes page), sheets/lose_b.png.
- The win card has the hero's pose, stars and a gold button. BASE LOST is a small text card over a dimmed fight: no
  picture, no hero, one line of advice. It is where a player decides whether to try again.
- Smallest fix: the same card frame as the win, with the hero (his plain pose, dimmed) or the broken dome above it,
  and the advice line turned into one real next step with its picture (the building or weapon to level). This is
  Combat Pass 4, approved and not started; it should not wait for the boss defeat card.
- Where: battle.gd _show_end, _end_place, _win_pose_show. Effort M. A "base down" picture from Luna would help
  (the dome cracked and dark, same angle as the fight's base, black background), optional. No rule change.

### 10. The end cards' main button is not the game's main button
- Seen: sheets/ref_vs_end.png: "Next stage" and "Retry" are sentence-case text; Home's FIGHT and Heroes' ASCEND are
  Oxanium capitals.
- Smallest fix: the end cards use the same gold button style and lettering as Home (NEXT STAGE, RETRY).
- Where: battle.gd _show_end (UIKit main button). Effort S. No art. No rule change.

### 11. The Hive Mother's own move is one small ball
- Seen: sheets/b10_hive_mother_3special.png.
- The first planet boss's special is a single 18 px poison glob that drifts down. It is the first "boss move" a
  player ever sees and it is smaller than a fan.
- Smallest fix (look): draw the glob larger with a trailing drip so it reads as the heavy shot it is, sized to
  what hits. Bigger fix (a rule, Rudy's yes): once the Thornwing's gas is in, give her a puddle where the glob
  lands, using the same gas pieces.
- Where: battle.gd _draw_enemy_shots ("poison"), _boss_glob. Effort S for the look. No new art for the look.

### 12. The Salvage Queen's sweep gives no direction
- Seen: sheets/b20_queen_3special.png.
- 0.45 s of two small glows, then ten fast rivets raked across the hero. Left-to-right or right-to-left is a coin
  toss the player cannot read.
- Smallest fix: the gun port on the starting side lights first and brighter, and the warning lasts 0.6 s like the
  others. The longer warning is a small tuning change: Rudy's yes.
- Where: battle.gd _boss_sig_start ("queen"), _draw_boss_sig ("sweep"). Effort S. No art.

### 13. WEAK POINT is a code ring with words on the fight screen
- Seen: sheets/b15_wrecker_3special.png, sheets/b05_thornwing_1spines.png (the word runs into the boss's name).
- Gold code rings and "WEAK POINT x2.5" in letters, on the screen that is meant to carry no more text. This is
  STANDINS S22 and S43; the audit only adds that on a boss near the top it collides with the boss bar.
- Smallest fix: drop the words (the gold ring and the bigger damage numbers already say it) and keep the ring
  inside the body's outline. Lasting fix: Luna's painted weak-point mark (already queued under S22).
- Where: battle.gd _draw_weak. Effort S. No rule change.

## Already fine (leave alone)

- The Monolith Queen's slash: a ghost of the crescent where it will land. This is the model for every other tell.
- The Stormheart's plasma balls growing in his claws, and the Tempest's lightning round its ring.
- The Caldera Queen's lava rain and the painted family shots on planets 3 to 6: large, bright, read at once.
- The boss entrance: hazard stripes, the name in big letters, the body sliding in.
- The hero's ability burst (mid_27_140.png) and the mid-game fight as a whole: lively without being a mess.
- The Core Pulse moment: a wide burst, a short shake and a freeze of the frame; the core lights gold when ready.
- The base falling before BASE LOST (the dome cracks red, sheets/lose_b.png frame 4).
- The win card: the hero's pose, three stars, one gold action.
- The card pick: three big picture cards, the fight blurred behind.
- Wave clear has its own small sound and a short breath before the next wave (read in the code; not heard).

## Bigger ideas (not for this pass without Rudy)

1. One "wind-up" picture per boss from Luna (the body in its attack pose), cross-faded during the warning, in
   place of the code-driven open pose of finding 2. Twelve paintings; the largest single lift to the bosses.
2. A painted set of danger marks (aim reticle, ground circle, base mark, beam wedge) so no warning is a code line
   (STANDINS S11, S21, S22, S43 answered together).
3. The boss defeat card with Luna's twelve busts (Pass 4, STANDINS S32), and the same care for the loss card.
4. Make the BASE attack a real choice (the hero or a Core Pulse can stop it): a rule change, see finding 6.
5. A fight camera that breathes: a few pixels of slow drift on the sky and a small push-in when a boss arrives, so
   the early stages do not read as a still picture. Must respect Reduce motion.
