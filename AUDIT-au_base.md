# Audit "au_base": the preparation pages (10 Dec 2026)

Pages looked at: Base (Loadout, Buildings, Sets, the building sheet, the picker), Drone (page, drawers, ladder),
Forge, Research Lab, the Weapon page and its chips, Star Chart. Measured against today's Home and Heroes pages,
DESIGN-BAR.md (seven rules) and the motion standard.

Nothing in the game was changed. This file is the only thing committed.

How it was done: 86 pictures at 480 x 960 in `captures_review/au_base/` (git-excluded), each page in at least two
states: an early save (stage 10, 900 coins), a middle save (stage 17, two buildings) and a rich one (stage 27, four
buildings levelled, parts, 43k coins). Every picture was looked at. The level-up moments were captured frame by
frame. The code behind each finding was read.

## The short answer

These pages are in better shape than expected. Base and Drone already follow the Heroes page's pattern (a big
picture on top, three choices, one stat card, one gold button) and look like the same game. The Forge machine, the
Research map and the Star Chart sky are good-looking pages of their own.

What is below the standard is mostly not the look. It is:
1. the six pages do the same jobs in six slightly different ways (prices, needs, buttons, names, red dots);
2. a few places where a player cannot tell what a thing does or what a number means (chips, drone numbers,
   unbuilt buildings, the Forge list);
3. two upgrade moments that are too quiet (building a new building, upgrading the weapon);
4. getting between the six: Research and Star Chart live outside the tab row, in three different places.

## Already fine (leave alone)

- Base > Loadout: the deck with the four pods, the building card ("Shield +53% -> +67%"), the milestone strip,
  the Core Pulse row (`base_vet_loadout.png`, `hub_base.png`).
- The building picker's before/after table when you swap a building (`base_vet_picker_pick.png`): the clearest
  "what does this change" in the whole game.
- An ordinary Base level-up (sparks off the pod, the number counts up, "+14%" rises: `base_lvl_plain_f32.png`) and
  the full-screen moments at level 5 and 10 (`base_vet_levelup.png`).
- The building sheet (`base_vet_hangar.png`): what it does, both perks, its sets, the price, in one look.
- The Forge machine and its craft moment (`forge_run_f60.png`, `forge_run_f90.png`): the best upgrade moment of the six.
- The Research map, its bench and the "All bonuses" table (`research_vet.png`, `research_bonuses.png`).
- The Weapon page's top half: Luna's picture, the track with what each step gives and a Preview (`weapon_vet.png`).
- The Drone page's stage, the Chassis drawer and its red/green compare row (`drone_vet.png`, `drone_preview.png`).
- Empty and locked states on Base: "Pod 2 is empty / CHOOSE A BUILDING", "NEW BASE SLOT: Slot 4 after stage 18".

## Findings, ranked by how much a player would feel it

### 1. One price, six ways of showing it
What: every page shows "what it costs and whether I have it" differently.
- Base: `LEVEL UP (coin) 7570` in the gold button, parts above as "Needs 40/40, 9/2" (`base_vet_loadout.png`).
- Drone: `LEVEL UP (coin) 140` plus a small line under it; at the cap the parts and coins sit as pills above
  (`drone_early.png`, `drone_vet.png`).
- Weapon: `UPGRADE · ATK +12%` in the button, the price in a separate pill above it (`weapon_early.png`).
- Star Chart: `CHART · 4320 coins` in words, and the price a second time in a "Price" row (`star_vet.png`).
- Research: `START`, the price in a pill at the bottom left (`research_vet.png`).
- Forge: `CRAFT x1 (coin) 200` (`forge_vet_craft.png`).
Also "9/2" means "you have 9, it needs 2", which reads like a progress fraction gone wrong.
Why below standard: DESIGN-BAR rule 5 (one family). The player re-learns the price on each page.
Smallest fix: one pattern everywhere: the gain on the line above, the gold button = verb + coin picture + number,
parts as pills right above the button showing only what is NEEDED (a tick when met, red "have/need" only when short).
Files: gear.gd (weapon foot, about lines 5960-5990, `_cost_pill`), star_chart.gd (the bottom card and CHART button),
research_page.gd (the bench), drone_tab.gd (stat card foot), base_tab.gd `_pod_card`; best as one helper in tab_kit.gd.
Effort M. Luna: no. Rules: no.

### 2. Building a new building is only a toast
What: buying a building (800 to 6,000 coins, one of the biggest purchases here) answers with the small "Armory
built" toast and the ordinary buy sound (`base_tab.gd _build`). The first building will get its flash in the new
first-minutes walk (SETTLED 10 Dec); the other eight get nothing.
Why below standard: levelling a building one step gets sparks, level 5 gets a full-screen moment, but the bigger
event gets less than both.
Smallest fix: on every build use what exists: the picture flies to its pod (`_fly_to_pod`), the pod's big burst
(`_burst_pod(at, true)`), and the full-screen Moment "NEW BUILDING" with its one line ("Your hero hits harder").
Files: base_tab.gd `_build`. Effort S. Luna: no. Rules: no.

### 3. The Forge is one long list with a weak top
What (`forge_vet_refine.png`, `forge_vet_scroll.png`, `forge_mid.png`):
- Under the machine sits a card with no heading and grey text: "Rook's weapon Lv.11 ... 14/2", "Rook Lv.17 ... 11/2",
  with a big gap between the two rows. It is the most useful thing on the page (what your next upgrades need) and it
  looks switched off.
- Then "READY NOW (9)": nine rows whose recipe is tiny pictures without names ("3 (pic) + 400 (coin) -> 1 (pic)").
- The Refine chain (Alloy -> Cell -> Core), the simplest thing the Forge does, is under those rows, a full screen
  down. The page is three sections in one scroll, against Rudy's "sub-tabs, not long scrolls".
Smallest fix: (a) the Forge already has two modes in code (`_set_tab` 0 Refine / 1 Craft): show them as the same
sub-tab strip the Base has, so each fits one screen; (b) give the needs card a heading ("FOR YOUR NEXT UPGRADES"),
white text, a tick when met, tight rows; (c) each recipe row says in two words what the part is for ("Weapon levels").
Files: forge.gd (`_set_tab`, `_need_rows` and its card, the recipe row builder). Effort M. Luna: no. Rules: no.

### 4. The chip sheet is seventeen unnamed symbols
What (`chips_vet.png`): hexagons, triangles, diamonds and circles with a price or a padlock under them, no names,
and an empty box "Tap a chip for details". Nothing says what the shapes mean. To compare chips a player must tap
each one in turn.
Why below standard: "easy to understand"; rule 1 (pictures first) only works when the picture can be read.
Smallest fix: the first chip he can use is selected when the sheet opens, so the box is never empty; a two-word
name under every chip he owns or can buy; three small headers (Yours / Buy / Later) in place of one grid.
Files: gear.gd, the chip sheet (around `_dbg_chips`, lines 7770-8020), chips.gd names. Effort S-M. Luna: no. Rules: no.

### 5. The Drone's numbers do not say anything
What (`drone_early.png`, `drone_vet.png`, `drone_vet_ladder.png`):
- "0.4 ATTACK": 0.4 of what? The hero says "+132% ATTACK". A first drone showing "0.4" looks worthless.
- The same sentence twice: the green "Lv.2 gives ATK 0.4 -> 0.5" and again under LEVEL UP.
- A chip at the top right, a gold round icon and "-0.5%": it is the Core Pulse wait, but it looks like a coin discount.
- The ladder sheet's first row says "Power +0%".
Smallest fix: show drone damage as damage a second (or as "+X% of your hero's damage", whichever is true to the
maths), keep the gain line once (in the button), give the chip the pulse picture and the word "Pulse", hide
"Power +0%".
Files: drone_tab.gd (stat tiles about line 1105, the gain line, the chip, `_ladder_sheet`). Effort S. Luna: no.
Rules: no (display only; the numbers themselves stay).

### 6. "Hangar on your base" is a dead end
What (`drone_vet.png`, `drone_vet_wingman.png`): the Wingman card is locked with the words "Hangar on your base".
It is not a sentence, and nothing leads there. Opening the drawer shows three dim cards all labelled "Hangar" and
half a drawer of nothing.
Smallest fix: "Build the Hangar" with an arrow; a tap opens the Hangar's own sheet on the Base tab (it has the BUILD
button). In the locked drawer show the three wingmen by name with one line each, so the player sees what he is
working towards.
Files: drone_tab.gd lines 987 and 1659 (`_open_drawer` for "support"), gear.gd `_dbg_base_details` shows the call.
Effort S. Luna: no. Rules: no.

### 7. Research and Star Chart are outside the tab row, in three places
What: Hero / Base / Drone / Forge are tabs. The Research Lab is reached from a Home shortcut and from a row at the
bottom of the Base tab; the Star Chart only from a small rail button on the Hero tab. From Drone or Forge neither can
be reached. The Lab's "All bonuses" table adds up Lab + Chart, but does not lead to the Chart.
Why below standard: "easy to navigate": six upgrade systems, three kinds of door.
Smallest fix (no new page): the same two-tile row "Research Lab | Star Chart" at the bottom of the Base AND Drone
tabs (the Base row exists: `base_tab.gd _lab_tile`), and in the "All bonuses" sheet each column heading (LAB, CHART)
is a link to its page.
Files: base_tab.gd `_lab_tile` (move to tab_kit.gd), drone_tab.gd, research_page.gd `_bonus_sheet`, star_chart.gd
`_bonus_sheet`. Effort S-M. Luna: no. Rules: no.

### 8. Two names for one thing, and a title that does not follow
What: the rail button says "Talents", the page it opens says "STAR CHART" (`ref_heroes.png`, `star_vet.png`; the
unlock table calls it Star Chart too). And the big title stays "HEROES" while you are on Base, Drone or Forge.
Smallest fix: the button reads "Star Chart" (gear.gd line 470). The title: either it follows the tab ("BASE",
"DRONE", "FORGE") or it goes and the tab row carries the name; Rudy's call, it is a naming question.
Effort S. Luna: no. Rules: no.

### 9. Red dots on everything
What (`star_vet.png`, `hub_base.png`): with coins in the bank all four Star Chart tabs carry a red dot, and so do
Loadout, Forge, Ability, Talents and the ASCEND button. A dot that is always on says nothing.
Why below standard: rule 4 (one thing to do now) and rule 6 (calm).
Smallest fix: a red dot only for something NEW or FREE (research ready to collect, a new slot, a new recipe, a
free item). "You can afford it" is told by the gold button being lit. On the Star Chart at most one tab is marked:
the one that brings the next power card soonest.
Files: talents.gd `ready_dot`, star_chart.gd tabs, base_tab.gd `_paint_tabs`, forge.gd dot, gear.gd rail dots.
Effort S-M. Luna: no. Rules: no.

### 10. The weapon upgrade is the quietest moment, and its cap is a grey bar
What: an upgrade answers with one thin white line that wipes across the picture (`weapon_fx_f13.png`,
`weapon_fx_f16.png`). At the level cap the page ends in a dead grey bar "Lv.10 cap · ascend Rook"
(`weapon_vet.png`) that cannot be tapped, with an empty band above it.
Why below standard: the weapon is the hero's one piece of gear; the Base (sparks, count-up) and the Drone (ring,
"+0.9" rising) both answer louder.
Smallest fix: the same shared answer the Lab uses (`TabKit.upgrade_fx`): "ATK +60%" counts up and the gain rises
off it, the picture gives one short glow pulse in the element's colour. At the cap the bar becomes a real second-rank
button "ASCEND ROOK" that opens the ascend sheet.
Files: gear.gd (`_ws_fx == "upgrade"` at about 5828-5920, the cap text at 5976). Effort S. Luna: no. Rules: no.

### 11. Sets is a long scroll of five big cards
What (`base_vet_sets.png`, `base_mid_sets.png`): two and a half cards fit a screen; the sets you have nothing of
take the same room as the one you are one building from.
Smallest fix: sets with 2 or more of 4 come first and stay open; the others fold to one line (name, four small
pictures, "1/4") and open on a tap. All five then fit one screen.
Files: base_tab.gd `_themes`, `_theme_card`. Effort S-M. Luna: no. Rules: no.

### 12. An unbuilt building shows only a name and a price
What (`base_vet_buildings.png`, `base_early_buildings.png`): Hangar 3000, Reactor 4000, Radar 5000, Refinery 6000.
To learn what any of them does you open four sheets. Half the page below is empty.
Smallest fix: the building's own short line, already written for its sheet ("A stronger drone, and a second one"),
cut to three or four words under the name; the price becomes a chip in the corner.
Files: base_tab.gd `_buildings`. Effort S. Luna: no. Rules: no.

### 13. Research labels sit on the lines, and "+3%" does not say of what
What (`research_vet.png`): under every node is "+3%" with no stat, and the link lines run through the words
("Denser Cells +3%" has a bright line through it).
Smallest fix: a small dark plate behind each label (as the map chips have), and the stat's word on the node that is
selected or open ("Shield +3%").
Files: research_page.gd (the canvas draw of the labels). Effort S. Luna: no. Rules: no.

### 14. The Star Chart sky reads as a square pasted on a card
What (`star_vet.png`): Luna's nebula ends in a soft but clearly straight-edged block inside the card, with dark
margins left and right and under it.
Smallest fix: let the picture fill the whole card and fade it out with a round vignette (a mask in code, her art
untouched). Only if that looks stretched: ask Luna for the four skies painted wider (portrait, about 3:4, black edges).
Files: star_chart.gd (the sky draw). Effort S. Luna: only if the mask fails. Rules: no.

### 15. Small things, one sweep
- "Which pod?" cuts a name: "Shield Genera..." (`base_vet_podsheet.png`): shrink to fit or two lines. base_tab.gd `_pod_sheet`.
- The mastery sheet is five lines of small grey text and a button "Reset for a full refund" whose meaning is not
  clear there (`weapon_vet_info.png`). gear.gd `_dbg_winfo`'s sheet.
- The first-visit box "Your base" sits on top of the base picture (`base_early_loadout.png`) and says "More slots
  open as you go". It goes when the guided walk is built (SETTLED 10 Dec row 5): do not polish it, remove it then.
- The Drone ladder is twelve identical rows (`drone_vet_ladder.png`): show the next star open and fold the rest.
Effort S each. Luna: no. Rules: no.

## Bigger ideas (not for this pass; each needs a yes)

1. "Best next upgrade": one quiet line on each preparation tab that names the one upgrade giving the most right
   now ("Armory Lv.5: a new perk, 2,880"). Uses numbers the game already has. It answers "is it worth it" for the
   player who does not want to compare. Changes no rules.
2. One upgrade-moment kit in three sizes for all six pages (small: count-up and sparks; medium: a milestone;
   large: evolve), built on `TabKit.upgrade_fx` and `Moment`, with one sound each. Findings 2 and 10 are the first
   two uses.
3. "See it" for buildings and the drone: the Weapon page has a Preview that fires the weapon. The same five-second
   show for a building's effect on the deck (the shield pops and returns, the Repair Bay mends) would teach what an
   upgrade DOES better than any line of text.
4. A set completing changes the base you see: the deck takes the theme's colour and a "SET COMPLETE" moment names
   the new Core Pulse. Needs Luna's theme looks (briefed 3 Dec); check what was delivered first.
5. One door for all six: the tab row grows to Hero / Base / Drone / Forge / Lab / Stars (scrolling sideways, as
   Home's shortcuts do), so nothing lives behind a small button. A navigation change: Rudy's call.

## Not checked

- Motion between tabs, drawers and sheets (stills only), and anything on a phone: frame rate, touch sizes, the blur.
- Sound of any upgrade.
- A real weapon upgrade (the hook replays the effect only), the Star Chart's capstone moment, a building's level-10
  evolve moment, the chip sheet after a tap, the Forge's first-time guide past step 1.
- The Home reference picture is covered by a "new hero" moment in the capture; Home was judged from the Heroes page
  capture and the design documents.
- Balance (whether +1.5% for 4,320 coins is worth it) is left to the balance pass.
- Housekeeping: the scratchpad folder is shared with the other audits. Early in this run `cap.sh`, `early.json`,
  `vet.json`, `mid.json`, `batch1.sh` and `batch2.sh` were written at its top level before moving to the private
  folder `au_base/`. If another audit kept files with those names there, they were overwritten.
