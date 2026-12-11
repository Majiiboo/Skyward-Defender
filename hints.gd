class_name Hints
extends RefCounted
# HINTS (2026-11-10): the first-time tips, redone the way Rudy asked after dev166 ("tip boxes are
# huge, the spotlight sat on a random area, a tip pops the moment the game opens": tips went OFF).
# Since 2026-11-26 the COMMANDER says every hint (Commander.card).
# A hint is ONE small card that slides up at the bottom of a page the first time you open it once
# its feature is yours: a gold name and one line. It never dims the screen, never blocks a tap,
# never appears on Home, goes away on a tap or after HOLD seconds, and shows once (save "hints":
# [ids]). Only the systems a player would not guess are covered, not the basics.
# A page calls Hints.show(self, [ids it may show now]); the first unseen one shows, one a visit.
# Settings: a "Hints" switch (save "hints_on", default on) and Reset.
# (tips.gd, the old spotlight tips, stays switched off.)

const HOLD := 9.0
const HINTS := {
	# Heroes
	"ability":   {"title": "Ability upgrades", "text": "Spend his shards to power up his move."},
	"heroes":    {"title": "Heroes and planets", "text": "One element is strong on each planet."},
	"wingmate":  {"title": "Wingmate", "text": "A second hero flies beside you and uses his move on his own."},
	"weapon":    {"title": "Chip slots", "text": "Chips power up the weapon. More slots open as it levels."},
	"base":      {"title": "Your base", "text": "Build up to four buildings to guard your base. More slots open as you go."},
	"research":  {"title": "Research Lab", "text": "One level at a time. Drag and pinch the tree; it keeps running while the game is closed."},
	"support":   {"title": "Support drone", "text": "With a Hangar on the base, a second drone guards, heals or collects for you."},
	# Store
	"spin":      {"title": "Daily Spin", "text": "One free spin a day, in Supplies."},   # (it moved beside the daily sale, LONGEVITY-MAP.md item 7)
	"deals":     {"title": "Daily sale", "text": "Three deals a day, in Supplies."},
	# Modes
	"daily":     {"title": "Today's Mission", "text": "A new twist every day. Keep the streak."},
	"event":     {"title": "Weekly event", "text": "A themed week. Every fight earns rewards."},
	"run":       {"title": "Expedition", "text": "Reach the boss at the end. Your cards and health carry over."},
	"bossrush":  {"title": "Boss Rush", "text": "Every boss, back to back."},
	# Quests
	"contracts": {"title": "Hero contracts", "text": "Fight with a hero to collect his shards."},
	"codex":     {"title": "Collection", "text": "Everything you have met. Fill it up for crystals."},
	"weekly":    {"title": "This week", "text": "Ten goals for the week. Any day counts. Fill the track for chests."},
	# pages of their own
	"season":    {"title": "Season Pass", "text": "Every fight moves you up the track. Each step pays a reward."},
	"campaign":  {"title": "Stars and chests", "text": "Earn stars on each planet to open its chests."},
	"bounty":    {"title": "Bounties", "text": "Win a cleared stage again under one rule, for a reward."},
	"works":     {"title": "Field works", "text": "Stop here to upgrade your base for the rest of the run."},
}

static func on(save: Dictionary) -> bool:
	return bool(save.get("hints_on", true))

static func seen(save: Dictionary, id: String) -> bool:
	var h = save.get("hints", [])
	return typeof(h) == TYPE_ARRAY and h.has(id)

static func mark(save: Dictionary, id: String) -> void:
	var h = save.get("hints", [])
	if typeof(h) != TYPE_ARRAY:
		h = []
	if not h.has(id):
		h.append(id)
	save["hints"] = h

static func reset() -> void:
	var d := Progress.read()
	d["hints"] = []
	Progress.write(d)

# the first of `ids` not shown yet ("" = none, or hints are off)
static func next(save: Dictionary, ids: Array) -> String:
	if not on(save):
		return ""
	for id in ids:
		if HINTS.has(String(id)) and not seen(save, String(id)):
			return String(id)
	return ""

# show the first unseen hint of `ids` on this page; returns the id shown ("" = none)
#   top >= 0: the card sits this far from the top of the page instead of at its foot (a page whose own action starts
#   at the foot: the Expedition board, where the hero stands at the bottom; second look 2026-12-05)
# `lift`: px to raise the card by, so it sits above a page's own foot button (a mode's page: its gold PLAY)
static func show(host: Control, ids: Array, top: float = -1.0, lift: float = 0.0) -> String:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return ""
	if host.has_meta("hint_card") and is_instance_valid(host.get_meta("hint_card")):
		return ""   # one at a time
	if tour_on(host) != null:
		return ""   # a guide is playing: no plain hint on top of it
	var d := Progress.read()
	var id := next(d, ids)
	if id == "":
		return ""
	# MARKED SEEN ON ITS OK (FIRST-HOUR FIXES (g)), not as it shows: a card that timed out, or went with a page change or
	# Back, was never read; it shows again on the next visit. A tap on the card is its OK.
	var card := Commander.card(String(HINTS[id].title), String(HINTS[id].text), "calm", HOLD)   # the commander says it (commander.gd)
	var ok_btn := card.get_child(0) as BaseButton
	if ok_btn != null:
		ok_btn.pressed.connect(func() -> void:
			var d2 := Progress.read()
			if not seen(d2, id):
				mark(d2, id)
				Progress.write(d2))
	# the phone's Back closes it (AppGuard.close_top_sheet reads "back"); it is not marked seen then
	var wc: WeakRef = weakref(card)
	card.set_meta("back", func() -> void:
		var c = wc.get_ref()
		if c != null:
			_close_now(c as Control))
	if top >= 0.0:   # (moved before it joins the page: its slide-in reads its place when it is added)
		var ch: float = card.offset_bottom - card.offset_top
		card.anchor_top = 0.0
		card.anchor_bottom = 0.0
		card.offset_top = top
		card.offset_bottom = top + ch
	host.set_meta("hint_card", card)
	if top < 0.0 and lift <= 0.0 and _info_card(host) != null:
		# ABOVE THE INFO CARD (FIRST-HOUR FIXES (g)): never over the page's one gold action. The page is still laying itself
		# out as it opens (the card moved about 90 px down after the first frames), so it is measured a moment later
		var wh: WeakRef = weakref(host)
		host.get_tree().create_timer(INFO_WAIT).timeout.connect(func() -> void:
			var h := wh.get_ref() as Control
			var c := wc.get_ref() as Control
			if c == null:
				return
			if h == null or not h.is_inside_tree() or c.has_meta("closing") or h.get_meta("hint_card", null) != c:
				c.free()   # (gone before it showed: a page change, Back, or the page itself)
				return
			_enter(h, c, _lift_above(h, c)))
		return id
	_enter(host, card, lift)
	return id

const INFO_WAIT := 0.45   # (the page's own opening motion and layout settle first)

# the card joins the page `lift` px above its usual place at the foot
static func _enter(host: Control, card: Control, lift: float) -> void:
	card.offset_top -= lift   # (before it enters the tree: its slide-in reads where it stands then)
	card.offset_bottom -= lift
	host.add_child(card)
	# a sheet or pop-up opened over the page (a new child of the page) sends the hint away, so the
	# two never sit on top of each other; the first half second is the page still building itself
	var born := Time.get_ticks_msec()
	var wr: WeakRef = weakref(card)   # (the card itself in the lambda: once it was gone, the next child logged "Lambda capture was freed")
	var away := func(n: Node):
		var c = wr.get_ref()
		if c != null and n != c and Time.get_ticks_msec() - born > 500:
			c.queue_free()
	host.child_entered_tree.connect(away)
	_unhook_with(card, host, away)

# the page's info card on show (the kit's "InfoCard", or the control the page names with set_meta("hint_above", ...):
# the Heroes page's hero card); null = none
static func _info_card(host: Control) -> Control:
	var above: Control = null
	if host.has_meta("hint_above") and is_instance_valid(host.get_meta("hint_above")):
		above = host.get_meta("hint_above") as Control
	if above == null or not above.is_visible_in_tree():
		above = host.find_child("InfoCard", true, false) as Control
	if above == null or not above.is_visible_in_tree() or above.size.y <= 0.0:
		return null
	return above

# how far to raise a hint card so it sits just above the page's info card and never covers its gold button (0 = no
# info card: the card keeps its place at the foot). The card stays below the top fifth of the page.
static func _lift_above(host: Control, card: Control = null) -> float:
	var above := _info_card(host)
	if above == null:
		return 0.0
	var hr := host.get_global_rect()
	if bool(host.get_meta("hint_below", false)) and card != null:
		# (fresh review, 11 Dec) UNDER THE INFO CARD on a page whose picture is above it (Heroes > Base: over the base the
		# tip covered pad 1's ring, the Armory's "Lv.1" and the dome it talks about). It keeps its place at the foot, and
		# steps down (at most to 4 px from the foot) only as far as the info card's bottom needs.
		var ch: float = card.offset_bottom - card.offset_top
		var top_at_foot: float = hr.end.y + card.offset_top   # (offset_top is negative: from the page's foot)
		var need: float = above.get_global_rect().end.y + 6.0 - top_at_foot
		return -clampf(need, 0.0, maxf(-card.offset_bottom - 4.0, 0.0)) if ch > 0.0 else 0.0
	var gap: float = hr.end.y - above.get_global_rect().position.y   # from the page's foot up to the card's top
	return clampf(gap + 6.0 - 14.0, 0.0, maxf(hr.size.y * 0.8 - 100.0, 0.0))

# a card going away without its OK (Back, a page change): it fades as a tap would, and stays unseen
static func _close_now(c: Control) -> void:
	if c == null or not is_instance_valid(c) or c.has_meta("closing"):
		return
	if not c.is_inside_tree():   # (still waiting to come in above the info card: it simply never comes)
		c.queue_free()
		return
	c.set_meta("closing", true)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ch in c.get_children():
		if ch is Control:
			(ch as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mo := UIKit.mo()
	if mo == null:
		c.queue_free()
		return
	mo.to(c, "modulate:a", 0.0, UIKit.MotionT.FADE)   # (the house fade: Motion)
	mo.then(c, "modulate:a", c.queue_free)

# the hint card showing on `host`, closed (a page change: hub.gd _close_guides); not marked seen
static func close_card(host: Control) -> void:
	if host != null and host.has_meta("hint_card") and is_instance_valid(host.get_meta("hint_card")):
		_close_now(host.get_meta("hint_card") as Control)
		host.remove_meta("hint_card")   # (the next card may come at once: it no longer waits for this one's fade)

# (overnight review 2026-12-05) the watcher a hint or a guide puts on its page goes when the card or the guide's
# layer leaves: it used to stay for the page's whole life, one dead callback for every hint shown
static func _unhook_with(holder: Node, host: Node, f: Callable) -> void:
	var wh: WeakRef = weakref(host)
	holder.tree_exiting.connect(func() -> void:
		var h := wh.get_ref() as Node
		if h != null and h.child_entered_tree.is_connected(f):
			h.child_entered_tree.disconnect(f), CONNECT_ONE_SHOT)

# ------------------------------------------------------------------ FIRST-TIME GUIDES (tours)
# Rudy, 2026-12-02: "The merging and the elements ... all I click is 'all in' because I don't understand
# anything ... There was no introduction to elements ... They need an introduction into what they do and how
# they work, where you get them from." A TOUR is the hint grown into 2-4 short steps, said by the commander.
# REDONE 2026-12-03 (drawerfix, Rudy on his phone: the box sat far away at the top of the screen, its OK was hard to
# find, and one stayed over the elements panel until he tapped outside):
#   - the pointer (Luna's hand; her new icons/tutorial_pointer.png and _tap drop in by themselves) taps the REAL
#     control the step is about, ringed in gold: a gentle press, a ripple where it lands, a rest;
#   - the step's box sits RIGHT BESIDE that control, on the side with more room, its small tail pointing at it; on
#     screen on any phone (480 x 960 and up), out of the status bar and the gesture strip;
#   - the box has ONE obvious button (the house second style: the page keeps its one gold button) (NEXT, GOT IT on the last); a tap on the box, or on the ringed control
#     itself, also moves on (and the control does what it does: the guide never eats that tap);
#   - nothing dims and nothing is blocked; a sheet opened over the page hides the guide in that same frame and
#     brings it back when it closes; leaving the page ends it.
# A page calls Hints.tour(host, id, {target name: Control}) when it opens; a step's "at" names its target
# ("" = no pointer, the box sits low in the middle), its "tip" where on it the pointer taps ("center", the default,
# "left" or "right": a row whose numbers sit at one end is tapped at its other end, so they stay readable).
# FIXED AFTER REVIEW (drawerfixfix): the box's button is the house SECOND style (dark, cyan rim), so the page's own
# main button stays the one gold button; a very tall target (a whole list) is pointed at by its top band, so the
# box never climbs over the sheet's header and tabs. Shown once (the same save list as the hints, "hints", and the
# same Settings switch and Reset), unless `again` (the page's "?" button plays it any time).
const TOURS := {
	"forge_merge": [
		{"title": "The Forge", "at": "box", "pic": "ic_core",
			"text": "Refine: three of the same part make one better part. Alloy Scrap to Plasma Cell, Cell to Void Core."},
		{"title": "What you need", "at": "need", "tip": "left", "pic": "ic_alloy",
			"text": "What your next upgrades ask for: have / need, red when short. Tap one to see where it drops."},
		{"title": "The ladder", "at": "shelf", "pic": "ic_cell",
			"text": "Alloy, Cells, Cores. Enemies drop Alloy, tough enemies Cells, bosses Cores. Refine loads a step."},
		{"title": "Make it", "at": "go", "pic": "ic_core",
			"text": "The bottom button makes what your base is short of, or refines spare parts. It keeps what levels need."},
	],
	"forge_craft": [
		{"title": "Ready now", "at": "shelf", "pic": "ic_cell",
			"text": "All you can make this minute sits at the top. NEED = you are short. Load puts it in the forge."},
		{"title": "What it takes", "at": "box", "pic": "ic_alloy",
			"text": "What goes in sits on the left, what comes out on the right. Red is short. + and - pick how many."},
		{"title": "Make it", "at": "go", "pic": "@el",
			"text": "The bottom button makes it. Essence: pick an element first. Ascending your hero (his stars) takes HIS element."},
	],
	"elements": [
		{"title": "Six elements", "at": "list", "pic": "el_fire",
			"text": "On each planet one element hits harder."},
		{"title": "Essence", "at": "essence", "pic": "el_ice",
			"text": "Each element has its essence. A hero ascends (his stars) with his own. Bosses, Trials and the Forge give it."},
		{"title": "Any hero wins", "at": "duty", "pic": "@el",
			"text": "The right element is a small boost, not a must. A levelled favourite wins anywhere."},
	],
	"hero_element": [
		{"title": "His element", "at": "element", "pic": "@el",
			"text": "Tap to see where he is strong."},
	],
	# Home, once the bounties open (stage 6 cleared): the Map chip beside the stage name (Rudy's phone notes 7 Dec,
	# Modes 6: he never found the Campaign map, its bounties, stars and story)
	"map_bounty": [
		{"title": "Campaign map", "at": "map", "pic": "q_stage",
			"text": "Replay stages for bounties and stars."},
	],
}

static func tour_due(save: Dictionary, id: String) -> bool:
	return on(save) and TOURS.has(id) and not seen(save, id)

# play the tour `id` on `host`; true when it started
static func tour(host: Control, id: String, targets: Dictionary, again: bool = false) -> bool:
	if host == null or not is_instance_valid(host) or not host.is_inside_tree() or not TOURS.has(id):
		return false
	if host.has_meta("tour") and is_instance_valid(host.get_meta("tour")):
		return false   # one at a time
	var d := Progress.read()
	if not again and not tour_due(d, id):
		return false
	# (marked seen when its LAST step shows, _tour_step: a guide cut short by a tab change or leaving the page
	# plays again next time, so one stray tap never loses the introduction)
	if host.has_meta("hint_card") and is_instance_valid(host.get_meta("hint_card")):
		(host.get_meta("hint_card") as Node).queue_free()   # a plain hint gives way to the guide
	var layer := Control.new()
	layer.name = "Tour_" + id
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.z_index = 30
	host.add_child(layer)
	host.set_meta("tour", layer)
	var wly: WeakRef = weakref(layer)
	layer.set_meta("back", func() -> void:   # the phone's Back ends the guide (AppGuard.close_top_sheet); unseen, it plays again
		var l := wly.get_ref() as Control
		if l != null:
			l.queue_free())
	var ptr := TourPointer.new()
	ptr.set_anchors_preset(Control.PRESET_FULL_RECT)
	ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ptr)
	# a sheet opened over the page hides the guide in the same frame (the pointer's scan keeps it so after)
	var wl: WeakRef = weakref(layer)
	var hide := func(n: Node) -> void:
		var l := wl.get_ref() as Control
		if l != null and n != l and n is Control and String(n.name).contains("Sheet"):
			l.visible = false
	host.child_entered_tree.connect(hide)
	_unhook_with(layer, host, hide)
	_tour_step(layer, ptr, id, targets, 0)
	return true

# the tour now playing on `host` (null = none)
static func tour_on(host: Control) -> Control:
	if host != null and host.has_meta("tour") and is_instance_valid(host.get_meta("tour")):
		return host.get_meta("tour")
	return null

static func _tour_step(layer: Control, ptr: TourPointer, id: String, targets: Dictionary, i: int) -> void:
	if not is_instance_valid(layer):
		return
	for c in layer.get_children():
		if String(c.name).begins_with("TourCard"):
			layer.remove_child(c)
			c.queue_free()
	var steps: Array = TOURS[id]
	if i >= steps.size():   # GOT IT on the last step: only now is it seen (FIRST-HOUR FIXES (g); Back, a page change or
		var d := Progress.read()   # leaving the page end it unseen, so it plays again)
		if not seen(d, id):
			mark(d, id)
			Progress.write(d)
		layer.queue_free()
		return
	var st: Dictionary = steps[i]
	var tgt = targets.get(String(st.get("at", "")), null)
	ptr.target = tgt if (tgt is Control and is_instance_valid(tgt)) else null
	ptr.tip = String(st.get("tip", "center"))
	var last := i == steps.size() - 1
	var count := "%d/%d" % [i + 1, steps.size()] if steps.size() > 1 else ""
	var box := _tour_box(String(st.title), count, String(st.text), _step_pic(String(st.get("pic", "")), targets), "GOT IT" if last else "NEXT")
	box.name = "TourCard%d" % i
	box.custom_minimum_size.x = ptr.box_w()
	layer.add_child(box)
	ptr.box = box
	var done := [false]   # one move on per step, whichever tap comes first
	var go := func() -> void:
		if done[0] or not is_instance_valid(layer):
			return
		done[0] = true
		Sfx.play("tap", 0.9)
		_tour_step.call_deferred(layer, ptr, id, targets, i + 1)
	ptr.on_next = go
	(box.get_meta("next_btn") as Button).pressed.connect(go)
	box.gui_input.connect(func(ev: InputEvent) -> void:   # a tap on the box itself (not its button) moves on too
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			go.call())
	ptr.place_box()
	UIKit.pop_in(box, 0.94, ptr.tail_pivot())   # (grows from its tail: it comes out of the control it is about)

# THE STEP'S BOX: the commander's small face, the title (gold) and its count, one short line, a small picture of
# what the step is about, and ONE button (dark, cyan rim). Its tail (drawn by itself) points at the control.
const BOX_W := 340.0
const TAIL := 11.0

static func _tour_box(title: String, count: String, text: String, pic: Texture2D, ok: String) -> PanelContainer:
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := UIKit.box(Color(0.055, 0.09, 0.16, 0.98), Color(UIKit.CYAN, 0.6), 16, 1)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 3)
	box.add_theme_stylebox_override("panel", sb)
	box.set_meta("tail_fill", sb.bg_color)
	box.set_meta("tail_line", sb.border_color)
	box.draw.connect(func() -> void: _draw_tail(box))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	var who := Commander.face(46.0, "calm")
	who.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(who)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(col)
	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 8)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.add_child(UIKit.title(title, 15, UIKit.GOLD))
	if count != "":
		var cl := UIKit.label(count, 12, UIKit.SOFT)
		cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tr.add_child(cl)
	col.add_child(tr)
	var body := UIKit.label(text, 13, UIKit.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# (its width is known now: the box is BOX_W at most, so its height is right in the first frame)
	body.custom_minimum_size.x = BOX_W - 24.0 - roundf(46.0 * Commander.ASPECT) - 10.0 - (46.0 if pic != null else 0.0)
	col.add_child(body)
	if pic != null:
		var pr := TextureRect.new()
		pr.texture = pic
		pr.custom_minimum_size = Vector2(36, 36)
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(pr)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(foot)
	# the house SECOND button (dark, a cyan rim): the page's own main button stays the one gold button on screen
	var b := UIKit.teal_button(ok, 15)
	b.add_theme_font_override("font", UIKit.title_font())
	var nsb := b.get_theme_stylebox("normal") as StyleBoxFlat
	if nsb != null:
		nsb.border_color = Color(UIKit.CYAN, 0.75)
		nsb.set_border_width_all(1)
	b.name = "Next"
	b.custom_minimum_size = Vector2(128, 44)   # (a 44 px finger area: the floor for a tap)
	b.focus_mode = Control.FOCUS_NONE
	foot.add_child(b)
	box.set_meta("next_btn", b)
	return box

# the box's tail: a small triangle on the edge that faces the control, in the box's own colours (its base covers
# the border there, so box and tail read as one shape). Meta "tail" = Vector2(x in the box, side): side 1 = on
# the top edge pointing up, -1 = on the bottom edge pointing down, 0 = none.
static func _draw_tail(box: Control) -> void:
	var t: Vector2 = box.get_meta("tail", Vector2.ZERO)
	if t.y == 0.0:
		return
	var fill: Color = box.get_meta("tail_fill", Color(0.055, 0.09, 0.16, 0.98))
	var line: Color = box.get_meta("tail_line", Color(UIKit.CYAN, 0.6))
	var x := t.x
	var e := 1.5 if t.y > 0.0 else box.size.y - 1.5    # (just inside the edge: it covers the border's line)
	var tip := Vector2(x, -TAIL) if t.y > 0.0 else Vector2(x, box.size.y + TAIL)
	var a := Vector2(x - TAIL, e)
	var b := Vector2(x + TAIL, e)
	box.draw_colored_polygon(PackedVector2Array([a, tip, b]), fill)
	box.draw_polyline(PackedVector2Array([a, tip, b]), line, 1.0, true)

# a step's small picture: an icon name, or "@el" = the element of the hero the step is about (the page passes
# it as targets "pic"; else the hero on duty's), so "his element" never shows another element's icon
static func _step_pic(name: String, targets: Dictionary) -> Texture2D:
	if name == "":
		return null
	if name == "@el":
		var t = targets.get("pic", null)
		if t is Texture2D:
			return t
		return UIKit.element_icon(Heroes.element_of(Heroes.selected(Heroes.read(Progress.read()))))
	return UIKit.ic(name)

# capture hooks and smoke: tap the guide's button `n` times (its next steps)
static func dbg_advance(host: Control, n: int) -> void:
	for i in n:
		var lay := tour_on(host)
		if lay == null:
			return
		for c in lay.get_children():
			if String(c.name).begins_with("TourCard"):
				(c.get_meta("next_btn") as Button).pressed.emit()
				break
		await host.get_tree().process_frame
		await host.get_tree().process_frame

# the title of the step now showing ("" = no guide): smoke reads it
static func dbg_step(host: Control) -> String:
	var lay := tour_on(host)
	if lay == null:
		return ""
	for c in lay.get_children():
		if String(c.name).begins_with("TourCard"):
			return String(c.name)
	return ""

# THE POINTER: the gold ring round the control a step is about and the pointer that taps it (Luna's picture:
# icons/tutorial_pointer.png and, while it presses, tutorial_pointer_tap.png when she has painted them; her old
# hand, icons/tutorial_hand.png, until then). Its tip is found in the picture itself (its lowest solid point), so
# any pointer she paints lands on the control. It places the step's box beside the control every frame (a page
# that scrolls or settles takes the box with it), hides the whole guide while a sheet is open over the page, and
# moves the guide on when the ringed control itself is tapped (that tap still reaches the control).
class TourPointer extends Control:
	const P := 1.7            # one press: down (0.30), held (0.12), up (0.33), rest
	const LIFT := 14.0        # how far the pointer rises off the control between presses
	const HAND_H := 60.0
	var target: Control = null
	var box: Control = null
	var on_next: Callable = Callable()
	var tip := "center"      # where on the control the pointer taps: "center", "left" or "right" (a step's "tip")
	var _hand: Texture2D = null
	var _hand_tap: Texture2D = null
	var _tip := Vector2(0.27, 1.0)       # where the fingertip is in the picture (0..1 of its size)
	var _tip_tap := Vector2(0.27, 1.0)
	var _ring: StyleBoxFlat = null
	var _scan_t := 0.0
	var _t := 0.62 * 1.7      # (starts lifted: the first press comes a beat after the box)
	var _down := true         # the pointer points down (its body above the control); false = up, from below
	var _press_at := Vector2(-1e9, -1e9)

	func _ready() -> void:
		_ring = StyleBoxFlat.new()
		_ring.draw_center = false
		_ring.set_corner_radius_all(16)
		_ring.set_border_width_all(3)
		_ring.anti_aliasing = true
		if ResourceLoader.exists("res://icons/tutorial_pointer.png"):   # Luna's new pointer: no code change when it lands
			_hand = load("res://icons/tutorial_pointer.png")
			if ResourceLoader.exists("res://icons/tutorial_pointer_tap.png"):
				_hand_tap = load("res://icons/tutorial_pointer_tap.png")
		elif ResourceLoader.exists("res://icons/tutorial_hand.png"):
			_hand = load("res://icons/tutorial_hand.png")
		if _hand != null:
			_tip = Hints.tip_of(_hand, Vector2(0.27, 1.0))
		if _hand_tap != null:
			_tip_tap = Hints.tip_of(_hand_tap, _tip)
		var mo := UIKit.mo()
		if mo != null:
			mo.ambient(self, _run, _park, 30.0)   # (MOTION-STANDARD 3.8: it parks, at rest, when nobody touches)

	func _run(dt: float) -> void:
		_t += dt
		queue_redraw()

	func _park() -> void:
		_t = 0.62 * P   # at rest, lifted, no ripple
		queue_redraw()

	func target_rect() -> Rect2:
		if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
			return Rect2()
		var inv := get_global_transform().affine_inverse()
		var g := target.get_global_rect()
		return Rect2(inv * g.position, g.size)

	# the part of the control the guide rings and points at: the whole control, or only its top band when it is
	# very tall (a whole list: the box would find no room beside it and climb over the header above it)
	const TALL := 0.4
	const BAND := 90.0
	func aim_rect() -> Rect2:
		var r := target_rect()
		if r.size == Vector2.ZERO:
			return r
		var vp := get_viewport()
		var top := 8.0 + (SafeAreaMargin.top_inset(vp) if vp != null else 0.0)
		var bottom := size.y - 8.0 - (NavDock.gesture_inset(vp) if vp != null else 0.0)
		if r.size.y > TALL * (bottom - top) and r.size.y > BAND:
			r.size.y = BAND
		return r

	# the box's width on this screen
	func box_w() -> float:
		var w := size.x if size.x > 0.0 else 480.0
		return minf(BOX_W, w - 24.0)

	# where the box grows from (its tail end)
	func tail_pivot() -> Vector2:
		if box == null or not is_instance_valid(box) or box.size.x <= 0.0:
			return Vector2(0.5, 0.5)
		var t: Vector2 = box.get_meta("tail", Vector2.ZERO)
		if t.y == 0.0:
			return Vector2(0.5, 1.0)
		return Vector2(clampf(t.x / box.size.x, 0.0, 1.0), 0.0 if t.y > 0.0 else 1.0)

	func _hand_size() -> Vector2:
		if _hand == null:
			return Vector2.ZERO
		return Vector2(HAND_H * float(_hand.get_width()) / float(_hand.get_height()), HAND_H)

	# the point the pointer taps: the control's middle, or its left / right end when the step says so ("tip")
	func tap_point(r: Rect2) -> Vector2:
		var p := r.get_center()
		var edge := minf(56.0, r.size.x * 0.2)
		if tip == "left":
			p.x = r.position.x + edge
		elif tip == "right":
			p.x = r.end.x - edge
		if r.size.y <= 80.0:   # a small control: the tip near its edge on the pointer's side, so its words stay readable
			p.y = r.position.y + _inset(r) if _down else r.end.y - _inset(r)
		return p

	# how far inside the control the tip lands, from its edge on the pointer's side
	static func _inset(r: Rect2) -> float:
		return minf(10.0, r.size.y * 0.3) if r.size.y <= 80.0 else r.size.y * 0.5

	# THE BOX BESIDE THE CONTROL: on the side (below / above) with more room, its tail at the control; the pointer
	# on the other side when it fits there, else between the control and the box. Kept on screen.
	func place_box() -> void:
		if box == null or not is_instance_valid(box):
			return
		var vp := get_viewport()
		var w := box_w()
		var top := 8.0 + (SafeAreaMargin.top_inset(vp) if vp != null else 0.0)
		var bottom := size.y - 8.0 - (NavDock.gesture_inset(vp) if vp != null else 0.0)
		var bs := Vector2(w, box.get_combined_minimum_size().y)
		var r := aim_rect()
		var pos := Vector2((size.x - w) * 0.5, bottom - bs.y - 24.0)
		var tail := Vector2.ZERO
		if r.size != Vector2.ZERO:
			var reach := maxf(HAND_H - _inset(r) + 6.0, 0.0) if _hand != null else 0.0   # the pointer past the control's edge
			var below := bottom - r.end.y
			var above := r.position.y - top
			var box_below := below >= above
			var other_room := above if box_below else below
			# (no room for the pointer on the other side: it stands between, lifted clear of the tail)
			var push := 0.0 if other_room >= reach + LIFT else reach + LIFT
			_down = box_below if push == 0.0 else not box_below
			var tp := tap_point(r)
			var gap := TAIL + 4.0 + push
			pos.x = clampf(tp.x - w * 0.5, 12.0, maxf(size.x - 12.0 - w, 12.0))
			if box_below:
				pos.y = r.end.y + gap
			else:
				pos.y = r.position.y - gap - bs.y
			pos.y = clampf(pos.y, top, maxf(bottom - bs.y, top))
			var tx := clampf(tp.x - pos.x, 22.0, w - 22.0)
			# the tail only when the box really sits beside the control (clamped onto it on a tiny screen: none)
			if box_below and pos.y >= r.end.y + TAIL - 0.5:
				tail = Vector2(tx, 1.0)
			elif not box_below and pos.y + bs.y <= r.position.y - TAIL + 0.5:
				tail = Vector2(tx, -1.0)
		pos = pos.round()
		if box.position != pos or box.size != bs:
			box.position = pos
			box.size = bs
		if box.get_meta("tail", Vector2.ZERO) != tail:
			box.set_meta("tail", tail)
			box.queue_redraw()

	func _process(_delta: float) -> void:
		var layer := get_parent() as Control
		var host := layer.get_parent() if layer != null else null
		if host != null:
			_scan_t = 0.0   # (every frame: a sheet opened over the page hides the guide in the frame it shows)
			var sheet := false
			for c in host.get_children():
				if c != layer and c is Control and String(c.name).contains("Sheet"):   # (only Controls: SheetDrag is a plain Node named "SheetDrag" on every sheet_frame layer)
					sheet = true
					break
			# a sheet opened higher up, over the host (Sources opens on the page's top Control, so its "where it
			# drops" sheet is not the host's child when the guide plays on another sheet): any "*Sheet" added
			# after the branch that holds the guide, at every level up to the scene's top
			var n: Node = host
			while not sheet and n != null and n.get_parent() is Control:
				var par := n.get_parent()
				for j in range(n.get_index() + 1, par.get_child_count()):
					var sib := par.get_child(j)
					if sib is Control and String(sib.name).contains("Sheet"):
						sheet = true
						break
				n = par
			layer.visible = not sheet
		place_box()

	# a tap on the ringed control moves the guide on; the tap itself goes on to the control
	func _input(ev: InputEvent) -> void:
		if not on_next.is_valid() or Gesture.sending() or not is_visible_in_tree():
			return
		if not (ev is InputEventMouseButton) or (ev as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
			return
		var mb := ev as InputEventMouseButton
		var g := target.get_global_rect().grow(6.0)
		if mb.pressed:
			_press_at = mb.position if g.has_point(mb.position) else Vector2(-1e9, -1e9)
		elif _press_at.x > -1e8:
			var ok := g.has_point(mb.position) and mb.position.distance_to(_press_at) < Gesture.SLOP * 2.0
			_press_at = Vector2(-1e9, -1e9)
			if ok:
				on_next.call()

	func _draw() -> void:
		var r := aim_rect()
		if r.size == Vector2.ZERO:
			return
		var u := fposmod(_t, P) / P
		var glow: float = 0.5 + 0.5 * cos(u * TAU)   # (the ring is brightest when the pointer presses)
		_ring.border_color = Color(1.0, 0.86, 0.35, 0.5 + 0.5 * (1.0 - glow))
		draw_style_box(_ring, r.grow(4.0 + 2.0 * (1.0 - glow)))
		if _hand == null:
			return
		# the press: down 0.30, held 0.12, up 0.33, at rest the rest (smooth both ways: no jerk at the turn)
		var lift := 1.0
		var pressing := false
		if u < 0.30:
			lift = 1.0 - _smooth(u / 0.30)
		elif u < 0.42:
			lift = 0.0
			pressing = true
		elif u < 0.75:
			lift = _smooth((u - 0.42) / 0.33)
		var tp := tap_point(r)
		# the ripple where it lands: a ring that grows and fades over half a second
		var since := (u - 0.30) * P
		if since >= 0.0 and since < 0.55:
			var k := since / 0.55
			var rad := 8.0 + 26.0 * (1.0 - pow(1.0 - k, 3.0))
			var a := 0.75 * (1.0 - k)
			draw_circle(tp, rad, Color(1.0, 0.86, 0.35, a * 0.18))
			draw_arc(tp, rad, 0.0, TAU, 40, Color(1.0, 0.9, 0.5, a), 2.5, true)
		var tex: Texture2D = _hand_tap if (pressing and _hand_tap != null) else _hand
		var tip: Vector2 = _tip_tap if (pressing and _hand_tap != null) else _tip
		var hs := _hand_size()
		var sq := 0.96 if pressing else 1.0   # (a touch smaller while it presses)
		var sz := hs * sq
		var off := LIFT * lift
		if _down:   # body above the control, tip on it
			var at := Vector2(tp.x - sz.x * tip.x, tp.y - sz.y * tip.y - off)
			draw_texture_rect(tex, Rect2(at, sz), false)
		else:       # body below, pointing up (the picture flipped)
			var at2 := Vector2(tp.x - sz.x * tip.x, tp.y + sz.y * tip.y + off)
			draw_set_transform(at2, 0.0, Vector2(1, -1))
			draw_texture_rect(tex, Rect2(Vector2.ZERO, sz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	static func _smooth(x: float) -> float:
		var c := clampf(x, 0.0, 1.0)
		return c * c * (3.0 - 2.0 * c)

# the fingertip of a pointer picture (0..1 of its size): the middle of its lowest solid row. `fallback` when the
# picture cannot be read (a VRAM-compressed import).
static func tip_of(tex: Texture2D, fallback: Vector2) -> Vector2:
	if tex == null:
		return fallback
	var img := tex.get_image()
	if img == null or img.is_empty():
		return fallback
	if img.is_compressed():
		if img.decompress() != OK:
			return fallback
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h - 1, int(h * 0.5), -1):
		var x0 := -1
		var x1 := -1
		for x in range(0, w, 2):
			if img.get_pixel(x, y).a > 0.5:
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 >= 0:
			return Vector2((float(x0 + x1) * 0.5) / float(w), float(y) / float(h))
	return fallback
