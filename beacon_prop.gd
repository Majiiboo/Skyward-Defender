class_name BeaconProp
extends Control
# THE BEACON ON HOME (5 Dec 2026, Rudy and Luna): Luna's Recruit Beacon (icons/beacon_recruit.png) stands as a small prop
# on the side opposite the pods (8 Dec, A8 row 3: at rest it stands still; it breathes only while beacons wait or the
# luck counter hums, _signals), alive: its dome breathes slowly, a soft glow ring lies on the ground under it, and the
# dome glows MORE as the luck counter fills (Beacons.luck_left): at 90+ of 100 opens it visibly hums (a faster pulse
# and rings of light rising off the dome). While any beacon is held it glows brighter and pulses (ready_glow, 7 Dec).
# A count badge shows the beacons held. Code only tints, glows and moves her
# picture. Sits over a Button (mouse ignored); a tap is the button's (hub.gd: the Beacon Platform).
# The motion is an ambient loop (Motion.ambient): it parks with the screen, never runs with "Remove animations".

var held := 0
var luck := 0.0      # 0..1: how full the luck counter is (opens since the last luck result / Beacons.LUCK_EVERY)
var _t := 0.0
var _tex: Texture2D
var _glow: Texture2D
const DOME := Vector2(0.5, 0.19)   # the dome on her picture (shares of the picture)
const CY := Color(0.4, 0.9, 1.0)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = Beacons.icon()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	_glow = gt
	var mo := UIKit.mo()
	if mo == null:
		return
	mo.ambient(self, func(dt: float):
		if not _signals():
			return   # (at rest it stands still and is not drawn again: set_state redraws it on a change)
		_t += dt
		queue_redraw(), func(): queue_redraw())

# THE INTERFACE STAYS STILL (DESIGN-DECISIONS.md A8 row 3, 8 Dec; review of the Home key): with nothing to say the
# beacon no longer breathes (as the pod beside FIGHT). It moves only to SAY something: beacons waiting (ready_glow) or
# the luck counter humming (hum). Its light at rest is the still middle of the old breath.
func _signals() -> bool:
	return ready_glow() > 0.0 or hum() > 0.0

func set_state(save: Dictionary) -> void:
	held = BeaconPage.held_all(save)
	# the fuller of the two luck counters (review 2026-12-05: a Stellar counter near its Legendary never showed here)
	luck = 0.0
	for dr in Beacons.DOORS:
		luck = maxf(luck, 1.0 - float(Beacons.luck_left(save, String(dr))) / float(Beacons.luck_every(String(dr))))
	queue_redraw()

# how hard it hums: 0 most of the way, rising over the last stretch, full from 90 of 100
func hum() -> float:
	return smoothstep(0.6, 0.9, luck)

# beacons waiting to be opened (any kind, any count: Rudy's phone notes 7 Dec, item 16): 1 while one is held, else 0.
# The dome glows brighter and pulses, the ground ring swells, soft rings rise; the luck hum still adds on top.
func ready_glow() -> float:
	return 1.0 if held > 0 else 0.0

# the picture's place: standing on the bottom of the box, as tall as fits under the badge
func pic_rect() -> Rect2:
	if _tex == null:
		return Rect2(Vector2.ZERO, size)
	var ts := _tex.get_size()
	var h := size.y * 0.84
	var w := h * ts.x / ts.y
	if w > size.x * 0.92:
		w = size.x * 0.92
		h = w * ts.y / ts.x
	return Rect2(Vector2((size.x - w) * 0.5, size.y - h - size.y * 0.06), Vector2(w, h))

func _draw() -> void:
	var r := pic_rect()
	var hm := hum()
	var rd := ready_glow()
	var mo := UIKit.mo()
	var still := mo == null or not mo.ambient_allowed() or not _signals()
	var speed := lerpf(lerpf(1.2, 2.2, rd), 3.4, hm)   # a slow breath, quicker while beacons wait, quicker still as it hums
	var br := 0.5 if still else sin(_t * speed) * 0.5 + 0.5
	# the glow ring on the ground under it
	var foot := Vector2(size.x * 0.5, r.end.y - r.size.y * 0.04)
	var gs := Vector2(r.size.x * (0.78 + 0.06 * br + 0.1 * rd * br), r.size.x * (0.2 + 0.04 * rd))
	draw_texture_rect(_glow, Rect2(foot - gs, gs * 2.0), false, Color(CY, 0.38 + 0.18 * br + 0.25 * rd * (0.6 + 0.4 * br) + 0.25 * hm))
	# beacons waiting: a soft pulsing aura behind the whole beacon (code glow only; her picture is not changed)
	if rd > 0.0:
		var ac := r.get_center()
		var asz := Vector2(r.size.x * (0.95 + 0.12 * br), r.size.y * (0.72 + 0.08 * br))
		draw_texture_rect(_glow, Rect2(ac - asz, asz * 2.0), false, Color(CY, rd * (0.16 + 0.2 * br)))
	if _tex != null:
		draw_texture_rect(_tex, r, false)
	# the dome: a breathing light, brighter and pulsing while beacons wait, stronger again as the luck counter fills
	var dome := r.position + DOME * r.size
	var k := lerpf(0.35, 1.0, luck) * (0.65 + 0.35 * br) + 0.8 * rd * (0.4 + 0.6 * br) + 0.5 * hm
	var dr := r.size.x * (0.32 + 0.06 * br + 0.14 * rd * br + 0.14 * hm)
	draw_texture_rect(_glow, Rect2(dome - Vector2(dr, dr), Vector2(dr, dr) * 2.0), false, Color(CY, 0.55 * k))
	var core := r.size.x * 0.12
	draw_texture_rect(_glow, Rect2(dome - Vector2(core, core), Vector2(core, core) * 2.0), false, Color(0.85, 1.0, 1.0, 0.5 * k))
	# rings of light rise off the dome: softly while beacons wait, strongly when humming (90+ of 100)
	var rings := maxf(0.6 * rd, hm)
	if rings > 0.05 and not still:
		for i in 2:
			var ph := fposmod(_t * 0.9 + float(i) * 0.5, 1.0)
			var rad := r.size.x * (0.14 + 0.45 * ph)
			draw_arc(dome + Vector2(0, -ph * r.size.y * 0.12), rad, PI * 1.08, PI * 1.92, 20, Color(CY, (1.0 - ph) * 0.7 * rings), 2.0, true)
	# the count badge (beacons held)
	if held > 0:
		var font := UIKit.title_font()
		var txt := str(held) if held < 100 else "99+"
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var bw := maxf(tw + 12.0, 22.0)
		var bp := Rect2(Vector2(size.x - bw - 2.0, size.y - 22.0 - size.y * 0.04), Vector2(bw, 20))
		draw_style_box(UIKit.box(Color(0.03, 0.055, 0.11, 0.96), Color(CY, 0.6), 10, 1), bp)
		draw_string(font, Vector2(bp.position.x, bp.position.y + 15.0), txt, HORIZONTAL_ALIGNMENT_CENTER, bw, 12, UIKit.TEXT)
