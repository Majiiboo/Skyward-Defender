class_name MotionFx
extends RefCounted
# LUNA'S MOTION EXTRAS (brief: Desktop "Luna to-do 3 Dec/4 motion extras"; REVIEW-motion.md "Luna"):
# small light pictures, cut by tools/cut_fx_motion.gd into fx/motion/. The fight (battle.gd) owns one of these:
# it calls the moments (spark, ripple, shatter, evolve, dust, flare), step() once a frame, draw_crack() on its own
# layer right after the shield and draw_light() on its ADDITIVE effect layer (they are light on black).
# Cheap on a phone: every moment lives in a fixed pool made once (no arrays or dictionaries made while it
# runs), a new one takes the oldest slot, and battery saver (Perf.lite) keeps half the sparks and ripples.
# Each picture is optional: a moment whose picture is missing draws nothing.

const DIR := "res://fx/motion/%s.png"
const NAMES := ["shield_cracked", "shield_ripple", "impact_spark_1", "impact_spark_2", "impact_spark_3", "evolve_burst",
	"card_glint", "boss_landing_dust", "core_ready_flare", "pod_vent_puff", "shield_shard_1", "shield_shard_2",
	"shield_shard_3", "shield_shard_4", "shield_shard_5", "shield_shard_6", "shield_shard_7", "shield_shard_8"]
# where each shard sits in the dome shell's picture (a share of its box), printed by tools/cut_fx_motion.gd
const SHARD_AT := [Rect2(0.0000, 0.1344, 0.2713, 0.8656), Rect2(0.2422, 0.0000, 0.2214, 0.5806), Rect2(0.5385, 0.0000, 0.2214, 0.5699),
	Rect2(0.7308, 0.1344, 0.2692, 0.8656), Rect2(0.1206, 0.3441, 0.2672, 0.6559), Rect2(0.3805, 0.4570, 0.2464, 0.3710),
	Rect2(0.6185, 0.3441, 0.2713, 0.6559), Rect2(0.4314, 0.0000, 0.1476, 0.4892)]
const SPARKS := 8          # live impact sparks at most (4 on battery saver)
const RIPPLES := 4         # live shield ripples at most (2 on battery saver)
const T_SPARK := 0.13      # the three-frame flash
const T_RIPPLE := 0.5
const T_SHARD := 0.95
const T_EVO := 0.95
const T_DUST := 0.75
const T_FLARE := 0.65
const CRACK_FROM := 0.5    # the cracks start to show below half a shield, full at CRACK_FULL
const CRACK_FULL := 0.12

static var _tex := {}      # loaded once for every fight (and the pods' puff)

static func tex(n: String) -> Texture2D:
	if _tex.is_empty():
		for k in NAMES:
			if ResourceLoader.exists(DIR % k):
				_tex[k] = load(DIR % k)
		_tex["_"] = null   # (loaded: nothing more to look for)
	return _tex.get(n)

var _n_sp := 0                        # pool sizes: 0 until setup() makes the pools (a moment before it is skipped,
var _sp_pos := PackedVector2Array()   # never an index past an empty pool once another page has loaded the pictures)
var _sp_t := PackedFloat32Array()     # time left (0 = free)
var _sp_col := PackedColorArray()
var _sp_size := PackedFloat32Array()
var _sp_rot := PackedFloat32Array()
var _sp_i := 0
var _n_rp := 0
var _rp_pos := PackedVector2Array()
var _rp_t := PackedFloat32Array()
var _rp_col := PackedColorArray()
var _rp_i := 0
var _sh_t := 0.0                      # the shatter: time left
var _sh_box := Rect2()                # the dome's picture box when it broke
var _sh_col := Color.WHITE
var _evo_t := 0.0                     # the evolve burst: time left (it waits while above T_EVO)
var _dust_t := 0.0
var _dust_pos := Vector2.ZERO
var _dust_col := Color.WHITE
var _flare_t := 0.0
var _spin := 0.0                      # a turn for the sparks, stepped (no random numbers needed)
var _shards: Array[Texture2D] = []    # the eight shards and the three spark frames, looked up once in setup()
var _spark_frames: Array[Texture2D] = []

func setup() -> void:
	var lite: bool = Perf.lite()
	_n_sp = SPARKS / 2 if lite else SPARKS
	_n_rp = RIPPLES / 2 if lite else RIPPLES
	_sp_pos.resize(_n_sp)
	_sp_t.resize(_n_sp)
	_sp_col.resize(_n_sp)
	_sp_size.resize(_n_sp)
	_sp_rot.resize(_n_sp)
	_rp_pos.resize(_n_rp)
	_rp_t.resize(_n_rp)
	_rp_col.resize(_n_rp)
	_sp_t.fill(0.0)
	_rp_t.fill(0.0)
	_sh_t = 0.0
	_evo_t = 0.0
	_dust_t = 0.0
	_flare_t = 0.0
	tex("_")
	_shards.clear()
	for i in 8:
		_shards.append(tex("shield_shard_%d" % (i + 1)))
	_spark_frames.clear()
	for i in 3:
		_spark_frames.append(tex("impact_spark_%d" % (i + 1)))

func step(dt: float) -> void:
	for i in _n_sp:
		if _sp_t[i] > 0.0:
			_sp_t[i] = maxf(_sp_t[i] - dt, 0.0)
	for i in _n_rp:
		if _rp_t[i] > 0.0:
			_rp_t[i] = maxf(_rp_t[i] - dt, 0.0)
	_sh_t = maxf(_sh_t - dt, 0.0)
	_evo_t = maxf(_evo_t - dt, 0.0)
	_dust_t = maxf(_dust_t - dt, 0.0)
	_flare_t = maxf(_flare_t - dt, 0.0)

# ---- the moments ----
# a shot lands on a bug: the white three-frame flash, coloured like the shot (col), size = its width in px
func spark(pos: Vector2, col: Color, size: float) -> void:
	if not _tex.has("impact_spark_1") or _n_sp == 0:
		return
	_spin += 1.9
	_sp_pos[_sp_i] = pos
	_sp_t[_sp_i] = T_SPARK
	_sp_col[_sp_i] = col
	_sp_size[_sp_i] = size
	_sp_rot[_sp_i] = _spin
	_sp_i = (_sp_i + 1) % _n_sp

# a bug's hit lands on the shield: a honeycomb ring spreads from that spot
func ripple(pos: Vector2, col: Color) -> void:
	if not _tex.has("shield_ripple") or _n_rp == 0:
		return
	_rp_pos[_rp_i] = pos
	_rp_t[_rp_i] = T_RIPPLE
	_rp_col[_rp_i] = col
	_rp_i = (_rp_i + 1) % _n_rp

# the shield breaks: its eight pieces fly off the dome and fade (centre = the dome's foot, rx/ry its size)
func shatter(centre: Vector2, rx: float, ry: float, col: Color) -> void:
	if not _tex.has("shield_shard_1"):
		return
	_sh_box = Rect2(centre.x - rx, centre.y - ry, rx * 2.0, ry)
	_sh_col = col
	_sh_t = T_SHARD

# the hero evolves: a big gold burst off him, after `wait` s (the card flies into him first)
func evolve(wait: float = 0.0) -> void:
	if _tex.has("evolve_burst"):
		_evo_t = T_EVO + wait

# a boss lands: a ring of dust on the ground in her colour
func dust(pos: Vector2, col: Color) -> void:
	if not _tex.has("boss_landing_dust"):
		return
	_dust_pos = pos
	_dust_col = col
	_dust_t = T_DUST

# the Core Pulse turns ready: a twinkle on the core
func flare() -> void:
	if _tex.has("core_ready_flare"):
		_flare_t = T_FLARE

# ---- drawing ----
# on the fight's own layer, right after the shield: the cracked shell over the dome, in as the shield goes
func draw_crack(ci: CanvasItem, centre: Vector2, rx: float, ry: float, shield: float, hit_t: float) -> void:
	if shield <= 0.0 or shield >= CRACK_FROM or not _tex.has("shield_cracked"):
		return
	var a: float = smoothstep(CRACK_FROM, CRACK_FULL, shield)
	if hit_t >= 0.0 and hit_t < 0.3:   # a fresh hit: the cracks flash a little
		a = minf(a * (1.0 + 0.6 * (1.0 - hit_t / 0.3)), 1.0)
	ci.draw_texture_rect(_tex.shield_cracked, Rect2(centre.x - rx, centre.y - ry, rx * 2.0, ry), false, Color(1, 1, 1, 0.85 * a))

# on the ADDITIVE effect layer: everything else (hero = where he is now, eye = the core's middle)
func draw_light(ci: CanvasItem, hero: Vector2, eye: Vector2) -> void:
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)   # (what was drawn before may leave a turn set)
	# the shield's hit ripples
	if _tex.has("shield_ripple"):
		var rt: Texture2D = _tex.shield_ripple
		for i in _n_rp:
			if _rp_t[i] <= 0.0:
				continue
			var k: float = 1.0 - _rp_t[i] / T_RIPPLE
			var w: float = lerpf(36.0, 130.0, 1.0 - (1.0 - k) * (1.0 - k))
			var c: Color = _rp_col[i]
			ci.draw_texture_rect(rt, Rect2(_rp_pos[i].x - w * 0.5, _rp_pos[i].y - w * 0.32, w, w * 0.64), false, Color(c.r, c.g, c.b, pow(1.0 - k, 1.2)))
			ci.draw_texture_rect(rt, Rect2(_rp_pos[i].x - w * 0.5, _rp_pos[i].y - w * 0.32, w, w * 0.64), false, Color(1, 1, 1, 0.5 * pow(1.0 - k, 2.0)))   # (twice: it must read over the busy dome)
	# the shield's shards: each from its own place, out from the dome's foot, turning a little, fading
	if _sh_t > 0.0:
		var k: float = 1.0 - _sh_t / T_SHARD
		var go: float = 1.0 - pow(1.0 - k, 2.5)   # fast off the dome, slowing
		var foot := Vector2(_sh_box.get_center().x, _sh_box.end.y)
		var a: float = pow(1.0 - k, 1.3)
		for i in 8:
			var st: Texture2D = _shards[i] if i < _shards.size() else null
			if st == null:
				continue
			var sr: Rect2 = SHARD_AT[i]
			var r := Rect2(_sh_box.position + sr.position * _sh_box.size, sr.size * _sh_box.size)
			var mid := r.get_center()
			var out := (mid - foot).normalized()
			var p: Vector2 = mid + (out * 90.0 + Vector2(0.0, -20.0)) * go + Vector2(0.0, 60.0 * k * k)   # out, then falling
			var turn: float = (0.5 if i % 2 == 0 else -0.5) * go
			ci.draw_set_transform(p, turn, Vector2.ONE * lerpf(1.0, 0.8, go))
			ci.draw_texture_rect(st, Rect2(-r.size * 0.5, r.size), false, Color(_sh_col.r, _sh_col.g, _sh_col.b, a))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	# the boss's landing dust
	if _dust_t > 0.0:
		var k: float = 1.0 - _dust_t / T_DUST
		var w: float = lerpf(150.0, 420.0, 1.0 - pow(1.0 - k, 3.0))
		ci.draw_texture_rect(_tex.boss_landing_dust, Rect2(_dust_pos.x - w * 0.5, _dust_pos.y - w * 0.5, w, w), false,
			Color(_dust_col.r, _dust_col.g, _dust_col.b, 0.6 * pow(1.0 - k, 1.5)))
	# the evolve burst: in fast, held, out slowly, turning, round the hero
	if _evo_t > 0.0 and _evo_t <= T_EVO:
		var k: float = 1.0 - _evo_t / T_EVO
		var w: float = lerpf(90.0, 250.0, 1.0 - pow(1.0 - k, 3.0))
		var a: float = minf(k / 0.1, 1.0) * pow(1.0 - k, 1.2)
		ci.draw_set_transform(hero, k * 0.7, Vector2.ONE)
		ci.draw_texture_rect(_tex.evolve_burst, Rect2(-w * 0.5, -w * 0.5, w, w), false, Color(1, 1, 1, a))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	# the core's ready twinkle
	if _flare_t > 0.0:
		var k: float = 1.0 - _flare_t / T_FLARE
		var s: float = sin(PI * minf(k * 1.4, 1.0))
		var w: float = 84.0 * s
		ci.draw_set_transform(eye, k * 0.9, Vector2.ONE)
		ci.draw_texture_rect(_tex.core_ready_flare, Rect2(-w * 0.5, -w * 0.5, w, w), false, Color(1, 1, 1, s))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	# the impact sparks: three frames, one after the other
	if _tex.has("impact_spark_1"):
		for i in _n_sp:
			if _sp_t[i] <= 0.0:
				continue
			var k: float = 1.0 - _sp_t[i] / T_SPARK
			var f: int = mini(int(k * 3.0), 2)
			var st: Texture2D = _spark_frames[f] if f < _spark_frames.size() else null
			if st == null:
				continue
			var w: float = _sp_size[i]
			var c: Color = _sp_col[i]
			ci.draw_set_transform(_sp_pos[i], _sp_rot[i], Vector2.ONE)
			ci.draw_texture_rect(st, Rect2(-w * 0.5, -w * 0.5, w, w), false, Color(c.r, c.g, c.b, 1.0 if f < 2 else 0.7))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)

# A shine that sweeps across a card (the picked card as it leaves): a clipped child with the glint added as
# light, gone after the sweep. Nothing on battery saver.
static func card_glint(card: Control, dur: float = -1.0) -> void:
	if dur < 0.0:   # (w1_motion: unless a caller says, the sweep takes a page's time, a token of motion.gd; it was 0.26)
		dur = UIKit.MotionT.T_PAGE
	var gt := tex("card_glint")
	if gt == null or Perf.lite() or card.size.x < 4.0:
		return
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.clip_contents = true
	clip.size = card.size
	card.add_child(clip)
	var g := TextureRect.new()
	g.texture = gt
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var side: float = maxf(card.size.x, card.size.y) * 1.1
	g.size = Vector2(side, side)
	g.position = Vector2(-side, (card.size.y - side) * 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	g.material = add
	clip.add_child(g)
	var tw := g.create_tween()
	UIKit.MotionT.eased(tw.tween_property(g, "position:x", card.size.x, dur), UIKit.MotionT.CONT)   # (w1_motion: the continuous ease, from motion.gd)
	tw.tween_callback(clip.queue_free)

# the pod's steam: two puffs out of the gap as the doors part (open = 0 shut .. 1 open), on an additive layer.
# r = the pod's box; the doors' gap runs down its middle.
static func draw_pod_puff(ci: CanvasItem, r: Rect2, open: float) -> void:
	var pt := tex("pod_vent_puff")
	if pt == null or open <= 0.0 or open >= 0.75:
		return
	var k: float = open / 0.75
	var a: float = sin(PI * minf(k * 1.3, 1.0)) * 0.85
	var w: float = r.size.x * lerpf(0.34, 0.75, k)
	var h: float = w * pt.get_height() / pt.get_width()
	for i in 2:
		var y: float = r.position.y + r.size.y * (0.3 if i == 0 else 0.72) + (-1.0 if i == 0 else 1.0) * r.size.y * 0.06 * k
		ci.draw_texture_rect(pt, Rect2(r.position.x + r.size.x * 0.5 - w * 0.5, y - h * 0.5, w, h), false, Color(1, 1, 1, a))

# the shield's colour as Backdrop.draw_force_field paints it (elite purple, a fielded theme's colour), a little whiter
static func shield_col(elite: bool, tint: Color) -> Color:
	var c: Color = Backdrop.PURPLE if elite else (Backdrop.CYAN.lerp(Color(tint, 1.0), 0.8) if tint.a > 0.0 else Backdrop.CYAN)
	return c.lerp(Color.WHITE, 0.35)
