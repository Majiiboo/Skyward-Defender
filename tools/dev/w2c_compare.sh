#!/usr/bin/env bash
# captures_review/w2_campaign/campaign_compare.png from the six w2c_shot.sh pictures (early_/far_ x current/rows/road).
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
mkdir -p out
sed 's/skybound_sim/skybound_sim_w2_campaign/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=912\nwindow/size/viewport_height=1250\nwindow/size/mode=0\n' >> override.cfg
rm -f out/w2cc_*.png
"$G" --path . --script res://tools/dev/w2c_compare.gd --write-movie out/w2cc_.png --quit-after 6 > out/w2cc_log.txt 2>&1
last=$(ls out/w2cc_*.png 2>/dev/null | tail -1)
if [ -n "$last" ]; then cp "$last" captures_review/w2_campaign/campaign_compare.png; echo "ok compare"; else echo "FAIL"; tail -5 out/w2cc_log.txt; fi
rm -f out/w2cc_*.png out/w2cc_*.wav override.cfg
