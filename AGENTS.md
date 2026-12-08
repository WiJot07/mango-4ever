# AGENTS.md

mango-4ever is Will's private VMaNGOS (Classic 1.12.1) sandbox for testing
talents and class builds. It is a fork of
[vmangos-deploy](https://github.com/mserajnik/vmangos-deploy), a Docker setup
that runs prebuilt VMaNGOS images.

## Agent rules

- Read [README.md](README.md) and every file in [docs/](docs/usage.md) before
  changing how the server is set up or run.
- `compose.yaml`, `config/` and `storage/` are gitignored: they hold each
  machine's settings, passwords and data. Never commit passwords.
- Sandbox changes to the world database go in `.sql` files under
  `storage/database/custom-sql/`, as [docs/usage.md](docs/usage.md) describes.
- Change upstream files only when the task needs it, so pulling vmangos-deploy
  updates stays easy.

## Read also

- Any task in this fork (session start, handoff, PRs, ledger) →
  [docs/agents/AGENTS.md](docs/agents/AGENTS.md)
