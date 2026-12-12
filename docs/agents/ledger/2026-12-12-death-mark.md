---
status: active
pr: pending
merged: {YYYY-MM-DD}
---
# Death Mark (aura script and spell data)

## What

- Talent spell 60028 is now the castable Death Mark: 25 Energy, 20 yd (range index 3), 10 s cooldown, finisher, Curse
  (dispel 2), 6 s mark. Effect 1 (aura 4) is the stored share, 12% per Combo Point; effect 2 is the cap, 165 for 1
  point plus 102 for each further point (165, 267, 369, 471, 573).
- `spell_rogue_death_mark` (in `spell_rogue_forever.cpp`, patch `docker/patches/forever-rogue-scripts.patch`) is an
  aura script: `OnCheckProc` / `OnProc` store a share of every hit and tick the Rogue deals to the marked target
  (Garrote and Rupture at 2x), and on expiry (not on dispel, cancel or death) `OnAfterApply` casts 60043 for the stored
  damage up to the cap. 60043 is a shadow damage spell that cannot crit, ignores resistances and fires no procs.
- Coup de Grace (7/13/20%) now raises both the storage rate and the damage dealt, as its text says; its status is "full".
- Puncturing Wounds and Coup de Grace bonus rows for Mutilate and Death Mark are switched on in the addon.
- `tools/talents/build.py` gets the `dispel` column (Spell.dbc slot 4).

## Source

Forever text from talentsforever.com (12-60% stored, 165-573 cap, 6 s, Garrote and Rupture 2x); 25 Energy, 20 yd, 10 s
cooldown and "Curse" from the [Wowhead Forever dev notes](https://www.wowhead.com/forever/news/wow-forever-official-development-notes-and-class-tuning-383704).

## Open

- The cap should also rise with Attack Power and Critical Strike chance; no source gives the formula, so it is not
  modelled (Will chose this on 2026-12-12). The tooltip says so.
- Blizzard's Dec 4 post says the cap was raised 50% on Dec 7. I do not know whether the 165-573 table includes that, so
  it is used as published. Will to confirm.
- Damage from triggered spells (poisons and the like) may not count: the core only fires the proc for damage that can trigger.
- The marking Rogue must stay on the map; if not, nothing is dealt.

## Upstream merge risk

low: one more script in the Forever scripts file; spell rows only.

## Notes from the build

- `CastCustomSpell` takes `optional<int32>` values (`bp, {}, {}`), not pointers; fixed in the patch.
- Spell 60028 was installed with `procFlags` 65536 (`PROC_FLAG_DEAL_HARMFUL_SPELL`). `PROC_FLAG_TAKEN_ANY_DAMAGE` is
  0x00100000; the value is never read because `OnCheckProc` decides first. Change it to 1048576 with the next edit of the row.
- `OnProc` runs once per aura effect, so the effect 1 filter in the script is needed.

## Test results (2026-12-12, combat log)

- Three marks burst for 473, 269 and 473 (the 4 and 2 point caps plus about 2); one mark was resisted. All were capped,
  so the storage rate, poison and Garrote/Rupture storage and Coup de Grace are still unverified.
- The burst spell 60043 kept Shadow Bolt's per-level bonus (+1.6); fixed by `effectRealPointsPerLevel1 = 0`
  (and `effectRealPointsPerLevel` is now a float column in `build.py`).
- Death Mark was resisted 2 times in 7 casts as a magic spell. Will chose the melee hit table (2026-12-12): `dmgClass` 2 and `preventionType` 2 on 60028 (client MPQ and SQL). It can now be dodged or parried instead; check in game.
- Second test (18:41): storage rate and Garrote doubling fit; poison storage still untested.
