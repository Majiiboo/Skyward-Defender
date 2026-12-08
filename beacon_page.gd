class_name BeaconPage
extends Control
# THE BEACON PLATFORM (decided by Rudy and Luna, 5 Dec 2026; IDEAS-EXPEDITION-BEACON.md section 2). Recruit Beacons
# are not a Store item: they have a place of their own, reached from the beacon on Home (beacon_prop.gd), from the
# Store's small link and from a locked hero's Recruit button on the Heroes page.
#   - Luna's platform picture fills the screen (backdrops/beacon_platform.webp, tools/cut_beacon_stage.gd): a round
#     landing disc with a cyan ring, the beacon pylon behind it, dark space round it.
#   - Top quiet zone: Back, the title, crystals. Bottom quiet zone: the wanted hero (a tap: the odds drawer, where he
#     is changed), the luck counter as small numbers ("Legendary in 37"), Odds, the beacons held, OPEN and OPEN 10
#     (the gold one = the best open you can do; crystals keep today's prices and daily limits and always ask first),
#     a tagged beacon's own OPEN, the stage-20 guarantee line.
#   - THE REVEAL (Rudy, 5 Dec evening, settled with Luna: CARDS ONLY, no hero figure on the platform): ONE charge on the
#     disc and ONE beam (fx/beacon_beam.png tinted cyan-white) for the whole open, then the results land as cards,
#     flipping in left to right with a small stagger (open 10: rows of five, the bonus card last on its own). By rarity
#     (ceremony()):
#        none   Common and Uncommon: they just flip in
#        flash  Rare: the flip plus a shine sweeping across the card
#        pop    Epic, and ALWAYS the open-10's bonus card: the line pauses; the card rises face down from the disc to
#               the middle over a VIOLET beam, turns over with a shine sweep, holds about 1 s (or a tap), then takes
#               its place in the row
#        full   Legendary: the row dims, the disc charges (the ring brightens), a GOLD beam; the card comes down INSIDE
#               the beam face down, turns over with a burst ring (fx/pack1/burst_ring.png) and gold sparks, holds LARGE
#               for a beat, then joins the row
#     A tagged beacon (Epic / Legendary tag) you hold opens from its own small chip ("Epic Beacon · Open"), not from a
#     third size of the OPEN buttons.
#     A hero who joined with this open wears a quiet NEW tag and lands first; shards show the hero's face and his shard
#     bar filling. A tap skips the animation that runs; "Skip all" (open 10) jumps to the finished row, a skipped
#     Legendary still shows his card for a beat. Android "Remove animations" (Motion.reduced): the finished row at once.
#   - TWO DOORS (the Stellar Beacon, 5 Dec 2026; REVIEW-stellar-beacon.md): a two-way switch under the title, Recruit and
#     Stellar, each with its own picture and the beacons held. The foot acts on the open door: its own luck counter,
#     its own OPEN buttons and crystal prices. The tagged beacons (Epic / Legendary tag) are Recruit beacons: their chips
#     sit inside the Recruit door. The Stellar door lights the platform gold-violet; a Stellar open charges violet and
#     beams gold, its card backs edged gold, then the same card ceremonies. The odds sheet has a tab a door.
# Every rule stays in beacons.gd (odds, luck counter, wanted hero, guarantee, daily limits, the gift hero).

const PLATFORM := "res://backdrops/beacon_platform.webp"
const BEAM := "res://fx/beacon_beam.png"
const BURST := "res://fx/pack1/burst_ring.png"
const ART := Vector2(960, 1440)
# where things stand on Luna's platform picture (shares of the picture's width and height)
const DISC := Vector2(0.502, 0.747)      # the cyan ring's centre (measured on the cut picture)
const DISC_R := Vector2(0.286, 0.100)    # the ring's half-width and half-height
const FOOT := Vector2(0.497, 0.735)       # the middle of the disc's top: the beam's foot, where a hero stands
const DOME := Vector2(0.5, 0.246)        # the pylon's cyan dome
const DOME_R := 0.07
const CYAN_BEAM := Color(0.6, 0.94, 1.0)
const VIOLET := Color(0.72, 0.45, 1.0)
const GOLD_BEAM := Color(1.0, 0.78, 0.32)
const STELLAR_RING := Color(0.8, 0.55, 1.0)    # the Stellar door: the platform's idle light and an open's charge (violet)
const STELLAR_BEAM := Color(1.0, 0.85, 0.5)    # ...and its beam (pale gold): gold-violet together
const STELLAR_EDGE := Color(1.0, 0.8, 0.45)    # a Stellar card's back edge
const CARD := Vector2(82, 112)
const GAP := 9.0

var d := {}
var _art: Texture2D
var _beam: Texture2D
var _burst: Texture2D
var _glow: Texture2D
var _bg: Control
var _light: Control
var _scrim: Control
var _fx: Control          # above the dark tray, under the cards: the beams
var _fx_top: Control      # over the cards: a Legendary's burst ring and gold sparks
var _cards_box: Control
var _ui: Control
var _foot: VBoxContainer
var _after: HBoxContainer
var _catcher: Control
var _skip_btn: Button
var _cards: Array = []
var _t := 0.0
# what the light layer draws (_draw_light)
var _charge := 0.0
var _beam_a := 0.0
var _beam_col := CYAN_BEAM
var _beam_x := -1.0       # the beam's middle (screen x; -1 = over the disc)
var _burst_k := -1.0      # 0..1 while a burst ring runs
var _burst_c := Vector2.ZERO   # its middle (the Legendary card's middle)
var _sparks: Array = []   # gold sparks off a Legendary's turn: [pos, vel, age, life]
var _scrim_a := 0.0
# the reveal
var _busy := false
var _skip_one := false
var _skip_all := false
var _tws: Array = []
var _dbg_stop := ""
var _dbg_frac := 0.55     # (a capture holds still this far into its step)
var dbg_animate := false  # (smoke: play the show even headless, to check its steps)
var _last := {}          # the last open: kind, n, how, joined (the after bar's OPEN AGAIN and Done)
var _door := "recruit"   # the open door: "recruit" or "stellar" (Beacons.DOORS)
var _ring_col := Color(0, 0, 0, 0)   # the charge's colour when it is not the beam's (a Stellar open: violet under gold)
var _doors: HBoxContainer          # the two-way switch under the title

# ------------------------------------------------------------------ the rules of the reveal (smoke-checked)
# which ceremony a result gets: "none" (Common, Uncommon), "flash" (Rare), "pop" (Epic; and the open-10's bonus card
# whatever its rarity), "full" (Legendary, even as the bonus)
static func ceremony(item: Dictionary, bonus_last: bool = false) -> String:
	var r := _rarity_of(item)
	if r >= 5:
		return "full"
	if bonus_last or r == 4:
		return "pop"
	if r == 3:
		return "flash"
	return "none"

static func _rarity_of(item: Dictionary) -> int:
	var hid := String(item.get("hero", ""))
	if Heroes.ROSTER.has(hid):
		return Heroes.rarity(hid)
	var key := String(item.get("rarity", "common"))
	for i in Heroes.RARITIES.size():
		if String(Heroes.RARITIES[i].key) == key:
			return i + 1
	return 1

# the cards of an open in the order they land: heroes who joined first, the bonus card last; each
# [item, ceremony, is the bonus card]
static func order(r: Dictionary, n: int) -> Array:
	var items: Array = r.get("items", [])
	var joined: Array = r.get("joined", [])
	var bh := String(r.get("bonus_hero", "")) if n == 10 else ""
	var first: Array = []
	var rest: Array = []
	var last: Array = []
	for it in items:
		var item: Dictionary = it
		var hid := String(item.get("hero", ""))
		if hid == bh and bh != "":
			last.append([item, ceremony(item, true), true])
		elif joined.has(hid):
			first.append([item, ceremony(item), false])
		else:
			rest.append([item, ceremony(item), false])
	return first + rest + last

# Home shows the beacon from its stage of the first-hour ladder (Unlocks "beacon": stage 11, 2026-12-07; it was stage 5,
# or as soon as a beacon was held, which put it beside PLAY in the first minutes), or once one was opened
static func home_open(save: Dictionary) -> bool:
	return Unlocks.open(save, "beacon") or int(Beacons.state(save).opens) > 0

# a beacon is held that can be opened now (the red dot on Home's beacon)
static func can_open(save: Dictionary) -> bool:
	for k in Beacons.KINDS:
		if Beacons.have(save, String(k)) > 0:
			return true
	return false

static func held_all(save: Dictionary) -> int:
	var n := 0
	for k in Beacons.KINDS:
		n += Beacons.have(save, String(k))
	return n

# open the platform from anywhere; `back` = where Back returns: "" Home, "NavStore", "NavGear" (with `hero`)
static func go(from: Node, back: String = "", hero: String = "", door: String = "") -> void:
	var root := from.get_tree().root
	root.set_meta("beacon_back", back)
	if door != "":
		root.set_meta("beacon_door", door)
	if hero != "":
		root.set_meta("beacon_hero", hero)
	elif root.has_meta("beacon_hero"):
		root.remove_meta("beacon_hero")
	UIKit.go(from, "res://beacon_page.tscn")

# ------------------------------------------------------------------ the page
var _back_to := ""
var _back_hero := ""

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var root := get_tree().root
	if root.has_meta("beacon_back"):
		_back_to = String(root.get_meta("beacon_back"))
		root.remove_meta("beacon_back")
	if root.has_meta("beacon_hero"):
		_back_hero = String(root.get_meta("beacon_hero"))
		root.remove_meta("beacon_hero")
	d = Progress.read()
	if root.has_meta("beacon_door"):   # (Sources' "Stellar: 120 crystals" line opens the Stellar door)
		_door = String(root.get_meta("beacon_door"))
		root.remove_meta("beacon_door")
	elif Beacons.held_in(d, "recruit") == 0 and Beacons.held_in(d, "stellar") > 0:   # (only Stellar held: its door)
		_door = "stellar"
	if not Beacons.DOORS.has(_door):
		_door = "recruit"
	_art = load(PLATFORM) if ResourceLoader.exists(PLATFORM) else null
	_beam = load(BEAM) if ResourceLoader.exists(BEAM) else null
	_burst = load(BURST) if ResourceLoader.exists(BURST) else null
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	_glow = gt
	_bg = Control.new()
	_bg.name = "Platform"
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.draw.connect(_draw_bg)
	add_child(_bg)
	_light = Control.new()
	_light.name = "Light"
	_light.set_anchors_preset(Control.PRESET_FULL_RECT)
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = add
	_light.draw.connect(_draw_light)
	add_child(_light)
	_scrim = Control.new()
	_scrim.name = "Scrim"
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scrim.draw.connect(_draw_scrim)
	add_child(_scrim)
	_fx = Control.new()   # (above the tray: a beam behind a card is not dimmed by the tray that helps the row read)
	_fx.name = "Fx"
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add2 := CanvasItemMaterial.new()
	add2.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_fx.material = add2
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_cards_box = Control.new()
	_cards_box.name = "Cards"
	_cards_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cards_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cards_box)
	_fx_top = Control.new()   # (over the cards: the burst ring and the sparks fly off a Legendary card, not behind it)
	_fx_top.name = "FxTop"
	_fx_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add3 := CanvasItemMaterial.new()
	add3.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_fx_top.material = add3
	_fx_top.draw.connect(_draw_fx_top)
	add_child(_fx_top)
	_ui = Control.new()
	_ui.name = "UI"
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_catcher = Control.new()   # while the reveal runs: a tap anywhere skips the animation that runs
	_catcher.name = "SkipCatcher"
	_catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.visible = false
	_catcher.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton and (e as InputEventMouseButton).pressed) or (e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed):
			_skip_one = true)
	add_child(_catcher)
	_skip_btn = UIKit.ghost_button("Skip all", 13)
	_skip_btn.name = "SkipAll"
	_skip_btn.custom_minimum_size = Vector2(120, 44)
	_skip_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_skip_btn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_skip_btn.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_skip_btn.offset_left = -60.0
	_skip_btn.offset_right = 60.0
	_skip_btn.offset_bottom = -22.0
	_skip_btn.offset_top = -66.0
	_skip_btn.pressed.connect(func(): _skip_all = true)
	_catcher.add_child(_skip_btn)
	resized.connect(_relayout)
	_build_ui()
	var mo := UIKit.mo()
	if mo != null:   # the idle glow on the disc and the dome: an ambient loop (parks with the screen)
		mo.ambient(self, func(dt: float):
			if not _busy:   # (while the reveal runs, _process keeps the time)
				_t += dt
				_light.queue_redraw(), func(): pass)
	UIKit.enter(self)

func _process(delta: float) -> void:
	if _busy:   # (the reveal draws every frame; the idle glow runs as an ambient loop and parks)
		_t += delta
		var i := _sparks.size() - 1
		while i >= 0:
			var s: Array = _sparks[i]
			s[2] = float(s[2]) + delta
			if float(s[2]) >= float(s[3]):
				_sparks.remove_at(i)
			else:
				var v: Vector2 = s[1]
				v = v * (1.0 - 1.6 * delta) + Vector2(0, 220.0 * delta)   # (they slow and fall a little)
				s[1] = v
				var p: Vector2 = s[0]
				s[0] = p + v * delta
			i -= 1
		_light.queue_redraw()
		_scrim.queue_redraw()
		_fx.queue_redraw()
		_fx_top.queue_redraw()

# ------------------------------------------------------------------ where things are on screen
# Luna's picture covers the screen, lifted a little so the disc sits above the bottom quiet zone
func art_rect() -> Rect2:
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	var s := maxf(w / ART.x, h / ART.y)
	var aw := ART.x * s
	var ah := ART.y * s
	var y := clampf(h * 0.67 - DISC.y * ah, -h * 0.075, 0.0)
	return Rect2((w - aw) * 0.5, y, aw, ah)

func _at(share: Vector2) -> Vector2:
	var r := art_rect()
	return r.position + share * r.size

func foot_pos() -> Vector2:
	return _at(FOOT)

# the middle of the card area (between the header and the bottom zone)
func _rows_mid() -> float:
	return clampf(size.y * 0.47, 250.0, size.y - 330.0)

func _draw_bg() -> void:
	var w := size.x
	var h := size.y
	_bg.draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.06))
	if _art != null:
		_bg.draw_texture_rect(_art, art_rect(), false)
	if _door == "stellar":   # the Stellar door: her cyan ring and dome lit violet (light over her picture, nothing redrawn)
		var ar := art_rect()
		var disc := ar.position + DISC * ar.size
		var rr := DISC_R * ar.size
		var pts := _ellipse(disc, rr)
		_bg.draw_polyline(pts, Color(STELLAR_RING, 0.22), 18.0, true)
		_bg.draw_polyline(pts, Color(STELLAR_RING.lerp(Color.WHITE, 0.1), 0.85), 7.0, true)
		_bg.draw_polyline(pts, Color(1.0, 0.86, 0.55, 0.9), 2.0, true)   # (a thin gold line in its middle: gold-violet)
		var dome := ar.position + DOME * ar.size
		var dr := DOME_R * ar.size.x * 1.15
		_bg.draw_texture_rect(_glow, Rect2(dome - Vector2(dr, dr), Vector2(dr, dr) * 2.0), false, Color(STELLAR_RING, 0.75))
	# the quiet zones: the top and the bottom sink into the dark, so the words read (rule 7: depth, not a flat band)
	var top_h := 160.0 + SafeAreaMargin.top_inset(get_viewport())   # (the title and the two doors under it)
	_bg.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, top_h), Vector2(0, top_h)]),
		PackedColorArray([Color(0.01, 0.02, 0.05, 0.85), Color(0.01, 0.02, 0.05, 0.85), Color(0.01, 0.02, 0.05, 0.0), Color(0.01, 0.02, 0.05, 0.0)]))
	var b0 := h - 250.0
	_bg.draw_polygon(PackedVector2Array([Vector2(0, b0), Vector2(w, b0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([Color(0.01, 0.02, 0.05, 0.0), Color(0.01, 0.02, 0.05, 0.0), Color(0.01, 0.02, 0.05, 0.94), Color(0.01, 0.02, 0.05, 0.94)]))

func _ellipse(c: Vector2, r: Vector2, n: int = 72) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts

# the platform's idle light: cyan at the Recruit door, violet at the Stellar door
func idle_col() -> Color:
	return STELLAR_RING if _door == "stellar" else CYAN_BEAM

func _draw_light() -> void:
	var ar := art_rect()
	var disc := ar.position + DISC * ar.size
	var rr := DISC_R * ar.size
	var calm := _reduced()
	var breathe := 0.0 if calm else sin(_t * 1.7) * 0.5 + 0.5
	# the ring: alive while idle, brighter as the charge gathers
	var ring_k := 0.22 + 0.14 * breathe + 1.1 * _charge
	var idle := idle_col()
	var rc := ((_ring_col if _ring_col.a > 0.0 else _beam_col) if _charge > 0.01 else idle)
	var pts := _ellipse(disc, rr)
	_light.draw_polyline(pts, Color(rc, 0.10 * ring_k), 14.0, true)
	_light.draw_polyline(pts, Color(rc, 0.22 * ring_k), 6.0, true)
	_light.draw_polyline(pts, Color(rc, 0.55 * minf(ring_k, 1.4)), 2.0, true)
	# the dome on the pylon
	var dome := ar.position + DOME * ar.size
	var dr := DOME_R * ar.size.x * (2.4 + 0.25 * breathe + 1.2 * _charge)
	_light.draw_texture_rect(_glow, Rect2(dome - Vector2(dr, dr), Vector2(dr, dr) * 2.0), false, Color(idle, 0.22 + 0.12 * breathe + 0.35 * _charge))
	# the charge: light gathers on the disc, specks run in from the ring
	if _charge > 0.01:
		var gs := Vector2(rr.x * (0.5 + 0.9 * _charge), rr.y * (0.7 + 1.6 * _charge))
		_light.draw_texture_rect(_glow, Rect2(disc - gs, gs * 2.0), false, Color(rc, 0.85 * _charge))
		var core := Vector2(rr.x, rr.x) * 0.22 * _charge
		_light.draw_texture_rect(_glow, Rect2(disc - core, core * 2.0), false, Color(1, 1, 1, 0.7 * _charge))
		for i in 18:
			var a := TAU * float(i) / 18.0 + _t * 0.6
			var ph := fposmod(_t * 1.4 + float(i) * 0.37, 1.0)
			var p := disc + Vector2(cos(a) * rr.x, sin(a) * rr.y) * (1.0 - ph)
			_light.draw_circle(p, 2.2, Color(rc, _charge * (1.0 - ph) * 0.9))

# the beam (Luna's white column, tinted, its bright foot on the disc), the burst ring and the gold sparks: drawn above the
# dark tray behind the row, so a beam behind a popped card keeps its light
func _draw_fx() -> void:
	var ar := art_rect()
	if _beam_a > 0.01 and _beam != null:
		var foot := ar.position + FOOT * ar.size
		var bx := foot.x if _beam_x < 0.0 else _beam_x
		var bw := ar.size.x * 0.34
		var bh := foot.y + 40.0
		var br := Rect2(bx - bw * 0.5, foot.y + bh * 0.06 - bh, bw, bh)
		_fx.draw_texture_rect(_beam, br, false, Color(_beam_col, _beam_a))
		_fx.draw_texture_rect(_beam, br.grow_individual(-bw * 0.22, 0, -bw * 0.22, 0), false, Color(1, 1, 1, _beam_a * 0.35))
		var fs := Vector2(bw * 0.9, bw * 0.32)
		_fx.draw_texture_rect(_glow, Rect2(Vector2(bx, foot.y) - fs, fs * 2.0), false, Color(_beam_col, _beam_a * 0.8))

# a Legendary's burst ring and gold sparks, over the cards (they fly off his card)
func _draw_fx_top() -> void:
	if _burst_k >= 0.0 and _burst != null:
		var bs := CARD.y * LEG_SCALE * (0.75 + 1.4 * _burst_k)
		var a := 1.0 - _burst_k * _burst_k
		_fx_top.draw_texture_rect(_burst, Rect2(_burst_c - Vector2(bs, bs) * 0.5, Vector2(bs, bs)), false, Color(GOLD_BEAM, a))
		_fx_top.draw_texture_rect(_burst, Rect2(_burst_c - Vector2(bs, bs) * 0.4, Vector2(bs, bs) * 0.8), false, Color(1, 1, 1, a * 0.4))
	for s in _sparks:
		var sp: Array = s
		var k := 1.0 - float(sp[2]) / float(sp[3])
		var p: Vector2 = sp[0]
		var v: Vector2 = sp[1]
		var gs := 8.0 * (0.5 + 0.5 * k)
		_fx_top.draw_texture_rect(_glow, Rect2(p - Vector2(gs, gs), Vector2(gs, gs) * 2.0), false, Color(GOLD_BEAM, 0.8 * k))
		_fx_top.draw_line(p - v * 0.03, p, Color(1.0, 0.9, 0.55, k), 2.0, true)   # (a short streak behind each)
		_fx_top.draw_circle(p, 1.8 * (0.5 + 0.5 * k), Color(1.0, 0.97, 0.85, k))

# gold sparks thrown off the edge of a turning Legendary card (centre `c`)
func _spark_burst(c: Vector2) -> void:
	_sparks.clear()
	var half := CARD * LEG_SCALE * 0.5
	for i in 40:
		var a := TAU * float(i) / 40.0 + randf_range(-0.1, 0.1)
		var dir := Vector2(cos(a), sin(a))
		var sp := randf_range(240.0, 560.0)
		_sparks.append([c + Vector2(dir.x * half.x, dir.y * half.y) * randf_range(0.85, 1.05), dir * sp, 0.0, randf_range(0.6, 1.2)])

func _draw_scrim() -> void:
	if _scrim_a <= 0.01:
		return
	# a soft dark tray behind the cards, so they read over the pylon (darker in the middle, fading out to the sides)
	var mid := _rows_mid()
	var h := 420.0
	var top := mid - h * 0.5
	var col := Color(0.01, 0.02, 0.05, 0.62 * _scrim_a)
	var clear := Color(col, 0.0)
	_scrim.draw_polygon(PackedVector2Array([Vector2(0, top - 40), Vector2(size.x, top - 40), Vector2(size.x, top + 30), Vector2(0, top + 30)]),
		PackedColorArray([clear, clear, col, col]))
	_scrim.draw_rect(Rect2(0, top + 30, size.x, h - 60), col)
	_scrim.draw_polygon(PackedVector2Array([Vector2(0, top + h - 30), Vector2(size.x, top + h - 30), Vector2(size.x, top + h + 40), Vector2(0, top + h + 40)]),
		PackedColorArray([col, col, clear, clear]))

func _relayout() -> void:
	_bg.queue_redraw()
	_light.queue_redraw()
	_scrim.queue_redraw()
	_fx.queue_redraw()
	_fx_top.queue_redraw()
	_place_slots()   # (first the new slots, then the cards onto them: the other way round left them on the old ones)
	if not _busy:
		for c in _cards:
			var bc := c as BCard
			if is_instance_valid(bc):
				bc.position = bc.slot

# ------------------------------------------------------------------ the quiet zones
func _build_ui() -> void:
	for c in _ui.get_children():
		_ui.remove_child(c)
		c.queue_free()
	d = Progress.read()
	var top := MarginContainer.new()
	top.name = "Top"
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	for m in ["margin_left", "margin_right"]:
		top.add_theme_constant_override(m, UIKit.SIDE)
	top.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	_ui.add_child(top)
	var cry := UIKit.amount(UIKit.ic("ic_crystal", "ui_crystal"), int(d.get("crystals", 0)), UIKit.CYAN)
	cry.name = "Crystals"
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tv)
	tv.add_child(UIKit.page_header("RECRUIT", _on_back, cry))
	_doors = HBoxContainer.new()   # THE TWO DOORS: Recruit and Stellar
	_doors.name = "DoorTabs"
	_doors.alignment = BoxContainer.ALIGNMENT_CENTER
	_doors.add_theme_constant_override("separation", 8)
	tv.add_child(_doors)
	_fill_doors()
	var bot := MarginContainer.new()
	bot.name = "Bottom"
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for m in ["margin_left", "margin_right"]:
		bot.add_theme_constant_override(m, UIKit.SIDE)
	bot.add_theme_constant_override("margin_bottom", 18)
	_ui.add_child(bot)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	bot.add_child(stack)
	_foot = VBoxContainer.new()
	_foot.name = "Foot"
	_foot.add_theme_constant_override("separation", 8)
	stack.add_child(_foot)
	_after = HBoxContainer.new()
	_after.name = "After"
	_after.add_theme_constant_override("separation", 8)
	_after.visible = false
	stack.add_child(_after)
	_fill_foot()

# the two doors: a tab each with its beacon's picture, its name and the beacons held in it; the open one lit in its
# colour (Recruit cyan, Stellar gold), the other quiet. A tap opens that door (the foot, the light).
func _fill_doors() -> void:
	if _doors == null:
		return
	for c in _doors.get_children():
		_doors.remove_child(c)
		c.queue_free()
	for dr in Beacons.DOORS:
		var door := String(dr)
		var on := door == _door
		var col: Color = STELLAR_EDGE if door == "stellar" else CYAN_BEAM
		var held := Beacons.held_in(d, door)
		var b := TapButton.new()
		b.name = "Door_" + door
		b.text = Beacons.door_name(door) + (("  %d" % held) if held > 0 else "")
		b.add_theme_font_override("font", UIKit.title_font())
		b.add_theme_font_size_override("font_size", 15)
		b.icon = Beacons.door_icon(door)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", 30)
		b.add_theme_constant_override("h_separation", 8)
		b.custom_minimum_size = Vector2(160, 48)
		var fill := Color(col.r * 0.22 + 0.02, col.g * 0.22 + 0.03, col.b * 0.22 + 0.06, 0.94) if on else Color(0.03, 0.04, 0.08, 0.82)
		var sb := UIKit.box(fill, Color(col, 0.95 if on else 0.28), 24, 2 if on else 1)
		sb.content_margin_left = 10
		sb.content_margin_right = 16
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		if on:
			sb.shadow_color = Color(col, 0.35)
			sb.shadow_size = 8
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(cn, col.lightened(0.35) if on else UIKit.SOFT)
		if not on:
			b.modulate = Color(1, 1, 1, 0.85)
		UIKit.press_fx(b)
		b.pressed.connect(func(): _set_door(door))
		_doors.add_child(b)

func _set_door(door: String) -> void:
	if _busy or door == _door or not Beacons.DOORS.has(door):
		return
	_door = door
	Sfx.play("tap")
	_fill_doors()
	_fill_foot()
	_bg.queue_redraw()
	_light.queue_redraw()

func _fill_foot() -> void:
	for c in _foot.get_children():
		_foot.remove_child(c)
		c.queue_free()
	d = Progress.read()
	_fill_doors()
	var kind := Beacons.kind_of(_door)
	# the edge row: the wanted hero (left), the luck counter and Odds (right)
	var edge := HBoxContainer.new()
	edge.name = "EdgeRow"
	edge.add_theme_constant_override("separation", 6)
	var w := Beacons.wanted(d)
	var wb := UIKit.ghost_button(("Wanted: %s" % String(Heroes.ROSTER[w].name)) if w != "" else "Pick wanted", 12)
	wb.name = "WantedButton"
	wb.icon = Rewards.hero_face(w) if w != "" else UIKit.ic("mat_shard", "ic_shard")
	wb.add_theme_constant_override("icon_max_width", 22)   # (not expand_icon: a button as wide as its words then has no room left for the face)
	wb.custom_minimum_size = Vector2(0, 44)
	if w != "":
		for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
			wb.add_theme_color_override(cn, Heroes.rarity_color(w).lightened(0.25))
	wb.pressed.connect(_odds_sheet)
	edge.add_child(wb)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_child(sp)
	var left := Beacons.luck_left(d, _door)   # (each door its OWN luck counter)
	var luck := UIKit.label(Beacons.luck_line(d, _door), 12, UIKit.GOLD if left <= 10 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)   # ("Legendary in 7: Ember" when the wanted hero is Legendary: the whole result is his)
	luck.name = "LuckLine"
	luck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	edge.add_child(luck)
	var ob := UIKit.ghost_button("Odds", 12)
	ob.name = "OddsButton"
	ob.custom_minimum_size = Vector2(64, 44)
	ob.pressed.connect(_odds_sheet)
	edge.add_child(ob)
	_foot.add_child(edge)
	if _door == "recruit" and Beacons.guarantee_due(d):   # the stage-20 open-10 (plan section 7; Recruit Beacons only)
		var gl := UIKit.label("Open 10: an Uncommon hero, guaranteed", 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		gl.name = "GuaranteeLine"
		_foot.add_child(gl)
	# the beacons held; beside them (Recruit door), a tagged beacon you hold as its own small chip ("Epic Beacon · Open")
	var held := Beacons.have(d, kind)
	# (a flow line: with an Epic AND a Legendary tag held the three no longer fit 480 wide side by side, so the last
	# chip goes to a second line instead of pushing the foot off the screen)
	var line := HFlowContainer.new()
	line.name = "HeldLine"
	line.alignment = FlowContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("h_separation", 14)
	line.add_theme_constant_override("v_separation", 6)
	var hrow := UIKit.iconed(Beacons.door_icon(_door), "%d held" % held if held > 0 else "None held", 14, UIKit.TEXT if held > 0 else UIKit.SOFT, 24.0)
	hrow.name = "Held"
	hrow.alignment = BoxContainer.ALIGNMENT_CENTER
	hrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(hrow)
	if _door == "recruit":   # (the tags are Recruit Beacons: inside the Recruit door, never a third thing)
		for tk in ["beacon_e", "beacon_l"]:
			var k := String(tk)
			var n := Beacons.have(d, k)
			if n > 0:
				line.add_child(_tag_chip(k, n))
	line.add_child(_marks_chip())   # THE MARKS SHOP (the beacon bundle): the Marks held, a tap opens the shop
	_foot.add_child(line)
	# OPEN and OPEN 10: the gold one is the best open you can do now. THE BELGIUM RULE (fair.gd): where crystals may not
	# buy a random result, an open you cannot pay with beacons held is not offered at all, and one short line says why
	var blocked := Fair.paid_random_blocked(d)
	var gold_ten := held >= 10 or (held == 0 and Beacons.why_not(d, kind, 10, "crystals") == "")
	var gold_one := not gold_ten and (held >= 1 or Beacons.why_not(d, kind, 1, "crystals") == "")
	var row := HBoxContainer.new()
	row.name = "OpenRow"
	row.add_theme_constant_override("separation", 8)
	var money := HBoxContainer.new()   # the real-money price under a crystal price (fair.gd; only while crystals are sold)
	money.name = "MoneyRow"
	money.add_theme_constant_override("separation", 8)
	for n in [1, 10]:
		if blocked and held < n:
			continue
		var b := _open_button(n, held, gold_ten if n == 10 else gold_one, kind)
		b.name = "BeaconOpen%d" % n
		row.add_child(b)
		var mt := Fair.money_text(Beacons.price(n, kind)) if held < n and b.text != "Tomorrow" else ""
		var ml := UIKit.label(mt, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		money.add_child(ml)
	if row.get_child_count() > 0:
		_foot.add_child(row)
	var any_money := false
	for ml in money.get_children():
		any_money = any_money or (ml as Label).text != ""
	if any_money:
		_foot.add_child(money)
	else:
		money.free()
	if blocked and held < 10:
		var bl := UIKit.label(Fair.BLOCK_TEXT, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		bl.name = "RegionLine"
		_foot.add_child(bl)
	_paint_crystals()

# the Marks held, as a small chip beside the beacons held: a tap opens the Marks shop
func _marks_chip() -> Button:
	var b := UIKit.ghost_button("%d %s" % [Beacons.marks(d), Beacons.MARKS_NAME], 12)
	b.name = "MarksButton"
	b.icon = marks_icon()
	b.add_theme_constant_override("icon_max_width", 20)
	b.custom_minimum_size = Vector2(0, 40)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_marks_sheet)
	return b

# the pictures of the two shop currencies (stand-ins until Luna paints them: REVIEW-fairplay-beacons.md)
static func marks_icon() -> Texture2D:
	return UIKit.ic("beacon_mark", "mat_token")

static func dust_icon() -> Texture2D:
	return UIKit.ic("star_dust", "q_star")

# a tagged beacon you hold: a small chip of its own in its tag's colour (the beacon with its tag, "Epic Beacon · Open"),
# so it never reads as a third size of the OPEN buttons
func _tag_chip(k: String, n: int) -> Button:
	var col := Beacons.tag_color(k)
	var tx := "%s Beacon%s  ·  Open" % [Beacons.tag_text(k), (" x%d" % n) if n > 1 else ""]
	var b := TapButton.new()
	b.name = "Open_" + k
	b.text = tx
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_font_override("font", UIKit.title_font())
	var sn := UIKit.box(Color(col.r * 0.16 + 0.02, col.g * 0.16 + 0.03, col.b * 0.16 + 0.06, 0.92), Color(col, 0.75), 22, 1)
	var sp := UIKit.box(Color(col.r * 0.3 + 0.03, col.g * 0.3 + 0.04, col.b * 0.3 + 0.08, 0.96), Color(col, 1.0), 22, 1)
	for s in [sn, sp]:
		var st := s as StyleBoxFlat
		st.content_margin_left = 6
		st.content_margin_right = 14
		st.content_margin_top = 4
		st.content_margin_bottom = 4
	b.add_theme_stylebox_override("normal", sn)
	b.add_theme_stylebox_override("hover", sn)
	b.add_theme_stylebox_override("pressed", sp)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(cn, col.lightened(0.3))
	b.icon = _tag_icon(k)
	b.add_theme_constant_override("icon_max_width", 26)
	b.add_theme_constant_override("h_separation", 6)
	b.custom_minimum_size = Vector2(0, 44)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIKit.press_fx(b)
	b.pressed.connect(func(): _open(k, 1, "have"))
	return b

# the tag's icon: Luna's beacon with a small tag of its rarity's colour hung on its corner (code tints only; her picture
# is not redrawn)
var _tag_icons := {}
func _tag_icon(k: String) -> Texture2D:
	if _tag_icons.has(k):
		return _tag_icons[k]
	var base := Beacons.icon()
	if base == null:
		return null
	var img := base.get_image()
	if img == null:
		return base
	if img.is_compressed():
		img.decompress()
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var sz := 96
	img.resize(int(float(sz) * float(img.get_width()) / maxf(float(img.get_height()), 1.0)), sz, Image.INTERPOLATE_BILINEAR)
	var col := Beacons.tag_color(k)
	var w := img.get_width()
	var h := img.get_height()
	# the tag: a small rounded diamond of its colour, a dark edge, low on the right
	var c := Vector2(float(w) * 0.78, float(h) * 0.78)
	var rad := float(h) * 0.17
	for y in h:
		for x in w:
			var dd := absf(float(x) - c.x) + absf(float(y) - c.y)
			if dd <= rad + 3.0:
				var px: Color = Color(0.02, 0.03, 0.06, 1.0) if dd > rad else col.lerp(Color.WHITE, clampf(0.35 - (float(y) - c.y + rad) / (rad * 4.0), 0.0, 0.35))
				img.set_pixel(x, y, px)
	var t := ImageTexture.create_from_image(img)
	_tag_icons[k] = t
	return t

func _paint_crystals() -> void:
	var cl := _ui.find_child("Crystals", true, false) as HBoxContainer
	if cl == null or cl.get_child_count() == 0:
		return
	var l := cl.get_child(cl.get_child_count() - 1) as Label
	if l != null:
		l.text = UIKit.num(int(Progress.read().get("crystals", 0)))

# OPEN (held), or its crystal price ("50" / "10 · 450"); the number in red when it cannot be paid, "Tomorrow" when
# today's limit is used
func _open_button(n: int, held: int, gold: bool, kind: String = "beacon") -> Button:
	var b: Button
	if held >= n:
		var tx := "OPEN" if n == 1 else "OPEN 10"
		b = UIKit.gold_button(tx, 17) if gold else UIKit.teal_button(tx, 16)
		b.pressed.connect(func(): _open(kind, n, "have"))
	else:
		var why := Beacons.why_not(d, kind, n, "crystals")
		var tomorrow := why == "Back tomorrow"
		var tx := "Tomorrow" if tomorrow else ("OPEN  ·  %d" % Beacons.price(n, kind) if n == 1 else "OPEN 10  ·  %d" % Beacons.price(n, kind))
		b = UIKit.gold_button(tx, 16) if gold else UIKit.teal_button(tx, 15)
		if not tomorrow:
			b.icon = UIKit.ic("ic_crystal", "ui_crystal")
			b.add_theme_constant_override("icon_max_width", 18)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if why != "" and not gold:
			for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(cn, UIKit.SOFT if tomorrow else UIKit.RED)
		b.pressed.connect(func(): _buy_open(n, kind))
	b.add_theme_font_override("font", UIKit.title_font())
	b.custom_minimum_size = Vector2(0, 54)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

# crystals: today's price and limit (Beacons.why_not), and a question before anything is spent
func _buy_open(n: int, kind: String = "beacon") -> void:
	var why := Beacons.why_not(Progress.read(), kind, n, "crystals")
	if why != "":
		Sfx.play("locked")
		UIKit.toast(self, why)
		return
	if DisplayServer.get_name() != "headless" and not DevTools.on:
		var nm := Beacons.door_name(Beacons.door_of(kind))
		var pr := Beacons.price(n, kind)
		var yes: bool = await UIKit.confirm(self, "Open %s?" % (("10 %s Beacons" % nm) if n == 10 else ("a %s Beacon" % nm)), "%s crystals%s" % [UIKit.num(pr), Fair.suffix(pr)], "Open", "Cancel", UIKit.ic("ic_crystal", "ui_crystal"))
		if not yes or not is_inside_tree():
			return
	_open(kind, n, "crystals")

# ------------------------------------------------------------------ opening
func _open(kind: String, n: int, how: String) -> void:
	if _busy:
		return
	d = Progress.read()
	var r := Beacons.open(d, kind, n, how)
	if r.has("why"):
		Sfx.play("locked")
		UIKit.toast(self, String(r.why))
		return
	Sfx.play("buy")
	Progress.write(d)
	_last = {"kind": kind, "n": n, "how": how, "joined": Array(r.get("joined", []))}
	await reveal(r, n, d)

# THE REVEAL of an open's result `r` (Beacons.open) on save `sv` (the save after the open)
func reveal(r: Dictionary, n: int, sv: Dictionary) -> void:
	_busy = true
	if UIKit.mo() != null:
		UIKit.mo().hold(self)   # (the full frame rate while the show runs)
	_skip_one = false
	_skip_all = _reduced() or (DisplayServer.get_name() == "headless" and not dbg_animate)
	_clear_cards()
	_foot.visible = false
	if _doors != null:
		_doors.visible = false   # (the doors wait with the foot: no switching mid-show)
	_after.visible = false
	_catcher.visible = true
	_skip_btn.visible = n > 1
	var stellar := String(_last.get("kind", "beacon")) == "stellar"
	var list := order(r, n)
	for e in list:
		var c := BCard.new()
		c.page = self
		c.item = e[0]
		c.cer = String(e[1])
		c.bonus = bool(e[2])
		c.info = Rewards.detail(c.item, sv)
		c.joined = Array(r.get("joined", [])).has(String(Dictionary(e[0]).get("hero", "")))
		c.size = CARD
		c.pivot_offset = CARD * 0.5
		c.modulate.a = 0.0
		if stellar:
			c.back_edge = STELLAR_EDGE   # (a Stellar card's back: a gold edge)
		_cards_box.add_child(c)
		_cards.append(c)
	_place_slots(n)
	for c in _cards:
		(c as BCard).position = (c as BCard).slot
	# 1. ONE charge and ONE beam for the whole open (a Stellar open: a violet charge, a gold beam)
	_beam_col = STELLAR_BEAM if stellar else CYAN_BEAM
	_ring_col = STELLAR_RING if stellar else Color(0, 0, 0, 0)
	_beam_x = -1.0
	if not _skip_all:
		Sfx.play("upgrade", 0.9)
		_tl(self, "_charge", 1.0, 0.9, MotionT.EMPH_ACCEL)
	await _hold(0.9, "charge")
	if not _skip_all:
		Sfx.play("gem", 1.1)
		_tl(self, "_beam_a", 1.0, 0.16, MotionT.EMPH_DECEL)
	await _hold(0.3, "beam")
	_ring_col = Color(0, 0, 0, 0)   # (from here the pops and the Legendary light in their own colours)
	_tl(self, "_charge", 0.0, 0.35, MotionT.STANDARD)
	_tl(self, "_beam_a", 0.0, 0.4, MotionT.STANDARD)
	_tl(self, "_scrim_a", 1.0, 0.3, MotionT.STANDARD)
	# 2. the cards, left to right
	for i in _cards.size():
		var c := _cards[i] as BCard
		if not is_inside_tree():
			return
		if c.cer == "full":
			await _legend(c)
			continue
		if c.cer == "pop":
			await _hold(0.12, "before_pop")   # (the line pauses)
			await _pop(c)
			continue
		_land(c)
		await _hold(0.075, "stagger")
	await _hold(0.35, "settle")
	_finish_tweens()
	_charge = 0.0
	_beam_a = 0.0
	_burst_k = -1.0
	_sparks.clear()
	_scrim_a = 1.0
	_scrim.queue_redraw()
	_fx.queue_redraw()
	_fx_top.queue_redraw()
	_light.queue_redraw()
	for c in _cards:
		var bc := c as BCard
		bc.modulate.a = 1.0
		bc.flip = 1.0
		bc.scale = Vector2.ONE * bc.rest_scale
		bc.position = bc.slot
		bc.z_index = 0
		bc.bar_k = 1.0
		bc.shine = -1.0
		bc.flash = 0.0
		bc.back_edge = BCard.EDGE
		bc.queue_redraw()
	_busy = false
	if UIKit.mo() != null:
		UIKit.mo().release(self)
	_catcher.visible = false
	_show_after()

# the slots: rows of five, centred; an open-10's bonus card alone on the last row; one card (open 1) bigger
func _place_slots(n: int = -1) -> void:
	var cnt := _cards.size()
	if cnt == 0:
		return
	if n < 0:
		n = int(_last.get("n", 10))
	var bonus := n == 10 and (_cards[cnt - 1] as BCard).bonus and cnt > 1
	var rows: Array = []   # each an array of indices
	var reg := cnt - 1 if bonus else cnt
	var i := 0
	while i < reg:
		var rw: Array = []
		for k in 5:
			if i < reg:
				rw.append(i)
				i += 1
		rows.append(rw)
	if bonus:
		rows.append([cnt - 1])
	var big := cnt == 1
	var cs := CARD * (1.5 if big else 1.0)
	var total_h := float(rows.size()) * cs.y + float(rows.size() - 1) * 12.0
	var y0 := _rows_mid() - total_h * 0.5
	for ri in rows.size():
		var rw: Array = rows[ri]
		var row_w := float(rw.size()) * cs.x + float(rw.size() - 1) * GAP
		var x0 := (size.x - row_w) * 0.5
		for k in rw.size():
			var c := _cards[int(rw[k])] as BCard
			c.slot = Vector2(x0 + float(k) * (cs.x + GAP), y0 + float(ri) * (cs.y + 12.0)) + (cs - CARD) * 0.5
			c.rest_scale = 1.5 if big else 1.0

# a card lands as its back and turns over; a Rare turns over brighter; the shard bar fills after (the card runs its
# own short timeline: BCard.land)
func _land(c: BCard) -> void:
	if _skip_all:
		c.finish_land()
		return
	c.land(_cards.find(c))

# where a big card stands while it is shown: its top-left (CARD sized; it grows round its middle), over the disc's middle
func _show_pos() -> Vector2:
	return Vector2(foot_pos().x, _rows_mid()) - CARD * 0.5

const POP_SCALE := 2.1     # an Epic shown in the middle
const LEG_SCALE := 2.5     # a Legendary shown LARGE

# EPIC (and the open-10's bonus card): the line pauses; the card rises face down from the disc to the middle over a
# violet beam, turns over with a shine sweep, holds about 1 s (or a tap), then takes its place in the row
func _pop(c: BCard) -> void:
	if _skip_all:
		c.finish_land()
		return
	var mid := _show_pos()
	var disc := _at(DISC) - CARD * 0.5
	_beam_col = VIOLET
	_beam_x = -1.0
	c.z_index = 10
	c.flip = 0.0
	c.bar_k = 0.0
	c.shine = -1.0
	c.back_edge = VIOLET
	c.position = disc
	c.scale = Vector2.ONE * 0.55
	c.modulate.a = 0.0
	Sfx.play("card", 0.8)
	_tl(self, "_beam_a", 0.95, 0.22, MotionT.EMPH_DECEL)
	_tl(self, "_charge", 0.4, 0.22, MotionT.EMPH_DECEL)
	_tl(c, "modulate:a", 1.0, 0.12, MotionT.STANDARD)
	_tl(c, "position", mid, 0.38, MotionT.EMPH_DECEL)
	_tl(c, "scale", Vector2.ONE * POP_SCALE, 0.38, MotionT.EMPH_DECEL)
	await _hold(0.38, "pop_rise")
	# it turns over, then the shine runs across it
	Sfx.play("reveal_rare" if Sfx.DEFS.has("reveal_rare") else "reveal", 1.0)
	Sfx.buzz(14)
	_tl(c, "flip", 1.0, 0.24, MotionT.STANDARD)
	await _hold(0.24, "pop_flip")
	c.flip = 1.0
	c.flash = 0.7
	_tl(c, "flash", 0.0, 0.4, MotionT.STANDARD)
	c.shine = 0.0
	_tl(c, "shine", 1.0, 0.55, MotionT.STANDARD)
	_tl(c, "bar_k", 1.0, 0.5, MotionT.STANDARD)
	await _hold(0.95, "pop_hold")
	# to its place in the row
	c.shine = -1.0
	c.flash = 0.0
	c.bar_k = 1.0
	_tl(c, "position", c.slot, 0.22, MotionT.STANDARD)
	_tl(c, "scale", Vector2.ONE * c.rest_scale, 0.22, MotionT.STANDARD)
	_tl(self, "_beam_a", 0.0, 0.25, MotionT.STANDARD)
	_tl(self, "_charge", 0.0, 0.25, MotionT.STANDARD)
	await _hold(0.22, "pop_back")
	c.z_index = 0
	c.back_edge = BCard.EDGE

# LEGENDARY: the bigger show, still only a card. The row dims, the disc charges (the ring brightens), a GOLD beam; the
# card comes down INSIDE the beam face down, turns over with a burst ring and gold sparks, holds LARGE for a beat, then
# joins the row
func _legend(c: BCard) -> void:
	var mid := _show_pos()
	if _skip_all:   # skipped: his card still shows for a beat (in his gold light) before the row
		_finish_tweens()
		c.finish_land()
		c.z_index = 10
		c.position = mid
		c.scale = Vector2.ONE * LEG_SCALE
		_beam_col = GOLD_BEAM
		_beam_x = -1.0
		_beam_a = 0.8
		await _beat(0.7)
		_beam_a = 0.0
		c.position = c.slot
		c.scale = Vector2.ONE * c.rest_scale
		c.z_index = 0
		return
	var others: Array = []
	for o in _cards:
		if o != c and (o as BCard).modulate.a > 0.0:
			others.append(o)
	for o in others:
		(o as BCard).settle_face()   # (a card still landing would keep setting its own alpha)
		_tl(o, "modulate:a", 0.2, 0.25, MotionT.STANDARD)
	_tl(self, "_scrim_a", 0.55, 0.3, MotionT.STANDARD)
	# the disc charges
	_beam_col = GOLD_BEAM
	_beam_x = -1.0
	Sfx.play("upgrade", 0.8)
	_tl(self, "_charge", 1.0, 0.7, MotionT.EMPH_ACCEL)
	await _hold(0.7, "leg_charge")
	# the gold beam, and his card coming down inside it, face down
	Sfx.play("merge", 0.9)
	Sfx.buzz(20)
	_tl(self, "_beam_a", 1.0, 0.18, MotionT.EMPH_DECEL)
	_tl(self, "_charge", 0.55, 0.6, MotionT.STANDARD)
	c.z_index = 10
	c.flip = 0.0
	c.bar_k = 0.0
	c.shine = -1.0
	c.back_edge = GOLD_BEAM
	c.position = mid - Vector2(0, clampf(size.y * 0.26, 160.0, 280.0))
	c.scale = Vector2.ONE * (LEG_SCALE * 0.7)
	c.modulate.a = 0.0
	_tl(c, "modulate:a", 1.0, 0.2, MotionT.STANDARD)
	_tl(c, "position", mid, 0.8, MotionT.EMPH_DECEL)
	_tl(c, "scale", Vector2.ONE * LEG_SCALE, 0.8, MotionT.EMPH_DECEL)
	await _hold(0.8, "leg_descend")
	# it turns over: a burst ring and gold sparks off its middle
	c.position = mid
	c.scale = Vector2.ONE * LEG_SCALE
	Sfx.play("unlock")
	Sfx.buzz(30)
	_burst_c = mid + CARD * 0.5
	_burst_k = 0.0
	_tl(self, "_burst_k", 1.0, 0.7, MotionT.EMPH_DECEL)
	_spark_burst(_burst_c)
	_tl(c, "flip", 1.0, 0.26, MotionT.STANDARD)
	await _hold(0.5, "leg_flip")
	c.flip = 1.0
	c.flash = 0.8
	_tl(c, "flash", 0.0, 0.5, MotionT.STANDARD)
	c.shine = 0.0
	_tl(c, "shine", 1.0, 0.6, MotionT.STANDARD)
	_tl(c, "bar_k", 1.0, 0.5, MotionT.STANDARD)
	_tl(self, "_charge", 0.0, 0.6, MotionT.STANDARD)
	await _hold(1.2, "leg_card")
	if _skip_all:   # (Skip all during his ceremony: his card still shows for a beat before the row, as when skipped before it)
		await _beat(0.7)
	# he joins the row
	c.shine = -1.0
	c.flash = 0.0
	c.bar_k = 1.0
	_burst_k = -1.0
	_tl(self, "_beam_a", 0.0, 0.3, MotionT.STANDARD)
	_tl(c, "position", c.slot, 0.26, MotionT.STANDARD)
	_tl(c, "scale", Vector2.ONE * c.rest_scale, 0.26, MotionT.STANDARD)
	for o in others:
		_tl(o, "modulate:a", 1.0, 0.25, MotionT.STANDARD)
	_tl(self, "_scrim_a", 1.0, 0.25, MotionT.STANDARD)
	await _hold(0.26, "leg_back")
	c.z_index = 0
	c.back_edge = BCard.EDGE

# ------------------------------------------------------------------ the timing (a tap skips the step that runs)
# Every move of the show is a timed curve (Motion.timed: scripted shows only, MOTION-STANDARD.md), kept so a tap can
# finish it at once.
const MotionT := preload("res://motion.gd")

static func _reduced() -> bool:
	var m := UIKit.mo()
	return m != null and m.reduced

func _tl(obj: Object, prop: String, to: Variant, secs: float, curve: int) -> void:
	var m := UIKit.mo()
	if m == null or _skip_all:
		obj.set_indexed(NodePath(prop), to)
		return
	var tw := m.timed(obj, prop, to, secs, curve)
	if tw != null:
		_tws.append(tw)

func _finish_tweens() -> void:
	for t in _tws:
		var tw := t as Tween
		if tw != null and tw.is_valid() and tw.is_running():
			tw.custom_step(60.0)
	_tws.clear()
	for c in _cards:
		if is_instance_valid(c) and (c as BCard).landing():
			(c as BCard).finish_land()

# wait `secs` (a tap or Skip all ends it at once and finishes what runs); a capture may hold still at `step`
func _hold(secs: float, step: String) -> void:
	if _skip_all:
		_finish_tweens()
		return
	var t := 0.0
	var hold_dbg := _dbg_stop != "" and step == _dbg_stop
	while t < secs or hold_dbg:
		if not is_inside_tree():
			return
		if _skip_one or _skip_all:
			_skip_one = false
			_finish_tweens()
			return
		await get_tree().process_frame
		t += get_process_delta_time()
		if hold_dbg and t >= secs * _dbg_frac:   # (a capture: everything stands still here)
			for tw in _tws:
				if (tw as Tween).is_valid():
					(tw as Tween).pause()
			for c in _cards:
				(c as BCard).set_process(false)
			set_process(false)
			while is_inside_tree():
				await get_tree().process_frame

# a beat that Skip all does not end (a skipped Legendary's card); a tap still does
func _beat(secs: float) -> void:
	var t := 0.0
	_skip_one = false
	while t < secs and is_inside_tree() and (DisplayServer.get_name() != "headless" or dbg_animate):
		if _skip_one:
			_skip_one = false
			return
		await get_tree().process_frame
		t += get_process_delta_time()

func _clear_cards() -> void:
	for c in _cards:
		if is_instance_valid(c):
			(c as Node).queue_free()
	_cards.clear()
	_scrim_a = 0.0
	_scrim.queue_redraw()

# ------------------------------------------------------------------ after the reveal
func _show_after() -> void:
	for c in _after.get_children():
		_after.remove_child(c)
		c.queue_free()
	d = Progress.read()
	var kind := String(_last.get("kind", "beacon"))
	var n := int(_last.get("n", 1))
	var how := String(_last.get("how", "have"))
	var again_how := ""
	if Beacons.why_not(d, kind, n, "have") == "":
		again_how = "have"
	elif how == "crystals" and Beacons.why_not(d, kind, n, "crystals") == "":
		again_how = "crystals"
	var done := UIKit.teal_button("Done", 16) if again_how != "" else UIKit.gold_button("DONE", 17)
	done.name = "BeaconDone"
	done.custom_minimum_size = Vector2(0, 54)
	done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done.pressed.connect(_done)
	_after.add_child(done)
	if again_how != "":
		var lbl := ("OPEN 10 MORE" if n == 10 else "OPEN ANOTHER") + (("  ·  %d" % Beacons.price(n, kind)) if again_how == "crystals" else "")
		var ag := UIKit.gold_button(lbl, 16)
		ag.name = "BeaconAgain"
		ag.add_theme_font_override("font", UIKit.title_font())
		ag.custom_minimum_size = Vector2(0, 54)
		ag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ag.size_flags_stretch_ratio = 1.6
		if again_how == "crystals":
			ag.icon = UIKit.ic("ic_crystal", "ui_crystal")
			ag.add_theme_constant_override("icon_max_width", 18)
			ag.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			ag.pressed.connect(func():
				if not _joins_first():
					_buy_open(n, kind))
		else:
			ag.pressed.connect(func():
				if not _joins_first():
					_open(kind, n, "have"))
		var mh := Fair.hint(Beacons.price(n, kind), 11) if again_how == "crystals" else null   # its real-money price, under it (fair.gd)
		if mh != null:
			var agv := VBoxContainer.new()
			agv.name = "AgainCol"
			agv.add_theme_constant_override("separation", 2)
			agv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			agv.size_flags_stretch_ratio = 1.6
			agv.add_child(ag)
			agv.add_child(mh)
			done.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			_after.add_child(agv)
		else:
			_after.add_child(ag)
	_after.visible = true
	_paint_crystals()

# a hero who joined gets his moment before anything else happens (true = shown: the tap that led here is spent)
func _joins_first() -> bool:
	var joined: Array = _last.get("joined", [])
	if joined.is_empty():
		return false
	_last["joined"] = []
	_hero_joins(String(joined[0]))
	return true

func _done() -> void:
	_clear_cards()
	_after.visible = false
	_fill_foot()
	_foot.visible = true
	if _doors != null:
		_doors.visible = true
	_joins_first()

func _hero_joins(id: String) -> void:
	var hd: Dictionary = Heroes.ROSTER[id]
	Moment.show(self, {"title": String(hd.name), "chip": "A NEW HERO JOINS YOU", "col": Heroes.element_color(String(hd.get("element", ""))), "big": true,
		"tex": Rewards.hero_face(id), "text": String(hd.get("blurb", "")), "go_text": "SHOW ME", "go": func():
			get_tree().root.set_meta("gear_page", 0)
			get_tree().root.set_meta("gear_hero", id)
			UIKit.to_tab(self, "NavGear")})

func _on_back() -> void:
	if _busy:
		_skip_all = true
		return
	if _after.visible and not Array(_last.get("joined", [])).is_empty():   # a hero who joined gets his moment before we leave (the next Back leaves)
		_done()
		return
	match _back_to:
		"NavGear":
			if _back_hero != "":
				get_tree().root.set_meta("gear_page", 0)
				get_tree().root.set_meta("gear_hero", _back_hero)
			UIKit.to_tab(self, "NavGear")
		"NavStore":
			get_tree().root.set_meta("store_tab", 0)
			UIKit.to_tab(self, "NavStore")
		_:
			UIKit.go(self, "res://hub.tscn")

# the phone's Back (app_guard.gd): skip the reveal, else close the row, else leave
func app_back() -> void:
	if _busy:
		_skip_all = true
	elif _after.visible:
		_done()
	else:
		_on_back()

# ------------------------------------------------------------------ THE ODDS (rule 6) and the wanted hero, in a drawer
# Each rarity's chance and shards, then each hero's own chance in one open with every rule applied; the open-10's bonus
# (always: it is always rolled; the guarantee is a line above it), a tagged beacon's own pick while one is held, and
# the luck counter. Picking a wanted hero refills the drawer in place; the page behind it is rebuilt once it has gone.
var _odds_dirty := false
var _odds_door := "recruit"   # the odds sheet's tab: a door's odds (it opens on the door that is open)

func _odds_sheet() -> void:
	d = Progress.read()
	_odds_dirty = false
	_odds_door = _door
	var sh := UIKit.sheet(self, {"kicker": "Recruit", "title": "Beacon odds", "sub": "Only hero shards", "close": "Close", "accent": STELLAR_RING if _door == "stellar" else Color(0.4, 0.82, 1.0)})
	var layer: Control = sh.layer
	layer.name = "BeaconSheet"
	layer.tree_exited.connect(func():
		if _odds_dirty and is_inside_tree() and not is_queued_for_deletion():
			_odds_dirty = false
			if not _busy:
				_fill_foot())
	_odds_fill(sh.body)

func _odds_fill(body: VBoxContainer) -> void:
	if not is_instance_valid(body):
		return
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	# THE ODDS ARE ALWAYS SHOWN: a tab a door (Recruit, Stellar)
	var tabs := HBoxContainer.new()
	tabs.name = "OddsTabs"
	tabs.add_theme_constant_override("separation", 8)
	for dr in Beacons.DOORS:
		var door := String(dr)
		var on := door == _odds_door
		var tb := UIKit.teal_button(Beacons.door_name(door), 14) if on else UIKit.ghost_button(Beacons.door_name(door), 14)
		tb.name = "OddsTab_" + door
		tb.icon = Beacons.door_icon(door)
		tb.add_theme_constant_override("icon_max_width", 22)
		tb.custom_minimum_size = Vector2(0, 44)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if on:
			var tc: Color = STELLAR_EDGE if door == "stellar" else CYAN_BEAM
			tb.add_theme_stylebox_override("normal", UIKit.box(Color(tc.r * 0.2 + 0.03, tc.g * 0.2 + 0.04, tc.b * 0.2 + 0.07), Color(tc, 0.9), 14, 2))
		tb.pressed.connect(func():
			_odds_door = door
			_odds_fill.call_deferred(body))   # (deferred: this button is one of the children it frees)
		tabs.add_child(tb)
	body.add_child(tabs)
	var stellar := _odds_door == "stellar"
	body.add_child(UIKit.header("Wanted hero"))
	var wg := GridContainer.new()
	wg.name = "WantedGrid"
	wg.columns = 4
	wg.add_theme_constant_override("h_separation", 6)
	wg.add_theme_constant_override("v_separation", 6)
	var w := Beacons.wanted(d)
	for id in Beacons.wantable():
		var hid := String(id)
		var col := Heroes.rarity_color(hid)
		var on := hid == w
		var t := Button.new()
		t.name = "Want_" + hid
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.custom_minimum_size = Vector2(0, 78)
		var bs := UIKit.box(Color(col.r * 0.12 + 0.04, col.g * 0.12 + 0.06, col.b * 0.12 + 0.1), Color(UIKit.GOLD if on else col, 0.95 if on else 0.4), 14, 2 if on else 1)
		for st in ["normal", "hover", "pressed", "disabled"]:
			t.add_theme_stylebox_override(st, bs)
		t.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var tv := VBoxContainer.new()
		tv.set_anchors_preset(Control.PRESET_FULL_RECT)
		tv.offset_top = 4.0
		tv.offset_bottom = -4.0
		tv.add_theme_constant_override("separation", 2)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic := TextureRect.new()
		pic.texture = Rewards.hero_face(hid)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(0, 46)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(pic)
		var tn := UIKit.label(String(Heroes.ROSTER[hid].name), 11, UIKit.GOLD if on else col.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
		UIKit.fit(tn)
		tv.add_child(tn)
		t.add_child(tv)
		UIKit.press_fx(t)
		t.pressed.connect(func():
			var sv := Progress.read()
			Beacons.set_wanted(sv, "" if hid == Beacons.wanted(sv) else hid)
			Progress.write(sv)
			d = sv
			_odds_dirty = true
			_odds_fill.call_deferred(body))   # (deferred: this button is one of the children it frees)
		wg.add_child(t)
	body.add_child(wg)
	var wl := UIKit.label(wanted_line(d), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	wl.name = "WantedLine"
	wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(wl)
	body.add_child(UIKit.header("Odds of one %s open" % Beacons.door_name(_odds_door)))
	var so := _odds_table(Beacons.odds(d, Beacons.table_of(_odds_door)))
	so.name = "SingleOdds"
	body.add_child(so)
	body.add_child(UIKit.header("Open 10: ten opens and a bonus" + (" (Epic or better)" if stellar else "")))
	var tgt := Beacons.guarantee_target(d) if Beacons.guarantee_due(d) and not stellar else ""
	if tgt != "":
		var gl := UIKit.label("Also guaranteed: an Uncommon hero (%s)" % String(Heroes.ROSTER[tgt].name), 13, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		gl.name = "GuaranteeLine"
		gl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(gl)
	var bo := _odds_table(Beacons.odds(d, Beacons.bonus_of(_odds_door)))
	bo.name = "BonusOdds"
	body.add_child(bo)
	# a tagged beacon's pick (its rarity's heroes, wanted and featured rules applied): shown while one is held (the
	# tags are Recruit Beacons: their pick is on the Recruit tab)
	for kind in Beacons.TAG:
		if stellar or Beacons.have(d, String(kind)) <= 0:
			continue
		var tr := int(Beacons.TAG[kind])
		var heroes: Array = []
		for e in Beacons.pool(d, tr):
			heroes.append([String(e[0]), float(e[1]) * 100.0])
		body.add_child(UIKit.header("%s: %d shards" % [Beacons.name_of(String(kind)), Beacons.TAG_SHARDS]))
		var tb := _odds_table([{"r": tr, "p": 100.0, "n": Beacons.TAG_SHARDS, "heroes": heroes}])
		tb.name = "TagOdds_" + String(kind)
		body.add_child(tb)
	if Beacons.featured_doubles(d):
		var fl := UIKit.label("This week: %s's chance is doubled" % String(Heroes.ROSTER[Beacons.featured(d)].name), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		fl.name = "FeaturedLine"
		body.add_child(fl)
	# THE THREE RULES IN A LINE EACH (the fair-play pack): the luck counter, the wanted hero, Marks
	body.add_child(UIKit.header("How it works"))
	for ln in rule_lines(d, _odds_door):
		var rl := UIKit.label(String(ln), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_LEFT)
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.name = "RuleLine%d" % body.get_child_count()
		body.add_child(rl)
	# THE PULL HISTORY: the last results, a tap away
	var hb := UIKit.ghost_button("History  ·  last %d" % Fair.HISTORY_MAX, 13)
	hb.name = "HistoryButton"
	hb.custom_minimum_size = Vector2(0, 44)
	hb.pressed.connect(_history_sheet)
	body.add_child(hb)

# the three short rule lines of the odds sheet (smoke reads them)
static func rule_lines(sv: Dictionary, door: String = "recruit") -> Array:
	var lh := Beacons.luck_hero(sv)
	var out := [
		"Luck: every %d %sopens, %d Legendary shards%s. Next in %d." % [Beacons.luck_every(door), "Stellar " if door == "stellar" else "", Beacons.LUCK_SHARDS, (" for %s" % String(Heroes.ROSTER[lh].name)) if lh != "" else "", Beacons.luck_left(sv, door)],
		"Wanted hero: half of his rarity's results. A Legendary one gets all the luck shards.",
		"%s: 1 per beacon opened, kept forever. Buy any hero's shards with them." % Beacons.MARKS_NAME,
	]
	if door == "stellar":   # THE HARD RULE, said to the player: no hero is Stellar-only
		out.append("Every hero also comes from Recruit Beacons and %s." % Beacons.MARKS_NAME)
	return out

# the wanted line, worded from the pool itself (a rarity of one hero: all of it is his)
static func wanted_line(sv: Dictionary) -> String:
	var w := Beacons.wanted(sv)
	if w == "":
		return "Pick one: he gets a bigger share of his rarity's results"
	for e in Beacons.pool(sv, Heroes.rarity(w)):
		if String(e[0]) == w:
			var p := float(e[1]) * 100.0
			return "All of his rarity's results go to him" if p > 99.5 else "%s%% of his rarity's results go to him" % pct(p)
	return "Half of his rarity's results go to him"

# one odds table: a line per rarity ("Rare   22%  ·  6 shards"), then its heroes as small chips with their own chance
func _odds_table(table: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	for o in table:
		var r := int(o.r)
		var col: Color = Heroes.RARITIES[r - 1].color
		var line := HBoxContainer.new()
		var rn := UIKit.title(String(Heroes.RARITIES[r - 1].name), 14, col)
		rn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(rn)
		line.add_child(UIKit.label("%s%%  ·  %d shards" % [pct(float(o.p)), int(o.n)], 12, UIKit.SOFT))
		box.add_child(line)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 4)
		for e in o.heroes:
			flow.add_child(UIKit.iconed(Rewards.hero_face(String(e[0])), "%s %s%%" % [String(Heroes.ROSTER[String(e[0])].name), pct(float(e[1]))], 11, UIKit.TEXT, 18.0))
		box.add_child(flow)
	return box

static func pct(p: float) -> String:
	return str(int(round(p))) if absf(p - round(p)) < 0.05 else ("%.1f" % p)

# ------------------------------------------------------------------ ONE RESULT CARD
# Its back (Luna's beacon card back, a cyan edge) until it turns over; its front: her rarity frame with the hero's
# face, the shards it brought ("x8") and his shard bar filling (to his unlock, or his next star); a hero who joined:
# the bar full and a quiet NEW tag. `flash` lights it up (a Rare's turn, a pop).
class BCard extends Control:
	var page: Control
	var item := {}
	var info := {}
	const EDGE := Color(0.45, 0.85, 1.0)   # (the back's cyan edge, like the beacon's light)
	var cer := "none"
	var bonus := false
	var joined := false
	var slot := Vector2.ZERO
	var rest_scale := 1.0
	var flip := 0.0:
		set(v):
			flip = v
			queue_redraw()
	var flash := 0.0:
		set(v):
			flash = v
			queue_redraw()
	var bar_k := 0.0:
		set(v):
			bar_k = v
			queue_redraw()
	# a shine sweeping across the face (0 -> 1 left to right; below 0 = none): a Rare's turn, a pop, a Legendary
	var shine := -1.0:
		set(v):
			shine = v
			queue_redraw()
	var back_edge := EDGE   # the back's edge (violet coming up for an Epic, gold inside a Legendary's beam)
	var _face: Texture2D
	var _frame: Texture2D
	var _back: Texture2D

	# THE LANDING, its own short timeline (seconds from the start): fades in 0-0.1, grows to size 0-0.18 (a little past
	# and back), turns over 0.1-0.3, a Rare's shine sweeps across 0.3-0.7 (a soft light first), the shard bar fills 0.3-0.75
	const LAND_S := 0.75
	var _lt := -1.0

	func land(i: int) -> void:
		_lt = 0.0
		scale = Vector2.ONE * rest_scale * 0.7
		set_process(true)
		Sfx.play("card", 1.0 + 0.04 * float(i))

	func landing() -> bool:
		return _lt >= 0.0

	func finish_land() -> void:
		_lt = -1.0
		_bar_only = false
		set_process(false)
		modulate.a = 1.0
		scale = Vector2.ONE * rest_scale
		flip = 1.0
		flash = 0.0
		shine = -1.0
		bar_k = 1.0

	# the card is turned over and stands still now (a Legendary's dimming takes it from here); only its shard bar goes on
	# filling
	var _bar_only := false
	func settle_face() -> void:
		if _lt < 0.0:
			return
		_bar_only = true
		modulate.a = 1.0
		scale = Vector2.ONE * rest_scale
		flip = 1.0
		flash = 0.0
		shine = -1.0

	func _process(delta: float) -> void:
		if _lt < 0.0:
			set_process(false)
			return
		var was := _lt
		_lt += delta
		var t := _lt
		if _bar_only:
			bar_k = smoothstep(0.3, 0.75, t)
			if t >= LAND_S:
				_lt = -1.0
				_bar_only = false
				bar_k = 1.0
				set_process(false)
			return
		modulate.a = clampf(t / 0.1, 0.0, 1.0)
		var u := clampf(t / 0.18, 0.0, 1.0)
		var back := 1.0 + 2.2 * pow(u - 1.0, 3.0) + 1.2 * pow(u - 1.0, 2.0)   # ease out, a little past and back
		scale = Vector2.ONE * rest_scale * lerpf(0.7, 1.0, back)
		flip = smoothstep(0.1, 0.3, t)
		if cer == "flash":   # a Rare: a soft light as it turns, then the shine runs across it
			if was < 0.22 and t >= 0.22:
				Sfx.play("reveal", 1.1)
			flash = 0.35 * smoothstep(0.22, 0.27, t) * (1.0 - smoothstep(0.27, 0.5, t))
			shine = clampf((t - 0.3) / 0.4, 0.0, 1.0) if t >= 0.3 and t < 0.7 else -1.0
		bar_k = smoothstep(0.3, 0.75, t)
		if t >= LAND_S:
			finish_land()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_process(_lt >= 0.0)
		var hid := String(item.get("hero", ""))
		_face = Rewards.hero_face(hid)
		_frame = Heroes.frame_tex(Heroes.rarity_key(hid)) if Heroes.ROSTER.has(hid) else null
		_back = UIKit.ic("beacon_card_back")

	func rarity_col() -> Color:
		var hid := String(item.get("hero", ""))
		return Heroes.rarity_color(hid) if Heroes.ROSTER.has(hid) else UIKit.CYAN

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var sx := absf(cos(flip * PI))
		draw_set_transform(Vector2(w * 0.5, 0), 0.0, Vector2(maxf(sx, 0.02), 1.0))
		var r := Rect2(Vector2(-w * 0.5, 0), size)
		if flip < 0.5:
			_draw_back(r)
		else:
			_draw_front(r)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_back(r: Rect2) -> void:
		var ec := back_edge
		if ec != EDGE:   # (inside a beam: a soft glow of its light round the back)
			for i in 3:
				var g := float(3 - i) * 3.0
				draw_style_box(UIKit.box(Color(0, 0, 0, 0), Color(ec, 0.12 + 0.06 * float(i)), 12.0 + g, int(g)), r.grow(g))
		draw_style_box(UIKit.box(Color(0.03, 0.05, 0.09), Color(ec, 0.85 if ec != EDGE else 0.7), 10, 2), r)
		if _back != null:
			var ts := _back.get_size()
			var k := minf((r.size.x - 6.0) / ts.x, (r.size.y - 6.0) / ts.y)
			var ds := ts * k
			draw_texture_rect(_back, Rect2(r.position + (r.size - ds) * 0.5, ds), false)

	func _draw_front(r: Rect2) -> void:
		var col := rarity_col()
		if cer != "none":   # a glow round the better cards
			for i in 3:
				var g := float(3 - i) * 3.0
				draw_style_box(UIKit.box(Color(0, 0, 0, 0), Color(col, 0.10 + 0.05 * float(i)), 12.0 + g, int(g)), r.grow(g))
		draw_style_box(UIKit.box(Color(col.r * 0.10 + 0.03, col.g * 0.10 + 0.045, col.b * 0.10 + 0.08), Color(col, 0.85), 10, 2), r)
		# the framed face
		var s := r.size.x - 6.0
		var fr := Rect2(r.position + Vector2(3, 3), Vector2(s, s))
		var h0 := s * 0.162
		var h1 := s * 0.838
		var win := Rect2(fr.position + Vector2(h0, h0) - Vector2(2, 2), Vector2(h1 - h0, h1 - h0) + Vector2(4, 4))
		draw_rect(win, Color(0.086, 0.141, 0.239))
		if _face != null:
			var ts := _face.get_size()
			var side := minf(ts.x, ts.y)
			draw_texture_rect_region(_face, win, Rect2((ts.x - side) * 0.5, 0.0, side, side))
		if _frame != null:
			draw_texture_rect(_frame, fr, false)
		else:
			draw_rect(fr.grow(-1.0), Color(col, 0.9), false, 2.0)
		# the shards it brought
		var font := UIKit.title_font()
		var amt := "x%d" % int(item.get("n", 0))
		draw_string(font, Vector2(r.position.x, r.position.y + s + 19.0), amt, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 15, UIKit.TEXT)
		# his shard bar, filling (bar_k runs 0 -> 1 after the card turns over: from where he was to where he is)
		var bar := float(info.get("bar", -1.0))
		var have := int(info.get("have", -1))
		var by := r.position.y + r.size.y - 11.0
		var bw := r.size.x - 16.0
		var bx := r.position.x + 8.0
		if joined or bar >= 0.0:
			var to := 1.0 if joined else bar
			var from := to
			if not joined and have > 0 and bar > 0.0:
				var need := float(have) / bar
				from = clampf(float(have - int(item.get("n", 0))) / maxf(need, 1.0), 0.0, 1.0)
			elif joined:
				from = 0.6
			var f := lerpf(from, to, bar_k)
			draw_rect(Rect2(bx, by, bw, 5), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(bx, by, bw * f, 5), UIKit.GOLD)
		if joined:   # a quiet NEW tag over the top-right corner
			var tr := Rect2(r.position + Vector2(r.size.x - 34.0, -6.0), Vector2(36, 16))
			draw_style_box(UIKit.pill(UIKit.GOLD, 8, Vector2.ZERO), tr)
			draw_string(font, Vector2(tr.position.x, tr.position.y + 13.0), "NEW", HORIZONTAL_ALIGNMENT_CENTER, tr.size.x, 11, UIKit.GOLD_INK)
		if shine >= 0.0 and shine <= 1.0:
			_draw_shine(r, col)
		if flash > 0.01:
			draw_style_box(UIKit.box(Color(1, 1, 1, 0.55 * flash), Color(1, 1, 1, 0.9 * flash), 10, 2), r)

	# the shine: a slanted band of light crossing the face, kept inside the card's rounded edge
	const SLANT := 0.5
	func _draw_shine(r: Rect2, col: Color) -> void:
		var tint := Color(1, 1, 1).lerp(col.lightened(0.5), 0.25)
		for band in [[22.0, 0.16], [9.0, 0.34], [3.0, 0.5]]:
			var a: float = band[1]
			for part in shine_band(r, shine, float(band[0])):
				draw_colored_polygon(part, Color(tint, a))

	# the pieces of a shine band of half-width `hw` at sweep `k` (0 = still left of the card, 1 = past its right) that
	# lie on the card (smoke-checked: none at the two ends, inside the card between)
	static func shine_band(r: Rect2, k: float, hw: float) -> Array:
		var card := _round_rect(r.grow(-1.0), 9.0)
		var dx := r.size.y * SLANT
		var cx := r.position.x - hw - 2.0 + (r.size.x + dx + hw * 2.0 + 4.0) * k   # the band's middle along the top edge
		var poly := PackedVector2Array([Vector2(cx - hw, r.position.y), Vector2(cx + hw, r.position.y), Vector2(cx + hw - dx, r.end.y), Vector2(cx - hw - dx, r.end.y)])
		var out: Array = []
		for part in Geometry2D.intersect_polygons(poly, card):
			var pp: PackedVector2Array = part
			if pp.size() >= 3:
				out.append(pp)
		return out

	static func _round_rect(r: Rect2, rad: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var cs := [Vector2(r.end.x - rad, r.position.y + rad), Vector2(r.end.x - rad, r.end.y - rad), Vector2(r.position.x + rad, r.end.y - rad), Vector2(r.position.x + rad, r.position.y + rad)]
		for k in 4:
			var c: Vector2 = cs[k]
			for i in 5:
				var a := -PI * 0.5 + PI * 0.5 * float(k) + PI * 0.5 * float(i) / 4.0
				pts.append(c + Vector2(cos(a), sin(a)) * rad)
		return pts

# ------------------------------------------------------------------ capture hooks (tools/dev/capture.gd CAP_CALL)
# a made-up open (nothing is dealt): an open-10 row with an Epic, or with a Legendary; `stop` = the step to hold
# still at ("pop_hold", "leg_descend", "leg_flip", "leg_card" ...; "" = run to the finished row)
func dbg_result(legend: bool) -> Dictionary:
	var by_r := {}
	for id in Heroes.pool():
		var r := Heroes.rarity(String(id))
		if not by_r.has(r):
			by_r[r] = []
		(by_r[r] as Array).append(String(id))
	var want := [1, 2, 1, 3, 2, 1, 4, 2, 1, 3] if not legend else [1, 2, 3, 1, 5, 2, 1, 3, 2, 4]
	var used := {}
	var items: Array = []
	for r in want:
		var pool: Array = by_r.get(int(r), [])
		var hid := ""
		for id in pool:
			if not used.has(String(id)):
				hid = String(id)
				break
		if hid == "":   # (that rarity used up: any hero left below Epic)
			for id in Heroes.pool():
				if not used.has(String(id)) and Heroes.rarity(String(id)) < 4:
					hid = String(id)
					break
		if hid == "":
			continue
		used[hid] = true
		items.append({"k": "shards", "hero": hid, "n": 6 if int(r) < 5 else 25, "rarity": Heroes.rarity_key(hid)})
	var joined: Array = []
	for it in items:
		var hid := String(Dictionary(it).hero)
		if Heroes.rarity(hid) == 2 and not Heroes.owned(Heroes.read(d), hid):
			Dictionary(it)["joined"] = true
			joined.append(hid)
			break
	var bonus := String(Dictionary(items[items.size() - 1]).hero) if not items.is_empty() else ""
	if not items.is_empty():
		Dictionary(items[items.size() - 1])["bonus"] = true
	return {"items": items, "joined": joined, "bonus_hero": bonus, "dealt": {}}

func _dbg_reveal(kind: String = "epic", stop: String = "", frac: String = "", door: String = "recruit") -> void:
	_dbg_stop = stop
	if frac.is_valid_float():
		_dbg_frac = float(frac)
	_last = {"kind": Beacons.kind_of(door), "n": 10, "how": "have", "joined": []}
	var legend := kind == "legend"
	await reveal(dbg_result(legend), 10, d)

func _dbg_odds(door: String = "") -> void:
	if door != "":
		_door = door
	_odds_sheet()

# capture hook: open a door ("stellar")
func _dbg_door(door: String = "stellar") -> void:
	_set_door(door)

# capture hooks: the Marks shop, the pull history, the real-money lines (Fair.preview: shown although nothing is sold)
func _dbg_marks(cur: String = "marks") -> void:
	_shop_cur = cur
	_marks_sheet()

func _dbg_history() -> void:
	_history_sheet()

func _dbg_money() -> void:
	Fair.preview = true
	_fill_foot()

# capture hook: the bar after an open ("OPEN ANOTHER · 50" for crystals, with its real-money price under it)
func _dbg_after(how: String = "crystals", n: String = "1") -> void:
	_last = {"kind": "beacon", "n": int(n), "how": how, "joined": []}
	_foot.visible = false
	_show_after()

# ------------------------------------------------------------------ THE MARKS SHOP (the beacon bundle; rules in beacons.gd)
# Any hero's shards for Marks or Star Dust, five at a time, priced by his rarity. Two tabs at the top pick the currency
# (each shows what you hold); then a row a hero, Legendary first: his face, his shards, "+5" with its price, and for a
# hero you do not own yet, "Unlock" with the price of the shards he still needs.
var _shop_cur := "marks"
var _shop_dirty := false

func _marks_sheet() -> void:
	d = Progress.read()
	_shop_dirty = false
	var sh := UIKit.sheet(self, {"kicker": "Recruit", "title": "Marks shop", "sub": "Pick a hero. Buy his shards.", "close": "Close", "accent": Color(1.0, 0.62, 0.3)})
	var layer: Control = sh.layer
	layer.name = "MarksSheet"
	layer.tree_exited.connect(func():
		if _shop_dirty and is_inside_tree() and not is_queued_for_deletion() and not _busy:
			_shop_dirty = false
			_fill_foot())
	_shop_fill(sh.body)

func _shop_fill(body: VBoxContainer) -> void:
	if not is_instance_valid(body):
		return
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	# the two currencies, as tabs: what you hold of each
	var tabs := HBoxContainer.new()
	tabs.name = "CurrencyTabs"
	tabs.add_theme_constant_override("separation", 8)
	for cur in Beacons.SHOP_CURS:
		var k := String(cur)
		var on := k == _shop_cur
		var t := UIKit.teal_button("%s  %d" % [Beacons.DUST_NAME if k == "dust" else Beacons.MARKS_NAME, Beacons.wallet(d, k)], 14) if on else UIKit.ghost_button("%s  %d" % [Beacons.DUST_NAME if k == "dust" else Beacons.MARKS_NAME, Beacons.wallet(d, k)], 14)
		t.name = "Cur_" + k
		t.icon = dust_icon() if k == "dust" else marks_icon()
		t.add_theme_constant_override("icon_max_width", 22)
		t.custom_minimum_size = Vector2(0, 44)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if on:
			t.add_theme_stylebox_override("normal", UIKit.pill(Color(0.14, 0.2, 0.3), 14, Vector2(10, 4)))
		t.pressed.connect(func():
			_shop_cur = k
			_shop_fill.call_deferred(body))
		tabs.add_child(t)
	body.add_child(tabs)
	var how := UIKit.label(("1 %s for every beacon you open." % Beacons.MARKS_NAME.trim_suffix("s")) if _shop_cur == "marks" else ("Extra shards past the top star: 3 make 1 %s." % Beacons.DUST_NAME), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	how.name = "CurrencyLine"
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(how)
	var h := Heroes.read(d)
	var last_r := -1
	for id in Beacons.shop_heroes(d):
		var hid := String(id)
		var r := Heroes.rarity(hid)
		if r != last_r:
			last_r = r
			var hl := UIKit.label("%s  ·  %d for %d shards" % [Heroes.rarity_name(hid), Beacons.lot_price(hid), Beacons.MARK_LOT], 12, Heroes.rarity_color(hid).lightened(0.2), HORIZONTAL_ALIGNMENT_LEFT)
			hl.name = "RarityLine"
			body.add_child(hl)
		body.add_child(_shop_row(hid, h, body))

func _shop_row(hid: String, h: Dictionary, body: VBoxContainer) -> Control:
	var col := Heroes.rarity_color(hid)
	var p := PanelContainer.new()
	p.name = "Shop_" + hid
	p.add_theme_stylebox_override("panel", UIKit.box(Color(col.r * 0.1 + 0.03, col.g * 0.1 + 0.05, col.b * 0.1 + 0.09, 0.92), Color(col, 0.35), 14, 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)
	var pic := TextureRect.new()
	pic.texture = Rewards.hero_face(hid)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(44, 44)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	var nm := UIKit.title(String(Heroes.ROSTER[hid].name), 15, col.lightened(0.3))
	tv.add_child(nm)
	var own: bool = h.owned.has(hid) or hid == Heroes.DEFAULT
	var st := ""
	if not own:
		st = "%d / %d to unlock" % [Heroes.shards(h, hid), Heroes.unlock_shards(hid)]
	elif Beacons.shop_room(d, hid) == 0:
		st = "Max stars" if Heroes.tier(h, hid) >= Gates.MAX_STAR else Beacons.FULL_TEXT
	else:
		st = "%s  ·  %d shards" % [Gates.step_name(Heroes.tier(h, hid)), Heroes.shards(h, hid)]
	var sl := UIKit.label(st, 11, UIKit.SOFT)
	sl.name = "ShardLine"
	tv.add_child(sl)
	row.add_child(tv)
	var cur := _shop_cur
	var icon := dust_icon() if cur == "dust" else marks_icon()
	var lots := Beacons.lots_to_unlock(d, hid)
	if lots > 1 and Beacons.why_not_buy(d, hid, lots, cur) == "":   # enough for the rest of him: one tap
		var ub := UIKit.teal_button("Unlock  %d" % (lots * Beacons.lot_price(hid)), 13)
		ub.name = "Unlock_" + hid
		ub.icon = icon
		ub.add_theme_constant_override("icon_max_width", 18)
		ub.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ub.custom_minimum_size = Vector2(0, 42)
		ub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ub.pressed.connect(func(): _shop_buy(hid, lots, body))
		row.add_child(ub)
	var why := Beacons.why_not_buy(d, hid, 1, cur)
	var bb := UIKit.ghost_button("+%d  ·  %d" % [Beacons.MARK_LOT, Beacons.lot_price(hid)], 13)
	bb.name = "Buy_" + hid
	bb.icon = icon
	bb.add_theme_constant_override("icon_max_width", 18)
	bb.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bb.custom_minimum_size = Vector2(96, 42)
	bb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if why == "Max stars" or why == Beacons.FULL_TEXT:
		bb.text = "Max"
		bb.icon = null
		bb.disabled = true
	elif why != "":
		for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
			bb.add_theme_color_override(cn, UIKit.RED)
	bb.pressed.connect(func(): _shop_buy(hid, 1, body))
	row.add_child(bb)
	return p

func _shop_buy(hid: String, lots: int, body: VBoxContainer) -> void:
	var sv := Progress.read()
	var r := Beacons.buy_shards(sv, hid, lots, _shop_cur)
	if r.has("why"):
		Sfx.play("locked")
		UIKit.toast(self, String(r.why))
		return
	Progress.write(sv)
	d = sv
	_shop_dirty = true
	Sfx.play("buy")
	UIKit.toast(self, "+%d %s shards" % [int(r.shards), String(Heroes.ROSTER[hid].name)], Rewards.hero_face(hid), UIKit.GOLD)
	_shop_fill.call_deferred(body)
	if bool(r.joined):
		_hero_joins(hid)

# ------------------------------------------------------------------ THE PULL HISTORY (fair.gd): the last results, newest first
func _history_sheet() -> void:
	d = Progress.read()
	var hist := Fair.history(d)
	var sh := UIKit.sheet(self, {"kicker": "Recruit", "title": "History", "sub": "Your last %d pulls are kept · %d so far" % [Fair.HISTORY_MAX, hist.size()], "close": "Close", "accent": Color(0.4, 0.82, 1.0)})
	var layer: Control = sh.layer
	layer.name = "HistorySheet"
	var body: VBoxContainer = sh.body
	if hist.is_empty():
		body.add_child(UIKit.label("Nothing yet. Open a beacon.", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		return
	var list := VBoxContainer.new()
	list.name = "HistoryList"
	list.add_theme_constant_override("separation", 4)
	for e in hist:
		var en := e as Dictionary
		var hid := String(en.get("h", ""))
		if not Heroes.ROSTER.has(hid):
			continue
		var r := clampi(int(en.get("r", 1)), 1, Heroes.RARITIES.size())
		var col: Color = Heroes.RARITIES[r - 1].color
		var row := HBoxContainer.new()
		row.name = "HistoryRow"
		row.add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = Rewards.hero_face(hid)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(30, 30)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pic)
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_child(UIKit.label("%s  ·  %s" % [String(Heroes.ROSTER[hid].name), String(Heroes.RARITIES[r - 1].name)], 13, col.lightened(0.25)))
		tv.add_child(UIKit.label("%s  ·  %s" % [Fair.when_text(int(en.get("t", 0))), Fair.source_text(en)], 10, UIKit.SOFT))
		row.add_child(tv)
		var nl := UIKit.title("+%d" % int(en.get("n", 0)), 14, UIKit.TEXT)
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nl)
		list.add_child(row)
	body.add_child(list)
