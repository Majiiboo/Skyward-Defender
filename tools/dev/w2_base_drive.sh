#!/bin/bash
# w2_base: drive the Base page with real presses (tools/dev/rv_fm_drive.gd) in a window of W x H, its own save folder.
#   RW_PLAN="..." RW_SAVE=tools/dev/save_pgcard.json RW_OUT=captures_review/w2_base/drive_a  tools/dev/w2_base_drive.sh [W H]
# Prints the RW lines; override.cfg is removed again at the end.
cd "$(dirname "$0")/../.."
W=${1:-480}; H=${2:-960}
sed 's/skybound_sim/skybound_sim_w2_base/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$W" "$H" >> override.cfg
mkdir -p "$(dirname "${RW_OUT:-captures_review/w2_base/x}")"
"/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe" --path . --script res://tools/dev/rv_fm_drive.gd > out/w2b_drive.log 2>&1
grep -E "^RW|SCRIPT ERROR|ERROR:" out/w2b_drive.log | head -60
rm -f override.cfg
