#!/usr/bin/env bash
# Review picture (rv_w2_polish): bash tools/dev/rv_w2_shot.sh <name> <save json> [frames] [w] [h]
# into captures_review/rv_w2_polish/<name>.png; every CAP_* switch of tools/dev/capture.gd passes through.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; S="$2"; qa="${3:-80}"; W="${4:-480}"; H="${5:-960}"
mkdir -p out captures_review/rv_w2_polish
sed 's/skybound_sim/skybound_sim_rv_w2_polish/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$W" "$H" >> override.cfg
rm -f out/rvp_*.png out/rvp_*.wav
CAP_SAVE="$S" "$G" --path . --script res://tools/dev/capture.gd --write-movie out/rvp_.png --quit-after "$qa" > out/rvp_log.txt 2>&1
last=$(ls out/rvp_*.png 2>/dev/null | tail -1)
if [ -n "$last" ]; then cp "$last" "captures_review/rv_w2_polish/${name}.png"; echo "ok $name"; else echo "FAIL $name"; tail -5 out/rvp_log.txt; fi
grep -E "SCRIPT ERROR" out/rvp_log.txt | head -5
rm -f out/rvp_*.png out/rvp_*.wav override.cfg
