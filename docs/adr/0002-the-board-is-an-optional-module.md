# ADR 0002: The kit's project board is an optional module, off by default

- **Status:** Proposed
- **Date:** 2026-12-20

## Context

ADR 0001 names an automation-driven Project board among the places that hold live status. But
nothing in the process reads the board: `tracker.graphql`, `/planner` and `/progress` read
milestones, issues, sub-issues, blocked-by links and pull requests directly. The board costs a
port real setup (a `project` scope for `gh`, a project, five workflows turned on by hand in the
browser, two views) and its text sits in every port's `AGENTS.md` and `WORKFLOW.md`, whether or
not anyone looks at it.

## Decision

We ship the board as an optional module, `board`, marked inline like `ui`, and leave it out of
`kit.modules` unless the maintainer asks for it during the install. Without it, the reports and
open pull requests show what is in progress.

## Consequences

- A port is smaller and needs no browser steps for tracking.
- Core text must read without a board; board text is marked `<!-- board -->` or between
  `<!-- board:begin -->` and `<!-- board:end -->`, and `tools/check-kit.sh` checks these markers
  as it does `ui`'s.
- A port that has a board must add `board` to `kit.modules` on its next update to keep the text.
- This repository's own port is still on 0.3.0, with board text; its update decides whether it
  keeps the board.

## Alternatives

- **Keep the board in core**: every port pays for something the process does not use.
- **Drop the board entirely**: some maintainers want the at-a-glance view, and its setup is
  already written.
- **A PORT note instead of a module**: a note cannot be checked, and updates would have no rule
  for board hunks.
