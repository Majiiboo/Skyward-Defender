# Customisation: what a player can make his own today, and what is missing (2026-12-03)

Read-only audit; no code changed. Rudy, 2026-12-03: no fixed pace; every kind of player should find
something to do outside the fight, and **customisation is a big pillar**. Free players must be able to earn
looks for a lifetime; spenders can buy looks. **Looks never change a number** (skins.gd rule, kept here).

## 1. What exists today

### Cosmetic (changes how things look, nothing else)
| What | Where in the menus | How it is earned | State |
|---|---|---|---|
| **Hero looks** (skins.gd): Basic, Five-star, themed skins, colourways | Heroes page, **Looks** square on the left: a drawer with a big preview, tiles, colourway dots, one gold button (EQUIP / BUY 300 / where it comes from) | Basic: always. Five-star: 5 stars. Themed skin: Store 300 crystals. Colourway: Store 120. `basic/veteran`: top step of hero quests | Built. Drives menu figure, pose, portraits (roster, wingmate, Home profile, Expedition board) and the fight figure when the look has fight pieces |
| **Neon Runner line** (Skins.LINES) | Same drawer; Store > Supplies > Looks | Store, 300 crystals | Art in for **all 12 heroes**: pose + portrait + fight pieces. Rook also has two Neon colourways (Arcade, Toxic). No turn frames (the pose stands in). **Flies in it in the fight** (all 12: LOOK_SETS in hero_fight.gd, checked flying and firing 2026-12-04, REVIEW-neonfight.md) |
| **Rook Ceremonial** | Same | Store, 300 crystals | Turn frames + pose + portrait, no fight pieces ("Menus only for now") |
| **Colourway names** | Drawer dots | Store / quests | 10 names ready (Midnight, Dawn, Veteran, Aurora, Eclipse, Tidal, Royal, Phantom, Arcade, Toxic); only Arcade and Toxic have art |
| **Showcase poses** | Heroes page figure when idle | Comes with the look | 12 basic poses + 12 five-star poses + 12 Neon poses |
| **Hero evolved look** (t3 folder, portrait_t2/t3) | Automatic with stars | Stars (power progression) | Built; a five-star hero may choose to wear Basic instead |
| **Profile picture** | Home, top-left button > profile pop-up > **Change picture** | Any owned hero; follows the look he wears | Built. One tap steps to the next hero (no picker grid) |
| **Looks shop** | Store > Supplies > **Looks** (only shows when something is for sale) | Crystals | Built. The tile opens the hero's drawer; only the drawer's gold BUY spends |
| **Source hooks** | skins.gd SOURCE_TEXT: season, event, trophy, pod | `Skins.grant(save, hero, look)` | **Hook only**: nothing is placed on any season tier, event shop, trophy or pod table |

### Arranging (choices that also change power; they are "make it mine" but not cosmetic)
| What | Where | Notes |
|---|---|---|
| **Loadouts** (loadouts.gd) | Heroes page, Loadout square | 3 named presets: hero, weapon, four base buildings, drone body + pod. One tap switches. Looks are not part of a preset |
| **Base** (base.gd, base_deck.gd) | Heroes > Base tab | Four pods, one building each. A whole **theme** (Fortress, War Machine, Lifeline, Prospector, Starfall) tints the core and pod rims and changes the Core Pulse. The colour is a side effect of a power choice; there is no way to pick the base's look alone |
| **Drone** (drone_data.gd) | Heroes > Drone tab | 6 bodies (3 by pilot level, 3 bought) + 5 pods. Each body has its own picture, but bodies are stats, not looks; no paint jobs |
| **Wingmate** | Heroes page | A second hero; power choice |
| **Settings** | Menu > Settings (General / Fight / About) | Comfort only: sound, music, vibration, left-handed, hints, damage numbers, shake, auto next, performance, frame counter |

### Showing off (collections and records)
| What | Where | Pays |
|---|---|---|
| **Trophies** (Progress.TROPHIES) | Quests > Trophies (also from the profile pop-up) | 10 trophies x Bronze/Silver/Gold, crystals 5/15/40. No cosmetic |
| **Codex** | Quests | Enemies, Bosses, Heroes, Base, Cards; crystals at each quarter. **No Looks page** |
| **Profile card** | Home profile pop-up | Rank name, level + XP bar, highest stage, stars, kills, bosses, hours |
| **Rank** (promotion.gd) | Profile sub-line | 10 rank names (Cadet .. Singularity); a word only, no badge or frame |
| **Season track** | Season page | 30 tiers, free + premium: coins, parts, keys, crystals, shards. **No cosmetics on either track** |
| **Platform achievements** (achievements.gd) | Not wired (no plugin) | Google/Apple badges later |
| **Commander** | Everywhere | The game's narrator; not something the player customises |

### What is NOT there at all
No player name (the profile has a rank word and a face, no name). No profile frames, titles, badges or banners.
No base/core/shield looks apart from theme tints. No drone paints. No thruster-trail or shot colours (shots
take their material from the element, which players must still be able to read). No kill or victory effects.
No Home background choice (Home follows the current planet). No platform (hover disc) looks. No trophy room.
No emotes or stickers. Looks are not part of loadouts and not counted anywhere as a collection.

## 2. Gaps against what players of this genre enjoy (general patterns)

| Pattern players like | Here today | Gap |
|---|---|---|
| A **name and a face** that is "me" (name, avatar, frame around it, a title under it) | Face only | Name, frames, titles |
| **Character skins in themed lines**, with a few earnable for free and premium ones to buy | Strong system, 1.5 lines painted | More lines, colourways painted, free sources placed, fight fit |
| **Collections that count** (a book or room that fills up, with a completion reward) | Codex, trophies (crystals) | Looks not counted; trophies give no lasting mark |
| **Show-off moments** (a victory pose, a slow-motion finisher, a shiny reveal) | Pose only on the Heroes page | Win screen shows no pose; no finisher |
| **Base / home decoration** (the place you defend looks like yours) | Theme tint from buildings | Core, pod, shield looks; Home backdrop pick |
| **Vehicle / companion paint jobs** | None | Drone paints |
| **Trail and effect colours** (thruster trail, muzzle flash, kill burst) | None | Must not hurt fight readability (rule: no clutter) |
| **Season track with a cosmetic at its peak** (free and premium) | Resources only | One look on each track's last tier |
| **Presets** that include the look | 3 kits, no looks | Add the look; more slots as a free reward |
| **Social bits for later** (stickers/emotes, banners) | None | Plan only (ROADMAP-SOCIAL.md); art can start early |

## 3. Ideas, ranked by fun per effort

Effort: S = a day or less, M = a few days, L = a week or more. "Free" = earned by playing; "Looks" = sold in the
Store's Looks tab for crystals. Every idea is cosmetic only.

| # | Idea | Fun | Luna paints | Code | Free or Looks |
|---|---|---|---|---|---|
| 1 | **Place the free sources that already have a hook**: a colourway on the season track's last free tier, a skin on the last premium tier, a colourway for each Gold trophy line, a rare pod find | High | Nothing new at first (use painted looks), then colourways | S: Season.reward / TROPHY_REWARD / pod table call `Skins.grant`; reward card shows the look | Both: the point is that free players earn looks |
| 2 | **DONE (REVIEW-neonfight.md)** ~~Fit Neon Runner in the fight~~ (per-look joint points in hero_fight.gd) so the whole line ships as "flies in it" | High (12 skins already painted) | Only redo pieces that do not fit (memory: redo art over workarounds) | M: per-look pivots, check each hero flying | Looks (a theme line); one hero's Neon could be a launch gift |
| 3 | **Victory pose on the win screen**: the worn look's pose stands beside the rewards | High, show-off | Nothing (36 poses exist) | S: win screen reads `PilotRig.pose_path()`; fight screen rule untouched (end screen only) | Free (shows whatever you wear) |
| 4 | **Player name + titles**: a name on the profile card; titles earned from trophies, planets, ranks ("Hive Breaker", "Flawless") shown under it | High for collectors, needed for social later | Nothing | S-M: save keys, a name field with a word filter, a title list from existing stats, a picker sheet | Free only (titles are proof of play) |
| 5 | **Profile frames**: a ring round the profile face (Home button, profile card, later leaderboards) | High, cheap to paint | 10-15 round frames on black (bronze/silver/gold metal, one per planet, rank frames, two or three premium ones) | S-M: save key, picker in the profile pop-up, draw in hub.gd | Mostly free (planet clears, rank, Gold trophies); 2-3 in Looks |
| 6 | **Colourways for every hero's Basic look** (names already chosen) | High: many cheap looks | Recolours of pose + portrait + fight pieces, 1-2 per hero (24 sets) | None (folders appear by themselves) | Veteran free (hero quests, built); others Looks 120 |
| 7 | **Codex "Looks" page + collection reward**: every look shown, dark shape until owned; crystals or a frame at quarters | Medium-high (collectors) | Nothing | S: Codex CATS + count from skins.gd | Free rewards for collecting |
| 8 | **Home backdrop pick**: any planet you have reached as the Home and menu wallpaper | Medium | Nothing (planet paintings exist) | S: save key read by Backdrop / MenuBackdrop | Free (reach the planet) |
| 9 | **Looks in loadouts** + a 4th and 5th loadout slot earned by play | Medium | Nothing | S: loadouts.gd stores the look; slots unlocked by pilot level | Free |
| 10 | **Hero platform looks** (the hover disc under the hero on the Heroes page and victory screen) | Medium | 6-8 discs on black, same size and angle as the current one | S-M: HeroStand reads a key | Free (planet / boss rewards), a few in Looks |
| 11 | **Drone paint jobs** | Medium | Recolours of the 6 bodies (2 each) | M: a small Looks table for drones like skins.gd | Looks, one free on the season track |
| 12 | **Base core and shield looks**, separate from the power themes: the theme still lights the rims, the look changes the metal and the shield colour | Medium-high but costly | A full core + four pods + shield colour per style (3-4 styles) | M-L: Backdrop.draw_core_base and BaseDeck read a look key; theme tint stays on top so the power read is kept | Looks; one free style at a planet clear |
| 13 | **Thruster trail colours** (hero's flame only, never the shots: the element must stay readable) | Medium | 6-8 flame variants per class, or one white flame to tint | M: flame tint per look; check it on a phone with 40 bugs | Looks + rank rewards later (ROADMAP-SOCIAL) |
| 14 | **Trophy room**: a page with a shelf of cups (Bronze/Silver/Gold), beaten bosses as trophies, and the player's favourite look on a plinth | Medium-high, sticky for long-term players | A shelf background, 3 cup sizes, boss trophy plaques (6) | M-L: a new page; reads trophies, bosses, looks | Free |
| 15 | **Stickers / emotes** (12 hero faces, a few moods) for later social; until then usable as the profile badge | Low now, high after social | 12-24 stickers on black | S now (badge), L later (social) | Free starter set, themed sets in Looks |

Not recommended now: kill effects and shot colours inside the fight (clutter rule; elements must read), and
anything that sells a look with a power number attached.

## 4. Suggested first wave for launch

Goal: every player sees "I can make him mine" in week one, and a free player has a looks goal on every
screen he plays (season, trophies, quests, planets).

1. **Ship Neon Runner fitted in the fight** (idea 2) and make **one Neon look a free gift** on the season
   track's last free tier (idea 1), so every player can own a full theme skin without paying.
2. **Place the free hooks** (idea 1): season tier 30 free and premium, each trophy line's Gold step gives a
   frame or colourway, hero quests' Veteran (built, needs art).
3. **Victory pose** on the win screen (idea 3): no art needed, shows off every look.
4. **Player name, titles and profile frames** (ideas 4 + 5): one Luna job (frames), the rest from existing stats.
5. **Codex Looks page** (idea 7) and **Home backdrop pick** (idea 8): both no art, both reward playing.
6. **Two Basic colourways per hero** as Luna's next big batch (idea 6), sold in Looks at 120, Veteran free.

Later waves: looks in loadouts and more slots, platform looks, drone paints, base styles, trophy room,
thruster trails, stickers when social arrives. Each new hero (HERO-PROGRESSION-PLAN's later roster) should
arrive with a Neon Runner look so the line stays complete.

**Economy note (for the balance re-tune):** looks are priced as wants, not needs (300 / 120 crystals, about
nine / four days of free crystals). With the free sources above, a free player earns a look about every two
weeks of steady play without spending a crystal; buying more is a choice, never a wall.

## Not checked
No phone check; nothing was run. The Neon fight pieces were only found on disk, not seen flying. Prices and the
"a look every two weeks" figure are estimates from the season length and trophy pace, not measured.
Open for Rudy: which looks are free and which are store-only; whether players get a free name change once.
