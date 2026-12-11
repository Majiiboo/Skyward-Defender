extends Control
# ONE PAGE PER MODE (Rudy's phone notes 7 Dec, SETTLED-2026-12-07.md Modes 2: "every mode opens its OWN page, no
# drawers"). Campaign's page is the map (stage_map.tscn), Expedition's the planet picker (run_map.tscn); the launch
# modes share THIS template:
#   Luna's painted scene as the header (icons/mode_<id>_scene.png; until she paints it, the mode's tile picture large
#   on a lit surface), the name, ONE line of what it is, the reward as ONE picture (Rewards.token), the mode's own few
#   things (slim: what the old drawer held, without the lists), and ONE gold button at the foot.
# Back always returns to the Modes tab (UIKit.to_tab "NavModes"); so does the phone's Back (phone_back, AppGuard).
# A fight started here comes back here (battle.gd _leave_fight sets the root meta "mode_page" and opens this scene).
# Open it with ModePage.open(from, id): id = mission | trials | horde | ranks | event | bossrush.
class_name ModePage

const IDS := ["mission", "trials", "horde", "ranks", "event", "bossrush"]
const NAMES := {"mission": "Today's Mission", "trials": "Element Trials", "horde": "Horde", "ranks": "Ranks",
	"event": "Weekly Event", "bossrush": "Boss Rush"}
const LINES := {"mission": "A new fight every day.", "trials": "Win shards to ascend your heroes.",
	"horde": "Wave after wave. How high can you climb?", "ranks": "Win a hard fight once. Stronger for good.",
	"bossrush": "Boss after boss. How far can you go?"}
const HINT := {"event": "event", "bossrush": "bossrush"}   # its one-line hello (hints.gd), once (Today's Mission: its unlock moment says it, Unlocks "daily")

var mode := "mission"
var _save := {}
var _body: VBoxContainer
var _foot: VBoxContainer
var _scroll: KineticScroll
var _el := ""        # Element Trials: the element shown
var _pick := {}      # Element Trials: element -> the hero he picked to fly it
var _ranks_all := false         # Ranks: the whole climb unfolded ("All ranks")
var _built := false

# ---- opening a mode's page from anywhere (Modes, the end of its fight) ----
static func open(from: Node, id: String) -> void:
	if from == null or not from.is_inside_tree():
		return
	from.get_tree().root.set_meta("mode_page", id if IDS.has(id) else "mission")
	UIKit.go(from, "res://mode_page.tscn")

# the picture of a mode: Luna's tile icons/mode_<id>.png, else the stand-in that stood on its card before
static func pic(id: String) -> Texture2D:
	var p := "res://icons/mode_%s.png" % id
	if ResourceLoader.exists(p):
		return load(p)
	match id:
		"ranks": return UIKit.ic("ic_rank")
		"trials": return UIKit.ic("ic_trial")
		"expedition": return UIKit.ic("modes_planet", "ic_rank")
		"mission": return UIKit.ic(String(Promotion.daily_scenario().icon))
		"event": return UIKit.ic(String(Events.theme().icon))
		"elite": return UIKit.ic("ic_elite")
		"bossrush": return load("res://enemies/hive_mother.png") if ResourceLoader.exists("res://enemies/hive_mother.png") else UIKit.ic("ic_elite")
		"horde": return load("res://enemies/spitter.png") if ResourceLoader.exists("res://enemies/spitter.png") else UIKit.ic("ic_kills")
	return UIKit.ic("ic_base")

static func painted(id: String) -> bool:
	return ResourceLoader.exists("res://icons/mode_%s.png" % id)

# a mode's own colour (its scene's light, its tile)
static func tint(id: String) -> Color:
	match id:
		"elite": return Color(0.71, 0.45, 1.0)
		"ranks": return Color(1.0, 0.8, 0.3)
		"trials": return Color(0.5, 0.56, 1.0)
		"mission": return Color(Promotion.daily_scenario().col)
		"event": return Color(Events.theme().col)
		"expedition": return Color(0.3, 0.85, 0.9)
		"bossrush": return Color(1.0, 0.45, 0.5)
		"horde": return Color(1.0, 0.6, 0.3)
	return UIKit.CYAN

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)
	var root := get_tree().root
	if root.has_meta("mode_page"):
		mode = String(root.get_meta("mode_page"))
		root.remove_meta("mode_page")
	if root.has_meta("mode_page_el"):   # back from an element trial: that element (battle.gd _leave_fight)
		_el = String(root.get_meta("mode_page_el"))
		root.remove_meta("mode_page_el")
	if not IDS.has(mode):
		mode = "mission"
	var sv := Progress.read()
	if Promotion.etrial_restore(sv):   # the hero an element trial borrowed goes back on duty
		Progress.write(sv)
	_build()
	UIKit.enter(self)
	if HINT.has(mode):
		call_deferred("_hello")

func _hello() -> void:
	# (above the foot: the card used to sit right over the gold PLAY, review 2026-12-07)
	var lift := 0.0
	if _foot != null and is_instance_valid(_foot):
		lift = _foot.get_combined_minimum_size().y + 12.0
	Hints.show(self, [String(HINT[mode])], -1.0, lift)

func _back() -> void:
	UIKit.to_tab(self, "NavModes")

# the phone's Back (AppGuard.go_back): a sheet first, then back to Modes like the button
func phone_back() -> void:
	_back()

# ------------------------------------------------------------------ the template
func _build() -> void:
	_save = Progress.read()
	for c in get_children():
		if c.name != "MenuBackdrop":
			remove_child(c)
			c.queue_free()
	var root := MarginContainer.new()
	root.name = "Page"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	root.add_child(page)
	var top := HBoxContainer.new()
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_back)
	top.add_child(back)
	page.add_child(top)
	_scroll = KineticScroll.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.name = "Body"
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	_scroll.set_content(_body)
	_foot = VBoxContainer.new()
	_foot.name = "Foot"
	_foot.add_theme_constant_override("separation", 8)
	page.add_child(_foot)
	var banner := _has_scene()
	_body.add_child(_scene())   # (a painted banner carries the name over its foot)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	if not banner:
		head.add_child(_name_block(false))
	var line := UIKit.label(String(Events.theme().text) if mode == "event" else String(LINES.get(mode, "")), 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(line)
	_body.add_child(head)
	match mode:
		"mission": _mission()
		"trials": _trials()
		"horde": _horde()
		"bossrush": _rush()
		"event": _event()
		"ranks": _ranks()
	if not _built:   # (the first time only: a pick on the page rebuilds it in place, without the rise)
		UIKit.reveal(_body, 0.05)
	_built = true
	# (every page opens at its top, on its painting and name: Ranks used to jump down to the next rank, w1_modes finding 4)

# THE PAINTED HEADER (key lunaart, 9 Dec): Luna's scene as a wide BANNER BAND at the top of the page. The whole painting
# shows (icons/mode_<id>_scene.png is 960 x 420: the band takes that shape at the page's width, so nothing of it is cut
# on a phone), its top corners rounded, its foot fading softly into the page (BANNER_SHADER: alpha only, her colours are
# not touched), and the mode's name stands over that faded foot (Oxanium, the kit's title; a soft shadow so it reads on
# any painting). Until a scene is painted: the tile picture large on a lit surface in the mode's colour, the name under
# it as before.
# THE TOP FADES TOO (Rudy's play note 22, 10 Dec; SETTLED-2026-12-10 row 7): the band's top edge was a square cut
# through the painting; BANNER_TOP of its height now fades into the page as the foot does (alpha only).
const BANNER_ASPECT := 420.0 / 960.0   # tools/cut_modes.gd cuts every scene to this shape
const BANNER_FADE := 0.46              # the share of the band's height, from its foot, that fades into the page
const BANNER_TOP := 0.14               # and the share, from its top, that does
const BANNER_SHADER := "shader_type canvas_item;
uniform vec2 px = vec2(448.0, 196.0);
uniform float radius = 22.0;
uniform float fade = 0.46;
uniform float top = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = UV * px;
	float a = 1.0;
	if (p.y < radius) {
		float dx = max(radius - p.x, p.x - (px.x - radius));
		if (dx > 0.0) {
			a = clamp(radius - length(vec2(dx, radius - p.y)) + 0.5, 0.0, 1.0);
		}
	}
	float f = 1.0 - smoothstep(1.0 - fade, 1.0, UV.y);
	if (top > 0.0) {
		f *= smoothstep(0.0, top, UV.y);
	}
	COLOR = vec4(c.rgb, c.a * a * f * COLOR.a);
}"
static var _banner_shader: Shader = null

func _has_scene() -> bool:
	return ResourceLoader.exists("res://icons/mode_%s_scene.png" % mode)

# the name block: the over-line (the Weekly Event's) and the mode's name. On a painted banner it stands over the
# banner's faded foot; without one it is the first thing under the stand-in picture.
func _name_block(on_banner: bool) -> VBoxContainer:
	var head := VBoxContainer.new()
	head.name = "NameBlock"
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 0 if on_banner else 2)
	var labs: Array[Label] = []
	if mode == "event":   # the week's name is the title; the over-line says what it is
		labs.append(UIKit.title("WEEKLY EVENT  ·  %s LEFT" % Events.left_text().to_upper(), 12, UIKit.TEXT if on_banner else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var nm := UIKit.title(String(Events.theme().name) if mode == "event" else String(NAMES[mode]), 30, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "ModeName"
	labs.append(nm)
	for l in labs:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if on_banner:   # (words on a painting: a soft dark shadow, never a plate that would hide her picture)
			l.add_theme_color_override("font_shadow_color", Color(UIKit.T_BG, 0.9))
			l.add_theme_constant_override("shadow_offset_x", 0)
			l.add_theme_constant_override("shadow_offset_y", 1)
			l.add_theme_constant_override("shadow_outline_size", 6)
		head.add_child(l)
	return head

func _scene() -> Control:
	var col := tint(mode)
	if _has_scene():
		var band := Control.new()
		band.name = "Scene"
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		band.custom_minimum_size = Vector2(0, roundf((480.0 - 2.0 * float(UIKit.SIDE)) * BANNER_ASPECT))
		var pic_r := TextureRect.new()
		pic_r.name = "ScenePic"
		pic_r.texture = load("res://icons/mode_%s_scene.png" % mode)
		pic_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED   # (a wider screen: the band keeps its height, the painting is cut at its top and foot a little)
		pic_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic_r.set_anchors_preset(Control.PRESET_FULL_RECT)
		if _banner_shader == null:
			_banner_shader = Shader.new()
			_banner_shader.code = BANNER_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = _banner_shader
		mat.set_shader_parameter("fade", BANNER_FADE)
		mat.set_shader_parameter("top", BANNER_TOP)
		pic_r.material = mat
		pic_r.resized.connect(func() -> void: mat.set_shader_parameter("px", pic_r.size))
		band.add_child(pic_r)
		var nb := _name_block(true)
		nb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		nb.grow_vertical = Control.GROW_DIRECTION_BEGIN
		nb.offset_bottom = 2.0
		band.add_child(nb)
		return band
	var p := PanelContainer.new()
	p.name = "Scene"
	p.custom_minimum_size = Vector2(0, 176)
	p.clip_contents = true
	var sb := UIKit.box(Color(col.r * 0.12 + 0.03, col.g * 0.12 + 0.04, col.b * 0.14 + 0.07), Color(col, 0.35), 24, 1)
	sb.set_content_margin_all(0)
	p.add_theme_stylebox_override("panel", UIKit.accented(sb, col))
	var tr := TextureRect.new()
	tr.name = "ScenePic"
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow := Control.new()   # a soft light of the mode's colour behind the stand-in picture
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.draw.connect(func() -> void:
		var c := glow.size * 0.5
		for i in 6:
			glow.draw_circle(c, 92.0 - i * 13.0, Color(col, 0.05 + 0.025 * i)))
	p.add_child(glow)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = pic(mode)
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(148, 148)
	cc.add_child(tr)
	p.add_child(cc)
	return p

# the prize as ONE picture under the name, with one small word of what it is for
func _prize(reward: Dictionary, caption: String, o: Dictionary = {}) -> void:
	var h := HBoxContainer.new()
	h.name = "Prize"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	h.add_child(Rewards.token(reward, 64.0, o))
	var l := UIKit.label(caption, 13, UIKit.GOLD)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	_body.add_child(h)

# the gold button at the foot (one a page); a ghost one when there is nothing to start
func _main(text: String, fn: Callable, gold: bool = true) -> Button:
	var b: Button = UIKit.gold_button(text, 18) if gold else UIKit.ghost_button(text, 15)
	b.name = "Play"
	b.custom_minimum_size = Vector2(0, 56)
	if gold:
		UIStates.gold_corners(b)   # the page's ONE main action (the shared kit, ui_states.gd part 4)
	if fn.is_valid():
		b.pressed.connect(fn)
	else:
		b.disabled = true
	_foot.add_child(b)
	return b

# a flat card with depth for a block of the page
func _card() -> VBoxContainer:
	var p := PanelContainer.new()
	var cs := UIStates.glass(18.0)   # (the shared kit's glass: one thin cyan edge)
	cs.set_content_margin_all(12)
	p.add_theme_stylebox_override("panel", cs)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	_body.add_child(p)
	return v

# WHAT IS DIFFERENT, IN WORDS (w1_modes finding 3; the audit of 10 Dec): the twists of a fight as short rows, each its
# icon, its name and the one line of what it does, green for one that helps and red for one that hurts (and "+" / "−"
# before the name, so the colour never says it alone). It was a row of unlabelled icons with a tap-for-toast. Used by
# Today's Mission, Element Trials, Ranks and the Weekly Event.
func _twists(mods: Array) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "Twists"
	v.add_theme_constant_override("separation", 6)
	for m in mods:
		var mid := String(m)
		if not Promotion.MODS.has(mid):
			continue
		var md: Dictionary = Promotion.MODS[mid]
		var good := bool(md.good)
		var col: Color = Promotion.GOOD_COL if good else Promotion.BAD_COL
		var row := HBoxContainer.new()
		row.name = "Twist_" + mid
		row.add_theme_constant_override("separation", 10)
		var tile := Panel.new()
		tile.custom_minimum_size = Vector2(36, 36)
		tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_theme_stylebox_override("panel", UIKit.box(Color(col.r * 0.18, col.g * 0.18, col.b * 0.22, 0.9), Color(col, 0.55), 12, 1))
		var ti := TextureRect.new()
		ti.texture = Promotion.mod_icon(mid)
		ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ti.set_anchors_preset(Control.PRESET_FULL_RECT)
		ti.offset_left = 6.0
		ti.offset_top = 6.0
		ti.offset_right = -6.0
		ti.offset_bottom = -6.0
		ti.modulate = col.lerp(Color.WHITE, 0.4)
		ti.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(ti)
		row.add_child(tile)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tv.add_theme_constant_override("separation", -1)
		var nm := UIKit.title(("+ " if good else "− ") + String(md.name), 14, col.lerp(Color.WHITE, 0.25))
		nm.name = "TwistName"
		tv.add_child(nm)
		var tx := UIKit.label(String(md.text), 13, UIKit.TEXT)   # (13, not 12: what is different is the page's point; Rudy on small letters)
		tx.name = "TwistText"
		tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(tx)
		row.add_child(tv)
		v.add_child(row)
	return v

# an enemy's (or a boss's) face in a dark socket: round for the bugs of a stage, a rounded square for a boss tile
func _face(id: String, px: float, radius: float = -1.0, edge: Color = UIKit.T_BORDER, width: int = 1) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.T_BG, 0.92), edge, px * 0.5 if radius < 0.0 else radius, width))
	var tr := TextureRect.new()
	tr.name = "FacePic"
	tr.texture = boss_face(id)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset := px * 0.12
	tr.offset_left = inset
	tr.offset_top = inset
	tr.offset_right = -inset
	tr.offset_bottom = -inset
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	return p

# THE FACE OF A BOSS (or any enemy). Luna painted a bust of each of the twelve bosses (art_src/bosses/boss_<id>_bust.png,
# not cut yet): once they are cut to icons/boss_bust_<id>.png this reads them, with no other change; until then the
# enemy's own picture from the fight (her art too).
const BUST := "res://icons/boss_bust_%s.png"
static func boss_face(id: String) -> Texture2D:
	var p := BUST % id
	if ResourceLoader.exists(p):
		return load(p)
	return Codex.enemy_tex(id) if StageData.ENEMIES.has(id) else UIKit.ic("ic_elite")

# WHAT YOU FIGHT (SETTLED-2026-12-10 row 7): the faces of that stage's enemies, its name, and one small line that
# says it is a stage he knows, changed (the old button read "FIGHT · Stage 7" on a save standing at stage 8).
func _where(stage: int, small: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Where"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	var faces := HBoxContainer.new()
	faces.name = "Faces"
	faces.add_theme_constant_override("separation", -8)   # (they overlap a little: one group, not a list)
	faces.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for e in StageIntel.short(stage, 4):
		faces.add_child(_face(String(Dictionary(e).id), 36.0))
	h.add_child(faces)
	var tv := VBoxContainer.new()
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.add_theme_constant_override("separation", -1)
	var nm := UIKit.title(StageData.stage_name(stage), 15, UIKit.TEXT)
	nm.name = "WhereName"
	tv.add_child(nm)
	tv.add_child(UIKit.label(small, 12, UIKit.SOFT))
	h.add_child(tv)
	return h

# a thin line between the parts of a card (the one structural border)
func _rule() -> Control:
	var r := Control.new()
	r.custom_minimum_size = Vector2(0, 1)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.draw.connect(func() -> void: r.draw_rect(Rect2(Vector2.ZERO, r.size), Color(UIKit.T_BORDER, 0.7)))
	return r

# WHAT YOU GET, AS PICTURES AND AMOUNTS (row 7; note 22 "a better explanation of what you get"): every item of a prize
# side by side, its picture, how many, its name. (Rewards.token folds several things into one chest picture with a
# count: right for a track of many steps, too quiet for the page's one prize.)
func _prize_items(reward: Dictionary, caption: String) -> void:
	var list := Rewards.items(reward)
	if list.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = "Prize"
	box.add_theme_constant_override("separation", 4)
	box.add_child(UIKit.title(caption, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var h := HBoxContainer.new()
	h.name = "PrizeItems"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 4)
	var w := clampf(424.0 / float(list.size()) - 4.0, 56.0, 84.0)
	for it in list:
		var item: Dictionary = it
		var cv := VBoxContainer.new()
		cv.custom_minimum_size = Vector2(w, 0)
		cv.add_theme_constant_override("separation", -1)
		var tr := TextureRect.new()
		tr.texture = Rewards.icon_of(item)
		tr.custom_minimum_size = Vector2(0, 40)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cv.add_child(tr)
		cv.add_child(UIKit.title(UIKit.num(int(item.get("n", 1))), 15, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		var nl := UIKit.label(Rewards.name_of(item), 10, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.clip_text = true
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cv.add_child(nl)
		h.add_child(cv)
	box.add_child(h)
	_body.add_child(box)

# what ONE step pays, small, at the end of its row: each item's picture and amount (taken: faded)
func _gets(reward: Dictionary, done: bool) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Gets"
	h.add_theme_constant_override("separation", 8)
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for it in Rewards.items(reward):
		var item: Dictionary = it
		h.add_child(UIKit.iconed(Rewards.icon_of(item), UIKit.num(int(item.get("n", 1))), 13, UIKit.GOLD, 20.0))
	if done:
		h.modulate = Color(1, 1, 1, 0.4)
	return h

# one small fact of a mode: a picture and a few words on a quiet pill ("A boss every 10 waves")
func _fact(icon: Texture2D, text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.T_PANEL, 0.9), 15, Vector2(10, 5)))
	p.add_child(UIKit.iconed(icon, text, 12, UIKit.TEXT, 18.0))
	return p

func _facts(items: Array) -> void:
	var h := HBoxContainer.new()
	h.name = "Facts"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	for it in items:
		h.add_child(_fact(it[0], String(it[1])))
	_body.add_child(h)

# a row of small number tiles: [[label, value], ...]
func _numbers(items: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for it in items:
		var tp := PanelContainer.new()
		var ts := UIKit.box(UIKit.CARD_HI, UIKit.T_BORDER, 14, 1)
		ts.set_content_margin_all(8)
		tp.add_theme_stylebox_override("panel", ts)
		tp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		tv.add_child(UIKit.title(String(it[1]), 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
		tv.add_child(UIKit.label(String(it[0]), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		tp.add_child(tv)
		row.add_child(tp)
	return row

# start a fight of this page's mode: the fuel first, then the ask (never the other way round)
func _fight(ask: String, cost_stage: int = 99) -> void:
	if not Energy.try_play(self, false, cost_stage):
		return
	var d := Progress.read()
	d["selected_mode"] = ask
	Progress.write(d)
	UIKit.go(self, "res://battle.tscn")

# ------------------------------------------------------------------ TODAY'S MISSION
# THE PAGE ANSWERS FOUR THINGS AT ONCE (SETTLED-2026-12-10 row 7, Rudy's play note 22; w1_modes finding 2):
#   WHAT YOU FIGHT       the faces of that stage's enemies, its name ("a stage you cleared, changed for today")
#   WHAT IS DIFFERENT    today's twists as rows with words (_twists)
#   WHAT YOU GET         every item of today's prize, its picture, amount and name (_prize_items)
#   WHAT TO DO           the three goals, each with what it pays (_gets); the streak under them
# and one gold FIGHT. Display only: the mission system (your stage + a scenario) is as it was.
func _mission() -> void:
	Promotion.daily_open(_save)   # (picks up a scenario forced for a test)
	var sc := Promotion.daily_scenario()
	var taken := Promotion.daily_steps_taken(_save)
	var streak := Promotion.daily_streak(_save)
	var won_today := Promotion.daily_done(_save)
	var pay_streak := streak if won_today else mini(streak + 1, Promotion.STREAK_MAX)
	var v := _card()
	v.get_parent().name = "Today"
	var sn := UIKit.title(String(sc.name), 20, Color(sc.col).lerp(Color.WHITE, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
	sn.name = "Scenario"
	v.add_child(sn)
	var st := UIKit.label(String(sc.text), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(st)
	v.add_child(_where(Promotion.daily_stage(_save), "A stage you cleared, changed for today"))
	v.add_child(_rule())
	v.add_child(_twists(Array(sc.mods)))
	var all := {}
	for i in 3:
		if i >= taken:
			all = Rewards.sum([all, Promotion.daily_step_reward(_save, i, pay_streak)])
	if not all.is_empty():
		_prize_items(all, "TODAY'S PRIZE" if taken == 0 else "STILL TO WIN TODAY")
	var steps := _card()
	steps.get_parent().name = "Steps"
	for i in 3:
		var done := i < taken
		var row := HBoxContainer.new()
		row.name = "Step_%d" % (i + 1)
		row.custom_minimum_size = Vector2(0, 30)
		row.add_theme_constant_override("separation", 10)
		var pip := Control.new()
		pip.custom_minimum_size = Vector2(22, 22)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var num := i + 1
		pip.draw.connect(func() -> void:
			var c := pip.size * 0.5
			if done:
				pip.draw_circle(c, 10.0, UIKit.GOLD)
				pip.draw_polyline(PackedVector2Array([c + Vector2(-4.5, 0), c + Vector2(-1, 4), c + Vector2(5, -4)]), UIKit.GOLD_INK, 2.4)
			else:
				pip.draw_arc(c, 9.5, 0.0, TAU, 28, Color(1, 1, 1, 0.4), 1.6, true)
				pip.draw_string(UIKit.title_font(), Vector2(c.x - 10.0, c.y + 4.5), str(num), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, Color(1, 1, 1, 0.9)))
		row.add_child(pip)
		var nl := UIKit.label(Promotion.daily_step(i), 14, UIKit.SOFT if done else UIKit.TEXT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nl)
		row.add_child(_gets(Promotion.daily_step_reward(_save, i, pay_streak), done))
		steps.add_child(row)
	steps.add_child(_rule())
	# the streak: seven pips, gold for the days held, a ring on the one today's win adds
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(0, 24)
	pips.draw.connect(func() -> void:
		var gap := minf(pips.size.x / Promotion.STREAK_MAX, 44.0)
		var x0 := (pips.size.x - gap * Promotion.STREAK_MAX) * 0.5
		for i in Promotion.STREAK_MAX:
			var c := Vector2(x0 + gap * (i + 0.5), 12.0)
			if i < Promotion.STREAK_MAX - 1:
				pips.draw_line(c + Vector2(10, 0), c + Vector2(gap - 10, 0), Color(UIKit.GOLD, 0.55) if i < streak - 1 else Color(1, 1, 1, 0.12), 2.0, true)
			if i < streak:
				pips.draw_circle(c, 7.0, UIKit.GOLD)
			elif i == streak and not won_today:
				pips.draw_arc(c, 8.0, 0.0, TAU, 28, UIKit.CYAN, 2.0, true)
			else:
				pips.draw_arc(c, 6.0, 0.0, TAU, 24, Color(1, 1, 1, 0.25), 1.5, true))
	steps.add_child(pips)
	var stxt := "Come back daily: +1 crystal a day"
	if streak > 0:
		# the bonus today's win pays (pay_streak, as on the step rows)
		stxt = ("Streak day %d  ·  +%d crystals" % [streak, streak]) if won_today else ("Win today: day %d  ·  +%d crystals" % [pay_streak, pay_streak])
	steps.add_child(UIKit.label(stxt, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if taken >= 3:
		_body.add_child(UIKit.label("Next mission in %s" % Promotion.daily_left_text(), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		_main("PLAY AGAIN", func() -> void: _fight("daily"), false)
	else:
		_main("FIGHT", func() -> void: _fight("daily"))   # (the place stands in the card above: "FIGHT · Stage 7" matched nothing he knew)

# ------------------------------------------------------------------ HORDE / BOSS RUSH
# EACH SAYS WHAT IS SPECIAL (w1_modes finding 8; the two pages were twins under a grey "NO RUN YET"):
#   Horde      two facts as pictures (a prize every MILE waves, a boss every BOSS_EVERY), the prize track with the
#              boss that closes a wave standing on its step, and the start wave explained in one line.
#   Boss Rush  THE LINE: the twelve bosses in the order he meets them, beaten ones lit, the next one ringed.
# The big "best" block shows only when there is a best; until then the track / the line is the page's subject.
func _horde() -> void:
	var best := Horde.best(_save)
	var old := int(_save.get("best_horde", 0))
	var stage := Horde.stage_of(_save)
	_prize(Horde.mile_reward(Horde.next_mile(_save)), "Next prize: wave %d" % Horde.next_mile(_save))
	if best > 0:
		_best_block("WAVE %d" % best, true, "your best")
	_facts([[UIKit.ic("ic_gift", "ic_pack"), "A prize every %d waves" % Horde.MILE], [UIKit.ic("ic_elite"), "A boss every %d" % Horde.BOSS_EVERY]])
	_track(Horde.paid(_save), Horde.MILE, Horde.mile_reward, "Wave", func(m: int) -> String:
		var b := Horde.boss_at(stage, m - 1)
		return String(b[0]) if not b.is_empty() else "")
	var from := Horde.start_wave(_save, stage)
	if from > 0:
		var sl := UIKit.label("You start at wave %d. The waves before it are too easy for you now." % (from + 1), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.name = "StartLine"
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(sl)
	var st := Horde.stats(_save)
	var hs := Horde.best_score(_save)
	if hs > 0 or int(st.kills) > 0:   # (a run's numbers only once there is a run: three "-" tiles said nothing)
		_body.add_child(_numbers([["High score", UIKit.num(hs) if hs > 0 else "-"], ["Most kills", UIKit.num(int(st.kills)) if int(st.kills) > 0 else "-"]]))
	elif old > 0:
		_body.add_child(UIKit.label("Old best: wave %d" % old, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	_main("START", func() -> void: _fight("horde"))

func _rush() -> void:
	var rb := BossRush.best(_save)
	var best := int(rb.n)
	var old := int(rb.n_old)
	var stage := BossRush.stage(_save)
	var from := BossRush.start_round(_save, stage)
	_prize(BossRush.mile_reward(BossRush.next_mile(_save)), "Next prize: round %d" % BossRush.next_mile(_save))
	if best > 0:
		_best_block("%d %s" % [best, "ROUND" if best == 1 else "ROUNDS"], true, "your best  ·  %s" % BossRush.time_text(float(rb.t)))
	_line(best, from)
	_facts([[UIKit.ic("ic_coin", "ui_coin"), "%s a round" % UIKit.num(BossRush.round_coins(stage))], [UIKit.ic("ic_gift", "ic_pack"), "A prize every %d rounds" % BossRush.MILE]])
	_track(int(rb.paid), BossRush.MILE, BossRush.mile_reward, "Round")
	if from > 0:
		var sl := UIKit.label("You start at round %d. The bosses before it are too easy for you now." % (from + 1), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.name = "StartLine"
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(sl)
	elif best <= 0 and old > 0:
		_body.add_child(UIKit.label("Old best: %d rounds" % old, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	_main("START", func() -> void: _fight("bossrush"))

# BOSS RUSH'S LINE (finding 8; Luna, BRAINSTORM-2026-12-10: "Boss Rush = her boss busts in a row"): the twelve bosses
# in the order of the rush (BossRush.line), six a row. A boss his best run got past is lit, the one a new run would
# have to beat next wears the gold ring, the rest wait dimmed. The faces are boss_face(): her busts as soon as they
# are cut (icons/boss_bust_<id>.png), her fight pictures until then. LINE_PX is the tile's side; a bust is square.
const LINE_COLS := 6
const LINE_PX := 64.0
func _line(best: int, from: int) -> void:
	var ids: Array = BossRush.bosses()
	var total := ids.size()
	var nxt := maxi(best, from)   # (a strong kit starts further up the line: the ring stands where his next new boss is)
	var v := _card()
	v.get_parent().name = "Line"
	var cap := UIKit.title("THE LINE", 11, UIKit.SOFT)
	var cr := HBoxContainer.new()
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cr.add_child(cap)
	cr.add_child(UIKit.label("After the %d: two at a time" % total, 11, UIKit.SOFT))
	v.add_child(cr)
	var grid := GridContainer.new()
	grid.name = "Bosses"
	grid.columns = LINE_COLS
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 8)
	for i in total:
		var id := String(ids[i])
		var beaten := i < best
		var is_next := i == nxt and nxt < total
		var cv := VBoxContainer.new()
		cv.name = "Boss_%d" % (i + 1)
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 1)
		cv.set_meta("state", "beaten" if beaten else ("next" if is_next else "ahead"))
		var f := _face(id, LINE_PX, 14.0, UIKit.GOLD if is_next else (Color(UIKit.GOLD, 0.45) if beaten else UIKit.T_BORDER), 2 if is_next else 1)
		f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var pic_r := f.get_node("FacePic") as TextureRect
		if not (beaten or is_next):
			pic_r.modulate = Color(0.42, 0.47, 0.56, 0.9)
		if is_next:   # the one to beat next: a soft gold light behind it
			var glow := Control.new()
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glow.set_anchors_preset(Control.PRESET_FULL_RECT)
			glow.show_behind_parent = true
			glow.draw.connect(func() -> void:
				for g in 4:
					glow.draw_style_box(UIKit.box(Color(UIKit.GOLD, 0.05), Color(0, 0, 0, 0), 14.0 + g * 2.0, 0), Rect2(Vector2.ONE * (-2.0 - g * 2.0), glow.size + Vector2.ONE * (4.0 + g * 4.0))))
			f.add_child(glow)
		var n := UIKit.title(str(i + 1), 11, UIKit.GOLD if (beaten or is_next) else UIKit.SOFT)
		n.position = Vector2(6, 3)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.add_child(n)
		if beaten:
			var tk := Control.new()
			tk.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tk.set_anchors_preset(Control.PRESET_FULL_RECT)
			tk.draw.connect(func() -> void:
				var c := Vector2(tk.size.x - 11.0, tk.size.y - 11.0)
				tk.draw_circle(c, 7.0, UIKit.T_UPGRADE)
				tk.draw_polyline(PackedVector2Array([c + Vector2(-3.2, 0), c + Vector2(-0.8, 2.6), c + Vector2(3.4, -2.6)]), Color(0.04, 0.1, 0.08), 1.8, true))
			f.add_child(tk)
		cv.add_child(f)
		var nl := UIKit.label(StageIntel.name_of(id) if StageData.ENEMIES.has(id) else id.capitalize(), 10, UIKit.TEXT if (beaten or is_next) else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.custom_minimum_size = Vector2(LINE_PX, 26)   # (two short lines: "Salvage Queen", "Monolith Queen" in full)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.add_theme_constant_override("line_spacing", -2)
		cv.add_child(nl)
		grid.add_child(cv)
	v.add_child(grid)

func _best_block(big: String, lit: bool, small: String) -> void:
	var bv := VBoxContainer.new()
	bv.name = "Best"
	bv.add_theme_constant_override("separation", -4)
	bv.add_child(UIKit.title(big, 34, UIKit.GOLD if lit else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if small != "":
		bv.add_child(UIKit.label(small, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	_body.add_child(bv)

# THE PRIZE TRACK: six milestones, each ONE picture (Rewards.token), the next one to win second from the left.
# `boss_of` (Horde): the id of the boss that closes that milestone's wave ("" = none): his face stands on the step.
func _track(paid: int, mile: int, reward_of: Callable, word: String, boss_of: Callable = Callable()) -> void:
	var v := _card()
	v.get_parent().name = "Track"
	v.add_child(UIKit.title("FIRST-TIME PRIZES", 11, UIKit.SOFT))
	var first := maxi(paid - mile, mile)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	for i in 6:
		var m := first + i * mile
		var done := m <= paid
		var nxt := m == paid + mile
		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 2)
		var rw: Dictionary = reward_of.call(m)
		var tk := Rewards.token(rw, 42.0, {"done": done})
		cv.add_child(tk)
		var num := UIKit.label(("%s %d" % [word, m]) if i == 0 else str(m), 12, UIKit.GOLD if nxt else (UIKit.SOFT if done else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER)
		var boss := String(boss_of.call(m)) if boss_of.is_valid() else ""
		if boss != "":   # a boss closes this wave: his face beside the number
			var nr := HBoxContainer.new()
			nr.alignment = BoxContainer.ALIGNMENT_CENTER
			nr.add_theme_constant_override("separation", 3)
			var bf := _face(boss, 22.0, -1.0, Color(UIKit.T_WARN, 0.8))
			bf.name = "StepBoss"
			bf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			nr.add_child(bf)
			nr.add_child(num)
			cv.add_child(nr)
		else:
			num.custom_minimum_size = Vector2(0, 22)
			num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cv.add_child(num)
		row.add_child(cv)
	v.add_child(row)

# ------------------------------------------------------------------ WEEKLY EVENT
# (w1_modes finding 15: the page says HOW POINTS ARE EARNED, from Events' own numbers, and the bar says where the
# next prize is; the week's twists in words, the place as on Today's Mission, the button a plain FIGHT)
func _event() -> void:
	var th := Events.theme()
	var st := Events.state(_save)
	var nx := Events.next_step(_save)
	if not nx.is_empty():
		_prize(Dictionary(nx.reward), ("Ready to claim" if Events.claimable(_save) else "Next prize: %d points" % int(nx.points)))
	var wk := _card()
	wk.get_parent().name = "Week"
	wk.add_child(_where(Events.stage(_save), "A stage you cleared, changed for this week"))
	wk.add_child(_rule())
	wk.add_child(_twists(Array(th.mods)))
	# where he stands this week: the points and the way to the next reward
	var v := _card()
	v.get_parent().name = "Points"
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 6)
	prow.add_child(UIKit.title(str(int(st.points)), 28, UIKit.TEXT))
	# THE NUMBER TO REACH is the next prize NOT YET REACHED (review of w1_modes: with a prize waiting to be claimed the
	# line read "45 / 40 points" over a full bar; the waiting prize is said by "Ready to claim" and the Claim button)
	var rc := Events.reached(_save)
	var goal := int(Events.TRACK[rc].points) if rc < Events.TRACK.size() else 0
	var of := UIKit.title(("/ %d points" % goal) if goal > 0 else "points", 14, UIKit.SOFT)
	of.name = "PointsOf"
	of.size_flags_vertical = Control.SIZE_SHRINK_END
	prow.add_child(of)
	v.add_child(prow)
	if not nx.is_empty():
		var from_p := 0 if rc == 0 else int(Events.TRACK[rc - 1].points)
		var share := 1.0 if goal <= 0 else clampf(float(int(st.points) - from_p) / maxf(float(goal - from_p), 1.0), 0.0, 1.0)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(0, 8)
		bar.draw.connect(func() -> void:
			bar.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 4, Vector2.ZERO), Rect2(Vector2.ZERO, bar.size))
			if share > 0.0:
				bar.draw_style_box(UIKit.pill(UIKit.GOLD if share >= 1.0 else UIKit.CYAN, 4, Vector2.ZERO), Rect2(Vector2.ZERO, Vector2(maxf(bar.size.x * share, 8.0), bar.size.y))))
		v.add_child(bar)
	# how points are earned, from the rule itself (Events.points_for: a win, +5 hull above half, +5 nearly untouched; a loss)
	var clean := Events.points_for(true, 1.0, 0.0)
	var how := UIKit.label("A win: %d points. A clean win: up to %d. A loss: %d." % [Events.points_for(true, 0.0, 1.0), clean, Events.points_for(false, 0.0, 1.0)], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	how.name = "HowPoints"
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(how)
	# a LOADOUT week (Events.loadout): the kit everyone flies, in one row
	var kit := Events.loadout(Events.stage(_save), th)
	if not kit.is_empty():
		var kv := _card()
		var kh := HBoxContainer.new()
		kh.add_theme_constant_override("separation", 8)
		kh.add_child(UIKit.chip("SAME KIT FOR ALL", UIKit.CYAN))
		kv.add_child(kh)
		var kr := HBoxContainer.new()
		kr.add_theme_constant_override("separation", 8)
		var face := TextureRect.new()
		face.texture = Rewards.hero_face(String(kit.hero))
		face.custom_minimum_size = Vector2(46, 46)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		kr.add_child(face)
		var kn := VBoxContainer.new()
		kn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kn.alignment = BoxContainer.ALIGNMENT_CENTER
		kn.add_theme_constant_override("separation", 0)
		kn.add_child(UIKit.title("%s  Lv.%d" % [String(Heroes.ROSTER[kit.hero].name), int(kit.hero_level)], 15, UIKit.TEXT))
		kn.add_child(UIKit.label("%s  Lv.%d" % [String(GearData.CLASS_NAMES[kit.weapon_class]), int(kit.weapon_level)], 12, UIKit.SOFT))
		kr.add_child(kn)
		for bid in kit.base:
			var bp := TextureRect.new()
			bp.texture = Base.pic(String(bid))
			bp.custom_minimum_size = Vector2(34, 34)
			bp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			kr.add_child(bp)
		kv.add_child(kr)
	# the track of ten: one picture a step, its points under it
	var tv := _card()
	tv.get_parent().name = "Track"
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 8)
	for i in Events.TRACK.size():
		var taken: bool = i < int(st.claimed)
		var ready: bool = not taken and int(st.points) >= int(Events.TRACK[i].points)
		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 1)
		cv.add_child(Rewards.token(Events.track_reward(i), 46.0, {"done": taken}))
		cv.add_child(UIKit.label(str(int(Events.TRACK[i].points)), 11, UIKit.GOLD if ready else (UIKit.SOFT if taken else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(cv)
	tv.add_child(grid)
	# every point is also a token for the Event store (Store > Event): one small link
	var shop := UIKit.ghost_button("Event store  ·  %d tokens" % Events.tokens(_save), 13)
	shop.name = "EventShop"
	shop.custom_minimum_size = Vector2(0, 50)
	shop.pressed.connect(func() -> void:
		get_tree().root.set_meta("store_tab", 5)   # Store > Event (an old number: store.gd OLD_TAB)
		UIKit.to_tab(self, "NavStore"))
	_body.add_child(shop)
	if Events.claimable(_save):   # a reward to claim: the second button at the foot (FIGHT stays the gold one)
		var cb := UIKit.teal_button("Claim reward", 15)
		cb.name = "Claim"
		cb.custom_minimum_size = Vector2(0, 50)
		UIKit.dot(cb, true)
		cb.pressed.connect(_claim_event)
		_foot.add_child(cb)
	_main("FIGHT", func() -> void: _fight("event"))

func _claim_event() -> void:
	var sv := Progress.read()
	var got := Events.claim_next(sv)
	if got.is_empty():
		return
	Progress.write(sv)
	_build()
	Rewards.card(self, "Event reward", got, {"save": sv})   # MEDIUM (rewards.gd)

# ------------------------------------------------------------------ ELEMENT TRIALS
# The six elements; one is shown: its next step's prize as ONE picture (that hero's shards), its twists, and the
# heroes of that element he owns, to PICK who flies (no silent swap; the one on duty first when he fits).
func _trials() -> void:
	if _el == "" or not Heroes.ELEMENTS.has(_el):
		_el = _first_element()
	var grid := GridContainer.new()
	grid.name = "Elements"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for el in Heroes.ELEMENTS:
		grid.add_child(_element_tile(String(el)))
	var steps := Promotion.etrial_steps(_save, _el)
	var done: bool = steps >= Promotion.ETRIAL_STEPS
	var heroes := Promotion.etrial_owned_heroes(_save, _el)
	var flyer := String(_pick.get(_el, heroes[0] if not heroes.is_empty() else ""))
	if not done:
		_prize(Promotion.etrial_reward(steps, true, _el, flyer), "Step %d of %d" % [steps + 1, Promotion.ETRIAL_STEPS], {"lead": "shards"})
	_body.add_child(grid)
	var v := _card()
	v.get_parent().name = "Detail"
	var col := Heroes.element_color(_el)
	v.add_child(UIKit.title(Heroes.element_name(_el).to_upper(), 16, col.lerp(Color.WHITE, 0.3), HORIZONTAL_ALIGNMENT_CENTER))
	if done:
		v.add_child(UIKit.label("Every step won", 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		_main("Ladder complete", Callable(), false)
		return
	v.add_child(_twists(Array(Promotion.ETRIAL_MODS[steps])))
	if heroes.is_empty():   # (the foot button says why: "Needs an Electric hero"; it was said twice)
		_main(Promotion.etrial_why_not(_save, _el), Callable(), false)
		return
	v.add_child(UIKit.label("Who flies", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var faces := HBoxContainer.new()
	faces.name = "Flyers"
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.add_theme_constant_override("separation", 10)
	for hid in heroes:
		faces.add_child(_hero_pick(String(hid), String(hid) == flyer, col))
	v.add_child(faces)
	var step := steps
	var el := _el
	_main("FIGHT  ·  step %d" % (steps + 1), func() -> void:
		if not Energy.try_play(self, false):
			return
		var s := Progress.read()
		Promotion.start_etrial(s, el, step, flyer)
		Progress.write(s)
		UIKit.go(self, "res://battle.tscn"))

# the element shown first: the one of the hero on duty while he can fight it, else the first that can be fought
func _first_element() -> String:
	var on := Heroes.element_of(Heroes.selected(Heroes.read(_save)))
	if Promotion.etrial_why_not(_save, on) == "":
		return on
	for el in Heroes.ELEMENTS:
		if Promotion.etrial_why_not(_save, String(el)) == "":
			return String(el)
	return on

func _element_tile(el: String) -> Button:
	var col := Heroes.element_color(el)
	var steps := Promotion.etrial_steps(_save, el)
	var ready := Promotion.etrial_why_not(_save, el) == ""
	var on := el == _el
	var b := Button.new()
	b.name = "El_" + el
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 92)
	var nb := UIKit.box(Color(col.r * 0.2 + 0.03, col.g * 0.2 + 0.04, col.b * 0.22 + 0.07, 0.95) if on else Color(UIKit.CARD_HI, 0.6), Color(col, 0.95) if on else Color(1, 1, 1, 0.05), 18, 2 if on else 1)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, nb)
	var bv := VBoxContainer.new()
	bv.set_anchors_preset(Control.PRESET_FULL_RECT)
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 4)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ei := TextureRect.new()
	ei.texture = UIKit.element_icon(el)
	ei.custom_minimum_size = Vector2(0, 34)
	ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ei.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not ready and steps < Promotion.ETRIAL_STEPS:
		ei.modulate = UIKit.LOCKED_TINT
	bv.add_child(ei)
	var nl := UIKit.title(Heroes.element_name(el), 13, UIKit.TEXT if ready or on else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.clip_text = true
	bv.add_child(nl)
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(0, 10)
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.draw.connect(func() -> void:
		var w := 13.0 * Promotion.ETRIAL_STEPS
		var x0 := (pips.size.x - w) * 0.5
		for i in Promotion.ETRIAL_STEPS:
			var c := Vector2(x0 + 6.5 + i * 13.0, 5.0)
			if i < steps:
				pips.draw_circle(c, 4.0, col)
			else:
				pips.draw_arc(c, 3.6, 0.0, TAU, 16, Color(col, 0.5), 1.3, true))
	bv.add_child(pips)
	b.add_child(bv)
	b.pressed.connect(func() -> void:
		if _el != el:
			_el = el
			_build())
	UIKit.press_fx(b)
	return b

# a hero of the element: his face, ringed when he is the one who flies; a tap picks him
func _hero_pick(hid: String, on: bool, col: Color) -> Button:
	var b := Button.new()
	b.name = "Fly_" + hid
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(68, 68)
	var sb := UIKit.box(Color(UIKit.CARD, 0.9), Color(col, 1.0) if on else Color(1, 1, 1, 0.08), 34, 3 if on else 1)
	sb.set_content_margin_all(4)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, sb)
	var f := TextureRect.new()
	f.texture = Rewards.hero_face(hid)
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.offset_left = 6.0
	f.offset_top = 6.0
	f.offset_right = -6.0
	f.offset_bottom = -6.0
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not on:
		f.modulate = Color(1, 1, 1, 0.6)
	b.add_child(f)
	b.tooltip_text = String(Heroes.ROSTER[hid].name) if Heroes.ROSTER.has(hid) else hid
	b.pressed.connect(func() -> void:
		_pick[_el] = hid
		_build())
	UIKit.press_fx(b)
	return b

# ------------------------------------------------------------------ RANKS
# THE PAGE OPENS ON ITS PAINTING AND NAME (w1_modes finding 4; it used to open scrolled down a list of ten rows that
# each repeated "+6% attack · +6% base"). Under the banner: the rank he holds with his total bonus, what EVERY rank
# gives said ONCE, then the climb's next three steps: the NEXT rank big with its twists in words, the two above it
# dimmed. "All ranks" unfolds the whole climb (the top rank at the top), "Fewer" folds it again. Insignia: Luna's
# icons/rank_<id>.png. One CHALLENGE at the foot. Ranks open by campaign stage.
const RANKS_AHEAD := 2   # ranks shown above the next one while the climb is folded
func _ranks() -> void:
	var r := Promotion.rank(_save)
	var nxt := Promotion.next(_save)
	var total := Promotion.RANKS.size()
	var now := HBoxContainer.new()
	now.name = "RankNowRow"
	now.alignment = BoxContainer.ALIGNMENT_CENTER
	now.add_theme_constant_override("separation", 8)
	if r > 0:
		var ins := TextureRect.new()
		ins.texture = Promotion.insignia(r - 1)
		ins.custom_minimum_size = Vector2(40, 40)
		ins.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ins.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		now.add_child(ins)
	var won := UIKit.title(("You are %s  ·  %s" % [Promotion.rank_name(_save), Promotion.bonus_text(r)]) if r > 0 else "No rank yet", 14, UIKit.GOLD if r > 0 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	won.name = "RankNow"
	won.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	now.add_child(won)
	_body.add_child(now)
	var gives := UIKit.label("Every rank: %s, for good" % ", ".join(Promotion.rank_gives()), 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	gives.name = "RankGives"
	_body.add_child(gives)
	var top := total - 1 if (_ranks_all or nxt < 0) else mini(nxt + RANKS_AHEAD, total - 1)
	var low := 0 if (_ranks_all or nxt < 0) else nxt
	var v := _card()
	v.get_parent().name = "ClimbCard"
	var climb := VBoxContainer.new()
	climb.name = "Climb"
	climb.add_theme_constant_override("separation", 0)
	for i in range(top, low - 1, -1):
		climb.add_child(_rank_row(i, i < r, i == nxt))
	v.add_child(climb)
	if total > RANKS_AHEAD + 1 and nxt >= 0:
		var all := UIKit.ghost_button("Fewer" if _ranks_all else "All %d ranks" % total, 13)
		all.name = "AllRanks"
		all.custom_minimum_size = Vector2(0, 50)
		all.pressed.connect(func() -> void:
			_ranks_all = not _ranks_all
			_build())
		_body.add_child(all)
	if nxt < 0:
		_main("Every rank won", Callable(), false)
		return
	if Promotion.unlocked(_save):
		var go := nxt
		_main("CHALLENGE", func() -> void: _rank_fight(go))
	else:
		_main("Clear stage %d" % Promotion.open_stage(nxt), Callable(), false)
	if DevTools.on:   # dev mode: fight any rank straight from here (Rudy)
		var drow := HBoxContainer.new()
		drow.add_theme_constant_override("separation", 4)
		for i in range(r, total):
			var fb := UIKit.ghost_button(str(i + 1), 11)
			fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var idx: int = i
			fb.pressed.connect(func() -> void: _rank_fight(idx))
			drow.add_child(fb)
		_body.add_child(drow)

func _rank_fight(i: int) -> void:
	if not Energy.try_play(self, false):   # full price: a rank fight is never a free tutorial stage
		return
	var s := Progress.read()
	Promotion.start(s, i)
	Progress.write(s)
	UIKit.go(self, "res://battle.tscn")

func _rank_row(i: int, won: bool, is_next: bool) -> Control:
	var rk: Dictionary = Promotion.RANKS[i]
	var px := 96.0 if is_next else 52.0
	var row := HBoxContainer.new()
	row.name = "Rank_%d" % (i + 1)
	row.add_theme_constant_override("separation", 14)
	# the insignia, on the climb's line
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(104, px + (24.0 if is_next else 12.0))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lit := won or is_next
	var col := Promotion.insignia_tint(i)
	holder.draw.connect(func() -> void:
		var x := holder.size.x * 0.5
		holder.draw_line(Vector2(x, 0), Vector2(x, holder.size.y), Color(UIKit.GOLD, 0.55) if won else Color(1, 1, 1, 0.1), 3.0, true)
		if is_next:
			var c := holder.size * 0.5
			for g in 5:
				holder.draw_circle(c, px * (0.62 - g * 0.08), Color(UIKit.GOLD, 0.04 + 0.025 * g)))
	var tr := TextureRect.new()
	tr.name = "Insignia"
	tr.texture = Promotion.insignia(i)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_CENTER)
	tr.offset_left = -px * 0.5
	tr.offset_right = px * 0.5
	tr.offset_top = -px * 0.5
	tr.offset_bottom = px * 0.5
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = col if lit else Color(col.r * 0.3, col.g * 0.33, col.b * 0.42, 0.85)
	holder.add_child(tr)
	row.add_child(holder)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 4)
	if is_next:
		tv.add_child(UIKit.title("NEXT RANK", 11, UIKit.GOLD))
	tv.add_child(UIKit.title("%d  ·  %s" % [i + 1, String(rk.name)], 22 if is_next else 16, UIKit.TEXT if lit else UIKit.SOFT))
	if is_next:
		tv.add_child(_twists(Array(Promotion.RANK_MODS[i])))
		if not Promotion.unlocked(_save):
			var lc := UIKit.locked_chip(UIKit.need_stage(Promotion.open_stage(i)))   # (w2_polish 3: the one locked wording)
			lc.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # (a chip its own width: it stretched into a dark bar across the row; review of w1_modes)
			tv.add_child(lc)
	elif won:
		tv.add_child(UIKit.label("Won", 11, UIKit.T_UPGRADE))
	row.add_child(tv)
	return row

# capture hooks (tools/dev/capture.gd CAP_CALL="_dbg_mode|horde")
func _dbg_mode(id: String) -> void:
	mode = id if IDS.has(id) else "mission"
	_build()

func _dbg_ranks_all() -> void:   # Ranks with the whole climb unfolded
	_ranks_all = true
	_build()
