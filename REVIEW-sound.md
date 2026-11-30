# Sound and feel pass (2026-11-30)

**Read this first: nobody has heard any of this.** I cannot listen. Everything below was done by
measuring the sounds with a meter script and by following ordinary sound-design practice. The
numbers are real; whether it sounds *good* only Rudy can say. The listening checklist at the end
is the part that matters.

Branch: `worktree-agent-ac3296bb63dd7a25b`. Files: `sfx.gd`, `music.gd`, `tools/dev/sfx_probe.gd`
(new), this file; single lines in `battle.gd`, `gear.gd`, `moment.gd`, `chest_reveal.gd`,
`store.gd`, `settings.gd`. The two music files were measured and left as they are.

## 1. What I found (inventory)

About 190 places in the code play a sound, from 33 sound definitions.

**Loudness was upside down.** How loud a sound was had never been set on purpose; it fell out of
each sound's recipe:

- A bug dying ("kill", up to thirty times a second) was one of the LOUDEST sounds in the game
  (-11 dB), louder than a win (-13), a purchase (-16) or the hero being hurt (-16).
- The launcher shot, the blast and a base hull hit were at -10: as loud as the boss arriving.
- The rifle's stream (-38) and its hit (-38) were practically silent: 15 dB under the pistol.
- The twin pistols' shot was 8 dB louder than the single pistol's.
- The music played at -30 dB, only about 6 dB under a pistol shot: music and shooting were level.

**Low sounds a phone cannot play.** The boss growl (centre 96 Hz), the hull hit (136 Hz) and the
launcher (133 Hz) were built almost only from deep tones. A phone speaker gives back very little
under about 300 Hz, so on the phone these were likely a faint click while the meter said "loud".

**One sound doing many jobs.** "level" (two notes) was the run level-up AND the hero's ability
AND a kill-streak milestone AND an ascend AND the unlock moment AND a rare card turning over.
"spit" (the Spitter's wind-up) was also the runner lane warning and the planet hazard warning.
Core Pulse played the "shield hit" sound, pitched down. A supply crate played "buy".

**No sound at all:** the shield breaking, the weak point being hit, a runner caught, low health,
taking an evolution, "not enough crystals".

**Defined but never played:** "shot" and "turret" (removed).

**Machine-gun sameness:** button taps, kills and pickups played at exactly the same pitch each time
(the gun and hit sounds already had a little random pitch from the fight code).

**A small sound could cut off a big one.** With all 12 players busy, the next shot took over the
player that was furthest along, which is exactly the long win or boss sound.

**Not wrong, checked:** no sound clipped, none started or ended with a click, none had an offset.
The throttles (the least gap between two plays of one sound) were sensible; "kill" went 30 -> 45 ms.

## 2. What changed

1. **Every sound has a role, and the role sets its loudness.** Quietest to loudest: a hit (-27),
   a shot (-25), a pickup (-23), a tap / a kill (-21), an enemy warning (-20), a heavy shot or blast
   (-17), a confirmation (-15), hero / base hurt (-13), a big moment (-10.5). So: shots and hits sit
   10 dB under a confirmation, and the rare big moments sit on top.
2. **Loudness is measured the way a phone speaker plays it** (everything under about 300 Hz is
   weighted away before measuring). The deep sounds got a middle layer a phone can play (the boss
   growl has two sour notes around 300 Hz, the hull hit a metal clank, the launcher a mid thump).
3. **Cleaned when built:** a filter removes any offset, 3 ms fade in and 6 ms fade out, a ceiling
   at -3 dB for every single sound, and a limiter on the master output for the instants when a
   dozen play together.
4. **The recipes were rewritten** where they were crude: shots = a fast pitch drop + a short tick;
   hits = a small filtered thump; taps = a soft short tick; confirmations = two or three rising
   notes of a major chord (buy: C-G, claim: G-D-G, card: A-C#-E); "no" = a low short double;
   big moments = a swell into a full chord. Square and saw waves are softened (they alias harshly
   at this sample rate).
5. **Small random pitch per play** on taps (5%), kills (8%), hits (6%), shots (4%), warnings (4%).
6. **23 new sounds**, all hooked in with single lines:
   shield break, weak point hit, low health (two beeps, at most every 2.6 s, only when he is hit
   under 30%), runner lane warning, runner caught, hazard warning, supply crate, streak milestone,
   Core Pulse, an ability sound for each of the six first heroes (the six newer heroes borrow the
   nearest one for now), evolution taken, unlock moment, ascend, rare card reveal, and a quiet
   accent in the hero's element on top of his hits (frost a glassy tink, fire a lick of flame,
   electric a zap, ion a ping, void a wobble, dark a slice; at most seven a second).
   "Not enough crystals" in the Store plays the "no" double.
7. **Win and lose are three-second stings now** (win: C-E-G then a held chord; lose: three falling
   notes onto a low held one), and the fight music drops 9 dB under the result screen until the
   next wave starts.
8. **Music:** 3 dB quieter overall (-15 -> -18), and it dips 4-8 dB for a second under a boss
   arriving or dying, an ability, Core Pulse, an evolution, an ascend, an unlock.
9. **A big sound can no longer be cut off by a small one**; 14 players in place of 12.
10. **No stutter on the first shot:** all 56 sounds are built on a helper thread when the game
    opens (2.2 s on this PC in the background, checked), not in the middle of a fight.
11. **Vibration:** a 12-18 ms tick now comes with buy, claim, upgrade, merge and a card pick, 20-35 ms
    with unlock, evolve, win and ascend, behind the same Settings > Vibration switch (which now
    takes effect at once). The fight's own buzzes are unchanged: base hit 25 ms, hero hit 45,
    ability 30, Core Pulse 55: sensible. The boss scene buzzes 120 ms on arrival, 45 ms every
    0.4 s while she comes in, 160 and then 260 ms as she dies: long, but once a boss. Left alone;
    see checklist 10.

## 3. The numbers

`tools/dev/sfx_probe.gd` prints these (run it after any change to a sound).
"loud" = the loudest 50 ms, in dB under full scale. "phone" = the same with the lows taken away.
Before the pass no sound clipped, clicked or had an offset; after it the same holds for all 56.

### Sounds that existed before

| sound | plays when | before: loud | after: loud | after: phone | role |
|---|---|---|---|---|---|
| tap | any button | -20.0 | -20.3 | -21.0 | tick |
| shot_pellet | pistol shot | -23.7 | -24.3 | -25.0 | shot |
| shot_ball | twin pistols shot | -15.8 | -22.3 | -25.0 | shot |
| stream | rifle stream | -37.7 | -26.3 | -27.0 | shot |
| shot_charge | charged shot | -16.7 | -17.9 | -19.0 | heavy |
| shot_heavy | launcher | -10.0 | -10.6 | -17.0 | heavy |
| boom | blast | -9.2 | -11.3 | -17.5 | heavy |
| hit | pistol hit | -20.2 | -23.8 | -27.0 | hit |
| hit_puff | twins hit | -22.4 | -23.3 | -27.0 | hit |
| hit_soft | stream hit | -38.2 | -28.6 | -29.0 | hit |
| kill | a bug dies | -11.3 | -17.8 | -21.0 | kill |
| boss_hit | hit on a boss | -13.7 | -14.9 | -20.0 | heavy |
| boss_kill | boss dies | -8.3 | -11.6 | -14.3 | big |
| gem | XP gem | -19.4 | -22.5 | -23.0 | pickup |
| coin | coin | -22.6 | -22.6 | -23.0 | pickup |
| card_open | card pick opens | -18.2 | -14.3 | -15.0 | ui |
| card | card taken | -16.1 | -14.4 | -15.0 | ui |
| level | run level-up and others | -17.7 | -14.1 | -15.0 | ui |
| shield | shield hit | -17.4 | -15.5 | -17.0 | alert |
| hull | hull hit | -10.2 | -12.5 | -16.1 | alert |
| hurt | hero hit | -15.8 | -11.7 | -13.9 | alert |
| wave | wave starts | -20.7 | -16.0 | -17.0 | ui |
| boss | boss arrives | -10.9 | -11.1 | -14.8 | big |
| win | stage won | -13.2 (0.9 s) | -10.1 (2.8 s) | -11.4 | big |
| lose | stage lost | -16.7 (1.1 s) | -9.9 (3.0 s) | -13.7 | big |
| upgrade | level up in menus | -16.3 | -13.7 | -15.0 | ui |
| merge | merge / chest lid | -15.2 | -13.5 | -14.0 | ui |
| buy | bought | -15.8 | -14.5 | -15.0 | ui |
| claim | claimed | -15.6 | -14.5 | -15.0 | ui |
| spit | enemy wind-up | -24.1 | -18.1 | -20.0 | enemy |
| locked | "no" | -17.8 | -12.0 | -17.0 | ui |

Removed: `shot` (-22.4) and `turret` (-27.4), never played.

### New sounds

| sound | plays when | loud | phone | length ms |
|---|---|---|---|---|
| weak | boss weak point hit | -15.6 | -17.0 | 130 |
| shield_break | the shield reaches zero | -11.9 | -13.2 | 300 |
| low_hp | hero hit under 30% health | -15.1 | -16.0 | 250 |
| lane | runner lane lights up | -19.5 | -20.0 | 140 |
| caught | runner caught | -17.3 | -18.0 | 200 |
| warn | planet hazard circle | -17.9 | -19.0 | 280 |
| crate | supply crate opened | -14.8 | -15.3 | 420 |
| streak | kill streak 10 / 25 / 50 | -17.3 | -18.0 | 210 |
| pulse | Core Pulse | -12.0 | -14.6 | 760 |
| ab_rook / sparks / frost / hollow / nyx | hero ability | -10 to -13 | -13.5 | 300-700 |
| ab_ember | hero ability | -11.9 | -15.2 | 700 |
| evolve | evolution taken | -11.9 | -12.8 | 1420 |
| unlock | unlock moment | -11.8 | -12.5 | 1380 |
| ascend | hero ascends | -11.1 | -12.5 | 2280 |
| reveal | rare card turns over | -12.6 | -13.0 | 730 |
| el_frost / solar / scavenger / ion / void / nightmare | accent on a hit | -25 to -28 | -28.0 | 45-90 |

Honest note: the deep "big" sounds (boss, boss_kill, pulse, hull, lose, ab_ember) land 2-5 dB
under their role's target on the phone measure, because their low part uses up the room under the
-3 dB ceiling. They may still be too quiet on a phone: checklist 6.

### Music

| file | length | peak | whole-file loudness | each second: quietest / loudest | seam | clip |
|---|---|---|---|---|---|---|
| menu.wav | 64.0 s | -1.9 dB | -14.9 dB | -21.1 / -12.0 | jump 0.0099, under the file's average step 0.0113: no click | 0 |
| battle.wav | 32.0 s | -1.9 dB | -15.6 dB | -22.2 / -14.7 | jump 0.0002: no click | 0 |

Both loops are clean: no clipping, no offset, the loop joins without a jump. The battle loop drops
7 dB for two seconds in the middle (the bar with no drums: meant). The menu loop swells and falls
by 9 dB (meant; if the quiet parts vanish on a phone, say so).
Played level: -18 dB under the file, so about -33 dB: 8 dB under a pistol shot, 18 under a
confirmation. It was -15 (about -30).

## 4. Checked, and not checked

Checked: the probe table (all 56 "ok"); SMOKE OK; one whole simulated fight (stage 10) with no
script error; a run with a real window and silent audio: the helper thread built all 56 sounds,
the limiter is on the master bus, all 56 play, a win sting survives 40 shots fired on top of it,
the music goes down under the result sting and comes back on the next wave and on a track change.
No balance change: nothing here touches the fight's rules.

NOT checked:
- **How any of it sounds.** Not one sound was heard.
- A phone: the speaker, the vibration lengths, the cost of the helper thread on a slow phone.
- The music after import is stored compressed (QOA); I measured the source files, not the
  compressed copies.
- Sound hooks NOT added (I kept to single lines): tab switches and bottom sheets opening (tabs
  already tick through the button tap), a star earned on the result screen (the win sting covers
  it), boss attacks still all use "spit" at different pitches (25 places), the Specialty weapons and
  on-screen evolutions still borrow gun sounds, the six newer heroes borrow ability sounds.

## 5. For Rudy to decide

- Music 3 dB quieter is my call from the numbers. If you liked it where it was, it is one number
  (`BASE_DB` in music.gd).
- The low-health beeps and the element accents are new noise in the fight. If either annoys, each
  is one line to remove.

## 6. LISTENING CHECKLIST (phone, sound on, medium volume, no headphones first)

For each: tell us **too loud / too quiet / too sharp / too dull / fine**, in a word or two.

1. **Shooting for 20 seconds with the pistol.** Is the shot pleasant to hear 5 times a second, or
   does it get tiring / harsh? (Then the same with twins, the rifle and the launcher: is one of
   the four clearly louder than the others? The rifle should be a soft hiss, not silence.)
2. **Bugs dying in a big wave.** Kills should be a soft patter UNDER the shots, not the loudest
   thing. Is it now too quiet to feel satisfying?
3. **Music against the fight.** Can you still hear the tune while shooting? Should the music be
   louder, quieter, or is it right? Same question on the Home screen.
4. **Buttons.** Tap around the menus fast. Is the tick soft and pleasant, or clicky / annoying?
   Then buy, claim and upgrade something: can you tell the three apart, and do they sound "good
   news"? Try to buy with too few crystals in the Store: does the low double read as "no"?
5. **Getting hurt.** Let bugs hit the hero, then the base. Can you tell by ear alone: shield hit,
   the shield BREAKING (glass), hull hit (metal thud), hero hit? Under 30% health there are two
   beeps when he is hit: helpful or annoying?
6. **The boss.** She arrives with a low growl and dies with two blasts. On the phone speaker: can
   you hear them at all, or just a faint rumble? (My biggest worry: deep sounds on a small speaker.)
   When her weak point is open, hits should ring brightly: noticeable?
7. **The hero's ability and Core Pulse.** Each of the first six heroes has his own sound. Does it
   feel like a big moment? Does the music dipping under it feel right, or is the dip distracting?
8. **Win and lose.** Three-second tunes now, with the music dropping low behind the result screen.
   Too long? Too cheerful / too sad? Does the music come back properly on the next stage?
9. **Big menu moments.** Ascend a hero, open a pod with a rare card, take an evolution in a fight,
   see an unlock moment. Do they sound special compared with a normal claim? Any of them too
   long or too loud?
10. **Vibration.** Menus now tick lightly on buy / claim / upgrade: nice or too much? In the fight:
    is the boss's arrival and death rumble (up to a quarter second) good, or too strong?

Also tell us if anything **crackles or distorts** when a lot happens at once (a full wave + a blast
+ an ability), and if any sound is **missing** where you expected one.
