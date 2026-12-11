class_name CampaignRoute
extends Control
# THE TWO CAMPAIGN ROUTE MOCK-UPS (w2_campaign, 10 Dec; PREMIUM-PLAN-2026-12-10.md B7; Rudy's play notes 10 Dec 15-16:
# he likes the planets, not the U of stages round them; a story in comic strips later). Shown by stage_map.gd in place
# of its planet view when StageMap.route_kind() says "rows" or "road"; the shipped default stays "current".
#  ROWS (Luna's idea): one planet a screen, read top to bottom. The planet, its name, then its ten stages in three
#   switchback rows (1-3 and a chest, 4-6 and a chest, 7-10 with the boss last and biggest), the third chest after
#   the boss; the road drops down the side to the next planet. Row 1 runs the other way on every second planet so
#   the road never crosses itself.
#  ROAD (ChatGPT's idea): one long road climbing from the bottom of the page through all six planets, swinging from
#   side to side; each planet stands large beside the road where it swings away, half off the edge.
#  BOTH: the three star chests are places ON the road (after stages 3, 6 and 10: the star counts they need are
#   unchanged), a story strip waits between every two planets (and an opening and a finale strip) as a reserved
#   frame over Luna's horizon of the next planet: the comic panels are painted later. No tick on a cleared stage (its
#   stars say it), locked stages simply dim, one line on a planet not reached; the bounty its own diamond.
# Everything is the page's own state and code (stage_map.gd): nodes, portraits, stage sheet, planet sheet, story
# notes, chest claims. Nothing here changes a rule. Only Luna's pictures are placed (globes, clouds, pods, bosses,
# horizons); the road, plates and frames are drawn UI.
# MOTION: the page scrolls (KineticScroll, a map's rubber band); opening lands on the stage to play; the idle loop
# only redraws the current node (its pulse, its boss stirring) and its planet's clouds; a cleared planet scrolls on
# (EDGE glide; Reduce motion: a jump).

const SIDE := 16.0
const STRIP_H := 112.0          # a story strip's frame
const ROW_GAP := 128.0          # rows: one switchback row to the next (room for a boss standing on a node)
const COL_IN := 96.0            # rows: the outer columns this far in from the edges (the turns bulge out past them)
const GLOBE_ROWS := 92.0        # rows: the planet's radius
const GLOBE_ROAD := 124.0       # road: the planet's radius (half off the edge)
const ROAD_STEP := 80.0         # road: one place to the next
const ROAD_BOSS := 46.0         # road: more room above a boss node (his portrait stands on it)
const ROAD_AMP := 70.0          # road: how far it swings either side of the middle ...
const ROAD_WIGGLE := 60.0       # ... and an S-bend on it: the road leans to the planet's side below and above it and swings wide round it
const CHEST_R := 22.0           # a chest's plate
const NOTE_OFF := 46.0          # a story face beside its stage

var m: StageMap
var kind := "rows"
var scroll: KineticScroll
var content: Control
var ink: Control                # the road, the places, the strips, the names (redrawn on a change, not every frame)
var live: Control               # the stage to play (its pulse, its boss stirring: the idle loop)
var _back: Control              # the sky and the planets' glows
var _bodies: Array[Control] = []
var _node := {}                 # stage -> its place (content coordinates)
var _chest: Array = []          # [{a, k, p}]
var _strip: Array = []          # [{i, r}]: i 0 = the opening strip, 6 = the finale, else between planet i-1 and i
var _globe: Array = []          # per planet [middle, radius]
var _path := PackedVector2Array()
var _plen: Array[float] = []    # length along the road at each of its points
var _at_l := {}                 # stage -> its length along the road
var _chest_l: Array[float] = []
var _w := 0.0
var _h := 0.0
var _sky: Array = []
var _opened := false
var _press := Vector2.ZERO

func _init(map: StageMap, k: String) -> void:
	m = map
	kind = k
	name = "RouteMock"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for a in StageData.AREAS.size():   # every planet is on one page: its globe, its bosses and its horizon
		m._preload_area(a)
	scroll = KineticScroll.new()
	scroll.name = "RouteScroll"
	scroll.edge_mode = 1
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	content = Control.new()
	content.name = "Route"
	content.mouse_filter = Control.MOUSE_FILTER_PASS   # a drag scrolls, a tap lands on a place
	content.gui_input.connect(_on_input)
	_back = _layer("Sky", _draw_back)
	content.add_child(_back)
	var sh := Shader.new()
	sh.code = StageMap.PLANET_SHADER
	for a in StageData.AREAS.size():
		var b := Control.new()
		b.name = "Globe%d" % a
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = sh
		b.material = mat
		b.draw.connect(_draw_globe.bind(a))
		_bodies.append(b)
		content.add_child(b)
	ink = _layer("Ink", _draw_ink)
	content.add_child(ink)
	live = _layer("Live", _draw_live)
	content.add_child(live)
	scroll.set_content(content)
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for i in 420:
		_sky.append([rng.randf(), rng.randf(), rng.randf()])
	resized.connect(_relayout)

func _layer(nm: String, fn: Callable) -> Control:
	var c := Control.new()
	c.name = nm
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(fn)
	return c

# ------------------------------------------------------------------ what the page asks

func node_pos(s: int) -> Vector2:
	return _node.get(s, Vector2(-999.0, -999.0))

# a story face beside its stage: toward the middle of the screen, a little up
func note_pos(s: int) -> Vector2:
	var p := node_pos(s)
	return p + Vector2(NOTE_OFF if p.x < _w * 0.5 else -NOTE_OFF, -8.0)

func idle() -> void:
	live.queue_redraw()
	var a := StageData.area_index(clampi(m.unlocked, 1, StageData.MAX_STAGE))
	if a < _bodies.size():
		_bodies[a].queue_redraw()

func redraw_all() -> void:
	_back.queue_redraw()
	ink.queue_redraw()
	live.queue_redraw()
	for b in _bodies:
		b.queue_redraw()

# a bounty on a cleared stage: a gold diamond (open: a lit core; won: dim and filled)
func bounty_mark(c: Vector2, won: bool) -> void:
	var cv := m._cv
	var r := 8.0
	var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
	cv.draw_colored_polygon(pts, Color(StageMap.NIGHT, 0.96))
	var edge := pts.duplicate()
	edge.append(pts[0])
	if won:
		var inner := PackedVector2Array()
		for q in pts:
			inner.append(c + (q - c) * 0.62)
		cv.draw_colored_polygon(inner, Color(StageMap.GOLD, 0.55))
		cv.draw_polyline(edge, Color(StageMap.GOLD, 0.45), 1.4, true)
	else:
		Backdrop.soft_glow(cv, c, 16.0, Color(StageMap.GOLD, 0.22))
		cv.draw_polyline(edge, StageMap.GOLD, 2.0, true)
		cv.draw_circle(c, 2.6, StageMap.GOLD)

# the stage to scroll to on opening: the one to play (all cleared: the last)
func _focus_stage() -> int:
	return StageData.MAX_STAGE if m._all_done else clampi(m.unlocked, 1, StageData.MAX_STAGE)

# where the page stands to show stage s: its planet in view too when both fit (rows: the planet at the top; road: the
# planet's middle at the foot), else the stage a little above the middle
func _scroll_for(s: int) -> float:
	var vh := scroll.size.y
	var p := node_pos(s)
	var a := StageData.area_index(s)
	if a >= _globe.size():
		return p.y - vh * 0.55
	var gc: Vector2 = _globe[a][0]
	var gr: float = _globe[a][1]
	if kind == "rows":
		var top := gc.y - gr - 18.0
		return top if p.y - top < vh - 150.0 else p.y - vh * 0.55
	var t := gc.y + gr + 24.0 - vh   # (the whole globe above the foot, not cut in half by it: rv_w2_campaign)
	if p.y < t + 130.0 or p.y > t + vh - 90.0:
		return p.y - vh * 0.5
	return t

func scroll_to_area(a: int, animated: bool) -> void:
	var s := a * 10 + 1
	if StageData.area_index(_focus_stage()) == a:
		s = _focus_stage()
	scroll.scroll_to(_scroll_for(s), animated)

# ------------------------------------------------------------------ the layout

func _relayout() -> void:
	var w := size.x
	if w <= 0.0 or is_equal_approx(w, _w):
		return
	_w = w
	_node.clear()
	_chest.clear()
	_strip.clear()
	_globe.clear()
	_path = PackedVector2Array()
	_plen.clear()
	_at_l.clear()
	_chest_l.clear()
	if kind == "road":
		_lay_road()
	else:
		_lay_rows()
	content.custom_minimum_size = Vector2(0.0, _h)
	for a in _bodies.size():
		var g: Array = _globe[a]
		var r: float = g[1]
		var c: Vector2 = g[0]
		_bodies[a].position = c - Vector2(r, r) * 1.05
		_bodies[a].size = Vector2(r, r) * 2.1
		_tint(a)
	redraw_all()
	if not _opened:
		_opened = true
		_open_scroll.call_deferred()

# one more place on the road: a stage (v > 0, the planet's 1..10) or a chest (v < 0: -1, -2, -3)
func _place(a: int, v: int, p: Vector2) -> void:
	_go_to(p)
	if v > 0:
		_node[a * 10 + v] = p
		_at_l[a * 10 + v] = _plen[_plen.size() - 1]
	else:
		_chest.append({"a": a, "k": -v - 1, "p": p})
		_chest_l.append(_plen[_plen.size() - 1])

func _go_to(p: Vector2) -> void:
	var l := 0.0
	if not _path.is_empty():
		l = _plen[_plen.size() - 1] + _path[_path.size() - 1].distance_to(p)
	_path.append(p)
	_plen.append(l)

# ROWS: top to bottom; a strip, the planet and its name, three rows, the chest after the boss
func _lay_rows() -> void:
	var cols: Array[float] = []
	for i in 4:
		cols.append(lerpf(COL_IN, _w - COL_IN, float(i) / 3.0))
	var y := 14.0
	var seq := [[1, 2, 3, -1], [4, 5, 6, -2], [7, 8, 9, 10]]
	for a in StageData.AREAS.size():
		_strip.append({"i": a, "r": Rect2(SIDE, y, _w - 2.0 * SIDE, STRIP_H)})
		y += STRIP_H + 22.0
		var ltr := a % 2 == 0   # row 1 runs left to right on planets 1, 3, 5 (the road comes down on that side)
		var gr := GLOBE_ROWS
		var gc := Vector2(_w * 0.5 + (22.0 if ltr else -22.0), y + gr)
		_globe.append([gc, gr])
		y = gc.y + gr + 132.0   # (its name block under it)
		for ri in 3:
			var fwd: bool = ltr if ri % 2 == 0 else not ltr
			var last := Vector2.ZERO
			for ci in 4:
				var x: float = cols[ci] if fwd else cols[3 - ci]
				last = Vector2(x, y)
				_place(a, int(seq[ri][ci]), last)
			if ri < 2:   # the turn: a half circle out past the end column, down to the next row
				var out := 1.0 if fwd else -1.0
				var rr := ROW_GAP * 0.5
				for j in range(1, 12):
					var ang := -PI * 0.5 + PI * float(j) / 12.0
					_go_to(Vector2(last.x + out * cos(ang) * rr * 0.7, last.y + rr + sin(ang) * rr))
				y += ROW_GAP
		y += 92.0
		var bx: float = cols[3] if ltr else cols[0]
		_place(a, -3, Vector2(bx, y))   # the third chest under the boss: the road then drops to the next planet
		y += 64.0
	_strip.append({"i": StageData.AREAS.size(), "r": Rect2(SIDE, y, _w - 2.0 * SIDE, STRIP_H)})
	_h = y + STRIP_H + 40.0

# ROAD: bottom to top; it swings right on planets 1, 3, 5 and left on 2, 4, 6, crossing the middle at each strip
func _lay_road() -> void:
	var n := StageData.AREAS.size()
	var sec := 60.0 + 12.0 * ROAD_STEP + 2.0 * ROAD_BOSS + 60.0 + STRIP_H   # one planet, strip middle to strip middle
	var u0 := 40.0 + STRIP_H * 0.5    # the opening strip's middle (u = up from the page's foot)
	_h = u0 + sec * float(n) + STRIP_H * 0.5 + 60.0
	var seq := [1, 2, 3, -1, 4, 5, 6, -2, 7, 8, 9, 10, -3]
	for i in n + 1:
		var um := u0 + sec * float(i)
		_strip.append({"i": i, "r": Rect2(SIDE, _h - um - STRIP_H * 0.5, _w - 2.0 * SIDE, STRIP_H)})
	_go_to(_road_at(u0, u0, sec))
	for a in n:
		var ua := u0 + sec * float(a)
		var u := ua + STRIP_H * 0.5 + 60.0
		var pu := ua
		for v in seq:
			_road_to(pu, u, ua, sec)
			_place(a, int(v), _road_at(u, ua, sec))
			pu = u
			u += ROAD_STEP + (ROAD_BOSS if (int(v) == 5 or int(v) == 10) else 0.0)
		_road_to(pu, ua + sec, ua, sec)
		var right := a % 2 == 0   # the road swings right: the planet stands on the left
		var gr := GLOBE_ROAD
		var gx := gr * 0.5 if right else _w - gr * 0.5
		_globe.append([Vector2(gx, _h - (ua + sec * 0.5) - 10.0), gr])

func _road_at(u: float, ua: float, sec: float) -> Vector2:
	var f := clampf((u - ua) / sec, 0.0, 1.0)
	var a := int(round((ua - (40.0 + STRIP_H * 0.5)) / sec))
	var side := 1.0 if a % 2 == 0 else -1.0
	return Vector2(_w * 0.5 + side * (ROAD_AMP * sin(PI * f) - ROAD_WIGGLE * sin(3.0 * PI * f)), _h - u)

# the road's points between two heights (a smooth curve, then the place itself is appended)
func _road_to(from_u: float, to_u: float, ua: float, sec: float) -> void:
	var steps := maxi(2, int((to_u - from_u) / 8.0))
	for j in range(1, steps):
		_go_to(_road_at(lerpf(from_u, to_u, float(j) / float(steps)), ua, sec))

# ------------------------------------------------------------------ drawing

func _tint(a: int) -> void:
	var mat := _bodies[a].material as ShaderMaterial
	if mat == null:
		return
	var st := m._pstate(a)
	mat.set_shader_parameter("desat", 0.78 if st == 0 else 0.0)
	mat.set_shader_parameter("bright", 0.42 if st == 0 else 1.0)
	mat.set_shader_parameter("wash", Color(0, 0, 0, 0))

func _draw_back() -> void:
	if _h <= 0.0:
		return
	for dt in _sky:
		var dp := Vector2(float(dt[0]) * _w, float(dt[1]) * _h)
		_back.draw_circle(dp, 0.6 + 1.0 * float(dt[2]), Color(0.75, 0.82, 1.0, 0.1 + 0.3 * float(dt[2])))
	for a in _globe.size():
		var c: Vector2 = _globe[a][0]
		var r: float = _globe[a][1]
		var st := m._pstate(a)
		if st == 2:
			Backdrop.soft_glow(_back, c, r * 1.34, Color(StageMap.WARM, 0.2))
			_back.draw_arc(c, r + 4.5, 0.0, TAU, 96, Color(StageMap.WARM, 0.55), 2.0, true)
		elif st == 1:
			Backdrop.soft_glow(_back, c, r * 1.32, Color(m._area_col(a), 0.18))

func _draw_globe(a: int) -> void:
	var cv := _bodies[a]
	var body: Texture2D = m._tex.get("body_%d" % a)
	if body == null:
		return
	var r: float = _globe[a][1]
	var c := cv.size * 0.5
	var sc := r * 2.0 / StageMap.BODY_PX
	var bs := Vector2(body.get_size()) * sc
	cv.draw_texture_rect(body, Rect2(c - bs * 0.5, bs), false)
	var cl: Texture2D = m._tex.get("clouds_%d" % a)
	if cl != null:
		var cs := Vector2(cl.get_size()) * sc
		cv.draw_set_transform(c, m.t * 0.035 + float(a) * 1.3, Vector2.ONE)
		cv.draw_texture_rect(cl, Rect2(-cs * 0.5, cs), false, Color(1, 1, 1, StageMap.CLOUD_A))
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _cur() -> int:
	return -1 if m._all_done else m.unlocked

func _draw_ink() -> void:
	if _path.size() < 2:
		return
	m._cv = ink
	_draw_road()
	for sp in _strip:
		_draw_strip(int(sp.i), sp.r)
	for i in _chest.size():
		_draw_chest(_chest[i])
	var cur := _cur()
	for s in _node:
		if int(s) != cur:
			m._draw_node(int(s))
	for n in m._notes:
		m._draw_note(n)
	for a in _globe.size():
		_draw_name(a)

func _draw_live() -> void:
	var cur := _cur()
	if cur < 1 or not _node.has(cur):
		return
	m._cv = live
	m._draw_node(cur)

# the road: a soft dark bed, then travelled = the world's cyan, the stretch into the stage to play = gold, ahead = dashes
func _draw_road() -> void:
	ink.draw_polyline(_path, Color(0.0, 0.0, 0.0, 0.32), 20.0, true)
	ink.draw_polyline(_path, Color(1, 1, 1, 0.035), 12.0, true)
	var cur := _cur()
	var l_cur := 1e12
	var l_prev := 1e12
	if cur > 0 and _at_l.has(cur):
		l_cur = _at_l[cur]
		l_prev = 0.0
		for l in _at_l.values():
			if float(l) < l_cur:
				l_prev = maxf(l_prev, float(l))
		for l in _chest_l:
			if l < l_cur:
				l_prev = maxf(l_prev, l)
	var col := StageMap.CYAN
	for i in _path.size() - 1:
		var a := _path[i]
		var b := _path[i + 1]
		if _plen[i + 1] <= l_prev + 0.01:
			ink.draw_line(a, b, Color(col, 0.16), 9.0, true)
			ink.draw_line(a, b, Color(col, 0.8), 3.0, true)
		elif _plen[i + 1] <= l_cur + 0.01:
			ink.draw_line(a, b, Color(StageMap.GOLD, 0.16), 9.0, true)
			ink.draw_line(a, b, Color(StageMap.GOLD, 0.92), 3.0, true)
		else:
			_dash(a, b, _plen[i])

# a dashed stretch, the dashes running on from one point to the next (by the length along the road)
func _dash(a: Vector2, b: Vector2, l0: float) -> void:
	var d := a.distance_to(b)
	if d <= 0.01:
		return
	var step := 11.0
	var t0 := fposmod(-l0, step * 2.0)
	var tt := t0 - step * 2.0
	while tt < d:
		var s0 := maxf(tt, 0.0)
		var s1 := minf(tt + step, d)
		if s1 > s0:
			ink.draw_line(a.lerp(b, s0 / d), a.lerp(b, s1 / d), Color(1, 1, 1, 0.22), 2.2, true)
		tt += step * 2.0

# A STAR CHEST on the road: Luna's pod on a dark plate, its star mark under it; opened = dim with a tick, ready = lit gold
# (tap it), still to earn = quiet; a planet not reached = grey
func _draw_chest(c: Dictionary) -> void:
	var a := int(c.a)
	var k := int(c.k)
	var p: Vector2 = c.p
	var taken := int(m._taken[a]) if a < m._taken.size() else 0
	var earned := int(m._earned[a]) if a < m._earned.size() else 0
	var lit := m._pstate(a) > 0
	var key := String(StageMap.POD_KEYS[k])
	var ready := lit and k >= taken and k < earned
	var sz := 34.0 + 4.0 * k
	if ready:
		Backdrop.soft_glow(ink, p, sz * 1.25, Color(StageMap.GOLD, 0.4))
	ink.draw_circle(p, CHEST_R + 2.0 * k, Color(StageMap.NIGHT, 0.94))
	ink.draw_arc(p, CHEST_R + 2.0 * k, 0.0, TAU, 40, Color(StageMap.GOLD, 0.9) if ready else Color(1, 1, 1, 0.22 if lit else 0.12), 2.0 if ready else 1.2, true)
	var tex: Texture2D = m._tex.get(("pod_open_" if (lit and k < taken) else "pod_") + key)
	if tex != null:
		var mod := Color.WHITE
		if not lit:
			mod = Color(0.3, 0.32, 0.38, 0.8)
		elif k < taken:
			mod = Color(0.55, 0.58, 0.66, 0.9)
		elif not ready:
			mod = Color(0.62, 0.65, 0.74, 1.0)
		var big := sz * (1.12 if ready else 1.0)
		ink.draw_texture_rect(tex, Rect2(p.x - big * 0.5, p.y - big * 0.5 - 2.0, big, big), false, mod)
	if lit and k < taken:
		m._tick(p + Vector2(sz * 0.38, -sz * 0.3), 6.5)
	var lab := str(int(Campaign.STAR_MARKS[k]))
	var ly := p.y + CHEST_R + 2.0 * k + 14.0
	m._star(Vector2(p.x - 9.0, ly - 4.0), 5.0, lit and k < earned)
	ink.draw_string(m._title_font, Vector2(p.x - 2.0, ly + 1.0), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, StageMap.GOLD if lit else Color(StageMap.MUTED, 0.5))

# A STORY STRIP (reserved): a frame over Luna's horizon of the planet it leads to, three empty comic panels in it. The
# opening strip before planet 1, one at each planet change, the finale after planet 6. Painted later (SETTLED 10 Dec 14).
func _draw_strip(i: int, r: Rect2) -> void:
	var n := StageData.AREAS.size()
	var a := clampi(i, 0, n - 1)
	var reached := i == 0 or (m._pstate(mini(i, n - 1)) > 0 and (i < n or m._all_done))
	var sb := m._deep_sb
	sb.bg_color = Color(0.015, 0.025, 0.06, 0.97)
	sb.border_color = Color(1, 1, 1, 0.14)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(14)
	ink.draw_style_box(sb, r)
	var pt: Texture2D = m._tex.get("planet_%d" % a)
	if pt != null:
		var ts: Vector2 = pt.get_size()
		var sw := ts.x * 0.92
		var shh := sw * r.size.y / r.size.x
		var src := Rect2((ts.x - sw) * 0.5, clampf(ts.y * 0.52 - shh * 0.5, 0.0, ts.y - shh), sw, shh)
		ink.draw_texture_rect_region(pt, r.grow(-3.0), src, Color(0.42, 0.45, 0.55, 0.85) if reached else Color(0.16, 0.18, 0.24, 0.85))
	# three panels, a comic's gutters between them
	var inner := r.grow(-12.0)
	inner.position.y += 14.0
	inner.size.y -= 14.0
	var pw := (inner.size.x - 2.0 * 8.0) / 3.0
	for k in 3:
		var pr := Rect2(inner.position.x + float(k) * (pw + 8.0), inner.position.y, pw, inner.size.y)
		ink.draw_rect(pr, Color(0.0, 0.0, 0.0, 0.28))
		ink.draw_rect(pr, Color(1, 1, 1, 0.3 if reached else 0.14), false, 1.5)
	var title := "OPENING" if i == 0 else ("FINALE" if i >= n else "STORY  ·  TO %s" % String(StageData.AREAS[a].name).to_upper())
	ink.draw_string(m._font, Vector2(r.position.x + 14.0, r.position.y + 17.0), title, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 28.0, 11, Color(StageMap.CYAN, 0.85) if reached else Color(StageMap.MUTED, 0.6))
	ink.draw_string(m._font, Vector2(r.position.x + 14.0, r.position.y + 17.0), "comic strip later", HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 28.0, 11, Color(StageMap.MUTED, 0.6))

# a planet's name: PLANET n, its name, its tag and its stars (a planet not reached: the one line that opens it). Rows:
# under the planet; road: beside it, on the open side
func _name_box(a: int) -> Rect2:
	var c: Vector2 = _globe[a][0]
	var r: float = _globe[a][1]
	if kind == "rows":
		return Rect2(SIDE, c.y + r + 14.0, _w - 2.0 * SIDE, 90.0)
	var left := c.x < _w * 0.5
	return Rect2(SIDE if left else _w * 0.5 - 6.0, c.y - r - 100.0, _w * 0.5 - 10.0, 90.0)   # (above it: the road is read upward)

func _draw_name(a: int) -> void:
	var b := _name_box(a)
	var al := HORIZONTAL_ALIGNMENT_CENTER
	if kind == "road":
		al = HORIZONTAL_ALIGNMENT_LEFT if b.position.x < _w * 0.25 else HORIZONTAL_ALIGNMENT_RIGHT
	var st := m._pstate(a)
	var col := m._area_col(a)
	var y := b.position.y + 14.0
	if st == 0 and a > 0:
		var line := m._land_line(a)
		ink.draw_string(m._font, Vector2(b.position.x, y), line, al, b.size.x, 12, UIKit.TEXT)
		var lw := m._font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var lx := b.position.x - 12.0
		if al == HORIZONTAL_ALIGNMENT_CENTER:
			lx = b.position.x + (b.size.x - lw) * 0.5 - 12.0
		elif al == HORIZONTAL_ALIGNMENT_RIGHT:
			lx = b.end.x - lw - 12.0
		UIStates.lock(ink, Vector2(lx + 4.0, y - 4.0), 12.0, Color(1, 1, 1, 0.75))
	else:
		ink.draw_string(m._font, Vector2(b.position.x, y), "PLANET %d" % (a + 1), al, b.size.x, 12, col)
	var nm := String(StageData.AREAS[a].name).to_upper()
	var fs := 25
	while fs > 15 and m._title_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > b.size.x:
		fs -= 1
	ink.draw_string(m._title_font, Vector2(b.position.x, y + 28.0), nm, al, b.size.x, fs, Color(1, 1, 1, 1.0 if st > 0 else 0.62))
	ink.draw_string(m._font, Vector2(b.position.x, y + 47.0), m._tag(a), al, b.size.x, 13, Color(StageMap.MUTED, 1.0 if st > 0 else 0.7))
	if st > 0 and not m.elite:
		var have := int(m._pstars[a]) if a < m._pstars.size() else 0
		var txt := "%d / 30" % have
		var tw := m._title_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 16.0
		var x0 := b.position.x
		if al == HORIZONTAL_ALIGNMENT_CENTER:
			x0 = b.position.x + (b.size.x - tw) * 0.5
		elif al == HORIZONTAL_ALIGNMENT_RIGHT:
			x0 = b.end.x - tw
		m._cv = ink
		m._star(Vector2(x0 + 6.0, y + 64.0), 6.0, true)
		ink.draw_string(m._title_font, Vector2(x0 + 16.0, y + 69.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, StageMap.GOLD)

# ------------------------------------------------------------------ taps

func _on_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or (ev as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	var mb := ev as InputEventMouseButton
	if mb.pressed:
		_press = mb.global_position
		return
	if mb.global_position.distance_to(_press) >= Gesture.SLOP or scroll.is_catching() or m._card_open():
		return
	tap_at(mb.position)

# a tap at a point of the route (content coordinates): a chest, a story face, a stage, then a planet or its name
func tap_at(at: Vector2) -> void:
	for c in _chest:
		if at.distance_to(c.p) < CHEST_R + 10.0:
			var a := int(c.a)
			Sfx.play("tap")
			var k := int(c.k)   # (only a READY chest opens: an opened one or one still to earn shows the planet; rv_w2_campaign)
			if m._pstate(a) > 0 and k >= int(m._taken[a]) and k < int(m._earned[a]):
				m._claim_chest(a)
			else:
				m._open_planet(a)
			return
	for n in m._notes:
		if at.distance_to(note_pos(int(n.s))) < StageMap.NOTE_R + 8.0:
			m._open_note(int(n.a), int(n.i))
			return
	var s := stage_at(at)
	if s > 0:
		m._tap_stage(s)
		return
	for a in _globe.size():
		if at.distance_to(_globe[a][0]) < float(_globe[a][1]) or _name_box(a).has_point(at):
			Sfx.play("tap")
			m._open_planet(a)
			return

func stage_at(at: Vector2) -> int:
	var best := 0
	var best_d := 1e9
	for sv in _node:
		var s := int(sv)
		var p: Vector2 = _node[sv]
		if absf(p.y - at.y) > 140.0:
			continue
		var hit := at.distance_to(p) < maxf(StageMap.NODE_HIT, m._node_r(s) + 6.0)
		if not hit and s == _cur():   # its PLAY chip
			hit = Rect2(p.x - 32.0, p.y + m._node_r(s) + 2.0, 64.0, 30.0).has_point(at)
		if not hit and StageData.boss_kind(s) != "":
			hit = m._portrait_rect(s).grow(4.0).has_point(at)
		if hit and at.distance_to(p) < best_d:
			best_d = at.distance_to(p)
			best = s
	return best

# the first place: the stage to play in view (after the list has its size)
func _open_scroll() -> void:
	if is_inside_tree():
		scroll.scroll_to(_scroll_for(_focus_stage()), false)
