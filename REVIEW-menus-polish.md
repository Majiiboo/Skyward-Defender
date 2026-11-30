# Menu polish: what changed, the kit other builders should use, and what is left

Branch: `worktree-agent-aaf5d14bf5d6fdea6`. Captures: `captures_review/before/` and `captures_review/after/`
(contact sheets, three screens each), every single page in `captures_review/m/` (about 190 pictures; names
ending `_800` / `_1040` are the short and tall phone; `new` = a new player, `mid` = stage 45, `rich` = dev mode).

## 1. THE KIT (for every page builder): one family, in `ui_kit.gd`

One line each. All of it is switched down or off under battery saver (`Perf.lite()`).

| Piece | Use | Rule |
|---|---|---|
| Side margins | `UIKit.SIDE` (16) | both sides of every page |
| Page header | `UIKit.page_header("STORE", on_back, wallet)` | Back + title in capitals + one thing at the right |
| Page title | `UIKit.screen_title(text)` | now always capitals |
| Main tabs | `UIKit.tabs(...)` | one white strip a page |
| Sub-tabs | `UIKit.sub_tabs(...)` | dark pills under it, never a second white strip |
| Card | `UIKit.panel(22)` | one border style, the kit's padding |
| Word chip | `UIKit.chip("Epic", colour)` | a word |
| Amount chip | `UIKit.num_chip(icon, "1,240")`, `UIKit.chip_row([[icon, text], ...])` | an amount is ALWAYS icon + number, not a sentence |
| Price | `UIKit.price(icon, 300, can_pay)` | white when you can pay, `UIKit.RED` when you cannot, never gold |
| Buttons | `gold_button` / `teal_button` / `ghost_button` | gold = the ONE thing to do on the screen, dark = second, outline = third |
| Sheet / pop-up | `UIKit.sheet(host, {title, kicker, sub, pic, pic_px, pic_col, lines, chips, bar, rows, main, second, more, close, keep, on_close})` | every pop-up, info box and bottom sheet; returns `{layer, body, foot, close}` |
| Bare sheet | `UIKit.sheet_frame(host)` + `UIKit.sheet_head(body, {...})` | when the content is your own controls: add to `body` (scrolls) and `foot` (buttons, pinned) |
| Yes / no | `if await UIKit.confirm(host, "Reset?", "One line.", "RESET"):` | the same sheet |
| Toast | `UIKit.toast(host, text, icon, colour)` | gold words = something gained, white = "not yet" |
| Close a sheet | `UIKit.close_sheet(layer)` | the one closing motion |
| Sheet list row | `UIKit.sheet_row(icon, "Name", "value")`, `UIKit.sheet_bar(value, max, "words")` | picture, name, value at the right |
| Locked | `UIKit.locked_chip("Stage 12")`, `UIKit.locked_chip_row("Stage 6", "Three deals a day")`, picture `modulate = UIKit.LOCKED_TINT` | the thing stays visible as a dark shape; a padlock and the ONE condition |
| New | `UIKit.new_chip()` | small gold NEW, until opened once |
| Empty | `UIKit.empty_state("One short line.", pic)` | the commander (or a picture) and one line, nothing else |
| Red dot | `UIKit.dot(control, on)`, `UIKit.tab_dots(row, flags)` | unchanged |
| Rows arriving | `UIKit.fade_rows(box)` | 30 ms apart, a fade only (safe inside scrollers; `UIKit.reveal` moves rows and collapsed them inside a sheet) |
| Ready to tap | `UIKit.breathe(ctl)` / `breathe_stop(ctl)` | a slow swell on the ONE ready thing; nothing else idles |
| Numbers / rewards | `UIKit.count_up`, `UIKit.fly_reward`, `UIKit.pulse` | as before |
| Icons | `UIKit.ic(name)` | now keeps pictures loaded (a picture first loaded inside a draw showed as a white square) |

What the standard sheet looks like: it rises from the bottom edge (rounded top, a small handle), the screen
behind dims and a tap there closes it, picture on top, title in `UIKit.popup_title`, short centred lines,
chips, rows, one gold button, dark ones, Close. Taller than the phone = its body scrolls, the buttons stay.

## 2. Pop-ups moved onto the standard sheet (mine)

- Home: Profile (face, XP bar, five rows with pictures in place of six lines of text), Power (bar + three
  cost rows), Coins, Menu, Supply pods (each pod a row with its picture, what you hold as chips, the free open
  as the one gold button), Patrol (the drone, stored loot, the hourly rate as chips), the "not enough" answers.
- Heroes: every yes / no question (unlock a hero now shows his face), Stats, Loadout, building Details
  (the building on top, a picture on every row: link partner, card and bond emblems; it now scrolls, seven rows
  did not fit a short phone).
- Store: Enter a code.
- Toasts: Home, Store, Heroes, Season are all `UIKit.toast` (four different ones before).

## 3. Pop-ups and sheets I could NOT convert (other owners, or not safe to touch now)

| Where | What | Owner |
|---|---|---|
| `modes.gd` 617, 925 | the shared Modes sheet (Ranks, Element trials, Horde) and the Event sheet | Modes builder |
| `battle.gd` 3269 | pause / leave-stage boxes | fight |
| `run_map.gd` 1722 | Expedition station sheets | Expedition |
| `stage_map.gd` 365 | stage card, story note, star chest | lead (Campaign rebuild) |
| `research_page.gd` | its own toast | lead (Research rebuild) |
| `quests.gd` | its toast | Quests builder |
| `spin_sheet.gd`, `chest_reveal.gd` | Daily spin, pod opening | openings builder |
| `elements_chart.gd`, `welcome.gd`, `whats_new.gd`, `legal.gd`, `moment.gd`, `commander.gd`, `star_chart.gd`, `forge.gd`, `energy.gd` (not enough power) | already bottom sheets of nearly the same shape; a swap to `UIKit.sheet_frame` is a few lines each | unowned / others |
| `gear.gd` 3198 (weapon sheet), 3448 (Level Up), 4757 (Ability) | custom bottom sheets, same shape already; Level Up and Ability are good as they are, the weapon one belongs to the weapon builder | mine / weapon builder |
| `store.gd` 886 (pod sheet), 685 (30-day pick) | same shape already, left as built | mine, next |
| `hub.gd` 2036 (This stage), 2173 (crash-resume, came in with the merge) | same shape; not converted | mine, next |
| `gear.gd` 936, 1015 | old Workshop pop-ups (the Workshop is the Forge page now: dead code) | cleanup |

## 4. Fixes by page

- **Home**: stage name on one line (was squeezed into two); pod pop-up said CHEST; profile text wrapped badly.
- **Store**: stage offer price pill ran over the card edge (now fits); keycard tiles had three different
  name sizes (now "Uncommon" / "Epic" under the Keycards tab); odds lines broke in the middle of an item and
  started lines with a dot; "Uncommon Key", "Epic Key", "3 Uncommon Keys" in deals, the event shop and the
  craft recipe now say Keycard; the two "opens after stage n" sentences are the locked state; new-player Stage
  tab has a proper empty state.
- **Heroes**: white square on a locked hero's Ability button (fixed at the root in `UIKit.ic`); locked hero
  text was left-aligned under a centred name, now centred with his one line of flavour first; ability upgrade
  price is red when you are short of shards; "Unlock him first" no longer drawn over the hero.
- **Base**: pods were three different sizes by level (68 / 73 / 76 px) and the nine building pictures filled
  their pods very unevenly; all pods are one size now and the buildings cover about the same area
  (`backdrop.gd` `POD_LOOK_FILL`, `BLD_FIT`; this also applies in the fight, looks only).
- **Modes** (tiny): Daily Challenge reward line was cut at "1 Uncommon Ke..." (shortened).
- **Quests** (before I handed it over): "Fight for 10 minutes" read 0/600, now 0/10 min.
- **Settings**: title was the only one not in capitals; all pages now share 16 px sides (were 12).
- **Daily spin** (before hand-over): the odds line no longer breaks inside an item.

## 5. The long test

`tools/dev/modes_check.gd`: **101 of 101 cases passed**. One note it prints for the owner: after an Elite
win at the top of the Elite ladder, "Next stage" starts an Elite stage one past the ladder.

## 6. Not done / not checked

- The Legendary pod's doubled rings: the cause is found but not fixed. `icons/pod_l_base.png` (the open pod's
  base) carries its two big rings WITH solid black inside them, and it is drawn behind the closed shell, whose
  halves have ring pieces of their own. Fix for the openings builder: in `HomeProp._draw_pod` draw the base's
  upper part only as the shell opens, or re-cut the base in `tools/cut_pods.gd` so the black inside the rings
  is clear. I stopped when `home_prop.gd` changed owner.
- NEW chips are in the kit but not yet placed on anything (each page needs to say what counts as "opened").
- `UIKit.breathe` is in the kit but only the Patrol COLLECT button got a sheen; no page breathes yet.
- Nothing was seen on a phone. Motion (sheet rise, toast, row fade) was not seen moving, only as still frames.
- The Loadout sheet and the Power / Coins sheets were not captured (no capture hook reaches them); they are
  built from the same call as the ones that were.
- Campaign, Research, Quests, Modes sheets, Expedition, Forge, Star chart: looked at, not changed (other owners).

## 7. For Rudy to decide (taste)

1. Home nav bar: the Store tab's icon is still a treasure chest (`hub_midT.png`). A pod icon needs Luna
   (5 nav3 pieces, same canvas as the others).
2. Supply pods sheet on Home has five buttons (`after/home_sheets_2.png`). Cut it to the free open + "All
   pods"? That is my advice.
3. Base page tiles: "Shield Generator" is in smaller letters than the other eight names (`c_gear_base.png`).
   Either "Shield Gen." or two lines.
4. Stage offers: every tenth stage's title is gold, the others white (`c_store_off3.png`). It means "boss
   stage" but reads as random. All white?
5. Research: eight outline buttons "500 · 30m" with no coin picture and no gold one when the lab is free
   (`research_page_mid.png`); for the Research rebuild.
6. Store pod sheet: a price you cannot pay is greyed out (`store_sheet_l_new.png`), on the Store card it is
   red. Red everywhere would be the family rule.
7. Profile sheet shows "Bugs destroyed" and "Bosses beaten" with pictures; do you want the Trophies button
   there at all, or just Change picture?
