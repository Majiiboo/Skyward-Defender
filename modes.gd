extends Control
# Modes screen (redesigned dev111): one big glass card per mode with a painted world
# banner (Luna's backdrops) and the title over it, what the mode is, what it pays, and
# its button. Locked modes are not shown (Rudy 2026-12-02); one Next card names the next one (Unlocks.next_up).
# Add a mode = add an entry to MODES.

const HORDE_FROM := 12   # (only for the words: the gate is Unlocks "horde", the same stage; was pilot Lv.5, spaced out 2026-12-02)
const MODES := [
	{"id": "standard", "name": "Normal", "banner": "", "tint": Color(0.2, 0.85, 1.0), "unlock": 0,
		"desc": "6 planets · bosses · up to 3 stars a stage"},
	{"id": "elite", "name": "Elite", "banner": "sentinel", "tint": Color(0.71, 0.45, 1.0), "unlock": 10,
		"desc": "Its own ladder from stage 1, never past your Standard stage · enemies x1.85 tougher"},
	# rank trials (Promotion, dev143): one hard stage per rank, win once = stronger for good
	{"id": "promotion", "name": "Promotion", "banner": "crystal", "tint": Color(1.0, 0.8, 0.3), "unlock": 0,
		"desc": "Ten rank trials · win once, stronger for good"},
	{"id": "horde", "name": "Horde", "banner": "magma", "tint": Color(1.0, 0.55, 0.25), "unlock": 5,
		"desc": "Endless waves from your best stage · a boss every 10th · beat your best"},
]
var player_level := 1
var selected_stage := 1
var stage_unlocked := 1
var _save := {}   # the save as read on open (Promotion rank)
var _promo_btn: Control   # the Promotion card's button (tips)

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
		var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
		if f:
			var d = SaveIO.read()
			if typeof(d) == TYPE_DICTIONARY:
				_save = d
				DevTools.on = bool(d.get("dev_mode", false))
				player_level = Turrets.pilot_level(int(d.get("pilot_xp", 0)))
				stage_unlocked = StageData.stage_top(d)   # dev mode: every stage
				selected_stage = clampi(int(d.get("selected_stage", 1)), 1, stage_unlocked)

func _save_patch(patch: Dictionary) -> void:
	var d := {}
	if SaveIO.exists():
		var f := FileAccess.open("user://skybound_save.json", FileAccess.READ)
		if f:
			var p = SaveIO.read()
			if typeof(p) == TYPE_DICTIONARY:
				d = p
	d.merge(patch, true)
	SaveIO.write(d)   # the safe write (save_io.gd)

func _build() -> void:
	# THE HEADER STAYS (size check 2026-12-03, as on Store, Heroes, the Lab): Back and the title sit above the list,
	# only the cards scroll (the title used to scroll away with them)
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
	var lm := MarginContainer.new()   # (room above the first card for its corner tag, which sits over the card's edge)
	lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm.add_theme_constant_override("margin_top", 6)
	scroll.set_content(lm)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)   # five cards on one screen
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
	if UIKit.CLEAN:
		col.add_theme_constant_override("separation", 12)
		_build_clean(col)
		UIKit.reveal(col, 0.06)
		call_deferred("_tips")
		return
	# Modes the player has not reached are not shown, except the NEXT one as a teaser
	# (Unlocks, dev168: a new player sees Normal and one card to look forward to)
	var teased := false
	for m in MODES:
		var gate: String = {"elite": "elite", "promotion": "promotion"}.get(m.id, "")
		var reached: bool = gate == "" or Unlocks.open(_save, gate)
		if m.get("soon", false) or m.id == "horde":
			reached = player_level >= int(m.unlock)
		if reached:
			col.add_child(_card(m))
		elif not teased:
			teased = true
			col.add_child(_card(m))
	UIKit.reveal(col, 0.06)
	call_deferred("_tips")

# ---- the CLEAN Modes page (Rudy, 2026-11-09, mock-up "Round 2 · Clean"): one wide card per mode,
# a picture, the name, two small lines (where you are, a hint of what it gives) and one round
# button; Campaign's is the gold one. Not reached yet = hidden, except the next one as a teaser.
const CLEAN_ORDER := ["standard", "run", "daily", "event", "elite", "promotion", "trials", "bossrush", "horde"]

func _build_clean(col: VBoxContainer) -> void:
	# WHAT SHOULD I DO TODAY (2026-11-30): the open modes are ordered by what is fresh. Campaign stays on
	# top; then whatever has a reward waiting, then what is new today or this week, then the rest in their
	# usual order, and last what is done for now.
	# HIDE WHAT IS LOCKED (Rudy 2026-12-02: "under Modes a new player sees just the Campaign; when something
	# unlocks, its card shows up"): a mode not reached yet is not drawn; ONE small Next card under the list
	# names the next mode (Unlocks.next_up). A mode that has just opened pops in once and wears NEW until tapped.
	var open_ids: Array = []
	var reached_ids := Unlocks.open_modes(_save)
	for id in CLEAN_ORDER:
		if reached_ids.has(id) or DevTools.on:
			open_ids.append([int(_card_state(id)[2]), open_ids.size(), id])
	open_ids.sort_custom(func(a, b): return int(a[0]) < int(b[0]) if int(a[0]) != int(b[0]) else int(a[1]) < int(b[1]))
	var fresh := Unlocks.news(_save, "mode", reached_ids)
	if not _save.is_empty():
		var f := Progress.read()   # (the first look takes what is open now as seen: kept in the file)
		if not f.get("new_seen", {}).has("mode"):
			Unlocks.news(f, "mode", reached_ids)
			Progress.write(f)
	for e in open_ids:
		var mid := String(e[2])
		var card := _clean_card(mid, false)
		col.add_child(card)
		if fresh.has(mid):
			UIKit.pin_new(card)
			if Unlocks.first_sight("mode", mid):
				UIKit.pop_new(card, 0.35)
	var nc := UIKit.next_card(Unlocks.next_up(_save, "modes"))
	if nc != null:
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(nc)

# THE EXPEDITION'S PICTURE (sweep 2026-12-02): it wore Promotion's rank chevron, so two cards on this page
# looked the same. Now the ringed planet its unlock moment and Next card already show (Unlocks "run" pic).
const EXPEDITION_PIC := "modes_planet"

# a mode's own colour (its card's edge and light, its picture tile, its sheet's title)
func _mode_tint(id: String) -> Color:
	match id:
		"elite": return Color(0.71, 0.45, 1.0)
		"promotion": return Color(1.0, 0.8, 0.3)
		"trials": return Color(0.5, 0.56, 1.0)
		"daily": return Color(Promotion.daily_scenario().col)
		"event": return Color(Events.theme().col)
		"run": return Color(0.3, 0.85, 0.9)
		"bossrush": return Color(1.0, 0.45, 0.5)
		"horde": return Color(1.0, 0.6, 0.3)
	return Color(0.31, 0.88, 1.0)

func _mode_pic(id: String) -> Texture2D:
	match id:
		"promotion": return UIKit.ic("ic_rank")
		"run": return UIKit.ic(EXPEDITION_PIC, "ic_rank")
		"trials": return UIKit.ic("ic_trial")
		"daily": return UIKit.ic(String(Promotion.daily_scenario().icon))
		"bossrush": return load("res://enemies/hive_mother.png") if ResourceLoader.exists("res://enemies/hive_mother.png") else UIKit.ic("ic_elite")
		"horde": return load("res://enemies/spitter.png")
	return UIKit.ic("ic_base")

# THE SMALL STATE ON A MODE'S CARD: [text, colour, rank]. Rank orders the page: 0 Campaign, 1 a reward is
# waiting, 2 new today / this week / never played, 3 nothing to say, 4 done for now.
func _card_state(id: String) -> Array:
	var wait_col := UIKit.GOLD
	var new_col := UIKit.CYAN
	match id:
		"standard":
			# (phone notes 2026-12-05 #12: no corner tag here any more; what waits is a gold line UNDER the
			# stage name, _campaign_wait_line, so the stage leads the card)
			return ["", UIKit.SOFT, 0]
		"run":
			var rr := Runs.active(_save)
			if not rr.is_empty() and Runs.over(rr) and Runs.reward(rr).size() > 0:
				return ["REWARD WAITING", wait_col, 1]
			if not rr.is_empty() and not Runs.over(rr):
				return ["IN PROGRESS", new_col, 2]
		"daily":
			var stp := Promotion.daily_steps_taken(_save)
			if stp >= 3:
				return ["DONE TODAY", UIKit.SOFT, 4]
			return ["NEW TODAY", new_col, 2] if stp == 0 else ["%d OF 3 STEPS" % stp, wait_col, 3]
		"event":
			var est := Events.state(_save)
			if Events.claimable(_save):
				return ["REWARD WAITING", wait_col, 1]
			if int(est.points) == 0:
				return ["NEW WEEK", new_col, 2]
			if int(est.claimed) >= Events.TRACK.size():
				return ["DONE THIS WEEK", UIKit.SOFT, 4]
		"promotion":
			if Promotion.next(_save) < 0:
				return ["ALL RANKS WON", UIKit.SOFT, 4]
			if Promotion.unlocked(_save, player_level):
				return ["TRIAL OPEN", new_col, 3]
		"bossrush":
			if not BossRush.played(_save):
				return ["", new_col, 2]   # (never played: first in its group; the NEW chip itself is the seen flag, Unlocks.news)
		"horde":
			if int(_save.get("best_horde", 0)) == 0:
				return ["", new_col, 2]   # (never played: first in its group; the NEW chip itself is the seen flag, Unlocks.news)
	return ["", UIKit.SOFT, 3]

# the Campaign card's second line, under the stage name: what waits on the trail ("" = nothing)
func _campaign_wait_line() -> String:
	if not Campaign.waiting(_save):
		return ""
	for a in StageData.AREAS.size():
		if Campaign.chest_ready(_save, a):
			return "Continue  ·  a chest waits"
	return "Continue  ·  a new message"

func _clean_card(id: String, locked: bool) -> Button:
	var title_txt := ""
	var line1 := ""
	var line2 := ""
	var line2_col := UIKit.SOFT
	var line2_node: HBoxContainer = null   # a built second line in place of the text one (the Expedition's recommended level)
	var pic: Texture2D = null
	var pic_bg := Color(0.09, 0.14, 0.24)
	var action := Callable()
	match id:
		"standard":
			title_txt = "Campaign"
			line1 = "Stage %d" % selected_stage
			line2 = StageData.stage_name(selected_stage)
			var pk := Backdrop.planet_of(String(StageData.sector(selected_stage).get("bg", "hive_a")))
			pic = load("res://skies/%s_planet.webp" % pk) if ResourceLoader.exists("res://skies/%s_planet.webp" % pk) else UIKit.ic("ic_base")
			action = func(): _open_campaign(false)
		"elite":
			var es := StageData.elite_top(_save)
			title_txt = "Elite Campaign"
			line1 = "Stage %d  ·  %s" % [es, StageData.stage_name(es)]
			line2 = "The campaign again, much tougher"
			line2_col = Color(0.73, 0.64, 1.0)
			pic = UIKit.ic("ic_elite")
			pic_bg = Color(0.11, 0.086, 0.25)
			action = func(): _open_campaign(true)
		"promotion":
			title_txt = "Promotion"
			line1 = "Rank %d of %d" % [Promotion.rank(_save), Promotion.RANKS.size()]
			line2 = "Permanent upgrades"
			pic = UIKit.ic("ic_rank")
			pic_bg = Color(0.16, 0.13, 0.06)
			action = _ladder
		"trials":
			var started := 0
			for el in Heroes.ELEMENTS:
				if Promotion.etrial_steps(_save, String(el)) > 0:
					started += 1
			title_txt = "Trials"
			line1 = "%d of %d elements" % [started, Heroes.ELEMENTS.size()]
			line2 = "Shards for your heroes"
			pic = UIKit.ic("ic_trial")
			pic_bg = Color(0.09, 0.094, 0.23)
			action = _etrials
		"daily":
			# Today's Mission (Promotion.daily_*): one named scenario a day, three steps, a streak
			var dsc := Promotion.daily_scenario()
			var dstp := Promotion.daily_steps_taken(_save)
			var dstk := Promotion.daily_streak(_save)
			title_txt = "Today's Mission"
			line1 = String(dsc.name)
			line2 = ("All three steps done  ·  new in %s" % Promotion.daily_left_text()) if dstp >= 3 else (("Day %d of your streak" % dstk) if dstk > 0 else "One scenario a day. Start a streak")
			line2_col = UIKit.SOFT if dstp >= 3 else UIKit.GOLD
			pic = UIKit.ic(String(dsc.icon))
			pic_bg = Color(Color(dsc.col).r * 0.2, Color(dsc.col).g * 0.2, Color(dsc.col).b * 0.25)
			action = _daily_sheet
		"event":
			# the weekly event (Events): a themed week with a track of ten rewards
			var eth := Events.theme()
			var est := Events.state(_save)
			title_txt = String(eth.name)
			line1 = "Weekly event  ·  ends in %s" % Events.left_text()
			var enx := Events.next_step(_save)
			line2 = (("%d points  ·  a reward to claim" % int(est.points)) if Events.claimable(_save) else "%d points  ·  next reward at %d" % [int(est.points), int(enx.points)]) if not enx.is_empty() else "%d points  ·  every reward taken" % int(est.points)
			line2_col = UIKit.SOFT
			pic = UIKit.ic(String(eth.icon))
			pic_bg = Color(Color(eth.col).r * 0.2, Color(eth.col).g * 0.2, Color(eth.col).b * 0.25)
			action = _event_sheet
		"run":
			# the Expedition (Runs): a ladder of named expeditions, each several stages; its own page
			var rr := Runs.active(_save)
			title_txt = "Expedition"
			line1 = ("Expedition %d  ·  in progress" % int(rr.exp)) if not rr.is_empty() and not Runs.over(rr) else ("Expedition %d  ·  %s" % [Runs.open_n(_save), Runs.exp_name(Runs.open_n(_save))])
			line2 = ("Reward to collect" if Runs.reward(rr).size() > 0 else "Attempt over") if Runs.over(rr) else (("%d %s  ·  %s left" % [Runs.lives_left(rr), "life" if Runs.lives_left(rr) == 1 else "lives", Runs.span_text(Runs.time_left(rr))]) if not rr.is_empty() else ((("Clear stage %d first" % (Runs.open_stage(Runs.open_n(_save)) - 1)) if not Runs.stage_ok(_save) else ("Opens in %s" % Runs.span_text(maxi(Runs.wait_s(_save), Runs.locked_s(_save))))) if not Runs.can_start(_save) else "Reach the last platform. Cards and health carry"))
			line2_col = UIKit.GOLD if not rr.is_empty() else UIKit.SOFT
			if rr.is_empty() and Runs.can_start(_save) and Runs.rec_level(Runs.open_n(_save)) > 0:
				# ready to start, from expedition 2: the level it is meant for in place of the rule line (Rudy 2026-12-05)
				line2_node = Runs.rec_tag(_save, Runs.open_n(_save), 15)
				line2 = "rec"
			pic = _mode_pic("run")
			pic_bg = Color(0.06, 0.16, 0.2)
			action = func(): UIKit.go(self, "res://run_map.tscn")
		"bossrush":
			# Boss Rush (BossRush): every boss you have beaten, in a row, against the clock
			var rb := BossRush.best(_save)
			title_txt = "Boss Rush"
			var rgo := int(rb.n) > 0 or int(rb.paid) > 0   # (prizes already paid: the next one is his goal, also before his first run on the one scale)
			line1 = ("Best: %d %s" % [int(rb.n), "round" if int(rb.n) == 1 else "rounds"]) if int(rb.n) > 0 else "Bosses only, no breaks"
			line2 = ("Next prize: clear round %d" % BossRush.next_mile(_save)) if rgo else "A prize every %d rounds" % BossRush.MILE
			line2_col = UIKit.GOLD if rgo else UIKit.SOFT
			pic = load("res://enemies/hive_mother.png") if ResourceLoader.exists("res://enemies/hive_mother.png") else UIKit.ic("ic_elite")
			pic_bg = Color(0.18, 0.07, 0.1)
			action = _rush_sheet
		"horde":
			var bw := Horde.best(_save)
			title_txt = "Horde"
			line1 = "Best wave %d" % bw if bw > 0 else "Endless waves"
			var hgo := bw > 0 or Horde.paid(_save) > 0   # (prizes already paid: the next one is his goal, also before his first run on the one scale)
			line2 = ("Next prize: clear wave %d" % Horde.next_mile(_save)) if hgo else "A prize every %d waves" % Horde.MILE
			line2_col = UIKit.GOLD if hgo else UIKit.SOFT
			pic = load("res://enemies/spitter.png")
			pic_bg = Color(0.16, 0.08, 0.08)
			action = func(): _horde_sheet()
	# THE DESIGN BAR (2026-11-30): a card says ONE thing in words (where you stand) and SHOWS the way to the
	# next thing as a thin bar; whatever the state tag already says is not said again.
	var bar := -1.0
	var stt := _card_state(id)
	match id:
		"standard":
			line1 = "Stage %d  ·  %s" % [selected_stage, StageData.stage_name(selected_stage)]
			line2 = _campaign_wait_line()
			line2_col = UIKit.GOLD
		"elite":
			line2 = ""
		"promotion":
			line2 = ""
			bar = float(Promotion.rank(_save)) / float(Promotion.RANKS.size())
		"trials":
			var tsteps := 0
			for el in Heroes.ELEMENTS:
				tsteps += Promotion.etrial_steps(_save, String(el))
			line2 = ""
			bar = float(tsteps) / float(Heroes.ELEMENTS.size() * Promotion.ETRIAL_STEPS)
		"daily":
			var dk := Promotion.daily_streak(_save)
			line1 = String(Promotion.daily_scenario().name) + (("  ·  day %d" % dk) if dk > 0 else "")
			line2 = ""
			bar = float(Promotion.daily_steps_taken(_save)) / 3.0
		"event":
			var es2 := Events.state(_save)
			var nx2 := Events.next_step(_save)
			line1 = "%s left" % Events.left_text()
			line2 = ""
			bar = 1.0
			if not nx2.is_empty():
				var from2 := 0 if int(es2.claimed) == 0 else int(Events.TRACK[int(es2.claimed) - 1].points)
				bar = clampf(float(int(es2.points) - from2) / maxf(float(int(nx2.points) - from2), 1.0), 0.0, 1.0)
		"run":
			if Runs.active(_save).is_empty() and Runs.can_start(_save):
				line2 = ""
		"bossrush":
			var rn := int(BossRush.best(_save).n)
			var rpd := int(BossRush.best(_save).paid)   # (a veteran on a fresh board: his paid prizes still set the next one)
			line1 = ("Best %d  ·  prize at %d" % [rn, BossRush.next_mile(_save)]) if rn > 0 else (("Prize at round %d" % BossRush.next_mile(_save)) if rpd > 0 else "Bosses only")
			line2 = ""
			bar = float(rn if rn > 0 else rpd) / float(BossRush.next_mile(_save)) if rn > 0 or rpd > 0 else -1.0
		"horde":
			var hw := Horde.best(_save)
			var hpd := Horde.paid(_save)   # (a veteran on a fresh board: his paid prizes still set the next one)
			line1 = ("Best wave %d  ·  prize at %d" % [hw, Horde.next_mile(_save)]) if hw > 0 else (("Prize at wave %d" % Horde.next_mile(_save)) if hpd > 0 else "Endless waves")
			line2 = ""
			bar = clampf(float(hw - 1 if hw > 0 else hpd) / float(Horde.next_mile(_save)), 0.0, 1.0) if hw > 0 or hpd > 0 else -1.0
	if locked:   # a dark shape, a padlock, the one condition
		line1 = {"elite": "Stage %d" % int(Unlocks.UNLOCKS.elite.stage), "horde": "Stage %d" % HORDE_FROM, "promotion": "Stage %d" % int(Unlocks.UNLOCKS.promotion.stage), "trials": "Stage %d" % int(Unlocks.UNLOCKS.promotion.stage), "bossrush": "Stage %d" % BossRush.RUSH_FROM, "daily": "Stage %d" % Promotion.DAILY_FROM, "event": "Stage %d" % Events.EVENT_FROM, "run": "Stage %d" % Runs.RUN_FROM}.get(id, "Keep playing")
		line2 = ""
		bar = -1.0
		if id == "event":
			title_txt = "Weekly Event"
	var tint := _mode_tint(id)
	var b := Button.new()
	b.name = "Mode_" + id
	b.custom_minimum_size = Vector2(0, 72 if locked else 96)
	if not locked and String(stt[0]) != "":   # a card wearing a state tag in its top-right corner stands 6 px taller, so the
		b.custom_minimum_size.y += 6.0     # tag and the disc (centred, in line with every other card) never touch (visual check 2026-12-03)
	var nb := UIKit.glass(24.0)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, nb)
	var pb := UIKit.glass(24.0)
	pb.bg_color = UIKit.CARD_HI
	b.add_theme_stylebox_override("pressed", pb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 12.0
	h.offset_right = -12.0
	h.offset_top = 12.0
	h.offset_bottom = -12.0
	h.add_theme_constant_override("separation", 14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var lively: bool = not locked and ((int(stt[2]) <= 2 and String(stt[0]) != "") or (id == "standard" and line2 != ""))
	var tile := _badge(pic, tint, 48.0 if locked else 72.0, lively)   # it breathes only when something is waiting or new
	if locked:
		tile.get_child(0).modulate = Color(0.12, 0.15, 0.22)   # a dark shape
	h.add_child(tile)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 3)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UIKit.title(title_txt, 16 if locked else 20, UIKit.SOFT if locked else UIKit.TEXT))
	var l1 := UIKit.label(line1, 13, UIKit.SOFT)
	UIKit.fit(l1)
	tv.add_child(l1)
	if line2_node != null:
		line2_node.alignment = BoxContainer.ALIGNMENT_BEGIN
		tv.add_child(line2_node)
	elif line2 != "":
		var l2 := UIKit.label(line2, 13, line2_col)
		UIKit.fit(l2)   # a long line steps its font down before it is cut
		tv.add_child(l2)
	if bar >= 0.0:   # the way to the next rank / prize / reward / step
		var pb2 := Control.new()
		pb2.custom_minimum_size = Vector2(0, 5)
		pb2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pb2.draw.connect(func():
			var w := minf(pb2.size.x, 150.0)
			pb2.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 3, Vector2.ZERO), Rect2(0, 0, w, 5))
			if bar > 0.0:
				pb2.draw_style_box(UIKit.pill(UIKit.GOLD if bar >= 1.0 else UIKit.CYAN, 3, Vector2.ZERO), Rect2(0, 0, maxf(w * minf(bar, 1.0), 6.0), 5)))
		tv.add_child(pb2)
	h.add_child(tv)
	var gold: bool = id == "standard" and not locked
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(52, 52)
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.draw.connect(func():
		var c := disc.size * 0.5
		if locked:   # a padlock
			disc.draw_arc(c + Vector2(0, -4), 6.0, PI, TAU, 16, UIKit.SOFT, 2.2, true)
			disc.draw_style_box(UIKit.pill(UIKit.SOFT, 3, Vector2.ZERO), Rect2(c.x - 9.0, c.y - 4.0, 18.0, 14.0))
			return
		disc.draw_circle(c, 26.0, UIKit.GOLD if gold else UIKit.CARD_HI)
		if gold:   # play
			disc.draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -10), c + Vector2(-6, 10), c + Vector2(11, 0)]), UIKit.GOLD_INK)
		else:      # an arrow
			disc.draw_polyline(PackedVector2Array([c + Vector2(-3, -8), c + Vector2(5, 0), c + Vector2(-3, 8)]), UIKit.TEXT, 3.0, true))
	h.add_child(disc)
	if not locked and String(stt[0]) != "":
		# (menu pass 2026-12-02: a mode never played wears the kit's one NEW chip, gold, as every new thing in the
		# menus does; the other states keep their quiet tag in the same corner)
		var tag: PanelContainer = UIKit.new_chip() if String(stt[0]) == "NEW" else PanelContainer.new()
		tag.name = "State"
		var tcol: Color = stt[1]
		if String(stt[0]) != "NEW":
			tag.add_theme_stylebox_override("panel", UIKit.pill(Color(tcol.r * 0.3, tcol.g * 0.3, tcol.b * 0.34, 0.95), 9, Vector2(8, 1)))
			tag.add_child(UIKit.title(String(stt[0]), 12, tcol.lerp(Color.WHITE, 0.25)))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		tag.offset_top = 4.0
		tag.offset_right = -10.0
		tag.offset_left = -10.0
		b.add_child(tag)
	if locked:
		b.disabled = true
		b.modulate = Color(1, 1, 1, 0.8)
	elif action.is_valid():
		b.pressed.connect(func():   # opened once: its NEW chip goes (Unlocks.opened)
			if Unlocks.is_new(_save, "mode", id):
				Unlocks.opened(_save, "mode", id)
				UIKit.unpin_new(b))
		b.pressed.connect(action)
	UIKit.press_fx(b)
	if id == "promotion":
		_promo_btn = b
	return b

func _thousands(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

# Campaign / Elite Campaign: the trail of stages (stage_map.tscn), with the story and the star chests
func _open_campaign(elite: bool) -> void:
	get_tree().root.set_meta("campaign_elite", elite)
	get_tree().root.set_meta("campaign_back", "res://modes.tscn")
	UIKit.go(self, "res://stage_map.tscn")

# Campaign / Elite Campaign: the selected stage (clamped to that ladder), as the old Play buttons did
func _play(elite: bool) -> void:
	var sv := Progress.read()
	var top: int = StageData.elite_top(sv) if elite else stage_unlocked
	_save_patch({"selected_elite": elite, "selected_stage": clampi(int(sv.get("selected_stage", 1)), 1, top)})
	if Energy.try_play(self, elite, int(Progress.read().get("selected_stage", 1))):   # a stage costs power tokens (stages 1-5 free)
		UIKit.go(self, "res://battle.tscn")

func _play_daily() -> void:
	if Energy.try_play(self, false, 99):
		_save_patch({"selected_mode": "daily"})   # your best stage with today's three twists (battle daily); set only once the fight is paid for
		UIKit.go(self, "res://battle.tscn")

func _play_bossrush() -> void:
	if Energy.try_play(self, false, 99):
		_save_patch({"selected_mode": "bossrush"})   # set only once the fight is paid for
		UIKit.go(self, "res://battle.tscn")

# THE HORDE SHEET (Rudy 2026-11-27): your best wave, the prize track (a prize the first time you clear
# every fifth wave: Horde.mile_reward), three numbers (the start wave, which fits his kit), START.
func _horde_sheet() -> void:
	_save = Progress.read()
	var orange := Color(1.0, 0.6, 0.3)
	var sh := _sheet("Horde", "Wave after wave. How high can you climb?", _mode_pic("horde"), _mode_tint("horde"))
	var layer: Control = sh[0]
	layer.name = "HordeSheet"
	var v: VBoxContainer = sh[1]
	var best := Horde.best(_save)   # (on the one Horde scale, LONGEVITY-MAP.md item 5: a best from before it shows as "old best")
	var old := int(_save.get("best_horde", 0))
	var bl := UIKit.title(("WAVE %d" % best) if best > 0 else ("FRESH START" if old > 0 else "NO RUN YET"), 34, UIKit.GOLD if best > 0 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", -4)
	bv.add_child(bl)
	if best > 0 or old > 0:
		bv.add_child(UIKit.label("your best" if best > 0 else "old best: wave %d" % old, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(bv)
	v.add_child(_prize_track(Horde.paid(_save), Horde.MILE, Horde.mile_reward, orange, "FIRST-TIME PRIZES"))
	# three numbers: where the run starts (it fits his kit: Horde.start_wave), the high score, the most kills
	var st := Horde.stats(_save)
	var hs := Horde.best_score(_save)
	v.add_child(_number_row([["Start wave", str(Horde.start_wave(_save, Horde.stage_of(_save)) + 1)], ["High score", _thousands(hs) if hs > 0 else "-"], ["Most kills", _thousands(int(st.kills)) if int(st.kills) > 0 else "-"]]))
	var go := UIKit.gold_button("START", 18)
	go.custom_minimum_size = Vector2(0, 54)
	go.pressed.connect(func(): _play_horde())
	v.add_child(go)

# THE BOSS RUSH SHEET (2026-11-30, the same shape as the Horde sheet): your best run, the prize track
# (a prize the first time you clear every fourth round: BossRush.mile_reward), three numbers, START.
func _rush_sheet() -> void:
	_save = Progress.read()
	var red := Color(1.0, 0.45, 0.5)
	var sh := _sheet("Boss Rush", "Boss after boss. How far can you go?", _mode_pic("bossrush"), _mode_tint("bossrush"))
	var layer: Control = sh[0]
	layer.name = "RushSheet"
	var v: VBoxContainer = sh[1]
	var rb := BossRush.best(_save)
	var best := int(rb.n)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", -4)
	var old := int(rb.n_old)   # (a best from before the one scale, LONGEVITY-MAP.md item 5)
	bv.add_child(UIKit.title(("%d %s" % [best, "ROUND" if best == 1 else "ROUNDS"]) if best > 0 else ("FRESH START" if old > 0 else "NO RUN YET"), 34, UIKit.GOLD if best > 0 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if best > 0 or old > 0:
		bv.add_child(UIKit.label("your best" if best > 0 else "old best: %d rounds" % old, 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(bv)
	v.add_child(_prize_track(int(rb.paid), BossRush.MILE, BossRush.mile_reward, red, "FIRST-TIME PRIZES"))
	v.add_child(_number_row([["Start round", str(BossRush.start_round(_save, BossRush.stage(_save)) + 1)], ["Best time", BossRush.time_text(float(rb.t)) if best > 0 else "-"], ["Coins a round", str(BossRush.round_coins(BossRush.stage(_save)))]]))
	var go := UIKit.gold_button("START", 18)
	go.custom_minimum_size = Vector2(0, 54)
	go.pressed.connect(func(): _play_bossrush())
	v.add_child(go)

func _dbg_rush() -> void:
	_rush_sheet()

# a row of small number tiles: [[label, value], ...]
func _number_row(items: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for it in items:
		var tp := PanelContainer.new()
		var ts := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.06), 14, 1)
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

# THE PRIZE TRACK of an endless mode: six milestones every `mile`, the next one to win second from the
# left, each with its key and crystals (reward_of.call(m)); taken ones ticked in `tint`.
func _prize_track(paid: int, mile: int, reward_of: Callable, tint: Color, head: String) -> Control:
	var orange := UIKit.CYAN if tint.a > 0.0 else tint   # reached = cyan (info), the next one gold (act); the mode tint is not used for meaning
	var first := maxi(paid - mile, mile)
	var n := 6
	var card := PanelContainer.new()
	var cs := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.06), 18, 1)
	cs.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", cs)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	card.add_child(cv)
	cv.add_child(UIKit.label(head, 11, UIKit.SOFT))
	var top := HBoxContainer.new()
	var bot := HBoxContainer.new()
	for i in n:
		var m := first + i * mile
		var rw: Dictionary = reward_of.call(m)
		var done := m <= paid
		var col := Color(1, 1, 1, 0.35) if done else Color.WHITE
		var pv := VBoxContainer.new()
		pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pv.alignment = BoxContainer.ALIGNMENT_END
		pv.add_theme_constant_override("separation", 2)
		var kt := TextureRect.new()
		kt.texture = Materials.icon("key_e" if rw.has("key_e") else "key_u")
		kt.custom_minimum_size = Vector2(26, 26)
		kt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		kt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		kt.modulate = col
		pv.add_child(kt)
		var cr := UIKit.iconed(UIKit.ic("ic_crystal", "ui_crystal"), str(int(rw.crystals)), 12, col, 14.0)
		cr.alignment = BoxContainer.ALIGNMENT_CENTER
		cr.modulate.a = col.a
		pv.add_child(cr)
		if int(rw.get("herocore", 0)) > 0:   # Boss Rush: a Hero Core at every milestone (the hero line, 2026-12-04)
			var hc := UIKit.iconed(Materials.icon("herocore"), str(int(rw.herocore)), 12, col, 14.0)
			hc.alignment = BoxContainer.ALIGNMENT_CENTER
			hc.modulate.a = col.a
			pv.add_child(hc)
		if int(rw.get("beacon", 0)) > 0:   # and a Recruit Beacon (beacons.gd, 2026-12-04)
			var bc := UIKit.iconed(Materials.icon("beacon"), str(int(rw.beacon)), 12, col, 14.0)
			bc.alignment = BoxContainer.ALIGNMENT_CENTER
			bc.modulate.a = col.a
			pv.add_child(bc)
		top.add_child(pv)
		var wl := UIKit.label("%d" % m, 12, UIKit.GOLD if m == paid + mile else (UIKit.SOFT if done else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER)
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bot.add_child(wl)
	cv.add_child(top)
	var line := Control.new()
	line.custom_minimum_size = Vector2(0, 26)
	line.draw.connect(func():
		var w := line.size.x / n
		var y := 13.0
		line.draw_line(Vector2(w * 0.5, y), Vector2(line.size.x - w * 0.5, y), Color(1, 1, 1, 0.14), 4.0)
		var reached := 0
		for i in n:
			if first + i * mile <= paid:
				reached = i
		if first <= paid:
			line.draw_line(Vector2(w * 0.5, y), Vector2(w * (reached + 0.5), y), orange, 4.0)
		for i in n:
			var m := first + i * mile
			var c := Vector2(w * (i + 0.5), y)
			if m <= paid:
				line.draw_circle(c, 9.0, orange)
				line.draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 3.5), c + Vector2(4.5, -3.5)]), Color(0.05, 0.08, 0.14), 2.2)
			elif m == paid + mile:
				line.draw_circle(c, 11.0, Color(UIKit.GOLD, 0.25))
				line.draw_circle(c, 8.0, UIKit.GOLD)
			else:
				line.draw_circle(c, 7.0, Color(0.16, 0.22, 0.34))
				line.draw_arc(c, 7.0, 0.0, TAU, 20, Color(1, 1, 1, 0.3), 1.2))
	cv.add_child(line)
	cv.add_child(bot)
	return card

# TODAY'S MISSION, ITS SHEET (2026-11-30): the scenario by name in its own colour, what it does, the three
# steps with what each pays today, the streak as seven pips, FIGHT. (The Weekly Event's sheet leads with a
# week's points and its track; this one leads with today's scenario and three ticks.)
func _daily_sheet() -> void:
	_save = Progress.read()
	Promotion.daily_open(_save)   # (picks up a scenario forced for a test)
	var sc := Promotion.daily_scenario()
	var col: Color = sc.col
	var taken := Promotion.daily_steps_taken(_save)
	var streak := Promotion.daily_streak(_save)
	var won_today := Promotion.daily_done(_save)
	var sh := _sheet(String(sc.name), String(sc.text), _mode_pic("daily"), col)
	var layer: Control = sh[0]
	layer.name = "DailySheet"
	var v: VBoxContainer = sh[1]
	var over := UIKit.label("TODAY'S MISSION  ·  new in %s" % Promotion.daily_left_text(), 11, UIKit.SOFT)
	v.add_child(over)
	v.move_child(over, 0)
	for m in sc.mods:   # what is different today, one per line
		v.add_child(Promotion.mods_row([m], 12, 20.0, true))
	# the three steps
	var card := PanelContainer.new()
	var cs := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.06), 18, 1)
	cs.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", cs)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)
	var pay_streak := streak if won_today else mini(streak + 1, Promotion.STREAK_MAX)
	for i in 3:
		var done := i < taken
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var pip := Control.new()
		pip.custom_minimum_size = Vector2(22, 22)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var num := i + 1
		pip.draw.connect(func():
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
		row.add_child(nl)
		row.add_child(UIKit.label("taken" if done else Progress.reward_text(Promotion.daily_step_reward(_save, i, pay_streak)), 12, UIKit.SOFT if done else UIKit.GOLD))
		cv.add_child(row)
	v.add_child(card)
	# the streak: seven pips, gold for the days you hold, a ring on the one today's win would add
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 2)
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(0, 24)
	pips.draw.connect(func():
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
	sv.add_child(pips)
	var stxt := "Come back daily: +1 crystal a day"
	if streak > 0:
		# the bonus today's win pays (pay_streak, as on the Win row above); it read one crystal short (night round 4)
		stxt = ("Streak day %d  ·  +%d crystals" % [streak, streak]) if won_today else ("Win today: day %d  ·  +%d crystals" % [pay_streak, pay_streak])
	var sl := UIKit.label(stxt, 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sv.add_child(sl)
	v.add_child(sv)
	var go: Button = UIKit.ghost_button("PLAY AGAIN", 14) if taken >= 3 else UIKit.gold_button("FIGHT  ·  Stage %d" % Promotion.daily_stage(_save), 18)
	go.custom_minimum_size = Vector2(0, 54)
	go.pressed.connect(func(): _play_daily())
	v.add_child(go)

func _dbg_daily() -> void:
	_daily_sheet()

func _dbg_horde() -> void:
	_horde_sheet()

func _play_horde() -> void:
	if Energy.try_play(self, false, 99):
		_save_patch({"selected_mode": "horde"})   # endless waves from your best Standard stage (battle horde); set only once the fight is paid for (short of power, the ask stayed and the next Campaign PLAY became a Horde climb)
		UIKit.go(self, "res://battle.tscn")

func _card(m: Dictionary) -> Control:
	var locked: bool = player_level < int(m.unlock) and not DevTools.on
	var soon: bool = m.get("soon", false)
	var tint: Color = m.tint
	var p := UIKit.panel(16)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	# banner: a painted world, the title over its lower edge, a status chip at the right
	var banner := Control.new()
	banner.custom_minimum_size = Vector2(0, 70)
	banner.clip_contents = true
	var key: String = m.banner if m.banner != "" else String(StageData.sector(selected_stage).get("bg", "hive_a"))
	var tex: Texture2D = load("res://backdrops/%s.webp" % key)
	# the lit landscape near the bottom of the tall world painting, not its dark sky
	var crop := AtlasTexture.new()
	crop.atlas = tex
	var ch: float = tex.get_width() / 3.6
	crop.region = Rect2(0, tex.get_height() - ch * 1.25, tex.get_width(), ch)
	var pic := TextureRect.new()
	pic.texture = crop
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if locked or soon:
		pic.modulate = Color(0.62, 0.62, 0.72)
	elif m.id == "elite":
		pic.modulate = Color(0.75, 0.6, 1.0)
	banner.add_child(pic)
	var shade := Control.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.draw.connect(func():
		var s := shade.size
		var clear := Color(0.02, 0.03, 0.08, 0.0)
		var dark := Color(0.02, 0.03, 0.08, 0.85)
		shade.draw_polygon(PackedVector2Array([Vector2(0, s.y * 0.35), Vector2(s.x, s.y * 0.35), s, Vector2(0, s.y)]),
			PackedColorArray([clear, clear, dark, dark]))
		shade.draw_line(Vector2(0, s.y - 1), Vector2(s.x, s.y - 1), Color(tint, 0.8), 2.0))
	banner.add_child(shade)
	var title := UIKit.label(String(m.name).to_upper(), 22, Color.WHITE)
	title.add_theme_font_override("font", load("res://fonts/Orbitron-Variable.ttf"))
	title.position = Vector2(12, 36)
	banner.add_child(title)
	var chip_text := "COMING SOON" if soon else ("UNLOCKS AT PILOT LV.%d" % int(m.unlock) if locked else ("STAGE %d" % selected_stage if m.id != "boss" else "READY"))
	if m.id == "horde" and not locked:
		chip_text = ("BEST: WAVE %d" % Horde.best(_save)) if Horde.best(_save) > 0 else "READY"
	if m.id == "promotion":
		chip_text = "RANK %d / %d" % [Promotion.rank(_save), Promotion.RANKS.size()]
	var chip := UIKit.chip(chip_text, UIKit.GOLD if (locked or soon) else tint)
	chip.position = Vector2(10, 10)
	banner.add_child(chip)
	var mi: Texture2D = UIKit.ic({"elite": "ic_elite", "promotion": "ic_rank", "horde": "ic_trial", "boss": "ic_trial"}.get(String(m.id), ""))   # Luna's mode badges
	if mi != null:
		var mt := TextureRect.new()
		mt.texture = mi
		mt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mt.custom_minimum_size = Vector2(40, 40)
		mt.position = Vector2(banner.custom_minimum_size.x - 52.0 if banner.custom_minimum_size.x > 0.0 else 400.0, 8.0)
		mt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.add_child(mt)
		banner.resized.connect(func(): mt.position = Vector2(banner.size.x - 52.0, 8.0))
	v.add_child(banner)
	var d := UIKit.label(m.desc, 13, Color(0.82, 0.9, 1.0))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(d)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	if m.id == "promotion":
		v.add_child(_promotion_row(row))
		return p
	# what you can win here: mystery silhouettes in their rarity colour (Rudy)
	row.add_child(UIKit.label("REWARDS", 10, UIKit.MUTED))
	for r in _rewards(String(m.id)):
		row.add_child(_mystery(r[0], r[1]))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var b: Button
	if soon or locked:
		b = UIKit.ghost_button("Coming soon" if soon else "Locked", 13)
		b.disabled = true
	else:
		b = UIKit.gold_button("Play", 15)
		var elite: bool = m.id == "elite"
		b.pressed.connect(func():
			var sv := Progress.read()
			var top: int = StageData.elite_top(sv) if elite else stage_unlocked
			if m.id == "horde":   # endless waves from your best Standard stage (battle horde)
				_play_horde()
				return
			_save_patch({"selected_elite": elite, "selected_stage": clampi(int(sv.get("selected_stage", 1)), 1, top)})
			if Energy.try_play(self, elite, int(Progress.read().get("selected_stage", 1))):   # a stage costs power tokens (stages 1-5 free)
				UIKit.go(self, "res://battle.tscn"))
	b.custom_minimum_size = Vector2(110, 38)
	row.add_child(b)
	v.add_child(row)
	return p

# ------------------------------------------------------------------ promotion (rank trials)
# The card's bottom row: your rank and what it gives, a Ranks button (the ladder), and
# Challenge for the next trial (or what unlocks it). Promotion.start sends battle into it.
# the rank text on its own lines (wrapping), the buttons on a row under it, so the card never
# grows wider than the phone (Rudy, dev209 playtest: the Modes cards ran off the screen)
func _promotion_row(row: HBoxContainer) -> Control:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	var r := Promotion.rank(_save)
	var nxt := Promotion.next(_save)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	info.add_child(UIKit.label("%s  ·  %s" % [Promotion.rank_name(_save), Promotion.bonus_text(r)] if r > 0 else "Rookie  ·  no rank yet", 11, UIKit.GOLD))
	var next_txt := "All ranks won" if nxt < 0 else ("Next: %s  ·  Lv.%d%s" % [Promotion.RANKS[nxt].name, int(Promotion.RANKS[nxt].level), "" if Promotion.unlocked(_save, player_level) else "  ·  opens at Lv.%d" % Promotion.open_level(nxt)])
	info.add_child(UIKit.label(next_txt, 11, UIKit.MUTED))
	for l in info.get_children():
		(l as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(info)
	row.alignment = BoxContainer.ALIGNMENT_END
	outer.add_child(row)
	var elems := UIKit.ghost_button("Elements", 11)   # the element ladders (dev172)
	elems.custom_minimum_size = Vector2(62, 36)
	elems.pressed.connect(_etrials)
	row.add_child(elems)
	var ladder := UIKit.ghost_button("Ranks", 11)
	ladder.custom_minimum_size = Vector2(54, 36)
	ladder.pressed.connect(_ladder)
	row.add_child(ladder)
	var b: Button
	if nxt < 0:
		b = UIKit.ghost_button("Done", 13)
		b.disabled = true
	elif not Promotion.unlocked(_save, player_level):
		b = UIKit.ghost_button("Pilot Lv.%d" % Promotion.open_level(nxt), 13)
		b.disabled = true
	else:
		b = UIKit.gold_button("Challenge", 13)
		b.pressed.connect(func():
			if Energy.try_play(self, false):   # full price: a trial is never a free tutorial stage
				var s := Progress.read()
				Promotion.start(s, nxt)
				Progress.write(s)
				UIKit.go(self, "res://battle.tscn"))
	_promo_btn = b
	b.custom_minimum_size = Vector2(94, 38)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)
	return outer

# the rank ladder: ten rows, won ones in gold with a tick, the next one lit, the rest dim
# A bottom sheet in the shared look (the chest sheet, the Level Up sheet, the event sheet): the page
# dims, the sheet slides up, a title with Close. Returns [layer, the VBox to fill].
# THE PICTURE TILE of a mode (2026-11-30, "picture-led and lively"): its picture on a rounded tile washed in
# the mode's own colour, breathing slowly. The same tile sits on the mode's card and opens its sheet.
func _badge(pic: Texture2D, tint: Color, px: float, lively: bool = false) -> Control:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(px, px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.add_theme_stylebox_override("panel", UIKit.box(Color(tint.r * 0.16 + 0.03, tint.g * 0.16 + 0.04, tint.b * 0.2 + 0.06), Color(0, 0, 0, 0), int(px * 0.22), 0))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = pic
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(px * 0.76, px * 0.76)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	if lively and not Perf.lite():   # (calm motion: only what is ready to tap moves)
		tr.resized.connect(func(): tr.pivot_offset = tr.size * 0.5)
		var tw := tr.create_tween().set_loops()
		var beat := 1.5 + fmod(absf(float(hash(pic))) * 0.001, 0.9)   # every tile on its own beat
		tw.tween_property(tr, "scale", Vector2(1.07, 1.07), beat).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(tr, "scale", Vector2.ONE, beat).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return frame

func _sheet(title_text: String, sub: String = "", pic: Texture2D = null, tint: Color = UIKit.CYAN) -> Array:
	# MENU PASS 2026-12-02: the HOUSE sheet (UIKit.sheet_frame), the same as every other pop-up: lit in the mode's
	# colour, the handle, the dim with its own screen copy, a body that scrolls on a short phone, Close pinned at
	# the foot (it sat at the top right, the only sheet where it did); the mode's tile over a centred title
	var fr := UIKit.sheet_frame(self, Callable(), Color(tint, 0.8))
	var layer: Control = fr.layer
	var v: VBoxContainer = fr.body
	if pic != null:   # every sheet opens with its mode's picture (the same tile as on its card)
		var bc := CenterContainer.new()
		bc.add_child(_badge(pic, tint, 58.0))
		v.add_child(bc)
	var tl := UIKit.popup_title(title_text)
	tl.name = "Title"
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tl)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)
	if sub != "":
		var sl := UIKit.label(sub, 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(sl)
	return [layer, v]

# PILOT RANKS (clean, 2026-11-10): the ten ranks as a row of pips, the next trial as one card
# (its name, the recommended level, its two twists), one gold CHALLENGE. No list of ten rows.
func _ladder() -> void:
	_save = Progress.read()
	var r := Promotion.rank(_save)
	var made := _sheet("Pilot ranks", "Beat a trial once to rank up for good.", _mode_pic("promotion"), _mode_tint("promotion"))
	var v: VBoxContainer = made[1]
	var total := Promotion.RANKS.size()
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(0, 40)
	pips.draw.connect(func():
		var gap := pips.size.x / total
		for i in total:
			var c := Vector2(gap * (i + 0.5), 14.0)
			var col: Color = UIKit.GOLD if i < r else (UIKit.CYAN if i == r else Color(1, 1, 1, 0.25))
			if i < total - 1:
				pips.draw_line(c + Vector2(13, 0), c + Vector2(gap - 13, 0), Color(UIKit.GOLD, 0.6) if i < r - 1 else Color(1, 1, 1, 0.12), 2.0, true)
			if i < r:
				pips.draw_circle(c, 7.0, col)
			elif i == r:
				pips.draw_circle(c, 8.0, Color(col, 0.25))
				pips.draw_arc(c, 10.0, 0.0, TAU, 32, col, 2.0, true)
			else:
				pips.draw_arc(c, 6.0, 0.0, TAU, 24, col, 1.5, true)
			pips.draw_string(UIKit.title_font(), Vector2(c.x - 20.0, 36.0), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 11, Color(col, 0.9)))
	v.add_child(pips)
	var nxt := Promotion.next(_save)
	if nxt < 0:
		var done := UIKit.label("Every rank won. You are %s." % String(Promotion.RANKS[total - 1].name), 14, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(done)
		return
	var rk: Dictionary = Promotion.RANKS[nxt]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.7), 18, Vector2(16, 12)))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new()
	var nm := UIKit.title("%d  ·  %s" % [nxt + 1, String(rk.name)], 20, UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(nm)
	top.add_child(UIKit.chip("Pilot Lv.%d" % int(rk.level), UIKit.CYAN if player_level >= int(rk.level) else Color(1.0, 0.55, 0.55)))
	cv.add_child(top)
	# THE RANK'S NAME AND WHAT IT GIVES FOR GOOD (Rudy 2026-12-02): "Permanent:" and a small list
	var perm := UIKit.label("Permanent:", 13, UIKit.GOLD)
	cv.add_child(perm)
	cv.add_child(UIKit.stat_list(Promotion.rank_gives(), HORIZONTAL_ALIGNMENT_LEFT, 13, Color(UIKit.TEXT, 0.85)))
	cv.add_child(Promotion.mods_row(Promotion.RANK_MODS[nxt], 12, 20.0))
	var what := UIKit.label("Stage %d: tougher, more enemies" % int(rk.stage), 12, UIKit.SOFT)
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long single line would push the sheet wider than the phone
	cv.add_child(what)
	card.add_child(cv)
	v.add_child(card)
	var cb: Button
	if not Promotion.unlocked(_save, player_level):
		cb = UIKit.ghost_button("Opens at pilot Lv.%d" % Promotion.open_level(nxt), 14)
		cb.disabled = true
	else:
		cb = UIKit.gold_button("CHALLENGE", 20)
		cb.pressed.connect(func():
			if Energy.try_play(self, false):   # full price: a trial is never a free tutorial stage
				var s := Progress.read()
				Promotion.start(s, nxt)
				Progress.write(s)
				UIKit.go(self, "res://battle.tscn"))
	cb.custom_minimum_size = Vector2(0, 56)
	v.add_child(cb)
	if DevTools.on:   # dev mode: fight any rank straight from here (Rudy)
		var drow := HBoxContainer.new()
		drow.add_theme_constant_override("separation", 4)
		for i in range(r, total):
			var fb := UIKit.ghost_button(str(i + 1), 11)
			fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var idx: int = i
			fb.pressed.connect(func():
				if Energy.try_play(self, false):
					var s2 := Progress.read()
					Promotion.start(s2, idx)
					Progress.write(s2)
					UIKit.go(self, "res://battle.tscn"))
			drow.add_child(fb)
		v.add_child(drow)

func _on_back_pressed() -> void:
	UIKit.go(self, "res://hub.tscn")

# the page rises and fades in over the world (UIKit.enter, dev157); no more black cut
func _fade_in_overlay() -> void:
	UIKit.enter(self)

# ------------------------------------------------------------------ rewards preview
# What a mode can give at your stage, shown as mystery silhouettes (picture darkened, a
# "?" on it, the tile in its rarity colour). [icon, rarity]: coins, then the parts that can
# drop there (Parts: Cells from mini-boss / every 5th stage / from stage 21, Cores from
# bosses on stage 20+), crystals for the modes that pay them.
const COIN := "res://icons/ui_coin.png"
const CRYSTAL := "res://icons/ui_crystal.png"

func _rewards(id: String) -> Array:
	var s := selected_stage
	var boss := StageData.boss_kind(s)
	var out: Array = [[COIN, "common"], ["res://parts/alloy.png", "rare"]]
	match id:
		"standard":
			if boss != "" or s % 5 == 0 or s >= 21:
				out.append(["res://parts/cell.png", "epic"])
			if boss == "boss" and s >= 20:
				out.append(["res://parts/core.png", "legendary"])
			out.append(["res://icons/gear_on.png", GearData.best_drop_rarity(s)])   # a gear copy (dev139)
		"elite":
			out.append(["res://parts/cell.png", "epic"])
			if boss == "boss" and s >= 20:
				out.append(["res://parts/core.png", "legendary"])
			out.append(["res://icons/gear_on.png", GearData.best_drop_rarity(s)])
		"horde":
			out = [[COIN, "common"], [CRYSTAL, "epic"]]
		"boss":
			out = [["res://parts/core.png", "legendary"], [CRYSTAL, "epic"]]
	return out

func _mystery(icon: String, rarity: String) -> Control:
	var col: Color = UIKit.RARITY.get(rarity, UIKit.RARITY.common)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(38, 38)
	var sb := UIKit.box(Color(col.r * 0.25, col.g * 0.25, col.b * 0.32, 0.9), Color(col, 0.9), 8, 1)
	sb.set_content_margin_all(3)
	p.add_theme_stylebox_override("panel", sb)
	var tr := TextureRect.new()
	tr.texture = load(icon)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = Color(col.r * 0.35, col.g * 0.35, col.b * 0.45, 0.95)   # a silhouette in its colour
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	var q := UIKit.label("?", 18, Color(col.lerp(Color.WHITE, 0.5)), HORIZONTAL_ALIGNMENT_CENTER)
	q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(q)
	return p

func _tips() -> void:
	Tips.first(get_tree(), [["promotion", _promo_btn]])
	var hs := Progress.read()   # the small one-line hints (Hints): the newest mode that is open and unexplained
	var hl: Array = []
	if Promotion.daily_open(hs):
		hl.append("daily")
	if Runs.open(hs):
		hl.append("run")
	if Events.open(hs):
		hl.append("event")
	if BossRush.open(hs):
		hl.append("bossrush")
	Hints.show(self, hl)

# ELEMENT TRIALS (Rudy, dev172): one ladder per element inside Promotion; only a hero of that
# element may fight it. Six rows: element, the hero it needs, steps cleared, and Fight.
# ELEMENT TRIALS (clean, 2026-11-10): six squares, one per element: its icon, five pips for the
# steps won, the twists of the next step, and a state pill (FIGHT in gold, or what is in the way).
# The whole square is the button.
func _etrials() -> void:
	_save = Progress.read()
	var made := _sheet("Element trials", "Bring a hero of that element. Collect shards to ascend him.", _mode_pic("trials"), _mode_tint("trials"))
	var layer: Control = made[0]
	var v: VBoxContainer = made[1]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for el in Heroes.ELEMENTS:
		var elid: String = String(el)
		var col := Heroes.element_color(elid)
		var steps := Promotion.etrial_steps(_save, elid)
		var why := Promotion.etrial_why_not(_save, elid)
		var done: bool = steps >= Promotion.ETRIAL_STEPS
		var ready: bool = why == ""
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 138)
		var nb := UIKit.box(Color(UIKit.CARD_HI, 0.55), Color(col, 0.7) if ready else Color(1, 1, 1, 0.05), 20, 1)
		for st in ["normal", "hover", "disabled"]:
			b.add_theme_stylebox_override(st, nb)
		b.add_theme_stylebox_override("pressed", UIKit.box(UIKit.CARD_HI, col, 20, 2))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var bv := VBoxContainer.new()
		bv.set_anchors_preset(Control.PRESET_FULL_RECT)
		bv.offset_left = 10.0
		bv.offset_right = -10.0
		bv.offset_top = 8.0
		bv.offset_bottom = -8.0
		bv.add_theme_constant_override("separation", 5)
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ei := TextureRect.new()
		ei.texture = UIKit.element_icon(elid)
		ei.custom_minimum_size = Vector2(30, 30)
		ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ei.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not ready and not done:
			ei.modulate = Color(1, 1, 1, 0.5)
		top.add_child(ei)
		var nl := UIKit.title(Heroes.element_name(elid), 16, UIKit.TEXT if ready or done else UIKit.SOFT)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(nl)
		bv.add_child(top)
		var pips := Control.new()
		pips.custom_minimum_size = Vector2(0, 14)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pips.draw.connect(func():
			for i in Promotion.ETRIAL_STEPS:
				var c := Vector2(7.0 + i * 18.0, 7.0)
				if i < steps:
					pips.draw_circle(c, 5.5, col)
				else:
					pips.draw_arc(c, 5.0, 0.0, TAU, 20, Color(col, 0.5), 1.5, true))
		bv.add_child(pips)
		var mid := Control.new()
		mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.add_child(mid)
		if ready:
			var mr := Promotion.mods_row(Promotion.ETRIAL_MODS[steps], 10, 16.0)
			mr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mr.clip_contents = true
			bv.add_child(mr)
		var state := PanelContainer.new()
		state.custom_minimum_size = Vector2(0, 32)
		state.mouse_filter = Control.MOUSE_FILTER_IGNORE
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if ready else Color(UIKit.CARD, 0.9), 12, Vector2(6, 0)))
		var st_text := ("FIGHT  ·  step %d" % (steps + 1)) if ready else ("Done" if done else why)
		var sl := UIKit.title(st_text, 13 if ready else 11, UIKit.GOLD_INK if ready else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		sl.clip_text = true
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		state.add_child(sl)
		bv.add_child(state)
		b.add_child(bv)
		if ready:
			var step := steps
			b.pressed.connect(func():
				if Energy.try_play(self, false):
					var s := Progress.read()
					Promotion.start_etrial(s, elid, step)
					Progress.write(s)
					UIKit.go(self, "res://battle.tscn"))
			UIKit.press_fx(b)
		else:
			b.disabled = true
		grid.add_child(b)
	v.add_child(grid)

# ---- the WEEKLY EVENT (Events, 2026-11-10) ----
# Its card opens a sheet: the week's name and what it does, the two twists, the track of ten
# rewards (taken ones ticked, the next one gold when its points are in), FIGHT and Claim.
func _play_event() -> void:
	if Energy.try_play(self, false, 99):
		_save_patch({"selected_mode": "event"})   # your best stage under the week's twists (battle event_run)
		UIKit.go(self, "res://battle.tscn")

func _event_sheet() -> void:
	_save = Progress.read()
	var th := Events.theme()
	var st := Events.state(_save)
	var col: Color = th.col
	# (menu pass 2026-12-02: the house sheet frame, lit in the week's colour; Close pinned at the foot)
	var fr := UIKit.sheet_frame(self, Callable(), Color(col, 0.8))
	var layer: Control = fr.layer
	layer.name = "EventSheet"
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 10)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(_badge(UIKit.ic(String(th.icon)), col, 58.0))
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	nv.add_theme_constant_override("separation", 2)
	nv.add_child(UIKit.label("WEEKLY EVENT  ·  %s left" % Events.left_text(), 11, UIKit.SOFT))
	nv.add_child(UIKit.title(String(th.name), 24, UIKit.TEXT))
	head.add_child(nv)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	(fr.foot as VBoxContainer).add_child(x)
	# the week's face: a band in the theme's colour with its picture, its name and the time left
	var band := PanelContainer.new()
	var bs := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.06), 20, 1)   # (one card style: colour is kept for meaning)
	bs.set_content_margin_all(12)
	band.add_theme_stylebox_override("panel", bs)
	var bandv := VBoxContainer.new()
	bandv.add_theme_constant_override("separation", 8)
	band.add_child(bandv)
	bandv.add_child(head)
	var tl := UIKit.label(String(th.text), 13, Color(0.85, 0.9, 0.97))
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bandv.add_child(tl)
	bandv.add_child(Promotion.mods_row(Array(th.mods), 12, 20.0))
	v.add_child(band)
	# where you stand this week: your points, the next reward and how far it is
	var nx := Events.next_step(_save)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 6)
	prow.add_child(UIKit.title(str(int(st.points)), 28, UIKit.TEXT))
	var of := UIKit.title("points", 14, UIKit.SOFT)
	of.size_flags_vertical = Control.SIZE_SHRINK_END
	prow.add_child(of)
	var psp := Control.new()
	psp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prow.add_child(psp)
	var nl := UIKit.label(("Reward ready" if Events.claimable(_save) else "Next:  %s  at %d" % [Progress.reward_text(nx.reward), int(nx.points)]) if not nx.is_empty() else "Every reward taken", 13, UIKit.GOLD if not nx.is_empty() else UIKit.SOFT)
	nl.size_flags_vertical = Control.SIZE_SHRINK_END
	prow.add_child(nl)
	v.add_child(prow)
	if not nx.is_empty():
		var from_p := 0 if int(st.claimed) == 0 else int(Events.TRACK[int(st.claimed) - 1].points)
		var share := clampf(float(int(st.points) - from_p) / maxf(float(int(nx.points) - from_p), 1.0), 0.0, 1.0)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(0, 8)
		bar.draw.connect(func():
			bar.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.1), 4, Vector2.ZERO), Rect2(Vector2.ZERO, bar.size))
			if share > 0.0:
				bar.draw_style_box(UIKit.pill(UIKit.GOLD if share >= 1.0 else UIKit.CYAN, 4, Vector2.ZERO), Rect2(Vector2.ZERO, Vector2(maxf(bar.size.x * share, 8.0), bar.size.y))))
		v.add_child(bar)
	# an ANOMALY week (Events.loadout): the kit everyone fights with, in one row
	var kit := Events.loadout(Events.stage(_save), th)
	if not kit.is_empty():
		var kp := PanelContainer.new()
		var ks := UIKit.box(UIKit.CARD_HI, Color(1, 1, 1, 0.06), 16, 1)
		ks.set_content_margin_all(10)
		kp.add_theme_stylebox_override("panel", ks)
		var kv := VBoxContainer.new()
		kv.add_theme_constant_override("separation", 6)
		kp.add_child(kv)
		var kh := HBoxContainer.new()
		kh.add_theme_constant_override("separation", 8)
		var chip := UIKit.chip("LOADOUT PROVIDED", UIKit.CYAN)
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kh.add_child(chip)
		var kl := UIKit.label("The same kit for everyone", 11, UIKit.SOFT)
		kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kh.add_child(kl)
		kv.add_child(kh)
		var kr := HBoxContainer.new()
		kr.add_theme_constant_override("separation", 8)
		var face := TextureRect.new()
		var fp := "res://heroes/%s/portrait.png" % Heroes.art_id(String(kit.hero))
		face.texture = load(fp) if ResourceLoader.exists(fp) else UIKit.element_icon(Heroes.element_of(String(kit.hero)))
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
			bp.custom_minimum_size = Vector2(38, 38)
			bp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			kr.add_child(bp)
		var bl := UIKit.label("Lv.%d" % int(kit.base_level), 11, UIKit.SOFT)
		bl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kr.add_child(bl)
		kv.add_child(kr)
		v.add_child(kp)
	# the track of ten
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for i in Events.TRACK.size():
		var t: Dictionary = {"points": int(Events.TRACK[i].points), "reward": Events.track_reward(i)}
		var taken: bool = i < int(st.claimed)
		var ready: bool = not taken and int(st.points) >= int(t.points)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.custom_minimum_size = Vector2(0, 74)
		var cs := UIKit.box(UIKit.GOLD if ready else UIKit.CARD_HI, Color(UIKit.CYAN, 0.6) if i == int(st.claimed) and not ready else Color(0, 0, 0, 0), 14, 1)
		cs.set_content_margin_all(4)
		cell.add_theme_stylebox_override("panel", cs)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 1)
		var ink: Color = UIKit.GOLD_INK if ready else UIKit.TEXT
		if taken:
			cv.add_child(UIKit.title("✓", 20, Color(0.44, 0.94, 0.72), HORIZONTAL_ALIGNMENT_CENTER))
			cell.modulate.a = 0.55
		else:
			var first := true
			for k in t.reward:
				var kk := String(k)
				var icon: Texture2D = UIKit.ic("ic_coin", "ui_coin") if kk == "coins" else (UIKit.ic("ic_crystal", "ui_crystal") if kk == "crystals" else (Materials.icon(kk) if Materials.is_material(kk) else Parts.icon(kk)))
				var row := UIKit.iconed(icon, UIKit.num(int(t.reward[k])), 11, ink, 18.0 if first else 14.0)
				row.alignment = BoxContainer.ALIGNMENT_CENTER
				cv.add_child(row)
				first = false
		cv.add_child(UIKit.label(str(int(t.points)), 9, Color(ink, 0.7), HORIZONTAL_ALIGNMENT_CENTER))
		cell.add_child(cv)
		grid.add_child(cell)
	v.add_child(grid)
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 8)
	var fight := UIKit.gold_button("FIGHT  ·  Stage %d" % Events.stage(_save), 18)
	fight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fight.custom_minimum_size = Vector2(0, 56)
	fight.pressed.connect(_play_event)
	act.add_child(fight)
	if Events.claimable(_save):
		var cb := UIKit.teal_button("Claim", 15)
		cb.custom_minimum_size = Vector2(110, 56)
		UIKit.dot(cb, true)
		cb.pressed.connect(func():
			var sv := Progress.read()
			var got := Events.claim_next(sv)
			if not got.is_empty():
				Progress.write(sv)
				Rewards.card(self, "Event reward", got, {"save": sv})   # MEDIUM (rewards.gd)
			layer.queue_free()
			_event_sheet())
		act.add_child(cb)
	v.add_child(act)
	# every point is also a token for the Event store (Store > Event): one tap away
	var shop := UIKit.ghost_button("Event store  ·  %d tokens" % Events.tokens(_save), 13)
	shop.name = "EventShop"
	shop.custom_minimum_size = Vector2(0, 40)
	shop.pressed.connect(func():
		get_tree().root.set_meta("store_tab", 5)   # Store > Event (store.gd TAB_NAMES, T_EVENT)
		UIKit.to_tab(self, "NavStore"))
	v.add_child(shop)

# capture hook (CAP_CALL="_dbg_event"): the weekly event sheet
func _dbg_event() -> void:
	_event_sheet()
