#!/bin/sh
# q_boss: one line a stage from each balance_sim output of tools/dev/q_boss_sim.sh.   sh tools/dev/q_boss_sum.sh <out folder>
# wins = stages won; boss down = fights in which the boss fell; s = seconds in the boss fight (all fights that reached
# her); hero% / base% = what the hero and the base (shield + hull) lost while she was up.
for F in human_before human_after auto_before auto_after; do
	echo "== $F"
	awk '
	/^BL / { st = $2; runs[st]++; if ($4 == "WIN") wins[st]++; if (!(st in seen)) { seen[st] = 1; order[++n] = st } }
	/^    boss [a-z_]+: (DOWN|still)/ {
		reached[st]++
		if ($0 ~ /: DOWN after/) down[st]++
		s = $0; sub(/.*after /, "", s); sub(/s in the fight.*/, "", s); secs[st] += s
		h = $0; sub(/.*the hero lost /, "", h); sub(/% of his health.*/, "", h); hero[st] += h
		b = $0; sub(/.*and the base /, "", b); sub(/% of shield.*/, "", b); base[st] += b
	}
	END { for (i = 1; i <= n; i++) { st = order[i]; r = reached[st] > 0 ? reached[st] : 1
		printf "stage %2d  wins %2d of %2d  boss reached %2d, down %2d  boss fight %5.1f s  hero lost %4.1f%%  base lost %4.1f%%\n", st, wins[st], runs[st], reached[st], down[st], secs[st] / r, hero[st] / r, base[st] / r } }
	' "$1/$F.txt"
done
