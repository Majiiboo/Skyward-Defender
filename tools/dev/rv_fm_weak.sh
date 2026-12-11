#!/bin/bash
# Review 1 of the first minutes: STAGE 1 WITH A WEAK PLAYER, before and after. tools/balance_sim.gd's test player
# never lets a bug reach the base on stage 1, so it cannot show what the missing Shield Generator costs a first-timer.
# Here the fight is flown by tools/dev/rv_fm_drive.gd with a SLOW THUMB (RW_SLOW px a frame; the test player's is 6):
# he trails the lowest bug and arrives late. BEFORE = an older save (Shield Generator by default, the old lesson and
# its rush); AFTER = a new save (no building, the base asleep). Real fights in a window, three times the clock.
#   bash tools/dev/rv_fm_weak.sh "1.2 0.7" 4        (thumb speeds, fights a row)
for S in $1; do
	for i in $(seq 1 ${2:-3}); do
		echo "thumb $S  BEFORE $(RW_SCENE=res://battle.tscn RW_FRESH=1 RW_PATCH='{"fm":0}' RW_SPEED=3 RW_SLOW=$S bash tools/dev/rv_fm_run.sh 480 960 weak "scene:battle;fight:win;wait:30;shot:before_${S}_$i;quit" | grep -a "fight over" | sed 's/  core tap.*//; s/RW fight over: //')"
		echo "thumb $S  AFTER  $(RW_SCENE=res://battle.tscn RW_FRESH=1 RW_SPEED=3 RW_SLOW=$S bash tools/dev/rv_fm_run.sh 480 960 weak "scene:battle;fight:win;wait:30;shot:after_${S}_$i;quit" | grep -a "fight over" | sed 's/  core tap.*//; s/RW fight over: //')"
	done
done
rm -f override.cfg
