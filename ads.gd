class_name Ads
extends RefCounted
# REWARDED ADS ONLY (the plan: store_listing/ADS-ACCOUNTS-PLAN.md, part 4). The player CHOOSES to watch an
# ad for a bonus. Nothing here ever shows an ad the player did not ask for, and nothing in the game may
# depend on an ad: with no plugin, no connection or no ad to show, the offer is simply not there.
# This file runs with NO plugin installed (available() is then false, so the PC build and the tests see
# no ads at all). It has no UI and it is not wired to any page yet.
#   PLACEMENTS                  where an ad may be offered, how often a day, how long between two, what it gives
#   can_show(save, placement)   "" = offer it now, otherwise the reason in a few words
#   mark_shown(save, placement) count one (call it when the reward is PAID, then write the save)
#   show(placement, on_reward)  the TODO block: the plugin call and its reward callback go there
# Save: "ads": {"day": day number, "shown": {placement: times today}, "last": {placement: unix time}}
#       "no_ads": true once the "ads removed" purchase is owned: the bonus is then claimed with NO ad
#       (same daily caps), and that works with no connection too.

# The plugin's native singleton: the Poing Studios "AdMob" plugin, v5.x, uses this one name on Android and
# on iOS (its MobileAds.gd asks for "PoingGodotAdMob"). No singleton = no ads in this build.
const PLUGIN := "PoingGodotAdMob"

# Google's published TEST ad units for rewarded ads. They always answer and never earn money. Every build
# that is not a store build uses them, because showing or tapping your own LIVE ads can close the AdMob
# account. The live ids come from the AdMob console once the ad units exist: leave them "" until then.
const TEST_REWARDED_ANDROID := "ca-app-pub-3940256099942544/5224354917"
const TEST_REWARDED_IOS := "ca-app-pub-3940256099942544/1712485313"
const LIVE_REWARDED_ANDROID := ""
const LIVE_REWARDED_IOS := ""

const DAY_MAX := 12   # ads a day over all the placements together (a first guess: tune after launch)

# cap = times a day, cooldown = seconds between two of the same kind, gives = what the player gets.
# "Once a fight" is the fight's own rule (battle.gd keeps that), not counted here.
const PLACEMENTS := {
	"double":   {"cap": 5, "cooldown": 120,  "gives": "Twice the coins of the fight just won (asked on the win screen)"},
	"revive":   {"cap": 3, "cooldown": 0,    "gives": "Get up once with half health when the hero or the base falls (once a fight, Standard stages only)"},
	"refresh":  {"cap": 4, "cooldown": 0,    "gives": "One more card refresh at a card pick, in place of paying run coins (once a fight)"},
	"energy":   {"cap": 3, "cooldown": 1800, "gives": "+15 power tokens (asked in the Not enough power box)", "amount": 15},
	"chest":    {"cap": 2, "cooldown": 3600, "gives": "The free Uncommon chest now, without waiting for its timer"},
	"spin":     {"cap": 1, "cooldown": 0,    "gives": "One more Daily Spin after the free one"},
	"patrol":   {"cap": 2, "cooldown": 3600, "gives": "Twice the coins of one Patrol collect"},
	"crystals": {"cap": 3, "cooldown": 1800, "gives": "+5 crystals (a small tile in the Store)", "amount": 5},
}

static var _loaded := false   # true while a rewarded ad is loaded and waiting (the TODO block sets it)

# ------------------------------------------------------------------ the rules (pure: they only read)

# false on the PC, in the tests and in any build made without the plugin
static func available() -> bool:
	return Engine.has_singleton(PLUGIN)

# the "ads removed" purchase is owned
static func removed(save: Dictionary) -> bool:
	var v = save.get("no_ads", false)
	return typeof(v) == TYPE_BOOL and v

static func _num(v) -> float:
	return float(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else 0.0

static func _today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)   # the same day number Progress.today() uses

# today's block. On a new day the counts start again; the "last shown" times stay for the cooldowns.
static func _block(save: Dictionary) -> Dictionary:
	var a = save.get("ads", {})
	if typeof(a) != TYPE_DICTIONARY:
		a = {}
	var shown = a.get("shown", {})
	var last = a.get("last", {})
	if typeof(shown) != TYPE_DICTIONARY or int(_num(a.get("day", -1))) != _today():
		shown = {}
	if typeof(last) != TYPE_DICTIONARY:
		last = {}
	return {"day": _today(), "shown": shown, "last": last}

# times shown today: one placement, or all of them together when `placement` is ""
static func shown_today(save: Dictionary, placement: String = "") -> int:
	var shown: Dictionary = _block(save).shown
	if placement != "":
		return int(_num(shown.get(placement, 0)))
	var total := 0
	for k in shown:
		total += int(_num(shown[k]))
	return total

# seconds until this placement may be offered again (0 = now)
static func cooldown_left(save: Dictionary, placement: String) -> int:
	if not PLACEMENTS.has(placement):
		return 0
	var cd := int(_num(PLACEMENTS[placement].get("cooldown", 0)))
	var last: Dictionary = _block(save).last
	var since := Time.get_unix_time_from_system() - _num(last.get(placement, 0))
	return clampi(int(ceilf(float(cd) - since)), 0, cd)

# "" = the offer may be shown now. Otherwise why not, short enough for a button or a small line.
# A page should HIDE the offer on "Not available" and "No ad right now" (never a dead grey button).
static func can_show(save: Dictionary, placement: String) -> String:
	if not PLACEMENTS.has(placement):
		return "Unknown offer"
	if not removed(save):   # with "ads removed" the bonus is claimed with no ad, so no ad has to be ready
		if not available():
			return "Not available"
		if not _loaded:
			return "No ad right now"
	if shown_today(save, placement) >= int(_num(PLACEMENTS[placement].get("cap", 0))):
		return "Come back tomorrow"
	if shown_today(save) >= DAY_MAX:
		return "Come back tomorrow"
	var wait := cooldown_left(save, placement)
	if wait > 0:
		return "Ready in %d:%02d" % [wait / 60, wait % 60]
	return ""

# Count one. Call it when the reward is paid (after the plugin's reward callback, or at once when the
# "ads removed" purchase is owned), then write the save. A closed or failed ad is not counted.
static func mark_shown(save: Dictionary, placement: String) -> void:
	if not PLACEMENTS.has(placement):
		return
	var a := _block(save)
	a.shown[placement] = int(_num(a.shown.get(placement, 0))) + 1
	a.last[placement] = int(Time.get_unix_time_from_system())
	save["ads"] = a

# the ad unit to ask for: the live one only in a store build that has it filled in, else Google's test unit
static func unit_id() -> String:
	var ios := OS.get_name() == "iOS"
	var live := LIVE_REWARDED_IOS if ios else LIVE_REWARDED_ANDROID
	if OS.has_feature("store") and live != "":
		return live
	return TEST_REWARDED_IOS if ios else TEST_REWARDED_ANDROID

# ------------------------------------------------------------------ the plugin (not wired yet)

# Show the rewarded ad for `placement`. `on_reward` must be called ONLY when the plugin reports that the
# reward was earned (the player watched to the end). Returns false when nothing was shown: the caller
# then leaves the offer exactly as it was. The caller pays the reward and calls mark_shown().
static func show(placement: String, on_reward: Callable) -> bool:
	if not PLACEMENTS.has(placement) or not on_reward.is_valid():
		return false
	if not available() or not _loaded:
		return false
	# ======================================================================================================
	# TODO (lead): THE PLUGIN CALLS GO HERE. Nothing below this line talks to a plugin yet.
	# With the Poing Studios AdMob plugin v5.x (classes exist only once the addon is installed, so they
	# are written here as comments):
	#
	#   ONCE AT START, in this order:
	#     1. consent first (Google UMP, part 3 of the plan): ConsentInformation / UserMessagingPlatform,
	#        asked at every launch; show the form when it is required; load no ad before it is answered.
	#     2. MobileAds.initialize()
	#     3. preload one ad:
	#          var cb := RewardedAdLoadCallback.new()
	#          cb.on_ad_loaded = func(ad): keep `ad` in a static var; _loaded = true
	#          cb.on_ad_failed_to_load = func(err): _loaded = false   (try again later, not in a tight loop)
	#          RewardedAdLoader.new().load(unit_id(), AdRequest.new(), cb)
	#
	#   HERE, when the player tapped the offer:
	#          var fs := FullScreenContentCallback.new()
	#          fs.on_ad_dismissed_full_screen_content = func(): ad.destroy(); _loaded = false; preload the next
	#          fs.on_ad_failed_to_show_full_screen_content = func(err): the same, and no reward
	#          ad.full_screen_content_callback = fs
	#          ad.show(OnUserEarnedRewardListener.new(func(item): on_reward.call()))
	#          return true
	#
	#   Pause the fight music and the game while the ad is up; put them back in the dismissed callback.
	#   The reward callback can arrive BEFORE the dismissed callback: pay in on_reward, tidy up in dismissed.
	# ======================================================================================================
	return false
