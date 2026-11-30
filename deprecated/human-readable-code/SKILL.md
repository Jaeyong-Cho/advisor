---
name: human-readable-code
description: Recommend a location and name for a human-readable production code directory, defaulting to human/. Set up scoped readability linting for that directory and record the scope and command in AGENTS.md. Use when introducing, updating, or adding lint enforcement to a directory people read to understand a feature's execution flow.
---

# Human-readable code

1. **Recommend the path.** Identify the package or feature that owns a representative flow by tracing its real entry point. For a new directory, default to `human/` under that owner's source tree, for example `src/checkout/human/`. Prefer an existing directory if its contents already serve this purpose. Recommend a name such as `workflow/` when the repository's conventions or the directory's specific responsibility make it easier to find, for example `src/checkout/workflow/`. Explain the fit and use the recommended path for setup unless the user specifies one. For a recommendation-only request, return the path and reasoning here.
2. **Keep the decisions visible.** In that directory, use production code that lets a reader see execution order, domain decisions, state changes, side effects, and meaningful failure outcomes. Keep detailed algorithms and low-level mechanics behind domain-named functions in the existing implementation modules. Make the inputs, result, and relevant effects clear at the call site. Put decisions where a reader can change them without opening the algorithm. Prefer a meaningful domain operation when extracting code to meet a limit. A one-line wrapper that delegates the entire flow leaves the reading goal unmet. Preserve observable behavior when moving existing code. For lint-only setup, work with the current source layout and skip code migration.
3. **Set up executable linting.** Inspect the language, lint configuration, task runner, and CI. Configure all four limits for source files under the chosen path. Reuse the existing lint command if it can run scoped rules. Otherwise add a runnable lint task through the repository's normal task runner or build entry point. Use a compatible lint rule or a small syntax-aware check for any metric the existing tool cannot enforce. Wire the command into the existing CI lint job, or add it to an existing check job if CI has no lint job. Preserve the repository's other checks. Report any limit that remains unenforced and the blocker.
4. **Record the rules in AGENTS.md.** Name the exact source paths and a relevant entry point by file and symbol when one exists. Describe which decisions belong there and where implementation details live. Record the four limits below for maintained source under those paths, including code written by agents, and give the command that enforces them. Use the nearest `AGENTS.md` that already governs an existing directory. Add `AGENTS.md` inside a new directory. Preserve the surrounding rules.
5. **Verify.** Run the configured command. Use a temporary sample at and just over each limit to confirm the command accepts the boundary and rejects the violation in scope. Confirm a violation outside the scope does not trigger these scoped rules. For a new empty directory, confirm the command also succeeds before the first source file is added. If production code changed, run the affected behavior tests and read the flow from its entry point to verify that the main outcome and meaningful failure paths are visible. Report the chosen path and why it fits, the lint command, and the results.

## Scoped limits

| Metric | Maximum | How to count |
| --- | --- | --- |
| Function length | 40 lines | Physical lines from declaration through the end of the function, including blank lines and comments in that span |
| Line width | 80 columns | Full source line, including leading indentation |
| Nesting depth | 3 levels | Nested blocks within a function, with the function body at depth 0. Apply the language's syntax for block nesting. |
| Cyclomatic complexity | 6 per function | Use the project's analyzer's cyclomatic metric, with a branch-free function starting at 1 |

If the user specifies a different counting convention, use it in both AGENTS.md and the executable check.
