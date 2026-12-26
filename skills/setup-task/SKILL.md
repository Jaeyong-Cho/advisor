---
name: setup-task
description: Configure this repo to manage specs and tickets in Taskwarrior, so to-issues and the engineering skills publish there.
disable-model-invocation: true
---

# Setup Task

Record Taskwarrior as this repo's issue tracker. Use this in place of `/setup-matt-pocock-skills`: it writes the same `docs/agents/issue-tracker.md` that the engineering skills read.

## 1. Check the environment

- Run `task --version </dev/null`. If `task` is missing, stop and tell the user how to install it (`brew install task` on macOS). If `~/.taskrc` is missing, ask the user to run `task` once and accept creating it.
- Read `docs/agents/issue-tracker.md` and the `## Agent skills` section of `CLAUDE.md` or `AGENTS.md`, if they exist.

**Done when:** `task` runs without prompting, and you know whether a tracker is already configured.

## 2. Choose the project name

Default to the main checkout's directory name, which stays the same across worktrees:

```bash
basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
```

Taskwarrior's database is shared by every repo on the machine. Check `task _projects` for the name. If it is already used, ask the user whether those tasks belong to this repo or a different name is needed.

**Done when:** one project name identifies this repo.

## 3. Confirm

Show the user the project name and the files you will write. If another tracker is already configured, say that this replaces it and that its existing issues are not migrated.

**Done when:** the user has approved.

## 4. Write

1. Write `docs/agents/issue-tracker.md` from [issue-tracker-taskwarrior.md](./issue-tracker-taskwarrior.md), replacing every `<project>` with the project name. Keep the other placeholders.
2. Edit `CLAUDE.md` if it exists, otherwise `AGENTS.md`. If neither exists, ask which one to create. Add this block, or update the `### Issue tracker` part of an existing `## Agent skills` section and leave the rest alone:

```markdown
## Agent skills

### Issue tracker

Specs and tickets live in Taskwarrior under the project `<project>`. Triage labels are tags. See `docs/agents/issue-tracker.md`.
```

**Done when:** the tracker doc has no `<project>` left, and the instruction file has exactly one `### Issue tracker` section.

## 5. Report

Tell the user the project name, the files written, and that `task project:<project>` lists the repo's tasks.
