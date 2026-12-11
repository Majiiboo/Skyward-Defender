extends "res://tools/dev/rv_taps.gd"
# THE REVIEWER'S FAST TAPS for w1_store (REVIEW-w1_store.md "Review"): real touches on every new thing you tap.
# Same needs as tap_storm.gd (a window, an override.cfg with its own save folder). Env: TS_SAVE.
#   SUPPLIES   the three new sub-tabs tapped in a mixed order 2, 5 and 12 frames apart: every tap counts, the page
#              that stands at the end is the one tapped last, exactly one sub-tab row, its own content under it
#   SHELVES    the Trophy Wall's shelf chips inside Quests > Milestones, the same way
#   CLAIM      a trophy with crystals waiting tapped twice 2 frames apart: paid once, exactly its tiers
#   EXPLORER   the Explorer row the same way
#   ALL        "Claim all" tapped twice: every waiting milestone paid once
#   LOOK       a wardrobe card tapped twice 2 frames apart: one preview sheet
#   FUEL       the Fuel top-up's wide card: one tap asks or pays 50 for +30, never more
# Pictures of the page after each storm go to captures_review/rv_w1_store/t_*.png.

var _wrong := 0

func _bad(text: String) -> void:
	_wrong += 1
	print("  WRONG: " + text)

func _strip(pg: Node, style: int) -> TabStrip:
	for n in pg.find_children("*", "TabStrip", true, false):
		var ts := n as TabStrip
		if ts.style == style and ts.is_visible_in_tree() and _seen(ts.cells[0]):
			return ts
	return null

func _owed(id: String) -> int:
	var n := 0
	for t in Progress.trophies(Progress.read()):
		if id == "" or String(t.def.id) == id:
			for tier in range(int(t.claimed), int(t.reached)):
				n += int(Progress.TROPHY_REWARD[tier].crystals)
	return n

func _crystals() -> int:
	return int(Progress.read().get("crystals", 0))

func _sheets(pg: Node) -> int:
	var n := 0
	var walk: Array = [root]
	while not walk.is_empty():
		var nd: Node = walk.pop_back()
		if nd is Control and nd.has_meta("sheet_drag") and not nd.is_queued_for_deletion():
			n += 1
		for c in nd.get_children():
			walk.append(c)
	return n

func _close_sheets() -> void:
	for i in 4:
		var walk: Array = [root]
		while not walk.is_empty():
			var nd: Node = walk.pop_back()
			if nd is Control and nd.has_meta("sheet_drag") and not nd.is_queued_for_deletion():
				UIKit.close_sheet(nd as Control)
			for c in nd.get_children():
				walk.append(c)
		await _frames(30)

func _run() -> void:
	_out = "captures_review/rv_w1_store"
	var s := Progress.read()
	var now := int(Time.get_unix_time_from_system())
	s["energy"] = 10
	s["energy_t"] = now
	s["crystals"] = 500
	var stats: Dictionary = s.get("stats", {})
	stats["kills"] = maxf(float(stats.get("kills", 0.0)), 4000.0)
	stats["gems"] = maxf(float(stats.get("gems", 0.0)), 600.0)
	s["stats"] = stats
	Progress.write(s)
	await _home()
	await _supplies()
	await _looks()
	await _milestones()
	print("RV_W1 TAPS: %d of %d taps lost, %d wrong" % [_lost_all, _n_all, _wrong])
	quit(0)

func _supplies() -> void:
	await _open_wait("NavStore")
	await _frames(60)
	var st := _page()
	var main := _strip(st, TabStrip.MAIN)
	await _tap_btn(UIKit.tab_button(main, 1) as Button)
	await _frames(60)
	for gap in [2, 5, 12]:
		var lost := 0
		var n := 0
		var want := -1
		for i in [1, 2, 0, 2, 1, 0, 1, 0, 2, 0, 1, 2, 0, 1]:
			var sub := _strip(st, TabStrip.SUB)
			if sub == null or sub.cells.size() < 3:
				_bad("Supplies: no row of three sub-tabs to tap")
				break
			n += 1
			if await _tap_btn(sub.cells[int(i)] as Button):
				want = int(i)
			else:
				lost += 1
			await _frames(gap)
		await _frames(50)
		_count("SUPPLIES (sub-tabs %2d frames apart)" % gap, lost, n)
		var page: Node = st.get("_page")
		var rows := 0
		for c in page.get_children():
			rows += 1 if String(c.name).begins_with("SupplySubs") and not c.is_queued_for_deletion() else 0
		var mark: String = ["TodayFree", "CoinPacks", "HeadSpecial"][maxi(want, 0)]
		if int(st.get("_supply_sub")) != want or rows != 1 or page.get_node_or_null(mark) == null:
			_bad("Supplies after the storm: sub %d open (tapped %d last), %d sub-tab rows, %s %s" % [int(st.get("_supply_sub")), want, rows, mark, "there" if page.get_node_or_null(mark) != null else "MISSING"])
		await _shot("t_supplies_storm_%d" % gap)
	# the Fuel top-up's wide card
	var sub1 := _strip(st, TabStrip.SUB)
	await _tap_btn(sub1.cells[1] as Button)
	await _frames(50)
	var fuel := (st.get("_page") as Node).find_child("FuelRefill", true, false) as Button
	if fuel == null:
		_bad("Coins & Fuel: no Fuel card")
	else:
		var c0 := _crystals()
		var e0 := int(Progress.read().get("energy", 0))
		var fat := fuel.get_global_rect().get_center()
		await _tap(fat)
		await _frames(2)
		await _tap(fat)   # (the card was rebuilt by the first buy: the second tap lands on the new one, a second buy)
		await _frames(70)
		var c1 := _crystals()
		var e1 := int(Progress.read().get("energy", 0))
		print("FUEL card, two taps: crystals %d -> %d, fuel %d -> %d, sheets open %d" % [c0, c1, e0, e1, _sheets(st)])
		if not ((c1 == c0 and e1 == e0) or (c0 - c1 == Energy.REFILL_PRICE and e1 - e0 == Energy.REFILL) or (c0 - c1 == 2 * Energy.REFILL_PRICE and e1 - e0 == 2 * Energy.REFILL)):
			_bad("Fuel card: paid %d crystals for %d Fuel" % [c0 - c1, e1 - e0])
		await _shot("t_fuel_card_tapped")
		await _close_sheets()

func _looks() -> void:
	var st := _page()
	var main := _strip(st, TabStrip.MAIN)
	var lb := UIKit.tab_button(main, 2) as Button
	if lb == null or not lb.is_visible_in_tree():
		print("LOOK: no Looks tab on this save")
		return
	await _tap_btn(lb)
	await _frames(70)
	var card: Button = null
	for c in (st.get("_page") as Node).find_children("LookItem_*", "Button", true, false):
		card = c as Button
		break
	if card == null:
		print("LOOK: no look on sale on this save")
		return
	var c0 := _crystals()
	var lat := card.get_global_rect().get_center()
	await _tap(lat)
	await _frames(60)
	print("LOOK card, one tap: %d sheet(s), crystals %d -> %d" % [_sheets(st), c0, _crystals()])
	if _sheets(st) != 1 or _crystals() != c0:
		_bad("a look card tapped once: %d sheets, crystals moved by %d" % [_sheets(st), _crystals() - c0])
	await _shot("t_look_sheet")
	await _close_sheets()
	# twice, 2 frames apart: the second tap lands on the dim round the rising sheet (which closes it, as on every
	# sheet); what matters is that nothing is bought and no second sheet stacks up
	await _tap(lat)
	await _frames(2)
	await _tap(lat)
	await _frames(60)
	print("LOOK card, two taps: %d sheet(s), crystals %d -> %d" % [_sheets(st), c0, _crystals()])
	if _sheets(st) > 1 or _crystals() != c0:
		_bad("a look card tapped twice: %d sheets, crystals moved by %d" % [_sheets(st), _crystals() - c0])
	await _close_sheets()

func _milestones() -> void:
	await _open_wait("NavQuests")
	await _frames(60)
	var q := _page()
	var main := _strip(q, TabStrip.MAIN)
	await _tap_btn(UIKit.tab_button(main, 2) as Button)
	await _frames(70)
	var wall := q.find_child("TrophyWall", true, false) as Control
	if wall == null:
		_bad("Milestones: no wall")
		return
	var lks := KineticScroll.of(q.get("_list") as Control)
	print("MILESTONES: the list can scroll by %.0f at %s" % [lks.max_scroll() if lks != null else -1.0, str(root.get_visible_rect().size)])
	for gap in [2, 5]:
		var lost := 0
		var n := 0
		var want := -1
		for i in [1, 2, 3, 4, 0, 2, 1, 4, 3, 0, 1, 0]:
			wall = q.find_child("TrophyWall", true, false) as Control
			var sh := wall.find_child("Shelves", true, false) as TabStrip
			n += 1
			if await _tap_btn(sh.cells[int(i)] as Button):
				want = int(i)
			else:
				lost += 1
			await _frames(gap)
		await _frames(50)
		_count("SHELVES (chips %2d frames apart)" % gap, lost, n)
		wall = q.find_child("TrophyWall", true, false) as Control
		if int(wall.get("_shelf")) != want:
			_bad("the wall shows shelf %d, tapped %d last" % [int(wall.get("_shelf")), want])
		await _shot("t_shelves_storm_%d" % gap)
	# a trophy with crystals waiting, tapped twice
	var id := ""
	var stand: Control = null
	for c in wall.find_children("Trophy_*", "Button", true, false):
		if c.get_node_or_null("Owed") != null and (c as Control).is_visible_in_tree():
			stand = c as Control
			id = String(c.name).trim_prefix("Trophy_")
			break
	if stand == null:
		print("CLAIM: no trophy with crystals waiting on shelf 0 of this save")
	else:
		var due := _owed(id)
		var all0 := _owed("")
		var c0 := _crystals()
		await _tap(stand.get_global_rect().get_center())
		await _frames(2)
		await _tap(stand.get_global_rect().get_center())
		await _frames(70)
		print("CLAIM %s, two taps: +%d crystals (its tiers: %d), %d sheet(s), still waiting over all %d of %d" % [id, _crystals() - c0, due, _sheets(q), _owed(""), all0])
		if _crystals() - c0 != due or _owed(id) != 0 or _owed("") != all0 - due:
			_bad("%s tapped twice paid %d, its tiers were %d" % [id, _crystals() - c0, due])
		await _shot("t_claim_twice")
		await _close_sheets()
	wall = q.find_child("TrophyWall", true, false) as Control
	var ex := wall.find_child("Explorer", true, false) as Control
	if ex != null and _owed("t_explorer") > 0:
		var due2 := _owed("t_explorer")
		var c2 := _crystals()
		var eat := ex.get_global_rect().get_center()
		await _tap(eat)
		await _frames(2)
		await _tap(eat)   # (the row was rebuilt by the claim)
		await _frames(70)
		print("EXPLORER, two taps: +%d crystals (its tiers: %d), %d sheet(s)" % [_crystals() - c2, due2, _sheets(q)])
		if _crystals() - c2 != due2:
			_bad("Explorer tapped twice paid %d, its tiers were %d" % [_crystals() - c2, due2])
		await _shot("t_explorer_twice")
		await _close_sheets()
	else:
		print("EXPLORER: nothing waiting on this save")
	# Claim all, twice
	var all_b: Button = null
	for b in q.find_children("*", "Button", true, false):
		if (b as Button).text == "Claim all" and (b as Control).is_visible_in_tree():
			all_b = b as Button
	if all_b == null:
		print("ALL: no Claim all (fewer than two wait): %d crystals still waiting" % _owed(""))
	else:
		var due3 := _owed("")
		var c3 := _crystals()
		await _tap(all_b.get_global_rect().get_center())
		await _frames(2)
		if is_instance_valid(all_b):
			await _tap(all_b.get_global_rect().get_center())
		await _frames(160)
		print("ALL, two taps: +%d crystals (waiting: %d), left waiting %d" % [_crystals() - c3, due3, _owed("")])
		if _crystals() - c3 != due3 or _owed("") != 0:
			_bad("Claim all tapped twice paid %d of %d" % [_crystals() - c3, due3])
		await _shot("t_claim_all")
