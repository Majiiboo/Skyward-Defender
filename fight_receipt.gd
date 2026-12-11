class_name FightReceipt
extends RefCounted
# THE BASE GETS A RECEIPT (PREMIUM-PLAN-2026-12-10.md B1, AUDIT-au_depth.md finding 1; w2_end, 10 Dec 2026).
# What each building on the base did in THIS fight, as ONE number a building, for the end card and the pause sheet.
# It only COUNTS: battle.gd calls in here where the fight already does the thing (the shield taking a hit, the Repair
# Bay mending after a wave, the Med Bay healing ...) and nothing here is ever read back by the fight. Every number is
# what really happened in the fight (or, for a building that multiplies something, the share of that thing its
# multiplier made): nothing is promised that the fight did not do.
#
#   shield_gen  "soaked"   damage the shield took, times the share of the shield the Generator built
#   repair_bay  "mended"   hull and shield the Repair Bay put back (its share of the after-wave patch, Nanoforge)
#   medbay      "healed"   hero health the Med Bay gave back (after a wave, Trauma Ward, its Low Orbit Care card)
#   plating     "blocked"  damage Hull Plating took off the hits on the base (its own share of the cut)
#   armory      "+dmg"     the hero's damage its bonus added
#   hangar      "+drone"   the drone's damage its bonus (and its Lv.5 perk) added
#   reactor     "abilities" how many abilities the hero fired (it charges them)
#   radar       "runners"  runners caught while it watched the lanes
#   refinery    "+coins"   the coins its bonus added

const VERB := {"shield_gen": "soaked", "repair_bay": "mended", "medbay": "healed", "plating": "blocked", "armory": "damage",
	"hangar": "drone", "reactor": "abilities", "radar": "runners", "refinery": "coins"}

var gain := {}        # id -> {"a": the building's amount, "g": what it added to a maximum (shield, hull, health), "m": the multiplier it applied}
var soak := 0.0       # damage the shield took (all of it; the Generator's share is worked out at the end)
var blocked := 0.0    # damage Hull Plating's own cut took off
var mended := 0.0     # hull + shield the Repair Bay put back
var healed := 0.0     # hero health the Med Bay gave back
var hp_left := 1.0    # the hero's health (share) as the LAST wave ended: the loss advice reads it (worn down over waves?)
var waves_hurt := 0   # waves that ended with the hero under 70% health
var abil := -1        # abilities fired, kept as the fight ends (battle.gd resets its own count first); -1 = still fighting

func reset() -> void:
	abil = -1
	gain = {}
	soak = 0.0
	blocked = 0.0
	mended = 0.0
	healed = 0.0
	hp_left = 1.0
	waves_hurt = 0

# _bld_apply: building `id` gives amount `a`; `g` = what it added to a maximum (0 when it multiplies something)
func note(id: String, a: float, g: float) -> void:
	gain[id] = {"a": a, "g": g, "m": 1.0 + a}

# a perk multiplied the same thing again (Hangar Lv.5: drone x1.2)
func more(id: String, k: float) -> void:
	if gain.has(id):
		gain[id]["m"] = float(gain[id].m) * k

# a hit on the base after every cut: `after` is what is left of it, `dr` the whole cut it went through
func hit(after: float, dr: float) -> void:
	if not gain.has("plating") or dr <= 0.0 or dr >= 1.0:
		return
	var own: float = minf(float(gain.plating.a) * 0.2, dr)   # (Hull Plating's own part of _base_dr: battle.gd _bld_apply "hull")
	blocked += after / (1.0 - dr) * own

# the shield took `n` of a hit
func shield_took(n: float) -> void:
	soak += maxf(n, 0.0)

# a wave ended: the hero's health share as it ended (before anything mends)
func wave_end(hp_share: float) -> void:
	hp_left = hp_share
	if hp_share < 0.7:
		waves_hurt += 1

# the rows: [{id, n, verb}] for the buildings fielded this fight (`slots`, in pod order). `f` = what the fight knows at
# the end: {"shield_max", "dmg_hero", "dmg_drone", "coins", "abilities", "runners"}
func rows(slots: Array, f: Dictionary) -> Array:
	var out: Array = []
	for s in slots:
		var id := String(s)
		if id == "" or not gain.has(id):
			continue
		var gi: Dictionary = gain[id]
		var share: float = 1.0 - 1.0 / maxf(float(gi.m), 1.0)   # the part of a multiplied thing the building made
		var n := 0.0
		match id:
			"shield_gen": n = soak * clampf(float(gi.g) / maxf(float(f.get("shield_max", 1.0)), 1.0), 0.0, 1.0)
			"repair_bay": n = mended
			"medbay": n = healed
			"plating": n = blocked
			"armory": n = float(f.get("dmg_hero", 0.0)) * share
			"hangar": n = float(f.get("dmg_drone", 0.0)) * share
			"reactor": n = float(f.get("abilities", 0))
			"radar": n = float(f.get("runners", 0))
			"refinery": n = float(f.get("coins", 0)) * share
		out.append({"id": id, "n": maxi(roundi(n), 0), "verb": String(VERB.get(id, ""))})
	return out

# the row that did least (the loss card dims it): -1 when nothing stands out
static func least(list: Array) -> int:
	var lo := -1
	for i in list.size():
		if lo < 0 or int(list[i].n) < int(list[lo].n):
			lo = i
	return lo if list.size() > 1 else -1

# ONE COMPACT ROW A BUILDING (picture + one number + its word), for the end card and the pause sheet. `dim_i` = the row
# drawn quieter (the one that did least on a loss), -1 = none
static func view(list: Array, levels: Dictionary, compact: bool = true, dim_i: int = -1) -> Control:
	var box := HBoxContainer.new()
	box.name = "BaseReceipt"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	for i in list.size():
		var r: Dictionary = list[i]
		var id := String(r.id)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.custom_minimum_size = Vector2(70 if compact else 78, 0)
		cell.tooltip_text = String(Base.BUILDINGS[id].name)
		var pic := TextureRect.new()
		pic.texture = Base.pic(id, int(levels.get(id, 1)))
		pic.custom_minimum_size = Vector2(0, 30 if compact else 36)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(pic)
		var col: Color = Base.BUILDINGS[id].col
		var nl := UIKit.title(short(int(r.n)), 14 if compact else 15, Color(col.lerp(Color.WHITE, 0.45)), HORIZONTAL_ALIGNMENT_CENTER)
		nl.name = "N"
		nl.set_meta("ec_count", int(r.n))
		cell.add_child(nl)
		cell.add_child(UIKit.label(String(r.verb), 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		if i == dim_i or int(r.n) <= 0:   # (the one that did least on a loss, and a building with nothing to show this fight)
			cell.modulate = Color(1, 1, 1, 0.45)
		box.add_child(cell)
	return box

static func short(n: int) -> String:
	if n >= 100000:
		return "%dk" % (n / 1000)
	if n >= 10000:
		return "%.1fk" % (n / 1000.0)
	return UIKit.num(n)
