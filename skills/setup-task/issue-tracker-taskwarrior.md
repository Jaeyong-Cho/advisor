# Issue tracker: Taskwarrior

Issues and specs for this repo live as Taskwarrior tasks. Use the `task` CLI for all operations.

**Project:** `<project>`

## Conventions

- **Feature**: every feature is a subproject, `<project>.<feature-slug>`. The slug contains no dots. The shared subproject links a spec to its tickets.
- **Spec and tickets**: tag the spec `+spec` and each ticket `+ticket`. The title is the task description. The body is an annotation that starts with a `##` heading. Other annotations are comments.
- **Reference**: always use the UUID, or its first 8 characters. Numeric IDs change when tasks are completed.
- **Non-interactive use**: pass `rc.confirmation=off` to every command that writes.

## Operations

- **Create**: `task rc.confirmation=off rc.verbose=new-uuid add project:<project>.<slug> +ticket +ready-for-agent -- "<title>"`. It prints the new UUID. Then add the body from a file: `task rc.confirmation=off <uuid> annotate -- "$(cat <body-file>)"`.
- **Read**: `task <uuid> export`. It returns JSON with the description, annotations, tags, status, and `depends`.
- **List open work in the repo**: `task '(project.is:<project> or project:<project>.)' status:pending export`. A bare `project:<project>` also matches other projects that start with the same name.
- **List one feature**: `task project.is:<project>.<slug> export`. Add `+spec` or `+ticket` to narrow it.
- **Parent**: the `+spec` task in the same subproject. Also name its title and UUID in the ticket's `## Parent` section.
- **Dependencies**: use native `depends:` for both kinds of edge. Add them when creating, or `task rc.confirmation=off <uuid> modify depends:<uuid>,<uuid>`. Remove one with `depends:-<uuid>`. A task is unblocked when every dependency is completed.
  - **Spec depends on its tickets**: the spec lists every ticket of its feature in `depends:`, so the spec stays blocked until all of them are done.
  - **Ticket depends on ticket**: a ticket lists in `depends:` every ticket that must land first. Mirror each edge in its `## Blocked by` section.
- **Frontier**: `task project.is:<project>.<slug> +ticket +PENDING +UNBLOCKED -ACTIVE export`.
- **Claim**: `task rc.confirmation=off <uuid> start`, before any work.
- **Comment**: `task rc.confirmation=off <uuid> annotate -- "<text>"`.
- **Replace the body**: `task rc.confirmation=off <uuid> denotate "<first line of the body>"`, then annotate with the new body.
- **Labels**: labels are tags. `task rc.confirmation=off <uuid> modify +<label> -<label>`.
- **Close**: comment with the outcome, then `task rc.confirmation=off <uuid> done`. Close the spec once all its tickets are completed.

## Triage labels

Tags use the canonical role names: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. For `wontfix`, add the tag, then close the task.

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
- **Resolve**: comment with the answer, complete the ticket, then replace the map's body with one that adds the pointer to Decisions so far.
