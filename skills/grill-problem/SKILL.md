---
name: grill-problem
description: Define the underlying problem and agree on requirements, observable expected results, and verifiable work units in a short interview before development.
---

# Grill Problem

Load `mattpocock-skills:grilling` and `mattpocock-skills:domain-modeling` (or their standalone equivalents). Apply them within the scope and stopping condition below.

## Define the problem

Treat the initial framing as provisional. Start with a concrete instance of what prompted the request, including when the user opens with a proposed solution. Use the conversation and available project evidence to identify who is affected, what they are trying to do, what gets in their way, and what consequence makes it worth addressing.

Follow the reasons in each answer with a focused why question in the next round. Probe both what keeps the user from doing what they need and what they hope will change. When they name a cause, ask what they observed that connects it to the problem. When they name a solution, ask what it would let them do. When they name a benefit, ask why it matters in the concrete case. Let each answer guide the next question and check facts you can verify from the project.

Keep going while another answer could change the problem or the desired outcome. When you can state both in the user's terms and ground them in the concrete case, summarize them and use that summary to guide the requirements discussion. Treat unverified causes as hypotheses. If a material uncertainty remains, mark the summary provisional and name what observation would resolve it.

## Agree on the work

Use the repo and conversation to settle facts before asking the user. Use grilling's rounds and recommended answers for unresolved choices. In each round, ask only questions whose answers could change one of these:

- **Requirements** — who needs what, in which situation, and which constraints matter.
- **Expected results** — observable outcomes in representative scenarios that tell the user the work is done.
- **Work units** — the outcome and completion check for each unit, including dependencies that affect what can start.

Use domain-modeling to resolve ambiguous terms and business rules that affect those agreements. Check the glossary and current behavior where relevant, and use concrete scenarios to clarify the difference. When a shared domain term is settled, record it using the project's glossary conventions. Carry implementation choices forward to development and reserve deeper design discussion and ADRs for that work.

Propose the smallest work units that produce a result someone can verify. A unit can deliver a behavior with a test or a manual check. If a decision needs more evidence, define a unit that ends with that evidence and a concrete decision for the user, such as a prototype with observations. Mark only the work that depends on that decision as waiting.

## Confirm and hand off

Stop opening questions once the problem, desired outcome, and the three agreements are ready to confirm. Present them together, with each unit's completion check and any unresolved decisions and their dependencies. Ask for confirmation of the summary, then revise only what the user's feedback changes. If the user corrects the problem or desired outcome, resume the why questions from that correction where needed.

After confirmation, hand the summary to pstack when implementation is in scope. Proceed with ready units. If a substantive design choice needs the user's judgment, bring the evidence and the specific question to `grill-with-docs`. Use pstack's diagnosis workflow for failures against an already agreed result.
