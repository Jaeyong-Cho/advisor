# Herdr subagent delegation

When `$HC_TERMINAL_ID` is set and you are about to delegate work, run `hc --skill` and `herdr-app --skill` before launching a subagent. This applies to user-requested and automatic delegation in local and remote Herdr workspaces, regardless of which agent CLI is running. Use Herdr for every such delegation. If Herdr cannot show a split, follow the fallback below.

1. Run `herdr-app ls` to find the pane for your terminal. In a workspace opened through Herdr Machines, use that machine's terminal address as shown by the app. Check that you can reach the app controlling that workspace before starting a worker.
2. Focus the parent pane if needed. Run `herdr-app do terminal.open --place right --folder <project-directory> --name <worker-name> --argv <interactive-agent-argv-json>` so the agent receives the window's theme at startup. Use `herdr-app ls` to confirm the new terminal is in the parent's tab.
3. Give the worker a scoped task through the agent CLI's startup prompt, or use `hc send` once the agent is ready. Verify it received the task. Use the worker's returned terminal address with `hc` to communicate and collect its result.

If the app is unreachable, the parent pane cannot be identified, or the worker cannot be shown in the parent's tab, report the specific blocker and continue what you can in the main session. Clean up any unused worker you started. Use the main session as the fallback for that delegation.

# AGENTS.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
