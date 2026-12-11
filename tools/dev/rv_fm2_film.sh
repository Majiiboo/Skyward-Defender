#!/bin/bash
# Review 2 of the first minutes: THE FILM. A brand-new save from the title screen through stage 1, the win, the walk,
# the choice (FIRST = the building picked, default armory), stage 2 and its lesson, at 480 x 960 and real speed, a
# picture every 20 frames into captures_review/rv_fm2/<tag>/.   bash tools/dev/rv_fm2_film.sh [tag] [building]
T="${1:-film}"
B="${2:-armory}"
rm -rf "captures_review/rv_fm2/$T"
RW_LINES=200 RW_FRESH=1 RW_SCENE=res://title.tscn RW_FILM=${RW_FILM:-20} bash tools/dev/rv_fm2_run.sh 480 960 "$T/f" "wait:480;state;tap:240:760;scene:hub;wait:200;state;play;scene:battle;fight:win;wait:240;state;name:FmBuild;scene:hub;hole;hole:pad;wait:110;name:First_$B;wait:70;name:FirstBuildGo;wait:260;state;hole;holewait:fight;wait:90;play;scene:battle;fight:win;wait:240;state;quit"
rm -f override.cfg
