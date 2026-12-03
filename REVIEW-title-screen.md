# Title screen (2026-12-02)

Rudy's wish: "like other games, a logo animation when the game first launches, then a wallpaper with
loading text while it loads, and later a login (Google) from that page."

## What it does now

1. **Boot.** The phone's own start screen (the engine's boot splash) is now plain navy with no picture, so
   the name is never shown twice.
2. **The logo moment.** On that navy, the name builds itself in the middle: SKYBOUND slides in from the left,
   DEFENDER from the right, a cyan glow opens behind them, the two little cyan lines grow out from DEFENDER,
   a burst of light goes off behind the name with a soft sound, and a light runs across the letters.
   - 2.2 seconds the first time the game is opened on a day, 1 second every time after that,
     0.6 seconds in Battery saver.
   - A tap skips it.
3. **The title.** The wallpaper fades in, the logo rises to the top and settles, the heroes rise into place,
   and a loading bar appears at the bottom with short fun lines that change every 0.8 s
   ("Charging shields...", "Counting bugs...", "Waking the Hive Mother...", "Fuelling jetpacks..." and five more).
   At rest: the glow behind the logo breathes, Frost floats a little, and a light crosses the name every few seconds.
4. **The loading is real.** While the logo plays, the game reads Home and the heaviest pictures Home shows at
   once (about 100 files: the pilot frames, the nav icons, the pod, the drone, the merge effects, the menu music,
   the chosen hero's pieces and portrait, and the planet of the selected stage) on other threads. The bar follows
   that reading. Once it is full, Home's pages (Heroes, Quests, Store, Modes, Campaign) are read too while the
   title waits for the tap, and whatever finished is handed to Home, so the first tap on those tabs is quicker.
   The bar never waits on anything except that reading.
5. **TAP TO START** (gold, pulsing softly) appears when the bar is full. A tap anywhere goes to Home with the
   normal page change. Home then does everything it did before: the crashed-fight question, What's new,
   Welcome back, the hero gift, offers.
6. **Sign in.** A dark "Sign in" button sits under TAP TO START but is HIDDEN until `Cloud.sign_in_offered()`
   says yes. It says no until Google Play Games is wired in (cloud.gd has the plan). No account code, no network.
7. **Back button** on the title: the first press shows "Press back again to leave", a second within two seconds
   closes the game (same as on Home).
8. The build number sits small in the bottom right corner (1.0-dev428).

## The pictures

Until Luna paints the title, it uses only pictures the game already has, composed like the store banner:
her Hive painting as the sky, her storm planet (the Plasma one) along the bottom, and Rook, Frost and Ember
standing on it with a soft light of their own colour behind each. The name is set in the game's title font
(Oxanium Heavy), white with DEFENDER in cyan.

**When Luna's pictures arrive they are picked up by themselves, no code change:** drop them in
`art_src/title/`, run `tools/cut_title.gd` (keys the black away, crops, scales, writes `title/*.png`),
then the usual `--import`. Names it looks for:
- `title_art` — the whole wallpaper (portrait). With it, the stand-in heroes and planet are not drawn.
- `logo_skybound` + `logo_defender` (+ optional `logo_emblem`, `logo_glow`) — the logo in pieces, so the pieces
  can fly in separately.
- or `logo_full` — the logo in one piece.

A brief for Luna has NOT been written yet (next step if Rudy likes the idea).

## Pictures checked (captures_review/)

- `title_1_logo_arrives.png` — the name sliding in.
- `title_2_flash.png` — the burst of light as it lands.
- `title_3_light_sweep.png` — the light running over the letters.
- `title_4_settling_loading.png` — logo rising, wallpaper and heroes coming in, the bar and a fun line.
- `title_5_tap_to_start.png` — the title at rest (480 x 960).
- `title_6_short_phone_800.png`, `title_7_tall_phone_1066.png` — the same on a short and a tall screen.

## Tests

- smoke: SMOKE OK, with a new check: the game starts on title.tscn, the boot splash has no picture, the
  title's next scene is hub.tscn and exists, the files it reads ahead still exist, no sign-in offered yet.
- New `tools/dev/title_check.gd` (needs a window): opens the title, waits for TAP TO START, taps, waits for
  Home. On this PC: TAP TO START after about 2.2 s on the first start of the day (the logo is the longer part;
  the reading itself finishes inside it), Home open about 0.7 s after the tap. With a tap during the logo: TAP TO
  START after 1.8 s. No errors when it stays on Home long enough for the pages to finish reading.
- lesson_test: OK.
- Everything that opens hub.tscn directly (tests, captures, the Flow page changes, "back to Home") is untouched.

## Not checked

- **Not seen on a phone.** How long the reading takes on the S25 (probably longer than on the PC, which is the
  point: then the bar actually moves), and whether Home really opens smoother. Not measured with frame times.
- Not heard: the soft "shield" sound at the burst.
- Not run: the long modes_check (it never goes through the title; it opens its scenes directly).
- The heroes fade in together, so for a moment Frost is see-through over Rook. Short and soft; left as is.
- The fun lines are only seen one or two at a time on a fast phone (the reading is short). That is fine.

## Questions for Rudy

1. Do you like it as a start? Then I write Luna a brief for the title wallpaper and the logo in pieces.
2. The logo moment: 2.2 s on the first start of the day and 1 s after. Shorter, longer, or every time the same?
3. Should TAP TO START stay, or should the game go into Home by itself once loaded (some games do that)?
