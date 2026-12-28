---
name: tw
description: Add, list, edit, delete, start, or close Taskwarrior tasks from a plain-language request. Invoke as /tw <request>.
disable-model-invocation: true
---

# Taskwarrior

Carry out the user's request on their Taskwarrior tasks. Manage the tasks only; doing the work they describe is a separate request.

## 1. Load the rules

Read the first of these that exists. Its conventions and commands apply to everything below:

1. `docs/agents/issue-tracker.md` in the repo
2. `~/.config/ticket-gate/issue-tracker.md`
3. [issue-tracker-taskwarrior.md](../setup-taskwarrior/issue-tracker-taskwarrior.md), without its `## Rules` and `<gate>` commands, which need `/setup-taskwarrior`. `<project>` is the main checkout's directory name: `basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"`.

If the first one names a tracker other than Taskwarrior, tell the user and ask whether to continue in Taskwarrior.

Stay within this repo's project unless the user names another. Outside a git repo, ask which project to use. Write titles, bodies, and comments in the language the document sets, otherwise in the language of the request.

## 2. Find the tasks

With no request, list the open tasks and stop.

For anything but a new task, resolve what the user said to UUIDs by searching the project's open tasks. If several match, show them and ask which one. Before adding a task, look for an open one that already covers it, and offer to edit that instead.

**Done when:** every task to change is identified by one UUID, or the task is confirmed new.

## 3. Carry it out

- **Add**: draft the title and body from the request and the conversation. Ask only for what you cannot infer and the task is unusable without. Start it only if the user asked.
- **Edit**: change only the fields the user named. To change part of a body, read it first and keep the rest.
- **Delete**: show each task's short UUID, title, and state, and any open task that depends on it, because deleting silently unblocks those. Wait for the user's approval, then run `task rc.confirmation=off rc.bulk=0 <uuid>... delete`. Without `rc.bulk=0`, three or more tasks prompt and nothing is deleted. Finished work is closed, not deleted; if the request sounds like that, ask.
- **Restore**: `task rc.confirmation=off <uuid> modify status:pending`. Use this in place of `task undo`, which reverts the latest change in a database that every repo and session shares.
- **List, start, stop, comment, close**: as the document says.

## 4. Report

Read the changed tasks back with `export`, and report each one's short UUID, title, project, and what changed. If a command failed or a hook refused it, say so and give the reason.

**Done when:** the exported state matches the request.
