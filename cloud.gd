class_name Cloud
extends RefCounted
# CLOUD SAVE (the plan: store_listing/ADS-ACCOUNTS-PLAN.md, part 5). The whole save is ONE small JSON file.
# A copy of it is kept in the player's own platform account, so a new phone can bring it back:
#   Android: one Play Games Services "saved game" (a snapshot) named SLOT
#   iOS:     one iCloud key-value entry named SLOT
# The phone's own file stays the master. The game never waits for the cloud and plays exactly the same
# with no connection, no sign-in and no plugin (available() is then false and nothing here does anything).
#
# The one rule that matters is choose(): which copy to keep when the phone and the cloud differ.
# It never throws progress away quietly:
#   - the phone is new or empty                      -> "cloud"
#   - one copy is further AND newer                  -> that copy
#   - one is further, the other is newer (or unsure) -> "ask": the player sees both and picks
# Before a cloud copy ever replaces the phone's save, the caller copies the phone's save to BEFORE_CLOUD.
#
# Save key this adds: "saved_at" (unix seconds). Call stamp(save) just before the save is written.
# This file runs with NO plugin installed and is not wired to any page yet.

const ANDROID_PLUGIN := "GodotPlayGameServices"   # the Engine singleton of the Play Games Services plugin (v3.x)
const IOS_CLASS := "NSUbiquitousKeyValueStore"    # a class the GodotApplePlugins extension adds (it has no singleton)
const SLOT := "main"                              # the one snapshot / key the save lives under
const BEFORE_CLOUD := "user://skybound_save.before_cloud.json"   # the phone's save, kept when the cloud's copy wins

static var _signed_in := false   # set by the sign-in callback in the TODO block

# ------------------------------------------------------------------ is there a cloud at all

# false on the PC, in the tests, and in any build made without the platform's plugin.
# (GodotApplePlugins ships empty stand-ins for Windows and Linux, so the class alone is not enough: ask the OS too.)
static func available() -> bool:
	match OS.get_name():
		"Android":
			return Engine.has_singleton(ANDROID_PLUGIN)
		"iOS":
			return ClassDB.class_exists(IOS_CLASS)
	return false

# Is there a sign-in the title screen should offer (its "Sign in" button, title.gd)? False until the Play Games
# sign-in in the TODO block below is wired; then: available() and not signed_in().
static func sign_in_offered() -> bool:
	return false

static func signed_in() -> bool:
	return available() and _signed_in

# ------------------------------------------------------------------ the rule (pure: no files, no plugin)

static func _num(v) -> float:
	return float(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else 0.0

# every hero's level added up. Reads save.hero.levels {hero id: level} and takes nothing for granted.
static func hero_levels(save: Dictionary) -> int:
	var h = save.get("hero", {})
	if typeof(h) != TYPE_DICTIONARY:
		return 0
	var lv = h.get("levels", {})
	if typeof(lv) != TYPE_DICTIONARY:
		return 0
	var total := 0
	for id in lv:
		total += int(_num(lv[id]))
	return total

# How far a save has come, as one number. All three parts only ever go UP while playing, so on one phone
# a later save never scores lower. One cleared stage = 1000, one hero level = 50, ten pilot XP = 1.
# It is a rough measure, only used to tell which of two saves is further.
static func progress_score(save: Dictionary) -> int:
	var cleared := maxi(int(_num(save.get("stage_unlocked", 1))) - 1, 0)
	var xp := maxf(_num(save.get("pilot_xp", 0)), 0.0)
	return cleared * 1000 + hero_levels(save) * 50 + int(xp / 10.0)

# nothing to lose: no stage cleared and no pilot XP (a new install, or a save that was never played)
static func is_fresh(save: Dictionary) -> bool:
	return save.is_empty() or (_num(save.get("stage_unlocked", 1)) <= 1.0 and _num(save.get("pilot_xp", 0)) <= 0.0)

# when the save was last written (unix seconds); 0 = never stamped (a save from before cloud saving)
static func saved_at(save: Dictionary) -> float:
	return _num(save.get("saved_at", 0))

static func stamp(save: Dictionary) -> void:
	save["saved_at"] = int(Time.get_unix_time_from_system())

# "local" = keep the phone's save (and upload it), "cloud" = take the cloud's copy, "ask" = the player picks.
static func choose(local_save: Dictionary, cloud_save: Dictionary) -> String:
	if cloud_save.is_empty():
		return "local"   # nothing in the cloud yet: this phone's save goes up
	if is_fresh(local_save):
		return "cloud"   # a new phone or a fresh install: nothing here to lose
	var ls := progress_score(local_save)
	var cs := progress_score(cloud_save)
	var lt := saved_at(local_save)
	var ct := saved_at(cloud_save)
	if ls >= cs and lt >= ct:
		return "local"   # this phone is at least as far and at least as new (the everyday case)
	if cs >= ls and ct >= lt and lt > 0.0 and ct > 0.0:
		return "cloud"   # the cloud is further and newer: the player went on playing on another device
	return "ask"         # one is further, the other is newer, or a time is unknown: never guess

# one line for the "ask" sheet, e.g. "Stage 23  ·  hero levels 41  ·  saved 26 Nov 14:05"
static func summary(save: Dictionary) -> String:
	var cleared := maxi(int(_num(save.get("stage_unlocked", 1))) - 1, 0)
	var parts: Array = ["Stage %d" % cleared, "hero levels %d" % hero_levels(save)]
	var t := saved_at(save)
	if t > 0.0:
		var d := Time.get_datetime_dict_from_unix_time(int(t) + int(Time.get_time_zone_from_system().bias) * 60)
		var months := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
		parts.append("saved %d %s %02d:%02d" % [int(d.day), months[clampi(int(d.month) - 1, 0, 11)], int(d.hour), int(d.minute)])
	return "  ·  ".join(parts)

# ------------------------------------------------------------------ the plugin (not wired yet)
# ==========================================================================================================
# TODO (lead): THE PLUGIN CALLS. The three functions below do nothing yet. The class names in the comments
# exist only once the addon is installed, which is why they are comments.
#
# WHEN (part 5 of the plan): download at the first launch, at every start and right after sign-in; upload
# after a fight ends and when the app goes to the background (AppGuard.to_background), never more often
# than once every few minutes, and only when the save changed since the last upload.
#
# ANDROID, "Google Play Games Services for Godot" v3.x (autoload GodotPlayGameServices + one Node per service):
#   GodotPlayGameServices.initialize()                        # once; answers PLUGIN_NOT_FOUND on a PC
#   var sign := PlayGamesSignInClient.new()                   # add it to the tree (its _ready connects)
#   sign.user_authenticated.connect(func(ok: bool): _signed_in = ok)
#   sign.is_authenticated()                                   # Play Games signs in by itself at launch;
#   sign.sign_in()                                            # ... this is the manual button in Settings
#   var snaps := PlayGamesSnapshotsClient.new()               # add it to the tree
#   snaps.game_loaded.connect(func(snapshot): ...)            # null = no cloud save yet -> choose() says "local"
#   snaps.game_saved.connect(func(ok: bool, name: String, description: String): ...)
#   snaps.conflict_emitted.connect(func(conflict): ...)       # both copies arrive: run choose() on them
#   snaps.load_game(SLOT, false)
#   snaps.save_game(SLOT, "Stage 23", JSON.stringify(save).to_utf8_buffer(), played_ms, progress_score(save))
#
# iOS, "GodotApplePlugins" (its Foundation part; the Game Center part is only needed for achievements):
#   var kv = NSUbiquitousKeyValueStore.default_store()        # null where there is no iCloud (and on a PC)
#   kv.did_change_externally.connect(func(reason: int, keys: PackedStringArray): ...)   # another device wrote
#   kv.synchronize()
#   var bytes = kv.object_for_key(SLOT)                       # null = no cloud save yet
#   kv.set_data(JSON.stringify(save).to_utf8_buffer(), SLOT)  # the last write wins: ALWAYS read and choose() first
#   _signed_in = kv != null                                   # iCloud needs no sign-in screen of its own
# ==========================================================================================================

# Ask the platform to sign the player in (Android: the Play Games profile; iOS: nothing to ask, iCloud is
# the phone's own account). Safe to call anywhere: it does nothing without the plugin.
static func sign_in() -> void:
	if not available():
		return
	# TODO (lead): see the block above

# Send this save up. False = nothing was sent (no plugin, not signed in, or not wired yet).
static func upload(save: Dictionary) -> bool:
	if not signed_in() or save.is_empty():
		return false
	# TODO (lead): see the block above
	return false

# Fetch the cloud's copy and hand it to `on_done` as a Dictionary ({} = none, or no cloud here).
# The caller then runs choose(local, cloud) and acts on the answer.
static func download(on_done: Callable) -> void:
	if not on_done.is_valid():
		return
	if not signed_in():
		on_done.call({})
		return
	# TODO (lead): see the block above
	on_done.call({})
