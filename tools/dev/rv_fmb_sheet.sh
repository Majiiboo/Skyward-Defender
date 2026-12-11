#!/bin/bash
# A contact sheet of a filmed run of the fmb review: bash tools/dev/rv_fmb_sheet.sh <tag> <grep pattern> [columns] [cell width]
# Reads captures_review/rv_fmb/<tag>_f*.png whose names match the pattern, writes captures_review/rv_fmb/sheet_<tag>.png.
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
D="captures_review/rv_fmb"
FILES=$(ls "$D" | grep "^$1_f" | grep -E "$2" | head -${RW_MAX:-24} | tr '\n' ',' | sed 's/,$//')
CDIR="$D" CFILES="$FILES" CW="${4:-230}" CCOLS="${3:-8}" OUTP="$D/sheet_$1.png" "$G" --headless --path . --script res://tools/dev/contact_sheet.gd 2>&1 | grep -a "ERROR" | head -5
echo "$D/sheet_$1.png"
