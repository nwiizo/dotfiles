---
name: home-validate-on-oss
description: On explicit request, validate a tool against representative open-source projects for false positives, missed cases, crashes, and runtime.
disable-model-invocation: true
---

# Test the tool's limits on real projects

## Select inputs

Define the behavior and acceptance criteria. Select projects that vary across
supported languages, sizes, and structures. Prefer suitable existing checkouts.
Use an isolated temporary directory for downloads. Record both project and
tool revisions, relevant local changes, and execution conditions.

## Verify what was processed

1. Record the command, input size, exit status, processed count, exclusions,
   failures, and duration. For zero findings, first check that analysis ran
   on the intended inputs.
2. Inspect reported locations and known cases that should be detected.
   Derive expectations from requirements. Distinguish false positives, missed
   cases, and unresolved findings. Match [measurement conditions](../home-systematic-debugging/performance-experiments.md)
   for performance comparisons.
3. Reproduce problems and reduce useful cases to maintainable regressions
   while respecting licensing. For requested fixes, rerun both the regression
   and the original project.

Report results and limits by project. Expand the sample for evidence of an
untested condition or a requested generalization. Stop at the agreed criteria
and limit conclusions to supported cases.
