extends "res://tools/cut_ui_art.gd"
# A SKIN'S FIGHT PIECES, cut by us out of Luna's ONE fight picture (Rudy 2026-12-03: her image tool repaints
# rather than edits, so a skin's figure from above never matches the hero's normal pieces; she paints the
# whole figure from behind with the head clear of the shoulders, the arms held out and the legs apart, and
# we cut it along the joints here).
#   art_src/skins_try/<id>_<skin>/<id>_<skin>_fight_whole.png   (1024 x 1024 on plain black)
#   -> heroes/<id>/skins/<skin>/fight/{helmet, body, flipper, arm, leg_l, leg_r}.png, at HALF the picture's size
#      like every fight piece (hero_fight.gd _put draws them at twice their size)
# and prints the look's kit (pivots in whole-picture px, "pv" inside each piece) for hero_fight.gd LOOK_SETS.
#
# The cuts follow the order the fight draws the pieces in (hero_fight.gd draw): legs, then the arms, then the
# body over the shoulders and the hips, then the head over everything. So each joint is hidden under the
# piece drawn after it, and a cut can be a plain polygon round the part: no hidden part has to be painted.
# A piece = the picture's pixels inside its polygon (black keyed away), cropped to them.
#
# Run: godot --headless --path . --script res://tools/cut_skin_fight.gd   (CUT_ONLY=rook_neon)
#   then --headless --import --path .   A check picture goes to captures_review/skin_fight_<id>_<skin>.png:
#   left, the pieces put back together at rest (it must look like her picture); right, each piece tinted.

const PX_HALF := 0.5

# per look: the source picture, each piece's polygon (whole-picture px) and its pivot (where it turns)
const SPECS := {
	"rook_neon": {
		"src": "res://art_src/skins_try/rook_neon_try3/rook_neon_fight_whole.png",
		"out": "res://heroes/rook/skins/neon/fight/",
		"origin": Vector2(515, 487), "len": 765.0,   # his neck; hood top to soles
		"pieces": {
			# the hood with the headphones: everything above the hood's lower edge
			"helmet": {"pivot": Vector2(500, 310), "poly": [Vector2(296, 300), Vector2(306, 215), Vector2(355, 158), Vector2(440, 124), Vector2(520, 118), Vector2(602, 136), Vector2(662, 182), Vector2(702, 250), Vector2(708, 330), Vector2(702, 412), Vector2(670, 430), Vector2(640, 442), Vector2(620, 472), Vector2(570, 494), Vector2(500, 498), Vector2(440, 492), Vector2(404, 488), Vector2(370, 484), Vector2(330, 470), Vector2(302, 420)]},
			# the jacket, the jetpack and its two pods, the shoulders and the hem (drawn over the arm roots and the hips)
			"body": {"pivot": Vector2(537, 470), "poly": [Vector2(446, 470), Vector2(628, 470), Vector2(628, 506), Vector2(660, 512), Vector2(694, 522), Vector2(698, 600), Vector2(672, 630), Vector2(640, 636), Vector2(606, 664), Vector2(470, 664), Vector2(436, 652), Vector2(400, 648), Vector2(380, 600), Vector2(384, 532), Vector2(430, 520), Vector2(446, 500)]},
			# his left arm, out to the side (it turns at the shoulder, its right end)
			"flipper": {"pivot": Vector2(442, 528), "poly": [Vector2(228, 474), Vector2(300, 472), Vector2(380, 486), Vector2(430, 488), Vector2(462, 492), Vector2(470, 520), Vector2(462, 566), Vector2(420, 580), Vector2(330, 586), Vector2(250, 588), Vector2(226, 560)]},
			# his right arm, raised (painted at an angle: hero_fight turns it back with "skew")
			"arm": {"pivot": Vector2(622, 486), "hand": Vector2(762, 328), "poly": [Vector2(598, 512), Vector2(612, 478), Vector2(630, 456), Vector2(666, 442), Vector2(704, 418), Vector2(720, 370), Vector2(728, 304), Vector2(760, 286), Vector2(800, 300), Vector2(804, 352), Vector2(782, 384), Vector2(750, 436), Vector2(712, 474), Vector2(668, 500), Vector2(636, 520)]},
			# the legs, from under the hem to the soles (the painted jet flames left out: the game draws its own)
			"leg_l": {"pivot": Vector2(482, 662), "poly": [Vector2(446, 628), Vector2(545, 628), Vector2(545, 790), Vector2(512, 820), Vector2(506, 900), Vector2(392, 900), Vector2(394, 846), Vector2(418, 836), Vector2(422, 790), Vector2(446, 760)]},
			"leg_r": {"pivot": Vector2(616, 662), "poly": [Vector2(545, 628), Vector2(646, 628), Vector2(648, 700), Vector2(656, 760), Vector2(682, 790), Vector2(686, 900), Vector2(570, 900), Vector2(566, 820), Vector2(545, 790)]},
		},
		"jets": [Vector2(425, 650), Vector2(655, 640)],
	},
	# Frost (penguin, built like Rook): bubble helmet with headphones, puffer jacket and jetpack, flipper out to
	# his right of the picture, arm raised, legs with glowing soles; her jet streaks start at the two nozzles
	"frost_neon": {
		"src": "res://art_src/skins_in/frost_neon_fight_whole.png",
		"out": "res://heroes/frost/skins/neon/fight/",
		"origin": Vector2(525, 365), "len": 710.0,   # his neck; helmet top (100) to soles (810)
		"pieces": {
			"helmet": {"pivot": Vector2(510, 250), "poly": [Vector2(306, 260), Vector2(326, 180), Vector2(380, 128), Vector2(450, 100), Vector2(530, 96), Vector2(612, 112), Vector2(664, 158), Vector2(704, 214), Vector2(708, 300), Vector2(672, 322), Vector2(648, 334), Vector2(600, 346), Vector2(530, 366), Vector2(460, 372), Vector2(400, 380), Vector2(344, 380), Vector2(310, 334)]},
			"body": {"pivot": Vector2(525, 365), "poly": [Vector2(392, 380), Vector2(420, 350), Vector2(520, 360), Vector2(640, 330), Vector2(664, 360), Vector2(694, 450), Vector2(694, 560), Vector2(664, 592), Vector2(612, 566), Vector2(560, 566), Vector2(470, 580), Vector2(424, 584), Vector2(404, 540), Vector2(372, 482), Vector2(378, 420)]},
			"flipper": {"pivot": Vector2(402, 478), "poly": [Vector2(216, 500), Vector2(238, 468), Vector2(300, 450), Vector2(360, 438), Vector2(396, 428), Vector2(422, 460), Vector2(426, 512), Vector2(400, 524), Vector2(330, 520), Vector2(250, 528)]},
			"arm": {"pivot": Vector2(652, 400), "hand": Vector2(772, 232), "poly": [Vector2(618, 402), Vector2(640, 360), Vector2(680, 320), Vector2(704, 288), Vector2(714, 238), Vector2(744, 200), Vector2(792, 194), Vector2(808, 230), Vector2(792, 292), Vector2(772, 322), Vector2(760, 352), Vector2(722, 396), Vector2(690, 422), Vector2(650, 432)]},
			"leg_l": {"pivot": Vector2(470, 600), "poly": [Vector2(420, 574), Vector2(542, 574), Vector2(542, 650), Vector2(516, 700), Vector2(508, 740), Vector2(508, 760), Vector2(500, 930), Vector2(400, 930), Vector2(398, 760), Vector2(414, 700), Vector2(424, 640)]},
			"leg_r": {"pivot": Vector2(612, 592), "poly": [Vector2(542, 568), Vector2(672, 556), Vector2(694, 620), Vector2(694, 700), Vector2(684, 760), Vector2(696, 930), Vector2(560, 930), Vector2(558, 760), Vector2(570, 700), Vector2(546, 650)]},
			"flame": {"pivot": Vector2(452, 812), "poly": [Vector2(412, 812), Vector2(494, 812), Vector2(488, 870), Vector2(470, 932), Vector2(432, 932), Vector2(418, 870)]},
		},
		"jets": [Vector2(505, 560), Vector2(590, 556)],
	},
	# Sparks (the round robot): the hoodie's hood with the antenna is his head, the hoodie hem and the round
	# belly with its green eye-core his body, one thruster under the belly; arms out, sneakers apart
	"sparks_neon": {
		"src": "res://art_src/skins_in/sparks_neon_fight_whole.png",
		"out": "res://heroes/sparks/skins/neon/fight/",
		"origin": Vector2(530, 425), "len": 675.0,   # antenna tip (115) to soles (790)
		"pieces": {
			"helmet": {"pivot": Vector2(515, 320), "poly": [Vector2(420, 120), Vector2(432, 92), Vector2(468, 84), Vector2(500, 94), Vector2(510, 130), Vector2(490, 180), Vector2(560, 192), Vector2(612, 236), Vector2(634, 300), Vector2(632, 390), Vector2(612, 422), Vector2(560, 440), Vector2(480, 440), Vector2(420, 432), Vector2(384, 392), Vector2(382, 318), Vector2(408, 240), Vector2(444, 196)]},
			"body": {"pivot": Vector2(530, 425), "poly": [Vector2(380, 432), Vector2(420, 418), Vector2(560, 436), Vector2(630, 418), Vector2(656, 440), Vector2(678, 520), Vector2(670, 600), Vector2(640, 630), Vector2(600, 648), Vector2(560, 668), Vector2(510, 660), Vector2(462, 622), Vector2(432, 562), Vector2(400, 482)]},
			"flipper": {"pivot": Vector2(405, 445), "poly": [Vector2(158, 492), Vector2(220, 468), Vector2(300, 448), Vector2(360, 428), Vector2(400, 410), Vector2(428, 438), Vector2(422, 472), Vector2(362, 482), Vector2(300, 512), Vector2(250, 528), Vector2(204, 552), Vector2(162, 548)]},
			"arm": {"pivot": Vector2(640, 385), "hand": Vector2(795, 215), "poly": [Vector2(614, 368), Vector2(650, 330), Vector2(700, 298), Vector2(720, 250), Vector2(750, 198), Vector2(780, 156), Vector2(832, 166), Vector2(862, 214), Vector2(832, 252), Vector2(790, 302), Vector2(742, 332), Vector2(702, 372), Vector2(666, 402), Vector2(634, 410)]},
			"leg_l": {"pivot": Vector2(440, 615), "poly": [Vector2(400, 598), Vector2(472, 598), Vector2(478, 660), Vector2(472, 740), Vector2(452, 790), Vector2(400, 806), Vector2(342, 792), Vector2(342, 740), Vector2(378, 670), Vector2(402, 640)]},
			"leg_r": {"pivot": Vector2(665, 605), "poly": [Vector2(628, 588), Vector2(702, 588), Vector2(712, 640), Vector2(772, 718), Vector2(778, 772), Vector2(730, 782), Vector2(660, 742), Vector2(640, 690), Vector2(628, 640)]},
			"flame": {"pivot": Vector2(555, 662), "poly": [Vector2(522, 662), Vector2(592, 662), Vector2(588, 720), Vector2(572, 784), Vector2(540, 784), Vector2(528, 720)]},
		},
		"jets": [Vector2(555, 660)],
	},
	# Hollow: techwear hood with the green halo is his head; the armoured back and the ragged cape strips on both
	# sides his body (his normal "tatters" extra is painted in here); no jets, he drifts
	"hollow_neon": {
		"src": "res://art_src/skins_in/hollow_neon_fight_whole.png",
		"key": [10.0, 20.0],
		"out": "res://heroes/hollow/skins/neon/fight/",
		"origin": Vector2(540, 455), "len": 665.0,   # halo top (135) to soles (800)
		"pieces": {
			"helmet": {"pivot": Vector2(525, 320), "poly": [Vector2(352, 178), Vector2(370, 128), Vector2(470, 100), Vector2(560, 98), Vector2(640, 120), Vector2(652, 180), Vector2(636, 210), Vector2(646, 250), Vector2(674, 300), Vector2(674, 370), Vector2(652, 410), Vector2(612, 446), Vector2(540, 456), Vector2(470, 452), Vector2(424, 432), Vector2(394, 400), Vector2(381, 340), Vector2(393, 260), Vector2(418, 216), Vector2(388, 202)]},
			"body": {"pivot": Vector2(540, 455), "poly": [Vector2(440, 450), Vector2(480, 444), Vector2(610, 440), Vector2(652, 450), Vector2(702, 520), Vector2(748, 590), Vector2(732, 612), Vector2(690, 582), Vector2(660, 562), Vector2(640, 582), Vector2(500, 586), Vector2(470, 576), Vector2(440, 602), Vector2(400, 652), Vector2(372, 694), Vector2(348, 652), Vector2(380, 600), Vector2(420, 540), Vector2(444, 500)]},
			"flipper": {"pivot": Vector2(448, 505), "poly": [Vector2(310, 520), Vector2(340, 504), Vector2(400, 488), Vector2(440, 476), Vector2(460, 500), Vector2(454, 532), Vector2(410, 542), Vector2(360, 550), Vector2(328, 558)]},
			"arm": {"pivot": Vector2(655, 445), "hand": Vector2(720, 315), "poly": [Vector2(638, 452), Vector2(654, 410), Vector2(680, 370), Vector2(690, 330), Vector2(698, 298), Vector2(732, 290), Vector2(754, 320), Vector2(742, 352), Vector2(716, 386), Vector2(702, 422), Vector2(676, 452), Vector2(656, 466)]},
			"leg_l": {"pivot": Vector2(500, 590), "poly": [Vector2(462, 580), Vector2(546, 580), Vector2(540, 640), Vector2(526, 690), Vector2(526, 762), Vector2(500, 778), Vector2(458, 772), Vector2(456, 700), Vector2(470, 640)]},
			"leg_r": {"pivot": Vector2(595, 590), "poly": [Vector2(546, 580), Vector2(640, 574), Vector2(656, 630), Vector2(642, 690), Vector2(630, 760), Vector2(616, 804), Vector2(558, 802), Vector2(552, 740), Vector2(560, 690), Vector2(548, 640)]},
		},
		"jets": [],
	},
	# Nyx: the big cat-ear helmet is her head; hood collar, backpack and the short neon-edged cape her body; the
	# tail an extra that swings behind; no painted jets (sneakers glow)
	"nyx_neon": {
		"src": "res://art_src/skins_in/nyx_neon_fight_whole.png",
		"out": "res://heroes/nyx/skins/neon/fight/",
		"origin": Vector2(510, 515), "len": 810.0,   # ear tip (105) to soles (915)
		"pieces": {
			"helmet": {"pivot": Vector2(450, 330), "poly": [Vector2(226, 176), Vector2(345, 203), Vector2(420, 173), Vector2(500, 163), Vector2(510, 138), Vector2(592, 102), Vector2(614, 140), Vector2(617, 250), Vector2(652, 300), Vector2(667, 380), Vector2(642, 442), Vector2(602, 472), Vector2(562, 517), Vector2(500, 527), Vector2(440, 517), Vector2(380, 502), Vector2(298, 502), Vector2(260, 462), Vector2(256, 390), Vector2(268, 330), Vector2(238, 280)]},
			"body": {"pivot": Vector2(510, 515), "poly": [Vector2(338, 520), Vector2(420, 503), Vector2(560, 498), Vector2(612, 508), Vector2(682, 548), Vector2(762, 558), Vector2(798, 580), Vector2(782, 602), Vector2(702, 612), Vector2(652, 652), Vector2(622, 682), Vector2(500, 702), Vector2(420, 707), Vector2(350, 748), Vector2(336, 700), Vector2(368, 640), Vector2(378, 580)]},
			"flipper": {"pivot": Vector2(395, 580), "poly": [Vector2(202, 620), Vector2(240, 598), Vector2(300, 578), Vector2(360, 558), Vector2(402, 553), Vector2(422, 590), Vector2(402, 632), Vector2(330, 652), Vector2(270, 657), Vector2(222, 668)]},
			"arm": {"pivot": Vector2(630, 470), "hand": Vector2(720, 365), "poly": [Vector2(598, 440), Vector2(630, 408), Vector2(668, 378), Vector2(688, 348), Vector2(720, 336), Vector2(758, 370), Vector2(742, 406), Vector2(712, 432), Vector2(692, 472), Vector2(652, 512), Vector2(614, 517)]},
			"leg_l": {"pivot": Vector2(460, 700), "poly": [Vector2(408, 688), Vector2(512, 688), Vector2(522, 760), Vector2(557, 800), Vector2(562, 902), Vector2(500, 918), Vector2(468, 882), Vector2(418, 832), Vector2(408, 760)]},
			"leg_r": {"pivot": Vector2(610, 690), "poly": [Vector2(558, 678), Vector2(652, 678), Vector2(672, 760), Vector2(692, 820), Vector2(687, 907), Vector2(620, 918), Vector2(598, 862), Vector2(588, 800), Vector2(558, 740)]},
			"tail": {"pivot": Vector2(590, 720), "poly": [Vector2(558, 700), Vector2(640, 688), Vector2(700, 668), Vector2(728, 618), Vector2(780, 606), Vector2(818, 638), Vector2(812, 682), Vector2(772, 702), Vector2(742, 742), Vector2(692, 782), Vector2(640, 792), Vector2(588, 772)]},
		},
		"jets": [],
	},
	# Tundra (the polar bear): fur-lined hood with the ears his head; jacket, jetpack, both violet ice clusters and
	# the pom-pom tail his body; left arm out, right arm raised; legs with the spiked sneakers
	"tundra_neon": {
		"src": "res://art_src/skins_in/tundra_neon_fight_whole.png",
		"out": "res://heroes/tundra/skins/neon/fight/",
		"origin": Vector2(520, 375), "len": 810.0,   # hood top (105) to soles (915)
		"pieces": {
			"helmet": {"pivot": Vector2(515, 260), "poly": [Vector2(348, 250), Vector2(353, 180), Vector2(385, 148), Vector2(440, 123), Vector2(520, 103), Vector2(600, 113), Vector2(658, 148), Vector2(670, 200), Vector2(660, 250), Vector2(650, 320), Vector2(640, 347), Vector2(590, 372), Vector2(520, 380), Vector2(450, 374), Vector2(400, 352), Vector2(363, 312)]},
			"body": {"pivot": Vector2(520, 375), "poly": [Vector2(328, 380), Vector2(380, 343), Vector2(450, 372), Vector2(520, 378), Vector2(590, 370), Vector2(650, 328), Vector2(700, 298), Vector2(732, 330), Vector2(722, 380), Vector2(682, 420), Vector2(692, 500), Vector2(682, 570), Vector2(652, 602), Vector2(560, 642), Vector2(480, 642), Vector2(400, 622), Vector2(380, 560), Vector2(400, 470), Vector2(338, 430)]},
			"flipper": {"pivot": Vector2(380, 455), "poly": [Vector2(106, 470), Vector2(128, 428), Vector2(190, 413), Vector2(260, 403), Vector2(320, 398), Vector2(382, 418), Vector2(402, 460), Vector2(382, 507), Vector2(320, 517), Vector2(240, 517), Vector2(170, 507), Vector2(118, 502)]},
			"arm": {"pivot": Vector2(690, 390), "hand": Vector2(850, 180), "poly": [Vector2(638, 400), Vector2(658, 358), Vector2(698, 318), Vector2(738, 278), Vector2(758, 228), Vector2(788, 168), Vector2(830, 133), Vector2(882, 138), Vector2(912, 180), Vector2(907, 232), Vector2(862, 272), Vector2(822, 342), Vector2(782, 382), Vector2(732, 422), Vector2(680, 432)]},
			"leg_l": {"pivot": Vector2(440, 620), "poly": [Vector2(380, 598), Vector2(500, 598), Vector2(507, 700), Vector2(472, 722), Vector2(467, 762), Vector2(457, 882), Vector2(400, 897), Vector2(288, 882), Vector2(288, 820), Vector2(328, 760), Vector2(368, 700)]},
			"leg_r": {"pivot": Vector2(620, 620), "poly": [Vector2(540, 600), Vector2(682, 588), Vector2(702, 680), Vector2(692, 740), Vector2(732, 800), Vector2(747, 882), Vector2(700, 917), Vector2(600, 907), Vector2(558, 862), Vector2(558, 762), Vector2(538, 700)]},
		},
		"jets": [Vector2(475, 545), Vector2(600, 545)],
	},
	# Patch (gizmo, the raccoon): head with the goggles; jacket and the two rockets his body; the crane arm held up in
	# his raised hand goes with the arm; the big ringed tail an extra (as on his normal rig)
	"gizmo_neon": {
		"src": "res://art_src/skins_in/gizmo_neon_fight_whole.png",
		"out": "res://heroes/gizmo/skins/neon/fight/",
		"origin": Vector2(510, 470), "len": 708.0,   # goggles top (212) to soles (920)
		"pieces": {
			"helmet": {"pivot": Vector2(490, 360), "poly": [Vector2(310, 380), Vector2(328, 320), Vector2(358, 288), Vector2(393, 238), Vector2(418, 210), Vector2(480, 207), Vector2(562, 220), Vector2(602, 258), Vector2(642, 298), Vector2(670, 350), Vector2(674, 420), Vector2(642, 462), Vector2(560, 480), Vector2(470, 480), Vector2(390, 467), Vector2(338, 442)]},
			"body": {"pivot": Vector2(510, 470), "poly": [Vector2(368, 470), Vector2(450, 466), Vector2(560, 468), Vector2(632, 460), Vector2(652, 520), Vector2(642, 600), Vector2(617, 660), Vector2(602, 692), Vector2(480, 697), Vector2(378, 692), Vector2(370, 620), Vector2(358, 540)]},
			"flipper": {"pivot": Vector2(385, 520), "poly": [Vector2(190, 520), Vector2(213, 498), Vector2(260, 503), Vector2(320, 493), Vector2(380, 483), Vector2(402, 500), Vector2(402, 547), Vector2(360, 562), Vector2(300, 567), Vector2(240, 557), Vector2(198, 547)]},
			"arm": {"pivot": Vector2(650, 470), "hand": Vector2(715, 400), "poly": [Vector2(618, 470), Vector2(650, 453), Vector2(680, 420), Vector2(698, 395), Vector2(668, 370), Vector2(663, 300), Vector2(678, 228), Vector2(718, 168), Vector2(768, 108), Vector2(800, 97), Vector2(832, 118), Vector2(848, 170), Vector2(842, 218), Vector2(798, 218), Vector2(788, 178), Vector2(762, 192), Vector2(732, 260), Vector2(727, 330), Vector2(737, 380), Vector2(747, 430), Vector2(722, 472), Vector2(690, 492), Vector2(650, 497)]},
			"leg_l": {"pivot": Vector2(400, 770), "poly": [Vector2(348, 758), Vector2(442, 758), Vector2(442, 830), Vector2(427, 920), Vector2(336, 922), Vector2(333, 850)]},
			"leg_r": {"pivot": Vector2(545, 710), "poly": [Vector2(490, 698), Vector2(602, 688), Vector2(612, 780), Vector2(592, 860), Vector2(592, 918), Vector2(483, 918), Vector2(478, 850), Vector2(498, 780)]},
			"tail": {"pivot": Vector2(470, 690), "poly": [Vector2(178, 700), Vector2(198, 628), Vector2(260, 598), Vector2(340, 608), Vector2(420, 638), Vector2(472, 658), Vector2(492, 700), Vector2(462, 742), Vector2(400, 792), Vector2(320, 812), Vector2(260, 802), Vector2(208, 772)]},
		},
		"jets": [Vector2(455, 652), Vector2(545, 652)],
	},
	# Mirage (the fox): hooded head with the ears; hoodie his body; the big tail an extra; green flames under his
	# sneakers (his rig puts the jets in his boots: boot_jets), one cut as his flame
	"mirage_neon": {
		"src": "res://art_src/skins_in/mirage_neon_fight_whole.png",
		"key": [8.0, 16.0],
		"out": "res://heroes/mirage/skins/neon/fight/",
		"origin": Vector2(565, 480), "len": 770.0,   # ear tip (100) to soles (870)
		"pieces": {
			"helmet": {"pivot": Vector2(550, 360), "poly": [Vector2(378, 135), Vector2(400, 96), Vector2(442, 138), Vector2(480, 203), Vector2(540, 198), Vector2(590, 208), Vector2(640, 143), Vector2(667, 100), Vector2(692, 180), Vector2(692, 260), Vector2(717, 320), Vector2(714, 400), Vector2(682, 452), Vector2(620, 492), Vector2(540, 502), Vector2(470, 482), Vector2(418, 432), Vector2(398, 360), Vector2(393, 290), Vector2(388, 220)]},
			"body": {"pivot": Vector2(565, 480), "poly": [Vector2(498, 468), Vector2(560, 488), Vector2(627, 478), Vector2(652, 500), Vector2(664, 560), Vector2(660, 632), Vector2(600, 642), Vector2(520, 632), Vector2(503, 560)]},
			"flipper": {"pivot": Vector2(505, 500), "poly": [Vector2(290, 530), Vector2(298, 508), Vector2(360, 498), Vector2(440, 488), Vector2(505, 478), Vector2(522, 505), Vector2(517, 537), Vector2(450, 547), Vector2(380, 550), Vector2(328, 555)]},
			"arm": {"pivot": Vector2(640, 470), "hand": Vector2(780, 345), "poly": [Vector2(626, 470), Vector2(650, 438), Vector2(690, 418), Vector2(720, 398), Vector2(745, 358), Vector2(760, 318), Vector2(802, 313), Vector2(824, 350), Vector2(807, 382), Vector2(777, 407), Vector2(742, 442), Vector2(702, 472), Vector2(660, 492)]},
			"leg_l": {"pivot": Vector2(540, 650), "poly": [Vector2(503, 638), Vector2(577, 638), Vector2(577, 700), Vector2(572, 780), Vector2(567, 870), Vector2(508, 870), Vector2(503, 780)]},
			"leg_r": {"pivot": Vector2(630, 640), "poly": [Vector2(583, 628), Vector2(667, 618), Vector2(692, 680), Vector2(687, 740), Vector2(652, 792), Vector2(642, 842), Vector2(588, 842), Vector2(583, 760), Vector2(578, 700)]},
			"tail": {"pivot": Vector2(560, 640), "poly": [Vector2(203, 640), Vector2(228, 553), Vector2(270, 598), Vector2(330, 668), Vector2(420, 668), Vector2(500, 638), Vector2(560, 628), Vector2(587, 650), Vector2(572, 702), Vector2(500, 762), Vector2(420, 812), Vector2(330, 832), Vector2(270, 812), Vector2(228, 772), Vector2(208, 700)]},
			"flame": {"pivot": Vector2(540, 868), "poly": [Vector2(512, 866), Vector2(568, 866), Vector2(558, 900), Vector2(542, 922), Vector2(524, 900)]},
		},
		"jets": [Vector2(538, 868), Vector2(612, 838)],
	},
	# Blaze (the lion): the flame mane is his head; jacket, chest armour and both thrusters his body; his left arm is
	# his own clawed gauntlet (left_own); the thin tail an extra; his flame cut from the left thruster's
	"blaze_neon": {
		"src": "res://art_src/skins_in/blaze_neon_fight_whole.png",
		"key": [8.0, 16.0],
		"out": "res://heroes/blaze/skins/neon/fight/",
		"origin": Vector2(545, 480), "len": 780.0,   # mane top (105) to soles (885)
		"pieces": {
			"helmet": {"pivot": Vector2(500, 330), "poly": [Vector2(266, 330), Vector2(288, 250), Vector2(338, 168), Vector2(398, 156), Vector2(450, 98), Vector2(500, 136), Vector2(540, 96), Vector2(592, 156), Vector2(652, 186), Vector2(690, 258), Vector2(706, 330), Vector2(704, 420), Vector2(660, 472), Vector2(560, 492), Vector2(470, 482), Vector2(380, 472), Vector2(298, 442), Vector2(278, 380)]},
			"body": {"pivot": Vector2(545, 480), "poly": [Vector2(368, 470), Vector2(450, 478), Vector2(560, 488), Vector2(650, 468), Vector2(692, 520), Vector2(692, 610), Vector2(682, 682), Vector2(640, 692), Vector2(560, 692), Vector2(460, 692), Vector2(398, 692), Vector2(388, 600)]},
			"flipper": {"pivot": Vector2(430, 550), "poly": [Vector2(176, 580), Vector2(198, 533), Vector2(250, 518), Vector2(300, 528), Vector2(360, 513), Vector2(420, 498), Vector2(452, 520), Vector2(447, 582), Vector2(400, 602), Vector2(330, 612), Vector2(260, 642), Vector2(208, 642), Vector2(183, 622)]},
			"arm": {"pivot": Vector2(660, 470), "hand": Vector2(775, 280), "poly": [Vector2(638, 470), Vector2(658, 428), Vector2(698, 398), Vector2(718, 368), Vector2(713, 318), Vector2(738, 258), Vector2(770, 216), Vector2(822, 226), Vector2(842, 270), Vector2(812, 332), Vector2(782, 372), Vector2(762, 412), Vector2(722, 452), Vector2(680, 492)]},
			"leg_l": {"pivot": Vector2(485, 700), "poly": [Vector2(440, 688), Vector2(530, 688), Vector2(530, 780), Vector2(527, 882), Vector2(470, 888), Vector2(438, 862), Vector2(443, 780)]},
			"leg_r": {"pivot": Vector2(625, 700), "poly": [Vector2(576, 688), Vector2(662, 688), Vector2(687, 760), Vector2(682, 832), Vector2(620, 837), Vector2(583, 802), Vector2(576, 760)]},
			"tail": {"pivot": Vector2(552, 690), "poly": [Vector2(528, 680), Vector2(572, 680), Vector2(577, 760), Vector2(582, 828), Vector2(622, 848), Vector2(682, 878), Vector2(688, 918), Vector2(620, 918), Vector2(578, 892), Vector2(548, 842), Vector2(538, 760)]},
			"flame": {"pivot": Vector2(422, 690), "poly": [Vector2(390, 690), Vector2(454, 690), Vector2(442, 760), Vector2(422, 808), Vector2(398, 772)]},
		},
		"jets": [Vector2(425, 688), Vector2(680, 680)],
	},
	# Inkwell (the octopus in the dome): the dome with him inside and its collar ring is his head; the black suit
	# his body; two claw arms; one thruster with a green flame (cut as his flame); the tentacles stay in the dome
	"inkwell_neon": {
		"src": "res://art_src/skins_in/inkwell_neon_fight_whole.png",
		"out": "res://heroes/inkwell/skins/neon/fight/",
		"origin": Vector2(510, 500), "len": 815.0,   # dome top (105) to soles (920)
		"pieces": {
			"helmet": {"pivot": Vector2(480, 300), "poly": [Vector2(260, 300), Vector2(283, 220), Vector2(328, 158), Vector2(400, 118), Vector2(480, 103), Vector2(560, 108), Vector2(632, 148), Vector2(682, 208), Vector2(704, 290), Vector2(702, 380), Vector2(697, 460), Vector2(692, 502), Vector2(640, 522), Vector2(520, 532), Vector2(400, 522), Vector2(328, 502), Vector2(316, 472), Vector2(273, 400)]},
			"body": {"pivot": Vector2(510, 500), "poly": [Vector2(388, 500), Vector2(460, 518), Vector2(560, 518), Vector2(650, 498), Vector2(682, 520), Vector2(667, 600), Vector2(642, 682), Vector2(600, 707), Vector2(500, 707), Vector2(428, 692), Vector2(398, 620), Vector2(393, 560)]},
			"flipper": {"pivot": Vector2(395, 580), "poly": [Vector2(110, 580), Vector2(138, 508), Vector2(200, 503), Vector2(230, 538), Vector2(280, 548), Vector2(330, 548), Vector2(380, 538), Vector2(412, 560), Vector2(407, 622), Vector2(340, 642), Vector2(260, 642), Vector2(200, 612), Vector2(150, 622), Vector2(118, 617)]},
			"arm": {"pivot": Vector2(705, 490), "hand": Vector2(835, 160), "poly": [Vector2(678, 500), Vector2(698, 468), Vector2(718, 428), Vector2(728, 368), Vector2(733, 298), Vector2(758, 268), Vector2(788, 208), Vector2(798, 138), Vector2(830, 106), Vector2(882, 116), Vector2(914, 160), Vector2(892, 192), Vector2(862, 172), Vector2(842, 232), Vector2(822, 292), Vector2(802, 352), Vector2(792, 422), Vector2(762, 472), Vector2(732, 502), Vector2(700, 517)]},
			"leg_l": {"pivot": Vector2(450, 700), "poly": [Vector2(393, 688), Vector2(502, 688), Vector2(512, 760), Vector2(507, 830), Vector2(502, 922), Vector2(398, 922), Vector2(393, 840)]},
			"leg_r": {"pivot": Vector2(650, 670), "poly": [Vector2(598, 658), Vector2(702, 648), Vector2(722, 700), Vector2(732, 800), Vector2(737, 892), Vector2(618, 892), Vector2(603, 800)]},
			"flame": {"pivot": Vector2(550, 725), "poly": [Vector2(516, 723), Vector2(587, 723), Vector2(577, 800), Vector2(555, 864), Vector2(533, 800)]},
		},
		"jets": [Vector2(550, 725)],
	},
	# Orbit (the owl): hooded head with the ear tufts; jacket his body; the two wings extras drawn on top (as on his
	# normal rig, where his small arms sit hidden under the wings: here two small patches at the wing roots)
	"orbit_neon": {
		"src": "res://art_src/skins_in/orbit_neon_fight_whole.png",
		"key": [8.0, 16.0],
		"out": "res://heroes/orbit/skins/neon/fight/",
		"origin": Vector2(560, 560), "len": 605.0,   # ear tufts (285) to soles (890)
		"pieces": {
			"helmet": {"pivot": Vector2(520, 450), "poly": [Vector2(353, 380), Vector2(363, 343), Vector2(410, 353), Vector2(430, 338), Vector2(470, 333), Vector2(553, 328), Vector2(558, 286), Vector2(612, 281), Vector2(617, 330), Vector2(652, 400), Vector2(667, 480), Vector2(652, 552), Vector2(600, 577), Vector2(520, 582), Vector2(450, 572), Vector2(408, 542), Vector2(393, 480), Vector2(378, 420)]},
			"body": {"pivot": Vector2(560, 560), "poly": [Vector2(468, 538), Vector2(540, 558), Vector2(610, 538), Vector2(662, 578), Vector2(672, 640), Vector2(670, 702), Vector2(600, 714), Vector2(520, 714), Vector2(478, 702), Vector2(468, 620)]},
			"flipper": {"pivot": Vector2(490, 580), "poly": [Vector2(448, 558), Vector2(502, 558), Vector2(502, 602), Vector2(448, 602)]},
			"arm": {"pivot": Vector2(625, 565), "hand": Vector2(625, 505), "poly": [Vector2(598, 538), Vector2(652, 538), Vector2(652, 592), Vector2(598, 592)]},
			"leg_l": {"pivot": Vector2(510, 700), "poly": [Vector2(468, 688), Vector2(562, 688), Vector2(557, 760), Vector2(522, 800), Vector2(522, 892), Vector2(408, 892), Vector2(413, 820), Vector2(458, 780)]},
			"leg_r": {"pivot": Vector2(630, 700), "poly": [Vector2(568, 688), Vector2(692, 688), Vector2(692, 760), Vector2(727, 800), Vector2(727, 887), Vector2(608, 887), Vector2(603, 800), Vector2(578, 760)]},
			"wing_l": {"pivot": Vector2(490, 590), "poly": [Vector2(98, 580), Vector2(170, 548), Vector2(280, 543), Vector2(380, 548), Vector2(450, 563), Vector2(497, 573), Vector2(502, 620), Vector2(472, 662), Vector2(400, 692), Vector2(330, 702), Vector2(260, 692), Vector2(190, 662), Vector2(128, 637), Vector2(108, 612)]},
			"wing_r": {"pivot": Vector2(615, 560), "poly": [Vector2(598, 560), Vector2(618, 518), Vector2(678, 468), Vector2(728, 398), Vector2(768, 328), Vector2(798, 228), Vector2(825, 128), Vector2(872, 168), Vector2(913, 250), Vector2(918, 330), Vector2(882, 422), Vector2(842, 482), Vector2(792, 542), Vector2(742, 592), Vector2(690, 607), Vector2(640, 602)]},
		},
		"jets": [],
	},
	# Ember (the dragon): head with horns and the green-violet head flame, leather jacket and belt his body, the
	# two wings and the tail extras (as on his normal rig); no jets, he flies on his wings
	"ember_neon": {
		"src": "res://art_src/skins_in/ember_neon_fight_whole.png",
		"key": [8.0, 16.0],
		"out": "res://heroes/ember/skins/neon/fight/",
		"origin": Vector2(510, 470), "len": 640.0,   # flame top (155) to soles (795)
		"pieces": {
			"helmet": {"pivot": Vector2(490, 400), "poly": [Vector2(345, 400), Vector2(360, 330), Vector2(372, 280), Vector2(378, 220), Vector2(398, 150), Vector2(440, 120), Vector2(510, 130), Vector2(556, 200), Vector2(560, 238), Vector2(572, 248), Vector2(584, 300), Vector2(602, 346), Vector2(596, 420), Vector2(560, 470), Vector2(500, 482), Vector2(440, 477), Vector2(400, 452), Vector2(350, 422)]},
			"body": {"pivot": Vector2(510, 470), "poly": [Vector2(440, 468), Vector2(560, 463), Vector2(602, 468), Vector2(642, 590), Vector2(637, 642), Vector2(560, 642), Vector2(470, 652), Vector2(428, 642), Vector2(438, 560)]},
			"flipper": {"pivot": Vector2(440, 585), "poly": [Vector2(308, 600), Vector2(330, 588), Vector2(370, 573), Vector2(420, 558), Vector2(452, 568), Vector2(457, 610), Vector2(420, 627), Vector2(370, 632), Vector2(340, 642), Vector2(312, 632)]},
			"arm": {"pivot": Vector2(610, 470), "hand": Vector2(668, 330), "poly": [Vector2(574, 470), Vector2(590, 428), Vector2(610, 398), Vector2(624, 368), Vector2(628, 328), Vector2(660, 302), Vector2(702, 318), Vector2(707, 350), Vector2(682, 376), Vector2(662, 420), Vector2(642, 460), Vector2(626, 492), Vector2(600, 502)]},
			"leg_l": {"pivot": Vector2(445, 665), "poly": [Vector2(418, 648), Vector2(480, 648), Vector2(476, 700), Vector2(466, 762), Vector2(440, 792), Vector2(393, 782), Vector2(383, 740), Vector2(403, 700)]},
			"leg_r": {"pivot": Vector2(590, 665), "poly": [Vector2(556, 648), Vector2(622, 648), Vector2(642, 700), Vector2(637, 772), Vector2(600, 802), Vector2(558, 782), Vector2(550, 720), Vector2(558, 690)]},
			"tail": {"pivot": Vector2(512, 660), "poly": [Vector2(470, 648), Vector2(552, 648), Vector2(560, 700), Vector2(546, 760), Vector2(562, 818), Vector2(600, 812), Vector2(612, 845), Vector2(582, 868), Vector2(540, 862), Vector2(500, 822), Vector2(484, 762), Vector2(478, 700)]},
			"wing_l": {"pivot": Vector2(455, 530), "poly": [Vector2(98, 520), Vector2(180, 458), Vector2(280, 418), Vector2(330, 402), Vector2(382, 418), Vector2(432, 478), Vector2(472, 518), Vector2(472, 560), Vector2(440, 580), Vector2(380, 562), Vector2(300, 562), Vector2(240, 582), Vector2(200, 562), Vector2(140, 542), Vector2(102, 527)]},
			"wing_r": {"pivot": Vector2(590, 520), "poly": [Vector2(574, 520), Vector2(600, 468), Vector2(660, 418), Vector2(700, 373), Vector2(760, 338), Vector2(842, 328), Vector2(922, 350), Vector2(912, 372), Vector2(862, 402), Vector2(852, 442), Vector2(802, 472), Vector2(772, 552), Vector2(720, 562), Vector2(660, 552), Vector2(600, 542)]},
		},
		"jets": [],
	},
}

# colourways painted over the SAME fight picture (checked with tools/dev/piece_align.gd: shift 0, 0): the look's
# polygons cut them too, from art_src/skins_in/<look>_<cw>_fight_whole.png into the colourway's fight folder
const COLOURWAYS := {"rook_neon": ["arcade", "toxic"]}

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	for key in SPECS:
		if only != "" and only != key:
			continue
		_cut(String(key), SPECS[key])
		for cw in COLOURWAYS.get(key, []):
			var sp: Dictionary = (SPECS[key] as Dictionary).duplicate()
			sp["src"] = "res://art_src/skins_in/%s_%s_fight_whole.png" % [key, cw]
			sp["out"] = String(sp.out).trim_suffix("fight/") + "%s/fight/" % cw
			_cut("%s_%s" % [key, cw], sp)
	quit()

func _cut(key: String, sp: Dictionary) -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(String(sp.src)))
	if src == null:
		print(key, ": no picture at ", sp.src)
		return
	src.convert(Image.FORMAT_RGBA8)
	# a black street look on black: key only the true black (cut_pose.gd TIGHT_KEY_LOOKS); a look painted in a cloud of
	# dim smoke (Hollow) sets "key": [lo, span] higher so the smoke goes and the cut lines do not show as dark shapes
	var k: Array = sp.get("key", [1.0, 5.0])
	var keyed := _solid(src, float(k[0]), float(k[1]), 3)
	var out := String(sp.out)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var w := keyed.get_width()
	var h := keyed.get_height()
	var back := Image.create(w, h, false, Image.FORMAT_RGBA8)      # the pieces put back together
	var tint := Image.create(w, h, false, Image.FORMAT_RGBA8)      # each piece in its own colour
	var tints := [Color(1, 0.3, 0.3), Color(0.3, 1, 0.3), Color(0.3, 0.5, 1), Color(1, 1, 0.3), Color(1, 0.3, 1), Color(0.3, 1, 1)]
	var kit := {"origin": sp.origin, "len": sp.len, "jets": sp.jets}
	var n := 0
	var order: Array = ["leg_l", "leg_r", "flipper", "arm", "body", "helmet"]   # the fight's drawing order
	for extra in sp.pieces:   # any other piece: the jet flame (drawn at the jets) or an extra (a tail: hero_fight "extras")
		if not order.has(extra):
			order.append(extra)
	for pname in order:
		var pc: Dictionary = sp.pieces[pname]
		var poly := PackedVector2Array(pc.poly)
		var bb := Rect2i(Vector2i(poly[0]), Vector2i.ONE)
		for v in poly:
			bb = bb.expand(Vector2i(v))
		bb = bb.grow(2).intersection(Rect2i(0, 0, w, h))
		var piece := Image.create(bb.size.x, bb.size.y, false, Image.FORMAT_RGBA8)
		var used := Rect2i()
		var any := false
		for y in bb.size.y:
			for x in bb.size.x:
				var p := Vector2(bb.position.x + x + 0.5, bb.position.y + y + 0.5)
				if not Geometry2D.is_point_in_polygon(p, poly):
					continue
				var c := keyed.get_pixel(bb.position.x + x, bb.position.y + y)
				if c.a <= 0.0:
					continue
				piece.set_pixel(x, y, c)
				used = Rect2i(x, y, 1, 1) if not any else used.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
				any = true
				var g := Vector2i(bb.position.x + x, bb.position.y + y)
				back.set_pixelv(g, c)
				tint.set_pixelv(g, Color(tints[n % tints.size()], c.a))
		n += 1
		if not any:
			print(key, " ", pname, ": EMPTY (polygon misses the figure)")
			continue
		used = used.grow(1).intersection(Rect2i(Vector2i.ZERO, piece.get_size()))
		var crop := piece.get_region(used)
		var origin := bb.position + used.position          # the piece's top-left on the whole picture
		var size := Vector2(crop.get_size())
		var pivot: Vector2 = pc.pivot
		var e := {"at": pivot, "pv": ((pivot - Vector2(origin)) / size).snapped(Vector2(0.001, 0.001))}
		if pname == "arm":
			var hand: Vector2 = pc.hand
			var reach := hand - pivot
			var ang := atan2(reach.x, -reach.y)                   # its painted angle off straight up
			e["rot"] = snappedf(ang, 0.01)
			e["top_rot"] = snappedf(ang, 0.01)
			e["skew"] = -snappedf(ang, 0.01)                      # drawn = rot + skew: as painted at rest
			e["hand"] = snappedf(reach.length() / size.y, 0.001)  # hero_fight: hand = pv point + piece height * hand, turned by rot
		kit[pname] = e
		crop.resize(maxi(1, roundi(size.x * PX_HALF)), maxi(1, roundi(size.y * PX_HALF)), Image.INTERPOLATE_LANCZOS)
		_save(crop, out + pname + ".png")
	# the check picture: put back together (left) and tinted (right), with the pivots marked
	var sheet := Image.create(w * 2, h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.16, 0.17, 0.2))
	sheet.blend_rect(back, Rect2i(0, 0, w, h), Vector2i.ZERO)
	sheet.blend_rect(tint, Rect2i(0, 0, w, h), Vector2i(w, 0))
	for pname in sp.pieces:
		var pv: Vector2 = sp.pieces[pname].pivot
		for d in range(-6, 7):
			for side in [0, w]:
				sheet.set_pixel(clampi(int(pv.x) + d + side, 0, w * 2 - 1), clampi(int(pv.y), 0, h - 1), Color.WHITE)
				sheet.set_pixel(clampi(int(pv.x) + side, 0, w * 2 - 1), clampi(int(pv.y) + d, 0, h - 1), Color.WHITE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures_review"))
	sheet.save_png(ProjectSettings.globalize_path("res://captures_review/skin_fight_%s.png" % key))
	print(key, " kit: ", kit)
