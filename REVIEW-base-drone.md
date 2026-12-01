# Base tab and Drone tab rebuilt (2026-11-30, branch worktree-agent-a6f281760f1bd074b)

No rule, price, unlock or number changed. Only how the two tabs look, how you move in them, and the words.
Pictures: `captures_review/base_drone/` (`before_*.png`, `after_*.png` contact sheets with the Hero tab
beside them; single shots in `before/` and `after/`; names ending `_1040` = tall phone, `_640` = small phone).

## What was wrong before (the two-second test, screen by screen)
- **Base**: one long scroll. From the top: a Research Lab tile, a helper sentence, a small base, a card with
  up to five chips and a locked sentence ("Lv.5 · Emergency shield: once a fight, a broken shield comes back
  at 30%"), three buttons, and only then, under the fold, the nine buildings. The lab tile was the first
  thing the eye met. Nothing told you what a building does without reading. The Details sheet was seven
  boxes of sentences.
- **Drone**: a small drone in a card, then three grids one under the other (Body, Weapon pod, Support drone)
  running two screens deep. No body or weapon said what it does anywhere: no line, no number. Locked ones
  carried "Pilot Lv.14" in gold (gold should mean "act now"). The support drone was explained by a sentence
  at the very bottom.

## What each tab looks like now, and why

### Base: four sub-tabs instead of the scroll
- **Loadout** (opens here). The base as it stands in the fight is the one big thing: core, four pods, your
  buildings ON the pods, each pod's level beside it, a padlock and "Stage 10" on a closed pod, a gold line
  between two linked pods, gold beads running from pod 1 into the core (pod 1 shapes the Core Pulse).
  Under it ONE card for the pod you picked, laid out like the Hero card: name, level as ten dots (the 5th
  and 10th bigger: perk and evolution), one short line, "Shield +24% → +32%", small gold chips for what is
  live on top (its link, its pulse shape), one gold LEVEL UP with its cost, then Change and Details.
  Tap a pod to pick it; tap it again, or tap an empty pod, to choose what stands there.
- **Buildings**. All nine as picture cards, three across, no scrolling: picture, name, level (gold with a
  small arrow when you can afford the next level), ONE icon + number for its job (shield +24%), the pod it
  stands on as a small number badge, the price on one you can build, a padlock and "Stage 14" on a closed
  one, NEW on one that just opened. A tap opens the building's sheet.
- **Links**. The seven pairs as pictures: two buildings joined by a line. The line is gold and lit when
  both stand on the base, dashed when not; buildings you do not own are dark shapes. Name, two words, icon +
  number ("Bulwark · Base hits · -10%"). No sentences.
- **Core**. The core itself, large, with the pulse shape's name, one short line and "Pod 1 · Shield
  Generator"; a Change shape button; the Research Lab tile lives here now (it used to sit on top of the tab).
  Before stage 7 the core is a dark shape with a padlock and "Stage 7".

**Sheets (all the standard bottom sheet)**
- *Choose a building* (from a pod): what stands there → the candidate, pictures side by side, then the
  numbers: "Damage +12% → 0" red with a down arrow, "Repair 0 → +3.0%" green with an up arrow, a link that
  would be lost or gained, the pulse shape if it changes. Under it the buildings you own as cards. Gold
  PLACE, outline Remove.
- *A building* (from Buildings, or Details): picture, the short line, level dots, "now → next", then one
  row each for its Lv.5 perk, its Lv.10 evolution, its links (the partner's picture) and its pulse shape:
  gold with a tick when live, grey with a padlock chip ("Lv.5", "Pod 1") when not. Gold LEVEL UP or BUILD;
  "Place on a pod" when it is not fielded. Levelling inside the sheet keeps the sheet open: the level and
  the number swell, the dots fill.
- *Which pod?* and *Pick a shape*: four pod cards; the pulse shapes of the buildings you own, with
  "Now: Long Wall" against "Then: Loaded".

### Drone: four sub-tabs instead of the scroll
- **Drone** (opens here). The drone large and hovering on a soft light of its element, its three parts as
  squares at its sides like the Hero page (Body left; Weapon and Support right; a tap goes to that part's
  tab). One card under it: name, element, rarity, "ATK 3.6" and "1.17 s", the level bar, ONE gold button
  (LEVEL UP with its cost, or ASCEND at the cap with what it needs).
- **Bodies** / **Weapons** / **Support**. Picture cards, three across. Each says its job with one icon +
  number (Scout: fire rate +30%; Warden: blocks, 5 s; Spark Bot: +2 bugs; a weapon: the ATK your drone would
  have with it). A tick marks the one in use; closed ones are dark with a padlock and "Pilot Lv.14" (grey,
  not gold); bodies for sale show their price, red when you cannot pay.
- *A part's sheet*: picture, one short line, then your drone's numbers with this part against the part in
  use: "Damage 3.6 → 2.5" red, "Shot every 1.17 s → 0.90 s" green, "Range 520 → 380" red. Gold USE, or
  UNLOCK with its price (coins and parts, "or 120 crystals" under it), or a padlock chip.
- *Support*: three cards (Guard, Collector, Medic) with their number at your Hangar's level; the sheet shows
  what the next Hangar level would make it. Without a Hangar on the base the three are dark with a padlock
  "Hangar" and one line.
- Not unlocked yet (pilot level under 8): the Scout as a dark shape, a padlock "Pilot Lv.8", a bar of how
  far you are, one line. (In practice the Drone tab is hidden until level 8, so this is a safety net.)

### Motion (the same family as Research and Quests)
Cards fade in one after another when you arrive; a sub-tab change fades the body in (0.18 s); a placed
building flies from its card to its pod and the pod flashes; on a level-up the level and the number swell,
the drone's ATK counts up and its bar runs; the gold button breathes only when you can pay; the drone
hovers. Under Battery saver: no hover, no breathing, no flight, and the base stops animating. The base only
animates while it is on screen. Nothing is rebuilt for a tap on Loadout (the base is kept, the card swaps).

## Every text I rewrote (old → new)

**Buildings: the line** (old line had the number in it; the number is a chip now)
| Building | Old | New line | Chip |
|---|---|---|---|
| Shield Generator | Base shield +%d% | A stronger shield over the base. | Shield +8% a level |
| Repair Bay | Mends %s% of the shield and hull after every wave | Mends shield and hull after every wave. | Repair +1.5% |
| Armory | Hero damage +%d% | Your hero hits harder. | Damage +3% |
| Med Bay | Hero health +%d%, and he heals a little after every wave | More hero health, a patch-up every wave. | Health +5% |
| Hull Plating | Base hull +%d%, hits on the base hurt less | A thicker hull. Hits on it hurt less. | Hull +8% |
| Hangar | Drone damage +%d% | A stronger drone, and a second one. | Drone +10% |
| Reactor | The hero's ability charges %d% faster | The hero's ability charges faster. | Ability +4% |
| Radar | Runner lanes and hazards warn %d% earlier | Earlier warnings for runners and hazards. | Warning +8% |
| Refinery | Coins from fights +%d% | More coins from every fight. | Coins +4% |

**Lv.5 perks**
| Building | Old | New |
|---|---|---|
| Shield Generator | Emergency shield: once a fight, a broken shield comes back at 30% | A broken shield returns once, at 30% |
| Repair Bay | Repairs are doubled while the hull is below half | Double repairs under half hull |
| Armory | Crit rate +5% | (same) |
| Med Bay | Second wind: once a fight, a blow that would down the hero leaves him standing | Survive one deadly blow a fight |
| Hull Plating | Runners that get through do half damage | Runners that slip through hit half |
| Hangar | Your gun drone hits 20% harder | Gun drone hits 20% harder |
| Reactor | Every fight starts with the ability ready | Start with the ability ready |
| Radar | A caught runner pays double | (same) |
| Refinery | 2 more Alloy for every stage cleared | +2 Alloy for every stage cleared |

**Lv.10 evolutions**
| Name | Old | New |
|---|---|---|
| Aegis Dome | When the shield breaks it bursts: bugs near the base are stunned 3 s and lose 20% health | A breaking shield stuns and hurts nearby bugs |
| Nanoforge | A standing shield mends itself: 1% every 4 s after 8 s without a hit | A shield left alone mends itself |
| War Forge | Every 12th hero shot is a sure crit | Every 12th shot is a sure crit |
| Trauma Ward | Once a wave, a hero under 30% health gets 15% back | Once a wave: 15% health back when low |
| Bastion Plate | The first hit on the base in every wave does nothing | The first base hit of a wave does nothing |
| Carrier Deck | Your gun drone fires 25% faster | Gun drone fires 25% faster |
| Overdrive Core | The Core Pulse stands 2 s longer | The Core Pulse lasts 2 s longer |
| Deep Scan | Runners are scanned as they arrive: they come in at half health | Runners arrive at half health |
| Mother Lode | Every 10th coin you pick up is worth five | Every 10th coin is worth five |

**Links** (old sentence → two words + number)
Bulwark "Hits on the base are 10% weaker" → Base hits -10%. Field Hospital "Mending after a wave is 50%
stronger, base and hero" → Mending +50%. War Room → Crit rate +4%. Arsenal → Hero damage +5%. Drone Bay →
Drone damage +20%. Capacitor "The Core Pulse recharges 25% faster" → Pulse recharge +25%. Prospector →
Coins +10%.

**Pulse shapes**
Long Wall "the wall stands 1.5 s longer" → The wall stands 1.5 s longer. Patch-Up "it mends 8% of the hull
(8% more shield when the hull is whole)" → Mends 8% of the hull. Loaded → Hero shots +25% for 5 s. Healing →
The hero heals 12%. Ram "bugs it catches are shoved 60 px back up" → Shoves caught bugs back. Scramble →
Gun drone fires twice as fast, 6 s. Power Surge → Ability gains 25% charge. Target Sweep "bugs it catches
are marked for 6 s: every hit on them crits" → Caught bugs take crits for 6 s. Shakedown → Caught bugs drop
half their coins. New, for the pulse itself: "Tap the core: a wall that stops everything."

**Drone**
| Thing | Old | New |
|---|---|---|
| Scout | Fire rate +30% | Fires fast, hits light. (chip: rate +30%) |
| Striker | Harder hits, longer range | Hits hard from far away. (ATK +15%) |
| Warden | Blocks a shot every 5 s | Slow fire. Blocks a shot every 5 s. (5 s) |
| Spark Bot | Hits arc to 2 more bugs | Hits jump to 2 more bugs. (+2) |
| Wisp | Its bolts pass through 1 bug | Bolts pass through one bug. (+1) |
| Night Bat | Crit rate +15% | Fast, far, and more crits. (crit +15%) |
| Twin Blaster | Twin quick bolts | Two quick bolts. |
| Beam | Instant beam, never misses | An instant beam. Never misses. |
| Repair Pod | No guns: patches the base shield 1.5 a second | No gun. Mends the base shield. (+1.5/s) |
| Magnet Pod | No guns: gathers gems and coins near it for you | No gun. Pulls in coins and gems. (150) |
| Missiles | Homing missile with splash | A homing missile with a blast. |
| Guard | Blocks a hit on your hero every 9.0 s | Blocks a hit on your hero. (9.0 s) |
| Collector | Brings in pickups from 212 px away | Brings pickups to you. (212) |
| Medic | Heals your hero 0.6% a second | Slowly heals your hero. (+0.58%/s) |

Gone altogether: "Tap a pod, then a building. The base stands from the first second of a fight."; "Put a
Hangar on your base and a second drone flies with you: a Guard, a Collector or a Medic." (now "Field a
Hangar on your base to fly one."); the buy-a-body question (five lines, now "Unlock Spark Bot?" and two
short lines); "DRONE SIDEKICK ... It unlocks at pilot level 8 (you are level 3)".
The old long texts are still in base.gd / drone_data.gd for the other pages that read them (Quests >
Collection, the fight); the short ones sit beside them (Base.LINE, PERK_SHORT, EVO_SHORT, LINK_SHORT,
PULSE_SHORT; DroneData.BODY_LINE, BODY_JOB, POD_LINE, SUPPORT_LINE).

## Things I changed that are not only looks (say if you want any back)
1. **Moving a building that already stands on another pod now TRADES places** with the one on the target
   pod. Before, the old pod was left empty and you had to fill it again. Same bonuses either way.
2. **A new building goes onto the first free open pod** (before: only onto the pod you were looking at).
3. **The drone's ATK number now includes its rarity bonus** (the fight always applied it; the page left it
   out, so ASCEND showed no gain). Display only.
4. An ordinary level-up no longer shows a "MILESTONE!" toast (the card answers). Lv.5 still toasts its
   perk, Lv.10 still gets the full-screen EVOLVED moment (with the short line).
5. NEW chips need to remember what you have opened: a small new save entry, "ui_seen". On an existing save
   everything open today counts as seen, so nothing lights up falsely.

## Code notes (for the lead)
- gear.gd: the Base and Drone tab code is OUT of it (about 720 lines removed: `_refresh_base` body,
  `_base_card`, `_base_details`, `_on_base_build`, `_on_base_level`, the old and the CLEAN `_refresh_drone`
  bodies, `_on_drone_unlock`, `_pop`). What is left is two small hooks (`_refresh_base`, `_refresh_drone`)
  and the capture hooks. Nothing else in gear.gd was touched. If the surfaces builder edited lines inside the
  removed functions, the merge will conflict there: take the deletion.
- New files: `base_tab.gd` (BaseTab), `drone_tab.gd` (DroneTab), `tab_kit.gd` (TabKit: the picture card,
  stat chip, compare row, level dots, the flying picture, the NEW memory). Every surface comes from
  UIKit.glass / pill / panel / sheet_frame, so the shared surface recipes reach them. TabKit's pick card could
  move into ui_kit.gd later (the Forge and Collection could use it); I kept out of ui_kit.gd today.
- `base_deck.gd`: levels under the pods, padlock on closed pods, no "PULSE" word, stops when hidden / saver.
- Capture hooks: `_dbg_base|sub|n`, `|pod|n`, `|picker|pod,name`, `|sheet|id`, `|podsheet|id`, `|shape|name`,
  `|level|pod`, `|place|pod,id`; `_dbg_drone|sub|n`, `|part|body,wisp`, `|support|medic`, `|level`, `|body|id`.

## Found on the way (not changed)
- Every building stat, perk, link and pulse shape I show IS read by the fight (checked in battle.gd). Nothing
  shown does nothing.
- The Medic support drone heals the hero every second. Your rule is "no free healing". It is an older
  design; I left it. Your call.
- The first-time hint card for the Base ("Up to four buildings; slots open at stages 5, 10 and 18...") is two
  lines of text over the bottom of the tab until tapped (hints.gd, not mine). With pods now showing their
  own padlock and stage, it could be cut to "Tap a pod to change it."
- unlocks.gd still points the Research Lab to "Heroes > Base"; it is now Heroes > Base > Core.

## What I did NOT check
- Nothing on a phone. Motion was seen only as still frames (a building in mid-flight, a level-up with the
  toast); the feel of it is unjudged.
- Taps were driven through the capture hooks, not a finger. Buying a drone body with crystals, ASCEND on the
  drone, Remove from pod, and "Send home" were not driven (by code only).
- Battery saver was not captured (code paths only).
- The NEW chip was not seen in a capture (it needs a save that opens something after its first visit).
- Sounds not heard.
- The long modes test (modes_check.gd) was not run: no fight code was touched. Smoke: OK.

## For Rudy to decide (taste)
1. Sub-tab names: Base = Loadout / Buildings / Links / Core; Drone = Drone / Bodies / Weapons / Support. OK?
2. The Research Lab tile moved from the top of the Base tab into Core. It is still on Home. Good, or do you
   want it back on Loadout?
3. A pod: first tap picks it, second tap opens the chooser (and the card has a Change button). Or should the
   first tap open the chooser at once?
4. Trading places when you move a fielded building (point 1 above): keep?
5. On a weapon card the number is the ATK your drone would have with it. Or would you rather see the fire
   rate?

## Pictures Luna could paint (none are needed for this to work; nothing was drawn in her place)
All on a plain black background, same style as the building pictures.
- **Three support drones** (today they borrow other pictures: the Guard is the Warden body, the Collector
  is the Magnet pod, the Medic is the Repair pod): `drone/support_shield.png`, `drone/support_collector.png`,
  `drone/support_medic.png`, 256 x 256 each: a small round helper drone seen like the drone bodies; Guard
  with a little shield projector (cyan), Collector with a magnet scoop (gold), Medic with a green cross lamp.
- **Nine pulse shape icons**, 96 x 96 (paint at 256), one simple glowing symbol each, readable at 34 px:
  `icons/pulse_shield_gen.png` (a long wall), `pulse_repair_bay.png` (a wrench or patch), `pulse_armory.png`
  (a loaded round), `pulse_medbay.png` (a heart), `pulse_plating.png` (a ram / shove arrow),
  `pulse_hangar.png` (two fast drone bolts), `pulse_reactor.png` (a surge bolt), `pulse_radar.png` (a target
  sweep), `pulse_refinery.png` (falling coins). Today the building's own picture stands in.
- **Seven link icons**, 96 x 96: `icons/link_bulwark.png`, `link_hospital.png`, `link_war_room.png`,
  `link_arsenal.png`, `link_drone_bay.png`, `link_capacitor.png`, `link_prospector.png`. Optional: the two
  building pictures joined by a line already read well.
- **Hull Plating** (`base/bld_plating.png`) is very dark navy on a dark card and is the hardest building to
  see in a grid; a lighter rim or a little more light on it would help (same size, same outline).
