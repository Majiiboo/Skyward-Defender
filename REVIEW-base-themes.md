# Base themes (2026-12-02): what was built

Rudy's decision: the base's seven "links" (pairs of buildings) become named THEMES of four buildings, and Nova
Burst stops being a power card and becomes an active power with its own button and a long wait.

## What changed, in plain words
- **Four themes**, each made of four buildings. Field 2 of them for a small bonus, 3 for a bigger one, all 4 for
  a big one. All four also:
  - give the base the theme's colour: the core's eye glows in it, every pod gets a coloured rim, the shield turns
    that colour (in the fight and on the Base tab's Loadout). This is a stand-in until Luna paints dressed cores.
  - turn the Core Pulse (the tap on the core) into the theme's own power.
- **The old links are gone** (Base.LINKS and the gold lines between pods). They were never saved, so old saves
  need nothing: the themes are worked out from the four buildings on the base.
- **Nova Burst is its own button** (second pass, after a review against Rudy's own words: "an active power,
  the one on the bottom left where you click it and then there's a cooldown"). It is NOT the Core Pulse, so a
  whole theme always keeps its pulse power. After stage 20 is cleared a round button appears over the hero's
  ability button (bottom left; on the right for left-handed players), with a charge ring like the ability's
  and no text. Tap: every bug on screen dies; a boss loses 15% of her health instead. Then it waits 150 s
  (the Core Pulse 70 s, an ability about 40 s); the first charge in a fight takes 60 s. Nothing to pick and
  nothing saved: an old "pulse_pick" in a save from the first build of this is simply ignored. The Core tab
  shows one Nova Burst row under the core (lit with a tick once open, a lock chip before). AUTO presses it
  when 14 or more bugs are on screen. The card itself was already removed on main by the card session.
- **Review fixes (second pass)**: the pulse's charge ring can no longer draw backwards when many wait cuts stack;
  Bastion Burst now knocks pickers off the shield (before, they snapped straight back and kept pecking); the
  Missile Barrage skips bugs it has already finished and counts only the health it really took.
- **Cooldowns**, as Rudy asked: War Machine makes the hero's ability charge faster, and the whole Fortress,
  Lifeline and Prospector make the Core Pulse charge faster.
- **Base tab**: the "Links" sub-tab is now "Themes": one card per theme with its symbol (Luna's link symbols,
  reused), its four building pictures (fielded ones ringed in the theme colour), the 2 / 3 / 4 bonuses as icon +
  number with the reached ones lit, and the pulse the whole set gives. A building's card and detail sheet show
  its themes and how many of four stand. Choosing a building shows which themes go up or down, and how the pulse
  would change. The Core tab shows what the pulse is now, and a Nova Burst row.
- **Fight**: no new text. The theme's symbol sits in the middle of the pulse button (as the pod-1 building did).
- **Home**: Home has no picture of the base today (it lives on the Heroes > Base tab), so nothing was added there.

## The four themes (first numbers, to be tuned)
| Theme | Buildings | 2 of 4 | 3 of 4 | All 4 | Pulse with all 4 |
|---|---|---|---|---|---|
| Fortress (steel blue) | Shield Generator, Hull Plating, Repair Bay, Reactor | Base hits -5% | Base hits -10%, Shield +10% | Base hits -15%, Shield +20%, Pulse wait -20% | **Bastion Burst**: every bug on screen thrown 150 px back and stunned 2.5 s, the wall stands 1 s longer |
| War Machine (orange) | Armory, Radar, Reactor, Hangar | Damage +5% | Damage +8%, Ability wait -10% | Damage +12%, Ability wait -15%, Drone +25% | **Missile Barrage**: 12 missiles at the toughest bugs, each takes 30% of a bug's health (2% of a boss's) |
| Lifeline (mint) | Med Bay, Repair Bay, Shield Generator, Hangar | Health +8% | Health +12%, Mending +40% | Health +15%, Mending +50%, Pulse wait -10% | **Lifeline Surge**: hero +20% health, shield +20%, hull +8% |
| Prospector (gold) | Refinery, Radar, Armory, Hull Plating | Coins +6% | Coins +10%, Crit +4% | Coins +16%, Crit +5%, Pulse wait -15% | **Gold Rush**: every bug on screen loses 25% of its health and drops its coins at once |

Seven buildings are in two themes, the Med Bay and the Refinery in one. With four pods only one theme can be
whole at a time; others can stand at 2 of 4 beside it (Fortress whole also lights Lifeline 2 of 4, for example).
A whole theme is possible from stage 19 (pod 4), Prospector from stage 26 (the Refinery).

## Numbers (tools/balance_sim.gd, SIM_PILOT=human SIM_KIT=expect, 4 runs a stage: wins out of 4)
SIM_THEMES=0 (new switch) turns every theme off, to see what they are worth. At stage 10 only two pods are open.
| Base | Themes | St 10 | St 20 | St 30 | St 40 |
|---|---|---|---|---|---|
| Mixed (Shield Gen, Repair Bay, Armory, Med Bay) | on | 1 | 0 | 1 | 1 |
| Mixed | off | 1 | 3 | 1 | 2 |
| Fortress whole | on | 2 | 0 (reached wave 16) | 0 (15.3/16) | 0 (16/16) |
| Fortress | off | 1 | 0 | 0 (11/16) | 1 |
| War Machine whole | on | 1 | 1 | 0 | 0 |
| War Machine | off | 2 | 0 | 0 | 1 |
| Lifeline whole, first numbers | on | 0 | 3 | 3 | 4 |
| Lifeline | off | - | 0 | 0 | 2 |
| Lifeline whole, after the cut (numbers in the table above) | on | - | 3 | 0 | 3 |
| Mixed with Nova Burst (first pass, as a pulse; not re-measured as its own button) | on | 1 | 0 | 2 | 2 |

What this says (4 runs are few; a single run swings a lot):
- The test player loses most stages from 10 on with or without themes: that is the open evolution question in
  PHONE-NOTES.md, not the base.
- Lifeline at first numbers was clearly too strong (10 wins of 12 against 2 without it); I cut its surge from
  35% to 20% and its mending and pulse bonus; after the cut 6 of 12. Still the strongest; watch it.
- Fortress gets the player much further (wave 15-16 of 16 against wave 11 without) but does not yet turn that
  into wins: it may want a little more.
- War Machine without a Shield Generator loses early at 30-40 whatever the theme does: a base with no shield
  building is weak. That is the buildings, not the theme.
- Nova Burst as a pulse was about as good as the base's own pulse (first pass). As its own button it now comes ON TOP of the pulse: not re-measured.
- tools/dev/theme_check.gd plays each whole theme and Nova Burst in a real fight and checks the pulse does its
  thing (bugs thrown back, missiles hit, hero healed, coins dropped, screen cleared, the long wait).

## What was NOT checked
- Nobody has played it by hand or on a phone; no sound was listened to (the pulse uses its old sound).
- Whether the colours read on a phone, and whether the Fortress blue is different enough from the plain cyan.
- The long check (modes_check.gd) was not run; its base test was updated to the themes. Smoke: OK.
- Expedition run cards and run boosts that cut the pulse wait now stack with the themes; not measured.
- AUTO presses Nova Burst when 14+ bugs are on screen; not tuned. Nova Burst's button was seen in one headless capture (captures_review/themes_nova_btn.png), not on a phone; the cooldown is not cut by any theme, card or boost (open question).
- Stage 50 and 60 not measured. Prospector not measured (needs the Refinery).
- The Core tab shows Luna's Nova Burst card picture; if the card picture is removed with the card, the tab falls
  back to a plain icon.

## Small taste questions for Rudy
- The four themes and their members: keep, or swap a building?
- Nova Burst's wait (150 s): longer or shorter? Should a theme or the Reactor shorten it?
- Should an Elite stage's purple shield give way to the theme colour? (Now Elite stays purple.)

## Luna brief (also in Desktop "Luna to-do 3 Dec/1 base themes/brief.md", with her own pictures as reference)
Four pictures of the core dressed for each theme, same camera, size and place as her `base2_core.webp`, plain
black background, 1024 x 1024, the socket left empty; the theme colour only as light and small hints on dark
metal: `base2_core_fortress.webp` (armour plates and rivets, steel-blue seams), `base2_core_war_machine.webp`
(two small missile racks, a radar dish, orange lamps), `base2_core_lifeline.webp` (rounded panels, two mist vents,
light crosses, mint seams), `base2_core_prospector.webp` (gold trim, a drill head and an ore hopper). In the game
they become `base/core_<theme>.png`. Fortress first, as a check.
