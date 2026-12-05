class_name MSpring
extends RefCounted
# One damped spring, mass 1 (MOTION-STANDARD.md section 3.2). Exact solution of
#   x'' = -k (x - target) - 2 z sqrt(k) x'
# so it is frame-rate independent (the same curve at 30, 60 or 120 frames a second) and never explodes. z is
# clamped to 0.3..1.0 (no overdamped case needed). Motion (motion.gd) owns and steps every live spring; a page
# never steps one itself.

var x := 0.0
var v := 0.0
var target := 0.0
var k := 700.0
var z := 0.9
var eps := 0.1
var born := 0            # Engine.get_process_frames() when started; the first step happens the frame after
var snap := false        # reduced motion (Motion.drive): every step lands on the target, whatever speed or place a
                         # caller wrote into the spring after drive (a finger's release speed)

func set_preset(p: Vector2) -> void:
	k = p.x
	z = clampf(p.y, 0.3, 1.0)

func step(dt: float) -> bool:   # true = settled (x snapped to target, v = 0)
	if snap:
		x = target
		v = 0.0
		return true
	var w := sqrt(k)
	var c1 := x - target
	if z >= 0.999:
		var c2 := v + w * c1
		var e := exp(-w * dt)
		x = target + (c1 + c2 * dt) * e
		v = (c2 - w * (c1 + c2 * dt)) * e
	else:
		var wd := w * sqrt(1.0 - z * z)
		var c2 := (v + z * w * c1) / wd
		var e := exp(-z * w * dt)
		var cs := cos(wd * dt)
		var sn := sin(wd * dt)
		x = target + e * (c1 * cs + c2 * sn)
		v = e * ((c2 * wd - z * w * c1) * cs - (c1 * wd + z * w * c2) * sn)
	if absf(x - target) < eps and absf(v) < eps * 10.0:
		x = target
		v = 0.0
		return true
	return false

# where the spring will be `t` seconds from now (no state change): for tests and for look-ahead
func peek(t: float) -> float:
	var keep_x := x
	var keep_v := v
	var keep_eps := eps
	eps = 0.0
	step(t)
	var out := x
	x = keep_x
	v = keep_v
	eps = keep_eps
	return out

func settled() -> bool:
	return absf(x - target) < eps and absf(v) < eps * 10.0
