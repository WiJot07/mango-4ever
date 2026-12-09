---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/10
merged: {YYYY-MM-DD}
---
# Ironforge test area (training dummy and gear vendors)

## What

`sandbox-sql/ironforge-test-area.sql` (copied into `storage/database/custom-sql/` on the PC) adds, in the middle of the
Ironforge Commons: a Training Dummy (91000, a copy of the level 63 "Unkillable Test Dummy" 14831), a Weapon Vendor
(91001), an Armor Vendor (91002) and a Rogue Supplier (91003). Entries 91000-91003 and spawn guids 9100000-9100003 are
reserved for it. Stock is unlimited at normal item prices (give gold with `.modify money`).

## Why

Will needs something to hit and endgame gear to test Mutilate and the other Rogue talents.

## Sources

Item entries and names were read from the server's own `item_template`. Positions come from nearby Ironforge spawns;
the floor height (501.6) is not checked against map data, so confirm with `.gps`.

## Open

- Dummy faction (7) may make Ironforge guards attack it; watch for this in game.
- Vendors are a copy of an existing Ironforge NPC, so all three look alike.
- Sandbox data only: not Forever-sourced.

## Upstream merge risk

none: custom SQL only, reserved id ranges.
