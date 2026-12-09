#!/usr/bin/env bash
# THE DEVICE PASS of REVIEW-homefix.md (the approved Home refinements H1-H8, DESIGN-DECISIONS.md 0.1): Home through
# tools/dev/capture.gd with made-up saves (hints off). Run from the project folder:
#   bash tools/dev/homefix_shots.sh                          (writes and removes its own override.cfg)
#   OUT=captures_review/homefix/before bash tools/dev/homefix_shots.sh   (the same states on an older build)
#   ONLY="s25 f1" HS="960" bash tools/dev/homefix_shots.sh               (a few)
# Files: $OUT/homefix_<state>_<h>.png. Its own save folder (skybound_sim_homefix): the real save is never touched.
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="${OUT:-captures_review/homefix}"
SV="$OUT/saves"
mkdir -p "$OUT/tmp" "$SV"
NOW=$(date +%s)
BUILD=$(sed -n 's/^const BUILD := "\(.*\)".*/\1/p' build_info.gd)
COMMON="\"hints_on\": false, \"sound_on\": false, \"music_on\": false, \"boss_gift\": 2, \"last_seen\": $NOW, \"seen_build\": \"$BUILD\", \"energy_t\": $NOW, \"unlocks_kept\": [], \"unlocks_v\": 2"
MID="\"coins\": 12500, \"crystals\": 300, \"pilot_xp\": 9000, \"energy\": 55, \"hero\": {\"selected\": \"rook\", \"owned\": [\"rook\", \"sparks\"]}, \"materials\": {\"key_u\": 1}"
ALL="\"coins\": 48200, \"crystals\": 1240, \"pilot_xp\": 40000, \"energy\": 72, \"hero\": {\"selected\": \"rook\", \"owned\": [\"rook\", \"sparks\", \"frost\"]}, \"materials\": {\"key_u\": 3, \"key_e\": 1, \"beacon\": 4}"
save() {   # name json-body
	printf '{%s, %s}\n' "$COMMON" "$2" > "$SV/$1.json"
}
# a fresh save at stage 1 (H1: no Supply Pod card yet)
save f1 "\"stage_unlocked\": 1, \"selected_stage\": 1, \"energy\": 60"
# just after the first win: the Supply Pod's one moment (w1m), then Home with the card (w1)
save w1m "\"stage_unlocked\": 2, \"selected_stage\": 2, \"energy\": 60, \"seen_new\": [\"ability\"], \"unlocks_h1\": 1"
save w1 "\"stage_unlocked\": 2, \"selected_stage\": 2, \"energy\": 60"
# mid-game: a mini-boss stage (25) and the planet's boss (20)
save s25 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 25"
save s20 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 20"
# an ordinary stage, Patrol just collected ("Gathering")
save s23 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 23"
# everything open, everything waiting (Elite, Patrol's store full after 13 h, the free pod, beacons held)
save full "$ALL, \"stage_unlocked\": 46, \"selected_stage\": 45, \"patrol\": {\"stage\": 45, \"since\": $((NOW - 46800)), \"stored_s\": 0, \"store\": {}}"
save elite "$ALL, \"stage_unlocked\": 46, \"selected_stage\": 45, \"patrol\": {\"stage\": 45, \"since\": $((NOW - 9000)), \"stored_s\": 0, \"store\": {}}"
# an advantaged hero: Sparks (Scrap) on planet 2
save strong "\"coins\": 12500, \"crystals\": 300, \"pilot_xp\": 9000, \"energy\": 55, \"hero\": {\"selected\": \"sparks\", \"owned\": [\"rook\", \"sparks\"]}, \"stage_unlocked\": 26, \"selected_stage\": 15, \"patrol\": {\"stage\": 25, \"since\": $((NOW - 9000)), \"stored_s\": 0, \"store\": {}}"
# 12.5 million coins (and as many crystals)
save rich12m "\"coins\": 12500000, \"crystals\": 12500000, \"pilot_xp\": 9000, \"energy\": 55, \"hero\": {\"selected\": \"rook\", \"owned\": [\"rook\", \"sparks\"]}, \"stage_unlocked\": 26, \"selected_stage\": 23"
# the six planets (stage 3 of each: an ordinary stage, the three shortcuts over the planet)
for p in 1 2 3 4 5 6; do
	save "p$p" "$ALL, \"stage_unlocked\": 59, \"selected_stage\": $(((p - 1) * 10 + 3))"
done

shot() {   # state h [quit-after] [env...]
	local name="$1" h="$2" q="${3:-90}"
	shift 3
	sed 's/skybound_sim/skybound_sim_homefix/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	rm -f "$OUT"/tmp/*.png
	env CAP_SCENE=res://hub.tscn CAP_SAVE="$SV/$name.json" "$@" timeout 150 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "$q" > "$OUT/tmp/log.txt" 2>&1
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/homefix_${name}_${h}.png"
		echo "shot homefix_${name}_${h}"
	else
		echo "NO SHOT homefix_${name}_${h}"; tail -5 "$OUT/tmp/log.txt"
	fi
	rm -f override.cfg
}
want() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
for h in ${HS:-800 960 1100}; do
	want s25 && shot s25 "$h" 90
	for st in f1 w1 full; do
		want $st && { [ "$h" != 1100 ] || [ -n "$ONLY" ]; } && shot $st "$h" 90
	done
	want elite && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot elite "$h" 110 "CAP_CALL=_dbg_mode|Elite"
	for st in w1m s20 s23 strong rich12m p1 p2 p3 p4 p5 p6; do
		want $st && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot $st "$h" 110
	done
done
rm -rf "$OUT/tmp"
