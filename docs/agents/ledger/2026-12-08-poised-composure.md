---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/{N}
merged: {YYYY-MM-DD}
---
# Poised and Composure (first C++ patch)

## What

Adds the Rogue passive Poised (spell 60037, learned from the Rogue trainer at level 18) and makes Composure work. Poised
gives a one-use "Poised" buff (60038) that makes your next ability cost 10 less energy while you are at full energy and
out of combat. Composure raises the reduction to 15 or 20. The condition check is C++: `docker/patches/forever-rogue-scripts.patch`
adds `spell_rogue_forever.cpp` to the server's scripts. Needs the custom server image (`docs/server-build.md`).

## Why

Forever's Rogue has Poised and Composure; the database alone cannot check "full energy and out of combat".

## Files touched

- `docker/patches/forever-rogue-scripts.patch` (new)
- `tools/talents/data/rogue-abilities.json`, `tools/talents/data/rogue.json`
- `addons/ForeverTalents/Bonuses.lua` (regenerated)

## Upstream merge risk

low: only new files, plus a patch that adds one line each to `src/scripts/CMakeLists.txt` and `src/scripts/ScriptLoader.cpp`
in VMaNGOS. If the patch stops applying after a VMaNGOS update, the build stops and names it.
