# Campaign fixes, 7 Dec 2026 (Rudy's phone notes, Modes 6-10; SETTLED-2026-12-07.md Modes point 7)

Plain English for Rudy. What changed, before and after, and what was NOT checked.

## 1. Finding the Campaign map (note 6)
- BEFORE: the map opened only from Modes or by tapping the big stage name on Home, which looked like plain text.
  Nothing told you about bounties, story or star chests.
- AFTER:
  - A small **Map** chip sits right after the stage name on Home (a little trail icon + the word "Map").
    Tapping it opens the Campaign map; Back comes Home.
  - The chip wears a **gold dot** when a star chest is ready, a fresh story note waits, or new bounties opened
    since you last looked at the map. The dot goes away once you have looked.
  - The goal line on Home can now say **"New bounties are waiting"** (right under "A star chest is waiting").
    It only shows once 5 or more new bounties have piled up since your last visit, so it does not take over the line
    after every win.
  - The first time bounties open (after stage 6), the commander points at the Map chip once:
    "Replay stages for bounties and stars."
- The chip's picture is a stand-in (the stage icon) until Luna paints `icons/map_chip.png`; it switches by itself.

## 2. The story popping up every time (note 7)
- BEFORE: every visit opened one unread note, newest first, so with a backlog you got a pop-up on 7 to 18 visits in
  a row.
- AFTER: only a **fresh** note (one that opened since your last visit) opens by itself, once. Older unread notes are
  marked read and stay on the trail as faces you can tap. A small **replay button** (the commander's face with a
  little replay mark) in the bottom-left corner of the map opens the latest note again.
- Your own save: on your first visit after this update, the newest note opens once (it counts as fresh, the map has
  never been "visited" under the new rule); everything older is quietly marked read.

## 3. The hero off the map, bosses on their stages (note 8)
- BEFORE: your hero stood on the next stage with his jets, next to the boss on boss stages; bosses were pushed to
  the side and were dark shapes or greyed out.
- AFTER: no hero. The next stage keeps its gold rim, light beam and gold number plate, with the PLAY chip above it
  (above the boss's head on a boss stage). Bosses stand **centred** and a bit **bigger** on their decks, **in colour**
  on every planet you have reached (dimmed while their stage is still locked, so you see what is coming); the dark
  shape is only for planets you have not reached. Normal stages stay plain: deck, number, stars.

## 4. Planet boxes (note 10)
- BEFORE: "PLANET n · weak to (icon)", the name, five tiny faces in the corner, small numbers; "weak to" also in the
  header and in every stage sheet; the box could not be tapped.
- AFTER: no "weak to" anywhere on the map (box, header, stage sheet). Each box shows:
  - the planet's own picture in a round window on the left (cut from Luna's painted planet, no new art),
  - PLANET n, the name big, and a few words: Bug nests / Ship graveyard / Lava and ash / Frozen crystal spires /
    A lightning storm / A dead machine world (my wording: change any you like, they live in `StageData.AREA_TAGS`),
  - the enemies' faces bigger (36 px), the boss last with a red edge,
  - the stars and the three star chests bigger, numbers 13-16 px.
  - Locked planet: a dimmed picture, dark faces, padlock and "Beat the <boss>".
- Tapping the box (not a chest) opens a **planet sheet**: a wide strip of the planet's picture, its name and words,
  its short brief, the four enemies with their names, its two bosses with names, the stages it holds (or what opens
  it), and its three star chests (ready / opened / how many crystals). No gold button: it is a page to read.
- The box grew taller (128 -> 186 px), so the whole trail is a little longer.

## 5. Bounties (note 9)
- Same rules as before (one-time prize, from stage 6).
- The medal on the trail is bigger and clearer while a bounty waits: a gold-rimmed medal with a gold star in a soft
  gold light. A won bounty is the small gold tick as before.
- In the stage sheet, the bounty row now sits right under PLAY, **above** "Set as my stage on Home".

## Checked
- Smoke: SMOKE OK, with a new block "CAMPAIGN 7 DEC" (story once, replay button, no hero, no "weak to", centred
  boss, bounty row order, planet sheet, box tap, Map chip and its dot, goal line, tags, the guide).
- Two old smoke checks updated because the change made them wrong: the stage name now sits in a row with the Map
  chip (home tidy), and one goal test save now counts as having visited the map (so "New bounties" does not take its
  line).
- Pictures (480x960, captures_review/campaign/): the trail with PLAY over stage 26 and the mini-boss centred in
  colour, a planet box, a locked planet box, a reached-but-locked boss, the planet sheet, the stage sheet with the
  bounty row, Home with the Map chip and its dot, the one-step guide pointing at the chip.

## NOT checked
- Not on a phone (touch size of the chip and the replay button, how the planet picture reads small).
- Elite Campaign map not captured (no replay button there, no story; boxes show "n / 10" as before).
- The long modes check (modes_check.gd) was not run.
- Heat chip position on a box was not captured (it moved to sit after "PLANET n").
- Not reviewed by Luna yet.

## Art for Luna (after Rudy's OK)
- `icons/map_chip.png`: a small trail / map icon for the Home chip (stand-in: `icons/q_stage.png`).
