# Overnight UI fixes (2026-12-05)

Ten things the overnight screen captures found on the menus. All ten are fixed. No balance number changed, nothing
new was added, and the fight screen got no new text. Pictures after the fix (480 x 960 and 480 x 854) are in the
session scratchpad, folder ov_caps/fixed/.

## What was wrong, what it does now

1. **Research Lab: the bench drawer was a big empty panel.** The drawer measured a wrapped line before it knew its
   width, so it thought it was very tall, and it never shrank again. It also showed "Fight coins +3%" twice.
   Now the drawer is exactly as tall as what it holds. Closed, it shows the node and START. Pulled up, it adds the
   price and the wait, and the line is no longer repeated. (research_page.gd)
2. **Quests: three tabs were small dark icons with no word.** The tab strip had two choices only: icon + word, or
   word on the open tab only. "Collection" with its icon was a few pixels too wide, so Quests got the second one.
   Now there is a step in between: a slightly smaller icon and word. Quests now shows icon + word on all four
   tabs, like Heroes. The Store and the card book are unchanged. (tab_strip.gd)
3. **Expedition 1: the "Field works" tip covered the hero and named a stop that was not there.** It now shows only
   when a Field works stop is still ahead on that board. (run_map.gd) The "covered the hero" half was only fixed in
   the second look (REVIEW-overnight.md): the card now sits under the top bar, not over the hero's start
   (Hints.show's `top`, run_map.gd `_hint_top`).
4. **Hero and drone level bars read "Lv.16 [full bar] 10".** The number on the right is now never lower than the
   level: "Lv.16 [full bar] 16". This happens with a very old save, and with a drone moved into a body with fewer
   stars. The ASCEND button below already says what comes next. (gear.gd, tab_kit.gd)
5. **Forge: two lines seemed to disagree.** The old "Your next building level needs no parts" sat under "Keeps 30
   Alloy for the Shield Generator's next levels". It now reads "Shield Generator Lv.2 needs no parts. Later levels
   do." When nothing is short, the small grey "Alloy: every fight..." line is hidden. Each part's "i" button still
   says where it drops. (forge.gd)
6. **Campaign planet card: the last chest's ring spilled over the card's edge, and the bar ran through the
   chests.** The star bar now ends further in, so the 30-star chest stays on the card. A ready chest sits in a dark
   socket inside its gold ring, so the bar stops at the ring. (stage_map.gd)
7. **Campaign title was centred.** It now sits on the left after Back, like every other page. (stage_map.gd)
8. **End card: a "WAVE 1" (or a last damage number) stayed frozen behind it, and the "Auto next stage" tick was
   small.** The fight's floating text is cleared when the end card opens. The tick row is now 44 px tall with a
   bigger box. (battle.gd: two small edits)
9. **Research Lab: tree names showed through the top bar, and the chips were small.** The dark band behind Back,
   the title and the chips is now solid. Even at 96% the names still read as grey, because the screen mixes colours
   in a way that lets faint light show. Weapons / Base / Support, Next and Bonuses are now 44 px tall. The small
   line under a node (like "+3%") is never smaller than 10 px.
10. **"What's New" was spelt three ways.** It is now "What's New" everywhere (Home menu, Settings, the sheet's
    title), from one place: WhatsNew.TITLE.

## Checked
- SMOKE OK, with a new "OVERNIGHT UI" block at the end of smoke.gd covering all ten.
- MODES OK, 78 of 78.
- Looked at every fixed page in a capture: Research (open, close-up, bench closed and pulled up), Quests, Heroes
  (Hero, Drone, Forge), Campaign (map and a planet card with ready chests), Expedition 1 map, both end cards,
  Settings > About.

## Not checked
- Nothing was tried on a phone. The drawer's drag on the Research bench was checked only by code, not by finger.
- The Research overview still has no "pinch to zoom" tip. A tap there zooms in already. A new tip would be new
  text, so it was left out.
- The old pre-hero save that gives Rook Lv.16 at 1 star is still converted as before. Only the bar's wording
  changed. Whether such saves should get stars or a level cap is your call (it touches balance).
- The Heat chip on a late-game planet card was not captured (the save used had no Heat). The chest ring fix is the
  same code for every planet.
