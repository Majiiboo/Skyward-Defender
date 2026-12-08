class_name HomeProp
extends Control
# The Chest and Patrol buttons on Home, drawn from Luna's 3D layers so they move:
# "drone" = the patrol quad-drone hovering, its four rotor blades spinning (two blurred
# copies each) over a soft thruster glow; "chest" = the chest floating gently with a
# breathing rim light; open() lifts its lid off and lets the light burst out.
# Sits over a Button (mouse ignored); hub.gd clears the button's own icon.

var kind := "drone"
var tier := ""           # "u" / "e" / "l": Luna's Store chest in three pieces (icons/chest3d_<tier>_body / _lid / _burst), set before add_child
var _pod := false        # Luna's SUPPLY POD (icons/pod_<tier>_base / _left / _right / _burst, one frame): the two shell halves slide apart (2026-11-28)
var _pod2 := false       # Luna's KEYCARD POD (icons/pod2_<tier>_frame / _door_l / _door_r, one box for all tiers, + _glass, _orb): see SLOT2
var _stacked := false    # the tier pieces share one frame (LUNA-BRIEF-store-2.md), so the lid draws over the body's own rect
var t := 0.0
var _open := 0.0         # 0 closed .. 1 lid fully up (chest)
var _open_t := -1.0
var _manual := false     # set_open() drives it (the full opening, ChestReveal)
var still := false       # no gentle float (the opening places it itself)
var burst_k := 1.0       # how strong the light out of the core is drawn (the opening flares it past 1)
var _tex := {}
var _light: Node2D        # additive layer behind the chest for its burst of light

# rotor ring centres on icons/drone_body.png (0..1)
const ROTORS := [Vector2(0.13, 0.17), Vector2(0.87, 0.17), Vector2(0.15, 0.80), Vector2(0.85, 0.80)]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_drone()
	for n in ["drone_body", "drone_prop", "drone_thrust"]:
		_tex[n] = _kl("res://icons/%s.png" % n)
	var pt := tier if tier != "" else "u"
	if kind == "chest" and not has_pod(pt):
		# the old treasure chest: only ever a stand-in for a pod that is not cut, and only if its
		# pictures still ship (2026-11-30: with the three pods in, icons/chest3d_* can leave the build)
		for n in ["chest3d_body", "chest3d_lid", "chest3d_burst"]:
			if ResourceLoader.exists("res://icons/%s.png" % n):
				_tex[n] = _kl("res://icons/%s.png" % n)
	if kind == "chest" and has_pod2(pt):
		# THE KEYCARD POD (LUNA-BRIEF-keycard-pod-set.md): picked up by itself the day its pieces are cut
		for p in POD2_NEED + POD2_MAY:
			if ResourceLoader.exists("res://icons/pod2_%s_%s.png" % [pt, p]):
				_tex["pod2_" + p] = _kl("res://icons/pod2_%s_%s.png" % [pt, p])
		_pod = true
		_pod2 = true
	elif has_pod(pt):
		for p in ["base", "left", "right", "burst"]:
			_tex["pod_" + p] = _kl("res://icons/pod_%s_%s.png" % [pt, p])
		if ResourceLoader.exists("res://icons/pod_%s_rings.png" % pt):
			_tex["pod_rings"] = _kl("res://icons/pod_%s_rings.png" % pt)
		_pod = true
	elif tier != "" and has_tier(tier):
		for p in ["body", "lid", "burst"]:
			_tex["chest3d_" + p] = _kl("res://icons/chest3d_%s_%s.png" % [tier, p])
		_stacked = true
	_light = Node2D.new()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = add
	_light.show_behind_parent = not _pod2   # the keycard pod's light shines OUT of its chamber, over the frame
	_light.draw.connect(_draw_light)
	add_child(_light)

# true once Luna's three pieces of that tier's chest are all cut (a body alone cannot open)
static func has_pod(k: String) -> bool:
	for p in ["base", "left", "right", "burst"]:
		if not ResourceLoader.exists("res://icons/pod_%s_%s.png" % [k, p]):
			return false
	return true

static func has_tier(k: String) -> bool:
	if has_pod(k):
		return true
	for p in ["body", "lid", "burst"]:
		if not ResourceLoader.exists("res://icons/chest3d_%s_%s.png" % [k, p]):
			return false
	return true

var hold := false   # stay open until close() (dev167: the Home chest while its overlay shows)

func open(hold_open: bool = false) -> void:
	_open_t = 0.0
	hold = hold_open

func close() -> void:
	if hold:
		hold = false
		_open_t = maxf(_open_t, 1.1)   # settle back down from here

var home := false        # on Home (hub.gd _prop_button): its idle follows the house idle rules, see _process
var _rest_drawn := false

func _process(delta: float) -> void:
	# ON HOME (DESIGN-DECISIONS.md A8 rows 3-4, 8 Dec): the pod stands still with no breathing light (only its opening
	# moves it); the Patrol drone keeps its hover only while idle motion may run (not under Battery saver or Reduce
	# motion: Motion.ambient_allowed). A prop at rest is drawn once and then left alone (the screen can rest).
	if home and _open_t < 0.0 and not _manual:
		var mo := UIKit.mo()
		var idle_ok: bool = not still and mo != null and mo.ambient_allowed()
		if not idle_ok:
			if not _rest_drawn:
				_rest_drawn = true
				queue_redraw()
				_light.queue_redraw()
			return
	_rest_drawn = false
	t += delta
	if _open_t >= 0.0:
		_open_t += delta
		if hold and _open_t > 1.0:
			_open_t = 1.0   # held open
		# up quickly, hold, settle back down
		_open = smoothstep(0.0, 0.25, _open_t) * (1.0 - smoothstep(1.1, 1.5, _open_t))
		if _open_t > 1.5:
			_open_t = -1.0
			_open = 0.0
	queue_redraw()
	_light.queue_redraw()

func _draw() -> void:
	if kind == "drone":
		_draw_drone()
	else:
		_draw_chest()

func _draw_drone() -> void:
	draw_drone(self, size * 0.5, size.x * 1.05, t)

# the pod and chest pictures kept for the run (night round 6): Home is built again after every page
# and fight, and each build loaded them again (they are small: the three pod tiers' parts)
static var _keep := {}
static func _kl(path: String) -> Texture2D:
	if not _keep.has(path):
		_keep[path] = load(path)
	return _keep[path]

# Load the drone pictures before the first draw (a texture loaded mid-draw shows white).
static var _drone := {}
static func load_drone() -> void:
	if _drone.is_empty():
		for n in ["drone_body", "drone_prop", "drone_thrust"]:
			_drone[n] = load("res://icons/%s.png" % n)

# The patrol drone drawn anywhere (also the battle's Wingman Drone card): centre, width,
# time, and an extra turn (radians) on top of its gentle sway.
static func draw_drone(ci: CanvasItem, centre: Vector2, w: float, t: float, turn: float = 0.0) -> void:
	if _drone.is_empty():
		return
	var body: Texture2D = _drone.drone_body
	var h := w * body.get_height() / body.get_width()
	var c := centre + Vector2(0, sin(t * 2.4) * w * 0.015)
	var tilt := sin(t * 1.3) * 0.06 + turn
	ci.draw_set_transform(c, tilt, Vector2.ONE)
	var r := Rect2(-w * 0.5, -h * 0.5, w, h)
	# thruster glow under the body (drawn faint: this node is not additive)
	var th: Texture2D = _drone.drone_thrust
	var tw := w * 0.16
	ci.draw_texture_rect(th, Rect2(-tw * 0.5, h * 0.05, tw, tw * th.get_height() / th.get_width()), false, Color(1, 1, 1, 0.35 + 0.15 * sin(t * 9.0)))
	ci.draw_texture_rect(body, r, false)
	# rotors: blades spinning in the rings, seen from above at a slant (squashed)
	var prop: Texture2D = _drone.drone_prop
	var pw := w * 0.24
	var ph := pw * prop.get_height() / prop.get_width()
	for i in ROTORS.size():
		var p: Vector2 = r.position + ROTORS[i] * r.size
		for k in 2:
			var a := t * 26.0 * (1.0 if i % 2 == 0 else -1.0) + k * 1.1 + i
			ci.draw_set_transform_matrix(Transform2D(tilt, c + p.rotated(tilt)) * Transform2D(0.0, Vector2(1.0, 0.55), 0.0, Vector2.ZERO) * Transform2D(a, Vector2.ZERO))
			ci.draw_texture_rect(prop, Rect2(-pw * 0.5, -ph * 0.5, pw, ph), false, Color(1, 1, 1, 0.55 if k == 0 else 0.3))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)

# light from inside the chest while the lid is up (Luna's burst, added as light)
func _draw_light() -> void:
	if kind != "chest" or _open <= 0.01 or not (_pod or _tex.has("chest3d_burst")):
		return
	if _pod2:
		# the chamber's light as the doors part: Luna's lit orb, added as light, grown to fill the chamber
		MotionFx.draw_pod_puff(_light, _pod_rect(), _open)   # and a puff of steam out of the gap (motion_fx.gd)
		if not has_orb():
			return
		var r2 := _pod_rect()
		var row := _row()
		var oc: Vector2 = r2.position + r2.size * Vector2(row.orb)
		var lr: float = r2.size.x * float(row.orb_r) * (1.6 + 1.0 * _open) * (0.9 + 0.1 * burst_k) / ORB_FILL
		_light.draw_texture_rect(_tex.pod2_orb, Rect2(oc.x - lr, oc.y - lr, lr * 2.0, lr * 2.0), false, Color(1, 1, 1, minf(_open * burst_k, 1.0) * 0.85))
		if burst_k > 1.0:
			var fr: float = lr * (1.0 + 0.3 * (burst_k - 1.0))
			_light.draw_texture_rect(_tex.pod2_orb, Rect2(oc.x - fr, oc.y - fr, fr * 2.0, fr * 2.0), false, Color(1, 1, 1, minf((burst_k - 1.0) * _open, 1.0)))
		return
	if _pod:
		var pr := _pod_rect()
		var pk := (0.75 + 0.45 * _open) * (0.9 + 0.1 * burst_k)
		var pc := pr.get_center()
		_light.draw_texture_rect(_tex.pod_burst, Rect2(pc - pr.size * 0.5 * pk, pr.size * pk), false, Color(1, 1, 1, minf(_open * burst_k, 1.0)))
		if burst_k > 1.0:   # the flare: the same light once more, wider (it is added, so it only brightens)
			var fk := pk * (1.0 + 0.25 * (burst_k - 1.0))
			_light.draw_texture_rect(_tex.pod_burst, Rect2(pc - pr.size * 0.5 * fk, pr.size * fk), false, Color(1, 1, 1, minf((burst_k - 1.0) * _open, 1.0)))
		return
	var w := size.x * 0.95
	var bt: Texture2D = _tex.chest3d_burst
	if _stacked:
		# Luna's burst is painted in the body's frame (rays from the rim): same rect as the body,
		# growing from the chest's mouth as the lid comes up
		var body: Texture2D = _tex.chest3d_body
		var h := w * body.get_height() / body.get_width()
		var c := size * 0.5 + Vector2(0, sin(t * 1.8) * 1.2 * (0.0 if still else 1.0) + h * 0.06)
		var k := 0.7 + 0.5 * _open
		var mouth := c + Vector2(0, h * 0.05)
		_light.draw_texture_rect(bt, Rect2(mouth.x - w * 0.5 * k, mouth.y - h * 0.55 * k, w * k, h * k), false, Color(1, 1, 1, 0.9 * _open))
		return
	var bs := w * (0.9 + 0.5 * _open)
	_light.draw_texture_rect(bt, Rect2(size.x * 0.5 - bs * 0.5, size.y * 0.35 - bs * 0.45, bs, bs), false, Color(1, 1, 1, 0.8 * _open))

# the pod's frame on this control (all its pieces share it)
func _pod_rect() -> Rect2:
	var b: Texture2D = _tex.pod2_frame if _pod2 else _tex.pod_base
	var w := size.x * 0.86 / float(POD_BODY.get(tier if tier != "" else "u", 0.65))   # sized by the shell, not by the picture's box
	if _pod2:   # the keycard pods share ONE box, so they are sized by it and keep their painted sizes
		w = size.y * POD2_H * b.get_width() / b.get_height()
	var h := w * b.get_height() / b.get_width()
	var c := size * 0.5 + Vector2(0, sin(t * 1.8) * 1.2 * (0.0 if still else 1.0))
	return Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)

# ONE TABLE FOR THE PODS' SHAPES (2026-12-01; the three pods will probably be repainted: re-tune HERE, nothing
# else knows their shape). Every pod picture in the game is sized by the pod BODY, so the Legendary pod is not
# shown smaller because its rings widen its picture (they may spill over a tile's edge and be clipped).
#   POD_BODY  the three-piece pod (this prop: Home, the opening): the share of its frame the shell fills
#             (tools/cut_pods.gd prints it)
#   POD_PIC   the one-piece closed picture icons/chest2_<tier>_closed.png (Store cards and sheets): how much
#             larger to show it so its body matches the Uncommon one's (HomeProp.pic_scale)
const POD_BODY := {"u": 0.64, "e": 0.66, "l": 0.68}
const POD_PIC := {"u": 1.22, "e": 1.12, "l": 1.06}   # the keycard pods are cut with ONE box (Uncommon small in it, Legendary filling it): shown a little larger so each reads in a Store tile, Uncommon still the smallest and Legendary the biggest (bodies 0.91 : 1.0 : 1.03)
static func pic_scale(k: String) -> float:
	return float(POD_PIC.get(k, 1.0))

# THE VISIBLE POD IN ITS PICTURE (Rudy 2026-12-03: "the Uncommon Pod floats too high and touches its box"). The three
# chest2_<tier>_closed pictures share one 256 box with the pod small in it (Uncommon) or filling it (Legendary), so a
# picture centred by its texture was not centred by what you see. POD_USED is the painted part (alpha > 0.15,
# measured on the 256 pictures); pic_crop cuts the picture to it, and a tile then centres THAT with even padding.
# POD_SHOW: the share of the tile's room each pod takes, so the Uncommon still reads smallest and the Legendary biggest.
const POD_USED := {"u": Rect2(64, 31, 129, 195), "e": Rect2(51, 14, 154, 229), "l": Rect2(44, 2, 169, 252)}
const POD_SHOW := {"u": 0.88, "e": 0.94, "l": 1.0}
static var _crops := {}
static func pic_crop(k: String, tex: Texture2D) -> Texture2D:
	if tex == null or not POD_USED.has(k) or not tex.resource_path.contains("chest2_"):   # (a stand-in icon is left whole)
		return tex
	var key := "%s:%d" % [k, tex.get_instance_id()]
	if _crops.has(key):
		return _crops[key]
	var at := AtlasTexture.new()
	at.atlas = tex
	var r: Rect2 = POD_USED[k]
	var s: float = float(tex.get_width()) / 256.0   # (the table is in the 256 picture's pixels)
	at.region = Rect2(r.position * s, r.size * s)
	_crops[key] = at
	return at
static func show_scale(k: String) -> float:
	return float(POD_SHOW.get(k, 1.0))

# where things sit in the pod's frame (shares of it, by eye on Luna's pictures): the glowing core the
# light and the items come out of, and the round lock on the seam between the two halves
const CORE := {"u": Vector2(0.5, 0.55), "e": Vector2(0.5, 0.55), "l": Vector2(0.498, 0.636)}
const LOCK := {"u": Vector2(0.5, 0.552), "e": Vector2(0.5, 0.577), "l": Vector2(0.5, 0.487)}
const LOCK_R := {"u": 0.036, "e": 0.04, "l": 0.05}   # the lock ring's radius, as a share of the frame width

# THE KEYCARD UNLOCK (2026-12-02, Rudy: "build something that will accept the key... the card goes in, and
# then an animation of it unlocking"; then: an ORB that "could glow and grow with the animation").
# ONE row per pod says where everything is; the unlock beat of the opening (ChestReveal) and the drawing
# below read nothing else. All positions are shares of the pod's frame, like LOCK above.
#   at        the mouth of the slot: its middle, on the edge the card disappears behind
#   w         the slot's width, as a share of the frame WIDTH (the card is shown a little narrower)
#   dir       the way the card travels as it goes in: (0, 1) = from above, downwards; (0, -1) = upwards
#   depth     how much of the card's length goes in (1 = all of it)
#   light     the lock light's middle;  light_r  half its width, as a share of the frame width
#   ring      true = the light is a ring of that radius (today's lock ring), false = a small bar of light
#   seam      the PATHS the light runs along, from "light", once the card is taken: a list of paths, each a
#             list of points (today: one to each end of the seam; the keycard pod: one path, to the foot of
#             the seam and up it into the orb)
#   orb       the middle of the orb that lights and grows;  orb_r  its radius (share of the frame width);
#             orb_grow  how big it gets (1.35 = a third bigger)
#   bolts     the middles of the four clamps, the FIRST is the painted one (top-left); the other three are
#             that picture mirrored;  bolt_pull  how far they pull outward (share of the frame width)
#   door      how far each door slides when the pod opens (share of the frame width)
# SLOT is TODAY'S pods (pod_<tier>_base / _left / _right / _burst). They have no reader and no orb: the lock
# ring's bar is the slot, the ring is the light, and a glow at the lock stands in for the orb. No bolts.
const SLOT := {
	"u": {"at": Vector2(0.5, 0.552), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.552), "light_r": 0.036, "ring": true,
		"seam": [[Vector2(0.5, 0.2)], [Vector2(0.5, 0.82)]], "orb": Vector2(0.5, 0.552), "orb_r": 0.06, "orb_grow": 1.35, "bolts": [], "bolt_pull": 0.0, "door": 0.2},
	"e": {"at": Vector2(0.5, 0.577), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.577), "light_r": 0.04, "ring": true,
		"seam": [[Vector2(0.5, 0.14)], [Vector2(0.5, 0.86)]], "orb": Vector2(0.5, 0.577), "orb_r": 0.065, "orb_grow": 1.35, "bolts": [], "bolt_pull": 0.0, "door": 0.2},
	"l": {"at": Vector2(0.5, 0.487), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.487), "light_r": 0.05, "ring": true,
		"seam": [[Vector2(0.5, 0.22)], [Vector2(0.5, 0.8)]], "orb": Vector2(0.5, 0.487), "orb_r": 0.075, "orb_grow": 1.35, "bolts": [], "bolt_pull": 0.0, "door": 0.2},
}
# SLOT2 is THE KEYCARD POD (LUNA-BRIEF-keycard-pod-set.md, cut by tools/cut_pods2.gd): icons/pod2_<tier>_frame /
# _door_l / _door_r (needed), _glass (the sleeping orb in its socket) and _orb (the lit orb). ALL THREE TIERS ARE
# CUT WITH ONE BOX, so the Uncommon pod is the smallest on screen and the Legendary the biggest, as painted.
# A tier uses it BY ITSELF when its three needed pictures exist; else it keeps the dome pod above.
# The card goes UP into the slot in the foot, the slot light turns, light runs along the foot and up the seam
# into the orb, the orb lights and grows, the doors slide apart.
# THE ROWS ARE PRINTED BY THE CUTTER (measured on her pictures): after a new delivery run it and paste them.
# Two more keys here:  socket_r  the radius of the _glass disc (it covers the doors' round cut-out);
# bolt_r  half a bolt picture s width. Since her second delivery (tools/cut_pods2.gd CLEAN) the bolt is its own picture and pulls outward by bolt_pull. Before:
# patch of the corner, not a bolt alone (REVIEW-pods.md), so the bolts stay and only glint. With a clean
# icons/pod2_<tier>_bolt.png (a tight square, the top-left bolt) and bolt_pull about 0.03 they pull outward.
const SLOT2 := {
	"u": {"at": Vector2(0.504, 0.830), "w": 0.301, "dir": Vector2(0, -1), "depth": 1.0, "light": Vector2(0.706, 0.841), "light_r": 0.0175, "ring": false,
		"seam": [[Vector2(0.504, 0.830), Vector2(0.502, 0.491)]], "orb": Vector2(0.502, 0.491), "orb_r": 0.0959, "socket_r": 0.1476, "orb_grow": 1.35,
		"bolts": [Vector2(0.214, 0.235), Vector2(0.792, 0.235), Vector2(0.214, 0.767), Vector2(0.792, 0.767)], "bolt_r": 0.0590, "bolt_pull": 0.035, "door": 0.30},
	"e": {"at": Vector2(0.511, 0.886), "w": 0.356, "dir": Vector2(0, -1), "depth": 1.0, "light": Vector2(0.744, 0.902), "light_r": 0.0212, "ring": false,
		"seam": [[Vector2(0.511, 0.886), Vector2(0.500, 0.490)]], "orb": Vector2(0.500, 0.490), "orb_r": 0.1181, "socket_r": 0.1790, "orb_grow": 1.35,
		"bolts": [Vector2(0.159, 0.187), Vector2(0.845, 0.187), Vector2(0.159, 0.816), Vector2(0.845, 0.816)], "bolt_r": 0.0701, "bolt_pull": 0.035, "door": 0.30},
	"l": {"at": Vector2(0.498, 0.927), "w": 0.402, "dir": Vector2(0, -1), "depth": 1.0, "light": Vector2(0.761, 0.951), "light_r": 0.0332, "ring": false,
		"seam": [[Vector2(0.498, 0.927), Vector2(0.500, 0.488)]], "orb": Vector2(0.500, 0.488), "orb_r": 0.1144, "socket_r": 0.2066, "orb_grow": 1.35,
		"bolts": [Vector2(0.125, 0.157), Vector2(0.876, 0.157), Vector2(0.125, 0.845), Vector2(0.876, 0.845)], "bolt_r": 0.0775, "bolt_pull": 0.035, "door": 0.30},
}
const POD2_H := 1.25      # the keycard pods' box is this many times the control's height (the Uncommon body then just fills it; Epic and Legendary stand taller)
const POD2_NEED := ["frame", "door_l", "door_r"]
const POD2_MAY := ["glass", "orb", "bolt"]
const ORB_FILL := 0.8     # the ball fills this much of icons/pod2_<tier>_orb.png (tools/cut_pods2.gd ORB_FILL)
const ORB_ASLEEP := 0.4   # with no _glass picture: how bright the LIT orb picture is shown while the pod is locked
var key_k := 0.0          # the opening sets these: 0 the bolts hold .. 1 pulled back
var orb_k := 0.0          # 0 the orb asleep .. 1 lit
var orb_s := 1.0          # the orb's size (it grows as it lights)

static func has_pod2(k: String) -> bool:
	for p in POD2_NEED:
		if not ResourceLoader.exists("res://icons/pod2_%s_%s.png" % [k, p]):
			return false
	return true

func is_pod2() -> bool:
	return _pod2

# true when the orb is Luna's picture (else the opening draws a glow where the row says)
func has_orb() -> bool:
	return _tex.has("pod2_orb")

func _row() -> Dictionary:
	var k := tier if tier != "" else "u"
	return (SLOT2 if _pod2 else SLOT).get(k, SLOT["u"])

# this pod's row in this control's own coordinates (points and lengths in pixels; "dir" stays a direction)
func slot() -> Dictionary:
	if not _pod:
		return {"at": size * 0.5, "w": size.x * 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": size * 0.5, "light_r": 10.0, "ring": true,
			"seam": [[size * Vector2(0.5, 0.2)], [size * Vector2(0.5, 0.8)]], "orb": size * 0.5, "orb_r": 14.0, "orb_grow": 1.35, "bolts": []}
	var row := _row()
	var r := _pod_rect()
	var seam: Array = []
	for path in row.seam:
		var pts: Array = []
		for p in path:
			pts.append(r.position + r.size * Vector2(p))
		seam.append(pts)
	var bolts: Array = []
	for p in row.bolts:
		bolts.append(r.position + r.size * Vector2(p))
	return {"at": r.position + r.size * Vector2(row.at), "w": r.size.x * float(row.w), "dir": Vector2(row.dir).normalized(), "depth": float(row.depth),
		"light": r.position + r.size * Vector2(row.light), "light_r": r.size.x * float(row.light_r), "ring": bool(row.ring), "seam": seam,
		"orb": r.position + r.size * Vector2(row.orb), "orb_r": r.size.x * float(row.orb_r), "orb_grow": float(row.orb_grow), "bolts": bolts}

# how solid the orb and the clamps are: they go as the doors part
func parts_a() -> float:
	return clampf(1.0 - _open * 3.0, 0.0, 1.0)

# THE KEYCARD POD: the frame (cap, foot with the slot, rails, bolts, the lit chamber), the two doors sliding
# straight apart, the sleeping orb in its socket over the closed doors, the lit orb over that as it wakes.
func _draw_pod2() -> void:
	var r := _pod_rect()
	var row := _row()
	draw_texture_rect(_tex.pod2_frame, r, false)
	# the doors reach full open at 80% of the way, run about 3% past their stops and settle back (motion pass
	# 2026-12-02: they used to stop dead)
	var o8: float = clampf(_open / 0.8, 0.0, 1.0)
	var ease := o8 * o8 * (3.0 - 2.0 * o8)
	if _open > 0.8:
		var ks: float = clampf((_open - 0.8) / 0.2, 0.0, 1.0)
		ease += 0.03 * sin(PI * ks) * (1.0 - ks * 0.5)
		ease = lerpf(ease, 1.0, ks * ks)   # (exactly 1 at full open)
	var sl: float = ease * r.size.x * float(row.door)
	draw_texture_rect(_tex.pod2_door_l, Rect2(r.position + Vector2(-sl, 0), r.size), false)
	draw_texture_rect(_tex.pod2_door_r, Rect2(r.position + Vector2(sl, 0), r.size), false)
	var a := parts_a()
	var bolts: Array = row.bolts
	if _tex.has("pod2_bolt") and bolts.size() == 4:   # only with a clean bolt picture (none is cut today)
		var mid := (Vector2(bolts[0]) + Vector2(bolts[3])) * 0.5
		var br: float = r.size.x * float(row.bolt_r)
		for bp in bolts:
			var flip := Vector2(-1.0 if Vector2(bp).x > mid.x else 1.0, -1.0 if Vector2(bp).y > mid.y else 1.0)
			var out := Vector2(signf(Vector2(bp).x - mid.x), signf(Vector2(bp).y - mid.y)).normalized()
			var p: Vector2 = r.position + r.size * Vector2(bp) + out * r.size.x * float(row.bolt_pull) * key_k
			draw_set_transform(p, 0.0, flip)
			draw_texture_rect(_tex.pod2_bolt, Rect2(-br, -br, br * 2.0, br * 2.0), false)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if a <= 0.0:
		return
	var oc: Vector2 = r.position + r.size * Vector2(row.orb)
	if _tex.has("pod2_glass"):
		var sr: float = r.size.x * float(row.socket_r)
		draw_texture_rect(_tex.pod2_glass, Rect2(oc.x - sr, oc.y - sr, sr * 2.0, sr * 2.0), false, Color(1, 1, 1, a))
	if has_orb():
		var k: float = clampf(orb_k, 0.0, 1.0)
		var orr: float = r.size.x * float(row.orb_r) * orb_s / ORB_FILL
		var asleep: bool = not _tex.has("pod2_glass")
		var lit: float = lerpf(ORB_ASLEEP, 1.0, k) if asleep else 1.0
		var oa: float = a * (1.0 if asleep else k)
		if oa > 0.0:
			draw_texture_rect(_tex.pod2_orb, Rect2(oc.x - orr, oc.y - orr, orr * 2.0, orr * 2.0), false, Color(lit, lit, lit, oa))

# in this control's own coordinates (the opening draws its light there)
func core_at() -> Vector2:
	if not _pod:
		return size * Vector2(0.5, 0.45)
	if _pod2:
		return Vector2(slot().orb)   # the light and the cards come out of where the orb was
	var r := _pod_rect()
	return r.position + r.size * Vector2(CORE.get(tier if tier != "" else "u", Vector2(0.5, 0.55)))

func lock_at() -> Vector2:
	if not _pod:
		return size * Vector2(0.5, 0.5)
	if _pod2:
		return Vector2(slot().orb)
	var r := _pod_rect()
	return r.position + r.size * Vector2(LOCK.get(tier if tier != "" else "u", Vector2(0.5, 0.55)))

func lock_r() -> float:
	if _pod2:
		return float(slot().orb_r) * 0.5
	return _pod_rect().size.x * float(LOCK_R.get(tier if tier != "" else "u", 0.04)) if _pod else 10.0

# the opening drives the pod itself (ChestReveal): 0 shut .. 1 the halves fully apart
func set_open(k: float) -> void:
	_manual = true
	_open_t = -1.0
	_open = clampf(k, 0.0, 1.0)

# THE POD: the base and its core, then the two shell halves; opening slides them apart (a little
# shiver first, light in the seam), and the core's light bursts out on the light layer.
# The Legendary pod's two gold rings (pod_l_rings.png, cut out of its base by cut_pods) come in only
# as it opens: shut, the halves show their own ring stubs, and both at once read as doubled rings.
func _draw_pod() -> void:
	if _pod2:
		_draw_pod2()
		return
	var r := _pod_rect()
	draw_texture_rect(_tex.pod_base, r, false)
	var ease := _open * _open * (3.0 - 2.0 * _open)
	if _tex.has("pod_rings") and ease > 0.02:
		var rk := 0.86 + 0.14 * ease
		var rc := r.get_center()
		draw_texture_rect(_tex.pod_rings, Rect2(rc - r.size * 0.5 * rk, r.size * rk), false, Color(1, 1, 1, ease * (0.85 + 0.15 * sin(t * 3.0))))
	var sl := ease * r.size.x * 0.2
	for s in [-1.0, 1.0]:
		draw_set_transform(Vector2(s * sl, -ease * r.size.y * 0.02), s * 0.07 * ease, Vector2.ONE)
		draw_texture_rect(_tex.pod_left if s < 0.0 else _tex.pod_right, r, false)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_chest() -> void:
	if _pod:
		_draw_pod()
		return
	if not (_tex.has("chest3d_body") and _tex.has("chest3d_lid")):
		return
	var body: Texture2D = _tex.chest3d_body
	var lid: Texture2D = _tex.chest3d_lid
	var w := size.x * 0.95
	var h := w * body.get_height() / body.get_width()
	var c := size * 0.5 + Vector2(0, sin(t * 1.8) * 1.2 * (0.0 if still else 1.0) + h * 0.06)
	var r := Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)
	draw_texture_rect(body, r, false)
	# the lid sits on the rim; opening lifts it and tips it back
	var lw := w
	var lh := lw * lid.get_height() / lid.get_width()
	var lp := Vector2(c.x, r.position.y + h * 0.16 - _open * h * 0.45)
	if _stacked:
		# Luna's lid is painted in the body's frame: same rect, lifted off and tipped back from its hinge at the back
		lp = Vector2(c.x, c.y - _open * h * 0.4)
		draw_set_transform(Vector2(lp.x, lp.y - lh * 0.25), -0.5 * _open, Vector2.ONE)
		draw_texture_rect(lid, Rect2(-lw * 0.5, -lh * 0.25, lw, lh), false)
	else:
		draw_set_transform(lp, -0.35 * _open, Vector2.ONE)
		draw_texture_rect(lid, Rect2(-lw * 0.5, -lh * 0.5, lw, lh), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# a faint breathing rim glow so the chest says "tap me"
	var g := 0.5 + 0.5 * sin(t * 2.2)
	draw_rect(Rect2(r.position.x + w * 0.1, r.end.y - 3.0, w * 0.8, 2.0), Color(0.18, 0.9, 1.0, 0.15 + 0.2 * g))
