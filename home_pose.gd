class_name HomePose
extends Control
# THE HERO ON HOME (Rudy 2026-12-03, mock-up B of captures_review/decide/home_sky_A_vs_B.png): the chosen hero's
# showcase pose (Luna's, tools/cut_pose.gd; PilotRig.pose_path picks his tier's and his look's) stands in the empty
# sky between the stage block and PLAY, on a soft pool of his element colour and a shadow, behind every button,
# his soles just above the PLAY ring. hub.gd places it every frame from the real rects (place()); where the gap is
# too short for him to read (a short phone, a long goal line) he is hidden and the tiny flying soldier of the
# wallpaper comes back. A hero or look without a pose shows nothing here (the soldier stays).
# Motion (MOTION-STANDARD.md): one gentle settle when a pose appears or changes (a fade with FADE_SLOW and a small
# drop with SETTLE, both Motion springs); nothing loops, so the menu can park.

const MAX_H := 330.0    # his tallest (the mock-up on a 480 x 1040 screen)
const MIN_H := 170.0    # shorter than this he no longer reads as a hero: hidden instead
const TOP_GAP := 10.0   # clear of the stage block / side column above him
const FEET_ABOVE := 8.0 # his soles this far above the top of the PLAY ring
const DROP := 14.0      # the settle: he arrives this far up and comes down onto the pool

var tex: Texture2D = null
var shown := false              # a pose is drawn now (hub.gd hides the flying soldier while it is)
var _path := "~"
var _span := Vector2(0.0, 1.0)  # top and soles of the figure as shares of the picture (HeroFeet)
var _col := Color(0.4, 0.9, 1.0)
var _feet := Vector2.ZERO
var _h := 0.0
var settle := 0.0:              # the drop still to go (Motion drives it); redraws as it moves
	set(v):
		settle = v
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visibility_changed.connect(func(): if is_visible_in_tree(): refresh())

# read the hero on duty, his tier and his look from the save; a new pose settles in
func refresh() -> void:
	var save := Progress.read()
	PilotRig.set_gear(save)   # (memoised: the same gear again does nothing)
	var p := PilotRig.pose_path()
	var hid := Heroes.selected(Heroes.read(save))
	_col = Heroes.element_color(Heroes.element_of(hid))
	if p == _path:
		return
	_path = p
	tex = load(p) as Texture2D if p != "" else null
	_span = HeroFeet.span(p) if p != "" else Vector2(0.0, 1.0)
	if tex != null:
		modulate.a = 0.0
		settle = DROP
		Motion.to(self, "modulate:a", 1.0, Motion.FADE_SLOW)
		Motion.to(self, "settle", 0.0, Motion.SETTLE)
	queue_redraw()

# hub.gd, every frame: `top` = the lowest edge of what stands above him (global y), `feet_y` = the top of the
# PLAY ring, `avoid` = rects he must not cover (the side column). Returns whether he shows.
func place(top: float, feet_y: float, avoid: Array) -> bool:
	var origin := get_global_rect().position
	var fy := feet_y - FEET_ABOVE - origin.y
	var h := minf(MAX_H, fy - (top - origin.y) - TOP_GAP)
	var ok := tex != null and h >= MIN_H
	if ok:
		var fig := h / maxf(_span.y - _span.x, 0.05)   # the whole picture's height for a figure h tall
		var w := fig * float(tex.get_width()) / float(tex.get_height())
		var cx := size.x * 0.5
		# the side column hangs on the right: if he would touch it, shrink him until he clears it
		for r in avoid:
			var rr: Rect2 = r
			rr.position -= origin
			var fig_top := fy - h
			if rr.end.y > fig_top and rr.position.x < cx + w * 0.5:
				var room := (rr.position.x - 6.0 - cx) * 2.0   # the widest he may be
				if room < w:
					h *= maxf(room, 0.0) / w
					fig = h / maxf(_span.y - _span.x, 0.05)
					w = fig * float(tex.get_width()) / float(tex.get_height())
		ok = h >= MIN_H
	var feet := Vector2(size.x * 0.5, fy)
	if ok != shown or (ok and (absf(h - _h) > 0.5 or feet.distance_to(_feet) > 0.5)):
		shown = ok
		_h = h
		_feet = feet
		queue_redraw()
	return shown

func _draw() -> void:
	if not shown or tex == null:
		return
	var fig := _h / maxf(_span.y - _span.x, 0.05)
	var w := fig * float(tex.get_width()) / float(tex.get_height())
	# the pool: a wide soft glow of his element colour, a tighter darker shadow under his soles
	var pw := clampf(w * 0.62, 120.0, 230.0)
	draw_set_transform(_feet, 0.0, Vector2(1.0, 0.24))
	Backdrop.soft_glow(self, Vector2.ZERO, pw * 0.62, Color(_col, 1.0))
	draw_set_transform(_feet + Vector2(0.0, 1.0), 0.0, Vector2(1.0, 0.2))
	Backdrop.soft_glow(self, Vector2.ZERO, pw * 0.36, Color(0.0, 0.0, 0.03, 1.0))
	draw_arc(Vector2.ZERO, pw * 0.5, 0.0, TAU, 48, Color(_col, 0.45), 3.0, true)   # (drawn at 0.2 height: a thin lit rim)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the figure: soles on the pool (the picture's bottom margin under the soles hangs below), settling down
	var bottom := _feet.y + fig * (1.0 - _span.y) - settle
	draw_texture_rect(tex, Rect2(_feet.x - w * 0.5, bottom - fig, w, fig), false, PilotRig.LIFT)
