---
name: setup-taskwarrior
description: Configure this repo to manage specs and tickets in Taskwarrior, with hooks that enforce the ticket lifecycle, so to-issues and the engineering skills publish there.
disable-model-invocation: true
---

# Setup Taskwarrior

Record Taskwarrior as this repo's issue tracker and install the gate that enforces its ticket lifecycle. Use this in place of `/setup-matt-pocock-skills`: it writes the same `docs/agents/issue-tracker.md` that the engineering skills read.

## 1. Check the environment

- Run `task --version </dev/null` and `jq --version`. If either is missing, stop and tell the user how to install it (`brew install task jq` on macOS). If `~/.taskrc` is missing, ask the user to run `task` once and accept creating it.
- Read `docs/agents/issue-tracker.md`, `scripts/ticket-gate.sh`, `.claude/settings.json`, and the `## Agent skills` and `## Rules` sections of `CLAUDE.md` or `AGENTS.md`, if they exist.
- Find the current git hooks: `git config --show-origin core.hooksPath`, and any file in `$(git rev-parse --git-common-dir)/hooks` that does not end in `.sample`.

**Done when:** `task` runs without prompting, and you know which tracker, gate, and hooks are already configured.

## 2. Choose the project name and source paths

**Project name**: default to the main checkout's directory name, which stays the same across worktrees:

```bash
basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
```

Taskwarrior's database is shared by every repo on the machine. Check `task _projects` for the name. If it is already used, ask the user whether those tasks belong to this repo or a different name is needed.

**Source paths**: the top-level directories that hold the product, such as `src`. A ticket whose commits change them closes only with a file attached that shows the result.

**Done when:** one project name identifies this repo, and every source path exists.

## 3. Confirm

Show the user the project name, the source paths, and the files you will write or change. Say what will be refused from now on:

- Claude Code edits in the repo while no ticket of the project is started
- `task <uuid> done` from Claude Code, in favour of `scripts/ticket-gate.sh finish`
- commits by anyone, in any tool, without a `Ticket: <uuid>` trailer naming a started ticket. Everyone who commits needs `task`, `jq`, and that ticket in their own database.

If another tracker is configured, say that this replaces it and that its issues are not migrated. If git hooks exist, say how the commit check joins them (step 4).

**Done when:** the user has approved.

## 4. Write

Write `.claude/settings.json` last: its hooks can take effect at once and refuse the remaining edits.

1. `docs/agents/issue-tracker.md` from [issue-tracker-taskwarrior.md](./issue-tracker-taskwarrior.md). Replace every `<project>`, and `<sources>` with the source paths. Keep the other placeholders.
2. `scripts/ticket-gate.sh` from [ticket-gate.sh](./ticket-gate.sh), executable. Replace `<project>`, and `<sources>` with the source paths separated by spaces, each quoted if it needs it.
3. The commit check, `scripts/ticket-gate.sh commit-msg "$1"`:
   - With no git hooks: write an executable `.githooks/commit-msg` containing `#!/bin/bash` and `exec scripts/ticket-gate.sh commit-msg "$1"`. `ticket-gate.sh list` points `core.hooksPath` at `.githooks` when it is unset.
   - With `core.hooksPath` set by the repo: add the command to the `commit-msg` hook there.
   - With hooks only in the git directory, or `core.hooksPath` set globally: setting `core.hooksPath` for the repo would disable those hooks. Ask the user whether to move them into `.githooks` or skip the commit check.
4. `CLAUDE.md` if it exists, otherwise `AGENTS.md`. If neither exists, ask which one to create. Add this, or update the matching parts and leave the rest alone:

```markdown
## Agent skills

### Issue tracker

Specs and tickets live in Taskwarrior under the project `<project>`. Triage labels are tags. See `docs/agents/issue-tracker.md`.

## Rules

Every task has a ticket, including small fixes. The checks are in `scripts/ticket-gate.sh`.

| Rule | Enforced by |
| --- | --- |
| Check the open tickets before starting a task: `scripts/ticket-gate.sh list` | `SessionStart` hook prints them. Matching the task to an existing ticket is your judgment. |
| Start the matching ticket, or create one and start it, before working | `PreToolUse` hook refuses edits while no ticket is started. The `commit-msg` git hook requires a `Ticket: <uuid>` trailer. |
| Close the ticket when its work is finished | `Stop` hook asks when a committed ticket is still started. |
| Close it with its result attached: `scripts/ticket-gate.sh finish <uuid> "<outcome>" <file>...` | `PreToolUse` hook refuses `task <uuid> done`. `finish` refuses a ticket whose commits change `<sources>` when no file is attached. Whether the file shows the result is your judgment. |
| A spec depends on every ticket of its feature: `modify depends:<ticket>` on the spec | `scripts/ticket-gate.sh list` warns about an open spec that misses one. |
```

   If the commit check was skipped, leave its sentence out of the table.
5. `.claude/settings.json`: merge in the hooks from [claude-settings.json](./claude-settings.json). Keep every existing setting and hook, and add no hook twice.

**Done when:** the written files have no `<project>` or `<sources>` left, and the instruction file has exactly one `### Issue tracker` section.

## 5. Verify

- `scripts/ticket-gate.sh list` prints the open tickets without an error.
- `git config core.hooksPath` names the directory that holds the commit check, unless it was skipped.
- `jq . .claude/settings.json` succeeds.

**Done when:** all three hold.

## 6. Report

Tell the user the project name, the files written, and that `scripts/ticket-gate.sh list` lists the repo's open tickets. The Claude Code hooks are sure to be active from the next session. Committing the setup itself already needs a started ticket: offer to create one.
