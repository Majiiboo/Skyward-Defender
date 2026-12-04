class_name WhatsNew
extends RefCounted
# WHAT'S NEW (2026-11-10): once per build, Home shows a short list of what changed, each line
# with where to find it. Save "seen_build" = the build whose list was shown. Edit NOTES with
# every pushed build (newest things first, eight lines at most: it is a sheet, not a changelog;
# README-RUDY.md keeps the full story). Also opened from Settings > About.

const NOTES := [
	["Smoother menus", "Drawers follow your finger and pages glide, made for 120 Hz screens."],
	["New effects", "Painted bursts for base powers, hero abilities and boss explosions."],
	["Tough bugs glow red", "Elite, Champion and enraged bugs carry a red glow."],
	["Your hero on Home", "The Home fight shows the hero you picked, firing his own shots."],
	["Laser and Essences", "Energy is now Laser. Every essence is named for its element."],
	["Fairer fights", "Twenty fight bugs fixed. Guns fire at their true speed on every phone."],
	["Easier to tap", "Bigger text and buttons. One gold button for free claims in the Store."],
	["Daily gifts", "Tap the gift card to see all 30 days. Every 7th day is a mystery pod."],
]

# a NEW player has never seen any build: he is not shown a list of changes (the first-hour review found
# "What is new" as the first thing Home ever showed). His build is noted quietly; true when it was.
static func settle(save: Dictionary) -> bool:
	if save.has("seen_build"):
		return false
	save["seen_build"] = BuildInfo.BUILD
	return true

static func due(save: Dictionary) -> bool:
	return String(save.get("seen_build", "")) != BuildInfo.BUILD and int(save.get("stage_unlocked", 1)) > 1

static func mark(save: Dictionary) -> void:
	save["seen_build"] = BuildInfo.BUILD

static func show(host: Control) -> void:
	# THE HOUSE SHEET (night round 4): a hand copy of the old drawer before (flat dim, no drag, GOT IT on the
	# swipe-home strip, no z order, its own scroll box); now UIKit.sheet_frame: the body scrolls by itself
	var fr := UIKit.sheet_frame(host)
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 7)
	v.add_child(Commander.header("What's new", "Build %s" % BuildInfo.BUILD))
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
