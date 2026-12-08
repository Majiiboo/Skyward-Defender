#!/usr/bin/env bash
# THE DEVICE PASS of REVIEW-homev4.md: Home in every state ChatGPT asked to see (PAGE-SPECS.md 1.12), at 480 x 800,
# 960 and 1100, through tools/dev/capture.gd with made-up saves (hints off). Run from the project folder:
#   bash tools/dev/homev4_shots.sh                 (writes and removes its own override.cfg)
#   OUT=captures_review/homev4/before bash tools/dev/homev4_shots.sh     (the same states on an older build)
#   ONLY="s25 f1" HS="960" bash tools/dev/homev4_shots.sh                (a few)
#   REC=1 bash tools/dev/homev4_shots.sh           (also the wallpaper recording: ~60 frames at 960, joined by ffmpeg)
# Files: $OUT/homev4_<state>_<h>.png. Its own save folder (skybound_sim_homev4): the real save is never touched.
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
FF="${FF:-/c/Users/rudyd/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.2-full_build/bin/ffmpeg.exe}"
OUT="${OUT:-captures_review/homev4}"
SV="$OUT/saves"
mkdir -p "$OUT/tmp" "$SV"
NOW=$(date +%s)
BUILD=$(sed -n 's/^const BUILD := "\(.*\)".*/\1/p' build_info.gd)
COMMON="\"hints_on\": false, \"sound_on\": false, \"music_on\": false, \"boss_gift\": 2, \"last_seen\": $NOW, \"seen_build\": \"$BUILD\", \"energy_t\": $NOW, \"unlocks_kept\": [], \"unlocks_v\": 2"
MID="\"coins\": 12500, \"crystals\": 300, \"pilot_xp\": 9000, \"energy\": 55, \"heroes\": {\"owned\": [\"rook\", \"sparks\"]}, \"materials\": {\"key_u\": 1}"
save() {   # name json-body
	printf '{%s, %s}\n' "$COMMON" "$2" > "$SV/$1.json"
}
# mid-game: stage 25 picked (26 open: every Home thing up to the Season Pass is open)
save s25 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 25"
# a boss stage (20: the planet's boss) picked on the same save
save s20 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 20"
# a fresh save at stage 1
save f1 "\"stage_unlocked\": 1, \"selected_stage\": 1, \"energy\": 60"
# everything open, everything waiting: Elite open (41 cleared), Patrol loot (9 h stored), the free pod, beacons held,
# the daily gift
save full "\"coins\": 48200, \"crystals\": 1240, \"pilot_xp\": 40000, \"energy\": 72, \"heroes\": {\"owned\": [\"rook\", \"sparks\", \"frost\"]}, \"materials\": {\"key_u\": 3, \"key_e\": 1, \"beacon\": 4}, \"stage_unlocked\": 46, \"selected_stage\": 45, \"patrol\": {\"stage\": 45, \"since\": $((NOW - 32400)), \"stored_s\": 0, \"store\": {}}"
# Reduce motion on (the still picture), and the two enemy previews
save r25 "$MID, \"stage_unlocked\": 26, \"selected_stage\": 25, \"reduce_motion\": true"
save strip "$MID, \"stage_unlocked\": 26, \"selected_stage\": 25, \"enemy_preview\": \"strip\""
save portraits "$MID, \"stage_unlocked\": 26, \"selected_stage\": 25, \"enemy_preview\": \"portraits\""

shot() {   # state h [quit-after] [env...]
	local name="$1" h="$2" q="${3:-90}"
	shift 3
	sed 's/skybound_sim/skybound_sim_homev4/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	rm -f "$OUT"/tmp/*.png
	local sv="$name"
	case "$name" in event_*) sv="${name#event_}" ;; esac
	env CAP_SCENE=res://hub.tscn CAP_SAVE="$SV/$sv.json" "$@" timeout 150 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "$q" > "$OUT/tmp/log.txt" 2>&1
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/homev4_${name}_${h}.png"
		echo "shot homev4_${name}_${h}"
	else
		echo "NO SHOT homev4_${name}_${h}"; tail -5 "$OUT/tmp/log.txt"
	fi
	rm -f override.cfg
}
want() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
for h in ${HS:-800 960 1100}; do
	want s25 && shot s25 "$h" 90
	want f1 && { [ "$h" != 1100 ] || [ -n "$ONLY" ]; } && shot f1 "$h" 90
	want s20 && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot s20 "$h" 90
	want full && { [ "$h" != 1100 ] || [ -n "$ONLY" ]; } && shot full "$h" 90
	want event_full && { [ "$h" != 1100 ] || [ -n "$ONLY" ]; } && shot event_full "$h" 90 "CAP_CALL=_dbg_event_strip"
	want r25 && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot r25 "$h" 90
	want strip && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot strip "$h" 90
	want portraits && { [ "$h" == 960 ] || [ -n "$ONLY" ]; } && shot portraits "$h" 90
done
# THE WALLPAPER RECORDING: 60 frames at 15 a second (~4 s) of the stage-25 Home at 960, joined into an mp4
if [ -n "$REC" ]; then
	sed 's/skybound_sim/skybound_sim_homev4/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
	rm -rf "$OUT/rec" && mkdir -p "$OUT/rec"
	env CAP_SCENE=res://hub.tscn CAP_SAVE="$SV/s25.json" timeout 200 "$G" --path . --script res://tools/dev/capture.gd \
		--fixed-fps 15 --write-movie "$OUT/rec/f.png" --quit-after 100 > "$OUT/tmp/log.txt" 2>&1
	rm -f override.cfg
	# keep the last 60 frames (the first ones are the page fading in), renumbered frame_000 ...
	i=0
	for f in $(ls "$OUT"/rec/f*.png | sort | tail -60); do
		mv "$f" "$OUT/rec/frame_$(printf '%03d' $i).png"
		i=$((i + 1))
	done
	rm -f "$OUT"/rec/f[0-9]*.png "$OUT"/rec/*.wav
	"$FF" -y -loglevel error -framerate 15 -i "$OUT/rec/frame_%03d.png" -pix_fmt yuv420p -vf "scale=480:960" "$OUT/homev4_wallpaper.mp4" \
		&& echo "recorded $OUT/homev4_wallpaper.mp4 ($i frames)"
fi
rm -rf "$OUT/tmp"
