class_name BuildInfo
extends RefCounted
# The build name shown in Settings and the Home menu. tools/dev/bump_build.sh updates it.
const BUILD := "1.0-dev436"
# THE GAME S NAME (Rudy 2026-12-02: "Starhold: Chibi Heroes"; it was the stand-in "Skybound Defender"). Shown on the title
# screen, Settings and the legal page. The Android package id stays com.skybound.defender (changing it would make a new app).
const GAME_NAME := "Starhold"
const GAME_SUB := "Chibi Heroes"
const GAME_FULL := "Starhold: Chibi Heroes"
# Developer build: Settings shows the DEVELOPER section (DevTools). Set false for a store build.
const DEV := false   # off for Rudy's dev166 playtest (he plays it as a new player)

# THE STORE BUILD (2026-11-25, for Google Play). The export preset "Android Play" carries the feature tag
# "store"; a build made with it answers true here, and nothing has to be edited by hand before a release.
# In a store build: no DEV MODE switch, no developer section, no testing switches in Settings.
# A test build (the plain "Android" preset, or the PC) answers false and keeps them.
static func store() -> bool:
	return OS.has_feature("store")

# Shown in Settings > About when filled in. Leave "" until they exist.
const PRIVACY_URL := ""      # the public address of the privacy policy (store_listing/privacy-policy.html, hosted)
const SUPPORT_EMAIL := ""    # where players write for help
