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
const LINES := {"mission": "One new fight a day for crystals; win days in a row for more.", "trials": "Win shards to ascend your heroes.",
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
var _next_row: Control = null   # Ranks: the next rank's row (the climb opens on it)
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
	_next_row = null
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
	if _next_row != null:
		_scroll.call_deferred("ensure_visible", _next_row, 60.0, false)

# THE PAINTED HEADER (key lunaart, 9 Dec): Luna's scene as a wide BANNER BAND at the top of the page. The whole painting
# shows (icons/mode_<id>_scene.png is 960 x 420: the band takes that shape at the page's width, so nothing of it is cut
# on a phone), its top corners rounded, its foot fading softly into the page (BANNER_SHADER: alpha only, her colours are
# not touched), and the mode's name stands over that faded foot (Oxanium, the kit's title; a soft shadow so it reads on
# any painting). Until a scene is painted: the tile picture large on a lit surface in the mode's colour, the name under
# it as before.
const BANNER_ASPECT := 420.0 / 960.0   # tools/cut_modes.gd cuts every scene to this shape
const BANNER_FADE := 0.46              # the share of the band's height, from its foot, that fades into the page
const BANNER_SHADER := "shader_type canvas_item;
uniform vec2 px = vec2(448.0, 196.0);
uniform float radius = 22.0;
uniform float fade = 0.46;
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

# the twists of a fight as icons; a tap says what one does (one line)
func _twists(mods: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Twists"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	for m in mods:
		var mid := String(m)
		if not Promotion.MODS.has(mid):
			continue
		var md: Dictionary = Promotion.MODS[mid]
		var good := bool(md.good)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(44, 44)
		TouchPad.pad(b)   # (touch area 50 x 50: REVIEW-fuelcap.md)
		b.tooltip_text = "%s: %s" % [String(md.name), String(md.text)]
		var col: Color = Promotion.GOOD_COL if good else Promotion.BAD_COL
		var sb := UIKit.box(Color(col.r * 0.18, col.g * 0.18, col.b * 0.22, 0.9), Color(col, 0.55), 14, 1)
		sb.set_content_margin_all(5)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, sb)
		var ti := TextureRect.new()
		ti.texture = Promotion.mod_icon(mid)
		ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ti.set_anchors_preset(Control.PRESET_FULL_RECT)
		ti.offset_left = 7.0
		ti.offset_top = 7.0
		ti.offset_right = -7.0
		ti.offset_bottom = -7.0
		ti.modulate = col.lerp(Color.WHITE, 0.4)
		ti.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ti)
		var say := "%s: %s" % [String(md.name), String(md.text)]
		b.pressed.connect(func() -> void: UIKit.toast(self, say, null, col.lerp(Color.WHITE, 0.5), 2.2))
		h.add_child(b)
	return h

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
func _mission() -> void:
	Promotion.daily_open(_save)   # (picks up a scenario forced for a test)
	var sc := Promotion.daily_scenario()
	var taken := Promotion.daily_steps_taken(_save)
	var streak := Promotion.daily_streak(_save)
	var won_today := Promotion.daily_done(_save)
	var pay_streak := streak if won_today else mini(streak + 1, Promotion.STREAK_MAX)
	var all := {}
	for i in 3:
		if i >= taken:
			all = Rewards.sum([all, Promotion.daily_step_reward(_save, i, pay_streak)])
	if not all.is_empty():
		_prize(all, "Today's prize")
	var v := _card()
	var sn := UIKit.title(String(sc.name), 20, Color(sc.col).lerp(Color.WHITE, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
	sn.name = "Scenario"
	v.add_child(sn)
	var st := UIKit.label(String(sc.text), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(st)
	v.add_child(_twists(Array(sc.mods)))
	var steps := _card()
	steps.name = "Steps"
	for i in 3:
		var done := i < taken
		var row := HBoxContainer.new()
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
		row.add_child(Rewards.token(Promotion.daily_step_reward(_save, i, pay_streak), 44.0, {"done": done}))
		steps.add_child(row)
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
		_main("FIGHT  ·  Stage %d" % Promotion.daily_stage(_save), func() -> void: _fight("daily"))

# ------------------------------------------------------------------ HORDE / BOSS RUSH
func _horde() -> void:
	var best := Horde.best(_save)
	var old := int(_save.get("best_horde", 0))
	_prize(Horde.mile_reward(Horde.next_mile(_save)), "Wave %d" % Horde.next_mile(_save))
	_best_block(("WAVE %d" % best) if best > 0 else ("FRESH START" if old > 0 else "NO RUN YET"), best > 0, ("your best" if best > 0 else ("old best: wave %d" % old if old > 0 else "")))
	_track(Horde.paid(_save), Horde.MILE, Horde.mile_reward, "Wave")
	var st := Horde.stats(_save)
	var hs := Horde.best_score(_save)
	_body.add_child(_numbers([["Start wave", str(Horde.start_wave(_save, Horde.stage_of(_save)) + 1)], ["High score", UIKit.num(hs) if hs > 0 else "-"], ["Most kills", UIKit.num(int(st.kills)) if int(st.kills) > 0 else "-"]]))
	_main("START", func() -> void: _fight("horde"))

func _rush() -> void:
	var rb := BossRush.best(_save)
	var best := int(rb.n)
	var old := int(rb.n_old)
	_prize(BossRush.mile_reward(BossRush.next_mile(_save)), "Round %d" % BossRush.next_mile(_save))
	_best_block(("%d %s" % [best, "ROUND" if best == 1 else "ROUNDS"]) if best > 0 else ("FRESH START" if old > 0 else "NO RUN YET"), best > 0, ("your best" if best > 0 else ("old best: %d rounds" % old if old > 0 else "")))
	_track(int(rb.paid), BossRush.MILE, BossRush.mile_reward, "Round")
	_body.add_child(_numbers([["Start round", str(BossRush.start_round(_save, BossRush.stage(_save)) + 1)], ["Best time", BossRush.time_text(float(rb.t)) if best > 0 else "-"], ["Coins a round", UIKit.num(BossRush.round_coins(BossRush.stage(_save)))]]))
	_main("START", func() -> void: _fight("bossrush"))

func _best_block(big: String, lit: bool, small: String) -> void:
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", -4)
	bv.add_child(UIKit.title(big, 34, UIKit.GOLD if lit else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if small != "":
		bv.add_child(UIKit.label(small, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	_body.add_child(bv)

# THE PRIZE TRACK: six milestones, each ONE picture (Rewards.token), the next one to win second from the left
func _track(paid: int, mile: int, reward_of: Callable, word: String) -> void:
	var v := _card()
	v.get_parent().name = "Track"
	v.add_child(UIKit.label("FIRST-TIME PRIZES", 11, UIKit.SOFT))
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
		cv.add_child(UIKit.label(("%s %d" % [word, m]) if i == 0 else str(m), 12, UIKit.GOLD if nxt else (UIKit.SOFT if done else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(cv)
	v.add_child(row)

# ------------------------------------------------------------------ WEEKLY EVENT
func _event() -> void:
	var th := Events.theme()
	var st := Events.state(_save)
	var nx := Events.next_step(_save)
	if not nx.is_empty():
		_prize(Dictionary(nx.reward), ("Ready to claim" if Events.claimable(_save) else "At %d points" % int(nx.points)))
	_body.add_child(_twists(Array(th.mods)))
	# where he stands this week: the points and the way to the next reward
	var v := _card()
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_CENTER
	prow.add_theme_constant_override("separation", 6)
	prow.add_child(UIKit.title(str(int(st.points)), 28, UIKit.TEXT))
	var of := UIKit.title("points", 14, UIKit.SOFT)
	of.size_flags_vertical = Control.SIZE_SHRINK_END
	prow.add_child(of)
	v.add_child(prow)
	if not nx.is_empty():
		var from_p := 0 if int(st.claimed) == 0 else int(Events.TRACK[int(st.claimed) - 1].points)
		var share := clampf(float(int(st.points) - from_p) / maxf(float(int(nx.points) - from_p), 1.0), 0.0, 1.0)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(0, 8)
		bar.draw.connect(func() -> void:
			bar.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 4, Vector2.ZERO), Rect2(Vector2.ZERO, bar.size))
			if share > 0.0:
				bar.draw_style_box(UIKit.pill(UIKit.GOLD if share >= 1.0 else UIKit.CYAN, 4, Vector2.ZERO), Rect2(Vector2.ZERO, Vector2(maxf(bar.size.x * share, 8.0), bar.size.y))))
		v.add_child(bar)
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
	shop.custom_minimum_size = Vector2(0, 40)
	shop.pressed.connect(func() -> void:
		get_tree().root.set_meta("store_tab", 5)   # Store > Event (an old number: store.gd OLD_TAB)
		UIKit.to_tab(self, "NavStore"))
	_body.add_child(shop)
	if Events.claimable(_save):   # a reward to claim: the second button at the foot (FIGHT stays the gold one)
		var cb := UIKit.teal_button("Claim reward", 15)
		cb.name = "Claim"
		cb.custom_minimum_size = Vector2(0, 46)
		UIKit.dot(cb, true)
		cb.pressed.connect(_claim_event)
		_foot.add_child(cb)
	_main("FIGHT  ·  Stage %d" % Events.stage(_save), func() -> void: _fight("event"))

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
# The ten ranks as a climb (the top rank at the top): each its insignia (Luna's icons/rank_<id>.png; the chevron
# the gold chevron until then), won ones lit, the next one big; "+6% attack · +6% base" under EVERY rank (no hidden stats);
# the next one's twists as icons (tap for one line). One CHALLENGE at the foot. Ranks open by campaign stage.
func _ranks() -> void:
	var r := Promotion.rank(_save)
	var nxt := Promotion.next(_save)
	var total := Promotion.RANKS.size()
	var won := UIKit.title(("You are %s  ·  %s" % [Promotion.rank_name(_save), Promotion.bonus_text(r)]) if r > 0 else "No rank yet", 14, UIKit.GOLD if r > 0 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	won.name = "RankNow"
	_body.add_child(won)
	var climb := VBoxContainer.new()
	climb.name = "Climb"
	climb.add_theme_constant_override("separation", 0)
	for k in total:
		var i := total - 1 - k
		climb.add_child(_rank_row(i, i < r, i == nxt))
	_body.add_child(climb)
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
	var px := 96.0 if is_next else 56.0
	var row := HBoxContainer.new()
	row.name = "Rank_%d" % (i + 1)
	row.add_theme_constant_override("separation", 14)
	# the insignia, on the climb's line
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(104, px + (24.0 if is_next else 14.0))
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
	tv.add_theme_constant_override("separation", 3)
	tv.add_child(UIKit.title("%d  ·  %s" % [i + 1, String(rk.name)], 22 if is_next else 16, UIKit.TEXT if lit else UIKit.SOFT))
	tv.add_child(UIKit.label(Promotion.rank_gives_line(), 12, UIKit.GOLD if won else (UIKit.TEXT if is_next else UIKit.SOFT)))
	if is_next:
		var tw := _twists(Array(Promotion.RANK_MODS[i]))
		tw.alignment = BoxContainer.ALIGNMENT_BEGIN
		tv.add_child(tw)
		if not Promotion.unlocked(_save):
			tv.add_child(UIKit.locked_chip("Stage %d" % Promotion.open_stage(i)))
		_next_row = row
	elif won:
		tv.add_child(UIKit.label("Won", 11, UIKit.T_UPGRADE))
	row.add_child(tv)
	return row

# capture hooks (tools/dev/capture.gd CAP_CALL="_dbg_mode|horde")
func _dbg_mode(id: String) -> void:
	mode = id if IDS.has(id) else "mission"
	_build()
