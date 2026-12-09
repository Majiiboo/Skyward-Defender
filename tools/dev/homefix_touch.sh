#!/usr/bin/env bash
# the Home touch audit of REVIEW-homefix.md: tools/dev/touch_audit.gd on Home only, at 480 x 800 / 960 / 1100, with the
# rich test save and the device pass's own saves (run tools/dev/homefix_shots.sh first: it writes them). Its own save
# folder; the real save is never touched.   bash tools/dev/homefix_touch.sh
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
SV="${SV:-captures_review/homefix/saves}"
for h in 800 960 1100; do
	for sv in tools/dev/save_rich.json "$SV/w1.json" "$SV/full.json" "$SV/strong.json"; do
		[ -f "$sv" ] || continue
		sed 's/skybound_sim/skybound_sim_homefix/' tools/sim_override.cfg > override.cfg
		printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\n' "$h" >> override.cfg
		out=$(TA_ONLY=home TA_SAVE="$sv" timeout 200 "$G" --headless --path . --script res://tools/dev/touch_audit.gd 2>&1 | grep "SMALL\|TOUCH AUDIT")
		rm -f override.cfg
		echo "480x$h $(basename "$sv"): $out"
	done
done
