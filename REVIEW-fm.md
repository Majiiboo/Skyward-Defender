# REVIEW fm: the first minutes ("I can fight. I can build. My base fights with me.")

10 Dec 2026. DESIGN-DECISIONS.md 0.10 rows 10.a, 10.b, 10.c and 10.f; SETTLED-2026-12-10.md ("The first minutes, as
refined by Rudy", "The first building is a CHOICE"); Rudy's play notes 9, 10, 23 and 26. Branch
`worktree-wf_98ebe87d-104-1`, built on main at eb1830fd. Not merged, not pushed, no APK.
**Nothing here was played by hand or seen on a phone.** The pictures are from the PC (captures_review/fm/).

## What a NEW player now sees, minute by minute

**Minute 1: stage 1 is the hero only.**
The base at the bottom of the screen is there (it is what you defend) but it is ASLEEP: Luna's core and pads dimmed
to about 37%, no light in the core, no ring, no shield arc, the pads bare. You fly, you shoot, you take your first
cards. Nothing slows down, no hand points anywhere, the core does not answer a tap. Bugs that get through still hit
the base, and it can still be lost, by the same rules as before (picture: `s1_asleep.png`).

**The win of stage 1.** The usual card (stars, coins, XP), then ONE line and ONE button: "Your base awaits" and a
gold **BUILD**. No Next stage, no Play again on this one card (`s1_win_card.png`). It goes Home.

**Minute 2: the walk (once a save, about 20 to 30 seconds of taps).**
Home is quiet: no Supply Pod card yet, no gift or Patrol box, no "new" moment, no dots. The screen dims, Luna's hand
points at the one thing to tap, a small label says what in a few words, and SKIP sits top right the whole time.
1. Home: the Heroes button of the bar is lit, "Your base awaits" (`walk1_home.png`). It opens straight on the Base tab.
2. The Base page: the base is asleep here too, and pad 1 wears a soft ring that breathes. "Tap the empty pad"
   (`walk2_pad.png`).
3. THREE cards rise out of the pad (`choice1_three.png`): Shield Generator "Protects your base", Repair Bay "Mends
   your base after every wave", Armory "Your hero hits harder". Same size, all on screen at once, none recommended,
   none picked for you, no numbers. Small print: "The other two come back after stage 5 and after stage 8." When you
   tap one, the small print names them ("Shield Generator after stage 5, Repair Bay after stage 8.") and the one gold
   BUILD lights (`choice2_picked.png`). A tap outside closes the choice; the pad keeps asking.
4. BUILD: the building flies onto the pad, the other two cards dim and fold away, a soft ring of light runs out
   across the whole base and the page's light rises: the base wakes (`build2_wake_a.png`, `build3_awake.png`). The
   building is free.
5. "Back to Home" (the hand on the bar's Home button), then on Home FIGHT is ringed: "Your base fights with you"
   (`walk5_fight.png`). That last step blocks nothing.

If the game is closed half-way the walk picks up where it was. If you press SKIP it never comes back, and nothing is
lost: the Base page stays open, pad 1 keeps its breathing ring, the card under the base says "Your first building"
with a gold CHOOSE, Home's goal line says "Choose your first building" (a tap on it opens the Base page), and the
three cards are the same.

**Minute 3: stage 2, the base power lesson.**
The base stands now: your building's pad is lit (it sparks once at the start, so you see it is yours), the shield arc
is up. Only the core's own light is still out. The first time three bugs come within the core's reach (for a player
who keeps them all far away: on the last wave, as soon as three are on the screen), the world slows almost to a stop,
rings swell from the core and Luna's hand points at it
(`s2_lesson.png`). No words. You tap: your hero's big move fires, and with it ONE Core Pulse given for this once: the
bugs in reach are thrown back up, stunned and hurt, the wall stands over the base for 4 seconds, and the core BLOOMS
alight in 0.3 seconds (`s2_tap_b.png`). Then its ring appears and stays (`s2_lit.png`). From that tap on the core is
lit in every fight and your hero's move charges by its normal rules.

**After that** everything is as before, one visit later: the Supply Pod card and its hello come on the next Home
visit, the daily gift after stage 2, and so on. After stage 5 a new save gets one moment, "Second base pad: A second
pad is open. Build on it.", and the first of the two buildings it did not choose can be bought for 800 coins; the
other after stage 8 for 1,500.

## What changed (the rules)

- **A new save starts with NO building** (base.gd). Before, every base started with the Shield Generator.
- **The first building is a choice of three, free.** The two not chosen open again after stage 5 (800 coins) and
  after stage 8 (1,500 coins), in building order (Shield Generator, Repair Bay, Armory), whichever they are. These are
  the prices the second and third building always had, so the whole base costs what it did. Med Bay (stage 10) and
  everything after it: unchanged. The second base pad still opens after stage 5; pads 3 and 4 after 10 and 18.
- **The Base page opens after stage 1** for a new save (it was stage 5). Its "moment" is the walk itself, so the old
  pop-up "The Base: your base has a free slot" is never shown to a new save (it would have been said twice). What a
  new save meets after stage 5 instead is "Second base pad" (true: that is when the second pad opens). The "Next"
  lines stay true: on stage 1 Home says the Base comes after this stage; after the choice the Base page says
  "New building: <the first one not chosen> after stage 5".
- **Stage 1 has no core tap** for a new save: no base power, and also no hero move, because the hero's move is fired by
  tapping the core (see open question 1).
- **The lesson moved from the end of stage 1 to the first fight with a building.** The rush of nine extra Scouts that
  the old lesson sent at the end of stage 1 is gone with it; the new lesson uses the bugs already there.
- **The Core Pulse itself still opens after stage 7**, as before. The lesson gives it once, pre-charged; it does not
  recharge until its stage (see open question 2). So stages 3 to 7 are no easier than they were.
- **A guided-walk engine** (new file guide_walk.gd): a walk is a short list of steps; each step lights one real
  control with the hand and a dim elsewhere, says one short line, and is finished by DOING the thing. Once a save,
  resumes where it was, SKIP always there, never in a fight, knows when the thing is already done, steps aside for any
  pop-up. Only this one walk is built; the next ones (first hero level-up, weapon upgrade, evolution, Drone, Forge,
  Recruit: decision 10.c) are each one row in its table plus two small answers on the page.
- **Home's top-right shortcuts close the gap** (note 23): Recruit, Lab and Gifts keep their order, but one that is not
  open yet takes no room, so the open ones sit together at the right edge. (This replaces the "fixed slots" of
  DESIGN-DECISIONS A8 row 5.)
- **A quiet first Home**: while the walk is due, the Supply Pod card, its hello, the gift and Patrol boxes, stage
  offers and every other "new" moment wait. None is marked as seen and nothing earned is lost; each comes on a later
  visit by its own rule.

## Older saves

A save that has won any stage, owns any building, or took the old lesson is an "older save", marked once (save key
"fm" = 0) and for good: it is never walked, keeps every building it owns, keeps the Shield Generator it had by default
(also a save that won stage 1 on an older build and never opened the Base page), its core is always lit, the three
buildings keep the stages and prices they had (5 / free, 5 / 800, 8 / 1,500), its Base page still opens after stage
5 with the same moment. Only a save with nothing played is "new" (key "fm" = 1).
New save keys: "fm", "fm_pick" (the building chosen), "walks" (how far each walk got). "core_taught" is the old key
of the lesson and still means "the core is lit".

## Numbers measured

Tool: tools/balance_sim.gd, 30 fights a row, the kit a real player of today's economy has at that stage (SIM_KIT=auto;
stages 1 and 2 = a brand-new save, hero Lv.1, weapon Lv.1; stages 3 to 5 = hero Lv.6, weapon Lv.2-3). "Player" is the
tool's test player (flies under the bugs, dodges, quarter-second reactions, misses one decision in three). "Shield
low" = the lowest the base's shield got in a fight; the hull was never touched in any fight that was won.

**Stage 1, before and after**

| Stage 1 | Player | Autopilot (see note) |
|---|---|---|
| BEFORE: Shield Generator by default, the old lesson and its rush of 9 Scouts | 30 of 30 won, 60 s, shield never under 100% | 29 of 29 won, 65 s, shield never under 100% |
| AFTER: no building, base asleep, no core tap | 30 of 30 won, 57 s, shield never under 100% | 29 of 29 won, 62 s, shield never under 100% |

Nobody at the controls at all (the hero never fires): the base falls in 112 s before and in 109 s after. Those 3
seconds are what the missing Shield Generator is worth on stage 1 (8% of the shield).

Note on the autopilot: AUTO is not in the game before stage 3 is cleared; it was measured because the brief asked.
The tool's first AUTO fight of every batch is a dud (the autopilot never fires, 0 kills, the base falls). It happens
the same with the old set-up and the new one, so it is the tool, not this change; those fights are not counted
(that is why it says 29). Worth a look by whoever next works on the tool.

**Stages 2 to 5 with each of the three as the ONLY building (Lv.1)**

| Player, 30 fights each | Shield Generator | Repair Bay | Armory | (before: Shield Generator by default) |
|---|---|---|---|---|
| Stage 2 | 30/30, 45 s, shield low 100% | 30/30, 45 s, 100% | 30/30, 45 s, 100% | 30/30, 45 s, 100% |
| Stage 3 | 30/30, 47 s, worst 96% | 30/30, 47 s, worst 94% | 30/30, 47 s, worst 95% | 30/30, 47 s, worst 96% |
| Stage 4 | 30/30, 80 s, worst 96% | 30/30, 80 s, worst 94% | 30/30, 80 s, worst 91% | 30/30, 80 s, worst 87% |
| Stage 5 (Thornwing) | 30/30, 121 s, worst 96%; hero's health low 97% on average (worst 61%) | 30/30, 123 s, worst 92%; hero 97% (worst 81%) | 30/30, 122 s, worst 90%; hero 96% (worst 61%) | 30/30, 122 s, worst 91%; hero 95% (worst 61%) |

Autopilot, the same rows: every fight won (stage 2: 29 of 29, stages 3 to 5: 30 of 30 each, for all three
buildings); the shield never under 95%; on stage 5 the hero's lowest health was 90% / 91% / 84% on average
(Shield Generator / Repair Bay / Armory; 85% before).

**Each of the three holds on its own.** The differences between them are inside the noise of 30 fights: at Lv.1 a
building is a small thing (8% shield, 1.5% mended a wave, 3% damage). The Armory does not shorten these fights (their
length is set by when the waves arrive). Nothing was retuned.

**The lesson in stage 2**

- With the test player it came in 30 of 30 fights for each building, between second 31 and second 44 of a 45-second
  fight: he lets nothing near the base, so it comes on the last wave (the rule: three bugs inside the core's reach, or,
  on the last wave, three on the screen). My first version had only the "in reach" rule and with this player the
  lesson then NEVER came (0 of 30), which would have left a good player without his core; that is why the last-wave
  rule is there. No enemy was added for it.
- With nobody defending, it comes at second 8 (three bugs reach the base's zone at once).
- Stage 2 itself, before and after: 30 of 30 both, 45 s both, the base untouched both.

**What these numbers do and do not say.** The test player is good; for him stages 1 to 5 are far from the edge, with
or without a building. So the honest reading is "no measurable change", not "a struggling first-timer is fine".
For a player who lets bugs through, stage 1 now differs in three ways: the base has 8% less shield (no Shield
Generator), the hero has no big move, and the 9 extra Scouts of the old lesson no longer come. I did not change any
enemy number. If the fresh-eyes test shows stage 1 has become too hard, the smallest fix I would propose is to give
the sleeping base the same shield the Shield Generator gave on stage 1 only (one number, invisible); not applied.

## What was NOT checked

- A phone, a finger, a real first-time player. The walk was driven by the game's own functions in the checks and
  looked at in PC captures; nobody has tapped through it.
- Reduce motion and Battery saver are handled in code (the cards stand instead of rising, the building is simply on
  its pad, the ring and the hand stand still, the core lights at once) but were not captured.
- Wide screens and very short phones for the choice of three (checked at 480 x 960 only).
- Sound: the walk and the lesson reuse existing sounds (tap, buy, unlock, pulse); nothing was listened to.
- The phone's Back button during the walk (it closes the choice of three; on a walk step it does what Back did
  before).
- AUTO meeting the lesson (possible only for a player who placed his first building after stage 3): by code the
  lesson fires by itself after 1.2 s; measured only with the test pilots.
- tools/kits_today.json (the "today's kit" file of the balance tool) was NOT made again. Its player now gets his first
  building after stage 1 instead of stage 5; the stage 3-5 rows still have no building in them.
- The long modes check and smoke: see the end of this file.

## Open questions for Rudy

1. **No hero move in stage 1.** The hero's big move is fired by tapping the core. With the core asleep there is no
   tap, so in stage 1 a new player has his gun and his cards but not his move; it arrives with the lesson in stage 2
   together with the core lighting up. It keeps "one tap, taught once". If you want his move in stage 1, it needs its
   own button or its own lesson there. Your call.
2. **The base's own power after the lesson.** Today the tap on the core does two things: the hero's move (from the
   start) and the Core Pulse, the wall over the base (after stage 7). I kept that. The lesson fires both once, so the
   player sees the wall, and then the wall does not come back until stage 8. If you would rather the base's wall be
   his for good from the lesson on, that is one number (Core Pulse from stage 2 instead of 7), but it makes stages 2
   to 7 easier, so I did not do it.
3. **A player who never builds.** If he skips the walk and never places a building, his core stays dark and he has no
   move. The pad keeps its ring, Home's goal line says "Choose your first building", and a lost fight's card offers
   "Build on the base". Enough, or should the game insist?
4. **The shield arc is hidden in stage 1** (as asked: "shield arc off") but the base still has its shield and hull and
   they still take the hits. A player could wonder what is absorbing them. Fine for one stage?
5. **The quest "Build a building"** counts buildings owned and asks for 2 (it was written when the Shield Generator
   stood from the start). I left it alone so no reward moves: for a new save it now shows 1/2 after the free first
   building and pays (150 coins, 20 Fuel) at the second one, the same moment and price as before. Should it pay at the
   free first building instead (four stages earlier)?
6. **The Supply Pod card comes one Home visit later** for a new save (after stage 2 instead of after stage 1),
   because the walk has the first visit to itself. The free pod itself is untouched.
7. **Wording**: "Your base awaits" / BUILD on the win card; walk lines "Your base awaits", "Tap the empty pad", "Back
   to Home", "Your base fights with you"; "Choose your first building"; "Second base pad: A second pad is open. Build
   on it." All yours to change.
8. **The lesson throws the bugs back up** (about 120 px) so the tap visibly "blows the wave away". The normal Core
   Pulse only stuns and hurts (the throw-back is otherwise Hull Plating's extra). Only in the lesson; say if it
   should not.

## Asks for Luna

Nothing is blocked on art; everything uses her pictures with light, tint and motion only. If she wants to:
- **The pointing hand** is a dark glove; on the dimmed page it reads thanks to a soft light put behind it. A lighter
  or rim-lit version of the same hand (icons/tutorial_pointer.png, same size and fingertip place) would read better.
- **A socket ring for the empty pad** (the "something goes here" ring is drawn as plain light today): one small
  picture, a soft ring on black, about 96 px, would replace it.
- **The three choice cards** use her building pictures on the house card. A card frame or a small pedestal of her own
  is welcome but not needed.
- Her view is wanted on the sleeping base (`s1_asleep.png`): dark enough to read "asleep", still clearly a base?

## For whoever merges

- CLAUDE.md, GAME-DESIGN.md ("Shield Generator ... owned from start") and DESIGN-DECISIONS A8 row 5 (fixed shortcut
  slots) describe the old state.
- The balance tool has two new settings: `SIM_FM=old` (an older save: Shield Generator by default on stages 1-5, the
  old stage-1 lesson) and `SIM_FM=new SIM_FIRST=<building>` (a new save with that first building alone). NOTE: the
  tool's kits never had the default Shield Generator on stages 1 to 5 (its "from" was 5), so every earlier baseline
  of those stages was measured with no building at all.
- Capture hooks: battle `_dbg_fm|sleep`, `|lesson`, `|tap`; Base page `_dbg_base|first|`, `|first|armory`,
  `|first|armory,go`. Capture saves: tools/dev/save_fm_new / _won / _built / _back.json.

## Checks run

- Quick check (tools/dev/smoke.gd): **SMOKE OK**, 0 failures, with a new block of checks at its end ("fm:"): who
  counts as a new save, no building at the start, the choice and the lock-back prices for each of the three picks, the
  Base page's opening stage for new and older saves, the moments, the walk on the real Home from the first tap to
  FIGHT (driven through the game's own functions), SKIP, an older save left alone, the sleeping base, the lesson's
  start, slow-down, tap and bloom, the one-button win card. Six older checks were changed because the rule they
  checked changed on purpose: a new save's "Next" line (stage 1, was 5), "a new save has the Shield Generator", the
  fixed shortcut slots (now: packed, no hole), the first-hour ladder at stage 5 (one thing for each kind of save), the
  Supply Pod card after the first win (now after the walk), and one that read the lesson's code by its length.
- Long check (tools/dev/modes_check.gd): **MODES OK, 78 of 78**. Its stage-1 case now expects the one-button card
  (BUILD, no Next stage) on a new save. A fight never starts a walk, and that tool never opens Home, so it cannot get
  stuck in one.
- Pictures looked at (captures_review/fm/, not in git): s1_asleep, s1_win_card, walk1_home, walk2_pad,
  choice0_rising2, choice1_three, choice2_picked, build1_fold, build2_wake_a, build3_awake, walk5_fight, s2_before,
  s2_lesson, s2_tap_b, s2_lit. One thing seen and fixed from them: the title and the BUILD button of the choice
  lingered over the flying building; they now step back at once (not captured again).

## Files

New: first_minutes.gd (who is new, the rules of the first building), guide_walk.gd (the walk engine).
Changed: base.gd (no default building for a new save, from_of / cost_of), unlocks.gd (the Base after stage 1 for a
new save, "Second base pad"), battle.gd (the sleeping base, the lesson, the one-button card), backdrop.gd and
base_deck.gd (the base asleep, the socket ring, the wake), base_tab.gd (the choice of three), gear.gd and hub.gd (the
walk's host, a quiet first Home, the shortcuts), goals.gd ("Choose your first building"), tools/balance_sim.gd,
tools/dev/modes_check.gd, tools/dev/economy_check.gd, tools/dev/smoke.gd.

## Review 1 (flow, saves, trying to break it; 10 Dec, branch review-fm1)

Full write-up: REVIEW-rv_fm1.md. Verdict: **good to merge.**

- Read the whole change; drove the game with real presses (tools/dev/rv_fm_drive.gd, every run pictured in
  captures_review/rv_fm1/): a new save through stage 1, the win, the walk, each of the three choices and the stage 2
  lesson; SKIP at every step; the game closed and reopened at every step; stage 1 lost then won; stage 2 lost before
  the lesson; the lesson not taken; old saves (far in, and an old build's save with only stage 1 won); Reduce motion,
  Battery saver; 480 and 864 wide; fast double taps; Back at every step; a tab tapped during the walk; AUTO in the
  lesson fight; the crash question during the walk.
- Found and fixed, each with an automatic check (`rv_fm1:` at the end of smoke.gd):
  1. A quick double tap on the pad picked the card rising under the finger (or closed the choice). The choice now
     takes no tap for its first half second.
  2. A walk reopened on its pad step pointed at the Heroes button but said "Tap the empty pad". It says "Your base
     awaits" there.
  3. With Reduce motion the whole page went dark for a blink right after BUILD. Gone.
  4. "No, leave it" on the crash question left that Home visit without the walk. It starts once the question is gone.
  5. The last pointer on FIGHT stood over Home's stage card for as long as he stayed. It steps away after 8 seconds.
- Lock-back rule checked for all three choices (800 after stage 5, 1,500 after stage 8, in building order; "Next"
  lines true; no unlock told twice). base.gd and unlocks.gd carry no other change; progress.gd and stage_data.gd are
  untouched.
- Older saves: seeded fight traces on stages 3, 12 and 30 are identical, letter for letter, before and after.
- The builder's numbers measured again: they agree. A slow-thumbed player on stage 1, new here: wins both ways, hull
  never touched.
- SMOKE OK; MODES OK, 78 of 78 (alone in save folder rv_fm1).
- Still not done by anyone: a phone, a real first-time player, sound by ear.
- For Rudy, on top of the builder's questions: a player who never builds has no hero move in any fight (should the
  game insist?); the lesson's last-wave rule; the card order (built: Shield Generator, Repair Bay, Armory); FIGHT can
  be tapped in Home's first half second, before the walk dims the page; stage 1 pays 18 less pilot XP than before.

## Review 2 (a new player's eyes, and the numbers; 10 Dec, branch review-fm)

Full write-up: REVIEW-rv_fm2.md. Verdict: **good to merge.**

- Filmed a brand-new save from the title screen through stage 1, the win, the walk, the choice, stage 2 and its
  lesson (480 x 960, real speed). Contact sheet, 24 frames in order:
  `captures_review/rv_fm2/first_minutes_contact_sheet.png` (the whole film: `captures_review/rv_fm2/film2/`;
  made by `bash tools/dev/rv_fm2_film.sh`). Every frame says where to tap; the core waking in stage 2 lands well.
- Changed, looks only (no rule, no word, nothing an older save sees):
  1. The choice of three stands UNDER the base and the dark lets the sleeping base and its breathing pad through
     (it stood in the middle of an all-black screen, on top of the base). Short screens: as before.
  2. The choice stays until the building has landed (the page's own gold CHOOSE flashed for a blink after BUILD).
  3. "Your base fights with you" stands above Home's stage card, not across its Enemies row.
  4. The walk's dim is deeper (76%, was 66%) and the pointing glove is drawn brighter.
- Numbers measured again (tools/dev/rv_fm2_measure.sh), with a weak player added (SIM_WEAK=12):
  stage 1 is not harder without the building (test player 30/30 both ways; weak player 30/30 both ways, shield
  left 60% before, 72% after); stages 2 to 5 with each building alone all hold (test player and autopilot: every
  fight won, hull never touched); the weak player wins stage 4 in 16, 13 and 15 fights of 30 (Shield Generator,
  Armory, Repair Bay) against 18 before. **No choice is a trap, none is a must-pick.** Nothing retuned.
- Home shortcuts at stage 2, 8, 12 and 20: no hole, order Recruit, Lab, Gifts
  (`captures_review/rv_fm2/short_sheet.png`).
- SMOKE OK (new block `rv_fm2:`); MODES OK, 78 of 78 (alone in save folder rv_fm2).
- For Rudy, first: close the half second on Home before the walk points (my view: yes). The rest in REVIEW-rv_fm2.md.
