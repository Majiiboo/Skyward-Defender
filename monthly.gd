class_name Monthly
extends RefCounted
# THE 30-DAY TRACK (Rudy 2026-11-25: "every 7 days is a bigger better prize", a hero at day 30).
# It rides on the daily gift (Progress.claim_attend): every daily gift claimed is one day on the track,
# and days 7, 14, 21 and 30 each leave a prize waiting. Missing a day loses nothing; after day 30 it
# starts over. Save "month": {"n": days claimed this round (0..30), "owed": [marks waiting]}.
#   7  = keys and coins
#   14 = an Epic chip of your choice (all owned: crystals)
#   21 = a Legendary chest, opened on the spot
#   30 = a hero of your choice you do not own (all owned: shards for a hero of your choice)

const DAYS := 30
const MARKS := [7, 14, 21, 30]
const NAMES := {7: "Keycards", 14: "Epic chip", 21: "Legendary pod", 30: "Hero"}
const TEXT := {7: "Keycards and coins", 14: "An Epic chip you choose", 21: "A Legendary pod", 30: "A hero you choose"}   # (a tap on a prize still ahead, in the Store)
const KEYS_REWARD := {"key_e": 1, "key_u": 3, "coins": 1000}   # (was 3 Epic and 5 Uncommon, REVIEW-pods.md)
const CHIP_FALLBACK := {"crystals": 60}
const HERO_SHARDS := 40

static func state(d: Dictionary) -> Dictionary:
	var m = d.get("month", {})
	if typeof(m) != TYPE_DICTIONARY:
		m = {}
	var owed: Array = []
	var raw = m.get("owed", [])
	if typeof(raw) == TYPE_ARRAY:
		for x in raw:
			if MARKS.has(int(x)):   # (a mark may wait twice: one round's prize left unclaimed when the next round reaches it)
				owed.append(int(x))
	return {"n": clampi(int(m.get("n", 0)), 0, DAYS), "owed": owed}

# how many of mark `mark`'s prize wait (0, 1, or more when a round came round before it was taken)
static func owed_n(d: Dictionary, mark: int) -> int:
	return state(d).owed.count(mark)

static func waiting(d: Dictionary) -> bool:
	return not state(d).owed.is_empty()

# one daily gift was claimed: a day on the track
static func note_claim(d: Dictionary) -> void:
	var st := state(d)
	var n: int = int(st.n)
	if n >= DAYS:
		n = 0
	n += 1
	if MARKS.has(n):   # every round's prize waits, even when the last round's one at this mark is still not taken (it was lost until 2026-12-02)
		st.owed.append(n)
	d["month"] = {"n": n, "owed": st.owed}

# the heroes day 30 can still give (not owned; never the first hero, everyone has him)
static func missing_heroes(d: Dictionary) -> Array:
	var h := Heroes.read(d)
	var missing: Array = []
	for id in Heroes.ROSTER:
		if not (id == Heroes.DEFAULT or h.owned.has(id)):
			missing.append(id)
	return missing

# what the player may choose from at this mark ([] = nothing to choose)
static func options(d: Dictionary, mark: int) -> Array:
	var out: Array = []
	if mark == 14:
		var have: Array = Chips.read(d).owned
		for id in Chips.CHIPS:
			if String(Chips.CHIPS[id].get("rarity", "")) == "epic" and not have.has(id):
				out.append({"id": id, "name": String(Chips.CHIPS[id].name), "text": String(Chips.CHIPS[id].get("text", ""))})
	elif mark == 30:
		var missing := missing_heroes(d)
		for id in (missing if not missing.is_empty() else Heroes.ROSTER.keys()):
			out.append({"id": id, "name": String(Heroes.ROSTER[id].get("name", id)),
				"text": "Joins your roster" if not missing.is_empty() else "%d of his shards" % HERO_SHARDS})
	return out

# take the prize of a waiting mark; returns {"text": what you got} plus what to show it with: "reward" (a reward
# dictionary: keys, coins, crystals, a hero's shards), "chest" (the opened Legendary pod at 21), "chip" (the chosen
# chip's id at 14) or "hero" (the hero who joined at 30); or {"why": ...} when it cannot be taken (not waiting, or a
# choice is needed and `pick` is not one)
static func claim(d: Dictionary, mark: int, pick: String = "") -> Dictionary:
	var st := state(d)
	if not st.owed.has(mark):
		return {"why": "Not ready"}
	var out := {}
	if mark == 7:
		Progress.grant(d, KEYS_REWARD)
		out = {"text": Progress.reward_text(KEYS_REWARD), "reward": KEYS_REWARD}
	elif mark == 21:
		var r: Dictionary = load("res://store.gd").chest_open_in(d, "l", "gift")
		if r.has("why"):
			return r
		out = {"text": "Legendary pod", "chest": r}
	else:
		var opts := options(d, mark)
		if opts.is_empty():   # every Epic chip owned
			Progress.grant(d, CHIP_FALLBACK)
			out = {"text": Progress.reward_text(CHIP_FALLBACK), "reward": CHIP_FALLBACK}
		else:
			var found := {}
			for o in opts:
				if String(o.id) == pick:
					found = o
			if found.is_empty():
				return {"why": "Choose one"}
			if mark == 14:
				var c := Chips.read(d)
				c.owned.append(pick)
				d["chips"] = c
				out = {"text": "%s chip" % String(found.name), "chip": pick}
			else:
				var h := Heroes.read(d)
				if pick == Heroes.DEFAULT or h.owned.has(pick):
					Heroes.add_shards(h, pick, HERO_SHARDS)
					out = {"text": "%d %s shards" % [HERO_SHARDS, String(found.name)], "reward": {"shards": {pick: HERO_SHARDS}}}
				else:
					h.owned.append(pick)
					out = {"text": "%s joins you" % String(found.name), "hero": pick}
				d["hero"] = Heroes.write(h)
	st.owed.erase(mark)
	d["month"] = {"n": st.n, "owed": st.owed}
	return out
