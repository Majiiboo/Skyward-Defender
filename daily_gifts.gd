class_name DailyGifts
extends RefCounted
# THE DAILY GIFT'S SHARED PIECES (pn_home, 10 Dec 2026; Rudy's play note 20: "on a new day, a box pops up with the 7
# gifts and you tap the day you are on"). The Store's gift card, its 30-day drawer AND Home's new-day box all draw a
# day with day_cell() and claim today's gift with claim_today(): ONE drawing, ONE claim. Both were store.gd's own
# (_gift_day, _mystery_pic, _claim_today) and moved here word for word; store.gd keeps thin wrappers. What a day pays,
# and when, is Progress.ATTEND + Monthly, unchanged.

# one day of the daily gifts: "Today" / "Day n" over what it pays (icon and amount), a MYSTERY POD on days 7, 14, 21,
# 28 and 30, a tick once taken. `k` counts from the round's day 1 (past 30 = the next round's days). Today's cell, when
# its gift is ready, is the one to tap (gold = the page's gold thing, else a gold edge, and it breathes): it carries
# the meta "ready" and the CALLER connects its tap. Other cells pass the tap through to what holds them.
static func day_cell(view: Dictionary, k: int, h: float, gold: bool = false) -> Button:
	var rd: int = ((k - 1) % Monthly.DAYS) + 1
	var is_today: bool = k == int(view.today)
	var ready: bool = is_today and bool(view.claimable)
	var done: bool = k <= int(view.base)
	var myst: bool = Monthly.mystery(k, view)
	var b := Button.new()
	b.name = "GiftToday" if is_today else "GiftDay%d" % k
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "" if myst else Progress.reward_text(Monthly.gift_on(view, k))
	var fill: Color = UIKit.GOLD if gold else (Color(0.11, 0.086, 0.25) if myst else Color(0.075, 0.122, 0.208))
	var edge := Color(0, 0, 0, 0)
	var ew := 0
	if ready and not gold:
		edge = UIKit.GOLD
		ew = 2
	elif myst and not done:
		edge = Color(1.0, 0.78, 0.32, 0.85) if rd == Monthly.DAYS else Color(0.63, 0.48, 1.0, 0.85)   # (the big day in gold)
		ew = 1
	var bs := UIKit.box(fill, edge, 12, ew)
	bs.set_content_margin_all(2)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, bs)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 5.0
	v.offset_bottom = -5.0
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := UIKit.label("Today" if is_today else "Day %d" % rd, 10, UIKit.GOLD_INK if gold else (UIKit.GOLD if is_today else UIKit.SOFT), HORIZONTAL_ALIGNMENT_CENTER)
	UIKit.fit(tag)
	v.add_child(tag)
	if done:
		v.add_child(UIKit.title("✓", 18, UIKit.T_UPGRADE, HORIZONTAL_ALIGNMENT_CENTER))
		b.modulate.a = 0.55
	elif myst:
		v.add_child(mystery_pic(k, h * 0.62))
	else:
		var r: Dictionary = Monthly.gift_on(view, k)
		var ci := TextureRect.new()
		ci.texture = UIKit.ic("ic_crystal", "ui_crystal") if r.has("crystals") else UIKit.ic("ic_coin", "ui_coin")
		ci.custom_minimum_size = Vector2(0, h * 0.32)
		ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ci.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ci)
		var amount: int = int(r.get("crystals", r.get("coins", 0)))
		v.add_child(UIKit.title(UIKit.num(amount), 12, UIKit.GOLD_INK if gold else (UIKit.GOLD if ready else UIKit.TEXT), HORIZONTAL_ALIGNMENT_CENTER))
	b.add_child(v)
	if ready:
		b.set_meta("ready", true)
		UIKit.press_fx(b)
		UIKit.breathe(b, 1.05)   # (Rudy: highlight what is not collected)
	else:
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

# the mystery pod of a day: the pod it opens as (Luna's closed Epic pod; the Legendary one for day 30), a little
# dimmed like a pod still locked, with a "?" on it. (Day 21 shows the Epic pod and opens Legendary: a surprise too.)
static func mystery_pic(k: int, h: float) -> Control:
	var rd: int = ((k - 1) % Monthly.DAYS) + 1
	var t := "l" if rd == Monthly.DAYS else "e"
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, h)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = HomeProp.pic_crop(t, UIKit.ic("chest2_%s_closed" % t, "ic_chest_%s" % t))
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = Color(0.8, 0.78, 0.9)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tr)
	var q := UIKit.title("?", int(clampf(h * 0.42, 16.0, 34.0)), Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	q.set_anchors_preset(Control.PRESET_FULL_RECT)
	q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q.add_theme_constant_override("outline_size", 6)
	q.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.22))
	holder.add_child(q)
	return holder

# today's daily gift, claimed into `d` (the save just read) and shown on `host`: a plain day shows what it gave (the
# Rewards card); a mystery day opens a pod with everything the day pays: its daily gift plus, on 7 / 21, the 30-day
# prize (keycards and coins; the Legendary pod's items), and on 14 / 30, after the pod, the choice of an Epic chip / a
# hero: `pick` (called with the day and its options) once the pod has shown the day's gift. A day of the week's big
# daily gift (Monthly.mystery) is that gift in a pod. True = it was claimed and written (the caller redraws itself).
static func claim_today(host: Control, d: Dictionary, pick: Callable = Callable()) -> bool:
	var view := Monthly.round_view(d)
	if not bool(view.claimable):
		return false
	var k: int = int(view.today)
	var got := Progress.claim_attend(d)   # (also the day on the 30-day track: Monthly.note_claim)
	if got.is_empty():
		return false
	if not Monthly.mystery(k, view):
		Progress.write(d)
		Rewards.card(host, "Daily gift", got, {"save": d})   # MEDIUM (rewards.gd; it plays the claim sound)
		return true
	var reward: Dictionary = got.duplicate(true)
	var after := Callable()
	if Monthly.MARKS.has(k) and Monthly.owed_n(d, k) > 0:
		var opts := Monthly.options(d, k)
		if not opts.is_empty():   # 14 / 30: choose, once the pod has shown the day's gift
			if pick.is_valid():
				after = func(): pick.call(k, opts)
		else:
			var prize := Monthly.claim(d, k)
			if prize.has("chest"):   # 21: the Legendary pod's items and the day's gift, in one opening
				reward = Dictionary(prize.chest).duplicate(true)
				reward["items"] = Array(reward.get("items", [])) + Rewards.items(got)
			elif prize.has("reward"):
				reward = Rewards.sum([got, Dictionary(prize.reward)])
	Progress.write(d)
	ChestReveal.show(host, Monthly.pod_tier(k), reward, after, {"save": d, "title": "DAY %d GIFT" % k, "paid": "free"})
	return true

# THE SEVEN DAYS THE NEW-DAY BOX SHOWS: the week of the 30-day round that holds day `today` (1-7, 8-14, 15-21, 22-28);
# days 29 and 30 show the round's last seven (24-30), so the row is always seven and the big day 30 is in sight.
const WEEK := 7
static func week_first(today: int) -> int:
	var t := clampi(today, 1, Monthly.DAYS)
	return mini(((t - 1) / WEEK) * WEEK + 1, Monthly.DAYS - WEEK + 1)
