class_name TabPager
extends Container
const MotionT := preload("res://motion.gd")   # the Motion autoload's script: its tokens (the node through UIKit.mo())

static func mo() -> MotionT:
	return UIKit.mo()

# THE ONE TAB COMPONENT, part 2: the pages (MOTION-STANDARD.md 2.3 "Tab switch", phase 2). The tab pages of a
# page sit side by side; one float `pos` (in pages) says where they are, and the strip's pill follows it.
#  - A tap on a tab: SPATIAL to that page. A tab more than one away is staged next to the current page on the
#    correct side first, so the slide is always one page wide.
#  - A sideways swipe (Gesture: decided once at SLOP, sideways only within 30 degrees of horizontal) moves the pages
#    1:1 under the finger; on release over 400 u/s it goes one page in its direction, else to the nearest page, with
#    SETTLE carrying the finger's speed. A grab mid-slide stops the pages under the finger; a second tap retargets.
#    A sideways list, a slider or a page covered by a pop-up keeps its own touch.
#  - A page is built the first time it is seen (prepare(i, true)) and then KEPT: switching back never replays an
#    entrance and never resets its scroll. A kept page whose data changed while it was away (a save was written
#    since it was last on screen) is refreshed in place first (prepare(i, false)), still without an entrance.
#  - Haptic.tick() when the pages settle on a new tab. No sound beyond the tap.
# fit_height: true = the pager is as tall as the open page (a page that scrolls as a whole: Heroes); false = it
# fills the height its parent gives (each tab page has its own list: Store, Quests, Settings).
#
#   var pager := UIKit.tab_pager(strip, {0: page0, 1: page1}, func(i: int, first: bool) -> void: ...)

const FLICK := 400.0          # u/s: a release faster than this goes one page on
const EDGE_PULL := 0.25       # how far past the first / last page a finger can pull (pages), rubber-banded

var strip: TabStrip = null
var fit_height := true
var prepare: Callable = Callable()   # prepare.call(names index, first time)
var pos := 0.0
var _pages: Array[Control] = []
var _ids: Array[int] = []            # page p -> names index
var _rev: Array[int] = []            # SaveIO.writes when page p was last fresh (-1 = never built)
var _target := 0                     # the page the pages are going to
var _settled_on := 0
var _stage_from := -1                # staged slide: from this page ...
var _stage_to := -1                  # ... to this one, drawn one page apart
var _down := false
var _dragging := false
var _start := Vector2.ZERO
var _pos0 := 0.0
var _vt := VelocityTracker.new()
var _live: Array[int] = []           # pages drawn now
var _spring: MSpring = null          # the spring moving the pages (its settling step ends a slide)
# fit_height pagers share the page's one scroll: a page coming in while the page is scrolled down into the pages is
# drawn _dy lower, so its TOP is on show (not empty room); when the slide settles the scroll moves up by the same
# amount and _dy goes back to 0 in the same frame (nothing on screen moves; review 2026-12-03)
var _dy: Array[float] = []

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS

func add_page(i: int, page: Control) -> void:
	_pages.append(page)
	_ids.append(i)
	_rev.append(-1)
	_dy.append(0.0)
	page.visible = false
	add_child(page)

# the spring's settle thresholds in PAGES: 0.1 u and 1 u/s (MOTION-STANDARD 2.2), not 0.1 page (review 2026-12-03:
# the last 13-20 u of every slide jumped in one frame)
func _page_eps(s: MSpring) -> void:
	if s != null:
		s.eps = 0.1 / maxf(size.x, 1.0)

# the page's scroller (fit_height pagers only: the whole page scrolls)
func _scroller() -> KineticScroll:
	if not fit_height:
		return null
	return KineticScroll.of(get_parent())

# pages about to come in (not on show now) are drawn so their top is at the top of the view when the page is
# scrolled down past the pager's top; pages on show keep their place
func _drop_in(pages: Array[int]) -> void:
	var sc := _scroller()
	var dy := 0.0
	if sc != null and is_inside_tree():
		var top := global_position.y - sc.global_position.y + sc.scroll_y   # the pager's top in the scroll
		dy = maxf(sc.scroll_y - top, 0.0)
	for p in pages:
		if p >= 0 and p < _pages.size() and not _live.has(p):
			_dy[p] = dy
			if _pages[p].visible:
				_pages[p].position.y = dy

# show a page before it slides in (on the touch frame, off to the side: its first draw is not in the slide)
func _reveal(p: int) -> void:
	if p < 0 or p >= _pages.size() or _pages[p].visible:
		return
	var pg := _pages[p]
	pg.visible = true
	pg.position = Vector2(roundf(clampf(_offset(p), -2.0, 2.0) * size.x), _dy[p])

func has_tab(i: int) -> bool:
	return _ids.has(i)

func page_of(i: int) -> Control:
	var p := _ids.find(i)
	return _pages[p] if p >= 0 else null

func current_tab() -> int:
	return _ids[_target] if _target < _ids.size() else -1

# open names index i at once, no motion (the page's first build)
func show_now(i: int) -> void:
	var p := _ids.find(i)
	if p < 0:
		return
	_ensure(p)
	_stage_from = -1
	_stage_to = -1
	mo().stop(self, "@pager")
	_target = p
	_settled_on = p
	_height_from([p] as Array[int])
	_set_pos(float(p))
	_arrived()

# slide to names index i (a tap on its tab)
func go(i: int) -> void:
	var p := _ids.find(i)
	if p < 0:
		return
	if not is_inside_tree() or Perf.lite() or mo().reduced:
		_stamp_leaving(p)
		show_now(i)
		return
	_unstage()
	_stamp_leaving(p)
	_ensure(p)
	var shown := clampi(roundi(pos), 0, _pages.size() - 1)
	_target = p
	_drop_in([p] as Array[int])
	_height_from([shown, p] as Array[int])
	if absf(float(p) - pos) > 1.0:
		# staged: the target page is drawn next to the page on show, on the side it lies, so the slide is one
		# page wide; the pill still travels the whole way along the strip
		var from := clampi(roundi(pos), 0, _pages.size() - 1)
		_stage_from = from
		_stage_to = p
	_reveal(p)
	_spring = mo().drive(self, &"pager", pos, float(p), MotionT.SPATIAL, _set_pos)
	_page_eps(_spring)
	mo().tag("tab")

# ----------------------------------------------------------------------------------------- pages and places

# the page has its content and it is fresh
func _ensure(p: int) -> void:
	if not prepare.is_valid():   # (no filler yet: the page is still being built; it is filled when one is set)
		return
	var first := _rev[p] < 0
	if first or _rev[p] != SaveIO.writes:
		prepare.call(_ids[p], first)
		_rev[p] = SaveIO.writes   # (after: a fill that writes the save itself is fresh)
		update_minimum_size()

# the page of names index i was just filled by its own page (its first build, with the page's entrance)
func mark_fresh(i: int) -> void:
	var p := _ids.find(i)
	if p >= 0:
		_rev[p] = SaveIO.writes

# the page being left was fresh up to now (its own taps kept it so): only writes after this make it stale
func _stamp_leaving(to_p: int) -> void:
	if _settled_on != to_p and _settled_on < _rev.size() and _rev[_settled_on] >= 0:
		_rev[_settled_on] = SaveIO.writes

# a staged slide becomes a plain one at its place (a grab or a second tap mid-slide)
func _unstage() -> void:
	if _stage_from < 0:
		return
	var u := _progress()
	var d := signf(float(_stage_to - _stage_from))
	var base := _stage_from if u < 0.5 else _stage_to   # the page more on show keeps its place on the screen
	var at := float(base) + (u * d if base == _stage_from else -(1.0 - u) * d)
	var span := absf(float(_stage_to - _stage_from))
	_stage_from = -1
	_stage_to = -1
	var s := mo().drive(self, &"pager", at, float(_target), MotionT.SPATIAL, _set_pos)
	_spring = s
	if s != null:
		s.x = at
		# staged, v ran over `span` pages drawn one page wide: the same on-screen speed in plain pages is v / span
		# (review 2026-12-03: kept as it was, the pages lurched at double speed on a retarget)
		s.v /= maxf(span, 1.0)
		_page_eps(s)
	_set_pos(at)

func _progress() -> float:
	if _stage_from < 0 or _stage_to == _stage_from:
		return 0.0
	return clampf((pos - float(_stage_from)) / float(_stage_to - _stage_from), 0.0, 1.0)

# where page p is drawn, in pages from the left edge (and whether it is drawn at all)
func _offset(p: int) -> float:
	if _stage_from >= 0:
		var u := _progress()
		var d := signf(float(_stage_to - _stage_from))
		if p == _stage_from:
			return -u * d
		if p == _stage_to:
			return (1.0 - u) * d
		return 99.0
	return float(p) - pos

func _set_pos(x: float) -> void:
	pos = x
	var w := size.x
	var live: Array[int] = []
	for p in _pages.size():
		var off := _offset(p)
		var on := absf(off) < 0.999
		var pg := _pages[p]
		if on:
			live.append(p)
		# a page coming in is shown on the touch frame (_reveal: its first draw is not in the slide) and hidden again
		# once the slide settles (_arrived: a hidden page's loops and redraws stop, so the screen can park; review
		# 2026-12-03); this only catches a page a finger pulls in that was not revealed
		if on and not pg.visible:
			pg.visible = true
		if pg.visible:
			pg.position = Vector2(roundf(clampf(off, -2.0, 2.0) * w * 4.0) / 4.0, _dy[p])
	_live = live
	if strip != null and is_instance_valid(strip):
		strip.start_at(_strip_pos())
	if not _dragging and _spring != null and _spring.settled() and is_equal_approx(x, float(_target)):   # (the settling step: Motion snaps it to the target)
		_arrived()

# the pill's place on the strip (cells) for the pages' place
func _strip_pos() -> float:
	if strip == null or _pages.is_empty():
		return 0.0
	var at := pos
	if _stage_from >= 0:
		at = lerpf(float(_stage_from), float(_stage_to), _progress())
	var a := clampi(floori(at), 0, _pages.size() - 1)
	var b := clampi(a + 1, 0, _pages.size() - 1)
	var ca := float(strip.cell_of(_ids[a]))
	var cb := float(strip.cell_of(_ids[b]))
	return lerpf(ca, cb, clampf(at - float(a), 0.0, 1.0)) + (at - clampf(at, 0.0, float(_pages.size() - 1)))

func _arrived() -> void:
	_stage_from = -1
	_stage_to = -1
	# only the page on show stays visible (review 2026-12-03: pages left off to the side kept redrawing and their
	# ambient loops running, so the screen never parked on Heroes > Base)
	for p in _pages.size():
		if p != _target and _pages[p].visible:
			_pages[p].visible = false
	# a page drawn lower (_drop_in) takes its place: the scroll moves up by as much, in the same frame
	var dy := _dy[_target] if _target < _dy.size() else 0.0
	var sc := _scroller()
	if dy != 0.0 and sc != null:
		var by := minf(dy, sc.scroll_y)
		# (not motion: a re-base in the same frame as the page's own move back up, so nothing on screen moves)
		sc.scroll_to(sc.scroll_y - by, false)
	for p in _dy.size():
		_dy[p] = 0.0
	if _target < _pages.size():
		_pages[_target].position.y = 0.0
	# the pager takes the open page's height now (a still frame: the slide is over), so a long page left for a short
	# one leaves no empty room (review 2026-12-03)
	if fit_height and not (_tall.size() == 1 and _tall[0] == _target):
		_height_from([_target] as Array[int])
	if _settled_on != _target:
		_settled_on = _target
		Sfx.play("tab_settle")   # (w1_motion: a named hook, silent until the sound pass makes it)
		Haptic.tick()

# fit_height: the pages the pager's height is taken from. Set in the frame a finger acts (a tap, a grab, a release)
# and when a slide settles, never during the slide: a new height lays out the whole page around the pager (2-3 ms
# on this PC, a missed frame on the phone in the middle of the slide).
var _tall: Array[int] = []

func _height_from(pages: Array[int]) -> void:
	_tall = pages
	if fit_height:
		update_minimum_size()

func _get_minimum_size() -> Vector2:
	if not fit_height:
		return Vector2.ZERO
	var h := 0.0
	var show: Array[int] = _tall.duplicate()
	if show.is_empty():
		show.append(_target)
	for p in show:
		if p >= 0 and p < _pages.size():
			h = maxf(h, _pages[p].get_combined_minimum_size().y + _dy[p])
	return Vector2(0.0, h)

func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		for p in _pages.size():
			var pg := _pages[p]
			var h := size.y
			if fit_height:
				h = maxf(pg.get_combined_minimum_size().y, size.y) if p == _target else pg.get_combined_minimum_size().y
			fit_child_in_rect(pg, Rect2(Vector2(_offset(p) * size.x, _dy[p]), Vector2(size.x, h)))
	elif what == NOTIFICATION_RESIZED:
		_set_pos(pos)

# ----------------------------------------------------------------------------------------- the finger

func _covered(at: Vector2) -> bool:
	var top := SheetDrag.top_layer()
	if top != null and not top.is_ancestor_of(self):
		return true   # a sheet or a drawer is over the pages
	var hov := get_viewport().gui_get_hovered_control()
	# (phone note 2026-12-04, "after tapping Buildings the swipe sometimes freezes"): on a phone the hover moves only
	# with a finger's drag events, and a drag the pager or a list takes never reaches the GUI, so the hover can be
	# left from an EARLIER touch (the top tab strip, the bar). Read only where this touch landed; else it says nothing.
	if hov != null and not hov.get_global_rect().has_point(_start):
		hov = null
	if hov == null:
		return false
	if not (hov == self or is_ancestor_of(hov)):
		return true   # a pop-up, a sheet or the bar is over the pages there
	var n: Node = hov
	# a slider keeps a sideways touch; a sideways list (KineticScroll) claims it first through Gesture while it can
	# still move that way, and hands it to the pages at its end (phase 3)
	while n != null and n != self:
		if n is Slider or n is LineEdit:
			return true
		n = n.get_parent()
	return not get_global_rect().has_point(at)

func _input(ev: InputEvent) -> void:
	if _pages.size() < 2 or not is_visible_in_tree():
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if Gesture.sending():
			return
		if mb.pressed:
			if _dragging:   # (the last touch's lift never came: the pages go to a page first, never left between two)
				_down = false
				_let_go()
			_down = get_global_rect().has_point(mb.position)
			_dragging = false
			_start = mb.position
			_vt.reset()
			_vt.add(Time.get_ticks_usec(), mb.position)
			return
		if not _down:
			return
		_down = false
		if _dragging:
			_vt.add(Time.get_ticks_usec(), mb.position)
			_let_go()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion and _down:
		var mm := ev as InputEventMouseMotion
		if Gesture.sending():
			return
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			# (review 2026-12-04: with a mouse, a lift handled on the way left the pages "down", and plain hover
			# then started a drag. A finger's moves always carry the left button.)
			_down = false
			if _dragging:
				_let_go()
			return
		_vt.add(Time.get_ticks_usec(), mm.position)
		var travel := mm.position - _start
		if not _dragging:
			var ax: int = Gesture.axis(travel) if mo().moving(self, "@pager") else Gesture.page_axis(travel)   # (pages at rest take a touch at Gesture.PAGE_SLOP: a tap that slips sideways stays a tap; pages still sliding are caught at SLOP as before)
			if ax == Gesture.AXIS_NONE:
				return
			if ax != Gesture.AXIS_X or _covered(mm.position) or not Gesture.claim(self):
				_down = false
				return
			_begin(mm.position)
		_follow(mm.position)
		get_viewport().set_input_as_handled()

# the lift was lost (Gesture.touch_ended: the last finger is up and the pager still held the touch)
func gesture_lost() -> void:
	if _dragging:
		_down = false
		_let_go()

func _begin(at: Vector2) -> void:
	_dragging = true
	_unstage()
	mo().stop(self, "@pager")
	_start = at
	_pos0 = pos
	var here := clampi(roundi(pos), 0, _pages.size() - 1)
	var near: Array[int] = []
	for q in [here - 1, here, here + 1]:
		if q >= 0 and q < _pages.size():
			near.append(q)
	var sides: Array[int] = []
	for p in [here - 1, here + 1]:   # the neighbours a finger may pull in are built (and shown off to the side) before they show
		if p >= 0 and p < _pages.size():
			_ensure(p)
			sides.append(p)
	_drop_in(sides)
	for p in sides:
		_reveal(p)
	_height_from(near)
	Gesture.cancel_press(get_viewport())   # the button or list under the finger lets go: this touch is the pager's
	mo().tag("tab")

func _follow(at: Vector2) -> void:
	var w := maxf(size.x, 1.0)
	var x := _pos0 - (at.x - _start.x) / w
	var top := float(_pages.size() - 1)
	if x < 0.0:   # past the first or last page: rubber band
		x = -EDGE_PULL * (1.0 - 1.0 / (-x / EDGE_PULL + 1.0))
	elif x > top:
		x = top + EDGE_PULL * (1.0 - 1.0 / ((x - top) / EDGE_PULL + 1.0))
	_set_pos(x)

func _let_go() -> void:
	_dragging = false
	Gesture.release(self)
	var w := maxf(size.x, 1.0)
	var vx := _vt.velocity().x
	var here := clampi(roundi(pos), 0, _pages.size() - 1)
	var to := here
	if absf(vx) > FLICK:
		to = clampi(floori(pos) + 1 if vx < 0.0 else ceili(pos) - 1, 0, _pages.size() - 1)
	var from_p := _target
	_stamp_leaving(to)
	_ensure(to)
	_target = to
	_height_from([here, to] as Array[int])
	var s := mo().drive(self, &"pager", pos, float(to), MotionT.SETTLE, _set_pos)
	_spring = s
	if s != null:
		s.v = -vx / w
		_page_eps(s)
	if to != from_p and strip != null and is_instance_valid(strip):
		strip.current = _ids[to]
		if strip.on_pick.is_valid():
			strip.on_pick.call(_ids[to])
