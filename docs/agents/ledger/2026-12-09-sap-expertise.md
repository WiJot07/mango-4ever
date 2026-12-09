---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/{N}
merged: {YYYY-MM-DD}
---
# Quick Getaway and Weapon Expertise (C++ patches)

## What

- **Quick Getaway:** a Sap script (`spell_rogue_sap` in `spell_rogue_forever.cpp`) lets a Rogue with the talent keep two
  targets Sapped, and gives a 3 second speed boost after a Sap lands (60040 +15%, 60041 +30%). The Sap spells' core
  single-target flag is cleared in SQL; the script enforces the limit instead (one target without the talent).
- **Weapon Expertise:** `docker/patches/forever-weapon-expertise.patch` edits `SpellCaster.cpp` so the attacker's dodge
  and parry chance against the victim drops by 1% or 2%.

## Why

Forever's Rogue talents; the database alone cannot count Sap targets or lower the target's dodge and parry.

## Files touched

- `docker/patches/forever-rogue-scripts.patch`, `docker/patches/forever-weapon-expertise.patch` (new)
- `tools/talents/data/rogue-abilities.json`, `tools/talents/data/rogue.json`
- `addons/ForeverTalents/Bonuses.lua` (regenerated)

## Upstream merge risk

low: new files. The Weapon Expertise patch edits `src/game/Objects/SpellCaster.cpp` in VMaNGOS (three small hunks in
`RollMeleeOutcomeAgainst`); if it stops applying after a VMaNGOS update the build stops and names it. Sap spells 6770,
2070 and 11297 no longer drop from a logged-out caster (the core flag is cleared).
