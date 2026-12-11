#!/bin/bash
# ectrim: the trimmed end cards, before and after (REVIEW-ectrim.md). Every case at 480 x 960 and 480 x 854.
#   bash tools/dev/ectrim_caps.sh            (TAG=before|after: the folder's prefix; writes and deletes override.cfg)
# One real fight a case (tools/dev/w2_end_cap.gd), its own save folder (skybound_sim_ectrim).
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
TAG=${TAG:-after}
OUT=captures_review/ectrim
for hgt in 960 854; do
	sed 's/skybound_sim/skybound_sim_ectrim/' tools/sim_override.cfg > override.cfg
	printf "\n[display]\nwindow/size/mode=0\nwindow/size/viewport_width=480\nwindow/size/viewport_height=$hgt\n" >> override.cfg
	for c in ${CASES:-normal8:win:900 repeat8:win:900 first12:win:1500 boss10:boss:900 boss10r:boss:900 hero12:hero:1500 loss12:loss:1500}; do
		set -- ${c//:/ }
		EC_CASE=$1 EC_END=$2 EC_AT=$3 EC_SHOTS=${SHOTS:-18,70} EC_OUT=$OUT/${TAG}_${hgt}_$1 timeout 240 "$G" --path . --fixed-fps 60 --script res://tools/dev/w2_end_cap.gd < /dev/null 2>&1 | grep "^EC shot\|SCRIPT ERROR"
		if [ "$TAG" = "after" ] && [ "$1" = "normal8" ]; then   # the ordinary win with its details opened in place
			EC_CASE=$1 EC_END=$2 EC_AT=$3 EC_SHOTS=90 EC_OPEN=72 EC_OUT=$OUT/${TAG}_${hgt}_${1}_open timeout 240 "$G" --path . --fixed-fps 60 --script res://tools/dev/w2_end_cap.gd < /dev/null 2>&1 | grep "^EC shot\|^EC open\|SCRIPT ERROR"
		fi
	done
done
rm -f override.cfg
