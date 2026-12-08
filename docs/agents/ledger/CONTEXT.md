# Ledger - every change the fork makes against upstream

One job: record each change mango-4ever carries on top of vmangos-deploy, so an upstream merge knows what to protect.

A shelf of records, one file per merged PR that changes the fork. This folder's own setup is not recorded.

## Inputs

- Working (this change): the merged PR and its diff
- Reference (every entry): `_templates/ledger-entry.md`

## Process

1. Copy [the template](../_templates/ledger-entry.md) to `ledger/YYYY-MM-DD-short-slug.md`.
2. Fill every field. "Upstream merge risk" names the upstream files touched; `low` when only new files were added.
3. Set `status: active`. When a later change removes or replaces it, set `status: superseded` and link the new entry.

## Outputs

- `ledger/YYYY-MM-DD-short-slug.md`

## Check

`python3 -I docs/agents/_tools/links.py docs/agents` passes, and the entry's PR link opens a merged PR.
