# Hero looks: skins and colourways (2026-12-02)

Rudy: "I want more skins for the heroes, different themes for the skins, and for those skins different
colours. Even for their basic skins, different colours. A variety so people can choose what represents them."

## How it works (plain English)
- Every hero now has **Looks**. A look is one of:
  - **Basic**: his first look. Always his.
  - **Five-star**: the big look Luna painted for five stars (heroes/<id>/t3/). His once he has five stars.
  - **Themed skins**: a whole new look with a theme name (Rook's **Ceremonial** is the first).
- Any look can have **colourways**: the same look painted in other colours, each with a theme-style name
  (Midnight, Dawn, Veteran, Aurora, Eclipse, Tidal, Royal, Phantom), never a colour name.
- **Looks are cosmetic only.** They change no number in a fight. Money buys looks, never power.
- **A look only shows up when Luna's pictures for it are in the game.** Nothing to switch on: drop the files in
  the right folder and the look appears in the drawer and in the Store.
- **Old saves look exactly as before.** Until a player picks a look, the old rule stands (the five-star look
  from five stars, else basic).

## Where you see it
- **Heroes page:** a new **Looks** square on the left (right under Loadout / Wingmate, no gap). It opens a drawer
  (drag it down to close): the picked look shown BIG at the top (so you can judge it before paying), then the
  looks as tiles (his picture, the name), colourway dots under a look that has them (thumb-sized, 44 px; past
  three colourways two dots and a "+N" that steps through the rest; tap a dot and its name pops up), locked
  looks dimmed with where they come from ("5 stars", "Store 300", "Hero quests"). Tapping a look also shows
  it on the platform (a preview: nothing is saved; closing the drawer, or leaving the page, puts back what he
  wears). The ONE gold button reads **EQUIP**, **WORN**, **BUY 300** (crystals), **Get Ceremonial first**
  (a colourway of a skin you do not have) or where it comes from.
- When a look has no fight pieces painted yet the drawer says **"Menus only for now"**: in the fight he flies in
  his normal pieces.
- **The worn look drives:** the Heroes page figure and his pose, his portrait (Heroes roster faces and Wingmate
  square, the Home profile picture, the Expedition board), and the fight figure when the look has its own fight
  pieces. A five-star hero who picks **Basic** shows his basic portrait everywhere (not the five-star one).
- **Store:** a **Looks** tab under Supplies (only when at least one look is for sale), one tile per look with
  its picture, the hero, the look's name and the price, or "Owned". Only heroes you have, and a colourway only
  once you own its skin. Tapping a tile does NOT pay: it opens that hero's Looks drawer on that look, and the
  gold BUY there is the one place that spends crystals.

## The folder rule for Luna's files
Everything for a look goes in one folder, at the SAME size and angle as the hero's normal pictures:

| Look | Folder |
|---|---|
| A themed skin | `heroes/<hero>/skins/<skin>/` |
| A colourway of that skin | `heroes/<hero>/skins/<skin>/<colourway>/` |
| A colourway of his basic look | `heroes/<hero>/skins/basic/<colourway>/` |
| A colourway of his five-star look | `heroes/<hero>/skins/five/<colourway>/` |

In each folder: `turn_1.png` .. `turn_8.png` (the menu figure: **turn_1.png must be there or the look does not
show**), `pose.png` (optional showcase pose), `portrait.png` (optional), and `fight/` with the fight pieces
(`body.png`, `helmet.png`, `arm.png`, `flipper.png`, `leg_l.png`, `leg_r.png`, `flame.png`, his extras, and
`top_<class>.png` if the weapon changes) cut exactly like his normal ones, so the same pivots fit. A missing
fight piece falls back to his normal one. After adding files: run `tools/dev/measure_feet.gd` (so he stands on
the platform) and `--headless --import`.

Names: a skin listed in `Skins.THEMED` (skins.gd) gets its theme name and source from there. A folder that is
not listed still shows, named after its folder (`ceremonial` -> "Ceremonial"), sold in the Store. Colourway
names come from `Skins.COLOURWAYS` (or the folder name).

## Where looks come from (cosmetic only)
| Source | State |
|---|---|
| Store, for crystals | **Built.** 300 crystals a themed skin, 120 a colourway (Skins.SKIN_PRICE / CW_PRICE). Pays once; a second tap says "Already yours". Also from the drawer's gold button. |
| Five stars | **Built** (the five-star look, as today). |
| Hero quests, top step | **Built.** The colourway `basic/veteran` of each hero is his the moment his ten-step ladder is done (also later, the day Luna's art for it lands). Shows as "Hero quests" until then. No hero has that art yet, so nobody sees it today. |
| Season track, events, trophies, rare pod finds | **Hook only.** `Skins.grant(save, hero, look)` gives a look; set the look's `"source"` in THEMED to "season", "event", "trophy" or "pod" so the drawer says where it comes from. Not yet placed on any track, event shop, trophy or pod table. |

Prices are my picks, not measured: a themed skin at 300 crystals is about nine days of free crystals (about 34
a day); the Legendary Pod is 300 too. A crystal is worth 20 coins (economy-2 price table) but a look has no coin
worth, so it is priced as a want, not a need.

## Rook's Ceremonial
Wired as the first themed skin (turn frames + portrait; no pose, no fight pieces yet). In the real game it is
bought in the Store or the drawer for 300 crystals. For testing, `gear.gd _dbg_looks` (capture hook) owns and
wears it on a test save only; smoke tests it on a made-up save.

## Checked
- smoke prints SMOKE OK, with a new check: a look exists only with its art; equip survives a save round trip; an
  old save keeps the old rule; Ceremonial shows its turn frames (not the basic pose) and its portrait; the fight
  falls back to his normal pieces; the Store takes 300 crystals once, refuses a second time and refuses when
  short; the hero quest colourway follows the ladder's top step.
- Pictures (captures_review/): `skins_hero_ceremonial.png` (Heroes page wearing Ceremonial),
  `skins_drawer.png` (the drawer: Basic worn, Five-star locked "5 stars", Ceremonial locked "Store 300"),
  `skins_drawer_colourway_test.png` (with a TEMPORARY copy of Ceremonial as a "Dawn" colourway, removed after:
  the dots, the preview on the platform, BUY 120, "Menus only for now"), `skins_store.png` (Store, Supplies >
  Looks), `skins_fight.png` (a fight wearing Ceremonial: his normal fight pieces, no error).

## Not done / not checked
- No phone check; the drawer was only seen in captures. Not tapped by hand (preview, buy, equip were run through
  the capture hook and smoke, not real taps).
- Faces still showing the old picture: the fight HUD, reward cards and the shard tiles, the Codex, Modes kits
  (they show who the hero IS, so I left them).
- A colourway needs its skin first (and a five-star colourway needs five stars): it cannot be a cheap way into a
  300 skin. Rudy may want it the other way.
- The season track, events, trophies and pods do not give looks yet (hook only, above).
- Each colourway and themed skin has its dot colour set by hand ("dot" in COLOURWAYS / THEMED, CW_DOT for one
  hero); only a folder not in the tables takes its dot from the art (its most saturated colour band, not the grey
  average). Luna can tell us the colour she means for each one.
- The five-star look is called "Five-star" in the drawer; a theme name for it is Rudy's call.
- The Store tile opening the Heroes page on the drawer was not run (no capture or tap): the code path only.

## Questions for Rudy
1. Prices: 300 crystals a skin, 120 a colourway, right?
2. A colourway now needs its skin first: keep it?
3. Which looks go on the season track, events and trophies?
