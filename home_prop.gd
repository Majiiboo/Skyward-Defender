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
		_tex[n] = load("res://icons/%s.png" % n)
	var pt := tier if tier != "" else "u"
	if kind == "chest" and not has_pod(pt):
		# the old treasure chest: only ever a stand-in for a pod that is not cut, and only if its
		# pictures still ship (2026-11-30: with the three pods in, icons/chest3d_* can leave the build)
		for n in ["chest3d_body", "chest3d_lid", "chest3d_burst"]:
			if ResourceLoader.exists("res://icons/%s.png" % n):
				_tex[n] = load("res://icons/%s.png" % n)
	if has_pod(pt):
		for p in ["base", "left", "right", "burst"]:
			_tex["pod_" + p] = load("res://icons/pod_%s_%s.png" % [pt, p])
		if ResourceLoader.exists("res://icons/pod_%s_rings.png" % pt):
			_tex["pod_rings"] = load("res://icons/pod_%s_rings.png" % pt)
		for p in PARTS:   # the keycard reader's optional parts (see SLOT)
			if has_part(pt, p):
				_tex["pod_" + p] = load("res://icons/pod_%s_%s.png" % [pt, p])
		_pod = true
	elif tier != "" and has_tier(tier):
		for p in ["body", "lid", "burst"]:
			_tex["chest3d_" + p] = load("res://icons/chest3d_%s_%s.png" % [tier, p])
		_stacked = true
	_light = Node2D.new()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = add
	_light.show_behind_parent = true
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

func _process(delta: float) -> void:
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
		var c := size * 0.5 + Vector2(0, sin(t * 1.8) * 1.2 + h * 0.06)
		var k := 0.7 + 0.5 * _open
		var mouth := c + Vector2(0, h * 0.05)
		_light.draw_texture_rect(bt, Rect2(mouth.x - w * 0.5 * k, mouth.y - h * 0.55 * k, w * k, h * k), false, Color(1, 1, 1, 0.9 * _open))
		return
	var bs := w * (0.9 + 0.5 * _open)
	_light.draw_texture_rect(bt, Rect2(size.x * 0.5 - bs * 0.5, size.y * 0.35 - bs * 0.45, bs, bs), false, Color(1, 1, 1, 0.8 * _open))

# the pod's frame on this control (all its pieces share it)
func _pod_rect() -> Rect2:
	var b: Texture2D = _tex.pod_base
	var w := size.x * 0.86 / float(POD_BODY.get(tier if tier != "" else "u", 0.65))   # sized by the shell, not by the picture's box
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
const POD_PIC := {"u": 1.0, "e": 1.0, "l": 1.28}
static func pic_scale(k: String) -> float:
	return float(POD_PIC.get(k, 1.0))

# where things sit in the pod's frame (shares of it, by eye on Luna's pictures): the glowing core the
# light and the items come out of, and the round lock on the seam between the two halves
const CORE := {"u": Vector2(0.5, 0.55), "e": Vector2(0.5, 0.55), "l": Vector2(0.498, 0.636)}
const LOCK := {"u": Vector2(0.5, 0.552), "e": Vector2(0.5, 0.577), "l": Vector2(0.5, 0.487)}
const LOCK_R := {"u": 0.036, "e": 0.04, "l": 0.05}   # the lock ring's radius, as a share of the frame width

# THE KEYCARD SLOT (2026-12-02, Rudy: "build something that will accept the key... the card goes in, and
# then an animation of it unlocking"). ONE row per pod; the unlock beat of the opening (ChestReveal) reads
# nothing else about where things are. All positions are shares of the pod's frame, like LOCK above.
# TODAY'S pods have no reader, so the lock ring's bar is the slot and the ring itself is the light.
# WHEN THE PODS ARE REPAINTED with a card reader: re-tune these rows, nothing else.
#   at       the mouth of the slot: its middle, on the edge the card disappears behind
#   w        the slot's width, as a share of the frame WIDTH (the card is shown a little narrower than this)
#   dir      the way the card travels as it goes in ((0, 1) = from above, downwards)
#   depth    how much of the card's length goes in (1 = all of it)
#   light    the lock light's middle;  light_r  its radius, as a share of the frame width
#   ring     true = the light is a ring of that radius (today's lock ring), false = a spot (a light bar)
#   seam     the two ends of the line the doors meet on (the light runs out along it when the card is taken)
#   bolts    where the four clamps sit (only used if icons/pod_<tier>_bolt.png exists);  bolt_w  one clamp's
#            width as a share of the frame width;  bolt_pull  how far they pull outward, the same share
# OPTIONAL PARTS, picked up by themselves when the file exists (none exist today):
#   icons/pod_<tier>_reader.png   the reader panel ALONE, painted in the pod's frame (same canvas as
#                                 pod_<tier>_base.png). It is drawn over the card, so the card goes behind its lip.
#   icons/pod_<tier>_bolt.png     ONE clamp, its own small picture, painted as the TOP-LEFT one; drawn four
#                                 times (mirrored for the other corners) and pulled outward when the card is taken
#   icons/pod_<tier>_light.png    the lock light alone, painted WHITE (code tints it red / white / the tier
#                                 colour), its own small picture, drawn 2 x light_r wide at "light"
const SLOT := {
	"u": {"at": Vector2(0.5, 0.552), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.552), "light_r": 0.036, "ring": true,
		"seam": [Vector2(0.5, 0.2), Vector2(0.5, 0.82)], "bolts": [Vector2(0.3, 0.32), Vector2(0.7, 0.32), Vector2(0.3, 0.74), Vector2(0.7, 0.74)], "bolt_w": 0.12, "bolt_pull": 0.05},
	"e": {"at": Vector2(0.5, 0.577), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.577), "light_r": 0.04, "ring": true,
		"seam": [Vector2(0.5, 0.14), Vector2(0.5, 0.86)], "bolts": [Vector2(0.3, 0.32), Vector2(0.7, 0.32), Vector2(0.3, 0.74), Vector2(0.7, 0.74)], "bolt_w": 0.12, "bolt_pull": 0.05},
	"l": {"at": Vector2(0.5, 0.487), "w": 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": Vector2(0.5, 0.487), "light_r": 0.05, "ring": true,
		"seam": [Vector2(0.5, 0.22), Vector2(0.5, 0.8)], "bolts": [Vector2(0.3, 0.32), Vector2(0.7, 0.32), Vector2(0.3, 0.74), Vector2(0.7, 0.74)], "bolt_w": 0.12, "bolt_pull": 0.05},
}
const PARTS := ["reader", "bolt", "light"]
var key_k := 0.0          # the opening sets it: 0 the clamps hold .. 1 pulled back (the card was taken)

# a row of SLOT in this control's own coordinates (points and lengths in pixels; "dir" stays a direction)
func slot() -> Dictionary:
	var row: Dictionary = SLOT.get(tier if tier != "" else "u", SLOT["u"])
	if not _pod:
		return {"at": size * 0.5, "w": size.x * 0.2, "dir": Vector2(0, 1), "depth": 0.92, "light": size * 0.5, "light_r": 10.0, "ring": true, "seam": [size * Vector2(0.5, 0.2), size * Vector2(0.5, 0.8)]}
	var r := _pod_rect()
	var seam: Array = row.seam
	return {"at": r.position + r.size * Vector2(row.at), "w": r.size.x * float(row.w), "dir": Vector2(row.dir).normalized(), "depth": float(row.depth),
		"light": r.position + r.size * Vector2(row.light), "light_r": r.size.x * float(row.light_r), "ring": bool(row.ring),
		"seam": [r.position + r.size * Vector2(seam[0]), r.position + r.size * Vector2(seam[1])]}

# an optional part's picture, or null (the opening draws the reader over the card and tints the light)
func part(name: String) -> Texture2D:
	return _tex.get("pod_" + name, null)

static func has_part(k: String, name: String) -> bool:
	return ResourceLoader.exists("res://icons/pod_%s_%s.png" % [k, name])

# how solid the reader and the clamps are: they go as the doors part
func parts_a() -> float:
	return clampf(1.0 - _open * 3.0, 0.0, 1.0)

# the reader panel, for the opening to draw once more OVER the card (same frame as the pod)
func reader_rect() -> Rect2:
	return _pod_rect() if _pod else Rect2(Vector2.ZERO, size)

func light_rect() -> Rect2:
	var s := slot()
	var lt := part("light")
	var w: float = float(s.light_r) * 2.0
	var h: float = w * lt.get_height() / lt.get_width() if lt != null else w
	return Rect2(Vector2(s.light) - Vector2(w, h) * 0.5, Vector2(w, h))

# the clamps (if painted) and the reader, on top of the two halves
func _draw_parts(r: Rect2) -> void:
	var a := parts_a()
	if a <= 0.0:
		return
	var row: Dictionary = SLOT.get(tier if tier != "" else "u", SLOT["u"])
	var bolt := part("bolt")
	if bolt != null:
		var bw: float = r.size.x * float(row.bolt_w)
		var bh: float = bw * bolt.get_height() / bolt.get_width()
		for bp in row.bolts:
			var p: Vector2 = r.position + r.size * Vector2(bp)
			var out := Vector2(signf(Vector2(bp).x - 0.5), signf(Vector2(bp).y - 0.5))
			p += out.normalized() * r.size.x * float(row.bolt_pull) * key_k
			draw_set_transform(p, 0.0, Vector2(-out.x, -out.y))   # painted as the top-left one: mirrored for the others
			draw_texture_rect(bolt, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false, Color(1, 1, 1, a))
		draw_set_transform_matrix(Transform2D.IDENTITY)
	var reader := part("reader")
	if reader != null:
		draw_texture_rect(reader, r, false, Color(1, 1, 1, a))

# in this control's own coordinates (the opening draws its light there)
func core_at() -> Vector2:
	if not _pod:
		return size * Vector2(0.5, 0.45)
	var r := _pod_rect()
	return r.position + r.size * Vector2(CORE.get(tier if tier != "" else "u", Vector2(0.5, 0.55)))

func lock_at() -> Vector2:
	if not _pod:
		return size * Vector2(0.5, 0.5)
	var r := _pod_rect()
	return r.position + r.size * Vector2(LOCK.get(tier if tier != "" else "u", Vector2(0.5, 0.55)))

func lock_r() -> float:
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
	_draw_parts(r)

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
	var c := size * 0.5 + Vector2(0, sin(t * 1.8) * 1.2 + h * 0.06)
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
