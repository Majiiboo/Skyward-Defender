extends Control
# THE MODES PAGE (overhauled 2026-12-07 from Rudy's phone notes, SETTLED-2026-12-07.md Modes 1-3, Claude + Luna):
#   - Campaign as ONE wide painted banner on top (Luna's icons/mode_campaign_banner.png; until then a crop of the current
#     planet's painting): "Campaign", "Stage N · name", and a gold "Star chest ready" with a small chest when one waits.
#     The ONLY card with a progress line. A tap opens the Campaign map.
#   - The other open modes as a 2-column grid of square tiles in FIXED unlock order (TILES; no re-sort by state):
#     Luna's tile picture (icons/mode_<id>.png; stand-ins meanwhile), the name with the gold NEW chip right AFTER it, at
#     most one short line, a small gold reward mark when a reward waits. All still (no grow/shrink), no progress bars,
#     no "new today" / "new week" state texts, no "Next ... after stage N" pill.
#   - Every tile opens its mode's OWN page (no drawers): the launch modes share mode_page.gd; Expedition = run_map.tscn,
#     Elite = the Campaign map on Elite.
# Locked modes are not drawn (Unlocks.open_modes); each arrives with its unlock moment and wears NEW until opened.

# the tiles in UNLOCK order (Unlocks: Mission 7, Element Trials 12, Expedition 15, Horde 20, Ranks 25, Event 30,
# Boss Rush 35, Elite 40). The ids are the old card ids (the NEW chips a save has seen use them); "promotion" = Ranks.
const TILES := ["daily", "trials", "run", "horde", "promotion", "event", "bossrush", "elite"]
# card id -> the mode's picture / page id (icons/mode_<page>.png, ModePage ids)
const PAGE := {"daily": "mission", "trials": "trials", "run": "expedition", "horde": "horde", "promotion": "ranks",
	"event": "event", "bossrush": "bossrush", "elite": "elite"}
const NAME := {"daily": "Today's Mission", "trials": "Element Trials", "run": "Expedition", "horde": "Horde",
	"promotion": "Ranks", "bossrush": "Boss Rush", "elite": "Elite Campaign"}
const BANNER := "res://icons/mode_campaign_banner.png"
const LONE_TILE_H := 300.0     # (fresh review) a mode tile alone on its row: full width, this tall
const LONE_BANNER_H := 210.0   # ... and the Campaign banner over it (150 otherwise)

var player_level := 1
var selected_stage := 1
var stage_unlocked := 1
var _save := {}   # the save as read on open
var _promo_btn: Control   # the Ranks tile (tips)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)   # the living planet wallpaper behind the page
	var sv := Progress.read()
	if Promotion.etrial_restore(sv):   # the hero an element trial borrowed goes back on duty
		Progress.write(sv)
	_load()
	_build()
	_fade_in_overlay()

func _load() -> void:
	if SaveIO.exists():
		var d = SaveIO.read()
		if typeof(d) == TYPE_DICTIONARY:
			_save = d
			DevTools.on = bool(d.get("dev_mode", false))
			player_level = Turrets.pilot_level(int(d.get("pilot_xp", 0)))
			stage_unlocked = StageData.stage_top(d)   # dev mode: every stage
			selected_stage = clampi(int(d.get("selected_stage", 1)), 1, stage_unlocked)

func _build() -> void:
	# THE HEADER STAYS (size check 2026-12-03, as on Store, Heroes, the Lab): Back and the title sit above the list,
	# only the cards scroll
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))   # the page's picture runs up behind the camera cutout; its buttons start below it
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	root.add_child(page)
	var scroll := KineticScroll.new()   # the house list: a drag scrolls from anywhere (Rudy, dev265)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var lm := MarginContainer.new()   # (room above the first tile for the NEW chip's pop)
	lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm.add_theme_constant_override("margin_top", 6)
	scroll.set_content(lm)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	lm.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_on_back_pressed)
	top.add_child(back)
	top.add_child(UIKit.screen_title("MODES"))
	page.add_child(top)
	page.add_child(scroll)
	scroll.remember("modes")   # where the page was, for the session
	_build_clean(col)
	UIKit.reveal(col, 0.06)
	call_deferred("_tips")

func _build_clean(col: VBoxContainer) -> void:
	var reached := Unlocks.open_modes(_save)
	var fresh := Unlocks.news(_save, "mode", reached)
	if not _save.is_empty():
		var f := Progress.read()   # (the first look takes what is open now as seen: kept in the file)
		if not f.get("new_seen", {}).has("mode"):
			Unlocks.news(f, "mode", reached)
			Progress.write(f)
	col.add_child(_campaign_banner())
	var grid := GridContainer.new()
	grid.name = "ModeGrid"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for id in TILES:
		var mid := String(id)
		if not (reached.has(mid) or DevTools.on):
			continue
		var t := _tile(mid, fresh.has(mid))
		grid.add_child(t)
		if fresh.has(mid) and Unlocks.first_sight("mode", mid):
			UIKit.pop_new(t, 0.35)   # (once, the day it opens; then it just stands)
	# NEW CHIPS EXPIRE AFTER ONE VISIT (FIRST-HOUR FIXES (a)): seen on this page now, gone next time (they stayed until tapped)
	if not _save.is_empty() and not DevTools.on:
		for mid in fresh:
			Unlocks.opened(_save, "mode", String(mid))
	var nxt := _next_locked(reached) if (TEASER and not DevTools.on) else ""
	if nxt != "":
		grid.add_child(_teaser(nxt))
	if grid.get_child_count() == 1:
		# (fresh review, 11 Dec) ONE TILE ALONE (stage 3: only the locked Today's Mission): it stood in the left half of a
		# two-column grid over 430 px of empty sky, an unfinished-looking page. Alone it takes the whole row as a wide card,
		# and the Campaign banner above grows taller. Which modes show (and when) is unchanged.
		grid.columns = 1
		(grid.get_child(0) as Control).set_meta("max_h", LONE_TILE_H)
		var cb := col.get_node_or_null("Mode_standard") as Control
		if cb != null:
			cb.custom_minimum_size.y = LONE_BANNER_H
	if grid.get_child_count() > 0:
		col.add_child(grid)
	else:
		grid.free()

# ------------------------------------------------------------------ the Campaign banner
static func chest_waits(save: Dictionary) -> bool:
	for a in StageData.AREAS.size():
		if Campaign.chest_ready(save, a):
			return true
	return false

func _campaign_banner() -> Button:
	var b := Button.new()
	b.name = "Mode_standard"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 150)
	b.clip_contents = true
	var nb := UIStates.glass(24.0)   # (the shared kit's glass: one thin cyan edge)
	nb.set_content_margin_all(0)
	for st in ["normal", "hover", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, nb)
	var pb := UIStates.glass(24.0)
	pb.bg_color = UIKit.CARD_HI
	b.add_theme_stylebox_override("pressed", pb)
	# the picture: Luna's banner when it is in, else the current planet's painted horizon, covering the card
	var art := Control.new()
	art.name = "Art"
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.offset_left = 2.0
	art.offset_top = 2.0
	art.offset_right = -2.0
	art.offset_bottom = -2.0
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.name = "BannerPic"
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = _banner_pic()
	art.add_child(tr)
	var shade := Control.new()   # dark under the words on the left, the picture clear on the right
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.draw.connect(func() -> void:
		var s := shade.size
		var dark := Color(0.02, 0.03, 0.08, 0.86)
		var clear := Color(0.02, 0.03, 0.08, 0.0)
		shade.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x * 0.75, 0), Vector2(s.x * 0.75, s.y), Vector2(0, s.y)]),
			PackedColorArray([dark, clear, clear, dark])))
	art.add_child(shade)
	b.add_child(art)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 18.0
	h.offset_right = -16.0
	h.offset_top = 12.0
	h.offset_bottom = -12.0
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 4)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UIKit.title("Campaign", 28, UIKit.TEXT))
	var l1 := UIKit.label("Stage %d  ·  %s" % [selected_stage, StageData.stage_name(selected_stage)], 15, UIKit.TEXT)
	l1.name = "StageLine"
	UIKit.fit(l1)
	tv.add_child(l1)
	if chest_waits(_save):   # a star chest is ready on the trail (the old "Continue · a chest waits")
		var cr := UIKit.iconed(UIKit.ic("chest2_u_closed", "ic_pack"), "Star chest ready", 14, UIKit.GOLD, 24.0)
		cr.name = "ChestLine"
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(cr)
	h.add_child(tv)
	h.add_child(_arrow_disc())
	b.pressed.connect(func() -> void: _open_campaign(false))
	UIKit.press_fx(b)
	return b

func _banner_pic() -> Texture2D:
	if ResourceLoader.exists(BANNER):
		return load(BANNER)
	var pk := Backdrop.planet_of(String(StageData.sector(selected_stage).get("bg", "hive_a")))
	var p := "res://skies/%s_planet.webp" % pk
	return load(p) if ResourceLoader.exists(p) else UIKit.ic("modes_planet", "ic_base")

func _arrow_disc() -> Control:
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(48, 48)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.draw.connect(func() -> void:
		var c := disc.size * 0.5
		disc.draw_circle(c, 24.0, Color(UIKit.CARD_HI, 0.92))
		disc.draw_arc(c, 24.0, 0.0, TAU, 40, Color(1, 1, 1, 0.12), 1.2, true)
		disc.draw_polyline(PackedVector2Array([c + Vector2(-3, -8), c + Vector2(5, 0), c + Vector2(-3, 8)]), UIKit.TEXT, 3.0, true))
	return disc

# ------------------------------------------------------------------ the mode tiles
# a mode's picture (Luna's tile when it is in; ModePage.pic has the stand-ins)
func _mode_pic(id: String) -> Texture2D:
	return ModePage.pic(String(PAGE.get(id, id)))

func _mode_tint(id: String) -> Color:
	return ModePage.tint(String(PAGE.get(id, id)))

# ONE NEW RULE (Rudy's note 3): the gold NEW chip after the name when the mode has just opened and was never opened,
# or Today's Mission has no step won today, or the week's event has no points yet
func _is_new(id: String, fresh: bool) -> bool:
	if fresh:
		return true
	match id:
		"daily": return Promotion.daily_steps_taken(_save) == 0
		"event": return int(Events.state(_save).points) == 0
	return false

# a reward waits on that mode's page (the small gold mark in the tile's corner)
func _reward_waits(id: String) -> bool:
	match id:
		"run":
			var rr := Runs.active(_save)
			return not rr.is_empty() and Runs.over(rr) and Runs.reward(rr).size() > 0
		"event":
			return Events.claimable(_save)
	return false

# the one short line under the name (never a progress line: that is the Campaign banner's alone).
# ONE JOB ON EVERY TILE: WHAT THE MODE PAYS (w1_modes finding 10b; the lines used to mix what you do "Endless waves",
# what you get "Hero shards" and a state "Expedition 1" / "Rookie"). The state is on the mode's own page; a prize that
# waits is the gold mark in the tile's corner, a mission not played today the NEW chip.
const PAYS := {"daily": "Crystals, every day", "trials": "Hero shards", "run": "The big prize pod", "horde": "Crystals and Keycards",
	"promotion": "Stronger for good", "event": "Event prizes", "bossrush": "Hero Cores", "elite": "Essence and shards"}
func _short(id: String) -> String:
	return String(PAYS.get(id, ""))

func _tile(id: String, fresh: bool) -> Button:
	var pid := String(PAGE.get(id, id))
	var tint := _mode_tint(id)
	var b := Button.new()
	b.name = "Mode_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 200)
	b.resized.connect(func() -> void:   # a square: as tall as it is wide
		if b.size.x > 40.0 and absf(b.custom_minimum_size.y - minf(b.size.x, float(b.get_meta("max_h", 100000.0)))) > 1.0:
			b.custom_minimum_size.y = minf(b.size.x, float(b.get_meta("max_h", 100000.0))))   # (max_h: a lone tile on a wide row, _build_clean)
	var nb := UIStates.glass(22.0)   # (the shared kit's glass: one thin cyan edge)
	for st in ["normal", "hover", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, nb)
	var pb := UIStates.glass(22.0)
	pb.bg_color = UIKit.CARD_HI
	b.add_theme_stylebox_override("pressed", pb)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8.0
	v.offset_right = -8.0
	v.offset_top = 8.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	# the picture: Luna's tile fills its frame; a stand-in sits on a soft tile washed in the mode's colour
	var frame := PanelContainer.new()
	frame.name = "Pic"
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.clip_contents = true
	var fs := UIKit.box(Color(tint.r * 0.16 + 0.03, tint.g * 0.16 + 0.04, tint.b * 0.2 + 0.06), Color(0, 0, 0, 0), 16, 0)
	fs.set_content_margin_all(0 if ModePage.painted(pid) else 12)
	frame.add_theme_stylebox_override("panel", fs)
	var tr := TextureRect.new()
	tr.texture = _mode_pic(id)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if ModePage.painted(pid) else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	v.add_child(frame)
	if id == "event":   # the week's name is the title: a small over-line says it is the weekly event
		var ov := UIKit.title("WEEKLY EVENT", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		ov.name = "OverLine"
		v.add_child(ov)
	var nrow := HBoxContainer.new()
	nrow.name = "NameRow"
	nrow.alignment = BoxContainer.ALIGNMENT_CENTER
	nrow.add_theme_constant_override("separation", 6)
	nrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := UIKit.title(String(Events.theme().name) if id == "event" else String(NAME.get(id, id)), 17, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "Name"
	nm.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # (not clipped: a clipped label in a centred row has no width; the longest name, "Borrowed Wings", fits)
	nrow.add_child(nm)
	if _is_new(id, fresh):
		var chip := UIKit.new_chip()
		chip.name = "NewChip"
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nrow.add_child(chip)
	v.add_child(nrow)
	var line := _short(id)
	if line != "":
		var l := UIKit.label(line, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "Line"
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(l)
	if _reward_waits(id):   # a reward waits: a small gold mark in the corner
		var mark := Control.new()
		mark.name = "RewardMark"
		mark.custom_minimum_size = Vector2(30, 30)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		mark.offset_left = -36.0
		mark.offset_right = -6.0
		mark.offset_top = 6.0
		mark.offset_bottom = 36.0
		var gift := UIKit.ic("ic_gift", "ic_pack")
		mark.draw.connect(func() -> void:
			var c := mark.size * 0.5
			mark.draw_circle(c, 15.0, UIKit.GOLD)
			mark.draw_arc(c, 15.0, 0.0, TAU, 32, Color(1, 1, 1, 0.5), 1.2, true)
			if gift != null:
				mark.draw_texture_rect(gift, Rect2(c - Vector2(10, 10), Vector2(20, 20)), false, UIKit.GOLD_INK))
		b.add_child(mark)
	b.pressed.connect(func() -> void:   # opened once: the just-unlocked NEW goes (Unlocks.opened)
		if Unlocks.is_new(_save, "mode", id):
			Unlocks.opened(_save, "mode", id)
		_open(id))
	UIKit.press_fx(b)
	if id == "promotion":
		_promo_btn = b
	return b

# ONE "NEXT UP" TILE (w1_modes finding 10a, the audit of 10 Dec; the standing rule "hide locked things plus ONE next-up
# teaser"): after the open tiles, the NEXT mode to open as one dark tile: its picture dimmed, a padlock, its name, and
# the stage to clear. From stage 7 to 12 the page was one tile on an empty page and nothing said more was coming.
# (The "Next ... after stage N" text pill was taken out on 7 Dec from Rudy's notes; this is a tile of the grid, not a
# line of text: TEASER = false takes it out again if he does not want it.)
const TEASER := true
const GATE := {"daily": "daily", "trials": "trials", "run": "run", "horde": "horde", "promotion": "ranks", "event": "event", "bossrush": "bossrush", "elite": "elite"}   # tile id -> Unlocks id

func _next_locked(reached: Array) -> String:
	for id in TILES:
		if not reached.has(String(id)):
			return String(id)
	return ""

func _teaser(id: String) -> Button:
	var pid := String(PAGE.get(id, id))
	var clear := Unlocks.stage_of(String(GATE.get(id, id)))
	var b := Button.new()
	b.name = "NextUp"
	b.set_meta("mode", id)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 200)
	b.resized.connect(func() -> void:   # a square, as the open tiles
		if b.size.x > 40.0 and absf(b.custom_minimum_size.y - minf(b.size.x, float(b.get_meta("max_h", 100000.0)))) > 1.0:
			b.custom_minimum_size.y = minf(b.size.x, float(b.get_meta("max_h", 100000.0))))   # (max_h: a lone tile on a wide row, _build_clean)
	var nb := UIKit.box(Color(UIKit.T_BG, 0.72), Color(UIKit.T_BORDER, 0.7), 22.0, 1)
	for st in ["normal", "hover", "disabled", "focus", "pressed"]:
		b.add_theme_stylebox_override(st, nb)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8.0
	v.offset_right = -8.0
	v.offset_top = 8.0
	v.offset_bottom = -10.0
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var frame := PanelContainer.new()
	frame.name = "Pic"
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.clip_contents = true
	var fs := UIKit.box(Color(UIKit.T_BG, 0.9), Color(0, 0, 0, 0), 16, 0)
	fs.set_content_margin_all(0 if ModePage.painted(pid) else 12)
	frame.add_theme_stylebox_override("panel", fs)
	var tr := TextureRect.new()
	tr.texture = _mode_pic(id)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if ModePage.painted(pid) else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = Color(0.26, 0.3, 0.4, 1.0)   # (her painting, dimmed: it waits)
	frame.add_child(tr)
	var lock := Control.new()   # the padlock, on a dark disc in the middle of the picture
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad := UIKit.ic("ui_padlock")
	lock.draw.connect(func() -> void:
		var c := lock.size * 0.5
		lock.draw_circle(c, 30.0, Color(UIKit.T_BG, 0.82))
		lock.draw_arc(c, 30.0, 0.0, TAU, 40, Color(UIKit.T_BORDER, 0.9), 1.0, true)
		if pad != null:
			lock.draw_texture_rect(pad, Rect2(c - Vector2(18, 18), Vector2(36, 36)), false, Color(1, 1, 1, 0.9)))
	frame.add_child(lock)
	v.add_child(frame)
	var nm := UIKit.title("Weekly Event" if id == "event" else String(NAME.get(id, id)), 17, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.name = "Name"
	v.add_child(nm)
	var l := UIKit.locked_chip(UIKit.need_stage(clear))   # (w2_polish 3: the one locked state, the padlock chip)
	l.name = "LineChip"
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for c in l.find_children("*", "Label", true, false):
		c.name = "Line"   # (the words, as before: tests read them)
	v.add_child(l)
	b.pressed.connect(func() -> void: UIKit.toast(self, "%s to open it" % UIKit.need_stage(clear), pad, UIKit.TEXT))
	return b

# every tile opens the mode's own page
func _open(id: String) -> void:
	match id:
		"run": UIKit.go(self, "res://run_map.tscn")
		"elite": _open_campaign(true)
		_: ModePage.open(self, String(PAGE.get(id, "mission")))

# Campaign / Elite Campaign: the trail of stages (stage_map.tscn), with the story and the star chests
func _open_campaign(elite: bool) -> void:
	get_tree().root.set_meta("campaign_elite", elite)
	get_tree().root.set_meta("campaign_back", "res://modes.tscn")
	UIKit.go(self, "res://stage_map.tscn")

func _on_back_pressed() -> void:
	UIKit.go(self, "res://hub.tscn")

# the page rises and fades in over the world (UIKit.enter, dev157); no more black cut
func _fade_in_overlay() -> void:
	UIKit.enter(self)

func _tips() -> void:
	Tips.first(get_tree(), [["promotion", _promo_btn]])
	var hs := Progress.read()   # the small one-line hints (Hints): the newest mode that is open and unexplained
	var hl: Array = []
	if Runs.open(hs):
		hl.append("run")
	Hints.show(self, hl)

# capture hooks (CAP_CALL="_dbg_page|horde"): a mode's own page
func _dbg_page(id: String) -> void:
	ModePage.open(self, id)
