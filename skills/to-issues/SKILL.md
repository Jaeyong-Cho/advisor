---
name: to-issues
description: Define the problem with grill-problem, draft a spec and its tickets, and publish them to the issue tracker after one confirmation.
disable-model-invocation: true
---

# To Issues

Turn a request into a published spec and its tickets. Nothing reaches the tracker until the user confirms the full draft.

`to-spec` and `to-tickets` are user-invoked, so read their `SKILL.md` directly from the `mattpocock-skills` plugin or the skill directory. Follow their templates and rules, with the publishing deferred as described below. The tracker and triage labels come from `/setup-matt-pocock-skills`. If they are not configured, stop and tell the user to run it.

## 1. Define the problem

Run `grill-problem` through its confirmation. Stop at its hand-off: the confirmed summary feeds the spec instead of implementation.

**Done when:** the user has confirmed the problem, desired outcome, requirements, expected results, and work units.

## 2. Draft the spec

Follow `to-spec` with the confirmed summary as its conversation. Do not interview again. Bring the testing seams to the confirmation in step 4 instead of asking about them separately. Write the spec from its template, and keep it as a draft.

**Done when:** every template section is filled, and the expected results from step 1 appear in the user stories or testing decisions.

## 3. Draft the tickets

Follow `to-tickets` steps 1–3 with the draft spec as its source. Start from the work units from step 1, then apply the vertical-slice rules. Write each ticket from the issue template, with its blocking edges and acceptance criteria. Each unit's completion check from step 1 becomes acceptance criteria. Keep the tickets as drafts.

**Done when:** every work unit is covered by a ticket or merged into one, and every blocking edge points at a drafted ticket.

## 4. Confirm the draft

Show the user the complete spec, then the numbered tickets. Each ticket includes its title, blocked-by list, what it delivers, and acceptance criteria. Ask about:

- the testing seams
- ticket granularity, including merges and splits
- blocking edges

Revise only what the feedback changes, then show the revised parts. Repeat until the user explicitly approves publishing.

**Done when:** the user has approved this version of the draft for publishing.

## 5. Publish

Publish exactly the approved draft:

1. Publish the spec as specified by `to-spec`.
2. Publish the tickets in dependency order, blockers first, as specified by `to-tickets` step 5. Set the spec as each ticket's parent.

Report each created issue's reference and link, with the spec first.

**Done when:** the spec and every approved ticket exist on the tracker, and each ticket has its parent and blocking edges.
