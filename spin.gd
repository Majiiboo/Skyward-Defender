class_name Spin
extends RefCounted
# THE DAILY SPIN (2026-11-10). A wheel of eight prizes. One free spin a day; up to EXTRA_MAX more
# for crystals. The odds are shown on the wheel's sheet. Where it stops is rolled here, the page
# only turns the wheel to it. Save "spin": {"day": n, "used": spins taken today}.
# Opens once stage SPIN_FROM is cleared. A reason to open the game every day, and a small crystal sink.

const SPIN_FROM := 18   # (was 4; the first-hour ladder 2026-12-07: Spin and Deals at 18, Unlocks "spin")
const EXTRA_MAX := 3
const EXTRA_COST := 30
# clockwise from the top; "w" = weight (chance = w / the sum)
const SEGMENTS := [
	{"reward": {"coins": 400},    "w": 24, "col": Color(1.0, 0.78, 0.27)},
	{"reward": {"alloy": 6},      "w": 18, "col": Color(0.75, 0.8, 0.9)},
	{"reward": {"crystals": 5},   "w": 14, "col": Color(0.71, 0.55, 1.0)},
	{"reward": {"coins": 1500},   "w": 12, "col": Color(1.0, 0.6, 0.3)},
	{"reward": {"key_u": 1},      "w": 12, "col": Color(0.44, 0.94, 0.72)},
	{"reward": {"cell": 4},       "w": 12, "col": Color(0.31, 0.88, 1.0)},
	{"reward": {"crystals": 30},  "w": 5,  "col": Color(0.9, 0.45, 1.0)},
	{"reward": {"key_u": 3},      "w": 3,  "col": Color(1.0, 0.45, 0.5)},   # (was an Epic Keycard: extra spins cost crystals, and Epic pods are earned only; three Uncommon ones are the same worth, REVIEW-economy-2.md; a paid spin never lands on a keycard, has_key, 2026-12-02 round 3)
]
# (a paid spin pays back about 24.8 crystals of worth (Deals.worth) for EXTRA_COST 30, keys left out; the free one 29.5)

static func day() -> int:
	return Promotion.day()

static func open(save: Dictionary) -> bool:
	return Unlocks.open(save, "spin")   # (dev mode, and a save that had it before the ladder: Unlocks)

static func used(save: Dictionary) -> int:
	var s = save.get("spin", {})
	# "< day()", not "!=": a phone clock set BACK a day must not hand out the free spin again
	# (the save's day is then ahead of today; the spins stay used until the clock catches up)
	if typeof(s) != TYPE_DICTIONARY or int(s.get("day", -1)) < day():
		return 0
	return maxi(int(s.get("used", 0)), 0)

static func free_ready(save: Dictionary) -> bool:
	return open(save) and used(save) == 0

# spins left today, the free one included
static func left(save: Dictionary) -> int:
	return maxi(1 + EXTRA_MAX - used(save), 0)

# crystals the next spin costs (0 = it is the free one)
static func cost(save: Dictionary) -> int:
	return 0 if used(save) == 0 else EXTRA_COST

# A PAID SPIN LANDS ON NO KEYCARD (2026-12-02 round 3): five Uncommon Keycards make an Epic one at the Forge, so a
# key from a spin bought with crystals would be a bought Epic Pod. The free spin of the day keeps them (the light
# test player is 2 days slower to stage 60 without them). `paid` leaves the key segments out of the odds.
static func has_key(i: int) -> bool:
	var rw: Dictionary = SEGMENTS[i].reward
	return rw.has("key_u") or rw.has("key_e")

static func weight(i: int, paid: bool = false) -> float:
	return 0.0 if paid and has_key(i) else float(SEGMENTS[i].w)

static func chance(i: int, paid: bool = false) -> float:
	var sum := 0.0
	for k in SEGMENTS.size():
		sum += weight(k, paid)
	return weight(i, paid) / sum

static func why_not(save: Dictionary) -> String:
	if not open(save):
		return "Opens after stage %d" % SPIN_FROM
	if left(save) <= 0:
		return "Back tomorrow"
	if cost(save) > 0 and Fair.paid_random_blocked(save):   # the Belgium rule (fair.gd): a bought spin is a random result
		return Fair.BLOCK_TEXT
	if not DevTools.on and int(save.get("crystals", 0)) < cost(save):
		return "%d crystals needed" % cost(save)
	return ""

# take a spin: pays for it, rolls, grants. Returns the segment index (-1 = refused)
static func spin(save: Dictionary, rng: RandomNumberGenerator) -> int:
	if why_not(save) != "":
		return -1
	var paid := cost(save) > 0
	if not DevTools.on:
		save["crystals"] = int(save.get("crystals", 0)) - cost(save)
	var sum := 0.0
	for k in SEGMENTS.size():
		sum += weight(k, paid)
	var roll := rng.randf() * sum
	var pick := 0
	for i in SEGMENTS.size():
		if weight(i, paid) <= 0.0:
			continue
		pick = i
		roll -= weight(i, paid)
		if roll < 0.0:
			pick = i
			break
	var was = save.get("spin", {})
	save["spin"] = {"day": maxi(day(), int(was.get("day", 0)) if typeof(was) == TYPE_DICTIONARY else 0), "used": used(save) + 1}
	Progress.grant(save, SEGMENTS[pick].reward)
	return pick
