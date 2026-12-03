extends "res://tools/cut_fx5.gd"
# Cuts Luna's JOB 6 (luna/6 abilities, boss blast, menu shadows/BRIEF, on the luna-refs branch): the newer
# heroes' special abilities, the boss explosion and the soft menu shadows. Her renders go in art_src/fx6/ under
# her own file names (.png or .webp), each on its own 1024 canvas, light on black. A file not there yet is
# skipped with a line ("not delivered yet, skipped"); the game keeps today's code-drawn look for it.
# PART A (fx/ability/, drawn on the battle's ADDITIVE light layer: black = nothing, no alpha is cut)
#   avalanche_front_0..2 -> the whole canvas width (her left and right edges meet, so it repeats sideways), cut
#                           to the rows lit in ANY frame (one band for all three, so the front does not jump)
#   ink_cloud_0..2       -> each blot in a square round what is lit
#   roar_wave            -> cut to what is lit (the half ring's bottom middle is where Blaze stands)
#   junk_fall            -> cut to what is lit, nose down
#   mirage_phantom_0..1  -> one box round what is lit in BOTH frames, so the figure does not jump
#   night_watch_ring     -> a square round the canvas middle holding the whole ring
# PART B (fx/boss/, additive)
#   boss_blast_0..5      -> blast_0..5: one square round the canvas middle, the same for all six (like the pop)
#   boss_shock           -> shock: a square round the canvas middle
#   boss_debris          -> debris_0..3: the four pieces found apart (cut_fx5.gd _four)
# PART C (ui/, NOT used by the game yet: the menu motion work will): WHITE on transparent masks, alpha = how
# bright she painted it, so the game can tint them black (shadow) or light (press glow)
#   shadow_sheet_top     -> ui/shadow_sheet_top.png  the whole width, cut to the lit rows
#   shadow_card          -> ui/shadow_card.png       a square round the canvas middle (inside kept empty)
#   press_glow           -> ui/press_glow.png        cut to what is lit
# Run: godot --headless --path . --script res://tools/cut_fx6.gd   then   godot --headless --import --path .

const SRC6 := "res://art_src/fx6/"
const AB := "res://fx/ability/"
const BOSS := "res://fx/boss/"
const AVA_OUT := 512        # avalanche band width (drawn the sky's 480 wide, repeated sideways)
const INK_OUT := 256        # a blot (drawn about 150 px across)
const ROAR_OUT := 512       # the half ring's width (drawn up to ~960 px across as it opens, faded by then)
const JUNK_OUT := 96        # a falling piece with its streak, long side (drawn ~64 px)
const PHANTOM_OUT := 128    # the phantom's long side (drawn ~56 px tall, like the hero's fight figure)
const RING_OUT := 256       # Night Watch (drawn ~90 px across)
const BLAST_OUT := 512      # boss blast frames (drawn up to ~640 px across)
const SHOCK_OUT := 512      # boss shock ring (drawn up to ~840 px across, faint by then)
const SHEET_W := 512        # menu shadow band width
const MASK_OUT := 256       # card shadow / press glow

func _initialize() -> void:
	for d in [AB, BOSS, "res://ui/"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	# PART A
	_band_frames("avalanche_front", 3, AB + "avalanche_front_%d.png", AVA_OUT)
	for i in 3:
		var ink := _open("ink_cloud_%d" % i)
		if ink != null:
			_lift(ink, false)
			_save(_fit(_square_lit(ink, 12), INK_OUT), AB + "ink_cloud_%d.png" % i)
	for n in ["roar_wave", "junk_fall"]:
		var img := _open(n)
		if img != null:
			_lift(img, false)
			_save(_fit(_lit_cut(img, 8), ROAR_OUT if n == "roar_wave" else JUNK_OUT), AB + n + ".png")
	_box_frames("mirage_phantom", 2, AB + "mirage_phantom_%d.png", PHANTOM_OUT)
	_centred_frames("night_watch_ring", 1, AB + "night_watch_ring.png", RING_OUT, false)
	# PART B
	_centred_frames("boss_blast", 6, BOSS + "blast_%d.png", BLAST_OUT, true)
	_centred_frames("boss_shock", 1, BOSS + "shock.png", SHOCK_OUT, false)
	var deb := _open("boss_debris")
	if deb != null:
		_four(deb, BOSS + "debris_%d.png")
	# PART C (white masks)
	var sh := _open("shadow_sheet_top")
	if sh != null:
		_lift(sh, false)
		var r := _lit_rect(sh)
		if r.size.y > 0:
			var band := sh.get_region(Rect2i(0, maxi(r.position.y - 6, 0), 1024, mini(r.size.y + 12, 1024 - maxi(r.position.y - 6, 0))))
			_save(_mask(_fit(band, SHEET_W)), "res://ui/shadow_sheet_top.png")
	var sc := _open("shadow_card")
	if sc != null:
		_lift(sc, false)
		_save(_mask(_fit(_centred_square(sc, _half_lit([sc])), MASK_OUT)), "res://ui/shadow_card.png")
	var pg := _open("press_glow")
	if pg != null:
		_lift(pg, false)
		_save(_mask(_fit(_lit_cut(pg, 8), MASK_OUT)), "res://ui/press_glow.png")
	quit()

# her file under either name (art_src/fx6/); null (and a line) when it is not delivered yet
func _open(name: String) -> Image:
	for ext in [".png", ".webp"]:
		var path: String = SRC6 + name + ext
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img == null:
				print("%s: could not be read" % path)
				return null
			img.convert(Image.FORMAT_RGBA8)
			if img.get_size() != Vector2i(1024, 1024):   # every brief asks for 1024 x 1024: anything else is scaled to it
				img.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
			return img
	print("%s%s.png: not delivered yet, skipped" % [SRC6, name])
	return null

# the frames of one moment (name_0.., or just name when count is 1), each lifted; the frame number kept as "i"
func _frames(name: String, count: int) -> Array[Image]:
	var out: Array[Image] = []
	for i in count:
		var img := _open(name if count == 1 else "%s_%d" % [name, i])
		if img == null:
			continue
		_lift(img, false)
		img.set_meta("i", i)
		out.append(img)
	return out

# the half size of a square round the canvas middle that holds what is lit in every one of the pictures
func _half_lit(imgs: Array[Image]) -> int:
	var half := 0
	for img in imgs:
		var u := _lit_rect(img)
		if u.size.x > 0:
			half = maxi(half, maxi(maxi(512 - u.position.x, u.end.x - 512), maxi(512 - u.position.y, u.end.y - 512)))
	return clampi(half + 8, 32, 512)

func _centred_square(img: Image, half: int) -> Image:
	return img.get_region(Rect2i(512 - half, 512 - half, half * 2, half * 2))

# frames centred on the canvas middle (blast, shock, ring): the same square for each, so the middle stays put
func _centred_frames(name: String, count: int, out_fmt: String, px: int, fade: bool) -> void:
	var fr := _frames(name, count)
	if fr.is_empty():
		return
	var half := _half_lit(fr)
	for img in fr:
		var sq := _centred_square(img, half)
		if fade:
			_round_fade(sq)
		sq.resize(px, px, Image.INTERPOLATE_LANCZOS)
		_save(sq, out_fmt % int(img.get_meta("i")) if count > 1 else out_fmt)

# frames in one box round what is lit in all of them (the phantom's flicker): the figure does not jump
func _box_frames(name: String, count: int, out_fmt: String, px: int) -> void:
	var fr := _frames(name, count)
	if fr.is_empty():
		return
	var u := Rect2i()
	for img in fr:
		var r := _lit_rect(img)
		if r.size.x > 0:
			u = r if u.size.x == 0 else u.merge(r)
	if u.size.x == 0:
		u = Rect2i(0, 0, 1024, 1024)
	u = u.grow(8).intersection(Rect2i(0, 0, 1024, 1024))
	for img in fr:
		_save(_fit(img.get_region(u), px), out_fmt % int(img.get_meta("i")))

# a band the whole canvas wide (the avalanche: her left and right edges meet), cut to the rows lit in any frame
func _band_frames(name: String, count: int, out_fmt: String, w: int) -> void:
	var fr := _frames(name, count)
	if fr.is_empty():
		return
	var top := 1024
	var bot := 0
	for img in fr:
		var r := _lit_rect(img)
		if r.size.y > 0:
			top = mini(top, r.position.y)
			bot = maxi(bot, r.end.y)
	if bot <= top:
		top = 0
		bot = 1024
	top = maxi(top - 6, 0)
	bot = mini(bot + 6, 1024)
	for img in fr:
		var band := img.get_region(Rect2i(0, top, 1024, bot - top))
		band.resize(w, maxi(1, roundi(float(bot - top) * w / 1024.0)), Image.INTERPOLATE_LANCZOS)
		_save(band, out_fmt % int(img.get_meta("i")))

# a square round what is lit (an ink blot), so a blot drawn round its middle is round its middle
func _square_lit(img: Image, pad: int) -> Image:
	var r := _lit_rect(img)
	if r.size.x == 0:
		return img
	var s := maxi(r.size.x, r.size.y) + pad * 2
	var c := r.get_center()
	var sq := Image.create(s, s, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 1))
	var src := Rect2i(c.x - s / 2, c.y - s / 2, s, s)
	var cl := src.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	sq.blit_rect(img, cl, cl.position - src.position)
	return sq

func _lit_cut(img: Image, pad: int) -> Image:
	var r := _lit_rect(img)
	if r.size.x == 0:
		return img
	return img.get_region(r.grow(pad).intersection(Rect2i(Vector2i.ZERO, img.get_size())))

# WHITE on transparent: alpha = her brightness (already lifted off the black)
func _mask(img: Image) -> Image:
	var out := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			out.set_pixel(x, y, Color(1, 1, 1, clampf(maxf(c.r, maxf(c.g, c.b)), 0.0, 1.0)))
	return out
