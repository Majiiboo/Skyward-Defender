class_name TouchPad
extends Control
# THE TOUCH AREA (8 Dec, DESIGN-DECISIONS.md section 0 row 4: touch targets of at least 48 dp; REVIEW-fuelcap.md).
# A control can LOOK smaller than a fingertip; what a finger has to hit is its touch area. This grows the touch area
# evenly around the control, up to MIN x MIN game units (50 ~ 48 dp on Rudy's S25 Ultra; on any phone at least
# 460 dp wide it stays at least 48 dp), by at most PAD_MAX a side. The look and the layout do not change.
# It never steals a touch: a point that lies on another pressable control belongs to that control, and where two grown
# areas meet in a gap the nearer control wins.
# TapButton (every button UIKit makes) uses the same rule. A plain Button / TextureButton / tappable picture with no
# script of its own gets it with TouchPad.pad(c). tools/dev/touch_audit.gd measures the result.

const MIN := 50.0
const PAD_MAX := 12.0
const SURFACE := 120.0   # a pressable control wider AND taller than this is a surface (a map, a card), not a neighbour

func _has_point(p: Vector2) -> bool:
	return TouchPad.hit(self, p)

# give `c` the grown touch area; false when it already has a script of its own (then grow its custom_minimum_size)
static func pad(c: Control) -> bool:
	if c == null:
		return false
	var s: Script = c.get_script()
	if s == TouchPad or c is TapButton:
		return true
	if s != null:
		return false
	c.set_script(TouchPad)
	return true

# pad every pressable control under `at` that has no script of its own (a page's small round buttons, its pictures
# that open a sheet); returns how many
static func pad_all(at: Node) -> int:
	var n := 0
	if at == null:
		return 0
	for x in at.find_children("*", "Control", true, false):
		var c := x as Control
		if c.get_script() == null and pressable(c) and pad(c):
			n += 1
	return n

static func pressable(c: Control) -> bool:
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	return c is BaseButton or c is Slider or c is LineEdit or not c.get_signal_connection_list("gui_input").is_empty()

# how far the area reaches past each side (local units)
static func reach(c: Control) -> Vector2:
	var sc := c.get_global_transform().get_scale()
	var s := c.size
	return Vector2(clampf((MIN / maxf(absf(sc.x), 0.01) - s.x) * 0.5, 0.0, PAD_MAX), clampf((MIN / maxf(absf(sc.y), 0.01) - s.y) * 0.5, 0.0, PAD_MAX))

# (heroes1 review) meta "pad_shift" (a Vector2, local units): the grown area leans that way, the same size (for a chip
# with a pressable neighbour close on one side and free room on the other); never past the reach, so the area always
# still holds the control
static func lean(c: Control) -> Vector2:
	var v: Variant = c.get_meta("pad_shift", Vector2.ZERO)
	if not (v is Vector2):
		return Vector2.ZERO
	var r := reach(c)
	return (v as Vector2).clamp(-r, r)

static func grown(c: Control) -> Rect2:   # in global units
	var r := c.get_global_rect()
	var sc := c.get_global_transform().get_scale().abs()
	var g := reach(c) * sc
	var l := lean(c) * sc
	return r.grow_individual(g.x - l.x, g.y - l.y, g.x + l.x, g.y + l.y)

static func hit(c: Control, p: Vector2) -> bool:
	var s := c.size
	if p.x >= 0.0 and p.y >= 0.0 and p.x < s.x and p.y < s.y:
		return true
	var r := reach(c)
	var l := lean(c)
	if p.x < -r.x + l.x or p.y < -r.y + l.y or p.x >= s.x + r.x + l.x or p.y >= s.y + r.y + l.y:
		return false
	return not _taken(c, c.get_global_transform() * p)

static func _dist(r: Rect2, gp: Vector2) -> float:
	var dx := maxf(maxf(r.position.x - gp.x, gp.x - r.end.x), 0.0)
	var dy := maxf(maxf(r.position.y - gp.y, gp.y - r.end.y), 0.0)
	return dx * dx + dy * dy

# the point lies on a neighbour, or nearer a neighbour whose grown area also holds it (neighbours = under the
# control's grandparent: the rest of its row and the rows beside it)
static func _taken(c: Control, gp: Vector2) -> bool:
	var top: Node = c.get_parent()
	for i in 2:
		if top != null and top.get_parent() is Control:
			top = top.get_parent()
	if top == null:
		return false
	var own := _dist(c.get_global_rect(), gp)
	for x in top.find_children("*", "Control", true, false):
		var o := x as Control
		if o == c or o.is_ancestor_of(c) or c.is_ancestor_of(o) or not o.is_visible_in_tree() or not pressable(o):
			continue
		var orr := o.get_global_rect()
		if minf(orr.size.x, orr.size.y) > SURFACE:
			continue   # a surface (a map that pans, a whole card), not a neighbouring target: the button's edge wins

		if orr.has_point(gp):
			return true
		if (o is TapButton or o.get_script() == TouchPad) and _dist(orr, gp) < own and grown(o).has_point(gp):
			return true
	return false
