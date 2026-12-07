---
name: adapt-pstack
description: Adapt the official pstack skills to the current agent (Copilot, Kiro, Codex, Pi, ...) by writing a harness mapping, wiring it into the agent's global instructions, and running setup-pstack through it.
disable-model-invocation: true
---

# Adapt pstack

Official pstack skills use Cursor names (`Task`, `AskQuestion`, `subagent_type: generalPurpose`, Cursor model slugs, `~/.cursor/rules/pstack-models.mdc`) and ship a mapping only for Claude Code. This skill writes the same kind of mapping for the agent you are running in, from your own tool schema, so every pstack skill runs here. The official pstack files stay untouched, so pstack updates keep working.

In Claude Code, stop and say so: pstack's own Claude Code mapping covers it.

## 1. Locate

Find:

- `<skills>`: the skill directory that holds pstack's `poteto-mode/SKILL.md` and `setup-pstack/SKILL.md`.
- `<config>`: the agent's configuration directory, usually the parent of `<skills>`.
- `<instructions>`: the global instruction file this agent loads into every session. Prefer a file Advisor's `setup.sh` does not overwrite; it replaces `<config>/AGENTS.md` on every run. If that file is the only option, use it and tell the user to rerun this skill after each `setup.sh`.

**Done when:** all three paths exist, and you can name the agent's own documentation or behavior that makes it load `<instructions>`.

## 2. Read the template

Fetch pstack's Claude Code mapping from `https://raw.githubusercontent.com/cursor/plugins/main/pstack/docs/harness/claude-code.md`. Its sections (Tools, Subagent fields, Models, setup-pstack, Paths, Cursor-only features) are the shape of your mapping, and its left column is the list of Cursor names to map.

**Done when:** you hold every row of every table in the template.

## 3. Write the mapping

Write `<config>/pstack-harness.md` in the template's shape, with this agent in place of Claude Code. Fill each row from your own tool schema and this agent's documented behavior, never from the Claude Code column:

- **Tools and subagent fields**: your tool and parameter names. A field with no equivalent gets a row that says to drop it and say so.
- **Models**: how your subagent tool picks a model and effort, written as the role-value format `setup-pstack` will store. If your subagent tool takes no model, every role value is `inherit-parent`.
- **setup-pstack**: the sheet path `<config>/pstack-models.md`, how to detect models (your subagent tool's model enum, or the agent's model-listing command), and how the sheet loads every session (step 4).
- **Paths**: `<skills>` for `.cursor/skills/`, `<instructions>` for always-applied rules, and this agent's transcript location if it has one.
- **Cursor-only features**: keep the template's skip rule.

**Done when:** every template row has a row for this agent or an explicit drop, and no Claude Code tool name appears in the file.

## 4. Wire it in

Add this block to `<instructions>`, replacing an earlier block between the same markers so reruns stay idempotent:

```
<!-- pstack-harness:start -->
pstack skills use Cursor names. Before following any pstack skill, read <config>/pstack-harness.md and map each Cursor name with it.
pstack per-role models: <config>/pstack-models.md
<!-- pstack-harness:end -->
```

Write the resolved paths. If the agent can include a file's contents in `<instructions>`, include the sheet instead of naming it.

**Done when:** `<instructions>` holds exactly one such block with resolved paths.

## 5. Configure models

Follow `<skills>/setup-pstack/SKILL.md`, mapping each Cursor name with `<config>/pstack-harness.md`. It writes `<config>/pstack-models.md`, never `~/.cursor/`.

**Done when:** `<config>/pstack-models.md` exists and every real model in it came from the detection in the mapping.

## 6. Report

Tell the user the three files you wrote or changed, each row you dropped and why, and that the mapping applies to new sessions. Ask them to start a new session and run `poteto-mode` once to check that it reads the mapping.
