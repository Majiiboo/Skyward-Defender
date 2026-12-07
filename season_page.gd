extends Control
# The SEASON PASS page (Season, 2026-11-10). A head card (the season's name, time left, your tier
# and the bar to the next one), ONE gold button (CLAIM what is waiting, or the premium unlock when
# nothing waits), then the thirty tiers as rows: number, the free reward, the premium reward.
# It opens scrolled to the tier you are on.

var d := {}
var _col: VBoxContainer
var _scroll: KineticScroll
var _here: Control = null
var _from_store := false   # opened from Store > Offers > Monthly: Back goes back there, not to Home (sweep 2026-12-02)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if get_tree().root.has_meta("season_from_store"):
		_from_store = true
		get_tree().root.remove_meta("season_from_store")
	MenuBackdrop.add_to(self)
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))
	root.add_theme_constant_override("margin_bottom", 16)
	add_child(root)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	root.add_child(outer)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 10)
	outer.add_child(_col)
	_scroll = KineticScroll.new()   # the house list
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_scroll)
	_fill(true)
	UIKit.enter(self)
	Hints.show(self, ["season"])

func _ricon(k: String) -> Texture2D:
	match k:
		"coins": return UIKit.ic("ic_coin")
		"crystals": return UIKit.ic("ic_crystal")
		"key_u": return UIKit.ic("mat_key_u")
		"key_e": return UIKit.ic("mat_key_e")
	return Parts.icon(k)

# a reward as small icon + number pairs
func _reward_box(reward: Dictionary, dim: bool) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := UIKit.SOFT if dim else UIKit.TEXT
	for k in reward:
		if typeof(reward[k]) == TYPE_INT or typeof(reward[k]) == TYPE_FLOAT:
			h.add_child(UIKit.iconed(_ricon(String(k)), UIKit.num(int(reward[k])), 12, col, 18.0))
		elif String(k) == "shards":
			var n := 0
			for hid in reward[k]:
				n += int(reward[k][hid])
			h.add_child(UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), str(n), 12, col, 18.0))
	if dim:
		h.modulate = Color(1, 1, 1, 0.55)
	return h

# (an entrance plays when you ARRIVE, never after a claim: Rudy 2026-11-26, "the page feels like it refreshes")
func _fill(arrive: bool = false) -> void:
	d = Progress.read()
	for c in _col.get_children():
		_col.remove_child(c)
		c.queue_free()
	if not arrive:
		_scroll.keep_across_refill()   # (after a claim the list stays where it is)
	var old := _scroll.content
	if old != null:
		_scroll.set_content(null)
		old.queue_free()
	var st := Season.state(d)
	var tier := Season.tier(d)
	var prem: bool = bool(st.premium)
	# the house page header (UIKit.page_header: a finger-sized Back, was 70 x 32) with the wallet: the premium track is paid in crystals
	_col.add_child(UIKit.page_header("SEASON", _on_back, UIKit.wallet(int(d.get("coins", 0)), int(d.get("crystals", 0)))))
	# the head card
	var card := UIKit.panel(22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var big := UIKit.title(str(tier), 40, UIKit.GOLD)
	big.custom_minimum_size = Vector2(56, 0)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(big)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.add_theme_constant_override("separation", 3)
	nv.add_child(UIKit.title(Season.name_of(), 20, UIKit.TEXT))
	nv.add_child(UIKit.label("Tier %d of %d  ·  ends in %s" % [tier, Season.TIERS, Season.left_text()], 12, UIKit.SOFT))
	h.add_child(nv)
	if prem:
		h.add_child(UIKit.chip("Premium", UIKit.GOLD))
	v.add_child(h)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, 10)
	var share: float = float(Season.tier_xp(d)) / Season.TIER_XP
	bar.draw.connect(func():
		bar.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.08), 5, Vector2.ZERO), Rect2(Vector2.ZERO, bar.size))
		if share > 0.0:
			bar.draw_style_box(UIKit.pill(UIKit.CYAN, 5, Vector2.ZERO), Rect2(0, 0, maxf(bar.size.x * share, 10.0), bar.size.y)))
	v.add_child(bar)
	var note := "Every tier is yours." if tier >= Season.TIERS else "%d / %d XP to tier %d" % [Season.tier_xp(d), Season.TIER_XP, tier + 1]
	v.add_child(UIKit.label(note, 11, UIKit.SOFT))
	# the one gold button
	var wait := Season.waiting(d)
	if wait > 0:
		var go := UIKit.gold_button("CLAIM %d REWARD%s" % [wait, "" if wait == 1 else "S"], 17)
		go.custom_minimum_size = Vector2(0, 52)
		go.pressed.connect(_on_claim)
		v.add_child(go)
	elif not prem:
		var up: Button
		if DevTools.on or int(d.get("crystals", 0)) >= Season.PREMIUM_COST:
			up = UIKit.gold_button("UNLOCK PREMIUM  ·  %d crystals%s" % [Season.PREMIUM_COST, Fair.suffix(Season.PREMIUM_COST)], 15)
		else:   # a price you cannot pay: a dark button, the words in red (it still answers a tap)
			up = UIKit.ghost_button("UNLOCK PREMIUM  ·  %d crystals%s" % [Season.PREMIUM_COST, Fair.suffix(Season.PREMIUM_COST)], 15)
			for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
				up.add_theme_color_override(cn, Color(1.0, 0.55, 0.55))
		up.custom_minimum_size = Vector2(0, 52)
		up.pressed.connect(_on_premium)
		v.add_child(up)
	if not prem and wait > 0:
		var up2 := UIKit.ghost_button("Unlock the premium track  ·  %d crystals%s" % [Season.PREMIUM_COST, Fair.suffix(Season.PREMIUM_COST)], 12)
		up2.pressed.connect(_on_premium)
		v.add_child(up2)
	_col.add_child(card)
	# column names
	var names := HBoxContainer.new()
	names.add_theme_constant_override("separation", 8)
	var n0 := UIKit.label("Tier", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	n0.custom_minimum_size = Vector2(44, 0)
	names.add_child(n0)
	for nm in ["Free", "Premium"]:
		var nl := UIKit.label(nm, 11, UIKit.GOLD if nm == "Premium" else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.add_child(nl)
	_col.add_child(names)
	# the tiers
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	# the scroll bar lay over the Premium column's edge: the rows keep 10 px clear of it
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 10)
	pad.add_child(list)
	_scroll.set_content(pad)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(2, 0)
	names.add_child(gap)
	_here = null
	for t in range(1, Season.TIERS + 1):
		var reached: bool = t <= tier
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var num := Control.new()
		num.custom_minimum_size = Vector2(44, 44)
		var tn := t
		num.draw.connect(func():
			var c := Vector2(22, 22)
			if reached:
				num.draw_circle(c, 17.0, UIKit.CYAN)
			else:
				num.draw_arc(c, 16.0, 0.0, TAU, 32, Color(1, 1, 1, 0.2), 1.5, true)
			num.draw_string(UIKit.title_font(), Vector2(0, 28.0), str(tn), HORIZONTAL_ALIGNMENT_CENTER, 44.0, 15, UIKit.GOLD_INK if reached else UIKit.SOFT))
		row.add_child(num)
		for track in 2:
			var is_p: bool = track == 1
			var taken: bool = t <= int(st.prem if is_p else st.free)
			var ready: bool = reached and not taken and (prem or not is_p)
			var cell := PanelContainer.new()
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.custom_minimum_size = Vector2(0, 44)
			var edge := Color(1, 1, 1, 0.05)
			if ready:
				edge = UIKit.GOLD
			elif is_p and not taken:
				edge = Color(UIKit.GOLD, 0.25)
			cell.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.CARD_HI, 0.6 if not taken else 0.25), edge, 14, 1))
			var inner := HBoxContainer.new()
			inner.alignment = BoxContainer.ALIGNMENT_CENTER
			inner.add_theme_constant_override("separation", 8)
			inner.add_child(_reward_box(Season.reward(t, is_p, d), taken or (is_p and not prem)))
			if taken:
				inner.add_child(UIKit.label("Taken", 10, UIKit.SOFT))
			cell.add_child(inner)
			row.add_child(cell)
		list.add_child(row)
		if t == clampi(tier, 1, Season.TIERS):
			_here = row
	if arrive:
		UIKit.reveal(_col)
	await get_tree().process_frame
	await get_tree().process_frame
	if arrive and is_instance_valid(_here):   # opened: at "you are here" (after a claim it stays where it is)
		_scroll.scroll_to(maxf(_here.position.y - 60.0, 0.0), false)

func _on_back() -> void:
	if _from_store:   # back to Store > Supplies > This month, where the Season Pass banner was tapped (old numbers: store.gd OLD_TAB, OLD_OFFERS)
		get_tree().root.set_meta("store_tab", 1)
		get_tree().root.set_meta("offers_tab", 2)
		UIKit.to_tab(self, "NavStore")
	else:
		UIKit.go(self, "res://hub.tscn")

func _on_claim() -> void:
	d = Progress.read()
	var got := Season.claim_all(d)
	if got.is_empty():
		return
	Progress.write(d)
	Rewards.card(self, "Season rewards", Rewards.sum(got), {"save": d, "sub": "" if got.size() < 2 else "%d tiers claimed" % got.size()})   # MEDIUM (rewards.gd; it plays the claim sound)
	_fill()

func _on_premium() -> void:
	d = Progress.read()
	var why := Season.unlock_premium(d)
	if why != "":
		_toast(why)
		return
	Progress.write(d)
	# an unlock: the unlock moment (sweep 2026-12-02: it was a toast)
	Moment.show(self, {"title": "Premium track", "chip": "UNLOCKED", "col": UIKit.GOLD, "tex": UIKit.ic("tab_trophies", "ic_rank"),
		"text": "Every tier now pays a premium reward too, all season."})
	_fill()

func _toast(text: String) -> void:
	UIKit.toast(self, text, null, UIKit.GOLD if text.begins_with("+ ") or text.begins_with("Premium") else UIKit.TEXT, 2.2)   # the one toast (2026-11-30)
