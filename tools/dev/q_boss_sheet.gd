extends SceneTree
# q_boss: the same region of several pictures, side by side in rows (REVIEW-q_boss.md).
# QS="out cols x y w h scale file1 file2 ..."   (headless is fine)
func _initialize() -> void:
	var a := OS.get_environment("QS").split(" ", false)
	if a.size() < 8:
		print("q_boss_sheet: QS is short")
		quit(1)
		return
	var cols := int(a[1])
	var r := Rect2i(int(a[2]), int(a[3]), int(a[4]), int(a[5]))
	var sc := float(a[6])
	var files := a.slice(7)
	var cw := int(r.size.x * sc)
	var ch := int(r.size.y * sc)
	var rows := ceili(files.size() / float(cols))
	var img := Image.create(cw * cols + (cols - 1) * 4, ch * rows + (rows - 1) * 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.3, 0.3, 0.3))
	for i in files.size():
		var f := Image.load_from_file(files[i])
		if f == null:
			print("q_boss_sheet: missing ", files[i])
			continue
		f.convert(Image.FORMAT_RGBA8)
		var c := f.get_region(r)
		c.resize(cw, ch, Image.INTERPOLATE_BILINEAR)
		img.blit_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i((i % cols) * (cw + 4), int(i / float(cols)) * (ch + 4)))
	img.save_png(a[0])
	quit()
