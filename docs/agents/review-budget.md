# Review budget - how much may wait on Will

One job: keep the review queue small enough that Will can actually read what agents produce.

The budget covers the whole project, not each session or thread.

## The budget

- **1 open PR** awaiting Will's review at a time, across all sessions.
- A draft PR counts once it is marked ready for review.
- A PR that is waiting on CI or on a fix from the agent still counts until it merges or closes.

## Before opening a PR

1. List open PRs: `gh api 'repos/WiJot07/mango-4ever/pulls?state=open'`.
2. If the budget is full, do not open another. Keep the work on its branch, note it under Blocked in the handoff issue,
   and stop.

## Changing the budget

Only Will changes the number. Edit it here, in one place; nothing else restates it.
