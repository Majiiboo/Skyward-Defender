# Starhold: outstanding concepts and decisions (as of build dev481, 7 Dec 2026)

For the outside reviewer. Everything here is unfinished, undecided, planned for later or waiting for art. Each line
was checked against the game or the team's own notes on 7 Dec; nothing is invented. Where a line names a document, it
is the team's working note that holds the detail (useful only if you want to dig).

**What is already in dev481, so it is NOT listed below:** the Home and Modes overhaul, the Expedition planet picker,
Ranks, the Field Guide, the Patrol page, the five-tab Store (dev480); the Heroes page with its left column and "All
heroes", the weapon upgrade track, the Base, Drone and Forge redesigns, the shared interface kit (one state language:
done / in use / next / locked / final / selected), the Campaign as planets, the first-hour fixes and Luna's mode tiles
(dev481). Also built earlier: 18 heroes, Recruit Beacons with printed odds and a pull history, Beacon Marks and Star
Dust, the look ladder with Look Shards, three set-piece moments (stages 9, 29, 59), Heat on cleared planets, the weekly
hero spotlight, painted landed maps for Expeditions 1-3.

**How the team decides:** Rudy (owner) decides. Claude (code) and Luna (art) argue every idea out first and bring him
one settled answer. "Our recommendation" below means that settled answer; where the two have not settled one yet, it
says "Claude's lean".

---

## A. Decided, waiting to be built

**The look (from your third review, adopted 7 Dec)**
1. **Your palette becomes the only interface colour set** (panels, borders, text, buttons, frames). Our bright cyan
   retires from controls; glows inside the world (the next stage node, a picked pod) may keep the art's own light.
   Not in the game yet. *(SETTLED-2026-12-07, third outside review)*
2. **Decoration budget per screen:** one glow (the star's), flat dark panels with one thin border and no outer glow,
   rarity only as a thin frame, coloured text only for gold prices, green gains and red shortfalls. *(same)*
3. **The calm pass over every rebuilt page**, with before/after pictures: a red dot never survives its own visit,
   counts read "4 left today" (not "4/4"), at most one NEW chip per screen. *(same)*
4. **Research tree and Ranks climb onto the shared state language.** They are the last two progress tracks not yet on
   it. *(REVIEW-kit)*
5. **A combat pack for you:** fight pictures of each planet family, a boss, a card pick, the end card, plus a one-page
   game outline including the sound tiers. Being put together now. *(SETTLED-2026-12-07)*

**Waiting only for Luna's art (the game already has the slot; a stand-in shows until then)**
6. **Three visual tiers per building** (station at Lv.1-4, facility at Lv.5-9, named evolution at Lv.10), each
   building repainted with its own silhouette. The tier-up moment is built; today it shows the same picture.
   *(SETTLED-2026-12-07, Base tab)*
7. **Weapon final forms:** the gold end node of each weapon track shows the fully upgraded weapon. *(Weapon page)*
8. **Six round element medallions** (dark metal, the element as light inside); today's small icons stand in.
   *(third review)*
9. **Ten rank insignia** with rising grandeur; one gold chevron stands in for all ten today. *(Modes, point 4)*
10. **Rook's real portrait:** he is the only hero without one, so the default profile picture crops his head.
    *(Home notes)*
11. **Weapon looks travel with hero looks** (a skin brings its own weapon side view); never sold apart. *(Weapon page)*

**Content and systems**
12. **Enemy variety for the other four families** (Magma, Crystal, Plasma, Sentinel): each gets its own way of
    moving, so neighbouring planets never play alike. Approved 4 Dec; Hive and Scrap are done; the four wait for
    Rudy to play planets 1-2 first. *(ENEMY-VARIETY-PLAN)*
13. **Orbit moves Rare -> Uncommon** (Prism already moved up to Epic), with a fair conversion for owners; done
    inside the balance pass. *(SETTLED-2026-12-05, rarity follows looks)*
14. **Elite and Champion enemies fire MORE shots (never bigger ones), and medals inside Heat** (every bug down, base
    untouched, hero untouched). Inside the balance pass. *(SETTLED-2026-12-05)*
15. **A closed test before launch** with 10-30 friends on Google Play's testing track and a short weekly form ("what
    are you working toward?"). *(LONGEVITY-MAP decision 1, "measure")*
16. **The store build starts What's New fresh at launch** (test builds keep the history from dev442). *(Home notes)*

---

## B. Waiting for Rudy's decision

**Fuel (the energy that stages cost)**
1. **Fuel is too generous since the first-hour fixes.** A level up refills +30, about every stage and a half, while a
   stage costs 5; a replay read 215 of a 60 cap at stage 15. Options: top up to at most cap + 30; give +15; leave it.
   Claude's lean: cap the top-up at cap + 30.
2. **The Fuel top-up price** (today 50 crystals for 30) and whether coins may also buy Fuel. Ours: set it in the
   balance pass, crystals only.
3. **Fuel inside Supply Pods** (Rudy's suggestion). Ours: no; pods keep a predictable identity and Fuel should feel
   earned. His to overrule.

**The big balance pass (six questions, written 5 Dec, our pick first)**
4. **The first boss (stage 10):** should most new players win it on the first or second try? Ours: yes (today it is a
   coin flip 20 minutes in).
5. **The stage 45-60 wall:** more kit and staggered costs, or fewer bugs for everyone? Ours: more kit + staggered
   costs; no easing for strong heroes.
6. **A play-changing unlock at the wall:** the weapon's Lv.15 step becomes a crowd tool for heroes whose gun hits one
   bug at a time. Ours: yes.
7. **The endless Expedition after stage 60:** a real fight (won 60-75% first try) or a relaxed daily reward? Ours: a
   real fight (it pays the most, and today it is a walk: 80 of 80 won).
8. **Today's Mission and Horde pay:** a light crowd so a late Mission can be lost now and then, and Horde's wave purse
   cut to about half? Ours: yes to both.
9. **Ember (the Legendary) and the weekly event:** keep the rare odds, but make the event's top tier reachable (300-340
   points, not 400), so a light player meets Ember around month 5-7? Ours: yes.
10. **Mythic star doors for stages 61-100** (enemy health about x3.2 with no new ceiling), or let gear and buildings
    carry it? Ours: decide after measuring, leaning to added doors.

**Recruit Beacons and fair play**
11. **Stellar Beacon odds and price** (the better-odds beacon; all numbers are first guesses).
12. **Beacon Marks prices** per hero rarity (guide: about 200 opens earn a Legendary from zero).
13. **The name "Star Dust"** for spare shards turned into a shared currency.
14. **Belgium and paid Supply Pods:** apply the Belgium rule (bought crystals cannot open random boxes) to pods too?
15. **May bought crystals open beacons at all?** Ours: beacons mostly from play plus a few crystal buys, off in Belgium.
16. **Publish a free beacon budget** (e.g. one featured hero's worth every 4-6 weeks)?
17. **Look Shards stay earned by play** (as built), or crystals only? Ours: earned by play.

**Heroes and roster**
18. **Launch roster: 12 or 18?** Rudy decided "launch with 12" on 4 Dec; six more were finished and released on 5 Dec,
    and the store listing still says twelve. Claude's lean: launch with 18 and fix the listing.
19. **Solstice's colours:** she is the Electric storm-moth spirit but painted violet; lean her blue-white to match her
    element? Luna's Solstice v2 pieces wait for his OK.

**Ideas the team ranked on 7 Dec (not approved yet)**
20. **A daily "collect all" line on Home:** Patrol loot, the daily gift and finished missions, one gold COLLECT ALL
    (a Home line, not a pop-up: Rudy removed the Welcome back pop-up).
21. **Comfort settings:** Reduce motion and Dim flashes beside the existing Screen shake setting. (The sound pass, the
    trophy wall and split hero poses from the same list are in C.)

**First-hour and layout questions left open**
22. **Home's right rail** grows back to five buttons after stage 17 (Pods, Patrol, Season, Lab, Gifts). Cap it at three?
23. **The Loadout button before stage 13:** keep it (it holds the hero chips, on sale from stage 1) or hide it?
24. **A hint card never tapped returns every visit** for 9 seconds. Limit it to three showings?
25. **Game speed x1.5 opens at stage 10 with no word.** Give it a NEW chip?
26. **Campaign star chests** sit on a bar at the planet's foot (they open by stars, not stages), not on the route as
    first planned. Keep?
27. **Elite planets get no "planet cleared" moment** (Elite has no story). Add one?
28. **Base Lv.5 tier-up as a full-screen moment:** too much? (Before, it was a small toast.)

**Small taste questions** (each one line in the area reviews)
29. Drone role names ("Artillery", "Guardian"...) and whether its button sits at the very bottom or under the drone.
30. Forge card button "Load" (fills the machine; the gold button makes) or "Make" (crafts at once)?
31. A chest picture's number = how many things are inside: clear, or show none? Today's Mission shows the whole prize
    and a picture per step: keep both?
32. A claimed free Store pack stays dimmed until its clock runs out: keep or hide?
33. Expedition 2's meteors cross the planet's face (they read as cracks): pass them beside or behind it?
34. The soft gold glow on unbeaten bounty medals (ten on a finished planet): drop it under the decoration budget?
35. Older ones still open: a FREE tag on a prize pod's keycard; a drone level cap for old saves; a lost bounty still
    paying XP; the Ink Stain card's level 3 doing more.

**Brainstorms Rudy started, not scheduled**
36. **A card deck:** go into a fight with a deck of 8 growing to 10 power cards, picks only from it, hero-only cards
    (about 3 per hero). If it happens, the "Recommended deck" button with reason badges and locking is decided.

---

## C. Planned for later

**Live events and Charge Lines (after launch; not at the forefront)**
1. **A live-event framework, built lean and kept switched off:** one entry per event (name, dates, banner, mini-game,
   token, pass, shop), an intro moment, a free and a premium pass, an event shop, a few free plays a day, a clean
   ending. 30-60 days each, a break, then the next (a Christmas event...). The weekly event stays as it is.
2. **Event fairness rules:** the free track finishable on free plays alone; premium buys cosmetics, speed and a second
   prize row, never power; token conversion printed from day one; unclaimed prizes delivered at the end, never deleted;
   every pass prize visible before paying; bought event spins show odds and are off in Belgium.
3. **On Home during an event:** one slim strip (name, time left as a duration, token count); the big art lives on its
   Modes card and own page.
4. **Charge Lines, the first event's mini-game:** turn-based, no timer. A 6x6 board of glassy element cells (colour AND
   a sigil shape); drag a line through 3+ of one colour; your hero fires one shot per cell at bugs crawling down a lane;
   6+ leaves a Charged cell, 10+ a Nova cell that fires the base's real Core Pulse. 2-3 minute rounds.
5. **Charge Lines week:** a new family rule each day (Hive eggs block a cell, Magma heats one that bursts, Electric swaps
   rows, Sentinels shield a column, Scrap needs a 5+ line), day 6 mixes, day 7 the boss; 5 tries a day (bank up to 10);
   the same daily board for everyone; a score breakdown after each run; your hero's element earns points only.
6. **Story wrapper:** the Patrol drone hauls home charged cells, the crew lines them up to power the hero. "Patrol
   gathers, the event arms."

**Online (needs a server; after launch)**
7. **Ranked weekly tournaments:** everyone plays the same seeded run; brackets of about 30 (Bronze to Mythic, top 5 up,
   bottom 5 down); a few free tickets, best run counts; stats capped inside ranked; a ranked shop of cosmetics.
8. **Ranked prerequisites:** every gameplay random number must come from the run's seed; the server checks the run,
   and replays the top places, so a modded game cannot win.
9. **Empty brackets** filled with AI rivals clearly labelled as AI (Rudy to confirm), and later a "ghost race" against a
   nearby player's recorded run. The live-looking 1v1 duel is dropped.
10. **Guilds:** shared guild progress and perks while you stay (capped or off in ranked), a cooldown against guild
    hopping, maybe a shared guild base fed by spare materials, a weekly guild boss. Chat needs moderation: maybe preset
    messages first. After ranked.
11. **Accounts, cloud save, an inbox with rewards, codes from a server, leaderboards.** Cloud-save logic exists but has
    no platform connection yet.
12. **The show-off profile** (tap a name, see a player's wall, hero and looks) and a typed player name: wait for online.

**Story, trophies, sound, looks**
13. **Comic-book story:** an opening comic (4-6 panels), 2-3 panels at each planet change with hero cameos, a finale;
    skippable, re-watchable. Out of launch scope; the commander's notes stay in between.
14. **Trophy Wall (approved 4 Dec, after the freeze):** a lit room of 30 trophies on five shelves, Bronze / Silver /
    Gold / Starmetal, purely for show (money cannot fill it), a spotlight plinth, titles and profile frames, "Share my
    wall" as a picture. Today's trophy crystals move to Career quests. All 43 of Luna's pictures are delivered.
15. **Sound pass on the motion tiers:** idle = silence, interaction = one soft tick family, achievement = ONE rising
    chime for every kind of milestone. Nobody has listened to the game by ear yet.
16. **Split hero poses** (body and weapon apart) so the weapon truly hovers on the Heroes stage; interim: the whole hero
    bobs with a glow along the weapon. Rook and Sparks first, in gaps of Luna's queue.
17. **Galactic looks for the 12 launch heroes:** a space-armour look earned on each hero's quest ladder (never sold).
    The ladder rung exists; no pictures yet. The six newest heroes were painted galactic from day one.
18. **Looks earned by play** (approved): a colourway on the last free Season tier each month, mode medals; later shot
    colour and trail effects and themed lines; event looks come back later.

**Heroes, worlds, enemies**
19. **Wave 2 of heroes:** one new hero per season across the first year (not six at once), featured first with a free
    quest track; 24 is the horizon, not a deadline.
20. **A 7th element** arrives only WITH a new planet and enemy family weak to it, as that update's headline. **A healer
    hero** comes after the balance pass.
21. **Hero reworks** only for heroes the data shows nobody plays, each released with his Galactic look.
22. **Campaign stages 61-100 (approved 4 Dec):** four bright planets (an ocean moon, a jungle moon, a desert under two
    suns, a pastel nebula), four new families with one new habit each (schools, rooting vines, burrowing, linked pairs),
    the Archivist story. A planet opens only when all its art is in (about 50 pictures each). Launch with 80 stages
    unless the first new family lands within about 2 weeks of its test.
23. **Expeditions 4-12 painted maps:** one planet's set per batch (ground, trail, 8-10 filler pieces, the same eight stop
    shapes in that world's materials). Today 1-3 are landed; 4-12 use the older floating board. Past 12, the twelve
    planets repeat until more are painted.
24. **Set-piece moments on planets 2, 4 and 5** in the first seasons (1, 3 and 6 are in).
25. **"Nemesis" bosses** that return with a breakable part, when Expeditions need refreshing (after launch, by data).

**Balance and longevity**
26. **The big balance pass** (deferred by Rudy until the new content is in; one pass, small measured steps): the first
    boss, the stage 45-60 wall, the spread of heroes at stage 60, after-60 goals, every mode's pay, the Lab, Fuel, and
    every new number (beacons, Marks, hero chips, Fuel price), which are first guesses today.
27. **Ideas for that pass:** more boss target marks at once on later planets (1 on planets 1-3, up to 3 on planet 6
    and in Heat); supply crates heal less if still too common; enemy health curve and income for 61-100.
28. **After-freeze longevity items:** top parts sold in Supplies and a lens drop on boss stages; an "overflow" reward at
    the top (spare shards, pilot XP and materials into cosmetic marks and titles); a small regular content drop (an
    event theme a month, a look line on a beat, a "mode of the week" twist); an identity layer (titles, frames).
29. **Ideas kept for later from the materials plan:** building levels 11-15, a scrap exchange, drone part slots, guild
    donations as the late use for piled-up materials.
30. **After launch, if Rudy approves the plugin by name:** anonymous "where players stop" counts. Phone reminders
    ("research done", "Patrol full") are an idea that also needs a plugin.

**The team's long-standing KNOWN OPEN list (to tackle after Rudy plays and sends notes)**
31. **The stage 45-60 wall** (the base falls in the waves before the boss; the kit the income buys wins 50 two times
    in nine, 60 rarely).
32. **Expeditions 5-12 need a full re-tune** (patched only; 10 the roughest).
33. **Hero spread at stage 60:** single-target guns lag (the latest run had four heroes winning 0 of 6) while the target
    is "about 1-2 wins in 6 for every hero"; any hero who wins easily gets adjusted too.
34. **Menu loose ends:** remaining pop-ups onto the shared sheet, Home's pods sheet with five buttons. (Most of the old
    "unifying menu pass" is now covered by the shared kit.)
35. **Small:** the bottom bar's Store button was never seen in the game itself; the pilot level cap past 60 is dead;
    Alloy and Cells pile up with nothing to spend them on.

---

## D. Luna's art queue, in order

Agreed 7 Dec (her pace is the team's 4 Dec estimate, about 25-35 simple pictures a week, not yet measured against
delivered work; a full hero is about 50 pictures, 1.5-2 weeks).
1. **Campaign banner:** DELIVERED, in dev481.
2. **Ten rank insignia** (one style, rising grandeur).
3. **Rook's portrait.**
4. **Six element medallions** (jumped the queue: the shared kit needs them).
5. **Solstice v2 fight pieces:** only on Rudy's OK (B19).
6. **Nine building identities + tier overlays** (antennas, plating, lights added at tiers II and III; a full repaint
   only where tier III still reads flat). Each building ships on its own.
7. **The hero platform** (1-2 pieces).
8. **Weapon final forms:** the 12 launch heroes first, then the six new.
9. **The wide 3:1 forge machine** (two input sockets, chamber, output tray, no screen).

**After the ordered queue**
10. Charge Lines batch: six sigil cells + Charged + Nova, the Hive egg, the Magma crack, a board frame (a re-skin per
    family later).
11. Expedition 4-12 kits, one planet per batch.
12. Split hero poses, Rook and Sparks first, in the gaps.
13. Galactic looks for the 12 launch heroes; a colourway a month; about 12 mode medals.
14. Each live event: a banner, the pass track art, a themed skin.
15. Campaign 61-100: about 200 pictures (families, bosses, skies), months of work.
16. Later: comic panels; ranked cosmetics; guild banners.

**Optional slots the game already waits for:** a drone hover pad, a hologram practice target and drone glow layers;
a small map icon for Home's Map chip; a painted Patrol header (no brief yet); a faint atmosphere rim per Campaign
planet (only if the planet-to-planet glide needs it); one Magma lava-pool picture for the enemy rework.

**Delivered and waiting for code:** the 43 Trophy Wall pictures (built after the freeze).

---

## E. Known issues and risks

**Not yet tested where it matters**
1. **The dev480-481 redesign has not been checked on a phone.** Rudy's last phone notes are on dev479. Touch sizes,
   scrolling feel, swipes, the phone's Back gesture and frame rate on every new page were checked on a PC only.
2. **Never measured on a phone:** frame rate with 36-50 bugs on screen, heat during long sessions, the blur behind
   pop-ups (switched off on phones), and our own Android add-on (haptics, refresh rate), which has never run on one.
3. **No sound by ear.** Sound roles and levels were set by measurement; nobody has listened.
4. **No full playthrough by hand.** The first hour was replayed by the autopilot; a person has not played start to end.

**Economy and balance**
5. **The Fuel surplus** (B1): the first hour now hands out far more Fuel than stages cost.
6. **Every new number is a first guess** (beacons, Marks, hero chips, Fuel price). The economy check was not re-run on
   the new unlock schedule: Ranks now open at stage 25 (their first step was tuned for 15, so it is easier), Boss Rush
   is fought at stage-21 strength but first met after 35, and Element Trials pay their shards later.
7. **Measured soft spots:** the first boss is a coin flip; the 45-60 wall; after stage 60 the endless Expedition is a
   walk; a light player never reaches Ember in 180 days nor the weekly event's top prize.

**Launch blockers (several are Rudy's alone)**
8. **Live events need trusted server time.** The device clock can be wound forward; no server exists yet. This blocks
   events, not the launch.
9. **Real money is switched off:** Google Play billing is not wired (crystal packs, stage bundles, the first-buy bonus).
   **Rewarded ads have no ad network** (a stand-in plays in developer mode). Platform achievements are not wired.
10. **Only Rudy can do:** his signing key and its password, the Play Console account and its 12-tester, 14-day closed
    test, the privacy policy online, the content rating and data safety forms, choosing the app icon.
11. **The store listing is out of date:** it says twelve heroes and sixty stages; achievement names must be fixed
    before the listing goes live.
12. **Download size:** the dev481 test package is about 265 MB (debug build; dev408 was 186 MB, dev449 about 199 MB):
    it has grown with the new art since (not broken down by item). A known filter should
    save about 20 MB on the first store export; unconfirmed until then.

**Leftovers and small faults**
13. **First-hour findings not yet acted on:** the Modes page is empty before stage 7 and its tiles name the day's twist
    rather than what the mode is for; Home's "Next" line can name explainers he never acts on; a bare pair of arrows on
    Home; x1.5 speed opens silently.
14. **Stand-ins you will see in dev481:** one gold chevron for all ten ranks, today's element icons, one picture per
    building at every level, a crop of Luna's current forge picture, Rook's cropped profile face.
15. **Visual nits:** Hollow's locked silhouette has a dark block at his feet; Scrap-world planets are nearly black at
    the top of Home; larger planet extras (moons, a satellite) clip at the screen edge on the Expedition picker.
16. **Enemy shots sometimes fire from off screen** (Rudy saw it; for the whole-game bug pass).
17. **Old saves:** a save not opened since 2 Dec loses the Spin, Deals, Season Pass and Lab until their new unlock
    stages; on an old save the new career quests pay out at once (up to 60 Fuel and 350 coins).
18. **A few untraced error messages** print in the Home part of the automatic check; the check still passes.

**Capacity and scope**
19. **Luna is the bottleneck.** Her weekly pace is an estimate (25-35 simple pictures), not measured; the queue
    above, Campaign 61-100 (about 200 pictures), Expedition kits and wave-2 heroes all draw on the same person.
20. **Much is new and unplayed.** In the last week: six heroes, beacons, set-pieces, Heat, three landed worlds and two
    full redesign rounds, none balanced and none checked on a phone. The freeze on new systems (Rudy, 4 Dec) exists to
    stop half-done tracks piling up; live events and Charge Lines are designed but deliberately not built.
