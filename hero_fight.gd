class_name HeroFight
extends RefCounted
# THE HERO IN THE FIGHT, IN PIECES (2026-11-12, Rudy: "the penguin looks like a static image").
# A hero seen from straight above, built from Luna's rigid pieces (heroes/<id>/fight/, cut by
# tools/cut_frost_fight.gd, all at HALF the size they have on her 1024 "whole" picture) and moved
# here: he leans into a drag and settles, the weapon kicks back with weight, the flipper works, the
# legs drag behind him, the head looks at the nearest bug, he flinches when hit, the jets stretch.
# PilotRigView draws this in place of the turn frames when `fight` is set on it (battle, Home
# wallpaper) and the hero has a set here. The menus keep the full-body art.
#
# All places below are in pixels of Luna's whole picture, measured from ORIGIN (his neck).

static var on := true                      # Settings > Fight > "New hero motion" (save "hero_new")

const ORIGIN := Vector2(540, 560)
const BODY_LEN := 605.0                    # helmet top to boot soles on the whole picture
const SIZE := 0.95                         # that length as a share of the view's height

# piece: "at" = where its pivot sits (whole picture px), "pv" = the pivot inside the piece (0..1)
const SETS := {
	"frost": {
		"body":    {"at": Vector2(537, 440), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(537, 438), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(425, 603), "pv": Vector2(0.9, 0.5)},
		"arm":     {"at": Vector2(655, 592), "pv": Vector2(0.5, 0.86), "rot": 0.49, "hand": 0.76},
		"leg_l":   {"at": Vector2(479, 680), "pv": Vector2(0.5, 0.12)},
		"leg_r":   {"at": Vector2(601, 680), "pv": Vector2(0.5, 0.12)},
		"jets":    [Vector2(505, 748), Vector2(564, 748)],
		"rifle_len": 250.0,
		"flap": 1.0,                       # how hard the flipper works (each hero flies his own way)
	},
	# Rook (2026-11-17): Luna s pieces SEEN FROM BEHIND like the penguin; neck, length and places measured on rookfight_whole
	"rook": {
		"origin": Vector2(520, 530), "len": 637.0,
		"body":    {"at": Vector2(530, 518), "pv": Vector2(0.488, 0.023)},   # rook10: the pack, thrusters and hips cut from her WHOLE picture (tools/cut_fight_whole.gd); her separate body piece was squat
		"helmet":  {"at": Vector2(519, 400), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(428, 590), "pv": Vector2(0.9, 0.5)},        # his left arm, out to the side
		"arm":     {"at": Vector2(640, 548), "pv": Vector2(0.5, 0.86), "rot": 0.57, "hand": 0.76, "top_rot": 0.57},
		"leg_l":   {"at": Vector2(483, 712), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(600, 712), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(426, 721), Vector2(643, 703)],   # the two nozzles as painted on the whole (the right pod sits higher)
		"head_under": true,                # as on her whole picture: the pack lies over the helmet's lower rim
		"rifle_len": 250.0,
		"flap": 0.2,                       # an arm, not a wing: it only sways
		"top_grip": {"main": 0.72},
		"tuck": 0.25,                      # his free arm stays out to the side
		"splay": 0.16,                     # his legs hang a little apart, as on the whole picture
	},
	# The other four (2026-11-17), each from behind on his own whole picture, each flying his own way.
	# Sparks: one thruster under the body, the welder s hose swinging at his side, the antenna on his head.
	"sparks": {
		"origin": Vector2(570, 545), "len": 650.0,
		"body":    {"at": Vector2(575, 540), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(555, 387), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(476, 590), "pv": Vector2(0.93, 0.5)},
		"arm":     {"at": Vector2(696, 568), "pv": Vector2(0.5, 0.86), "rot": 0.55, "hand": 0.76, "top_rot": 0.55},
		"leg_l":   {"at": Vector2(473, 728), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(678, 728), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(584, 765)],
		"rifle_len": 250.0, "flap": 0.25, "tuck": 0.2, "splay": 0.2,
		"top_grip": {"main": 0.72},
		"extras": [
			{"p": "hose", "at": Vector2(768, 482), "pv": Vector2(0.6, 0.0), "layer": "top", "kind": "trail", "amt": 0.35, "on": "gun"},
			{"p": "antenna", "at": Vector2(532, 238), "pv": Vector2(0.5, 1.0), "layer": "head", "kind": "fixed"},
		],
	},
	# Hollow: no jets, he drifts; the cloak s long tatters trail under him.
	"hollow": {
		"origin": Vector2(535, 500), "len": 620.0,
		"body":    {"at": Vector2(535, 485), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(535, 384), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(430, 535), "pv": Vector2(0.92, 0.5)},
		"arm":     {"at": Vector2(655, 492), "pv": Vector2(0.5, 0.86), "rot": 0.31, "hand": 0.76, "top_rot": 0.31},
		"leg_l":   {"at": Vector2(490, 668), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(568, 668), "pv": Vector2(0.5, 0.1)},
		"jets":    [],
		"rifle_len": 250.0, "flap": 0.25, "tuck": 0.2, "splay": 0.06,
		"top_grip": {"main": 0.72},
		"extras": [
			{"p": "tatters", "at": Vector2(535, 505), "pv": Vector2(0.5, 0.0), "layer": "under", "kind": "trail", "amt": 1.0, "sc": 0.82},
		],
	},
	# Nyx: a jetpack under the cape; the cape and the tail swing behind her.
	"nyx": {
		"origin": Vector2(560, 530), "len": 620.0,
		"body":    {"at": Vector2(560, 530), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(561, 397), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(466, 580), "pv": Vector2(0.92, 0.5)},
		"arm":     {"at": Vector2(671, 532), "pv": Vector2(0.5, 0.86), "rot": 0.46, "hand": 0.76, "top_rot": 0.46},
		"leg_l":   {"at": Vector2(507, 752), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(590, 762), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(502, 707), Vector2(614, 707)],
		"rifle_len": 250.0, "flap": 0.25, "tuck": 0.2, "splay": 0.1,
		"top_grip": {"main": 0.72},
		"extras": [
			{"p": "cape", "at": Vector2(562, 570), "pv": Vector2(0.5, 0.0), "layer": "back", "kind": "trail", "amt": 0.6},
			{"p": "tail", "at": Vector2(545, 715), "pv": Vector2(0.97, 0.36), "layer": "back", "kind": "trail", "amt": 0.7},
		],
	},
	# Ember: no jets, she flies on her wings; they beat, and the tail swings.
	"ember": {
		"origin": Vector2(517, 500), "len": 560.0,
		"body":    {"at": Vector2(517, 488), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(515, 377), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(430, 590), "pv": Vector2(0.92, 0.5)},
		"arm":     {"at": Vector2(614, 502), "pv": Vector2(0.5, 0.86), "rot": 0.27, "hand": 0.76, "top_rot": 0.27},
		"leg_l":   {"at": Vector2(447, 700), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(584, 700), "pv": Vector2(0.5, 0.1)},
		"jets":    [],
		"rifle_len": 250.0, "flap": 0.25, "tuck": 0.3, "splay": 0.2,
		"top_grip": {"main": 0.72},
		"extras": [
			{"p": "tail", "at": Vector2(505, 672), "pv": Vector2(0.3, 0.05), "layer": "top", "kind": "trail", "amt": 0.6, "sc": 0.85},
			{"p": "wing_l", "at": Vector2(450, 530), "pv": Vector2(0.93, 0.72), "layer": "top", "kind": "wing", "side": -1.0, "amt": 1.0},
			{"p": "wing_r", "at": Vector2(585, 530), "pv": Vector2(0.07, 0.72), "layer": "top", "kind": "wing", "side": 1.0, "amt": 1.0},
		],
	},
	# THE SECOND SIX (2026-11-30), each on his own whole picture (art_src/heroes/<id>/fight/<id>fight_whole.webp),
	# checked with tools/dev/fight_fit.gd (the rig laid over the whole picture).
	# Tundra: the big bear, two fat thrusters on his back plate, the cannon on his shoulder.
	"tundra": {
		"origin": Vector2(548, 375), "len": 718.0,
		"body":    {"at": Vector2(550, 340), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(552, 283), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(415, 478), "pv": Vector2(0.9, 0.5)},
		"arm":     {"at": Vector2(720, 455), "pv": Vector2(0.5, 0.86), "rot": 0.3, "hand": 0.76, "top_rot": 0.3},
		"leg_l":   {"at": Vector2(446, 596), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(645, 596), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(498, 598), Vector2(596, 598)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.15, "splay": 0.05, "lift": 0.8,
	},
	# Gizmo ("Patch"): one home-made rocket under his backpack of scrap, the big ringed tail swinging, the pipe launcher on his shoulder.
	"gizmo": {
		"origin": Vector2(530, 470), "len": 673.0,
		"body":    {"at": Vector2(543, 365), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(528, 355), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(421, 525), "pv": Vector2(0.9, 0.5)},
		"arm":     {"at": Vector2(676, 534), "pv": Vector2(0.5, 0.86), "rot": 0.5, "hand": 0.76, "top_rot": 0.5},
		"leg_l":   {"at": Vector2(432, 651), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(588, 651), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(504, 694)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.15, "splay": 0.08,
		"extras": [
			{"p": "tail", "at": Vector2(505, 690), "pv": Vector2(0.95, 0.45), "layer": "back", "kind": "trail", "amt": 0.6},
		],
	},
	# Inkwell: the little octopus in his glass dome on a walker; four tentacles sway slowly behind the dome (his look: calm),
	# one thruster under the walker, the ink sprayer in the right claw.
	"inkwell": {
		"origin": Vector2(510, 530), "len": 640.0,
		"body":    {"at": Vector2(512, 492), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(493, 389), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(402, 625), "pv": Vector2(0.92, 0.5)},
		"arm":     {"at": Vector2(672, 585), "pv": Vector2(0.5, 0.86), "rot": 0.4, "hand": 0.76, "top_rot": 0.4},
		"leg_l":   {"at": Vector2(462, 699), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(620, 699), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(512, 753)],
		"rifle_len": 250.0, "flap": 0.15, "tuck": 0.1, "splay": 0.05, "lift": 0.85,
		"top_grip": {"main": 0.8},
		"extras": [
			{"p": "tentacle_l1", "at": Vector2(335, 440), "pv": Vector2(0.9, 0.9), "layer": "back", "kind": "sway", "amt": 1.0},
			{"p": "tentacle_l2", "at": Vector2(395, 522), "pv": Vector2(0.95, 0.65), "layer": "back", "kind": "sway", "amt": 1.0},
			{"p": "tentacle_r1", "at": Vector2(672, 400), "pv": Vector2(0.5, 0.95), "layer": "back", "kind": "sway", "amt": 1.0},
			{"p": "tentacle_r2", "at": Vector2(690, 458), "pv": Vector2(0.08, 0.85), "layer": "back", "kind": "sway", "amt": 1.0},
		],
	},
	# Mirage: the fox; small boot jets, her scarf and her flame-tipped tail trail softly behind a move.
	"mirage": {
		"origin": Vector2(525, 495), "len": 730.0,
		"body":    {"at": Vector2(528, 485), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(515, 316), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(446, 548), "pv": Vector2(0.92, 0.5)},
		"arm":     {"at": Vector2(592, 505), "pv": Vector2(0.15, 0.9), "rot": 0.53, "hand": 0.93, "top_rot": 0.53, "skew": -0.53},
		"leg_l":   {"at": Vector2(497, 700), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(578, 680), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(497, 840), Vector2(578, 828)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.1, "splay": 0.04, "boot_jets": true,
		"extras": [
			{"p": "tail", "at": Vector2(516, 610), "pv": Vector2(0.93, 0.25), "layer": "back", "kind": "trail", "amt": 0.45},
			{"p": "scarf", "at": Vector2(540, 520), "pv": Vector2(0.15, 0.3), "layer": "top", "kind": "trail", "amt": 0.4},
		],
	},
	# Blaze: the lion; his head IS the flame mane (it only breathes), two thrusters on his back, the thin tail swings.
	# Two blasters, like Sparks (Rudy 2026-12-03): his right arm mirrored to the left, each with its blaster; they fire in turn.
	"blaze": {
		"origin": Vector2(545, 490), "len": 735.0,
		"body":    {"at": Vector2(560, 470), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(545, 310), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(455, 565), "pv": Vector2(0.93, 0.5)},
		"arm":     {"at": Vector2(696, 478), "pv": Vector2(0.5, 0.86), "rot": 0.45, "hand": 0.76, "top_rot": 0.45},
		"leg_l":   {"at": Vector2(527, 668), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(662, 670), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(446, 710), Vector2(673, 710)],
		"rifle_len": 250.0, "flap": 0.15, "tuck": 0.0, "splay": 0.05,
		"top_grip": {"twin": 0.9, "sidearm": 0.9},
		"breath": 0.012,
		"extras": [
			{"p": "tail", "at": Vector2(590, 650), "pv": Vector2(0.2, 0.04), "layer": "back", "kind": "trail", "amt": 0.6},
		],
	},
	# Orbit: the owl flies on his wings (no jets); the fan of tail feathers swings, the long rifle under his right wing.
	"orbit": {
		"origin": Vector2(512, 565), "len": 597.0,
		"body":    {"at": Vector2(515, 555), "pv": Vector2(0.5, 0.0)},
		"helmet":  {"at": Vector2(509, 418), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(432, 665), "pv": Vector2(0.9, 0.25)},
		"arm":     {"at": Vector2(648, 581), "pv": Vector2(0.5, 0.86), "rot": 0.3, "hand": 0.76, "top_rot": 0.3},
		"leg_l":   {"at": Vector2(457, 677), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(576, 677), "pv": Vector2(0.5, 0.1)},
		"jets":    [],
		"rifle_len": 250.0, "flap": 0.25, "tuck": 0.0, "splay": 0.05,
		"top_grip": {"main": 0.72},
		"extras": [
			{"p": "tail", "at": Vector2(517, 690), "pv": Vector2(0.5, 0.1), "layer": "top", "kind": "trail", "amt": 0.5},
			{"p": "wing_l", "at": Vector2(450, 500), "pv": Vector2(0.92, 0.3), "layer": "top", "kind": "wing", "side": -1.0, "amt": 0.8, "rot": 0.1},
			{"p": "wing_r", "at": Vector2(580, 497), "pv": Vector2(0.08, 0.3), "layer": "top", "kind": "wing", "side": 1.0, "amt": 0.8, "rot": -0.1},
		],
	},
	# WAVE 1 (2026-12-05, REVIEW-cinder-tusk-fight.md), each on his own whole picture, checked with tools/dev/fight_fit.gd.
	# Cinder: the black salamander; two thrusters under his pack, the mortar held up in his raised right hand (in_hand:
	# a heavy weapon NOT on the shoulder), the long tail sweeping out under his left boot and swinging behind a move.
	"cinder": {
		"origin": Vector2(505, 450), "len": 738.0,
		"body":    {"at": Vector2(500, 508), "pv": Vector2(0.476, 0.403)},
		"helmet":  {"at": Vector2(508, 305), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(411, 498), "pv": Vector2(0.935, 0.469), "rot": -0.16},
		"arm":     {"at": Vector2(648, 474), "pv": Vector2(0.315, 0.793), "rot": 0.546, "hand": 0.599, "top_rot": 0.546, "skew": -0.546},
		"leg_l":   {"at": Vector2(369, 599), "pv": Vector2(0.5, 0.1), "rot": 0.06},
		"leg_r":   {"at": Vector2(628, 650), "pv": Vector2(0.5, 0.1), "rot": 0.1},
		"jets":    [Vector2(446, 618), Vector2(558, 616)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.0, "splay": 0.0, "in_hand": true,
		"top_grip": {"heavy": 0.72},   # (review 2026-12-05: was 0.85, the mortar stood on his fingertips; now his claw closes over its lower part)
		"extras": [
			{"p": "tail", "at": Vector2(428, 587), "pv": Vector2(0.607, 0.031), "layer": "back", "kind": "trail", "amt": 0.6},
		],
	},
	# Tusk: the walrus; two ice thrusters on his vest, the blaster up in his raised right hand, the small tail flipper
	# between his boots (it sways). Pale blue armour: he takes less of the lift every hero gets, like Tundra.
	"tusk": {
		"origin": Vector2(520, 470), "len": 695.0,
		"body":    {"at": Vector2(518, 525), "pv": Vector2(0.498, 0.483)},
		"helmet":  {"at": Vector2(523, 348), "pv": Vector2(0.5, 0.5)},
		"flipper": {"at": Vector2(347, 457), "pv": Vector2(0.789, 0.343), "rot": -0.65},
		"arm":     {"at": Vector2(705, 555), "pv": Vector2(0.52, 0.922), "rot": 0.374, "hand": 0.8, "top_rot": 0.374, "skew": -0.03},
		"leg_l":   {"at": Vector2(360, 629), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(619, 639), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(435, 640), Vector2(600, 645)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.0, "splay": 0.04, "lift": 0.85,
		"top_grip": {"sidearm": 0.8},
		"extras": [
			{"p": "tail", "at": Vector2(497, 733), "pv": Vector2(0.507, 0.03), "layer": "back", "kind": "trail", "amt": 0.4},
		],
	},
	# THE LAST FOUR OF WAVE 1 (2026-12-05, REVIEW-wave1-fight-four.md), fitted the same way.
	# Prism: the crystal alien; a big faceted head, clear crystal limbs, the rifle up in his raised right hand (painted
	# at a slant: its own grip and muzzle points), two thrusters under the pack.
	"prism": {
		"origin": Vector2(455, 514), "len": 852.0,
		"body":    {"at": Vector2(445, 545), "pv": Vector2(0.497, 0.358)},
		"helmet":  {"at": Vector2(452, 432), "pv": Vector2(0.519, 0.892)},
		"flipper": {"at": Vector2(335, 525), "pv": Vector2(0.836, 0.444), "rot": -0.59},
		"arm":     {"at": Vector2(585, 490), "pv": Vector2(0.174, 0.898), "rot": 0.93, "hand": 0.704, "top_rot": 0.93, "skew": -0.18},
		"leg_l":   {"at": Vector2(350, 506), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(542, 509), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(388, 700), Vector2(528, 700)],
		"rifle_len": 250.0, "flap": 0.2, "tuck": 0.0, "splay": 0.04,
		"top_grip": {"main": Vector2(0.3, 0.97)}, "top_muzzle": Vector2(0.86, 0.036),
	},
	# Arc: the eel knight; NO legs and NO left arm. The harness, then the two thrusters cut from the same picture and
	# set lower (his torso is long on the whole); two coils of his body sway on their own beats like Inkwell's
	# tentacles, the tail fin swings between the jets, the coil cannon up in his one raised hand.
	"arc": {
		"origin": Vector2(497, 502), "len": 820.0,
		"body":    {"at": Vector2(497, 276), "pv": Vector2(0.497, 0.098)},
		"helmet":  {"at": Vector2(497, 282), "pv": Vector2(0.499, 0.876)},
		"arm":     {"at": Vector2(620, 480), "pv": Vector2(0.33, 0.945), "rot": 0.26, "hand": 0.8, "top_rot": 0.26, "skew": -0.25},
		"jets":    [Vector2(444, 783), Vector2(560, 783)],
		"rifle_len": 250.0, "flap": 0.0, "tuck": 0.0, "splay": 0.0,
		"top_grip": {"main": 0.85},
		"extras": [
			{"p": "tail", "at": Vector2(503, 770), "pv": Vector2(0.364, 0.973), "layer": "back", "kind": "trail", "amt": 0.5, "rot": PI},
			{"p": "jetpack", "at": Vector2(502, 765), "pv": Vector2(0.487, 0.8), "layer": "back", "kind": "fixed"},
			{"p": "coil_upper", "at": Vector2(501, 387), "pv": Vector2(0.742, 0.085), "layer": "back", "kind": "sway", "amt": 0.6, "lift": 1.18},
			{"p": "coil_lower", "at": Vector2(601, 439), "pv": Vector2(0.7, 0.091), "layer": "top", "kind": "sway", "amt": 0.6, "lift": 1.18},
		],
		# READ AT FIGHT SIZE (Luna's dev479 review: a dark teal smudge on the dark sky, his painted lines too fine to
		# carry at 60 px): a faint electric glow round him and a thin band of electric light hugging his outline
		# (draw_aura / draw_edge), a brighter outline (rim_of); his coils take a little more light ("lift" above)
		"aura": {"at": Vector2(540, 470), "r": 0.5, "col": Color(0.3, 0.86, 1.0), "a": 0.15,
			"edge": Color(0.32, 0.86, 1.0), "edge_a": 0.22, "edge_d": 1.6},
		"rim": Color(0.55, 0.98, 1.0, 0.85),
	},
	# Solstice: the star-moth spirit; big nebula wings beat slowly, no left arm (under her wing), the forked wand up in
	# her raised right paw, two small thrusters under the harness.
	"solstice": {
		"origin": Vector2(512, 576), "len": 545.0,
		"body":    {"at": Vector2(515, 600), "pv": Vector2(0.515, 0.473)},
		"helmet":  {"at": Vector2(503, 490), "pv": Vector2(0.547, 0.812)},
		"arm":     {"at": Vector2(626, 518), "pv": Vector2(0.308, 0.771), "rot": 0.3, "hand": 0.8, "top_rot": 0.3, "skew": -0.546},
		"leg_l":   {"at": Vector2(472, 651), "pv": Vector2(0.5, 0.1)},
		"leg_r":   {"at": Vector2(558, 650), "pv": Vector2(0.5, 0.1)},
		"jets":    [Vector2(446, 700), Vector2(568, 700)],
		"rifle_len": 250.0, "flap": 0.0, "tuck": 0.0, "splay": 0.04,
		"top_grip": {"sidearm": 0.88},
		"extras": [
			{"p": "wing_l", "at": Vector2(455, 520), "pv": Vector2(0.983, 0.571), "layer": "top", "kind": "wing", "side": -1.0, "amt": 0.8},
			{"p": "wing_r", "at": Vector2(588, 515), "pv": Vector2(0.0104, 0.583), "layer": "top", "kind": "wing", "side": 1.0, "amt": 0.8, "rot": 0.1},
		],
	},
	# Berg: the frost tortoise; the glacier shell is his body and his head peeks out from under it (head_under), the
	# frost cannon up in his raised right hand (in_hand, like Cinder), the short tail swings. Pale: less lift.
	"berg": {
		"origin": Vector2(510, 538), "len": 635.0,
		"body":    {"at": Vector2(480, 640), "pv": Vector2(0.468, 0.74)},
		"helmet":  {"at": Vector2(548, 309), "pv": Vector2(0.501, 0.34)},
		"flipper": {"at": Vector2(320, 450), "pv": Vector2(0.874, 0.343), "rot": -1.0},
		"arm":     {"at": Vector2(697, 495), "pv": Vector2(0.506, 0.121), "rot": 0.6, "hand": 0.707, "top_rot": 0.6, "skew": -3.094},
		"leg_l":   {"at": Vector2(384, 544), "pv": Vector2(0.5, 0.1), "rot": 0.25},
		"leg_r":   {"at": Vector2(650, 577), "pv": Vector2(0.5, 0.1), "rot": -0.25},
		"jets":    [Vector2(374, 740), Vector2(606, 740)],
		"rifle_len": 250.0, "flap": 0.15, "tuck": 0.0, "splay": 0.0, "in_hand": true, "head_under": true, "lift": 0.85,
		"top_grip": {"heavy": 0.8},
		"extras": [
			{"p": "tail", "at": Vector2(492, 725), "pv": Vector2(0.501, 0.097), "layer": "back", "kind": "trail", "amt": 0.5},
		],
	},
}

# A LOOK'S OWN JOINTS (2026-12-03): a skin whose fight figure Luna painted at another size or pose than his normal
# one. tools/cut_skin_fight.gd cuts its pieces from her one picture and prints these numbers; "<hero>/<skin>" ->
# the keys that differ from his SETS entry (the rest, like rifle_len and flap, carry over). Its colourways share it
# (painted over the same picture: same polygons, same pivots).
const LOOK_SETS := {
	"rook/neon": {
		"origin": Vector2(515, 487), "len": 765.0,
		"body":    {"at": Vector2(537, 470), "pv": Vector2(0.5, 0.005)},
		"helmet":  {"at": Vector2(500, 310), "pv": Vector2(0.496, 0.492)},
		"flipper": {"at": Vector2(442, 528), "pv": Vector2(0.878, 0.424)},
		"arm":     {"at": Vector2(622, 486), "pv": Vector2(0.13, 0.842), "rot": 0.73, "top_rot": 0.73, "skew": -0.73, "hand": 0.951},
		"leg_l":   {"at": Vector2(482, 662), "pv": Vector2(0.576, 0.13)},
		"leg_r":   {"at": Vector2(616, 662), "pv": Vector2(0.529, 0.13)},
		"jets":    [Vector2(425, 650), Vector2(655, 640)],
		"splay": 0.0,                      # her legs are painted apart already
		"top_scale": 1.2,                  # his top-view weapon was cut against his normal picture (len 637): same size on him
		"head_under": false,               # (rook10) this look's jacket was cut to lie UNDER the hood; only his normal pack lies over the helmet
	},
	# Frost's Neon Runner (tools/cut_skin_fight.gd frost_neon): puffer jacket, headphones, glowing soles
	"frost/neon": {
		"origin": Vector2(525, 365), "len": 710.0,
		"body":    {"at": Vector2(525, 365), "pv": Vector2(0.481, 0.136)},
		"helmet":  {"at": Vector2(510, 250), "pv": Vector2(0.506, 0.532)},
		"flipper": {"at": Vector2(402, 478), "pv": Vector2(0.879, 0.5)},
		"arm":     {"at": Vector2(652, 400), "pv": Vector2(0.187, 0.86), "rot": 0.62, "top_rot": 0.62, "skew": -0.62, "hand": 0.875},
		"leg_l":   {"at": Vector2(470, 600), "pv": Vector2(0.5, 0.077)},
		"leg_r":   {"at": Vector2(612, 592), "pv": Vector2(0.467, 0.101)},
		"jets":    [Vector2(505, 560), Vector2(590, 556)],   # her painted streaks start at the two nozzles
		"splay": 0.0,                      # her legs are painted apart already
		"top_scale": 1.17,                 # his top-view weapon was cut against his normal picture (len 605)
		"flap": 0.2,                       # painted out straight in her picture: sways, does not beat down
	},
	# Sparks's Neon Runner (cut_skin_fight.gd sparks_neon): hoodie hood with the antenna, belly core, one thruster
	"sparks/neon": {
		"origin": Vector2(530, 425), "len": 675.0,
		"body":    {"at": Vector2(530, 425), "pv": Vector2(0.503, 0.032)},
		"helmet":  {"at": Vector2(515, 320), "pv": Vector2(0.528, 0.644)},
		"flipper": {"at": Vector2(405, 445), "pv": Vector2(0.909, 0.254)},
		"arm":     {"at": Vector2(640, 385), "pv": Vector2(0.11, 0.897), "rot": 0.74, "top_rot": 0.74, "skew": -0.74, "hand": 0.909},
		"leg_l":   {"at": Vector2(440, 615), "pv": Vector2(0.717, 0.086)},
		"leg_r":   {"at": Vector2(665, 605), "pv": Vector2(0.252, 0.092)},
		"jets":    [Vector2(555, 660)],
		"splay": 0.0,                      # her legs are painted apart already
		"top_scale": 1.04,                 # his normal picture is len 650
		"extras": [],                      # the antenna is part of the hood here; no hose on the street look
	},
	# Hollow's Neon Runner (cut_skin_fight.gd hollow_neon): hood with the green halo, cape strips in the body
	"hollow/neon": {
		"origin": Vector2(540, 455), "len": 665.0,
		"body":    {"at": Vector2(540, 455), "pv": Vector2(0.451, 0.063)},
		"helmet":  {"at": Vector2(525, 320), "pv": Vector2(0.527, 0.614)},
		"flipper": {"at": Vector2(448, 505), "pv": Vector2(0.913, 0.357)},
		"arm":     {"at": Vector2(655, 445), "pv": Vector2(0.155, 0.875), "rot": 0.46, "top_rot": 0.46, "skew": -0.46, "hand": 0.826},
		"leg_l":   {"at": Vector2(500, 590), "pv": Vector2(0.489, 0.055)},
		"leg_r":   {"at": Vector2(595, 590), "pv": Vector2(0.446, 0.073)},
		"jets":    [],
		"splay": 0.0,                      # her legs are painted apart already
		"top_scale": 1.07,                 # his normal picture is len 620
		"extras": [],                      # the cape strips are painted into the body piece here
	},
	# Nyx's Neon Runner (cut_skin_fight.gd nyx_neon): cat-ear helmet, short cape in the body, the tail swings
	"nyx/neon": {
		"origin": Vector2(510, 515), "len": 810.0,
		"body":    {"at": Vector2(510, 515), "pv": Vector2(0.377, 0.071)},
		"helmet":  {"at": Vector2(450, 330), "pv": Vector2(0.51, 0.535)},
		"flipper": {"at": Vector2(395, 580), "pv": Vector2(0.871, 0.241)},
		"arm":     {"at": Vector2(630, 470), "pv": Vector2(0.206, 0.733), "rot": 0.71, "top_rot": 0.71, "skew": -0.71, "hand": 0.768},
		"leg_l":   {"at": Vector2(460, 700), "pv": Vector2(0.344, 0.056)},
		"leg_r":   {"at": Vector2(610, 690), "pv": Vector2(0.393, 0.054)},
		"jets":    [],                     # no painted jets: her sneakers glow
		"splay": 0.0,                      # her legs are painted apart already
		"top_scale": 1.31,                 # her normal picture is len 620
		"extras": [
			{"p": "tail", "at": Vector2(590, 720), "pv": Vector2(0.126, 0.61), "layer": "back", "kind": "trail", "amt": 0.7},
		],
	},
	# Tundra's Neon Runner (cut_skin_fight.gd tundra_neon): fur-lined hood, ice clusters and pom-pom in the body
	"tundra/neon": {
		"origin": Vector2(520, 375), "len": 810.0,
		"body":    {"at": Vector2(520, 375), "pv": Vector2(0.475, 0.225)},
		"helmet":  {"at": Vector2(515, 260), "pv": Vector2(0.505, 0.565)},
		"flipper": {"at": Vector2(380, 455), "pv": Vector2(0.922, 0.479)},
		"arm":     {"at": Vector2(690, 390), "pv": Vector2(0.193, 0.857), "rot": 0.65, "top_rot": 0.2, "skew": -0.65, "hand": 0.88},   # top_rot: the arm turned up behind the cannon (as painted the claw stuck out beside it)
		"leg_l":   {"at": Vector2(440, 620), "pv": Vector2(0.695, 0.077)},
		"leg_r":   {"at": Vector2(620, 620), "pv": Vector2(0.393, 0.1)},
		"jets":    [Vector2(475, 545), Vector2(600, 545)],   # the two jetpack nozzles
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.13,                 # his normal picture is len 718
	},
	# Patch's Neon Runner (cut_skin_fight.gd gizmo_neon): goggles, rockets in the body, the crane arm held up, tail
	"gizmo/neon": {
		"origin": Vector2(510, 470), "len": 708.0,
		"body":    {"at": Vector2(510, 470), "pv": Vector2(0.517, 0.046)},
		"helmet":  {"at": Vector2(490, 360), "pv": Vector2(0.483, 0.555)},
		"flipper": {"at": Vector2(385, 520), "pv": Vector2(0.913, 0.442)},
		"arm":     {"at": Vector2(650, 470), "pv": Vector2(0.14, 0.929), "rot": 0.75, "top_rot": 0.75, "skew": -0.75, "hand": 0.241},
		"leg_l":   {"at": Vector2(400, 770), "pv": Vector2(0.606, 0.079)},
		"leg_r":   {"at": Vector2(545, 710), "pv": Vector2(0.469, 0.099)},
		"jets":    [Vector2(455, 652), Vector2(545, 652)],   # the two rockets
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.05,                 # his normal picture is len 673
		"extras": [
			{"p": "tail", "at": Vector2(470, 690), "pv": Vector2(0.927, 0.425), "layer": "back", "kind": "trail", "amt": 0.6},
		],
	},
	# Mirage's Neon Runner (cut_skin_fight.gd mirage_neon): hooded fox, big tail extra, green flames in his sneakers
	"mirage/neon": {
		"origin": Vector2(565, 480), "len": 770.0,
		"body":    {"at": Vector2(565, 480), "pv": Vector2(0.405, 0.074)},
		"helmet":  {"at": Vector2(550, 360), "pv": Vector2(0.503, 0.64)},
		"flipper": {"at": Vector2(505, 500), "pv": Vector2(0.921, 0.311)},
		"arm":     {"at": Vector2(640, 470), "pv": Vector2(0.078, 0.869), "rot": 0.84, "top_rot": 0.84, "skew": -0.84, "hand": 1.066},
		"leg_l":   {"at": Vector2(540, 650), "pv": Vector2(0.5, 0.056)},
		"leg_r":   {"at": Vector2(630, 640), "pv": Vector2(0.473, 0.098)},
		"jets":    [Vector2(538, 868), Vector2(612, 838)],   # under his sneakers (boot_jets: each rides its leg)
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.05,                 # his normal picture is len 730
		"extras": [
			{"p": "tail", "at": Vector2(560, 640), "pv": Vector2(0.927, 0.316), "layer": "back", "kind": "trail", "amt": 0.45},
		],
	},
	# Blaze's Neon Runner (cut_skin_fight.gd blaze_neon): flame mane, his own gauntlet arm, thrusters, thin tail
	"blaze/neon": {
		"origin": Vector2(545, 480), "len": 780.0,
		"body":    {"at": Vector2(545, 480), "pv": Vector2(0.553, 0.058)},
		"helmet":  {"at": Vector2(500, 330), "pv": Vector2(0.528, 0.57)},
		"flipper": {"at": Vector2(430, 550), "pv": Vector2(0.916, 0.363)},
		"arm":     {"at": Vector2(660, 470), "pv": Vector2(0.113, 0.916), "rot": 0.54, "top_rot": 0.54, "skew": -0.54, "hand": 0.814},
		"leg_l":   {"at": Vector2(485, 700), "pv": Vector2(0.511, 0.066)},
		"leg_r":   {"at": Vector2(625, 700), "pv": Vector2(0.446, 0.087)},
		"jets":    [Vector2(425, 688), Vector2(680, 680)],   # the two back thrusters
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.06,                 # his normal picture is len 735
		"extras": [
			{"p": "tail", "at": Vector2(552, 690), "pv": Vector2(0.157, 0.046), "layer": "back", "kind": "trail", "amt": 0.6},
		],
	},
	# Inkwell's Neon Runner (cut_skin_fight.gd inkwell_neon): dome with him inside, black suit, claw arms, green thruster
	"inkwell/neon": {
		"origin": Vector2(510, 500), "len": 815.0,
		"body":    {"at": Vector2(510, 500), "pv": Vector2(0.416, 0.014)},
		"helmet":  {"at": Vector2(480, 300), "pv": Vector2(0.496, 0.459)},
		"flipper": {"at": Vector2(395, 580), "pv": Vector2(0.94, 0.533)},
		"arm":     {"at": Vector2(705, 490), "pv": Vector2(0.12, 0.932), "rot": 0.38, "top_rot": 0.38, "skew": -0.38, "hand": 0.863},
		"leg_l":   {"at": Vector2(450, 700), "pv": Vector2(0.479, 0.055)},
		"leg_r":   {"at": Vector2(650, 670), "pv": Vector2(0.39, 0.084)},
		"jets":    [Vector2(550, 725)],
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.27,                 # his normal picture is len 640
		"extras": [],                      # his tentacles are inside the dome here: no swaying tentacles outside
	},
	# Orbit's Neon Runner (cut_skin_fight.gd orbit_neon): hooded owl; arms hidden under the wings (as normal)
	"orbit/neon": {
		"origin": Vector2(560, 560), "len": 605.0,
		"body":    {"at": Vector2(560, 560), "pv": Vector2(0.454, 0.129)},
		"helmet":  {"at": Vector2(520, 450), "pv": Vector2(0.519, 0.555)},
		"flipper": {"at": Vector2(490, 580), "pv": Vector2(0.768, 0.5)},
		"arm":     {"at": Vector2(655, 550), "pv": Vector2(0.5, 0.5), "rot": 0.3, "top_rot": 0.3, "skew": -0.3, "hand": 1.071},   # his normal rifle angle; the patch hides under the wing; the rifle just outside the hood, as on his normal look
		"leg_l":   {"at": Vector2(510, 700), "pv": Vector2(0.658, 0.063)},
		"leg_r":   {"at": Vector2(630, 700), "pv": Vector2(0.391, 0.065)},
		"jets":    [],
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.01,                 # his normal picture is len 597
		"extras": [
			{"p": "wing_l", "at": Vector2(490, 590), "pv": Vector2(0.968, 0.296), "layer": "top", "kind": "wing", "side": -1.0, "amt": 0.8, "rot": 0.3},    # lifted a little, and the right one turned down to it: both spread up like his normal look
			{"p": "wing_r", "at": Vector2(615, 560), "pv": Vector2(0.056, 0.902), "layer": "top", "kind": "wing", "side": 1.0, "amt": 0.8, "rot": 0.75},   # painted raised high (the left out flat): turned down to mirror the left
		],
	},
	# Ember's Neon Runner (cut_skin_fight.gd ember_neon): green-violet head flame, leather jacket, wings and tail
	"ember/neon": {
		"origin": Vector2(510, 470), "len": 640.0,
		"body":    {"at": Vector2(510, 470), "pv": Vector2(0.379, 0.042)},
		"helmet":  {"at": Vector2(490, 400), "pv": Vector2(0.559, 0.745)},
		"flipper": {"at": Vector2(440, 585), "pv": Vector2(0.877, 0.329)},
		"arm":     {"at": Vector2(610, 470), "pv": Vector2(0.278, 0.832), "rot": 0.39, "top_rot": 0.39, "skew": -0.39, "hand": 0.773},
		"leg_l":   {"at": Vector2(445, 665), "pv": Vector2(0.629, 0.125)},
		"leg_r":   {"at": Vector2(590, 665), "pv": Vector2(0.442, 0.115)},
		"jets":    [],
		"splay": 0.0,                      # his legs are painted apart already
		"top_scale": 1.14,                 # his normal picture is len 560
		"extras": [
			{"p": "tail", "at": Vector2(512, 660), "pv": Vector2(0.314, 0.059), "layer": "top", "kind": "trail", "amt": 0.6, "sc": 0.85},
			{"p": "wing_l", "at": Vector2(455, 530), "pv": Vector2(0.952, 0.711), "layer": "top", "kind": "wing", "side": -1.0, "amt": 1.0},
			{"p": "wing_r", "at": Vector2(590, 520), "pv": Vector2(0.049, 0.841), "layer": "top", "kind": "wing", "side": 1.0, "amt": 1.0},
		],
	},
}
static var _kits := {}

# the kit the fight draws a hero with: his SETS entry, or, while he wears a look with its own joints, that look's
static func kit_for(id: String) -> Dictionary:
	var base: Dictionary = SETS[id]
	var d := PilotRig.fight_look_dir
	if d == "" or id != PilotRig.fight_hero or not d.contains("/skins/"):
		return base
	var key := id + "/" + d.get_slice("/skins/", 1).get_slice("/", 0)
	if not LOOK_SETS.has(key):
		return base
	if not _kits.has(key):
		var merged: Dictionary = base.duplicate()
		var own: Dictionary = LOOK_SETS[key]
		for k in own:
			merged[k] = own[k]
		_kits[key] = merged
	return _kits[key]

static var _tex := {}
static var _org := ORIGIN                  # the hero being drawn: his neck and his length on his own whole picture
static var _len := BODY_LEN

static func _use(kit: Dictionary) -> void:
	_org = kit.get("origin", ORIGIN)
	_len = float(kit.get("len", BODY_LEN))

static func apply_from(save: Dictionary) -> void:
	on = bool(save.get("hero_new", true))

static func has(id: String) -> bool:
	return SETS.has(id) and not bool(SETS[id].get("hold", false)) and ResourceLoader.exists("res://heroes/%s/fight/body.png" % id)

static func ready() -> bool:
	return on and has(PilotRig.fight_hero)

static func tex(id: String, piece: String) -> Texture2D:
	var key := id + "/" + piece + "|" + PilotRig.fight_look_dir   # (the look is part of the key: no file check per frame)
	if not _tex.has(key):
		_tex[key] = load(piece_path(id, piece))
	return _tex[key]

# where a piece is: the worn look's own fight/ folder when it has that piece (skins.gd), else his normal one;
# a skin is cut at the same size and angle as his normal pieces, so SETS (pivots) hold for it
static func piece_path(id: String, piece: String) -> String:
	if PilotRig.fight_look_dir != "" and id == PilotRig.fight_hero:
		var sp := PilotRig.fight_look_dir + piece + ".png"
		if ResourceLoader.exists(sp):
			return sp
		var pp := _skin_parent(PilotRig.fight_look_dir) + piece + ".png"   # a colourway (skins/<skin>/<cw>/fight/) without a piece borrows its skin's own (Rook's Arcade / Toxic: the Neon pistol)
		if pp.begins_with("res://") and ResourceLoader.exists(pp):
			return pp
	return "res://heroes/%s/fight/%s.png" % [id, piece]

# a colourway's fight folder -> its skin's fight folder (".../skins/neon/arcade/fight/" -> ".../skins/neon/fight/"); "" when it is no colourway
static func _skin_parent(d: String) -> String:
	if not d.contains("/skins/"):
		return ""
	var rest := d.get_slice("/skins/", 1)   # "neon/arcade/fight/" (a colourway) or "neon/fight/" (the skin itself)
	if rest.get_slice_count("/") < 4:
		return ""
	return d.get_slice("/skins/", 0) + "/skins/" + rest.get_slice("/", 0) + "/fight/"

# whole-picture px of the worn look against the picture a piece was cut on: a borrowed normal flame is drawn
# top_scale bigger on a look painted bigger (the same correction as the borrowed weapon), once per look
static var _flame_k := {}
static func _flame_scale(id: String, kit: Dictionary) -> float:
	var key := id + "|" + PilotRig.fight_look_dir
	if not _flame_k.has(key):
		var own: bool = PilotRig.fight_look_dir == "" or id != PilotRig.fight_hero or not piece_path(id, "flame").begins_with("res://heroes/%s/fight/" % id)
		_flame_k[key] = 1.0 if own else float(kit.get("top_scale", 1.0))
	return _flame_k[key]

# load every picture before the first draw (a texture first loaded inside _draw shows white)
static func warm(id: String) -> void:
	if has(id):
		for p in ["body", "helmet", "flipper", "arm", "leg_l", "leg_r"]:
			if p in ["body", "helmet", "arm"] or kit_for(id).has(p):   # (Arc has no legs and no left arm, Solstice no left arm)
				tex(id, p)
		if not (kit_for(id).get("jets", []) as Array).is_empty():
			tex(id, "flame")
		for ex in kit_for(id).get("extras", []):
			tex(id, String(ex.p))
		_top()

# A hero s EXTRA pieces (kit "extras"): what makes him fly his own way (Rudy 2026-11-12).
#   {"p": piece, "at": pivot on the whole picture, "pv": pivot in the piece, "layer", "kind", "amt", "side"}
#   layer: "under" = under everything (a long cloak), "back" = over the legs and under the body (a cape, cloak tatters, a tail),
#          "top"  = over the body and under the head (wings, a hose), "head" = rides the head (an antenna)
#   kind:  "trail" = hangs and swings behind a sideways move, stretches in a climb
#          "wing"  = beats (side -1 left, 1 right), sweeps back in a climb, flings wide on the ability
#          "fixed" = only follows what it sits on
#          "sway"  = a slow sway of its own (tentacles), calm whatever he does
static func _draw_extras(c: CanvasItem, s: State, kit: Dictionary, base: Transform2D, layer: String, col: Color, head_at: Vector2 = Vector2.ZERO) -> void:
	var reach := maxf(s.trail, 0.0)
	var tuck := maxf(-s.trail, 0.0)
	var casting := sin(clampf(s.cast, 0.0, 1.0) * PI)
	var n := 0
	for ex in kit.get("extras", []):
		n += 1
		if String(ex.layer) != layer:
			continue
		var amt := float(ex.get("amt", 1.0))
		var rot := 0.0
		var scl := Vector2.ONE
		match String(ex.kind):
			"trail":
				rot = (s.leg[n % 2] * 0.8 + sin(s.t * 2.1 + n * 1.7) * 0.06 * (1.0 - s.speed)) * amt
				scl = Vector2(1.0 + 0.1 * tuck * amt, 1.0 + (0.14 * reach - 0.12 * tuck) * amt)
			"wing":
				var side := float(ex.get("side", 1.0))
				var beat := sin(s.flap * 0.9)
				rot = side * amt * ((0.1 + 0.16 * s.speed) * beat + 0.3 * reach - 0.12 * tuck - 0.45 * casting) - s.lean * 0.08
				scl = Vector2(1.0 - 0.12 * amt * (0.5 + 0.5 * cos(s.flap * 0.9)) * (0.5 + 0.5 * s.speed), 1.0)
			"sway":   # a tentacle: a slow sway, each on its own beat, and only a little give when he moves
				rot = (sin(s.t * 0.9 + n * 1.9) * 0.07 + sin(s.t * 0.37 + n * 0.8) * 0.04 + s.leg[n % 2] * 0.18) * amt
				scl = Vector2.ONE * (1.0 + 0.015 * sin(s.t * 0.7 + n * 2.3) * amt)
		scl *= float(ex.get("sc", 1.0))
		rot += float(ex.get("rot", 0.0))   # (a piece painted at another angle than it has on the whole picture)
		var m: Transform2D
		if String(ex.get("on", "")) == "gun":   # hangs from the back end of the weapon in his right hand, wherever the pose has put it
			var rf := _rifle(s, kit, s.aim, s.kick)
			m = base * Transform2D(rot, scl, 0.0, (rf[0] as Transform2D) * ((Vector2(0.5, float(ex.get("grip", 0.95))) - (rf[2] as Vector2)) * (rf[4] as Vector2)))
		elif layer == "head":
			m = base * Transform2D(rot, scl, 0.0, (ex.at as Vector2) - head_at)
		else:
			m = base * _local(ex.at, rot, scl)
		var pc := col
		if ex.has("lift"):   # (a piece that takes more light than the rest of him: Arc's coils)
			var lp := float(ex.lift)
			pc = Color(col.r * lp, col.g * lp, col.b * lp, col.a)
		_put(c, m, tex(PilotRig.fight_hero, String(ex.p)), ex.pv, pc)

class State:
	var t := 0.0
	var prev := Vector2.INF
	var vel := Vector2.ZERO        # smoothed, screen px a second
	var lean := 0.0                # -1..1, on a spring: tips into the drag, overshoots, settles
	var lean_v := 0.0
	var leg := [0.0, 0.0]          # each leg swings behind the sideways motion on its own spring
	var leg_v := [0.0, 0.0]
	var trail := 0.0               # + = flying forward (legs stretch out behind), - = backing up (legs tuck and splay)
	var trail_v := 0.0
	var flap := 0.0                # flipper stroke phase
	var speed := 0.0               # 0..1
	var head := 0.0                # head turn toward the nearest bug
	var head_v := 0.0
	var kick := 0.0                # the weapon's recoil, whole-picture px
	var kick_v := 0.0
	var kick2 := 0.0               # the LEFT weapon, when he carries two
	var kick2_v := 0.0
	var hand := 0                  # two pistols: whose turn it is (0 right, 1 left)
	var shot := 0                  # two pistols: the one that fired last (its flash, cones and beam start there)
	var nod := 0.0                 # the head follows a kick a beat late
	var nod_v := 0.0
	var aim := 0.0                 # the weapon's angle off straight up
	var flinch := 0.0              # 1 on a hit, runs out in a third of a second
	var flinch_dir := 1.0
	var cast := 0.0                # 1 when the ability fires
	var look := Vector2.INF        # a point to look at (the nearest bug), or INF

	func update(delta: float, at: Vector2, aim_angle: float) -> void:
		var dt := minf(delta, 0.05)
		t += delta
		if prev == Vector2.INF or dt <= 0.0:
			prev = at
		var raw := (at - prev) / maxf(dt, 0.001)
		prev = at
		if raw.length() > 2400.0:     # a jump (stage start, the fly-off): not motion
			raw = Vector2.ZERO
		vel = vel.lerp(raw, 1.0 - exp(-dt * 14.0))
		var nx := clampf(vel.x / 260.0, -1.0, 1.0)
		var ny := clampf(vel.y / 240.0, -1.0, 1.0)
		speed = lerpf(speed, clampf(vel.length() / 300.0, 0.0, 1.0), 1.0 - exp(-dt * 8.0))
		lean_v += ((nx - lean) * 110.0 - lean_v * 9.0) * dt
		lean = clampf(lean + lean_v * dt, -1.4, 1.4)
		# the legs: looser than the body, and not quite alike, so they trail and overshoot
		for i in 2:
			var stiff := 42.0 if i == 0 else 52.0
			leg_v[i] += ((nx * 0.62 - leg[i]) * stiff - leg_v[i] * 5.2) * dt
			leg[i] = clampf(leg[i] + leg_v[i] * dt, -1.1, 1.1)
		trail_v += ((-ny - trail) * 60.0 - trail_v * 7.0) * dt
		trail = clampf(trail + trail_v * dt, -1.2, 1.2)
		flap += dt * (3.2 + 9.0 * speed)
		aim = lerp_angle(aim, clampf(wrapf(aim_angle + PI / 2.0, -PI, PI), -1.3, 1.3), 1.0 - exp(-dt * 16.0))
		var want := aim * 0.5
		if look != Vector2.INF:
			var d := look - at
			if d.y < -20.0:
				want = clampf(atan2(d.x, -d.y), -0.55, 0.55)
		head_v += ((want - head) * 70.0 - head_v * 11.0) * dt
		head += head_v * dt
		kick_v += (-kick * 620.0 - kick_v * 30.0) * dt
		kick = clampf(kick + kick_v * dt, -30.0, 130.0)
		kick2_v += (-kick2 * 620.0 - kick2_v * 30.0) * dt
		kick2 = clampf(kick2 + kick2_v * dt, -30.0, 130.0)
		nod_v += (((kick + kick2) * 0.3 - nod) * 300.0 - nod_v * 16.0) * dt
		nod += nod_v * dt
		flinch = maxf(flinch - delta * 3.0, 0.0)
		cast = maxf(cast - delta * 1.3, 0.0)

	# power 1 = a normal shot; a heavy weapon or a charged shot passes more
	func fire(power: float = 1.0) -> void:
		var cls := HeroFight.wclass()
		var v := 1500.0 * clampf(power * float(HeroFight.KICK.get(cls, 1.0)), 0.3, 3.2)
		if cls == "twin" and hand == 1:
			kick2_v += v
		else:
			kick_v += v
		shot = hand if cls == "twin" else 0
		hand = (1 - hand) if cls == "twin" else 0

	func hit() -> void:
		flinch = 1.0
		flinch_dir = -flinch_dir

	func do_cast() -> void:
		cast = 1.0

# ------------------------------------------------------------------ weapon classes
# How he CARRIES the weapon follows its class (GearData.weapon_class, Rudy 2026-11-12):
#   sidearm  a pistol in the right mitten, a light kick
#   twin     a pistol in EACH mitten: the right arm mirrored to the left in place of the flipper;
#            the two fire and kick in turn
#   main     a rifle in the right mitten (his own weapon from Luna)
#   heavy    a launcher carried on the shoulder, the hardest kick, and it shoves him back
const KICK := {"sidearm": 0.8, "twin": 0.7, "main": 1.0, "heavy": 1.6}
const SHOVE := {"sidearm": 0.2, "twin": 0.2, "main": 0.28, "heavy": 0.45}
const MIRROR := Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(-6, 0))   # left <-> right about his middle
const TOP_GRIP := {"sidearm": 0.78, "twin": 0.78, "main": 0.62, "heavy": 0.55}   # where the mitten sits on a top-view weapon (share of its length from the muzzle)
# a held picture painted muzzle-DOWN (the cannon): turned over here, with its real grip and muzzle
const HELD_FIX := {"void_weapon": {"grip": Vector2(0.45, 0.5), "muzzle": Vector2(0.42, 0.9)}}

# a weapon painted from ABOVE for this hero, one per class (heroes/<id>/fight/top_<class>.png): carried close,
# tucked under the arm, partly under the helmet, instead of the side-view picture held out
static func _top() -> Texture2D:
	var cls := wclass()
	var key := "%s/top_%s|%s" % [PilotRig.fight_hero, cls, PilotRig.fight_look_dir]
	if not _tex.has(key):
		var path := piece_path(PilotRig.fight_hero, "top_" + ("sidearm" if cls == "twin" else cls))   # two pistols = his pistol twice (a skin may paint its own)
		_tex[key] = load(path) if ResourceLoader.exists(path) else null
	return _tex[key]

static func wclass() -> String:
	return GearData.weapon_class(PilotRig.held) if PilotRig.held != "" else "main"

# ------------------------------------------------------------------ the pose

static func _k(height: float) -> float:
	return height * SIZE / _len

# the whole figure: where he is, his lean, the jolt of a hit, the pop of the ability
static func _root(s: State, pos: Vector2, height: float) -> Transform2D:
	var k := _k(height)
	var jolt := sin(s.flinch * PI) * 0.22 * s.flinch_dir
	var pop := 1.0 + 0.1 * sin(clampf(s.cast, 0.0, 1.0) * PI) - 0.08 * sin(s.flinch * PI)
	var squash := Vector2(1.0 - 0.05 * absf(s.lean), 1.0) * pop
	var back := Vector2(0, (s.kick + s.kick2) * float(SHOVE.get(wclass(), 0.28)) * k)
	return Transform2D(s.lean * 0.15 + jolt, squash * k, 0.0, pos + back)

static func _local(at: Vector2, rot: float, scl: Vector2 = Vector2.ONE) -> Transform2D:
	return Transform2D(rot, scl, 0.0, at - _org)

static func _put(c: CanvasItem, m: Transform2D, tx: Texture2D, pv: Vector2, col: Color) -> void:
	var size := Vector2(tx.get_size()) * 2.0     # the pieces are saved at half the whole picture
	c.draw_set_transform_matrix(m)
	c.draw_texture_rect(tx, Rect2(-pv * size, size), false, col)

static func _arm_rot(s: State, kit: Dictionary, aim: float) -> float:
	return (float(kit.arm.get("top_rot", 0.33)) if _top() != null else float(kit.arm.rot)) + aim * 0.45 - 0.5 * sin(clampf(s.cast, 0.0, 1.0) * PI)

# the weapon in a mitten, for the RIGHT hand (the left is this, mirrored, with the aim turned round):
# [transform inside the figure, texture, grip (0..1), muzzle (0..1), drawn size]
static func _rifle(s: State, kit: Dictionary, aim: float, kick: float) -> Array:
	var tx: Texture2D
	var grip := Vector2(0.62, 0.6)
	var muz := Vector2(0.42, 0.0)
	if PilotRig.held != "" and PilotRig._tex.has("held"):
		tx = PilotRig._tex["held"]
		grip = PilotRig.PARTS["held"].pv
		muz = PilotRig.PARTS["held"].muzzle
	else:
		var key := PilotRig.fight_hero + "/weapon"
		if not _tex.has(key):
			var wp := "res://heroes/%s/weapon.png" % PilotRig.fight_hero   # not every hero has a side-view weapon picture
			_tex[key] = load(wp) if ResourceLoader.exists(wp) else null
		tx = _tex[key]
	var top := _top()
	if top != null:
		tx = top
		var tg: Variant = (kit.get("top_grip", {}) as Dictionary).get(wclass(), TOP_GRIP.get(wclass(), 0.45))
		if tg is Vector2:   # a weapon painted at a slant (Prism's crystal rifle): its own grip and muzzle points, not on the middle line
			grip = tg as Vector2
			muz = kit.get("top_muzzle", Vector2(0.5, 0.0)) as Vector2
		else:
			grip = Vector2(0.5, float(tg))
			muz = Vector2(0.5, 0.0)
	var turn_over := top == null and HELD_FIX.has(PilotRig.held)
	if turn_over:
		grip = HELD_FIX[PilotRig.held].grip
		muz = HELD_FIX[PilotRig.held].muzzle
	var heavy := wclass() == "heavy"
	# a weapon is sized to HIM (Rudy, dev271: the pistol was half his size): a pistol short, a rifle longer
	var sc := float(kit.rifle_len) * (1.12 if heavy else 1.0) * float(PilotRig.HELD_LEN.get(PilotRig.held, 760.0)) / 760.0 / tx.get_height()
	var size := Vector2(tx.get_size()) * sc
	if top != null:
		size = Vector2(tx.get_size()) * 2.0 * float(kit.get("top_scale", 1.0))   # cut at half the whole picture, like his pieces (a look painted bigger scales it: LOOK_SETS)
	var arm: Dictionary = kit.arm
	var arm_len := float(arm.hand) * tex(PilotRig.fight_hero, "arm").get_height() * 2.0
	var hand: Vector2 = arm.at + Vector2(0, -arm_len).rotated(_arm_rot(s, kit, aim)) + Vector2(0, kick * 0.45)
	if heavy and not bool(kit.get("in_hand", false)):   # on the shoulder: it rides the pad, the mitten only steadies it (in_hand: held up in the raised hand, Cinder's mortar)
		hand = arm.at + Vector2(26, -74) + Vector2(0, kick * 0.2)
	var rot := aim * 0.7
	var at := hand + Vector2(0, kick * (0.8 if heavy else 0.55)).rotated(rot)
	return [_local(at, rot, Vector2(1, -1) if turn_over else Vector2.ONE), tx, grip, muz, size]

# one leg (0 left, 1 right) inside the figure: it swings behind a sideways move, stretches out behind a climb,
# tucks and splays when he backs up; a slow paddle when he hangs still
static func _leg(s: State, kit: Dictionary, i: int) -> Transform2D:
	var p: Dictionary = kit["leg_l" if i == 0 else "leg_r"]
	var side := -1.0 if i == 0 else 1.0
	var tuck := maxf(-s.trail, 0.0)
	var reach := maxf(s.trail, 0.0)
	var casting := sin(clampf(s.cast, 0.0, 1.0) * PI)
	var paddle := sin(s.t * 2.6 + i * PI) * 0.07 * (1.0 - s.speed)
	var rot: float = s.leg[i] + paddle - side * float(kit.get("splay", 0.0)) * (1.0 - 0.6 * reach) - side * (0.34 * tuck + 0.3 * casting) + side * 0.05 * reach + float(p.get("rot", 0.0))   # (rot: a leg painted straight that hangs at a slant on the whole picture)
	var ln := 1.0 + 0.16 * reach - 0.2 * tuck
	return _local(p.at + Vector2(0, 14.0 * reach - 6.0 * tuck), rot, Vector2(1.0, ln))

static func _draw_rifle(c: CanvasItem, m: Transform2D, rf: Array, col: Color) -> void:
	var rsize: Vector2 = rf[4]
	c.draw_set_transform_matrix(m * (rf[0] as Transform2D))
	c.draw_texture_rect(rf[1], Rect2(-(rf[2] as Vector2) * rsize, rsize), false, col)

static func draw(c: CanvasItem, s: State, pos: Vector2, height: float, alpha: float = 1.0, lift: Color = PilotRig.LIFT) -> void:
	var id := PilotRig.fight_hero
	var kit: Dictionary = kit_for(id)
	_use(kit)
	var root := _root(s, pos, height)
	var cls := wclass()
	var flash := 1.0 + 1.1 * s.flinch
	var lf := flash * float(kit.get("lift", 1.0))   # a white hero takes less of the lift every hero gets, or his fur burns out
	var col := Color(lift.r * lf, lift.g * lf, lift.b * lf, lift.a * alpha)
	var tuck := maxf(-s.trail, 0.0)             # backing up
	var reach := maxf(s.trail, 0.0)             # flying forward
	var casting := sin(clampf(s.cast, 0.0, 1.0) * PI)
	_draw_extras(c, s, kit, root, "under", col)
	# the legs, under everything: they swing behind a sideways move, stretch out behind a climb,
	# tuck and splay when he backs up; a slow paddle when he hangs still
	if kit.has("leg_l"):   # (a hero with no legs, Arc the eel: his tail and coils do their work)
		for i in 2:
			_put(c, root * _leg(s, kit, i), tex(id, "leg_l" if i == 0 else "leg_r"), kit["leg_l" if i == 0 else "leg_r"].pv, col)
	_draw_extras(c, s, kit, root, "back", col)
	var arm: Dictionary = kit.arm
	if cls == "twin" and not bool(kit.get("left_own", false)):   # (left_own: he keeps his own left arm and fires from it)
		# two pistols: the left arm is the right one mirrored, with its own weapon and its own kick
		var lm := root * MIRROR
		_draw_rifle(c, lm, _rifle(s, kit, -s.aim, s.kick2), col)
		_put(c, lm * _local(arm.at + Vector2(0, s.kick2 * 0.45), _arm_rot(s, kit, -s.aim) + float(arm.get("skew", 0.0))), tex(id, "arm"), arm.pv, col)
	elif kit.has("flipper"):   # (no left arm shows on Arc's and Solstice's whole pictures: none is drawn)
		# the flipper: it strokes as he flies (faster with speed), sweeps back in a climb or when he
		# moves toward its own side, and flings forward on the ability
		var fl: Dictionary = kit.flipper
		var amt := float(kit.flap)
		var stroke := sin(s.flap)
		var f_rot := float(fl.get("rot", 0.0)) + amt * (0.1 + 0.2 * s.speed) * stroke - 0.45 * reach - 0.4 * maxf(-s.lean, 0.0) + 0.2 * tuck + 0.85 * casting - (float(kit.get("tuck", 0.7)) if _top() != null else 0.0) * (1.0 - s.speed) * (1.0 - casting)   # tucked back along his side while he hangs still with a rifle under the other arm
		var f_len := 1.0 - 0.14 * amt * (0.5 + 0.5 * cos(s.flap)) * (0.4 + 0.6 * s.speed)
		_put(c, root * _local(fl.at + Vector2(0, s.kick2 * 0.45), f_rot, Vector2(f_len, 1.0)), tex(id, "flipper"), fl.pv, col)
	# the weapon, then the arm over its grip (a heavy one rides the shoulder, over the body)
	var rf := _rifle(s, kit, s.aim, s.kick)
	var shoulder := cls == "heavy" and not bool(kit.get("in_hand", false))
	if not shoulder:
		_draw_rifle(c, root, rf, col)
	_put(c, root * _local(arm.at + Vector2(0, s.kick * 0.45), _arm_rot(s, kit, s.aim) + float(arm.get("skew", 0.0))), tex(id, "arm"), arm.pv, col)   # skew: an arm PAINTED at an angle is turned back by it; his hand is still found with rot / top_rot
	# the body with his pack, then the helmet: the head turns to the nearest bug, leads into a
	# lean, and nods back a beat after each shot
	var hm: Dictionary = kit.helmet
	var h_at: Vector2 = hm.at + Vector2(s.lean * 9.0 + s.head * 10.0, s.nod - 8.0 * casting - 10.0 * sin(s.flinch * PI))
	var h_m := root * _local(h_at, s.head * 0.8 - s.lean * 0.1 + s.flinch * 0.2 * s.flinch_dir)
	var breath := 1.0 + float(kit.get("breath", 0.0)) * sin(s.t * 1.7)   # (a mane of flame breathes a little; nothing is drawn over it)
	var under := bool(kit.get("head_under", false))   # head_under: the head peeks out from UNDER the body (Berg's shell)
	if under:
		_draw_extras(c, s, kit, h_m, "head", col, hm.at)
		_put(c, h_m * Transform2D(0.0, Vector2(breath, breath), 0.0, Vector2.ZERO), tex(id, "helmet"), hm.pv, col)
	_put(c, root * _local(kit.body.at, 0.0), tex(id, "body"), kit.body.pv, col)
	if shoulder:
		_draw_rifle(c, root, rf, col)
	_draw_extras(c, s, kit, root, "top", col)
	if not under:
		_draw_extras(c, s, kit, h_m, "head", col, hm.at)
		_put(c, h_m * Transform2D(0.0, Vector2(breath, breath), 0.0, Vector2.ZERO), tex(id, "helmet"), hm.pv, col)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# A HERO'S OWN LIGHT (kit "aura"; only Arc has one), so a dark hero is found at a glance on the dark sky. Two parts,
# both drawn as light (added) BEHIND the figure:
#   draw_aura: a faint wide glow of his colour round his body (it says "here he is" from across the screen);
#   draw_edge: his own silhouette in a pale electric colour, spread a couple of pixels all round, so only a thin
#              band of light shows past his edges: it hugs HIS shape (coils, helmet, cannon), never a disc or a
#              bubble, so it cannot read as a power-up or a bolt.
# Both share a gentle irregular flicker (a living current); with "Remove animations" a steady light.
#   {"at": whole-picture point, "r": radius x his drawn height, "col", "a", "edge", "edge_a", "edge_d": px at 60 px tall}
static func aura_of() -> Dictionary:
	return kit_for(PilotRig.fight_hero).get("aura", {})

static func _aura_flicker(s: State) -> float:
	var mo := UIKit.mo()
	if mo != null and mo.reduced:
		return 0.9
	var crack := pow(maxf(sin(s.t * 2.3) * sin(s.t * 3.7 + 1.1), 0.0), 4.0)   # now and then a brighter crackle
	return 0.84 + 0.07 * sin(s.t * 1.6) + 0.05 * sin(s.t * 11.0) + 0.3 * crack

static func draw_aura(c: CanvasItem, s: State, pos: Vector2, height: float, alpha: float = 1.0) -> void:
	var au := aura_of()
	if au.is_empty():
		return
	var kit: Dictionary = kit_for(PilotRig.fight_hero)
	_use(kit)
	var at: Vector2 = _root(s, pos, height) * ((au.at as Vector2) - _org)
	Backdrop.soft_glow(c, at, height * float(au.r), Color(au.col as Color, float(au.a) * _aura_flicker(s) * alpha))

# the silhouette shader for draw_edge: his outline in one colour, added as light
const EDGE_SHADER := "shader_type canvas_item;
render_mode blend_add;
uniform vec4 col : source_color;
void fragment() { COLOR = vec4(col.rgb, texture(TEXTURE, UV).a * col.a * COLOR.a); }"
static func edge_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = EDGE_SHADER
	return m

# c must carry edge_material(): his figure eight times, nudged a little each way, in the edge colour
static func draw_edge(c: CanvasItem, s: State, pos: Vector2, height: float, alpha: float = 1.0) -> void:
	var au := aura_of()
	if au.is_empty() or not (c.material is ShaderMaterial):
		return
	(c.material as ShaderMaterial).set_shader_parameter("col", Color(au.edge as Color, float(au.edge_a) * _aura_flicker(s) * alpha))
	var d := maxf(1.0, float(au.get("edge_d", 2.0)) * height / 60.0)
	for k in 8:
		draw(c, s, pos + Vector2.from_angle(TAU * k / 8.0) * d, height, 1.0, Color(1, 1, 1))

# the outline colour of the hero being drawn (PilotRigView's rim): his kit's "rim" (Arc: electric), else the shared one
static func rim_of() -> Color:
	return kit_for(PilotRig.fight_hero).get("rim", PilotRig.RIM)

# the colour of a painted flame (its lit pixels, the bright ones counting most), worked out once a picture
static var _flame_cols := {}
static func _flame_col(tx: Texture2D) -> Color:
	if not _flame_cols.has(tx):
		var img := tx.get_image()
		var sum := Vector3.ZERO
		if img != null:
			if img.is_compressed():
				img.decompress()
			for y in range(0, img.get_height(), 2):
				for x in range(0, img.get_width(), 2):
					var p := img.get_pixel(x, y)
					var w := maxf(p.r, maxf(p.g, p.b)) * p.a
					sum += Vector3(p.r, p.g, p.b) * w * w
		var top := maxf(sum.x, maxf(sum.y, sum.z))
		_flame_cols[tx] = Color(sum.x / top, sum.y / top, sum.z / top) if top > 0.0 else Color(0.6, 0.85, 1.0)
	return _flame_cols[tx]

# the two jets, drawn as light over him: longer when he climbs, short when he backs up, flickering,
# and trailing a little behind a sideways move
static func draw_flames(c: CanvasItem, s: State, pos: Vector2, height: float, alpha: float = 1.0) -> void:
	var id := PilotRig.fight_hero
	var kit: Dictionary = kit_for(id)
	_use(kit)
	if (kit.get("jets", []) as Array).is_empty():   # a hero who drifts or flies on wings has no jets
		return
	var root := _root(s, pos, height)
	var tx := tex(id, "flame")
	var fk := _flame_scale(id, kit)
	for i in (kit.jets as Array).size():
		var flick := 0.86 + 0.14 * sin(s.t * 31.0 + i * 2.1) + 0.06 * sin(s.t * 53.0 + i)
		var ln := (0.5 + 0.55 * maxf(s.trail, 0.0) - 0.25 * maxf(-s.trail, 0.0) + 0.25 * s.speed + 0.5 * sin(clampf(s.cast, 0.0, 1.0) * PI)) * flick
		var size := Vector2(tx.get_width() * 1.5, tx.get_height() * 2.0 * ln) * fk
		if bool(kit.get("boot_jets", false)) and i < 2:   # jets in his boots: each flame rides its own leg
			c.draw_set_transform_matrix(root * _leg(s, kit, i) * Transform2D(0.0, (kit.jets[i] as Vector2) - (kit["leg_l" if i == 0 else "leg_r"].at as Vector2)))
		else:
			c.draw_set_transform_matrix(root * _local(kit.jets[i], s.leg[i] * 0.5))
		c.draw_texture_rect(tx, Rect2(-size.x * 0.5, -size.y * 0.04, size.x, size.y), false, Color(1, 1, 1, alpha * (0.75 + 0.25 * flick)))
		# (rook10) a small pool of the flame's OWN colour at the nozzle, brighter the harder it burns: at 60 px a jet a
		# few pixels wide was lost against his lit edge; with it the jet reads as fire (no new picture: her flame's light)
		Backdrop.soft_glow(c, Vector2(0, size.y * 0.2), clampf(size.x * 0.85, 34.0, 58.0), Color(_flame_col(tx), alpha * minf(0.22 + 0.32 * ln, 0.7)))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# where his bolts start: the tip of the weapon, wherever the pose has put it (with two pistols,
# the one whose turn it is; which = 0 / 1 asks for that gun, e.g. s.shot = the one that just fired)
static func muzzle(s: State, pos: Vector2, height: float, which: int = -1) -> Vector2:
	var kit: Dictionary = kit_for(PilotRig.fight_hero)
	_use(kit)
	var left := wclass() == "twin" and (s.hand if which < 0 else which) == 1
	var rf := _rifle(s, kit, -s.aim if left else s.aim, s.kick2 if left else s.kick)
	var rsize: Vector2 = rf[4]
	var m := _root(s, pos, height)
	if left and bool(kit.get("left_own", false)):   # his own left arm fires (Blaze s gauntlet): from its claws
		var fl: Dictionary = kit.flipper
		return m * ((fl.at as Vector2) + Vector2(-float((fl.pv as Vector2).x) * tex(PilotRig.fight_hero, "flipper").get_width() * 2.0, s.kick2 * 0.45) - _org)
	if left:
		m = m * MIRROR
	return m * ((rf[0] as Transform2D) * (((rf[3] as Vector2) - (rf[2] as Vector2)) * rsize))
