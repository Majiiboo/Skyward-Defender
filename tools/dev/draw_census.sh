#!/bin/sh
# Rewrites the drawing calls of the fight's scripts so they are counted (tools/dev/draw_census.gd).
# ONLY in a clean working copy, and undo it afterwards:
#   sh tools/dev/draw_census.sh
#   PROBE_CENSUS=1 godot --path . --script res://tools/dev/perf_probe.gd      (override.cfg as in perf_probe.gd)
#   git checkout -- battle.gd backdrop.gd enemy_rig.gd shots.gd hero_fight.gd pilot_rig.gd pilot_rig_view.gd ui_kit.gd glass.gd
# Never commit the rewritten files.
K='circle|arc|polyline_colors|polyline|colored_polygon|polygon|line|dashed_line|multiline_string|multiline|string_outline|string|style_box|texture_rect_region|texture_rect|texture|rect|primitive|mesh'
for f in battle.gd backdrop.gd enemy_rig.gd shots.gd hero_fight.gd pilot_rig.gd pilot_rig_view.gd ui_kit.gd glass.gd; do
	sed -i -E \
		-e "s/([A-Za-z_][A-Za-z_0-9]*)\.draw_($K)\(/DC.d(\"draw_\2\", \1, /g" \
		-e "s/(^|[^A-Za-z_0-9.\"])draw_($K)\(/\1DC.d(\"draw_\2\", self, /g" \
		-e '0,/^extends .*/s//&\nconst DC = preload("res:\/\/tools\/dev\/draw_census.gd")/' \
		"$f"
done
