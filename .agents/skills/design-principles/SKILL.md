---
name: design-principles
description: Turn recurring design tradeoffs into reusable principles, apply existing principles to a proposal, and resolve conflicts or exceptions.
---

# Define a principle that guides the next design

For a concrete proposal, lead with the recommendation and the condition that
decided it. Without a specified target, examine recurring decisions in the
current project.

## Locate the tradeoff

Trace a recent case from the user's need to the result they could verify.
Describe the goal without naming a product or feature. Find commitments and
constraints in the user's direction, project guidance, and design records.
Treat intent inferred from implementation as a hypothesis.

Work backward from the outcome. Identify whose work or expertise was needed,
where waits and rework arose, and what helped when things went well. Select
the relevant questions below and check them against project agreements.

| Tradeoff | What could change the choice? |
|---|---|
| Faster stage vs. earlier delivery | If waiting moves downstream, compare limiting work in progress |
| Custom work vs. reuse | Consider what differentiates the outcome, the maturity of existing options, and who maintains them. Identify what to omit or trial on a small scale |
| Shared behavior vs. independence | Group things that change for the same reason. When meaning or ownership differs, define the handoff and reduce coordinated changes |
| Fewer steps vs. easier recovery | Establish what success guarantees, which loss a check prevents, and who can detect and undo a failure |
| Deciding now vs. retaining options | Try reversible changes cheaply. When waiting expands migration costs, determine when options disappear |

## Test the opposite choice

Write one sentence naming the situation, competing requirements, and priority.
Explain the reason and accepted cost. Try it on another implementation, then
change a condition so the opposite choice makes sense. When principles clash,
state which condition gives one precedence. Keep case-specific numbers and
procedures in examples.

For instance, maintain instructions shared by both clients in one place to
prevent drift. Keep a permission required by only one client local to it if
sharing would expand access. For local speed versus overall delivery, see the
[CI parallelism example](../empirical-research/references/ci-parallelism.md).
