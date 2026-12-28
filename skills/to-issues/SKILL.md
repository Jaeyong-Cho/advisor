---
name: to-issues
description: Draft a spec and its tickets from the agreed problem in the conversation, and publish them to the issue tracker after one confirmation.
disable-model-invocation: true
---

# To Issues

Turn the problem, requirements, expected results, and work units agreed in the conversation into a published spec and its tickets. Nothing reaches the tracker until the user confirms the full draft.

`to-spec` and `to-tickets` are user-invoked, so read their `SKILL.md` directly from the `mattpocock-skills` plugin or the skill directory. Follow their templates and rules, with the publishing deferred as described below.

The tracker is Taskwarrior unless the repo configures another one:

- If `docs/agents/issue-tracker.md` exists, follow it.
- Otherwise, if `~/.config/ticket-gate/issue-tracker.md` exists, follow it. It is the global setup.
- Otherwise, follow [issue-tracker-taskwarrior.md](../setup-taskwarrior/issue-tracker-taskwarrior.md). Use the main checkout's directory name as `<project>`: `basename "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"`. Do not stop for setup. `/setup-taskwarrior` is only needed to save this configuration in the repo, choose another project name, or enforce the ticket lifecycle. Until it runs, there is no `<gate>` script and the document's `## Rules` do not apply; publishing needs neither.

This replaces the instructions in `to-spec` and `to-tickets` to run `/setup-matt-pocock-skills`. If the tracker is Taskwarrior and `task` is not installed, stop and tell the user to install it.

## 1. Draft the spec

Follow `to-spec` with the conversation as its source. Do not interview again. Bring the testing seams to the confirmation in step 3 instead of asking about them separately. Write the spec from its template, and keep it as a draft.

**Done when:** every template section is filled, and the agreed expected results appear in the user stories or testing decisions.

## 2. Draft the tickets

Follow `to-tickets` steps 1–3 with the draft spec as its source. Start from the agreed work units, then apply the vertical-slice rules. Write each ticket from the issue template, with its blocking edges and acceptance criteria. Each unit's completion check becomes acceptance criteria. Keep the tickets as drafts.

**Done when:** every agreed work unit is covered by a ticket or merged into one, and every blocking edge points at a drafted ticket.

## 3. Confirm the draft

Show the user where the draft will be published (the tracker, and the Taskwarrior subproject if it applies), the complete spec, then the numbered tickets. Each ticket includes its title, blocked-by list, what it delivers, and acceptance criteria. Ask about:

- the testing seams
- ticket granularity, including merges and splits
- blocking edges

Revise only what the feedback changes, then show the revised parts. Repeat until the user explicitly approves publishing.

**Done when:** the user has approved this version of the draft for publishing.

## 4. Publish

Publish exactly the approved draft:

1. Publish the spec as specified by `to-spec`.
2. Publish the tickets in dependency order, blockers first, as specified by `to-tickets` step 5. Set the spec as each ticket's parent.

Report each created issue's reference, and its link if the tracker has one, with the spec first.

**Done when:** the spec and every approved ticket exist on the tracker, and each ticket has its parent and blocking edges.
