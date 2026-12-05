class_name WhatsNew
extends RefCounted
# WHAT'S NEW (2026-11-10): a short list of what changed in this build, each line with where to find it. It opens
# ONLY when asked: the Home menu (hub.gd _menu_popup) and Settings > About. It used to pop up by itself on the first
# Home of a new build; Rudy's phone notes 2026-12-05 (item 2): no more. While this build's notes are unseen, a red
# dot sits on Home's menu button and on the menu's What's New row (WhatsNew.due); opening the sheet clears it.
# Save "seen_build" = the build whose notes were opened. Edit NOTES with every pushed build (newest things first,
# eight lines at most: it is a sheet, not a changelog; README-RUDY.md keeps the full story).

# its one name, wherever it shows (the Home menu, Settings, the sheet): overnight UI review 2026-12-05 found three
const TITLE := "What's New"

const NOTES := [
	["Heat", "Beat stage 60, then turn up the Heat on any planet for new rewards."],
	["Watch the sky", "Target circles drop where you fly, and Scrap fires homing missiles. Keep moving."],
	["This week", "Ten goals a week in Quests. Fill the track for five chests."],
	["Recruit", "Tap the beacon on Home: open Recruit Beacons on their own platform."],
	["Building Sets", "Base > Sets shows each set's bonus. Your Core Pulse is on Loadout."],
	["Marks", "Every beacon gives a Mark. Spend Marks on the hero you want."],
	["Expedition 1", "Real paths to choose: gold to fight, green to supplies, red for elites."],
	["Patrol", "Collect any time. Fill it at once with Fuel, twice a day."],
]

# a NEW player has never seen any build: he is not shown a list of changes (the first-hour review found
# "What is new" as the first thing Home ever showed). His build is noted quietly (no dot); true when it was.
static func settle(save: Dictionary) -> bool:
	if save.has("seen_build"):
		return false
	save["seen_build"] = BuildInfo.BUILD
	return true

# this build's notes are unseen: the red dot on Home's menu button and on the menu's What's New row (never a pop-up)
static func due(save: Dictionary) -> bool:
	return String(save.get("seen_build", "")) != BuildInfo.BUILD and int(save.get("stage_unlocked", 1)) > 1

static func mark(save: Dictionary) -> void:
	save["seen_build"] = BuildInfo.BUILD

# opening the sheet is seeing the notes: the dot goes (one write, only while it was due)
static func show(host: Control) -> void:
	var sv := Progress.read()
	if due(sv):
		mark(sv)
		Progress.write(sv)
	# THE HOUSE SHEET (night round 4): a hand copy of the old drawer before (flat dim, no drag, GOT IT on the
	# swipe-home strip, no z order, its own scroll box); now UIKit.sheet_frame: the body scrolls by itself
	var fr := UIKit.sheet_frame(host)
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 7)
	v.add_child(Commander.header(WhatsNew.TITLE, "Build %s" % BuildInfo.BUILD))
	# big, easy text; the list scrolls with the sheet's body (Rudy, dev265: small writing in a lot of boxes)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	v.add_child(list)
	for n in NOTES:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.CARD_HI, 0.5), Color(1, 1, 1, 0.04), 18, 1))
		var m := MarginContainer.new()
		for side in ["left", "right"]:
			m.add_theme_constant_override("margin_" + side, 16)
		for side in ["top", "bottom"]:
			m.add_theme_constant_override("margin_" + side, 12)
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 5)
		var head := UIKit.title(String(n[0]), 18, UIKit.GOLD)
		head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rv.add_child(head)
		var body := UIKit.label(String(n[1]), 15, UIKit.TEXT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rv.add_child(body)
		m.add_child(rv)
		row.add_child(m)
		list.add_child(row)
	var go := UIKit.gold_button("GOT IT", 17)
	go.custom_minimum_size = Vector2(0, 50)
	go.pressed.connect(fr.close)
	(fr.foot as VBoxContainer).add_child(go)
