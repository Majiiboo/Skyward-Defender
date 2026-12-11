#!/bin/bash
# w2_base: one capture of a menu page (tools/dev/capture.gd) into captures_review/w2_base/NAME.png (the last frame).
#   tools/dev/w2_base_cap.sh NAME QUIT_AFTER [W H]     with CAP_SCENE / CAP_PAGE / CAP_SAVE / CAP_CALL / CAP_AT ... set
#   KEEP="20 30" also keeps those frames as NAME_f20.png ...
# Its own save folder (skybound_sim_w2_base); override.cfg is removed again at the end.
cd "$(dirname "$0")/../.."
W=${3:-480}; H=${4:-960}
sed 's/skybound_sim/skybound_sim_w2_base/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$W" "$H" >> override.cfg
S="${W2B_TMP:-out/w2b_mv}"
rm -rf "$S"; mkdir -p "$S" captures_review/w2_base
"/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe" --path . --script res://tools/dev/capture.gd --write-movie "$S/f.png" --quit-after "$2" > "$S/log.txt" 2>&1
last=$(ls "$S"/f*.png | tail -1)
cp "$last" "captures_review/w2_base/$1.png"
for k in $KEEP; do cp "$S/f$(printf %08d "$k").png" "captures_review/w2_base/$1_f$k.png" 2>/dev/null; done
grep -i "error\|parse" "$S/log.txt" | head -8
rm -f override.cfg
