extends Control
# The EXPEDITION page (Runs). THE LADDER since 2026-11-27: named expeditions, one open at a time, each several
# stages, each stage one BOARD (the Star Route board of 2026-11-26, Rudy: "you are
# travelling through a world, landing on these different paths ... like stepping stones ... a game
# within a game"). Three states, each built when you arrive at it:
#   no run     - THE PLANET PICKER (7 Dec, was the ladder list): one big planet an expedition, swiped or arrowed; the
#                beaten ones ticked, the open one with START (one stage s power, once), the next ones dimmed and locked
#   a run      - what he carries on top (health, shield, hull as thin bars, the cards and field works),
#                under it the MAP: platforms floating over the sky, a different LAYOUT every run (a soft
#                stain of light: violet under the riskier way, green under the safer). NO LINES between them: it
#                is a BOARD (2026-11-27) of small stepping stones with debris in the gaps that cannot
#                be hopped. The hero on duty stands on his platform. Tap a glowing stone: he hops
#                there; tap a glowing stop beside his stone: he lands and it opens (a fight starts; a
#                station slides a sheet up; after a won elite the ELITE PRIZE sheet). Two RETREATS a
#                run (the pips at the top, or tap where he came from). Tap anything else: a small
#                line says what it is. (A run saved before the board keeps its dotted lanes.)
#   run over   - beaten (the prize, when the next opens) or failed (coins by stages cleared, the lock), COLLECT
# Between two stages of an expedition: the FLY-ON (_fly_on), a short beat as the new board arrives.
# Motion rule: entrances play when you arrive; a tap changes only what changed (the map redraws from
# the run, the bars glide, the sheet slides): the page is never rebuilt inside a run.
# Platforms and lanes are code-drawn STAND-INS until Luna paints them (see _draw_platform).

const ROW_H := 112.0
const MAP_TOP := 104.0        # room above the boss
const MAP_BOT := 104.0
const R_PLAT := 30.0
const R_BOSS := 42.0
const R_START := 21.0
const HERO_R := 21.0
const HERO_UP := 22.0         # he hovers this far above the middle of his platform
const FLY_T := 0.62
const STATIONS := ["rest", "supply", "works", "card"]
const COL_HP := Color(0.44, 0.94, 0.72)
const COL_SHIELD := Color(0.31, 0.88, 1.0)
const COL_HULL := Color(0.8, 0.84, 0.95)

var d := {}
var run := {}
var _body: Control             # the state on show
var _sheets: Control           # the station sheet slides up in here
var _backdrop: MenuBackdrop
var _font: Font = preload("res://fonts/inter_text.tres")
var _title_font: Font = preload("res://fonts/oxanium_heavy.tres")
var _t := 0.0
# the run view
var _scroll: KineticScroll
var _map: Control
var _carry: Control
var _stop_label: Label
var _info: PanelContainer
var _info_box: HBoxContainer
var _info_tw: Tween
var _shown := {"hp": 1.0, "shield": 1.0, "hull": 1.0}   # the bars as drawn (they glide to the run's numbers)
var _hero_pos := Vector2.ZERO
var _hero_sq := Vector2.ONE    # squash / stretch of the token
var _hero_face: Texture2D
var _rig: PilotRigView          # THE HERO HIMSELF on the map (Rudy 2026-11-27: "the actual hero, not just an image of his head"):
                               # the moving top-down figure the fights use (HeroFight), flying from platform to platform
var _rig_last := Vector2.ZERO
var _rig_lean := 0.0
var _rig_thrust := 0.4         # how hard his jets burn (0.2 sinking .. 1.7 climbing)
var _jets: Node2D              # the light of his jets, under him
const RIG_H := 60.0            # how tall he is on the map
const RIG_UP := 22.0           # his middle sits this far above the token's old place (his feet hover just over the deck)
var _flying := false
var _trail: Array = []         # [pos, born]
var _busy := false             # a flight or a sheet is on: taps wait
var _ping_at := Vector2.ZERO   # a ring where he landed
var _ping_t := -9.0
var _tick_t := -9.0            # the tick of the platform he stands on pops when he arrives
var _press_pos := Vector2.ZERO
var _press_t := 0.0
var _tex := {}                 # icons and card pictures, loaded before they are drawn
# the sheet on show, for the checks (tools/dev/modes_check.gd, capture hooks)
var _sheet_pick: Array = []    # one Callable a choice
var _sheet_take := Callable()
var _left_fight := false       # the page found a fight he had left unfinished (Runs.unland): said once on arrival
# THE LANDED MAP (Expedition 1, 2026-12-04: exp_land.gd): Luna's painted surface, landmarks on its clearings
var _ld: ExpLand               # null = the floating board
var _amb_on := false           # the gentle pulse of the next stops runs (Motion.ambient: it parks when the screen rests)
var _ld_dirty := true          # something changed: draw the map once more
var _mist_t := 0.0             # the landed map's mist clock: counts only the time the map is drawn (_ld_process)
var _rv_u := 0.0               # how far along the path the rover is (0..1, Motion.timed drives it)
var _rv_path := PackedVector2Array()
var _rv_face := 1.0            # the rover faces right (1) or left (-1)
var _landing := false          # the landing dive is on
var _land_u := 1.0             # 0 = high above the planet, 1 = landed (Motion.timed drives it)
var _ld_veil: Control
var _ld_tw: Tween
var _ld_cache := {}            # the trails as strips (meshes) and the filler, on the page: made once a layout and width
var _ld_cache_k := ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop = MenuBackdrop.add_to(self)
	_body = Control.new()
	_body.set_anchors_preset(Control.PRESET_FULL_RECT)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	_sheets = Control.new()
	_sheets.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sheets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sheets)
	var sv := Progress.read()
	if Promotion.etrial_restore(sv):   # the hero an element trial borrowed goes back on duty (he flies the board)
		Progress.write(sv)
	_show_state(false)
	UIKit.enter(self)
	var ar := Runs.active(d)
	# (not on the attempt-over card: no board, no field works there; and not when _place_hero is about to open the
	# prize or a station sheet, which would send the hint away in under a second: it waits, unseen, for a later visit)
	if not ar.is_empty() and not Runs.over(ar) and not run.is_empty():
		var sheet_soon: bool = Runs.prize_due(run) or int(_stand()[0]) > int(run.get("step", 0))
		if not sheet_soon and _works_ahead():   # under the top strip and the bars he carries: the foot of the board is where he stands
			Hints.show(self, ["works"], _hint_top())

# where a hint card sits on this page: under the top strip (Back, the names, the lives) and the bars and cards he
# carries (_carry at its tallest), clear of the hero, who starts at the foot of the board (second look 2026-12-05)
func _hint_top() -> float:
	return 10.0 + SafeAreaMargin.top_inset(get_viewport()) + UIKit.BACK_SIZE.y + 8.0 + 62.0 + 8.0

func _process(delta: float) -> void:
	_t += delta
	if _ld != null and _map != null and is_instance_valid(_map):
		_ld_process(delta)
		return
	if _map != null and is_instance_valid(_map):
		_map.queue_redraw()
		_rig_step(delta)

func _rig_step(delta: float) -> void:
	if _rig != null and is_instance_valid(_rig):
		# HE FACES YOU (Rudy 2026-11-27: "he doesn't need to shoot, so the player can have a better look
		# at the hero ... not a flat image ... his jetpack kind of works"): Luna's front frame, turning a
		# little toward where he flies and leaning into it; his jets burn under him, harder as he climbs
		# (_draw_jets), and trail away from where he is going
		var at := _hero_pos + Vector2(0.0, -RIG_UP + (0.0 if _flying else sin(_t * 2.1) * 2.2))
		var vel: Vector2 = (at - _rig_last) / maxf(delta, 0.001)
		_rig_last = at
		_rig_lean = lerpf(_rig_lean, clampf(vel.x / 230.0, -1.0, 1.0), minf(1.0, delta * 9.0))
		_rig_thrust = lerpf(_rig_thrust, clampf(0.4 - vel.y / 220.0 + absf(vel.x) / 420.0, 0.2, 1.7) if _flying else 0.4, minf(1.0, delta * 10.0))
		_rig.visible = _ld == null or _ld.rover == null
		_rig.spin_override = 0.25 + _rig_lean * 0.09
		_rig.update(delta, at, -PI * 0.5, _rig_lean, 1.0 + _rig_thrust, vel.y if _flying else 0.0)
		if _jets != null and is_instance_valid(_jets):
			_jets.queue_redraw()

# true when the hero himself stands on the map (always, since he faces the player); else the round portrait token shows
func _hero_ok() -> bool:
	return _rig != null and is_instance_valid(_rig)

# HIS JETS (a layer of light under him): two flames from his pack, longer as he climbs, shorter as he
# sinks, swept back from where he flies. Luna's own flame for the hero (heroes/<id>/fight/flame.png).
# A hero who drifts or flies on wings (Hollow, Ember) has no jets: a soft light under him instead.
func _draw_jets() -> void:
	if _rig == null or not is_instance_valid(_rig) or not _rig.visible:
		return
	var h := RIG_H * PilotRig.SIZE
	var at := _rig.pos
	var col: Color = Heroes.element_color(Heroes.element_of(PilotRig.hero))
	var kit: Dictionary = HeroFight.SETS.get(PilotRig.fight_hero, {})
	var tx: Texture2D = _tex.get("jet")
	if (kit.get("jets", []) as Array).is_empty() or tx == null:
		Backdrop.soft_glow(_jets, at + Vector2(0, h * 0.5), h * (0.34 + 0.12 * _rig_thrust), Color(col, 0.22 + 0.1 * sin(_t * 3.0)))
		return
	var ang := -_rig_lean * 0.5
	for k in 2:
		var s := -1.0 if k == 0 else 1.0
		var flick := 0.86 + 0.14 * sin(_t * 31.0 + k * 2.1) + 0.06 * sin(_t * 53.0 + k)
		var ln := h * (0.2 + 0.5 * _rig_thrust) * flick
		var wd := h * 0.2
		_jets.draw_set_transform(at + Vector2(s * h * 0.115 - _rig_lean * h * 0.04, h * 0.3), ang, Vector2.ONE)
		_jets.draw_texture_rect(tx, Rect2(-wd * 0.5, -ln * 0.04, wd, ln), false, Color(1, 1, 1, 0.75 + 0.25 * flick))
	_jets.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Backdrop.soft_glow(_jets, at + Vector2(0, h * 0.42), h * 0.3 * (0.7 + 0.5 * _rig_thrust), Color(col, 0.16))

# ------------------------------------------------------------------ which state
func _show_state(fade: bool = true) -> void:
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	_map = null
	_carry = null
	_ld = null
	_pk_view = null   # (the planet picker, when it was on show: START builds the board in its place)
	_pk_tex.clear()   # (review 7 Dec: its three planets' pictures no longer stay in memory under the board)
	if _pk_drag:
		Gesture.release(self)
	_pk_down = false
	_pk_drag = false
	_backdrop.visible = true
	if _ld_veil != null and is_instance_valid(_ld_veil):
		_ld_veil.queue_free()
	_landing = false
	_close_sheet()
	d = Progress.read()
	if not d.has("exped") or d.has("run_lock") or (d.get("run") is Dictionary and d.run.has("planet")):   # a save from before the ladder, once
		var paid := Runs.migrate(d)
		Progress.write(d)
		if not paid.is_empty():
			_old_paid = paid
	run = Runs.active(d)
	if not run.is_empty() and Runs.unland(run):   # a fight he landed on and never finished (left from pause, or the game died): back where he stood
		_left_fight = true
		d["run"] = run
		if String(d.get("selected_mode", "")) == "run":   # (the fight never loaded: its ask must not start some later fight as this one)
			d["selected_mode"] = "normal"
		Progress.write(d)
	if not run.is_empty() and (Runs.ensure_map(run) or Runs.tick(run)):   # the clock ran out while he was away
		d["run"] = run
		Progress.write(d)
	var key := String(StageData.sector(Runs.content_stage(run)).get("bg", "hive_a")) if not run.is_empty() else String(StageData.sector(clampi(int(d.get("selected_stage", 1)), 1, StageData.MAX_STAGE)).get("bg", "hive_a"))
	_backdrop._key = key   # the sky of the family this stage rolled
	if run.is_empty():
		_build_start()
	elif Runs.over(run):
		_build_over()
	else:
		_build_run()
		if int(run.get("flew", 0)) > 0:   # he has just won a stage's final platform: the fly-on to the next board
			_fly_on()
			fade = false
	if fade:
		_body.modulate.a = 0.0
		_body.create_tween().tween_property(_body, "modulate:a", 1.0, 0.22)

# THE FLY-ON between stages, a short beat on arrival: the page comes up dark with "STAGE 2 OF 4" on
# it, the new board slides in under it as it clears, and he settles onto its landing pad.
const CLOCK_SHOW_S := 6 * 3600
var _old_paid := {}            # what a run from before the ladder paid when it was closed (said once, on the ladder)
func _fly_on() -> void:
	_busy = true
	var veil := Control.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)
	var dark := ColorRect.new()
	dark.color = Color(0.012, 0.024, 0.055, 0.94)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(dark)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(v)
	v.add_child(UIKit.label(Runs.exp_name(int(run.get("exp", 1))).to_upper(), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var big := UIKit.title("STAGE %d OF %d" % [Runs.stage_i(run) + 1, int(run.get("stages", 1))], 30, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(big)
	v.modulate.a = 0.0
	_body.position.y = -70.0
	Sfx.play("upgrade")
	var tw := create_tween()
	tw.tween_property(v, "modulate:a", 1.0, 0.22)
	tw.tween_interval(0.75)
	tw.tween_callback(func(): _squash())
	tw.set_parallel(true)
	tw.tween_property(veil, "modulate:a", 0.0, 0.5)
	tw.tween_property(_body, "position:y", 0.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.set_parallel(false)
	tw.tween_callback(func():
		veil.queue_free()
		_busy = _sheets.get_child_count() > 0   # (the prize of the final platform he just won may be up)
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty():
			r.erase("flew")
			d["run"] = r
			Progress.write(d)
			run = r)

func _frame() -> VBoxContainer:
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)   # (visual check 2026-12-03: 12 put Back 4 px off the other pages)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	root.add_theme_constant_override("margin_bottom", 0)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)
	return col

# the phone's Back (AppGuard.go_back, once no sheet is up): the Modes tab too, as the page's own Back
func app_back() -> void:
	UIKit.to_tab(self, "NavModes")

func _top_bar(col: VBoxContainer, text: String) -> HBoxContainer:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(func(): UIKit.to_tab(self, "NavModes"))   # back to the Modes tab it came from (Rudy 7 Dec: it went Home)
	top.add_child(back)
	var tl := UIKit.title(text, 22, UIKit.TEXT)
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tl)
	col.add_child(top)
	return top

func _chip(icon: Texture2D, text: String, col: Color = UIKit.TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD, 0.9), 15, Vector2(10, 4)))
	p.add_child(UIKit.iconed(icon, text, 13, col, 20.0))
	return p

func _reward_icon(kk: String) -> Texture2D:
	return UIKit.ic("ic_coin", "ui_coin") if kk == "coins" else (UIKit.ic("ic_crystal", "ui_crystal") if kk == "crystals" else (Materials.icon(kk) if Materials.is_material(kk) else Parts.icon(kk)))

# ------------------------------------------------------------------ no attempt: THE PLANET PICKER
# (Rudy 7 Dec, SETTLED-2026-12-07.md Modes point 8: "one big centred planet ... left/right to change planets"; the
# ladder list it replaces read as a list of stages.) One big planet from Luna's twelve paintings (planets/exp_<n>_*,
# cut by tools/cut_exp_planets.gd) in layers: the globe still (her light is painted on), only breathing and bobbing,
# the cloud ring turning slowly, the extra moving by its kind (PLANET_LOOK). Round arrows at its sides and a sideways
# swipe change the expedition; the layers part a little while it slides (parallax). Under it: the number and name,
# the length, the recommended level, the prize as ONE picture (tap: everything in it), then START or when it opens.
# Beaten: full colour with a green tick seal, no START. Locked: the picture dimmed, a padlock, "Clear stage N".
# It opens on the open expedition; the arrows go back to Expedition 1. Past 12 the twelve paintings repeat (until
# Luna paints more). Only the planet on show and its neighbours are loaded.
const PLANET_BODY_PX := 560.0   # the globe's width on the cut pictures (tools/cut_exp_planets.gd BODY_PX)
const PLANET_PICS := 12          # planets painted (exp_1 .. exp_12)
const PLANET_W := 340.0          # the globe's width on the page (smaller on a short screen)
const PLANET_AHEAD := 2          # locked expeditions past the open one one can look at (at least the twelve painted)
const PLANET_CLOUD_A := 0.5      # her cloud ring over the globe: half seen, so the planet reads through it
const PLANET_GAP := 1.15         # planets in the row stand this many page widths apart (a neighbour stays off screen)
const PK_WHAT := "Choose your path. Cards and health carry over."   # what an Expedition is, under its name (w1_modes finding 14)
const PLANET_FLICK := 400.0     # u/s: a swipe let go faster than this goes one planet on (TabPager.FLICK)
# how each extra moves (looked at one by one, 7 Dec): ring = an arc behind the globe and one in front, rocking a little;
# drift = flies across and comes round again; orbit = swings slowly round the globe, behind it; float = bobs and
# sways behind it; swirl = turns slowly and breathes; beam = sweeps a little from the lamp. k = its size against the
# globe's as she painted them (1.0), front = drawn in front of the globe. Planet 10 has none (her extra is blank).
const PLANET_LOOK := {
	1: {"x": "ring", "k": 1.4},                                                   # a teal glowing ring
	2: {"x": "drift", "k": 0.8, "front": true, "dir": Vector2(-0.72, -0.69)},    # three meteors flying up-left
	3: {"x": "orbit", "k": 1.4},                                                  # two grey moons
	4: {"x": "ring", "k": 1.3},                                                   # a ring of ice crystals
	5: {"x": "orbit", "k": 1.4},                                                  # a small old satellite
	6: {"x": "float", "k": 1.4},                                                  # paper lanterns
	7: {"x": "float", "k": 1.4},                                                  # floating rocks, green cracks
	8: {"x": "swirl", "k": 1.25},                                                 # two golden light wisps
	9: {"x": "float", "k": 1.35},                                                 # a wrecked fleet
	10: {"x": "none"},                                                            # (none painted)
	11: {"x": "beam", "k": 1.0, "front": true, "pivot": Vector2(-0.143, -0.836), "off": Vector2(0.134, 0.132)},   # the lighthouse's beam
	12: {"x": "ring", "k": 1.4},                                                  # a gold ring
}
var _pk_view: Control            # the planet stage (drawn by _pk_draw)
var _pk_info: VBoxContainer      # what is under it (built again when another expedition shows)
var _pk_left: Button
var _pk_right: Button
var _pk_i := 1                   # the expedition on show
var _pk_pos := 1.0               # where the row of planets stands (an expedition number; between two while it slides)
var _pk_total := PLANET_PICS
var _pk_tex := {}                # picture -> {"body", "clouds", "extra", "extra_back"}: the one on show and its neighbours
var _pk_t := 0.0                 # the planets' own clock (Motion.ambient: it parks when the screen rests)
var _pk_down := false
var _pk_drag := false
var _pk_from := Vector2.ZERO
var _pk_pos0 := 0.0
var _pk_vt := VelocityTracker.new()

func _build_start() -> void:
	var col := _frame()
	_top_bar(col, "EXPEDITION")
	var done := Runs.done(d)
	_pk_total = maxi(PLANET_PICS, done + 1 + PLANET_AHEAD)
	_pk_i = clampi(done + 1, 1, _pk_total)   # it opens on the open expedition
	_pk_pos = float(_pk_i)
	_pk_tex.clear()
	var stage := Control.new()
	stage.name = "PlanetStage"
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size = Vector2(0, 240)
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(stage)
	_pk_view = stage
	stage.draw.connect(_pk_draw)
	_pk_left = _pk_arrow("PrevPlanet", "chev_l", -1)
	_pk_right = _pk_arrow("NextPlanet", "chev_r", 1)
	stage.add_child(_pk_left)
	stage.add_child(_pk_right)
	stage.resized.connect(_pk_place_arrows)
	_pk_info = VBoxContainer.new()
	_pk_info.name = "PlanetInfo"
	_pk_info.add_theme_constant_override("separation", 8)
	_pk_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_pk_info)
	var foot := Control.new()
	foot.custom_minimum_size = Vector2(0, 18)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_pk_show(_pk_i, false)
	Motion.ambient(stage, func(dt: float) -> void:
		_pk_t += dt
		if is_instance_valid(stage):
			stage.queue_redraw(), func() -> void: pass, 20.0)

# a round dark arrow at the planet's side
func _pk_arrow(node_name: String, icon_name: String, step: int) -> Button:
	var b := Button.new()
	b.name = node_name
	b.custom_minimum_size = Vector2(46, 46)
	TouchPad.pad(b)   # (touch area 50 x 50: REVIEW-fuelcap.md)
	b.size = Vector2(46, 46)
	b.icon = Icons.get_icon(icon_name)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 20)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, UIKit.box(Color(UIKit.CARD, 0.85), UIKit.T_BORDER, 23.0, 1))
	b.add_theme_stylebox_override("pressed", UIKit.box(Color(UIKit.CARD_HI, 0.95), Color(UIKit.GOLD, 0.4), 23.0, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.press_fx(b)
	b.pressed.connect(func(): _pk_go(_pk_i + step))
	return b

func _pk_place_arrows() -> void:
	if _pk_view == null or not is_instance_valid(_pk_view):
		return
	var cy := _pk_centre().y
	_pk_left.position = Vector2(0, cy - 23.0)
	_pk_right.position = Vector2(_pk_view.size.x - 46.0, cy - 23.0)

func _pk_pic(n: int) -> int:
	return (maxi(n, 1) - 1) % PLANET_PICS + 1

# "beaten", "open" (the one he can take next, maybe still waiting) or "locked"
func _pk_state(n: int) -> String:
	var done := Runs.done(d)
	return "beaten" if n <= done else ("open" if n == done + 1 else "locked")

func _pk_size() -> float:
	if _pk_view == null:
		return PLANET_W
	return minf(PLANET_W, minf(_pk_view.size.y * 0.72, _pk_view.size.x * 0.76))

func _pk_centre() -> Vector2:
	return Vector2(_pk_view.size.x * 0.5, _pk_view.size.y * 0.5 - 12.0)

# the pictures of one planet (loaded once; dropped again when it is no longer on show or next to it)
func _pk_layers(pic: int) -> Dictionary:
	if _pk_tex.has(pic):
		return _pk_tex[pic]
	var out := {}
	for k in ["body", "clouds", "extra", "extra_back"]:
		var p := "res://planets/exp_%d_%s.png" % [pic, k]
		if ResourceLoader.exists(p):
			out[k] = load(p)
	if not out.has("body"):   # (a planet not painted yet: the Modes bar's planet stands in)
		out["body"] = UIKit.ic("modes_planet", "ic_planet")
	_pk_tex[pic] = out
	return out

func _pk_keep(n: int) -> void:
	var want: Array[int] = []
	for m in [n - 1, n, n + 1]:
		if m >= 1 and m <= _pk_total:
			want.append(_pk_pic(m))
	for pic in _pk_tex.keys():
		if not want.has(int(pic)):
			_pk_tex.erase(pic)
	for pic in want:
		_pk_layers(pic)

# show expedition n: the row slides to it, what is under it is built for it
func _pk_go(n: int, v0: float = 0.0) -> void:
	if _pk_view == null or not is_instance_valid(_pk_view):
		return
	n = clampi(n, 1, _pk_total)
	if n != _pk_i:
		_pk_i = n
		_pk_show(n, true)
		Sfx.play("tap")
	var s := Motion.drive(_pk_view, &"pk", _pk_pos, float(n), Motion.SETTLE if v0 != 0.0 else Motion.SPATIAL, _pk_paint)
	if s != null and v0 != 0.0:
		s.v = v0

func _pk_paint(x: float) -> void:
	_pk_pos = x
	if _pk_view != null and is_instance_valid(_pk_view):
		_pk_view.queue_redraw()

func _pk_show(n: int, fade: bool) -> void:
	_pk_keep(n)
	for ch in _pk_info.get_children():
		_pk_info.remove_child(ch)
		ch.queue_free()
	_pk_fill(_pk_info, n)
	_pk_left.disabled = n <= 1
	_pk_left.modulate.a = 0.3 if n <= 1 else 1.0
	_pk_right.disabled = n >= _pk_total
	_pk_right.modulate.a = 0.3 if n >= _pk_total else 1.0
	if fade:   # (review 7 Dec: it faded from 1 to 1, so nothing showed; the new text now fades in)
		_pk_info.modulate.a = 0.0
		Motion.to(_pk_info, "modulate:a", 1.0, Motion.FADE)
	if _pk_view != null:
		_pk_view.queue_redraw()

# what is under the planet: EXPEDITION n, its name, how long, the level it is meant for and its prize, then the action
func _pk_fill(v: VBoxContainer, n: int) -> void:
	var st := _pk_state(n)
	v.add_child(UIKit.title("EXPEDITION %d" % n, 14, UIKit.SOFT if st == "locked" else UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var nm := UIKit.title(Runs.exp_name(n), 28, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "PlanetName"
	v.add_child(nm)
	UIKit.fit(nm, 18)
	# WHAT THE MODE IS, in one line (w1_modes finding 14: the picker said "3 stages, 3 lives, 24 h" and not the thing
	# that makes an Expedition different: you choose the way, and what you build carries from fight to fight)
	var what := UIKit.label(PK_WHAT, 13, UIKit.SOFT if st == "locked" else UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	what.name = "What"
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(what)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 6)
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chips.add_child(_chip(UIKit.ic("q_stage", "ic_stage"), "%d stages" % Runs.stages_of(n)))
	chips.add_child(_chip(UIKit.ic("ui_heart", "ic_heart"), "%d lives" % Runs.LIVES))
	chips.add_child(_chip(UIKit.ic("q_clock", "ic_clock"), "%d h" % Runs.ATTEMPT_HOURS))
	v.add_child(chips)
	var row := HBoxContainer.new()   # the level it is meant for, and its prize as one picture
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	var rec := Runs.rec_tag(d, n, 16) if st != "beaten" else null   # (from expedition 2: gold when his level meets it, never a block)
	if rec != null:
		var rp := PanelContainer.new()
		rp.name = "RecPill"
		var rc: Color = UIKit.GOLD if Runs.rec_met(d, n) else UIKit.RED
		rp.add_theme_stylebox_override("panel", UIKit.pill(Color(rc.r * 0.18, rc.g * 0.16, rc.b * 0.16, 0.9), 15, Vector2(14, 4)))
		rp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rp.add_child(rec)
		row.add_child(rp)
	row.add_child(_pk_prize(n, st == "beaten"))
	v.add_child(row)
	match st:
		"beaten":
			var bt := PanelContainer.new()
			bt.name = "BeatenTag"
			bt.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.T_PANEL.lerp(UIKit.T_UPGRADE, 0.15), 0.85), Color(UIKit.T_UPGRADE, 0.5), 18.0, 1))
			bt.custom_minimum_size = Vector2(0, 52)
			var bh := HBoxContainer.new()
			bh.alignment = BoxContainer.ALIGNMENT_CENTER
			bh.add_theme_constant_override("separation", 8)
			bt.add_child(bh)
			var tk := TextureRect.new()
			tk.texture = _pk_tick()
			tk.modulate = UIKit.T_UPGRADE
			tk.custom_minimum_size = Vector2(22, 22)
			tk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bh.add_child(tk)
			var bl := UIKit.title("Beaten", 18, UIKit.T_UPGRADE)
			bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bh.add_child(bl)
			v.add_child(bt)
		"open":
			var wait := Runs.wait_s(d)
			var lock := Runs.locked_s(d)
			var gate_ok: bool = Runs.stage_ok(d)   # (each expedition waits for its campaign stage: Runs.OPEN_AT)
			if wait <= 0 and lock <= 0 and gate_ok:
				var go := UIKit.gold_button("START", 20)
				go.name = "StartButton"
				go.custom_minimum_size = Vector2(0, 56)
				go.pressed.connect(func(): _start())
				v.add_child(go)
			else:   # it waits: after a win for the next to open, after a failed attempt for the lock, or for its campaign stage
				v.add_child(_pk_wait_box(("Opens in %s" % Runs.span_text(maxi(wait, lock))) if gate_ok else ("Clear stage %d" % (Runs.open_stage(n) - 1)), not gate_ok))
		_:
			var stage_ok := DevTools.on or int(d.get("stage_unlocked", 1)) >= Runs.open_stage(n)
			v.add_child(_pk_wait_box(("Clear stage %d" % (Runs.open_stage(n) - 1)) if not stage_ok else ("Beat Expedition %d" % (n - 1)), true))

# the box in START's place while it waits (a padlock when a stage or an expedition must come first)
func _pk_wait_box(text: String, padlock: bool) -> PanelContainer:
	var box := PanelContainer.new()
	box.name = "WaitBox"
	box.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.1), 18.0, 1))
	box.custom_minimum_size = Vector2(0, 52)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	box.add_child(h)
	if padlock:
		var ic := TextureRect.new()
		ic.texture = UIKit.ic("ui_padlock")
		ic.custom_minimum_size = Vector2(20, 20)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
	var l := UIKit.title(text, 18, UIKit.TEXT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return box

# (held: review 7 Dec. Loaded fresh in _pk_draw, nothing kept the picture alive once the draw call returned, so a
# beaten planet seen while sliding, with no "Beaten" bar under it holding the tick, showed a white square in its seal)
var _pk_tick_tex: Texture2D

func _pk_tick() -> Texture2D:
	if _pk_tick_tex == null:
		var tick := "res://route/tick.png"
		_pk_tick_tex = load(tick) if ResourceLoader.exists(tick) else UIKit.ic("ic_free")
	return _pk_tick_tex

# THE PRIZE AS ONE PICTURE (SETTLED-2026-12-07.md Modes point 6): Luna's tier pod by the best thing in it (a Stellar
# beacon: Legendary; an Epic keycard: Epic; else Uncommon) with a small count of what is inside; a tap lists it all
func _pk_prize_tier(n: int) -> String:
	var prize := Runs.prize(n)
	return "l" if prize.has("stellar") else ("e" if prize.has("key_e") else "u")

func _pk_prize(n: int, collected: bool) -> Button:
	var prize := Runs.prize(n)
	var t := _pk_prize_tier(n)
	var b := Button.new()
	b.name = "PrizePic"
	b.custom_minimum_size = Vector2(76, 64)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	var tr := TextureRect.new()
	tr.texture = HomeProp.pic_crop(t, UIKit.ic("chest2_%s_closed" % t, "ic_chest_%s" % t))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if collected:
		tr.modulate = Color(1, 1, 1, 0.45)
	b.add_child(tr)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.04, 0.09, 0.92), Color(UIKit.GOLD, 0.5), 9.0, 1))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(UIKit.title("x%d" % prize.size(), 11, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.add_child(badge)
	UIKit.press_fx(b)
	b.pressed.connect(func(): _pk_prize_sheet(n, collected))
	return b

func _pk_prize_sheet(n: int, collected: bool) -> void:
	var prize := Runs.prize(n)
	var t := _pk_prize_tier(n)
	# THE PRIZE AS PICTURES (w1_modes finding 14: the sheet was eight plain rows of text): the house reward tiles, as the
	# card after COLLECT shows them (Rewards.tile; the same grid as Rewards.token_sheet)
	var r := UIKit.sheet(self, {"pic": HomeProp.pic_crop(t, UIKit.ic("chest2_%s_closed" % t, "ic_chest_%s" % t)), "pic_px": 84.0,
		"kicker": "Expedition %d" % n, "title": "Collected" if collected else "Prize", "sub": "" if collected else "Yours when you beat it"})
	(r.layer as Control).name = "PrizeSheet"
	var flow := HFlowContainer.new()
	flow.name = "PrizeTiles"
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	for it in Rewards.items(prize):
		flow.add_child(Rewards.tile(it, Vector2(92, 108)))
	(r.body as VBoxContainer).add_child(flow)

# ---- the planet stage
func _pk_draw() -> void:
	var v := _pk_view
	if v == null or v.size.x <= 0.0:
		return
	var w := _pk_size()
	var c0 := _pk_centre()
	var gap := v.size.x * PLANET_GAP
	var lo := floori(_pk_pos)
	for n in [lo, lo + 1]:
		var dx := float(n) - _pk_pos
		if n < 1 or n > _pk_total or absf(dx) >= 1.0:
			continue
		_pk_planet(n, c0 + Vector2(dx * gap, 0.0), w, dx * gap)
	# where you are: a dot an expedition (the one on show gold and long), or "3 / 14" past what dots can hold
	var y := minf(c0.y + w * 0.5 + 40.0, v.size.y - 6.0)
	var cur := clampi(roundi(_pk_pos), 1, _pk_total)
	if _pk_total <= 14:
		var step := 13.0
		var x0 := v.size.x * 0.5 - step * (_pk_total - 1) * 0.5
		for i in _pk_total:
			var on := i + 1 == cur
			var st := _pk_state(i + 1)
			var col := UIKit.GOLD if on else (Color(UIKit.T_UPGRADE, 0.8) if st == "beaten" else Color(UIKit.T_TEXT2, 0.4))
			if on:
				v.draw_rect(Rect2(x0 + i * step - 7.0, y - 3.0, 14.0, 6.0), col)
				v.draw_circle(Vector2(x0 + i * step - 7.0, y), 3.0, col)
				v.draw_circle(Vector2(x0 + i * step + 7.0, y), 3.0, col)
			else:
				v.draw_circle(Vector2(x0 + i * step, y), 3.0, col)
	else:
		var txt := "%d / %d" % [cur, _pk_total]
		var fs := 14
		var tw := _title_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		v.draw_string(_title_font, Vector2(v.size.x * 0.5 - tw * 0.5, y + 5.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UIKit.SOFT)

# one planet: what goes behind the globe, the globe, its clouds, what goes in front, then its seal or padlock.
# `slide` = how far it stands from the middle (the parallax: clouds go 1.12 times as far, the extra 1.25 times)
func _pk_planet(n: int, c: Vector2, w: float, slide: float) -> void:
	var v := _pk_view
	var pic := _pk_pic(n)
	var tx := _pk_layers(pic)
	var look: Dictionary = PLANET_LOOK.get(pic, {})
	var st := _pk_state(n)
	var tint := Color(0.34, 0.36, 0.44) if st == "locked" else Color.WHITE   # (dimmed by a tint: her picture is not redrawn)
	var s := w / PLANET_BODY_PX
	var t := _pk_t + float(pic) * 1.7   # (each planet its own phase)
	var bob := Vector2(0.0, sin(t * 0.9) * 3.0)
	var breathe := 1.0 + 0.012 * sin(t * 0.7)
	var kind := String(look.get("x", "none"))
	var k := float(look.get("k", 1.0))
	var front := bool(look.get("front", false))
	var cx := c + Vector2(slide * 0.25, 0.0)
	if st == "open":
		Backdrop.soft_glow(v, c + bob, w * 0.78, Color(UIKit.GOLD, 0.13))
	if kind != "none" and not front:
		_pk_extra(tx.get("extra_back" if kind == "ring" else "extra"), kind, look, cx, w, s * k, t, tint)
	var body: Texture2D = tx.get("body")
	if body != null:
		var bs := Vector2(body.get_size()) * s * breathe
		v.draw_texture_rect(body, Rect2(c + bob - bs * 0.5, bs), false, tint)
	var cl: Texture2D = tx.get("clouds")
	if cl != null:
		var cs := Vector2(cl.get_size()) * s * breathe
		v.draw_set_transform(c + bob + Vector2(slide * 0.12, 0.0), t * 0.035, Vector2.ONE)
		v.draw_texture_rect(cl, Rect2(-cs * 0.5, cs), false, Color(tint, PLANET_CLOUD_A))
		v.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if kind == "ring" or (kind != "none" and front):
		_pk_extra(tx.get("extra"), kind, look, cx, w, s * k, t, tint)
	if st == "beaten":   # the green tick seal on the globe's lower right
		var sc := c + bob + Vector2(w, w) * 0.3
		var r := w * 0.085
		v.draw_circle(sc, r * 1.16, Color(0.02, 0.08, 0.05, 0.9))
		v.draw_circle(sc, r, Color(0.16, 0.56, 0.34))
		var tk := _pk_tick()
		if tk != null:
			v.draw_texture_rect(tk, Rect2(sc - Vector2(r, r) * 0.62, Vector2(r, r) * 1.24), false, Color.WHITE)
	elif st == "locked":
		var pl := UIKit.ic("ui_padlock")
		if pl != null:
			var ps := w * 0.2
			Backdrop.soft_glow(v, c + bob, ps * 0.9, Color(0, 0, 0, 0.35))
			v.draw_texture_rect(pl, Rect2(c + bob - Vector2(ps, ps) * 0.5, Vector2(ps, ps)), false, Color(1, 1, 1, 0.9))

func _pk_extra(tex: Texture2D, kind: String, look: Dictionary, c: Vector2, w: float, s: float, t: float, tint: Color) -> void:
	if tex == null:
		return
	var v := _pk_view
	var sz := Vector2(tex.get_size()) * s
	var at := c
	var ang := 0.0
	var a := 1.0
	var piv := Vector2.ZERO   # the point it turns about, from the picture's middle
	match kind:
		"ring":
			ang = sin(t * 0.45) * 0.045
			at.y += sin(t * 0.9) * 3.0
		"orbit":
			ang = sin(t * 0.22) * 0.16
			at.y += sin(t * 0.5) * 4.0
		"float":
			at += Vector2(sin(t * 0.31) * 6.0, sin(t * 0.6) * 5.0)
			ang = sin(t * 0.27) * 0.02
		"swirl":
			ang = t * 0.06
			a = 0.82 + 0.18 * sin(t * 1.1)
		"drift":
			var u := fposmod(t, 9.0) / 9.0
			var dir: Vector2 = look.get("dir", Vector2(-0.7, -0.7))
			at += dir * lerpf(-0.6, 0.6, u) * w
			a = clampf(u / 0.15, 0.0, 1.0) * clampf((1.0 - u) / 0.2, 0.0, 1.0)
		"beam":
			var off: Vector2 = look.get("off", Vector2.ZERO)
			var pv: Vector2 = look.get("pivot", Vector2.ZERO)
			piv = pv * w
			at += off * w + piv
			ang = sin(t * 0.4) * 0.07
			a = 0.75 + 0.25 * sin(t * 1.3)
	v.draw_set_transform(at, ang, Vector2.ONE)
	v.draw_texture_rect(tex, Rect2(-piv - sz * 0.5, sz), false, Color(tint, a * (0.55 if tint.r < 0.5 else 1.0)))   # (a locked planet: its extra fades too, bright lanterns stayed loud)
	v.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- the sideways swipe (Gesture: decided once at SLOP, one owner a touch; as TabPager does it)
func _input(ev: InputEvent) -> void:
	if _pk_view == null or not is_instance_valid(_pk_view) or not _pk_view.is_visible_in_tree():
		return
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := ev as InputEventMouseButton
		if Gesture.sending():
			return
		if mb.pressed:
			if _pk_drag:
				_pk_let_go()
			var top := SheetDrag.top_layer()
			_pk_down = _pk_view.get_global_rect().has_point(mb.position) and (top == null or top.is_ancestor_of(_pk_view))
			_pk_drag = false
			_pk_from = mb.position
			_pk_vt.reset()
			_pk_vt.add(Time.get_ticks_usec(), mb.position)
			return
		if not _pk_down:
			return
		_pk_down = false
		if _pk_drag:
			_pk_vt.add(Time.get_ticks_usec(), mb.position)
			_pk_let_go()
			get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseMotion and _pk_down:
		var mm := ev as InputEventMouseMotion
		if Gesture.sending():
			return
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			_pk_down = false
			if _pk_drag:
				_pk_let_go()
			return
		_pk_vt.add(Time.get_ticks_usec(), mm.position)
		if not _pk_drag:
			var ax := Gesture.axis(mm.position - _pk_from)
			if ax == Gesture.AXIS_NONE:
				return
			if ax != Gesture.AXIS_X or not Gesture.claim(self):
				_pk_down = false
				return
			_pk_drag = true
			_pk_from = mm.position
			Motion.stop(_pk_view, "@pk")
			_pk_pos0 = _pk_pos
			Gesture.cancel_press(get_viewport())   # the arrow under the finger lets go: this touch is the swipe's
		var x := _pk_pos0 - (mm.position.x - _pk_from.x) / maxf(_pk_view.size.x * PLANET_GAP, 1.0)
		var top_n := float(_pk_total)
		if x < 1.0:   # past the first or last: a rubber band
			x = 1.0 - 0.25 * (1.0 - 1.0 / ((1.0 - x) / 0.25 + 1.0))
		elif x > top_n:
			x = top_n + 0.25 * (1.0 - 1.0 / ((x - top_n) / 0.25 + 1.0))
		_pk_paint(x)
		get_viewport().set_input_as_handled()

# the lift was lost (Gesture.touch_ended): the row goes to a planet, never left between two
func gesture_lost() -> void:
	if _pk_drag:
		_pk_down = false
		_pk_let_go()

func _pk_let_go() -> void:
	_pk_drag = false
	Gesture.release(self)
	var vx := _pk_vt.velocity().x
	var to := clampi(roundi(_pk_pos), 1, _pk_total)
	if absf(vx) > PLANET_FLICK:
		to = clampi(floori(_pk_pos) + 1 if vx < 0.0 else ceili(_pk_pos) - 1, 1, _pk_total)
	_pk_go(to, -vx / maxf(_pk_view.size.x * PLANET_GAP, 1.0) if absf(vx) > 1.0 else 0.0)

func _dbg_planet(n) -> void:   # captures: show expedition n on the picker at once (CAP_CALL="_dbg_planet|3")
	_pk_go(int(n))
	Motion.stop(_pk_view, "@pk")
	_pk_paint(float(_pk_i))

func _dbg_pk_prize(n) -> void:   # captures: expedition n's prize sheet, as a tap on its picture opens it
	_dbg_planet(n)
	_pk_prize_sheet(int(n), int(n) <= Runs.done(d))

func _dbg_pk_at(x) -> void:   # captures: the row held between two planets (CAP_CALL="_dbg_pk_at|3.5"): the parallax mid-slide
	Motion.stop(_pk_view, "@pk")
	_pk_paint(float(x))

func _start(_a: int = 0, _b: int = -1) -> void:
	d = Progress.read()
	if not Runs.can_start(d):   # waiting, locked, or an attempt is already under way
		return
	if not Energy.try_play(self, false, 99):   # an attempt costs one stage's power tokens, once
		return
	d = Progress.read()
	Runs.start(d)   # a new seed: layouts, families and fights all rolled again
	Progress.write(d)
	Sfx.play("buy")
	_show_state()

# ------------------------------------------------------------------ a run under way
func _build_run() -> void:
	_ld = ExpLand.for_run(run)   # an expedition with its kit (ExpLand.KITS + route/exp<n>/): the planet's painted surface (the rest: the floating board)
	if _ld != null and Runs.off_dead_end(run):   # an older save left on a dead-end stone: the landed map has no stones to step back over
		d["run"] = run
		Progress.write(d)
	_backdrop.visible = _ld == null
	_ld_dirty = true
	var col := _frame()
	col.add_theme_constant_override("separation", 8)
	# the top strip: Back, "Expedition 3 · Name" with "Stage 2 of 4" small under it, the lives, the retreats
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	var back := UIKit.ghost_button("Back")
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): UIKit.to_tab(self, "NavModes"))   # back to the Modes tab it came from (Rudy 7 Dec: it went Home)
	top.add_child(back)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_theme_constant_override("separation", -2)
	var tl := UIKit.title(Runs.exp_title(int(run.get("exp", 1))), 15, UIKit.TEXT)
	tl.clip_text = true
	names.add_child(tl)
	UIKit.fit(tl, 11)
	_stop_label = UIKit.label("", 12, UIKit.SOFT)
	names.add_child(_stop_label)
	top.add_child(names)
	col.add_child(top)
	_boarded = Runs.has_board(run)
	_lives = Button.new()   # THE LIVES: three gold wings (a fourth with Spare Wings); a tap says what they are
	_lives.flat = true
	_lives.custom_minimum_size = Vector2(3.0 + 17.0 * Runs.max_lives(run), 32)
	_lives.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lives.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_lives.draw.connect(_draw_lives)
	_lives.pressed.connect(func():
		if not _busy:
			_say_text(null, "Lives  %d / %d" % [Runs.lives_left(run), Runs.max_lives(run)], UIKit.GOLD, "Lose a fight, lose a life" if Runs.LIFE_MEND > 0.0 else "A lost fight costs one and puts you back"))
	top.add_child(_lives)
	if _boarded and _ld == null:   # THE RETREATS: a back arrow and a pip for each one left; a tap steps him back one hop
		# (the landed map has no stepping stones to undo: the rover drives the path)
		_pips = Button.new()
		_pips.flat = true
		_pips.custom_minimum_size = Vector2(62, 32)
		_pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_pips.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_pips.draw.connect(_draw_pips)
		_pips.pressed.connect(func():
			if _busy:
				return
			if Runs.can_retreat(run):
				_retreat()
			else:
				_say_text(null, "Retreats  %d / %d" % [Runs.retreats_left(run), Runs.RETREATS], UIKit.CYAN, "Undo one hop"))
		top.add_child(_pips)
	# what he carries: three thin bars, then the cards and field works
	for k in ["hp", "shield", "hull"]:
		_shown[k] = float(run.get(k, 1.0))
	_carry = Control.new()
	_carry.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_carry.draw.connect(_draw_carry)
	col.add_child(_carry)
	_carry_btn = Button.new()   # a tap on the cards he carries: the list of them (the build)
	_carry_btn.flat = true
	_carry_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_carry_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_carry_btn.offset_top = 26.0
	_carry_btn.visible = false
	_carry_btn.pressed.connect(func():
		if not _busy:
			_list_sheet())
	_carry.add_child(_carry_btn)
	# the map
	_scroll = KineticScroll.new()   # the board: a map rubber-bands at its ends (it moves, it does not stretch), no bar
	_scroll.edge_mode = 1
	_scroll.show_bar = false
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _ld != null:   # the landed map fills the page edge to edge; the top strip floats over it on a soft shade
		_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
		_body.add_child(_scroll)
		_body.move_child(_scroll, 0)
		var shade := TextureRect.new()
		var gt := GradientTexture2D.new()
		var gr := Gradient.new()
		gr.set_color(0, Color(0.02, 0.035, 0.08, 0.86))
		gr.set_color(1, Color(0.02, 0.035, 0.08, 0.0))
		gr.add_point(0.62, Color(0.02, 0.035, 0.08, 0.55))
		gt.gradient = gr
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		gt.width = 4
		gt.height = 64
		shade.texture = gt
		shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.stretch_mode = TextureRect.STRETCH_SCALE
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.set_anchors_preset(Control.PRESET_TOP_WIDE)
		shade.offset_bottom = LAND_SHADE_H + SafeAreaMargin.top_inset(get_viewport())
		_body.add_child(shade)
		_body.move_child(shade, 1)
	else:
		col.add_child(_scroll)
	_map = Control.new()
	_map.custom_minimum_size = Vector2(0, _map_h())
	_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map.mouse_filter = Control.MOUSE_FILTER_PASS   # a drag scrolls, a tap lands on a platform
	_map.draw.connect(_draw_map)
	_map.gui_input.connect(_on_map_input)
	_scroll.set_content(_map)
	var quit := UIKit.ghost_button("Abandon", 12)
	quit.custom_minimum_size = Vector2(110, 32)
	quit.modulate.a = 0.7
	if _ld != null:   # (on her bright land an outline alone does not read: a dark glass pill under it)
		quit.modulate.a = 0.9
		quit.add_theme_stylebox_override("normal", UIKit.pill(Color(0.02, 0.04, 0.08, 0.55), 16, Vector2(12, 4)))
	quit.pressed.connect(func():
		if quit.text == "Abandon":   # asks once, in place
			quit.text = "Tap again to end"
			get_tree().create_timer(3.0).timeout.connect(func():
				if is_instance_valid(quit):
					quit.text = "Abandon")
			return
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty():
			Runs.abandon(r)   # a failed attempt: it locks the expedition like one (Runs.LOCK_HOURS)
			d["run"] = r
			Progress.write(d)
		_show_state())
	_map.add_child(quit)
	quit.anchor_left = 0.5
	quit.anchor_right = 0.5
	quit.anchor_top = 1.0
	quit.anchor_bottom = 1.0
	quit.offset_left = -62.0
	quit.offset_right = 62.0
	quit.offset_top = -46.0
	quit.offset_bottom = -12.0
	# the line that says what a platform is (a tap on one he cannot fly to)
	_info = PanelContainer.new()
	_info.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.CARD, 0.96), UIKit.T_BORDER, 18))
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.visible = false
	_info_box = HBoxContainer.new()
	_info_box.add_theme_constant_override("separation", 8)
	_info.add_child(_info_box)
	_body.add_child(_info)
	# pictures, loaded before the first draw (a texture first loaded while drawing shows white)
	for k in Runs.KINDS:
		_tex["k_" + String(k)] = UIKit.ic(String(Runs.KINDS[k].icon))
		var em := "res://route/emblem_%s.png" % String(EMBLEM_OF.get(String(k), k))   # Luna's emblem for this kind of stop
		if ResourceLoader.exists(em):
			_tex["k_" + String(k)] = load(em)
	for pn in ["platform", "platform_boss", "pad_start", "tick", "land_ring", "stone", "stone_broken"] + ST_PIECES:
		var pp := "res://route/%s.png" % pn
		_tex["r_" + pn] = load(pp) if ResourceLoader.exists(pp) else null
	_debris_tex.clear()
	_clutter_tex.clear()
	for kind in ["rock", "wreck"]:   # Luna's debris: [texture, how much brighter it is drawn]
		for n in range(1, 5):
			var dp := "res://route/debris_%s_%d.png" % [kind, n]
			if ResourceLoader.exists(dp):
				_debris_tex.append([load(dp), DEBRIS_LIFT_WRECK if kind == "wreck" else DEBRIS_LIFT_ROCK])
	for n in 8:
		var cp := "res://route/clutter_%d.png" % n
		if ResourceLoader.exists(cp):
			_clutter_tex.append(load(cp))
	for n in ["st_hp", "st_def", "ic_base"]:
		_tex[n] = UIKit.ic(n)
	for id in Runs.UPGRADES:
		_tex["u_" + String(id)] = UIKit.ic(String(Runs.UPGRADES[id].icon))
	_load_cards()
	_hero_face = _portrait()
	PilotRig.set_gear(Progress.read())   # the hero on duty, his element and his weapon
	HeroFight.warm(PilotRig.fight_hero)
	var jp := "res://heroes/%s/fight/flame.png" % PilotRig.fight_hero
	_tex["jet"] = load(jp) if ResourceLoader.exists(jp) else null
	_jets = Node2D.new()
	var jm := CanvasItemMaterial.new()
	jm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_jets.material = jm
	_jets.draw.connect(_draw_jets)
	_map.add_child(_jets)
	_rig = PilotRigView.new()
	_rig.height = RIG_H
	_rig.spin_override = 0.25   # facing the player
	_map.add_child(_rig)
	if _ld != null:
		_rig.visible = _ld.rover == null   # her rover, when painted, drives in his place
		_jets.visible = _ld.rover == null
		Motion.ambient(_map, func(_dt: float) -> void: _amb_on = true, func() -> void:
			_amb_on = false
			_ld_dirty = true, 8.0)
	_refresh_run(false)
	_place_hero.call_deferred(true)

func _load_cards() -> void:
	for id in Runs.card_levels(run):
		_card_tex(String(id))
	for id in RouteCards.held(run):
		_rc_tex(String(id))

func _hero_id() -> String:
	return Heroes.selected(Heroes.read(d))

# an Expedition card's picture, loaded before it is drawn
func _rc_tex(id: String) -> Texture2D:
	if not _tex.has("rc_" + id):
		_tex["rc_" + id] = RouteCards.tex_of(id, _hero_id())
	return _tex["rc_" + id]

# THE CARDS HE CARRIES, as the strip draws them: [{tex, n, col}] (an attempt from before the Expedition
# cards: the campaign cards it picked in its fights, no rim)
func _carried() -> Array:
	var out: Array = []
	if RouteCards.on(run):
		for e in RouteCards.list(run):
			out.append({"tex": _tex.get("rc_" + String(e.id)), "n": int(e.n), "col": RouteCards.tier_color(String(e.tier))})
		return out
	var cards := Runs.card_levels(run)
	for id in cards:
		out.append({"tex": _tex.get("c_" + String(id)), "n": int(cards[id]), "col": Color(1, 1, 1, 0.14)})
	return out

func _card_tex(id: String) -> Texture2D:
	if not _tex.has("c_" + id):
		_tex["c_" + id] = load("res://battle.gd").card_tex_of(id)   # the fight's own lookup (its HUD card row)
	return _tex["c_" + id]

# the run changed: the small things that follow it (never a rebuild)
func _refresh_run(glide: bool = true) -> void:
	if _carry == null:
		return
	_load_cards()
	var has_row := not _carried().is_empty() or not Runs.boosts(run).is_empty()
	_carry.custom_minimum_size = Vector2(0, 62 if has_row else 28)
	if _carry_btn != null and is_instance_valid(_carry_btn):
		_carry_btn.visible = RouteCards.on(run) and RouteCards.count(run) > 0
	if _lives != null and is_instance_valid(_lives):   # Spare Wings taken here: one more wing, drawn now
		_lives.custom_minimum_size.x = 3.0 + 17.0 * Runs.max_lives(run)
		_lives.queue_redraw()
	_stop_label.text = "Stage %d of %d" % [Runs.stage_i(run) + 1, int(run.get("stages", 1))]
	var left := Runs.time_left(run)
	if left < CLOCK_SHOW_S:   # THE CLOCK: said only when the attempt is running out
		_stop_label.text += "  ·  %s left" % Runs.span_text(left)
		_stop_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.3))
	_load_cards()
	for k in ["hp", "shield", "hull"]:
		var to := float(run.get(k, 1.0))
		if glide and absf(float(_shown[k]) - to) > 0.004:
			create_tween().tween_method(_set_shown.bind(String(k)), float(_shown[k]), to, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			_shown[k] = to
	_carry.queue_redraw()
	_ld_dirty = true

func _set_shown(v: float, key: String) -> void:
	_shown[key] = v
	if _carry != null and is_instance_valid(_carry):
		_carry.queue_redraw()

func _fly_step(u: float, from: Vector2, to: Vector2) -> void:
	var e := u * u * (3.0 - 2.0 * u)   # eased: away slowly, in slowly
	var lift := sin(e * PI)
	_hero_pos = from.lerp(to, e) + Vector2(0, -lift * 16.0)
	_hero_sq = Vector2(1.0 + 0.16 * lift, 1.0 + 0.16 * lift)
	_trail.append([_hero_pos + Vector2(0, HERO_R * 0.6), _t])

# a Field works stop still ahead on this board (the "works" hint names one: overnight UI review 2026-12-05, it showed
# on a board with none)
func _works_ahead() -> bool:
	var m := Runs.rows(run)
	for r in range(maxi(int(run.get("step", 0)), 0), m.size()):
		for p in m[r]:
			if String((p as Dictionary).get("k", "")) == "works":
				return true
	return false

# the platform he stands on (a station he has landed on but not used yet counts: run.to)
func _stand() -> Array:
	var step := int(run.get("step", 0))
	if run.has("to") and STATIONS.has(String(run.get("node", ""))) and bool(run.get("skip", false)):
		return [step + 2, int(run.to)]   # thrown there by a slipstream
	if run.has("to") and STATIONS.has(String(run.get("node", ""))) and Runs.can_go(run, int(run.to)):
		return [step + 1, int(run.to)]
	return [step, clampi(int(run.get("at", 0)), 0, maxi(Runs.rows(run)[mini(step, Runs.STEPS)].size() - 1, 0))]

# where he is on the map: on his stop, or on the stepping stone he hopped to
func _home_pos() -> Vector2:
	var st := _stand()
	if _ld != null:
		return _ld_stand_at(int(st[0]), int(st[1]))
	if _boarded and Runs.on_stone(run) >= 0 and int(st[0]) == int(run.get("step", 0)):
		return _spos(int(run.get("step", 0)), Runs.on_stone(run)) + Vector2(0, -STONE_UP)
	return _ppos(int(st[0]), int(st[1])) + Vector2(0, -HERO_UP)

func _place_hero(arrive: bool) -> void:
	if _map == null or not is_instance_valid(_map) or not is_inside_tree():
		return
	await get_tree().process_frame   # the map has its size now
	if _map == null or not is_instance_valid(_map) or not is_inside_tree():
		return
	var st := _stand()
	if _ld != null:   # (her picture's height follows the page's width, known now)
		_map.custom_minimum_size = Vector2(0, _map_h())
		await get_tree().process_frame
		if _map == null or not is_instance_valid(_map) or not is_inside_tree():
			return
	_hero_pos = _home_pos()
	_scroll.scroll_to(_scroll_for(_hero_pos.y), false)
	_ld_dirty = true
	if arrive and _ld != null and _ld_first_landing():   # THE LANDING: a short dive from the clouds onto the drop pad
		_ld_landing()
		return
	if arrive:   # the entrance: he settles onto his platform; back from a won fight its tick pops
		_squash()
		if int(run.get("step", 0)) > 0:
			_tick_t = _t
		if Runs.prize_due(run):   # back from a won elite (or the page was closed with the prize sheet up): the prize
			_busy = true
			get_tree().create_timer(1.8 if int(run.get("flew", 0)) > 0 else 0.55).timeout.connect(func():
				if is_instance_valid(self) and is_inside_tree() and _sheets.get_child_count() == 0:
					_prize_sheet())
		elif int(st[0]) > int(run.get("step", 0)):   # a station he landed on before the page closed: its sheet again
			_busy = true
			get_tree().create_timer(0.4).timeout.connect(func():
				if is_instance_valid(self) and is_inside_tree() and _sheets.get_child_count() == 0:
					_open_stop(String(run.get("node", ""))))
		elif Runs.slip_to(run) >= 0:   # the page was closed on a launcher: it throws him now
			get_tree().create_timer(0.4).timeout.connect(func():
				if is_instance_valid(self) and not _busy:
					_launch())
		elif _left_fight:   # a fight left unfinished: no life lost, he stands where he was before it
			_left_fight = false
			get_tree().create_timer(0.35).timeout.connect(func():
				if is_instance_valid(self) and not _busy:
					_say_text(_tex.get("k_fight"), "Fight not finished", Runs.KINDS["fight"].col, "Land there again to restart it"))
		elif int(run.get("lost", 0)) > int(run.get("lost_seen", 0)):   # back from a LOST fight: a life is gone, he is where he was
			d = Progress.read()
			var rl := Runs.active(d)
			if not rl.is_empty():
				rl["lost_seen"] = int(rl.get("lost", 0))
				d["run"] = rl
				Progress.write(d)
				run = rl
			get_tree().create_timer(0.35).timeout.connect(func():
				if is_instance_valid(self):
					var left := Runs.lives_left(run)
					var back := "Patched up. Go again." if Runs.LIFE_MEND > 0.0 and Runs.LIFE_EASE < 1.0 else ("Patched up." if Runs.LIFE_MEND > 0.0 else "You are back where you were.")   # (a lost life gives a real second chance: Runs.LIFE_MEND / LIFE_EASE)
					_say_text(null, "Life lost", UIKit.GOLD, ("%d left. " % left if left != 1 else "Your last one. ") + back))

func _scroll_for(y: float) -> int:
	return int(clampf(y - _scroll.size.y * 0.66, 0.0, maxf(_map_h() - _scroll.size.y, 0.0)))

# the board keeps the flying hero in view (KineticScroll.follow: an EDGE glide chasing him; a touch stops it)
func _follow_hero() -> float:
	return float(_scroll_for(_hero_pos.y))

func _squash() -> void:
	_hero_sq = Vector2(1.22, 0.74)
	var tw := create_tween()
	tw.tween_property(self, "_hero_sq", Vector2(0.94, 1.08), 0.11).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_hero_sq", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)

# ---- layout of the map
func _map_h() -> float:
	if _ld != null:
		return LAND_TOP + _ld.pic.y * _ld_sc()
	return MAP_TOP + Runs.STEPS * ROW_H + MAP_BOT

func _ppos(r: int, i: int) -> Vector2:
	var m := Runs.rows(run)
	var n: int = m[clampi(r, 0, m.size() - 1)].size()
	if _ld != null:
		return _ld_row_pos(r, i, n)
	var w := maxf(_map.size.x if _map != null else size.x, 320.0)
	var fx := 0.5
	var jx := 0.0
	var jy := 0.0
	if n == 2:
		fx = 0.31 if i == 0 else 0.69
	elif n >= 3:
		fx = (0.2 + 0.3 * i) if _boarded else (0.17 + 0.33 * i)   # the board keeps room at the sides for the outer stones
	if n > 1:   # a little out of line, the same every time
		var hsh: int = absi(hash(int(run.get("seed", 1)) * 31 + r * 131 + i * 17))
		jx = float(hsh % 23) - 11.0
		jy = float((hsh / 23) % 19) - 9.0
	if _boarded:   # the board: the stops stand where the rules say (Runs.stop_x), barely out of line
		fx = Runs.stop_x(n, i)
		jx *= 0.25
		jy *= 0.55
	return Vector2(w * fx + jx, _map_h() - MAP_BOT - r * ROW_H + jy)

# stepping stone k of the gap after row r: half a row up, in slot k across the map (Runs.SLOT_X)
func _spos(r: int, k: int) -> Vector2:
	if _ld != null:   # (not drawn on the landed map: where the path crosses that gap)
		return _ld_px(_ld.stop(r, 0)).lerp(_ld_px(_ld.stop(r + 1, 0)), 0.5) + Vector2((k - 2) * 16.0, 0.0)
	var w := maxf(_map.size.x if _map != null else size.x, 320.0)
	var hsh: int = absi(hash(int(run.get("seed", 1)) * 57 + r * 211 + k * 29))
	return Vector2(w * float(Runs.SLOT_X[clampi(k, 0, Runs.SLOTS - 1)]) + float(hsh % 5) - 2.0, _map_h() - MAP_BOT - (r + 0.5) * ROW_H + float((hsh / 7) % 9) - 4.0)

func _prad(r: int) -> float:
	return R_START if r == 0 else (R_BOSS if r >= Runs.STEPS else R_PLAT)

# ---- drawing
func _draw_carry() -> void:
	var w := _carry.size.x
	_carry.draw_style_box(UIKit.box(Color(UIKit.CARD, 0.78), UIKit.T_BORDER, 16), Rect2(0, 0, w, _carry.size.y))
	var cols := [["hp", "st_hp", COL_HP], ["shield", "st_def", COL_SHIELD], ["hull", "ic_base", COL_HULL]]
	var cw := (w - 20.0) / 3.0
	for i in 3:
		var x := 10.0 + i * cw
		var v := clampf(float(_shown[cols[i][0]]), 0.0, 1.0)
		var c: Color = cols[i][2]
		if i == 0 and v <= 0.35:
			c = Color(1.0, 0.5, 0.52)
		var ic: Texture2D = _tex.get(cols[i][1])
		if ic != null:
			_carry.draw_texture_rect(ic, Rect2(x + 2.0, 5.0, 18.0, 18.0), false)
		var bx := x + 26.0
		var bw := cw - 26.0 - 44.0
		_carry.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 3, Vector2.ZERO), Rect2(bx, 11.0, bw, 6.0))
		if v > 0.01:
			_carry.draw_style_box(UIKit.pill(c, 3, Vector2.ZERO), Rect2(bx, 11.0, maxf(bw * v, 6.0), 6.0))
		_carry.draw_string(_title_font, Vector2(bx + bw + 5.0, 19.0), "%d%%" % roundi(v * 100.0), HORIZONTAL_ALIGNMENT_LEFT, 40.0, 13, c)
	# the cards carried (their pictures, the level when above one), then the field works
	var cards := _carried()   # each with the rim of its tier (RouteCards)
	var works := Runs.boosts(run)
	if cards.is_empty() and works.is_empty():
		return
	var wn := 0
	for id in works:
		wn += 1 if Runs.UPGRADES.has(id) and Runs.boost(run, String(id)) > 0 else 0
	var slot := clampf((w - 20.0 - wn * 44.0) / maxf(float(cards.size()), 1.0), 16.0, 30.0)
	var px := slot - 4.0
	var x0 := 10.0
	var y0 := 30.0 + (26.0 - px) * 0.5
	for cd in cards:
		var tex: Texture2D = cd.tex
		_carry.draw_style_box(UIKit.box(Color(0.03, 0.05, 0.1, 0.9), cd.col, 6, 2 if RouteCards.on(run) else 1), Rect2(x0, y0, px, px))
		if tex != null:
			_carry.draw_texture_rect(tex, Rect2(x0 + 2.0, y0 + 2.0, px - 4.0, px - 4.0), false)
		if int(cd.n) > 1:
			_carry.draw_circle(Vector2(x0 + px - 2.0, y0 + px - 3.0), 6.5, Color(0.02, 0.04, 0.08))
			_carry.draw_string(_title_font, Vector2(x0 + px - 8.0, y0 + px + 1.0), str(int(cd.n)), HORIZONTAL_ALIGNMENT_CENTER, 12.0, 11, UIKit.GOLD)
		x0 += slot
	x0 = w - 10.0 - wn * 44.0 + 4.0
	for id in works:
		if not Runs.UPGRADES.has(id) or Runs.boost(run, String(id)) <= 0:
			continue
		_carry.draw_style_box(UIKit.pill(Color(0.55, 0.8, 1.0, 0.14), 12, Vector2.ZERO), Rect2(x0, 31.0, 40.0, 24.0))
		var ut: Texture2D = _tex.get("u_" + String(id))
		if ut != null:
			_carry.draw_texture_rect(ut, Rect2(x0 + 4.0, 34.0, 18.0, 18.0), false)
		_carry.draw_string(_title_font, Vector2(x0 + 23.0, 48.0), str(Runs.boost(run, String(id))), HORIZONTAL_ALIGNMENT_LEFT, 16.0, 12, Color(0.72, 0.88, 1.0))
		x0 += 44.0

func _draw_map() -> void:
	if _ld != null:
		_ld_draw()
		return
	var m := Runs.rows(run)
	var step := int(run.get("step", 0))
	var st := _stand()
	var here_r: int = st[0]
	var here_i: int = st[1]
	var path: Array = run.get("path", [0])
	# a red glow where the boss waits, at the top of the route
	Backdrop.soft_glow(_map, _ppos(Runs.STEPS, 0), 150.0, Color(1.0, 0.3, 0.3, 0.1 + 0.03 * sin(_t * 1.7)))
	_draw_lanes()
	var open: Array = Runs.links(run) if here_r == step and not _busy and bool(run.get("alive", true)) else []
	if _boarded:   # THE BOARD: no lanes drawn; the stops he may hop to now are the ones beside his stone
		var hp: Dictionary = Runs.hops(run) if not _busy else {"stones": [], "stops": []}
		open = hp.stops
		_draw_board(step, hp.stones)
	# the lanes (a run from before the board)
	for r in range(m.size() - 1 if not _boarded else 0):
		for i in m[r].size():
			for j in m[r][i].get("to", []):
				var a := _ppos(r, i)
				var b := _ppos(r + 1, int(j))
				var walked: bool = r < path.size() - 1 and int(path[r]) == i and int(path[r + 1]) == int(j)
				var lit: bool = r == step and i == here_i and here_r == step and open.has(int(j))
				_draw_lane(a, b, _prad(r), _prad(r + 1), "lit" if lit else ("walked" if walked else ("gone" if r < step else "far")))
	# the platforms
	for r in m.size():
		for i in m[r].size():
			var on_path: bool = r < path.size() and int(path[r]) == i
			var state := "far"
			if r == here_r and i == here_i:
				state = "here" if r <= step else "landed"
			elif r <= step:
				state = "done" if on_path else "gone"
			elif r == step + 1 and open.has(i):
				state = "open"
			_draw_platform(_ppos(r, i), _prad(r), String(m[r][i].get("k", "fight")), state, r, bool(m[r][i].get("rage", false)))
	# a ring where he landed
	var pa := _t - _ping_t
	var lring: Texture2D = _tex.get("r_land_ring")
	if pa >= 0.0 and pa < 0.5 and lring != null:   # Luna's ring of light, flat on the deck, opening out
		var ls := 104.0 + pa * 190.0   # (her oval is 0.82 of the picture: it opens from the deck's own rim outward)
		_map.draw_texture_rect(lring, Rect2(_ping_at - Vector2(ls, ls) * 0.5, Vector2(ls, ls)), false, Color(1, 1, 1, 0.9 * (1.0 - pa / 0.5)))
	elif pa >= 0.0 and pa < 0.5:
		_map.draw_arc(_ping_at, 24.0 + pa * 70.0, 0.0, TAU, 40, Color(1, 1, 1, 0.5 * (1.0 - pa / 0.5)), 2.0, true)
	_draw_hero()

# THE THREE LANES (2026-11-27), told apart without a word on the platforms: a faint column of light
# behind each outer lane in its own colour (danger = the elite's violet running to red at the top,
# safe = the healing green), with the lane's emblem small at its foot. The standard lane has none.
const LANE_COL := {"d": Color(0.78, 0.45, 1.0), "s": Color(0.44, 0.94, 0.72)}
const LANE_ICON := {"d": "k_elite", "s": "k_rest"}
# (the boards have any shape now, so no straight bands: a soft stain of light under every platform of
# the riskier way (violet) and of the safer way (green); where they stand together the stains run
# into one region. The middle has none.)
func _draw_lanes() -> void:
	if not Runs.has_ways(run):
		return
	var m := Runs.rows(run)
	var step := int(run.get("step", 0))
	for r in range(1, Runs.STEPS):
		for i in m[r].size():
			var way := String(m[r][i].get("l", ""))
			if LANE_COL.has(way):
				var p := _ppos(r, i)
				var a := 0.05 if r <= step else 0.13
				Backdrop.soft_glow(_map, p + Vector2(0, 6.0), 92.0, Color(LANE_COL[way], a))
				Backdrop.soft_glow(_map, p + Vector2(0, 6.0), 56.0, Color(LANE_COL[way], a * 0.8))

# ------------------------------------------------------------------ THE BOARD (Runs.board, 2026-11-27)
# No lines between platforms: the route is an AREA. Between two rows of stops lie small empty STEPPING
# STONES; DEBRIS drifts in every gap between neighbours that cannot be hopped. What he can hop to now
# breathes with a soft ring; where he has been is a faint cyan trail. Stones and debris are code-drawn
# STAND-INS (the stone = Luna's platform small and dim) until she paints them.
const STONE_R := 15.0
const STONE_UP := 12.0
const HOP_T := 0.35
var _boarded := false          # this run has a board (a run from before it flies along dotted lanes)
var _pips: Button
var _lives: Button
var _carry_btn: Button

func _draw_board(step: int, can: Array) -> void:
	var m := Runs.rows(run)
	var path: Array = run.get("path", [0])
	var walked: Array = run.get("stones", []) if run.get("stones") is Array else []
	# where he has been: a faint cyan trail, stop to stones to stop
	var pts := PackedVector2Array()
	for r in range(mini(step + 1, path.size())):
		if int(path[r]) < 0:   # a row he was thrown over
			continue
		pts.append(_ppos(r, int(path[r])))
		var here: Array = walked[r] if r < walked.size() and walked[r] is Array else []
		if r == step:
			here = []
			for s in (run.get("trail", []) if run.get("trail") is Array else []):
				if int(s) >= 0:
					here.append(int(s))
			if Runs.on_stone(run) >= 0:
				here.append(Runs.on_stone(run))
		for s in here:
			pts.append(_spos(r, int(s)))
	if pts.size() >= 2:
		_map.draw_polyline(pts, Color(0.31, 0.88, 1.0, 0.22), 5.0, true)
		_map.draw_polyline(pts, Color(0.6, 0.95, 1.0, 0.4), 1.5, true)
	var back := Runs.retreat_to(run) if not _busy else -2
	for r in Runs.STEPS:
		var g: Dictionary = Runs.gap(run, r)
		var al := 0.3 if r < step else 1.0
		# the debris: every gap between two neighbours that is not open
		for k in Runs.SLOTS:
			if int(g.s[k]) == 0:
				continue
			var sp := _spos(r, k)
			var is_slip: bool = int(g.get("slip", {}).get("k", -1)) == k
			for c in m[r].size():
				if Runs.touches(m[r].size(), c, k) and not Runs._has(g.i[k], c):
					_draw_debris(sp.lerp(_ppos(r, c), 0.5), r * 97 + k * 13 + c, al)
			for c in m[r + 1].size():
				if not is_slip and Runs.touches(m[r + 1].size(), c, k) and not Runs._has(g.o[k], c):
					_draw_debris(sp.lerp(_ppos(r + 1, c), 0.5), r * 89 + k * 17 + c + 40, al)
			if not is_slip and k < Runs.SLOTS - 1 and int(g.s[k + 1]) == 1 and int(g.x[k]) == 0 and int(g.get("slip", {}).get("k", -1)) != k + 1:
				_draw_debris(sp.lerp(_spos(r, k + 1), 0.5), r * 83 + k * 19 + 80, al)
		for k in Runs.SLOTS:
			if int(g.s[k]) == 0:
				continue
			if int(g.get("slip", {}).get("k", -1)) == k:
				_draw_slip(r, k, int(g.slip.to), "gone" if r < step else ("open" if r == step and can.has(k) else "far"))
				continue
			var state := "far"
			if r < step:
				state = "gone"
			elif r == step and Runs.on_stone(run) == k:
				state = "here"
			elif r == step and can.has(k):
				state = "open"
			_draw_stone(_spos(r, k), state, Runs._gap_dead(g, k))
	# the way back a retreat would take: a small amber ring with a back arrow
	if back >= -1:
		var bp := _spos(step, back) if back >= 0 else _ppos(step, clampi(int(run.get("at", 0)), 0, m[step].size() - 1))
		var br := STONE_R + 7.0 if back >= 0 else _prad(step) + 8.0
		var amber := Color(1.0, 0.72, 0.3, 0.55 + 0.25 * sin(_t * 3.0))
		for q in 8:
			_map.draw_arc(bp, br, q * TAU / 8.0 + _t * 0.5, q * TAU / 8.0 + _t * 0.5 + 0.45, 6, amber, 1.8, true)

# Luna's stepping stone (route/stone.png) and its wrecked twin for a dead end (route/stone_broken.png):
# both cut on one box, so the disc sits in the same place on each
const STONE_W := 50.0          # how wide her stone is drawn
const STONE_TOP_Y := 0.43      # the middle of the disc's top, down the cut picture
const STONE_SQUASH := 0.44     # how flat that top is
func _draw_stone(p: Vector2, state: String, dead: bool = false) -> void:
	var al := 0.24 if state == "gone" else (1.0 if state == "open" or state == "here" else 0.8)
	var breathe := 0.5 + 0.5 * sin(_t * 3.4 + p.x * 0.02)
	if state == "open":
		Backdrop.soft_glow(_map, p, STONE_R * 2.4, Color(0.75, 0.93, 1.0, 0.14 + 0.12 * breathe))
		_map.draw_arc(p, STONE_R + 5.0 + 2.0 * breathe, 0.0, TAU, 36, Color(0.8, 0.95, 1.0, 0.8 - 0.4 * breathe), 1.6, true)
	var stone: Texture2D = _tex.get("r_stone_broken" if dead else "r_stone")
	if stone == null:
		stone = _tex.get("r_stone")
	var plat: Texture2D = _tex.get("r_platform")
	if stone != null:
		var sw := STONE_W
		var sh: float = sw * float(stone.get_height()) / float(stone.get_width())
		var lit: bool = state == "open" or state == "here"
		var sl := (0.95 if lit else 0.58) * (0.9 if dead else 1.0)   # her stone is pale: drawn down to the decks' own darkness, bright only when he may hop to it
		_map.draw_texture_rect(stone, Rect2(p.x - sw * 0.5, p.y - sh * STONE_TOP_Y, sw, sh), false, Color(sl, sl, sl * 1.06, al))
		if lit and not dead:   # a rim of light on the one he may hop to / stands on
			_map.draw_set_transform(p, 0.0, Vector2(1.0, STONE_SQUASH))
			_map.draw_arc(Vector2.ZERO, sw * 0.47, 0.0, TAU, 40, Color(0.75, 0.9, 1.0, 0.55 * al), 1.5, true)
			_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif plat != null:
		var pw := R_PLAT * 2.9 * 0.55
		var ph: float = pw * float(plat.get_height()) / float(plat.get_width())
		var lift := 1.25 if state == "open" or state == "here" else 0.95
		_map.draw_texture_rect(plat, Rect2(p.x - pw * 0.5, p.y - ph * PLAT_TOP_Y, pw, ph), false, Color(lift, lift, lift * 1.06, al))
		_map.draw_set_transform(p, 0.0, Vector2(1.0, PLAT_SQUASH))
		_map.draw_arc(Vector2.ZERO, pw * 0.485, 0.0, TAU, 40, Color(0.7, 0.8, 0.95, (0.6 if state == "open" or state == "here" else 0.3) * al), 1.6, true)
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_map.draw_circle(p + Vector2(0, 3.0), STONE_R, Color(0.03, 0.05, 0.09, al))
		_map.draw_circle(p, STONE_R, Color(0.1, 0.14, 0.22, al))
		_map.draw_arc(p, STONE_R - 1.0, 0.0, TAU, 32, Color(0.7, 0.8, 0.95, 0.55 * al), 1.6, true)

# DEBRIS, a stand-in: three dark irregular chunks with a faint rim, slowly turning: "you cannot pass here"
# LUNA'S DEBRIS (route/debris_rock_1..4, debris_wreck_1..4): one big piece and one small one a spot,
# picked by the run's seed so a field is mixed and the same every time, drifting and slowly turning.
# Her redone wrecks (2026-11-28) are mid-grey with rust edges and read by themselves: no extra lift.
const DEBRIS_LIFT_WRECK := 1.0
const DEBRIS_LIFT_ROCK := 1.15
const DEBRIS_K := 0.3          # screen px a pixel of the cut picture
var _debris_tex: Array = []    # [[Texture2D, lift]]
var _clutter_tex: Array = []
func _hash01(n: int) -> float:
	return fposmod(sin(float(n) * 12.9898 + 4.1414) * 43758.5453, 1.0)

func _draw_debris(p: Vector2, sd: int, al: float) -> void:
	if _scroll != null and (p.y < _scroll.scroll_vertical - 60.0 or p.y > _scroll.scroll_vertical + _scroll.size.y + 60.0):
		return   # off the screen
	if not _debris_tex.is_empty():
		var base: int = int(run.get("seed", 1)) * 131 + sd * 7919
		for n in 2:
			var h0 := _hash01(base + n * 17)
			var h1 := _hash01(base + n * 17 + 5)
			var h2 := _hash01(base + n * 17 + 11)
			var pick: Array = _debris_tex[int(h0 * 997.0) % _debris_tex.size()]
			var dt: Texture2D = pick[0]
			var k := DEBRIS_K * (1.0 if n == 0 else 0.52) * (0.85 + 0.3 * h1)
			var off := Vector2.ZERO if n == 0 else Vector2(lerpf(-13.0, 13.0, h1), lerpf(-9.0, 9.0, h2)) + Vector2(4.0 if h1 > 0.5 else -4.0, 0.0)
			var c := p + off + Vector2(sin(_t * 0.5 + sd + n), cos(_t * 0.4 + sd * 0.7 + n)) * 1.5
			var spin := lerpf(0.1, 0.26, h2) * (1.0 if h1 < 0.5 else -1.0)
			var ds: Vector2 = dt.get_size() * k
			var lf: float = float(pick[1])
			_map.draw_set_transform(c, h0 * TAU + _t * spin, Vector2.ONE)
			_map.draw_texture_rect(dt, Rect2(-ds * 0.5, ds), false, Color(lf, lf, lf, al))
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(run.get("seed", 1)) * 131 + sd * 7919
	for n in 3:
		var rad := (11.5 if n == 0 else 6.0) + rng.randf() * 2.5
		var off := Vector2.ZERO if n == 0 else Vector2(rng.randf_range(-11.0, 11.0), rng.randf_range(-8.0, 8.0))
		var spin := rng.randf_range(0.12, 0.3) * (1.0 if rng.randf() < 0.5 else -1.0)
		var c := p + off + Vector2(sin(_t * 0.5 + sd + n), cos(_t * 0.4 + sd * 0.7 + n)) * 1.5
		var poly := PackedVector2Array()
		var nv := 6 + rng.randi() % 2
		for v in nv:
			var a := TAU * v / nv + _t * spin
			poly.append(c + Vector2(cos(a), sin(a) * 0.82) * rad * rng.randf_range(0.62, 1.0))
		_map.draw_colored_polygon(poly, Color(0.2, 0.165, 0.16, 0.97 * al))
		poly.append(poly[0])
		_map.draw_polyline(poly, Color(0.86, 0.66, 0.56, 0.8 * al), 1.3, true)
		_map.draw_line(poly[0], poly[2], Color(0.05, 0.04, 0.05, 0.55 * al), 1.2, true)

# A SLIPSTREAM LAUNCHER (Runs.slip_of): not a stone to stand on but a ring of gold light with an arrow
# pointing ahead, and the one drawn path left on the board: a faint arc to the platform it throws him
# to, two rows on, with a spark running along it. A stand-in until Luna paints the launcher.
const SLIP_COL := Color(1.0, 0.84, 0.4)
func _slip_arc(r: int, k: int, to: int, u: float) -> Vector2:
	var a := _spos(r, k)
	var b := _ppos(r + 2, to) + Vector2(0, -HERO_UP)
	var side := -1.0 if a.x > _map.size.x * 0.5 else 1.0
	var mid := (a + b) * 0.5 + Vector2(side * -46.0, -10.0)   # it bows outward, round the row it skips
	return a.lerp(mid, u).lerp(mid.lerp(b, u), u)

func _draw_slip(r: int, k: int, to: int, state: String) -> void:
	var p := _spos(r, k)
	var al := 0.25 if state == "gone" else 1.0
	var breathe := 0.5 + 0.5 * sin(_t * 3.4)
	var n := 22
	for q in n:   # the arc: dashes of light, brighter toward the landing
		var u0 := float(q) / n
		if q % 2 == 0:
			_map.draw_line(_slip_arc(r, k, to, u0), _slip_arc(r, k, to, u0 + 0.6 / n), Color(SLIP_COL, (0.16 + 0.3 * u0) * al), 1.6, true)
	if state != "gone":
		var su := fmod(_t * 0.55 + r * 0.37, 1.0)
		_map.draw_circle(_slip_arc(r, k, to, su), 2.6, Color(1.0, 0.95, 0.75, 0.9 * sin(su * PI)))
	if state == "open":
		Backdrop.soft_glow(_map, p, STONE_R * 2.8, Color(SLIP_COL, 0.18 + 0.14 * breathe))
		_map.draw_arc(p, STONE_R + 7.0 + 2.0 * breathe, 0.0, TAU, 36, Color(1, 1, 1, 0.75 - 0.4 * breathe), 1.6, true)
	else:
		Backdrop.soft_glow(_map, p, STONE_R * 2.0, Color(SLIP_COL, 0.1 * al))
	_map.draw_set_transform(p, 0.0, Vector2(1.0, 0.6))
	_map.draw_circle(Vector2.ZERO, STONE_R + 1.0, Color(0.05, 0.05, 0.09, 0.85 * al))
	_map.draw_arc(Vector2.ZERO, STONE_R + 1.0, 0.0, TAU, 40, Color(SLIP_COL, 0.95 * al), 2.2, true)
	_map.draw_arc(Vector2.ZERO, STONE_R - 4.5, _t * 1.4, _t * 1.4 + PI * 1.3, 24, Color(1.0, 0.95, 0.8, 0.7 * al), 1.4, true)
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for q in 2:   # two chevrons of light rising out of it: "this throws you ahead"
		var rise := fmod(_t * 0.9 + q * 0.5, 1.0)
		var cy := p.y - 3.0 - rise * 15.0
		var ca := (1.0 - rise) * al
		_map.draw_polyline(PackedVector2Array([Vector2(p.x - 7.0, cy + 5.0), Vector2(p.x, cy - 2.0), Vector2(p.x + 7.0, cy + 5.0)]), Color(1.0, 0.92, 0.6, ca), 2.2, true)

# THE LIVES: three small gold wings (a pilot's wings: not a heart, not the health bar's colour), hollow when spent
func _draw_lives() -> void:
	var left := Runs.lives_left(run)
	for n in Runs.max_lives(run):
		var c := Vector2(10.0 + n * 17.0, 16.0)
		var col := UIKit.GOLD if n < left else Color(UIKit.T_TEXT2, 0.45)
		var wing := PackedVector2Array([c + Vector2(-7.0, -3.5), c + Vector2(0.0, 1.5), c + Vector2(7.0, -3.5), c + Vector2(4.0, 2.0), c + Vector2(0.0, 5.5), c + Vector2(-4.0, 2.0)])
		if n < left:
			_lives.draw_colored_polygon(wing, col)
		else:
			wing.append(wing[0])
			_lives.draw_polyline(wing, col, 1.2, true)

func _draw_pips() -> void:
	var left := Runs.retreats_left(run)
	var on := Runs.can_retreat(run)
	var col := Color(1.0, 0.72, 0.3) if on else UIKit.CYAN
	var c := Vector2(13.0, 16.0)
	_pips.draw_arc(c, 6.5, -PI * 0.2, PI * 1.25, 14, col, 1.8, true)   # a back arrow
	var tip := c + Vector2(cos(PI * 1.25), sin(PI * 1.25)) * 6.5
	_pips.draw_colored_polygon(PackedVector2Array([tip + Vector2(-4.5, 1.0), tip + Vector2(2.5, -3.5), tip + Vector2(2.0, 4.0)]), col)
	for n in Runs.RETREATS:
		var pc := Vector2(31.0 + n * 14.0, 16.0)
		if n < left:
			_pips.draw_circle(pc, 4.5, col)
		else:
			_pips.draw_arc(pc, 4.0, 0.0, TAU, 20, Color(1, 1, 1, 0.3), 1.3, true)

# one hop onto a stone (or back, a retreat): he flies it, the save has it when he lands
func _hop(k: int, is_retreat: bool = false) -> void:
	_busy = true
	_flying = true
	if _info != null:
		_info.visible = false
	var step := int(run.get("step", 0))
	var from := _hero_pos
	var to := (_spos(step, k) + Vector2(0, -STONE_UP)) if k >= 0 else (_ppos(step, clampi(int(run.get("at", 0)), 0, Runs.rows(run)[step].size() - 1)) + Vector2(0, -HERO_UP))
	Sfx.play("tap")
	var tw := create_tween().set_parallel(true)
	tw.tween_method(_fly_step.bind(from, to), 0.0, 1.0, HOP_T)
	tw.tween_interval(HOP_T + 0.1)   # (he lands when he did before; the board follows him meanwhile)
	_scroll.follow(_follow_hero)
	tw.chain().tween_callback(func():
		_scroll.follow(Callable())   # (the glide settles where he landed)
		_flying = false
		_hero_pos = to
		_squash()
		_write_hop(k, is_retreat)
		_busy = false
		if Runs.slip_to(run) >= 0:   # a launcher: it throws him at once
			_launch())

# the slipstream throws him along its arc onto its landing platform, two rows on; that stop then opens
func _launch() -> void:
	var to_i := Runs.slip_to(run)
	if to_i < 0:
		return
	_busy = true
	_flying = true
	var r := int(run.get("step", 0))
	var k := Runs.on_stone(run)
	var land := _ppos(r + 2, to_i) + Vector2(0, -HERO_UP)
	Sfx.play("upgrade")
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(u: float):
		var e := u * u * (3.0 - 2.0 * u)
		_hero_pos = _slip_arc(r, k, to_i, e)
		_trail.append([_hero_pos + Vector2(0, HERO_R * 0.6), _t]), 0.0, 1.0, 0.75)
	tw.tween_interval(0.85)
	_scroll.follow(_follow_hero)   # the board keeps him in view along the arc
	tw.chain().tween_callback(func():
		_scroll.follow(Callable())
		_flying = false
		_hero_pos = land
		_ping_at = land + Vector2(0, HERO_UP)
		_ping_t = _t
		_squash()
		d = Progress.read()
		var rr := Runs.active(d)
		var kind := ""
		if not rr.is_empty() and not Runs.over(rr):
			kind = Runs.go_slip(rr)
			if kind != "":
				d["run"] = rr
				if Runs.is_fight(kind):
					d["selected_mode"] = "run"
				Progress.write(d)
				run = rr
		get_tree().create_timer(0.26).timeout.connect(func():
			if is_instance_valid(self):
				_open_stop(kind)))

func _write_hop(k: int, is_retreat: bool) -> bool:
	d = Progress.read()
	var r := Runs.active(d)
	if r.is_empty() or Runs.over(r):
		return false
	var ok := Runs.retreat(r) if is_retreat else Runs.hop(r, k)
	if ok:
		d["run"] = r
		Progress.write(d)
		run = r
	if _pips != null and is_instance_valid(_pips):
		_pips.queue_redraw()
	return ok

func _retreat() -> void:
	var back := Runs.retreat_to(run)
	if back >= -1:
		_hop(back, true)

func _tap_stone(r: int, k: int) -> void:
	if _busy:
		return
	var step := int(run.get("step", 0))
	if r == step and Runs.hops(run).stones.has(k):
		_hop(k)
	elif r == step and Runs.retreat_to(run) == k:
		_retreat()
	elif r == step and Runs.on_stone(run) == k:
		_say_text(null, "Stepping stone", UIKit.TEXT, "You are here")
	elif r == step and Runs.on_stone(run) < 0 and Runs.is_dead_end(run, r, k) and Runs.retreats_left(run) <= 0:
		_say_text(null, "Dead end", Color(1.0, 0.72, 0.3), "No retreats left")
	else:
		_say_text(null, "Stepping stone", UIKit.TEXT, "Behind you" if r < step else ("Debris blocks the way" if r == step else "An empty platform on the way"))

func _draw_lane(a: Vector2, b: Vector2, ra: float, rb: float, state: String) -> void:
	var dist := a.distance_to(b)
	var dir := (b - a) / maxf(dist, 1.0)
	var p0 := a + dir * (ra + 7.0)
	var p1 := b - dir * (rb + 7.0)
	var n := maxi(int(p0.distance_to(p1) / 11.0), 1)
	for k in n + 1:
		var u := float(k) / n
		var q := p0.lerp(p1, u)
		match state:
			"lit":   # light runs along it, toward where he may go
				var wave := 0.5 + 0.5 * sin((u * 3.2 - _t * 2.6) * TAU * 0.5)
				_map.draw_circle(q, 2.3 + 1.1 * wave, Color(1.0, 0.92, 0.62, 0.55 + 0.45 * wave))
			"walked":
				_map.draw_circle(q, 2.0, Color(0.31, 0.88, 1.0, 0.5))
			"gone":
				_map.draw_circle(q, 1.4, Color(1, 1, 1, 0.07))
			_:
				_map.draw_circle(q, 1.7, Color(1, 1, 1, 0.26))

# A platform. STAND-IN, drawn in code until Luna paints it: a small disc of dark metal with a lit rim
# in the colour of its kind, its kind as ONE icon. States: here / done (a tick) / open (he may fly
# there now: it breathes) / far (ahead) / gone (passed by).
# the stand-in platform drawn in code (the boss platform and the start pad until Luna's arrive; all of them
# if route/platform.png is missing)
func _draw_platform_code(p: Vector2, r: float, kind: String, state: String, col: Color, al: float) -> void:
	# the underside, the deck, the lit rim
	_map.draw_circle(p + Vector2(0, 6.0), r * 0.94, Color(0.02, 0.03, 0.06, al))
	_map.draw_circle(p + Vector2(0, 3.0), r, Color(0.05, 0.075, 0.13, al))
	_map.draw_circle(p, r, Color(0.085, 0.125, 0.2, al))
	_map.draw_circle(p, r - 5.5, Color(Color(0.13, 0.19, 0.29).lerp(col, 0.2), al))
	_map.draw_arc(p, r - 1.2, 0.0, TAU, 48, Color(col, (0.95 if state == "open" or state == "here" or state == "landed" else 0.7) * al), 2.4, true)
	_map.draw_arc(p, r - 5.5, PI * 1.05, PI * 1.95, 20, Color(1, 1, 1, 0.16 * al), 1.2, true)   # light on the far edge
	for k in 4:   # four deck lights
		var a := PI * 0.25 + k * PI * 0.5
		_map.draw_circle(p + Vector2(cos(a), sin(a)) * (r - 1.2), 2.0, Color(col.lightened(0.5), al))
	var ic: Texture2D = _tex.get("k_" + kind)
	if ic != null and kind != "start":
		var s := r * (1.2 if kind == "boss" else 1.26)
		_map.draw_texture_rect(ic, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, al if state != "done" else 0.5))

# her platform, loaded once (null while it is not delivered)
const EMBLEM_OF := {"rest": "heal", "card": "beacon", "champ": "elite"}   # a stop's kind -> her emblem's name, where they differ
const PLAT_TOP_Y := 0.43     # the middle of the deck's top oval, as a share of the cut picture's height
const PLAT_SQUASH := 0.52    # how flat that oval is (its height over its width)
const PLAT_LIFT := 1.55      # her deck is dark graphite on a dark sky: drawn this much brighter
func _plat_tex() -> Texture2D:
	if not _tex.has("plat"):
		_tex["plat"] = load("res://route/platform.png") if ResourceLoader.exists("res://route/platform.png") else null
	return _tex["plat"]

# WHO WAITS THERE (Rudy 2026-11-27: "they wouldn't just be images on the platforms. They would actually
# be like the enemy figures ... 2 or 3 bugs hovering in place, flapping their wings. If it's the hive
# mother as the final boss, she can be on the platform as well, hovering"). The fight's own figures
# (EnemyRig), of this stage's families: a fight = scouts (a shooter with them from row 2, a fourth from
# row 4), an elite = a heavy between two divers, a champion = its mini-boss, the final platform = the
# stage's boss. [[id, dx, dy, scale]], dx / dy in platform radii, back to front.
const FOE_K := 0.6             # how big they are beside the fight's own size
func _foes(kind: String, row: int) -> Array:
	var key := "%d:%s:%d" % [Runs.stage_i(run), kind, row]
	if _foe_cache.has(key):
		return _foe_cache[key]
	var lead := Runs.family(run)
	var sec := Runs.family2(run) if Runs.family2(run) >= 0 else lead
	var out: Array = []
	match kind:
		"boss":
			out = [[Runs.boss_id(run), 0.0, -0.5, 0.68 if Runs.boss_mini(run) else 0.9]]
		"champ":
			out = [[Runs.champ_boss(run), 0.0, -0.62, 0.62]]
		"elite":
			out = [[StageData.family_unit(lead, "drifter"), 0.0, -0.86, 1.05], [StageData.family_unit(lead, "diver"), -0.74, -0.34, 0.95], [StageData.family_unit(sec, "diver"), 0.74, -0.34, 0.95]]
		"fight":
			if row >= 2:
				out.append([StageData.family_unit(lead, "spitter"), 0.0, -0.92, 0.95])
			out.append([StageData.family_unit(lead, "scout"), -0.62, -0.42, 0.95])
			out.append([StageData.family_unit(sec, "scout"), 0.62, -0.42, 0.95])
			if row >= 4:
				out.append([StageData.family_unit(sec, "scout"), 0.0, -0.2, 0.9])
	_foe_cache[key] = out
	return out

# THE RED LOOK (Rudy 2026-11-30: "outline them, glowing red, instead of the enemies just hovering there in the
# natural state"): a Champion's figure and an Enraged pack's figures hover in a soft red glow that pulses, with a
# thin red wash over them. Light laid behind and over Luna's figures: they are never redrawn.
const RED_GLOW := Color(1.0, 0.24, 0.2)
func _draw_foes(p: Vector2, r: float, kind: String, row: int, al: float, red: bool = false) -> void:
	if _scroll != null and (p.y < _scroll.scroll_vertical - 110.0 or p.y > _scroll.scroll_vertical + _scroll.size.y + 110.0):
		return   # off the screen
	var n := 0
	for f in _foes(kind, row):
		n += 1
		var id := String(f[0])
		var ph: float = p.x * 0.07 + n * 1.9
		var sz: float = float(StageData.ENEMIES[id].size) * 1.35 * float(f[3]) * FOE_K
		if kind == "boss" or kind == "champ":   # a boss fits its deck
			sz = minf(sz, r * ((1.75 if Runs.boss_mini(run) else 1.3) if kind == "boss" else 1.9))   # (a grown boss spreads its arms well past its size)
		var at := p + Vector2(float(f[1]) * r, float(f[2]) * r + sin(_t * 2.3 + ph) * 2.0)
		_map.draw_set_transform(Vector2(at.x, p.y + float(f[2]) * r * 0.25 + r * 0.1), 0.0, Vector2(1.0, 0.4))   # its shadow on the deck
		_map.draw_circle(Vector2.ZERO, sz * 0.3, Color(0, 0, 0, 0.3 * al))
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var beat := 0.5 + 0.5 * sin(_t * 4.2 + ph)
		if red:   # behind it: a wide soft glow and a tighter hot one
			Backdrop.soft_glow(_map, at, sz * 1.3, Color(RED_GLOW, (0.3 + 0.2 * beat) * al))
			Backdrop.soft_glow(_map, at, sz * 0.75, Color(1.0, 0.36, 0.28, (0.3 + 0.22 * beat) * al))
		EnemyRig.draw_any(_map, id, at, sz, _t, ph, al)
		if red:   # over it: a thin red wash, so the figure itself leans red
			Backdrop.soft_glow(_map, at, sz * 0.55, Color(RED_GLOW, (0.07 + 0.06 * beat) * al))

# ------------------------------------------------------------------ LUNA'S STATIONS (2026-11-27,
# LUNA-BRIEF-star-route-stations.md; tools/cut_route.gd -> route/st_<station>_<piece>.png)
# A real little object stands on the deck of a rest / card / supply / works platform in place of the
# flat emblem, and it MOVES. Every piece of one station was cut on ONE box, so the pieces are laid in
# one rectangle and line up; the numbers below are places on that cut picture, in ITS pixels (her
# canvas px less the box's corner, halved). "k" = screen px a pixel of the cut picture.
#   heal    the capsule; the cross pulses; the ring of light at its foot pulses and turns in its plane
#   cards   the pedestal; the glow breathes; her ONE card drawn three times in a fan, each bobbing
#   supply  the closed pile; now and then it swaps to her open pile (lid hinged up) with a gold glow
#   works   a real workbench (redo of 2026-11-28) standing on the deck; her arm, mirrored and scaled by the
#           cutter, stands on its back right corner and swings from its knuckle, a spark at the tip
# A USED station (he stands there / has been there) is switched off: dimmed, its lights out, nothing moves.
const STATION_OF := {"rest": "heal", "card": "cards", "supply": "supply", "works": "works"}
const ST_PIECES := ["st_heal_base", "st_heal_cross", "st_heal_ring", "st_cards_base", "st_cards_card", "st_cards_glow",
	"st_supply_whole", "st_supply_crates", "st_works_bench", "st_works_post", "st_works_arm"]
const ST := {
	"heal": {"k": 0.27, "foot": Vector2(86, 191), "lift": 1.35, "cross": Vector2(86, 85.5), "ring": Vector2(86, 202), "ring_sq": 0.42},
	"cards": {"k": 0.3, "foot": Vector2(57, 187), "lift": 1.3, "dish": Vector2(57, 99), "card": Rect2(19, 27.5, 77.5, 115),
		"fan": [Vector2(-45, -85), Vector2(0, -92), Vector2(44, -85)], "card_k": 0.68},
	# the redo of 2026-11-28 (cut box on her canvas: supply (77,127), works (104,125); numbers = (canvas px - corner) / 2)
	"supply": {"k": 0.3, "foot": Vector2(89.5, 121), "lift": 1.0, "inside": Vector2(89, 36)},
	"works": {"k": 0.3, "foot": Vector2(75.5, 164), "lift": 1.3, "knuckle": Vector2(121, 9), "tip": Vector2(84.6, 62.4), "arm_rest": 0.12},
}

func _st_piece(tex: Texture2D, origin: Vector2, k: float, mod: Color, pivot: Vector2 = Vector2.ZERO, rot: float = 0.0, scl: Vector2 = Vector2.ONE) -> void:
	_map.draw_set_transform(origin + pivot * k, rot, scl)
	_map.draw_texture_rect(tex, Rect2(-pivot * k, tex.get_size() * k), false, mod)

func _draw_station(p: Vector2, r: float, kind: String, state: String, al: float) -> bool:
	var id := String(STATION_OF[kind])
	var base: Texture2D = _tex.get("r_st_%s_%s" % [id, {"heal": "base", "cards": "base", "supply": "whole", "works": "bench"}[id]])
	if base == null:
		return false
	if _scroll != null and (p.y < _scroll.scroll_vertical - 110.0 or p.y > _scroll.scroll_vertical + _scroll.size.y + 110.0):
		return true   # off the screen
	var s: Dictionary = ST[id]
	var k: float = float(s.k)
	var used: bool = state == "done" or state == "here" or state == "landed"
	var live: bool = not used and state != "gone"
	var lf: float = float(s.lift) * (0.55 if used else 1.0)
	var mod := Color(lf, lf, lf * 1.04, al if not used else maxf(al, 0.85))
	var ph: float = p.x * 0.05 + p.y * 0.013
	var foot := p + Vector2(0.0, r * 0.1)
	# he lands in the middle of the deck: the station stands aside for him
	var near: float = clampf(1.0 - (_hero_pos + Vector2(0, HERO_UP)).distance_to(p) / (r * 1.5), 0.0, 1.0)
	foot += Vector2(-r * 0.78, -r * 0.14) * near
	var o: Vector2 = foot - Vector2(s.foot) * k
	match id:
		"heal":
			var ring: Texture2D = _tex.get("r_st_heal_ring")
			if ring != null and live:   # the ring of light lying round its foot: pulsing, turning in the deck's plane
				var sq: float = float(s.ring_sq)
				var pulse: float = 0.5 + 0.5 * sin(_t * 2.6 + ph)
				var c: Vector2 = o + Vector2(s.ring) * k
				var m := Transform2D(0.0, Vector2(1.0 + 0.06 * pulse, (1.0 + 0.06 * pulse) * sq), 0.0, c) * Transform2D(_t * 0.7 + ph, Vector2.ZERO) * Transform2D(0.0, Vector2(1.0, 1.0 / sq), 0.0, Vector2.ZERO)
				_map.draw_set_transform_matrix(m)
				_map.draw_texture_rect(ring, Rect2(-Vector2(s.ring) * k, ring.get_size() * k), false, Color(1, 1, 1, (0.55 + 0.45 * pulse) * al))
			_st_piece(base, o, k, mod)
			var cross: Texture2D = _tex.get("r_st_heal_cross")
			if cross != null:
				if live:
					var cp: float = 0.5 + 0.5 * sin(_t * 3.2 + ph)
					Backdrop.soft_glow(_map, o + Vector2(s.cross) * k, 20.0, Color(0.44, 0.94, 0.72, (0.18 + 0.2 * cp) * al))
					_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					_st_piece(cross, o, k, Color(1.0 + 0.5 * cp, 1.0 + 0.5 * cp, 1.0 + 0.5 * cp, al), Vector2(s.cross), 0.0, Vector2.ONE * (1.0 + 0.1 * cp))
				else:
					_st_piece(cross, o, k, Color(0.3, 0.34, 0.33, mod.a))
		"cards":
			_st_piece(base, o, k, mod)
			var glow: Texture2D = _tex.get("r_st_cards_glow")
			var card: Texture2D = _tex.get("r_st_cards_card")
			if live:
				if glow != null:
					_st_piece(glow, o, k, Color(1, 1, 1, (0.6 + 0.35 * sin(_t * 2.2 + ph)) * al))
				if card != null:
					var cr: Rect2 = s.card
					var ck: float = k * float(s.card_k)
					for n in [0, 2, 1]:   # the middle card in front
						var bob: float = sin(_t * 1.9 + ph + n * 2.1) * 2.2
						_map.draw_set_transform(o + (Vector2(s.dish) + Vector2(s.fan[n])) * k + Vector2(0.0, bob), (n - 1) * 0.46 + 0.05 * sin(_t * 1.3 + n * 1.7 + ph), Vector2.ONE)
						_map.draw_texture_rect_region(card, Rect2(-cr.size * ck * 0.5, cr.size * ck), cr, Color(1, 1, 1, al))
		"supply":
			var crates: Texture2D = _tex.get("r_st_supply_crates")
			# Her redone `crates` has the top crate open with its lid hinged up behind it; the cutter laid
			# it on `whole` (same lower crates), so the two swap cleanly. Her separate `lid` picture does
			# not fit either of them and is not drawn.
			if used and crates != null:   # opened and emptied: the open pile, its glow gone with the dimming
				_st_piece(crates, o, k, mod)
			else:
				_st_piece(base, o, k, mod)
				var u: float = fmod(_t + ph * 3.0, 6.5)
				if live and u < 2.0 and crates != null:   # now and then the lid swings up: the open crate and a warm gold glow show
					var op: float = clampf(sin(PI * u / 2.0) * 1.9, 0.0, 1.0)
					op = op * op * (3.0 - 2.0 * op)
					_st_piece(crates, o, k, Color(mod.r, mod.g, mod.b, al * op))
					_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					Backdrop.soft_glow(_map, o + Vector2(s.inside) * k, 15.0 + 3.0 * sin(_t * 9.0 + ph), Color(1.0, 0.8, 0.35, 0.3 * op * al))
		"works":
			_st_piece(base, o, k, Color(lf, lf, lf * 1.04, mod.a))
			var post: Texture2D = _tex.get("r_st_works_post")
			var arm: Texture2D = _tex.get("r_st_works_arm")
			var alf: float = 1.25 * (0.55 if used else 1.0)
			var amod := Color(alf, alf, alf * 1.04, mod.a)
			if post != null:
				_st_piece(post, o, k, amod)
			if arm != null:
				# the arm reaches down-left over the part: a bigger angle lifts its tip, arm_rest lays it on the part
				var rest: float = float(s.arm_rest)
				var sw: float = (rest + 0.11 - 0.11 * sin(_t * 1.6 + ph) + 0.03 * sin(_t * 4.3 + ph)) if live else rest + 0.3
				_st_piece(arm, o, k, amod, Vector2(s.knuckle), sw)
				if live and sin(_t * 1.6 + ph) > 0.55:   # welding: a spark at the tip while the arm is down on the part
					var tip: Vector2 = o + (Vector2(s.knuckle) + (Vector2(s.tip) - Vector2(s.knuckle)).rotated(sw)) * k
					var fl: float = 0.5 + 0.5 * sin(_t * 37.0 + ph)
					_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					Backdrop.soft_glow(_map, tip, 9.0 + 4.0 * fl, Color(0.55, 0.8, 1.0, 0.45 * al))
					_map.draw_circle(tip, 1.4 + 0.9 * fl, Color(0.9, 0.97, 1.0, al))
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

# CLUTTER (route/clutter_0..7, Luna's eight small deck objects): one at the edge of a platform, sometimes
# two, often none; picked by the run's seed, the row and the platform's place, so a board is the same every
# time. The three places are on the deck's rim, clear of the enemies, the station, the hero and the tick.
const CLUTTER_K := 0.22
const CLUTTER_AT := [Vector2(-1.04, 0.3), Vector2(1.04, 0.3), Vector2(-1.0, -0.3)]   # in platform radii: front left, front right, back left
func _draw_clutter(p: Vector2, r: float, row: int, al: float) -> void:
	if _clutter_tex.is_empty() or (_scroll != null and (p.y < _scroll.scroll_vertical - 60.0 or p.y > _scroll.scroll_vertical + _scroll.size.y + 60.0)):
		return
	var base: int = int(run.get("seed", 1)) * 31 + row * 977 + int(p.x) * 13
	var roll := _hash01(base)
	var n := 0 if roll < 0.45 else (1 if roll < 0.87 else 2)
	var first := int(_hash01(base + 3) * 3.0) % 3
	for q in n:
		var ct: Texture2D = _clutter_tex[int(_hash01(base + 7 + q * 5) * 997.0) % _clutter_tex.size()]
		var at: Vector2 = CLUTTER_AT[(first + q) % 3]
		var cs: Vector2 = ct.get_size() * CLUTTER_K
		var c := p + at * r
		_map.draw_texture_rect(ct, Rect2(c.x - cs.x * 0.5, c.y - cs.y + 3.0, cs.x, cs.y), false, Color(0.92, 0.94, 1.0, al))

var _foe_cache := {}
var _dbg_force: Array = []   # captures only: station kinds put on every ordinary platform in turn
func _dbg_stations() -> void:
	_dbg_force = ["supply", "works", "rest", "card"]

func _draw_platform(p: Vector2, r: float, kind: String, state: String, row: int = -1, rage: bool = false) -> void:
	if not _dbg_force.is_empty() and kind != "boss" and kind != "start":
		kind = String(_dbg_force[(maxi(row, 0) + int(p.x / 90.0)) % _dbg_force.size()])
	var col: Color = Runs.KINDS.get(kind, Runs.KINDS["fight"]).col
	if rage and kind == "fight":   # an ENRAGED PACK: the deck's rim is red too
		col = RED_GLOW
	var al := 1.0
	match state:
		"far": al = 0.82
		"done": al = 0.6
		"gone": al = 0.24
	var breathe := 0.5 + 0.5 * sin(_t * 3.4)
	if state == "open":
		Backdrop.soft_glow(_map, p, r * 2.1, Color(col, 0.16 + 0.12 * breathe))
		_map.draw_arc(p, r + 6.0 + 2.5 * breathe, 0.0, TAU, 48, Color(col, 0.75 - 0.35 * breathe), 2.0, true)
	elif state != "gone":
		Backdrop.soft_glow(_map, p, r * 1.7, Color(col, 0.08 * al))
	var plat: Texture2D = _tex.get("r_platform_boss" if kind == "boss" else ("r_pad_start" if kind == "start" else "r_platform"))
	if plat != null:
		# LUNA'S PLATFORM (route/platform.png): her deck, seen from above and a little in front; the game
		# lights its rim in the stop's colour (an oval, the shape of her deck's top) and floats the icon over it
		var pw: float = r * (2.5 if kind == "boss" else (2.3 if kind == "start" else 2.9))
		var ph: float = pw * float(plat.get_height()) / float(plat.get_width())
		_map.draw_texture_rect(plat, Rect2(p.x - pw * 0.5, p.y - ph * PLAT_TOP_Y, pw, ph), false, Color(PLAT_LIFT, PLAT_LIFT, PLAT_LIFT * 1.06, al))
		_map.draw_set_transform(p, 0.0, Vector2(1.0, PLAT_SQUASH))
		if kind == "platform" or (kind != "boss" and kind != "start"):
			_map.draw_arc(Vector2.ZERO, pw * 0.485, 0.0, TAU, 56, Color(col, (0.95 if state == "open" or state == "here" or state == "landed" else 0.65) * al), 2.2 / PLAT_SQUASH * 0.7, true)
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if kind != "boss" and kind != "start" and state != "gone":
			_draw_clutter(p, r, row, al)
		var ic2: Texture2D = _tex.get("k_" + kind)
		if STATION_OF.has(kind) and _draw_station(p, r, kind, state, al):
			pass   # Luna's station stands on the deck (the flat emblem below is the fallback)
		elif ic2 != null and kind != "start" and not Runs.is_fight(kind):   # (a fight shows who waits there: _draw_foes)
			var s2 := r * (1.25 if kind == "boss" else 1.3)
			var bob2: float = sin(_t * 2.0 + p.x * 0.05) * 1.5
			_map.draw_texture_rect(ic2, Rect2(p - Vector2(s2, s2) * 0.5 + Vector2(0, -r * 0.34 + bob2), Vector2(s2, s2)), false, Color(1, 1, 1, al if state != "done" else 0.5))
	else:
		_draw_platform_code(p, r, kind, state, col, al)
	if kind == "champ" and state != "gone":   # A CHAMPION: the elite emblem inside a red ring with four teeth, slowly turning
		var cr := Color(1.0, 0.3, 0.26, (0.95 if state != "done" else 0.5) * al)
		_map.draw_set_transform(p + Vector2(0, -r * 0.34), 0.0, Vector2.ONE)
		_map.draw_arc(Vector2.ZERO, r * 0.98, 0.0, TAU, 48, cr, 2.6, true)
		_map.draw_arc(Vector2.ZERO, r * 1.14, _t * 0.6, _t * 0.6 + PI * 0.6, 16, Color(cr, cr.a * 0.7), 1.6, true)
		_map.draw_arc(Vector2.ZERO, r * 1.14, _t * 0.6 + PI, _t * 0.6 + PI * 1.6, 16, Color(cr, cr.a * 0.7), 1.6, true)
		for q in 4:
			var ta := q * PI * 0.5 + PI * 0.25
			var tdir := Vector2(cos(ta), sin(ta))
			_map.draw_colored_polygon(PackedVector2Array([tdir * r * 0.98 + tdir.orthogonal() * 4.0, tdir * r * 0.98 - tdir.orthogonal() * 4.0, tdir * (r * 0.98 + 8.0)]), cr)
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if Runs.is_fight(kind) and state != "done" and state != "here":   # cleared = they are gone
		_draw_foes(p, r, kind, row, al, kind == "champ" or (rage and kind == "fight"))
	if (state == "done" or state == "here") and kind != "start":   # cleared: a tick (it pops when he arrives)
		var k2 := 1.0
		if state == "here":
			k2 = 1.0 + 0.9 * maxf(1.0 - (_t - _tick_t) / 0.3, 0.0)
		var tp := p + Vector2(r * 0.74, -r * 0.74)
		var tk: Texture2D = _tex.get("r_tick")
		if tk != null:   # Luna's tick, tinted green on a dark disc
			_map.draw_circle(tp, 9.0 * k2, Color(0.03, 0.06, 0.1))
			_map.draw_texture_rect(tk, Rect2(tp - Vector2(9.5, 9.5) * k2, Vector2(19, 19) * k2), false, Color(0.45, 0.95, 0.68))
			return
		_map.draw_circle(tp, 8.5 * k2, Color(0.03, 0.06, 0.1))
		_map.draw_circle(tp, 7.0 * k2, Color(0.36, 0.86, 0.6))
		_map.draw_polyline(PackedVector2Array([tp + Vector2(-3.4, 0.2) * k2, tp + Vector2(-0.9, 2.8) * k2, tp + Vector2(3.6, -2.6) * k2]), Color(0.02, 0.1, 0.06), 2.0 * k2, true)

func _draw_hero() -> void:
	# the jet trail of a flight
	for i in range(_trail.size() - 1, -1, -1):
		var age: float = _t - float(_trail[i][1])
		if age > 0.45:
			_trail.remove_at(i)
			continue
		var k := 1.0 - age / 0.45
		_map.draw_circle(_trail[i][0], 2.0 + 6.0 * k, Color(0.45, 0.9, 1.0, 0.4 * k))
		_map.draw_circle(_trail[i][0], 1.0 + 2.6 * k, Color(1, 1, 1, 0.55 * k))
	var bob := 0.0 if _flying else sin(_t * 2.1) * 2.2
	var p := _hero_pos + Vector2(0, bob)
	if not _flying:   # his shadow on the deck
		_map.draw_set_transform(_hero_pos + Vector2(0, HERO_UP + 2.0), 0.0, Vector2(1.0, 0.42))
		_map.draw_circle(Vector2.ZERO, HERO_R * (0.86 - bob * 0.02), Color(0, 0, 0, 0.34))
	if _hero_ok():   # the hero himself is drawn by _rig, over the map
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	_map.draw_set_transform(p, 0.0, _hero_sq)
	Backdrop.soft_glow(_map, Vector2.ZERO, HERO_R * 2.0, Color(0.31, 0.88, 1.0, 0.2))
	_map.draw_circle(Vector2.ZERO, HERO_R + 2.5, Color(0.03, 0.05, 0.1))
	_map.draw_circle(Vector2.ZERO, HERO_R, Color(0.086, 0.141, 0.239))
	if _hero_face != null:
		_round_face(_map, _hero_face, Vector2.ZERO, HERO_R - 1.5)
	_map.draw_arc(Vector2.ZERO, HERO_R + 0.6, 0.0, TAU, 48, UIKit.CYAN, 2.4, true)
	if not _flying:   # a small pointer under the token: this is you
		_map.draw_colored_polygon(PackedVector2Array([Vector2(-5.0, HERO_R + 3.0), Vector2(5.0, HERO_R + 3.0), Vector2(0, HERO_R + 9.0)]), UIKit.CYAN)
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# a portrait cut to a circle: the widest square from the TOP of the picture (head and shoulders)
func _round_face(ci: CanvasItem, tex: Texture2D, c: Vector2, r: float) -> void:
	var base: Texture2D = tex
	var reg := Rect2(Vector2.ZERO, tex.get_size())
	if tex is AtlasTexture:
		base = (tex as AtlasTexture).atlas
		reg = (tex as AtlasTexture).region
	var side: float = minf(reg.size.x, reg.size.y)
	var sq := Rect2(reg.position.x + (reg.size.x - side) * 0.5, reg.position.y, side, side)
	var bs: Vector2 = base.get_size()
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		var dv := Vector2(cos(a), sin(a))
		pts.append(c + dv * r)
		uvs.append((sq.position + (dv * 0.5 + Vector2(0.5, 0.5)) * sq.size) / bs)
	ci.draw_colored_polygon(pts, Color.WHITE, uvs, base)

# the hero on duty: Luna's portrait (his evolved one when painted), Rook from his turn frame
func _portrait() -> Texture2D:
	var h := Heroes.read(d)
	var id := Heroes.selected(h)
	Skins.sync(d)
	var sk := Skins.portrait_path(id)   # the look he wears (skins.gd)
	if sk != "":
		return load(sk)
	var top_k := 1 if Skins.skin_of(Skins.worn(id)) == "basic" else PilotRig.look_tier(Heroes.tier(h, id))   # (he chose Basic: no star portrait)
	for k in range(top_k, 1, -1):
		var tp := "res://heroes/%s/portrait_t%d.png" % [id, k]
		if ResourceLoader.exists(tp):
			return load(tp)
	var p := "res://heroes/%s/portrait.png" % id
	if ResourceLoader.exists(p):
		return load(p)
	if ResourceLoader.exists("res://pilot_turn/commander_3.png"):
		var tf: Texture2D = load("res://pilot_turn/commander_3.png")
		var at := AtlasTexture.new()
		at.atlas = tf
		var s := tf.get_size()
		at.region = Rect2(s.x * 0.08, 0.0, s.x * 0.84, s.y * 0.6)
		return at
	return null

# ---- taps on the map
func _on_map_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		_press_pos = ev.position
		_press_t = _t
		return
	if ev.position.distance_to(_press_pos) >= Gesture.SLOP or _busy or _scroll.is_catching():   # (a scroll or a caught glide is not a tap)
		return
	if _ld != null:
		_ld_input(ev.position)
		return
	var m := Runs.rows(run)
	for r in m.size():
		for i in m[r].size():
			if ev.position.distance_to(_ppos(r, i)) < _prad(r) + (6.0 if _boarded else 13.0):
				if _t - _press_t > 0.35:   # a HOLD only asks what it is, on any platform
					_say(r, i)
				else:
					_tap(r, i)
				return
	if _boarded:
		for r in Runs.STEPS:
			for k in Runs.SLOTS:
				if int(Runs.gap(run, r).s[k]) == 1 and ev.position.distance_to(_spos(r, k)) < STONE_R + 13.0:
					_tap_stone(r, k)
					return

func _tap(r: int, i: int) -> void:
	if _busy:
		return
	var step := int(run.get("step", 0))
	if _boarded:   # the board: one hop at a time, onto a stop only from a stone beside it
		if r == step + 1 and Runs.hops(run).stops.has(i):
			_fly(i)
		elif r == step and Runs.retreat_to(run) == -1 and i == int(run.get("at", 0)):
			_retreat()
		elif r == step + 1 and Runs.on_stone(run) < 0 and not run.has("to") and not Runs.prize_due(run):
			_say_text(UIKit.ic(String(Runs.KINDS[Runs.kind_at(run, r, i)].icon)), String(Runs.KINDS[Runs.kind_at(run, r, i)].name), Runs.KINDS[Runs.kind_at(run, r, i)].col, "Hop to a stepping stone first")
		else:
			_say(r, i)
		return
	if r == step + 1 and Runs.can_go(run, i) and _stand()[0] == step:
		_fly(i)
	else:
		_say(r, i)

# what a platform is: its name and one line, at the foot of the map for a moment
func _say(r: int, i: int) -> void:
	var kind := Runs.kind_at(run, r, i)
	if not Runs.KINDS.has(kind):
		return
	var def: Dictionary = Runs.KINDS[kind]
	var st := _stand()
	var line := String(def.text)
	if r == int(st[0]) and i == int(st[1]) and not (_boarded and Runs.on_stone(run) >= 0):
		line = "You are here"
	elif r <= int(run.get("step", 0)):
		line = "Behind you"
	elif kind == "fight" and Runs.rage_at(run, r, i):   # an ENRAGED PACK
		_say_text(UIKit.ic("ic_elite"), Runs.RAGE_NAME, RED_GLOW, Runs.RAGE_TEXT)
		return
	_say_text(UIKit.ic(String(def.icon)), String(def.name), def.col, line)

func _say_text(icon: Texture2D, title: String, col: Color, line: String) -> void:
	for c in _info_box.get_children():
		_info_box.remove_child(c)
		c.queue_free()
	if icon != null:
		_info_box.add_child(UIKit.iconed(icon, title, 14, col, 22.0))
	else:
		_info_box.add_child(UIKit.title(title, 14, col))
	_info_box.add_child(UIKit.label(line, 12, UIKit.SOFT))
	_info.visible = true
	_info.reset_size()
	_info.position = Vector2((size.x - _info.size.x) * 0.5, (_ld_head() if _ld != null else _scroll.global_position.y - global_position.y) + 10.0)
	if _info_tw != null and _info_tw.is_valid():
		_info_tw.kill()
	_info.modulate.a = 0.0
	_info_tw = create_tween()
	_info_tw.tween_property(_info, "modulate:a", 1.0, 0.14)
	_info_tw.tween_interval(2.4)
	_info_tw.tween_property(_info, "modulate:a", 0.0, 0.25)
	_info_tw.tween_callback(func(): _info.visible = false)
	Sfx.play("tap")

# he flies along the lane, the map follows, he lands, the stop opens
func _fly(i: int) -> void:
	_busy = true
	_flying = true
	if _info != null:
		_info.visible = false
	var from := _hero_pos
	var to := _ppos(int(run.get("step", 0)) + 1, i) + Vector2(0, -HERO_UP)
	Sfx.play("tap")
	var tw := create_tween().set_parallel(true)
	var ft := HOP_T if _boarded else FLY_T   # a hop from a stone is short and quick
	tw.tween_method(_fly_step.bind(from, to), 0.0, 1.0, ft)
	tw.tween_interval(ft + 0.1)
	_scroll.follow(_follow_hero)   # the board keeps him in view along the lane
	tw.chain().tween_callback(func():
		_scroll.follow(Callable())
		_land(i, to))

func _land(i: int, to: Vector2) -> void:
	_flying = false
	_hero_pos = to
	_ping_at = to + Vector2(0, HERO_UP)
	_ping_t = _t
	_squash()
	var kind := _commit(i)
	get_tree().create_timer(0.26).timeout.connect(func():
		if is_instance_valid(self):
			_open_stop(kind))

# the stop is his: written to the save the moment he lands (run.to, run.node)
func _commit(i: int) -> String:
	d = Progress.read()
	var r := Runs.active(d)
	if r.is_empty() or Runs.over(r):
		return ""
	var kind := Runs.go(r, i)
	if kind == "":
		return ""
	d["run"] = r
	if Runs.is_fight(kind):
		d["selected_mode"] = "run"
	Progress.write(d)
	run = r
	return kind

func _open_stop(kind: String) -> void:
	if kind == "":
		_busy = false
		return
	if Runs.is_fight(kind):
		if FM.gate(self):   # (10.l) a new save with no first building starts no fight: he is taken to the choice of three (the stop waits)
			return
		UIKit.go(self, "res://battle.tscn")
		return
	_busy = true
	match kind:
		"rest": _rest_sheet()
		"supply": _cache_sheet()
		"works": _works_sheet()
		"card": _card_sheet()

# the old way in, kept for the checks: take the first platform of that kind a lane leads to, at once
# (no flight). A fight starts; a station opens its sheet (_dbg_pick takes from it).
func _take(kind: String) -> void:
	d = Progress.read()
	run = Runs.active(d)
	if run.is_empty() or Runs.over(run):
		_show_state()
		return
	var i := Runs.link_of_kind(run, kind)
	if i < 0:
		return
	for k in Runs.route_to(run, i):   # the board: hop by hop over the stones that lead there (each written as a tap writes it)
		if not _write_hop(int(k), false):
			return
	if _map != null:
		_hero_pos = _ppos(int(run.get("step", 0)) + 1, i) + Vector2(0, -HERO_UP)
	_open_stop(_commit(i))

# ------------------------------------------------------------------ the station sheets
func _close_sheet() -> void:
	_sheet_pick = []
	_sheet_take = Callable()
	if _sheets == null:
		return
	_sheets.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in _sheets.get_children():
		_mute(c)
		UIKit.close_sheet(c)

# a sheet on its way out takes no more taps (it slides away for about a fifth of a second and its buttons
# could still be pressed: a quick second tap on TAKE took the station twice; Runs.at_station guards it too)
func _mute(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children():
		_mute(c)

# a bottom sheet in the colour of its station; it stays until he takes what it offers (he has landed)
const PRIZE_DEF := {"name": "Elite prize", "icon": "ic_elite", "col": Color(1.0, 0.82, 0.36)}
func _sheet(kind: String, hdef: Dictionary = {}) -> VBoxContainer:
	_close_sheet()
	# a hint card still up gives way: the sheets live in their own layer, so Hints' own "a new child of the
	# page sends it away" never sees them, and it sat over the sheet's offers (visual check 2026-12-03)
	if has_meta("hint_card") and is_instance_valid(get_meta("hint_card")):
		(get_meta("hint_card") as Node).queue_free()
	var def: Dictionary = hdef if not hdef.is_empty() else (PRIZE_DEF if kind == "prize" else Runs.KINDS[kind])
	var col: Color = def.col
	_sheets.mouse_filter = Control.MOUSE_FILTER_STOP
	# (phase 4) the house drawer, UIKit.sheet_frame, lit in the station's colour: it rises by its own height on the
	# drawer's springs over the frozen, frosted board. Locked: it stays until he takes what it offers (no tap outside;
	# a finger only stretches it and it settles back), and it leaves the house way when the station is used.
	var fr := UIKit.sheet_frame(_sheets, Callable(), Color(col, 0.8), {"name": "StationSheet", "dim": 0.5, "lock": true, "pad": 16, "top": 10})
	var v: VBoxContainer = fr.body
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 8)
	var ic := TextureRect.new()
	ic.texture = UIKit.ic(String(def.icon))
	ic.custom_minimum_size = Vector2(26, 26)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(ic)
	head.add_child(UIKit.title(String(def.name).to_upper(), 20, col))
	v.add_child(head)
	return v

# the station is used: the save has moved on; the page follows in place
func _station_done(sfx: String) -> void:
	Sfx.play(sfx)
	_close_sheet()
	run = Runs.active(d)
	_busy = false
	_tick_t = _t
	_refresh_run()

# HEALING STATION: the three bars as they are and as they will be, one button
func _rest_sheet() -> void:
	var v := _sheet("rest")
	var rows := [["hp", "st_hp", COL_HP, Runs.REST_HP], ["shield", "st_def", COL_SHIELD, Runs.REST_BASE], ["hull", "ic_base", COL_HULL, Runs.REST_BASE]]
	for row in rows:
		var now := clampf(float(run.get(row[0], 1.0)), 0.0, 1.0)
		var then := minf(now + float(row[3]), 1.0)
		var c: Color = row[2]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var ic := TextureRect.new()
		ic.texture = UIKit.ic(String(row[1]))
		ic.custom_minimum_size = Vector2(22, 22)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(ic)
		var bar := Control.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 22)
		bar.draw.connect(func():
			var bw := bar.size.x
			bar.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 4, Vector2.ZERO), Rect2(0, 7, bw, 8))
			bar.draw_style_box(UIKit.pill(Color(c, 0.4), 4, Vector2.ZERO), Rect2(0, 7, maxf(bw * then, 8.0), 8))
			if now > 0.01:
				bar.draw_style_box(UIKit.pill(c, 4, Vector2.ZERO), Rect2(0, 7, maxf(bw * now, 8.0), 8)))
		h.add_child(bar)
		var num := UIKit.title("%d%%" % roundi(then * 100.0), 15, c if then > now + 0.004 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
		num.custom_minimum_size = Vector2(52, 0)
		h.add_child(num)
		v.add_child(h)
	# THE HERO OR THE BASE (Rudy 2026-11-27): one of the two. Whole already = nothing to mend, and the
	# stop is spent all the same ("you kind of wasted a turn by going that way")
	var hero_full := float(run.get("hp", 1.0)) >= 0.995
	var base_full := float(run.get("shield", 1.0)) >= 0.995 and float(run.get("hull", 1.0)) >= 0.995
	var take := func(what: String):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty() and Runs.take_rest(r, what):   # (false: the station was used already, nothing to write)
			d["run"] = r
			Progress.write(d)
		_station_done("claim")
	if hero_full and base_full:
		var none := UIKit.label("All mended", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(none)
		var on := UIKit.gold_button("MOVE ON", 19)
		on.custom_minimum_size = Vector2(0, 54)
		_sheet_take = take.bind("hero")
		on.pressed.connect(_sheet_take)
		v.add_child(on)
		return
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 10)
	var bh := UIKit.gold_button("HEAL HERO", 16)
	var bb := UIKit.gold_button("REPAIR BASE", 16)
	for pair in [[bh, hero_full, "hero"], [bb, base_full, "base"]]:
		var b: Button = pair[0]
		b.custom_minimum_size = Vector2(0, 54)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = bool(pair[1])
		if bool(pair[1]):
			b.text = "HERO IS WHOLE" if String(pair[2]) == "hero" else "BASE IS WHOLE"
		b.pressed.connect(take.bind(String(pair[2])))
		two.add_child(b)
	_sheet_take = take.bind("base" if hero_full else "hero")
	v.add_child(two)
	if Ads.ready() and not hero_full and not base_full:   # an ad mends BOTH (Rudy 2026-11-27); never offered when one is whole already
		var both := UIKit.ghost_button("Watch an ad: mend BOTH", 14)
		both.custom_minimum_size = Vector2(0, 40)
		both.pressed.connect(func(): Ads.show(self, 1, take.bind("both")))
		v.add_child(both)

# a sheet of two or three tiles and one gold button: tap a tile to pick it, the button takes it.
# items: [{tex, name, text, tag, col}]; on_take(i)
func _choice_sheet(kind: String, items: Array, button: String, on_take: Callable, picks: int = 1, head: Dictionary = {}) -> void:
	var v := _sheet(kind, head)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var tiles: Array = []
	var picked: Array = [0] if picks <= 1 else Array(range(mini(picks, items.size())))
	var tall := false   # a long line (a legendary says what its evolution does): taller tiles
	for it0 in items:
		tall = tall or String(it0.get("text", "")).length() > 56
	var go := UIKit.gold_button(button, 19)
	go.custom_minimum_size = Vector2(0, 54)
	var paint := func():
		for k in tiles.size():
			var on: bool = picked.has(k)
			var tc: Color = items[k].col
			var sb := UIKit.box(Color(tc, 0.14) if on else Color(UIKit.CARD_HI, 0.7), Color(tc, 0.95) if on else Color(1, 1, 1, 0.08), 20, 2 if on else 1)
			sb.set_content_margin_all(0)
			for st in ["normal", "hover", "pressed"]:
				(tiles[k] as Button).add_theme_stylebox_override(st, sb)
	for k in items.size():
		var it: Dictionary = items[k]
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 250 if tall else 196)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var tv := VBoxContainer.new()
		tv.set_anchors_preset(Control.PRESET_FULL_RECT)
		tv.offset_left = 8.0
		tv.offset_right = -8.0
		tv.offset_top = 10.0
		tv.offset_bottom = -10.0
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_theme_constant_override("separation", 6)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr := TextureRect.new()
		tr.texture = it.tex
		tr.custom_minimum_size = Vector2(0, 62)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(tr)
		var nl := UIKit.title(String(it.name), 15, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(nl)
		var tl := UIKit.label(String(it.text), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(tl)
		if String(it.get("tag", "")) != "":
			tv.add_child(UIKit.title(String(it.tag), 12, it.col, HORIZONTAL_ALIGNMENT_CENTER))
		b.add_child(tv)
		if bool(it.get("halo", false)):   # A LEGENDARY STANDS OUT: the halo of the campaign s evolution pick, gold into pink, swelling and fading
			var halo := Control.new()
			halo.set_anchors_preset(Control.PRESET_FULL_RECT)
			halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			halo.show_behind_parent = true
			halo.draw.connect(func():
				for q in 6:
					var grow := 3.0 + q * 3.0
					var hc: Color = Color(1.0, 0.82, 0.3).lerp(Color(1.0, 0.45, 0.75), q / 5.0)
					halo.draw_style_box(UIKit.box(Color(hc, 0.17 - 0.02 * q), Color(0, 0, 0, 0), 20.0 + grow, 0), Rect2(Vector2(-grow, -grow), halo.size + Vector2(grow, grow) * 2.0)))
			b.add_child(halo)
			b.move_child(halo, 0)
			var htw := halo.create_tween().set_loops()
			htw.tween_property(halo, "modulate:a", 0.4, 0.7).set_trans(Tween.TRANS_SINE)
			htw.tween_property(halo, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
		var idx: int = k
		var pick := func():
			if picks <= 1:
				picked[0] = idx
			elif not picked.has(idx):   # TAKE TWO: the two he tapped last
				picked.append(idx)
				while picked.size() > picks:
					picked.remove_at(0)
			paint.call()
		b.pressed.connect(func():
			Sfx.play("tap")
			pick.call())
		_sheet_pick.append(pick)
		tiles.append(b)
		row.add_child(b)
	paint.call()
	_sheet_take = func(): on_take.call(picked[0] if picks <= 1 else picked.duplicate())
	go.pressed.connect(_sheet_take)
	v.add_child(go)

# SUPPLY CACHE: two offers, take one
func _cache_sheet() -> void:
	var offers := Runs.cache_offers(run)
	var items: Array = []
	for id in offers:
		var def: Dictionary = Runs.CACHE[id]
		items.append({"tex": UIKit.ic(String(def.icon)), "name": String(def.name), "text": ("%s coins" % UIKit.num(Runs.cache_coins(run))) if String(id) == "coins" else String(def.text), "tag": "", "col": Color(1.0, 0.78, 0.27)})
	_choice_sheet("supply", items, "TAKE", func(i: int):
		d = Progress.read()
		var r := Runs.active(d)
		var paid := Runs.cache_coins(r) if not r.is_empty() and String(offers[i]) == "coins" else 0   # (read before the take moves him on)
		if not r.is_empty() and Runs.take_cache(d, r, String(offers[i])):
			d["run"] = r
			Progress.write(d)
		else:
			paid = 0
		_station_done("claim")
		if paid > 0:   # THE REWARDS FAMILY (final menu pass 2026-12-03): coins taken here fly up as every claim's do; they were paid without a sign
			Rewards.small(self, Vector2(size.x * 0.5, size.y * 0.78), {"coins": paid}))

# FIELD WORKS: three upgrades for the base, build one (it stays for the rest of the run)
func _works_sheet() -> void:
	var offers := Runs.works_offers(run)
	var items: Array = []
	for id in offers:
		var def: Dictionary = Runs.UPGRADES[id]
		items.append({"tex": UIKit.ic(String(def.icon)), "name": String(def.name), "text": String(def.text), "tag": "%d / %d" % [Runs.boost(run, String(id)) + 1, Runs.UPGRADE_MAX], "col": Color(0.55, 0.8, 1.0)})
	_choice_sheet("works", items, "BUILD", func(i: int):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty() and Runs.take_works(r, String(offers[i]) if i < offers.size() else ""):
			d["run"] = r
			Progress.write(d)
		_station_done("upgrade"))

# SIGNAL BEACON: three power cards, take one; it rides along like a card picked in a fight
func _card_sheet() -> void:
	if RouteCards.on(run):   # EXPEDITION CARDS: the beacon's free pick
		_rc_card_sheet()
		return
	var offers := Runs.card_offers(d, run)
	var have := Runs.card_levels(run)
	var shape := Shots.shape_of(Heroes.style_of(String(Heroes.stats(d).get("hero", "rook"))), String(GearData.WEAPON_CLASS.get(String(Heroes.stats(d).get("weapon", "")), "main")))
	var items: Array = []
	for id in offers:
		var cid := String(id)
		var lv := int(have.get(cid, 0))
		var def: Dictionary = Cards.def(cid)
		var tc: Color = Cards.TYPE_COLOR.get(Cards.type_of(cid), Color(1.0, 0.56, 0.78))
		items.append({"tex": _card_tex(cid), "name": String(def.name), "text": Cards.over_text(cid, shape) if Cards.overcharges(cid, lv) else Cards.pick_text(cid, lv, shape),
			"tag": "MAX" if lv + 1 >= int(def.max) else ("Lv.%d" % (lv + 1) if lv > 0 else ""), "col": tc})
	_choice_sheet("card", items, "TAKE", func(i: int):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty() and Runs.take_card(r, String(offers[i]) if i < offers.size() else ""):
			d["run"] = r
			Progress.write(d)
		_station_done("card"))

# ELITE PRIZE: after a won elite fight, three cards; the one taken is carried at two levels at once.
# It waits in the save (run.prize) until it is taken: the sheet cannot be closed any other way.
func _prize_sheet() -> void:
	if RouteCards.on(run):   # EXPEDITION CARDS: the pick a won fight pays
		_rc_prize_sheet()
		return
	var offers := Runs.prize_offers(d, run)
	if offers.is_empty():   # nothing left to offer (every card at its top): the prize is spent, he flies on
		d = Progress.read()
		var r0 := Runs.active(d)
		if not r0.is_empty():
			Runs.take_prize(d, r0, "")
			d["run"] = r0
			Progress.write(d)
			run = r0
		_busy = false
		return
	_busy = true
	var have := Runs.card_levels(run)
	var shape := Shots.shape_of(Heroes.style_of(String(Heroes.stats(d).get("hero", "rook"))), String(GearData.WEAPON_CLASS.get(String(Heroes.stats(d).get("weapon", "")), "main")))
	var items: Array = []
	for id in offers:
		var cid := String(id)
		var lv := int(have.get(cid, 0))
		var gain := Runs.prize_gain(run, cid)
		var def: Dictionary = Cards.def(cid)
		var tc: Color = Cards.TYPE_COLOR.get(Cards.type_of(cid), Color(1.0, 0.56, 0.78))
		var last := lv + gain - 1   # the text of the last level it brings
		items.append({"tex": _card_tex(cid), "name": String(def.name), "text": Cards.over_text(cid, shape) if Cards.overcharges(cid, last) else Cards.pick_text(cid, last, shape),
			"tag": ("MAX" if lv + gain >= int(def.max) else "Lv.%d" % (lv + gain)) + ("  +%d" % gain), "col": tc})
	_choice_sheet("prize", items, "TAKE", func(i: int):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty():
			Runs.take_prize(d, r, String(offers[i]) if i < offers.size() else "")
			d["run"] = r
			Progress.write(d)
		_station_done("card"))

# ------------------------------------------------------------------ EXPEDITION CARDS (RouteCards, 2026-11-27)
# The pick a won fight pays, the beacon's free pick, and the list of what he carries. A tile wears the
# colour of its tier (rim, tier word); a legendary has the campaign evolution pick's halo.
const PRIZE_HEAD := {
	"fight": {"name": "Take a card", "icon": "st_xp"},
	"card":  {"name": "A card to start with", "icon": "st_xp"},
	"elite": {"name": "Elite prize  ·  take two", "icon": "ic_elite"},
	"boss":  {"name": "Stage prize", "icon": "ic_trial"},
	"champ": {"name": "Champion prize", "icon": "ic_elite"},
	"rage":  {"name": "Enraged pack prize", "icon": "ic_elite"},
}
func _rc_items(offers: Array) -> Array:
	var hero := _hero_id()
	var have := RouteCards.held(run)
	var items: Array = []
	for id in offers:
		var cid := String(id)
		var tier := RouteCards.tier_of(cid)
		items.append({"tex": _rc_tex(cid), "name": RouteCards.name_of(cid, hero), "text": RouteCards.text_of(cid, hero),
			"tag": String(RouteCards.TIER_NAME[tier]).to_upper() + ("  ·  x%d" % (int(have.get(cid, 0)) + 1) if int(have.get(cid, 0)) > 0 else ""),
			"col": RouteCards.tier_color(tier), "halo": tier == "legendary"})
	return items

func _best_tier_col(offers: Array) -> Color:
	var best := 0
	for id in offers:
		best = maxi(best, RouteCards.TIERS.find(RouteCards.tier_of(String(id))))
	return RouteCards.tier_color(String(RouteCards.TIERS[best]))

func _rc_prize_sheet() -> void:
	var offers := Runs.prize_offers(d, run)
	if offers.is_empty():   # the deck has nothing left to give: the prize is spent, he flies on
		d = Progress.read()
		var r0 := Runs.active(d)
		if not r0.is_empty():
			Runs.take_prizes(d, r0, [])
			d["run"] = r0
			Progress.write(d)
			run = r0
		_busy = false
		return
	_busy = true
	var picks := Runs.prize_picks(d, run)
	var head: Dictionary = PRIZE_HEAD.get(String(run.get("prize_k", "fight")), PRIZE_HEAD["fight"]).duplicate()
	if picks < 2:
		head["name"] = String(head.name).replace("  ·  take two", "")
	head["col"] = _best_tier_col(offers)
	_choice_sheet("prize", _rc_items(offers), "TAKE" if picks < 2 else "TAKE BOTH", func(sel):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty():
			var ids: Array = []
			for i in (sel if sel is Array else [sel]):
				if int(i) < offers.size():
					ids.append(String(offers[int(i)]))
			Runs.take_prizes(d, r, ids)
			d["run"] = r
			Progress.write(d)
		_station_done("card"), picks, head)

func _rc_card_sheet() -> void:
	var offers := Runs.card_offers(d, run)
	var head: Dictionary = Runs.KINDS["card"].duplicate()
	_choice_sheet("card", _rc_items(offers), "TAKE", func(i: int):
		d = Progress.read()
		var r := Runs.active(d)
		if not r.is_empty() and Runs.take_card(r, String(offers[i]) if i < offers.size() else ""):
			d["run"] = r
			Progress.write(d)
		_station_done("card"), 1, head)

# THE BUILD: every card he carries (name in its tier's colour, the tier, its one line, how many), best tier first
func _list_sheet() -> void:
	_busy = true
	var v := _sheet("list", {"name": "Your cards", "icon": "st_xp", "col": UIKit.CYAN})
	var hero := _hero_id()
	var sc := KineticScroll.new()
	var rows := RouteCards.list(run)
	sc.custom_minimum_size = Vector2(0, minf(rows.size() * 58.0, 440.0))
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	sc.set_content(list)
	for e in rows:
		var cid := String(e.id)
		var tc := RouteCards.tier_color(String(e.tier))
		var row := PanelContainer.new()
		var sb := UIKit.box(Color(UIKit.CARD_HI, 0.7), Color(tc, 0.8), 14, 1)
		sb.content_margin_left = 10
		sb.content_margin_right = 12
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		row.add_theme_stylebox_override("panel", sb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var tr := TextureRect.new()
		tr.texture = _rc_tex(cid)
		tr.custom_minimum_size = Vector2(38, 38)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(tr)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 0)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		top.add_child(UIKit.title(RouteCards.name_of(cid, hero), 14, tc))
		top.add_child(UIKit.label(String(RouteCards.TIER_NAME[String(e.tier)]), 11, Color(tc, 0.75)))
		tv.add_child(top)
		var tl := UIKit.label(RouteCards.text_of(cid, hero), 12, UIKit.SOFT)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(tl)
		h.add_child(tv)
		var cnt := UIKit.title("x%d" % int(e.n), 15, UIKit.GOLD if int(e.n) > 1 else Color(1, 1, 1, 0.35))
		cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(cnt)
		list.add_child(row)
	var close := UIKit.ghost_button("Close", 15)
	close.custom_minimum_size = Vector2(0, 46)
	_sheet_take = func():
		_close_sheet()
		_busy = false
	close.pressed.connect(_sheet_take)
	v.add_child(close)

func _dbg_list() -> void:
	_list_sheet()

# ------------------------------------------------------------------ the attempt is over
# Beaten: the prize, and when the next one opens. Failed (out of lives, out of time, abandoned): what
# the stages cleared pay, and how long the expedition is locked before it comes back re-rolled.
func _build_over() -> void:
	var col := _frame()
	_top_bar(col, "EXPEDITION")
	var won: bool = bool(run.get("won", false))
	var n := int(run.get("exp", 1))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 40)
	col.add_child(sp)
	var p := UIKit.panel(24)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	var head_sp := Control.new()
	head_sp.custom_minimum_size = Vector2(0, 2)
	v.add_child(head_sp)
	v.add_child(UIKit.title("EXPEDITION BEATEN" if won else "ATTEMPT OVER", 26, UIKit.GOLD if won else UIKit.T_WARN, HORIZONTAL_ALIGNMENT_CENTER))
	var nm := UIKit.label(Runs.exp_title(n), 15, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(nm)
	if not won:
		var why := "Out of time" if bool(run.get("timeout", false)) else ("Out of lives" if Runs.lives_left(run) <= 0 else "Abandoned")
		v.add_child(UIKit.title(why, 15, Color(1.0, 0.72, 0.5), HORIZONTAL_ALIGNMENT_CENTER))
	# the stages as pips: the ones he cleared lit
	var stages := int(run.get("stages", 1))
	var cleared := int(run.get("stages_done", 0))
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(0, 34)
	pips.draw.connect(func():
		var gap := 44.0
		var x0 := (pips.size.x - gap * (stages - 1)) * 0.5
		for i in stages:
			var c := Vector2(x0 + gap * i, 17.0)
			if i < stages - 1:
				pips.draw_line(c + Vector2(12, 0), c + Vector2(gap - 12, 0), Color(UIKit.CYAN, 0.6) if i < cleared - 1 else Color(1, 1, 1, 0.14), 2.0)
			if i < cleared:
				pips.draw_circle(c, 9.0, UIKit.GOLD if won else UIKit.CYAN)
			else:
				pips.draw_arc(c, 8.0, 0.0, TAU, 24, Color(1.0, 0.4, 0.45, 0.8) if i == stages - 1 else Color(1, 1, 1, 0.3), 1.6, true))
	v.add_child(pips)
	v.add_child(UIKit.label(("%d of %d stages cleared" % [cleared, stages]) if cleared > 0 else "No stage cleared", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var reward := Runs.reward(run)
	if not reward.is_empty():
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		for k in reward:
			row.add_child(_chip(_reward_icon(String(k)), UIKit.num(int(reward[k])), UIKit.GOLD))
		v.add_child(row)
	var after := UIKit.label(Runs.next_text(d, run), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)   # the real wait, from when it ended
	v.add_child(after)
	var cb := UIKit.gold_button("COLLECT" if not reward.is_empty() else "CLOSE", 20)
	cb.name = "Collect"   # (_dbg_collect)
	cb.custom_minimum_size = Vector2(0, 56)
	cb.pressed.connect(func():
		d = Progress.read()
		var got := Runs.collect(d)
		Progress.write(d)
		_show_state()   # the ladder comes up under the card
		if not Rewards.items(got).is_empty():   # THE REWARDS FAMILY (sweep 2026-12-02): the prize as one card of tiles, as every prize in the game
			Rewards.card(self, "Expedition prize" if won else "Stages cleared", got, {"save": d, "sub": Runs.exp_title(n)}))
	v.add_child(cb)
	col.add_child(p)
	UIKit.pop_in(p)

# ------------------------------------------------------------------ hooks for the checks and captures
# (tools/dev/modes_check.gd, tools/dev/capture.gd CAP_CALL; capture passes strings)
func _dbg_pick(i) -> void:   # on the sheet on show: pick offer i and take it
	if int(i) >= 0 and int(i) < _sheet_pick.size():
		_sheet_pick[int(i)].call()
	if _sheet_take.is_valid():
		_sheet_take.call()

func _dbg_collect() -> void:   # the attempt-over screen's gold button, as a tap (captures: the prize card)
	var b := find_child("Collect", true, false) as Button
	if b != null:
		b.pressed.emit()

func _dbg_fly(i) -> void:   # tap linked platform number i (as the links list has them)
	var ln := Runs.links(run)
	if int(i) < ln.size():
		_tap(int(run.get("step", 0)) + 1, int(ln[int(i)]))

func _dbg_fly_kind(kind) -> void:
	var i := Runs.link_of_kind(run, String(kind))
	if i >= 0:
		_tap(int(run.get("step", 0)) + 1, i)

func _dbg_say(r, i) -> void:
	_say(int(r), int(i))

# for the captures: make one platform of the board on show a Champion ("champ") or an Enraged pack ("rage");
# the first fight platform found from row 3 down to row 2 (the page's copy of the run only: nothing is saved)
func _dbg_mark(what) -> void:
	var m: Array = Runs.rows(run)
	for r in [3, 2, 4]:
		if r >= m.size() - 1:
			continue
		for i in m[r].size():
			if String(m[r][i].get("k", "")) == "fight" and not bool(m[r][i].get("rage", false)):
				if String(what) == "champ":
					m[r][i]["k"] = "champ"
				else:
					m[r][i]["rage"] = true
				_foe_cache.clear()
				_say(r, i)
				return

func _dbg_sheet(kind) -> void:   # a station sheet as it would open (nothing is written until it is taken)
	run["node"] = String(kind)
	match String(kind):
		"rest": _rest_sheet()
		"supply": _cache_sheet()
		"works": _works_sheet()
		"card": _card_sheet()

func _dbg_hop(k) -> void:   # tap stepping stone k of the gap he is in
	_tap_stone(int(run.get("step", 0)), int(k))

func _dbg_retreat() -> void:
	_retreat()

func _dbg_prize() -> void:   # the prize sheet as it opens after a won elite (the save must hold run.prize)
	_prize_sheet()

func _dbg_cache() -> void:
	_dbg_sheet("supply")

func _dbg_works() -> void:
	_dbg_sheet("works")

func _dbg_scroll(px) -> void:
	if _scroll != null:
		_scroll.scroll_to(float(px), false)

func _dbg_station(kind) -> void:   # use a station a lane leads to, as a tap and its gold button would
	_take(String(kind))
	_dbg_pick(0)

# ================================================================== THE LANDED MAP (Expedition 1, 2026-12-04)
# Rudy: "you LAND on the planet". Luna's painted surface of the planet (exp_land.gd) in place of the floating
# board: the stops stand on its clearings as her LANDMARKS (a bug nest = a fight, the red fortress = an elite, a
# champion or an enraged pack, the crash site = a supply cache, the drop pad where he lands, the boss at the
# gate). The next stops breathe; a tap shows what one is and a gold GO; he travels the trail to it, then it opens
# as on the board. TRAILS (2026-12-05, REVIEW-exp1-trails.md): her ground has no path painted in any more; every
# LINK of the run's map gets its own trail (her strip laid along a curve, tinted by the stop it leads into: gold
# a calm fight, green a station, dark with red edges a danger), her trees, bushes, rocks and ruins are scattered
# beside and between them, the ways he can no longer take fade, and the open ones carry travelling lights. The run's rules do not change: the hops over the board's stepping stones are written
# as he arrives (Runs.route_to, the shortest way, never into a dead end), so the stones, their dead ends and the
# retreats are not shown here. Drawn only when something moves: the pulse is an ambient loop that parks.
const LAND_TOP := 96.0          # sky above her picture (its own top edge, stretched): the gate clears the top strip
const LAND_ZOOM := 1.6          # her picture is drawn this many page widths wide: its middle shows, the path fits
const LAND_SHADE_H := 150.0     # the soft shade behind the top strip
const LAND_LM_W := 112.0        # a landmark's width on the nearest clearing (smaller up the path: her perspective)
const LAND_EDGE := 8.0
const LAND_TAP_R := 46.0        # a stop answers a tap at least this far from its middle (a finger)
const LAND_TRAVEL_S := 0.85     # he travels to a stop in this
const LAND_DIVE_S := 1.2        # the landing dive
const LAND_DIVE_ZOOM := 2.6     # how close the map starts in the dive

func _ld_w0() -> float:
	if _map != null and is_instance_valid(_map) and _map.size.x > 0.0:
		return _map.size.x
	return size.x if size.x > 0.0 else get_viewport_rect().size.x

func _ld_sc() -> float:
	return maxf(_ld_w0(), 320.0) * LAND_ZOOM / _ld.pic.x

# a point of her picture (pixels) on the map
func _ld_px(c: Vector2) -> Vector2:
	var sc := _ld_sc()
	return Vector2(c.x * sc - (_ld.pic.x * sc - _ld_w0()) * 0.5, LAND_TOP + c.y * sc)

func _ld_n(r: int) -> int:
	var m := Runs.rows(run)
	return maxi(m[clampi(r, 0, m.size() - 1)].size(), 1) if not m.is_empty() else 1

# a landmark's width at stop i of row r: smaller up the map (her perspective), a little smaller in a full row
func _ld_lw(r: int, i: int = 0) -> float:
	var n := _ld_n(r) if r < Runs.STEPS else 1
	return LAND_LM_W * minf(_ld.depth(_ld.stop(r, i).y), 1.0) * (0.86 if n >= 4 else (0.92 if n == 3 else 1.0))

# stop i of n in row r: where this run's layout stands it (ExpLand.lay_out), kept on the page
func _ld_row_pos(r: int, i: int, _n: int) -> Vector2:
	var c := _ld_px(_ld.stop(r, i))
	var half := _ld_lw(r, i) * 0.46
	return Vector2(clampf(c.x, LAND_EDGE + half, maxf(_ld_w0() - LAND_EDGE - half, LAND_EDGE + half)), c.y)

# where he stands at a stop: in front of its landmark (below it), so he never covers the stop beside it
func _ld_stand_at(r: int, i: int) -> Vector2:
	var lw := _ld_lw(r, i) * (1.5 if r >= Runs.STEPS else 1.0)
	return _ppos(r, i) + Vector2(lw * 0.06, lw * 0.3)

# the bottom of the top strip, on the page
func _ld_head() -> float:
	if _carry != null and is_instance_valid(_carry):
		return _carry.get_global_rect().end.y - global_position.y
	return 120.0

# the stops he may go to now: [row, index, by slipstream]
func _ld_choices() -> Array:
	var out: Array = []
	if _busy or _landing or not bool(run.get("alive", true)) or Runs.prize_due(run) or run.has("to"):
		return out
	var step := int(run.get("step", 0))
	if step >= Runs.STEPS:
		return out
	var stone := Runs.on_stone(run) >= 0   # (left on a stone, by a crash or an old save: its stops are beside him, no hops needed)
	for j in Runs.links(run):
		if stone or not Runs.route_to(run, int(j)).is_empty():
			out.append([step + 1, int(j), false])
	var s := Runs.slip_of(run, step)
	if not s.is_empty() and Runs.on_stone(run) < 0:
		var g := Runs.gap(run, step)
		var ins: Array = g.i[int(s.k)]
		if Runs._has(ins, int(run.get("at", 0))):
			out.append([step + 2, int(s.to), true])   # the board's slipstream: a launcher two rows on
	return out

# the way from one stop to another: along the trail of that link (a stop two rows on, by slipstream, or from a
# stone: a curve of the same kind), from a to b (default: the stops' middles)
func _ld_route(r0: int, i0: int, r1: int, i1: int, a: Vector2 = Vector2.INF, b: Vector2 = Vector2.INF) -> PackedVector2Array:
	var pa := _ppos(r0, i0)
	var pb := _ppos(r1, i1)
	var line := PackedVector2Array()
	var w := _ld.way(r0, i0, i1) if r1 == r0 + 1 else PackedVector2Array()
	if w.size() > 1:
		for p in w:
			line.append(_ld_px(p))
		line[0] = pa   # (a stop kept on the page by its edge: the trail still starts and ends at its middle)
		line[line.size() - 1] = pb
	else:
		line = ExpLand.curve(pa, pb, 0.0)
	var oa := (a - pa) if a != Vector2.INF else Vector2.ZERO
	var ob := (b - pb) if b != Vector2.INF else Vector2.ZERO
	if oa != Vector2.ZERO or ob != Vector2.ZERO:   # (from where he stands to where he will stand: the trail, eased over)
		var n := line.size()
		for k in n:
			var t := float(k) / float(maxi(n - 1, 1))
			line[k] += oa * (1.0 - t) + ob * t
	return line

func _ld_dots(line: PackedVector2Array, col: Color, rad: float, gap: float) -> void:
	var next := gap * 0.5
	var done_d := 0.0
	for k in line.size() - 1:
		var a: Vector2 = line[k]
		var b: Vector2 = line[k + 1]
		var seg := a.distance_to(b)
		while next <= done_d + seg:
			var q := a.lerp(b, (next - done_d) / maxf(seg, 0.001))
			_map.draw_circle(q, rad + 1.4, Color(0.06, 0.1, 0.08, col.a * 0.3))
			_map.draw_circle(q, rad, col)
			next += gap
		done_d += seg

func _ld_process(delta: float) -> void:
	if _landing:
		var e := clampf(_land_u, 0.0, 1.0)
		_map.pivot_offset = _ppos(0, 0)
		_map.scale = Vector2.ONE * lerpf(LAND_DIVE_ZOOM, 1.0, e)
		_hero_pos = _home_pos() + Vector2(0, -170.0 * (1.0 - smoothstep(0.55, 1.0, e)))
		if _ld_veil != null and is_instance_valid(_ld_veil):
			_ld_veil.queue_redraw()
	elif _flying and _rv_path.size() > 1:
		var at := ExpLand.along(_rv_path, _rv_u)
		if absf(at.x - _hero_pos.x) > 0.4:
			_rv_face = signf(at.x - _hero_pos.x)
		_hero_pos = at
		_trail.append([_hero_pos + Vector2(0, HERO_R * 0.6), _t])
	for k in range(_trail.size() - 1, -1, -1):
		if _t - float(_trail[k][1]) > 0.45:
			_trail.remove_at(k)
	var live := _landing or _flying or _amb_on or _ld_dirty or _t - _ping_t < 0.6 or _t - _tick_t < 0.5 or not _trail.is_empty()
	if not live:
		return   # nothing moves: nothing is drawn (Motion parks the screen)
	_mist_t += delta   # the mist drifts only while the map is drawn: after a rest it goes on from where it stopped (it jumped by 6 px a second rested)
	_ld_dirty = false
	_map.queue_redraw()
	_rig_step(delta)

# THE TRAILS AND THE FILLER ON THE PAGE (2026-12-05): her trail strip laid along each link as a strip of quads
# (its ends match, so it repeats along the way; the UVs restart at every repeat, no texture wrap needed), the
# ends fading into the stops' clearings. Made once a layout and page width; drawn as meshes every frame.
const LAND_TRAIL_HALF := 15.0   # half a trail's width on the page (with its grass fringe), at a 480 px page
const LAND_TRAIL_STEP := 7.0    # a quad this long along the way
const LAND_EDGE_K := 1.45       # the coloured edge under a trail: this much wider than it
const WAY_TINT := {   # what kind of way it is, by the stop it leads INTO (ExpLand.way_kind): the same on every planet
	"gold": Color(1.0, 0.9, 0.62),     # a calm fight: warm, sunlit
	"green": Color(0.72, 1.0, 0.66),   # a station (supply, healing, field works, signal): mossy, with a glint
	"dark": Color(0.5, 0.41, 0.4),     # elite, champion, enraged, the boss: dark (drawn with the KIT's accent, ExpLand.dark_tint / dark_edge)
}
const WAY_EDGE := {   # ... and the light along its edges (her strip again, wider, under it)
	"gold": Color(1.0, 0.78, 0.25, 0.55),
	"green": Color(0.3, 0.95, 0.45, 0.55),
	"dark": Color(0.86, 0.12, 0.06, 0.6),   # (Expedition 1's red edge; each kit its own)
}

func _ld_cached() -> Dictionary:
	if _ld.sd != int(run.get("seed", 1)):   # (a new stage's board: a new layout)
		_ld.lay_out(Runs.rows(run), int(run.get("seed", 1)))
	var k := "%s@%.2f" % [_ld.key, _ld_sc() * 1000.0 + _ld_w0()]
	if k == _ld_cache_k:
		return _ld_cache
	_ld_cache_k = k
	_ld_cache = {"ways": [], "fill": []}
	var m := Runs.rows(run)
	var hw := LAND_TRAIL_HALF * _ld_sc() / 0.75
	for r in m.size() - 1:
		for i in m[r].size():
			for j in m[r][i].get("to", []):
				var line := _ld_route(r, i, r + 1, int(j))
				var wk := ExpLand.way_kind(Runs.kind_at(run, r + 1, int(j)), Runs.rage_at(run, r + 1, int(j)))
				var halo: ArrayMesh = _ld_strip(line, hw * LAND_EDGE_K)
				_ld_cache.ways.append([r, i, int(j), line, _ld_strip(line, hw), halo, wk])
	var sc := _ld_sc()
	for f in _ld.filler:
		var t: Texture2D = _ld.fills.get(String(f[0]))
		if t == null:
			continue
		var foot := _ld_px(f[1])
		var w := float(f[2]) * sc
		var h := w * float(t.get_height()) / float(t.get_width())
		_ld_cache.fill.append([foot.y, t, Rect2(foot.x - w * 0.5, foot.y - h * 0.94, w, h), bool(f[3])])
	return _ld_cache

# her trail strip along a line: quads LAND_TRAIL_STEP long, the strip's picture once every repeat length
func _ld_strip(line: PackedVector2Array, hw: float) -> ArrayMesh:
	var total := ExpLand._len(line)
	if total < 2.0 or _ld.trail == null:
		return null
	var rep := hw * 2.0 * float(_ld.trail.get_width()) / float(_ld.trail.get_height())   # one picture's length along the way
	var per := maxi(ceili(rep / LAND_TRAIL_STEP), 4)
	var ds := rep / per
	var vs := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var fade := hw * 0.9
	var k := 0
	var seg := 0
	var seg_s := 0.0   # the length walked before line[seg]
	var prev_ok := false
	while true:
		var s := minf(k * ds, total)
		while seg < line.size() - 2 and seg_s + line[seg].distance_to(line[seg + 1]) < s:
			seg_s += line[seg].distance_to(line[seg + 1])
			seg += 1
		var sl := line[seg].distance_to(line[seg + 1])
		var p := line[seg].lerp(line[seg + 1], clampf((s - seg_s) / maxf(sl, 0.001), 0.0, 1.0))
		var tg := (line[seg + 1] - line[seg]).normalized()
		var nrm := Vector2(-tg.y, tg.x)
		var a := smoothstep(0.0, fade, s) * smoothstep(0.0, fade, total - s)
		if k > 0 and k % per == 0 and s < total:   # the end of one picture: close it at u = 1, open the next at u = 0 on the same spot
			_ld_pair(vs, uvs, cols, p, nrm, hw, 1.0, a)
			if prev_ok:
				_ld_quad(idx, vs.size() - 4)
			prev_ok = false
		var u := float(k % per) / per
		if s >= total and k > 0:   # (the last pair, short of a whole step: where it really is along the picture)
			u = fposmod(total, rep) / rep
			if u < 0.0001:
				u = 1.0
		_ld_pair(vs, uvs, cols, p, nrm, hw, u, a)
		if prev_ok:
			_ld_quad(idx, vs.size() - 4)
		prev_ok = true
		if s >= total:
			break
		k += 1
	if idx.is_empty():
		return null
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh

static func _ld_pair(vs: PackedVector2Array, uvs: PackedVector2Array, cols: PackedColorArray, p: Vector2, nrm: Vector2, hw: float, u: float, a: float) -> void:
	vs.append(p + nrm * hw)
	vs.append(p - nrm * hw)
	uvs.append(Vector2(u, 0.0))
	uvs.append(Vector2(u, 1.0))
	cols.append(Color(1, 1, 1, a))
	cols.append(Color(1, 1, 1, a))

static func _ld_quad(idx: PackedInt32Array, b: int) -> void:   # two triangles between the pairs at b and b + 2
	idx.append_array(PackedInt32Array([b, b + 1, b + 2, b + 1, b + 3, b + 2]))

# the stops he can still reach from where he stands ("r:i"), along the links (and a slipstream he may take)
func _ld_reach(st: Array, choices: Array) -> Dictionary:
	var m := Runs.rows(run)
	var out := {}
	var todo: Array = []
	for c in choices:
		todo.append(Vector2i(int(c[0]), int(c[1])))
	var r0 := int(st[0])
	if r0 < m.size() - 1 and Runs.on_stone(run) < 0:
		for j in m[r0][clampi(int(st[1]), 0, m[r0].size() - 1)].get("to", []):
			todo.append(Vector2i(r0 + 1, int(j)))
	while not todo.is_empty():
		var v: Vector2i = todo.pop_back()
		var key := "%d:%d" % [v.x, v.y]
		if out.has(key) or v.x >= m.size() or v.y >= m[v.x].size():
			continue
		out[key] = true
		for j in m[v.x][v.y].get("to", []):
			todo.append(Vector2i(v.x + 1, int(j)))
	return out

func _ld_on_path(r: int, i: int, st: Array, path: Array, step: int) -> bool:
	return (r == int(st[0]) and i == int(st[1])) or (r <= step and r < path.size() and int(path[r]) == i)

func _ld_draw() -> void:
	var sc := _ld_sc()
	var pw := _ld.pic.x * sc
	var x0 := -(pw - _ld_w0()) * 0.5
	_map.draw_texture_rect_region(_ld.ground, Rect2(x0, 0.0, pw, LAND_TOP + 2.0), Rect2(0, 0, _ld.pic.x, 3))   # the sky above her picture
	_map.draw_texture_rect(_ld.ground, Rect2(x0, LAND_TOP, pw, _ld.pic.y * sc), false)
	var cache := _ld_cached()
	var m := Runs.rows(run)
	var step := int(run.get("step", 0))
	var st := _stand()
	var path: Array = run.get("path", [0])
	var choices := _ld_choices()
	var open := {}
	for c in choices:
		open["%d:%d" % [int(c[0]), int(c[1])]] = c
	var reach := _ld_reach(st, choices)
	var breathe := 0.5 + 0.5 * sin(_t * 2.6)
	# THE TRAILS: the ways he can no longer take first (faded), then the ones ahead, the open ones on top
	var order: Array = [[], [], []]
	for w in cache.ways:
		var r := int(w[0])
		var i := int(w[1])
		var j := int(w[2])
		var here_i := r == int(st[0]) and i == int(st[1])
		var taken := _ld_on_path(r, i, st, path, step) and _ld_on_path(r + 1, j, st, path, step) and r + 1 <= int(st[0])
		var is_open := here_i and open.has("%d:%d" % [r + 1, j])
		var live := (here_i or reach.has("%d:%d" % [r, i])) and reach.has("%d:%d" % [r + 1, j])
		var state := "taken" if taken else ("open" if is_open else ("live" if live else "dead"))
		order[2 if is_open else (1 if taken or live else 0)].append([w, state])
	for layer in order:
		for e in layer:
			_ld_draw_way(e[0], String(e[1]))
	# the slipstream (two stops on): a cyan dotted way, as on the board
	for c in choices:
		if bool(c[2]):
			_ld_dots(_ld_route(int(st[0]), int(st[1]), int(c[0]), int(c[1])), Color(0.7, 0.95, 1.0, 0.6 + 0.35 * breathe), 3.0, 13.0)
	# a small clearing under every stop: the trails arrive into it
	for r in m.size():
		for i in m[r].size():
			var p := _ppos(r, i)
			var lw := _ld_lw(r, i) * (1.5 if r >= Runs.STEPS else 1.0)
			var gone := r <= step and not _ld_on_path(r, i, st, path, step)
			_map.draw_set_transform(p + Vector2(0, lw * 0.12), 0.0, Vector2(1.0, 0.5))
			Backdrop.soft_glow(_map, Vector2.ZERO, lw * 0.78, Color(_ld.clearing, 0.55 if gone else 0.92))
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# footsteps on the trails he has taken
	var seen: Array = []
	for r in range(mini(step + 1, path.size())):
		if int(path[r]) >= 0:
			seen.append([r, int(path[r])])
	if int(st[0]) > step:
		seen.append([int(st[0]), int(st[1])])
	for k in seen.size() - 1:
		_ld_dots(_ld_route(int(seen[k][0]), int(seen[k][1]), int(seen[k + 1][0]), int(seen[k + 1][1])), Color(1.0, 0.98, 0.9, 0.8), 2.2, 15.0)
	# THE STOPS AND THE FILLER, the far ones first (a tree below a stop stands in front of it)
	var stops: Array = []
	for r in range(m.size() - 1, -1, -1):
		for i in m[r].size():
			stops.append([_ppos(r, i).y, r, i])
	stops.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var fill: Array = cache.fill
	var fk := 0
	for s in stops:
		while fk < fill.size() and float(fill[fk][0]) < float(s[0]) + 6.0:
			_ld_draw_fill(fill[fk])
			fk += 1
		var r := int(s[1])
		var i := int(s[2])
		var key := "%d:%d" % [r, i]
		var state := "far"
		if r == int(st[0]) and i == int(st[1]):
			state = "here"
		elif r <= step:
			state = "done" if r < path.size() and int(path[r]) == i else "gone"
		elif open.has(key):
			state = "open"
		elif not reach.has(key):
			state = "shut"   # he can no longer get there from where he stands
		_ld_draw_stop(_ppos(r, i), r, i, String(m[r][i].get("k", "fight")), state, Runs.rage_at(run, r, i), open.has(key) and bool(open[key][2]))
	while fk < fill.size():
		_ld_draw_fill(fill[fk])
		fk += 1
	# her mist drifts over the land (when painted)
	if _ld.mist != null:
		var mw := pw
		var mh := mw * float(_ld.mist.get_height()) / float(_ld.mist.get_width())
		var dx := fmod(_mist_t * 6.0, mw)   # (the time drawn, not the clock: it picks up where it rested)
		var y := LAND_TOP
		while y < _map_h():
			for k in 2:
				_map.draw_texture_rect(_ld.mist, Rect2(x0 + dx - mw * k, y, mw, mh), false, Color(1, 1, 1, 0.3))
			y += mh
	# a ring of light where he arrived
	var pa := _t - _ping_t
	if pa >= 0.0 and pa < 0.6:
		_map.draw_set_transform(_ping_at - Vector2(0, HERO_UP), 0.0, Vector2(1.0, 0.45))
		_map.draw_arc(Vector2.ZERO, 26.0 + pa * 110.0, 0.0, TAU, 48, Color(1.0, 0.95, 0.75, 0.8 * (1.0 - pa / 0.6)), 3.0, true)
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ld.rover == null:
		_draw_hero()   # the hero himself flies the way (her rover is not painted)
		return
	# HE TRAVELS IN HER ROVER (or her landing pod): the brightest thing on the map, a shadow under it, a light rim
	var rw := 62.0
	var rh := rw * float(_ld.rover.get_height()) / float(_ld.rover.get_width())
	var bob := 0.0 if _flying else sin(_t * 2.1) * 0.8
	var rp := _hero_pos + Vector2(0, bob)
	_map.draw_set_transform(_hero_pos + Vector2(0, 4.0), 0.0, Vector2(1.0, 0.36))
	_map.draw_circle(Vector2.ZERO, rw * 0.44, Color(0.02, 0.05, 0.04, 0.36))
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Backdrop.soft_glow(_map, rp + Vector2(0, -rh * 0.42), rw * 0.72, Color(1.0, 0.98, 0.88, 0.5))
	_map.draw_set_transform(rp, 0.0, Vector2(_rv_face, 1.0))
	var rr := Rect2(-rw * 0.5, -rh * 0.9, rw, rh)
	for q in 8:   # the rim: her picture lit to white, a hair larger all round
		var off := Vector2.from_angle(q * TAU / 8.0) * 2.2
		_map.draw_texture_rect(_ld.rover, Rect2(rr.position + off, rr.size), false, Color(8, 8, 8, 0.9))
	_map.draw_texture_rect(_ld.rover, rr, false, Color(1.08, 1.08, 1.08))
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# one trail: her strip tinted by the kind of stop it leads into; faded when he can no longer take it
func _ld_draw_way(w: Array, state: String) -> void:
	var wk := String(w[6])
	var tint: Color = _ld.dark_tint if wk == "dark" else WAY_TINT.get(wk, WAY_TINT["gold"])   # (the dark way: the kit's elite accent)
	var a := 1.0
	match state:
		"live": a = 0.9
		"dead":
			a = 0.42
			tint = tint.lerp(Color(0.86, 0.87, 0.88), 0.55)
	var halo: ArrayMesh = w[5]
	if halo != null:   # its kind as a light along its edges (red for a dark way)
		var ec: Color = _ld.dark_edge if wk == "dark" else WAY_EDGE.get(wk, WAY_EDGE["gold"])
		_map.draw_mesh(halo, _ld.trail, Transform2D.IDENTITY, Color(ec, ec.a * a * (0.3 if state == "dead" else 1.0)))
	var mesh: ArrayMesh = w[4]
	if mesh != null:
		_map.draw_mesh(mesh, _ld.trail, Transform2D.IDENTITY, Color(tint, a))
	var line: PackedVector2Array = w[3]
	if wk == "green" and state != "dead":   # a supply way glints now and then
		for q in 3:
			var g := 0.5 + 0.5 * sin(_t * 2.2 + q * 2.1 + line[0].x * 0.03)
			var gp := ExpLand.along(line, 0.25 + 0.25 * q)
			Backdrop.soft_glow(_map, gp, 9.0, Color(0.85, 1.0, 0.8, 0.55 * g * a))
			_map.draw_circle(gp, 1.6, Color(1, 1, 0.95, 0.85 * g * a))
	if state == "open":   # the ways he may take now: soft lights travel along them towards the stop
		for q in 3:
			var u := fmod(_t * 0.42 + q / 3.0, 1.0)
			var gp := ExpLand.along(line, u)
			var f := sin(u * PI)
			Backdrop.soft_glow(_map, gp, 12.0, Color(1.0, 0.96, 0.78, 0.8 * f))
			_map.draw_circle(gp, 2.6, Color(1.0, 1.0, 0.94, 0.95 * f))

func _ld_draw_fill(f: Array) -> void:
	var rc: Rect2 = f[2]
	if bool(f[3]):   # (flipped: her pieces face either way)
		_map.draw_set_transform(Vector2(rc.position.x + rc.size.x, 0.0), 0.0, Vector2(-1.0, 1.0))
		_map.draw_texture_rect(f[1], Rect2(Vector2(0.0, rc.position.y), rc.size), false, Color(0.97, 0.97, 0.97))
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_map.draw_texture_rect(f[1], rc, false, Color(0.97, 0.97, 0.97))

func _ld_draw_stop(p: Vector2, r: int, i: int, kind: String, state: String, rage: bool, slip: bool) -> void:
	var lk := "rage" if kind == "fight" and rage else kind
	var boss := kind == "boss"
	var col: Color = RED_GLOW if lk == "rage" else (_ld.boss_col if boss else Runs.KINDS.get(kind, Runs.KINDS["fight"]).col)   # (the gate: the kit's own light)
	var lw := _ld_lw(r, i) * (1.5 if boss else (1.12 if kind == "champ" else 1.0))
	var tx := _ld.landmark(lk)
	var breathe := 0.5 + 0.5 * sin(_t * 2.8 + p.x * 0.02)
	var mod := Color(0.92, 0.92, 0.92)   # (a touch under full: the rover is the brightest thing on the map)
	var s := 1.0
	match state:
		"open":
			s = 1.0 + 0.05 * breathe
			mod = Color(0.97, 0.97, 0.97)
		"here", "done": mod = Color(0.95, 0.95, 0.95)
		"far": mod = Color(0.88, 0.9, 0.93, 0.95)
		"shut": mod = Color(0.62, 0.64, 0.68, 0.62)
		"gone": mod = Color(0.6, 0.62, 0.66, 0.45)
	# danger is lit red from below and reads from far: the boss, a champion, an enraged pack (the boss's gate in the
	# kit's own light: ExpLand.boss_glow, a cold violet-white on Expedition 3; its alpha is the gate light's strength,
	# 1 = the old red's, less for a pale light that would otherwise wash the gate out in milky fog)
	var gk: float = _ld.boss_glow.a if boss else 1.0
	if (boss or kind == "champ" or lk == "rage") and state != "gone" and state != "done" and state != "shut":
		Backdrop.soft_glow(_map, p + Vector2(0, -lw * 0.12), lw * (1.0 if boss else 0.75), Color(_ld.boss_glow if boss else ExpLand.BOSS_GLOW, (0.34 if boss else 0.2) * (0.75 + 0.25 * breathe) * mod.a * gk))
	if state == "open":
		Backdrop.soft_glow(_map, p, lw * 0.9, Color(col.lerp(Color(1.0, 0.9, 0.55), 0.5), (0.3 + 0.22 * breathe) * gk))
	_map.draw_set_transform(p + Vector2(0, lw * 0.08), 0.0, Vector2(1.0, 0.42))   # a soft shadow seats it on the clearing
	_map.draw_circle(Vector2.ZERO, lw * 0.46, Color(0.05, 0.1, 0.08, 0.22 * mod.a))
	if state == "open":   # a ring of light on the ground, breathing
		_map.draw_set_transform(p + Vector2(0, lw * 0.03), 0.0, Vector2(1.0, 0.45))
		_map.draw_arc(Vector2.ZERO, lw * (0.56 + 0.06 * breathe), 0.0, TAU, 48, Color(1.0, 0.88, 0.42, 1.0 - 0.45 * breathe), 4.0, true)
	_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if tx != null:
		var w := lw * s * _ld.landmark_k(lk)   # (her stop set: each piece by its shape, about an old landmark's area)
		var h := w * float(tx.get_height()) / float(tx.get_width())
		var gy := 1.0 - 0.29 * w / h   # the middle of her island, up from the picture's foot
		var tint := mod
		if boss and _ld.boss_stand_in():   # (her boss lair is not painted yet: her bug nest, big, lit red, stands in)
			tint = Color(mod.r, mod.g * 0.74, mod.b * 0.72, mod.a)
		elif lk == "rage" and state != "gone" and state != "done" and state != "shut":   # an enraged pack: the fight's own mound (its shape), flushed red
			tint = Color(mod.r * 1.05, mod.g * 0.72, mod.b * 0.68, mod.a)
		_map.draw_texture_rect(tx, Rect2(p.x - w * 0.5, p.y - h * gy, w, h), false, tint)
	else:   # not painted yet: the stop's emblem over a disc of light on the clearing (a stand-in)
		_map.draw_set_transform(p, 0.0, Vector2(1.0, 0.5))
		_map.draw_circle(Vector2.ZERO, lw * 0.42, Color(col.darkened(0.55), 0.6 * mod.a))
		_map.draw_arc(Vector2.ZERO, lw * 0.42, 0.0, TAU, 48, Color(col, 0.9 * mod.a), 3.0, true)
		_map.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var ic: Texture2D = _tex.get("k_" + kind)
		if ic != null:
			var isz := lw * 0.62 * s
			var bob := sin(_t * 2.0 + p.x * 0.05) * 1.5
			_map.draw_texture_rect(ic, Rect2(p - Vector2(isz * 0.5, isz * 0.82 - bob), Vector2(isz, isz)), false, mod)
	if slip and state == "open":   # the slipstream: a fast way, two stops on (cyan chevrons over it)
		var cp := p + Vector2(0, -lw * 0.62 - 4.0 * breathe)
		for q in 2:
			var y := cp.y - q * 7.0
			_map.draw_polyline(PackedVector2Array([Vector2(cp.x - 8.0, y + 5.0), Vector2(cp.x, y - 2.0), Vector2(cp.x + 8.0, y + 5.0)]), Color(0.7, 0.95, 1.0, 0.95), 3.0, true)
	if (state == "done" or state == "here") and kind != "start" and r <= int(run.get("step", 0)):   # cleared: a small tick (it pops when he arrives)
		var k2 := 1.0
		if state == "here":
			k2 = 1.0 + 0.9 * maxf(1.0 - (_t - _tick_t) / 0.3, 0.0)
		var tp := p + Vector2(-lw * 0.34, -lw * 0.3)
		var tk: Texture2D = _tex.get("r_tick")
		_map.draw_circle(tp, 10.0 * k2, Color(0.03, 0.08, 0.06, 0.85))
		if tk != null:
			_map.draw_texture_rect(tk, Rect2(tp - Vector2(9.5, 9.5) * k2, Vector2(19, 19) * k2), false, Color(0.5, 1.0, 0.7))
		else:
			_map.draw_circle(tp, 7.0 * k2, Color(0.36, 0.86, 0.6))

# a tap on the landed map: the nearest landmark under the finger
func _ld_input(at: Vector2) -> void:
	var m := Runs.rows(run)
	var best := Vector2i(-1, -1)
	var bd := 1e9
	var opens := {}
	for c in _ld_choices():
		opens["%d:%d" % [int(c[0]), int(c[1])]] = true
	for r in m.size():
		for i in m[r].size():
			var lw := _ld_lw(r, i) * (1.5 if r >= Runs.STEPS else 1.0)
			var dd := at.distance_to(_ppos(r, i) + Vector2(0, -lw * 0.14))
			if opens.has("%d:%d" % [r, i]):
				dd *= 0.8   # (a stop he may go to wins a tap between two)
			if dd < maxf(lw * 0.55, LAND_TAP_R) and dd < bd:
				bd = dd
				best = Vector2i(r, i)
	if best.x < 0:
		return
	if _t - _press_t > 0.35:   # a HOLD only asks what it is
		_say(best.x, best.y)
		return
	for c in _ld_choices():
		if int(c[0]) == best.x and int(c[1]) == best.y:
			_ld_sheet(c)
			return
	var step := int(run.get("step", 0))
	if best.x == step + 1 and not run.has("to") and bool(run.get("alive", true)) and not Runs.prize_due(run):
		var kd := Runs.kind_at(run, best.x, best.y)
		_say_text(UIKit.ic(String(Runs.KINDS[kd].icon)), String(Runs.KINDS[kd].name), Runs.KINDS[kd].col, "Not on your way")
		return
	_say(best.x, best.y)

# WHAT IS THERE, and GO: a short sheet (a tap outside or a pull down puts it away)
func _ld_sheet(c: Array) -> void:
	var r := int(c[0])
	var i := int(c[1])
	var kind := Runs.kind_at(run, r, i)
	if not Runs.KINDS.has(kind) or _busy:
		return
	var def: Dictionary = Runs.KINDS[kind]
	var title := String(def.name)
	var line := String(def.text)
	var col: Color = def.col
	var lk := kind
	if kind == "fight" and Runs.rage_at(run, r, i):
		title = Runs.RAGE_NAME
		line = Runs.RAGE_TEXT
		col = RED_GLOW
		lk = "rage"
	_close_sheet()
	if has_meta("hint_card") and is_instance_valid(get_meta("hint_card")):   # (a hint card still up gives way, as in _sheet)
		(get_meta("hint_card") as Node).queue_free()
	if _info != null:
		_info.visible = false
	_sheets.mouse_filter = Control.MOUSE_FILTER_STOP
	var fr := UIKit.sheet_frame(_sheets, func() -> void:
		_sheets.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sheet_take = Callable(), Color(col, 0.8), {"name": "StopSheet", "dim": 0.35, "pad": 16, "top": 10})
	var v: VBoxContainer = fr.body
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := TextureRect.new()
	pic.texture = _ld.landmark(lk) if _ld.landmark(lk) != null else _tex.get("k_" + kind)
	pic.custom_minimum_size = Vector2(104, 80)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(pic)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 2)
	words.add_child(UIKit.title(title.to_upper(), 19, col))
	var ln := UIKit.label(line, 13, UIKit.SOFT)
	ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(ln)
	if bool(c[2]):
		words.add_child(UIKit.label("Slipstream: skips a stop", 12, Color(0.7, 0.95, 1.0)))
	head.add_child(words)
	v.add_child(head)
	var go := UIKit.gold_button("GO", 19)
	go.custom_minimum_size = Vector2(0, 54)
	var layer: Control = fr.layer
	_sheet_take = func() -> void:
		if not is_instance_valid(layer) or layer.has_meta("closing"):
			return
		_sheet_take = Callable()
		_mute(layer)
		UIKit.close_sheet(layer)
		_sheets.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ld_go(c)
	go.pressed.connect(_sheet_take)
	v.add_child(go)

# he travels the painted path to the stop, the map follows him, then it opens as on the board
func _ld_go(c: Array) -> void:
	if _busy:
		return
	var r := int(c[0])
	var i := int(c[1])
	var slip := bool(c[2])
	var st := _stand()
	_busy = true
	_flying = true
	var to := _ld_stand_at(r, i)
	_rv_path = _ld_route(int(st[0]), int(st[1]), r, i, _hero_pos, to)
	_rv_u = 0.0
	Sfx.play("upgrade" if slip else "tap")
	_scroll.follow(_follow_hero)
	_ld_tw = Motion.timed(self, "_rv_u", 1.0, LAND_TRAVEL_S * (1.25 if slip else 1.0), Motion.STANDARD)
	var done := func() -> void:
		if not is_instance_valid(self) or not is_inside_tree():
			return
		_scroll.follow(Callable())
		_rv_path = PackedVector2Array()
		_ld_arrive(i, slip, to)
	if _ld_tw != null:
		_ld_tw.finished.connect(done)
	else:
		done.call()

# he has arrived: the hops are written as the board would have them, then the stop is his
func _ld_arrive(i: int, slip: bool, to: Vector2) -> void:
	if slip:
		var s := Runs.slip_of(run, int(run.get("step", 0)))
		if s.is_empty() or not _write_hop(int(s.k), false):
			_ld_stuck()
			return
		_flying = false
		_hero_pos = to
		_ping_at = to + Vector2(0, HERO_UP)
		_ping_t = _t
		_squash()
		d = Progress.read()
		var rr := Runs.active(d)
		var kind := ""
		if not rr.is_empty() and not Runs.over(rr):
			kind = Runs.go_slip(rr)
			if kind != "":
				d["run"] = rr
				if Runs.is_fight(kind):
					d["selected_mode"] = "run"
				Progress.write(d)
				run = rr
		get_tree().create_timer(0.26).timeout.connect(func():
			if is_instance_valid(self):
				_open_stop(kind))
		return
	for k in Runs.route_to(run, i):
		if not _write_hop(int(k), false):
			_ld_stuck()
			return
	_land(i, to)

func _ld_stuck() -> void:   # (the save said no: he goes back to where it says he is)
	_flying = false
	_busy = false
	_hero_pos = _home_pos()
	_ld_dirty = true

# ---- THE LANDING: the first time the expedition's map opens he dives from above the clouds onto the drop pad
func _ld_first_landing() -> bool:
	return Runs.stage_i(run) == 0 and int(run.get("step", 0)) == 0 and not run.has("lz") and not run.has("to") and Runs.on_stone(run) < 0 and int(run.get("flew", 0)) == 0 and bool(run.get("alive", true))

func _ld_landing() -> void:
	d = Progress.read()
	var r := Runs.active(d)
	if not r.is_empty():
		r["lz"] = 1   # seen once: later visits open on the map
		d["run"] = r
		Progress.write(d)
		run = r
	_landing = true
	_busy = true
	_flying = true
	_land_u = 0.0
	_ld_veil = Control.new()
	_ld_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ld_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_ld_veil.draw.connect(_ld_draw_veil)
	_ld_veil.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_ld_landed())   # a tap skips it
	add_child(_ld_veil)
	_ld_process(0.0)
	# (the dive starts once the page has been shown: the frames that load it would eat its start)
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree() or not _landing:
		return
	_ld_tw = Motion.timed(self, "_land_u", 1.0, LAND_DIVE_S, Motion.EMPH_DECEL)
	if _ld_tw != null:
		_ld_tw.finished.connect(_ld_landed)
	else:
		_ld_landed()

func _ld_landed() -> void:
	if not _landing:
		return
	_landing = false
	if _ld_tw != null and _ld_tw.is_valid():
		_ld_tw.kill()
	_land_u = 1.0
	if _map != null and is_instance_valid(_map):
		_map.scale = Vector2.ONE
	if _ld_veil != null and is_instance_valid(_ld_veil):
		_ld_veil.queue_free()
	_ld_veil = null
	_flying = false
	_hero_pos = _home_pos()
	_busy = _sheets.get_child_count() > 0
	_ping_at = _hero_pos + Vector2(0, HERO_UP)
	_ping_t = _t
	_squash()
	Sfx.play("tap")
	_ld_dirty = true
	if Runs.prize_due(run) and _sheets.get_child_count() == 0:   # the start's free pick, as on the board (_place_hero)
		_busy = true
		get_tree().create_timer(0.35).timeout.connect(func():
			if is_instance_valid(self) and is_inside_tree() and _sheets.get_child_count() == 0:
				_prize_sheet())

# the clouds he falls through: a bright haze that clears, soft light parting outward (no picture: Luna's cloud
# layer went back to her)
func _ld_draw_veil() -> void:
	var u := clampf(_land_u, 0.0, 1.0)
	var sz := _ld_veil.size
	_ld_veil.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.92, 0.95, 1.0, 1.0 - smoothstep(0.5, 0.97, u)))   # (the curve falls fast and settles: the clouds clear late)
	for q in 8:
		var ang := q * TAU / 8.0 + 0.4
		var c := sz * 0.5 + Vector2(cos(ang), sin(ang) * 1.3) * (40.0 + 560.0 * u * u)
		Backdrop.soft_glow(_ld_veil, c, 230.0 - 60.0 * u, Color(1, 1, 1, 0.9 * (1.0 - smoothstep(0.4, 1.0, u))))

func _dbg_land_sheet(n) -> void:   # captures: the GO sheet of open stop n
	var cs := _ld_choices() if _ld != null else []
	if int(n) < cs.size():
		_ld_sheet(cs[int(n)])

func _dbg_land_go(n) -> void:   # captures: GO on open stop n (he travels there)
	var cs := _ld_choices() if _ld != null else []
	if int(n) < cs.size():
		_ld_go(cs[int(n)])
