# Home info fixes (Rudy's 7 Dec phone notes 6, 7, 10-14)

Built from SETTLED-2026-12-07.md (Home bullets). Quick check: SMOKE OK (0 failures), with a new "homeinfo" block.
Pictures were taken at 480 x 960 on the PC (captures_review/homeinfo/, not in git).

## What changed

| Note | Before | After |
|---|---|---|
| 6. "Next Radar after stage 20" | A crosshair, then "Next Radar · after stage 20", even while ON stage 20 | Radar's own picture, then "New building: Radar · beat this stage". A building further on says "after stage 25". Base slots say "New base slot: Slot 3". On a replay or Elite, it says "after stage N" again. |
| 7. Enemy list | Title "This stage", then "Good against it" with buildings, then "Bring Electric · Rook STRONG HERE" | Title "Enemies". The enemy rows and the small threat tags (Boss, Armoured, Shooters) stay. Nothing else. |
| 10. Patrol runs off the screen | 9 or more loot types made one row wider than the phone, so the whole sheet (buttons too) ran past the edges | The loot chips wrap onto a second line, centred. Checked with a stage-50 save holding all 10 kinds: two neat rows, the sheet fits. |
| 11. "Fill now" | "Fill now ⚡5". After a fill, COLLECT turned gold again for a crumb (one coin or one shard) | "Claim again ⚡5", then ⚡10, then "Back tomorrow". The line under it: "Claim again: a full store now." A fill no longer makes a crumb: what the store holds stays the same, so COLLECT only lights up when something was really stored. |
| 12. Fuel info | Bar plus three rows of costs (a stage, an Elite stage, a Patrol fill) | Title, "+1 every 6 minutes, up to 60.", the bar with "37 / 60 · Full in 2h 18m" (or "Full"). No cost rows. |
| 13. Buying Fuel | Only on the "Not enough fuel" sheet | The same top-up (+30 Fuel for 50 crystals, unchanged) is the gold button of the Fuel sheet. When he cannot pay, the price shows red and there is no button. Also a "+30 Fuel" card in Store > Supplies, under Coin packs. |
| 14. Coins / crystals taps | Coins opened an info box. Crystals landed on Supply Pods, because the Crystals tab was hidden in test builds | Coins open Store > Supplies at the Coin packs. The Crystals tab always shows. While real purchases are off, every pack there says "Coming soon" and cannot be bought, so the crystal tap lands on it. |

## Small things that came with it
- The "Not enough fuel" sheet and the Fuel sheet now share one piece of code for the top-up button (Energy.refill_offer).
  The amounts did not change.
- Smoke: the Patrol checks now look for "Claim again". The check that a fill leaves the store alone now checks the whole
  amounts (the fix moves the leftover fractions). The Supplies order now has "Fuel" between Coin packs and Parts.

## Not checked
- Not on a phone. Only on the PC, at 480 x 960.
- Pressing the coin counter on Home was not run end to end (it changes the page). Smoke checks the code is there, and
  that the Store opens on Supplies with the Coin packs when asked.
- On the Coin packs link, the "Coin packs" header sits partly under the tab strip at the top. This is the Store's
  existing scroll-to-section (the same for Parts and Special). Not changed here.
- The Fuel price (50 crystals for 30) and coins as a second way to pay are left for the balance pass, as settled.
- ElementsChart.bring_row is no longer used on Home. It was left in elements_chart.gd, because another area is working
  on the element pages.

## Review (7 Dec, second pair of eyes)
Checked: the whole diff against SETTLED-2026-12-07.md (Home bullets) and the phone notes; the Patrol fill sum by
hand; old saves (nothing new is stored, Patrol reads old stores as before); the one-gold-button rule on each sheet;
no fight-screen change; no art redrawn. Pictures at 480 x 960 (captures_review/rv_homeinfo/, not in git): Home on
stage 20 and on a replay of 19, the Enemies sheet, the Fuel sheet (can pay / cannot pay), "Not enough fuel", Patrol
with ten loot kinds and empty, Store Supplies from the coin link, the Crystals tab. SMOKE OK.

Fixed:
- The coin link left "Coin packs" cut in half under the tab strip. The rows above settle for about a third of a
  second after the jump and pull the header up by ~11 px. The list now follows the header until it stands still (and
  lets go at the first touch). The same fix helps every Supplies link (Parts, Special).
- "beat this stage" was written into the unlock list itself, so the Base tab and Modes (which show no stage) read
  "New building: Radar · beat this stage". Now only Home says it, and only on the very stage that opens it; everywhere
  else "after stage 20". Smoke checks Home on stage 20 and on 19.
- The Crystals tab showed the Speed Pack "Coming soon" while Supplies sells it for 300 crystals (and it was offered
  even when owned). It shows there only when real money is on and it is not owned.
- Supplies sold Fuel before anything costs fuel (stages 1-4, no Patrol). It now follows Home's counter
  (Energy.in_use, shared with hub.gd fuel_shown).

Still open: nothing run on a phone; ElementsChart.bring_row is unused (another area's file); the Fuel price is for the
balance pass.
