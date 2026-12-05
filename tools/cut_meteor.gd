extends "res://tools/cut_ui_art.gd"
# THE METEOR LANE (set-piece of the Magma planet, REVIEW-set-pieces.md): one meteor cut out of Luna's Ember
# Crossing painting (art_src/planets/exp_2_extra.png: three meteors flying up-left, their fire trailing
# down-right). The middle one is taken, keyed off black (the dark rock stays solid, the fire keeps its soft
# edge), trimmed and made smaller -> fx/meteor.png. Nothing is repainted.
# It PRINTS where the rock's middle sits on the cut picture (shares of its size) and the way the meteor flies
# on it (an angle): those two numbers go into battle.gd MET_HEAD / MET_PIC_ANG.
#   godot --headless --path . --script res://tools/cut_meteor.gd     (then --import)

const SRC_M := "res://art_src/planets/exp_2_extra.png"
const BOX := Rect2i(368, 372, 340, 360)   # the middle meteor on her 1024 picture: its rock at the top left, the fire to the bottom right
const ROCK := Vector2(452.0, 440.0)       # the rock's middle on her picture
const TAIL := Vector2(668.0, 700.0)       # where its fire ends
const BAND := 80.0                        # px either side of its line that belong to it
const OUT_PX := 192

func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SRC_M))
	src.convert(Image.FORMAT_RGBA8)
	var cell := src.get_region(BOX)
	# her third meteor's rock and fire reach into the box at the top right: only a band round this meteor's own
	# line (rock to tail) is kept, the rest goes black before the key
	var ax := (TAIL - ROCK).normalized()
	for y in cell.get_height():
		for x in cell.get_width():
			var rel := Vector2(BOX.position) + Vector2(x, y) - ROCK
			var along := rel.dot(ax)
			if absf(rel.cross(ax)) > BAND or along < -BAND or along > (TAIL - ROCK).length() + 30.0:
				cell.set_pixel(x, y, Color.BLACK)
	var keyed := _solid(cell)
	var used := keyed.get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO, keyed.get_size()))
	var cut := keyed.get_region(used)
	var s := float(OUT_PX) / maxi(cut.get_width(), cut.get_height())
	var out := _fit(cut, OUT_PX)
	_save(out, "res://fx/meteor.png")
	var head := (ROCK - Vector2(BOX.position) - Vector2(used.position)) * s
	print("meteor: rock middle at (%.3f, %.3f) of the picture; flies at %.3f rad on it; scale %.3f" % [
		head.x / out.get_width(), head.y / out.get_height(), (ROCK - TAIL).angle(), s])
	quit()
