class_name Monthly
extends RefCounted
# THE 30-DAY TRACK (Rudy 2026-11-25: "every 7 days is a bigger better prize", a hero at day 30).
# It rides on the daily gift (Progress.claim_attend): every daily gift claimed is one day on the track,
# and days 7, 14, 21 and 30 each leave a prize waiting. Missing a day loses nothing; after day 30 it
# starts over. Save "month": {"n": days claimed this round (0..30), "owed": [marks waiting]}.
#   7  = keys and coins
#   14 = an Epic chip of your choice (all owned: crystals)
#   21 = a Legendary chest, opened on the spot
#   30 = 50 shards of a hero you choose, not Legendary (HERO-PROGRESSION-PLAN.md decision 6, build step 4):
#        a whole Common or Uncommon, or half an Epic; shards that complete a hero you do not own make him join.
#        A track already started before step 4 keeps "a hero you choose" ("keep": the day-30 prizes still owed
#        as a whole hero, set once by SaveIO save version 5).

const DAYS := 30
const MARKS := [7, 14, 21, 30]
const NAMES := {7: "Keycards", 14: "Epic chip", 21: "Legendary pod", 30: "Hero shards"}
const TEXT := {7: "Keycards, beacons and coins", 14: "An Epic chip you choose", 21: "A Legendary pod", 30: "Hero shards you choose"}   # (a tap on a prize still ahead, in the Store)
const KEYS_REWARD := {"key_e": 1, "key_u": 3, "coins": 1000, "beacon": 3}   # (+ 3 Recruit Beacons: plan section 8)   # (was 3 Epic and 5 Uncommon, REVIEW-pods.md)
const CHIP_FALLBACK := {"crystals": 60}
const HERO_SHARDS := 50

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
	return {"n": clampi(int(m.get("n", 0)), 0, DAYS), "owed": owed, "keep": maxi(int(m.get("keep", 0)), 0)}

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
	d["month"] = {"n": n, "owed": st.owed, "keep": st.keep}

# the heroes day 30 can still give (not owned; never the first hero, everyone has him)
static func missing_heroes(d: Dictionary) -> Array:
	var h := Heroes.read(d)
	var missing: Array = []
	for id in Heroes.pool():   # (released heroes only: a new hero waits for his art, Heroes.released)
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
		if keeps_hero(d):   # a track started before shard unlocks: a whole hero, as it promised
			for id in missing_heroes(d):
				out.append({"id": id, "name": String(Heroes.ROSTER[id].get("name", id)), "text": "Joins your roster"})
			return out
		var h := Heroes.read(d)
		var later: Array = []
		for id in Heroes.pool():   # heroes you do not own first, then your own (their shards go to his stars)
			var sid := String(id)
			if Heroes.rarity(sid) >= HERO_TOP_RARITY or Heroes.gift_locked(d, sid):
				continue
			var own: bool = sid == Heroes.DEFAULT or h.owned.has(sid)
			var o := {"id": sid, "name": String(Heroes.ROSTER[sid].get("name", sid)), "own": own,
				"text": "%d of his shards" % HERO_SHARDS if own else ("Joins your roster" if Heroes.shards(h, sid) + HERO_SHARDS >= Heroes.unlock_shards(sid) else "%d / %d shards" % [Heroes.shards(h, sid) + HERO_SHARDS, Heroes.unlock_shards(sid)])}
			if own:
				later.append(o)
			else:
				out.append(o)
		out.append_array(later)
	return out

# the day-30 pick is never a Legendary hero (plan decision 6)
const HERO_TOP_RARITY := 5

# does the next day-30 prize still give a whole hero? (a track started before shard unlocks, while a hero is missing)
static func keeps_hero(d: Dictionary) -> bool:
	return int(state(d).keep) > 0 and not missing_heroes(d).is_empty()

# OLD SAVES (SaveIO save version 5): a 30-day track already under way keeps "a hero you choose" for the day-30
# prizes it can still reach this round (those already waiting, plus this round's if day 30 is still ahead)
static func convert_keep(d: Dictionary) -> void:
	if not d.has("month"):
		return
	var st := state(d)
	var n: int = int(st.n)
	var keep: int = st.owed.count(DAYS) + (1 if n > 0 and n < DAYS else 0)
	if keep > 0:
		d["month"] = {"n": n, "owed": st.owed, "keep": keep}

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
				if keeps_hero(d):   # the old promise: he joins whole
					h.owned.append(pick)
					st.keep = int(st.keep) - 1
					out = {"text": "%s joins you" % String(found.name), "hero": pick}
				elif Heroes.gain_shards(d, h, pick, HERO_SHARDS):   # 50 shards that complete him: he joins
					out = {"text": "%s joins you" % String(found.name), "hero": pick, "reward": {"shards": {pick: HERO_SHARDS}}}
				else:
					out = {"text": "%d %s shards" % [HERO_SHARDS, String(found.name)], "reward": {"shards": {pick: HERO_SHARDS}}}
				d["hero"] = Heroes.write(h)
	st.owed.erase(mark)
	d["month"] = {"n": st.n, "owed": st.owed, "keep": st.keep}
	return out

# ------------------------------------------------------------------ what the Store shows (2026-12-03)
# Rudy: "every 7-day is just like a pod ... you'll find out what you get", the hero on day 30 a surprise. The Store
# shows today's gift and the next few days; a tap opens all 30. A MYSTERY POD shows instead of what a day pays on the
# 30-day prize days (7, 14, 21, 30) and on every day whose daily gift is the week's big one (Progress.ATTEND day 7);
# claiming one opens a pod (store.gd _claim_today). What each day pays is NOT changed: the daily gift (its own 7-day
# week, which does not restart with a 30-day round; 30 is not a multiple of 7, so from round 2 on the big gift lands
# on other days and the pods follow it: giftsfix 2026-12-03, a day-28 pod used to open a lone 150 coins) plus, on
# days 7 / 14 / 21 / 30, this track's prize. `view` = round_view(d); without it only the prize days count.
static func mystery(day: int, view: Dictionary = {}) -> bool:
	var rd: int = ((day - 1) % DAYS) + 1   # (a day past 30 is the next round's)
	if MARKS.has(rd):
		return true
	return not view.is_empty() and gift_idx(view, day) == Progress.ATTEND.size() - 1

# the pod a mystery day opens as (Legendary for the Legendary pod of day 21 and the big day 30; Epic else)
static func pod_tier(day: int) -> String:
	var rd: int = ((day - 1) % DAYS) + 1
	return "l" if rd == 21 or rd == DAYS else "e"

# where this round stands: "base" days of it claimed, "today" the day today's gift is (or was) for (0 = none yet),
# "claimable", "next" the daily gift week's next day (Progress.attend)
static func round_view(d: Dictionary) -> Dictionary:
	var at := Progress.attend(d)
	var n := int(state(d).n)
	var claimable := bool(at.claimable)
	var base := 0 if claimable and n >= DAYS else n   # (the round after day 30 starts with the next claim)
	return {"base": base, "today": base + 1 if claimable else base, "claimable": claimable, "next": int(at.next)}

# which daily gift (0..6 in Progress.ATTEND) day `day` of the round pays (a day after "base" only; -1 before)
static func gift_idx(view: Dictionary, day: int) -> int:
	var off := day - int(view.base) - 1
	if off < 0:
		return -1
	return (int(view.next) - 1 + off) % Progress.ATTEND.size()

# the daily gift day `day` of the round pays (a day after "base" only; past 30 = the next round): {} before
static func gift_on(view: Dictionary, day: int) -> Dictionary:
	var i := gift_idx(view, day)
	if i < 0:
		return {}
	return Progress.ATTEND[i]
