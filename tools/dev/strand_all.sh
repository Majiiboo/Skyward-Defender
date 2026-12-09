#!/bin/sh
# The picture set of REVIEW-thorn3.md "Vine strand (9 Dec)" into captures_review/strand/<name>/ :
#   sh tools/dev/strand_all.sh before|after
# before = the same build with Luna's vine strand switched off (SIM_THORN3_OFF=strand: her 5 Dec band, the wall of
# thorn3); after = with it. The wall from rear to hero on the Hive sky (plain, Reduce motion, battery saver, low by
# the base) and on the ice planet, and what one wall costs to draw, at 480 and 864 wide. Save folder: skybound_sim_strand.
N="$1"
K="${STRAND_KEY:-strand}"   # STRAND_KEY: another save folder and picture folder (a reviewer's own set)
export S2_KEY=$K
[ "$N" = "before" ] && export SIM_THORN3_OFF=strand
R="sh tools/dev/shots2_run.sh"
D="captures_review/$K/$N"
mkdir -p "$D"
for W in ${STRAND_W:-480 864}; do
	O="$D/w$W"
	for T in ${STRAND_T:-hive hive_reduced hive_saver ice hive_low cost cost_saver}; do
		case $T in
			hive) $R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive ;;
			hive_reduced) $R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_reduced S2_REDUCED=1 ;;
			hive_saver) $R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_saver S2_PERF=saver ;;
			ice) $R $O $W S2_MODE=thorn S2_STAGE=35 S2_TAG=ice ;;
			hive_low) $R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_low S2_WALL_Y=90 ;;
			cost) $R $O $W S2_MODE=wallcost S2_STAGE=5 S2_TAG=hive ;;
			cost_saver) $R $O $W S2_MODE=wallcost S2_STAGE=5 S2_TAG=hive_saver S2_PERF=saver ;;
		esac
	done
done 2>&1 | tee -a "$D/log.txt"
