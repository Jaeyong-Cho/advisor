---
name: human-layer
description: Make a project's main execution flows readable at a glance in production code. Decide which code belongs in the human layer, move the agreed code, and enforce scoped readability lint. Also recommend a layer path, defaulting to human/, or set up lint alone.
---

# Human layer

The human layer gives readers a starting point for understanding how the project runs. Reading its production code should show what starts a main flow, what happens in order, how parts of the project hand work off, and what result the flow produces.

1. **Recommend the path.** Identify the package or feature that owns a representative flow by tracing its real entry point. For a new directory, default to `human/` under that owner's source tree, for example `src/checkout/human/`. Prefer an existing directory if its contents already serve this purpose. Recommend a name such as `workflow/` when the repository's conventions or the directory's specific responsibility make it easier to find, for example `src/checkout/workflow/`. Explain the fit and use the recommended path for setup unless the user specifies one. For a recommendation-only request, return the path and reasoning here.
2. **Decide what to move.** For lint-only setup, continue at step 4 with the current source layout. Otherwise load and follow the installed `improve-codebase-architecture` skill from Matt Pocock Skills, using its `SKILL.md` directly when the host does not expose an invocation tool. Scope its survey to the area the user names. Prioritize flows whose sequence, major decisions, or handoffs are scattered across files. For each candidate, name the real entry point and observable outcome, and explain which parts a reader could follow in one place after the move. After the user picks a candidate and completes the architecture skill's design discussion, confirm the destination path, the files or symbols to move, the implementation details they will call, and the production callers that will be rewired. Continue to step 3 once the user confirms the move.
3. **Move the agreed code.** Create or reuse the confirmed directory and move the agreed workflow code into it. Update imports and callers so the real entry point runs through the layer. Keep the execution order, major branches, and handoffs visible in the code a reader starts with. Keep detailed algorithms and low-level mechanics behind domain-named calls whose inputs, results, and relevant effects are clear. Preserve observable behavior and public interfaces. Prefer extracting a full domain operation when a function exceeds a lint limit so that the workflow remains readable after extraction.
4. **Set up executable linting.** Inspect the language, lint configuration, task runner, and CI. Configure all four limits for source files under the chosen path. Reuse the existing lint command if it can run scoped rules. Otherwise add a runnable lint task through the repository's normal task runner or build entry point. Use a compatible lint rule or a small syntax-aware check for any metric the existing tool cannot enforce. Wire the command into the existing CI lint job, or add it to an existing check job if CI has no lint job. Preserve the repository's other checks. Report any limit that remains unenforced and the blocker.
5. **Record the rules in AGENTS.md.** Name the exact source paths and a relevant entry point by file and symbol when one exists. Describe which decisions belong there and where implementation details live. Record the four limits below for maintained source under those paths, including code written by agents, and give the command that enforces them. Use the nearest `AGENTS.md` that already governs an existing directory. Add `AGENTS.md` inside a new directory. Preserve the surrounding rules.
6. **Verify.** Run the configured command. Use a temporary sample at and just over each limit to confirm the command accepts the boundary and rejects the violation in scope. Confirm a violation outside the scope does not trigger these scoped rules. For a new empty directory, confirm the command also succeeds before the first source file is added. If production code changed, run the affected behavior tests. Read the layer from the real entry point and check that a reader can trace the main sequence, handoffs, and meaningful failure paths to their outcomes without opening the detailed implementations. Report the entry point, the chosen path and why it fits, the code moved, the lint command, and the results.

## Scoped limits

| Metric | Maximum | How to count |
| --- | --- | --- |
| Function length | 40 lines | Physical lines from declaration through the end of the function, including blank lines and comments in that span |
| Line width | 80 columns | Full source line, including leading indentation |
| Nesting depth | 3 levels | Nested blocks within a function, with the function body at depth 0. Apply the language's syntax for block nesting. |
| Cyclomatic complexity | 6 per function | Use the project's analyzer's cyclomatic metric, with a branch-free function starting at 1 |

If the user specifies a different counting convention, use it in both AGENTS.md and the executable check.
