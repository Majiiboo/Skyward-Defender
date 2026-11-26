class_name TapButton
extends Button
# A button that is easier to hit than it looks (Rudy 2026-11-26, on his phone: "on every page I have to
# click more than once to select something"). A fingertip needs about 44 px; the tab strips are 38 tall,
# Back is 33, a sub-tab 36, "Details" 31. The LOOK stays as it is: only the area that counts as "on the
# button" grows, evenly on both sides, up to 44 px, and by PAD_MAX at most, so it never reaches into a
# neighbour (rows of buttons sit 8-10 px apart). Every button UIKit makes is one of these.

const MIN := 44.0
const PAD_MAX := 7.0

func _has_point(p: Vector2) -> bool:
	var px := clampf((MIN - size.x) * 0.5, 0.0, PAD_MAX)
	var py := clampf((MIN - size.y) * 0.5, 0.0, PAD_MAX)
	return p.x >= -px and p.y >= -py and p.x < size.x + px and p.y < size.y + py
