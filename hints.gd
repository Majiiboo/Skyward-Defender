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

