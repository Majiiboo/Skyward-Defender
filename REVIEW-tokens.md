# REVIEW: the ONE colour set (tokens), 8 Dec 2026

What Rudy approved (DESIGN-DECISIONS.md, section 0, row 1, "A8"): one set of nine interface colours, dark text on
gold buttons, and a selected thing is never shown by its border alone. Fonts stay as they are. This pass switches the
game's menus to that set. No number, price, rule or save changed. Old saves work as before (nothing new is saved).

## The nine colours, and where they now live

They sit in ONE place at the top of `ui_kit.gd` (`UIKit.T_BG`, `T_PANEL`, `T_BORDER`, `T_TEXT`, `T_TEXT2`, `T_GOLD`,
`T_SELECT`, `T_UPGRADE`, `T_WARN`). The names the game already used everywhere now point at them, so every page that
used the shared kit changed at once:

| Job | Before | Now |
|---|---|---|
| Background | several dark navies (#070C18 for pages, darker ones for dims and moments) | #090F19 (dims and moments mixed from it) |
| Panel / card | #0E1728 | #152333 |
| The one thin border | a faint white line, or the hot cyan line on "glass" cards | #304253 |
| Main text | #EEF4FF | #E7EDF4 |
| Quiet text | #8FA2BD (and three near-copies) | #9BAEC0 |
| Gold (main button, prices) | #FFC845 | #E4BD65 |
| Text on the gold button | a dark brown #241800 | the background colour #090F19 (dark text, as approved) |
| Selected / "you are looking at this" | hot cyan #4FE0FF, and a pale ice blue on cards | selection blue #79BBD9 |
| Gains, "done", healing | three greens (#70F0B8 ...) | upgrade green #70C99B |
| Can't afford / missing / red dot | four reds (#FF8C8C ...) | warning red #D67575 |

The few in-between shades a surface needs (a raised button on a card, the empty part of a bar, a sunk well behind
tabs, faded words on a switched-off button, the fill of a selected tab) are MIXED from these nine, written next to
them. No new colour was added.

**"No plain surfaces" (rule 7) still holds.** Cards, sheets, the dim behind pop-ups and the plain page background
keep their quiet depth (a soft light at the top, darker towards the foot, the faint lines on sheets). That light and
that depth are now mixed from the tokens too (the panel, the background and the quiet-text colour), instead of the
old bright blue light.

## The menu sweep

After the kit, I went through the menu scripts and moved colours that were near-copies of a token onto the token:
Heroes (hero, weapon chips, drawers, filters), Base, Drone, Forge, Store, Quests, Season, Campaign page chrome,
Expedition panels, mode pages, Research badge, card book, What's New, Legal, the reward moment, the tab strip and the
bottom bar's fill line. About 220 lines in 26 files.

**Left alone on purpose** (Luna's rule: "if it is drawn on the interface it is palette; if it glows inside the world it
is the world's light"): fight colours, element colours, rarity colours, each mode's own identity colour, Research's
branch colours, the Campaign's planet arc (its done nodes keep their brighter cyan, written as world light in
`stage_map.gd`), the Expedition board's map drawing, the hero platform's glow, and every one of Luna's pictures (no
picture was redrawn or recoloured; picture tints such as "locked = dark" are unchanged).

**Home is not in this pass.** Home's own colours live in `hub.gd`, `home_prop.gd` and `settings.gd`, which another
builder is changing at the same time. Home already picks up everything that comes from the kit (its buttons, chips,
sheets, toasts, the red dots), but about a dozen colours written inside `hub.gd` (its glass fill, the stage tag box,
the Fuel refill green, the event strip box, the side tab ink, a bar background) and one divider line in
`settings.gd` still use the old near-copies. They are listed for the Home pass.

## Selected is never a border alone

- Cards (`UIStates.frame_style` SELECTED): the selected card now gets a selection-tinted FILL as well as its blue
  edge and its lift (it had a fill before, now it is the token's selection fill).
- The open tab in every tab strip: the selection fill, the blue edge and the bright name (the closed tabs have quiet
  names and no edge).
- Hero faces in the column and drawer: the lift, its shadow and the soft blue halo, then the edge (unchanged, now in
  the new blue).
- **Fixed:** a picked weapon-chip socket (and a picked hero chip shield) was shown ONLY by a thin outer ring. It now
  also has a soft filled halo of selection blue behind the shape (`UIStates.draw_selected_halo`).
- Filter chips that are on carry a tick (they already did). "In use" stays warm gold with its mark, so selected (blue)
  and in use (gold) never look alike.

## Contrast (WCAG AA asks 4.5 : 1 for body text)

Measured from the token values (the quick check prints them and fails below 4.5):

| Text | On | Ratio |
|---|---|---|
| Main text #E7EDF4 | panel #152333 | 13.5 : 1 |
| Main text | background #090F19 | 16.3 : 1 |
| Quiet text #9BAEC0 | panel | 7.0 : 1 |
| Quiet text | background | 8.4 : 1 |
| Quiet text | a raised button on a card | 5.8 : 1 |
| Main text | a raised button | 11.3 : 1 |
| Dark text #090F19 | gold #E4BD65 | 10.8 : 1 |
| Gold (prices) | panel | 8.9 : 1 |
| Selection blue | panel | 7.5 : 1 |
| Upgrade green | panel | 8.0 : 1 |
| Warning red | panel | 5.0 : 1 |
| Main text | the selected fill | 8.6 : 1 |

All pass. Before, the small "stat list" lines under cards were drawn in a see-through grey; they are now the quiet-text
colour at full strength, so they pass too. Text on top of Luna's pictures (the mode tiles' names, the Campaign banner)
depends on the picture and was not measured.

## Pictures (captures_review/tokens/, not in git; a test save with hints off)

- `before/` and `after/`: Home, Heroes, Store, Modes, Settings at 480 x 960. `pairs/`: the same, before | after side
  by side.
- `device/`: after, at 480 x 800, 960 and 1100: Home, Hero, Base, Drone, Forge, the All heroes drawer, Store, Modes,
  Settings, Quests, Campaign.

What you will see: the gold is a calmer, warmer gold; the hot cyan glow is gone from tabs, switches, bars and card
edges (now a quieter blue); cards sit on one even border instead of a cyan or white hairline; the empty part of
progress bars is a little easier to see (the Store's pod counters show their track now). Home looks almost the same
(its own colours wait for the Home pass).

**Device pass (all 33 pictures read, plus the hero-chip drawer and the Campaign without its story note):** nothing
overlaps that did not before, no text is cut, nothing new sits under the bottom bar, and the drawers (All heroes, the
Loadout chips, the Campaign's commander note) fit at 800. The token switch moved no control and changed no size. Two
things seen that are NOT from this pass and were left alone: the "Turrets retired" one-time message of the test save
covers part of the Base card (it did before too), and the Campaign at 800 / 960 / 1100 opens on the commander's story
note in this save (`campaign_800.png` is the page without it). The picked hero-chip socket now shows its blue halo
(`chips_960.png`).

## Checks

- Quick check: SMOKE OK (0 failures). Two old kit checks were updated because the change made them wrong (the pod
  number pill is the new gold; the glass edge is the structural border, no longer cyan). A new TOKENS block checks
  the nine values, that the old names point at them, the contrast table above, the gold button (gold + dark text),
  the one border, that the surface recipes take their light from the tokens, that SELECTED changes the fill and lifts,
  the open tab's fill, the socket halo, and that the hot cyan is gone from the kit and the swept menus.
- Long check: MODES OK, 78 of 78 (every way into a fight played to its end; nothing about a fight's rules changed).
  A first run was spoiled because a picture capture wrote its test save into the same folder mid-run; it was
  stopped and run again in a folder of its own, with nothing else touching it.
- Rule 7 (no plain surfaces), the motion lint and the old saves: nothing in this pass touches motion or the save.

## Not done / not checked

- Home's own colours in `hub.gd` / `home_prop.gd` / `settings.gd` (listed above): for the Home pass.
- The bible names no exact "dark" for text on gold. I used the background token #090F19 (10.8 : 1). If the team
  wants a warmer dark, it is `UIKit.GOLD_INK`, one line.
- The fight was not recoloured (by the rule). Its pause, card pick and end screens use the kit, so their gold, blue,
  quiet text and panels changed with it. The pause, the card pick and the "Stage cleared" card were looked at
  (`device/fight_pause_960.png`, `fight_pick_960.png`, `fight_win_960.png`, `fight_lose_960.png`: they read well).
  The power cards keep their own colours. A few words that `battle.gd` writes in its own colours on these cards (the
  red "BASE LOST" title, the twist lines) were left, since battle.gd was not swept: a small follow-up. The twist lines on the pause card
  (green / red) are the fight's own colours and were left.
- The bible's open question about the glass edge: I made it the structural border #304253, since the approved set has
  no cyan. If Rudy or ChatGPT want a lit edge back on some cards, it is one line in `ui_states.gd` (`EDGE`).
- The level bars' fill moved from hot cyan to selection blue (the only blue in the set). Upgrade green would also be a
  fair choice for "progress"; a taste question.
- The red notification dot is now the warning red #D67575 (softer than before). If it no longer catches the eye on a
  phone, that is the place to look.
- Older pages not yet on the kit (the Research tree, the Ranks climb, the Expedition board) keep a few of their own
  near-copies where they draw inside their scene.
- No real phone, no sunlight test, no colour-blind simulation. Fonts unchanged.

## Review (8 Dec, a second pair of eyes before merging)

I merged the builder's branch on top of main and checked it against what was asked: the nine values, dark text on
gold, the kit and the surfaces mixed from the tokens, the menu sweep, never a border alone, and the contrast. The
work does what it says. Nothing that was only PROPOSED was built, no control or tap was removed, nothing is saved
(old saves are untouched), Back works as before, every page still has one gold main button, and none of Luna's
pictures was redrawn (picture tints such as the coin on gold and locked = dark are unchanged).

**Three things fixed:**

1. **"You cannot pay" in red was hard to read on a raised button.** The warning red #D67575 passes on a panel
   (5.0 : 1), but on a raised button or a cost pill (the crystal price on a pod's button, the part counts in the
   Forge, the Fuel refill price) it was 4.2 : 1, under the 4.5 asked. Before the switch it was 6.9 : 1, so this was
   new. Red WORDS now use `UIKit.RED` = the warning red mixed 15% toward the primary text (`T_WARN_TEXT`, a mix of
   two tokens, no new colour): 4.9 : 1 on a raised button, 5.9 : 1 on a panel. The red dot and anything that is not
   words keep the pure #D67575. The pages that wrote the token directly for words (Heroes, Forge, Store, Season,
   Star Chart) now use `UIKit.RED`.
2. **Career > Heroes showed the picked hero by a gold border only** (and gold means "in use"). The picked face is now
   SELECTED through the kit: the selection fill, the cool frame and the lift (`quests.gd`, `_hq_face`). Its panel's
   cyan hairline is now the structural border.
3. **A selected node on a track was shown by two thin rings only** (the stage picked for Home on the Campaign route,
   the tapped node of the weapon track). `UIStates.node_selected` now lays a soft filled band of selection light
   round the node first, outside it so the node's own state stays readable, then the lit ring.

The quick check has two new lines for 2 and 3 and two new contrast pairs (warning words on a raised button and on a
panel). The token test now expects `UIKit.RED` to be the warning-words colour. After the fixes: SMOKE OK (0 failures)
and MODES OK, 78 of 78.

**Checked and left as is:** the open tab, the selected cards (Forge recipe, pickers), the hero faces (lift + halo),
the chip sockets (the new halo), the Base pods, the filter chips (tick), the Beacon doors and the Settings switches
all show selection by more than a border. The mode page's "who flies" faces use a thicker ring AND dim the others, so
they have a second sign. The hard-coded colours left inside the kit itself are in the old non-CLEAN branches, which
never run.

**My device pass** (my own save folder; pictures in `captures_review/rv_tokens/`, not in git, all read): Home, Hero,
Base, Drone, Forge, Store, Modes, Settings, Quests and Campaign at 480 x 800, 960 and 1100, plus the hero-chip
drawer, Career > Heroes before and after fix 2, and the Campaign after fix 3. No overlaps, no cut text, nothing under
the bottom bar; the gold reads warmer and calmer and the dark text on it is crisp. What shows in some pictures and is
NOT from this pass: first-time hints and the "Turrets retired" toast of the test save, and the Commander's story note
on the Campaign's first visit.

**Still open (unchanged from the builder's list):** Home's own colours in `hub.gd` / `home_prop.gd` / one divider in
`settings.gd` (left for the Home V4 pass, which is changing those files now); the words `battle.gd` colours itself on
the pause and end cards; the taste questions (level bar blue or green, the softer red dot, a lit edge on some cards);
DESIGN-BIBLE.md section 3 still says no token set is in the code (a shared doc, for whoever updates the docs). New
taste question: is the lifted red for words (fix 1) fine, or should the team pick a final warning red that passes on
every surface? No real phone, no sunlight test, no colour-blind simulation.
