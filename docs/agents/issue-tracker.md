# Issue tracker

Where the engineering skills (`to-tickets`, `to-spec`, `triage`, `wayfinder`) read and write work for this repo: GitHub Issues in [PatyCu/kiwi-tracker-swift](https://github.com/PatyCu/kiwi-tracker-swift/issues), through the `gh` CLI. No Linear. The [Kiwi Tracker App](https://github.com/users/PatyCu/projects/3) project is the developer's board over these issues and adds new ones itself; never edit it, since milestones, issues and blocking stay the source of truth.

## How the work is organised

- **Roadmap**: the repo's [milestones](https://github.com/PatyCu/kiwi-tracker-swift/milestones), one per release tier, worked in the order they were created: MVP: Parity first, then the post-parity tiers. In MVP: Parity, each area (Pets, Pet events, Health status & Today, Calendar) ends with a check issue blocked by every other issue in the area, and the next area's first features are blocked by that check.
- **Feature**: one issue in its milestone, opened as soon as the work is decided, ahead of starting it, and blocked by the features it builds on. Its body is the spec once `/to-spec` writes it.
- **Spec**: the feature issue's body. Its `## Requirements` section lists the [requirement](../requirements/) IDs it satisfies and never restates them. Its Implementation Decisions name only the fields, columns and cases the feature uses now.
- **Ticket**: one sub-issue of the feature per piece of work, in delivery order. A feature that is one piece of work has none; its issue is its only ticket.
- **Bug**: an issue labelled `bug`, saying what goes wrong and where it was found. Before it's fixed, a comment answers "why didn't the tests catch it?". Open bugs come before the next ticket.
- **After parity**: an improvement that would change the reference app's behaviour is an issue labelled `after-parity`, left until the MVP: Parity milestone is closed.
- **State**: a triage label from [`triage-labels.md`](triage-labels.md) until work starts, then assigned to the developer (`--add-assignee @me`) while in progress. Decided work starts at `ready-for-agent` or `ready-for-human`.
- **Done**: closed by the commit that finishes it: its one-line message ends with `(closes #n)`, and pushing to `main` closes the issue. A feature closes with its last ticket. A milestone is closed (`gh api -X PATCH repos/PatyCu/kiwi-tracker-swift/milestones/<n> -f state=closed`) once its last issue is.

## Order

The next feature is the lowest-numbered open feature issue with no open blocker, in the earliest open milestone. Open bugs come first, then the next unblocked ticket of a started feature (one with a closed ticket). `scripts/next-issue` prints it with every unblocked issue, and `--all` adds the blocked ones with their open blockers.

## Commands

Check the target once per session with `gh repo view --json nameWithOwner`: it must be `PatyCu/kiwi-tracker-swift`.

- **Create**: `gh issue create --title "..." --body-file <file> --label <label> --milestone "<name>"`; add `--parent <n>` for a ticket and `--blocked-by <n>,<n>` when it waits on others.
- **Read**: `gh issue view <n> --json number,title,body,labels,assignees,state,comments`. `--comments` alone prints no body.
- **List**: `gh issue list --state open --json number,title,labels,assignees`, with `--label` to filter.
- **Sub-issues**: `gh issue edit <parent> --add-sub-issue <child>`.
- **Blocking**: GitHub's issue dependencies (`gh issue edit <n> --add-blocked-by <blocker>`). A ticket is unblocked when every blocker is closed: `gh api repos/PatyCu/kiwi-tracker-swift/issues/<n> --jq .issue_dependencies_summary.blocked_by` is 0.
- **Comment**: `gh issue comment <n> --body "..."`.
- **Labels**: `gh issue edit <n> --add-label "..."` / `--remove-label "..."`.
- **Close without a commit** (a `wontfix`, a duplicate): comment why, then `gh issue close <n>`.

### When a skill says "publish to the issue tracker"

Create an issue: a feature in its milestone (only for decided work), a ticket as a sub-issue of its feature, or a bug.

### When a skill says "fetch the relevant ticket"

Read the issue the developer names, as in **Read**.

## Pull requests as a triage surface

**PRs as a request surface: no.** _(`/triage` reads this flag.)_

## Wayfinding

Used by `/wayfinder`. The **map** is an issue labelled `wayfinder:map`, holding Notes / Decisions-so-far / Fog; each **child** is a sub-issue of it, labelled `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Create those labels the first time they're needed.

- **Blocking**: as in **Blocking** above.
- **Frontier**: the map's open sub-issues with no open blocker and no assignee; first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: comment the answer, close the issue as **Close** says, then add a gist and link to the map's Decisions-so-far. If the answer changes anything the map's Notes or an open ticket's Question states, rewrite that text in the same step.
- **Close**: a ticket that changes repo files closes through its wrap-up commit (`(closes #n)`); any other closes on resolution.
