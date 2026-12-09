extends "res://tools/cut_ui_art.gd"
# THE TROPHY WALL'S PICTURES (Luna, delivered 5 Dec 2026; TROPHY-WALL-PLAN.md section 8 and its cutting notes).
# Nothing is drawn: the black is keyed away, the picture trimmed and scaled.
#   art_src/trophies/trophy_<id>.png   -> trophies/trophy_<id>.png   (30; longest side 256, trimmed: the foot is the
#                                                                     picture's bottom edge, so it stands on a plinth)
#   art_src/trophies/plinth_<tier>.png -> trophies/plinth_<tier>.png (bronze, silver, gold, star, empty: 256 wide;
#                                                                     spotlight: 320 wide)
#   art_src/trophies/frame_<name>.png  -> trophies/frame_<name>.png  (6 profile rings, 256, see-through middle)
#   art_src/trophies/boss_plaque.png   -> trophies/boss_plaque.png   (360 wide, the round hole see-through)
# The notes: frame_bronze / gold / star came with their own alpha; frame_silver is keyed with the careful key (only
# true black, the closed middle too); frame_boss and frame_secret have pure-black shadows, so they wear the keyed
# silver ring's alpha (same canvas, same outline). plinth_empty is nearly black on black: it wears the bronze
# plinth's outline (same canvas, same plinth), as cut_pose.gd does for the Veteran looks.
# Run: godot --headless --path . --script res://tools/cut_trophies.gd, then --headless --import --path .
const T_SRC := "res://art_src/trophies/"
const T_OUT := "res://trophies/"
const TROPHY_PX := 256
const PLINTH_PX := 256
const SPOT_PX := 320
const FRAME_PX := 256
const PLAQUE_PX := 360
const HOLE_PX := 300   # the black a cup's handle or a rack closes in is background too (only true black: dark metal stays)
# light that is part of the picture (a burst, lightning, a glow): the soft key from 4 up keeps its faint ends
const GLOWING := ["trophy_nova", "trophy_grain", "trophy_autopilot", "trophy_barehands", "trophy_t_time", "trophy_scratch"]

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(T_OUT))
	var names: Array = []
	var da := DirAccess.open(T_SRC)
	for f in da.get_files():
		if f.ends_with(".png"):
			names.append(f.get_basename())
	names.sort()
	var silver_ring: Image = null
	var bronze_plinth: Image = null
	if names.has("frame_silver"):
		silver_ring = _solid(_load(T_SRC + "frame_silver.png"), 1.0, 5.0, 2, true, 1500)
	if names.has("plinth_bronze"):
		bronze_plinth = _solid(_load(T_SRC + "plinth_bronze.png"), 1.0, 5.0, 2)
	for n in names:
		var nm := String(n)
		var img := _load(T_SRC + nm + ".png")
		var keyed: Image
		var px := TROPHY_PX
		var by_width := false
		if nm.begins_with("frame_"):
			px = FRAME_PX
			if nm == "frame_silver":
				keyed = silver_ring
			elif nm in ["frame_boss", "frame_secret"]:
				keyed = _wear(img, silver_ring)
			else:
				keyed = img   # Luna's own see-through middle
			# rings keep their canvas (one outline for all six), so they swap without a jump
			keyed = keyed.get_region(_ring_box(silver_ring if silver_ring != null else keyed))
		elif nm.begins_with("plinth_"):
			px = SPOT_PX if nm == "plinth_spotlight" else PLINTH_PX
			by_width = true
			if nm == "plinth_empty" and bronze_plinth != null:
				keyed = _wear(img, bronze_plinth)
			elif nm == "plinth_bronze":
				keyed = bronze_plinth
			else:
				keyed = _solid(img, 1.0, 5.0, 2)   # the careful key: a plinth's dark shadows stay solid and unlit
			keyed = _trim(keyed, 2)
		elif nm == "boss_plaque":
			px = PLAQUE_PX
			by_width = true
			keyed = _trim(_solid(img, 4.0, 22.0, 3, true, 1500), 2)
		else:
			keyed = _trim(_solid(img, 4.0, 26.0, 3, true, HOLE_PX) if GLOWING.has(nm) else _solid(img, 10.0, 30.0, 3, true, HOLE_PX), 2)
		var out := _fit_w(keyed, px) if by_width else _fit(keyed, px)
		_save(out, T_OUT + nm + ".png")
	quit()

func _load(p: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(p))
	img.convert(Image.FORMAT_RGBA8)
	return img

func _fit_w(img: Image, px: int) -> Image:
	var s := float(px) / float(img.get_width())
	var out: Image = img.duplicate()
	out.resize(px, maxi(1, roundi(img.get_height() * s)), Image.INTERPOLATE_LANCZOS)
	return out

# the picture with another cut's alpha (same canvas, same outline)
func _wear(img: Image, mask: Image) -> Image:
	if mask == null or mask.get_size() != img.get_size():
		push_error("cut_trophies: no outline of the same size to wear")
		return _solid(img, 1.0, 5.0, 2)
	var out: Image = img.duplicate()
	var d := out.get_data()
	var m := mask.get_data()
	for i in out.get_width() * out.get_height():
		d[i * 4 + 3] = m[i * 4 + 3]
	return Image.create_from_data(out.get_width(), out.get_height(), false, Image.FORMAT_RGBA8, d)

# a square box round the ring, the same for all six
func _ring_box(ring: Image) -> Rect2i:
	var u := ring.get_used_rect()
	var side := maxi(u.size.x, u.size.y) + 8
	var c := u.position + u.size / 2
	var r := Rect2i(c.x - side / 2, c.y - side / 2, side, side)
	return r.intersection(Rect2i(Vector2i.ZERO, ring.get_size()))
