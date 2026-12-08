---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/{N}
merged: {YYYY-MM-DD}
---
# Forever-style Rogue talent trees

## What

Adds `tools/talents/`, a build script that turns a talent spec (`data/rogue.json`) into a client patch
(`patch-3.MPQ`), a server `Talent.dbc` and a custom SQL file for `spell_template`. The Rogue spec follows WoW Forever's
trees: 34 talents fully working, 12 partly working (tooltip says what is missing), 8 placeholders.

## Why

Lets Will test Forever Rogue builds on the local server. The same tool can take other classes later.

## Files touched

- `tools/talents/` (new: `build.py`, `dbc.py`, `mpq.py`, `README.md`, `data/rogue.json`,
  `data/forever-rogue-talents.json`)

## Upstream merge risk

low: only new files. The generated DBC, MPQ and SQL stay in gitignored `storage/`.
