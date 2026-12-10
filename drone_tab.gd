class_name DroneTab
extends VBoxContainer
# THE DRONE TAB of the Heroes page. gear.gd keeps one of these in its Drone box and calls refresh(); everything
# about the tab is here. Rebuilt 2026-12-07 (SETTLED-2026-12-07.md "DRONE TAB", Rudy's phone notes 4.5: "a lot of
# unused space", "the drone a little bigger", "show its combat role", "build your own combat companion"):
# ONE SCREEN, laid out to the view's height (nothing to scroll, no gap under it):
#   STAGE     the drone large (~230 px), built from the fight's own moving pieces (hull, thrusters, glow), on a
#             hover pad in its element's colour (the Hero tab's stand layers, tinted) with a soft shadow that
#             shrinks as it bobs; its wingman circles beside it, smaller. Every ~2 s it shows its real job on faint
#             PRACTICE TARGETS (rings, never bugs): Blaster two bolts, Beam a line, Missiles a curving shot and a
#             blast, Spark Bot a hit jumping on, Wisp a bolt through, Night Bat a crit flash, Repair Pod green
#             pulses onto a shield arc, Magnet Pod coins drifting in. Off under Battery saver (Motion.ambient).
#             Over it: its element, its name and a ROLE from body + weapon ("Artillery"; DroneData.role).
#   SOCKETS   CHASSIS, WEAPON, WINGMAN: picture, name, one number. A tap raises the DRAWER of that slot (owned
#             first, then for sale under a thin line); a pick previews LIVE on the stage with green / red numbers;
#             USE keeps it. (The Bodies / Weapons / Support sub-tabs are gone; their NEW dots sit on the sockets.)
#   CARD      the progression strip (the body's stars, a level track to MAX_LEVEL with the star cap as a gate and
#             the Lv.5 / Lv.10 milestones as icons, one "Next:" line; a tap = the whole ladder), three stat tiles,
#             then ONE gold button: LEVEL UP (the hero page's own button) or ASCEND at the cap.
# No rule, price or number lives here: DroneData has them all.

const BATTLE := preload("res://battle.gd")   # the fight's DRONE_PARTS (how the pieces sit on the hull), read only
const DEMO_EVERY := 2.0                       # seconds between two shows of its job
const SOCKETS := ["CHASSIS", "WEAPON", "WINGMAN"]
const KINDS := ["body", "pod", "support"]
# what each socket is FOR, one short line in its drawer's head (pgcard; the reviewer's flag "socket meaning")
const SOCKET_FOR := ["Its body: element, reach and build.", "What it fires, or the job it does.", "A helper that flies beside it."]
const HEAD_H := 54.0                           # the name and role over the stage
const PAD_FROM_BOTTOM := 30.0
const STAGE_MIN := 250.0                       # the stage is never shorter than this ...
const STAGE_MIN_SHORT := 190.0                 # ... except on a short phone, where it gives way to the card (_fit)
const MILE_ICON := {5: "st_rate", 10: "st_atk"}
# the hero stand's two rings, as shares of its 1024 x 512 pictures (gear.gd HeroStand.RING_A / RING_B, measured by
# the cutter; copied so this tab does not reach into the Hero page's stand)
const RING_A := [0.501, 0.471, 0.428, 0.245]
const RING_B := [0.499, 0.484, 0.282, 0.168]
const BEAM_W := 0.447
const HOLO := Color(0.62, 0.86, 1.0)          # the practice targets' hologram colour
# LUNA'S SLOTS (optional; today's pictures stand in until a file exists): her own hover pad for the drone (2:1, the
# stand's pool layout) and a hologram practice target (square, on clear). Glow layers for Scout, Striker and Warden
# (drone/<id>_glow.png, the size of their hull) are read by the fight's own path in _draw_light already.
const PAD_ART := "res://drone/hover_pad.png"
const TARGET_ART := "res://drone/target_holo.png"
const MEND := UIKit.T_UPGRADE

var host                      # gear.gd: the save, the wallet, toasts, the gold buttons, paying
static var sub := 0           # (kept for tools/dev/swipe_probe.gd: the sub-tabs are gone, the tab is always the drone)
var _page: Control = null     # as tall as the view under the tabs
var _col: VBoxContainer
var _stage: Control = null
var _cv: Control = null       # the pad, the targets, the wingman and the drone
var _lt: Control = null       # their light (additive): rings, glows, bolts, flashes
var _head: VBoxContainer = null
var _sockets: HBoxContainer = null
var _card: Control = null
var _track: Control = null
var _drawer: PanelContainer = null
var _catch: Button = null     # a tap above the open drawer closes it
var _back_node: Control = null   # while the drawer is up: the phone's Back closes it (_back_mark)
var _slot := -1               # the socket whose drawer is open
var _pv := {}                 # what the drawer previews: {"kind", "id"} (empty = the drone as saved)
var _seen := {}               # what the card last showed (level, body, pod): what differs is what moves
var _sheet: Control = null
var _locked := false
var _hooked := false
var _tex := {}
# the stage's life (Motion.ambient steps it; nothing moves under battery saver)
var _tm := 0.0
var _clock := DEMO_EVERY - 0.6
var _shots: Array = []
var _fx: Array = []
var _hit := [0.0, 0.0, 0.0]
var _fires := 0
var _flash := 0.0
var _aim := 0.0
var _aim_to := 0.0
var _snap := 0.0              # 1 -> 0 after a part is swapped in
var _flourish := 0.0          # 1 -> 0 after a level up
var _spark_t := 0.0           # the track's spark after a level up
var _spark_lv := 0
var _dims := {}               # the drone as last drawn: {"xf", "hw", "hh", "muzzle"}

func _init(h = null) -> void:
	host = h
	add_theme_constant_override("separation", 0)

func _exit_tree() -> void:
	_drop_back_mark()   # (the tab rebuilt or the page left: no Back marker may outlive its drawer)

# ------------------------------------------------------------------ the save
func _data() -> Dictionary:
	var d: Dictionary = host._read()
	return d

func _dr() -> Dictionary:
	var d: Dictionary = host.drone
	return d

func _plv() -> int:
	return int(host.pilot_level)

func _coins() -> int:
	return int(host.coins)

func _t(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	var t: Texture2D = _tex[path]
	return t

func _body_tex(id: String) -> Texture2D:
	return _t("res://drone/body_%s.png" % id)

func _pod_tex(id: String) -> Texture2D:
	return _t("res://drone/pod_%s.png" % DroneData.pod_art(id))

func _support_tex(id: String) -> Texture2D:
	return _t("res://drone/%s.png" % String(DroneData.SUPPORT[id].art)) if DroneData.SUPPORT.has(id) else null

func _el_col(body: String) -> Color:
	return Heroes.element_color(DroneData.body_element(body))

func _pod_open(id: String) -> bool:
	return _plv() >= int(DroneData.PODS[id].unlock) or DevTools.on

# what the stage shows: the drawer's pick while it previews one, else the drone as saved
func _shown_body() -> String:
	return String(_pv.id) if String(_pv.get("kind", "")) == "body" else String(_dr().body)

func _shown_pod() -> String:
	return String(_pv.id) if String(_pv.get("kind", "")) == "pod" else String(_dr().pod)

func _shown_support() -> String:
	if not DroneData.support_open(_data()):
		return ""
	return String(_pv.id) if String(_pv.get("kind", "")) == "support" else String(_dr().get("support", ""))

# what is open now, for the NEW chip ("body:scout", "pod:beam")
func _open_ids() -> Array:
	var out: Array = []
	for id in DroneData.BODIES:
		if DroneData.body_open(_dr(), id, _plv()):
			out.append("body:" + String(id))
	for id in DroneData.PODS:
		if _pod_open(id):
			out.append("pod:" + String(id))
	return out

func _is_new(data: Dictionary, key: String) -> bool:
	return _open_ids().has(key) and not TabKit.seen(data, "drone", _open_ids()).has(key)

func _any_new(data: Dictionary, kind: String) -> bool:
	var defs: Dictionary = DroneData.BODIES if kind == "body" else DroneData.PODS
	for id in defs:
		if _is_new(data, kind + ":" + String(id)):
			return true
	return false

# the show runs only where idle motion may run (not in battery saver, not with reduced motion)
func _demo_on() -> bool:
	var mo := UIKit.mo()
	return mo != null and mo.ambient_allowed() and not Perf.lite()

# ------------------------------------------------------------------ the tab
func refresh(arrive: bool = false) -> void:
	_wlv_c = -1   # (the hero on duty or his weapon may have changed while the tab was away)
	host._power_label.text = ""
	host._paint_wallet()
	_ensure_page()
	if not DroneData.open(host._read()):
		_close_drawer(false)
		TabKit.clear(_col)
		_stage = null
		_locked = true
		_locked_view()
		_fit()
		return
	_locked = false
	var data := _data()
	if TabKit.mark_seen(data, "drone", ["body:" + String(_dr().body), "pod:" + String(_dr().pod)], _open_ids()):
		host._write_data(data)
	if arrive:
		_close_drawer(false)
	var fresh: bool = arrive or not is_instance_valid(_stage)
	if fresh:
		_seen = {}
	_drone_view(fresh)
	_fit()
	call_deferred("_fit")   # (the pager's place on the page is known after the first layout)

func _ensure_page() -> void:
	if _page != null and is_instance_valid(_page):
		return
	_page = Control.new()
	_page.name = "DronePage"
	_page.mouse_filter = Control.MOUSE_FILTER_PASS
	_page.clip_contents = true   # the drawer rises from under the page's bottom edge
	add_child(_page)
	_col = VBoxContainer.new()
	_col.set_anchors_preset(Control.PRESET_FULL_RECT)
	_col.add_theme_constant_override("separation", 10)
	_page.add_child(_col)
	_page.resized.connect(_place_drawer)

# THE PAGE'S HEIGHT: the view under the tabs (as the Forge page: gear.gd _fit_forge), never less than what it holds
func _view_h() -> float:
	var sc: Variant = host.get("_page_scroll")
	var pg: Variant = host.get("_pager")
	if not (sc is Control) or not (pg is Control):
		return 0.0
	var s: Control = sc
	var p: Control = pg
	if not s.is_inside_tree() or not p.is_inside_tree():
		return 0.0
	if not _hooked:
		_hooked = true
		s.resized.connect(_fit)
	var top: float = p.global_position.y - s.global_position.y + float(s.get("scroll_y"))
	return maxf(s.size.y - top - 16.0, 560.0)

func _fit() -> void:
	if _page == null or not is_instance_valid(_page):
		return
	# (pgcard) ON A SHORT PHONE THE STAGE GIVES WAY (down to STAGE_MIN_SHORT), so the card's gold button stays above the
	# bottom bar (480 x 800: ASCEND and its parts sat under the bar); on a taller phone it is as tall as ever
	if not _locked and is_instance_valid(_stage) and _view_h() > 0.0:
		var rest: float = _col.get_combined_minimum_size().y - _stage.custom_minimum_size.y
		var want: float = clampf(_view_h() - rest, STAGE_MIN_SHORT, STAGE_MIN)
		if absf(_stage.custom_minimum_size.y - want) > 0.5:
			_stage.custom_minimum_size = Vector2(0.0, want)
	var need: float = _col.get_combined_minimum_size().y
	var h: float = need if _locked else maxf(_view_h(), need)
	if absf(_page.custom_minimum_size.y - h) > 0.5:
		_page.custom_minimum_size = Vector2(0.0, h)

# not yet: the drone as a dark shape, a padlock, the one condition and how far along he is
func _locked_view() -> void:
	var p := UIStates.card()   # (the shared kit's info card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var tr := TabKit.pic(_body_tex("scout"), 150.0, true)
	tr.custom_minimum_size = Vector2(0, 150)
	v.add_child(tr)
	v.add_child(UIKit.title("Drone", 24, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.locked_chip_row("Clear stage %d" % Unlocks.stage_of("drone")))   # (by stage since the first-hour ladder)
	v.add_child(UIKit.sheet_bar(float(int(host._read().get("stage_unlocked", 1)) - 1), float(Unlocks.stage_of("drone")), "Flies beside you and shoots with you."))
	_col.add_child(p)

# ------------------------------------------------------------------ the drone view
func _drone_view(fresh: bool) -> void:
	var dr := _dr()
	var body_id := String(dr.body)
	var pod_id := String(dr.pod)
	var lvl := int(dr.level)
	var was: Dictionary = _seen
	_seen = {"body": body_id, "pod": pod_id, "level": lvl, "support": String(dr.get("support", ""))}
	var new_kit: bool = not was.is_empty() and (String(was.body) != body_id or String(was.pod) != pod_id or String(was.support) != String(_seen.support))
	var new_lvl: bool = not was.is_empty() and not new_kit and int(was.level) != lvl
	if fresh:
		TabKit.clear(_col)
		_build_stage()
		_sockets = HBoxContainer.new()
		_sockets.name = "Sockets"
		_sockets.add_theme_constant_override("separation", 8)
		_col.add_child(_sockets)
		_card = null
	_stage_info()
	_paint_sockets()
	_paint_card(was, new_lvl)
	if new_kit and _demo_on():   # (only where the idle loop runs to ease it back: never stuck small under "Remove animations")
		_snap = 1.0
		_clock = DEMO_EVERY - 0.3
	if fresh:
		UIKit.fade_rows(_col)

# the name over the stage: its element, its name and the role its body + weapon earn
func _stage_info() -> void:
	if not is_instance_valid(_head):
		return
	TabKit.clear(_head)
	var b := _shown_body()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(TabKit.pic(UIKit.element_icon(DroneData.body_element(b)), 24.0))
	row.add_child(UIKit.title(String(DroneData.BODIES[b].name), 24, UIKit.TEXT))
	_head.add_child(row)
	var rl := UIKit.title(DroneData.role(b, _shown_pod()).to_upper(), 12, Color(_el_col(b).lerp(UIKit.TEXT, 0.35), 0.9), HORIZONTAL_ALIGNMENT_CENTER)
	rl.name = "Role"
	rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.add_child(rl)
	if is_instance_valid(_cv):
		_cv.queue_redraw()
		_lt.queue_redraw()

func _level_up() -> void:
	var dr := _dr()
	var lvl := int(dr.level)
	var cost := DroneData.upgrade_cost(lvl)
	if not (_coins() >= cost or DevTools.on) or lvl >= DroneData.level_cap(dr):
		return
	var paid: bool = await host._pay_upgrade(cost, Materials.drone_need(lvl))
	if not paid:
		return
	dr.level = lvl + 1
	for m in DroneData.MILESTONES:
		if int(dr.level) == int(m[0]):
			host._milestone_toast("Drone Lv.%d: %s" % [m[0], m[1]])
	host._save_drone()
	Sfx.play("upgrade")
	Progress.bump("upgrades")
	refresh()
	_flourish_up(int(dr.level))

# LEVEL UP's moment: a quick burst at the targets, the drone swells a touch, a spark on the track's new dot
func _flourish_up(lv: int) -> void:
	if not _demo_on():   # (battery saver or "Remove animations": no loop would fade it, so none starts)
		return
	_flourish = 1.0
	_spark_lv = lv
	_spark_t = 1.0
	_clock = DEMO_EVERY   # it fires at once

# ------------------------------------------------------------------ the STAGE
func _build_stage() -> void:
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.custom_minimum_size = Vector2(0, STAGE_MIN)
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.add_child(_stage)
	_cv = Control.new()
	_cv.name = "Drone"
	_cv.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cv.draw.connect(_draw_stage)
	_stage.add_child(_cv)
	_lt = Control.new()
	_lt.name = "Light"
	_lt.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lt.material = add
	_lt.draw.connect(_draw_light)
	_stage.add_child(_lt)
	_head = VBoxContainer.new()
	_head.name = "Head"
	_head.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_head.offset_top = 2.0
	_head.add_theme_constant_override("separation", 0)
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_head)
	_tm = 0.0
	_shots = []
	_fx = []
	if UIKit.mo() != null:   # (UIKit.mo(): the Motion autoload, found at run time)
		UIStates.idle(_stage, _run, _park, 12.0)   # (the shared kit's idle tier: the drone is the star)

func _run(dt: float) -> void:
	_step(dt)
	if is_instance_valid(_cv):
		_cv.queue_redraw()
		_lt.queue_redraw()
	if is_instance_valid(_track):
		_track.queue_redraw()
	if is_instance_valid(_sockets):
		for b in _sockets.get_children():
			var pl: Node = b.find_child("Pulse", true, false)
			if pl is CanvasItem:
				(pl as CanvasItem).queue_redraw()

func _park() -> void:
	_shots = []
	_fx = []
	_flash = 0.0
	_snap = 0.0
	_flourish = 0.0
	_spark_t = 0.0
	_hit = [0.0, 0.0, 0.0]
	if is_instance_valid(_cv):
		_cv.queue_redraw()
		_lt.queue_redraw()
	if is_instance_valid(_track):
		_track.queue_redraw()

# one step of the stage's life: the clock, the show, the shots on their way, the flashes fading
func _step(dt: float) -> void:
	_tm += dt
	_flash = maxf(_flash - dt, 0.0)
	_snap = maxf(_snap - dt * 3.2, 0.0)
	_flourish = maxf(_flourish - dt * 1.5, 0.0)
	_spark_t = maxf(_spark_t - dt * 1.2, 0.0)
	_aim = lerpf(_aim, _aim_to, minf(1.0, dt * 9.0))
	_aim_to = lerpf(_aim_to, 0.0, minf(1.0, dt * 1.4))
	for i in 3:
		_hit[i] = maxf(float(_hit[i]) - dt * 2.4, 0.0)
	_clock += dt
	if _clock >= DEMO_EVERY:
		_clock = 0.0
		_fire()
	var cur: Array = _shots
	_shots = []   # (what a hit sends on, the Wisp's bolt, joins the new list)
	for s in cur:
		var sh: Dictionary = s
		sh.t = float(sh.t) + dt
		if float(sh.t) >= float(sh.dur):
			_arrive(sh)
		else:
			_shots.append(sh)
	var cur_fx: Array = _fx
	_fx = []
	for f in cur_fx:
		var fx: Dictionary = f
		var before := float(fx.t)
		fx.t = before + dt
		if before < 0.0 and float(fx.t) >= 0.0 and int(fx.get("hit_ti", -1)) >= 0:   # a chained hit lands now
			_hit[int(fx.hit_ti)] = 1.0
			_fx.append({"k": "impact", "t": 0.0, "dur": 0.2, "p": fx.q, "big": false})
		if float(fx.t) < float(fx.dur):
			_fx.append(fx)

# the geometry of the stage at its size now
func _geo() -> Dictionary:
	var w: float = _stage.size.x if is_instance_valid(_stage) else 448.0
	var h: float = _stage.size.y if is_instance_valid(_stage) else 400.0
	var room: float = h - HEAD_H - PAD_FROM_BOTTOM
	var dw: float = minf(230.0, w * 0.52)
	var dh: float = clampf(room * 0.36, 60.0, 118.0)   # half the drone's height at most (a tall Wisp stays in its place)
	var c := Vector2(w * 0.5, HEAD_H + room * 0.64)
	var ty: float = HEAD_H + room * 0.17
	if is_instance_valid(_drawer):   # a drawer is up: the drone rises over it (it follows the drawer as it moves)
		var top: float = _drawer.position.y - (_stage.position.y if is_instance_valid(_stage) else 0.0)
		var room2: float = maxf(top - HEAD_H, 120.0)
		if HEAD_H + room2 * 0.6 < c.y or c.y + dh > top - 8.0:   # (or its foot would go under the drawer: a short stage, pgcard)
			c.y = minf(c.y, HEAD_H + room2 * 0.6)
			dh = minf(dh, room2 * 0.3)
			dw = minf(dw, room2 * 0.9)
			ty = HEAD_H + room2 * 0.12
	return {"w": w, "h": h, "dw": dw, "dh": dh, "c": c, "pad": Vector2(w * 0.5, h - PAD_FROM_BOTTOM), "ty": ty}

func _targets(g: Dictionary) -> Array:
	var w: float = g.w
	var ty: float = g.ty
	return [Vector2(w * 0.22, ty + 16.0 + sin(_tm * 1.1) * 3.0), Vector2(w * 0.5, ty + sin(_tm * 1.3 + 1.0) * 3.0),
		Vector2(w * 0.78, ty + 16.0 + sin(_tm * 0.9 + 2.0) * 3.0)]

# the Repair Pod's practice shield: an arc over the drone, the points its pulses land on
func _arc_geo(g: Dictionary) -> Dictionary:
	var c: Vector2 = g.c
	var r: float = minf(float(g.w) * 0.42, (c.y - float(g.ty)) + 20.0)
	return {"c": c + Vector2(0, 10.0), "r": r, "a0": -PI * 0.82, "a1": -PI * 0.18}

func _bob() -> float:
	return sin(_tm * 2.0) * 6.0

# how the drone is drawn: its transform, the hull's size, the muzzle; from the fight's pieces when they are cut
func _drone_dims(body: String, g: Dictionary) -> Dictionary:
	var parts: Dictionary = BATTLE.DRONE_PARTS
	var look: Dictionary = parts.get(body, {})
	var ht := _t("res://drone/%s_hull.png" % body)
	var tl := _t("res://drone/%s_thruster_l.png" % body)
	var s: float = 1.0 + 0.07 * sin(_flourish * PI) - 0.14 * _snap
	var xf := Transform2D(sin(_tm * 0.8) * 0.05 + _aim, Vector2(s, s), 0.0, Vector2(g.c) + Vector2(0, -_bob()))
	if look.is_empty() or ht == null or tl == null:
		var bt := _body_tex(body)
		if bt == null:
			return {}
		var bw: float = minf(float(g.dw), float(g.dh) * 2.0 * bt.get_width() / bt.get_height())
		var bh: float = bw * bt.get_height() / bt.get_width()
		return {"u": 0.0, "xf": xf, "hw": bw, "hh": bh, "muzzle": xf * Vector2(0, -bh * 0.5)}
	var ar: float = float(tl.get_width()) / float(tl.get_height())
	var wu: float = float(look.hull_w) + float(look.thr_h) * ar * (2.0 * float(look.thr_out) + 1.0)
	var hh_u: float = float(look.hull_w) * ht.get_height() / ht.get_width()
	var tall: float = maxf(hh_u, float(look.thr_h) + absf(float(look.thr_y)) * hh_u * 2.0)
	if _t("res://drone/%s_extra.png" % body) != null:
		tall = maxf(tall, hh_u * 1.75)   # (the Wisp: the fin hangs 0.9 of the hull below its middle third)
	var u: float = minf(float(g.dw) / wu, float(g.dh) * 2.0 / tall)
	var hw: float = float(look.hull_w) * u
	var hh: float = hw * ht.get_height() / ht.get_width()
	return {"u": u, "xf": xf, "hw": hw, "hh": hh, "muzzle": xf * Vector2(0, -hh * 0.5 - 2.0)}

func _draw_stage() -> void:
	if not is_instance_valid(_stage):
		return
	var g := _geo()
	var body := _shown_body()
	var col := _el_col(body)
	_dims = _drone_dims(body, g)
	_draw_pad(g, col)
	if _demo_on():
		_draw_targets(g)
	var sup := _shown_support()
	var wm := _wingman_at(g)
	if sup != "" and float(wm.depth) < 0.0:
		_draw_wingman(sup, wm)
	_draw_drone(body, _shown_pod())
	if sup != "" and float(wm.depth) >= 0.0:
		_draw_wingman(sup, wm)
	# the Magnet Pod's coins (pictures: drawn here, their glints on the light)
	var coin := UIKit.ic("ic_coin", "ui_coin")
	for s in _shots:
		var sh: Dictionary = s
		if String(sh.k) != "coin" or float(sh.t) < 0.0 or coin == null:
			continue
		var u: float = clampf(float(sh.t) / float(sh.dur), 0.0, 1.0)
		var p := _curve(Vector2(sh.a), Vector2(sh.b), float(sh.side) * 60.0, u * u)
		var px: float = 22.0 * (1.0 - 0.45 * u)
		_cv.draw_texture_rect(coin, Rect2(p - Vector2(px, px) * 0.5, Vector2(px, px)), false, Color(1, 1, 1, minf(1.0, (1.0 - u) * 4.0)))

# THE HOVER PAD: the Hero tab's stand (Luna's pool and rings) in the drone's element colour; a soft dark shadow
# under it that shrinks and fades as it bobs up
func _draw_pad(g: Dictionary, col: Color) -> void:
	var pc: Vector2 = g.pad
	var own := _t(PAD_ART)   # Luna's own drone pad, once painted (same 2:1 layout as the stand's pool); else the stand's
	var pool := own if own != null else _t("res://gear/stand_pool.png")
	var w: float = _pad_w(g)
	if own != null:
		var oh: float = w * own.get_height() / own.get_width()
		_cv.draw_texture_rect(own, Rect2(pc.x - w * 0.5, pc.y - oh * 0.5, w, oh), false)
	elif pool != null:
		var br: float = 1.0 + 0.03 * sin(_tm * 0.9)
		var h: float = w * 0.5
		_cv.draw_set_transform(pc, 0.0, Vector2(br, br))
		_cv.draw_texture_rect(pool, Rect2(-w * 0.5, -h * 0.5, w, h), false, Color(col, 1.0).lerp(Color(0.9, 0.92, 1.0, 1.0), 0.55))
		_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_cv.draw_set_transform(pc, 0.0, Vector2(1.0, 0.3))
		_cv.draw_circle(Vector2.ZERO, w * 0.4, Color(0.03, 0.05, 0.1, 0.8))
		_cv.draw_arc(Vector2.ZERO, w * 0.4, 0.0, TAU, 64, Color(col, 0.5), 2.0, true)
		_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var up: float = clampf((_bob() + 6.0) / 12.0, 0.0, 1.0)   # 0 low .. 1 high
	var sw: float = float(g.dw) * 0.34 * (1.0 - 0.16 * up)
	var dark := Color(0.0, 0.01, 0.04)
	_cv.draw_set_transform(pc + Vector2(0, -4.0), 0.0, Vector2(1.0, 0.26))
	if Perf.lite():
		_cv.draw_circle(Vector2.ZERO, sw * 0.7, Color(dark, 0.3))
	else:
		Backdrop.soft_glow(_cv, Vector2.ZERO, sw, Color(dark, 0.42 * (1.0 - 0.3 * up)))
		Backdrop.soft_glow(_cv, Vector2.ZERO, sw * 0.55, Color(dark, 0.3 * (1.0 - 0.35 * up)))
	_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _pad_w(g: Dictionary) -> float:
	return clampf(float(g.dw) * 1.5, 220.0, float(g.w) * 0.9)

# the practice targets: faint hologram rings (never bugs); a hit lights one up
func _draw_targets(g: Dictionary) -> void:
	match DroneData.pod_job(_shown_pod()):
		"repair":
			var a := _arc_geo(g)
			_cv.draw_arc(Vector2(a.c), float(a.r), float(a.a0), float(a.a1), 48, Color(MEND, 0.16), 6.0, true)
			_cv.draw_arc(Vector2(a.c), float(a.r) + 5.0, float(a.a0), float(a.a1), 48, Color(MEND, 0.1), 1.5, true)
		"magnet":
			pass
		_:
			var tg := _targets(g)
			var holo := _t(TARGET_ART)   # Luna's hologram target, once painted; else these code rings
			for i in 3:
				var p: Vector2 = tg[i]
				var k: float = 1.0 + 0.6 * float(_hit[i])
				if holo != null:
					_cv.draw_texture_rect(holo, Rect2(p - Vector2(26, 26), Vector2(52, 52)), false, Color(1, 1, 1, clampf(0.45 * k, 0.0, 1.0)))
					continue
				_cv.draw_arc(p, 16.0, 0.0, TAU, 32, Color(HOLO, 0.24 * k), 1.6, true)
				_cv.draw_arc(p, 9.0, 0.0, TAU, 24, Color(HOLO, 0.18 * k), 1.2, true)
				_cv.draw_circle(p, 2.2, Color(HOLO, 0.35 * k))
				for q in 4:   # four ticks round it: a sight, not a creature
					var d := Vector2.from_angle(TAU * q / 4.0 + PI * 0.25)
					_cv.draw_line(p + d * 19.0, p + d * 24.0, Color(HOLO, 0.2 * k), 1.2, true)

func _wingman_at(g: Dictionary) -> Dictionary:
	var a: float = _tm * 0.8
	var rx: float = minf(float(g.dw) * 0.74, float(g.w) * 0.4)
	var depth: float = sin(a)
	var c: Vector2 = g.c
	var p := c + Vector2(cos(a) * rx, depth * 24.0 + 18.0 + sin(_tm * 2.6) * 3.0)
	return {"p": p, "depth": depth, "s": 0.82 + 0.18 * (depth * 0.5 + 0.5)}

func _draw_wingman(id: String, wm: Dictionary) -> void:
	var t := _support_tex(id)
	if t == null:
		return
	var px: float = 66.0 * float(wm.s)
	var ph: float = px * t.get_height() / t.get_width()
	var dim: float = 0.72 + 0.28 * (float(wm.depth) * 0.5 + 0.5)
	_cv.draw_texture_rect(t, Rect2(Vector2(wm.p) - Vector2(px, ph) * 0.5, Vector2(px, ph)), false, Color(dim, dim, dim, 1.0))

# the drone from the fight's own pieces: thrusters (spinning or beating, a beat late), the weapon pod, the hull,
# the Wisp's fin; the flat picture when a body has no pieces
func _draw_drone(body: String, pod: String) -> void:
	if _dims.is_empty():
		return
	var xf: Transform2D = _dims.xf
	var pt := _pod_tex(pod)
	if float(_dims.u) <= 0.0:
		var bt := _body_tex(body)
		var bw: float = _dims.hw
		var bh: float = _dims.hh
		_cv.draw_set_transform_matrix(xf)
		if pt != null:
			var pw0: float = bw * 0.4
			_cv.draw_texture_rect(pt, Rect2(-pw0 * 0.5, -bh * 0.35 - pw0 * pt.get_height() / pt.get_width() * 0.5, pw0, pw0 * pt.get_height() / pt.get_width()), false)
		_cv.draw_texture_rect(bt, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false)
		_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var parts: Dictionary = BATTLE.DRONE_PARTS
	var look: Dictionary = parts[body]
	var u: float = _dims.u
	var hw: float = _dims.hw
	var hh: float = _dims.hh
	var lag: float = -_aim * 0.4 + cos(_tm * 0.8) * 0.04
	for side in [-1.0, 1.0]:
		var tt := _t("res://drone/%s_thruster_%s.png" % [body, "l" if side < 0.0 else "r"])
		if tt == null:
			continue
		var th: float = float(look.thr_h) * u
		var tw: float = th * tt.get_width() / tt.get_height()
		var at := Vector2(side * (hw * 0.5 + tw * float(look.thr_out)), float(look.thr_y) * hh)
		var spin: float = _tm * 9.0 * side if bool(look.spin) else 0.0
		if float(look.get("flap", 0.0)) > 0.0:
			spin = -side * sin(_tm * 7.0) * float(look.flap)
		_cv.draw_set_transform_matrix(xf * Transform2D(lag * 0.5 + spin, at))
		_cv.draw_texture_rect(tt, Rect2(-tw * 0.5, -th * 0.5, tw, th), false)
	_cv.draw_set_transform_matrix(xf)
	if pt != null:
		var pw: float = 18.0 * u
		var ph: float = pw * pt.get_height() / pt.get_width()
		_cv.draw_texture_rect(pt, Rect2(-pw * 0.5, -hh * 0.35 - ph * 0.5, pw, ph), false)
	var ht := _t("res://drone/%s_hull.png" % body)
	_cv.draw_texture_rect(ht, Rect2(-hw * 0.5, -hh * 0.5, hw, hh), false)
	var et := _t("res://drone/%s_extra.png" % body)
	if et != null:   # the Wisp's middle fin, trailing
		var eh: float = hh * 0.9
		var ew: float = eh * et.get_width() / et.get_height()
		_cv.draw_set_transform_matrix(xf * Transform2D(sin(_tm * 5.0) * 0.12, Vector2(0, hh * 0.35)))
		_cv.draw_texture_rect(et, Rect2(-ew * 0.5, 0.0, ew, eh), false)
	_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# THE LIGHT: the pad's rings and beads, the drone's glow, the muzzle flash, the shots and what they hit
func _draw_light() -> void:
	if not is_instance_valid(_stage):
		return
	var g := _geo()
	var body := _shown_body()
	var col := _el_col(body)
	_draw_pad_light(g, col)
	if _dims.is_empty():
		return
	var xf: Transform2D = _dims.xf
	var gt := _t("res://drone/%s_glow.png" % body)
	var ht := _t("res://drone/%s_hull.png" % body)
	if gt != null and ht != null and float(_dims.u) > 0.0:
		var k: float = float(_dims.hw) / ht.get_width()
		var gs := gt.get_size() * k
		var ga: float = 0.55 + 0.25 * sin(_tm * 3.0) + 0.6 * _flash / 0.12 + 0.5 * _flourish
		_lt.draw_set_transform_matrix(xf)
		_lt.draw_texture_rect(gt, Rect2(-gs * 0.5, gs), false, Color(1, 1, 1, clampf(ga, 0.0, 1.0)))
		_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _flourish > 0.0:   # the level-up swell: a ring of its colour going out
		var fr: float = float(_dims.hw) * (0.6 + 1.1 * (1.0 - _flourish))
		_lt.draw_set_transform(xf.origin, 0.0, Vector2(1.0, 0.55))
		_lt.draw_arc(Vector2.ZERO, fr, 0.0, TAU, 64, Color(col, 0.7 * _flourish), 4.0, true)
		_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Backdrop.soft_glow(_lt, xf.origin, float(_dims.hw) * 0.7, Color(col, 0.5 * _flourish))
	var pod := _shown_pod()
	var ft := _t("res://drone/flash_%s.png" % pod)
	if _flash > 0.0 and ft != null:
		var fw: float = float(_dims.hw) * 0.9
		var fh: float = fw * ft.get_height() / ft.get_width()
		_lt.draw_set_transform(Vector2(_dims.muzzle), xf.get_rotation() - PI * 0.5, Vector2.ONE)
		_lt.draw_texture_rect(ft, Rect2(0, -fh * 0.5, fw, fh), false, Color(1, 1, 1, _flash / 0.12))
		_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var tg := _targets(g)
	for i in 3:   # a lit target glows
		if float(_hit[i]) > 0.0 and DroneData.pod_job(pod) == "attack":
			Backdrop.soft_glow(_lt, tg[i], 26.0, Color(HOLO, 0.5 * float(_hit[i])))
	_draw_shots(g, col)
	_draw_effects(g, col)

func _draw_pad_light(g: Dictionary, col: Color) -> void:
	var pc: Vector2 = g.pad
	var k: float = 0.55 + 0.2 * sin(_tm * 2.0) + 0.5 * _flourish
	if not Perf.lite():
		_lt.draw_set_transform(pc, 0.0, Vector2(1.0, 0.3))
		Backdrop.soft_glow(_lt, Vector2.ZERO, float(g.dw) * 0.5, Color(col, 0.45 * clampf(k, 0.0, 1.0)))
		_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var w: float = _pad_w(g)
	var h: float = w * 0.5
	var rect := Rect2(pc.x - w * 0.5, pc.y - h * 0.5, w, h)
	var beam := _t("res://gear/stand_beam.png")
	if beam != null:   # a faint lift of light from the pad toward the drone
		var bw: float = w * BEAM_W
		var bh: float = bw * beam.get_height() / beam.get_width()
		_lt.draw_texture_rect(beam, Rect2(pc.x - bw * 0.5, pc.y + h * 0.02 - bh, bw, bh), false, Color(col, 0.26 * k))
	var ra := _t("res://gear/stand_ring_a.png")
	var rb := _t("res://gear/stand_ring_b.png")
	if ra != null:
		_lt.draw_texture_rect(ra, rect, false, Color(col, clampf(0.65 * k + 0.12 * sin(_tm * 1.3), 0.0, 1.0)))
	if rb != null:
		_lt.draw_texture_rect(rb, rect, false, Color(col, clampf(0.55 * k + 0.12 * sin(_tm * 1.3 + 2.0), 0.0, 1.0)))
	if ra == null and rb == null:
		_lt.draw_set_transform(pc, 0.0, Vector2(1.0, 0.3))
		_lt.draw_arc(Vector2.ZERO, w * 0.4, 0.0, TAU, 64, Color(col, 0.5 * k), 2.0, true)
		_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	for spec in [[RING_A, 6, 0.35], [RING_B, 4, -0.55]]:   # the beads travelling round each ring
		var gg: Array = spec[0]
		var cen := Vector2(rect.position.x + float(gg[0]) * w, rect.position.y + float(gg[1]) * h)
		var rad := Vector2(float(gg[2]) * w, float(gg[3]) * h)
		var n: int = spec[1]
		for i in n:
			var a: float = _tm * float(spec[2]) + TAU * i / n
			var p := cen + Vector2(cos(a) * rad.x, sin(a) * rad.y)
			var front: float = 0.5 + 0.5 * sin(a)
			var al: float = clampf(k, 0.0, 1.0) * (0.25 + 0.7 * front)
			_lt.draw_circle(p, 1.6 + 2.6 * front, Color(col, al * 0.35))
			_lt.draw_circle(p, 0.9 + 1.2 * front, Color(1.0, 1.0, 1.0, al))

# a point on a bent path from a to b (`bend` px to the side at the middle)
func _curve(a: Vector2, b: Vector2, bend: float, u: float) -> Vector2:
	var mid := (a + b) * 0.5 + (b - a).orthogonal().normalized() * bend
	return a.lerp(mid, u).lerp(mid.lerp(b, u), u)

func _draw_shots(_g: Dictionary, col: Color) -> void:
	var bolt := _t("res://fx/bolt.png")
	var el := DroneData.body_element(_shown_body())
	var tinted: Texture2D = PilotRig.tinted(bolt, el) if bolt != null else null
	for s in _shots:
		var sh: Dictionary = s
		if float(sh.t) < 0.0:
			continue
		var u: float = clampf(float(sh.t) / float(sh.dur), 0.0, 1.0)
		match String(sh.k):
			"bolt":   # the fight's drone bolt, in the body's element
				if tinted == null:
					continue
				var a: Vector2 = sh.a
				var b: Vector2 = sh.b
				var p := a.lerp(b, u)
				var L: float = 30.0
				var bh: float = L * tinted.get_height() / tinted.get_width()
				var al: float = 1.0 - u if bool(sh.get("fade", false)) else 1.0
				_lt.draw_set_transform(p, (b - a).angle(), Vector2.ONE)
				_lt.draw_texture_rect(tinted, Rect2(-L * 0.85, -bh * 0.5, L, bh), false, Color(1, 1, 1, al))
				_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"missile":   # the fight's missile: its bolt in violet, on a curve
				if bolt == null:
					continue
				var p0 := _curve(Vector2(sh.a), Vector2(sh.b), float(sh.side) * 70.0, u)
				var p1 := _curve(Vector2(sh.a), Vector2(sh.b), float(sh.side) * 70.0, minf(u + 0.04, 1.0))
				for k in 4:   # a short smoke trail
					var pt := _curve(Vector2(sh.a), Vector2(sh.b), float(sh.side) * 70.0, maxf(u - 0.05 * (k + 1), 0.0))
					_lt.draw_circle(pt, 3.0 - k * 0.5, Color(0.85, 0.5, 1.0, 0.25 - k * 0.05))
				_lt.draw_set_transform(p0, (p1 - p0).angle(), Vector2.ONE)
				_lt.draw_texture_rect(bolt, Rect2(-22, -5.5, 28, 11), false, Color(0.85, 0.5, 1.0))
				_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"pulse":   # the Repair Pod's green pulses
				var pp := Vector2(sh.a).lerp(Vector2(sh.b), u * u * (3.0 - 2.0 * u))
				Backdrop.soft_glow(_lt, pp, 12.0, Color(MEND, 0.8))
				_lt.draw_circle(pp, 2.5, Color(1, 1, 1, 0.8))
			"coin":   # the Magnet Pod's pull: a faint line of the reach
				var cp := _curve(Vector2(sh.a), Vector2(sh.b), float(sh.side) * 60.0, u * u)
				Backdrop.soft_glow(_lt, cp, 10.0, Color(UIKit.GOLD, 0.35))
	if DroneData.pod_job(_shown_pod()) == "magnet" and not _shots.is_empty() and not _dims.is_empty():
		var o: Vector2 = Vector2(_dims.xf.origin)
		var r: float = float(_dims.hw) * (1.1 + 0.25 * fmod(_tm * 1.5, 1.0))
		_lt.draw_arc(o, r, 0.0, TAU, 48, Color(col, 0.25 * (1.0 - fmod(_tm * 1.5, 1.0))), 2.0, true)

func _draw_effects(g: Dictionary, col: Color) -> void:
	var imp := _t("res://fx/impact.png")
	var burst := _t("res://fx/pack1/burst_ring.png")
	for f in _fx:
		var fx: Dictionary = f
		if float(fx.t) < 0.0:
			continue
		var u: float = clampf(float(fx.t) / float(fx.dur), 0.0, 1.0)
		match String(fx.k):
			"impact":
				var sz: float = (44.0 if bool(fx.get("big", false)) else 30.0) * (0.7 + 0.6 * u)
				if imp != null:
					_lt.draw_set_transform(Vector2(fx.p), u * 2.0, Vector2.ONE)
					_lt.draw_texture_rect(imp, Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(col.lerp(Color.WHITE, 0.4), 1.0 - u))
					_lt.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					Backdrop.soft_glow(_lt, Vector2(fx.p), sz * 0.5, Color(col, 1.0 - u))
			"beam":   # the fight's beam: a violet line with a white core
				var a := 1.0 - u
				_lt.draw_line(Vector2(fx.p), Vector2(fx.q), Color(0.8, 0.5, 1.0, a), 4.0, true)
				_lt.draw_line(Vector2(fx.p), Vector2(fx.q), Color(1, 1, 1, a), 1.5, true)
			"burst":   # the missile's blast
				var r: float = 16.0 + 46.0 * u
				if burst != null:
					_lt.draw_texture_rect(burst, Rect2(Vector2(fx.p) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1.0, 0.7, 0.95, 1.0 - u))
				else:
					_lt.draw_arc(Vector2(fx.p), r, 0.0, TAU, 40, Color(1.0, 0.7, 0.95, 1.0 - u), 3.0, true)
				Backdrop.soft_glow(_lt, Vector2(fx.p), 30.0 * (1.0 - u * 0.5), Color(1.0, 0.6, 0.9, 0.6 * (1.0 - u)))
			"zap":   # the Spark Bot's hit jumping on: a crackling line, new every frame
				var a2 := Vector2(fx.p)
				var b2 := Vector2(fx.q)
				var pts := PackedVector2Array()
				var n := 7
				var nrm := (b2 - a2).orthogonal().normalized()
				for i in n + 1:
					var t := float(i) / n
					var jit: float = 0.0 if i == 0 or i == n else sin(_tm * 61.0 + i * 2.7) * 7.0
					pts.append(a2.lerp(b2, t) + nrm * jit)
				var ec := Heroes.element_color("scavenger")
				_lt.draw_polyline(pts, Color(ec, 0.9 * (1.0 - u)), 3.0, true)
				_lt.draw_polyline(pts, Color(1, 1, 1, 0.8 * (1.0 - u)), 1.2, true)
			"crit":   # the Night Bat's crit: a hot white-gold flash and a cross of light
				var cs: float = 30.0 + 30.0 * u
				Backdrop.soft_glow(_lt, Vector2(fx.p), cs, Color(1.0, 0.85, 0.5, 0.9 * (1.0 - u)))
				for q in 4:
					var d := Vector2.from_angle(TAU * q / 4.0 + PI * 0.25)
					_lt.draw_line(Vector2(fx.p) - d * cs * 0.9, Vector2(fx.p) + d * cs * 0.9, Color(1.0, 0.9, 0.6, 0.8 * (1.0 - u)), 2.0, true)
			"mend":   # the shield arc takes a pulse: a short bright stretch of it
				var ag := _arc_geo(g)
				var at: float = float(fx.get("ang", -PI * 0.5))
				_lt.draw_arc(Vector2(ag.c), float(ag.r), at - 0.22, at + 0.22, 16, Color(MEND, 0.9 * (1.0 - u)), 6.0, true)
				_lt.draw_arc(Vector2(ag.c), float(ag.r), float(ag.a0), float(ag.a1), 48, Color(MEND, 0.25 * (1.0 - u)), 3.0, true)
			"glint":   # a coin reaches the drone
				Backdrop.soft_glow(_lt, Vector2(fx.p), 18.0 * (1.0 - u), Color(UIKit.GOLD, 0.8 * (1.0 - u)))
			"guard":   # the Warden blocks a shot: a hex-blue shell flickers round it
				if not _dims.is_empty():
					var o: Vector2 = Vector2(_dims.xf.origin)
					var gr: float = float(_dims.hw) * 0.95
					var ga: float = sin(u * PI)
					_lt.draw_arc(o, gr, -PI * 0.95, -PI * 0.05, 40, Color(Heroes.element_color("frost"), 0.7 * ga), 4.0, true)
					Backdrop.soft_glow(_lt, o + Vector2(0, -gr * 0.6), gr * 0.5, Color(Heroes.element_color("frost"), 0.3 * ga))

# THE SHOW: what this body + weapon really does in a fight, at the practice targets
func _fire() -> void:
	if not is_instance_valid(_stage) or _dims.is_empty():
		return
	_fires += 1
	var g := _geo()
	var pod := _shown_pod()
	var body := _shown_body()
	var m: Vector2 = _dims.muzzle
	match DroneData.pod_job(pod):
		"repair":
			var ag := _arc_geo(g)
			for i in 3:
				var ang: float = lerpf(float(ag.a0), float(ag.a1), 0.2 + 0.3 * i)
				_shots.append({"k": "pulse", "t": -0.2 * i, "dur": 0.5, "a": m, "b": Vector2(ag.c) + Vector2.from_angle(ang) * float(ag.r), "ang": ang})
		"magnet":
			var c: Vector2 = Vector2(_dims.xf.origin)
			var from := [Vector2(14.0, float(g.ty) + 30.0), Vector2(float(g.w) - 14.0, float(g.ty) + 10.0), Vector2(30.0, c.y + 40.0), Vector2(float(g.w) - 30.0, c.y + 50.0)]
			for i in 4:
				_shots.append({"k": "coin", "t": -0.14 * i, "dur": 0.9, "a": from[i], "b": c, "side": 1.0 if i % 2 == 0 else -1.0})
		_:
			var tg := _targets(g)
			var ti: int = [1, 0, 2][_fires % 3]
			var to: Vector2 = tg[ti]
			_aim_to = clampf(wrapf((to - Vector2(g.c)).angle() + PI * 0.5, -PI, PI), -0.3, 0.3)
			_flash = 0.12
			match pod:
				"beam":
					var dir := (to - m).normalized()
					var end := to + dir * 160.0 if body == "wisp" else to   # the Wisp's beam goes on through
					_fx.append({"k": "beam", "t": 0.0, "dur": 0.2, "p": m, "q": end})
					_on_hit(ti, to, dir, "beam")
				"missile":
					_shots.append({"k": "missile", "t": 0.0, "dur": 0.62, "a": m, "b": to, "side": 1.0 if _fires % 2 == 0 else -1.0, "ti": ti})
				_:
					for i in 2:   # two quick bolts
						var off := Vector2(-5.0 if i == 0 else 5.0, 0.0)
						_shots.append({"k": "bolt", "t": -0.11 * i, "dur": 0.17, "a": m + off, "b": to + off * 0.4, "ti": ti if i == 0 else -2})
	if body == "warden" and _fires % 2 == 1:   # the Warden's block, now and then
		_fx.append({"k": "guard", "t": -0.3, "dur": 0.6})

# a shot reaches what it was fired at
func _arrive(sh: Dictionary) -> void:
	match String(sh.k):
		"bolt":
			var ti: int = int(sh.get("ti", -1))
			if ti == -1:
				return   # (the Wisp's bolt flying on after its hit)
			var dir := (Vector2(sh.b) - Vector2(sh.a)).normalized()
			if ti == -2:   # the second bolt of the pair: a hit, nothing more
				_fx.append({"k": "impact", "t": 0.0, "dur": 0.2, "p": sh.b, "big": false})
				return
			_on_hit(ti, Vector2(sh.b), dir, "bolt")
		"missile":
			var dir2 := (Vector2(sh.b) - Vector2(sh.a)).normalized()
			_on_hit(int(sh.ti), Vector2(sh.b), dir2, "missile")
		"pulse":
			_fx.append({"k": "mend", "t": 0.0, "dur": 0.4, "ang": float(sh.ang)})
		"coin":
			_fx.append({"k": "glint", "t": 0.0, "dur": 0.3, "p": sh.b})

# what the body adds to a hit: the Spark Bot's jump to two more, the Wisp's bolt through, the Night Bat's crit
func _on_hit(ti: int, p: Vector2, dir: Vector2, kind: String) -> void:
	if ti < 0 or ti > 2:
		return
	_hit[ti] = 1.0
	var body := _shown_body()
	var crit: bool = body == "bat" and _fires % 2 == 0
	_fx.append({"k": "impact", "t": 0.0, "dur": 0.24, "p": p, "big": crit or kind == "missile"})
	if kind == "missile":
		_fx.append({"k": "burst", "t": 0.0, "dur": 0.42, "p": p})
	if crit:
		_fx.append({"k": "crit", "t": 0.0, "dur": 0.38, "p": p})
	match body:
		"spark":
			var tg := _targets(_geo())
			var order: Array = [0, 1, 2]
			order.erase(ti)
			var from := p
			var delay := 0.06
			for j in order:
				var q: Vector2 = tg[int(j)]
				_fx.append({"k": "zap", "t": -delay, "dur": 0.22, "p": from, "q": q, "hit_ti": int(j)})
				from = q
				delay += 0.1
		"wisp":
			if kind == "bolt":
				_shots.append({"k": "bolt", "t": 0.0, "dur": 0.24, "a": p, "b": p + dir * 150.0, "ti": -1, "fade": true})

# ------------------------------------------------------------------ the SOCKETS
func _paint_sockets() -> void:
	if not is_instance_valid(_sockets):
		return
	TabKit.clear(_sockets)
	var data := _data()
	for i in 3:
		_sockets.add_child(_socket(i, data))

func _socket(i: int, data: Dictionary) -> Button:
	var dr := _dr()
	var b := Button.new()
	b.name = "Socket" + SOCKETS[i].capitalize()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 112)
	b.clip_contents = true
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var tex: Texture2D = null
	var name_t := ""
	var job: Array = []
	var col := UIKit.CYAN
	var state := ""   # "" a part, "nohangar", "pick"
	match i:
		0:
			var bid := String(dr.body)
			tex = _body_tex(bid)
			name_t = String(DroneData.BODIES[bid].name)
			job = [UIKit.ic(String(DroneData.BODY_JOB[bid][0])), String(DroneData.BODY_JOB[bid][1])]
			col = _el_col(bid)
		1:
			var pid := String(dr.pod)
			tex = _pod_tex(pid)
			name_t = String(DroneData.PODS[pid].name)
			job = _pod_job_chip(pid)
		_:
			var open: bool = DroneData.support_open(data)
			var sid := String(dr.get("support", ""))
			if not open:
				state = "nohangar"
			elif sid == "":
				state = "pick"
			else:
				tex = _support_tex(sid)
				name_t = String(DroneData.SUPPORT[sid].name)
				var jc := DroneData.support_chip(sid, DroneData.hangar_level(data))
				job = [UIKit.ic(String(jc[0])), String(jc[1])]
				col = DroneData.SUPPORT[sid].col
	TabKit.mark(b, col, _slot == i)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6.0
	v.offset_right = -6.0
	v.offset_top = 7.0
	v.offset_bottom = -7.0
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var kick := UIKit.title(SOCKETS[i], 10, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	kick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(kick)
	match state:
		"nohangar":   # no Hangar on the base: a quieter card that says what to do for a wingman (a tap: the three, and the way to the Hangar)
			b.modulate = Color(1, 1, 1, 0.8)
			var lk := TabKit.pic(UIKit.ic("ui_padlock"), 26.0, true)
			lk.size_flags_vertical = Control.SIZE_EXPAND_FILL
			v.add_child(lk)
			var l := UIKit.label(HANGAR_FIRST + "  ›", 11, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)   # (w1_prep, audit finding 6: it read "Hangar on your base": not a sentence, and nothing led there)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(l)
		"pick":   # a Hangar and no wingman yet: a pulsing outline, "Pick a wingman"
			var pl := Control.new()
			pl.name = "Pulse"
			pl.size_flags_vertical = Control.SIZE_EXPAND_FILL
			pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pl.draw.connect(func():
				var c := pl.size * 0.5
				var k: float = (0.15 + 0.8 * UIStates.pulse(_tm)) if _demo_on() else 0.8   # NEXT: the kit's slow pulse
				pl.draw_arc(c, 17.0 + 2.0 * k, 0.0, TAU, 40, Color(UIKit.CYAN, 0.35 + 0.5 * k), 2.0, true)
				pl.draw_line(c - Vector2(7, 0), c + Vector2(7, 0), Color(UIKit.CYAN, 0.9), 2.5, true)
				pl.draw_line(c - Vector2(0, 7), c + Vector2(0, 7), Color(UIKit.CYAN, 0.9), 2.5, true))
			v.add_child(pl)
			var l2 := UIKit.title("Pick a wingman", 11, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER)
			l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(l2)
		_:
			var holder := Control.new()
			holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
			holder.custom_minimum_size = Vector2(0, 40)
			holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.draw.connect(func():   # a faint light of its own colour behind the picture
				var c := holder.size * 0.5
				var r: float = minf(holder.size.x, holder.size.y) * 0.62
				for k in 6:
					holder.draw_circle(c, r * (1.0 - k * 0.13), Color(col, 0.016 + 0.006 * k)))
			var tr := TabKit.pic(tex, 40.0)
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			holder.add_child(tr)
			v.add_child(holder)
			var nl := UIKit.label(name_t, 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
			UIKit.fit(nl, 10)
			nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(nl)
			var jr := UIKit.iconed(job[0], String(job[1]), 12, UIKit.TEXT, 15.0)
			jr.alignment = BoxContainer.ALIGNMENT_CENTER
			jr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(jr)
	var slot := i
	b.pressed.connect(func(): _open_drawer(slot))
	UIKit.press_fx(b)
	if i < 2:
		UIKit.dot(b, _any_new(data, KINDS[i]))
	return b

# DAMAGE A SECOND (10 Dec, w1_prep; AUDIT-au_base.md finding 5). DISPLAY ONLY: no number of the drone changes.
# The page showed DroneData.numbers().dmg, a bare factor ("0.4 ATTACK": 0.4 of what? A first drone looked worthless).
# What the drone really does in a fight (battle.gd, the drone's shot) is, each time it fires,
#   shot_base(the weapon level of the hero on duty) x that factor,   twice for the Twin Blaster (two bolts a volley),
# once every `every` seconds. So damage a second = shot_base x dmg x bolts / every: the same maths, in a unit a
# player can read. The Lv.5 milestone (fire rate +20%) now shows in the number too. Crits, the Spark Bot's arc, the
# missile's splash and the fight's own boosts are not in it (they are not in the hero's ATTACK either).
const BOLTS := {"blaster": 2}   # bolts a volley (battle.gd: the default pod fires one each side)
var _wlv_c := -1
func _wlv() -> int:
	if _wlv_c < 0:
		var d := _data()
		var a := Arsenal.read(d)
		var hid := String(Heroes.selected(Heroes.read(d)))
		_wlv_c = Arsenal.level(a, hid, Arsenal.equipped(a, hid)) if a.has(hid) else 1
	return _wlv_c

func _dps(nums: Dictionary, pid: String) -> float:
	if not bool(nums.gun) or float(nums.every) <= 0.0:
		return 0.0
	return DroneData.shot_base(_wlv()) * float(nums.dmg) * float(int(BOLTS.get(pid, 1))) / float(nums.every)

# a weapon's one number: a gun shows the damage a second the drone has with it (the card's number), a job pod its job
func _pod_job_chip(pid: String) -> Array:
	var dr := _dr()
	var jc := DroneData.pod_chip(pid)
	var pn := DroneData.numbers(dr, String(dr.body), pid, int(dr.level))
	if bool(pn.gun):
		return [UIKit.ic("st_atk"), "%.1f/s" % _dps(pn, pid)]
	return [UIKit.ic(String(jc[0])), String(jc[1])]

# ------------------------------------------------------------------ the CARD: progression strip, stats, gold button
# THE CARD. Since 9 Dec it is THE ONE PROGRESSION CARD (tab_kit.gd "pgcard"), the same rows as the Base card and the
# Hero card, read top to bottom:
#   head       the strip: its stars, "Lv.N", the Core Pulse wait its levels cut, the level track (a tap: the ladder)
#   strength   three stat tiles (a tap: the ladder)
#   gives      "Lv.8 gives ATK 4.9 -> 5.2" in green: what THIS level buys; beside it the parts the level (or, at the
#              cap, the next star) asks for as chips with owned / needed; a tap on a chip: where to find it
#   milestone  "Milestone Lv.10: ..." in gold: the next milestone, apart from the line above
#   action     ONE gold button, where the hero page has his LEVEL UP: LEVEL UP, ASCEND at the cap, MAX at the top
func _paint_card(was: Dictionary, new_lvl: bool) -> void:
	if is_instance_valid(_card):
		_col.remove_child(_card)
		_card.queue_free()
	var dr := _dr()
	var body_id := String(dr.body)
	var pod_id := String(dr.pod)
	var lvl := int(dr.level)
	var dstar := DroneData.star(dr)
	var dcap := DroneData.level_cap(dr)
	# the strip: stars, Lv, the pulse wait; the track. A tap opens the whole ladder.
	var strip := Button.new()
	strip.name = "Strip"
	strip.set_meta("no_press", true)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		strip.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	strip.custom_minimum_size = Vector2(0, 60)
	strip.pressed.connect(_ladder_sheet)
	var sv := VBoxContainer.new()
	sv.set_anchors_preset(Control.PRESET_FULL_RECT)
	sv.add_theme_constant_override("separation", 2)
	sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(sv)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_stars(dstar))
	var lv_l := UIKit.title("Lv.%d" % lvl, 15, UIKit.TEXT)
	lv_l.name = "Lv"
	top.add_child(lv_l)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(gap)
	if Base.pulse_open(_data()):   # COOLDOWNS FROM LEVELLING: every drone level takes a little off the Core Pulse wait
		var pct: float = DroneData.pulse_cut(lvl) * 100.0
		var ptxt: String = ("-%d%%" % roundi(pct)) if is_equal_approx(pct, roundf(pct)) else ("-%.1f%%" % pct)
		# (w1_prep, audit finding 5: a round gold icon and "-0.5%" read as a coin discount: now the word says what it is)
		# The round gold Fuel picture is gone from it too (it is what made it a "discount"): Luna's small Core Pulse
		# picture drops in as icons/ic_pulse.png when she has painted it; until then the words stand alone.
		var pc := UIKit.iconed(UIKit.ic("ic_pulse"), "Pulse wait " + ptxt, 12, UIKit.SOFT, 15.0)
		pc.name = "PulseWait"
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(pc)
	top.add_child(_chevron())
	sv.add_child(top)
	_track = Control.new()
	_track.name = "Track"
	_track.custom_minimum_size = Vector2(0, 36)
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tlv := lvl
	var tcap := maxi(dcap, lvl)   # (an old save can hold a level over its body's cap: the gate sits after it)
	_track.draw.connect(func(): _draw_track(_track, tlv, tcap))
	sv.add_child(_track)
	# three stat tiles
	var nums := DroneData.numbers(dr, body_id, pod_id, lvl)
	var specs: Array = []
	if bool(nums.gun):
		specs = [[UIKit.ic("st_atk"), "%.1f" % _dps(nums, pod_id), "DAMAGE / S"], [UIKit.ic("st_rate", "st_atk"), "%.2f s" % float(nums.every), "RELOAD"], [UIKit.ic("st_aim"), "%d" % roundi(float(nums.range)), "RANGE"]]
	else:
		var jc := DroneData.pod_chip(pod_id)
		specs = [[UIKit.ic(String(jc[0])), String(jc[1]), ""], [UIKit.ic(String(DroneData.BODY_JOB[body_id][0])), String(DroneData.BODY_JOB[body_id][1]), ""]]
	# ONE gold button, and the parts it asks for as chips (owned / needed; a tap: where to find it)
	var chips: HBoxContainer = null
	var action: Button
	if lvl >= DroneData.MAX_LEVEL and dstar >= Gates.MAX_STAR:
		action = UIKit.ghost_button("MAX", 14)
		action.custom_minimum_size = Vector2(0, 56)
		action.disabled = true
	elif lvl >= dcap:
		var why := DroneData.why_not_star(_data(), dr)
		var asc: Button = host._ascend_btn(why, "Lv.%d first" % dcap)
		asc.name = "Ascend"
		UIKit.dot(asc, false)   # (w1_prep, audit finding 9: no red dot for "you can pay for it"; the lit gold button says so)
		asc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		asc.custom_minimum_size = Vector2(0, 56)
		asc.pressed.connect(func(): host._on_drone_star())
		var nd: Dictionary = DroneData.star_need(dr)
		chips = TabKit.price_pills(_data(), Dictionary(nd.get("mats", {})), DevTools.on)   # (the one price pattern: a tick when met, red have/need when short)
		if int(nd.get("coins", 0)) > 0:   # (ASCEND's coins: its button is the shared ascend button, a word only, so the coins stay a chip)
			chips.add_child(TabKit.need_chip("coins", _coins(), int(nd.get("coins", 0)), DevTools.on))
		Sources.tap_needs(asc, Dictionary(nd.get("mats", {})), int(nd.get("coins", 0)))
		action = asc
	else:
		var cost := DroneData.upgrade_cost(lvl)
		var needs: Dictionary = Materials.drone_need(lvl)   # (its line only since 2026-12-04)
		# THE ONE PRICE PATTERN (tab_kit.gd "price"; w1_prep, audit findings 1 and 5): the gain ONCE, on the green line
		# above ("Lv.7 gives Damage 3.6 → 3.9"; it stood a second time inside the button), the parts as pills beside
		# it, the gold button = LEVEL UP + the coin + the number
		var short_c: bool = _coins() < cost and not DevTools.on
		var up: Button = TabKit.price_btn("LEVEL UP", cost, short_c, short_c)
		up.name = "LevelUp"
		up.pressed.connect(_level_up)
		Sources.tap_needs(up, needs, cost)
		if not needs.is_empty():
			chips = TabKit.price_pills(_data(), needs, DevTools.on)
		action = up
	var p := TabKit.prog_card({"name": "Card", "sep": 8, "head": strip, "tiles": specs, "tile_tap": _ladder_sheet,
		"gives": _gives_line(dr), "needs": chips, "milestone": _milestone_line(dr), "action": action})
	var tiles: HBoxContainer = Dictionary(p.get_meta("rows")).tiles
	if new_lvl and bool(nums.gun):   # (pgcard) the ATK counts up from the old level's, a small green delta rises off it
		var old_n := DroneData.numbers(dr, body_id, pod_id, int(was.level))
		var lab: Label = tiles.get_child(0).get_meta("val")
		TabKit.upgrade_value(lab, "%.1f" % _dps(old_n, pod_id), "%.1f" % _dps(nums, pod_id))
	elif new_lvl:
		UIKit.pulse(tiles, 1.06)
	_card = p
	_col.add_child(p)

# "THIS LEVEL GIVES" (the card's green line): what the next level buys; at the cap, that it is the cap; at the top, so
func _gives_line(dr: Dictionary) -> String:
	var lvl := int(dr.level)
	var cap := DroneData.level_cap(dr)
	var st := DroneData.star(dr)
	if lvl >= DroneData.MAX_LEVEL and st >= Gates.MAX_STAR:
		return "Fully grown"
	if lvl >= cap:
		return "Lv.%d is its cap at %s" % [lvl, Gates.step_name(st)]
	var n0 := DroneData.numbers(dr, String(dr.body), String(dr.pod), lvl)
	if bool(n0.gun):
		var n1 := DroneData.numbers(dr, String(dr.body), String(dr.pod), lvl + 1)
		var d0 := _dps(n0, String(dr.pod))
		var d1 := _dps(n1, String(dr.pod))
		if absf(d1 - d0) > 0.04:
			return "Lv.%d gives Damage %.1f → %.1f" % [lvl + 1, d0, d1]
	if Base.pulse_open(_data()):
		return "Lv.%d gives Pulse wait -%.1f%%" % [lvl + 1, DroneData.PULSE_PER * 100.0]
	return "Lv.%d" % (lvl + 1)

# "NEXT MILESTONE" (the card's gold line): the next milestone on the track; at the cap, the next star and the cap it opens
func _milestone_line(dr: Dictionary) -> String:
	var lvl := int(dr.level)
	var cap := DroneData.level_cap(dr)
	var st := DroneData.star(dr)
	if lvl >= DroneData.MAX_LEVEL and st >= Gates.MAX_STAR:
		return ""
	if lvl >= cap:
		var ncap := Gates.level_cap("drone", st + 1)
		if ncap <= lvl:   # (an old save over its cap: the next star does not open a level yet, so no "cap Lv.4" under Lv.6)
			return "Next: ascend to %s" % Gates.step_name(st + 1)
		return "Next: ascend to %s · cap Lv.%d" % [Gates.step_name(st + 1), ncap]
	for m in DroneData.MILESTONES:
		if int(m[0]) > lvl:
			return "Milestone Lv.%d: %s · %d to go" % [int(m[0]), String(m[1]), int(m[0]) - lvl]
	return ""

# the body's stars: five, gold ones lit; red ones over them past the fifth
func _stars(star: int) -> Control:
	var c := Control.new()
	c.name = "Stars"
	c.custom_minimum_size = Vector2(5 * 17.0, 18.0)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in 5:
			var p := Vector2(8.0 + i * 17.0, c.size.y * 0.5)
			var lit: bool = i < Gates.gold(star)
			var red: bool = i < Gates.red(star)
			var col: Color = Gates.RED_COL if red else (Gates.GOLD_COL if lit else Color(1, 1, 1, 0.16))
			c.draw_colored_polygon(_star_pts(p, 7.5), col)
			if not lit:
				c.draw_polyline(_star_pts(p, 7.5, true), Color(1, 1, 1, 0.22), 1.0, true))
	return c

func _star_pts(c: Vector2, r: float, closed: bool = false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a: float = -PI * 0.5 + TAU * i / 10.0
		pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.45))
	if closed:
		pts.append(pts[0])
	return pts

func _chevron() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(12, 18)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var m := Vector2(c.size.x * 0.5, c.size.y * 0.5)
		c.draw_polyline(PackedVector2Array([m + Vector2(-3, -5), m + Vector2(2, 0), m + Vector2(-3, 5)]), UIKit.SOFT, 2.0, true))
	return c

# THE LEVEL TRACK (the state language): done = lit and filled; in use = bright with a ring; next = a pulsing
# outline; past the star cap = dark behind a gate (a padlock); Lv.5 and Lv.10 = the milestones' icons; the last
# level = a gold frame
func _draw_track(c: Control, lvl: int, cap: int) -> void:
	var n := DroneData.MAX_LEVEL
	var x0 := 10.0
	var x1: float = c.size.x - 10.0
	var y: float = c.size.y - 13.0
	var step: float = (x1 - x0) / float(n - 1)
	var at := func(i: int) -> Vector2: return Vector2(x0 + (i - 1) * step, y)
	c.draw_line(Vector2(x0, y), Vector2(x1, y), Color(1, 1, 1, 0.1), 3.0, true)
	if lvl > 1:
		c.draw_line(Vector2(x0, y), at.call(mini(lvl, n)), Color(UIKit.CYAN, 0.85), 3.0, true)
	var pulse: float = UIStates.pulse(_tm) if _demo_on() else UIStates.PARKED   # NEXT: the kit's slow pulse (parks with the demo loop)
	for i in range(1, n + 1):
		var p: Vector2 = at.call(i)
		if MILE_ICON.has(i):
			var reached: bool = lvl >= i
			c.draw_circle(p, 9.5, Color(0.04, 0.07, 0.13, 1.0))
			c.draw_arc(p, 9.5, 0.0, TAU, 28, Color(UIKit.GOLD, 0.95) if reached else Color(1, 1, 1, 0.22 if i <= cap else 0.1), 1.6, true)
			var ic := UIKit.ic(String(MILE_ICON[i]))
			if ic != null:
				c.draw_texture_rect(ic, Rect2(p - Vector2(6.5, 6.5), Vector2(13, 13)), false, Color(1, 1, 1, 1.0 if reached else (0.45 if i <= cap else 0.22)))
			continue
		# the shared kit's state language (ui_states.gd part 1): done = lit and filled, the level it stands on brightest;
		# next = the pulsing outline; later = a faint outline; past the star cap = dark behind the gate (its padlock)
		if i > cap:
			c.draw_circle(p, 2.4, Color(1, 1, 1, 0.12))
		elif i < lvl:
			UIStates.node(c, p, 3.6, UIStates.DONE, UIKit.CYAN)
		elif i == lvl:
			Backdrop.soft_glow(c, p, 12.0, Color(UIKit.CYAN, 0.6))
			UIStates.node(c, p, 5.0, UIStates.DONE, UIKit.CYAN)
			c.draw_arc(p, 7.5, 0.0, TAU, 24, Color(1, 1, 1, 0.9), 1.5, true)
		elif i == lvl + 1:
			UIStates.node(c, p, 5.0, UIStates.NEXT, UIKit.CYAN, UIStates.CIRCLE, pulse)
		else:
			UIStates.node(c, p, 3.6, UIStates.OPEN, UIKit.CYAN)
		if i == n:
			c.draw_arc(p, 8.0, 0.0, TAU, 24, Color(UIKit.GOLD, 0.8 if lvl >= n else 0.35), 1.6, true)
	if cap < n:   # the star cap: a gate with a padlock
		var gx: float = at.call(cap).x + step * 0.5
		c.draw_line(Vector2(gx, y - 10.0), Vector2(gx, y + 7.0), Color(Gates.GOLD_COL, 0.75), 2.0, true)
		var lk := UIKit.ic("ui_padlock")
		if lk != null:
			c.draw_circle(Vector2(gx, y - 16.0), 7.5, Color(0.04, 0.07, 0.13, 1.0))
			c.draw_texture_rect(lk, Rect2(Vector2(gx, y - 16.0) - Vector2(6, 6), Vector2(12, 12)), false, Color(Gates.GOLD_COL, 0.95))
	if _spark_t > 0.0 and _spark_lv >= 1 and _spark_lv <= n:   # a level up: a spark on its new dot
		var sp: Vector2 = at.call(_spark_lv)
		var k: float = _spark_t
		Backdrop.soft_glow(c, sp, 22.0 * k + 6.0, Color(UIKit.GOLD, 0.8 * k))
		for r in 8:
			var d := Vector2.from_angle(TAU * r / 8.0 + 0.3)
			c.draw_line(sp + d * (6.0 + 10.0 * (1.0 - k)), sp + d * (10.0 + 16.0 * (1.0 - k)), Color(1.0, 0.95, 0.7, k), 1.6, true)

# THE LADDER (a tap on the strip): the milestones, the pulse wait, every star with its cap and its power
func _ladder_sheet() -> void:
	var dr := _dr()
	var lvl := int(dr.level)
	var st := DroneData.star(dr)
	var body := String(dr.body)
	Sfx.play("tap")
	var r := _open_sheet()
	UIKit.sheet_head(r.body, {"kicker": "Drone ladder", "title": String(DroneData.BODIES[body].name), "pic": _body_tex(body), "pic_px": 84,
		"pic_col": _el_col(body), "sub": "Lv.%d of %d. Two levels a star." % [lvl, DroneData.MAX_LEVEL]})
	var rows := VBoxContainer.new()
	rows.name = "Ladder"
	rows.add_theme_constant_override("separation", 6)
	r.body.add_child(rows)
	for m in DroneData.MILESTONES:
		var ml := int(m[0])
		rows.add_child(TabKit.mile_row(UIKit.ic(String(MILE_ICON.get(ml, "st_atk"))), "Lv.%d" % ml, String(m[1]), lvl >= ml, "Lv.%d" % ml))
	if Base.pulse_open(_data()):
		rows.add_child(TabKit.mile_row(UIKit.ic("ic_energy"), "Every level", "Pulse wait -%.1f%%" % (DroneData.PULSE_PER * 100.0), true))
	# THE STARS (w1_prep, audit findings 5 and 15): the star he has and the NEXT one stand open; the ones after are
	# folded behind one quiet row (it was a dozen identical rows). A star that adds no power says only its cap
	# (the first row read "Power +0%").
	var later: Array = []
	for s in range(1, Gates.MAX_STAR + 1):
		if s < st:   # behind him: said by the star he stands on
			continue
		var row := TabKit.mile_row(UIKit.ic("q_star"), Gates.long_text(s).capitalize(), _star_line(s), st >= s, "Next" if s == st + 1 else "")
		row.name = "Star%d" % s
		if s <= st + 1:
			rows.add_child(row)
		else:
			later.append(row)
	if not later.is_empty():
		var more := UIKit.ghost_button("%d more stars" % later.size(), 13)
		more.name = "MoreStars"
		more.custom_minimum_size = Vector2(0, 50)
		rows.add_child(more)
		more.pressed.connect(func() -> void:
			Sfx.play("tap")
			more.queue_free()
			for lr in later:
				rows.add_child(lr)
			later.clear())
		more.tree_exiting.connect(func() -> void:   # (closed unfolded: the rows it never showed go with it)
			for lr in later:
				if is_instance_valid(lr) and not (lr as Node).is_inside_tree():
					(lr as Node).free())
	UIKit.fade_rows(rows)
	var cb := UIKit.ghost_button("Close", 13)
	cb.custom_minimum_size = Vector2(0, 44)   # (44: the device pass's smallest touch target)
	cb.pressed.connect(r.close)
	r.foot.add_child(cb)

# a star's row on the ladder: its level cap, and its power only when it adds some
func _star_line(s: int) -> String:
	var pw := roundi((DroneData.star_power(s) - 1.0) * 100.0)
	var cap := "Level cap %d" % Gates.level_cap("drone", s)
	return cap if pw <= 0 else "%s · Power +%d%%" % [cap, pw]

func _open_sheet() -> Dictionary:
	if is_instance_valid(_sheet):
		_sheet.queue_free()
	var r := UIKit.sheet_frame(host)
	_sheet = r.layer
	_sheet.z_index = 30
	return r

# ------------------------------------------------------------------ the DRAWER (a socket's parts, previewed live)
func _open_drawer(i: int) -> void:
	if _locked or not is_instance_valid(_stage):
		return
	if _slot == i:
		_close_drawer(true)
		return
	Sfx.play("tap")
	var was_open := is_instance_valid(_drawer)
	_close_drawer(false)
	_slot = i
	_pv = {}
	_catch = Button.new()
	_catch.name = "DrawerCatch"
	_catch.set_meta("no_press", true)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_catch.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_catch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catch.pressed.connect(func(): _close_drawer(true))
	_page.add_child(_catch)
	_drawer = PanelContainer.new()
	_drawer.name = "Drawer"
	var sb := UIKit.box(UIKit.CARD, UIKit.T_BORDER, 22.0)
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.set_content_margin_all(12)
	_drawer.add_theme_stylebox_override("panel", sb)
	UIKit.surface(_drawer, _slot_col(i), "sheet")
	_page.add_child(_drawer)
	_build_drawer(true)
	_drawer.size = Vector2(_page.size.x, _drawer.get_combined_minimum_size().y)
	_drawer.position = Vector2(0.0, _page.size.y if not was_open else _page.size.y - _drawer.size.y)
	_drawer.minimum_size_changed.connect(_place_drawer)
	_drawer.item_rect_changed.connect(_redraw_stage)   # the drone rises with the drawer (also when no idle loop runs: battery saver)
	_place_drawer()
	_paint_sockets()
	_back_mark()

# THE PHONE'S BACK closes the drawer first (app_guard.gd close_top_sheet looks at the page's own children only, and
# the drawer lives deep inside the pager): a tiny marker on the page names what Back does while the drawer is up.
# A sheet opened after it (the ladder, a confirm) sits above it and closes first.
func _back_mark() -> void:
	_drop_back_mark()
	if host == null or not (host is Node) or not (host as Node).is_inside_tree():
		return
	var mk := Control.new()
	mk.name = "DroneDrawerBack"
	mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mk.size = Vector2.ZERO
	var inner := Control.new()   # (close_top_sheet skips a layer with no children)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mk.add_child(inner)
	mk.set_meta("back", func(): _close_drawer(true))
	(host as Node).add_child(mk)
	_back_node = mk

func _drop_back_mark() -> void:
	if is_instance_valid(_back_node):
		_back_node.queue_free()
	_back_node = null

func _redraw_stage() -> void:
	if is_instance_valid(_cv):
		_cv.queue_redraw()
		_lt.queue_redraw()

func _slot_col(i: int) -> Color:
	match i:
		0: return _el_col(String(_dr().body))
		2: return Color(0.71, 0.55, 1.0)
	return UIKit.CYAN

# the drawer sits on the page's bottom edge, as tall as what it holds (it rises with SPATIAL)
const DRAWER_CAP := 0.7   # the drawer never covers more of the page than this (the drone stays in view above it)
func _place_drawer() -> void:
	if not is_instance_valid(_drawer) or not is_instance_valid(_page):
		return
	var h: float = minf(_drawer.get_combined_minimum_size().y, _page.size.y * DRAWER_CAP)
	_drawer.size = Vector2(_page.size.x, h)
	var y: float = _page.size.y - h
	if DisplayServer.get_name() == "headless":
		_drawer.position.y = y
	else:
		UIKit.mo().to(_drawer, "position:y", y, UIKit.MotionT.SPATIAL)

func _close_drawer(animate: bool) -> void:
	var had_pv := not _pv.is_empty()
	_slot = -1
	_pv = {}
	_drop_back_mark()
	if is_instance_valid(_catch):
		_catch.queue_free()
	_catch = null
	if is_instance_valid(_drawer):
		var d := _drawer
		_drawer = null
		if d.minimum_size_changed.is_connected(_place_drawer):
			d.minimum_size_changed.disconnect(_place_drawer)
		if animate and DisplayServer.get_name() != "headless" and is_instance_valid(_page):
			UIKit.mo().to(d, "position:y", _page.size.y + 8.0, UIKit.MotionT.SPATIAL)
			UIKit.mo().then(d, "position:y", d.queue_free)
		else:
			d.queue_free()
		if animate:
			Sfx.play("tap")
	if had_pv:
		_stage_info()
		if _demo_on():
			_snap = 1.0
	_redraw_stage()   # the drone back down on its pad (battery saver runs no idle loop to redraw it)
	if is_instance_valid(_sockets) and not _locked:
		_paint_sockets()

# the parts of the open socket: owned first, then (bodies) the ones for sale under a thin line, then the next one a
# pilot level opens; the comparison with the drone as it flies; one button
func _build_drawer(fresh: bool = false) -> void:
	if not is_instance_valid(_drawer):
		return
	TabKit.clear(_drawer)
	var data := _data()
	var dr := _dr()
	var kind: String = KINDS[_slot]
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_drawer.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.add_child(UIKit.title(SOCKETS[_slot], 16, UIKit.TEXT))
	var what := UIKit.label(String(SOCKET_FOR[_slot]), 12, UIKit.SOFT)   # what this socket is for (it takes the spacer's place)
	what.name = "SocketFor"
	what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	what.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	what.clip_text = true
	head.add_child(what)
	var x := UIKit.ghost_button("Close", 12)
	x.name = "DrawerClose"
	x.custom_minimum_size = Vector2(84, 44)
	x.pressed.connect(func(): _close_drawer(true))
	head.add_child(x)
	v.add_child(head)
	var owned: Array = []
	var sale: Array = []
	var next_id := ""
	var shown := _shown_of(kind)
	match kind:
		"body":
			var next_lv := 0
			for id in DroneData.BODIES:
				var sid := String(id)
				if DroneData.body_open(dr, sid, _plv()) or String(dr.body) == sid:
					owned.append(sid)
				elif DroneData.is_bought(sid):
					sale.append(sid)
				elif next_lv == 0 or int(DroneData.BODIES[sid].unlock) < next_lv:
					next_lv = int(DroneData.BODIES[sid].unlock)
					next_id = sid
		"pod":
			var next_lv2 := 0
			for id in DroneData.PODS:
				var pid := String(id)
				if _pod_open(pid) or String(dr.pod) == pid:
					owned.append(pid)
				elif next_lv2 == 0 or int(DroneData.PODS[pid].unlock) < next_lv2:
					next_lv2 = int(DroneData.PODS[pid].unlock)
					next_id = pid
		_:
			for sid in DroneData.SUPPORT_ORDER:
				owned.append(String(sid))
	# the part grids sit in the house list: on a short phone (480 x 800) the drawer's 70% cap is shorter than every
	# Chassis card + the comparison + the button, and the button fell off the bottom (review-kit4). The comparison and
	# the one button stay put under the list; the list scrolls only when it must.
	var grids := VBoxContainer.new()
	grids.name = "PartGrids"
	grids.add_theme_constant_override("separation", 10)
	var room := Control.new()   # room above the first row for a SELECTED card's lift (the list clips)
	room.custom_minimum_size = Vector2(0, 4)
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grids.add_child(room)
	grids.add_child(_part_grid(kind, owned, shown, data))
	var more: Array = sale.duplicate()
	if next_id != "":
		more.append(next_id)
	if not more.is_empty():
		var line := ColorRect.new()
		line.color = Color(1, 1, 1, 0.08)
		line.custom_minimum_size = Vector2(0, 1)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grids.add_child(line)
		grids.add_child(_part_grid(kind, more, shown, data))
	var ks := KineticScroll.new()
	ks.name = "PartList"
	ks.set_content(grids)
	v.add_child(ks)
	v.add_child(_compare_row(kind, shown, data))
	v.add_child(_drawer_foot(kind, shown, data))
	var need: float = grids.get_combined_minimum_size().y + 4.0
	var cap: float = (_page.size.y * DRAWER_CAP) if is_instance_valid(_page) else 0.0
	var rest: float = v.get_combined_minimum_size().y + 24.0   # (the drawer's own margins: 12 a side)
	ks.custom_minimum_size = Vector2(0, need if cap <= 0.0 else clampf(cap - rest, minf(need, 150.0), need))
	if fresh:   # (only as it rises: a pick rebuilds it in place, no blink of the whole drawer)
		UIKit.fade_rows(v)

func _shown_of(kind: String) -> String:
	match kind:
		"body": return _shown_body()
		"pod": return _shown_pod()
	return String(_pv.id) if String(_pv.get("kind", "")) == "support" else String(_dr().get("support", ""))

func _part_grid(kind: String, ids: Array, shown: String, data: Dictionary) -> GridContainer:
	var dr := _dr()
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var hl := DroneData.hangar_level(data)
	var sup_open: bool = DroneData.support_open(data)
	for id in ids:
		var sid := String(id)
		var o := {"h": 100.0, "sel": sid == shown}
		match kind:
			"body":
				o["tex"] = _body_tex(sid)
				o["name"] = String(DroneData.BODIES[sid].name)
				o["col"] = _el_col(sid)
				o["on"] = String(dr.body) == sid
				o["corner"] = UIKit.element_icon(DroneData.body_element(sid))
				o["job"] = [UIKit.ic(String(DroneData.BODY_JOB[sid][0])), String(DroneData.BODY_JOB[sid][1])]
				if DroneData.body_open(dr, sid, _plv()) or String(dr.body) == sid:
					o["new"] = _is_new(data, "body:" + sid)
				elif DroneData.is_bought(sid):
					o["dim"] = true
					if DroneData.premium(sid):
						o["price"] = UIKit.price(UIKit.ic("ic_crystal", "ui_crystal"), DroneData.crystal_price(sid), int(data.get("crystals", 0)) >= DroneData.crystal_price(sid), 13)
					else:
						var cc := int(Dictionary(DroneData.BODIES[sid].cost).get("coins", 0))
						o["price"] = UIKit.price(UIKit.ic("ic_coin", "ui_coin"), cc, _coins() >= cc, 13)
				else:
					o["lock"] = "Pilot Lv.%d" % int(DroneData.BODIES[sid].unlock)
			"pod":
				o["tex"] = _pod_tex(sid)
				o["name"] = String(DroneData.PODS[sid].name)
				o["on"] = String(dr.pod) == sid
				o["job"] = _pod_job_chip(sid)
				if _pod_open(sid) or String(dr.pod) == sid:
					o["new"] = _is_new(data, "pod:" + sid)
				else:
					o["lock"] = "Pilot Lv.%d" % int(DroneData.PODS[sid].unlock)
			_:
				var jc := DroneData.support_chip(sid, hl)
				o["tex"] = _support_tex(sid)
				o["name"] = String(DroneData.SUPPORT[sid].name)
				o["col"] = DroneData.SUPPORT[sid].col
				o["on"] = sup_open and String(dr.get("support", "")) == sid
				o["job"] = [UIKit.ic(String(jc[0])), String(jc[1])]
				if not sup_open:   # (no Hangar yet: not three dim cards all reading "Hangar"; each wingman by its name and its job, to look at)
					o["dim"] = true
					o.erase("job")
					o["price"] = UIKit.label(String(SUPPORT_WORD.get(sid, "")), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		var card := TabKit.pick_card(o)
		card.name = "Part_" + sid
		var pick := sid
		card.pressed.connect(func(): _preview(kind, pick))
		grid.add_child(card)
	return grid

# a pick in the drawer: the stage shows it at once (a snap-in, and it fires soon); NEW is seen
func _preview(kind: String, id: String) -> void:
	var data := _data()
	if kind != "support" and TabKit.mark_seen(data, "drone", [kind + ":" + id], _open_ids()):
		host._write_data(data)
	var saved := String(_dr().get(kind, ""))
	_pv = {} if id == saved else {"kind": kind, "id": id}
	Sfx.play("tap")
	if _demo_on():
		_snap = 1.0
		_clock = maxf(_clock, DEMO_EVERY - 0.35)
	_stage_info()
	_build_drawer()
	if kind != "support":
		_paint_sockets()   # (a NEW dot may have gone)

# the drone with the pick against the drone as it flies: green up, red down
func _compare_row(kind: String, shown: String, data: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Compare"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	row.custom_minimum_size = Vector2(0, 32)
	var dr := _dr()
	if kind == "support":
		if shown != "":
			var jc := DroneData.support_chip(shown, DroneData.hangar_level(data))
			row.add_child(TabKit.stat_chip(UIKit.ic(String(jc[0])), String(jc[1]), "", 14))
			var ln := UIKit.label(String(DroneData.SUPPORT_LINE[shown]), 12, UIKit.SOFT)
			row.add_child(ln)
		elif not DroneData.support_open(data):   # no Hangar yet: what he is working towards, in one line
			var wl := UIKit.label("Tap one to see what it does.", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			wl.name = "WingmanWhy"
			row.add_child(wl)
		return row
	var lvl := int(dr.level)
	var now := DroneData.numbers(dr, String(dr.body), String(dr.pod), lvl)
	var then := DroneData.numbers(dr, shown if kind == "body" else String(dr.body), shown if kind == "pod" else String(dr.pod), lvl)
	if bool(now.gun) or bool(then.gun):   # (damage a second, as the card says it: _dps)
		row.add_child(_delta(UIKit.ic("st_atk"), _dps(now, String(dr.pod)), _dps(then, shown if kind == "pod" else String(dr.pod)), "%.1f/s", true))
	if bool(now.gun) and bool(then.gun):
		row.add_child(_delta(UIKit.ic("st_rate", "st_atk"), float(now.every), float(then.every), "%.2f s", false))
	if kind == "body":
		row.add_child(_delta(UIKit.ic("st_aim"), float(now.range), float(then.range), "%d", true))
	elif not bool(then.gun):
		var jc2 := DroneData.pod_chip(shown)
		row.add_child(TabKit.stat_chip(UIKit.ic(String(jc2[0])), String(jc2[1]), "", 14))
	return row

# one number of the comparison: the pick's value, green when better, red when worse, with the old one before it
func _delta(icon: Texture2D, a: float, b: float, fmt: String, more_is_better: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(UIKit.CARD_HI, 14, Vector2(10, 4)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.add_child(TabKit.pic(icon, 17.0))
	var same: bool = absf(a - b) < 0.005
	var dir: int = 0 if same else (1 if (b > a) == more_is_better else -1)
	var fa: String = (fmt % roundi(a)) if fmt == "%d" else (fmt % a)
	var fb: String = (fmt % roundi(b)) if fmt == "%d" else (fmt % b)
	if dir != 0:
		h.add_child(UIKit.label(fa, 12, UIKit.SOFT))
		h.add_child(UIKit.label(TabKit.ARROW, 11, UIKit.SOFT))
	var col: Color = TabKit.GOOD if dir > 0 else (UIKit.RED if dir < 0 else UIKit.TEXT)
	var bl := UIKit.title(fb, 14, col)
	bl.name = "Then"
	h.add_child(bl)
	p.add_child(h)
	return p

func _drawer_foot(kind: String, shown: String, data: Dictionary) -> Control:
	var dr := _dr()
	var foot := VBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", 6)
	if kind == "support":
		var open: bool = DroneData.support_open(data)
		var cur := String(dr.get("support", ""))
		if not open:   # the way there: the Hangar's own sheet on the Base tab (it has the BUILD button)
			var hg := UIKit.teal_button(HANGAR_FIRST, 15)
			hg.name = "GoHangar"
			hg.icon = Base.pic("hangar", 1)
			hg.expand_icon = true
			hg.add_theme_constant_override("icon_max_width", 28)
			hg.custom_minimum_size = Vector2(0, 54)
			hg.pressed.connect(_go_hangar)
			foot.add_child(hg)
		elif shown == "":
			var hint := UIKit.label("Pick one to fly beside your drone.", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
			hint.custom_minimum_size = Vector2(0, 54)
			hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			foot.add_child(hint)
		elif shown == cur:
			var home := UIKit.teal_button("Send home", 14)
			home.custom_minimum_size = Vector2(0, 54)
			home.pressed.connect(func(): _use("support", ""))
			foot.add_child(home)
		else:
			var go := UIKit.gold_button("EQUIP", 18)
			go.name = "Use"
			go.custom_minimum_size = Vector2(0, 54)
			go.pressed.connect(func(): _use("support", shown))
			foot.add_child(go)
		return foot
	var is_body: bool = kind == "body"
	var open2: bool = DroneData.body_open(dr, shown, _plv()) if is_body else _pod_open(shown)
	if String(dr[kind]) == shown:
		var u := UIKit.ghost_button("In use", 14)
		u.custom_minimum_size = Vector2(0, 54)
		u.disabled = true
		foot.add_child(u)
	elif open2:
		var use := UIKit.gold_button("EQUIP", 18)
		use.name = "Use"
		use.custom_minimum_size = Vector2(0, 54)
		use.pressed.connect(func(): _use(kind, shown))
		foot.add_child(use)
	elif is_body and DroneData.is_bought(shown):
		var def: Dictionary = DroneData.BODIES[shown]
		var c: Dictionary = def.cost
		var ub: Button
		if DroneData.premium(shown):
			ub = UIKit.gold_button("UNLOCK", 17)
		else:
			# (the one price pattern, tab_kit.gd: its parts as pills over the button, the button = UNLOCK + coin + number.
			# It stays lit when he is short, as before: a press then says what is missing, or offers its crystal price.)
			var bparts: Dictionary = DroneData.parts_needed(shown)
			if not bparts.is_empty():
				foot.add_child(TabKit.price_pills(data, bparts, DevTools.on))
			ub = TabKit.price_btn("UNLOCK", int(c.get("coins", 0)))
			ub.name = "UnlockGo"
		ub.custom_minimum_size = Vector2(0, 58)
		var bid := shown
		ub.pressed.connect(func(): _unlock(bid))
		foot.add_child(ub)
		if DroneData.crystal_price(shown) > 0:
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 6)
			row.add_child(UIKit.label("or", 12, UIKit.SOFT))
			row.add_child(UIKit.price(UIKit.ic("ic_crystal", "ui_crystal"), DroneData.crystal_price(shown), int(data.get("crystals", 0)) >= DroneData.crystal_price(shown), 13))
			var mh := Fair.hint(DroneData.crystal_price(shown), 11)   # its real-money price while crystals are sold (fair.gd)
			if mh != null:
				row.add_child(mh)
			foot.add_child(row)
	else:
		var unlock: int = int((DroneData.BODIES if is_body else DroneData.PODS)[shown].unlock)
		var lr := UIKit.locked_chip_row("Pilot Lv.%d" % unlock)
		lr.custom_minimum_size = Vector2(0, 54)
		foot.add_child(lr)
	return foot

# "BUILD THE HANGAR" (w1_prep, audit finding 6): the locked Wingman socket was a dead end. Its words are a sentence now,
# and the button in its drawer opens the Hangar's own sheet on the Base tab (BaseTab.building_sheet, which holds the
# BUILD button). Nothing is bought here; base_tab.gd is not changed. A Hangar that no stage has opened yet: the
# sheet says so itself (its own padlock line).
const HANGAR_FIRST := "Build the Hangar"
const SUPPORT_WORD := {"shield": "Blocks hits", "collector": "Brings pickups", "medic": "Heals your hero"}
func _go_hangar() -> void:
	Sfx.play("tap")
	_close_drawer(false)
	if host == null or not is_instance_valid(host):
		return
	var ts: Object = host.get("_tabs_row")
	if ts != null and ts.has_method("tap"):
		ts.call("tap", 1)   # the Base tab (the Heroes page's own tab row slides there)
	var open_it := func() -> void:
		if not is_instance_valid(host):
			return
		host.call("_refresh_base")
		var bt: Object = host.get("_base_tab")
		if bt != null and is_instance_valid(bt) and bt.has_method("building_sheet"):
			bt.call("building_sheet", "hangar")
	if is_inside_tree() and DisplayServer.get_name() != "headless":
		get_tree().create_timer(0.32).timeout.connect(open_it)   # (once the tab has slid over)
	else:
		open_it.call()

# EQUIP (the gold button; "USE" until 9 Dec, now the Heroes page's word): the pick becomes the drone's; the drawer goes down, the card under it follows
func _use(kind: String, id: String) -> void:
	_dr()[kind] = id
	host._save_drone()
	Sfx.play("tap")
	_close_drawer(true)
	refresh()

# buy a body: coins + parts, or (asked first) its crystal price when short. The rules are DroneData's.
func _unlock(body: String) -> void:
	var def: Dictionary = DroneData.BODIES[body]
	var data := _data()
	var dr := DroneData.read(data)
	var why := DroneData.unlock(data, dr, body, false)
	if why != "":
		var price := DroneData.crystal_price(body)
		if price <= 0:
			host._toast(why)
			return
		var have := int(data.get("crystals", 0))
		var ok: bool = await host._confirm("Unlock %s?" % String(def.name), "%s\nUse %d crystals%s instead?" % [why, price, Fair.suffix(price)], "Use %d crystals" % price, have >= price, _body_tex(body))
		if not ok:
			return
		data = _data()
		dr = DroneData.read(data)
		why = DroneData.unlock(data, dr, body, true)
		if why != "":
			host._toast(why)
			return
	dr.body = body
	host.drone = dr
	data["drone"] = dr
	host._write_data(data)
	host.coins = int(data.get("coins", 0))
	Sfx.play("buy")
	Progress.bump("upgrades")
	host._toast("%s joins the hangar" % String(def.name))
	_close_drawer(true)
	refresh()

# ------------------------------------------------------------------ capture hooks (gear.gd passes them on)
func dbg(what: String, arg: String = "") -> void:
	match what:
		"sub", "slot":   # "1" chassis, "2" weapon, "3" wingman (the old sub-tab numbers), "0" none
			refresh(true)
			if int(arg) >= 1:
				_open_drawer(int(arg) - 1)
		"part":   # "body,wisp" / "pod,repair": its drawer, the part previewed
			refresh(true)
			var k := arg.get_slice(",", 0)
			_open_drawer(0 if k == "body" else 1)
			_preview(k, arg.get_slice(",", 1))
		"support":
			refresh(true)
			_open_drawer(2)
			_preview("support", arg if DroneData.SUPPORT.has(arg) else "medic")
		"level":
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_dr().level = int(_dr().level) + 1
			refresh()
			_flourish_up(int(_dr().level))
		"body":
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_dr().body = arg
			refresh()
		"ladder":
			refresh(true)
			_ladder_sheet()
		"demo":   # "0.4": the show fires that many seconds from now (pictures of a shot on its way)
			refresh(true)
			_clock = DEMO_EVERY - float(arg)
		"saver":   # the page as battery saver shows it (this run only: the save is not touched); "2" = with that drawer up
			Perf.apply("saver")
			refresh(true)
			if int(arg) >= 1:
				_open_drawer(int(arg) - 1)
