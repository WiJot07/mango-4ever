---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/{N}
merged: {YYYY-MM-DD}
---
# Shank and the first placeholder talents

## What

Adds the Rogue ability Shank (two ranks, taught by the Rogue trainer at levels 24 and 44) and makes three
placeholder talents work: Flash of Steel, Boot Knife and Venom. All of it is data (`spell_template`,
`spell_proc_event`, `spell_chain`, `npc_trainer_template` rows and `Spell.dbc` rows in the client patch); no server C++.
The build tool gains support for non-talent spells (`data/rogue-abilities.json`).

## Why

Forever's Rogue trees have these talents; Will wants to test Rogue builds that use them.

## Files touched

- `tools/talents/build.py`, `tools/talents/README.md`
- `tools/talents/data/rogue.json`, `tools/talents/data/rogue-abilities.json` (new)
- `addons/ForeverTalents/Bonuses.lua` (regenerated)

## Upstream merge risk

low: only files this fork added. The built SQL writes rows with spell ids 60007 and 60014-60036 and trainer template
26 in the world database.
