extends RefCounted
# MOTION UNIT CHECKS (MOTION-STANDARD.md section 3.9; headless, run from smoke.gd): the spring core is right before
# any page leans on it.
#  - MSpring gives the same curve at 1/30, 1/60 and 1/120 s steps (within 0.5 u on a 300 u move), every token;
#  - every token settles (within 1 % of its move) inside the settle time of the table in section 2.2;
#  - Motion: a new target keeps the velocity; a spring born this frame waits for the next (first-frame rule);
#    Vector2 and Color properties; drive() paints; stop() hands the velocity back; reduced motion jumps but fades;
#  - the named bezier curves; VelocityTracker on synthetic samples; Gesture's direction lock; Perf.fight_cap.
#  - THE LINT RATCHET (section 4, phase 9): per menu script, the count of old-style motion (create_tween(,
#    TRANS_BACK, set_trans(, tween_property( with a number for its time, scroll_vertical =, ScrollContainer.new()
#    may only go DOWN from tools/dev/motion_lint.txt. Lower the file after a sweep with MOTION_LINT_WRITE=1 (it
#    refuses to write while any count went up).
# run() returns the failures (empty = all good).

const LINT_FILE := "res://tools/dev/motion_lint.txt"
const LINT_KINDS := ["create_tween(", "TRANS_BACK", "set_trans(", "tween_property(secs)", "scroll_vertical =", "ScrollContainer.new("]
# the fight's own scripts (their effects are not menu motion; phase 9's allow-list) and the motion core itself
const LINT_SKIP := ["battle.gd", "hero_fight.gd", "enemy_rig.gd", "shots.gd", "motion.gd", "motion_spring.gd"]

static func run() -> Array:
	var fails: Array = []
	_springs(fails)
	_motion(fails)
	_curves(fails)
	_tracker(fails)
	_gesture(fails)
	_fight_cap(fails)
	_kinetic(fails)
	fails.append_array(lint(OS.get_environment("MOTION_LINT_WRITE") == "1"))
	return fails

static func _ok(fails: Array, ok: bool, msg: String) -> void:
	if not ok:
		fails.append(msg)

# ---- MSpring ----
static func _curve(preset: Vector2, dt: float, secs: float) -> PackedFloat64Array:
	var s := MSpring.new()
	s.set_preset(preset)
	s.target = 300.0
	s.eps = 0.0   # (never snaps: the whole curve)
	var out := PackedFloat64Array()
	var n := roundi(secs / dt)
	var every := roundi((1.0 / 30.0) / dt)
	for i in n:
		s.step(dt)
		if (i + 1) % every == 0:
			out.append(s.x)
	return out

static func _springs(fails: Array) -> void:
	for nm: String in Motion.TOKENS:
		var p: Vector2 = Motion.TOKENS[nm]
		var a := _curve(p, 1.0 / 30.0, 0.6)
		var b := _curve(p, 1.0 / 60.0, 0.6)
		var c := _curve(p, 1.0 / 120.0, 0.6)
		var worst := 0.0
		for i in mini(a.size(), mini(b.size(), c.size())):
			worst = maxf(worst, maxf(absf(a[i] - b[i]), absf(a[i] - c[i])))
		_ok(fails, a.size() >= 17 and worst <= 0.5, "motion: %s gives the same curve at 30, 60 and 120 fps (off by %.3f u)" % [nm, worst])
		# settles within 1 % of the move inside the table's time
		var s := MSpring.new()
		s.set_preset(p)
		s.target = 1.0
		s.eps = 0.0
		var dt := 1.0 / 480.0
		var last_out := 0.0
		for i in roundi(1.5 / dt):
			s.step(dt)
			if absf(s.x - 1.0) > 0.01:
				last_out = (i + 1) * dt
		var want: float = Motion.SETTLE_S[nm]
		_ok(fails, last_out <= want + 0.01, "motion: %s settles within 1 %% in %.3f s (the table says %.2f s)" % [nm, last_out, want])
	# a big step (a slow frame) never explodes and lands where many small ones do
	var big := MSpring.new()
	big.set_preset(Motion.POP)
	big.target = 100.0
	big.eps = 0.0
	big.step(Motion.MAX_DT)
	big.step(Motion.MAX_DT)
	_ok(fails, is_finite(big.x) and absf(big.x) < 400.0, "motion: a 1/30 s step stays finite and sane (%.2f)" % big.x)
	# the snap: a settled spring sits exactly on its target with no speed
	var sn := MSpring.new()
	sn.set_preset(Motion.SETTLE)
	sn.target = 50.0
	var done := false
	for i in 120:
		if sn.step(1.0 / 60.0):
			done = true
			break
	_ok(fails, done and sn.x == 50.0 and sn.v == 0.0, "motion: a settled spring snaps to its target with no velocity")

# ---- Motion (a fresh instance, not the autoload: stepped by hand) ----
static func _motion(fails: Array) -> void:
	var M: Node = (load("res://motion.gd") as GDScript).new()
	var c := Control.new()
	var f0 := Engine.get_process_frames()
	M.call("to", c, "position:x", 300.0, Motion.SPATIAL)
	M.call("step_for_test", 1.0 / 60.0, f0)
	_ok(fails, c.position.x == 0.0, "motion: a spring born this frame does not move until the next (first-frame rule)")
	for i in 5:
		M.call("step_for_test", 1.0 / 60.0, f0 + 1 + i)
	var x5 := c.position.x
	var v5 := float(M.call("velocity", c, "position:x"))
	_ok(fails, x5 > 0.0 and v5 > 100.0, "motion: Motion.to moves the property (x %.1f, v %.1f)" % [x5, v5])
	M.call("to", c, "position:x", -100.0, Motion.SPATIAL)
	var v_after := float(M.call("velocity", c, "position:x"))
	_ok(fails, is_equal_approx(v_after, v5), "motion: a new target keeps the velocity (%.1f -> %.1f)" % [v5, v_after])
	M.call("step_for_test", 1.0 / 60.0, f0 + 10)
	# no jump: one frame moves it no further than its speed and the spring's pull can in 1/60 s
	var reach := absf(v5) / 60.0 + 0.5 * 700.0 * absf(x5 + 100.0) / 3600.0 + 0.5
	var v11 := float(M.call("velocity", c, "position:x"))
	_ok(fails, absf(c.position.x - x5) <= reach and v11 < v5, "motion: after a retarget it turns round smoothly (no jump: %.2f -> %.2f, v %.0f -> %.0f)" % [x5, c.position.x, v5, v11])
	for i in 120:
		M.call("step_for_test", 1.0 / 60.0, f0 + 11 + i)
	_ok(fails, c.position.x == -100.0 and not bool(M.call("moving", c, "position:x")), "motion: it settles on the new target and lets go (%.3f)" % c.position.x)
	# Vector2 and Color
	M.call("to", c, "scale", Vector2(0.95, 0.95), Motion.PRESS_IN)
	M.call("to", c, "modulate", Color(1, 1, 1, 0.0), Motion.FADE)
	for i in 60:
		M.call("step_for_test", 1.0 / 60.0, f0 + 200 + i)
	_ok(fails, c.scale == Vector2(0.95, 0.95) and c.modulate.a == 0.0 and int(M.call("count")) == 0, "motion: Vector2 and Color properties spring and settle (scale %s, alpha %.3f)" % [str(c.scale), c.modulate.a])
	# drive() paints a value that is not a property
	var seen: Array = []
	M.call("drive", c, &"bar", 0.0, 10.0, Motion.VALUE, func(x: float) -> void: seen.append(x))
	for i in 60:
		M.call("step_for_test", 1.0 / 60.0, f0 + 300 + i)
	_ok(fails, seen.size() > 5 and float(seen[seen.size() - 1]) == 10.0 and float(seen[0]) > 0.0, "motion: drive() paints every frame and ends on its target")
	# stop() hands back the velocity and freezes
	M.call("to", c, "position:y", 200.0, Motion.SETTLE, 900.0)
	M.call("step_for_test", 1.0 / 60.0, f0 + 400)
	M.call("step_for_test", 1.0 / 60.0, f0 + 401)
	var y1 := c.position.y
	var vs := float(M.call("stop", c, "position:y"))
	M.call("step_for_test", 1.0 / 60.0, f0 + 402)
	_ok(fails, vs > 0.0 and c.position.y == y1 and not bool(M.call("moving", c)), "motion: stop() freezes where it is and returns the velocity (%.1f)" % vs)
	# a finger's release velocity handed over (v0)
	M.call("to", c, "position:x", -100.0, Motion.SETTLE, 2000.0)
	M.call("step_for_test", 1.0 / 60.0, f0 + 500)
	M.call("step_for_test", 1.0 / 60.0, f0 + 501)
	_ok(fails, c.position.x > -100.0, "motion: a release velocity carries the thing on past its rest before it settles (%.1f)" % c.position.x)
	M.call("stop", c, "position:x")
	# kick: velocity added, target unchanged
	c.scale = Vector2.ONE
	M.call("kick", c, "scale:x", -1.5, Motion.POP)
	for i in 3:
		M.call("step_for_test", 1.0 / 60.0, f0 + 600 + i)
	var dipped := c.scale.x < 1.0
	for i in 60:
		M.call("step_for_test", 1.0 / 60.0, f0 + 610 + i)
	_ok(fails, dipped and c.scale.x == 1.0, "motion: kick() nudges and comes back to rest")
	# reduced motion: moves jump, fades stay
	M.set("reduced", true)
	M.call("to", c, "position:x", 77.0, Motion.SPATIAL)
	_ok(fails, c.position.x == 77.0 and not bool(M.call("moving", c, "position:x")), "motion: reduced motion jumps a move to its end")
	M.call("to", c, "modulate:a", 1.0, Motion.FADE)
	_ok(fails, bool(M.call("moving", c, "modulate:a")), "motion: reduced motion keeps a fade")
	M.set("reduced", false)
	# a freed object drops its springs on the next step
	var gone := Control.new()
	M.call("to", gone, "position:x", 50.0, Motion.SPATIAL)
	gone.free()
	M.call("step_for_test", 1.0 / 60.0, f0 + 900)
	M.call("step_for_test", 1.0 / 60.0, f0 + 901)
	var left := int(M.call("count"))
	_ok(fails, left <= 1, "motion: a freed object's springs are dropped (%d left)" % left)
	# nothing driving it: stop() / velocity() give a zero of the property's own type (a finger grabbing a still sheet)
	var vz: Variant = M.call("stop", c, "position")
	var vcz: Variant = M.call("velocity", c, "modulate")
	_ok(fails, typeof(vz) == TYPE_VECTOR2 and vz == Vector2.ZERO and typeof(vcz) == TYPE_COLOR and float(M.call("velocity", c, "position:x")) == 0.0,
		"motion: stop() / velocity() with nothing driving give Vector2.ZERO / a Color / 0.0 (%s, %s)" % [type_string(typeof(vz)), type_string(typeof(vcz))])
	# a paint callback that starts and stops other springs while the springs are being stepped
	var c2 := Control.new()
	var once: Array = []
	M.call("to", c, "position:x", 500.0, Motion.SPATIAL)
	M.call("drive", c, &"chain", 0.0, 10.0, Motion.VALUE, func(_x: float) -> void:
		if once.is_empty():
			once.append(true)
			M.call("stop", c, "position:x")
			M.call("to", c2, "rotation", 1.0, Motion.SNAP))
	for i in 90:
		M.call("step_for_test", 1.0 / 60.0, f0 + 1000 + i)
	_ok(fails, once.size() == 1 and is_equal_approx(c2.rotation, 1.0) and not bool(M.call("moving", c, "position:x")) and int(M.call("count")) == 0,
		"motion: springs started or stopped from a paint callback mid-step are handled (rot %.3f, %d left)" % [c2.rotation, int(M.call("count"))])
	c2.free()
	c.free()
	M.free()

# ---- curves ----
static func _curves(fails: Array) -> void:
	for i in Motion.CURVES.size():
		var cv: Vector4 = Motion.CURVES[i]
		var prev := -1.0
		var mono := true
		for k in 21:
			var y := Motion.bezier(cv, k / 20.0)
			if y < prev - 0.0001:
				mono = false
			prev = y
		_ok(fails, Motion.bezier(cv, 0.0) == 0.0 and Motion.bezier(cv, 1.0) == 1.0 and mono, "motion: curve %d starts at 0, ends at 1 and never goes back" % i)
	_ok(fails, Motion.bezier(Motion.CURVES[Motion.EMPH_DECEL], 0.3) > 0.7 and Motion.bezier(Motion.CURVES[Motion.EMPH_ACCEL], 0.5) < 0.3, "motion: EMPH_DECEL is quick then gentle, EMPH_ACCEL slow then quick")
	_ok(fails, absf(Motion.bezier(Vector4(0.0, 0.0, 1.0, 1.0), 0.37) - 0.37) < 0.002, "motion: a straight bezier gives back its input")

# ---- VelocityTracker ----
static func _tracker(fails: Array) -> void:
	var tr := VelocityTracker.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var t := 0
	var y := 0.0
	for i in 30:   # 1000 u/s upward, a sample about every 8 ms (jittered), a little noise in position
		var step := 8000 + rng.randi_range(-2000, 2000)
		t += step
		y -= 1000.0 * step / 1000000.0
		tr.add(t, Vector2(0, y + rng.randf_range(-0.3, 0.3)))
	var v := tr.velocity(t)
	_ok(fails, absf(v.y + 1000.0) < 20.0 and absf(v.x) < 20.0, "motion: VelocityTracker reads a 1000 u/s fling within 2 %% (%s)" % str(v))
	_ok(fails, tr.velocity(t + 40000) == Vector2.ZERO, "motion: a finger that rested 40 ms before lifting has no fling speed")
	# only the last 100 ms count: slow for a long while, then quick
	var tr2 := VelocityTracker.new()
	t = 0
	var x := 0.0
	for i in 15:
		t += 10000
		x += 1.0
		tr2.add(t, Vector2(x, 0))
	for i in 12:
		t += 8000
		x += 16.0
		tr2.add(t, Vector2(x, 0))
	var v2 := tr2.velocity(t)
	_ok(fails, absf(v2.x - 2000.0) < 60.0, "motion: VelocityTracker reads the last 100 ms only (%.0f u/s, want 2000)" % v2.x)
	var tr3 := VelocityTracker.new()
	tr3.add(1000, Vector2(5, 5))
	_ok(fails, tr3.velocity() == Vector2.ZERO, "motion: one sample has no speed")

# ---- KineticScroll (phase 3): the fling and the edge maths, stepped by hand (no tree, no frames) ----
static func _ks(len_px: float, content_px: float) -> KineticScroll:
	var ks := KineticScroll.new()
	ks.size = Vector2(480, len_px)
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, content_px)
	ks.set_content(c)
	ks._layout()
	return ks

static func _kinetic(fails: Array) -> void:
	var ks := _ks(800.0, 40000.0)
	_ok(fails, absf(ks.max_scroll() - 39200.0) < 1.0, "scroll: the list's room is content - view (%.0f)" % ks.max_scroll())
	# the fling glides v0 x TAU in all (within 2 %), the same at 30, 60 and 120 frames a second
	for v0: float in [300.0, 1500.0, 4000.0, 8000.0]:
		for hz: float in [30.0, 60.0, 120.0]:
			ks.scroll_to(1000.0, false)
			ks.fling(v0)
			var n := 0
			var at_tau := -1.0
			var t_tau := 0.0
			while ks._flinging and n < 4000:
				ks.step_for_test(1.0 / hz)
				n += 1
				if at_tau < 0.0 and float(n) / hz >= KineticScroll.TAU - 0.0001:
					at_tau = ks.scroll_y - 1000.0
					t_tau = float(n) / hz
			var went := ks.scroll_y - 1000.0
			var want := v0 * KineticScroll.TAU
			_ok(fails, absf(went - want) <= 0.02 * want, "scroll: a %.0f u/s fling at %d fps glides v0 x TAU = %.1f u (got %.1f)" % [v0, int(hz), want, went])
			var want_tau := KineticScroll.fling_at(v0, t_tau)
			_ok(fails, absf(at_tau - want_tau) <= 0.005 * want_tau + 0.5, "scroll: the fling follows y0 + v0 TAU (1 - exp(-t / TAU)) at %d fps (%.1f, want %.1f)" % [int(hz), at_tau, want_tau])
	# the cap and the floor
	ks.scroll_to(1000.0, false)
	ks.fling(50000.0)
	while ks._flinging:
		ks.step_for_test(1.0 / 60.0)
	_ok(fails, absf(ks.scroll_y - 1000.0 - KineticScroll.V_MAX * KineticScroll.TAU) <= 0.02 * KineticScroll.V_MAX * KineticScroll.TAU, "scroll: a fling is capped at V_MAX (%.0f u)" % (ks.scroll_y - 1000.0))
	ks.fling(40.0)
	_ok(fails, not ks._flinging, "scroll: under V_MIN there is no fling")
	# EDGES: the pull meets resistance and never passes STRETCH_MAX x the view; the stretch is at most 1.06
	var e := _ks(800.0, 3000.0)
	var mx := KineticScroll.STRETCH_MAX * 800.0
	var o := 0.0
	var prev := 0.0
	var mono := true
	for i in 4000:
		o = KineticScroll.resist(o, -1.0, mx)
		if o > prev:
			mono = false
		prev = o
	_ok(fails, mono and o < 0.0 and o > -mx and o < -0.8 * mx, "scroll: a long pull past the top grows ever slower and stays under %.0f u (%.2f)" % [mx, o])
	_ok(fails, is_equal_approx(KineticScroll.resist(-20.0, 5.0, mx), -15.0), "scroll: easing back from the edge is 1:1")
	e.scroll_to(0.0, false)
	e.drag_for_test(-5000.0)
	var mov: Node2D = e._mover
	_ok(fails, e.over_for_test() < 0.0 and e.over_for_test() > -mx and mov.scale.y > 1.0 and mov.scale.y <= 1.0 + KineticScroll.STRETCH_MAX + 0.0001 and absf(mov.position.y) < 0.001,
		"scroll: pulled past its top the list stretches (scale %.4f, at most 1.06) anchored at the top" % mov.scale.y)
	e.scroll_to(e.max_scroll(), false)
	e.drag_for_test(5000.0)
	var vl := 800.0
	var anchored := (mov.position.y + mov.scale.y * (vl + e.max_scroll())) - vl
	_ok(fails, e.over_for_test() > 0.0 and mov.scale.y <= 1.0 + KineticScroll.STRETCH_MAX + 0.0001 and absf(anchored) < 0.01, "scroll: past its end it stretches anchored at the bottom (the bottom stays put: %.3f)" % anchored)
	# let go: the stretch springs back with EDGE (within 1 % in the token's time, then rests)
	var f0 := Engine.get_process_frames() + 10
	var peak := absf(e.over_for_test())
	e.lift_for_test(0.0)
	var t := 0.0
	var at_settle := 999.0
	var f := f0
	while t < 1.0:
		f += 1
		Motion.step_for_test(1.0 / 120.0, f)
		t += 1.0 / 120.0
		if at_settle > 900.0 and absf(e.over_for_test()) <= 0.01 * peak:
			at_settle = t
	_ok(fails, at_settle <= float(Motion.SETTLE_S["EDGE"]) + 0.02 and e.over_for_test() == 0.0 and not Motion.moving(e, "@over"), "scroll: let go, the stretch is back within 1 %% in %.2f s (EDGE %.2f s) and rests" % [at_settle, float(Motion.SETTLE_S["EDGE"])])
	# a fling into an edge is absorbed into the stretch: its peak is v / (e sqrt(k)) for the EDGE spring
	var a := _ks(800.0, 3000.0)
	a.scroll_to(a.max_scroll(), false)
	a._spring_over(3000.0)
	var top := 0.0
	for i in 240:
		f += 1
		Motion.step_for_test(1.0 / 240.0, f)
		top = maxf(top, a.over_for_test())
	var want_peak := 3000.0 / (exp(1.0) * sqrt(Motion.EDGE.x))
	_ok(fails, absf(top - want_peak) <= 0.02 * want_peak, "scroll: a 3000 u/s fling into the end stretches %.1f u at most (the EDGE spring: %.1f)" % [top, want_peak])
	for i in 240:
		f += 1
		Motion.step_for_test(1.0 / 120.0, f)
	_ok(fails, a.over_for_test() == 0.0 and absf(a.scroll_y - a.max_scroll()) < 0.01, "scroll: ... and comes back to rest at the end")
	# a fling that runs into the end: it stops there and the speed goes into the stretch
	var b := _ks(800.0, 3000.0)
	b.scroll_to(b.max_scroll() - 100.0, false)
	b.fling(4000.0)
	var steps := 0
	while b._flinging and steps < 200:
		b.step_for_test(1.0 / 60.0)
		steps += 1
	_ok(fails, absf(b.scroll_y - b.max_scroll()) < 0.01 and Motion.moving(b, "@over"), "scroll: a fling into the end stops there and goes into the stretch")
	Motion.stop(b, "@over")
	# a map rubber-bands by moving (no scale)
	var r := _ks(800.0, 3000.0)
	r.edge_mode = 1
	r.scroll_to(0.0, false)
	r.drag_for_test(-300.0)
	var rm: Node2D = r._mover
	_ok(fails, rm.scale.y == 1.0 and rm.position.y > 0.0 and rm.position.y < mx, "scroll: a map rubber-bands by moving (%.1f u, scale 1)" % rm.position.y)
	# the compatibility shim and the jump
	r.lift_for_test(0.0)
	Motion.stop(r, "@over")
	r.scroll_vertical = 250
	_ok(fails, r.scroll_vertical == 250 and is_equal_approx(r.scroll_y, 250.0), "scroll: scroll_vertical still reads and jumps (the old code keeps working)")
	# a place that waits for the content to be tall enough (remember / keep_across_refill)
	ScrollMemory.put("unit/test", 2500.0)
	var w := KineticScroll.new()
	w.size = Vector2(480, 800)
	var wc := Control.new()
	wc.custom_minimum_size = Vector2(0, 1000)
	w.set_content(wc)
	w.remember("unit/test")
	w._layout()
	var wc2 := Control.new()   # (the content grew: a fresh one, as minimum sizes do not update outside the tree)
	wc2.custom_minimum_size = Vector2(0, 4000)
	w.set_content(wc2)
	w._layout()
	wc.free()
	_ok(fails, is_equal_approx(w.scroll_y, 2500.0), "scroll: a remembered place waits for the content to grow (%.0f)" % w.scroll_y)
	ScrollMemory.forget("unit/test")
	# (review fixes) a drag owns the place: a waiting place that cannot be reached never pulls the list under the finger
	var q := _ks(800.0, 1500.0)
	q.scroll_to(100.0, false)
	q.keep_across_refill()
	q._want = 2000.0   # (a place past the new end, as after a claim at the bottom)
	q._state = KineticScroll.DRAG
	q._layout()
	_ok(fails, is_equal_approx(q.scroll_y, 100.0), "scroll: a re-layout during a drag leaves a waiting place alone (%.0f, want 100)" % q.scroll_y)
	q._state = KineticScroll.IDLE
	# rekey: the new key takes over without a jump; the old one keeps where the list was
	q._want = -1.0
	q.rekey("unit/a")
	q.scroll_to(300.0, false)
	q.rekey("unit/b")
	_ok(fails, is_equal_approx(q.scroll_y, 300.0) and is_equal_approx(ScrollMemory.at("unit/a"), 300.0) and q.memory_key() == "unit/b", "scroll: rekey keeps the place (%.0f) and stores the old key's (%.0f)" % [q.scroll_y, ScrollMemory.at("unit/a")])
	ScrollMemory.forget("unit/a")
	ScrollMemory.forget("unit/b")
	# a flick back toward the content from a stretch: it glides, and the stretch never crosses to the far edge
	var g := _ks(800.0, 3000.0)
	g.scroll_to(0.0, false)
	g.drag_for_test(-200.0)
	g.lift_for_test(1500.0)
	var flipped := false
	for i in 120:
		f += 1
		Motion.step_for_test(1.0 / 120.0, f)
		g.step_for_test(1.0 / 120.0)
		if g.over_for_test() > 0.001:
			flipped = true
	_ok(fails, not flipped and g.scroll_y > 300.0, "scroll: a flick back out of the top stretch glides (%.0f u) and never stretches the far edge" % g.scroll_y)
	Motion.stop(g, "@over")
	for x in [ks, e, a, b, r, w, q, g]:
		(x as Node).free()

# ---- Gesture ----
static func _gesture(fails: Array) -> void:
	Gesture.touch_ended()   # (a new touch: earlier checks may have left an owner)
	_ok(fails, Gesture.axis(Vector2(5, 5)) == Gesture.AXIS_NONE and Gesture.axis(Vector2(12, 5)) == Gesture.AXIS_X and Gesture.axis(Vector2(12, 8)) == Gesture.AXIS_Y and Gesture.axis(Vector2(0, -11)) == Gesture.AXIS_Y,
		"motion: Gesture decides the axis at SLOP, sideways only within 30 degrees of horizontal")
	var a := RefCounted.new()
	var b := RefCounted.new()
	_ok(fails, Gesture.claim(a) and not Gesture.claim(b) and Gesture.owned_by(a), "motion: one owner per touch")
	Gesture.touch_ended()
	_ok(fails, Gesture.claim(b), "motion: a new touch can be claimed again")
	Gesture.touch_ended()

# ---- the fight's cap divides the panel's rate ----
static func _fight_cap(fails: Array) -> void:
	_ok(fails, Perf.fight_cap("balanced", 60.0) == 60 and Perf.fight_cap("balanced", 120.0) == 60 and Perf.fight_cap("balanced", 0.0) == 60 and Perf.fight_cap("balanced", -1.0) == 60,
		"motion: the Balanced fight stays at 60 on 60 / 120 Hz panels and when the rate is unknown")
	_ok(fails, Perf.fight_cap("balanced", 90.0) == 90 and Perf.fight_cap("balanced", 144.0) == 72 and Perf.fight_cap("balanced", 75.0) == 75 and Perf.fight_cap("saver", 90.0) == 30 and Perf.fight_cap("saver", 120.0) == 30 and Perf.fight_cap("full", 120.0) == 0,
		"motion: a fight cap that does not divide the panel rate moves UP to one that does (90 Hz: 90, 144 Hz: 72)")

# ================================================================================================ the lint

static func _count_file(path: String) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(LINT_KINDS.size())
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var re_scroll := RegEx.create_from_string("scroll_vertical\\s*=(?!=)")
	for line in f.get_as_text().split("\n"):
		var s := line.strip_edges()
		if s.begins_with("#"):
			continue
		out[0] += s.count("create_tween(")
		out[1] += s.count("TRANS_BACK")
		out[2] += s.count("set_trans(")
		out[3] += _numeric_tweens(s)
		out[4] += re_scroll.search_all(s).size()
		out[5] += s.count("ScrollContainer.new(")
	return out

# tween_property( calls whose 4th argument (the time) is a plain number
static func _numeric_tweens(s: String) -> int:
	var n := 0
	var at := s.find("tween_property(")
	while at >= 0:
		var i := at + "tween_property(".length()
		var depth := 0
		var arg := 0
		var start := i
		var fourth := ""
		while i < s.length():
			var ch := s[i]
			if ch == "(" or ch == "[" or ch == "{":
				depth += 1
			elif ch == ")" or ch == "]" or ch == "}":
				if depth == 0:
					if arg == 3:
						fourth = s.substr(start, i - start)
					break
				depth -= 1
			elif ch == "," and depth == 0:
				if arg == 3:
					fourth = s.substr(start, i - start)
					break
				arg += 1
				start = i + 1
			i += 1
		var t := fourth.strip_edges()
		if t != "" and (t[0] == "." or (t[0] >= "0" and t[0] <= "9")):
			n += 1
		at = s.find("tween_property(", at + 1)
	return n

static func counts() -> Dictionary:
	var res := {}
	var dir := DirAccess.open("res://")
	for f in dir.get_files():
		if not f.ends_with(".gd") or LINT_SKIP.has(f):
			continue
		var c := _count_file("res://" + f)
		var any := false
		for v in c:
			if v > 0:
				any = true
		if any:
			res[f] = c
	return res

static func _read_lint() -> Dictionary:
	var res := {}
	var f := FileAccess.open(LINT_FILE, FileAccess.READ)
	if f == null:
		return res
	for line in f.get_as_text().split("\n"):
		var s := line.strip_edges()
		if s == "" or s.begins_with("#"):
			continue
		var parts := s.split(" ", false)
		if parts.size() != LINT_KINDS.size() + 1:
			continue
		var c := PackedInt32Array()
		for i in LINT_KINDS.size():
			c.append(int(parts[i + 1]))
		res[parts[0]] = c
	return res

static func lint(write: bool) -> Array:
	var fails: Array = []
	var now := counts()
	var was := _read_lint()
	if was.is_empty() and not write:
		return ["motion lint: %s is missing (write it once with MOTION_LINT_WRITE=1)" % LINT_FILE]
	var lower := 0
	for f: String in (now if not was.is_empty() else {}):   # (the first write has nothing to compare with)
		var c: PackedInt32Array = now[f]
		var w: PackedInt32Array = was.get(f, PackedInt32Array([0, 0, 0, 0, 0, 0]))
		for i in LINT_KINDS.size():
			if c[i] > w[i]:
				fails.append("motion lint: %s has %d of '%s' (the ratchet says %d at most): new menu motion goes through Motion (MOTION-STANDARD.md)" % [f, c[i], LINT_KINDS[i], w[i]])
			elif c[i] < w[i]:
				lower += 1
	for f: String in was:
		if not now.has(f):
			lower += 1
	if write:
		if not fails.is_empty() and not was.is_empty():
			fails.append("motion lint: not written (a count went up)")
			return fails
		var out := FileAccess.open(LINT_FILE, FileAccess.WRITE)
		out.store_line("# MOTION LINT RATCHET (MOTION-STANDARD.md section 4, phase 9; checked by smoke.gd through tools/dev/motion_unit.gd).")
		out.store_line("# Old-style menu motion per script. A count may only go DOWN. Lower this file after a sweep:")
		out.store_line("#   MOTION_LINT_WRITE=1 godot --headless --path . --script res://tools/dev/smoke.gd")
		out.store_line("# columns: file " + " | ".join(LINT_KINDS) + "   (tween_property(secs) = one with a number for its time)")
		var keys := now.keys()
		keys.sort()
		var tot := PackedInt32Array([0, 0, 0, 0, 0, 0])
		for f: String in keys:
			var c: PackedInt32Array = now[f]
			var row := f
			for i in c.size():
				row += " %d" % c[i]
				tot[i] += c[i]
			out.store_line(row)
		out.store_line("# total %s" % " ".join(Array(tot).map(func(v: int) -> String: return str(v))))
		out.close()
		print("motion lint: written (%d scripts)" % keys.size())
	elif lower > 0:
		print("motion lint: %d count(s) went down; lower the ratchet with MOTION_LINT_WRITE=1" % lower)
	return fails
