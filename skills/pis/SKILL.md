---
name: pis
description: Run implement-spec with pstack's poteto playbooks, delegating each ticket to poteto-agent. Invoke as /pis <spec>.
disable-model-invocation: true
---

# Poteto implement-spec

Implement the user's spec. `implement-spec` decides the task graph, branches, merging and cleanup. `poteto-mode` decides how each ticket is planned, briefed and verified.

## 1. Load both processes

Both refuse the Skill tool, so Read them. Search the agent's plugin directory (`~/.claude/plugins/` in Claude Code) and take the highest version of each:

- `skills/engineering/implement-spec/SKILL.md` from mattpocock-skills
- `skills/poteto-mode/SKILL.md` from pstack, then the harness file it names for this agent

If either is missing, tell the user and stop.

**Done when:** you have read both in full and hold their absolute paths.

## 2. Follow implement-spec, with these changes

**You are the poteto-mode parent.** You own the playbook, the todo list and every subagent spawn. Subagents own the hands-on work.

**One playbook per ticket.** Read the ticket and pick the matching file in poteto-mode's `playbooks/`: feature, bug-fix, refactoring, perf-issue, or whichever else fits. Copy its steps into the todo list under that ticket, then run them with its conditions and gates as written:

- Design steps (`architect`, `arena`, `interrogate`) are yours to run, before or after the implementer. Implementers spawn no subagents.
- Where a step delegates code, that delegate is the ticket's implementer.
- Replace `Opening a PR` with implement-spec's merge into the integration branch. The only PR is implement-spec's own.

**Implementers**, including the one that fixes code-review findings, use `subagent_type: "pstack:poteto-agent"` with `model` and `effort` from the pstack model rule for the playbook's role. Exploration and merger subagents stay as implement-spec describes.

Each implementer brief holds:

1. First line: `Read <poteto-mode folder>/worker.md before anything else.`
2. The absolute path of poteto-mode's `SKILL.md`.
3. Pointers to the spec, the ticket, the playbook and any exploration notes.
4. What the playbook steps before implementation settled: data shape, scope, success criteria and the principles that apply.
5. Own the diff directly and spawn no subagents.
6. implement-spec's implementer instructions, including building with `tdd`.

**Verify before merging.** Run the playbook's verification step through a fresh subagent, not the implementer. A ticket that fails goes to a new implementer with the failure; merge only a passing one.

## 3. Report

Add to implement-spec's report, per ticket: the playbook used, the verification evidence, and any step skipped with its reason.
