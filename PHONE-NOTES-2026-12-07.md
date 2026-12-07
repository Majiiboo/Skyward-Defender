# Rudy's phone notes, 7 Dec 2026 (dev479, page by page)

## 1. Home page
1. Planet at the top: the planet of the current stage/planet should hover over the top (a half or a quarter showing,
   enemies coming from behind it). Not too bright (the top holds a lot of information). Now he cannot see it, or it is
   very dim.
2. The asteroids floating in the background read as outlines with a dark-blue middle: do they have a design? Look at it.
3. Profile icon (top): Rook's head is cut off when small; opened, it is cut from above the neck/chin and cuts his head.
   Wants a better default profile picture.
4. Stage card ("Stage 20 Scrap Belt" + element chip): "Strong here: Electric ... more damage" -> drop "more damage"
   (strong already says it). Less wording. Same for "Weak here".
   QUESTION for us: drop the weak element box altogether? Either you are strong on a planet or standard; why would Void
   be weaker? Wants our opinion.
5. "All planets" (strong here / weak here list) is too much information: simplify. "All elements" says the same.
   Idea: a simple version here, and a fuller information page (weaknesses, strengths) under the hamburger menu /
   settings, for people who want to read.
6. "Scrap Yard": what does "Next radar after stage 20" mean?
7. Enemy list: likes it. Call it just "Enemies" (or similar). Drop "Good against" + the buildings, and drop the
   repeated "Electric strong here" (it is elsewhere already). Simplify the page.
8. Left/right arrows: good. Quest/chest-to-claim line that takes you there: good.
9. Right-side buttons: the pod moves up and down too much: keep it still. The Patrol drone's hover is fine.
10. Patrol: the box runs off the screen (buttons and writing past the edges) until you press Collect, then it is fine.
11. Patrol: after collecting, rename "Fill now" to something like "Claim again" with the Fuel symbol and the amount.
    (After Fill now, Collect turns gold again and can be pressed again.)
12. Fuel info: likes it (+1 every 6 minutes). Keep the rules (no stockpiling past the cap). Simplify the text: just how
    much you get and how it builds, not per-stage / elite / waste numbers.
13. Buying Fuel: a way to buy more when you run out (coins or crystals), e.g. to keep playing past 60.
14. Tapping coins should go to the Store to buy coins, not an info box. Tapping crystals goes to the Store but lands on
    Supply Pods: it should land on the crystal purchase tab.
15. What's New (hamburger): likes it; wants it more detailed: build number (devNN), what was upgraded/added, and older
    versions too: a list of updates with what was new in each.
16. Recruit button: when you hold beacons to open (1, 10, any), make it glow / pulse.
17. Otherwise Home runs very smoothly. Settings: later.

## 2. Modes page (Rudy wants an overhaul, brainstormed by the three of us)
1. Mode icons: about four of them grow and shrink, the rest are still: make them consistent, or all still pictures.
   They need a rework, Campaign most of all (a small picture of a planet; he could not tell what it is).
2. "Continue · a chest awaits": reword to something about a reward.
3. Today's Mission: do not write "New today" (it already says today); put a NEW tag beside the name instead. The
   same for Scrap Rush. One consistent place for NEW across all modes.
4. Expedition: Back from the Expedition page goes to Home; it should go back to Modes.
5. Expedition layout we talked about: NOT a list of stages. One big centred planet that shows what that planet is like;
   left/right to change planets (that is how you pick an expedition); the info now in the boxes goes into that layout.
   Going back to Expedition 1 shows it as beaten.
6. Campaign (from Modes): he did not know the Campaign map (bounties, extra levels, story) existed; Home already starts
   the next stage, so he forgot it. Make it more easily found.
7. The story pops up every time he opens Campaign: only the first time.
8. Campaign platform: take the hero off his stage (looks odd next to it). Put the boss on a boss stage; otherwise plain.
9. Campaign stages are replayable with harder missions and better rewards (keep).
10. Campaign planet boxes: drop "weak to" (it is on Home). A simpler box: what the planet is, what unlocks it, its
    enemies. Fix the whole thing and make it accessible.
11. Modes in general: each mode opens its OWN PAGE (like Expedition), not a drawer pop-up? Or keep drawers for some
    (Today's Mission, Scrap Rush)? Wants our opinion.
12. Scrap Rush (event, event tokens): he has not tried it; it should unlock later. Modes should unlock gradually in a
    consistent order, not all at once (with the Campaign too it is a lot).
13. Promotion: needs an overhaul; brainstorm with Luna. Trials: not played yet. Horde: reached wave 37; got hard; fine.
14. Rewards everywhere: do not list every exact prize (a whole bunch of parts wastes space); show a pod / chest /
    one picture instead (not hidden, just not a long list).
15. "Next Boss Rush after stage 21" at the bottom: not needed. Simplify the page.
16. Overhaul the page: what it holds, how it is lined up, when each mode unlocks.

## 3. Heroes page (Rudy's overall look; rough ideas, to brainstorm with Luna; refs in captures_review/ref/heroes)
Big picture: the game's main problem is INFORMATION DENSITY and VISUAL HIERARCHY: buttons, icons, stats, currencies,
upgrades, hero cards, dots and navigation all compete at once. Nothing is bad alone; together the screen feels busy.
1. Hero page: give the hero breathing room, fewer distractions around him, a bigger SHOWCASE area: the hero is the
   star, everything else supports him. Ideas: an idle animation, weapons floating, electric effects (Sparks), a
   glowing platform.
2. Side navigation: today left = Weapon, Loadout, Looks; right = Talents, Stats, Cards, Ability. Maybe group:
   COMBAT (Weapon, Loadout, Ability) and PROGRESSION (Talents, Stats, Cards). Keep every function; organise it.
   One consistent icon and label style (not different sizes and treatments).
3. Hero info panel (Sparks: Electric, 3 stars, Common, quest 5/10, attack, health, defense, level progression,
   level up): too much. Simplify (ref: a mock-up with name + element chip, Lv.20 + progress bar 20/30, three stat
   tiles Attack/Health/Defense, "Next level +6% Attack", one gold LEVEL UP · 2,260).
4. "Quest 5/10": what is it? A quest for that hero? Maybe it does not need to be there.
5. Hero selection grid: keep the grid, improve it: slightly larger portraits, consistent rarity borders, a small
   level on owned heroes, a subtle selected animation, unlock requirements on locked heroes, the filters (element,
   rarity, owned, locked).
6. Level up: make the next level's gains more prominent; less empty space between sections; milestone levels stand
   out on the progression line; resource requirements easy to tell from the level-up cost; on level up animate the
   stat increase and an energy burst around the hero. Make it feel rewarding.
7. Weapon page: the weapon preview is the centrepiece (what players enjoy looking at). Improve the upgrade tree's
   visual progression: instantly see what is unlocked, active, next, locked, and what the final evolution looks
   like. Legendary upgrades get a distinct look (a major achievement). Maybe a small preview of what the weapon
   becomes fully upgraded; maybe more distinct weapon styles, maybe as skins.
Next from Rudy: Base and Drone notes, then his mock-up images.

## 4. Base, Drone, Forge (rough ideas, to brainstorm)
1. Base: buildings VISIBLY EVOLVE as they level up (e.g. the Repair Bay grows from a small repair station into an
   advanced facility); not necessarily that advanced, but levelling should feel satisfying to look at.
2. Base: the central base (core) and its connected buildings slightly more visibly prominent.
3. Base: the selected building's information panel easier to scan.
4. Base: each building a distinct visual identity.
5. Drone page: more visual balance (a lot of unused space under the upgrade panel); the drone a little bigger; a
   more detailed showcase of the drone's combat role; its current weapon and support equipment shown clearly; a
   compact drone progression section; customisation that feels like building your own combat companion.
6. Forge: the crafting machine takes a lot of space without saying enough. Make the process visual: the resource
   transformation shown clearly with animated resources moving when crafting; Merge and Craft tabs more visually
   distinct; clearly show what the player can craft NOW (no exploring each resource to find out).
## 5. Rudy's principles for every page
- Navigation: reduce competing visual elements.
- Information: a clearer hierarchy.
- Progression: unlocks and milestones more exciting.
- Visual consistency: standard cards, button spacing and icons.
- Satisfying animations on upgrades and unlocks.
Next from Rudy: mock-up images.
