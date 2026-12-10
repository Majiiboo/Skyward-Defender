# pn_fight: the two fight notes of 10 Dec (looks only)

From Rudy's play notes of 10 Dec (PLAY-NOTES-2026-12-10.md), number 4a and number 7. Branch
`worktree-wf_278b39e6-9ac-1`. Not merged, not pushed, no APK. Nothing here was seen on a phone.

## 1. Thornwing wall: the two lines at the gap are gone

**What Rudy said:** "The lines don't seem like part of the render. It's like they were put there in code."
They were: two thin pale posts drawn by code, one at each edge of the gap, riding the wall all the way down.

**What changed**
- The two posts are no longer drawn on the wall. Once the mist is out, the wall is Luna's pictures and nothing else
  (her mist, her vine strand, her knot at each side of the gap).
- The gap had lost its brightest mark, so Luna's knot is drawn a little brighter (1.35 times as painted, it was
  1.15). No new shape of any kind was added.
- The wall's rules did not move: where it hurts, how wide the gap is, how fast it falls. The two functions that
  decide this are byte for byte what they were (a check proves it), and three seeded stage 5 fights and one stage 8
  fight play out step for step the same before and after (120 trace lines, no line differs).

**Before / after** (captures_review/pn_fight/)
- `gap_before_after.png`: the gap close up, phone sharpness. Left = before (posts), middle = posts off, right = posts
  off and the knot brighter (what is in the build).
- `before/w480`, `before/w864`, `after/w480`, `after/w864`: the wall from the warning to the hero, 11 pictures each.

**What I kept on purpose (your call):** the WARNING before the wall (the dotted line across the sky while the
Thornwing rears, about one second) still has two short posts at its gap. At that moment no picture exists yet, the
dotted line and posts are the same pen as every other warning in the game, and it is the only thing that tells you
where the gap will be. If those two bother you as well, say so and they go too (the dotted line alone already has a
hole at the gap).

## 2. Boss marks at half and a quarter health: why you did not see them, and what they do now

**Why (measured on a real stage 5 fight, autopilot, a new save's kit, pictures every few frames around the mark):**
- The sky "dimmed" by a third, but the sky is almost black already. Side by side the pictures are nearly the same.
- On the health bar the small bright notch simply disappeared when the mark was passed. The bar is 8 pixels tall.
- The bar already flashes its edge every time a layer breaks (four times in that fight), so one more flicker there
  means nothing special.
- The glow under her was faint, and her claws opened only a little, over almost a second.
- Your eye is not there: at that moment three spines were on their way to the hero, in the lower half of the screen.
  Everything the mark did happened in the top fifth.
- (The buzz: there is none at a mark. The strict list keeps the motor for hero hit, base hit, Core Pulse, evolution.)

**What a mark does now** (0.7 seconds, no words, no pause, no buzz):
- **She throws her pieces fully open** (the "open" pose she already has, used whole for a moment), then settles into
  the wider stance she keeps for the phase.
- **A burst of her own glow** widens from her and fades (the same soft glow that already sat under her, bigger and
  brighter for that moment).
- **The sky dims deeper** (about half instead of a third), same one second, still painted under everything that can
  hurt you.
- **Her health bar flashes white, whole,** and the notch at the mark shoots tall and thins away.
- **A coloured rim stays round her bar:** amber after half, red after a quarter. So any later glance at the bar tells
  you which phase she is in. This is the only part that stays.
- Reduce motion and Battery saver: only the rim (nothing flashes, nothing moves), as the rest of this part already
  behaved.

**Nothing in the fight moved.** Her health, damage, attack timings, the dice, the clock: untouched. Proof: the same
seeded stage 5 fight traced every 100 steps before and after (the dice, the hero's place, the boss's health and
place, kills, the hit-stop value): 99 lines, no line differs; both marks fall on the same step (7636 and 8697) at
the same health. Hit-stop was 0 at both marks. The three seeded fights of the wall check also match.

**Before / after** (captures_review/pn_fight/)
- `phase_before_strip.png` / `phase_after_strip.png`: the same fight, the same five moments after the half mark
  (the last picture of the after strip is the quarter mark, with the red rim).
- `phase_before_bar.png` / `phase_after_bar.png`: the bar and the Thornwing close up.
- `phase_after_more.png`: the Hive Mother on stage 10 (half, a quarter, and after), then stage 5 under Reduce motion
  (rim only).
- Folders `phase_before`, `phase_after`, `phase_after_s10`, `phase_after_reduced`: every single frame.

## Files
- battle.gd: the posts removed (`_thorn_wall_marks`, `THORN_POST` gone), `THORN_CAP_LIT` 1.15 to 1.35; in the c2b
  block `C2B_POP`, `C2B_POP_REACH`, `C2B_POP_A`, `C2B_RIM`, `_c2b_clock`, `_c2b_pop_u`, `_c2b_bar_show`, the flare
  and burst in `_c2b_boss_under`, `C2B_HUSH_DIM` 0.34 to 0.55.
- tools/dev/pn_fight_phase.gd and .sh: plays a stage for real, saves pictures around each mark, traces the fight.
- tools/dev/smoke.gd: `_check_pn_fight` at the end (22 checks); three older checks that expected the posts updated.
- whats_new_history.gd: regenerated (the quick check failed on main without it: the dev485 block was missing from
  the generated history; `tools/make_whats_new.gd` as the check asks. One line added, nothing of mine).

## Checked
- Quick check: SMOKE OK, 0 failures (the thorn3, strand and c2b checks pass with it).
- Pictures looked at: the wall at 480 and at phone sharpness; the mark on stage 5 (Thornwing) and stage 10
  (Hive Mother); Reduce motion.

## NOT checked
- A phone. Whether the burst and the white bar flash feel right, too much or still too little on a small bright
  screen is the real question, and only your play answers it.
- The long check (MODES, 10+ minutes) was not run.
- The other ten bosses were not pictured with the new moment (the same code draws all of them; the "open" pose is
  each boss's own, so it will look a little different on each).
- Battery saver pictures (it takes the same path as Reduce motion: rim only).
- The x2 speed button by eye (a check proves the moment lasts the same for the player).
- Two bosses at once (Boss Rush pairs): each has her own moment; not pictured.
- Sound: nothing changed, nothing listened to.
- One slip: the first picture-cropping run (it only cuts PNG files) was started without the test save folder set.
  It writes no save, but I am saying it. Every run after that used the test folder.

## Open questions for Rudy
1. The two short posts in the WARNING before the wall: keep (as now) or remove as well?
2. Is the burst of light at a mark the right size? It is easy to turn down (`C2B_POP_A`, `C2B_POP_REACH`) or off.
3. The rim that stays round the boss bar (amber, then red): keep?
4. A buzz at a mark. You said you do not mind a buzz. The strict list forbids it today, so I did not add one.
   Say the word and a mark gets a short one.
5. Still open from your note 4: the joint between thin vines and the knot (4b) and the wall's motion (4c). Not
   touched here; the first is Luna's, the second needs a decision (animated waves or smoke).

## Review (second reviewer, 10 Dec; branch `review-pn_fight`, full write-up in REVIEW-rv_pn_fight.md)

**Good to merge.** Checked against main: the whole diff read, SMOKE OK, the long check MODES OK 78 of 78 (alone in
its own save folder, twice), my own pictures in captures_review/rv_pn_fight/.

- The claims hold. The posts are gone from the wall and the gap still reads. A mark is now a visible moment with no
  text, no pause, no buzz. Seeded fights traced every 20 steps are identical to main: stage 5 (three seeds), stage 8,
  stage 10, Reduce motion, Battery saver.
- Two fixes of mine, looks only:
  1. The burst of light was drawn with the boss's body, so its first frames covered a poison wall, the hero or a bug
     near her. It is now drawn in the sky under everything live (`_c2b_draw_pops`), in two soft layers so its edge
     does not read as a drawn circle.
  2. The sky's dimming stopped at the field's edge: a bright strip down the side on a screen wider than the field.
     It runs past both sides now (`C2B_SIDE`).
- Not checked: a phone; the other ten bosses by eye; x2 speed by eye; Boss Rush pairs.
- Found, not this task, already on main: a seeded stage 10 fight plays differently when drawn every step than when
  drawn every eighth step (stage 5 does not). Test traces of stage 10 must use the same drawing rate.
