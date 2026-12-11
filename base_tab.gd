class_name BaseTab
extends VBoxContainer
# THE BASE TAB of the Heroes page (2026-11-30, Rudy: "just as clean as the hero menu ... easy to pick
# and choose the different buildings and what they do, so you don't have to read a paragraph").
# gear.gd keeps one of these in its Base box and calls refresh(); everything about the tab is here.
# Three sub-tabs in place of one long scroll (2026-12-05, Rudy: Themes is now Sets, and the Core tab is gone:
# "you cannot do anything there except Change Pod 1"):
#   LOADOUT    the base as it stands in the fight (BaseDeck) with the four fielded buildings ON it, and
#              one card for the pod picked: name, level as dots, one short line, "now -> next", one gold
#              LEVEL UP, Change, Details. Tap a pod to pick it; tap it again (or an empty one) to choose.
#              Under it, once the pulse is open, ONE Core Pulse row (what the pulse does now and its wait; it
#              was the Core tab), then the Research Lab tile.
#   BUILDINGS  all nine as picture cards: level, one icon + number for the job, the pod it stands on,
#              a padlock and the stage for the closed ones, NEW on one that just opened.
#   SETS       the building sets (Base.THEMES; the word on screen is Base.SET_WORD): each its four buildings as
#              pictures (the fielded ones lit), its 2 / 3 / 4 bonuses with the reached ones lit, and the Core Pulse
#              power the whole set gives.
# Choosing is always a comparison: the picker sheet shows the candidate against what stands there.
# No rule, price or number lives here: Base (base.gd) has them all. Short words: Base.LINE and friends.

var host                      # gear.gd: the save, the wallet, toasts, the cost button
static var sub := 0           # the sub-tab open (kept while the game runs)
var slot := 0                 # the pod picked on Loadout
var _tabs_slot: VBoxContainer
var _body: VBoxContainer
var _deck: BaseDeck = null
var _card_slot: VBoxContainer = null
var _grid: GridContainer = null
var _shown := -1              # the sub-tab _body holds now
var _sheet: Control = null    # the sheet open now (one at a time)
const NAMES := ["Loadout", "Buildings", Base.SETS_WORD]   # (sub 0 / 1 / 2; the third's word lives in base.gd)
const SUB_SETS := 2

func _init(h = null) -> void:
	host = h
	add_theme_constant_override("separation", 10)
	_tabs_slot = VBoxContainer.new()
	add_child(_tabs_slot)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	add_child(_body)

# ------------------------------------------------------------------ the save
func _data() -> Dictionary:
	var d: Dictionary = host._read()
	return d

func _coins() -> int:
	return int(host.coins)

func _stage() -> int:
	return int(host.t_unlocked)

func _open(i: int) -> bool:
	return Base.slot_open(i, _stage()) or DevTools.on

func _write(data: Dictionary, b: Dictionary) -> void:
	data["base"] = Base.write(b)
	host._write_data(data)
	host.coins = int(data.get("coins", 0))

# the buildings the player could build or has: what counts as "open now" for the NEW chip
func _open_ids(data: Dictionary) -> Array:
	var out: Array = []
	for id in Base.ORDER:
		if Base.can_build(data, String(id)) or Base.read(data).levels.has(id):
			out.append(String(id))
	return out

# the buildings that count with these four slots (on open pods)
func _on_for(slots: Array) -> Array:
	var on: Array = []
	for i in Base.SLOTS:
		if String(slots[i]) != "" and _open(i):
			on.append(String(slots[i]))
	return on

# the themes live with these four slots: {theme: step 2 / 3 / 4}
func _themes_for(slots: Array) -> Dictionary:
	return Base.themes_for(_on_for(slots))

# put `id` on a pod; a building that stood on another pod trades places with the one here, so the
# base never loses a building by a move (Base.place alone leaves the old pod empty)
func _place(b: Dictionary, at: int, id: String) -> void:
	var was := String(b.slots[at])
	var old: int = b.slots.find(id) if id != "" else -1
	Base.place(b, at, id)
	if old >= 0 and old != at and was != "" and _open(old):
		b.slots[old] = was

# ------------------------------------------------------------------ the tab
func refresh(arrive: bool = false) -> void:
	var data := _data()
	var back := Base.migrate(data)
	if back > 0 or not data.has("base"):
		data["base"] = Base.write(Base.read(data))
		host._write_data(data)
		host.coins = int(data.get("coins", 0))
		if back > 0:
			host._toast("Turrets retired: %s coins back for your base" % UIKit.num(back))
	if TabKit.mark_seen(data, "base", [], _open_ids(data)):   # the first visit: what is open now is not "new"
		host._write_data(data)
	host._paint_wallet()
	# AN EMPTY SLOT ASKED FOR (review of the first-hour fixes): the loss card's "Build on the base" and the goal line "A
	# base slot is free" open the Loadout on that empty pod, so its card's gold CHOOSE A BUILDING is the page's action
	var tr: Window = host.get_tree().root if host != null and host.is_inside_tree() else null
	if tr != null and tr.has_meta("base_slot"):
		var want := int(tr.get_meta("base_slot"))
		tr.remove_meta("base_slot")
		if want >= 0 and want < Base.SLOTS and _open(want):
			slot = want
			sub = 0
	if sub < 0 or sub >= NAMES.size():   # (a sub-tab that is gone: the old Core tab was 3)
		sub = 0
	var fresh: bool = arrive or _shown != sub
	_paint_tabs(data)
	if fresh:
		TabKit.clear(_body)
		_deck = null
		_card_slot = null
		_grid = null
		_shown = sub
	match sub:
		0: _loadout(data, fresh)
		1: _buildings(data, fresh)
		_: _themes(data, fresh)
	if fresh and not arrive:
		UIKit.swap_in(_body, 0, 6.0)

func _paint_tabs(data: Dictionary) -> void:
	var b := Base.read(data)
	var fresh_ids := _new_ids(data, b)
	var dots := [Research.open(data) and Research.wants(data), not fresh_ids.is_empty(), false]   # (the lab's dot: its tile is at the foot of Loadout)
	var names: Array = NAMES
	var sig := "%d|%s" % [sub, dots]
	if String(_tabs_slot.get_meta("sig", "")) == sig:
		return
	_tabs_slot.set_meta("sig", sig)
	TabKit.clear(_tabs_slot)
	_tabs_slot.add_child(UIKit.sub_tabs(names, sub, func(i: int):
		if i == sub:
			return
		sub = i
		Sfx.play("tap")
		refresh(), dots))

# THE ONE NEXT CARD of the Base page (2026-12-02): the next building or pod a stage opens (Unlocks.next_up "base")
func _next_under(box: Control, data: Dictionary) -> void:
	var old := box.get_node_or_null("NextUp")
	if old != null:
		box.remove_child(old)
		old.queue_free()
	var nc := UIKit.next_card(Unlocks.next_up(data, "base"))
	if nc != null:
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(nc)

func _new_ids(data: Dictionary, b: Dictionary) -> Array:
	var was: Array = TabKit.seen(data, "base", _open_ids(data))
	var out: Array = []
	for id in Base.ORDER:
		if not b.levels.has(id) and Base.can_build(data, String(id)) and not was.has(String(id)):
			out.append(String(id))
	return out

# ------------------------------------------------------------------ LOADOUT
func _loadout(data: Dictionary, fresh: bool) -> void:
	var b := Base.read(data)
	if fresh:
		_deck = BaseDeck.new()
		_deck.pod_tapped.connect(_on_pod)
		_body.add_child(_deck)
		_card_slot = VBoxContainer.new()
		_body.add_child(_card_slot)
	var choosing: bool = FM.choosing(data)   # THE FIRST MINUTES: no building yet, the first one is a choice of three
	if choosing:
		slot = 0
	var was: Array = _deck.pods
	var pods: Array = []
	var locked: Array = []
	for i in Base.SLOTS:
		var id := String(b.slots[i])
		var open := _open(i)
		var pd := {"open": open, "level": Base.level(b, id) if id != "" else 0, "flash": 0.0, "id": id}
		if id != "" and open:
			pd["col"] = Base.BUILDINGS[id].col
			pd["tex"] = Base.pic(id, int(pd.level))
			pd["evo"] = Base.has_evo(b, id)
		if not fresh and i < was.size() and id != "" and open:
			var old: Dictionary = was[i]
			if String(old.get("id", "")) != id or int(old.get("level", 0)) != int(pd.level):
				pd["flash"] = 1.0   # this pod just got its building, or a level: it flashes once
			else:
				pd["flash"] = float(old.get("flash", 0.0))
		if choosing and i == 0:
			pd["bare"] = true   # THE FIRST MINUTES: the pad that asks for the first building wears the deck's socket ring, no plus
		pods.append(pd)
		locked.append("")   # (a closed pod: no padlock and stage under it any more; its card names when it opens, 2026-12-02)
	var full := Base.full_theme_for(_on_for(b.slots))   # a whole theme: the base wears its colour
	# pod 1's beads to the core: only while pod 1 shapes the pulse (a whole theme or Nova Burst take its place)
	var pmark := "off" if not Base.pulse_open(data) else ("on" if Base.pulse_power(data) == String(b.slots[0]) else "")
	_deck.show_pods(pods, Base.theme_col(full) if full != "" else Color(0, 0, 0, 0), locked, slot, pmark)
	# THE FIRST MINUTES: asleep until the first building stands, the core's light out until the fight's lesson, the
	# socket ring on the pad while the choice is open (it keeps breathing when the guided walk was skipped)
	_deck.first_state(FM.sleep_of(data), 1.0 if FM.core_dark(data) else 0.0, 0 if choosing else -1, fresh)
	var old_id := String(_card_slot.get_meta("id", "-"))
	var old_lv := int(_card_slot.get_meta("lv", 0))
	TabKit.clear(_card_slot)
	var id_now := String(b.slots[slot]) if _open(slot) else ""
	var card := _pod_card(data, b, old_lv if old_id == id_now else -1)
	_card_slot.add_child(card)
	if Base.pulse_open(data):
		_card_slot.add_child(_pulse_row(data, b))
	if _open(slot):
		_next_under(_card_slot, data)
	_card_slot.set_meta("id", id_now)
	_card_slot.set_meta("lv", Base.level(b, id_now) if id_now != "" else 0)
	if not fresh and old_id != id_now:
		UIKit.swap_in(card, 0, 6.0)
	_lab_tile(data)   # the Research Lab at the foot (2026-12-04: it was on the Core tab)

func _on_pod(i: int) -> void:
	var b := Base.read(_data())
	var again: bool = i == slot
	if FM.choosing(_data()):   # THE FIRST MINUTES: any pad tapped before the first building = the choice of three
		Sfx.play("tap")
		if _open(i):
			first_build()
		return
	slot = i
	Sfx.play("tap")
	refresh()
	if _open(i) and (again or String(b.slots[i]) == ""):
		_picker(i)   # a second tap on a pod, or any tap on an empty one: choose what stands there

# THE CARD OF THE POD PICKED (SETTLED 7 Dec, "BASE TAB"; the page grammar: what is it, how strong, what next and
# what it costs). Since 9 Dec it is THE ONE PROGRESSION CARD (tab_kit.gd "pgcard"), the same rows as the Drone card and
# the Hero card, read top to bottom:
#   1. the building's picture at its look (Base.pic(id, lv)), its name (+ at most one small live set chip), its
#      level as a slim bar with the milestone ticks, and two small icon buttons: swap (Change) and i (Details);
#   2. ONE big line: "Shield +24% -> +32%", the next value larger and green;
#   3. the parts this level asks for, as chips with owned / needed (only on a level that asks for parts; a tap on a
#      chip opens "Where to find it"); the coins stay inside the gold button;
#   4. the milestone strip: the next milestone by name in gold ("Milestone Lv.5" + the perk, then "Milestone Lv.10:
#      <evolution>"), "N levels to go", and the next look's picture, small and dim, once Luna has painted it;
#   5. one gold LEVEL UP.
# The line of what it does, its sets and its pulse shape live in Details (building_sheet).
func _pod_card(data: Dictionary, b: Dictionary, from_lv: int) -> PanelContainer:
	var p := UIStates.card()   # the shared kit's info card (ui_states.gd part 2): the glass, one thin cyan edge
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	if not _open(slot):
		var nc := UIKit.next_card({"name": "Pod %d" % (slot + 1), "when": "stage %d" % int(Base.SLOT_OPENS_AFTER[slot]), "pic": UIKit.ic("ic_base")})
		nc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(nc)
		return p
	var id := String(b.slots[slot])
	if id == "" and FM.choosing(data):   # THE FIRST MINUTES: the first building, a choice of three, free
		v.add_child(UIKit.title("Your first building", 22, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
		var first := UIKit.gold_button("CHOOSE", 20)
		first.name = "FirstChoose"
		first.custom_minimum_size = Vector2(0, 56)
		UIStates.gold_corners(first)
		first.pressed.connect(first_build)
		v.add_child(first)
		return p
	if id == "":
		v.add_child(UIKit.title("Pod %d is empty" % (slot + 1), 22, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
		var pick := UIKit.gold_button("CHOOSE A BUILDING", 20)   # the same gold bar as LEVEL UP (gear.gd LEVEL_BTN_PX / _H), standing still
		pick.custom_minimum_size = Vector2(0, 56)
		UIStates.gold_corners(pick)   # (the card's ONE main action while the pod is empty: the shared kit's gold corners)
		pick.pressed.connect(func(): _picker(slot))
		v.add_child(pick)
		return p
	var def: Dictionary = Base.BUILDINGS[id]
	var col: Color = def.col
	var lv := Base.level(b, id)
	# 1. picture, name, level bar, swap and i
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(_lit_pic(Base.pic(id, lv), col, 62.0))
	var mid := VBoxContainer.new()
	mid.add_theme_constant_override("separation", 6)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var nrow := HBoxContainer.new()
	nrow.add_theme_constant_override("separation", 6)
	var nm := UIKit.title(String(def.name), 20, UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.fit(nm, 15)
	nrow.add_child(nm)
	var set_chip := _live_set_chip(data, id)
	if set_chip != null:
		set_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nrow.add_child(set_chip)
	mid.add_child(nrow)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 8)
	var lvl := UIKit.title("Lv.%d" % lv, 14, UIKit.TEXT)
	lvl.name = "Lv"
	lvl.custom_minimum_size = Vector2(40, 0)
	lrow.add_child(lvl)
	var bar := _lv_bar(lv, col)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lrow.add_child(bar)
	lrow.add_child(UIKit.title(str(Base.MAX_LEVEL), 12, UIKit.SOFT))
	mid.add_child(lrow)
	head.add_child(mid)
	var swap := _icon_btn(UIKit.ic("ic_exchange"), "", "Change")
	swap.pressed.connect(func(): _picker(slot))
	head.add_child(swap)
	var info := _icon_btn(null, "i", "Details")
	info.pressed.connect(func(): building_sheet(id))
	head.add_child(info)
	# 2. the one big line: what it gives now -> next
	var big := HBoxContainer.new()
	big.name = "BigLine"
	big.alignment = BoxContainer.ALIGNMENT_CENTER
	big.add_theme_constant_override("separation", 8)
	var bi := TabKit.pic(Base.stat_icon(id), 28.0)
	bi.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	big.add_child(bi)
	var now := UIKit.title("%s %s" % [Base.stat_name(id), Base.gain(id, lv)], 22, UIKit.TEXT)
	now.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	big.add_child(now)
	var nxt: Label = null
	if lv < Base.MAX_LEVEL:
		var ar := UIKit.label(TabKit.ARROW, 20, UIKit.SOFT)
		ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		big.add_child(ar)
		nxt = UIKit.title(Base.gain(id, lv + 1), 28, TabKit.GOOD)
		nxt.name = "Next"
		nxt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		big.add_child(nxt)
	if from_lv > 0 and from_lv != lv:   # it just went up (pgcard): the level answers, the value counts up from the old one
		UIKit.pulse(lvl, 1.4)           # and a small green delta rises off it ("+14%"), once
		TabKit.upgrade_value(now, "%s %s" % [Base.stat_name(id), Base.gain(id, from_lv)], now.text)
	# 3. the parts this level asks for, as chips (owned / needed; a tap: where to find it). The coins stay in the button.
	var parts: Dictionary = Base.level_parts(lv) if lv < Base.MAX_LEVEL else {}
	var chips: HBoxContainer = TabKit.need_chips(data, parts, 0, DevTools.on) if not parts.is_empty() else null
	# 5. the one gold button
	var up: Button = null
	if lv < Base.MAX_LEVEL:
		var why := Base.why_not_level(data, b, id)
		up = host._level_up_btn("LEVEL UP", Base.level_cost(lv), {})   # the hero page's LEVEL UP (phone note 7); its parts are the chips above it
		up.disabled = why != ""
		up.pressed.connect(func(): _level_up(id))
		Sources.tap_needs(up, parts, Base.level_cost(lv))   # short of a part: a tap on the dark button says where to find it
		# (no breathing: the hero page's LEVEL UP stands still; the bar growing and shrinking read as a glitch)
	# THE ONE PROGRESSION CARD (tab_kit.gd "pgcard"): head, strength, what this level asks for, the next milestone, ONE action
	TabKit.prog_rows(v, {"head": head, "big": big, "needs": chips, "milestone": _next_strip(id, lv), "action": up})
	return p

# a building's picture on a faint light of its own colour (a dark building on a dark card still reads)
func _lit_pic(tex: Texture2D, col: Color, px: float, dim: bool = false) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(px, px)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.draw.connect(func():
		var c := holder.size * 0.5
		var r: float = minf(holder.size.x, holder.size.y) * 0.5
		for i in 6:
			holder.draw_circle(c, r * (1.0 - i * 0.14), Color(col, (0.02 + 0.012 * i) * (0.5 if dim else 1.0)))
		holder.draw_arc(c, r - 1.0, 0.0, TAU, 48, Color(col, 0.18 if dim else 0.35), 1.5, true))
	var tr := TabKit.pic(tex, px * 0.86)
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = px * 0.07
	tr.offset_top = px * 0.07
	tr.offset_right = -px * 0.07
	tr.offset_bottom = -px * 0.07
	if dim:
		tr.modulate = Color(0.55, 0.6, 0.72, 0.75)
	holder.add_child(tr)
	return holder

# the level as a slim bar in the building's colour, with the milestone ticks (Lv.5 perk, Lv.10 evolution) in gold: the
# shared kit's LevelBar (ui_states.gd part 2), its ticks in the same state language as the Hero card's
func _lv_bar(lv: int, col: Color) -> Control:
	var bar := UIStates.LevelBar.new()
	bar.custom_minimum_size = Vector2(60, 14)
	bar.cap = Base.MAX_LEVEL
	bar.lv = lv
	bar.marks = [Base.PERK_LEVEL, Base.EVO_LEVEL]
	bar.col = col
	bar.thick = 6.0
	bar.glide(float(lv), float(mini(lv, Base.MAX_LEVEL)))
	return bar

# a small square icon button (the pod card's swap and i): the shared kit's rail / socket look, 44 px for a finger
func _icon_btn(tex: Texture2D, letter: String, nm: String) -> Button:
	var b := UIStates.icon_button(tex, letter, nm)
	TouchPad.pad(b)   # (the 44 square answers over 50 x 50, never over a neighbour: REVIEW-fuelcap.md)
	return b

# the one live set chip a pod card may carry: the set this building helps most right now ("3/4" and its symbol)
func _live_set_chip(data: Dictionary, id: String) -> Control:
	var live: Dictionary = Base.themes_live(data)
	var best := ""
	for th in Base.themes_of(id):
		if live.has(th) and (best == "" or int(live[th]) > int(live[best])):
			best = String(th)
	if best == "":
		return null
	return TabKit.live_chip(Base.theme_icon(best), "%d/4" % int(live[best]))

# THE MILESTONE STRIP (the progression card's "next milestone" row, pgcard): what the next milestone is called in gold
# ("Milestone Lv.5", "Milestone Lv.10: Aegis Dome"), how many levels away, its one line, and the look it brings (Luna's
# next picture, small and dim, once she has painted it). A calm sunk well, no coloured frame and nothing breathing: the
# level bar's own tick is the NEXT that pulses. The last one reached = a gold frame (the final form).
func _next_strip(id: String, lv: int) -> PanelContainer:
	var col: Color = Base.BUILDINGS[id].col
	var p := PanelContainer.new()
	p.name = "NextStrip"
	var final: bool = lv >= Base.EVO_LEVEL
	var sb := UIKit.box(Color(UIKit.GOLD, 0.1) if final else UIKit.T_INSET, Color(UIKit.GOLD, 0.9) if final else UIKit.T_BORDER, 16, 2 if final else 1)
	sb.content_margin_left = 10
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var at: int = Base.EVO_LEVEL if final else (Base.PERK_LEVEL if lv < Base.PERK_LEVEL else Base.EVO_LEVEL)
	var look_tex: Texture2D = Base.pic(id, at)
	var new_look: bool = final or look_tex != Base.pic(id, lv)
	if new_look:   # Luna's next look, dim until it is reached (the final form: lit)
		h.add_child(_lit_pic(look_tex, col, 46.0, not final))
	else:          # no new picture yet: the milestone's own sign
		var ic := TabKit.pic(UIKit.ic("q_star") if at == Base.EVO_LEVEL else Base.stat_icon(id), 30.0)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(ic)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 1)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	var hd: String
	var line: String
	if final:
		hd = Base.evo_name(id)
		line = String(Base.EVO_SHORT[id])
	elif at == Base.PERK_LEVEL:
		hd = "Milestone Lv.%d" % at
		line = String(Base.PERK_SHORT[id])
	else:
		hd = "Milestone Lv.%d: %s" % [at, Base.evo_name(id)]
		line = String(Base.EVO_SHORT[id])
	var hl := UIKit.title(hd, 14, UIKit.GOLD)
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.fit(hl, 12)
	top.add_child(hl)
	if final:
		top.add_child(UIKit.chip("MAX", UIKit.GOLD))
	else:
		var n := at - lv
		top.add_child(UIKit.title("%d level%s to go" % [n, "" if n == 1 else "s"], 12, UIKit.SOFT))
	words.add_child(top)
	var ll := UIKit.label(line, 12, UIKit.TEXT if final else UIKit.SOFT)
	ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(ll)
	h.add_child(words)
	return p

# a building's card wears its colour on the edge (the Sets cards' way), so the nine read apart before the
# pictures do; a card picked in the picker takes TabKit.mark's full edge instead (`a` = how strong)
func _edge(card: Button, col: Color, a: float) -> void:
	var sb := TabKit.card_style(col, false)
	sb.border_color = Color(col, a)
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	for st in ["normal", "hover", "pressed", "disabled"]:
		card.add_theme_stylebox_override(st, sb)
	card.set_meta("sel", false)

# ------------------------------------------------------------------ BUILDINGS
func _buildings(data: Dictionary, fresh: bool) -> void:
	var b := Base.read(data)
	if fresh:
		_grid = GridContainer.new()
		_grid.columns = 3
		_grid.add_theme_constant_override("h_separation", 8)
		_grid.add_theme_constant_override("v_separation", 8)
		_body.add_child(_grid)
	var fresh_ids := _new_ids(data, b)
	var old := {}
	for c in _grid.get_children():
		old[String(c.get_meta("id", ""))] = String(c.get_meta("sig", ""))
	TabKit.clear(_grid)
	for bid in Base.ORDER:
		var id := String(bid)
		var def: Dictionary = Base.BUILDINGS[id]
		var own: bool = Base.owned(b, id)
		var lv := Base.level(b, id)
		var o := {"tex": Base.pic(id, lv), "name": String(def.name), "col": def.col, "h": 138.0}
		if own:
			o["lv"] = lv
			o["job"] = [Base.stat_icon(id), Base.gain(id, lv)]
			o["up"] = Base.why_not_level(data, b, id) == ""
			if b.slots.has(id):
				o["badge"] = str(b.slots.find(id) + 1)
		elif not Base.can_build(data, id):
			continue   # not open yet: not shown (Rudy 2026-12-02); the Next card under the grid names the next one
		else:
			o["dim"] = true
			o["new"] = fresh_ids.has(id)
			var bc := Base.cost_of(data, id)   # (this save's own price: THE FIRST MINUTES, Base.cost_of)
			o["price"] = UIKit.price(UIKit.ic("ic_coin", "ui_coin"), bc, _coins() >= bc or DevTools.on, 13) if bc > 0 else UIKit.label("Free", 13, UIKit.TEXT)
		var card := TabKit.pick_card(o)
		_edge(card, def.col, 0.55 if own else 0.25)
		var sig := "%s|%d|%s|%s" % [own, lv, o.get("badge", ""), o.get("lock", "")]
		card.set_meta("id", id)
		card.set_meta("sig", sig)
		card.pressed.connect(func(): building_sheet(id))
		_grid.add_child(card)
		if not fresh and old.has(id) and String(old[id]) != sig:
			UIKit.pulse(card, 1.06)   # only the card that changed answers
	_next_under(_body, data)
	if fresh:
		UIKit.fade_rows(_grid)

# ------------------------------------------------------------------ SETS (Base.THEMES; called Themes on screen until 2026-12-05)
# One card a set: its symbol, name and how many of its four stand (2 / 3 / 4 lights it); the four
# building pictures (fielded = lit, not built = dark); the three steps as icon + number, the reached
# ones lit; the pulse the whole set gives. A whole theme wears its colour on the card's edge.
func _themes(data: Dictionary, fresh: bool) -> void:
	if not fresh:
		return
	var b := Base.read(data)
	var on: Array = _on_for(b.slots)
	var live: Dictionary = Base.themes_for(on)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	_body.add_child(rows)
	for th in Base.THEME_ORDER:
		rows.add_child(_theme_card(String(th), b, on, int(live.get(th, 0)), Base.pulse_open(data)))
	UIKit.fade_rows(rows)

func _theme_card(th: String, b: Dictionary, on: Array, step: int, p_open: bool) -> Button:
	var d: Dictionary = Base.THEMES[th]
	var tcol: Color = Base.theme_col(th)
	var n := Base.theme_count(th, on)
	var full: bool = n >= 4
	var row := Button.new()
	var sb := UIStates.glass(18.0, Color(0, 0, 0, 0))   # (the shared kit's glass; its edge the set's colour when it counts)
	if full:
		sb.border_color = Color(tcol, 0.9)
		sb.set_border_width_all(2)
		sb.bg_color = Color(tcol.darkened(0.82), 0.96)
	elif step > 0:
		sb.border_color = Color(tcol, 0.45)
	for st in ["normal", "hover", "pressed", "disabled"]:
		row.add_theme_stylebox_override(st, sb)
	row.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 12)
	m.add_child(v)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_child(m)
	# the head: symbol, name, count
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := TabKit.pic(Base.theme_icon(th), 30.0, step == 0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(ic)
	var nm := UIKit.title(String(d.name), 17, tcol if step > 0 else UIKit.TEXT)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(nm)
	var cnt := UIKit.chip("%d/4" % n, tcol if step > 0 else UIKit.SOFT)
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(cnt)
	v.add_child(head)
	# the four buildings
	var pics := HBoxContainer.new()
	pics.alignment = BoxContainer.ALIGNMENT_CENTER
	pics.add_theme_constant_override("separation", 10)
	pics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bid in Array(d.bld):
		var id := String(bid)
		var cell := Control.new()
		cell.custom_minimum_size = Vector2(54, 54)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lit: bool = on.has(id)
		var own: bool = b.levels.has(id) or DevTools.on
		var bc: Color = Color(Base.BUILDINGS[id].col)
		cell.draw.connect(func():
			var c := cell.size * 0.5
			cell.draw_circle(c, 26.0, Color(bc, 0.16) if lit else Color(1, 1, 1, 0.04))
			cell.draw_arc(c, 26.0, 0.0, TAU, 40, Color(tcol, 0.95) if lit else Color(1, 1, 1, 0.12), 2.0 if lit else 1.0, true))
		var pp := TabKit.pic(Base.pic(id, Base.level(b, id)), 40.0, not own)
		pp.set_anchors_preset(Control.PRESET_CENTER)
		pp.offset_left = -20.0
		pp.offset_right = 20.0
		pp.offset_top = -20.0
		pp.offset_bottom = 20.0
		if own and not lit:
			pp.modulate = Color(1, 1, 1, 0.5)
		cell.add_child(pp)
		pics.add_child(cell)
	v.add_child(pics)
	# the three steps: 2, 3, 4 as a small badge and icon + number pieces; reached = lit
	for s in [2, 3, 4]:
		var reached: bool = step >= int(s)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var badge := UIKit.chip(str(s), tcol if reached else Color(UIKit.SOFT, 0.6))
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(badge)
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 10)
		fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for piece in Base.theme_lines(th, int(s)):
			var it := UIKit.iconed(UIKit.ic(String(piece.icon)), "%s %s" % [String(piece.num), String(piece.what)], 12, UIKit.TEXT if reached else UIKit.SOFT, 15.0)
			it.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not reached:
				it.modulate = Color(1, 1, 1, 0.6)
			fl.add_child(it)
		line.add_child(fl)
		v.add_child(line)
	# the pulse a whole set gives
	var pl := HBoxContainer.new()
	pl.add_theme_constant_override("separation", 8)
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pchip := TabKit.live_chip(UIKit.ic("ic_energy"), "Pulse: %s" % String(d.pulse), full and p_open)
	pchip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pl.add_child(pchip)
	v.add_child(pl)
	var say: String = String(d.pulse_short) if full else ("Field all four for its pulse." if n >= 2 else "Field two or more to light it.")
	row.pressed.connect(func(): UIKit.toast(host, say, Base.theme_icon(th), tcol if full else UIKit.TEXT))
	UIKit.press_fx(row)
	# a Button does not grow with its content: size it to the margin box once laid out
	row.custom_minimum_size = Vector2(0, 0)
	m.minimum_size_changed.connect(func(): row.custom_minimum_size.y = m.get_combined_minimum_size().y)
	row.custom_minimum_size.y = m.get_combined_minimum_size().y
	return row

# ------------------------------------------------------------------ THE CORE PULSE ROW (on Loadout)
# 2026-12-05 (Rudy: the Core tab was pointless, "you cannot do anything there except Change Pod 1"): what is worth
# keeping of it is ONE compact row under the pod card, once the pulse is open: the power the pulse has now (a whole
# set's power, else Pod 1's extra, else a plain pulse) with its picture and one short line, its wait, and the taste
# 2 or 3 of a set add. Pod 1 is chosen on the deck above like any pod, so the row has no button of its own.
func _pulse_row(data: Dictionary, b: Dictionary) -> PanelContainer:
	var power := Base.pulse_power(data)   # a set (theme id), pod 1's building or ""
	var id := String(b.slots[0]) if _open(0) else ""
	var col: Color = UIKit.CYAN
	var tex: Texture2D = UIKit.ic("ic_energy")
	var dim := false
	var pname: String = Base.power_name(power)
	var what := ""
	var taste := Base.core_taste_for(_on_for(b.slots))   # CORE TAP: 2 or 3 of a set add a taste of its power
	if Base.THEMES.has(power):
		col = Base.theme_col(power)
		tex = Base.theme_icon(power)
		what = "%s · %s" % [Base.set_title(power), Base.power_short(power)]
	elif power != "":
		col = Color(Base.BUILDINGS[power].col)
		tex = Base.pic(power, Base.level(b, power))
		what = "Pod 1 · %s" % Base.power_short(power)
	else:
		dim = true
		what = "Pod 1 is empty" if id == "" else "Pod 1 adds no extra"
		if taste.is_empty() and id == "":   # (only with no set taste: else the row said "no extra" and then listed
			what += ": no extra"            #  one; the old Core tab had fixed that wording, 2026-12-04)
	var p := UIStates.glass_panel(18.0)   # (the shared kit's glass)
	p.name = "PulseRow"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var pic := TabKit.pic(tex, 44.0, dim)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(pic)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 1)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_child(UIKit.title("CORE PULSE", 11, UIKit.CYAN))
	words.add_child(UIKit.title(pname, 16, col if not dim else UIKit.TEXT))
	var wl := UIKit.label(what, 12, UIKit.SOFT)
	wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(wl)
	if not taste.is_empty():
		words.add_child(UIKit.label(Base.taste_text(taste), 12, Base.theme_col(String(taste.th))))
	h.add_child(words)
	var wait: float = float(Heroes.cd_total(data, Base.PULSE_WAIT).pulse) * (Base.NOVA_WAIT if power == "starfall" else 1.0)
	var cd := TabKit.stat_chip(UIKit.ic("q_clock", "tab_daily"), "%d s" % roundi(wait), "", 13)
	cd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(cd)
	return p

# THE RESEARCH LAB tile (2026-12-04: from the Core tab to the foot of Loadout; it is on Home too)
func _lab_tile(data: Dictionary) -> void:
	var old := _body.get_node_or_null("LabTile")
	if not Research.open(data):
		if old != null:
			_body.remove_child(old)
			old.queue_free()
		return
	if old != null:
		_body.move_child(old, -1)
		(old.get_node("LabBadge") as ResearchBadge).refresh()
		return
	var lab: Button = ResearchBadge.tile(func():
		get_tree().root.set_meta("lab_back", "res://hub.tscn")
		get_tree().root.set_meta("hub_tab", "NavGear")   # Back returns to Home on the Heroes tab (with its bar)
		get_tree().root.set_meta("gear_page", 1)
		UIKit.go(host, "res://research_page.tscn"))
	lab.name = "LabTile"
	_body.add_child(lab)
	(lab.get_node("LabBadge") as ResearchBadge).refresh()

# ------------------------------------------------------------------ sheets
func _open_sheet() -> Dictionary:
	if is_instance_valid(_sheet):
		_sheet.queue_free()
	var r := UIKit.sheet_frame(host)
	_sheet = r.layer
	_sheet.z_index = 30   # above the first-time hint card (z 20)
	return r

# two things side by side with an arrow between: what stands there now, what would
func _versus(a_tex: Texture2D, a_name: String, b_tex: Texture2D, b_name: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	for side in [[a_tex, a_name, false], [b_tex, b_name, true]]:
		var sv := VBoxContainer.new()
		sv.custom_minimum_size = Vector2(150, 0)
		sv.add_theme_constant_override("separation", 2)
		var tr := TabKit.pic(side[0], 64.0 if bool(side[2]) else 48.0)
		tr.custom_minimum_size = Vector2(0, 64)
		if not bool(side[2]):
			tr.modulate = Color(1, 1, 1, 0.75)
		sv.add_child(tr)
		var nl := UIKit.title(String(side[1]), 13, UIKit.TEXT if bool(side[2]) else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		nl.clip_text = true
		sv.add_child(nl)
		h.add_child(sv)
		if not bool(side[2]):
			var ar := UIKit.label(TabKit.ARROW, 20, UIKit.SOFT)
			ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(ar)
	return h

# CHOOSE what stands on a pod: the candidate against what is there, numbers side by side
func _picker(at: int) -> void:
	var data := _data()
	if FM.choosing(data):   # THE FIRST MINUTES: nothing is built yet, the choice of three takes the picker's place
		first_build()
		return
	var b := Base.read(data)
	var cur := String(b.slots[at])
	var r := _open_sheet()
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	var head := {"kicker": "Pod %d" % (at + 1), "title": "Choose a building"}
	if at == 0 and Base.pulse_open(data) and Base.full_theme(data) == "":   # (a full theme replaces pod 1's extra: review 2026-12-04)
		head["sub"] = "It also adds the Core Pulse extra."
	UIKit.sheet_head(body, head)
	var cmp := VBoxContainer.new()
	cmp.add_theme_constant_override("separation", 6)
	body.add_child(cmp)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	var go := UIKit.gold_button("PLACE", 17)
	go.custom_minimum_size = Vector2(0, 54)
	go.disabled = true
	foot.add_child(go)
	var pick := [""]
	var cards := {}
	var show_cmp := func():
		TabKit.clear(cmp)
		var id: String = pick[0]
		if id == "":
			if cur != "":
				var now := HBoxContainer.new()
				now.alignment = BoxContainer.ALIGNMENT_CENTER
				now.add_child(TabKit.stat_chip(Base.pic(cur, Base.level(b, cur)), "%s  Lv.%d" % [String(Base.BUILDINGS[cur].name), Base.level(b, cur)]))
				cmp.add_child(now)
			return
		var from: int = b.slots.find(id)
		cmp.add_child(_versus(Base.pic(cur, Base.level(b, cur)) if cur != "" else UIKit.ic("ic_base"), String(Base.BUILDINGS[cur].name) if cur != "" else "Empty pod", Base.pic(id, Base.level(b, id)), String(Base.BUILDINGS[id].name)))
		var after: Dictionary = {"slots": b.slots.duplicate(), "levels": b.levels}
		_place(after, at, id)
		var stays: bool = cur != "" and after.slots.has(cur)   # a trade of places: nothing leaves the base
		if cur != "" and not stays:
			cmp.add_child(TabKit.cmp_row(Base.stat_icon(cur), Base.stat_name(cur), Base.gain(cur, Base.level(b, cur)), "0", -1))
		if from < 0 or not _open(from):
			cmp.add_child(TabKit.cmp_row(Base.stat_icon(id), Base.stat_name(id), "0", Base.gain(id, Base.level(b, id)), 1))
		var t0 := _themes_for(b.slots)
		var t1 := _themes_for(after.slots)
		for th in Base.THEME_ORDER:   # a theme that changes step: its count now -> then
			var s0 := int(t0.get(th, 0))
			var s1 := int(t1.get(th, 0))
			if s0 != s1:
				cmp.add_child(TabKit.cmp_row(Base.theme_icon(th), Base.theme_name(th), ("%d/4" % s0) if s0 > 0 else "", ("%d/4" % s1) if s1 > 0 else "off", 1 if s1 > s0 else -1))
		if Base.pulse_open(data):   # what the pulse would be: a whole theme takes over, or pod 1 changes its shape
			var d_after := data.duplicate()
			d_after["base"] = Base.write(after)
			var p0 := Base.pulse_power(data)
			var p1 := Base.pulse_power(d_after)
			if p0 != p1:
				cmp.add_child(TabKit.cmp_row(UIKit.ic("ic_energy"), "Pulse", Base.power_name(p0), Base.power_name(p1), 0))
		if cmp.get_child_count() == 1:
			cmp.add_child(TabKit.cmp_row(UIKit.ic("ic_base"), "Trades places with pod %d" % (from + 1), "", "same bonuses", 0))
		UIKit.fade_rows(cmp)
	var n := 0
	for bid in Base.ORDER:
		var id := String(bid)
		if id == cur or not Base.owned(b, id):
			continue
		n += 1
		var def: Dictionary = Base.BUILDINGS[id]
		var o := {"tex": Base.pic(id, Base.level(b, id)), "name": String(def.name), "col": def.col, "h": 116.0, "lv": Base.level(b, id),
			"job": [Base.stat_icon(id), Base.gain(id, Base.level(b, id))]}
		if b.slots.has(id):
			o["badge"] = str(b.slots.find(id) + 1)
		var card := TabKit.pick_card(o)
		_edge(card, def.col, 0.55)
		cards[id] = card
		card.pressed.connect(func():
			pick[0] = id
			for k in cards:
				TabKit.mark(cards[k], Base.BUILDINGS[k].col, k == id)
				if k != id:
					_edge(cards[k], Base.BUILDINGS[k].col, 0.55)
			go.disabled = false
			Sfx.play("tap")
			show_cmp.call())
		grid.add_child(card)
	# (pgcard) THREE STATES, each with its own sign: ON A POD = the gold pod-number pill (above); AVAILABLE = plain;
	# NOT BUILT YET = dark with a padlock and "Build first" (only the ones open to build: a building whose stage has
	# not come stays hidden, Rudy 2026-12-02). A tap on one opens its Details, where BUILD is. It cannot be placed.
	for bid in Base.ORDER:
		var uid := String(bid)
		if Base.owned(b, uid) or not Base.can_build(data, uid):
			continue
		var udef: Dictionary = Base.BUILDINGS[uid]
		var ucard := TabKit.pick_card({"tex": Base.pic(uid, 1), "name": String(udef.name), "col": udef.col, "h": 116.0, "lock": "Build first"})
		ucard.name = "Unbuilt_" + uid
		ucard.pressed.connect(func():
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			building_sheet(uid))
		grid.add_child(ucard)
	if n == 0:
		grid.visible = false
		body.add_child(UIKit.empty_state("Nothing else is built yet.", UIKit.ic("ic_base")))
		go.text = "SEE BUILDINGS"
		go.disabled = false
		go.pressed.connect(func():
			UIKit.close_sheet(r.layer)
			sub = 1
			refresh())
	else:
		go.pressed.connect(func():
			if pick[0] == "":
				return
			var id: String = pick[0]
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, at, id)
			_write(d2, b2)
			Sfx.play("tap")
			var from_pt: Vector2 = (cards[id] as Control).get_global_rect().get_center()
			UIKit.close_sheet(r.layer)
			_fly_to_pod(id, at, from_pt))
	if cur != "":
		var rm := UIKit.ghost_button("Remove from pod", 13)
		rm.custom_minimum_size = Vector2(0, 50)   # (50: a finger's height; at 44 PLACE above it kept its own edge, pgcard device pass)
		rm.pressed.connect(func():
			var d2 := _data()
			var b2 := Base.read(d2)
			Base.place(b2, at, "")
			_write(d2, b2)
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			refresh())
		foot.add_child(rm)
	show_cmp.call()
	UIKit.fade_rows(grid)

# the building travels to its pod, then the pod flashes (the deck is told once it lands)
func _fly_to_pod(id: String, at: int, from_pt: Vector2) -> void:
	slot = at
	if sub != 0:
		sub = 0
		refresh(true)
		_deck.pods[at]["flash"] = 1.0
		return
	if not is_instance_valid(_deck):
		refresh()
		return
	TabKit.fly(host, Base.pic(id, Base.level(Base.read(_data()), id)), from_pt - host.get_global_rect().position, _deck.pod_screen(at) - host.get_global_rect().position, 72.0, 40.0, func(): refresh())

# ONE BUILDING: what it does, level by level, and the one thing to do with it
func building_sheet(id: String) -> void:
	var data := _data()
	if FM.choosing(data) and FM.TRIO.has(id):   # THE FIRST MINUTES: one of the three, before the choice: the choice itself
		first_build()
		return
	if TabKit.mark_seen(data, "base", [id], _open_ids(data)):
		host._write_data(data)
		_paint_tabs(data)
	var r := _open_sheet()
	_fill_building(r, id, -1)

func _fill_building(r: Dictionary, id: String, from_lv: int) -> void:
	var data := _data()
	var b := Base.read(data)
	var body: VBoxContainer = r.body
	var foot: VBoxContainer = r.foot
	TabKit.clear(body)
	TabKit.clear(foot)
	var def: Dictionary = Base.BUILDINGS[id]
	var own: bool = Base.owned(b, id)
	var lv := Base.level(b, id)
	var can: bool = Base.can_build(data, id)
	var o := {"title": String(def.name), "sub": Base.line(id), "pic_col": def.col}
	if from_lv < 0:
		o["pic"] = Base.pic(id, lv)
		o["pic_px"] = 92
	else:   # a level went in: the picture stays where it is (no second entrance)
		var keep := TabKit.pic(Base.pic(id, lv), 92.0)
		keep.custom_minimum_size = Vector2(0, 92)
		body.add_child(keep)
	UIKit.sheet_head(body, o)
	var lrow := HBoxContainer.new()
	lrow.alignment = BoxContainer.ALIGNMENT_CENTER
	lrow.add_theme_constant_override("separation", 8)
	var lvl := UIKit.title("Lv.%d" % lv if own else "Not built", 14, UIKit.TEXT if own else UIKit.SOFT)
	lrow.add_child(lvl)
	lrow.add_child(TabKit.pips(Base.MAX_LEVEL, lv if own else 0, def.col, [Base.PERK_LEVEL, Base.EVO_LEVEL]))
	if own and b.slots.has(id):
		lrow.add_child(UIKit.chip("Pod %d" % (b.slots.find(id) + 1), UIKit.CYAN))
	body.add_child(lrow)
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	var show_lv: int = maxi(lv, 1) if own else 1
	var stat := TabKit.stat_chip(Base.stat_icon(id), "%s %s" % [Base.stat_name(id), Base.gain(id, show_lv)], Base.gain(id, show_lv + 1) if own and lv < Base.MAX_LEVEL else "", 17)
	crow.add_child(stat)
	body.add_child(crow)
	if Base.pulse_cut(id, 1) > 0.0 and Base.pulse_open(data):   # COOLDOWNS FROM LEVELLING: the Reactor's levels also cut the Core Pulse wait (once the pulse is open)
		var prow := HBoxContainer.new()
		prow.alignment = BoxContainer.ALIGNMENT_CENTER
		prow.add_child(TabKit.stat_chip(UIKit.ic("ic_energy"), Heroes.cd_line(Base.pulse_cut(id, show_lv), "Pulse wait"),
			("-%d%%" % roundi(Base.pulse_cut(id, show_lv + 1) * 100.0)) if own and lv < Base.MAX_LEVEL else "", 14))
		body.add_child(prow)
	if from_lv > 0 and from_lv != lv:
		UIKit.pulse(lvl, 1.4)
		UIKit.pulse(stat, 1.12)
	if Base.has_tier_pic(id, 2) or Base.has_tier_pic(id, 3):   # Luna has painted its later looks: the three side by side
		body.add_child(_looks_row(id, lv if own else 0, def.col))
	# what else it can do: two milestones, its themes, its pulse shape; gold = live now
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	body.add_child(rows)
	rows.add_child(TabKit.mile_row(Base.pic(id, Base.PERK_LEVEL), "Lv.%d perk" % Base.PERK_LEVEL, String(Base.PERK_SHORT[id]), own and Base.has_perk(b, id), "Lv.%d" % Base.PERK_LEVEL))
	rows.add_child(TabKit.mile_row(Base.pic(id, Base.EVO_LEVEL), Base.evo_name(id), String(Base.EVO_SHORT[id]), own and Base.has_evo(b, id), "Lv.%d" % Base.EVO_LEVEL))
	var live: Dictionary = Base.themes_live(data)
	var on_now: Array = _on_for(b.slots)
	for th in Base.themes_of(id):   # the themes it belongs to: the others in it, and how many of four stand now
		var others: Array = []
		for ob in Array(Base.THEMES[th].bld):
			if String(ob) != id:
				others.append(String(Base.BUILDINGS[String(ob)].name))
		var on: bool = live.has(th)
		var cnt := UIKit.chip("%d/4" % Base.theme_count(th, on_now), Base.theme_col(th) if on else UIKit.SOFT)
		rows.add_child(TabKit.mile_row(Base.theme_icon(th), Base.set_title(th), "With " + ", ".join(others), on, "", cnt))
	var p_open: bool = Base.pulse_open(data)
	rows.add_child(TabKit.mile_row(UIKit.ic("ic_energy"), "+ %s" % Base.pulse_name(id), String(Base.PULSE_SHORT[id]), own and p_open and Base.pulse_power(data) == id, "Pod 1" if p_open else "Stage %d" % Base.PULSE_FROM))
	if from_lv < 0:
		UIKit.fade_rows(rows)
	# the one thing to do
	if not own:
		if not can:
			foot.add_child(UIKit.locked_chip_row("Stage %d" % Base.from_of(data, id)))
		else:
			var cost := Base.cost_of(data, id)   # (this save's own price: THE FIRST MINUTES)
			var bb: Button = host._level_up_btn("BUILD", cost, {})
			bb.disabled = _coins() < cost and not DevTools.on
			bb.pressed.connect(func():
				if _build(id):
					_fill_building(r, id, 0))
			Sources.tap_needs(bb, {}, cost)
			foot.add_child(bb)
	else:
		if lv < Base.MAX_LEVEL:
			if not Base.level_parts(lv).is_empty():   # (pgcard) the parts as chips over the button: owned / needed, a tap says where to find it
				var sheet_chips := TabKit.need_chips(data, Base.level_parts(lv), 0, DevTools.on)
				for sc in sheet_chips.get_children():   # (the gold button sits right under them here: their finger area leans up)
					sc.set_meta("pad_shift", Vector2(0, -4))
				foot.add_child(TabKit.gives_row("", sheet_chips))
			var up: Button = host._level_up_btn("LEVEL UP", Base.level_cost(lv), {})   # the hero page's LEVEL UP (phone note 7)
			up.disabled = Base.why_not_level(data, b, id) != ""
			up.pressed.connect(func():
				var was := Base.level(Base.read(_data()), id)
				if _level_up(id, true):
					if Base.level(Base.read(_data()), id) >= Base.EVO_LEVEL:
						UIKit.close_sheet(r.layer)
					else:
						_fill_building(r, id, was))
			Sources.tap_needs(up, Base.level_parts(lv), Base.level_cost(lv))
			foot.add_child(up)
		if not b.slots.has(id):
			var pl := UIKit.teal_button("Place on a pod", 14)
			pl.custom_minimum_size = Vector2(0, 46)
			pl.pressed.connect(func():
				UIKit.close_sheet(r.layer)
				_pod_sheet(id))
			foot.add_child(pl)
	var cb := UIKit.ghost_button("Close", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	foot.add_child(cb)

# THE THREE LOOKS of a building in Details (Base.tier): the ones reached lit, the one it wears in its colour's
# ring, the ones to come dim with the level that brings them
func _looks_row(id: String, lv: int, col: Color) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Looks"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 6)
	for n in [1, 2, 3]:
		var at := int(Base.TIER_FROM[n - 1])
		var reached: bool = lv >= at
		var wears: bool = reached and Base.tier(lv) == n
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		var pic := _lit_pic(Base.pic(id, at), col if wears else Color(col, 0.5), 58.0, not reached)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell.add_child(pic)
		cell.add_child(UIKit.title("Lv.%d" % at, 11, (col.lerp(Color.WHITE, 0.3) if wears else UIKit.TEXT) if reached else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		h.add_child(cell)
		if n < 3:
			var ar := UIKit.label(TabKit.ARROW, 16, UIKit.SOFT)
			ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(ar)
	return h

# WHICH POD for a building picked on the Buildings tab: the four pods with what stands on each
func _pod_sheet(id: String) -> void:
	var b := Base.read(_data())
	var r := _open_sheet()
	UIKit.sheet_head(r.body, {"title": "Which pod?", "pic": Base.pic(id, Base.level(b, id)), "pic_px": 72, "pic_col": Base.BUILDINGS[id].col, "sub": String(Base.BUILDINGS[id].name)})
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	r.body.add_child(row)
	var pod_tex: Texture2D = load("res://base/pod_1.png") if ResourceLoader.exists("res://base/pod_1.png") else UIKit.ic("ic_base")
	for i in Base.SLOTS:
		var cur := String(b.slots[i])
		var o := {"h": 112.0, "badge": str(i + 1), "col": Base.BUILDINGS[cur].col if cur != "" else UIKit.CYAN,
			"tex": Base.pic(cur, Base.level(b, cur)) if cur != "" else pod_tex, "name": String(Base.BUILDINGS[cur].name) if cur != "" else "Empty"}
		if not _open(i):
			o["lock"] = "Stage %d" % int(Base.SLOT_OPENS_AFTER[i])
			o["name"] = "Pod %d" % (i + 1)
		var card := TabKit.pick_card(o)
		card.disabled = not _open(i)
		card.pressed.connect(func():
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, i, id)
			_write(d2, b2)
			Sfx.play("tap")
			UIKit.close_sheet(r.layer)
			_fly_to_pod(id, i, Vector2.ZERO))
		row.add_child(card)
	var cb := UIKit.ghost_button("Cancel", 13)
	cb.custom_minimum_size = Vector2(0, 40)
	cb.pressed.connect(r.close)
	r.foot.add_child(cb)

# ------------------------------------------------------------------ THE FIRST BUILDING (THE FIRST MINUTES, 10 Dec)
# DESIGN-DECISIONS.md 0.10 row 10.b, SETTLED-2026-12-10.md "The first building is a CHOICE". A save of the new first
# minutes has no building until it chooses one here (FM.choosing). THREE cards rise out of the glowing pad, all on
# screen at once, the same size, none recommended, none picked for him: Shield Generator / Repair Bay / Armory, each
# Luna's picture, its name and ONE line (FM.LINE, no numbers; told apart by picture and words, never by colour alone).
# The small print says the other two come back (after stage 5 and after stage 8, Base.from_of once one is picked). One
# gold BUILD, live once a card is picked. BUILD: the building is his (free, Base.build writes save "fm_pick"), it
# flies down onto the pad, the other two dim and fold away, and the deck WAKES (BaseDeck.wake: a soft ring of light
# runs out across it, the page's light rises). A tap outside closes the choice: the pad keeps its socket ring and the
# card under the deck keeps its gold CHOOSE, with or without the guided walk.
# Reduce motion / Battery saver: no rise, no fold, no flight: the cards stand, the building is simply on its pad.
var _first: Control = null
const FIRST_DEAF_MS := 500   # the choice takes no tap for its first half second (a double tap on the pad picks nothing)
const FIRST_UNDER_GAP := 2.0    # (review 2) the choice stands this far under the deck when there is room
const FIRST_FLOOR := 10.0       # ... and keeps this much clear at the foot of the page

func first_open() -> bool:
	return is_instance_valid(_first) and not _first.is_queued_for_deletion() and not _first.has_meta("closing")

# where the socket pad is on the screen (guide_walk.gd lights it); Rect2() when the Loadout is not on show
func socket_rect() -> Rect2:
	if sub != 0 or not is_instance_valid(_deck) or not _deck.is_visible_in_tree():
		return Rect2()
	return _deck.socket_rect()

# `forced` (DESIGN-DECISIONS 10.l, "Yes, always build"): he was brought here because a fight cannot start without a
# first building (FM.gate). The same three cards; but a tap outside does not close them, and the phone's Back closes
# them and runs `on_back` (Home, where FIGHT leads here again). The building is free, none is picked for him.
func first_build(forced: bool = false, on_back: Callable = Callable()) -> void:
	if first_open():
		if forced and not _first.has_meta("built"):   # (already up from his own tap on the pad: it becomes the one that stays)
			_first.set_meta("forced", true)
			_first.set_meta("forced_back", on_back)
		return
	var data := _data()
	if not FM.choosing(data):
		return
	if sub != 0 or not is_instance_valid(_deck):
		sub = 0
		refresh(true)
	var moving: bool = BaseDeck.moving_ok() and DisplayServer.get_name() != "headless"
	var layer := Control.new()
	layer.name = "FirstBuild"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 30
	host.add_child(layer)
	layer.add_to_group("kit_modal")   # (a pop-up like any other: hub.gd _modals_up, the walk steps aside for it)
	_first = layer
	var close := func() -> void:
		if not is_instance_valid(layer) or layer.has_meta("closing"):
			return
		layer.set_meta("closing", true)
		if moving and layer.is_inside_tree():
			UIKit.mo().timed(layer, "modulate:a", 0.0, UIKit.MotionT.SHORT, UIKit.MotionT.STANDARD)
			layer.get_tree().create_timer(UIKit.MotionT.SHORT + 0.02).timeout.connect(func() -> void:
				if is_instance_valid(layer):
					layer.queue_free())
		else:
			layer.queue_free()
	if forced:
		layer.set_meta("forced", true)
		layer.set_meta("forced_back", on_back)
	# the phone's Back closes it (AppGuard.close_top_sheet); on the forced path it then goes back where he came from
	layer.set_meta("back", func() -> void:
		if layer.has_meta("built"):
			return   # (BUILD is pressed, the building is on its way to the pad: nothing to go back from)
		var fb: Variant = layer.get_meta("forced_back") if layer.has_meta("forced") and layer.has_meta("forced_back") else null
		close.call()
		if fb is Callable and (fb as Callable).is_valid():
			(fb as Callable).call())
	var dim := Button.new()
	dim.name = "Dim"
	dim.set_meta("no_press", true)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(UIKit.T_BG * 0.4, 0.74)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		dim.add_theme_stylebox_override(st, ds)
	# (review 1: the second tap of a quick double tap on the pad landed on the card rising out of it and PICKED it for
	# him, "none pre-selected" broken, or on the dim and closed the choice. The choice is deaf for its first half second.)
	var born := Time.get_ticks_msec()
	dim.pressed.connect(func() -> void:
		if Time.get_ticks_msec() - born >= FIRST_DEAF_MS and not layer.has_meta("forced"):   # (10.l: on the forced path a tap outside closes nothing)
			close.call())
	layer.add_child(dim)
	var col := VBoxContainer.new()
	col.name = "Choice"
	col.add_theme_constant_override("separation", 12)
	col.anchor_left = 0.0
	col.anchor_right = 1.0
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.offset_left = 12.0
	col.offset_right = -12.0
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(col)
	var head := UIKit.title("Choose your first building", 20, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	var row := HBoxContainer.new()
	row.name = "Cards"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var card_w: float = floorf(((host.size.x if host.size.x > 0.0 else 480.0) - 24.0 - 16.0) / 3.0)
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row)
	var small := UIKit.label("The other two come back after stage %d and after stage %d." % [int(FM.BACK_STAGE[0]), int(FM.BACK_STAGE[1])], 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	small.name = "SmallPrint"
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	small.custom_minimum_size = Vector2(0, 34)
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(small)
	var go := UIKit.gold_button("BUILD", 20)
	go.name = "FirstBuildGo"
	go.custom_minimum_size = Vector2(0, 56)
	go.disabled = true
	col.add_child(go)
	var pick := [""]
	var cards := {}
	for bid in FM.SHOW:   # (10.l: Shield Generator, Armory, Repair Bay. Only where they stand: the lock-back rule keeps FM.TRIO)
		var id := String(bid)
		var def: Dictionary = Base.BUILDINGS[id]
		var card := Button.new()
		card.name = "First_" + id
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # (the same width to the pixel: never one a pixel wider than the others)
		card.custom_minimum_size = Vector2(card_w, 206)
		card.clip_contents = true
		card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_edge(card, def.col, 0.4)
		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 8.0
		cv.offset_right = -8.0
		cv.offset_top = 12.0
		cv.offset_bottom = -10.0
		cv.add_theme_constant_override("separation", 6)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic := _lit_pic(Base.pic(id, 1), def.col, 88.0)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(pic)
		var nm := UIKit.title(String(def.name), 14, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.custom_minimum_size = Vector2(0, 36)
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(nm)
		var ln := UIKit.label(String(FM.LINE[id]), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ln.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(ln)
		card.add_child(cv)
		cards[id] = card
		card.pressed.connect(func():
			if Time.get_ticks_msec() - born < FIRST_DEAF_MS or layer.has_meta("built") or layer.has_meta("closing"):
				return   # (still rising out of the pad: the tail of a double tap picks nothing; nor does a tap after BUILD)
			pick[0] = id
			for k in cards:
				if k == id:
					TabKit.mark(cards[k], Base.BUILDINGS[k].col, true)
				else:
					_edge(cards[k], Base.BUILDINGS[k].col, 0.4)
			go.disabled = false
			Sfx.play("tap")
			# the small print names them: what comes back when, for THIS choice (Base.from_of's rule)
			var rest: Array = []
			for o in FM.TRIO:
				if String(o) != id:
					rest.append(String(o))
			small.text = "%s after stage %d, %s after stage %d." % [String(Base.BUILDINGS[rest[0]].name), int(FM.BACK_STAGE[0]), String(Base.BUILDINGS[rest[1]].name), int(FM.BACK_STAGE[1])])
		row.add_child(card)
	# THE BASE STAYS IN THE PICTURE (review 2: the choice stood in the middle of an all-dark screen, ON the deck: the pad
	# the cards rise from, and the base he is building on, were gone). When there is room the cards stand UNDER the
	# deck and the dark lets the deck through: the sleeping base and its breathing socket stay on show above the three
	# cards, and the building is seen flying up onto its pad. No room (a short or a very wide screen): as before.
	var deck_r: Rect2 = Rect2(_deck.get_global_rect().position - host.get_global_rect().position, _deck.size) if is_instance_valid(_deck) else Rect2()
	var page_h: float = host.size.y if host.size.y > 0.0 else 960.0
	var col_h: float = head.get_combined_minimum_size().y + 206.0 + 34.0 + 56.0 + 3.0 * 12.0   # (title, cards, small print, BUILD, the gaps; the wrapped small print has no honest minimum before it is laid out)
	var under_y: float = deck_r.end.y + FIRST_UNDER_GAP
	var under := [false]   # the choice stands under the deck (the deck is on show through the dark)
	if deck_r.size.y > 40.0 and deck_r.position.y >= 0.0 and under_y + col_h <= page_h - FIRST_FLOOR:
		col.anchor_top = 0.0
		col.anchor_bottom = 0.0
		col.offset_top = under_y
		col.offset_bottom = under_y + col_h
		col.grow_vertical = Control.GROW_DIRECTION_END
		under[0] = true
		var veil := TextureRect.new()
		veil.name = "Veil"
		veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		veil.stretch_mode = TextureRect.STRETCH_SCALE
		veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dark := Color(ds.bg_color, 0.86)
		var floor_c := Color(ds.bg_color, 1.0)   # (under the deck: the page's own "Your first building" card must not read through the choice; review of fmb: at 0.95 its title still stood as a ghost right behind "Choose your first building")
		var thin := Color(ds.bg_color, 0.16)
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, clampf((deck_r.position.y - 6.0) / page_h, 0.01, 0.9), clampf((deck_r.position.y + 34.0) / page_h, 0.02, 0.92), clampf((deck_r.end.y - 30.0) / page_h, 0.03, 0.94), clampf((deck_r.end.y + 6.0) / page_h, 0.04, 0.96), 1.0])
		gr.colors = PackedColorArray([dark, dark, thin, thin, floor_c, floor_c])
		var gt := GradientTexture2D.new()
		gt.gradient = gr
		gt.width = 4
		gt.height = 256
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		veil.texture = gt
		dim.add_child(veil)
		ds.bg_color = Color(ds.bg_color, 0.0)   # (the Dim button still takes the tap outside; the veil is its dark now)
	go.pressed.connect(func():
		var id: String = pick[0]
		if id == "" or layer.has_meta("closing") or layer.has_meta("built"):
			return
		var d2 := _data()
		var b2 := Base.read(d2)
		var why := Base.build(d2, b2, id)   # free; the choice is written with it (save "fm_pick")
		if why != "":
			host._toast(why)
			return
		layer.set_meta("built", true)
		Base.place(b2, 0, id)
		_write(d2, b2)
		GuideWalk.settle(FM.WALK)   # (10.l: a walk skipped with this step still owed is simply over now)
		Sfx.play("buy")
		Progress.bump("turret_upgrades")
		slot = 0
		var land := func() -> void:
			# (review 2) under the deck the choice stays until the building has LANDED: closed at 0.22 s it bared the page's own
			# "Your first building / CHOOSE" card, gold and lit, for a blink after he had already built
			if under[0]:
				close.call()
			refresh()
			if is_instance_valid(_deck):
				_deck.wake(0)
				if BaseDeck.moving_ok() and _deck.pods.size() > 0:
					_deck.pods[0]["flash"] = 1.0
		if not moving or not is_instance_valid(_deck):
			close.call()
			land.call()
			return
		go.disabled = true
		var from_pt: Vector2 = (cards[id] as Control).get_global_rect().get_center() - host.get_global_rect().position
		var to_pt: Vector2 = _deck.pod_screen(0) - host.get_global_rect().position
		for k in cards:   # the other two dim and fold away; the chosen one gives its picture to the flight
			var c: Button = cards[k]
			c.pivot_offset = c.size * 0.5
			if k == id:
				UIKit.mo().timed(c, "modulate:a", 0.0, UIKit.MotionT.SHORT, UIKit.MotionT.STANDARD)
			else:
				UIKit.mo().timed(c, "modulate", Color(0.45, 0.5, 0.6, 0.0), UIKit.MotionT.MEDIUM, UIKit.MotionT.STANDARD)
				UIKit.mo().timed(c, "scale", Vector2(1.0, 0.05), UIKit.MotionT.MEDIUM, UIKit.MotionT.EMPH_ACCEL)
		for wc in [head, small, go]:   # the words step back at once: the flight has the screen
			UIKit.mo().timed(wc, "modulate:a", 0.0, UIKit.MotionT.SHORT, UIKit.MotionT.STANDARD)
		if not under[0]:
			get_tree().create_timer(0.22).timeout.connect(close)
		TabKit.fly(host, Base.pic(id, 1), from_pt, to_pt, 88.0, 44.0, land))
	if moving:   # THE CARDS RISE OUT OF THE PAD: each grows from the pad's own point to its place, one after the other
		for c in [dim, head, small, go]:
			(c as Control).modulate.a = 0.0
			UIKit.mo().timed(c, "modulate:a", 1.0, UIKit.MotionT.MEDIUM, UIKit.MotionT.STANDARD)
		for k in cards:
			(cards[k] as Control).modulate.a = 0.0
		await get_tree().process_frame
		await get_tree().process_frame
		if not is_instance_valid(layer) or not is_instance_valid(_deck):
			return
		var pad: Vector2 = _deck.pod_screen(0)
		var n := 0
		for k in cards:
			var c2: Button = cards[k]
			c2.pivot_offset = pad - c2.get_global_rect().position   # (it scales about the pad: it comes OUT of it)
			c2.scale = Vector2(0.12, 0.12)
			var rise := func() -> void:
				if is_instance_valid(c2):
					UIKit.mo().timed(c2, "scale", Vector2.ONE, UIKit.MotionT.LONG, UIKit.MotionT.EMPH_DECEL)
					UIKit.mo().timed(c2, "modulate:a", 1.0, UIKit.MotionT.SHORT, UIKit.MotionT.STANDARD)
			if n == 0:
				rise.call()
			else:
				get_tree().create_timer(0.07 * n).timeout.connect(rise)
			n += 1

# ------------------------------------------------------------------ build and level (the rules are Base's)
func _build(id: String) -> bool:
	var data := _data()
	var b := Base.read(data)
	var why := Base.build(data, b, id)
	if why != "":
		host._toast(why)
		return false
	for i in Base.SLOTS:   # a new building goes straight onto the first free open pod
		if not b.slots.has(id) and String(b.slots[i]) == "" and _open(i):
			Base.place(b, i, id)
	_write(data, b)
	Sfx.play("buy")
	Progress.bump("turret_upgrades")
	host._toast("%s built" % String(Base.BUILDINGS[id].name))
	refresh()
	return true

func _level_up(id: String, _in_sheet: bool = false) -> bool:
	var data := _data()
	var b := Base.read(data)
	var why := Base.level_up(data, b, id)
	if why != "":
		host._toast(why)
		return false
	_write(data, b)
	Sfx.play("upgrade")
	Progress.bump("turret_upgrades")
	var lv := Base.level(b, id)
	var at: int = b.slots.find(id)
	if at >= 0 and not _open(at):
		at = -1
	var layer: Control = null
	if lv >= Base.EVO_LEVEL and Base.EVOS.has(id):   # level 10: the building evolves, with the full-screen moment
		layer = evolved(id, Base.pic(id, lv - 1))
	elif lv == Base.PERK_LEVEL:   # level 5: its second look and its perk, a moment too (SETTLED 7 Dec: a tier-up)
		layer = _tier_moment(id, lv, Base.pic(id, lv - 1))
	# an ordinary level: the level and the number on the card answer, sparks fly off its pod, no toast
	refresh()
	if at >= 0:
		if layer != null:   # after a tier-up's moment: the pod's bigger burst as the page comes back
			layer.tree_exiting.connect(_burst_pod.bind(at, true))
		else:
			_burst_pod(at, false)
	return true

func _burst_pod(at: int, big: bool) -> void:
	if sub == 0 and is_instance_valid(_deck):
		_deck.burst(at, big)

# THE TIER-UP MOMENTS (SETTLED 7 Dec, "BASE TAB"): the full-screen moment (moment.gd) with the building's new look;
# when Luna has painted it, the old picture shows first, flashes white and gives way to the new one (OLD -> NEW).
func evolved(id: String, old_tex: Texture2D = null) -> Control:
	var new_tex := Base.pic(id, Base.EVO_LEVEL)
	var layer := Moment.show(host, {"title": "EVOLVED", "text": "%s\n%s" % [Base.evo_name(id), String(Base.EVO_SHORT[id])], "tex": new_tex, "col": Base.BUILDINGS[id].col, "chip": String(Base.BUILDINGS[id].name)})
	_over_sheet(layer)
	_old_to_new(layer, old_tex, new_tex, Base.BUILDINGS[id].col)
	return layer

func _tier_moment(id: String, lv: int, old_tex: Texture2D) -> Control:
	var new_tex := Base.pic(id, lv)
	var looks: bool = old_tex != null and old_tex != new_tex
	var layer := Moment.show(host, {"title": "UPGRADED" if looks else "NEW PERK", "text": String(Base.PERK_SHORT[id]), "tex": new_tex, "col": Base.BUILDINGS[id].col, "chip": String(Base.BUILDINGS[id].name)})
	_over_sheet(layer)
	_old_to_new(layer, old_tex, new_tex, Base.BUILDINGS[id].col)
	return layer

# a tier-up moment stands over an open Details sheet (z 30, _open_sheet): a Lv.5 reached from inside Details opened
# its moment UNDER the sheet, unseen, while its full-screen layer took every tap (review 7 Dec)
func _over_sheet(layer: Control) -> void:
	if layer != null:
		layer.z_index = 40

# OLD -> NEW inside a Moment: the old look sits over the new one, flashes white, swells and fades while the new one
# comes in, and a ring of light runs out. Motion and light only: both pictures are Luna's. Nothing under battery
# saver (the Moment then shows the new look at once).
func _old_to_new(layer: Control, old_tex: Texture2D, new_tex: Texture2D, col: Color) -> void:
	if layer == null or old_tex == null or old_tex == new_tex or not BaseDeck.moving_ok():
		return
	var pic: TextureRect = null
	for c in layer.get_children():
		if c is TextureRect and (c as TextureRect).texture == new_tex:
			pic = c
	if pic == null:
		return
	var old := TextureRect.new()
	old.name = "OldLook"
	old.texture = old_tex
	old.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	old.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	old.mouse_filter = Control.MOUSE_FILTER_IGNORE
	old.set_anchors_preset(Control.PRESET_FULL_RECT)
	old.pivot_offset = pic.size * 0.5
	pic.add_child(old)
	pic.self_modulate.a = 0.0   # the new look waits under the old one
	var ring := Control.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.position = pic.position + pic.size * 0.5
	ring.modulate.a = 0.0
	ring.draw.connect(func():
		ring.draw_arc(Vector2.ZERO, 70.0, 0.0, TAU, 64, Color(col.lerp(Color.WHITE, 0.4), 0.9), 4.0, true)
		for j in 16:
			var a := TAU * j / 16.0
			var d := Vector2(cos(a), sin(a))
			ring.draw_line(d * 80.0, d * (92.0 + 10.0 * float(j % 2)), Color(col.lerp(Color.WHITE, 0.5), 0.85), 2.0, true))
	layer.add_child(ring)
	layer.get_tree().create_timer(0.6).timeout.connect(func():
		if not is_instance_valid(old) or not is_instance_valid(pic):
			return
		UIKit.mo().timed(old, "modulate", Color(2.4, 2.4, 2.4, 1.0), UIKit.MotionT.SHORT, UIKit.MotionT.EMPH_ACCEL))
	layer.get_tree().create_timer(0.6 + UIKit.MotionT.SHORT).timeout.connect(func():
		if not is_instance_valid(old) or not is_instance_valid(pic) or not is_instance_valid(ring):
			return
		Sfx.play("evolve")   # the new look lands (not "upgrade" again: the level itself already played it)
		UIKit.mo().timed(old, "modulate", Color(2.4, 2.4, 2.4, 0.0), UIKit.MotionT.LONG, UIKit.MotionT.STANDARD)
		UIKit.mo().timed(old, "scale", Vector2(1.35, 1.35), UIKit.MotionT.LONG, UIKit.MotionT.EMPH_DECEL)
		UIKit.mo().timed(pic, "self_modulate:a", 1.0, UIKit.MotionT.MEDIUM, UIKit.MotionT.EMPH_DECEL)
		ring.modulate.a = 1.0
		ring.scale = Vector2(0.6, 0.6)
		UIKit.mo().timed(ring, "scale", Vector2(1.9, 1.9), UIKit.MotionT.LONG, UIKit.MotionT.EMPH_DECEL)
		UIKit.mo().timed(ring, "modulate:a", 0.0, UIKit.MotionT.LONG, UIKit.MotionT.STANDARD))

# ------------------------------------------------------------------ capture hooks (gear.gd passes them on)
func dbg(what: String, arg: String = "") -> void:
	match what:
		"sub":
			sub = int(arg)
			refresh(true)
		"pod":
			sub = 0
			slot = int(arg)
			refresh(true)
		"picker":
			sub = 0
			slot = int(arg.get_slice(",", 0))
			refresh(true)
			_picker(slot)
			if arg.contains(","):
				await get_tree().create_timer(0.5).timeout
				_dbg_press_card(arg.get_slice(",", 1))
		"sheet":
			sub = 1
			refresh(true)
			building_sheet(arg if Base.BUILDINGS.has(arg) else "shield_gen")
		"podsheet":
			sub = 1
			refresh(true)
			_pod_sheet(arg if Base.BUILDINGS.has(arg) else "shield_gen")
		"core", "sets":   # "slot1,slot2,slot3,slot4" ("-" = empty; the TEST save gets these four, each Lv.3), then
			var d2 := _data()   # Loadout with its Core Pulse row ("core") or the Sets sub-tab ("sets")
			var b2 := Base.read(d2)
			var ids := arg.split(",")
			for i in mini(ids.size(), Base.SLOTS):
				var bid := String(ids[i]) if String(ids[i]) != "-" else ""
				b2.slots[i] = bid
				if bid != "" and not b2.levels.has(bid):
					b2.levels[bid] = 3
			_write(d2, b2)
			sub = SUB_SETS if what == "sets" else 0
			slot = 0
			refresh(true)
		"level":
			sub = 0
			slot = int(arg)
			refresh(true)
			await get_tree().create_timer(0.6).timeout
			_level_up(String(Base.read(_data()).slots[slot]))
		"tier":   # "id,lv": the tier-up moment of level 5 or 10, without paying (OLD -> NEW once Luna's looks exist)
			var tid := arg.get_slice(",", 0)
			var tlv := int(arg.get_slice(",", 1)) if arg.contains(",") else Base.PERK_LEVEL
			if not Base.BUILDINGS.has(tid):
				tid = "shield_gen"
			if tlv >= Base.EVO_LEVEL:
				evolved(tid, Base.pic(tid, tlv - 1))
			else:
				_tier_moment(tid, tlv, Base.pic(tid, tlv - 1))
		"lv":   # "pod,level": set the building on that pod to a level (captures of the card at Lv.4 / 9 / 10)
			var d3 := _data()
			var b3 := Base.read(d3)
			var pi := int(arg.get_slice(",", 0))
			var pid := String(b3.slots[pi])
			if pid != "":
				b3.levels[pid] = clampi(int(arg.get_slice(",", 1)), 1, Base.MAX_LEVEL)
				_write(d3, b3)
			sub = 0
			slot = pi
			refresh(true)
		"sheetlevel":   # "id": Details open, then its LEVEL UP pressed (a tier-up from inside the sheet)
			var sid := arg if Base.BUILDINGS.has(arg) else "shield_gen"
			sub = 0
			refresh(true)
			building_sheet(sid)
			await get_tree().create_timer(0.6).timeout
			_dbg_press_card("LEVEL UP")
		"first":   # THE FIRST MINUTES: the choice of three ("" = just open; "armory" = that card picked; "armory,go" = and BUILD pressed)
			sub = 0
			refresh(true)
			first_build()
			if arg != "" and is_instance_valid(_first):
				await get_tree().create_timer(0.9).timeout
				var fc := _first.find_child("First_" + arg.get_slice(",", 0), true, false) as Button if is_instance_valid(_first) else null
				if fc != null:
					fc.pressed.emit()
				if arg.contains(",go") and is_instance_valid(_first):
					await get_tree().create_timer(0.5).timeout
					var fg := _first.find_child("FirstBuildGo", true, false) as Button if is_instance_valid(_first) else null
					if fg != null:
						fg.pressed.emit()
		"place":   # "pod,id": place it and watch it fly
			sub = 0
			slot = int(arg.get_slice(",", 0))
			refresh(true)
			await get_tree().create_timer(0.5).timeout
			var d2 := _data()
			var b2 := Base.read(d2)
			_place(b2, slot, arg.get_slice(",", 1))
			_write(d2, b2)
			_fly_to_pod(arg.get_slice(",", 1), slot, host.get_global_rect().get_center() + Vector2(0, 200))

# press the card in the open sheet whose name starts with `name` (captures only)
func _dbg_press_card(name: String) -> void:
	if not is_instance_valid(_sheet):
		return
	for n in _sheet.find_children("*", "Button", true, false):
		var btn: Button = n
		for l in btn.find_children("*", "Label", true, false):
			if String((l as Label).text).to_lower().begins_with(name.to_lower()):
				btn.pressed.emit()
				return
