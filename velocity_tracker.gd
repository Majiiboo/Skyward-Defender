class_name VelocityTracker
extends RefCounted
# A finger's speed at the moment it lets go (MOTION-STANDARD.md sections 2.3 and 3.3): a ring of the last samples
# (time in microseconds, position in canvas units), and a least-squares straight line through those of the last
# WINDOW_US. The slope of that line is the release velocity. A finger that rested REST_US before lifting has no
# speed (it was put down, not flung). Every sample keeps its own time, so the answer does not depend on the frame
# rate (Motion turns accumulated input off while a gesture is live).

const WINDOW_US := 100000     # 100 ms
const REST_US := 40000        # 40 ms still before the lift = no fling
const MAX_SAMPLES := 20

var _t := PackedInt64Array()
var _p := PackedVector2Array()

func reset() -> void:
	_t.clear()
	_p.clear()

func add(usec: int, pos: Vector2) -> void:
	if not _t.is_empty() and usec <= _t[_t.size() - 1]:
		usec = _t[_t.size() - 1] + 1   # (two samples in one microsecond: kept in order)
	_t.append(usec)
	_p.append(pos)
	while _t.size() > MAX_SAMPLES:
		_t.remove_at(0)
		_p.remove_at(0)

func count() -> int:
	return _t.size()

# the release velocity in units a second; `now_usec` = the time of the lift (default: the last sample)
func velocity(now_usec: int = -1) -> Vector2:
	var n := _t.size()
	if n < 2:
		return Vector2.ZERO
	var last := _t[n - 1]
	var now := now_usec if now_usec >= 0 else last
	if now - last >= REST_US:
		return Vector2.ZERO
	# the samples inside the window (counted back from the newest)
	var first := n - 1
	while first > 0 and last - _t[first - 1] <= WINDOW_US:
		first -= 1
	var m := n - first
	if m < 2:
		return Vector2.ZERO
	# least squares: slope = sum((t - tm)(p - pm)) / sum((t - tm)^2), times relative to the newest (seconds)
	var tm := 0.0
	var pm := Vector2.ZERO
	for i in range(first, n):
		tm += float(_t[i] - last) / 1000000.0
		pm += _p[i]
	tm /= float(m)
	pm /= float(m)
	var num := Vector2.ZERO
	var den := 0.0
	for i in range(first, n):
		var dt := float(_t[i] - last) / 1000000.0 - tm
		num += (_p[i] - pm) * dt
		den += dt * dt
	if den <= 0.0:
		return Vector2.ZERO
	return num / den
