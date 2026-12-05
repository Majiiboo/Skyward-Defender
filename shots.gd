class_name Shots
extends RefCounted
# WHAT EACH WEAPON FIRES (Rudy, 2026-11-14). The CLASS gives the shot its shape, the hero's ELEMENT
# decides what it is made of:
#   sidearm = PELLETS (small, quick)      twin = BALLS (round, one from each hand)
#   main    = a STREAM (bolts drawn as one flowing ribbon)      heavy = ONE BIG SHOT
# The penguin (frost): ice pellets, snowballs, a freeze stream, a boulder of ice.
# Ember (solar): embers, fireballs, a fire stream, a great fireball.
# The other four have no design of their own yet: the same shapes as plain energy in their colour.
# Everything is drawn in code on battle's ADDITIVE light layer (it only adds light: no dark edges),
# with the transform already set to the bullet (x = the way it flies).

const SHAPE := {"sidearm": "pellet", "twin": "ball", "main": "stream", "heavy": "boulder"}
const KIND := {"frost": "crystal", "solar": "flame", "scavenger": "volt", "void": "dark", "nightmare": "shade"}   # anything else (ion) = "energy"
# what the rifle's stream does to a bug, by element ("slow" = today's chill; the others keep
# "slow" until each hero's own effect is designed)
# ramp = hits harder the longer it stays on one bug (energy), arc = jumps to a second bug (electric),
# drain = heals him a little (void), mark = marks a bug so bolts crit it (nightmare)
const STREAM_FX := {"frost": "slow", "solar": "burn", "ion": "ramp", "scavenger": "arc", "void": "drain", "nightmare": "mark"}
const STREAM_GAP := 170.0      # two stream bolts further apart than this are not joined (a pause in the firing)

# LUNA'S SHOT PICTURES (tools/cut_shots.gd -> fx/shots/<element>_<piece>.png, light on black, the
# front of a single shot pointing +x). null while a piece is not painted: the code shapes stay.
const BALL_FILL := 0.6         # how much of the snowball picture the ball itself fills
const STREAM_TILE := 104.0     # px of stream one copy of the strip covers
const STREAM_FLOW := 430.0     # px a second the spray rushes along the stream
static var _cache := {}
static var stream_wide := 1.0   # battle sets it: the rifle's Lv.25 milestone sprays a wider stream

static func tex(element: String, piece: String) -> Texture2D:
	var key := element + "_" + piece
	if not _cache.has(key):
		var p := "res://fx/shots/%s.png" % key
		_cache[key] = load(p) if ResourceLoader.exists(p) else null
	return _cache[key]

# one layer of the painted stream: the strip repeated along the ribbon and scrolled. `s` = for
# every point, how far along it is in strip lengths (rising); a piece that crosses the end of a
# strip is cut there, so the texture never has to wrap.
# quads go out as draw_primitive (two triangles, no triangulation): a quad that folds over itself at a sharp bend still draws, where draw_polygon failed and left a dark notch
static func _strip(c: CanvasItem, t2: Texture2D, mid: PackedVector2Array, nrm: PackedVector2Array, hw: PackedFloat32Array, al: PackedFloat32Array, s: PackedFloat32Array, wide: float, dim: float) -> void:
	for i in mid.size() - 1:
		var a0 := s[i]
		var a1 := s[i + 1]
		if a1 - a0 < 0.0001:
			continue
		var cur := a0
		while cur < a1 - 0.0001:
			var base := floorf(cur + 0.00001)
			var nxt := minf(a1, base + 1.0)
			var f0 := (cur - a0) / (a1 - a0)
			var f1 := (nxt - a0) / (a1 - a0)
			var p0 := mid[i].lerp(mid[i + 1], f0)
			var p1 := mid[i].lerp(mid[i + 1], f1)
			var n0 := nrm[i].lerp(nrm[i + 1], f0) * lerpf(hw[i], hw[i + 1], f0) * wide
			var n1 := nrm[i].lerp(nrm[i + 1], f1) * lerpf(hw[i], hw[i + 1], f1) * wide
			var c0 := Color(1, 1, 1, lerpf(al[i], al[i + 1], f0) * dim)
			var c1 := Color(1, 1, 1, lerpf(al[i], al[i + 1], f1) * dim)
			var v0 := 1.0 - (cur - base)
			var v1 := 1.0 - (nxt - base)
			c.draw_primitive(PackedVector2Array([p0 - n0, p1 - n1, p1 + n1, p0 + n0]), PackedColorArray([c0, c1, c1, c0]), PackedVector2Array([Vector2(0, v0), Vector2(0, v1), Vector2(1, v1), Vector2(1, v0)]), t2)
			cur = nxt

# the stream from Luna's strip: thin at the barrel, a wide rushing spray, fading out at its reach
static func _draw_stream_tex(c: CanvasItem, line: PackedVector2Array, t2: Texture2D, t: float, reach: float, element: String = "") -> void:
	var n := line.size()
	var mid := PackedVector2Array()
	var nrm := PackedVector2Array()
	var hw := PackedFloat32Array()
	var al := PackedFloat32Array()
	var s1 := PackedFloat32Array()
	var s2 := PackedFloat32Array()
	var total := 0.0
	for i in range(1, n):
		total += line[i].distance_to(line[i - 1])
	var along := 0.0
	for i in n:
		if i > 0:
			along += line[i].distance_to(line[i - 1])
		var u := clampf(along / maxf(reach, 1.0), 0.0, 1.0)
		var dir: Vector2 = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var nn := dir.orthogonal()
		mid.append(line[i] + nn * sin(along * 0.05 - t * 11.0) * 2.2 * u)
		nrm.append(nn)
		hw.append(lerpf(7.0, 23.0 * stream_wide, smoothstep(0.0, 0.4, u)) * (1.0 + 0.3 * smoothstep(0.7, 1.0, u)))
		al.append(smoothstep(0.0, 0.05, u + 0.02) * (1.0 - smoothstep(0.74, 1.0, u)) * smoothstep(0.0, 34.0, total - along))   # the tip always fades out: never a cut edge
		s1.append((along + 4000.0 - fposmod(t * STREAM_FLOW, STREAM_TILE * 400.0) + STREAM_TILE * 400.0) / STREAM_TILE)
		s2.append((along + 4000.0 - fposmod(t * STREAM_FLOW * 0.62, STREAM_TILE * 400.0) + STREAM_TILE * 400.0) / STREAM_TILE * 0.8 + 0.37)
	_strip(c, t2, mid, nrm, hw, al, s2, 1.4, 0.45)   # a wider, slower layer underneath hides the repeat
	_strip(c, t2, mid, nrm, hw, al, s1, 1.0, 1.0)
	# where the stream runs out it breaks up into mist and flakes (Luna's stream_end: the spray
	# comes in at the back of the picture as wide as the strip, so the two join)
	var se := tex(element, "stream_end")
	if se != null and n >= 2 and total > 40.0:
		var ea := maxf(smoothstep(0.5, 0.82, along / maxf(reach, 1.0)) * 0.9, 0.6)
		var ed: Vector2 = (mid[n - 1] - mid[n - 3 if n >= 3 else n - 2]).normalized()
		var es := hw[n - 1] * 2.0 * 1024.0 / 330.0
		var eo: Vector2 = mid[n - 1] - ed * (es * 0.3 + 14.0)
		var ex := ed * es
		var ey := ed.orthogonal() * es * 0.5
		var ec := Color(1, 1, 1, ea)
		# its back edge fades in over the first quarter, so the join with the ribbon never shows as a cut
		var e0 := Color(1, 1, 1, 0.0)
		var ek := ex * 0.26
		c.draw_primitive(PackedVector2Array([eo - ey, eo + ek - ey, eo + ek + ey, eo + ey]), PackedColorArray([e0, ec, ec, e0]), PackedVector2Array([Vector2(0, 0), Vector2(0.26, 0), Vector2(0.26, 1), Vector2(0, 1)]), se)
		c.draw_primitive(PackedVector2Array([eo + ek - ey, eo + ex - ey, eo + ex + ey, eo + ek + ey]), PackedColorArray([ec, ec, ec, ec]), PackedVector2Array([Vector2(0.26, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0.26, 1)]), se)

static func shape(cls: String) -> String:
	return String(SHAPE.get(cls, "pellet"))

# THE SECOND SIX (2026-11-27, Rudy: "I don't want them to have the same firing style"). Every function
# here takes a KEY: an element (the first six, who each have an element to themselves in look) or the
# id of a hero with his own firing style (Heroes.style_of). A hero key has its own material ("kind"),
# its own stream effect, its own twin trick and its own words; Luna's pictures for it are looked up as
# fx/shots/<hero id>_<piece>.png, exactly like an element's.
#   stream "focus" = a thin ray; the longer it stays on one bug the more it crits (Orbit)
#   "coin"  = now and then a rivet knocks a coin out of a bug (Gizmo)
#   "slow"  = the old chill, here as a short wide blizzard (Tundra)
#   "coat"  = coats a bug in ink: slowed, and it takes more damage (Inkwell)
#   "ghost" = bugs it touches keep burning in ghost-flame for a moment (Mirage)
#   "haze"  = a cone of heat, strongest up close (Blaze)
#   "look"  = how the rifle's stream is DRAWN: "ray" one thin line, "bits" loose pieces (no ribbon),
#             "cone" a short wide cone from the barrel, "" the flowing ribbon
#   "shapes" = a class of his that fires another SHAPE than the class default (SHAPE): Orbit's rifle is a
#             sniper rifle, so his "main" fires a LANCE (one slow round through the whole line), not a stream
# (the "words" say what a mode FIRES; the modes' own names are GearData.HERO_WEAPONS)
const HERO := {
	"orbit": {"kind": "feather", "stream_fx": "focus", "look": "", "shapes": {"main": "lance"}, "trick": ["Pierce", "Twin feathers that cross; every 3rd pair flies on through an enemy"],
		"words": {"pellet": "Needle feathers", "ball": "Crossing feathers", "stream": "Focus ray", "lance": "Sniper rounds", "boulder": "Moon disc"}},
	"gizmo": {"kind": "junk", "stream_fx": "coin", "look": "bits", "trick": ["Ricochet", "Twin bolts; each bounces on to a second enemy"],
		"words": {"pellet": "Spinning nuts", "ball": "Bouncing bolts", "stream": "Stream of rivets", "boulder": "A gear and loose scrap"}},
	"tundra": {"kind": "ice", "stream_fx": "slow", "look": "cone", "trick": ["Cold burst", "Twin snow lumps that burst; every 3rd burst slows the enemies around it"],
		"words": {"pellet": "Heavy icicles", "ball": "Snow lumps", "stream": "Cone of snow", "boulder": "Great ice shell"}},
	"inkwell": {"kind": "ink", "stream_fx": "coat", "look": "", "trick": ["Puddle", "Twin blobs; every 3rd leaves a small puddle that slows"],
		"words": {"pellet": "Ink blobs", "ball": "Twin blobs", "stream": "Stream of ink", "boulder": "Pooling bomb"}},
	"mirage": {"kind": "wisp", "stream_fx": "ghost", "look": "", "trick": ["Ghost-flame", "Twin wisps that weave; every 3rd sets its enemy burning in ghost-flame"],
		"words": {"pellet": "Homing wisps", "ball": "Weaving wisps", "stream": "Curving flame", "boulder": "Splitting wisp"}},
	"blaze": {"kind": "claw", "stream_fx": "haze", "look": "cone", "trick": ["Scorch", "A short, wide fan of flame-claws from each forearm; every 3rd claw sets its enemy alight and shoves it back"],
		"words": {"pellet": "Wide claws", "ball": "Short flame cones", "stream": "Cone of heat", "boulder": "Slow sun"}},
	# WAVE 1 (2026-12-05): one class each; the other shapes' words are there for the cards that change a shape
	#   "bomb"  = Cinder's lobbed firebombs (battle.gd _hk_lob: they arc over the front line, touch nothing on the way)
	#   "slug"  = Tusk's blunt ice slugs (short reach, a kick up close)
	#   "facet" = Prism's crystal beam (it splits where it strikes: battle.gd "refract")
	"cinder": {"kind": "bomb", "stream_fx": "burn", "look": "", "trick": ["Sparks", "Twin embers; every 3rd sets its enemy alight"],
		"words": {"pellet": "Embers", "ball": "Little bombs", "stream": "Fire spray", "boulder": "Lobbed firebombs"}},
	"tusk": {"kind": "slug", "stream_fx": "slow", "look": "", "trick": ["Cold slug", "Twin slugs; every 3rd chills"],
		"words": {"pellet": "Ice slugs", "ball": "Snow slugs", "stream": "Cold spray", "boulder": "Ice block"}},
	"prism": {"kind": "facet", "stream_fx": "ramp", "look": "", "shapes": {"main": "pellet"}, "trick": ["Split", "Twin beams; every 3rd splits"],
		"words": {"pellet": "Splitting beams", "ball": "Twin beams", "stream": "Crystal beam", "boulder": "Crystal orb"}},
	# (builder B) "coil" = Arc's lightning darts (they jump on: battle.gd _hk_chain); "star" = Solstice's star sparks
	# (they wake her motes); "spike" = Berg's ice spikes (they run through the line and chill)
	"arc": {"kind": "coil", "stream_fx": "arc", "look": "", "shapes": {"main": "pellet"}, "trick": ["Fork", "Twin darts; every 3rd jumps on"],
		"words": {"pellet": "Chain lightning", "ball": "Twin darts", "stream": "Crackling coil", "boulder": "Storm ball"}},
	"solstice": {"kind": "star", "stream_fx": "arc", "look": "", "trick": ["Wake", "Twin stars; every 3rd wakes a mote"],
		"words": {"pellet": "Star sparks", "ball": "Twin stars", "stream": "Starlight", "boulder": "Falling star"}},
	"berg": {"kind": "spike", "stream_fx": "slow", "look": "", "trick": ["Rime", "Twin shards; every 3rd chills"],
		"words": {"pellet": "Ice shards", "ball": "Frost shards", "stream": "Cold breath", "boulder": "Ice spikes"}},
}

static func is_hero(key: String) -> bool:
	return HERO.has(key)

# the shape a class fires for this key: the class default, unless the hero's weapon says otherwise
static func shape_of(key: String, cls: String) -> String:
	if HERO.has(key) and HERO[key].has("shapes") and HERO[key].shapes.has(cls):
		return String(HERO[key].shapes[cls])
	if ELEM_SHAPES.has(key) and ELEM_SHAPES[key].has(cls):
		return String(ELEM_SHAPES[key][cls])
	return shape(cls)

# the same for the first six, by element: Nyx's rifle throws shade BLADES in quick bursts (pellets), not a
# stream (two heroes fired a stream when every hero came down to one weapon: Ember keeps hers)
const ELEM_SHAPES := {"nightmare": {"main": "pellet"}}

# the Weapon page for the second six: [style word, one line, tag, tag] per class (the twins' line is
# their trick, HERO "trick")
const HERO_STYLE := {
	"orbit": {"sidearm": ["Needle", "A fast, slim feather that flies far and on through one enemy; every 5th is charged", "Long range", "Pierces 1"],
		"twin": ["", "", "Crossing", "3rd: Pierce"],
		"main": ["Sniper round", "One slow, heavy round that flies through every enemy in its line", "Slow", "Pierces all"],
		"heavy": ["Moon drop", "A disc that rises, hangs a moment, then drops on the toughest enemy", "Slow", "Hits the toughest"]},
	"gizmo": {"sidearm": ["Nut", "A fat spinning nut; every 5th is charged and bursts", "Wide", "5th bursts"],
		"twin": ["", "", "Pairs", "Ricochet"],
		"main": ["Rivets", "A rattling stream; now and then a rivet knocks a coin out of an enemy", "Stream", "Coins"],
		"heavy": ["Scrap", "A gear that rolls through the first enemy and bursts on the second, with a handful of loose nuts and bolts thrown wide", "Scatter", "Shrapnel"]},
	"tundra": {"sidearm": ["Icicle", "Slow, heavy and chilling; every 5th freezes its enemy", "Slow", "Chills"],
		"twin": ["", "", "Bursts", "3rd: Cold burst"],
		"main": ["Blizzard", "A short, wide cone of snow that slows hard", "Very short", "Slows hard"],
		"heavy": ["Ice shell", "A slow, huge shell: a wide blast that chills, then a ring of icicles", "Wide blast", "Chills"]},
	"inkwell": {"sidearm": ["Splat", "A blob that splats and slows the enemies around it", "Splats", "Slows"],
		"twin": ["", "", "Pairs", "3rd: Puddle"],
		"main": ["Ink", "Coats an enemy: slowed, and it takes 15% more damage. Now and then it leaves a puddle that slows", "Coats", "Puddles"],
		"heavy": ["Ink bomb", "A blast that leaves a large pool that slows", "Blast", "Slow pool"]},
	"mirage": {"sidearm": ["Wisp", "A wisp that curves toward an enemy; every 3rd is fired again by a decoy beside him", "Homing", "3rd: Echo"],
		"twin": ["", "", "Weaving", "3rd: Ghost-flame"],
		"main": ["Foxfire", "A ribbon that curves; enemies it touches keep burning in ghost-flame", "Curves", "Ghost-flame"],
		"heavy": ["Great wisp", "Splits into three seekers where it lands", "Splits", "3 seekers"]},
	"blaze": {"sidearm": ["Claw", "A wide swipe that cuts through an enemy; short range", "Short range", "Cuts through"],
		"twin": ["", "", "Short, wide", "3rd: Scorch"],
		"main": ["Heat haze", "A short cone of heat, far stronger up close", "Very short", "Close = strong"],
		"heavy": ["Small sun", "Flies slowly and scorches everything it passes", "Slow", "Scorches a path"]},
	"cinder": {"heavy": ["Firebomb", "Lobbed over the front line; it bursts where it lands", "Arcs over", "Blast"]},
	"tusk": {"sidearm": ["Ice slug", "A blunt slug, short reach; up close it hits far harder. Every 5th shoves its enemy back", "Short range", "Close = strong"]},
	"prism": {"main": ["Refraction", "A quick beam that splits into two where it strikes", "Fast", "Splits"]},
	"arc": {"main": ["Chain bolt", "A bolt that jumps on to two more enemies; what it jumps to slows", "Jumps 2", "Slows"]},
	"solstice": {"sidearm": ["Star spark", "A small spark; every 5th wakes a mote that fights beside her (3 at most)", "Motes", "Summons"]},
	"berg": {"heavy": ["Ice spike", "A heavy spike that runs through two enemies and chills them", "Pierces 2", "Chills"]},
}

# {style, text} of a class for a hero key ({} for an element: the page uses the class's own line)
static func hero_style(key: String, cls: String) -> Dictionary:
	if not HERO_STYLE.has(key) or not HERO_STYLE[key].has(cls):
		return {}
	var r: Array = HERO_STYLE[key][cls]
	if cls == "twin":
		return {"style": String(HERO[key].trick[0]), "text": String(HERO[key].trick[1])}
	return {"style": String(r[0]), "text": String(r[1])}

static func hero_tags(key: String, cls: String) -> Array:
	if not HERO_STYLE.has(key) or not HERO_STYLE[key].has(cls):
		return []
	return [String(HERO_STYLE[key][cls][2]), String(HERO_STYLE[key][cls][3])]

static func kind(element: String) -> String:
	if HERO.has(element):
		return String(HERO[element].kind)
	return String(KIND.get(element, "energy"))

static func stream_fx(element: String) -> String:
	if HERO.has(element):
		return String(HERO[element].stream_fx)
	return String(STREAM_FX.get(element, "slow"))

# how the rifle's stream is drawn for this key ("" = the ribbon)
static func stream_look(element: String) -> String:
	return String(HERO[element].look) if HERO.has(element) else ""

# [core, glow] colours (remembered per element, night round 6: asked for every shot and every bug each
# frame; the answer only depends on the element. Read-only: callers only read it.)
static var _cols_memo := {}
# A LOOK'S SHOT COLOUR (skins.gd, rung 3 "Effects" of the look ladder): the worn look may tint his shots and their
# trail. COLOUR ONLY: shape and size are never touched. Set at a fight's start (battle.gd _hk_setup) for his shot key;
# alpha 0 = none. Luna's painted shot pictures keep their own colours (an effects look brings its own, if any).
static var _tint_key := ""
static var _tint := Color(0, 0, 0, 0)
static func set_tint(key: String, c: Color) -> void:
	_tint_key = key if c.a > 0.0 else ""
	_tint = c
	_tint_memo.clear()
static var _tint_memo := {}
static func colours(element: String) -> Array:
	if _tint_key != "" and element == _tint_key:
		if not _tint_memo.has(element):
			var tc: Array = [_tint.lerp(Color.WHITE, 0.72), Color(_tint, 1.0)]
			tc.make_read_only()
			_tint_memo[element] = tc
		return _tint_memo[element]
	if not _cols_memo.has(element):
		var c := _colours(element)
		c.make_read_only()
		_cols_memo[element] = c
	return _cols_memo[element]

static func _colours(element: String) -> Array:
	if HERO.has(element):
		var hc: Color = Heroes.hero_color(element)
		return [hc.lerp(Color.WHITE, 0.72), hc]
	match kind(element):
		"crystal":
			return [Color(0.93, 0.98, 1.0), Color(0.45, 0.8, 1.0)]
		"flame":
			return [Color(1.0, 0.93, 0.62), Color(1.0, 0.42, 0.1)]
	var ec: Color = Heroes.element_color(element)
	return [ec.lerp(Color.WHITE, 0.7), ec]

# one line for the Weapons screen
static func text(element: String, cls: String) -> String:
	if HERO.has(element):
		return String(HERO[element].words[shape_of(element, cls)])
	var k := kind(element)
	var words := {
		"crystal": {"pellet": "Ice pellets", "ball": "Snowballs", "stream": "Freeze stream", "boulder": "Ice boulder"},
		"flame": {"pellet": "Embers", "ball": "Fireballs", "stream": "Fire stream", "boulder": "Great fireball"},
		"energy": {"pellet": "Laser bolts", "ball": "Paired bolts", "stream": "Laser beam", "boulder": "Plasma orb"},
		"volt": {"pellet": "Sparks", "ball": "Ball lightning", "stream": "Crackling arc", "boulder": "Thunder ball"},
		"dark": {"pellet": "Dark needles", "ball": "Twin shades", "stream": "Drain beam", "boulder": "Black orb"},
		"shade": {"pellet": "Throwing blades", "ball": "Twin crescents", "stream": "Shadow ribbon", "boulder": "Dread orb"},
	}
	return String(words[k][shape_of(element, cls)])

# STAND-IN LOOKS for the heroes Luna has not painted shots for yet (2026-11-16): electric sparks
# (volt), void needles and rings (dark), nightmare blades and crescents (shade). Light only.
static func _draw_kind(c: CanvasItem, sh: String, k: String, core: Color, glow: Color, big: float, seed: int, t: float) -> bool:
	match sh:
		"pellet":
			if k == "volt":      # a short jagged spark
				var z := PackedVector2Array()
				for i in 5:
					z.append(Vector2(-14.0 * big + 6.0 * big * i, (sin(seed * 3.3 + i * 2.1 + floorf(t * 24.0)) * 3.2 * big) if i > 0 and i < 4 else 0.0))
				c.draw_polyline(z, Color(glow, 0.55), 3.4 * big)
				c.draw_polyline(z, core, 1.3 * big)
			elif k == "dark":    # a thin needle with a bright point
				c.draw_line(Vector2(-16 * big, 0), Vector2(8 * big, 0), Color(glow, 0.5), 3.2 * big)
				c.draw_line(Vector2(-10 * big, 0), Vector2(8 * big, 0), core, 1.2 * big)
				c.draw_circle(Vector2(8 * big, 0), 1.9 * big, core)
			else:                # a thrown blade: a swept chevron
				c.draw_colored_polygon(PackedVector2Array([Vector2(11, 0) * big, Vector2(-7, -5.5) * big, Vector2(-2, 0) * big, Vector2(-7, 5.5) * big]), Color(glow, 0.7))
				c.draw_colored_polygon(PackedVector2Array([Vector2(9, 0) * big, Vector2(-3, -2.4) * big, Vector2(0, 0) * big, Vector2(-3, 2.4) * big]), core)
			return true
		"ball":
			var r := 5.6 * big
			if k == "volt":      # ball lightning: a bright core throwing short arcs
				c.draw_circle(Vector2.ZERO, r * 1.7, Color(glow, 0.22))
				for i in 4:
					var a := seed + i * 1.57 + floorf(t * 20.0) * 2.3
					var m := Vector2(cos(a), sin(a)) * r * 1.1
					c.draw_polyline(PackedVector2Array([Vector2.ZERO, m + m.orthogonal() * 0.35, m * 1.9]), Color(glow.lerp(core, 0.5), 0.85), 1.2)
				c.draw_circle(Vector2.ZERO, r * 0.7, core)
			elif k == "dark":    # a shade: a ring of light round a dim heart
				c.draw_circle(Vector2.ZERO, r * 1.1, Color(glow, 0.2))
				c.draw_arc(Vector2.ZERO, r, 0.0, TAU, 20, Color(glow.lerp(core, 0.4), 0.95), 2.2 * big, true)
				c.draw_circle(Vector2.ZERO, r * 0.3, Color(core, 0.8))
			else:                # a crescent, turning as it flies
				var a0 := t * 11.0 + seed
				c.draw_arc(Vector2.ZERO, r, a0, a0 + PI * 1.1, 14, Color(glow, 0.6), 4.6 * big, true)
				c.draw_arc(Vector2.ZERO, r, a0 + 0.15, a0 + PI * 0.95, 14, core, 2.0 * big, true)
			return true
		"boulder":
			var R := 12.0 * big
			c.draw_circle(Vector2.ZERO, R * 1.7, Color(glow, 0.16))
			if k == "volt":      # a thunder ball
				c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(core, 0.3), 0.85))
				c.draw_circle(Vector2.ZERO, R * 0.55, core)
				for i in 6:
					var a := seed + i * 1.05 + floorf(t * 18.0) * 1.7
					var m := Vector2(cos(a), sin(a)) * R
					c.draw_polyline(PackedVector2Array([m * 0.6, m * 1.15 + m.orthogonal() * 0.3, m * 1.7]), Color(core, 0.9), 1.4)
			elif k == "dark":    # a black orb: rings of light turning round nothing
				c.draw_arc(Vector2.ZERO, R, 0.0, TAU, 28, Color(glow.lerp(core, 0.5), 0.95), 3.0, true)
				for i in 3:
					var a := t * (4.0 + i) + seed + i * 2.1
					c.draw_arc(Vector2.ZERO, R * (0.72 - 0.2 * i), a, a + PI * 1.2, 14, Color(glow, 0.7 - 0.15 * i), 2.0, true)
				c.draw_circle(Vector2.ZERO, R * 0.16, core)
			else:                # a dread orb: a spiked star, turning
				var pts := PackedVector2Array()
				var sp := t * 3.5 + seed
				for i in 14:
					var a := sp + TAU * i / 14.0
					pts.append(Vector2(cos(a), sin(a)) * R * (1.25 if i % 2 == 0 else 0.7))
				c.draw_colored_polygon(pts, Color(glow, 0.8))
				c.draw_circle(Vector2.ZERO, R * 0.5, core)
			return true
	return false

# STAND-IN LOOKS FOR THE SECOND SIX (2026-11-27), until Luna paints their shots. Each hero has a
# silhouette of his own: feathers (Orbit), nuts / bolts / gears (Gizmo), chunks of ice (Tundra), ink
# (Inkwell), foxfire wisps (Mirage), claw crescents and a small sun (Blaze). Light only, x = the way it flies.
# Luna's job 5 (tools/cut_fx5.gd, REVIEW-fx5-prep.md) replaces them piece by piece as each file arrives:
# orbit_lance (_draw_lance), tundra_boulder and blaze_ball (draw's painted path), inkwell_stream (draw_stream);
# their hit / burst / bit_* pictures go through battle's _shot_fx like the first six's.
static func _ngon(n: int, r: float, rot: float, r2: float = -1.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := rot + TAU * i / float(n)
		pts.append(Vector2(cos(a), sin(a)) * (r if r2 < 0.0 or i % 2 == 0 else r2))
	return pts

# a square picture centred on the bullet and turned by `rot` (a quad with the picture on it: the
# caller's own transform, which points the bullet the way it flies, stays as it is)
static func _spin_tex(c: CanvasItem, t2: Texture2D, size: float, rot: float, col: Color) -> void:
	var a := Vector2(cos(rot), sin(rot)) * size * 0.5
	var b := -a.orthogonal()
	c.draw_primitive(PackedVector2Array([-a - b, a - b, a + b, -a + b]), PackedColorArray([col, col, col, col]),
		PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), t2)

static func _draw_hero_kind(c: CanvasItem, sh: String, k: String, core: Color, glow: Color, big: float, seed: int, t: float, age: float, element: String = "") -> bool:
	match k:
		"feather":
			match sh:
				"pellet", "ball":   # a slim feather of light: a long leaf, a bright quill, two barbs at the back
					var L := (25.0 if sh == "pellet" else 17.0) * big
					var W := (3.4 if sh == "pellet" else 4.2) * big
					c.draw_line(Vector2(-L * 1.3, 0), Vector2(-L * 0.5, 0), Color(glow, 0.3), 1.6)
					c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.5, 0), Vector2(L * 0.05, -W), Vector2(-L * 0.5, -W * 0.55), Vector2(-L * 0.36, 0), Vector2(-L * 0.5, W * 0.55), Vector2(L * 0.05, W)]), Color(glow, 0.62))
					c.draw_line(Vector2(-L * 0.42, 0), Vector2(L * 0.5, 0), core, 1.3 * big)
					c.draw_line(Vector2(-L * 0.2, 0), Vector2(-L * 0.46, -W * 1.25), Color(core, 0.75), 1.0)
					c.draw_line(Vector2(-L * 0.2, 0), Vector2(-L * 0.46, W * 1.25), Color(core, 0.75), 1.0)
				"lance":     # the sniper round (2026-11-30): a long, thin, bright tracer with a hard white point
					_draw_lance(c, core, glow, big, t, seed, element)
				"boulder":   # a moon disc: a bright round with a crescent of shade and a thin ring
					var R := 11.5 * big
					c.draw_circle(Vector2.ZERO, R * 1.8, Color(glow, 0.14))
					c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(core, 0.55), 0.95))
					c.draw_circle(Vector2(R * 0.32, -R * 0.2), R * 0.72, core)
					c.draw_arc(Vector2.ZERO, R * 1.45, t * 2.0 + seed, t * 2.0 + seed + PI * 1.5, 22, Color(core, 0.6), 1.3, true)
				_:
					c.draw_circle(Vector2.ZERO, 1.6 * big, Color(core, 0.8))   # the ray is one line (draw_stream)
			return true
		"junk":
			var sp := t * 13.0 + seed * 1.3
			# Luna's four pieces of junk (spec_bolts, cut by tools/cut_luna67.gd into fx/shots/gizmo_junk_0..3:
			# nut, screw, washer, gear), tumbling; the shapes below are for a piece that is not there
			var ji: int = {"pellet": 0, "ball": 1, "boulder": 3}.get(sh, 2)
			var jt := tex("gizmo", "junk_%d" % ji)
			if jt != null:
				var js: float = [17.0, 22.0, 11.0, 32.0][ji] * big
				c.draw_circle(Vector2.ZERO, js * 0.62, Color(glow, 0.14))
				_spin_tex(c, jt, js, sp * (0.5 if ji == 3 else 0.8), Color(1.35, 1.3, 1.2))   # lifted: rust is dark on the night sky
				return true
			match sh:
				"pellet":   # a hex nut, spinning
					var r := 6.2 * big
					c.draw_circle(Vector2.ZERO, r * 1.5, Color(glow, 0.16))
					c.draw_colored_polygon(_ngon(6, r, sp), Color(glow.lerp(core, 0.35), 0.9))
					c.draw_arc(Vector2.ZERO, r * 0.42, 0.0, TAU, 12, core, 1.6 * big, true)
				"ball":     # a bolt: a shaft and a hex head, tumbling end over end
					var d := Vector2(cos(sp * 0.8), sin(sp * 0.8))
					var L := 8.5 * big
					c.draw_line(-d * L, d * L * 0.6, Color(glow, 0.85), 3.4 * big)
					c.draw_line(-d * L, d * L * 0.6, core, 1.2 * big)
					for p in _ngon(6, 4.4 * big, sp * 0.8):
						c.draw_line(d * L * 0.75, d * L * 0.75 + p, Color(core, 0.9), 1.4)
					c.draw_circle(d * L * 0.75, 3.4 * big, Color(glow.lerp(core, 0.5), 0.95))
				"boulder":  # a gear: a toothed wheel with a hub, rolling
					var R := 12.5 * big
					c.draw_circle(Vector2.ZERO, R * 1.7, Color(glow, 0.14))
					c.draw_colored_polygon(_ngon(20, R * 1.2, sp * 0.5, R * 0.88), Color(glow.lerp(core, 0.25), 0.92))
					c.draw_arc(Vector2.ZERO, R * 0.55, 0.0, TAU, 20, core, 2.2, true)
					for i in 4:
						var a := sp * 0.5 + TAU * i / 4.0
						c.draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * R * 0.55, core, 1.6)
				_:          # a rivet: a round head and a short pin, each a little off the line
					var off := sin(seed * 2.7) * 3.0
					c.draw_line(Vector2(-7.0 * big, off), Vector2(0, off), Color(glow, 0.8), 2.4 * big)
					c.draw_circle(Vector2(1.5, off), 3.2 * big, Color(glow.lerp(core, 0.6), 0.95))
			return true
		"ice":
			match sh:
				"pellet":   # an icicle: long, thick at the back, a hard white point
					var L := 22.0 * big
					var W := 5.4 * big
					c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.6, 0), Vector2(-L * 0.4, -W), Vector2(-L * 0.52, 0), Vector2(-L * 0.4, W)]), Color(glow, 0.7))
					c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.6, 0), Vector2(-L * 0.3, -W * 0.4), Vector2(-L * 0.3, W * 0.4)]), core)
				"ball":     # a lump of snow: three packed rounds, not a neat ball
					var r := 5.6 * big
					c.draw_circle(Vector2.ZERO, r * 1.9, Color(glow, 0.16))
					for i in 3:
						var a := seed * 1.9 + TAU * i / 3.0 + t * 2.0
						c.draw_circle(Vector2(cos(a), sin(a)) * r * 0.55, r * 0.8, Color(glow.lerp(core, 0.6), 0.9))
					c.draw_circle(Vector2.ZERO, r * 0.6, core)
				"boulder":  # a block of ice bristling with icicles
					var R := 12.0 * big
					var spin := t * 1.8 + seed
					c.draw_circle(Vector2.ZERO, R * 1.8, Color(glow, 0.14))
					for i in 8:
						var a := spin + TAU * i / 8.0
						var d := Vector2(cos(a), sin(a))
						c.draw_colored_polygon(PackedVector2Array([d * R * 1.75, d * R * 0.7 + d.orthogonal() * R * 0.24, d * R * 0.7 - d.orthogonal() * R * 0.24]), Color(core, 0.85))
					c.draw_colored_polygon(_ngon(6, R, spin), Color(glow.lerp(core, 0.3), 0.92))
					c.draw_colored_polygon(_ngon(6, R * 0.55, spin + 0.5), core)
				_:          # the blizzard: a puff of snow that swells as it flies (the cone is drawn by draw_cone)
					var g := 1.0 + age * 4.5
					var a2 := clampf(1.0 - age * 2.6, 0.0, 1.0)
					c.draw_circle(Vector2.ZERO, 5.0 * g * big, Color(glow, 0.2 * a2))
					for i in 3:
						var fa := seed * 2.1 + i * 2.1 + t * 5.0
						c.draw_circle(Vector2(cos(fa), sin(fa)) * 5.0 * g, 1.4, Color(core, 0.85 * a2))
			return true
		"ink":
			var wob := sin(t * 17.0 + seed * 2.3)
			match sh:
				"pellet", "ball":   # a blob of ink: a wobbling drop with droplets strung out behind it
					var r := (5.0 if sh == "pellet" else 6.4) * big
					c.draw_circle(Vector2.ZERO, r * 1.7, Color(glow, 0.16))
					c.draw_colored_polygon(PackedVector2Array([Vector2(r * (1.0 + 0.12 * wob), 0), Vector2(r * 0.3, -r * (0.95 - 0.12 * wob)), Vector2(-r * 2.1, 0), Vector2(r * 0.3, r * (0.95 - 0.12 * wob))]), Color(glow, 0.85))
					c.draw_circle(Vector2(r * 0.2, 0), r * 0.85, Color(glow.lerp(core, 0.25), 0.95))
					c.draw_circle(Vector2(r * 0.45, -r * 0.3), r * 0.28, core)
					c.draw_circle(Vector2(-r * 2.7, wob * 1.5), r * 0.34, Color(glow, 0.7))
					c.draw_circle(Vector2(-r * 3.6, -wob * 1.8), r * 0.22, Color(glow, 0.5))
				"boulder":  # an ink bomb: a fat wobbling ball, bubbles on it, a drip trail
					var R := 12.5 * big
					c.draw_circle(Vector2.ZERO, R * 1.7, Color(glow, 0.15))
					var pts := PackedVector2Array()
					for i in 16:
						var a := TAU * i / 16.0
						pts.append(Vector2(cos(a), sin(a)) * R * (1.0 + 0.1 * sin(a * 3.0 + t * 9.0 + seed)))
					c.draw_colored_polygon(pts, Color(glow.lerp(Color(0.05, 0.2, 0.3), 0.35), 0.95))
					for i in 3:
						var ba := seed + i * 2.2 + t * 1.5
						c.draw_circle(Vector2(cos(ba), sin(ba)) * R * 0.45, R * (0.2 - 0.04 * i), Color(core, 0.85))
					for i in 3:
						c.draw_circle(Vector2(-R * (1.4 + 0.8 * i), sin(t * 8.0 + i + seed) * 3.0), R * (0.3 - 0.07 * i), Color(glow, 0.6 - 0.15 * i))
				_:
					if element != "" and tex(element, "stream") != null:   # Luna's painted ribbon (draw_stream) needs no droplets on each bolt, like the first six's glint
						return true
					c.draw_circle(Vector2(0, wob * 2.0), 2.6 * big, Color(glow, 0.75))   # droplets riding the jet
			return true
		"wisp":
			var fl := 0.8 + 0.2 * sin(t * 26.0 + seed * 1.9)
			match sh:
				"pellet", "ball":   # a wisp of foxfire: a round head and a tail that flickers and curls
					var wt := tex("mirage", "wisp")
					if wt != null:   # Luna's hunting wisp (spec_wisp): a bright head and a long straight tail, the head at the bullet
						var wl := (60.0 if sh == "pellet" else 50.0) * big
						var wh := wl * wt.get_height() / float(wt.get_width()) * 1.5
						c.draw_circle(Vector2.ZERO, 7.0 * big, Color(glow, 0.14 * fl))
						c.draw_texture_rect(wt, Rect2(-wl + wh * 0.5, -wh * 0.5, wl, wh), false, Color(1, 1, 1, 0.9 + 0.1 * fl))
						return true
					var r := (4.8 if sh == "pellet" else 5.6) * big
					var curl := sin(t * 12.0 + seed) * r * 0.9
					c.draw_circle(Vector2.ZERO, r * 2.0, Color(glow, 0.16))
					c.draw_colored_polygon(PackedVector2Array([Vector2(r * 0.5, -r * 0.85), Vector2(-r * 1.7, curl * 0.35), Vector2(r * 0.5, r * 0.85)]), Color(glow, 0.7))   # (two plain triangles: a five-point tail folded over itself when it curled)
					c.draw_colored_polygon(PackedVector2Array([Vector2(-r * 0.8, -r * 0.5), Vector2(-r * 3.4 * fl, curl), Vector2(-r * 0.8, r * 0.5)]), Color(glow, 0.5))
					c.draw_circle(Vector2.ZERO, r, Color(glow.lerp(core, 0.5), 0.95))
					c.draw_circle(Vector2(r * 0.15, 0), r * 0.5, core)
				"boulder":  # a great wisp with three small ones circling it
					var R := 11.0 * big
					c.draw_circle(Vector2.ZERO, R * 1.9, Color(glow, 0.16))
					c.draw_colored_polygon(PackedVector2Array([Vector2(R * 0.4, -R * 0.95), Vector2(-R * 3.0 * fl, sin(t * 9.0 + seed) * R * 0.5), Vector2(R * 0.4, R * 0.95)]), Color(glow, 0.6))
					c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(core, 0.4), 0.95))
					c.draw_circle(Vector2.ZERO, R * 0.5, core)
					for i in 3:
						var a := t * 6.0 + seed + TAU * i / 3.0
						c.draw_circle(Vector2(cos(a), sin(a) * 0.8) * R * 1.5, R * 0.3, Color(core, 0.9))
				_:
					c.draw_circle(Vector2(0, sin(t * 20.0 + seed) * 2.0), 2.2 * big * fl, Color(core, 0.75))
			return true
		"claw":
			match sh:
				"pellet", "ball":   # a claw swipe: three crescents side by side, bowed the way they fly
					var R := (25.0 if sh == "pellet" else 17.0) * big
					var slant := 0.0 if sh == "pellet" else (0.5 if seed % 2 == 0 else -0.5)
					for i in 3:
						var o := Vector2(-R * 0.75 - 4.0 * i * big, 0)
						var w0 := 0.62 - 0.1 * i
						c.draw_arc(o, R, slant - w0, slant + w0, 12, Color(glow, 0.7 - 0.2 * i), (4.4 - 1.0 * i) * big, true)
						if i == 0:
							c.draw_arc(o, R, slant - w0 * 0.8, slant + w0 * 0.8, 12, core, 1.6 * big, true)
				"boulder":  # a small sun: a hot disc, a ring of rays turning slowly
					var R := 13.0 * big
					c.draw_circle(Vector2.ZERO, R * 2.6, Color(glow, 0.1))
					c.draw_circle(Vector2.ZERO, R * 1.7, Color(glow, 0.18))
					c.draw_colored_polygon(_ngon(24, R * 1.5, t * 1.2 + seed, R * 1.02), Color(glow.lerp(core, 0.2), 0.85))
					c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(core, 0.5), 0.97))
					c.draw_circle(Vector2.ZERO, R * 0.6, core)
				_:          # heat haze: a shimmering bow of hot air that widens and thins
					var g := 1.0 + age * 5.0
					var a2 := clampf(1.0 - age * 2.4, 0.0, 1.0)
					c.draw_arc(Vector2(-9.0 * g, 0), 9.0 * g, -0.7, 0.7, 8, Color(glow, 0.55 * a2), 2.6, true)
					c.draw_arc(Vector2(-9.0 * g + 3.0, sin(t * 30.0 + seed) * 1.5), 9.0 * g, -0.45, 0.45, 8, Color(core, 0.5 * a2), 1.2, true)
			return true
		# WAVE 1 STAND-INS (2026-12-05), until Luna paints their shots (fx/shots/<hero>_<piece>.png replaces each)
		"bomb":   # Cinder: a round firebomb with a hot band and a spitting fuse; small embers for the other shapes
			match sh:
				"boulder":
					var R := 10.5 * big
					var sp := t * 5.0 + seed
					c.draw_circle(Vector2.ZERO, R * 1.9, Color(glow, 0.14))
					c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(Color(0.35, 0.12, 0.05), 0.45), 0.95))
					c.draw_arc(Vector2.ZERO, R * 0.72, sp, sp + PI * 1.3, 14, Color(glow, 0.9), 2.2 * big, true)
					c.draw_circle(Vector2(R * 0.3, -R * 0.3), R * 0.28, Color(core, 0.8))
					var fz := Vector2(-R * 0.9, -R * 0.6)
					c.draw_line(Vector2(-R * 0.6, -R * 0.4), fz, Color(core, 0.8), 1.4)
					c.draw_circle(fz, (2.4 + 1.2 * sin(t * 40.0 + seed)) * big, core)
				_:
					var r := (4.6 if sh == "pellet" else 5.4) * big
					c.draw_circle(Vector2.ZERO, r * 1.8, Color(glow, 0.18))
					c.draw_colored_polygon(PackedVector2Array([Vector2(r * 0.4, -r * 0.8), Vector2(-r * 2.4, sin(t * 20.0 + seed) * r * 0.4), Vector2(r * 0.4, r * 0.8)]), Color(glow, 0.6))
					c.draw_circle(Vector2.ZERO, r, Color(glow.lerp(core, 0.4), 0.95))
					c.draw_circle(Vector2.ZERO, r * 0.5, core)
			return true
		"slug":   # Tusk: a blunt, fat ice slug with a frosty wake
			var L := (17.0 if sh == "pellet" else 13.0) * big
			var W := (6.4 if sh == "pellet" else 7.0) * big
			c.draw_line(Vector2(-L * 1.9, 0), Vector2(-L * 0.4, 0), Color(glow, 0.3), W * 0.9)
			c.draw_circle(Vector2.ZERO, W * 1.6, Color(glow, 0.16))
			c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.45, -W * 0.55), Vector2(L * 0.62, 0), Vector2(L * 0.45, W * 0.55), Vector2(-L * 0.5, W * 0.62), Vector2(-L * 0.5, -W * 0.62)]), Color(glow.lerp(core, 0.35), 0.92))
			c.draw_line(Vector2(-L * 0.35, -W * 0.2), Vector2(L * 0.4, -W * 0.2), Color(core, 0.95), 1.6 * big)
			for i in 3:
				var fa := seed * 1.7 + i * 2.1 + t * 6.0
				c.draw_circle(Vector2(-L * (0.9 + 0.45 * i), sin(fa) * W * 0.7), 1.3 * big, Color(core, 0.7 - 0.2 * i))
			return true
		"facet":  # Prism: a hard white beam with a cut-crystal head and a faint rainbow fringe
			var L := (24.0 if sh == "pellet" else 18.0) * big
			var W := 3.0 * big
			var hue := fposmod(t * 0.6 + seed * 0.13, 1.0)
			var fringe := Color.from_hsv(hue, 0.55, 1.0)
			c.draw_line(Vector2(-L * 1.4, -W * 0.6), Vector2(L * 0.2, -W * 0.6), Color(fringe, 0.35), W * 0.8)
			c.draw_line(Vector2(-L * 1.4, W * 0.6), Vector2(L * 0.2, W * 0.6), Color(Color.from_hsv(fposmod(hue + 0.33, 1.0), 0.55, 1.0), 0.35), W * 0.8)
			c.draw_line(Vector2(-L * 1.0, 0), Vector2(L * 0.4, 0), Color(glow, 0.6), W * 1.4)
			c.draw_line(Vector2(-L * 0.6, 0), Vector2(L * 0.4, 0), core, W * 0.5)
			c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.75, 0), Vector2(L * 0.38, -W * 1.3), Vector2(L * 0.2, 0), Vector2(L * 0.38, W * 1.3)]), Color(core, 0.95))
			return true
		# BUILDER B STAND-INS (2026-12-05), until Luna paints them (fx/shots/<hero>_<piece>.png replaces each)
		"coil":   # Arc: a short jagged dart of lightning, a white-hot head
			var L := (20.0 if sh == "pellet" else 15.0) * big
			var j := 3.2 * big
			var ph := floorf(t * 24.0) + float(seed)   # it re-forks 24 times a second
			var pts := PackedVector2Array([Vector2(-L * 1.5, 0), Vector2(-L * 0.9, sin(ph * 1.7) * j), Vector2(-L * 0.35, -sin(ph * 2.3) * j), Vector2(L * 0.2, sin(ph * 3.1) * j * 0.6), Vector2(L * 0.55, 0)])
			c.draw_polyline(pts, Color(glow, 0.45), 4.2 * big)
			c.draw_polyline(pts, Color(core, 0.95), 1.4 * big)
			c.draw_circle(Vector2(L * 0.55, 0), 3.4 * big, Color(glow, 0.5))
			c.draw_circle(Vector2(L * 0.55, 0), 1.8 * big, core)
			return true
		"star":   # Solstice: a small four-point star that turns, a soft trail of starlight
			var R := (6.0 if sh == "pellet" else 7.5) * big
			var rot := t * 7.0 + float(seed)
			c.draw_line(Vector2(-R * 3.2, 0), Vector2(-R * 0.6, 0), Color(glow, 0.3), R * 0.7)
			c.draw_circle(Vector2.ZERO, R * 1.5, Color(glow, 0.18))
			c.draw_colored_polygon(_ngon(8, R, rot, R * 0.32), Color(glow.lerp(core, 0.5), 0.95))
			c.draw_circle(Vector2.ZERO, R * 0.3, core)
			return true
		"spike":  # Berg: a long ice spike, a pale edge down one side, frost puffs behind it
			var L := (22.0 if sh == "boulder" else 15.0) * big
			var W := (7.5 if sh == "boulder" else 4.5) * big
			for i in 3:
				c.draw_circle(Vector2(-L * (0.9 + 0.4 * i), sin(t * 9.0 + seed + i) * W * 0.4), W * (0.5 - 0.12 * i), Color(core, 0.35 - 0.1 * i))
			c.draw_circle(Vector2.ZERO, W * 1.6, Color(glow, 0.14))
			c.draw_colored_polygon(PackedVector2Array([Vector2(L, 0), Vector2(L * 0.1, -W), Vector2(-L * 0.6, -W * 0.55), Vector2(-L * 0.6, W * 0.55), Vector2(L * 0.1, W)]), Color(glow.lerp(core, 0.3), 0.92))
			c.draw_line(Vector2(-L * 0.5, -W * 0.35), Vector2(L * 0.85, -W * 0.05), Color(core, 0.95), 1.6 * big)
			return true
	return false

# A LANCE: one sniper round. A tracer far longer than it is wide: the glow thins out to nothing behind
# it, the core is a hair of near-white light, the head a hard point. Drawn with x = the way it flies.
static func _draw_lance(c: CanvasItem, core: Color, glow: Color, big: float, t: float, seed: int, element: String = "") -> void:
	var L := 150.0 * big           # the tracer behind the round
	var lt := tex(element, "lance") if element != "" else null
	if lt != null:   # Luna's feather tracer (tools/cut_fx5.gd: cut to what is lit, its point at the right): over the same length as the code tracer, its own shape for the height
		var x1 := 21.0 * big
		var lw := L + x1
		var lh := lw * lt.get_height() / float(lt.get_width())
		c.draw_texture_rect(lt, Rect2(-L, -lh * 0.5, lw, lh), false, Color.WHITE)
		return
	var n := 8
	for i in n:
		var u0 := float(i) / n
		var u1 := float(i + 1) / n
		var a0 := (1.0 - u0) * (1.0 - u0)
		var a1 := (1.0 - u1) * (1.0 - u1)
		var w0 := lerpf(4.2, 1.0, u0) * big
		var w1 := lerpf(4.2, 1.0, u1) * big
		var g0 := Color(glow, 0.5 * a0)
		var g1 := Color(glow, 0.5 * a1)
		c.draw_primitive(PackedVector2Array([Vector2(-L * u0, -w0), Vector2(-L * u1, -w1), Vector2(-L * u1, w1), Vector2(-L * u0, w0)]), PackedColorArray([g0, g1, g1, g0]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]))
		c.draw_line(Vector2(-L * u0, 0), Vector2(-L * u1, 0), Color(core, 0.95 * a0 + 0.05), 1.7 * big, true)
	var fl := 0.9 + 0.1 * sin(t * 37.0 + seed * 1.3)
	c.draw_line(Vector2(-8.0 * big, 0), Vector2(16.0 * big, 0), Color(glow, 0.7), 5.0 * big)   # the round itself
	c.draw_line(Vector2(-6.0 * big, 0), Vector2(18.0 * big, 0), Color(1, 1, 1, 0.98), 2.0 * big, true)
	c.draw_circle(Vector2(18.0 * big, 0), 2.6 * big * fl, Color(1, 1, 1, 0.95))
	c.draw_circle(Vector2(14.0 * big, 0), 8.0 * big, Color(glow, 0.16 * fl))
	c.draw_line(Vector2(-4.0 * big, 0), Vector2(-13.0 * big, -5.0 * big), Color(core, 0.6), 1.0)   # two barbs: a feather of light
	c.draw_line(Vector2(-4.0 * big, 0), Vector2(-13.0 * big, 5.0 * big), Color(core, 0.6), 1.0)

# ONE STRAIGHT RAY from the barrel (Orbit's rifle before it became a sniper rifle; kept for a hero whose stream "look" is "ray"): thin, steady, bright at the mouth, fading at its
# reach. A ribbon through the bolts bent whenever the aim moved; a sniper's ray must not.
static func draw_ray(c: CanvasItem, from: Vector2, dir: Vector2, reach: float, element: String, t: float, alpha: float = 1.0) -> void:
	var cols := colours(element)
	var core: Color = cols[0]
	var glow: Color = cols[1]
	var n := 10
	var side := dir.orthogonal()
	var w := 5.5 + 0.8 * sin(t * 40.0)
	for i in n:
		var u0 := float(i) / n
		var u1 := float(i + 1) / n
		var a0 := 1.0 - smoothstep(0.6, 1.0, u0)
		var a1 := 1.0 - smoothstep(0.6, 1.0, u1)
		var p0 := from + dir * reach * u0
		var p1 := from + dir * reach * u1
		c.draw_primitive(PackedVector2Array([p0 - side * w, p1 - side * w, p1 + side * w, p0 + side * w]), PackedColorArray([Color(glow, 0.3 * a0 * alpha), Color(glow, 0.3 * a1 * alpha), Color(glow, 0.3 * a1 * alpha), Color(glow, 0.3 * a0 * alpha)]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]))
		c.draw_line(p0, p1, Color(core, 0.95 * a0 * alpha), 1.8, true)
	for g in 3:   # glints running up the ray
		var u := fposmod(t * 2.2 + g / 3.0, 1.0)
		c.draw_circle(from + dir * reach * u, 2.2, Color(1, 1, 1, 0.9 * alpha * (1.0 - smoothstep(0.6, 1.0, u))))
	c.draw_circle(from, 4.0, Color(core, 0.9 * alpha))

# a short wide CONE from the barrel (Tundra's blizzard, Blaze's heat haze): a soft fan of light that
# flickers, drawn once per frame under the loose bolts. `dir` = where the gun points, `reach` in px.
static func draw_cone(c: CanvasItem, from: Vector2, dir: Vector2, half: float, reach: float, element: String, t: float) -> void:
	var cols := colours(element)
	var glow: Color = cols[1]
	var n := 9
	for layer in 2:
		var rr := reach * (1.0 if layer == 0 else 0.62) * (0.96 + 0.04 * sin(t * 23.0 + layer))
		var pts := PackedVector2Array([from])
		var cl := PackedColorArray([Color(glow, 0.26 if layer == 0 else 0.3)])
		for i in n + 1:
			var a := lerpf(-half, half, float(i) / n)
			pts.append(from + dir.rotated(a) * rr * (0.93 + 0.07 * sin(t * 17.0 + i * 1.7 + layer)))
			cl.append(Color(glow, 0.0))
		c.draw_polygon(pts, cl)

# the painted piece a shape uses (fx/shots/<element>_<piece>.png), "" for none
static func piece(sh: String, k: String, big: float) -> String:
	match sh:
		"pellet":
			return "pellet_big" if big > 1.2 else "pellet"
		"ball":
			return "fireball" if k == "flame" else ("snowball" if k == "crystal" else "ball")
		"boulder":
			return "boulder"
	return ""

# Draws one hero bullet. `sh` = its shape, `big` = 1 or more (charged, crit), `seed` = its own
# number, `t` = the battle clock. Returns false when this element + shape has no look of its own
# (the caller then draws Luna's bolt as before).
static func draw(c: CanvasItem, sh: String, element: String, big: float, seed: int, t: float, age: float = 0.0) -> bool:
	var k := kind(element)
	var pc := piece(sh, k, big)
	var painted := pc != "" and tex(element, pc) != null   # Luna has painted this one
	var cols := colours(element)
	var core: Color = cols[0]
	var glow: Color = cols[1]
	var fl := 0.85 + 0.15 * sin(t * 31.0 + seed * 1.7)   # flicker
	if HERO.has(element) and not painted and _draw_hero_kind(c, sh, k, core, glow, big, seed, t, age, element):
		return true
	if (k == "volt" or k == "dark" or k == "shade") and not painted and _draw_kind(c, sh, k, core, glow, big, seed, t):
		return true
	match sh:
		"pellet":
			var L := 15.0 * big
			var W := 4.6 * big
			var pt := tex(element, "pellet_big" if big > 1.2 else "pellet")
			if pt != null:   # Luna's ice shard, its mist trailing behind
				var PS := (46.0 if big > 1.2 else 34.0) * maxf(big, 1.0) * (0.8 if big > 1.2 else 1.0)
				c.draw_texture_rect(pt, Rect2(-PS * 0.55, -PS * 0.5, PS, PS), false, Color.WHITE)
				return true
			c.draw_line(Vector2(-L * 1.7, 0), Vector2(-L * 0.3, 0), Color(glow, 0.35), 2.0)
			if k == "energy":   # a clean bolt of energy: a bright dash with a white point
				c.draw_line(Vector2(-L * 0.9, 0), Vector2(L * 0.5, 0), Color(glow, 0.55), W * 1.1)
				c.draw_line(Vector2(-L * 0.5, 0), Vector2(L * 0.5, 0), core, W * 0.42)
				c.draw_circle(Vector2(L * 0.5, 0), W * 0.45, core)
			elif k == "crystal":   # a sharp shard of ice
				c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.55, 0), Vector2(0, -W * 0.5), Vector2(-L * 0.45, 0), Vector2(0, W * 0.5)]), Color(glow, 0.55))
				c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.42, 0), Vector2(0, -W * 0.28), Vector2(-L * 0.25, 0), Vector2(0, W * 0.28)]), core)
			else:                # an ember: a hot head, a tail of flame
				c.draw_colored_polygon(PackedVector2Array([Vector2(L * 0.3, 0), Vector2(0, -W * 0.6), Vector2(-L * 0.9 * fl, 0), Vector2(0, W * 0.6)]), Color(glow, 0.7))
				c.draw_circle(Vector2(L * 0.05, 0), W * 0.5, core)
		"ball":
			var r := 5.4 * big
			var bt := tex(element, piece(sh, k, big))
			if bt != null:   # Luna's snowball: its loose flakes trail behind it
				var S := 21.0 * big / BALL_FILL
				c.draw_circle(Vector2(-r * 1.9, sin(t * 14.0 + seed) * 1.2), r * 0.7, Color(glow, 0.14))
				if k == "claw":   # Blaze's flame-claw (job 5): leaning left or right like the code claws, the same size as the snowball picture
					_spin_tex(c, bt, S, 0.5 if seed % 2 == 0 else -0.5, Color(1, 1, 1, 0.96))
					return true
				c.draw_texture_rect(bt, Rect2(-S * 0.5, -S * 0.5, S, S), false, Color(1, 1, 1, 0.96))
				return true
			for i in 3:   # a short trail of puffs
				c.draw_circle(Vector2(-r * (1.5 + 1.3 * i), sin(t * 14.0 + seed + i) * 1.2), r * (0.55 - 0.13 * i), Color(glow, 0.22 - 0.06 * i))
			c.draw_circle(Vector2.ZERO, r * 1.7, Color(glow, 0.2))
			if k == "flame":
				c.draw_colored_polygon(PackedVector2Array([Vector2(r * 0.4, -r * 0.9), Vector2(-r * 2.6 * fl, 0), Vector2(r * 0.4, r * 0.9)]), Color(glow, 0.65))
				c.draw_circle(Vector2.ZERO, r, Color(glow.lerp(core, 0.4), 0.95))
				c.draw_circle(Vector2(r * 0.15, 0), r * 0.55, core)
			else:
				c.draw_circle(Vector2.ZERO, r, Color(core, 0.95) if k == "crystal" else Color(glow.lerp(core, 0.5), 0.95))
				c.draw_circle(Vector2(r * 0.25, -r * 0.3), r * 0.42, Color(1, 1, 1, 0.9))   # the lit side
		"stream":
			# only a glint: the stream itself is ONE ribbon through all its bolts (draw_stream)
			if tex(element, "stream") == null:   # a painted stream needs no glint on each bolt
				c.draw_circle(Vector2.ZERO, 2.2 * big, Color(core, 0.7))
		"boulder":
			var R := 12.0 * big
			var bo := tex(element, "boulder")
			if bo != null:   # Luna's block of ice: it tumbles as it flies, a trail of frost behind it
				for i in 3:
					c.draw_circle(Vector2(-R * (1.3 + 0.9 * i), sin(t * 9.0 + seed + i * 1.3) * 3.0), R * (0.5 - 0.12 * i), Color(glow, 0.14 - 0.035 * i))
				var BS := R * 3.3
				var spin_a := t * 2.6 + seed
				var bx := Vector2(cos(spin_a), sin(spin_a)) * BS * 0.5
				var by := bx.orthogonal()
				c.draw_polygon(PackedVector2Array([-bx - by, bx - by, bx + by, -bx + by]), PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), bo)
				return true
			for i in 4:
				c.draw_circle(Vector2(-R * (1.2 + 0.9 * i), sin(t * 9.0 + seed + i * 1.3) * 3.0), R * (0.5 - 0.1 * i), Color(glow, 0.2 - 0.04 * i))
			c.draw_circle(Vector2.ZERO, R * 1.7, Color(glow, 0.16))
			if k == "crystal":   # a jagged block of ice, turning
				var pts := PackedVector2Array()
				var inner := PackedVector2Array()
				var spin := t * 3.0 + seed
				for i in 8:
					var a := spin + TAU * i / 8.0
					var rr := R * (0.82 + 0.3 * absf(sin(seed * 3.1 + i * 2.4)))
					pts.append(Vector2(cos(a), sin(a)) * rr)
					inner.append(Vector2(cos(a + 0.3), sin(a + 0.3)) * rr * 0.55)
				c.draw_colored_polygon(pts, Color(glow.lerp(core, 0.35), 0.9))
				c.draw_colored_polygon(inner, core)
				for i in 8:
					c.draw_line(inner[i], pts[i], Color(1, 1, 1, 0.45), 1.0)
			else:
				if k == "flame":
					c.draw_colored_polygon(PackedVector2Array([Vector2(R * 0.3, -R), Vector2(-R * 2.8 * fl, 0), Vector2(R * 0.3, R)]), Color(glow, 0.6))
				c.draw_circle(Vector2.ZERO, R, Color(glow.lerp(core, 0.3), 0.95))
				c.draw_circle(Vector2(R * 0.12, 0), R * 0.6 * fl, core)
		"lance":   # a sniper round in any element (only Orbit fires one today)
			_draw_lance(c, core, glow, big, t, seed, element)
		_:
			return false
	return true

# THE RIFLE'S STREAM (Rudy: a long steady stream with a range, that waves like a water gun when he
# moves). `pts` = the muzzle, then every stream bolt in the air from the newest to the oldest:
# each bolt keeps flying the way it was fired, so moving sideways bends the ribbon. Drawn with no
# transform set. `reach` = the weapon's range in px (the ribbon thins and fades toward it).
static func draw_stream(c: CanvasItem, pts: PackedVector2Array, element: String, t: float, reach: float) -> void:
	if pts.size() < 2:
		return
	var look := stream_look(element)
	if look == "bits" or look == "cone" or look == "ray":   # loose rivets / a cone / one straight ray: no ribbon (the bolts draw themselves, battle draws the cone or the ray)
		return
	var k := kind(element)
	var cols := colours(element)
	var core: Color = cols[0]
	var glow: Color = cols[1]
	# smooth the corners: two passes of corner cutting, the ends kept
	var line := pts
	for pass_i in 2:
		var sm := PackedVector2Array([line[0]])
		for i in line.size() - 1:
			sm.append(line[i].lerp(line[i + 1], 0.25))
			sm.append(line[i].lerp(line[i + 1], 0.75))
		sm.append(line[line.size() - 1])
		line = sm
	var st := tex(element, "stream")
	if st != null:
		_draw_stream_tex(c, line, st, t, reach, element)
		c.draw_circle(pts[0], 3.0, Color(core, 0.75))
		return
	var n := line.size()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var cl := PackedColorArray()
	var mid := PackedVector2Array()
	var along := 0.0
	for i in n:
		if i > 0:
			along += line[i].distance_to(line[i - 1])
		var u := clampf(along / maxf(reach, 1.0), 0.0, 1.0)
		var dir: Vector2 = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var nrm := dir.orthogonal()
		# it leaves the barrel thin, swells into a spray, and frays out at the end of its reach
		var w := lerpf(4.0, 12.5 if k == "flame" else 10.5, smoothstep(0.0, 0.5, u)) * (1.0 - 0.45 * smoothstep(0.75, 1.0, u))
		var wave := sin(along * 0.07 - t * 16.0) * 1.8 * u
		if k == "volt":   # an arc of lightning jitters instead of flowing
			wave = sin(along * 0.9 + floorf(t * 30.0) * 12.9) * 4.5 * minf(u * 4.0, 1.0)
		if k == "energy" or k == "dark":   # a beam: narrow and steady
			w *= 0.62
			wave *= 0.3
		if k == "feather":   # Orbit's ray: one thin, dead-straight line of light
			w = 3.2 * (1.0 - 0.3 * smoothstep(0.8, 1.0, u))
			wave = 0.0
		elif k == "wisp":    # foxfire: a ribbon that sways like a flame
			wave = sin(along * 0.045 - t * 9.0) * 5.5 * u
		elif k == "ink":     # a fat jet of ink
			w *= 1.2
		var p: Vector2 = line[i] + nrm * wave
		w *= 0.9 + 0.1 * sin(along * 0.21 - t * 23.0)
		left.append(p - nrm * w)
		right.append(p + nrm * w)
		mid.append(p)
		cl.append(Color(glow, (0.62 if k == "flame" else 0.5) * (1.0 - 0.7 * smoothstep(0.55, 1.0, u))))
	for i in n - 1:   # a soft outer spray first, twice as wide
		var a0 := Color(cl[i], cl[i].a * 0.32)
		var a1 := Color(cl[i + 1], cl[i + 1].a * 0.32)
		c.draw_primitive(PackedVector2Array([mid[i] + (left[i] - mid[i]) * 1.9, mid[i + 1] + (left[i + 1] - mid[i + 1]) * 1.9, mid[i + 1] + (right[i + 1] - mid[i + 1]) * 1.9, mid[i] + (right[i] - mid[i]) * 1.9]), PackedColorArray([a0, a1, a1, a0]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]))
	for i in n - 1:
		c.draw_primitive(PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), PackedColorArray([cl[i], cl[i + 1], cl[i + 1], cl[i]]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]))
	c.draw_polyline(mid, Color(core, 0.8), 2.4, true)
	# glints riding up the stream: frost sparkle, or sparks of fire
	var total := maxf(along, 1.0)
	for g in 5:
		var want := fposmod(t * 300.0 + g * total / 5.0, total)
		var run := 0.0
		for i in range(1, n):
			var seg := mid[i].distance_to(mid[i - 1])
			if run + seg >= want:
				var gp: Vector2 = mid[i - 1].lerp(mid[i], (want - run) / maxf(seg, 0.01))
				c.draw_circle(gp + Vector2(sin(g * 2.1 + t * 9.0) * 3.0, 0), 1.5, Color(1, 1, 1, 0.85) if k != "flame" else Color(1.0, 0.95, 0.6, 0.9))
				break
			run += seg
	c.draw_circle(pts[0], 4.0, Color(core, 0.9))   # the bright mouth of the barrel

# THE FEEL OF FIRING (step 4, 2026-11-14): each class sounds, flashes and lands its own way.
#   snd = the sound of a shot        flash = size of the burst of light at the barrel (0 = none)
#   hit = size of the hit splash     hit_every = show the splash on every Nth bolt only (the stream)
#   hit_snd = the sound of a hit     shake = screen shake when it fires / when it lands
const FEEL := {
	"pellet":  {"snd": "shot_pellet", "flash": 15.0, "hit": 22.0, "hit_every": 1, "hit_snd": "hit", "shake": 0.0, "hit_shake": 0.0},
	"ball":    {"snd": "shot_ball", "flash": 21.0, "hit": 34.0, "hit_every": 1, "hit_snd": "hit_puff", "shake": 0.0, "hit_shake": 0.0},
	"stream":  {"snd": "stream", "flash": 0.0, "hit": 17.0, "hit_every": 3, "hit_snd": "hit_soft", "shake": 0.0, "hit_shake": 0.0},
	"boulder": {"snd": "shot_heavy", "flash": 40.0, "hit": 48.0, "hit_every": 1, "hit_snd": "boom", "shake": 0.16, "hit_shake": 0.3},
	"lance":   {"snd": "shot_heavy", "flash": 34.0, "hit": 30.0, "hit_every": 1, "hit_snd": "hit", "shake": 0.1, "hit_shake": 0.0},   # the sniper round: one loud crack
}

static func feel(sh: String) -> Dictionary:
	return FEEL.get(sh, FEEL["pellet"])

# THE TWIN PISTOLS' TRICK, by element (2026-11-16). Every 3rd volley does something extra. It was an
# electric arc for every hero; now only Sparks arcs, the others do what their element does.
# [chip, line for the Weapons screen]
const TWIN_TRICK := {
	"scavenger": ["Arc", "Twin shots; every 3rd arcs to a second enemy"],
	"frost": ["Chill", "Twin snowballs; every 3rd chills the enemy it hits"],
	"solar": ["Ignite", "Twin fireballs; every 3rd sets its enemy burning"],
	"ion": ["Sure shot", "Twin bolts; every 3rd is a sure critical hit"],
	"void": ["Leech", "Twin shades; every 3rd heals him a little"],
	"nightmare": ["Mark", "Twin crescents; every 3rd marks its enemy so shots crit it"],
}

static func twin_trick(element: String) -> Array:
	if HERO.has(element):
		return HERO[element].trick
	return TWIN_TRICK.get(element, TWIN_TRICK["scavenger"])
