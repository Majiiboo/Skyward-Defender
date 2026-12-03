extends Control
# THE TITLE (Rudy 2026-12-02: "other games have their logo animation come up when you first launch, then a
# wallpaper that says a whole bunch of stuff as it's loading ... it can serve as our login page as well").
# The game's first scene (project.godot run/main_scene). The engine's own boot splash is plain navy with no
# picture, so the logo is only ever seen once, here.
#
#   1. THE LOGO MOMENT: the name builds itself in the middle of a dark screen (pieces slide and scale in, a
#      soft flash, a light runs over the letters). LOGO_LONG on the first start of the day, LOGO_SHORT after,
#      LOGO_LITE in Battery saver (Perf.lite). A tap skips it.
#   2. THE TITLE: the wallpaper fades in under it, the logo rises to the top, and a loading bar at the bottom
#      follows REAL loading: Home's scene and the heaviest pictures Home shows at once are read on other
#      threads (ResourceLoader.load_threaded_request) while the logo plays, so Home opens without the hitch
#      it had. The bar never waits for anything but that load.
#   3. TAP TO START: a tap anywhere goes to Home through the normal page change (Flow). Home then asks about
#      a crashed fight, shows What's new / Welcome back, exactly as before (they all live in hub.gd).
#   4. SIGN IN: a dark button under TAP TO START, shown only once Cloud.sign_in_offered() says a sign-in
#      service is there (false until Play Games is wired). No account code here.
#
# LUNA'S PIECES are picked up by themselves when they are cut into res://title/ (tools/cut_title.gd):
#   title_art.png                       the wallpaper (else a stand-in: her Hive painting and three heroes)
#   logo_name.png + logo_sub.png (+ logo_emblem.png, logo_glow.png)   the logo in pieces
#   logo_full.png                       the logo in one piece
# With none of them the name is set in the title font (Oxanium), as the store banner does.
# With her painting (2026-12-02: four heroes on a ridge, the boss in the storm above, the base below) the logo
# rests higher (LOGO_Y_ART) in a deeper dark band over the boss, at LOGO_W of the width; the painting settles
# from a little closer (ZOOM_IN) and then breathes very slowly (DRIFT).
# Android Back on this page: app_guard.gd (press twice to leave, as on Home).

const NEXT := "res://hub.tscn"
const DIR := "res://title/"
const ART := DIR + "title_art.png"
const STAND_BG := "res://backdrops/hive_a.webp"
const STAND_PLANET := "res://skies/plasma_planet.webp"
const SEEN_FILE := "user://title.cfg"     # the day the long logo was last shown (not in the save: no race with it)

const LOGO_LONG := 2.2     # seconds: the first start of the day
const LOGO_SHORT := 1.0    # every start after that
const LOGO_LITE := 0.6     # Battery saver
const SETTLE_S := 0.65     # the logo rising and the wallpaper coming in
const LINE_S := 0.8        # how long each loading line stays
const NAVY := Color(0.027, 0.047, 0.094)
const LOGO_Y := 0.21      # where the logo rests (share of the screen height); it plays at 0.43, a little larger
const LOGO_Y_ART := 0.155 # with Luna's painting: higher, in the dark band over her boss, clear of the heroes
const LOGO_W := 0.86      # Luna's logo picture: this share of the screen width (capped by LOGO_W_MAX)
const LOGO_W_MAX := 470.0
const LOGO_BIG := 1.1
const ZOOM_IN := 1.07     # the painting settles from this size to its own (a slow camera pull back), then drifts
const PUSH_S := 2.0       # how long that settling takes
const DRIFT := 1.025      # at rest the painting breathes between its own size and this, very slowly

const LINES := ["Charging shields...", "Counting bugs...", "Waking the Hive Mother...", "Fuelling jetpacks...",
	"Polishing visors...", "Loading the blasters...", "Plotting six planets...", "Warming up the Core...",
	"Briefing the pilots..."]

# What Home shows the moment it opens, heaviest first (measured 2026-12-02 with --verbose: "Loading resource").
# Anything missing is skipped, so a picture renamed later costs nothing but its head start.
const WARM := ["res://hub.tscn", "res://music/menu.wav", "res://fonts/Oxanium-Variable.ttf",
	"res://pilot_turn/commander_3.png",
	"res://pilot/idle.png", "res://pilot/idle_breath_b.png", "res://pilot/aim_1.png", "res://pilot/aim_2.png",
	"res://pilot/aim_3.png", "res://pilot/aim_4.png", "res://pilot/aim_up.png", "res://pilot/lean_1.png",
	"res://pilot/lean_2.png", "res://pilot/lean_3.png", "res://pilot/lean_4.png", "res://pilot/lean_left.png",
	"res://pilot/right_1.png", "res://pilot/right_2.png", "res://pilot/right_3.png", "res://pilot/right_3x.png",
	"res://pilot/right_4x.png",
	"res://pilot_rig/helmet.png", "res://pilot_rig/visor.png", "res://pilot_rig/visor_light.png", "res://pilot_rig/orb.png",
	"res://pilot_rig/r3_thigh.png", "res://pilot_rig/r3_upper.png", "res://pilot_rig/r3_forearm_fist.png",
	"res://pilot_rig/r3_forearm_open.png", "res://pilot_front/helmet.png",
	"res://icons/pod2_u_frame.png", "res://icons/pod2_u_door_l.png", "res://icons/pod2_u_door_r.png",
	"res://icons/pod2_u_glass.png", "res://icons/pod2_u_orb.png", "res://icons/pod2_u_bolt.png",
	"res://icons/pod_u_base.png", "res://icons/pod_u_left.png", "res://icons/pod_u_right.png", "res://icons/pod_u_burst.png",
	"res://icons/drone_body.png", "res://icons/drone_prop.png", "res://icons/drone_thrust.png",
	"res://icons/nav3/store_core.png", "res://icons/nav3/store_left.png", "res://icons/nav3/store_right.png",
	"res://icons/nav3/store_open.png", "res://icons/nav3/modes_moon.png", "res://icons/nav3/spark.png",
	"res://icons/nav3/heroes_body.png", "res://icons/nav3/heroes_head.png", "res://icons/nav3/heroes_visor.png",
	"res://icons/nav3/heroes_light.png", "res://icons/nav3/battle_disc.png", "res://icons/nav3/battle_rings.png",
	"res://icons/nav3/battle_ticks.png", "res://icons/nav3/modes_ring_back.png", "res://icons/nav3/modes_planet.png",
	"res://icons/nav3/modes_ring_front.png", "res://icons/nav3/quests_board.png", "res://icons/nav3/quests_clip.png",
	"res://icons/nav3/quests_tick_1.png", "res://icons/nav3/quests_tick_2.png", "res://icons/nav3/quests_tick_3.png",
	"res://icons/nav_store.png", "res://icons/nav_gear.png", "res://icons/nav_battle.png", "res://icons/nav_modes.png",
	"res://icons/nav_quests.png", "res://icons/profile.png", "res://icons/ic_coin.png", "res://icons/ic_crystal.png",
	"res://icons/ic_lab.png", "res://icons/daily.png", "res://icons/gifts.png", "res://icons/tab_trophies.png",
	"res://fx/merge_swirl.png", "res://fx/merge_chamber.png", "res://fx/merge_rays.png", "res://fx/merge_shock.png",
	"res://fx/merge_ring.png", "res://fx/merge_flash.png", "res://fx/shooting_star.png",
	"res://enemies/scout_up.png", "res://enemies/scout_down.png", "res://enemies/drifter_up.png", "res://enemies/drifter_down.png",
	# (phase 4) what Welcome back (welcome.gd, the first sheet a returning player sees) shows: loaded here, not in the
	# frame the sheet is built (eight first loads were 6-10 ms of that frame on the PC)
	"res://ui/commander_calm.png", "res://icons/tab_drone.png", "res://icons/ic_chest_u.png", "res://icons/ic_gift.png",
	"res://icons/tab_daily.png", "res://icons/tab_career.png", "res://icons/event.png", "res://icons/ic_bolt.svg"]
# the chosen hero's pieces in Home's far-off fight, and his portrait (heroes/<id>/...)
const HERO_PIECES := ["fight/body.png", "fight/helmet.png", "fight/flipper.png", "fight/arm.png", "fight/leg_l.png",
	"fight/leg_r.png", "fight/flame.png", "fight/top_sidearm.png", "portrait.png"]
# the planet behind Home (skies/<planet>_...)
const SKY_PIECES := ["_stars.webp", "_clouds.webp", "_planet.webp", "_glow.webp"]
# Home's pages: read once the bar is full, while the title waits for a tap, and handed to Home (hub.gd packed)
const PAGES := ["res://gear.tscn", "res://quests.tscn", "res://store.tscn", "res://modes.tscn", "res://stage_map.tscn"]

static var _held: Array = []   # what was loaded stays in memory until Home has picked it up

var _paths := PackedStringArray()
var _done := PackedByteArray()
var _ess := 0              # the first _ess paths are what the bar follows; the rest are Home's pages
var _asked := 0            # how many of _paths have been requested
var _left := 0             # essentials still loading
var _pending := 0          # requested and not finished (essentials and pages)
var _prog: Array = [0.0]   # reused every frame (load_threaded_get_status writes into it)
var _real := 0.0
var _shown := 0.0
var _pct := -1
var _music_i := -1
var _logo_s := LOGO_LONG
var _phase := 0            # 0 the logo moment, 1 settling, 2 the title, 3 leaving
var _line_i := 0
var _line_t := 0.0
var _headless := false
var _art := false          # Luna's painting is the wallpaper (not the stand-in)
var _rest_y := LOGO_Y

var _bg: TextureRect
var _cast: Control
var _hero_mid: TextureRect
var _lights := {}   # hero name -> the light behind him (stand-in wallpaper only)
var _shade: TextureRect
var _logo: Control
var _glow: TextureRect
var _emblem: Control
var _w1: Control
var _w2: Control
var _rule_l: ColorRect
var _rule_r: ColorRect
var _sweeps: Array[TextureRect] = []
var _flash: TextureRect   # a burst of light behind the name as it lands (added on top, rides with the logo)
var _bottom: Control
var _line: Label
var _track: Panel
var _fill: Panel
var _pct_l: Label
var _tap: Label
var _tap_band: TextureRect = null   # the soft dark band behind TAP TO START
var _sign: Button
var _ver: Label
var _moment: Tween
var _glow_tex: GradientTexture2D

func _ready() -> void:
	_headless = DisplayServer.get_name() == "headless"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var save := Progress.read()
	Perf.apply_from(save)
	Sfx.apply_from(save)
	Music.apply_from(save)
	_logo_s = _logo_length()
	_queue(save)
	if _headless:
		return   # tests and tools: no pictures, straight on to Home once loaded
	_build()
	resized.connect(_layout)
	_layout()
	_start_logo()

# ------------------------------------------------------------------ how long the logo plays

func _logo_length() -> float:
	if Perf.lite():
		return LOGO_LITE
	var cf := ConfigFile.new()
	cf.load(SEEN_FILE)   # (no file yet = the first start)
	var today := Progress.today()
	if int(cf.get_value("title", "day", -1)) == today:
		return LOGO_SHORT
	cf.set_value("title", "day", today)
	cf.save(SEEN_FILE)
	return LOGO_LONG

# ------------------------------------------------------------------ the real loading

func _add(path: String) -> void:
	if ResourceLoader.exists(path) and not _paths.has(path):
		_paths.append(path)

func _queue(save: Dictionary) -> void:
	for p in WARM:
		_add(String(p))
	var hero := Heroes.selected(Heroes.read(save))   # (read fills the missing keys: a new save has no "hero" yet)
	for piece in HERO_PIECES:
		_add("res://heroes/%s/%s" % [hero, String(piece)])
	var stage := maxi(int(save.get("selected_stage", 1)), 1)
	var planet := Backdrop.planet_of(String(StageData.sector(stage).get("bg", "")))
	for piece in SKY_PIECES:
		_add("res://skies/%s%s" % [planet, String(piece)])
	_ess = _paths.size()
	_left = _ess
	for p in PAGES:
		_add(String(p))
	_done.resize(_paths.size())
	_done.fill(0)
	_music_i = _paths.find("res://music/menu.wav")
	_ask(0, _ess)

func _ask(from: int, to: int) -> void:
	for i in range(from, to):
		if ResourceLoader.load_threaded_request(_paths[i]) == OK:
			_pending += 1
		else:
			_done[i] = 1
			if i < _ess:
				_left -= 1
	_asked = to

# one look at every path still loading; picks up the finished ones. Allocates nothing but the hold list.
func _poll() -> void:
	var part := 0.0
	for i in _asked:
		if _done[i] == 1:
			continue
		var st := ResourceLoader.load_threaded_get_status(_paths[i], _prog)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if i < _ess:
				part += float(_prog[0])
			continue
		_done[i] = 1
		_pending -= 1
		if i < _ess:
			_left -= 1
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			_held.append(ResourceLoader.load_threaded_get(_paths[i]))
			if i == _music_i:
				Music.play("menu")   # in memory now: no hitch from reading it
	if _ess > 0:
		_real = clampf((float(_ess - _left) + part) / float(_ess), 0.0, 1.0)
	else:
		_real = 1.0
	if _left == 0 and _asked < _paths.size():
		_ask(_asked, _paths.size())   # the bar is full: Home's pages next, while the title waits

func loaded() -> bool:
	return _left == 0

# Home's pages that are in memory go to Home's own store (hub.gd packed), so its first tap on them is quick
func _hand_pages() -> void:
	var hub_script = load("res://hub.gd")
	for i in range(_ess, _paths.size()):
		if _done[i] == 1 and ResourceLoader.has_cached(_paths[i]) and hub_script != null:
			hub_script.call("packed", _paths[i])

static func _release() -> void:
	_held.clear()

# ------------------------------------------------------------------ building the page

func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _rect(t: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _radial() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 0.35))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 256
	t.height = 256
	return t

func _build() -> void:
	var base := ColorRect.new()   # under everything: the boot splash's navy, so nothing flashes
	base.color = NAVY
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.set_meta("flat", true)   # (no automatic card depth on the title's own pieces: UIKit.surface_hook)
	add_child(base)
	_glow_tex = _radial()
	# the wallpaper: Luna's when she has painted one, else her Hive painting and three heroes on it
	var art := _tex(ART)
	_bg = _rect(art if art != null else _tex(STAND_BG))
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	_cast = Control.new()
	_cast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_cast)
	if art == null:
		_build_cast()
	else:
		_art = true
		_rest_y = LOGO_Y_ART
	# the shade: dark at the top behind the logo and at the bottom behind the bar, the art clear between.
	# Luna's painting: her boss fills the top, so a deeper band there (about the top 30%) lets the logo read, and
	# the heroes in the middle stay fully clear; the bottom darkens late so her base dome still shows.
	var g := Gradient.new()
	if _art:
		g.offsets = PackedFloat32Array([0.0, 0.14, 0.3, 0.36, 0.74, 0.87, 1.0])
		g.colors = PackedColorArray([Color(NAVY, 0.9), Color(NAVY, 0.66), Color(NAVY, 0.1), Color(NAVY, 0.0),
			Color(NAVY, 0.0), Color(NAVY, 0.55), Color(NAVY, 0.9)])
	else:
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.52, 0.8, 1.0])
		g.colors = PackedColorArray([Color(NAVY, 0.82), Color(NAVY, 0.12), Color(NAVY, 0.0), Color(NAVY, 0.45), Color(NAVY, 0.94)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 256
	_shade = _rect(gt)
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	_build_logo()
	_build_bottom()
	_flash = _rect(_glow_tex)
	_flash.stretch_mode = TextureRect.STRETCH_SCALE
	_flash.size = Vector2(820, 560)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.modulate = Color(0.75, 0.92, 1.0, 0.0)
	_centre(_flash, Vector2(0, 8))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flash.material = add
	_logo.add_child(_flash)

func _build_cast() -> void:
	# the storm planet they stand on (as on the store banner), a pool of light on it, then Rook (left),
	# Ember (right, turned to face in) and Frost in front
	var pt := _tex(STAND_PLANET)
	if pt != null:
		var planet := _rect(pt)
		planet.name = "Planet"
		planet.stretch_mode = TextureRect.STRETCH_SCALE
		_cast.add_child(planet)
	var pool := _rect(_glow_tex)
	pool.name = "Pool"
	pool.stretch_mode = TextureRect.STRETCH_SCALE
	pool.modulate = Color(0.3, 0.85, 1.0, 0.55)
	_cast.add_child(pool)
	# a soft light of each hero's own colour behind him (as on the store banner)
	for spec in [["Rook", Color(0.55, 0.4, 1.0, 0.42)], ["Ember", Color(1.0, 0.62, 0.3, 0.34)], ["Frost", Color(0.35, 0.85, 1.0, 0.4)]]:
		var lt := _rect(_glow_tex)
		lt.name = "Light" + String(spec[0])
		lt.stretch_mode = TextureRect.STRETCH_SCALE
		lt.modulate = spec[1]
		_cast.add_child(lt)
		_lights[String(spec[0])] = lt
	for spec in [["Rook", "res://heroes/rook/t3/turn_3.png", false], ["Ember", "res://heroes/ember/turn_1.png", true],
			["Frost", "res://heroes/frost/turn_1.png", false]]:
		var t := _tex(String(spec[1]))
		if t == null:
			continue
		var r := _rect(t)
		r.name = String(spec[0])
		r.flip_h = bool(spec[2])
		_cast.add_child(r)
		if r.name == "Frost":
			_hero_mid = r

# a word of the stand-in logo: a wide, centred label (so it sits in the middle whatever the font measures);
# "text_w" is the width of the letters themselves
func _title_label(text: String, px: int, col: Color, spacing: int, outline: int, width: float = 470.0) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fv := FontVariation.new()
	var tf := UIKit.title_font()
	var heavy := tf as FontVariation
	if heavy != null:   # the heavy weight lives in the variation, not in the font file
		fv.base_font = heavy.base_font
		fv.variation_opentype = heavy.variation_opentype
	else:
		fv.base_font = tf
	fv.spacing_glyph = spacing
	l.add_theme_font_override("font", fv)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.08, 0.92))
	l.add_theme_constant_override("outline_size", outline)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 4)
	l.add_theme_constant_override("shadow_outline_size", outline + 4)
	l.size = Vector2(width, ceilf(px * 1.45))
	l.set_meta("text_w", fv.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	return l

# a light that runs over a piece, seen only where the piece itself is drawn
func _add_sweep(piece: Control) -> void:
	piece.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 4
	var s := _rect(gt)
	s.stretch_mode = TextureRect.STRETCH_SCALE
	s.size = Vector2(maxf(piece.size.y * 0.7, 36.0), piece.size.y * 2.2)
	s.pivot_offset = s.size * 0.5
	s.rotation = 0.38
	var tw := float(piece.get_meta("text_w", piece.size.x))
	s.set_meta("x0", (piece.size.x - tw) * 0.5 - s.size.x * 1.6)
	s.set_meta("x1", (piece.size.x + tw) * 0.5 + s.size.x * 0.6)
	s.position = Vector2(float(s.get_meta("x0")), -piece.size.y * 0.6)
	piece.add_child(s)
	_sweeps.append(s)

func _centre(n: Control, at: Vector2) -> void:
	n.position = at - n.size * 0.5
	n.pivot_offset = n.size * 0.5

func _piece(path: String, width: float) -> TextureRect:
	var t := _tex(path)
	if t == null:
		return null
	var r := _rect(t)
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.size = Vector2(width, width * float(t.get_height()) / float(t.get_width()))
	return r

func _build_logo() -> void:
	_logo = Control.new()   # size 0: its children sit around its origin, so it scales from its middle
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo)
	var lg := _tex(DIR + "logo_glow.png")
	_glow = _rect(lg if lg != null else _glow_tex)
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.size = Vector2(440, 360) if lg == null else Vector2(440, 440 * float(lg.get_height()) / float(lg.get_width()))
	_glow.modulate = Color(0.3, 0.8, 1.0, 0.5) if lg == null else Color.WHITE
	_centre(_glow, Vector2.ZERO)
	_logo.add_child(_glow)
	if ResourceLoader.exists(DIR + "logo_name.png") and ResourceLoader.exists(DIR + "logo_sub.png"):
		_emblem = _piece(DIR + "logo_emblem.png", 150)
		if _emblem != null:
			_centre(_emblem, Vector2(0, -_emblem.size.y * 0.5 - 30))
			_logo.add_child(_emblem)
		_w1 = _piece(DIR + "logo_name.png", 400)
		_centre(_w1, Vector2(0, 0))
		_w2 = _piece(DIR + "logo_sub.png", 270)
		_centre(_w2, Vector2(0, _w1.size.y * 0.5 + _w2.size.y * 0.5 + 4))
	elif ResourceLoader.exists(DIR + "logo_full.png"):
		_w1 = _piece(DIR + "logo_full.png", minf(get_viewport_rect().size.x * LOGO_W, LOGO_W_MAX))
		_centre(_w1, Vector2.ZERO)
	else:
		_w1 = _title_label(BuildInfo.GAME_NAME.to_upper(), 64, UIKit.TEXT, 3, 12)
		_centre(_w1, Vector2(0, -20))
		_w2 = _title_label(BuildInfo.GAME_SUB.to_upper(), 28, UIKit.CYAN, 14, 8)
		_centre(_w2, Vector2(0, 34))   # the label and both rules share x = 0
		var half := (float(_w2.get_meta("text_w")) - 14.0) * 0.5   # drawn letters only (no spacing after the R)
		for side in [-1.0, 1.0]:
			var r := ColorRect.new()
			r.color = UIKit.CYAN
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.size = Vector2(44, 3)
			r.pivot_offset = Vector2(22 - 22 * side, 1.5)   # each grows outward from the word
			r.position = Vector2(side * (half + 12.0) + (0.0 if side > 0 else -44.0), 33)
			_logo.add_child(r)
			if side < 0:
				_rule_l = r
			else:
				_rule_r = r
	_logo.add_child(_w1)
	_add_sweep(_w1)
	if _w2 != null:
		_logo.add_child(_w2)
		_add_sweep(_w2)

# a dark rim under small text, so it reads over the bright parts of a painting
func _ink(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.08, 0.85))
	l.add_theme_constant_override("outline_size", 5)

func _build_bottom() -> void:
	_bottom = Control.new()
	_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom)
	_line = UIKit.label(LINES[0], 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom.add_child(_line)
	_ink(_line)
	_track = Panel.new()
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.05, 0.12, 0.85), Color(UIKit.CYAN, 0.28), 6, 1))
	_bottom.add_child(_track)
	_fill = Panel.new()
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.add_theme_stylebox_override("panel", UIKit.box(UIKit.CYAN, Color(0, 0, 0, 0), 4, 0))
	_track.add_child(_fill)
	_track.set_meta("flat", true)
	_fill.set_meta("flat", true)
	_pct_l = UIKit.label("0%", 12, Color(UIKit.CYAN, 0.85), HORIZONTAL_ALIGNMENT_RIGHT)
	_pct_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom.add_child(_pct_l)
	_ink(_pct_l)
	# a soft dark band under TAP TO START (first-hour audit: the gold letters were lost on the busy painting):
	# an oval of dusk that fades out at every edge, no box and no line
	_tap_band = TextureRect.new()
	_tap_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Gradient.new()
	bg.set_color(0, Color(0.01, 0.02, 0.05, 0.8))
	bg.set_color(1, Color(0.01, 0.02, 0.05, 0.0))
	bg.add_point(0.55, Color(0.01, 0.02, 0.05, 0.62))
	var bt := GradientTexture2D.new()
	bt.gradient = bg
	bt.fill = GradientTexture2D.FILL_RADIAL
	bt.fill_from = Vector2(0.5, 0.5)
	bt.fill_to = Vector2(0.5, 0.0)
	bt.width = 256
	bt.height = 64
	_tap_band.texture = bt
	_tap_band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tap_band.stretch_mode = TextureRect.STRETCH_SCALE
	_tap_band.visible = false
	_tap_band.set_meta("flat", true)
	_bottom.add_child(_tap_band)
	_tap = _title_label("TAP TO START", 26, UIKit.GOLD, 4, 8)
	_tap.visible = false
	_bottom.add_child(_tap)
	_sign = UIKit.teal_button("Sign in", 15)
	_sign.visible = false
	_sign.pressed.connect(func(): Cloud.sign_in())
	_bottom.add_child(_sign)
	_ver = UIKit.label(BuildInfo.BUILD, 11, Color(UIKit.SOFT, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	_ver.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ver)

func _layout() -> void:
	if _logo == null:
		return
	var w := size.x
	var h := size.y
	_logo.position = Vector2(w * 0.5, h * (0.43 if _phase == 0 else _rest_y))
	_bg.pivot_offset = Vector2(w, h) * 0.5
	# the heroes stand on the painting's horizon, Frost in front
	var feet := h * 0.8
	for c in _cast.get_children():
		var r := c as TextureRect
		if r == null or r.texture == null or _lights.values().has(r):
			continue   # (a light is placed with its hero)
		var t := r.texture
		var ht := 0.0
		var x := 0.0
		var y := feet
		match String(r.name):
			"Frost":
				ht = minf(h * 0.39, w * 0.7)
				x = w * 0.5
			"Rook":
				ht = minf(h * 0.29, w * 0.55)
				x = w * 0.2
				y = feet - h * 0.035
			"Ember":
				ht = minf(h * 0.285, w * 0.54)
				x = w * 0.8
				y = feet - h * 0.03
			"Planet":
				r.size = Vector2(w * 1.75, w * 1.75 * float(t.get_height()) / float(t.get_width()))
				r.position = Vector2(w * 0.5 - r.size.x * 0.5, feet - h * 0.03 - r.size.y * 0.37)
				continue
			"Pool":
				r.size = Vector2(w * 1.1, h * 0.16)
				r.position = Vector2(w * 0.5 - r.size.x * 0.5, feet - r.size.y * 0.62)
				continue
		r.size = Vector2(ht * float(t.get_width()) / float(t.get_height()), ht)
		r.position = Vector2(x - r.size.x * 0.5, y - ht)
		r.pivot_offset = Vector2(r.size.x * 0.5, ht)
		var lt := _lights.get(String(r.name)) as TextureRect
		if lt != null:
			lt.size = Vector2(ht * 1.25, ht * 1.25)
			lt.position = Vector2(x, y - ht * 0.55) - lt.size * 0.5
	var gest := NavDock.gesture_inset(get_viewport())   # (2026-12-02 audit: Sign in and the version sat on the swipe-home strip)
	_bottom.position = Vector2(0, h - 150 - gest)
	_bottom.size = Vector2(w, 150)
	var bw := minf(w - 80.0, 340.0)
	_line.position = Vector2(0, 30)
	_line.size = Vector2(w, 20)
	_track.position = Vector2((w - bw) * 0.5, 58)
	_track.size = Vector2(bw, 12)
	_fill.position = Vector2(2, 2)
	_fill.size = Vector2(maxf((bw - 4.0) * _shown, 0.0), 8)
	_pct_l.position = Vector2((w + bw) * 0.5 - 60, 76)
	_pct_l.size = Vector2(60, 16)
	_centre(_tap, Vector2(w * 0.5, 50))
	if _tap_band != null:
		_tap_band.size = Vector2(minf(w * 0.92, 440.0), 74.0)
		_tap_band.position = Vector2((w - _tap_band.size.x) * 0.5, 50.0 - 37.0)
	_sign.size = Vector2(190, 44)
	_sign.position = Vector2((w - 190.0) * 0.5, 82)
	_ver.size = Vector2(120, 14)
	_ver.position = Vector2(w - 132, h - 22 - gest)

# ------------------------------------------------------------------ the logo moment

func _start_logo() -> void:
	var d := _logo_s
	_logo.scale = Vector2(LOGO_BIG, LOGO_BIG)
	_bg.modulate.a = 0.0
	_cast.modulate.a = 0.0
	_shade.modulate.a = 0.0
	_bottom.modulate.a = 0.0
	_ver.modulate.a = 0.0
	_glow.modulate.a = 0.0
	_glow.scale = Vector2(0.5, 0.5)
	var tw := create_tween().set_parallel(true)
	_moment = tw
	var glow_a := 0.5 if _glow.texture == _glow_tex else 1.0
	tw.tween_property(_glow, "modulate:a", glow_a, d * 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_glow, "scale", Vector2.ONE, d * 0.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if _emblem != null:
		_emblem.modulate.a = 0.0
		_emblem.scale = Vector2(0.4, 0.4)
		tw.tween_property(_emblem, "modulate:a", 1.0, d * 0.2)
		tw.tween_property(_emblem, "scale", Vector2.ONE, d * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_slide_in(tw, _w1, -70.0, d * 0.08, d * 0.42)
	if _w2 != null:
		_slide_in(tw, _w2, 70.0, d * 0.2, d * 0.4)
	for r in [_rule_l, _rule_r]:
		if r != null:
			r.scale = Vector2(0.0, 1.0)
			tw.tween_property(r, "scale:x", 1.0, d * 0.25).set_delay(d * 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# the flash as the name lands, then the light over the letters
	tw.tween_property(_flash, "modulate:a", 0.9, d * 0.05).set_delay(d * 0.48)
	tw.tween_property(_flash, "modulate:a", 0.0, d * 0.3).set_delay(d * 0.54).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): Sfx.play("shield", 1.15, -8.0)).set_delay(d * 0.48)
	for s in _sweeps:
		tw.tween_property(s, "position:x", float(s.get_meta("x1")), d * 0.36).from(float(s.get_meta("x0"))).set_delay(d * 0.56).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.chain().tween_callback(_settle)

func _slide_in(tw: Tween, n: Control, dx: float, delay: float, dur: float) -> void:
	var home := n.position
	n.position = home + Vector2(dx, 0)
	n.modulate.a = 0.0
	n.scale = Vector2(1.18, 1.18)
	tw.tween_property(n, "position", home, dur).set_delay(delay).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "modulate:a", 1.0, dur * 0.6).set_delay(delay)
	tw.tween_property(n, "scale", Vector2.ONE, dur).set_delay(delay).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

# a tap during the logo: every piece straight to its place
func _skip() -> void:
	if _moment != null and _moment.is_valid():
		_moment.custom_step(60.0)   # runs every step to its end (and the callback that settles)

# the logo rises, the wallpaper and the heroes come in, the bar shows
func _settle() -> void:
	if _phase != 0:
		return
	_phase = 1
	var s := SETTLE_S * (0.5 if Perf.lite() else 1.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_logo, "position:y", size.y * _rest_y, s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _art and not Perf.lite():   # the painting comes in from a little closer: a slow camera pull back (own tween)
		var z := create_tween()
		z.tween_property(_bg, "scale", Vector2.ONE, PUSH_S).from(Vector2(ZOOM_IN, ZOOM_IN)).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_logo, "scale", Vector2.ONE, s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_bg, "modulate:a", 1.0, s * 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_shade, "modulate:a", 1.0, s * 0.6)
	tw.tween_property(_cast, "modulate:a", 1.0, s).set_delay(s * 0.3)
	tw.tween_property(_cast, "position:y", 0.0, s * 1.1).from(28.0).set_delay(s * 0.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(_bottom, "modulate:a", 1.0, s * 0.5).set_delay(s * 0.5)
	tw.tween_property(_ver, "modulate:a", 1.0, s * 0.5).set_delay(s * 0.5)
	tw.chain().tween_callback(func():
		_phase = 2
		_idle())

# the title at rest: the glow breathes, Frost floats a little, a light crosses the name now and then
func _idle() -> void:
	var g := create_tween().set_loops()
	var ga := _glow.modulate.a
	g.tween_property(_glow, "modulate:a", ga * 0.65, 1.8).set_trans(Tween.TRANS_SINE)
	g.tween_property(_glow, "modulate:a", ga, 1.8).set_trans(Tween.TRANS_SINE)
	if _art and not Perf.lite():   # once the pull back is done: a slow breath in and out
		var d := create_tween().set_loops()
		d.tween_interval(maxf(PUSH_S - SETTLE_S, 0.0))
		d.tween_property(_bg, "scale", Vector2(DRIFT, DRIFT), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		d.tween_property(_bg, "scale", Vector2.ONE, 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _hero_mid != null and not Perf.lite():
		var b := create_tween().set_loops()
		var y0 := _hero_mid.position.y
		b.tween_property(_hero_mid, "position:y", y0 - 5.0, 1.3).set_trans(Tween.TRANS_SINE)
		b.tween_property(_hero_mid, "position:y", y0, 1.3).set_trans(Tween.TRANS_SINE)
	var sw := create_tween().set_loops()
	sw.tween_interval(3.2)
	sw.set_parallel(true)
	for s in _sweeps:
		sw.tween_property(s, "position:x", float(s.get_meta("x1")), 0.7).from(float(s.get_meta("x0"))).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sw.set_parallel(false)

func _show_ready() -> void:
	_line.visible = false
	_track.visible = false
	_pct_l.visible = false
	_tap.visible = true
	_tap.modulate.a = 0.0
	if _tap_band != null:
		_tap_band.visible = true
		_tap_band.modulate.a = 0.0
		create_tween().tween_property(_tap_band, "modulate:a", 1.0, 0.35)   # (it stays; only the words pulse)
	var tw := create_tween()
	tw.tween_property(_tap, "modulate:a", 1.0, 0.25)
	tw.tween_callback(func():
		var p := create_tween().set_loops()
		p.tween_property(_tap, "modulate:a", 0.5, 0.8).set_trans(Tween.TRANS_SINE)
		p.tween_property(_tap, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE))
	_sign.visible = Cloud.sign_in_offered()

# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	# also while the bar is short of full or pages wait: if no load ever went pending (every request refused),
	# _poll still sets the bar to full and asks for Home's pages, so TAP TO START always comes
	if _pending > 0 or _real < 1.0 or _asked < _paths.size():
		_poll()
	if _headless:
		if loaded() and _phase != 3:
			_leave()
		return
	if _phase < 2:
		_shown = move_toward(_shown, _real, delta * 1.5)
	else:
		_shown = move_toward(_shown, _real, delta * (6.0 if loaded() else 2.5))   # done: no waiting on the bar itself
		_line_t += delta
		if _line_t >= LINE_S and _line.visible:
			_line_t = 0.0
			_line_i = (_line_i + 1) % LINES.size()
			_line.text = LINES[_line_i]
		if loaded() and _shown >= 1.0 and not _tap.visible:
			_show_ready()
	_fill.size.x = maxf((_track.size.x - 4.0) * _shown, 0.0)
	var pct := int(_shown * 100.0)
	if pct != _pct:
		_pct = pct
		_pct_l.text = "%d%%" % pct

func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if _phase == 0:
		_skip()
	elif _phase == 2 and _tap.visible:
		_leave()

func _leave() -> void:
	if _phase == 3:
		return
	_phase = 3
	_hand_pages()
	get_tree().create_timer(12.0).timeout.connect(Callable(get_script(), "_release"))   # Home holds what it uses by then
	if not _headless:
		Sfx.play("tap")
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_logo, "scale", Vector2(0.96, 0.96), 0.12)
		tw.tween_property(_flash, "modulate:a", 0.5, 0.08)
	UIKit.go(self, NEXT)
