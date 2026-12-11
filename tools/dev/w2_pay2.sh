#!/usr/bin/env bash
# The w1_motion pay check (claims and purchases: Store gift, pod, reward cards) on this code, into captures_review/w2_polish/pay2_<tag>.txt
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
sed 's/skybound_sim/skybound_sim_w2_polish/' tools/sim_override.cfg > override.cfg
printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
"$G" --path . --fixed-fps 60 --script res://tools/dev/rv_w1_motion_pay.gd > out/w2_pay2.txt 2>&1
rm -f override.cfg
grep "^PAY" out/w2_pay2.txt > "captures_review/w2_polish/pay2_$1.txt"
wc -l "captures_review/w2_polish/pay2_$1.txt"
