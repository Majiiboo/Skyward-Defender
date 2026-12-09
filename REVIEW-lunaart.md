# REVIEW: Luna's paintings, shown where they stood too small (key "lunaart", night of 8-9 Dec)

Branch `worktree-wf_3ee004ef-2ac-3`, not pushed. Presentation only: no price, cost, reward, unlock, number or control
changed, nothing removed, old saves untouched (nothing new is saved). None of Luna's pictures was repainted: they are
placed, scaled, dimmed and faded only. No new picture had to be cut.

## What changed

1. **A mode's page opens with its painting as a banner.** Today's Mission, Element Trials, Horde, Ranks, Weekly Event
   and Boss Rush each had Luna's scene in a 176-high box with its top and foot cut off and a hard lower edge.
   Now the WHOLE painting shows (the band takes the painting's own shape, 448 x 196), its top corners are rounded, its
   foot fades softly into the page, and the mode's name stands over that faded foot (same title font and size as
   before, with a soft dark shadow so it reads on any painting). The one-line description stays under it. The page is
   about 30 units shorter at the top, so a little more of each page fits on a short phone. The small tiles on the
   Modes page are as they were.
2. **Home's planet wears its clouds.** Luna painted every planet in layers; Home showed the body only. Her cloud ring
   now lies over the planet at the top of Home and turns round the planet's middle, one full turn every five minutes,
   one direction (a ring turning round its own middle has no seam). It is dimmed like the planet, so the bugs of the
   Home fight stay the brightest things in the sky. It turns on the Home wallpaper's own clock, which does not run
   under Reduce motion or Battery saver: the clouds stand still there. A change of planet cross-fades the clouds with
   the planet.
3. **Store pod cards: the pod is bigger in its picture tile.** Same card, same tile, same prices and buttons. The pod
   now fills the tile but for a thin even rim: by eye on the pictures roughly a tenth bigger, the Uncommon one gaining
   the most (I did not measure exact sizes; the quick check only proves each is over 4 % taller and inside its tile).
   Uncommon is still the smallest and Legendary the biggest.
4. **The Heat sheet shows Luna's two Heat badges large** (52, each over its name), where they stood 26 beside it.
   Not earned = dimmed, as before.

## Asked for, found already in the game (checked with pictures, nothing to build)

- **Painted card backs.** Every card that turns already wears a painted back: a Supply Pod's cards wear Luna's pod
  card back of their tier (`icons/card_back_u/e/l.png`), a Recruit Beacon's hero cards wear her star back
  (`icons/beacon_card_back.png`). I looked at both openings frame by frame: no flat rectangle is ever shown. (The
  small reward tile in rewards.gd has a plain "?" back in its code, but nothing ever turns it face down.)
- **Campaign planets.** The Campaign page already draws each planet as Luna's body plus her turning cloud ring, and a
  move between planets is a glide (the planet shrinks into the corner while the next grows), never a hard swap. The
  planet-to-body table is the same one the Home crown is cut with (the quick check keeps the three copies equal).

## Asked for, not there

- **"The five Heat badges in Horde."** There are TWO Heat badges (Heat 5 and Heat 10: `art_src/heat`), and Heat belongs
  to the Campaign (a cleared planet's Heat step), not to Horde. Horde shows no Heat anywhere and its fight HUD has no
  Heat number, so nothing was added to the fight screen. The two badges that exist got item 4 above.

## Before / after pictures

`captures_review/lunaart/` (not in git): `before_*.png` and the same names without "before"; `sheet_modes_800 / 960 /
1100.png` = the six mode pages at the three screen heights; `sheet_rest.png` = Store, Home and the Heat sheet;
`home_crown_cmp.png` = Home's planet before and after, enlarged.

## Checks

- Quick check: SMOKE OK (0 failures), with a new block LUNAART (banner on all six pages, name on its foot and only
  once, one gold button, cloud turn comes round whole, clouds exist for all six planets, pods bigger and inside their
  tile, the Heat badges, the painted backs).
- Long check: MODES OK: 78 of 78.
- Touch audit: 0 small on 48 screens.
- Looked at every picture at 480 x 800, 960 and 1100: no overlap, no cut words, nothing under the bottom bar.

## NOT checked

- A real phone: the banner's fade and the clouds were only seen on the PC's captures. On a phone the cloud ring is
  drawn about twice its cut size, so it is soft; it is a far, dim backdrop, which hides it, but your eye decides.
- The cloud turn was not watched for five minutes; the quick check proves the angle comes round to where it began.
- Reduce motion and Battery saver were checked by the code path (the wallpaper's clock does not run), not by eye.
- Ranks opens scrolled down to your next rank, as before, so its banner is partly or wholly above the screen until you
  scroll up.
- Sound: nothing here makes any.

## Left alone, on purpose

- Campaign's and Expedition's own pages (the planet map, the planet picker) got no banner: each already has its star
  (the planet), and `icons/mode_campaign_banner.png` is already the wide Campaign tile on the Modes page. Elite has a
  painted scene (`icons/mode_elite_scene.png`) but no page of its own (it is a switch on the Campaign), so that
  painting is still unused.
- The small Heat badges beside the HEAT chip on the Campaign map (20 units) stay small: there is no room there.

## For Rudy (would change what you know; not built)

- The Elite painting has no home. One way: when the Campaign is switched to Elite, its page could open with that
  painting as a slim band over the planet. It changes the Campaign page's look, so it is yours to decide.
- A truly large pod on the Store's pod cards (the pod as tall as the whole card) needs a different card layout; the
  3 Dec note "the Uncommon Pod touches its box" is why I kept a rim. Say so if you want the bigger layout drawn up.

## Review (second pair of eyes, key rv_lunaart, 9 Dec, before the merge)

Checked on branch `review-lunaart` (main + the builder's branch). I changed NO game code: everything the builder
did stood up to the check, so this section only adds what I saw.

- **Your rule for the night.** I read every changed line. Nothing touches a price, a cost, a reward, an unlock, a
  number of the fight or what a button does, and nothing was removed. The changes are: how a mode page's picture is
  shown, one more layer of Luna's paint over Home's planet, the pod's size inside its picture tile, and the size of the
  two Heat badges on the Heat sheet. Nothing new is saved, so old saves are untouched.
- **My own pictures**, before and after, at 480 x 800, 960 and 1100: `captures_review/lunaart_final/`
  (`modes_before_top_after_bottom_960.png`, `modes_after_800.png`, `modes_after_1100.png`,
  `store_and_heat_before_after_960.png`, `store_heat_home_after_800_1100.png`, `home_before_after_960.png`, and the
  two `home_crown_*_x2.png` = Home's planet enlarged, before on the left).
  - Mode pages: clearly better. The whole painting shows, the hard lower edge is gone, the name reads on all six
    paintings, and each page is a little shorter. One gold button a page, Back in the same place.
  - Store pods: a little bigger, still inside their tile, small to big still reads. Same card, same prices.
  - Heat sheet: the two badges can now be seen for what they are. The sheet is about 20 taller; it still fits at 800.
  - Home's clouds: SUBTLE. A soft dim veil over the planet; on the Magma planet it mutes the lava lines a little.
    I kept it (it is calm, it never competes with the fight), but it is the one change here that is a matter of
    taste: say the word and it goes, or gets fainter (one number, `HOME_CLOUD_A` in backdrop.gd).
- **Asked for but already there / not there:** I agree with the builder. Card backs are painted in both openings;
  the Campaign already cross-moves its planets with their cloud rings; there are two Heat badges, not five, and Heat
  is a Campaign thing, so nothing was added to Horde or to the fight screen.
- **Checks I ran myself:** quick check SMOKE OK (0 failures); long check MODES OK: 78 of 78; touch audit 0 small on
  48 screens; nothing under the bottom bar at 800.
- **Seen, not caused by this work, left alone:** on a short phone (800) the commander's first-time hint ("Weekly
  event", "Daily Spin", "Boss Rush") lies over the lowest row of the page until you tap OK. It did the same before.
- **NOT checked (same as the builder):** a real phone; the cloud turn watched for five minutes; Reduce motion and
  Battery saver by eye (the code path is right: the clouds use the Home wallpaper's clock, which stops there);
  a tablet-wide screen (there the banner keeps its height and the painting is cropped a little, by the code).
- **One accident to know about, no harm done:** while capturing, a helper script of mine collided with another night
  reviewer's script of the same name in a shared temp folder. One test run started without its separate save folder;
  the capture tool's own guard refused to write (as it is built to). I compared your real save with its backup:
  identical, last changed 3 Dec. The other reviewer's pictures from those ten minutes (01:02 to 01:06) may need redoing.
