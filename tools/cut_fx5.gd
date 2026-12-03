extends "res://tools/cut_ui_art.gd"
# Cuts Luna's JOB 5 (luna/5 death pop and shots/BRIEF, on the luna-refs branch): the death pop of every enemy
# and the shots of Orbit, Tundra, Inkwell and Blaze. Her renders go in art_src/fx5/ under her own file names
# (.png, or .webp), each on its own 1024 canvas, light on black. A file not there yet is skipped with a line.
#   death_pop_0..4      -> fx/death/pop_0..4.png    one centred square, the same for all five frames, so the
#                          burst's middle stays put and a frame's size on her canvas is its size in the fight
#   death_sparks        -> fx/death/sparks_0..3.png the four sparks found apart on her canvas
#   <hero>_lance        -> fx/shots/<hero>_lance.png    cut to what is lit, turned so the point faces RIGHT
#   <hero>_<single>     -> fx/shots/<hero>_<piece>.png  boulder / ball / hit / burst / stream_end: the same
#                          squares, keying and sizes as tools/cut_shots.gd gives the first six (turned point RIGHT)
#   <hero>_stream       -> fx/shots/<hero>_stream.png   the looping strip, as cut_shots.gd
#   <hero>_bits         -> fx/shots/<hero>_bit_0..3.png four pieces found apart (64 px, like the first six)
# Everything here is drawn on the battle's ADDITIVE layer (like fx/impact.png): black = nothing, no alpha is cut.
# Run: godot --headless --path . --script res://tools/cut_fx5.gd   then   godot --headless --import --path .

const SRC5 := "res://art_src/fx5/"
# what the brief asks of each hero (a piece not listed is not looked for)
const PIECES := {"orbit": ["lance", "hit", "bits"], "tundra": ["boulder", "burst", "hit", "bits"],
	"inkwell": ["stream", "stream_end", "hit", "bits"], "blaze": ["ball", "hit", "bits"]}
# piece -> [centre x, centre y, half size of the square taken, saved size] (tools/cut_shots.gd SINGLES, her
# canvas centred: the brief asks for every picture in the middle of its canvas)
const SINGLES := {
	"ball": [512, 512, 250, 120],
	"boulder": [512, 512, 340, 176],
	"hit": [512, 512, 400, 128],
	"burst": [512, 512, 500, 256],
	"stream_end": [512, 512, 512, 256],
}
const POP_OUT := 256          # the saved pop frames (the biggest pop on screen is a boss's, ~400 px)
const BIT_OUT := 64           # a bit / spark (fx/shots/*_bit_*.png are 64)
const LANCE_OUT := 256        # the lance's long side
const FLOOR := 0.045          # the render's background grey, taken off (cut_shots.gd)
const LIT := 0.06             # brighter than this counts as painted when looking for shapes
const STREAM_X := 312         # the strip taken from a stream picture (cut_shots.gd default)
const STREAM_W := 400
const STREAM_BLEND := 200
const STREAM_OUT_W := 160

func _initialize() -> void:
	for d in ["res://fx/death/", "res://fx/shots/"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	_pops()
	var sp := _open("death_sparks")
	if sp != null:
		_four(sp, "res://fx/death/sparks_%d.png")
	for h in PIECES:
		var want: Array = PIECES[h]
		for p in SINGLES:
			if not want.has(p):
				continue
			var img := _open("%s_%s" % [h, p])
			if img == null:
				continue
			var row: Array = SINGLES[p]
			var hs := int(row[2])
			var sq := Image.create(hs * 2, hs * 2, false, Image.FORMAT_RGBA8)
			sq.fill(Color(0, 0, 0, 1))
			sq.blit_rect(img, Rect2i(int(row[0]) - hs, int(row[1]) - hs, hs * 2, hs * 2), Vector2i.ZERO)
			_lift(sq, String(p) != "stream_end")
			sq.rotate_90(CLOCKWISE)
			sq.resize(int(row[3]), int(row[3]), Image.INTERPOLATE_LANCZOS)
			_save(sq, "res://fx/shots/%s_%s.png" % [h, p])
		var ln := _open(h + "_lance") if want.has("lance") else null
		if ln != null:
			_lift(ln, false)
			var u := _lit_rect(ln).grow(6).intersection(Rect2i(Vector2i.ZERO, ln.get_size()))
			var cut := ln.get_region(u)
			cut.rotate_90(CLOCKWISE)   # she paints it flying UP: the point goes to the right, like every shot
			_save(_fit(cut, LANCE_OUT), "res://fx/shots/%s_lance.png" % h)
		var st := _open(h + "_stream") if want.has("stream") else null
		if st != null:
			_stream(st, "res://fx/shots/%s_stream.png" % h)
		var bits := _open(h + "_bits") if want.has("bits") else null
		if bits != null:
			_four(bits, "res://fx/shots/" + h + "_bit_%d.png")
	quit()

# her file under either name; null (and a line) when it is not delivered yet
func _open(name: String) -> Image:
	for ext in [".png", ".webp"]:
		var path: String = SRC5 + name + ext
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img == null:
				print("%s: could not be read" % path)
				return null
			img.convert(Image.FORMAT_RGBA8)
			if img.get_size() != Vector2i(1024, 1024):   # every brief asks for 1024 x 1024: anything else is scaled to it
				img.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
			return img
	print("%s%s.png: not delivered yet, skipped" % [SRC5, name])
	return null

# THE POP: one square round the middle that holds the lit part of all five frames, the same for every frame
func _pops() -> void:
	var frames: Array[Image] = []
	var half := 0
	for i in 5:
		var img := _open("death_pop_%d" % i)
		if img == null:
			continue
		_lift(img, false)
		var u := _lit_rect(img)
		if u.size.x > 0:
			half = maxi(half, maxi(maxi(512 - u.position.x, u.end.x - 512), maxi(512 - u.position.y, u.end.y - 512)))
		frames.append(img)
		img.set_meta("i", i)
	if frames.is_empty():
		return
	half = clampi(half + 8, 32, 512)
	for img in frames:
		var sq := img.get_region(Rect2i(512 - half, 512 - half, half * 2, half * 2))
		_round_fade(sq)
		sq.resize(POP_OUT, POP_OUT, Image.INTERPOLATE_LANCZOS)
		_save(sq, "res://fx/death/pop_%d.png" % int(img.get_meta("i")))
	print("pop: square of %d px round the middle of her canvas (the same for every frame)" % (half * 2))

# FOUR PIECES apart on one canvas: the four biggest lit shapes, read left to right, top row first. When fewer
# than four are found (touching glows) the canvas is split in four quarters instead, like cut_shots.gd.
func _four(img: Image, out_fmt: String) -> void:
	_lift(img, false)
	var boxes := _blobs(img)
	if boxes.size() < 4:
		print("%s: %d separate pieces found, cut in quarters instead" % [out_fmt, boxes.size()])
		boxes = []
		for i in 4:
			boxes.append(Rect2i((i % 2) * 512, (i / 2) * 512, 512, 512))
	for i in 4:
		var b: Rect2i = boxes[i]
		var s := maxi(b.size.x, b.size.y) + 24   # a square round the piece, a margin for its glow
		var c := b.get_center()
		var sq := Image.create(s, s, false, Image.FORMAT_RGBA8)
		sq.fill(Color(0, 0, 0, 1))
		var src := Rect2i(c.x - s / 2, c.y - s / 2, s, s)
		var cl := src.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		sq.blit_rect(img, cl, cl.position - src.position)
		_round_fade(sq)
		sq.resize(BIT_OUT, BIT_OUT, Image.INTERPOLATE_LANCZOS)
		_save(sq, out_fmt % i)

# the lit shapes, found on a coarse grid (8 px cells) so a soft glow holds one piece together; the four biggest
func _blobs(img: Image) -> Array:
	var cell := 8
	var gw := img.get_width() / cell
	var gh := img.get_height() / cell
	var on := PackedByteArray(); on.resize(gw * gh)
	for gy in gh:
		for gx in gw:
			var hit := 0
			for y in range(gy * cell, gy * cell + cell, 2):
				for x in range(gx * cell, gx * cell + cell, 2):
					var c := img.get_pixel(x, y)
					if maxf(c.r, maxf(c.g, c.b)) > LIT:
						hit = 1
						break
				if hit == 1:
					break
			on[gy * gw + gx] = hit
	var seen := PackedByteArray(); seen.resize(gw * gh)
	var found: Array = []   # [cells, Rect2i in pixels]
	for s in gw * gh:
		if on[s] == 0 or seen[s] == 1:
			continue
		var st: Array[int] = [s]
		seen[s] = 1
		var n := 0
		var r := Rect2i((s % gw) * cell, (s / gw) * cell, cell, cell)
		while not st.is_empty():
			var q: int = st.pop_back()
			n += 1
			r = r.merge(Rect2i((q % gw) * cell, (q / gw) * cell, cell, cell))
			var qx := q % gw
			var qy := q / gw
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var nx: int = qx + dx
					var ny: int = qy + dy
					if nx < 0 or ny < 0 or nx >= gw or ny >= gh:
						continue
					var ni := ny * gw + nx
					if on[ni] == 1 and seen[ni] == 0:
						seen[ni] = 1
						st.append(ni)
		if n >= 4:   # a speck of a few cells is dust, not a piece
			found.append([n, r])
	found.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	var boxes: Array = []
	for i in mini(4, found.size()):
		boxes.append(found[i][1])
	# reading order: top row first (by the middle's height in halves of the canvas), then left to right
	boxes.sort_custom(func(a: Rect2i, b: Rect2i) -> bool:
		var ra := a.get_center().y / 341
		var rb := b.get_center().y / 341
		return ra < rb or (ra == rb and a.get_center().x < b.get_center().x))
	return boxes

func _lit_rect(img: Image) -> Rect2i:
	var r := Rect2i()
	var any := false
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			if maxf(c.r, maxf(c.g, c.b)) > LIT:
				var p := Rect2i(x, y, 2, 2)
				r = p if not any else r.merge(p)
				any = true
	return r

# takes the background grey off (cut_shots.gd _lift); `round_mask` also fades the square's corners to black
func _lift(img: Image, round_mask: bool) -> void:
	var w := img.get_width(); var h := img.get_height()
	var k := 1.0 / (1.0 - FLOOR)
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			var m := 1.0
			if round_mask:
				var d := Vector2(x - w * 0.5, y - h * 0.5).length() / (w * 0.5)
				m = 1.0 - smoothstep(0.86, 1.0, d)
			img.set_pixel(x, y, Color(maxf(c.r - FLOOR, 0.0) * k * m, maxf(c.g - FLOOR, 0.0) * k * m, maxf(c.b - FLOOR, 0.0) * k * m, 1.0))

# the corners of a square faded to black (its background is already lifted), so no cut edge can show
func _round_fade(img: Image) -> void:
	var w := img.get_width(); var h := img.get_height()
	for y in h:
		for x in w:
			var d := Vector2(x - w * 0.5, y - h * 0.5).length() / (w * 0.5)
			var m := 1.0 - smoothstep(0.86, 1.0, d)
			if m < 1.0:
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(c.r * m, c.g * m, c.b * m, 1.0))

# the looping strip of a stream (cut_shots.gd _stream): the middle column, the top cross-faded onto the bottom
func _stream(img: Image, out_path: String) -> void:
	var h := img.get_height()
	var oh := h - STREAM_BLEND
	var out := Image.create(STREAM_W, oh, false, Image.FORMAT_RGBA8)
	var k := 1.0 / (1.0 - FLOOR)
	for y in oh:
		for x in STREAM_W:
			var c := img.get_pixel(STREAM_X + x, y)
			if y < STREAM_BLEND:
				c = img.get_pixel(STREAM_X + x, oh + y).lerp(c, float(y) / STREAM_BLEND)
			var e := minf(float(x), float(STREAM_W - 1 - x)) / (STREAM_W * 0.175)
			var m := smoothstep(0.0, 1.0, e)
			out.set_pixel(x, y, Color(maxf(c.r - FLOOR, 0.0) * k * m, maxf(c.g - FLOOR, 0.0) * k * m, maxf(c.b - FLOOR, 0.0) * k * m, 1.0))
	out.resize(STREAM_OUT_W, roundi(oh * float(STREAM_OUT_W) / STREAM_W), Image.INTERPOLATE_LANCZOS)
	_save(out, out_path)
