class_name ScrollMemory
extends RefCounted
# WHERE EVERY LIST WAS (MOTION-STANDARD.md 2.3 "Scroll", 3.1; phase 3). One number per key for the session (not
# saved to disk): a page, a tab or a sub-tab of it ("store/1", "quests/0", "research/2" ...). A KineticScroll with
# remember(key) puts itself back there before its first picture, and writes where it rests whenever it comes to
# rest and when it leaves the tree. A key that was never stored gives -1 (the list opens at its top).

static var _at := {}

static func put(key: String, y: float) -> void:
	if key != "":
		_at[key] = maxf(y, 0.0)

static func at(key: String) -> float:
	return float(_at.get(key, -1.0))

static func has(key: String) -> bool:
	return _at.has(key)

static func forget(key: String) -> void:
	_at.erase(key)

static func clear() -> void:
	_at.clear()
