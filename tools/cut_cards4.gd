extends "res://tools/cut_ui_art.gd"
# Cuts Luna's card pictures round 4, the SCULPTED EMBLEMS (LUNA-BRIEF-card-pictures-3.md), and round 5, the
# ACTION-STYLE EMBLEMS (Luna job 9: a weapon or power in motion, sparks and streaks, arriving in batches):
#   art_src/cards_r4/pic_<card>.webp (about 500 px, on black, a soft glow painted behind the emblem)
#   art_src/cards_r5/pic_<card>.png  (1024 px, on black)
#     -> cards/pic_<card>.png 256 px. A card in both folders: round 5 wins (it is cut last and replaces the old one).
# The glow must fade into the card with no edge, and the dark underside of an emblem must stay solid.
# So: everything reachable from the border through pixels dimmer than EDGE is "glow" and gets its
# brightness as alpha (colour lifted back up so the glow keeps its hue); everything else is solid.
# A new batch: drop the pictures into art_src/cards_r5/, run this, then --headless --import --path .
# Run: godot --headless --path . --script res://tools/cut_cards4.gd   (CUT_ONLY=rapid_pulse,heavy_bolts cuts just those)

const SRC4 := "res://art_src/cards_r4/"
const SRC5 := "res://art_src/cards_r5/"
const EDGE := 118.0   # dimmer than this (0-255) and joined to the border = glow
const FLOOR := 8.0    # the black itself
# round 5 paints a DARK weapon (gunmetal, much of it darker than EDGE) inside its sparks: the glow key turned it
# see-through and pale. So round 5 is keyed as an OBJECT (cut_ui_art.gd _solid: only the black joined to the
# border goes, gaps up to CLOSE5 px closed so the key cannot leak into the gun; sparks and smoke fade by brightness)
const CLOSE5 := 4

func _initialize() -> void:
	var only := OS.get_environment("CUT_ONLY")
	var n := 0
	var r5: Array[String] = []   # cards round 5 has painted: their round-4 picture is no longer cut
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(SRC5)):
		for f in DirAccess.get_files_at(SRC5):
			if f.begins_with("pic_") and f.ends_with(".png"):
				r5.append(f.get_basename())
	for src in [SRC4, SRC5]:
		var ext := ".webp" if src == SRC4 else ".png"
		if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(src)):
			continue
		for f in DirAccess.get_files_at(src):
			if not (f.begins_with("pic_") and f.ends_with(ext)) or f.get_basename().ends_with("_v1") or f.get_basename().ends_with("_alt"):   # earlier versions and alternates are kept, not cut
				continue
			if only != "" and not only.split(",").has(f.get_basename().substr(4)):
				continue
			if src == SRC4 and r5.has(f.get_basename()):
				continue
			var img := Image.load_from_file(ProjectSettings.globalize_path(src + f))
			img.convert(Image.FORMAT_RGBA8)
			var keyed := _glow_key(img) if src == SRC4 else _solid(img, 14.0, 34.0, CLOSE5)
			_save(_fit(_trim(keyed), 256), "res://cards/%s.png" % f.get_basename())
			n += 1
	print("card pictures cut: %d" % n)
	quit()

func _glow_key(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var outside := PackedByteArray()
	outside.resize(w * h)
	var stack: Array = []
	for x in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var p: int = stack.pop_back()
		if outside[p] == 1:
			continue
		if maxf(maxf(d[p * 4], d[p * 4 + 1]), d[p * 4 + 2]) >= EDGE:
			continue
		outside[p] = 1
		var x := p % w
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if p >= w: stack.append(p - w)
		if p < w * (h - 1): stack.append(p + w)
	for i in w * h:
		if outside[i] == 0:
			d[i * 4 + 3] = 255
			continue
		var m: float = maxf(maxf(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])
		var a: float = clampf((m - FLOOR) / (EDGE - FLOOR), 0.0, 1.0)
		if a > 0.0:
			var lift: float = minf(1.0 / a, 255.0 / maxf(m, 1.0))
			d[i * 4] = int(minf(d[i * 4] * lift, 255.0))
			d[i * 4 + 1] = int(minf(d[i * 4 + 1] * lift, 255.0))
			d[i * 4 + 2] = int(minf(d[i * 4 + 2] * lift, 255.0))
		d[i * 4 + 3] = int(a * 255.0)
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)
