---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/9
merged: {YYYY-MM-DD}
---
# Sap no longer breaks Stealth

## What

Sap (ranks 6770, 2070, 11297) gets `attributesEx |= 0x20` (`SPELL_ATTR_EX_NOT_BREAK_STEALTH`) in
`tools/talents/data/rogue-abilities.json`. Data only: no C++ and no client change.

## Source

Forever baseline: "Sap: Using this ability no longer breaks Stealth."
([Warcraft Tavern, Rogue and Warlock deep dive](https://www.warcrafttavern.com/forever/news/poison-pets-rogue-warlock-deep-dive-for-wow-forever/)).
Secondary source; Will also saw it on the live Forever client. Flag value checked in the core source (SpellDefines.h:875). Will confirmed it works in game.

## Open

Sap may still put the Rogue in combat with the target; test that Stealth survives a Sap.
