class_name StageMap
extends Control
# THE ROUTE MOCK-UPS (w2_campaign, 10 Dec; PREMIUM-PLAN B7): ROUTE picks the route. "current" = this page as below (the
# shipped game); "rows" (three rows a planet) and "road" (one long road) are campaign_route.gd, for Rudy to pick by
# looking. A test build (not BuildInfo.store()) can show a mock-up: Settings > Dev mode > Campaign route (save
# "dev_route"), or the root meta "campaign_route" (captures). Elite always keeps the current page.
# THE CAMPAIGN AS PLANETS (SETTLED-2026-12-07.md "CAMPAIGN AS PLANETS", Rudy's idea of 7 Dec night; replaces the
# sixty-platform scroll of 2026-11-30 and the System ring). Opened from Home's Map chip, Home's stage name, Modes'
# Campaign banner and Elite Campaign; Back as before.
# THE PAGE opens on the player's CURRENT planet (Home law: no extra tap on the main path): the planet big in the upper
# half (Luna's Expedition planet bodies, planets/exp_<n>_body.png + its clouds, the same body each Campaign planet has
# for the Home crown: BODY_FOR = tools/cut_planet_crowns.gd BODY_FOR), the previous planet small in the top-left
# corner, the next small in the top-right; a tap on either, or a sideways swipe, glides between the six planets. This
# IS the System view (no separate ring).
# THE ROUTE: the planet's ten stages as nodes on an arc AROUND its rim and across the lower foreground, never over its
# bright face; the line between them is drawn here. The arc's two high points carry the bigger nodes, stage 5 (the
# mini-boss) on the left and stage 10 (the boss) on the right, with their portraits standing on them. The route starts
# at the landing at its foot: stages 1-5 climb the left side, 6-10 the right. The state language of the shared kit
# (ui_states.gd): done = filled with a tick, next = the ONE pulsing node (with PLAY under it), locked = dark with a
# padlock; the stage picked for Home wears the cool SELECTED ring. Stars under a cleared node, the bounty medal on its
# shoulder, the commander's face beside stages 1, 5 and 10 when a story note is open (a fresh one gold with a "!").
# Under the planet: PLANET n, its name, its tag (and Heat on a cleared planet, or "Clear <boss> to land here" on one
# not reached). At the foot: its stars as a bar with the three star chests standing on it (a ready one lit gold: tap).
# A tap on a node = the stage sheet; on the planet or its name = the planet sheet.
# STATES as code tints of the same bodies (PLANET_SHADER): a future planet dimmed and desaturated; the current one in
# full colour; a cleared one in full colour with a warm glow ring; Elite = a purple-night wash over all six.
# BEATING STAGE 10: on the next visit a "planet cleared" moment (the kit's achievement tier), then the view glides to
# the next planet, which lights up (its dark look brightens into full colour). Once per planet: Campaign's visit mark.
# MOTION (the kit's tiers): idle only on the star (the planet's cloud ring turning, the next node's outline), slow,
# parked after a while and never in Battery saver; taps answer at once; the glide is the page's one big move.
# Rules live in campaign.gd (stars, chests, story notes); nothing here changes them.
# ELITE (root meta "campaign_elite", or the pills at the top): the same planets up to your Elite stage, washed purple,
# no stars or chests; PLAY starts the stage on Elite.

const ROUTE := "current"      # "current" | "rows" | "road" (see the top)
const ROUTES := ["current", "rows", "road"]
const SIDE := 16.0            # the page margin (the same on every page)
const CYAN := Color(0.31, 0.88, 1.0)   # the WORLD light of the planet arc (the done nodes): kept (tokens 8 Dec: "if it glows inside the world it is the world's light"); the page chrome uses UIKit.CYAN
const GOLD := UIKit.GOLD   # (tokens: action gold)
const ELITE := Color(0.73, 0.6, 1.0)
const MUTED := UIKit.SOFT   # (tokens: secondary text)
const GREEN := UIKit.T_UPGRADE
const BOSS_COL := Color(1.0, 0.42, 0.34)
const MINI_COL := Color(1.0, 0.64, 0.34)
const NIGHT := Color(0.025, 0.04, 0.09)
const WARM := Color(1.0, 0.72, 0.38)     # a cleared planet's glow ring
const POD_KEYS := ["u", "e", "l"]   # the three star chests of a planet: Luna's supply pods, small to grand
const GOALS := ["Clear the stage", "Base hull above half", ""]   # the three stars (battle _objectives); the third is Promotion.untouched_text() (was "Take no damage")
# each Campaign planet -> the body of Luna's Expedition planets it wears (the same as the Home and fight crowns:
# tools/cut_planet_crowns.gd BODY_FOR; the quick check keeps the two equal)
const BODY_FOR := {"hive": 7, "scrap": 5, "magma": 2, "crystal": 4, "plasma": 10, "sentinel": 12}
const BODY_PX := 560.0        # the globe's width on planets/exp_<n>_body.png (tools/cut_exp_planets.gd BODY_PX)
const CLOUD_A := 0.5          # her cloud ring over the globe: half seen (as the Expedition picker)
const HEAT_BADGE_PX := 52.0   # the Heat sheet's two badges (key lunaart: showcase size)
const SMALL_R := 38.0         # a neighbour planet in the top corner
const NODE_R := 19.0          # a stage node
const BOSS_R := 25.0          # the stage 5 and stage 10 nodes
const NODE_HIT := 26.0        # a node answers this far from its middle (a 52 px target)
const PORTRAIT_MINI := 58.0   # the mini-boss standing on stage 5
const PORTRAIT_BOSS := 70.0   # the boss standing on stage 10
const PORTRAIT_W := 76.0      # never wider than this
const ARC_FROM := 192.0       # the route, in degrees round the planet (0 = right, 90 = down): the left high point ...
const ARC_TO := -12.0         # ... to the right high point, through the foreground
const FOOT_H := 96.0          # the star bar and its chests, over the gesture strip
const GESTURE_PAD := 28.0
const BAR_END_IN := 40.0      # the star bar ends this far in from the right edge (the 30-star pod stands on its end)
const BAR_X := 148.0          # and starts here (the replay button and the star count are before it)
const NOTE_R := 17.0          # the commander's face beside a stage
const FLICK := 400.0          # u/s: a swipe let go faster than this goes one planet on (as the Expedition picker)
const LIGHT_S := 0.9          # the next planet lights up over this long after the glide ...
const LIGHT_SPRING := Vector2(55, 1.0)   # ... on a slow VALUE-like spring (Motion's (k, z); VALUE's k 300 settles in 0.38 s)
const PLANET_SHADER := "shader_type canvas_item;
// a Campaign planet's state as a tint of Luna's body (stage_map.gd): desat = how much of its colour goes, bright =
// how lit it is, wash = the Elite purple-night (rgb) and how much of it (a)
uniform float desat = 0.0;
uniform float bright = 1.0;
uniform vec4 wash : source_color = vec4(0.0, 0.0, 0.0, 0.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 rgb = mix(c.rgb, vec3(l), desat) * bright;
	rgb = mix(rgb, vec3(l * bright * 1.7) * wash.rgb, wash.a);
	COLOR = vec4(rgb, c.a);
}"

var unlocked := 1
var _cleared := 0   # stages really cleared on this ladder: past the last one `unlocked` stays at 60 (night round 4)
var _all_done := false   # the WHOLE ladder is cleared (stage 60 won): no current stage, no PLAY. NOT when Elite only waits on Standard (round 4 review)
var _bounty_won := {}            # stages whose bounty is won (the medal on the route)
var selected := 1
var stars := {}
var elite := false
var t := 0.0                     # the idle clock (runs only while the kit's idle loop runs)
var _k := UIStates.PARKED        # the NEXT node's pulse
var _lite := false
var _top_h := 64.0
var _safe_t := 0.0   # the cutout at the top of the screen (status bar, camera hole)
var _view: Control               # the page under the top bar
var _bg: Control                 # its sky: stars and the planets' glows
var _bodies: Array[Control] = [] # per planet: its globe and clouds (each with its own tint)
var _overlays: Array[Control] = [] # per planet: its route, its name and its star bar
var _prev_btn: Button
var _next_btn: Button
var _card_layer: Control = null  # the open sheet (stage card, story note): the house sheet, UIKit.sheet_frame
var _dbg_no_note := 0             # capture: CAP_SET="_dbg_no_note=1" keeps the unread story note shut
var _font: Font = preload("res://fonts/inter_text.tres")
var _title_font: Font = preload("res://fonts/oxanium_heavy.tres")
var _tex := {}
var _play_sb: StyleBoxFlat
var _deep_sb: StyleBoxFlat        # one box, re-tinted for every plate the page draws
var _foe_done := {}               # planets whose bug pictures are loaded (_preload_area)
var _dip_s := 0                   # the node a finger just tapped (it dips)
var _dip_ms := -9999
var _dip_n := 0
var _d := {}                     # the save, as read when the page opened (re-read after a claim or a note)
var _pstars: Array = []          # stars earned per planet
var _taken: Array = []           # star chests taken per planet
var _earned: Array = []
var _notes: Array = []           # [{a, i, s, fresh, tex}]
var _area := 0                   # the planet on show
var _pos := 0.0                  # where the row of planets stands (a planet index; between two while it glides)
var _g := {}                     # the layout (_layout)
var _light_a := -1               # the planet lighting up after the "planet cleared" glide ...
var _light_k := 1.0              # ... and how far (0 = its dark look, 1 = full colour)
var _sky_dots: Array = []
var _down := false               # the sideways swipe (as the Expedition picker)
var _drag := false
var _from := Vector2.ZERO
var _pos0 := 0.0
var _vt := VelocityTracker.new()
var _press_pos := Vector2.ZERO
var _route: CampaignRoute = null  # a route mock-up in place of the planet view (ROUTE), null = the current page

# the route this visit shows: a capture's root meta, else a test build's Settings pick, else ROUTE; Elite = current
static func route_kind(save: Dictionary, root: Node, on_elite: bool) -> String:
	var rk := String(root.get_meta("campaign_route", "")) if root != null else ""
	if rk == "" and not BuildInfo.store():
		rk = String(save.get("dev_route", ""))
	if not ROUTES.has(rk):
		rk = ROUTE
	return "current" if on_elite else rk

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_d = Progress.read()
	if Promotion.etrial_restore(_d):   # the hero an element trial borrowed goes back on duty before a stage is played
		Progress.write(_d)
	DevTools.on = bool(_d.get("dev_mode", false))   # before the gates (dev mode opens every stage)
	_lite = Perf.lite() or Perf.read(_d) == "saver"
	var root := get_tree().root
	var elite_open: bool = DevTools.on or (Unlocks.open(_d, "elite") and Turrets.pilot_level(int(_d.get("pilot_xp", 0))) >= 10)
	elite = elite_open and bool(root.get_meta("campaign_elite", false))
	unlocked = StageData.elite_top(_d) if elite else StageData.stage_top(_d)   # dev mode: every stage
	_cleared = (unlocked - 1) if DevTools.on else mini((int(_d.get("elite_unlocked", 1)) if elite else int(_d.get("stage_unlocked", 1))) - 1, StageData.MAX_STAGE)
	_all_done = not DevTools.on and _cleared >= StageData.MAX_STAGE
	for bs in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
		if Bounties.done(_d, bs):
			_bounty_won[bs] = true
	selected = clampi(int(_d.get("selected_stage", 1)), 1, unlocked)
	var s = _d.get("stars", {})
	stars = s if typeof(s) == TYPE_DICTIONARY else {}
	# which planet it opens on: the current one (dev mode: the stage picked's; all cleared: the last); Home's "Heat N is
	# open" line: that planet with its Heat sheet up (overnight modes review, finding 2); a planet cleared since the last
	# visit: that planet first, for its moment, then the glide on
	var heat_a := int(root.get_meta("campaign_heat", -1))
	if root.has_meta("campaign_heat"):
		root.remove_meta("campaign_heat")
	_area = _home_area()
	if heat_a >= 0 and not _heat_on(heat_a):
		heat_a = -1
	var just := -1 if (elite or heat_a >= 0 or DevTools.on) else just_cleared(_d)
	if heat_a >= 0:
		_area = heat_a
	elif just >= 0:
		_area = just
		if _dbg_no_note == 0 and just < StageData.AREAS.size() - 1:   # the next planet waits dark until the glide lights it
			_light_a = just + 1
			_light_k = 0.0
	_pos = float(_area)
	_load_art()
	var bg := UIKit.page_bg(_area_col(_area), Vector2(0.5, 0.3))
	add_child(bg)
	_safe_t = SafeAreaMargin.top_inset(get_viewport())   # (2026-12-02 audit: the bar sat under the status bar and camera hole)
	_top_h = (108.0 if elite_open else 64.0) + _safe_t
	_build_view()
	var rk := route_kind(_d, root, elite)
	if rk != "current":   # a mock-up: the planet view stays built (hidden) so the page's code paths stay as they are
		_view.visible = false
		_route = CampaignRoute.new(self, rk)
		_route.offset_top = _top_h
		add_child(_route)
	_build_top(elite_open)
	if not elite:
		_build_replay()
	_refresh_marks()
	await get_tree().process_frame
	_layout()
	_paint(_pos)
	_show(_area, false)
	UIStates.idle(self, _idle_tick, _idle_park)   # the star's idle life (the clouds, the next node): parks, off in Battery saver
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)
	if heat_a >= 0:
		# after the fade-in: the sheet's dim blurs its own copy of the screen, and a copy taken at once was black
		await get_tree().create_timer(0.3).timeout
		if is_inside_tree() and not _card_open():
			_open_heat(heat_a)
		return   # (no hint, moment or story note on top of the sheet: they wait for a later visit)
	# THE STORY (Rudy's phone notes 7 Dec, Modes 7: "the story pops up every time I open Campaign"): only a FRESH note
	# (opened since the last visit) opens by itself, once; the older unread ones are marked read and stay on the route
	# as faces to tap (Campaign.visit). The replay button in the corner opens the latest note again.
	var fresh: Array = []
	if not elite:
		var vd := Progress.read()
		fresh = Campaign.visit(vd)
		Progress.write(vd)
		_refresh_marks()
	if just >= 0 and _dbg_no_note == 0:   # PLANET CLEARED: the moment, the glide, the next planet lights up
		await get_tree().create_timer(0.35).timeout
		if not is_inside_tree():
			return
		await _planet_cleared(just)
		if not is_inside_tree():
			return
	elif not elite and fresh.is_empty():   # not on top of a story message
		Hints.show(self, ["campaign", "bounty"])
	if not fresh.is_empty():
		await get_tree().create_timer(0.7).timeout
		if is_inside_tree() and not _card_open() and _dbg_no_note == 0:
			_open_note(int(fresh[0]), int(fresh[1]))

# the planet the page opens on when nothing special waits
func _home_area() -> int:
	if _all_done:
		return StageData.AREAS.size() - 1
	return StageData.area_index(selected if DevTools.on else unlocked)

# THE PLANET CLEARED SINCE THE LAST VISIT (its moment plays once): the newest planet whose boss stage was won after the
# map was last opened, -1 = none. Campaign's visit mark "seen_upto" is the save's stage_unlocked at the last visit; a
# save that never kept one (older than the mark, or never on the map) gets the moment only for the first planet, and
# only right after it (so an old save never sees old moments again).
static func just_cleared(save: Dictionary) -> int:
	var top := int(save.get("stage_unlocked", 1))
	var cs = save.get("campaign", {})
	var kept: bool = typeof(cs) == TYPE_DICTIONARY and (cs as Dictionary).has("seen_upto")
	var prev := Campaign.seen_upto(save) if kept else (1 if top <= 11 else top)
	for a in range(StageData.AREAS.size() - 1, -1, -1):
		var boss := a * 10 + 10
		if prev <= boss and boss < top:
			return a
	return -1

# a planet's bug pictures (its five faces and both bosses) and Luna's horizon of it (the planet sheet), loaded OUTSIDE
# draw: for the planet on show and its neighbours (a texture first loaded while drawing shows white)
func _preload_area(a: int) -> void:
	if a < 0 or a >= StageData.AREAS.size() or _foe_done.has(a):
		return
	_foe_done[a] = true
	for id in _family(a):
		if not _tex.has("foe_" + id):
			_tex["foe_" + id] = Codex.enemy_tex(id)
	for mini in [true, false]:
		var bid := StageData.boss_id(a * 10 + 1, mini)
		if not _tex.has("foe_" + bid):
			_tex["foe_" + bid] = Codex.enemy_tex(bid)
	var pp := _planet_path(a)
	_tex["planet_%d" % a] = load(pp) if ResourceLoader.exists(pp) else null
	for k in ["body", "clouds"]:
		_tex["%s_%d" % [k, a]] = _kl("res://planets/exp_%d_%s.png" % [body_of(a), k])
	if a < _overlays.size():
		_overlays[a].queue_redraw()
		_bodies[a].queue_redraw()

func _planet_path(a: int) -> String:
	return "res://skies/%s_planet.webp" % Backdrop.planet_of(String(StageData.SECTORS[a * 2].get("bg", "hive_a")))

# the Expedition body a Campaign planet wears (BODY_FOR)
static func body_of(a: int) -> int:
	var key := Backdrop.planet_of(String(StageData.SECTORS[clampi(a, 0, StageData.AREAS.size() - 1) * 2].get("bg", "hive_a")))
	return int(BODY_FOR.get(key, 7))

# the page's fixed pictures kept for the run (Home's Map chip leads here often; the bodies are 568 px squares)
static var _keep := {}
static func _kl(p: String) -> Texture2D:
	if not _keep.has(p):
		_keep[p] = load(p) if ResourceLoader.exists(p) else null
	return _keep[p]

func _load_art() -> void:
	_tex["tick"] = _kl("res://route/tick.png")
	_tex["emblem_boss"] = _kl("res://route/emblem_boss.png")
	for k in POD_KEYS:
		_tex["pod_" + k] = UIKit.ic("chest2_%s_closed" % k)
		_tex["pod_open_" + k] = UIKit.ic("chest2_%s_open" % k)
	_tex["padlock"] = UIKit.ic("ui_padlock")
	for who in ["calm", "urgent", "helmet_calm"]:
		_tex["cmd_" + who] = _kl("res://ui/commander_%s.png" % who)
	for a in [_area - 1, _area, _area + 1]:
		_preload_area(a)
	_deep_sb = StyleBoxFlat.new()
	_deep_sb.anti_aliasing = true
	_play_sb = StyleBoxFlat.new()
	_play_sb.bg_color = GOLD
	_play_sb.set_corner_radius_all(11)
	_play_sb.anti_aliasing = true
	_play_sb.shadow_color = Color(0, 0, 0, 0.35)
	_play_sb.shadow_size = 3
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 70:
		_sky_dots.append([rng.randf(), rng.randf(), rng.randf()])

# the five faces of a planet's enemy family: its four kinds and its boss
func _family(a: int) -> Array:
	var out: Array = []
	for role in ["scout", "drifter", "spitter", "diver"]:
		out.append(StageData.family_unit(a, role))
	out.append(StageData.boss_id(a * 10 + 1, false))
	return out

# the planet's own colour (its rim light in the fights), a little brighter; purple on Elite
func _area_col(a: int) -> Color:
	if elite:
		return ELITE
	return (StageData.SECTORS[clampi(a, 0, StageData.AREAS.size() - 1) * 2].rim as Color).lightened(0.18)

func _stars_of(s: int) -> int:
	return int(stars.get(str(s), 0))

# 2 = cleared (its boss won), 1 = reached (the current planet), 0 = not reached yet
func _pstate(a: int) -> int:
	if _all_done or _cleared >= a * 10 + 10:
		return 2
	if StageData.area_index(unlocked) >= a:
		return 1
	return 0

# ------------------------------------------------------------------ the page

func _build_view() -> void:
	_view = Control.new()
	_view.name = "PlanetView"
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.offset_top = _top_h
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.gui_input.connect(_on_view_input)
	_view.resized.connect(func():
		_layout()
		_paint(_pos))
	add_child(_view)
	_bg = Control.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.draw.connect(_draw_bg)
	_view.add_child(_bg)
	var sh := Shader.new()
	sh.code = PLANET_SHADER
	for a in StageData.AREAS.size():
		var b := Control.new()
		b.name = "Planet%d" % a
		b.set_anchors_preset(Control.PRESET_FULL_RECT)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = sh
		b.material = m
		b.draw.connect(_draw_body.bind(a))
		_bodies.append(b)
		_view.add_child(b)
	for a in StageData.AREAS.size():
		var o := Control.new()
		o.name = "Route%d" % a
		o.set_anchors_preset(Control.PRESET_FULL_RECT)
		o.mouse_filter = Control.MOUSE_FILTER_IGNORE
		o.draw.connect(_draw_overlay.bind(a))
		_overlays.append(o)
		_view.add_child(o)
	# the neighbours in the top corners are the arrows: a tap there glides to that planet
	_prev_btn = _corner_button("PrevPlanet", -1)
	_next_btn = _corner_button("NextPlanet", 1)

func _corner_button(nm: String, step: int) -> Button:
	var b := Button.new()
	b.name = nm
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.size = Vector2(SMALL_R * 2.0 + 30.0, SMALL_R * 2.0 + 22.0)   # (the planet and its chevron: 106 x 98)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.pressed.connect(func():
		if not _drag:
			_go(_area + step))
	_view.add_child(b)
	return b

# THE LAYOUT: the planet's middle and size, the route's ellipse round it and the ten node places, from the page's size.
# The high nodes' portraits clear the corner planets; the foot of the route clears the star bar.
func _layout() -> void:
	if _view == null:
		return
	var w := _view.size.x
	var h := _view.size.y
	if w <= 0.0 or h <= 0.0:
		return
	var zone := h - FOOT_H
	var r := clampf(minf(w * 0.31, zone * 0.21), 88.0, 156.0)
	var ax := minf(w * 0.5 - 44.0, r + 96.0)
	var lift := -sin(deg_to_rad(ARC_FROM))   # how far the high points sit above the middle, a share of ay (about 0.21)
	var high_min := 2.0 * SMALL_R + 22.0 + PORTRAIT_BOSS + BOSS_R + 4.0
	var low_max := zone - NODE_R - 42.0
	var ay := clampf((low_max - high_min) / (1.0 + lift), r + 70.0, r + 320.0)
	var cy_min := high_min + lift * ay
	var cy := lerpf(cy_min, maxf(low_max - ay, cy_min), 0.5)
	var c := Vector2(w * 0.5, cy)
	# the ten places at EVEN steps along the arc (by its length, not its angle: the tall ellipse bunched them at the foot)
	var f0 := deg_to_rad(ARC_FROM)
	var f1 := deg_to_rad(ARC_TO)
	var acc: Array[float] = [0.0]
	var last := c + Vector2(cos(f0) * ax, sin(f0) * ay)
	for j in range(1, 241):
		var f := lerpf(f0, f1, float(j) / 240.0)
		var q := c + Vector2(cos(f) * ax, sin(f) * ay)
		acc.append(acc[j - 1] + q.distance_to(last))
		last = q
	var phis: Array[float] = []
	var pts: Array = []
	var j2 := 0
	for i in 10:
		var want := acc[240] * float(i) / 9.0
		while j2 < 239 and acc[j2 + 1] < want:
			j2 += 1
		var u := clampf((want - acc[j2]) / maxf(acc[j2 + 1] - acc[j2], 0.001), 0.0, 1.0)
		var ph := lerpf(f0, f1, (float(j2) + u) / 240.0)
		phis.append(ph)
		pts.append(c + Vector2(cos(ph) * ax, sin(ph) * ay))
	_g = {"w": w, "h": h, "c": c, "r": r, "ax": ax, "ay": ay, "pts": pts, "phis": phis, "bar_y": h - GESTURE_PAD - 30.0}
	if _prev_btn != null:
		var cl := _corner_c(-1)
		var cr := _corner_c(1)
		_prev_btn.position = Vector2(0.0, cl.y - SMALL_R - 8.0)
		_next_btn.position = Vector2(w - _next_btn.size.x, cr.y - SMALL_R - 8.0)

# the middle of a neighbour planet in its corner (-1 left, 1 right)
func _corner_c(side: int) -> Vector2:
	var w: float = _g.get("w", 480.0)
	return Vector2(w * 0.5 + float(side) * (w * 0.5 - SMALL_R - 8.0), SMALL_R + 16.0)

# where planet a stands while the row is at `_pos`: [middle, radius, alpha]. On show = big in the middle; one away = in
# its corner; two away = sliding out past the edge
func _place(a: int) -> Array:
	if _g.is_empty():
		return [Vector2.ZERO, 0.0, 0.0]
	var d := float(a) - _pos
	var ad := absf(d)
	var side := 1 if d > 0.0 else -1
	var big: Vector2 = _g.c
	var corner := _corner_c(side)
	if ad <= 1.0:
		var e := ad * ad * (3.0 - 2.0 * ad)   # (smooth: it leaves the middle and lands in the corner gently)
		var at := Vector2(lerpf(big.x, corner.x, ad), lerpf(big.y, corner.y, e))
		return [at, lerpf(float(_g.r), SMALL_R, e), 1.0]
	if ad < 2.0:
		var out := Vector2(corner.x + float(side) * SMALL_R * 3.0, corner.y)
		return [corner.lerp(out, ad - 1.0), SMALL_R, 2.0 - ad]
	return [Vector2.ZERO, 0.0, 0.0]

# stage k (1..10) of a planet -> its place on the arc: 1-5 climb the left side from the foot (5 at the left high point),
# 6-10 the right side (10 at the right high point)
static func arc_index(k: int) -> int:
	return 5 - k if k <= 5 else k - 1

func _node_at(s: int) -> Vector2:
	if _route != null:
		return _route.node_pos(s)
	if _g.is_empty():
		return Vector2.ZERO
	return (_g.pts as Array)[arc_index(StageData.area_stage(s))]

func _node_r(s: int) -> float:
	return BOSS_R if StageData.boss_kind(s) != "" else NODE_R

# ------------------------------------------------------------------ motion

func _idle_tick(dt: float) -> void:
	t += dt
	_k = UIStates.pulse(t)
	if _route != null:
		_route.idle()
		return
	if _area >= 0 and _area < _bodies.size():
		_bodies[_area].queue_redraw()
		_overlays[_area].queue_redraw()

func _idle_park() -> void:
	_k = UIStates.PARKED
	if _route != null:
		_route.idle()
	if _area >= 0 and _area < _overlays.size():
		_overlays[_area].queue_redraw()

# the row stands at x: every planet and its route take their places
func _paint(x: float) -> void:
	_pos = x
	if _g.is_empty() or _bg == null or _overlays.size() < _bodies.size():
		return
	for a in _bodies.size():
		var pl := _place(a)
		var on: bool = float(pl[2]) > 0.0
		_bodies[a].visible = on
		if on:
			_bodies[a].modulate.a = float(pl[2])
			_tint(a)
			_bodies[a].queue_redraw()
		# the route, the name and the star bar travel with their planet and fade fast
		var d := float(a) - _pos
		var al := clampf(1.0 - absf(d) * 2.2, 0.0, 1.0)
		_overlays[a].visible = al > 0.0
		_overlays[a].modulate.a = al
		_overlays[a].position.x = d * float(_g.w) * 0.35
	_bg.queue_redraw()

# a planet's tint from its state (PLANET_SHADER): future = dimmed and desaturated; reached and cleared = full colour;
# Elite = the purple-night wash; the planet lighting up after the glide goes from its dark look to its own
func _tint(a: int) -> void:
	var m := _bodies[a].material as ShaderMaterial
	if m == null:
		return
	var st := _pstate(a)
	var desat := 0.78 if st == 0 else 0.0
	var bright := 0.42 if st == 0 else 1.0
	if a == _light_a:
		desat = lerpf(0.78, 0.0, _light_k)
		bright = lerpf(0.42, 1.0, _light_k)
	m.set_shader_parameter("desat", desat)
	m.set_shader_parameter("bright", bright * (0.82 if elite else 1.0))
	m.set_shader_parameter("wash", Color(0.62, 0.5, 1.0, 0.62) if elite else Color(0, 0, 0, 0))

# show planet a (the arrows, a swipe, the glide after a planet is cleared): the row glides to it
func _go(a: int, v0: float = 0.0) -> void:
	a = clampi(a, 0, StageData.AREAS.size() - 1)
	if a != _area:
		_area = a
		_show(a, true)
		Sfx.play("tap")
	var sp := Motion.drive(self, &"planets", _pos, float(a), Motion.SETTLE if v0 != 0.0 else Motion.PAGE, _paint)
	if sp != null and v0 != 0.0:
		sp.v = v0
	elif sp == null:
		_paint(float(a))

func _show(a: int, _fade: bool) -> void:
	for n in [a - 1, a, a + 1]:
		_preload_area(n)
	var last := StageData.AREAS.size() - 1
	_prev_btn.visible = a > 0
	_next_btn.visible = a < last
	_prev_btn.tooltip_text = String(StageData.AREAS[a - 1].name) if a > 0 else ""
	_next_btn.tooltip_text = String(StageData.AREAS[a + 1].name) if a < last else ""
	_overlays[a].queue_redraw()

# PLANET CLEARED (the kit's achievement tier: the house moment, a tap skips it): the planet, its name, what comes next;
# when it closes the row glides on to the next planet, which lights up
func _planet_cleared(a: int) -> void:
	var last := StageData.AREAS.size() - 1
	var nxt := mini(a + 1, last)
	var lay := UIStates.achievement(self, {"title": "PLANET CLEARED", "chip": String(StageData.AREAS[a].name).to_upper(),
		"text": ("Next: %s" % String(StageData.AREAS[nxt].name)) if a < last else "Every planet is quiet", "tex": _tex.get("body_%d" % a), "col": _area_col(a)})
	if lay != null and is_instance_valid(lay):
		await lay.tree_exited
	if not is_inside_tree() or a >= last:
		return
	if _route != null:   # (a route mock-up: it scrolls on to the next planet instead of the glide)
		_route.scroll_to_area(nxt, true)
		return
	_light_a = nxt
	_light_k = 0.0
	_preload_area(nxt + 1)
	_go(nxt)
	await get_tree().create_timer(0.25).timeout
	if not is_inside_tree():
		return
	var paint := func(x: float) -> void:
		_light_k = clampf(x, 0.0, 1.0)
		if is_instance_valid(_bodies[nxt]):
			_tint(nxt)
			_bodies[nxt].queue_redraw()
		_bg.queue_redraw()
	if Motion.drive(self, &"light", 0.0, 1.0, LIGHT_SPRING, paint) == null:
		paint.call(1.0)
	await get_tree().create_timer(LIGHT_S).timeout
	_light_k = 1.0
	_light_a = -1
	if is_inside_tree():
		_tint(nxt)
		_bodies[nxt].queue_redraw()
		_bg.queue_redraw()

# ------------------------------------------------------------------ what is waiting (chests, notes)

func _refresh_marks() -> void:
	_d = Progress.read()
	_pstars.clear()
	_taken.clear()
	_earned.clear()
	_notes.clear()
	for a in StageData.AREAS.size():
		_pstars.append(Campaign.planet_stars(_d, a))
		_taken.append(Campaign.chests_taken(_d, a))
		_earned.append(Campaign.chests_earned(_d, a))
		if elite or StageData.area_index(unlocked) < a:
			continue
		for i in Campaign.STORY[a].size():
			if not Campaign.note_open(_d, a, i):
				continue
			var at := int(Campaign.STORY[a][i].at)
			var who := "cmd_helmet_calm" if at == 10 else ("cmd_urgent" if at == 5 else "cmd_calm")
			_notes.append({"a": a, "i": i, "s": Campaign.note_stage(a, i), "fresh": not Campaign.note_read(_d, a, i), "tex": _tex.get(who)})
	for o in _overlays:
		o.queue_redraw()
	if _route != null:
		_route.redraw_all()

# where a story face sits beside its stage: stage 1 to the left of the foot node, stages 5 and 10 inside their high
# node, a little up (toward the planet, clear of the portrait and of its face)
func _note_pos(s: int) -> Vector2:
	if _route != null:
		return _route.note_pos(s)
	var p := _node_at(s)
	var k := StageData.area_stage(s)
	if k == 1:
		return p + Vector2(-NODE_R - NOTE_R - 14.0, 22.0)
	var inward := 1.0 if k == 5 else -1.0
	return p + Vector2(inward * (BOSS_R + NOTE_R + 12.0), -18.0)

# the star bar of the planet on show and the place of chest k (0..2) on it
func _bar() -> Rect2:
	var y: float = _g.get("bar_y", 700.0)
	return Rect2(BAR_X, y, float(_g.get("w", 480.0)) - BAR_X - BAR_END_IN, 7.0)

func _pod_pos(k: int) -> Vector2:
	var b := _bar()
	return Vector2(b.position.x + b.size.x * float(Campaign.STAR_MARKS[k]) / 30.0, b.position.y - 18.0)

# ------------------------------------------------------------------ drawing

# the sky: a few still stars, and the glow behind each planet on show (its colour; warm and ringed when cleared)
func _draw_bg() -> void:
	if _g.is_empty():
		return
	var w: float = _g.w
	var h: float = _g.h
	for dt in _sky_dots:
		var dp := Vector2(float(dt[0]) * w, float(dt[1]) * h)
		_bg.draw_circle(dp, 0.6 + 1.0 * float(dt[2]), Color(0.75, 0.82, 1.0, 0.12 + 0.3 * float(dt[2])))
	for a in StageData.AREAS.size():
		var pl := _place(a)
		var al: float = pl[2]
		if al <= 0.0:
			continue
		var c: Vector2 = pl[0]
		var r: float = pl[1]
		var st := _pstate(a)
		var lk := _light_k if a == _light_a else 1.0
		if st == 2:   # CLEARED: full colour and a warm glow ring
			Backdrop.soft_glow(_bg, c, r * 1.32, Color(WARM, 0.2 * al))
			_bg.draw_arc(c, r + 4.0 + r * 0.02, 0.0, TAU, 96, Color(WARM, 0.55 * al), 2.0 if r > 60.0 else 1.4, true)
		elif st == 1:   # reached: a soft light of its own colour
			Backdrop.soft_glow(_bg, c, r * 1.3, Color(_area_col(a), 0.16 * al * lk))
		elif elite:
			Backdrop.soft_glow(_bg, c, r * 1.2, Color(ELITE, 0.06 * al))

# a planet's globe and its turning cloud ring (Luna's layers; the tint is this piece's material)
func _draw_body(a: int) -> void:
	var cv := _bodies[a]
	var pl := _place(a)
	if float(pl[2]) <= 0.0:
		return
	var c: Vector2 = pl[0]
	var r: float = pl[1]
	var body: Texture2D = _tex.get("body_%d" % a)
	if body == null:
		return
	var sc := r * 2.0 / BODY_PX
	var bs := Vector2(body.get_size()) * sc
	cv.draw_texture_rect(body, Rect2(c - bs * 0.5, bs), false)
	var cl: Texture2D = _tex.get("clouds_%d" % a)
	if cl != null:
		var cs := Vector2(cl.get_size()) * sc
		cv.draw_set_transform(c, t * 0.035 + float(a) * 1.3, Vector2.ONE)
		cv.draw_texture_rect(cl, Rect2(-cs * 0.5, cs), false, Color(1, 1, 1, CLOUD_A))
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

var _cv: CanvasItem = null   # the piece being drawn

# planet a's route, its name block and its star bar (drawn where it stands in the middle; the piece itself slides)
func _draw_overlay(a: int) -> void:
	if _g.is_empty():
		return
	_cv = _overlays[a]
	_draw_corner_marks(a)
	_draw_route(a)
	for k in range(1, 11):
		_draw_node(a * 10 + k)
	for n in _notes:
		if int(n.a) == a:
			_draw_note(n)
	_draw_title(a)
	_draw_foot(a)

# a small chevron beside each corner planet: it is a way to go; and when a star chest is ready on a planet that way, its
# pod on the corner planet's inner shoulder (review 7 Dec: Home's "A star chest is waiting in the Campaign" opened on the
# current planet, and a chest ready on an earlier planet was nowhere to be seen). Still, never pulsing (only the next
# node pulses); a picture, not a colour alone.
func _draw_corner_marks(a: int) -> void:
	for side in [-1, 1]:
		var n: int = a + side
		if n < 0 or n >= StageData.AREAS.size():
			continue
		var cc := _corner_c(side)
		var x := cc.x - float(side) * (SMALL_R + 14.0)
		var y := cc.y
		var col := Color(1, 1, 1, 0.55)
		var pts := PackedVector2Array([Vector2(x - side * 3.0, y - 7.0), Vector2(x + side * 3.0, y), Vector2(x - side * 3.0, y + 7.0)])
		_cv.draw_polyline(pts, col, 2.2, true)
		var wa := waits_beyond(a, side)
		if wa < 0:
			continue
		var mc := cc + Vector2(-float(side) * (SMALL_R - 8.0), SMALL_R - 8.0)
		_cv.draw_circle(mc, 15.0, Color(NIGHT, 0.96))
		_cv.draw_arc(mc, 14.0, 0.0, TAU, 32, Color(GOLD, 0.85), 1.6, true)
		var pt: Texture2D = _tex.get("pod_" + String(POD_KEYS[clampi(int(_taken[wa]), 0, 2)]))
		if pt != null:
			_cv.draw_texture_rect(pt, Rect2(mc - Vector2(11.0, 12.0), Vector2(22.0, 22.0)), false)

# the nearest planet beyond planet a on that side (-1 left, 1 right) with a star chest ready to open, -1 = none (Standard)
func waits_beyond(a: int, side: int) -> int:
	if elite or _earned.size() < StageData.AREAS.size():
		return -1
	var n := a + side
	while n >= 0 and n < StageData.AREAS.size():
		if _pstate(n) > 0 and int(_earned[n]) > int(_taken[n]):
			return n
		n += side
	return -1

# THE ROUTE between the nodes, drawn on the arc: travelled = lit in the done colour, the stretch into the next stage
# gold, ahead = faint dashes. Stages 1-5 climb the left side, 6-10 the right; the foot joins stage 1 and stage 6
func _draw_route(a: int) -> void:
	var base := a * 10
	var col := ELITE if elite else CYAN
	for i in 9:
		var into := 0   # the stage this stretch leads into
		if i < 4:
			into = base + 5 - i
		elif i == 4:
			into = base + 6
		else:
			into = base + i + 2
		var pts := _arc_pts(i)
		var done := into < unlocked or _all_done
		var to_next := into == unlocked and not _all_done
		if done:
			_cv.draw_polyline(pts, Color(col, 0.14), 9.0, true)
			_cv.draw_polyline(pts, Color(col, 0.78), 3.0, true)
		elif to_next:
			_cv.draw_polyline(pts, Color(GOLD, 0.16), 9.0, true)
			_cv.draw_polyline(pts, Color(GOLD, 0.9), 3.0, true)
		else:
			for j in range(0, pts.size() - 1, 2):
				_cv.draw_line(pts[j], pts[j + 1], Color(1, 1, 1, 0.18), 2.0, true)

# the arc between node places i and i + 1, as points
func _arc_pts(i: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c: Vector2 = _g.c
	var p0: float = (_g.phis as Array)[i]
	var p1: float = (_g.phis as Array)[i + 1]
	for j in 13:
		var ph := lerpf(p0, p1, float(j) / 12.0)
		out.append(c + Vector2(cos(ph) * float(_g.ax), sin(ph) * float(_g.ay)))
	return out

# ONE STAGE NODE in the kit's state language: DONE = lit and filled, its number in ink, a tick on its shoulder and its
# stars under it; NEXT = the one pulsing outline, its number in gold and PLAY under it; LOCKED = dark, its number faint
# and a padlock on its shoulder. The stage picked for Home (when it is not the next) wears the cool SELECTED ring. Stage
# 5 and 10 are bigger, with the mini-boss / boss standing on them (in colour on a planet reached, a dark shape beyond).
func _draw_node(s: int) -> void:
	var kind := StageData.boss_kind(s)
	var boss := kind != ""
	var p := _node_at(s)
	var r := _node_r(s)
	if s == _dip_s:   # the tap's dip (interaction tier, a quarter second)
		var u := float(Time.get_ticks_msec() - _dip_ms) / 240.0
		if u >= 0.0 and u < 1.0:
			r *= 1.0 - 0.1 * sin(u * PI)
	var cleared := s < unlocked or _all_done
	var current := s == unlocked and not cleared
	var locked := s > unlocked
	var col := ELITE if elite else CYAN   # done = cyan on every planet (gold is kept for the one stage to play)
	var reached := StageData.area_index(unlocked) >= StageData.area_index(s) or _all_done
	# the mini-boss / boss standing on its node
	if boss:
		_draw_portrait(s, kind, reached, locked, cleared, current)
	if current:
		var k := _k
		Backdrop.soft_glow(_cv, p, r * (2.0 + 0.3 * k), Color(GOLD, 0.16 + 0.12 * k))
		_cv.draw_circle(p, r, Color(0.09, 0.075, 0.03, 0.96))
		_cv.draw_circle(p, r, Color(GOLD, 0.14 + 0.08 * k))
		_cv.draw_arc(p, r + 1.5 * k, 0.0, TAU, 48, Color(GOLD, 0.55 + 0.45 * k), 2.4, true)
		_num(p, s, 20 if boss else 18, GOLD)
		# PLAY under it (still: only the node's outline pulses)
		var pr := Rect2(p.x - 29.0, p.y + r + 6.0, 58.0, 22.0)
		_cv.draw_style_box(_play_sb, pr)
		var tc := Vector2(pr.position.x + 13.0, pr.get_center().y)
		_cv.draw_colored_polygon(PackedVector2Array([tc + Vector2(-4, -5), tc + Vector2(-4, 5), tc + Vector2(4, 0)]), UIKit.GOLD_INK)
		_cv.draw_string(_title_font, Vector2(pr.position.x + 18.0, pr.position.y + 16.0), "PLAY", HORIZONTAL_ALIGNMENT_CENTER, pr.size.x - 22.0, 13, UIKit.GOLD_INK)
	elif cleared:
		Backdrop.soft_glow(_cv, p, r * 1.7, Color(col, 0.14))
		_cv.draw_circle(p, r, Color(col, 0.88))
		_cv.draw_arc(p, r, 0.0, TAU, 48, Color(col.lightened(0.4), 0.9), 1.4, true)
		_num(p, s, 18 if boss else 16, UIStates.INK)
		if _route == null:   # the tick on its shoulder (done is never colour alone; the mock-ups: its stars say it, AUDIT-au_modes 12)
			var tc := p + Vector2(r * 0.74, r * 0.74)
			_cv.draw_circle(tc, 8.0, Color(NIGHT, 0.96))
			_cv.draw_circle(tc, 6.6, GREEN)
			UIStates.tick(_cv, tc, 6.6, UIStates.INK)
	else:
		_cv.draw_circle(p, r, UIStates.LOCK_FILL)
		_cv.draw_arc(p, r, 0.0, TAU, 48, UIStates.LOCK_EDGE, 1.0, true)
		_num(p, s, 16, Color(0.75, 0.8, 0.9, 0.38))
		if _route == null:   # (the mock-ups: locked simply dims, no padlock on every stage)
			var lc := p + Vector2(r * 0.74, -r * 0.74)
			_cv.draw_circle(lc, 8.5, Color(NIGHT, 0.96))
			UIStates.lock(_cv, lc, 11.0, Color(1, 1, 1, 0.55))
	if boss and not current:   # the boss nodes wear their kind's colour round them
		_cv.draw_arc(p, r + 3.5, 0.0, TAU, 48, Color(BOSS_COL if kind == "boss" else MINI_COL, 0.5 if not locked else 0.18), 1.4, true)
	if s == selected and not current and not locked:   # the stage picked for Home: SELECTED, cool (never IN USE's warm)
		UIStates.node_selected(_cv, p, r)
	if not cleared:
		return
	# CLEARED: its stars in gold under it (the ones still to earn dark). Elite has no stars
	if not elite:
		var n := _stars_of(s)
		for k in 3:
			_star(Vector2(p.x + (k - 1) * 13.0, p.y + r + 9.0 + (2.0 if k == 1 else 0.0)), 5.4, k < n)
	# the stage's BOUNTY, a medal on its other shoulder. Still to win: a gold-rimmed medal with a gold star; won: a small
	# gold disc with a tick
	if not elite and s >= Bounties.BOUNTY_FROM:
		var mc := p + Vector2(r * 0.78, -r * 0.78)
		if _route != null:   # (the mock-ups: the bounty its own shape, not a star beside the star rating)
			_route.bounty_mark(mc, _bounty_won.has(s))
		elif _bounty_won.has(s):
			_cv.draw_circle(mc, 8.0, Color(NIGHT, 0.95))
			_cv.draw_circle(mc, 6.6, Color(GOLD, 0.75))
			UIStates.tick(_cv, mc, 6.6, Color(0.2, 0.13, 0.0))
		else:
			Backdrop.soft_glow(_cv, mc, 18.0, Color(GOLD, 0.2))
			_cv.draw_circle(mc, 10.0, Color(NIGHT, 0.97))
			_cv.draw_arc(mc, 9.0, 0.0, TAU, 28, GOLD, 2.0, true)
			_star(mc + Vector2(0.0, 0.5), 5.4, true)

func _num(p: Vector2, s: int, px: int, col: Color) -> void:
	var txt := str(s)
	_cv.draw_string(_title_font, Vector2(p.x - 30.0, p.y + px * 0.36), txt, HORIZONTAL_ALIGNMENT_CENTER, 60.0, px, col)

# a boss stage's picture and its size: standing on its node, never wider than PORTRAIT_W
func _boss_tex(s: int) -> Texture2D:
	var bt: Texture2D = _tex.get("foe_" + StageData.boss_id(s, StageData.boss_kind(s) == "mini"))
	return bt if bt != null else _tex.get("emblem_boss")

func _boss_size(s: int) -> Vector2:
	var bh := PORTRAIT_BOSS if StageData.boss_kind(s) == "boss" else PORTRAIT_MINI
	var bt := _boss_tex(s)
	if bt == null:
		return Vector2(bh, bh)
	var bw: float = bh * float(bt.get_width()) / float(bt.get_height())
	if bw > PORTRAIT_W:
		bw = PORTRAIT_W
		bh = bw * float(bt.get_height()) / float(bt.get_width())
	return Vector2(bw, bh)

# the portrait's box: standing on the node's top, kept inside the screen
func _portrait_rect(s: int) -> Rect2:
	var p := _node_at(s)
	var bsz := _boss_size(s)
	var x := clampf(p.x - bsz.x * 0.5, 4.0, float(_g.get("w", 480.0)) - 4.0 - bsz.x)
	return Rect2(x, p.y - _node_r(s) + 6.0 - bsz.y, bsz.x, bsz.y)

func _draw_portrait(s: int, kind: String, reached: bool, locked: bool, cleared: bool, current: bool) -> void:
	var bt := _boss_tex(s)
	if bt == null:
		return
	var rc := _portrait_rect(s)
	var bcol := BOSS_COL if kind == "boss" else MINI_COL
	var bob := sin(t * 1.4) * 2.0 if current else 0.0   # only the one you are about to fight stirs (with the idle loop)
	rc.position.y += bob
	if reached:
		Backdrop.soft_glow(_cv, rc.get_center(), rc.size.y * 0.72, Color(bcol, 0.2 if current else (0.06 if locked else 0.1)))
	var bm := Color.WHITE
	if not reached:
		bm = Color(0.15, 0.18, 0.26, 0.97)
	elif locked:
		bm = Color(0.5, 0.52, 0.6, 0.92)
	elif cleared:
		bm = Color(0.86, 0.87, 0.92, 1.0)
	_cv.draw_texture_rect(bt, rc, false, bm)

func _star(c: Vector2, rad: float, on: bool) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (rad if i % 2 == 0 else rad * 0.47))
	var edge := pts.duplicate()
	edge.append(pts[0])
	if on:
		_cv.draw_colored_polygon(pts, GOLD)
		_cv.draw_polyline(edge, Color(0.36, 0.2, 0.0, 0.95), 1.1, true)
	else:
		_cv.draw_colored_polygon(pts, Color(0.05, 0.07, 0.14, 0.92))
		_cv.draw_polyline(edge, Color(1, 1, 1, 0.3), 1.0, true)

# Luna's tick, green on a dark disc
func _tick(c: Vector2, r: float) -> void:
	_cv.draw_circle(c, r, Color(NIGHT, 0.96))
	var tk: Texture2D = _tex.get("tick")
	if tk != null:
		_cv.draw_texture_rect(tk, Rect2(c - Vector2(r, r) * 1.02, Vector2(r, r) * 2.04), false, GREEN)
	else:
		UIStates.tick(_cv, c, r, GREEN)

# a picture cut to a circle: the widest square from the TOP of the picture (head and shoulders)
func _round_face(tex: Texture2D, c: Vector2, r: float, mod: Color) -> void:
	var ts: Vector2 = tex.get_size()
	var side: float = minf(ts.x, ts.y)
	var sq := Rect2((ts.x - side) * 0.5, 0.0, side, side)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 32:
		var a := TAU * float(i) / 32.0
		var dv := Vector2(cos(a), sin(a))
		pts.append(c + dv * r)
		uvs.append((sq.position + (dv * 0.5 + Vector2(0.5, 0.5)) * sq.size) / ts)
		cols.append(mod)
	_cv.draw_polygon(pts, cols, uvs, tex)

# the planet's few words (StageData.AREA_TAGS)
func _tag(a: int) -> String:
	return String(StageData.AREA_TAGS[a]) if a < StageData.AREA_TAGS.size() else ""

# a STORY NOTE beside its stage: the commander calling. Unread = a gold ring and a gold "!" (still: only the next node
# pulses on this page); read = quiet
func _draw_note(n: Dictionary) -> void:
	var c := _note_pos(int(n.s))
	var fresh: bool = n.fresh
	var r := NOTE_R
	if fresh:
		Backdrop.soft_glow(_cv, c, r * 1.9, Color(GOLD, 0.24))
		_cv.draw_arc(c, r + 4.0, 0.0, TAU, 36, Color(GOLD, 0.55), 1.5, true)
	_cv.draw_circle(c, r + 1.5, Color(NIGHT, 0.96))
	var tex: Texture2D = n.tex
	if tex != null:
		_round_face(tex, c, r - 1.0, Color.WHITE if fresh else Color(0.6, 0.64, 0.74))
	_cv.draw_arc(c, r, 0.0, TAU, 36, GOLD if fresh else Color(1, 1, 1, 0.4), 2.0 if fresh else 1.4, true)
	if fresh:
		var bc := c + Vector2(r * 0.78, -r * 0.78)
		_cv.draw_circle(bc, 7.5, Color(NIGHT, 0.96))
		_cv.draw_circle(bc, 6.2, GOLD)
		_cv.draw_string(_title_font, bc + Vector2(-8.0, 4.2), "!", HORIZONTAL_ALIGNMENT_CENTER, 16.0, 11, UIKit.GOLD_INK)

# UNDER THE PLANET: PLANET n, its name, its tag; then on a cleared planet its Heat chip, on one not reached yet the one
# line that opens it ("Clear the Hive Mother to land here")
func _title_y() -> float:
	return float(_g.c.y) + float(_g.r) + 26.0

func _draw_title(a: int) -> void:
	var w: float = _g.w
	var y := _title_y()
	var st := _pstate(a)
	var col := _area_col(a)
	var tw := w - 2.0 * 92.0
	if st == 0 and a > 0:   # LOCKED: one line, what opens it, where PLANET n stands (the bowl of the route is widest there)
		var line := _land_line(a)
		var lw := _font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var x0 := w * 0.5 - (lw + 18.0) * 0.5
		UIStates.lock(_cv, Vector2(x0 + 6.0, y - 5.0), 13.0, Color(1, 1, 1, 0.75))
		_cv.draw_string(_font, Vector2(x0 + 18.0, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UIKit.TEXT)
	else:
		var kick := "PLANET %d" % (a + 1) + ("  ·  ELITE" if elite else "")
		_cv.draw_string(_font, Vector2(92.0, y), kick, HORIZONTAL_ALIGNMENT_CENTER, tw, 12, col)
	var nm := String(StageData.AREAS[a].name).to_upper()
	var fs := 25
	while fs > 16 and _title_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > tw:
		fs -= 1
	_cv.draw_string(_title_font, Vector2(92.0, y + 28.0), nm, HORIZONTAL_ALIGNMENT_CENTER, tw, fs, Color(1, 1, 1, 1.0 if st > 0 else 0.62))
	_cv.draw_string(_font, Vector2(92.0, y + 48.0), _tag(a), HORIZONTAL_ALIGNMENT_CENTER, tw, 13, Color(MUTED, 1.0 if st > 0 else 0.7))
	if st > 0 and _heat_on(a):   # HEAT: the planet's dial once all its stages are cleared (tap it: _open_heat)
		_draw_heat_chip(a)

# the line a planet not reached yet shows: the boss to beat first
func _land_line(a: int) -> String:
	return "Clear the %s to land here" % String(StageData.AREAS[maxi(a - 1, 0)].boss)

# the planet's name block (a tap there opens the planet sheet)
func _title_rect(a: int) -> Rect2:
	return Rect2(92.0, _title_y() - 16.0, float(_g.w) - 184.0, 70.0)

# THE FOOT: the planet's stars as a bar with its three star chests standing on it (a ready one lit gold: tap it), the
# count before it; Elite = how far up this planet you are; a planet not reached = the same, greyed
func _draw_foot(a: int) -> void:
	var bar := _bar()
	var st := _pstate(a)
	var x := bar.position.x - 64.0
	if elite:
		var done := clampi(_cleared - a * 10, 0, 10)
		_cv.draw_string(_title_font, Vector2(x, bar.position.y + 9.0), "%d/10" % done, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ELITE if st > 0 else Color(MUTED, 0.5))
		_bar_fill(bar, float(done) / 10.0, ELITE)
		return
	var have := int(_pstars[a]) if a < _pstars.size() else 0
	var lit := st > 0
	_star(Vector2(x + 7.0, bar.position.y + 3.0), 8.0, lit)
	_cv.draw_string(_title_font, Vector2(x + 19.0, bar.position.y + 9.0), "%d/30" % have, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD if lit else Color(MUTED, 0.5))
	_bar_fill(bar, float(have) / 30.0, GOLD)
	var taken := int(_taken[a]) if a < _taken.size() else 0
	var earned := int(_earned[a]) if a < _earned.size() else 0
	for k in 3:
		var c := _pod_pos(k)
		var key := String(POD_KEYS[k])
		_cv.draw_string(_font, Vector2(c.x - 20.0, bar.end.y + 15.0), str(Campaign.STAR_MARKS[k]), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 12, Color(MUTED, 0.95 if lit else 0.5))
		var sz := 32.0 + 3.0 * k
		if not lit:   # a planet not reached: its chests greyed
			var gt: Texture2D = _tex.get("pod_" + key)
			if gt != null:
				_cv.draw_texture_rect(gt, Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), false, Color(0.3, 0.32, 0.38, 0.8))
		elif k < taken:   # opened
			var ot: Texture2D = _tex.get("pod_open_" + key)
			if ot != null:
				_cv.draw_texture_rect(ot, Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), false, Color(0.55, 0.58, 0.66, 0.9))
			_tick(c + Vector2(sz * 0.36, -sz * 0.3), 6.5)
		elif k < earned:   # READY: bigger, in a still gold light (an arrival: tap it)
			_cv.draw_circle(c, sz * 0.74, Color(0.03, 0.05, 0.1))
			Backdrop.soft_glow(_cv, c, sz * 1.0, Color(GOLD, 0.38))
			_cv.draw_arc(c, sz * 0.74, 0.0, TAU, 32, Color(GOLD, 0.85), 1.8, true)
			var pt: Texture2D = _tex.get("pod_" + key)
			if pt != null:
				var big := sz * 1.18
				_cv.draw_texture_rect(pt, Rect2(c.x - big * 0.5, c.y - big * 0.5 - 2.0, big, big), false)
		else:   # still to earn
			var pt2: Texture2D = _tex.get("pod_" + key)
			if pt2 != null:
				_cv.draw_texture_rect(pt2, Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), false, Color(0.62, 0.65, 0.74, 1.0))

func _bar_fill(bar: Rect2, share: float, col: Color) -> void:
	_cv.draw_rect(bar, Color(1, 1, 1, 0.1))
	if share > 0.0:
		_cv.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(share, 0.0, 1.0), bar.size.y)), col)

# ------------------------------------------------------------------ input

# a tap on the page (a finger that travelled is a swipe, not a tap)
func _on_view_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		_press_pos = ev.global_position
		return
	if ev.global_position.distance_to(_press_pos) >= Gesture.SLOP or _drag:
		return
	_tap_at(ev.position)

# a tap at a point of the page (view coordinates): the Heat chip, a ready chest, a note, a stage, then the planet itself
func _tap_at(at: Vector2) -> void:
	if _g.is_empty() or absf(_pos - float(_area)) > 0.05:
		return   # (while the row glides nothing on it answers)
	var a := _area
	if _heat_on(a) and _pstate(a) > 0 and _heat_chip_rect(a).grow(12.0).has_point(at):
		Sfx.play("tap")
		_open_heat(a)
		return
	if not elite and _pstate(a) > 0:
		var taken := int(_taken[a])
		var earned := int(_earned[a])
		for k in range(taken, earned):
			if at.distance_to(_pod_pos(k)) < 30.0:
				_claim_chest(a)
				return
	for n in _notes:
		if int(n.a) == a and at.distance_to(_note_pos(int(n.s))) < NOTE_R + 8.0:
			_open_note(int(n.a), int(n.i))
			return
	var s := _stage_at(at)
	if s > 0:
		_tap_stage(s)
		return
	var c: Vector2 = _g.c
	if at.distance_to(c) < float(_g.r) or _title_rect(a).has_point(at):
		Sfx.play("tap")
		_open_planet(a)

# the stage whose node (its PLAY chip, its portrait) is under a point, 0 = none
func _stage_at(at: Vector2) -> int:
	var best := 0
	var best_d := 1e9
	for k in range(1, 11):
		var s := _area * 10 + k
		var p := _node_at(s)
		var hit := at.distance_to(p) < maxf(NODE_HIT, _node_r(s) + 6.0)
		if not hit and s == unlocked and not _all_done:   # its PLAY chip
			hit = Rect2(p.x - 32.0, p.y + _node_r(s) + 2.0, 64.0, 30.0).has_point(at)
		if not hit and StageData.boss_kind(s) != "":   # the boss standing on it
			hit = _portrait_rect(s).grow(4.0).has_point(at)
		if hit:
			var dd := at.distance_to(p)
			if dd < best_d:
				best_d = dd
				best = s
	return best

# the node dips under the finger, then its sheet slides up
func _tap_stage(s: int) -> void:
	_dip_s = s
	_dip_ms = Time.get_ticks_msec()
	Sfx.play("tap")
	var ov := _overlays[_area]
	_dip_n += 1   # (a new target each tap: the same key retargets, so a second tap still redraws through its dip)
	Motion.drive(self, &"dip", float(_dip_n - 1), float(_dip_n), Motion.SETTLE, func(_x: float) -> void:
		if is_instance_valid(ov):
			ov.queue_redraw())
	await get_tree().create_timer(0.11).timeout
	if is_inside_tree() and not _card_open():
		_open_card(s)

# ---- the sideways swipe (Gesture: decided once at SLOP, one owner a touch; as the Expedition picker does it)
func _input(ev: InputEvent) -> void:
	if _view == null or not is_instance_valid(_view) or not _view.is_visible_in_tree():
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if Gesture.sending():
			return
		if mb.pressed:
			if _drag:
				_let_go()
			var top := SheetDrag.top_layer()
			_down = _view.get_global_rect().has_point(mb.position) and not _card_open() and (top == null or top.is_ancestor_of(_view)) and get_node_or_null("Moment") == null
			_drag = false
			_from = mb.position
			_vt.reset()
			_vt.add(Time.get_ticks_usec(), mb.position)
			return
		if not _down:
			return
		_down = false
		if _drag:
			_vt.add(Time.get_ticks_usec(), mb.position)
			_let_go()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion and _down:
		var mm := ev as InputEventMouseMotion
		if Gesture.sending():
			return
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			_down = false
			if _drag:
				_let_go()
			return
		_vt.add(Time.get_ticks_usec(), mm.position)
		if not _drag:
			var ax := Gesture.axis(mm.position - _from)
			if ax == Gesture.AXIS_NONE:
				return
			if ax != Gesture.AXIS_X or not Gesture.claim(self):
				_down = false
				return
			_drag = true
			_from = mm.position
			Motion.stop(self, "@planets")
			_pos0 = _pos
			Gesture.cancel_press(get_viewport())   # the corner button under the finger lets go: this touch is the swipe's
		var x := _pos0 - (mm.position.x - _from.x) / maxf(_view.size.x * 0.9, 1.0)
		var top_n := float(StageData.AREAS.size() - 1)
		if x < 0.0:   # past the first or last: a rubber band
			x = -0.25 * (1.0 - 1.0 / (-x / 0.25 + 1.0))
		elif x > top_n:
			x = top_n + 0.25 * (1.0 - 1.0 / ((x - top_n) / 0.25 + 1.0))
		_paint(x)
		get_viewport().set_input_as_handled()

# the lift was lost (Gesture.touch_ended): the row goes to a planet, never left between two
func gesture_lost() -> void:
	if _drag:
		_down = false
		_let_go()

func _let_go() -> void:
	_drag = false
	Gesture.release(self)
	var vx := _vt.velocity().x
	var last := StageData.AREAS.size() - 1
	var to := clampi(roundi(_pos), 0, last)
	if absf(vx) > FLICK:
		to = clampi(floori(_pos) + 1 if vx < 0.0 else ceili(_pos) - 1, 0, last)
	_go(to, -vx / maxf(_view.size.x * 0.9, 1.0) if absf(vx) > 1.0 else 0.0)

func _build_top(elite_open: bool) -> void:
	var bar := ColorRect.new()
	bar.color = Color(0.027, 0.047, 0.094, 0.96)
	bar.position = Vector2.ZERO
	bar.size = Vector2(4000, _top_h)
	add_child(bar)
	var back := UIKit.ghost_button("Back", 13)   # the same Back as every other page
	back.position = Vector2(12, 10.0 + _safe_t)
	back.size = UIKit.BACK_SIZE
	back.pressed.connect(_go_home)
	add_child(back)
	# the page title on the left after Back, as on every other page (overnight UI review 2026-12-05: it was centred)
	var title := UIKit.screen_title("Campaign")
	title.name = "PageTitle"
	title.position = Vector2(back.position.x + UIKit.BACK_SIZE.x + 10.0, back.position.y)
	title.size = Vector2(220.0, UIKit.BACK_SIZE.y)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)
	var st := UIKit.label("★ %d / %d" % [Campaign.total_stars(_d), StageData.MAX_STAGE * 3], 13, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	st.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	st.offset_left = -120.0
	st.offset_right = -SIDE
	st.offset_top = 23.0 + _safe_t
	add_child(st)
	if elite_open:
		# Standard | Elite: the same planets, two ladders
		var tabs := UIKit.sub_tabs(["Standard", "Elite"], 1 if elite else 0, func(i: int):
			if (i == 1) != elite:
				get_tree().root.set_meta("campaign_elite", i == 1)
				get_tree().reload_current_scene())
		# (review 2026-12-04: no swipe here. A pick reloads the whole map, and a sideways drag on the page glides between
		# planets.)
		(tabs as TabStrip).swipe = false
		tabs.set_anchors_preset(Control.PRESET_TOP_WIDE)
		tabs.offset_left = SIDE
		tabs.offset_right = -SIDE
		tabs.offset_top = 62.0 + _safe_t
		tabs.offset_bottom = 98.0 + _safe_t
		add_child(tabs)

# the shared bottom sheet: returns its VBox (tap outside closes it)
func _sheet() -> VBoxContainer:
	# (2026-12-02, menu pass) the HOUSE sheet, as every other pop-up: UIKit.sheet_frame (the lit surface, the
	# handle, the blurred dim with its own screen copy; the phone's Back closes it through its dim)
	_close_card()
	var r := UIKit.sheet_frame(self)
	_card_layer = r.layer
	return r.body

# one round enemy face for the stage sheet (as Home's "This stage" row): a gold edge on a boss; an
# enemy never met, or anything on a locked stage, is a dark shape with a question mark
func _face(e: Dictionary, px: float, seen: bool) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.04, 0.08, 0.92), UIKit.GOLD if e.boss else Color(1, 1, 1, 0.12), px * 0.5, 2 if e.boss else 1))
	var tr := TextureRect.new()
	tr.texture = StageIntel.tex(String(e.id))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset := px * 0.14
	tr.offset_left = inset
	tr.offset_top = inset
	tr.offset_right = -inset
	tr.offset_bottom = -inset
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	if not seen:
		tr.modulate = Color(0.16, 0.2, 0.28, 1.0)
		var q := UIKit.title("?", int(px * 0.5), Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.add_child(q)
	return p

# what clearing stage s opens, "" when nothing (Goals names the next stage that opens something)
func _opens(s: int) -> String:
	var g := Goals.stage_goal(s)
	if g.is_empty() or int(g.get("stage", 0)) != s:
		return ""
	var txt := String(g.get("text", ""))
	var k := txt.find(": ")
	return txt.substr(k + 2) if k >= 0 else txt

# THE STAGE SHEET: who waits there, its three star goals, what a first clear pays, and one gold PLAY
func _open_card(s: int) -> void:
	var v := _sheet()
	var kind := StageData.boss_kind(s)
	var a := StageData.area_index(s)
	var locked := s > unlocked
	if kind != "":   # a boss stage shows its boss, large, at the top (AUDIT-au_modes 11; PREMIUM-PLAN B7)
		v.add_child(_boss_banner(s, kind, locked))
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	head.add_child(UIKit.label("%s%s" % [String(StageData.area(s).name), "  ·  Elite" if elite else ""], 12, ELITE if elite else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title("%d  %s" % [s, StageData.stage_name(s)], 22, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	# the enemies of the stage as faces
	var seen: Array = Array(_d.get("seen_enemies", []))
	var faces := HBoxContainer.new()
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.add_theme_constant_override("separation", 8)
	for e in StageIntel.short(s, 6):
		faces.add_child(_face(e, 46.0, (DevTools.on or seen.has(e.id)) and not locked))
	v.add_child(faces)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 8)
	chips.add_child(UIKit.chip("%d waves" % StageData.wave_count(s), UIKit.CYAN))
	if kind == "boss":
		chips.add_child(UIKit.chip("Boss", BOSS_COL))
	elif kind == "mini":
		chips.add_child(UIKit.chip("Mini-boss", MINI_COL))
	v.add_child(chips)   # (no weakness chip since Rudy's phone notes 7 Dec, Modes 10: Home says the element)
	if locked:
		var lk := UIKit.iconed(_tex.get("padlock"), "Clear %sstage %d first" % ["Elite " if elite else "", s - 1], 13, UIKit.SOFT, 14.0)
		lk.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(lk)
		return
	if not elite:
		# the three stars as goals, lit when earned
		var n := _stars_of(s)
		var gp := PanelContainer.new()
		var gs := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.0), 16)
		gs.content_margin_left = 14
		gs.content_margin_right = 14
		gs.content_margin_top = 8
		gs.content_margin_bottom = 8
		gp.add_theme_stylebox_override("panel", gs)
		var gv := VBoxContainer.new()
		gv.add_theme_constant_override("separation", 3)
		gp.add_child(gv)
		for k in 3:
			var got := k < n
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 9)
			row.add_child(UIKit.label("★", 17, GOLD if got else Color(1, 1, 1, 0.22)))
			var gl := UIKit.label(Promotion.untouched_text() if k == 2 else String(GOALS[k]), 13, UIKit.TEXT if got else UIKit.SOFT)
			gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(gl)
			if got:
				row.add_child(UIKit.label("✓", 15, GREEN))
			gv.add_child(row)
		v.add_child(gp)
		# a first clear pays once: pilot XP, and whatever the stage opens
		if s == unlocked and s > _cleared and not DevTools.on:
			var rw := HBoxContainer.new()
			rw.alignment = BoxContainer.ALIGNMENT_CENTER
			rw.add_theme_constant_override("separation", 8)
			rw.add_child(UIKit.label("First clear", 12, UIKit.SOFT))
			var xp := PanelContainer.new()
			xp.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CYAN, 0.16), 11, Vector2(9, 3)))
			xp.add_child(UIKit.iconed(UIKit.ic("q_xp", "st_xp"), "+%d XP" % Turrets.first_clear_bonus(s), 12, UIKit.TEXT, 15.0))
			rw.add_child(xp)
			var op := _opens(s)
			if op != "" and op.length() <= 26:
				var oc := PanelContainer.new()
				oc.add_theme_stylebox_override("panel", UIKit.pill(Color(GOLD, 0.16), 11, Vector2(9, 3)))
				oc.add_child(UIKit.iconed(_tex.get("padlock"), op.left(1).to_upper() + op.substr(1), 12, GOLD, 12.0))
				rw.add_child(oc)
			v.add_child(rw)
	if _heat_on(a):   # HEAT: the planet's dial, right above PLAY (the whole planet plays at it)
		v.add_child(_heat_stepper(a, true, func(): pass))
	var cost := 0 if DevTools.on else Energy.cost(elite, s)
	var play := UIKit.gold_button("PLAY" if cost <= 0 else "PLAY   ·   %d %s" % [cost, Energy.WORD.to_lower()], 18)
	play.custom_minimum_size = Vector2(0, 52)
	play.pressed.connect(func():
		_select(s)
		if Energy.try_play(self, elite, s):   # a stage costs power tokens (stages 1-5 free)
			_leave("res://battle.tscn"))
	v.add_child(play)
	if not elite and Bounties.open(Progress.read(), s):   # the bounty right under PLAY, not last under two buttons (phone notes 7 Dec, Modes 9)
		v.add_child(_bounty_row(s))
	var sel := UIKit.ghost_button("Set as my stage on Home", 13)
	sel.custom_minimum_size = Vector2(0, 40)
	sel.pressed.connect(func():
		_select(s)
		_leave("res://hub.tscn"))
	v.add_child(sel)

# THE BOSS OF A BOSS STAGE at the top of its sheet: Luna's painting of him large in a soft light of his kind's colour,
# his name under it. Never met (or the stage locked) = his dark shape and "???": the sheet does not spoil him.
const BOSS_BANNER_H := 124.0
func _boss_banner(s: int, kind: String, locked: bool) -> Control:
	var bid := StageData.boss_id(s, kind == "mini")
	var seen: bool = DevTools.on or (Array(_d.get("seen_enemies", [])).has(bid) and not locked)
	var bcol := BOSS_COL if kind == "boss" else MINI_COL
	var box := VBoxContainer.new()
	box.name = "BossBanner"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0, BOSS_BANNER_H)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := _boss_tex(s)
	stage.draw.connect(func() -> void:
		var c := Vector2(stage.size.x * 0.5, stage.size.y * 0.55)
		Backdrop.soft_glow(stage, c, BOSS_BANNER_H * 0.62, Color(bcol, 0.3 if seen else 0.12))
		if tex == null:
			return
		var bh := BOSS_BANNER_H - 6.0
		var bw := bh * float(tex.get_width()) / float(tex.get_height())
		if bw > stage.size.x * 0.7:
			bw = stage.size.x * 0.7
			bh = bw * float(tex.get_height()) / float(tex.get_width())
		stage.draw_texture_rect(tex, Rect2(c.x - bw * 0.5, stage.size.y - bh, bw, bh), false, Color.WHITE if seen else Color(0.1, 0.12, 0.19, 0.97)))
	box.add_child(stage)
	var nm := UIKit.title((StageIntel.name_of(bid).to_upper() if seen else "???"), 15, bcol if seen else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(nm)
	return box

# the stage's bounty (Bounties): its restriction, what it pays once, and the button that starts it
func _bounty_row(s: int) -> PanelContainer:
	var won := Bounties.done(Progress.read(), s)
	var p := PanelContainer.new()
	var ps := UIKit.box(UIKit.CARD_HI, Color(GOLD, 0.0 if won else 0.35), 16)
	ps.content_margin_left = 12
	ps.content_margin_right = 12
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", ps)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var pic := TextureRect.new()
	pic.texture = Bounties.icon_of(s)
	pic.custom_minimum_size = Vector2(34, 34)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.modulate.a = 0.5 if won else 1.0
	h.add_child(pic)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(col)
	col.add_child(UIKit.label("Bounty  ·  %s" % Bounties.name_of(s), 13, UIKit.SOFT if won else GOLD))
	var line := UIKit.label(Bounties.text_of(s), 12, UIKit.SOFT if won else UIKit.TEXT)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(line)
	var rew := HBoxContainer.new()
	rew.add_theme_constant_override("separation", 9)
	rew.modulate.a = 0.45 if won else 1.0
	var r := Bounties.reward(s)
	for k in r:
		var tex: Texture2D = UIKit.ic("ic_crystal", "ui_crystal") if String(k) == "crystals" else Materials.icon(String(k))
		rew.add_child(UIKit.iconed(tex, str(int(r[k])), 12, UIKit.TEXT, 16.0))
	col.add_child(rew)
	if won:
		var ok := UIKit.label("✓  Done", 13, Color(0.45, 0.92, 0.6))
		ok.custom_minimum_size = Vector2(92, 0)
		ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ok.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ok)
		return p
	var go := UIKit.teal_button("BOUNTY", 14)
	go.custom_minimum_size = Vector2(92, 42)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		if not Energy.try_play(self, false, s):   # it costs the stage's power tokens, like any fight
			return
		var d := Progress.read()   # the ask is written only once the power is paid
		if Bounties.start(d, s):
			Progress.write(d)
			_leave("res://battle.tscn"))
	h.add_child(go)
	return p

# a story note: the commander, a title, a few lines. Reading it marks it read.
func _open_note(a: int, i: int) -> void:
	var note: Dictionary = Campaign.STORY[a][i]
	var d := Progress.read()
	if not Campaign.note_read(d, a, i):
		Campaign.mark_read(d, a, i)
		Progress.write(d)
	var v := _sheet()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var who := "res://ui/commander_%s.png" % ("urgent" if int(note.at) == 5 else "calm")
	if int(note.at) == 10 and ResourceLoader.exists("res://ui/commander_helmet_calm.png"):   # the note before the planet s boss: helmet on
		who = "res://ui/commander_helmet_calm.png"
	if ResourceLoader.exists(who):
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", UIKit.box(UIKit.CARD_HI, Color(UIKit.CYAN, 0.5), 16, 1))
		frame.custom_minimum_size = Vector2(84, 84)
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var tr := TextureRect.new()
		tr.texture = load(who)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.add_child(tr)
		row.add_child(frame)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 4)
	tv.add_child(UIKit.label("Commander  ·  %s" % String(StageData.AREAS[a].name), 11, UIKit.CYAN))
	tv.add_child(UIKit.title(String(note.title), 19, UIKit.TEXT))
	var body := UIKit.label(String(note.text), 13, UIKit.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(body)
	row.add_child(tv)
	v.add_child(row)
	var go := UIKit.gold_button("GOT IT", 17)
	go.custom_minimum_size = Vector2(0, 50)
	go.pressed.connect(_close_card)
	v.add_child(go)
	_refresh_marks()

# THE PLANET SHEET (Rudy's phone notes 7 Dec, Modes 10: a tap on a planet's box): its picture, its name and few words,
# its brief, its enemies with their names, its two bosses, what opens it, and its three star chests. No button: it is a
# page to read (the box's chests and stages are where you act).
func _open_planet(a: int) -> void:
	var v := _sheet()
	_preload_area(a)
	var reached := StageData.area_index(unlocked) >= a or _all_done
	var col := _area_col(a)
	# the picture: a wide strip of Luna's painting, the world's curve and its ground, in a frame lit in its colour
	var pt: Texture2D = _tex.get("planet_%d" % a)
	if pt != null:
		var frame := PanelContainer.new()
		frame.name = "PlanetPicture"
		var fs := UIKit.box(Color(0.01, 0.02, 0.05), Color(col, 0.55), 16, 1)
		fs.set_content_margin_all(0)
		frame.add_theme_stylebox_override("panel", fs)
		frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		frame.custom_minimum_size = Vector2(0, 118)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var at := AtlasTexture.new()
		at.atlas = pt
		var ts: Vector2 = pt.get_size()
		at.region = Rect2(ts.x * 0.04, ts.y * 0.3, ts.x * 0.92, ts.y * 0.46)
		var pic := TextureRect.new()
		pic.texture = at
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(pic)
		if reached:
			v.add_child(frame)
		else:   # a planet not reached: a dark, cool veil laid over the framed picture (review 7 Dec: a modulate on the
			# picture, or a veil inside the clipping frame, is lost on this renderer: the locked planet showed in full colour)
			var stack := PanelContainer.new()
			stack.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stack.add_child(frame)
			var veil := Panel.new()
			veil.name = "LockedVeil"
			veil.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.035, 0.08, 0.78), Color(col, 0.3), 16, 1))
			veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stack.add_child(veil)
			v.add_child(stack)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 1)
	head.add_child(UIKit.label("PLANET %d" % (a + 1), 12, col, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title(String(StageData.AREAS[a].name).to_upper(), 24, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.label(_tag(a), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	var brief := UIKit.label(String(StageData.AREAS[a].brief), 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(brief)
	# who lives here: the four kinds, then the two bosses, each face with its name (dark shapes when not reached)
	var fam := _family(a)
	var kinds := fam.slice(0, fam.size() - 1)
	var bosses := [StageData.boss_id(a * 10 + 1, true), StageData.boss_id(a * 10 + 1, false)]
	v.add_child(_planet_faces("Enemies", kinds, false, reached))
	v.add_child(_planet_faces("Bosses", bosses, true, reached))
	# what opens it (a planet not reached yet), else its stages
	var lk := UIKit.iconed(_tex.get("padlock") if not reached else null,
		("Beat the %s" % String(StageData.AREAS[a - 1].boss)) if not reached else ("Stages %d - %d" % [a * 10 + 1, a * 10 + 10]), 13, UIKit.SOFT, 14.0)
	lk.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(lk)
	if not elite:
		v.add_child(_planet_chests(a))

# a titled row of round faces with their names under them (the planet sheet)
func _planet_faces(title: String, ids: Array, boss: bool, seen: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.add_child(UIKit.title(title, 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	for id in ids:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 3)
		cell.custom_minimum_size = Vector2(86, 0)
		var fc := CenterContainer.new()
		fc.add_child(_face({"id": String(id), "boss": boss}, 56.0 if boss else 50.0, seen))
		cell.add_child(fc)
		var nm := UIKit.label(StageIntel.name_of(String(id)) if seen else "?", 12, UIKit.TEXT if seen else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_child(nm)
		row.add_child(cell)
	box.add_child(row)
	return box

# the planet's three star chests: Luna's pod at its tier, its star mark, and its state (opened, ready, still to earn)
func _planet_chests(a: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "StarChests"
	box.add_theme_constant_override("separation", 6)
	box.add_child(UIKit.title("Star chests", 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	var taken := Campaign.chests_taken(_d, a)
	var earned := Campaign.chests_earned(_d, a)
	for k in 3:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		var pod := TextureRect.new()
		pod.texture = _tex.get(("pod_open_" if k < taken else "pod_") + String(POD_KEYS[k]))
		pod.custom_minimum_size = Vector2(56, 56)
		pod.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pod.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if k < taken:
			pod.modulate = Color(0.6, 0.63, 0.7)
		cell.add_child(pod)
		cell.add_child(UIKit.label("★ %d" % int(Campaign.STAR_MARKS[k]), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		var state := "Opened" if k < taken else ("Ready" if k < earned else "+%d crystals" % int(Campaign.chest_reward(a, k).get("crystals", 0)))
		cell.add_child(UIKit.label(state, 12, GREEN if k < taken else (GOLD if k < earned else UIKit.SOFT), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(cell)
	box.add_child(row)
	return box

# THE REPLAY BUTTON (phone notes 7 Dec, Modes 7): the commander's face in the map's bottom-left corner; a tap opens the
# latest story note again (the story no longer pops up on every visit)
func _build_replay() -> void:
	var b := Button.new()
	b.name = "StoryReplay"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(52, 52)
	b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	b.offset_left = SIDE
	b.offset_right = SIDE + 52.0
	b.offset_top = -52.0 - 28.0   # (clear of the gesture strip)
	b.offset_bottom = -28.0
	for st in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, UIKit.box(Color(UIKit.CARD, 0.92), Color(UIKit.CYAN, 0.55), 26, 1))
	b.add_theme_stylebox_override("pressed", UIKit.box(UIKit.CARD_HI, Color(UIKit.CYAN, 0.8), 26, 1))
	b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var face := TextureRect.new()
	face.texture = _tex.get("cmd_calm")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	face.offset_left = 3.0
	face.offset_top = 3.0
	face.offset_right = -3.0
	face.offset_bottom = -3.0
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(face)
	b.pressed.connect(func():
		var ln := Campaign.latest_note(Progress.read())
		if not ln.is_empty():
			Sfx.play("tap")
			_open_note(int(ln[0]), int(ln[1])))
	UIKit.press_fx(b)
	add_child(b)
	# a small replay mark on its corner (drawn: a circle arrow on a dark disc), outside the clipped face
	var mark := Control.new()
	mark.name = "ReplayMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	mark.offset_left = b.offset_right - 16.0
	mark.offset_right = b.offset_right + 4.0
	mark.offset_top = b.offset_top - 4.0
	mark.offset_bottom = b.offset_top + 16.0
	mark.draw.connect(func():
		var c := mark.size * 0.5
		mark.draw_circle(c, 10.0, Color(NIGHT, 0.98))
		mark.draw_circle(c, 8.5, UIKit.CYAN)
		mark.draw_arc(c, 4.6, -PI * 0.15, PI * 1.45, 18, NIGHT, 1.8, true)
		var tip := c + Vector2(cos(-PI * 0.15), sin(-PI * 0.15)) * 4.6
		mark.draw_colored_polygon(PackedVector2Array([tip + Vector2(-2.6, -2.8), tip + Vector2(2.8, -0.6), tip + Vector2(-0.4, 2.6)]), NIGHT))
	add_child(mark)

# a planet's next star chest: pay it out and show what was in it
func _claim_chest(a: int) -> void:
	var d := Progress.read()
	var r := Campaign.claim(d, a)
	if r.is_empty():
		return
	Progress.write(d)
	Sfx.play("claim")
	_refresh_marks()
	# BIG: a star chest opens like every pod (ChestReveal), wearing its own gold star; the first of a
	# planet is the Uncommon pod, the second the Epic, the third the Legendary
	ChestReveal.show(self, String(["u", "e", "l"][clampi(Campaign.chests_taken(d, a) - 1, 0, 2)]), r, Callable(), {"title": "STAR CHEST", "badge": "star", "save": d})

func _close_card() -> void:
	if _card_open():
		UIKit.close_sheet(_card_layer)
	_card_layer = null

func _card_open() -> bool:
	return _card_layer != null and is_instance_valid(_card_layer) and not _card_layer.is_queued_for_deletion() and not _card_layer.has_meta("closing")

func _select(s: int) -> void:
	selected = s
	var d := Progress.read()
	d["selected_stage"] = s
	d["selected_elite"] = elite
	d["stage_elite" if elite else "stage_std"] = s   # that ladder's own pick on Home (hub.gd _stage_of)
	Promotion.clear_ask(d)   # a Campaign stage chosen on purpose: no mode request left in the save flies instead (night round 2)
	Progress.write(d)

func _go_home() -> void:
	var back := String(get_tree().root.get_meta("campaign_back", "res://hub.tscn"))
	if get_tree().root.has_meta("campaign_back"):
		get_tree().root.remove_meta("campaign_back")
	if back == "res://modes.tscn":   # to Home on the Modes tab, with its bar (Modes alone had none)
		get_tree().root.set_meta("hub_tab", "NavModes")
		back = "res://hub.tscn"
	_leave(back)

# the phone's Back (AppGuard.go_back, once no sheet is open): the same way out as the Back button (review 7 Dec: it went
# straight Home and left Modes' "campaign_back" and the Elite pick behind, so the next Map visit came back to Modes, or
# opened on Elite)
func phone_back() -> void:
	_go_home()

func _leave(path: String) -> void:
	if get_tree().root.has_meta("campaign_elite"):   # the next visit starts on Standard unless Modes says Elite
		get_tree().root.remove_meta("campaign_elite")
	if get_tree().root.has_meta("campaign_back"):   # (review 7 Dec: Modes > map > PLAY left it behind, so Home's Map chip
		get_tree().root.remove_meta("campaign_back")   # later sent Back to the Modes tab instead of Home)
	UIKit.go(self, path)

# capture hooks (tools/dev/capture.gd passes strings)
func _dbg_card(s) -> void:
	_open_card(int(s))

func _dbg_note(a, i) -> void:
	_open_note(int(a), int(i))

func _dbg_planet(a) -> void:   # capture hook: planet a's sheet (CAP_CALL="_dbg_planet|2")
	_dbg_show(a)
	_open_planet(int(a))

func _dbg_chest(a) -> void:
	_claim_chest(int(a))

func _dbg_show(a) -> void:   # show planet a at once (no glide)
	var n := clampi(int(a), 0, StageData.AREAS.size() - 1)
	if n != _area:
		_area = n
		_show(n, false)
	Motion.stop(self, "@planets")
	_paint(float(n))

func _dbg_stage(s) -> void:   # show stage s's planet (no glide)
	_dbg_show(StageData.area_index(int(s)))

func _dbg_tap(s) -> void:   # tap stage s as a finger would (the dip, then the sheet)
	_dbg_stage(s)
	_tap_at(_node_at(int(s)))

func _dbg_at(x) -> void:   # captures: the row held between two planets (CAP_CALL="_dbg_at|2.5"): mid-glide
	Motion.stop(self, "@planets")
	_paint(float(x))

func _dbg_cleared(a) -> void:   # captures: planet a's "planet cleared" moment (then the glide on)
	_dbg_show(a)
	_planet_cleared(int(a))

func _dbg_heat(a) -> void:   # capture hook: the Heat sheet of planet a (CAP_CALL="_dbg_heat|0")
	_dbg_show(a)
	_open_heat(int(a))

# ==== HEAT (LONGEVITY-MAP.md item 6; the rules in heat.gd) ====
# A planet whose ten stages are all cleared shows a HEAT chip under its name (the step chosen, then its badges).
# A tap opens the Heat sheet: the step (- n +), what it does (like which stage, its twists, its pay), what its
# first clear pays, the two badges, and one gold PLAY on the planet's boss stage, the stage that clears a step.
# The stage sheet of any stage of that planet carries the same - n + row above its PLAY.
var _heat_sb: StyleBoxFlat = null

func _heat_on(a: int) -> bool:
	return not elite and Heat.cleared(_d, a)

func _heat_text(a: int) -> String:
	var h := Heat.pick(_d, a)
	return ("HEAT %d" % h) if h > 0 else "HEAT"

# the chip under the planet's tag, in the middle (its badges, when won, beside it)
func _heat_chip_rect(a: int) -> Rect2:
	var w := _title_font.get_string_size(_heat_text(a), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 22.0
	var bw := float(Heat.badges(_d, a)) * 21.0
	return Rect2(float(_g.get("w", 480.0)) * 0.5 - (w + bw) * 0.5, _title_y() + 58.0, w, 24.0)

func _draw_heat_chip(a: int) -> void:
	if _heat_sb == null:
		_heat_sb = StyleBoxFlat.new()
		_heat_sb.set_corner_radius_all(11)
		_heat_sb.set_border_width_all(1)
		_heat_sb.anti_aliasing = true
	var rc := _heat_chip_rect(a)
	var on := Heat.pick(_d, a) > 0
	_heat_sb.bg_color = Color(Heat.COL, 0.22 if on else 0.1)
	_heat_sb.border_color = Color(Heat.COL, 0.85 if on else 0.5)
	_cv.draw_style_box(_heat_sb, rc)
	if on:   # the lit top edge (rule 7: no flat chip)
		_cv.draw_line(rc.position + Vector2(9.0, 1.5), Vector2(rc.end.x - 9.0, rc.position.y + 1.5), Color(Heat.COL.lightened(0.5), 0.5), 1.0, true)
	_cv.draw_string(_title_font, Vector2(rc.position.x + 11.0, rc.position.y + 17.0), _heat_text(a), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Heat.COL.lightened(0.25) if on else Color(Heat.COL, 0.85))
	for i in Heat.badges(_d, a):   # Heat 5 and Heat 10 cleared (placeholder trophies until Luna's Heat badges)
		var bt: Texture2D = UIKit.ic(Heat.badge_icon(int(Heat.BADGES[i])))
		if bt != null:
			_cv.draw_texture_rect(bt, Rect2(rc.end.x + 5.0 + i * 21.0, rc.position.y + 2.0, 20.0, 20.0), false)

# the - n + row; `compact` = the stage sheet's slim row. on_change runs after a step is picked and saved.
func _heat_stepper(a: int, compact: bool, on_change: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	if compact:
		var hl := UIKit.title("HEAT", 15, Heat.COL)
		hl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(hl)
	var minus := UIKit.ghost_button("−", 20 if compact else 24)
	var plus := UIKit.ghost_button("+", 20 if compact else 24)
	var bsz := Vector2(46, 38) if compact else Vector2(58, 48)
	minus.custom_minimum_size = bsz
	plus.custom_minimum_size = bsz
	var num := UIKit.title("", 22 if compact else 34, Heat.COL, HORIZONTAL_ALIGNMENT_CENTER)
	num.custom_minimum_size = Vector2(56 if compact else 96, 0)
	num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tw := HBoxContainer.new()   # (compact) the step's twist icons, beside it
	tw.add_theme_constant_override("separation", 4)
	var paint := func() -> void:
		var h := Heat.pick(_d, a)
		num.text = str(h) if h > 0 else "OFF"
		minus.disabled = h <= 0
		plus.disabled = h >= Heat.top_pick(_d, a)
		minus.modulate.a = 0.35 if minus.disabled else 1.0
		plus.modulate.a = 0.35 if plus.disabled else 1.0
		for c in tw.get_children():
			c.queue_free()
		if compact:
			for m in Heat.mods(h):
				var ti := TextureRect.new()
				ti.texture = Promotion.mod_icon(String(m))
				ti.custom_minimum_size = Vector2(22, 22)
				ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ti.modulate = Promotion.BAD_COL
				ti.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				tw.add_child(ti)
	var go_step := func(dn: int) -> void:
		var d := Progress.read()
		Heat.set_pick(d, a, Heat.pick(d, a) + dn)
		Progress.write(d)
		_d = d
		Sfx.play("tap")
		paint.call()
		_overlays[a].queue_redraw()
		on_change.call()
	minus.pressed.connect(func(): go_step.call(-1))
	plus.pressed.connect(func(): go_step.call(1))
	row.add_child(minus)
	row.add_child(num)
	row.add_child(plus)
	if compact:
		row.add_child(tw)
	paint.call()
	return row

# THE HEAT SHEET of planet a
func _open_heat(a: int) -> void:
	var v := _sheet()
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	head.add_child(UIKit.label(String(StageData.AREAS[a].name), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title("HEAT", 22, Heat.COL, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 10)
	var fill := func() -> void:
		_heat_info(info, a)
	v.add_child(_heat_stepper(a, false, fill))
	v.add_child(info)
	fill.call()
	var boss := Heat.boss_stage(a)
	var cost := 0 if DevTools.on else Energy.cost(false, boss)
	var play := UIKit.gold_button(("PLAY STAGE %d" % boss) if cost <= 0 else "PLAY STAGE %d   ·   %d %s" % [boss, cost, Energy.WORD.to_lower()], 18)
	play.custom_minimum_size = Vector2(0, 52)
	play.pressed.connect(func():
		_select(boss)
		if Energy.try_play(self, false, boss):
			_leave("res://battle.tscn"))
	v.add_child(play)

# what the picked step does, what its first clear pays, the two badges
func _heat_info(box: VBoxContainer, a: int) -> void:
	for c in box.get_children():
		c.queue_free()
	var h := Heat.pick(_d, a)
	var bst := Heat.best(_d, a)
	var boss := Heat.boss_stage(a)
	var card := PanelContainer.new()
	var cs := UIKit.box(UIKit.CARD_HI, Color(Heat.COL, 0.35 if h > 0 else 0.0), 16)
	cs.content_margin_left = 14
	cs.content_margin_right = 14
	cs.content_margin_top = 10
	cs.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", cs)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)
	box.add_child(card)
	if h <= 0:
		cv.add_child(UIKit.label("More enemies, more pay", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var chips := HBoxContainer.new()
		chips.alignment = BoxContainer.ALIGNMENT_CENTER
		chips.add_theme_constant_override("separation", 8)
		chips.add_child(UIKit.chip("More enemies", Heat.COL))
		chips.add_child(UIKit.chip(Heat.like_text(boss, h, Heat.top(_d)), UIKit.CYAN))
		chips.add_child(UIKit.chip("Pay x%s" % String.num(Heat.pay(h), 1), UIKit.GOLD))
		cv.add_child(chips)
		var mods := Heat.mods(h)
		if not mods.is_empty():
			cv.add_child(Promotion.mods_row(mods, 11, 18.0, false, true))
	# the step's first clear
	var fr := HBoxContainer.new()
	fr.alignment = BoxContainer.ALIGNMENT_CENTER
	fr.add_theme_constant_override("separation", 8)
	if h > bst:
		fr.add_child(UIKit.label("First clear", 12, UIKit.SOFT))
		var rw := Heat.first_reward(h)
		for k in rw:
			var pc := PanelContainer.new()
			pc.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.14), 11, Vector2(8, 3)))
			pc.add_child(UIKit.iconed(Materials.icon(String(k)), "+%d" % int(rw[k]), 12, UIKit.TEXT, 18.0))
			fr.add_child(pc)
		box.add_child(fr)
		box.add_child(UIKit.label("Beat stage %d at Heat %d" % [boss, h], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	elif h > 0:
		fr.add_child(UIKit.label("Cleared", 13, GREEN))
		fr.add_child(UIKit.label("✓", 15, GREEN))
		box.add_child(fr)
	# the planet's two badges, lit when earned
	var br := HBoxContainer.new()
	br.alignment = BoxContainer.ALIGNMENT_CENTER
	br.add_theme_constant_override("separation", 28)
	for b in Heat.BADGES:
		var got := bst >= int(b)
		# (key lunaart: Luna's two Heat badges at SHOWCASE size, the picture over its name; they stood 26 px beside it)
		var bi := VBoxContainer.new()
		bi.name = "HeatBadge%d" % int(b)
		bi.add_theme_constant_override("separation", 2)
		var bp := TextureRect.new()
		bp.texture = UIKit.ic(Heat.badge_icon(int(b)))
		bp.custom_minimum_size = Vector2(HEAT_BADGE_PX, HEAT_BADGE_PX)
		bp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bi.add_child(bp)
		bi.add_child(UIKit.label("Heat %d" % int(b), 12, UIKit.TEXT if got else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		bi.modulate.a = 1.0 if got else 0.4
		br.add_child(bi)
	box.add_child(br)
