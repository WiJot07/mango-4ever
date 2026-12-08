---
status: active
pr: https://github.com/WiJot07/mango-4ever/pull/6
merged: {YYYY-MM-DD}
---
# Custom server image procedure

## What

Documents how to build the mangosd image from the pinned VMaNGOS commit with `docker/patches/`, and switch to it
(`docs/server-build.md`). Adds no code yet; later C++ talent patches go into `docker/patches/`.

## Why

Six Rogue talents and continuous regen need server C++ that the published image does not have.

## Files touched

- `docs/server-build.md` (new)

## Upstream merge risk

low: only a new file. Will's local `compose.yaml` (untracked) points mangosd at `vmangos-server:custom`.
