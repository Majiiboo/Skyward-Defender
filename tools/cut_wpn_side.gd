extends "res://tools/cut_ui_art.gd"
# Cuts Luna's SIDE VIEWS of each hero's one weapon (brief: Desktop "Luna to-do 3 Dec/3 weapon side views")
# into gear/wpn_side_<hero>.png, which the Weapon page and the Weapon tile on the Heroes page pick up by
# themselves (gear.gd _side_pic, WPN_SIDE). Nothing else to wire.
#   in:  art_src/wpn_side/wpn_side_<hero>.png (or .webp): the weapon from the side, muzzle to the RIGHT,
#        on plain black. Twin weapons (Sparks, Blaze) as a pair in one picture.
#   out: gear/wpn_side_<hero>.png: black keyed away, trimmed to the painted part (+ a few px), the longest
#        side 1024 px (the page draws it up to ~370 x 180 points, ~1100 px on a 3x phone screen).
# Run: godot --headless --path . --script res://tools/cut_wpn_side.gd   (CUT_ONLY=sparks for one)
#      then godot --headless --import --path .   (or the new PNGs are not found)
# A picture painted muzzle to the LEFT: add the hero to FLIP. A dark weapon whose edges the key eats
# (Orbit's black rifle): add him to DARK (a lower key, only true black goes).

const HEROES := ["rook", "sparks", "frost", "hollow", "nyx", "ember", "orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze", "cinder", "tusk", "prism", "arc", "solstice", "berg"]
const SRC_DIR := "res://art_src/wpn_side/"
const OUT := "res://gear/wpn_side_%s.png"
const LONG_PX := 1024
const FLIP := ["cinder", "tusk", "prism", "arc", "solstice", "berg"]   # wave 1 (5 Dec): Luna painted these muzzle to the LEFT
const DARK := ["orbit"]

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var done := 0
	for id in HEROES:
		if only != "" and not only.split(",").has(id):
			continue
		var src := ""
		for ext in ["png", "webp", "jpg"]:
			var p := ProjectSettings.globalize_path(SRC_DIR + "wpn_side_%s.%s" % [id, ext])
			if FileAccess.file_exists(p):
				src = p
				break
		if src == "":
			print("%-8s no picture yet" % id)
			continue
		var img := Image.load_from_file(src)
		img.convert(Image.FORMAT_RGBA8)
		img = _solid(img, 4.0, 16.0, 3) if DARK.has(id) else _solid(img)
		if FLIP.has(id):
			img.flip_x()
		img = _trim(img, 4)
		if maxi(img.get_width(), img.get_height()) > LONG_PX:
			img = _fit(img, LONG_PX)
		_save(img, OUT % id)
		done += 1
	print("cut %d side view(s)" % done)
	quit()
