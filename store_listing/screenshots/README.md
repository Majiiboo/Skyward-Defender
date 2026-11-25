# Google Play screenshots

Eight real captures of the real game, each 1080 x 1920 (portrait), PNG without see-through
pixels, 0.5 to 2 MB each. Nothing is drawn on top of them: no text, frames or logos.

## What each picture shows

1. `01_fight.png`: a fight on stage 45 (Plasma Storm). Ember fires her flame stream into a
   formation of bugs, with her drone and the two wingmen of the Guardian Wing evolution beside her.
2. `02_boss.png`: the Caldera Queen, the boss of stage 30 (Magma World), with her health bar.
   The hero is Sparks.
3. `03_power_cards.png`: the EVOLUTION pick in the middle of a fight on stage 31: one bond and
   two evolutions to choose from. The hero is Nyx.
4. `04_heroes.png`: the Heroes page, Ember on the stand, all six heroes along the bottom.
5. `05_base.png`: the Base page: the real base with four buildings, the Shield Generator card.
6. `06_home.png`: Home on the Crystal World: stage name, what the stage holds, the gold PLAY button.
7. `07_campaign.png`: the Campaign trail across two planets: stars, bounty medals, a boss stage.
8. `08_weapon.png`: the Weapon page: Ember's Sun Rifle with three chips fitted, her four weapons.

## How to remake them

In Git Bash, from the project folder:

    bash tools/dev/store_shots.sh store_listing/screenshots

It takes about three minutes. A game window opens and closes eight times; leave it alone. Your
real save is not touched (the script uses its own save folder and cleans up after itself). It
will not start if a file called `override.cfg` is already in the project folder.

- One picture only: add its name at the end (`fight boss cards heroes base home campaign weapon`,
  plus a spare one, `modes`).
- The fight and the boss choose their own frame. To see the runners-up, put `SHOT_ALTS=3` in
  front of the command; they land in an `alternates` folder to copy over by hand.
- The player in the pictures (levels, heroes, coins, buildings) is `tools/dev/store_shots_save.json`.
  Which stage, hero and cards each picture uses is the table at the top of `tools/dev/store_shots.gd`.
- In the two fight pictures the damage numbers are switched off (a normal switch in Settings),
  so the art is not covered in figures.

Look at every picture after remaking them: the fights play out differently once the game changes.

## Google's size rules for phone screenshots

As we understand them (the lead is confirming the official numbers before upload):

- 2 to 8 screenshots.
- JPEG or 24-bit PNG, no transparency. Up to 8 MB each.
- Each side between 320 and 3,840 pixels, and the long side no more than twice the short side.
- 9:16 portrait (or 16:9 landscape) is the shape Google asks for; at least four screenshots of
  1080 pixels or more on the short side are needed to be considered for featured spots.

These eight meet all of that: 1080 x 1920 is exactly 9:16.
