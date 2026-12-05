class_name Welcome
extends RefCounted
# THE GIFT FOR COMING BACK (2026-11-10; the sheet went 2026-12-05). Opening the game after GIFT_FROM_S or more away
# pays a small gift for every day away (up to MAX_DAYS). Home grants it and flies it to the counters (Rewards.small):
# no pop-up. The old WELCOME BACK sheet that listed what was waiting is gone (Rudy's phone notes 2026-12-05, item 1:
# "lists too much"): every place it listed now wears its own red dot on Home instead (hub.gd _refresh_dots).
# Save "last_seen": unix seconds of the last time Home opened.
#   Welcome.check(save) -> {} or {"away_s", "gift"} (it stamps last_seen and grants the gift)

const GIFT_FROM_S := 20 * 3600
const MAX_DAYS := 3
const GIFT_DAY := {"coins": 300, "crystals": 2}   # (crystals were 5 a day away, REVIEW-pods.md)

static func gift_for(away_s: int) -> Dictionary:
	if away_s < GIFT_FROM_S:
		return {}
	var days := clampi(int(floor(away_s / 86400.0 + 0.2)), 1, MAX_DAYS)
	return {"coins": int(GIFT_DAY.coins) * days, "crystals": int(GIFT_DAY.crystals) * days}

static func check(save: Dictionary) -> Dictionary:
	var now := int(Time.get_unix_time_from_system())
	var last := int(save.get("last_seen", 0))
	save["last_seen"] = maxi(now, last)   # never backwards: a clock moved ahead and back cannot pay the gift again (night round 4)
	if last <= 0 or int(save.get("stage_unlocked", 1)) <= 3:
		return {}
	var away := now - last
	var gift := gift_for(away)
	if gift.is_empty():
		return {}
	Progress.grant(save, gift)
	return {"away_s": away, "gift": gift}
