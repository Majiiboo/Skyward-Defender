#!/bin/bash
# Review 1 of the first minutes: the "try to break it" runs (tools/dev/rv_fm_drive.gd). From the repo root:
#   bash tools/dev/rv_fm_all.sh [group]     (group: skip close back tabs taps motion wide lose old auto resume; none = all)
# Every run prints its "RW" lines and leaves pictures in captures_review/rv_fm1/<tag>_*.png.
WON=tools/dev/save_fm_won.json
BUILT=tools/dev/save_fm_built.json
R="bash tools/dev/rv_fm_run.sh"
want() { [ -z "$G1" ] || [ "$G1" = "$1" ]; }
G1="$1"
say() { echo; echo "=== $1"; }

if want skip; then
say "SKIP on Home (step base), then the building is still his to choose (shield_gen)"
RW_SAVE=$WON $R 480 960 skip1 "hole;wait:5;wait:60;state;quit" >/dev/null
RW_SAVE=$WON $R 480 960 skip1 "holewait;skip;wait:40;state;shot:1_home_after_skip;name:NavGear;gtab:1;wait:90;state;shot:3_base_pad_ring;name:FirstChoose;wait:70;name:First_shield_gen;wait:20;name:FirstBuildGo;wait:120;state;shot:4_built;quit"
say "... reopened: no walk"
$R 480 960 skip1b "wait:160;state;shot:1_home;quit"
say "SKIP on the Base page (step pad), then the pad itself is tapped (repair_bay)"
RW_SAVE=$WON $R 480 960 skip2 "hole;holewait;skip;wait:40;state;shot:1_base_after_skip;tap:65:298;wait:70;state;shot:2_choice;name:First_repair_bay;wait:20;name:FirstBuildGo;wait:120;state;shot:3_built;quit"
say "SKIP while the choice is up (step pick)"
RW_SAVE=$WON $R 480 960 skip3 "hole;hole;wait:70;skip;wait:40;state;shot:1_choice_after_skip;name:First_armory;wait:20;name:FirstBuildGo;wait:120;state;quit"
say "SKIP after the building (step home)"
RW_SAVE=$WON $R 480 960 skip4 "hole;hole;wait:70;name:First_armory;wait:20;name:FirstBuildGo;wait:150;holewait;skip;wait:40;state;shot:1_after_skip;quit"
fi

if want close; then
say "CLOSED on the Base page (step pad), reopened"
RW_SAVE=$WON $R 480 960 close1 "hole;holewait;state;quit"
$R 480 960 close1 "holewait;state;shot:1_reopen_home;hole;holewait;state;shot:2_pad_again;quit"
say "CLOSED with the choice up (step pick), reopened"
RW_SAVE=$WON $R 480 960 close2 "hole;hole;wait:70;name:First_armory;wait:20;state;quit"
$R 480 960 close2 "holewait;state;hole;holewait;state;quit"
say "CLOSED a moment after BUILD (the building flying), reopened"
RW_SAVE=$WON $R 480 960 close3 "hole;hole;wait:70;name:First_repair_bay;wait:20;name:FirstBuildGo;wait:10;state;quit"
$R 480 960 close3 "holewait;state;shot:1_reopen_fight_lit;quit"
$R 480 960 close3b "wait:160;state;quit"
fi

if want back; then
say "BACK on Home during the walk (once), on the Base page, with the choice up, after the building"
RW_SAVE=$WON $R 480 960 back1 "holewait;back;wait:40;state;shot:1_home_back;wait:130;hole;holewait:pad;back;wait:100;state;shot:2_base_back;wait:60;hole;hole:pad;wait:50;state;back;wait:60;state;shot:3_choice_back;hole:pad;wait:50;name:First_armory;wait:20;name:FirstBuildGo;wait:30;back;wait:150;state;shot:4_after_build_back;holewait:fight;shot:5_fight_lit;wait:540;state;shot:6_pointer_gone;quit"
say "BACK twice within two seconds on Home during the walk: the game closes as it always does; reopened, the walk is there"
RW_SAVE=$WON $R 480 960 back2 "holewait;back;wait:20;back;wait:60;state;quit"
$R 480 960 back2 "holewait;state;quit"
fi

if want tabs; then
say "A TAB TAPPED during the walk: Store on Home (dimmed), Hero tab / Buildings sub-tab on the Base page, Store while the choice is up"
RW_SAVE=$WON $R 480 960 tabs1 "holewait;name:NavStore;wait:60;state;name:NavModes;wait:60;state;hole;holewait:pad;tap:240:120;wait:50;tap:120:69;wait:50;state;name:NavStore;wait:70;state;shot:1_after_blocked_taps;hole:pad;wait:70;state;name:NavStore;wait:90;state;shot:2_store_during_choice;holewait;state;quit"
say "... and the walk's own dim let go after 2.5 s without a target? (a tab tapped the moment the dim falls)"
RW_SAVE=$WON $R 480 960 tabs2 "wait:20;name:NavStore;wait:120;state;shot:1_store_before_walk;holewait;state;quit"
fi

if want taps; then
say "FAST DOUBLE TAPS: a card twice, another card, BUILD twice"
RW_SAVE=$WON $R 480 960 taps1 "hole;hole;wait:70;name2:First_shield_gen;wait:6;name2:First_repair_bay;wait:6;name2:FirstBuildGo;wait:150;state;shot:1_one_building;quit"
say "BUILD and a card in the same breath (card, BUILD, other card 4 frames later)"
RW_SAVE=$WON $R 480 960 taps2 "hole;hole;wait:70;name:First_armory;wait:10;name:FirstBuildGo;wait:1;name:First_shield_gen;wait:1;name:FirstBuildGo;wait:150;state;quit"
say "the pad tapped twice fast (two choices?)"
RW_SAVE=$WON $R 480 960 taps3 "hole;holewait;tap:65:298;wait:3;tap:65:298;wait:80;state;shot:1_one_choice;quit"
fi

if want motion; then
say "REDUCE MOTION"
RW_SAVE=$WON RW_PATCH='{"reduce_motion":true}' $R 480 960 rm "holewait;shot:1_home;hole;holewait;shot:2_pad;hole;wait:30;shot:3_choice;name:First_shield_gen;wait:10;name:FirstBuildGo;wait:6;shot:4_just_built;wait:150;state;shot:5_built;hole;wait:60;shot:6_fight_lit;play;scene:battle;wait:100;shot:7_s2;fight:lesson;wait:10;shot:8_lesson;core;wait:6;shot:9_tap;wait:40;shot:10_lit;state;quit"
say "BATTERY SAVER"
RW_SAVE=$WON RW_PATCH='{"perf":"saver"}' $R 480 960 bs "holewait;shot:1_home;hole;holewait;shot:2_pad;hole;wait:30;shot:3_choice;name:First_repair_bay;wait:10;name:FirstBuildGo;wait:6;shot:4_just_built;wait:150;state;shot:5_built;hole;wait:60;play;scene:battle;wait:100;fight:lesson;wait:10;shot:8_lesson;core;wait:6;shot:9_tap;wait:40;shot:10_lit;state;quit"
fi

if want wide; then
say "864 WIDE"
RW_SAVE=$WON $R 864 960 w864 "holewait;shot:1_home;hole;holewait;shot:2_pad;hole;wait:80;shot:3_choice;name:First_armory;wait:20;shot:4_picked;name:FirstBuildGo;wait:26;shot:5_fly;wait:150;shot:6_built;hole;wait:80;state;shot:7_fight_lit;play;scene:battle;wait:100;shot:8_s2;fight:lesson;wait:10;shot:9_lesson;core;wait:14;shot:10_tap;state;quit"
RW_FRESH=1 RW_SPEED=3 $R 864 960 w864a "wait:120;shot:1_home_new;play;scene:battle;wait:120;shot:2_s1;fight:win;wait:90;shot:3_win;quit"
fi

if want lose; then
say "STAGE 1 LOST, then won"
RW_FRESH=1 RW_SPEED=3 $R 480 960 lose1 "wait:120;play;scene:battle;fight:lose;wait:120;state;shot:1_s1_lost;text:Retry;wait:60;fight:win;wait:90;state;shot:2_s1_won_after;name:FmBuild;scene:hub;holewait;state;quit"
say "STAGE 2 LOST before the lesson; the next fight still holds it"
RW_SCENE=res://battle.tscn RW_SAVE=$BUILT RW_SPEED=3 $R 480 960 lose2 "scene:battle;fight:lose;wait:120;state;shot:1_s2_lost;text:Retry;wait:60;fight:win;wait:60;state;quit"
say "STAGE 2 WON with no bug ever near the base (every bug removed high up): the lesson waits for the next fight"
RW_SCENE=res://battle.tscn RW_SAVE=$BUILT RW_SPEED=3 $R 480 960 far2 "scene:battle;fight:nolesson;wait:90;state;shot:1_s2_won_no_lesson;text:Next stage;wait:60;fight:win;wait:60;state;quit"
say "FIGHT tapped before the walk starts (first half second on Home): stage 2 with no building"
RW_SAVE=$WON RW_SPEED=3 $R 480 960 early "wait:12;play;scene:battle;wait:100;shot:1_s2_no_building;fight:win;wait:90;state;shot:2_s2_win;text:Home;scene:hub;holewait;state;shot:3_home_walk_again;quit"
fi

if want old; then
say "AN OLDER SAVE far in (save_rich): nothing changes"
RW_SAVE=tools/dev/save_rich.json $R 480 960 old1 "wait:200;shot:1_home;text:Later;wait:90;name:NavGear;gtab:1;wait:90;shot:2_base;quit"
say "AN OLDER BUILD'S SAVE with only stage 1 won (no base written, no fm key)"
RW_PATCH='{"stage_unlocked":2,"selected_stage":2,"coins":120,"pilot_xp":40,"energy":30,"seen_new":["ability"],"unlocks_h1":1,"unlocks_kept":["ability"],"unlocks_v":2,"core_taught":true,"stars":{"1":3}}' RW_FRESH=1 RW_SPEED=3 $R 480 960 old2 "wait:200;state;shot:1_home;tap:240:300;wait:90;play;scene:battle;wait:100;shot:2_s2;fight:win;wait:60;state;quit"
say "... the same, the old lesson never taken"
RW_PATCH='{"stage_unlocked":2,"selected_stage":2,"coins":120,"pilot_xp":40,"energy":30,"stars":{"1":3}}' RW_FRESH=1 RW_SPEED=3 $R 480 960 old3 "wait:200;state;shot:1_home;play;scene:battle;wait:100;shot:2_s2;fight:win;wait:60;state;quit"
fi

if want auto; then
say "AUTO meets the lesson (a save that built late: stage 4 open, AUTO on)"
RW_SAVE=$BUILT RW_PATCH='{"stage_unlocked":5,"selected_stage":4,"stage_std":4,"auto_play":true}' RW_SPEED=2 RW_SCENE=res://battle.tscn $R 480 960 auto1 "scene:battle;wait:60;fight:auto;wait:60;state;shot:1_end;quit"
fi

if want resume; then
say "THE CRASH QUESTION while the walk is due (a stage 1 fight that never ended)"
RW_SAVE=$WON RW_PATCH='{"resume":{"stage":1,"elite":false,"wave":2,"cards":{},"level":2,"xp":0,"picks":0,"refreshes":0,"hp":1,"shield":1,"hull":1,"score":100,"kills":5,"coins":3,"hero":"rook"}}' $R 480 960 res1 "wait:150;state;shot:1_question;tap:240:915;wait:150;state;shot:2_after_no;wait:200;state;quit"
$R 480 960 res1b "holewait;state;quit"
fi
rm -f override.cfg
