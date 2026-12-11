#!/usr/bin/env bash
# One review picture of the Campaign page, 480 x 960, into captures_review/w2_campaign/<name>.png (REVIEW-w2_campaign.md).
#   bash tools/dev/w2c_shot.sh <name> <early|far> <current|rows|road> [frames]
# Extra CAP_* switches of tools/dev/capture.gd pass through (CAP_SCROLL=..., CAP_CALL=...). Run from the project root.
# It writes its own override.cfg (a separate save folder) and removes it again. Saves: tools/dev/w2c_saves.gd.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; sv="$2"; route="$3"; qa="${4:-60}"
S="tools/dev/save_w2c_${sv}.json"
mkdir -p out captures_review/w2_campaign
sed 's/skybound_sim/skybound_sim_w2_campaign/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
rm -f out/w2c_*.png out/w2c_*.wav
meta="campaign_route=$route"
[ "$route" = "current" ] && meta=""
CAP_SCENE=res://stage_map.tscn CAP_META="$meta" CAP_SET="${CAP_SET:-_dbg_no_note=1}" CAP_SAVE="$S" "$G" --path . --script res://tools/dev/capture.gd --write-movie out/w2c_.png --quit-after "$qa" > out/w2c_log.txt 2>&1
last=$(ls out/w2c_*.png 2>/dev/null | tail -1)
if [ -n "$last" ]; then cp "$last" "captures_review/w2_campaign/${name}.png"; echo "ok $name"; else echo "FAIL $name"; tail -5 out/w2c_log.txt; fi
grep -E "SCRIPT ERROR|ERROR:" out/w2c_log.txt | head -5
rm -f out/w2c_*.png out/w2c_*.wav override.cfg
