extends Control
# Gear screen. Pilot page: the pilot (the live rig), the six gear slots (Weapon, Helmet,
# Chest, Gauntlets, Boots, Jetpack), the selected piece's stats with Upgrade (spends
# coins), the three pieces you can wear in that slot (Ion / Scavenger / Void sets),
# and the set bonuses you have. Rules and numbers: gear_data.gd. Base page: the
# buildings (base.gd). Saved in user://skybound_save.json ("gear", "base").
# dev139: a piece's RARITY caps its level; the Workshop's Gear tab is the inventory of
# copies (filter, merge by hand, Quick Merge); LOADOUTS (Loadouts) switch whole kits.

var gear := {}             # GearData.read(save): {equipped, levels, copies, recent}
var _lv_was := {}          # hero id -> the level his bar last showed (the bar glides from it: motion pass 2026-12-02)
var _loadout_row: HBoxContainer
var _tabs_row: HBoxContainer       # Pilot / Turrets / Drone / Workshop (red dot on Workshop when a merge waits)
var _ws_tabs_row: HBoxContainer    # Parts / Gear
var _ws_merge_btn: Button          # the first parts Merge button (tips)
var _quick_btn: Button             # Quick Merge (tips)
var _wallet_box: HBoxContainer
var _ws_tab := 0           # Workshop sub-tab: 0 Parts, 1 Gear, 2 Craft
var _ws_craft_box: VBoxContainer
var _craft_el := "ion"     # the element picked for the essence recipe (Craft tab)
var _ws_parts_box: VBoxContainer
var _ws_gear_box: VBoxContainer
var _inv_filter := {"rarity": "", "slot": "", "set": "", "sort": "newest", "show": ""}   # "" = any; show "" = useful stacks only, "all" = everything
var selected_slot := "Weapon"
var _slot_tiles := {}
var _power_label: Label
var _detail: Label
var _bonus: Label
var _bag_grid: GridContainer
var _upgrade_btn: Button
var _pilot_box: VBoxContainer
var _turret_box: VBoxContainer
var _drone_box: VBoxContainer
var _workshop_box: VBoxContainer
var _pager: TabPager          # Hero, Base and Drone side by side (phase 2)
var _ws_icons := {}        # part kind -> its TextureRect (merge pop)
var _suit_btn: Button
var _start_page := 0
var _deep_page := false    # opened on a page asked for by a link ("gear_page", "gear_hero"): it opens at its top
var _page_scroll: KineticScroll = null   # the whole page's list (its place is kept per page: "heroes/<page>")
var drone := {}            # DroneData.read(save)
var _plat                    # HeroStand (the hero floats over it; glow = his tier)
var _showcase                # PilotShowcase (swivel)
const SLOT_PX := 84.0       # gear slot tiles around the pilot

# ---- wallet and progress (read in _load) ----
var coins := 0
var pilot_level := 1
var t_unlocked := 1        # save stage_unlocked: which base slots are open (Base.slot_open)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	MenuBackdrop.add_to(self)   # the living planet wallpaper behind the page
	# a Quests "Go" button can ask for a tab (0 Pilot, 1 Turrets, 2 Drone, 3 Workshop)
	_deep_page = get_tree().root.has_meta("gear_page") or get_tree().root.has_meta("gear_hero")
	if UIKit.take_return(self, "heroes"):   # (w2_polish 1: Back from the Lab or the Star Chart: the tab it asks for, where it was left)
		_deep_page = false
	if get_tree().root.has_meta("gear_page"):
		_start_page = int(get_tree().root.get_meta("gear_page"))
		get_tree().root.remove_meta("gear_page")
	if get_tree().root.has_meta("gear_ws_tab"):   # Workshop sub-tab (0 Parts, 1 Gear)
		_ws_tab = int(get_tree().root.get_meta("gear_ws_tab"))
		get_tree().root.remove_meta("gear_ws_tab")
	if get_tree().root.has_meta("gear_hero"):   # Home's new-hero moment ("FLY WITH HIM"): open on that hero, as a tap on his face would
		var gh := String(get_tree().root.get_meta("gear_hero"))
		get_tree().root.remove_meta("gear_hero")
		var gl := ""
		if get_tree().root.has_meta("gear_look"):   # a Store Looks tile: open his Looks drawer on that look
			gl = String(get_tree().root.get_meta("gear_look"))
			get_tree().root.remove_meta("gear_look")
		var g_equip: bool = get_tree().root.has_meta("gear_equip")   # Home's "FLY WITH HIM": the player asked for him on duty
		if g_equip:
			get_tree().root.remove_meta("gear_equip")
		# (R1 review) an OWNED linked hero is in view from the page's first frame (the page is built on him), so nothing
		# on the page can be pressed for the hero on duty and then land on the linked one 0.35 s later (a sheet opened
		# in that time kept the first hero's face and spent on the second). The delayed part below stays for what
		# needs the built page: a locked hero's dark figure, his NEW chip, the Looks drawer, the asked-for Equip.
		if Heroes.ROSTER.has(gh):
			_view_id = gh
		get_tree().create_timer(0.35).timeout.connect(func():
			if is_inside_tree() and Heroes.ROSTER.has(gh):
				if _view_id != _link_view:
					return   # the player has already tapped another face: his choice stands
				_tap_hero(gh)   # (R1: a link only VIEWS him; the Equip button is beside him)
				if g_equip:
					_equip_hero(gh)
				if gl != "" and Heroes.owned(hero, gh):
					_looks_sheet()
					_looks_pick(gl))
	_load()
	if _view_id != "" and not Heroes.owned(hero, _view_id):
		_view_id = ""   # (a locked linked hero: the page is built on the hero on duty, the delayed tap shows the locked one)
	for el in UIKit.ELEMENT_ICON:   # the Ability square draws these: loaded before the first draw (a locked hero showed a white square)
		UIKit.element_icon(el)
	_start_page = UIKit.tab_shown([0, 1, 2, 3], _start_page, _hidden_pages())   # a page not reached yet falls back to Pilot
	if _start_page != 3 and get_tree().root.has_meta("forge_tab"):   # (a link to a Forge tab not open yet: not kept for later)
		get_tree().root.remove_meta("forge_tab")
	_build()
	_select(selected_slot)
	_pager.prepare = _prep_page   # (set once the whole page is built: a page's first fill may read any of it)
	_pager.show_now(_start_page)
	if _start_page != 0:
		_show_page(_start_page)
	call_deferred("_page_tips", _start_page)
	_fade_in_overlay()
	_no_focus(self)
	get_tree().node_added.connect(_no_focus_one)
	_link_view = _view_id   # (the hero in view once the page is built: a link's delayed part runs only while he still is)

var _link_view := ""

# NO FOCUS BOX ON THIS PAGE (Rudy's phone, 2026-12-04: white squares on what he tapped). A Button takes focus on a
# touch, and a button without its own "focus" look draws the engine's default one (a pale outline) until something
# else takes the focus. Nothing on this page is reached by keys, so no button here takes focus at all: what a tap
# selected is shown by the page's own look (the roster's white / cyan edge, a tile's lit ring), never the engine's.
func _no_focus(n: Node) -> void:
	_no_focus_one(n)
	for c in n.get_children():
		_no_focus(c)

func _no_focus_one(n: Node) -> void:
	if n is BaseButton and (n as BaseButton).focus_mode != Control.FOCUS_NONE and (n == self or is_ancestor_of(n)):
		(n as BaseButton).focus_mode = Control.FOCUS_NONE

func _read() -> Dictionary:
	if SaveIO.exists():   # (no second open of the file here: SaveIO reads it; night round 6)
		var d = SaveIO.read()
		if typeof(d) == TYPE_DICTIONARY:
			return d
	return {}

func _load() -> void:
	var data := _read()
	if Arsenal.settle(data) >= 0:   # once per save: every hero gets his own weapons (arsenal.gd)
		_write_data(data)
	coins = int(data.get("coins", 0))
	pilot_level = Turrets.pilot_level(int(data.get("pilot_xp", 0)))
	t_unlocked = int(data.get("stage_unlocked", 1))
	hero = Heroes.read(data)   # heroes (dev172)
	gear = GearData.read(_vread(data))   # the VIEWED hero's weapons (R1: the hero on duty's until another face is tapped)
	drone = DroneData.read(data)
	PilotRig.set_gear(_vread(data))

func _save() -> void:
	var data := _read()
	Arsenal.take_view(data, gear, _hero_id())   # the weapon (which one, its level) lives in the hero's arsenal
	if _hero_id() == _duty_id():
		data["gear"] = GearData.write(gear)
	else:
		# (R1) a hero in VIEW, not on duty: his weapon went into HIS arsenal row above; the save's gear block keeps the
		# duty hero's weapon view (GearData.read of the real save), with whatever else of `gear` the page changed
		var out := GearData.read(data)
		for s in gear.equipped:
			if String(s) != "Weapon":
				out.equipped[s] = gear.equipped[s]
		for gid in gear.levels:
			if String(GearData.ITEMS[gid].slot) != "Weapon":
				out.levels[gid] = gear.levels[gid]
		for gid in gear.copies:
			if String(GearData.ITEMS[gid].slot) != "Weapon":
				out.copies[gid] = gear.copies[gid]
		out.recent = gear.recent
		data["gear"] = GearData.write(out)
	data["coins"] = coins
	# the jetpack sets the thruster style (the Home wallpaper reads "thruster")
	data["thruster"] = GearData.SETS[GearData.ITEMS[gear.equipped["Jetpack"]].set].thruster
	SaveIO.write(data)   # the safe write (save_io.gd)
	PilotRig.set_gear(_vread(data))   # the showcase pilot holds the new weapon at once

func _lvl(id: String) -> int:
	return GearData.level(gear, id)

# Luna's picture of the piece at its upgrade tier (the old painted one as a fallback)
func _pic(id: String) -> Texture2D:
	var p := "res://gear/%s_t%d.png" % [id, GearData.tier(_lvl(id))]
	return load(p) if ResourceLoader.exists(p) else load("res://gear/%s.png" % id)

# a weapon as the hero on duty carries it: his own picture of that class (painted from above,
# heroes/<id>/fight/top_<class>.png) when Luna has made it, else the shared picture
func _weapon_pic(id: String) -> Texture2D:
	var cls := GearData.weapon_class(id)
	var p := "res://heroes/%s/fight/top_%s.png" % [Heroes.fight_art_id(_hero_id()), "sidearm" if cls == "twin" else cls]
	return load(p) if ResourceLoader.exists(p) else _pic(id)


# the picture for the Weapons showcase, [texture, painted muzzle-up]: the hero's own SIDE view of
# that class when Luna has painted one (heroes/<id>/side_<class>.png, or his signature weapon.png
# for its class), else his top-view picture, else the shared one
func _weapon_show_pic(id: String) -> Array:
	var hid := Heroes.fight_art_id(_hero_id())   # (a hero without art of his own shows the pictures he borrows: Heroes.ART_OF)
	var cls := GearData.weapon_class(id)
	var one := "sidearm" if cls == "twin" else cls
	var tries: Array = ["res://heroes/%s/side_%s.png" % [hid, one]]
	if GearData.weapon_class(String(Heroes.ROSTER[hid].weapon)) == cls:
		tries.append("res://heroes/%s/weapon.png" % hid)
	tries.append("res://heroes/%s/fight/show_%s.png" % [hid, one])
	for p in tries:
		if ResourceLoader.exists(p):
			return [load(p), true]
	return [_pic(id), false]

# THE PICTURE OF A HERO S ONE WEAPON on the Weapon page, [texture, muzzle-up]: Luna s side view of it once it
# is painted (heroes/<id>/side_weapon.png), and until then what the page showed before for its class
func _one_show_pic(hid: String, item: String) -> Array:
	var own := "res://heroes/%s/side_weapon.png" % hid
	if ResourceLoader.exists(own):
		return [load(own), true]
	return _weapon_show_pic(item)

# THE WEAPON FROM THE SIDE (Rudy 2026-12-02: "a side view, so you get a better image of it", "each hero, his
# weapon should come up"). Luna's gear/wpn_side_<hero>.png (muzzle to the RIGHT, black keyed away by
# tools/cut_wpn_side.gd) is used the moment it exists, with no code. Until then: the best picture of HIS one
# weapon there is (his own side view, muzzle up, turned muzzle-right), cropped to what is painted so it can
# be fitted whole. One texture a hero, kept for the run (turning a picture costs time).
const WPN_SIDE := "res://gear/wpn_side_%s.png"
static var _side_pics := {}
func _side_pic(hid: String) -> Texture2D:
	# WEAPON LOOKS (SETTLED 7 Dec: they travel with the hero's look lines, not sold apart): the look he wears brings
	# Luna's gear/wpn_side_<id>_<look>.png (a colourway first, "neon_red", then its line, "neon") once it is painted
	var look := _wpn_look_path(hid)
	if look != "":
		if not _side_pics.has(look):
			_side_pics[look] = load(look)
		return _side_pics[look]
	if _side_pics.has(hid):
		return _side_pics[hid]
	var tex: Texture2D = null
	var upright := false
	var own := WPN_SIDE % hid
	if ResourceLoader.exists(own):
		tex = load(own)
	else:
		var cls := Arsenal.first(hid)
		var fa := Heroes.fight_art_id(hid)
		var one := "sidearm" if cls == "twin" else cls
		var tries: Array = ["res://heroes/%s/side_weapon.png" % hid, "res://heroes/%s/side_%s.png" % [fa, one]]
		if GearData.weapon_class(String(Heroes.ROSTER[fa].get("weapon", ""))) == cls:
			tries.append("res://heroes/%s/weapon.png" % fa)
		tries.append("res://heroes/%s/fight/show_%s.png" % [fa, one])
		for p in tries:
			if ResourceLoader.exists(String(p)):
				tex = load(String(p))
				upright = true
				break
		if tex == null:
			tex = _pic(String(GearData.CLASS_ITEM[cls]))
	var img: Image = tex.get_image()
	if img == null:
		_side_pics[hid] = tex
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if upright:
		img.rotate_90(CLOCKWISE)   # painted muzzle-up: the muzzle goes to the right, the grip down
	var used := img.get_used_rect()
	if used.has_area() and used.size != img.get_size():
		img = img.get_region(used)
	var out := ImageTexture.create_from_image(img)
	_side_pics[hid] = out
	return out

# the painted side view of the look he wears ("" = none painted, or his plain look)
func _wpn_look_path(hid: String) -> String:
	var k := Skins.worn(hid)
	if k == "" or k == "basic":
		return ""
	for one in [k.replace("/", "_"), Skins.skin_of(k)]:
		var p := "res://gear/wpn_side_%s_%s.png" % [hid, String(one)]
		if ResourceLoader.exists(p):
			return p
	return ""

# THE FINAL FORM (SETTLED 7 Dec, Luna's queue): the same weapon fully upgraded, gear/wpn_side_<id>_final.png (same size
# and angle as wpn_side_<id>, muzzle right). A ghost at the end of the track until Lv.30, the stage picture after.
# Nothing extra shows until it is painted. A worn look's own side view comes first.
const WPN_FINAL := "res://gear/wpn_side_%s_final.png"
func _final_pic(hid: String) -> Texture2D:
	var p := WPN_FINAL % hid
	return load(p) if ResourceLoader.exists(p) else null

func _stage_pic(hid: String, lv: int) -> Texture2D:
	if lv >= GearData.MAX_LEVEL and _wpn_look_path(hid) == "":
		var fin := _final_pic(hid)
		if fin != null:
			return fin
	return _side_pic(hid)

# a twin weapon is drawn twice (one pistol picture, the pair made on screen); Luna's side view of twins is
# painted as the pair already, so it is drawn once
func _side_twice(hid: String) -> bool:
	return Arsenal.first(hid) == "twin" and not ResourceLoader.exists(WPN_SIDE % hid)

# the same picture for a small tile: a side view is laid on its side (muzzle to the right), as in
# the showcase box, so the four tiles read as a pistol, pistols, a rifle and a cannon
static var _tile_pics := {}   # kept for the whole run: turning them cost time on every visit to the page (2026-12-01)
func _weapon_tile_pic(id: String) -> Texture2D:
	var got: Array = _weapon_show_pic(id)
	if not bool(got[1]):
		return got[0]
	var key := _hero_id() + ":" + id
	if not _tile_pics.has(key):
		var img: Image = (got[0] as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.rotate_90(CLOCKWISE)
		if GearData.weapon_class(id) == "twin":   # two of them, the second turned over, as in the showcase
			img.convert(Image.FORMAT_RGBA8)
			var w := img.get_width()
			var h := img.get_height()
			var two := Image.create(roundi(w * 1.3), roundi(h * 1.7), false, Image.FORMAT_RGBA8)
			two.blit_rect(img, Rect2i(0, 0, w, h), Vector2i.ZERO)
			var other: Image = img.duplicate()
			two.blend_rect(other, Rect2i(0, 0, w, h), Vector2i(two.get_width() - w, two.get_height() - h))
			img = two
		_tile_pics[key] = ImageTexture.create_from_image(img)
	return _tile_pics[key]

# the element of the hero on duty (his version of a weapon asks for his essence)
func _hero_el() -> String:
	return String(Heroes.ROSTER[_hero_id()].element)

# ------------------------------------------------------------------ build

func _build() -> void:
	_wallet_page = _start_page
	var scroll := KineticScroll.new()   # the house list: a drag that starts on a card or a button still scrolls the page (Rudy, dev271)
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	_page_scroll = scroll
	if _deep_page:   # (a link asked for this page: it opens at its top; its rests are kept from here)
		scroll.rekey("heroes/%d" % _start_page)
	else:
		scroll.remember("heroes/%d" % _start_page)   # where the page was, for the session
	var root := MarginContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in ["margin_left", "margin_right"]:
		root.add_theme_constant_override(m, UIKit.SIDE)
	root.add_theme_constant_override("margin_top", 10 + int(SafeAreaMargin.top_inset(get_viewport())))   # the page's picture runs up behind the camera cutout; its buttons start below it
	root.add_theme_constant_override("margin_bottom", 16)
	scroll.set_content(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	root.add_child(col)
	# title row
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	var back := UIKit.ghost_button("Back")
	back.name = "BackButton"
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(_on_back_pressed)
	top.add_child(back)
	top.add_child(UIKit.screen_title("HEROES"))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_power_label = UIKit.label("", 13, UIKit.GOLD)
	_power_label.visible = false   # (POWER left the page: one currency a page, SETTLED-2026-12-07.md)
	top.add_child(_power_label)
	_wallet_box = HBoxContainer.new()
	top.add_child(_wallet_box)
	col.add_child(top)
	# Pilot / Turrets switch
	# pages the player has not reached yet are not built (Unlocks: turrets, drone, workshop)
	_tabs_row = UIKit.tabs(["Hero", "Base", "Drone", "Forge"], _show_page, _start_page, [], _hidden_pages(), [UIKit.ic("tab_hero"), UIKit.ic("ic_base"), UIKit.ic("tab_drone"), UIKit.ic("tab_workshop")])
	col.add_child(_tabs_row)
	_paint_dots()
	_new_tab_chips()
	_workshop_box = VBoxContainer.new()
	_workshop_box.add_theme_constant_override("separation", 10)
	_workshop_box.visible = false
	col.add_child(_workshop_box)
	# THE PAGES (MOTION-STANDARD.md phase 2): Hero, Base and Drone sit side by side in one TabPager; a tab tap
	# slides to its page, a sideways swipe moves them, each page is built when first seen and then kept. The
	# Forge is the fourth page (Rudy's phone, 2026-12-04: it opened a page of its own): forge.gd built `embedded`.
	# The pager is as tall as the page on show (the whole page scrolls; the Forge page is as tall as the view below
	# the tabs, so its machine and its gold button stay put and only its shelf scrolls).
	_drone_box = VBoxContainer.new()
	_drone_box.add_theme_constant_override("separation", 10)
	_turret_box = VBoxContainer.new()
	_turret_box.add_theme_constant_override("separation", 10)
	_pilot_box = VBoxContainer.new()
	_pilot_box.add_theme_constant_override("separation", 10)
	_forge_page = Control.new()
	_forge_page.name = "ForgePage"
	_forge_page.mouse_filter = Control.MOUSE_FILTER_PASS
	_pager = UIKit.tab_pager(_tabs_row, {0: _pilot_box, 1: _turret_box, 2: _drone_box, 3: _forge_page}, Callable())
	col.add_child(_pager)
	if not _pager.has_tab(3):   # (the Forge not open yet: its page was never placed)
		_forge_page.free()
		_forge_page = null
	col = _pilot_box
	# loadouts (Rudy): three saved kits, one tap to switch; tap the one in use to rename / overwrite
	_loadout_row = HBoxContainer.new()
	_loadout_row.add_theme_constant_override("separation", 6)
	col.add_child(_loadout_row)
	_loadout_row.visible = Unlocks.open(_read(), "loadouts")   # kits appear once a second set is in reach (Unlocks)
	_paint_loadouts()
	if UIKit.CLEAN:
		_loadout_row.visible = false   # one Loadout button beside the hero instead (Rudy, dev209 playtest)
	# THE STAGE (SETTLED-2026-12-07.md, HEROES PAGE): about 45% of the screen, the hero about 290 px tall on Luna's
	# platform, his name, element and stars just above him, one slim side rail on each side, the Looks hanger in the
	# top corner; nothing else up here (the page grammar, rule 1)
	var stage := Control.new()
	stage.name = "HeroStage"
	stage.custom_minimum_size = Vector2(0, _stage_h())
	col.add_child(stage)
	_stage = stage
	var plat := HeroStand.new()   # the glowing hover disc (Rudy: no base look under the heroes)
	plat.disc_w = STAND_W
	plat.quiet = true   # (R3: the quiet platform and the darker sky behind him)
	plat.set_anchors_preset(Control.PRESET_FULL_RECT)
	plat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(plat)
	_plat = plat
	var hero := PilotShowcase.new()
	hero.plat = plat
	hero.view_h = HERO_VIEW_H * _hero_k()
	hero.full_h = HERO_VIEW_H   # (R2: past this size a pose grows only while it is narrower than max_w)
	hero.max_w = POSE_MAX_W
	hero.set_anchors_preset(Control.PRESET_FULL_RECT)
	# (the showcase takes touches: drag to swivel him, dev172)
	stage.add_child(hero)
	_showcase = hero
	# his element alive in code over Luna's still (HeroAura): crackle, frost motes, embers, glints, motes; the level-up burst
	_aura = HeroAura.new()
	_aura.plat = plat
	_aura.fig_h = HERO_FIG_H * _hero_k()
	_aura.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.add_child(_aura)
	for i in 1:   # heroes (dev172): the weapon is the only gear slot left; armour is the hero himself
		var s: String = GearData.SLOTS[i]
		var b := Button.new()
		b.name = "WeaponRail"
		b.size = Vector2(RAIL_W, RAIL_H)
		b.custom_minimum_size = Vector2(RAIL_W, RAIL_H)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var slot: String = s
		b.pressed.connect(func(): _select(slot); _weapons_screen())   # the tile opens the WEAPONS screen (Rudy, dev186)
		b.draw.connect(func(): _draw_slot(b, slot))
		UIKit.press_fx(b)
		stage.add_child(b)
		_slot_tiles[s] = b
	stage.resized.connect(_place_rail)
	plat.tiles = {} if UIKit.CLEAN else _slot_tiles   # (clean: no line from the weapon tile to the hero)
	# the suit switch (Rookie / Commander) on the platform steps
	_suit_btn = UIKit.ghost_button("", 11)
	_suit_btn.custom_minimum_size = Vector2(160, 28)
	_suit_btn.pressed.connect(_toggle_suit)
	stage.add_child(_suit_btn)
	stage.resized.connect(func(): _suit_btn.position = Vector2(stage.size.x * 0.5 - 80.0, stage.size.y - 30.0))
	# Stats: your numbers right now (pilot, base, turrets)
	var stats_btn := UIKit.ghost_button("STATS", 11)
	stats_btn.custom_minimum_size = Vector2(64, 26)
	stats_btn.pressed.connect(_show_stats)
	stage.add_child(stats_btn)
	stage.resized.connect(func(): stats_btn.position = Vector2(stage.size.x - SLOT_PX - 74.0, 4.0))
	# the pilot talent map (Talents, dev197): a path of permanent bonuses for every hero
	_talent_btn = UIKit.ghost_button("TALENTS", 11)
	_talent_btn.custom_minimum_size = Vector2(76, 26)
	_talent_btn.pressed.connect(_talents_screen)
	stage.add_child(_talent_btn)
	var old_tal := _talent_btn   # (this old ghost button only: _talent_btn becomes the rail's Talents on the clean page, and a
	# resize after the rail was placed threw it to the top of the stage: column review 7 Dec)
	stage.resized.connect(func(): old_tal.position = Vector2(stage.size.x - SLOT_PX - 156.0, 4.0))
	if UIKit.CLEAN:
		# THE SIDE RAIL, ONE STYLE (SETTLED-2026-12-07.md): every button the same size, a picture over a short name.
		# Left COMBAT: Weapon, Loadout, Ability. Right PROGRESSION: Talents, Stats, Cards. Looks = the hanger in the
		# stage's top corner. A hero you do not own shows none of them (they would talk about the hero on duty).
		stats_btn.visible = false
		_talent_btn.visible = false
		var tal := _side_square("Star Chart", "talents")   # (w1_prep, audit finding 8: the button wears the name of the page it opens; it read "Talents")
		tal.name = "TalentsRail"
		tal.pressed.connect(func():
			_keep_view_for_return()   # (R1: the hero in view is in view again when the Star Chart's Back returns here)
			get_tree().root.set_meta("hub_tab", "NavGear")   # Back returns to Home on the Heroes tab, as from the Forge and the Lab
			UIKit.go(self, "res://star_chart.tscn"))
		stage.add_child(tal)
		_talent_btn = tal
		var sts := _side_square("Stats", "stats")
		sts.name = "StatsRail"
		sts.pressed.connect(_show_stats)
		stage.add_child(sts)
		_stats_sq = sts
		# LOADOUT: the home of his Hero Chips (and of the kits once they open); tap = the drawer, hold = save / rename a kit
		_kit_btn = _side_square("Loadout", "loadout")
		_kit_btn.name = "LoadoutBtn"
		var held := [false]
		_kit_btn.button_down.connect(func():
			held[0] = false
			if not Unlocks.open(_read(), "loadouts"):
				return
			get_tree().create_timer(0.55).timeout.connect(func():
				if is_instance_valid(_kit_btn) and _kit_btn.button_pressed:
					held[0] = true
					_loadout_box(maxi(Loadouts.active(_read()), 0))))   # no kit in use yet: the first one (-1 read the third)
		_kit_btn.pressed.connect(func():
			if held[0]:
				return
			_hero_chip_sheet())
		stage.add_child(_kit_btn)
		# the wingmate (Heroes.wing): a second owned hero who lends half his passive and fires his ability by himself; tap = the next one, then none
		_wing_btn = _side_square("Wingmate", "wing")
		_wing_btn.pressed.connect(_on_wing)
		stage.add_child(_wing_btn)
		# the ability and its three upgrades (Heroes.ABILITY_UPS): a sheet
		_abl_btn = _side_square("Ability", "ability")
		_abl_btn.name = "AbilityRail"
		_abl_btn.pressed.connect(func(): _ability_sheet())
		stage.add_child(_abl_btn)
		# his cards in tiers (HeroCards): the basic ones, then the evolutions, locked ones with their level
		var crd := _side_square("Cards", "cards")
		crd.name = "CardsRail"
		crd.pressed.connect(_cards_book)
		stage.add_child(crd)
		_cards_btn = crd
		# (HEROES PAGE, CHANGE) both groups share ONE compact rail on the right: a visible gap between COMBAT and
		# PROGRESSION, a short hairline in it (the group words no longer fit a 60 px rail; the gap says it)
		_rail_div = Control.new()
		_rail_div.name = "RailGap"
		_rail_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rail_div.size = Vector2(RAIL_W, RAIL_GAP)
		_rail_div.draw.connect(func():
			var y := _rail_div.size.y * 0.5
			_rail_div.draw_line(Vector2(_rail_div.size.x * 0.5 - 14.0, y), Vector2(_rail_div.size.x * 0.5 + 14.0, y), Color(1, 1, 1, 0.16), 1.0, true))
		stage.add_child(_rail_div)
		# THE LEFT COLUMN (SETTLED-2026-12-07.md, HEROES PAGE, CHANGE): the heroes you own, one face under the other
		# (it scrolls), Lv on each, the one you look at SELECTED (a lit cool frame, lifted), the one on duty IN USE
		# (a warm fill and the equipped mark); at its foot "All heroes": the drawer with the whole collection
		var colm := Control.new()
		colm.name = "HeroColumn"
		colm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(colm)
		# (R8) THE SPINE: a child of the column, UNDER the list and not in it: it stays while the list scrolls, and
		# every strip's connector and node are drawn over it
		_col_spine = Control.new()
		_col_spine.name = "HeroSpine"
		_col_spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_col_spine.draw.connect(func(): _draw_col_spine(_col_spine))
		colm.add_child(_col_spine)
		_col_scroll = KineticScroll.new()
		_col_scroll.name = "HeroColumnList"
		colm.add_child(_col_scroll)
		_col_list = VBoxContainer.new()
		_col_list.name = "HeroColumnFaces"
		_col_list.add_theme_constant_override("separation", 0)
		_col_scroll.set_content(_col_list)
		_col_more = Control.new()
		_col_more.name = "HeroColumnMore"
		_col_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_col_more.draw.connect(func():   # a small chevron (still: it only shows or hides when the column stops)
			var c := Vector2(_col_more.size.x * 0.5, _col_more.size.y * 0.5)
			_col_more.draw_polyline(PackedVector2Array([c + Vector2(-6, -2.5), c + Vector2(0, 2.5), c + Vector2(6, -2.5)]), Color(UIKit.SOFT, 0.75), 1.6, true))
		colm.add_child(_col_more)
		_col_scroll.scroll_ended.connect(_paint_col_more)
		_col_scroll.scroll_started.connect(_paint_col_more)
		_all_btn = _all_heroes_btn()
		colm.add_child(_all_btn)
		# the hero, his platform and his element life stand in the middle, between the column and the rail (the
		# platform a little wider than the gap: it sits under both edges)
		for mid in [plat, hero, _aura]:
			var pad: float = 24.0 if mid == plat else 0.0
			(mid as Control).offset_left = COL_W - pad
			(mid as Control).offset_right = -(RAIL_W - pad)
		# his name, element and stars just above him (the page's first question: what am I looking at)
		_name_box = VBoxContainer.new()
		_name_box.name = "HeroNameBox"
		_name_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_name_box.add_theme_constant_override("separation", 2)
		_name_box.set_anchors_preset(Control.PRESET_TOP_WIDE)
		_name_box.offset_top = 2.0
		_name_box.offset_left = COL_W
		_name_box.offset_right = -RAIL_W
		stage.add_child(_name_box)
		# his LOOKS (skins.gd): the drawer of skins and colourways he can wear (cosmetic only): a hanger in the top corner
		_looks_btn = _hanger_btn()
		_looks_btn.name = "LooksBtn"
		_looks_btn.pressed.connect(_looks_sheet)
		stage.add_child(_looks_btn)
		_place_rail.call_deferred()
	_paint_suit()
	# the hero (heroes, dev172): name + element, passive and level, LEVEL UP, stars + EVOLVE
	_hero_panel = UIKit.panel(10)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 4)
	if not UIKit.CLEAN:   # (made only where it is used: the clean page's own name label left this one out of the tree, kept on every visit)
		_hero_name = UIKit.label("", 16, Color.WHITE)
	if UIKit.CLEAN:
		# THE INFO CARD (the page grammar, rule 2): "Lv.N" + the bar with its milestone ticks, three stat tiles, one
		# "Next:" line, one gold LEVEL UP with its price. The name, element and stars sit on the stage above him.
		var short := _short_screen()   # (HEROES PAGE, CHANGE: a 480 x 800 phone gets a tighter card and name, so the page fits)
		hv.add_theme_constant_override("separation", 6 if short else 10)
		_hero_name = UIKit.title("", 24 if short else 28, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		_hero_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hero_tags = HBoxContainer.new()
		_hero_tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hero_tags.alignment = BoxContainer.ALIGNMENT_CENTER
		_hero_tags.add_theme_constant_override("separation", 10)
		_hero_chips = HBoxContainer.new()   # (the three stat tiles: built once, so a level-up counts their numbers up)
		_hero_chips.name = "StatTiles"
		_hero_chips.add_theme_constant_override("separation", 8)
		for i in 3:
			_hero_chips.add_child(_stat_tile(i))
		_hero_bar = HBoxContainer.new()   # (a hero you do not own: his shard bar)
		_hero_bar.add_theme_constant_override("separation", 10)
		_lv_row = HBoxContainer.new()
		_lv_row.name = "LevelRow"
		_lv_row.add_theme_constant_override("separation", 10)
		# (R5) TWO LINES, TWO JOBS: "Lv.17 gives +5% Attack" (what THIS level buys, green, with the part it asks for
		# beside it) over "Milestone Lv.20: ..." (the next milestone, gold). Both rows keep their height whatever they
		# say, so the card is the same height for LEVEL UP, ASCEND and MAX and the hero above never shifts (R2).
		_next_l = UIStates.next_line("", GOOD)   # (the shared kit's "Next:" line: here, what this level gives)
		_next_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_next_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_needs_row = HBoxContainer.new()
		_needs_row.name = "LevelNeeds"
		_needs_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_needs_row.add_theme_constant_override("separation", 8)
		_gives_row = HBoxContainer.new()
		_gives_row.name = "LevelGives"
		_gives_row.custom_minimum_size = Vector2(0, GIVES_H)
		_gives_row.add_theme_constant_override("separation", 8)
		_gives_row.add_child(_next_l)
		_gives_row.add_child(_needs_row)
		_ms_l = UIStates.next_line("", UIKit.GOLD, 12)
		_ms_l.name = "MilestoneLine"
		_ms_l.custom_minimum_size = Vector2(0, MS_H)
		_ms_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_name_box.add_child(_hero_name)
		_name_box.add_child(_hero_tags)
	else:
		hv.add_child(_hero_name)
	if UIKit.CLEAN:
		hv.add_child(_lv_row)
		hv.add_child(_hero_chips)
		hv.add_child(_gives_row)
		hv.add_child(_ms_l)
		# (R7) A LOCKED HERO'S CARD LEADS WITH HOW TO GET HIM: the lead line ("Collect 75 shards to unlock him"), his
		# shard bar, where the shards really come from, and only then his line of flavour
		_how_l = UIKit.title("", 16, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		_how_l.name = "HowToGet"
		_how_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_how_l.visible = false
		hv.add_child(_how_l)
		hv.add_child(_hero_bar)   # (under the lead line: the shard count)
		_src_l = UIKit.label("", 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		_src_l.name = "ShardSource"
		_src_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_src_l.visible = false
		hv.add_child(_src_l)
	_hero_line = UIKit.label("", 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_hero_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(_hero_line)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	hrow.alignment = BoxContainer.ALIGNMENT_END
	var srow := UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), "", 13, UIKit.GOLD, 18.0)   # Luna's hero shard (icons 3), the old badge until it lands
	_stars_l = srow.get_child(srow.get_child_count() - 1)
	_stars_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # never wider than the phone (the line grew with materials)
	_stars_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# SPARE SHARDS (Beacons.turn_in): at red 5, a dark button at the end of his shard line: the beacon and "+n"
	_spare_btn = UIKit.ghost_button("", 12)
	_spare_btn.name = "SpareShards"
	_spare_btn.icon = Beacons.icon()
	_spare_btn.expand_icon = true
	_spare_btn.add_theme_constant_override("icon_max_width", 22)
	_spare_btn.custom_minimum_size = Vector2(76, 40)
	_spare_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_spare_btn.visible = false
	_spare_btn.pressed.connect(_on_spare_turn_in)
	srow.add_child(_spare_btn)
	hv.add_child(srow)   # tier + shards on its own line; the buttons fit the phone width under it
	_unlock_btn = UIKit.gold_button("Unlock", 13)
	_unlock_btn.custom_minimum_size = Vector2(104, 42)
	_unlock_btn.pressed.connect(func(): _on_unlock(false))
	_crystal_btn = UIKit.teal_button("", 13)
	_crystal_btn.custom_minimum_size = Vector2(104, 42)
	_crystal_btn.pressed.connect(func(): _on_unlock(true))
	_evolve_btn = UIKit.teal_button("Evolve", 13)
	_evolve_btn.custom_minimum_size = Vector2(80, 42)
	_evolve_btn.pressed.connect(_on_evolve)
	hrow.add_child(_evolve_btn)
	_level_btn = UIKit.gold_button("Level up", 13)
	_level_btn.custom_minimum_size = Vector2(104, 42)
	_level_btn.pressed.connect(_on_level_btn)   # clean: opens the LEVEL UP sheet
	_def_btn = UIKit.teal_button("", 13)
	_def_btn.visible = false   # (one Level up track since dev186: ATK, HP and DEF rise together)
	_def_btn.custom_minimum_size = Vector2(92, 42)
	_def_btn.pressed.connect(_on_def_up)
	hrow.add_child(_def_btn)
	hrow.add_child(_level_btn)
	hrow.add_child(_crystal_btn)
	# RECRUIT (Rudy's note, 5 Dec 2026): a hero you have not unlocked: straight to the Beacon Platform (beacon_page.gd)
	# (R7) it GOES to the Recruit platform; its words name the place, never a promised hero (an open is a chance)
	_recruit_btn = UIKit.teal_button("To the Recruit Beacon", 13)
	_recruit_btn.name = "RecruitButton"
	_recruit_btn.icon = Beacons.icon()
	_recruit_btn.expand_icon = true
	_recruit_btn.add_theme_constant_override("icon_max_width", 22)
	_recruit_btn.custom_minimum_size = Vector2(112, 42)
	_recruit_btn.visible = false
	_recruit_btn.pressed.connect(func(): BeaconPage.go(self, "NavGear", String(_recruit_btn.get_meta("hero", ""))))
	hrow.add_child(_recruit_btn)
	hrow.add_child(_unlock_btn)
	hv.add_child(hrow)
	if UIKit.CLEAN:
		# one big gold LEVEL UP with its cost; Evolve beside it; the shard line small under them
		hv.move_child(srow, hv.get_child_count() - 1)
		_stars_l.add_theme_font_size_override("font_size", 11)
		_stars_l.add_theme_color_override("font_color", UIKit.SOFT)
		_level_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_level_btn.custom_minimum_size = Vector2(0, LEVEL_BTN_H)
		_level_btn.add_theme_font_size_override("font_size", LEVEL_BTN_PX)
		# LEVEL UP ON THE PAGE (SETTLED-2026-12-07.md): the press levels him at once, a hold keeps levelling (the old
		# sheet's hold); ASCEND at the cap, or a level that is short of something, opens the LEVEL UP sheet
		_level_btn.name = "LevelUpGo"
		_level_btn.pressed.disconnect(_on_level_btn)
		_level_btn.button_down.connect(_page_lvl_down)
		_level_btn.button_up.connect(func(): _plv_token += 1)
		_level_btn.pressed.connect(_page_lvl_pressed)
		# a hero you do not own: Recruit (teal) or, once his shards are in, Unlock (gold), as wide as LEVEL UP; the card
		# keeps its height between heroes (_hold_hero_panel), so the shorter locked card sits in its middle
		for ub in [_recruit_btn, _unlock_btn]:
			(ub as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			(ub as Button).custom_minimum_size = Vector2(0, LEVEL_BTN_H)
			(ub as Button).add_theme_font_size_override("font_size", 18)
		hv.alignment = BoxContainer.ALIGNMENT_CENTER
		_hero_line.add_theme_font_size_override("font_size", 14)
		# the price rides inside the button, as on the LEVEL UP sheet: LEVEL UP, the coin, the number, centred
		# together (the page's button said only LEVEL UP: the price waited behind it). The same builder makes the
		# Base's LEVEL UP (_level_cost_box below).
		_level_box = _level_cost_box("LEVEL UP", 0, {})
		_level_cost = _level_box.get_meta("cost")
		_level_box.visible = false
		_level_btn.add_child(_level_box)
		UIStates.gold_corners(_level_btn)   # the page's ONE main action: the shared kit's small gold corners (ui_states.gd part 4)
		_evolve_btn.custom_minimum_size = Vector2(96, 56)
		_evolve_btn.visible = false   # ASCEND lives in the LEVEL UP sheet
		srow.visible = false          # ... and so do the shards and the next perk
		srow.remove_child(_spare_btn)   # SPARE SHARDS: beside the gold button, where the page still shows (the shard line is hidden here)
		hrow.add_child(_spare_btn)
		hrow.move_child(_spare_btn, 0)
		_spare_btn.custom_minimum_size = Vector2(84, 56)
		hrow.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero_panel.add_child(hv)
	col.add_child(_hero_panel)
	# the roster under him (Rudy's layout): grade rows, scrolling sideways, locked ones dimmed
	if not UIKit.CLEAN:
		col.add_child(UIKit.header("HEROES"))
	_roster_row = VBoxContainer.new()
	_roster_row.add_theme_constant_override("separation", 4)
	_roster_row.visible = not UIKit.CLEAN   # (the clean page: the left column and the All heroes drawer instead; the page fits one screen)
	col.add_child(_roster_row)
	_paint_roster()
	_paint_hero()
	if UIKit.CLEAN:   # (HEROES PAGE, CHANGE) the Hero tab fills its screen: the stage takes what is left under the card
		scroll.resized.connect(_fit_stage)
		_pilot_box.minimum_size_changed.connect(func(): _fit_stage.call_deferred())   # (the card grew or shrank: the stage answers)
		_fit_stage.call_deferred()
	# selected piece: stats + upgrade, right under the pilot (used most)
	var up_row := HBoxContainer.new()
	up_row.add_theme_constant_override("separation", 10)
	var dp := UIKit.panel(10)
	dp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail = UIKit.label("", 12, UIKit.TEXT)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dp.add_child(_detail)
	up_row.add_child(dp)
	_upgrade_btn = UIKit.gold_button("Upgrade", 14)
	_upgrade_btn.custom_minimum_size = Vector2(118, 50)
	_upgrade_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_upgrade_btn.pressed.connect(_on_upgrade_pressed)
	up_row.add_child(_upgrade_btn)
	col.add_child(up_row)
	up_row.visible = false   # the weapon's details and Upgrade live on the WEAPONS screen (Rudy, dev186)
	# the six pieces for this slot (one per set)
	# (the CHOOSE grid left the page in dev186: the weapon tile opens the WEAPONS screen)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = 3
	_bag_grid.add_theme_constant_override("h_separation", 8)
	_bag_grid.add_theme_constant_override("v_separation", 8)
	_bag_grid.visible = false
	# set bonuses you have, last
	var bp := UIKit.panel(10)
	_bonus = UIKit.label("", 12, UIKit.TEXT)
	_bonus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bp.add_child(_bonus)
	col.add_child(bp)
	bp.visible = not UIKit.CLEAN   # (the old gear-set bonuses: not on the clean page)

# The suit (PilotRig.suit_for): Rookie, or the Commander armour once the Area 1 boss is beaten.
func _paint_suit() -> void:
	_suit_btn.visible = _hero_id() == Heroes.DEFAULT and not UIKit.CLEAN   # only Rook has two suits (heroes, dev172); the clean page drops the switch (Rudy)
	var data := _read()
	if PilotRig.commander_unlocked(data):
		_suit_btn.text = "Suit: Commander" if PilotRig.suit_for(data) == "commander" else "Suit: Rookie"
		_suit_btn.disabled = false
	else:
		_suit_btn.text = "Commander suit: stage %d" % PilotRig.COMMANDER_STAGE
		_suit_btn.disabled = true

func _toggle_suit() -> void:
	var data := _read()
	data["suit"] = "starter" if PilotRig.suit_for(data) == "commander" else "commander"
	SaveIO.write(data)   # the safe write (save_io.gd)
	PilotRig.set_gear(_vread(data))
	_paint_suit()
	if _plat:
		_plat.flash()

# A slot tile: the piece's picture, slot name and level, in its set's colour.
func _paint_slot(s: String) -> void:
	var b: Button = _slot_tiles[s]
	for c in b.get_children():
		b.remove_child(c)   # out at once: its NEW chip is pinned again below by name (a queued one still answered to it)
		c.queue_free()
	# HIS weapon from the side, fitted whole (twin pistols as a pair), drawn in the rail's square (_draw_slot); the
	# button holds the picture (a picture nobody holds is freed before it is drawn). One rail style: no level here
	# (the Weapon page says it), "Weapon" under the square like every other rail button.
	b.set_meta("wpn_tex", _side_pic(_hero_id()))
	b.set_meta("wpn_twin", _side_twice(_hero_id()))
	b.queue_redraw()
# the tile itself: the rail's square with his weapon in it (SETTLED-2026-12-07.md: one rail style)
func _draw_slot(b: Button, s: String) -> void:
	if s == "Weapon":
		# a neutral square; his element only as a faint glow behind the weapon (Rudy 2026-12-02 "I don't like how the
		# icon is green": the frame itself stays neutral for every hero)
		var r := _rail_box(b, "Weapon")
		var ec := Heroes.element_color(_hero_el())
		WeaponShow.draw_halo(b, r.grow(-4.0), Color(ec, 0.14))
		var ptex: Texture2D = b.get_meta("wpn_tex", null)
		if ptex != null:
			WeaponShow.draw_weapon(b, ptex, r.grow(-5.0), bool(b.get_meta("wpn_twin", false)), 1.0)
		return
	var on := s == selected_slot
	var col: Color = UIKit.RARITY[GearData.ITEMS[gear.equipped[s]].set]
	var edge := Color(col, 0.95) if on else Color(col, 0.45)
	var fill := Color(col.r * 0.2, col.g * 0.2, col.b * 0.28, 0.8) if on else Glass.FILL
	Glass.panel(b, Glass.box(Rect2(Vector2.ZERO, b.size), 12.0), 1.0, edge, fill)
	UIKit.draw_depth(b, b.size, col, true, 0.38)   # the same lift as every card (dev150)

func _fill_bag() -> void:
	if _bag_grid == null or not is_instance_valid(_bag_grid):
		return
	for c in _bag_grid.get_children():
		c.queue_free()
	if not _bag_grid.is_inside_tree():   # (the CHOOSE grid left the page in dev186 and is never shown: six tiles a tap were built for nothing, and kept)
		return
	for set_id in GearData.SETS:
		var id: String = "%s_%s" % [set_id, selected_slot.to_lower()]
		var info: Dictionary = GearData.ITEMS[id]
		var open := GearData.set_unlocked(set_id, t_unlocked) or GearData.owned(gear, id)
		var is_on: bool = gear.equipped[selected_slot] == id
		var rn := GearData.rarity_name(GearData.rarity(gear, id))
		var sub := ("Lv.%d · %s" % [_lvl(id), rn]) if open else UIKit.need_stage(int(GearData.SETS[set_id].unlock_stage) - 1)
		var t := UIKit.tile(info.name, sub, set_id, GearData.SETS[set_id].name, _pic(id) if open else load("res://icons/ui_padlock.png"), Vector2(108, 88))
		if not open:
			t.tooltip_text = "Clear stage %d" % (int(GearData.SETS[set_id].unlock_stage) - 1)
		if not open:
			t.modulate = Color(0.55, 0.55, 0.65, 0.8)
		var item: String = id
		t.pressed.connect(func():
			if open:
				_equip(item))
		if is_on:
			UIKit.equipped_badge(t, UIKit.RARITY[set_id])   # the E badge (Rudy)
		_bag_grid.add_child(t)
	UIKit.reveal(_bag_grid, 0.03, 10.0)

# ------------------------------------------------------------------ actions

func _select(slot: String) -> void:
	selected_slot = slot
	for s in ["Weapon"]:
		_paint_slot(s)
	if not _weapon_news().is_empty():   # his weapon reached a new step: NEW on the tile until its page is opened
		_pin_new(_slot_tiles["Weapon"], Vector2(-4, -6))
	_fill_bag()
	var id: String = gear.equipped[slot]
	var info: Dictionary = GearData.ITEMS[id]
	var lv := _lvl(id)
	var st: Dictionary = GearData.SLOT_STAT[slot]
	var set_info: Dictionary = GearData.SETS[info.set]
	# short and plain (Rudy): name, level over its rarity's cap, the main stat with its next
	# level, the set's extra
	var rar := GearData.rarity(gear, id)
	var cap := GearData.level_cap(rar)   # the rarity cap: copies merged in the Workshop are the weapon stars (DESIGN-stars.md)
	var next_txt := ("  ->  " + _stat_text(slot, lv + 1)) if lv < cap else "  (cap)"
	_detail.text = "%s  Lv.%d / %d  ·  %s\n%s %s%s" % [GearData.weapon_name(id, _hero_id()), lv, cap, GearData.rarity_name(rar), st.text, _stat_text(slot, lv), next_txt]
	_detail.text += "  ·  Chip slots %d / %d" % [Chips.open_slots(lv), Chips.SLOT_COUNT]
	var cost := _wpn_price(lv)
	_upgrade_btn.disabled = lv >= cap or coins < cost
	if lv >= GearData.MAX_LEVEL:
		_upgrade_btn.text = "MAX"
	elif lv >= cap:
		_upgrade_btn.text = "Lv.%d cap
Ascend the hero
to raise it" % cap   # the cap follows the hero s step (Arsenal)
	else:
		_upgrade_btn.text = _upgrade_text(cost, Materials.weapon_need(lv, _hero_el()))
	if _wing_btn:
		_wing_btn.visible = not Heroes.wing_choices(hero).is_empty()
		_wing_btn.queue_redraw()
		_place_looks()
	if _abl_btn:
		_abl_btn.visible = Unlocks.open(_read(), "ability")
		_abl_btn.queue_redraw()   # (no faded button any more: one rail style; the red dot says when an upgrade can be paid)
		UIKit.dot(_abl_btn, Heroes.owned(hero, _view_id) and Heroes.ability_ups(hero, _view_id) < 3 and Heroes.why_not_ability_up(hero, _view_id) == "")
	_place_rail()
	_power_label.text = "POWER %d" % Heroes.power(_vread())
	if _talent_btn:
		UIKit.dot(_talent_btn, Talents.ready_dot(_read()))   # a star can be charted now, once the Star Chart is open (first-hour fixes (h))
	_paint_wallet()
	# the hero's milestones so far (every 5 levels), in place of the old set bonuses
	var hid := _hero_id()
	var hlv := Heroes.level(hero, hid)
	var hgot: Array = []
	for m in Heroes.milestones(hlv):
		hgot.append(String(Heroes.milestone_at((m + 1) * Heroes.MILESTONE_EVERY, hid).text))
	_bonus.text = "%s MILESTONES\n%s" % [String(Heroes.ROSTER[hid].name).to_upper(), ", ".join(hgot) if not hgot.is_empty() else "First at Lv.%d: %s" % [Heroes.MILESTONE_EVERY, Heroes.MILESTONES[0].text]]

func _stat_text(slot: String, lv: int) -> String:
	var per: float = float(GearData.SLOT_STAT[slot].per)
	match slot:
		"Boots":
			return "+%d px" % int(per * lv)
		"Chest":
			var hearts := (1 if lv >= 5 else 0) + (1 if lv >= 10 else 0)
			return "+%d%%%s" % [int(per * lv * 100.0), ("  +%d heart%s" % [hearts, "s" if hearts > 1 else ""]) if hearts > 0 else ""]
	return "+%d%%" % int(round(per * lv * 100.0))

func _equip(id: String) -> void:
	gear.equipped[selected_slot] = id
	_save()
	_select(selected_slot)

# the coins the hero's weapon's next level costs: the catch-up price while he is far behind his best hero (Heroes.weapon_price)
func _wpn_price(wlv: int) -> int:
	return Heroes.weapon_price(hero, _hero_id(), wlv)

# the weapon's UPGRADE cannot be bought now: at its cap, or short of coins (parts can be made up with
# crystals, _pay_upgrade asks). The one rule for the Heroes page's button and the Weapons page's.
func _upgrade_off() -> bool:
	var id: String = gear.equipped["Weapon"]
	var lv := _lvl(id)
	return lv >= GearData.cap_of(gear, id) or coins < _wpn_price(lv)

# coins spent on the Weapons page without rebuilding it (a chip bought in the drawer): its UPGRADE and the
# coin price under it follow the wallet (they were set when the page was built: a lit UPGRADE did nothing)
func _repaint_upgrade(wlayer: Control) -> void:
	_upgrade_btn.disabled = _upgrade_off()
	if wlayer == null or not is_instance_valid(wlayer):
		return
	var ub = wlayer.get_meta("up_btn", null)
	if ub is Button and is_instance_valid(ub) and not (ub as Button).has_meta("cap_go") and (ub as Button).has_meta("cost"):   # (the cap's ASCEND and MAX are not prices)
		(ub as Button).disabled = _upgrade_off()
		TabKit.price_btn_short(ub as Button, coins < _wpn_price(_lvl(gear.equipped["Weapon"])) and not DevTools.on)

func _on_upgrade_pressed() -> void:
	var id: String = gear.equipped[selected_slot]
	var lv := _lvl(id)
	var cost := _wpn_price(lv)
	if lv >= GearData.cap_of(gear, id) or coins < cost:
		return
	Sfx.play("upgrade")
	var up_hid := _hero_id()   # (R1) the hero whose weapon this press upgrades: named before the question, checked after it
	if not await _pay_upgrade(cost, Materials.weapon_need(lv, _hero_el())):
		return
	if up_hid != _hero_id():   # (never: the question is a modal sheet; the paid level is put on HIS weapon all the same)
		var ud := _read()
		var ua := Arsenal.read(ud)
		var ucls := GearData.weapon_class(id)
		if Array(ua[up_hid].owned).has(ucls):
			ua[up_hid].levels[ucls] = clampi(lv + 1, 1, GearData.MAX_LEVEL)
			Arsenal.write(ud, ua)
			_write_data(ud)
		return
	gear.levels[id] = lv + 1
	_save()
	if cost < GearData.upgrade_cost(lv) and not DevTools.on:   # CATCH-UP: a reset of this weapon pays back only what was paid
		var cd := _read()
		var ca := Arsenal.read(cd)
		Arsenal.note_discount(cd, _hero_id(), Arsenal.equipped(ca, _hero_id()), GearData.upgrade_cost(lv) - cost)
		SaveIO.write(cd)
	Progress.bump("upgrades")
	_select(selected_slot)
	if _plat:
		_plat.glow_col = UIKit.RARITY[GearData.ITEMS[id].set] if _plat.glow <= 0.0 else _plat.glow_col
		_plat.flash()
	var b: Button = _slot_tiles[selected_slot]
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2(1.12, 1.12), 0.1)
	tw.tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Gear pages the player has not reached (Unlocks): 1 Turrets, 2 Drone, 3 Workshop
# A TAB THAT HAS JUST APPEARED (2026-12-02): Base, Drone and Forge are hidden until they open (Unlocks); the
# first time one shows it pops in and wears the NEW chip until it is opened (Unlocks.news, category "tab")
const TAB_UNLOCK := {1: "turrets", 2: "drone", 3: "workshop"}
func _new_tab_chips() -> void:
	var d := _read()
	var fresh := Unlocks.news(d, "tab", Unlocks.open_tabs(d))
	for i in TAB_UNLOCK:
		var tid := String(TAB_UNLOCK[i])
		var tb := UIKit.tab_button(_tabs_row, int(i))
		if tb == null or not fresh.has(tid) or not Unlocks.open(d, tid):
			continue
		_pin_new(tb, Vector2(-2, -9))
		if Unlocks.first_sight("tab", tid):
			UIKit.pop_new(tb, 0.3)
		Unlocks.opened({}, "tab", tid)   # NEW CHIPS EXPIRE AFTER ONE VISIT (FIRST-HOUR FIXES (a)): this visit shows it, the next does not

func _hidden_pages() -> Array:
	var d := _read()
	var out: Array = []
	for pair in [[1, "turrets"], [2, "drone"], [3, "workshop"]]:
		if not Unlocks.open(d, pair[1]):
			out.append(pair[0])
	return out

func _show_page(i: int) -> void:
	if i >= 1 and i <= 3 and _tabs_row != null and is_instance_valid(_tabs_row):   # a tab opened once: its NEW chip goes
		var tid := String(TAB_UNLOCK[i])
		if Unlocks.is_new(_read(), "tab", tid):
			Unlocks.opened({}, "tab", tid)
			UIKit.unpin_new(UIKit.tab_button(_tabs_row, i))
	if _forge != null and is_instance_valid(_forge):
		if i == 3:
			_fit_forge()
			_forge.call("tab_shown")   # its first-time guide, once it is the page on show
		else:
			_forge.call("tab_hidden")   # a guide of the Forge goes with it
	if _page_scroll != null:   # (the pager has placed the page: from here the rests are this page's; no jump)
		_page_scroll.rekey("heroes/%d" % i)
	if i != 0 and Hints.tour_on(self) != null:   # the element guide is about the Hero tab: it ends when he leaves it
		Hints.tour_on(self).queue_free()
		remove_meta("tour")
	Hints.close_card(self)   # a hint card is about the tab it came on: another tab closes it (FIRST-HOUR FIXES (g); unseen, it comes back)
	# (phase 2) the pager has slid to the page and filled it if it was new or out of date (_prep_page); this is
	# what opening a tab MEANS: its word in the title row, its tips
	_power_label.text = ("POWER %d" % Heroes.power(_vread())) if i == 0 else ""
	_wallet_page = i   # (the title row shows the one currency this page spends)
	_paint_wallet()
	if i == 0:
		_fit_stage.call_deferred()   # (back on the Hero tab: it fills its screen again)
	call_deferred("_page_tips", i)

# the TabPager's prepare: fill page i the first time it is seen (with its entrance), refresh it in place when the
# save changed while it was away (no entrance). The Hero page is built with the page itself.
func _prep_page(i: int, first: bool) -> void:
	match i:
		0:
			if not first:
				_select(selected_slot)
				if _hero_stale:   # the Forge made shards or spent coins: his panel and the roster's shard bars
					_hero_stale = false
					_paint_roster()
					_paint_hero()
		1:
			_refresh_base(first)   # the base you build took the turrets place (Base, 2026-11-10)
		2:
			_drone_arrive = first
			_refresh_drone()
			_drone_arrive = false
		3:
			_refresh_forge(first)
	# (a neighbour filled for a swipe must not take the title row's word from the page on show)
	_power_label.text = ("POWER %d" % Heroes.power(_vread())) if (_tabs_row as TabStrip).current == 0 else ""


# ------------------------------------------------------------------ stats panel
# Your numbers right now (Rudy): the pilot's damage, crits and fire rate; the base's shield,
# hull and damage reduction; each turret on the base. Power cards in a run add to these.
const BATTLE := preload("res://battle.gd")

func _show_stats() -> void:
	var data := _vread()   # (R1: the hero in view; read only)
	var gs := Heroes.stats(data)
	# his weapon as the fight builds it (night round 5): his own version of the class, its shape chip, the level's
	# pace, the level steps and the mastery (the sheet used to read the plain class row: wrong for 11 of the 12)
	var s_hid: String = String(gs.get("hero", _hero_id()))
	var s_wk: String = String(gs.weapon)
	var s_cls: String = String(GearData.WEAPON_CLASS.get(s_wk, "main"))
	var s_wlv: int = int(gs.get("weapon_level", 1))
	var s_live: Dictionary = Chips.live(data, s_hid, s_cls, s_wlv)
	var w: Dictionary = BATTLE.menu_weapon(s_hid, s_wk, s_wlv, int(s_live.form))
	var s_steps: Dictionary = WeaponSteps.bonus(s_cls, Heroes.style_of(s_hid), s_wlv, bool(s_live.cap))
	var s_mast: Dictionary = Mastery.bonus(data, Arsenal.key(s_hid, s_cls))
	var hit: float = float(w.damage) * float(gs.damage) * (1.0 + float(gs.dmg_boost)) * (1.0 + float(s_steps.atk)) * (1.0 + float(s_mast.atk))
	var per_s: float = float(w.projectiles) * float(maxi(int(w.get("burst", 1)), 1)) * float(gs.fire_rate) * (1.0 + float(s_steps.rate)) * (1.0 + float(s_mast.rate)) / float(w.interval)
	var c_rate: float = float(gs.crit_rate) + float(s_steps.crit) + float(s_mast.crit)
	var c_dmg: float = float(gs.crit_dmg) + float(s_steps.crit_dmg) + float(s_mast.crit_dmg)
	var crit_avg: float = 1.0 + minf(c_rate, 1.0) * (c_dmg - 1.0)
	# the standard sheet (UIKit.sheet, 2026-11-30): his face on top, it scrolls on a short phone
	var sh := UIKit.sheet(self, {"title": "Stats", "sub": String(Heroes.ROSTER[_hero_id()].name), "pic": _hero_portrait(_hero_id()), "pic_px": 72,
		"pic_col": Heroes.element_color(Heroes.element_of(_hero_id()))})
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	sh.body.add_child(v)
	_stat_rows(v, [
		["Damage per hit", "%.2f" % hit],
		["Shots per second", "%.1f" % per_s],
		["Damage per second", "%.1f" % (hit * per_s * crit_avg)],
		["Crit rate", "%d%%" % roundi(c_rate * 100.0)],
		["Crit damage", "x%.2f" % c_dmg],
		["Damage boost", "+%d%%" % roundi(float(gs.dmg_boost) * 100.0)],
		["HP", "%d" % roundi(float(gs.hp))],
		["Defence", "-%d%% damage taken" % roundi(float(gs.def) * 100.0)],
	])
	v.add_child(UIKit.header("Base"))
	_stat_rows(v, [
		["Shield", "%d" % roundi(BATTLE.BASE_SHIELD * float(gs.shield) * float(gs.fortress))],
		["Hull", "%d" % roundi(BATTLE.BASE_HULL * float(gs.fortress))],
		["Damage taken", "%d%%" % (100 - roundi(clampf(float(gs.base_dr), 0.0, 0.6) * 100.0))],   # always the share the base takes: 100% with nothing built, 95% with a 5% cut (one meaning; it read "-0%", then switched between a total and a cut)
	])
	# COOLDOWNS FROM LEVELLING (Heroes.cd_total): both waits as a fight starts, and how much the kit has cut them
	var cdt := Heroes.cd_total(data, BATTLE.PULSE_CD)
	var cd_rows: Array = [["Ability wait", "%d s  (-%d%%)" % [roundi(float(cdt.ability)), roundi((1.0 - float(cdt.ability) / float(cdt.ability_base)) * 100.0)]]]
	if Base.pulse_open(data):
		cd_rows.append(["Pulse wait", "%d s  (-%d%%)" % [roundi(float(cdt.pulse)), roundi((1.0 - float(cdt.pulse) / float(cdt.pulse_base)) * 100.0)]])
	v.add_child(UIKit.header("Cooldowns"))
	_stat_rows(v, cd_rows)
	# the buildings on the base (Base): what each one is giving
	v.add_child(UIKit.header("Buildings"))
	var bsd := Base.read(data)
	var rows: Array = []
	for bid in Base.stats(data).on:
		rows.append(["%s Lv.%d" % [String(Base.BUILDINGS[bid].name), Base.level(bsd, String(bid))], Base.text(String(bid), Base.level(bsd, String(bid)))])
	if rows.is_empty():
		rows.append(["No buildings on the base", "-"])
	_stat_rows(v, rows)
	v.add_child(UIKit.label("Power cards in a fight add to these", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	UIKit.fade_rows(v)   # the rows arrive one after the other

# label on the left, value on the right
# Luna'"'"'s stat icons on the STATS panel (dev182)
const STAT_ICON := {"Damage per hit": "st_atk", "Shots per second": "st_rate", "Damage per second": "st_atk", "Crit rate": "st_crit", "Crit damage": "st_crit", "Damage boost": "st_atk", "HP": "st_hp", "Defence": "st_def", "Shield": "st_def", "Hull": "ic_base", "Damage taken": "st_def", "Ability wait": "ic_energy", "Pulse wait": "ic_energy"}
func _stat_rows(box: VBoxContainer, rows: Array) -> void:
	for r in rows:
		var h := HBoxContainer.new()
		var l: Control = UIKit.iconed(UIKit.ic(String(STAT_ICON.get(r[0], ""))), r[0], 13, UIKit.TEXT) if STAT_ICON.has(r[0]) else UIKit.label(r[0], 13, UIKit.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_theme_constant_override("separation", 10)
		var val := UIKit.label(r[1], 13, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		if String(r[1]).length() > 26:   # a long building line ran into its name: it wraps in the room that is left
			l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(val)
		box.add_child(h)

# ------------------------------------------------------------------ workshop page
# Two sub-tabs (Rudy: sub-tabs, not long scrolls). PARTS: 3 of a part -> 1 of the next
# (Parts.MERGE), one card per merge with Merge (one) and All. GEAR: the inventory of gear
# copies, a Filter, Quick Merge (Common and Uncommon) and merging by hand (any rarity).
func _refresh_workshop(pop: String = "") -> void:
	for c in _workshop_box.get_children():
		c.queue_free()
	var on_tab := func(i: int):
		_ws_tab = i
		_ws_parts_box.visible = i == 0
		_ws_gear_box.visible = i == 1
		_ws_craft_box.visible = i == 2
		if i == 1:
			_refresh_ws_gear()
		elif i == 2:
			_refresh_ws_craft()
	if _ws_tab == 1:   # the Gear sub-tab (weapon copies, merging) is gone: weapons belong to each hero now (Arsenal)
		_ws_tab = 0
	_ws_tabs_row = UIKit.sub_tabs(["Parts", "Craft"], 0 if _ws_tab == 0 else 1, func(i: int):   # sub-tabs in the shared dark-pill style
		_ws_tab = 0 if i == 0 else 2
		_refresh_workshop())
	_workshop_box.add_child(_ws_tabs_row)
	_paint_dots()
	_ws_parts_box = VBoxContainer.new()
	_ws_parts_box.add_theme_constant_override("separation", 10)
	_ws_parts_box.visible = _ws_tab == 0
	_workshop_box.add_child(_ws_parts_box)
	_ws_gear_box = VBoxContainer.new()
	_ws_gear_box.add_theme_constant_override("separation", 10)
	_ws_gear_box.visible = _ws_tab == 1
	_workshop_box.add_child(_ws_gear_box)
	_ws_craft_box = VBoxContainer.new()
	_ws_craft_box.add_theme_constant_override("separation", 10)
	_ws_craft_box.visible = _ws_tab == 2
	_workshop_box.add_child(_ws_craft_box)
	_refresh_ws_parts(pop)
	if _ws_tab == 1:
		_refresh_ws_gear()
	elif _ws_tab == 2:
		_refresh_ws_craft()

func _refresh_ws_parts(pop: String = "") -> void:
	for c in _ws_parts_box.get_children():
		c.queue_free()
	_ws_icons = {}
	var have := Parts.read(_read())
	_ws_parts_box.add_child(UIKit.header("Your parts"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for k in Parts.ORDER:
		var p := UIKit.panel(10)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		var tr := _part_icon(k, 52)
		_ws_icons[k] = tr
		v.add_child(tr)
		v.add_child(UIKit.label(String(Parts.KINDS[k].name), 11, Parts.KINDS[k].color, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIKit.label("x%d" % int(have[k]), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		p.add_child(v)
		row.add_child(p)
	_ws_parts_box.add_child(row)
	_ws_parts_box.add_child(UIKit.header("Merge 3 into 1"))
	for k in Parts.MERGE:
		var to: String = Parts.MERGE[k]
		var n: int = int(have[k]) / Parts.MERGE_COST
		var p := UIKit.panel(10)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(_part_icon(k, 40))
		h.add_child(UIKit.label("x%d" % Parts.MERGE_COST, 16, Color.WHITE))
		h.add_child(UIKit.label("  ->  ", 16, UIKit.MUTED))
		h.add_child(_part_icon(to, 40))
		h.add_child(UIKit.label("x1", 16, Color.WHITE))
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(sp)
		var one := UIKit.gold_button("Merge", 14)
		if k == "alloy":
			_ws_merge_btn = one
		one.custom_minimum_size = Vector2(84, 40)
		one.disabled = n <= 0
		var kind: String = k
		one.pressed.connect(func(): _merge(kind, 1))
		h.add_child(one)
		var all := UIKit.ghost_button("All (%d)" % n, 13)
		all.custom_minimum_size = Vector2(70, 40)
		all.disabled = n <= 1
		all.pressed.connect(func(): _merge(kind, -1))
		h.add_child(all)
		p.add_child(h)
		_ws_parts_box.add_child(p)
	if pop != "" and _ws_icons.has(pop):
		var tr: TextureRect = _ws_icons[pop]
		await get_tree().process_frame
		tr.pivot_offset = tr.size * 0.5
		var tw := tr.create_tween()
		tw.tween_property(tr, "scale", Vector2(1.35, 1.35), 0.1)
		tw.tween_property(tr, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _part_icon(kind: String, px: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = Materials.icon(kind) if Materials.is_material(kind) else Parts.icon(kind)
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _merge(kind: String, times: int) -> void:
	var data := _read()
	var made := Parts.merge(data, kind, times)
	if made <= 0:
		return
	Sfx.play("merge")
	SaveIO.write(data)   # the safe write (save_io.gd)
	Progress.bump("merges", made)
	var to: String = Parts.MERGE[kind]
	var fx := MergeFX.new()
	fx.src = Parts.icon(kind)
	fx.dst = Parts.icon(to)
	fx.col = Parts.KINDS[to].color
	fx.title = "+%d %s%s" % [made, Parts.KINDS[to].name, "s" if made > 1 else ""]
	add_child(fx)
	await fx.finished
	_refresh_workshop(to)

# ---- gear inventory (Workshop > Gear) ----
# Every stack of copies you hold (one tile per piece and rarity, "x3"), filtered and
# sorted (Rudy: by rarity, slot, set, newest). Tap a stack to merge 3 -> 1 of the next
# rarity by hand; QUICK MERGE does every Common and Uncommon stack at once.
const INV_SORTS := ["newest", "rarity", "set"]
const INV_SORT_NAMES := {"newest": "Newest", "rarity": "Rarity", "set": "Set"}

func _inv_stacks() -> Array:
	var out: Array = []
	for id in gear.copies:
		var info: Dictionary = GearData.ITEMS[id]
		if String(info.slot) != "Weapon":
			continue   # heroes (dev172): only weapons are gear now; old armour copies became shards
		if _inv_filter.slot != "" and info.slot != _inv_filter.slot:
			continue
		if _inv_filter.set != "" and info.set != _inv_filter.set:
			continue
		for r in gear.copies[id]:
			if _inv_filter.rarity != "" and r != _inv_filter.rarity:
				continue
			# the lone Common base copy of every owned piece is noise (dev152): hidden unless asked
			if _inv_filter.show == "" and _inv_filter.rarity == "" and r == "common" and int(gear.copies[id][r]) == 1 and GearData.rarity(gear, id) == "common":
				continue
			out.append({"id": id, "rarity": r, "n": int(gear.copies[id][r]), "recent": gear.recent.rfind(id)})
	match String(_inv_filter.sort):
		"newest":
			out.sort_custom(func(a, b): return a.recent > b.recent if a.recent != b.recent else GearData.rarity_index(a.rarity) > GearData.rarity_index(b.rarity))
		"rarity":
			out.sort_custom(func(a, b): return GearData.rarity_index(a.rarity) > GearData.rarity_index(b.rarity) if a.rarity != b.rarity else a.id < b.id)
		"set":
			out.sort_custom(func(a, b):
				var sa := GearData.SET_ORDER.find(GearData.ITEMS[a.id].set)
				var sb := GearData.SET_ORDER.find(GearData.ITEMS[b.id].set)
				return sa < sb if sa != sb else (GearData.SLOTS.find(GearData.ITEMS[a.id].slot) < GearData.SLOTS.find(GearData.ITEMS[b.id].slot) if a.id != b.id else GearData.rarity_index(a.rarity) > GearData.rarity_index(b.rarity)))
	return out

func _filter_text() -> String:
	var bits: Array = []
	if _inv_filter.rarity != "":
		bits.append(GearData.rarity_name(_inv_filter.rarity))
	if _inv_filter.slot != "":
		bits.append(_inv_filter.slot)
	if _inv_filter.set != "":
		bits.append(GearData.SETS[_inv_filter.set].name)
	return ("All" if bits.is_empty() else " · ".join(bits)) + "  ·  " + INV_SORT_NAMES[_inv_filter.sort] + ("" if _inv_filter.show == "all" else "  ·  lone Commons hidden")

func _refresh_ws_gear() -> void:
	for c in _ws_gear_box.get_children():
		c.queue_free()
	if UIKit.CLEAN:
		_refresh_ws_gear_clean()
		return
	gear = GearData.read(_vread())
	var total := 0
	for id in gear.copies:
		total += GearData.total_copies(gear, id)
	# Filter and Quick Merge on one row, the filter in words under it
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var fb := UIKit.ghost_button("Filter", 13)
	fb.custom_minimum_size = Vector2(90, 40)
	fb.pressed.connect(_filter_box)
	row.add_child(fb)
	var ft := UIKit.label(_filter_text(), 11, UIKit.MUTED)
	ft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(ft)
	var qn := GearData.quick_merge_count(gear)
	var qb := UIKit.gold_button("Quick Merge" + ((" (%d)" % qn) if qn > 0 else ""), 13)
	_quick_btn = qb
	qb.custom_minimum_size = Vector2(118, 40)
	qb.disabled = qn <= 0
	qb.pressed.connect(_quick_merge)
	row.add_child(qb)
	_ws_gear_box.add_child(row)
	var qm := UIKit.label("Quick Merge: Common and Uncommon. Rare and up: by hand (tap a stack).  ·  %d copies" % total, 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	qm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # (one line was ~560 px on 448 of room and pushed the box off screen: 2026-12-02 audit)
	_ws_gear_box.add_child(qm)
	var stacks := _inv_stacks()
	if stacks.is_empty():
		var lp := UIKit.panel(12)
		var t := UIKit.label("Nothing yet. Clear stages to find copies." if total == 0 else "Nothing matches this filter.", 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lp.add_child(t)
		_ws_gear_box.add_child(lp)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for s in stacks:
		grid.add_child(_inv_tile(s))
	_ws_gear_box.add_child(grid)
	UIKit.reveal(grid, 0.02, 10.0)
	_power_label.text = "%d copies" % total
	_paint_wallet()

# a stack tile: the piece in its rarity colour, "x3", the set name as the badge
func _inv_tile(s: Dictionary) -> Button:
	var info: Dictionary = GearData.ITEMS[s.id]
	var worn: bool = gear.equipped[info.slot] == s.id and GearData.rarity(gear, s.id) == s.rarity
	var sub := "x%d  ·  %s" % [int(s.n), GearData.rarity_name(s.rarity)]
	var t := UIKit.tile(info.name, sub, s.rarity, GearData.SETS[info.set].name, _pic(s.id), Vector2(108, 96))
	if worn:
		t.add_theme_stylebox_override("normal", UIKit.box(Color(GearData.rarity_color(s.rarity), 0.28), Color.WHITE, 12, 2))
	if GearData.can_merge(gear, s.id, s.rarity):
		var m := UIKit.label("MERGE", 9, UIKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		m.position = Vector2(108 - 44, 3)
		m.size = Vector2(40, 12)
		t.add_child(m)
	var stack := s
	t.pressed.connect(func(): _stack_box(stack))
	return t

# the stack's box: picture, what it is, Merge 3 -> 1 (any rarity, by hand)
func _stack_box(s: Dictionary) -> void:
	var info: Dictionary = GearData.ITEMS[s.id]
	var layer := ColorRect.new()
	layer.color = Color(0, 0.01, 0.04, 0.7)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var p := UIKit.popup_panel()
	var w := minf(size.x - 40.0, 340.0)
	p.custom_minimum_size = Vector2(w, 0)
	p.position = Vector2((size.x - w) * 0.5, size.y * 0.22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var pic := TextureRect.new()
	pic.texture = _pic(s.id)
	pic.custom_minimum_size = Vector2(0, 96)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(pic)
	v.add_child(UIKit.label(info.name, 17, GearData.rarity_color(s.rarity), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.label("%s %s  ·  %s  ·  x%d" % [GearData.rarity_name(s.rarity), info.slot, GearData.SETS[info.set].name, int(s.n)], 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var worn_r := GearData.rarity(gear, s.id)
	v.add_child(UIKit.label("Your %s is %s: cap Lv.%d" % [info.name, GearData.rarity_name(worn_r), GearData.level_cap(worn_r)], 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var nxt := GearData.next_rarity(s.rarity)
	var mb := UIKit.gold_button(("Merge %d  ->  1 %s" % [GearData.MERGE_COST, GearData.rarity_name(nxt)]) if nxt != "" else "Top rarity", 14)
	mb.custom_minimum_size = Vector2(0, 44)
	mb.disabled = not GearData.can_merge(gear, s.id, s.rarity)
	mb.pressed.connect(func():
		layer.queue_free()
		_merge_gear(s.id, s.rarity))
	v.add_child(mb)
	if nxt != "" and int(s.n) < GearData.MERGE_COST:
		v.add_child(UIKit.label("Need %d copies (you have %d)" % [GearData.MERGE_COST, int(s.n)], 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var close := UIKit.ghost_button("Close", 13)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	v.add_child(close)
	p.add_child(v)
	layer.add_child(p)

func _merge_gear(id: String, r: String) -> void:
	var data := _read()
	var g := GearData.read(data)
	var to := GearData.merge(g, id, r)
	if to == "":
		return
	data["gear"] = GearData.write(g)
	SaveIO.write(data)   # the safe write (save_io.gd)
	Progress.bump("merges")
	gear = GearData.read(_vread(data))   # (R1 review: the page's weapon view stays the VIEWED hero's; `g` is the duty hero's, and a later _save would have put his weapon level on the hero in view)
	var fx := MergeFX.new()
	fx.src = _pic(id)
	fx.dst = _pic(id)
	fx.col = GearData.rarity_color(to)
	fx.title = "+1 %s %s" % [GearData.rarity_name(to), GearData.ITEMS[id].name]
	add_child(fx)
	await fx.finished
	_refresh_ws_gear()
	_paint_dots()

func _quick_merge() -> void:
	var data := _read()
	var g := GearData.read(data)
	var made := GearData.quick_merge(g)
	if made <= 0:
		return
	Sfx.play("merge")
	data["gear"] = GearData.write(g)
	SaveIO.write(data)   # the safe write (save_io.gd)
	Progress.bump("merges", made)
	gear = GearData.read(_vread(data))   # (R1 review: the page's weapon view stays the VIEWED hero's; `g` is the duty hero's, and a later _save would have put his weapon level on the hero in view)
	var fx := MergeFX.new()
	fx.src = load("res://parts/alloy.png") if ResourceLoader.exists("res://parts/alloy.png") else null
	fx.dst = load("res://icons/gear_on.png")
	fx.col = GearData.rarity_color("rare")
	fx.title = "%d merge%s" % [made, "s" if made > 1 else ""]
	add_child(fx)
	await fx.finished
	_refresh_ws_gear()
	_paint_dots()

# the Filter box: rows of chips for rarity, slot, set and sort order; Done closes it
func _filter_box() -> void:
	var layer := ColorRect.new()
	layer.color = Color(0, 0.01, 0.04, 0.7)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var p := UIKit.popup_panel()
	var w := minf(size.x - 24.0, 440.0)
	p.custom_minimum_size = Vector2(w, 0)
	p.position = Vector2((size.x - w) * 0.5, 60.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.add_child(UIKit.popup_title("FILTER"))
	var rows := [
		["rarity", "RARITY", [["", "Any"]] + GearData.RARITIES.map(func(r): return [r, GearData.rarity_name(r)])],
		["set", "SET", [["", "Any"]] + GearData.SET_ORDER.filter(func(s): return GearData.set_unlocked(s, t_unlocked)).map(func(s): return [s, GearData.SETS[s].name])],
		["sort", "SORT", INV_SORTS.map(func(s): return [s, INV_SORT_NAMES[s]])],
		["show", "SHOW", [["", "Useful stacks"], ["all", "Everything"]]],
	]
	for spec in rows:
		v.add_child(UIKit.header(spec[1]))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		var key: String = spec[0]
		for opt in spec[2]:
			var b := UIKit.ghost_button(opt[1], 12)
			b.custom_minimum_size = Vector2(0, 42)
			var val: String = opt[0]
			var on: bool = _inv_filter[key] == val
			if on:
				b.add_theme_stylebox_override("normal", UIKit.box(Color(UIKit.CYAN, 0.25), UIKit.CYAN, 10))
			b.pressed.connect(func():
				_inv_filter[key] = val
				layer.queue_free()
				_filter_box())
			flow.add_child(b)
		v.add_child(flow)
	var done := UIKit.gold_button("Done", 14)
	done.custom_minimum_size = Vector2(0, 42)
	done.pressed.connect(func():
		layer.queue_free()
		_refresh_ws_gear())
	v.add_child(done)
	p.add_child(v)
	layer.add_child(p)

# ---- loadouts (Pilot page top row) ----
# Three kits (Loadouts): tap an empty one to save what you wear now; tap a saved one to
# wear it (gear, turrets, drone); tap the one in use to rename it or save over it.
func _paint_loadouts() -> void:
	if _kit_btn != null:
		_kit_btn.queue_redraw()   # (clean) the Loadout square shows the kit in use
	for c in _loadout_row.get_children():
		c.queue_free()
	var data := _read()
	var slots := Loadouts.read(data)
	var act := Loadouts.active(data)
	_loadout_row.add_child(UIKit.label("KIT", 11, UIKit.MUTED))
	for i in Loadouts.SLOTS:
		var s: Dictionary = slots[i]
		var b := UIKit.ghost_button(String(s.name) if s.set else "+ Save", 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 44)
		if i == act:
			b.add_theme_stylebox_override("normal", UIKit.box(Color(UIKit.GOLD, 0.22), UIKit.GOLD, 10))
		elif not s.set:
			b.modulate = Color(1, 1, 1, 0.7)
		var idx := i
		b.pressed.connect(func(): _on_loadout(idx))
		_loadout_row.add_child(b)

func _on_loadout(i: int) -> void:
	var data := _read()
	var slots := Loadouts.read(data)
	if not slots[i].set:
		Loadouts.save_slot(data, i, "", _hero_id())   # (R1) the kit holds the hero IN VIEW: on duty or not, it is his kit
		_write_data(data)
		_paint_loadouts()
		_toast(_kit_saved_text(String(Loadouts.read(data)[i].name)))
		return
	if Loadouts.active(data) == i:
		_loadout_box(i)
		return
	if Loadouts.apply(data, i):
		_write_data(data)
		_view_id = ""   # (R1) a kit equips its hero (Loadouts.apply): the page goes to the hero now on duty
		_load()
		_paint_loadouts()
		_view_hero(_duty_id())   # the kit's hero is on duty now: the showcase, roster, panel and Weapon tile show him
		if _plat:
			_plat.flash()

# "Loadout 1 saved", or "Loadout 1 saved with Sparks" when the hero in view is not the one on duty (R1: say whose kit it is)
func _kit_saved_text(kit_name: String) -> String:
	if _hero_id() == _duty_id():
		return "%s saved" % kit_name
	return "%s saved with %s" % [kit_name, String(Heroes.ROSTER[_hero_id()].name)]

# the kit in use: rename (a text box) or save what you wear now over it
func _loadout_box(i: int) -> void:
	i = clampi(i, 0, Loadouts.SLOTS - 1)   # (a -1 opened "Loadout 0", read the third kit and saved nothing)
	var data := _read()
	var s: Dictionary = Loadouts.read(data)[i]
	# the standard sheet (UIKit.sheet, 2026-11-30)
	var sh := UIKit.sheet(self, {"title": "Loadout %d" % (i + 1), "sub": "Hero, weapon and base in one tap.", "close": ""})
	var layer: Control = sh.layer
	var v: VBoxContainer = sh.foot
	var input := LineEdit.new()
	input.text = String(s.name)
	input.max_length = 14
	input.placeholder_text = "Name"
	input.add_theme_font_size_override("font_size", 14)
	input.custom_minimum_size = Vector2(0, 44)
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(input)
	# (R1) a kit saved from the page holds the hero IN VIEW; when he is not the one on duty the button names him
	var over := UIKit.gold_button("SAVE WHAT I WEAR NOW" if _hero_id() == _duty_id() else "SAVE WITH %s" % String(Heroes.ROSTER[_hero_id()].name).to_upper(), 16)
	over.custom_minimum_size = Vector2(0, 54)
	over.pressed.connect(func():
		var d2 := _read()
		Loadouts.save_slot(d2, i, input.text, _hero_id())
		_write_data(d2)
		UIKit.close_sheet(layer)
		_paint_loadouts()
		_toast(_kit_saved_text(String(Loadouts.read(d2)[i].name))))
	v.add_child(over)
	var ren := UIKit.teal_button("Rename only", 14)
	ren.custom_minimum_size = Vector2(0, 44)
	ren.pressed.connect(func():
		var d2 := _read()
		Loadouts.rename(d2, i, input.text)
		_write_data(d2)
		UIKit.close_sheet(layer)
		_paint_loadouts())
	ren.visible = bool(s.set)   # an empty kit has nothing to rename: SAVE names it
	v.add_child(ren)
	var close := UIKit.ghost_button("Cancel", 13)
	close.custom_minimum_size = Vector2(0, 40)
	close.pressed.connect(func(): UIKit.close_sheet(layer))
	v.add_child(close)

# red dots (Progress.attention): Workshop when a parts or gear merge is possible, and the
# matching Workshop sub-tab
func _paint_dots() -> void:
	var at := Progress.attention(_read())
	if _tabs_row:
		UIKit.tab_dots(_tabs_row, [false, false, false, at.gear])
	if _ws_tabs_row and is_instance_valid(_ws_tabs_row):
		UIKit.tab_dots(_ws_tabs_row, at.gear_ws)

# coins and crystals as icons at the top right (the same wallet as Store and Quests)
func _paint_wallet() -> void:
	if _wallet_box == null:
		return
	var cr := int(_read().get("crystals", 0))
	var kinds := _wallet_kinds(_wallet_page)
	var sig := "%d|%d|%s" % [coins, cr, ",".join(kinds)]
	if String(_wallet_box.get_meta("sig", "")) == sig:
		return   # nothing spent: the wallet stays as it is (it was made again on every tap)
	_wallet_box.set_meta("sig", sig)
	for c in _wallet_box.get_children():
		_wallet_box.remove_child(c)
		c.queue_free()
	if kinds == ["coins"]:
		_wallet_box.add_child(UIKit.amount(UIKit.ic("ic_coin", "ui_coin"), coins, UIKit.GOLD))
	else:
		_wallet_box.add_child(UIKit.wallet(coins, cr))

# ONE CURRENCY A PAGE (the page grammar, rule 4; the CURRENCY TEST of the shared kit, ui_states.gd part 7): what the
# title row shows on each tab. Hero, Base, Drone and Forge all spend coins (their LEVEL UP, BUILD, CRAFT); crystals
# show where they are the price (a drone body's "or 280 crystals" in its drawer), parts where they are consumed.
func _wallet_kinds(_page: int) -> Array:
	return ["coins"]

func _write_data(data: Dictionary) -> void:
	if data.has(VIEW_MARK):   # (R1) a view copy is never saved: a hero in view would go on duty by the back door
		push_error("gear: a view copy of the save was handed to _write_data; nothing written")
		return
	SaveIO.write(data)   # the safe write (save_io.gd)
	# the write may have turned a red-5 hero's spare shards into Star Dust (Beacons.settle_spare): the page's own hero
	# block takes the shards as saved, or the next write of `hero` would put them back and they would be paid twice
	# (review fix 2026-12-05: Evolve to red 5, then a level up, paid the same spare shards again)
	if not hero.is_empty() and typeof(data.get("hero", null)) == TYPE_DICTIONARY:
		hero["shards"] = Heroes.read(data).shards

# ------------------------------------------------------------------ drone page
# The drone sidekick (DroneData): a big preview, its body and weapon pod to choose,
# what it does, and Upgrade (coins). Locked until pilot level 8.
var _drone_arrive := false   # true only while _show_page fills the Drone tab (the tiles rise in then, never after a tap)
var _drone_seen := {}        # what the Drone page last showed (body, pod, level, support): what differs after a tap is what moves
var _drone_place := ""       # where the tapped tile sat (UIKit.tapped_place)

# REBUILT 2026-11-30 (Rudy: "just as clean as the hero menu"): the whole tab lives in drone_tab.gd
# (DroneTab: Drone / Bodies / Weapons / Support, its sheets, its motion). This page only keeps one
# DroneTab in the Drone box and passes _refresh_drone on to it.
var _drone_tab: DroneTab = null

# ------------------------------------------------------------------ the Forge tab
# THE FORGE INSIDE THE HEROES PAGE (Rudy's phone, 2026-12-04: "Forge opens a separate page"). forge.gd is built
# once, `embedded` (no Back, title, coins or wallpaper of its own: the Heroes page has them), in the fourth page of
# the pager, the first time that page is seen; then kept like Base and Drone. Its page is as tall as the view under
# the tabs, so the forge machine and its gold button stay on screen and only its shelf scrolls. What it writes
# (coins, parts, a hero's shards) reaches the wallet at once and the Hero page when it is next shown.
const FORGE := preload("res://forge.gd")
var _forge_page: Control = null
var _forge: Control = null      # forge.gd
var _hero_stale := false        # the Forge wrote the save: the Hero page repaints its panel when it is next shown

func _refresh_forge(first: bool) -> void:
	if _forge_page == null or not is_instance_valid(_forge_page):
		return
	if _forge == null or not is_instance_valid(_forge):
		_forge = FORGE.new()
		_forge.set("embedded", true)
		_forge.set("host", self)
		_forge.set_anchors_preset(Control.PRESET_FULL_RECT)
		_forge.connect("saved", _on_forge_saved)
		_fit_forge()
		_forge_page.add_child(_forge)
		call_deferred("_fit_forge")   # (the pager's place on the page is known after the first layout)
		if not _page_scroll.resized.is_connected(_fit_forge):
			_page_scroll.resized.connect(_fit_forge)
	elif not first:
		_forge.call("refresh")   # the save changed while it was away (a level bought on Base, a fight)

# capture hook (CAP_CALL="_dbg_roster_taps|3"): n locked heroes tapped one after the other, as a finger would (the
# pressed face redraws itself), so a picture shows how many white edges are left
# capture hook (CAP_CALL="_dbg_real_tap|ColFace_sparks"): a REAL tap, a press and a release sent through the window
# as a finger would, on the named control; `then` = a method called after it (a sheet to open on the hero now in view)
func _dbg_real_tap(nm: String = "ColFace_sparks", then: String = "", arg: String = "") -> void:
	var c := find_child(nm, true, false) as Control
	if c == null:
		print("_dbg_real_tap: no control named ", nm)
		return
	var p := c.get_global_rect().get_center()
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		get_viewport().push_input(e)
		await get_tree().process_frame
		await get_tree().process_frame
	print("_dbg_real_tap: ", nm, " -> view ", _view_id, ", on duty ", _duty_id())
	if then != "":
		if arg != "":
			call(then, arg)
		else:
			call(then)

func _dbg_roster_taps(n: String = "3") -> void:
	var k := 0
	for hid in Heroes.list():
		var id := String(hid)
		if k >= int(n) or Heroes.owned(hero, id):
			continue
		for fb in _roster_faces:
			if is_instance_valid(fb) and String(fb.tooltip_text) == String(Heroes.ROSTER[id].name):
				(fb as Button).queue_redraw()
		_tap_hero(id)
		k += 1
		await get_tree().process_frame
		await get_tree().process_frame

# capture hook (CAP_CALL="_dbg_forge_locked|1"; "|0" stays on the Forge): a locked hero tapped, a real merge on the Forge tab, back to the Hero
# tab: the big picture must still be HIM, dark, and the Forge tab's red dot as the save now says
func _dbg_forge_locked(back: String = "1") -> void:
	await _dbg_roster_taps("1")
	(_tabs_row as TabStrip).tap(3)
	for i in 40:
		await get_tree().process_frame
	if _forge != null and is_instance_valid(_forge):
		_forge.call("_dbg_go")
	for i in 20:
		await get_tree().process_frame
	var d := _read()
	print("forge dot check: gear=", Progress.attention(d).gear, " parts=", d.get("parts", {}), " talents=", Talents.affordable(d), " research=", Research.ready(d), " arsenal=", Arsenal.ready(d, Arsenal.raw_selected(d)))
	if back == "1":
		(_tabs_row as TabStrip).tap(0)

# the page's height: the view under the tabs (the whole Heroes page then has nothing more to scroll)
func _fit_forge() -> void:
	if _forge_page == null or not is_instance_valid(_forge_page) or _page_scroll == null:
		return
	var top := 120.0
	if _pager != null and _pager.is_inside_tree() and _page_scroll.is_inside_tree():
		top = _pager.global_position.y - _page_scroll.global_position.y + _page_scroll.scroll_y
	var h := maxf(_page_scroll.size.y - top - 16.0, 600.0)
	if absf(_forge_page.custom_minimum_size.y - h) > 0.5:
		_forge_page.custom_minimum_size = Vector2(0.0, h)
		if _pager != null:
			_pager.update_minimum_size()

func _on_forge_saved() -> void:
	_load()   # coins, parts and his shards as the Forge left them
	# (_load hands PilotRig the real save, the hero on duty: a locked hero tapped on the Hero page keeps his dark
	# picture, or the panel would say Hollow over Rook's shadow when he swipes back)
	if _view_id != "" and Heroes.ROSTER.has(_view_id) and not Heroes.owned(hero, _view_id):
		_show_locked(_view_id)
	else:
		_shade_showcase(false)
	_paint_wallet()
	_paint_dots()   # the Forge tab's red dot goes out once nothing is left to merge
	_hero_stale = true

func _refresh_drone() -> void:
	if not is_instance_valid(_drone_tab):
		UIKit.clear(_drone_box)
		_drone_tab = DroneTab.new(self)
		_drone_box.add_child(_drone_tab)
		_drone_arrive = true
	_drone_tab.refresh(_drone_arrive)

# capture hooks (CAP_CALL="_dbg_drone|sub|1", "_dbg_drone|part|body,wisp", "_dbg_drone|support|medic",
# "_dbg_drone|level", "_dbg_drone|body|warden")
func _dbg_drone(what: String = "sub", arg: String = "0") -> void:
	_refresh_drone()
	_drone_tab.dbg(what, arg)

# the drone body's next star (Gates)
func _on_drone_star() -> void:
	var data := _read()
	var why := DroneData.star_up(data, drone)
	if why != "":
		_toast(why)
		return
	data["drone"] = drone
	_write_data(data)
	coins = int(data.get("coins", 0))
	Sfx.play("merge")
	Progress.bump("upgrades")
	if UIKit.CLEAN:
		var ds := DroneData.star(drone)
		_rarity_fx(String(DroneData.BODIES[drone.body].name), load("res://drone/body_%s.png" % drone.body), ds - 1, ds, "Power +%d%%" % roundi((Gates.RED_STEP if Gates.is_red(ds) else Gates.GOLD_STEP) * 100.0), "Level cap %d" % DroneData.level_cap(drone))
	else:
		_toast("%s: %s" % [DroneData.BODIES[drone.body].name, Gates.long_text(DroneData.star(drone))])
	_refresh_drone()

func _save_drone() -> void:
	var data := _read()
	data["drone"] = drone
	data["coins"] = coins
	SaveIO.write(data)   # the safe write (save_io.gd)

# The pilot standing in the Gear screen: the same live rig as in battle, idling, his
# rifle drifting, flames in the equipped jetpack's style. SWIVEL (Rudy, dev172): drag a
# finger across him to turn him left and right through Luna's turn frames (or Rook's side and
# front poses); he holds the angle, then drifts back to face you after a few seconds.
class PilotShowcase extends Control:
	var view: PilotRigView
	var plat   # HeroStand: where his feet go
	var t := 0.0
	const SWIVEL_ON := false   # Rudy 2026-11-26: dragging him round showed two pictures fading over each other (blurry): he faces you now
	var swivel := 0.0          # -1 facing right .. 0 the camera .. 1 facing left; past 1 or -1 round the back (dev188), wraps at 2
	var _drag := false
	var _idle := 0.0           # seconds since the finger left
	var _hint := 1.0           # "drag to turn" fades once used
	var view_h := 200.0        # his figure box (the Heroes page sets it bigger: SETTLED-2026-12-07.md, ~290 px tall)
	var _pop := 0.0            # the level-up swell (pop): 1 -> 0
	var full_h := 0.0          # (R2) the figure box at full size; 0 = no width limit
	var max_w := 0.0           # (R2; follow3: a TRUE cap) a pose is never drawn wider than this
	var pose_w := 0.0          # the pose as last drawn (smoke and the device pass read them)
	var pose_h := 0.0
	func _ready() -> void:
		view = PilotRigView.new()
		view.height = view_h   # big on the platform (heroes, dev172)
		view.front_only = true   # facing you, chunky and big-headed (Rudy)
		view.rig.calm = true     # the showcase bobs him itself, slower and smaller (grounded, 2026-12-02)
		view.face_override = 0.0
		add_child(view)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _gui_input(ev: InputEvent) -> void:
		if (ev is InputEventScreenTouch or ev is InputEventMouseButton):
			_drag = ev.pressed
			if not ev.pressed:
				_idle = 0.0
		elif (ev is InputEventScreenDrag or ev is InputEventMouseMotion) and _drag and SWIVEL_ON:
			if UIKit.CLEAN:
				# only a slight turn left or right, never his back (Rudy, 2026-11-09)
				swivel = clampf(swivel - ev.relative.x * 0.008, -0.35, 0.35)
			elif PilotRig.spin_ready():
				swivel = wrapf(swivel - ev.relative.x * 0.011, -2.0, 2.0)   # the full circle: Luna's back frames
			else:
				swivel = clampf(swivel - ev.relative.x * 0.011, -1.0, 1.0)
			_hint = 0.0
			queue_redraw()
	# the level-up swell: he grows a little and settles (the energy burst, _level_burst)
	func pop(k: float) -> void:
		_pop = maxf(_pop, k)
		queue_redraw()
	# off the screen (another tab, the page scrolled away) nothing of him is worked out or drawn
	func _on_screen() -> bool:
		return is_visible_in_tree() and get_global_rect().intersects(get_viewport_rect())
	func _process(delta: float) -> void:
		if not _on_screen():
			return
		t += delta
		_pop = maxf(_pop - delta * 2.4, 0.0)
		if not _drag:
			_idle += delta
			if _idle > (1.2 if UIKit.CLEAN else 4.0):
				swivel = move_toward(swivel, 0.0, delta * 0.8)   # drifts back to face you
		# what depends on the hero and his tier (folders, pose, ring) is looked up only when they
		# change: nothing is built or searched for every frame (review 2026-12-02)
		var who_changed: bool = PilotRig.hero != _k_hero or PilotRig.hero_tier != _k_tier or PilotRig.look_dir != _k_look   # (a look put on: skins.gd)
		if who_changed:
			_k_hero = PilotRig.hero
			_k_tier = PilotRig.hero_tier
			_k_look = PilotRig.look_dir
			_spin_ok = PilotRig.spin_ready()
			var pp := PilotRig.pose_path()
			if pp != _pose_path:
				_pose_path = pp
				_pose = load(pp) if pp != "" else null
				_pose_span = HeroFeet.span(pp) if pp != "" else Vector2(0.0, 1.0)
		if _spin_ok:
			view.face_override = 2.0
			view.spin_override = fposmod((1.0 - swivel) * 0.25, 1.0)
		else:
			view.spin_override = -1.0
			view.face_override = swivel
		var aim := -PI / 2.0 - 0.3 + sin(t * 0.7) * 0.35
		# GROUNDED (Rudy, 2026-12-02: "hovering a little bit high over their glow platform"): his
		# measured soles (PilotRig.sole_below) a hair over the stand point, a slow small bob
		# (2.5 px over 3.5 s) so he is alive but on the disc; none in battery saver
		var feet: float = plat.feet_y() if plat else size.y - 40.0
		var lite := Perf.lite()
		_bob = 0.0 if lite else (1.0 - cos(t * TAU / BOB_S)) * 0.5 * BOB_PX
		var h: float = view.height * PilotRig.SIZE
		if who_changed or view.spin_override != _k_spin or view.face_override != _k_face or h != _k_h:
			_k_spin = view.spin_override
			_k_face = view.face_override
			_k_h = h
			# the facing the view is about to give him (as PilotRigView.update sets it), so the frame measured is the one shown
			view.rig.spin = view.spin_override
			if view.spin_override >= 0.0:
				view.rig.face = cos(view.spin_override * TAU)
			elif view.face_override >= -1.0 and view.face_override <= 1.0:
				view.rig.face = view.face_override
			_sole = PilotRig.sole_below(view.rig, h)
			_fig = PilotRig.figure_h(view.rig, h)
		view.update(delta, Vector2(size.x * 0.5, feet - LIFT_PX - _bob - _sole), aim, 0.0 if lite else sin(t * 0.5) * 0.12 + swivel * 0.1, 1.0, 0.0)
		# a SHOWCASE POSE (Luna's, tools/cut_pose.gd) replaces the turn frames while nobody drags him round
		var posing: bool = _pose != null and not (_drag and SWIVEL_ON) and absf(swivel) < 0.02
		view.visible = not posing
		if plat:
			plat.lift = LIFT_PX + (0.0 if posing else _bob)
			plat.foot_w = POSE_FOOT_W if posing else 1.0
		# redraw when the pose comes or goes (evolve, another hero, a tier with or without one) or
		# another pose replaces it, else the frames and the pose would both show, or neither
		if posing != _was_posing or _pose_path != _drawn_path:
			_was_posing = posing
			_drawn_path = _pose_path
			queue_redraw()
		elif posing or (_hint > 0.0 and SWIVEL_ON):
			queue_redraw()
	const BOB_S := 3.5     # one slow breath of the hover, seconds
	const BOB_PX := 2.5    # how far he rises
	const LIFT_PX := 2.0   # his soles over the stand point at rest
	const POSE_FOOT_W := 1.15
	var _bob := 0.0
	var _pose: Texture2D
	var _pose_path := "~"
	var _pose_span := Vector2(0.0, 1.0)
	var _k_hero := "~"       # the hero / tier / facing the cached numbers below belong to
	var _k_tier := -1
	var _k_look := ""
	var _k_spin := -9.0
	var _k_face := -9.0
	var _k_h := -1.0
	var _spin_ok := false    # PilotRig.spin_ready() for this hero and tier
	var _sole := 0.0         # PilotRig.sole_below for the shown frame
	var _fig := 0.0          # PilotRig.figure_h for the shown frame
	var _was_posing := false
	var _drawn_path := "~"
	# the showcase pose: as tall as his figure, soles on the stand point, breathing (scale 1.0 - 1.01
	# about his feet) instead of bobbing; his tier's halo behind it as the frames have. A hero you do
	# not own is shaded through view.modulate (Heroes page _shade_showcase): the pose takes it too
	const POSE_SHARE := 0.95   # a pose stands this share of the figure box tall, the same for every hero (Rudy 2026-12-02: they must match)
	func _draw_pose() -> void:
		var shade: Color = view.modulate
		var canvas_h: float = (_k_h * PilotRig.HERO_SCALE * POSE_SHARE) / maxf(_pose_span.y - _pose_span.x, 0.05)   # every pose the same height (Rook s old frames are a smaller part rig)
		var cw: float = canvas_h * _pose.get_width() / _pose.get_height()
		# (R2) THE WIDTH LIMIT: grown past his full size (a tall stage), a wide pose stops at max_w across (never
		# narrower than it stands at full size: nobody shrinks, a wide hero only grows less)
		pose_w = cw
		# (follow3, 9 Dec) max_w is a TRUE cap for every hero, also where that draws a pose a little under its full size:
		# the "never narrower than at full size" floor kept Solstice at 320 and Berg at 304, 2 units from the viewed bust
		if max_w > 0.0 and cw > max_w:
			var lim: float = max_w
			canvas_h *= lim / cw
			cw = lim
			pose_w = cw
		pose_h = canvas_h * maxf(_pose_span.y - _pose_span.x, 0.05)
		var feet := Vector2(size.x * 0.5, (plat.feet_y() if plat else size.y - 40.0) - LIFT_PX + canvas_h * (1.0 - _pose_span.y))
		# a slow breath (1.2% about his feet: his head rises 3 px over 3.5 s; none in battery saver) and the level-up swell
		var br: float = (1.0 if Perf.lite() else 1.0 + 0.012 * (1.0 - cos(t * TAU / BOB_S))) + 0.05 * _pop * _pop
		var rect := Rect2(-cw * 0.5, -canvas_h, cw, canvas_h)
		var tier: int = PilotRig.hero_tier
		if tier >= 2:
			var hcol: Color = Gates.RED_COL if Gates.is_red(tier) else UIKit.RARITY.get(String(Heroes.ROSTER.get(PilotRig.hero, {}).get("element", "ion")), UIKit.CYAN)
			draw_set_transform(feet, 0.0, Vector2(br, br) * 1.04)
			draw_texture_rect(_pose, rect, false, Color(hcol, 0.22 + 0.08 * sin(t * 2.2)) * shade)
		draw_set_transform(feet, 0.0, Vector2(br, br))
		draw_texture_rect(_pose, rect, false, PilotRig.LIFT * shade)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	func _draw() -> void:
		if view and not view.visible and _pose:
			_draw_pose()
		if _hint <= 0.0:
			return
		var a: float = _hint * (0.45 + 0.25 * sin(t * 3.0))
		var y := size.y - 14.0
		if SWIVEL_ON:
			draw_string(ThemeDB.fallback_font, Vector2(0, y), "<  drag to turn  >" if UIKit.CLEAN else "<  drag to spin  >", HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color(0.6, 0.85, 1.0, a))

# The round platform he stands on: Luna's two layers (gear/platform_floor.png + the
# buildings on the back rim, platform_rim.png), else her single picture (platform.png),
# else a code stand-in. Thin lines link each slot tile to the platform. Set-bonus glow:
# with 3 pieces of one set the rim's windows light up in that set's colour, with all 6
# they glow fully and breathe (platform_rim_lights.png on an additive layer); flash()
# makes them flare when a piece is upgraded.
class PlatformFloor extends Control:
	const FLOOR_UP := 34.0     # stand-in disc centre, up from the bottom of the stage
	const TEX_W := 262.0       # Luna's platform: drawn width, bottom on the stage bottom
	const TEX_FEET := 0.56     # where he stands, as a share of her picture's height
	var tiles := {}
	var t := 0.0
	var _tex: Texture2D        # the floor (or the single picture)
	var _rim: Texture2D
	var _lights: Texture2D       # rim windows (with halo)
	var _floor_lights: Texture2D # the deck's grid lines
	var _light_layer: Control
	var glow := 0.0               # 0 no set bonus, 0.5 three pieces, 1.0 all six
	var glow_col := Glass.CYAN
	var _flash := 0.0
	func _ready() -> void:
		if ResourceLoader.exists("res://gear/platform_floor.png") and ResourceLoader.exists("res://gear/platform_rim.png"):
			_tex = load("res://gear/platform_floor.png")
			_rim = load("res://gear/platform_rim.png")
			if ResourceLoader.exists("res://gear/platform_rim_lights.png"):
				_lights = load("res://gear/platform_rim_lights.png")
			if ResourceLoader.exists("res://gear/platform_floor_lights.png"):
				_floor_lights = load("res://gear/platform_floor_lights.png")
		elif ResourceLoader.exists("res://gear/platform.png"):
			_tex = load("res://gear/platform.png")
		_light_layer = Control.new()
		_light_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_light_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_light_layer.material = add
		_light_layer.draw.connect(_draw_lights)
		add_child(_light_layer)
	func flash() -> void:
		_flash = 1.0
	func _process(delta: float) -> void:
		t += delta
		_flash = maxf(_flash - delta * 1.5, 0.0)
		queue_redraw()
		_light_layer.queue_redraw()
	# how strongly the set colour shows: steady at 3 pieces, breathing at 6, a flare on
	# upgrade
	func _glow_k() -> float:
		return minf(glow * (0.75 + 0.25 * sin(t * 2.4) if glow >= 1.0 else 1.0) + _flash, 1.0)
	# light added on top: the rim windows' halo, a little on the deck lines
	func _draw_lights() -> void:
		var k := _glow_k()
		if _lights == null or not _tex or k <= 0.01:
			return
		var r := _tex_rect()
		_light_layer.draw_texture_rect(_lights, r, false, Color(glow_col, k))
		if _floor_lights:
			_light_layer.draw_texture_rect(_floor_lights, r, false, Color(glow_col, k * 0.12))
	func _tex_rect() -> Rect2:
		var h := TEX_W * _tex.get_height() / _tex.get_width()
		return Rect2(size.x * 0.5 - TEX_W * 0.5, size.y - h, TEX_W, h)
	func feet_y() -> float:
		if _tex:
			var r := _tex_rect()
			return r.position.y + r.size.y * TEX_FEET
		return size.y - FLOOR_UP
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y - FLOOR_UP)
		var rx := minf(size.x * 0.3, 130.0)
		var ry := rx * 0.24
		# links from the tiles to the platform rim
		for s in tiles:
			var b: Button = tiles[s]
			var left: bool = b.position.x < size.x * 0.5
			var from := Vector2(b.position.x + (b.size.x if left else 0.0), b.position.y + b.size.y * 0.5)
			var to := c + Vector2((-rx if left else rx) * 0.8, -ry * 0.4)
			draw_line(from, from.lerp(to, 0.35), Color(Glass.CYAN, 0.25), 1.0, true)
		if _tex:
			# the lit lines and windows are repainted in the set colour (over Luna's cyan)
			var tr := _tex_rect()
			var k := _glow_k()
			draw_texture_rect(_tex, tr, false, Color(0.56, 0.58, 0.66))   # toned down: the grid was too bright (Rudy)
			if _floor_lights and k > 0.01:
				draw_texture_rect(_floor_lights, tr, false, Color(glow_col, 0.45 * k))
			if _rim:
				draw_texture_rect(_rim, tr, false)
			if _lights and k > 0.01:
				draw_texture_rect(_lights, tr, false, Color(glow_col, 0.6 * k))
			return
		# stand-in: side band, top disc, rings, grid, and a slow light sweeping round
		_ellipse(c + Vector2(0, 9), rx, ry, Color(0.03, 0.05, 0.11, 0.95))
		_ellipse(c, rx, ry, Color(0.06, 0.1, 0.2, 0.95))
		for k in 3:
			_ring(c, rx * (1.0 - k * 0.22), ry * (1.0 - k * 0.22), Color(Glass.CYAN, 0.55 - k * 0.15))
		for k in range(-3, 4):
			var x := k * rx * 0.22
			var hy := ry * sqrt(maxf(0.0, 1.0 - pow(x / (rx * 0.78), 2.0))) * 0.78
			draw_line(c + Vector2(x, -hy), c + Vector2(x, hy), Color(Glass.CYAN, 0.12), 1.0, true)
		var a := t * 0.8
		var sweep := PackedVector2Array()
		for i in 13:
			var k := a + 0.9 * i / 12.0
			sweep.append(c + Vector2(cos(k) * rx, sin(k) * ry))
		draw_polyline(sweep, Color(Glass.PURPLE, 0.7), 2.0, true)
		_ring(c + Vector2(0, 9), rx, ry, Color(Glass.PURPLE, 0.35))
	func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40.0
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)
	func _ring(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 41:
			var a := TAU * i / 40.0
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, 1.2, true)

# a gold line that rises over the screen when something reaches a milestone
func _milestone_toast(text: String) -> void:
	_toast("MILESTONE!  " + text)

# a gold line that rises over the screen (kit saved, milestone...)
func _toast(text: String) -> void:
	UIKit.toast(self, text, null, UIKit.GOLD)   # the one toast (2026-11-30)

# ------------------------------------------------------------------ upgrade costs
# Every upgrade: coins, and from Lv.5 also its line's parts (`parts`: Materials.weapon_need / drone_need, the
# whole parts price since 2026-12-04: Alloy, Cells and Cores left weapon and drone prices). The button shows both,
# with what you have; short of parts, it offers crystals for the rest.
func _upgrade_text(coin_cost: int, parts: Dictionary = {}) -> String:
	var needs := parts.duplicate()
	if needs.is_empty():
		return "Upgrade
%d coins" % coin_cost
	return "Upgrade
%d coins
%s" % [coin_cost, Parts.text(needs)]

# Pays for an upgrade (coins + parts, or crystals for missing parts after asking).
# Returns true when paid; the save already has the new coins, crystals and parts.
func _pay_upgrade(coin_cost: int, parts: Dictionary = {}) -> bool:
	if DevTools.on:
		return true   # dev mode: free
	var data := _read()
	var needs := parts.duplicate()
	var have := Parts.read(data)
	var use_crystals := false
	if not Parts.has_all(have, needs):
		var c := Parts.crystals_for_missing(have, needs)
		var lines: Array = []
		for k in needs:
			lines.append("%s: %d / %d" % [Parts.kind(k).name, int(have.get(k, 0)), int(needs[k])])
		use_crystals = await _confirm("NOT ENOUGH PARTS", "
".join(lines) + "

Use %d crystals%s for the missing parts?
(You have %d.)" % [c, Fair.suffix(c), int(data.get("crystals", 0))],
			"Use %d crystals" % c, int(data.get("crystals", 0)) >= c)
		if not use_crystals:
			return false
	var why := Parts.pay(data, coin_cost, needs, use_crystals)
	if why != "":
		return false
	SaveIO.write(data)   # the safe write (save_io.gd)
	coins = int(data.get("coins", 0))
	return true

# A small glass yes/no box over the screen; returns true on yes.
signal _confirm_done(yes: bool)
func _confirm(title: String, body: String, yes_text: String, yes_ok: bool, pic: Texture2D = null) -> bool:
	# the standard sheet (UIKit.sheet, 2026-11-30): the question, one gold yes, Cancel; a tap outside = Cancel
	var co := {"title": title.capitalize() if title == title.to_upper() else title, "lines": Array(body.split("\n", false)), "close": "", "keep": true,
		"on_close": func(): _confirm_done.emit(false)}
	if pic != null:
		co["pic"] = pic
		co["pic_px"] = 84
	var r := UIKit.sheet(self, co)
	var yes := UIKit.gold_button(yes_text if yes_ok else "Not enough crystals", 17)
	yes.custom_minimum_size = Vector2(0, 54)
	yes.disabled = not yes_ok
	yes.pressed.connect(func(): _confirm_done.emit(true))
	r.foot.add_child(yes)
	var no := UIKit.ghost_button("Cancel", 13)
	no.custom_minimum_size = Vector2(0, 40)
	no.pressed.connect(func(): _confirm_done.emit(false))
	r.foot.add_child(no)
	var ans: bool = await _confirm_done
	UIKit.close_sheet(r.layer)
	return ans

func _on_back_pressed() -> void:
	UIKit.go(self, "res://hub.tscn")

# the page rises and fades in over the world (UIKit.enter, dev157); no more black cut
func _fade_in_overlay() -> void:
	UIKit.enter(self)

# The merge animation (Workshop): three copies of the part spiral into a swirling ring,
# a flash and a shock ring, then the new part pops out with a halo and "+1 Plasma Cell".
# Luna's merge layers (fx/merge_*.png, tools/cut_merge_fx.gd): her round merge chamber with
# its three prongs where the parts start, a charge ring and a swirl that spin up, a star
# flash, a shock wave, light rays behind the new part. The light is white, tinted to the
# result's colour. Tap to close once the result shows; closes itself at 2.4 s.
class MergeFX extends Control:
	const FX_CHAMBER := preload("res://fx/merge_chamber.png")
	const FX_SWIRL := preload("res://fx/merge_swirl.png")
	const FX_RING := preload("res://fx/merge_ring.png")
	const FX_FLASH := preload("res://fx/merge_flash.png")
	const FX_SHOCK := preload("res://fx/merge_shock.png")
	const FX_RAYS := preload("res://fx/merge_rays.png")
	const CHAMBER_PX := 340.0
	var src: Texture2D
	var dst: Texture2D
	var col := Color.WHITE
	var title := ""
	var t := 0.0
	var _glow: Control
	var _front: Control
	signal finished

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		_glow = Control.new()
		_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow.material = add
		_glow.draw.connect(_draw_glow)
		add_child(_glow)
		_front = Control.new()   # the parts, drawn over the light
		_front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_front.draw.connect(_draw_front)
		add_child(_front)
		var lbl := UIKit.label(title, 22, col, HORIZONTAL_ALIGNMENT_CENTER)
		lbl.name = "Title"
		lbl.set_anchors_preset(Control.PRESET_CENTER)
		lbl.modulate.a = 0.0
		add_child(lbl)

	func _process(delta: float) -> void:
		t += delta
		var lbl: Label = get_node("Title")
		lbl.position = Vector2(size.x * 0.5 - lbl.size.x * 0.5, _center().y + CHAMBER_PX * 0.5 + 14.0)
		lbl.modulate.a = clampf((t - 1.0) / 0.25, 0.0, 1.0)
		queue_redraw()
		_glow.queue_redraw()
		_front.queue_redraw()
		if t > 2.4:
			_close()

	func _gui_input(e: InputEvent) -> void:
		if t > 1.0 and ((e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed)):
			_close()

	func _close() -> void:
		if is_queued_for_deletion():
			return
		finished.emit()
		queue_free()

	func _center() -> Vector2:
		return Vector2(size.x * 0.5, size.y * 0.42)

	func _icon(tex: Texture2D, c: Vector2, px: float, a: float, rot: float = 0.0) -> void:
		if tex == null or px <= 0.5:
			return
		var s := px / maxf(tex.get_width(), tex.get_height())
		_front.draw_set_transform(c, rot, Vector2(s, s))
		_front.draw_texture(tex, -tex.get_size() * 0.5, Color(1, 1, 1, a))
		_front.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# the dim behind everything, and the chamber (solid metal) under the light
	func _draw() -> void:
		var a := clampf(t / 0.25, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.02, 0.06, 0.8 * a))
		var c := _center()
		var s := CHAMBER_PX * (0.9 + 0.1 * a) / FX_CHAMBER.get_width()
		draw_set_transform(c, 0.0, Vector2(s, s))
		draw_texture(FX_CHAMBER, -FX_CHAMBER.get_size() * 0.5, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# front layer: the three parts flying in, then the result
	func _draw_front() -> void:
		var c := _center()
		if t < 0.85:
			var k := clampf(t / 0.8, 0.0, 1.0)
			var ease_in := k * k * k
			for i in 3:
				var a := -PI * 0.5 + i * TAU / 3.0 + ease_in * TAU * 0.9
				var r := 100.0 * (1.0 - ease_in)   # from the chamber's prongs to the middle
				_icon(src, c + Vector2(cos(a), sin(a)) * r, 64.0 * (1.0 - 0.45 * ease_in), 1.0 - 0.6 * maxf(0.0, k - 0.8) / 0.2, ease_in * 2.0)
		if t > 0.85:
			var p := clampf((t - 0.85) / 0.3, 0.0, 1.0)
			# overshoot pop (ease out back), then a slow bob
			var pop := 1.0 + 2.7 * pow(p - 1.0, 3) + 1.7 * pow(p - 1.0, 2)
			_icon(dst, c + Vector2(0, sin(t * 2.4) * 4.0 * p), 118.0 * pop, 1.0)

	# light layer (additive): charge ring and swirl spinning up, the flash, the shock wave,
	# then the rays behind the new part
	func _draw_glow() -> void:
		var c := _center()
		var k := clampf(t / 0.8, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 0.8) / 0.3, 0.0, 1.0)
		if t < 1.1:
			# the ring tightens and spins faster as the parts close in
			_glow_tex(FX_RING, c, 300.0 - 70.0 * k * k, col * Color(1, 1, 1, minf(t * 3.0, 1.0) * fade), t * (1.0 + 4.0 * k))
			_glow_tex(FX_SWIRL, c, 70.0 + 200.0 * k, col * Color(1, 1, 1, 0.85 * minf(k * 1.6, 1.0) * fade), -t * (3.0 + 9.0 * k * k))
		if t > 0.8 and t < 1.25:
			var f := (t - 0.8) / 0.45
			_glow_tex(FX_FLASH, c, 120.0 + 380.0 * f, Color(1, 1, 1, 1.0 - f * f), f * 0.3)
		if t > 0.8 and t < 1.55:
			var n := (t - 0.8) / 0.75
			_glow_tex(FX_SHOCK, c, 90.0 + 470.0 * n, col * Color(1, 1, 1, 1.0 - n), 0.0)
		if t > 0.9:
			var h := clampf((t - 0.9) / 0.3, 0.0, 1.0)
			_glow_tex(FX_RAYS, c, 330.0 + sin(t * 3.0) * 16.0, col * Color(1, 1, 1, 0.6 * h), t * 0.35)

	func _glow_tex(tex: Texture2D, c: Vector2, px: float, mod: Color, rot: float) -> void:
		var s := px / maxf(tex.get_width(), tex.get_height())
		_glow.draw_set_transform(c, rot, Vector2(s, s))
		_glow.draw_texture(tex, -tex.get_size() * 0.5, mod)
		_glow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# Guided first-time tips per Gear tab (Tips, dev163): the first unseen one shows
func _page_tips(i: int) -> void:
	var list: Array = []
	match i:
		0:
			list = [["gear_upgrade", _upgrade_btn], ["gear_kits", _loadout_row]]
		1:
			if Turrets.mount_open(0, t_unlocked):
				list = [["turrets", null]]
		2:
			if DroneData.open(_read()):
				list = [["drone", null]]
		3:
			return   # the Forge has its own first-time guide (forge.gd _guide, started by _show_page: tab_shown)
	Tips.first(get_tree(), list)
	# the small one-line hints (Hints, 2026-11-10): one a visit, only for what is open
	var sv := Progress.read()
	var hl: Array = []
	match i:
		0:
			if Heroes.read(sv).owned.size() > 1:   # a second hero is his (the first boss gives one): what heroes are for, how more are got
				hl.append("heroes")
			if _ability_hint_due():
				hl.append("ability")
			if _wing_btn != null and is_instance_valid(_wing_btn) and _wing_btn.visible:
				hl.append("wingmate")
		1:
			if FM.walk_due(sv) or FM.choosing(sv):
				return   # THE FIRST MINUTES: the first building is being chosen; nothing else speaks (the hint comes on a later visit)
			hl.append("base")
			if Research.open(sv):
				hl.append("research")
		2:
			if DroneData.support_open(sv):
				hl.append("support")
	# the first-time guide to elements (Hints.tour "hero_element"): once they are open (Unlocks "elements", the
	# first boss), the hand points at his element badge; it goes before the one-line hints
	if i == 0 and Unlocks.open(sv, "elements") and Hints.tour_due(sv, "hero_element"):
		var eb := _hero_tags.get_node_or_null("HeroElement") if _hero_tags != null else null
		if eb != null and Hints.tour(self, "hero_element", {"element": eb, "pic": UIKit.element_icon(String(eb.get_meta("el", "ion")))}):
			return
	if i == 0 and _hero_panel != null and is_instance_valid(_hero_panel):   # the hint sits above his card, never over LEVEL UP (Hints._lift_above)
		set_meta("hint_above", _hero_panel)
	elif has_meta("hint_above"):
		remove_meta("hint_above")
	set_meta("hint_below", i == 1)   # (fresh review, 11 Dec) on the Base page the tip stands UNDER the building card, never over the base it talks about
	Hints.show(self, hl)

# every NEW chip of this page (UIKit.pin_new) keeps the page's own drawing order: the kit lifts its chip three
# layers up, so a chip on the Cards square or a tab showed through the Weapons page, the LEVEL UP sheet and every
# drawer opened over the page. As the host's last child it is still drawn over the host itself.
func _pin_new(host: Control, inset: Vector2) -> void:
	var chip := UIKit.pin_new(host, inset)
	if chip != null:
		chip.z_index = 0

# A SMALL TAG on a button or a face (LONGEVITY-MAP.md item 4, 2026-12-04): "Catch-up" on the level buttons while the
# hero is far behind your best (Heroes.catch_up), "Spotlight" on this week's spotlight hero (Spotlight). Pinned
# inside the left end of a button (`bottom` = bottom centre of a face, inside its frame), so it never sits on the NEW chip
# or the red dot (top right). One per name a host; `on` false takes it off.
const TAG_CATCHUP := Color(0.45, 0.95, 0.72)   # mint: a price that is lower for now
func _tag(host: Control, nm: String, text: String, col: Color, on: bool, bottom: bool = false, px: int = 11) -> void:
	if host == null or not is_instance_valid(host):
		return
	var old := host.get_node_or_null(nm)
	if not on:
		if old != null:
			host.remove_child(old)
			old.queue_free()
		return
	if old != null:
		return
	var p := PanelContainer.new()
	p.name = nm
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.pill(col, 9 if px >= 11 else 6, Vector2(6 if px >= 11 else 4, 0)))
	p.add_child(UIKit.title(text, px, UIKit.INK))
	if bottom:
		p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		p.grow_horizontal = Control.GROW_DIRECTION_BOTH
		p.grow_vertical = Control.GROW_DIRECTION_BEGIN
		p.offset_top = -2.0
		p.offset_bottom = -2.0   # (inside the face's frame: the row under it would draw over it)
	else:   # inside the button, at its left end, clear of its centred label and price
		p.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		p.grow_vertical = Control.GROW_DIRECTION_BOTH
		p.offset_left = 10.0
	host.add_child(p)

# his card book (HeroCards); the Cards square's NEW chip is looked at again when the book closes
func _cards_book() -> void:
	var layer := HeroCards.show(self, _view_id, _read())
	if layer != null:
		layer.tree_exited.connect(func():
			if is_inside_tree():
				_cards_new_chip())

# the Cards square wears NEW while a card has opened in his book and was not tapped yet (HeroCards.news). The
# first look at a hero's book keeps what is open then as seen, in the file too, so an old save starts clean.
func _cards_new_chip() -> void:
	if _cards_btn == null or not is_instance_valid(_cards_btn):
		return
	var d := _read()
	var first := not d.is_empty() and not Dictionary(d.get("new_seen", {})).has(HeroCards.NEW_CAT + _view_id)   # (no save yet: none is made of this list alone)
	var fresh := HeroCards.news(d, _view_id)
	if first and Dictionary(d.get("new_seen", {})).has(HeroCards.NEW_CAT + _view_id):
		_write_data(d)
	if fresh.is_empty():
		UIKit.unpin_new(_cards_btn)
	else:
		_pin_new(_cards_btn, Vector2(-2, -4))

# the NEW steps of the duty hero's weapon (WeaponSteps.news: a ladder row it has just reached). The first ask
# keeps what every hero has reached then as seen, in the file too.
func _weapon_news() -> Array:
	var d := _read()
	var first := not d.is_empty() and not Dictionary(d.get("new_seen", {})).has(WeaponSteps.NEW_CAT)   # (no save yet: none is made of this list alone)
	var every := WeaponSteps.news(d)
	if first and Dictionary(d.get("new_seen", {})).has(WeaponSteps.NEW_CAT):
		_write_data(d)
	var out: Array = []
	var pre := _hero_id() + ":"
	for k in every:
		if String(k).begins_with(pre):
			out.append(String(k))
	return out

# the "spend his shards" hint waits for the visit on which he CAN pay his next ability upgrade (the square
# opens after stage 2, long before any shards: the hint used to come then and pointed at nothing he could do)
func _ability_hint_due() -> bool:
	if _abl_btn == null or not is_instance_valid(_abl_btn) or not _abl_btn.visible:
		return false
	return Heroes.owned(hero, _view_id) and Heroes.why_not_ability_up(hero, _view_id) == ""

# ------------------------------------------------------------------ heroes (dev172)
# The Pilot tab became the HERO page (DESIGN-heroes.md): a roster of complete characters
# instead of armour slots, rated by star grade and BOUGHT (coins + parts, or crystals), a
# few gated by a stage. Roster row (six heroes), the hero on duty on his platform, name +
# grade + element + passive, LEVEL UP (coins), tier + shards + EVOLVE; a locked hero shows
# his price and Unlock buttons instead. The weapon stays as the one gear slot under it.
var hero := {}                 # Heroes.read(save): {selected, owned, levels, tiers, shards}
var _view_id := ""             # the hero the panel talks about (the one on duty, or a locked one you tapped)
var _new_heroes: Array = []    # heroes who joined and were not tapped yet: the NEW chip on their face (Unlocks.news)
var _roster_row: VBoxContainer   # the grade rows (one scrolling row per star grade)
var _hero_panel: PanelContainer
var _hero_name: Label
var _hero_tags: HBoxContainer    # (clean) element, stars, grade
var _hero_chips: HBoxContainer   # (clean) ATK and HP as chips
var _hero_bar: HBoxContainer     # (clean) Lv.N ---- cap
var _kit_btn: Button             # (clean) the Loadout square
var _wing_btn: Button            # (clean) the Wingmate square
var _cards_btn: Button           # (clean) the Cards square: NEW while a card has opened in his book (HeroCards.news)
var _hero_line: Label
var _level_btn: Button
var _level_box: HBoxContainer    # (clean) LEVEL UP + coin + price inside the gold button
var _level_cost: Label
var _stars_l: Label
var _spare_btn: Button         # SPARE SHARDS at red 5 -> Recruit Beacons (Beacons.turn_in; LONGEVITY-MAP.md item 3d)
var _evolve_btn: Button
var _unlock_btn: Button
var _recruit_btn: Button      # a locked hero: to the Beacon Platform (beacon_page.gd)
var _crystal_btn: Button
var _def_btn: Button           # the DEF track (HP instead of hearts, dev172)

# VIEWED AND EQUIPPED ARE TWO THINGS (DESIGN-DECISIONS.md 0.1, R1). `_duty_id()` = the hero ON DUTY (the save's
# hero.selected: Home, fights and every other page see only him). `_hero_id()` = the hero the page TALKS ABOUT: the
# owned hero in view (a tap on a face), else the hero on duty (a locked hero in view keeps `_view_id` alone). Weapon,
# Stats, Ability, Loadout, Cards and Looks follow `_hero_id()`; only `_equip_hero` changes who is on duty.
func _hero_id() -> String:
	if _view_id != "" and Heroes.ROSTER.has(_view_id) and Heroes.owned(hero, _view_id):
		return _view_id
	return Heroes.selected(hero)

func _duty_id() -> String:
	return Heroes.selected(hero)

# THE VIEW CONTEXT (R1): the save as the calculations want it for the hero in view: the real save when he is on duty,
# else a COPY with hero.selected swapped (Heroes.stats, Heroes.power, GearData.read and PilotRig all read "the hero
# on duty" from the save they are handed). Presentation and sums only: a copy carries VIEW_MARK and `_write_data`
# refuses it, so it can never become a second source of saved data.
const VIEW_MARK := "__view_only"
func _vread(data: Dictionary = {}) -> Dictionary:
	var d: Dictionary = data if not data.is_empty() else _read()
	var id := _hero_id()
	var hb = d.get("hero", null)
	if typeof(hb) != TYPE_DICTIONARY or String((hb as Dictionary).get("selected", "")) == id or id == _duty_id():
		return d
	var copy: Dictionary = d.duplicate(true)
	(copy["hero"] as Dictionary)["selected"] = id
	copy[VIEW_MARK] = true
	return copy

var _roster_faces: Array = []   # the round portraits of the clean roster, kept (see _paint_roster)

# The roster under the platform (Rudy's layout): one row per star grade (Common, Uncommon,
# Epic ...), scrolling sideways, every hero a tile: name, "Lv.N · T2" when yours, else what
# he needs (price, or the stage first); locked ones dimmed; the hero on duty lit.
func _paint_roster() -> void:
	if UIKit.CLEAN:
		# (HEROES PAGE, CHANGE) the left column of the heroes you own, the All heroes button, and the drawer's grid
		# when it is open
		_paint_column()
		_paint_grid()
		return
	for c in _roster_row.get_children():
		_roster_row.remove_child(c)
		c.queue_free()
	_roster_faces = []
	var data := _read()
	for g in Heroes.RARITIES.size():
		var ids: Array = []
		for id in Heroes.list():
			if Heroes.rarity(String(id)) == g + 1:
				ids.append(String(id))
		var gi: Dictionary = Heroes.RARITIES[g]
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 8)
		head.add_child(UIKit.label(String(gi.name).to_upper(), 11, gi.color))   # the grade is a word now; stars are earned (Gates)
		_roster_row.add_child(head)
		if ids.is_empty():
			head.add_child(UIKit.label("coming", 11, UIKit.MUTED))
			continue
		var scroll := KineticScroll.new()   # a sideways list (it hands a swipe at its end to the page around it)
		scroll.horizontal = true
		scroll.custom_minimum_size = Vector2(0, 100)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		for hid in ids:
			var h: Dictionary = Heroes.ROSTER[hid]
			var el: String = h.element
			var own: bool = Heroes.owned(hero, hid)
			var on: bool = hid == _hero_id()
			var sub: String
			if own:
				sub = "Lv.%d  ·  %s" % [Heroes.level(hero, hid), Gates.badge(Heroes.tier(hero, hid))]
			elif not Heroes.gate_open(data, hid):
				sub = "Stage %d first" % Heroes.gate(hid)
			else:   # his shards against the unlock price (Heroes.UNLOCK_SHARDS)
				sub = "%d / %d shards" % [Heroes.shards(hero, hid), Heroes.unlock_shards(hid)]
			var pic: Texture2D = _hero_portrait(hid) if own else UIKit.ic("ui_padlock")
			var t := UIKit.tile(h.name, sub, el, "", pic, Vector2(104, 92))
			UIKit.corner_icon(t, UIKit.element_icon(el), 22.0)   # the element badge (Luna's icons)
			if not own:
				t.modulate = Color(0.6, 0.6, 0.7, 0.85)
			elif not on:
				t.modulate = Color(0.8, 0.85, 0.95, 0.9)
			var tap: String = hid
			t.pressed.connect(func(): _tap_hero(tap))
			row.add_child(t)
		scroll.set_content(row)
		_roster_row.add_child(scroll)

# THE LEFT COLUMN (SETTLED-2026-12-07.md, HEROES PAGE, CHANGE): the heroes you own, in Heroes.list()'s order, one
# face under the other; it scrolls when they are more than the stage holds. Built once; a tap only asks the faces to
# draw again (who is SELECTED, who is IN USE), so the column keeps its place under the finger. It is built again only
# when the heroes you own change (one joins on this page).
func _col_ids() -> Array:
	var out: Array = []
	for hid in Heroes.list():
		if Heroes.owned(hero, String(hid)):
			out.append(String(hid))
	return out

func _paint_column() -> void:
	if _col_list == null or not is_instance_valid(_col_list):
		return
	var nd := _read()
	var ids := _col_ids()
	var same: bool = ids == _roster_ids and _roster_faces.size() == ids.size()
	for f in _roster_faces:
		same = same and is_instance_valid(f)
	if same:
		for i in _roster_faces.size():
			var b: Button = _roster_faces[i]
			_shelf_set_viewed(b, String(_roster_ids[i]) == _view_id)   # (the lift: one Motion spring a slot)
			_shelf_redraw(b)
			# the ascend badge, the Spotlight tag and the quest mark follow the save (the ascend badge went after an
			# ASCEND on this page: review 2026-12-05)
			_face_marks(b, String(_roster_ids[i]), nd)
	else:
		_new_heroes = Unlocks.news(nd, "hero", Array(Heroes.read(nd).owned))
		for c in _col_list.get_children():
			_col_list.remove_child(c)
			c.queue_free()
		_roster_faces = []
		_roster_ids = ids
		var pad := Control.new()   # (room over the first slot: a viewed head and a quest mark reach its top)
		pad.custom_minimum_size = Vector2(0, COL_PAD)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_col_list.add_child(pad)
		for id in ids:
			var b := _shelf_btn(String(id))   # (R8: a free bust on its landing strip, no frame)
			_col_list.add_child(b)
			_roster_faces.append(b)
			if _new_heroes.has(String(id)):   # a hero who has just joined: NEW until he is tapped (Unlocks.news, "hero")
				_shelf_pin_new(b)   # (marks2: the column's own small quiet mark, not the kit's wide word pill)
			_face_marks(b, String(id), nd)
		# (review) air under the last slot: at its very end the list rests on a whole row, like every other stop
		# (_place_rail gives it its height; without it the end showed the lower half of a "Lv.N" at the list's top)
		var foot := Control.new()
		foot.name = "ColFoot"
		foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_col_list.add_child(foot)
		_place_rail.call_deferred()   # (the rows take the column's height: whole faces in view)
		_col_show_selected.call_deferred()   # (after it: the rows have their height)
	_paint_all_btn(nd)

func _paint_col_more() -> void:
	if _col_more == null or not is_instance_valid(_col_more) or _col_scroll == null or not is_instance_valid(_col_scroll):
		return
	_col_more.visible = _col_scroll.scroll_y < _col_scroll.max_scroll() - 2.0
	_col_more.queue_redraw()

# the face you look at stays in view (a column longer than the stage opens where he is, and a hero put on duty from
# elsewhere, the drawer or a link from Home or Quests, is scrolled into view). Worked out from his row (a 4 px pad, then
# whole rows of the same height), not from the laid-out list, which may not have laid itself out yet (column review
# 7 Dec: a link to Orbit on a 480 x 800 phone left him below the fold, the column showing nobody on duty)
func _col_show_selected() -> void:
	if _col_scroll == null or not is_instance_valid(_col_scroll):
		return
	var i := _roster_ids.find(_view_id)
	if i < 0 or i >= _roster_faces.size() or not is_instance_valid(_roster_faces[i]):
		return
	var slot: float = (_roster_faces[i] as Control).custom_minimum_size.y
	var vl: float = _col_scroll.size.y
	if vl < slot:
		return   # (not placed yet: the rebuild asks again after _place_rail)
	var a0: float = COL_PAD + slot * float(i)
	var y: float = _col_scroll.scroll_y
	# it stops on a whole row (2 px into the empty foot of the row above, under its "Lv.N"), so no slot shows cut
	if a0 - COL_PAD < y:
		_col_scroll.scroll_to(0.0 if i == 0 else slot * float(i) + 2.0, false)
	elif a0 + slot > y + vl:
		_col_scroll.scroll_to(ceilf((a0 + slot - vl) / slot) * slot + 2.0, false)
	_paint_col_more.call_deferred()

# ==== THE CREW SHELF (DESIGN-DECISIONS.md R8, "B1 refined"; REVIEW-column2.md) ====
# The left column has NO squares and NO frames. One slot = a Button the column's width; inside it, back to front:
#   the slot itself   the lights UNDER the hero: the viewed underlight (selection blue, all of it inside the column)
#                     and the same faint niche light behind every bust, so a dark hero keeps an edge
#   "Bust"            Luna's portrait as a free cut-out, about COL_FACE units, standing on its painted bottom edge
#                     COL_SINK units INTO the landing strip (placed, scaled and tinted only: her picture is untouched)
#   "Front"           the landing strip (dark; its light channel is the hero's RARITY colour and never changes with any
#                     state), the connector and mounting node that join it to the spine, "Lv.N" in plain pale text,
#                     the gold tick (EQUIPPED), the blue chevron (VIEWED), the Spotlight spark
#   the marks         "AscendBadge" (upper right), "QuestMark" (upper left), "NewChip" (upper right): see _face_marks
# THE STATES: VIEWED = the underlight, the bust about 10 % bigger and COL_LIFT units up, the chevron, a wider neutral
# landing surface (COL_SEAT_VIEW; the rarity channel, the touch area and the slot keep their size); EQUIPPED = the one
# gold tick at the strip's right end; ASCEND-READY = a gold up-arrow on a dark disc. Slots never move or resize by
# state, nothing moves while idle; the heroes you are not looking at stand at COL_DIM brightness.
# THE TIE: one hairline SPINE (_col_spine: fixed, NOT part of the scrolling list) down the column's left edge; every
# strip crosses it with a connector that ends in a small mounting node drawn OVER the line. COLUMN_NODES false = the
# fallback: the plain hairline with the plain connector.
const COLUMN_NODES := true     # the mounting nodes on the spine (false = the plain hairline, if they look busy)
const COL_BUST_VIEW := 64.0    # the bust you are looking at (COL_FACE, about +10 %)
const COL_LIFT := 2.0          # ... and how far it rises
const COL_FOOT := 17.0         # from the strip's top edge to the slot's end: the strip, then "Lv.N"
const COL_SEAT_W := 60.0       # the landing strip
const COL_SEAT_VIEW := 67.0    # ... its neutral surface under the hero you are looking at
const COL_SEAT_H := 5.0
const COL_CHANNEL := 50.0      # the rarity light channel in it: the same width in every state
const COL_SINK := 2.5          # how far the strip overlaps the bust's painted bottom edge: nobody floats over his landing
const COL_DIM := 0.92          # the heroes you are not looking at
const COL_PAD := 4.0           # air over the first slot (a viewed head reaches the top of its slot: the list must not cut it)
const COL_SPINE_X := 2.0       # the spine: one unit wide, this far in from the column's left edge
const COL_SPINE_FADE := 12.0   # it fades out over this much at both ends (no caps)
const COL_TAB_W := 8.0         # the connector, COL_TAB_W x 2 ...
const COL_NODE := Vector2(3.0, 4.0)   # ... and its mounting node, drawn over the line
const COL_ARROW := 15.0        # the ascend-ready disc
const COL_NICHE := Color(0.36, 0.47, 0.62)   # the niche light: the same quiet cool lift behind every bust
const COL_SEAT_COL := Color(0.05, 0.068, 0.096)
# FACE CLOSE-UPS, NOT BUSTS (tools/dev/portrait_probe.gd reads every portrait): the picture's own edge cuts through
# the hero, so a free cut-out would show a hard straight cut. A STOPGAP until Luna repaints them as true busts:
# these are drawn with a short soft fade (COL_SOFT_FADE units) at the left, right and bottom edges, by a shader on
# the bust (her PNGs are untouched). When a repaint arrives in heroes/<id>/portrait.png nothing here has to change
# (a true bust has only air at those edges, so the fade does next to nothing to it); take his id off the list then,
# and run tools/dev/portrait_probe.gd with PP_WRITE=1 (it writes portrait_feet.gd: where each picture's foot is).
const COL_SOFT := ["orbit", "mirage", "blaze", "gizmo", "tundra", "inkwell", "cinder", "tusk", "prism", "arc", "solstice", "berg"]
const COL_SOFT_FADE := 6.0
const COL_SOFT_SHADER := "shader_type canvas_item;\nuniform float edge = 0.1;\nvoid fragment() {\n\tfloat e = min(min(UV.x, 1.0 - UV.x), 1.0 - UV.y);\n\tCOLOR.a *= smoothstep(0.0, edge, e);\n}\n"

const PortraitFeet := preload("res://portrait_feet.gd")
static var _col_tex := {}      # the soft lights of the shelf (made once): "glow" radial, "down" / "up" the spine's ends
static var _col_soft_mat: ShaderMaterial = null
static var _bust_feet := {}    # a portrait -> where its painted picture ends, as a share of its height

static func _col_grad(kind: String) -> GradientTexture2D:
	if _col_tex.has(kind):
		return _col_tex[kind]
	var g := Gradient.new()
	var t := GradientTexture2D.new()
	t.width = 64
	t.height = 64
	if kind == "glow":
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.62, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.0)])
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
	else:   # "down": clear at the top, full at the bottom; "up": the other way
		g.offsets = PackedFloat32Array([0.0, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.0 if kind == "down" else 1.0), Color(1, 1, 1, 1.0 if kind == "down" else 0.0)])
		t.fill_from = Vector2(0, 0)
		t.fill_to = Vector2(0, 1)
	t.gradient = g
	_col_tex[kind] = t
	return t

static func _col_light(ci: CanvasItem, r: Rect2, col: Color, a: float) -> void:
	if a > 0.003:
		ci.draw_texture_rect(_col_grad("glow"), r, false, Color(col.r, col.g, col.b, a))

# where a portrait's painted picture ends (1.0 = at its very bottom): the last row that is a real edge, not a stray
# wisp. Read once a picture from its pixels, so a repaint by Luna needs no number changed here. (Headless has no
# pixels to read: 1.0.)
static func _bust_foot(tex: Texture2D) -> float:
	if tex == null:
		return 1.0
	var key: int = tex.get_instance_id()
	if _bust_feet.has(key):
		return _bust_feet[key]
	# (review) the answer for every portrait in the repo is written down by tools/dev/portrait_probe.gd (PP_WRITE=1)
	# in portrait_feet.gd: reading 18 pictures back from the graphics card cost the page's first frame about 30 ms on
	# the PC, and a phone is slower at it. Only a picture that is NOT in that list is read from its pixels, once.
	if PortraitFeet.AT.has(tex.resource_path):
		_bust_feet[key] = float(PortraitFeet.AT[tex.resource_path])
		return _bust_feet[key]
	var out := 1.0
	var im: Image = tex.get_image() if DisplayServer.get_name() != "headless" else null
	if im != null and not im.is_empty():
		if im.is_compressed():
			im.decompress()
		var w: int = im.get_width()
		var last: int = im.get_height() - 1
		while last > 0:
			var n := 0
			for x in range(0, w, 2):
				if im.get_pixel(x, last).a > 0.5:
					n += 2
			if n > w / 6.0:
				break
			last -= 1
		out = float(last + 1) / float(im.get_height())
	_bust_feet[key] = out
	return out

# the strip's top edge inside a slot (the slot's height is the column's row: _col_slot)
func _shelf_seat_y(b: Control) -> float:
	var h: float = b.size.y if b.size.y > 1.0 else b.custom_minimum_size.y
	return h - COL_FOOT

# the bust's rect in its slot: `lift` 0 = at rest, 1 = VIEWED (bigger, COL_LIFT up). Smoke reads it too.
func _shelf_bust_rect(b: Control, id: String, lift: float) -> Rect2:
	var by := _shelf_seat_y(b)
	var s: float = lerpf(COL_FACE, COL_BUST_VIEW, lift)
	var foot: float = by + (1.0 if COL_SOFT.has(id) else COL_SINK) - COL_LIFT * lift   # (a faded foot shows above the strip, not behind it)
	var face: Texture2D = b.get_meta("face", null)
	return Rect2(COL_W * 0.5 - s * 0.5, foot - s * _bust_foot(face), s, s)

# One slot of the shelf (see the head of this block)
func _shelf_btn(id: String) -> Button:
	var b := Button.new()
	b.name = "ColFace_%s" % id
	b.custom_minimum_size = Vector2(COL_W, COL_SLOT)
	b.tooltip_text = String(Heroes.ROSTER[id].name)
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("shelf", true)
	b.set_meta("lift", 1.0 if id == _view_id else 0.0)
	b.set_meta("lift_to", id == _view_id)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var bust := Control.new()
	bust.name = "Bust"
	bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bust.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # (a 256 px portrait at about 58: the imports carry mipmaps)
	bust.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(bust)
	var front := Control.new()
	front.name = "Front"
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(front)
	b.draw.connect(func(): _draw_shelf_under(b, id))
	bust.draw.connect(func(): _draw_shelf_bust(b, bust, id))
	front.draw.connect(func(): _draw_shelf_front(b, front, id))
	b.resized.connect(func(): _shelf_layout(b))
	var tap := id
	b.pressed.connect(func(): _tap_hero(tap))
	UIKit.press_fx(b)
	return b

func _shelf_redraw(b: Control) -> void:
	b.queue_redraw()
	for nm in ["Bust", "Front"]:
		var c := b.get_node_or_null(nm) as Control
		if c != null:
			c.queue_redraw()

# VIEWED comes and goes: the lift (size, rise, underlight, chevron, the wider landing) runs on one Motion spring a
# slot; reduced motion lands at once (Motion.drive snaps). Nothing moves when nothing changes.
func _shelf_set_viewed(b: Button, on: bool) -> void:
	if bool(b.get_meta("lift_to", false)) == on:
		return
	b.set_meta("lift_to", on)
	var to: float = 1.0 if on else 0.0
	if Motion.reduced or not b.is_inside_tree():
		b.set_meta("lift", to)
		_shelf_redraw(b)
	Motion.drive(b, &"lift", float(b.get_meta("lift", 0.0)), to, Motion.SNAP, func(x: float) -> void:
		if is_instance_valid(b):
			b.set_meta("lift", clampf(x, 0.0, 1.0))
			_shelf_redraw(b))

func _draw_shelf_under(b: Button, id: String) -> void:
	# who is VIEWED is read when the slot is drawn, like every other state (the page settles on its hero after the
	# column is built): the first picture of a slot simply IS its state; a change after that moves on the spring
	var want: bool = id == _view_id
	if bool(b.get_meta("lift_to", false)) != want:
		if bool(b.get_meta("drawn", false)):
			_shelf_set_viewed.call_deferred(b, want)
		else:
			b.set_meta("lift_to", want)
			b.set_meta("lift", 1.0 if want else 0.0)
	b.set_meta("drawn", true)
	var lift: float = float(b.get_meta("lift", 0.0))
	var cx: float = COL_W * 0.5
	var by := _shelf_seat_y(b)
	b.set_meta("face", _hero_portrait(id))   # held by the button: a picture nobody holds is freed before it is drawn
	# VIEWED: a pool of selection light under him, all of it inside the column (never a frame)
	_col_light(b, Rect2(cx - 37.0, by - 15.0, 74.0, 31.0), UIKit.T_SELECT, 0.78 * lift)
	_col_light(b, Rect2(cx - 32.0, by - 54.0, 64.0, 68.0), UIKit.T_SELECT, 0.2 * lift)
	_col_light(b, Rect2(cx - 31.0, by - 59.0, 62.0, 66.0), COL_NICHE, 0.2)   # the same faint niche light in every slot

func _draw_shelf_bust(b: Button, bust: Control, id: String) -> void:
	var face: Texture2D = _hero_portrait(id)
	b.set_meta("face", face)
	if face == null:
		return
	var lift: float = float(b.get_meta("lift", 0.0))
	var soft: bool = COL_SOFT.has(id) and not (face is AtlasTexture)
	if soft and bust.material == null:
		if _col_soft_mat == null:
			var sh := Shader.new()
			sh.code = COL_SOFT_SHADER
			_col_soft_mat = ShaderMaterial.new()
			_col_soft_mat.shader = sh
			_col_soft_mat.set_shader_parameter("edge", COL_SOFT_FADE / COL_FACE)
		bust.material = _col_soft_mat
	elif not soft and bust.material != null:
		bust.material = null
	var v: float = lerpf(COL_DIM, 1.0, lift)
	bust.draw_texture_rect(face, _shelf_bust_rect(b, id, lift), false, Color(v, v, v))

# THE LANDING STRIP: a slim dark seat with one bright channel of light in the hero's rarity colour. (cx, y) = the
# middle of its top edge; `w` = the dark surface (wider under the viewed hero); the channel keeps COL_CHANNEL.
func _shelf_seat(ci: CanvasItem, cx: float, y: float, w: float, col: Color) -> void:
	var x: float = cx - w * 0.5
	_col_light(ci, Rect2(x - 6.0, y + 0.5, w + 12.0, 11.0), Color.BLACK, 0.5)                          # its shadow on the ground
	_col_light(ci, Rect2(cx - COL_CHANNEL * 0.5 - 9.0, y - 5.0, COL_CHANNEL + 18.0, 15.0), col, 0.3)   # the channel's bloom
	ci.draw_style_box(UIKit.pill(COL_SEAT_COL, 2, Vector2.ZERO), Rect2(x, y, w, COL_SEAT_H))
	ci.draw_rect(Rect2(x + 2.0, y, w - 4.0, 1.0), Color(0.62, 0.72, 0.84, 0.17))                       # the lit top lip
	ci.draw_rect(Rect2(x + 2.0, y + COL_SEAT_H - 1.0, w - 4.0, 1.0), Color(0, 0, 0, 0.45))
	var c0: float = cx - COL_CHANNEL * 0.5
	ci.draw_rect(Rect2(c0, y + 2.0, COL_CHANNEL, 2.0), col)
	ci.draw_rect(Rect2(c0 + 1.0, y + 2.0, COL_CHANNEL - 2.0, 1.0), Color(1, 1, 1, 0.38))

# what joins a strip to the spine: a COL_TAB_W x 2 connector that CROSSES the line, and (COLUMN_NODES) a small
# mounting node drawn over the line, so the line is seen to pass behind it. They ride with their strip when the list
# scrolls. `nodes` false = the fallback: the connector simply meets the line.
func _shelf_tab(ci: CanvasItem, by: float, nodes: bool) -> void:
	var x0: float = COL_SPINE_X - (1.0 if nodes else 0.0)
	ci.draw_rect(Rect2(x0, by + 1.5, COL_TAB_W, 2.0), UIKit.T_BORDER)
	ci.draw_rect(Rect2(x0 + 2.0, by + 1.5, COL_TAB_W - 2.0, 1.0), Color(0.62, 0.72, 0.84, 0.1))
	if nodes:
		var nr := Rect2(COL_SPINE_X + 0.5 - COL_NODE.x * 0.5, by + 2.5 - COL_NODE.y * 0.5, COL_NODE.x, COL_NODE.y)
		ci.draw_rect(nr.grow(0.5), Color(UIKit.T_BG, 0.9))                                         # a dark seam: the node sits ON the line
		ci.draw_rect(nr, UIKit.T_BORDER.lerp(UIKit.T_TEXT2, 0.42))
		ci.draw_rect(Rect2(nr.position, Vector2(nr.size.x, 1.0)), Color(0.74, 0.82, 0.92, 0.5))    # its one lit edge

func _col_nodes_on() -> bool:
	return COLUMN_NODES and not bool(get_meta("col_nodes_off", false))   # (the meta: a capture of the fallback, tools only)

func _draw_shelf_front(b: Button, front: Control, id: String) -> void:
	var fs0 := _face_state(id)
	var lift: float = float(b.get_meta("lift", 0.0))
	var cx: float = COL_W * 0.5
	var by := _shelf_seat_y(b)
	_col_light(front, Rect2(cx - 31.0, by - 5.0, 62.0, 9.0), UIKit.T_SELECT, 0.36 * lift)   # his light catches the front of the seat
	_shelf_tab(front, by, _col_nodes_on())
	_shelf_seat(front, cx, by, lerpf(COL_SEAT_W, COL_SEAT_VIEW, lift), Heroes.rarity_color(id))
	front.draw_string(get_theme_default_font(), Vector2(0.0, by + 15.0), "Lv.%d" % Heroes.level(hero, id), HORIZONTAL_ALIGNMENT_CENTER, COL_W, 11,
		UIKit.T_TEXT2.lerp(UIKit.T_TEXT, 0.3 + 0.7 * lift))
	if bool(fs0.in_use):   # EQUIPPED: one small solid gold tick at the strip's right end, clear of the rarity channel
		UIStates.equip_mark(front, _shelf_tick_at(b), 4.8)
	if lift > 0.01:   # VIEWED: a small open chevron on the slot's right edge, pointing at the stage
		var cr := _shelf_chevron_rect(b)
		var ch := PackedVector2Array([cr.position, Vector2(cr.end.x, cr.get_center().y), Vector2(cr.position.x, cr.end.y)])
		front.draw_polyline(ch, Color(UIKit.T_SELECT, 0.25 * lift), 3.6, true)
		front.draw_polyline(ch, Color(UIKit.T_SELECT.lerp(Color.WHITE, 0.2), lift), 1.6, true)
	if _shelf_corner(b) == "spot":   # THE WEEKLY SPOTLIGHT: a small soft-gold spark where the arrow would be (the arrow wins)
		var c := _shelf_corner_at(b)
		# (no disc and no ring round it: a ringed cross reads as an "add" button; two bare sparkles read as "featured")
		_col_light(front, Rect2(c - Vector2(11, 11), Vector2(22, 22)), Color.BLACK, 0.55)
		_col_light(front, Rect2(c - Vector2(10, 10), Vector2(20, 20)), SPOT_COL, 0.22)
		for sp in [[Vector2(-1.0, -0.5), 6.5], [Vector2(5.0, 5.0), 3.0]]:
			var pts := PackedVector2Array()
			for i in 8:
				var a: float = -PI * 0.5 + float(i) * PI / 4.0
				pts.append(c + (sp[0] as Vector2) + Vector2(cos(a), sin(a)) * float(sp[1]) * (1.0 if i % 2 == 0 else 0.4))
			front.draw_colored_polygon(pts, SPOT_COL)

# the tick's middle: just over the right end of the strip (the same place whether or not he is viewed)
func _shelf_tick_at(b: Control) -> Vector2:
	return Vector2(COL_W * 0.5 + COL_SEAT_W * 0.5 + 0.5, _shelf_seat_y(b) - 2.5)

# the upper-right place of a slot (the ascend arrow, else the Spotlight spark; NEW covers both until he is tapped)
func _shelf_corner_at(b: Control) -> Vector2:
	return Vector2(COL_W - 8.5, _shelf_seat_y(b) - 52.0)

# what the upper-right place shows now: "new" > "ascend" > "spot" > "" (one thing at a time, never a pile)
func _shelf_corner(b: Control) -> String:
	if b.get_node_or_null("NewChip") != null:
		return "new"
	if bool(b.get_meta("asc", false)):
		return "ascend"
	return "spot" if bool(b.get_meta("spot", false)) else ""

# the marks that are nodes keep their place in the slot when the column gives its rows their height
func _shelf_layout(b: Control) -> void:
	var asc := b.get_node_or_null("AscendBadge") as Control
	if asc != null:
		var c := _shelf_corner_at(b)
		var full: float = COL_ARROW + 10.0
		asc.offset_left = c.x - full * 0.5 - COL_W
		asc.offset_right = c.x + full * 0.5 - COL_W
		asc.offset_top = c.y - full * 0.5
		asc.offset_bottom = c.y + full * 0.5
		asc.visible = _shelf_corner(b) == "ascend"
	var q := b.get_node_or_null("QuestMark") as Control
	if q != null:
		q.position = Vector2(12.0, _shelf_seat_y(b) - 52.0) - Vector2(17, 17)   # (its disc at the bust's upper left)
	var chip := b.get_node_or_null("NewChip") as Control
	if chip != null:   # NEW: the small mark at the bust's upper right, where the arrow would be (_shelf_pin_new)
		var nr := _shelf_new_rect(b)
		chip.position = nr.position
		chip.size = nr.size
		chip.queue_redraw()
	_shelf_redraw(b)

# ---- THE MARKS OF A SLOT (marks2, REVIEW-marks2.md): at most THREE on one bust, each in its own corner:
#   upper left = the quest mark;   upper right = ONE of NEW > the ascend arrow > the Spotlight spark;
#   right edge = the viewed chevron.   The equipped tick is not on the bust: it sits on the strip's right end.
# NEW is as quiet as the other marks now (it was the kit's wide gold word pill, about 40 units: the loudest thing in
# the column, louder than the viewed state). COL_NEW picks its look:
#   "chip" = a gold chip 22 x 11 with NEW in 8-unit capitals: about the size of the quest disc and the arrow, and it
#            still SAYS what it is. THE ONE IN USE. (8 is under the kit's smallest text, 11: three heavy capitals on
#            gold, about 18 px on a phone; the brief allowed it for this one mark.)
#   "dot"  = a small filled gold dot with a dark seam, 11 units (kept to compare: the quietest, but a bare gold dot
#            says nothing by itself, and next to the gold tick and the red-dot language it reads as a stray light).
# The All heroes drawer and every other page keep the kit's word pill (UIKit.pin_new).
const COL_NEW := "chip"
const COL_NEW_DOT := 11.0                   # the dot with its seam
const COL_NEW_CHIP := Vector2(22.0, 11.0)   # the compact chip
func _col_new_style() -> String:
	return String(get_meta("col_new_style", COL_NEW))   # (the meta: a capture of the other look, tools only)

func _shelf_new_rect(b: Control) -> Rect2:
	var c := _shelf_corner_at(b)
	if _col_new_style() == "chip":   # (its right end 1 inside the column: the list clips at the column's edge)
		return Rect2(Vector2(COL_W - 1.0 - COL_NEW_CHIP.x, c.y - COL_NEW_CHIP.y * 0.5), COL_NEW_CHIP)
	return Rect2(c - Vector2(COL_NEW_DOT, COL_NEW_DOT) * 0.5, Vector2(COL_NEW_DOT, COL_NEW_DOT))

# a hero who has just joined: the mark is a node named "NewChip", as the kit's chip is (UIKit.unpin_new takes it
# off when he is tapped; _shelf_corner reads it)
func _shelf_pin_new(b: Control) -> void:
	if b == null or not is_instance_valid(b) or b.get_node_or_null("NewChip") != null:
		return
	var m := Control.new()
	m.name = "NewChip"
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.draw.connect(func():
		var c := m.size * 0.5
		if _col_new_style() == "chip":
			m.draw_style_box(UIKit.pill(Color(0.01, 0.02, 0.04, 0.7), 6, Vector2.ZERO), Rect2(Vector2(-1, -0.4), m.size + Vector2(2, 2)))
			m.draw_style_box(UIKit.pill(UIKit.T_GOLD, 5, Vector2.ZERO), Rect2(Vector2.ZERO, m.size))
			var tf := UIKit.title_font()
			var tw: float = tf.get_string_size("NEW", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			m.draw_string(tf, Vector2(c.x - tw * 0.5, c.y + 3.0), "NEW", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, UIKit.GOLD_INK)
			return
		var r: float = COL_NEW_DOT * 0.5 - 1.5
		m.draw_circle(c + Vector2(0, 0.6), r + 1.5, Color(0.01, 0.02, 0.04, 0.75), true, -1.0, true)   # the dark seam: it reads on a pale bust too
		m.draw_circle(c, r, UIKit.T_GOLD, true, -1.0, true)
		m.draw_arc(c, r - 0.5, PI * 1.05, PI * 1.75, 8, Color(1, 1, 1, 0.55), 1.0, true))             # one small light on it
	b.add_child(m)
	_shelf_layout(b)

func _shelf_chevron_rect(b: Control) -> Rect2:
	return Rect2(COL_W - 5.5, _shelf_seat_y(b) - 27.0 - 5.5, 4.0, 11.0)

# "Lv.N" under the strip, as drawn (the font's own box)
func _shelf_lv_rect(b: Control, id: String) -> Rect2:
	var f := get_theme_default_font()
	var w: float = f.get_string_size("Lv.%d" % Heroes.level(hero, id), HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var base: float = _shelf_seat_y(b) + 15.0
	return Rect2(COL_W * 0.5 - w * 0.5, base - f.get_ascent(11), w, f.get_ascent(11) + f.get_descent(11))

# every mark the slot shows now and where its ink is: name -> Rect2 in the slot ("quest", "new" / "ascend" / "spot",
# "chevron", and "tick" on the strip). Smoke holds the limit with it: never two in one place, none on the level.
func _shelf_mark_rects(b: Control) -> Dictionary:
	var out := {}
	var c := _shelf_corner_at(b)
	var q := b.get_node_or_null("QuestMark") as Control
	if q != null and q.visible:
		out["quest"] = Rect2(q.position + Vector2(17, 17) - Vector2(9, 9), Vector2(18, 18))
	match _shelf_corner(b):
		"new":
			out["new"] = _shelf_new_rect(b)
		"ascend":
			out["ascend"] = Rect2(c - Vector2(COL_ARROW, COL_ARROW) * 0.5, Vector2(COL_ARROW, COL_ARROW)).grow(1.0)
		"spot":
			out["spot"] = Rect2(c + Vector2(-7.5, -7.0), Vector2(15.5, 15.0))
	if bool(b.get_meta("lift_to", false)):
		out["chevron"] = _shelf_chevron_rect(b).grow(1.0)
	var id := String(b.name).trim_prefix("ColFace_")
	if bool(_face_state(id).in_use):
		out["tick"] = Rect2(_shelf_tick_at(b) - Vector2(5.8, 5.8), Vector2(11.6, 11.6))
	return out

# THE SPINE: one hairline in the structural border colour down the column's left edge, fading out at both ends; no
# caps, no fill, no right wall. It belongs to the column, not to the list: it stays while the strips ride past.
func _draw_col_spine(sp: Control) -> void:
	var h: float = sp.size.y
	if h < COL_SPINE_FADE * 2.0 + 2.0:
		return
	var col: Color = UIKit.T_BORDER
	sp.draw_texture_rect(_col_grad("down"), Rect2(COL_SPINE_X, 0.0, 1.0, COL_SPINE_FADE), false, col)
	sp.draw_rect(Rect2(COL_SPINE_X, COL_SPINE_FADE, 1.0, h - COL_SPINE_FADE * 2.0), col)
	sp.draw_texture_rect(_col_grad("up"), Rect2(COL_SPINE_X, h - COL_SPINE_FADE, 1.0, COL_SPINE_FADE), false, col)
# ==== END THE CREW SHELF ====

# One face button of the ALL HEROES DRAWER (the column's slots are _shelf_btn): a thin rarity border round his
# portrait, the state drawn by _draw_framed_face; `face` = the tile's side, `top` = where it starts (room above for
# the lift), `named` = his name under it
func _face_btn(id: String, sz: Vector2, face: float, top: float, named: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = sz
	b.tooltip_text = String(Heroes.ROSTER[id].name)
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("face_px", face)
	b.set_meta("face_top", top)
	b.set_meta("named", named)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func(): _draw_framed_face(b, id))
	var tap := id
	if named:
		b.pressed.connect(func(): _grid_tap(tap))
	else:
		b.pressed.connect(func(): _tap_hero(tap))
	UIKit.press_fx(b)
	return b

# ALL HEROES: the column's foot, the way into the whole collection (a red dot when a hero you do not own can join)
func _all_heroes_btn() -> Button:
	var b := Button.new()
	b.name = "AllHeroes"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(COL_W, ALL_H)
	b.size = Vector2(COL_W, ALL_H)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var r := Rect2(4.0, 2.0, b.size.x - 8.0, 34.0)
		var sb := UIKit.box(Color(UIKit.T_PANEL, 0.94), UIKit.T_BORDER, 12, 1)
		UIKit.flat(sb)
		b.draw_style_box(sb, r)
		b.draw_line(Vector2(r.position.x + 10.0, r.position.y + 1.5), Vector2(r.end.x - 10.0, r.position.y + 1.5), Color(1, 1, 1, 0.16), 1.0, true)
		var c := r.get_center()
		var art := _rail_art("all_heroes")   # Luna's icon once painted (icons/rail_all_heroes.png), else four small frames
		if art != null:
			b.draw_texture_rect(art, Rect2(c - Vector2(14, 14), Vector2(28, 28)), false)
		else:
			for k in 4:
				var p := c + Vector2(-10.0 + float(k % 2) * 11.0, -10.0 + floorf(k / 2.0) * 11.0)
				var rc: Color = Heroes.RARITIES[mini(k + 1, Heroes.RARITIES.size() - 1)].color
				b.draw_rect(Rect2(p, Vector2(9, 9)), Color(rc, 0.3))
				b.draw_rect(Rect2(p, Vector2(9, 9)), Color(rc, 0.9), false, 1.2)
		b.draw_string(get_theme_default_font(), Vector2(0, b.size.y - 4.0), "All heroes", HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 10, UIKit.SOFT))
	b.pressed.connect(_all_heroes)
	UIKit.press_fx(b)
	return b

func _paint_all_btn(nd: Dictionary) -> void:
	if _all_btn == null or not is_instance_valid(_all_btn):
		return
	var join := false
	for hid in Heroes.list():
		if not Heroes.owned(hero, String(hid)) and Heroes.can_afford(nd, String(hid)):
			join = true
	UIKit.dot(_all_btn, join)   # a hero can join: his face in the drawer carries the dot too
	_all_btn.queue_redraw()

# THE ALL HEROES DRAWER (a proper collection screen): the four filter chips, every hero four a row in Luna's rarity
# frames with his name under him, Lv on the ones you own, the ones you do not as a dark shape with one requirement
# line ("Stage 10", "Recruit", "Unlock"); a tap is a peek: the drawer goes and the stage shows him (a hero you own
# goes on duty, as a tap in the column does)
var _coll: Dictionary = {}
var _grid_box: VBoxContainer = null
var _grid_faces: Array = []
var _grid_ids: Array = []
var _coll_count: Label = null
func _all_heroes() -> void:
	if not _coll.is_empty() and is_instance_valid(_coll.get("layer", null)):
		return
	_coll = UIKit.sheet_frame(self, _coll_closed, Color(UIKit.CYAN, 0.6), {"name": "HeroCollection"})
	var body: VBoxContainer = _coll.body
	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", 0)
	head.add_child(UIKit.popup_title("All heroes"))
	_coll_count = UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	_coll_count.name = "CollectionCount"
	head.add_child(_coll_count)
	body.add_child(head)
	_grid_box = VBoxContainer.new()
	_grid_box.name = "HeroCollectionGrid"
	_grid_box.add_theme_constant_override("separation", 12)
	body.add_child(_grid_box)
	_grid_faces = []
	_build_grid()
	var x := UIKit.ghost_button("Close", 13)
	x.name = "CollectionClose"
	x.custom_minimum_size = Vector2(0, 44)
	x.pressed.connect(_coll.close)
	(_coll.foot as VBoxContainer).add_child(x)

func _coll_closed() -> void:
	_coll = {}
	_grid_faces = []
	_grid_ids = []
	_grid_box = null
	_coll_count = null

func _coll_open() -> bool:
	return not _coll.is_empty() and is_instance_valid(_coll.get("layer", null)) and _grid_box != null and is_instance_valid(_grid_box)

func _build_grid() -> void:
	if not _coll_open():
		return
	for c in _grid_box.get_children():
		_grid_box.remove_child(c)
		c.queue_free()
	var nd := _read()
	_grid_box.add_child(_filter_row())
	_grid_ids = _roster_shown()
	_grid_faces = []
	var px := _grid_px()
	var grid := GridContainer.new()
	grid.name = "HeroGrid"
	grid.columns = GRID_COLS
	grid.add_theme_constant_override("h_separation", GRID_GAP)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for hid in _grid_ids:
		var id := String(hid)
		var b := _face_btn(id, Vector2(px, px + 18.0), px - 8.0, 5.0, true)
		b.name = "GridFace_%s" % id
		grid.add_child(b)
		_grid_faces.append(b)
		if _new_heroes.has(id):
			_pin_new(b, Vector2(-10, 2))
		_face_marks(b, id, nd)   # the red "he can join" dot, the ascend badge, the Spotlight tag, the quest mark
	if _grid_ids.is_empty():
		var none := UIKit.label("No hero fits these filters", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		none.custom_minimum_size = Vector2(0, 60)
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_grid_box.add_child(none)
	var mid := CenterContainer.new()
	mid.add_child(grid)
	_grid_box.add_child(mid)
	_paint_coll_count()

func _paint_coll_count() -> void:
	if _coll_count == null or not is_instance_valid(_coll_count):
		return
	_coll_count.text = "%d of %d heroes" % [_col_ids().size(), Heroes.list().size()]

# the drawer's faces follow the page (a hero levelled, unlocked or put on duty while it is open)
func _paint_grid() -> void:
	if not _coll_open():
		return
	var nd := _read()
	for i in _grid_faces.size():
		if is_instance_valid(_grid_faces[i]):
			(_grid_faces[i] as Button).queue_redraw()
			_face_marks(_grid_faces[i] as Button, String(_grid_ids[i]), nd)
	_paint_coll_count()

# a tap in the drawer: the drawer goes, the stage shows him (the peek)
func _grid_tap(id: String) -> void:
	if _coll_open():
		(_coll.close as Callable).call()
	_tap_hero(id)
	_col_show_selected()

# A portrait cut to a circle (Rudy 2026-11-26: the faces went outside their circles, and Rook was only
# a close-up of his helmet). The picture is laid on a round polygon: the widest square that fits, taken
# from the TOP of the portrait, so every hero shows head and shoulders at the same size.
const FACE_ZOOM := 1.15
func _round_face(ci: CanvasItem, tex: Texture2D, c: Vector2, r: float, alpha: float, tint: Color = Color.WHITE) -> void:
	var base: Texture2D = tex
	var reg := Rect2(Vector2.ZERO, tex.get_size())
	if tex is AtlasTexture:
		base = (tex as AtlasTexture).atlas
		reg = (tex as AtlasTexture).region
	var side: float = minf(reg.size.x, reg.size.y)
	# a little wider than that square, its bottom kept (2026-12-02, Rudy: "Rook is too zoomed in on him"): the head sits
	# smaller with more shoulders under it; above and beside the portrait there is only its see-through edge
	var s2: float = side * FACE_ZOOM
	var sq := Rect2(reg.position.x + reg.size.x * 0.5 - s2 * 0.5, reg.position.y + side - s2, s2, s2)
	var bs: Vector2 = base.get_size()
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		var d := Vector2(cos(a), sin(a))
		pts.append(c + d * r)
		uvs.append((sq.position + (d * 0.5 + Vector2(0.5, 0.5)) * sq.size) / bs)
	ci.draw_colored_polygon(pts, Color(tint.r, tint.g, tint.b, alpha), uvs, base)   # tint: a borrowed face in the new hero s colour (Heroes.tint)

# THE ROSTER WITH LUNA'S RARITY FRAMES (2026-12-04; icons/hero_frame_<rarity>.png, tools/cut_beacons.gd): a square
# portrait in the frame's clear centre (FRAME_HOLE of its side, the face a little bigger so it runs under the metal),
# then her frame over it. A rarity Luna has not painted (Legendary) gets a plain stand-in border of its colour.
# THE STATE LANGUAGE (SETTLED-2026-12-07.md, GRAMMAR ADDENDUM; never by colour alone):
#  - SELECTED, the hero you are looking at: a lit frame in cool light, lifted a little over a soft shadow;
#  - IN USE, the hero on duty: filled warm round his frame and the equipped mark (a gold disc with a tick);
#  - a hero you do not own: his face dark, his frame keeps its rarity colour, one requirement line and a small padlock.
# The column's faces carry "Lv.N" on a tab across the frame's foot; the drawer's carry it in the window and the name
# under the frame.
const FRAME_PX := 60.0
const FRAME_HOLE := Vector2(0.162, 0.838)
const FACE_LIFT := 3.0
const FACE_EDGE := 2.0          # (R4) the thin rarity border
const SPOT_PX := 8              # (marks2: the word pill at HALF its size. It was 11-unit letters in a 60 x 13 pill over his head; it is
# 8-unit letters in about 45 x 10 now (a little over half the area), riding the frame's top edge. 8 is under the kit's
# smallest text, 11: the team asked for the half size on this one mark; about 18 px on a phone.)
const SPOT_PAD := 3.0
const SPOT_H := 10.0
# the Spotlight word pill of a drawer tile: centred on the frame's top edge, far from the "Lv.N" tab at its foot
func _spot_pill_rect(tile: Rect2) -> Rect2:
	var sw: float = UIKit.title_font().get_string_size("Spotlight", HORIZONTAL_ALIGNMENT_LEFT, -1, SPOT_PX).x
	return Rect2(roundf(tile.get_center().x - sw * 0.5 - SPOT_PAD), tile.position.y - SPOT_H * 0.5, sw + SPOT_PAD * 2.0, SPOT_H)
# "Lv.N" on a framed face: a tab across the frame's foot (a small face), in the window (the drawer)
func _face_lv_rect(tile: Rect2, lt: String, duty: bool) -> Rect2:
	var small: bool = tile.size.x < 80.0
	var tw: float = UIKit.title_font().get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11 if small else 12).x
	var cx: float = tile.get_center().x - (5.0 if duty and small else 0.0)
	var py: float = (tile.end.y - 8.0) if small else (tile.end.y - FACE_EDGE - 19.0)
	return Rect2(cx - tw * 0.5 - 5.0, py, tw + 10.0, 15.0 if small else 16.0)
const SPOT_COL := UIKit.T_GOLD * 0.62 + UIKit.T_TEXT * 0.38   # (R4) the Spotlight mark: soft gold (tokens: gold lifted toward the text)
const LOCKED_FACE := Color(0.2, 0.22, 0.27)   # (R4) every locked portrait is multiplied by this, then veiled
const SEL_COL := UIStates.SEL   # SELECTED: the shared kit's cool light
func _face_rect(b: Control) -> Rect2:
	var bs: Vector2 = b.size if b.size.x > 1.0 else b.custom_minimum_size
	var s: float = float(b.get_meta("face_px", minf(bs.x, bs.y)))
	return Rect2(Vector2(roundf((bs.x - s) * 0.5), float(b.get_meta("face_top", (bs.y - s) * 0.5))), Vector2(s, s))

# a face's state: SELECTED (you look at him), IN USE (he is on duty), both, or neither (smoke reads it too)
func _face_state(id: String) -> Dictionary:
	var own: bool = Heroes.owned(hero, id)
	return {"own": own, "in_use": own and id == _duty_id(), "selected": id == _view_id}   # (R1: both true together on the equipped hero in view)

func _draw_framed_face(b: Button, id: String) -> void:
	var fs0 := _face_state(id)
	var own: bool = fs0.own
	var duty: bool = fs0.in_use
	var sel: bool = fs0.selected
	var face: Texture2D = _hero_portrait(id)
	b.set_meta("face", face)   # held by the button: a picture nobody holds is freed before it is drawn
	var tile := _face_rect(b)
	if sel:
		tile.position.y -= FACE_LIFT
	var s: float = tile.size.x
	var small: bool = s < 80.0
	# (R4, DESIGN-DECISIONS.md 0.1) A THIN RARITY BORDER in his rarity's colour instead of the heavy metal frame (Luna's
	# frame pictures stay in the repo, unused here; her portraits are untouched): the portrait fills nearly the whole
	# tile. VIEWED = the selection-blue outline OUTSIDE the border, a dark gap between them, on the lift's shadow and
	# halo (never the border alone, and not a rarity colour's place); EQUIPPED = the gold tick (a shape, so a gold
	# Legendary border is never mistaken for it). Both show together on the equipped hero in view.
	var win := tile.grow(-FACE_EDGE)
	if sel:
		UIStates.draw_selected(b, tile.grow(3.0), 8.0)
	b.draw_rect(tile, UIKit.T_BG)
	b.draw_rect(win, UIKit.CARD_HI)
	if face != null:
		if own:
			_square_face(b, face, win, 1.0, Color.WHITE)
		else:
			# EVERY locked face in ONE dark treatment: the same dark tint for all (no stand-in colour: it lit some
			# faces up), then a veil of the background token that greys what colour is left
			_square_face(b, face, win, 1.0, LOCKED_FACE)
			b.draw_rect(win, Color(UIKit.T_BG, 0.42))
	var rc: Color = Heroes.rarity_color(id)
	b.draw_rect(tile.grow(-FACE_EDGE * 0.5), Color(rc, 0.95) if own else Color(rc.lerp(UIKit.T_BORDER, 0.45), 0.8), false, FACE_EDGE)
	if sel:   # the viewed outline: selection blue, 2 px, a 2 px dark gap from the rarity border
		b.draw_rect(tile.grow(1.0), UIKit.T_BG, false, 2.0)
		b.draw_rect(tile.grow(3.0), UIKit.T_SELECT, false, 2.0)
	var tf := UIKit.title_font()
	if bool(b.get_meta("spot", false)):   # THE WEEKLY SPOTLIGHT: a small soft-gold word pill on the top edge (R4: no pink; marks2: half the size again)
		var sr := _spot_pill_rect(tile)
		b.draw_style_box(UIKit.pill(SPOT_COL, 5, Vector2.ZERO), sr)
		b.draw_string(tf, Vector2(sr.position.x + SPOT_PAD, sr.position.y + 8.0), "Spotlight", HORIZONTAL_ALIGNMENT_LEFT, -1, SPOT_PX, UIKit.INK)
	if bool(b.get_meta("named", false)):   # the drawer: his name under the frame
		b.draw_string(get_theme_default_font(), Vector2(0, tile.end.y + FACE_LIFT * (1.0 if sel else 0.0) + 14.0), String(Heroes.ROSTER[id].name),
			HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 11, UIKit.TEXT if own else UIKit.SOFT)
	if own:   # "Lv.20" on a hero you own: a tab across the frame's foot (the column), in the window (the drawer)
		var lt := "Lv.%d" % Heroes.level(hero, id)
		var fs := 11 if small else 12
		var pr := _face_lv_rect(tile, lt, duty)
		var ps := UIKit.pill(Color(0.02, 0.035, 0.07, 0.92), 8, Vector2.ZERO)
		ps.border_color = UIKit.T_BORDER
		ps.set_border_width_all(1)
		b.draw_style_box(ps, pr)
		b.draw_string(tf, Vector2(pr.position.x + 5.0, pr.position.y + (11.5 if small else 12.5)), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UIKit.TEXT)
		if duty:   # THE EQUIPPED MARK: a gold disc with a tick at the frame's foot corner
			var mc := Vector2(tile.end.x - 3.0, tile.end.y - (1.0 if small else 4.0))
			var mr: float = 8.0 if small else 9.0
			UIStates.equip_mark(b, mc, mr)
		return
	# A HERO YOU DO NOT OWN: the dark shape, the shard bar, one requirement line with a small padlock ("Stage 10",
	# "Recruit", "Unlock")
	var band := Rect2(win.position.x, win.end.y - 18.0, win.size.x, 18.0)
	var fill: float = Heroes.unlock_fill(hero, id)
	if fill > 0.0:   # THE SHARD BAR (plan section 7): gold, along the bottom of the window
		var bar := Rect2(band.position + Vector2(3, -5), Vector2(band.size.x - 6.0, 3))
		b.draw_rect(bar, Color(0, 0, 0, 0.7))
		b.draw_rect(Rect2(bar.position, Vector2(bar.size.x * fill, bar.size.y)), UIKit.GOLD)
	b.draw_rect(band, Color(0.01, 0.02, 0.05, 0.72))
	var line := _locked_line(id)
	var lf := get_theme_default_font()
	var lw: float = lf.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var lx: float = band.get_center().x - (lw + 13.0) * 0.5
	var pc := Vector2(lx + 5.0, band.position.y + 9.0)
	var pl: Texture2D = UIKit.ic("ui_padlock")
	if line == "Unlock":
		lx = band.get_center().x - lw * 0.5   # (his shards are in: no padlock, the line in gold)
	elif pl != null:
		b.draw_texture_rect(pl, Rect2(pc - Vector2(5.5, 5.5), Vector2(11, 11)), false, Color(1, 1, 1, 0.85))
		lx += 13.0
	else:
		b.draw_arc(pc + Vector2(0, -2), 2.8, PI, TAU, 8, Color.WHITE, 1.4, true)
		b.draw_rect(Rect2(pc + Vector2(-4, -1), Vector2(8, 6)), Color.WHITE)
		lx += 13.0
	b.draw_string(lf, Vector2(lx, band.position.y + 13.0), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UIKit.GOLD if line == "Unlock" else UIKit.TEXT)

# the same head-and-shoulders square as _round_face, laid in a square
func _square_face(ci: CanvasItem, tex: Texture2D, r: Rect2, alpha: float, tint: Color = Color.WHITE) -> void:
	var base: Texture2D = tex
	var reg := Rect2(Vector2.ZERO, tex.get_size())
	if tex is AtlasTexture:
		base = (tex as AtlasTexture).atlas
		reg = (tex as AtlasTexture).region
	var side: float = minf(reg.size.x, reg.size.y)
	var s2: float = side * FACE_ZOOM
	var sq := Rect2(reg.position.x + reg.size.x * 0.5 - s2 * 0.5, reg.position.y + side - s2, s2, s2)
	ci.draw_texture_rect_region(base, r, sq, Color(tint.r, tint.g, tint.b, alpha))

# Luna's portrait when it exists, else his weapon picture as a stand-in
# the portraits kept for the run by what picks them (night round 6): the 12 roster faces loaded their
# pictures inside their draw, again on every visit and every redraw
static var _faces := {}
func _hero_portrait(id: String) -> Texture2D:
	var sk := Skins.portrait_path(id)   # the look he wears (skins.gd), when it has a portrait
	var top_k := 0
	if sk == "":   # an evolved hero shows his tier portrait when Luna has painted it (dev189)
		top_k = 1 if Skins.skin_of(Skins.worn(id)) == "basic" else PilotRig.look_tier(Heroes.tier(hero, id))   # (he chose Basic: no star portrait)
	var key := "%s|%s|%d" % [id, sk, top_k]
	if not _faces.has(key):
		_faces[key] = _hero_portrait_find(id, sk, top_k)
	return _faces[key]

func _hero_portrait_find(id: String, sk: String, top_k: int) -> Texture2D:
	if sk != "":
		return load(sk)
	for k in range(top_k, 1, -1):   # tier 2 portrait from 2 stars, tier 3 from 5 (Rudy)
		var tp := "res://heroes/%s/portrait_t%d.png" % [Heroes.art_id(id), k]   # (a hero without art borrows: Heroes.ART_OF)
		if ResourceLoader.exists(tp):
			return load(tp)
	var p := "res://heroes/%s/portrait.png" % Heroes.art_id(id)
	if ResourceLoader.exists(p):
		return load(p)
	# Rook: head and shoulders cut from his turn frame (no portrait render yet)
	if Heroes.art_id(id) == Heroes.DEFAULT and ResourceLoader.exists("res://pilot_turn/commander_3.png"):
		var tf: Texture2D = load("res://pilot_turn/commander_3.png")
		var at := AtlasTexture.new()
		at.atlas = tf
		var s := tf.get_size()
		at.region = Rect2(s.x * 0.066, 0.0, s.x * 0.868, s.y * 0.95)   # a square with head, shoulders and chest: framed like the other portraits (2026-12-02, Rudy: "too zoomed in on him"; was a wide strip that a round tile filled with his helmet)
		return at
	return _pic(String(Heroes.ROSTER[id].weapon))

# an owned hero goes on duty; a locked one is shown with his price
func _tap_hero(id: String) -> void:
	if _new_heroes.has(id):   # seen: his NEW chip goes
		_new_heroes.erase(id)
		Unlocks.opened({}, "hero", id)
		for fb in _roster_faces + _grid_faces:   # (his face in the column and in the open drawer)
			if is_instance_valid(fb) and String(fb.tooltip_text) == String(Heroes.ROSTER[id].name):
				UIKit.unpin_new(fb)
	if Heroes.owned(hero, id):
		_view_hero(id)   # (R1) a tap only VIEWS him: the Equip button beside him puts him on duty
	else:
		_view_id = id
		gear = GearData.read(_vread())   # (the weapon view goes back to the hero on duty: `_hero_id()` is him while a locked hero is in view)
		_show_locked(id)
		_select(selected_slot)
		# every face draws again (Rudy's phone, 2026-12-04: the white "looking at" edge stayed on each locked hero he
		# tapped, because only the tapped face redrew; only putting a hero on duty redrew the row). One redraw a face.
		_paint_roster()
		_paint_hero()

# A hero you do not own yet, tapped in the roster: the big picture shows HIM (Rudy 2026-11-26: Hollow, Nyx
# and Ember kept showing Rook). The showcase draws whoever PilotRig holds, so it is handed a copy of the
# save with him on duty; nothing is saved. Leaving the page, or picking an owned hero, puts it back.
func _show_locked(id: String) -> void:
	var copy: Dictionary = _read().duplicate(true)
	var h := Heroes.read(copy)
	if not h.owned.has(id):
		h.owned.append(id)
	h.selected = id
	copy["hero"] = Heroes.write(h)
	PilotRig.set_gear(copy)
	_shade_showcase(true)

# a hero you do not own stands there as a dark shape with a thin pale edge (Rudy 2026-11-26: "a darkened
# shadow"), so you see who he is without seeing him; owning him lights him up
func _shade_showcase(on: bool) -> void:
	if _showcase == null or not is_instance_valid(_showcase) or _showcase.view == null:
		return
	_showcase.view.modulate = Color(0.05, 0.075, 0.13) if on else Color.WHITE
	_showcase.queue_redraw()

func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_no_focus_one):
		get_tree().node_added.disconnect(_no_focus_one)
	PilotRig.set_gear(_read())   # the hero on duty again, wherever the showcase was left
	if _bag_grid != null and is_instance_valid(_bag_grid) and not _bag_grid.is_inside_tree():
		_bag_grid.free()   # never in the page's tree, so the page's end did not take it (a grid lost on every visit)
		_bag_grid = null

# EQUIP (R1): the ONE place the Heroes page changes who is on duty (the Equip button beside the hero, a saved kit, the
# "Equip" of a new hero's moment). Free, no dialog. Then the page shows him.
func _equip_hero(id: String) -> void:
	if not Heroes.ROSTER.has(id) or not Heroes.owned(hero, id):
		return
	if id != _duty_id():
		hero.selected = id
		var data := _read()
		data["hero"] = Heroes.write(hero)
		Promotion.etrial_keep(data)   # he chose this hero: a trial's borrowed hero no longer goes back over him
		_write_data(data)
	_view_hero(id)

# (R1) the page is left for a page of its own that comes BACK here (the Star Chart): a hero in view who is not on
# duty is in view again on the return (the link the page already reads on opening: "gear_hero", a view, never an equip)
func _keep_view_for_return() -> void:
	if _view_id != "" and Heroes.ROSTER.has(_view_id) and _view_id != _duty_id():
		get_tree().root.set_meta("gear_hero", _view_id)

func _on_equip_pressed() -> void:
	var id := _view_id
	if not Heroes.ROSTER.has(id) or not Heroes.owned(hero, id) or id == _duty_id():
		return
	Sfx.play("tap")
	_equip_hero(id)
	if _plat:
		_plat.flash()

# VIEW (R1): the page talks about this owned hero (the stage, the card, the Weapon tile and every sheet), and nothing
# is saved: the showcase and the weapon view read a copy of the save with him in the duty seat (_vread).
func _view_hero(id: String) -> void:
	if not Heroes.ROSTER.has(id) or not Heroes.owned(hero, id):
		return
	_view_id = id
	var data := _read()
	gear = GearData.read(_vread(data))   # his own weapons (the Weapon slot is a view of his arsenal)
	PilotRig.set_gear(_vread(data))   # the showcase swaps to him at once
	_shade_showcase(false)
	_select(selected_slot)   # the Weapon tile shows HIS weapon now (Rudy 2026-12-02: it kept Rook's after a switch)
	_paint_roster()
	_paint_hero()
	_paint_suit()
	_col_show_selected()   # (his face in the column in view: a link or the drawer may have put a lower hero on duty)

# name + grade + element, passive and level, LEVEL UP, tier + EVOLVE; or the price + Unlock
func _paint_hero() -> void:
	if _view_id == "" or not Heroes.ROSTER.has(_view_id):
		_view_id = _hero_id()
	var id := _view_id
	var data := _read()
	var h: Dictionary = Heroes.ROSTER[id]
	var el: String = h.element
	var col := Heroes.element_color(el)
	var own := Heroes.owned(hero, id)
	var hstar := Heroes.tier(hero, id)   # the stars he earned (Gates); the grade stays a word
	var p_txt: String = Heroes.passive_text(id, hstar) if Heroes.passive_text(id, hstar) != "" else String(h.passive)   # the passive at HIS step (a grade 2-4 hero arrives on his grade's step: the ROSTER line is step 1; night round 5)
	_hero_name.text = "%s  %s  ·  %s %s" % [h.name, (Gates.text(hstar) + (" red" if Gates.is_red(hstar) else "")) if own else "", Heroes.rarity_name(id), Heroes.element_name(el)]
	_hero_name.add_theme_color_override("font_color", col)
	_level_btn.visible = own
	_def_btn.visible = false
	_evolve_btn.visible = own
	_stars_l.visible = own
	_spare_btn.visible = false   # (shown by the clean page at red 5 with ten spare shards)
	_unlock_btn.visible = not own
	_recruit_btn.set_meta("hero", id)
	_recruit_btn.visible = not own and not Heroes.gift_locked(data, id) and not Heroes.can_afford(data, id)   # (beacons are where his shards come from; the gift hero comes free with the first boss)
	_crystal_btn.visible = false   # (heroes unlock by shards only since build step 4: no crystal price)
	if own:
		var lv := Heroes.level(hero, id)
		var t := Heroes.tier(hero, id)
		var dl := Heroes.def_level(hero, id)
		var next_lv := ((lv / Heroes.MILESTONE_EVERY) + 1) * Heroes.MILESTONE_EVERY
		var ms := Heroes.milestone_at(next_lv, id)
		var next_ms := ("next Lv.%d: %s" % [next_lv, ms.text]) if not ms.is_empty() else ""
		var gm: float = 1.0 + Heroes.edge(id, Heroes.tier(hero, id))   # his rarity edge
		var atk := roundi(((gm * (1.0 + float(Heroes.PER_LEVEL.atk) * (lv - 1)) * Gates.power_mult(t)) - 1.0) * 100.0)
		var st := Heroes.stats(_vread(data)) if id == _hero_id() else {}
		var hp_txt := ("HP %d  ·  DEF %d%%" % [roundi(float(st.get("hp", 0.0))), roundi(float(st.get("def", 0.0)) * 100.0)]) if not st.is_empty() else ""
		# short (Rudy, dev186): one line of numbers, one line for the next perk
		_hero_line.text = "Lv.%d  ·  ATK +%d%%  ·  %s\n%s" % [lv, atk, hp_txt, next_ms]
		var cost := Heroes.level_price(hero, id)
		var hcap := Heroes.level_cap(hero, id)   # capped by his star (Gates)
		_level_btn.disabled = not Heroes.can_level(data, hero, id)
		_level_btn.text = "MAX" if lv >= Heroes.MAX_LEVEL else (("Lv.%d cap\nnext star" % hcap) if lv >= hcap else "Level up\n%d coins" % cost)
		var dcost := Heroes.def_cost(dl)
		_def_btn.disabled = dl >= Heroes.MAX_DEF_LEVEL or coins < dcost
		_def_btn.text = "DEF max" if dl >= Heroes.MAX_DEF_LEVEL else "DEF up\n%d coins" % dcost
		# the next star (Gates, DESIGN-stars.md): shards first behind their icon, then the materials
		# and coins it asks for, then what he is now; the button says the one thing in the way
		var need := Heroes.next_tier_cost(hero, id)
		var have := Heroes.shards(hero, id)
		var sn := Heroes.star_need(hero, id)
		_stars_l.text = "%s  ·  %s  ·  %s" % [("%d / %d shards + %s" % [have, need, Gates.need_text({"mats": sn.mats, "coins": sn.coins})]) if t < Gates.MAX_STAR else "max stars", Gates.long_text(t), p_txt]
		var why := Heroes.why_not_evolve(hero, id, data)
		_evolve_btn.disabled = why != ""
		_evolve_btn.text = "Evolve" if why == "" else (why.replace(" first", "\nfirst") if (why.begins_with("Lv.") or why.begins_with("Pilot")) else ("Max" if why == "Max stars" else "Evolve"))
	else:
		var gate_txt := "" if Heroes.gate_open(data, id) else ("\nBeat the first boss (stage %d): he joins you for free" % Heroes.gate(id))   # the reward for the first boss (Heroes.boss_gift)
		var price_txt := "" if Heroes.gift_locked(data, id) or UIKit.CLEAN else "\n%d / %d shards" % [Heroes.shards(hero, id), Heroes.unlock_shards(id)]   # (clean: the shard bar says it)
		_hero_line.text = "%s\n%s%s%s" % [h.blurb, p_txt, price_txt, gate_txt]   # who he is first (a line of flavour), then his passive; his shards unlock him (Heroes.UNLOCK_SHARDS)
		_unlock_btn.text = "Beat the first boss" if Heroes.gift_locked(data, id) else "Unlock"
		_unlock_btn.disabled = not Heroes.can_afford(data, id)
	if UIKit.CLEAN:
		_paint_hero_clean(id, own)
	_power_label.text = "POWER %d" % Heroes.power(_vread())
	if _talent_btn:
		UIKit.dot(_talent_btn, Talents.ready_dot(_read()))   # a star can be charted now, once the Star Chart is open (first-hour fixes (h))
	_paint_wallet()
	# the platform's buildings light up with the duty hero's tier, in his element colour
	if _plat:   # (the hero IN VIEW: a locked hero's platform is his element's colour, never the hero on duty's)
		var dt := Heroes.tier(hero, id) if own else 1
		_plat.glow = clampf((dt - 1) / 4.0, 0.0, 1.0)   # brighter with every star (Gates)
		var sl := stand_light(Heroes.element_of(id), _plat.glow)   # (review: fitted at one star and at five, sliding between)
		_plat.glow_col = sl[0]
		_plat.light_k = sl[1]

# (marks2) ONE LOUDNESS FOR ALL SIX ELEMENTS under the hero: only the hue is the element's own. The six palette colours
# are not equally loud as light on the dark stage (measured: Fire's pale yellow added the most lightness and the least
# colour, so it read grey and faint; Void and Dark added the most colour). Each element's light keeps its HUE and
# takes a saturation and a strength found by measurement, so that all six add the same lightness and the same amount
# of colour to the bare stage (tools/dev/marks2_shots.gd, M2_MODE=glow measures, M2_MODE=glowfit finds the numbers;
# REVIEW-marks2.md has the table). [saturation, strength] at ONE star, then [saturation, strength] at FIVE stars; an
# element not listed keeps its palette colour.
# (review) The light grows with a hero's stars (HeroStand.glow), and the six colours do not grow alike: with the
# one-star numbers alone the six drifted apart again at five stars (colour 1.27 x, Electric the loudest, Fire the
# faintest: the very thing the team saw on a four-star Ember). So each element has a second pair fitted at five stars
# (M2_GLOW=1 M2_MODE=glowfit) and the light slides between the two with the stars.
const STAND_LIGHT := {
	# (review: the first pair was fitted on six test heroes who arrive with one to four stars, so it was a fit at mixed
	# star counts; both pairs are now fitted with the star count held, M2_GLOW=0 and M2_GLOW=1)
	# (follow3, 9 Dec; ChatGPT and Luna on the captures: "equal loudness, but each element's own HUE") The fit above
	# bent the saturations to match, and the colours lost themselves: Dark went rose, Void lavender, Ice a twin of
	# Laser. Now the COLOUR is chosen, not fitted, and only the STRENGTH is found by measurement (M2_MODE=glowfit1: all
	# six add the same dE, lightness and colour together, to the bare stage, at one star and at five):
	#   Dark, Void, Electric: the palette colour as it is (saturation -1 = the palette's own);
	#   Laser: a deep saturated cyan (0.88; the palette's is 0.8); Ice: clearly PALER, an icy near-white blue (0.2; the
	#   palette's is 0.4), so lightness, not hue, tells Ice from Laser; Fire: the clear amber the fit had found.
	# Measured after: both together 1.01 x at one star and at five; lightness alone 1.09 x; colour alone about 2 x, which
	# is the point (Ice is pale, Void and Dark are deep).
	"ion": [0.88, 0.995, 0.88, 0.998], "scavenger": [-1.0, 0.981, -1.0, 0.944], "frost": [0.2, 0.784, 0.2, 0.8],
	"void": [-1.0, 1.153, -1.0, 1.166], "nightmare": [-1.0, 1.572, -1.0, 1.629], "solar": [0.921, 1.098, 0.87, 1.038],
}
static func stand_light(el: String, stars_k: float = 0.0) -> Array:   # stars_k = HeroStand.glow: 0 at one star, 1 at five
	var c: Color = Heroes.element_color(el)
	if not STAND_LIGHT.has(el):
		return [c, 1.0]
	var v: Array = STAND_LIGHT[el]
	var g: float = clampf(stars_k, 0.0, 1.0)
	var s0: float = float(v[0]) if float(v[0]) >= 0.0 else c.s   # (follow3: under 0 = the palette colour's own saturation)
	var s1: float = float(v[2]) if float(v[2]) >= 0.0 else c.s
	return [Color.from_hsv(c.h, lerpf(s0, s1, g), 1.0), lerpf(float(v[1]), float(v[3]), g)]

# THE CLEAN PAGE (SETTLED-2026-12-07.md, HEROES PAGE). On the stage: his name, the element chip and his stars just
# above him. The card: "Lv.N" and the bar with its milestone ticks, ATTACK / HEALTH / DEFENCE, one "Next:" line, one
# gold LEVEL UP with its price; his rarity is the card's border colour. A hero you do not own: one line, his shard
# count, Recruit / Unlock, and no side rail (nothing on the page talks about the hero on duty instead).
func _paint_hero_clean(id: String, own: bool) -> void:
	var h: Dictionary = Heroes.ROSTER[id]
	var el: String = h.element
	_card_rarity(id)
	_hero_name.text = String(h.name)
	_hero_name.add_theme_color_override("font_color", UIKit.TEXT)
	for box in [_hero_tags, _hero_bar, _lv_row, _needs_row]:
		for c in box.get_children():
			box.remove_child(c)   # out at once, so the old and the new chips never share the row for a frame
			c.queue_free()
	for sq in [_abl_btn, _wing_btn, _kit_btn]:   # the side squares draw from the hero in view
		if is_instance_valid(sq):
			sq.queue_redraw()
	if _looks_btn != null and is_instance_valid(_looks_btn):
		_looks_btn.visible = own   # (his looks: only a hero you have)
		_looks_new_chip()
		_looks_btn.queue_redraw()
	_place_rail()   # (a hero you do not own: no rail)
	if _kit_btn != null and is_instance_valid(_kit_btn):   # his Hero Chips live in the Loadout: its dot when a chip could go in an open slot
		UIKit.dot(_kit_btn, own and HeroChips.can_fill(_read(), id))
	if _aura != null and is_instance_valid(_aura):
		_aura.set_hero(el, own)
	_cards_new_chip()   # a card opened in his book (NEW until tapped)
	call_deferred("_hold_hero_panel")
	# his element, by name, as a button: the Elements explainer (2026-12-02, Rudy: "There was no introduction to
	# elements"; ElementsChart "All elements": where he hits harder, his essence, where it drops)
	var ei := Button.new()
	ei.name = "HeroElement"
	ei.set_meta("el", el)   # (the guide shows HIS element's picture: Hints.tour "pic")
	ei.focus_mode = Control.FOCUS_NONE
	TouchPad.pad(ei)   # (touch area 50 tall: REVIEW-fuelcap.md)
	var eh := UIKit.iconed(UIKit.element_icon(el), Heroes.element_name(el), 12, UIKit.TEXT, 20.0)
	eh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in eh.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	eh.set_anchors_preset(Control.PRESET_FULL_RECT)
	eh.alignment = BoxContainer.ALIGNMENT_CENTER
	eh.offset_top = 7.0   # (inside the 30 px pill of the 44 px tap area)
	eh.offset_bottom = -7.0
	ei.add_child(eh)
	ei.custom_minimum_size = Vector2(eh.get_combined_minimum_size().x + 18.0, 30)
	ei.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ecol := Heroes.element_color(el)
	var esb := UIKit.pill(Color(ecol, 0.16), 15, Vector2(8, 2))
	esb.border_color = Color(ecol, 0.6)
	esb.set_border_width_all(1)
	for st in ["normal", "hover", "pressed"]:
		ei.add_theme_stylebox_override(st, esb)
	ei.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		ei.add_theme_color_override(cn, UIKit.TEXT)
	ei.pressed.connect(func():   # his element, simply: what it beats, what beats it (Rudy 2026-12-03: the full list was too much)
		var sv := _read()
		ElementsChart.show_one(self, el, int(sv.get("selected_stage", sv.get("stage_unlocked", 1)))))
	UIKit.tap_tall(ei, 44.0, 30.0)   # his element chip: a 44 px finger area, drawn 30 as before (size check 2026-12-03)
	UIKit.press_fx(ei)
	_hero_tags.add_child(ei)
	# his stars (gold, then red; a locked hero shows the star he arrives at) beside the chip; his rarity is the card's
	# border colour now (no "Rare hero" chip), the quest ladder lives in Quests > Career (a gold mark on his face)
	var hs := Heroes.tier(hero, id)
	var stl := UIKit.label(Gates.step_name(hs), 18, Gates.step_color(hs))
	stl.name = "HeroStars"
	stl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_tags.add_child(stl)
	if own:   # (R1) EQUIP beside his name, or the "On duty" mark when he is the one who fights
		_hero_tags.add_child(_duty_ctl(id))
	if Heroes.art_pending(id):   # a picture of his is borrowed until Luna paints him: say so
		_hero_tags.add_child(UIKit.chip("ART COMING", UIKit.SOFT))
	for tc in _hero_tags.get_children():   # (the row is 44 tall for the element chip's finger area: the chips keep their own height)
		if tc is Control:
			(tc as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
			(tc as Control).mouse_filter = Control.MOUSE_FILTER_STOP if tc is BaseButton else Control.MOUSE_FILTER_IGNORE
	_hero_line.visible = not own   # a locked hero: one line, then his shard count
	_evolve_btn.visible = false   # ASCEND lives in the LEVEL UP sheet
	_hero_chips.visible = own
	_lv_row.visible = own
	_gives_row.visible = own
	_ms_l.visible = own
	_needs_row.visible = false
	_hero_bar.visible = false
	_how_l.visible = not own
	_src_l.visible = false
	if not own:
		# (R7) HOW TO GET HIM leads: the first boss brings Sparks; anyone else is unlocked with his shards (the bar),
		# and the line under it names where those shards really come from. Who he is (the flavour) comes second.
		var lsv := _read()
		var need_n := Heroes.unlock_shards(id)
		var gift := Heroes.gift_locked(lsv, id)
		var can := Heroes.can_afford(lsv, id)
		_how_l.text = ("Beat the first boss (stage %d): he joins you free" % Heroes.gate(id)) if gift else (("His %d shards are in" % need_n) if can else "Collect %d shards to unlock him" % need_n)
		_how_l.add_theme_color_override("font_color", UIKit.GOLD if can else UIKit.TEXT)
		_src_l.visible = not gift and not can
		_src_l.text = _shard_source_text(lsv, id)
		_hero_line.text = String(h.get("blurb", ""))
		_hero_line.add_theme_color_override("font_color", UIKit.SOFT)
		_hero_line.add_theme_font_size_override("font_size", 13)
		_unlock_btn.visible = can   # (one button: the Recruit Beacon while his shards are short, Unlock once they are in)
		_shard_bar(id)
		return
	var data := _read()
	var lv := Heroes.level(hero, id)
	var t := Heroes.tier(hero, id)
	var cap := Heroes.level_cap(hero, id)
	# "Lv.N", the bar with its milestone ticks, the cap
	_lv_row.add_child(UIKit.title("Lv.%d" % lv, 20, UIKit.TEXT))
	var bar := UIStates.LevelBar.new()   # (the shared kit's level bar: the same ticks in the state language on every card)
	bar.name = "LevelBar"
	bar.custom_minimum_size = Vector2(0, 22)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.cap = maxi(cap, 1)
	bar.lv = lv
	bar.every = Heroes.MILESTONE_EVERY
	_lv_row.add_child(bar)
	# the bar glides: from where it stood for this hero (a level-up answers), or from 0 on arrival (motion pass)
	var was: float = float(_lv_was.get(id, 0.0))
	_lv_was[id] = float(lv)
	bar.glide(was, float(mini(lv, maxi(cap, 1))))
	# (the right number is where the bar ends: never below his level. An old save brought over before stars can hold a
	# level above his star's cap; "Lv.16 [full] 10" read as a bug: overnight UI review 2026-12-05)
	_lv_row.add_child(UIKit.title(str(maxi(cap, lv)), 14, UIKit.SOFT))
	# ATTACK, HEALTH, DEFENCE: the numbers the LEVEL UP sheet shows; after a level-up on the page they count up
	_paint_tiles(id, _count_next)
	var maxed := lv >= Heroes.MAX_LEVEL and t >= Gates.MAX_STAR
	# (R5) THIS LEVEL GIVES (green; quiet at the cap) apart from THE NEXT MILESTONE (gold)
	_next_l.text = _next_text(id)
	_next_l.add_theme_color_override("font_color", UIKit.SOFT if lv >= cap else GOOD)
	_ms_l.text = _milestone_text(id)
	# the hero parts this level asks for (from Lv.5): its picture and have / need beside the line; a tap says where to
	# get more (sources.gd), on a 50 px finger area
	if lv < cap:
		var pn := Heroes.level_parts(lv)
		var have := Parts.read(data)
		for k in pn:
			var kk := String(k)
			var pc := _need_chip(Materials.icon(kk), "%d/%d" % [int(have.get(kk, 0)), int(pn[k])], int(have.get(kk, 0)) >= int(pn[k]) or DevTools.on)
			pc.name = "PartChip_%s" % kk
			pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_needs_row.add_child(pc)
			Sources.tap(pc, kk)   # a tap: where to find it (sources.gd)
			TouchPad.pad(pc)
			if _short_screen():   # (a 480 x 800 phone: the stat tiles sit 7 px over the chip, so its finger area leans down, into the free row under it: 50 tall there too)
				pc.set_meta("pad_shift", Vector2(0, 3))
		_needs_row.visible = not pn.is_empty()
	# ONE GOLD LEVEL UP with the coin price: a press levels him at once, a hold keeps going (_page_lvl_down); at his
	# level cap it reads ASCEND (the LEVEL UP sheet), with a red dot when everything for the next rarity is in hand
	var can_ascend: bool = lv >= cap and Heroes.why_not_evolve(hero, id, data) == ""
	_level_btn.icon = null
	_level_btn.disabled = false
	_level_btn.text = "MAX" if maxed else ("ASCEND" if lv >= cap else "")
	if _level_box != null:   # below his cap: LEVEL UP with its price, the same price the sheet asks
		_level_box.visible = not maxed and lv < cap
		_level_cost.text = UIKit.num(0 if DevTools.on else Heroes.level_price(hero, id))
		_level_box.modulate.a = 0.85 if not Heroes.can_level(data, hero, id) else 1.0   # short of coins or hero parts: a touch paler, as on the sheet
		_level_cost.add_theme_color_override("font_color", UIKit.GOLD_INK if DevTools.on or int(data.get("coins", 0)) >= Heroes.level_price(hero, id) else Color(0.55, 0.08, 0.04))   # short of coins: the number turns red
	_tag(_level_btn, "CatchUp", "Catch-up", TAG_CATCHUP, _level_box != null and _level_box.visible and Heroes.owned(hero, id) and Heroes.catch_up(hero, id))   # his levels at the catch-up price (LONGEVITY-MAP.md 4b)
	if _level_btn.text == "" and (_level_box == null or not _level_box.visible):
		_level_btn.text = "LEVEL UP"
	# HAVE -> GET on the button (the grammar addendum, the shared kit's action): his Attack now and after this level
	var ag_have := ""
	var ag_gets := ""
	if _level_box != null and _level_box.visible:
		var a0 := roundi((float(_hero_preview(id, 0, 0).damage) - 1.0) * 100.0)
		var a1 := roundi((float(_hero_preview(id, 1, 0).damage) - 1.0) * 100.0)
		if a1 != a0:
			ag_have = "ATK +%d%%" % a0
			ag_gets = "+%d%%" % a1
	UIStates.action_gets(_level_btn, ag_have, ag_gets)
	UIKit.sheen_show(_level_btn, lv < cap)   # (R6) ASCEND and MAX stand still: no sweep of light while they wait
	UIKit.dot(_level_btn, can_ascend)
	_spare_btn.visible = false   # (the old turn-in button: spare shards are no longer turned in by hand)
	# (fresh review, 11 Dec) SHORT OF IT: the same look as the Base page's LEVEL UP in that state (dark, pale words, the
	# price red), not a full gold button with a dark-red number on gold. The button still answers: a press opens the
	# LEVEL UP sheet, which says what is missing and where to get it (unchanged).
	var short_look: bool = _level_box != null and _level_box.visible and not DevTools.on and not Heroes.can_level(data, hero, id)
	_level_short_look(short_look)
	if short_look:
		UIKit.sheen_show(_level_btn, false)
		_level_box.modulate.a = 1.0   # (the dark plate already says "not yet")
		if int(data.get("coins", 0)) < Heroes.level_price(hero, id):
			_level_cost.add_theme_color_override("font_color", TabKit.PG_SHORT)
	elif _level_cost != null and is_instance_valid(_level_cost):
		_level_cost.add_theme_color_override("font_color", UIKit.GOLD_INK)   # (after _ink: it may have handed back an old red)

# the hero's LEVEL UP dressed as a dark (short) button or given its gold back; it is never disabled (see above)
func _level_short_look(on: bool) -> void:
	if _level_btn == null or not is_instance_valid(_level_btn):
		return
	if not _level_btn.has_meta("gold_sb"):
		_level_btn.set_meta("gold_sb", _level_btn.get_theme_stylebox("normal"))
	var sb: StyleBox = _level_btn.get_theme_stylebox("disabled") if on else (_level_btn.get_meta("gold_sb") as StyleBox)
	for st in ["normal", "hover", "pressed"]:
		_level_btn.add_theme_stylebox_override(st, sb)
	_level_btn.set_meta("short_look", on)
	UIKit._ink(_level_btn, on)   # (the kit's own pale ink for a dark button; the coin gets its colours back)
	var gc := _level_btn.get_node_or_null("GoldCorners") as CanvasItem
	if gc != null:
		gc.visible = not on

# (R7) WHERE A LOCKED HERO'S SHARDS REALLY COME FROM, in one line, read from the game's own rules (beacons.gd): the
# Recruit Beacon deals them by chance (his real chance in one open, as the platform shows it), its Marks shop sells
# them for sure. Nothing here promises the hero.
func _shard_source_text(sv: Dictionary, id: String) -> String:
	var bits: Array = []
	if not Unlocks.open(sv, "beacon"):
		bits.append("the Recruit Beacon (opens at stage %d)" % Unlocks.stage_of("beacon"))
	else:
		var ch: float = Beacons.chance(sv, id)
		bits.append(("the Recruit Beacon, by chance (%.1f%% an open)" % ch) if ch > 0.0 else "the Recruit Beacon, by chance")
	if Beacons.shop_heroes(sv).has(id):
		bits.append("its Marks shop, your pick (%d for %d Marks)" % [Beacons.MARK_LOT, Beacons.lot_price(id)])
	return "Shards come from " + " or ".join(bits)

# EQUIP / ON DUTY (R1), beside his element chip and stars. A hero in view who is not on duty: a quiet outline pill
# "Equip" (a secondary action: dark, never gold; free, no dialog; a 50 px finger area round a 30 px pill). The hero on
# duty: the gold tick of his face (UIStates.equip_mark) and "On duty", not a button.
func _duty_ctl(id: String) -> Control:
	if id == _duty_id():
		var row := HBoxContainer.new()
		row.name = "OnDuty"
		row.add_theme_constant_override("separation", 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tick := Control.new()
		tick.custom_minimum_size = Vector2(18, 18)
		tick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.draw.connect(func(): UIStates.equip_mark(tick, tick.size * 0.5, 8.0))
		row.add_child(tick)
		var ol := UIKit.label("On duty", 12, UIKit.TEXT)
		ol.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ol)
		return row
	var b := Button.new()
	b.name = "EquipHero"
	b.text = "Equip"
	b.focus_mode = Control.FOCUS_NONE
	TouchPad.pad(b)
	b.add_theme_font_size_override("font_size", 13)
	b.custom_minimum_size = Vector2(72, 30)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := UIKit.pill(UIKit.T_RAISED, 15, Vector2(14, 2))
	sb.border_color = UIStates.OPEN_EDGE
	sb.set_border_width_all(1)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, UIKit.TEXT)
	b.pressed.connect(_on_equip_pressed)
	UIKit.tap_tall(b, 44.0, 30.0)
	UIKit.press_fx(b)
	return b

# THE SHARD BAR (HERO-PROGRESSION-PLAN.md section 7, build step 4): a hero you do not own, in the level bar's place:
# his shard picture, a bar in gold, "32 / 75". Not for the hero the first boss gives (his line says so).
func _shard_bar(id: String) -> void:
	if Heroes.gift_locked(_read(), id):
		return
	_hero_bar.visible = true
	var sp := TextureRect.new()
	sp.texture = UIKit.ic("mat_shard", "ic_shard")
	sp.custom_minimum_size = Vector2(22, 22)
	sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_bar.add_child(sp)
	var bar := ProgressBar.new()
	bar.name = "ShardBar"
	bar.max_value = Heroes.unlock_shards(id)
	bar.value = mini(Heroes.shards(hero, id), Heroes.unlock_shards(id))
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 4, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.GOLD, 4, Vector2.ZERO))
	_hero_bar.add_child(bar)
	_hero_bar.add_child(UIKit.title("%d / %d" % [Heroes.shards(hero, id), Heroes.unlock_shards(id)], 14, UIKit.GOLD if Heroes.can_afford(_read(), id) else UIKit.TEXT))

# The hero panel never gets shorter (Rudy 2026-11-26: the page "refreshes"): a locked hero's panel is a
# few lines shorter than an owned one's, so tapping along the roster made the roster itself jump up and
# down under the finger. The panel keeps the tallest height it has had on this visit.
func _hold_hero_panel() -> void:
	if not is_instance_valid(_hero_panel) or not _hero_panel.is_visible_in_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(_hero_panel):
		_hero_panel.custom_minimum_size.y = maxf(_hero_panel.custom_minimum_size.y, _hero_panel.size.y)

# A RAIL BUTTON on the hero page (SETTLED-2026-12-07.md: one style for all six): a lit square with a picture, its
# name under it, all the same size in the one compact rail on the right (HEROES PAGE, CHANGE: up to RAIL_SQ, smaller
# when a short stage holds seven). The pictures are drawn for a 56 px square and scaled to the square on show.
func _side_square(text: String, kind: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(RAIL_W, RAIL_H)
	b.size = Vector2(RAIL_W, RAIL_H)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var r := _rail_box(b, text)
		var c := r.get_center()
		var k: float = r.size.x / 56.0
		b.draw_set_transform(c * (1.0 - k), 0.0, Vector2(k, k))   # (every shape below about the square's centre, at its size)
		var art := _rail_art(kind)   # Luna's rail icon when she has painted it (icons/rail_<kind>.png), else the code shape
		if art != null and kind != "ability" and kind != "wing":
			b.draw_texture_rect(art, Rect2(c - Vector2(20, 20), Vector2(40, 40)), false)
		else:
			match kind:
				"talents":
					var pts := PackedVector2Array()
					for i in 10:
						var a := -PI / 2.0 + i * PI / 5.0
						pts.append(c + Vector2(cos(a), sin(a)) * (15.0 if i % 2 == 0 else 6.5))
					b.draw_colored_polygon(pts, UIKit.GOLD)
				"stats":
					for i in 4:
						var hgt: float = [10.0, 18.0, 13.0, 22.0][i]
						var x: float = c.x - 13.0 + i * 8.7
						b.draw_line(Vector2(x, c.y + 11.0), Vector2(x, c.y + 11.0 - hgt), UIKit.CYAN, 4.0, true)
				"wing":
					var wid := Heroes.wing(hero)
					if wid != "":
						b.draw_texture_rect(_hero_portrait(wid), Rect2(c - Vector2(20, 20), Vector2(40, 40)), false)
						b.draw_arc(c, 23.0, 0.0, TAU, 32, Heroes.element_color(Heroes.element_of(wid)), 2.0, true)
					else:
						b.draw_line(c + Vector2(-9, 0), c + Vector2(9, 0), UIKit.SOFT, 3.0, true)
						b.draw_line(c + Vector2(0, -9), c + Vector2(0, 9), UIKit.SOFT, 3.0, true)
				"ability":   # his element's picture (no count on the rail: the sheet says what an upgrade costs)
					b.draw_texture_rect(UIKit.element_icon(Heroes.element_of(_view_id)), Rect2(c - Vector2(17, 17), Vector2(34, 34)), false)
				"cards":   # two cards fanned: orange behind, gold-pink in front
					for j in 2:
						b.draw_set_transform(c + Vector2(-5.0 + j * 9.0, 1.0 - j * 1.0) * k, -0.22 + j * 0.36, Vector2(k, k))
						var cr := Rect2(-9, -13, 18, 26)
						b.draw_style_box(UIKit.box((Cards.TYPE_COLOR.off if j == 0 else Cards.COLOR.fusion).darkened(0.25), Color(1, 1, 1, 0.85), 4.0, 1), cr)
				"loadout":   # his Hero Chips: a shield in the colour of his first chip, the kit number in it once kits are open
					var d := _read()
					var row: Array = HeroChips.fitted(d, _view_id)
					var first := ""
					for cid in row:
						if String(cid) != "":
							first = String(cid)
							break
					var pts := HeroChips.shield(c + Vector2(0, -1), 16.0)
					var ring := PackedVector2Array(pts)
					ring.append(pts[0])
					var sc: Color = HeroChips.color(first) if first != "" else UIKit.CYAN
					b.draw_colored_polygon(pts, Color(sc, 0.35))
					b.draw_polyline(ring, sc.lerp(Color.WHITE, 0.3), 2.0, true)
					if Unlocks.open(d, "loadouts"):
						var act_kit := Loadouts.active(d)
						b.draw_string(UIKit.title_font(), Vector2(c.x - 28.0, c.y + 6.0), str(act_kit + 1) if act_kit >= 0 else "-", HORIZONTAL_ALIGNMENT_CENTER, 56.0, 16, UIKit.TEXT)
		b.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if kind == "loadout":   # "2/5" while one of his open chip slots is empty
			var d2 := _read()
			var n := HeroChips.slots(d2, _view_id)
			var got := 0
			for cid in HeroChips.fitted(d2, _view_id):
				if String(cid) != "":
					got += 1
			if Heroes.owned(hero, _view_id) and got < n:
				var tx := "%d/%d" % [got, n]
				var tf := UIKit.title_font()
				var tw: float = tf.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				var pr := Rect2(r.end.x - tw - 7.0, r.position.y + 1.0, tw + 10.0, 15.0)   # (inside the square's top corner: 4 px higher it sat on the "Weapon" label of the button above, heroes1 review)
				b.draw_style_box(UIKit.pill(UIKit.CYAN, 7, Vector2.ZERO), pr)
				b.draw_string(tf, Vector2(pr.position.x + 5.0, pr.position.y + 11.5), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UIKit.INK))
	UIKit.press_fx(b)
	return b

# ================================================================ THE HERO PAGE, 7 DEC (SETTLED-2026-12-07.md)
const STAGE_SHARE := 0.45     # the stage's share of the screen's height
const STAND_W := 340.0        # Luna's platform, drawn wider for the bigger hero
const HERO_VIEW_H := 252.0    # the showcase figure box: his pose stands about 290 px tall (POSE_SHARE etc.)
const HERO_FIG_H := 290.0
# (HEROES PAGE, CHANGE: the left column of his heroes, the hero in the middle, ONE compact rail on the right)
const COL_W := 76.0           # the left column of the heroes you own
const COL_FACE := 58.0        # one face in it (Luna's rarity frame)
const COL_SLOT := 80.0        # a face row at best (the column fits whole faces: _col_slot)
const ALL_H := 54.0           # "All heroes" at the column's foot
const COL_MORE_H := 12.0      # the strip between the list and All heroes: a small chevron while more faces wait below
const RAIL_W := 60.0          # the right rail: one button = a lit square and its name under it
const RAIL_H := 60.0          # one button's height at most (a 40 px square, its name, air)
const RAIL_SQ := 40.0         # the square at most (smaller on a short stage that holds seven)
const RAIL_GAP := 20.0        # the visible gap between COMBAT and PROGRESSION
const HANGER_PX := 44.0
const GRID_COLS := 4
const GRID_GAP := 10
var _stage: Control = null
var _aura = null                 # HeroAura: his element's idle effect and the level-up burst
var _stats_sq: Button = null
var _rail_div: Control = null    # the hairline in the gap between the two groups
var _col_scroll: KineticScroll = null   # the left column (its list of faces)
var _col_list: VBoxContainer = null
var _col_spine: Control = null   # (R8) the hairline the landing strips hang on: fixed, not in the list
var _all_btn: Button = null      # "All heroes" at the column's foot
var _col_more: Control = null    # the chevron: more of his heroes below in the column
var _name_box: VBoxContainer = null
var _lv_row: HBoxContainer = null
var _next_l: Label = null
var _needs_row: HBoxContainer = null
var _gives_row: HBoxContainer = null   # (R5) "this level gives" + the part chip, one row of a fixed height
var _ms_l: Label = null                # (R5) the next milestone, its own line
var _how_l: Label = null               # (R7) a locked hero: how to get him, the card's lead line
var _src_l: Label = null               # (R7) ... and where his shards really come from
const GIVES_H := 34.0
const MS_H := 18.0
var _plv_token := 0              # the page's LEVEL UP hold (as the sheet's _lvl_token)
var _plv_did := false
var _count_next := false         # the next paint counts the stat tiles up (a level-up on the page)
var _burst_ms := 0               # the last energy burst (a hold bursts every ~0.4 s, not every level)
var _wallet_page := 0
var _roster_ids: Array = []      # the heroes the left column shows, in order (the ones you own)
var _flt := {"el": "", "rar": 0, "own": false, "lock": false}   # the All heroes drawer's filters (only while the page is open)
static var _rail_tex := {}

# the stage's height: about 45% of the screen (a tall phone gets a little more, never less than 380)
func _stage_h() -> float:
	var vh: float = get_viewport_rect().size.y if is_inside_tree() else 960.0
	return clampf(roundf(vh * STAGE_SHARE), 380.0, 520.0)

# (review 7 Dec, the device pass) the hero's size against the stage: full size from the 960 screen's 432 px stage up,
# smaller on a shorter stage (a 480 x 800 phone: 380 px, he stands about 255 px), so his weapon never reaches his
# name and element chip above him
# (R2) On a 960 screen and taller he follows the stage UP as well, to HERO_K_MAX (about 335 px tall); a short phone
# (480 x 800) keeps the old rule (never over full size). A wide pose stops growing at POSE_MAX_W (PilotShowcase.max_w),
# so Solstice, Berg and Cinder stay between the faces and the rail.
const STAGE_FULL := 432.0
const HERO_K_MAX := 1.16
const POSE_MAX_W := 300.0   # (marks2: was 320. He stands on x 248 of the 480 screen; the column ends at 92, a viewed bust at 86, the rail starts at
# 414. At 320 the widest poses (Solstice, Berg, Cinder; Ember at 318) began at x 88: 2 from the viewed bust and inside the column.
# At 300 a pose begins at 98 at the least: 12 from the viewed bust, 6 from the column, 16 from the rail, as Inkwell always stood.)
func _k_for(stage_h: float) -> float:
	return minf(stage_h / STAGE_FULL, 1.0 if _short_screen() else HERO_K_MAX)

func _hero_k() -> float:
	return _k_for(_stage_h())

# THE PAGE FITS ITS SCREEN (HEROES PAGE, CHANGE): with the grid gone the Hero tab ends with its card; what the view has
# left under the card goes to the stage (more of the column in view, the hero and his name stand lower, no empty band
# at the foot), never past STAGE_MAX; on a short phone the stage gives way (down to STAGE_FIT_MIN) so the gold LEVEL UP
# is never under the bottom bar. The hero follows the stage up to his full size (as _hero_k). Only while the Hero tab
# is on show (the pager is as tall as the page on show).
const STAGE_MAX := 600.0
const STAGE_FIT_MIN := 360.0   # a short phone (480 x 800 under the bottom bar): the stage gives way so LEVEL UP stays in view
func _short_screen() -> bool:   # (a 480 x 800 phone: the card is drawn a little tighter too)
	return (get_viewport_rect().size.y if is_inside_tree() else 960.0) < 880.0

func _fit_stage() -> void:
	if not UIKit.CLEAN or _stage == null or not is_instance_valid(_stage) or _page_scroll == null or not is_instance_valid(_page_scroll):
		return
	if _pager == null or not is_instance_valid(_pager) or _pager.current_tab() != 0 or _page_scroll.content == null:
		return
	if _page_scroll.size.y < 200.0:
		return
	# (measured from the Hero page itself: the pager takes its new height a beat later than the card changes)
	var top: float = _pager.global_position.y - _page_scroll.global_position.y + _page_scroll.scroll_y
	var spare: float = _page_scroll.size.y - (top + _pilot_box.get_combined_minimum_size().y + 16.0)
	var want: float = clampf(floorf(_stage.custom_minimum_size.y + spare), STAGE_FIT_MIN, STAGE_MAX)
	if absf(want - _stage.custom_minimum_size.y) > 1.0:
		_stage.custom_minimum_size.y = want
		# the hero takes the room he is given, up to his full size (a short phone's stage grew: he grows with it)
		var k: float = _k_for(want)
		if _showcase != null and is_instance_valid(_showcase):
			_showcase.view_h = HERO_VIEW_H * k
			if _showcase.view != null:
				_showcase.view.height = HERO_VIEW_H * k
		if _aura != null and is_instance_valid(_aura):
			_aura.fig_h = HERO_FIG_H * k

# the column's row height: whole faces in view when it rests at the top (no face cut through its Lv tab)
# (R8) never under COL_SLOT: a bust, its strip and its "Lv.N" need 73, and the VIEWED bust (bigger, lifted) needs 80
# or its head would sit on the level of the slot above. So a short screen shows fewer whole heroes, not squeezed ones.
func _col_slot(avail: float) -> float:
	var n: float = maxf(floorf(avail / COL_SLOT), 1.0)
	return clampf(floorf(avail / n), COL_SLOT, 100.0)

# Luna's rail icon (icons/rail_<kind>.png, 128 x 128 on black keyed away) once it exists; null = the code shape
func _rail_art(kind: String) -> Texture2D:
	if not _rail_tex.has(kind):
		var p := "res://icons/rail_%s.png" % kind
		_rail_tex[kind] = load(p) if ResourceLoader.exists(p) else null
	return _rail_tex[kind]

# the rail button's square (the same lit card for all of them) and its name under it; returns the square (RAIL_SQ,
# or smaller when a short stage gives the button less height)
func _rail_box(b: Control, text: String) -> Rect2:
	var sq: float = clampf(b.size.y - 18.0, 30.0, RAIL_SQ)
	var r := Rect2(roundf((b.size.x - sq) * 0.5), 0.0, sq, sq)
	UIStates.draw_rail(b, r)   # the shared kit's rail square (ui_states.gd part 3): dark glass, a lit top edge, no glow
	UIStates.draw_rail_label(b, get_theme_default_font(), sq + 13.0, b.size.x, text)
	return r

# LOOKS: a small hanger in the stage's top corner (cosmetic: it belongs to neither group)
func _hanger_btn() -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(HANGER_PX, HANGER_PX)
	b.size = Vector2(HANGER_PX, HANGER_PX)
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var c := b.size * 0.5
		UIStates.draw_rail_round(b, c, 18.0)   # the rail look, round
		var art := _rail_art("looks")
		if art != null:
			b.draw_texture_rect(art, Rect2(c - Vector2(13, 13), Vector2(26, 26)), false)
			return
		# a coat hanger: the hook, the shoulders, the bar (his look's colour on the bar)
		var sw: Array = _looks_swatches(_view_id) if Heroes.ROSTER.has(_view_id) else [UIKit.CYAN]
		var hc := Color(0.9, 0.94, 1.0)
		b.draw_arc(c + Vector2(0, -7), 3.5, PI * 1.05, PI * 2.6, 12, hc, 1.8, true)
		b.draw_line(c + Vector2(0, -3.5), c + Vector2(-11, 5), hc, 1.8, true)
		b.draw_line(c + Vector2(0, -3.5), c + Vector2(11, 5), hc, 1.8, true)
		b.draw_line(c + Vector2(-11, 5), c + Vector2(11, 5), sw[0] as Color, 2.6, true))
	TouchPad.pad(b)   # (the 44 round answers over 50 x 50: REVIEW-fuelcap.md)
	UIKit.press_fx(b)
	return b

# (HEROES PAGE, CHANGE) where everything on the stage stands: the LEFT COLUMN of his heroes down the left edge with
# "All heroes" at its foot; ONE RAIL down the right edge: COMBAT (Weapon, Loadout, Ability, then the Wingmate if he is
# on), a visible gap, PROGRESSION (Talents, Stats, Cards); the Looks hanger in the top-right corner of the middle,
# beside the rail. A short stage that holds seven makes the buttons shorter (never the hero smaller). A hero you do
# not own shows no rail and no hanger (they would talk about the hero on duty); the column stays (the way back).
func _place_rail() -> void:
	if _stage == null or not is_instance_valid(_stage):
		return
	var own := Heroes.ROSTER.has(_view_id) and Heroes.owned(hero, _view_id)
	var w: float = _stage.size.x
	var h: float = maxf(_stage.size.y, _stage.custom_minimum_size.y)
	var sv := _read()
	var groups: Array = [[[_slot_tiles.get("Weapon", null), true], [_kit_btn, true], [_abl_btn, Unlocks.open(sv, "ability")],
		[_wing_btn, not Heroes.wing_choices(hero).is_empty()]], [[_talent_btn, Unlocks.open(sv, "talents")], [_stats_sq, true], [_cards_btn, true]]]   # (the Star Chart from its stage: Unlocks "talents", first-hour fixes (h))
	var n := 0
	for g in groups:
		for e in g:
			var b: Control = e[0]
			if b != null and is_instance_valid(b):
				b.visible = own and bool(e[1])
				if b.visible:
					n += 1
	var step: float = floorf(minf(RAIL_H, (h - RAIL_GAP) / float(maxi(n, 1))))
	var y := 0.0
	for gi in groups.size():
		if gi == 1:
			if _rail_div != null and is_instance_valid(_rail_div):
				_rail_div.visible = own
				_rail_div.position = Vector2(w - RAIL_W, y)
			y += RAIL_GAP
		for e in groups[gi]:
			var b: Control = e[0]
			if b == null or not is_instance_valid(b) or not b.visible:
				continue
			b.size = Vector2(RAIL_W, step)
			b.custom_minimum_size = Vector2(RAIL_W, step)
			b.position = Vector2(w - RAIL_W, y)
			b.queue_redraw()
			y += step
	if _col_scroll != null and is_instance_valid(_col_scroll):
		var colm := _col_scroll.get_parent() as Control
		colm.position = Vector2.ZERO
		colm.size = Vector2(COL_W, h)
		var list_h: float = h - ALL_H - COL_MORE_H
		var slot := _col_slot(list_h - COL_PAD)
		# a few heroes (early on): All heroes comes right under the last face, not at the stage's foot
		list_h = minf(list_h, COL_PAD + slot * _roster_faces.size())
		_col_scroll.position = Vector2.ZERO
		_col_scroll.size = Vector2(COL_W, list_h)
		if _col_spine != null and is_instance_valid(_col_spine):   # the spine runs the list's height and stays put
			_col_spine.position = Vector2.ZERO
			_col_spine.size = Vector2(COL_W, list_h)
			_col_spine.queue_redraw()
		for f in _roster_faces:
			if is_instance_valid(f) and absf((f as Control).custom_minimum_size.y - slot) > 0.5:
				(f as Control).custom_minimum_size.y = slot
		# the end of a column that scrolls: the window's top 2 into the empty foot of the row above (where
		# _col_show_selected stops too), never through its "Lv.N"
		var foot: Control = (_col_list.get_node_or_null("ColFoot") as Control) if _col_list != null and is_instance_valid(_col_list) else null
		if foot != null:
			var rows: float = floorf((list_h - COL_PAD) / slot)
			var scrolls: bool = float(_roster_faces.size()) > rows + 0.5
			foot.custom_minimum_size.y = maxf(COL_PAD + (list_h - COL_PAD - rows * slot) - 2.0, 0.0) if scrolls else 0.0
		if _col_more != null and is_instance_valid(_col_more):
			_col_more.position = Vector2(0.0, list_h)
			_col_more.size = Vector2(COL_W, COL_MORE_H)
			_paint_col_more.call_deferred()
		if _all_btn != null and is_instance_valid(_all_btn):
			_all_btn.position = Vector2(0.0, list_h + COL_MORE_H)
	# his name just above him: on a tall stage it comes down with him (the air goes over it); the Looks hanger keeps the top corner
	var name_y := 2.0
	if _name_box != null and is_instance_valid(_name_box):
		var fig: float = HERO_FIG_H * _k_for(h)
		name_y = clampf(floorf(h - HeroStand.FLOOR_UP - 4.0 - fig - 96.0), 2.0, 200.0)   # (his feet: HeroStand.feet_y)
		_name_box.offset_top = name_y
	if _looks_btn != null and is_instance_valid(_looks_btn):
		_looks_btn.visible = own
		_looks_btn.position = Vector2(w - RAIL_W - HANGER_PX - 3.0, 0.0)   # (the stage's top corner, beside the rail; 3 from it so its touch area is a full 50: REVIEW-fuelcap.md)

# the info card's border is his RARITY's colour (no rarity chip), a faint glow of it on the card
func _card_rarity(id: String) -> void:
	var rc := Heroes.rarity_color(id)
	# (R5) a LIGHTER border: the kit's one thin edge (1 px), his rarity colour mixed into the structural border, and a
	# fainter glow of it on the card (it was a 2 px edge at full colour)
	var sb := UIStates.glass(UIStates.CARD_R, Color(UIStates.EDGE.lerp(rc, 0.6), 0.9))   # the shared kit's info card: the glass, its one edge his rarity
	sb.set_border_width_all(1)
	_hero_panel.add_theme_stylebox_override("panel", sb)
	UIKit.surface(_hero_panel, Color(rc, 0.3))

# one stat tile (ATTACK / HEALTH / DEFENCE): its picture and big number, the word under it; a tap opens Stats
const TILE_NAMES := ["ATTACK", "HEALTH", "DEFENCE"]
const TILE_ICONS := ["st_atk", "st_hp", "st_def"]
func _stat_tile(i: int) -> Button:
	# the shared kit's stat tile (ui_states.gd part 2: the Drone card has the same); a 480 x 800 phone: a little shorter
	var b := UIStates.stat_tile(UIKit.ic(TILE_ICONS[i], "st_atk"), "", TILE_NAMES[i], UIStates.TILE_H_SHORT if _short_screen() else UIStates.TILE_H)
	b.name = "StatTile%d" % i
	var val: Label = b.get_meta("val")
	val.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(_show_stats)
	return b

# the three tiles' numbers: Attack in whole %, Health, Defence in tenths of a % (as _stat_strs shows them); after a
# level-up on the page they count up and the changed tile pulses
func _paint_tiles(id: String, count: bool) -> void:
	var st := _hero_preview(id, 0, 0)
	var nums: Array = [roundi((float(st.damage) - 1.0) * 100.0), roundi(float(st.hp)), roundi(float(st.def) * 1000.0)]
	for i in mini(3, _hero_chips.get_child_count()):
		var b := _hero_chips.get_child(i) as Button
		var l: Label = b.get_meta("val")
		var was := int(b.get_meta("n", -1))
		var same := String(b.get_meta("who", "")) == id
		b.set_meta("n", int(nums[i]))
		b.set_meta("who", id)
		var k := i
		var paint := func(n: int) -> void:
			l.text = ("+%d%%" % n) if k == 0 else (str(n) if k == 1 else "%.1f%%" % (n / 10.0))
		if count and same and was >= 0 and was != int(nums[i]):
			UIKit.count_up(l, was, int(nums[i]), paint)
			UIKit.pulse(b, 1.05)
		else:
			paint.call(int(nums[i]))

# THE ONE "Next:" LINE: what the next level really gives ("+6% Attack · +20 Health at Lv.21"), the perk when the
# next level is a milestone, the next star at the cap
func _next_text(id: String) -> String:
	var lv := Heroes.level(hero, id)
	var t := Heroes.tier(hero, id)
	var cap := Heroes.level_cap(hero, id)
	if lv >= Heroes.MAX_LEVEL and t >= Gates.MAX_STAR:
		return "Fully ascended"
	if lv >= cap:
		return "Lv.%d is his cap at %s" % [cap, Gates.step_name(t)]
	var a := _hero_preview(id, 0, 0)
	var b := _hero_preview(id, 1, 0)
	var parts: Array = []
	var da := roundi((float(b.damage) - 1.0) * 100.0) - roundi((float(a.damage) - 1.0) * 100.0)
	if da > 0:
		parts.append("+%d%% Attack" % da)
	var dh := roundi(float(b.hp)) - roundi(float(a.hp))
	if dh > 0:
		parts.append("+%d Health" % dh)
	var dd := roundi(float(b.def) * 1000.0) - roundi(float(a.def) * 1000.0)
	if dd > 0 and parts.size() < 2:
		parts.append("+%.1f%% Defence" % (dd / 10.0))
	if parts.is_empty():
		var ms := Heroes.milestone_at(lv + 1, id)
		return ("Lv.%d gives %s" % [lv + 1, String(ms.text)]) if not ms.is_empty() else "Lv.%d" % (lv + 1)
	return "Lv.%d gives %s" % [lv + 1, " · ".join(parts)]

# (R5) THE NEXT MILESTONE, its own line: the perk of the next fifth level ("Milestone Lv.20: ..."), or, at the cap,
# what the next star opens ("Next: ascend to ★★★ · cap Lv.30"); nothing once he is fully ascended
func _milestone_text(id: String) -> String:
	var lv := Heroes.level(hero, id)
	var t := Heroes.tier(hero, id)
	var cap := Heroes.level_cap(hero, id)
	if lv >= Heroes.MAX_LEVEL and t >= Gates.MAX_STAR:
		return ""
	if lv >= cap:
		return "Next: ascend to %s  ·  cap Lv.%d" % [Gates.step_name(t + 1), Gates.level_cap("hero", t + 1)]
	var next_lv := ((lv / Heroes.MILESTONE_EVERY) + 1) * Heroes.MILESTONE_EVERY
	var ms := Heroes.milestone_at(next_lv, id)
	if ms.is_empty():
		return ""
	return "Milestone Lv.%d: %s" % [next_lv, String(ms.text)]

# LEVEL UP ON THE PAGE: a tap levels him at once (the gold button's price), a hold repeats faster and faster (the
# LEVEL UP sheet's hold, _lvl_press_down); each level an energy burst on him and the tiles count up.
# (review 7 Dec) The page scrolls (KineticScroll), so nothing is paid when the finger LANDS: a drag that starts on
# the button would have spent coins before it became a scroll. The tap pays on release (_page_lvl_pressed, which a
# scroll cancels: Gesture.cancel_press); the hold starts after 0.4 s only while the button is still held.
func _page_lvl_down() -> void:
	_plv_did = false
	var id := _view_id
	if not Heroes.owned(hero, id) or Heroes.level(hero, id) >= Heroes.level_cap(hero, id) or not Heroes.can_level(_read(), hero, id):
		return   # ASCEND, MAX or a level that is short of something: the release opens the sheet (_page_lvl_pressed)
	_plv_token += 1
	var token := _plv_token
	await get_tree().create_timer(0.4).timeout
	var wait := 0.13
	while token == _plv_token and is_instance_valid(_level_btn) and _level_btn.button_pressed:
		if not _page_lvl_step():
			break
		await get_tree().create_timer(wait).timeout
		wait = maxf(wait * 0.9, 0.045)

func _page_lvl_step() -> bool:
	var id := _view_id
	var before := Heroes.level(hero, id)
	_count_next = true
	var ok := _on_level_up()
	_count_next = false
	if not ok:
		return false
	_plv_did = true
	_level_burst(not Heroes.milestone_at(before + 1, id).is_empty())
	return true

func _page_lvl_pressed() -> void:
	if _plv_did:   # the press that levelled him is not also a sheet (nor an ASCEND on reaching the cap)
		_plv_did = false
		return
	var id := _view_id
	if not Heroes.owned(hero, id):
		return
	if Heroes.level(hero, id) >= Heroes.MAX_LEVEL and Heroes.tier(hero, id) >= Gates.MAX_STAR:
		return
	if Heroes.level(hero, id) < Heroes.level_cap(hero, id) and Heroes.can_level(_read(), hero, id):
		_page_lvl_step()   # a plain tap: one level, paid now
		_plv_did = false
		return
	_level_sheet()   # ASCEND, or what is in the way of this level (coins, hero parts: the sheet shows where to get them)

# THE ENERGY BURST (Rudy's note 3.6): a ring of his element runs out from the platform, sparks rise, he swells a
# little, the platform flares; a milestone level a bigger one. While a hold levels him fast, one burst every 0.4 s.
func _level_burst(big: bool) -> void:
	var now := Time.get_ticks_msec()
	if not big and now - _burst_ms < 400:
		return
	_burst_ms = now
	if _aura != null and is_instance_valid(_aura):
		_aura.burst(big)
	if _showcase != null and is_instance_valid(_showcase) and not Perf.lite():   # (battery saver: the ring only)
		_showcase.pop(1.0 if big else 0.6)

# ---- the grid
func _grid_px() -> float:   # (the All heroes drawer: four a row across the sheet)
	var w: float = _grid_box.size.x if _grid_box != null and is_instance_valid(_grid_box) and _grid_box.size.x > 100.0 else get_viewport_rect().size.x - UIKit.SHEET_PAD * 2.0
	return clampf(floorf((w - GRID_GAP * (GRID_COLS - 1)) / GRID_COLS), 72.0, 100.0)

# the heroes the grid shows: Heroes.list() in its order, less what the filters leave out
func _roster_shown() -> Array:
	var out: Array = []
	for hid in Heroes.list():
		var id := String(hid)
		var own := Heroes.owned(hero, id)
		if String(_flt.el) != "" and Heroes.element_of(id) != String(_flt.el):
			continue
		if int(_flt.rar) > 0 and Heroes.rarity(id) != int(_flt.rar):
			continue
		if bool(_flt.own) and not own:
			continue
		if bool(_flt.lock) and own:
			continue
		out.append(id)
	return out

# a locked face's one line: the stage that brings him, Unlock when his shards are in, else Recruit (the Beacons)
func _locked_line(id: String) -> String:
	var sv := _read()
	if Heroes.gift_locked(sv, id):
		return UIKit.need_stage(Heroes.gate(id))   # (w2_polish 3: the one locked wording; it read "Stage N")
	return "Unlock" if Heroes.can_afford(sv, id) else "Recruit"

func _face_marks(b: Button, id: String, nd: Dictionary) -> void:
	var own := Heroes.owned(hero, id)
	var shelf: bool = b.has_meta("shelf")
	var asc: bool = own and Heroes.ascend_ready(nd, hero, id)
	# WHERE EACH MARK LIVES (R8). In the column's slot (no frame corners any more):
	#   upper right of the bust: NEW (until he is tapped) > the ascend arrow > the Spotlight spark: one at a time;
	#   upper left: the quest mark;   the strip's right end: the equipped tick;   the slot's right edge: the viewed chevron.
	#   (The red "he can join" dot never shows in the column: it holds only heroes you own. It lives on All heroes
	#   under the column, and on his face in the drawer.)
	# In the drawer the marks keep their corners; the arrow is the same quiet one (a gold arrow on a dark disc).
	UIKit.dot(b, not own and Heroes.can_afford(nd, id))   # enough shards: he can join
	UIKit.ascend_badge(b, asc, COL_ARROW if shelf else 16.0, Vector2(0, 0), true)   # READY TO ASCEND (Home tidy 2026-12-05; R8: quiet, still)
	if shelf:
		b.set_meta("asc", asc)
	# THE WEEKLY SPOTLIGHT (LONGEVITY-MAP.md 4c). (R4) a small mark, about half the old tag, in soft gold from the
	# palette (the pink is gone: it was the loudest thing on the column)
	# (drawn by the face itself, _draw_framed_face: the same small pill in the column and in the drawer; a tag node
	# took the sheet's wider text metrics and came out bigger in the drawer)
	var spot: bool = Spotlight.on(nd, id)
	if bool(b.get_meta("spot", false)) != spot:
		b.set_meta("spot", spot)
		b.queue_redraw()
	_quest_mark(b, id, own and HeroQuests.claimable(nd, id))
	if shelf:
		_shelf_layout(b)

# A STEP OF HIS QUEST LADDER IS READY: a small gold mark on his face (nothing when nothing is ready); a tap on it
# opens his ladder in Quests > Career (the Quests chip left the hero card, SETTLED-2026-12-07.md)
func _quest_mark(b: Button, id: String, on: bool) -> void:
	var old := b.get_node_or_null("QuestMark")
	if not on:
		if old != null:
			b.remove_child(old)
			old.queue_free()
		return
	if old != null:
		return
	var q := Button.new()
	q.name = "QuestMark"
	q.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		q.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	# the drawer: its disc over the tile's top-left corner; the column's slot (R8): at the bust's upper left, a
	# little smaller (placed by _shelf_layout). The touch area is 40 x 40 in both.
	var shelf: bool = b.has_meta("shelf")
	q.position = _face_rect(b).position + Vector2(-15, -15)
	q.size = Vector2(40, 40)
	q.draw.connect(func():
		var c := Vector2(17, 17)
		var r: float = 8.0 if shelf else 10.0
		var art := _rail_art("quest_mark")
		if art != null:
			q.draw_texture_rect(art, Rect2(c - Vector2(r + 1.0, r + 1.0), Vector2(r + 1.0, r + 1.0) * 2.0), false)
			return
		q.draw_circle(c + Vector2(0, 1), r + 0.5, Color(0, 0, 0, 0.4), true, -1.0, true)
		q.draw_circle(c, r, UIKit.GOLD, true, -1.0, true)
		q.draw_arc(c, r, 0.0, TAU, 28, Color(1, 1, 1, 0.5), 1.2 if not shelf else 1.0, true)
		q.draw_string(UIKit.title_font(), Vector2(c.x - 10.0, c.y + (5.0 if shelf else 6.0)), "!", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 13 if shelf else 16, UIKit.GOLD_INK))
	q.pressed.connect(func():
		get_tree().root.set_meta("quests_hero", id)
		UIKit.to_tab(self, "NavQuests"))
	b.add_child(q)

# ---- the four filter chips over the grid: Element and Rarity open a small sheet, Owned and Locked are toggles
func _filter_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "HeroFilters"
	row.add_theme_constant_override("separation", 8)
	var el := String(_flt.el)
	var rar := int(_flt.rar)
	row.add_child(_filter_chip(Heroes.element_name(el) if el != "" else "Element", UIKit.element_icon(el) if el != "" else null, el != "",
		Heroes.element_color(el) if el != "" else UIKit.CYAN, func(): _filter_sheet("el"), "FilterElement"))
	row.add_child(_filter_chip(String(Heroes.RARITIES[rar - 1].name) if rar > 0 else "Rarity", null, rar > 0,
		Heroes.RARITIES[rar - 1].color if rar > 0 else UIKit.CYAN, func(): _filter_sheet("rar"), "FilterRarity"))
	row.add_child(_filter_chip("Owned", null, bool(_flt.own), UIKit.CYAN, func(): _set_filter("own", not bool(_flt.own)), "FilterOwned"))
	row.add_child(_filter_chip("Locked", null, bool(_flt.lock), UIKit.CYAN, func(): _set_filter("lock", not bool(_flt.lock)), "FilterLocked"))
	return row

func _filter_chip(text: String, icon: Texture2D, on: bool, col: Color, cb: Callable, nm: String) -> Button:
	var b := Button.new()
	b.name = nm
	b.focus_mode = Control.FOCUS_NONE
	b.text = text
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if icon != null:
		b.icon = icon
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 16)
	b.add_theme_font_size_override("font_size", 12)
	var sb := UIKit.pill(Color(col, 0.2) if on else Color(UIKit.CARD_HI, 0.85), 16, Vector2(8, 4))
	sb.border_color = Color(col, 0.85) if on else UIKit.T_BORDER
	sb.set_border_width_all(1)
	if on and icon == null:   # a filter that is on carries a tick, not only its colour (THE BIG OUTSIDE REVIEW: never a
		# state by colour alone; column review 7 Dec: Owned and Locked told "on" by their tint only)
		sb.content_margin_left += 14.0
		b.draw.connect(func():
			var f := b.get_theme_font("font")
			var tw: float = f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			var tx: float = maxf((sb.content_margin_left + b.size.x - sb.content_margin_right) * 0.5 - tw * 0.5 - 9.0, 8.0)
			var c := Vector2(tx, b.size.y * 0.5)
			b.draw_polyline(PackedVector2Array([c + Vector2(-4.0, 0.0), c + Vector2(-1.3, 2.8), c + Vector2(4.0, -3.2)]), UIKit.TEXT, 1.8, true))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, UIKit.TEXT if on else UIKit.SOFT)
	b.custom_minimum_size = Vector2(0, 34)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	UIKit.tap_tall(b, 44.0, 34.0)
	TouchPad.pad(b)   # (heroes1 review: 105 x 44 on every screen; the pad carries it to 50 without moving a row)
	UIKit.press_fx(b)
	return b

func _set_filter(k: String, v: Variant) -> void:
	_flt[k] = v
	if k == "own" and bool(v):   # Owned and Locked: one or the other
		_flt["lock"] = false
	elif k == "lock" and bool(v):
		_flt["own"] = false
	_build_grid()   # (the drawer's grid is made again: other faces, the chips' own looks; the column keeps his heroes)

# the Element / Rarity choice: "All" and one button an element (its picture) or a rarity (its colour)
func _filter_sheet(kind: String) -> void:
	var fr := UIKit.sheet_frame(self, Callable(), Color(UIKit.CYAN, 0.6), {"name": "FilterSheet"})
	var body: VBoxContainer = fr.body
	body.add_child(UIKit.popup_title("Element" if kind == "el" else "Rarity"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var opts: Array = [""]
	if kind == "el":
		for e in Heroes.ELEMENTS:
			opts.append(String(e))
	else:
		for r in Heroes.RARITIES.size():
			opts.append(r + 1)
	for o in opts:
		var on: bool = (String(_flt.el) == String(o)) if kind == "el" else (int(_flt.rar) == (0 if typeof(o) == TYPE_STRING else int(o)))
		var txt := "All"
		var ic: Texture2D = null
		var col := UIKit.CYAN
		if kind == "el" and String(o) != "":
			txt = Heroes.element_name(String(o))
			ic = UIKit.element_icon(String(o))
			col = Heroes.element_color(String(o))
		elif kind == "rar" and typeof(o) != TYPE_STRING:
			txt = String(Heroes.RARITIES[int(o) - 1].name)
			col = Heroes.RARITIES[int(o) - 1].color
		var val: Variant = o if kind == "el" else (0 if typeof(o) == TYPE_STRING else int(o))
		var k := kind
		var b := _filter_chip(txt, ic, on, col, func():
			fr.close.call()
			_set_filter(k, val), "Opt_%s" % txt)
		b.custom_minimum_size = Vector2(0, 44)
		if kind == "rar" and typeof(o) != TYPE_STRING:
			for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
				b.add_theme_color_override(cn, col)
		grid.add_child(b)
	body.add_child(grid)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(fr.close)
	(fr.foot as VBoxContainer).add_child(x)

# capture hooks: CAP_CALL="_dbg_filter|el|scavenger" (a filter on), "_dbg_filter|sheet|el" (the choice sheet open),
# "_dbg_burst|1" (the level-up burst, a milestone one with 1)
func _dbg_filter(k: String = "own", v: String = "1") -> void:
	if k == "sheet":
		_filter_sheet(v)
	elif k == "el":
		_set_filter("el", v)
	elif k == "rar":
		_set_filter("rar", int(v))
	else:
		_set_filter(k, v == "1")

# capture hook: CAP_CALL="_dbg_collection|lock|1" (the All heroes drawer with a filter on; "|sheet|el" its choice sheet)
func _dbg_collection(k: String = "", v: String = "") -> void:
	_all_heroes()
	if k != "":
		await get_tree().process_frame
		_dbg_filter(k, v)

func _dbg_burst(big: String = "0") -> void:
	_burst_ms = 0
	_level_burst(big == "1")

func _dbg_page_level(n: String = "1") -> void:
	for i in int(n):
		_page_lvl_step()

func _on_level_up() -> bool:
	var data := _read()
	var id := _view_id
	if not Heroes.owned(hero, id):
		return false
	var before := Heroes.level(hero, id)
	if not Heroes.level_up(data, hero, id):
		return false
	coins = int(data.coins)
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	Sfx.play("upgrade")
	Progress.bump("upgrades")
	var ms := Heroes.milestone_at(before + 1, id)
	if not ms.is_empty():
		_milestone_toast("%s reached Lv.%d: %s" % [Heroes.ROSTER[id].name, before + 1, ms.text])
	if _plat:
		_plat.flash()
	_paint_roster()
	_paint_hero()
	return true

# the DEF track: each level takes a little more off every hit (Heroes.DEF_PER, capped)
func _on_def_up() -> void:
	var data := _read()
	var id := _view_id
	if not Heroes.owned(hero, id) or not Heroes.def_up(data, hero, id):
		return
	coins = int(data.coins)
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	Sfx.play("upgrade")
	Progress.bump("upgrades")
	if _plat:
		_plat.flash()
	_paint_hero()

func _on_evolve() -> void:
	var id := _view_id
	var data := _read()
	if not Heroes.evolve(hero, id, data):   # the level cap, shards, essences, coils, coins (Gates)
		var why := Heroes.why_not_evolve(hero, id, data)
		_toast(why if why != "" else "Not yet")
		return
	coins = int(data.get("coins", 0))
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	Sfx.play("merge")
	if not UIKit.CLEAN:   # (the clean page shows the ASCEND moment instead)
		_toast("%s: %s" % [Heroes.ROSTER[id].name, Gates.step_name(Heroes.tier(hero, id))])
	if _plat:
		_plat.flash()
	_paint_roster()
	_paint_hero()

# SPARE SHARDS: since 2026-12-05 they turn into Star Dust by themselves (Beacons.settle_spare); the button stays hidden
func _on_spare_turn_in() -> void:
	pass

# unlock the hero shown with his shards (Heroes.UNLOCK_SHARDS; nothing else buys a hero since build step 4).
# No confirm: his shards have no other use while he is locked. Then the new-hero moment, as the Store's.
func _on_unlock(_with_crystals: bool = false) -> void:
	var id := _view_id
	if Heroes.owned(hero, id):
		return
	var h: Dictionary = Heroes.ROSTER[id]
	var data := _read()
	var why := Heroes.unlock(data, hero, id, false)   # (R1) he joins; he is NOT put on duty: the moment offers it
	if why != "":
		_toast(why)
		return
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	coins = int(data.get("coins", 0))
	Sfx.play("buy")
	Progress.bump("upgrades")
	Moment.show(self, {"title": String(h.name), "chip": "A NEW HERO JOINS YOU", "col": Heroes.element_color(String(h.get("element", ""))), "big": true,
		"tex": Rewards.hero_face(id), "text": String(h.get("blurb", "")), "go_text": "EQUIP", "go": func():
			if is_inside_tree():
				_equip_hero(id)})
	# the page takes HIM in view, as a tap on an owned face does: his weapon view (the old hero's stayed loaded, so
	# an UPGRADE went to the wrong weapon), the lit showcase (it stayed a dark shape), the Weapon tile, roster, panel
	_view_hero(id)
	if _plat:
		_plat.flash()

# The HERO STAND (Rudy, dev172: no base under the heroes): a glowing hover disc the hero floats
# over. Code-drawn for now in the hero's element colour (the disc, an etched grid, a floating
# ring, a soft light column); Luna's painted layers (gear/stand_disc.png, stand_glow.png,
# stand_beam.png, LUNA-BRIEF-hero-stand.md) replace the code shapes the moment they exist.
# Same API as the old PlatformFloor: feet_y(), glow, glow_col, flash(), tiles.
# THE WEAPON SHOWCASE (Rudy, 2026-11-13: "a big box to showcase it, they are really well designed"):
# the weapon in hand, large, from the SIDE (gear._side_pic: Luna's gear/wpn_side_<hero>.png, else his own
# side view turned muzzle-right) on a dark rounded stage lit in the hero's element colour. Still since
# 2026-12-02 (the old float cut it off); twin pistols = the same pistol twice, one a step behind.
class WeaponShow extends Control:
	var tex: Texture2D
	var upright := false          # painted muzzle-up (the top-view art): turn it on its side
	var twin := false
	var col := Color(0.6, 0.9, 1.0)
	var t := 0.0
	# THE LIVE FIRING PREVIEW (2026-11-16): with `shot` set (a Shots shape) the weapon sits to the
	# left and fires his real shots at a hologram target on the right, over and over. Every 4th
	# shot shows a fitted chip going off, in that chip s colour. A picture of the weapon at work,
	# not the fight s rules.
	var shot := ""
	var element := ""
	var chip_cols: Array = []
	var chip_ids: Array = []      # the same chips by id: Frag, Splitter, Drill and Arc show what they really do
	var _fxl: Control
	var _bolts: Array = []        # {u 0..1 along the way, lane, n}
	var _hits: Array = []         # {t, col, big}
	var _cool := 0.5
	var _n := 0
	var _muz: Array = []          # the muzzle point(s), set by _draw
	var _tgt := Vector2.ZERO
	var muz_up := 0.0            # the barrel s height in the picture, as a share of its thickness above the middle
	var intro := 0.0             # 1 -> 0: the gun slides in from the right after a switch
	var sweep := -1.0            # 0 -> 1: a line of light runs stock to barrel after an upgrade
	var glow := 0.0              # 1 -> 0: one short pulse of light in the element's colour after an upgrade (w1_prep, audit finding 10)
	var _kick := 0.0             # 1 -> 0: the recoil of the last shot
	# THE IDLE (SETTLED 7 Dec, weapon page): a gentle hover of a few px (kept inside the box) and a light sweep every
	# few seconds. An ambient loop (Motion.ambient): it parks after the screen is left alone, off screen and in
	# Battery saver, where the still picture is complete on its own. One-shot motions (fade-in, the upgrade sweep,
	# recoil) run in _process and stop it when they are done.
	var idle := false            # the weapon page's stage hovers (the old firing preview did not)
	var hover := 0.0             # px, up and down
	var _idle_t := 0.0
	const SWEEP_EVERY := 5.5     # seconds between two idle sweeps
	const HOVER_PX := 3.0

	func _ready() -> void:
		_fxl = Control.new()
		_fxl.set_anchors_preset(Control.PRESET_FULL_RECT)
		_fxl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_fxl.material = mat
		_fxl.draw.connect(_draw_fx)
		add_child(_fxl)
		set_process(_busy())
		if idle:
			UIStates.idle(self, _idle_step, Callable())   # (the shared kit's idle tier: the star)

	func _busy() -> bool:
		return shot != "" or intro > 0.0 or sweep >= 0.0 or _kick > 0.0 or glow > 0.0

	func _idle_step(delta: float) -> void:
		t += delta
		hover = sin(t * 1.15) * HOVER_PX
		_idle_t += delta
		if _idle_t >= SWEEP_EVERY and sweep < 0.0 and intro <= 0.0:
			_idle_t = 0.0
			sweep = 0.0
			set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		if not idle:
			t += delta
		queue_redraw()
		intro = maxf(intro - delta / 0.16, 0.0)
		_kick = maxf(_kick - delta / 0.2, 0.0)
		glow = maxf(glow - delta / 0.55, 0.0)
		if sweep >= 0.0:
			sweep += delta / (0.38 if not idle else 0.6)
			if sweep > 1.0:
				sweep = -1.0
		if shot == "":
			if not _busy():
				set_process(false)
			return
		_cool -= delta
		if _cool <= 0.0:
			_n += 1
			var chipped: bool = not chip_cols.is_empty() and _n % 4 == 0
			var ci: int = (_n / 4) % maxi(chip_cols.size(), 1)
			var cid: String = String(chip_ids[ci]) if chipped and ci < chip_ids.size() else ""
			if shot == "stream":   # the stream never stops: only its splashes on the target tick
				_cool = 0.22
				_hits.append({"t": 0.0, "big": chipped, "col": chip_cols[ci] if chipped else col, "id": cid})
			else:
				_cool = 1.15 if shot == "boulder" else 0.32
				var lane: int = _n % 2 if twin else 0
				_kick = 1.0   # the shot kicks the gun back
				_bolts.append({"u": 0.0, "lane": lane, "n": _n, "chip": chipped, "id": cid, "dy": 0.0, "ci": ci, "hit": false})
				if cid == "split":   # Splitter: two more leave beside it
					for dy in [-30.0, 30.0]:
						_bolts.append({"u": 0.0, "lane": lane, "n": _n, "chip": false, "id": "", "dy": dy, "ci": ci, "hit": false})
		var keep: Array = []
		for b in _bolts:
			b.u = float(b.u) + delta * (1.0 if shot == "boulder" else 1.7)
			if float(b.u) >= 1.0 and not bool(b.hit):
				b.hit = true
				if absf(float(b.dy)) < 1.0:
					_hits.append({"t": 0.0, "big": bool(b.chip) or shot == "boulder", "col": chip_cols[int(b.ci)] if bool(b.chip) else col, "id": String(b.id)})
			# a Drill shot flies on through the target; a split one flies past it; the rest stop there
			if float(b.u) < (1.45 if (String(b.id) == "drill" or absf(float(b.dy)) > 1.0) else 1.0):
				keep.append(b)
		_bolts = keep
		var hk: Array = []
		for h in _hits:
			h.t = float(h.t) + delta
			if float(h.t) < 0.32:
				hk.append(h)
		_hits = hk
		_fxl.queue_redraw()

	func _draw_fx() -> void:
		if _muz.is_empty():
			return
		if shot == "stream":
			var a: Vector2 = _muz[0]
			var pts := PackedVector2Array()
			for i in 8:
				var f := i / 7.0
				pts.append(a.lerp(_tgt, f) + Vector2(0, sin(t * 5.0 + f * 4.0) * 5.0 * f))
			Shots.draw_stream(_fxl, pts, element, t, a.distance_to(_tgt) * 1.15)
		for b in _bolts:
			var a2: Vector2 = _muz[int(b.lane) % _muz.size()]
			var to: Vector2 = _tgt + Vector2(0.0, float(b.dy))
			_fxl.draw_set_transform(a2 + (to - a2) * float(b.u), (to - a2).angle(), Vector2(1.25, 1.25))
			Shots.draw(_fxl, shot, element, 1.5 if bool(b.chip) else 1.0, int(b.n), t)
		_fxl.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for h in _hits:
			var f2 := float(h.t) / 0.32
			var r := (10.0 + 30.0 * f2) * (1.7 if bool(h.big) else 1.0)
			_fxl.draw_arc(_tgt, r, 0.0, TAU, 28, Color(h.col, 1.0 - f2), 2.0, true)
			_fxl.draw_circle(_tgt, r * 0.45, Color(h.col, (1.0 - f2) * 0.4))
			match String(h.get("id", "")):
				"frag":   # Frag: the burst reaches the bugs around it
					for k in 6:
						var fp: Vector2 = _tgt + Vector2.RIGHT.rotated(TAU * k / 6.0 + 0.4) * (26.0 + 30.0 * f2)
						_fxl.draw_arc(fp, 5.0 + 9.0 * f2, 0.0, TAU, 14, Color(h.col, 1.0 - f2), 1.5, true)
				"arc":   # Arc: it jumps on to a second bug
					var p2: Vector2 = _tgt + Vector2(-34.0, -62.0)
					var zig := PackedVector2Array([_tgt])
					for k in range(1, 5):
						zig.append(_tgt.lerp(p2, k / 5.0) + Vector2(sin(k * 2.3 + t * 40.0) * 7.0, 0.0))
					zig.append(p2)
					_fxl.draw_polyline(zig, Color(h.col, 1.0 - f2), 2.0, true)
					_fxl.draw_arc(p2, 6.0 + 10.0 * f2, 0.0, TAU, 16, Color(h.col, 1.0 - f2), 1.5, true)

	# THE STAGE (Rudy 2026-12-02: no flat green square, no rings, no bobbing that cuts the gun off): a dark
	# rounded box lit softly from inside in his element colour, a pool of light on the floor, and HIS weapon
	# from the side, still, fitted whole inside it (twin pistols as a pair). Only the light breathes, slowly.
	var _sb: StyleBoxFlat
	func _draw() -> void:
		var live := shot != ""
		if _sb == null:
			_sb = StyleBoxFlat.new()
			_sb.set_corner_radius_all(22)
			_sb.corner_detail = 10
			_sb.anti_aliasing = true
		_sb.bg_color = Color(0.02 + col.r * 0.03, 0.035 + col.g * 0.03, 0.075 + col.b * 0.04, 0.96)
		_sb.border_color = Color(col, 0.32)
		_sb.set_border_width_all(1)
		draw_style_box(_sb, Rect2(Vector2.ZERO, size))
		draw_line(Vector2(26, 1.5), Vector2(size.x - 26, 1.5), Color(1, 1, 1, 0.12), 1.0, true)   # the lit top edge
		var breathe := 0.9 + 0.1 * sin(t * 0.9)
		var cx := size.x * (0.37 if live else 0.5)
		# the light: a wide soft glow behind the gun, a pool on the floor under it (every edge fades to nothing)
		draw_halo(self, Rect2(Vector2(size.x * 0.04, size.y * 0.04), Vector2(size.x * 0.92, size.y * 0.84)), Color(col, 0.34 * breathe))
		var floor_y := size.y * (0.76 if idle else 0.86)   # (the weapon page: its caption sits under the pool)
		if glow > 0.0:   # the upgrade's answer: the light behind the gun swells once in his element's colour and settles
			var gk := glow * glow
			draw_halo(self, Rect2(Vector2(size.x * 0.02, size.y * 0.06), Vector2(size.x * 0.96, size.y * 0.74)), Color(col.lerp(Color.WHITE, 0.25), 0.6 * gk))
			draw_halo(self, Rect2(Vector2(cx - size.x * 0.3, size.y * 0.24), Vector2(size.x * 0.6, size.y * 0.36)), Color(col.lerp(Color.WHITE, 0.6), 0.45 * gk))
		draw_halo(self, Rect2(Vector2(cx - size.x * 0.36, floor_y - size.y * 0.07), Vector2(size.x * 0.72, size.y * 0.14)), Color(col, 0.42 * breathe))
		draw_halo(self, Rect2(Vector2(cx - size.x * 0.2, floor_y - size.y * 0.025), Vector2(size.x * 0.4, size.y * 0.05)), Color(col.lerp(Color.WHITE, 0.5), 0.35 * breathe))
		if tex == null:
			return
		var box := Rect2(Vector2(size.x * (0.06 if live else 0.08), size.y * 0.1), Vector2(size.x * (0.6 if live else 0.84), size.y * 0.68))
		if idle:   # the weapon page: the weapon larger, clear of the corner buttons and the caption under it
			box = Rect2(Vector2(size.x * 0.05, size.y * 0.13), Vector2(size.x * 0.9, size.y * 0.56))
		if sweep >= 0.0:   # it swells a touch as the light passes (still inside the box)
			box = box.grow(-6.0 + 6.0 * sin(sweep * PI))
		else:
			box = box.grow(-6.0)
		box.position.x += 10.0 * intro * intro - 6.0 * _kick * _kick
		box.position.y += hover   # (6 px of room each side: the hover never leaves the box)
		# its shadow on the floor, then the weapon
		draw_halo(self, Rect2(Vector2(cx - size.x * 0.28, floor_y - size.y * 0.04), Vector2(size.x * 0.56, size.y * 0.08)), Color(0, 0, 0, 0.5))
		var wr := draw_weapon(self, tex, box, twin, 1.0 - intro)
		_muz.clear()
		_muz.append(Vector2(wr.end.x - 4.0, wr.position.y + wr.size.y * (0.62 if twin else 0.3)))
		if sweep >= 0.0:   # the upgrade: a bright line and a soft band run along the gun
			var sx := wr.position.x + wr.size.x * sweep
			draw_rect(Rect2(sx - 16.0, wr.position.y, 16.0, wr.size.y), Color(col.lerp(Color.WHITE, 0.6), 0.16 * (1.0 - sweep * 0.5)))
			draw_line(Vector2(sx, wr.position.y), Vector2(sx, wr.end.y), Color(0.9, 1.0, 1.0, 0.95), 2.0)
		if live:   # the hologram target: thin rings and a cross, nudged by every hit
			var kick := 0.0
			for h in _hits:
				kick = maxf(kick, (1.0 - float(h.t) / 0.32) * (5.0 if bool(h.big) else 2.5))
			_tgt = Vector2(size.x * 0.88 + kick, size.y * 0.45)
			var hc := Color(0.45, 0.9, 1.0)
			draw_arc(_tgt, 20.0, 0.0, TAU, 32, Color(hc, 0.45), 1.0, true)
			for a in 4:
				var d := Vector2.RIGHT.rotated(a * PI * 0.5 + t * 0.4)
				draw_line(_tgt + d * 23.0, _tgt + d * 29.0, Color(hc, 0.5), 1.0, true)

	# a soft round light filling `r` and fading smoothly to nothing at its edge (one picture, no rings)
	static var _halo: Texture2D
	static func draw_halo(ci: CanvasItem, r: Rect2, c: Color) -> void:
		if _halo == null:
			var g := Gradient.new()
			g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
			g.colors = PackedColorArray([Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0)])
			var gt := GradientTexture2D.new()
			gt.gradient = g
			gt.width = 128
			gt.height = 128
			gt.fill = GradientTexture2D.FILL_RADIAL
			gt.fill_from = Vector2(0.5, 0.5)
			gt.fill_to = Vector2(1.0, 0.5)
			_halo = gt
		ci.draw_texture_rect(_halo, r, false, c)

	# HIS weapon fitted WHOLE inside `r`, never cut off: twin pistols as a pair, the second a step behind
	# and lower, in shade. Returns the rectangle it took.
	static func draw_weapon(ci: CanvasItem, wtex: Texture2D, r: Rect2, pair: bool, a: float = 1.0) -> Rect2:
		if wtex == null or r.size.x <= 2.0 or r.size.y <= 2.0:
			return Rect2(r.get_center(), Vector2.ZERO)
		var ts := wtex.get_size()
		var span := Vector2(ts.x * (1.16 if pair else 1.0), ts.y * (1.8 if pair else 1.0))
		var s := minf(r.size.x / span.x, r.size.y / span.y)
		var whole := span * s
		var o := r.position + (r.size - whole) * 0.5
		var w := ts * s
		if pair:
			ci.draw_texture_rect(wtex, Rect2(o, w), false, Color(0.52, 0.56, 0.68, a))   # the one behind
			ci.draw_texture_rect(wtex, Rect2(o + whole - w, w), false, Color(1, 1, 1, a))
		else:
			ci.draw_texture_rect(wtex, Rect2(o, w), false, Color(1, 1, 1, a))
		return Rect2(o, whole)

# THE WEAPON TRACK (SETTLED 7 Dec, weapon page): Lv.5, 10, 15, 20, 25, 30, then the Specialty, in the one state
# language of every page: done = filled in the element colour with a tick; in use (its chip sits in a slot) = filled
# with a glowing ring; next = a pulsing outline with "N Lv. to go"; locked = dark with a padlock. Lv.10 / 20 / 30 (the
# chip steps) are bigger hexes; the Specialty is the gold end node with its own picture (Luna's fight art), a dark
# silhouette until it is earned. The line fills up to the weapon's level. Drawn in code; a bare Button over each node
# takes the tap (gear.gd _wt_*). The pulse and the gold shimmer are an ambient loop (parked off screen, in Battery
# saver and when the screen is left alone: the still picture says everything).
class WeaponTrack extends Control:
	const ROW_H := 94.0          # the nodes and their labels
	const GHOST_H := 30.0        # the final form's ghost over the end of the track, when painted
	const LABEL_DY := 37.0       # the labels' baseline under the nodes' centre line
	const GOLD := UIKit.GOLD   # (tokens: action gold)
	var col := Color(0.6, 0.9, 1.0)
	var nodes: Array = []        # [{at, big, state "done" / "live" / "next" / "locked", sub}], then the Specialty {at 0}
	var lv := 1
	var pick := -1
	var sp_tex: Texture2D
	var sp_on := false           # the Specialty is earned
	var sp_live := false         # ... and sits in a slot
	var ghost: Texture2D         # gear/wpn_side_<id>_final.png
	# 1 -> 0: the Specialty node lights up (once, when earned). It redraws itself: an achievement plays even while
	# the ambient pulse is parked (Battery saver, a still screen)
	var pop := 0.0:
		set(v):
			pop = v
			queue_redraw()
	var t := 0.0
	static var _lock: Texture2D

	func _ready() -> void:
		custom_minimum_size.y = ROW_H + (GHOST_H if ghost != null else 0.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _lock == null:
			_lock = load("res://icons/ui_padlock.png")
		UIStates.idle(self, _tick, Callable())   # (the shared kit's idle tier)

	func _tick(delta: float) -> void:
		t += delta
		queue_redraw()

	# the Specialty earned: its node swells and a gold ring flies out (after its moment closes)
	func light_up() -> void:
		if not is_inside_tree():
			return
		pop = 1.0
		Motion.timed(self, "pop", 0.0, 0.9, Motion.EMPH_DECEL)
		Sfx.play("claim")

	func cy() -> float:
		return 26.0 + (GHOST_H if ghost != null else 0.0)

	func node_x(i: int) -> float:
		var left := 26.0
		var right := size.x - 34.0
		return left + (right - left) * float(i) / float(maxi(nodes.size() - 1, 1))

	func radius(i: int) -> float:
		if i == nodes.size() - 1:
			return 23.0
		return 16.0 if bool(nodes[i].big) else 11.0

	# how far along the line is lit: up to the weapon's level between two nodes, the whole way once the Specialty is earned
	func _fill_x() -> float:
		var last := nodes.size() - 1
		if sp_on and lv >= int(nodes[last - 1].at):
			return node_x(last)
		var prev_x := 6.0
		var prev_at := 1
		for i in last:
			var at := int(nodes[i].at)
			if lv < at:
				return lerpf(prev_x, node_x(i), clampf(float(lv - prev_at) / float(maxi(at - prev_at, 1)), 0.0, 1.0))
			prev_x = node_x(i)
			prev_at = at
		return node_x(last - 1)

	static func _hex(p: Vector2, r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for k in 6:
			out.append(p + Vector2.RIGHT.rotated(PI / 6.0 + TAU * k / 6.0) * r)
		return out

	func _draw() -> void:
		if nodes.is_empty():
			return
		var f := get_theme_default_font()
		var y := cy()
		var last := nodes.size() - 1
		# the line: dim all the way, lit up to his level (a soft glow under the lit part)
		draw_line(Vector2(6.0, y), Vector2(node_x(last), y), Color(1, 1, 1, 0.09), 4.0, true)
		var fx := _fill_x()
		draw_line(Vector2(6.0, y), Vector2(fx, y), Color(col, 0.22), 10.0, true)
		draw_line(Vector2(6.0, y), Vector2(fx, y), Color(col.lerp(Color.WHITE, 0.15), 0.9), 3.0, true)
		if ghost != null:   # the final form, a ghost over the end of the track
			var gs := ghost.get_size()
			var gh := GHOST_H - 4.0
			var gw := minf(gs.x * gh / maxf(gs.y, 1.0), 120.0)
			gh = gw * gs.y / maxf(gs.x, 1.0)
			var gx := node_x(last) + 20.0 - gw
			draw_texture_rect(ghost, Rect2(gx, (GHOST_H - gh) * 0.5, gw, gh), false, Color(col.lerp(Color.WHITE, 0.5), 0.3 if lv < GearData.MAX_LEVEL else 0.7))
		var pulse := UIStates.pulse(t) if t > 0.0 else UIStates.PARKED   # NEXT's outline (parked when the idle loop rests)
		for i in nodes.size():
			var nd: Dictionary = nodes[i]
			var p := Vector2(node_x(i), y)
			var r := radius(i)
			if i == pick:   # the tapped node: SELECTED in the shared kit (a cool ring), and a notch pointing at its panel below
				UIStates.node_selected(self, p, r, UIStates.HEX if (i != last and bool(nd.big)) else UIStates.CIRCLE)
				draw_colored_polygon(PackedVector2Array([Vector2(p.x - 7.0, ROW_H + (cy() - 26.0) - 2.0), Vector2(p.x + 7.0, ROW_H + (cy() - 26.0) - 2.0), Vector2(p.x, ROW_H + (cy() - 26.0) - 9.0)]), Color(UIStates.SEL, 0.55))
			if i == last:
				_draw_sp(p, r, f)
				continue
			var big := bool(nd.big)
			var st := UIStates.of(String(nd.state))
			# the shared kit's state language (ui_states.gd part 1): done = filled + a tick; in use = filled, a warm ring and
			# the equipped mark; next = the pulsing outline ("N to go" under it); locked = dark + a padlock (its panel says why)
			UIStates.node(self, p, r, st, col, UIStates.HEX if big else UIStates.CIRCLE, pulse)
			var lc := Color(0.55, 0.6, 0.7)
			match st:
				UIStates.IN_USE: lc = col.lerp(Color.WHITE, 0.45)
				UIStates.DONE: lc = col.lerp(Color.WHITE, 0.3)
				UIStates.NEXT: lc = col.lerp(Color.WHITE, 0.5)
			var ly := y + LABEL_DY
			draw_string(f, Vector2(p.x - 30.0, ly), "Lv.%d" % int(nd.at), HORIZONTAL_ALIGNMENT_CENTER, 60.0, 11, lc)
			var sub := String(nd.get("sub", ""))
			if sub != "":
				draw_string(f, Vector2(p.x - 34.0, ly + 14.0), sub, HORIZONTAL_ALIGNMENT_CENTER, 68.0, 10, Color(col.lerp(Color.WHITE, 0.25), 0.7 + 0.3 * pulse))

	# the gold end node: his Specialty's own picture, dark until earned; a slow shimmer runs round its frame once it is his
	func _draw_sp(p: Vector2, r0: float, f: Font) -> void:
		var r := r0 * (1.0 + 0.25 * pop)
		if sp_on:
			WeaponShow.draw_halo(self, Rect2(p - Vector2(r, r) * 2.1, Vector2(r, r) * 4.2), Color(GOLD, 0.34 + (0.12 * sin(t * 1.6) if sp_live else 0.0)))
			draw_circle(p, r, Color(0.1, 0.075, 0.03))
			draw_circle(p, r, Color(GOLD, 0.16))
		else:   # a dim gold disc, so the dark silhouette of the picture reads on it
			draw_circle(p, r, Color(0.05, 0.05, 0.07))
			WeaponShow.draw_halo(self, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), Color(GOLD, 0.55))
		if sp_tex != null:
			var ts := sp_tex.get_size()
			var s := r * 1.55 / maxf(maxf(ts.x, ts.y), 1.0)
			# earned: in full colour; not yet: a dark silhouette of it on the dim gold
			draw_texture_rect(sp_tex, Rect2(p - ts * s * 0.5, ts * s), false, Color.WHITE if sp_on else Color(0, 0, 0, 0.9))
		else:   # no picture of it yet (Ember and the six newest): a gold star
			var star := PackedVector2Array()
			for k in 10:
				star.append(p + Vector2.UP.rotated(TAU * k / 10.0) * (r * (0.62 if k % 2 == 0 else 0.27)))
			draw_colored_polygon(star, Color(GOLD, 0.95) if sp_on else Color(0, 0, 0, 0.85))
		draw_arc(p, r, 0.0, TAU, 56, Color(GOLD, 0.95 if sp_on else 0.45), 2.5 if sp_on else 1.5, true)
		if sp_on:
			var a := fmod(t * 1.3, TAU)   # the shimmer
			draw_arc(p, r, a, a + 0.7, 16, Color(1.0, 0.97, 0.85, 0.75), 2.5, true)
		if sp_live:
			draw_arc(p, r + 5.0, 0.0, TAU, 56, Color(GOLD.lerp(Color.WHITE, 0.4), 0.85), 2.0, true)
		if not sp_on:   # a small padlock on its rim
			var lp := p + Vector2(r * 0.72, r * 0.72)
			draw_circle(lp, 8.0, Color(0.06, 0.07, 0.1))
			draw_arc(lp, 8.0, 0.0, TAU, 20, Color(GOLD, 0.5), 1.0, true)
			draw_texture_rect(_lock, Rect2(lp - Vector2(5.5, 5.5), Vector2(11, 11)), false, Color(1, 1, 1, 0.7))
		if pop > 0.0:   # earned just now: a gold ring flies out
			draw_arc(p, r + 34.0 * (1.0 - pop), 0.0, TAU, 56, Color(GOLD, pop), 2.5, true)
		var nd: Dictionary = nodes[nodes.size() - 1]
		draw_string(f, Vector2(p.x - 40.0, cy() + LABEL_DY), String(nd.get("label", "Legendary")), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 11, Color(GOLD, 1.0 if sp_on else 0.75))

class HeroStand extends Control:
	const FLOOR_UP := 40.0       # the disc's centre, up from the bottom of the stage
	const DISC_W := 300.0
	var tiles := {}
	var t := 0.0
	var glow := 0.0               # the hero's tier: 0 / 0.5 / 1 (brighter rings)
	var glow_col := Glass.CYAN
	var _flash := 0.0
	var _disc: Texture2D
	var _lights: Texture2D
	var _beam: Texture2D
	var _pool: Texture2D       # round 2 (orbit rings): the nebula pool and the two rings
	var _ring_a: Texture2D
	var _ring_b: Texture2D
	var _light_layer: Control
	var _shadow_layer: Control   # his contact shadow, over the platform's light, under him
	var lift := 0.0              # how high his soles are over the stand point right now (the showcase's bob)
	var foot_w := 1.0            # his stance's width as a share of the usual (a pose may stand wider)
	# (R3, DESIGN-DECISIONS.md 0.1) THE QUIET PLATFORM of the Heroes page: darker metal, the element's light soft and
	# pooled under his feet, a soft outer ring, half the beads, and a darker, less saturated sky behind him (a veil
	# of the background token over the wallpaper: tint only, none of Luna's pictures is changed)
	var quiet := false
	var light_k := 1.0           # (marks2) how strong this colour's light is drawn: the Heroes page evens the six elements out (STAND_LIGHT)
	const QUIET_POOL := 0.5      # how dark the pool picture is tinted
	const QUIET_VEIL := 0.3      # the veil's strength behind him (Backdrop.soft_glow stacks it to about 2x at its centre)
	func _ready() -> void:
		for spec in [["_disc", "stand_disc"], ["_lights", "stand_glow"], ["_beam", "stand_beam"], ["_pool", "stand_pool"], ["_ring_a", "stand_ring_a"], ["_ring_b", "stand_ring_b"]]:
			var p := "res://gear/%s.png" % spec[1]
			if ResourceLoader.exists(p):
				set(spec[0], load(p))
		_light_layer = Control.new()
		_light_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_light_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_light_layer.material = add
		_light_layer.draw.connect(_draw_lights)
		add_child(_light_layer)
		_shadow_layer = Control.new()
		_shadow_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_shadow_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shadow_layer.draw.connect(_draw_shadow)
		add_child(_shadow_layer)
	func flash() -> void:
		_flash = 1.0
	func _process(delta: float) -> void:
		if not (is_visible_in_tree() and get_global_rect().intersects(get_viewport_rect())):
			return   # off the screen (another tab, the page scrolled away): nothing moves, nothing is drawn again
		t += delta
		_flash = maxf(_flash - delta * 1.6, 0.0)
		queue_redraw()
		_light_layer.queue_redraw()
		_shadow_layer.queue_redraw()
	# GROUNDED (Rudy, 2026-12-02: "they're hovering a little bit high over their glow platform"):
	# a soft dark contact shadow under his soles, a little smaller and lighter while the bob lifts him
	func _draw_shadow() -> void:
		var r := _radii()
		var at := Vector2(size.x * 0.5, feet_y() + 2.0)
		var up: float = clampf(lift / 8.0, 0.0, 1.0)
		var w: float = r.x * 0.42 * foot_w * (1.0 - 0.08 * up)
		var L := _shadow_layer
		L.draw_set_transform(at, 0.0, Vector2(1.0, 0.24))
		var dark := Color(0.0, 0.01, 0.04)
		if Perf.lite():
			L.draw_circle(Vector2.ZERO, w * 0.7, Color(dark, 0.32 * (1.0 - 0.2 * up)))
		else:
			Backdrop.soft_glow(L, Vector2.ZERO, w, Color(dark, 0.42 * (1.0 - 0.2 * up)))          # the soft spread
			Backdrop.soft_glow(L, Vector2.ZERO, w * 0.55, Color(dark, 0.3 *(1.0 - 0.25 * up)))   # the darker core right under him
		L.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	func _centre() -> Vector2:
		return Vector2(size.x * 0.5, size.y - FLOOR_UP)
	var disc_w := DISC_W          # how wide the platform may be drawn (the Heroes page: wider, for the bigger hero)
	func _radii() -> Vector2:
		var rx := minf(size.x * 0.38, disc_w * 0.5)
		return Vector2(rx, rx * 0.36)
	# where his soles stand: just behind the middle of the disc, so he is ON it (was 0.6 of the
	# disc's depth up, plus a 33 px hover: he floated over it, Rudy 2026-12-02)
	func feet_y() -> float:
		return _centre().y - _radii().y * 0.08
	func _draw() -> void:
		var c := _centre()
		var r := _radii()
		if quiet and not Perf.lite():   # the veil: the wallpaper behind him darker and greyer, fading out to nothing
			var vc := Vector2(size.x * 0.5, size.y * 0.52)
			draw_set_transform(vc, 0.0, Vector2(1.0, maxf(size.y / maxf(size.x, 1.0), 0.6) * 1.15))
			Backdrop.soft_glow(self, Vector2.ZERO, size.x * 0.78, Color(UIKit.T_BG, QUIET_VEIL))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif quiet:
			draw_rect(Rect2(Vector2.ZERO, size), Color(UIKit.T_BG, QUIET_VEIL))
		if _pool:
			# ROUND 2 (Rudy: no disc, no grid): the hero is the planet. Luna's nebula pool breathes under
			# him on this layer; the rings, the beads and the column go on the additive layer
			var w := _v2_w(r)
			var h := w * 0.5
			var br := 1.0 + 0.03 * sin(t * 0.9)
			draw_set_transform(c, 0.0, Vector2(br, br))
			# (R3) A QUIETER PLATFORM: Luna's pool tinted DARKER (a physical platform, dark metal; less of the element in
			# it, it was a bright pool of his colour), breathing less
			var pool_tint: Color = Color(glow_col, 1.0).lerp(Color(0.9, 0.92, 1.0, 1.0), 0.55)
			if quiet:
				br = 1.0 + 0.012 * sin(t * 0.9)
				draw_set_transform(c, 0.0, Vector2(br, br))
				pool_tint = Color(glow_col, 1.0).lerp(Color(0.62, 0.66, 0.74, 1.0), 0.72) * Color(QUIET_POOL, QUIET_POOL, QUIET_POOL * 1.06, 1.0)
			draw_texture_rect(_pool, Rect2(-w * 0.5, -h * 0.5, w, h), false, pool_tint)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif _disc:
			# blended in (Rudy: it did not sit in the world): a soft dark halo under it fading into
			# the wallpaper, the disc itself a little smaller and see-through
			draw_set_transform(c + Vector2(0, 8.0), 0.0, Vector2(1.0, 0.4))
			for k in 4:
				draw_circle(Vector2.ZERO, r.x * (1.55 - 0.2 * k), Color(0.0, 0.01, 0.04, 0.16))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var w := r.x * 2.0 * 0.98
			var h := w * _disc.get_height() / _disc.get_width()
			draw_texture_rect(_disc, Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h), false, Color(0.85, 0.9, 1.0, 0.82))
		else:
			# the disc: a dark glass ellipse with a metal rim, a thin lighter edge on top
			draw_set_transform(c, 0.0, Vector2(1.0, r.y / r.x))
			draw_circle(Vector2(0, 6), r.x * 1.02, Color(0.02, 0.03, 0.07, 0.9))   # the underside
			draw_circle(Vector2.ZERO, r.x, Color(0.05, 0.08, 0.16, 0.95))
			draw_arc(Vector2.ZERO, r.x, 0.0, TAU, 72, Color(0.5, 0.62, 0.8, 0.55), 2.0, true)
			draw_arc(Vector2.ZERO, r.x * 0.86, 0.0, TAU, 64, Color(glow_col, 0.25), 1.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# thin lines from the slot tiles to the disc (the weapon tile)
		for s in tiles:
			var b: Button = tiles[s]
			if not is_instance_valid(b):
				continue
			var from := b.position + Vector2(b.size.x * 0.5, b.size.y)
			draw_line(from, Vector2(c.x - r.x * 0.7, c.y), Color(glow_col, 0.18), 1.0, true)
	# ---- round 2: orbit rings (Luna's -v2 layers, dev188) ----
	# the three flat layers (1024 x 512 as rendered) are drawn in one rectangle `w` wide centred
	# on c, so they stack exactly as she painted them; the rings' ellipses measured by the cutter
	const RING_A := [0.501, 0.471, 0.428, 0.245]   # centre x, y and radii, as shares of the picture
	const RING_B := [0.499, 0.484, 0.282, 0.168]
	const BEAM_W := 0.447                            # the cut column's width as a share of the picture
	func _v2_w(r: Vector2) -> float:
		return r.x * 1.1 / 0.442   # the outer ring a little wider than the old disc
	func _draw_v2_lights(c: Vector2, r: Vector2, k: float) -> void:
		var w := _v2_w(r)
		var h := w * 0.5
		var rect := Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)
		var L := _light_layer
		# (R3, quiet) the light column nearly gone, the OUTER ring soft (it was the brightest thing on the stage), the
		# inner ring a little under it, no shimmer on either, and half the beads, slower
		if _beam:
			var bw := w * BEAM_W
			var bh := bw * _beam.get_height() / _beam.get_width()
			L.draw_texture_rect(_beam, Rect2(c.x - bw * 0.5, c.y + h * 0.02 - bh, bw, bh), false, Color(glow_col, (0.12 if quiet else 0.42) * k))
		if _ring_a:
			L.draw_texture_rect(_ring_a, rect, false, Color(glow_col, clampf(0.26 * k, 0.0, 1.0) if quiet else clampf(0.7 * k + 0.12 * sin(t * 1.3), 0.0, 1.0)))
		if _ring_b:
			L.draw_texture_rect(_ring_b, rect, false, Color(glow_col, clampf(0.4 * k, 0.0, 1.0) if quiet else clampf(0.6 * k + 0.12 * sin(t * 1.3 + 2.0), 0.0, 1.0)))
		# the beads travel round each ring, bright and larger along the front, faint behind him
		for spec in ([[RING_A, 3, 0.2], [RING_B, 2, -0.3]] if quiet else [[RING_A, 6, 0.35], [RING_B, 4, -0.55]]):
			var g: Array = spec[0]
			var cen := Vector2(rect.position.x + g[0] * w, rect.position.y + g[1] * h)
			var rad := Vector2(g[2] * w, g[3] * h)
			var n: int = spec[1]
			for i in n:
				var a: float = t * spec[2] + TAU * i / n
				var p := cen + Vector2(cos(a) * rad.x, sin(a) * rad.y)
				var front: float = 0.5 + 0.5 * sin(a)   # 1 at the front of the ring (lower on screen)
				var al: float = k * (0.25 + 0.7 * front)
				L.draw_circle(p, 1.6 + 2.6 * front, Color(glow_col, al * 0.35))
				L.draw_circle(p, 0.9 + 1.2 * front, Color(1.0, 1.0, 1.0, al))
	func _draw_lights() -> void:
		var c := _centre()
		var r := _radii()
		var k: float = (0.55 + 0.25 * glow + (0.05 if quiet else 0.2) * sin(t * (0.9 if quiet else 2.0)) + _flash * 0.8) * light_k
		var col := Color(glow_col, clampf(k, 0.0, 1.0))
		# the platform's light rising from under his feet (his shadow sits in the middle of it)
		if not Perf.lite():
			var at := Vector2(c.x, feet_y())
			_light_layer.draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
			if quiet:   # (R3) the element's light POOLED under his feet: softer, closer in, nothing rising up his legs
				Backdrop.soft_glow(_light_layer, Vector2.ZERO, r.x * 0.5 * foot_w, Color(glow_col, 0.3 * clampf(k, 0.0, 1.0)))
				_light_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				Backdrop.soft_glow(_light_layer, Vector2.ZERO, r.x * 0.62 * foot_w, Color(glow_col, 0.5 * clampf(k, 0.0, 1.0)))
				_light_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				Backdrop.soft_glow(_light_layer, at + Vector2(0, -r.y * 0.5), r.x * 0.32 * foot_w, Color(glow_col, 0.22 * clampf(k, 0.0, 1.0)))
		if _pool:
			_draw_v2_lights(c, r, k)
			return
		if _beam:
			var bw := r.x * 2.2
			var bh := bw * _beam.get_height() / _beam.get_width()
			_light_layer.draw_texture_rect(_beam, Rect2(c.x - bw * 0.5, c.y - bh, bw, bh), false, Color(glow_col, 0.35 * k))
		else:
			# the light column: a soft cone fading up from the disc
			var top: float = c.y - size.y * 0.78
			_light_layer.draw_polygon(PackedVector2Array([Vector2(c.x - r.x * 0.9, c.y), Vector2(c.x + r.x * 0.9, c.y), Vector2(c.x + r.x * 0.45, top), Vector2(c.x - r.x * 0.45, top)]),
				PackedColorArray([Color(glow_col, 0.16 * k), Color(glow_col, 0.16 * k), Color(glow_col, 0.0), Color(glow_col, 0.0)]))
		if _lights:
			var w := r.x * 2.0 * 0.98
			var h := w * _lights.get_height() / _lights.get_width()
			_light_layer.draw_texture_rect(_lights, Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h), false, col)
			return
		_light_layer.draw_set_transform(c, 0.0, Vector2(1.0, r.y / r.x))
		# the etched grid: rings and spokes, faint
		for i in 3:
			_light_layer.draw_arc(Vector2.ZERO, r.x * (0.3 + 0.25 * i), 0.0, TAU, 48, Color(glow_col, 0.12 * k), 1.0, true)
		for i in 8:
			var a := TAU * i / 8.0 + t * 0.15
			_light_layer.draw_line(Vector2.ZERO, Vector2.from_angle(a) * r.x * 0.84, Color(glow_col, 0.08 * k), 1.0, true)
		# the rim light and a holographic ring floating above it, slowly turning
		_light_layer.draw_arc(Vector2.ZERO, r.x, 0.0, TAU, 72, Color(glow_col, 0.5 * k), 2.5, true)
		var ring_y: float = -r.x * 0.16 - sin(t * 1.3) * r.x * 0.02
		var a0 := t * 0.6
		for seg in 6:
			var s0 := a0 + TAU * seg / 6.0
			_light_layer.draw_arc(Vector2(0, ring_y), r.x * 0.92, s0, s0 + TAU / 6.0 * 0.7, 16, Color(glow_col, 0.7 * k), 2.0, true)
		# a few specks rising in the column
		for i in 7:
			var ph := fmod(t * 0.25 + i * 0.137, 1.0)
			var px := sin(i * 2.1 + t * 0.7) * r.x * 0.5
			_light_layer.draw_circle(Vector2(px, -ph * r.x * 2.4 / (r.y / r.x)), 1.6, Color(glow_col, (1.0 - ph) * 0.5 * k))
		_light_layer.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# HIS ELEMENT, ALIVE (SETTLED-2026-12-07.md, HEROES PAGE: "idle life in code over her stills"): small code-drawn
# effects around Luna's pose, never a new painting. Electric: crackling arcs and sparks. Ice: frost motes drifting
# down, a twinkle. Fire: embers rising from his feet. Laser: four-point glints on him. Void and Dark: slow motes
# circling in. An ambient loop (Motion.ambient): it runs while the page is in use and parks (the motes go) when the
# page is still, off the screen and in battery saver. burst() = the level-up energy burst: a ring of his element out
# from the platform and sparks rising (in battery saver the ring only).
class HeroAura extends Control:
	var plat                       # HeroStand: where his feet are
	var fig_h := 290.0             # how tall he stands
	var el := "ion"
	var col := Color(0.6, 0.9, 1.0)
	var on := true                 # a hero you do not own stands as a dark shape: no element life
	var t := 0.0
	var _p: Array = []             # [pos, vel, age, life, size, kind]
	var _spawn := 0.0
	var _arc := 0.0                # Electric: the arc on show (seconds left) and its points
	var _arc_pts := PackedVector2Array()
	var _arc_next := 0.6
	var _burst := 0.0              # 1 -> 0
	var _burst_big := false
	var _amb := false              # the ambient loop is stepping (else a burst steps itself)
	var _rng := RandomNumberGenerator.new()
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = add
		set_process(false)
		UIStates.idle(self, _run, _park)
	func set_hero(e: String, own: bool) -> void:
		if e != el:
			_p.clear()
			_arc = 0.0
		el = e
		on = own
		col = Heroes.element_color(e)
		if not on:
			_p.clear()
		queue_redraw()
	func _feet() -> Vector2:
		return Vector2(size.x * 0.5, plat.feet_y() if plat else size.y - 40.0)
	func _run(dt: float) -> void:
		_amb = true
		_step(dt)
	func _park() -> void:
		_amb = false
		_p.clear()   # a still page: no motes frozen in the air
		_arc = 0.0
		queue_redraw()
	func burst(big: bool) -> void:
		_burst = 1.0
		_burst_big = big
		if not Perf.lite():
			var f := _feet()
			for i in (22 if big else 12):
				var a := _rng.randf_range(-PI, 0.0)
				var sp := _rng.randf_range(60.0, 170.0) * (1.3 if big else 1.0)
				_p.append([f + Vector2(_rng.randf_range(-60.0, 60.0), _rng.randf_range(-6.0, 6.0)), Vector2(cos(a) * sp * 0.5, -absf(sin(a)) * sp - 40.0),
					0.0, _rng.randf_range(0.5, 0.9), _rng.randf_range(1.6, 3.0), "burst"])
		UIKit.mo().hold(self)
		set_process(true)
		if plat:
			plat.flash()
	func _process(delta: float) -> void:
		if not _amb:
			_step(delta)   # (the loop is parked: the burst moves itself)
		else:
			_burst = maxf(_burst - delta * 1.5, 0.0)
		if _burst <= 0.0 and (_amb or not _has_burst_sparks()):
			set_process(false)
			UIKit.mo().release(self)
			queue_redraw()
	func _has_burst_sparks() -> bool:
		for q in _p:
			if String(q[5]) == "burst":
				return true
		return false
	func _step(dt: float) -> void:
		t += dt
		if not _amb:
			_burst = maxf(_burst - dt * 1.5, 0.0)
		var f := _feet()
		var mid := f + Vector2(0, -fig_h * 0.5)
		# new motes
		if on and _amb:
			_spawn -= dt
			var every := 0.16
			match el:
				"solar": every = 0.12
				"frost": every = 0.2
				"ion": every = 0.45
				"scavenger": every = 0.3
				_: every = 0.18
			while _spawn <= 0.0 and _p.size() < 40:
				_spawn += every
				_born(f, mid)
		# Electric: a crackling arc now and then
		if on and _amb and el == "scavenger":
			_arc = maxf(_arc - dt, 0.0)
			_arc_next -= dt
			if _arc_next <= 0.0:
				_arc_next = _rng.randf_range(0.5, 1.4)
				_arc = 0.12
				var a := _rng.randf_range(0.0, TAU)
				var p0 := mid + Vector2(cos(a) * 60.0, sin(a) * fig_h * 0.36)
				var p1 := p0 + Vector2(_rng.randf_range(-30.0, 30.0), _rng.randf_range(-36.0, 36.0))
				_arc_pts = PackedVector2Array()
				for k in 6:
					var u := k / 5.0
					var j := 0.0 if k == 0 or k == 5 else _rng.randf_range(-7.0, 7.0)
					var dir := (p1 - p0).normalized()
					_arc_pts.append(p0.lerp(p1, u) + Vector2(-dir.y, dir.x) * j)
		# move them
		var i := 0
		while i < _p.size():
			var q: Array = _p[i]
			q[2] = float(q[2]) + dt
			if float(q[2]) >= float(q[3]):
				_p.remove_at(i)
				continue
			var v: Vector2 = q[1]
			match String(q[5]):
				"ember":
					v.x += sin(t * 3.0 + float(q[4]) * 7.0) * 18.0 * dt
				"orbit":
					var rel: Vector2 = (q[0] as Vector2) - mid
					v = Vector2(-rel.y, rel.x).normalized() * 26.0 - rel * 0.12
				"burst":
					v.y += 60.0 * dt
			q[1] = v
			q[0] = (q[0] as Vector2) + v * dt
			i += 1
		queue_redraw()
	func _born(f: Vector2, mid: Vector2) -> void:
		var w := 70.0
		match el:
			"solar":   # an ember from his feet, rising
				_p.append([f + Vector2(_rng.randf_range(-w, w) * 0.7, _rng.randf_range(-10.0, 4.0)), Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-70.0, -38.0)),
					0.0, _rng.randf_range(1.6, 2.6), _rng.randf_range(1.4, 2.6), "ember"])
			"frost":   # a frost mote drifting down round him
				_p.append([mid + Vector2(_rng.randf_range(-w * 1.2, w * 1.2), _rng.randf_range(-fig_h * 0.55, -fig_h * 0.1)), Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(10.0, 22.0)),
					0.0, _rng.randf_range(2.4, 3.6), _rng.randf_range(1.3, 2.4), "frost"])
			"ion":   # a glint on him
				_p.append([mid + Vector2(_rng.randf_range(-w * 0.8, w * 0.8), _rng.randf_range(-fig_h * 0.4, fig_h * 0.3)), Vector2.ZERO,
					0.0, 0.55, _rng.randf_range(5.0, 8.0), "glint"])
			"scavenger":   # a spark jumping off him
				var a := _rng.randf_range(0.0, TAU)
				_p.append([mid + Vector2(cos(a) * 46.0, sin(a) * fig_h * 0.34), Vector2(cos(a), sin(a)) * _rng.randf_range(30.0, 70.0),
					0.0, _rng.randf_range(0.25, 0.45), _rng.randf_range(1.2, 2.0), "spark"])
			_:   # Void, Dark: motes circling in
				var a2 := _rng.randf_range(0.0, TAU)
				_p.append([mid + Vector2(cos(a2) * _rng.randf_range(70.0, 100.0), sin(a2) * fig_h * 0.4), Vector2.ZERO,
					0.0, _rng.randf_range(2.5, 3.5), _rng.randf_range(1.6, 2.8), "orbit"])
	func _draw() -> void:
		var f := _feet()
		# the burst: a ring of his element running out over the platform, a soft column of light on him
		if _burst > 0.0:
			var u := 1.0 - _burst
			var rr := lerpf(30.0, 210.0 if _burst_big else 170.0, 1.0 - pow(1.0 - u, 3.0))
			draw_set_transform(f, 0.0, Vector2(1.0, 0.3))
			draw_arc(Vector2.ZERO, rr, 0.0, TAU, 64, Color(col, 0.85 * _burst), 5.0 if _burst_big else 3.5, true)
			draw_arc(Vector2.ZERO, rr * 0.8, 0.0, TAU, 56, Color(Color.WHITE, 0.4 * _burst), 2.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if not Perf.lite():
				Backdrop.soft_glow(self, f + Vector2(0, -fig_h * 0.45), fig_h * 0.55, Color(col, 0.32 * _burst))
		for q in _p:
			var p: Vector2 = q[0]
			var k: float = float(q[2]) / float(q[3])
			var a: float = sin(k * PI)   # in, then out
			var s: float = q[4]
			match String(q[5]):
				"ember":
					var ec := col.lerp(Color(1.0, 0.85, 0.4), 1.0 - k)
					draw_circle(p, s * 2.4, Color(ec, 0.18 * a))
					draw_circle(p, s * (1.0 - 0.5 * k), Color(ec, 0.9 * a))
				"frost":
					draw_circle(p, s * 2.2, Color(col, 0.16 * a))
					draw_circle(p, s, Color(0.9, 0.97, 1.0, 0.75 * a * (0.7 + 0.3 * sin(t * 6.0 + s * 9.0))))
				"glint":
					var gl := s * a
					draw_line(p - Vector2(gl, 0), p + Vector2(gl, 0), Color(1, 1, 1, 0.85 * a), 1.4, true)
					draw_line(p - Vector2(0, gl * 1.3), p + Vector2(0, gl * 1.3), Color(1, 1, 1, 0.85 * a), 1.4, true)
					draw_circle(p, 2.6 * a, Color(col, 0.6 * a))
				"spark", "burst":
					var v: Vector2 = q[1]
					var tail := v.normalized() * minf(v.length() * 0.05, 9.0)
					draw_line(p - tail, p, Color(col, 0.9 * (1.0 - k)), s, true)
					draw_circle(p, s * 0.8, Color(1, 1, 1, 0.8 * (1.0 - k)))
				_:
					draw_circle(p, s * 2.6, Color(col, 0.14 * a))
					draw_circle(p, s, Color(col.lerp(Color.WHITE, 0.4), 0.7 * a))
		if _arc > 0.0 and _arc_pts.size() > 1:
			var aa: float = _arc / 0.12
			draw_polyline(_arc_pts, Color(col, 0.55 * aa), 4.0, true)
			draw_polyline(_arc_pts, Color(1, 1, 1, 0.9 * aa), 1.5, true)

# dev capture hook (tools/dev/capture.gd CAP_CALL="_dbg_swivel|0.8"): turn the showcase hero
func _dbg_swivel(v: String) -> void:
	if _showcase:
		_showcase.swivel = float(v)
		_showcase._idle = -999.0
		_showcase._hint = 0.0


# WEAPONS screen (Rudy, dev186): tapping the weapon tile opens your weapon inventory, a card
# per weapon you own (picture, name, element, level, rarity), grouped by element, tap to
# equip. The old CHOOSE grid under the hero is gone.
# The STAR MAP (Rudy, 2026-11-06: the talent map as a galactic chart, not a list). The forty
# nodes are stars along a winding route through four sectors of space; bought stars shine in
# their sector's colour, the next one pulses cyan, the rest wait dim; every 10th node is a star
# SYSTEM (the card node). Tap a star to read it; the panel below buys the next one. Everything
# is drawn in code today; Luna's pieces replace the code stars and nebulae when they land
# (talents/node_dim|lit|next.png, system_dim|lit|next.png, nebula_0..3.png; LUNA-BRIEF-talent-map.md).
class StarMap extends Control:
	const SECTOR_H := 540.0
	const TOP := 54.0
	const STEP := 46.0
	const BLEND := 260.0   # the gradient between two constellations' skies
	# four CONSTELLATIONS of ten stars (Rudy): each a figure from the game, charted star by star
	# in the order the lines are drawn; the tenth star is the figure's key point and the card
	const SECTORS := [
		{"name": "THE RIFLE",       "col": Color(0.2, 0.85, 1.0),  "lore": "Every cadet of the Guard learns to shoot before learning to fly."},
		{"name": "THE SENTRY",      "col": Color(0.45, 1.0, 0.5),  "lore": "The first gun on the deck. It never sleeps."},
		{"name": "THE HIVE MOTHER", "col": Color(0.75, 0.5, 1.0),  "lore": "Charted the night she first came out of the dark."},
		{"name": "THE DOME",        "col": Color(1.0, 0.8, 0.3),   "lore": "Home. Everything the Guard has ever defended."},
	]
	# the ten stars of each figure, as shares of the sector's box, in charting order
	const SHAPES := [
		[Vector2(0.10, 0.80), Vector2(0.20, 0.72), Vector2(0.25, 0.88), Vector2(0.31, 0.67), Vector2(0.42, 0.61), Vector2(0.52, 0.56), Vector2(0.63, 0.50), Vector2(0.74, 0.44), Vector2(0.84, 0.38), Vector2(0.92, 0.28)],
		[Vector2(0.30, 0.88), Vector2(0.50, 0.93), Vector2(0.70, 0.88), Vector2(0.53, 0.76), Vector2(0.50, 0.62), Vector2(0.38, 0.52), Vector2(0.62, 0.52), Vector2(0.46, 0.38), Vector2(0.60, 0.26), Vector2(0.70, 0.12)],
		[Vector2(0.50, 0.92), Vector2(0.50, 0.76), Vector2(0.34, 0.66), Vector2(0.12, 0.54), Vector2(0.38, 0.54), Vector2(0.62, 0.54), Vector2(0.88, 0.54), Vector2(0.66, 0.66), Vector2(0.50, 0.42), Vector2(0.50, 0.22)],
		[Vector2(0.08, 0.84), Vector2(0.27, 0.86), Vector2(0.46, 0.86), Vector2(0.65, 0.86), Vector2(0.86, 0.84), Vector2(0.82, 0.62), Vector2(0.70, 0.42), Vector2(0.50, 0.32), Vector2(0.28, 0.42), Vector2(0.50, 0.12)],
	]
	var have := 0
	var nxt := 1
	var picked := 1
	var map_w := 480.0
	var t := 0.0
	var _dots: Array = []
	var _tex := {}

	func _init(width: float) -> void:
		map_w = width
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		for i in 240:
			_dots.append({"pos": Vector2(rng.randf() * width, rng.randf() * (TOP + SECTOR_H * 4.0 + 80.0)), "r": rng.randf_range(0.6, 1.8), "ph": rng.randf() * TAU})
		for n in ["node_dim", "node_lit", "node_next", "system_dim", "system_lit", "system_next"]:
			if ResourceLoader.exists("res://talents/%s.png" % n):
				_tex[n] = load("res://talents/%s.png" % n)
		for s in 4:
			if ResourceLoader.exists("res://talents/nebula_%d.png" % s):
				_tex["nebula_%d" % s] = load("res://talents/nebula_%d.png" % s)
		custom_minimum_size = Vector2(0, TOP + SECTOR_H * 4.0 + 80.0)
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	# where star n (1-based) sits: its constellation's figure, scaled into the sector's box
	static func node_pos(n: int, width: float) -> Vector2:
		var s: int = clampi((n - 1) / 10, 0, 3)
		var i: int = (n - 1) % 10
		var pt: Vector2 = SHAPES[s][i]
		# shares of the WHOLE sector box, the same frame Luna painted the figure lines in
		# (LUNA-BRIEF-talent-map.md), so her ghost figures pass through the stars
		return Vector2(pt.x * width, TOP + s * SECTOR_H + pt.y * SECTOR_H)

	static func sector_of(n: int) -> int:
		return clampi((n - 1) / 10, 0, 3)

	func _draw() -> void:
		var w := map_w
		# space: each constellation's sky in its own dark tint, and between two constellations a
		# long gradient from one tint into the next (Rudy: no dividing lines, a seamless blend)
		var H: float = TOP + SECTOR_H * 4.0 + 80.0
		var skies: Array = []
		for s in 4:
			var col: Color = SECTORS[s].col
			skies.append(Color(0.012 + 0.02 * col.r, 0.014 + 0.02 * col.g, 0.03 + 0.035 * col.b))
		draw_rect(Rect2(0, 0, w, H), skies[0])
		for s in range(1, 4):
			var yb: float = TOP + s * SECTOR_H   # the boundary
			var y1: float = yb - BLEND * 0.5
			var y2: float = yb + BLEND * 0.5
			draw_polygon(PackedVector2Array([Vector2(0, y1), Vector2(w, y1), Vector2(w, y2), Vector2(0, y2)]),
				PackedColorArray([skies[s - 1], skies[s - 1], skies[s], skies[s]]))
			draw_rect(Rect2(0, y2, w, H - y2), skies[s])
		for s in 4:
			var col: Color = SECTORS[s].col
			var y0: float = TOP + s * SECTOR_H
			if _tex.has("nebula_%d" % s):
				# Luna's sky exactly over the sector box (her figure lines meet the stars there); it
				# fades to black at its edges, and the gradient underneath carries the blend
				draw_texture_rect(_tex["nebula_%d" % s], Rect2(0, y0, w, SECTOR_H), false, Color(1, 1, 1, 0.95))
			else:
				Backdrop.soft_glow(self, Vector2(w * (0.28 + 0.44 * (s % 2)), y0 + SECTOR_H * 0.42), w * 0.6, Color(col, 0.16))
				Backdrop.soft_glow(self, Vector2(w * (0.7 - 0.4 * (s % 2)), y0 + SECTOR_H * 0.8), w * 0.35, Color(col.lerp(Color(1, 0.6, 0.9), 0.4), 0.1))
		for d in _dots:
			draw_circle(d.pos, float(d.r), Color(1, 1, 1, 0.3 + 0.35 * (0.5 + 0.5 * sin(t * 1.4 + float(d.ph)))))
		# the figure lines: charted (gold), the next leg (cyan, dashes travelling), the legs ahead
		# (faint dots); between two constellations a long faint jump
		for n in range(1, Talents.SIZE):
			var a := node_pos(n, w)
			var b := node_pos(n + 1, w)
			if n % 10 == 0:
				var L := a.distance_to(b)
				var k := 0.0
				while k < L:
					draw_circle(a.lerp(b, k / L), 1.0, Color(UIKit.GOLD if n < have else Color(0.7, 0.78, 0.95), 0.22))
					k += 14.0
				continue
			if n < have:
				draw_line(a, b, Color(UIKit.GOLD, 0.18), 6.0, true)
				draw_line(a, b, Color(UIKit.GOLD, 0.85), 2.0, true)
			elif n == have:
				var dir := (b - a).normalized()
				var L := a.distance_to(b)
				var off := fmod(t * 40.0, 16.0)
				var x := off
				while x < L:
					draw_line(a + dir * x, a + dir * minf(x + 8.0, L), Color(UIKit.CYAN, 0.9), 2.0, true)
					x += 16.0
			else:
				var L := a.distance_to(b)
				var k := 0.0
				while k < L:
					draw_circle(a.lerp(b, k / L), 1.2, Color(0.7, 0.78, 0.95, 0.28))
					k += 9.0
		# the stars
		for n in range(1, Talents.SIZE + 1):
			var p := node_pos(n, w)
			var c := Talents.node(n)
			var system: bool = String(c.card) != ""
			var scol: Color = SECTORS[sector_of(n)].col
			var pulse: float = 0.5 + 0.5 * sin(t * 3.0 + float(n))
			if n <= have:
				_star(p, 30.0 if system else 20.0, scol, 1.0, "system_lit" if system else "node_lit", system)
			elif n == nxt:
				_star(p, (30.0 if system else 20.0) * (1.0 + 0.08 * pulse), UIKit.CYAN, 0.8 + 0.2 * pulse, "system_next" if system else "node_next", system)
				draw_arc(p, (24.0 if system else 16.0) + 4.0 * pulse, 0.0, TAU, 40, Color(UIKit.CYAN, 0.5 + 0.4 * pulse), 1.5, true)
			else:
				_star(p, 24.0 if system else 14.0, Color(0.55, 0.6, 0.75), 0.5, "system_dim" if system else "node_dim", system)
			if n == picked:
				draw_arc(p, (28.0 if system else 19.0), 0.0, TAU, 40, Color(1, 1, 1, 0.85), 1.5, true)

	# a star: Luna's piece when it exists, else a glow, a four-point star and a bright core;
	# a star SYSTEM adds a planet ring
	func _star(p: Vector2, px: float, col: Color, a: float, tex_name: String, system: bool) -> void:
		if _tex.has(tex_name):
			var tx: Texture2D = _tex[tex_name]
			# Luna's white star takes the constellation's tint once charted (lit), stays white while next
			var tint: Color = col.lerp(Color.WHITE, 0.35) if tex_name.ends_with("_lit") else Color.WHITE
			draw_texture_rect(tx, Rect2(p - Vector2(px, px), Vector2(px, px) * 2.0), false, Color(tint, a))
			return
		var r: float = px * 0.5
		Backdrop.soft_glow(self, p, r * 3.0, Color(col, a * 0.45))
		if system:
			draw_set_transform(p, -0.5, Vector2(1.0, 0.38))
			draw_arc(Vector2.ZERO, r * 1.7, 0.0, TAU, 48, Color(col.lerp(Color.WHITE, 0.3), a * 0.8), 1.5, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_circle(p, r * 0.75, Color(col.lerp(Color.BLACK, 0.35), a))
			draw_circle(p, r * 0.75, Color(col.lerp(Color.WHITE, 0.4), a * 0.5))
			draw_circle(p + Vector2(-r * 0.25, -r * 0.25), r * 0.3, Color(1, 1, 1, a * 0.6))
			return
		var pts := PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.28, -r * 0.28), p + Vector2(r, 0), p + Vector2(r * 0.28, r * 0.28),
			p + Vector2(0, r), p + Vector2(-r * 0.28, r * 0.28), p + Vector2(-r, 0), p + Vector2(-r * 0.28, -r * 0.28)])
		draw_colored_polygon(pts, Color(col.lerp(Color.WHITE, 0.45), a))
		draw_circle(p, r * 0.3, Color(1, 1, 1, a))

var _talent_btn: Button

func _talents_screen() -> void:
	var layer := ColorRect.new()
	layer.color = Color(0.008, 0.01, 0.03, 1.0)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	var data := _read()
	var have := Talents.count(data)
	var nxt := Talents.next(data)
	var w := size.x
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 0)
	layer.add_child(page)
	# header
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var back := UIKit.ghost_button("Back", 12)
	back.custom_minimum_size = UIKit.BACK_SIZE
	back.pressed.connect(func(): UIKit.close_sheet(layer))
	head.add_child(back)
	var title := UIKit.popup_title("STAR MAP  ·  %d / %d" % [have, Talents.SIZE])
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(70, 0)
	head.add_child(spacer)
	var hp := UIKit.panel(6)
	hp.add_child(head)
	page.add_child(hp)
	# the chart
	var sc := KineticScroll.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var map := StarMap.new(w)
	map.have = have
	map.nxt = nxt
	map.picked = mini(nxt, Talents.SIZE)
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.set_content(map)
	page.add_child(sc)
	# the detail panel: the star picked (the next one at first) and the one button
	var dp := UIKit.panel(10)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 4)
	var dname := UIKit.label("", 14, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var dtext := UIKit.label("", 12, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	dtext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dtext.custom_minimum_size = Vector2(0, 48)
	dv.add_child(dname)
	dv.add_child(dtext)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var why := Talents.why_not(data)
	var buy := UIKit.gold_button(("CHART STAR %d  ·  %s" % [nxt, Talents.cost_text(nxt)]) if why == "" else (why if nxt <= Talents.SIZE else "Map complete"), 15)
	buy.custom_minimum_size = Vector2(0, 46)
	buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy.disabled = why != ""
	buy.pressed.connect(func():
		var d2 := _read()
		var err := Talents.buy(d2)
		if err != "":
			_toast(err)
			return
		_write_data(d2)
		coins = int(d2.get("coins", 0))
		Sfx.play("upgrade")
		Progress.bump("upgrades")
		var bought := Talents.count(d2)
		_toast("Star %d charted: %s" % [bought, Talents.text(bought)])
		layer.queue_free()
		_paint_hero()
		_talents_screen())
	row.add_child(buy)
	dv.add_child(row)
	dp.add_child(dv)
	page.add_child(dp)
	var show := func(n: int):
		map.picked = n
		var c := Talents.node(n)
		var state := "charted" if n <= have else ("next" if n == nxt else "ahead")
		dname.text = "STAR %d  ·  %s  ·  %s" % [n, String(StarMap.SECTORS[StarMap.sector_of(n)].name).capitalize(), state]
		dtext.text = "%s\n%s%s" % [Talents.text(n), Talents.cost_text(n), "" if n <= have else "  ·  pilot Lv.%d" % Talents.door(n)]
		if String(c.card) != "":
			dtext.text += "\n%s: %s" % [Cards.CARDS[c.card].name, Cards.CARDS[c.card].desc]
	# a tap target and a tag under every star, and a name over every sector
	for n in range(1, Talents.SIZE + 1):
		var p := StarMap.node_pos(n, w)
		var c := Talents.node(n)
		var b := Button.new()
		b.flat = true
		b.position = p - Vector2(24, 24)
		b.size = Vector2(48, 48)
		b.focus_mode = Control.FOCUS_NONE
		var nn: int = n
		b.pressed.connect(func(): show.call(nn))
		map.add_child(b)
		var tag := UIKit.label("%s %s" % [c.tag, Talents.bonus_text(n)], 9, UIKit.GOLD if n <= have else (UIKit.CYAN if n == nxt else UIKit.MUTED), HORIZONTAL_ALIGNMENT_CENTER)
		tag.position = p + Vector2(-44, (16.0 if String(c.card) == "" else 22.0) + (6.0 if n == nxt else 0.0))   # the next star wears a ring: its tag sits under it
		tag.position.x = clampf(tag.position.x, 4.0, w - 92.0)   # a tag beside the screen edge was cut ("CARD +6 p")
		tag.size = Vector2(88, 14)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map.add_child(tag)
	for s in 4:
		var sl := UIKit.label(String(StarMap.SECTORS[s].name), 12, StarMap.SECTORS[s].col, HORIZONTAL_ALIGNMENT_CENTER)
		sl.position = Vector2(0, StarMap.TOP + s * StarMap.SECTOR_H + 14.0)
		sl.size = Vector2(w, 16)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map.add_child(sl)
		var sub := UIKit.label(String(StarMap.SECTORS[s].lore), 9, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		sub.position = Vector2(0, StarMap.TOP + s * StarMap.SECTOR_H + 32.0)
		sub.size = Vector2(w, 12)
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map.add_child(sub)
	show.call(mini(nxt, Talents.SIZE))
	# open on the next star
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_to(maxf(0.0, StarMap.node_pos(mini(nxt, Talents.SIZE), w).y - size.y * 0.38), false)

func _weapons_screen(old: Control = null) -> void:
	# THE WEAPON PAGE in three bands, one subject each (SETTLED-2026-12-07.md "WEAPON PAGE"): the STAGE (about 40% of
	# the screen, fixed, never scrolling: the weapon large and hovering, the shot name as its caption), the SOCKETS (his
	# chip slots as one quiet row) and the TRACK (Lv.5 ... 30, then the Specialty, in the state language, with ONE panel
	# under it for the tapped step). ATK and the price sit over the one gold UPGRADE at the thumb. Mastery waits behind a
	# small icon in the stage's corner; how it fires behind the caption.
	var layer := ColorRect.new()
	layer.color = Color(0.027, 0.047, 0.094, 1.0)   # opaque: the Heroes page must not show through (review 2026-12-02)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)
	UIKit.surface(layer, Color(Heroes.element_color(_hero_el()), 0.6), "page", Vector2(0.5, 0.0))   # the page body is lit in his element (rule 7)
	Hints.show(self, ["weapon"])
	# NEW steps (WeaponSteps.news): opening the page is seeing them. Their nodes keep the chip for this visit
	# (the page is rebuilt after every upgrade); the Weapon tile's chip goes at once.
	if old == null:
		_ws_new = []
		_wt_pick = -1
	var fresh: Array = _weapon_news()
	for k in fresh:
		if not _ws_new.has(k):
			_ws_new.append(k)
		Unlocks.opened({}, WeaponSteps.NEW_CAT, String(k))
	if _slot_tiles.has("Weapon"):
		UIKit.unpin_new(_slot_tiles["Weapon"])
	var eq: String = gear.equipped["Weapon"]
	var hid := _hero_id()
	var eq_el: String = _hero_el()
	var eq_cls := GearData.weapon_class(eq)
	var el_col := Heroes.element_color(eq_el)
	var sdata := _read()
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 18)
	layer.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	# ---- the top line: back, the weapon s name, its element, its level
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var back := UIKit.ghost_button("Back", 12)
	back.custom_minimum_size = UIKit.BACK_SIZE
	layer.set_meta("back", func(): UIKit.close_sheet(layer))   # the phone's Back: a drawer on the page first, then the page (app_guard.gd; night round 4)
	back.pressed.connect(func(): UIKit.close_sheet(layer))
	head.add_child(back)
	var nm := UIKit.title(GearData.weapon_name(eq, hid), 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	head.add_child(nm)
	var eli := TextureRect.new()
	eli.texture = UIKit.element_icon(eq_el)
	eli.custom_minimum_size = Vector2(24, 24)
	eli.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	eli.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(eli)
	var lv_chip := UIKit.chip("Lv.%d" % _lvl(eq), GearData.rarity_color(GearData.rarity(gear, eq)))
	head.add_child(lv_chip)
	if _ws_fx == "upgrade":   # the new level punches in
		lv_chip.pivot_offset = Vector2(24, 12)
		lv_chip.scale = Vector2(1.35, 1.35)
		Motion.to(lv_chip, "scale", Vector2.ONE, Motion.POP)
	v.add_child(head)
	# ---- BAND 1, THE STAGE: about 40% of the page, fixed (it never scrolls away); HIS weapon big, from the side
	var page_h := size.y if size.y > 200.0 else 960.0
	var ws := WeaponShow.new()
	ws.name = "WeaponStage"
	ws.idle = true   # a gentle hover and a light sweep every few seconds (an ambient loop: parks in Battery saver)
	ws.custom_minimum_size = Vector2(0, roundf(clampf(page_h - 520.0, page_h * 0.4, page_h * 0.45)))
	ws.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ws.tex = _stage_pic(hid, _lvl(eq))
	ws.twin = _side_twice(hid)
	ws.col = el_col
	if _ws_fx == "swap":   # a weapon just came to hand: it fades in
		ws.intro = 1.0
		ws._cool = 0.18
	elif _ws_fx == "upgrade" and not Motion.reduced:   # (review of w1_prep: under Reduce motion no line of light runs across the picture; the glow in his colour is the answer)
		ws.sweep = 0.0
	if _chip_pop >= 0:   # a chip just went in: the next shot is the one that shows it
		ws._n = 3
		ws._cool = 0.4
	if LIVE_ON_PAGE:
		ws.shot = Shots.shape_of(Heroes.style_of(hid), eq_cls)   # the live firing preview: his real shots at a hologram target
	ws.element = Heroes.style_of(hid)
	for cid in Chips.fitted(sdata, hid, eq_cls, _lvl(eq)):
		if String(cid) != "":
			ws.chip_cols.append(Chips.color(String(cid)))
			ws.chip_ids.append(String(cid))
	var try_b := _try_button()   # the real fight in a small window, with what is fitted now
	try_b.position = Vector2(10, 10)
	try_b.pressed.connect(func(): _try_window(layer, hid, eq, Chips.fitted(_read(), hid, eq_cls, _lvl(eq))))
	ws.add_child(try_b)
	# Mastery: a small icon in the stage's other corner (its drawer keeps mastery, the cap line and Reset)
	var mkey := Arsenal.key(hid, eq_cls)
	var mb := UIKit.ghost_button("%d/%d" % [Mastery.level(sdata, mkey), Mastery.track(mkey).size()], 12)
	mb.name = "MasteryButton"
	mb.icon = UIKit.ic("ic_rank", "st_atk")
	mb.add_theme_constant_override("icon_max_width", 16)
	mb.add_theme_constant_override("h_separation", 5)
	mb.custom_minimum_size = Vector2(70, 34)
	UIKit.tap_tall(mb, 44.0, 34.0)   # a 44 px finger area, drawn 34 like Preview
	UIKit.dot(mb, Mastery.ready(sdata, mkey))
	mb.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mb.offset_left = -80.0
	mb.offset_right = -10.0
	mb.offset_top = 10.0
	mb.offset_bottom = 54.0
	mb.pressed.connect(func(): _weapon_info(layer, hid, eq))
	ws.add_child(mb)
	# the caption: what it fires (Rudy: plain words, not tags); a tap opens how it fires
	var cap_row := HBoxContainer.new()
	cap_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cap_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_row.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cap_row.offset_top = -60.0
	cap_row.offset_bottom = -12.0
	cap_row.add_child(_fire_caption(layer, hid, eq, eq_cls, el_col))
	ws.add_child(cap_row)
	v.add_child(ws)
	# bands 2 and 3 scroll when the phone is short (the stage and UPGRADE stay put): a rebuild (after UPGRADE, a chip
	# in or out, a mastery step) keeps where the player had scrolled to, so the cross-fade does not jump
	var mid := KineticScroll.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)
	layer.set_meta("mid", mid)
	var keep_y := 0.0
	if old != null and is_instance_valid(old) and old.has_meta("mid"):
		var om: Variant = old.get_meta("mid")
		if is_instance_valid(om) and om is KineticScroll:
			keep_y = (om as KineticScroll).scroll_y
	if keep_y > 0.0:
		mid.scroll_to(keep_y, false)   # (the place waits until the new page is tall enough to hold it)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.set_content(body)
	# ---- BAND 2, THE SOCKETS: his chip slots, one quiet row (the same sockets as before)
	body.add_child(_chip_sockets(layer, hid, eq))
	# ---- BAND 3, THE TRACK: every level step and the Specialty, one panel under it for the tapped one
	var track_card := _weapon_track(layer, hid, eq, eq_cls, el_col, sdata)
	body.add_child(track_card)
	# ---- the foot: how strong it is and what the next level costs, over the one gold button
	var foot := HBoxContainer.new()
	foot.name = "WeaponFoot"
	foot.add_theme_constant_override("separation", 6)
	# THE ONE PRICE PATTERN (tab_kit.gd "price"; audit finding 1): the gain on the line above ("ATK +6% → +12%"), the
	# parts as pills beside it (a tick when met, red have/need when short), the gold button = UPGRADE + coin + number
	var up_lv := _lvl(eq)
	var up_cap := GearData.level_cap(GearData.rarity(gear, eq))
	var can_grow: bool = up_lv < GearData.MAX_LEVEL and up_lv < up_cap
	var atk := UIKit.iconed(UIKit.ic("st_atk"), "ATK %s" % _stat_text("Weapon", up_lv), 14, UIKit.TEXT)
	atk.name = "Atk"
	atk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var atk_l: Label = atk.get_child(atk.get_child_count() - 1)
	atk_l.add_theme_font_override("font", UIKit.title_font())
	foot.add_child(atk)
	if can_grow:
		foot.add_child(UIKit.label(TabKit.ARROW, 13, UIKit.SOFT))
		var gets_l := UIKit.title(_stat_text("Weapon", up_lv + 1), 14, TabKit.GOOD)
		gets_l.name = "Gets"
		gets_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		foot.add_child(gets_l)
	if _ws_fx == "upgrade":
		# THE UPGRADE'S ANSWER (audit finding 10; the Lab's and the Base's shared answer, TabKit.upgrade_value): "ATK +60%"
		# counts up from the old level's and the gain rises off it in green; the picture gives one short pulse of light
		# in his element's colour (WeaponShow.glow). Battery saver: none of it. Reduce motion: the number just changes.
		TabKit.upgrade_value(atk_l, "ATK %s" % _stat_text("Weapon", maxi(up_lv - 1, 0)), "ATK %s" % _stat_text("Weapon", up_lv))
		if not Perf.lite():
			ws.glow = 1.0
			ws.set_process(true)
	# does his element help on the stage picked on Home (Heroes.element_mult): his element's icon and Strong here (no
	# weak pill since 2026-12-07), a tap explains it in two lines (Rudy 2026-12-03: a plain "STRONG HERE" chip beside ATK read as part
	# of the attack number and could not be tapped)
	var st_stage := int(sdata.get("selected_stage", sdata.get("stage_unlocked", 1)))
	var st_mult := Heroes.element_mult(eq_el, st_stage)
	var sp: Button = null
	var sp_small: Button = null
	if st_mult > 1.0:   # (only the bonus shows: no weak pill since 2026-12-07, SETTLED-2026-12-07.md)
		var sp_col: Color = ElementsChart.GREEN
		sp = ElementsChart.pill_button(eq_el, "Strong here", sp_col)
		sp.name = "ElementHere"
		sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sp.pressed.connect(func(): ElementsChart.show_one(self, eq_el, st_stage))
		foot.add_child(sp)
		if _chip_note != "":   # while the chip note shows, the pill is just its icon, so the row stays inside the page
			sp_small = ElementsChart.pill_button(eq_el, "", sp_col)
			sp_small.name = "ElementHereSmall"
			sp_small.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_hide_empty_labels(sp_small)   # the icon alone, centred
			sp_small.pressed.connect(func(): ElementsChart.show_one(self, eq_el, st_stage))
			foot.add_child(sp_small)
			sp.visible = false
	if _chip_note != "":   # a chip just went in or came out: say so once, beside the numbers
		var cn := UIKit.label(_chip_note, 13, Color(0.5, 1.0, 0.6) if _chip_note.begins_with("+") else UIKit.MUTED)
		cn.name = "ChipNote"
		# never wider than the room left: a long chip name ends in "..." instead of pushing the price off the screen
		cn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cn.custom_minimum_size.x = 0.0
		cn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cn.size_flags_stretch_ratio = 100.0
		foot.add_child(cn)
		var ct := cn.create_tween()
		ct.tween_interval(1.4)
		ct.tween_property(cn, "modulate:a", 0.0, 0.6)
		ct.tween_callback(func():   # its room comes back, and the pill its words
			cn.queue_free()
			if sp_small != null and is_instance_valid(sp_small):
				sp_small.queue_free()
			if sp != null and is_instance_valid(sp):
				sp.visible = true
				UIKit.swap_in(sp))
		_chip_note = ""
	var foot_sp := Control.new()
	foot_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(foot_sp)
	# value before spending (SETTLED 7 Dec, grammar addendum): the line above says what he has and what he gets
	var ub: Button
	if up_lv >= GearData.MAX_LEVEL:
		ub = UIKit.ghost_button("MAX LEVEL", 15)
		ub.custom_minimum_size = Vector2(0, 56)
		ub.disabled = true
	elif up_lv >= up_cap:
		# AT THE CAP (audit finding 10: it was a dead grey bar "Lv.10 cap · ascend Rook"): the line says why, and the
		# bar is a real second-rank button that opens the hero's own ASCEND sheet (the weapon's cap follows his stars)
		var cap_l := UIKit.label("Lv.%d is its cap" % up_cap, 12, UIKit.SOFT)
		cap_l.name = "CapLine"
		cap_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		foot.add_child(cap_l)
		ub = UIKit.teal_button("ASCEND %s" % String(Heroes.ROSTER[hid].name).to_upper(), 16)
		ub.add_theme_font_override("font", UIKit.title_font())
		ub.custom_minimum_size = Vector2(0, 56)
		ub.set_meta("cap_go", true)
	else:   # what it asks for besides coins: a pill each (a tick when met, red have/need when short; a tap: where to find it)
		var needs: Dictionary = Materials.weapon_need(up_lv, eq_el)   # (its line only since 2026-12-04)
		if not needs.is_empty():
			var pills := TabKit.price_pills(sdata, needs, DevTools.on)
			pills.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			foot.add_child(pills)
		var wprice := _wpn_price(up_lv)
		ub = TabKit.price_btn("UPGRADE", wprice, false, coins < wprice and not DevTools.on)
		ub.disabled = _upgrade_off()   # from the wallet now (it copied the Heroes page's button, stale after a mastery step or a chip was bought)
	v.add_child(foot)
	ub.name = "UpgradeGo"
	_tag(ub, "CatchUp", "Catch-up", TAG_CATCHUP, up_lv < up_cap and Heroes.catch_up(hero, hid))   # its levels at the catch-up price (LONGEVITY-MAP.md 4b)
	layer.set_meta("up_btn", ub)
	ub.pressed.connect(func():
		if ub.has_meta("cap_go"):   # at the cap: the weapon page gives way to his ASCEND sheet
			Sfx.play("tap")
			UIKit.close_sheet(layer)
			_level_sheet()
			return
		var item_was: String = gear.equipped["Weapon"]
		var ms_was := Chips.slots(_lvl(item_was))
		var lv_was := _lvl(item_was)
		await _on_upgrade_pressed()
		if _lvl(item_was) > lv_was:
			_ws_fx = "upgrade"
			_wt_pick = -1   # the track's panel moves on to the new next step
		_weapons_screen(layer)
		var ms_is := Chips.slots(_lvl(item_was))
		if ms_is > ms_was:   # a chip slot opened, and the weapon s own chip for it
			var own_new: String = Chips.OWN[ms_is - 1]
			var also_chip := not Chips.slot_open(lv_was, Chips.CHIP_SLOT) and Chips.slot_open(_lvl(item_was), Chips.CHIP_SLOT)   # (the round chip slot opens too: only when several levels come at once, it is at Lv.5 since decision 10.h)
			Moment.show(self, {"title": "CHIP SLOT %d" % ms_is,
				"text": "%s Lv.%d. New chip: %s. %s%s" % [GearData.weapon_name(item_was, _hero_id()), int(Chips.SLOT_LEVELS[ms_is - 1]), Chips.chip_name(own_new, _hero_id(), item_was), Chips.text(own_new, _hero_id(), item_was),
					"\nPlus a slot for any chip." if also_chip else ""], "tex": _side_pic(_hero_id()),
				"col": Chips.color(own_new), "chip": "NEW SLOT", "go_text": "GOT IT"})
		elif not Chips.slot_open(lv_was, Chips.CHIP_SLOT) and Chips.slot_open(_lvl(item_was), Chips.CHIP_SLOT):
			# THE ROUND SOCKET BY ITSELF (decision 10.h: weapon Lv.5, it came with the first own slot at Lv.10 before)
			Moment.show(self, {"title": "CHIP SLOT", "text": "%s Lv.%d. A slot for any chip you buy." % [GearData.weapon_name(item_was, _hero_id()), Chips.CHIP_SLOT_LEVEL],
				"tex": _side_pic(_hero_id()), "col": UIKit.CYAN, "chip": "NEW SLOT", "go_text": "GOT IT"}))
	v.add_child(ub)
	_ws_fx = ""
	UIKit.cross_fade(old, layer)   # the rebuilt page fades in over the old one: what changed cross-fades, the rest never flickers
	# THE SPECIALTY EARNED (once: its NEW key is fresh on this visit): a moment with its picture, then its node lights up
	if fresh.has(WeaponSteps.new_key(hid, 0)) and not Arsenal.special(hid).is_empty():
		var spd: Dictionary = Arsenal.special(hid)
		var spt := _spec_pic(hid)
		var mom := Moment.show(self, {"title": "SPECIALTY UNLOCKED", "text": "%s. %s." % [String(spd.get("name", "")), String(spd.get("text", ""))],
			"tex": spt if spt != null else _side_pic(hid), "col": Chips.color(Chips.SPECIAL), "chip": "LEGENDARY", "go_text": "GOT IT"})
		var tr: Variant = track_card.get_meta("track", null)
		if mom != null and tr is WeaponTrack:
			mom.tree_exited.connect((tr as WeaponTrack).light_up)

# a sheet that slides over the lower part of the weapon page (a child of it, so it goes when the page does)
# (phase 4) the house drawer, UIKit.sheet_frame, no longer a hand copy of it: the same springs, finger, frost and
# soft shadow as every drawer. A drawer replacing another in place (`replaces`, slide false) keeps its frozen blur.
func _weapon_sheet(wlayer: Control, slide: bool = true, replaces: Control = null) -> VBoxContainer:
	var fr := UIKit.sheet_frame(wlayer, Callable(), UIKit.SURF_NONE, {"name": "WeaponSheet", "z": 5, "dim": 0.45, "pad": 16, "top": 8,
		"rise": slide, "replaces": replaces})   # (z 5: over the weapon tiles and their level pills)
	var v: VBoxContainer = fr.body
	v.add_theme_constant_override("separation", 10)
	return v

# what the Mastery icon opens: its mastery, the level cap, the reset (SETTLED 7 Dec: how it fires went behind the stage's
# caption, the Lv.5 / 15 / 25 steps onto the track)
func _weapon_info(wlayer: Control, hid: String, eq: String) -> void:
	var v := _weapon_sheet(wlayer)
	var eq_cls := GearData.weapon_class(eq)
	v.add_child(UIKit.popup_title("Weapon mastery  ·  %d / %d" % [Mastery.level(_read(), Arsenal.key(hid, eq_cls)), Mastery.STEPS]))
	# (w1_prep sweep, audit finding 15) what mastery IS, in one line; the cap line went to the page's foot, where the
	# cap now has its own ASCEND button
	var what := UIKit.label("Kills with this weapon earn five lasting bonuses.", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	what.name = "MasteryWhat"
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(what)
	v.add_child(_mastery_card(Arsenal.key(hid, eq_cls), wlayer))
	v.add_child(_mastery_track(Arsenal.key(hid, eq_cls)))
	# RESET: back to Lv.1 with everything spent on its levels refunded (Arsenal.reset). The button says what it does,
	# the line under it what comes back (it read "Reset for a full refund" with no word on what is reset)
	if _lvl(eq) > 1:
		var back: Dictionary = Arsenal.refund(_read(), hid, eq_cls)
		var rb := UIKit.ghost_button("Reset weapon to Lv.1", 13)
		rb.name = "WeaponReset"
		rb.custom_minimum_size = Vector2(0, 50)
		rb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var rnote := UIKit.label("You get its coins and parts back. Mastery stays.", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		rnote.name = "ResetNote"
		rnote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rb.pressed.connect(func():
			var lines: Array = ["%s coins" % UIKit.num(int(back.coins))]
			for k in back.parts:
				lines.append("%s x%d" % [Parts.kind(String(k)).name, int(back.parts[k])])
			if not await _confirm("RESET %s?" % GearData.weapon_name(eq, hid).to_upper(), "It goes back to Lv.1. You get back:\n" + ", ".join(lines) + "\nIts mastery stays.", "Reset", true):
				return
			var d := _read()
			if Arsenal.reset(d, hid, eq_cls):
				_write_data(d)
				gear = GearData.read(_vread(d))
				coins = int(d.get("coins", 0))
				Sfx.play("claim")
			_select(selected_slot)
			_weapons_screen(wlayer))
		v.add_child(rb)
		v.add_child(rnote)   # (review of w1_prep: UNDER its button, as the comment says; above it, it read as a line about the five steps)

# ------------------------------------------------------------------ Workshop > CRAFT (materials.gd, dev189)
# Rudy's crafting bench: what you own, then one card per recipe (what it makes, what it needs
# with have / need counts, a Craft button). The essence recipe lets you pick the element.
func _refresh_ws_craft() -> void:
	for c in _ws_craft_box.get_children():
		c.queue_free()
	if UIKit.CLEAN:
		_refresh_ws_craft_clean()
		return
	var data := _read()
	var have := Parts.read(data)
	_ws_craft_box.add_child(UIKit.header("YOUR MATERIALS"))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 6)
	var shown := 0
	for k in Materials.ORDER:
		if int(have.get(k, 0)) <= 0 or k == Skins.SHARD:   # (Look Shards are not Forge stock: the Looks drawer shows them)
			continue
		flow.add_child(UIKit.iconed(Materials.icon(k), "%s  x%d" % [Materials.name_of(k), int(have[k])], 11, Materials.color_of(k), 20.0))
		shown += 1
	if shown == 0:
		var hint := UIKit.label("None yet. Tap a material to see where it drops.", 11, UIKit.MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_ws_craft_box.add_child(hint)
		flow.free()
	else:
		_ws_craft_box.add_child(flow)
	_ws_craft_box.add_child(UIKit.header("CRAFT"))
	for r in Materials.RECIPES:
		var rec: Dictionary = r
		var mk := Materials.makes(rec, _craft_el)
		var mk_id := String(mk.keys()[0])
		var p := UIKit.panel(10)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		top.add_child(_part_icon(mk_id, 40))
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 1)
		tv.add_child(UIKit.label("%s  x%d" % [Materials.name_of(mk_id), int(mk[mk_id])], 14, Materials.color_of(mk_id)))
		var d := UIKit.label(String(rec.desc), 10, UIKit.MUTED)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(d)
		top.add_child(tv)
		v.add_child(top)
		# what it needs, have / need, green when you have it
		var nrow := HFlowContainer.new()
		nrow.add_theme_constant_override("h_separation", 10)
		for k in rec.needs:
			var hv := int(have.get(k, 0))
			var nd := int(rec.needs[k])
			nrow.add_child(UIKit.iconed(_part_tex(String(k)), "%d / %d" % [hv, nd], 11, UIKit.T_UPGRADE if hv >= nd else UIKit.RED, 18.0))
		var cc := int(rec.get("coins", 0))
		if cc > 0:
			nrow.add_child(UIKit.iconed(UIKit.ic("ic_coin"), UIKit.num(cc), 11, Color.WHITE if coins >= cc else UIKit.RED, 18.0))
		v.add_child(nrow)
		# the essence recipe: pick the element
		if rec.get("pick", false):
			var erow := HBoxContainer.new()
			erow.add_theme_constant_override("separation", 8)
			for el in Heroes.ELEMENTS:
				var b := UIKit.ghost_button("", 11)
				b.icon = UIKit.element_icon(String(el))
				b.expand_icon = true
				b.custom_minimum_size = Vector2(44, 44)
				b.modulate = Color(1, 1, 1, 1.0 if String(el) == _craft_el else 0.45)
				var elid := String(el)
				b.pressed.connect(func():
					_craft_el = elid
					_refresh_ws_craft())
				erow.add_child(b)
			v.add_child(erow)
		var btn := UIKit.gold_button("Craft", 13)
		btn.custom_minimum_size = Vector2(0, 38)
		btn.disabled = not Materials.can_craft(data, rec)
		btn.pressed.connect(func(): _craft(rec))
		v.add_child(btn)
		p.add_child(v)
		_ws_craft_box.add_child(p)

func _part_tex(k: String) -> Texture2D:
	return Materials.icon(k) if Materials.is_material(k) else Parts.icon(k)

func _craft(r: Dictionary) -> void:
	var data := _read()
	var why := Materials.craft(data, r, _craft_el)
	if why != "":
		_toast(why)
		return
	_write_data(data)
	coins = int(data.get("coins", 0))
	_paint_wallet()
	Sfx.play("merge")
	Progress.bump("merges")
	var mk := Materials.makes(r, _craft_el)
	_toast("Crafted: %s" % Materials.name_of(String(mk.keys()[0])))
	_refresh_ws_craft()

# ------------------------------------------------------------------ LEVEL UP sheet + ASCEND (2026-11-10)
# Rudy (dev209 playtest + the go-ahead of 2026-11-10): the Hero page shows only the name, rarity,
# element, ATK and level; LEVEL UP opens this sheet. It slides up like the chest sheet in the Store:
# the face of the hero, his place on the rarity ladder (ten pips), the level bar, three stats as
# "now -> next", the next perk, the cost. HOLD the gold button to keep levelling. At the level cap
# the same sheet turns into ASCEND: the next rarity, what it unlocks, what it asks for (have / need),
# and a full-screen moment when he steps up.
var _lv_ui := {}            # the nodes of the sheet while it is open
var _lvl_layer: Control
var _lvl_token := 0       # a new number every press: an old hold loop stops
var _lvl_did := false     # this press levelled him (so releasing on a fresh ASCEND button does nothing)
const GOOD := UIKit.T_UPGRADE
const SHORT := UIKit.RED

func _on_level_btn() -> void:
	if UIKit.CLEAN:
		_level_sheet()
	else:
		_on_level_up()

# his battle stats if he were `dlevel` levels and `dstep` rarity steps further on
func _hero_preview(id: String, dlevel: int, dstep: int) -> Dictionary:
	var data := _read().duplicate(true)
	var hh: Dictionary = hero.duplicate(true)
	hh.selected = id
	hh.levels[id] = Heroes.level(hero, id) + dlevel
	hh.tiers[id] = Heroes.ascends(hero, id) + dstep
	data["hero"] = Heroes.write(hh)
	return Heroes.stats(data)

func _lvl_row(icon: Texture2D, name: String, a: String, b: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 14, Vector2(14, 8)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var tr := TextureRect.new()
	tr.texture = icon
	tr.custom_minimum_size = Vector2(22, 22)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(tr)
	var nl := UIKit.label(name, 14, UIKit.SOFT)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(nl)
	h.add_child(UIKit.title(a, 16, UIKit.TEXT))
	if b != a:
		h.add_child(UIKit.label("→", 14, UIKit.SOFT))
		h.add_child(UIKit.title(b, 16, GOOD))
	p.add_child(h)
	return p

func _need_chip(icon: Texture2D, text: String, ok: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 14, Vector2(10, 6)))
	p.add_child(UIKit.iconed(icon, text, 13, GOOD if ok else SHORT, 20.0))
	return p

func _level_sheet() -> void:
	var id := _view_id
	if not Heroes.owned(hero, id):
		return
	if is_instance_valid(_lvl_layer):
		_lvl_layer.queue_free()
	# THE HOUSE SHEET (night round 4): a hand copy of the old drawer before (flat dim, no drag, the gold button on the
	# swipe-home strip, Close in the head); now UIKit.sheet_frame, lit in his element, LEVEL UP and Close at the foot
	var fr := UIKit.sheet_frame(self, Callable(), Color(Heroes.element_color(Heroes.element_of(id)), 0.8))
	var layer: Control = fr.layer
	_lvl_layer = layer
	var v: VBoxContainer = fr.body
	var foot: VBoxContainer = fr.foot
	# the head: his face, name, element + rarity
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var face := TextureRect.new()
	face.texture = _hero_portrait(id)
	face.custom_minimum_size = Vector2(64, 64)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.pivot_offset = Vector2(32, 32)
	head.add_child(face)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	nv.add_theme_constant_override("separation", 4)
	nv.add_child(UIKit.title(String(Heroes.ROSTER[id].name), 24, UIKit.TEXT))
	var tags := HBoxContainer.new()
	tags.add_theme_constant_override("separation", 8)
	var ei := TextureRect.new()
	ei.texture = UIKit.element_icon(Heroes.element_of(id))
	ei.custom_minimum_size = Vector2(22, 22)
	ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tags.add_child(ei)
	var rar := HBoxContainer.new()
	tags.add_child(rar)
	nv.add_child(tags)
	head.add_child(nv)
	v.add_child(head)
	# the ladder: ten pips, Common to Mythic V, his step ringed
	var ladder := Control.new()
	ladder.custom_minimum_size = Vector2(0, 24)
	ladder.draw.connect(func():
		var star := Heroes.tier(hero, id)
		var gap := ladder.size.x / Gates.MAX_STAR
		for i in Gates.MAX_STAR:
			var s := i + 1
			var c := Vector2(gap * (i + 0.5), 12.0)
			var col := Gates.step_color(s)
			if i < Gates.MAX_STAR - 1:
				ladder.draw_line(c + Vector2(12, 0), c + Vector2(gap - 12, 0), Color(col, 0.7) if s < star else Color(1, 1, 1, 0.12), 2.0, true)
			if s < star:
				ladder.draw_circle(c, 5.0, col)
			elif s == star:
				ladder.draw_circle(c, 6.5, col)
				ladder.draw_arc(c, 10.0, 0.0, TAU, 32, Color(col, 0.6), 1.5, true)
			else:
				ladder.draw_arc(c, 5.0, 0.0, TAU, 24, Color(col, 0.45), 1.5, true))
	v.add_child(ladder)
	# his ability (the battle button bottom left): name, what it does, how often
	var ab_l := UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	ab_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ab_l)
	# COOLDOWNS FROM LEVELLING: what his level takes off the ability wait (and the next cut), filled by _lvl_refresh
	var cd_row := UIKit.iconed(UIKit.ic("ic_energy"), "", 12, UIKit.SOFT, 16.0)
	cd_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(cd_row)
	# the level bar
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 10)
	var lv_l := UIKit.title("", 26, UIKit.TEXT)
	lv_l.custom_minimum_size = Vector2(84, 0)
	lrow.add_child(lv_l)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", UIKit.pill(UIKit.T_TRACK, 4, Vector2.ZERO))
	bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.CYAN, 4, Vector2.ZERO))
	lrow.add_child(bar)
	var cap_l := UIKit.title("", 15, UIKit.SOFT)
	lrow.add_child(cap_l)
	v.add_child(lrow)
	# (R6) THE ASCEND PREVIEW: at his cap the sheet says, before anything is spent, what he GETS (the next star, the
	# new level cap, his stats, the perk) and what it NEEDS (shards, parts, coins: have / need, a tap = where to get it)
	var get_h := UIKit.label("YOU GET", 11, UIKit.SOFT)
	get_h.name = "AscendGets"
	v.add_child(get_h)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	v.add_child(rows)
	# the next perk (a level milestone) or what the next rarity unlocks
	var perk := PanelContainer.new()
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 2)
	var perk_t := UIKit.title("", 16, UIKit.GOLD)
	var perk_s := UIKit.label("", 13, UIKit.TEXT)
	perk_s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pv.add_child(perk_t)
	pv.add_child(perk_s)
	perk.add_child(pv)
	v.add_child(perk)
	# (what it NEEDS sits in the sheet's foot, right over the gold button: on a 480 x 800 phone the body scrolls and
	# the price was under the fold)
	var need_h := UIKit.label("YOU NEED", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	need_h.name = "AscendNeeds"
	foot.add_child(need_h)
	var needs := HBoxContainer.new()
	needs.name = "NeedChips"
	needs.alignment = BoxContainer.ALIGNMENT_CENTER
	needs.add_theme_constant_override("separation", 8)
	foot.add_child(needs)
	var go := UIKit.gold_button("", 20)
	go.custom_minimum_size = Vector2(0, 58)
	# the cost rides inside the button: LEVEL UP, the coin, the number, centred together
	var gb := HBoxContainer.new()
	gb.set_anchors_preset(Control.PRESET_FULL_RECT)
	gb.alignment = BoxContainer.ALIGNMENT_CENTER
	gb.add_theme_constant_override("separation", 8)
	gb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gb.add_child(UIKit.title("LEVEL UP", 20, UIKit.GOLD_INK))
	var gsp := Control.new()
	gsp.custom_minimum_size = Vector2(6, 0)
	gb.add_child(gsp)
	var gcoin := TextureRect.new()
	gcoin.texture = UIKit.ic("ic_coin", "ui_coin")
	gcoin.custom_minimum_size = Vector2(24, 24)
	gcoin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gcoin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gcoin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gb.add_child(gcoin)
	var gcost := UIKit.title("", 20, UIKit.GOLD_INK)
	gb.add_child(gcost)
	go.add_child(gb)
	UIKit.on_gold(gb)   # the gold coin vanished on the gold button
	go.button_down.connect(_lvl_press_down)
	go.button_up.connect(func(): _lvl_token += 1)
	go.pressed.connect(_lvl_pressed)
	foot.add_child(go)
	var hint := UIKit.label("", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	foot.add_child(hint)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(fr.close)
	foot.add_child(x)
	_lv_ui = {"id": id, "face": face, "rar": rar, "ladder": ladder, "lv": lv_l, "bar": bar, "cap": cap_l, "rows": rows,
		"perk": perk, "perk_t": perk_t, "perk_s": perk_s, "needs": needs, "get_h": get_h, "need_h": need_h, "go": go, "go_box": gb, "go_cost": gcost, "hint": hint, "ab": ab_l, "cd": cd_row}
	_lvl_refresh(false)

func _stat_strs(st: Dictionary) -> Array:
	return ["+%d%%" % roundi((float(st.damage) - 1.0) * 100.0), str(roundi(float(st.hp))), "%.1f%%" % (float(st.def) * 100.0)]

# the level sheet's "every N s": the same total as the Stats sheet (Heroes.cd_total) when this hero can be
# flown; a hero not owned yet shows his step's wait with his level's cut only
func _lv_ability_wait(data: Dictionary, id: String) -> float:
	var sv: Dictionary = data.duplicate(true)
	var hb = sv.get("hero", null)
	if typeof(hb) == TYPE_DICTIONARY:
		hb["selected"] = id
		if Heroes.selected(Heroes.read(sv)) == id:
			return float(Heroes.cd_total(sv, BATTLE.PULSE_CD).ability)
	var h := Heroes.read(data)
	return Heroes.ability_cd(Heroes.star(h, id)) * (1.0 - Heroes.cd_cut_hero(Heroes.level(h, id)))

func _lvl_refresh(pop: bool) -> void:
	if not is_instance_valid(_lvl_layer) or _lv_ui.is_empty():
		return
	var id := String(_lv_ui.id)
	var data := _read()
	var lv := Heroes.level(hero, id)
	var star := Heroes.tier(hero, id)
	var cap := Heroes.level_cap(hero, id)
	var maxed := lv >= Heroes.MAX_LEVEL and star >= Gates.MAX_STAR
	var at_cap := lv >= cap and not maxed
	_tag(_lv_ui.go, "CatchUp", "", TAG_CATCHUP, false)   # (pinned again below while he can level at the catch-up price)
	for box in [_lv_ui.rar, _lv_ui.rows, _lv_ui.needs]:
		for c in box.get_children():
			box.remove_child(c)
			c.queue_free()
	_lv_ui.rar.add_child(UIKit.chip(Gates.step_name(star), Gates.step_color(star)))
	_lv_ui.ladder.queue_redraw()
	var abil: Dictionary = Heroes.ABILITIES.get(id, {})
	_lv_ui.ab.text = "%s: %s  ·  every %d s" % [String(abil.get("name", "")), String(abil.get("text", "")), roundi(_lv_ability_wait(data, id))]
	# COOLDOWNS FROM LEVELLING: "Ability wait -4%  ·  -6% at Lv.30" (the hero s own share; the full total is on Stats)
	var cd_next := (floori(float(lv) / float(Heroes.CD_HERO_EVERY)) + 1) * Heroes.CD_HERO_EVERY
	var cd_txt := Heroes.cd_line(Heroes.cd_cut_hero(lv))
	if cd_next <= Heroes.MAX_LEVEL:
		cd_txt = ("%s  ·  " % cd_txt if cd_txt != "" else "Ability wait ") + "-%d%% at Lv.%d" % [roundi(Heroes.cd_cut_hero(cd_next) * 100.0), cd_next]
	var cd_l: Label = (_lv_ui.cd as HBoxContainer).find_children("*", "Label", true, false)[0]
	cd_l.text = cd_txt
	var lv_l: Label = _lv_ui.lv
	lv_l.text = "Lv.%d" % lv
	var bar: ProgressBar = _lv_ui.bar
	bar.max_value = maxi(cap, 1)
	if pop:
		bar.create_tween().tween_property(bar, "value", float(mini(lv, cap)), 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		lv_l.pivot_offset = Vector2(30, 16)
		lv_l.scale = Vector2(1.28, 1.28)
		lv_l.create_tween().tween_property(lv_l, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var face: TextureRect = _lv_ui.face
		face.scale = Vector2(1.12, 1.12)
		face.create_tween().tween_property(face, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_SINE)
	else:
		bar.value = mini(lv, cap)
	_lv_ui.cap.text = str(cap)
	# now -> next: one level on, or (at the cap) one rarity on
	var now := _stat_strs(_hero_preview(id, 0, 0))
	var nxt := now if maxed else _stat_strs(_hero_preview(id, 0, 1) if at_cap else _hero_preview(id, 1, 0))
	var names := ["Attack", "Health", "Defence"]
	var icons := ["st_atk", "st_hp", "st_def"]
	if at_cap:   # (R6) the gains of the next star lead: the level cap first, then his stats
		_lv_ui.rows.add_child(_lvl_row(UIKit.ic("q_star", "st_atk"), "Level cap", str(cap), str(Gates.level_cap("hero", star + 1))))
	for i in 3:
		_lv_ui.rows.add_child(_lvl_row(UIKit.ic(icons[i], "st_atk"), names[i], now[i], nxt[i]))
	(_lv_ui.get_h as Control).visible = at_cap
	(_lv_ui.need_h as Control).visible = at_cap
	var go: Button = _lv_ui.go
	UIKit.sheen_show(go, not at_cap and not maxed)   # (R6) ASCEND stands still while it waits
	var perk_t: Label = _lv_ui.perk_t
	var perk_s: Label = _lv_ui.perk_s
	var hint: Label = _lv_ui.hint
	_lv_ui.needs.visible = at_cap
	if maxed:
		_lv_ui.perk.add_theme_stylebox_override("panel", UIKit.pill(Color(Gates.RED_COL, 0.14), 16, Vector2(14, 10)))
		perk_t.text = "Fully ascended"
		perk_t.add_theme_color_override("font_color", Gates.RED_COL)
		perk_s.text = Heroes.passive_text(id, star)
		go.text = "MAX"
		_lv_ui.go_box.visible = false
		go.disabled = true
		hint.text = ""
	elif at_cap:
		var nc := Gates.step_color(star + 1)
		_lv_ui.perk.add_theme_stylebox_override("panel", UIKit.pill(Color(nc, 0.14), 16, Vector2(14, 10)))
		perk_t.text = "%s  →  %s" % [Gates.step_name(star), Gates.step_name(star + 1)]
		perk_t.add_theme_color_override("font_color", nc.lerp(Color.WHITE, 0.25))
		var lines: Array = [Heroes.step_perk(star + 1)]   # (the level cap is a row of YOU GET now)
		if Heroes.passive_text(id, star) != Heroes.passive_text(id, star + 1):
			lines.append("%s  →  %s" % [Heroes.passive_text(id, star), Heroes.passive_text(id, star + 1)])
		perk_s.text = "\n".join(lines)
		var nd := Heroes.star_need(hero, id)
		var have := Parts.read(data)
		if int(nd.shards) > 0:
			_lv_ui.needs.add_child(_need_chip(UIKit.ic("mat_shard", "ic_shard"), "%d/%d" % [Heroes.shards(hero, id), int(nd.shards)], Heroes.shards(hero, id) >= int(nd.shards) or DevTools.on))
			Sources.tap(_lv_ui.needs.get_child(_lv_ui.needs.get_child_count() - 1), "shards:" + id)   # a tap: where to find them (sources.gd)
		for k in nd.mats:
			var kk := String(k)
			_lv_ui.needs.add_child(_need_chip(Materials.icon(kk) if Materials.is_material(kk) else Parts.icon(kk), "%d/%d" % [int(have.get(kk, 0)), int(nd.mats[k])], int(have.get(kk, 0)) >= int(nd.mats[k]) or DevTools.on))
			Sources.tap(_lv_ui.needs.get_child(_lv_ui.needs.get_child_count() - 1), kk)   # a tap: where to find it
		if int(nd.coins) > 0:
			_lv_ui.needs.add_child(_need_chip(UIKit.ic("ic_coin", "ui_coin"), UIKit.num(int(nd.coins)), coins >= int(nd.coins) or DevTools.on))
			Sources.tap(_lv_ui.needs.get_child(_lv_ui.needs.get_child_count() - 1), "coins")
		for nc_chip in _lv_ui.needs.get_children():   # (a 50 px finger area on each need)
			TouchPad.pad(nc_chip as Control)
		var why := Heroes.why_not_evolve(hero, id, data)
		go.text = "ASCEND"
		_lv_ui.go_box.visible = false
		go.disabled = why != ""
		hint.text = "Ascending spends what is listed under You need" if why == "" else why if why.begins_with("Pilot") else ("Collect his shards in Trials and hero quests" if why.ends_with("shards") else "Collect what is in red")   # (first-30-minutes review: the grey ASCEND button named nothing and pointed nowhere)
	else:
		_lv_ui.perk.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 16, Vector2(14, 10)))
		var next_lv := ((lv / Heroes.MILESTONE_EVERY) + 1) * Heroes.MILESTONE_EVERY
		var ms := Heroes.milestone_at(next_lv, id)
		perk_t.text = "Lv.%d perk" % next_lv
		perk_t.add_theme_color_override("font_color", UIKit.GOLD)
		perk_s.text = String(ms.get("text", ""))
		var cost := 0 if DevTools.on else Heroes.level_price(hero, id)
		# THE HERO PARTS this level asks for (HERO-PROGRESSION-PLAN.md section 5): from Lv.5, as have / need chips
		# under the perk (a tap: where to find it); the coins stay inside the gold button
		var pn := Heroes.level_parts(lv)
		var have := Parts.read(data)
		_lv_ui.needs.visible = not pn.is_empty()
		for k in pn:
			var kk := String(k)
			_lv_ui.needs.add_child(_need_chip(Materials.icon(kk), "%d/%d" % [int(have.get(kk, 0)), int(pn[k])], int(have.get(kk, 0)) >= int(pn[k]) or DevTools.on))
			Sources.tap(_lv_ui.needs.get_child(_lv_ui.needs.get_child_count() - 1), kk)
		var why := Heroes.why_not_level(data, hero, id)
		go.text = ""
		_lv_ui.go_cost.text = UIKit.num(cost)
		_lv_ui.go_box.visible = true
		_lv_ui.go_box.modulate.a = 0.85 if why != "" else 1.0   # the kit turns the ink pale when disabled; 0.45 on top of dark ink was unreadable
		go.disabled = why != ""
		_tag(go, "CatchUp", "Catch-up", TAG_CATCHUP, Heroes.catch_up(hero, id))   # his levels at the catch-up price (LONGEVITY-MAP.md 4b)
		hint.text = "Hold to keep levelling" if why == "" else ("Not enough coins" if why == "Not enough coins" else "Collect what is in red")

func _lvl_step() -> bool:
	if _lv_ui.is_empty() or String(_lv_ui.id) != _view_id:
		return false   # (R1 review) the sheet spends only for the hero it shows: never for another one now in view
	if not _on_level_up():
		return false
	_lvl_did = true
	_lvl_refresh(true)
	return true

# LEVEL UP acts the moment the finger lands, then repeats faster and faster while it stays down
func _lvl_press_down() -> void:
	_lvl_did = false
	if _lv_ui.is_empty() or Heroes.level(hero, String(_lv_ui.id)) >= Heroes.level_cap(hero, String(_lv_ui.id)):
		return   # ASCEND waits for the release (_lvl_pressed)
	_lvl_token += 1
	var token := _lvl_token
	if not _lvl_step():
		return
	await get_tree().create_timer(0.4).timeout
	var wait := 0.13
	while token == _lvl_token and is_instance_valid(_lvl_layer) and is_instance_valid(_lv_ui.go) and (_lv_ui.go as Button).button_pressed:
		if not _lvl_step():
			break
		await get_tree().create_timer(wait).timeout
		wait = maxf(wait * 0.9, 0.045)

func _lvl_pressed() -> void:
	if _lvl_did:   # the press that just levelled him to the cap is not also an ASCEND
		_lvl_did = false
		return
	if _lv_ui.is_empty():
		return
	var id := String(_lv_ui.id)
	if id != _view_id:
		return   # (R1 review) the sheet ascends only the hero it shows
	if Heroes.level(hero, id) < Heroes.level_cap(hero, id):
		return
	var before := Heroes.tier(hero, id)
	_on_evolve()
	if Heroes.tier(hero, id) > before:
		_lvl_refresh(false)
		_ascend_fx(id, before)

# the ASCEND moment: the page dims, rays in the colour of the new rarity turn behind his face, the
# old rarity gives way to the new one, and the power-up it unlocked is named. Tap to go on.
func _ascend_fx(id: String, from_star: int) -> void:
	var star := Heroes.tier(hero, id)
	# (R6) the gains by name: the cap as it was and as it is now, then his passive at the new star
	_rarity_fx(String(Heroes.ROSTER[id].name), _hero_portrait(id), from_star, star, Heroes.step_perk(star), "Level cap %d → %d  ·  %s" % [Gates.level_cap("hero", from_star), Heroes.level_cap(hero, id), Heroes.passive_text(id, star)])

# the same moment for anything on the rarity ladder (a hero, a turret, a drone body)
func _rarity_fx(who: String, tex: Texture2D, from_star: int, star: int, perk_text: String, more_text: String) -> void:
	# (phase 4) a UIKit.dialog: the backdrop is the moment's own (lit in the new rank colour, rule 7), the card is the
	# face, its rays and the words; it opens and closes on the dialog's springs. The first beat cannot be skipped
	# (hold 0.9 s); then a tap anywhere, or Back, closes it.
	var col := Gates.step_color(star)
	var cw: float = minf(size.x - 32.0, 440.0)
	var card := Control.new()
	card.name = "RarityCard"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.custom_minimum_size = Vector2(cw, 470.0)
	var mid := Vector2(cw * 0.5, 150.0)
	var rays := Control.new()
	rays.position = mid
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.draw.connect(func():
		for i in 14:
			var a := TAU * i / 14.0
			var w := 0.085 if i % 2 == 0 else 0.05
			rays.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(cos(a - w), sin(a - w)) * 420.0, Vector2(cos(a + w), sin(a + w)) * 420.0]), Color(col, 0.13 if i % 2 == 0 else 0.07))
		rays.draw_circle(Vector2.ZERO, 96.0, Color(col, 0.16))
		rays.draw_arc(Vector2.ZERO, 96.0, 0.0, TAU, 64, Color(col, 0.8), 2.0, true))
	card.add_child(rays)
	rays.scale = Vector2(0.2, 0.2)
	UIKit.mo().to(rays, "scale", Vector2.ONE, UIKit.MotionT.POP)
	if not Perf.lite():
		rays.create_tween().set_loops().tween_property(rays, "rotation", TAU, 24.0).from(0.0)
	var face := TextureRect.new()
	face.texture = tex
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # before the size, or the picture's own size wins
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.size = Vector2(170, 170)
	face.position = mid - Vector2(85, 85)
	face.pivot_offset = Vector2(85, 85)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(face)
	face.scale = Vector2(0.5, 0.5)
	UIKit.mo().to(face, "scale", Vector2.ONE, UIKit.MotionT.POP)
	var col_box := VBoxContainer.new()
	col_box.position = Vector2(0.0, mid.y + 118.0)
	col_box.size = Vector2(cw, 0.0)
	col_box.add_theme_constant_override("separation", 8)
	col_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(col_box)
	var was := UIKit.label("%s  ·  %s" % [who, Gates.step_name(from_star)], 14, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	var now_l := UIKit.title(Gates.step_name(star).to_upper(), 40, col.lerp(Color.WHITE, 0.2), HORIZONTAL_ALIGNMENT_CENTER)
	var perk := UIKit.label(perk_text, 16, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	var more := UIKit.label(more_text, 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	var tap := UIKit.label("Tap to continue", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	var i := 0
	for l in [was, now_l, perk, more, tap]:
		(l as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col_box.add_child(l)
		l.modulate.a = 0.0
		var tw := (l as Label).create_tween()
		tw.tween_interval(0.25 + 0.16 * i + (0.5 if l == tap else 0.0))
		tw.tween_property(l, "modulate:a", 1.0, 0.25)
		i += 1
	UIKit.dialog(self, card, {"name": "RarityMoment", "z": 50, "bg": UIKit.moment_bg(col, Vector2(0.5, 0.4), 0.95), "shadow": false, "hold": 0.9})
	Sfx.play("ascend")
	if _plat:
		_plat.flash()

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_ascend"): the ASCEND moment for the hero in view
func _dbg_ascend() -> void:
	_ascend_fx(_view_id, maxi(Heroes.tier(hero, _view_id) - 1, 1))

# ------------------------------------------------------------------ the CLEAN Drone page + shared squares (2026-11-10; the Turrets page is gone)
# The same family as the Hero page and the Store: flat squares with a picture and a short name, one
# card for the thing in focus (picture, name, element + role + rarity chips), upgrades as buttons
# that carry their cost as a coin and a number (no two-line text to clip), and the rarity ladder of
# the heroes (Gates.step_name) in place of stars. The rules and handlers are the old ones.
func _pick_square(tex: Texture2D, name: String, h: float, selected: bool, col: Color, dim: bool, sub: String = "") -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, h)
	_pick_square_mark(b, selected, col)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6.0
	v.offset_right = -6.0
	v.offset_top = 6.0
	v.offset_bottom = -6.0
	v.add_theme_constant_override("separation", 1)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dim:
		tr.modulate = Color(0.45, 0.48, 0.6, 0.75)
	v.add_child(tr)
	var nl := UIKit.label(name, 10, UIKit.SOFT if dim else UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	nl.clip_text = true
	if name.length() > 13:   # a long name in a narrow tile: a size down, so it never touches the edge
		nl.add_theme_font_size_override("font_size", 11)
	v.add_child(nl)
	if sub != "":
		var sl := UIKit.label(sub, 10, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		sl.clip_text = true
		v.add_child(sl)
	b.add_child(v)
	UIKit.press_fx(b)
	return b

# the border and fill of a pick square, on its own, so a tap can move the selection without making the
# tile again (Rudy 2026-11-26: nothing on a page is rebuilt for a tap)
func _pick_square_mark(b: Button, selected: bool, col: Color) -> void:
	if b.has_meta("sel") and bool(b.get_meta("sel")) == selected:
		return
	b.set_meta("sel", selected)
	var nb := UIKit.box(Color(UIKit.CARD, 0.94), Color(col, 0.95) if selected else Color(1, 1, 1, 0.05), 18, 2 if selected else 1)
	if selected:
		nb.bg_color = Color(0.04 + col.r * 0.14, 0.07 + col.g * 0.14, 0.12 + col.b * 0.14, 0.96)
	nb.set_content_margin_all(0)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, nb)

func _mat_icon(k: String) -> Texture2D:
	if k == "coins":
		return UIKit.ic("ic_coin", "ui_coin")
	return Materials.icon(k) if Materials.is_material(k) else Parts.icon(k)

# THE LEVEL UP BUTTON (phone note 7, 2026-12-05: "the gold LEVEL UP bar grows and shrinks; its font is smaller and
# not aligned. Match the hero page."). The hero page's gold LEVEL UP is the one look for a level-up on a page:
# full width, LEVEL_BTN_H tall, the word in Oxanium LEVEL_BTN_PX with the price beside it on ONE line (the coin and
# the number, then any parts), all centred together; it does not breathe. The Base's pod card and building sheet
# use it too (they had a 62 px two-line button with an 11 px price under the word, breathing).
const LEVEL_BTN_H := 56
const LEVEL_BTN_PX := 20

# the inside of that button: title, then the coin and its number, then each part and its number. Meta "cost" =
# the coin's number (the hero page sets it on refresh). With more than one part the price steps down a little so a
# late building's four costs still fit the line; the word keeps its size.
func _level_cost_box(title_text: String, coin_cost: int, needs: Dictionary) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.name = "LevelCost"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(UIKit.title(title_text, LEVEL_BTN_PX, UIKit.GOLD_INK))
	var items: Array = [["coins", coin_cost]]
	for k in needs:
		items.append([String(k), int(needs[k])])
	var px: int = LEVEL_BTN_PX if items.size() <= 2 else (17 if items.size() == 3 else 15)
	var have := Parts.read(_read()) if not needs.is_empty() else {}
	for it in items:
		var k := String(it[0])
		var n := int(it[1])
		var sp := Control.new()   # a little air before each price, so "270" and the next picture do not run together
		sp.custom_minimum_size = Vector2(6, 0)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(sp)
		var ic := TextureRect.new()
		ic.texture = _mat_icon(k)
		ic.custom_minimum_size = Vector2(px + 4, px + 4)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if k == "coins":   # only the gold coin vanishes on the gold button: it alone is tinted (UIKit._ink gives it back its
			ic.modulate = UIKit.COIN_ON_GOLD   # colours when the button is off); parts keep theirs (Alloy silver, Cell cyan)
			ic.set_meta("on_gold", true)
		box.add_child(ic)
		var l := UIKit.title((UIKit.num(n) if n > 0 else "") if k == "coins" else str(n), px, UIKit.GOLD_INK)
		var short: bool = (coins < n and not DevTools.on) if k == "coins" else int(have.get(k, 0)) < n
		if short and n > 0:
			l.set_meta("short", true)
		box.add_child(l)
		if k == "coins":
			box.set_meta("cost", l)
			UIKit.steady_num(l)   # (w2_polish 2: 90 -> 120 no longer moves the word LEVEL UP: the price has a steady slot)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return box

# the whole gold button (the Base's LEVEL UP and BUILD). Disabled, it turns dark like every kit button (UIKit._ink
# turns the ink pale and gives the pictures their own colours back); what is short reads red on it.
func _level_up_btn(title_text: String, coin_cost: int, needs: Dictionary) -> Button:
	var b := UIKit.gold_button("", LEVEL_BTN_PX)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, LEVEL_BTN_H)
	var box := _level_cost_box(title_text, coin_cost, needs)
	b.add_child(box)
	UIStates.gold_corners(b)   # the page's ONE main action wears the shared kit's small gold corners (ui_states.gd part 4)
	b.draw.connect(func():
		if bool(b.get_meta("short_red", false)) == b.disabled:
			return
		b.set_meta("short_red", b.disabled)
		for c in box.get_children():
			if c is Label and c.has_meta("short"):
				(c as Label).add_theme_color_override("font_color", SHORT if b.disabled else UIKit.GOLD_INK))
	return b

# a button with a title and, under it, what it costs as small pictures with numbers
func _cost_btn(title_text: String, coin_cost: int, needs: Dictionary, note: String, gold: bool, size_px: int = 15) -> Button:
	var b := UIKit.gold_button("", 12) if gold else UIKit.teal_button("", 12)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 62)
	var ink: Color = UIKit.GOLD_INK if gold else UIKit.TEXT
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(UIKit.title(title_text, size_px, ink, HORIZONTAL_ALIGNMENT_CENTER))
	if note != "":
		v.add_child(UIKit.label(note, 10, Color(ink, 0.7), HORIZONTAL_ALIGNMENT_CENTER))
	elif coin_cost > 0 or not needs.is_empty():
		var have := Parts.read(_read())
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if coin_cost > 0:
			row.add_child(UIKit.iconed(_mat_icon("coins"), UIKit.num(coin_cost), 11, ink if (coins >= coin_cost or gold) else SHORT, 14.0))
		for k in needs:
			var ok: bool = int(have.get(k, 0)) >= int(needs[k])
			row.add_child(UIKit.iconed(_mat_icon(String(k)), str(int(needs[k])), 11, ink if (ok or gold) else SHORT, 14.0))
		if gold:
			UIKit.on_gold(row)   # a gold coin on a gold button: tinted dark so it shows
		v.add_child(row)
	b.add_child(v)
	if gold:   # a gold button that cannot be pressed turns dark: its dark ink must turn pale to stay readable
		b.draw.connect(func():
			if b.disabled and not b.has_meta("pale"):
				b.set_meta("pale", true)
				for l in v.find_children("*", "Label", true, false):
					l.add_theme_color_override("font_color", UIKit.SOFT))

	return b

func _tag_row(el: String, role: String, star: int, extra: String = "") -> HBoxContainer:
	var tags := HBoxContainer.new()
	tags.add_theme_constant_override("separation", 8)
	var ei := TextureRect.new()
	ei.texture = UIKit.element_icon(el)
	ei.custom_minimum_size = Vector2(20, 20)
	ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tags.add_child(ei)
	if role != "":
		tags.add_child(UIKit.iconed(UIKit.role_icon(role), role, 12, UIKit.SOFT, 18.0))
	if star > 0:
		tags.add_child(UIKit.chip(Gates.step_name(star), Gates.step_color(star)))
	if extra != "":
		tags.add_child(UIKit.title(extra, 13, UIKit.TEXT))
	return tags

# what the next rarity step asks for, as have / need chips
func _need_row(nd: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var have := Parts.read(_read())
	for k in Dictionary(nd.get("mats", {})):
		var kk := String(k)
		row.add_child(_need_chip(_mat_icon(kk), "%d/%d" % [int(have.get(kk, 0)), int(nd.mats[k])], int(have.get(kk, 0)) >= int(nd.mats[k]) or DevTools.on))
	if int(nd.get("coins", 0)) > 0:
		row.add_child(_need_chip(_mat_icon("coins"), UIKit.num(int(nd.coins)), coins >= int(nd.coins) or DevTools.on))
	return row

# the gold ASCEND button of a turret or a drone body: ready, or the one thing in the way
func _ascend_btn(why: String, cap_text: String) -> Button:
	var ready := why == ""
	var txt := "ASCEND" if ready else ("MAX" if why == "Max stars" else (cap_text if why.begins_with("Lv.") else (why.replace(" first", "") if why.begins_with("Pilot") else "ASCEND")))
	var b := UIKit.gold_button(txt, 15) if ready else UIKit.ghost_button(txt, 12)
	b.custom_minimum_size = Vector2(132, 50)
	b.disabled = not ready
	if ready:   # (the Drone card's main action at the cap: the shared kit's gold corners, as LEVEL UP's)
		UIStates.gold_corners(b)
	UIKit.dot(b, ready)
	return b


# a small number in the top right corner of a square (the mount a turret stands on)
func _num_badge(parent: Control, col: Color, text: String) -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(col, 0.9), 8, Vector2(6, 0)))
	p.add_child(UIKit.title(text, 11, Color(0.04, 0.07, 0.13), HORIZONTAL_ALIGNMENT_CENTER))
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.offset_right = -6.0
	p.offset_top = 6.0
	parent.add_child(p)

# ------------------------------------------------------------------ the CLEAN Workshop (2026-11-10)
# Gear: the stacks as the same flat squares as the Turrets page (the count on a badge in the rarity
# colour, a red dot on a stack that can merge), Filter and Quick Merge on one row. Craft: every
# recipe is one square you tap (picture, what it takes as have / need, the coin price), instead
# of a long list of cards with a gold button each.
func _refresh_ws_gear_clean() -> void:
	gear = GearData.read(_vread())
	var total := 0
	for id in gear.copies:
		total += GearData.total_copies(gear, id)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var fb := UIKit.ghost_button("Filter", 13)
	fb.custom_minimum_size = Vector2(84, 42)
	fb.pressed.connect(_filter_box)
	row.add_child(fb)
	var bits: Array = []
	if _inv_filter.rarity != "":
		bits.append(GearData.rarity_name(_inv_filter.rarity))
	if _inv_filter.set != "":
		bits.append(GearData.SETS[_inv_filter.set].name)
	var ft := UIKit.label(("All" if bits.is_empty() else " · ".join(bits)) + "  ·  " + String(INV_SORT_NAMES[_inv_filter.sort]), 12, UIKit.SOFT)
	ft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft.clip_text = true
	row.add_child(ft)
	var qn := GearData.quick_merge_count(gear)
	var qb := UIKit.gold_button("Quick Merge" + ((" %d" % qn) if qn > 0 else ""), 14)
	_quick_btn = qb
	qb.custom_minimum_size = Vector2(150, 42)
	qb.disabled = qn <= 0
	qb.pressed.connect(_quick_merge)
	row.add_child(qb)
	_ws_gear_box.add_child(row)
	var stacks := _inv_stacks()
	if stacks.is_empty():
		var t := UIKit.label("Clear stages to find copies." if total == 0 else "Nothing matches this filter.", 13, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(0, 80)
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_ws_gear_box.add_child(t)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for s in stacks:
		var info: Dictionary = GearData.ITEMS[s.id]
		var rc: Color = GearData.rarity_color(s.rarity)
		var worn: bool = gear.equipped[info.slot] == s.id and GearData.rarity(gear, s.id) == s.rarity
		var b := _pick_square(_pic(s.id), String(info.name), 104.0, worn, rc, false)
		_num_badge(b, rc, "x%d" % int(s.n))
		UIKit.dot(b, GearData.can_merge(gear, s.id, s.rarity))
		var stack: Dictionary = s
		b.pressed.connect(func(): _stack_box(stack))
		grid.add_child(b)
	_ws_gear_box.add_child(grid)
	UIKit.reveal(grid, 0.02, 8.0)
	_power_label.text = ""
	_paint_wallet()

func _refresh_ws_craft_clean() -> void:
	var data := _read()
	var have := Parts.read(data)
	# what you hold, as small chips
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	for k in Materials.ORDER:
		if int(have.get(k, 0)) <= 0 or k == Skins.SHARD:   # (Look Shards: the Looks drawer shows them)
			continue
		var cp := PanelContainer.new()
		cp.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD, 0.9), 14, Vector2(10, 4)))
		cp.tooltip_text = Materials.name_of(k)
		cp.add_child(UIKit.iconed(Materials.icon(k), str(int(have[k])), 12, UIKit.TEXT, 20.0))
		Sources.tap(cp, k)   # a tap: where to find it (sources.gd)
		flow.add_child(cp)
	if flow.get_child_count() > 0:
		_ws_craft_box.add_child(flow)
	else:
		flow.free()   # empty: never shown, freed (it stayed an orphan on every visit; night round 6)
	# the essence recipe makes the element you pick here
	var erow := HBoxContainer.new()
	erow.add_theme_constant_override("separation", 6)
	erow.alignment = BoxContainer.ALIGNMENT_CENTER
	erow.add_child(UIKit.label("Essence", 12, UIKit.SOFT))
	for el in Heroes.ELEMENTS:
		var eb := Button.new()
		eb.custom_minimum_size = Vector2(44, 38)
		eb.icon = UIKit.element_icon(String(el))
		eb.expand_icon = true
		eb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var on: bool = String(el) == _craft_el
		var es := UIKit.pill(UIKit.CARD_HI if on else Color(UIKit.CARD, 0.6), 14, Vector2(6, 4))
		for st in ["normal", "hover", "pressed"]:
			eb.add_theme_stylebox_override(st, es)
		eb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		eb.modulate = Color(1, 1, 1, 1.0 if on else 0.5)
		var elid := String(el)
		eb.pressed.connect(func():
			_craft_el = elid
			_refresh_ws_craft())
		erow.add_child(eb)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var has_pick := false
	for r in Materials.RECIPES:
		var rec: Dictionary = r
		has_pick = has_pick or bool(rec.get("pick", false))
		var mk := Materials.makes(rec, _craft_el)
		var mk_id := String(mk.keys()[0])
		var ok: bool = Materials.can_craft(data, rec)
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 168)
		var nb := UIKit.glass(22.0)
		for st in ["normal", "hover", "disabled"]:
			b.add_theme_stylebox_override(st, nb)
		var pb := UIKit.glass(22.0)
		pb.bg_color = UIKit.CARD_HI
		b.add_theme_stylebox_override("pressed", pb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 10.0
		v.offset_right = -10.0
		v.offset_top = 8.0
		v.offset_bottom = -10.0
		v.add_theme_constant_override("separation", 5)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm := UIKit.label(Materials.name_of(mk_id), 13, UIKit.TEXT if ok else UIKit.SOFT)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		top.add_child(nm)
		top.add_child(UIKit.title("x%d" % int(mk[mk_id]), 14, UIKit.CYAN))
		v.add_child(top)
		var pic := _part_icon(mk_id, 54)
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if not ok:
			pic.modulate = Color(0.6, 0.62, 0.72, 0.85)
		v.add_child(pic)
		var nrow := HBoxContainer.new()
		nrow.alignment = BoxContainer.ALIGNMENT_CENTER
		nrow.add_theme_constant_override("separation", 10)
		nrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for k in rec.needs:
			var hv := int(have.get(k, 0))
			var nd := int(rec.needs[k])
			nrow.add_child(UIKit.iconed(_part_tex(String(k)), "%d/%d" % [hv, nd], 12, GOOD if hv >= nd else SHORT, 18.0))
		v.add_child(nrow)
		var cc := int(rec.get("coins", 0))
		var state := PanelContainer.new()
		state.custom_minimum_size = Vector2(0, 34)
		state.mouse_filter = Control.MOUSE_FILTER_IGNORE
		state.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if ok else UIKit.CARD_HI, 12, Vector2(6, 0)))
		var sl := UIKit.iconed(UIKit.ic("ic_coin", "ui_coin"), UIKit.num(cc), 14, UIKit.GOLD_INK if ok else (UIKit.TEXT if coins >= cc else SHORT), 18.0)
		sl.alignment = BoxContainer.ALIGNMENT_CENTER
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if ok:
			UIKit.on_gold(sl)   # the gold coin vanished on the gold pill
		state.add_child(sl)
		v.add_child(state)
		b.add_child(v)
		UIKit.press_fx(b)
		b.pressed.connect(func():
			if not Materials.can_craft(_read(), rec):
				_toast("Short of what is in red")
				return
			_craft(rec))
		grid.add_child(b)
	if has_pick:
		_ws_craft_box.add_child(erow)
	_ws_craft_box.add_child(grid)
	UIKit.reveal(grid, 0.02, 8.0)

# the Wingmate square: the next owned hero rides along, then nobody
func _on_wing() -> void:
	hero["wing"] = Heroes.wing_next(hero)
	var data := _read()
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	Sfx.play("tap")
	var wid := Heroes.wing(hero)
	if wid == "":
		_toast("No wingmate")
	else:
		_toast("%s flies with you: half of %s, and %s" % [String(Heroes.ROSTER[wid].name), Heroes.passive_text(wid, Heroes.tier(hero, wid)), String(Heroes.ABILITIES[wid].name)])
	_paint_hero()

# ------------------------------------------------------------------ the BASE page (Base, 2026-11-10)
# It takes the Turrets tab's place (Rudy: scrap the turrets; the base is defensive and gives
# power-ups; pick four buildings; each has its own level).
# REBUILT 2026-11-30 (Rudy: "just as clean as the hero menu"): the whole tab lives in base_tab.gd
# (BaseTab: Loadout / Buildings / Sets, its sheets, its motion). This page only keeps one
# BaseTab in the Base box and passes _refresh_base on to it.
var _base_tab: BaseTab = null

func _refresh_base(arrive: bool = false) -> void:
	_power_label.text = ""
	if not is_instance_valid(_base_tab):
		for c in _turret_box.get_children():
			_turret_box.remove_child(c)
			c.queue_free()
		_base_tab = BaseTab.new(self)
		_turret_box.add_child(_base_tab)
		arrive = true
	_base_tab.refresh(arrive)

# THE GUIDED WALK TO THE FIRST BUILDING (guide_walk.gd "base1", hub.gd walk_target / walk_done): what Home asks this page
func walk_tab(i: int) -> Control:          # the tab button of page i (1 = Base)
	return UIKit.tab_button(_tabs_row, i) if _tabs_row != null and is_instance_valid(_tabs_row) else null
func walk_page() -> int:                   # the page on show
	return (_tabs_row as TabStrip).current if _tabs_row != null and is_instance_valid(_tabs_row) else -1
func walk_socket() -> Rect2:               # the pad that asks for the first building, on the screen (Rect2() = not on show)
	return _base_tab.socket_rect() if walk_page() == 1 and is_instance_valid(_base_tab) else Rect2()
func walk_choice_open() -> bool:           # the choice of three is up
	return is_instance_valid(_base_tab) and _base_tab.first_open()

# capture hooks (CAP_CALL="_dbg_base|sub|1", "_dbg_base|picker|0,armory", "_dbg_base|sheet|armory",
# "_dbg_base|podsheet|medbay", "_dbg_base|core|repair_bay,-,-,-" (Loadout + its Core Pulse row), "_dbg_base|sets|shield_gen,plating,repair_bay,-","_dbg_base|level|2", "_dbg_base|place|1,medbay")
func _dbg_base(what: String = "sub", arg: String = "0") -> void:
	_refresh_base()
	_base_tab.dbg(what, arg)

# (CAP_CALL="_dbg_base_details|<id>"): one building's sheet
func _dbg_base_details(id: String = "shield_gen") -> void:
	_dbg_base("sheet", id)

# (CAP_CALL="_dbg_base_evo|<id>"): the EVOLVED moment for a building, without paying
func _dbg_base_evo(id: String = "shield_gen") -> void:
	_refresh_base()
	_base_tab.evolved(id)

# the unlock moment (moment.gd) for something built here
func _rarity_fx_plain(who: String, tex: Texture2D, col: Color, chip: String, line: String) -> void:
	Moment.show(self, {"title": who, "text": line, "tex": tex, "col": col, "chip": chip})

# capture hook (CAP_CALL="_dbg_weapons"): the Weapons screen
func _dbg_weapons() -> void:
	_weapons_screen()

# ------------------------------------------------------------------ ABILITY UPGRADES (Heroes.ABILITY_UPS, 2026-11-10)
# The Ability square on the right of the hero opens this sheet: the move, its cooldown, and his
# three upgrades in order. One gold button: the next upgrade and its price in his shards.
var _abl_layer: Control = null
var _abl_btn: Button = null

func _ability_sheet(slide: bool = true) -> void:
	var id := _view_id
	if not Heroes.owned(hero, id):
		_toast("Unlock him first")
		return
	var el := Heroes.element_of(id)
	var col := Heroes.element_color(el)
	# THE HOUSE SHEET (night round 4): a hand copy of the old drawer before; now UIKit.sheet_frame (drag, screen copy,
	# gesture inset, scrolls on a short phone), UPGRADE and Close pinned at the foot. After an upgrade (slide false) the
	# open sheet is refilled in place: a new frame would rise again
	var v: VBoxContainer = null
	var sfoot: VBoxContainer = null
	var close_cb := Callable()
	if not slide and is_instance_valid(_abl_layer) and not _abl_layer.has_meta("closing") and _abl_layer.has_meta("abl_body"):
		v = _abl_layer.get_meta("abl_body") as VBoxContainer
		sfoot = _abl_layer.get_meta("abl_foot") as VBoxContainer
		close_cb = _abl_layer.get_meta("abl_close")
		for c in v.get_children() + sfoot.get_children():
			c.get_parent().remove_child(c)
			c.queue_free()
	else:
		if is_instance_valid(_abl_layer):
			_abl_layer.queue_free()
		var fr := UIKit.sheet_frame(self, Callable(), Color(col, 0.8))
		_abl_layer = fr.layer
		v = fr.body
		sfoot = fr.foot
		close_cb = fr.close
		_abl_layer.set_meta("abl_body", v)
		_abl_layer.set_meta("abl_foot", sfoot)
		_abl_layer.set_meta("abl_close", close_cb)
	var ab: Dictionary = Heroes.ABILITIES.get(id, {})
	var have := Heroes.ability_ups(hero, id)
	# the head: the element, the move's name, whose it is and its cooldown
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var ei := TextureRect.new()
	ei.texture = UIKit.element_icon(el)
	ei.custom_minimum_size = Vector2(48, 48)
	ei.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(ei)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	nv.add_theme_constant_override("separation", 2)
	nv.add_child(UIKit.title(String(ab.get("name", "Ability")), 22, UIKit.TEXT))
	nv.add_child(UIKit.label(String(Heroes.ROSTER[id].name), 12, UIKit.SOFT))
	head.add_child(nv)
	v.add_child(head)
	# FLAVOUR + NUMBERS (Rudy 2026-12-02): what it is in a few words, then, small and quiet, what you get
	var what := UIKit.label(String(ab.get("text", "")), 14, UIKit.TEXT)
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(what)
	var ab_stats: Array = Heroes.ability_stats(id, have)   # his numbers with the upgrades he has bought
	ab_stats.append("Cooldown %d s" % roundi(_lv_ability_wait(_read(), id)))   # the wait he really has (levels, Star Chart, base, Lab)
	var abl := UIKit.stat_list(ab_stats, HORIZONTAL_ALIGNMENT_LEFT)
	v.add_child(abl)
	v.move_child(abl, what.get_index() + 1)
	# the three upgrades, in order: bought (tick), next (ringed), later (dim)
	var ups: Array = Heroes.ABILITY_UPS.get(id, [])
	for i in ups.size():
		var u: Dictionary = ups[i]
		var got: bool = i < have
		var next: bool = i == have
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.CARD_HI, 0.6 if (got or next) else 0.3), Color(col, 0.8) if next else UIKit.T_BORDER, 18, 1))
		var m := MarginContainer.new()
		for side in ["left", "right"]:
			m.add_theme_constant_override("margin_" + side, 12)
		for side in ["top", "bottom"]:
			m.add_theme_constant_override("margin_" + side, 9)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var mark := Control.new()
		mark.custom_minimum_size = Vector2(30, 30)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var n := i + 1
		mark.draw.connect(func():
			var c := Vector2(15, 15)
			if got:
				mark.draw_circle(c, 14.0, col)
				mark.draw_polyline(PackedVector2Array([c + Vector2(-6, 0), c + Vector2(-2, 5), c + Vector2(7, -5)]), UIKit.GOLD_INK, 3.0, true)
			else:
				mark.draw_arc(c, 13.0, 0.0, TAU, 32, Color(col, 0.9 if next else 0.35), 2.0, true)
				mark.draw_string(UIKit.title_font(), Vector2(0, 21.0), str(n), HORIZONTAL_ALIGNMENT_CENTER, 30.0, 15, Color(1, 1, 1, 0.95 if next else 0.4)))
		h.add_child(mark)
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 1)
		tv.add_child(UIKit.title(String(u.name), 15, UIKit.TEXT if (got or next) else UIKit.SOFT))
		var tl := UIKit.label(String(u.text), 12, UIKit.SOFT if (got or next) else Color(UIKit.SOFT, 0.6))
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(tl)
		h.add_child(tv)
		if not got:
			var price := UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), str(int(Heroes.ABILITY_UP_COST[i])), 13, (UIKit.TEXT if Heroes.shards(hero, id) >= int(Heroes.ABILITY_UP_COST[i]) else UIKit.RED) if next else UIKit.SOFT, 18.0)   # red when you are short of shards
			price.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(price)
		m.add_child(h)
		row.add_child(m)
		v.add_child(row)
	# what he holds against what the next one costs, and the one gold button
	var why := Heroes.why_not_ability_up(hero, id)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	var left := HBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if have < 3:   # have / need, green or red as on the LEVEL UP sheet; a tap says where shards come from (Sources)
		var held := _need_chip(UIKit.ic("mat_shard", "ic_shard"), "%d/%d" % [Heroes.shards(hero, id), Heroes.ability_up_cost(hero, id)], why == "")
		held.name = "AbilityShards"
		Sources.tap(held, "shards:" + id)
		left.add_child(held)
	else:
		left.add_child(UIKit.iconed(UIKit.ic("mat_shard", "ic_shard"), "%d shards" % Heroes.shards(hero, id), 13, UIKit.TEXT, 20.0))
	foot.add_child(left)
	var go := UIKit.gold_button("UPGRADE" if have < 3 else "ALL THREE BOUGHT", 16)
	go.custom_minimum_size = Vector2(210, 50)
	go.disabled = why != ""
	if why == "":
		go.pressed.connect(_on_ability_up)
	foot.add_child(go)
	sfoot.add_child(foot)
	if have < 3:   # short of shards: where they come from (the chip lists every place); else what else they buy
		sfoot.add_child(UIKit.label(("%s. His hero quests give them." % why) if why != "" else "Shards also pay for Ascend.", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(close_cb)
	sfoot.add_child(x)

func _on_ability_up() -> void:
	var id := _view_id
	var n := Heroes.ability_ups(hero, id)
	var why := Heroes.ability_up(hero, id)
	if why != "":
		_toast(why)
		return
	var data := _read()
	data["hero"] = Heroes.write(hero)
	_write_data(data)
	Sfx.play("level")
	_toast("%s: %s" % [String(Heroes.ABILITIES[id].name), String(Heroes.ABILITY_UPS[id][n].name)])
	_paint_hero()
	_ability_sheet(false)

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_ability")
func _dbg_cards_page(hero_id: String = "", tab: String = "0", card: String = "", lvl: String = "99") -> void:   # CAP_CALL="_dbg_cards_page|frost|6|storm_volley|3"
	var hid := hero_id if Heroes.ROSTER.has(hero_id) else _view_id
	var sv := _read()
	var layer := HeroCards.show(self, hid, sv)
	if int(tab) > 0:
		(layer.get_meta("pick_tab") as Callable).call(int(tab))
	if card != "":
		HeroCards.detail(self, card, {"hero": hid, "lvl": int(lvl), "shape": HeroCards.shape_of(hid),
			"pulse": Base.pulse_open(sv), "built": HeroCards._built(sv), "drone": DroneData.open(sv)})

func _dbg_ability() -> void:
	_ability_sheet()

func _dbg_level() -> void:   # capture hook: the Level Up sheet
	_level_sheet()

# WEAPON MASTERY (Mastery, 2026-11-13): the five steps of the class of the weapon in hand, on the
# Weapons screen: pips, the next step, the kills toward it, and one gold button once they are in.
func _mastery_card(cls: String, layer: Control) -> Control:
	var data := _read()
	var lv := Mastery.level(data, cls)
	var p := UIKit.panel(12)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.add_child(UIKit.label(GearData.weapon_name(String(GearData.CLASS_ITEM[Mastery.cls_of(cls)]), _hero_id()), 14, UIKit.TEXT))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	for i in Mastery.STEPS:   # five pips: gold = bought
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(18, 8)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if i < lv else (UIKit.CYAN if i == lv else Color(UIKit.CARD_HI, 0.9)), 4, Vector2.ZERO))
		head.add_child(pip)
	v.add_child(head)
	var nx := Mastery.next_step(data, cls)
	if nx.is_empty():
		var done := UIKit.label("Mastered. %s" % String(Mastery.track(cls)[Mastery.STEPS - 1].text), 12, UIKit.GOLD)
		done.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(done)
		p.add_child(v)
		return p
	var is_last := int(nx.n) == Mastery.STEPS
	var line := UIKit.label("Step %d  ·  %s: %s" % [int(nx.n), String(nx.name), String(nx.text)], 12, UIKit.GOLD if is_last else UIKit.SOFT)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(line)
	var have := Mastery.kills(data, cls)
	var need := int(nx.kills)
	if have < need:
		var bar := ProgressBar.new()
		bar.max_value = need
		bar.value = have
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 8)
		bar.add_theme_stylebox_override("background", UIKit.pill(Color(UIKit.CARD_HI, 0.9), 4, Vector2.ZERO))
		UIKit.glide_bar(bar)
		bar.add_theme_stylebox_override("fill", UIKit.pill(UIKit.CYAN, 4, Vector2.ZERO))
		v.add_child(bar)
		v.add_child(UIKit.label("%s / %s kills with this weapon" % [UIKit.num(have), UIKit.num(need)], 11, UIKit.MUTED))
	else:
		var why := Mastery.why_not(data, cls)
		var b := TabKit.price_btn("UNLOCK", int(nx.cost), why != "", why != "")   # (the one price pattern: verb + coin + number; here the kills are in, so only coins can be short: the number reads red)
		b.name = "MasteryGo"
		b.custom_minimum_size = Vector2(0, 50)
		b.pressed.connect(func():
			var d := _read()
			if Mastery.buy(d, cls):
				_write_data(d)
				coins = int(d.get("coins", 0))
				_paint_wallet()
				Sfx.play("upgrade")
				_milestone_toast("%s mastery step %d: %s" % [GearData.weapon_name(String(GearData.CLASS_ITEM[Mastery.cls_of(cls)]), _hero_id()), Mastery.level(d, cls), String(nx.name)])
				_weapons_screen(layer))
		v.add_child(b)
	p.add_child(v)
	return p

# ------------------------------------------------------------------ WEAPON CHIPS on the Weapon page (Chips, 2026-11-16)
# A chip is drawn as a SHAPE with a picture inside and almost no words: the shape says what kind
# it is (Chips.shape: hex = the weapon s own, triangle = hits harder, diamond = changes the
# shot s path, circle = a status or a helper), the colour says how rare. Sockets under the weapon
# and the tiles in the drawer are the same drawing.
class ChipTile extends Button:
	var shape := "hex"
	var col := Color(1, 1, 1)
	var tex: Texture2D
	var note := ""          # a few characters under the shape (a price, "Lv.20", "IN USE")
	var note_col := UIKit.SOFT
	var note_tex: Texture2D   # a tiny picture before the note: a coin (for sale) or a padlock (not yet)
	var label := ""         # its NAME, one line right under the shape (the chip sheet, w1_prep: no more unnamed symbols); cut with "..." when too long
	var label_col := UIKit.TEXT
	var tint := false       # Luna s white chip symbols: coloured by the chip s rarity
	var burst := -1.0      # 0 -> 1: a ring flying out, when a chip has just snapped in
	var lit := false        # a chip sits here / you have it
	var picked := false
	var plus := false       # an open, empty socket
	var lock := false
	var wire := false       # a socket: a thin line up to the weapon
	var t := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		set_process(burst >= 0.0)   # (the snap-in ring: an interaction, short)
		if plus:   # an open socket's slow pulsing outline: the shared kit's idle tier (parks when still, in Battery saver)
			UIStates.idle(self, func(dt: float) -> void:
				t += dt
				queue_redraw(), func() -> void:
				t = 0.0
				queue_redraw())

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
		if burst < 0.0:
			set_process(false)

	func _pts(c: Vector2, r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		var n := 6
		var a0 := PI / 6.0
		if shape == "shield":   # a hero chip (HeroChips)
			return HeroChips.shield(c, r * 0.95)
		match shape:
			"tri":
				n = 3
				a0 = -PI / 2.0
				r *= 1.12
				c.y += r * 0.14
			"dia":
				n = 4
				a0 = -PI / 2.0
				r *= 1.05
			"circ":
				n = 28
				a0 = 0.0
				r *= 0.92
		for i in n:
			out.append(c + Vector2.RIGHT.rotated(a0 + TAU * i / float(n)) * r)
		return out

	func _draw() -> void:
		var note_h := (15.0 if note != "" else 0.0) + (14.0 if label != "" else 0.0)
		var c := Vector2(size.x * 0.5, (size.y - note_h) * 0.5)
		var r := minf(size.x, size.y - note_h) * 0.43
		if shape == "shield" and HeroChips.frame() != null:   # every shield the same size, a note or not
			_draw_framed(Vector2(size.x * 0.5, (size.y - 15.0) * 0.5), minf(size.x * 0.95, size.y - 15.0) * 0.43)
			_draw_note()
			return
		if wire:
			draw_line(Vector2(c.x, 0.0), Vector2(c.x, c.y - r), Color(col, 0.4 if lit else 0.18), 1.0, true)
			c.y += 4.0
			r -= 4.0
		var pts := _pts(c, r)
		if picked:   # SELECTED: a filled halo of the selection light behind the socket, then the ring (never the ring alone)
			UIStates.draw_selected_halo(self, pts, c, 1.2)
		if burst >= 0.0:
			burst += get_process_delta_time() / 0.4
			if burst < 1.0:
				draw_arc(c, r * (1.0 + 0.9 * burst), 0.0, TAU, 32, Color(col.lerp(Color.WHITE, 0.4), 1.0 - burst), 2.0, true)
			else:
				burst = -1.0
		draw_colored_polygon(pts, Color(0.055, 0.085, 0.15))
		if lit:
			draw_colored_polygon(pts, Color(col, 0.16))
		var edge_a := 0.95 if lit else 0.3
		if plus:
			edge_a = 0.4 + 0.25 * (UIStates.pulse(t) * 2.0 - 1.0)
		var ring := PackedVector2Array(pts)
		ring.append(pts[0])
		draw_polyline(ring, Color(col, edge_a), 2.0 if lit else 1.2, true)
		if picked:
			var out := PackedVector2Array()
			for p in ring:
				out.append(c + (p - c) * 1.13)
			draw_polyline(out, Color(UIStates.SEL, 0.9), 1.4, true)   # SELECTED: the cool light (ui_states.gd)
		var s := r * (0.82 if shape == "tri" else 1.0) * (1.45 if tint else 1.0)   # her symbols carry a black margin: drawn larger to fill the shape
		var ic := c + (Vector2(0, r * 0.14) if shape == "tri" else Vector2.ZERO)
		if tex != null:
			var tc: Color = col.lerp(Color.WHITE, 0.45) if tint else Color.WHITE
			draw_texture_rect(tex, Rect2(ic - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(tc, 1.0 if lit else 0.38))
		elif plus:
			var pc := Color(col, 0.55 + 0.25 * (UIStates.pulse(t) * 2.0 - 1.0))
			draw_line(c - Vector2(8, 0), c + Vector2(8, 0), pc, 2.0, true)
			draw_line(c - Vector2(0, 8), c + Vector2(0, 8), pc, 2.0, true)
		_draw_note()

	# A HERO CHIP in Luna's shield (HeroChips.frame, tools/cut_hchips.gd): her dark metal tinted by the rarity
	# (the tint shows on the bright rims and rivets), her emblem in full colour on the inner slot. Not owned: the
	# shield and emblem dimmed. An open socket: the shield faint with a pulsing plus; a closed one: a padlock.
	func _draw_framed(c: Vector2, r: float) -> void:
		var fr: Texture2D = HeroChips.frame()
		var fh := r * 2.25
		var fw := fh * float(fr.get_width()) / float(fr.get_height())
		var rect := Rect2(c - Vector2(fw, fh) * 0.5, Vector2(fw, fh))
		var outline := PackedVector2Array()   # the shield's outline, fitted to her picture (the picked ring, the burst)
		for p in HeroChips.SHIELD:
			var v: Vector2 = p
			outline.append(c + Vector2(v.x / 0.84 * fw * 0.5, (v.y - 0.05) / 0.93 * fh * 0.5))
		if burst >= 0.0:
			burst += get_process_delta_time() / 0.4
			if burst < 1.0:
				var ring := PackedVector2Array()
				for p in outline:
					ring.append(c + (p - c) * (1.0 + 0.5 * burst))
				ring.append(ring[0])
				draw_polyline(ring, Color(col.lerp(Color.WHITE, 0.4), 1.0 - burst), 2.0, true)
			else:
				burst = -1.0
		var tint: Color = col.lerp(Color.WHITE, 0.2) * 1.35
		if lit:
			tint.a = 1.0
		elif plus:
			tint = Color(col.lerp(Color.WHITE, 0.3), 0.55 + 0.2 * (UIStates.pulse(t) * 2.0 - 1.0))
		elif lock:
			tint = Color(0.55, 0.6, 0.7, 0.45)
		else:   # not owned yet: her metal darker, still in its rarity
			tint = Color(col.lerp(Color(0.5, 0.55, 0.65), 0.35) * 0.8, 1.0)
		if picked:   # SELECTED: a filled halo of the selection light behind the shield, then the ring (never the ring alone)
			UIStates.draw_selected_halo(self, outline, c, 1.14)
		draw_texture_rect(fr, rect, false, tint)
		if picked:
			var out := PackedVector2Array()
			for p in outline:
				out.append(c + (p - c) * 1.1)
			out.append(out[0])
			draw_polyline(out, Color(UIStates.SEL, 0.9), 1.5, true)   # SELECTED: the cool light
		var ec := c + Vector2(0.0, (HeroChips.FRAME_EMBLEM_Y - 0.5) * fh)
		if tex != null:
			var s := fw * HeroChips.FRAME_EMBLEM_W * (0.7 if lock else 1.0)
			var a := 1.0 if lit else (0.8 if lock else 0.55)
			draw_texture_rect(tex, Rect2(ec - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, a))
		elif plus:
			var pc := Color(col, 0.6 + 0.25 * (UIStates.pulse(t) * 2.0 - 1.0))
			draw_line(ec - Vector2(8, 0), ec + Vector2(8, 0), pc, 2.0, true)
			draw_line(ec - Vector2(0, 8), ec + Vector2(0, 8), pc, 2.0, true)

	func _draw_note() -> void:
		if label != "":
			var lf := get_theme_default_font()
			var room := size.x - 2.0
			var px := 11 if lf.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x <= room else 10
			var txt := label
			var n := label.length()
			while n > 2 and lf.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:   # never cut by the tile's edge: "..." instead
				n -= 1
				txt = label.substr(0, n).strip_edges() + "…"
			draw_string(lf, Vector2(1.0, size.y - (17.0 if note != "" else 3.0)), txt, HORIZONTAL_ALIGNMENT_CENTER, room, px, label_col)
		if note != "":
			var f := get_theme_default_font()
			if note_tex != null:
				var tw := f.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				var x0 := (size.x - tw - 13.0) * 0.5
				draw_texture_rect(note_tex, Rect2(x0, size.y - 13.0, 11.0, 11.0), false, Color(1, 1, 1, 0.9))
				draw_string(f, Vector2(x0 + 13.0, size.y - 3.0), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, note_col)
			else:
				draw_string(f, Vector2(0.0, size.y - 3.0), note, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, note_col)

var _chip_pop := -1   # the socket a chip was just put into: it snaps in once
var _chip_note := ""  # "+  Frag": shown once beside ATK after a chip went in or out
var _ws_fx := ""       # the motion the Weapon page owes when it is next built: "swap" or "upgrade"
var _ws_new: Array = []  # this visit's NEW ladder rows (WeaponSteps.new_key): their chips stay while the page is open

# all five mastery steps of a weapon as a short track: done, next (kills to go), later
func _mastery_track(key: String) -> Control:
	var data := _read()
	var lv := Mastery.level(data, key)
	var kills := Mastery.kills(data, key)
	var steps: Array = Mastery.track(key)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)   # (w1_prep sweep: five readable rows, not five lines of small grey text)
	for i in steps.size():
		var done: bool = i < lv
		var nxt: bool = i == lv
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(10, 10)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.add_theme_stylebox_override("panel", UIKit.pill(UIKit.GOLD if done else (UIKit.CYAN if nxt else Color(UIKit.CARD_HI, 0.9)), 5, Vector2.ZERO))
		row.add_child(pip)
		var tl := UIKit.label("%s  ·  %s" % [String(steps[i].name), String(steps[i].text)], 13, UIKit.TEXT if done or nxt else UIKit.SOFT)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tl)
		var need := int(Mastery.KILLS[i])
		row.add_child(UIKit.label("done" if done else ("ready" if kills >= need and nxt else "%s kills" % UIKit.num(need)), 12, UIKit.GOLD if done else (UIKit.CYAN if nxt else UIKit.SOFT)))
		box.add_child(row)
	return box

# the sockets under the weapon: his three (hexes: the weapon's own chips, the Specialty or a chip) and, set apart after
# a thin line, the round CHIP SLOT (Chips.CHIP_SLOT, from weapon Lv.5 since decision 10.h: general chips only;
# LONGEVITY-MAP.md item 3a). A tap opens the drawer for that one
#
# THE ROUND SOCKET'S NEW CHIP (decision 10.h, 10 Dec 2026): the socket wears NEW until he taps it once, per hero. Save
# "new_seen" category SOCK_CAT, keys = hero ids. The first ask takes every hero whose weapon already had the socket
# under the old rule (Lv.SOCK_WAS) as seen, so an old save gets NEW only on the weapons at Lv.5-9 that gain it now.
const SOCK_CAT := "wsock"
const SOCK_WAS := 10
func _sock_new(hid: String) -> bool:
	if DevTools.on:
		return false
	var d := _read()
	if d.is_empty():
		return false
	var all: Dictionary = d.get("new_seen", {})
	if not all.has(SOCK_CAT):
		var had: Array = []
		var a := Arsenal.read(d)
		for h in Heroes.read(d).owned:
			if a.has(String(h)) and Arsenal.level(a, String(h), Arsenal.equipped(a, String(h))) >= SOCK_WAS:
				had.append(String(h))
		all[SOCK_CAT] = had
		d["new_seen"] = all
		if not d.has(VIEW_MARK):
			_write_data(d)
	return not Array(all[SOCK_CAT]).has(hid)
func _chip_sockets(wlayer: Control, hid: String, item: String) -> Control:
	var cls := GearData.weapon_class(item)
	var lv := _lvl(item)
	var ids: Array = Chips.fitted(_read(), hid, cls, lv)
	var can_fill := Chips.can_fill(_read(), hid, item, lv)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	for i in Chips.SLOT_COUNT:
		var chip_slot: bool = i == Chips.CHIP_SLOT
		if chip_slot:   # a thin lit line apart from his three
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(10, 0)
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(gap)
			var line := ColorRect.new()
			line.color = Color(UIKit.CYAN, 0.25)
			line.custom_minimum_size = Vector2(1, 46)
			line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(line)
			var gap2 := Control.new()
			gap2.custom_minimum_size = Vector2(10, 0)
			gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(gap2)
		var open: bool = Chips.slot_open(lv, i)
		var id := String(ids[i])
		var s := ChipTile.new()
		s.name = "ChipSlot" if chip_slot else "OwnSlot%d" % (i + 1)
		s.custom_minimum_size = Vector2(78, 78)
		s.shape = "circ" if chip_slot else "hex"
		s.wire = false   # (no line up to the weapon: Rudy 2026-12-02, the "circles leading into the weapon")
		s.lit = id != ""
		s.col = Chips.color(id) if id != "" else (UIKit.CYAN if chip_slot else UIKit.SOFT)
		s.plus = open and id == ""
		s.lock = not open
		if id != "":
			s.tex = _chip_tex(id, hid)
			s.tint = id != Chips.SPECIAL
			s.note = Chips.chip_name(id, hid, item)
			s.note_col = Chips.color(id).lerp(Color.WHITE, 0.35)
		elif not open:
			s.tex = load("res://icons/ui_padlock.png")
			s.note = "Lv.%d" % Chips.slot_level(i)
		elif chip_slot:
			s.note = "Any chip"
			s.note_col = Color(UIKit.CYAN, 0.8)
		UIKit.dot(s, s.plus and can_fill)   # an empty socket you could fill right now
		var sock_new: bool = chip_slot and open and _sock_new(hid)   # (10.h) the round socket he has not looked into yet
		if sock_new:
			_pin_new(s, Vector2(-2, -4))
		var slot := i
		s.pressed.connect(func():
			if open:
				if sock_new:
					Unlocks.opened({}, SOCK_CAT, hid)
					UIKit.unpin_new(s)
				_chip_sheet(wlayer, hid, item, slot)
			else:
				_milestone_toast("This chip slot opens at weapon Lv.%d" % Chips.slot_level(slot)))
		if i == _chip_pop:   # it snaps in
			s.burst = 0.0
			s.pivot_offset = Vector2(39, 39)
			s.scale = Vector2(1.5, 1.5)
			s.modulate = Color(2.2, 2.2, 2.2)
			var tw := s.create_tween().set_parallel(true)
			tw.tween_property(s, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(s, "modulate", Color.WHITE, 0.35)
		row.add_child(s)
	_chip_pop = -1
	return row

func _chip_tex(id: String, hid: String) -> Texture2D:
	if id == Chips.SPECIAL:
		var spt := _spec_pic(hid)   # his Specialty's own picture (Luna's fight art), else the rank mark
		return spt if spt != null else UIKit.ic("ic_rank", "st_atk")
	if Chips.OWN.has(id):
		return UIKit.ic("chip_core", "st_atk")   # Luna s core symbol for every weapon s own chips
	return UIKit.ic(String(Chips.def(id).get("icon", "st_atk")), "st_atk")

# the drawer: a grid of chip shapes, and ONE panel under it that says what the tapped chip does
func _chip_sheet(wlayer: Control, hid: String, item: String, slot: int, pick: String = "-") -> void:
	var old := wlayer.get_node_or_null("WeaponSheet")
	if old != null:
		old.name = "WeaponSheetOld"
		old.queue_free()
	var cls := GearData.weapon_class(item)
	var lv := _lvl(item)
	var data := _read()
	var now: Array = Chips.fitted(data, hid, cls, lv)
	# THREE GROUPS, NAMED CHIPS, NEVER AN EMPTY BOX (w1_prep, audit finding 4: it was seventeen unnamed symbols in one
	# grid over "Tap a chip for details"): YOURS (his, ready to fit), BUY (for sale at his stage), LATER (a stage or a
	# weapon level first). Every chip he owns or can buy wears its name. Display only: Chips' rules are untouched.
	var groups := {"yours": [], "buy": [], "later": []}
	for cid in Chips.offered(data, hid, item):
		var oid := String(cid)
		if slot == Chips.CHIP_SLOT and not Chips.CHIPS.has(oid):
			continue   # the chip slot: the general chips only (LONGEVITY-MAP.md item 3a)
		(groups[Chips.sheet_group(data, hid, lv, oid)] as Array).append(oid)
	if pick == "-":
		pick = String(now[slot])
	if pick == "":   # nothing sits in the slot: the first chip he can use is picked, so the words are there at once
		pick = Chips.first_pick(data, hid, cls, lv, slot, groups)
	var v := _weapon_sheet(wlayer, old == null, old as Control)
	v.add_child(UIKit.popup_title("Chip slot" if slot == Chips.CHIP_SLOT else "Slot %d" % (slot + 1)))
	for gk in ["yours", "buy", "later"]:
		var ids: Array = groups[gk]
		if ids.is_empty():
			continue
		var gh := UIKit.title(String(Chips.SHEET_GROUPS[gk]), 11, UIKit.SOFT)
		gh.name = "ChipGroup_" + gk
		v.add_child(gh)
		var grid := GridContainer.new()
		grid.name = "ChipGrid_" + gk
		grid.columns = 5
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 4)
		for cid2 in ids:
			var id := String(cid2)
			var lack: String = Chips.why_not_have(data, hid, lv, id)
			var general: bool = Chips.CHIPS.has(id)
			var c := ChipTile.new()
			c.name = "Chip_" + id
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.shape = Chips.shape(id)
			c.col = Chips.color(id)
			c.tex = _chip_tex(id, hid)
			c.tint = id != Chips.SPECIAL
			c.lit = lack == ""
			c.picked = id == pick
			if gk != "later":
				c.label = Chips.short_name(id, hid, item)
				c.label_col = UIKit.TEXT if lack == "" else UIKit.SOFT
			if now.has(id):
				c.note = "EQUIPPED" if String(now[slot]) == id else "IN USE"
				c.note_col = Chips.color(id).lerp(Color.WHITE, 0.35)
			elif lack != "":
				var bw := Chips.why_not_buy(data, id) if general else lack
				c.note = ("St.%d" % int(Chips.RARITY[Chips.rarity_of(id)].stage)) if bw.begins_with("Clear") else (UIKit.num(Chips.cost(id)) if general else lack.replace("Weapon ", ""))
				c.note_col = UIKit.GOLD if general and bw == "" else (SHORT if general and bw.ends_with("coins") else UIKit.MUTED)
				c.note_tex = load("res://icons/ui_padlock.png") if (bw.begins_with("Clear") or not general) else UIKit.ic("ic_coin")
			c.custom_minimum_size = Vector2(0, 62.0 + (14.0 if c.label != "" else 0.0) + (15.0 if c.note != "" or gk == "buy" else 0.0))
			c.pressed.connect(func(): _chip_sheet(wlayer, hid, item, slot, id))
			grid.add_child(c)
		v.add_child(grid)
	# the one panel of words
	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 16, Vector2(14, 10)))
	info.custom_minimum_size = Vector2(0, 92)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	info.add_child(iv)
	v.add_child(info)
	if old != null:   # another chip was tapped in the open drawer: its words fade up, the drawer itself stays
		UIKit.swap_in(iv, 0, 0.0, 0.14)
	if pick == "":
		var hl := UIKit.label("Tap a chip for details", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		hl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		iv.add_child(hl)
		return
	var pcol := Chips.color(pick)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	var pn := UIKit.title(Chips.chip_name(pick, hid, item), 16, pcol.lerp(Color.WHITE, 0.4))
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(pn)
	var try_c := _try_button()   # see this chip at work before fitting or buying it
	try_c.pressed.connect(func():
		var row: Array = now.duplicate()
		for ri in row.size():   # one shape at a time, and never the same chip twice
			if ri != slot and (String(row[ri]) == pick or ((pick == "shape2" or pick == "shape3") and (String(row[ri]) == "shape2" or String(row[ri]) == "shape3"))):
				row[ri] = ""
		row[slot] = pick
		_try_window(wlayer, hid, item, row))
	top.add_child(try_c)
	top.add_child(UIKit.chip(Chips.rarity_name(pick), pcol))
	iv.add_child(top)
	var pt := UIKit.label(Chips.text(pick, hid, item), 12, UIKit.TEXT)
	pt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iv.add_child(pt)
	# its ONE button
	var here: bool = String(now[slot]) == pick
	var other: bool = not here and now.has(pick)
	var p_lack: String = Chips.why_not_have(data, hid, lv, pick)
	var p_general: bool = Chips.CHIPS.has(pick)
	var p_buy: String = Chips.why_not_buy(data, pick) if p_general and p_lack != "" else ""
	var fit_why: String = Chips.why_not_fit(data, hid, cls, lv, slot, pick) if p_lack == "" and not here else ""
	var text := "FIT"
	var can := true
	if here:
		text = "TAKE OUT"
	elif other:
		text = "IN ANOTHER SLOT"
		can = false
	elif p_lack != "" and p_general:
		text = "BUY" if (p_buy == "" or not p_buy.begins_with("Clear")) else p_buy
		can = p_buy == ""
	elif p_lack != "":
		text = p_lack
		can = false
	elif fit_why != "":
		text = fit_why
		can = false
	# (the one price pattern, tab_kit.gd: a purchase reads BUY + the coin + the number, the number red when he is short)
	var buying: bool = text == "BUY"
	var go: Button = TabKit.price_btn("BUY", Chips.cost(pick), not can, not can) if buying else UIKit.gold_button(text, 14)
	go.name = "ChipGo"
	go.set_meta("word", text)
	go.custom_minimum_size = Vector2(0, 50)
	go.disabled = not can
	go.pressed.connect(func():
		var d := _read()
		_chip_note = ("−  %s" if here else "+  %s") % Chips.chip_name(pick, hid, item)
		if here:
			Chips.fit(d, hid, cls, lv, slot, "")
		elif p_lack != "":   # buy it; the drawer stays, the button turns into FIT
			_chip_note = ""
			if not Chips.buy(d, pick):
				return
			_write_data(d)
			coins = int(d.get("coins", 0))
			_paint_wallet()
			_repaint_upgrade(wlayer)
			Sfx.play("claim")
			_chip_sheet(wlayer, hid, item, slot, pick)
			return
		elif not Chips.fit(d, hid, cls, lv, slot, pick):
			return
		else:
			_chip_pop = slot
		_write_data(d)
		Sfx.play("upgrade")
		var sh := wlayer.get_node_or_null("WeaponSheet")   # the drawer drops away while the page behind it changes
		if sh != null:
			UIKit.close_sheet(sh)   # (phase 4: the house close, a SETTLE spring down from where it is)
		_weapons_screen(wlayer))
	v.add_child(go)

# ---- HERO CHIPS (hero_chips.gd, HERO-PROGRESSION-PLAN.md section 6, build step 6)
var _hc_layer: Control = null
var _hc_slot := 0        # the slot the drawer works on
var _hc_snap := -1       # the slot a chip just went into: its ring flies out once

# his five slots as small shields beside ATK and HP: lit in the chip's colour, an open one outlined, a closed one
# faint. A tap opens the drawer. 44 px tall to the finger, drawn 30 like the chips beside it
func _hero_chip_pill(id: String) -> Button:
	var d := _read()
	var row: Array = HeroChips.fitted(d, id)
	var n := HeroChips.slots(d, id)
	var b := Button.new()
	b.name = "HeroChipsBtn"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(118, 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		b.draw_style_box(UIKit.pill(UIKit.CARD_HI, 15, Vector2.ZERO), Rect2(0, 7, b.size.x, 30))
		for i in HeroChips.MAX_SLOTS:
			var c := Vector2(17.0 + i * 21.0, 22.0)
			var pts := HeroChips.shield(c, 9.0)
			var ring := PackedVector2Array(pts)
			ring.append(pts[0])
			var cid := String(row[i])
			if cid != "":
				var cc := HeroChips.color(cid)
				b.draw_colored_polygon(pts, Color(cc, 0.55))
				b.draw_polyline(ring, cc.lerp(Color.WHITE, 0.3), 1.5, true)
			elif i < n:
				b.draw_polyline(ring, Color(UIKit.SOFT, 0.75), 1.2, true)
			else:
				b.draw_polyline(ring, Color(1, 1, 1, 0.14), 1.0, true))
	b.pressed.connect(func(): _hero_chip_sheet())
	UIKit.press_fx(b)
	UIKit.dot(b, HeroChips.can_fill(d, id))   # an open slot and a chip that could go in it
	return b

# capture hook (CAP_CALL="_dbg_hchips|<pick>|<owned,ids>"): own those chips (a test save only), fit them into his
# open slots and open the drawer on <pick> ("-" = his slot's chip)
func _dbg_hchips(pick: String = "-", own: String = "") -> void:
	var d := _read()
	if own != "":
		var c := HeroChips.read(d)
		for oid in own.split(",", false):
			if not c.owned.has(oid):
				c.owned.append(oid)
		d["hero_chips"] = c
		var n := HeroChips.slots(d, _view_id)
		var i := 0
		for oid in own.split(",", false):
			if i < n:
				HeroChips.fit(d, _view_id, i, oid)
				i += 1
		_write_data(d)
	_hero_chip_sheet(-1, pick)

# THE DRAWER: his five sockets (tap one to work on it), the thirteen chips, ONE panel of words for the tapped
# chip, and ONE gold button (fit, take out, move here, buy). It stays open after a change, refilled in place.
func _hero_chip_sheet(slot: int = -1, pick: String = "-", slide: bool = true) -> void:
	var id := _view_id
	if not Heroes.owned(hero, id):
		return
	var d := _read()
	var row: Array = HeroChips.fitted(d, id)
	var n := HeroChips.slots(d, id)
	if slot < 0:   # opened fresh: the first empty open slot, else the first
		slot = 0
		for i in n:
			if String(row[i]) == "":
				slot = i
				break
	_hc_slot = clampi(slot, 0, maxi(n - 1, 0))
	if pick == "-":
		pick = String(row[_hc_slot])
	var v: VBoxContainer = null
	var sfoot: VBoxContainer = null
	var close_cb := Callable()
	if not slide and is_instance_valid(_hc_layer) and not _hc_layer.has_meta("closing") and _hc_layer.has_meta("hc_body"):
		v = _hc_layer.get_meta("hc_body") as VBoxContainer
		sfoot = _hc_layer.get_meta("hc_foot") as VBoxContainer
		close_cb = _hc_layer.get_meta("hc_close")
		for c in v.get_children() + sfoot.get_children():
			c.get_parent().remove_child(c)
			c.queue_free()
	else:
		if is_instance_valid(_hc_layer):
			_hc_layer.queue_free()
		var fr := UIKit.sheet_frame(self, Callable(), Color(Heroes.element_color(Heroes.element_of(id)), 0.8), {"name": "HeroChipSheet"})
		_hc_layer = fr.layer
		v = fr.body
		sfoot = fr.foot
		close_cb = fr.close
		_hc_layer.set_meta("hc_body", v)
		_hc_layer.set_meta("hc_foot", sfoot)
		_hc_layer.set_meta("hc_close", close_cb)
	v.add_theme_constant_override("separation", 10)
	# THE LOADOUT (SETTLED-2026-12-07.md): the Loadout rail button opens this drawer, the home of his Hero Chips; once
	# kits are open they sit on top (a tap puts a kit on, a tap on the one in use renames or saves over it)
	v.add_child(UIKit.popup_title("Loadout"))
	if Unlocks.open(d, "loadouts"):
		var kits := HBoxContainer.new()
		kits.name = "LoadoutKits"
		kits.add_theme_constant_override("separation", 8)
		var ks := Loadouts.read(d)
		var act := Loadouts.active(d)
		for ki in Loadouts.SLOTS:
			var kd: Dictionary = ks[ki]
			var kb := UIKit.ghost_button(String(kd.name) if kd.set else "+ Save", 12)
			kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kb.custom_minimum_size = Vector2(0, 40)
			if ki == act:
				kb.add_theme_stylebox_override("normal", UIKit.box(Color(UIKit.CYAN, 0.18), UIKit.CYAN, 12))
			var kidx := ki
			kb.pressed.connect(func():
				_on_loadout(kidx)
				if Heroes.owned(hero, _view_id):
					_hero_chip_sheet(-1, "-", false))
			kits.add_child(kb)
		v.add_child(kits)
	var chl := UIKit.label("HERO CHIPS", 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(chl)
	# his five sockets
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 8)
	for i in HeroChips.MAX_SLOTS:
		var open: bool = i < n
		var cid := String(row[i])
		var s := ChipTile.new()
		s.name = "HeroSocket%d" % i
		s.custom_minimum_size = Vector2(68, 80)
		s.shape = "shield"
		s.lit = cid != ""
		s.col = HeroChips.color(cid) if cid != "" else UIKit.SOFT
		s.plus = open and cid == ""
		s.lock = not open
		s.picked = open and i == _hc_slot
		if cid != "":
			s.tex = HeroChips.icon(cid)
			s.tint = HeroChips.has_art(cid)
		elif not open:
			s.tex = load("res://icons/ui_padlock.png")
			s.note = Gates.text(HeroChips.slot_star(id, i))
			s.note_col = Gates.step_color(HeroChips.slot_star(id, i))
		if i == _hc_snap:
			s.burst = 0.0   # it snaps in: a ring flies out (ChipTile draws it)
		var si := i
		s.pressed.connect(func():
			if si < HeroChips.slots(_read(), id):
				_hero_chip_sheet(si, "-", false)
			else:
				_milestone_toast("This slot opens at %s" % Gates.step_name(HeroChips.slot_star(id, si))))
		srow.add_child(s)
	_hc_snap = -1
	v.add_child(srow)
	# the thirteen chips
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	for pid in HeroChips.ORDER:
		var cid := String(pid)
		var have := HeroChips.owned(d, cid)
		var c := ChipTile.new()
		c.custom_minimum_size = Vector2(0, 76)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.shape = "shield"
		c.col = HeroChips.color(cid)
		c.tex = HeroChips.icon(cid)
		c.tint = HeroChips.has_art(cid)
		c.lit = have
		c.picked = cid == pick
		if row.has(cid):
			c.note = "EQUIPPED" if String(row[_hc_slot]) == cid else "IN USE"
			c.note_col = HeroChips.color(cid).lerp(Color.WHITE, 0.35)
		elif not have:
			var bw := HeroChips.why_not_buy(d, cid)
			c.note = ("St.%d" % HeroChips.stage_needed(cid)) if bw.begins_with("Clear") else UIKit.num(HeroChips.cost(cid))
			c.note_col = UIKit.GOLD if bw == "" else (SHORT if bw.ends_with("coins") else UIKit.MUTED)
			c.note_tex = load("res://icons/ui_padlock.png") if bw.begins_with("Clear") else UIKit.ic("ic_coin")
		c.pressed.connect(func(): _hero_chip_sheet(_hc_slot, cid, false))
		grid.add_child(c)
	v.add_child(grid)
	# the one panel of words
	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 16, Vector2(14, 10)))
	info.custom_minimum_size = Vector2(0, 76)
	var ih := HBoxContainer.new()   # the picked chip, large, beside its words
	ih.add_theme_constant_override("separation", 12)
	info.add_child(ih)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ih.add_child(iv)
	v.add_child(info)
	var go := UIKit.gold_button("", 15)
	go.name = "HeroChipGo"
	go.custom_minimum_size = Vector2(0, 50)
	if pick == "":
		var hl := UIKit.label("Tap a chip", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		hl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		iv.add_child(hl)
		go.text = "FIT"
		go.disabled = true
	else:
		var pcol := HeroChips.color(pick)
		if HeroChips.frame() != null:
			var big := ChipTile.new()
			big.name = "HeroChipBig"
			big.custom_minimum_size = Vector2(66, 86)   # (ChipTile keeps 15 px below for a note: none here)
			big.mouse_filter = Control.MOUSE_FILTER_IGNORE
			big.shape = "shield"
			big.col = pcol
			big.tex = HeroChips.icon(pick)
			big.lit = HeroChips.owned(d, pick)
			ih.add_child(big)
			ih.move_child(big, 0)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		var pn := UIKit.title(HeroChips.chip_name(pick), 16, pcol.lerp(Color.WHITE, 0.4))
		pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(pn)
		top.add_child(UIKit.chip(HeroChips.rarity_name(pick), pcol))
		iv.add_child(top)
		var pt := UIKit.label(HeroChips.text_for(pick, id) + ".", 13, UIKit.TEXT)
		pt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		iv.add_child(pt)
		var here: bool = String(row[_hc_slot]) == pick
		var other: int = row.find(pick) if not here else -1
		var buy_why := HeroChips.why_not_buy(d, pick)
		var have_p := HeroChips.owned(d, pick)
		if here:
			go.text = "TAKE OUT"
		elif not have_p:
			go.text = ("BUY  ·  %s coins" % UIKit.num(HeroChips.cost(pick))) if buy_why == "" else (buy_why if buy_why.begins_with("Clear") else "NEEDS %s coins" % UIKit.num(HeroChips.cost(pick)))
			go.disabled = buy_why != ""
		elif other >= 0:
			go.text = "MOVE HERE"
		else:
			go.text = "FIT"
		var p_slot := _hc_slot
		go.pressed.connect(func(): _hero_chip_go(id, p_slot, pick))
	sfoot.add_child(go)
	var x := UIKit.ghost_button("Close", 13)
	x.custom_minimum_size = Vector2(0, 40)
	x.pressed.connect(close_cb)
	sfoot.add_child(x)

# the drawer's gold button: buy (the drawer stays on that chip), take out, move here or fit
func _hero_chip_go(id: String, slot: int, pick: String) -> void:
	var d := _read()
	var row: Array = HeroChips.fitted(d, id)
	if not HeroChips.owned(d, pick):
		if not HeroChips.buy(d, pick):
			return
		_write_data(d)
		coins = int(d.get("coins", 0))
		_paint_wallet()
		Sfx.play("claim")
		_paint_hero()   # the pill's "can fill" dot and the LEVEL UP price colour follow the coins just spent
		_hero_chip_sheet(slot, pick, false)
		return
	if String(row[slot]) == pick:
		HeroChips.fit(d, id, slot, "")
	else:
		var other := row.find(pick)
		if other >= 0:
			HeroChips.fit(d, id, other, "")
		if not HeroChips.fit(d, id, slot, pick):
			return
		_hc_snap = slot
	_write_data(d)
	Sfx.play("upgrade")
	_paint_hero()   # the pill on the hero panel
	_hero_chip_sheet(slot, pick, false)

# capture hook: CAP_CALL="_dbg_hero_chips|1|heavy" opens the drawer on slot 2 with Heavy Hitter tapped
func _dbg_hero_chips(slot: String = "-1", pick: String = "-") -> void:
	_hero_chip_sheet(int(slot), pick)

# capture hook: the chip list for slot 3 on top of the Weapons screen
func _dbg_chips(slot: String = "2") -> void:   # CAP_CALL="_dbg_chips|3": the round chip slot (Chips.CHIP_SLOT)
	_weapons_screen()
	_chip_sheet(get_child(get_child_count() - 1), _hero_id(), gear.equipped["Weapon"], int(slot))

# one price as a small pill: a picture and a number, the number red when you have too few
func _cost_pill(icon: Texture2D, need: int, have: int) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.7), 12, Vector2(9, 4)))
	p.add_child(UIKit.iconed(icon, UIKit.num(need), 13, UIKit.RED if have < need and not DevTools.on else UIKit.TEXT, 16.0))
	return p

func _dbg_winfo() -> void:
	_weapons_screen()
	_weapon_info(get_child(get_child_count() - 1), _hero_id(), gear.equipped["Weapon"])

# HOW IT FIRES in plain words, one line (Rudy 2026-12-02: the old tags "Pairs", "3rd: Arc", "5th charged" said nothing)
const STREAM_LINE := {"slow": "slows the enemies it touches", "burn": "sets the enemies it touches burning", "ramp": "hits harder the longer it stays on an enemy",
	"arc": "jumps on to the enemies nearby", "drain": "heals you as it hits", "mark": "marks enemies so they take more damage"}
func _fire_line(hid: String, cls: String, eq: String = "") -> String:
	var key := Heroes.style_of(hid)
	if cls == "twin":
		return String(Shots.twin_trick(key)[1])
	if Shots.is_hero(key):
		var hs: Dictionary = Shots.hero_style(key, cls)
		if not hs.is_empty():
			return String(hs.text)
	match cls:
		"sidearm":
			var nth := _ordinal(_charge_every(hid, cls, eq))   # the live count: a reached step (Quick charge) and the mastery step Hair trigger each bring it sooner
			return ("Fast bolts that build up; every %s is charged" if key == "ion" else "Fast shots; every %s is charged") % nth
		"main":
			if Shots.shape_of(key, cls) != "stream":   # Nyx: bursts of blades
				return "Bursts of blades that mark their target"
			return "A short-range stream that " + String(STREAM_LINE.get(Shots.stream_fx(key), STREAM_LINE["slow"]))
		"heavy":
			return "A slow, heavy shell with a wide blast; every hit heals you a little" if key == "void" else "A slow, heavy shell with a wide blast"
	return ""

# THE STAGE'S CAPTION: his element and what it fires, in his colour; a tap opens how it fires (the old fire card's drawer)
func _fire_caption(wlayer: Control, hid: String, eq: String, cls: String, c: Color) -> Button:
	var b := Button.new()
	b.name = "FireCaption"
	b.text = "%s  ›" % Shots.text(Heroes.style_of(hid), cls)
	b.icon = UIKit.element_icon(String(Heroes.ROSTER[hid].element))
	b.add_theme_constant_override("icon_max_width", 22)
	b.add_theme_constant_override("h_separation", 8)
	b.add_theme_font_override("font", UIKit.title_font())
	b.add_theme_font_size_override("font_size", 16)
	var fc := c.lerp(Color.WHITE, 0.55)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	var n := UIKit.pill(Color(c, 0.1), 20, Vector2(16, 6))
	n.border_color = Color(c, 0.34)
	n.set_border_width_all(1)
	var p := UIKit.pill(Color(c, 0.22), 20, Vector2(16, 6))
	p.border_color = Color(c, 0.6)
	p.set_border_width_all(1)
	for st in ["normal", "hover", "focus"]:
		b.add_theme_stylebox_override(st, n)
	b.add_theme_stylebox_override("pressed", p)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(func(): _fire_sheet(wlayer, hid, eq))
	return b

# HOW IT FIRES, the drawer behind the caption: what it fires (big), one plain line, and how it fires right now
func _fire_sheet(wlayer: Control, hid: String, eq: String) -> void:
	var v := _weapon_sheet(wlayer)
	var cls := GearData.weapon_class(eq)
	var c := Heroes.element_color(_hero_el())
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 10)
	var eic := TextureRect.new()
	eic.texture = UIKit.element_icon(String(Heroes.ROSTER[hid].element))
	eic.custom_minimum_size = Vector2(30, 30)
	eic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	eic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(eic)
	top.add_child(UIKit.title(Shots.text(Heroes.style_of(hid), cls), 20, c.lerp(Color.WHITE, 0.55)))
	v.add_child(top)
	var line := UIKit.label(_fire_line(hid, cls, eq), 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(line)
	# how the weapon fires right now (its shape: a shape chip in a slot changes it), set apart
	var now_fi: Dictionary = WeaponSteps.form(eq, Heroes.style_of(hid), int(Chips.live(_read(), hid, cls, _lvl(eq)).form))
	var sl := UIKit.label("Now: %s" % String(now_fi.get("text", GearData.weapon_text(hid))), 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var trait_box := PanelContainer.new()
	trait_box.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 12, Vector2(12, 7)))
	trait_box.add_child(sl)
	v.add_child(trait_box)

# THE SPECIALTY'S PICTURE on the track and in its moment: Luna's fight art (fx/special/spec_*.png); a picture painted
# for this page, fx/special/icon_<hero>.png, comes first once it exists. Ember and the six newest have none yet: their
# node shows a gold star drawn in code until then.
const SPEC_PIC := {"frost": "globe", "sparks": "coil", "rook": "mark", "hollow": "rift", "nyx": "glaive", "orbit": "moon",
	"gizmo": "mine", "tundra": "icewall", "inkwell": "tentacle", "mirage": "foxfire", "blaze": "flare"}
func _spec_pic(hid: String) -> Texture2D:
	var own := "res://fx/special/icon_%s.png" % hid
	if ResourceLoader.exists(own):
		return load(own)
	if SPEC_PIC.has(hid):
		var p := "res://fx/special/spec_%s.png" % String(SPEC_PIC[hid])
		if ResourceLoader.exists(p):
			return load(p)
	return null

var _wt_pick := -1   # the track node whose panel shows (-1 = the next step); kept while the page is rebuilt

# THE TRACK CARD: the WeaponTrack (every step as a node) and ONE panel under it that says what the tapped node does
func _weapon_track(wlayer: Control, hid: String, eq: String, cls: String, c: Color, sdata: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.name = "WeaponTrackCard"
	var sb := UIStates.glass(18.0)   # the shared kit's glass (ui_states.gd part 4): dark, one thin cyan edge
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 12
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", UIKit.accented(sb, Color(c, 0.45)))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	var lv := _lvl(eq)
	var cap_lv := GearData.level_cap(GearData.rarity(gear, eq))
	var fit: Array = Chips.fitted(sdata, hid, cls, lv)
	var nodes: Array = []
	var nxt := -1
	for i in WeaponSteps.LEVELS.size():
		var at := int(WeaponSteps.LEVELS[i])
		var si := Chips.SLOT_LEVELS.find(at)
		var own := String(Chips.OWN[si]) if si >= 0 else ""
		var st := "locked"
		var sub := ""
		if lv >= at:
			st = "live" if own != "" and fit.has(own) else "done"
		elif nxt < 0:
			nxt = i
			st = "next"
			sub = ("%d Lv. to go" % (at - lv)) if at <= cap_lv else "Ascend first"
		nodes.append({"at": at, "big": si >= 0, "state": st, "sub": sub, "own": own})
	var sp_ok := Arsenal.special_earned(sdata, hid) or bool(sdata.get("special_test", false))
	nodes.append({"at": 0, "big": true, "state": ("live" if fit.has(Chips.SPECIAL) else "done") if sp_ok else "locked", "sub": "", "own": Chips.SPECIAL, "label": "Legendary"})
	if _wt_pick < 0 or _wt_pick >= nodes.size():
		_wt_pick = nxt if nxt >= 0 else nodes.size() - 1
	var tr := WeaponTrack.new()
	tr.name = "WeaponTrack"
	tr.col = c
	tr.nodes = nodes
	tr.lv = lv
	tr.pick = _wt_pick
	tr.sp_tex = _spec_pic(hid)
	tr.sp_on = sp_ok
	tr.sp_live = sp_ok and fit.has(Chips.SPECIAL)
	tr.ghost = _final_pic(hid) if _wpn_look_path(hid) == "" else null
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(tr)
	card.set_meta("track", tr)
	# the panel under it (one, always the same shape)
	var info := PanelContainer.new()
	info.name = "StepPanel"
	info.add_theme_stylebox_override("panel", UIKit.pill(Color(UIKit.CARD_HI, 0.6), 14, Vector2(12, 9)))
	info.custom_minimum_size = Vector2(0, 78)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 2)
	info.add_child(iv)
	col.add_child(info)
	# a bare button over each node takes the tap (placed once the track knows its width)
	var btns: Array = []
	for i in nodes.size():
		var nd: Dictionary = nodes[i]
		var b := Button.new()
		b.name = "StepSp" if int(nd.at) == 0 else "Step%d" % int(nd.at)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		var ii := i
		b.pressed.connect(func():
			_wt_pick = ii
			tr.pick = ii
			tr.queue_redraw()
			_wt_panel(iv, wlayer, hid, eq, cls, c, nodes[ii], true))
		tr.add_child(b)
		btns.append(b)
		if _ws_new.has(WeaponSteps.new_key(hid, int(nd.at))):   # reached on this visit: the NEW chip rides on its node
			var over := Control.new()
			over.name = "NewOver"
			over.mouse_filter = Control.MOUSE_FILTER_IGNORE
			over.set_anchors_preset(Control.PRESET_FULL_RECT)
			b.add_child(over)
			_pin_new(over, Vector2(-6, -2))
	var place := func():
		for i in btns.size():
			var bb: Button = btns[i]
			var w := 60.0
			bb.position = Vector2(tr.node_x(i) - w * 0.5, tr.cy() - 30.0)
			bb.size = Vector2(w, WeaponTrack.ROW_H - 10.0)
	tr.resized.connect(place)
	_wt_panel(iv, wlayer, hid, eq, cls, c, nodes[_wt_pick], false)
	return card

# the ONE panel under the track: the tapped step's name and line, and what can be done there (FIT a reached chip
# step that is not in a slot; Preview any locked step: the fight window with that step in, to WATCH it fire)
func _wt_panel(iv: VBoxContainer, wlayer: Control, hid: String, eq: String, cls: String, c: Color, nd: Dictionary, swap: bool) -> void:
	for ch in iv.get_children():
		ch.queue_free()
	var at := int(nd.at)
	var st := String(nd.state)
	var own := String(nd.get("own", ""))
	var is_sp := at == 0
	var tc := Chips.color(Chips.SPECIAL) if is_sp else c
	var name_t := ""
	var text_t := ""
	var extra := ""
	if is_sp:
		var spd: Dictionary = Arsenal.special(hid)
		name_t = String(spd.get("name", Arsenal.SPECIALTY))
		text_t = String(spd.get("text", ""))
		if st == "locked":
			extra = Arsenal.special_rule()
	else:
		var est: Dictionary = WeaponSteps.step(eq, Heroes.style_of(hid), WeaponSteps.LEVELS.find(at))
		name_t = String(est.get("name", ""))
		text_t = String(est.get("text", ""))
		if at == Heroes.CD_WEAPON_LV:   # COOLDOWNS FROM LEVELLING: the weapon's Lv.15 takes a little off the ability wait
			extra = "Also: " + Heroes.cd_line(Heroes.CD_WEAPON)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	iv.add_child(h)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 1)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	var nl := UIKit.title(name_t, 15, tc.lerp(Color.WHITE, 0.4) if st != "locked" else UIKit.TEXT)
	nl.clip_text = true
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(nl)
	top.add_child(UIKit.chip("Legendary" if is_sp else "Lv.%d" % at, tc))
	tv.add_child(top)
	var tl := UIKit.label(text_t, 12, UIKit.TEXT if st != "locked" else UIKit.MUTED)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(tl)
	if extra != "":
		tv.add_child(UIKit.label(extra, 11, UIKit.MUTED))
	h.add_child(tv)
	var right: Control = null
	match st:
		"live":
			right = UIKit.chip("IN USE", UIStates.USE)   # in use = warm (the state language), never the element colour alone
		"done":
			if own != "" and Chips.slots(_lvl(eq)) == 0:   # (the Specialty earned before the weapon's first slot)
				right = UIKit.chip("Slot at Lv.%d" % int(Chips.SLOT_LEVELS[0]), tc)
			elif own != "":   # reached, not in a slot: the drawer opens on it, ready to fit
				var fb := UIKit.teal_button("FIT", 13)
				fb.name = "StepFit"
				fb.custom_minimum_size = Vector2(76, 44)
				fb.pressed.connect(func(): _wt_fit(wlayer, hid, eq, own))
				right = fb
			else:
				right = UIKit.chip("ON", tc)
		_:   # locked or next: watch it fire before it is yours
			var pb := _try_button()
			pb.name = "StepPreview"
			pb.pressed.connect(func(): _wt_preview(wlayer, hid, eq, at, own))
			right = pb
	right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(right)
	if swap:   # another node was tapped: its words fade up, the panel itself stays
		UIKit.swap_in(h, 0, 0.0, 0.14)

# FIT from the track: the chip drawer opens on that slot with the step's chip picked (its FIT button does the rest)
func _wt_fit(wlayer: Control, hid: String, item: String, own: String) -> void:
	var cls := GearData.weapon_class(item)
	var lv := _lvl(item)
	var now: Array = Chips.fitted(_read(), hid, cls, lv)
	var slot := -1
	if own == "shape2" or own == "shape3":   # one shape at a time: it takes the other shape's place
		for i in 3:
			if String(now[i]) == "shape2" or String(now[i]) == "shape3":
				slot = i
	if slot < 0:
		for i in 3:
			if slot < 0 and Chips.slot_open(lv, i) and String(now[i]) == "":
				slot = i
	if slot < 0:
		slot = clampi(Chips.slots(lv) - 1, 0, 2)
	_chip_sheet(wlayer, hid, item, slot, own)

# PREVIEW from the track: the fight window with the weapon at that step's level (the Specialty: Lv.30, everything in),
# the step's chip in its slot and the own chips that level brings. Nothing of it is saved.
func _wt_preview(wlayer: Control, hid: String, item: String, at: int, own: String) -> void:
	_try_window(wlayer, hid, item, _wt_preview_row(hid, item, at, own), _wt_preview_lv(item, at), own == Chips.SPECIAL)

func _wt_preview_lv(item: String, at: int) -> int:
	return GearData.MAX_LEVEL if at == 0 else maxi(at, _lvl(item))

# the chips the preview of a track step fights with
func _wt_preview_row(hid: String, item: String, at: int, own: String) -> Array:
	var cls := GearData.weapon_class(item)
	var lv := _lvl(item)
	var to_lv := _wt_preview_lv(item, at)
	var row: Array = Chips.fitted(_read(), hid, cls, lv).duplicate()
	var want: Array = Chips.defaults(to_lv)
	if at == 0:   # the Specialty: the final form, its best shape and capstone in (the round chip slot as he has it)
		for i in 3:
			row[i] = want[i]
	for i in 3:
		var w := String(want[i])
		var shape_in := row.has("shape2") or row.has("shape3")
		if String(row[i]) == "" and w != "" and not row.has(w) and not ((w == "shape2" or w == "shape3") and shape_in):
			row[i] = w
	if own != "":
		var slot_of := {"shape2": 0, "shape3": 0, "cap": 1, Chips.SPECIAL: 2}
		for ri in row.size():
			var r := String(row[ri])
			if r == own or ((own == "shape2" or own == "shape3") and (r == "shape2" or r == "shape3")):
				row[ri] = ""
		row[int(slot_of.get(own, 0))] = own
	return row

static func _hide_empty_labels(n: Node) -> void:
	for c in n.get_children():
		if c is Label and (c as Label).text == "":
			(c as Label).visible = false
		_hide_empty_labels(c)

func _dbg_chipfit(chip: String = "Frag") -> void:   # CAP_CALL="_dbg_chipfit|Orbital Strike": a long name
	_chip_note = "+  " + chip
	_chip_pop = 2
	_weapons_screen()

func _dbg_wswap() -> void:
	_ws_fx = "swap"
	_weapons_screen()

func _dbg_wupgrade() -> void:
	_ws_fx = "upgrade"
	_weapons_screen()

# capture hooks for the weapon track: CAP_CALL="_dbg_wstep|0" taps the Specialty node ("|25" the Lv.25 one);
# "_dbg_wfire" opens the caption's drawer; "_dbg_wpreview|20" a step's Preview (0 = the Specialty)
func _dbg_wstep(at: String = "0") -> void:
	_weapons_screen()
	var wl := get_child(get_child_count() - 1)
	var b := wl.find_child("StepSp" if at == "0" else "Step" + at, true, false) as Button
	if b != null:
		b.pressed.emit()

func _dbg_wfire() -> void:
	_weapons_screen()
	_fire_sheet(get_child(get_child_count() - 1), _hero_id(), gear.equipped["Weapon"])

func _dbg_wpreview(at: String = "0") -> void:
	_weapons_screen()
	var at_i := int(at)
	var si := Chips.SLOT_LEVELS.find(at_i)
	var own := String(Chips.OWN[si]) if si >= 0 else (Chips.SPECIAL if at_i == 0 else "")
	_wt_preview(get_child(get_child_count() - 1), _hero_id(), gear.equipped["Weapon"], at_i, own)

# ------------------------------------------------------------------ THE TRY WINDOW (FightPreview, 2026-11-16)
# The real fight in a small window over the Weapon page: his hero, the weapon in hand and the
# three `chips` given (owned or not), flying itself against the bugs of the stage picked on
# Home. Only when asked for (a Try button), never by itself. Nothing in it is saved.
const LIVE_ON_PAGE := false   # the weapon firing at a target ON the page (WeaponShow.shot): moved into the Try window

func _try_button() -> Button:
	var b := UIKit.ghost_button("▶  Preview", 12)   # Rudy 2026-12-04: you watch it, you do not play it
	b.custom_minimum_size = Vector2(76, 34)
	UIKit.tap_tall(b, 44.0, 34.0)   # a 44 px finger area, drawn 34 as before (size check 2026-12-03)
	return b

# the save the window fights with: a copy, the `chips` in, and for a step from the track (_wt_preview) the weapon at
# that step's level and the Specialty let in
func _preview_save(hid: String, item: String, chips: Array, at_lv: int = 0, sp_test: bool = false) -> Dictionary:
	var d := FightPreview.make_save(_read(), hid, GearData.weapon_class(item), chips)
	if at_lv > _lvl(item):
		var pa := Arsenal.read(d)
		if pa.has(hid):
			pa[hid].levels[GearData.weapon_class(item)] = mini(at_lv, GearData.MAX_LEVEL)
			Arsenal.write(d, pa)
	if sp_test:
		d["special_test"] = true
	return d

func _try_window(wlayer: Control, hid: String, item: String, chips: Array, at_lv: int = 0, sp_test: bool = false) -> void:
	var old := wlayer.get_node_or_null("TryWindow")
	if old != null:
		return
	FightPreview.save = _preview_save(hid, item, chips, at_lv, sp_test)
	var layer := Control.new()
	layer.name = "TryWindow"
	layer.z_index = 10
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	wlayer.add_child(layer)
	var dim := Button.new()
	dim.set_meta("no_press", true)   # an overlay, not a button (no press, no tap sound)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.01, 0.02, 0.05, 0.82)
	for st in ["normal", "hover", "pressed", "focus"]:
		dim.add_theme_stylebox_override(st, ds)
	dim.pressed.connect(func(): UIKit.close_sheet(layer))
	layer.add_child(dim)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(mid)
	var card := PanelContainer.new()
	var cs := UIKit.box(UIKit.CARD, UIKit.T_BORDER, 22)
	cs.content_margin_left = 10
	cs.content_margin_right = 10
	cs.content_margin_top = 10
	cs.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", cs)
	mid.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	# the top line: the weapon, the chips in it, a way out
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.add_child(UIKit.label(GearData.weapon_name(item, hid) + ("  Lv.%d" % mini(at_lv, GearData.MAX_LEVEL) if at_lv > _lvl(item) else ""), 13, UIKit.TEXT))
	for cid in chips:
		if String(cid) != "":
			head.add_child(UIKit.chip(Chips.chip_name(String(cid), hid, item), Chips.color(String(cid))))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var x := UIKit.ghost_button("✕", 13)
	x.custom_minimum_size = Vector2(44, 44)
	x.pressed.connect(func(): UIKit.close_sheet(layer))
	head.add_child(x)
	v.add_child(head)
	var w := minf(size.x - 56.0, (size.y * 0.74 - 70.0) * FightPreview.VIEW.x / float(FightPreview.VIEW.y))
	v.add_child(FightPreview.make_view(card, w))
	v.add_child(UIKit.label("Tap outside to close", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	UIKit.pop_in(card)

func _dbg_try() -> void:
	_weapons_screen()
	var wl := get_child(get_child_count() - 1)
	_try_window(wl, _hero_id(), gear.equipped["Weapon"], Chips.fitted(_read(), _hero_id(), GearData.weapon_class(gear.equipped["Weapon"]), _lvl(gear.equipped["Weapon"])))

# capture hook for the motion pass: one second in, do what a tap would
# (CAP_CALL="_dbg_motion|wswap" / "wchip" on any page; "dbody" / "dlevel" / "dsupport" on the Drone tab)
func _dbg_motion(what: String = "wswap") -> void:
	if what.begins_with("w"):
		_weapons_screen()
	var wl := get_child(get_child_count() - 1)
	await get_tree().create_timer(1.0).timeout
	match what:
		"wswap":
			for cls in Arsenal.classes(_hero_id()):
				var id: String = GearData.CLASS_ITEM[cls]
				if GearData.owned(gear, id) and id != gear.equipped["Weapon"]:
					_ws_fx = "swap"
					_equip(id)
					break
			_weapons_screen(wl)
		"wchip":
			_chip_note = "+  Frag"
			_chip_pop = 0
			_weapons_screen(wl)
		"dbody":
			for id in DroneData.BODIES:
				if id != drone.body:
					drone.body = id
					break
			_refresh_drone()
		"dlevel":
			drone.level = int(drone.level) + 1
			_refresh_drone()
		_:
			drone["support"] = "medic" if String(drone.get("support", "")) != "medic" else ""
			_refresh_drone()

# ------------------------------------------------------------------ LOOKS (skins.gd)
# Rudy 2026-12-02: "more skins for the heroes, different themes, and different colours". A drawer from
# the Looks square: his looks as tiles (picture, name), the colourways of each as dots under it (the art's
# own average colour; a tap says its name), locked ones dimmed with where they come from. Tapping a look
# shows it on the platform at once; EQUIP (the gold button) keeps it. Cosmetic only.
var _looks_btn: Button = null
var _lk_sel := ""          # the look tapped in the drawer (previewed on the platform)
var _lk_grid: VBoxContainer = null   # the looks, a section per rung of the ladder
var _lk_note: Label = null
var _lk_main: Button = null
var _lk_alt: Button = null           # the second price, dark (skins.gd: Look Shards or crystals)
var _lk_pay := ""                    # what the gold button pays with: "crystals" or "shards" ("" = it equips)
var _lk_rungs: HBoxContainer = null
var _lk_wallet: Button = null
var _lk_layer: Control = null
var _lk_big: TextureRect = null   # the picked look, large, at the top of the drawer (the platform sits behind the dim)

func _looks_swatches(id: String) -> Array:
	var out: Array = []
	if not Heroes.ROSTER.has(id):
		return [UIKit.CYAN]
	for e in Skins.looks(id):
		out.append(Skins.swatch(id, String(e.key)))
	if out.size() < 3:
		out.append(Heroes.hero_color(id))
	if out.size() < 3:
		out.append(Heroes.element_color(Heroes.element_of(id)))
	return out

func _looks_sheet() -> void:
	var id := _view_id
	if not Heroes.owned(hero, id):
		return
	var data := _read()
	Skins.sync(data)
	_lk_sel = Skins.shown(data, id)
	var r := UIKit.sheet_frame(self, _looks_closed, Color(Heroes.hero_color(id), 0.8))
	_lk_layer = r.layer
	_lk_layer.name = "LooksSheet"
	var body: VBoxContainer = r.body
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(UIKit.popup_title("%s  ·  Looks" % String(Heroes.ROSTER[id].name)))
	body.add_child(top)
	# try it on: the picked look shown big in the drawer itself (behind the drawer the platform is dimmed
	# and blurred, too faint to judge a look by before paying for it)
	_lk_big = TextureRect.new()
	_lk_big.name = "LooksPreview"
	_lk_big.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lk_big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lk_big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_lk_big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stand := Control.new()
	stand.custom_minimum_size = Vector2(0, 200)
	stand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hc := Heroes.hero_color(id)
	stand.draw.connect(func():   # a pool of light behind him (rule 7)
		var c := Vector2(stand.size.x * 0.5, stand.size.y * 0.55)
		for i in 5:
			stand.draw_circle(c, 96.0 - i * 16.0, Color(hc, 0.035 + 0.02 * i)))
	stand.add_child(_lk_big)
	body.add_child(stand)
	_lk_note = UIKit.label("", 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)   # the picked look's name, under its picture
	_lk_note.name = "LooksNote"
	_lk_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_lk_note)
	# THE LOOK LADDER (skins.gd RUNGS): four rungs in a row, then the rule and his Look Shards, then the looks by rung
	_lk_rungs = HBoxContainer.new()
	_lk_rungs.name = "LooksLadder"
	_lk_rungs.add_theme_constant_override("separation", 6)
	body.add_child(_lk_rungs)
	var rule := HBoxContainer.new()
	rule.add_theme_constant_override("separation", 8)
	var rl := UIKit.label(Skins.RULE_TEXT, 12, UIKit.SOFT)
	rl.name = "LooksRule"
	rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule.add_child(rl)
	_lk_wallet = Button.new()   # his Look Shards: a tap says where they come from (sources.gd)
	_lk_wallet.name = "LookShards"
	_lk_wallet.focus_mode = Control.FOCUS_NONE
	_lk_wallet.custom_minimum_size = Vector2(84, 44)
	TouchPad.pad(_lk_wallet)   # (touch area 50 tall: REVIEW-fuelcap.md)
	for st in ["normal", "hover", "pressed", "focus"]:
		_lk_wallet.add_theme_stylebox_override(st, UIKit.pill(UIKit.CARD_HI, 14, Vector2(10, 2)))
	_lk_wallet.pressed.connect(func(): Sources.show(self, Skins.SHARD))
	rule.add_child(_lk_wallet)
	body.add_child(rule)
	_lk_grid = VBoxContainer.new()
	_lk_grid.name = "LooksTiers"
	_lk_grid.add_theme_constant_override("separation", 8)
	body.add_child(_lk_grid)
	_lk_main = UIKit.gold_button("EQUIP")
	_lk_main.name = "LooksMain"
	_lk_main.pressed.connect(_looks_main)
	(r.foot as VBoxContainer).add_child(_lk_main)
	_lk_alt = UIKit.teal_button("", 15)   # the other price (dark, second): Look Shards or crystals
	_lk_alt.name = "LooksAlt"
	_lk_alt.custom_minimum_size = Vector2(0, 46)
	_lk_alt.pressed.connect(_looks_alt)
	(r.foot as VBoxContainer).add_child(_lk_alt)
	_looks_paint()

func _looks_closed() -> void:
	PilotRig._gear_sig = ""
	PilotRig.set_gear(_vread())   # the preview ends: he wears what is equipped
	_paint_roster()
	if _looks_btn != null and is_instance_valid(_looks_btn):
		_looks_btn.queue_redraw()

func _looks_pick(key: String) -> void:
	_lk_sel = key
	_looks_paint()

func _looks_paint() -> void:
	if _lk_grid == null or not is_instance_valid(_lk_grid):
		return
	var id := _view_id
	var data := _read()
	PilotRig.look_dir = Skins.dir_of(id, _lk_sel)   # the platform shows it at once (a preview: nothing is saved)
	PilotRig._gear_sig = ""   # (so the next set_gear, whichever way the drawer goes, puts back what he has equipped)
	if _lk_big != null and is_instance_valid(_lk_big):
		var bp := _looks_pic(id, _lk_sel)
		_lk_big.texture = bp
		_lk_big.modulate = Color.WHITE
	if _showcase != null and is_instance_valid(_showcase):
		_showcase.queue_redraw()
	for c in _lk_grid.get_children():
		_lk_grid.remove_child(c)
		c.queue_free()
	_looks_ladder(id, data)
	var worn := Skins.shown(data, id)
	# the looks by rung: a small head ("1 · Colourway") and his looks of that rung, three to a row
	var by_rung := {}
	for e in Skins.looks(id):
		var t := int(e.tier)
		if not by_rung.has(t):
			by_rung[t] = []
		(by_rung[t] as Array).append(e)
	for r in Skins.RUNGS:
		var n := int(r.n)
		if not by_rung.has(n):
			continue
		var hd := UIKit.title("%d  ·  %s" % [n, String(r.name).to_upper()], 12, UIKit.SOFT)
		hd.name = "Rung%d" % n
		_lk_grid.add_child(hd)
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 10)
		g.add_theme_constant_override("v_separation", 10)
		_lk_grid.add_child(g)
		for e in by_rung[n]:
			var keys: Array = [String(e.key)]
			for cw in e.cws:
				keys.append(String(cw.key))
			var sel_here: bool = keys.has(_lk_sel)
			var show_key: String = _lk_sel if sel_here else String(e.key)
			g.add_child(_looks_tile(id, data, e, keys, show_key, sel_here, worn))
	# the gold button: EQUIP, WORN, a price, or where it comes from. A look for sale has TWO fixed prices: the gold
	# button pays with Look Shards when he has enough, else with crystals (with the real-money price: fair.gd);
	# the dark one below pays the other way. Never a random draw.
	var own := Skins.owned(data, id, _lk_sel)
	var inf := Skins.info(id, _lk_sel)
	_lk_main.disabled = false
	_lk_main.icon = null
	_lk_alt.visible = false
	_lk_alt.icon = null
	_lk_pay = ""
	if _lk_sel == worn:
		_lk_main.text = "WORN"
		_lk_main.disabled = true
	elif own:
		_lk_main.text = "EQUIP"
	elif Skins.parent_missing(data, id, _lk_sel) != "":   # a colourway needs its look first
		_lk_main.text = "Get %s first" % Skins.parent_missing(data, id, _lk_sel)
		_lk_main.disabled = true
	elif String(inf.source) == "store":
		var cp := int(inf.price)
		var sp := int(inf.shards)
		var have := Skins.shards(data)
		var c_text := "%d%s" % [cp, Fair.suffix(cp)]
		var s_text := ("%d" % sp) if have >= sp else ("%d / %d" % [have, sp])
		_lk_pay = "shards" if sp > 0 and have >= sp else "crystals"
		_lk_main.text = "BUY  " + (s_text if _lk_pay == "shards" else c_text)
		_lk_main.icon = Materials.icon(Skins.SHARD) if _lk_pay == "shards" else UIKit.ic("ic_crystal", "ui_crystal")
		_lk_main.add_theme_constant_override("icon_max_width", 22)
		if sp > 0:
			_lk_alt.visible = true
			_lk_alt.text = c_text if _lk_pay == "shards" else s_text
			_lk_alt.icon = UIKit.ic("ic_crystal", "ui_crystal") if _lk_pay == "shards" else Materials.icon(Skins.SHARD)
			_lk_alt.add_theme_constant_override("icon_max_width", 20)
	else:
		_lk_main.text = Skins.source_text(id, _lk_sel)
		_lk_main.disabled = true
	var note := String(inf.name)
	if String(inf.theme) != "" and String(inf.theme) != String(inf.name):
		note = "%s  ·  %s" % [String(inf.theme), String(inf.name)]
	if Skins.skin_of(_lk_sel) == Skins.GALACTIC and not own:
		note = "Galactic  ·  earned on hero quests"
	elif String(inf.source) == "event" and not own:
		note += "  ·  " + Skins.EVENT_NOTE
	if not Skins.has_fight(id, _lk_sel):
		note += "  ·  Menus only for now"
	_lk_note.text = note

# the ladder row: four rungs (skins.gd RUNGS). Lit gold = he has a look of it, white = one is painted for him,
# dim with "soon" = not painted yet (Galactic and Effects today). A tap says how the rung is had.
func _looks_ladder(id: String, data: Dictionary) -> void:
	if _lk_rungs == null or not is_instance_valid(_lk_rungs):
		return
	for c in _lk_rungs.get_children():
		_lk_rungs.remove_child(c)
		c.queue_free()
	const HOW := {1: "Colourways: recolours of a look", 2: "Galactic: earned on hero quests", 3: "Effects: a look's own shot colour", 4: "Themed: whole new looks"}
	for rg in Skins.rungs(data, id):
		var n := int(rg.n)
		var has: bool = bool(rg.has)
		var own: bool = bool(rg.own)
		var b := Button.new()
		b.name = "LadderRung%d" % n
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 48)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var col: Color = UIKit.GOLD if own else (UIKit.TEXT if has else UIKit.MUTED)
		var last: bool = n == Skins.RUNGS.size()
		b.draw.connect(func():
			var r := Rect2(Vector2.ZERO, b.size)
			b.draw_style_box(UIKit.box(Color(UIKit.CARD_HI, 0.85 if has else 0.45), Color(col, 0.6 if has else 0.2), 12, 1), r)
			var c := Vector2(16.0, b.size.y * 0.5)   # the rung's number in a ring
			b.draw_circle(c, 10.0, Color(col, 0.18))
			b.draw_arc(c, 10.0, 0.0, TAU, 24, Color(col, 0.9), 1.5, true)
			if not last:   # a short step to the next rung
				b.draw_line(Vector2(b.size.x - 1.0, b.size.y * 0.5), Vector2(b.size.x + 5.0, b.size.y * 0.5), Color(col, 0.35), 2.0))
		var num := UIKit.title(str(n), 12, col, HORIZONTAL_ALIGNMENT_CENTER)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		num.position = Vector2(6.0, 15.0)
		num.size = Vector2(20.0, 18.0)
		b.add_child(num)
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 30.0
		v.offset_right = -2.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", -2)
		var nm := UIKit.label(String(rg.name), 11, col)
		nm.clip_text = true
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(nm)
		var st_l := UIKit.label("Yours" if own else ("Open" if has else "Soon"), 10, UIKit.GOLD if own else UIKit.SOFT)
		st_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(st_l)
		b.add_child(v)
		b.pressed.connect(func(): UIKit.toast(self, String(HOW.get(n, ""))))
		_lk_rungs.add_child(b)
	if _lk_wallet != null and is_instance_valid(_lk_wallet):
		for c in _lk_wallet.get_children():
			_lk_wallet.remove_child(c)
			c.queue_free()
		var ic := UIKit.iconed(Materials.icon(Skins.SHARD), str(Skins.shards(data)), 14, UIKit.TEXT, 20.0)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.alignment = BoxContainer.ALIGNMENT_CENTER
		_lk_wallet.add_child(ic)

# a look's picture for the drawer: its pose, portrait or front frame (Rook's basic look has no portrait
# of its own: his front turn frame)
func _looks_pic(id: String, key: String) -> Texture2D:
	var tp := Skins.tile_path(id, key)
	if tp != "":
		return load(tp)
	if key == "basic":
		for bp in ["res://pilot_turn/commander_1.png"]:
			if ResourceLoader.exists(String(bp)):
				return load(String(bp))
	return null

func _looks_tile(id: String, data: Dictionary, e: Dictionary, keys: Array, show_key: String, sel_here: bool, worn: String) -> Control:
	var col := Heroes.hero_color(id)
	var own := Skins.owned(data, id, show_key)
	var glow := Skins.swatch(id, show_key)
	var b := Button.new()
	b.name = "Look_" + String(e.key)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(128, 214 if keys.size() > 1 else 176)   # (the dots row is 44 px: thumb-sized)
	var skey := "%s:%s" % [id, String(e.key)]   # a look he has just got: NEW until its tile is tapped
	if String(e.key) != "basic" and Skins.owned(data, id, String(e.key)) and Unlocks.is_new(data, "skin", skey):
		_pin_new(b, Vector2(-4, -4))
		b.pressed.connect(func():
			Unlocks.opened(data, "skin", skey)
			UIKit.unpin_new(b)
			_looks_new_chip())
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.draw.connect(func():
		var r := Rect2(Vector2.ZERO, b.size)
		b.draw_style_box(UIKit.box(Color(UIKit.CARD_HI, 0.9), Color(col, 0.95) if sel_here else Color(1, 1, 1, 0.07), 16, 2 if sel_here else 1), r)
		# a soft pool of light behind the picture (rule 7: no flat surface)
		for i in 4:
			b.draw_circle(Vector2(b.size.x * 0.5, 70.0), 52.0 - i * 10.0, Color(glow, 0.04 + 0.025 * i)))
	b.pressed.connect(func(): _looks_pick(show_key))
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 4
	v.offset_right = -4
	v.offset_top = 6
	v.offset_bottom = -6
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var tr := TextureRect.new()
	tr.texture = _looks_pic(id, show_key)
	tr.custom_minimum_size = Vector2(0, 112)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not own:
		tr.modulate = Color(0.45, 0.5, 0.6, 0.75)   # locked: dimmed
	v.add_child(tr)
	var inf := Skins.info(id, String(e.key))
	var nm := UIKit.title(String(inf.name), 13, UIKit.TEXT if own else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	nm.clip_text = true
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(nm)
	var own_look := Skins.owned(data, id, String(e.key))   # (the sub-label speaks for the look; the gold button for a colourway)
	var sub := "Worn" if show_key == worn else ("" if own_look else Skins.source_text(id, String(e.key)))
	var sl := UIKit.label(sub, 11, UIKit.GOLD if sub == "Worn" else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	sl.clip_text = true
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sl)
	# the colourways: a dot each (the first dot = the look as painted). Each dot is a 44 px touch target
	# (DESIGN-BAR); a tile holds three, so past three: two dots and a "+N" chip that steps through the rest
	if keys.size() > 1:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 0)
		var shown_keys: Array = keys.duplicate()
		if keys.size() > 3:
			var second: String = _lk_sel if keys.has(_lk_sel) and _lk_sel != String(keys[0]) else String(keys[1])
			shown_keys = [keys[0], second]
		for k in shown_keys:
			var ck := String(k)
			var d := Button.new()
			d.name = "Cw_" + ck.replace("/", "_")
			d.focus_mode = Control.FOCUS_NONE
			d.custom_minimum_size = Vector2(44, 44)
			TouchPad.pad(d)   # (touch area 50 x 50: REVIEW-fuelcap.md)
			for st in ["normal", "hover", "pressed", "focus"]:
				d.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			var dc := Skins.swatch(id, ck)
			var lit: bool = ck == _lk_sel
			var mine: bool = Skins.owned(data, id, ck)
			d.draw.connect(func():
				var cc := d.size * 0.5
				if lit:
					d.draw_arc(cc, 12.0, 0.0, TAU, 28, UIKit.TEXT, 2.0, true)
				d.draw_circle(cc, 8.0, Color(dc, 1.0 if mine else 0.4)))
			d.pressed.connect(func():
				_looks_pick(ck)
				UIKit.toast(self, String(Skins.info(id, ck).name)))
			row.add_child(d)
		if keys.size() > 3:
			var more := Button.new()
			more.name = "CwMore_" + String(e.key)
			more.focus_mode = Control.FOCUS_NONE
			more.custom_minimum_size = Vector2(44, 44)
			TouchPad.pad(more)   # (touch area 50 x 50: REVIEW-fuelcap.md)
			more.text = "+%d" % (keys.size() - 2)
			more.add_theme_font_override("font", UIKit.title_font())
			more.add_theme_font_size_override("font_size", 13)
			more.add_theme_color_override("font_color", UIKit.SOFT)
			for st in ["normal", "hover", "pressed", "focus"]:
				more.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			more.pressed.connect(func():
				var at := keys.find(_lk_sel)
				var nk := String(keys[(at + 1) % keys.size()]) if at >= 1 else String(keys[1])
				if at == keys.size() - 1:
					nk = String(keys[1])
				_looks_pick(nk)
				UIKit.toast(self, String(Skins.info(id, nk).name)))
			row.add_child(more)
		v.add_child(row)
	UIKit.press_fx(b)
	return b

func _looks_main() -> void:
	var id := _view_id
	var data := _read()
	var why := ""
	if Skins.owned(data, id, _lk_sel):
		why = Skins.equip(data, id, _lk_sel)
		if why == "":
			_write_data(data)
			Sfx.play("buy")
			UIKit.toast(self, "%s on" % String(Skins.info(id, _lk_sel).name))
	else:
		_looks_buy(_lk_pay if _lk_pay != "" else "crystals")
		return
	if why != "":
		Sfx.play("locked")
		UIKit.toast(self, why)
	_looks_paint()

# the dark button: the other price (Look Shards when the gold one pays crystals, and the other way)
func _looks_alt() -> void:
	_looks_buy("crystals" if _lk_pay == "shards" else "shards")

# buy the picked look with "crystals" or "shards", at its fixed price. A crystal price of LOOK_CONFIRM_FROM or more
# asks once first (the Store's rule, store.gd CONFIRM_FROM. Review 2026-12-05: the drawer has two price buttons now and
# the gold one pays shards or crystals by the balance, so a crystal spend is never one blind tap). A price he cannot
# pay goes straight through (the buy says why); the tests (headless) are never asked.
const LOOK_CONFIRM_FROM := 100
func _looks_buy(how: String) -> void:
	var id := _view_id
	var key := _lk_sel
	var data := _read()
	if how == "crystals" and _looks_ask(data, id, key):
		var inf := Skins.info(id, key)
		var cp := int(inf.price)
		if not await _confirm("Buy %s?" % String(inf.name), "%d crystals%s" % [cp, Fair.suffix(cp)], "Buy", true, UIKit.ic("ic_crystal", "ui_crystal")):
			return
		if not is_instance_valid(_lk_main) or _lk_sel != key or _view_id != id:
			return   # (the drawer closed or another look was picked meanwhile)
		data = _read()
	var why := Skins.buy_shards(data, id, key) if how == "shards" else Skins.buy(data, id, key)
	if why == "":
		_write_data(data)
		Sfx.play("buy")
		UIKit.toast(self, "%s is yours" % String(Skins.info(id, key).name))
		_paint_wallet()
	else:
		Sfx.play("locked")
		UIKit.toast(self, why)
	_looks_paint()

# does a crystal buy of this look ask first? (a look for sale he can pay, at LOOK_CONFIRM_FROM crystals or more; never
# in a headless test)
func _looks_ask(data: Dictionary, id: String, key: String) -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var inf := Skins.info(id, key)
	var cp := int(inf.price)
	return String(inf.source) == "store" and cp >= LOOK_CONFIRM_FROM and int(data.get("crystals", 0)) >= cp \
		and not Skins.owned(data, id, key) and Skins.parent_missing(data, id, key) == ""

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_looks|rook|ceremonial|1"): own and wear a look (a test save only), open the drawer
func _dbg_looks(id: String = "rook", key: String = "", open: String = "1", pick: String = "", shards: String = "", buy: String = "") -> void:
	var data := _read()
	if shards != "":   # (a test save: this many Look Shards held)
		Materials.add(data, Skins.SHARD, int(shards) - Skins.shards(data))
		_write_data(data)
	if key != "":
		Skins.grant(data, id, key)
		Skins.equip(data, id, key)
		_write_data(data)
	if Heroes.owned(Heroes.read(data), id) and _view_id != id:
		_view_hero(id)   # (R1: a look never puts its hero on duty)
	PilotRig._gear_sig = ""
	PilotRig.set_gear(_vread(data))
	if open == "1":
		_looks_sheet()
		if pick != "":
			_looks_pick(pick)
		if buy != "":   # (review capture: press a price button; "crystals" shows the ask-first sheet)
			_looks_buy(buy)

# the Looks square sits under the lowest square of the left column that shows (no hole where the
# Wingmate or the Loadout is not open yet). Worked out from the squares' fixed places (Loadout at
# SLOT_PX+30, Wingmate 84 below it), never from positions read mid-layout.
func _place_looks() -> void:
	_place_rail()   # (the Looks hanger sits in the stage's top corner: _place_rail places it with the rail)

# A LOOK HE HAS JUST GOT (2026-12-02): the gold NEW chip on the Looks square while one of his looks is new
# (Unlocks.news, category "skin", key "<hero>:<look>"); the look's own tile carries it too (_looks_tile)
func _looks_new_chip() -> void:
	if _looks_btn == null or not is_instance_valid(_looks_btn):
		return
	var d := _read()
	var any := false
	if _looks_btn.visible and Heroes.ROSTER.has(_view_id):
		for e in Skins.looks(_view_id):
			var ed: Dictionary = e
			var k := String(ed.key)
			if k != "basic" and Skins.owned(d, _view_id, k) and Unlocks.is_new(d, "skin", "%s:%s" % [_view_id, k]):
				any = true
				break
	if any:
		_pin_new(_looks_btn, Vector2(-2, -4))
	else:
		UIKit.unpin_new(_looks_btn)

# capture hooks (tools/dev/capture.gd): CAP_CALL="_dbg_elements|1" opens the Elements guide on a tab,
# "_dbg_loadout|0" one kit's sheet
func _dbg_elements(tab: String = "0") -> void:
	var sv := _read()
	ElementsChart.show(self, int(sv.get("selected_stage", sv.get("stage_unlocked", 1))), int(tab))

# "_dbg_element_one": the hero page's element chip tapped; "_dbg_weapon_el": the Weapon page with its Strong here pill tapped
func _dbg_element_one() -> void:
	var b := find_child("HeroElement", true, false) as Button
	if b != null:
		b.pressed.emit()

func _dbg_weapon_el() -> void:
	_weapons_screen()
	var b := find_child("ElementHere", true, false) as Button
	if b != null:
		b.pressed.emit()
# capture hook: the first-time guide on his element badge (Hints.tour "hero_element"), played again
func _dbg_hero_guide() -> void:
	var eb := _hero_tags.get_node_or_null("HeroElement") if _hero_tags != null else null
	if eb != null:
		Hints.tour(self, "hero_element", {"element": eb, "pic": UIKit.element_icon(String(eb.get_meta("el", "ion")))}, true)

func _dbg_loadout(i: String = "0") -> void:
	_loadout_box(int(i))

# every how many bolts a sidearm charges one, as the fight counts it: the weapon's reached step (WeaponSteps.form
# mods "charge"), then the mastery step Hair trigger (Mastery charge_minus; the same rule as battle.gd _weapon)
func _charge_every(hid: String, cls: String, eq: String) -> int:
	var sv := _read()
	var n := 5
	if eq != "":
		var f := int(Chips.live(sv, hid, cls, _lvl(eq)).form)
		var mods: Dictionary = WeaponSteps.form(eq, Heroes.style_of(hid), f).get("mods", {})
		n = int(mods.get("charge", 5))
	var mb: Dictionary = Mastery.bonus(sv, Arsenal.key(hid, cls))
	if int(mb.get("charge_minus", 0)) > 0:
		n = maxi(n - int(mb.get("charge_minus", 0)), 2)
	return n

# 2 -> "2nd", 3 -> "3rd", 4 -> "4th" (the charged-shot line)
static func _ordinal(n: int) -> String:
	if n % 100 >= 11 and n % 100 <= 13:
		return "%dth" % n
	match n % 10:
		1: return "%dst" % n
		2: return "%dnd" % n
		3: return "%drd" % n
	return "%dth" % n
