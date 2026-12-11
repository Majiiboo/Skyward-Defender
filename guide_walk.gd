class_name GuideWalk
extends Control
# GUIDED WALKS (DESIGN-DECISIONS.md 0.10 row 10.c, Rudy's note 10: "when something significant unlocks, the game walks
# you there and makes you DO it once: push here, push this, put this"). A walk is a short list of STEPS. A step lights
# ONE real control (Luna's pointing hand, a gold ring, the rest of the screen dimmed and asleep to the finger), says
# one line of about six words, and is finished by the player DOING the thing, never by reading.
# THE RULES every walk keeps:
#   - once a save: save "walks" = {walk id: steps finished, or DONE}; a finished or skipped walk never comes back;
#   - it resumes at the last finished step when the game was closed half-way;
#   - SKIP is always on screen (top right); skipping ends the walk for good and takes nothing away;
#   - A "MUST" STEP IS NEVER SKIPPED (DESIGN-DECISIONS 10.l, Rudy 10 Dec: "Yes, always build"): SKIP ends the words, the
#     hand and the dim for good, but a step marked "must" that the walk had not passed yet stays OWED (save "walks" =
#     OWED + its number; owed(save, id) names it). The engine never traps him on a page for it: the host decides the
#     kindest moment to ask (for "base1": the next tap that would start a fight, first_minutes.gd FM.gate) and calls
#     settle(id) once the thing is done;
#   - it knows when the thing was already done: a step whose `done` is already true is passed over without a word;
#   - never during a fight (only a menu page starts one), never over a pop-up or a drawer (it steps aside, SKIP stays);
#   - no paid currency, ever: a walk only points.
# HOW A PAGE USES IT: GuideWalk.begin(host, id). The host (Home: hub.gd) answers two questions about each step:
#   walk_target(id, step) -> the Control to light, or a Rect2 in screen coordinates (a pad drawn inside a picture), or
#                            null (nothing to light now: a page is still sliding in, or the step is its own screen)
#   walk_done(id, step)   -> bool: the thing this step asks for has been done
# and may have: walk_shown(id, step) (the step has just come up), walk_ended(id, skipped), walk_line(id, step) (other
# words while only the way to the step is lit), walk_clear(id, step) -> Rect2 (what the words must not lie across) and
# walk_lit_rect(id, step, control) -> Rect2 (the screen rect to light for that control; Rect2() = its own box).
# The target is always "what to tap NEXT to get this step done", so a walk closed half-way picks up from Home again.
# BUILT SO FAR: "base1" (the first building, 10.a / 10.b). To come, one at a time (10.c): the first hero level-up, the
# first weapon upgrade, the first evolution, the Drone, the Forge, Recruit. A new walk = a row in WALKS + the two
# answers on its host.
# A step: "id"; "line" = the words (short); "free": true = the step is a screen of its own (a choice in a drawer):
# nothing dims and no hand shows, the walk only waits; "soft": true = the hand and the ring without the dim (the last
# step: the player may do anything else); "wait": seconds of quiet before the step speaks (what the last step set off
# is seen first: the base waking); "for": seconds a soft step points before it steps away by itself (review 1: the
# last pointer stood over Home's stage card, hiding its Enemies row, for as long as he stayed on Home); "must": true =
# the step SKIP cannot take away (see the rules above).
# begin(host, id, lead): `lead` seconds of full dim before the first step points (10.l: Home is dimmed from its FIRST
# frame on the visit a walk is due, so nothing can be tapped in the half second Home takes to arrive). No lead when the
# step picked up does not dim (a soft or a free step): a visit with nothing to block never blinks.

const DONE := 99
const OWED := 50   # skipped with "must" step n still owed: save "walks"[id] = OWED + n (finished as far as pointing goes)
const WALKS := {
	"base1": {"steps": [
		{"id": "base", "line": "Your base awaits"},
		{"id": "pad", "line": "Tap the empty pad"},
		{"id": "pick", "line": "", "free": true, "must": true},   # (10.l: every new player ends up with a first building)
		{"id": "home", "line": "Back to Home", "wait": 1.7},
		{"id": "fight", "line": "Your base fights with you", "soft": true, "for": 8.0},
	]},
}
const DIM := Color(0.01, 0.02, 0.05, 0.76)   # (review 2: 0.66 left Home's gold FIGHT bar the loudest thing on the dimmed page, louder than the lit control)
const HOLE_PAD := 6.0
const HAND_H := 64.0
const HAND_LIGHT := Color(1.5, 1.5, 1.55)   # (review 2) her dark glove drawn half again as bright (light only): it was lost on the dimmed page
const RING_R := 16.0   # the gold ring's corners; the hole's own corners outside them are dimmed too (fresh review: square dim corners showed outside the round ring)
const WIDE_HOLE := 300.0   # (fresh review) a lit control this wide (Home's FIGHT bar): the hand points at its right part, off the stage card's chip over its middle
const POLL := 0.12
const LOST_S := 2.5   # a step whose control cannot be found this long lets the screen go (never a dead screen)

# ------------------------------------------------------------------ the save
static func steps_of(id: String) -> Array:
	return Array(Dictionary(WALKS.get(id, {})).get("steps", []))

static func step_at(save: Dictionary, id: String) -> int:
	var w = save.get("walks", {})
	return int((w as Dictionary).get(id, 0)) if typeof(w) == TYPE_DICTIONARY else 0

static func finished(save: Dictionary, id: String) -> bool:
	return step_at(save, id) >= steps_of(id).size()

# the "must" step a skipped walk still owes ("" = none: never skipped, nothing owed, or settled)
static func owed(save: Dictionary, id: String) -> String:
	var n := step_at(save, id) - OWED
	var st := steps_of(id)
	return String(Dictionary(st[n]).id) if n >= 0 and n < st.size() and step_at(save, id) < DONE else ""

# the owed step has been done (the host says so): the walk is simply over
static func settle(id: String) -> void:
	var d := Progress.read()
	if owed(d, id) != "":
		set_step(d, id, DONE)
		Progress.write(d)

static func set_step(save: Dictionary, id: String, n: int) -> void:
	var w = save.get("walks", {})
	if typeof(w) != TYPE_DICTIONARY:
		w = {}
	(w as Dictionary)[id] = n
	save["walks"] = w

# straight to the save file (the walk's own progress; a page's copy of the save is not touched)
static func store(id: String, n: int) -> void:
	var d := Progress.read()
	if step_at(d, id) == n:
		return
	set_step(d, id, n)
	Progress.write(d)

# the walk running on `host` (null = none)
static func on(host: Node) -> GuideWalk:
	if host != null and host.has_meta("guide_walk") and is_instance_valid(host.get_meta("guide_walk")):
		return host.get_meta("guide_walk")
	return null

# start (or pick up) walk `id` on `host`; null when it is finished, unknown, or one is already running
static func begin(host: Control, id: String, lead: float = 0.0) -> GuideWalk:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or not WALKS.has(id):
		return null
	if on(host) != null or finished(Progress.read(), id):
		return null
	var w := GuideWalk.new()
	w.name = "GuideWalk_" + id
	w.walk = id
	w.host = host
	w._lead = maxf(lead, 0.0)
	w.set_anchors_preset(Control.PRESET_FULL_RECT)
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.z_index = 60   # over a page's drawers (20-40): its SKIP stays in reach
	host.set_meta("guide_walk", w)
	host.add_child(w)
	return w if is_instance_valid(w) and not w.is_queued_for_deletion() else null

# ------------------------------------------------------------------ the node
var walk := ""
var host: Control = null
var at := 0                     # the step on show
var _dims: Array = []           # four dark panes round the lit control
var _skip: Button = null
var _line: PanelContainer = null
var _line_l: Label = null
var _hole := Rect2()            # the lit control, in this node's coordinates (size 0 = none)
var _t := 0.0
var _poll := 0.0
var _lost := 0.0
var _hand: Texture2D = null
var _tip := Vector2(0.27, 1.0)
var _ring: StyleBoxFlat = null
var _shown := -1                # the step the host was told about
var _ended := false
var _hold := 0.0                # seconds before the step on show speaks (a step's "wait")
var _soft_t := 0.0              # seconds the soft step on show has pointed (a step's "for")
var _lead := 0.0                # seconds of full dim left before the first step points (begin's `lead`)

func _ready() -> void:
	for i in 4:
		var d := ColorRect.new()
		d.name = "Dim%d" % i
		d.color = DIM
		d.mouse_filter = Control.MOUSE_FILTER_STOP   # asleep to the finger: only the lit control and SKIP answer
		d.visible = false
		# (fresh review, 11 Dec) the four panes are ONE dim: the kit's surface hook gave the pane that once covered the
		# whole screen (the lead) its lit "dim" shader, so the pane over the hole was lighter than the three beside and
		# under it (a hard seam across the Base page at the top of the lit pad). Every pane stays the plain colour.
		UIKit.flat(d)
		add_child(d)
		_dims.append(d)
	_ring = StyleBoxFlat.new()
	_ring.draw_center = false
	_ring.set_corner_radius_all(int(RING_R))
	_ring.set_border_width_all(3)
	_ring.anti_aliasing = true
	for p in ["res://icons/tutorial_pointer.png", "res://icons/tutorial_hand.png"]:   # Luna's pointer, else her hand
		if _hand == null and ResourceLoader.exists(p):
			_hand = load(p)
	if _hand != null:
		_tip = Hints.tip_of(_hand, Vector2(0.27, 1.0))
	_line = PanelContainer.new()
	_line.name = "Line"
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.box(Color(UIKit.T_PANEL, 0.96), Color(UIKit.GOLD, 0.8), 14, 1)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_line.add_theme_stylebox_override("panel", sb)
	_line_l = UIKit.title("", 17, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_line_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.add_child(_line_l)
	_line.visible = false
	add_child(_line)
	_skip = UIKit.ghost_button("SKIP", 14)
	_skip.name = "Skip"
	_skip.custom_minimum_size = Vector2(84, 50)   # (a finger: 50 high)
	var sk_n := UIKit.box(Color(UIKit.T_PANEL, 0.97), UIKit.T_BORDER.lerp(UIKit.T_TEXT2, 0.5), 14, 1)   # (a filled plate: whatever counter it stands over does not show through)
	var sk_p := UIKit.box(Color(UIKit.T_PANEL.lightened(0.08), 0.97), UIKit.T_TEXT2, 14, 1)
	for st in ["normal", "hover", "focus"]:
		_skip.add_theme_stylebox_override(st, sk_n)
	_skip.add_theme_stylebox_override("pressed", sk_p)
	_skip.pressed.connect(skip)
	add_child(_skip)
	at = clampi(step_at(Progress.read(), walk), 0, steps_of(walk).size())
	_place_skip()
	_advance()
	if _ended:
		return
	var s0 := _step()
	if bool(s0.get("soft", false)) or bool(s0.get("free", false)) or _modal_up():
		_lead = 0.0   # (nothing to block on this visit: no blink)
	if _lead > 0.0:
		# DIMMED FROM THE FIRST FRAME (10.l): the whole page is dark and asleep before this node's first _process, so
		# the frame Home arrives on cannot be tapped
		var vp := get_viewport()
		var full: Vector2 = host.size if host.size.x > 0.0 and host.size.y > 0.0 else (vp.get_visible_rect().size if vp != null else Vector2(480, 960))
		var d0: ColorRect = _dims[0]
		d0.position = Vector2.ZERO
		d0.size = full
		d0.visible = true
		_hole = Rect2(-1, -1, 0, 0)   # (not the empty rect: the first _process lays the dim again at the page's real size)
	set_process(true)

func _exit_tree() -> void:
	if host != null and is_instance_valid(host) and host.has_meta("guide_walk") and host.get_meta("guide_walk") == self:
		host.remove_meta("guide_walk")

func step_id() -> String:
	var st := steps_of(walk)
	return String(Dictionary(st[at]).id) if at >= 0 and at < st.size() else ""

func _step() -> Dictionary:
	var st := steps_of(walk)
	return Dictionary(st[at]) if at >= 0 and at < st.size() else {}

# SKIP: the walk is over for good; nothing is taken away (what it pointed at stays where it is)
func skip() -> void:
	if _ended:
		return
	Sfx.play("tap")
	# a "must" step not passed yet stays owed (10.l): the pointing is over for good, the thing itself is not let go
	var st := steps_of(walk)
	var must := -1
	for i in range(maxi(at, 0), st.size()):
		if must < 0 and bool(Dictionary(st[i]).get("must", false)):
			# (review of fmb) the step on show may have been DONE a blink ago (the host is asked 8 times a second): SKIP
			# pressed right after BUILD left "still owed" in the save of a player whose building stands
			if i == at and host != null and is_instance_valid(host) and bool(host.call("walk_done", walk, String(Dictionary(st[i]).id))):
				continue
			must = i
	_end(true, must)

func _end(skipped: bool, must: int = -1) -> void:
	if _ended:
		return
	_ended = true
	store(walk, (OWED + must) if must >= 0 else DONE)
	if host != null and is_instance_valid(host) and host.has_method("walk_ended"):
		host.call("walk_ended", walk, skipped)
	queue_free()

# pass over every step that is already done; the last step counts as taken once it has been SHOWN (it only points)
func _advance() -> void:
	var st := steps_of(walk)
	while at < st.size() and bool(host.call("walk_done", walk, String(Dictionary(st[at]).id))):
		at += 1
	if at >= st.size():
		_end(false)
		return
	_show_step()
	if at == st.size() - 1:
		store(walk, DONE)   # (the walk never comes back, whatever he does on this last screen)

func _show_step() -> void:
	store(walk, at)
	var s := _step()
	_line_l.text = String(s.get("line", ""))
	_line.reset_size()
	_lost = 0.0
	_hold = float(s.get("wait", 0.0)) if _shown >= 0 else 0.0   # (a pause before the step speaks: what just happened is seen first; not on a pick-up)
	_skip.visible = not bool(s.get("soft", false))   # (the last, soft step blocks nothing: nothing to skip)

# a step taken back (the choice was closed without a pick: the pad asks again)
func back_to(n: int) -> void:
	if _ended or n < 0 or n >= steps_of(walk).size() or n == at:
		return
	at = n
	_show_step()

func _modal_up() -> bool:
	for g in ["sheet_cover", "kit_modal"]:
		for n in get_tree().get_nodes_in_group(g):
			if n.is_inside_tree() and not n.is_queued_for_deletion() and not (n as Node).has_meta("closing"):
				return true
	return false

func _place_skip() -> void:
	var vp := get_viewport()
	var top := 10.0 + (SafeAreaMargin.top_inset(vp) if vp != null else 0.0)
	var w := size.x if size.x > 0.0 else 480.0
	_skip.size = _skip.custom_minimum_size
	_skip.position = Vector2(w - _skip.size.x - 12.0, top)

func _process(delta: float) -> void:
	if _ended or host == null or not is_instance_valid(host):
		return
	if BaseDeck.moving_ok():
		_t += delta
	_poll += delta
	if _poll >= POLL:
		_poll = 0.0
		if bool(host.call("walk_done", walk, step_id())):
			at += 1   # (no sound of its own: the tap that did it already had one)
			_advance()
			if _ended:
				return
	if _shown != at:
		_shown = at
		if host.has_method("walk_shown"):
			host.call("walk_shown", walk, step_id())
	_place_skip()
	var s := _step()
	_hold = maxf(_hold - delta, 0.0)
	if bool(s.get("soft", false)) and float(s.get("for", 0.0)) > 0.0 and _hole.size != Vector2.ZERO:
		_soft_t += delta
		if _soft_t >= float(s.get("for", 0.0)):   # it has pointed long enough: the screen is his (the walk was already over for good)
			_end(false)
			return
	var free: bool = bool(s.get("free", false)) or _hold > 0.0
	var modal := _modal_up()
	var hole := Rect2()
	if _lead > 0.0:   # the lead: the page is dark and asleep, nothing is lit yet (a pop-up still has the screen to itself)
		_lead = maxf(_lead - delta, 0.0)
		_lost = 0.0
		_lay(Rect2(), not free and not modal and not bool(s.get("soft", false)))
		return
	if not free and not modal:
		var tg = host.call("walk_target", walk, step_id())
		if tg is Control and is_instance_valid(tg) and (tg as Control).is_visible_in_tree():
			hole = (tg as Control).get_global_rect()
			if host.has_method("walk_lit_rect"):   # (fresh review) the host may light more than the control's own box (a bar button with its word)
				var lr = host.call("walk_lit_rect", walk, step_id(), tg)
				if lr is Rect2 and (lr as Rect2).size != Vector2.ZERO:
					hole = lr
		elif tg is Rect2:
			hole = tg
		if hole.size != Vector2.ZERO:
			var inv := get_global_transform().affine_inverse()
			hole = Rect2(inv * hole.position, hole.size).grow(HOLE_PAD)
	# the words for what is lit NOW (review 1): a host may name the way there (walk_line): a walk picked up on Home at
	# its "pad" step lights the bar's Heroes button, and "Tap the empty pad" was said of it
	var words := String(s.get("line", ""))
	if hole.size != Vector2.ZERO and host.has_method("walk_line"):
		var hw := String(host.call("walk_line", walk, step_id()))
		if hw != "":
			words = hw
	if _line_l.text != words:
		_line_l.text = words
		_line.reset_size()
	var dim_on: bool = not free and not modal and not bool(s.get("soft", false))
	if dim_on and hole.size == Vector2.ZERO:
		_lost += delta
		if _lost > LOST_S:
			dim_on = false   # its control cannot be found: the screen is his again (SKIP still ends the walk)
	else:
		_lost = 0.0
	_lay(hole, dim_on)

# the four panes round the hole (the whole screen when there is no hole), the line beside it
func _lay(hole: Rect2, dim_on: bool) -> void:
	var w := size.x
	var h := size.y
	if hole != _hole or (_dims[0] as Control).visible != dim_on:
		_hole = hole
		var rects: Array = [Rect2(0, 0, w, h), Rect2(), Rect2(), Rect2()]
		if hole.size != Vector2.ZERO:
			var top := clampf(hole.position.y, 0.0, h)
			var bot := clampf(hole.end.y, 0.0, h)
			var lx := clampf(hole.position.x, 0.0, w)
			var rx := clampf(hole.end.x, 0.0, w)
			rects = [Rect2(0, 0, w, top), Rect2(0, bot, w, h - bot), Rect2(0, top, lx, bot - top), Rect2(rx, top, w - rx, bot - top)]
		for i in 4:
			var d: ColorRect = _dims[i]
			var r: Rect2 = rects[i]
			d.visible = dim_on and r.size.x > 0.5 and r.size.y > 0.5
			d.position = r.position
			d.size = r.size
	var show_line: bool = hole.size != Vector2.ZERO and _line_l.text != ""
	_line.visible = show_line
	if show_line:
		var ls := _line.get_combined_minimum_size()
		var hand_room := HAND_H + 10.0
		var hand_above := hole.position.y >= HAND_H + 50.0   # the hand stands over the control when there is room (as _draw)
		var y := hole.end.y + 12.0 if hand_above else hole.end.y + hand_room + 6.0
		if y + ls.y > h - 8.0 or (hand_above and hole.get_center().y > h * 0.5):   # low on the screen, or no room under it: over the hand (the bar under it stays clear)
			y = hole.position.y - (hand_room if hand_above else 0.0) - ls.y - 12.0
		var lpos := Vector2(clampf(hole.get_center().x - ls.x * 0.5, 10.0, maxf(w - ls.x - 10.0, 10.0)), maxf(y, 8.0))
		# (fresh review, 11 Dec) A SMALL CONTROL LOW ON THE SCREEN (a bottom-bar button): the words stand BESIDE the hand,
		# level with it, so they sit next to what they describe. Over the hand they stood on the stage card's lowest chip
		# ("Choose your first building"), far from the lit Heroes button with the FIGHT bar between them.
		if hand_above and _hand != null and hole.get_center().y > h * 0.5 and hole.size.x < WIDE_HOLE:
			var hsz := _hand_size()
			var hl := _hand_tip_x(hole) - hsz.x * _tip.x
			var sx := hl + hsz.x + 10.0
			if sx + ls.x > w - 10.0:
				sx = hl - 10.0 - ls.x
			if sx >= 10.0:
				# (rv_fresh) its foot just over the lit button, beside the hand's lower half: level with the hand's middle it
				# lay across the lower half of the dimmed FIGHT word above the bar (two things in one place again)
				lpos = Vector2(sx, maxf(hole.position.y - ls.y - 6.0, 8.0))
		# (review 2) a host may name a rect the words must stand clear of (walk_clear): the last line, "Your base fights
		# with you", lay across Home's stage card, on its Enemies row: two things in one place. It stands over the card.
		if host != null and is_instance_valid(host) and host.has_method("walk_clear"):
			var cr = host.call("walk_clear", walk, step_id())
			if cr is Rect2 and (cr as Rect2).size != Vector2.ZERO:
				var cl := Rect2(get_global_transform().affine_inverse() * (cr as Rect2).position, (cr as Rect2).size)
				if Rect2(lpos, ls).intersects(cl):
					lpos.y = maxf(cl.position.y - ls.y - 8.0, 8.0)
		_line.size = ls
		_line.position = lpos.round()
	queue_redraw()

func _draw() -> void:
	if _hole.size == Vector2.ZERO:
		return
	var u := fposmod(_t, 1.7) / 1.7
	var glow: float = 0.5 + 0.5 * cos(u * TAU)
	for d in _dims:
		if (d as Control).visible:
			_draw_hole_corners()
			break
	_ring.border_color = Color(1.0, 0.86, 0.35, 0.55 + 0.45 * (1.0 - glow))
	draw_style_box(_ring, _hole.grow(2.0 + 2.0 * (1.0 - glow)))
	if _hand == null:
		return
	var lift := 1.0   # down 0.30, held 0.12, up 0.33, at rest the rest (the tour pointer's press, hints.gd)
	if u < 0.30:
		lift = 1.0 - _smooth(u / 0.30)
	elif u < 0.42:
		lift = 0.0
	elif u < 0.75:
		lift = _smooth((u - 0.42) / 0.33)
	var sz := _hand_size()
	var above := _hole.position.y >= HAND_H + 50.0
	var inset := minf(12.0, _hole.size.y * 0.3)
	var off := 12.0 * lift
	var tx := _hand_tip_x(_hole)
	# a soft light behind the hand, so Luna's dark glove reads on the dimmed page (light only)
	var hc := Vector2(tx + sz.x * (0.5 - _tip.x), (_hole.position.y + inset - sz.y * 0.5 - off) if above else (_hole.end.y - inset + sz.y * 0.5 + off))
	Backdrop.soft_glow(self, hc, sz.y * 0.95, Color(1.0, 0.9, 0.62, 0.3))
	if above:   # the hand over the control, its tip just inside the top edge
		var tp := Vector2(tx, _hole.position.y + inset)
		draw_texture_rect(_hand, Rect2(Vector2(tp.x - sz.x * _tip.x, tp.y - sz.y * _tip.y - off), sz), false, HAND_LIGHT)
	else:       # no room over it: from under, the picture flipped
		var tp2 := Vector2(tx, _hole.end.y - inset)
		draw_set_transform(Vector2(tp2.x - sz.x * _tip.x, tp2.y + sz.y * _tip.y + off), 0.0, Vector2(1, -1))
		draw_texture_rect(_hand, Rect2(Vector2.ZERO, sz), false, HAND_LIGHT)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _hand_size() -> Vector2:
	if _hand == null:
		return Vector2(HAND_H * 0.6, HAND_H)
	return Vector2(HAND_H * float(_hand.get_width()) / float(_hand.get_height()), HAND_H)

# where the hand's tip points along the lit control: its middle, or on a wide bar (FIGHT) its right part (fresh review:
# from the middle the hand and its glow came down over the stage card's chip above the bar)
func _hand_tip_x(hole: Rect2) -> float:
	return hole.position.x + hole.size.x * 0.76 if hole.size.x >= WIDE_HOLE else hole.get_center().x

# the hole's four corners outside the ring's rounding, in the dim's own colour (fresh review: the panes are square, the
# ring is round, and the square corners of the dim showed outside it; most noticeable on the bottom-bar buttons)
func _draw_hole_corners() -> void:
	var r := minf(RING_R - 2.0, minf(_hole.size.x, _hole.size.y) * 0.5)
	if r < 2.0:
		return
	var n := 8
	for k in 4:
		var sx := 1.0 if k == 0 or k == 2 else -1.0   # +1: a left corner
		var sy := 1.0 if k < 2 else -1.0             # +1: a top corner
		var corner := Vector2(_hole.position.x if sx > 0.0 else _hole.end.x, _hole.position.y if sy > 0.0 else _hole.end.y)
		var c := corner + Vector2(sx * r, sy * r)
		var pts := PackedVector2Array([corner])
		for i in n + 1:
			var a := PI * 0.5 * float(i) / float(n)
			pts.append(c - Vector2(sx * r * cos(a), sy * r * sin(a)))
		draw_colored_polygon(pts, DIM)

static func _smooth(x: float) -> float:
	var c := clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)
