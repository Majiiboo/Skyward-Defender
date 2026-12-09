# REVIEW: the Trophy Wall as a real screen (9 Dec 2026, DESIGN-DECISIONS N1, TROPHY-WALL-PLAN.md)

Rudy, this is the wall from your plan of 4 Dec, built as its own screen with Luna's 43 pictures.
It is **purely for show**. Nothing on it pays, grants or unlocks anything. No price, reward, unlock or difficulty
number changed, and old saves open as before.

## What it is

- **A lit room.** At the top stands the **spotlight plinth** under a beam, with your proudest trophy on it. Left and
  right of it hang the **six planet-boss plaques**: dark until you beat that boss, then lit with her face in the round
  window.
- **Five shelves** under it, picked with chips: Battle, Long Haul, Skill, Modes, Secrets. Each shelf is two boards of
  three plinths, so the page never scrolls.
- **An earned trophy** stands on its tier's metal plinth (bronze, silver, gold). **One you have not earned** is the dark
  outline of its own shape on the unlit plinth, with its name. **A secret** is a blank "?" with no name until you find
  it; the shelf only says "2 secrets left".
- Under each trophy: its name, three small diamonds (filled = tier reached, hollow = still open) and a thin bar to
  the next tier.
- **Tap a trophy** and a sheet slides up: the trophy large on its plinth, each tier with what it asks, the day you
  reached it (when the save knows), your progress to the next one, and **"Put in the spotlight"**.
- **Tap a plaque** for the boss's name, or the stage whose boss lights it.
- The header shows **"Wall 48%"** with a small bar: tiers reached out of the tiers that are open.
- A tier you have not looked at yet glows softly and wears a small NEW chip until you tap it. On an old save's first
  visit everything counts as seen at once, so a veteran does not get twenty NEW chips.

## How to reach it

Home, tap your **profile picture** (top left), then **Trophies**. That button used to jump to the Quests medals; it
now opens the wall. There is no new Home button and no red dot. Back (and the phone's Back) return to Home.

## What is on the wall today: 23 of the plan's 30 (24 before the review, see "Review" at the end)

**Earned from what your save already has (works on every old save, 16 trophies):**
Enemy Hunter, Sky Shield, Boss Slayer, Flawless, Star Collector, Card Shark, Gem Hoarder, Veteran, Defender, Architect
(all building levels added up), Archivist (Collection pages completed, not the heroes page), Wardrobe (looks earned by
play, never Store looks), Horde Climber, Boss Rusher, Pathfinder (different Expeditions won, 1 to 12), Elite.
The nine old trophies keep their ids and their Bronze, Silver and Gold numbers. The six boss plaques also come
from the save (the campaign is past her stage).

**Earned only from now on (7 trophies; 8 before the review took Against the Grain off).** No old save can answer these, so the game starts counting with this build.
One small block in the save ("tw") holds the counts:
- **Every Hero** (different heroes you beat a planet boss with), **Underdog** (a new furthest stage won with a hero 5
  levels under your best), **Theme Master** (a win with a full base theme, each theme once), **Recipe Book** (different
  evolutions taken in a fight).
- Three secrets: **By a Thread**, **Close Call**, **Bare Hands**. (**Against the Grain** was here; the review took it off the wall, see "Review".)
- These count campaign fights only (not Elite, not Modes, not a borrowed kit), except Recipe Book, which counts any
  fight.

**Not on the wall yet (6 trophies).** They need the fight to watch things it does not watch today, and I did not
change the fight for a show page: **Not a Scratch** (was the base ever damaged), **Clean Kill** (was the hero hit
during the boss), **Steady Hands** and **Autopilot Ace** (was AUTO on or off the whole fight), and the secrets
**Comeback** and **Nova Storm**. Your plan says a plinth nobody can light makes the wall feel broken, so they stay
hidden until they can be earned. The Skill shelf says "4 more arrive in a later update". Luna's pictures for all six
are cut and waiting.

**Starmetal is closed.** The plan says no top tier ships before a sim shows a real player can reach it, and no sim
was run. The numbers are in the table and one switch opens them (`Trophies.STAR_OPEN`). So today a trophy has three
tiers and Luna's Starmetal plinth is not seen yet.

**Dates.** A tier you reach from now on carries its day ("8 Dec 2026"). A tier an old save already had just says
"Earned": the save never knew the day, and I did not make one up.

## What changed outside the new files (three small hooks)

The new files are `trophies.gd` (the table and the counting), `trophy_wall.gd` + `trophy_wall.tscn` (the page),
`tools/cut_trophies.gd` (the cutter), `tools/dev/trophy_save.gd` + `save_trophy.json` (the test save for pictures) and
the `trophies/` folder. I was asked to keep to the wall, the cutter and the profile entry. Counting from now on
needs the fight to tell the wall what happened, so two more files got one small hook each:

1. **hub.gd:** the profile sheet's Trophies button opens the wall (two lines).
2. **progress.gd:** one line. After each fight's record, `Trophies.note_run` counts the "from now on" trophies.
3. **battle.gd:** two lines. The fight's end record now also carries the hero, his health and the hull at the end,
   the ability count and the cards held. Nothing in the fight reads them; only the wall does.

The Quests page still has its **Trophies tab with the ten medals that pay crystals** (600 in all). I left it exactly as
it was, because moving those crystals is an economy change.

## Luna's art

All 43 pictures are cut by `tools/cut_trophies.gd` into `trophies/` (4 MB). Nothing was redrawn: the black is keyed
away, the picture trimmed and scaled; the "not earned" outline is her own shape in one flat tint.
- The trophies key cleanly, including the black a cup's handles close in.
- The six profile rings are cut as her notes say but **not used yet** (frames belong to the titles-and-frames step).
- **For Luna, small:** `plinth_bronze` has a thin pale line under the lid on its left side, and `plinth_spotlight` a
  pale scuff along its bottom-left edge. Both are in her renders, not from the cut. They are hard to see at game
  size; a clean re-render would remove them.
- **A design note for Luna and you:** the plaque's round window is small (about a fifth of the plaque's width), so
  a boss's face in it is tiny on a phone. It reads as "lit or dark", not as a portrait. A plaque with a bigger
  window would show the boss properly.

## Checks

- SMOKE OK, with a new TROPHY block: the art is all there; the old nine keep their numbers; an old save's tiers come
  from its own numbers; the first look writes only the wall's block (no coin, no crystal, no claim); a fight's record
  counts the hero, the evolution, the furthest stage and the secrets; Modes fights, losses and borrowed kits do not
  count; the Quests medals pay what they paid; the page has no gold button; secrets are blank; NEW goes on a tap.
- The long modes check: MODES OK, 78 of 78 (its own save folder). One campaign case played alone afterwards left the
  wall's block in its save, so a real fight does reach it.
- Pictures: `captures_review/trophy/` at 480 x 800, 960 and 1100. Every shelf, a new player's empty wall, and the
  sheets (all tiers reached, next tier, not earned, a found secret, a blank secret, a beaten and an unbeaten boss).
  I looked at every one. Nothing is cut off and nothing
  overlaps at any of the three sizes; the page has no bottom bar. `new_960.png` shows the NEW chip.
- Touch audit (the wall added to tools/dev/touch_audit.gd) at 800, 960 and 1100: at rest nothing on the page is under
  50. Plinths are about 140 wide, plaques 108 x 60, the shelf chips 50 high to the finger (40 to the eye). The one
  thing it lists is the chip just tapped, which measures between 49.5 and 50 for a moment after its own press.

## Not done, and not checked

- **Not built from the plan:** titles and profile rings (and showing them on Home and the end screen), "Share my wall",
  the trophy row on the end screen, the "Go" button in the sheet, the first-open sweep as an animation (an old save's
  wall simply arrives already filled), the red-dot rule, moving the 600 crystals to Career quests, and the six trophies
  and the Starmetal tier named above.
- **No sim was run on any threshold.** The numbers are the plan's first guesses.
- **Not checked on a phone.** Not the touch feel, not the frame rate, not how the dark outlines read in daylight.
- **Nothing was heard:** the page uses the house button sounds only.
- **A real fight was not played by hand to earn a "from now on" trophy.** The quick check feeds the record a fight
  writes, and the long modes check played every mode to its end with the new record in place.
- Bare Hands counts a boss win where the ability was never fired. I did not measure how often that happens by
  accident on the first boss, or what the autopilot does with the ability.
- "Against the Grain" reads the planet's old "resist" element. Since 7 Dec nothing is resisted in the fight, so the
  trophy is the only place that pairing still means something.

## For you to decide (nothing here is built)

1. **The six waiting trophies.** They need small trackers inside the fight (was the base ever damaged, was the hero
   hit during the boss, was AUTO on the whole fight, kills by one Core Pulse, base-falls on the furthest stage).
   Say yes and they are added with the fight work, then the six plinths appear.
2. **Starmetal.** Open it after a sim of each top number, as the plan says, or leave it closed for launch.
3. **Two places called Trophies.** The Quests tab still has the ten medals that pay 600 crystals in all. The plan
   moves those crystals into Career quests (same amounts, same moments) and retires the tab. That is an economy
   change, so it waits for your word. Until then the profile opens the wall and Quests keeps the medals.
4. **The plaque window** is small for a boss's face. Ask Luna for a plaque with a bigger window, or keep it.
5. **The rest of the plan:** titles and profile rings (Luna's six rings are cut and ready), the trophy row on the
   end screen, "Share my wall", the "Go" button.
6. **Bare Hands and Against the Grain** are my reading of the plan against today's game. If either feels wrong
   after you play, they are one line each.

## Review (the night of 9 Dec, a second pair of eyes before the merge; key rv_trophy)

I did not write the wall; I checked it. Short version: **it is good, it pays nothing, and it is safe for old
saves.** I fixed seven small things, one of which takes a trophy off the wall. Nothing about prices, rewards,
unlocks or difficulty was touched by the builder or by me.

**What I checked, and how**
- **Nothing is paid.** I recorded the same fight twice, once with the wall's facts and once without: the two saves
  differ by the wall's own block and nothing else (no coin, crystal, key or stat). The wall's code holds no grant and
  no claim. The Quests medals still pay 5 / 15 / 40.
- **Saves I built by hand:** a brand-new player (0%, no plaque, the spotlight says "Earn a trophy to light it"), a
  dev481-shaped old save (its tiers come from its own numbers, with no dates made up), a mid-game save with new
  tiers, and an end-game save with every number far past Gold (every plinth stops at Gold, all six plaques lit).
  Also four saves with a broken wall block.
- **Every cut picture, at true size,** on a grey and on a dark background: all 43 key cleanly. No leftover black,
  no eaten edges, no bright fringe on the game's dark panels. Nothing needs a new cut. (The builder's two small
  notes for Luna about pale marks on two plinths stand: they are in her renders.)
- **The page at 480 x 800, 960 and 1100:** 36 pictures, every one read at true size. Calm, one star (the room), no
  gold button, nothing cut off, no bottom bar on this page. My pictures: `captures_review/rv_trophy/`; the final
  set for you: `captures_review/trophy_final/`.
- **Back:** the phone's Back closes an open sheet first, then goes Home; the Back button goes Home.
- **Touch:** plinths about 140 wide, plaques 108 x 60, chips 50 high to the finger. The audit lists one shelf chip
  at 49.98: that is the chip it has just tapped, still settling from its own press (measured: 50.0 at rest).
- **Reduce motion:** a new tier still wears NEW, but its glow stands still (in the quick check).
- SMOKE OK with a new block "rv_trophy" after the builder's. The long modes check, in its own save folder: MODES OK, 78 of 78. One real campaign fight played alone left the wall's block in its save, so a real fight does reach it.

**What I fixed**
1. **Against the Grain is off the wall.** Its line says "beat a planet boss with the element she shrugs off", but
   since 7 Dec no element is resisted in a fight, so the wall would have praised something that is not real. It is
   not shown and not recorded. The Secrets shelf has three secrets for now, and the wall counts 63 tiers. (Your
   call below.)
2. **A damaged wall block could stop the page.** A number where a name belongs gave a script error. Now anything of
   the wrong shape is read as empty.
3. **No made-up dates.** An old save that played one fight before opening the wall got that day's date on Archivist
   and Wardrobe tiers it had earned long before. They now say "Earned" like the rest.
4. **"Beat 1 planet bosses"** and seven lines like it now read properly ("Beat a planet boss", "Win an Expedition",
   "Take an evolution" ...).
5. **"Destroy 30.0k enemies"** reads "Destroy 30k enemies".
6. **The NEW chip** hung in empty wall far above its trophy on a tall phone; it now sits by the trophy's top corner.
7. The dark outline of a trophy you have not earned is a little firmer: on the sheet it was almost invisible.

**What I left alone, and you should know**
- The builder's three small hooks outside the wall's files (hub.gd, progress.gd, battle.gd) are harmless: the fight
  only writes five extra facts into its end record, and nothing in the fight reads them.
- A new player's very first visit marks everything as seen, so trophies earned before that visit never wear NEW.
- The Secrets shelf (three plinths) and the Skill shelf (two) look half empty until the waiting trophies arrive.
- The boss face in a plaque's window is tiny (the builder's note 4 stands).
- An older "Trophies" button in hub.gd's old Home code (line 571) still points at the Quests tab. The Home that runs
  today uses the new profile sheet; I did not touch the old code.

**Not checked by me either:** a real phone (touch feel, frame rate, how the dark outlines read in daylight), sound,
a fight played by hand that earns a "from now on" trophy, and any threshold by sim.

**For you to decide (not built)**
- **Against the Grain:** drop it, or give it a new meaning that is true today (for example "beat a planet boss
  with a hero who has no element bonus there"). Luna's picture is cut and waiting.
- **Bare Hands** may fall by accident on the first boss for a player who never taps the ability. It is a secret, so
  that may be fine; say if you want it to ask for stage 20 or later.
- Everything in the builder's own "For you to decide" list above still stands.
