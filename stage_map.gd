extends Control
# THE CAMPAIGN (2026-11-10; was the Stage Map; the trail rebuilt 2026-11-30): a winding trail of all
# sixty stages from the bottom up, six planets of ten. Opened from Modes > Campaign / Elite Campaign.
# THE LOOK (2026-11-30, Rudy: "if the campaign icons need the numbers, if they need platforms ...
# anything that could be redone to look better"): every stage is one of Luna's PLATFORMS (route/
# platform.png, cut for the Expedition's board; the boss decks route/platform_boss.png) with its number
# on the deck, joined by her STEPPING STONES. Cleared = a rim lit in the planet's colour and its stars
# in gold under it; the NEXT stage = the one bright thing on the screen: a gold rim that breathes, a
# beam and a PLAY chip over it (no hero since 7 Dec); locked = dark with a padlock. A boss stage carries
# the boss's own picture, centred (in colour on planets reached, a dark shape beyond).
# Each planet starts (at its bottom) with a BOX: its picture, name and few words, its enemy family, and
# its stars as a bar with the three star-chest pods on it; a tap opens its sheet. A slim header under the top bar names
# the planet you are scrolling through. The painted skies sit on a layer behind the trail that moves
# a little slower (parallax) and still blend into each other with no dividing line.
# CALM (the design bar, 2026-11-30): only what is ready to tap moves (the next stage, a ready chest, an
# unread note); everything else stands still.
# Rules live in campaign.gd (stars, chests, story notes); nothing here changes them.
# ELITE (root meta "campaign_elite", or the pills at the top): the same trail up to your Elite
# stage in purple, no stars or chests; Play starts the stage on Elite.
# Battery saver (Perf.lite): no parallax, no drifting specks or debris; the page then only redraws
# while it scrolls or while something that breathes is on screen.

const STEP := 122.0           # vertical distance between stages
const K_EXTRA := [0.0, 0.0, 0.0, 0.0, 26.0, 72.0, 72.0, 72.0, 72.0, 104.0]   # more room round the mini-boss (5th) and the boss (10th)
const BAN_H := 214.0          # the banner zone at the start (the bottom) of each planet
const BAN_CARD := 186.0        # (was 128: the planet box grew its picture, its tag and bigger faces, phone notes 7 Dec)
const FIRST_UP := 80.0        # a planet's first stage sits this far above its banner zone
const TOP_ROOM := 140.0       # above the boss: its picture
const BAND_H := BAN_H + FIRST_UP + 9.0 * STEP + 104.0 + TOP_ROOM
const PAD_BOT := 36.0
const PAD_TOP := 64.0
const SIDE := 16.0            # the page margin (the same on every page)
const BLEND_H := 150.0        # one planet's sky fades up into the next (no dividing line, Rudy 2026-11-06)
const PAR := 0.14             # how much slower the skies move than the trail
const STICKY_H := 28.0
const PW := 90.0              # a platform's width on screen
const PW_MINI := 114.0
const PW_BOSS := 142.0
const PLAT_ASPECT := 169.0 / 256.0
const BOSS_ASPECT := 284.0 / 384.0
const PLAT_TOP_Y := 0.43      # the middle of the deck's top oval, down the cut picture (as run_map.gd)
const PLAT_SQUASH := 0.52     # how flat that oval is
const BOSS_TOP_Y := 0.415
const BOSS_SQUASH := 0.56
const CHIP_UP := 54.0         # the PLAY chip over the next stage's deck (over the boss on a boss stage: _play_at)
const CYAN := Color(0.31, 0.88, 1.0)
const GOLD := Color(1.0, 0.78, 0.27)
const ELITE := Color(0.73, 0.6, 1.0)
const MUTED := Color(0.62, 0.70, 0.84)
const GREEN := Color(0.45, 0.95, 0.68)
const BOSS_COL := Color(1.0, 0.42, 0.34)
const MINI_COL := Color(1.0, 0.64, 0.34)
const NIGHT := Color(0.025, 0.04, 0.09)
const POD_KEYS := ["u", "e", "l"]   # the three star chests of a planet: Luna's supply pods, small to grand
const GOALS := ["Clear the stage", "Base hull above half", ""]   # the three stars (battle _objectives); the third is Promotion.untouched_text() (was "Take no damage")

var unlocked := 1
var _cleared := 0   # stages really cleared on this ladder: past the last one `unlocked` stays at 60 (night round 4)
var _all_done := false   # the WHOLE ladder is cleared (stage 60 won): no current stage, no PLAY chip. NOT when Elite only waits on Standard (round 4 review)
var _bounty_won := {}            # stages whose bounty is won (the medal on the trail)
var selected := 1
var stars := {}
var elite := false
var t := 0.0
var _lite := false
var _top_h := 64.0
var _safe_t := 0.0   # the cutout at the top of the screen (status bar, camera hole)
var _scroll: KineticScroll
var _sky: Control                # the painted skies, behind the trail (parallax)
var _trail: Control
var _over: Control               # drawn over the hero: the PLAY chip
var _sticky: Control
var _card_layer: Control = null  # the open sheet (stage card, story note): the house sheet, UIKit.sheet_frame
var _dbg_no_note := 0             # capture: CAP_SET="_dbg_no_note=1" keeps the unread story note shut
var _press_pos := Vector2.ZERO
var _font: Font = preload("res://fonts/inter_text.tres")
var _title_font: Font = preload("res://fonts/oxanium_heavy.tres")
var _tex := {}
var _debris: Array = []          # [rocks], [wrecks]
var _play_sb: StyleBoxFlat
var _deep_sb: StyleBoxFlat        # one box, re-tinted for every plate and card that _deep_box draws
var _last_sv := -1.0
var _cur_area := -1
var _foe_done := {}               # planets whose bug pictures are loaded (_preload_area)
var _busy_until := 0.0
var _dip_s := 0
var _dip_t := -9.0
var _d := {}                     # the save, as read when the page opened (re-read after a claim or a note)
var _pstars: Array = []          # stars earned per planet
var _taken: Array = []           # star chests taken per planet
var _earned: Array = []
var _notes: Array = []           # [{a, i, pos, fresh, tex}]
var _pods: Array = []            # [{a, k, pos}] the ready star chests (tap to claim)
var _specks: Array = []

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_d = Progress.read()
	if Promotion.etrial_restore(_d):   # the hero an element trial borrowed goes back on duty before a stage is played
		Progress.write(_d)
	DevTools.on = bool(_d.get("dev_mode", false))   # before the gates (dev mode opens every stage)
	_lite = Perf.lite() or Perf.read(_d) == "saver"
	var root := get_tree().root
	var elite_open: bool = DevTools.on or (Unlocks.open(_d, "elite") and Turrets.pilot_level(int(_d.get("pilot_xp", 0))) >= 10)
	elite = elite_open and bool(root.get_meta("campaign_elite", false))
	unlocked = StageData.elite_top(_d) if elite else StageData.stage_top(_d)   # dev mode: every stage
	_cleared = (unlocked - 1) if DevTools.on else mini((int(_d.get("elite_unlocked", 1)) if elite else int(_d.get("stage_unlocked", 1))) - 1, StageData.MAX_STAGE)
	_all_done = not DevTools.on and _cleared >= StageData.MAX_STAGE
	for bs in range(Bounties.BOUNTY_FROM, StageData.MAX_STAGE + 1):
		if Bounties.done(_d, bs):
			_bounty_won[bs] = true
	selected = clampi(int(_d.get("selected_stage", 1)), 1, unlocked)
	var s = _d.get("stars", {})
	stars = s if typeof(s) == TYPE_DICTIONARY else {}
	_load_art()
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.012, 0.03)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_safe_t = SafeAreaMargin.top_inset(get_viewport())   # (2026-12-02 audit: the bar sat under the status bar and camera hole)
	_top_h = (108.0 if elite_open else 64.0) + _safe_t
	_sky = Control.new()
	_sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sky.offset_top = _top_h
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.clip_contents = true
	_sky.draw.connect(_draw_sky)
	add_child(_sky)
	_scroll = KineticScroll.new()   # the trail: a map rubber-bands at its ends (it moves, it does not stretch), no bar
	_scroll.edge_mode = 1
	_scroll.show_bar = false
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.offset_top = _top_h
	add_child(_scroll)
	_trail = Control.new()
	_trail.custom_minimum_size = Vector2(0, _total_h())
	_trail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trail.gui_input.connect(_on_trail_input)
	_scroll.set_content(_trail)
	_make_chunks()   # the trail in pieces that draw once and are only moved (MOTION-STANDARD 3.3)
	# the PLAY chip over the next stage (the hero no longer stands there: Rudy's phone notes 7 Dec, Modes 8)
	_over = Control.new()
	_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_over)
	_trail.add_child(_over)
	_build_top(elite_open)
	_sticky = Control.new()
	_sticky.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_sticky.offset_top = _top_h
	_sticky.offset_bottom = _top_h + STICKY_H
	_sticky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sticky.draw.connect(_draw_sticky)
	add_child(_sticky)
	if not elite:
		_build_replay()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 10:
		_specks.append([rng.randf(), rng.randf(), rng.randf(), rng.randf()])
	# open already on the next stage (dev mode: on the stage picked), then a short glide up to it and a fade in
	# Home's "Heat N is open" line: open on that planet with its Heat sheet up (overnight modes review, finding 2)
	var heat_a := int(root.get_meta("campaign_heat", -1))
	if root.has_meta("campaign_heat"):
		root.remove_meta("campaign_heat")
	if heat_a >= 0 and not _heat_on(heat_a):
		heat_a = -1
	await get_tree().process_frame
	_refresh_marks()
	var focus := selected if DevTools.on else unlocked
	if heat_a >= 0:
		focus = Heat.boss_stage(heat_a) - 9   # (the planet's banner, where its Heat chip sits)
	var target := _scroll_for(focus)
	_scroll.scroll_to(target + 150.0, false)
	_scroll.scroll_to(target)   # a short glide up to it (EDGE; a touch stops it and takes its speed)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)
	if heat_a >= 0:
		# after the fade-in: the sheet's dim blurs its own copy of the screen, and a copy taken at once was black
		await get_tree().create_timer(0.3).timeout
		if is_inside_tree() and not _card_open():
			_open_heat(heat_a)
		return   # (no hint or story note on top of the sheet: they wait for a later visit)
	# THE STORY (Rudy's phone notes 7 Dec, Modes 7: "the story pops up every time I open Campaign"): only a FRESH note
	# (opened since the last visit) opens by itself, once; the older unread ones are marked read and stay on the trail
	# as faces to tap (Campaign.visit). The replay button in the corner opens the latest note again.
	var fresh: Array = []
	if not elite:
		var vd := Progress.read()
		fresh = Campaign.visit(vd)
		Progress.write(vd)
		_refresh_marks()
	if not elite and fresh.is_empty():   # not on top of a story message
		Hints.show(self, ["campaign", "bounty"])
	if not fresh.is_empty():
		await get_tree().create_timer(0.7).timeout
		if is_inside_tree() and not _card_open() and _dbg_no_note == 0:
			_open_note(int(fresh[0]), int(fresh[1]))

# a planet's bug pictures (its five faces and both bosses), loaded OUTSIDE draw: for the selected stage's
# planet on open, then from _process for each planet as it nears the screen (and one ahead), so the draw
# code only reads _tex (all six planets up front made the page take ~120 ms to open; 2026-12-02 perf audit)
func _preload_area(a: int) -> void:
	if a < 0 or a >= StageData.AREAS.size() or _foe_done.has(a):
		return
	_foe_done[a] = true
	if not _chunks.is_empty():   # (its pieces draw again with the pictures)
		_redraw_planet(a)
	for id in _family(a):
		if not _tex.has("foe_" + id):
			_tex["foe_" + id] = Codex.enemy_tex(id)
	for mini in [true, false]:
		var bid := StageData.boss_id(a * 10 + 1, mini)
		if not _tex.has("foe_" + bid):
			_tex["foe_" + bid] = Codex.enemy_tex(bid)
	# the planet's own picture for its box (Luna's horizon of it, as the fight's sky shows it)
	var pp := _planet_path(a)
	_tex["planet_%d" % a] = load(pp) if ResourceLoader.exists(pp) else null

func _planet_path(a: int) -> String:
	return "res://skies/%s_planet.webp" % Backdrop.planet_of(String(StageData.SECTORS[a * 2].get("bg", "hive_a")))

# every picture the trail draws, loaded before the first draw (a texture first loaded while drawing shows white)
# the trail's fixed pictures kept for the run (night round 6; the planet backdrops are not: they are big):
# Home's stage button leads here often, and every visit loaded them all again
static var _keep := {}
static func _kl(p: String) -> Texture2D:
	if not _keep.has(p):
		_keep[p] = load(p) if ResourceLoader.exists(p) else null
	return _keep[p]

func _load_art() -> void:
	for n in ["platform", "platform_boss", "stone", "land_ring", "tick", "emblem_boss"]:
		var p := "res://route/%s.png" % n
		_tex[n] = _kl(p)
	for kind in ["rock", "wreck"]:
		var list: Array = []
		for n in range(1, 5):
			var dp := "res://route/debris_%s_%d.png" % [kind, n]
			var dt := _kl(dp)
			if dt != null:
				list.append(dt)
		_debris.append(list)
	for k in POD_KEYS:
		_tex["pod_" + k] = UIKit.ic("chest2_%s_closed" % k)
		_tex["pod_open_" + k] = UIKit.ic("chest2_%s_open" % k)
	_tex["padlock"] = UIKit.ic("ui_padlock")
	for who in ["calm", "urgent", "helmet_calm"]:
		var cp := "res://ui/commander_%s.png" % who
		_tex["cmd_" + who] = _kl(cp)
	var sa := StageData.area_index(selected)   # the page opens on the selected stage: its planet's bugs (and the neighbours')
	for a in [sa - 1, sa, sa + 1]:
		_preload_area(a)
	_deep_sb = StyleBoxFlat.new()
	_deep_sb.anti_aliasing = true
	_play_sb = StyleBoxFlat.new()
	_play_sb.bg_color = GOLD
	_play_sb.set_corner_radius_all(11)
	_play_sb.anti_aliasing = true
	_play_sb.shadow_color = Color(0, 0, 0, 0.35)
	_play_sb.shadow_size = 3

# the five faces of a planet's enemy family: its four kinds and its boss
func _family(a: int) -> Array:
	var out: Array = []
	for role in ["scout", "drifter", "spitter", "diver"]:
		out.append(StageData.family_unit(a, role))
	out.append(StageData.boss_id(a * 10 + 1, false))
	return out

# the planet's own colour (its rim light in the fights), a little brighter; purple on Elite
func _area_col(a: int) -> Color:
	if elite:
		return ELITE
	return (StageData.SECTORS[clampi(a, 0, StageData.AREAS.size() - 1) * 2].rim as Color).lightened(0.18)

func _process(delta: float) -> void:
	t += delta
	if _scroll == null or _trail == null or _over == null:
		return
	var sv := _scroll.scroll_y   # (the float offset: the parallax and the chunks follow it to the pixel)
	var moved := absf(sv - _last_sv) > 0.001
	_last_sv = sv
	if moved:
		_show_chunks(sv)
		# bug pictures for every planet in reach of the screen, plus one ahead, before this frame's draw
		var a_lo := _area_at(float(sv) + _scroll.size.y + 400.0)
		var a_hi := _area_at(float(sv) - 400.0)
		for pa in range(a_lo - 1, a_hi + 2):
			_preload_area(pa)
		var a := _area_at(float(sv) + _scroll.size.y * 0.5)
		if a != _cur_area:
			_cur_area = a
			_sticky.queue_redraw()
	var live := t < _busy_until or _live_in_view(float(sv))
	if not _lite:
		_sky.queue_redraw()   # the specks and debris drift
	elif moved:
		_sky.queue_redraw()
	if not (moved or live):
		return   # nothing that breathes is on screen and the page is still: the trail keeps its last picture
	if live:
		_redraw_live(sv)   # only the pieces with something breathing redraw; a scroll only moves them
	_over.queue_redraw()

# is anything that breathes on screen (the next stage, a ready chest, an unread note)?
func _live_in_view(sv: float) -> bool:
	var y0 := sv - 160.0
	var y1 := sv + _scroll.size.y + 160.0
	var cy := _node_pos(unlocked).y
	if cy > y0 and cy < y1:
		return true
	for pd in _pods:
		if pd.pos.y > y0 and pd.pos.y < y1:
			return true
	for n in _notes:
		if n.fresh and n.pos.y > y0 and n.pos.y < y1:
			return true
	return false

func _stars_of(s: int) -> int:
	return int(stars.get(str(s), 0))

# the painted skies: dimmed so the trail reads, with a purple cast on Elite
func _sky_dim() -> Color:
	return Color(0.5, 0.42, 0.72) if elite else Color(0.62, 0.62, 0.68)

# ------------------------------------------------------------------ layout

func _w() -> float:
	return maxf(_trail.size.x if _trail != null else size.x, 360.0)

func _total_h() -> float:
	return StageData.AREAS.size() * BAND_H + PAD_BOT + PAD_TOP

# y of the bottom of planet a's band (stage 1 sits at the bottom of the whole trail)
func _band_bottom(a: int) -> float:
	return _total_h() - PAD_BOT - a * BAND_H

# which planet a height on the trail belongs to
func _area_at(y: float) -> int:
	return clampi(int((_total_h() - PAD_BOT - y) / BAND_H), 0, StageData.AREAS.size() - 1)

func _node_pos(s: int) -> Vector2:
	var a := StageData.area_index(s)
	var k := StageData.area_stage(s) - 1
	var w := _w()
	var y := _band_bottom(a) - BAN_H - FIRST_UP - k * STEP - float(K_EXTRA[k])
	var swing := 0.27 if StageData.boss_kind(s) == "" else (0.13 if k == 4 else 0.0)   # the boss decks are wide: nearer the middle
	return Vector2(w * 0.5 + sin(float(s) * 0.85) * w * swing, y)

func _pw(s: int) -> float:
	var kind := StageData.boss_kind(s)
	return PW_BOSS if kind == "boss" else (PW_MINI if kind == "mini" else PW)

func _ph(s: int) -> float:
	return _pw(s) * (PLAT_ASPECT if StageData.boss_kind(s) == "" else BOSS_ASPECT)

# how far the picture reaches under the middle of its deck
func _under(s: int) -> float:
	return _ph(s) * (1.0 - (PLAT_TOP_Y if StageData.boss_kind(s) == "" else BOSS_TOP_Y))

func _banner_rect(a: int) -> Rect2:
	return Rect2(SIDE, _band_bottom(a) - BAN_H + 16.0, _w() - SIDE * 2.0, BAN_CARD)

# where the scroll must be to show stage s a little under the middle of the screen
func _scroll_for(s: int) -> int:
	return clampi(int(_node_pos(s).y - _scroll.size.y * 0.56), 0, int(maxf(_total_h() - _scroll.size.y, 0.0)))

# the middle of the PLAY chip: over the next stage's deck, over the boss's head on a boss stage
func _play_at() -> Vector2:
	var p := _node_pos(unlocked)
	var kind := StageData.boss_kind(unlocked)
	if kind != "":
		return p + Vector2(0.0, -6.0 - _boss_size(unlocked).y - 20.0)
	return p + Vector2(0.0, -CHIP_UP)

# a boss stage's picture and its size on the deck: centred on it, a little bigger since the hero left (phone notes 7
# Dec, Modes 8), never wider than the deck
func _boss_tex(s: int) -> Texture2D:
	var bt: Texture2D = _tex.get("foe_" + StageData.boss_id(s, StageData.boss_kind(s) == "mini"))
	return bt if bt != null else _tex.get("emblem_boss")

func _boss_size(s: int) -> Vector2:
	var bh := 104.0 if StageData.boss_kind(s) == "boss" else 78.0
	var bt := _boss_tex(s)
	if bt == null:
		return Vector2(bh, bh)
	var bw: float = bh * float(bt.get_width()) / float(bt.get_height())
	var cap := _pw(s) * 0.95
	if bw > cap:
		bw = cap
		bh = bw * float(bt.get_height()) / float(bt.get_width())
	return Vector2(bw, bh)

# a platform stands still; it dips under a tap
func _lift(s: int) -> float:
	if s == _dip_s and t - _dip_t < 0.24:
		return sin((t - _dip_t) / 0.24 * PI) * 5.0
	return 0.0

# ------------------------------------------------------------------ what is waiting (chests, notes)

func _refresh_marks() -> void:
	_d = Progress.read()
	_pstars.clear()
	_taken.clear()
	_earned.clear()
	_notes.clear()
	_pods.clear()
	var w := _w()
	for a in StageData.AREAS.size():
		_pstars.append(Campaign.planet_stars(_d, a))
		_taken.append(Campaign.chests_taken(_d, a))
		_earned.append(Campaign.chests_earned(_d, a))
		if elite:
			continue
		for k in range(int(_taken[a]), int(_earned[a])):
			_pods.append({"a": a, "k": k, "pos": _pod_pos(a, k)})
		if StageData.area_index(unlocked) < a:
			continue
		for i in Campaign.STORY[a].size():
			if not Campaign.note_open(_d, a, i):
				continue
			var ns := Campaign.note_stage(a, i)
			var np := _node_pos(ns)
			var side := -1.0 if np.x > w * 0.5 else 1.0
			var at := int(Campaign.STORY[a][i].at)
			var who := "cmd_helmet_calm" if at == 10 else ("cmd_urgent" if at == 5 else "cmd_calm")
			_notes.append({"a": a, "i": i, "pos": Vector2(clampf(np.x + side * (_pw(ns) * 0.5 + 30.0), 36.0, w - 36.0), np.y - 6.0),
				"fresh": not Campaign.note_read(_d, a, i), "tex": _tex.get(who)})
	_busy_until = t + 0.3
	if not _chunks.is_empty():
		_redraw_chunks()
	if _sticky != null:
		_sticky.queue_redraw()

# the star bar on a planet's banner and the place of chest k (0..2) on it
const BAR_END_IN := 48.0
const BAR_X := 104.0   # the bar starts here in from the card's left edge (the stars count sits before it)
const BAR_Y := 160.0   # and this far down (under the picture, the name and the faces)
# the planet box's rows (Rudy's phone notes 7 Dec, Modes 10): the planet's picture on the left, its number, name and
# tag beside it, then its enemies' faces, then the stars and the three star chests
const BOX_PIC_R := 38.0   # the planet picture, a round window
const BOX_TEXT_X := 104.0 # where the words and the faces start
const BOX_FACE := 36.0    # one enemy face (round)
const BOX_FACE_GAP := 41.0
const BOX_FACE_Y := 100.0
func _bar(a: int) -> Rect2:
	var r := _banner_rect(a)
	# (ends 48 px in from the card's right edge: the 30-star pod stands on its end, and its ready ring and glow spilled
	# past the card at 32: overnight UI review 2026-12-05)
	return Rect2(r.position.x + BAR_X, r.position.y + BAR_Y, r.size.x - BAR_X - BAR_END_IN, 7.0)

func _pod_pos(a: int, k: int) -> Vector2:
	var b := _bar(a)
	return Vector2(b.position.x + b.size.x * float(Campaign.STAR_MARKS[k]) / 30.0, b.position.y - 18.0)

# ------------------------------------------------------------------ the skies (behind the trail)

# a height on the trail -> a height on the sky layer: squeezed a little toward the middle of the screen,
# so the skies slide slower than the trail in front of them
func _sky_y(y: float, par: float) -> float:
	var vh := _sky.size.y
	return vh * 0.5 + (y - _scroll.scroll_y - vh * 0.5) * (1.0 - par)

func _zone_tex(q: int) -> Texture2D:
	var key: String = "bg_" + String(StageData.SECTORS[q].bg)
	if not _tex.has(key):
		_tex[key] = load("res://backdrops/%s.webp" % String(StageData.SECTORS[q].bg))
	return _tex[key]

# zone q (two a planet): its top and bottom on the trail. Zone A = the banner and stages 1-5, zone B = 6-10
func _zone_span(q: int) -> Vector2:
	var a := q / 2
	var bottom := _band_bottom(a)
	var split := _node_pos(a * 10 + 5).y - (STEP + 46.0) * 0.5
	if q == 0:
		return Vector2(split, bottom + PAD_BOT + 120.0)   # the first sky runs on under the foot of the trail
	if q == StageData.SECTORS.size() - 1:
		return Vector2(bottom - BAND_H - PAD_TOP - 120.0, split)   # and the last one over its top
	return Vector2(split, bottom) if q % 2 == 0 else Vector2(bottom - BAND_H, split)

func _draw_sky() -> void:
	if _scroll == null:
		return
	var w := _sky.size.x
	var vh := _sky.size.y
	var par := 0.0 if _lite else PAR
	var dim := _sky_dim()
	var fade := BLEND_H * (1.0 - par)
	var seen: Array = []
	for q in StageData.SECTORS.size():
		var span := _zone_span(q)
		var y0 := _sky_y(span.x, par)
		var y1 := _sky_y(span.y, par)
		if y1 < -fade or y0 - fade > vh:
			continue
		seen.append(q)
		var tex := _zone_tex(q)
		var k: float = tex.get_width() / w
		var src_h := (y1 - y0) * k
		var src_y: float = maxf(tex.get_height() - src_h - 40.0, 0.0)
		_sky.draw_texture_rect_region(tex, Rect2(0, y0, w, y1 - y0), Rect2(0, src_y, tex.get_width(), minf(src_h, tex.get_height() - src_y)), dim)
	# no dividing lines (Rudy, 2026-11-06): every zone's sky carries on up into the zone above
	# it and fades out there, so one world blends into the next instead of being cut off
	for q in seen:
		if q + 1 >= StageData.SECTORS.size():
			continue
		var span := _zone_span(q)
		var y0 := _sky_y(span.x, par)
		var y1 := _sky_y(span.y, par)
		var tex := _zone_tex(q)
		var k: float = tex.get_width() / w
		var src_y: float = maxf(tex.get_height() - (y1 - y0) * k - 40.0, 0.0)
		var top_y: float = maxf(src_y - fade * k, 0.0)
		var uv0 := Vector2(0, top_y / tex.get_height())
		var uv1 := Vector2(1, src_y / tex.get_height())
		_sky.draw_polygon(PackedVector2Array([Vector2(0, y0 - fade), Vector2(w, y0 - fade), Vector2(w, y0), Vector2(0, y0)]),
			PackedColorArray([Color(dim, 0.0), Color(dim, 0.0), dim, dim]),
			PackedVector2Array([uv0, Vector2(uv1.x, uv0.y), uv1, Vector2(uv0.x, uv1.y)]), tex)
	if _lite:
		return
	# LIFE, kept quiet: Luna's debris drifting at the sides between the sky and the trail (wrecks over the
	# Scrap Belt, rocks elsewhere) ...
	var sv := _scroll.scroll_y
	for a in StageData.AREAS.size():
		var list: Array = _debris[1 if a == 1 else 0] if _debris.size() == 2 else []
		if list.is_empty():
			continue
		var top := _band_bottom(a) - BAND_H
		for n in 4:
			var h0 := _hash01(a * 31 + n * 7 + 1)
			var h1 := _hash01(a * 17 + n * 13 + 5)
			var cy := _sky_y(top + (float(n) + 0.2 + 0.6 * h1) * BAND_H / 4.0, PAR * 0.5)
			if cy < -70.0 or cy > vh + 70.0:
				continue
			var cx := (0.04 + 0.14 * h0) * w if n % 2 == 0 else (0.96 - 0.14 * h0) * w
			var dt: Texture2D = list[int(h0 * 97.0) % list.size()]
			var ds: Vector2 = dt.get_size() * (0.26 + 0.2 * h1)
			_sky.draw_set_transform(Vector2(cx + sin(t * 0.21 + n) * 4.0, cy + cos(t * 0.17 + a + n) * 3.0), h0 * TAU + t * (0.04 if h1 < 0.5 else -0.03), Vector2.ONE)
			_sky.draw_texture_rect(dt, Rect2(-ds * 0.5, ds), false, Color(dim.r * 0.9, dim.g * 0.9, dim.b * 0.95, 0.75))
	_sky.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# ... and a few specks of light rising slowly, nearer than the sky
	var col := _area_col(maxi(_cur_area, 0)).lightened(0.4)
	for i in _specks.size():
		var sp: Array = _specks[i]
		var depth := 0.25 + 0.5 * float(sp[2])
		var y := fposmod(float(sp[1]) * (vh + 40.0) - t * (4.0 + 7.0 * float(sp[3])) - sv * depth, vh + 40.0) - 20.0
		var x := float(sp[0]) * w + sin(t * 0.3 + i * 1.7) * 9.0
		var tw := 0.5 + 0.5 * sin(t * (0.8 + float(sp[3])) + i)
		_sky.draw_circle(Vector2(x, y), 0.9 + 1.1 * depth, Color(col, (0.14 + 0.26 * tw) * depth))

func _hash01(n: int) -> float:
	return fposmod(sin(float(n) * 12.9898 + 4.1414) * 43758.5453, 1.0)

# ------------------------------------------------------------------ the trail

# THE TRAIL IN PIECES (MOTION-STANDARD.md 3.3, phase 3). The trail used to be one canvas that drew what was on screen
# again on every frame it scrolled. Now each STAGE is a piece (a Control over the whole trail that draws only its own
# deck and the path from it up to the next stage), and each planet's banner and story notes are a second piece drawn
# over all of them. A piece draws once and is then only MOVED with the list; it is drawn again only when what it shows
# changes (a chest claimed, a note read, a bug picture loaded) or while something in it breathes (the next stage and
# the gold path into it: two small pieces, so the page at rest redraws two stages, not a planet; review fix). Pieces
# far off the screen are hidden (they draw when they come near), so only the stages near the screen cost draw calls.
# The order keeps the old overlap: stages from the top of the trail down (nearer the player over further up), then
# the banners and notes over every planet, then the jets, the hero and his PLAY chip.
var _chunks: Array[Control] = []   # per stage s (index s; 0 unused): its deck and the path up from it
var _tops: Array[Control] = []     # per planet: its banner and its story notes
var _cv: CanvasItem = null         # the piece being drawn
const PIECE_REACH := 260.0         # how far a stage's glows, beam and boss reach past its deck

func _make_chunks() -> void:
	var n := StageData.AREAS.size()
	_chunks.resize(StageData.MAX_STAGE + 1)
	_tops.resize(n)
	for s in range(StageData.MAX_STAGE, 0, -1):
		var c := Control.new()
		c.name = "Stage%d" % s
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.visible = false   # (shown when it comes near the screen: _show_chunks)
		c.draw.connect(_draw_chunk.bind(s))
		_chunks[s] = c
		_trail.add_child(c)
	for a in range(n - 1, -1, -1):
		var c := Control.new()
		c.name = "Banner%d" % a
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.visible = false
		c.draw.connect(_draw_top.bind(a))
		_tops[a] = c
		_trail.add_child(c)

# a planet's banner piece spans its band (and what its glows and the top / foot of the trail reach)
func _chunk_span(a: int) -> Vector2:
	var top := _band_bottom(a) - BAND_H - (PAD_TOP if a == StageData.AREAS.size() - 1 else 0.0) - 220.0
	var bot := _band_bottom(a) + (PAD_BOT if a == 0 else 0.0) + 220.0
	return Vector2(top, bot)

# a stage's piece spans its deck and the path up to the next one, with what its glows reach
func _stage_span(s: int) -> Vector2:
	var y := _node_pos(s).y
	var up := _node_pos(s + 1).y if s < StageData.MAX_STAGE else y - PAD_TOP
	return Vector2(minf(up, y) - PIECE_REACH, y + PIECE_REACH + (PAD_BOT if s == 1 else 0.0))

func _show_chunks(sv: float) -> void:
	var y0 := sv - 300.0
	var y1 := sv + _scroll.size.y + 300.0
	for s in range(1, _chunks.size()):
		var sp := _stage_span(s)
		var on := sp.y > y0 and sp.x < y1
		if _chunks[s].visible != on:
			_chunks[s].visible = on   # (shown: it draws on its next frame)
	for a in _tops.size():
		var sp := _chunk_span(a)
		var on := sp.y > y0 and sp.x < y1
		if _tops[a].visible != on:
			_tops[a].visible = on

# a planet's pieces draw again (its bug pictures arrived)
func _redraw_planet(a: int) -> void:
	for s in range(1, _chunks.size()):
		if StageData.area_index(s) == a:
			_chunks[s].queue_redraw()
	if a < _tops.size():
		_tops[a].queue_redraw()

# every piece draws again (the marks changed: a chest claimed, a note read, a tap's dip)
func _redraw_chunks() -> void:
	for s in range(1, _chunks.size()):
		_chunks[s].queue_redraw()
	for a in _tops.size():
		_tops[a].queue_redraw()

# only the pieces on screen with something breathing in them
func _redraw_live(sv: float) -> void:
	if t < _busy_until:   # a tap's dip or fresh marks: every piece on show
		for s in range(1, _chunks.size()):
			if _chunks[s].visible:
				_chunks[s].queue_redraw()
		for a in _tops.size():
			if _tops[a].visible:
				_tops[a].queue_redraw()
		return
	var y0 := sv - 160.0
	var y1 := sv + _scroll.size.y + 160.0
	if not _all_done:   # the next stage (its glow, ring, beam, boss) and the gold path climbing into it (stage s - 1's)
		for s in [unlocked, unlocked - 1]:
			if s >= 1 and s <= StageData.MAX_STAGE and _chunks[s].visible:
				var sp := _stage_span(s)
				if sp.y > y0 and sp.x < y1:
					_chunks[s].queue_redraw()
	for pd in _pods:
		if pd.pos.y > y0 and pd.pos.y < y1:
			_tops[int(pd.a)].queue_redraw()
	for nt in _notes:
		if nt.fresh and nt.pos.y > y0 and nt.pos.y < y1:
			_tops[int(nt.a)].queue_redraw()

# a stage's deck and the path from it up to s + 1 (the pieces are stacked from the top of the trail down, so what is
# nearer the player overlaps what is further up, as the one big trail drew it)
func _draw_chunk(s: int) -> void:
	_cv = _chunks[s]
	if s < StageData.MAX_STAGE:
		_draw_path(s)
	_draw_node(s)

func _draw_top(a: int) -> void:
	_cv = _tops[a]
	_draw_banner(a)
	for nt in _notes:
		if int(nt.a) == a:
			_draw_note(nt)

# THE PATH from stage s up to s + 1: Luna's stepping stones. Travelled = lit, on a faint line of the
# planet's light; the last stretch, into the next stage, is gold with a spark climbing it (the one
# thing that leads the eye upward); ahead = dim stones
func _draw_path(s: int) -> void:
	var p0 := _node_pos(s)
	var p1 := _node_pos(s + 1)
	var dv := p1 - p0
	var ln := dv.length()
	var dn := dv / ln
	var d0 := 44.0 if StageData.boss_kind(s) == "" else 118.0   # clear of the deck (a boss: of its picture)
	var d1 := ln - _under(s + 1) - 34.0
	var done := s < unlocked or _all_done
	var col := ELITE if elite else CYAN
	if s + 1 == unlocked and not _all_done:
		col = GOLD
	var ban := _banner_rect(StageData.area_index(s + 1)).grow(12.0)
	var crosses := StageData.area_stage(s) == 10
	if done and not crosses:
		_cv.draw_line(p0 + dn * d0, p0 + dn * d1, Color(col, 0.22), 3.0, true)
	var stone: Texture2D = _tex.get("stone")
	var n := maxi(int((d1 - d0) / 30.0), 1)
	for i in n + 1:
		var q := p0 + dn * lerpf(d0, d1, float(i) / float(n))
		if crosses and ban.has_point(q):
			continue   # the path runs under the planet's banner
		if stone == null:
			_cv.draw_circle(q, 3.0 if done else 2.0, Color(col, 0.8) if done else Color(1, 1, 1, 0.25))
			continue
		var sw := 27.0
		var sh: float = sw * float(stone.get_height()) / float(stone.get_width())
		var sl := 0.92 if done else 0.4
		_cv.draw_texture_rect(stone, Rect2(q.x - sw * 0.5, q.y - sh * 0.43, sw, sh), false, Color(sl, sl, sl * 1.06, 1.0 if done else 0.62))
		if done:
			_cv.draw_set_transform(q, 0.0, Vector2(1.0, 0.44))
			_cv.draw_arc(Vector2.ZERO, sw * 0.47, 0.0, TAU, 28, Color(col, 0.8), 2.2, true)
			_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if s + 1 == unlocked and not _all_done and not crosses:
		var u := fposmod(t * 0.45, 1.0)
		var sp := p0 + dn * lerpf(d0, d1, u)
		var al := sin(u * PI)
		_cv.draw_circle(sp, 5.0, Color(col, 0.22 * al))
		_cv.draw_circle(sp, 2.2, Color(col.lightened(0.6), 0.9 * al))

func _draw_node(s: int) -> void:
	var kind := StageData.boss_kind(s)
	var boss := kind != ""
	var p := _node_pos(s) + Vector2(0.0, _lift(s))
	var pw := _pw(s)
	var ph := _ph(s)
	var cleared := s < unlocked or _all_done
	var current := s == unlocked and not cleared
	var locked := s > unlocked
	var col := ELITE if elite else CYAN   # cleared = cyan on every planet (gold is kept for the one stage to play)
	var breathe := 0.5 + 0.5 * sin(t * 3.0)
	var top_y := BOSS_TOP_Y if boss else PLAT_TOP_Y
	var squash := BOSS_SQUASH if boss else PLAT_SQUASH
	var rim_r := pw * (0.3 if boss else 0.485)
	# the light under and round it
	if current:
		Backdrop.soft_glow(_cv, p, pw * 1.25, Color(GOLD, 0.3 + 0.14 * breathe))
	elif cleared:
		Backdrop.soft_glow(_cv, p + Vector2(0, 6), pw * 0.7, Color(col, 0.12))
	# LUNA'S PLATFORM: her deck, seen from above and a little in front
	var plat: Texture2D = _tex.get("platform_boss" if boss else "platform")
	var lit := 1.7 if current else (1.3 if cleared else 0.36)   # locked decks sit back in the dark, cool and grey (menu pass)
	if plat != null:
		var dc := Color(lit * 0.9, lit * 0.95, lit * 1.2, 0.8) if locked else Color(lit, lit, lit * 1.06, 1.0)
		_cv.draw_texture_rect(plat, Rect2(p.x - pw * 0.5, p.y - ph * top_y, pw, ph), false, dc)
	else:
		_cv.draw_set_transform(p, 0.0, Vector2(1.0, squash))
		_cv.draw_circle(Vector2.ZERO, pw * 0.48, Color(0.08, 0.11, 0.18) if not locked else Color(0.04, 0.05, 0.09))
		_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# its rim: the planet's colour when cleared, breathing gold on the next stage, nothing when locked
	_cv.draw_set_transform(p, 0.0, Vector2(1.0, squash))
	var lw := 2.4 / squash * 0.7
	if current:
		_cv.draw_circle(Vector2.ZERO, rim_r * 0.9, Color(GOLD, 0.1 + 0.06 * breathe))
		_cv.draw_arc(Vector2.ZERO, rim_r, 0.0, TAU, 64, GOLD, lw * 1.25, true)
		_cv.draw_arc(Vector2.ZERO, rim_r + 7.0 + 4.0 * breathe, 0.0, TAU, 64, Color(GOLD, 0.7 - 0.45 * breathe), lw * 0.8, true)
		var ring: Texture2D = _tex.get("land_ring")
		if ring != null and not _lite:   # Luna's landing ring, widening and fading: land here
			var u := fposmod(t * 0.55, 1.0)
			var rr := rim_r * (0.5 + 0.9 * u)
			_cv.draw_texture_rect(ring, Rect2(-rr, -rr, rr * 2.0, rr * 2.0), false, Color(GOLD, 0.5 * (1.0 - u)))
	elif cleared:
		_cv.draw_arc(Vector2.ZERO, rim_r, 0.0, TAU, 64, Color(col, 0.95), lw, true)
	else:
		_cv.draw_arc(Vector2.ZERO, rim_r, 0.0, TAU, 64, Color(1, 1, 1, 0.09), lw * 0.6, true)
	if s == selected and not current:   # the stage picked for Home
		_cv.draw_arc(Vector2.ZERO, rim_r + 6.0, 0.0, TAU, 64, Color(1, 1, 1, 0.85), lw * 0.7, true)
	_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if current:   # a soft beam of light up from the deck
		_cv.draw_polygon(PackedVector2Array([p + Vector2(-pw * 0.3, 0), p + Vector2(pw * 0.3, 0), p + Vector2(pw * 0.2, -150), p + Vector2(-pw * 0.2, -150)]),
			PackedColorArray([Color(GOLD, 0.2 + 0.06 * breathe), Color(GOLD, 0.2 + 0.06 * breathe), Color(GOLD, 0.0), Color(GOLD, 0.0)]))
	# a BOSS stage: the boss itself, centred over its deck. In colour on a planet already reached (dimmed while its
	# stage is locked, so you see what is coming); a dark shape only on planets not reached yet (phone notes 7 Dec)
	if boss:
		var bt := _boss_tex(s)
		if bt != null:
			var bsz := _boss_size(s)
			var bw := bsz.x
			var bh := bsz.y
			var bob := sin(t * 1.7) * 2.4 if current else 0.0   # only the one you are about to fight stirs
			var bc := p + Vector2(0.0, -bh * 0.5 - 6.0 + bob)
			var bcol := BOSS_COL if kind == "boss" else MINI_COL
			var reached := StageData.area_index(unlocked) >= StageData.area_index(s) or _all_done
			_cv.draw_set_transform(Vector2(bc.x, p.y + 2.0), 0.0, Vector2(1.0, 0.4))
			_cv.draw_circle(Vector2.ZERO, bw * 0.34, Color(0, 0, 0, 0.4))
			_cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if reached:
				Backdrop.soft_glow(_cv, bc, bh * 0.75, Color(bcol, 0.22 if current else (0.06 if locked else 0.1)))
			var bm := Color.WHITE
			if not reached:
				bm = Color(0.15, 0.18, 0.26, 0.97)
			elif locked:
				bm = Color(0.5, 0.52, 0.6, 0.92)
			elif cleared:
				bm = Color(0.86, 0.87, 0.92, 1.0)
			_cv.draw_texture_rect(bt, Rect2(bc.x - bw * 0.5, bc.y - bh * 0.5, bw, bh), false, bm)
	# the NUMBER: big on the deck; on a small plate at the front lip when something stands on the deck
	var label := str(s)
	var plate_y := p.y + _under(s) - (15.0 if boss else 9.0)
	var foot_y := p.y + _under(s) + 9.0    # where the stars go
	if boss or current:
		# THE PLATE (menu pass 2026-12-02, DESIGN-BAR rule 7: no flat boxes): quiet depth in three states. The
		# stage to play is lit gold from its top edge (and a touch wider); a cleared boss is calm in its colour;
		# a locked one is a dark shape with a faint edge
		var edge := GOLD if current else ((BOSS_COL if kind == "boss" else MINI_COL) if not locked else Color(1, 1, 1, 0.22))
		var pw2 := 50.0 if current else 38.0
		var phh := 25.0 if current else 21.0
		var pr := Rect2(p.x - pw2 * 0.5, plate_y - phh * 0.5, pw2, phh)
		if current:   # the stage to play: a lit GOLD plate with a dark number, in a breathing gold glow
			Backdrop.soft_glow(_cv, pr.get_center(), 46.0, Color(GOLD, 0.34 + 0.14 * breathe))
			_deep_box(pr, 12, Color(GOLD.darkened(0.08), 0.98), Color.WHITE, Color(1.0, 0.95, 0.75, 0.95), 2.2)
		elif locked:
			_deep_box(pr, 10, Color(NIGHT, 0.8), Color.WHITE, Color(1, 1, 1, 0.08), 0.15)
		else:
			_deep_box(pr, 10, Color(NIGHT, 0.96), edge, Color(edge, 0.6), 0.55)
		_cv.draw_string(_title_font, Vector2(pr.position.x, plate_y + (6.5 if current else 5.5)), label, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, 18 if current else 15,
			(Color(0.2, 0.12, 0.0) if current else Color.WHITE) if not locked else Color(0.75, 0.8, 0.9, 0.32))
		foot_y = plate_y + phh
	elif locked:
		_cv.draw_string(_title_font, Vector2(p.x - pw * 0.5, p.y + 6.5), label, HORIZONTAL_ALIGNMENT_CENTER, pw, 18, Color(0.72, 0.78, 0.9, 0.3))
	else:
		# a CLEARED stage: its number on a calm dark chip edged in the cleared colour (quiet depth, nothing shouting)
		var cr := Rect2(p.x - 22.0, p.y - 12.5, 44.0, 27.0)
		_deep_box(cr, 13, Color(NIGHT, 0.82), col, Color(col, 0.45), 0.6)
		_cv.draw_string_outline(_title_font, Vector2(p.x - pw * 0.5, p.y + 8.0), label, HORIZONTAL_ALIGNMENT_CENTER, pw, 23, 5, Color(0.02, 0.035, 0.08, 0.92))
		_cv.draw_string(_title_font, Vector2(p.x - pw * 0.5, p.y + 8.0), label, HORIZONTAL_ALIGNMENT_CENTER, pw, 23, Color.WHITE)
	if locked:
		var pl: Texture2D = _tex.get("padlock")
		if pl != null:
			var lc := p + Vector2(pw * 0.36, -ph * 0.26)
			_cv.draw_circle(lc, 10.0, Color(NIGHT, 0.9))
			_cv.draw_texture_rect(pl, Rect2(lc.x - 5.5, lc.y - 7.5, 11.0, 15.0), false, Color(1, 1, 1, 0.6))
		return
	if not cleared:
		return
	# CLEARED: its stars in gold (the ones still to earn dim). Elite has no stars: a tick
	if elite:
		_tick(p + Vector2(pw * 0.4, -ph * 0.3), 9.0)
		return
	var n := _stars_of(s)
	for k in 3:
		_star(Vector2(p.x + (k - 1) * 18.0, foot_y + (2.5 if k == 1 else 0.0)), 7.6, k < n)
	# the stage's BOUNTY, a medal at the deck's shoulder. Still to win: a gold-rimmed medal with a gold star in a soft
	# gold light (bigger and clearer since Rudy's phone notes 7 Dec, Modes 9); won: a small gold disc with a tick
	if s >= Bounties.BOUNTY_FROM:
		var mc := p + Vector2(pw * 0.42, -ph * 0.32)
		if _bounty_won.has(s):
			_cv.draw_circle(mc, 9.0, Color(NIGHT, 0.95))
			_cv.draw_circle(mc, 7.5, Color(GOLD, 0.75))
			var tk: Texture2D = _tex.get("tick")
			if tk != null:
				_cv.draw_texture_rect(tk, Rect2(mc - Vector2(6, 6), Vector2(12, 12)), false, Color(0.2, 0.13, 0.0))
		else:
			Backdrop.soft_glow(_cv, mc, 22.0, Color(GOLD, 0.22))
			_cv.draw_circle(mc, 12.0, Color(NIGHT, 0.97))
			_cv.draw_arc(mc, 11.0, 0.0, TAU, 32, GOLD, 2.2, true)
			_star(mc + Vector2(0.0, 0.6), 6.4, true)

func _star(c: Vector2, rad: float, on: bool) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (rad if i % 2 == 0 else rad * 0.47))
	var edge := pts.duplicate()
	edge.append(pts[0])
	if on:
		_cv.draw_colored_polygon(pts, GOLD)
		_cv.draw_polyline(edge, Color(0.36, 0.2, 0.0, 0.95), 1.3, true)
	else:
		_cv.draw_colored_polygon(pts, Color(0.05, 0.07, 0.14, 0.92))
		_cv.draw_polyline(edge, Color(1, 1, 1, 0.3), 1.1, true)

# Luna's tick, green on a dark disc
func _tick(c: Vector2, r: float) -> void:
	_cv.draw_circle(c, r, Color(NIGHT, 0.96))
	var tk: Texture2D = _tex.get("tick")
	if tk != null:
		_cv.draw_texture_rect(tk, Rect2(c - Vector2(r, r) * 1.02, Vector2(r, r) * 2.04), false, GREEN)
	else:
		_cv.draw_polyline(PackedVector2Array([c + Vector2(-3.4, 0.2), c + Vector2(-0.9, 2.8), c + Vector2(3.6, -2.6)]), GREEN, 2.0, true)

# a picture cut to a circle: the widest square from the TOP of the picture (head and shoulders)
func _round_face(tex: Texture2D, c: Vector2, r: float, mod: Color) -> void:
	var ts: Vector2 = tex.get_size()
	var side: float = minf(ts.x, ts.y)
	var sq := Rect2((ts.x - side) * 0.5, 0.0, side, side)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 32:
		var a := TAU * float(i) / 32.0
		var dv := Vector2(cos(a), sin(a))
		pts.append(c + dv * r)
		uvs.append((sq.position + (dv * 0.5 + Vector2(0.5, 0.5)) * sq.size) / ts)
		cols.append(mod)
	_cv.draw_polygon(pts, cols, uvs, tex)

# the planet's few words (StageData.AREA_TAGS)
func _tag(a: int) -> String:
	return String(StageData.AREA_TAGS[a]) if a < StageData.AREA_TAGS.size() else ""

# the window on a planet's painting: Luna's horizon of it (skies/<p>_planet.webp, wide, the planet's curve near its
# top) cut to a circle round the curve, so the round window shows the rim of the world and its ground under it
const PLANET_CROP := Vector3(0.5, 0.58, 0.36)   # the crop's middle (x, y share of the picture) and its side (share of the width)
func _planet_disc(tex: Texture2D, c: Vector2, r: float, mod: Color) -> void:
	var ts: Vector2 = tex.get_size()
	var side: float = ts.x * PLANET_CROP.z
	var mid := Vector2(ts.x * PLANET_CROP.x, ts.y * PLANET_CROP.y)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 40:
		var an := TAU * float(i) / 40.0
		var dv := Vector2(cos(an), sin(an))
		pts.append(c + dv * r)
		uvs.append((mid + dv * side * 0.5) / ts)
		cols.append(mod)
	_cv.draw_polygon(pts, cols, uvs, tex)

# a STORY NOTE beside its platform: the commander calling. Unread = a gold ring that breathes and a
# gold "!"; read = quiet
func _draw_note(n: Dictionary) -> void:
	var c: Vector2 = n.pos
	var fresh: bool = n.fresh
	var r := 19.0
	if fresh:
		var pulse := 0.5 + 0.5 * sin(t * 3.0)
		Backdrop.soft_glow(_cv, c, r * 2.0, Color(GOLD, 0.18 + 0.14 * pulse))
		_cv.draw_arc(c, r + 4.0 + 2.5 * pulse, 0.0, TAU, 36, Color(GOLD, 0.7 - 0.4 * pulse), 1.5, true)
	_cv.draw_circle(c, r + 1.5, Color(NIGHT, 0.96))
	var tex: Texture2D = n.tex
	if tex != null:
		_round_face(tex, c, r - 1.0, Color.WHITE if fresh else Color(0.6, 0.64, 0.74))
	_cv.draw_arc(c, r, 0.0, TAU, 36, GOLD if fresh else Color(1, 1, 1, 0.4), 2.0 if fresh else 1.4, true)
	if fresh:
		var bc := c + Vector2(r * 0.78, -r * 0.78)
		_cv.draw_circle(bc, 8.0, Color(NIGHT, 0.96))
		_cv.draw_circle(bc, 6.6, GOLD)
		_cv.draw_string(_title_font, bc + Vector2(-8.0, 4.4), "!", HORIZONTAL_ALIGNMENT_CENTER, 16.0, 12, UIKit.GOLD_INK)

# A PLANET'S BOX, at its start (rebuilt from Rudy's phone notes 7 Dec, Modes 10: "a simpler box: what the planet is,
# what unlocks it, its enemies"; no weakness line any more, Home says it): the planet's own picture in a round window, its
# number, its name big and a few words on what it is; its enemies' faces (the boss last, edged red); its stars as a
# bar with the three star-chest pods standing on it (a ready pod breathes in a gold light: tap it). A tap anywhere
# else on the box opens the planet's sheet (_open_planet).
func _draw_banner(a: int) -> void:
	var r := _banner_rect(a)
	var reached := StageData.area_index(unlocked) >= a or _all_done
	var col := _area_col(a)
	var al := 1.0 if reached else 0.6
	# the planet's card: quiet depth lit in the planet's colour from its top edge (rule 7), calmer when not reached
	_deep_box(r, 20, Color(0.035, 0.06, 0.12, 0.9 if reached else 0.72), col, Color(col, 0.5 * al), 0.7 if reached else 0.3)
	var x := r.position.x + 16.0
	var y := r.position.y
	# the planet's picture: a round window on Luna's painting of it (a dark, cool copy when not reached)
	var pc := Vector2(x + BOX_PIC_R, y + 14.0 + BOX_PIC_R)
	Backdrop.soft_glow(_cv, pc, BOX_PIC_R * 1.45, Color(col, 0.16 * al))
	_cv.draw_circle(pc, BOX_PIC_R + 1.5, Color(0.01, 0.02, 0.05, 0.98))
	var ptx: Texture2D = _tex.get("planet_%d" % a)
	if ptx != null:
		_planet_disc(ptx, pc, BOX_PIC_R, Color.WHITE if reached else Color(0.3, 0.33, 0.42))
	_cv.draw_arc(pc, BOX_PIC_R, 0.0, TAU, 48, Color(col, 0.85 * al), 1.6, true)
	# the words: PLANET n, the name, what it is
	var tx := r.position.x + BOX_TEXT_X
	var tw := r.end.x - 14.0 - tx
	var head := "PLANET %d" % (a + 1)
	_cv.draw_string(_font, Vector2(tx, y + 26.0), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(col, al))
	if _heat_on(a):   # HEAT: the planet's dial once all its stages are cleared (tap it: _open_heat)
		_draw_heat_chip(a)
	_cv.draw_string(_title_font, Vector2(tx, y + 54.0), String(StageData.AREAS[a].name).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, tw, 24, Color(1, 1, 1, al))
	_cv.draw_string(_font, Vector2(tx, y + 75.0), _tag(a), HORIZONTAL_ALIGNMENT_LEFT, tw, 13, Color(MUTED, al))
	# who lives here: the family's five faces, the boss last (dark shapes on a planet not reached yet)
	var fam := _family(a)
	var fr := BOX_FACE * 0.5
	for i in fam.size():
		var c := Vector2(tx + fr + i * BOX_FACE_GAP, y + BOX_FACE_Y)
		var is_boss: bool = i == fam.size() - 1
		_cv.draw_circle(c, fr, Color(0.015, 0.03, 0.065, 0.95))
		_cv.draw_arc(c, fr, 0.0, TAU, 32, Color(BOSS_COL, 0.9 * al) if is_boss else Color(1, 1, 1, 0.16), 1.8 if is_boss else 1.0, true)
		var ft: Texture2D = _tex.get("foe_" + String(fam[i]))
		if ft != null:
			var fs: Vector2 = ft.get_size()
			var k: float = (BOX_FACE - 9.0) / maxf(fs.x, fs.y)
			_cv.draw_texture_rect(ft, Rect2(c - fs * k * 0.5, fs * k), false, Color.WHITE if reached else Color(0.16, 0.2, 0.28))
	# the foot of the card
	var bar := _bar(a)
	if not reached:   # locked: a padlock and the one condition
		var pl: Texture2D = _tex.get("padlock")
		if pl != null:
			_cv.draw_texture_rect(pl, Rect2(x, bar.position.y - 10.0, 14.0, 19.0), false, Color(1, 1, 1, 0.6))
		_cv.draw_string(_font, Vector2(x + 24.0, bar.position.y + 5.0), "Beat the %s" % String(StageData.AREAS[a - 1].boss), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(MUTED, 0.95))
		return
	if elite:   # Elite has no stars: how far up this planet you are
		var done := clampi(_cleared - a * 10, 0, 10)
		_cv.draw_string(_title_font, Vector2(x, bar.position.y + 9.0), "%d / 10" % done, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ELITE)
		_bar_fill(bar, float(done) / 10.0, ELITE)
		return
	var have := int(_pstars[a]) if a < _pstars.size() else 0
	_star(Vector2(x + 8.0, bar.position.y + 3.0), 9.0, true)
	_cv.draw_string(_title_font, Vector2(x + 22.0, bar.position.y + 9.0), "%d/30" % have, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	_bar_fill(bar, float(have) / 30.0, GOLD)
	var taken := int(_taken[a]) if a < _taken.size() else 0
	var earned := int(_earned[a]) if a < _earned.size() else 0
	for k in 3:
		var c := _pod_pos(a, k)
		var key := String(POD_KEYS[k])
		_cv.draw_string(_font, Vector2(c.x - 20.0, bar.end.y + 15.0), str(Campaign.STAR_MARKS[k]), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 13, Color(MUTED, 0.95))
		var sz := 32.0 + 3.0 * k
		if k < taken:   # opened
			var ot: Texture2D = _tex.get("pod_open_" + key)
			if ot != null:
				_cv.draw_texture_rect(ot, Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), false, Color(0.55, 0.58, 0.66, 0.9))
			_tick(c + Vector2(sz * 0.36, -sz * 0.3), 6.5)
		elif k < earned:   # READY: bigger, in a gold light that breathes, rising and settling
			var pulse := 0.5 + 0.5 * sin(t * 3.0 + k)
			# (a dark socket inside its ring: the bar stops at the ring instead of running through it, overnight UI
			# review 2026-12-05)
			_cv.draw_circle(c, sz * 0.72 + 2.0 * pulse, Color(0.03, 0.05, 0.1))
			Backdrop.soft_glow(_cv, c, sz * 1.0, Color(GOLD, 0.3 + 0.2 * pulse))
			_cv.draw_arc(c, sz * 0.72 + 2.0 * pulse, 0.0, TAU, 32, Color(GOLD, 0.85 - 0.4 * pulse), 1.6, true)
			var pt: Texture2D = _tex.get("pod_" + key)
			if pt != null:
				var big := sz * 1.18
				_cv.draw_texture_rect(pt, Rect2(c.x - big * 0.5, c.y - big * 0.5 - 2.0 * pulse, big, big), false)
		else:   # still to earn
			var pt2: Texture2D = _tex.get("pod_" + key)
			if pt2 != null:
				_cv.draw_texture_rect(pt2, Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), false, Color(0.62, 0.65, 0.74, 1.0))

# A BOX WITH QUIET DEPTH, drawn on the trail (the trail is one canvas, so the kit's surface shader cannot be
# put on each plate; this is the same recipe by hand): a soft shadow under it, the body, a light in `accent`
# that fades down from the top edge (stacked thin washes), the edge, and a lit line along the top.
# `lit` 0..1 = how much light (the stage to play 1, cleared calm, locked faint).
func _deep_box(r: Rect2, rad: int, base: Color, accent: Color, edge: Color, lit: float) -> void:
	var sb := _deep_sb
	sb.set_corner_radius_all(rad)
	sb.draw_center = true
	sb.set_border_width_all(0)
	sb.bg_color = base
	sb.shadow_color = Color(0, 0, 0, 0.42 * base.a)
	sb.shadow_size = 7 if r.size.y < 40.0 else 14
	sb.shadow_offset = Vector2(0, 3)
	_cv.draw_style_box(sb, r)
	sb.shadow_size = 0
	sb.shadow_offset = Vector2.ZERO
	var steps := 3 if _lite else 6
	for i in steps:   # the light, strongest at the top edge
		var h := r.size.y * (1.0 - float(i) / float(steps))
		if h < rad + 2.0:
			break
		var low := clampi(int(h) - rad, 0, rad)   # (a short wash keeps the card's top corners)
		sb.corner_radius_bottom_left = low
		sb.corner_radius_bottom_right = low
		sb.bg_color = Color(accent, 0.032 * lit * (6.0 / steps))
		_cv.draw_style_box(sb, Rect2(r.position, Vector2(r.size.x, h)))
	sb.set_corner_radius_all(rad)
	sb.draw_center = false
	sb.set_border_width_all(1)
	sb.border_color = edge
	_cv.draw_style_box(sb, r)
	if lit > 0.05:   # the lit top edge
		var y := r.position.y + 1.0
		var inset := float(rad) * 0.8
		_cv.draw_line(Vector2(r.position.x + inset, y), Vector2(r.end.x - inset, y), Color(accent.lightened(0.5), 0.45 * lit), 1.2, true)

func _bar_fill(bar: Rect2, share: float, col: Color) -> void:
	_cv.draw_rect(bar, Color(1, 1, 1, 0.1))
	if share > 0.0:
		_cv.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(share, 0.0, 1.0), bar.size.y)), col)


# THE PLAY CHIP over the next stage, rising and settling: over its deck, over the boss's head on a boss stage (the hero
# no longer stands there: Rudy's phone notes 7 Dec, Modes 8)
func _draw_over() -> void:
	if _scroll == null or _all_done:
		return
	var c := _play_at() + Vector2(0.0, -sin(t * 3.0) * 2.5)
	var w := 60.0
	var r := Rect2(c.x - w * 0.5, c.y - 11.0, w, 22.0)
	_over.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 10), c + Vector2(6, 10), c + Vector2(0, 17)]), GOLD)
	_over.draw_style_box(_play_sb, r)
	_over.draw_colored_polygon(PackedVector2Array([c + Vector2(-21, -5), c + Vector2(-21, 5), c + Vector2(-13, 0)]), UIKit.GOLD_INK)
	_over.draw_string(_title_font, Vector2(r.position.x + 10.0, c.y + 5.0), "PLAY", HORIZONTAL_ALIGNMENT_CENTER, w - 12.0, 13, UIKit.GOLD_INK)

# the slim header under the top bar: the planet you are scrolling through (no weakness icon since 7 Dec)
func _draw_sticky() -> void:
	var a := maxi(_cur_area, 0)
	var w := _sticky.size.x
	var col := _area_col(a)
	_sticky.draw_rect(Rect2(0, 0, w, STICKY_H), Color(0.027, 0.047, 0.094, 0.94))
	_sticky.draw_rect(Rect2(0, STICKY_H - 1.5, w, 1.5), Color(col, 0.6))
	var name := "%d  ·  %s" % [a + 1, String(StageData.AREAS[a].name).to_upper()]
	_sticky.draw_string(_title_font, Vector2(SIDE, 19.0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	if elite:
		_sticky.draw_string(_title_font, Vector2(w - SIDE - 120.0, 19.0), "%d / 10" % clampi(_cleared - a * 10, 0, 10), HORIZONTAL_ALIGNMENT_RIGHT, 120.0, 13, ELITE)
	elif StageData.area_index(unlocked) >= a:
		_sticky.draw_string(_title_font, Vector2(w - SIDE - 120.0, 19.0), "★ %d / 30" % (int(_pstars[a]) if a < _pstars.size() else 0), HORIZONTAL_ALIGNMENT_RIGHT, 120.0, 13, GOLD)
	else:
		var pl: Texture2D = _tex.get("padlock")
		if pl != null:
			_sticky.draw_texture_rect(pl, Rect2(w - SIDE - 11.0, 6.0, 11.0, 15.0), false, Color(1, 1, 1, 0.6))

# ------------------------------------------------------------------ input and UI

# a tap on the trail (a finger that travelled is a scroll, not a tap): a ready chest, a note, then a stage
func _on_trail_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton) or ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if ev.pressed:
		_press_pos = ev.global_position
		return
	if ev.global_position.distance_to(_press_pos) >= Gesture.SLOP or _scroll.is_catching():   # (a scroll or a caught glide is not a tap)
		return
	_tap_at(ev.position)

func _tap_at(at: Vector2) -> void:
	for ha in StageData.AREAS.size():   # HEAT: the chip on a cleared planet's banner
		if _heat_on(ha) and _heat_chip_rect(ha).grow(8.0).has_point(at):
			Sfx.play("tap")
			_open_heat(ha)
			return
	for pd in _pods:
		if at.distance_to(pd.pos) < 28.0:
			_claim_chest(int(pd.a))
			return
	for n in _notes:
		if at.distance_to(n.pos) < 26.0:
			_open_note(int(n.a), int(n.i))
			return
	var s := _stage_at(at)
	if s > 0:
		_tap_stage(s)
		return
	for ba in StageData.AREAS.size():   # the rest of a planet's box: its sheet
		if _banner_rect(ba).has_point(at):
			Sfx.play("tap")
			_open_planet(ba)
			return

# the stage whose platform (and what stands on it) is under a point of the trail, 0 = none
func _stage_at(at: Vector2) -> int:
	var best := 0
	var best_d := 1e9
	for s in range(1, StageData.MAX_STAGE + 1):
		var p := _node_pos(s)
		if absf(at.y - p.y) > 150.0:
			continue
		var kind := StageData.boss_kind(s)
		var up := 34.0 if kind == "" else (_boss_size(s).y + 12.0)
		if s == unlocked:
			up = maxf(up, p.y - _play_at().y + 14.0)   # its PLAY chip counts too
		if absf(at.x - p.x) < _pw(s) * 0.5 + 6.0 and at.y > p.y - up and at.y < p.y + _under(s) + 24.0:
			var dd := at.distance_to(p)
			if dd < best_d:
				best_d = dd
				best = s
	return best

# the platform dips under the finger, then its sheet slides up
func _tap_stage(s: int) -> void:
	_dip_s = s
	_dip_t = t
	_busy_until = t + 0.3
	Sfx.play("tap")
	await get_tree().create_timer(0.11).timeout
	if is_inside_tree() and not _card_open():
		_open_card(s)

func _build_top(elite_open: bool) -> void:
	var bar := ColorRect.new()
	bar.color = Color(0.027, 0.047, 0.094, 0.96)
	bar.position = Vector2.ZERO
	bar.size = Vector2(4000, _top_h)
	add_child(bar)
	var back := UIKit.ghost_button("Back", 13)   # the same Back as every other page
	back.position = Vector2(12, 10.0 + _safe_t)
	back.size = UIKit.BACK_SIZE
	back.pressed.connect(_go_home)
	add_child(back)
	# the page title on the left after Back, as on every other page (overnight UI review 2026-12-05: it was centred)
	var title := UIKit.screen_title("Campaign")
	title.name = "PageTitle"
	title.position = Vector2(back.position.x + UIKit.BACK_SIZE.x + 10.0, back.position.y)
	title.size = Vector2(220.0, UIKit.BACK_SIZE.y)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)
	var st := UIKit.label("★ %d / %d" % [Campaign.total_stars(_d), StageData.MAX_STAGE * 3], 13, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	st.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	st.offset_left = -120.0
	st.offset_right = -SIDE
	st.offset_top = 23.0 + _safe_t
	add_child(st)
	if elite_open:
		# Standard | Elite: the same trail, two ladders
		var tabs := UIKit.sub_tabs(["Standard", "Elite"], 1 if elite else 0, func(i: int):
			if (i == 1) != elite:
				get_tree().root.set_meta("campaign_elite", i == 1)
				get_tree().reload_current_scene())
		# (review 2026-12-04: no swipe here. The row sits over the trail, not above a body of its own, and a pick
		# reloads the whole map: a sideways drag on the trail would slide the sticky header and reload the scene.)
		(tabs as TabStrip).swipe = false
		tabs.set_anchors_preset(Control.PRESET_TOP_WIDE)
		tabs.offset_left = SIDE
		tabs.offset_right = -SIDE
		tabs.offset_top = 62.0 + _safe_t
		tabs.offset_bottom = 98.0 + _safe_t
		add_child(tabs)

# the shared bottom sheet: returns its VBox (tap outside closes it)
func _sheet() -> VBoxContainer:
	# (2026-12-02, menu pass) the HOUSE sheet, as every other pop-up: UIKit.sheet_frame (the lit surface, the
	# handle, the blurred dim with its own screen copy; the phone's Back closes it through its dim)
	_close_card()
	var r := UIKit.sheet_frame(self)
	_card_layer = r.layer
	return r.body

# one round enemy face for the stage sheet (as Home's "This stage" row): a gold edge on a boss; an
# enemy never met, or anything on a locked stage, is a dark shape with a question mark
func _face(e: Dictionary, px: float, seen: bool) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(px, px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.04, 0.08, 0.92), UIKit.GOLD if e.boss else Color(1, 1, 1, 0.12), px * 0.5, 2 if e.boss else 1))
	var tr := TextureRect.new()
	tr.texture = StageIntel.tex(String(e.id))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset := px * 0.14
	tr.offset_left = inset
	tr.offset_top = inset
	tr.offset_right = -inset
	tr.offset_bottom = -inset
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	if not seen:
		tr.modulate = Color(0.16, 0.2, 0.28, 1.0)
		var q := UIKit.title("?", int(px * 0.5), Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.set_anchors_preset(Control.PRESET_FULL_RECT)
		p.add_child(q)
	return p

# what clearing stage s opens, "" when nothing (Goals names the next stage that opens something)
func _opens(s: int) -> String:
	var g := Goals.stage_goal(s)
	if g.is_empty() or int(g.get("stage", 0)) != s:
		return ""
	var txt := String(g.get("text", ""))
	var k := txt.find(": ")
	return txt.substr(k + 2) if k >= 0 else txt

# THE STAGE SHEET: who waits there, its three star goals, what a first clear pays, and one gold PLAY
func _open_card(s: int) -> void:
	var v := _sheet()
	var kind := StageData.boss_kind(s)
	var a := StageData.area_index(s)
	var locked := s > unlocked
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	head.add_child(UIKit.label("%s%s" % [String(StageData.area(s).name), "  ·  Elite" if elite else ""], 12, ELITE if elite else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title("%d  %s" % [s, StageData.stage_name(s)], 22, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	# the enemies of the stage as faces
	var seen: Array = Array(_d.get("seen_enemies", []))
	var faces := HBoxContainer.new()
	faces.alignment = BoxContainer.ALIGNMENT_CENTER
	faces.add_theme_constant_override("separation", 8)
	for e in StageIntel.short(s, 6):
		faces.add_child(_face(e, 46.0, (DevTools.on or seen.has(e.id)) and not locked))
	v.add_child(faces)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 8)
	chips.add_child(UIKit.chip("%d waves" % StageData.wave_count(s), CYAN))
	if kind == "boss":
		chips.add_child(UIKit.chip("Boss", BOSS_COL))
	elif kind == "mini":
		chips.add_child(UIKit.chip("Mini-boss", MINI_COL))
	v.add_child(chips)   # (no weakness chip since Rudy's phone notes 7 Dec, Modes 10: Home says the element)
	if locked:
		var lk := UIKit.iconed(_tex.get("padlock"), "Clear %sstage %d first" % ["Elite " if elite else "", s - 1], 13, UIKit.SOFT, 14.0)
		lk.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(lk)
		return
	if not elite:
		# the three stars as goals, lit when earned
		var n := _stars_of(s)
		var gp := PanelContainer.new()
		var gs := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.0), 16)
		gs.content_margin_left = 14
		gs.content_margin_right = 14
		gs.content_margin_top = 8
		gs.content_margin_bottom = 8
		gp.add_theme_stylebox_override("panel", gs)
		var gv := VBoxContainer.new()
		gv.add_theme_constant_override("separation", 3)
		gp.add_child(gv)
		for k in 3:
			var got := k < n
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 9)
			row.add_child(UIKit.label("★", 17, GOLD if got else Color(1, 1, 1, 0.22)))
			var gl := UIKit.label(Promotion.untouched_text() if k == 2 else String(GOALS[k]), 13, UIKit.TEXT if got else UIKit.SOFT)
			gl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(gl)
			if got:
				row.add_child(UIKit.label("✓", 15, GREEN))
			gv.add_child(row)
		v.add_child(gp)
		# a first clear pays once: pilot XP, and whatever the stage opens
		if s == unlocked and s > _cleared and not DevTools.on:
			var rw := HBoxContainer.new()
			rw.alignment = BoxContainer.ALIGNMENT_CENTER
			rw.add_theme_constant_override("separation", 8)
			rw.add_child(UIKit.label("First clear", 12, UIKit.SOFT))
			var xp := PanelContainer.new()
			xp.add_theme_stylebox_override("panel", UIKit.pill(Color(CYAN, 0.16), 11, Vector2(9, 3)))
			xp.add_child(UIKit.iconed(UIKit.ic("q_xp", "st_xp"), "+%d XP" % Turrets.first_clear_bonus(s), 12, UIKit.TEXT, 15.0))
			rw.add_child(xp)
			var op := _opens(s)
			if op != "" and op.length() <= 26:
				var oc := PanelContainer.new()
				oc.add_theme_stylebox_override("panel", UIKit.pill(Color(GOLD, 0.16), 11, Vector2(9, 3)))
				oc.add_child(UIKit.iconed(_tex.get("padlock"), op.left(1).to_upper() + op.substr(1), 12, GOLD, 12.0))
				rw.add_child(oc)
			v.add_child(rw)
	if _heat_on(a):   # HEAT: the planet's dial, right above PLAY (the whole planet plays at it)
		v.add_child(_heat_stepper(a, true, func(): pass))
	var cost := 0 if DevTools.on else Energy.cost(elite, s)
	var play := UIKit.gold_button("PLAY" if cost <= 0 else "PLAY   ·   %d %s" % [cost, Energy.WORD.to_lower()], 18)
	play.custom_minimum_size = Vector2(0, 52)
	play.pressed.connect(func():
		_select(s)
		if Energy.try_play(self, elite, s):   # a stage costs power tokens (stages 1-5 free)
			_leave("res://battle.tscn"))
	v.add_child(play)
	if not elite and Bounties.open(Progress.read(), s):   # the bounty right under PLAY, not last under two buttons (phone notes 7 Dec, Modes 9)
		v.add_child(_bounty_row(s))
	var sel := UIKit.ghost_button("Set as my stage on Home", 13)
	sel.custom_minimum_size = Vector2(0, 40)
	sel.pressed.connect(func():
		_select(s)
		_leave("res://hub.tscn"))
	v.add_child(sel)

# the stage's bounty (Bounties): its restriction, what it pays once, and the button that starts it
func _bounty_row(s: int) -> PanelContainer:
	var won := Bounties.done(Progress.read(), s)
	var p := PanelContainer.new()
	var ps := UIKit.box(UIKit.CARD_HI, Color(GOLD, 0.0 if won else 0.35), 16)
	ps.content_margin_left = 12
	ps.content_margin_right = 12
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", ps)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var pic := TextureRect.new()
	pic.texture = Bounties.icon_of(s)
	pic.custom_minimum_size = Vector2(34, 34)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.modulate.a = 0.5 if won else 1.0
	h.add_child(pic)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(col)
	col.add_child(UIKit.label("Bounty  ·  %s" % Bounties.name_of(s), 13, UIKit.SOFT if won else GOLD))
	var line := UIKit.label(Bounties.text_of(s), 12, UIKit.SOFT if won else UIKit.TEXT)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(line)
	var rew := HBoxContainer.new()
	rew.add_theme_constant_override("separation", 9)
	rew.modulate.a = 0.45 if won else 1.0
	var r := Bounties.reward(s)
	for k in r:
		var tex: Texture2D = UIKit.ic("ic_crystal", "ui_crystal") if String(k) == "crystals" else Materials.icon(String(k))
		rew.add_child(UIKit.iconed(tex, str(int(r[k])), 12, UIKit.TEXT, 16.0))
	col.add_child(rew)
	if won:
		var ok := UIKit.label("✓  Done", 13, Color(0.45, 0.92, 0.6))
		ok.custom_minimum_size = Vector2(92, 0)
		ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ok.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ok)
		return p
	var go := UIKit.teal_button("BOUNTY", 14)
	go.custom_minimum_size = Vector2(92, 42)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		if not Energy.try_play(self, false, s):   # it costs the stage's power tokens, like any fight
			return
		var d := Progress.read()   # the ask is written only once the power is paid
		if Bounties.start(d, s):
			Progress.write(d)
			_leave("res://battle.tscn"))
	h.add_child(go)
	return p

# a story note: the commander, a title, a few lines. Reading it marks it read.
func _open_note(a: int, i: int) -> void:
	var note: Dictionary = Campaign.STORY[a][i]
	var d := Progress.read()
	if not Campaign.note_read(d, a, i):
		Campaign.mark_read(d, a, i)
		Progress.write(d)
	var v := _sheet()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var who := "res://ui/commander_%s.png" % ("urgent" if int(note.at) == 5 else "calm")
	if int(note.at) == 10 and ResourceLoader.exists("res://ui/commander_helmet_calm.png"):   # the note before the planet s boss: helmet on
		who = "res://ui/commander_helmet_calm.png"
	if ResourceLoader.exists(who):
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", UIKit.box(UIKit.CARD_HI, Color(CYAN, 0.5), 16, 1))
		frame.custom_minimum_size = Vector2(84, 84)
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var tr := TextureRect.new()
		tr.texture = load(who)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.add_child(tr)
		row.add_child(frame)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 4)
	tv.add_child(UIKit.label("Commander  ·  %s" % String(StageData.AREAS[a].name), 11, CYAN))
	tv.add_child(UIKit.title(String(note.title), 19, UIKit.TEXT))
	var body := UIKit.label(String(note.text), 13, Color(0.87, 0.9, 0.97))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(body)
	row.add_child(tv)
	v.add_child(row)
	var go := UIKit.gold_button("GOT IT", 17)
	go.custom_minimum_size = Vector2(0, 50)
	go.pressed.connect(_close_card)
	v.add_child(go)
	_refresh_marks()

# THE PLANET SHEET (Rudy's phone notes 7 Dec, Modes 10: a tap on a planet's box): its picture, its name and few words,
# its brief, its enemies with their names, its two bosses, what opens it, and its three star chests. No button: it is a
# page to read (the box's chests and stages are where you act).
func _open_planet(a: int) -> void:
	var v := _sheet()
	_preload_area(a)
	var reached := StageData.area_index(unlocked) >= a or _all_done
	var col := _area_col(a)
	# the picture: a wide strip of Luna's painting, the world's curve and its ground, in a frame lit in its colour
	var pt: Texture2D = _tex.get("planet_%d" % a)
	if pt != null:
		var frame := PanelContainer.new()
		frame.name = "PlanetPicture"
		var fs := UIKit.box(Color(0.01, 0.02, 0.05), Color(col, 0.55), 16, 1)
		fs.set_content_margin_all(0)
		frame.add_theme_stylebox_override("panel", fs)
		frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		frame.custom_minimum_size = Vector2(0, 118)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var at := AtlasTexture.new()
		at.atlas = pt
		var ts: Vector2 = pt.get_size()
		at.region = Rect2(ts.x * 0.04, ts.y * 0.3, ts.x * 0.92, ts.y * 0.46)
		var pic := TextureRect.new()
		pic.texture = at
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(pic)
		if reached:
			v.add_child(frame)
		else:   # a planet not reached: a dark, cool veil laid over the framed picture (review 7 Dec: a modulate on the
			# picture, or a veil inside the clipping frame, is lost on this renderer: the locked planet showed in full colour)
			var stack := PanelContainer.new()
			stack.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
			stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stack.add_child(frame)
			var veil := Panel.new()
			veil.name = "LockedVeil"
			veil.add_theme_stylebox_override("panel", UIKit.box(Color(0.02, 0.035, 0.08, 0.78), Color(col, 0.3), 16, 1))
			veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stack.add_child(veil)
			v.add_child(stack)
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 1)
	head.add_child(UIKit.label("PLANET %d" % (a + 1), 12, col, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title(String(StageData.AREAS[a].name).to_upper(), 24, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.label(_tag(a), 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	var brief := UIKit.label(String(StageData.AREAS[a].brief), 13, Color(0.87, 0.9, 0.97), HORIZONTAL_ALIGNMENT_CENTER)
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(brief)
	# who lives here: the four kinds, then the two bosses, each face with its name (dark shapes when not reached)
	var fam := _family(a)
	var kinds := fam.slice(0, fam.size() - 1)
	var bosses := [StageData.boss_id(a * 10 + 1, true), StageData.boss_id(a * 10 + 1, false)]
	v.add_child(_planet_faces("Enemies", kinds, false, reached))
	v.add_child(_planet_faces("Bosses", bosses, true, reached))
	# what opens it (a planet not reached yet), else its stages
	var lk := UIKit.iconed(_tex.get("padlock") if not reached else null,
		("Beat the %s" % String(StageData.AREAS[a - 1].boss)) if not reached else ("Stages %d - %d" % [a * 10 + 1, a * 10 + 10]), 13, UIKit.SOFT, 14.0)
	lk.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(lk)
	if not elite:
		v.add_child(_planet_chests(a))

# a titled row of round faces with their names under them (the planet sheet)
func _planet_faces(title: String, ids: Array, boss: bool, seen: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.add_child(UIKit.title(title, 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	for id in ids:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 3)
		cell.custom_minimum_size = Vector2(86, 0)
		var fc := CenterContainer.new()
		fc.add_child(_face({"id": String(id), "boss": boss}, 56.0 if boss else 50.0, seen))
		cell.add_child(fc)
		var nm := UIKit.label(StageIntel.name_of(String(id)) if seen else "?", 12, UIKit.TEXT if seen else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_child(nm)
		row.add_child(cell)
	box.add_child(row)
	return box

# the planet's three star chests: Luna's pod at its tier, its star mark, and its state (opened, ready, still to earn)
func _planet_chests(a: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "StarChests"
	box.add_theme_constant_override("separation", 6)
	box.add_child(UIKit.title("Star chests", 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	var taken := Campaign.chests_taken(_d, a)
	var earned := Campaign.chests_earned(_d, a)
	for k in 3:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		var pod := TextureRect.new()
		pod.texture = _tex.get(("pod_open_" if k < taken else "pod_") + String(POD_KEYS[k]))
		pod.custom_minimum_size = Vector2(56, 56)
		pod.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pod.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if k < taken:
			pod.modulate = Color(0.6, 0.63, 0.7)
		cell.add_child(pod)
		cell.add_child(UIKit.label("★ %d" % int(Campaign.STAR_MARKS[k]), 13, GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		var state := "Opened" if k < taken else ("Ready" if k < earned else "+%d crystals" % int(Campaign.chest_reward(a, k).get("crystals", 0)))
		cell.add_child(UIKit.label(state, 12, GREEN if k < taken else (GOLD if k < earned else UIKit.SOFT), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(cell)
	box.add_child(row)
	return box

# THE REPLAY BUTTON (phone notes 7 Dec, Modes 7): the commander's face in the map's bottom-left corner; a tap opens the
# latest story note again (the story no longer pops up on every visit)
func _build_replay() -> void:
	var b := Button.new()
	b.name = "StoryReplay"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(52, 52)
	b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	b.offset_left = SIDE
	b.offset_right = SIDE + 52.0
	b.offset_top = -52.0 - 28.0   # (clear of the gesture strip)
	b.offset_bottom = -28.0
	for st in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, UIKit.box(Color(UIKit.CARD, 0.92), Color(CYAN, 0.55), 26, 1))
	b.add_theme_stylebox_override("pressed", UIKit.box(UIKit.CARD_HI, Color(CYAN, 0.8), 26, 1))
	b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var face := TextureRect.new()
	face.texture = _tex.get("cmd_calm")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	face.offset_left = 3.0
	face.offset_top = 3.0
	face.offset_right = -3.0
	face.offset_bottom = -3.0
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(face)
	b.pressed.connect(func():
		var ln := Campaign.latest_note(Progress.read())
		if not ln.is_empty():
			Sfx.play("tap")
			_open_note(int(ln[0]), int(ln[1])))
	UIKit.press_fx(b)
	add_child(b)
	# a small replay mark on its corner (drawn: a circle arrow on a dark disc), outside the clipped face
	var mark := Control.new()
	mark.name = "ReplayMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	mark.offset_left = b.offset_right - 16.0
	mark.offset_right = b.offset_right + 4.0
	mark.offset_top = b.offset_top - 4.0
	mark.offset_bottom = b.offset_top + 16.0
	mark.draw.connect(func():
		var c := mark.size * 0.5
		mark.draw_circle(c, 10.0, Color(NIGHT, 0.98))
		mark.draw_circle(c, 8.5, CYAN)
		mark.draw_arc(c, 4.6, -PI * 0.15, PI * 1.45, 18, NIGHT, 1.8, true)
		var tip := c + Vector2(cos(-PI * 0.15), sin(-PI * 0.15)) * 4.6
		mark.draw_colored_polygon(PackedVector2Array([tip + Vector2(-2.6, -2.8), tip + Vector2(2.8, -0.6), tip + Vector2(-0.4, 2.6)]), NIGHT))
	add_child(mark)

# a planet's next star chest: pay it out and show what was in it
func _claim_chest(a: int) -> void:
	var d := Progress.read()
	var k := Campaign.chests_taken(d, a)
	var r := Campaign.claim(d, a)
	if r.is_empty():
		return
	Progress.write(d)
	Sfx.play("claim")
	_refresh_marks()
	# BIG: a star chest opens like every pod (ChestReveal), wearing its own gold star; the first of a
	# planet is the Uncommon pod, the second the Epic, the third the Legendary
	ChestReveal.show(self, String(["u", "e", "l"][clampi(Campaign.chests_taken(d, a) - 1, 0, 2)]), r, Callable(), {"title": "STAR CHEST", "badge": "star", "save": d})
	return
	var v := _sheet()
	v.add_child(UIKit.label("%s  ·  star chest" % String(StageData.AREAS[a].name), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var pod: Texture2D = _tex.get("pod_open_" + String(POD_KEYS[clampi(k, 0, 2)]))
	if pod != null:
		var pic := TextureRect.new()
		pic.texture = pod
		pic.custom_minimum_size = Vector2(0, 84)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pic)
	var body := UIKit.label(Progress.reward_text(r), 15, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(body)
	var nm := Campaign.next_mark(d, a)
	if nm > 0:
		v.add_child(UIKit.label("Next chest at %d stars" % nm, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var go := UIKit.gold_button("GOT IT", 17)
	go.custom_minimum_size = Vector2(0, 50)
	go.pressed.connect(_close_card)
	v.add_child(go)

func _close_card() -> void:
	if _card_open():
		UIKit.close_sheet(_card_layer)
	_card_layer = null

func _card_open() -> bool:
	return _card_layer != null and is_instance_valid(_card_layer) and not _card_layer.is_queued_for_deletion() and not _card_layer.has_meta("closing")

func _select(s: int) -> void:
	selected = s
	var d := Progress.read()
	d["selected_stage"] = s
	d["selected_elite"] = elite
	d["stage_elite" if elite else "stage_std"] = s   # that ladder's own pick on Home (hub.gd _stage_of)
	Promotion.clear_ask(d)   # a Campaign stage chosen on purpose: no mode request left in the save flies instead (night round 2)
	Progress.write(d)

func _go_home() -> void:
	var back := String(get_tree().root.get_meta("campaign_back", "res://hub.tscn"))
	if get_tree().root.has_meta("campaign_back"):
		get_tree().root.remove_meta("campaign_back")
	if back == "res://modes.tscn":   # to Home on the Modes tab, with its bar (Modes alone had none)
		get_tree().root.set_meta("hub_tab", "NavModes")
		back = "res://hub.tscn"
	_leave(back)

func _leave(path: String) -> void:
	if get_tree().root.has_meta("campaign_elite"):   # the next visit starts on Standard unless Modes says Elite
		get_tree().root.remove_meta("campaign_elite")
	if get_tree().root.has_meta("campaign_back"):   # (review 7 Dec: Modes > map > PLAY left it behind, so Home's Map chip
		get_tree().root.remove_meta("campaign_back")   # later sent Back to the Modes tab instead of Home)
	UIKit.go(self, path)

# capture hooks (tools/dev/capture.gd passes strings)
func _dbg_card(s) -> void:
	_open_card(int(s))

func _dbg_note(a, i) -> void:
	_open_note(int(a), int(i))

func _dbg_planet(a) -> void:   # capture hook: planet a's sheet (CAP_CALL="_dbg_planet|2")
	_dbg_stage(int(a) * 10 + 1)
	_open_planet(int(a))

func _dbg_chest(a) -> void:
	_claim_chest(int(a))

func _dbg_stage(s) -> void:   # show stage s (scroll there, no glide)
	_scroll.scroll_to(_scroll_for(int(s)), false)

func _dbg_tap(s) -> void:   # tap stage s as a finger would (the dip, then the sheet)
	_dbg_stage(s)
	_tap_at(_node_pos(int(s)))

func _dbg_heat(a) -> void:   # capture hook: the Heat sheet of planet a (CAP_CALL="_dbg_heat|0")
	_dbg_stage(Heat.boss_stage(int(a)) - 9)
	_open_heat(int(a))

# ==== HEAT (LONGEVITY-MAP.md item 6; the rules in heat.gd) ====
# A planet whose ten stages are all cleared shows a HEAT chip on its banner (the step chosen, then its badges).
# A tap opens the Heat sheet: the step (- n +), what it does (like which stage, its twists, its pay), what its
# first clear pays, the two badges, and one gold PLAY on the planet's boss stage, the stage that clears a step.
# The stage sheet of any stage of that planet carries the same - n + row above its PLAY.
var _heat_sb: StyleBoxFlat = null

func _heat_on(a: int) -> bool:
	return not elite and Heat.cleared(_d, a)

func _heat_text(a: int) -> String:
	var h := Heat.pick(_d, a)
	return ("HEAT %d" % h) if h > 0 else "HEAT"

# the chip right of "PLANET n" on the box's top line
func _heat_chip_rect(a: int) -> Rect2:
	var r := _banner_rect(a)
	var x := r.position.x + BOX_TEXT_X + _font.get_string_size("PLANET %d" % (a + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 12.0
	var w := _title_font.get_string_size(_heat_text(a), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 22.0
	return Rect2(x, r.position.y + 9.0, w, 22.0)

func _draw_heat_chip(a: int) -> void:
	if _heat_sb == null:
		_heat_sb = StyleBoxFlat.new()
		_heat_sb.set_corner_radius_all(11)
		_heat_sb.set_border_width_all(1)
		_heat_sb.anti_aliasing = true
	var rc := _heat_chip_rect(a)
	var on := Heat.pick(_d, a) > 0
	_heat_sb.bg_color = Color(Heat.COL, 0.22 if on else 0.1)
	_heat_sb.border_color = Color(Heat.COL, 0.85 if on else 0.5)
	_cv.draw_style_box(_heat_sb, rc)
	if on:   # the lit top edge (rule 7: no flat chip)
		_cv.draw_line(rc.position + Vector2(9.0, 1.5), Vector2(rc.end.x - 9.0, rc.position.y + 1.5), Color(Heat.COL.lightened(0.5), 0.5), 1.0, true)
	_cv.draw_string(_title_font, Vector2(rc.position.x + 11.0, rc.position.y + 16.0), _heat_text(a), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Heat.COL.lightened(0.25) if on else Color(Heat.COL, 0.85))
	for i in Heat.badges(_d, a):   # Heat 5 and Heat 10 cleared (placeholder trophies until Luna's Heat badges)
		var bt: Texture2D = UIKit.ic(Heat.badge_icon(int(Heat.BADGES[i])))
		if bt != null:
			_cv.draw_texture_rect(bt, Rect2(rc.end.x + 5.0 + i * 21.0, rc.position.y + 1.0, 20.0, 20.0), false)

# the - n + row; `compact` = the stage sheet's slim row. on_change runs after a step is picked and saved.
func _heat_stepper(a: int, compact: bool, on_change: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	if compact:
		var hl := UIKit.title("HEAT", 15, Heat.COL)
		hl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(hl)
	var minus := UIKit.ghost_button("−", 20 if compact else 24)
	var plus := UIKit.ghost_button("+", 20 if compact else 24)
	var bsz := Vector2(46, 38) if compact else Vector2(58, 48)
	minus.custom_minimum_size = bsz
	plus.custom_minimum_size = bsz
	var num := UIKit.title("", 22 if compact else 34, Heat.COL, HORIZONTAL_ALIGNMENT_CENTER)
	num.custom_minimum_size = Vector2(56 if compact else 96, 0)
	num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tw := HBoxContainer.new()   # (compact) the step's twist icons, beside it
	tw.add_theme_constant_override("separation", 4)
	var paint := func() -> void:
		var h := Heat.pick(_d, a)
		num.text = str(h) if h > 0 else "OFF"
		minus.disabled = h <= 0
		plus.disabled = h >= Heat.top_pick(_d, a)
		minus.modulate.a = 0.35 if minus.disabled else 1.0
		plus.modulate.a = 0.35 if plus.disabled else 1.0
		for c in tw.get_children():
			c.queue_free()
		if compact:
			for m in Heat.mods(h):
				var ti := TextureRect.new()
				ti.texture = Promotion.mod_icon(String(m))
				ti.custom_minimum_size = Vector2(22, 22)
				ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ti.modulate = Promotion.BAD_COL
				ti.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				tw.add_child(ti)
	var go_step := func(dn: int) -> void:
		var d := Progress.read()
		Heat.set_pick(d, a, Heat.pick(d, a) + dn)
		Progress.write(d)
		_d = d
		Sfx.play("tap")
		paint.call()
		_redraw_planet(a)
		on_change.call()
	minus.pressed.connect(func(): go_step.call(-1))
	plus.pressed.connect(func(): go_step.call(1))
	row.add_child(minus)
	row.add_child(num)
	row.add_child(plus)
	if compact:
		row.add_child(tw)
	paint.call()
	return row

# THE HEAT SHEET of planet a
func _open_heat(a: int) -> void:
	var v := _sheet()
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 2)
	head.add_child(UIKit.label(String(StageData.AREAS[a].name), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	head.add_child(UIKit.title("HEAT", 22, Heat.COL, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(head)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 10)
	var fill := func() -> void:
		_heat_info(info, a)
	v.add_child(_heat_stepper(a, false, fill))
	v.add_child(info)
	fill.call()
	var boss := Heat.boss_stage(a)
	var cost := 0 if DevTools.on else Energy.cost(false, boss)
	var play := UIKit.gold_button(("PLAY STAGE %d" % boss) if cost <= 0 else "PLAY STAGE %d   ·   %d %s" % [boss, cost, Energy.WORD.to_lower()], 18)
	play.custom_minimum_size = Vector2(0, 52)
	play.pressed.connect(func():
		_select(boss)
		if Energy.try_play(self, false, boss):
			_leave("res://battle.tscn"))
	v.add_child(play)

# what the picked step does, what its first clear pays, the two badges
func _heat_info(box: VBoxContainer, a: int) -> void:
	for c in box.get_children():
		c.queue_free()
	var h := Heat.pick(_d, a)
	var bst := Heat.best(_d, a)
	var boss := Heat.boss_stage(a)
	var card := PanelContainer.new()
	var cs := UIKit.box(UIKit.CARD_HI, Color(Heat.COL, 0.35 if h > 0 else 0.0), 16)
	cs.content_margin_left = 14
	cs.content_margin_right = 14
	cs.content_margin_top = 10
	cs.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", cs)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)
	box.add_child(card)
	if h <= 0:
		cv.add_child(UIKit.label("More enemies, more pay", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var chips := HBoxContainer.new()
		chips.alignment = BoxContainer.ALIGNMENT_CENTER
		chips.add_theme_constant_override("separation", 8)
		chips.add_child(UIKit.chip("More enemies", Heat.COL))
		chips.add_child(UIKit.chip(Heat.like_text(boss, h, Heat.top(_d)), UIKit.CYAN))
		chips.add_child(UIKit.chip("Pay x%s" % String.num(Heat.pay(h), 1), UIKit.GOLD))
		cv.add_child(chips)
		var mods := Heat.mods(h)
		if not mods.is_empty():
			cv.add_child(Promotion.mods_row(mods, 11, 18.0, false, true))
	# the step's first clear
	var fr := HBoxContainer.new()
	fr.alignment = BoxContainer.ALIGNMENT_CENTER
	fr.add_theme_constant_override("separation", 8)
	if h > bst:
		fr.add_child(UIKit.label("First clear", 12, UIKit.SOFT))
		var rw := Heat.first_reward(h)
		for k in rw:
			var pc := PanelContainer.new()
			pc.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.14), 11, Vector2(8, 3)))
			pc.add_child(UIKit.iconed(Materials.icon(String(k)), "+%d" % int(rw[k]), 12, UIKit.TEXT, 18.0))
			fr.add_child(pc)
		box.add_child(fr)
		box.add_child(UIKit.label("Beat stage %d at Heat %d" % [boss, h], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	elif h > 0:
		fr.add_child(UIKit.label("Cleared", 13, GREEN))
		fr.add_child(UIKit.label("✓", 15, GREEN))
		box.add_child(fr)
	# the planet's two badges, lit when earned
	var br := HBoxContainer.new()
	br.alignment = BoxContainer.ALIGNMENT_CENTER
	br.add_theme_constant_override("separation", 18)
	for b in Heat.BADGES:
		var got := bst >= int(b)
		var bi := UIKit.iconed(UIKit.ic(Heat.badge_icon(int(b))), "Heat %d" % int(b), 12, UIKit.TEXT if got else UIKit.SOFT, 26.0)
		bi.modulate.a = 1.0 if got else 0.4
		br.add_child(bi)
	box.add_child(br)
