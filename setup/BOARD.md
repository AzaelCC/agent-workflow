# The project board

Only for a port with the `board` module, which is off by default: the planning reports read the
tracker itself, so a project needs a board only if the maintainer wants one to look at.

The board is moved by GitHub's built-in project workflows only; nobody drags cards. Creating the
project and linking it can be scripted; turning the workflows on cannot (GitHub has no API for it),
so the maintainer does that part in the browser.

## Create and link it

```shell
gh auth refresh -s project                                    # once: gh needs the project scope
gh project create --owner <owner> --title "<Project>"         # prints the project's URL and number
gh project link <number> --owner <owner> --repo <owner>/<repo>
```

Put the project's URL in `docs/WORKFLOW.md` (`{{BOARD_URL}}`, under "The board").

## Turn on the workflows (browser, maintainer)

In the project, open **⋯ → Workflows** and enable:

| Workflow | Setting |
|---|---|
| Auto-add to project | Repository `<owner>/<repo>`, filter `is:issue,pr is:open` |
| Item added to project | Status: **Todo** |
| Pull request linked to issue | Status: **In Progress** |
| Item closed | Status: **Done** |
| Pull request merged | Status: **Done** |

Auto-add only picks up items opened or updated after it is enabled. To bring in open issues that
already exist: `gh issue list --state open --limit 500 --json url -q '.[].url' | xargs -n1 gh project item-add <number> --owner <owner> --url`.

## Views

- **Now:** a board, filtered to the current milestone (`milestone:"Phase N: <name>"`), columns by
  Status.
- **Roadmap:** a table grouped by Milestone, with the Sub-issues progress field shown, so each
  feature issue shows how many of its tasks are done.
