#!/bin/bash
# nightui captures (REVIEW-nightui.md): bash tools/dev/nightui_all.sh <prefix>   (prefix: before / after)
# 480x854. The Base page's empty pad on the walk's pad step and in the forced choice, stage 1 asleep (a still + a
# four-frame breathe strip, a frame every 54 = about 0.9 s), the Base page as the first building lands (the base wakes),
# stage 2's fight, and Reduce motion. Delete override.cfg afterwards.
P="${1:-after}"
W=tools/dev/save_fm_won.json
N=tools/dev/save_fm_new.json
R="bash tools/dev/nightui_run.sh 480 854"
RW_SAVE=$W $R ${P}_walk "hole;holewait:pad;wait:40;shot:1_pad;wait:22;shot:2_pad;wait:22;shot:3_pad;wait:22;shot:4_pad;state;quit"
RW_SAVE=$W $R ${P}_forced "holewait;skip;wait:40;play;wait:150;state;shot:1_forced;wait:30;shot:2_forced;quit" 
RW_SAVE=$W $R ${P}_wake "hole;hole:pad;wait:70;shot:1_choice;name:First_armory;wait:20;name:FirstBuildGo;wait:24;shot:2_landing;wait:20;shot:3_waking;wait:30;shot:4_waking;wait:90;shot:5_awake;quit"
RW_SAVE=$N RW_SCENE=res://battle.tscn $R ${P}_s1 "scene:battle;wait:90;shot:0_still;wait:54;shot:1_br;wait:54;shot:2_br;wait:54;shot:3_br;wait:54;shot:4_br;quit"
RW_SAVE=$N RW_SCENE=res://battle.tscn RW_PATCH='{"reduce_motion":true}' $R ${P}_s1rm "scene:battle;wait:90;shot:1_rm;wait:54;shot:2_rm;quit"
RW_SAVE=$W RW_PATCH='{"reduce_motion":true}' $R ${P}_walkrm "hole;holewait:pad;wait:40;shot:1_pad_rm;wait:44;shot:2_pad_rm;quit"
