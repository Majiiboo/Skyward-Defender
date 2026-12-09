#!/bin/sh
# Home with the BATTLE tab open (the bottom bar's before / after) and the Quests page (its tab row), REVIEW-thorn3.md:
#   sh tools/dev/thorn3_bar.sh before|after      (NAV_MATTE=0 in front of it = the old crystal bar)
# A made-up mid-game save in its own save folder (skybound_sim_thorn3); writes and removes its own override.cfg.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
N="$1"
D="captures_review/thorn3/$N/bar"
mkdir -p "$D/tmp"
NOW=$(date +%s)
BUILD=$(sed -n 's/^const BUILD := "\(.*\)".*/\1/p' build_info.gd)
printf '{"hints_on": false, "sound_on": false, "music_on": false, "boss_gift": 2, "last_seen": %s, "seen_build": "%s", "energy_t": %s, "unlocks_kept": [], "unlocks_v": 2, "coins": 12500, "crystals": 300, "pilot_xp": 9000, "energy": 55, "heroes": {"owned": ["rook", "sparks"]}, "stage_unlocked": 26, "selected_stage": 25}\n' "$NOW" "$BUILD" "$NOW" > "$D/save.json"
TAG=""
[ "$NAV_MATTE" = "0" ] && TAG="_crystal"
shot() {   # name, frames, env...
	name="$1"; q="$2"; shift 2
	sed "s/skybound_sim/skybound_sim_thorn3/" tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
	rm -f "$D"/tmp/*.png
	env CAP_SCENE=res://hub.tscn CAP_SAVE="$D/save.json" "$@" "$G" --path . --script res://tools/dev/capture.gd --write-movie "$D/tmp/f.png" --fixed-fps 60 --quit-after "$q" > "$D/tmp/log.txt" 2>&1
	LAST=$(ls "$D/tmp" | grep png | sort | tail -1)
	cp "$D/tmp/$LAST" "$D/$name$TAG.png"
	rm -f override.cfg
	echo "picture: $D/$name$TAG.png"
}
shot home 90
shot quests 130 CAP_META=hub_tab=NavQuests
shot quests_tab 130 "CAP_META=hub_tab=NavQuests,quests_tab=2"
rm -rf "$D/tmp"
