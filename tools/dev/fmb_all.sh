#!/bin/bash
# fmb (DESIGN-DECISIONS 10.l, "every new player ends up with a first building"): every run of REVIEW-fmb.md, driven
# with real presses by tools/dev/rv_fm_drive.gd through tools/dev/fmb_run.sh. From the repo root:
#   bash tools/dev/fmb_all.sh [group]     (group: skip routes back reopen resume motion sizes old new; none = all)
# Each run prints its "RW" lines and leaves pictures in captures_review/fmb/<tag>_*.png. Delete override.cfg afterwards.
W=tools/dev/save_fm_won.json          # a new save that has just won stage 1 (the walk is due)
RICH=tools/dev/save_rich.json         # an older save far in (stage 27)
BAD='{"fm":1,"fm_pick":"","base":{},"walks":{"base1":99}}'   # ... made into "new save, no building, walk skipped under the old rule"
RESUME='"resume":{"stage":2,"elite":false,"wave":2,"cards":{},"level":2,"xp":0,"picks":0,"refreshes":0,"hp":1,"shield":1,"hull":1,"score":100,"kills":5,"coins":3,"hero":"rook"}'
R="bash tools/dev/fmb_run.sh"
F='s/ seen_new=.*gift_box=-//'
G1="$1"
want() { [ -z "$G1" ] || [ "$G1" = "$1" ]; }
say() { echo; echo "=== $1"; }

if want skip; then
say "a1: Home's first frames (FIGHT tapped at once: nothing), SKIP on Home, FIGHT -> the choice, taps outside, Store on the bar, Back, FIGHT, Armory, FIGHT = stage 2"
RW_SAVE=$W $R 480 960 a1 "state;shot:0_first_frames;play;wait:8;shot:1_early_fight_tap;wait:30;state;holewait;shot:2_walk_points;skip;wait:40;state;shot:3_home_after_skip;play;wait:150;state;shot:4_forced_choice;tap:240:60;wait:30;tap:20:900;wait:40;state;shot:5_store_on_the_bar;back;wait:120;state;shot:6_back_home;play;wait:150;state;name:First_armory;wait:20;shot:7_picked;name:FirstBuildGo;wait:150;state;shot:8_built;name:NavBattle;wait:90;play;scene:battle;state;quit" | sed "$F"
say "b: SKIP on the Base page (pad step), Home, FIGHT -> the choice, two taps outside (nothing), Back = Home, FIGHT again"
RW_SAVE=$W $R 480 960 b "hole;holewait:pad;skip;wait:40;state;shot:1_base_after_skip;name:NavBattle;wait:90;shot:2_home;play;wait:150;state;tap:240:60;wait:20;tap:440:300;wait:40;state;shot:3_taps_outside_nothing;back;wait:120;state;shot:4_back_is_home;play;wait:150;state;quit" | sed "$F"
say "c: SKIP with the choice up (pick step); it can still be closed there; Home, FIGHT -> forced; Shield Generator"
RW_SAVE=$W $R 480 960 c "hole;hole:pad;wait:70;skip;wait:40;state;shot:1_choice_after_skip;tap:240:60;wait:50;state;name:NavBattle;wait:90;play;wait:150;state;shot:2_forced;name:First_shield_gen;wait:20;shot:3_picked_shield;name:FirstBuildGo;wait:150;state;quit" | sed "$F"
say "d: SKIP after the building (home step): the walk is simply over, FIGHT is a fight"
RW_SAVE=$W $R 480 960 d "hole;hole:pad;wait:70;name:First_repair_bay;wait:20;shot:1_picked_repair;name:FirstBuildGo;wait:150;holewait:home;skip;wait:40;state;name:NavBattle;wait:90;shot:2_home;play;scene:battle;state;quit" | sed "$F"
say "e: taps in Home's first frames (FIGHT, Store, FIGHT): nothing"
RW_SAVE=$W $R 480 960 e "tap:240:824;wait:2;tap:240:824;wait:2;tap:60:908;wait:2;tap:240:824;wait:50;state;shot:1_still_home;quit" | sed "$F"
say "walk: the whole walk with no SKIP still ends in stage 2"
RW_SAVE=$W $R 480 960 walk "hole;hole:pad;wait:70;shot:1_choice;name:First_armory;wait:20;name:FirstBuildGo;wait:150;hole;holewait:fight;state;shot:2_fight_lit;hole;scene:battle;state;quit" | sed "$F"
fi

if want reopen; then
say "b2: the game closed in the forced state and opened again: Home (the Supply Pod hello, as after any SKIP), FIGHT -> the choice; Repair Bay"
RW_SAVE=$W RW_PATCH='{"walks":{"base1":52}}' $R 480 960 b2 "wait:120;state;text:Later;wait:90;shot:1_reopen_home;play;wait:150;state;shot:2_forced_again;name:First_repair_bay;wait:20;shot:3_picked_repair;name:FirstBuildGo;wait:150;state;shot:4_built;quit" | sed "$F"
fi

if want routes; then
say "r1: Campaign map, stage 27, PLAY"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 r1 "wait:200;text:Later;wait:60;name:NavModes;wait:150;tap:240:125;scene:stage_map;wait:150;text:GOT IT;wait:90;tap:377:682;wait:90;shot:2_stage_sheet;text:PLAY;wait:240;state;shot:3_after_play;quit" | sed "$F"
say "r2: Today's Mission, FIGHT"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 r2 "wait:200;text:Later;wait:60;name:NavModes;wait:150;shot:1_modes;tap:125:310;scene:mode_page;wait:150;shot:2_mission;text:FIGHT;wait:240;state;shot:3_after_fight;quit" | sed "$F"
say "r3: Horde, START"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 r3 "wait:200;text:Later;wait:60;name:NavModes;wait:150;tap:355:540;scene:mode_page;wait:150;shot:1_horde;text:START;wait:240;state;shot:2_after_start;quit" | sed "$F"
say "r4: Expedition, START"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 r4 "wait:200;text:Later;wait:60;name:NavModes;wait:150;tap:125:540;scene:run_map;wait:150;shot:1_expedition;text:START;wait:240;state;shot:2_after_start;quit" | sed "$F"
say "r5: a fight's end card, Next stage"
RW_SAVE=$W RW_PATCH='{"walks":{"base1":99},"stage_unlocked":3,"selected_stage":2,"seen_new":["ability","pods"]}' RW_SPEED=3 RW_SCENE=res://battle.tscn $R 480 960 r5 "scene:battle;wait:60;fight:win;wait:90;shot:1_end_card;text:Next;wait:240;state;shot:2_forced;quit" | sed "$F"
say "r7: Quests, Go on 'Fight 10 minutes'"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 r7 "wait:200;text:Later;wait:60;name:NavQuests;wait:150;shot:1_quests;tap:190:373;wait:240;state;shot:2_after_go;quit" | sed "$F"
fi

if want resume; then
say "r6: the crash question on a save skipped under the old rule: CONTINUE -> the choice; Back = Home"
RW_SAVE=$W RW_PATCH="{\"walks\":{\"base1\":99},\"seen_new\":[\"ability\",\"pods\"],$RESUME}" $R 480 960 r6 "wait:120;state;shot:1_question;text:CONTINUE;wait:200;state;shot:2_forced;back;wait:120;state;quit" | sed "$F"
say "res1: the crash question while the walk is due: Home dark at once, the question clear, CONTINUE -> the choice, Back -> the walk points again"
RW_SAVE=$W RW_PATCH="{$RESUME}" $R 480 960 res1 "wait:3;shot:0_first;wait:120;state;shot:1_question;text:CONTINUE;wait:200;state;shot:2_after_continue;back;wait:150;state;shot:3_back_home;quit" | sed "$F"
say "res2: ... and 'No, leave it': the walk points"
RW_SAVE=$W RW_PATCH="{$RESUME}" $R 480 960 res2 "wait:120;text:No;holewait;state;shot:1_walk_after_no;quit" | sed "$F"
fi

if want motion; then
say "rm: Reduce motion"
RW_SAVE=$W RW_PATCH='{"reduce_motion":true}' $R 480 960 rm "wait:2;shot:0_first;holewait;skip;wait:30;play;wait:120;state;shot:1_forced;tap:240:60;wait:30;state;back;wait:90;state;play;wait:120;name:First_armory;wait:10;name:FirstBuildGo;wait:90;state;shot:2_built;quit" | sed "$F"
fi

if want sizes; then
say "h854: 480 x 854"
RW_SAVE=$W $R 480 854 h854 "wait:2;shot:0_first;holewait;shot:1_walk;skip;wait:30;play;wait:150;state;shot:2_forced;back;wait:120;state;shot:3_home;quit" | sed "$F"
fi

if want old; then
say "old: an older save (fm = 0): no dim, FIGHT is a fight"
RW_SAVE=$RICH $R 480 960 old "wait:3;shot:0_first;wait:200;text:Later;wait:60;shot:1_home;state;play;scene:battle;wait:60;state;shot:2_fight;quit" | sed "$F"
fi

if want new; then
say "new: a brand-new save: stage 1, BUILD, Home (FIGHT tapped at once, twice), SKIP, FIGHT -> the choice, Shield Generator, stage 2 with its lesson"
RW_FRESH=1 RW_SPEED=3 $R 480 960 new "wait:120;shot:01_home;play;scene:battle;wait:60;fight:win;wait:90;shot:02_win_card;text:BUILD;scene:hub;shot:03_home_first_frames;play;wait:6;play;holewait;shot:04_walk;skip;wait:40;shot:05_after_skip;state;play;wait:160;shot:06_forced_choice;name:First_shield_gen;wait:20;name:FirstBuildGo;wait:40;shot:07_flying;wait:120;shot:08_built;state;name:NavBattle;wait:90;shot:09_home;play;scene:battle;wait:80;shot:10_stage2;fight:win;wait:60;state;shot:11_end;quit" | sed "$F"
fi
