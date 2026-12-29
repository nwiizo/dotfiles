---
name: empirical-research
description: Test a proposal against current practice with measurements or reproducible experiments. Use also to compare prompt or skill changes on identical requests.
---

# Decide what evidence would change the recommendation

Identify the decision, affected users, and problem from the request and
conversation. For an existing proposal, test its assumptions and intended
effects. Ask only if the subject of the comparison remains unclear.

## Set up the comparison

- Check the user's priorities and project decisions. Use [design principles](../design-principles/SKILL.md)
  for conflicting priorities and [project goals](../project-goals/SKILL.md)
  for unclear success criteria. Test predictions derived from skills too.
- Trace a recent success and a difficult case from request to result.
  Separate statements, observed behavior, and inference. For new use cases,
  examine today's workaround. Check external examples against primary sources
  for the relevant version and look for counterexamples. Cite the parts that apply.
- Predict what will change for users, under which conditions, and why. Pick an
  observation that distinguishes competing explanations. Set rejection criteria,
  constraints to preserve, and a stopping condition.

For prompt or skill comparisons, use the [evaluation procedure](references/prompt-evaluation/evaluation.md)
to fix requests, execution conditions, and scoring before running. Use the
[trace guide](references/prompt-evaluation/trace-efficiency.md) for cost and wait time.

## Compare on equivalent inputs

1. Establish current practice as the baseline. Include built-in features or
   workflow changes. Compare strong alternatives on equal terms for hard-to-reverse
   decisions. Start small for reversible ones.
2. Analyze existing data, reproduce behavior, or run an isolated prototype
   within scope. Match inputs and load. Count completed work and failures.
   For observational studies, identify differences that could explain the result.
3. When variation obscures the effect, improve the controls and repeat if useful.
   Leave the decision open if the difference remains unresolved. Preserve the
   original results when revising a hypothesis.
4. Check upstream and downstream waits, rework, errors, and operational burden.
   Include review and correction time for AI-assisted work. Locate the next
   constraint. See [CI parallelism](references/ci-parallelism.md) for a worked example.

## Report the decision

Connect the recommendation to principles and goals. Explain which procedures
informed it, what was measured, how to reproduce it, its limits, and when to
revisit it. Label estimates and state what alternative evidence can establish
when execution is unavailable. Schedule no work implicitly. Give a measurement
date for delayed effects. For research-only requests, propose adoption or
changes to principles and skills without applying them.
