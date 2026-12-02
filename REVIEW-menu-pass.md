# The final unifying menu pass (CLAUDE.md KNOWN OPEN 4), 2026-12-02

Pictures: `captures_review/pass_before_*.png` and `pass_after_*.png` (480 x 960, the rich test save).
`pass_plates_zoom.png` = the Campaign trail before (left) and after (right), side by side.
`pass_sheet_three.png` = three more sheets after the move (Research, Star Chart, This planet).

## 1. Home: the Supply pods sheet (was five buttons, now three)

- Before (`pass_before_pods.png`): gold "Open Uncommon Pod · FREE", "Open Legendary Pod · 300 crystals",
  "All pods and odds", Close; with keycards held up to five ("Open ... · 1 keycard" for each).
- After (`pass_after_pods.png`): ONE gold button, the best open you can do right now (the free pod, else your
  grandest keycard: Epic before Uncommon), one dark "All pods" (to the Store, where every other open, the
  crystal prices and the odds are), and Close. Nothing to open = the gold button is "ALL PODS".
  The three pod rows and the crystal / keycard chips are unchanged.
- The choice is one small function, `hub.gd pod_main(save, materials)`, checked by smoke.

## 2. Campaign: the stage plates have quiet depth

- The trail is drawn on one canvas, so the kit's surface shader cannot sit on each plate. A new helper,
  `stage_map.gd _deep_box`, draws the same recipe by hand: a soft shadow, the body, a light in the plate's
  colour that fades down from the top edge, the edge, a lit line along the top.
- The stage to play: its number plate is a little wider, warm, lit gold from the top, on a soft gold glow.
  A cleared boss / mini-boss: calm, in its colour. A locked one: a dark shape with a faint edge.
- Locked platforms sit further back in the dark (brightness 0.62 -> 0.5). Cleared and current unchanged.
- The planet card at the foot of each planet gets the same depth, lit in the planet's colour
  (`pass_after_campaign_banner.png`).
- Read it at 480 wide: numbers, stars, medals and the PLAY chip did not move; nothing overlaps.
- Honest note: the change is SUBTLE on purpose (rule 7: "depth is felt, not read"). If Rudy wants the
  current stage to jump out more, the gold plate is the one dial (`_draw_node`, `if current:`).

## 3. Pop-ups moved onto the house sheet (`UIKit.sheet` / `UIKit.sheet_frame`)

Every one now rises the same way, has the handle, the lit surface, the dim with its own fresh screen copy, a
body that scrolls on a short phone, and Close pinned at the FOOT (several had it top right).

| Where | What | Before | Back closes it? |
|---|---|---|---|
| `stage_map.gd _sheet` | stage card, story note (Campaign) | own copy of the frame | yes (was yes) |
| `hub.gd _resume_ask` | "Continue your fight?" after a crash | centred box on a flat dim | **yes (was NO)**; closing without an answer keeps the note, it asks again next time |
| `hub.gd _intel_sheet` | "This stage" | own copy | yes |
| `energy.gd show_short` | "Not enough power" | centred box on a flat dim | **yes (was NO)**; refill is the gold button only when you can pay, else the price is a red chip |
| `modes.gd _sheet` | Horde, Boss Rush, Today's Mission, Ranks, Element trials | own copy, Close top right | yes |
| `modes.gd _event_sheet` | Weekly event | own copy, Close top right | yes |
| `research_page.gd` | a project's info sheet | own copy, Close top right | yes |
| `star_chart.gd _sheet` | All bonuses (and its other sheets) | own copy; Close and the dim freed it at once, no motion | yes |
| `sources.gd show` | "Where to find it" | own copy, Close top right | yes |
| `elements_chart.gd show` | This planet / elements | own copy | yes |

Smoke checks that "Not enough power" and a bare `sheet_frame` close with Back (`AppGuard.close_top_sheet`).

## 4. NEW chips and "what is next": one place, one look

- THE RULE: something never opened wears the kit's `UIKit.new_chip()` (small, gold, capitals), in the top
  corner of its card, until it is opened once. Timed news ("NEW TODAY", "NEW WEEK", "TRIAL OPEN") is a state,
  not a NEW chip: it keeps its quiet cyan tag in the same corner.
- Changed: the Modes cards for a mode never played (Boss Rush, Horde) showed a cyan "NEW" tag; they now show
  the gold NEW chip (`pass_after_modes.png`). The Base and Drone tiles (tab_kit) already used it.
- "What is next" stays where it is, one place each: Home's goal line (goals.gd) is THE next thing; a page
  shows a locked thing as a dark shape + padlock + its one condition (`UIKit.locked_chip`), the Campaign planet
  card as a padlock + "Beat the <boss>". No new hint text was added anywhere.

## Not done / not checked

- Not converted (already the same shape, Back already closes them; a few lines each, left for the owners):
  `gear.gd` weapon / Level Up / Ability sheets, `legal.gd` (has its own inner scroller; nesting it in the
  sheet's scroller would fight on touch), `welcome.gd`, `whats_new.gd`, `spin_sheet.gd`; and the do-not-edit
  files this round: `store.gd`, `quests.gd`, `rewards.gd`, `battle.gd` pause.
- `run_map.gd` Expedition station sheets are left on purpose: they must stay until he takes what the station
  offers (Back must NOT close them).
- `gear.gd` 1017 / 1096: old Workshop pop-ups, dead code; not touched.
- NEW chips are still not placed on heroes, weapons, cards or Store items (each needs a "seen" rule of its own).
- Nothing seen on a phone; motion (sheet rise) seen only as still frames. Back was checked in smoke for two
  sheets and by code reading for the rest, not by pressing Back on a device.
- The Home captures print a parse error about `res://fx/merge_chamber.png` preloads in gear.gd / forge.gd
  (a nested `const ... := preload()`); it is there before this pass too and does not stop the pages.
- modes_check (the long test) was NOT run.

## Review fixes (second builder, same day)

A reviewer checked this pass. Four findings, all real, all handled:

1. **The Campaign plates barely changed** (true: before and after looked the same at 480 wide). Now the three
   states read at a glance (`captures_review/pass_fix_trail_after.png`):
   - the stage to play: a GOLD plate with a dark number (wider, taller, bigger number) in a stronger breathing
     gold glow, and a stronger gold light under its deck;
   - a cleared ordinary stage: its number now sits on a calm dark chip edged in the cleared cyan (before: a bare
     number on the deck);
   - a locked stage: the deck drops to brightness 0.36 (was 0.5), cool grey and a little see-through; its
     number is fainter.
2. **NEW chips / "what is next" (item 4) is NOT done.** Only the two Modes cards changed (Horde, Boss Rush).
   Section 4 above is a rule written down, not a pass carried out. Heroes, weapons, cards, Store items and
   Home tiles still have no NEW chip: each needs its own "seen" flag in the save, and most live in files
   another builder owns this round (gear.gd, store.gd). Left open for the next pass.
3. **"Where to find it" had a scroller inside the sheet's scroller** (a drag could move one and not the
   other). Its own scroller is gone; the rows sit straight in the sheet body, which scrolls when taller than
   the screen.
4. **Home after "Continue your fight?"**: closing that sheet left Home thinking a pop-up was still open, which
   could keep the NEW announcement and the pod nudge away for the rest of the visit. The sheet now clears it on
   Back / tap outside, and Home's checks ask `_popup_open()` (the layer still exists and is not closing), which
   also covers a sheet closed by one of its buttons.

Not checked: the plates on a phone screen (only the 480 x 960 capture), Elite trail colours with the new chip,
the "Where to find it" sheet with many lines on a short phone, the crash-resume sheet by hand.
