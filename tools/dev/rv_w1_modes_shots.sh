#!/usr/bin/env bash
# Review pictures of the Modes pages (REVIEW-rv_w1_modes.md): 480 x 960, capture.gd, made-up saves in their own folder.
#   bash tools/dev/rv_w1_modes_shots.sh before|after [480|864]   -> captures_review/rv_w1_modes/<tag>_<page>[_w864].png
#   ONLY="horde ranks" bash tools/dev/rv_w1_modes_shots.sh after   (some pages only);  RM=1 = Reduce motion on (_rm);
#   H=800 = a shorter screen (_h800)
# Saves: early (stage 8), rich (tools/dev/save_rich.json, stage 27), late (stage 46), prog (stage 46 with progress in
# every mode: tools/dev/rv_w1_modes_save.gd). It writes and removes its own override.cfg.
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
TAG="${1:-after}"
W="${2:-480}"
OUT=captures_review/rv_w1_modes
SUF=""
H="${H:-960}"
RES="480x$H"
[ "$W" = "864" ] && RES="864x$((H * 9 / 5))" && SUF="_w864"
[ "$H" != "960" ] && SUF="${SUF}_h$H"
[ "$RM" = "1" ] && SUF="${SUF}_rm"
mkdir -p "$OUT/tmp"
cfg() {
	sed 's/skybound_sim/skybound_sim_rv_w1_modes_cap/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$H" >> override.cfg
}
mk() {   # out in [env...]
	local out="$1" inp="$2"
	shift 2
	cfg
	env RV_IN="$inp" RV_OUT="$out" RV_RM="$RM" "$@" timeout 60 "$G" --headless --path . --script res://tools/dev/rv_w1_modes_save.gd > "$OUT/tmp/mk.txt" 2>&1
	rm -f override.cfg
}
mk "$OUT/tmp/early.json" tools/dev/save_pn_home_early.json RV_STAGE=8
mk "$OUT/tmp/rich.json" tools/dev/save_rich.json
mk "$OUT/tmp/late.json" tools/dev/save_rich.json RV_STAGE=46
mk "$OUT/tmp/prog.json" tools/dev/save_rich.json RV_STAGE=46 RV_STATE=progress
shot() {   # name save scene [env...]
	local name="$1" save="$2" scene="$3"
	shift 3
	cfg
	rm -f "$OUT"/tmp/f*.png
	env CAP_SCENE="$scene" CAP_SAVE="$save" "$@" timeout 120 "$G" --path . --resolution "$RES" --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "${QA:-90}" > "$OUT/tmp/log.txt" 2>&1
	grep -E "SCRIPT ERROR|Parse Error|ERROR:" "$OUT/tmp/log.txt" | head -5
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/${TAG}_${name}${SUF}.png"
		echo "shot ${TAG}_${name}${SUF}"
	else
		echo "NO SHOT ${TAG}_${name}${SUF}"
	fi
	rm -f override.cfg
}
E="$OUT/tmp/early.json"
R="$OUT/tmp/rich.json"
L="$OUT/tmp/late.json"
P="$OUT/tmp/prog.json"
MP=res://mode_page.tscn
want() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
want modes_early && shot modes_early "$E" res://modes.tscn
want modes_rich && shot modes_rich "$R" res://modes.tscn
want modes_late && shot modes_late "$L" res://modes.tscn
want mission_early && shot mission_early "$E" $MP CAP_META=mode_page=mission
want mission_rich && shot mission_rich "$R" $MP CAP_META=mode_page=mission
want mission_prog && shot mission_prog "$P" $MP CAP_META=mode_page=mission
want mission_prog_low && shot mission_prog_low "$P" $MP CAP_META=mode_page=mission CAP_SCROLL=400
want trials && shot trials "$R" $MP CAP_META=mode_page=trials
want horde && shot horde "$L" $MP CAP_META=mode_page=horde
want horde_prog && shot horde_prog "$P" $MP CAP_META=mode_page=horde
want ranks && shot ranks "$L" $MP CAP_META=mode_page=ranks
want ranks_prog && shot ranks_prog "$P" $MP CAP_META=mode_page=ranks
want ranks_all && shot ranks_all "$P" $MP CAP_META=mode_page=ranks "CAP_CALL=_dbg_ranks_all"
want event && shot event "$L" $MP CAP_META=mode_page=event
want event_prog && shot event_prog "$P" $MP CAP_META=mode_page=event
want event_prog_low && shot event_prog_low "$P" $MP CAP_META=mode_page=event CAP_SCROLL=500
want bossrush && shot bossrush "$L" $MP CAP_META=mode_page=bossrush
want bossrush_prog && shot bossrush_prog "$P" $MP CAP_META=mode_page=bossrush
want bossrush_prog_low && shot bossrush_prog_low "$P" $MP CAP_META=mode_page=bossrush CAP_SCROLL=400
want exp_pick && shot exp_pick "$L" res://run_map.tscn
want exp_prize && shot exp_prize "$L" res://run_map.tscn "CAP_CALL=_dbg_pk_prize|1"
rm -rf "$OUT/tmp"
true
