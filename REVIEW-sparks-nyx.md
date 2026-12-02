# Sparks and Nyx against one big target (2026-12-02)

CLAUDE.md "known open 3": Sparks and Nyx were weak at stage 60, about half of Rook's damage on one big target.
Measured first, changed two weapon rows, measured again. Files: `weapon_steps.gd` (the change),
`tools/balance_sim.gd` (a new boss-pace line and the `SIM_BUILD_UP` dial), `tools/dev/smoke.gd` (3 checks).

## In short

- **The trouble was worse than "half":** at stage 60 Sparks needed about **3.3 times** Rook's time to kill the
  Sentinel, Nyx about **2 times**. Sparks never beat her (0 of 6, he died in the fight every time).
- **Why:** their tricks are crowd tricks. Sparks' arcs jump to a *second* bug and his packed shots burst on bugs
  *around* the one hit: on a lone boss both do nothing. Rook's pistol has a charged shot every 5th bolt and a
  build-up on the same bug.
- **The fix, in their own theme, one weapon each:** both now **build up on the bug they keep hitting** (the
  same machinery as Rook's pistol, with the same thin ring round the bug that closes as it builds; no text).
  - **Sparks: static.** Every bolt on the same bug adds 2% to the next, up to +160% after 80 bolts (about
    9 seconds of steady fire). It falls away if he leaves that bug for more than 1.2 s.
  - **Nyx: her blades cut deeper.** Every blade on the same bug adds 4%, up to +128% after 32 blades (about
    3.5 s). It falls away after 0.8 s off that bug.
  - Half as deep from the weapon's first new shape (Lv.10), full from the second (Lv.20). The shape texts say so
    ("bolts on one bug build up static", "blades on one bug cut deeper and deeper").
- **After:** at stage 60 Sparks kills the Sentinel in about **+5%** of Rook's time, Nyx about **+2%**. Both inside
  the 15% aim and not faster than Rook. Crowds: no measurable change (Sparks' build-up is deliberately slow, so a
  normal bug dies long before it matters).

## How it was measured

`tools/balance_sim.gd`, `SIM_KIT=expect` (the kit the economy gives by that stage: hero Lv.45-50 Legendary,
weapon Lv.22-24), `SIM_PILOT=human`, each hero with his own one weapon.

A fight lost at the boss used to say only "still alive after N s". So the sim now also prints **how much of her
health was taken**, and from that **the time a whole kill would take at that pace** ("boss pace" per run,
"BOSS PACE median" per stage; fights shorter than 30 s are left out of the median).

Many fights at stage 60 end in the waves before the boss (Rook too: 2 of 6 reached her in my first set), so for
the boss itself I also ran a **boss bench**: stage 60 with the crowd dial at 1.4 instead of 2.1
(`SIM_CROWD=1.4`), the same for every hero, so nearly every run reaches the Sentinel.

## Boss bench: stage 60, time to kill the Sentinel (median, seconds)

| Hero | Before | After | vs Rook after | Fights (before / after) |
|---|---|---|---|---|
| Rook (pistol) | 170 | 177 (unchanged hero; 30 fights, three sets: 146, 177, 189) | - | 8 / 30 |
| **Sparks (twins)** | **554** | **186** | **+5%** | 8 / 20 |
| **Nyx (rifle)** | **341** | **180** | **+2%** | 6 / 15 |
| Hollow (launcher), not changed | 278 | - | | 8 |
| Orbit (sniper), not changed | 155 | - | | 8 |

Wins in the bench, before -> after: Sparks 1 of 8 -> 17 of 20; Nyx 2 of 8 -> 12 of 20; Rook 8 of 8, then 27 of 30.

How much the same setting wanders: Rook alone gave set medians of 146, 170, 177, 181, 189 and 237 s. A set of
8-10 fights is good to about plus or minus 15%; that is why the final numbers are 15 to 30 fights each.

## The ordinary stages (crowd at its normal size), 6 runs each

Wins, and the boss pace (median time to a whole kill) where the boss was reached.

| Hero | Stage 30 | Stage 45 | Stage 60 |
|---|---|---|---|
| Rook, before | 2/6, beaten in 130 and 159 s | 4/6, 63 s in the fight | 2/6, 148 s (2 fights) |
| Rook, again (same hero, two more sets) | 2/6 and 2/6 | 1/6 and 4/6 | 3/6 and 5/6, about 150 s |
| Sparks, before | 0/6 (never beat the boss) | 6/6, 114 s in the fight | **0/6 (reached her 6 times, never beat her)** |
| **Sparks, after** (two sets) | 0/6 and 2/6 | 6/6 and 6/6, 60 and 107 s | **3/6 and 3/6, 185 and 161 s; beaten 6 of the 9 times reached** |
| Nyx, before | 1/6 | 5/6, 45 s in the fight | **0/6 (reached her once)** |
| **Nyx, after** (two sets) | 1/6 and 1/6 | 6/6 and 6/6, 32 s | **3/6 and 0/6, 197 s; beaten 3 of the 4 times reached** |

Stage 30 is hard for everyone with this kit (Rook 2 of 6 too; the Caldera boss and the crowd), and the change
is small there (weapon Lv.13-14 has only the half build-up). Stage 45 was already fine and stays fine.

## Did they get better at crowds? Stages 58 and 59, normal crowd, 8 runs a set

The build-up was switched off with the dial (`SIM_BUILD_UP=scavenger:0,1,0.6`) for "off".

| | Off (all sets) | On, as built |
|---|---|---|
| Sparks, wins at 58 + 59 | 49 of 76 (64%) | 20 of 32 (63%) |
| Nyx, wins at 58 + 59 | 11 of 44 (25%) | 16 of 60 over four settings from 2.5% to 5% a blade (27%); the built 4% was not run on its own here |

No measurable change. **One thing I tried and threw away:** a FAST build-up for Sparks (+5% a bolt, full after
40) killed the boss as fast as Rook but ALSO won 15 of 16 at stages 58-59 (crowd better, against the brief).
The slow one (+2% a bolt, full after 80, about 9 s) gives the same boss result without that, because crowd bugs
die long before 80 bolts.

Every setting tried (boss bench, median; crowd 58+59 wins):

| Sparks: per bolt, top, hold | Boss | Crowd | | Nyx: per blade, top, hold | Boss |
|---|---|---|---|---|---|
| 10%, 20, 0.6 s | 162 | | | 6%, 16, 0.8 s | 160 |
| 15%, 20, 0.6 s | 121 | | | 8%, 16, 0.8 s | 193 |
| 8%, 20, 0.6 s | 197 | 11/12 | | 5%, 16, 0.8 s | 215 |
| 4%, 40, 0.6 s | 210 | 11/16 | | 2.5%, 32, 0.8 s | 212 |
| 5%, 40, 0.6 s | 178 | 14/16 | | 3%, 32, 0.8 s | 252 |
| 5.5%, 40, 0.6 s | 155 | | | **4%, 32, 0.8 s (built)** | **180** |
| 2.5%, 80, 1.2 s | 157 | 24/32 | | 4.5%, 32, 0.8 s | 163 |
| 3%, 70, 1.0 s | 190 | 28/32 | | | |
| **2%, 80, 1.2 s (built)** | **186** | **20/32** | | | |

(The single sets wander by about 15%, see above; Nyx's crowd showed no trend at any setting.)

## What it changes for the player

- Sparks and Nyx at Lv.10 and Lv.20 weapon shapes: the two shape lines on the Weapon page now mention the
  build-up. Nothing else on any page; nothing new on the fight screen (the ring round the bug is Rook's, in
  their own colour).
- No other hero is touched: Patch (the other twins) and Mirage (the other dark hero) have their own weapon
  rows; smoke checks that only Sparks' and Nyx's weapons build up.

## Not checked / for others

- **Nyx still loses stage 60 in the waves** (base falls in waves 5-9 in most of her runs, before and after).
  That is her crowd clearing, which this brief said not to raise. It is the bigger reason she wins 3 of 12.
- **Hollow is now the slowest on the Sentinel** (bench 278 s, ordinary 424-468 s, 2-3 of 6 wins): his shells
  also lean on the blast around the bug hit. Not mine to change here; the same build-up would fit his drain
  theme badly; a bigger shell on one bug might.
- Not seen with eyes: the ring on a boss for Sparks / Nyx (it is the same drawing Rook's bugs get), not played
  on a phone, AUTO not measured, Elite not measured, the Expedition / Horde / Boss Rush not measured.
- Stage 30 was not re-tuned; everyone's kit struggles there right now (Rook 2 of 6).
- Other builders are changing enemy movement and cooldowns at the same time; these numbers are from before
  their work is merged.

## Review fix (2026-12-02): the build-up leaked onto the bugs around

A second reviewer found that Sparks' build-up also switched on **Orbit's focus code** in the blast: that code
only asked "does the weapon build up, and does the bolt burst?", and Sparks' Packed shots now answered yes to
both. So every Sparks bolt added build-up to EVERY bug within its small blast (36 px), a packed crowd built up
three times faster than one boss, and the bugs around showed the build-up ring after one splash (screen
clutter). The blast damage also carried the boss's full build-up to the adds standing next to her.

**Fixed (battle.gd, three lines, the blast only):** for Sparks and Nyx (`WeaponSteps.BUILD_UP`) the blast no
longer builds up on the bugs around it, and it hurts them with the damage from BEFORE the build-up. Orbit's
focus and every other hero work exactly as before. A smoke check guards both lines.

Measured again (same settings as above):

| | Before this fix | After this fix |
|---|---|---|
| Sparks, wins at 58 + 59 (normal crowd, 8 runs each) | 20 of 32 (63%); off: 64% | 11 of 16 (69%), noise |
| Sparks, boss bench stage 60 (median time to kill) | 186 s (20 fights) | 199 s (20 fights: sets of 207, 186, 212) |
| vs Rook (177 s) | +5% | +12%, inside the 15% aim |
| Boss bench wins | 17 of 20 | 14 of 20 |

So the lift on one big target holds, and the crowd stays where it was. Not checked: how the rings look on a
phone now (they should only show on the bug his bolts keep hitting).
