---
name: home-systematic-debugging
description: Reproduce unexplained bugs, build or test failures, and performance regressions. Locate the first divergence and check other paths affected by the same cause.
---

# Find the first divergence from expected behavior

1. Capture the failing operation, input, environment, expected result, and
   actual result. Reuse existing reproductions and records. Compare a working
   case on the same path or a relevant recent change.
2. Trace the incorrect value or state to its producer. Choose an observation
   that distinguishes the possible causes. For a setting that never persists,
   identify both the write and read locations and inspect the saved value
   immediately after the write.
3. If fixes sharing a premise fail the same check, test that premise directly
   before another edit. Explain any clustering by input, execution order, or
   environment.

| Evidence | Procedure |
|---|---|
| Deep call chain or leaked test state | [Root cause tracing](root-cause-tracing.md) |
| Timing or order sensitivity | [Condition-based waiting](condition-based-waiting.md) |
| Another entry point admits the same invalid value | [Validation boundaries](defense-in-depth.md) |
| Latency, load, or noisy results | [Performance experiments](performance-experiments.md) and, for browsers, [web performance evidence](web-performance-evidence.md) |

For latency, separate waits and processing on the critical path. Overlap work
only when ordering, cancellation, and resource limits hold. Measure total work
and downstream load too.

## Choose where to fix the fault

If the state is valid, check whether the consumer handles it. If the state
should be impossible, find where it first arose. A view can display empty
search results. If a failed request becomes an empty result, fix the code
that lost the distinction.

For diagnosis alone, return evidence and the observation that would separate
remaining hypotheses. For a fix, verify that your search finds the known
defect, inspect related paths, and exclude cases protected elsewhere.
[Demonstrate the failure](../home-test-driven-development/SKILL.md) before
correcting the cause. Rerun the original case and a working case, and report
the scope searched.
