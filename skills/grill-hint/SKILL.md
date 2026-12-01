---
name: grill-hint
description: Help answer a specific unresolved question during grill-me, grill-with-docs, or grilling when the user gets stuck or a recommendation depends on an uncertain fact or design assumption.
---

# Grill Hint

1. Pick up the unresolved question from the interview. If the user names a question number, use it. If several questions could be meant, ask which one. Carry forward the confirmed goal, decisions, and constraints. Name the uncertainty that could change the answer and check what the conversation and existing project evidence already establish.

2. Choose the smallest check that could change the recommendation.

   - **Research** when the answer depends on documented behavior, limits, compatibility, or design precedents. Delegate to a fresh subagent. Have it perform the worker role of `mattpocock-skills:research` and return findings with primary-source links or repository references.
   - **Prototype** when feasibility, a constraint, or a design assumption needs to be tested. Delegate to a fresh subagent using `mattpocock-skills:prototype`. Give it the hypothesis, relevant versions or environment, and what result would support or rule out an option. Use the logic or UI branch when it fits. For a narrower technical question, run the smallest throwaway experiment that can answer it. Ask for reproduction steps, observed results, and limits of the experiment.
   - **Preference** when the missing input is the user's priority. Show how the choice changes under the relevant priorities and ask which matters most.

   Supply the worker with the question and confirmed context. Use both research and a prototype only when they resolve different uncertainties that matter to the decision. Keep scratch artifacts in a temporary workspace and return the findings to the interview. Implementation, commits, issue updates, and durable docs beyond the interview's existing workflow require separate authorization. If delegation is unavailable, do a bounded check with the tools available and report what remains unverified.

3. Give a hint for the same question. Following the comparison approach in `recommend-options`, compare viable choices against the same confirmed criteria. Give each option's main benefit, drawback, and when it fits. If only one option is viable, explain what rules out the others. Cite the observations or sources behind the trade-offs, identify assumptions, and give a provisional recommendation with the condition that would change it. Keep the response short enough to answer the question from it.

4. Restate the question with the updated recommendation and let the user decide. Keep dependent questions pending and preserve the interview's handling of independent questions. In `grill-with-docs`, use the existing documentation workflow for confirmed decisions.
