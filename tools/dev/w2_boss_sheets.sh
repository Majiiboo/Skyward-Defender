#!/bin/sh
# w2_boss (REVIEW-w2_boss.md): every boss before (SIM_W2B=0) and after, then one sheet a boss: the top row before, the
# bottom row after (rest, tell_a, tell_b, release, mark). From the project folder: sh tools/dev/w2_boss_sheets.sh
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
R=captures_review/w2_boss
rm -rf "$R/before" "$R/after" "$R/sheets"
sh tools/dev/w2_boss_shots.sh "$R/before" W2_TAG=before SIM_W2B=0
sh tools/dev/w2_boss_shots.sh "$R/after" W2_TAG=after
mkdir -p "$R/sheets"
D="$(pwd -W 2>/dev/null || pwd)/$R"
for s in 05 10 15 20 25 30 35 40 45 50 55 60; do
	F=""
	N=0
	for v in before after; do
		for w in rest tell_a tell_b release mark; do
			f=$v/s${s}_$w.png
			if [ -e "$R/$f" ]; then F="$F,$f"; [ $v = before ] && N=$((N + 1)); fi
		done
	done
	CDIR="$D" CFILES="${F#,}" CW=240 CCOLS=$N OUTP="$D/sheets/s${s}.png" "$G" --headless --script res://tools/dev/contact_sheet.gd --path . >/dev/null 2>&1
done
ls "$R/sheets"
