extends Control
# QUESTS (rebuilt 2026-11-30, Rudy: "clean that up, easier to read, more presentable... fun to scroll").
# Four tabs, each opening on a small SUMMARY card (what is ready, one gold "Claim all" when two or more
# are) and never a long list:
#   Daily       five tiles two across + the bonus pod as the sixth tile, a ring for the day, the reset clock;
#               from stage 6 two sub-tabs, Today | Week (the weekly track, Progress.weekly: goals for the whole
#               week: ten goals and a straight track with five chests, LONGEVITY-MAP.md item 7)
#   Career      sub-tabs: Heroes (a row of faces; the picked hero's quest ladder, hero_quests.gd, and under
#               it his contracts card),
#               Milestones (ready first, finished ones folded into one "Done · n" line), Repeat
#   Milestones  (the tab was named Trophies until 9 Dec; the Trophy Wall keeps that name; ids and save keys unchanged) a grid of medals; a tap opens a small sheet (a ready one is claimed by the tap)
#   Collection  category pills with counts, a track with the four rewards, a grid; a tap opens a sheet
# The RULES are not here: progress.gd (daily, career, repeat, trophies, the red dots), contracts.gd,
# codex.gd. This file only shows them. A claim never refills the page: the one card that changed is
# swapped in place, the reward flies to the wallet and the number counts up.

const NAVY := Color(0.086, 0.137, 0.227)
const TRACK := UIKit.T_TRACK
const GREEN := UIKit.T_UPGRADE

var tab := 0
var d := {}
var _list: VBoxContainer
var _tab_lists := {}               # tab -> its list (phase 2: kept in a TabPager)
var _tab_state := {}               # tab -> [_sum, _sum_make, _many_ready] of that list
var _pager: TabPager
var _wallet: HBoxContainer
var _tabs_row: HBoxContainer
var _scroll: KineticScroll
var _sum: PanelContainer          # the summary card of the open tab
var _sum_make := Callable()       # fills it again after a claim
var _wc := 0                      # the wallet as shown (it counts up after a claim)
var _wx := 0
var _wtw: Tween = null
var _career_sub := ""             # "heroes" | "milestones" | "repeat"
var _daily_sub := ""              # "today" | "week" (the weekly track); "" = pick the one with something to claim
var _bonus_week := false          # the reward card that is due is the week's prize ladder, not the daily bonus
var _book_cat := "enemies"
var _busy := false                # a "Claim all" cascade is running
var _many_ready := false          # two or more to claim in this view: "Claim all" is the gold button, the cards' own are outlines
static var _seen := {}            # bar memory for this session: a bar fills from where you last saw it

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)   # the living planet wallpaper behind the page
	d = Progress.read()
	_build()
	_fade_in_overlay()

func _build() -> void:
	# THE HEADER STAYS (size check 2026-12-03, as on Store and Heroes): Back, the title, the wallet and the tabs sit
	# above the list; only the open tab's list scrolls (the header used to scroll away with it)
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))   # the page's picture runs up behind the camera cutout; its buttons start below it
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	root.add_child(col)
	_scroll = KineticScroll.new()   # the house list: a drag scrolls from anywhere, cards and buttons included
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var lm := MarginContainer.new()   # (room above the first card for a corner chip over its edge, and below the last)
	lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm.add_theme_constant_override("margin_top", 6)
	lm.add_theme_constant_override("margin_bottom", 8)
	_scroll.set_content(lm)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_on_back_pressed)
	top.add_child(back)
	top.add_child(UIKit.screen_title("QUESTS"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_wallet = HBoxContainer.new()
	top.add_child(_wallet)
	col.add_child(top)
	# Home (and the captures) can ask for a tab and a sub-tab through metas on the tree root:
	# "quests_tab" 0 Daily, 1 Career (3, the old Repeat tab, opens Career > Repeat), 2 Milestones (the old Trophies tab), 4 Collection;
	# "quests_sub" 0 Heroes, 1 Milestones, 2 Repeat; "book_cat" = the Collection category
	var rt := get_tree().root
	var deep := rt.has_meta("book_cat") or rt.has_meta("quests_tab") or rt.has_meta("quests_sub") or rt.has_meta("quests_hero") or rt.has_meta("quests_daily")
	if rt.has_meta("quests_daily"):   # "today" | "week": Daily > Week (the "where do I get this" sheet, review of item 7)
		_daily_sub = String(rt.get_meta("quests_daily"))
		rt.remove_meta("quests_daily")
	if rt.has_meta("book_cat"):
		_book_cat = String(Codex.CATS[clampi(int(rt.get_meta("book_cat")), 0, Codex.CATS.size() - 1)])
		rt.remove_meta("book_cat")
	if rt.has_meta("quests_tab"):
		tab = int(rt.get_meta("quests_tab"))
		rt.remove_meta("quests_tab")
	if rt.has_meta("quests_sub"):
		_career_sub = String(["heroes", "milestones", "repeat"][clampi(int(rt.get_meta("quests_sub")), 0, 2)])
		rt.remove_meta("quests_sub")
	if rt.has_meta("quests_hero"):   # a hero's page asks for his ladder (gear.gd, the "Quests n/10" chip)
		_hq_hero = str(rt.get_meta("quests_hero"))
		rt.remove_meta("quests_hero")
		tab = 1
		_career_sub = "heroes"
	if tab == 3:   # no Repeat tab (Rudy, 2026-11-09): repeat quests are a sub-tab of Career
		tab = 1
		_career_sub = "repeat"
	tab = UIKit.tab_shown([0, 1, 2, 3, 4], tab, [3])
	_tabs_row = UIKit.tabs(["Daily", "Career", "Milestones", "Endless", "Collection"], _pick_tab, tab, [], [3],
		[UIKit.ic("tab_daily"), UIKit.ic("tab_career"), UIKit.ic("tab_trophies"), UIKit.ic("tab_repeat"), UIKit.ic("ic_pack")])
	col.add_child(_tabs_row)
	# THE TAB PAGES (MOTION-STANDARD.md phase 2): one list per tab side by side in a TabPager (as tall as the open
	# one: the whole page scrolls). A tab tap slides there, a sideways swipe moves them; a list is built when first
	# seen and kept, and refreshed in place when the save changed while it was away. Each list keeps its own
	# summary card and "Claim all" state (_tab_state).
	var pages := {}
	for i in [0, 1, 2, 4]:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		_tab_lists[i] = v
		pages[i] = v
	_pager = UIKit.tab_pager(_tabs_row, pages, Callable())
	lm.add_child(_pager)
	col.add_child(_scroll)
	_list = _tab_lists[tab]
	_fill("arrive")
	# where the page was, for the session: one place per tab (and Career / Collection sub-tab). Opened by a link to
	# a tab (a hero's "Quests n/10" chip, Home's trophies) it opens at the top of what it was asked for.
	if deep:
		_scroll.rekey(_place_key())
	else:
		_scroll.remember(_place_key())
	_pager.mark_fresh(tab)
	_pager.prepare = _prep_tab

# the key of the open tab's scroll place (ScrollMemory)
func _place_key() -> String:
	match tab:
		0:
			return "quests/0/" + _daily_sub if _daily_sub == "week" else "quests/0"
		1:
			return "quests/1/" + _career_sub
		4:
			return "quests/4/" + _book_cat
	return "quests/%d" % tab

# the open list's own state, kept with it while another tab is on show
func _keep_state() -> void:
	_tab_state[tab] = [_sum, _sum_make, _many_ready]

func _use_tab(i: int) -> void:
	tab = i
	_list = _tab_lists[i]
	var st: Array = _tab_state.get(i, [null, Callable(), false])
	_sum = st[0] as PanelContainer if st[0] != null and is_instance_valid(st[0]) else null
	_sum_make = st[1]
	_many_ready = bool(st[2])

# a tab was opened: the pager slides there (and has filled the list if it was new or out of date)
func _pick_tab(i: int) -> void:
	_keep_state()
	_use_tab(i)
	_scroll.rekey(_place_key())   # (the pager places the page; from here its rests are this tab's)
	_fill("tab")

# the TabPager's prepare: fill tab i's list (first time or in place), keeping the open tab's state
func _prep_tab(i: int, first: bool) -> void:
	_keep_state()
	var keep := tab
	_use_tab(i)
	_fill("prep" if first else "refresh")
	_keep_state()
	_use_tab(keep)

# `how` (Rudy 2026-11-26, "the page feels like it refreshes"): "arrive" = the page or one of its tabs was
# opened, the list rises in; "sub" = a sub-tab was switched, only what is under the sub-tab row comes in
# (from the side `dir` the new one lies on). A CLAIM never comes through here: see _swap.
# Phase 2 (TabPager): "tab" = the pager has slid to a tab: nothing is rebuilt, only the wallet, the dots and the
# tab's hint. "prep" / "refresh" = the pager fills a list (first time / in place): no entrance, no hint.
func _fill(how: String = "arrive", dir: int = 0) -> void:
	if how == "tab":
		_paint_wallet(int(d.get("coins", 0)), int(d.get("crystals", 0)))
		_dots()
		call_deferred("_tab_hint")
		return
	if how != "arrive" and how != "prep" and _scroll != null:
		_scroll.keep_across_refill()   # (the list stays where it is across the refill; on arrival it is where it was left)
	UIKit.clear(_list)
	_sum = null
	_sum_make = Callable()
	_many_ready = false
	_paint_wallet(int(d.get("coins", 0)), int(d.get("crystals", 0)))
	_dots()
	match tab:
		0:
			_daily_tab()
		1:
			_career()
		2:
			_trophies()
		_:
			_collection()
	if how == "sub" and _scroll != null:
		_scroll.rekey(_place_key())
	if how == "prep" or how == "refresh":
		return
	call_deferred("_tab_hint")
	if how == "arrive":
		UIKit.reveal(_list)
	elif how == "sub":
		UIKit.slide_under(_list, dir)

# the red dots on the four tabs (Progress.attention decides; the hidden Repeat tab's dot and a contract
# ready on a hero who is not on duty both belong to Career here)
func _dots() -> void:
	var q: Array = Array(Progress.attention(d).quests_tabs).duplicate()
	q[1] = bool(q[1]) or bool(q[3]) or _heroes_ready() > 0
	UIKit.tab_dots(_tabs_row, q)

# ------------------------------------------------------------------ small pieces

static func nice(v: float) -> String:   # 12500 -> "12,500"
	var s := str(int(v))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

# a thick progress bar that can be tweened (`frac` 0..1); `marks` = shares where a small notch sits
class Bar extends Control:
	var frac := 0.0: set = _set_frac
	var col := UIKit.CYAN
	var back := UIKit.T_TRACK
	func _set_frac(v: float) -> void:
		frac = v
		queue_redraw()
	func _draw() -> void:
		var r := int(size.y * 0.5)
		draw_style_box(UIKit.pill(back, r, Vector2.ZERO), Rect2(Vector2.ZERO, size))
		var f := clampf(frac, 0.0, 1.0)
		if f > 0.0:
			draw_style_box(UIKit.pill(col, r, Vector2.ZERO), Rect2(0.0, 0.0, maxf(size.x * f, size.y), size.y))

# a bar that fills from where this quest stood the last time it was looked at (this session) to now
func _bar(key: String, frac: float, col: Color, h: float = 10.0) -> Bar:
	var b := Bar.new()
	b.col = col
	b.custom_minimum_size = Vector2(0, h)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frac = clampf(frac, 0.0, 1.0)
	var from: float = minf(float(_seen.get(key, 0.0)), frac)
	_seen[key] = frac
	if Perf.lite() or is_equal_approx(from, frac):
		b.frac = frac
	else:
		b.frac = from
		b.ready.connect(func():
			b.create_tween().tween_property(b, "frac", frac, 0.35).set_delay(0.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT))
	return b

func _pic(tex: Texture2D, px: float, dark: bool = false) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(px, px)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dark:
		tr.modulate = Color(0.0, 0.0, 0.0, 0.55)   # a dark shape: something to find
	return tr

# a picture in a rounded navy frame (`edge` = a thin line in that colour round it)
func _pic_frame(tex: Texture2D, px: float, edge: Color = Color(0, 0, 0, 0), fill: Color = NAVY) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(px, px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UIKit.box(fill, edge, px * 0.28, 0 if edge.a <= 0.0 else 2)
	sb.set_content_margin_all(px * 0.1)
	frame.add_theme_stylebox_override("panel", sb)
	frame.add_child(_pic(tex, px * 0.72))
	return frame

func _card_box(state: String) -> StyleBoxFlat:
	var sb: StyleBoxFlat
	match state:
		"ready":
			sb = UIKit.box(Color(0.07, 0.1, 0.165, 0.97), Color(UIKit.GOLD, 0.9), 22, 2)
		"done":
			sb = UIKit.box(Color(UIKit.CARD, 0.5), Color(UIKit.T_BORDER, 0.5), 22)
		_:
			sb = UIKit.box(Color(UIKit.CARD, 0.94), UIKit.T_BORDER, 22)
	sb.set_content_margin_all(12)
	return sb

# what a reward is made of, as [picture, number, colour]
static func reward_items(reward: Dictionary) -> Array:
	var out: Array = []
	if int(reward.get("coins", 0)) > 0:
		out.append([UIKit.ic("ic_coin", "ui_coin"), int(reward.coins), UIKit.GOLD])
	if int(reward.get("crystals", 0)) > 0:
		out.append([UIKit.ic("ic_crystal", "ui_crystal"), int(reward.crystals), UIKit.CYAN])
	if int(reward.get("pilot_xp", 0)) > 0:
		out.append([UIKit.ic("q_xp"), int(reward.pilot_xp), UIKit.TEXT, " XP"])   # Luna's pilot wings; without the picture the number says "XP"
	if int(reward.get("fuel", 0)) > 0:   # earned Fuel (the first-hour career quests, 2026-12-07): the bolt of the Fuel counter
		out.append([Energy.bolt(), int(reward.fuel), Energy.COL])
	var sh = reward.get("shards", {})
	if typeof(sh) == TYPE_DICTIONARY:
		var n := 0
		for hid in sh:
			n += int(sh[hid])
		if n > 0:
			out.append([UIKit.ic("mat_shard", "ic_shard"), n, Color(0.6, 0.9, 1.0)])
	for k in Parts.all_order():
		if int(reward.get(k, 0)) > 0:
			var kp: Texture2D = Parts.icon(String(k))
			out.append([kp if kp != null else Materials.icon(String(k)), int(reward[k]), UIKit.TEXT])   # a Keycard is a material: Parts has no picture of it
	return out

# the reward as small chips: a picture and a number each
func _reward_chips(reward: Dictionary, px: float = 16.0, dim: bool = false) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for it in reward_items(reward):
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", UIKit.pill(Color(1, 1, 1, 0.07), 11, Vector2(7, 2)))
		if it[0] == null:   # pilot XP has no picture of its own (its icon read as a crystal): the number says "XP"
			var xl := UIKit.label("%s%s" % [UIKit.num(int(it[1])), String(it[3]) if it.size() > 3 else ""], 12, UIKit.TEXT)
			xl.custom_minimum_size = Vector2(0, px)
			xl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			p.add_child(xl)
		else:
			var a := UIKit.amount(it[0], int(it[1]), UIKit.TEXT, px, 12)
			a.add_theme_constant_override("separation", 3)
			p.add_child(a)
		h.add_child(p)
	if dim:
		h.modulate.a = 0.5
	return h

# a soft gold breathing on something ready to claim (nothing runs in battery saver)
func _breathe(ctl: Control) -> void:
	if Perf.lite():
		return
	ctl.ready.connect(func():
		var tw := ctl.create_tween().set_loops()
		tw.tween_property(ctl, "self_modulate", Color(1.25, 1.2, 1.05), 0.8).set_trans(Tween.TRANS_SINE)
		tw.tween_property(ctl, "self_modulate", Color.WHITE, 0.8).set_trans(Tween.TRANS_SINE))


func _paint_wallet(c: int, x: int) -> void:
	_wc = c
	_wx = x
	UIKit.clear(_wallet)
	_wallet.add_child(UIKit.wallet(c, x))

# the wallet counts up to what the save now holds
func _wallet_to(c1: int, x1: int) -> void:
	if _wtw != null and _wtw.is_valid():
		_wtw.kill()
	if Perf.lite() or (c1 == _wc and x1 == _wx):
		_paint_wallet(c1, x1)
		return
	var c0 := _wc
	var x0 := _wx
	_wtw = create_tween()
	_wtw.tween_method(func(k: float): _paint_wallet(roundi(lerpf(c0, c1, k)), roundi(lerpf(x0, x1, k))), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# A CLAIM PAID, THE REWARDS FAMILY'S SMALL WAY (sweep 2026-12-02; rewards.gd, the same as a deal, a spin or a
# purchase): coins and crystals fly from `from_ctl` to the wallet, which counts up as they land; anything else
# (pilot XP, shards, a Keycard) pops up beside it as its picture and "+n" and drifts away. Never blocks.
# (A daily bonus whose card is still to show is in the save already: the wallet stops short of its coins and
# crystals until that card closes.)
func _pay_fx(from_ctl: Control, reward: Dictionary) -> void:
	var at = size * 0.5
	if is_instance_valid(from_ctl):
		at = from_ctl
	Rewards.small(self, at, reward, {"before": {"coins": _wc, "crystals": _wx}, "paint": _paint_up,
		"after": {"coins": int(d.get("coins", 0)) - int(_bonus_due.get("coins", 0)), "crystals": int(d.get("crystals", 0)) - int(_bonus_due.get("crystals", 0))}})

# the wallet as a claim lands: it only ever counts UP (the claims of a "Claim all" land over each other)
func _paint_up(c: int, x: int) -> void:
	_paint_wallet(maxi(c, _wc), maxi(x, _wx))

# THE DAILY BONUS as a reward card (the Rewards family's MEDIUM: a milestone): the day's Keycard on the third
# claim, the all-done prize on the last. It waits until the claims that paid it have landed ("Claim all" too).
var _bonus_due := {}
func _bonus_soon() -> void:
	if _bonus_due.is_empty() or not is_inside_tree():
		return
	get_tree().create_timer(0.05 if Perf.lite() else 0.6).timeout.connect(_show_bonus)

func _show_bonus() -> void:
	if _bonus_due.is_empty() or not is_inside_tree():
		return
	var bonus := _bonus_due
	_bonus_due = {}
	var n := _daily_n(d, "claimed")
	var head := "Daily bonus"
	var sub := ("All %d done today" if n >= _daily_n(d, "ids") else "%d done today") % n
	if _bonus_week:   # the week's prize ladder (Progress.WEEKLY_LADDER)
		_bonus_week = false
		var wn := Progress.weekly_claimed_n(d)
		head = "Week prize"
		sub = ("All %d done this week" if wn >= Progress.WEEKLY.size() else "%d done this week") % wn
	Rewards.card(self, head, bonus, {"save": d, "pic": UIKit.ic("chest_open", "ic_gift"),
		"sub": sub,
		"on_close": func():
			if is_inside_tree():   # the coins and crystals of the card fly to the wallet: it counts up to the save
				get_tree().create_timer(0.0 if Perf.lite() else 0.5).timeout.connect(func():
					if is_inside_tree():
						_wallet_to(maxi(int(d.get("coins", 0)), _wc), maxi(int(d.get("crystals", 0)), _wx)))})

func _dbg_bonus() -> void:   # captures: the daily bonus card as the last claim of a day shows it (nothing is written)
	_bonus_due = Rewards.sum([Progress.DAILY_ALL_BONUS])
	_show_bonus()

# how many of today's daily quests are claimed ("claimed") or drawn ("ids"), as Progress.claim_daily counts them
static func _daily_n(save: Dictionary, key: String) -> int:
	var dl = save.get("daily", {})
	if not (dl is Dictionary):
		return 0
	var a = dl.get(key, [])
	return a.size() if a is Array else 0

# ONE card changed: the fresh one takes its place (same spot, same height, no refill, no jump)
func _swap(old: Control, fresh: Control) -> void:
	if not is_instance_valid(old) or old.get_parent() == null:
		return
	var box := old.get_parent()
	var at := old.get_index()
	fresh.custom_minimum_size.y = maxf(fresh.custom_minimum_size.y, old.size.y)
	box.remove_child(old)
	old.queue_free()
	box.add_child(fresh)
	box.move_child(fresh, at)
	UIKit.pulse(fresh, 1.03)

# after any claim: the dots and the summary card catch up (in place)
func _after_claim() -> void:
	_dots()
	_daily_sub_dots()
	if _sum != null and is_instance_valid(_sum) and _sum_make.is_valid():
		for c in _sum.get_children():
			_sum.remove_child(c)
			c.queue_free()
		_sum.add_child(_sum_make.call())

# The summary card every tab opens on. `make` builds its inside (called again after each claim).
func _summary(make: Callable) -> void:
	_sum = PanelContainer.new()
	var sb := UIKit.box(Color(UIKit.CARD, 0.96), Color(UIKit.CYAN, 0.16), 24)
	sb.set_content_margin_all(14)
	_sum.add_theme_stylebox_override("panel", sb)
	_sum.custom_minimum_size = Vector2(0, 96)
	_sum_make = make
	_sum.add_child(make.call())
	_list.add_child(_sum)

# the usual inside of a summary: [a picture or ring] title + one line (+ a bar), and on the right the
# gold "Claim all" when two or more are ready (one ready = a small gold note; the card itself is the button)
func _sum_row(left: Control, title: String, line: String, frac: float, ready: int, bar_key: String = "") -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	if left != null:
		h.add_child(left)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 5)
	v.add_child(UIKit.title(title, 19, UIKit.TEXT))
	if line != "":
		var ll := UIKit.label(line, 12, UIKit.SOFT)
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(ll)
	if frac >= 0.0:
		v.add_child(_bar(bar_key, frac, UIKit.CYAN, 8.0))
	h.add_child(v)
	if ready >= 2:
		var b := UIKit.gold_button("Claim all", 15)
		b.custom_minimum_size = Vector2(112, 52)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(_claim_all)
		var n := UIKit.title(str(ready), 12, UIKit.GOLD_INK, HORIZONTAL_ALIGNMENT_CENTER)
		n.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		n.position = Vector2(-26, 2)
		n.size = Vector2(22, 16)
		n.modulate.a = 0.7
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(n)
		h.add_child(b)
	elif ready == 1:
		var c := UIKit.chip("1 ready", UIKit.GOLD)
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(c)
	return h

# every card on the page that can be claimed now, top to bottom
func _ready_cards() -> Array:
	var out: Array = []
	var walk: Array = [_list]
	while not walk.is_empty():
		var n: Node = walk.pop_front()
		if n.has_meta("claim") and not n.is_queued_for_deletion():
			out.append(n)
			continue
		for c in n.get_children():
			walk.append(c)
	return out

# "Claim all": the ready cards pay out one after the other, quickly, each in its place
func _claim_all() -> void:
	if _busy:
		return
	var cards := _ready_cards()
	if cards.is_empty():
		return
	_busy = true
	for c in cards:
		if is_instance_valid(c) and c.has_meta("claim"):
			var f: Callable = c.get_meta("claim")
			f.call()
			if not Perf.lite() and is_inside_tree():
				await get_tree().create_timer(0.11).timeout
	_busy = false
	_after_claim()
	_bonus_soon()

# one friendly line and a way on, for a view with nothing in it yet
func _empty(text: String, go_text: String, on_go: Callable) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _card_box("done"))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := UIKit.label(text, 13, UIKit.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	if go_text != "":
		var b := UIKit.teal_button(go_text, 13)
		b.custom_minimum_size = Vector2(84, 40)
		b.pressed.connect(on_go)
		h.add_child(b)
	p.add_child(h)
	_list.add_child(p)

# ------------------------------------------------------------------ what a task looks like

# a picture for each kind of task (pictures that are already in the game; nothing is drawn here)
static func stat_pic(stat: String, _goal: float = 0.0) -> Texture2D:
	var path := ""
	match stat:
		"kills":
			path = "res://enemies/scout.png"
		"kills_diver":
			path = "res://enemies/diver.png"
		"kills_spitter":
			path = "res://enemies/spitter.png"
		"bosses", "bosses_any":
			path = "res://enemies/hive_mother.png"
		"gems":
			path = "res://icons/gem_xp.png"
		"cards":
			path = "res://cards/pic_burst_fire.png"
		"stars":
			path = "res://icons/q_star.png" if ResourceLoader.exists("res://icons/q_star.png") else "res://talents/node_lit.png"
		"chests":
			return UIKit.ic("ic_chest_u", "chest_closed")
		"mode_fights":
			return UIKit.ic("modes_planet", "ic_trial")
		"turret_upgrades":
			return Base.pic("shield_gen")
	if path != "" and ResourceLoader.exists(path):
		return load(path)
	# Luna's quest icons (LUNA-BRIEF-lab-and-quest-icons.md); the borrowed one each replaced stays behind it
	var want: String = {"daily_claimed": "tab_daily", "stages": "q_stage", "best_stage": "q_stage", "planets": "q_stage", "perfect": "q_perfect", "seconds": "q_clock",
		"hours": "q_clock", "upgrades": "st_atk", "merges": "ic_core", "pilot_level": "q_xp", "stars": "q_star", "buildings": "ic_base", "hero_level": "st_atk"}.get(stat, "ic_rank")
	return UIKit.ic(want, String({"q_stage": "ic_trial", "q_perfect": "st_def", "q_clock": "tab_daily", "q_star": "ic_trial"}.get(want, "ic_rank")))

# short names (four words at most) where the rule's own text is long
const SHORT := {
	"d_perfect1": "Win with 3 stars", "d_time10": "Fight 10 minutes", "d_boss1": "Beat a boss", "d_turret1": "Upgrade the base",
	"d_merge1": "Refine parts", "d_divers10": "Down 10 Divers", "d_cards8": "Pick 8 cards", "d_spitters15": "Destroy 15 Spitters",
	"c_planet1": "Finish Hive World", "c_planet2": "Finish Scrap Belt", "c_planet3": "Finish Magma World",
	"c_level5": "Pilot level 5", "c_level10": "Pilot level 10",
	"c_win3": "Win 3 stages", "c_build1": "Build a building", "c_hero5": "Hero to Lv.5",   # (the first-hour career quests: they pay Fuel)
}
static func short_title(def: Dictionary) -> String:
	return String(SHORT.get(String(def.get("id", "")), String(def.get("text", ""))))

# "3 / 10" (time tasks count minutes, not seconds)
static func count_text(stat: String, progress: float, goal: float) -> String:
	if stat == "seconds":
		return "%d / %d min" % [int(minf(progress, goal) / 60.0), int(goal / 60.0)]
	return "%s / %s" % [nice(minf(progress, goal)), nice(goal)]

# The task dictionaries the cards are built from:
#   {key, title, tex, progress, goal, reward, state "go" | "ready" | "done", stat, badge, claim, fresh}
# claim = does the save work and returns whether it paid (bool); fresh = the same task read again after the claim.
func _daily_task(id: String) -> Dictionary:
	for m in Progress.daily(d):
		if String(m.def.id) == id:
			return {"key": "d:" + id, "title": short_title(m.def), "tex": stat_pic(String(m.def.stat), float(m.def.goal)), "progress": float(m.progress), "goal": float(m.def.goal),
				"reward": m.def.reward, "state": "done" if m.claimed else ("ready" if m.done else "go"), "stat": String(m.def.stat), "badge": "",
				"claim": _claim_daily_q.bind(id), "fresh": func() -> Dictionary: return _daily_task(id)}
	return {}

func _career_task(id: String) -> Dictionary:
	for m in Progress.career(d):
		if String(m.def.id) == id:
			return {"key": "c:" + id, "title": short_title(m.def), "tex": stat_pic(String(m.def.stat), float(m.def.goal)), "progress": float(m.progress), "goal": float(m.def.goal),
				"reward": m.def.reward, "state": "done" if m.claimed else ("ready" if m.done else "go"), "stat": String(m.def.stat), "badge": "",
				"claim": _claim_career_q.bind(id), "fresh": func() -> Dictionary: return _career_task(id)}
	return {}

func _repeat_task(id: String) -> Dictionary:
	for m in Progress.repeat(d):
		if String(m.def.id) == id:
			return {"key": "r:%s:%d" % [id, int(m.lv)], "title": String(m.text), "tex": stat_pic(String(m.def.stat), float(m.goal)), "progress": float(m.progress), "goal": float(m.goal),
				"reward": m.reward, "state": "ready" if m.done else "go", "stat": String(m.def.stat), "badge": "Lv.%d" % int(m.lv),
				"claim": _claim_repeat_q.bind(id, int(m.lv)), "fresh": func() -> Dictionary: return _repeat_task(id)}
	return {}

# the claims: each does the save work and says whether it PAID (false when the day or week rolled over between the
# page being built and the tap: the task is then a fresh, un-done one, and nothing may fly to the wallet)
func _claim_daily_q(id: String) -> bool:
	d = Progress.claim_daily(id)
	var dl = d.get("daily", {})
	return typeof(dl) == TYPE_DICTIONARY and Array((dl as Dictionary).get("claimed", [])).has(id)

func _claim_career_q(id: String) -> bool:
	d = Progress.claim_career(id)
	return Array(d.get("career_claimed", [])).has(id)

func _claim_repeat_q(id: String, lv0: int) -> bool:
	d = Progress.claim_repeat(id)
	for m in Progress.repeat(d):
		if String(m.def.id) == id:
			return int(m.lv) > lv0
	return false

# press Claim on a task card: pay, fly, and the card settles where it is
func _claim_task(card: Control, t: Dictionary, tile: bool) -> void:
	if not is_instance_valid(card) or not card.has_meta("claim"):
		return
	card.remove_meta("claim")
	var dn0 := _daily_n(d, "claimed")
	var claim: Callable = t.claim
	var r: Variant = claim.call()
	var paid: bool = typeof(r) == TYPE_BOOL and bool(r)   # false: the day / week turned since the page was built, nothing paid
	var got: Dictionary = (t.reward as Dictionary).duplicate()
	if String(t.key).begins_with("d:"):   # the third daily claim also pays the day's Keycard, the last one the all-done prize (Progress.claim_daily): a reward card says so, and the bonus tile wakes
		var dn := _daily_n(d, "claimed")
		if dn > dn0:
			var bonus := {}
			if dn == Progress.DAILY_KEY_AT:
				bonus = Rewards.sum([bonus, Progress.DAILY_KEY])
			if dn == _daily_n(d, "ids"):
				bonus = Rewards.sum([bonus, Progress.DAILY_ALL_BONUS])
			if not bonus.is_empty():
				_bonus_due = Rewards.sum([_bonus_due, bonus])
		var bt := _list.find_child("DailyBonus", true, false)
		if bt != null:
			_swap(bt, _bonus_tile())
	if paid:
		_pay_fx(card, got)
	var fresh: Callable = t.fresh
	var t2: Dictionary = fresh.call()
	if not t2.is_empty():
		_swap(card, _task_tile(t2) if tile else _task_card(t2))
	if not _busy:
		_after_claim()
		_bonus_soon()

# the button at the end of a card or tile: gold Claim, a quiet Go, or a tick
func _task_button(t: Dictionary, card: Control, tile: bool) -> Control:
	var state := String(t.state)
	if state == "done":
		var l := UIKit.title("Done", 12, GREEN, HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(56, 0)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l.modulate.a = 0.8
		return l
	var b: Button
	if state == "ready":
		if _many_ready:   # "Claim all" is the one gold button of the view: the cards' own are outlines
			b = UIKit.ghost_button("Claim", 14)
			b.add_theme_font_override("font", UIKit.title_font())
			var gb := UIKit.box(Color(UIKit.GOLD, 0.08), Color(UIKit.GOLD, 0.75), 14)
			for st in ["normal", "hover"]:
				b.add_theme_stylebox_override(st, gb)
			for fc in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(fc, UIKit.GOLD)
		else:
			b = UIKit.gold_button("Claim", 14)
			for band in b.get_children():   # the kit sheen leaves a pale sliver in the corner of a button this narrow: off here
				if band is Control:
					(band as Control).visible = false
		b.pressed.connect(func(): _claim_task(card, t, tile))
	else:
		b = UIKit.teal_button("Go", 13)
		var stat := String(t.stat)
		b.pressed.connect(func(): _go(stat))
	b.custom_minimum_size = Vector2(64, 44) if tile else Vector2(72, 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b

func _bar_row(t: Dictionary, h: float) -> HBoxContainer:
	var state := String(t.state)
	var goal := maxf(float(t.goal), 1.0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var colr: Color = GREEN if state == "done" else (UIKit.GOLD if state == "ready" else UIKit.CYAN)
	row.add_child(_bar(String(t.key), float(t.progress) / goal, colr, h))
	row.add_child(UIKit.title(count_text(String(t.stat), float(t.progress), goal), 12, UIKit.TEXT if state != "done" else UIKit.SOFT))
	return row

# a task as a full-width CARD: picture, short name (+ a level badge), a thick bar with n / m at its end,
# the reward as chips, the button
func _task_card(t: Dictionary) -> Control:
	var state := String(t.state)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _card_box(state))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(_pic_frame(t.tex, 56.0))
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 6)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	var name_l := UIKit.label(String(t.title), 15, UIKit.TEXT if state != "done" else UIKit.SOFT)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.clip_text = true
	head.add_child(name_l)
	if String(t.badge) != "":
		head.add_child(UIKit.chip(String(t.badge), UIKit.CYAN))
	body.add_child(head)
	body.add_child(_bar_row(t, 10.0))
	var chips := _reward_chips(t.reward, 16.0, state == "done")
	body.add_child(chips)
	row.add_child(body)
	row.add_child(_task_button(t, p, false))
	p.add_child(row)
	if state == "ready":
		p.set_meta("claim", func(): _claim_task(p, t, false))
		_breathe(p)
	elif state == "done":
		p.modulate.a = 0.75
	return p

# the same task as a square-ish TILE (Daily, two across)
func _task_tile(t: Dictionary) -> Control:
	var state := String(t.state)
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", _card_box(state))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(_pic_frame(t.tex, 46.0))
	var name_l := UIKit.label(String(t.title), 14, UIKit.TEXT if state != "done" else UIKit.SOFT)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.max_lines_visible = 2
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_l.add_theme_constant_override("line_spacing", -2)
	head.add_child(name_l)
	v.add_child(head)
	v.add_child(_bar_row(t, 10.0))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 6)
	var chips := _reward_chips(t.reward, 15.0, state == "done")
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(chips)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(fsp)
	foot.add_child(_task_button(t, p, true))
	foot.custom_minimum_size = Vector2(0, 36)
	v.add_child(foot)
	p.add_child(v)
	if state == "ready":
		p.set_meta("claim", func(): _claim_task(p, t, true))
		_breathe(p)
	elif state == "done":
		p.modulate.a = 0.7
	return p

# a finished task as one slim line (inside an opened "Done" group)
func _slim_row(t: Dictionary, done: bool = true) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.add_child(_pic(t.tex, 22.0))
	var l := UIKit.label(String(t.title), 13, UIKit.SOFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if not done:
		h.add_child(UIKit.title(count_text(String(t.stat), float(t.progress), float(t.goal)), 11, UIKit.SOFT))
	h.add_child(_reward_chips(t.reward, 13.0, done))
	return h

# finished tasks folded into ONE slim line, "Done · 12"; a tap opens and shuts it in place
func _done_group(tasks: Array, word: String = "Done", col: Color = GREEN, make: Callable = Callable()) -> Control:
	var p := PanelContainer.new()
	p.name = word + "Group"
	var sb := UIKit.box(Color(UIKit.CARD, 0.5), Color(UIKit.T_BORDER, 0.5), 18)
	sb.set_content_margin_all(0)
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var head := TapButton.new()
	head.flat = true
	head.custom_minimum_size = Vector2(0, 40)
	head.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var hr := HBoxContainer.new()
	hr.set_anchors_preset(Control.PRESET_FULL_RECT)
	hr.offset_left = 14
	hr.offset_right = -14
	hr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tl := UIKit.title("%s  ·  %d" % [word, tasks.size()], 13, col)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.modulate.a = 0.85
	hr.add_child(tl)
	var arrow := UIKit.label("Show", 12, UIKit.SOFT)
	hr.add_child(arrow)
	head.add_child(hr)
	v.add_child(head)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	inner.visible = false
	var pad := MarginContainer.new()
	for m in ["margin_left", "margin_right"]:
		pad.add_theme_constant_override(m, 14)
	pad.add_theme_constant_override("margin_bottom", 12)
	pad.visible = false
	pad.add_child(inner)
	v.add_child(pad)
	head.pressed.connect(func():
		if inner.get_child_count() == 0:
			for t in tasks:
				inner.add_child(make.call(t) if make.is_valid() else _slim_row(t, word == "Done"))
		pad.visible = not pad.visible
		inner.visible = pad.visible
		arrow.text = "Hide" if pad.visible else "Show"
		if pad.visible:
			UIKit.swap_in(inner, 0, 6.0))
	p.add_child(v)
	return p

# ------------------------------------------------------------------ DAILY

# a ring cut in as many pieces as there are tasks today: cyan = claimed, gold = ready, dark = to do
class Ring extends Control:
	var states: Array = []   # "done" | "ready" | "go"
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 5.0
		var n := maxi(states.size(), 1)
		var gap := 0.16
		for i in n:
			var a0 := -PI * 0.5 + TAU * float(i) / float(n) + gap * 0.5
			var a1 := -PI * 0.5 + TAU * float(i + 1) / float(n) - gap * 0.5
			var st := String(states[i]) if i < states.size() else "go"
			var col: Color = UIKit.CYAN if st == "done" else (UIKit.GOLD if st == "ready" else UIKit.T_TRACK)
			draw_arc(c, r, a0, a1, 14, col, 7.0, true)

# seconds to the next day's tasks (the day turns at midnight UTC, like Progress.today)
static func reset_text() -> String:
	var left := 86400 - (int(Time.get_unix_time_from_system()) % 86400)
	var h := left / 3600
	var m := (left % 3600) / 60
	return "New tasks in %d h %d min" % [h, m] if h > 0 else "New tasks in %d min" % maxi(m, 1)

func _daily_sum() -> Control:
	var ms := Progress.daily(d)
	var claimed := 0
	var ready := 0
	var ring := Ring.new()
	ring.custom_minimum_size = Vector2(68, 68)
	ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for m in ms:
		ring.states.append("done" if m.claimed else ("ready" if m.done else "go"))
		if m.claimed:
			claimed += 1
		elif m.done:
			ready += 1
	var num := UIKit.title("%d/%d" % [claimed, ms.size()], 17, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	num.set_anchors_preset(Control.PRESET_FULL_RECT)
	num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ring.add_child(num)
	var all_done: bool = claimed >= ms.size() and not ms.is_empty()
	var row := _sum_row(ring, "All done!" if all_done else "Today", "See you tomorrow." if all_done else "", -1.0, ready)
	# the reset clock, kept right by a slow timer (nothing runs per frame)
	var v: VBoxContainer = row.get_child(1)
	var clock := UIKit.iconed(UIKit.ic("q_clock", "tab_daily"), reset_text(), 12, UIKit.SOFT, 16.0)
	clock.modulate.a = 0.9
	v.add_child(clock)
	var tm := Timer.new()
	tm.wait_time = 20.0
	tm.autostart = true
	tm.timeout.connect(func():
		for ch in clock.get_children():
			if ch is Label:
				(ch as Label).text = reset_text())
	clock.add_child(tm)
	return row

# the sixth tile: the bonus pod that the fifth claim opens (it pays by itself)
func _bonus_tile() -> Control:
	var ms := Progress.daily(d)
	var claimed := 0
	for m in ms:
		if m.claimed:
			claimed += 1
	var paid: bool = not ms.is_empty() and claimed >= ms.size()
	var key_step: bool = claimed < Progress.DAILY_KEY_AT   # its first step: the day's Keycard (REVIEW-pods.md), then the all-done bonus
	var goal_n: int = Progress.DAILY_KEY_AT if key_step else ms.size()
	var t := {"key": "d:bonus", "title": ("%d done" if key_step else "All %d done") % goal_n, "tex": UIKit.ic("chest_open" if paid else "chest_closed", "ic_gift"),
		"progress": float(claimed), "goal": float(goal_n), "reward": Progress.DAILY_KEY if key_step else Progress.DAILY_ALL_BONUS, "state": "done" if paid else "go", "stat": "", "badge": ""}
	var p := PanelContainer.new()
	p.name = "DailyBonus"
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := _card_box("go")
	sb.set_content_margin_all(12)
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(_pic_frame(t.tex, 46.0, Color(0, 0, 0, 0), Color(0.12, 0.11, 0.26)))
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.add_theme_constant_override("separation", 0)
	hv.add_child(UIKit.title("BONUS", 12, UIKit.SOFT))
	hv.add_child(UIKit.label(String(t.title), 14, UIKit.TEXT))
	head.add_child(hv)
	v.add_child(head)
	v.add_child(_bar_row(t, 10.0))
	var foot := HBoxContainer.new()
	foot.custom_minimum_size = Vector2(0, 36)
	var chips := _reward_chips(t.reward, 15.0, false)
	chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(chips)
	if paid:
		var l := UIKit.title("Paid", 12, GREEN)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		foot.add_child(l)
	v.add_child(foot)
	p.add_child(v)
	return p

func _daily() -> void:
	var ready_n := 0
	for m0 in Progress.daily(d):
		if m0.done and not m0.claimed:
			ready_n += 1
	_many_ready = ready_n >= 2
	_summary(_daily_sum)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for m in Progress.daily(d):
		grid.add_child(_task_tile(_daily_task(String(m.def.id))))
	grid.add_child(_bonus_tile())
	_list.add_child(grid)

# ------------------------------------------------------------------ DAILY > WEEK (LONGEVITY-MAP.md item 7)
# The Daily tab: Today (as before) and, once the weekly track is open (Progress.weekly_open), a Week sub-tab. Its
# ready goals light the SAME Daily tab dot (Progress.attention); the sub-tabs carry their own small dots.
func _daily_tab() -> void:
	if not Progress.weekly_open(d):
		_daily_sub = "today"
		_daily()
		return
	if _daily_sub != "today" and _daily_sub != "week":   # open on the one with something to claim (today first)
		_daily_sub = "week" if _today_ready() == 0 and Progress.weekly_ready(d) > 0 else "today"
	var subs := ["today", "week"]
	var row := UIKit.sub_tabs(["Today", "Week"], subs.find(_daily_sub), func(i: int):
		var was := subs.find(_daily_sub)
		_daily_sub = String(subs[i])
		_fill("sub", signi(i - was)), [_today_ready() > 0, Progress.weekly_ready(d) > 0])
	row.name = "DailySubs"
	_list.add_child(row)
	if _daily_sub == "week":
		_weekly()
	else:
		_daily()

func _today_ready() -> int:
	var n := 0
	for m in Progress.daily(d):
		if m.done and not m.claimed:
			n += 1
	return n

func _daily_sub_dots() -> void:
	var row := _list.get_node_or_null("DailySubs") if _list != null else null
	if row != null:
		UIKit.tab_dots(row, [_today_ready() > 0, Progress.weekly_ready(d) > 0])

# "New week in 3 d 4 h" (the week turns on Monday 00:00 UTC, Progress.week)
static func week_reset_text() -> String:
	var left := maxi(Progress.week_left_s(), 60)
	var dd := left / 86400
	var h := (left % 86400) / 3600
	if dd > 0:
		return "New week in %d d %d h" % [dd, h]
	return "New week in %d h %d min" % [h, maxi((left % 3600) / 60, 1)]

func _weekly_task(id: String) -> Dictionary:
	for m in Progress.weekly(d):
		if String(m.def.id) == id:
			return {"key": "w:" + id, "title": short_title(m.def), "tex": stat_pic(String(m.def.stat), float(m.def.goal)), "progress": float(m.progress), "goal": float(m.def.goal),
				"reward": m.def.reward, "state": "done" if m.claimed else ("ready" if m.done else "go"), "stat": String(m.def.stat), "badge": "",
				"claim": _claim_week_goal.bind(id), "fresh": func() -> Dictionary: return _weekly_task(id)}
	return {}

# a week goal's claim (the save work only; _claim_task does the rest). Returns whether the goal paid: a week that
# turned (Monday 00:00 UTC) between the page being built and the tap pays nothing, and nothing may fly.
func _claim_week_goal(id: String) -> bool:
	var s := Progress.read()
	var paid := Progress.claim_weekly_in(s, id)
	Progress.write(s)
	d = s
	if not paid.is_empty():   # a ladder step paid: its reward card comes once the claims have landed
		_bonus_due = Rewards.sum([_bonus_due, paid])
		_bonus_week = true
	var w = s.get("weekly", {})
	return typeof(w) == TYPE_DICTIONARY and Array((w as Dictionary).get("claimed", [])).has(id)

# THE WEEK TRACK (Rudy 2026-12-05: "10 weekly goals and 5 chests on a straight track"; REVIEW-week-track.md). One
# card on top of the Week view (it is the view's summary card, built again after each claim): "Week prizes · n / 10"
# and the time to the new week, then ONE straight bar with a notch per goal, filled up to the goals claimed, and the
# five chests of Progress.WEEKLY_LADDER sitting ON it (a little bigger along the bar, all centred on the same line),
# each with what it holds on one line under it. A chest the ready goals will open glows and shakes softly; a paid one
# is open with a tick. A claim fills the bar to its notch with a short glow at the head (none in battery saver).
# Pictures already in the game (chest_closed / chest_open, the page's own); nothing drawn but the bar and the tick.
class WeekTrack extends Control:
	const SIZES := [34.0, 38.0, 42.0, 46.0, 52.0]   # the chests along the bar, smallest first
	const RAIL_H := 8.0
	const TOP := 2.0
	const ROW_H := 18.0
	var total := 10
	var done_n := 0
	var ats: Array = []
	var states: Array = []   # "paid" | "ready" | "shut", one a chest
	var chests: Array = []   # TextureRect, one a chest
	var rows: Array = []     # the reward line under each chest
	var lit := UIKit.CYAN
	var frac := 0.0: set = _set_frac
	var glow := 0.0: set = _set_glow

	func _set_frac(v: float) -> void:
		frac = v
		queue_redraw()

	func _set_glow(v: float) -> void:
		glow = v
		queue_redraw()

	func cy() -> float:
		return TOP + float(SIZES[-1]) * 0.5

	func x0() -> float:
		return 8.0

	func x1() -> float:   # room on the right for the last chest's reward line
		return size.x - 40.0

	func gx(i: float) -> float:
		return lerpf(x0(), x1(), i / float(maxi(total, 1)))

	func height() -> float:
		return TOP + float(SIZES[-1]) + 6.0 + ROW_H

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_place()

	func _place() -> void:
		for k in chests.size():
			var c: Control = chests[k]
			var s: float = float(SIZES[mini(k, SIZES.size() - 1)])
			c.size = Vector2(s, s)
			c.position = Vector2(gx(float(ats[k])) - s * 0.5, cy() - s * 0.5)
			c.pivot_offset = Vector2(s * 0.5, s * 0.75)
			for t in c.get_children():
				(t as Control).position = Vector2(s - 15.0, s - 15.0)
			var r: Control = rows[k]
			var rw: float = r.get_combined_minimum_size().x
			r.size = Vector2(rw, ROW_H)
			r.position = Vector2(clampf(gx(float(ats[k])) - rw * 0.5, 0.0, maxf(size.x - rw, 0.0)), TOP + float(SIZES[-1]) + 6.0)

	func _draw() -> void:
		var a := x0()
		var b := x1()
		var y := cy()
		var hh := RAIL_H * 0.5
		draw_style_box(UIKit.pill(UIKit.T_TRACK, int(hh), Vector2.ZERO), Rect2(a, y - hh, b - a, RAIL_H))
		var f := clampf(frac, 0.0, 1.0)
		if f > 0.0:
			var w := maxf((b - a) * f, RAIL_H)
			draw_style_box(UIKit.pill(lit, int(hh), Vector2.ZERO), Rect2(a, y - hh, w, RAIL_H))
			if w > 8.0:   # a lit edge along the top of the fill (no flat bar)
				draw_style_box(UIKit.pill(Color(1, 1, 1, 0.28), 1, Vector2.ZERO), Rect2(a + 3.0, y - hh + 1.0, w - 6.0, 2.0))
		for i in range(1, total + 1):   # a notch a goal (the even ones sit under the chests)
			var p := Vector2(gx(float(i)), y)
			draw_circle(p, 4.0, Color(0.03, 0.05, 0.1, 0.9))
			draw_circle(p, 2.6, Color(1, 1, 1, 0.95) if i <= done_n else Color(1, 1, 1, 0.22))
		for k in chests.size():   # a chest the ready goals will open: a soft gold pool behind it
			if String(states[k]) == "ready":
				var cp := Vector2(gx(float(ats[k])), y)
				var s: float = float(SIZES[mini(k, SIZES.size() - 1)])
				draw_circle(cp, s * 0.78, Color(UIKit.GOLD, 0.07))
				draw_circle(cp, s * 0.58, Color(UIKit.GOLD, 0.13))
		if glow > 0.0:   # the head of the fill flashes as it lands on its notch
			var hp := Vector2(a + (b - a) * f, y)
			draw_circle(hp, 14.0, Color(lit, 0.22 * glow))
			draw_circle(hp, 7.0, Color(1, 1, 1, 0.55 * glow))

# a small green tick on a paid chest
class Tick extends Control:
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		draw_circle(c, r, Color(0.03, 0.05, 0.1, 0.9))
		draw_circle(c, r - 1.5, UIKit.T_UPGRADE)
		var k := r / 7.0
		draw_polyline(PackedVector2Array([c + Vector2(-3.4, 0.2) * k, c + Vector2(-0.9, 2.8) * k, c + Vector2(3.6, -2.6) * k]), Color(0.05, 0.09, 0.16), 2.2, true)

# a number for a narrow place: 600, 1.5k, 12k
static func tiny_num(v: int) -> String:
	if v >= 10000:
		return "%dk" % int(v / 1000.0)
	if v >= 1000:
		return ("%dk" % int(v / 1000.0)) if v % 1000 == 0 else "%.1fk" % (v / 1000.0)
	return str(v)

# what a chest holds, on one line: small pictures and numbers, no pills (a fifth of the card is narrow)
func _tiny_reward(reward: Dictionary, dim: bool) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for it in reward_items(reward):
		var one := HBoxContainer.new()
		one.add_theme_constant_override("separation", 2)
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var txt := tiny_num(int(it[1]))
		if it[0] != null:
			var pic := _pic(it[0], 15.0)
			pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			one.add_child(pic)
		elif it.size() > 3:
			txt += String(it[3])
		var col: Color = it[2]
		var l := UIKit.title(txt, 11, col)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		one.add_child(l)
		h.add_child(one)
	if dim:
		h.modulate.a = 0.5
	return h

# the inside of the Week view's top card (built again after each claim: _summary / _after_claim)
func _week_track() -> Control:
	var ms := Progress.weekly(d)
	var total := ms.size()
	var n := Progress.weekly_claimed_n(d)
	var ready := 0
	for m in ms:
		if m.done and not m.claimed:
			ready += 1
	var paid := Progress.weekly_paid(d)
	var all_done: bool = total > 0 and n >= total
	var v := VBoxContainer.new()
	v.name = "WeekLadder"
	v.add_theme_constant_override("separation", 10)
	# the head: "Week prizes · n / 10" and the time to the new week
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.add_child(UIKit.title("Week done" if all_done else "Week prizes", 15, GREEN if all_done else UIKit.TEXT))
	head.add_child(UIKit.title("·  %d / %d" % [mini(n, total), total], 15, GREEN if all_done else UIKit.CYAN))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(sp)
	var clock := UIKit.iconed(UIKit.ic("q_clock", "tab_daily"), week_reset_text(), 12, UIKit.SOFT, 16.0)
	clock.name = "WeekClock"
	clock.modulate.a = 0.9
	head.add_child(clock)
	var tm := Timer.new()
	tm.wait_time = 30.0
	tm.autostart = true
	tm.timeout.connect(func():
		for ch in clock.get_children():
			if ch is Label:
				(ch as Label).text = week_reset_text())
	clock.add_child(tm)
	v.add_child(head)
	# the track
	var t := WeekTrack.new()
	t.name = "WeekTrack"
	t.total = maxi(total, 1)
	t.done_n = mini(n, total)
	t.lit = UIKit.GOLD if all_done else UIKit.CYAN
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size = Vector2(0, t.height())
	for i in Progress.WEEKLY_LADDER.size():
		var st: Dictionary = Progress.WEEKLY_LADDER[i]
		var at := int(st.at)
		var state := "paid" if i < paid else ("ready" if n + ready >= at else "shut")
		t.ats.append(at)
		t.states.append(state)
		var pic := _pic(UIKit.ic("chest_open" if state == "paid" else "chest_closed", "ic_gift"), 0.0)
		pic.custom_minimum_size = Vector2.ZERO
		pic.name = "Chest%d" % at
		if state == "paid":
			var tick := Tick.new()
			tick.size = Vector2(16, 16)
			tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pic.add_child(tick)
		elif state == "ready":   # it shakes softly now and then: claim the goals to open it (an ambient loop: never in battery saver or with "Remove animations")
			var clock_s := [0.0]
			var shake := func(dt: float) -> void:
				if not is_instance_valid(pic):
					return
				clock_s[0] = fmod(float(clock_s[0]) + dt, 1.9)
				var u: float = float(clock_s[0]) - 1.5   # 0.4 s of shake every 1.9 s
				pic.rotation = 0.0 if u < 0.0 else 0.085 * sin(u * 34.0) * (1.0 - u / 0.4)
			var rest := func() -> void:
				if is_instance_valid(pic):
					pic.rotation = 0.0
			Motion.ambient(pic, shake, rest)
		t.add_child(pic)
		t.chests.append(pic)
		var row := _tiny_reward(st.reward, state == "paid")
		t.add_child(row)
		t.rows.append(row)
	# the fill: from where it stood the last time it was seen (this session) to now, then a short glow at its head
	var to := float(mini(n, total)) / float(maxi(total, 1))
	var from: float = minf(float(_seen.get("w:track", to)), to)
	_seen["w:track"] = to
	if Perf.lite() or Motion.reduced or is_equal_approx(from, to):
		t.frac = to
	else:   # the fill glides on Motion's VALUE spring; as it lands, its head flashes and fades (FADE_SLOW)
		t.frac = from
		var flashed := [false]
		var paint := func(x: float) -> void:
			if not is_instance_valid(t):
				return
			t.frac = x
			if not bool(flashed[0]) and x >= to - 0.004:
				flashed[0] = true
				t.glow = 1.0
				Motion.to(t, "glow", 0.0, Motion.FADE_SLOW)
		t.ready.connect(func() -> void: Motion.drive(t, &"fill", from, to, Motion.VALUE, paint))
	v.add_child(t)
	if ready >= 2:   # two or more goals to claim: the view's one gold button
		var b := UIKit.gold_button("Claim all  ·  %d" % ready, 15)
		b.custom_minimum_size = Vector2(190, 46)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(_claim_all)
		v.add_child(b)
	return v

func _weekly() -> void:
	_many_ready = Progress.weekly_ready(d) >= 2
	_summary(_week_track)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for m in Progress.weekly(d):
		grid.add_child(_task_tile(_weekly_task(String(m.def.id))))
	_list.add_child(grid)

# ------------------------------------------------------------------ CAREER

func _career_subs() -> Array:
	var subs: Array = ["heroes"]   # hero quests are open from the start (hero_quests.gd); contracts join at stage 6
	subs.append("milestones")
	if Unlocks.open(d, "repeat"):
		subs.append("repeat")
	return subs

# heroes you own with a contract mark ready to take
func _heroes_ready() -> int:
	var n := 0
	var hh := Heroes.read(d)
	for hid in Heroes.pool():
		if _hero_has_ready(hh, String(hid)):
			n += 1
	return n

# a hero you own with a quest step or a contract mark to take
func _hero_has_ready(hh: Dictionary, hid: String) -> bool:
	if not Heroes.owned(hh, hid):
		return false
	if HeroQuests.claimable(d, hid):
		return true
	if Contracts.open(d):
		for c in Contracts.list(d, hid):
			if c.done:
				return true
	return false

func _sub_ready(sub: String) -> int:
	var n := 0
	match sub:
		"heroes":
			return _heroes_ready()
		"milestones":
			for m in Progress.career(d):
				if m.done and not m.claimed:
					n += 1
		"repeat":
			for m in Progress.repeat(d):
				if m.done:
					n += 1
	return n

func _career() -> void:
	var subs := _career_subs()
	if not subs.has(_career_sub):
		_career_sub = String(subs[0])
		for s in subs:   # open on the one with something to claim
			if _sub_ready(String(s)) > 0:
				_career_sub = String(s)
				break
	if subs.size() > 1:
		var names: Array = []
		var dots: Array = []
		for s in subs:
			names.append(String({"heroes": "Heroes", "milestones": "Milestones", "repeat": "Endless"}[s]))
			dots.append(_sub_ready(String(s)) > 0)
		var row := UIKit.sub_tabs(names, subs.find(_career_sub), func(i: int):
			var was := subs.find(_career_sub)
			_career_sub = String(subs[i])
			_fill("sub", signi(i - was)), dots)
		row.name = "CareerSubs"
		_list.add_child(row)
	match _career_sub:
		"heroes":
			_career_heroes()
		"repeat":
			_career_repeat()
		_:
			_career_milestones()
	# what is still shut is NOT shown (Rudy 2026-12-02); one Next card names the nearest one
	var nq: Dictionary = {}
	if not Unlocks.open(d, "repeat"):
		nq = {"name": "Repeat quests", "when": "stage %d" % Unlocks.stage_of("repeat"), "pic": UIKit.ic("tab_repeat")}
	elif not Contracts.open(d):
		nq = {"name": "Hero contracts", "when": "stage %d" % Contracts.CONTRACTS_FROM, "pic": UIKit.ic("tab_career")}
	var nqc := UIKit.next_card(nq)
	if nqc != null:
		nqc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_list.add_child(nqc)

# something not open yet: a padlock, its name and the one condition
func _locked_line(what: String, when: String) -> void:
	var p := PanelContainer.new()
	var sb := _card_box("done")
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var lock := _pic(UIKit.ic("ui_padlock"), 18.0)
	lock.modulate.a = 0.7
	h.add_child(lock)
	var l := UIKit.label(what, 13, UIKit.SOFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(UIKit.chip(when, UIKit.CYAN))
	p.add_child(h)
	_list.add_child(p)

func _sub_dots() -> void:
	var row := _list.get_node_or_null("CareerSubs")
	if row != null:
		var dots: Array = []
		for s in _career_subs():
			dots.append(_sub_ready(String(s)) > 0)
		UIKit.tab_dots(row, dots)

func _career_milestones() -> void:
	_many_ready = _sub_ready("milestones") >= 2
	_summary(func() -> Control:
		_sub_dots()
		var all := Progress.career(d)
		var claimed := 0
		for m in all:
			if m.claimed:
				claimed += 1
		return _sum_row(_pic_frame(UIKit.ic("tab_career", "ic_rank"), 56.0), "%d / %d done" % [claimed, all.size()],
			"Every milestone done. More will come." if claimed >= all.size() else "", float(claimed) / float(maxi(all.size(), 1)), _sub_ready("milestones"), "sum:career"))
	var done: Array = []
	var ready: Array = []
	var going: Array = []
	for m in Progress.career(d):
		var t := _career_task(String(m.def.id))
		if m.claimed:
			done.append(t)
		elif m.done:
			ready.append(t)
		else:
			t["order"] = going.size()
			going.append(t)
	going.sort_custom(func(a, b): return float(a.progress) / float(a.goal) - 0.0001 * float(a.order) > float(b.progress) / float(b.goal) - 0.0001 * float(b.order))   # the closest first (ties: the table order)
	var full := clampi(6 - ready.size(), 1, 4)   # about six cards on the page; the far ones wait in one slim line
	for t in ready + going.slice(0, full):
		_list.add_child(_task_card(t))
	if going.size() > full:
		_list.add_child(_done_group(going.slice(full), "Later", UIKit.SOFT))
	if not done.is_empty():
		_list.add_child(_done_group(done))

func _career_repeat() -> void:
	_many_ready = _sub_ready("repeat") >= 2
	_summary(func() -> Control:
		_sub_dots()
		var lv := 0
		for m in Progress.repeat(d):
			lv += int(m.lv) - 1
		return _sum_row(_pic_frame(UIKit.ic("tab_repeat", "ic_rank"), 56.0), "%d claimed" % lv, "Bigger each time.", -1.0, _sub_ready("repeat")))
	var ts: Array = []
	for m in Progress.repeat(d):
		ts.append(_repeat_task(String(m.def.id)))
	ts.sort_custom(func(a, b): return (String(a.state) == "ready") and (String(b.state) != "ready"))
	for t in ts:
		_list.add_child(_task_card(t))

# --- hero contracts: a compact block under his quest ladder (the ladder card above already shows his face
# and name, so this one does not): a small "Contracts" head with the shard pay, then one line a tally
# (its picture, bar, count, shards). Rudy's phone notes 2026-12-02: the Heroes sub-tab reads as ONE page.
const KIND_NAME := {"wins": "Wins", "kills": "Enemies", "ability": "Ability"}

func _hero_card(hid: String) -> Control:
	var cs := Contracts.list(d, hid)
	var ready := 0
	var shards := 0
	for c in cs:
		if c.done:
			ready += 1
			shards += int(c.reward.shards[hid])
	var p := PanelContainer.new()
	p.name = "Hero_" + hid
	var sb := _card_box("ready" if ready > 0 else "go")
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 7)
	# the head: shard picture + "Contracts" and, when something is ready, the claim on the same line
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.add_child(_pic(UIKit.ic("mat_shard", "ic_shard"), 18.0))
	var nm := UIKit.title("Contracts", 13, UIKit.SOFT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(nm)
	if ready > 0:
		var b: Button = UIKit.gold_button("", 13)
		b.name = "ClaimContracts"
		if _many_ready:   # the ladder's Claim is the gold button: this one is an outline
			var gb := UIKit.box(Color(UIKit.GOLD, 0.08), Color(UIKit.GOLD, 0.75), 12)
			for st in ["normal", "hover"]:
				b.add_theme_stylebox_override(st, gb)
		for band in b.get_children():
			if band is Control:
				(band as Control).visible = false
		b.custom_minimum_size = Vector2(112, 44)
		var bi := UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), "Claim  +%d" % shards, 13, UIKit.GOLD if _many_ready else UIKit.GOLD_INK, 16.0)
		bi.set_anchors_preset(Control.PRESET_FULL_RECT)
		bi.alignment = BoxContainer.ALIGNMENT_CENTER
		bi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		(bi.get_child(bi.get_child_count() - 1) as Label).add_theme_font_override("font", UIKit.title_font())
		b.add_child(bi)
		b.pressed.connect(func(): _claim_hero(p, hid))
		head.add_child(b)
	body.add_child(head)
	for c in cs:
		var kind := String(c.kind)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var kp := _pic(HeroQuests.pic(kind), 22.0)
		kp.tooltip_text = String(KIND_NAME[kind])
		line.add_child(kp)
		var fin: bool = bool(c.finished)
		var colr: Color = GREEN if fin else (UIKit.GOLD if c.done else UIKit.CYAN)
		line.add_child(_bar("h:%s:%s:%d" % [hid, kind, int(c.goal)], float(c.progress) / maxf(float(c.goal), 1.0), colr, 8.0))
		var cnt := UIKit.title("Done" if fin else "%s/%s" % [nice(minf(float(c.progress), float(c.goal))), nice(float(c.goal))], 11, UIKit.TEXT if not fin else GREEN, HORIZONTAL_ALIGNMENT_RIGHT)
		cnt.custom_minimum_size = Vector2(64, 0)
		line.add_child(cnt)
		if not fin:
			var sc := UIKit.amount(UIKit.ic("mat_shard", "ic_shard"), int(c.reward.shards[hid]), UIKit.GOLD if c.done else UIKit.SOFT, 14.0, 11)
			sc.custom_minimum_size = Vector2(38, 0)
			sc.alignment = BoxContainer.ALIGNMENT_BEGIN
			line.add_child(sc)
		else:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(38, 0)
			line.add_child(gap)
		body.add_child(line)
	if ready > 0:
		p.set_meta("claim", func(): _claim_hero(p, hid))
		_breathe(p)
	p.add_child(body)
	return p

# a hero with nothing to take right now, as one slim line: face, name, his three bars side by side.
# A tap opens his full card in place.
func _hero_slim(hid: String) -> Control:
	var el := Heroes.element_of(hid)
	var ecol := Heroes.element_color(el)
	var b := _tile_button("go", 62.0)
	b.name = "HeroSlim_" + hid
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10
	h.offset_right = -12
	h.offset_top = 8
	h.offset_bottom = -8
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := PanelContainer.new()
	face.custom_minimum_size = Vector2(46, 46)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fs := UIKit.box(Color(ecol.r * 0.22, ecol.g * 0.22, ecol.b * 0.26), Color(ecol, 0.45), 14, 1)
	fs.set_content_margin_all(2)
	face.add_theme_stylebox_override("panel", fs)
	face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	face.add_child(_pic(Codex.hero_tex(hid), 40.0))
	h.add_child(face)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.title(String(Heroes.ROSTER[hid].name), 14, UIKit.TEXT))
	var bars := HBoxContainer.new()
	bars.add_theme_constant_override("separation", 6)
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in Contracts.list(d, hid):
		bars.add_child(_bar("h:%s:%s:%d" % [hid, String(c.kind), int(c.goal)], float(c.progress) / maxf(float(c.goal), 1.0), GREEN if c.finished else UIKit.CYAN, 6.0))
	v.add_child(bars)
	h.add_child(v)
	var more := UIKit.label("Open", 12, UIKit.SOFT)
	more.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(more)
	b.add_child(h)
	b.pressed.connect(func(): _swap(b, _hero_card(hid)))
	return b

# take every contract mark this hero has ready (one mark each tally; the next mark of a tally can be
# ready at once, so each tally is asked until it says no)
func _claim_hero(card: Control, hid: String) -> void:
	if not is_instance_valid(card) or not card.has_meta("claim"):
		return
	card.remove_meta("claim")
	d = Progress.read()
	var n := 0
	for k in Contracts.ORDER:
		for i in 5:
			var got: Dictionary = Contracts.claim(d, hid, String(k))
			if got.is_empty():
				break
			n += int(got.shards[hid])
	if n <= 0:
		return
	Progress.write(d)
	_pay_fx(card, {"shards": {hid: n}})
	_swap(card, _hero_card(hid))
	var faces := _list.get_node_or_null("HeroFaces")   # his dot on the row of faces
	if faces != null:
		_swap(faces, _hq_faces())
	if not _busy:
		_after_claim()

# --- HERO QUESTS (hero_quests.gd, Rudy 2026-12-02): a row of faces to pick a hero, then his ladder: the
# done steps as small ticks, the live step big (bar, reward, Claim), the next two dimmed; under it his
# contracts card (from stage 6). A hero you do not own shows his ladder shut and the way to him.
var _hq_hero := ""

func _hq_pick_default() -> String:
	var hh := Heroes.read(d)
	if Heroes.ROSTER.has(_hq_hero):
		return _hq_hero
	for hid in Heroes.pool():   # one with something to take first
		if _hero_has_ready(hh, String(hid)):
			return String(hid)
	return Heroes.selected(hh)

func _career_heroes() -> void:
	_many_ready = false
	_hq_hero = _hq_pick_default()
	_list.add_child(_hq_faces())
	_list.add_child(_hq_ladder(_hq_hero))
	if Contracts.open(d) and HeroQuests.owned(d, _hq_hero):
		_many_ready = HeroQuests.claimable(d, _hq_hero)   # the ladder's Claim is the one gold button: the contract's is an outline
		_list.add_child(_hero_card(_hq_hero))
		_many_ready = false

# twelve faces, six across: owned first (in roster order), the others dark with a padlock; a dot = something to take
func _hq_faces() -> Control:
	var hh := Heroes.read(d)
	var p := PanelContainer.new()
	p.name = "HeroFaces"
	var sb := UIKit.box(Color(UIKit.CARD, 0.94), UIKit.T_BORDER, 22)
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	var order: Array = []
	for hid in Heroes.pool():
		if Heroes.owned(hh, String(hid)):
			order.append(String(hid))
	for hid in Heroes.pool():
		if not Heroes.owned(hh, String(hid)):
			order.append(String(hid))
	for hid in order:
		g.add_child(_hq_face(hh, String(hid)))
	p.add_child(g)
	return p

func _hq_face(hh: Dictionary, hid: String) -> Control:
	var own := Heroes.owned(hh, hid)
	var ecol := Heroes.element_color(Heroes.element_of(hid))
	var on := hid == _hq_hero
	var b := TapButton.new()
	b.name = "Face_" + hid
	b.custom_minimum_size = Vector2(60, 60)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	var fill := Color(ecol.r * 0.22, ecol.g * 0.22, ecol.b * 0.26) if own else UIKit.T_INSET
	var line: Color = Color(ecol, 0.5) if own else UIKit.T_BORDER
	var sb := UIKit.box(fill, line, 16, 1)
	if on:   # the hero whose ladder is shown: SELECTED in the kit (selection fill + cool frame + lift), not a gold border alone
		sb = UIStates.frame_style(sb, UIStates.SELECTED)   # (tokens review 8 Dec: gold reads as IN USE; a border was the only sign)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var pic := _pic(Codex.hero_tex(hid), 54.0, not own)
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.offset_left = 3
	pic.offset_top = 3
	pic.offset_right = -3
	pic.offset_bottom = -3
	b.add_child(pic)
	if not own:
		var lk := _pic(UIKit.ic("ui_padlock"), 18.0)
		lk.set_anchors_preset(Control.PRESET_CENTER)
		lk.offset_left = -9
		lk.offset_top = -9
		lk.offset_right = 9
		lk.offset_bottom = 9
		lk.modulate.a = 0.8
		b.add_child(lk)
	UIKit.press_fx(b)
	b.pressed.connect(func():
		if _hq_hero == hid:
			return
		_hq_hero = hid
		_fill("sub"))
	if own and _hero_has_ready(hh, hid):
		UIKit.dot(b, true)
	return b

func _hq_steps_text(hid: String) -> String:
	return "Quests %d/%d" % [HeroQuests.step(d, hid), HeroQuests.STEPS.size()]

# his ladder in one card
func _hq_ladder(hid: String) -> Control:
	var own := HeroQuests.owned(d, hid)
	var el := Heroes.element_of(hid)
	var ecol := Heroes.element_color(el)
	var lad := HeroQuests.ladder(d, hid)
	var at := HeroQuests.step(d, hid)
	var ready := HeroQuests.claimable(d, hid)
	var p := PanelContainer.new()
	p.name = "HeroLadder"
	p.add_theme_stylebox_override("panel", _card_box("ready" if ready else "go"))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	# head: his face, name, element, how far up the ladder
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var face := PanelContainer.new()
	face.custom_minimum_size = Vector2(56, 56)
	var fs := UIKit.box(Color(ecol.r * 0.22, ecol.g * 0.22, ecol.b * 0.26), Color(ecol, 0.55), 16, 2)
	fs.set_content_margin_all(2)
	face.add_theme_stylebox_override("panel", fs)
	face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	face.add_child(_pic(Codex.hero_tex(hid), 50.0, not own))
	head.add_child(face)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	hv.add_theme_constant_override("separation", 4)
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", 6)
	nr.add_child(_pic(UIKit.element_icon(el), 18.0))
	var nm := UIKit.title(String(Heroes.ROSTER[hid].name), 17, UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	nr.add_child(nm)
	if own and String(Heroes.read(d).selected) == hid:
		nr.add_child(UIKit.chip("On duty", UIKit.CYAN))
	hv.add_child(nr)
	hv.add_child(_hq_ticks(lad, at))
	head.add_child(hv)
	var cnt := UIKit.title("%d/%d" % [at, lad.size()], 15, GREEN if at >= lad.size() else UIKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cnt)
	v.add_child(head)
	if at >= lad.size():   # the whole ladder climbed
		var dn := UIKit.title("Every quest done", 14, GREEN, HORIZONTAL_ALIGNMENT_CENTER)
		v.add_child(dn)
	else:
		v.add_child(_hq_live(p, hid, lad[at] as Dictionary, own))
		for i in range(at + 1, mini(at + 3, lad.size())):
			v.add_child(_hq_next(lad[i] as Dictionary))
	v.add_child(_hq_veteran(hid, at >= lad.size(), own))   # the ladder's top reward, honestly (LONGEVITY-MAP.md item 3e)
	if not own:   # the way to him
		var b := UIKit.teal_button("Unlock %s" % String(Heroes.ROSTER[hid].name), 14)
		b.name = "UnlockHero"
		b.custom_minimum_size = Vector2(0, 44)
		b.pressed.connect(func():
			get_tree().root.set_meta("gear_page", 0)
			get_tree().root.set_meta("gear_hero", hid)   # open on the hero this button names (gear.gd _ready)
			UIKit.to_tab(self, "NavGear"))
		v.add_child(b)
	p.add_child(v)
	if ready:
		p.set_meta("claim", func(): _claim_hq(p, hid))
		_breathe(p)
	return p

# ten small marks: a green tick for a step done, gold for the live one ready, cyan ring for the live one, dark after
func _hq_ticks(lad: Array, at: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for e in lad:
		var st := String((e as Dictionary).state)
		var c := Panel.new()
		c.custom_minimum_size = Vector2(16, 16)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := UIKit.T_TRACK
		var edge := Color(1, 1, 1, 0.05)
		match st:
			"done":
				fill = Color(GREEN, 0.85)
				edge = GREEN
			"ready":
				fill = UIKit.GOLD
				edge = UIKit.GOLD
			"live":
				fill = Color(UIKit.CYAN, 0.18)
				edge = UIKit.CYAN
		c.add_theme_stylebox_override("panel", UIKit.box(fill, edge, 8, 2 if st == "live" else 1))
		h.add_child(c)
	return h

func _hq_t(hid: String, e: Dictionary) -> Dictionary:
	var stat: String = {"kills": "kills", "bosses": "bosses"}.get(String(e.kind), "stages")
	return {"key": "hq:%s:%d" % [hid, int(e.i)], "state": "ready" if String(e.state) == "ready" else "go",
		"progress": float(e.progress), "goal": float(e.goal), "stat": stat}

# the live step, big: picture, words, bar, reward, and Claim (gold) when it is done
func _hq_live(card: Control, hid: String, e: Dictionary, own: bool) -> Control:
	var st := String(e.state)
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(0.06, 0.09, 0.15, 0.9), Color(UIKit.GOLD, 0.5) if st == "ready" else Color(UIKit.CYAN, 0.18), 18, 1)
	sb.set_content_margin_all(10)
	p.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(_pic_frame(HeroQuests.pic(String(e.kind)), 52.0))
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 6)
	var tl := UIKit.label(String(e.text), 15, UIKit.TEXT if own else UIKit.SOFT)
	tl.clip_text = true
	body.add_child(tl)
	var t := _hq_t(hid, e)
	body.add_child(_bar_row(t, 10.0))
	body.add_child(_reward_chips(e.reward, 16.0, not own))
	row.add_child(body)
	if st == "ready":
		var b := UIKit.gold_button("Claim", 14)
		b.name = "ClaimHeroQuest"
		for band in b.get_children():
			if band is Control:
				(band as Control).visible = false
		b.custom_minimum_size = Vector2(72, 44)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func(): _claim_hq(card, hid))
		row.add_child(b)
	elif own:
		var g := UIKit.teal_button("Go", 13)
		g.custom_minimum_size = Vector2(60, 44)
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var stat := String(t.stat)
		g.pressed.connect(func(): _go_hero(hid, stat))
		row.add_child(g)
	else:
		var lk := _pic(UIKit.ic("ui_padlock"), 22.0)
		lk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lk.modulate.a = 0.7
		row.add_child(lk)
	p.add_child(row)
	return p

# a step after the live one: one dim line with a padlock
func _hq_next(e: Dictionary) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.modulate.a = 0.5
	h.add_child(_pic(HeroQuests.pic(String(e.kind)), 24.0))
	var l := UIKit.label(String(e.text), 13, UIKit.SOFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	h.add_child(_reward_chips(e.reward, 13.0))
	h.add_child(_pic(UIKit.ic("ui_padlock"), 14.0))
	return h

# THE VETERAN LOOK (LONGEVITY-MAP.md item 3e): the ladder's top reward, one quiet row under the steps. With Luna's
# picture in (HeroQuests.veteran_tex): his veteran portrait, and once the ladder is done "Yours" with a dark Looks
# button that opens his Looks drawer. Without it: his face as a dark shape and "Coming soon", never a stand-in.
func _hq_veteran(hid: String, done: bool, own: bool) -> Control:
	var art: Texture2D = HeroQuests.veteran_tex(hid) if HeroQuests.veteran_ready(hid) else null   # (the art/"Yours"/Looks state needs the look IN his Looks drawer; veteran_tex only gives the picture)
	var p := PanelContainer.new()
	p.name = "VeteranLook"
	var sb := UIKit.box(Color(0.06, 0.09, 0.15, 0.6), Color(UIKit.GOLD, 0.35 if art != null else 0.12), 14, 1)
	sb.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.add_child(_pic_frame(art if art != null else Codex.hero_tex(hid), 40.0, Color(UIKit.GOLD, 0.5) if art != null else Color(0, 0, 0, 0)))
	if art == null:
		(h.get_child(0).get_child(0) as CanvasItem).modulate = Color(0.0, 0.0, 0.0, 0.55)   # his shape only: the look is not painted yet
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 2)
	tv.add_child(UIKit.title("Veteran look", 13, UIKit.GOLD if art != null else UIKit.TEXT))
	var sub := "Yours" if done and art != null else "Top quest reward"
	tv.add_child(UIKit.label(sub, 11, UIKit.SOFT))
	h.add_child(tv)
	if done and art != null and own:
		var b := UIKit.ghost_button("Looks", 12)
		b.name = "VeteranLooks"
		b.custom_minimum_size = Vector2(72, 40)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func():
			get_tree().root.set_meta("gear_page", 0)
			get_tree().root.set_meta("gear_hero", hid)   # (gear.gd _ready opens on him; the Looks square is beside him)
			UIKit.to_tab(self, "NavGear"))
		h.add_child(b)
	elif art == null:
		h.add_child(UIKit.chip("Coming soon", UIKit.SOFT))
	p.add_child(h)
	return p

# take his live step: pay, fly, the ladder card is built again in its place (the next step now live)
func _claim_hq(card: Control, hid: String) -> void:
	if not is_instance_valid(card) or not card.has_meta("claim"):
		return
	card.remove_meta("claim")
	d = Progress.read()
	var got := HeroQuests.claim(d, hid)
	if got.is_empty():
		return
	Progress.write(d)
	_pay_fx(card, got)
	_swap(card, _hq_ladder(hid))
	var faces := _list.get_node_or_null("HeroFaces")
	if faces != null:
		_swap(faces, _hq_faces())
	if not _busy:
		_after_claim()
	_sub_dots()

# ------------------------------------------------------------------ TROPHIES

# A trophy medal: a ring in the tier's colour round the picture of what it counts (a dark shape while no
# tier is reached), three small tier lights under it. Luna can paint real trophy art later.
class Medal extends Control:
	var tier := 0
	var tex: Texture2D = null
	# Luna's medal frames (icons/trophy_<tier>.png, cut by tools/cut_luna67.gd: one box for the three,
	# the middle see-through). HOLE_C / HOLE_R = the middle, as shares of the frame's side (the cutter prints them).
	const FRAMES := ["trophy_bronze", "trophy_silver", "trophy_gold"]
	const HOLE_C := Vector2(0.498, 0.554)
	const HOLE_R := 0.254
	func _draw() -> void:
		var frame: Texture2D = UIKit.ic(FRAMES[clampi(tier, 1, 3) - 1])
		if frame != null:
			var side := minf(size.x, size.y - 10.0)
			var at := Vector2((size.x - side) * 0.5, 0.0)
			var hc := at + HOLE_C * side
			var hr := HOLE_R * side
			draw_circle(hc, hr + 1.0, Color(0.06, 0.09, 0.16))
			if tex != null:   # what the trophy counts, in the middle, under the ring
				var fs := tex.get_size()
				var fk := (hr * 1.9) / maxf(fs.x, fs.y)
				draw_texture_rect(tex, Rect2(hc - fs * fk * 0.5, fs * fk), false, Color.WHITE if tier > 0 else Color(0, 0, 0, 0.5))
			draw_texture_rect(frame, Rect2(at, Vector2(side, side)), false, Color.WHITE if tier > 0 else Color(0.2, 0.25, 0.36, 0.9))   # no tier yet: the frame as a dark shape
			for i in 3:
				draw_circle(Vector2(size.x * 0.5 + (i - 1) * 11.0, size.y - 4.0), 3.0, Progress.TIER_COLORS[i] if i < tier else Color(1, 1, 1, 0.14))
			return
		var r := minf(size.x, size.y - 12.0) * 0.5 - 2.0
		var c := Vector2(size.x * 0.5, r + 2.0)
		var col: Color = Progress.TIER_COLORS[tier - 1] if tier > 0 else Color(1, 1, 1, 0.16)
		draw_circle(c, r, Color(col, 0.14) if tier > 0 else Color(0.086, 0.137, 0.227))
		draw_arc(c, r, 0.0, TAU, 48, col, 2.5 if tier > 0 else 1.5, true)
		if tex != null:
			var ts := tex.get_size()
			var k := (r * 1.25) / maxf(ts.x, ts.y)
			var rect := Rect2(c - ts * k * 0.5, ts * k)
			draw_texture_rect(tex, rect, false, Color.WHITE if tier > 0 else Color(0, 0, 0, 0.5))
		for i in 3:
			draw_circle(Vector2(c.x + (i - 1) * 11.0, size.y - 4.0), 3.0, Progress.TIER_COLORS[i] if i < tier else Color(1, 1, 1, 0.14))

func _trophy(id: String) -> Dictionary:
	for t in Progress.trophies(d):
		if String(t.def.id) == id:
			return t
	return {}

static func trophy_owed(t: Dictionary) -> int:   # crystals waiting on a trophy
	var n := 0
	for tier in range(int(t.claimed), int(t.reached)):
		n += int(Progress.TROPHY_REWARD[tier].crystals)
	return n


# a flat tile that is one button (its children do not take the tap)
func _tile_button(state: String, h: float) -> Button:
	var b := TapButton.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	var sb := _card_box(state)
	sb.corner_radius_top_left = 18
	sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18
	sb.corner_radius_bottom_right = 18
	var pr: StyleBoxFlat = sb.duplicate()
	pr.bg_color = sb.bg_color.lightened(0.08)
	for st in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	UIKit.press_fx(b)
	return b

func _tile_body(b: Button, pad: float = 7.0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = pad
	v.offset_right = -pad
	v.offset_top = pad
	v.offset_bottom = -pad
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	return v

func _trophy_tile(id: String, _i: int = 0) -> Control:
	var t := _trophy(id)
	var owed := trophy_owed(t)
	var reached := int(t.reached)
	var b := _tile_button("ready" if owed > 0 else ("go" if reached > 0 else "done"), 128.0)
	b.name = "Trophy_" + id
	var v := _tile_body(b)
	var medal := Medal.new()
	medal.tier = reached
	medal.tex = stat_pic(String(t.def.stat), 0.0)
	medal.custom_minimum_size = Vector2(0, 70)
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(medal)
	var nl := UIKit.label(String(t.def.name), 12, UIKit.TEXT if reached > 0 else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.clip_text = true
	v.add_child(nl)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sp)
	if owed > 0:
		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		pill.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.GOLD, 0.14) if _many_ready else UIKit.GOLD, 12, Vector2(10, 3)))
		var am := UIKit.amount(UIKit.ic("ic_crystal", "ui_crystal"), owed, UIKit.GOLD if _many_ready else UIKit.GOLD_INK, 15.0, 12)
		pill.add_child(am)
		v.add_child(pill)
		_breathe(b)
		b.set_meta("claim", func(): _claim_trophy(b, id))
		b.pressed.connect(func(): _claim_trophy(b, id))
	else:
		var next := mini(reached, 2)
		var goal := float(t.def.tiers[next])
		var colr: Color = GREEN if reached >= 3 else UIKit.CYAN
		var bar := _bar("t:%s:%d" % [id, next], 1.0 if reached >= 3 else float(t.value) / goal, colr, 6.0)
		v.add_child(bar)
		b.pressed.connect(func(): _trophy_sheet(id))
	return b

static func _short_num(v: float) -> String:   # 20000 -> "20k" (a tile is narrow)
	if v >= 10000.0:
		return "%dk" % int(v / 1000.0)
	return nice(v)

func _claim_trophy(tile: Control, id: String) -> void:
	if not is_instance_valid(tile) or not tile.has_meta("claim"):
		return
	tile.remove_meta("claim")
	var owed := trophy_owed(_trophy(id))
	d = Progress.claim_trophy(id)
	_pay_fx(tile, {"crystals": owed})
	_swap(tile, _trophy_tile(id))
	if not _busy:
		_after_claim()

func _trophies() -> void:
	var owing := 0
	for t0 in Progress.trophies(d):
		if int(t0.claimed) < int(t0.reached):
			owing += 1
	_many_ready = owing >= 2
	_summary(func() -> Control:
		var ts := Progress.trophies(d)
		var ready := 0
		var tiers := 0
		for t in ts:
			tiers += int(t.reached)
			if int(t.claimed) < int(t.reached):
				ready += 1
		return _sum_row(_pic_frame(UIKit.ic("tab_trophies", "ic_rank"), 56.0), "%d / %d medals" % [tiers, ts.size() * 3], "", float(tiers) / float(maxi(ts.size() * 3, 1)), ready, "sum:trophies"))
	var grid := GridContainer.new()
	grid.name = "TrophyGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var ts := Progress.trophies(d)
	# ready ones first, then the ones you hold, then the rest (the table's order inside each)
	var order: Array = []
	for pass_i in 3:
		for t in ts:
			var k := 0 if int(t.claimed) < int(t.reached) else (1 if int(t.reached) > 0 else 2)
			if k == pass_i:
				order.append(String(t.def.id))
	var i := 0
	for id in order:
		grid.add_child(_trophy_tile(id, i))
		i += 1
	_list.add_child(grid)

# the small sheet a trophy opens: the medal big, its name, what it counts, the three tiers and what each pays
func _trophy_sheet(id: String) -> void:
	var t := _trophy(id)
	if t.is_empty():
		return
	var made := _sheet(String(t.def.name))
	var layer: Control = made[0]
	var v: VBoxContainer = made[1]
	var reached := int(t.reached)
	var medal := Medal.new()
	medal.tier = reached
	medal.tex = stat_pic(String(t.def.stat), 0.0)
	medal.custom_minimum_size = Vector2(0, 124)
	v.add_child(medal)
	var next := mini(reached, 2)
	var goal := float(t.def.tiers[next])
	var val := float(t.value)
	v.add_child(UIKit.label(String(t.def.text), 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var br := HBoxContainer.new()
	br.add_theme_constant_override("separation", 8)
	br.add_child(_bar("ts:" + id, 1.0 if reached >= 3 else val / goal, GREEN if reached >= 3 else UIKit.CYAN, 10.0))
	br.add_child(UIKit.title("%s / %s" % [nice(minf(val, goal)), nice(goal)], 12, UIKit.TEXT))
	v.add_child(br)
	for i in 3:
		var p := PanelContainer.new()
		var sb := UIKit.box(Color(NAVY, 0.9 if i < reached else 0.45), Color(0, 0, 0, 0), 14, 0)
		sb.set_content_margin_all(10)
		p.add_theme_stylebox_override("panel", sb)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var dot := Control.new()
		dot.custom_minimum_size = Vector2(14, 14)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var dc: Color = Progress.TIER_COLORS[i]
		dot.draw.connect(func(): dot.draw_circle(dot.size * 0.5, 7.0, dc))
		h.add_child(dot)
		var nm := UIKit.label("%s  ·  %s" % [String(Progress.TIER_NAMES[i]), nice(float(t.def.tiers[i]))], 14, UIKit.TEXT if i < reached else UIKit.SOFT)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(nm)
		h.add_child(_reward_chips(Progress.TROPHY_REWARD[i], 15.0, i < int(t.claimed)))
		var stl := UIKit.title("Taken" if i < int(t.claimed) else ("Ready" if i < reached else ""), 11, GREEN if i < int(t.claimed) else UIKit.GOLD)
		stl.custom_minimum_size = Vector2(44, 0)
		stl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(stl)
		p.add_child(h)
		v.add_child(p)
	if reached < 3:
		var go := UIKit.teal_button("Go", 14)
		var stat := String(t.def.stat)
		go.pressed.connect(func():
			UIKit.close_sheet(layer)
			_go(stat))
		v.add_child(go)

# ------------------------------------------------------------------ COLLECTION (Codex)

# the bar of a category with its four rewards on it: a node at each quarter, the crystals under it
class RewardTrack extends Control:
	var have := 0
	var total := 1
	var claimed := 0
	var reached := 0
	func _draw() -> void:
		var y := 9.0
		var x0 := 6.0
		var w := size.x - 28.0
		var f := clampf(float(have) / float(maxi(total, 1)), 0.0, 1.0)
		draw_style_box(UIKit.pill(UIKit.T_TRACK, 4, Vector2.ZERO), Rect2(x0, y - 4.0, w, 8.0))
		if f > 0.0:
			draw_style_box(UIKit.pill(UIKit.CYAN, 4, Vector2.ZERO), Rect2(x0, y - 4.0, maxf(w * f, 8.0), 8.0))
		var font := UIKit.title_font()
		for i in Codex.STEPS.size():
			var c := Vector2(x0 + w * float(Codex.STEPS[i]), y)
			var col: Color = UIKit.CYAN if i < claimed else (UIKit.GOLD if i < reached else Color(0.16, 0.23, 0.36))
			draw_circle(c, 8.0, Color(0.035, 0.06, 0.12))
			draw_circle(c, 6.0, col)
			if i < claimed:   # a tick
				draw_polyline(PackedVector2Array([c + Vector2(-3, 0), c + Vector2(-1, 2.5), c + Vector2(3, -2.5)]), Color(0.035, 0.06, 0.12), 1.8, true)
			var txt := "+%d" % int(Codex.CRYSTALS[i])
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			draw_string(font, Vector2(c.x - tw * 0.5, y + 24.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UIKit.GOLD if (i >= claimed and i < reached) else Color(UIKit.SOFT, 0.55 if i < claimed else 1.0))

func _collection_sum() -> Control:
	var cnt := Codex.count(d, _book_cat)
	var goal := Codex.next_goal(d, _book_cat)
	var can := Codex.claimable(d, _book_cat)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	var num := HBoxContainer.new()
	num.add_theme_constant_override("separation", 4)
	num.add_child(UIKit.title(str(int(cnt[0])), 19, UIKit.TEXT))
	var of := UIKit.title("/ %d" % int(cnt[1]), 15, UIKit.SOFT)
	of.size_flags_vertical = Control.SIZE_SHRINK_END
	num.add_child(of)
	var word := UIKit.label("Complete!" if int(goal.need) == 0 else ("Reward ready" if can else "%d more for the next" % (int(goal.need) - int(cnt[0]))), 12, GREEN if int(goal.need) == 0 else (UIKit.GOLD if can else UIKit.SOFT))
	word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	word.size_flags_vertical = Control.SIZE_SHRINK_END
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	num.add_child(word)
	v.add_child(num)
	var track := RewardTrack.new()
	track.have = int(cnt[0])
	track.total = int(cnt[1])
	track.claimed = Codex.claimed(d, _book_cat)
	track.reached = Codex.reached(d, _book_cat)
	track.custom_minimum_size = Vector2(0, 38)
	v.add_child(track)
	h.add_child(v)
	if can:
		var cb := UIKit.gold_button("", 14)
		cb.custom_minimum_size = Vector2(92, 52)
		cb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var ci := UIKit.iconed(UIKit.ic("ic_crystal", "ui_crystal"), "+%d" % int(goal.crystals), 15, UIKit.GOLD_INK, 20.0)
		ci.set_anchors_preset(Control.PRESET_FULL_RECT)
		ci.alignment = BoxContainer.ALIGNMENT_CENTER
		ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cb.add_child(ci)
		cb.pressed.connect(func(): _claim_book(cb))
		cb.set_meta("claim", func(): _claim_book(cb))
		h.add_child(cb)
	return h

func _claim_book(from: Control) -> void:
	d = Progress.read()
	var got := Codex.claim(d, _book_cat)
	if got <= 0:
		return
	Progress.write(d)
	_pay_fx(from, {"crystals": got})
	if not _busy:
		_after_claim()

func _collection() -> void:
	var cat_names: Array = []
	var cat_dots: Array = []
	for c in Codex.CATS:
		var cn := Codex.count(d, String(c))
		cat_names.append("%s\n%d/%d" % [String(Codex.NAMES[c]), int(cn[0]), int(cn[1])])   # a pill says how far each category is
		cat_dots.append(Codex.claimable(d, String(c)))
	var subs := UIKit.sub_tabs(cat_names, Codex.CATS.find(_book_cat), func(i: int):
		var was := Codex.CATS.find(_book_cat)
		_book_cat = String(Codex.CATS[i])
		_fill("sub", signi(i - was)), cat_dots)
	subs.name = "BookSubs"
	subs.add_theme_constant_override("separation", 5)
	for b in subs.get_children():
		if b is Button:
			(b as Button).custom_minimum_size = Vector2(0, 46)
			(b as Button).add_theme_font_size_override("font_size", 12)
			(b as Button).add_theme_constant_override("line_spacing", -3)
	_list.add_child(subs)
	_summary(func() -> Control:
		var row := _list.get_node_or_null("BookSubs")
		if row != null:
			var dots: Array = []
			for c in Codex.CATS:
				dots.append(Codex.claimable(d, String(c)))
			UIKit.tab_dots(row, dots)
		return _collection_sum())
	var entries := Codex.entries(d, _book_cat)
	var have := 0
	for e in entries:
		if e.have:
			have += 1
	if have == 0:
		_empty({"enemies": "Nothing met yet. Fight to fill the book.", "bosses": "No boss met yet. One waits at stage 5.", "heroes": "No heroes yet.",
			"turrets": "Nothing built yet. The Base opens after stage 5.", "cards": "No card picked yet. Take one in a fight."}.get(_book_cat, "Nothing here yet."), "Go", func(): _go("kills"))
	var grid := GridContainer.new()
	grid.name = "BookGrid"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var i := 0
	for e in entries:
		grid.add_child(_entry_tile(e, i))
		i += 1
	_list.add_child(grid)

# one entry of the book: yours in full colour with its name (and one sweep of light), the rest a dark shape
func _entry_tile(e: Dictionary, _i: int) -> Control:
	var b := _tile_button("go" if e.have else "done", 118.0)
	var v := _tile_body(b, 6.0)
	var holder := Control.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := _pic(e.tex, 0.0, not e.have)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(tr)
	if not e.have:
		var q := UIKit.title("?", 24, Color(1, 1, 1, 0.35), HORIZONTAL_ALIGNMENT_CENTER)
		q.set_anchors_preset(Control.PRESET_FULL_RECT)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		holder.add_child(q)
	v.add_child(holder)
	var nl := UIKit.label(String(e.name) if e.have else "???", 10, UIKit.TEXT if e.have else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long name ("Shield Generator") takes a second line
	nl.max_lines_visible = 2
	nl.custom_minimum_size = Vector2(0, 30)
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nl.add_theme_constant_override("line_spacing", -3)
	v.add_child(nl)
	var cat := _book_cat
	b.pressed.connect(func(): _entry_sheet(cat, e))
	return b

# what the book says about an entry (one line), and where an entry you lack is found
static func entry_line(cat: String, id: String, have: bool) -> String:
	if not have:
		return String({"enemies": "Not met yet.", "bosses": "Not met yet.",
			"heroes": "Not yours yet.", "turrets": "Not built yet.",
			"cards": "Not picked yet. It will come up in a fight."}.get(cat, "Not found yet."))
	match cat:
		"enemies", "bosses":
			return String(StageData.ENEMIES[id].get("intro", ""))
		"heroes":
			return String(Heroes.ROSTER[id].get("blurb", ""))
		"turrets":
			return "%s building. %s." % [String(Base.BUILDINGS[id].get("kind", "Base")), Base.text(id, 1)]
		"cards":
			return String(Cards.CARDS[id].get("desc", ""))
	return ""

func _entry_sheet(cat: String, e: Dictionary) -> void:
	var id := String(e.id)
	var made := _sheet(String(e.name) if e.have else "???")
	var layer: Control = made[0]
	var v: VBoxContainer = made[1]
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(0, 150)
	var fs := UIKit.box(Color(NAVY, 0.9), Color(0, 0, 0, 0), 22, 0)
	fs.set_content_margin_all(10)
	frame.add_theme_stylebox_override("panel", fs)
	frame.add_child(_pic(e.tex, 130.0, not e.have))
	v.add_child(frame)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 6)
	chips.add_child(UIKit.chip(String(Codex.NAMES[cat]), UIKit.CYAN))
	chips.add_child(UIKit.chip("Found" if e.have else "Not found", GREEN if e.have else UIKit.SOFT))
	if e.have and cat == "heroes":
		chips.add_child(UIKit.chip(Heroes.element_name(Heroes.element_of(id)), Heroes.element_color(Heroes.element_of(id))))
	if e.have and cat == "cards":
		chips.add_child(UIKit.chip(String(Cards.CARDS[id].get("rarity", "common")).capitalize(), UIKit.CYAN))
	v.add_child(chips)
	var line := UIKit.label(entry_line(cat, id, bool(e.have)), 14, UIKit.TEXT if e.have else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(line)
	if not e.have:
		var where := {"heroes": ["Heroes", 0], "turrets": ["Base", 1]}
		var go := UIKit.teal_button(String(where[cat][0]) if where.has(cat) else "Go", 14)
		go.pressed.connect(func():
			UIKit.close_sheet(layer)
			if where.has(cat):
				get_tree().root.set_meta("gear_page", int(where[cat][1]))
				UIKit.to_tab(self, "NavGear")
			else:
				_go("kills"))
		v.add_child(go)

# ------------------------------------------------------------------ the sheet, the way on, the hooks

# A bottom sheet: the house sheet (UIKit.sheet_frame), as on the Modes page. Returns [layer, the column to fill].
func _sheet(title_text: String) -> Array:
	var old := get_node_or_null("Sheet")
	if old != null:
		old.name = "SheetOld"
		UIKit.close_sheet(old)
	# THE HOUSE SHEET (night round 4): this was the hand copy of the old drawer the comment above waited to switch
	# over (no screen copy, no gesture inset, no scrolling body, Close at the top right); now UIKit.sheet_frame, the
	# same shape as the Modes page's _sheet: a centred title, Close pinned at the foot
	var fr := UIKit.sheet_frame(self)
	var layer: Control = fr.layer
	layer.name = "Sheet"
	var v: VBoxContainer = fr.body
	var tl := UIKit.popup_title(title_text)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tl)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(fr.close)
	(fr.foot as VBoxContainer).add_child(x)
	return [layer, v]

func _on_back_pressed() -> void:
	UIKit.go(self, "res://hub.tscn")

# the page rises and fades in over the world (UIKit.enter, dev157); no more black cut
func _fade_in_overlay() -> void:
	UIKit.enter(self)   # (the page's hints come with their tabs: _tab_hint)

# A TAB'S HINT COMES WITH ITS TAB (sweep 2026-12-02): the Collection's was said on the Daily tab the first time the
# page opened, about a tab nobody was looking at (and the contracts one on whatever tab was open). Now the
# Collection's shows when the Collection is opened, the contracts' when Career > Heroes is, where the contracts
# card is. One hint at a time, each once, as ever (Hints.show).
func _tab_hint() -> void:
	if not is_inside_tree():
		return
	if tab == 4:
		Hints.show(self, ["codex"])
	elif tab == 0 and _daily_sub == "week":
		Hints.show(self, ["weekly"])
	elif tab == 1 and _career_sub == "heroes" and Contracts.open(d):
		Hints.show(self, ["contracts"])

# "Go" (Rudy): takes you to where the task is done. Fight tasks start a battle; boss, stage, star and
# planet tasks open the Campaign to pick one; upgrade and merge tasks open the Heroes page on the right
# tab (it reads the "gear_page" meta on the tree root).
const GO := {
	"bosses_any": "map", "bosses": "map", "best_stage": "map", "stars": "map", "planets": "map",
	"upgrades": "gear:0", "turret_upgrades": "gear:1", "merges": "gear:3", "buildings": "gear:1", "hero_level": "gear:0",   # (the first-hour career quests, 2026-12-07)
	"chests": "store", "mode_fights": "modes",   # (week goals: open pods in the Store, play a fight in Modes)
}

# a hero quest's Go: his ladder counts only with HIM on duty, so he is put on duty first (saved), then the
# usual way to the fight
func _go_hero(hid: String, stat: String) -> void:
	d = Progress.read()
	var h := Heroes.read(d)
	if Heroes.ROSTER.has(hid) and Heroes.owned(h, hid) and Heroes.selected(h) != hid:
		h.selected = hid
		d["hero"] = Heroes.write(h)
		Promotion.etrial_keep(d)   # his choice: no page puts a trial's borrowed hero back over it
		Progress.write(d)
		PilotRig.set_gear(d)
	_go(stat)

func _go(stat: String) -> void:
	if stat == "daily_claimed":   # the week goal "Finish 14 daily quests": its Go is the Today list next door
		_daily_sub = "today"
		_fill("sub", -1)
		return
	var where: String = GO.get(stat, "battle")
	if where == "map":
		UIKit.go(self, "res://stage_map.tscn")
	elif where == "store":
		get_tree().root.set_meta("store_tab", 0)
		UIKit.to_tab(self, "NavStore")
	elif where == "modes":
		UIKit.to_tab(self, "NavModes")
	elif where.begins_with("gear:"):
		get_tree().root.set_meta("gear_page", int(where.get_slice(":", 1)))
		UIKit.to_tab(self, "NavGear")
	elif Energy.try_play(self, bool(Progress.read().get("selected_elite", false)), int(Progress.read().get("selected_stage", 1))):   # power tokens (stages 1-5 free)
		var qd := Progress.read()
		if Promotion.clear_ask(qd):   # the Campaign stage, never a mode request left in the save (night round 2)
			Progress.write(qd)
		UIKit.go(self, "res://battle.tscn")

# ---- capture hooks (tools/dev/capture.gd CAP_CALL="_dbg_sub|repeat"); they only run from the dev tools
func _dbg_go(i: int) -> void:   # open tab i at once (the pager shows it, the strip marks it)
	if tab != i:
		_keep_state()
		_use_tab(i)
		(_tabs_row as TabStrip).select(i, false)
		_pager.show_now(i)

func _dbg_sub(which: String) -> void:   # a Career sub-tab (heroes / milestones / repeat), Daily's today / week, or a Collection category
	if which == "week" or which == "today":
		_dbg_go(0)
		_daily_sub = which
	elif Codex.CATS.has(which):
		_dbg_go(4)
		_book_cat = which
	else:
		_dbg_go(1)
		_career_sub = which
	_fill("sub")

func _dbg_hero(hid: String) -> void:   # Career > Heroes on this hero's ladder
	_dbg_go(1)
	_career_sub = "heroes"
	_hq_hero = hid
	_fill("sub")

func _dbg_done() -> void:   # open the "Done" group
	var g := _list.find_child("DoneGroup", true, false)
	if g != null:
		(g.get_child(0).get_child(0) as Button).pressed.emit()

func _dbg_trophy(i: String = "0") -> void:   # the sheet of the i-th trophy in the table
	_trophy_sheet(String(Progress.TROPHIES[clampi(int(i), 0, Progress.TROPHIES.size() - 1)].id))

func _dbg_entry(i: String = "0") -> void:   # the sheet of the i-th entry of the open Collection category
	var es := Codex.entries(d, _book_cat)
	_entry_sheet(_book_cat, es[clampi(int(i), 0, es.size() - 1)])

func _dbg_daily(n: String = "3") -> void:   # a TEST save only: the first n daily tasks count as done (their start values are lowered)
	var ms := Progress.daily(d)
	for i in mini(int(n), ms.size()):
		d.daily.base[String(ms[i].def.stat)] = Progress.stat(d, String(ms[i].def.stat)) - float(ms[i].def.goal)
	Progress.write(d)
	_dbg_go(0)
	_fill("sub")

func _dbg_two(first: String, arg: String, second: String) -> void:   # two hooks in a row: "_dbg_two|_dbg_daily|5|_dbg_claim_all"
	call(first, arg)
	await get_tree().create_timer(0.8).timeout
	call(second)

func _dbg_claim_all() -> void:
	_claim_all()

func _dbg_claim_one() -> void:   # press the first ready card
	var cards := _ready_cards()
	if not cards.is_empty():
		var f: Callable = cards[0].get_meta("claim")
		f.call()
