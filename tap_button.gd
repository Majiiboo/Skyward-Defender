class_name TapButton
extends Button
# A button that is easier to hit than it looks (Rudy 2026-11-26, on his phone: "on every page I have to
# click more than once to select something"). The LOOK stays as it is: only the area that counts as "on the
# button" grows, evenly on both sides. Every button UIKit makes is one of these.
# 8 Dec (DESIGN-DECISIONS.md section 0 row 4, REVIEW-fuelcap.md): the area grows to 50 x 50 units (~48 dp; it was 44,
# by 7 a side at most) by TouchPad's rule: up to TouchPad.PAD_MAX a side, and never over a neighbour (a point on
# another button is that button's; in a gap between two grown areas the nearer button wins), so rows 8-10 apart
# stay safe.

func _has_point(p: Vector2) -> bool:
	return TouchPad.hit(self, p)
