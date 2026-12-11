#!/bin/bash
# REVIEW of fmb (DESIGN-DECISIONS 10.l): the reviewer's own runs, real presses through tools/dev/rv_fm_drive.gd.
#   bash tools/dev/rv_fmb_all.sh [group]    (group: storm map quest reopen motion sizes resume ends old; none = all)
# Pictures: captures_review/rv_fmb/<tag>_*.png. Delete override.cfg afterwards.
# NOTE: a page tapped in Home's first seconds is still being read from disk (a thread); the tool's frames run faster
# than a phone's, so the waits after such a tap are long (wait:700). A short wait reads "nothing happened" wrongly.
W=tools/dev/save_fm_won.json          # a new save that has just won stage 1 (the walk is due)
RICH=tools/dev/save_rich.json         # an older save far in (stage 27)
RESUME='"resume":{"stage":2,"elite":false,"wave":2,"cards":{},"level":2,"xp":0,"picks":0,"refreshes":0,"hp":1,"shield":1,"hull":1,"score":100,"kills":5,"coins":3,"hero":"rook"}'
R="bash tools/dev/rv_fmb_run.sh"
G1="$1"
want() { [ -z "$G1" ] || [ "$G1" = "$1" ]; }
say() { echo; echo "=== $1"; }
SK="holewait;skip;wait:60"

if want storm; then
say "s1: SKIP, five fast taps on FIGHT, taps outside the cards, Store / Heroes / Home on the bar, FIGHT, Back twice"
RW_SAVE=$W $R 480 960 s1 "$SK;tap:240:824;wait:1;tap:240:824;wait:8;tap:240:824;wait:6;tap:240:824;wait:30;tap:240:824;wait:700;state;shot:1_after_storm;tap:240:60;wait:10;tap:30:400;wait:30;state;name:NavStore;wait:300;state;name:NavGear;wait:300;state;shot:3_heroes_again;name:NavBattle;wait:150;state;play;wait:300;state;shot:4_forced_again;back;wait:5;back;wait:200;state;quit"
say "s2: forced cards: a card and BUILD tapped twice fast, then Home, FIGHT twice fast = one fight, the building standing"
RW_SAVE=$W $R 480 960 s2 "$SK;play;wait:700;name2:First_armory;wait:30;name2:FirstBuildGo;wait:300;state;shot:1_built;name:NavBattle;wait:200;shot:2_home;tap:240:824;wait:2;tap:240:824;scene:battle;wait:120;state;shot:3_fight;quit"
say "s3: taps on the cards in their first half second (the deaf window) pick nothing"
RW_SAVE=$W $R 480 960 s3 "$SK;play;wait:700;back;wait:200;play;wait:14;tap:240:540;wait:3;tap:240:738;wait:3;tap:240:60;wait:120;state;shot:1_nothing_picked;quit"
fi

if want map; then
say "m1: the Campaign map on a new save: stage 2, PLAY -> the cards; Back = Home"
RW_SAVE=$W $R 480 960 m1 "$SK;name:NavModes;wait:500;tap:240:125;scene:stage_map;wait:300;text:GOT IT;wait:200;tap:99:667;wait:120;shot:1_sheet;text:PLAY;scene:hub;wait:500;state;shot:2_forced;back;wait:200;state;quit"
say "m2: the map again (save kept): stage 1 played again, PLAY -> the cards"
$R 480 960 m2 "wait:200;text:Later;wait:90;name:NavModes;wait:500;tap:240:125;scene:stage_map;wait:300;tap:176:778;wait:120;shot:1_sheet;text:PLAY;wait:60;text:REPLAY;scene:hub;wait:500;state;shot:2_forced;quit"
fi

if want quest; then
say "q1: Quests, Go on 'Clear 5 stages' -> the cards"
RW_SAVE=$W $R 480 960 q1 "$SK;name:NavQuests;wait:500;tap:190:478;wait:700;state;shot:1_after_go;quit"
fi

if want reopen; then
say "x1: the game closed with the forced cards up ..."
RW_SAVE=$W $R 480 960 x1 "$SK;play;wait:700;state;quit"
say "x2: ... and opened again: Home clear from its first frame (filmed), FIGHT -> the cards, Repair Bay, BUILD, closed again while it flies"
RW_FILM=3 $R 480 960 x2 "wait:30;state;wait:150;text:Later;wait:60;play;wait:300;state;name:First_repair_bay;wait:20;shot:1_picked;name:FirstBuildGo;wait:12;state;quit"
say "x3: ... opened again: the building stands, no dim, FIGHT is a fight"
RW_FILM=3 $R 480 960 x3 "wait:30;state;wait:200;text:Later;wait:60;shot:1_home;play;scene:battle;wait:100;state;shot:2_fight;quit"
say "x4: closed at the pad step (walk not skipped), opened: Home dark at once, the way lit"
RW_SAVE=$W $R 480 960 x4 "hole;holewait:pad;state;quit"
RW_FILM=3 $R 480 960 x5 "wait:20;state;holewait;state;shot:1_way_lit;quit"
fi

if want motion; then
say "rm: Reduce motion"
RW_SAVE=$W RW_PATCH='{"reduce_motion":true}' RW_FILM=3 $R 480 960 rm "wait:12;state;holewait;skip;wait:60;play;wait:700;state;shot:1_forced;tap:240:60;wait:30;state;back;wait:200;state;play;wait:300;name:First_armory;wait:10;name:FirstBuildGo;wait:200;state;shot:2_built;name:NavBattle;wait:200;play;scene:battle;wait:100;state;quit"
say "bs: Battery saver"
RW_SAVE=$W RW_PATCH='{"perf":"saver"}' RW_FILM=3 $R 480 960 bs "wait:12;state;holewait;skip;wait:60;play;wait:400;state;shot:1_forced;tap:240:60;wait:30;state;back;wait:120;state;play;wait:200;name:First_shield_gen;wait:10;name:FirstBuildGo;wait:150;state;shot:2_built;name:NavBattle;wait:120;play;scene:battle;wait:60;state;quit"
fi

if want sizes; then
say "h854: 480 x 854"
RW_SAVE=$W $R 480 854 h854 "wait:2;shot:0_first;holewait;shot:1_walk;skip;wait:60;play;wait:700;state;shot:2_forced;name:First_armory;wait:20;shot:3_picked;back;wait:200;state;shot:4_home;quit"
say "w864: 864 x 960 (wide)"
RW_SAVE=$W $R 864 960 w864 "wait:2;shot:0_first;holewait;shot:1_walk;skip;wait:60;play;wait:700;state;shot:2_forced;name:First_repair_bay;wait:20;shot:3_picked;name:FirstBuildGo;wait:300;state;shot:4_built;quit"
fi

if want resume; then
say "res1: a fight to continue while the walk is due: CONTINUE -> the cards; SKIP there; Back; FIGHT -> the cards; Shield Generator"
RW_SAVE=$W RW_PATCH="{$RESUME}" RW_FILM=3 $R 480 960 res1 "wait:150;state;shot:1_question;text:CONTINUE;wait:700;state;shot:2_after_continue;skip;wait:60;state;back;wait:200;state;shot:3_home;play;wait:300;state;name:First_shield_gen;wait:20;name:FirstBuildGo;wait:300;state;quit"
say "res2: ... opened again (the note was kept): the question comes back, CONTINUE is the fight now, the building standing"
$R 480 960 res2 "wait:200;state;shot:1_question_again;text:CONTINUE;scene:battle;wait:100;state;shot:2_fight;quit"
fi

if want ends; then
say "e1: a bad-state save inside a stage 2 fight (as if started before this build): lost, the end card's buttons"
RW_SAVE=$W RW_PATCH='{"walks":{"base1":99},"stage_unlocked":3,"selected_stage":2,"seen_new":["ability","pods"]}' RW_SPEED=3 RW_SCENE=res://battle.tscn $R 480 960 e1 "scene:battle;wait:60;fight:lose;wait:120;shot:1_end_card;text:Retry;scene:hub;wait:500;state;shot:2_forced;quit"
fi

if want old; then
say "old1: an older save (stage 27): Home's first frames filmed, FIGHT is a fight"
RW_SAVE=$RICH RW_FILM=3 $R 480 960 old1 "wait:40;state;wait:200;text:Later;wait:60;state;play;scene:battle;wait:60;state;quit"
say "old2: a save of an OLD BUILD (no 'fm' mark at all), stage 1 won, no building: nothing of this, FIGHT is a fight"
RW_SAVE=$W RW_PATCH='{"walks":{}}' RW_DROP=fm RW_FILM=3 $R 480 960 old2 "wait:40;state;wait:200;text:Later;wait:60;text:GOT IT;wait:60;state;shot:1_home;play;scene:battle;wait:60;state;shot:2_fight;quit"
fi

if want modes; then
BAD='{"fm":1,"fm_pick":"","base":{},"walks":{"base1":99}}'   # an older-rule skip far in: new-style save, stage 27, no building
i=0
for xy in "355:310" "125:740" "355:740"; do
i=$((i+1))
say "n$i: bad-state save, stage 27: Modes tile at $xy (1 Element Trials, 2 Ranks, 3 the Weekly Event), its gold button -> the cards"
RW_SAVE=$RICH RW_PATCH=$BAD $R 480 960 n$i "wait:200;text:Later;wait:90;name:NavModes;wait:500;tap:$xy;scene:mode_page;wait:200;shot:1_page;tap:240:907;scene:hub;wait:500;state;shot:2_forced;quit"
done
say "n4: the loss card's 'Build on the base' on a bad-state save: the Base page"
RW_SAVE=$W RW_PATCH='{"walks":{"base1":99},"stage_unlocked":3,"selected_stage":2,"seen_new":["ability","pods"]}' RW_SPEED=3 RW_SCENE=res://battle.tscn $R 480 960 n4 "scene:battle;wait:60;fight:lose;wait:120;text:Build on the base;scene:hub;wait:500;state;shot:1_base;quit"
fi
