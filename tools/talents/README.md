# Talent trees

Builds Forever-style talent trees for a 1.12.1 client and the VMaNGOS server
in this repository. Only the Rogue trees exist so far.

Nothing here contains game data. The build reads the DBC files that the
server extracted from your own client and writes new ones next to them.

## Files

- `build.py`: the build. Standard library Python 3, no packages.
- `dbc.py`, `mpq.py`: read and write DBC files, and write the client patch.
- `data/rogue.json`: the Rogue trees. Each talent has its place, its status
  (`full`, `part` or `placeholder`) and one entry per rank. A rank reuses a
  stock spell (`spell`), changing fields with `set`, or makes a new one
  (`new`, cloned from `clone`). Field names are `spell_template` columns.
  New spell IDs start at 60001; new talent IDs at 2001.
- `data/forever-rogue-talents.json`: Forever's layout and tooltip text, from
  [talentsforever.com](https://talentsforever.com/rogue/talents) (CC BY 4.0).

## Build

From the repository root:

```sh
python -I tools/talents/build.py \
  --dbc storage/mangosd/extracted-data/5875/dbc \
  --out storage/talents-build
```

The build must start from the stock `Talent.dbc`. Once the built file is
installed, the one in `--dbc` is no longer stock, so point `--talent` at your
backup (for example `--talent storage/talents-backup/Talent.dbc`). The build
stops with an error if the file it reads already holds built talents.

It writes:

- `client/patch-3.MPQ`: copy into the client's `Data` folder. Delete it to
  get the stock trees back in the client.
- `server/Talent.dbc`: replaces
  `storage/mangosd/extracted-data/5875/dbc/Talent.dbc`. Keep the original.
- `server/talents-rogue.sql`: copy into `storage/database/custom-sql/`. It
  changes `spell_template`, which stays changed if the file is removed, so
  back up the affected rows before the first install.

## Install

1. Back up `Talent.dbc` and the `spell_template` rows the SQL touches.
2. Copy the three files into place.
3. Restart the stack (`docker compose restart database realmd mangosd`; realmd must restart too, but only after the database reports healthy, or logins fail at character select): the
   database service runs the SQL on start, and the world server reads
   `Talent.dbc` and the spells on start.
4. Reset every Rogue's talents (`.reset talents` on the character, as a GM),
   since characters keep talent spells from the old trees.

## Status of each talent

`part` talents list what is missing in `missing`, and their tooltips say so
in game. `placeholder` talents show in the tree but do nothing yet: they need
new server code (none are left; Death Mark works without its Attack Power and crit scaling).

## New abilities

`data/rogue-abilities.json` (merged in through `include` in `rogue.json`) holds
spells that are not talents: Shank (ids 60029 and 60030, learned from the Rogue
trainer at levels 24 and 44), the small spell that gives Shank's energy (60031,
60032), the trainer's learn spells (60033, 60034), and the spells that Boot
Knife (60035) and Venom (60036) trigger. Its `sql` list adds the proc, spell
chain and trainer rows. Shank uses family bit `0x20000000` and its energy spell
`0x100000000`, so the Flash of Steel talent can change each one on its own.
Characters that already exist can learn Shank with `.learn 60029` (and 60030).

Mutilate (talent spell 60008, family bit 34 = `0x400000000`) is a castable talent spell. Its main-hand strike triggers
the off-hand strike 60042. Both rows are `100%` weapon damage plus 44 (effect 17), effect 2 is a damage slot the
`spell_rogue_mutilate` script fills with the Poisoned bonus, and the script also awards 2 Combo Points and requires two
daggers. Lethality, Puncturing Wounds, Opportunity, Cold Blood and the Remorseless Attacks buffs include bit 34.
