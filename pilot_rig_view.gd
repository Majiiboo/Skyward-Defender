class_name PilotRigView
extends Node2D
# Draws one PilotRig with its three layers in the right order: the flames as light
# BEHIND him, the pilot himself, then the visor light and muzzle flash in FRONT.
# Add it where the pilot should appear (battle, Home wallpaper); each frame call
# update() with what he is doing, then read muzzle() for where bullets start.

var rig := PilotRig.Rig.new()
var X := {}
var pos := Vector2.ZERO
var height := 60.0
var alpha := 1.0
var _rim: Node2D
var _rim_col := PilotRig.RIM   # the outline colour its shader holds now
var _edge: Node2D
var _edge_on := false
var _behind: Node2D
var _front: Node2D
var _shield: Node2D
# Aegis card (battle sets these): a thin band of light that hugs his outline.
var shield := 0.0          # 0 off .. 1 full strength (brighter with more Aegis, flares on hits)
var shield_form := 1.0     # 0 -> 1 as the band closes in around him after the card is picked
var shield_col := Color(0.55, 0.85, 1.0)
var front_only := false     # always face the camera (Gear showcase): the chunky chibi front pose
var face_override := 2.0    # Heroes page swivel (Rudy, dev172): -1..1 sets the facing by hand; 2 = off
var spin_override := -1.0   # the full circle (dev188): 0..1 round the figure (0 left side, .25 camera, .5 right, .75 back); -1 = off
var fight := false            # the fight and the Home battle set this: a hero with fight pieces (HeroFight) is drawn from them
var fstate := HeroFight.State.new()
var ink := false              # the fight sets this: a thin dark outline round him (c1warn)
const INK_COL := Color(0.02, 0.02, 0.06, 0.9)
const INK_PX := 1.4           # how far the ink reaches past the rim
var _ink: Node2D
var _muz := Vector2.ZERO     # the muzzle point remembered (muzzle())
var _muz_pos := Vector2.INF
var _muz_h := -1.0
var _muz_ok := false

func _init() -> void:
	# c1warn (COMBAT-PLAN pass 1): the ink, a thin DARK outline outside the rim, behind everything of his: he reads
	# inside his own light and on a bright sky. Only where `ink` is set (the fight); the same flat-colour shader as the rim
	_ink = Node2D.new()
	var im := ShaderMaterial.new()
	im.shader = Shader.new()
	im.shader.code = "shader_type canvas_item;
uniform vec4 rim : source_color;
void fragment() { COLOR = vec4(rim.rgb, texture(TEXTURE, UV).a * rim.a * COLOR.a); }"
	im.set_shader_parameter("rim", INK_COL)
	_ink.material = im
	_ink.show_behind_parent = true
	_ink.draw.connect(_draw_ink)
	add_child(_ink)
	# rim: his whole outline in one flat cool colour, nudged a pixel each way, behind him
	_rim = Node2D.new()
	var sm := ShaderMaterial.new()
	sm.shader = Shader.new()
	sm.shader.code = "shader_type canvas_item;
uniform vec4 rim : source_color;
void fragment() { COLOR = vec4(rim.rgb, texture(TEXTURE, UV).a * rim.a * COLOR.a); }"
	sm.set_shader_parameter("rim", PilotRig.RIM)
	_rim.material = sm
	_rim.show_behind_parent = true
	_rim.draw.connect(_draw_rim)
	add_child(_rim)
	# shield: his silhouette in one light colour, spread a few pixels round him, added as
	# light behind him so only a thin band shows past his edges
	_shield = Node2D.new()
	var shm := ShaderMaterial.new()
	shm.shader = Shader.new()
	shm.shader.code = "shader_type canvas_item;
render_mode blend_add;
uniform vec4 col : source_color;
void fragment() { COLOR = vec4(col.rgb, texture(TEXTURE, UV).a * col.a * COLOR.a); }"
	_shield.material = shm
	_shield.show_behind_parent = true
	_shield.draw.connect(_draw_shield)
	add_child(_shield)
	_behind = _light_layer(_draw_behind)
	_behind.show_behind_parent = true
	# a hero's own edge light (HeroFight kit "aura": Arc only): his silhouette in a pale electric colour, added as light
	# behind him and spread a couple of pixels, so a thin band hugs his outline
	_edge = Node2D.new()
	_edge.material = HeroFight.edge_material()
	_edge.show_behind_parent = true
	_edge.draw.connect(_draw_edge)
	add_child(_edge)
	_front = _light_layer(_draw_front)

func _light_layer(fn: Callable) -> Node2D:
	var n := Node2D.new()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	n.material = m
	n.draw.connect(fn)
	add_child(n)
	return n

# aim: rifle angle (0 = right, -PI/2 = up). lean -1..1 (+ = moving right).
# hover: thruster power 0.35..1.9. vy: vertical speed px/s (+ = falling).
func update(delta: float, at: Vector2, aim: float, lean: float, hover: float, vy: float, a: float = 1.0) -> void:
	pos = at
	alpha = a
	rig.update(delta, aim, lean, hover, vy)
	fstate.update(delta, at, aim)
	rig.spin = spin_override
	if spin_override >= 0.0:
		rig.face = cos(spin_override * TAU)   # the lights and muzzle follow the nearest front facing
		rig.face_target = rig.face
	elif face_override >= -1.0 and face_override <= 1.0:
		rig.face = face_override
		rig.face_target = face_override
	elif front_only and PilotRig.front_ready():
		rig.face = 0.0
	_muz_ok = false
	# the side rig's bones: the fight figure (HeroFight) never draws them, it only needs X not to be
	# empty, so in a fight it is solved once (night round 6); solved every frame again off fight mode
	if X.is_empty() or not _fight():
		X = PilotRig.solve(rig)
	queue_redraw()
	if ink:
		_ink.queue_redraw()
	_rim.queue_redraw()
	_shield.queue_redraw()
	_behind.queue_redraw()
	_front.queue_redraw()
	if _fight() and not HeroFight.aura_of().is_empty():
		_edge.queue_redraw()
		_edge_on = true
	elif _edge_on:   # (the hero changed: the old edge goes)
		_edge.queue_redraw()
		_edge_on = false

func _fight() -> bool:
	return fight and HeroFight.ready()

# power: 1 = a normal shot, more for a heavy or charged one (the weapon kicks harder)
func fire(power: float = 1.0) -> void:
	_muz_ok = false
	rig.fire()
	fstate.fire(power)

func hit() -> void:
	_muz_ok = false
	fstate.hit()

func cast() -> void:
	_muz_ok = false
	fstate.do_cast()

func muzzle() -> Vector2:
	if X.is_empty():
		X = PilotRig.solve(rig)
	if _fight():
		# remembered until his pose changes (update, fire, hit, cast) or he moves (night round 6):
		# the fight asks it several times a frame and the answer is the same each time
		if not (_muz_ok and _muz_pos == pos and _muz_h == height):
			_muz = HeroFight.muzzle(fstate, pos, height * PilotRig.SIZE)
			_muz_pos = pos
			_muz_h = height
			_muz_ok = true
		return _muz
	if PilotRig.hero_mode():
		return PilotRig.hero_muzzle(rig, pos, height * PilotRig.SIZE)
	return PilotRig.muzzle_screen(rig, X, pos, height * PilotRig.SIZE)

# the barrel of a given gun of two (0 right, 1 left; -2 = the one that just fired): the flash, Blaze's flame cones
# and the heat dot sit on the gun that fired, not the one whose turn is next (muzzle() is where the NEXT shot starts)
func muzzle_of(which: int) -> Vector2:
	if not _fight():
		return muzzle()
	return HeroFight.muzzle(fstate, pos, height * PilotRig.SIZE, fstate.shot if which == -2 else which)

# The pilot: the side rig, and while he turns, the front pose taking over (Luna's
# front parts) so he swings round through facing the camera instead of mirroring.
func _side_a() -> float:
	return alpha * (smoothstep(0.38, 0.47, absf(rig.face)) if PilotRig.front_ready() else 1.0)

func _front_a() -> float:
	return alpha * PilotRig.front_weight(rig) if PilotRig.front_ready() else 0.0

func _draw_figure(c: CanvasItem, at: Vector2, lift: Color = PilotRig.LIFT) -> void:
	var h := height * PilotRig.SIZE
	var tn: Color = PilotRig.fight_tint if _fight() else PilotRig.hero_tint
	if lift == PilotRig.LIFT and tn != Color.WHITE:   # a stand-in figure (Heroes.ART_OF) wears the new hero s own colour
		lift = Color(lift.r * tn.r, lift.g * tn.g, lift.b * tn.b)
	if _fight():   # the hero from above, in moving pieces (2026-11-12)
		HeroFight.draw(c, fstate, at, h, alpha, lift)
		return
	if PilotRig.hero_mode():   # a hero from Luna's frames (dev172)
		PilotRig.draw_hero(c, rig, at, h, alpha, lift)
		return
	if rig.spin >= 0.0 and PilotRig.turn_ready():   # spinning on the Heroes page: Luna's frames all the way round
		PilotRig.draw_turn(c, rig, at, h, alpha, lift)
		return
	var sa := _side_a()
	var fa := _front_a()
	if not PilotRig.front_ready() or front_only:
		if sa > 0.01:
			PilotRig.draw(c, rig, X, at, h, 0.0, sa, lift)
		if fa > 0.01:
			PilotRig.draw_front(c, rig, at, h, fa, lift, -1.0, front_only)
		return
	if PilotRig.turn_ready():
		# Luna's turn-around frames (dev161): the rig hands over to them for the turn
		var tw := PilotRig.turn_weight(rig)
		if tw < 0.995:
			PilotRig.draw(c, rig, X, at, h, 0.0, alpha * (1.0 - tw), lift)
		if tw > 0.005:
			PilotRig.draw_turn(c, rig, at, h, alpha * tw, lift)
		return
	# the turn (dev158): the head goes first, the body follows; each on its own alpha
	var sha := alpha * PilotRig.side_head_weight(rig)
	var fha := alpha * PilotRig.front_head_weight(rig)
	if sa > 0.01 or sha > 0.01:
		PilotRig.draw(c, rig, X, at, h, 0.0, sa, lift, sha)
	if fa > 0.01 or fha > 0.01:
		PilotRig.draw_front(c, rig, at, h, fa, lift, fha)

func _draw() -> void:
	if not X.is_empty():
		_draw_figure(self, pos)

func _draw_rim() -> void:
	if X.is_empty():
		return
	var rc: Color = HeroFight.rim_of() if _fight() else PilotRig.RIM   # (a hero's own outline colour: Arc's is electric)
	if rc != _rim_col:
		_rim_col = rc
		(_rim.material as ShaderMaterial).set_shader_parameter("rim", rc)
	var d := maxf(1.0, height * PilotRig.SIZE / 60.0)
	for o in [Vector2(0, -d), Vector2(-d, 0), Vector2(d, 0), Vector2(0, d * 0.6)]:
		_draw_figure(_rim, pos + o, Color(1, 1, 1))

func _draw_ink() -> void:
	if X.is_empty() or not ink:
		return
	var d := maxf(1.0, height * PilotRig.SIZE / 60.0) + INK_PX
	var n := 4   # (four copies on the diagonals; the rim s four fill the gaps between them. Eight cost about 80 more draw calls a frame, a millisecond on the PC: measured)
	for k in n:
		_draw_figure(_ink, pos + Vector2.from_angle(TAU * (float(k) + 0.5) / float(n)) * d, Color(1, 1, 1))

func _draw_shield() -> void:
	if X.is_empty() or shield <= 0.01:
		return
	var h := height * PilotRig.SIZE
	var f := smoothstep(0.0, 1.0, shield_form)
	# the band fades in on his outline (c1warn: it used to start wide and tighten onto him; only danger closes inward now)
	var d := maxf(2.0, h / 24.0)
	var a := shield * lerpf(0.25, 1.0, f) * (0.75 + 0.25 * sin(rig.t * 3.0))
	(_shield.material as ShaderMaterial).set_shader_parameter("col", Color(shield_col, 0.32 * a))
	for k in 8:
		var o := Vector2.from_angle(TAU * k / 8.0) * d
		_draw_figure(_shield, pos + o, Color(1, 1, 1))

func _draw_edge() -> void:
	if not X.is_empty() and _fight():
		HeroFight.draw_edge(_edge, fstate, pos, height * PilotRig.SIZE, alpha)

func _draw_behind() -> void:
	if not X.is_empty():
		var h := height * PilotRig.SIZE
		Backdrop.soft_glow(_behind, pos + Vector2(0, -h * 0.1), h * 0.5, Color(PilotRig.BACKLIGHT, PilotRig.BACKLIGHT.a * alpha))
		if _fight():   # a hero's own light behind him (HeroFight kit "aura": Arc only)
			HeroFight.draw_aura(_behind, fstate, pos, h, alpha)
		if not _fight() and not PilotRig.hero_mode():   # heroes carry their own flames in the frames
			PilotRig.draw_light(_behind, rig, X, pos, h, PilotSprite.style, 0.0, alpha)

func _draw_front() -> void:
	if not X.is_empty():
		if _fight():
			var fh := height * PilotRig.SIZE
			HeroFight.draw_flames(_front, fstate, pos, fh, alpha)
			if rig.recoil > 0.2:
				_front.draw_circle(HeroFight.muzzle(fstate, pos, fh, fstate.shot), height * 0.085 * rig.recoil, Color(Heroes.element_color(Heroes.element_of(PilotRig.hero)), 0.7 * alpha))
			return
		if PilotRig.hero_mode():
			if rig.recoil > 0.2:   # the muzzle flash at the weapon's barrel
				var m := PilotRig.hero_muzzle(rig, pos, height * PilotRig.SIZE)
				_front.draw_circle(m, height * 0.09 * rig.recoil, Color(Heroes.element_color(Heroes.element_of(PilotRig.hero)), 0.7 * alpha))
			return
		PilotRig.draw_glow(_front, rig, X, pos, height * PilotRig.SIZE, 0.0, alpha)
