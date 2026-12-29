---
name: home-brainstorming
description: Narrow an open design question by comparing options in a concrete user scenario. Use for design interviews and comparisons of interactions or layouts.
---

# Find the condition that decides the design

Start with a recent case. Establish what the user wanted, what happened, and
which outcome should change. Read the request and settled decisions. Answer
factual questions from the code and documentation first. In a requested
interview, ask one material question at a time, starting with the one that
constrains later choices.

## Try the case where the options diverge

- Compare the same user, input, and constraints across options. Include the
  current workflow if it might suffice. For example, compare autosave and
  explicit save by closing the page halfway through an edit.
- If interaction matters, prototype only the part that distinguishes the
  options. Use the [visual companion](visual-companion.md) for an accepted
  visual comparison.
- For repeated tradeoffs, use [design principles](../design-principles/SKILL.md).
  For requested experiments, use [empirical research](../empirical-research/SKILL.md).

Give the recommendation, deciding tradeoff, condition that would reverse it,
and operation to verify. Stop there for design-only work. Save a document when
requested or required by the repository. If implementation was requested and
the material decisions are settled, deliver the full scope in verifiable steps.

Only when independent design review is explicitly requested, give
`home-design-reviewer` the proposal, constraints, decisions, and intended next
step. Request read-only findings on material gaps and their consequences.
A readiness judgment grants no authority to implement.
