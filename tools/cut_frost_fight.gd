extends "res://tools/cut_ui_art.gd"
# Cuts Luna's FIGHT pieces of a hero (art_src/heroes/<id>/fight/, LUNA-BRIEF-frost-fight-pieces.md:
# the hero seen from straight above, in rigid pieces) into heroes/<id>/fight/<piece>.png, keyed
# off black. Every piece is brought to the size it has on frostfight_whole (FIT, measured against
# the whole picture) and then saved at HALF of the 1024 art, so HeroFight draws them all at ONE scale.
# Run: godot --headless --path . --script res://tools/cut_frost_fight.gd   (then --import)

const HALF := 0.5
# piece -> [source file (without the hero prefix), fit to the whole, mirror]
const SETS := {
	"frost": {
		"prefix": "frostfight_",
		"pieces": {
			"body":    ["body", 1.19, false],
			"helmet":  ["helmet", 1.03, false],
			"flipper": ["flipper_l_v2", 1.4, false],     # the smooth one; the first has fin grooves
			"arm":     ["arm_r", 0.95, false],
			"leg_r":   ["leg_r", 0.95, false],
			"leg_l":   ["leg_r", 0.95, true],            # leg_l came with a flat cap on top: the right one mirrored
			"flame":   ["flame", 1.0, false],
			# his weapons seen from above, one per CLASS (HeroFight._top): carried close, tucked under the arm
			"top_main":    ["top_streamer", 1.0, false],     # the ice stream gun (2026-11-14); before it: ["rifle", 0.81]
			"top_sidearm": ["top_pistol", 1.0, false],
			"top_heavy":   ["top_launcher", 1.0, false],
			"whole":   ["whole", 1.0, false],
		},
	},
	# Rook (2026-11-17): Luna s second round of pieces; his left arm plays the part of the flipper
	"rook": {
		"prefix": "rookfight_",               # the round seen from behind (2026-11-17); painted at the whole s size
		"pieces": {
			# (rook10, 2026-12-10: body.png and flame.png now come from her WHOLE picture, tools/cut_fight_whole.gd. Her
			#  separate body piece was a squat collar-and-small-pack, her flame a sliver: ["body", 1.07], ["flame", 1.6])
			"helmet":  ["helmet", 1.04, false],
			"flipper": ["arm_l", 1.05, false],
			"arm":     ["arm_r", 0.95, false],
			"leg_l":   ["leg_l", 1.0, false],
			"leg_r":   ["leg_l", 1.0, true],              # leg_l shows the sole, as on the whole; leg_r came from another angle
			"top_main": ["top_rifle", 2.2, false],           # the top-view weapons came at 498 px = half size
			"top_sidearm": ["top_pistol", 2.0, false],
			"top_heavy": ["top_launcher_mouth", 2.0, false],
			"whole":   ["whole", 1.0, false],
		},
	},
	"sparks": {
		"prefix": "sparksfight_",
		"pieces": {
			"body": ["body", 1.03, false],
			"helmet": ["head", 1.1, false],
			"flipper": ["arm_l", 1.2, false],
			"arm": ["arm_r", 1.15, false],
			"leg_l": ["leg_l", 1.05, false],
			"leg_r": ["leg_l", 1.05, true],
			# (rook10: flame.png comes from her whole picture, tools/cut_fight_whole.gd; her flame piece was a sliver: ["flame", 1.5])
			"top_main": ["top_rifle", 2.0, false],
			"top_sidearm": ["top_pistol", 2.0, false],
			"top_heavy": ["top_launcher_mouth", 2.0, false],
			"hose": ["hose", 1.1, false],
			"antenna": ["antenna", 1.0, false],
			"whole": ["whole", 1.0, false],
		},
	},
	"hollow": {
		"prefix": "hollowfight_",
		"pieces": {
			"body": ["body", 1.0, false],
			"helmet": ["head", 1.03, false],
			"flipper": ["arm_l", 1.0, false],
			"arm": ["arm_r", 0.9, false],
			"leg_l": ["leg_l", 0.95, false],
			"leg_r": ["leg_r", 0.95, false],
			"top_main": ["top_rifle", 2.0, false],
			"top_sidearm": ["top_pistol", 2.0, false],
			"top_heavy": ["top_launcher_mouth", 2.0, false],
			"tatters": ["tatters_round1", 1.6, false],
			"whole": ["whole", 1.0, false],
		},
	},
	"nyx": {
		"prefix": "nyxfight_",
		"pieces": {
			"body": ["body", 0.97, false],
			"helmet": ["head", 1.0, false],
			"flipper": ["arm_l", 1.15, false],
			"arm": ["arm_r", 0.9, false],
			"leg_l": ["leg_l", 1.0, false],
			"leg_r": ["leg_r", 1.0, false],
			# (rook10: flame.png comes from her whole picture, tools/cut_fight_whole.gd; her flame piece was a sliver: ["flame", 2.0])
			"top_main": ["top_rifle", 2.0, false],
			"top_sidearm": ["top_pistol", 2.0, false],
			"top_heavy": ["top_launcher_mouth", 2.0, false],
			"cape": ["cape", 1.05, false],
			"tail": ["tail", 1.0, false],
			"whole": ["whole", 1.0, false],
		},
	},
	"ember": {
		"prefix": "emberfight_",
		"pieces": {
			"body": ["body", 1.0, false],
			"helmet": ["head", 1.0, false],
			"flipper": ["arm_l", 1.05, false],
			"arm": ["arm_r", 0.85, false],
			"leg_l": ["leg_l", 1.0, false],
			"leg_r": ["leg_r", 1.0, false],
			"top_main": ["top_rifle", 2.0, false],
			"top_sidearm": ["top_pistol", 2.0, false],
			"top_heavy": ["top_launcher_mouth", 2.0, false],
			"wing_l": ["wing_l", 1.15, false],
			"wing_r": ["wing_r", 1.03, false],
			"tail": ["tail", 1.15, false],
			"whole": ["whole", 1.0, false],
		},
	},
	# THE SIX NEW HEROES (2026-11-30): Luna s pieces came SMALLER than on the whole pictures (her tool centres a
	# small piece in its own 1024 picture), so each fit is that piece s size on the whole over its size as delivered.
	# The head is the "helmet", the left arm the "flipper", the right arm the "arm", as for the first six.
	"tundra": {
		"prefix": "tundrafight_", "key": [20.0, 60.0],
		"pieces": {
			"body": ["body", 1.15, false],
			"helmet": ["head", 1.14, false],
			"flipper": ["arm_l", 1.1, false],
			"arm": ["arm_r", 1.05, false],
			"leg_l": ["leg_l", 1.14, false],
			"leg_r": ["leg_r", 1.14, false],
			"flame": ["flame", 1.0, false],
			"top_heavy": ["top_weapon", 0.7, false],
		},
	},
	"orbit": {
		"prefix": "orbitfight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 1.0, false],
			"helmet": ["head", 1.0, false],
			"flipper": ["arm_l", 1.0, false],
			"arm": ["arm_r", 1.2, false],
			"leg_l": ["leg_l", 1.3, false, [5.0, 14.0]],
			"leg_r": ["leg_r", 1.3, false, [5.0, 14.0]],
			"wing_l": ["wing_l", 1.15, false],
			"wing_r": ["wing_r", 1.15, false],
			"tail": ["tail", 1.1, false],
			"top_main": ["top_weapon", 0.6, false],
		},
	},
	"gizmo": {
		"prefix": "gizmofight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 1.15, false, [20.0, 50.0]],
			"helmet": ["head", 1.08, false, [20.0, 50.0]],
			"flipper": ["arm_l", 1.03, false],
			"arm": ["arm_r", 1.05, false],
			"leg_l": ["leg_l", 1.25, false],
			"leg_r": ["leg_r", 1.25, false],
			"tail": ["tail", 0.95, false],
			"flame": ["flame", 1.0, false, [], Rect2i(440, 385, 145, 250)],
			"top_heavy": ["top_weapon", 0.62, false],
		},
	},
	"inkwell": {
		"prefix": "inkwellfight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 1.1, false],
			"helmet": ["head", 1.05, false],
			"flipper": ["arm_l", 1.08, false],
			"arm": ["arm_r", 1.1, false],
			"leg_l": ["leg_l", 1.2, false],
			"leg_r": ["leg_r", 1.2, false],
			"tentacle_l1": ["tentacle_l1", 1.0, false],
			"tentacle_l2": ["tentacle_l2", 1.0, false],
			"tentacle_r1": ["tentacle_r1", 1.0, false],
			"tentacle_r2": ["tentacle_r2", 0.9, false],
			"flame": ["flame", 1.0, false, [], Rect2i(440, 405, 145, 215)],
			"top_main": ["top_weapon", 0.55, false],
		},
	},
	"mirage": {
		"prefix": "miragefight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 1.0, false],
			"helmet": ["head", 1.03, false, [20.0, 50.0]],
			"flipper": ["arm_l", 1.14, false],
			"arm": ["arm_r", 1.1, false],
			"leg_l": ["leg_l", 1.15, false],
			"leg_r": ["leg_r", 1.15, false],
			"tail": ["tail", 1.08, false, [22.0, 60.0]],
			"scarf": ["scarf", 1.3, false],
			"flame": ["flame", 1.0, false, [], Rect2i(470, 465, 84, 90)],
			"top_sidearm": ["top_weapon", 0.37, false],
		},
	},
	"blaze": {
		"prefix": "blazefight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 1.15, false],
			"helmet": ["head", 1.0, false, [24.0, 70.0]],
			"flipper": ["arm_l", 0.9, false],
			"arm": ["arm_r", 1.1, false],
			"leg_l": ["leg_l", 1.15, false],
			"leg_r": ["leg_r", 1.15, false],
			"tail": ["tail", 1.0, false, [22.0, 60.0]],
			"flame": ["flame", 1.6, false, [], Rect2i(440, 430, 145, 165)],
			"top_sidearm": ["top_weapon", 0.36, false, [], Rect2i(0, 0, 1024, 1024), Vector2i(510, 725)],   # one on each forearm (two pistols = this one twice)
		},
	},
	# WAVE 1 (2026-12-05): Luna painted these pieces BIGGER than on the whole picture (each fills its own picture), so
	# every fit is below 1: that piece's size on the whole over its size as delivered (REVIEW-cinder-tusk-fight.md).
	# Cinder: a black salamander on black, keyed tightly (only the true black of the background goes).
	"cinder": {
		"prefix": "cinderfight_", "key": [1.0, 6.0],
		"pieces": {
			"body": ["body", 0.47, false],
			"helmet": ["head", 0.33, false],
			"flipper": ["arm_l", 0.28, false],
			"arm": ["arm_r", 0.33, false],
			"leg_l": ["leg_l", 0.42, false],
			"leg_r": ["leg_r", 0.42, false],
			"tail": ["tail", 0.76, false, [], Rect2i(210, 430, 490, 385)],   # the lower hook of the S only: the upper curl would be under his body on the whole
			"flame": ["flame", 0.38, false, [], Rect2i(400, 255, 225, 510)],
			"top_heavy": ["top_weapon", 0.26, false],
		},
	},
	# Tusk: the walrus; brown fur keyed harder (a dark line rings fur on the usual key)
	"tusk": {
		"prefix": "tuskfight_", "key": [20.0, 60.0], "flame_flip": true,   # his flame came point UP (a candle): turned over, the round end at the nozzle
		"pieces": {
			"body": ["body", 0.6, false],
			"helmet": ["head", 0.45, false],
			"flipper": ["arm_l", 0.36, false],
			"arm": ["arm_r", 0.4, false],
			"leg_l": ["leg_l", 0.37, false],
			"leg_r": ["leg_r", 0.37, false],
			"tail": ["flipper", 0.15, false],   # his small tail flipper (the rig's "flipper" is the left arm)
			"flame": ["flame", 0.38, false, [], Rect2i(395, 265, 235, 495)],
			"top_sidearm": ["top_weapon", 0.36, false],
		},
	},
	# The last four of wave 1 (2026-12-05, REVIEW-wave1-fight-four.md), the same way: pieces bigger than on the whole.
	# Prism: the crystal alien; his arms and legs are clear crystal, so the usual key (a glass edge is dark on black).
	"prism": {
		"prefix": "prismfight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 0.57, false],
			"helmet": ["head", 0.52, false],
			"flipper": ["arm_l", 0.34, false],
			"arm": ["arm_r", 0.35, false],
			"leg_l": ["leg_l", 0.58, false],
			"leg_r": ["leg_r", 0.58, false],
			"flame": ["flame", 0.38, false, [], Rect2i(380, 230, 265, 560)],
			"top_main": ["top_weapon", 0.48, false],
		},
	},
	# Arc: the eel; no legs and no left arm. His torso is long on the whole (the coils wind round it), so the body
	# picture is cut in two: the harness above, the two thrusters below (they stick out under the lowest coil).
	"arc": {
		"prefix": "arcfight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 0.42, false, [], Rect2i(200, 80, 620, 630)],
			"jetpack": ["body", 0.58, false, [], Rect2i(300, 680, 420, 260)],
			"helmet": ["head", 0.28, false],
			"arm": ["arm_r", 0.29, false],
			"coil_upper": ["coil_upper", 0.4, false],
			"coil_lower": ["coil_lower", 0.4, false],
			"tail": ["tail", 0.17, false],
			"flame": ["flame", 0.38, false, [], Rect2i(380, 230, 265, 560)],
			"top_main": ["top_weapon", 0.3, false],
		},
	},
	# Solstice: the star-moth; no left arm (under her wing), the wings are the big pieces
	"solstice": {
		"prefix": "solsticefight_", "key": [14.0, 34.0],
		"pieces": {
			"body": ["body", 0.42, false],
			"helmet": ["head", 0.45, false],
			"arm": ["arm_r", 0.25, false],
			"leg_l": ["leg_l", 0.24, false],
			"leg_r": ["leg_r", 0.24, false],
			"wing_l": ["wing_l", 0.52, false],
			"wing_r": ["wing_r", 0.52, false],
			"flame": ["flame", 0.38, false, [], Rect2i(380, 230, 265, 560)],
			"top_sidearm": ["top_weapon", 0.36, false],
		},
	},
	# Berg: the frost tortoise; pale grey skin and ice keyed harder, like Tusk
	"berg": {
		"prefix": "bergfight_", "key": [20.0, 60.0],
		"pieces": {
			"body": ["body", 0.6, false],
			"helmet": ["head", 0.33, false],
			"flipper": ["arm_l", 0.25, false],
			"arm": ["arm_r", 0.25, false],
			"leg_l": ["leg_l", 0.34, false],
			"leg_r": ["leg_r", 0.34, false],
			"tail": ["tail", 0.18, false],
			"flame": ["flame", 0.38, false, [], Rect2i(380, 230, 265, 560)],
			"top_heavy": ["top_weapon", 0.4, false],
		},
	},
}

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")   # CUT_ONLY=rook cuts one hero (a full run takes minutes)
	for id in SETS:
		if only != "" and only != String(id):
			continue
		var spec: Dictionary = SETS[id]
		var src := "res://art_src/heroes/%s/fight/" % id
		var out := "res://heroes/%s/fight/" % id
		if OS.get_environment("CUT_TO") != "":   # a trial cut into a scratch folder (measuring a new hero), e.g. CUT_TO=C:/tmp/cut
			out = OS.get_environment("CUT_TO").path_join(String(id)) + "/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
		for p in spec.pieces:
			var row: Array = spec.pieces[p]
			if not FileAccess.file_exists(src + String(spec.prefix) + String(row[0]) + ".webp"):
				print("%s %s: not delivered yet" % [id, p])
				continue
			var img := Image.load_from_file(ProjectSettings.globalize_path(src + String(spec.prefix) + String(row[0]) + ".webp"))
			img.convert(Image.FORMAT_RGBA8)
			if row.size() > 4:   # only this box of the picture (four flames came with a hair-thin line down the whole picture)
				img = img.get_region(row[4])
			var key: Array = spec.get("key", [14.0, 34.0])   # a LIGHT hero (white fur) is keyed harder, or a dark line rings every piece
			if row.size() > 3 and not (row[3] as Array).is_empty():   # one piece with its own key (a nearly black foot needs a gentler one, or the key eats it)
				key = row[3]
			var keyed: Image = _light(img) if p == "flame" else _solid(img, float(key[0]), float(key[1]))
			if spec.has("key") and p != "flame":
				keyed = _unmat(keyed, img)
				keyed.fix_alpha_edges()   # (and the clear pixels next to him take his colour, so resizing mixes no black in)
			if row.size() > 5:   # a ring with black inside it (the cuff of Blaze's blaster): the key keeps a closed-in black solid, this opens it
				keyed = _punch(keyed, img, row[5])
			var used := keyed.get_used_rect()
			var cut := _trim(keyed, 2)
			if bool(row[2]):
				cut.flip_x()
			if p == "flame" and bool(spec.get("flame_flip", false)):
				cut.flip_y()
			var s := float(row[1]) * HALF
			cut.resize(maxi(1, roundi(cut.get_width() * s)), maxi(1, roundi(cut.get_height() * s)), Image.INTERPOLATE_LANCZOS)
			# a weapon also gets a FULL-SIZE cut for the Weapons screen showcase (gear.gd WeaponShow)
			if String(p).begins_with("top_"):
				var big := _trim(keyed, 4)
				_save(big, out + "show_" + String(p).trim_prefix("top_") + ".png")
			_save(cut, out + p + ".png")
			print("%s %s: in the art %s -> saved %dx%d" % [id, p, used, cut.get_width(), cut.get_height()])
	quit()

# The black background INSIDE a ring, from a point in it outward to the ring: made clear, with the same soft edge as outside.
func _punch(keyed: Image, src: Image, seed: Vector2i) -> Image:
	var w := keyed.get_width()
	var h := keyed.get_height()
	var k := keyed.get_data()
	var d := src.get_data()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[int] = [seed.y * w + seed.x]
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if seen[p] == 1:
			continue
		seen[p] = 1
		var m: float = maxf(maxf(d[p * 4], d[p * 4 + 1]), d[p * 4 + 2])
		k[p * 4 + 3] = mini(k[p * 4 + 3], int(clampf((m - 14.0) / 34.0, 0.0, 1.0) * 255.0))
		if m > 31.0:   # the ring itself: stop here
			continue
		var x := p % w
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if p >= w: stack.append(p - w)
		if p < w * (h - 1): stack.append(p + w)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, k)

# A soft edge keyed off black keeps the black in its colour: a dark line round a light piece. Every half see-through
# pixel gets the colour it had before the black was mixed in (its colour over its alpha). Nothing is repainted.
func _unmat(keyed: Image, src: Image) -> Image:
	var k := keyed.get_data()
	var d := src.get_data()
	for i in keyed.get_width() * keyed.get_height():
		var a := k[i * 4 + 3]
		if a > 0 and a < 255:
			for c in 3:
				k[i * 4 + c] = mini(255, int(d[i * 4 + c] * 255.0 / a))
	return Image.create_from_data(keyed.get_width(), keyed.get_height(), false, Image.FORMAT_RGBA8, k)
