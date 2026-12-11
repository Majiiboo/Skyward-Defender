#!/usr/bin/env bash
# All the review pictures of w2_polish (REVIEW-w2_polish.md), with a prefix: bash tools/dev/w2_polish_shots.sh after
# (run once on the code before the change with "before"). Saves: captures_review/w2_polish/saves (vet.json, early_coins.json).
P="${1:-after}"
V=captures_review/w2_polish/saves/vet.json
E=tools/dev/save_pn_home_early.json
CAP_SCENE=res://research_page.tscn CAP_CALL=_dbg_bonuses bash tools/dev/w2_polish_shot.sh ${P}_bonus_lab_vet $V 80
CAP_SCENE=res://star_chart.tscn CAP_CALL=_dbg_all bash tools/dev/w2_polish_shot.sh ${P}_bonus_chart_vet $V 80
CAP_SCENE=res://modes.tscn bash tools/dev/w2_polish_shot.sh ${P}_modes_early $E 80
CAP_SCENE=res://gear.tscn CAP_PAGE=0 bash tools/dev/w2_polish_shot.sh ${P}_heroes_early $E 90
CAP_SCENE=res://star_chart.tscn bash tools/dev/w2_polish_shot.sh ${P}_chart_early $E 80
CAP_SCENE=res://store.tscn CAP_META="store_tab=Supplies" bash tools/dev/w2_polish_shot.sh ${P}_store_supplies_early $E 80
CAP_SCENE=res://mode_page.tscn CAP_META="mode_page=ranks" bash tools/dev/w2_polish_shot.sh ${P}_ranks_early $E 80
CAP_SCENE=res://gear.tscn CAP_PAGE=0 bash tools/dev/w2_polish_shot.sh ${P}_heroes_vet $V 90
