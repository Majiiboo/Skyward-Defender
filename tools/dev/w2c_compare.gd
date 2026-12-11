extends SceneTree
# The comparison sheet of the w2_campaign captures (REVIEW-w2_campaign.md): today's map, Rows and Road side by side,
# on the stage 8 save (top) and the stage 40 save (below), each column named. Run WITH a window (it is drawn, then
# written by --write-movie), on a 1500 x 2080 viewport:
#   bash tools/dev/w2c_compare.sh
const DIR := "res://captures_review/w2_campaign/"
const COLS := [["current", "TODAY'S MAP (the U)"], ["rows", "A  ·  THREE ROWS A PLANET"], ["road", "B  ·  ONE LONG ROAD"]]
const ROWS := [["early", "Stage 8 to play"], ["far", "Stage 40 to play (boss)"]]
const CW := 480.0
const CH := 960.0
const GAP := 20.0
const HEAD := 64.0
const ROW_HEAD := 34.0

func _initialize() -> void:
	# the whole sheet fitted into whatever window the PC allows (the movie is the window's size)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.content_scale_size = Vector2i(int(3.0 * CW + 4.0 * GAP), int(HEAD + 2.0 * (ROW_HEAD + CH) + 3.0 * GAP))
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.06, 0.1)
	bg.size = Vector2(3.0 * CW + 4.0 * GAP, HEAD + 2.0 * (ROW_HEAD + CH) + 3.0 * GAP)
	root.add_child(bg)
	var font: Font = load("res://fonts/oxanium_heavy.tres")
	var tfont: Font = load("res://fonts/inter_text.tres")
	for c in COLS.size():
		var l := Label.new()
		l.text = String(COLS[c][1])
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", 26)
		l.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45) if c > 0 else Color(0.75, 0.8, 0.9))
		l.position = Vector2(GAP + float(c) * (CW + GAP), 16.0)
		l.size = Vector2(CW, 40.0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bg.add_child(l)
	for r in ROWS.size():
		var y := HEAD + float(r) * (ROW_HEAD + CH + GAP)
		var rl := Label.new()
		rl.text = String(ROWS[r][1])
		rl.add_theme_font_override("font", tfont)
		rl.add_theme_font_size_override("font_size", 18)
		rl.add_theme_color_override("font_color", Color(0.6, 0.66, 0.78))
		rl.position = Vector2(GAP, y + 2.0)
		bg.add_child(rl)
		for c in COLS.size():
			var img := Image.load_from_file(ProjectSettings.globalize_path(DIR + "%s_%s.png" % [String(ROWS[r][0]), String(COLS[c][0])]))
			if img == null or img.is_empty():
				continue
			var tr := TextureRect.new()
			tr.texture = ImageTexture.create_from_image(img)
			tr.position = Vector2(GAP + float(c) * (CW + GAP), y + ROW_HEAD)
			tr.size = Vector2(CW, CH)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg.add_child(tr)
