# Issue tracker: Taskwarrior

Issues and specs for this repo live as Taskwarrior tasks. Use the `task` CLI for all operations.

**Project:** `<project>`

## Rules

Every task has a ticket, including small fixes. The checks are in `<gate>`.

| Rule | Enforced by |
| --- | --- |
| Check the open tickets before starting a task: `<gate> list` | A session start hook prints them. Matching the task to an existing ticket is your judgment. |
| Start the matching ticket, or create one and start it, before working | A hook refuses edits while no ticket is started. The `commit-msg` git hook requires a `Ticket: <uuid>` trailer. |
| Close the ticket when its work is finished | A hook at the end of the turn asks when a committed ticket is still started. |
| Close it with its result attached: `<gate> finish <uuid> "<outcome>" <file>...` | A hook refuses `task <uuid> done`. `finish` refuses a ticket whose commits change `<sources>` when no file is attached. Whether the file shows the result is your judgment. |
| A spec depends on every ticket of its feature: `modify depends:<ticket>` on the spec | `<gate> list` warns about an open spec that misses one. |

## Conventions

- **Feature**: every feature is a subproject, `<project>.<feature-slug>`. The slug contains no dots. The shared subproject links a spec to its tickets.
- **Spec and tickets**: tag the spec `+spec` and each ticket `+ticket`. The title is the task description. The body is an annotation that starts with a `##` heading. Other annotations are comments.
- **Reference**: always use the UUID, or its first 8 characters. Numeric IDs change when tasks are completed.
- **Non-interactive use**: pass `rc.confirmation=off` to every command that writes.

## Operations

- **Create**: `task rc.confirmation=off rc.verbose=new-uuid add project:<project>.<slug> +ticket +ready-for-agent -- "<title>"`. It prints the new UUID. Then add the body from a file: `task rc.confirmation=off <uuid> annotate -- "$(cat <body-file>)"`.
- **Read**: `task <uuid> export`. It returns JSON with the description, annotations, tags, status, and `depends`.
- **List open work in the repo**: `<gate> list`, or `task '(project.is:<project> or project:<project>.)' status:pending export` for JSON. A bare `project:<project>` also matches other projects that start with the same name.
- **List one feature**: `task project.is:<project>.<slug> export`. Add `+spec` or `+ticket` to narrow it.
- **Parent**: the `+spec` task in the same subproject. Also name its title and UUID in the ticket's `## Parent` section.
- **Blocking**: use native dependencies. Add `depends:<uuid>,<uuid>` when creating, or `task rc.confirmation=off <uuid> modify depends:<blocker-uuid>`. Remove one with `depends:-<blocker-uuid>`. A ticket is unblocked when every blocker is completed. Mirror each edge in the ticket's `## Blocked by` section.
- **Spec**: the `+spec` depends on every `+ticket` of its subproject, so it unblocks once they are all completed. Add each new ticket: `task rc.confirmation=off <spec-uuid> modify depends:<ticket-uuid>`. `<gate> list` warns about an open spec that misses one.
- **Frontier**: `task project.is:<project>.<slug> +ticket +PENDING +UNBLOCKED -ACTIVE export`.
- **Claim**: `task rc.confirmation=off <uuid> start`, before any work.
- **Commit**: add the trailer `Ticket: <uuid>`, naming the started ticket, beside any `Co-Authored-By` line.
- **Comment**: `task rc.confirmation=off <uuid> annotate -- "<text>"`.
- **Attach a result**: `<gate> attach <uuid> "<note>" <file>...`. It copies the files to `attachments/<uuid>/` in Taskwarrior's data directory, so they outlive the worktree, and links them in a comment. Attach what shows the result: a screenshot of the running app for a visible change, otherwise the test or command output.
- **Replace the body**: `task rc.confirmation=off <uuid> denotate "<first line of the body>"`, then annotate with the new body.
- **Labels**: labels are tags. `task rc.confirmation=off <uuid> modify +<label> -<label>`.
- **Close**: as soon as the work is committed, `<gate> finish <uuid> "<outcome>" <file>...`. It attaches the result and completes the ticket. The files are required when the ticket's commits change `<sources>`. If only a human check is left, **attach** the result, `stop` the ticket and swap `+ready-for-human -ready-for-agent` instead. Close the spec the same way, once all its tickets are completed.

## Triage labels

Tags use the canonical role names: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. For `wontfix`, add the tag, then close the task with the reason as its outcome.

## When a skill says "publish to the issue tracker"

Create a task with its body, as in **Create**. Set dependencies in this order, because `depends:` needs the blocker's UUID:

1. Create the spec first, without `depends:`.
2. Create the tickets blockers first, adding `depends:` to the UUIDs of their blocking tickets.
3. Once every ticket exists, `modify depends:` on the spec to list all its tickets' UUIDs.

**Guide the user through the dependencies.** Before publishing, show the proposed edges as a list (`spec -> all tickets`, `ticket B -> ticket A`) and ask whether any ticket-to-ticket edge is missing or unnecessary. Ask about ticket order a ticket needs, such as one that uses an interface another introduces, and about tickets that can run in parallel. After publishing, run the **Frontier** query and show which tickets can start now.

## When a skill says "fetch the relevant ticket"

Read the task by its UUID, as in **Read**.

## Wayfinding operations

Used by `/wayfinder`.

- **Map**: a task tagged `+wayfinder:map` in the subproject `<project>.<effort-slug>`, with the map as its body.
- **Child ticket**: a task in the same subproject, tagged `+ticket` and `+wayfinder:<type>`.
- **Blocking, frontier, claim**: as in **Operations**.
- **Resolve**: **close** the ticket with the answer as its outcome, then replace the map's body with one that adds the pointer to Decisions so far.
