class_name BuildInfo
extends RefCounted
# The build name shown in Settings and the Home menu. tools/dev/bump_build.sh updates it.
const BUILD := "1.0-dev400"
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
