extends "res://tools/cut_ui_art.gd"
# Cuts Luna's TUTORIAL POINTER (an armoured glove pointing down, a cyan fingertip glow):
#   art_src/ui_pointer/tutorial_pointer.png      -> icons/tutorial_pointer.png
#   art_src/ui_pointer/tutorial_pointer_tap.png  -> icons/tutorial_pointer_tap.png   (while it presses)
# Black keyed away (the dark glove's inside stays solid: only black joined to the border goes), then BOTH are
# cropped with the SAME box (the union of the two) so the glove keeps its size and place when the picture swaps
# for the press. 180 px tall (the pointer shows 60 px: hints.gd TourPointer.HAND_H, three times for sharpness).
# hints.gd finds the fingertip itself (Hints.tip_of: the lowest solid row).
# Run: godot --headless --path . --script res://tools/cut_pointer.gd   (then --headless --import --path .)

const PSRC := "res://art_src/ui_pointer/"
const OUT_H := 180

func _initialize() -> void:
	var names := ["tutorial_pointer", "tutorial_pointer_tap"]
	var keyed: Array[Image] = []
	var box := Rect2i()
	for i in names.size():
		var img := Image.load_from_file(ProjectSettings.globalize_path(PSRC + names[i] + ".png"))
		img.convert(Image.FORMAT_RGBA8)
		var k := _solid(img)
		keyed.append(k)
		var r := k.get_used_rect()
		box = r if i == 0 else box.merge(r)
	box = box.grow(3).intersection(Rect2i(Vector2i.ZERO, keyed[0].get_size()))
	for i in names.size():
		var out := keyed[i].get_region(box)
		var s := float(OUT_H) / out.get_height()
		out.resize(maxi(1, roundi(out.get_width() * s)), OUT_H, Image.INTERPOLATE_LANCZOS)
		_save(out, "res://icons/%s.png" % names[i])
	quit()
