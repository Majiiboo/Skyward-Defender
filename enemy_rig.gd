class_name EnemyRig
extends RefCounted
# Draws enemies from painted parts instead of whole frames, so wings flap on a
# smooth curve at any speed. Each enemy = body + a wing hinged on each side
# (one painted wing, mirrored for the left). The Hive Mother adds egg sacs and
# claws. Anchors are 0..1 across the body image.

# Luna's 3D bugs (dev87): bodies seen from above with the head pointing DOWN, wings
# hinged at the shoulders behind the head and swept back (up) at rest. "sac" and
# "muzzle" are the Spitter's goo sac (on its back, top) and mouth (bottom).
const PARTS := {
	"scout":   {"hinge_l": Vector2(0.36, 0.62), "hinge_r": Vector2(0.64, 0.62), "wing_scale": 0.42, "flap": 50.0, "amp": 0.45, "rest": 0.55},
	"drifter": {"hinge_l": Vector2(0.30, 0.55), "hinge_r": Vector2(0.70, 0.55), "wing_scale": 0.62, "flap": 30.0, "amp": 0.35, "rest": 0.45},
	"spitter": {"hinge_l": Vector2(0.32, 0.62), "hinge_r": Vector2(0.68, 0.62), "wing_scale": 0.50, "flap": 42.0, "amp": 0.40, "rest": 0.55,
		"sac": Vector2(0.5, 0.16), "muzzle": Vector2(0.5, 0.97)},
	"diver":   {"hinge_l": Vector2(0.36, 0.66), "hinge_r": Vector2(0.64, 0.66), "wing_scale": 0.50, "flap": 46.0, "amp": 0.40, "rest": 0.75},
	"hive_mother": {"hinge_l": Vector2(0.24, 0.52), "hinge_r": Vector2(0.76, 0.52), "wing_scale": 0.95, "flap": 7.0, "amp": 0.25, "rest": 0.40},
}
static var _tex := {}
const WING_BLUR := [0.55, 0.42, 0.3]   # alpha of each motion-blur copy of a beating wing

# Luna's parts round 1 (dev161): a clean body (no legs or feelers painted on) plus legs as
# one piece per side, feelers as one piece, and the Spitter's sac full / empty. Each leg
# piece: pv = the joint in its own picture (0..1), at = where it attaches on the body
# (0..1 of the OLD body picture, so the wing hinges stay right), rot = its rest angle,
# s = its size as a share of the body scale. Legs paddle, feelers trail and sway.
# One piece per bug (the LEFT legs); the right side is the same piece mirrored, so both
# sides always match. pv = the hip joints in the picture, at = where they attach on the
# left side of the body, rot = rest angle (+ = legs swept back, toward the top), s = size.
const LEGS := {
	"scout":   {"pv": Vector2(0.90, 0.10), "at": Vector2(0.24, 0.42), "rot": 0.15, "s": 0.46},
	"drifter": {"pv": Vector2(0.92, 0.30), "at": Vector2(0.18, 0.44), "rot": 0.10, "s": 0.50},
	"spitter": {"pv": Vector2(0.95, 0.50), "at": Vector2(0.20, 0.48), "rot": -0.20, "s": 0.44},
	"diver":   {"pv": Vector2(0.95, 0.50), "at": Vector2(0.30, 0.48), "rot": -0.10, "s": 0.40},
}
const FEELERS := {"pv": Vector2(0.5, 0.97), "at": Vector2(0.5, 0.92), "s": 0.42}   # the V's vertex sits on the head
static var _exists := {}

static func _has(name: String) -> bool:
	if not _exists.has(name):
		_exists[name] = ResourceLoader.exists("res://enemies/parts/%s.png" % name)
	return _exists[name]

static func _t(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load("res://enemies/parts/%s.png" % name)
	return _tex[name]

# A colour every piece of the bug is drawn in (battle sets it for a frozen or burning bug,
# dev209: the effect must show ON the bug), white = as painted.
static var tint := Color.WHITE
# c2b (COMBAT-PLAN Pass 2, boss phases): 0..1, set by the fight only while it draws a boss past a health mark, back to 0
# right after. Each boss holds her EXISTING pieces differently and stays so: arms, claws, shields, plates and rings held
# open by a share of the pose she already takes when she opens (never past it). No new picture, nothing redrawn.
static var posture := 0.0
const POSTURE_OPEN := 0.6   # the share of her own "open" pose she holds at posture 1

static func _draw_tex(c: CanvasItem, tex: Texture2D, pos: Vector2, scale: float, rot: float, pivot: Vector2, flip_x: bool = false, alpha: float = 1.0, pre: Transform2D = Transform2D.IDENTITY, bright: float = 1.0) -> void:
	# pivot is 0..1 inside the texture; the texture is placed so pivot sits at pos. `pre` is an
	# extra world-space transform applied over the part (the whole-bug stretch, dev153).
	var sz := tex.get_size() * scale
	if pre == Transform2D.IDENTITY:
		c.draw_set_transform(pos, rot, Vector2(-1.0 if flip_x else 1.0, 1.0))
	else:
		c.draw_set_transform_matrix(pre * Transform2D(rot, Vector2(-1.0 if flip_x else 1.0, 1.0), 0.0, pos))
	c.draw_texture_rect(tex, Rect2(-Vector2(pivot.x * sz.x, pivot.y * sz.y), sz), false, Color(bright * tint.r, bright * tint.g, bright * tint.b, alpha))   # bright > 1 = the hit flash
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# fold: 0 = wings open and flapping, 1 = folded flat (diving, hatching). Values in
# between blend smoothly, so wings fold and unfold instead of snapping.
# alpha fades the whole bug (entering at the top, hatching). Never set the node's
# modulate inside _draw for this: it applies to everything the node draws.
# stretch (dev153): the whole bug is stretched by `stretch` along the world direction
# `stretch_ang` (its motion) and squeezed across it, around its centre: darting and diving
# bugs lengthen into their motion like a drawn animation would.
static func draw_bug(c: CanvasItem, kind: String, pos: Vector2, size: float, t: float, phase: float, tilt: float = 0.0, fold: float = 0.0, speed_mult: float = 1.0, alpha: float = 1.0, stretch: float = 0.0, stretch_ang: float = 0.0, bright: float = 1.0, sac: float = -1.0) -> void:
	var p: Dictionary = PARTS[kind]
	var parts := _has(kind + "_body_clean") and LEGS.has(kind)
	var pre := Transform2D.IDENTITY
	if stretch > 0.001:
		pre = Transform2D(0.0, pos) * Transform2D(stretch_ang, Vector2.ZERO) * Transform2D(0.0, Vector2(1.0 + stretch, 1.0 - stretch * 0.5), 0.0, Vector2.ZERO) * Transform2D(-stretch_ang, Vector2.ZERO) * Transform2D(0.0, -pos)
	var body: Texture2D = _t(kind + "_body")
	var wing: Texture2D = _t(kind + "_wing")
	var s: float = size / 220.0
	var bsz := body.get_size() * s
	var k: float = smoothstep(0.0, 1.0, fold)
	var ws: float = s * float(p.wing_scale) * lerpf(1.0, 0.3, k)
	var hl: Vector2 = Vector2(float(p.hinge_l.x) - 0.5, float(p.hinge_l.y) - 0.5) * bsz
	var hr: Vector2 = Vector2(float(p.hinge_r.x) - 0.5, float(p.hinge_r.y) - 0.5) * bsz
	# wings behind the body; the painted wing points right with its root at the left end
	c.draw_set_transform(pos, tilt, Vector2.ONE)
	var ca := cos(tilt)
	var sa := sin(tilt)
	var hl_w := pos + Vector2(hl.x * ca - hl.y * sa, hl.x * sa + hl.y * ca)
	var hr_w := pos + Vector2(hr.x * ca - hr.y * sa, hr.x * sa + hr.y * ca)
	# Insect wings beat faster than a screen can show, so each wing is drawn at three
	# moments inside one frame (motion blur): a translucent fan, not a jittery flap.
	for i in WING_BLUR.size():
		var ts: float = t - float(i) * 0.006
		var flap: float = lerpf(float(p.rest) + float(p.amp) * sin(ts * float(p.flap) * speed_mult + phase), 0.9, k)
		var wa: float = alpha * lerpf(WING_BLUR[i], 1.0 if i == 0 else 0.0, k)   # folded wings are still: one solid copy
		if wa < 0.01:
			continue
		_draw_tex(c, wing, hr_w, ws, tilt - flap, Vector2(0.02, 0.5), false, wa, pre)
		_draw_tex(c, wing, hl_w, ws, tilt + flap, Vector2(0.02, 0.5), true, wa, pre)
	if not parts:
		_draw_tex(c, body, pos, s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
		return
	# legs behind the body, paddling (each side half a beat apart); folded bugs tuck them in
	var spec: Dictionary = LEGS[kind]
	var legs_tex: Texture2D = _t(kind + "_legs_l")
	var paddle_amp := 0.13 * (1.0 - k)
	for side in ["l", "r"]:
		var sg: float = -1.0 if side == "l" else 1.0
		var at_rel := Vector2(spec.at) - Vector2(0.5, 0.5)
		if side == "r":
			at_rel.x = -at_rel.x
		var at_w: Vector2 = pos + (at_rel * bsz).rotated(tilt)
		var paddle: float = sin(t * 9.0 * speed_mult + phase + (0.0 if side == "l" else PI)) * paddle_amp
		var tuck: float = 0.5 * k   # fold: legs pulled in under the body
		# the left piece as painted; the right side is the same piece mirrored (rot mirrored too)
		_draw_tex(c, legs_tex, at_w, s * float(spec.s), tilt + sg * -(float(spec.rot) + paddle + tuck), spec.pv, side == "r", alpha, pre, bright)
	# the clean body, drawn the same size as the old body picture
	var clean: Texture2D = _t(kind + "_body_clean")
	var cs: float = s * body.get_height() / maxf(clean.get_height(), 1.0)
	_draw_tex(c, clean, pos, cs, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
	# the Spitter's sac: full before a spit, empty right after (sac 0..1), over the body
	if kind == "spitter" and sac >= 0.0 and _has("spitter_sac_full"):
		var sac_at: Vector2 = pos + ((Vector2(p.sac) - Vector2(0.5, 0.5)) * bsz).rotated(tilt)
		var ss: float = s * 0.38
		_draw_tex(c, _t("spitter_sac_empty"), sac_at, ss, tilt, Vector2(0.5, 0.5), false, alpha * (1.0 - sac), pre, bright)
		_draw_tex(c, _t("spitter_sac_full"), sac_at, ss * (0.9 + 0.15 * sac), tilt, Vector2(0.5, 0.5), false, alpha * sac, pre, bright)
	# feelers in front, from the head, trailing the turn and swaying
	var f_at: Vector2 = pos + ((Vector2(FEELERS.at) - Vector2(0.5, 0.5)) * bsz).rotated(tilt)
	var sway: float = sin(t * 2.6 + phase) * 0.06 - tilt * 0.35
	_draw_tex(c, _t(kind + "_feelers"), f_at, s * float(FEELERS.s), tilt + PI + sway, FEELERS.pv, false, alpha, pre, bright)

# World position of a named anchor on the body art ("muzzle", "sac"), for a bug
# drawn by draw_bug with the same size and tilt. Falls back to the body centre.
static func anchor(kind: String, name: String, pos: Vector2, size: float, tilt: float = 0.0) -> Vector2:
	var p: Dictionary = PARTS[kind]
	if not p.has(name):
		return pos
	var bsz := _t(kind + "_body").get_size() * (size / 220.0)
	var a: Vector2 = p[name]
	return pos + (Vector2(a.x - 0.5, a.y - 0.5) * bsz).rotated(tilt)

static func draw_hive_mother(c: CanvasItem, pos: Vector2, size: float, t: float, lay: float, cracked: bool = false) -> void:
	# lay: seconds left in the lay cycle (0 = not laying). Sacs swell as it starts,
	# burst, then show deflated until the cycle ends.
	var p: Dictionary = PARTS["hive_mother"]
	var body: Texture2D = _t("hive_body")
	var wing: Texture2D = _t("hive_wing")
	var s: float = size / 300.0
	var bsz := body.get_size() * s
	var flap: float = float(p.rest) + float(p.amp) * sin(t * float(p.flap))
	var hl := pos + Vector2(float(p.hinge_l.x) - 0.5, float(p.hinge_l.y) - 0.5) * bsz
	var hr := pos + Vector2(float(p.hinge_r.x) - 0.5, float(p.hinge_r.y) - 0.5) * bsz
	_draw_tex(c, wing, hr, s * float(p.wing_scale), -flap, Vector2(0.02, 0.5), false)
	_draw_tex(c, wing, hl, s * float(p.wing_scale), flap, Vector2(0.02, 0.5), true)
	# claws reach forward from under the head and sway, hinged at their elbows
	var sway := sin(t * 1.7) * 0.10
	_draw_tex(c, _t("hive_claw_l"), pos + Vector2(-0.28, 0.30) * bsz, s * 0.75, 0.15 + sway + 0.3 * posture, Vector2(0.80, 0.12))   # (c2b: posture = the claws held wide)
	_draw_tex(c, _t("hive_claw_r"), pos + Vector2(0.28, 0.30) * bsz, s * 0.75, -0.15 - sway - 0.3 * posture, Vector2(0.20, 0.12))
	_draw_tex(c, body, pos, s, 0.0, Vector2(0.5, 0.5))
	# egg sacs on her back (top): breathe, swell before the burst, deflated after
	# Full and empty sacs cross-fade around the burst, and the size eases between
	# phases, so nothing pops.
	var sac_scale: float = 1.0 + 0.04 * sin(t * 2.2)
	var empty_a := 0.0
	if lay > 0.0:
		if lay > 2.2:
			sac_scale = 1.0 + 0.35 * smoothstep(3.0, 2.2, lay)
		elif lay > 1.8:
			sac_scale = 1.35
		else:
			sac_scale = lerpf(1.35, 0.85, smoothstep(1.8, 1.5, lay)) + 0.15 * smoothstep(1.2, 0.0, lay)
		empty_a = smoothstep(2.0, 1.6, lay) * smoothstep(0.0, 0.3, lay)
	var sac_pos := pos + Vector2(0.0, -0.24) * bsz
	if empty_a < 1.0:
		_draw_tex(c, _t("hive_sacs_full"), sac_pos, s * 0.66 * sac_scale, 0.0, Vector2(0.5, 0.80), false, 1.0 - empty_a)
	if empty_a > 0.0:
		_draw_tex(c, _t("hive_sacs_empty"), sac_pos, s * 0.66 * sac_scale, 0.0, Vector2(0.5, 0.80), false, empty_a)
	if lay > 1.8 and lay < 2.2:
		# the burst: purple splash around the sacs
		var k := (2.2 - lay) / 0.4
		var centre := pos + Vector2(0.0, -0.40) * bsz
		for i in 8:
			var a := TAU * float(i) / 8.0 + k
			c.draw_line(centre, centre + Vector2(cos(a), sin(a)) * (20.0 + 50.0 * k) * s, Color(0.8, 0.5, 1.0, (1.0 - k) * 0.8), 3.0 * s, true)
		Backdrop.dot(c, centre, (14.0 + 30.0 * k) * s, Color(0.7, 0.4, 1.0, (1.0 - k) * 0.35))
	if cracked:
		# phase 2: cracks and sparks on the armour
		for i in 4:
			var a := t * 3.0 + i * 1.6
			Backdrop.dot(c, pos + Vector2(cos(a) * 0.3, sin(a * 1.3) * 0.2) * bsz, 2.0 * s, Color(1.0, 0.6, 0.3, 0.6))

# THE THORNWING (the Hive's mini-boss, 2026-12-02) in Luna's own pieces (tools/cut_thornwing.gd -> enemies/parts/
# thornwing_body, _glow, _claw_l, _claw_r, _wing, _chunk_0..5): a long gold lance of a body, tail up and head
# DOWN like every bug, two pairs of see-through wings beating behind it, two claws at the head. Each piece sits
# where she painted it on her 1024 canvas (THORN_CROP = its crop there, in her pixels; THORN_O = the point drawn
# at `pos`). rear 0..1: it rears back before an attack (the body lifts and swells a little, the claws spread,
# the wings beat harder, the venom light along its back and at its tip burns up). `size` is the fight's own
# (def.size x 1.35); the body is THORN_BODY_H x THORN_K x size tall. Until the pieces exist: the stand-in below.
const THORN_K := 0.85
const THORN_BODY_H := 1.4
const THORN_O := Vector2(512.0, 510.0)
const THORN_CROP := {"body": Rect2(382, 36, 259, 952), "glow": Rect2(487, 89, 49, 902), "claw_l": Rect2(310, 556, 118, 408),
	"claw_r": Rect2(596, 556, 118, 408), "wing": Rect2(36, 94, 952, 323)}
const THORN_F := {"body": 0.5, "glow": 0.5, "claw_l": 0.5, "claw_r": 0.5, "wing": 0.1625}   # the cut picture's size / her pixels
const THORN_SHOULDER := Vector2(84.0, 140.0)   # where the right claw's shoulder knob is drawn, from THORN_O (mirrored for the left), her pixels
const THORN_KNOB := Vector2(93.0, 145.0)       # where that knob is on her claw picture, from THORN_O
const THORN_HINGE := Vector2(44.0, 58.0)       # the right wings' hinge from THORN_O
const THORN_WING_HINGE := Vector2(50.0, 182.0) # the hinge on her wing picture
const THORN_WING_K := 0.325                    # her wing picture is painted ~3x the body's scale
const THORN_WING_REST := -1.0                  # the right wings point up and out (the left mirrored)
const THORN_TIP_Y := 985.0                     # the tip of its head in her pixels (where the spines and the mist leave it)

static func _thorn_s(size: float) -> float:   # screen pixels per her pixel
	return size * THORN_K * THORN_BODY_H / float(THORN_CROP.body.size.y)

# a piece of her canvas drawn in place: pivot (her pixels) at `at`, turned by rot, scaled by sc (x, y)
static func _thorn_piece(c: CanvasItem, n: String, at: Vector2, s: float, pivot_src: Vector2, rot: float, sc: Vector2, col: Color) -> void:
	var tex: Texture2D = _t("thornwing_" + n)
	var cr: Rect2 = THORN_CROP[n]
	c.draw_set_transform(at, rot, sc)
	c.draw_texture_rect(tex, Rect2((cr.position - pivot_src) * s, cr.size * s), false, col)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_thornwing(c: CanvasItem, pos: Vector2, size: float, t: float, phase: float = 0.0, rear: float = 0.0, alpha: float = 1.0, bright: float = 1.0, wall: bool = false, lit: bool = false) -> void:
	if not _has("thornwing_body"):
		_draw_thornwing_stand_in(c, pos, size, t, phase, rear, alpha, bright, wall)
		return
	var k: float = smoothstep(0.0, 1.0, rear)
	var s: float = _thorn_s(size) * (1.0 + 0.05 * k)
	var at: Vector2 = pos + Vector2(0.0, -10.0 * k)   # it draws itself up
	var col := Color(bright * tint.r, bright * tint.g, bright * tint.b, alpha)
	var venom := Color(0.55, 1.0, 0.35)
	if k > 0.01 and not lit:   # a haze of venom round it while it rears (wider for the wall). (shots2: `lit` = the fight shows Luna s gathering glow at the tip instead, battle.gd _thorn_draw; these flat discs are the fallback)
		Backdrop.dot(c, at + Vector2(0.0, 200.0 * s), 520.0 * s * (0.5 + (0.35 if wall else 0.15) * k), Color(venom, 0.16 * k * alpha))
	# the wings: fore and hind wing on their chain, beating round the hinge; each beat folds them a little
	# across (the squash), faster and wider while it rears
	var beat: float = t * (10.0 + 6.0 * k) + phase
	var flap: float = 0.20 * sin(beat) * (1.0 + 0.5 * k)
	var fold: float = 0.78 + 0.22 * absf(cos(beat))
	var wcol := Color(col.r, col.g, col.b, alpha * 0.92)
	var ws: float = s * THORN_WING_K
	_thorn_piece(c, "wing", at + THORN_HINGE * s, ws, THORN_WING_HINGE, THORN_WING_REST + flap, Vector2(1.0, fold), wcol)
	_thorn_piece(c, "wing", at + Vector2(-THORN_HINGE.x, THORN_HINGE.y) * s, ws, THORN_WING_HINGE, -THORN_WING_REST - flap, Vector2(-1.0, fold), wcol)
	# the claws hang at its head, hinged at the shoulder: a slow sway, spread wide as it rears (and back in
	# as the attack leaves it)
	var sway: float = sin(t * 1.9 + phase) * 0.07
	var spread: float = maxf(0.55 * k, 0.55 * POSTURE_OPEN * posture)   # (c2b: posture = the claws held part-spread, never past its own rear)
	_thorn_piece(c, "claw_r", at + THORN_SHOULDER * s, s, THORN_O + THORN_KNOB, -(sway + spread), Vector2.ONE, col)
	_thorn_piece(c, "claw_l", at + Vector2(-THORN_SHOULDER.x, THORN_SHOULDER.y) * s, s, THORN_O + Vector2(-THORN_KNOB.x, THORN_KNOB.y), sway + spread, Vector2.ONE, col)
	# the body, then the venom light along its back and at its tip (its charge): a slow breath, burning up as it rears
	_thorn_piece(c, "body", at, s, THORN_O, 0.0, Vector2.ONE, col)
	var glow_a: float = (0.45 + 0.15 * sin(t * 3.0 + phase) + 0.55 * k) * alpha
	var gb: float = 1.0 + 0.6 * k
	_thorn_piece(c, "glow", at, s, THORN_O, 0.0, Vector2.ONE, Color(gb, gb, gb, minf(glow_a, 1.0)))
	var tip: Vector2 = at + Vector2(0.0, (THORN_TIP_Y - THORN_O.y) * s)
	var pulse: float = 0.5 + 0.5 * sin(t * 18.0)
	var kt: float = 0.0 if lit else k
	Backdrop.dot(c, tip, 4.0 + 12.0 * kt, Color(venom, (0.25 + 0.45 * kt) * alpha))
	if kt > 0.05:
		Backdrop.dot(c, tip, 4.0 + 5.0 * kt * pulse, Color(0.9, 1.0, 0.8, 0.8 * kt * alpha))

# the big pieces that fly off when it dies as a planet's boss (battle.gd _boss_pieces): both wings, both claws
# (her six chunks, thornwing_chunk_0..5, fly from every kill: battle.gd _spawn_shards);
# thornwing_piece_scale = screen pixels per pixel of those pictures
static func thornwing_pieces() -> Array:
	if not _has("thornwing_body"):
		return [_t("diver_wing"), _t("diver_wing"), _t("hive_claw_l"), _t("hive_claw_r")]
	return [_t("thornwing_wing"), _t("thornwing_wing"), _t("thornwing_claw_l"), _t("thornwing_claw_r")]

static func thornwing_piece_scale(size: float) -> float:
	if not _has("thornwing_body"):
		return size * THORN_K / 220.0
	return _thorn_s(size) / float(THORN_F.body)

# the stand-in (before her pieces): the Diver's body, legs, feelers and wings, bigger, and the Hive Mother's claws
static func _draw_thornwing_stand_in(c: CanvasItem, pos: Vector2, size: float, t: float, phase: float = 0.0, rear: float = 0.0, alpha: float = 1.0, bright: float = 1.0, wall: bool = false) -> void:
	var sz: float = size * THORN_K
	var k: float = smoothstep(0.0, 1.0, rear)
	var at: Vector2 = pos + Vector2(0.0, -10.0 * k)   # it draws itself up
	var s: float = sz / 220.0
	var bsz: Vector2 = _t("diver_body").get_size() * s
	var venom := Color(0.55, 1.0, 0.35)
	if k > 0.01:   # a haze of venom round it while it rears (wider for the wall)
		Backdrop.dot(c, at, bsz.y * (0.55 + (0.35 if wall else 0.15) * k), Color(venom, 0.16 * k * alpha))
	draw_bug(c, "diver", at, sz, t, phase, 0.0, 0.0, 0.45, alpha, 0.0, 0.0, bright)
	# the Hive Mother's claws at its shoulders, swaying; they spread wide as it rears
	var sway: float = sin(t * 1.9 + phase) * 0.08
	var cs: float = bsz.y * 0.5 / 200.0
	var spread: float = 0.95 * k
	_draw_tex(c, _t("hive_claw_l"), at + Vector2(-0.34 * bsz.x, 0.16 * bsz.y), cs, 0.25 + sway + spread, Vector2(0.80, 0.12), false, alpha, Transform2D.IDENTITY, bright)
	_draw_tex(c, _t("hive_claw_r"), at + Vector2(0.34 * bsz.x, 0.16 * bsz.y), cs, -0.25 - sway - spread, Vector2(0.20, 0.12), false, alpha, Transform2D.IDENTITY, bright)
	# venom light gathering at its tip (where the spines and the mist leave it)
	var tip: Vector2 = at + Vector2(0.0, bsz.y * 0.47)
	var pulse: float = 0.5 + 0.5 * sin(t * 18.0)
	Backdrop.dot(c, tip, 6.0 * s * 2.2 + 14.0 * k, Color(venom, (0.25 + 0.45 * k) * alpha))
	if k > 0.05:
		Backdrop.dot(c, tip, 5.0 + 6.0 * k * pulse, Color(0.9, 1.0, 0.8, 0.8 * k * alpha))

# where the Thornwing's shots leave it: the tip of its body (as drawn by draw_thornwing)
static func thornwing_tip(pos: Vector2, size: float, rear: float = 0.0) -> Vector2:
	if _has("thornwing_body"):
		var k: float = smoothstep(0.0, 1.0, rear)
		return pos + Vector2(0.0, -10.0 * k + (THORN_TIP_Y - THORN_O.y) * _thorn_s(size) * (1.0 + 0.05 * k))
	var bh: float = _t("diver_body").get_size().y * size * THORN_K / 220.0
	return pos + Vector2(0.0, -10.0 * smoothstep(0.0, 1.0, rear) + bh * 0.47)

# ---- the SCRAP BELT machines (Luna's family, dev198; tools/cut_scrap.gd): a body and moving
# pieces placed by shares of the WHOLE picture's box (anchors measured on <id>_whole), every
# piece at the whole's scale. Rotors spin, panels sway, the Rivet Gun's pod fills and empties
# (sac), the Dart's flame flickers, the Wrecker lowers its claw arm (ext), the Queen's arms
# swing and her hold opens to release Mites (lay). Front points DOWN like the bugs.
const MACHINES := {
	"mite":    {"whole": Vector2(256, 205), "rotors": [Vector2(0.13, 0.46), Vector2(0.87, 0.46)], "muzzle": Vector2(0.5, 0.95)},
	"hulk":    {"whole": Vector2(256, 246), "panels": [Vector2(0.22, 0.36), Vector2(0.78, 0.36)]},
	"rivet":   {"whole": Vector2(190, 256), "pod": Vector2(0.5, 0.17), "muzzle": Vector2(0.5, 0.96)},
	"dart":    {"whole": Vector2(63, 256), "flame": Vector2(0.5, 0.06)},
	"bolt":    {"whole": Vector2(128, 125)},
	"wrecker": {"whole": Vector2(288, 400), "rotors": [Vector2(0.27, 0.16), Vector2(0.73, 0.16)], "arm": Vector2(0.5, 0.60), "claw": Vector2(0.5, 0.88)},
	"queen":   {"whole": Vector2(480, 479), "arms": [Vector2(0.31, 0.44), Vector2(0.69, 0.44)], "hold": Vector2(0.5, 0.19), "muzzle": Vector2(0.5, 0.92)},
	# THE MAGMA WORLD family (Luna, 2026-11-10; tools/cut_magma.gd prints the anchors): rock and lava.
	# "dir" = the folder under enemies/. The Smelter is its whole picture with the open mouth laid over.
	"cinder":   {"dir": "magma", "whole": Vector2(256, 165), "wings": [Vector2(0.25, 0.5), Vector2(0.75, 0.5)], "muzzle": Vector2(0.5, 0.9)},
	"crust":    {"dir": "magma", "whole": Vector2(256, 253), "plates": [Vector2(0.252, 0.517), Vector2(0.746, 0.517)]},
	"spitfire": {"dir": "magma", "whole": Vector2(223, 256), "pod": Vector2(0.5, 0.248), "muzzle": Vector2(0.5, 0.95)},
	"comet":    {"dir": "magma", "whole": Vector2(86, 256), "flame": Vector2(0.5, 0.08)},
	"coal":     {"dir": "magma", "whole": Vector2(126, 128)},
	"smelter":  {"dir": "magma", "whole": Vector2(400, 374), "mouth": Vector2(0.52, 0.81), "muzzle": Vector2(0.52, 0.9)},
	"caldera":  {"dir": "magma", "whole": Vector2(480, 419), "arms": [Vector2(0.19, 0.2), Vector2(0.81, 0.2)], "hold": Vector2(0.49, 0.30), "muzzle": Vector2(0.5, 0.92)},
	# THE CRYSTAL WORLD family (Luna, 2026-11-26; tools/cut_crystal.gd prints the anchors): violet crystal,
	# a pink heart. The Sliver's fins are hinged at the body ("fins" = the two hinges); the Geode's shell
	# halves lie over its heart; the Lancer's bud ("pod") opens before it fires; the Dagger's trail starts
	# at its tail ("flame"); the Refractor's ring of six plates turns round its core ("hold"); the Monolith
	# Queen's blade arms hang beside her ("arms" = their top ends), her core is "hold".
	"sliver":    {"dir": "crystal", "whole": Vector2(236, 256), "fins": [Vector2(0.338, 0.46), Vector2(0.662, 0.46)], "muzzle": Vector2(0.5, 0.95)},
	"geode":     {"dir": "crystal", "whole": Vector2(229, 256), "plates": [Vector2(0.248, 0.5), Vector2(0.759, 0.5)]},
	"lancer":    {"dir": "crystal", "whole": Vector2(205, 256), "pod": Vector2(0.502, 0.21), "muzzle": Vector2(0.5, 0.97)},
	"spike":     {"dir": "crystal", "whole": Vector2(105, 256), "flame": Vector2(0.5, 0.13)},
	"shardling": {"dir": "crystal", "whole": Vector2(119, 128)},
	"refractor": {"dir": "crystal", "whole": Vector2(400, 332), "hold": Vector2(0.5, 0.5), "muzzle": Vector2(0.5, 0.82)},
	"monolith":  {"dir": "crystal", "whole": Vector2(409, 480), "arms": [Vector2(0.127, 0.39), Vector2(0.873, 0.39)], "hold": Vector2(0.5, 0.31), "muzzle": Vector2(0.5, 0.95)},
	# THE PLASMA STORM family (Luna, 2026-11-26; tools/cut_plasma.gd prints the anchors): dark blue
	# storm-glass, yellow-white lightning. The Spark Mote's fins are hinged at the ball ("fins"); the
	# Nimbus's shell halves lie over its three beads ("plates"); the Arc Caster's charge sac ("pod")
	# swells before it throws; the Flash's trail starts at its tail ("flame"); the Tempest's six plates
	# ("plate" = the top one's centre) turn round its eye ("hold"); the Stormheart's arms hang from
	# their shoulders ("arms"), its cage is "hold".
	"mote":       {"dir": "plasma", "whole": Vector2(256, 164), "fins": [Vector2(0.201, 0.476), Vector2(0.799, 0.476)], "muzzle": Vector2(0.5, 0.95)},
	"nimbus":     {"dir": "plasma", "whole": Vector2(256, 254), "plates": [Vector2(0.25, 0.5), Vector2(0.75, 0.5)]},
	"arcer":      {"dir": "plasma", "whole": Vector2(150, 256), "pod": Vector2(0.503, 0.229), "muzzle": Vector2(0.5, 0.97)},
	"flash":      {"dir": "plasma", "whole": Vector2(79, 256), "flame": Vector2(0.72, 0.13)},
	"static":     {"dir": "plasma", "whole": Vector2(128, 125)},
	"tempest":    {"dir": "plasma", "whole": Vector2(376, 400), "hold": Vector2(0.499, 0.499), "plate": Vector2(0.483, 0.109), "muzzle": Vector2(0.5, 0.8)},
	"stormheart": {"dir": "plasma", "whole": Vector2(480, 477), "arms": [Vector2(0.092, 0.399), Vector2(0.909, 0.399)], "hold": Vector2(0.499, 0.443), "muzzle": Vector2(0.5, 0.95)},
	# THE SENTINEL WORLD family (Luna, 2026-11-26; tools/cut_sentinel.gd prints the anchors): white armour,
	# matt black joints, one red eye. MACHINES, so nothing beats: the Probe's wings are held swept like a
	# jet's ("fins" = their joints), banking with its turns and folding back when it darts; the Bulwark's
	# armour plates ("plates") slide apart and close; the Gunner's power cell ("pod") lights before it
	# fires; the Lancet's jet starts at its tail ("flame"). The Overseer's two forearms swing from their
	# elbows ("arms" = the elbows; the upper tubes are on its body); the Sentinel's ring of plates turns
	# on its track ("ring" = its centre) and its two shields swing from the hinges under its shoulders
	# ("arms" = the hinges, "shoulders" = the fixed blocks). "hold" = the bay in the nose / the dome, where the open picture is laid over. Both body
	# pictures are cut on the whole picture's box (see cut_sentinel.gd), so "whole" is their size too.
	"probe":    {"dir": "sentinel", "whole": Vector2(256, 211), "fins": [Vector2(0.311, 0.471), Vector2(0.689, 0.471)], "muzzle": Vector2(0.5, 0.95)},
	"bulwark":  {"dir": "sentinel", "whole": Vector2(250, 256), "plates": [Vector2(0.266, 0.431), Vector2(0.739, 0.431)]},
	"gunner":   {"dir": "sentinel", "whole": Vector2(156, 256), "pod": Vector2(0.498, 0.149), "muzzle": Vector2(0.5, 0.98)},
	"lancet":   {"dir": "sentinel", "whole": Vector2(75, 256), "flame": Vector2(0.5, 0.25)},
	"nanite":   {"dir": "sentinel", "whole": Vector2(117, 128)},
	"overseer": {"dir": "sentinel", "whole": Vector2(359, 400), "arms": [Vector2(0.201, 0.854), Vector2(0.799, 0.854)], "hold": Vector2(0.501, 0.874), "muzzle": Vector2(0.5, 0.97)},
	"prime":    {"dir": "sentinel", "whole": Vector2(471, 480), "arms": [Vector2(0.072, 0.595), Vector2(0.929, 0.595)], "shoulders": [Vector2(0.103, 0.515), Vector2(0.897, 0.510)], "ring": Vector2(0.501, 0.433), "hold": Vector2(0.501, 0.5), "muzzle": Vector2(0.5, 0.9)},
}
static var _mex := {}

static func is_machine(kind: String) -> bool:
	return MACHINES.has(kind)

# the folder a piece lives in: by the creature its name starts with (scrap unless it says otherwise)
static func _mdir(name: String) -> String:
	var kind := name.get_slice("_", 0)
	return String(MACHINES[kind].get("dir", "scrap")) if MACHINES.has(kind) else "scrap"

static func _mhas(name: String) -> bool:
	if not _mex.has(name):
		_mex[name] = ResourceLoader.exists("res://enemies/%s/%s.png" % [_mdir(name), name])
	return _mex[name]

static var _mtex := {}   # a machine piece by its name (the folder used to be worked out from the name on every call)

static func _m(name: String) -> Texture2D:
	var got: Variant = _mtex.get(name)
	if got != null:
		return got
	var key := _mdir(name) + "/" + name
	if not _tex.has(key):
		_tex[key] = load("res://enemies/%s/%s.png" % [_mdir(name), name])
	_mtex[name] = _tex[key]
	return _tex[key]

# a point on the whole picture (0..1) -> world, for a machine drawn at `size` with `tilt`
static func machine_anchor(kind: String, name: String, pos: Vector2, size: float, tilt: float = 0.0) -> Vector2:
	var spec: Dictionary = MACHINES[kind]
	if not spec.has(name):
		return pos
	var s: float = size / 220.0
	var a: Vector2 = spec[name]
	return pos + ((a - Vector2(0.5, 0.5)) * Vector2(spec.whole) * s).rotated(tilt)

# The Spark Mote's two sparks (Luna's fin picture, its glowing blade only: the sliver of ball painted at
# its root is left out). Each circles the ball on its own tilted ellipse, one each way, turned along its
# path and flickering; `front` picks the half of the orbit drawn now (behind the body, or over it).
static func _mote_sparks(c: CanvasItem, pos: Vector2, s: float, t: float, phase: float, tilt: float, alpha: float, pre: Transform2D, front: bool) -> void:
	var ft: Texture2D = _m("mote_fin")
	var fsz := ft.get_size()
	var src := Rect2(0.0, 0.0, fsz.x * 0.7, fsz.y * 0.62)   # the blade: tip top left, root bottom right
	var dsz := src.size * s
	for i in 2:
		var dir: float = 1.0 if i == 0 else -1.0
		var th: float = dir * t * (5.6 if i == 0 else 4.4) + phase * (1.0 + float(i)) + float(i) * 2.1
		if (sin(th) > 0.0) != front:
			continue
		var etilt: float = tilt + (0.5 if i == 0 else -0.6)
		var rx: float = (104.0 if i == 0 else 118.0) * s
		var ry: float = (36.0 if i == 0 else 30.0) * s
		var p: Vector2 = pos + Vector2(cos(th) * rx, sin(th) * ry).rotated(etilt)
		var tg: Vector2 = (Vector2(-sin(th) * rx, cos(th) * ry) * dir).rotated(etilt)
		var fa: float = alpha * (0.78 + 0.22 * sin(t * (37.0 + 9.0 * float(i)) + phase * 3.0)) * (1.0 if front else 0.85)
		c.draw_set_transform_matrix(pre * Transform2D(tg.angle() - 3.6, p))   # the tip leads
		c.draw_texture_rect_region(ft, Rect2(-dsz * 0.5, dsz), src, Color(tint.r, tint.g, tint.b, fa))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# size = the machine's on-screen scale (like draw_bug: 220 picture px = `size`); sac = the
# Rivet pod 0 empty .. 1 full (-1 = none); ext = the Wrecker's arm reach 0..1; lay = the Queen's
# hold cycle (seconds left, 0 = closed), like the Hive Mother's
# The Sentinel s ring turns only once Luna s ring picture is whole (2026-11-26: five plates at its foot came
# cut short, and a chewed patch travelled round as it turned). Her corrected ring came 2026-11-27 (a true
# circle, every plate whole; the old one is art_src/sentinel/prime_ring_v2_ragged.webp): it turns now.
const PRIME_RING_TURN := true

# where a point of the whole picture (0..1) lands on screen: the rig turned by tilt about pos
# (a plain static helper; it was a lambda made on every call, night round 6)
static func _mat(pos: Vector2, a: Vector2, wsz: Vector2, tilt: float) -> Vector2:
	return pos + ((a - Vector2(0.5, 0.5)) * wsz).rotated(tilt)

static func draw_machine(c: CanvasItem, kind: String, pos: Vector2, size: float, t: float, phase: float, tilt: float = 0.0, alpha: float = 1.0, bright: float = 1.0, sac: float = -1.0, ext: float = 0.0, lay: float = 0.0, stretch: float = 0.0, stretch_ang: float = 0.0) -> void:
	var spec: Dictionary = MACHINES[kind]
	var s: float = size / 220.0
	var wsz: Vector2 = Vector2(spec.whole) * s
	var pre := Transform2D.IDENTITY
	if stretch > 0.001:
		pre = Transform2D(0.0, pos) * Transform2D(stretch_ang, Vector2.ZERO) * Transform2D(0.0, Vector2(1.0 + stretch, 1.0 - stretch * 0.5), 0.0, Vector2.ZERO) * Transform2D(-stretch_ang, Vector2.ZERO) * Transform2D(0.0, -pos)
	if kind == "overseer" and _mhas("overseer_body"):   # the great disc sways a touch as it floats (a machine: slow and even)
		tilt += sin(t * 0.9 + phase) * 0.02
	if not _mhas(kind + "_body"):
		# no pieces: the whole picture (the Junk Bolt tumbles)
		var spin: float = t * 2.4 + phase if (kind == "bolt" or kind == "coal" or kind == "shardling" or kind == "static" or kind == "nanite") else 0.0
		if kind == "smelter":   # the crab rocks a little on its claws
			spin = sin(t * 1.6 + phase) * 0.035
		if kind == "overseer":   # the great disc sways a touch as it floats (a machine: slow and even)
			spin = sin(t * 0.9 + phase) * 0.02
		_draw_tex(c, _m(kind + "_whole"), pos, s, tilt + spin, Vector2(0.5, 0.5), false, alpha, pre, bright)
		if kind == "overseer" or kind == "prime":
			# the bay in the Overseer's nose / the Sentinel's dome opens while it lets its brood out
			# (lay > 0): Luna's open picture fades in over the closed one, lit hard red inside
			var oname: String = "overseer_bay_open" if kind == "overseer" else "prime_core_open"
			var h_at: Vector2 = pos + ((Vector2(spec.hold) - Vector2(0.5, 0.5)) * wsz).rotated(tilt + spin)
			if lay > 0.0 and _mhas(oname):
				var zopen: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay)
				_draw_tex(c, _m(oname), h_at, s, tilt + spin, Vector2(0.5, 0.5), false, alpha * zopen, pre, 1.0)
				if zopen > 0.5:
					Backdrop.dot(c, h_at, (30.0 if kind == "prime" else 12.0) * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.16, 0.24, 0.2 * zopen * alpha))
		if kind == "smelter":
			# the furnace mouth: always a breathing glow; it gapes white-hot while it pours (lay > 0)
			var m_at: Vector2 = pos + ((Vector2(spec.mouth) - Vector2(0.5, 0.5)) * wsz).rotated(tilt + spin)
			var open: float = maxf(smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay) if lay > 0.0 else 0.0, 0.4 * posture)   # (c2b: posture = the furnace mouth held ajar)
			if open > 0.01 and _mhas("smelter_mouth_open"):
				_draw_tex(c, _m("smelter_mouth_open"), m_at, s * (0.36 + 0.1 * open), tilt + spin, Vector2(0.5, 0.5), false, alpha * open, pre, 1.0)
				Backdrop.dot(c, m_at, 26.0 * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.6, 0.2, 0.22 * open * alpha))
		return
	# pieces BEHIND the body
	match kind:
		"mite", "wrecker":
			# rotors: a blurred spin (three copies a few degrees apart), the Wrecker's are wheels
			var rt: Texture2D = _m(kind + "_rotor")
			for r in spec.rotors:
				for i in 3:
					var ang: float = t * (28.0 if kind == "mite" else 9.0) + phase + float(i) * 0.5
					_draw_tex(c, rt, _mat(pos, r, wsz, tilt), s, tilt + ang, Vector2(0.5, 0.5), false, alpha * (0.55 if i == 0 else 0.3), pre, bright)
		"hulk":
			# the two thruster panels, swaying a touch, slung at the sides; they swing OUT (ext 0..1) while the Hulk
			# rebuilds a Mite from a Junk Bolt (battle.gd ENEMY STYLES, REBUILD)
			var i := 0
			var sw: float = 0.0 if _mhas("hulk_hatch_open") else ext   # with Luna's open-bay picture the panels stay put
			for p in spec.panels:
				var tx: Texture2D = _m(kind + ("_panel_l" if i == 0 else "_panel_r"))
				var outw: float = -1.0 if i == 0 else 1.0
				var p_at: Vector2 = _mat(pos, p, wsz, tilt) + Vector2(outw * sw * 0.1 * wsz.x, 0.0).rotated(tilt)
				_draw_tex(c, tx, p_at, s, tilt + sin(t * 2.0 + phase + float(i) * PI) * 0.05 * (1.0 - sw) - outw * sw * 0.55, Vector2(0.5, 0.42), false, alpha, pre, bright)
				i += 1
		"dart", "comet":
			# the tail flame: flickers and stretches with the engine
			var fl: Texture2D = _m(kind + "_flame")
			var k: float = 0.85 + 0.25 * absf(sin(t * 23.0 + phase)) + 0.3 * stretch
			c.draw_set_transform_matrix(pre * Transform2D(tilt, Vector2(1.0, k), 0.0, _mat(pos, spec.flame, wsz, tilt)))
			var fs := fl.get_size() * s * (0.7 if kind == "comet" else 1.0)
			c.draw_texture_rect(fl, Rect2(-fs.x * 0.5, -fs.y * 0.86, fs.x, fs.y), false, Color(1, 1, 1, alpha * 0.95))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"spike":
			# the Dagger's trail of light streams up behind its tail: faint while it hangs, long and
			# bright when it falls (stretch)
			if _mhas("spike_trail"):
				var tr: Texture2D = _m("spike_trail")
				var tk: float = 0.6 + 0.08 * sin(t * 17.0 + phase) + 1.2 * stretch
				c.draw_set_transform_matrix(pre * Transform2D(tilt, Vector2(1.0, tk), 0.0, _mat(pos, spec.flame, wsz, tilt)))
				var ts := tr.get_size() * s
				c.draw_texture_rect(tr, Rect2(-ts.x * 0.5, -ts.y * 0.9, ts.x, ts.y), false, Color(1, 1, 1, alpha * clampf(0.5 + 2.0 * stretch, 0.0, 0.95)))
				c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"flash":
			# the Flash's lightning trail streams up behind its tail and flickers: short while it hangs,
			# long and bright when it strikes (stretch). Luna painted it large: drawn at a third. (Her redo of 2026-11-26: its foot is in the middle of the picture.)
			if _mhas("flash_trail"):
				var ftr: Texture2D = _m("flash_trail")
				var fk: float = 0.3 * (1.0 + 0.12 * sin(t * 23.0 + phase) + 1.6 * stretch)
				c.draw_set_transform_matrix(pre * Transform2D(tilt, Vector2(0.3, fk), 0.0, _mat(pos, spec.flame, wsz, tilt)))
				var fts := ftr.get_size() * s
				c.draw_texture_rect(ftr, Rect2(-fts.x * 0.46, -fts.y * 0.97, fts.x, fts.y), false, Color(1, 1, 1, alpha * clampf(0.6 + 0.25 * sin(t * 31.0 + phase * 2.0) + 2.0 * stretch, 0.0, 0.95)))
				c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"probe":
			# two swept wings held like a jet's (one picture, mirrored). A machine: they never beat. They
			# bank a little against its turn (both the same way), trim slowly, and fold back toward the
			# tail when it darts (stretch)
			var pwt: Texture2D = _m("probe_wing")
			var pbank: float = clampf(-tilt * 0.45, -0.22, 0.22) + sin(t * 1.3 + phase) * 0.02
			var pfold: float = clampf(stretch * 1.6, 0.0, 0.42)
			_draw_tex(c, pwt, _mat(pos, spec.fins[0], wsz, tilt), s, tilt + pbank + pfold, Vector2(0.94, 0.9), false, alpha, pre, bright)
			_draw_tex(c, pwt, _mat(pos, spec.fins[1], wsz, tilt), s, tilt + pbank - pfold, Vector2(0.94, 0.9), true, alpha, pre, bright)
		"lancet":
			# the Lancet's jet: a thin straight flame behind its tail, flickering, long when it dives
			# (stretch). Luna painted it far larger than the machine: drawn at a third of its length.
			var lfl: Texture2D = _m("lancet_flame")
			var lk: float = 0.3 * (1.0 + 0.14 * absf(sin(t * 23.0 + phase)) + 1.4 * stretch)
			c.draw_set_transform_matrix(pre * Transform2D(tilt, Vector2(0.8, lk), 0.0, _mat(pos, spec.flame, wsz, tilt)))
			var lfs := lfl.get_size() * s
			for _lp in 2:   # laid twice: the picture is mostly soft light, once reads too faint on the sky
				c.draw_texture_rect(lfl, Rect2(-lfs.x * 0.5, -lfs.y, lfs.x, lfs.y), false, Color(1, 1, 1, alpha * 0.95))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"mote":
			# its two sparks circle the ball like charges round an atom (Rudy 2026-11-26: fins that flap read
			# as a bug); here the one on the far side of its orbit, the near one is drawn over the body
			_mote_sparks(c, pos, s, t, phase, tilt, alpha, pre, false)
		"tempest":
			# six plates (one picture, six times) turn slowly round the hub like a storm seen from above;
			# they swing out while the eye is open
			var topen: float = maxf(smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay) if lay > 0.0 else 0.0, POSTURE_OPEN * posture)   # (c2b: posture = the plates held out)
			var pt: Texture2D = _m("tempest_plate")
			var poff: Vector2 = (Vector2(spec.plate) - Vector2(spec.hold)) * wsz * (1.0 + 0.16 * topen)
			var hub: Vector2 = _mat(pos, spec.hold, wsz, tilt)
			for pi in 6:
				var pa: float = tilt + t * 0.3 + phase + TAU * float(pi) / 6.0
				_draw_tex(c, pt, hub + poff.rotated(pa), s, pa, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"stormheart":
			# its two arms hang from their shoulders and sway; they swing wide while the cage is open
			var si := 0
			for a in spec.arms:
				var stx: Texture2D = _m("stormheart_arm_l" if si == 0 else "stormheart_arm_r")
				var ssw: float = sin(t * 1.1 + phase + float(si) * 1.7) * 0.07 + maxf(0.2 if lay > 1.8 else 0.0, 0.2 * POSTURE_OPEN * posture) * (1.0 if si == 0 else -1.0)   # (c2b: posture = the arms held wide)
				_draw_tex(c, stx, _mat(pos, a, wsz, tilt), s, tilt + ssw, Vector2(0.4 if si == 0 else 0.6, 0.08), false, alpha, pre, bright)
				si += 1
		"sliver":
			# two thin fins hinged at the body (one picture, mirrored): they tremble, and flick now and then
			var ft: Texture2D = _m("sliver_fin")
			var flick: float = sin(t * 11.0 + phase) * 0.12 + pow(maxf(sin(t * 3.3 + phase * 1.7), 0.0), 10.0) * 0.55
			_draw_tex(c, ft, _mat(pos, spec.fins[0], wsz, tilt), s, tilt + flick, Vector2(0.97, 0.45), false, alpha, pre, bright)
			_draw_tex(c, ft, _mat(pos, spec.fins[1], wsz, tilt), s, tilt - flick, Vector2(0.97, 0.45), true, alpha, pre, bright)
		"refractor":
			# the ring of six plates floats round the core and turns slowly; it spreads while the core is open
			var ropen: float = maxf(smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay) if lay > 0.0 else 0.0, POSTURE_OPEN * posture)   # (c2b: posture = the ring held spread)
			_draw_tex(c, _m("refractor_ring"), pos, s * (1.0 + 0.14 * ropen), tilt + t * 0.35 + phase, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"monolith":
			# her two blade arms float beside her and sway from their top ends; they open wide while her core is open
			var mi := 0
			for a in spec.arms:
				var mtx: Texture2D = _m("monolith_arm_l" if mi == 0 else "monolith_arm_r")
				var msw: float = sin(t * 1.0 + phase + float(mi) * 1.7) * 0.07 + maxf(0.22 if lay > 1.8 else 0.0, 0.22 * POSTURE_OPEN * posture) * (1.0 if mi == 0 else -1.0)   # (c2b)
				_draw_tex(c, mtx, _mat(pos, a, wsz, tilt), s, tilt + msw, Vector2(0.5, 0.06), false, alpha, pre, bright)
				mi += 1
		"cinder":
			# two wings of lava-glass hinged at the body, beating fast (one picture, mirrored)
			var wt: Texture2D = _m("cinder_wing")
			var beat: float = sin(t * 30.0 + phase) * 0.45
			_draw_tex(c, wt, _mat(pos, spec.wings[0], wsz, tilt), s, tilt + beat, Vector2(0.95, 0.5), false, alpha, pre, bright)
			_draw_tex(c, wt, _mat(pos, spec.wings[1], wsz, tilt), s, tilt - beat, Vector2(0.95, 0.5), true, alpha, pre, bright)
		"caldera":
			# her two arms of rock hang from the shoulders and swing; they open wide while she erupts
			var ci := 0
			for a in spec.arms:
				var ctx: Texture2D = _m("caldera_arm_l" if ci == 0 else "caldera_arm_r")
				var csw: float = sin(t * 1.1 + phase + float(ci) * 1.7) * 0.12 + maxf(0.3 if lay > 1.8 else 0.0, 0.3 * POSTURE_OPEN * posture) * (1.0 if ci == 0 else -1.0)   # (c2b)
				_draw_tex(c, ctx, _mat(pos, a, wsz, tilt), s, tilt + csw, Vector2(0.5, 0.06), false, alpha, pre, bright)
				ci += 1
		"queen":
			# the two claw arms hinged at the shoulders, swinging out and in
			var i := 0
			for a in spec.arms:
				var tx: Texture2D = _m("queen_arm_l" if i == 0 else "queen_arm_r")
				var swing: float = sin(t * 1.3 + phase + float(i) * 1.7) * 0.18 * (1.0 - ext) + (maxf(0.35 if lay > 1.8 else 0.0, 0.35 * POSTURE_OPEN * posture) - 0.3 * ext) * (1.0 if i == 0 else -1.0)   # (ext: they swing in while she pulls a Junk Bolt into her hold, battle.gd ENEMY STYLES)
				_draw_tex(c, tx, _mat(pos, a, wsz, tilt), s, tilt + (-0.35 if i == 0 else 0.35) + swing, Vector2(0.5, 0.06), false, alpha, pre, bright)
				i += 1
		"prime":
			# the Sentinel's two shields hang from the black hinges under its shoulder blocks ("arms" = the
			# hinges' axles). A machine: they swing a little, out and in together, slow and even, and part
			# while the dome is open. The shoulder blocks themselves are fixed (drawn over the body, below).
			var popen: float = maxf(smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay) if lay > 0.0 else 0.0, POSTURE_OPEN * posture)   # (c2b: posture = the shields held parted)
			var pi2 := 0
			for a in spec.arms:
				var ptx: Texture2D = _m("prime_shield_l" if pi2 == 0 else "prime_shield_r")
				var psw: float = sin(t * 0.8 + phase + float(pi2) * PI) * 0.06 + 0.2 * popen * (1.0 if pi2 == 0 else -1.0)
				_draw_tex(c, ptx, _mat(pos, a, wsz, tilt), s, tilt + psw, Vector2(0.449 if pi2 == 0 else 0.551, 0.071), false, alpha, pre, bright)
				pi2 += 1
	# the body
	_draw_tex(c, _m(kind + "_body"), pos, s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
	# the Hulk rebuilding a Mite (ext 0..1): Luna's whole Hulk with its front bay open and welding inside
	# (hulk_hatch_open, cut to the whole's size) fades in over the closed one (Rudy 2026-12-04: the swung
	# panels read as wings)
	if kind == "hulk" and ext > 0.01 and _mhas("hulk_hatch_open"):
		_draw_tex(c, _m("hulk_hatch_open"), pos, s, tilt, Vector2(0.5, 0.5), false, alpha * smoothstep(0.0, 0.6, ext), pre, bright)
	# pieces IN FRONT of the body
	match kind:
		"overseer", "prime":
			var zopen: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay) if lay > 0.0 else 0.0
			if kind == "overseer":
				# its two forearms swing from the elbows (the upper tubes are part of the body), out and
				# in together, slow and even; they part while the bay is open
				var oi := 0
				for a in spec.arms:
					var otx: Texture2D = _m("overseer_arm_l" if oi == 0 else "overseer_arm_r")
					var osw: float = sin(t * 0.9 + phase + float(oi) * PI) * 0.09 + 0.16 * maxf(zopen, POSTURE_OPEN * posture) * (1.0 if oi == 0 else -1.0)   # (c2b: posture = the forearms held parted; the bay itself stays shut)
					_draw_tex(c, otx, _mat(pos, a, wsz, tilt), s, tilt + osw, Vector2(0.138 if oi == 0 else 0.847, 0.058), false, alpha, pre, bright)
					oi += 1
			else:
				# the shoulders (the lower half of each wing, the block under it and the hull corner beside
				# it): Luna's body picture has a square cut out there, her arm pictures hold what belongs in it
				_draw_tex(c, _m("prime_shoulder_l"), _mat(pos, spec.shoulders[0], wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
				_draw_tex(c, _m("prime_shoulder_r"), _mat(pos, spec.shoulders[1], wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
				# the ring of plates turns slowly on its charcoal track, like a wheel
				_draw_tex(c, _m("prime_ring"), _mat(pos, spec.ring, wsz, tilt), s, tilt + ((t * 0.25 + phase) if PRIME_RING_TURN else 0.0), Vector2(0.5, 0.5), false, alpha, pre, bright)
			# the bay in the Overseer's nose / the Sentinel's dome opens while it lets its brood out
			# (lay > 0): Luna's open picture fades in over the closed one, lit hard red inside
			var zname: String = "overseer_bay_open" if kind == "overseer" else "prime_core_open"
			if zopen > 0.0 and _mhas(zname):
				var z_at: Vector2 = _mat(pos, spec.hold, wsz, tilt)
				_draw_tex(c, _m(zname), z_at, s, tilt, Vector2(0.5, 0.5), false, alpha * zopen, pre, 1.0)
				if zopen > 0.5:
					Backdrop.dot(c, z_at, (30.0 if kind == "prime" else 12.0) * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.16, 0.24, 0.2 * zopen * alpha))
		"geode":
			# the two shell halves lie over the crystal heart and breathe apart, showing it glow between them
			var ggap: float = (0.5 + 0.5 * sin(t * 2.0 + phase)) * 0.035
			_draw_tex(c, _m("geode_shell_l"), _mat(pos, Vector2(spec.plates[0]) - Vector2(ggap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
			_draw_tex(c, _m("geode_shell_r"), _mat(pos, Vector2(spec.plates[1]) + Vector2(ggap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"lancer":
			# the bud on its back: a closed knob, opening into a bright star before it fires
			var bk: float = clampf(sac, 0.0, 1.0)
			var bud_at: Vector2 = _mat(pos, spec.pod, wsz, tilt)
			if _mhas("lancer_bud_empty"):
				_draw_tex(c, _m("lancer_bud_empty"), _mat(pos, Vector2(spec.pod) + Vector2(0.0, 0.015), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha * (1.0 - bk), pre, bright)
			if _mhas("lancer_bud_full"):
				_draw_tex(c, _m("lancer_bud_full"), bud_at, s * (0.7 + 0.3 * bk), tilt, Vector2(0.5, 0.5), false, alpha * bk, pre, bright)
		"refractor", "monolith":
			# the core opens while it lets its brood out (lay > 0), white-pink inside (the Monolith's open
			# core is drawn as soon as Luna's picture is there)
			if lay > 0.0 and _mhas(kind + "_core_open"):
				var copen: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay)
				_draw_tex(c, _m(kind + "_core_open"), _mat(pos, spec.hold, wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha * copen, pre, 1.0)
				if copen > 0.5:
					Backdrop.dot(c, _mat(pos, spec.hold, wsz, tilt), 26.0 * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.27, 0.78, 0.2 * copen * alpha))
		"bulwark":
			# the two armour plates lie on its back and slide a little apart and back, slowly, so the red
			# bar between them widens and narrows
			var bgap: float = (0.5 + 0.5 * sin(t * 1.4 + phase)) * 0.03
			_draw_tex(c, _m("bulwark_plate_l"), _mat(pos, Vector2(spec.plates[0]) - Vector2(bgap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
			_draw_tex(c, _m("bulwark_plate_r"), _mat(pos, Vector2(spec.plates[1]) + Vector2(bgap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"gunner":
			# the power cell on its back: dark, lighting up hard red before it fires (the same cell, same
			# size: only its window changes)
			var gk: float = smoothstep(0.5, 0.95, sac)
			var cell_at: Vector2 = _mat(pos, spec.pod, wsz, tilt)
			_draw_tex(c, _m("gunner_cell_empty"), cell_at, s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
			_draw_tex(c, _m("gunner_cell_full"), cell_at, s, tilt, Vector2(0.5, 0.5), false, alpha * gk, pre, bright)
		"mote":
			_mote_sparks(c, pos, s, t, phase, tilt, alpha, pre, true)
		"nimbus":
			# the two shell halves lie over the three beads and breathe apart, so the gap opens and closes
			var ngap: float = (0.5 + 0.5 * sin(t * 1.8 + phase)) * 0.035
			_draw_tex(c, _m("nimbus_shell_l"), _mat(pos, Vector2(spec.plates[0]) - Vector2(ngap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
			_draw_tex(c, _m("nimbus_shell_r"), _mat(pos, Vector2(spec.plates[1]) + Vector2(ngap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"arcer":
			# the charge sac on its back: small and dim, swelling bright before it throws
			var ak: float = clampf(sac, 0.0, 1.0)
			var asac_at: Vector2 = _mat(pos, spec.pod, wsz, tilt)
			_draw_tex(c, _m("arcer_sac_empty"), asac_at, s, tilt, Vector2(0.5, 0.5), false, alpha * (1.0 - ak), pre, bright)
			_draw_tex(c, _m("arcer_sac_full"), asac_at, s * (0.67 + 0.33 * ak), tilt, Vector2(0.5, 0.5), false, alpha * ak, pre, bright)
		"tempest", "stormheart":
			# the eye of the storm / the cage opens while it lets its brood out (lay > 0), white-hot inside
			var oname: String = "tempest_eye_open" if kind == "tempest" else "stormheart_cage_open"
			if lay > 0.0 and _mhas(oname):
				var sopen: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay)
				_draw_tex(c, _m(oname), _mat(pos, spec.hold, wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha * sopen, pre, 1.0)
				if sopen > 0.5:
					Backdrop.dot(c, _mat(pos, spec.hold, wsz, tilt), 26.0 * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.92, 0.3, 0.18 * sopen * alpha))
		"crust":
			# the two shell plates lie on its back and breathe apart, showing the lava between them
			var gap: float = (0.5 + 0.5 * sin(t * 2.2 + phase)) * 0.03
			_draw_tex(c, _m("crust_plate_l"), _mat(pos, Vector2(spec.plates[0]) - Vector2(gap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
			_draw_tex(c, _m("crust_plate_r"), _mat(pos, Vector2(spec.plates[1]) + Vector2(gap, 0.0), wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha, pre, bright)
		"spitfire":
			# the lava sac on its back: small and dim, swelling bright before it spits
			var sk: float = clampf(sac, 0.0, 1.0)
			var sac_at: Vector2 = _mat(pos, spec.pod, wsz, tilt)
			_draw_tex(c, _m("spitfire_sac_empty"), sac_at, s, tilt, Vector2(0.5, 0.5), false, alpha * (1.0 - sk), pre, bright)
			_draw_tex(c, _m("spitfire_sac_full"), sac_at, s * (0.62 + 0.38 * sk), tilt, Vector2(0.5, 0.5), false, alpha * sk, pre, bright)
		"caldera":
			# her crater opens while she throws Cinder Flies (lay > 0), white-hot inside
			if lay > 0.0 and _mhas("caldera_vent_open"):
				var vopen: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay)
				_draw_tex(c, _m("caldera_vent_open"), _mat(pos, spec.hold, wsz, tilt), s * 0.92, tilt, Vector2(0.5, 0.5), false, alpha * vopen, pre, 1.0)
				if vopen > 0.5:
					Backdrop.dot(c, _mat(pos, spec.hold, wsz, tilt), 30.0 * s * (1.0 + 0.2 * sin(t * 9.0)), Color(1.0, 0.55, 0.15, 0.22 * vopen * alpha))
		"rivet":
			if sac >= 0.0 and _mhas("rivet_pod_full"):
				var pod_at: Vector2 = _mat(pos, spec.pod, wsz, tilt)
				_draw_tex(c, _m("rivet_pod_empty"), pod_at, s, tilt, Vector2(0.5, 0.5), false, alpha * (1.0 - sac), pre, bright)
				_draw_tex(c, _m("rivet_pod_full"), pod_at, s * (0.9 + 0.15 * sac), tilt, Vector2(0.5, 0.5), false, alpha * sac, pre, bright)
		"wrecker":
			# the claw arm hangs under the body and reaches down (ext) to grab a turret; the
			# claw opens as it reaches
			var arm: Texture2D = _m("wrecker_arm")
			var reach: float = 0.9 + 0.5 * maxf(ext, 0.4 * posture)   # (c2b: posture = the claw arm hangs lower; the claw opens only when it really reaches)
			var arm_at: Vector2 = _mat(pos, spec.arm, wsz, tilt)
			c.draw_set_transform_matrix(pre * Transform2D(tilt + PI * 0.5, Vector2(reach, 1.0), 0.0, arm_at))
			var asz := arm.get_size() * s
			c.draw_texture_rect(arm, Rect2(-asz.x * 0.05, -asz.y * 0.5, asz.x, asz.y), false, Color(bright * tint.r, bright * tint.g, bright * tint.b, alpha))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var claw_at: Vector2 = arm_at + Vector2(0, asz.x * 0.95 * reach).rotated(tilt)
			_draw_tex(c, _m("wrecker_claw_open"), claw_at, s * 0.75 * (0.8 + 0.4 * ext), tilt + sin(t * 3.0) * 0.1 * ext, Vector2(0.5, 0.2), false, alpha * clampf(ext * 2.0, 0.0, 1.0), pre, bright)
		"queen":
			# the hold on her back opens while she releases Mites (lay > 0), lit inside
			if lay > 0.0 and _mhas("queen_hold_open"):
				var open: float = smoothstep(3.0, 2.4, lay) * smoothstep(0.0, 0.4, lay)
				_draw_tex(c, _m("queen_hold_open"), _mat(pos, spec.hold, wsz, tilt), s, tilt, Vector2(0.5, 0.5), false, alpha * open, pre, bright)
				if open > 0.5:
					Backdrop.dot(c, _mat(pos, spec.hold, wsz, tilt), 16.0 * s * (1.0 + 0.2 * sin(t * 9.0)), Color(0.3, 0.9, 1.0, 0.25 * open * alpha))

# ANY enemy by its id, standing still (the Expedition board shows who waits on a platform, Rudy
# 2026-11-27: "they would actually be like the enemy figures ... hovering in place, flapping their
# wings"). `size` is the fight's own (def.size x 1.35, a boss x 0.68 young / x 0.9 grown).
static func draw_any(c: CanvasItem, kind: String, pos: Vector2, size: float, t: float, phase: float, alpha: float = 1.0) -> void:
	if kind == "hive_mother":
		draw_hive_mother(c, pos, size, t, 0.0)
	elif kind == "thornwing":
		draw_thornwing(c, pos, size, t, phase, 0.0, alpha)
	elif is_machine(kind):
		draw_machine(c, kind, pos, size, t, phase, 0.0, alpha)
	else:
		draw_bug(c, kind, pos, size, t, phase, 0.0, 0.0, 1.0, alpha)

# LOADED BEFORE THE FIGHT (Rudy 2026-12-02: stage 7 stuttered at its start, as each new kind of bug was seen for
# the first time and its pictures were read then). Called when a stage is set up, while the screen is still
# covered: every picture of every kind in its waves, and of the kinds that share their name's first word (the
# Hive Mother's young, a drifter's spore). Kept in the static caches, so a later fight finds them at once.
static func warm(waves: Array) -> void:
	var kinds := {}
	for w in waves:
		if typeof(w) != TYPE_ARRAY:
			continue
		for e in w:
			if typeof(e) == TYPE_ARRAY and not (e as Array).is_empty():
				kinds[String(e[0])] = true
			elif typeof(e) == TYPE_STRING:
				kinds[String(e)] = true
	var prefixes := {}
	for k in kinds:
		prefixes[String(k).get_slice("_", 0) + "_"] = true
		prefixes[String(k) + "."] = true
	if kinds.has("thornwing"):   # the Thornwing's stand-in is built from the Diver and the Hive Mother's claws
		prefixes["diver_"] = true
		prefixes["hive_claw"] = true
	var parts := ResourceLoader.list_directory("res://enemies/parts/")
	for f in parts:
		if f.ends_with(".png") and _starts_any(f, prefixes):
			_t(f.get_basename())
	var dirs := {}
	for k in kinds:
		if is_machine(String(k)):
			dirs[String(MACHINES[k].get("dir", "scrap"))] = true
	for d in dirs:
		for f in ResourceLoader.list_directory("res://enemies/%s/" % d):
			if f.ends_with(".png") and _starts_any(f, prefixes):
				_m(f.get_basename())
	for k in kinds:
		if StageData.ENEMIES.has(k):
			var p := String(StageData.ENEMIES[k].get("tex", ""))
			if p != "" and ResourceLoader.exists(p):
				_tex["whole:" + p] = load(p)

static func _starts_any(f: String, prefixes: Dictionary) -> bool:
	for p in prefixes:
		if f.begins_with(String(p)):
			return true
	return false
