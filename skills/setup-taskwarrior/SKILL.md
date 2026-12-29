---
name: setup-taskwarrior
description: Configure one repo, or every repo on the machine, to manage specs and tickets in Taskwarrior, with hooks for Claude Code, Codex, Copilot, Kiro, or pi that enforce the ticket lifecycle, so to-issues and the engineering skills publish there.
disable-model-invocation: true
---

# Setup Taskwarrior

Record Taskwarrior as the issue tracker and install the gate that enforces its ticket lifecycle in the coding agents the user works with. Use this in place of `/setup-matt-pocock-skills`: it writes the same issue tracker document that the engineering skills read.

A project setup always wins: the global gate leaves every repo that has a `docs/agents/issue-tracker.md` alone, whichever tracker that names.

## 1. Choose the scope and the agents

Ask the user these questions together, and wait for the answers:

- **Scope**: **project** (recommended, the default) sets up this repo and is committed with it. **Global** sets up this user's agents for every git repo that has no project setup.
- **Agents**: which of Claude Code, Codex, Copilot CLI, Kiro, and pi to configure. Recommend the agent you are running in. Mention the others that are installed (`command -v claude codex copilot kiro-cli pi`) or already configured in the repo.
- **Commit check**: whether to also install a `commit-msg` git hook that refuses commits, by anyone in any tool, without a `Ticket: <uuid>` trailer naming a started ticket. **No** is the default. Without it the agents' hooks still work, but the trailer is only an instruction. The question about closing a committed ticket, and the file that `finish` requires, miss commits that lack it.
- **Planning attributes**: whether agents should set `scheduled`, `due`, and `priority` on the tasks they create, by their own judgment, whenever the user does not give them. **Yes** is the default. Without it, agents set only the ones the user gives.

Outside a git repo, only global is possible.

**Done when:** the user has chosen one scope, at least one agent, whether to install the commit check, and whether agents set the planning attributes.

The scope decides these values, used in every step below:

| | Project | Global |
| --- | --- | --- |
| Tracker document `<tracker>` | `docs/agents/issue-tracker.md` | `~/.config/ticket-gate/issue-tracker.md` |
| Gate `<gate>` | `scripts/ticket-gate.sh` | `~/.config/ticket-gate/ticket-gate.sh` |
| Gate in hook files `<hook-gate>` | `"${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel)}"/scripts/ticket-gate.sh` | `~/.config/ticket-gate/ticket-gate.sh` |

The agents decide the hook and instruction files:

| Agent | Hook template | Project hooks | Global hooks | Global instructions |
| --- | --- | --- | --- | --- |
| Claude Code | [hooks.json](./hooks.json) | `.claude/settings.json` | `~/.claude/settings.json` | `~/.claude/rules/taskwarrior.md` |
| Codex | [hooks.json](./hooks.json) | `.codex/hooks.json` | `~/.codex/hooks.json` | `~/.codex/AGENTS.md` |
| Copilot CLI | [hooks-copilot.json](./hooks-copilot.json) | `.github/hooks/ticket-gate.json` | `~/.copilot/hooks/ticket-gate.json` | `~/.copilot/copilot-instructions.md` |
| Kiro | [hooks-kiro.json](./hooks-kiro.json) | `.kiro/hooks/ticket-gate.json` | `~/.kiro/hooks/ticket-gate.json` | `~/.kiro/steering/taskwarrior.md` |
| pi | [pi-extension.ts](./pi-extension.ts) | `.pi/extensions/ticket-gate.ts` | `~/.pi/agent/extensions/ticket-gate.ts` | `~/.pi/agent/AGENTS.md` |

Use `$CLAUDE_CONFIG_DIR`, `$CODEX_HOME`, or `$COPILOT_HOME` in place of the agent's home directory when it is set.

For an agent that is not in the table, look up its hook documentation. If it can run a command before a tool call and block the call, write hooks that call the gate's `list`, `edit`, `bash`, and `stop`. Otherwise give it the instructions only, and say that nothing enforces them there.

## 2. Check the environment

- Run `task --version </dev/null` and `jq --version`. If either is missing, stop and tell the user how to install it (`brew install task jq` on macOS). If `~/.taskrc` is missing, ask the user to run `task` once and accept creating it.
- Read the files from step 1 that already exist, for the chosen scope and agents. For project, also read `AGENTS.md` and `CLAUDE.md`.
- For Kiro, check the version: these hooks need CLI 3 or IDE 1.0. With an older one, give it the instructions only.
- Project, with the commit check: find the current git hooks: `git config --show-origin core.hooksPath`, and any file in `$(git rev-parse --git-common-dir)/hooks` that does not end in `.sample`.
- Global, with the commit check: run `git --version`. It needs Git 2.54, which can run hooks from its configuration beside a repo's own.

**Done when:** `task` runs without prompting, and you know which tracker, gate, and hooks are already configured.

## 3. Choose the project name and source paths

**Project scope**

- **Project name**: default to the main checkout's directory name, which stays the same across worktrees:

  ```bash
  basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
  ```

  Taskwarrior's database is shared by every repo on the machine. Check `task _projects` for the name. If it is already used, ask the user whether those tasks belong to this repo or a different name is needed.
- **Source paths**: the top-level directories that hold the product, such as `src`. A ticket whose commits change them closes only with a file attached that shows the result.

**Global scope**: there is nothing to choose. The gate names each repo's project after its main checkout's directory, and a ticket with any commit closes only with a file attached. Two settings change this for one repo:

- `git config ticket-gate.project <name>`, when two repos have the same directory name
- `git config ticket-gate.enabled false`, for a repo that should have no gate, such as a clone of someone else's project

**Done when:** for project, one project name identifies this repo, and every source path exists.

## 4. Confirm

Show the user the scope, the agents, whether agents set the planning attributes, the project name and source paths if chosen, and the files you will write or change. Say what will be refused from now on, in this repo or in every covered repo:

- file edits by the chosen agents while no ticket of the project is started
- `task <uuid> done` from those agents, in favour of `<gate> finish`
- with the commit check: commits by anyone, in any tool, without a `Ticket: <uuid>` trailer naming a started ticket. For project, everyone who commits needs `task`, `jq`, and that ticket in their own database. For global, this applies to the user's own commits in every covered repo.

If another tracker is configured in the chosen scope, say that this replaces it and that its issues are not migrated. If the commit check is chosen and git hooks exist, say how it joins them (step 5).

**Done when:** the user has approved.

## 5. Write

Replace the placeholders of step 1 in every file. Write the agents' hook files last: they can take effect at once and refuse the remaining edits.

1. `<tracker>` from [issue-tracker-taskwarrior.md](./issue-tracker-taskwarrior.md). Keep the placeholders not named here.
   - Project: replace every `<project>`, and `<sources>` with the source paths.
   - If the commit check of item 3 is not chosen or is skipped, leave its sentence out of the rules table.
   - Unless the user declined the planning attributes, add this after the **Create** item of `## Operations`. If declined, leave it out, and remove it from an existing document.

     ```markdown
     - **Planning attributes**: when creating a task, also set `scheduled:<YYYY-MM-DDTHH:MM> due:<YYYY-MM-DDTHH:MM> priority:<H|M|L>` before the `--`. Use the values the user gives, and always fill in the rest by your own judgment, without asking. First check how long similar completed tasks took: list the project's with `task '(project.is:<project> or project:<project>.)' status:completed export`, pick the most similar recent ones, and add up the `Start deleted (duration: ...)` lines in each one's `task <uuid> info`. Do not measure from `entry` to `end`, which includes waiting. If they had a `due`, also check whether they met it. If the project has no similar task, look at other projects', and if there is none, say that the estimate has no history behind it. Judge from these times, the request, the size of the work, its dependencies, and the other open tasks: `scheduled` is when work can start, not before its blockers are due; `due` is when it should be finished, not before `scheduled`, and for a spec not before its tickets; `priority` is its importance relative to the other open tasks. Tell the user the values you chose and why, naming the past tasks and times you relied on, so they can correct them.
     ```
   - Global: replace the `**Project:**` line with "**Project:** `<project>` below stands for the name that `<gate> list` prints first, run in the repo." and keep the other `<project>`s. Replace every `<sources>`, with its backticks, with "any file".
2. `<gate>` from [ticket-gate.sh](./ticket-gate.sh), executable.
   - Project: replace `<project>`, and `<sources>` with the source paths separated by spaces, each quoted if it needs it.
   - Global: replace `<project>` with nothing, which leaves `PROJECT=''`, and `<sources>` with `'*'`, quotes included.
3. Only if chosen: the commit check, `<gate> commit-msg <message-file>`.
   - Project, with no git hooks: write an executable `.githooks/commit-msg` containing `#!/bin/bash` and `exec scripts/ticket-gate.sh commit-msg "$@"`. `<gate> list` points `core.hooksPath` at `.githooks` when it is unset.
   - Project, with `core.hooksPath` set by the repo: add the command to the `commit-msg` hook there.
   - Project, with hooks only in the git directory, or `core.hooksPath` set globally: setting `core.hooksPath` for the repo would disable those hooks. Ask the user whether to move them into `.githooks` or skip the commit check.
   - Global, with Git 2.54 or later: run the commands below. With an older Git, skip the commit check. Never set `core.hooksPath` globally, because it disables the hooks of every repo.

     ```bash
     git config --global hook.ticket-gate.command '~/.config/ticket-gate/ticket-gate.sh commit-msg'
     git config --global hook.ticket-gate.event commit-msg
     ```
4. The pointer below, which is the same for both scopes. Skip a file that already has it. If the file has another `### Issue tracker` section, or a `## Rules` table about tickets from an earlier version of this skill, replace that. Leave the rest of the file alone.
   - Project: `AGENTS.md`, which every agent in the table reads. If `CLAUDE.md` exists, Claude Code is chosen, and `CLAUDE.md` neither imports nor links to `AGENTS.md`, write it to `CLAUDE.md` too. If only `CLAUDE.md` exists and Claude Code is the only agent, write it there instead.
   - Global: the global instructions file of each chosen agent.

```markdown
## Agent skills

### Issue tracker

Before starting a task, read the first of these that exists and follow it, including its rules:

1. `docs/agents/issue-tracker.md` in the repo
2. `~/.config/ticket-gate/issue-tracker.md`

If neither exists, ignore this section.
```

5. Each chosen agent's hook file from its template. In the JSON files, escape the quotes of `<hook-gate>`. Merge into an existing file: keep every existing setting and hook, and add no hook twice.

**Done when:** the written files have no `<gate>`, `<hook-gate>`, `<tracker>`, or `<sources>` left, no `<project>` except in the global tracker document, and each instruction file has exactly one `### Issue tracker` section.

## 6. Verify

- `<gate> list` prints the open tickets without an error. For global, run it in a git repo without a project setup, since it prints nothing elsewhere.
- If the commit check was installed: for project, `git config core.hooksPath` names the directory that holds it. For global, `git hook list commit-msg` includes `ticket-gate`.
- `jq .` succeeds on every JSON hook file written.

**Done when:** all three hold.

## 7. Report

Tell the user the scope, the agents, the files written, and that `<gate> list` lists a repo's open tickets. The hooks are sure to be active from the next session. Then add what applies:

- **Codex** skips new and changed hooks until the user reviews them with `/hooks`. Project hooks also need the project to be trusted.
- **Copilot and pi** load project hooks only in a trusted folder.
- **Copilot** also runs the hooks in a repo's `.claude/settings.json`. With both configured the checks run twice, which is harmless.
- **Kiro** cannot continue a finished turn, so the question about closing a ticket reaches the agent only as context.
- **Project, with the commit check**: committing the setup itself already needs a started ticket. Offer to create one.
- **Global**: how to rename or exclude a repo (step 3), and that running this skill for a project replaces the global setup in that repo.
