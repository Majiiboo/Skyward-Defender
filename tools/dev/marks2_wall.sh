#!/usr/bin/env bash
# THE TROPHY WALL PICTURES of REVIEW-marks2.md: the Battle tab (the Spotlight on its tier plinth) and the Secrets tab
# (no shelf line under an empty row), a veteran's wall (tools/dev/save_trophy.json), through tools/dev/capture.gd.
#   OUT=captures_review/marks2/after bash tools/dev/marks2_wall.sh        (HS="960" = one height)
# Its own save folder (skybound_sim_marks2): the real save is never touched. Writes and removes its own override.cfg.
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="${OUT:-captures_review/marks2/after}"
mkdir -p "$OUT/tmp"
shot() {   # name h quit-after [env...]
	local name="$1" h="$2" q="$3"
	shift 3
	sed 's/skybound_sim/skybound_sim_marks2/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	rm -f "$OUT"/tmp/*.png
	env CAP_SCENE=res://trophy_wall.tscn CAP_SAVE=tools/dev/save_trophy.json "$@" timeout 150 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "$q" > "$OUT/tmp/log.txt" 2>&1
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/${name}_${h}.png"
		echo "shot ${name}_${h}"
	else
		echo "NO SHOT ${name}_${h}"; tail -5 "$OUT/tmp/log.txt"
	fi
	rm -f override.cfg
}
for h in ${HS:-960 800 1100}; do
	shot wall_battle "$h" 90
	shot wall_secrets "$h" 90 "CAP_META=trophy_shelf=4"
done
rm -rf "$OUT/tmp"
