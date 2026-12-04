extends "res://tools/cut_fx6.gd"
# Cuts Luna's JOB 7 (luna/7 base powers, casts, supply drop, enemy marks/BRIEF, on the luna-refs branch). Her
# renders go in art_src/fx7/ under her own file names (.png or .webp), each on its own 1024 canvas, on black.
# A file not there yet is skipped with a line ("not delivered yet, skipped"); the game keeps today's look for it.
# PART A (fx/base/): the base's Core Pulse and the theme powers
#   core_pulse_wave   -> pulse_wave.png    WHITE ring (the game tints it), a square round the canvas middle (light)
#   bastion_wave      -> bastion_wave.png  cut to what is lit; its BOTTOM middle is where the core is (light)
#   missile           -> missile.png       SOLID (black keyed to see-through), cut tight, nose up
#   missile_flame_0..2-> missile_flame_0..2.png  one box round what is lit in all three (the flame does not jump);
#                        the flame's base is at the top of the box (light)
#   missile_blast     -> missile_blast.png a square round the canvas middle (light)
#   lifeline_wave     -> lifeline_wave.png a square round the canvas middle (light)
#   nova_star         -> nova_star.png     a square round the canvas middle (light)
#   gold_burst        -> gold_burst.png    a square round the canvas middle (light)
# PART B (fx/cast/): every hero's ability moment, both WHITE (the game tints them in his element)
#   cast_flare_0..2   -> flare_0..2.png    one box round what is lit in all three; the base of the flare at the bottom
#   power_aura_0..3   -> aura_0..3.png     one box round what is lit in all four (a loop: nothing may jump)
# PART C (fx/supply/): supply_pod_open -> pod_open.png, SOLID, cut tight. NOT drawn yet: the drop in the fight is
#   still the Uncommon chest picture, an open pod after a closed chest would not match. It waits for supply_pod.
# Not cut (not painted yet): execute_slash, supply_pod, supply_pod_hit, core_crack, core_blast, enemy marks.
# Run: godot --headless --path . --script res://tools/cut_fx7.gd   then   godot --headless --import --path .

const SRC7 := "res://art_src/fx7/"
const BASE_FX := "res://fx/base/"
const CAST_FX := "res://fx/cast/"
const SUPPLY_FX := "res://fx/supply/"
const WAVE_OUT := 512        # core pulse / lifeline / nova star / gold burst (drawn up to ~400-1300 px, faint by then)
const BASTION_OUT := 512     # the bastion arc's width (drawn ~300-700 px wide)
const MISSILE_OUT := 96      # missile long side (drawn ~34 px)
const FLAME_OUT := 96        # flame long side (drawn ~26 px)
const BLAST_SMALL := 128     # missile blast (drawn ~46-80 px)
const CAST_OUT := 256        # flare / aura long side (drawn ~110-150 px)
const POD_OUT := 192

func _initialize() -> void:
	for d in [BASE_FX, CAST_FX, SUPPLY_FX]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	# PART A
	_centred_frames("core_pulse_wave", 1, BASE_FX + "pulse_wave.png", WAVE_OUT, false)
	_centred_frames("lifeline_wave", 1, BASE_FX + "lifeline_wave.png", WAVE_OUT, false)
	_centred_frames("nova_star", 1, BASE_FX + "nova_star.png", WAVE_OUT, true)
	_centred_frames("gold_burst", 1, BASE_FX + "gold_burst.png", WAVE_OUT, true)
	_centred_frames("missile_blast", 1, BASE_FX + "missile_blast.png", BLAST_SMALL, true)
	var bw := _open("bastion_wave")
	if bw != null:
		_lift(bw, false)
		_save(_fit(_lit_cut(bw, 10), BASTION_OUT), BASE_FX + "bastion_wave.png")
	_box_frames("missile_flame", 3, BASE_FX + "missile_flame_%d.png", FLAME_OUT)
	var ms := _open("missile")
	if ms != null:
		_save(_fit(_trim(_solid(ms), 4), MISSILE_OUT), BASE_FX + "missile.png")
	# PART B
	_box_frames("cast_flare", 3, CAST_FX + "flare_%d.png", CAST_OUT)
	_box_frames("power_aura", 4, CAST_FX + "aura_%d.png", CAST_OUT)
	# PART C (cut, not drawn yet)
	var po := _open("supply_pod_open")
	if po != null:
		_save(_fit(_trim(_solid(po), 4), POD_OUT), SUPPLY_FX + "pod_open.png")
	quit()

# her file under either name (art_src/fx7/); null (and a line) when it is not delivered yet
func _open(name: String) -> Image:
	for ext in [".png", ".webp"]:
		var path: String = SRC7 + name + ext
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img == null:
				print("%s: could not be read" % path)
				return null
			img.convert(Image.FORMAT_RGBA8)
			if img.get_size() != Vector2i(1024, 1024):
				img.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
			return img
	print("%s%s.png: not delivered yet, skipped" % [SRC7, name])
	return null
