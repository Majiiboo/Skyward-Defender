# Weapon page overhaul (2026-12-02, from Rudy's phone notes)

## What Rudy saw (captures_review/wpn_before_*.png, hero_before_*.png)
- **The green square.** The weapon sat on a big glow whose circle was larger than its box, so the box cut it into
  a flat square with sharp corners (green for Sparks, olive for Blaze, blue for Rook).
- **"Weird circles leading into the weapon".** The Weapon button on the Heroes page drew three stacked circles
  behind the weapon (a leftover "depth" effect), was coloured by the OLD gear set of the weapon (green for every
  twin-weapon hero), and showed the weapon from ABOVE (`fight/top_*.png`).
- **"The icon does not change from Rook to Sparks".** Picking another hero repainted everything except the Weapon
  button: it kept the old hero's weapon until the page was opened again. A real bug.
- **Hovering pistols cut off.** The weapon bobbed up and down and rocked; the twin pair sat so close to the edges
  of the box that the bob cut them off.
- **"Ball lightning · Pairs · 3rd: Arc".** Three short tags that said nothing to a player.

## What changed (captures_review/wpn_after_*.png for all 12 heroes, hero_after_*.png, switch_after_rook.png)
- **The stage** is a dark rounded card lit softly from inside in the HERO'S ELEMENT colour (one smooth glow that
  fades to nothing before the edge, no rings), a pool of light on the floor and a soft shadow under the weapon.
  Only the light breathes, slowly. Green only for the electric heroes (Sparks, Patch).
- **The weapon** is HIS weapon from the side (muzzle right, grip down), still, fitted whole inside the box with a
  margin, never clipped. Twin weapons are a pair: the same pistol twice, the second a step behind and in shade,
  both whole. The upgrade "light sweep" and the fade-in after a switch stay.
- **The Weapon button** on the Heroes page shows the same side picture of his weapon (the pair for twins), on a
  rounded dark card edged and lit in his element colour. It now changes the moment you pick another hero.
- **How it fires** is one card: his element, what it fires in big letters ("Ball lightning") and ONE plain line
  ("Twin shots; every 3rd arcs to a second bug"). The whole card is the button to the details (as the old pill was).
- **How it grows** is a ladder, one row a step: a round badge with the level (10 / 20 / 30), a short name, one line
  of what it does, and its state on the right: "IN USE" (its chip is fitted), "Not fitted", the NEXT step
  outlined in his colour with "N Lv. to go" (or "Ascend first" when his level cap is below it), later steps
  dimmed with a lock. The Specialty is the special last row in its red, with "Legendary" until it opens.
- The chip sockets lost their thin line up to the weapon.
- Plainer step lines in weapon_steps.gd (meaning kept): Blaze "The flame-claws reach 20% further", "Every other
  swipe adds a fifth flame-claw", "Four waves of heat in a fan"; Tundra "The shell bursts into a ring of 12
  icicles"; Patch "Bugs the gear rolls through take 50% more damage", "A bolt that bounces still hits at 80%
  strength", "Coins drop 50% more often"; Mirage "The decoy copies every 2nd shot"; Inkwell "Puddles are 50% wider".
- smoke.gd: a new check that every hero has his one weapon, a weapon picture of his own, three named steps and a
  Specialty. SMOKE OK.

## Waiting on Luna
- Brief: Desktop `Luna to-do 3 Dec/3 weapon side views/brief.md` (+ `references/`: each hero's weapon today and his
  portrait). Twelve side views, muzzle right, black background, same camera and size, a small add-on each
  (lightning on Sparks' welders, frost on Frost's sprayer, embers on Blaze's gauntlets ...). Sparks first as a check.
- They drop in with no code: `art_src/wpn_side/wpn_side_<id>.png` -> `tools/cut_wpn_side.gd` -> `gear/wpn_side_<id>.png`
  -> the page and the button use it (gear.gd `_side_pic`). Twins painted as a pair are drawn once. Tested with a
  stand-in picture for Mirage (captures_review/dropin_mirage.png), then removed.
- Until then each hero shows the best side picture he has. Blaze's (`heroes/blaze/side_weapon.png`) still looks
  like a view from above, and Mirage's curved pistol reads oddly turned; both wait on her renders.

## Not checked
- Not on a phone: the page was captured headless at 480 x 960, where the shader surfaces (rule 7) are switched
  off; on the phone the cards get their usual lit-surface recipe on top.
- Not tapped by hand: the How-it-fires card opening the details, the Try window, chip sockets (the code paths are
  the same as before). The long check (modes_check) was not run (menus only changed).
- The upgrade animation was not watched moving (only the code path is unchanged).

## Second look (review of 2026-12-02, three findings, all fixed)
- **The Weapon button was still green for Sparks.** Sparks is Energy and Energy's colour is green, so "lit in his
  element" looked just like what Rudy complained about. The button is now a neutral dark card with a quiet white
  edge for every hero; his element is only a faint glow behind the weapon (gear.gd `_draw_slot`).
  (captures_review/hero_after_sparks.png)
- **The Heroes page showed through the weapon page** ("Lv.30", "ASCEND" and "HERO" as ghost text behind the chip
  sockets and the top line). The page body is now fully opaque; the ghost text is gone in every capture.
- **Step lines:** the last unclear ones rewritten: Inkwell "Coated bugs slow 40%; puddles 50% more often and
  wider", Mirage "The seekers hit 50% harder", Nyx "Ghost-flame burns 50% harder", Tundra's Glacier "The shell
  shatters into four more icicles" (his fire card calls it a shell). All 12 weapon pages captured again with the
  new text (captures_review/wpn_after_*.png, steps_1..3.png): every step line fits its row in at most two lines.
- Seen, not changed (outside this item): the big UPGRADE button reads dark grey in these captures (the test save
  cannot pay, or the hero is at his level cap). Not checked whether it turns gold when it can be paid.
