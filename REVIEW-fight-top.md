# REVIEW: the top of the fight screen (5 Dec 2026)

Two jobs: (A) the fight's announcements take turns, (B) the enemies' planet at the top of the Campaign sky.

## A. Announcements take turns

**Before:** every banner was drawn the moment it was asked for. In Luna's review of dev476, "RUNNER! Catch it in its
lane" ran straight over the NEW ENEMY card and neither could be read. My stage 12 capture found a second clash: the
fight's twists ("QUICK CHARGE: ...", "THICK SHELLS: ...", the lines under the top bar) showed under the NEW ENEMY card
too. STAGE CLEAR was also added on each of the outro's first frames (three copies on top of each other). Two new bugs
in one wave: the second card replaced the first. A NEW VARIANT card was skipped if a card was up.

**After:** all of them go through one queue (`_announce` in battle.gd):
- One at a time. When two want the screen, the NEW ENEMY / NEW VARIANT card goes first. The others follow in order of
  urgency: hazard circle, RUNNER!, SUPPLY DROP!, WAVE 1 (with its wave name), the twists.
- The screen counts as busy while a banner is up (1.1 s), the card is up (4 s), a boss makes her entrance or a mini-boss
  her name stripe, the stage 1 ability lesson runs, the first fight's DRAG TO FLY tip or the stage's star box is up.
  The WAVE banner still shows with those last two, as it was designed to.
- A waiting banner is dropped when it no longer matters: its runner is gone, its circle has landed, its crate is
  broken, its wave is over, or it has waited 6 s. The twists can wait 20 s, because they apply to the whole fight.
- **No warning is lost:** a first-time lesson (RUNNER!, a planet's hazard circle) only counts as taught once it is SHOWN.
  If it gets dropped, it comes back with the next runner or circle. NEW ENEMY cards are never dropped. Two new bugs now
  get two cards, one after the other.
- STAGE CLEAR clears the queue and shows at once, one copy only.
- No new text was added. The small pop-ups on a bug, the hero or the base (crit numbers, POISONED, SHIELD +12,
  EMERGENCY SHIELD) stay where they happen: they are not announcements. The "x1.5 unlocks after stage 10" tip answers
  a tap, so it shows straight away too.

**Pictures looked at:** stages 12, 26 and 36, and the stage 20 boss. In every frame, one card or banner at a time. The
boss's own NEW ENEMY card now waits for her entrance and the star box, then shows alone (frame 190 of the boss capture).

## B. The planet at the top of the Campaign sky

**What it is:** a dark crescent at the very top of a Campaign fight: the lower edge of the enemies' home planet. Its
rim glows faintly in the planet's colour. It is cut from Luna's Expedition planet bodies by
`tools/cut_planet_crowns.gd`, giving one 480 x 160 picture per planet (`skies/crown_<planet>.webp`). The cutter scales,
darkens and softens them. Nothing is redrawn.

**Planet mapping** (`BODY_FOR` in the cutter, chosen by looking at all 12 bodies):

| Campaign planet | Luna's body | Why |
|---|---|---|
| Hive | exp_7 | dark rock split by green glowing cracks (the hive's green) |
| Scrap | exp_5 | dark riveted metal plates with small orange lights |
| Magma | exp_2 | black crust and lava rivers |
| Crystal | exp_4 | frost and ice crystals |
| Plasma | exp_10 | violet storm bands with lightning |
| Sentinel | exp_12 | black sphere ruled with gold lines: a machine planet |

**Luna's guard, how it is kept:**
- **Backdrop only.** Her colours × 0.5, desaturated by a quarter, and no pixel brighter than 0.32. The top bar's shade
  sits over it as well. The rim glow is a 1.5 px line at 45 % (plus a soft 5 px line at about 16 %).
- **Hides nothing.** It is drawn right after the sky, before the base, the bugs, the shots and the boss. Everything in
  play is drawn over it. A smoke check confirms this draw order.
- **Top sliver only.** Its lowest point is at y 100 (HUD_H + 30). The hero can never fly above y 110. At the sides the
  crescent curves up to about y 30, so the card row stays clear.
- **Bosses unaffected.** The Salvage Queen comes down over it and is fully seen (boss capture).
- **Campaign only.** Not drawn in Expeditions, trials, Today's Mission, events, bounties, Horde, Boss Rush or the Try
  window.
- **Cheap.** One picture and two arcs a frame. The texture is looked up once per planet. Nothing moves, so the "Remove
  animations" setting has nothing to stop.

**First try vs now:** with the rim exactly where the top bar's shade ends (y 86), the stage 12 capture showed nothing:
the shade hid it. I lowered the rim by 14 px, raised the darkening from × 0.42 to × 0.5, and added the faint rim glow.
In the captures it now reads as a subtle planet edge: dark, with a thin coloured rim, and the nebula hidden behind it.

**Not built:** the optional "bugs fade in from behind the rim". Bugs spawn at y 30-60, where they can already be shot.
A fade would break the rule that an enemy is fully visible the moment it can be hit, so I left it out.

## Not checked
- Not seen on a phone. The crescent is soft on purpose (480 px wide, stretched about 2.25× on a 1080-wide screen). It may
  look too faint or too soft there; the dials are `DARK` and `LUMA_MAX` in the cutter and `CROWN_GLOW_A` and
  `CROWN_RIM` in Backdrop / battle.gd.
- The Hive, Plasma and Sentinel crescents were not seen in a fight (only the cut pictures). Captured in a fight: Scrap
  (12), Magma (26), Crystal (36) and the Scrap boss (20).
- A phone with a large notch: the picture reaches 74 px above the field, under the top bar's dark band.
- The long check (modes_check.gd) was not run. Smoke covers the queue order and the crescent rules: SMOKE OK.

Captures (git-excluded): captures_review/annq/planets_sheet.png, boss_sheet.png, s12_sheet.png, crowns.png, bodies.png.
