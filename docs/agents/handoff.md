# Handoff - carry work between sessions

One job: make sure a session with no memory can pick up where the last one stopped.

The state lives in one open GitHub issue labelled `handoff` on WiJot07/mango-4ever. There is only ever one open; when it
gets long, close it with a link to its successor. Its body follows
[_templates/handoff-issue.md](_templates/handoff-issue.md).

## Inputs

- Working (this session): the open issue labelled `handoff`
  (`gh api 'repos/WiJot07/mango-4ever/issues?labels=handoff&state=open'`)
- Reference (every session): [review-budget.md](review-budget.md)
- Reference (every session): `ledger/CONTEXT.md`

## Start of a session

1. Read the repo's `CLAUDE.md` (it imports the root `AGENTS.md`), then [AGENTS.md](AGENTS.md) in this folder.
2. Read the handoff issue. If none is open, stop and say so.
3. Take the first item on its Next list that is not blocked. Check [review-budget.md](review-budget.md) before any
   step that opens a PR.

## End of a block

A block is a merged PR, a finished investigation, or the point where you stop for the day.

1. Edit the issue body: move finished items to Done (with the PR link), rewrite Now and Next, list anything Blocked
   with who it waits on.
2. If a PR that changed the fork merged, write its ledger entry first.
3. Add a short comment saying what changed, so the issue history shows each block.

## Check

Will reads the updated issue and can say, without opening anything else, what happens next.
