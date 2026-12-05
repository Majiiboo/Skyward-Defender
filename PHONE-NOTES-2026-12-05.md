# Rudy's phone notes, 5 Dec 2026 (morning, dev473)

Status per item: FIX = being fixed now; PICK = waits for Rudy's choice; IDEA = brainstorm with Luna (mock-ups first).

1. **Welcome back pop-up** lists too much on opening. Remove it (the "away for 12 h" line can live in Patrol or go).
   Instead each place shows a small marker when something waits there (Patrol, Research, gifts...). FIX
2. **What's New drawer still pops up on opening.** Do not pop it; keep it only in the Home menu. FIX
3. **Patrol:** "1 collect left today" but you can wait and collect again: confusing. Rudy's idea: one free collect
   when it is full, then 2 more full collects bought with Fuel (5, then 10). PICK (Claude's view in the reply)
4. "I'm guessing the power card redo is not done" (unclear which redo: card art is all in; the deck/loadout idea is
   still a brainstorm). ASK
5. **Home background fight:** a planet behind, per planet/enemy family, the enemies coming from behind it. IDEA
   (Luna mock-ups)
6. **Recruit Beacon overhaul:** it opens like the pods, but recruiting heroes is special: an animation before it
   opens, a beam, then what you got. And quick access: tap a hero you have not unlocked -> go to the beacons. IDEA
7. **Base > building: the gold LEVEL UP bar grows and shrinks**; its font is smaller and not aligned. Match the hero
   page. FIX
8. **Base > "Themes"**: needs a different name. PICK
9. **Base > Core**: what is it for? You cannot do anything there except "Change Pod 1": does not make sense. PICK
10. **Forge > Craft:** craft without coins, only the right materials; more materials and things to craft, spread
    into other parts of the game. IDEA
11. **Forge > Merge:** only Alloy and Plasma Cells can be merged; Void Core says it is the top part and Craft uses it:
    confusing. Needs more things to merge or an overhaul. IDEA (with 10)
12. **Modes > Campaign:** "waiting for you" at the top: move it under the stage name (e.g. "Continue"). FIX
13. **Expedition 1 (landed map):** likes the style and the idea; needs: a cooler entrance (a space pod or ship, not
    a car); the enemy platforms need a better implementation; hard to navigate (where to tap; fights not in order;
    the lines do not meet; you can tap through all platforms but had to go one side; "something behind / in front"
    message was odd); hard to see the vehicle against enemies and buildings (contrast). Bright planet is good as
    variety. IDEA (overhaul with Luna)
14. **Thornwing's wall:** the gaps look boxed/sharp, not defined: Luna renders it better. FIX via Luna brief
15. **Supply pods drop too often** (makes it easier). PICK (balance)

## Done in dev474 (5 Dec, late morning)
- 1 Welcome back pop-up gone: the come-back gift flies to the counters; red dots on Patrol, Lab, Pods, Store, Modes,
  Season, Quests instead. 2 What's New only from the Home menu (dot while unseen). 12 Campaign card: "Stage N · name"
  then "Continue · ...". 7 Base LEVEL UP = the hero page's button (no breathing). REVIEW-pn5.md.

## Luna's views (5 Dec)
- Home background: yes, strongly. Keep background bugs small and dim (not tappable-looking); reuse the Job 10 planet
  bodies as the crowns; 2-3 new paintings at most. Mock-up: art_src/home_bg/home_bg_hive_mock.png.
- Beacon reveal in three beats: charge (~1 s, skippable), a beam coloured by rarity with the hero's silhouette rising,
  then a burst and the hero's card. 4-5 new pictures. Pods stay plain, heroes get the ceremony.
- Expedition 1: a landing pod instead of the car; one clear numbered route with the line through node centres, locked
  nodes chained, the next fight pulsing; the rover the brightest thing (rim light, shadow), enemies darker outline.
- Forge: materials-only crafting yes; spread materials by source (campaign, Expedition, Horde/Boss Rush, crates);
  rename Merge to "Refine" and show its one ladder (Alloy -> Cells -> Void Core); new materials craft directly.

## Rudy's answers (5 Dec, afternoon) and what was done for dev475
- 3 Patrol: yes. COLLECT is free any time (no count); "Fill now" pays a full store for 5 Fuel, then 10, twice a day.
  The free day still pays at most the old best day (REVIEW-pn5b-patrol.md; fills are ~1.6x a stage's coins per Fuel:
  balance pass).
- 8 Themes -> "Sets" (one word in Base.SET_WORD, easy to change to "Building Sets" later).
- 9 Core tab removed; its Core Pulse is one row on Loadout (REVIEW-pn5b-base.md).
- 15 Supply crates every fifth wave (was third). Healing less only if they stay common: balance pass.
- 4 Power cards: the loadout deck is still a brainstorm (Rudy's to continue).
- 5 Home background: Rudy loves Luna's mock-up; plan in IDEAS-EXPEDITION-BEACON.md section 3, waits for his yes.
- 2 What's New: red dot on the menu button and on the What's New row inside (checked: already so in dev474).
- 14 Thornwing: gap narrower (124 -> 96) and the wall is Luna's art now (band + curled tips).
- 13 Expedition and 6 Beacon: Rudy's clearer pictures talked over with Luna: IDEAS-EXPEDITION-BEACON.md.
- New: more target marks at once on later planets; Expedition 1 felt easy (BALANCE-PASS-PLAN.md section 10).
