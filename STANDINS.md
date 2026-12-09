# Stand-ins: every place code is drawn where a painted picture is meant

Made 9 Dec 2026 at Rudy's ask ("anywhere you've used code in place of a render, make sure it's in queue so we don't
forget"). A read-only audit: four passes by area (two with real fight pictures) and one completeness check. 75 items.
Nothing in the game was changed by it. Pictures: captures_review/standins/ (hive_scrap, other_families).

**Kinds**
- **CODE ONLY**: drawn by code, no picture slot. Needs a slot AND a picture.
- **SLOT WAITING**: the game already looks for a picture file and falls back (or borrows another picture) until it exists.
- **code on purpose**: line work that is meant to stay code (warnings, HUD gauges, light). Listed so nobody mistakes it
  for a temporary.

**The short version for Rudy**
1. What you saw from the Thornwing is S1: its spines and aimed shots are three code lines on a green disc. No picture
   was ever asked for. The Hive Mother's goo and poison ARE Luna's pictures. UPDATE 9 Dec (thorn3): the spine is PAINTED AND IN.
2. BUT (S6/S19): Combat Pass 1, on main and not yet on your phone, stamps a code ring with a dark middle on the head
   of EVERY enemy shot, and it covers Luna's painted goo, poison and rivets (captures_review/standins/hive_scrap/
   row_core_standin.png against row_core_none.png). Decision needed before the next build.
3. The Thornwing's wall (S7) is Luna's art from 5 Dec, but it is a thin yellow ribbon that pops in whole; the gap is
   the hardest part to see. An overhaul proposal is in the notes of the first section. UPDATE 9 Dec (thorn3): her mist and gap cap are PAINTED AND IN.
4. The biggest groups: the six newest heroes (shots, hit effects, abilities, Specialty weapons, card emblems, looks:
   S23-S27, S35-S37, S48, S49, S53), enemy marks (S13-S18), the twelve boss busts with no defeat card (S32), the Daily
   Spin wheel (S47), Expeditions 4-12 without painted ground (S60).

Order and briefs: ART-QUEUE.md section 9 holds the queue rows; this file is the full record.

## Hive (bugs) and Scrap (salvage) enemies and their bosses

### S1. The Thornwing's venom spine
- **Kind:** PAINTED AND IN (thorn3, 9 Dec 2026; was CODE ONLY). Luna's spine (art_src/thornwing2/thorn_spine_v2.webp, cut by tools/cut_thornwing2.gd to fx/boss/thorn_spine.png) is drawn for the fan and the aimed shots, with a dark edge and no code ring. What follows describes the stand-in, which is now only the fallback when the file is missing. REVIEW-thorn3.md
- **What the player sees:** The Thornwing's venom spine: every spine of its fan AND its aimed shots (both are the same shot kind "spine"). This is the code-looking bullet Rudy saw. It is three straight lines and a flat disc: a gold stick, a short fat green bar at the front, a thin white line down the middle, on a flat translucent green circle. No picture is looked for at all.
- **Where seen:** Every Thornwing fight (stage 5 mini-boss, plus Horde, Boss Rush, Expedition): 3 of its 4 attacks in a round are spines, 3 to 5 on screen each time
- **How it looks today:** Seen in thorn_spines_and_scrap.png (middle panel, with the dark-core overlay hidden): a yellow matchstick with a green rectangle head on a flat green dot. Next to Luna's painted goo and poison it clearly reads as a temporary. With the overlay on (left panel) each one also gets a green ring with a black middle on its head.
- **Code:** battle.gd _thorn_draw_spine (THORNWING block, ~line 13995); fired by _thorn_sig (fan) and _boss_glob with BOSS_SHOT["thornwing"] = "spine" (aimed)
- **Picture slot:** none today (suggest fx/pack2/shot_spine.png, drawn through _p2_shot like the rivet)
- **Ask for Luna:** One venom spine, pointing UP, on plain black, about 256 x 768: a barbed bone-gold thorn with a glowing poison-green tip and a short dripping green trail behind it. Drawn about 12 px wide x 36 px long, so bold shapes only.

### S2. The venom haze round the Thornwing while it rears and the light at its tail tip
- **Kind:** CODE ONLY
- **What the player sees:** The venom haze round the Thornwing while it rears and the light at its tail tip: flat green discs drawn by code under and over Luna's painted body.
- **Where seen:** Every rear (before each of its attacks)
- **How it looks today:** thorn_wall_rear_close.png: a large flat dull-green circle behind the body and a bright green blob with a pale middle at the tip. It is meant as light, but it reads as a flat disc, not as venom gathering.
- **Code:** enemy_rig.gd draw_thornwing (two Backdrop.dot calls: the haze, the tip)
- **Picture slot:** none (the gathering glows fx/boss/charge_0..3.png exist and are used by other bosses through _bfx_charge; the Thornwing does not use them)
- **Ask for Luna:** Probably no new art: use Luna's existing gathering glow tinted green at the tip. Only if that is not enough: one soft venom cloud, 512 x 512 on black.

### S3. The POISONED state on the hero (after the Hive Mother's poison glob or the Thornwing's wall)
- **Kind:** CODE ONLY
- **What the player sees:** The POISONED state on the hero (after the Hive Mother's poison glob or the Thornwing's wall): a green haze disc, a thin green ring, four rising green dots as bubbles, and the text "POISON 4s" under him.
- **Where seen:** Whenever the hero is poisoned: Hive Mother fights (stages 10 and where she returns) and Thornwing wall hits
- **How it looks today:** row_and_hive_mother.png (panels 2 and 3): a thin green circle round the hero and small text. Reads as HUD, acceptable, but plain next to painted effects.
- **Code:** battle.gd _draw_poison
- **Picture slot:** none
- **Ask for Luna:** Optional: 3 or 4 small poison bubbles (96 x 96 each on black) to replace the code dots. The ring and the seconds are HUD and can stay code.

### S4. What happens when an enemy shot LANDS or fizzles
- **Kind:** CODE ONLY
- **What the player sees:** What happens when an enemy shot LANDS or fizzles: the Spitter's lobbed goo splashing, a spotter's mortar/artillery hit, a spine or wall hitting the hero, the wall's birth puff. All are the same code burst: an expanding thin ring and a few coloured dots. There is no painted splat. For the spotter circles nothing is even seen falling: the circle closes and a ring pops.
- **Where seen:** Many times in every Hive and Scrap fight
- **How it looks today:** Not captured at the moment of impact (stills were staged mid-flight). From the code: a 2 px ring growing and fading plus 2 px dots.
- **Code:** battle.gd _burst (called from _lob_step, _spots_step, _thorn_tick, _thorn_sig); rings and sparks drawn in _draw
- **Picture slot:** none
- **Ask for Luna:** A goo splat (purple, and a green tint for poison) and a small metal spark/shrapnel burst for Scrap hits: 4 frames each or one picture, 256 x 256 on black. Low priority; decide after the spine and the wall.

### S5. The catch-all enemy shot
- **Kind:** CODE ONLY
- **What the player sees:** The catch-all enemy shot: a shot with no kind is two pink code dots. I found no Hive or Scrap enemy that fires it today (every shooter names goo, lob, rivet, spine or poison), so it should never show; listed so it is not forgotten if a new enemy is added without a shot kind.
- **Where seen:** Should be never; only in the staged row
- **How it looks today:** row_core_none.png, far right: a small pink dot.
- **Code:** battle.gd _draw_enemy_shots, the final else branch
- **Picture slot:** none
- **Ask for Luna:** None unless it ever appears; a new enemy should get a named painted shot.

### S6. The "dark core" stamped on the head of EVERY enemy shot since Combat Pass 1
- **Kind:** SLOT WAITING
- **What the player sees:** The "dark core" stamped on the head of EVERY enemy shot since Combat Pass 1: a near-black disc inside a bright ring in the enemy's colour, with a short tail. It is built in code at start-up. It sits ON TOP of Luna's painted goo, boss goo, poison glob and rivet and hides most of them, so painted shots now read as plain coloured rings. This is very likely the other half of what Rudy saw (the Hive Mother's shots ARE painted, but they are covered).
- **Where seen:** Every fight, on every enemy shot except the homing missile
- **How it looks today:** row_core_standin.png vs row_core_none.png: with the overlay the Spitter goo, the Hive Mother's pink goo and green poison and the Scrap rivet all become a ring with a black hole; without it Luna's glossy pink glob, the green fiery poison ball and the steel rivet are visible. The ring is very readable as 'danger', but it looks like code and flattens every family's shot into the same thing.
- **Code:** battle.gd _c1_core_tex / _c1_core_stand_in / _c1_draw_cores (c1warn block, ~line 19058); sizes and colours in CORE_OF
- **Picture slot:** fx/hostile_core.png (Luna's first try is in art_src/fx_combat/hostile_core.png; it was tried and taken out again, REVIEW-c1art.md: her ring is too thin at shot size)
- **Ask for Luna:** A repaint is already written in REVIEW-c1art.md ("For Luna") but has NO row in ART-QUEUE.md: 512 x 853 on black, a near-black disc inside a THICK white rim, a short white tail, white/grey only. Also a decision for Rudy: should the core be smaller or see-through over painted shots, so Luna's goo/poison/rivet still show?

### S7. The poison WALL itself
- **Kind:** PAINTED AND IN (thorn3, 9 Dec 2026; was SLOT WAITING). Luna's mist (fx/boss/thorn_mist.png) is the body of the wall, in two drifting layers under her clean vine strand (fx/boss/thorn_vine_strand.png, 9 Dec, in place of her 5 Dec band; without that file the band is drawn), and her gap cap (fx/boss/thorn_gap_cap.png) stands at each side of the gap in place of the black curl; green, breathed out, posts for its whole life since shots2. What follows describes the wall of 5 Dec. Without the new files the wall of shots2 is drawn. REVIEW-thorn3.md
- **What the player sees:** The poison WALL itself. It is NOT code: it is two of Luna's pictures (a band of mist with brambles, and a curled end piece) delivered 5 Dec. But it is the thing Rudy called poorly designed and poorly animated, and I agree from the captures. Listed here so the overhaul gets a queue row. (The old code-drawn puffs are still in the file as a fallback, not shown.)
- **Where seen:** Every Thornwing fight, second attack of each round; one wall drifts the whole height of the sky (about 7 seconds)
- **How it looks today:** thorn_wall_seq.png and thorn_wall_close.png: a thin olive-YELLOW ribbon about 40 px tall with black bramble scribbles, the same in every frame. It reads as a decorative strip, not a wall of poison: wrong colour (the warning, the spines and the poison status are all green), too thin, a visible change where the sparse band meets the dense knot by the gap, and the gap's edges are black curls on a black sky, so the one thing the player must find (the gap) is the hardest part to see. It appears at full width in one blink under the Thornwing rather than being breathed out.
- **Code:** battle.gd _thorn_draw_walls and _thorn_draw_art_wall (THORNWING block); motion and hit in _thorn_tick; pictures fx/boss/thorn_wall_seg.png and thorn_wall_end.png (cutter tools/cut_thorn_wall.gd)
- **Picture slot:** fx/boss/thorn_wall_seg.png, fx/boss/thorn_wall_end.png (both exist; to be replaced by the set in the notes)
- **Ask for Luna:** A new set (details in the notes): a seamless thick green mist tile, a second churn layer, a thorn-vine strand, a lit gap end-cap, small bubbles/drips and dissolve wisps.

### S8. The wall's and fan's warnings while the Thornwing rears
- **Kind:** code on purpose
- **What the player sees:** The wall's and fan's warnings while the Thornwing rears: a dashed green line across the sky where the wall will be, two upright posts at the gap, and faint green lines where each spine will fly.
- **Where seen:** About 1 second before every wall and 0.65 s before every fan
- **How it looks today:** thorn_wall_rear_close.png: clean thin dashes and two posts. Clear. One weakness: the two posts vanish the moment the wall is fired, exactly when the player needs the gap marked.
- **Code:** battle.gd _thorn_draw (uses the warning pen _w_dash / _w_line)
- **Ask for Luna:** None. This is a warning (hollow line work on the warning sheet, Combat Pass 1 rule). Suggest the code keeps the gap posts alive on the moving wall.

### S9. The dark shadow disc on the ground under a lobbed goo glob, and the two purple rings round it
- **Kind:** code on purpose
- **What the player sees:** The dark shadow disc on the ground under a lobbed goo glob, and the two purple rings round it. The glob itself is Luna's picture (fx/goo.png).
- **Where seen:** Every Spitter shot at the hero (planet 1 on)
- **How it looks today:** row_and_hive_mother.png panel 1, bottom left: a faint dark disc with purple rings. Fine as a warning.
- **Code:** battle.gd _lob_shadows (shadow + rings), _lob_draw (painted glob)
- **Ask for Luna:** None: shadow and warning rings (the closing ring is the tell).

### S10. The target circles spotters put on the ground
- **Kind:** code on purpose
- **What the player sees:** The target circles spotters put on the ground: the Hive's is a green ring with nine green code blobs round its edge (a 'splat ring'), the Scrap's a red crosshair; both with a closing ring and a dark filled disc.
- **Where seen:** From late planet 1; several a fight later on
- **How it looks today:** row_and_hive_mother.png panel 1 and thorn_spines_and_scrap.png panel 3: clear, readable. The Hive's nine blobs are plain circles; they could be mistaken for a temporary.
- **Code:** battle.gd _draw_spot (SPOTTERS block), skins by family
- **Ask for Luna:** None needed (warning line work). The missing piece is the HIT that lands, see the landing item.

### S11. The target mark every boss puts on the hero before aimed shots (a line from the mouth, a closing ring, four ti
- **Kind:** code on purpose
- **What the player sees:** The target mark every boss puts on the hero before aimed shots (a line from the mouth, a closing ring, four ticks), and the gold WEAK POINT ring with ticks and the words "WEAK POINT x2.5".
- **Where seen:** Every boss and mini-boss fight
- **How it looks today:** Thin clean line work; reads as HUD.
- **Code:** battle.gd _draw_boss_warn (the lock), _draw_weak
- **Ask for Luna:** None: warnings and HUD marks.

### S12. A Stinger's faint green flick line before its dart, the amber ring round the pod a Scrap Dart is coming for, t
- **Kind:** code on purpose
- **What the player sees:** A Stinger's faint green flick line before its dart, the amber ring round the pod a Scrap Dart is coming for, the cyan/purple swelling light on a Spitter's sac or a Rivet Gun's pod and the ring closing on the mouth before it fires.
- **Where seen:** Constantly in planets 1 and 2
- **How it looks today:** Soft lights and thin rings over painted bugs; correct as code.
- **Code:** battle.gd _sting_draw, _mis_draw, _draw_enemy (sac swell and spit telegraph)
- **Ask for Luna:** None: light and warnings.

**Notes from this pass**

- SHORT ANSWER FOR RUDY: you were right on all three. (1) The Thornwing's spines, both the fan and its aimed shots, are pure code with no picture slot at all. (2) The Hive Mother's goo and poison ARE Luna's paintings, but since Combat Pass 1 every enemy shot carries a code-built 'dark core' ring on its head that covers most of the painting, so they read as coloured rings (compare row_core_standin.png with row_core_none.png). (3) The poison wall is Luna's art, not code, but it is thin, yellow, static and its gap is the hardest part to see.
- NOTHING of this is in ART-QUEUE.md today: no row for the spine, the wall overhaul, or the hostile_core repaint (that ask exists only inside REVIEW-c1art.md 'For Luna'). battle.gd's comment '(ART-QUEUE: the hostile-shot sprite)' points at a row that does not exist. All three need rows.
- HOW THE WALL IS DRAWN TODAY (_thorn_draw_walls -> _thorn_draw_art_wall): each side of the gap is filled with copies of one band picture (thorn_wall_seg, drawn at 45% of its file size) laid every 70% of its width so they overlap; the copy next to the gap is cut off with a straight edge and Luna's curled end piece (thorn_wall_end) is put over the cut, mirrored for the right side. HOW IT MOVES: the band copies slide sideways at 9 px a second, each bobs up and down 2 px, the whole wall fades in over 0.3 s and drifts down at 72 px/s (x1.2 enraged); above the dome it fades out. That is all. _thorn_tick: the hit band is 28 px thick (+8), the gap 96 px wide; one hit a wall, then poison.
- WHAT IS WEAK ABOUT THE WALL (from thorn_wall_seq.png / thorn_wall_close.png): colour is olive-yellow while every other venom cue is green; only about 40 px tall on a 960 px screen, so it reads as a ribbon; three frames seconds apart look identical (no churn, no pulse, no drips); it pops in at full width under the Thornwing instead of being breathed out; the band (sparse vine on mist) and the end piece (dense black knot) do not match, so there is a visible join; the gap's edges are BLACK curls on a dark sky and nothing lights the gap, and the two warning posts disappear when the wall starts moving; normal blending makes it sit like a sticker; the painted band is taller than the 28 px that actually hurts, so the edge of danger is unclear.
- WALL OVERHAUL PROPOSAL, pieces for Luna (all on plain black, all GREEN venom, lit edges so they read on a dark sky): (A) MIST BODY tile, 1024 x 384, seamless left-to-right (left edge = right edge), a thick rolling poison cloud, darker and denser along its middle, soft top and bottom, NO vines baked in; drawn about 90 px tall. (B) CHURN layer tile, 1024 x 256, seamless, brighter lumps and curls of gas with gaps between them, to slide over A the other way. (C) THORN VINE strand tile, 1024 x 192, seamless, one braided thorny vine with a light green rim on every thorn; drawn along the wall's middle so the dangerous core is obvious. (D) GAP END-CAP, 384 x 384, the cloud curling back round one big thorn hook with a BRIGHT lit rim on the side facing the gap; one picture, mirrored by the game. (E) four small BUBBLES / DRIPS, 96 x 96 each. (F) three DISSOLVE WISPS, 256 x 256 each, for when the wall thins away. One test picture first (A with D) before the rest.
- WALL OVERHAUL, what the game would animate (code, no art): the wall GROWS out of the Thornwing's tail tip to both screen edges over about 0.35 s; layers A and B scroll in opposite directions at different speeds; the band is drawn in narrow slices with a slow wave so its top and bottom edges roll; a slow brightness pulse; bubbles rise and drips fall from it; the end-caps breathe a little; the two gap posts from the warning STAY on the moving wall (hollow, on the warning sheet) and a faint light column marks the gap; a green splash when it hits the hero; it breaks into the wisps above the dome. Also to settle with Rudy: make the drawn thickness and the 28 px hit band agree.
- PAINTED AND FINE (checked, not items): Spitter goo (fx/goo.png), Hive Mother boss goo and poison glob (fx/pack2/shot_bossgoo, shot_poison), Scrap rivet for the Rivet Gun, the Wrecker's fan and the Salvage Queen's burst and sweep (fx/pack2/shot_rivet), the homing missile (enemies/scrap/dart_body + dart_flame, with a soft code glow behind), the Hive Mother's egg clutch (her own sac pieces), the Drifter's spore pod (fx/pack2/spore_pod), Junk Bolts, the Wrecker's arm and claw, the Queen's hold, the gathering glow before a boss fires (fx/boss/charge_0..3), every bug and machine body and their death chunks.
- SLEEPING FALLBACKS (code shapes that only show if a picture file goes missing; all their pictures exist today): code versions of bossgoo, poison, rivet in _draw_enemy_shots; the code spore seed in _draw_enemy; the missile as a plain rectangle in _msl_draw; the old code-puff wall in _thorn_draw_walls; the Thornwing built from Diver pieces (EnemyRig._draw_thornwing_stand_in) and its menu stand-in picture (StageData 'tex_stand_in'). The stage_data.gd comment 'Until Luna's own pieces come' is out of date: her Thornwing pieces are in.
- A boss's rivet is the same small picture as a Rivet Gun's (only the code core is 1.3x bigger): the Queen's and Wrecker's shots do not look like boss shots. Not a stand-in, but worth a line in the queue if Rudy wants boss shots to look heavier.
- CAPTURES (C:/Users/rudyd/Desktop/skybound-source/captures_review/standins/hive_scrap/): staged stills made with the game's own _dbg_thorn hook and a throwaway staging script (deleted, nothing committed, override.cfg removed, worktree clean). row_core_luna_raw_uncut.png shows Luna's RAW hostile_core straight from art_src with its black background not keyed away: it is NOT how it would look once cut, only proof that the file is a thin ring.
- NOT CHECKED: a real fight in motion (only stills, so 'poorly animated' is judged from the code plus three frames seconds apart); the moment of impact of any shot; the enraged (faster) wall; a phone. The fight scene in the stills is stage 26's sky because the test save is there; the hero was not moved for the wall sequence.

## The other four enemy families and their bosses

### S13. A Geode protecting its neighbours
- **Kind:** CODE ONLY
- **What the player sees:** A Geode protecting its neighbours: straight bright pink-white lines from the Geode to each crystal it shields, and a small diamond outline round each one.
- **Where seen:** Planet 4 (stages 31-40) and wherever Crystal bugs appear later: about 57 times a stage-38 fight, several on screen at once.
- **How it looks today:** The most 'coded' thing in my captures: hard ruler-straight white lines fanning out of a painted Geode (fight_stage36_shards_wards_2x.png, left). They are bright and thick enough to cover the bugs, and nothing about them says crystal.
- **Code:** battle.gd: _draw_ways() (the 'ward' branch); lines collected in _way_lines by _ways_tick()
- **Ask for Luna:** One strip of violet crystal light (a beam picture that can be stretched end to end, like her deathbeam), and one small diamond-shaped crystal shield to sit round a protected bug.

### S14. The streak a Spark Mote leaves when it hops
- **Kind:** CODE ONLY
- **What the player sees:** The streak a Spark Mote leaves when it hops: a thin yellow zig-zag of three straight segments from where it was to where it is.
- **Where seen:** Planet 5 (stages 41-50) on, every hop of every Spark Mote: many a second with a swarm on screen.
- **How it looks today:** Plain kinked yellow lines across the sky (fight_stage47_arcs_nimbus_2x.png, left, between the motes). Next to Luna's painted arc shots in the same frame they read as wire, not lightning.
- **Code:** battle.gd: _draw_blinks() (called from _draw_zaps)
- **Ask for Luna:** Probably nothing new: Luna's four lightning bolts (fx/pack1/arc_bolts_0..3) are already used for the Nimbus strike and could be stretched along the hop instead. If she wants it its own: one short yellow spark streak.

### S15. The marks on special bugs
- **Kind:** CODE ONLY
- **What the player sees:** The marks on special bugs: three small orange arrowheads stacked above a Booster, with thin orange lines to the bugs it speeds up; a small green plus sign above a Healer.
- **Where seen:** Every planet once variants appear; one or two on screen most waves in the stages I captured (27, 36, 47, 58).
- **How it looks today:** Tiny flat icons made of lines and two rectangles (fight_stage47_marks_3x.png left for the arrowheads, fight_stage47_arcs_nimbus_2x.png top for the green plus). Readable, but they look like HUD scraps beside the Armoured and Shielded variants, which DO use Luna's plate and hex bubble.
- **Code:** battle.gd: _draw_variant() ('booster' and 'healer' branches)
- **Ask for Luna:** Two small badges in the style of her armour plate and shield bubble: an orange speed emblem and a green mending emblem, on black, to read at about 14 px.

### S16. A pack leader's mark (a thin gold ring round it and three gold dots as a crest above), the curved steel plate 
- **Kind:** CODE ONLY
- **What the player sees:** A pack leader's mark (a thin gold ring round it and three gold dots as a crest above), the curved steel plate a front bug carries under it to block shots, and two little sparks circling a dazed bug's head.
- **Where seen:** Leaders from stage 16, plates from stage 23; a share of formations (25-35%), so one or two a wave on planets 3-6.
- **How it looks today:** The leader crest is three gold dots over a faint ring (fight_stage58_lasers_2x.png, bottom right corner): small and easy to miss. The plate is three stacked curved lines; I did not catch one in my captures, judged from the code only.
- **Code:** battle.gd: _draw_brains() (leader, daze_t, plate)
- **Ask for Luna:** A small gold crest or crown for a leader, and one curved steel deflector plate seen from above (it could be cut from her existing armour_plate pictures).

### S17. The six Gunner turrets of the firing line are shielded until their first beam
- **Kind:** CODE ONLY
- **What the player sees:** The six Gunner turrets of the firing line are shielded until their first beam: shown as one thin pale ring drawn round each.
- **Where seen:** Once, stage 59 only, for the first seconds of the set-piece.
- **How it looks today:** Not captured (my stage-58 run does not reach it). From the code: a single 1.6 px circle, where shielded bugs elsewhere get Luna's hex bubble.
- **Code:** battle.gd: _sp_draw_line() (the draw_arc at 'int(bm.n) < 1')
- **Ask for Luna:** Nothing new: her shield bubble (fx/pack2/shield_bubble.png) could be used here. A code job, not an art job.

### S18. On the floating Expedition board, a Champion stop is marked by a red ring with four small teeth and two turnin
- **Kind:** CODE ONLY
- **What the player sees:** On the floating Expedition board, a Champion stop is marked by a red ring with four small teeth and two turning arcs drawn round the elite emblem. An Enraged pack is a soft red glow under the stop and a red tint on its picture.
- **Where seen:** Expeditions only: one Champion and sometimes one Enraged pack a board.
- **How it looks today:** Not captured in this pass (judged from the code): the ring-with-teeth is line art over Luna's emblem. The red glow and tint are light and are fine as code.
- **Code:** run_map.gd: the 'A CHAMPION' block in the platform drawing (about line 2017); the red glow and tint in the landed-map stop drawing (about lines 3320-3345)
- **Ask for Luna:** One Champion emblem (her elite emblem with a red toothed frame painted in), so the frame is not drawn by code. Nothing for the Enraged pack.

### S19. The ring at the head of every enemy shot
- **Kind:** SLOT WAITING
- **What the player sees:** The ring at the head of every enemy shot: a dark dot inside a bright ring in the enemy's colour (orange on lava, pink on shards, yellow on arcs, red on lasers), with a short tail. It sits on top of Luna's painted shot.
- **Where seen:** Every fight from stage 1, on every enemy shot, all the time. The single most-seen code drawing in my area.
- **How it looks today:** Clean and easy to read, but plainly a drawn circle: the same flat ring on every shot kind, stuck on the front of a painted flame or bolt (row_shots_4x.png, fight_stage58_lasers_2x.png). On the lasers and shards the ring is more visible than Luna's painted streak behind it.
- **Code:** battle.gd: _c1_core_tex(), _c1_core_stand_in(), _c1_draw_cores(); sizes and colours in CORE_OF
- **Picture slot:** fx/hostile_core.png
- **Ask for Luna:** One picture, white and grey on black, shot pointing up: a near-black disc inside a THICK white rim (a third of the radius), a short fading tail below. The exact sizes are already written in REVIEW-c1art.md, 'For Luna'. Her first try (thin rim, a sparkle for a tail) was tested and taken out because it vanished at shot size.

### S20. Inside the fight, every bug of an Elite stage, a Champion stop or an Enraged pack has a soft red light pulsing
- **Kind:** code on purpose
- **What the player sees:** Inside the fight, every bug of an Elite stage, a Champion stop or an Enraged pack has a soft red light pulsing behind it.
- **Where seen:** Every Elite stage and every Champion / Enraged Expedition fight, on every bug.
- **How it looks today:** Not captured here. It is one soft glow picture made by code, the same for all bugs.
- **Code:** battle.gd: _draw_tough_glow(), _draw_tough_glows(), TOUGH_GLOW_* dials
- **Ask for Luna:** None. Rudy chose a red glow for tough bugs on 3 Dec; a glow is light, which is meant to be code.

### S21. Every 'get out of here' mark on the ground
- **Kind:** code on purpose
- **What the player sees:** Every 'get out of here' mark on the ground: a ring with a second ring closing onto it, with notches or ticks, over a faint dark disc. Orange on Magma, violet on Crystal, yellow / teal on Plasma, red-pink on Sentinel. Also the dashed line under a Nimbus before its lightning, the small reticle of a shooter that leads its aim, the red dashed dive line of a Comet or a boss escort, and the ring closing on a shooter's mouth.
- **Where seen:** Constantly, every fight on planets 3-6: one to three circles on screen most of the time.
- **How it looks today:** Thin clean rings with a dark edge, clearly readable over everything (all four fight sheets). They look like interface lines, which is the intent.
- **Code:** battle.gd: _draw_spot(), _draw_strikes(), _lob_shadows(), _c1_nimbus_warn(), _draw_boss_warn(), _draw_brains() (aim reticle), _draw_enemy() (dive line, spit ring), all through the warning pen _w_line / _w_arc
- **Ask for Luna:** None. COMBAT-PLAN pass 1 (approved 8 Dec) made every warning a hollow code stroke on its own sheet on purpose: 'filled light is yours, hollow light is coming for you'. What LANDS in the circle is Luna's (strike_eruption, strike_shards, strike_lightning, strike_laser).

### S22. When a boss rears back or hangs open, a gold ring with four turning ticks is drawn on it, with the words WEAK 
- **Kind:** code on purpose
- **What the player sees:** When a boss rears back or hangs open, a gold ring with four turning ticks is drawn on it, with the words WEAK POINT x2 above.
- **Where seen:** Every boss and mini-boss fight, a few seconds after each attack.
- **How it looks today:** Not captured here (no boss in my four fights). From the code: two gold circles, four short lines and a text label.
- **Code:** battle.gd: _draw_weak()
- **Ask for Luna:** None needed: it is a HUD marker. Worth a look only because it puts text on the fight screen, which Rudy wants less of.

**Notes from this pass**

- Good news for Rudy's main worry: on planets 3 to 6 every shot itself IS Luna's painting. Lava (fx/pack2/shot_lava.png), crystal shards, arc bolts and lasers (fx/boss/shard.png, arc.png, laser.png), the Stormheart's plasma ball (fx/boss/orb_0..3), the Monolith Queen's crescent (fx/boss/crescent.png), the Sentinel's sweeping beam and eye flare (fx/boss/deathbeam.png, deathbeam_eye.png), the glow that gathers before a boss fires (fx/boss/charge_0..3), the Nimbus lightning bolt (fx/pack1/arc_bolts_0..3), the four planet hazards landing (fx/pack2/strike_*.png), the meteor (fx/meteor.png), the runner's lane and tail, the armour plate and the shield bubble. The code shapes for all of these are still in battle.gd (_draw_enemy_shots, _draw_orb, _draw_crescent, _draw_boss_sig, _met_draw) but only as a fallback if a file goes missing; all the files are present, so none of them shows.
- What a player can mistake for 'coded bullets' on these planets is the ring drawn over the head of every shot (first item). It is a deliberate readability aid from Combat Pass 1, but it is a code stand-in for a picture Luna has not repainted yet, and it has NO row in ART-QUEUE.md (the code comment says it does; it does not). It should be added there.
- ART-QUEUE.md has no row for any item in this list. The only enemy row it has is 'Magma lava-pool picture for the enemy rework' (section 5, WAITING ON DECISION): that is for a behaviour not built yet, so there is no slot in the code and nothing stands in for it today.
- All creatures, bosses, mini-bosses, their moving parts and their death chunks on planets 3-6 are Luna's pictures (enemy_rig.gd has no code-drawn body). Boss escorts are the planet's ordinary painted bugs; only their red dashed dive line is code, and that is a warning (on purpose). The small spawned ones (Hot Coal, Shardling, Static Bead, Nanite) have a painted body and simply leave no chunks when they die.
- Bosses fire the same painted family shot as their planet's shooter, half as long again; with the pictures present the code 'hard head' polygon on boss shots is never drawn.
- An enemy shot with no kind falls back to a plain pink dot with a ring (the last ring in row_shots_4x.png). I found nothing on planets 3-6 that fires one; it exists only in the staged test row.
- Pictures (all looked at), in C:/Users/rudyd/Desktop/skybound-source/captures_review/standins/other_families/: row_full.png and row_shots_4x.png (the staged row: goo, lava, rivet, poison, boss goo, [laser], arc, shard, orb, plain); fight_stage27_sheet.png + fight_stage27_lava_2x.png (Magma); fight_stage36_sheet.png + fight_stage36_shards_wards_2x.png (Crystal); fight_stage47_sheet.png + fight_stage47_arcs_nimbus_2x.png + fight_stage47_marks_3x.png (Plasma); fight_stage58_sheet.png + fight_stage58_lasers_2x.png (Sentinel). Each fight is a real AUTO fight, 13 frames from 0:07 to 0:37.
- NOT checked: (1) the laser in the staged row: the hero shoots it down within two frames, so the row shows its burst, not the shot; the laser is seen in the stage-58 fight instead. (2) No boss or mini-boss fight was captured: the boss signature moves (crescent, plasma balls, beam, spiral, spokes, pincer), the weak-point ring and the escorts are judged from the code and from the files being present, not from a picture. (3) The stage-59 firing line, the stage-29 meteor crossing, the bearer plate, and the Expedition board's Champion / Enraged marks were not captured. (4) Nothing on a phone. (5) The test save's hero is weak, so the stage-58 base falls at 0:35; the shots are seen well before that.
- Read-only as asked: no game file changed, nothing committed, override.cfg deleted, the worktree is clean. Captures were written only to captures_review/ in the main checkout (git-excluded) and to the scratchpad.

## The rest of the fight screen

### S23. Blaze's 'Flame Fans'
- **Kind:** CODE ONLY
- **What the player sees:** Blaze's 'Flame Fans': a short cone of fire from each blaster as he fires is a see-through code triangle fan of light (the same cone routine as the old blizzard / heat-haze rifles).
- **Where seen:** Every volley with Blaze once his weapon has the fan; no other current hero fires a cone as his main shot.
- **How it looks today:** Not captured. A soft two-layer glow wedge, no flame texture.
- **Code:** shots.gd Shots.draw_cone; called from battle.gd _hk_draw ("Flame Fans" and stream look "cone")
- **Ask for Luna:** One flame-cone picture (light on black, narrow at the left, fanning right) that the game stretches over the wedge. Optional: it is light, so it may be judged fine as it is.

### S24. The abilities of the six newest heroes are all code shapes
- **Kind:** CODE ONLY
- **What the player sees:** The abilities of the six newest heroes are all code shapes: Cinder's Carpet Bomb (code firebombs arcing in, rings on the ground), Tusk's Charge (a gradient band with two triangle tusks), Prism's Kaleidoscope (eight small coloured diamonds circling him), Arc's Storm Net (jagged lines between bugs), Solstice's motes (a dot with a cross, always around her, brighter in Constellation), Berg's frost aura and Glacier (a faint circle with six dots).
- **Where seen:** Each time the ability is used (every 10-20 s) with those heroes; Solstice's motes and Berg's aura are on screen almost the whole fight.
- **How it looks today:** Not captured. Thin lines, dots and small polygons; the second six's abilities (avalanche, ink cloud, roar, junk storm, phantoms, moon ring) are painted, so these six stand out as unfinished.
- **Code:** battle.gd _hk_draw: kinds "bombs", "barge", "net", the "kaleido" ring, the _motes loop, the berg aura (comment: "WAVE 1, B stand-ins (light only, until Luna paints them)"). No picture slot exists: FX6_AB lists only the second six's abilities.
- **Ask for Luna:** Six small sets, light on black: a tusk-fronted ice wave (Tusk), a ring of crystal facets (Prism), a lightning net strand (Arc), a star mote (Solstice, 2 flicker frames), a frost aura ring (Berg), and Cinder's falling bomb (can reuse his shot picture). I add the slots in fx/ability/.

### S25. The Specialty weapons of the six newest heroes are code shapes
- **Kind:** CODE ONLY
- **What the player sees:** The Specialty weapons of the six newest heroes are code shapes: Cinder's Mortar Nest (code bombs and rings), Tusk's Ice Floe (two plain rectangles sliding up), Prism's Crystal Shard (a turning diamond with three lines), Arc's Storm Pylon (a line with three rings and a dot), Solstice's Star Seed (an eight-point polygon), Berg's Frost Bloom (twelve triangles in a ring).
- **Where seen:** Only once a hero reaches Legendary and fits the gold Specialty chip; then every 9-11 s. Late game, few players at first.
- **How it looks today:** Not captured. The Ice Floe (flat rectangles) is the weakest; the first twelve heroes' Specialties (globe, coil, glaive, moon, mine, ice wall, tentacle...) are all painted.
- **Code:** battle.gd _hk_sp_draw: "hk_mortar", "hk_floe", "hk_crystal", "hk_coil", "hk_seed", "hk_bloom" (comment: "WAVE 1, B stand-ins (light only), until Luna paints them"). SP_PICS has no entry for them, so there is no slot yet.
- **Ask for Luna:** Six object pictures on black, same style as her spec_* set: a sliding ice slab, a hovering crystal, a small lightning pylon, a small star, a ring of ice spikes, and a mortar bomb (or reuse Cinder's shot). I add spec_<name> to SP_PICS.

### S26. Tundra's Permafrost ice shell (his signature power) is one thin pale circle and a faint disc round him
- **Kind:** CODE ONLY
- **What the player sees:** Tundra's Permafrost ice shell (his signature power) is one thin pale circle and a faint disc round him.
- **Where seen:** Whenever Tundra has taken his signature evolution: the shell is up most of the fight.
- **How it looks today:** Not captured. A 2 px arc; reads as a cooldown ring more than a shell of ice. Luna's fx/pack2/shield_bubble.png exists and is not used here.
- **Code:** battle.gd _sigp_draw (tundra)
- **Ask for Luna:** Either reuse her shield bubble picture tinted icy (no new art), or one small ice-shell bubble picture.

### S27. Marks on bugs that are code only
- **Kind:** CODE ONLY
- **What the player sees:** Marks on bugs that are code only: Mirage's ghost-flame (two small triangles flickering over the bug) and Inkwell's ink coat (four dots circling the bug).
- **Where seen:** On most bugs, all fight long, when Mirage or Inkwell is played.
- **How it looks today:** Not captured. Tiny and simple next to Luna's painted burning / chilled / frozen overlays (fx/pack1/bug_burning_*, bug_chilled, bug_frozen).
- **Code:** battle.gd _hk_draw, the loop over enemies (ghost_t, coat_until); under the header "STAND-IN LOOKS on the light layer (no art yet)"
- **Ask for Luna:** Two small overlays in the style of her burning-bug frames: pale foxfire flames (2-4 frames) and an ink splatter/drip.

### S28. The Missile pod's missile is not a missile
- **Kind:** CODE ONLY
- **What the player sees:** The Missile pod's missile is not a missile: it is Luna's ordinary energy bolt tinted purple, small.
- **Where seen:** Every drone shot when the Missile pod is fitted.
- **How it looks today:** Not captured. A 24 x 10 purple bolt; nothing says 'missile'. Her War Machine missile (fx/base/missile.png + flame frames) exists and could be reused smaller.
- **Code:** battle.gd _draw_fx, `if bl.col == "missile"` (draws _fx_tex["bolt"] in Color(0.85, 0.5, 1.0))
- **Ask for Luna:** Nothing new if we reuse her base missile and flame at drone size; otherwise one small drone missile on black.

### S29. The Guard Wing base card's guard drone, and the two wingmen of the Guardian Wing evolution, are Luna's Scout d
- **Kind:** CODE ONLY
- **What the player sees:** The Guard Wing base card's guard drone, and the two wingmen of the Guardian Wing evolution, are Luna's Scout drone body borrowed and tinted gold (the wingmen drawn small and brightened), with code glow under them.
- **Where seen:** Whenever that base card or that evolution is taken in a fight.
- **How it looks today:** Not captured. Reads as 'a second copy of my drone', not as a base guard or a wingman.
- **Code:** battle.gd _draw_guard / _draw_guard_light (_tex["body_scout"]), _hevo_draw3 (wingmen)
- **Ask for Luna:** Optional: one small gold guard drone / wingman picture, seen from above like the drones. Or decide the borrowed Scout is the final look.

### S30. A whole theme also puts a coloured code rim round every built pod, an EVOLVED building shows only as breathing
- **Kind:** CODE ONLY
- **What the player sees:** A whole theme also puts a coloured code rim round every built pod, an EVOLVED building shows only as breathing code rings round its pod, and a base card taken in the fight shows as three gold arcs turning round the pod. The building picture itself does not change.
- **Where seen:** Whole fight, for themed bases / evolved buildings / after taking a base card.
- **How it looks today:** Not captured. Clean rings of light; readable, but an evolved building is the same picture as before.
- **Code:** backdrop.gd _draw_core_art (theme rim: "a stand-in until Luna paints a dressed base per theme" in the draw_core_base header; `evo` rings; `gold` ring)
- **Ask for Luna:** Decide first: rings may be the intended state language ('states in code' rule). If not: an evolved look per building (nine pictures), which overlaps the tier pictures already queued.

### S31. The supply crate that drifts down mid-fight is the Uncommon Supply Pod picture from the store (the keycard vau
- **Kind:** CODE ONLY
- **What the player sees:** The supply crate that drifts down mid-fight is the Uncommon Supply Pod picture from the store (the keycard vault chest), swaying, with a code health line. The two choices it offers show borrowed menu icons (the shield stat icon for Shield patch, the health stat icon for Medkit, a pack icon, the Fuel icon, a coin, the Elite icon for the Cursed core).
- **Where seen:** About three crates in a long stage from stage 6; the choice card each time one is shot open.
- **How it looks today:** Not captured. Works, but the crate is the same object as a store pod, and the six offers have no pictures of their own.
- **Code:** battle.gd _draw_crate (UIKit.ic("chest2_u_closed", "ic_chest_u")), SUPPLIES "icon" fields, _open_supply. (fx/supply/pod_open.png exists but no script uses it.)
- **Ask for Luna:** One small in-fight supply crate (closed; fx/supply/pod_open.png may already be its open state: check with Luna), and six small offer icons (patch, spare deck, medkit, charge, bounty, cursed core). Or decide borrowing is final.

### S32. Luna's twelve boss and mini-boss busts are painted but not in the game
- **Kind:** CODE ONLY
- **What the player sees:** Luna's twelve boss and mini-boss busts are painted but not in the game: there is no cutter, no file slot and no boss defeat card. A boss's defeat today is the burst sequence, then the normal Stage Cleared card with no boss on it.
- **Where seen:** Every boss and mini-boss win (stages 5/10/15... and Boss Rush).
- **How it looks today:** Not captured. Nothing is wrong on screen; the painted art is simply unused.
- **Code:** art_src/bosses/boss_<caldera|hive_mother|monolith|overseer|prime|queen|refractor|smelter|stormheart|tempest|thornwing|wrecker>_bust.png; battle.gd _boss_defeat_step, _show_end (no bust anywhere); MORNING-REPORT.md: "combat Pass 3 and 4 (boss busts on the defeat card)" not started
- **Ask for Luna:** Nothing from Luna (delivered). Claude's job: a cutter, a slot (for example enemies/busts/<id>.png), and the defeat card. Needs a row in IMPLEMENTATION-QUEUE.md so it is not forgotten.

### S33. The Cards button on the top bar is three small code rectangles fanned out; the pause button is two code bars (
- **Kind:** CODE ONLY
- **What the player sees:** The Cards button on the top bar is three small code rectangles fanned out; the pause button is two code bars (a code triangle while paused); AUTO is text in a code ring; the speed button is text.
- **Where seen:** Always, top right of every fight.
- **How it looks today:** Not captured. Small and tidy; the cards icon is the only one that is a 'thing' drawn in code. Pause bars and AUTO text read as intended.
- **Code:** battle.gd _draw_hud (cards button, pause button), _draw_auto_btn, _hud_frame
- **Ask for Luna:** Optional: one small 'cards' icon (white on black, about 64 px). The rest can stay.

### S34. The three big stars on the Stage Cleared card, and the small stars on the 'earn 3 stars' banner at a stage's s
- **Kind:** CODE ONLY
- **What the player sees:** The three big stars on the Stage Cleared card, and the small stars on the 'earn 3 stars' banner at a stage's start, are code-drawn five-point polygons (flat gold, or flat dark when missed).
- **Where seen:** Every campaign win (the main reward moment) and the first seconds of every stage.
- **How it looks today:** Not captured. Flat one-colour stars with no shine: plain for the proudest moment of a stage.
- **Code:** battle.gd _star_pts, used in _show_end (the three popping stars) and _draw_objectives_banner. (icons/q_star.png exists and is not used here.)
- **Ask for Luna:** One painted star (lit) on black; the missed state is done in code by darkening it. Check first whether her existing q_star picture already fits.

### S35. The shots of the six newest heroes are plain code shapes of light
- **Kind:** SLOT WAITING
- **What the player sees:** The shots of the six newest heroes are plain code shapes of light: Cinder's firebomb (a disc with a fuse), Tusk's ice slug (a blunt five-sided lump), Prism's beam (a white line with a diamond head and rainbow fringe), Arc's lightning dart (a jagged line), Solstice's star spark (a small four-point star), Berg's ice spike (a long triangle).
- **Where seen:** Every shot, the whole fight, whenever one of these six heroes is played (the most-seen stand-in in my area).
- **How it looks today:** Not captured (no Godot runs). From the code: flat glowing polygons and lines, clearly simpler than the painted shots of the other twelve heroes.
- **Code:** shots.gd Shots._draw_hero_kind, kinds "bomb", "slug", "facet", "coil", "star", "spike" (comments: "WAVE 1 STAND-INS" and "BUILDER B STAND-INS ... until Luna paints them"); picked in Shots.draw when Shots.tex(hero, piece) is null
- **Picture slot:** fx/shots/cinder_boulder.png, fx/shots/tusk_pellet.png + tusk_pellet_big.png, fx/shots/prism_pellet.png + prism_pellet_big.png, fx/shots/arc_pellet.png + arc_pellet_big.png, fx/shots/solstice_pellet.png + solstice_pellet_big.png, fx/shots/berg_boulder.png
- **Ask for Luna:** One shot picture per hero (light on black, the front pointing right), plus a bigger 'charged' version for the four that fire pellets: Cinder firebomb, Tusk ice slug, Prism crystal beam, Arc lightning dart, Solstice star spark, Berg ice spike.

### S36. When a shot lands, eight heroes have no painted hit
- **Kind:** SLOT WAITING
- **What the player sees:** When a shot lands, eight heroes have no painted hit: Patch (Gizmo), Mirage and the six newest (Cinder, Tusk, Prism, Arc, Solstice, Berg) get the old generic spark and no loose bits or burst, where the other heroes get their own painted hit, burst and four small bits.
- **Where seen:** Every hit, all fight long, with those eight heroes.
- **How it looks today:** Not captured. A generic spark picture tinted in the hero's colour; works, but those heroes lose the 'own material' feel on impact.
- **Code:** battle.gd _shot_fx (returns "" while fx/shots/<hero>_<piece>.png is missing: "the old spark then"), _shot_bits
- **Picture slot:** fx/shots/<hero>_hit.png, <hero>_burst.png (heavy shots), <hero>_bit_0..3.png for gizmo, mirage, cinder, tusk, prism, arc, solstice, berg
- **Ask for Luna:** Per hero: one hit flash, four small loose bits (his material: nuts, foxfire, embers, ice chips, glass, sparks, stardust, frost), and a burst for the three heavy shooters (Patch, Cinder, Berg).

### S37. The six newest heroes' own power cards (Salvo, Snow Tusks, Split Beam, Forked Bolt, Star Swarm, Glacial Aura) 
- **Kind:** SLOT WAITING
- **What the player sees:** The six newest heroes' own power cards (Salvo, Snow Tusks, Split Beam, Forked Bolt, Star Swarm, Glacial Aura) show an old gear weapon picture as their card art, and their six signature evolutions (Bombardment, Iceberg, Spectrum, Thunderhead, Nebula, Ice Age) show that same borrowed picture.
- **Where seen:** On the card pick during a fight, the small card row under the top bar, and the card book, for those six heroes. All other 90 cards have their own emblem.
- **How it looks today:** Not captured. Arc and Solstice share one picture, Tusk and Berg another; none shows what the card does.
- **Code:** cards.gd CARDS "cinder_salvo", "tusk_brr", "prism_split", "arc_fork", "solstice_swarm", "berg_cold" ("pic": res://gear/<element>_weapon_t1.png) and FUSIONS sig_cinder / sig_tusk / sig_prism / sig_arc / sig_solstice / sig_berg; battle.gd card_pic_path (cards/pic_<id>.png, else the borrowed pic, else the card it grew from)
- **Picture slot:** cards/pic_cinder_salvo.png, pic_tusk_brr.png, pic_prism_split.png, pic_arc_fork.png, pic_solstice_swarm.png, pic_berg_cold.png, pic_sig_cinder.png, pic_sig_tusk.png, pic_sig_prism.png, pic_sig_arc.png, pic_sig_solstice.png, pic_sig_berg.png (source: art_src/cards_r4/pic_<id>.webp, tools/cut_cards4.gd)
- **Ask for Luna:** Twelve card emblems in her existing card style: six hero cards and six signature evolutions. (CLAUDE.md says 'six signature emblems' are queued with her by word; ART-QUEUE.md has no row for them, and none for the six hero cards.)

### S38. Three drone bodies (Scout, Striker, Warden) have no glow layer in the fight (eyes / core light breathing and f
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** Three drone bodies (Scout, Striker, Warden) have no glow layer in the fight (eyes / core light breathing and flashing as it fires); Bat, Spark and Wisp have theirs.
- **Where seen:** All fight long with one of those three drone bodies (Scout is the starter drone).
- **How it looks today:** Not captured. The drones draw fine, just without the living light the newer three have.
- **Code:** battle.gd _ready loader (drone/<id>_glow.png) and _draw_drone_light
- **Picture slot:** drone/scout_glow.png, drone/striker_glow.png, drone/warden_glow.png
- **Ask for Luna:** One glow layer each, the size of the hull picture, light on black.

### S39. A base fielded as the whole STARFALL theme has no dressed core
- **Kind:** SLOT WAITING
- **What the player sees:** A base fielded as the whole STARFALL theme has no dressed core: the other four themes (Fortress, War Machine, Lifeline, Prospector) swap in Luna's themed core; Starfall keeps the plain core with only a code ring and glow in its colour.
- **Where seen:** The whole fight (and the Base tab) for a player who fields all four Starfall buildings.
- **How it looks today:** Not captured. Plain dome plus a coloured arc; the theme reward looks smaller than the other four.
- **Code:** backdrop.gd CORE_THEME_RECT (comment: "Starfall has none yet: the plain core with its colour"), _draw_core_art `dressed`
- **Picture slot:** base/core_starfall.png (cut by tools/cut_base2.gd CUT_ONLY=cores; needs its CORE_THEME_RECT entry)
- **Ask for Luna:** One dressed core for Starfall on the plain core's canvas, like her other four theme cores.

### S40. Each building on a pod shows the same picture at every level; the fight already looks for a tier 2 and tier 3 
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** Each building on a pod shows the same picture at every level; the fight already looks for a tier 2 and tier 3 look and falls back to the one picture.
- **Where seen:** Whole fight, on the four pods (small, about 40 px).
- **How it looks today:** Not captured. Fine but static: a Lv.10 building looks like a Lv.1 one (only the pod under it changes).
- **Code:** base.gd Base.pic / has_tier_pic / tier_path; battle.gd line 11832 (_tex["bld_" + id] = Base.pic(id, lv))
- **Picture slot:** base/bld_<id>_t1.png, _t2.png, _t3.png for shield_gen, repair_bay, armory, medbay, plating, hangar, reactor, radar, refinery
- **Ask for Luna:** Tier II and III overlays (or whole pictures) per building: ART-QUEUE row 6.

### S41. The boss bar is a code bar (stacked colour layers, 'x5' count) with the boss's name as plain text; the entranc
- **Kind:** code on purpose
- **What the player sees:** The boss bar is a code bar (stacked colour layers, 'x5' count) with the boss's name as plain text; the entrance shows code warning stripes and the name in big letters. No portrait or painted frame.
- **Where seen:** Every boss fight, top of the screen.
- **How it looks today:** Not captured. A clean HUD gauge in the same language as the rest of the top bar.
- **Code:** battle.gd _draw_boss_bar, _boss_scene_hud, _boss_stripe
- **Ask for Luna:** None needed: it is a HUD gauge (the fight-screen rule is no extra clutter). Only if Rudy wants a small bust beside the bar: reuse the twelve busts, no new art.

### S42. The shield dome's bright outer arc, the hull band under it (gold, then broken orange, then red), the two rings
- **Kind:** code on purpose
- **What the player sees:** The shield dome's bright outer arc, the hull band under it (gold, then broken orange, then red), the two rings on the core (hero ability and Core Pulse) and the pulse wall outline are all drawn in code.
- **Where seen:** Whole fight, on the base.
- **How it looks today:** Not captured. They are gauges that shorten and fill (Combat Pass 1 'the base readable'); the dome shell itself, the cracks, the smoke and the pulse waves are Luna's pictures and are in.
- **Code:** backdrop.gd draw_force_field (arc), draw_hull_arc; battle.gd _draw_core_rings / _core_ring, _draw_pulse
- **Ask for Luna:** None: a gauge has to be drawn to its value.

### S43. The planet hazard's warning (a closing circle with four ticks on the ground) and the boss weak-point marker (g
- **Kind:** code on purpose
- **What the player sees:** The planet hazard's warning (a closing circle with four ticks on the ground) and the boss weak-point marker (gold ring, four ticks and the words WEAK POINT) are code drawings.
- **Where seen:** Hazards on planets 2-6 several times a stage; the weak point in every boss fight.
- **How it looks today:** Not captured. Warning marks in the shared warning pen (c1warn); the hazard's LANDING is already Luna's picture per planet (fx/pack2/strike_*.png).
- **Code:** battle.gd _draw_strikes (the header above _hazard says "Luna art can replace the code circle per planet later"), _draw_weak
- **Ask for Luna:** None now. The old comment invites a painted target circle per planet: decide with the Combat design session, not a forgotten stand-in.

**Notes from this pass**

- Read-only audit of the fight screen minus enemy attacks. No Godot runs and no captures: every 'looks' line is from reading the code, not from a picture. Files read: C:\Users\rudyd\Desktop\skybound-source\battle.gd, shots.gd, backdrop.gd, drone_data.gd, cards.gd, arsenal.gd, base.gd, heat.gd, ART-QUEUE.md; folders listed: fx/ (and all its sub-folders), base/, icons/, drone/, pickups/, parts/, cards/, skies/, backdrops/, art_src/bosses.
- Biggest finding: the six newest heroes (Cinder, Tusk, Prism, Arc, Solstice, Berg) are code-drawn almost everywhere in the fight: their shots, hit effects, abilities, Specialty weapons, and their card pictures are borrowed. Only their bodies are painted. None of this has a row in ART-QUEUE.md.
- ART-QUEUE.md has rows for only two of my findings: the building tier pictures (row 6) and the Scout / Striker / Warden drone glow layers (section 5). Everything else listed with in_art_queue false is not written down there. CLAUDE.md mentions 'six signature emblems' as queued with Luna by word, but ART-QUEUE.md has no such row.
- Boss busts: all twelve are in art_src/bosses and nothing in the game reads them (no cutter, no slot, no defeat card). This needs a build row (IMPLEMENTATION-QUEUE.md), not an art row. ART-QUEUE.md does not record them as delivered either.
- Many loaders in the fight still carry a code fallback, but their pictures ARE in, so the fallback never shows today. Checked present: all 20 fx/pack1 and 24 fx/pack2 pictures, fx/base (pulse wave, bastion wave, missile + flames + blast, lifeline wave, nova star, gold burst), fx/cast flare and aura, fx/ability (all six sets), fx/special (all 15), fx/death, fx/boss blast/shock/debris, fx/meteor.png, base/ core, core_light, arm, pod_1-3, dome_crack_1/2, smoke_wisp, the nine buildings, parts/ alloy/cell/core, pickups/gem_0-3, the coin and heart icons, the twist icons, the Heat badges (heat_badge_5/10), tutorial hand, all six planet skies and crowns.
- Painted and fine, so not listed: shots of the first twelve heroes (Orbit lance, Patch junk, Tundra boulder, Inkwell stream, Mirage wisp, Blaze ball and the six element sets), XP gems, coins, part pickups, drone bodies / pods / muzzle flashes, support drones, the Core Pulse waves of all five themes, the first twelve Specialty weapons, the second six's abilities.
- Not art, but flagged in the code as placeholders: the pause menu's sound and music controls (battle.gd around line 6264, 'placeholders until there is sound').
- Left out on purpose as meant-to-be-code: damage numbers and floating text, the XP bar, wave pips, HP bar, streak counter, overdrive bar, the wing-mate cooldown chip (it uses an element icon), lightning zaps (painted), drone beam line, Arc Tether line, magnet ring, death rings.
- Dead code noticed while reading (no player sees it): Shots._draw_kind stand-ins for volt / dark / shade (their pictures are all in), the feather / moon-disc / nut / bolt shapes for weapon classes no hero owns any more, bullets coloured "purple", "tracer" and "shell" (nothing creates them), fx/supply/pod_open.png (no script reads it).
- Outside my area but seen: battle.gd line 8566 says the spore pod is 'code-drawn until it has art' while fx/pack2/spore_pod.png exists; fx/hostile_core.png (the enemy-shot core, battle.gd line 19061) is loaded if present and is not in the fx folder yet although art_src/fx_combat/hostile_core.png is delivered. Both belong to the enemy-attack audit.

## Menus and pages

### S44. The level-up burst around the hero is rings and dots drawn in code
- **Kind:** CODE ONLY (already has a row in ART-QUEUE.md)
- **What the player sees:** The level-up burst around the hero is rings and dots drawn in code.
- **Where seen:** Heroes page, each hero level-up
- **How it looks today:** Not captured. Thin coloured rings and dots.
- **Code:** gear.gd lines 5424-5458 (burst rings, sparks, arc)
- **Picture slot:** none yet (ART-QUEUE section 5: "Painted burst ring", file name to set in the brief)
- **Ask for Luna:** One white burst ring on black (tinted per element in code), optional.

### S45. The clouds the hero falls through when landing on a planet are a code haze (bright light that parts); Luna's c
- **Kind:** CODE ONLY
- **What the player sees:** The clouds the hero falls through when landing on a planet are a code haze (bright light that parts); Luna's cloud layer was sent back to her and never returned.
- **Where seen:** The start of every landed expedition stage (Expeditions 1-3)
- **How it looks today:** Not captured. A white haze clearing outward.
- **Code:** run_map.gd _ld_draw_veil (lines 3593-3596)
- **Ask for Luna:** One soft cloud layer for the landing (redo of the piece that went back).

### S46. The Slipstream launcher (the stop that throws the hero two rows ahead) is a ring of gold light with an arrow a
- **Kind:** CODE ONLY
- **What the player sees:** The Slipstream launcher (the stop that throws the hero two rows ahead) is a ring of gold light with an arrow and an arc, drawn in code; the comment says "a stand-in until Luna paints the launcher". The boss platform, start pad, stones and debris it once covered are now her pictures.
- **Where seen:** Floating-board expeditions (4-12), a few launchers a run
- **How it looks today:** Not captured. A gold ring and arrow among painted platforms.
- **Code:** run_map.gd lines 1561-1568 (launcher), _draw_platform_code 1751-1765 (only used if route/platform*.png were missing: they exist)
- **Ask for Luna:** One launcher pad picture (a ring platform with a forward arrow) in her platform style.

### S47. The whole wheel is code
- **Kind:** CODE ONLY
- **What the player sees:** The whole wheel is code: coloured wedges, gold dividers, a rim of bulbs, the hub and the triangular pointer. Only the prize icons on the wedges are pictures.
- **Where seen:** Gifts > Daily spin, once a day
- **How it looks today:** Not captured. Rebuilt on 2 Dec with depth and lights, but still flat shapes; no brief for a painted wheel was ever written.
- **Code:** spin_sheet.gd class Wheel (_wedge line 49, _draw 59-130)
- **Ask for Luna:** If wanted: a painted wheel rim with bulbs, a hub and a pointer (wedge colours and prizes stay in code). Rudy's call; it may be fine as code.

### S48. The six newest heroes' own cards have no emblem
- **Kind:** SLOT WAITING
- **What the player sees:** The six newest heroes' own cards have no emblem. Their signature card (Salvo, Snow Tusks, Split Beam, Forked Bolt, Star Swarm, Glacial Aura) shows a borrowed weapon picture of another hero, and their evolution card (Bombardment, Iceberg, Spectrum, Thunderhead, Nebula, Ice Age) shows that same borrowed picture again.
- **Where seen:** Every fight with Cinder, Tusk, Prism, Arc, Solstice or Berg (card picks), the card book on the Heroes page, the evolution collection
- **How it looks today:** Not captured. A generic gun picture where every other card has a sculpted emblem; two heroes of the same element show the identical picture.
- **Code:** cards.gd CARDS lines 132-142 ("pic": res://gear/<element>_weapon_t1.png) and FUSIONS 349-355; hero_cards.gd _pic_find (line 162); codex.gd card_tex
- **Picture slot:** cards/pic_cinder_salvo.png, pic_tusk_brr.png, pic_prism_split.png, pic_arc_fork.png, pic_solstice_swarm.png, pic_berg_cold.png, pic_sig_cinder.png, pic_sig_tusk.png, pic_sig_prism.png, pic_sig_arc.png, pic_sig_solstice.png, pic_sig_berg.png (source: art_src/cards_r4/pic_<id>.webp, tools/cut_cards4.gd)
- **Ask for Luna:** 12 card emblems in the existing emblem style: one signature emblem and one evolution emblem for each of the six newest heroes.

### S49. The Specialty node at the end of the weapon track (and its unlock moment) shows a plain gold five-point star d
- **Kind:** SLOT WAITING
- **What the player sees:** The Specialty node at the end of the weapon track (and its unlock moment) shows a plain gold five-point star drawn in code for Ember and the six newest heroes; the other eleven show Luna's Specialty picture.
- **Where seen:** Heroes > Weapon, always visible at the track's end for those 7 heroes
- **How it looks today:** Not captured. A flat gold star in a ring, a dark star when not yet earned.
- **Code:** gear.gd _spec_pic + SPEC_PIC (lines 8094-8108); the star is drawn in the weapon track class at lines 5022-5026
- **Picture slot:** fx/special/icon_<hero>.png for ember, cinder, tusk, prism, arc, solstice, berg
- **Ask for Luna:** 7 small Specialty pictures (one per hero: Ember, Cinder, Tusk, Prism, Arc, Solstice, Berg), same style as the existing fx/special/spec_* pictures.

### S50. The gold end node of the weapon track should show the fully upgraded weapon as a ghost, then on the stage at L
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** The gold end node of the weapon track should show the fully upgraded weapon as a ghost, then on the stage at Lv.30. No final-form picture exists for any of the 18 heroes, so nothing shows.
- **Where seen:** Heroes > Weapon, every visit
- **How it looks today:** Not captured. Empty: no ghost, the weapon never changes look at the top level.
- **Code:** gear.gd WPN_FINAL / _final_pic (lines 272-282), track ghost at 4889-4973 and 8156
- **Picture slot:** gear/wpn_side_<id>_final.png (18 heroes)
- **Ask for Luna:** 18 weapon final forms: the same side view with extra plating, core and glow seams, same size and angle as wpn_side_<id>.png.

### S51. The rail buttons use small code shapes instead of icons
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** The rail buttons use small code shapes instead of icons: Talents = a gold star, Stats = four cyan bars, Cards = two fanned coloured rectangles, Loadout = a shield outline, Looks = a line-drawn coat hanger, All heroes = four small frames, the quest mark = a gold disc.
- **Where seen:** Heroes page, every visit
- **How it looks today:** Not captured. Clean but clearly geometric next to her painted weapon and element icons on the same rail.
- **Code:** gear.gd _rail_art (line 4062); shapes at 3888-3935 (rail), 3096 (all heroes), 4088-4098 (looks hanger), 4406-4412 (quest mark)
- **Picture slot:** icons/rail_talents.png, rail_stats.png, rail_cards.png, rail_loadout.png, rail_looks.png, rail_all_heroes.png (128 x 128), rail_quest_mark.png (64 x 64)
- **Ask for Luna:** 7 small rail icons on black.

### S52. Twelve heroes' portraits are face close-ups whose picture edge cuts through the hero, so the crew column hides
- **Kind:** SLOT WAITING
- **What the player sees:** Twelve heroes' portraits are face close-ups whose picture edge cuts through the hero, so the crew column hides the cut with a soft fade shader. The code calls this a STOPGAP until true busts are painted.
- **Where seen:** Heroes page crew column and All heroes drawer, every visit
- **How it looks today:** Not captured. Faded edges at left, right and bottom of those faces instead of a free-standing bust.
- **Code:** gear.gd COL_SOFT / COL_SOFT_FADE (lines 2689-2696): orbit, mirage, blaze, gizmo, tundra, inkwell, cinder, tusk, prism, arc, solstice, berg
- **Picture slot:** heroes/<id>/portrait.png repainted as a bust (12 heroes)
- **Ask for Luna:** 12 bust repaints (shoulders up, air all round). CLAUDE.md says Orbit and Blaze busts are already asked of Luna; ART-QUEUE.md has no row for any of them.

### S53. The six newest heroes (Cinder, Tusk, Prism, Arc, Solstice, Berg) have only their basic picture set
- **Kind:** SLOT WAITING
- **What the player sees:** The six newest heroes (Cinder, Tusk, Prism, Arc, Solstice, Berg) have only their basic picture set: no evolved (tier 3) pose or portrait, no Veteran look, no Neon look. Their Looks drawer says "Not painted yet" and their quest ladder's top reward shows a dark shape with "Coming soon". Also portrait_t2 exists only for the first six heroes.
- **Where seen:** Looks drawer and hero quest ladder of those six; an evolved newest hero keeps his basic look
- **How it looks today:** Not captured. Honest empty states (dark shape, "Coming soon"), no fake art.
- **Code:** skins.gd (available, lines 128-135, 318-360), hero_quests.gd veteran_ready / veteran_tex (341-356), quests.gd _hq_veteran (1849-1862), gear.gd _hero_portrait (3391-3409); folders heroes/<id>/t3, heroes/<id>/skins
- **Picture slot:** heroes/<id>/t3/pose.png + turn frames, heroes/<id>/portrait_t3.png, heroes/<id>/skins/basic/veteran/pose.png + portrait.png, heroes/<id>/skins/neon/... for the six newest
- **Ask for Luna:** Per newest hero: an evolved pose + portrait, a Veteran colourway pose + portrait, and (if the Neon line is to cover all 18) a Neon pose, portrait and fight picture.

### S54. Two of the four look rungs, Galactic and Effects, are dim with "soon" for every hero
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** Two of the four look rungs, Galactic and Effects, are dim with "soon" for every hero: nothing is painted for them.
- **Where seen:** Looks drawer of every hero
- **How it looks today:** Not captured. Two dim rungs labelled soon.
- **Code:** skins.gd RUNGS (line 39), gear.gd _looks_ladder (8685-8690)
- **Picture slot:** heroes/<id>/skins/galactic/...
- **Ask for Luna:** Galactic looks for the 12 launch heroes (ART-QUEUE section 7 row 13, marked LATER). The Effects rung has no art plan written.

### S55. Each of the nine buildings has ONE picture at every level
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** Each of the nine buildings has ONE picture at every level. The tier-up moment (level 2 perk, level 3 evolution) is built to show old picture then new picture, but shows the same picture twice.
- **Where seen:** Base tab every visit, the base in every fight, each building tier-up
- **How it looks today:** Not captured. Luna's single building pictures; no visible change at tier II and III.
- **Code:** base.gd tier_path / has_tier_pic / pic (lines 549-568); base_tab.gd evolved / _old_to_new (1107-1114)
- **Picture slot:** base/bld_<id>_t1.png, _t2.png, _t3.png for shield_gen, repair_bay, armory, medbay, plating, hangar, reactor, radar, refinery (27 files; none exist)
- **Ask for Luna:** Tier II and III overlays (antennas, plating, lights) for nine buildings, or whole repaints with distinct silhouettes (that part waits on a decision).

### S56. Four of the five base themes dress the core in Luna's themed core picture when the whole theme is fielded
- **Kind:** SLOT WAITING
- **What the player sees:** Four of the five base themes dress the core in Luna's themed core picture when the whole theme is fielded. Starfall has none: it keeps the plain core, only tinted.
- **Where seen:** Base tab and every fight when all four Starfall buildings are fielded
- **How it looks today:** Not captured. The plain core in Starfall's colour while the other four themes get a dressed core.
- **Code:** backdrop.gd CORE_THEME_RECT (lines 767-776, comment "Starfall has none yet") and line 855; shown in the menu by base_deck.gd
- **Picture slot:** base/core_starfall.png (cut by tools/cut_base2.gd CUT_ONLY=cores)
- **Ask for Luna:** One dressed core for the Starfall theme, matching the four existing theme cores.

### S57. The Forge page wants a short wide 3
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** The Forge page wants a short wide 3:1 machine (two input sockets, chamber, output tray). Until it exists it shows a crop of Luna's older, taller forge machine.
- **Where seen:** Forge page, every visit
- **How it looks today:** Not captured. Her real painting, cropped; the screen area of the old machine is cut off.
- **Code:** forge.gd ForgeBox.WIDE_PIC (line 2342), _load_machine (2426-2429), header note line 15
- **Picture slot:** forge/forge_wide.png (about 1200 x 400)
- **Ask for Luna:** One wide 3:1 forge on black, optionally its glow layer.

### S58. The drone hovers over the HERO's stand pieces tinted in its colour (no pad of its own), and the three practice
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** The drone hovers over the HERO's stand pieces tinted in its colour (no pad of its own), and the three practice targets are code-drawn hologram rings with four ticks. Scout, Striker and Warden also have no glow layer (Bat, Spark and Wisp do).
- **Where seen:** Drone tab, every visit
- **How it looks today:** Not captured. Borrowed stand reads fine; the targets are thin cyan circles.
- **Code:** drone_tab.gd PAD_ART / TARGET_ART (lines 39-43), _draw_pad (514-517), _draw_targets (548-569)
- **Picture slot:** drone/hover_pad.png (2:1), drone/target_holo.png (square), drone/scout_glow.png, striker_glow.png, warden_glow.png
- **Ask for Luna:** One drone hover pad, one hologram target, three glow layers.

### S59. The tree has no art of its own
- **Kind:** SLOT WAITING
- **What the player sees:** The tree has no art of its own. Every node shows a borrowed picture: the eight old lab icons, or generic icons (the base icon, the Fuel bolt, the drone tab icon, the patrol icon) for the new node kinds; the nine key nodes reuse lab icons too. The node frames and links are hexagons and lines in code.
- **Where seen:** Research Lab, every visit
- **How it looks today:** Not captured. The same handful of icons repeated across many nodes. Only a style test exists: art_src/research/research_tree_test.png.
- **Code:** research.gd node_pic (lines 378-403, looks for res://tree/root.png, tree/key_<id>.png, tree/step_<kind>.png); research_tree.gd NEW_PIC (line 39); research_page.gd header line 21 ("Luna's tree art is not painted yet")
- **Picture slot:** tree/root.png, tree/step_pierce.png, step_bld.png, step_pulse.png, step_drone_rate.png, step_patrol.png, tree/key_<node id>.png (9 key nodes). The tree/ folder does not exist.
- **Ask for Luna:** A root picture, five node-kind pictures and nine key-node pictures in the style of her research test picture.

### S60. Only Expeditions 1, 2 and 3 land on Luna's painted ground
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** Only Expeditions 1, 2 and 3 land on Luna's painted ground. Expeditions 4 to 12 (nine of twelve) still use the old floating board of platforms in space.
- **Where seen:** Every Expedition run from the 4th expedition on
- **How it looks today:** Not captured. The floating board uses her platform, debris and emblem pictures, so it is painted art, just the older style.
- **Code:** exp_land.gd KITS (line 113: entries 1, 2, 3 only), has_kit (206); run_map.gd floating board (_draw_platform and around line 1746)
- **Picture slot:** route/exp<n>/ground.png, trail.png, fill_*.png, stop_*.png for n = 4..12 (source art_src/exp<n>_kit, tools/cut_exp_kit.gd EXP=<n>)
- **Ask for Luna:** Nine landed kits: ground, trail, filler pieces and the eight stop pieces each.

### S61. On Expedition 1 the hero travels in Luna's rover; Expeditions 2 and 3 have no rover (and no landing pod pictur
- **Kind:** SLOT WAITING
- **What the player sees:** On Expedition 1 the hero travels in Luna's rover; Expeditions 2 and 3 have no rover (and no landing pod picture), so the hero figure itself flies the trail. A stop whose piece is missing would draw a disc of light with an emblem (not happening today: all eight stop pieces exist for 1-3).
- **Where seen:** Every run of Expedition 2 or 3
- **How it looks today:** Not captured.
- **Code:** run_map.gd line 3242 ("her rover is not painted"), 3344-3352 (stop stand-in); exp_land.gd LM_OF (71-82)
- **Picture slot:** route/exp2/lm_rover.png, route/exp3/lm_rover.png (Expedition 1 has route/exp1/lm_rover.png)
- **Ask for Luna:** A rover (or landing vehicle) for the ember world and one for the dusk crater, if each planet should have its own.

### S62. The small Map chip beside the stage name looks for its own trail icon and falls back to the generic stage ques
- **Kind:** SLOT WAITING (already has a row in ART-QUEUE.md)
- **What the player sees:** The small Map chip beside the stage name looks for its own trail icon and falls back to the generic stage quest icon.
- **Where seen:** Home, every visit
- **How it looks today:** Not captured. Her q_stage icon, small (about 20 px).
- **Code:** icons/map_chip.png requested through UIKit.ic("map_chip", "q_stage") in hub.gd
- **Picture slot:** icons/map_chip.png
- **Ask for Luna:** One small trail icon on black.

### S63. The logo is one whole picture
- **Kind:** SLOT WAITING
- **What the player sees:** The logo is one whole picture. The code prefers two separate pieces (name and sub-line) so it can bring them in one after the other; they do not exist, so the whole logo is used.
- **Where seen:** Every app start
- **How it looks today:** Not captured. Luna's real logo and wallpaper; only the two-step entrance is missing.
- **Code:** title.gd lines 440-449
- **Picture slot:** title/logo_name.png, title/logo_sub.png (title/logo_full.png and title_art.png exist)
- **Ask for Luna:** The logo split into its name and its sub-line, cut from the same picture (optional).

### S64. Node frames (hexagons, rings, check badges) and the links between nodes are drawn in code
- **Kind:** code on purpose
- **What the player sees:** Node frames (hexagons, rings, check badges) and the links between nodes are drawn in code.
- **Where seen:** Research Lab
- **How it looks today:** Not captured.
- **Code:** research_page.gd _hex / _draw_node (lines 1081-1264)
- **Ask for Luna:** Nothing: the page header says frames and links are "rings and lines only, no painted art" by design; only the pictures inside the nodes wait for Luna (separate item).

### S65. The three stars under each stage and small arrows are code polygons
- **Kind:** code on purpose
- **What the player sees:** The three stars under each stage and small arrows are code polygons.
- **Where seen:** Campaign page
- **How it looks today:** Not captured.
- **Code:** stage_map.gd _star (lines 867-879)
- **Ask for Luna:** Nothing: score marks of the interface, like the gold stars elsewhere. The planets, enemy faces and stage plates are pictures.

### S66. Drifting motes, rings of light and the light column around the hero are code; the old code-drawn disc is no lo
- **Kind:** code on purpose (already has a row in ART-QUEUE.md)
- **What the player sees:** Drifting motes, rings of light and the light column around the hero are code; the old code-drawn disc is no longer used because all six of Luna's stand layers exist.
- **Where seen:** Heroes page
- **How it looks today:** Not captured.
- **Code:** gear.gd HeroStand (lines 5062-5260; the code disc at 5161-5164 is only a fallback), element life 5264+
- **Ask for Luna:** Nothing now ("idle life in code over her stills" is the settled rule). ART-QUEUE row 7 (a new hero platform) is a possible later replacement of the stand pieces.

### S67. The FIGHT button is a flat gold bar drawn in code
- **Kind:** code on purpose
- **What the player sees:** The FIGHT button is a flat gold bar drawn in code.
- **Where seen:** Home
- **How it looks today:** Not captured.
- **Code:** play_reactor.gd
- **Ask for Luna:** Nothing: approved 8 Dec as one flat matte gold (DESIGN-DECISIONS H3).

**Notes from this pass**

- Method: read-only. No Godot run, no captures, nothing changed. I read the loaders in the menu scripts and checked each picture file on disk. Every 'looks' line is from the code, not from a screenshot.
- ART-QUEUE.md is out of date in three rows: the ten rank insignia (icons/rank_<id>.png), Rook's portrait (heroes/rook/portrait.png) and the six element medallions (icons/el_medal_<laser|electric|ice|void|dark|fire>.png) all exist on disk and are used, yet rows 2, 3 and 4 still say QUEUED. They should move to its DELIVERED section.
- The task text said Luna's 12 Expedition planets are painted but not wired. That is no longer true: planets/exp_1..12_body/clouds/extra exist and run_map.gd (picker), stage_map.gd (Campaign) and Home read them.
- Slots I checked that are FILLED (no action): mode tiles and banner, all pods and keycards, beacon pictures (recruit, stellar, open, closed, card back), Marks and Star Dust icons, Look Shards, Heat badges 5 and 10, all 14 hero chip pictures and frame, all five rarity frames, talent map pieces, star chart glint, platform and stand layers, tutorial pointer, bottom bar nav4 pictures, title art, Thornwing's menu picture, every material icon, trophy wall plinths and frames, Expedition 1-3 stop pieces. Several code comments still say 'stand-in until Luna paints' for these (beacon_page.gd 672, heat.gd 155, promotion.gd 93, gear.gd 3249 and 4637, materials.gd 39): the comments are stale, the art is in.
- Every icon name the code asks for through UIKit.ic or an "icon"/"pic"/"fb" field exists in icons/ except map_chip (listed).
- Items NOT in ART-QUEUE.md that need a row so they are not forgotten: 12 card emblems for the six newest heroes; 7 Specialty pictures; 12 bust repaints (CLAUDE.md mentions Orbit and Blaze only); evolved, Veteran and Neon looks for the six newest heroes; the Starfall theme core; the Research tree pictures; rovers for Expeditions 2 and 3; the landing cloud layer; the Slipstream launcher; the Daily Spin wheel (if Rudy wants it painted); the split title logo.
- Painted art in art_src/ that the game does not use: art_src/bosses (12 boss and mini-boss busts, meant for the boss defeat card, no code reads them); art_src/marks (12 pieces: bearer_plate_0-2, daze_stars_0-1, ghost_flame_0-3, ink_coat_0-1, leader_crest; no script or cutter names them); art_src/research/research_tree_test.png (style reference only); art_src/poses_extra (rook_aim, rook_cocky, rook_hover, hollow_alt and four 'try' poses); art_src/special/spec_bolts.webp and spec_wisp.webp (not cut into fx/special); art_src/heroes_new (12 concept pictures, references); art_src/home_bg/home_bg_hive_mock.png (a mock-up). art_src/links (seven link pictures) are cut into icons/link_*.png but pair links were replaced by themes; I only confirmed link_arsenal is still referenced.
- Not checked: whether each of the trophies in trophies.gd has its picture (30 trophy_*.png on disk; I did not match them one by one against the table); what an evolved tier-2 hero shows where portrait_t2 is missing (12 of 18 heroes); store.gd, season_page.gd, settings.gd, commander.gd, welcome.gd and whats_new.gd were only searched for stand-in notes and missing icon names (none found), not read line by line; the fight itself (battle.gd, shots.gd, enemy_rig.gd) is outside this area.

## Found by the completeness check

### S68. The Rivet Gun's homing missile is not a missile picture
- **Kind:** CODE ONLY
- **What the player sees:** The Rivet Gun's homing missile is not a missile picture: it is the Scrap Dart ENEMY's body and flame drawn small, on a flat orange code disc. The Rivet Gun that carries the launcher looks the same as one that does not (no launcher on it); the launch is a code flash.
- **Where seen:** Scrap planet from the stage MSL_FROM on, whenever a launcher Rivet Gun fires at the hero (up to MSL_MAX in the air)
- **How it looks today:** Not captured. From the code: a tiny Dart bug flying at the hero, so it reads as a small enemy, not as a shot
- **Code:** battle.gd _msl_draw (loads enemies/scrap/dart_body.png + dart_flame.png; a plain rectangle and dot if they were missing), HOMING MISSILES block (~line 2149), _spot_spawn
- **Picture slot:** none today (suggest enemies/scrap/missile_body.png, missile_flame.png, rivet_launcher.png)
- **Ask for Luna:** One small missile (body + flame apart, nose up, on black) and, if wanted, a launcher piece for the Rivet Gun that carries it

### S69. A hero on red stars (Mythic I-V) has no look of his own
- **Kind:** CODE ONLY
- **What the player sees:** A hero on red stars (Mythic I-V) has no look of his own: he keeps the five-star picture with a red halo drawn in code behind him ('for now' in the code).
- **Where seen:** Heroes page and menus, only for a hero past Legendary (late game)
- **How it looks today:** Not captured; read from the code only
- **Code:** pilot_rig.gd LOOK_AT_STARS (comment line 764: 'red stars keep the five-star look with a red halo for now'), halo at ~line 820-825
- **Picture slot:** none today
- **Ask for Luna:** Decide first whether Mythic gets art. If yes: one Mythic pose + portrait per hero (or one painted Mythic aura/halo shared by all, tinted in code)

### S70. The Fuel icon is a flat vector bolt (an 
- **Kind:** CODE ONLY
- **What the player sees:** The Fuel icon is a flat vector bolt (an .svg file), not a painted picture. Coins, crystals, keycards, parts and shards all have Luna's icons; Fuel is the only currency without one.
- **Where seen:** Every visit: Home top bar, the FIGHT button's cost, Store Supplies, Patrol, mode pages, the Fuel unlock moment
- **How it looks today:** Not captured. A plain one-colour lightning bolt beside painted coin and crystal icons
- **Code:** icons/ic_bolt.svg, loaded by energy.gd bolt() and lines 152/176, hub.gd 944 and 3639 (Home counter), store.gd 1906 (Fuel refill tile), play_reactor.gd 41 (FIGHT button), unlocks.gd 56 (the Fuel unlock moment), research_tree.gd NEW_PIC
- **Picture slot:** none today (the code loads the .svg by name; suggest icons/ic_fuel.png)
- **Ask for Luna:** One Fuel icon in the style of the coin and crystal icons (square, on black, reads at 20 px), plus a bigger one for the unlock moment and the Store tile if wanted

### S71. The mission-only twists have no icons of their own
- **Kind:** CODE ONLY
- **What the player sees:** The mission-only twists have no icons of their own: each borrows another twist's icon or a generic one (Brittle enemies shows the Thick shells icon, Glass pilot the Reinforced icon, Shield down the Cracked shield icon, Jackpot a coin).
- **Where seen:** Today's Mission page and its tile, once a day; also the mode picture fallback in mode_page.gd pic() (not used today: all 8 mode tiles exist)
- **How it looks today:** Not captured; a twist can show the icon of its opposite (half health shown with the 'thick shells' picture)
- **Code:** promotion.gd MODS, the entries after the comment at line 345 ('"icon" borrows one of Luna's eleven twist icons')
- **Picture slot:** none today (suggest icons/tw_<twist id>.png: tw_thin_shells, tw_frail, tw_no_shield, tw_jackpot and the others in that block)
- **Ask for Luna:** One twist icon per mission-only twist, in the style of the eleven icons/tw_*.png

### S72. Quest rows without a quest icon of their own borrow a picture
- **Kind:** CODE ONLY
- **What the player sees:** Quest rows without a quest icon of their own borrow a picture: kill quests show an enemy's picture, the card quest a card emblem, weapon upgrades and hero levels the attack stat icon, building quests the base icon, merges a core icon, anything unknown the rank chevron.
- **Where seen:** Quests page, daily and weekly rows, every day
- **How it looks today:** Not captured; mixed sizes and styles in one list (creature art next to flat stat icons)
- **Code:** quests.gd the icon function around lines 556-590 (comment: 'the borrowed one each replaced stays behind it')
- **Picture slot:** none today (suggest icons/q_upgrade.png, q_hero.png, q_build.png, q_merge.png, q_modes.png)
- **Ask for Luna:** Low priority: quest icons for upgrades, hero level, buildings, merges, mode fights in the style of icons/q_stage.png / q_clock.png / q_star.png

### S73. When a hero wears a look (Neon, a colourway, Veteran), the Weapon page should show his weapon in that look's c
- **Kind:** SLOT WAITING
- **What the player sees:** When a hero wears a look (Neon, a colourway, Veteran), the Weapon page should show his weapon in that look's colours. No such picture exists for any hero, so the plain weapon shows under a Neon hero.
- **Where seen:** Weapon tab of any hero wearing a look other than Basic (14 Neon looks/colourways and 13 menu looks exist today)
- **How it looks today:** Not captured. From the files: gear/ holds only the 18 plain wpn_side_<id>.png
- **Code:** gear.gd _wpn_look_path / _side_pic (looks for gear/wpn_side_<id>_<look>.png, colourway first, then its line)
- **Picture slot:** gear/wpn_side_<id>_neon.png (and gear/wpn_side_<id>_<skin>_<colourway>.png, e.g. wpn_side_rook_neon_red.png)
- **Ask for Luna:** Per look line, the weapon side view repainted in the look's colours: same size and angle as gear/wpn_side_<id>.png, muzzle right, on black. Neon line first (12 heroes)

### S74. The 12 Veteran looks and Rook's Ceremonial look are 'Menus only for now'
- **Kind:** SLOT WAITING
- **What the player sees:** The 12 Veteran looks and Rook's Ceremonial look are 'Menus only for now': they have a pose and a portrait but no fight pieces, so in the fight the hero flies in his normal pieces.
- **Where seen:** Every fight flown in a Veteran look (the top reward of each hero's quest ladder) or in Rook's Ceremonial
- **How it looks today:** Checked by files: heroes/<id>/skins/basic/veteran/ (12 heroes) and heroes/rook/skins/ceremonial/ have no fight folder; all Neon looks do
- **Code:** skins.gd (has_fight: heroes/<id>/skins/<look>/fight/body.png), gear.gd line 8682 (the note 'Menus only for now'), hero_fight.gd LOOK_SETS
- **Picture slot:** heroes/<id>/skins/basic/veteran/fight/body.png (+ pieces) for 12 heroes; heroes/rook/skins/ceremonial/fight/body.png (+ pieces)
- **Ask for Luna:** For each: the look's fight set from above (body, helmet, arm, flipper, legs, flame, weapon top view), cut like the Neon fight pictures

### S75. The landing spot (the first stop, where the hero comes down) has no picture on Expeditions 2 and 3
- **Kind:** SLOT WAITING
- **What the player sees:** The landing spot (the first stop, where the hero comes down) has no picture on Expeditions 2 and 3: the code asks for the kit's 'drop' landmark, which only Expedition 1 has, so it draws the stand-in (a dark disc with a ring and the stop's emblem). The drifting mist layer is also Expedition 1's only.
- **Where seen:** The bottom of the map at the start of every run of Expedition 2 or 3
- **How it looks today:** Not captured: read from the code and the folders (route/exp2 and route/exp3 have no lm_drop.png and no mist.png). The menus auditor wrote that the stop stand-in 'is not happening today'; for this one stop it very likely is
- **Code:** exp_land.gd LM_OF ("start": ["drop"]), landmark(); run_map.gd line 3344 (the stand-in branch); exp_land.gd line 299 (mist.png)
- **Picture slot:** route/exp2/lm_drop.png, route/exp3/lm_drop.png (optional: route/exp2/mist.png, route/exp3/mist.png)
- **Ask for Luna:** Per kit: a landing pad / drop pod piece in the planet's style (and the rover, already listed), optional mist layer

**Notes from this pass**

- METHOD: searched all 140 root *.gd files (non-recursive) for stand-in, placeholder, until Luna, not painted, for now, stopgap, borrow, ResourceLoader.exists and FileAccess.file_exists, then checked each slot against the picture folders. No captures were made: every 'looks' line is from code and files, not from a screen.
- COVERAGE RESULT: the four lists are close to complete. Every enemy shot kind, every enemy's death chunks (all types have enemies/parts/<type>_chunk_0.png), all fx pack 1/2, job 5/6/7 pictures, all 13 hero chip icons, all 5 rarity frames, all 43 trophies and plinths, all 8 mode tiles, all two-name icon lookups (only icons/map_chip.png is missing) exist. Only 12 card pictures are missing (the six newest heroes' card + signature), exactly as two auditors said.
- WRONG OR INCOMPLETE in their lists: (1) menus, Expedition item: 'a stop whose piece is missing would draw a disc... not happening today' is very likely wrong for the START stop on Expeditions 2 and 3 (see my last item; read from code, not seen). (2) hive_scrap + other_families, the dark core: the code comment at battle.gd _c1_core_tex says 'ART-QUEUE: the hostile-shot sprite', but ART-QUEUE.md has NO such row; in_art_queue must be false for it. (3) menus, six newest heroes: also missing are turn_2..turn_5.png (they have turn_1 only, so the menu figure cannot turn) and portrait_t2; Rook also has no turn_2 (he uses the old rig). (4) hero_fight 'fx/supply/pod_open.png exists but no script uses it': confirmed, no script names it.
- VERIFIED AS RIGHT (read the code): the Thornwing spine has no picture slot (_thorn_draw_spine is called before any picture check); the catch-all pink two-dot shot is the final else of _draw_enemy_shots; the poison wall is Luna's two pictures (fx/boss/thorn_wall_seg.png and _end.png exist); Specialty node star for Ember + six newest (SPEC_PIC has 11 heroes, no fx/special/icon_*.png exists); the landing clouds are a code haze (run_map.gd _ld_draw_veil comment: 'Luna's cloud layer went back to her').
- ART-QUEUE.md ROWS THAT ARE STALE (already delivered and in the game): section 3 row 2, ten rank insignia (icons/rank_<id>.png all ten exist); row 3, Rook's portrait (heroes/rook/portrait.png exists); row 4, six element medallions (icons/el_medal_*.png all six exist, art_src/medals has all six); section 8 'Trophy pictures: waiting for code; the Trophy Wall is LATER' (the wall is built: trophy_wall.gd, trophies/ has 43 pictures + frames and plinths); the header lines 'IN PROGRESS: none recorded on 8 Dec' and the load estimate in section 2 (still counts the 10 insignia, 1 portrait, 6 medallions).
- DELIVERED ART WITH NO ROW IN ART-QUEUE.md: base wounds (base/dome_crack_1.png, dome_crack_2.png, smoke_wisp.png are cut and in); the hostile core (art_src/fx_combat/hostile_core.png delivered, fx/hostile_core.png NOT cut: the code stand-in shows); twelve boss busts (art_src/bosses, not wired); Heat badges (icons/heat_badge_5.png, heat_badge_10.png in); Recruit and Stellar beacon pictures, beacon card back, Marks and Star Dust icons (all in). Also queued with Luna per CLAUDE.md but not in ART-QUEUE.md: Orbit and Blaze busts, six signature emblems.
- NO ROW IN ART-QUEUE.md for most of the four auditors' findings: the Thornwing spine, the poison wall overhaul, poison state, enemy shot splats, shots/hits/abilities/Specialties of the six newest heroes, their 12 card pictures, Specialty icons, Starfall core, boss defeat card, research tree art, Expedition 2/3 rover, launcher, landing clouds, title logo pieces. Rows that DO exist: building tiers (3.6), weapon final forms (3.8), wide forge (3.9), rail icons, map chip, drone pad, hologram target, drone glows, burst ring (section 5), Expedition 4-12 kits (7.11), Galactic looks (7.13).
- STALE CODE COMMENTS that say 'stand-in / placeholder / not painted' though the picture is now in (safe to ignore, not findings): heat.gd 155, battle.gd 18224 and stage_map.gd 1739 (Heat badges exist); materials.gd 39 and beacon_page.gd 672 (beacon, Marks, Star Dust icons exist); gear.gd 3249 (Legendary frame exists); hero_chips.gd 18; cards.gd 94 (the four talent cards have cards/pic_*.png); arsenal.gd 436 and battle.gd 15155 (first six Specialties are painted); backdrop.gd 151 and 643 (painted skies and core base are in); enemy_rig.gd _draw_thornwing_stand_in and stage_data 'tex_stand_in' (Thornwing pieces exist); run_map.gd 21 and 1746 (platform pictures exist); title.gd stand-in wallpaper (title_art.png exists); gear.gd 4637 hero stand 'code-drawn for now' (stand layers exist).
- NOT ART, but the same kind of 'for now': music.gd says its two tracks (music/menu.wav, battle.wav) are a PLACEHOLDER until a real soundtrack; sfx.gd ALIAS makes newer heroes borrow the nearest ability sound; store.gd and fair.gd prices are placeholders until Google Play Billing; ads.gd plays a stand-in ad in dev mode.
- READ-ONLY: no game file changed, nothing committed or pushed. Paths are under C:\Users\rudyd\Desktop\skybound-source.
