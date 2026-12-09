class_name AfkWallpaper
extends Control
# The "live wallpaper" behind the Home screen.
# A fake battle for atmosphere: the soldier sways above his base and shoots
# incoming enemies, enemies burst on the shield,
# Luna's floaters and a distant ship drift by, and the stage's planet hangs at the top (draw_home_planet). It cannot be touched, deals no damage,
# awards nothing and writes no saves.
#
# hub.gd tells it where it may fly (fly_top / fly_bottom) and which mood to
# use (set_elite). When a menu view opens, hub.gd hides and pauses this node.

const PILOT_H := 60.0
# H6 (DESIGN-DECISIONS.md 0.1, approved 8 Dec as a test): the HERO in the Home wallpaper 18 % bigger. Only he grows: the
# enemies, the shots and the planet keep their size. 1.0 = as before (the one number to change to go back).
const HERO_HOME_K := 1.18
const STRIP_DROP := 16.0       # the world s bottom edge, below the horizon line (full-size scene only)

const CYAN := Color(0.18, 0.9, 1.0)
const PURPLE := Color(0.71, 0.55, 1.0)

# The clean Home (Rudy, 2026-11-09): the fight plays SMALL and SHADOWED far away over the
# horizon, so the menu stays calm. The world is drawn full size here; the fight (bugs, bolts,
# pilot) is drawn by a child layer, scaled down and darkened. DISTANT false = the old full-size scene
# (it has no base: the turret strip went with the turrets, 2026-11-18).
const DISTANT := true
# Rudy 2026-12-03 (REVIEW-homeafk.md): bigger and clearer, so the hero on duty and this planet's bugs read
# at a glance (0.34 -> 0.5: 1.47x; the shade lifted from 0.6-0.76 to 0.86-0.98). Still under every button.
const FAR_SCALE := 0.5               # the fight's size on screen
const FAR_FLOOR := 0.93              # the world's bottom edge (hidden behind the nav), share of the screen height
const FAR_RIDGE := 0.40              # the horizon sits this many screen widths above that edge
const FAR_SHADE := Color(0.86, 0.89, 0.98)   # a touch dimmed and cool: far away, clearly readable
const PELLET_SCALE := 1.3            # a pellet a little fuller than in the fight, so it reads at this size (the rest as in the fight)
var _far: FarFight = null
var _far_fx: FarFight = null         # his shots, as light (added over the fight, like the fight's own light layer)
# CALMER THAN A FIGHT (DESIGN-DECISIONS.md A8 row 3 + the Home session, 8 Dec; REVIEW-home.md): the world may move, it
# never shouts. No damage numbers and no screen shake (it never had them), and now NO HIT FLASHES and NO BURSTS: a hit
# throws no sparks, a bug that is finished (or reaches the shield) fades out where it is (FADE_OUT_S, a little smaller)
# instead of a ring and seven sparks; a heavy weapon's kick is the normal one. Still under Battery saver and Reduce
# motion (Motion.ambient: a still placement, _place). false = the old bursts.
const CALM := true
const FADE_OUT_S := 0.35
var _fading: Array[Dictionary] = []   # finished bugs fading out: {e: the bug, life}

class FarFight extends Node2D:
	var wall
	var fx := false
	func _draw() -> void:
		if fx:
			wall.draw_shots(self)
		else:
			wall.draw_fight(self)

# The soldier stays between these two heights. DISTANT: the far fight's own band, in its own space, set by
# _layout only. hub.gd writes its screen numbers here every frame, AFTER the fight has stepped (Motion runs
# first); drawn with them, a bug was still invisible 110 px under the line where he already shot at it, and his
# shots stopped in the open sky (Rudy's phone notes 2026-12-04, item 4). Those writes are ignored now.
var _own_band := false
var fly_top := 220.0:
	set(v):
		if _own_band or not DISTANT:
			fly_top = v
var fly_bottom := 600.0:   # the base / horizon sits just under this
	set(v):
		if _own_band or not DISTANT:
			fly_bottom = v
var elite := false

var _t := 0.0
var play_top := -1.0:     # hub: the top of the PLAY ring on screen (-1 = not known)
	set(v):
		if absf(v - play_top) > 0.5:
			play_top = v
			_replace_if_still()
# HOME V4 (PAGE-SPECS.md 1.12, approved 8 Dec): the world has a zone of its own between the top bar and the mission card,
# and it takes the spare height. hub.gd tells where that zone is on screen (set_world); the far fight then stands in it:
# Luna's ground and its horizon just above the mission card (RIDGE_ABOVE), the bugs fading in under the zone's top. -1 =
# not told (the old placement: the horizon near the foot of the screen, the bugs under menu_floor).
const RIDGE_ABOVE := 18.0   # the horizon line sits this far above the zone's bottom (the mission card's top)
var world_top := -1.0
var world_bottom := -1.0
func set_world(top: float, bottom: float) -> void:
	if absf(top - world_top) < 0.5 and absf(bottom - world_bottom) < 0.5:
		return
	world_top = top
	world_bottom = bottom
	_layout()
	queue_redraw()
	if _far != null:
		_far.queue_redraw()
		_far_fx.queue_redraw()
	_replace_if_still()

# where Luna's ground meets its own lower edge on screen (the horizon is FAR_RIDGE screen widths above it)
func _floor_y() -> float:
	if world_bottom > 0.0:
		return world_bottom - RIDGE_ABOVE + size.x * FAR_RIDGE
	return size.y * FAR_FLOOR

var _spawn := 0.3         # (the first bugs come in at once: Home shows a fight, not an empty sky)
var _wave := 1.5
var _fire := 0.0
var _flash := 0.0
var _enemies: Array[Dictionary] = []
var _bullets: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _streaks: Array[Dictionary] = []
var _ship: Dictionary = {}
var _ship_timer := 14.0
var _streak_timer := 6.0
var _stars: Array = []
var _city: Array = []
var _soldier := Vector2(240, 480)
var _soldier_vx := 0.0
var _bank := 0.0
var _aim := Vector2.ZERO
var _has_aim := false
var _facing := 1.0
var _facing_s := 1.0   # eases toward _facing so turning round squeezes, not snaps
var _anim := PilotSprite.Anim.new()
var _rig_view: PilotRigView   # the new cut-out pilot (PilotRig.ENABLED); null = painted PilotSprite
var _hit_t := 9.0
# what his weapon fires, as the fight draws it (Shots): the key (his id for the second six, else his element),
# the shape (pellet / ball / stream / boulder / lance) and its glow colour; set by _load_pilot
var _shot_key := "ion"
var _shot_shape := "pellet"
var _shot_glow := CYAN
var _shot_n := 0
var _fire_t := 9.0                 # seconds since his last shot (the cone / ray looks)
var _fire_dir := Vector2.UP
var _run_pts := PackedVector2Array()   # the stream's ribbon, reused every frame

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	PilotSprite.load_style()
	_load_pilot()
	# Gear opens over Home: re-read the hero when Home shows again
	visibility_changed.connect(func(): if is_visible_in_tree(): _load_pilot())
	_stars = Backdrop.make_stars(80, 3)
	_city = Backdrop.make_city(46, 7)
	if DISTANT:
		_far = FarFight.new()
		_far.wall = self
		_far.modulate = FAR_SHADE
		add_child(_far)
	if PilotRig.ENABLED:
		_rig_view = PilotRigView.new()
		_rig_view.fight = true
		_rig_view.height = PILOT_H * HERO_HOME_K
		(_far if DISTANT else self).add_child(_rig_view)
	if DISTANT:
		_far_fx = FarFight.new()
		_far_fx.wall = self
		_far_fx.fx = true
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD   # light only, as in the fight (no dark edges)
		_far_fx.material = add
		_far.add_child(_far_fx)
	# AN AMBIENT LOOP (MOTION-STANDARD.md 3.8): the far fight runs at the panel rate while Home is in use; 20 s
	# after the last touch it goes on CALM (the screen held to 30 a second) instead of parking. Parking froze the
	# hero mid-sky, which looked like a bug on the phone (Rudy's phone notes 2026-12-04, item 4). It still parks
	# when a page covers Home, in battery saver and in reduced motion (no shots left hanging in the air then).
	Motion.ambient(self, _run, _park, 20.0, true)
	_place.call_deferred()   # placed and drawn at once, even where ambient loops never run (battery saver)

# A STILL PLACEMENT: everything put where it belongs and drawn, no time passing and NO SHOT. Where the ambient loop
# never runs (battery saver, Android "Remove animations") this is the only step there is: a shot fired in it hung
# at the barrel for good, muzzle flash and Tundra's / Blaze's cone with it (review of item 4). It runs again when
# hub tells where the menu ends (menu_floor / play_top), so the still picture matches the menu too.
var _still := false
var _place_queued := false
func _place() -> void:
	_place_queued = false
	_still = true
	_run(0.0)
	_still = false

func _replace_if_still() -> void:
	if not _place_queued and is_inside_tree() and not Motion.ambient_allowed():
		_place_queued = true
		_place.call_deferred()

# parked: the shots and sparks in the air go, one last redraw; the hero and the bugs hold where they are
func _park() -> void:
	_clear_shots()
	_sparks.clear()
	_rings.clear()
	_fading.clear()
	queue_redraw()
	if _far != null:
		_far.queue_redraw()
		_far_fx.queue_redraw()

func set_elite(value: bool) -> void:
	elite = value
	queue_redraw()

# The selected stage picks the painted world behind Home (its sector's "bg"); flipping
# stages cross-fades from the old world to the new one.
var stage := 1
var _roster: Array = ["scout"]
var _heavy := "drifter"            # the planet's heavy bug (the rare slow one)
var _light: Array = ["scout"]      # the rest
var _boss := ""   # "mini" / "boss" on stages that end with a Hive Mother
var _world := ""
var _world_prev := ""
var _world_fade := 1.0
func set_stage(value: int) -> void:
	stage = value
	# the bugs of this stage fly in the Home battle (the boss only looms on boss stages)
	_roster.clear()
	for wave in StageData.waves(stage):
		for entry in wave:
			var kind: String = entry[0]
			if not StageData.is_boss(kind) and not _roster.has(kind) and (EnemyRig.PARTS.has(kind) or EnemyRig.is_machine(kind)):
				_roster.append(kind)
	# only this planet's own family (Rudy 2026-12-03): its first stages also send the family before, the
	# fight eases them out; Home shows whose planet it is. Past MIX_ALL_FROM every family mixes, as in the fight.
	var fam: int = int(StageData.family_mix(stage)[0])
	var own_fam := String(StageData.ENEMIES[StageData.family_unit(fam, "scout")].get("family", ""))
	if stage < StageData.MIX_ALL_FROM:
		var own: Array = _roster.filter(func(k): return String(StageData.ENEMIES[k].get("family", "")) == own_fam)
		if not own.is_empty():
			_roster = own
	if _roster.is_empty():
		_roster = [StageData.family_unit(fam, "scout")]
	# the heavy one that comes in now and then: the family's drifter role, else its biggest bug
	_heavy = StageData.family_unit(fam, "drifter")
	if not _roster.has(_heavy):
		_heavy = String(_roster[0])
		for k in _roster:
			if float(StageData.ENEMIES[k].size) > float(StageData.ENEMIES[_heavy].size):
				_heavy = String(k)
	_light.clear()
	for k in _roster:
		if k != _heavy:
			_light.append(k)
	if _light.is_empty():
		_light.append(_heavy)
	_boss = StageData.boss_kind(stage)
	var key := String(StageData.sector(stage).get("bg", ""))
	if key != _world:
		_world_prev = _world
		_world = key
		_world_fade = 0.0 if _world_prev != "" else 1.0
	queue_redraw()

# ----------------------------------------------------------------- geometry

func _horizon_y() -> float:
	return fly_bottom + 14.0

func _shield_y(x: float) -> float:
	return Backdrop.shield_y(size, _horizon_y(), x)

# ------------------------------------------------------------------ update

func _layout() -> void:
	if DISTANT and _far != null:
		# the fight runs in a full-size space of its own; the layer shrinks it onto the horizon
		var bottom := size.y * 0.80
		_far.scale = Vector2(FAR_SCALE, FAR_SCALE)
		var ridge := _floor_y() - size.x * FAR_RIDGE   # the pilot hovers just in front of the horizon glow
		_far.position = Vector2(size.x * 0.5 * (1.0 - FAR_SCALE), ridge - (bottom - 20.0) * FAR_SCALE)
		# the haze line (where a bug starts to fade in) stays under the stage block on every screen: on a 16:9
		# phone or a tablet 30 % of the height put the bugs over the NEXT / ASCEND rows (review of item 4)
		var top := size.y * 0.30
		if world_top > 0.0:   # (Home V4) a bug is whole 30 under the world zone's top: it fades in right under the top bar
			top = (world_top + 30.0 - _far.position.y) / FAR_SCALE + FADE_FROM - 60.0
		elif menu_floor > 0.0:
			top = maxf(top, (menu_floor - _far.position.y) / FAR_SCALE + FADE_FROM + 20.0)
		top = minf(top, bottom - 150.0)
		var moved := top - fly_top
		_own_band = true
		fly_top = top
		fly_bottom = bottom
		_own_band = false
		if _seeded and absf(moved) > 0.5:   # the band moved (the menu's size came in, a resize): the bugs move with it
			for e in _enemies:
				e.pos.y += moved

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()
		queue_redraw()

func _run(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_layout()
	if _far != null:
		_far.queue_redraw()
		_far_fx.queue_redraw()
	_t += dt
	_fire_t += dt
	_hit_t += dt
	_world_fade = minf(_world_fade + dt / 0.6, 1.0)
	var want_dir := (_aim - _soldier).normalized() if _has_aim else Vector2.UP
	_anim.update(PilotSprite.pose_for(false, 0.0, want_dir, _has_aim), dt)
	_move_soldier(dt)
	if _rig_view:
		# calm Home pilot: rifle up when idle, aims at the bug he is shooting
		var rig_aim: float = (_aim - _soldier).angle() if _has_aim else -PI / 2.0 - 0.3
		_rig_view.update(dt, _soldier, rig_aim, clampf(_bank / 0.3, -1.0, 1.0), 1.0 + sin(_t * 0.6 + 1.0) * 0.15, cos(_t * 0.6) * 5.4)
	_spawn_enemies(dt)
	_shoot(dt)
	_step_world(dt)
	_ambient(dt)
	queue_redraw()

func _move_soldier(dt: float) -> void:
	# Slow, calm sway above the base, with only a small hover bob.
	var prev_x := _soldier.x
	var low := clampf(fly_bottom - 125.0, fly_top + 40.0, fly_bottom)   # (a little higher now he is bigger)
	if DISTANT and _far != null and play_top > 0.0:   # his feet stay clear of the PLAY ring on a short screen
		low = maxf(minf(low, (play_top - _far.position.y) / FAR_SCALE - PILOT_H * HERO_HOME_K * 0.9 - 12.0), fly_top + 40.0)
	_soldier = Vector2(
		size.x * 0.5 + sin(_t * 0.30) * size.x * 0.24 + sin(_t * 0.73) * size.x * 0.04,
		low + sin(_t * 0.6) * 9.0)
	_soldier_vx = lerpf(_soldier_vx, (_soldier.x - prev_x) / maxf(dt, 0.001), 0.1)
	# Lean toward what he is aiming at (plus a touch from his own movement).
	var aim_lean := 0.0
	if _has_aim:
		aim_lean = clampf(atan2(_aim.x - _soldier.x, _soldier.y - _aim.y) * 0.45, -0.32, 0.32)
	_bank = lerpf(_bank, aim_lean + clampf(_soldier_vx * 0.0015, -0.1, 0.1), 0.08)

func _spawn_enemies(dt: float) -> void:
	if not _seeded and size.y > 0.0:   # the first look: a few bugs already in the sky, a fight at once
		_seeded = true
		for k in 3:
			_enemies.append(_make_enemy(Vector2(size.x * (0.25 + 0.25 * float(k)) + randf_range(-30.0, 30.0), fly_top - 40.0 + float(k % 2) * 70.0), 38.0, false))
	_spawn -= dt
	if _enemies.size() < MIN_BUGS:   # the sky is never empty for long: the next bug comes in soon
		_spawn = minf(_spawn, 0.35)
	if _spawn <= 0.0:
		_spawn = randf_range(1.6, 2.6)
		_enemies.append(_make_enemy(Vector2(randf_range(50.0, size.x - 50.0), fly_top - 90.0), 38.0, false))
	_wave -= dt
	if _wave <= 0.0:
		_wave = randf_range(7.0, 10.0)
		var cx := randf_range(size.x * 0.3, size.x * 0.7)
		for i in 5:
			var off := float(i - 2)
			_enemies.append(_make_enemy(Vector2(cx + off * 34.0, fly_top - 90.0 - absf(off) * 24.0), 40.0, false))
		if elite or randf() < 0.3:
			_enemies.append(_make_enemy(Vector2(randf_range(70.0, size.x - 70.0), fly_top - 110.0), 24.0, true))

func _make_enemy(pos: Vector2, speed: float, heavy: bool) -> Dictionary:
	var kind: String = _heavy if heavy else String(_light[randi() % _light.size()])
	var sz: float = float(StageData.ENEMIES[kind].size) * 1.07
	return {"pos": pos, "speed": speed, "hp": 7.0 if heavy else 2.0, "heavy": heavy, "kind": kind,
		"r": sz * 0.28, "size": sz, "ph": randf() * TAU, "inc": 0.0}

# WHAT IS ON SCREEN (Rudy's phone notes 2026-12-04, item 4: "he shoots with no enemies on screen, the shots fly
# into space or hit an invisible wall"). A bug fades in out of the haze over 60 px (_draw_enemies); he only aims
# at one drawn at least 60 % (he used to aim at bugs not drawn yet, up to 140 px above the haze), and never at one
# whose shots in the air already finish it (inc: the damage on its way; a target that dies mid-volley left the
# rest of the volley flying at nothing). A shot that misses does not stop at a line in the open sky: it flies on
# off the top of the screen (behind the menu, which sits over the wallpaper), a little smaller the farther it goes.
const MIN_BUGS := 3        # fewer bugs than this in the sky: the next one comes in at once
const FADE_FROM := 100.0   # a bug starts to fade in this far above fly_top (far space) and is whole 60 further down
var _seeded := false       # the first bugs are placed (once the wallpaper has its size)

var menu_floor := -1.0:    # hub: the bottom of the stage block on screen (-1 = not known); the haze line stays under it
	set(v):
		if absf(v - menu_floor) > 0.5:
			menu_floor = v
			_layout()   # (at once: the frame hub first tells it is drawn with the right band too)
			if _far != null:
				_far.queue_redraw()
				_far_fx.queue_redraw()
			_replace_if_still()

func on_screen(e: Dictionary) -> bool:
	return float((e.pos as Vector2).y) >= fly_top - 64.0

# the top edge of the screen in far-fight space
func _screen_top() -> float:
	if DISTANT and _far != null:
		return -_far.position.y / FAR_SCALE
	return 0.0

# just past the bottom edge of the screen in far-fight space
func _screen_bottom() -> float:
	if DISTANT and _far != null:
		return (size.y - _far.position.y) / FAR_SCALE + 40.0
	return size.y + 20.0

# how big a shot is drawn at p (far-fight space): whole under the haze line; above it a miss flies on and shrinks a
# little with the distance (to 0.55 at the top edge of the screen); 0 once it is past that edge (gone)
func shot_alpha(p: Vector2) -> float:
	var entry := fly_top - 64.0
	if p.y >= entry:
		return 1.0
	var top := _screen_top()
	if p.y < top - 40.0:
		return 0.0
	return lerpf(0.55, 1.0, clampf((p.y - top) / maxf(entry - top, 1.0), 0.0, 1.0))

func _clear_shots() -> void:
	_bullets.clear()
	_flash = 0.0      # (no muzzle flash or cone left behind with no shot)
	_fire_t = 9.0
	for e in _enemies:
		e["inc"] = 0.0

func _nearest_enemy(from: Vector2, max_dist: float) -> int:
	var best := -1
	var best_d := max_dist
	for i in _enemies.size():
		var e: Dictionary = _enemies[i]
		# (and never at one already down past him: on a short screen a shot down at it missed and ended on the planet)
		if not on_screen(e) or float(e.get("inc", 0.0)) >= float(e.hp) - 0.01 or float((e.pos as Vector2).y) > from.y - 20.0:
			continue
		var d: float = from.distance_to(e.pos)
		if d < best_d:
			best_d = d
			best = i
	return best

# how each shape fires on Home: [seconds between shots, speed, damage, kick] (calm, close to the fight's feel)
const FIRE := {"pellet": [0.32, 420.0, 1.0, 1.0], "ball": [0.24, 340.0, 1.0, 1.0], "stream": [0.07, 460.0, 0.34, 0.5],
	"boulder": [0.85, 250.0, 4.0, 1.6], "lance": [0.75, 620.0, 2.0, 1.4]}

func _shoot(dt: float) -> void:
	_flash = maxf(_flash - dt, 0.0)
	_facing_s = move_toward(_facing_s, _facing, dt * 8.0)
	var idx := _nearest_enemy(_soldier, 520.0)
	_has_aim = idx >= 0
	if _has_aim:
		_aim = _enemies[idx].pos
		var ax: float = _aim.x - _soldier.x
		if absf(ax) > 12.0:
			_facing = -1.0 if ax > 0.0 else 1.0
	_fire -= dt
	if _fire <= 0.0 and _has_aim and not _still:
		var f: Array = FIRE.get(_shot_shape, FIRE["pellet"])
		_fire = float(f[0])
		var muzzle := _muzzle(_pose())   # (two blasters: the one whose turn it is)
		var spd := float(f[1])
		var dist := muzzle.distance_to(_aim)
		var lead: Vector2 = _aim + Vector2(0, float(_enemies[idx].speed) * dist / spd)
		_fire_dir = (lead - muzzle).normalized()
		_shot_n += 1
		var tgt: Dictionary = _enemies[idx]
		tgt["inc"] = float(tgt.get("inc", 0.0)) + float(f[2])
		_bullets.append({"pos": muzzle, "vel": _fire_dir * spd, "col": _shot_glow, "dmg": float(f[2]), "sn": _shot_n, "born": _t, "tgt": tgt})
		_flash = 0.07
		_fire_t = 0.0
		if _rig_view:
			_rig_view.fire(minf(float(f[3]), 1.0) if CALM else float(f[3]))   # (calm Home: a heavy shot kicks like a normal one)

func _step_world(dt: float) -> void:
	for e in _enemies:
		e.pos.y += e.speed * dt
		e.pos.x += sin(_t * 1.6 + e.ph) * 9.0 * dt
	# (lists thinned in place, back to front: no new lists every frame)
	var i := _bullets.size() - 1
	while i >= 0:
		var b: Dictionary = _bullets[i]
		b.pos += b.vel * dt
		var hit := false
		for e in _enemies:
			if not on_screen(e):   # (a miss flying on passes a bug still in the haze: no burst on something not drawn)
				continue
			if b.pos.distance_to(e.pos) < e.r + 3.0:
				e.hp -= float(b.dmg)
				hit = true
				if not CALM and (_shot_shape != "stream" or int(b.sn) % 3 == 0):   # a stream splashes on every third bolt, as in the fight (calm Home: no splash)
					for k in 3:
						_sparks.append({"pos": b.pos, "vel": Vector2(randf_range(-90, 90), randf_range(-90, 90)), "life": 0.28, "col": b.col})
				break
		# a miss flies on off the top of the screen (shot_alpha 0 past its edge), no wall in the sky. The sides:
		# past the screen's own edges (the far fight is drawn half size in the middle)
		if hit or shot_alpha(b.pos) <= 0.0 or b.pos.y > _screen_bottom() or b.pos.x < -size.x * 0.5 - 40.0 or b.pos.x > size.x * 1.5 + 40.0:
			var tg: Dictionary = b.get("tgt", {})
			if not tg.is_empty():
				tg["inc"] = maxf(float(tg.get("inc", 0.0)) - float(b.dmg), 0.0)
			_bullets.remove_at(i)
		i -= 1
	i = _enemies.size() - 1
	while i >= 0:
		var e: Dictionary = _enemies[i]
		if float(e.hp) <= 0.0:
			if CALM:
				_fading.append({"e": e, "life": FADE_OUT_S})
			else:
				_burst(e.pos, e.r, Color(1.0, 0.8, 0.4))
			_enemies.remove_at(i)
		elif e.pos.y >= Backdrop.limb_y(size, _horizon_y(), e.pos.x) - 6.0:
			if CALM:
				_fading.append({"e": e, "life": FADE_OUT_S})
			else:
				_burst(e.pos, e.r * 1.6, CYAN)
			_hit_t = 0.0
			_enemies.remove_at(i)
		i -= 1
	i = _fading.size() - 1
	while i >= 0:
		var fd: Dictionary = _fading[i]
		fd.life = float(fd.life) - dt
		if float(fd.life) <= 0.0:
			_fading.remove_at(i)
		i -= 1
	i = _sparks.size() - 1
	while i >= 0:
		var s: Dictionary = _sparks[i]
		s.pos += s.vel * dt
		s.life -= dt
		if s.life <= 0.0:
			_sparks.remove_at(i)
		i -= 1
	i = _rings.size() - 1
	while i >= 0:
		var r: Dictionary = _rings[i]
		r.life -= dt
		if r.life <= 0.0:
			_rings.remove_at(i)
		i -= 1

func _burst(p: Vector2, radius: float, col: Color) -> void:
	_rings.append({"pos": p, "life": 0.4, "max": 0.4, "r": radius * 2.6, "col": col})
	for k in 7:
		_sparks.append({"pos": p, "vel": Vector2(randf_range(-110, 110), randf_range(-110, 110)), "life": 0.4, "col": col})

func _ambient(dt: float) -> void:
	# (the code-drawn asteroids are gone: Rudy's phone notes 7 Dec, item 2, read them as outlines with a dark-blue
	# middle. Luna's painted floaters, Backdrop.draw_sky_layers, are the only drifting pieces now.)
	# a distant ship now and then
	_ship_timer -= dt
	if _ship.is_empty() and _ship_timer <= 0.0:
		var dir := 1.0 if randf() < 0.5 else -1.0
		_ship = {"x": -90.0 if dir > 0.0 else size.x + 90.0, "y": size.y * 0.14, "dir": dir}
	if not _ship.is_empty():
		_ship.x += _ship.dir * 9.0 * dt
		if _ship.x < -130.0 or _ship.x > size.x + 130.0:
			_ship = {}
			_ship_timer = randf_range(25.0, 40.0)
	# rare shooting stars
	_streak_timer -= dt
	if _streak_timer <= 0.0:
		_streak_timer = randf_range(6.0, 12.0)
		_streaks.append({"pos": Vector2(randf_range(0.0, size.x), randf_range(20.0, size.y * 0.3)), "vel": Vector2(randf_range(-160, -90), randf_range(120, 190)), "life": 0.7})
	var i := _streaks.size() - 1
	while i >= 0:
		var s: Dictionary = _streaks[i]
		s.pos += s.vel * dt
		s.life -= dt
		if s.life <= 0.0:
			_streaks.remove_at(i)
		i -= 1

# ------------------------------------------------------------------- drawing

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 12:
		var a := TAU * float(i) / 12.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)

func _soft_glow(c: Vector2, radius: float, col: Color) -> void:
	Backdrop.soft_glow(self, c, radius, col)   # (one batched picture, not fourteen circles: performance pass 2026-11-30)

func _draw() -> void:
	var shift: float = _soldier.x / maxf(size.x, 1.0) - 0.5
	if DISTANT:
		shift *= 0.3   # the far fight barely moves the sky
	if _world != "":
		var bottom := _floor_y() if DISTANT else _horizon_y() + STRIP_DROP
		if _world_fade < 1.0 and _world_prev != "":
			Backdrop.draw_world(self, size, bottom, _world_prev, _stars, _t, shift)
			Backdrop.draw_world(self, size, bottom, _world, _stars, _t, shift, smoothstep(0.0, 1.0, _world_fade))
		else:
			Backdrop.draw_world(self, size, bottom, _world, _stars, _t, shift)
		draw_home_planet()
	else:
		Backdrop.draw_sky(self, size, elite, _stars, _t, shift)
	for s in _streaks:
		draw_line(s.pos, s.pos - s.vel.normalized() * 34.0, Color(1, 1, 1, clampf(s.life, 0.0, 0.8)), 1.5, true)
	_draw_ship()
	if DISTANT:
		if _world == "":
			Backdrop.draw_horizon(self, size, _floor_y(), elite, _city, _t)
		return   # the fight is drawn small by the FarFight layer (draw_fight); no base strip
	_draw_boss(self)
	if _world == "":
		Backdrop.draw_horizon(self, size, _horizon_y(), elite, _city, _t)
	draw_fight(self, false)

# THE STAGE'S PLANET AT THE TOP (Rudy's phone notes 7 Dec, item 1; SETTLED-2026-12-07.md "Home"): a quarter disc at the
# top centre, cut by the screen's edge, about half of Luna's brightness with a soft haze on its rim (Backdrop.crown_home,
# cut by tools/cut_planet_crowns.gd). Always the selected stage's planet; a planet change cross-fades with the world
# (_world_prev / _world_fade). Drawn over the sky and under the far fight (a child layer), so every bug is drawn over it;
# the top bar and the stage block sit over it.
func draw_home_planet() -> void:
	if not DISTANT:
		return
	var f: float = smoothstep(0.0, 1.0, _world_fade)
	if f < 1.0 and _world_prev != "" and Backdrop.planet_of(_world_prev) != Backdrop.planet_of(_world):
		Backdrop.draw_home_planet(self, Backdrop.crown_home(_world_prev), size.x)   # (same disc: the new one over it is a true cross-fade)
		_home_clouds(_world_prev, 1.0 - f)
		Backdrop.draw_home_planet(self, Backdrop.crown_home(_world), size.x, f)
		_home_clouds(_world, f)
	else:
		Backdrop.draw_home_planet(self, Backdrop.crown_home(_world), size.x)
		_home_clouds(_world, 1.0)

# her cloud ring over the disc (key lunaart; Backdrop.draw_home_clouds): it turns with this wallpaper's own clock (_t),
# which only runs inside the ambient loop, so it stands still under Reduce motion and Battery saver
func _home_clouds(world: String, alpha: float) -> void:
	if Backdrop.crown_home(world) != null:
		Backdrop.draw_home_clouds(self, world, size.x, _t, alpha)

# The fight itself (bugs, bolts, hits, the pilot) onto canvas c: this node, or the FarFight layer.
func draw_fight(c: CanvasItem, boss: bool = true) -> void:
	if boss:
		_draw_boss(c)
	_draw_enemies(c)
	if not DISTANT:
		draw_shots(c)
	for r in _rings:
		var k: float = 1.0 - r.life / r.max
		c.draw_arc(r.pos, r.r * k, 0.0, TAU, 20, Color(r.col, (1.0 - k) * 0.7), 2.0, true)
	for s in _sparks:
		Backdrop.dot(c, s.pos, 1.6, Color(s.col, clampf(s.life * 3.0, 0.0, 1.0)))
	_draw_soldier(c)

# His shots as the fight draws them (Shots: the shape by his weapon class, the look by his element or his own
# style), on the light layer over the far fight. A stream is one ribbon from the barrel through its bolts.
func draw_shots(c: CanvasItem) -> void:
	if _shot_shape == "stream" and not _bullets.is_empty():
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var n := 0
		_run_pts.resize(_bullets.size() + 1)
		if _t - float(_bullets[_bullets.size() - 1].born) < 0.3 and _rig_view:
			_run_pts[0] = _rig_view.muzzle()
			n = 1
		for j in range(_bullets.size() - 1, -1, -1):   # newest first
			var p: Vector2 = _bullets[j].pos
			if (n > 0 and _run_pts[n - 1].distance_to(p) > Shots.STREAM_GAP) or p.y < fly_top - 64.0:   # (the ribbon stays in the fight's band; a miss flies on as bolts)
				break
			_run_pts[n] = p
			n += 1
		_run_pts.resize(n)
		Shots.draw_stream(c, _run_pts, _shot_key, _t, 340.0)
	if _fire_t < 0.16 and _rig_view:
		var look := Shots.stream_look(_shot_key) if _shot_shape == "stream" else ""
		if look == "cone":
			Shots.draw_cone(c, _rig_view.muzzle_of(-2), _fire_dir, 0.37, 240.0, _shot_key, _t)
		elif look == "ray":
			Shots.draw_ray(c, _rig_view.muzzle_of(-2), _fire_dir, 600.0, _shot_key, _t, clampf(1.0 - _fire_t / 0.16, 0.0, 1.0))
	for b in _bullets:
		var fade := shot_alpha(b.pos)   # (a miss flies off the top, a little smaller: far away)
		c.draw_set_transform(b.pos, (b.vel as Vector2).angle(), Vector2.ONE * (PELLET_SCALE if _shot_shape == "pellet" else 1.0) * fade)
		if not Shots.draw(c, _shot_shape, _shot_key, 1.0, int(b.sn), _t, _t - float(b.born)):
			c.draw_line(Vector2(-11, 0), Vector2.ZERO, b.col, 2.0, true)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_ship() -> void:
	if _ship.is_empty():
		return
	var p := Vector2(_ship.x, _ship.y)
	var d: float = _ship.dir
	var pts := PackedVector2Array([p + Vector2(-70 * d, 0), p + Vector2(-30 * d, -10), p + Vector2(40 * d, -8),
		p + Vector2(84 * d, 3), p + Vector2(40 * d, 12), p + Vector2(-30 * d, 10)])
	draw_colored_polygon(pts, Color(0.03, 0.045, 0.11, 0.7))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3]]), Color(CYAN, 0.16), 1.2, true)
	Backdrop.dot(self, p + Vector2(-72 * d, -3), 3.0, Color(CYAN, 0.55))
	Backdrop.dot(self, p + Vector2(-72 * d, 4), 3.0, Color(CYAN, 0.55))
	Backdrop.dot(self, p + Vector2(20 * d, -1), 1.6, Color(1.0, 0.4, 0.4, 0.7))

# The hero on duty, read from the save on Home: his weapon, look and build.
func _load_pilot() -> void:
	var d := {}
	if SaveIO.exists():
		var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
		if f:
			var parsed = SaveIO.read()
			if typeof(parsed) == TYPE_DICTIONARY:
				d = parsed
	PilotRig.set_gear(d)   # his weapon, visor and orb follow the gear (re-read when Home shows)
	HeroFight.apply_from(d)
	HeroFight.warm(PilotRig.fight_hero)
	var duty := Heroes.selected(Heroes.read(d))
	if _rig_view:
		_rig_view.height = PILOT_H * HERO_HOME_K * float(Heroes.ROSTER[duty].build.scale)   # his build (heroes), and H6
	# what he fires: as battle.gd asks it (Shots.shape_of under Heroes.style_of, by his weapon's class)
	_shot_key = Heroes.style_of(duty)
	var cls := GearData.weapon_class(String(GearData.read(d).equipped["Weapon"]))
	_shot_shape = Shots.shape_of(_shot_key, cls)
	_shot_glow = Shots.colours(_shot_key)[1]
	_clear_shots()

# On a boss stage the Hive Mother hangs high in the sky, out of reach, drifting slowly.
func _draw_boss(c: CanvasItem) -> void:
	if _boss == "":
		return
	var bid := StageData.boss_id(stage, _boss == "mini")   # the planet's boss (the Scrap Belt: the Queen, the Wrecker)
	var sz: float = float(StageData.ENEMIES[bid].size) * 1.35 * (0.4 if _boss == "mini" else 0.5)
	var p := Vector2(size.x * 0.5 + sin(_t * 0.35) * size.x * 0.18, fly_top + 40.0 + sin(_t * 0.9) * 8.0)
	if EnemyRig.is_machine(bid):
		EnemyRig.draw_machine(c, bid, p, sz, _t, 0.0)
	else:
		EnemyRig.draw_any(c, bid, p, sz, _t, 0.0)   # the Hive Mother, or the Hive's mini-boss the Thornwing

func _draw_enemies(c: CanvasItem) -> void:
	for e in _enemies:
		var a := clampf((e.pos.y - (fly_top - FADE_FROM)) / 60.0, 0.0, 1.0)   # fades in as it enters (under the stage block)
		_draw_one(c, e, a, 1.0)
	for fd in _fading:   # (calm Home) a finished bug fades out where it was, a little smaller, no burst
		var k: float = clampf(float(fd.life) / FADE_OUT_S, 0.0, 1.0)
		var fe: Dictionary = fd.e
		_draw_one(c, fe, k * clampf((fe.pos.y - (fly_top - FADE_FROM)) / 60.0, 0.0, 1.0), lerpf(0.8, 1.0, k))

func _draw_one(c: CanvasItem, e: Dictionary, a: float, grow: float) -> void:
	if EnemyRig.is_machine(String(e.kind)):   # the Scrap Belt machines (dev198)
		EnemyRig.draw_machine(c, String(e.kind), e.pos, float(e.size) * grow, _t, float(e.ph), sin(_t * 1.3 + e.ph) * 0.12, a)
	else:
		EnemyRig.draw_bug(c, String(e.kind), e.pos, float(e.size) * grow, _t, float(e.ph), sin(_t * 1.3 + e.ph) * 0.12, 0.0, 1.0, a)

func _muzzle(pose: String) -> Vector2:
	if _rig_view:
		return _rig_view.muzzle()
	return _soldier + PilotSprite.muzzle(pose, PILOT_H, _flip(pose)).rotated(_bank)

func _pose() -> String:
	return _anim.pose()

func _flip(_pose: String) -> bool:
	if _anim.pose().begins_with("aim"):
		return _facing_s < 0.0
	return _anim.mirrored()

func _draw_soldier(c: CanvasItem) -> void:
	var pose := _pose()
	if _has_aim:
		c.draw_line(_muzzle(pose), _aim, Color(_shot_glow, 0.08), 1.0, true)
	var turn: float = clampf(absf(_facing_s), 0.15, 1.0) if pose.begins_with("aim") else 1.0
	if not _rig_view:
		PilotSprite.draw(c, _soldier, PILOT_H, pose, _flip(pose), _bank, _t, 1.0, clampf(_soldier_vx * 0.02, -1.0, 1.0),
			smoothstep(0.0, 0.07, _flash), _anim.mix(), turn)
