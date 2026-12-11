#!/bin/bash
# w2_end: every end-card picture of REVIEW-w2_end.md, into captures_review/w2_end/ (needs override.cfg with its own
# save folder and a 480 x 960 [display] block). One real fight a case: EC_AT frames of AUTO play, then the ending.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT=${OUT:-captures_review/w2_end}
run() {   # case end at [shots]
	EC_CASE=$1 EC_END=$2 EC_AT=$3 EC_SHOTS=${4:-6,18,36,70} EC_OUT=$OUT/$1 timeout 240 "$G" --path . --fixed-fps 60 --script res://tools/dev/w2_end_cap.gd 2>&1 | grep "^EC shot"
}
for c in ${CASES:-"first12 win 1500" "repeat8 win 900" "boss10 boss 900" "loss12 loss 1500" "hero12 hero 1500" "poor12 loss 900" "close10 loss 600" "horde loss 1200" "rush loss 900" "daily win 900" "pause12 pause 1500"}; do
	set -- $c
	run "$1" "$2" "$3" "$4"
done
