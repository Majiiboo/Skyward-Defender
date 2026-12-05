class_name Welcome
extends RefCounted
# WELCOME BACK (2026-11-10). When you open the game after AWAY_S or more away, Home shows one
# sheet: how long you were gone, a small gift for every day away (up to MAX_DAYS), and the list
# of what is waiting (Patrol loot, finished research, the free chest, the free spin, today's
# challenge, season rewards, quests). It ties the come-back systems together so nothing is missed.
# Save "last_seen": unix seconds of the last time Home opened.
#   Welcome.check(save) -> {} or {"away_s", "gift", "items"} (it stamps last_seen and grants the gift)
#   Welcome.show(host, info)

const AWAY_S := 4 * 3600
const GIFT_FROM_S := 20 * 3600
const MAX_DAYS := 3
const GIFT_DAY := {"coins": 300, "crystals": 2}   # (crystals were 5 a day away, REVIEW-pods.md)

static func gift_for(away_s: int) -> Dictionary:
	if away_s < GIFT_FROM_S:
		return {}
	var days := clampi(int(floor(away_s / 86400.0 + 0.2)), 1, MAX_DAYS)
	return {"coins": int(GIFT_DAY.coins) * days, "crystals": int(GIFT_DAY.crystals) * days}

# what is waiting right now: [[icon name, text], ...]
static func items(save: Dictionary) -> Array:
	var out: Array = []
	var at := Progress.attention(save)
	if bool(at.patrol):
		out.append(["tab_drone", "Patrol has loot to collect"])
	if Research.ready(save):
		out.append(["ic_lab", "Research is ready"])
	elif Research.can_start_any(save):   # (free AND something it can start: not after the whole tree, not when broke)
		out.append(["ic_lab", "The research lab is free"])
	if load("res://store.gd").free_waiting(save):
		out.append(["ic_chest_u", "A free supply pod is waiting"])
	if Spin.free_ready(save):
		out.append(["ic_gift", "Your free spin is ready"])
	if Promotion.daily_open(save) and not Promotion.daily_done(save):
		out.append(["tab_daily", "A new Mission today"])
	if Season.claimable(save):
		out.append(["tab_trophies", "Season rewards to claim"])
	if bool(at.quests):
		out.append(["tab_career", "Quests to claim"])
	if Events.open(save):
		out.append(["event", "%s: ends in %s" % [String(Events.theme().name), Events.left_text()]])
	return out

static func check(save: Dictionary) -> Dictionary:
	var now := int(Time.get_unix_time_from_system())
	var last := int(save.get("last_seen", 0))
	save["last_seen"] = maxi(now, last)   # never backwards: a clock moved ahead and back cannot pay the gift again (night round 4)
	if last <= 0 or now - last < AWAY_S or int(save.get("stage_unlocked", 1)) <= 3:
		return {}
	var away := now - last
	var gift := gift_for(away)
	if not gift.is_empty():
		Progress.grant(save, gift)
	return {"away_s": away, "gift": gift, "items": items(save), "save": save}   # (the save after the gift: the tiles read it, phase 4)

static func away_text(s: int) -> String:
	if s >= 86400:
		return "%d day%s" % [s / 86400, "" if s / 86400 == 1 else "s"]
	return "%dh %02dm" % [s / 3600, (s % 3600) / 60]

static func show(host: Control, info: Dictionary) -> void:
	# THE HOUSE SHEET (night round 4): a hand copy of the old drawer before (flat dim, no drag, the gold button on the
	# swipe-home strip, no z order so a first-time hint card drew over it, its own scroll box sized by hand); now
	# UIKit.sheet_frame: the body scrolls by itself on a short phone
	var fr := UIKit.sheet_frame(host)
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 8)
	v.add_child(Commander.header("Welcome back", "You were away %s" % away_text(int(info.away_s))))
	var gift: Dictionary = info.get("gift", {})
	if not gift.is_empty():
		var gp := PanelContainer.new()
		gp.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.GOLD, 0.12), Color(UIKit.GOLD, 0.7), 16, 1))
		var gm := MarginContainer.new()
		for side in ["left", "right", "top", "bottom"]:
			gm.add_theme_constant_override("margin_" + side, 10)
		var gh := HBoxContainer.new()
		gh.alignment = BoxContainer.ALIGNMENT_CENTER
		gh.add_theme_constant_override("separation", 14)
		gh.add_child(UIKit.title("A gift for coming back", 14, UIKit.GOLD))
		var sv: Dictionary = info.get("save", {})   # (phase 4: the save check() had, or read once: each read parses the whole save)
		if sv.is_empty():
			sv = Progress.read()
		for git in Rewards.items(gift):   # the same reward tiles as everywhere (rewards.gd)
			gh.add_child(Rewards.tile(git, Vector2(88, 104), sv))   # (88 wide: a "Now ..." line of 7 figures was clipped at 78)
		gm.add_child(gh)
		gp.add_child(gm)
		v.add_child(gp)
	var list: Array = info.get("items", [])
	if list.is_empty():
		v.add_child(UIKit.label("Nothing is waiting. Back to the fight.", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	# A LONG LIST SCROLLS (visual check 2026-12-03): eight rows ran the sheet off the top of a short phone (480x800).
	# The house sheet's body scrolls by itself now (sheet_frame), with LET'S GO pinned under it (night round 4)
	var rows: Container = v
	# (phase 4: one box for every row, its own margins in place of a MarginContainer a row: the same look, fewer nodes
	# in the frame the sheet is built)
	var rs := UIKit.box(Color(UIKit.CARD_HI, 0.5), Color(1, 1, 1, 0.04), 14, 1)
	rs.content_margin_left = 22
	rs.content_margin_right = 22
	rs.content_margin_top = 14
	rs.content_margin_bottom = 14
	for it in list:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", rs)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var ic := TextureRect.new()
		var tx: Texture2D = UIKit.ic(String(it[0]))
		ic.texture = tx if tx != null else Icons.get_icon(String(it[0]))
		ic.custom_minimum_size = Vector2(26, 26)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(ic)
		h.add_child(UIKit.label(String(it[1]), 13, UIKit.TEXT))
		row.add_child(h)
		rows.add_child(row)
	var go := UIKit.gold_button("LET'S GO", 17)
	go.custom_minimum_size = Vector2(0, 52)
	go.pressed.connect(fr.close)
	(fr.foot as VBoxContainer).add_child(go)
