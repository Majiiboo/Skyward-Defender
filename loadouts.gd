class_name Loadouts
extends RefCounted
# Saved kits (Rudy, dev139): three named presets of what is worn, switched in one tap on the Heroes
# page: the hero on duty (dev172), his weapon, the buildings on the base's four pods (2026-12-02 sweep:
# the base replaced the turrets, and a kit kept only the old turret mounts) and the drone's body and
# pod. Upgrade levels are never part of a preset (they belong to the piece), only what is worn.
# Save: "loadouts": [slot or null, x3] with {name, hero, gear {slot: id}, base [4 ids], turrets [4]
# (the old mounts, kept for old saves), drone {body, pod}}, "loadout_active": index of the one in use (-1 none).

const SLOTS := 3

static func default_name(i: int) -> String:
	return "Loadout %d" % (i + 1)

# the three slots: {name, set (bool), hero, gear, base, turrets, drone}
static func read(save: Dictionary) -> Array:
	var out: Array = []
	var raw = save.get("loadouts", [])
	for i in SLOTS:
		var one = raw[i] if typeof(raw) == TYPE_ARRAY and i < raw.size() else null
		if typeof(one) == TYPE_DICTIONARY and one.has("gear"):
			var name := String(one.get("name", ""))
			out.append({"name": name if name != "" else default_name(i), "set": true, "hero": String(one.get("hero", "")),
				"gear": one.get("gear", {}), "base": one.get("base", []), "turrets": one.get("turrets", []), "drone": one.get("drone", {})})
		else:
			out.append({"name": default_name(i), "set": false})
	return out

static func active(save: Dictionary) -> int:
	var a := int(save.get("loadout_active", -1))
	return a if a >= 0 and a < SLOTS and read(save)[a].set else -1

# Store what is worn right now into slot `i` (name "" keeps the old name). Makes it the active one.
# `for_hid` (R1, viewed vs equipped): the Heroes page saves a kit for the hero IN VIEW. When he is not the one on duty
# the kit holds HIM and his weapon (a tap on the kit later puts him on duty), and it is not "the kit in use": he is
# not worn now. "" = the hero on duty, as ever.
static func save_slot(save: Dictionary, i: int, name: String = "", for_hid: String = "") -> void:
	if i < 0 or i >= SLOTS:
		return
	var slots := read(save)
	var raw: Array = []
	for k in SLOTS:
		raw.append(_raw(slots[k]))
	var duty := Heroes.selected(Heroes.read(save))
	var hid := for_hid if for_hid != "" and Heroes.unlocked(save, for_hid) else duty
	var gear := GearData.read(save)
	if hid != duty and typeof(save.get("hero", null)) == TYPE_DICTIONARY:   # his weapon: read from a copy with him in the duty seat (never written)
		var vc: Dictionary = save.duplicate(true)
		(vc["hero"] as Dictionary)["selected"] = hid
		gear.equipped["Weapon"] = GearData.read(vc).equipped["Weapon"]
	var dr := DroneData.read(save)
	raw[i] = {"name": name if name != "" else (String(slots[i].name) if slots[i].set else default_name(i)),
		"gear": gear.equipped.duplicate(), "base": Array(Base.read(save).slots).duplicate(), "turrets": Turrets.read(save).loadout.duplicate(),
		"drone": {"body": dr.body, "pod": dr.pod}, "hero": hid}   # the hero too (dev172)
	save["loadouts"] = raw
	if hid == duty:
		save["loadout_active"] = i
	elif int(save.get("loadout_active", -1)) == i:
		save["loadout_active"] = -1   # (the kit in use was saved over with another hero: it is no longer what is worn)

static func rename(save: Dictionary, i: int, name: String) -> void:
	var slots := read(save)
	if i < 0 or i >= SLOTS or not slots[i].set:
		return
	var raw: Array = []
	for k in SLOTS:
		raw.append(_raw(slots[k]))
	raw[i]["name"] = name.strip_edges().substr(0, 14) if name.strip_edges() != "" else default_name(i)
	save["loadouts"] = raw

# Wear slot `i`: hero, gear, base, turrets and drone as saved (pieces you don't own stay as they are).
# Returns false when the slot is empty.
static func apply(save: Dictionary, i: int) -> bool:
	var slots := read(save)
	if i < 0 or i >= SLOTS or not slots[i].set:
		return false
	var one: Dictionary = slots[i]
	var gear := GearData.read(save)
	var eq = one.get("gear", {})
	if typeof(eq) == TYPE_DICTIONARY:
		for s in GearData.SLOTS:
			var id := String(eq.get(s, ""))
			if GearData.ITEMS.has(id) and GearData.ITEMS[id].slot == s and GearData.owned(gear, id):
				gear.equipped[s] = id
	save["gear"] = GearData.write(gear)
	var hid := String(one.get("hero", ""))   # the kit's hero, if you have him (dev172)
	if Heroes.unlocked(save, hid):
		var hh := Heroes.read(save)
		hh.selected = hid
		save["hero"] = Heroes.write(hh)
		Promotion.etrial_keep(save)   # the kit's hero goes on duty: no trial hero comes back over him
	save["thruster"] = GearData.SETS[GearData.ITEMS[gear.equipped["Jetpack"]].set].thruster
	_apply_base(save, one.get("base", []))
	var t: Dictionary = save.get("turrets", {}) if typeof(save.get("turrets", {})) == TYPE_DICTIONARY else {}
	var lo = one.get("turrets", [])
	if typeof(lo) == TYPE_ARRAY:
		t["loadout"] = lo.duplicate()
		save["turrets"] = t
	var dr: Dictionary = save.get("drone", {}) if typeof(save.get("drone", {})) == TYPE_DICTIONARY else {}
	var d = one.get("drone", {})
	if typeof(d) == TYPE_DICTIONARY:
		if DroneData.BODIES.has(String(d.get("body", ""))):
			dr["body"] = String(d.body)
		if DroneData.PODS.has(String(d.get("pod", ""))):
			dr["pod"] = String(d.pod)
		save["drone"] = dr
	if typeof(eq) == TYPE_DICTIONARY and GearData.ITEMS.has(String(eq.get("Weapon", ""))):   # the weapon class, on the hero now on duty (Arsenal)
		Arsenal.equip(save, Arsenal.raw_selected(save), GearData.weapon_class(String(eq.get("Weapon", ""))))
	save["loadout_active"] = i
	return true

# The kit's buildings go back on their pods: each one he still has, on a pod that is open. A building it
# moves off a pod takes the pod the kit's building came from, so nothing he fielded is lost, and a pod the
# kit left empty (it was shut when the kit was saved) keeps what stands on it. A save that has not met the
# base yet is left alone (Base.migrate still owes it the turrets' refund).
static func _apply_base(save: Dictionary, kit) -> void:
	if typeof(kit) != TYPE_ARRAY or not save.has("base"):
		return
	var b := Base.read(save)
	var su := int(save.get("stage_unlocked", 1))
	for k in mini(kit.size(), Base.SLOTS):
		var bid := String(kit[k])
		if bid == "" or not b.levels.has(bid) or not Base.slot_open(k, su):
			continue
		var was := String(b.slots[k])
		var old: int = b.slots.find(bid)
		Base.place(b, k, bid)
		if old >= 0 and old != k and was != "":
			b.slots[old] = was
	save["base"] = Base.write(b)

static func _raw(slot: Dictionary):
	if not slot.set:
		return null
	return {"name": slot.name, "hero": String(slot.get("hero", "")), "gear": slot.gear, "base": slot.get("base", []),
		"turrets": slot.turrets, "drone": slot.drone}
