---
status: active
pr: pending
merged: {YYYY-MM-DD}
---
# Smooth regeneration (core patch)

## What

`docker/patches/forever-smooth-regen.patch` (Player.cpp, Player.h, UnitDefines.h): players regenerate health, mana,
energy and rage (decay) every 100 ms (`REGEN_TIME_PLAYER_SMOOTH`) instead of every 2 s. The amounts stay the 2 s
amounts, scaled by the time since the last step, so per-second totals are unchanged (energy 10/s, Adrenaline Rush still
doubles it). Fractions are carried per power (`m_carryPowerRegen`), like health already was. Creatures, pets and periodic
energize auras are untouched.

## Why

In Forever, regeneration is continuous rather than in 2 s chunks (Will's observation of the live client; no written
Forever reference found).

## Open

- The 1.12.1 client does not interpolate bars, so the smoothness is the server's 100 ms map update (about +1 energy per step).
- Rage decay is smoothed too; the five-second mana rule is now checked every 100 ms, so mana resumes slightly sooner.
- Addons that draw a 2 s energy tick bar will be wrong (cosmetic).

## Upstream merge risk

medium: edits `Regenerate`, `RegenerateHealth`, `RegenerateAll` in VMaNGOS `Player.cpp`; if the patch stops applying after
an update, the image build stops and names it.
