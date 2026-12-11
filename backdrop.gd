class_name Backdrop
extends RefCounted
# Scenery drawing shared by the Home wallpaper and the battle screen, so both
# look like the same world. Every function draws onto the CanvasItem you pass.
#
# A "scene" dictionary holds the few numbers that differ per screen:
#   size (Vector2), horizon_y (float), elite (bool), t (float, time)
# Build a city once with make_city() and keep it; it holds the random buildings.

const CYAN := Color(0.18, 0.9, 1.0)
const PURPLE := Color(0.71, 0.55, 1.0)

static func make_city(count: int = 46, seed_value: int = 7) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var city: Array = []
	for i in count:
		city.append({"x": rng.randf(), "h": rng.randf_range(6.0, 30.0), "w": rng.randf_range(6.0, 16.0),
			"ph": rng.randf() * TAU, "kind": rng.randi() % 4, "lit": rng.randf()})
	return city

static func make_stars(count: int = 80, seed_value: int = 3) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var stars: Array = []
	for i in count:
		stars.append(Vector3(rng.randf(), rng.randf(), rng.randf_range(0.6, 1.8)))
	return stars

static func planet_radius(size: Vector2) -> float:
	return size.x * 1.35

static func limb_y(size: Vector2, horizon_y: float, x: float) -> float:
	# Height of the planet's curved edge at screen x.
	var pr := planet_radius(size)
	var dx := x - size.x * 0.5
	return horizon_y + pr - sqrt(maxf(pr * pr - dx * dx, 0.0))

static func shield_y(size: Vector2, horizon_y: float, x: float, lift: float = 44.0) -> float:
	var u := (x - size.x * 0.5) / (size.x * 0.5)
	return horizon_y - lift * (1.0 - u * u)

# A soft round light: fourteen see-through discs laid on each other, from `radius` down to an eighth
# of it. It used to be drawn as fourteen circles, and on a phone every circle is its own draw call
# and its own little buffer made and thrown away each frame (a hunter, a wingman, a nebula: fourteen
# each, every frame). Now the same stack of discs is painted ONCE into a small picture and drawn as
# one quad, which batches with its neighbours (performance pass, 2026-11-30). The look is the same
# stack: on an additive layer the discs add up, on a normal layer they cover each other, so there is
# one picture for adding and one per strength for covering.
const GLOW_N := 14
const GLOW_PX := 64
static var _glow_tex := {}
static var FAST_SHAPES := true   # false = the old circles (to compare pictures and timings)

static func soft_glow(c: CanvasItem, centre: Vector2, radius: float, col: Color) -> void:
	var a: float = col.a * 0.16
	if not FAST_SHAPES:
		for i in GLOW_N:
			var t := float(i) / 13.0
			c.draw_circle(centre, lerpf(radius, radius * 0.12, t), Color(col, a))
		return
	if a <= 0.0 or radius <= 0.0:
		return
	var half: float = radius * (GLOW_PX * 0.5) / (GLOW_PX * 0.5 - 1.0)
	var rect := Rect2(centre.x - half, centre.y - half, half * 2.0, half * 2.0)
	var mat: Material = c.material
	if mat is CanvasItemMaterial and (mat as CanvasItemMaterial).blend_mode == CanvasItemMaterial.BLEND_MODE_ADD:
		# adding light: the centre gets fourteen times one disc; more than a whole picture's worth goes on in passes
		var total: float = a * GLOW_N
		var passes: int = maxi(ceili(total), 1)
		for i in passes:
			c.draw_texture_rect(_glow(0), rect, false, Color(col.r, col.g, col.b, total / passes))
		return
	c.draw_texture_rect(_glow(clampi(roundi(a * 250.0), 1, 250)), rect, false, Color(col.r, col.g, col.b, 1.0))

# the stack of discs as a picture: key 0 = for an additive layer (how many discs cover a point, as a
# share of fourteen), key n = for a normal layer with each disc at n / 250 see-through
static func _glow(key: int) -> Texture2D:
	if _glow_tex.has(key):
		return _glow_tex[key]
	var rt: float = GLOW_PX * 0.5 - 1.0
	var a: float = key / 250.0
	var lut := PackedByteArray()
	lut.resize(GLOW_PX * 3)   # (the corner of a quarter is 0.71 of the picture away, in quarter pixels)
	for j in lut.size():
		var d: float = j * 0.25
		var v := 0.0
		var through := 1.0
		for i in GLOW_N:
			var cov: float = clampf(rt * lerpf(1.0, 0.12, float(i) / 13.0) + 0.5 - d, 0.0, 1.0)
			if cov <= 0.0:
				break   # the discs only get smaller
			v += cov
			through *= 1.0 - a * cov
		lut[j] = clampi(roundi((v / GLOW_N if key == 0 else 1.0 - through) * 255.0), 0, 255)
	_glow_tex[key] = _radial_tex(GLOW_PX, lut)
	return _glow_tex[key]

# a round white picture `s` px across from its see-through along the radius (lut: one value a quarter
# pixel). Only one quarter is worked out in script, the other three are mirrored by the engine.
static func _radial_tex(s: int, lut: PackedByteArray) -> Texture2D:
	var h: int = s / 2
	var q := PackedByteArray()
	q.resize(h * h * 2)
	var last: int = lut.size() - 1
	for y in h:
		for x in h:
			var o: int = (y * h + x) * 2
			q[o] = 255
			q[o + 1] = lut[mini(int(sqrt((x + 0.5) * (x + 0.5) + (y + 0.5) * (y + 0.5)) * 4.0), last)]
	var quad := Image.create_from_data(h, h, false, Image.FORMAT_LA8, q)   # the bottom right quarter
	var img := Image.create_empty(s, s, false, Image.FORMAT_LA8)
	var all := Rect2i(0, 0, h, h)
	img.blit_rect(quad, all, Vector2i(h, h))
	quad.flip_x()
	img.blit_rect(quad, all, Vector2i(0, h))
	quad.flip_y()
	img.blit_rect(quad, all, Vector2i(0, 0))
	quad.flip_x()
	img.blit_rect(quad, all, Vector2i(h, 0))
	img.generate_mipmaps()   # (the project draws pictures with mipmaps: a small dot stays smooth)
	return ImageTexture.create_from_image(img)

# A filled circle as one batched quad (see soft_glow for why): a small white disc picture, tinted.
# ONE picture for every size (2026-12-02 perf audit: three sizes broke the draw batch wherever sparks, glows and
# shots interleaved); its mipmaps keep a small dot smooth.
static var _dot_tex := {}

static func dot(c: CanvasItem, centre: Vector2, radius: float, col: Color) -> void:
	if not FAST_SHAPES:
		c.draw_circle(centre, radius, col)
		return
	if radius <= 0.0:
		return
	var s := 128
	if not _dot_tex.has(s):
		var lut := PackedByteArray()
		lut.resize(s * 3)
		for j in lut.size():
			lut[j] = clampi(roundi(clampf(s * 0.5 - 0.5 - j * 0.25, 0.0, 1.0) * 255.0), 0, 255)
		_dot_tex[s] = _radial_tex(s, lut)
	var half: float = radius * (s * 0.5) / (s * 0.5 - 1.0)
	c.draw_texture_rect(_dot_tex[s], Rect2(centre.x - half, centre.y - half, half * 2.0, half * 2.0), false, col)

static func draw_sky(c: CanvasItem, size: Vector2, elite: bool, stars: Array, t: float, shift: float = 0.0) -> void:
	var top_col := Color(0.10, 0.05, 0.24) if elite else Color(0.04, 0.07, 0.20)
	var bot_col := Color(0.012, 0.016, 0.045)
	var glow := Color(0.45, 0.2, 0.9) if elite else Color(0.1, 0.4, 0.8)
	draw_sky_palette(c, size, stars, t, top_col, bot_col, glow, shift)

# The sky until Luna's painted layers arrive (LUNA-BRIEF-backgrounds.md). Depth comes from
# motion: stars in three depths (far = small, slow, dim; near = bigger, faster),
# twinkling, nebula clouds that drift and breathe, the odd shooting star, and a little
# parallax: `shift` (-0.5..0.5, where the pilot is across the screen) slides near
# layers more than far ones.
static func draw_sky_palette(c: CanvasItem, size: Vector2, stars: Array, t: float, top_col: Color, bot_col: Color, glow_col: Color, shift: float = 0.0) -> void:
	c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([top_col, top_col, bot_col, bot_col]))
	# nebula: three soft clouds on slow loops, the third a cooler tint
	var n1 := Vector2(size.x * (0.2 + 0.05 * sin(t * 0.031)), size.y * (0.28 + 0.03 * sin(t * 0.023 + 1.0))) - Vector2(shift * 10.0, 0)
	var n2 := Vector2(size.x * (0.85 + 0.04 * sin(t * 0.027 + 2.0)), size.y * (0.5 + 0.04 * cos(t * 0.019))) - Vector2(shift * 10.0, 0)
	var n3 := Vector2(size.x * (0.6 + 0.06 * cos(t * 0.017 + 0.5)), size.y * (0.12 + 0.03 * sin(t * 0.029))) - Vector2(shift * 7.0, 0)
	soft_glow(c, n1, 190.0 * (1.0 + 0.06 * sin(t * 0.11)), Color(glow_col, 0.14))
	soft_glow(c, n2, 210.0 * (1.0 + 0.06 * sin(t * 0.09 + 1.3)), Color(glow_col, 0.12))
	soft_glow(c, n3, 150.0, Color(glow_col.lerp(Color(0.5, 0.3, 1.0), 0.5), 0.08))
	draw_sky_extras(c, size, stars, t, shift, 1.0)

# Stars in three depths (twinkling, parallax) and the odd shooting star. Drawn over the
# code sky, and faintly over Luna's painted worlds so they still sparkle.
static func draw_sky_extras(c: CanvasItem, size: Vector2, stars: Array, t: float, shift: float, strength: float) -> void:
	# stars: z (0.6..1.8) is depth
	for st in stars:
		var z: float = st.z
		var d: float = (z - 0.6) / 1.2                      # 0 far .. 1 near
		if strength < 1.0 and d < 0.5:
			continue   # over a painting only the nearer stars show (asked first, night round 6: nothing below is needed for them)
		var y := fmod(st.y + t * 0.004 * (1.0 + d * 5.0), 1.0)
		var x := fposmod(st.x * size.x - shift * (3.0 + d * 16.0), size.x)
		var tw := 0.75 + 0.25 * sin(t * (1.3 + d * 2.0) + st.x * 61.0)
		var a := lerpf(0.25, 0.7, d) * tw * strength
		var col := Color(0.8, 0.9, 1.0, a) if d > 0.7 else Color(1, 1, 1, a)
		dot(c, Vector2(x, y * size.y), lerpf(0.5, 1.4, d), col)
	# a shooting star every ~9 s, somewhere across the top half
	var slot := floorf(t / 9.0)
	var ph := (t - slot * 9.0) / 0.8
	if ph < 1.0:
		var hx := fposmod(sin(slot * 12.9898) * 43758.5453, 1.0)
		var hy := fposmod(sin(slot * 78.233) * 12345.678, 1.0)
		var dir := Vector2(-1.0 if hx > 0.5 else 1.0, 0.45).normalized()
		var p0 := Vector2(size.x * (0.2 + 0.6 * hx), size.y * (0.08 + 0.3 * hy))
		var head := p0 + dir * ph * 170.0
		var fade := sin(ph * PI)
		var stex := _shoot_tex()
		if stex != null:   # Luna's shooting star (2 Dec): the head is at 86% of the picture's width
			var L := 150.0
			var nrm := Vector2(-dir.y, dir.x) * 14.0
			var back := head - dir * L * 0.86
			var fwd := head + dir * L * 0.14
			var col := Color(1, 1, 1, fade * strength)
			c.draw_polygon(PackedVector2Array([back - nrm, fwd - nrm, fwd + nrm, back + nrm]),
				PackedColorArray([col, col, col, col]),
				PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), stex)
			return
		c.draw_line(head - dir * 46.0, head, Color(0.8, 0.9, 1.0, 0.0), 1.0, true)
		c.draw_line(head - dir * 26.0, head, Color(0.85, 0.95, 1.0, 0.55 * fade * strength), 1.2, true)
		dot(c, head, 1.3, Color(1, 1, 1, 0.9 * fade * strength))

# Luna's painted world for an area (backdrops/<key>.webp), covering the screen with its
# bottom edge at bottom_y (the base strip sits on its ground). It is a little wider than
# the screen and slides slightly opposite the pilot (shift -0.5..0.5) for depth, and
# breathes very slowly so the sky never looks frozen.
static var _worlds := {}

# ---- Luna's LAYERED skies (Home round 2, dev199; tools/cut_home2.gd): skies/<planet>_stars
# (loops), _clouds (alpha from light), _planet, _glow (pulsing) and up to eight _float_N
# pieces that drift past. Parallax: the stars slide slowest, the clouds a little more, the
# floaters most; everything leans opposite the pilot (shift). draw_world uses them when they
# exist for the world's planet, else the flat painting.
const PLANET_OF := {"hive_a": "hive", "hive_b": "hive", "scrap": "scrap", "magma": "magma", "crystal": "crystal", "plasma": "plasma", "sentinel": "sentinel"}
static var _sky_tex := {}
static var _sky_has := {}

static func planet_of(key: String) -> String:
	return String(PLANET_OF.get(key, key))

static func has_sky_layers(key: String) -> bool:
	var p := planet_of(key)
	if not _sky_has.has(p):
		_sky_has[p] = ResourceLoader.exists("res://skies/%s_stars.webp" % p) and ResourceLoader.exists("res://skies/%s_planet.webp" % p)
	return _sky_has[p]

static func _sky(name: String) -> Texture2D:
	if not _sky_tex.has(name):
		var path := "res://skies/%s" % name
		_sky_tex[name] = load(path) if ResourceLoader.exists(path) else null
	return _sky_tex[name]

# a planet's eight floaters, looked up once (their names used to be put together eight times a frame)
static var _float_sets := {}

static func _floats(p: String) -> Array:
	if not _float_sets.has(p):
		var list: Array = []
		for i in FLOAT_LANES.size():
			list.append(_sky("%s_float_%d.png" % [p, i]))
		_float_sets[p] = list
	return _float_sets[p]

# the floaters' lanes: eight pieces, each on its own slow path across the sky (a sine on x,
# a crawl on y), the big one (cell 3) far and slow, the ship (cell 4) fast and small
const FLOAT_LANES := [
	{"y": 0.14, "spd": 0.012, "px": 44.0, "spin": 0.10, "phase": 0.0},
	{"y": 0.30, "spd": 0.016, "px": 36.0, "spin": -0.14, "phase": 2.1},
	{"y": 0.08, "spd": 0.010, "px": 40.0, "spin": 0.08, "phase": 4.0},
	{"y": 0.22, "spd": 0.005, "px": 96.0, "spin": 0.02, "phase": 1.2},
	{"y": 0.18, "spd": 0.040, "px": 30.0, "spin": 0.0, "phase": 3.3},
	{"y": 0.36, "spd": 0.020, "px": 20.0, "spin": 0.3, "phase": 0.7},
	{"y": 0.12, "spd": 0.024, "px": 18.0, "spin": -0.25, "phase": 5.0},
	{"y": 0.42, "spd": 0.018, "px": 22.0, "spin": 0.2, "phase": 2.8},
]

# CALM (a fight): the floaters are pushed back into the sky (first-hour audit: on stage 1 the big dark lit sphere
# drifting past read as an enemy). Smaller (CALM_SCALE), dimmer, and tinted to the haze of the far sky
# (CALM_TINT, CALM_ALPHA), so they are scenery, never targets. Luna's pictures are not changed, only how they sit.
const CALM_SCALE := 0.6
const CALM_ALPHA := 0.38
const CALM_TINT := Color(0.52, 0.6, 0.8)

static func draw_sky_layers(c: CanvasItem, size: Vector2, bottom_y: float, key: String, t: float, shift: float = 0.0, alpha: float = 1.0, calm: bool = false) -> void:
	var p := planet_of(key)
	var stars: Texture2D = _sky(p + "_stars.webp")
	var clouds: Texture2D = _sky(p + "_clouds.webp")
	var planet: Texture2D = _sky(p + "_planet.webp")
	var glow: Texture2D = _sky(p + "_glow.webp")
	if alpha >= 1.0:
		c.draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.012, 0.03))
	var col := Color(1, 1, 1, alpha)
	# the far stars: a little wider than the screen, looping downward very slowly
	var w: float = size.x * 1.12
	var h: float = w * stars.get_height() / stars.get_width()
	var x0: float = (size.x - w) * 0.5 - shift * size.x * 0.02
	var y0: float = fmod(t * 3.0, h)
	c.draw_texture_rect(stars, Rect2(x0, y0 - h, w, h), false, col)
	c.draw_texture_rect(stars, Rect2(x0, y0, w, h), false, col)
	if clouds != null:
		# the nebula: wider still, a touch faster, leaning more with the pilot
		var cw: float = size.x * 1.22
		var chh: float = cw * clouds.get_height() / clouds.get_width()
		var cx: float = (size.x - cw) * 0.5 - shift * size.x * 0.05
		var cy: float = fmod(t * 5.5, chh)
		var ccol := Color(1, 1, 1, 0.92 * alpha)
		c.draw_texture_rect(clouds, Rect2(cx, cy - chh, cw, chh), false, ccol)
		c.draw_texture_rect(clouds, Rect2(cx, cy, cw, chh), false, ccol)
	# the floaters, behind the planet (they pass behind the horizon)
	var fts: Array = _floats(p)
	for i in FLOAT_LANES.size():
		var ft: Texture2D = fts[i]
		if ft == null:
			continue
		var lane: Dictionary = FLOAT_LANES[i]
		var k: float = fposmod(t * float(lane.spd) + float(lane.phase) * 0.17, 1.0)   # 0..1 across
		var fx: float = lerpf(-0.12, 1.12, k) * size.x - shift * size.x * (0.08 if float(lane.px) < 60.0 else 0.03)
		var fy: float = (float(lane.y) + 0.03 * sin(t * 0.23 + float(lane.phase))) * size.y
		var px: float = float(lane.px) * size.x / 480.0 * (CALM_SCALE if calm else 1.0)
		var fs: Vector2 = ft.get_size() * (px / maxf(ft.get_width(), ft.get_height()))
		var fa: float = alpha * (0.85 if float(lane.px) < 60.0 else 0.7)
		c.draw_set_transform(Vector2(fx, fy), t * float(lane.spin) + float(lane.phase), Vector2.ONE)
		c.draw_texture_rect(ft, Rect2(-fs * 0.5, fs), false, Color(CALM_TINT, fa * CALM_ALPHA) if calm else Color(1, 1, 1, fa))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if calm:   # a thin veil of the sky's haze over it: behind the air, not in the fight
			soft_glow(c, Vector2(fx, fy), maxf(fs.x, fs.y) * 0.75, Color(CALM_TINT.darkened(0.55), 0.5 * alpha))
	# the planet along the bottom, breathing very slowly, and its atmosphere rim pulsing
	var zoom := 1.0 + 0.012 * sin(t * 0.07)
	var pw: float = size.x * 1.1 * zoom
	var ph: float = pw * planet.get_height() / planet.get_width()
	var prect := Rect2((size.x - pw) * 0.5 - shift * size.x * 0.04, bottom_y + 10.0 - ph, pw, ph)
	c.draw_texture_rect(planet, prect, false, col)
	if glow != null:
		c.draw_texture_rect(glow, prect, false, Color(1, 1, 1, alpha * (0.55 + 0.35 * (0.5 + 0.5 * sin(t * 0.8)))))
# THE PLANET AT THE TOP OF THE CAMPAIGN SKY (Rudy's idea, settled with Luna 5 Dec 2026; REVIEW-fight-top.md): the lower
# edge of the enemies' home planet, a dark crescent at the very top the bugs come down from. One picture a planet
# (skies/crown_<planet>.webp, cut from Luna's Expedition bodies by tools/cut_planet_crowns.gd, darkened and softened
# there), drawn still: no work a frame beyond the one picture. Luna's guard: a backdrop only. The fight draws it right
# after the sky, so every bug, shot and boss is drawn over it, and its lowest point (rim_y) stays inside the top bar's
# shade, above the card row and the playfield; the top bar's shade then darkens it further.
const CROWN_R := 440.0   # the planet's radius on the 480-wide screen (tools/cut_planet_crowns.gd: keep them equal)
const CROWN_H := 160.0   # the picture's height: from its lowest point up past the top of the screen and the notch

static func crown(key: String) -> Texture2D:
	return _sky("crown_%s.webp" % planet_of(key))

# the faint atmosphere along its rim, in the colour of Luna's planet (code glow only; her picture is not changed)
const CROWN_GLOW := {"hive": Color(0.45, 1.0, 0.45), "scrap": Color(1.0, 0.62, 0.3), "magma": Color(1.0, 0.42, 0.18),
	"crystal": Color(0.6, 0.9, 1.0), "plasma": Color(0.72, 0.5, 1.0), "sentinel": Color(1.0, 0.82, 0.4)}
const CROWN_GLOW_A := 0.45

static func draw_crown(c: CanvasItem, tex: Texture2D, width: float, rim_y: float, key: String = "") -> void:
	if tex == null:
		return
	var x0: float = (width - 480.0) * 0.5
	c.draw_texture_rect(tex, Rect2(x0, rim_y - CROWN_H, 480.0, CROWN_H), false)
	var gc: Color = CROWN_GLOW.get(planet_of(key), Color(0.7, 0.85, 1.0))
	var centre := Vector2(x0 + 240.0, rim_y - CROWN_R)
	var a0: float = atan2(sqrt(CROWN_R * CROWN_R - 240.0 * 240.0), 240.0)   # where the rim leaves the screen's sides
	c.draw_arc(centre, CROWN_R + 1.5, a0, PI - a0, 48, Color(gc, CROWN_GLOW_A * 0.35), 5.0)   # (no AA: it stays one batch)
	c.draw_arc(centre, CROWN_R - 0.5, a0, PI - a0, 48, Color(gc, CROWN_GLOW_A), 1.5)

# THE PLANET AT THE TOP OF HOME (Rudy's phone notes 7 Dec, item 1; SETTLED-2026-12-07.md): the stage's planet as a quarter
# disc at the top centre, cut by the screen's top edge, at about half of Luna's brightness with a soft haze on its rim
# (all baked into skies/crown_home_<planet>.webp by tools/cut_planet_crowns.gd, CROWNS=home). One picture, drawn still,
# scaled with the screen's width; the top bar sits over it, the Home fight's bugs are drawn over it (always brighter).
const HOME_R := 270.0      # the disc's radius on the 480-wide screen (tools/cut_planet_crowns.gd: keep them equal)
const HOME_SHOW := 0.6     # how much of the radius shows under the top edge
const HOME_HAZE := 22.0    # the baked haze around the rim
const HOME_K_MAX := 1.2    # on a wide screen (a tablet) the disc grows with the width only this far: it never swallows the top (review)

static func crown_home(key: String) -> Texture2D:
	return _sky("crown_home_%s.webp" % planet_of(key))

static func _home_k(width: float) -> float:
	return minf(width / 480.0, HOME_K_MAX)

# the rim's lowest point on screen (Home's own measure: where the disc ends, haze not counted)
static func home_planet_rim(width: float) -> float:
	return HOME_SHOW * HOME_R * _home_k(width)

static func draw_home_planet(c: CanvasItem, tex: Texture2D, width: float, alpha: float = 1.0) -> void:
	if tex == null or alpha <= 0.0:
		return
	var k: float = _home_k(width)
	var w: float = (HOME_R + HOME_HAZE) * 2.0 * k
	var h: float = (HOME_SHOW * HOME_R + HOME_HAZE) * k
	c.draw_texture_rect(tex, Rect2((width - w) * 0.5, 0.0, w, h), false, Color(1, 1, 1, alpha))

# HOME'S PLANET WEARS ITS CLOUDS (key lunaart, 9 Dec): Luna painted every planet in layers (body, a CLOUD RING, extras);
# Home showed the body alone. Her cloud ring (planets/exp_<n>_clouds.png, the one the Campaign page and the Expedition
# picker already turn) now lies over Home's disc and turns round the disc's own centre, very slowly: one full turn in
# HOME_CLOUD_TURN_S seconds, one direction, and a ring turning round its middle has no seam. Nothing is repainted: her
# layer is placed, scaled to the disc, dimmed like the disc (HOME_CLOUD_DARK = the cutter's HOME_DARK, so the Home
# fight's bugs stay the brightest things in the sky) and half seen (HOME_CLOUD_A, as on the Campaign page).
# `t` is the caller's own clock: Home's wallpaper only counts it inside its Motion.ambient loop, which does not run
# under Reduce motion or Battery saver, so the clouds stand still there (drawn once, at their resting turn).
const HOME_BODY_FOR := {"hive": 7, "scrap": 5, "magma": 2, "crystal": 4, "plasma": 10, "sentinel": 12}   # = tools/cut_planet_crowns.gd BODY_FOR (the quick check keeps them equal)
const HOME_BODY_PX := 560.0        # the globe's width on planets/exp_<n>_clouds.png (tools/cut_exp_planets.gd BODY_PX)
const HOME_CLOUD_TURN_S := 300.0   # one full turn every five minutes
const HOME_CLOUD_A := 0.5
const HOME_CLOUD_DARK := 0.55
static var _home_cloud_tex := {}

static func home_clouds(key: String) -> Texture2D:
	var p := planet_of(key)
	if not _home_cloud_tex.has(p):
		var path := "res://planets/exp_%d_clouds.png" % int(HOME_BODY_FOR.get(p, 0))
		_home_cloud_tex[p] = load(path) if HOME_BODY_FOR.has(p) and ResourceLoader.exists(path) else null
	return _home_cloud_tex[p]

# the turn of the ring at time t (radians; each planet starts at its own angle)
static func home_cloud_turn(key: String, t: float) -> float:
	return fposmod(t / HOME_CLOUD_TURN_S, 1.0) * TAU + float(int(HOME_BODY_FOR.get(planet_of(key), 0))) * 1.3

static func draw_home_clouds(c: CanvasItem, key: String, width: float, t: float, alpha: float = 1.0) -> void:
	var tex := home_clouds(key)
	if tex == null or alpha <= 0.0:
		return
	var k: float = _home_k(width)
	var centre := Vector2(width * 0.5, (HOME_SHOW - 1.0) * HOME_R * k)   # the disc's middle, above the top edge
	var sz := Vector2(tex.get_size()) * (HOME_R * 2.0 * k / HOME_BODY_PX)
	c.draw_set_transform(centre, home_cloud_turn(key, t), Vector2.ONE)
	c.draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, Color(HOME_CLOUD_DARK, HOME_CLOUD_DARK, HOME_CLOUD_DARK, HOME_CLOUD_A * alpha))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_world(c: CanvasItem, size: Vector2, bottom_y: float, key: String, stars: Array, t: float, shift: float = 0.0, alpha: float = 1.0, calm: bool = false) -> void:
	if has_sky_layers(key):   # Luna's layered sky when it exists (Home round 2)
		draw_sky_layers(c, size, bottom_y, key, t, shift, alpha, calm)
		draw_sky_extras(c, size, stars, t, shift, 0.35 * alpha)
		return
	if not _worlds.has(key):
		_worlds[key] = load("res://backdrops/%s.webp" % key)
	var tex: Texture2D = _worlds[key]
	var aspect: float = tex.get_width() / float(tex.get_height())
	var zoom := 1.0 + 0.012 * sin(t * 0.07)
	var w := maxf(size.x * 1.08, (bottom_y + 10.0) * aspect) * zoom
	var h := w / aspect
	var x := (size.x - w) * 0.5 - shift * size.x * 0.04
	if alpha >= 1.0:
		c.draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.012, 0.03))
	c.draw_texture_rect(tex, Rect2(x, bottom_y + 10.0 - h, w, h), false, Color(1, 1, 1, alpha))
	draw_sky_extras(c, size, stars, t, shift, 0.6 * alpha)

static func draw_horizon(c: CanvasItem, size: Vector2, horizon_y: float, elite: bool, city: Array, t: float, rim_in: Color = Color(0, 0, 0, 0)) -> void:
	var pr := planet_radius(size)
	var cx := size.x * 0.5
	var centre := Vector2(cx, horizon_y + pr)
	var rim := Color(0.45, 0.2, 0.9, 0.5) if elite else Color(0.15, 0.55, 0.95, 0.5)
	if rim_in.a > 0.0:
		rim = Color(rim_in, 0.5)
	# the planet: a huge dark disc with a lit edge
	c.draw_circle(centre, pr, Color(0.015, 0.02, 0.05))
	c.draw_arc(centre, pr, PI * 1.18, PI * 1.82, 48, Color(rim, 0.07), 14.0, true)
	c.draw_arc(centre, pr, PI * 1.18, PI * 1.82, 48, Color(rim, 0.22), 5.0, true)
	c.draw_arc(centre, pr, PI * 1.18, PI * 1.82, 48, rim, 1.6, true)
	# skyline: towers, spires and domes standing on the curve, with lit windows
	for b in city:
		var x: float = b.x * size.x
		var y := limb_y(size, horizon_y, x)
		var w: float = b.w
		var h: float = b.h
		var body := Color(0.035, 0.05, 0.11)
		match int(b.kind):
			0:  # block tower
				c.draw_rect(Rect2(x - w * 0.5, y - h, w, h + 3.0), body)
			1:  # stepped tower
				c.draw_rect(Rect2(x - w * 0.5, y - h * 0.6, w, h * 0.6 + 3.0), body)
				c.draw_rect(Rect2(x - w * 0.3, y - h, w * 0.6, h), body)
			2:  # spire
				c.draw_rect(Rect2(x - w * 0.5, y - h * 0.5, w, h * 0.5 + 3.0), body)
				c.draw_colored_polygon(PackedVector2Array([Vector2(x - w * 0.5, y - h * 0.5), Vector2(x + w * 0.5, y - h * 0.5), Vector2(x, y - h * 1.3)]), body)
				dot(c, Vector2(x, y - h * 1.3), 1.4, Color(1.0, 0.35, 0.42, 0.5 + 0.5 * sin(t * 2.0 + b.ph)))
			3:  # dome
				c.draw_rect(Rect2(x - w * 0.5, y - h * 0.5, w, h * 0.5 + 3.0), body)
				dot(c, Vector2(x, y - h * 0.5), w * 0.5, body)
		c.draw_line(Vector2(x - w * 0.5, y - h * (0.5 if int(b.kind) > 1 else 1.0)), Vector2(x + w * 0.5, y - h * (0.5 if int(b.kind) > 1 else 1.0)), Color(rim, 0.3), 1.2)
		if sin(t * 0.5 + b.ph * 3.0) > -0.2:
			var rows := int(h / 6.0)
			for r in rows:
				if fmod(b.lit * 7.0 + float(r) * 1.7, 1.0) < 0.55:
					c.draw_rect(Rect2(x - 1.0, y - h + 3.0 + r * 6.0, 2.0, 2.0), Color(1.0, 0.85, 0.5, 0.6))

static func draw_shield(c: CanvasItem, size: Vector2, horizon_y: float, elite: bool, strength: float = 1.0, lift: float = 44.0) -> void:
	var pts := PackedVector2Array()
	var x := 0.0
	while x <= size.x + 12.0:
		pts.append(Vector2(x, shield_y(size, horizon_y, x, lift)))
		x += 12.0
	var col := PURPLE if elite else CYAN
	c.draw_polyline(pts, Color(col, 0.06 * strength), 12.0, true)
	c.draw_polyline(pts, Color(col, 0.14 * strength), 5.0, true)
	c.draw_polyline(pts, Color(col, 0.2 + 0.3 * strength), 1.6, true)

# the points remembered by their arguments (night round 6): the field is the same every frame, only the
# shield and hull arcs move; a small store, emptied when full so it never grows
static var _ell_memo := {}
static func _ell_pts(centre: Vector2, rx: float, ry: float, a0: float, a1: float, steps: int = 40) -> PackedVector2Array:
	var mk := [centre, rx, ry, a0, a1, steps]
	if _ell_memo.has(mk):
		return _ell_memo[mk]
	if _ell_memo.size() >= 48:
		_ell_memo.clear()
	var out := _ell_calc(centre, rx, ry, a0, a1, steps)
	_ell_memo[mk] = out
	return out

static func _ell_calc(centre: Vector2, rx: float, ry: float, a0: float, a1: float, steps: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(steps + 1):
		var a := lerpf(a0, a1, float(i) / steps)
		pts.append(centre + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

static func inside_field(centre: Vector2, rx: float, ry: float, p: Vector2) -> bool:
	var dx := (p.x - centre.x) / rx
	var dy := (p.y - centre.y) / ry
	return dx * dx + dy * dy <= 1.0

static func draw_force_field(c: CanvasItem, centre: Vector2, rx: float, ry: float, shield: float, hull: float, t: float, elite: bool = false, hit_t: float = 0.0, shell: Texture2D = null, tint: Color = Color(0, 0, 0, 0)) -> void:
	# The base's force field: a wide translucent dome (half ellipse rx by ry) with
	# a hex lattice, an outer arc that shortens as the shield drains (symmetric
	# from the top) and an inner warm arc for the hull. shield/hull are 0..1.
	var col := PURPLE if elite else (CYAN.lerp(Color(tint, 1.0), 0.8) if tint.a > 0.0 else CYAN)   # tint: a whole base theme fielded (Base.THEMES) colours the shield
	if shield > 0.0 and shell != null:
		# Luna s dome shell (effects pack 2, painted white): coloured here, dimmer as the shield is lost,
		# breathing a little, flashing white when the base is hit
		var sr := Rect2(centre.x - rx, centre.y - ry, rx * 2.0, ry)
		c.draw_texture_rect(shell, sr, false, Color(col.lerp(Color.WHITE, 0.15), (0.4 + 0.6 * shield) * (0.9 + 0.1 * sin(t * 2.0))))
		if hit_t >= 0.0 and hit_t < 0.5:
			c.draw_texture_rect(shell, sr, false, Color(1, 1, 1, (1.0 - hit_t / 0.5) * 0.8))
	elif shield > 0.0:
		var fill := _ell_pts(centre, rx, ry, PI, TAU)
		c.draw_colored_polygon(fill, Color(col, 0.05 + 0.05 * shield))
		var hs := 15.0
		var row := 0
		var y := centre.y - ry + 6.0
		while y < centre.y:
			var x := centre.x - rx + (hs * 0.75 if row % 2 == 1 else 0.0)
			while x < centre.x + rx:
				var p := Vector2(x, y)
				if inside_field(centre, rx - 7.0, ry - 7.0, p):
					var hexa := PackedVector2Array()
					for k in 7:
						var ang := TAU * float(k) / 6.0
						hexa.append(p + Vector2(cos(ang), sin(ang)) * hs * 0.5)
					var shimmer := 0.06 + 0.05 * sin(t * 2.0 + x * 0.05 + y * 0.03)
					c.draw_polyline(hexa, Color(col, shimmer * (0.4 + 0.6 * shield)), 1.0, true)
				x += hs * 1.5
			y += hs * 0.5
			row += 1
	c.draw_polyline(_ell_pts(centre, rx, ry, PI, TAU), Color(col, 0.12), 1.0, true)
	var half := PI * 0.5 * shield
	if shield > 0.0:
		var arc := _ell_pts(centre, rx, ry, -PI / 2.0 - half, -PI / 2.0 + half)
		c.draw_polyline(arc, Color(col, 0.10), 14.0, true)
		c.draw_polyline(arc, Color(col, 0.25), 6.0, true)
		c.draw_polyline(arc, Color(col, 0.95), 2.2, true)
	draw_hull_arc(c, centre, rx - HULL_IN, ry - HULL_IN, hull, t)   # c1base: the hull readable (it was a fixed 2 px orange arc)
	if hit_t >= 0.0 and hit_t < 0.5:
		var k := hit_t / 0.5
		c.draw_polyline(_ell_pts(centre, rx * (1.0 + 0.08 * k), ry * (1.0 + 0.12 * k), PI, TAU), Color(1, 1, 1, (1.0 - k) * 0.5), 3.0, true)

# ---- THE HULL ARC (c1base, COMBAT-PLAN Pass 1: "the base readable"). The hull is what loses fights, and it was one
# 2 px orange line that never changed. Now: a thick arc under the shield's (the two stay two indicators: the shield
# is the cool outer line, the hull the warm inner band), shortening from both ends toward the top as before, with
#   - a NOTCH at half on each side (the 2-star rule is "keep the hull above half"): the arc's ends pass it at 50%;
#   - three STATES, never told by colour alone: whole (a solid pale-gold band), DAMAGED under 50% (orange, broken into
#     long segments), CRITICAL under 25% (warning red, UIKit.T_WARN, short segments far apart, thinner);
#   - a dark bed under it, so it reads on any planet.
# The critical band swells slowly (a gentle light, not a flicker); with "Reduce motion" it stands still.
const HULL_IN := 12.0            # how far inside the shield's arc the hull band runs
const HULL_W := 5.0
const HULL_N := 96               # steps of the half ellipse the band is cut on (a segment's place never crawls)
const HULL_HALF := 0.5
const HULL_CRIT := 0.25
const HULL_OK_COL := Color(1.0, 0.86, 0.55)
const HULL_LOW_COL := Color(1.0, 0.55, 0.2)
# (follow3) the CRITICAL band against the red warning light: a dark keyline under each piece, the piece itself paler and hotter
const HULL_KEY := Color(0.03, 0.0, 0.02)
const HULL_KEY_A := 0.92
const HULL_KEY_W := 5.0          # px wider than the band (2.5 a side)
const HULL_HOT := Color(1.0, 0.9, 0.84)
const HULL_HOT_K := 0.6          # how far the critical band goes from the warning token toward HULL_HOT

# 0 = whole, 1 = damaged (under half), 2 = critical (under a quarter)
static func hull_state(hull: float) -> int:
	return 2 if hull < HULL_CRIT else (1 if hull < HULL_HALF else 0)

# how a state looks: {col, w = width, per / on = of every `per` steps `on` are drawn (per 0 = solid)}
static func hull_look(state: int) -> Dictionary:
	match state:
		2: return {"col": UIKit.T_WARN, "w": HULL_W - 0.5, "per": 4, "on": 2}
		1: return {"col": HULL_LOW_COL, "w": HULL_W - 0.5, "per": 6, "on": 4}
	return {"col": HULL_OK_COL, "w": HULL_W, "per": 0, "on": 0}

# the runs of steps drawn for this much hull: [[from, to], ...] (step indices on the HULL_N grid, to = one past)
static func hull_runs(hull: float) -> Array:
	var out: Array = []
	if hull <= 0.0:
		return out
	var lk := hull_look(hull_state(hull))
	var mid: int = HULL_N / 2
	var reach: int = clampi(ceili(mid * clampf(hull, 0.0, 1.0)), 1, mid)
	var per: int = int(lk.per)
	var from := -1
	for i in range(mid - reach, mid + reach + 1):
		var j: int = i - mid if i >= mid else mid - 1 - i   # counted outward from the top, the same on both sides
		var on: bool = i < mid + reach and (per == 0 or j % per < int(lk.on))
		if on and from < 0:
			from = i
		elif not on and from >= 0:
			out.append([from, i])
			from = -1
	return out

static func draw_hull_arc(c: CanvasItem, centre: Vector2, rx: float, ry: float, hull: float, t: float) -> void:
	var pts := _ell_pts(centre, rx, ry, PI, TAU, HULL_N)
	var st := hull_state(hull)
	var lk := hull_look(st)
	var col: Color = lk.col
	c.draw_polyline(pts, Color(col, 0.13 if st == 0 else 0.26), 1.5, true)   # the faint track: how much is gone (in the state s colour)
	for side in [HULL_N / 4, HULL_N * 3 / 4]:   # the notch at half, on both sides: a short tick across the track
		var p: Vector2 = pts[side]
		var n: Vector2 = Vector2((p.x - centre.x) / maxf(rx * rx, 1.0), (p.y - centre.y) / maxf(ry * ry, 1.0)).normalized()
		c.draw_line(p - n * 6.5, p + n * 6.5, Color(0.0, 0.01, 0.03, 0.6), 4.0, true)
		c.draw_line(p - n * 5.5, p + n * 5.5, Color(1.0, 0.97, 0.9, 0.9), 1.8, true)
	if hull <= 0.0:
		return
	var a := 0.95
	if st == 2:   # critical: a slow swell (never a flicker); still under "Reduce motion"
		var mo := UIKit.mo()
		if not (mo != null and mo.reduced):
			a = 0.78 + 0.2 * (0.5 + 0.5 * sin(t * 2.6))
	# (review: the pieces are cut once for a hull step and kept, not sliced again every frame; the band is drawn once
	# over its glow, not twice; on battery saver the glow and the lit spine are left out: the state is still told by
	# the colour AND the broken band. Critical was 25 smoothed lines a frame, now 20, and 10 on battery saver.)
	var lite: bool = Perf.lite()
	if st == 2:   # (follow3) the fight draws the base AFTER this arc, and the critical red light behind the dome is wide enough to lie over it: the base draws the remaining pieces once more, over that light (hull_over_wash)
		_hull_again = [Engine.get_frames_drawn(), c.get_instance_id(), centre, rx, ry, hull, a]
	for seg: PackedVector2Array in _hull_segs(pts, centre, rx, ry, hull):
		if st == 2:
			# (follow3, 9 Dec: under a quarter the red band lay in its own red glow inside the red warning light, red on red
			# on red, and what was LEFT of the hull could not be told at a glance.) The remaining hull now stands apart:
			# the glow first, UNDER a dark keyline (it used to lie over the dark bed and wash it out), then the band in a
			# paler, hot red with a near-white spine. The state's colour is still the warning token (hull_look); the short
			# far-apart pieces still tell "critical" without colour.
			if not lite:
				c.draw_polyline(seg, Color(1.0, 0.2, 0.22, 0.3 * a), float(lk.w) + 9.0, true)
			c.draw_polyline(seg, Color(HULL_KEY, HULL_KEY_A), float(lk.w) + HULL_KEY_W, true)
			c.draw_polyline(seg, Color(col.lerp(HULL_HOT, HULL_HOT_K), a), float(lk.w), true)
			if not lite:
				c.draw_polyline(seg, Color(col.lerp(Color.WHITE, 0.85), a * 0.9), 1.6, true)
			continue
		c.draw_polyline(seg, Color(0.0, 0.01, 0.03, 0.55), float(lk.w) + 2.5, true)   # the dark bed
		c.draw_polyline(seg, Color(col, a), float(lk.w), true)
		if not lite:
			c.draw_polyline(seg, Color(col.lerp(Color.WHITE, 0.55), a * 0.75), 1.2, true)   # a lit spine, so the band is a band and not a smear

# (follow3) THE REMAINING HULL OVER THE RED LIGHT. Called by the base right after it has laid the critical light behind
# the dome: the pieces of the critical band this same canvas drew earlier this frame are drawn again on top of it
# (keyline, band, spine: the look of draw_hull_arc), so what is left of the hull is never red under a red wash.
static var _hull_again: Array = []
static func hull_over_wash(c: CanvasItem) -> bool:
	if _hull_again.size() < 7 or int(_hull_again[0]) != Engine.get_frames_drawn() or int(_hull_again[1]) != c.get_instance_id():
		return false
	var centre: Vector2 = _hull_again[2]
	var rx: float = _hull_again[3]
	var ry: float = _hull_again[4]
	var hull: float = _hull_again[5]
	var a: float = _hull_again[6]
	var lk := hull_look(2)
	var col: Color = lk.col
	var lite: bool = Perf.lite()
	for seg: PackedVector2Array in _hull_segs(_ell_pts(centre, rx, ry, PI, TAU, HULL_N), centre, rx, ry, hull):
		c.draw_polyline(seg, Color(HULL_KEY, HULL_KEY_A), float(lk.w) + HULL_KEY_W, true)
		c.draw_polyline(seg, Color(col.lerp(HULL_HOT, HULL_HOT_K), a), float(lk.w), true)
		if not lite:
			c.draw_polyline(seg, Color(col.lerp(Color.WHITE, 0.85), a * 0.9), 1.6, true)
	return true

static var _hull_seg_memo := {}
static func _hull_segs(pts: PackedVector2Array, centre: Vector2, rx: float, ry: float, hull: float) -> Array:
	var key := [centre, rx, ry, hull_state(hull), clampi(ceili((HULL_N / 2) * clampf(hull, 0.0, 1.0)), 1, HULL_N / 2)]
	if _hull_seg_memo.has(key):
		return _hull_seg_memo[key]
	if _hull_seg_memo.size() >= 64:
		_hull_seg_memo.clear()
	var out: Array = []
	for run in hull_runs(hull):
		var seg := pts.slice(int(run[0]), int(run[1]) + 1)
		if seg.size() >= 2:
			out.append(seg)
	_hull_seg_memo[key] = out
	return out

# ---- THE CORE BASE (2026-11-10; Rudy picked "core and pods" over a skyline deck and a carrier hull).
# One core at the bottom centre, four round pods on arms around it, all under the force field. It
# takes the painted strip's place in the fight. Everything here is a STAND-IN drawn in code until
# Luna's pieces land (LUNA-BRIEF-base-core.md: base2_core + _core_light, base2_pod_1..3, base2_arm,
# nine b_<id> building pictures); the layout numbers stay, the shapes get swapped for her art.
# Offsets are from the field's centre point (width / 2, base_y), for a 480-wide screen.
const POD_OFFS := [Vector2(-175, -30), Vector2(-95, -66), Vector2(95, -66), Vector2(175, -30)]
const POD_R := 23.0
const CORE_R := 60.0
const CORE_EYE := Vector2(0, -10)   # the core s light, from the same centre point (Luna s dome then sits on the bottom edge)
const BASE_NAVY := Color(0.055, 0.09, 0.157)
const BASE_EDGE := Color(0.165, 0.24, 0.39)

# THE BIGGER BASE of the Base tab (SETTLED 7 Dec, "BASE TAB": the deck is the star, drawn 1.3x there; the fight
# keeps 1.0). `s` grows the pods and the buildings by s; the core grows a little less (CORE_GROW), so the inner
# pods do not sink into the dome; the row spreads by s upwards but across only as far as the page allows (the
# outer pods' rims stay on the screen).
const CORE_GROW := 0.7

static func spread(s: float) -> float:
	if s <= 1.0:
		return s
	return minf(s, (240.0 - POD_D * 0.5 * s - 12.0) / absf(POD_OFFS[0].x))

static func core_scale(s: float) -> float:
	return 1.0 + (s - 1.0) * CORE_GROW

static func pod_pos(i: int, width: float, base_y: float, s: float = 1.0) -> Vector2:
	var o: Vector2 = POD_OFFS[i]
	return Vector2(width * 0.5, base_y) + Vector2(o.x * spread(s), o.y * s) * (width / 480.0)

static func core_eye(width: float, base_y: float, s: float = 1.0) -> Vector2:
	return Vector2(width * 0.5, base_y) + CORE_EYE * (width / 480.0) * core_scale(s)

# pods: one entry per slot {"open": bool, "col": Color, "tex": Texture2D or null, "level": int,
# "flash": 0..1}; an entry without "tex" is an empty slot. power = the shield's share (0 = the
# shield is down: the core turns amber and the pulses along the arms stop). theme = the colour of a
# base theme fielded whole (Base.THEMES; alpha 0 = none): the core light and a rim round every pod wear
# it (a stand-in until Luna paints a dressed base per theme).
# sc = the size (1.0 in the fight; the Base tab's deck draws it bigger, see spread). A pod may also carry "lift"
# (0..1: the pod picked on the Base tab grows 12% and glows in its colour) and "dim" (0..1: the others step back).
static func draw_core_base(c: CanvasItem, width: float, base_y: float, bottom_y: float, t: float, pods: Array, power: float, theme: Color = Color(0, 0, 0, 0), sc: float = 1.0) -> void:
	if has_base_art():   # Luna s pieces are in: draw those (the shapes below stay as the fallback)
		_draw_core_art(c, width, base_y, t, pods, power, theme, sc)
		return
	var k := width / 480.0
	var eye := core_eye(width, base_y)
	var live := power > 0.0
	var core_col := (Color(theme, 1.0) if theme.a > 0.0 else CYAN) if live else Color(1.0, 0.55, 0.25)
	# arms first, so the core and the pods sit on their ends
	for i in mini(pods.size(), POD_OFFS.size()):
		var pd: Dictionary = pods[i]
		var p := pod_pos(i, width, base_y)
		var on: bool = bool(pd.get("open", false)) and pd.get("tex") != null
		c.draw_line(eye, p, BASE_NAVY, 7.0 * k, true)
		c.draw_line(eye, p, BASE_EDGE if not on else Color(Color(pd.col), 0.45), 1.5, true)
		if on and live:   # a bead of light runs from the core out to the pod
			var u := fposmod(t * 0.55 + i * 0.27, 1.0)
			dot(c, eye.lerp(p, u), 2.2 * k, Color(Color(pd.col), 0.9 * sin(u * PI)))
	# the core: a low dome sunk into the bottom edge
	var dome := _ell_pts(Vector2(width * 0.5, bottom_y), CORE_R * k, CORE_R * k, PI, TAU, 36)
	c.draw_colored_polygon(dome, BASE_NAVY)
	c.draw_polyline(dome, BASE_EDGE, 1.5, true)
	c.draw_arc(Vector2(width * 0.5, bottom_y), CORE_R * k * 0.78, PI * 1.12, PI * 1.38, 12, Color(BASE_EDGE, 0.8), 1.2, true)
	c.draw_arc(Vector2(width * 0.5, bottom_y), CORE_R * k * 0.78, PI * 1.62, PI * 1.88, 12, Color(BASE_EDGE, 0.8), 1.2, true)
	var beat := 0.5 + 0.5 * sin(t * 2.4)
	dot(c, eye, 21.0 * k, Color(0.027, 0.047, 0.094))
	c.draw_arc(eye, 21.0 * k, 0.0, TAU, 40, Color(core_col, 0.55 + 0.35 * beat), 1.6, true)
	c.draw_arc(eye, (21.0 + 5.0 * beat) * k, 0.0, TAU, 40, Color(core_col, 0.22 * (1.0 - beat)), 1.0, true)
	dot(c, eye, (9.0 + 1.6 * beat) * k * (0.55 + 0.45 * clampf(power, 0.0, 1.0) if live else 0.7), core_col)
	dot(c, eye, 3.6 * k, Color(1, 1, 1, 0.95))
	# the pods
	for i in mini(pods.size(), POD_OFFS.size()):
		var pd: Dictionary = pods[i]
		var p := pod_pos(i, width, base_y)
		var r := POD_R * k
		if not bool(pd.get("open", false)):   # a slot not opened yet: a dim, dashed ring
			dot(c, p, r, Color(BASE_NAVY, 0.9))
			for s in 10:
				c.draw_arc(p, r, TAU * s / 10.0, TAU * (s + 0.55) / 10.0, 5, Color(0.45, 0.55, 0.72, 0.8), 1.3, true)
			continue
		dot(c, p, r, BASE_NAVY)
		if pd.get("tex") == null:   # open, nothing built on it
			c.draw_arc(p, r, 0.0, TAU, 40, BASE_EDGE, 1.5, true)
			c.draw_line(p - Vector2(5 * k, 0), p + Vector2(5 * k, 0), BASE_EDGE, 1.5, true)
			c.draw_line(p - Vector2(0, 5 * k), p + Vector2(0, 5 * k), BASE_EDGE, 1.5, true)
			continue
		var col: Color = pd.col
		var fl: float = clampf(float(pd.get("flash", 0.0)), 0.0, 1.0)
		var lv: int = int(pd.get("level", 1))
		dot(c, p, r - 4.0 * k, Color(0.027, 0.047, 0.094))
		c.draw_arc(p, r, 0.0, TAU, 40, col.lerp(Color.WHITE, fl), 2.0 + 1.5 * fl, true)
		if theme.a > 0.0:   # a whole theme: its colour as an outer rim
			c.draw_arc(p, r + 2.5 * k, 0.0, TAU, 40, Color(theme, 0.75 + 0.2 * sin(t * 2.0 + i)), 1.6, true)
		if lv >= 5:    # four plates round the ring (the pod's second look)
			for s in 4:
				var a := TAU * s / 4.0 - PI / 4.0
				c.draw_arc(p, r + 4.0 * k, a - 0.28, a + 0.28, 8, Color(col, 0.9), 3.0 * k, true)
		if lv >= 10:   # a halo floating off it (the third look)
			c.draw_arc(p, r + 9.0 * k, t * 0.6, t * 0.6 + TAU * 0.8, 36, Color(col, 0.55), 1.2, true)
		if bool(pd.get("evo", false)):   # an EVOLVED building (Base.EVOS): slow rings of light breathing out from the pod
			for ei in 2:
				var eu := fposmod(t * 0.33 + i * 0.21 + ei * 0.5, 1.0)
				c.draw_arc(p, r + (2.0 + 13.0 * eu) * k, 0.0, TAU, 48, Color(col.lerp(Color.WHITE, 0.35), 0.75 * (1.0 - eu) * (1.0 - eu)), 2.6 * (1.0 - eu) + 0.6, true)
		if fl > 0.0:
			c.draw_arc(p, r + (4.0 + 14.0 * (1.0 - fl)) * k, 0.0, TAU, 40, Color(col, 0.7 * fl), 1.5, true)
		var tx: Texture2D = pd.tex
		var half := 13.0 * k * (1.0 + 0.12 * fl)
		c.draw_texture_rect(tx, Rect2(p - Vector2(half, half), Vector2(half, half) * 2.0), false)

# a dark wash under the force field so the core and pods read against a busy planet surface
static func draw_base_shade(c: CanvasItem, centre: Vector2, rx: float, ry: float) -> void:
	c.draw_colored_polygon(_ell_pts(centre, rx, ry, PI, TAU), Color(0.02, 0.04, 0.09, 0.5))

# ---- THE CORE BASE in Luna's art (2026-11-10; tools/cut_base2.gd -> base/core, core_light,
# pod_1..3, arm, bld_<id>). The numbers come from the cutter's print-out: the light's middle sits
# at CORE_EYE_IN of the core picture, a plain pod fills POD_FILL of the shared pod picture.
const CORE_W := 156.0                        # the core picture's width on a 480 screen
const CORE_ASPECT := 0.6583                  # its height / width
const CORE_EYE_IN := Vector2(0.5001, 0.7578)
const POD_FILL := 0.8889
const POD_LOOK_FILL := {"pod_1": 0.8889, "pod_2": 0.961, "pod_3": 0.992}   # how much of the shared 256 px picture each pod look fills
# a building picture's size on its pod, so all nine cover about the same area (from each picture's outline)
const BLD_FIT := {"bld_armory": 0.91, "bld_hangar": 1.12, "bld_medbay": 1.11, "bld_plating": 1.0, "bld_radar": 0.95,
	"bld_reactor": 0.9, "bld_refinery": 0.98, "bld_repair_bay": 1.03, "bld_shield_gen": 0.93}
const POD_D := 68.0                          # a plain pod's diameter on a 480 screen
# THE THEME CORES (Luna 2026-12-02; tools/cut_base2.gd CUT_ONLY=cores -> base/core_<theme>.png): with a whole
# theme fielded (Base.full_theme) the core wears her dressed core. Each picture's crop as shares of the plain
# core's (her antenna, drill and steam reach past it), so it sits exactly where the plain core sits. Starfall
# has none yet: the plain core with its colour.
const CORE_THEME_RECT := {
	"fortress": Rect2(0.0, 0.0, 1.0, 1.0),
	"war_machine": Rect2(-0.0147, -0.1465, 1.0325, 1.1465),
	"lifeline": Rect2(-0.0283, -0.0605, 1.0577, 1.0605),
	"prospector": Rect2(-0.0157, -0.0430, 1.0325, 1.0430),
}

# the whole theme a base colour belongs to (the fight and the Base tab hand the core its theme's colour, Base.theme_col)
static func theme_of_col(col: Color) -> String:
	if col.a <= 0.0:
		return ""
	for th in Base.THEME_ORDER:
		if Base.theme_col(String(th)).is_equal_approx(Color(col, 1.0)):
			return String(th)
	return ""
static var _base_tex := {}
# THE FIRST MINUTES (first_minutes.gd): set by the caller round draw_core_base, like `wound`, and put back to 0.
static var fm_sleep := 0.0   # 1 = the whole base asleep (a new save before its first building): the art at SLEEP_V
static var fm_dark := 0.0    # 1 = the core's own light out (until the fight's lesson): its body at DARK_V
const SLEEP_V := 0.37        # "dimmed to about 35-40%"
const DARK_V := 0.8

# (nightui, 11 Dec) THE STANDBY LIGHT: Luna's fx/ui/core_standby_light.png (tools/cut_night_ui.gd) is cut on the dome's
# own 400x263 canvas, so it lies over base/core.png rect for rect, exactly where she painted it. Shown only while the base
# sleeps (fm_sleep: a new save before its first building; it fades out with the wake). One breath every STANDBY_S seconds,
# its light between STANDBY_LO and 1; still at STANDBY_STILL under Reduce motion / Battery saver.
const STANDBY_S := 3.6
const STANDBY_LO := 0.55
const STANDBY_STILL := 0.85
const STANDBY_TEX: Texture2D = preload("res://fx/ui/core_standby_light.png")   # (preloaded: a picture first loaded inside a draw shows white)

static func standby_tex() -> Texture2D:
	return STANDBY_TEX

static func standby_k(t: float) -> float:
	var m := UIKit.mo()
	if m == null or not m.ambient_allowed():
		return STANDBY_STILL
	return lerpf(STANDBY_LO, 1.0, 0.5 + 0.5 * sin(t * TAU / STANDBY_S))

static func _draw_standby(c: CanvasItem, cr: Rect2, t: float, az: float) -> void:
	var tx := standby_tex()
	if tx == null:
		return
	c.draw_texture_rect(tx, cr, false, Color(1, 1, 1, standby_k(t) * az))

static func base_art(name: String) -> Texture2D:
	if not _base_tex.has(name):
		var p := "res://base/%s.png" % name
		_base_tex[name] = load(p) if ResourceLoader.exists(p) else null
	return _base_tex[name]

static func has_base_art() -> bool:
	return base_art("core") != null and base_art("core_light") != null and base_art("pod_1") != null and base_art("arm") != null

# BLD_FIT is kept per building: a later look (bld_<id>_t2 / _t3, Base.pic) is cut on the same square, so it
# shares its building's fit
static func _fit_of(tx: Texture2D) -> float:
	var nm := tx.resource_path.get_file().get_basename()
	if nm.length() > 3 and nm.substr(nm.length() - 3, 2) == "_t":
		nm = nm.substr(0, nm.length() - 3)
	return float(BLD_FIT.get(nm, 1.0))

static func _draw_core_art(c: CanvasItem, width: float, base_y: float, t: float, pods: Array, power: float, theme: Color, s: float = 1.0) -> void:
	var k := width / 480.0
	var ks := k * s                      # pods and buildings (the Base tab's deck: s = 1.3)
	var kc := k * core_scale(s)          # the core
	var eye := core_eye(width, base_y, s)
	var live := power > 0.0
	var beat := 0.5 + 0.5 * sin(t * 2.4)
	# c1base, THE BASE SHOWS ITS WOUNDS (the fight hands them in Backdrop.wound; empty = the Base tab, the store art: as before)
	var ws: Dictionary = wound
	var hurt: bool = not ws.is_empty()
	var w_hull: float = clampf(float(ws.get("hull", 1.0)), 0.0, 1.0)
	var w_fall: float = clampf(float(ws.get("fall", 0.0)), 0.0, 1.0)
	var w_still: bool = bool(ws.get("still", false))
	var wt: float = float(ws.get("t", t))
	var crit: bool = hurt and (w_hull < HULL_CRIT or w_fall > 0.0)
	# THE FIRST MINUTES (fm_sleep / fm_dark, set by the fight and the Base tab's deck round this call): a base asleep is
	# Luna's own art dimmed to SLEEP_V (no light, no beads, bare pads); a core whose light is still out keeps its body
	# a little dim. Tint and light only: nothing of hers is redrawn.
	var az: float = clampf(fm_sleep, 0.0, 1.0)
	var dk: float = clampf(fm_dark, 0.0, 1.0)
	var body_v: float = lerpf(1.0, SLEEP_V / DARK_V, az) * lerpf(1.0, DARK_V, dk)
	var slp := Color(body_v, body_v, minf(body_v * 1.06, 1.0), 1.0)
	if hurt:   # the base BREATHES: slow at rest (one breath in about five seconds), a still light under "Reduce motion"
		beat = 0.6 if w_still else 0.5 + 0.5 * sin(wt * BREATH_REST)
	# arms: Luna's strut stretched from the core to each pod, its light line in the building's colour
	var arm := base_art("arm")
	for i in mini(pods.size(), POD_OFFS.size()):
		var pd: Dictionary = pods[i]
		var p := pod_pos(i, width, base_y, s)
		var on: bool = bool(pd.get("open", false)) and pd.get("tex") != null
		var lift: float = clampf(float(pd.get("lift", 0.0)), 0.0, 1.0)
		var len := eye.distance_to(p)
		var th := 9.0 * ks
		c.draw_set_transform(eye, (p - eye).angle(), Vector2.ONE)
		var tint := Color(0.55, 0.6, 0.7, 0.85)
		if on:
			tint = Color(pd.col).lerp(Color.WHITE, 0.45 - 0.25 * lift)
		elif not bool(pd.get("open", false)):
			tint = Color(0.35, 0.4, 0.5, 0.55)
		var a_dark: float = pod_dark(i, w_hull, w_fall, float(pd.get("flash", 0.0))) if hurt else 0.0
		c.draw_texture_rect(arm, Rect2(0, -th * 0.5, len, th), false, tint * _dim_tint(float(pd.get("dim", 0.0))) * _dark_tint(a_dark) * slp)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if on and live and a_dark < 0.5 and dk < 0.5:   # (a pod gone dark: no light runs out to it any more; a core whose light is out sends none)
			var u := fposmod(t * 0.55 + i * 0.27, 1.0)
			dot(c, eye.lerp(p, u), 2.4 * ks, Color(Color(pd.col).lerp(Color.WHITE, 0.4), 0.95 * sin(u * PI)))
			if lift > 0.0:   # the pod picked: a second light runs the other way, so its strut reads "connected"
				var u2 := fposmod(-t * 0.8 + i * 0.27, 1.0)
				dot(c, eye.lerp(p, u2), 2.8 * ks, Color(Color(pd.col).lerp(Color.WHITE, 0.25), lift * 0.9 * sin(u2 * PI)))
	# the core: body, then its light breathing over it (amber once the shield is gone)
	var cw := CORE_W * kc
	var ch := cw * CORE_ASPECT
	var cr := Rect2(eye - Vector2(cw * CORE_EYE_IN.x, ch * CORE_EYE_IN.y), Vector2(cw, ch))
	var c_sw: float = 0.0   # the critical light's swell (0 = not critical): steady under "Reduce motion", gone in the fall
	if crit:
		c_sw = (0.85 if w_still else 0.62 + 0.38 * (0.5 + 0.5 * sin(wt * BREATH_CRIT))) * (1.0 - smoothstep(0.0, 0.6, w_fall))
		soft_glow(c, eye + Vector2(0.0, -14.0 * kc), 104.0 * kc, Color(CRIT_RED, 0.9 * c_sw))   # behind the dome: its whole outline stands in red light
		hull_over_wash(c)   # (follow3) ...and what is left of the hull stays on top of that light
	var th_id := theme_of_col(theme)
	var dressed: Texture2D = base_art("core_" + th_id) if th_id != "" and CORE_THEME_RECT.has(th_id) else null
	if dressed != null:   # a whole theme fielded: Luna's core dressed for it, on the plain core's canvas
		var tr: Rect2 = CORE_THEME_RECT[th_id]
		c.draw_texture_rect(dressed, Rect2(cr.position + cr.size * tr.position, cr.size * tr.size), false, (_dark_tint(w_fall * 0.7) if hurt else Color.WHITE) * slp)
	else:
		c.draw_texture_rect(base_art("core"), cr, false, (_dark_tint(w_fall * 0.7) if hurt else Color.WHITE) * slp)
	if az > 0.0:   # (nightui) ASLEEP, NOT OFF: Luna's one standby light on the dome, on the dome's own canvas, breathing very slowly
		_draw_standby(c, cr, t, az)
	var lcol := Color(1, 1, 1, 0.7 + 0.3 * beat) if live else Color(2.2, 0.75, 0.35, 0.75 + 0.25 * beat)
	lcol.a *= 1.0 - dk   # (THE FIRST MINUTES: the core's own light is out until the lesson's tap; it rises with fm_dark falling)
	if not hurt:
		c.draw_texture_rect(base_art("core_light"), cr, false, lcol)
	else:
		# the base's light is its health: dimmer as the hull goes; CRITICAL (under a quarter) it turns warning red and
		# swells slowly (a gentle light, about 2.4 s a swell, never a flicker; steady under "Reduce motion"); in the
		# fall it goes out
		if crit:
			lcol = Color(1.0, 0.55, 0.6, 0.3 * (1.0 - dk))   # (her cool light nearly out: the red one below takes its place)
		else:
			lcol.a *= lerpf(0.5, 1.0, smoothstep(HULL_CRIT, 1.0, w_hull))
		lcol.a *= 1.0 - smoothstep(0.0, 0.55, w_fall)
		var lt: Texture2D = base_art("core_light")
		var lsz: Vector2 = lt.get_size()
		# her light picture in pieces (cropped, never repainted): the eye and its arch, then the four window glows
		# along the rim, which go out one by one with the pods
		c.draw_texture_rect_region(lt, Rect2(cr.position, Vector2(cr.size.x, cr.size.y * WIN_TOP)), Rect2(Vector2.ZERO, Vector2(lsz.x, lsz.y * WIN_TOP)), lcol)
		for wi in WIN_X.size() - 1:
			var x0: float = float(WIN_X[wi])
			var x1: float = float(WIN_X[wi + 1])
			var wa: float = 1.0
			if wi >= 1 and wi <= 4:
				wa = 1.0 - pod_dark(int(WIN_POD[wi - 1]), w_hull, w_fall, 0.0)
			if wa > 0.01:
				c.draw_texture_rect_region(lt, Rect2(cr.position + Vector2(cr.size.x * x0, cr.size.y * WIN_TOP), Vector2(cr.size.x * (x1 - x0), cr.size.y * (1.0 - WIN_TOP))),
					Rect2(Vector2(lsz.x * x0, lsz.y * WIN_TOP), Vector2(lsz.x * (x1 - x0), lsz.y * (1.0 - WIN_TOP))), Color(lcol.r, lcol.g, lcol.b, lcol.a * wa))
		if c_sw > 0.01:   # the critical light itself, at the eye: red, slow
			soft_glow(c, eye, 40.0 * kc, Color(CRIT_RED, c_sw))
			dot(c, eye, 8.5 * kc, Color(CRIT_RED.lerp(Color.WHITE, 0.25), c_sw))
			dot(c, eye, 3.4 * kc, Color(1.0, 0.86, 0.82, c_sw))
	if live and theme.a > 0.0:   # a whole theme (Base.THEMES): a glow and a ring of its colour over the eye
		soft_glow(c, eye, 40.0 * kc, Color(theme, 0.75 + 0.25 * beat))
		c.draw_arc(eye, 15.0 * kc, 0.0, TAU, 40, Color(theme.lerp(Color.WHITE, 0.2), 0.85), 2.5 * kc, true)
	if hurt:   # (follow3) Luna's cracks LAST, over every light of the core: the red critical light sits behind and round the dome and under them, a whole theme's glow too; nothing tints them but the fall (_draw_wounds)
		_draw_wounds(c, cr, kc, w_hull, w_fall, crit)
	# the pods
	for i in mini(pods.size(), POD_OFFS.size()):
		var pd: Dictionary = pods[i]
		var p := pod_pos(i, width, base_y, s)
		var lift: float = clampf(float(pd.get("lift", 0.0)), 0.0, 1.0)
		var pk := ks * (1.0 + 0.12 * lift)   # the pod picked on the Base tab stands 12% bigger
		var p_dark: float = pod_dark(i, w_hull, w_fall, float(pd.get("flash", 0.0))) if hurt else 0.0   # c1base: this pod s light has gone out
		var dm := _dim_tint(float(pd.get("dim", 0.0))) * _dark_tint(p_dark) * Color(1, 1, 1, 1).lerp(Color(SLEEP_V, SLEEP_V, SLEEP_V * 1.06, 1.0), az)
		var p_lit: float = 1.0 - 0.88 * p_dark   # (review: a dark pod's RIMS go out too. A whole theme's rim, an evolved building's rings and a base card's gold ring kept burning at full light on a pod that was meant to be out: on a themed base no pod ever looked dark, and all four stayed lit through the fall)
		var d := POD_D * pk / POD_FILL
		var rect := Rect2(p - Vector2(d, d) * 0.5, Vector2(d, d))
		if not bool(pd.get("open", false)):   # a slot not opened yet: a dark, faded pod
			c.draw_texture_rect(base_art("pod_1"), rect, false, Color(0.32, 0.36, 0.45, 0.6) * Color(1, 1, 1, 1).lerp(Color(0.7, 0.7, 0.7, 1.0), az))
			continue
		if pd.get("tex") == null:   # open, nothing built: a plain pod and a plus
			if lift > 0.0 and az < 0.5:
				soft_glow(c, p, POD_D * pk * 0.62, Color(0.6, 0.75, 1.0, 0.5 * lift))
			c.draw_texture_rect(base_art("pod_1"), rect, false, Color(0.7, 0.75, 0.85) * dm)
			if bool(pd.get("bare", false)):
				continue   # (THE FIRST MINUTES: a bare pad, no plus: the fight on stage 1; the Base tab draws its socket ring itself)
			c.draw_line(p - Vector2(6 * pk, 0), p + Vector2(6 * pk, 0), Color(0.6, 0.68, 0.82), 2.0, true)
			c.draw_line(p - Vector2(0, 6 * pk), p + Vector2(0, 6 * pk), Color(0.6, 0.68, 0.82), 2.0, true)
			continue
		var col: Color = pd.col
		var gold: bool = bool(pd.get("gold", false))   # its base card was taken this fight
		if gold:
			col = Color(1.0, 0.82, 0.32)
		var fl: float = clampf(float(pd.get("flash", 0.0)), 0.0, 1.0)
		var lv: int = int(pd.get("level", 1))
		if lift > 0.0:   # picked: a pool of its own colour under it
			soft_glow(c, p, POD_D * pk * 0.62, Color(col, 0.85 * lift))
		var look := "pod_3" if lv >= 10 else ("pod_2" if lv >= 5 else "pod_1")
		var ptex := base_art(look) if base_art(look) != null else base_art("pod_1")
		# every pod the SAME size on the base (2026-11-30): the three looks fill different shares of their
		# picture (measured: 0.889, 0.961, 0.992), so a Lv.10 pod stood a tenth bigger than a Lv.1 pod
		var pd_d: float = POD_D * pk / float(POD_LOOK_FILL.get(look, POD_FILL))
		c.draw_texture_rect(ptex, Rect2(p - Vector2(pd_d, pd_d) * 0.5, Vector2(pd_d, pd_d)), false, col.lerp(Color.WHITE, 0.4 + 0.6 * fl) * dm)
		var tx: Texture2D = pd.tex
		# ... and every building about the same size inside it: each picture is cut to its own outline (a flat
		# hangar, a tall med bay, a square reactor), so the same box made the square ones look much bigger
		var half := POD_D * pk * 0.31 * (1.0 + 0.12 * fl) * _fit_of(tx)
		if theme.a > 0.0:   # a whole theme (Base.THEMES): a rim of its colour round every built pod, a soft glow under it
			var tr := POD_D * pk * 0.5
			c.draw_arc(p, tr + 1.0 * pk, 0.0, TAU, 48, Color(theme, 0.28 * p_lit), 6.0, true)
			c.draw_arc(p, tr + 1.0 * pk, 0.0, TAU, 48, Color(theme.lerp(Color.WHITE, 0.25), (0.8 + 0.2 * sin(t * 2.0 + i)) * p_lit), 2.2, true)
		if bool(pd.get("evo", false)):   # an EVOLVED building (Base.EVOS): a steady rim and slow rings of light breathing out from the pod, in its colour
			var ecol: Color = Color(pd.col).lerp(Color.WHITE, 0.35)
			var er := POD_D * pk * 0.5
			c.draw_arc(p, er + 2.0 * pk, 0.0, TAU, 48, Color(ecol, (0.7 + 0.25 * sin(t * 1.6 + i)) * p_lit), 2.5, true)
			for ei in 2:
				var eu := fposmod(t * 0.33 + i * 0.21 + ei * 0.5, 1.0)
				c.draw_arc(p, er + (2.0 + 17.0 * eu) * pk, 0.0, TAU, 48, Color(ecol, 0.9 * (1.0 - eu) * p_lit), 3.6 * (1.0 - eu) + 0.8, true)
		if gold:   # a gold ring that turns round the pod
			for gi in 3:
				var ga: float = t * 1.4 + TAU * gi / 3.0
				c.draw_arc(p, POD_D * pk * 0.54, ga, ga + 1.25, 14, Color(1.0, 0.85, 0.4, 0.85 * p_lit), 2.0, true)
		if lift > 0.0:   # picked = SELECTED (SETTLED 7 Dec, grammar addendum): a lit frame in COOL light round the rim, breathing (its own colour stays in the pool under it; warm reads as "in use")
			c.draw_arc(p, POD_D * pk * 0.5 + 3.0 * pk, 0.0, TAU, 56, Color(0.82, 0.92, 1.0, lift * (0.75 + 0.2 * sin(t * 3.0))), 2.5, true)
		c.draw_texture_rect(tx, Rect2(p - Vector2(half, half), Vector2(half, half) * 2.0), false, dm)
		if fl > 0.0:
			c.draw_arc(p, POD_D * pk * 0.5 + (4.0 + 14.0 * (1.0 - fl)) * pk, 0.0, TAU, 40, Color(col, 0.7 * fl), 1.5, true)
	if hurt and pods.size() > WISP_POD and bool((pods[WISP_POD] as Dictionary).get("open", false)) and (pods[WISP_POD] as Dictionary).get("tex") != null:
		var wk: float = maxf(1.0 - smoothstep(HULL_HALF - 0.08, HULL_HALF, w_hull), w_fall)   # in under half a hull
		if wk > 0.01:
			_draw_wisp(c, pod_pos(WISP_POD, width, base_y, s) + Vector2(0.0, -POD_D * ks * 0.34), ks, wt, wk, w_still or bool(ws.get("lite", false)))

# ---- THE BASE'S WOUNDS (c1base, COMBAT-PLAN Pass 1: "the base's light is its health"). The fight sets `wound` just
# before it draws the base and empties it after: {"hull": 0..1, "fall": 0..1 (the base fall, 0 = standing), "still":
# bool (Reduce motion), "lite": bool (battery saver), "t": seconds on a clock that also runs in the fall}.
#   - the base BREATHES: the core's light swells slowly at rest (BREATH_REST); a pod flashes when its building acts;
#   - it goes DARK IN PIECES: each pod (its strut's light, its own colour, its window on the core's rim) goes out as
#     the hull passes POD_OUT_AT, one by one, outer pods first; a pod whose building acts lights up for that moment;
#   - under half: Luna's cracks on the dome (base/dome_crack_1.png) and a wisp of smoke from the first dark pod
#     (base/smoke_wisp.png); under a quarter: her heavy cracks (base/dome_crack_2.png), the light turns warning red
#     and swells slowly (BREATH_CRIT: gentle, never a flicker; a steady red light under "Reduce motion").
# Luna's three pictures are IN (9 Dec, cut by tools/cut_base_wounds.gd; REVIEW-c1art.md); should one be missing, thin
# light cracks and soft grey puffs stand in (code).
#   dome_crack_1.png, dome_crack_2.png: on the plain core's canvas (the same crop and size as base/core.png), only the
#     cracks, cut to the dome's glass, the rest see-through; _2 is the whole critical picture (her _2 is a picture of
#     its own, not _1 plus more: the game cross-fades from the fine web to the heavy cracks).
#   smoke_wisp.png: one wisp, upright, its foot at the bottom middle of the picture, see-through around it.
static var wound := {}
const BREATH_REST := 1.25        # radians a second: one breath in about five seconds
const BREATH_CRIT := 2.6         # the critical swell: about 2.4 s (slow enough to never read as a flicker)
const CRIT_RED := Color(1.0, 0.24, 0.24)   # the critical LIGHT (a glow needs more red than the flat token; the hull band itself is UIKit.T_WARN)
const POD_OUT_AT := [0.8, 0.4, 0.2, 0.6]   # by slot: the hull share under which that pod's light goes out (outer left, outer right, then the inner two)
const POD_FALL_ORDER := [0, 3, 1, 2]       # the same order, for the fall (the ones still lit go out one after the other)
const WISP_POD := 0
const WISP_SOOT := Color(0.02, 0.03, 0.06, 1.0)   # the dark copy of Luna's wisp under the pale one (so it reads on bright ground)
const WISP_SOOT_W := 1.5         # ... this much wider than the pale one
const CRACK_FALL_DIM := 0.5     # Luna's cracks at the end of the fall: this share of their light
const WIN_TOP := 0.921           # core_light.png: the window glows sit under this share of its height ...
const WIN_X := [0.0, 0.28, 0.39, 0.5, 0.61, 0.72, 1.0]   # ... in these columns (the four in the middle are the windows)
const WIN_POD := [0, 1, 2, 3]    # which pod each window goes out with (left to right, as the pods stand)

# how dark a pod is (0 = lit, 1 = out) at this much hull; flash = its building acting right now (it lights up)
static func pod_dark(i: int, hull: float, fall: float, flash: float) -> float:
	var at: float = float(POD_OUT_AT[clampi(i, 0, POD_OUT_AT.size() - 1)])
	var d: float = 1.0 - smoothstep(at - 0.03, at + 0.03, hull)
	if fall > 0.0:
		d = maxf(d, clampf(fall * 6.0 - float(POD_FALL_ORDER.find(i)), 0.0, 1.0))
	return d * (1.0 - clampf(flash, 0.0, 1.0))

# how many pods are out (for tests and captures)
static func pods_out(hull: float) -> int:
	var n := 0
	for i in POD_OUT_AT.size():
		n += 1 if pod_dark(i, hull, 0.0, 0.0) > 0.5 else 0
	return n

static func _dark_tint(d: float) -> Color:
	return Color.WHITE.lerp(Color(0.3, 0.33, 0.42, 1.0), clampf(d, 0.0, 1.0))

# the stand-in cracks, as shares of the core picture: [level (1 = damaged, 2 = critical only), points...]
const CRACKS := [
	[1, Vector2(0.30, 0.20), Vector2(0.355, 0.31), Vector2(0.325, 0.40), Vector2(0.39, 0.50), Vector2(0.37, 0.60)],
	[1, Vector2(0.355, 0.31), Vector2(0.43, 0.345), Vector2(0.455, 0.42)],
	[1, Vector2(0.71, 0.24), Vector2(0.665, 0.33), Vector2(0.705, 0.43), Vector2(0.67, 0.52)],
	[2, Vector2(0.52, 0.07), Vector2(0.555, 0.18), Vector2(0.505, 0.27), Vector2(0.56, 0.37), Vector2(0.535, 0.45)],
	[2, Vector2(0.555, 0.18), Vector2(0.62, 0.21)],
	[2, Vector2(0.19, 0.47), Vector2(0.265, 0.535), Vector2(0.235, 0.63), Vector2(0.29, 0.70)],
	[2, Vector2(0.81, 0.45), Vector2(0.765, 0.545), Vector2(0.80, 0.64)],
	[2, Vector2(0.705, 0.43), Vector2(0.77, 0.47)],
	[2, Vector2(0.39, 0.50), Vector2(0.455, 0.55)],
]

static func crack_alpha(level: int, hull: float, fall: float) -> float:
	var at: float = HULL_HALF if level == 1 else HULL_CRIT
	return maxf(1.0 - smoothstep(at - 0.07, at, hull), smoothstep(0.0, 0.15, fall))

static func _draw_wounds(c: CanvasItem, cr: Rect2, kc: float, hull: float, fall: float, crit: bool) -> void:
	var a1 := crack_alpha(1, hull, fall)
	var a2 := crack_alpha(2, hull, fall)
	if a1 <= 0.01:
		return
	var t1 := base_art("dome_crack_1")
	var t2 := base_art("dome_crack_2")
	if t1 != null and t2 != null:   # Luna's overlays (tools/cut_base_wounds.gd): the damaged one, cross-faded into the critical one
		var fk: float = lerpf(1.0, CRACK_FALL_DIM, smoothstep(0.15, 0.7, fall))   # in the fall they go dark with the dome (a tint: her cracks are light, and the light is dying)
		if a1 * (1.0 - a2) > 0.01:
			c.draw_texture_rect(t1, cr, false, Color(fk, fk, fk, a1 * (1.0 - a2)))
		if a2 > 0.01:
			c.draw_texture_rect(t2, cr, false, Color(fk, fk, fk, a2))
		return
	var lit := Color(1.0, 0.84, 0.7) if crit else Color(0.82, 0.92, 1.0)   # (critical: the red light inside shows through them)
	for cd in CRACKS:
		var a: float = a1 if int(cd[0]) == 1 else a2
		if a <= 0.01:
			continue
		var pts := PackedVector2Array()
		for i in range(1, (cd as Array).size()):
			pts.append(cr.position + cr.size * Vector2(cd[i]))
		c.draw_polyline(pts, Color(0.0, 0.01, 0.04, 0.6 * a), 2.6 * kc, true)
		c.draw_polyline(pts, Color(lit, 0.85 * a), 1.0 * kc, true)

# a wisp of smoke rising from `foot` (the top of a pod): Luna's base/smoke_wisp.png swaying a little, or soft grey
# puffs until it is in. still = it stands (Reduce motion, battery saver).
static func _draw_wisp(c: CanvasItem, foot: Vector2, ks: float, t: float, a: float, still: bool) -> void:
	var wtex := base_art("smoke_wisp")
	if wtex != null:
		var h: float = 62.0 * ks
		var w: float = h * wtex.get_width() / float(maxi(wtex.get_height(), 1))
		var sway: float = 0.0 if still else sin(t * 0.9) * 0.07
		c.draw_set_transform(foot, sway, Vector2.ONE)
		# her wisp is pale light: alone it vanishes on a bright planet (the ice of Halo Verge). Her own picture, tinted
		# dark and a little wider, goes under it as its soot (review rv_c1art; the code puffs had a dark heart too)
		c.draw_texture_rect(wtex, Rect2(-w * 0.5 * WISP_SOOT_W, -h, w * WISP_SOOT_W, h), false, Color(WISP_SOOT.r, WISP_SOOT.g, WISP_SOOT.b, WISP_SOOT.a * a))
		c.draw_texture_rect(wtex, Rect2(-w * 0.5, -h, w, h), false, Color(1, 1, 1, 0.8 * a * (1.0 if still else 0.85 + 0.15 * sin(t * 1.7))))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	for j in 4:
		var u: float = (0.14 + 0.24 * j) if still else fposmod(t * 0.22 + j * 0.25, 1.0)
		var at := foot + Vector2(sin(u * 5.0 + j * 1.7) * 5.0 * ks + u * 9.0 * ks, -u * 54.0 * ks)
		var pa: float = a * minf(u * 6.0, 1.0) * (1.0 - u) * 0.9
		dot(c, at, (5.5 + 11.0 * u) * ks, Color(0.02, 0.03, 0.06, 0.45 * pa))   # (a dark heart, so it reads on a bright planet too)
		dot(c, at, (4.5 + 9.5 * u) * ks, Color(0.7, 0.72, 0.78, 0.62 * pa))

# a pod that steps back (dim 0..1, the Base tab's pods not picked): darker and a little bluer, never gone
static func _dim_tint(dim: float) -> Color:
	return Color.WHITE.lerp(Color(0.5, 0.55, 0.66, 1.0), clampf(dim, 0.0, 1.0))

static var _shoot: Texture2D = null
static var _shoot_tried := false
static func _shoot_tex() -> Texture2D:
	if not _shoot_tried:
		_shoot_tried = true
		if ResourceLoader.exists("res://fx/shooting_star.png"):
			_shoot = load("res://fx/shooting_star.png")
	return _shoot
