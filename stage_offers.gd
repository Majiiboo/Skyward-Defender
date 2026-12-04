class_name StageOffers
extends RefCounted
# STAGE OFFERS (Rudy, dev265: "the per-stage offer pops up every time you beat a stage, and people
# can go back and buy one they did not buy"). Every fifth stage you clear (5, 10, 15 ...) opens
# one bundle, bigger for later stages, buyable ONCE and never taken away: a missed one waits in
# Store > Offers > Stage. Home announces a new one once (due / mark_seen).
# REAL MONEY ONLY (Rudy 2026-12-04): a stage offer is never sold for crystals. It has a real-money price
# (PRICE_BANDS) and goes through the same switch as the crystal packs (BuildInfo.REAL_PURCHASES, store.gd
# REAL_MONEY): while that is off the offers are not shown anywhere (no Stage sub-tab, no Home announcement,
# not in "where do I get this"), because a store page must not show prices nobody can pay. `was` is what the
# contents are worth in crystals bought one by one, so the saving is honest.
# Save "stage_offers": {"bought": [stages], "seen": the last stage announced}.

const EVERY := 5
# THE PRICE LADDER, by stage band: [up to stage, price, cents]. Store price tiers like the crystal packs.
# Every band pays about 150-240 crystals' worth a dollar, about twice the best crystal pack (90 a dollar),
# the same "half off" a stage offer always had: it comes once, so it is the best rate in the game.
const PRICE_BANDS := [[10, "$0.99", 99], [20, "$1.99", 199], [35, "$2.99", 299], [45, "$3.99", 399],
	[55, "$4.99", 499], [9999, "$5.99", 599]]

# on sale at all? Only once real purchases are (the crystal packs' switch)
static func on() -> bool:
	return BuildInfo.REAL_PURCHASES

static func price_band(stage: int) -> Array:
	for b in PRICE_BANDS:
		if stage <= int(b[0]):
			return b
	return PRICE_BANDS[PRICE_BANDS.size() - 1]

static func _state(save: Dictionary) -> Dictionary:
	var s = save.get("stage_offers", {})
	if typeof(s) != TYPE_DICTIONARY:
		s = {}
	var b = s.get("bought", [])
	return {"bought": b if typeof(b) == TYPE_ARRAY else [], "seen": int(s.get("seen", 0))}

# the stages whose offer is open, newest first
static func stages(save: Dictionary) -> Array:
	var cleared := (StageData.MAX_STAGE if DevTools.on else int(save.get("stage_unlocked", 1)) - 1)
	var out: Array = []
	var s := (cleared / EVERY) * EVERY
	while s >= EVERY:
		out.append(s)
		s -= EVERY
	return out

# what the offer of `stage` holds and costs. THE ONE PRICE TABLE (REVIEW-economy-2.md, 2026-12-02): `was` is
# the bundle's worth (Deals.worth); the price is real money now (PRICE_BANDS, 2026-12-04; it was `cost`, OFF below the worth in crystals): the best rate in
# the game, but no longer a giveaway. (Until 2026-12-02: 1,500 coins x k, Epic Keycards k / 2, and a price
# of 60 + 30k that was about a fifth of the worth at stage 60: 420 crystals for about 2,100.)
# Epic Keycards are earned only: the old Epic keys are Plasma Cells now. No keycard is sold at all (five Uncommon ones
# make an Epic one at the Forge, 2026-12-02 round 3): the Uncommon keys it held are their worth in coins (800 a key).
const OFF := 0.5   # (the old crystal discount: kept as the yardstick PRICE_BANDS follows, about half the worth)
static func offer(stage: int) -> Dictionary:
	var k := maxi(stage / EVERY, 1)
	var reward := {"coins": 600 * k + 800 * (2 + k / 3), "shards_duty": 8 + 2 * k}
	if k >= 2:
		reward["cell"] = 2 * k
	if k >= 3:
		reward["core"] = k / 3
	var was := roundi(Deals.worth(reward))
	var band := price_band(stage)
	# (until 2026-12-04 also "cost": Deals.price_for(was, "crystals", OFF), about half the worth in crystals)
	return {"stage": stage, "name": "Stage %d offer" % stage, "reward": reward, "price": String(band[1]), "cents": int(band[2]),
		"was": was, "boss": stage % 10 == 0}

static func bought(save: Dictionary, stage: int) -> bool:
	for b in _state(save).bought:
		if int(b) == stage:
			return true
	return false

# any open offer not bought yet (the Offers tab's dot does NOT use this: it is not free)
static func waiting(save: Dictionary) -> int:
	var n := 0
	for s in stages(save):
		if not bought(save, int(s)):
			n += 1
	return n

static func why_not(save: Dictionary, stage: int) -> String:
	if not stages(save).has(stage):
		return "Clear stage %d first" % stage
	if bought(save, stage):
		return "Bought"
	return ""

# DELIVER it after a real-money purchase went through (the billing path calls this; the Store page never does
# while billing is not wired in: its tiles say "Opens with the Google Play release", like the crystal packs).
# "" on success. No crystals are taken. The hero shards go to the hero on duty.
static func buy(save: Dictionary, stage: int) -> String:
	var why := why_not(save, stage)
	if why != "":
		return why
	var o := offer(stage)
	var give: Dictionary = Dictionary(o.reward).duplicate()
	if give.has("shards_duty"):
		give["shards"] = {String(Heroes.read(save).selected): int(give.shards_duty)}
		give.erase("shards_duty")
	Progress.grant(save, give)
	var st := _state(save)
	st.bought.append(stage)
	save["stage_offers"] = st
	return ""

# the newest open offer Home has not announced yet (0 = none)
static func due(save: Dictionary) -> int:
	var st := _state(save)
	for s in stages(save):
		if int(s) > int(st.seen) and not bought(save, int(s)):
			return int(s)
	return 0

# what Home announces: the newest unannounced offer, and nothing at all while they are not on sale (on())
static func news(save: Dictionary) -> int:
	return due(save) if on() else 0

static func mark_seen(save: Dictionary, stage: int) -> void:
	var st := _state(save)
	st.seen = maxi(int(st.seen), stage)
	save["stage_offers"] = st
