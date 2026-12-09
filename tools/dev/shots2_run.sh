#!/bin/sh
# One capture run of tools/dev/shots2_capture.gd in its own save folder. Usage (from the project folder):
#   sh tools/dev/shots2_run.sh <out folder> <480|864|864s> VAR=value ...
#   e.g. sh tools/dev/shots2_run.sh captures_review/shots2/after 864 S2_MODE=fight S2_STAGE=35
# 864 = a phone's sharpness (the PC's screen cuts the window to about 1760 tall, so the field comes out a little
# wider than a phone's); 864s = the same sharpness on a shorter field (480 x 960) that fits the PC's screen whole.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; W="$2"; shift 2
VH=1040; RES="480x1040"
[ "$W" = "864" ] && RES="864x1872"
[ "$W" = "864s" ] && VH=960 && RES="864x1728"
sed "s/skybound_sim/skybound_sim_${S2_KEY:-shots2}/" tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' "$VH" >> override.cfg
env S2_OUT="$OUT" "$@" "$G" --path . --resolution "$RES" --script res://tools/dev/shots2_capture.gd 2>&1 | grep -E "picture:|ERROR|error|fight ended|SCRIPT"
rm -f override.cfg
