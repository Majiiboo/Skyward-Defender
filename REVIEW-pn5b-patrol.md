# Patrol: collect any time, fill with Fuel; What's New dots (5 Dec)

## 1. Patrol

**Before.** You could collect twice a day. Each collect cost 5 Fuel. The sheet said "1 collect left today", but the
drone kept farming after that, so players were confused.

**After.**
- **COLLECT is free and is not counted.** Collect whatever is stored, as often as you like. It is the gold button,
  and it is greyed only when nothing whole is stored yet.
- **Fill now** (the dark button under it) pays a **full store at once** (6 hours' worth at full speed). It is paid on
  top of what is stored, and the store's clock is left alone. You get two a day: the first costs **5 Fuel**, the
  second **10**. After that the button reads **Back tomorrow** and is greyed. Fills reset when the day changes. If the
  phone clock is set back, you get no fresh fills (same guard as before).
- **The free income did not grow.** With collects not counted, collecting every 3 hours would have paid 12 hours'
  worth a day instead of 9. A new daily limit, `Patrol.DAY_WORTH_S` (9 hours' worth at full speed), stops that.
  The old best day is still the best free day. The store's speed curve (full 3 h, half to 6 h, quarter to 12 h)
  and `DAY_CAP_S` are unchanged. Fills do not count against either limit. Once the day's limit is reached, the
  sheet's small line reads "Done for today. More tomorrow." (otherwise "Fill now: a full store at once.").
- **Red dot:** shows when 6 hours of loot are stored (as before). The "a collect left" condition is gone. Fills never
  light a dot.
- **Fuel info** (the Fuel pill and the Fuel sheet on Home): "Collect Patrol: 5" became "Patrol fill: 5 / 10".
- **Old saves:** `day_claims` is no longer read and is dropped on the next count. A save from today without the new
  `day_w` uses its day's seconds in its place (the safe side). Checked in smoke.

**Daily income (coins only; the research bonus and salvage from gear rolls are left out):**

| Stage | One collect a day | Best free day, before (2 collects, 10 Fuel) | Best free day, after (0 Fuel) | One fill | Best day + both fills (15 Fuel) |
|---|---|---|---|---|---|
| 10 | 492 | 738 | 738 | 492 | 1722 |
| 30 | 466 | 699 | 699 | 466 | 1632 |
| 50 | 394 | 591 | 591 | 394 | 1378 |

In hours' worth at full speed: the best free day is 9 h before and after. With both fills it is 9 + 6 + 6 = 21 h.
Parts and essence grow in the same proportion. Price check: 15 Fuel buys 3 stages. Both fills pay about 12 hours'
worth of Patrol, which is about 4.8 stage clears' coins (COIN_RATE 0.4). So per Fuel, fills pay about 1.6x what
playing does, with no play involved. **Decide in the balance pass** whether that is too generous (for example,
make the second fill 15).

Files: patrol.gd (the rules), energy.gd (`PATROL_FILL := [5, 10]` replaces `PATROL_COST`), hub.gd (the sheet, the
Fuel texts, `_patrol_paid`), progress.gd (the dot), tools/dev/economy_check.gd (its simulated player collects for
free and buys no fills), tools/dev/smoke.gd (`_check_pn5b_patrol` plus the chores check updated).

Pictures: captures_review/pn5b_patrol/sheet00000069.png (COLLECT and "Fill now ⚡10"),
done00000069.png (Back tomorrow).

## 2. What's New dots

**Checked, nothing missing.** This was already built in ec93776 (phone notes 5 Dec, items 1-2):
- `hub.gd home_marks()` lights `MenuButton` while `WhatsNew.due()`. `_refresh_dots` paints it.
- `_menu_popup` puts a dot on the What's New row while it is due.
- `WhatsNew.show` marks the notes seen. The menu entry then calls `_on_energy_changed`, which repaints and clears
  the button dot. Settings > About opens the same sheet, and Home is rebuilt on return.
- Nothing opens What's New by itself. `_ready` calls only `WhatsNew.settle` (a brand-new player is quietly marked as
  having seen the notes, so he gets no dot). The only callers of `show` are the menu, Settings and debug hooks.

The existing smoke checks ("pn5 home: ...") cover both dots appearing, the row dot, both clearing on opening, and
no sheet on start. A capture (captures_review/pn5b_patrol/menu00000069.png) shows the red dot on the What's New row.

## Not checked
- Not tried on a phone. Not played by hand.
- The modes long check (modes_check.gd) and economy_check.gd were not run after the change.
- The Home menu button's dot was not seen in a capture: a hero-gift moment covered Home in that picture. Smoke
  checks that the dot node is there.
- How fills change the overall economy pace (balance pass).

SMOKE OK (0 failures).
