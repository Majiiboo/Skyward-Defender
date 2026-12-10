#!/usr/bin/env bash
# Pictures of the Modes pages for REVIEW-w1_modes.md (480 x 960, capture.gd, made-up saves in their own folder).
#   bash tools/dev/w1_modes_shots.sh before|after      -> captures_review/w1_modes/<before|after>_<page>.png
#   ONLY="horde ranks" bash tools/dev/w1_modes_shots.sh after     (some pages only)
# It writes and removes its own override.cfg. The early save is tools/dev/save_pn_home_early.json moved to stage 8,
# the late one tools/dev/save_rich.json moved to stage 46 (every mode open).
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
TAG="${1:-after}"
OUT=captures_review/w1_modes
mkdir -p "$OUT/tmp"
sed 's/"stage_unlocked": *[0-9]*/"stage_unlocked": 8/' tools/dev/save_pn_home_early.json > "$OUT/tmp/early.json"
sed 's/"stage_unlocked": *[0-9]*/"stage_unlocked": 46/' tools/dev/save_rich.json > "$OUT/tmp/late.json"
shot() {   # name save scene [env...]
	local name="$1" save="$2" scene="$3"
	shift 3
	sed 's/skybound_sim/skybound_sim_w1_modes/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
	rm -f "$OUT"/tmp/f*.png
	env CAP_SCENE="$scene" CAP_SAVE="$save" "$@" timeout 120 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "${QA:-90}" > "$OUT/tmp/log.txt" 2>&1
	grep -E "SCRIPT ERROR|Parse Error|ERROR:" "$OUT/tmp/log.txt" | head -5
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/${TAG}_${name}.png"
		echo "shot ${TAG}_${name}"
	else
		echo "NO SHOT ${TAG}_${name}"
	fi
	rm -f override.cfg
}
E="$OUT/tmp/early.json"
R=tools/dev/save_rich.json
L="$OUT/tmp/late.json"
want() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
want modes_early && shot modes_early "$E" res://modes.tscn
want modes_rich && shot modes_rich "$R" res://modes.tscn
want modes_late && shot modes_late "$L" res://modes.tscn
want mission_early && shot mission_early "$E" res://mode_page.tscn CAP_META=mode_page=mission
want mission_rich && shot mission_rich "$R" res://mode_page.tscn CAP_META=mode_page=mission
want mission_rich_low && shot mission_rich_low "$R" res://mode_page.tscn CAP_META=mode_page=mission CAP_SCROLL=400
want trials && shot trials "$R" res://mode_page.tscn CAP_META=mode_page=trials
want horde && shot horde "$L" res://mode_page.tscn CAP_META=mode_page=horde
want ranks && shot ranks "$L" res://mode_page.tscn CAP_META=mode_page=ranks
want ranks_all && shot ranks_all "$L" res://mode_page.tscn CAP_META=mode_page=ranks "CAP_CALL=_dbg_ranks_all"
want event && shot event "$L" res://mode_page.tscn CAP_META=mode_page=event
want event_low && shot event_low "$L" res://mode_page.tscn CAP_META=mode_page=event CAP_SCROLL=400
want bossrush && shot bossrush "$L" res://mode_page.tscn CAP_META=mode_page=bossrush
want exp_pick && shot exp_pick "$L" res://run_map.tscn
want exp_prize && shot exp_prize "$L" res://run_map.tscn "CAP_CALL=_dbg_pk_prize|1"
rm -rf "$OUT/tmp"
true
