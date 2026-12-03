# Store pictures: what Google requires, and a shot list of eight

Checked against Google's own pages on 25 November 2026. **Shot list, captions, alt texts and the feature graphic updated 2 December 2026 for the new name, Starhold: Chibi Heroes, and build dev436 (twelve heroes).** The same plan in short is in LISTING.md sections 5 and 6. Another builder makes the pictures. This file tells them what to make and tells you what to check before you upload.

**Where they go:** Play Console > **Grow users > Store presence > Store listings** > the main listing, section "Graphics".

Sources:
- Screenshots, feature graphic, video: https://support.google.com/googleplay/android-developer/answer/9866151
- Icon design rules: https://developer.android.com/distribute/google-play/resources/icon-design-specifications
- What pictures may not show: https://support.google.com/googleplay/android-developer/answer/9898842

---

## 1. What Google requires

| Picture | Size | File type | How many | Other limits |
|---|---|---|---|---|
| **App icon** | 512 x 512 px | 32-bit PNG, sRGB | 1 | At most 1024 KB. |
| **Feature graphic** | 1024 x 500 px | JPEG, or 24-bit PNG without transparency | 1 | |
| **Phone screenshots** | Each side between 320 and 3,840 px. Portrait 9:16 for this game. | JPEG, or 24-bit PNG without transparency | 2 at least, 8 at most | At most 8 MB each. The long side may be at most 2.3 times the short side. |
| Tablet and Chromebook screenshots | Each side between 1,080 and 7,680 px, 9:16 or 16:9 | Same | 4 at least, if you add them | Optional for launch. |
| Preview video | A YouTube link | | 0 or 1 | Optional. Google recommends one for games. Not needed for launch. |

**Make the phone screenshots 1080 x 1920 px, portrait.** Three reasons:
- It is exactly 9:16, which Google asks for.
- Google says a game needs at least three 9:16 screenshots of at least 1080 x 1920, showing real play, to be eligible for its larger screenshot layouts.
- It stays inside every limit in the table. A screenshot taken straight from a tall modern phone can be too tall (longer than 2.3 times its width) and would be refused.

**Deliver all eight.** Google allows 2 to 8. Eight is what a serious listing shows.

---

## 2. Rules for what the pictures may show

From Google's pages. These are the ones that get listings refused.

**Do**
- Show the real game, captured from the game. Google asks that the first three screenshots above all show actual play.
- Keep captions short. A caption may cover at most 20% of the picture. Make it big enough to read on a phone.
- Keep pictures sharp, not stretched, the right way up.

**Do not**
- No words about rank, awards, price or promotion: "best", "#1", "top", "new", "free", "sale", "discount", "million downloads".
- No calls to act on the store: "download now", "install now", "play now", "try now".
- No phone frames around the screenshot, no badge of any store, no other companies' names or logos.
- Nothing that names or shows a particular store or phone platform. The pictures are meant for both stores, and one of them forbids other platforms' names, icons and imagery in an app's pictures.
- Nothing that will be out of date soon ("Christmas update").
- Nothing that is not in the game.
- No bloody or frightening picture in the icon or the feature graphic. (The game has none.)

**Special care for this game**
- **Do not make it look like a children's game.** Google may refuse a listing that looks aimed at children when the game is not made for under-13s (see CONTENT-RATING.md). The heroes are small and cartoon-like, and the name now says "Chibi". So lead with action, swarms, bosses, the base and the sci-fi worlds. Use Blaze, Ember, Nyx, Hollow or Rook as the face of the listing. Keep the penguin, the raccoon and the owl as heroes among twelve, not as the icon.
- **Nothing from the developer side.** No "DEV MODE" switch, no "1.0-dev436" build label, no frame counter.
- **No stand-in title picture.** The title screen uses stand-in art until Luna paints it; do not capture it.
- **No money prices.** Do not capture the Store page while it still shows the crystal packs with dollar prices.
- **No ads, and no sign-in screens.** Once the game has ads, never capture one: an ad is someone else's picture, and it will be gone tomorrow. Do not capture the platform's sign-in or achievement pop-ups either: they show a platform's name and look.
- **No caption about ads, accounts or playing without a connection.** The launch build has ads and sign-in. The eight captions below say nothing about any of it. Keep it so.
- **No stand-in art.** If a card still shows a borrowed picture, pick another card for the shot.

---

## 3. The app icon

- 512 x 512, a full square. **Do not round the corners and do not add a drop shadow.** Google rounds the corners itself (30% radius) and adds its own shadow.
- Fill the whole square with artwork. Avoid transparency: where the icon is see-through, Google's page background shows.
- No text, no badges, no "new" or "free" ribbon.
- It must read at the size of a fingernail. One bold shape: for example the hero's helmet in front of the glowing dome, or the dome with a bug diving at it.

**The icon inside the game must match.** Today the project has no launcher icon set, so the installed game would show the engine's default icon on the phone. The builder has to set the launcher icons in the Android export settings (the main 192 x 192 icon and the adaptive foreground and background, 432 x 432 each) from the same artwork. This is on the builder's list in CHECKLIST.md.

---

## 4. The feature graphic (1024 x 500)

It sits at the top of the store page, and behind the play button if you add a video later.

- Put the important part in the middle. Google crops the edges in some places, so keep the name and the main figure away from them.
- Google advises strong colours, and advises against pure white, pure black or dark grey backgrounds. The game is dark navy, so bring the colour in: a planet's glow, the shield dome, bolts and fire.
- No fine detail. It is often shown small.
- Do not just repeat the icon.
- The game's name may be on it. No other text is needed. No "free", no "new", no "play now".
- Suggested picture: the dome and its four pods at the bottom, the swarm coming down in a wedge above it, one hero between them firing upward, a boss shape in the sky behind, the name in the middle: "STARHOLD" large, "Chibi Heroes" smaller beneath it.
- **Done 2 December 2026:** store_assets/feature_1024x500.png is now made from Luna's art by `tools/make_store_assets.gd`: the four heroes of her title painting (Blaze the lion in front, the penguin, Nyx, Patch) fill the left two-thirds, they melt into her stormy sky with the swarm, and her winged STARHOLD / CHIBI HEROES logo sits on the right in a pool of shade. Nothing in it is drawn by us. It is not the "dome, swarm, boss, hero" picture suggested above: that one would need a new wide painting from Luna (see ASSETS-TODO.md). The store icon (store_assets/icon_512.png) is her app icon, Nyx firing between two bugs, with nothing added.

---

## 5. The shot list: eight screenshots

All portrait, 1080 x 1920. Captions at most five words, placed in a band at the top that covers no more than a fifth of the picture. The order matters: the first three are what most people see.

| # | Shot | What must be on screen | Caption | Words |
|---|---|---|---|---|
| 1 | **The fight** | A Campaign stage from stage 11 up, so that two formations come down at once. The hero in the lower middle firing upward. The base at the bottom with its shield dome and four pods. Damage numbers, coins dropping. | Defend the dome below | 4 |
| 2 | **The card pick** | The pick screen with three power cards side by side in different colours, one showing its level pips. The fight frozen behind it. | Pick a power card | 4 |
| 3 | **An evolution at work** | Stage 20 or higher, a big crowd on screen and an evolved card clearly firing. Lots of light. Blaze or Ember as the hero. | Evolve your cards mid-fight | 4 |
| 4 | **A boss** | The Caldera Queen on Magma World (stage 30), or the Hive Mother (stage 10). The boss health bar at the top with her name. The hero below, dodging. | Bring down planet bosses | 4 |
| 5 | **Heroes** | The Heroes page with Blaze, Ember or Nyx on the platform, level and rarity showing, the side view of the hero's own weapon. | Twelve heroes, twelve weapons | 4 |
| 6 | **The base** | Heroes > Base: the base drawn with four buildings of one theme (the base coloured by the theme), the theme bonus showing. | Build your base your way | 5 |
| 7 | **The campaign** | The Campaign trail on a planet: stars under cleared stages, a boss stage in view. | Six planets, sixty stages | 4 |
| 8 | **The modes** | The Modes page with Today's Mission, Expedition, Boss Rush and Horde in view. As many cards as fit. | A mission every day | 4 |

About the captions: "Defend the dome" and "Build your base" say what you do in the game. That is allowed. What Google forbids is telling people to act on the store ("install now").

Every caption is true for build dev436: the dome is the base you defend, cards are picked and evolve in the fight, each planet ends with a boss, there are twelve heroes with a weapon of their own each, the base takes four buildings you choose, there are sixty stages on six planets, and Today's Mission changes every day.

### How the shots are taken (checked 2 December 2026)
`bash tools/dev/store_shots.sh <folder> [names]` takes real 1080 x 1920 captures of the game (store_listing/screenshots/README.md). It already knows these shots: `fight` (row 1/3), `cards` (row 2), `boss` (row 4), `heroes` (row 5), `base` (row 6), `campaign` (row 7), `modes` (row 8), plus `home` and `weapon`. Row 3 (an evolved card firing, Blaze or Ember) is the `fight` shot with `SHOT_STAGE=20` or higher and `SHOT_EVO=<the evolution>`; row 5 with Blaze is `SHOT_HERO=blaze` in front of the command (Blaze must be owned in tools/dev/store_shots_save.json).

Three examples from build dev445 are in store_assets/screens/: `01_home.png`, `02_heroes.png` (Ember on the stand), `03_fight.png` (stage 45, Ember's flame stream). The first two were retaken after the bottom bar's shader (nav_crystal.gdshader) was fixed on 2026-12-02: the crystal bar shows. The eight pictures in store_listing/screenshots/ are older (six heroes, the old bottom bar): retake all eight before upload.

### To make these shots, the save file needs
- Stage 30 or higher reached (shots 3, 4, 7), and all modes unlocked (shot 8).
- The hero shown in shot 5 (Blaze, Ember or Nyx) owned and levelled.
- Four base slots open with four buildings built (shots 1 and 6). The fourth slot opens after stage 18.
- A hero level high enough for the evolution in shot 3.

The game's developer switch can open everything for capturing. Make sure the switch itself, and anything it shows, is not in a picture.

---

## 6. Alt text (optional, but quick)

Play Console lets you add a description to each screenshot for people who use a screen reader. Google's limit is 140 characters, and it says not to start with "photo of" or "image of". Ready to paste:

| # | Alt text | Characters |
|---|---|---|
| 1 | A small armoured hero fires upward at two formations of alien bugs above a domed base. | 86 |
| 2 | Three power cards to choose from during a fight, each in its own colour. | 72 |
| 3 | An evolved power card fills the screen with light as a crowd of enemies comes down. | 83 |
| 4 | A large volcano boss with a health bar above the hero, who dodges falling lava. | 79 |
| 5 | The heroes page: a lion hero in armour on a platform, with level, rarity and his weapon. | 88 |
| 5b | The heroes page: a small dragon hero in armour on a platform, with level, rarity and her weapon. | 96 |
| 6 | The base page: a core with four building pods coloured by one theme, and its bonus. | 83 |
| 7 | The campaign trail: a path of numbered stages across a planet, with stars and a boss stage. | 91 |
| 8 | The list of game modes, including Today's Mission, Expedition, Boss Rush and Horde. | 83 |

Use 5 or 5b, not both: 5 if shot 5 shows the lion (Blaze), 5b if it shows Ember. Change an alt text if the picture ends up showing something else (another boss, another hero).

---

## 7. Before you upload: your own check

- [ ] Icon: 512 x 512 PNG, square corners, no shadow, no text, under 1024 KB.
- [ ] Feature graphic: 1024 x 500, JPEG or PNG without transparency.
- [ ] Eight screenshots, 1080 x 1920, JPEG or PNG without transparency, each under 8 MB.
- [ ] The first three show real play.
- [ ] No "best", "new", "free", "#1", no "play now", no phone frame, no store badge.
- [ ] No developer switch, no build number, no dollar prices in any picture.
- [ ] No ad, no sign-in pop-up, no store or platform name in any picture.
- [ ] Nothing in a picture that is not in the game.
- [ ] The listing does not look like a children's game.
- [ ] The icon on the phone is the same picture as the icon in the store.
