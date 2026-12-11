#!/bin/bash
# rv_w2_end: the review's pictures of the result moment: a fresh save, an early save, 480 x 854 and 864 wide, into
# captures_review/rv_w2_end/. Writes its own override.cfg (save folder skybound_sim_rv_w2_end_cap); delete it after.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
mk() {
	sed 's/skybound_sim/skybound_sim_rv_w2_end_cap/' tools/sim_override.cfg > override.cfg
	printf "\n[display]\nwindow/size/mode=0\nwindow/size/viewport_width=$1\nwindow/size/viewport_height=$2\n" >> override.cfg
}
cap() {   # width height case end at shots out
	mk "$1" "$2"
	EC_CASE=$3 EC_END=$4 EC_AT=$5 EC_SHOTS=$6 EC_OUT=captures_review/rv_w2_end/$7 timeout 240 "$G" --path . --fixed-fps 60 --script res://tools/dev/w2_end_cap.gd < /dev/null 2>&1 | grep "^EC shot\|SCRIPT ERROR"
}
cap 480 960 fresh1 win 600 70 fresh1
cap 480 960 early4 loss 900 70 early4
cap 480 960 early4 hero 900 70 early4hero
cap 480 960 loss12 loss 1500 70 loss12_fix
cap 480 854 daily win 900 70 h854_daily
cap 480 854 boss10 boss 900 80 h854_boss10
cap 480 854 loss12 loss 1500 70 h854_loss12
cap 864 960 boss10 boss 900 80 w864_boss10
cap 864 960 loss12 loss 1500 70 w864_loss12
