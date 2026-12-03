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
	"ability":   {"title": "Ability upgrades", "text": "Three upgrades for his move, bought with his shards. Shards: Modes > Trials, Quests > Career."},
	"heroes":    {"title": "Heroes and planets", "text": "Each planet is weak to one element. Tap a locked face to see what a hero costs."},
	"wingmate":  {"title": "Wingmate", "text": "A second hero you own flies in support: half his passive, and his ability fires by itself."},
	"weapon":    {"title": "Chip slots", "text": "A chip is a power-up for the weapon. Slots open at Lv.10, 20 and 30. Try shows one at work."},
	"base":      {"title": "Your base", "text": "Up to four buildings; slots open at stages 5, 10 and 18. Each gives a bonus and a perk at Lv.5."},
	"research":  {"title": "Research Lab", "text": "One project at a time. It keeps running while the game is closed."},
	"support":   {"title": "Support drone", "text": "With a Hangar on the base, a second drone guards, heals or collects for you."},
	# Store
	"spin":      {"title": "Daily Spin", "text": "Offers > Daily: one free spin a day."},
	"deals":     {"title": "Today's deals", "text": "Offers > Daily: three deals a day, a third or more off, each once."},
	# Modes
	"daily":     {"title": "Today's Mission", "text": "A new scenario every day. Three steps to win, and a streak."},
	"event":     {"title": "Weekly event", "text": "A themed week. Every fight earns points toward ten rewards."},
	"run":       {"title": "Expedition", "text": "Reach the last platform of each stage. Cards, health and the base carry all the way."},
	"bossrush":  {"title": "Boss Rush", "text": "Every boss you have beaten, in a row, against the clock."},
	# Quests
	"contracts": {"title": "Hero contracts", "text": "Career: fight with a hero to fill his contracts. They pay his own shards, which his Ascend needs."},
	"codex":     {"title": "Collection", "text": "Everything you have met. Each quarter of a category pays crystals."},
	# pages of their own
	"season":    {"title": "Season Pass", "text": "Fights and daily quests earn season XP. Every 100 XP is a tier with a reward."},
	"campaign":  {"title": "Stars and chests", "text": "Three stars a stage. 10, 20 and 30 stars on a planet each open a chest."},
	"bounty":    {"title": "Bounties", "text": "A medal on a cleared stage: win it again under one rule, for a one-time reward."},
	"works":     {"title": "Field works", "text": "A Field works stop bolts an upgrade onto the base for the rest of the expedition."},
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
static func show(host: Control, ids: Array) -> String:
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
	mark(d, id)
	Progress.write(d)
	var card := Commander.card(String(HINTS[id].title), String(HINTS[id].text), "calm", HOLD)   # the commander says it (commander.gd)
	host.add_child(card)
	host.set_meta("hint_card", card)
	# a sheet or pop-up opened over the page (a new child of the page) sends the hint away, so the
	# two never sit on top of each other; the first half second is the page still building itself
	var born := Time.get_ticks_msec()
	var wr: WeakRef = weakref(card)   # (the card itself in the lambda: once it was gone, the next child logged "Lambda capture was freed")
	host.child_entered_tree.connect(func(n: Node):
		var c = wr.get_ref()
		if c != null and n != c and Time.get_ticks_msec() - born > 500:
			c.queue_free())
	return id

# ------------------------------------------------------------------ FIRST-TIME GUIDES (tours)
# Rudy, 2026-12-02: "The merging and the elements ... all I click is 'all in' because I don't understand
# anything ... There was no introduction to elements ... They need an introduction into what they do and how
# they work, where you get them from." A TOUR is the hint grown into 2-4 short steps, said by the same
# commander on the same comms card (Commander.card): "1/3" after her title, a small picture of what the step
# is about, NEXT (GOT IT on the last). Luna's pointing hand (icons/tutorial_hand.png, the stage-1 lesson's)
# bobs over the REAL control the step is about, ringed in gold. The card sits at the foot of the page, or at its
# top when the control is low. A tap on the card is the next step. Nothing dims and nothing is blocked: the
# page under it still works; a sheet opened over the page hides the guide until it closes; leaving the page
# ends it.
# A page calls Hints.tour(host, id, {target name: Control}) when it opens; a step's "at" names its target
# ("" = no hand). Shown once (the same save list as the hints, "hints", and the same Settings switch and
# Reset), unless `again` (the page's "?" button plays it any time).
const TOURS := {
	"forge_merge": [
		{"title": "The Forge", "at": "box", "pic": "ic_core",
			"text": "Three of the same part make one better part: Alloy Scrap to Plasma Cell, Cell to Void Core."},
		{"title": "What you need", "at": "need", "pic": "ic_alloy",
			"text": "What your hero's next weapon level asks for: have / need, red when short. Tap one to see where it drops."},
		{"title": "Your parts", "at": "shelf", "pic": "ic_cell",
			"text": "Bugs drop Alloy, tough bugs Cells, bosses Cores. Tap a part to put it in. The i says where it comes from."},
		{"title": "Merge", "at": "go", "pic": "ic_core",
			"text": "The gold button makes what your next level is short of, or merges spare parts. It keeps what levels need."},
	],
	"forge_craft": [
		{"title": "Craft", "at": "shelf", "pic": "ic_cell",
			"text": "Recipes turn spare parts into what high levels and stars ask for. NEED = your hero is short of it."},
		{"title": "What it takes", "at": "box", "pic": "ic_alloy",
			"text": "The forge shows have / need for the recipe you picked. Red is short. + and - pick how many."},
		{"title": "Make it", "at": "go", "pic": "@el",
			"text": "The gold button makes it. Essence: pick an element first. Ranking up your hero (his stars) takes HIS element."},
	],
	"elements": [
		{"title": "Six elements", "at": "list", "pic": "el_fire",
			"text": "Every hero has one. Each planet's bugs take 20% more from one element and 10% less from another."},
		{"title": "Essence", "at": "essence", "pic": "el_ice",
			"text": "Each element has its essence. Ranking up a hero (his stars) takes his own. Bosses, Trials and the Forge give it."},
		{"title": "Any hero wins", "at": "duty", "pic": "@el",
			"text": "The right element is a small boost, not a must. A levelled favourite wins anywhere."},
	],
	"hero_element": [
		{"title": "His element", "at": "element", "pic": "@el",
			"text": "Tap his element: where he hits harder, the essence his rank-ups need, and where it drops."},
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
	var ptr := TourPointer.new()
	ptr.set_anchors_preset(Control.PRESET_FULL_RECT)
	ptr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ptr)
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
	if i >= steps.size():
		layer.queue_free()
		return
	var st: Dictionary = steps[i]
	var tgt = targets.get(String(st.get("at", "")), null)
	ptr.target = tgt if (tgt is Control and is_instance_valid(tgt)) else null
	var last := i == steps.size() - 1
	if last:   # seen once its last step shows (not at the start: see tour)
		var d := Progress.read()
		if not seen(d, id):
			mark(d, id)
			Progress.write(d)
	var title := "%s   %d/%d" % [String(st.title), i + 1, steps.size()] if steps.size() > 1 else String(st.title)
	var pic: Texture2D = _step_pic(String(st.get("pic", "")), targets)
	var card := Commander.card(title, String(st.text), "calm", 0.0, CARD_H, "GOT IT" if last else "NEXT", pic)   # (no timer: it stays until NEXT)
	card.name = "TourCard%d" % i
	card.z_index = 0   # (inside the layer, which already stands above the page)
	# the card stays clear of the control it is about: at the top of the page when that control is low, and
	# always at the top on a sheet (its pinned Close and its last lines sit at the foot)
	var r := ptr.target_rect()
	var on_sheet := String(layer.get_parent().name).contains("Sheet")
	ptr.at_end = on_sheet
	if on_sheet or (r.size != Vector2.ZERO and r.get_center().y > layer.get_viewport_rect().size.y * 0.5):
		card.set_anchors_preset(Control.PRESET_TOP_WIDE)
		card.offset_left = 12.0
		card.offset_right = -12.0
		card.offset_top = 30.0 + SafeAreaMargin.top_inset(layer.get_viewport())   # her head (taller than the card) stays on screen
		card.offset_bottom = card.offset_top + CARD_H
	layer.add_child(card)
	var b := card.get_child(0) as Button
	b.pressed.connect(func():
		Sfx.play("tap", 0.9)
		_tour_step.call_deferred(layer, ptr, id, targets, i + 1))

const CARD_H := 100.0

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

# capture hooks and smoke: tap the guide's card `n` times (its next steps)
static func dbg_advance(host: Control, n: int) -> void:
	for i in n:
		var lay := tour_on(host)
		if lay == null:
			return
		for c in lay.get_children():
			if String(c.name).begins_with("TourCard"):
				(c.get_child(0) as Button).pressed.emit()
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

# the gold ring round the control a step is about, and Luna's hand bobbing over it (under it, pointing up,
# when the control is near the top of the screen). It also hides the whole guide while a sheet is open over
# the page (the "i" of a part opens one) and brings it back when the sheet closes.
class TourPointer extends Control:
	var target: Control = null
	var _hand: Texture2D = null
	var at_end := false   # point at the right end of a wide target (a guide on a sheet), not its middle

	func _ready() -> void:
		if ResourceLoader.exists("res://icons/tutorial_hand.png"):
			_hand = load("res://icons/tutorial_hand.png")

	func target_rect() -> Rect2:
		if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
			return Rect2()
		var inv := get_global_transform().affine_inverse()
		var g := target.get_global_rect()
		return Rect2(inv * g.position, g.size)

	func _process(_delta: float) -> void:
		var layer := get_parent() as Control
		var host := layer.get_parent() if layer != null else null
		if host != null:
			var sheet := false
			for c in host.get_children():
				if c != layer and String(c.name).contains("Sheet"):
					sheet = true
			# a sheet opened higher up, over the host (Sources opens on the page's top Control, so its "where it
			# drops" sheet is not the host's child when the guide plays on another sheet): any "*Sheet" added
			# after the branch that holds the guide, at every level up to the scene's top
			var n: Node = host
			while not sheet and n != null and n.get_parent() is Control:
				var par := n.get_parent()
				for j in range(n.get_index() + 1, par.get_child_count()):
					if String(par.get_child(j).name).contains("Sheet"):
						sheet = true
						break
				n = par
			layer.visible = not sheet
		queue_redraw()

	func _draw() -> void:
		var r := target_rect()
		if r.size == Vector2.ZERO:
			return
		var t := float(Time.get_ticks_msec()) / 1000.0
		var p: float = 0.5 + 0.5 * sin(t * 6.0)
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_corner_radius_all(16)
		ring.set_border_width_all(3)
		ring.border_color = Color(1.0, 0.86, 0.35, 0.55 + 0.45 * p)
		ring.anti_aliasing = true
		draw_style_box(ring, r.grow(4.0 + 2.0 * p))
		if _hand == null:
			return
		var hh := 48.0 if at_end else 64.0   # (smaller on a sheet: its lines sit close together)
		var hw := hh * float(_hand.get_width()) / float(_hand.get_height())
		var cx := r.get_center().x
		if at_end and r.size.x > 200.0:   # on a sheet the rows are packed with words: point at the right end, where the row is empty
			cx = r.end.x - 26.0
		var x := clampf(cx, hw, size.x - hw)
		if r.position.y > hh + 60.0:   # above it, pointing down
			var tip := Vector2(x, r.position.y - 2.0 - 8.0 * p)
			draw_texture_rect(_hand, Rect2(tip.x - hw * 0.27, tip.y - hh, hw, hh), false)
		else:   # under it, pointing up (the picture flipped)
			var tip2 := Vector2(x, minf(r.end.y, size.y - hh - 8.0) + 2.0 + 8.0 * p)
			draw_set_transform(Vector2(tip2.x - hw * 0.27, tip2.y + hh), 0.0, Vector2(1, -1))
			draw_texture_rect(_hand, Rect2(0, 0, hw, hh), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

